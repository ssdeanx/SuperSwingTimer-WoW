# workshop map

Root: `./` — Path A, existing directory, local-only. This file is the map
(`README.md` stays the addon readme).

## skill family

- `workshop-create` — this scaffold
- `desk-open` — create and resume desks (`journal.md` + `.signals/`)
- `desk-journal` — write and read journal entries
- `bench-read` — read shared artifacts
- `signal-write` — emit signals: hands-up, blocked, done, checkpoint,
  partnership

## layout

- `desks/` — one folder per desk: `journal.md` + `.signals/`
  (see `desks/README.md`). Live desk: `sst-forever`.
- `bench/` — shared files: findings, verdicts, drafts, reports
  (see `bench/README.md`). Current audit report:
  `bench/findings-sst-v0.3.7-2026-11-16.md`.
- `hands-up.md` — operator escalation trail. Real hands-ups are also
  `signal-write` escalation signals in the raising desk's `.signals/`
  plus a `[signal:hands-up]` marker in that desk's journal
- `CAIRN.md` — operating disposition, verbatim from `workshop-create`
- `workshop.md` — this map

## opening a desk (per `desk-open`)

1. Name it: short, descriptive, kebab-case.
2. If `desks/<name>/journal.md` exists, the desk is live — read it and
   resume, never overwrite.
3. Otherwise create `journal.md` + `.signals/` and write the first entry:
   purpose, scope, next step.

## sessions (per `desk-open`, `desk-journal`, `signal-write`)

1. Start: read the journal, check the bench.
2. Work. Emit signals for state changes that affect the room
   (escalation sorts above execution on the dashboard).
3. End: append a journal entry — done, state, next step.

## this project

SuperSwingTimer is a WoW addon (Lua 5.1). The workshop root is the addon
repo, so workshop files are never addon code:

- Never reference `desks/`, `bench/`, `workshop.md`, `CAIRN.md`, or
  `hands-up.md` from any `.toc` load list.
- Exclude all of them from release zips.
- Gates (verified 2026-11-16): `lua5.1 run_tests.lua` → **229/229 in
  0.244s**; `luac5.1 -p SuperSwingTimer*.lua run_tests.lua` → clean;
  `luacheck .` → **0 warnings / 0 errors in 16 files** (`Lib/` excluded,
  so vendored edits still need `luac5.1 -p`); `git diff --check` → clean.
- Durable project knowledge lives in Mnemon Memory Space
  `SuperSwingTimer-WoW` (id `default`) and version-synced Documents.
  Current audit Document: `816ea2d2-a881-4074-8303-3ac8b947070a`
  (v0.3.7, 2026-11-16); prior baseline: `cf58e668-b413-4c82-8183-00e49c575d44`.
  Recall before editing addon Lua or cutting a release.

## what this desk learned

**Client contract (four families, current as of 2026-11-16)**

- `classic_era` 1.15.9 = normal Era, hardcore, and SoD. CLEU and
  `UNIT_SPELLCAST_*` carry **numeric spell IDs**.
- `classic_anniversary` 2.5.6 = TBC Anniversary. Payloads carry
  **localized spell names**.
- `classic_titan` 3.80.2 is the third client. Matchers must keep both
  shapes working; new matching is additive only.
- `WoW Forever` Interface `16001` (Camelot 16001, Blizzard's official
  client, **not** a private server) is the fourth family. Restricted
  values are secret: guard with `ns.IsSecretValue` /
  `ns.CanAccessValue` / `ns.CanAccessTable` / `ns.CanAccessAllValues`,
  or pass them straight to taint-allowed sinks. Never do Lua arithmetic
  or comparisons on a raw secret.
- SoD is not a separate client. Its rune IDs are additive entries in the
  same Era tables.
- The single TOC line `## Interface: 11509, 20506, 38002, 16001` is the
  INTENDED multi-client mechanism (operator-confirmed). Never split it
  into per-flavor TOC files and never report the comma list as a defect.

**How the hunter path actually works (line refs rechecked 2026-11-16)**

- Auto Shot start: CLEU `SPELL_CAST_SUCCESS` → `StartRangedSwing`
  (`SuperSwingTimer_State.lua:1591`), `SPELL_UPDATE_COOLDOWN` →
  `StartRangedSwing` when auto-repeat is active and the timer is idle
  (`SuperSwingTimer.lua:1846-1873`), and `START_AUTOREPEAT_SPELL`
  (`SuperSwingTimer.lua:1935-1948`).
- `StartRangedSwing` dedupes at 0.25 s or latency + 0.05, then calls
  `StartSwing("ranged")` (`State.lua:955-975`).
- `StartSwing("ranged")` takes `duration` and `lastSwing` from
  `GetAutoShotCooldown()` when a cooldown is returned; otherwise it uses
  the cached `t.speed`, then `UnitRangedDamage`, then 2.0
  (`State.lua:863` onward).
- The red-zone hold is `ShouldKeepHunterRangedTimerActive`
  (`UI.lua:60-121`): red-zone flag within 1.0 s, then cycle-end +
  latency + `STEADY_SHOT_GRACE`, then auto-repeat, then cooldown, then
  the cast-bar predicate.
- The hidden Auto Shot cast window is `GetHunterHiddenCastWindowFromRangedTimer`
  (`UI.lua:456-497`); its end is extended by latency + grace when the
  Steady flag is recent. It depends on the ranged timer only — melee and
  ranged swings can coexist for a hunter.
- The display decision is `ShouldShowHunterCastBar` (`UI.lua:531-564`):
  stored cast state → live cast → hidden window. `UpdateHunterCastBar`
  (`UI.lua:1016`) prefers live cast over stored state, then the hidden
  window.
- Operator-confirmed model: the red zone is the window immediately
  BEFORE Auto Shot's cast begins. Steady/Arcane/Multi-Shot may end
  anywhere before that end and Auto Shot still fires when not moving.
  Current behavior works — do not "fix" it from code reading; any change
  needs an in-game capture first.

**Release state (current) and history quirk**

- **v0.3.7 is committed** at HEAD `8cf295341327bcfa967c569eefade76490893d78`
  (2026-11-14, "add class cooldowns HUD, obsidian settings dashboard, and
  diagnostics console"). DB schema `70`; version surfaces aligned across
  TOC, Constants fallback, harness mock, and test assertion.
- Commit subjects are **not** a version source of truth: `c67d074` says
  "release v0.3.5" while the same tree moved through v0.3.6 to v0.3.7.
  Always read TOC / Constants / test surfaces.
- Older quirk retained: the v0.2.7 commit (`448fc9b`) carried v0.2.6 code
  changes too; the v0.2.8 bump was v0.2.7 → v0.2.8 with no skip.

**Verification path**

- In-game verification is `/sst diag` (plus `/sst diag cooldownHud`,
  `/sst diag auraGroup`); the operator no longer uses WoWUnit in-game.
  `SuperSwingTimer_Tests.lua` is not in the production TOC and is only
  the input to the headless suite (`lua5.1 run_tests.lua`, 229 tests).
- No CI. The operator zips and uploads manually.
- The operator verifies in-game before releasing; code reading alone
  never establishes runtime/API behavior.

**Operator rules for this repo**

- Trace the code; do not guess or assume anything.
- Do not edit files without explicit approval. Audit work is audit-only:
  findings need file:line evidence.
- No subagent fan-out for repo audits; never run destructive git
  (`git checkout --`, `git reset --hard`).
- Comments must state purpose; no unused code.
- Keep this map, `hands-up.md`, repository `MEMORY.md`, and Mnemon in sync.

## 2026-11-16 deep audit sync

- Current code + recent changes audited at HEAD `8cf2953`; gates green
  (229/229 tests, luacheck 0/0 in 16 files, syntax clean).
- New surface: `SuperSwingTimer_CooldownHUD.lua` (1546 lines), 800×1100
  nine-tab dashboard, diagnostics console with error-handler re-chaining,
  gated CLEU scrubbing, wider `CanAccess*` guards, DB migrations v68–v70.
- No new shipped-code defect. Latent vendored `offset` defect
  (`Lib/LibClassicSwingTimerAPI/...:635-648`) is unreachable and already
  in Mnemon; repository `MEMORY.md` is stale (v0.2.8/DB66/12 files/166
  tests). Open item needing in-game proof: CooldownHUD `:1163` treats an
  unknown `knownRealCd` as on-cooldown — see the bench report.
- Full report: `bench/findings-sst-v0.3.7-2026-11-16.md`. Mnemon anchor:
  Document `816ea2d2-a881-4074-8303-3ac8b947070a`; 5 new atomic facts.
