# **Super Swing Timer <span style="color:#00ccff">v0.4.1</span>**

---

A fast, customizable **Main Hand**, **Off Hand**, **Ranged**, and **Enemy** swing timer for World of Warcraft Classic and WoW Forever clients — with class-specific rotation helpers, target debuff bars, a unified player power bar, and an Obsidian Studio `800×1100` settings dashboard.

---

****<span style="color:#00ccff">Discord:</span>**** **[https://discord.gg/nnbN4Naad](https://discord.gg/nnbN4Naad)**

---

**<span style="color:#2ecc71">16,000+ downloads</span>** — thank you to everyone using the addon and reporting feedback! If you have any issues, please report them in the discord channel.

---

## What's New in v0.4.1

- **Independently draggable HUD groups.** The main cooldown row, the utility split group (right of the bars), and the class-utility long-buff row (left of the bars) each have their own dashboard lock toggle and can be dragged on their own overlay in Move Mode, keeping their own saved offsets.
- **Cooldown sizing controls.** Match the icon size to the power-bar width, toggle the bevel zoom, adjust the icon border thickness, space the class-utility row, hide individual utility spells, and space the Forever native aura rows.
- **Rogue energy-tick phase is proved, not guessed.** The 2s tick bar now derives its phase from observed gains (known proc grants never re-anchor it) and hides while the phase is unprovable.
- **Correctness pass across the engines.** A running GCD is no longer re-stamped by later casts and is polled on cooldown updates (with the right probe spell on classic clients); parry haste fires on WoW Forever; the hunter no-clip verdict now actually tints the cast bar; an unresolved weave cast hides its markers; a guessed enemy speed names the target instead of faking a countdown; traps clear by detecting their effect aura; a failed combo-point read shows the unknown face; and a throwing update hook can no longer break the rest of the frame.

---

## What's New in v0.4.0

- **Class Utility row + Hunter Trap icons.** Long class buffs (shouts, blessings, caster self-buffs, flasks) moved into a dedicated utility row left of the bars, with a native Forever container hand-over; Hunter fire/frost trap icons joined the row with cooldown sweeps, a vertical placed-duration bar, and Forever spring detection via `TrapCooldownVerdict`.
- **Combo points resurrected, weapon enchants, centre proc alerts.** Rogue + Feral combo-point strip (segments/pips/bar styles), poison/imbue icons beside the Main Hand bar, and icon-only centre proc callouts (Overpower, Riposte, missing poison/imbue, pet reminders) each gained their own toggles.
- **Cooldown HUD items, completeness, and visuals.** Trinket and consumable slots, the full racial/utility catalog, split-utility mode, a power-cost ghost segment, GCD expiry markers, and resource/range tints — with the decision logic pinned by boundary tests.
- **Totems, pooling tint, Shred icon, cast bar, DK runes.** Shaman totem duration icons, Rogue pooling wash, Feral Shred affordability icon (Classic), an opt-in generic cast/channel bar, and a six-pip DK rune row.
- **Correctness pass.** Cast-time API misuse fixed (slam + weave read the real cast-time fields), a nil-global glow call forward-declared, Forever utility hand-over restored, weapon-swap swing restarts, swing landing-drift fixes, and secret-value guards throughout — Classic Era behavior kept byte-identical where the fix was Forever-only.

---

## What's New in v0.3.9

- **Hunter 2-Slot Armed Trap Bar (Fire + Frost).** Tracks one **Fire Trap** (Immolation / Explosive) and one **Frost Trap** (Freezing / Frost) simultaneously for their 60-second arming window with a 5-second expiring glow, automatic hide when the triggered debuff lands on your target, and secret-safe handling on WoW Forever.
- **Hunter Deadzone Audio Alert (5–8 yd) & Aspect of the Pack Warning.** Optional combat audio cue (`hunterDeadzoneSound`, off by default) when stepping into the 5–8 yard deadzone while melee weaving, plus combat daze-warning glow on the Forever stance icon for **Aspect of the Pack** alongside **Aspect of the Cheetah**.
- **Forever Hunter & Shaman Cooldown HUD + Reactive Proc Glow.** Added **Strider Kick**, **Mongoose Bite**, **Counterattack**, **Summon Hawk**, **Volley**, **Immolation Trap**, **Explosive Trap**, and **Frost Trap** for Hunters, **Overpower**, **Victory Rush**, and **Spearing Strike** for Warriors, **Holy Strike** and **Holy Shock** for Paladins, **Shank** for Rogues, **Primal Bite** (`407995`, Forever) vs **Skull Bash** (`407995`, non-Forever) for Druids, plus Forever **Fire Nova** (`408341`) for Shamans. Reactive procs (such as **Expose Prey → Mongoose Bite**, **Overpower**, and **Victory Rush**) now light up immediately via secret-safe `C_SpellActivationOverlay`.
- **Tighter Forever Swing Sync & Raptor Strike Fix.** `UNIT_COMBAT` swing resolution now filters non-physical `schoolMask` and `RESIST`, uses a latency-adjusted due window, resolves only the single closest due melee slot, and flushes un-fired prior landings on the next `PLAYER_SWING`. Also fixed Hunter **Raptor Strike** yellow tint sticking after ranged→melee transitions and eliminated the 20 Hz `ApplyVisibility` thrash.
- **Fire Trap IDs, Forever Continuous Energy & HUD Idle Sleep.** Separated Immolation Trap (ranks 1–5 + DoT effect IDs) from Explosive Trap (ranks 1–3 + DoT effect IDs), gated off the 2-second Rogue/Druid energy tick bar on WoW Forever (which uses continuous energy regeneration), and fixed the Cooldown HUD 20 Hz ticker staying awake when idle on Forever. Suite count is **245/245**.

---

## What's New in v0.3.8

- **Settings can no longer fail to save mid-apply.** Each settings write now checks the saved table it is about to write, and the load-time migration always hands back a real table, so a client that provides no saved data can no longer abort an apply pass and leave bars half-styled or half-sized.
- **Class detection is secret-safe on WoW Forever.** Buff and debuff icon rows, and the combat timer sweep, now only look up a class table with a genuine, non-secret class token — Forever's identity-restricted `UnitClass` can return a secret value, and indexing a table with one throws exactly when you are in combat.
- **Hardened test suite.** Every case that touches saved settings checks the table before its first read or write and fails loudly instead of dereferencing nothing; suite count is **232/232**.
- **Cleaner analyze pass.** The project's `wowlua_ls` (v0.39) report went from **270 errors to 0**, and its config now points at this repo's real `Lib/` library roots, so vendored code stops being reported as addon code.

---

## What's New in v0.3.7

- **Centered Class Cooldowns HUD (`/sst cd`).** Automatically tracks important class cooldowns (including **Arcane Shot**, **Aimed Shot**, and **Multi-Shot** for Hunters, plus Warrior, Paladin, Rogue, Shaman, Druid, Mage, Priest, and Warlock cooldowns) in a clean centered row tucked directly under your Power Bar (`4px` spacing, or drag anywhere when unlocked).
- **Only Shows What You Actually Know.** While leveling or changing specs and runes, icons appear automatically as you learn each ability and remain symmetrically balanced (`25×25px` flush icons by default, with sliders for icon size, spacing, vertical gap, and icons per row).
- **Dark-to-Light Swipe & 5-Second Ready Glow.** Unlike buff and debuff icons, cooldown icons start dark when used and fill clockwise back to full brightness as they recover, then light up with a **gold glow during the final 5 seconds** before coming ready.
- **Redesigned `800×1100` Dashboard (`/sst`).** Rebuilt settings into a clean dark-and-cyan sidebar dashboard with 9 organized tabs, cross-tab search with live match counts, our custom logo theme, every advanced class/color/Forever option exposed, and a lightweight **Super Swing Timer** launcher page inside **Menu → Options → AddOns**.
- **Built-In Diagnostics & Live Error/Warning Alerts (`/sst diag`).** Opens directly into a full Diagnostics Console inside `/sst` showing your live client mode, swing & cooldown status, secret-value compatibility, and any captured Lua errors, warnings, or blocked actions—with instant chat notifications whenever a new addon error, warning, or taint block occurs.
- **Full Classic, TBC, Titanforge & WoW Forever Separation.** Keeps Classic Era / SoD, TBC Anniversary, Titanforge WotLK, and WoW Forever combat/secret rules cleanly isolated so classic clients never break while Forever stays protected against restricted combat data.

---

## What's New in v0.3.6

- **One 5-second expiring glow on every buff and debuff icon.** The class icon rows used to run two different windows: the gold pulse overlay covered the final 4 seconds, but the `LibCustomGlow` animation covered only the final 2, so the animation stopped two seconds early. Player buffs and target-debuff entries on every class row now share a single 5-second window.
- **The native Forever rows match the same window.** Buff/proc and target-debuff aura rows widen from 4 seconds to 5, both driven by one `FOREVER_AURA_GLOW_SECONDS` constant, and the **Aura Expiring Glow (5s)** toggle reads its label from that module instead of a hardcoded literal.
- **A restricted buff-button level can no longer silently kill the glow.** The Forever glow overlay read the aura button's frame level and did arithmetic on it inside the same `pcall` that draws the rim. `GetFrameLevel` is a secret aspect on Forever, so a restricted button could raise there and leave an overlay with alpha but no rim — an icon that looks like it just doesn't glow. The setup is now three isolated steps, the level is scrubbed through `ns.SafeNumber` with a constant fallback, and each overlay updates inside its own `pcall` so one failing entry cannot leave the following rows dark. `/sst diag auraGroup` now prints `glowFail=<rim>/<update>` when either happens.

---

## What's New in v0.3.5

- **Forever Aura 4-second expiring glow.** Native Forever buff/proc and target debuff aura icons now glow gold during their final 4 seconds using a secret-safe `C_CurveUtil.CreateCurve()` step curve evaluated against `StatusBar:GetTimerDuration()` (`durationBar` / invisible proxy `StatusBar`) on an external `UIParent`-owned overlay (toggled by **Aura Expiring Glow** and `/sst glow`). The window was 4 seconds here and is 5 seconds from v0.3.6, matching the class icon rows.
- **Event-driven Hunter Range Helper (`hunterRangeHelperBar`).** Registers `PLAYER_SWING_RANGE_UPDATE` + `C_SwingTimer.EnableRangeCheck` on native swing clients even when Blizzard's default swing bars are hidden, adds `C_Spell.IsSpellInRange` and spell ID fallbacks (`2974` / `2973` / `75` / `3044`), updates immediately on movement/target/range changes, and replaces the experimental Forever bottom distance bar cleanly.
- **Paladin Seal-Twist Bar Mechanics.** Upgraded the Paladin twist zone with `SwedgeTimer`-style dynamic states: **Don't Twist** impossible-twist warning (GCD + calibrated lag > remaining swing), 2-seal armed pulse, inside-window highlight, attempt flash, optional bar glow, configurable **Dynamic Twist Padding** (`0.4s` + `0.7×` latency, `0.2s` on SoD), and non-wrapping reseal/Judgement markers.
- **Render, Event & Allocation Optimizations.** Consolidated all 6 class buff-icon updaters into a zero-allocation shared helper, debounced `SetUpdateEnabled` transitions, and added frame-property/geometry/RGBA caching across swing bars, labels, GCD ticker, power bar, Forever glow host, and Hunter range helper.

---

## What's New in v0.3.4

- **Exact Hunter target-distance bar (Forever only).** The bar under the power bar now reads the **exact distance** to your target instead of a range band. It is **full through melee reach (1–5 yd)** and empties linearly out to **41 yd** (35 yd Auto Shot + 6 yd Hawk Eye). Distance comes from the creature distance API when available, then `UnitDistanceSquared` (only when the client confirms it range-checked the unit — an unchecked reading is `0`), then exact `UnitPosition` map coordinates. Colours follow the distance: green 1–5 yd, yellow 5–8 yd dead zone, blue 8–41 yd, grey beyond.
- **The distance bar no longer sticks grey.** When every client range check returns nil in restricted encounters, the bar used to fall back to "out of range" and paint a nearby target grey; the exact reading now decides the colour and the fill.
- **Buff and debuff icons are both 30×25 (Forever only).** The proc row used to render 23×18 and the target-debuff row a hardcoded 22×22; both now share one 30×25 shape driven by the configured width, so a custom slider value keeps the aspect. The debuff row also gains the cooldown sweep the buff row already had, while keeping its 3 px duration bar.
- **Stability pass, no behaviour change intended.** The class modules (Retribution Paladin, Warrior, Enhancement Shaman, Druid, Hunter, Rogue) now guard their alternative-spell-id lookups, cooldown-duration comparisons and the Seal of Vengeance match. When the values are present the results are identical to v0.3.3.
- **Melee bar renderer guarded.** A slot without a timer can no longer raise on a render tick; the bar simply resets its display.
- **`/sst diag` perf block hardened.** Frame rate, addon memory and addon CPU readings are coerced with `tonumber` before formatting, so an unexpected return type can no longer raise inside the `perf` check.
- **DB migration and event registration guarded.** Colour migration falls back cleanly if the default palette is unavailable, and power-class events only register once the player class is known.
- **Everything else from v0.3.3 remains:** the reordered Forever aura stack, slimmer buff proc icons, the larger stance/aspect icon, and the `auraGroup` / `maelstrom` / `weave` diagnostics.

---

## Client Availability

| Client Version | TOC Interface | Swing Bars | Enemy Swing Bar | Class Helpers, Auras & Debuffs | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Classic Era & Season of Discovery** | `11509` | <span style="color:#2ecc71">**Full Support**</span> | <span style="color:#2ecc71">**Supported**</span> | <span style="color:#2ecc71">**Full Support**</span> (incl. SoD Runes) | <span style="color:#2ecc71">**Ready**</span> |
| **TBC Anniversary Edition** | `20506` | <span style="color:#2ecc71">**Full Support**</span> | <span style="color:#2ecc71">**Supported**</span> | <span style="color:#2ecc71">**Full Support**</span> | <span style="color:#2ecc71">**Ready**</span> |
| **Titanforge (WotLK Classic)** | `38002` | <span style="color:#2ecc71">**Full Support**</span> | <span style="color:#2ecc71">**Supported**</span> | <span style="color:#2ecc71">**Full Support**</span> | <span style="color:#2ecc71">**Ready**</span> |
| **WoW Forever** | `16001` | <span style="color:#2ecc71">**Full Support**</span> (native timer) | <span style="color:#e67e23">**When combat log is readable**</span> | <span style="color:#2ecc71">**Supported**</span> (native aura rows) | <span style="color:#00ccff">**Ready**</span> |

> **WoW Forever:** Super Swing Timer uses the client's native swing timer for Main Hand, Off Hand and Ranged, and the client's native aura display for player buffs and your own target debuffs. Restricted combat values are displayed by the client where required; the addon never guesses a hidden value. A **Hide Blizzard Swing Bars** toggle (on by default on Forever) hides Blizzard's own swing bars and restores your original setting when unchecked.

---

## Quick Start & Slash Commands

Type `/sst` in chat to open the settings window. Bars stay hidden out of combat during normal play and appear automatically when you enter combat, start Auto Shot, or open `/sst`.

| Command | Action |
| :--- | :--- |
| `/sst` or `/super` | Open or close the **Super Swing Timer** `800×1100` settings dashboard |
| `/sst <tab>` | Open a specific tab (`general`, `sizing`, `visuals`, `colors`, `class`, `cooldowns` / `cd`, `forever`, `diagnostics`) |
| `/sst move` or `/sst unlock` | <span style="color:#2ecc71">**Unlock bars**</span> and display draggable anchor overlays |
| `/sst lock` | <span style="color:#e67e23">**Lock bars**</span> in their current position and save |
| `/sst test` | Toggle a **20-second animated preview** of all active bars and cooldown icons |
| `/sst glow` | Toggle `LibCustomGlow` proc and expiring-icon animations on/off (icon rows glow over their final 5 seconds) |
| `/sst reset` | Reset all settings and bar positions to factory defaults |
| `/sst diag` | Print a health & diagnostics summary (`/sst diag full` for all subsystems, `/sst diag ui` to open the Diagnostics tab) |

---

## Installation

1. Download the latest release ZIP from [GitHub Releases](https://github.com/ssdeanx/SuperSwingTimer/releases).
2. Extract the archive into your client's `AddOns` folder so the path matches:
   - **Classic Era / SoD**: `World of Warcraft\_classic_era_\Interface\AddOns\SuperSwingTimer\`
   - **TBC Anniversary**: `World of Warcraft\_anniversary_\Interface\AddOns\SuperSwingTimer\`
   - **Titanforge**: `World of Warcraft\_classic_titan_\Interface\AddOns\SuperSwingTimer\`
   - **WoW Forever**: `World of Warcraft\_classic_forever_\Interface\AddOns\SuperSwingTimer\`
3. Launch the game or `/reload`.

---

## Class Highlights

| Class | Supported Bars & Visuals | Key Rotation Helpers |
| :--- | :--- | :--- |
| **<span style="color:#abd473">Hunter</span>** | Ranged + Linked MH + Cast Bar + Range Helper + Aspect Icon + CD Icons + 7 Debuff Bars | Auto Shot cooldown sync, **Steady Shot / Aimed Shot** no-clip coloring (with TBC 0.5s grace period & trailing latency slice), yellow **Raptor Strike** queue tint, **4-state Range Helper** (Melee / Sweet Spot / Ranged / Out of Range), missing-aspect combat warning, and 7 target debuff bars (Serpent Sting, Wing Clip, Concussive Shot, Traps). |
| **<span style="color:#c79c6e">Warrior</span>** | MH + OH + Shield Block Bar + Rage Bar + CD Icons + Debuff Bars | **Heroic Strike** (yellow) and **Cleave** (green) queue tints on MH, **Slam** pause/extend timing with live cast bar (Forever: no delay with Improved Slam), **Shield Block** duration bar, **Overpower** proc glow, `EXEC` badge in Execute range, plus **Deep Wounds** and **Sunder Armor** target debuff bars. |
| **<span style="color:#fff569">Rogue</span>** | MH + OH + SnD Bar + Energy Tick + Energy Bar + CD Icons + Debuff Bar | Latency-adjusted red **Sinister Strike** landing window at the end of MH, slim **Slice and Dice** duration bar, vertical 4px **2s Energy Tick** bar with energy-cap warning tint, **Adrenaline Rush** bar, and **Rupture** target debuff bar. |
| **<span style="color:#f58cba">Paladin</span>** | MH + Mana Bar + CD Icons + Debuff Bars | Aura-aware **Seal Twist Zone** (proportional red tail for `0.4s + latency` on Seal of Command / Blood / Martyr) with a GCD-aware reseal marker line, **Reckoning** stack badge, and **Judgement** / **Seal of Vengeance** target debuff bars. |
| **<span style="color:#0070de">Shaman</span>** | MH + OH + Shield Charges + Mana Bar + CD Icons + Debuff Bar | **Weave Assist** for Lightning Bolt, Chain Lightning, Healing Wave, Lesser Healing Wave, and Chain Heal (auto-resolving highest known rank; **Forever: Maelstrom Weapon, Lightning Bolt only**), moving active-cast spark, **3-charge Lightning/Water Shield** tracker, **Windfury** ICD tracking, and **Flame Shock** debuff bar. |
| **<span style="color:#ff7d0a">Druid</span>** | Feral MH + Form Power Bar + Energy Tick + CD Icons + Debuff Bars | Instant Cat/Bear form swing resets, bear-yellow **Maul** queue tint, Cat **2s Energy Tick** helper, **Clearcasting** proc tracking, dynamic form-switching power bar (Rage / Energy / Mana), and **Rip**, **Rake** and **Lacerate** target debuff bars. |

- **<span style="color:#e74c3c">Enemy Swing Bar</span>** *(All Classes)*: Tracks your current hostile target's main-hand swing timer in red whenever the combat log is available.

---

## Understanding Bar Colors

| Bar / Indicator | Default Color | What It Means |
| :--- | :--- | :--- |
| **Main Hand / Off Hand / Ranged** | <span style="color:#40b8ff">**Class Blue**</span> *(or Class Color)* | Active weapon or Auto Shot swing progress |
| **Hunter Safe Zone** | <span style="color:#2ecc71">**Green**</span> | Safe to move before Auto Shot locks in |
| **Hunter Clip / Red Zone** | <span style="color:#e74c3c">**Red**</span> | Auto Shot wind-up window — stand still to fire |
| **Hunter Cast Bar** | <span style="color:#59a6f2">**Light Blue**</span> | Live Steady / Aimed / Multi-Shot cast progress beneath the ranged bar |
| **Hunter Range Helper** | <span style="color:#2ecc71">**Green**</span> / <span style="color:#f1c40f">**Yellow**</span> / <span style="color:#3498db">**Blue**</span> / <span style="color:#95a5a6">**Gray**</span> | Melee / Deadzone (Sweet Spot) / Ranged / Out of Range |
| **Next-Melee Queue (HS / Maul / Raptor)** | <span style="color:#f1c40f">**Yellow**</span> *(Cleave: <span style="color:#2ecc71">**Green**</span>)* | Next-melee ability is queued on your next main-hand swing |
| **Rogue Sinister / Paladin Twist Tail** | <span style="color:#e74c3c">**Red Right-End Slice**</span> | Optimal latency-adjusted window to press Sinister Strike or twist seals |
| **Enemy Swing Bar** | <span style="color:#e74c3c">**Red**</span> | Current hostile target's main-hand swing cooldown |

---

## Customization & Settings (`/sst`)

```text
+------------------------------------------------------------------------------+
| Super Swing Timer v0.4.1          [ Unlock Bars ]  [ Preview 20s ]     [ X ] |
+--------------------+---------------------------------------------------------+
| [Search settings]  |                                                         |
| > Overview & Bars  |  Global Scale, Bar Visibility, Minimal & Lock Toggles   |
| > Sizing & Layout  |  Widths, Heights, Power Bar Height, Vertical Gaps       |
| > Textures & Spark |  SharedMedia Bar Textures, Spark & Weave Layers         |
| > Colors & Seals   |  MH/OH/Ranged/Enemy, GCD Ticker & Per-Seal Colors       |
| > Class Modules    |  Paladin Twist, Hunter Range, Warrior, Rogue, Shaman    |
| > Class Cooldowns  |  Centered Cooldown HUD, 25x25 Icons, 5s Glow & Spells   |
| > Forever & SoD    |  WoW Forever Native Aura Rows & SoD Rune Options        |
|--------------------+                                                         |
| > Diagnostics      |  Live Checks, Errors/Warnings/Taints, Tests & Profiler  |
| > Reset & Info     |  Addon Version Overview & Factory Defaults Reset        |
+--------------------+---------------------------------------------------------+
```

- **Global Scale (`0.5x` – `3.0x`)**: Proportionally scales swing bars, class bars, cooldown icons, sparks, borders, and fonts in real time.
- **Power Bar & Cooldown HUD Layout**: Resize your unified Rage / Energy / Mana bar (`14px` default) and keep centered **Class Cooldown** icons tucked neatly below it (`25×25px`, `0px` spacing, `4px` gap), match the icons to the bar width, or drag the main, utility, and class-utility groups anywhere in Move Mode (each with its own lock toggle).
- **Built-in & SharedMedia Textures**: Ships with custom statusbar textures and auto-discovers installed `LibSharedMedia` or `WeakAuras` textures.
- **Interactive Move Mode (`/sst move`)**: Left-click and drag any bar group while right-click preserves camera mouselook. Automatically locks if combat begins.
- **Per-class toggles**: Enable or hide individual buff rows, debuff rows, stance icons, class helper bars, and per-spell cooldown icons independently.

---

## Diagnostics & Profiling (`/sst diag`)

Diagnostics load first in the addon load order so `/sst diag` (or `/stt diag`) remains reachable even if another file encounters an error.

| Command | Description |
| :--- | :--- |
| `/sst diag` | Compact health report covering client/family, timers, cooldown HUD, secret restrictions, and active errors/warnings |
| `/sst diag full` | Detailed status across all subsystems (client, metadata, libs, DB, class, aura, secrets, timers, events, render, Cooldown HUD, perf, glow, SoD, errors, warnings, taints) |
| `/sst diag errors` | View captured Lua errors, `LUA_WARNING` notices, and `ADDON_ACTION_BLOCKED` / `FORBIDDEN` taint events with full stack traces (aliases: `warnings`, `taint`) |
| `/sst diag export` | Open a copyable report window (`Ctrl+A`, `Ctrl+C`) formatted for bug reports |
| `/sst diag test` | Run live self-tests on clock, spell info, aura wrapper, metadata, and glow |
| `/sst diag profile [sec]` | Profile per-hook `OnUpdate` CPU time over `N` seconds (default `10s`) |
| `/sst diag ui` | Open the interactive **Diagnostics** console inside `/sst` |

---

## Recent Releases

### <span style="color:#00ccff">v0.4.1</span> (2026-12-17)

- **<span style="color:#2ecc71">Independently Draggable HUD Groups & Sizing Controls</span>**: Main, utility split, and class-utility groups each have their own dashboard lock toggle and saved Move Mode offset, alongside **Match Icon Size To Bar Width**, **Zoom Cooldown Icons**, **Cooldown Icon Border (px)**, class-utility/Forever spacing sliders, and per-spell utility icon toggles.
- **<span style="color:#2ecc71">Rogue Energy-Tick Phase Predictor</span>**: Derives the 2s tick phase from observed gains (known proc grants never re-anchor it) and hides the bar while the phase is unprovable.
- **<span style="color:#2ecc71">Cross-Client Engine & Safety Hardening</span>**: Added per-hook `OnUpdate` quarantine + `/sst diag errors` capture, family-aware GCD probe and fallback re-stamping, Forever `UNIT_COMBAT` parry haste, hunter no-clip cast-bar tinting, Shaman weave marker/anchor fixes, aura-based trap spring detection, stance tri-state, Classic totem painter, DB schema `v74`, and **290/290** headless tests.

### <span style="color:#00ccff">v0.4.0</span> (2026-12-16)

- **<span style="color:#2ecc71">Class Utility Row, Trap Icons & Centre Proc Callouts</span>**: Added the dedicated class-utility long-buff row (with Forever native hand-over), Fire/Frost trap icons with cooldown sweeps and vertical placed-duration bars (`TrapCooldownVerdict` on Forever), resurrected Rogue/Druid combo points, weapon-enchant icons, and icon-only centre proc alerts.
- **<span style="color:#2ecc71">Cooldown HUD & Class Expansions</span>**: Added trinket/consumable slots, full racial/utility catalog, split-utility mode, power-cost ghost segment, GCD expiry markers, Shaman totem icons, Rogue pooling wash, Feral Shred icon, generic cast/channel bar, and DK rune row.

### <span style="color:#00ccff">v0.3.9</span> (2026-12-08)

- **<span style="color:#2ecc71">Hunter Raid & Trap Weaving Suite</span>**: Added the 2-slot **Armed Trap Bar** (Fire + Frost 60s countdowns), optional **Deadzone Audio Alert** (`5–8 yd`), **Aspect of the Pack** daze-warning glow, fixed Immolation/Explosive Trap cast + DoT effect IDs, and added Forever Hunter/Shaman abilities + `C_SpellActivationOverlay` reactive proc glow to the Cooldown HUD.
- **<span style="color:#2ecc71">Forever Swing & Raptor Tint Hardening</span>**: Tightened `UNIT_COMBAT` + `PLAYER_SWING` synchronization (physical-school filter, closest-slot resolution, prior-landing flush) and eliminated the stuck **Raptor Strike** yellow tint and 20 Hz `ApplyVisibility` thrash.
- **<span style="color:#2ecc71">Performance & Schema</span>**: Gated off Classic 2s Rogue/Druid energy ticks on WoW Forever, fixed Cooldown HUD 20 Hz idle sleep on Forever, bumped DB schema to `v71`, and expanded the headless suite to **245/245**.

### <span style="color:#00ccff">v0.3.8</span> (2026-11-27)

- **<span style="color:#2ecc71">SavedVariables Nil-Safety</span>**: The migration now returns the table it normalized (seeding defaults if the client supplied none), and every remaining apply path guards the specific table it writes — a settings write can no longer abort an apply pass and leave bars half-applied.
- **<span style="color:#2ecc71">Secret-Safe Class Lookups</span>**: Forever buff/debuff rows and the combat timer sweep gate on a real, non-secret class token before indexing class tables.
- **<span style="color:#2ecc71">Analyzer & Gate Cleanup</span>**: `wowlua_ls` 0.39 reports **0 errors** (down from 270), `.wowluarc.json` library roots now match this tree's `Lib/`, and the release gate is `luac5.1 -p` + `lua5.1 run_tests.lua` (**232/232**) + a per-file `wowlua_ls` check.

### <span style="color:#00ccff">v0.3.7</span> (2026-11-14)

- **<span style="color:#2ecc71">Centered Class Cooldowns HUD (`/sst cd`)</span>**: Added a dynamic group anchored `4px` below your Power Bar showing `25×25px` flush icons for abilities your character currently knows, with a dark-to-light cooldown swipe and a 5-second ready gold glow.
- **<span style="color:#2ecc71">Obsidian Studio Dashboard (`800×1100`)</span>**: Rebuilt `/sst` with 9 sidebar tabs, live cross-tab search with `(n)` badges, logo-matched palette (`Logo_128.tga` / `Logo_64.tga`), Blizzard AddOns launcher page, and complete settings & color coverage.
- **<span style="color:#2ecc71">Upgraded Diagnostics Console & Alerts</span>**: Added live KPI color coding, defaulted the Diagnostics tab to **Full**, added `timers`, `warnings`, and `taints` checks, fixed 2-arg `LUA_WARNING` & error-handler re-chaining, and enabled per-issue chat alerts.

### <span style="color:#00ccff">v0.3.6</span> (2026-11-14)

- **<span style="color:#2ecc71">Unified 5-Second Icon Glow</span>**: Class buff and target-debuff icon rows now run the `LibCustomGlow` animation and the gold pulse over the same final 5 seconds — the animation used to stop at 2s while the pulse ran on to 4s — and the native Forever buff/debuff rows widen from 4s to 5s. The toggle is now **Aura Expiring Glow (5s)**.
- **<span style="color:#2ecc71">Secret-Safe Glow Overlay</span>**: The Forever glow overlay no longer does arithmetic on `GetFrameLevel` (a secret aspect), so a restricted button cannot leave it rimless; each overlay also updates inside its own `pcall`, and `/sst diag auraGroup` reports `glowFail=<rim>/<update>`.

*(See [CHANGELOG.md](CHANGELOG.md) for the complete version history.)*

---

## Feedback & Issues

Found a bug or have a feature request? Please open an issue on [GitHub Issues](https://github.com/ssdeanx/SuperSwingTimer/issues) and include the output of `/sst diag export` if reporting a bug.
