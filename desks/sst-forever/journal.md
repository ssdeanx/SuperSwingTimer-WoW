# Desk: sst-forever

**Purpose:** make SuperSwingTimer load and run correctly on WoW Forever (1.60.1.70790)
by gating every Forever-restricted path, without changing behavior on Classic Era,
TBC Anniversary, or Titanforge.

**Scope:** /home/sam/SuperSwingTimer-WoW (write), /home/sam/wow-ui-source
(read-only, branch `forever`). No game install folders. No destructive git.

**Rule from operator:** do not remove features to make Forever work — gate them.
Interface version is correct and out of scope.

**Evidence grades:** verified (addon code / wow-ui-source), in-game, open.

## 2026-11-06 — Desk opened; Forever gate audit

- state: open
- did:
  - Confirmed Forever API surface from origin/forever:
    C_SwingTimer.{EnableRangeCheck, IsTargetWithinSwingRange}, PLAYER_SWING
    (swingDuration, swingType), PLAYER_SWING_RANGE_UPDATE, Enum.PlayerSwingType
    {MainHand=0, OffHand=1, Ranged=2}.
  - Confirmed secret-value predicates: C_Secrets.HasSecretRestrictions,
    ShouldUnitSpellCastingBeSecret, ShouldUnitStatsBeSecret, ShouldUnitPowerBeSecret,
    ShouldUnitIdentityBeSecret; sanitizers `scrub` / `scrubsecretvalues`;
    `issecretvalue`.
  - Confirmed secret-returning APIs the addon calls: UnitAttackSpeed,
    UnitRangedDamage, UnitCastingInfo, UnitChannelInfo, UnitHealth, UnitHealthMax,
    UnitPower, UnitPowerMax, UnitGUID, UnitName, GetSpellCooldown, C_Spell.GetSpellCooldown.
- next: gate every call site; add Forever regression tests; bump version.

## 2026-11-06 — [signal:done] Forever gate hardened; v0.3.0 prepared

- state: done (working tree; in-game verification pending)
- did:
  - Audited every Forever-restricted call site against origin/forever docs
    (secret markers, C_SwingTimer, C_CombatLog.IsCombatLogRestricted,
    scrubsecretvalues). 17 defect groups fixed, all additive gates.
  - Removed the `SafeNumber(x) or tonumber(x)` fall-through that re-read
    secret values; hardened aura/cooldown tables, cast payloads, spellcast
    payloads, GUID/name comparisons, power/health reads.
  - Corrected the CLEU gate to the authoritative client query; kept
    PLAYER_SWING ownership of the native swing duration.
  - Bumped TOC + Lua fallbacks + tests + README + CHANGELOG to v0.3.0.
  - Gates: 171/171 tests, luac clean, luacheck 0/0.
  - Bench: bench/findings-sst-forever-0.3.0.md.
- next: operator in-game check on WoW Forever (/sst diag), then tag/zip v0.3.0.


## 2026-11-06 — Second pass: pass-through + full coverage

- state: done (working tree; in-game verification pending)
- did:
  - Re-scanned all 194 secret-bearing function entries in origin/forever docs
    against every runtime file; remaining call sites are gated.
  - Implemented pass-through: secret UnitPower/UnitPowerMax now render through
    SetMinMaxValues/SetValue/SetFormattedText, secret enemy UnitName renders
    through SetText, bar labels display secret text without comparing it.
    (SetValue/SetMinMaxValues/SetText/SetFormattedText are AllowedWhenTainted.)
  - Gated UnitPowerType (powerType/powerToken), the secret BarValue readback in
    GetBarProgressFraction, the legacy UnitAura fallback, and the CLEU payload
    (7 fields).
  - PLAYER_SWING is now the single owner of swing starts/flashes when present,
    so CLEU cannot double-start the same swing.
  - Removed all truthiness tests on raw secret API returns (8 sites).
  - Added C_Secrets.HasSecretRestrictions() build-level fast path.
  - Tests 171 -> 173; bench findings updated (F18-F27).
- next: operator in-game check on WoW Forever (/sst diag), then tag/zip v0.3.0.


## 2026-11-07 — Hotfix: ranged cycle + fail-open detector

- state: done (working tree; awaiting in-game confirmation)
- did:
  - Traced the 120x "numeric conversion on a secret number" error to
    GetPlayerRangedHastePercent, which StartSwing("ranged") calls before writing
    the timer. Every ranged start aborted; melee was unaffected.
  - Removed both fail-open paths in ns.IsSecretValue (build-flag fast path and
    probe self-test) and added behavioural probes; SafeNumber now pcall-wraps
    tonumber and re-verifies the result.
  - Restored the CLEU Auto Shot fallback with a 1s native-start guard.
  - Added /sst diag "secrets" and "ranged" lines for in-game proof.
  - Tests 173/173; bench updated with the root-cause trace.
- next: operator reinstalls, runs /sst diag, and reports the secrets/ranged lines.


## 2026-11-07 — Forever native aura groups (buffs/debuffs) + class data

- state: done (working tree; in-game verification pending)
- did:
  - Root cause: C_UnitAuras.GetAuraDataByIndex is SecretWhenUnitAuraRestricted;
    while restrictions are active every AuraData field except auraInstanceID /
    isHelpful / isHarmful / isFromPlayerOrPlayerPet / isNameplateOnly / isRaid
    may be secret, so the classic scan-and-match path cannot identify an aura.
    ns.UnitAura correctly returns nil, which is why buff icons and debuff bars
    went blank on Forever.
  - New SuperSwingTimer_Forever.lua (loaded last, inert off Forever) declares
    the tracked spell IDs to the client's AuraContainer intrinsics
    (CustomAuraContainerTemplate). The client matches auras in secure code and
    writes icon/duration/stacks/bar values; no secret value enters addon logic.
  - Buff row (player, HELPFUL) shown only while ns.IsAuraDataSecret(); classic
    icon groups keep running whenever auras are readable (cooldown-only icons,
    4s glow and formatting preserved). Debuff row (target, HARMFUL|PLAYER) is
    additive and always available, with a 3px duration bar and stack count.
  - Anchoring reuses ns.debuffStackIconOffset published by RestackDebuffBars.
  - Forever class data from bench/forever-melee-changes.md folded in: new
    Warrior/Rogue/Druid/Shaman/Paladin/Hunter buffs and debuffs; removed Mangle,
    Faerie Fire (Feral), Seal of Vengeance/Corruption.
  - /sst diag "auraGroup" line; Forever Debuff Icon Group toggle.
  - Tests 173 -> 184 (SST-ForeverAura incl. recording-container wiring test).
- open: live-client check of AuraContainer creation (/sst diag auraGroup);
  Slam 1240193 + Improved Slam 12862 swing-delay rule; Windfury proc
  PLAYER_SWING filtering; server-derived debuff aura IDs.
- next: operator reinstalls, reports /sst diag auraGroup + secrets lines, then
  verify buffs/debuffs in combat on Forever.

## 2026-11-07 — Shaman weaving + Forever rank/aura-ID audit

- state: done (working tree; in-game verification pending)
- did:
  - Maelstrom Weapon: aura 408505 (Instant, 30 s, -20% Lightning Bolt; verified
    on Wowhead Forever + ForeverDB), talent 408498 (Enhancement tier 6, 5
    ranks). Forever only: scan 408505 then 408498; apply the reduction to
    Lightning Bolt only; reset stale stacks when the aura is unreadable; clear
    the cache on a successful Lightning Bolt.
  - Weave marker: recomputed from the live MH swing duration every frame, and
    ClearWeavePreview() now runs when the render loop idles so a previous
    swing's breakpoint cannot stay on screen.
  - Debuff ownership: the native row uses HARMFUL|PLAYER (client own-caster
    filter), so another hunter's Serpent Sting or shaman's Flame Shock never
    replaces yours on a shared mob.
  - Aura-ID audit: direct debuffs use the cast ID (verified Serpent Sting
    25295, Flame Shock 29228, Rend 11574, Thunder Clap 6343, Demo Shout 1160,
    Sunder Armor 7386); triggered talents differ (Flurry 12320, Vengeance
    20050, Seal of Fury 1311647, Venom 1310703, Deep Wounds 12721).
  - Rank audit: Serpent Sting 25295, Hunter's Mark 14323-14325, Wing Clip
    14267/14268, Frost Shock 8058/10472/10473, Rupture 11275, Rake 9904 (9907
    is Faerie Fire; shared table bug fixed), Faerie Fire/Demo Roar/Lacerate/
    Judgement ranks, all verified buff ranks + triggered buff IDs.
  - New Forever abilities added as per-class candidates.
  - /sst diag: maelstrom + weave lines.
  - Tests 184 -> 191.
- open: in-combat Maelstrom stacks may be secret (the native icon displays
  them; the weave math falls back to 0); Bloodthirst / Shaman Flurry buff aura
  IDs are not published; live AuraContainer check still pending.
- next: operator runs /sst diag (auraGroup, maelstrom, weave) and checks
  Serpent Sting / Flame Shock ownership in combat.

## 2026-11-12 — [signal:done] v0.3.4 bump + audit of 7d52a77

- **Worked on:** audited HEAD `7d52a77` ("harden nil-safety") via `git diff HEAD~1`
  after confirming the worktree was clean; bumped the release to **v0.3.4** across
  `SuperSwingTimer.toc:8`, `SuperSwingTimer_Constants.lua:59`,
  `SuperSwingTimer_Config.lua:2233,2531`, the TOC assertion
  `SuperSwingTimer_Tests.lua:152` and the harness mock `run_tests.lua:111`; added the
  `## v0.3.4 - 2026-11-12` CHANGELOG section and synced README (badge, What's New,
  settings mock, Recent Releases).
- **Audit result:** nearly every "nil-safety" hunk in `SuperSwingTimer_ClassMods.lua`
  and `SuperSwingTimer_State.lua` is a provable no-op (reading a table with a nil key
  is legal, and the duration comparisons already sit behind `type()` checks). The one
  real guard is `SuperSwingTimer_UI.lua:1798` `if not t or t.state ~= "swinging"`.
- **Finding (latent defect, NOT fixed):** `LibClassicSwingTimerAPI.lua:635-648` lost
  `local offset = now - unit.pauseSwingTime` while lines 638/647 still add `offset`.
  Unreachable in the shipped addon — the TOC loads neither vendored swing lib nor
  LibRangeCheck, and nothing outside `Lib/` references them. Invisible to both linters
  (`.luacheckrc` excludes `Lib`; `.luarc.json` gained an `offset` global).
- **State:** gates 195/195 tests, `luacheck .` 0 warnings / 0 errors in 15 files,
  `luac5.1 -p` clean. Worktree carries the 7-file version/docs diff, uncommitted.
  No product-code fix applied (not authorized). Mnemon: Document
  `SuperSwingTimer v0.3.4 release (2026-11-12)` created, 6 facts + pointer refreshed.
- **Next step:** operator decides on the `offset` restore (and dropping the `.luarc`
  global), then verifies v0.3.4 in-game; `MEMORY.md` still says v0.2.7 / 150 tests.

## 2026-11-12 — exact distance bar + stance `?` diagnosis

- **Worked on:** operator reported the Forever distance bar stuck grey and the
  aspect/stance icon showing `?` with the combat/encounters CVar on. Rebuilt
  `SuperSwingTimer_Forever.lua` §10 so the bar reads **exact yards**:
  `ClosestUnitPosition` → `UnitDistanceSquared` (sqrt; `checkedDistance == false`
  now ACCEPTED because it only means "not range-checked", see
  `Blizzard_UnitFrame/Shared/CompactUnitFrame.lua:1069`) → `UnitPosition`
  player/target with same-map, secret and finite guards. Fill is
  `(yards-5)/(41-5)*max`: full at ≤5 yd, empty at ≥41 yd.
- **Band contract (operator-stated):** 1-5 green, 5-8 yellow dead zone, 8-41
  blue, beyond 41 grey. `ns.GetForeverDistanceBandFromYards` now owns the colour
  because `GetHunterRangeState` falls back to `"outOfRange"` when every client
  range check answers nil — that fallback was painting a 20 yd target grey.
- **Secret safety:** secret readings still pass straight to `SetValue` untouched
  and are never compared, clamped or divided; coordinates that are secret return
  nil rather than being subtracted.
- **Gates:** 196/196 tests, luacheck 0/0 in 15 files, `luac5.1 -p` clean.
  Mutation proof: removing the position source fails `DistanceBar_ReadsCreatureDistanceFirst`;
  removing the exact-band override fails `DistanceBar_UpdatesFromDistanceApi`.
- **Stance `?` (still open):** the marker is drawn only for HUNTER + inCombat +
  inactive native slot + no shapeshift form. `stanceContainer:SetEnabled(true)`
  is a no-op (`SetEnabled` is not on the container mixin); `AddAuraSlot` shape is
  valid. `/sst diag` `auraGroup` now prints `stanceSlot=` and `shapeshiftIcon=`
  to separate "slot never created" from "slot exists, no aura matched".
- **Next step:** operator runs `/sst diag` (auraGroup + distance) in-game on
  Forever with the CVar on, then we pin the stance root cause.

## 2026-11-12 — 30×25 aura icons + sweep on both rows

- **Worked on:** operator asked for buff and debuff icons at 30w×25h, the same
  cooldown swipe on buffs, and (after checking) the answer was "debuffs can keep
  bar but not buffs, cooldown sweep on both".
  - Measured first: buffs rendered **23×18** (slider default 25 minus
    `BUFF_ICON_WIDTH_TRIM=2` / `BUFF_ICON_HEIGHT_TRIM=7`), debuffs **22×22**
    hardcoded — `db.foreverDebuffIconSize` had no DB default and no slider.
  - Added `ns.GetForeverIconDimensions(iconWidth)` (width = configured value,
    height = width × 25/30, 8 px clamp), deleted the trim constants, and routed
    buff + debuff dimensions through it. Debuff container now receives
    `width`/`height` and `withCooldown = true`; buffs unchanged
    (`withBar = false, withCooldown = true`).
  - DB: six per-class `*BuffIconSize` defaults → 30, `foreverDebuffIconSize = 30`,
    schema 66 → **67** with a step that only moves a stored 25/22 (custom sizes kept).
  - `/sst diag auraGroup` prints `debuffIcon=`.
- **Gates:** 198/198 tests, luacheck 0/0 in 15 files, `luac5.1 -p` clean.
  Mutations: 1:1 aspect fails `IconRows_ShareThirtyByTwentyFiveShape`; renaming the
  v67 step breaks the migration ladder tests.
- **Not verified:** the in-game look (30×25 proportion, debuff sweep) — operator
  needs to eyeball it after reload.
- **Next step:** operator checks icons in-game; stance `?` still needs the
  `auraGroup` readout (`stanceSlot=`) from a restricted encounter.

## 2026-11-12 — distance bar 0.0 yd regression + 0-test harness

- **Symptom:** operator reported the bar stuck green. His `/sst diag` line proved
  it: `band=outOfRange exactBand=melee src=unit dist=0.0yd` — `UnitDistanceSquared`
  answers **0 + checkedDistance=false** for a live hostile target on Forever.
- **Cause:** my v0.3.4 change accepted unchecked `UnitDistanceSquared` readings, so
  the bar read 0.0 yd → full + melee-green permanently. Blizzard gates on the same
  flag (`CompactUnitFrame.lua:1069`).
- **Fix:** the reader now requires `checkedDistance == true` (or a secret flag) for the
  squared source and otherwise falls through to exact `UnitPosition` math. Tests
  updated (checked converts; unchecked 0 and unchecked 400 both rejected). Mutation:
  re-accepting unchecked readings fails `DistanceBar_ReadsCreatureDistanceFirst`.
- **Harness regression found:** operator commit `8f3a094` switched groups to
  `WoWUnit:New(...)` but `run_tests.lua` only implemented `__call`, so the suite
  discovered **0 groups** while still printing "ALL TESTS PASSED". Added
  `WoWUnitMock:New`; also fixed the test's `ClosestUnitPosition` mock (it guarded on
  `unit ~= "target"` but the API takes a creature ID). Now 14 groups / 198 tests.
- **Still ambiguous:** if "ranged bar" means the Auto Shot swing bar, green is
  `useClassColors` (default true) returning the Hunter class colour for `ranged` — not
  a bug. Asked the operator to confirm which bar before touching colour logic.
- **Next step:** new `/sst diag` should show `src=position` (or a real `dist`), and the
  stance `?` still needs a restricted-encounter `auraGroup` readout.

## 2026-11-14 — [signal:done] v0.3.7 code/changelog/README audit

- state: done (audit only; no addon code, changelog, README, or tests changed)
- did:
  - Verified version surfaces: TOC, Constants fallback, run_tests mock, and Tests TOC assertion all report v0.3.7; DB schema 70.
  - Gates passed: `luac5.1 -p` clean, `luacheck .` 0 warnings/0 errors across 16 files, `lua5.1 run_tests.lua` 229/229 in 0.211s, `git diff --check` clean, working tree clean.
  - Cross-checked v0.3.7 changelog and README claims against code: 9 tabs, 800x1100 panel, 25x25/0px/4px cooldown HUD geometry, 5s glow, inverted swipe, Arcane Shot, four client families, diagnostics defaults, glow counters, gcdTickerColor sync, weave spark layer, and power-bar anchor caching.
  - Persisted audit as Mnemon document `SuperSwingTimer v0.3.7 audit — code, changelog, and README` (id cf58e668-b413-4c82-8183-00e49c575d44) plus two facts.
- findings:
  - Repository `MEMORY.md` is stale (v0.2.8/DB66/12 files/162 tests).
  - `.omg` state files are stale (v0.2.3-era values).
  - Prior Mnemon fact was stale (v0.3.6/210 tests).
  - v0.3.7 changelog omits the headless-suite count line used by prior releases; current verified gate is 229 tests and 16 luacheck files.
  - README "16,000+ downloads" is a marketing claim not verifiable from the repository.
  - No addon-source TODO/FIXME markers except vendored LibRangeCheck.
- next: operator can update stale repository memory/docs separately if desired; no code action required.

## 2026-11-16 — Deep audit of current code + recent changes; Mnemon refreshed

- state: done (audit only; no addon/test/TOC/changelog/README edits)
- worked on: re-established baseline at HEAD `8cf2953` (`feat: add class cooldowns HUD...`); confirmed v0.3.7 aligned across TOC/Constants/run_tests/Tests/changelog/README, DB schema 70, TOC interfaces `11509,20506,38002,16001`. Read the full new 1546-line `SuperSwingTimer_CooldownHUD.lua` plus HEAD diffs for State/Forever/Diag/UI/main/Config; verified the secret APIs against `/home/sam/wow-ui-source` (branch `forever`) and the helper definitions in `SuperSwingTimer_Constants.lua:143-405`. Traced CLEU scrub gating, HUD event dispatch, DB defaults vs migrations, and error-handler re-chaining.
- gates: `luac5.1 -p` clean; `luacheck .` 0 warnings / 0 errors in 16 files; `lua5.1 run_tests.lua` 229/229 (0.244s); `git diff --check` clean.
- findings: no new shipped-code defect. Latent vendored `offset` defect (`Lib/LibClassicSwingTimerAPI/...:635-648`) confirmed still present but unreachable and already in Mnemon — documented, not fixed. Repository `MEMORY.md` stale (v0.2.8/DB66/12 files/166 tests). OPEN: CooldownHUD `:1163` treats unknown `knownRealCd` as on-cooldown — needs in-game `/sst diag cooldownHud` proof, not a confirmed bug. Full artifact: `bench/findings-sst-v0.3.7-2026-11-16.md`.
- mnemon: 5 new atomic facts (HEAD change surface, Forever API verification, HUD defaults/event wiring non-issues, OPEN cooldown fallback, MEMORY.md drift); new version-synced Document `816ea2d2-a881-4074-8303-3ac8b947070a` (rev 1); stale hot-memory pointer replaced (entryCount 16). Prior v0.3.7 doc `cf58e668` kept as baseline.
- next: operator verifies v0.3.7 in-game across the four clients; decide separately on stale repo docs and the vendored `offset` restore. Update the new Mnemon doc's sync-anchor table on the next version bump instead of creating a duplicate.

## 2026-11-16 — Companion docs synced (operator request)

- worked on: updated `workshop.md` (four client families incl. WoW Forever 16001, current hunter-path line refs, v0.3.7/HEAD/gates, Mnemon pointers, audit summary) and `hands-up.md` (sync note; HU-007 rechecked at `State.lua:1278-1296`, still open — no verdict invented; no new hands-up from this audit).
- mnemon: audit Document `816ea2d2-a881-4074-8303-3ac8b947070a` updated to revision 2 with a "Workspace companion docs" section and both files added to sourcePaths.
- next: nothing pending from this sync; keep both files aligned with the sync-anchor table on future version bumps.

## 2026-11-27 — [signal:done] BugSack triage: ADDON_ACTION_FORBIDDEN out of RefreshCombatLogRegistration

- state: done (triage only; no addon code, test, TOC, changelog or README edits)
- input: operator BugGrabber capture, one unique signature, taken on the v0.3.8
  working tree — trace lines `SuperSwingTimer.lua:1568` and `:1931` match the tree
  exactly (HEAD `c68f024`, committed 2026-11-27 05:57), not v0.3.7.
- finding (verified): `ns.RefreshCombatLogRegistration` (`SuperSwingTimer.lua:1564-1572`)
  calls `pcall(frame.UnregisterEvent, frame, "COMBAT_LOG_EVENT_UNFILTERED")` at `:1568`
  whenever `ns.IsRestrictedCombatLog()` is true. On Forever the client refuses that
  call: `ADDON_ACTION_FORBIDDEN`, function reported as `UNKNOWN()`. `RegisterEvent` /
  `UnregisterEvent` carry `ChecksForbiddenAspects = { self, EventRegistrations }`
  (`wow-ui-source` origin/forever: SimpleFrameAPIDocumentation.lua:1019-1023 and
  1598-1602; ForbiddenAspectConstantsDocumentation.lua:17). `pcall` swallows the Lua
  error but not the taint event the client fires before the call returns — the pcall
  is visible in the operator's own trace, so this is evidenced, not inferred.
- impact: one taint per restricted transition (`PLAYER_ENTERING_WORLD`,
  `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`); BugSack prints `1x` because it
  dedupes the identical signature. The capture lands in SST's own Diag as source
  "taint", so `/sst diag` `taints` fails and the login summary counts it.
  Functionally the unregister never takes effect, so CLEU stays subscribed while
  restricted; `ns.HandleCLEU` already scrubs the seven CLEU fields and bails on
  secret values, so the timers themselves are unaffected.
- open (not verified): whether the client marks the frame with the aspect when the
  restriction engages, or gates the CLEU event name; neither is observable from the
  client Lua. In-game check: `GetForbiddenAspects()` /
  `HasAnyForbiddenAspects(Enum.ForbiddenAspect.EventRegistrations)` on
  `ns.eventFrame` while `cleuRestricted=true`.
- fix proposed, NOT applied: subscribe CLEU at most once, only while the client
  reports the log readable, and never unregister; `:1568` is the only
  `UnregisterEvent` in the addon (`SuperSwingTimer_SoD.lua:345` already follows
  register-once). Needs a suite case proving no unregister under restriction and a
  single register attempt.
- next: operator decides whether the patch + regression test are applied to the
  v0.3.8 tree before the next in-game pass.

## 2026-11-27 — [signal:done] Hunter Raptor Strike MH tint can outlive the queue (ranged→melee report)

- state: done (triage only; no addon code, test, TOC, changelog or README edits)
- input: operator in-game report — "sometimes even after raptor strike lands the
  MH bar is still colored; usually when I go from ranged and run it with raptor
  strike". Read as the yellow `HUNTER_RAPTOR_TINT` on the main-hand bar (the only
  writer pair is ClassMods 5941 / 5976).
- finding 1 (verified by reading): `ApplyVisibility` drops the tint owner without
  restoring the color — SuperSwingTimer_UI.lua:2763-2765 sets
  `ns.hunterQueuedMeleeSpell = nil` while the bar keeps `SetStatusBarColor(1,.92,.2)`.
  The poll's only self-heal is gated on that same flag
  (ClassMods 5948 `if ns.hunterQueuedMeleeSpell then`), so after the orphan the tint
  can only be cleared by `OnMeleeSwing` (swing landing), any player cast success,
  `ClearHunterQueueTint` or `ApplyBarColors` — all incidental.
- finding 2 (verified): because the flag is re-set every poll and re-orphaned by the
  visibility pass in the same tick, `queueChanged` is true on every 50 ms tick while
  a strike is queued during a ranged cycle, so `RefreshHunterVisibility()` (a full
  `ApplyVisibility` pass) runs ~20x/s — visibility churn that also makes the "which
  tick won" race the reason the symptom is intermittent.
- open (needs capture): whether the surviving yellow is cleared by the melee landing
  callback or skips it (timer reset mid-swing, landing already fired, or the swing
  never tracked). `ReproduceHunterTintStuck`-style /sst diag line proposed:
  queued token, IsCurrentSpell, tint applied, mh state + landing flags.
- fix proposed, NOT applied: track `ns.hunterQueueTintApplied` (set by the tint
  write, cleared inside `RestoreMainHandColor`), use it instead of the token for
  `queueChanged` and for the poll's restore gate. ~6 lines in the poll; removes both
  the orphan and the per-tick ApplyVisibility thrash.
- next: operator decision (same off-by-default editing rule as the CLEU finding).

### 2026-11-27 addendum — CLEU taint recurs at login (3x); log is restricted from login on Forever

- Operator re-ran the v0.3.8 tree and captured the same signature 3x at login
  (`SuperSwingTimer.lua:1568`, `RefreshCombatLogRegistration`). No code has changed
  since the first capture, so this is the same defect, not a new one.
- Operator statement: the combat log is secret on WoW Forever. Consequence recorded:
  if `C_CombatLog.IsCombatLogRestricted()` is true from login, the `else` branch at
  `:1570` (subscribe) can never run on Forever — the only branch that executes is the
  forbidden unsubscribe at `:1568`. The function's whole "toggle with the restriction"
  contract is unreachable on that client, and CLEU is therefore never subscribed there
  (extra attacks / parry haste / enemy swing bar / Auto Shot CLEU fallback are inert,
  by client design, not by addon regression).
- Revised fix (supersedes the one-shot helper): delete `ns.RefreshCombatLogRegistration`
  and its three call sites (main.lua 1930-1932, 2015-2017, 2034-2036), keep the
  load-time `if not restricted then RegisterEvent end`. On Classic/TBC/Titan the
  deleted branch was an idempotent re-register, so behaviour is unchanged; on Forever
  the deleted branch was the only executing one, and it only ever raised the taint.
- next: awaiting an explicit operator "apply" (audit-only rule in force).

## 2026-11-27 — [signal:done] FIXED: CLEU login taint + Forever swing resolution via UNIT_COMBAT

- state: done (code changed at operator request after the 4th identical capture)
- change 1 — taint source deleted: `ns.RefreshCombatLogRegistration` and its three
  call sites (main.lua PLAYER_ENTERING_WORLD / PLAYER_REGEN_DISABLED /
  PLAYER_REGEN_ENABLED) are gone. `UnregisterEvent` no longer appears in any addon
  file. The CLEU subscription is decided once in `RegisterEvents`.
- change 2 — Forever swing resolution: `UNIT_COMBAT` is registered (units "player"
  and "target") only when `ns.isForever`, and dispatched to the new
  `ns.HandleUnitCombat(unitTarget, combatEvent)` in State.lua. It reads only the
  unit token + outcome tag (payload `amount` is a secret value) and fires the
  pending mh/oh landing through `FireSwingLanding` within a 0.35s due window, so a
  spell hit on the target cannot resolve a swing that just started. Incoming damage
  is ignored on purpose: Forever suppresses live enemy-swing tracking while the log
  is restricted.
- cross-client: UNIT_COMBAT registration is gated on `ns.isForever`; Classic Era /
  TBC Anniversary / Titanforge event sets and CLEU path are unchanged, and the
  deleted toggle was an idempotent re-register on those clients.
- gates: `luac5.1 -p SuperSwingTimer*.lua run_tests.lua` clean; `lua5.1 run_tests.lua`
  234/234 (232 + 2 new: `ForeverGate_UnitCombat_ResolvesDueLandingOnly`,
  `ForeverGate_CombatLogToggle_IsRemoved`); mutation proof — window set to -99 fails
  the UnitCombat case, restored and green. lsp_diagnostics: 0 errors / 0 warnings on
  main.lua and State.lua (hints only; the 4 Tests-file `invalid-op` warnings are
  pre-existing in the untouched `ForeverGate_PlayerSwing_DefersLandingCallbacks`).
- next: operator login check on Forever — BugSack should stay clean; melee landing
  flash / Raptor tint now resolve from UNIT_COMBAT.
