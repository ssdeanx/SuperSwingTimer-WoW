# SuperSwingTimer Project Memory Index

> High-signal project index for SuperSwingTimer (Classic Era `11509`, TBC Anniversary `20506`, Titanforge `38002`, and WoW Forever `16001`).

## Overview & Addon Identity

- **Name**: SuperSwingTimer
- **Current Version**: `v0.4.9` (DB schema migration `v77`)
- **Author**: AcidBomb
- **Target Clients**: Classic Era / SoD (`11509`), TBC Anniversary (`20506`), Titanforge WotLK (`38002`), and WoW Forever (`16001`).
- **Core Purpose**: Ultra-accurate melee, ranged, and target swing timers with class-specific power/debuff/4-trap bars, spell-weaving assistance, 3-HUD system (Main rotation HUD, 6-icon Cooldown HUD, movable Class Utility HUD), native Forever aura rows, and Obsidian Studio `860×1080` 2-column class-filtered settings dashboard.

## Core File Index (17 Files)

| File | Role |
| :--- | :--- |
| [SuperSwingTimer.toc](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer.toc) | TOC metadata, four-interface support, file load order. |
| [SuperSwingTimer_Diag.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Diag.lua) | Diagnostics console: capture counts memoized (0.25s TTL, capture-version invalidated) while checks run fresh per report, re-entrancy-guarded capture with lazy handler re-chain, 300-entry trace ring with pre-error context (`/sst diag trace`), per-hook profiler with precise-clock timer cross-check. Loads first; stays load-independent. |
| [SuperSwingTimer_Constants.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Constants.lua) | Client family detection, secret-value guards (`---@secret-guard` annotated), colors, dimensions, sound IDs, DB defaults (schema `v77`). |
| [Media/SuperSwingTimer_Media.lua](file:///home/sam/SuperSwingTimer-WoW/Media/SuperSwingTimer_Media.lua) | Status bar, spark, logo, and border texture registrations. |
| [SuperSwingTimer_Glow.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Glow.lua) | `LibCustomGlow` wrapper and icon/bar glow helpers. |
| [SuperSwingTimer_State.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_State.lua) | Swing timer state machine (MH, OH, Ranged), `PLAYER_SWING` + `UNIT_COMBAT` sync, pause/resume, `HasActiveTimers`. Typed public surface (`---@param/@return`); handlers accept secret payloads as `any` and scrub inside. |
| [SuperSwingTimer_Weaving.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Weaving.lua) | Shaman spell-weaving calculations, live cast/haste/Maelstrom scaling, clip detection. |
| [SuperSwingTimer_Hooks.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Hooks.lua) | Combat log and spellcast event routing, swing resets, auto-shot gating. |
| [SuperSwingTimer_UI.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_UI.lua) | Primary swing bars, Hunter 15px Auto Shot cast bar, spark position, Move Mode, scaling. |
| [SuperSwingTimer_ClassMods.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_ClassMods.lua) | Class modules, unified 14px power bar, debuff bars, Hunter 4-slot Armed Trap Bar (Immolation/Explosive/Freezing/Frost) & deadzone cue, movable Class Utility HUD, buff icons. |
| [SuperSwingTimer_CooldownHUD.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_CooldownHUD.lua) | Centered dynamic Main HUD (rotation) & 6-icon-default Cooldown HUD (major cooldowns), 5s ready glow, reactive `C_SpellActivationOverlay` proc glow, secret-safe DurationObject path. |
| [SuperSwingTimer_Config.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Config.lua) | Obsidian Studio `860×1080` 2-column class-filtered 9-tab dashboard, Blizzard AddOns launcher, `/sst` slash commands. |
| [SuperSwingTimer_Migrations.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Migrations.lua) | SavedVariables migration pipeline (`ns.DB_CURRENT_VERSION = 77`, `ns.MigrateDB`). |
| [SuperSwingTimer.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer.lua) | Addon lifecycle, calls `ns.MigrateDB()`, event registration and dispatch. |
| [SuperSwingTimer_SoD.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_SoD.lua) | Season of Discovery rune matrices across all 9 classes, aura maps, spell definitions. |
| [SuperSwingTimer_Forever.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Forever.lua) | WoW Forever (`16001`) isolated native AuraContainer buff/debuff/utility/stance rows, synchronized host-driven 5s curve glow, native debuff `AddPandemicRegion` refresh highlight, inline reactive procs (incl. Warrior Execute), `UIParent`-parented Cheetah/Pack warning, Maelstrom & Slam rules, Skyborne & all-race racials. |
| [SuperSwingTimer_Tests.lua](file:///home/sam/SuperSwingTimer-WoW/SuperSwingTimer_Tests.lua) | Headless-suite test cases loaded by `run_tests.lua` (not loaded by production TOC). |
| [run_tests.lua](file:///home/sam/SuperSwingTimer-WoW/run_tests.lua) | Standalone CLI test execution runner with mock WoW 5.1/Classic/Forever environment (**358 tests**). |

## Key Architectural Decisions

1. **Unified Power Bar**:
   - Single frame `SuperSwingTimerPlayerPowerBar` (`ns.playerPowerBar`) used across all classes at standardized 14px height (`ns.POWER_BAR_HEIGHT = 14`).
   - Rage (Warrior), Energy (Rogue/Druid), Mana (Paladin/Shaman/Hunter/Druid). Dynamic shapeshifting supported.
   - Warrior Execute indicator: texture 5308 with red pulse glow at $\le 20\%$ target HP; text label hidden.
2. **Debuff Bars**:
   - Standardized 8px height (`ns.DEBUFF_BAR_HEIGHT = 8`) with matching 8x8 outside-left icon anchoring (`RIGHT`, `bar`, `LEFT`, -2, 0) with `0.07-0.93` texture coordinates.
   - Bars align 100% with the swing bar width at $X=0$. Stack upward with 2px gap via `RestackDebuffBars()`.
3. **Buff & CD Icons**:
   - Timer text centered strictly **above** the icon (`"BOTTOM", icon, "TOP", 0, 2`, centered justify).
   - Only stack count text appears over the icon face (`"BOTTOMRIGHT"`, 11pt, outline, white text).
4. **Shaman Spell-Weaving**:
   - Live cast duration dynamically resolved via `GetSpellInfo(spellId)`.
   - Real-time scaling from active haste buffs and SoD Maelstrom Weapon (20%/stack, instant at 5 stacks).
   - Over-bar spark overlay visible only while casting; Shaman blue if safe, bright red if clipped.
5. **Shared Player-Aura Snapshot** (`SuperSwingTimer_ClassMods.lua`, since v0.4.5):
   - `ns.IteratePlayerAuras` builds one helpful-aura scan per 0.05s TTL (40 preallocated slots), rebuilt once on backwards clock jumps, invalidated eagerly on `UNIT_AURA(player)`; secret mode returns nil and every consumer gates its direct-scan fallback on `IsPlayerAuraDataSecret()`.
   - All tracked-icon getters match against it (`GetTrackedSpellRemaining` + 10 migrated consumers); Lightning Shield charge count comes from the same scan.
   - Trap spellbook probes cached 1s (`ns.InvalidateTrapKnownCache` on spellbook-affecting events); a throwing probe or a failed spellbook lookup leaves the result uncached while the candidate loop still checks later IDs (e.g. 13813 after 13795).
6. **Diagnostics Capture-Count Memo + Trace** (`SuperSwingTimer_Diag.lua`):
   - `collectCaptureCounts` is memoized (0.25s TTL, invalidated by `captureVersion` on every capture); `runChecks` is NOT cached and each `BuildReport` (including both calls from `D.Export`) runs fresh checks against live state.
   - 300-entry trace ring; new captures freeze the prior 8 entries as `context`; `/sst diag trace [n]`; `worst:` summary line; perf CPU reads `unknown (script profiling off)` instead of a fake zero.
   - Profiler cross-checks the single-slot `debugprofile` timer against `GetTimePreciseSec`; diverged samples record as skipped. The tamper test advances the mock precise clock with the burn: a slow hook with synchronized clocks records, a hook that resets mid-run skips. Skipped rows are labeled `skipped` / `never sampled` (not `quarantined`), since the counter covers both quarantine and clock-mismatch skips. `D.Record` is re-entrancy-guarded and lazily re-chains the error handler.
7. **Spark Scaling Convention** (`SuperSwingTimer_UI.lua`):
   - Spark width/height settings are UNSCALED base pixels in the DB (v76); every application site scales via `ns.Scale()` and clamps height to the bar. Stored values never scale.
8. **Dual-Analyzer Gate** (`wowlua_ls` + `lua-language-server`, updated 2026-12-30):
   - Public and local surfaces annotated (`---@param/@return`, standard multi-return aura/cast contracts, `@class` state/bar/icon/trap tables, `---@secret-guard`).
   - `.wowluarc.json` ignores `run_tests.lua`, `SuperSwingTimer_Tests.lua`, and `types/` so `wowlua_ls check .` runs in-place with **99.7%** coverage, **0 errors**, and **8 baseline `unused-function` warnings**.
   - `.luarc.json` loads `types/wow_luals_meta.lua` via `workspace.library`, ignores `run_tests.lua` + `SuperSwingTimer_Tests.lua`, and keeps `"diagnostics": { "disable": [] }` empty; `lua-language-server --check . --checklevel=Warning` runs in-place with **0 errors, 0 warnings**.

## Topic References

- [Architecture & Runtime Details](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/architecture.md)
- [Melee Swing Engine & Combat Mechanics](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/swing_engine.md)
- [Hunter Ranged Engine & Auto Shot](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/ranged_engine.md)
- [Class Systems, Power Bar & Icons](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/class_systems.md)
- [Shaman Spell-Weaving Engine](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/weaving.md)
- [Season of Discovery Mechanics](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/sod_mechanics.md)
- [SavedVariables & Migration Engine](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/config_and_migrations.md)
- [Performance Guidelines & Gotchas](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/performance_and_gotchas.md)
- [Development & Quality Standards](file:///home/sam/SuperSwingTimer-WoW/.omg/memory/standards.md) (includes `wow-ui-source` API research guide)

## Blizzard API Research (wow-ui-source)

- **Primary Source**: Community-maintained mirror of Blizzard's FrameXML and interface code: [github.com/Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source).
- **Branches to Target**:
  - `classic_era`: Use for Classic Era / Season of Discovery (`1.15.x`).
  - `classic` / `bcc`: Use for Burning Crusade Classic / TBC Anniversary (`2.5.6`).
  - `live`: Use for modern retail reference.
- **Key Inspection Paths**:
  - `Interface/FrameXML/`: Core frame behaviors (`Constants.lua`, `UnitPower.lua`, `UIParent.lua`, `PowerBarColor`).
  - `Interface/SharedXML/`: Shared utilities (`C_Spell`, `C_UnitAuras`, math and table libraries).
  - `Interface/AddOns/Blizzard_APIDocumentationGenerated/`: Official Blizzard API documentation files with typed parameters, return signatures, and event payloads.
  - `Interface/FrameXML/GlobalStrings.lua`: Localized tokens, global strings, and format specifiers.

## Active Rule Packs

- [Classic Compatibility Rule Pack](file:///home/sam/SuperSwingTimer-WoW/.omg/rules/classic_compatibility.md) (`alwaysApply: true`)
- [UI & Typography Standards Rule Pack](file:///home/sam/SuperSwingTimer-WoW/.omg/rules/ui_standards.md) (`globs: ["SuperSwingTimer_ClassMods.lua", "SuperSwingTimer_UI.lua", "SuperSwingTimer_Weaving.lua"]`)
