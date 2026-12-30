# Super Swing Timer — Wiring Diagram

> Reference document extracted from AGENTS.md. Contains full cross-file wiring of all 15 first-party source files: initialization order, event dispatch, ns.* namespace surface, shared state, call chain examples, OnUpdate pipeline, and dependency graph. Diag loads first (see section 1).

---

```mermaid
graph TD
    subgraph "File Dependency Graph"
        C[SuperSwingTimer_Constants.lua] --> S[SuperSwingTimer_State.lua]
        C --> W[SuperSwingTimer_Weaving.lua]
        C --> U[SuperSwingTimer_UI.lua]
        S --> W
        S --> U
        C --> M[SuperSwingTimer_ClassMods.lua]
        S --> M
        U --> M
        C --> F[SuperSwingTimer_Config.lua]
        U --> F
        M --> F
        S --> F
        W --> F
        O[SuperSwingTimer.lua] --> C
        O --> S
        O --> W
        O --> U
        O --> M
        O --> F
    end
    style O fill:#4a6,color:#fff
    style C fill:#46a,color:#fff
```

<details>
<summary><strong>Event → Handler flow</strong></summary>

```mermaid
flowchart LR
    CLEU[COMBAT_LOG_EVENT_UNFILTERED] -->|SWING_DAMAGE / SWING_MISSED| StartSwing[ns.StartSwing / ns.StartEnemySwing]
    CLEU -->|SPELL_EXTRA_ATTACKS| extra[ns.extraAttackPending++]
    CLEU -->|SPELL_DAMAGE / SPELL_MISSED| overp[ns.warriorOverpowerProcUntil]
    CLEU -->|SPELL_AURA_APPLIED| aura[Form / Weapon Enchant]

    CAST[UNIT_SPELLCAST_SUCCEEDED] -->|hunter / slam / weave| sCast[ns.HandleSpellcastSucceeded]
    CAST -->|shaman| wCast[ns.HandleWeavingSpellcast]

    SPEED[UNIT_ATTACK_SPEED] -->|haste rescale| syncM[ns.SyncMeleeTimerSpeed]
    SPEED2[SPELL_UPDATE_COOLDOWN] -->|hunter auto-shot| syncR[ns.SyncRangedTimerSpeed]

    ENTER[PLAYER_ENTERING_WORLD] --> init[n.RefreshEnemyTarget / hunter init]
    TARG[PLAYER_TARGET_CHANGED] --> enemy[n.RefreshEnemyTarget / ApplyVisibility]
    COMBAT1[PLAYER_REGEN_DISABLED] --> show[n.ShowBars / StartSanityTicker]
    COMBAT2[PLAYER_REGEN_ENABLED] --> hide[n.HideBars / ResetTimer / StopSanityTicker]
```

</details>

<details>
<summary><strong>OnUpdate render pipeline (every frame)</strong></summary>

```mermaid
flowchart TD
    OU["ns.OnUpdate(elapsed)"] --> R1["1. UpdateRangedBar(elapsed)"]
    OU --> R2["2. UpdateHunterCastBar()"]
    OU --> R3["3. UpdateMeleeBar('enemy')"]
    OU --> R4["4. UpdateMeleeBar('mh')"]
    OU --> R5["5. UpdateMeleeBar('oh')"]
    OU --> R6["6. UpdateGcdTicker(elapsed)"]
    OU --> R7["7. UpdateSwingFlash + RenderSwingFlash"]
    OU --> R8["8. Class nil-guarded updates"]
    R8 --> W1["UpdateWarriorQueueTint"]
    R8 --> W2["UpdateDruidQueueTint"]
    R8 --> W3["UpdateHunterQueueTint"]
    R8 --> W4["UpdateHunterRangeHelperVisual"]
    OU --> R9["9. UpdateHunterRapidFire(elapsed)"]
    OU --> R10["10. UpdateRogueAdrenalineRush"]
    OU --> R11["11. UpdateShamanWindfuryIcd"]

    style OU fill:#4a6,color:#fff
    style R8 fill:#84a,color:#fff
```

</details>

---

## 1. Initialization order

```
TOC load order (SuperSwingTimer.toc):
  Diag → LibStub/LibCustomGlow → Constants → Glow → State → Weaving → Hooks → UI
      → ClassMods → CooldownHUD → Config → Migrations → main → SoD → Forever
  (Diag is deliberately first and load-independent: /sst diag must work even
   if a later file fails. It touches ns.* only lazily, inside pcall.)

ADDON_LOADED → OnAddonLoaded()
  ├── Migration pipeline (ns.MigrateDB in SuperSwingTimer_Migrations.lua up to v77)
  ├── Apply DB dimensions to runtime constants (ns.BAR_WIDTH etc.)
  ├── ns.playerClass = SafeString(UnitClass) with UnitClassBase fallback
  ├── ns.classConfig = CLASS_CONFIG[class] (nil-guarded) or melee/ranged defaults
  ├── ns.InitWeaving()            → SuperSwingTimer_Weaving.lua
  ├── ns.InitClassMods()          → SuperSwingTimer_ClassMods.lua
  │     └── SetupHunter() / SetupWarrior() / SetupShaman() / SetupRogue() / SetupPaladin() / SetupDruid()
  │         → Each registers hooks via RegisterNamedOnUpdateHook (Hooks.lua) and ns.* helpers
  ├── ns.InitBars()               → SuperSwingTimer_UI.lua
  │     └── CreateEnemyBar(), CreateRangedBar(), CreateMHBar(), CreateOHBar(), CreateHunterCastBar(), AttachDrag(), RestorePosition()
  ├── ApplyGlobalScale / ApplyBarColors / background / border
  ├── ns.InitCooldownHUD()         → SuperSwingTimer_CooldownHUD.lua
  ├── ns.InitConfig()             → SuperSwingTimer_Config.lua
  ├── ApplyBlizzardSwingTimerVisibility()
  ├── PLAYER_ENTERING_WORLD → OnPlayerEnteringWorld()
  │     └── ns.RefreshEnemyTarget(), hunter auto-repeat sync, class energy init
  └── RegisterEvents()            → main event loop (SuperSwingTimer.lua)
```

## 2. Event wiring

Every event is registered in `SuperSwingTimer.lua` and dispatched to handler functions across other files.

| Event | Handler in SuperSwingTimer.lua | Dispatches to (file) | Notes |
|---|---|---|---|
| `ADDON_LOADED` | OnAddonLoaded | InitClassMods (ClassMods), InitWeaving (Weaving), InitBars (UI), InitConfig (Config) | One-shot |
| `COMBAT_LOG_EVENT_UNFILTERED` | ns.HandleCLEU() | **State.lua**: SWING_DAMAGE/SWING_MISSED → StartSwing/StartEnemySwing; SPELL_CAST_SUCCESS → tracking; SPELL_EXTRA_ATTACKS → extraAttackPending; SPELL_DAMAGE/MISSED → Overpower proc; SPELL_AURA_APPLIED → druid form/weapon enchants; UNIT_DIED/DESTROYED → enemyGUID clear | ⬅️ **Primary timer driver** |
| `UNIT_COMBAT` | ns.HandleUnitCombat(...) | **State.lua**: native Forever swing/hit resolution (`WOUND`/`BLOCK`/`ABSORB` flash, misses do not) | Forever only |
| `UNIT_SPELLCAST_SENT` | ns.NoteTrapCastSent(...) | **ClassMods.lua**: records Hunter trap cast for armed-trap tracking | SafeString-guarded |
| `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW`/`_HIDE` | ns.OnSpellActivationOverlayEvent | **Constants.lua**: updates `ns.activeSpellOverlays` for reactive procs & CooldownHUD | Secret-safe |
| `SPELL_UPDATE_USABLE` | ns.UpdateForeverReactiveProcs / CooldownHUD | **Forever.lua** / **CooldownHUD.lua**: refreshes reactive procs & usable tints | |
| `UNIT_SPELLCAST_SUCCEEDED` | ns.HandleSpellcastSucceeded | **State.lua**: hunter cast tracking, slam timing, weave preview, queue state | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_START` | ns.HandleSpellcastStart | **State.lua**: cast start time, GCD state, hunter cast bar anchor | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_CHANNEL_START` | ns.HandleSpellcastChannelStart | **State.lua**: channel start | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_STOP` | ns.HandleSpellcastStop | **State.lua**: clear cast, trigger SyncRangedTimerSpeed | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_CHANNEL_STOP` | ns.HandleSpellcastChannelStop | **State.lua**: clear channel | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_INTERRUPTED`/`_FAILED` | ns.HandleSpellcastInterruptedOrFailed | **State.lua**: clear cast/channel, reset weave preview | Also → HandleWeavingSpellcast (SHAMAN) |
| `UNIT_SPELLCAST_DELAYED` | ns.HandleSpellcastDelayed | **State.lua**: update cast end time | Also → HandleWeavingSpellcast (SHAMAN) |
| `PLAYER_STARTED_MOVING` | ns.isMoving = true | **UI.lua**: ns.UpdateCastZoneVisual() | |
| `PLAYER_STOPPED_MOVING` | ns.isMoving = false | **State.lua**: ns.RefreshLatencyCache(); **UI.lua**: ns.UpdateCastZoneVisual() | |
| `PLAYER_TARGET_CHANGED` | ns.RefreshEnemyTarget() | **State.lua**: enemy GUID+speed; **ClassMods.lua**: UpdateShamanFlameShockBar; **UI.lua**: ApplyVisibility | |
| `UNIT_ATTACK_SPEED` | ns.SyncMeleeTimerSpeed("mh/oh") | **State.lua**: haste rescaling | Also enemy |
| `UNIT_AURA` | ns.SanityCheckTimers() | **State.lua** + class dispatchers | |
| `UNIT_POWER_UPDATE`/`_FREQUENT` | ns.HandleRogueEnergyPowerUpdate / HandleDruidEnergyPowerUpdate | **ClassMods.lua** | ROGUE/DRUID |
| `UNIT_RANGEDDAMAGE` | ns.SyncRangedTimerSpeed(nil, true) | **State.lua** | |
| `SPELL_UPDATE_COOLDOWN` | Hunter auto-shot cooldown sync | **State.lua**: GetAutoShotCooldown, IsHunterAutoRepeatActive, SyncRangedTimerSpeed | HUNTER only |
| `UNIT_INVENTORY_CHANGED` | ns.UpdateOHBar(), ns.SanityCheckTimers() | **UI.lua**, **State.lua** | |
| `PLAYER_EQUIPMENT_CHANGED` | ns.UpdateOHBar(), ns.SanityCheckTimers(true) | **UI.lua**, **State.lua**; + HandlePaladinLibramEquipmentChanged | |
| `PLAYER_ENTERING_WORLD` | ns.OnPlayerEnteringWorld() | **State.lua**: initial sync, enemy target, class energy init, weave preview clear | |
| `SPELLS_CHANGED` | RebuildWeaveSpellCatalog() | **Weaving.lua** | SHAMAN |
| `START_AUTOREPEAT_SPELL` | ns.StartRangedSwing() | **State.lua** | HUNTER |
| `STOP_AUTOREPEAT_SPELL` | hunterAutoRepeatActive = false | **State.lua**: update cast zone visual | HUNTER |
| `PLAYER_REGEN_DISABLED` | ns.ShowBars() | **UI.lua**: ShowBars; **State.lua**: StartSanityTicker; **ClassMods.lua**: warrior rage/shield block | Combat start |
| `PLAYER_REGEN_ENABLED` | ns.HideBars() | **UI.lua**: HideBars; **State.lua**: StopSanityTicker, ResetTimer(all), class state clear | Combat end — full reset |
| `UPDATE_SHAPESHIFT_FORM` | ns.OnDruidFormChange() | **ClassMods.lua** | DRUID |

## 3. ns.* namespace surface

### Defined in `SuperSwingTimer_Constants.lua`

**DB defaults:** `ns.DB_DEFAULTS` (v77), `GetBarBackgroundAlpha/Color/Border*`, `GetBarColor/Texture/TextureLayer`, `GetRangedBarTexture`, `GetSpark*`, `GetHunterRangeHelperWidth`, `GetWeave*`, `GetOffHandBarHeight`, `GetRogueComboPointBarHeight`, `GetRogueSliceAndDiceBarHeight`, `GetIndicatorBlendMode`, `GetPlayerClassColor`, `IsMinimalMode`, `AreBarsLocked`

**Wrappers:** `GetAlignedTime()`, `GetSpellInfo(id)`, `GetUnitCastingSpellInfo(unit)`, `IsAutoShotSpell(v)`, `IsHunterCastSpell(v)`, `IsHunterActualCastSpell(v)`, `IsMultiShotSpell(v)`

**Paladin:** `GetPaladinSealFamilyByAuraName`, `GetPaladinSealFamilyBySpellId`

**Texture:** `BuildTextureLibrary()`, `ResolveTextureLayerAboveBar()`, `SetTextureLayerAboveBar()`, `GetTextureBrowserDisplayCategory()`, `GetTextureDisplayText()`, `GetTextureSummaryText()`

### Defined in `SuperSwingTimer_State.lua`

**Timer lifecycle:** `ns.timers.mh/oh/ranged/enemy { state, startTime, endTime, duration, speed, holdEnd }`, `StartSwing(slot)`, `StartEnemySwing()`, `StartRangedSwing()`, `ResetTimer(slot)`, `RescaleTimer(slot, newSpeed)`, `HasActiveTimers()`

**Speed sync:** `SyncMeleeTimerSpeed(slot, now, force)`, `SyncRangedTimerSpeed(now, force)`, `SyncAllTimerSpeeds(force)`

**Hunter:** `GetAutoShotCooldown()`, `IsHunterAutoRepeatActive(fallback)`, `IsHunterRangedPinnedByMovement(now)`, `IsHunterMeleeActive()`, `IsHunterMeleeBarVisible()`, `GetTimeUntilNextHunterRangedShot(now)`

**Handlers:** `HandleCLEU()`, `HandleSpellcastSucceeded(...)`, `HandleSpellcastStart(...)`, `HandleSpellcastChannelStart(...)`, `HandleSpellcastStop(...)`, `HandleSpellcastChannelStop(...)`, `HandleSpellcastDelayed(...)`, `HandleSpellcastInterruptedOrFailed(...)`

**State:** `RefreshLatencyCache()`, `ApplyParryHaste(slot, eventTime)`, `GetGcdDuration()`, `RefreshEnemyTarget()`, `RefreshUpdateLoop()`, `StartSanityTicker()`, `StopSanityTicker()`, `OnPlayerEnteringWorld()`, `SanityCheckTimers(force)`, `RegisterSpellcastSucceededHook(callback)`

### Defined in `SuperSwingTimer_Weaving.lua`

`InitWeaving()`, `HandleWeavingSpellcast(event, ...)`, `RebuildWeaveSpellCatalog()`, `ClearWeavePreview()`, `UpdateShamanFlameShockBar(force)`, `UpdateLightningShieldVisual()`, `UpdateShamanWindfuryIcd()`

### Defined in `SuperSwingTimer_UI.lua`

**Init:** `InitBars()`, `UpdateOHBar()`, `TestBars()`

**Render:** `OnUpdate(elapsed)` — master per-frame render:
1. UpdateRangedBar(elapsed) → fill + green/red zone + direct `explicitFraction` spark
2. UpdateHunterCastBar() → cast bar beneath ranged (own `hunterCastBar` color)
3. UpdateMeleeBar("enemy") → enemy bar
4. UpdateMeleeBar("mh") → MH bar (queue tints, cue slice, seal zone)
5. UpdateMeleeBar("oh") → OH bar
6. UpdateGcdTicker(elapsed) → GCD indicator
7. UpdateSwingFlash(elapsed) + RenderSwingFlash() (hit-only: `FireSwingLanding(slot, succeeded == true)` across CLEU & native `HandleUnitCombat`; timer-only fallbacks never flash)
8. ns.UpdateWarriorQueueTint / UpdateDruidQueueTint / UpdateHunterQueueTint
9. ns.UpdateHunterRangeHelperVisual / UpdateHunterRapidFire
10. UpdateRogueAdrenalineRush / UpdateShamanWindfuryIcd

**Styling:** `ApplyBarSize/Colors/Background*/Border*/Texture*`, `ApplySpark*`, `ApplyWeave*`, `ApplyIndicatorBlendMode`, `ApplyMinimalMode`, `ApplyVisibility`, `ApplyLockBars`, `ApplyRogueCueLayer`

**Labels/drag:** `SetBarLabelText`, `RefreshBarLabelStyles`, `ApplyHunterRangedBarLabel`, `RestoreAllBarPositions`, `GetOverlayFrame`

### Defined in `SuperSwingTimer_ClassMods.lua`

`InitClassMods()` → dispatches to Setup* for current class.

**SetupHunter()** registers: `UpdateCastZoneVisual`, `UpdateHunterQueueTint`, `UpdateHunterRangeHelperVisual`, `UpdateHunterRapidFire`, `ClearHunterCastState`, `IsHunterRangedPinnedByMovement`

**SetupWarrior()** registers: `UpdateWarriorRageBar`, `UpdateWarriorShieldBlockBar`, `UpdateWarriorQueueTint`, `ClearPendingMeleeQueueState`

**SetupRogue()** registers: `HandleRogueSliceAndDiceAura`, `HandleRogueEnergyPowerUpdate`, `UpdateRogueAdrenalineRush`

**SetupDruid()** registers: `OnDruidFormChange`, `HandleDruidEnergyPowerUpdate`, `UpdateDruidQueueTint`

**SetupPaladin()** registers: `HandlePaladinLibramEquipmentChanged`

**SetupShaman()**: weaving functions in Weaving.lua.

### Defined in `SuperSwingTimer_Config.lua`

`InitConfig()`, `ToggleConfig()`, `ResetConfigDefaults()`, `RefreshTextureRows()`

## 4. Shared ns.* state (cross-file data flow)

| Variable | Set by | Read by | Purpose |
|---|---|---|---|
| `ns.timers.mh/oh/ranged/enemy` | State.lua | UI.lua, ClassMods | Primary timer state |
| `ns.playerClass` | SuperSwingTimer.lua | All files | Current player class |
| `ns.classConfig` | SuperSwingTimer.lua | All files | Class-specific config |
| `ns.playerInCombat` | SuperSwingTimer.lua (PLAYER_REGEN_*) | UI.lua, State.lua | Combat state |
| `ns.isMoving` | SuperSwingTimer.lua | State.lua, UI.lua | Movement state |
| `ns.enemyTargetGUID` | State.lua | State.lua, Weaving.lua | Target GUID |
| `ns.casting`/`ns.channeling` | State.lua | UI.lua, ClassMods | Cast/channel in progress |
| `ns.currentCastSpellId`/`ns.currentCastStartTime` | State.lua | UI.lua, Weaving.lua | Active cast details |
| `ns.gcdActive`/`ns.lastGcdTime`/`ns.gcdDuration` | State.lua | UI.lua, ClassMods | GCD state |
| `ns.hunterAutoRepeatActive` | SuperSwingTimer.lua | State.lua, UI.lua, ClassMods | Hunter auto-shot |
| `ns.extraAttackPending` | State.lua | State.lua (StartSwing) | Extra attack suppression |
| `ns.warriorOverpowerProcUntil` | State.lua | ClassMods | Overpower window |
| `ns.preventSwingReset`/`ns.pauseSwingTime` | State.lua | State.lua (StartSwing) | Slam pause |
| `ns.SuperSwingTimerDB` | SuperSwingTimer.lua | All files via Get* | Persisted settings |

## 5. OnUpdate rendering pipeline (SuperSwingTimer_UI.lua `RunHookGuarded` + `ns.OnUpdate`)

`ns.OnUpdate` is a dispatcher: it runs `ns.OnUpdateHooks` in registration
order (CoreRenderHook first), each isolated via `RunHookGuarded` (throw ->
reported once via Diag, quarantined after 25 throws). While
`/sst diag profile` is active each hook is timed inside the guard; samples
whose `debugprofile` interval diverges from the precise clock are recorded
as skipped (foreign timer touch), quarantined hooks record skipped (reported
as `skipped` without a quarantine label, since both cases share the counter),
and `TickProfile` stops the window.

```
ns.OnUpdate(elapsed)
  +-- CoreRenderHook (hook #1): UpdateRangedBar, UpdateHunterCastBar,
  |     UpdateMeleeBar(enemy/mh/oh), UpdateGcdTicker, swing flash + fades
  +-- Class hooks (nil-guarded, registered by ClassMods Setup*):
  |     -> paladin-seal / paladin-judgement / paladin-power, warrior, druid-form/dots,
  |        hunter, rogue, shaman, utility, power-fallback, forever-maintain
  `-- Diag.TickProfile() when profiling
```

Player-aura reads during the frame go through the shared snapshot
(`ns.IteratePlayerAuras`, 0.05s TTL, `UNIT_AURA(player)` invalidation) --
see `SuperSwingTimer_ClassMods.lua`.

## 6. Dependency graph

```
SuperSwingTimer.lua (orchestrator -- depends on everything)
  +--> SuperSwingTimer_Diag.lua         (loads FIRST; no load-time deps, lazy pcall access only)
  +--> SuperSwingTimer_Constants.lua    (standalone -- no deps)
  +--> SuperSwingTimer_Glow.lua           (LibCustomGlow adapter; lazy Diag hookup)
  +--> SuperSwingTimer_State.lua        (depends on Constants)
  +--> SuperSwingTimer_Weaving.lua      (depends on Constants, State)
  +--> SuperSwingTimer_Hooks.lua        (OnUpdate hook registry; depends on ns only)
  +--> SuperSwingTimer_UI.lua           (depends on Constants, State, Hooks, Diag profiler)
  +--> SuperSwingTimer_ClassMods.lua    (depends on Constants, State, UI, Hooks)
  +--> SuperSwingTimer_CooldownHUD.lua  (depends on Constants, State)
  +--> SuperSwingTimer_Config.lua       (depends on Constants, UI, Diag summary)
  +--> SuperSwingTimer_Migrations.lua   (DB migrations up to v77; depends on Constants)
  +--> SuperSwingTimer_SoD.lua          (isolated; additive Era tables)
  `-- SuperSwingTimer_Forever.lua      (loaded last; wraps legacy updaters)
```
*(Dev-only `types/wow_luals_meta.lua` provides `luals` FrameXML/API types and is never loaded by `.toc`.)*


## 7. WoW Forever aura module (SuperSwingTimer_Forever.lua)

Loaded last, after `SuperSwingTimer_SoD.lua`. It is inert on every non-Forever
client (`ns.isForever == false`): no frames are created and the classic icon
groups run unchanged.

- `ns.isForever` — `C_SwingTimer` + `Enum.PlayerSwingType` present.
- `ns.hasAuraContainer` — `C_AuraContainerUtil` + the AuraContainer sort enums present.
- `ns.IsAuraDataSecret()` — `C_Secrets.ShouldAurasBeSecret()`, fail closed on error.
- `ns.GetSpellAuraSecrecy(id)` / `ns.IsSpellAuraReadable(id)` — per-spell secrecy.
- `ns.InitForeverAuraIcons()` — creates `AuraContainer` groups for player buffs
  (`HELPFUL`, 181s cap), target debuffs (`HARMFUL|PLAYER`, with native
  `AddPandemicRegion` cyan refresh highlight), class utility (`HELPFUL`, no
  `maxDuration` so permanent Aspects/auras like Aspect of the Beast render),
  and single-slot stance (`AddAuraSlot`), each using
  `candidateFilters.includeSpellIDs` from `ns.FOREVER_*_SPELLS`. The client
  matches auras and fills the buttons; no AuraData field is read by addon code.
- `foreverGlowHost` — single shared `AnimationGroup` drives all expiring glow
  overlays in lockstep at 20 Hz (`0.05 s`) + `UNIT_AURA`/`PLAYER_TARGET_CHANGED`
  instant & next-frame sync; overlays anchor via `SetAllPoints(auraFrame)`.
- `ns.UpdateForeverReactiveProcs()` — renders inline reactive procs
  (Counterattack, Mongoose Bite, Overpower, Revenge, Victory Rush, Execute,
  Riposte) on `DIALOG` strata via `C_SpellActivationOverlay` + `IsSpellUsable`.
- `ns.RefreshForeverUtilityAnchor()` — immediately repositions `ns.foreverAura.utilityContainer` using `ns.GetHudGroupOffset("classUtility")` so Move Mode dragging updates the Forever Class Utility HUD live.
- `ns.UpdateForeverAuraIcons(elapsed)` — throttled (0.15 s) show/hide, icon-size
  and anchor maintenance; never reads aura data.
- On Forever the legacy icon updaters are wrapped (`WrapLegacyIconUpdaters`):
  they stand down only while `ns.foreverNativeAuraIcons` is set AND aura data
  is actually secret; with readable aura data the classic groups keep
  rendering (preserving cooldown-only icons the native lists omit).
- `ns.debuffStackIconOffset` (written by ClassMods `RestackDebuffBars`) is the
  shared anchor offset for both the classic and native icon rows.

**Key architectural rules:**
- Constants.lua has zero dependencies — every other file depends on it.
- State.lua and UI.lua have no mutual dependency — both only read ns.* the other writes.
- ClassMods.lua writes ns.* functions called only after InitClassMods returns (nil-guarded with `if ns.Xxx then ns.Xxx() end`).
- Config.lua only reads ns.* values; it never writes timers or timer state directly.
