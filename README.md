<h1 style="text-align:center;">**Super Swing Timer <span style="color:#0cf">v0.4.9</span>**</h1>

---

<p style="text-align:center;">A fast, customizable **Main Hand**, **Off Hand**, **Ranged**, and **Enemy** swing timer for World of Warcraft Classic and WoW Forever clients — with class-specific rotation helpers, target debuff bars, a unified player power bar, a 3-HUD ability system, and an Obsidian Studio `860×1080` 2-column settings dashboard.</p>

---

<p style="text-align:center;">![Hunter](https://media.forgecdn.net/attachments/2422/715/hunter-png.png)</p>

---

****<span style="color:#0cf">Discord:</span>**** **[https://discord.gg/nnbN4Naad](https://discord.gg/nnbN4Naad)**

---

<p style="text-align:center;">**<span style="color:#2ecc71">20,000+ downloads</span>** — thank you to everyone using the addon and reporting feedback! If you have any issues, please report them in the discord channel.</p>

---

<h2 style="text-align:center;">What's New in v0.4.9</h2>

* **Synchronized Forever Aura Glows &amp; Native Pandemic Highlight.** Unified all WoW Forever buff/proc, debuff, and utility aura glows under a single host `AnimationGroup` at 20 Hz with `SetAllPoints` layout tracking, instant `UNIT_AURA`/`PLAYER_TARGET_CHANGED` sync, hidden-button cleanup, native `AddPandemicRegion` cyan refresh highlighting on target debuffs, and a fixed `UIParent`-parented Aspect of the Cheetah/Pack warning glow.
* **Warrior Execute in Reactive Procs.** Execute (`5308` + all ranks) now appears in the reactive proc row alongside Overpower, Revenge, Victory Rush, Counterattack, Mongoose Bite, and Riposte whenever it becomes usable.
* **Aspect of the Beast, Sniper Shot &amp; All-Race Forever Racials.** Removed `maxDuration` filtering on `forever_utility` so permanent auras like Hunter **Aspect of the Beast** (`13161`, `1299445–1299447`) render reliably, added Forever **Sniper Shot** (`1310687`, `1310785–1310786`) to the Cooldown HUD, and added **Skyborne** (`Walk on Air`, `Skysight`, `Read Leyline`, `Attuned`), Troll `Rapid Regeneration`, Orc `Shatter Curse`, Night Elf `Elune's Light`, Human `Will to Survive`, Undead `Cannibalize`, and all Gnome `Eureka!` variants (**357/357** tests passing, 0 analyzer errors &amp; 0 type warnings).

<h2 style="text-align:center;">What's New in v0.4.8</h2>

* **WoW Forever Reactive Procs (Inline on Buffs/Procs Row).** Counterattack &amp; Mongoose Bite (Hunter), Overpower &amp; Revenge (Warrior), and Riposte (Rogue) now reliably appear inline on your Buffs/Procs row across clients using secret-safe `C_SpellActivationOverlay` and `C_Spell.IsSpellUsable` / `IsUsableSpell` checks; **Victory Rush** is also tracked on WoW Forever's inline reactive strip and proc alerts.
* **Cleaner Class &amp; Race Filtering + Fixed Dashboard Icons.** Added WoW Forever Orc racial **Shatter Curse** (`1299026`), filtered racials by your character's race and abilities by client flavor (removing TBC/WotLK/SoD spells that don't exist in Forever), and fixed missing/stale grey-box icons in the `/sst` Dashboard HUD.
* **Working Cooldown HUD Mana &amp; Range Tinting + Performance.** Fixed out-of-mana (blue) and out-of-range (red) icon tinting across all clients, streamlined Forever secret-number checks, and eliminated periodic HUD layout polling allocations (**350/350** tests passing).

<h2 style="text-align:center;">What's New in v0.4.7</h2>

* **Cleaner 3-HUD System &amp; 6-Icon Cooldown HUD.** Your abilities are now organized into three clear HUDs:
  * **Main HUD** (below the Power Bar) for your core rotation abilities — misplaced rotation spells (Warrior Quick Strike / Victory Rush / Spearing Strike / Thunder Clap, Hunter Raptor Strike, Paladin Holy Wrath) were moved here from the Cooldown HUD, while Hunter Summon Hawk stays right where it belongs.
  * **Cooldown HUD** for major cooldowns, defensives, interrupts, racials, trinkets, and potions — now defaults to **6 icons per row** with a new slider to adjust it (2–12).
  * **Class Utility HUD** for long-duration class buffs, utilities, and Hunter traps — now **movable in Move Mode on WoW Forever** as well as Classic/TBC/Titanforge.
* **All 4 Hunter Traps.** Hunters now get all 4 trap icons (**Immolation**, **Explosive**, **Freezing**, and **Frost**) in the Class Utility HUD with live cooldown sweeps and placed-duration bars (sharing cooldown cleanly on WoW Forever while tracking independently on Classic, and safely surviving `/reload`).
* **Wider 2-Column, Class-Only Dashboard.** `/sst` is now `860×1080` with a 2-column layout and class-only filtering, so you only see spells and module settings for the character you are playing, organized into **1. Main HUD**, **2. Cooldown HUD**, and **3. Class Utility HUD** (with Match-Bar-Width sizing respecting both row limits).
* **Spark, Cast Bar, Darker Backgrounds &amp; Hit-Only Flash.**
  * Fixed the swing spark staying stuck on screen after combat ends and synced it directly to the timer progress without 1-frame layout lag.
  * Fixed the Hunter cast bar turning green/red — it now keeps its own configured color while the green/red safe-zone overlay stays strictly on the Ranged bar.
  * Darkened bar backgrounds (`0.85` default alpha) on the Power Bar and swing/debuff bars for better contrast, and updated the swing landing flash so it only triggers when a melee strike or ranged shot actually lands (misses, parries, dodges, and unconfirmed timer completions no longer flash on Classic or WoW Forever).
* **Safer Upgrades &amp; Full Cross-Client Verification.** Your existing settings and bar positions are preserved automatically (`v77`), and every client family (Classic Era/SoD, TBC Anniversary, Titanforge, and WoW Forever) passes full automated testing (**347/347**) and zero-error static analysis.

<h2 style="text-align:center;">What's New in v0.4.6</h2>

* **Safer SavedVariables updates.** All saved-settings migrations now live in their own dedicated `SuperSwingTimer_Migrations.lua` module instead of being mixed into the addon's startup code. The upgrade schema is unchanged (`v76`) and migration behavior is unchanged from previous releases. **Why it matters:** updating the addon keeps your bar positions, colors, class settings, and other preferences intact — no reset or reconfiguration needed for this release.
* **A full cleanup and typing pass across the addon.** Every shipped Lua file was reviewed and annotated so the analyzer can understand the public API, bar/aura/icon state, caches, spell wrappers, and secret-value guards. Resolved type coverage is now **99.7%**, with **0 errors** and no strict warnings beyond the known baseline unused-code notices; the headless suite passes **341/341**. We also tightened nil and secret-value handling around auras, traps, missing spell IDs, and the power bar. **Why it matters:** fewer edge-case Lua errors and safer behavior when the game hides values — especially on WoW Forever's restricted values — while keeping Classic Era, TBC Anniversary, Titanforge, and WoW Forever behavior aligned. TBC Anniversary API assumptions were checked against Blizzard's own `classic_anniversary` interface source.
* **Smoother, more reliable gameplay — same look and settings.** Fixing every shipped-file error and warning wasn't only cleanup: it caught nil and secret-value paths that could cause Lua errors or stalled/missing bar updates during real combat, especially when auras appear or fade, spells resolve late, or WoW Forever hides restricted values. **Why it matters:** your timers and class helpers keep updating reliably through edge cases, with the same bars, settings, and DB schema (`v76`) — nothing to reconfigure.

<h2 style="text-align:center;">What's New in v0.4.5</h2>

* **Less CPU on WoW Forever.** The class buff, proc, seal, shield, and trap icon checks now share one player-aura scan per frame instead of re-reading your auras once per tracked spell, and trap spellbook lookups are cached. Nothing changes on screen; the addon just does less work every tick.
* **Wider dashboard, logo colours, full-height spark.** `/sst` is now `1080×760` in black/white with signal-red accents, sliders fill with a real status bar (right-click resets to the true default), per-ability toggles show the spell's own icon, and the swing spark is a 4px `WHITE8X8` bar at full height.
* **Diagnostics you can actually trace with.** `/sst diag` now memoizes the error/warning/taint counts (0.25s cache, invalidated on every capture) so each report/export no longer re-walks the capture buffer several times, errors carry a frozen trace of what happened just before they fired (`/sst diag trace`), and `/sst diag profile` reports honest per-hook rates (`ms/s`, frame-budget %) — including skipped hooks (quarantined or clock-mismatch samples), which used to vanish silently. Checks themselves still run fresh on every report so live state is current.

---

<h2 style="text-align:center;">What's New in v0.4.4</h2>

* **Proc abilities moved where you need them.** Hunter **Counterattack** and **Mongoose Bite**, Warrior **Overpower**, and Rogue **Riposte** now show in the Buff/Proc icon row instead of the Cooldowns HUD - they have no real cooldown until a parry or dodge grants them, so the row is what tells you when to press.
* **The Hunter cast bar now shows safe vs. clipped.** Steady Shot and Multi-Shot casts tint green when they will not clip Auto Shot and red when they will; the verdict was computed before but never painted.
* **No more frozen melee bars after a cancelled cast.** A `/stopcasting` or a Slam interrupted by movement could leave the melee bars pinned until combat ended; the stop path now settles the swing pause.
* **Hardening on WoW Forever.** Secret cooldown values are access-checked before use, the native aura glow no longer slows down over a long session, and ability IDs stop crowding the capped aura rows.
* **Smaller fixes.** The diagnostics `events` check can now report a healthy error hook, and the dead "Rogue Energy Bar Fill" colour option is gone.

---

<h2 style="text-align:center;">What's New in v0.4.3</h2>

* **One unlock moves everything.** Unlocking from the dashboard header, `/sst unlock`, or the floating Move HUD now frees the swing bars and the main, utility, and class-utility cooldown groups together, instead of leaving the cooldown groups locked. Locking saves them all again.

---

<h2 style="text-align:center;">What's New in v0.4.2</h2>

* **Deep CPU optimization pass (WoW Forever &amp; Classic).** Wired `cooldownRefreshDirty` to cache `C_Spell` secret cooldown/charge queries for 0.5s on a 10 Hz Forever ticker, hoisted target-attackable checks once per HUD pass, throttled resource/range tints (0.15s) and cached icon vertex colors, reduced Forever aura glow checks to 10 Hz with zero `pcall`s on skipped frames, eliminated per-tick closure allocations in `UpdateForeverAuraIcons`, throttled `OnUpdate` power-bar (0.10s) and combo-point (0.05s) polling while keeping event updates instant, and split Forever combo-point `SetValue` updates from `ClearAllPoints`/`SetPoint` layout calls.
* **Bug fixes from the v0.4.2 audit.** Fixed the `UNIT_AURA("target")` `elseif` short-circuit so all class debuff bars (Warrior `Rend`/`Thunder Clap`/`Demo Shout`/`Sunder`, Druid `Rip`/`Rake`, Rogue `Expose Armor`, Paladin `Seal of Vengeance`, Hunter traps/stings) update on target aura changes; fixed detached Cooldown HUD dragging being broken by `SetHUDTickerEnabled(false)` wiping `hudFrame`'s `OnUpdate` script; and added instant combo-point refreshes on `PLAYER_TARGET_CHANGED` and `UNIT_POWER_UPDATE`.
* **Clean static analysis &amp; expanded tests.** Resolved all 11 `luacheck` warnings to **0 warnings / 0 errors** across all 15 Lua files and expanded the headless suite to **310/310** passing tests.

---

<h2 style="text-align:center;">What's New in v0.4.1</h2>

* **Independently draggable HUD groups.** The main cooldown row, the utility split group (right of the bars), and the class-utility long-buff row (left of the bars) each have their own dashboard lock toggle and can be dragged on their own overlay in Move Mode, keeping their own saved offsets.
* **Cooldown sizing controls.** Match the icon size to the power-bar width, toggle the bevel zoom, adjust the icon border thickness, space the class-utility row, hide individual utility spells, and space the Forever native aura rows.
* **Rogue energy-tick phase is proved, not guessed.** The 2s tick bar now derives its phase from observed gains (known proc grants never re-anchor it) and hides while the phase is unprovable.
* **Correctness pass across the engines.** A running GCD is no longer re-stamped by later casts and is polled on cooldown updates (with the right probe spell on classic clients); parry haste fires on WoW Forever; the hunter no-clip verdict now actually tints the cast bar; an unresolved weave cast hides its markers; a guessed enemy speed names the target instead of faking a countdown; traps clear by detecting their effect aura; a failed combo-point read shows the unknown face; and a throwing update hook can no longer break the rest of the frame.

---

<h2 style="text-align:center;">What's New in v0.4.0</h2>

* **Class Utility row + Hunter Trap icons.** Long class buffs (shouts, blessings, caster self-buffs, flasks) moved into a dedicated utility row left of the bars, with a native Forever container hand-over; Hunter fire/frost trap icons joined the row with cooldown sweeps, a vertical placed-duration bar, and Forever spring detection via `TrapCooldownVerdict`.
* **Combo points resurrected, weapon enchants, centre proc alerts.** Rogue + Feral combo-point strip (segments/pips/bar styles), poison/imbue icons beside the Main Hand bar, and icon-only centre proc callouts (Overpower, Riposte, missing poison/imbue, pet reminders) each gained their own toggles.
* **Cooldown HUD items, completeness, and visuals.** Trinket and consumable slots, the full racial/utility catalog, split-utility mode, a power-cost ghost segment, GCD expiry markers, and resource/range tints — with the decision logic pinned by boundary tests.
* **Totems, pooling tint, Shred icon, cast bar, DK runes.** Shaman totem duration icons, Rogue pooling wash, Feral Shred affordability icon (Classic), an opt-in generic cast/channel bar, and a six-pip DK rune row.
* **Correctness pass.** Cast-time API misuse fixed (slam + weave read the real cast-time fields), a nil-global glow call forward-declared, Forever utility hand-over restored, weapon-swap swing restarts, swing landing-drift fixes, and secret-value guards throughout — Classic Era behavior kept byte-identical where the fix was Forever-only.

---

<h2 style="text-align:center;">What's New in v0.3.9</h2>

* **Hunter 2-Slot Armed Trap Bar (Fire + Frost).** Tracks one **Fire Trap** (Immolation / Explosive) and one **Frost Trap** (Freezing / Frost) simultaneously for their 60-second arming window with a 5-second expiring glow, automatic hide when the triggered debuff lands on your target, and secret-safe handling on WoW Forever.
* **Hunter Deadzone Audio Alert (5–8 yd) & Aspect of the Pack Warning.** Optional combat audio cue (`hunterDeadzoneSound`, off by default) when stepping into the 5–8 yard deadzone while melee weaving, plus combat daze-warning glow on the Forever stance icon for **Aspect of the Pack** alongside **Aspect of the Cheetah**.
* **Forever Hunter & Shaman Cooldown HUD + Reactive Proc Glow.** Added **Strider Kick**, **Mongoose Bite**, **Counterattack**, **Summon Hawk**, **Volley**, **Immolation Trap**, **Explosive Trap**, and **Frost Trap** for Hunters, **Overpower**, **Victory Rush**, and **Spearing Strike** for Warriors, **Holy Strike** and **Holy Shock** for Paladins, **Shank** for Rogues, **Primal Bite** (`407995`, Forever) vs **Skull Bash** (`407995`, non-Forever) for Druids, plus Forever **Fire Nova** (`408341`) for Shamans. Reactive procs (such as **Expose Prey → Mongoose Bite**, **Overpower**, and **Victory Rush**) now light up immediately via secret-safe `C_SpellActivationOverlay`.
* **Tighter Forever Swing Sync & Raptor Strike Fix.** `UNIT_COMBAT` swing resolution now filters non-physical `schoolMask` and `RESIST`, uses a latency-adjusted due window, resolves only the single closest due melee slot, and flushes un-fired prior landings on the next `PLAYER_SWING`. Also fixed Hunter **Raptor Strike** yellow tint sticking after ranged→melee transitions and eliminated the 20 Hz `ApplyVisibility` thrash.
* **Fire Trap IDs, Forever Continuous Energy & HUD Idle Sleep.** Separated Immolation Trap (ranks 1–5 + DoT effect IDs) from Explosive Trap (ranks 1–3 + DoT effect IDs), gated off the 2-second Rogue/Druid energy tick bar on WoW Forever (which uses continuous energy regeneration), and fixed the Cooldown HUD 20 Hz ticker staying awake when idle on Forever. Suite count is **245/245**.

***

<h2 style="text-align:center;">What's New in v0.3.8</h2>

* **Settings can no longer fail to save mid-apply.** Each settings write now checks the saved table it is about to write, and the load-time migration always hands back a real table, so a client that provides no saved data can no longer abort an apply pass and leave bars half-styled or half-sized.
* **Class detection is secret-safe on WoW Forever.** Buff and debuff icon rows, and the combat timer sweep, now only look up a class table with a genuine, non-secret class token — Forever's identity-restricted `UnitClass` can return a secret value, and indexing a table with one throws exactly when you are in combat.
* **Hardened test suite.** Every case that touches saved settings checks the table before its first read or write and fails loudly instead of dereferencing nothing; suite count is **232/232**.
* **Cleaner analyze pass.** The project's `wowlua_ls` (v0.39) report went from **270 errors to 0**, and its config now points at this repo's real `Lib/` library roots, so vendored code stops being reported as addon code.

***

<h2 style="text-align:center;">What's New in v0.3.7</h2>

* **Centered Class Cooldowns HUD (`/sst cd`).** Automatically tracks important class cooldowns (including **Arcane Shot**, **Aimed Shot**, and **Multi-Shot** for Hunters, plus Warrior, Paladin, Rogue, Shaman, Druid, Mage, Priest, and Warlock cooldowns) in a clean centered row tucked directly under your Power Bar (`4px` spacing, or drag anywhere when unlocked).
* **Only Shows What You Actually Know.** While leveling or changing specs and runes, icons appear automatically as you learn each ability and remain symmetrically balanced (`25×25px` flush icons by default, with sliders for icon size, spacing, vertical gap, and icons per row).
* **Dark-to-Light Swipe & 5-Second Ready Glow.** Unlike buff and debuff icons, cooldown icons start dark when used and fill clockwise back to full brightness as they recover, then light up with a **gold glow during the final 5 seconds** before coming ready.
* **Redesigned `800×1100` Dashboard (`/sst`).** Rebuilt settings into a clean black-and-white sidebar dashboard with signal-red accents (logo palette) with 9 organized tabs, cross-tab search with live match counts, our custom logo theme, every advanced class/color/Forever option exposed, and a lightweight **Super Swing Timer** launcher page inside **Menu → Options → AddOns**.
* **Built-In Diagnostics & Live Error/Warning Alerts (`/sst diag`).** Opens directly into a full Diagnostics Console inside `/sst` showing your live client mode, swing & cooldown status, secret-value compatibility, and any captured Lua errors, warnings, or blocked actions—with instant chat notifications whenever a new addon error, warning, or taint block occurs.
* **Full Classic, TBC, Titanforge & WoW Forever Separation.** Keeps Classic Era / SoD, TBC Anniversary, Titanforge WotLK, and WoW Forever combat/secret rules cleanly isolated so classic clients never break while Forever stays protected against restricted combat data.

---

<h2 style="text-align:center;">What's New in v0.3.6</h2>

* **One 5-second expiring glow on every buff and debuff icon.** The class icon rows used to run two different windows: the gold pulse overlay covered the final 4 seconds, but the `LibCustomGlow` animation covered only the final 2, so the animation stopped two seconds early. Player buffs and target-debuff entries on every class row now share a single 5-second window.
* **The native Forever rows match the same window.** Buff/proc and target-debuff aura rows widen from 4 seconds to 5, both driven by one `FOREVER_AURA_GLOW_SECONDS` constant, and the **Aura Expiring Glow (5s)** toggle reads its label from that module instead of a hardcoded literal.
* **A restricted buff-button level can no longer silently kill the glow.** The Forever glow overlay read the aura button's frame level and did arithmetic on it inside the same `pcall` that draws the rim. `GetFrameLevel` is a secret aspect on Forever, so a restricted button could raise there and leave an overlay with alpha but no rim — an icon that looks like it just doesn't glow. The setup is now three isolated steps, the level is scrubbed through `ns.SafeNumber` with a constant fallback, and each overlay updates inside its own `pcall` so one failing entry cannot leave the following rows dark. `/sst diag auraGroup` now prints `glowFail=<rim>/<update>` when either happens.

---

<h2 style="text-align:center;">What's New in v0.3.5</h2>

* **Forever Aura 4-second expiring glow.** Native Forever buff/proc and target debuff aura icons now glow gold during their final 4 seconds using a secret-safe `C_CurveUtil.CreateCurve()` step curve evaluated against `StatusBar:GetTimerDuration()` (`durationBar` / invisible proxy `StatusBar`) on an external `UIParent`\-owned overlay (toggled by **Aura Expiring Glow** and `/sst glow`). The window was 4 seconds here and is 5 seconds from v0.3.6, matching the class icon rows.
* **Event-driven Hunter Range Helper (`hunterRangeHelperBar`).** Registers `PLAYER_SWING_RANGE_UPDATE` + `C_SwingTimer.EnableRangeCheck` on native swing clients even when Blizzard's default swing bars are hidden, adds `C_Spell.IsSpellInRange` and spell ID fallbacks (`2974` / `2973` / `75` / `3044`), updates immediately on movement/target/range changes, and replaces the experimental Forever bottom distance bar cleanly.
* **Paladin Seal-Twist Bar Mechanics.** Upgraded the Paladin twist zone with `SwedgeTimer`\-style dynamic states: **Don't Twist** impossible-twist warning (GCD + calibrated lag > remaining swing), 2-seal armed pulse, inside-window highlight, attempt flash, optional bar glow, configurable **Dynamic Twist Padding** (`0.4s` + `0.7×` latency, `0.2s` on SoD), and non-wrapping reseal/Judgement markers.
* **Render, Event & Allocation Optimizations.** Consolidated all 6 class buff-icon updaters into a zero-allocation shared helper, debounced `SetUpdateEnabled` transitions, and added frame-property/geometry/RGBA caching across swing bars, labels, GCD ticker, power bar, Forever glow host, and Hunter range helper.

---

<h2 style="text-align:center;">What's New in v0.3.4</h2>

* **Exact Hunter target-distance bar (Forever only).** The bar under the power bar now reads the **exact distance** to your target instead of a range band. It is **full through melee reach (1–5 yd)** and empties linearly out to **41 yd** (35 yd Auto Shot + 6 yd Hawk Eye). Distance comes from the creature distance API when available, then `UnitDistanceSquared` (only when the client confirms it range-checked the unit — an unchecked reading is `0`), then exact `UnitPosition` map coordinates. Colours follow the distance: green 1–5 yd, yellow 5–8 yd dead zone, blue 8–41 yd, grey beyond.
* **The distance bar no longer sticks grey.** When every client range check returns nil in restricted encounters, the bar used to fall back to "out of range" and paint a nearby target grey; the exact reading now decides the colour and the fill.
* **Buff and debuff icons are both 30×25 (Forever only).** The proc row used to render 23×18 and the target-debuff row a hardcoded 22×22; both now share one 30×25 shape driven by the configured width, so a custom slider value keeps the aspect. The debuff row also gains the cooldown sweep the buff row already had, while keeping its 3 px duration bar.
* **Stability pass, no behaviour change intended.** The class modules (Retribution Paladin, Warrior, Enhancement Shaman, Druid, Hunter, Rogue) now guard their alternative-spell-id lookups, cooldown-duration comparisons and the Seal of Vengeance match. When the values are present the results are identical to v0.3.3.
* **Melee bar renderer guarded.** A slot without a timer can no longer raise on a render tick; the bar simply resets its display.
* **`/sst diag` perf block hardened.** Frame rate, addon memory and addon CPU readings are coerced with `tonumber` before formatting, so an unexpected return type can no longer raise inside the `perf` check.
* **DB migration and event registration guarded.** Colour migration falls back cleanly if the default palette is unavailable, and power-class events only register once the player class is known.
* **Everything else from v0.3.3 remains:** the reordered Forever aura stack, slimmer buff proc icons, the larger stance/aspect icon, and the `auraGroup` / `maelstrom` / `weave` diagnostics.

---

<h2 style="text-align:center;">Client Availability</h2>

| Client Version                                         | TOC Interface      | Swing Bars                                                                      | Enemy Swing Bar                                                                 | Class Helpers, Auras &amp; Debuffs                                                 | Status                                                    |
| :----------------------------------------------------: | ------------------ | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | --------------------------------------------------------- |
| <strong>Classic Era &amp; Season of Discovery</strong> | <code>11509</code> | <span style="color:#2ecc71"><strong>Full Support</strong></span>                | <span style="color:#2ecc71"><strong>Supported</strong></span>                   | <span style="color:#2ecc71"><strong>Full Support</strong></span> (incl. SoD Runes) | <span style="color:#2ecc71"><strong>Ready</strong></span> |
| <strong>TBC Anniversary Edition</strong>               | <code>20506</code> | <span style="color:#2ecc71"><strong>Full Support</strong></span>                | <span style="color:#2ecc71"><strong>Supported</strong></span>                   | <span style="color:#2ecc71"><strong>Full Support</strong></span>                   | <span style="color:#2ecc71"><strong>Ready</strong></span> |
| <strong>Titanforge (WotLK Classic)</strong>            | <code>38002</code> | <span style="color:#2ecc71"><strong>Full Support</strong></span>                | <span style="color:#2ecc71"><strong>Supported</strong></span>                   | <span style="color:#2ecc71"><strong>Full Support</strong></span>                   | <span style="color:#2ecc71"><strong>Ready</strong></span> |
| <strong>WoW Forever</strong>                           | <code>16001</code> | <span style="color:#2ecc71"><strong>Full Support</strong></span> (native timer) | <span style="color:#e67e23"><strong>When combat log is readable</strong></span> | <span style="color:#2ecc71"><strong>Supported</strong></span> (native aura rows)   | <span style="color:#0cf"><strong>Ready</strong></span>    |

> **WoW Forever:** Super Swing Timer uses the client's native swing timer for Main Hand, Off Hand and Ranged, and the client's native aura display for player buffs and your own target debuffs. Restricted combat values are displayed by the client where required; the addon never guesses a hidden value. A **Hide Blizzard Swing Bars** toggle (on by default on Forever) hides Blizzard's own swing bars and restores your original setting when unchecked.

---

<h2 style="text-align:center;">Quick Start & Slash Commands</h2>

Type `/sst` in chat to open the settings window. Bars stay hidden out of combat during normal play and appear automatically when you enter combat, start Auto Shot, or open `/sst`.

| Command                                            | Action                                                                                                                                                                                                                   |
| :------------------------------------------------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| <code>/sst</code> or <code>/super</code>           | Open or close the <strong>Super Swing Timer</strong> <code>860×1080</code> settings dashboard                                                                                                                            |
| <code>/sst &lt;tab&gt;</code>                      | Open a specific tab (<code>general</code>, <code>sizing</code>, <code>visuals</code>, <code>colors</code>, <code>class</code>, <code>cooldowns</code> / <code>cd</code>, <code>forever</code>, <code>diagnostics</code>) |
| <code>/sst move</code> or <code>/sst unlock</code> | <span style="color:#2ecc71"><strong>Unlock bars</strong></span> and display draggable anchor overlays                                                                                                                    |
| <code>/sst lock</code>                             | <span style="color:#e67e23"><strong>Lock bars</strong></span> in their current position and save                                                                                                                         |
| <code>/sst test</code>                             | Toggle a <strong>20-second animated preview</strong> of all active bars and cooldown icons                                                                                                                               |
| <code>/sst glow</code>                             | Toggle <code>LibCustomGlow</code> proc and expiring-icon animations on/off (icon rows glow over their final 5 seconds)                                                                                                   |
| <code>/sst reset</code>                            | Reset all settings and bar positions to factory defaults                                                                                                                                                                 |
| <code>/sst diag</code>                             | Print a health &amp; diagnostics summary (<code>/sst diag full</code> for all subsystems, <code>/sst diag ui</code> to open the Diagnostics tab)                                                                         |

---

## Installation

1. Download the latest release ZIP from [GitHub Releases](https://github.com/ssdeanx/SuperSwingTimer/releases).
2. Extract the archive into your client's `AddOns` folder so the path matches:
    * **Classic Era / SoD**: `World of Warcraft\_classic_era_\Interface\AddOns\SuperSwingTimer\`
    * **TBC Anniversary**: `World of Warcraft\_anniversary_\Interface\AddOns\SuperSwingTimer\`
    * **Titanforge**: `World of Warcraft\_classic_titan_\Interface\AddOns\SuperSwingTimer\`
    * **WoW Forever**: `World of Warcraft\_classic_forever_\Interface\AddOns\SuperSwingTimer\`
3. Launch the game or `/reload`.

---

<h2 style="text-align:center;">Class Highlights</h2>

| Class                                                       | Supported Bars &amp; Visuals                                                          | Key Rotation Helpers                                                                                                                                                                                                                                                                                                                                                                                                    |
| :---------------------------------------------------------: | ------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| <strong><span style="color:#abd473">Hunter</span></strong>  | Ranged + Linked MH + Cast Bar + Range Helper + Aspect Icon + 4 Trap Icons + CD Icons + 7 Debuff Bars | Auto Shot cooldown sync, dedicated Hunter Cast Bar color with green/red safe-zone on the Ranged bar (with TBC 0.5s grace period &amp; trailing latency slice), yellow <strong>Raptor Strike</strong> queue tint, <strong>4-state Range Helper</strong> (Melee / Sweet Spot / Ranged / Out of Range), missing-aspect combat warning, all 4 trap icons (Immolation / Explosive / Freezing / Frost), and 7 target debuff bars.                        |
| <strong><span style="color:#c79c6e">Warrior</span></strong> | MH + OH + Shield Block Bar + Rage Bar + CD Icons + Debuff Bars                        | <strong>Heroic Strike</strong> (yellow) and <strong>Cleave</strong> (green) queue tints on MH, <strong>Slam</strong> pause/extend timing with live cast bar (Forever: no delay with Improved Slam), <strong>Shield Block</strong> duration bar, <strong>Overpower</strong> proc glow, <code>EXEC</code> badge in Execute range, plus <strong>Deep Wounds</strong> and <strong>Sunder Armor</strong> target debuff bars. |
| <strong><span style="color:#fff569">Rogue</span></strong>   | MH + OH + SnD Bar + Energy Tick + Energy Bar + CD Icons + Debuff Bar                  | Latency-adjusted red <strong>Sinister Strike</strong> landing window at the end of MH, slim <strong>Slice and Dice</strong> duration bar, vertical 4px <strong>2s Energy Tick</strong> bar with energy-cap warning tint, <strong>Adrenaline Rush</strong> bar, and <strong>Rupture</strong> target debuff bar.                                                                                                          |
| <strong><span style="color:#f58cba">Paladin</span></strong> | MH + Mana Bar + CD Icons + Debuff Bars                                                | Aura-aware <strong>Seal Twist Zone</strong> (proportional red tail for <code>0.4s + latency</code> on Seal of Command / Blood / Martyr) with a GCD-aware reseal marker line, <strong>Reckoning</strong> stack badge, and <strong>Judgement</strong> / <strong>Seal of Vengeance</strong> target debuff bars.                                                                                                            |
| <strong><span style="color:#0070de">Shaman</span></strong>  | MH + OH + Shield Charges + Mana Bar + CD Icons + Debuff Bar                           | <strong>Weave Assist</strong> for Lightning Bolt, Chain Lightning, Healing Wave, Lesser Healing Wave, and Chain Heal (auto-resolving highest known rank; <strong>Forever: Maelstrom Weapon, Lightning Bolt only</strong>), moving active-cast spark, <strong>3-charge Lightning/Water Shield</strong> tracker, <strong>Windfury</strong> ICD tracking, and <strong>Flame Shock</strong> debuff bar.                     |
| <strong><span style="color:#ff7d0a">Druid</span></strong>   | Feral MH + Form Power Bar + Energy Tick + CD Icons + Debuff Bars                      | Instant Cat/Bear form swing resets, bear-yellow <strong>Maul</strong> queue tint, Cat <strong>2s Energy Tick</strong> helper, <strong>Clearcasting</strong> proc tracking, dynamic form-switching power bar (Rage / Energy / Mana), and <strong>Rip</strong>, <strong>Rake</strong> and <strong>Lacerate</strong> target debuff bars.                                                                                   |

* **<span style="color:#e74c3c">Enemy Swing Bar</span>** _(All Classes)_: Tracks your current hostile target's main-hand swing timer in red whenever the combat log is available.

---

<h2 style="text-align:center;">Understanding Bar Colors</h2>

| Bar / Indicator                                        | Default Color                                                                                                                                                                                                                                | What It Means                                                           |
| :----------------------------------------------------: | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| <strong>Main Hand / Off Hand / Ranged</strong>         | <span style="color:#40b8ff"><strong>Class Blue</strong></span> <em>(or Class Color)</em>                                                                                                                                                     | Active weapon or Auto Shot swing progress                               |
| <strong>Hunter Safe Zone</strong>                      | <span style="color:#2ecc71"><strong>Green</strong></span>                                                                                                                                                                                    | Safe to move before Auto Shot locks in                                  |
| <strong>Hunter Clip / Red Zone</strong>                | <span style="color:#e74c3c"><strong>Red</strong></span>                                                                                                                                                                                      | Auto Shot wind-up window — stand still to fire                          |
| <strong>Hunter Cast Bar</strong>                       | <span style="color:#59a6f2"><strong>Light Blue</strong></span>                                                                                                                                                                               | Live Steady / Aimed / Multi-Shot cast progress beneath the ranged bar   |
| <strong>Hunter Range Helper</strong>                   | <span style="color:#2ecc71"><strong>Green</strong></span> / <span style="color:#f1c40f"><strong>Yellow</strong></span> / <span style="color:#3498db"><strong>Blue</strong></span> / <span style="color:#95a5a6"><strong>Gray</strong></span> | Melee / Deadzone (Sweet Spot) / Ranged / Out of Range                   |
| <strong>Next-Melee Queue (HS / Maul / Raptor)</strong> | <span style="color:#f1c40f"><strong>Yellow</strong></span> <em>(Cleave: <span style="color:#2ecc71"><strong>Green</strong></span>)</em>                                                                                                      | Next-melee ability is queued on your next main-hand swing               |
| <strong>Rogue Sinister / Paladin Twist Tail</strong>   | <span style="color:#e74c3c"><strong>Red Right-End Slice</strong></span>                                                                                                                                                                      | Optimal latency-adjusted window to press Sinister Strike or twist seals |
| <strong>Enemy Swing Bar</strong>                       | <span style="color:#e74c3c"><strong>Red</strong></span>                                                                                                                                                                                      | Current hostile target's main-hand swing cooldown                       |

---

## Customization & Settings (`/sst`)

```text
+------------------------------------------------------------------------------+
| Super Swing Timer v0.4.9          [ Unlock Bars ]  [ Preview 20s ]     [ X ] |
+--------------------+---------------------------------------------------------+
| [Search settings]  |                                                         |
| > Overview & Bars  |  Global Scale, Bar Visibility, Minimal & Lock Toggles   |
| > Sizing & Layout  |  Widths, Heights, Power Bar Height, Vertical Gaps       |
| > Textures & Spark |  SharedMedia Bar Textures, Spark & Weave Layers         |
| > Colors & Seals   |  MH/OH/Ranged/Enemy, GCD Ticker & Per-Seal Colors       |
| > Class Modules    |  Active Class Only — Rotation, Buffs, Traps & Helpers   |
| > HUD & Cooldowns  |  3-HUD Layout (Main / Cooldown / Class Utility) & Spells|
| > Forever & SoD    |  WoW Forever Native Aura Rows & SoD Rune Options        |
|--------------------+                                                         |
| > Diagnostics      |  Live Checks, Errors/Warnings/Taints, Tests & Profiler  |
| > Reset & Info     |  Addon Version Overview & Factory Defaults Reset        |
+--------------------+---------------------------------------------------------+
```

* **Global Scale (`0.5x` – `3.0x`)**: Proportionally scales swing bars, class bars, cooldown icons, sparks, borders, and fonts in real time.
* **Power Bar &amp; 3-HUD Layout**: Resize your unified Rage / Energy / Mana bar (`14px` default) and organize abilities cleanly across **Main HUD** (core rotation below the Power Bar), **Cooldown HUD** (major cooldowns, 6 icons per row by default with a 2–12 slider), and **Class Utility HUD** (long buffs, utilities, and all 4 Hunter traps — movable on all clients including WoW Forever). Match-Bar-Width sizing respects both HUD row limits.
* **Built-in & SharedMedia Textures**: Ships with custom statusbar textures and auto-discovers installed `LibSharedMedia` or `WeakAuras` textures.
* **Interactive Move Mode (`/sst move`)**: Left-click and drag any bar group while right-click preserves camera mouselook. Automatically locks if combat begins.
* **Per-class toggles**: Enable or hide individual buff rows, debuff rows, stance icons, class helper bars, and per-spell cooldown icons independently.

---

<h2 style="text-align:center;">Diagnostics & Profiling (`/sst diag`)</h2>

Diagnostics load first in the addon load order so `/sst diag` (or `/stt diag`) remains reachable even if another file encounters an error.

| Command                              | Description                                                                                                                                                                                                         |
| :----------------------------------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| <code>/sst diag</code>               | Compact health report covering client/family, timers, cooldown HUD, secret restrictions, and active errors/warnings                                                                                                 |
| <code>/sst diag full</code>          | Detailed status across all subsystems (client, metadata, libs, DB, class, aura, secrets, timers, events, render, Cooldown HUD, perf, glow, SoD, errors, warnings, taints) plus the recent trace tail                                                  |
| <code>/sst diag errors</code>        | View captured Lua errors, <code>LUA_WARNING</code> notices, and <code>ADDON_ACTION_BLOCKED</code> / <code>FORBIDDEN</code> taint events with full stack traces (aliases: <code>warnings</code>, <code>taint</code>) |
| <code>/sst diag export</code>        | Open a copyable report window (<code>Ctrl+A</code>, <code>Ctrl+C</code>) formatted for bug reports                                                                                                                  |
| <code>/sst diag test</code>          | Run live self-tests on clock, spell info, aura wrapper, metadata, and glow                                                                                                                                          |
| <code>/sst diag trace [n]</code>     | Show the recent event trace (captures, quarantines, profile runs); error entries carry the trace that preceded them                                                                                                  |
| <code>/sst diag profile [sec]</code> | Profile per-hook <code>OnUpdate</code> CPU time over <code>N</code> seconds (default <code>10s</code>): per-call ms, share, ms/s, frame-budget %, and skipped hooks                                        |
| <code>/sst diag ui</code>            | Open the interactive <strong>Diagnostics</strong> console inside <code>/sst</code>                                                                                                                                  |

---

## Recent Releases

### <span style="color:#0cf">v0.4.9</span> (2026-12-30)

- **Synchronized Forever Aura Glows & Native Pandemic Highlight:** Unified Forever buff/proc, debuff, and utility aura glows under a single host `AnimationGroup`, `SetAllPoints(auraFrame)` layout tracking, `UNIT_AURA` / `PLAYER_TARGET_CHANGED` instant sync, hidden-button cleanup, and native `AddPandemicRegion` cyan refresh highlight on target debuffs.
- **Warrior Execute Reactive Proc:** Added Execute (`5308` + ranks) to the reactive proc row alongside Overpower, Revenge, Victory Rush, Counterattack, Mongoose Bite, and Riposte.
- **Aspect of the Beast & Permanent Utility Auras:** Removed `maxDuration` filtering on `forever_utility` so permanent auras (`duration == 0`) like Hunter `Aspect of the Beast` (`13161`, `1299445–1299447`) render reliably, and added Forever `Sniper Shot` (`1310687`, `1310785–1310786`) to the Cooldown HUD.
- **Skyborne & All-Race Forever Racials:** Added Skyborne (`Walk on Air`, `Skysight`, `Read Leyline`, `Attuned`), Troll `Rapid Regeneration`, Orc `Shatter Curse`, Night Elf `Elune's Light`, Human `Will to Survive`, Undead `Cannibalize`, and all Gnome `Eureka!` class variants.

### <span style="color:#0cf">v0.4.8</span> (2026-12-30)

* **WoW Forever Reactive Procs &amp; Shatter Curse.** Added a secret-safe Reactive Proc Engine (`C_SpellActivationOverlay` + `C_Spell.IsSpellUsable` / `IsUsableSpell`) rendering Counterattack, Mongoose Bite, Overpower, Revenge, and Riposte inline on the Buffs/Procs row across clients (plus Victory Rush on WoW Forever's inline reactive strip and proc alerts); added Forever Orc racial **Shatter Curse** (`1299026`, icon `136082`).
* **Dashboard HUD Filtering, Icons &amp; Tinting.** Filtered `SHARED_RACIAL_CATALOG` by player race and `CLASS_COOLDOWN_CATALOG` by client flavor (`DoesSpellExist` safety net on Forever), fixed missing/stale Dashboard HUD spell icons and $O(N^2)$ refresh, fixed Cooldown HUD mana/range tinting across all clients, and verified **350/350** tests with zero analyzer errors.

### <span style="color:#0cf">v0.4.7</span> (2026-12-27)

* **3-HUD &amp; Dashboard Overhaul.** Expanded `/sst` to `860×1080` with a 2-column class-filtered layout, organized into **1. Main HUD**, **2. Cooldown HUD** (6-icon default + 2–12 slider), and **3. Class Utility HUD** (movable on WoW Forever); reclassified misplaced rotation spells to Main HUD; expanded Hunter traps to all 4 slots (**Immolation**, **Explosive**, **Freezing**, **Frost**) with Forever shared cooldown support and `/reload` restoration.
* **Spark, Cast Bar, Darker Backgrounds &amp; Hit-Only Flash.** Synced the swing spark directly to timer progress and hid it on combat end, restored the Hunter cast bar's own color, darkened bar backgrounds to `0.85` alpha, and gated swing landing flashes on actual hits across both Classic and WoW Forever. Your existing settings are preserved automatically (`v77`), with **347/347** passing tests and zero analyzer errors.

### <span style="color:#0cf">v0.4.6</span> (2026-12-25)

* **Migrations split.** DB migration logic moved into `SuperSwingTimer_Migrations.lua` (`ns.DB_CURRENT_VERSION = 76`, `ns.MigrateDB`); `SuperSwingTimer.lua` calls `ns.MigrateDB()`. TOC and harness load it between Config and main. No schema change.
* **Typing pass.** Completed the `wowlua_ls` strict typing pass across shipped addon files (exported helpers, state tables, caches, status-bar/aura/icon classes, and Forever widgets); resolved type coverage reached **99.7%** with no errors or strict warnings beyond the baseline `unused-function` notices. Runtime behavior unchanged; `lua5.1 run_tests.lua` remains **341/341**.

### <span style="color:#0cf">v0.4.5</span> (2026-12-23)

* **<span style="color:#2ecc71">Shared Player-Aura Snapshot</span>**: The tracked-icon getters (buff, proc, seal, shield, aspect, trap rows) match against one player-aura scan per render pass instead of one 40-aura scan per tracked spell, with eager invalidation on `UNIT_AURA(player)` and a direct-scan fallback. The remaining direct scans (Paladin seals, proc buffs, Shield Block, prot buffs, Windfury ICD, Lightning Shield, Rapid Fire, Aspect, Slice &amp; Dice, Adrenaline Rush) were migrated too, and Lightning Shield takes its charge count from the same scan. Trap spellbook probes are cached for one second and cleared on spellbook changes. No behaviour change intended; the headless suite is **341/341**.
* **<span style="color:#2ecc71">Diagnostics Rebuild</span>**: `/sst diag` memoizes capture counts (0.25s TTL, invalidated on every capture) instead of re-walking the buffer multiple times per report; checks still run fresh per report (including both `BuildReport` calls in `D.Export`), errors freeze the preceding trace context, `/sst diag trace` shows recent events, the profiler reports honest per-hook rates including skipped hooks, and CPU reads `unknown` instead of a fake zero when client script profiling is off. The v0.4.5 review pass also fixed cast-fraction units (milliseconds on every supported client), trap-cache lookup failures (the candidate loop continues past a failed probe/fallback instead of stopping, result stays uncached), the Class Utility placeholder in move mode (re-applies live drag offsets so it follows the cursor), Cooldown HUD anchor before drag, trinket/consumable icon projection, slider steps reaching 15px, trace-age rounding, `/sst reset` vs. move-mode lock restore, and spark scaling agreement across all application paths, secret charge badges showing on Forever multi-charge spells, and a profiler tamper test with synchronized clocks.

### <span style="color:#0cf">v0.4.4</span> (2026-12-21)

* **<span style="color:#2ecc71">Proc Abilities In The Buff Row</span>**: Counterattack, Mongoose Bite, Overpower, and Riposte now paint in the Buff/Proc row instead of the Cooldowns HUD; Riposte gained a row icon it never had. Centre proc alerts are unchanged.
* **<span style="color:#2ecc71">Hunter Cast-Bar Clip Tint</span>**: The Steady/Multi-Shot cast bar now actually paints green (safe) vs. red (clipped) instead of always using the base colour.
* **<span style="color:#2ecc71">Cancelled-Cast Freeze</span>**: A `/stopcasting` or movement-cancelled Slam no longer leaves the melee bars pinned to the pause stamp until combat ends.
* **<span style="color:#2ecc71">Forever Hardening</span>**: Access-checked secret cooldown reads, glow entries keyed per aura frame (no session-long slowdown), and ability candidates merged into the buff container only so they stop eating the 16-frame debuff cap.
* **<span style="color:#2ecc71">Smaller Fixes</span>**: The diagnostics `events` check can report `errHook=top`, the orphaned "Rogue Energy Bar Fill" swatch is removed, and a redundant cooldown handle on a plain unlock is gone. The headless suite was **321/321** at that release.

### <span style="color:#0cf">v0.4.3</span> (2026-12-20)

* **<span style="color:#2ecc71">Unified Move Mode</span>**: One unlock (dashboard header, `/sst unlock`, or the Move HUD) now frees the swing bars and all three cooldown HUD groups together; locking saves them all. Added `MoveMode_UnlocksAllHudGroups`, bringing the headless suite to **311/311**.

### <span style="color:#0cf">v0.4.2</span> (2026-12-18)

* **<span style="color:#2ecc71">Deep CPU Optimization Pass</span>**: Wired `cooldownRefreshDirty` 0.5s secret-query caching and 10 Hz Forever HUD ticking, hoisted target checks, cached icon tints, reduced Forever glow checks to 10 Hz, removed per-tick closures in `UpdateForeverAuraIcons`, throttled `OnUpdate` power-bar/combo-point polling, and split Forever combo-point `SetValue` from `ClearAllPoints`/`SetPoint`.
* **<span style="color:#2ecc71">Audit Fixes &amp; Code Quality</span>**: Fixed `UNIT_AURA("target")` `elseif` short-circuiting multi-debuff classes, moved detached Cooldown HUD drag to a dedicated `_dragTicker` frame, resolved all `luacheck` warnings (**0 warnings / 0 errors**), and expanded the test suite to **310/310**.

### <span style="color:#0cf">v0.4.1</span> (2026-12-17)

* **<span style="color:#2ecc71">Independently Draggable HUD Groups &amp; Sizing Controls</span>**: Main, utility split, and class-utility groups each have their own dashboard lock toggle and saved Move Mode offset, alongside **Match Icon Size To Bar Width**, **Zoom Cooldown Icons**, **Cooldown Icon Border (px)**, class-utility/Forever spacing sliders, and per-spell utility icon toggles.
* **<span style="color:#2ecc71">Rogue Energy-Tick Phase Predictor</span>**: Derives the 2s tick phase from observed gains (known proc grants never re-anchor it) and hides the bar while the phase is unprovable.
* **<span style="color:#2ecc71">Cross-Client Engine &amp; Safety Hardening</span>**: Added per-hook `OnUpdate` quarantine + `/sst diag errors` capture, family-aware GCD probe and fallback re-stamping, Forever `UNIT_COMBAT` parry haste, hunter no-clip cast-bar tinting, Shaman weave marker/anchor fixes, aura-based trap spring detection, stance tri-state, Classic totem painter, DB schema `v74`, and **290/290** headless tests.

### <span style="color:#0cf">v0.4.0</span> (2026-12-16)

* **<span style="color:#2ecc71">Class Utility Row, Trap Icons &amp; Centre Proc Callouts</span>**: Added the dedicated class-utility long-buff row (with Forever native hand-over), Fire/Frost trap icons with cooldown sweeps and vertical placed-duration bars (`TrapCooldownVerdict` on Forever), resurrected Rogue/Druid combo points, weapon-enchant icons, and icon-only centre proc alerts.
* **<span style="color:#2ecc71">Cooldown HUD &amp; Class Expansions</span>**: Added trinket/consumable slots, full racial/utility catalog, split-utility mode, power-cost ghost segment, GCD expiry markers, Shaman totem icons, Rogue pooling wash, Feral Shred icon, generic cast/channel bar, and DK rune row.

### <span style="color:#0cf">v0.3.9</span> (2026-12-08)

* **<span style="color:#2ecc71">Hunter Raid &amp; Trap Weaving Suite</span>**: Added the 2-slot **Armed Trap Bar** (Fire + Frost 60s countdowns), optional **Deadzone Audio Alert** (`5–8 yd`), **Aspect of the Pack** daze-warning glow, fixed Immolation/Explosive Trap cast + DoT effect IDs, and added Forever Hunter/Shaman abilities + `C_SpellActivationOverlay` reactive proc glow to the Cooldown HUD.
* **<span style="color:#2ecc71">Forever Swing &amp; Raptor Tint Hardening</span>**: Tightened `UNIT_COMBAT` + `PLAYER_SWING` synchronization (physical-school filter, closest-slot resolution, prior-landing flush) and eliminated the stuck **Raptor Strike** yellow tint and 20 Hz `ApplyVisibility` thrash.
* **<span style="color:#2ecc71">Performance &amp; Schema</span>**: Gated off Classic 2s Rogue/Druid energy ticks on WoW Forever, fixed Cooldown HUD 20 Hz idle sleep on Forever, bumped DB schema to `v71`, and expanded the headless suite to **245/245**.

### <span style="color:#0cf">v0.3.8</span> (2026-11-27)

* **<span style="color:#2ecc71">SavedVariables Nil-Safety</span>**: The migration now returns the table it normalized (seeding defaults if the client supplied none), and every remaining apply path guards the specific table it writes — a settings write can no longer abort an apply pass and leave bars half-applied.
* **<span style="color:#2ecc71">Secret-Safe Class Lookups</span>**: Forever buff/debuff rows and the combat timer sweep gate on a real, non-secret class token before indexing class tables.
* **<span style="color:#2ecc71">Analyzer &amp; Gate Cleanup</span>**: `wowlua_ls` 0.39 reports **0 errors** (down from 270), `.wowluarc.json` library roots now match this tree's `Lib/`, and the release gate is `luac5.1 -p` + `lua5.1 run_tests.lua` (**232/232**) + a per-file `wowlua_ls` check.

### <span style="color:#0cf">v0.3.7</span> (2026-11-14)

* **<span style="color:#2ecc71">Centered Class Cooldowns HUD (<code>/sst cd</code>)</span>**: Added a dynamic group anchored `4px` below your Power Bar showing `25×25px` flush icons for abilities your character currently knows, with a dark-to-light cooldown swipe and a 5-second ready gold glow.
* **<span style="color:#2ecc71">Obsidian Studio Dashboard (<code>800×1100</code>)</span>**: Rebuilt `/sst` with 9 sidebar tabs, live cross-tab search with `(n)` badges, logo-matched palette (`Logo_128.tga` / `Logo_64.tga`), Blizzard AddOns launcher page, and complete settings & color coverage.
* **<span style="color:#2ecc71">Upgraded Diagnostics Console &amp; Alerts</span>**: Added live KPI color coding, defaulted the Diagnostics tab to **Full**, added `timers`, `warnings`, and `taints` checks, fixed 2-arg `LUA_WARNING` & error-handler re-chaining, and enabled per-issue chat alerts.

### <span style="color:#0cf">v0.3.6</span> (2026-11-14)

* **<span style="color:#2ecc71">Unified 5-Second Icon Glow</span>**: Class buff and target-debuff icon rows now run the `LibCustomGlow` animation and the gold pulse over the same final 5 seconds — the animation used to stop at 2s while the pulse ran on to 4s — and the native Forever buff/debuff rows widen from 4s to 5s. The toggle is now **Aura Expiring Glow (5s)**.
* **<span style="color:#2ecc71">Secret-Safe Glow Overlay</span>**: The Forever glow overlay no longer does arithmetic on `GetFrameLevel` (a secret aspect), so a restricted button cannot leave it rimless; each overlay also updates inside its own `pcall`, and `/sst diag auraGroup` reports `glowFail=<rim>/<update>`.

_(See [CHANGELOG.md](CHANGELOG.md) for the complete version history.)_

---

## Feedback & Issues

Found a bug or have a feature request? Please open an issue on [GitHub Issues](https://github.com/ssdeanx/SuperSwingTimer/issues) and include the output of `/sst diag export` if reporting a bug.
