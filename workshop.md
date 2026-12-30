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

- Never reference `desks/`, `bench/`, `types/`, `workshop.md`, `CAIRN.md`, or
  `hands-up.md` from any `.toc` load list.
- Exclude all of them from release zips.
- Gates (verified 2026-12-30, v0.4.9): `lua5.1 run_tests.lua` →
  **357/357**; in-place `wowlua_ls check .` → **0 errors**, 8 baseline
  `unused-function` warnings (non-signals, see below), type coverage
  **99.7%** (hints 778 hidden; `missing-*-annotation` at 0); in-place
  `lua-language-server --check . --checklevel=Warning` → **0 errors, 0
  warnings** (with `"diagnostics": { "disable": [] }` empty and
  `types/wow_luals_meta.lua` in `workspace.library`); `git diff --check` →
  clean. Never copy files outside the repo to lint and never disable
  diagnostics in `.luarc.json` or `.wowluarc.json`. Use `wowlua_ls` and
  `lua-language-server` for Lua syntax/lint checks, never `luac` or
  `luajit`. The system `lua` on this machine is 5.5, which lacks the
  global `unpack` and fails 12 config tests: always run the suite with
  `lua5.1`.
- **Analyzer workflow (2026-11-27): use the LSP tools, not the batch CLI.**
  `wowlua_ls check .` re-analyzes the whole workspace on every call — one
  to two seconds per run plus a full cross-file harvest, and it is the
  slowest thing in the loop. The editor tools answer from the running
  server in milliseconds and scope the result to what you touched:
  - `lsp_diagnostics(file)` — every error/warning/hint for one file. Use
    it after each edit, and read the file's report before moving on.
  - `lsp_symbols(file)` — the file's outline, or a workspace-wide symbol
    lookup when `query` is set. Use it to find a function or case instead
    of grepping through 5000-line files.
  - `lsp_code_action` / `lsp_format` / `lsp_rename` — the same server,
    same speed.
  Reserve `wowlua_ls check .` for one final confirmation before a release
  commit, never as the inner loop.
- **Analyzer policy:** `wowlua_ls` (server or CLI) and
  `lua-language-server` (`luals`) are the analyzers for this repo (run
  in-place, with `"diagnostics": { "disable": [] }` empty). `luacheck` is
  retired — it does not model the WoW API, secrets, or flavors, and its
  output was pure churn. Never add it back to a gate, a doc, or a report.
- **A whole-file pass is the unit of work, not a whole-tree pass.** Fix a
  file, read its diagnostics, move on; a repo-wide run only re-reports
  noise you already triaged and hides which case actually regressed.
- **`unused-function` is not a defect signal in this tree.** The rule
  misreports symbols that are really referenced — `GetAlignedTime` (77
  references), the global time/GUID mocks (`SetMockTime`, `GetMockTime`,
  `AdvanceMockTime`, `GetPlayerGUID`), `TriggerSwingLandingFlash`,
  `IsHunterAutoRepeatActive`, `_Test.SetupHunter` and
  `SetWeaveFamilyEnabled` — and the rest it lists (`GetBarWidth`,
  `GetBarHeight`, `GetTextureSummaryText`, `GetRogueComboPointBarHeight`,
  `GetTextureBrowserDisplayCategory`, `RefreshTextureRows`,
  `ApplyHunterRangedBarLabel`, `GetWeaveFamilyColor`, `UnitDebuff`) are
  public `ns.*` helpers documented in `WIRING.md`. Grep for the name
  before believing it; never delete code to make the count reach zero.
- **Never make a shared SavedVariables accessor.** These tables are not
  interchangeable, and one catch-all writer (or a helper that creates
  `{}` on demand) can hand a subsystem a table it does not own — which is
  exactly how a data structure gets clobbered. Fix each site against the
  specific table it reads or writes, in the style already in the file
  (`if SuperSwingTimerDB then … end`, `local db = SuperSwingTimerDB or {}`,
  or a `local positions = SuperSwingTimerDB.positions` sub-table guard).
- **`.wowluarc.json` must keep its `library` roots on this tree's real
  paths.** They were all `Libs/…` (no such directory) plus a missing
  `Lib/LibClassicSwingTimerAPI/` and `Lib/LibDetours-1.0/`, so vendored
  code was analyzed as ours and added ~27 warnings of noise. Flavor
  coverage is `retail`, `classic`, `classic_era`, `mainline` (alias of
  `retail`) and `forever`; the `secret-*` diagnostics are errors and must
  stay errors.
- `run_tests.lua` disables exactly one rule for itself
  (`---@diagnostic disable: unused-vararg`) because its WoW stubs
  deliberately ignore varargs. It is a headless mock, never shipped.
- Durable project knowledge lives in Mnemon Memory Space
  `SuperSwingTimer-WoW` (id `default`) and version-synced Documents.
  Analyzer workflow + v0.3.8 record: `5a69eb81-a159-4f8e-ad3d-75a5be3afc8f`
  (2026-11-27). Current audit Document: `816ea2d2-a881-4074-8303-3ac8b947070a`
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

- **v0.4.4 is the last committed release** at HEAD `e670ce4` (2026-12-21,
  "feat: v0.4.4 class/hud fixes"). DB schema `75`; version surfaces
  aligned across TOC, Constants fallback, harness mock, and test assertion.
- **v0.4.9** (2026-12-30, `feat-v0-4-4-class-hud-fixes`): synchronized
  `foreverGlowHost` shared `AnimationGroup` (20 Hz + `SetAllPoints` +
  `UNIT_AURA`/`PLAYER_TARGET_CHANGED` instant/next-frame sync + hidden-button
  cleanup), native `AddPandemicRegion` cyan refresh highlight on Forever
  debuffs, `UIParent`-parented Cheetah/Pack glow fix, `DIALOG`-strata
  reactive proc row with Warrior **Execute** (`5308` + ranks), removed
  `maxDuration` on `forever_utility` so permanent **Aspect of the Beast**
  (`13161`, `1299445–1299447`) & Aspects render, Hunter **Sniper Shot**
  (`1310687`, `1310785–1310786`), **Skyborne** & all-race Forever racials,
  all remaining `wowlua_ls` type warnings cleared (0 errors, 8 baseline
  `unused-function` warnings, `luals` 0 problems), and **357/357** tests
  (`SST-V049`). DB schema remains `v77`.
- **v0.4.8** (2026-12-30, `feat-v0-4-4-class-hud-fixes`): secret-safe
  Reactive Proc Engine (inline on Forever Buffs/Procs row for Hunter
  Counterattack/Mongoose Bite, Warrior Overpower/Revenge/Victory Rush, Rogue
  Riposte), Forever Orc racial Shatter Curse (`1299026`, icon `136082`),
  Dashboard HUD race/flavor filtering & icon/refresh fixes, Cooldown HUD
  mana/range tinting fix, `SafeNumber` / `ShallowTablesEqual` hot-path
  optimizations, **350/350** tests (`SST-V048`), and dual-linter clean
  (`wowlua_ls` 0 errors / 8 baseline `unused-function` / 99.7% coverage;
  `lua-language-server` 0 problems). DB schema remains `v77`.
- **v0.4.7** (2026-12-27; committed on `feat-v0-4-4-class-hud-fixes`): spark sync & combat-end hide, Hunter
  cast bar independent color, `0.85` darker bar background alpha, hit-only
  swing landing flash, 3-HUD organization (**Main HUD** rotation, 6-icon
  **Cooldown HUD** with 2–12 slider, movable **Class Utility HUD** on WoW
  Forever via `ns.RefreshForeverUtilityAnchor()`), all 4 Hunter traps
  (`immolation`/`explosive`/`freezing`/`frost`) with Forever shared-cooldown
  support, `860×1080` 2-column class-filtered dashboard, DB schema `v77`,
  **347/347** headless tests, and dual-linter clean (`wowlua_ls` 0 errors /
  8 baseline `unused-function` / 99.7% coverage; `lua-language-server` 0
  errors / 0 warnings with `"diagnostics.disable": []` and
  `types/wow_luals_meta.lua`). Earlier v0.4.5/v0.4.6 work included the
  shared player-aura snapshot, 1s trap spellbook cache, diagnostics rebuild,
  and `SuperSwingTimer_Migrations.lua` split. The in-game CPU drop on
  Forever and v0.4.7 visual/Forever checks still need operator in-game
  verification.
- **History, before v0.4.4 was committed:** v0.4.2 was the last committed
  release at `5216303`, and v0.4.3 and v0.4.4 were uncommitted on top of it.
  v0.4.3 (2026-12-20)
  unified move mode (one unlock frees the swing bars and all three cooldown
  groups, with `MoveMode_UnlocksAllHudGroups`). v0.4.4 (2026-12-21) is the
  deep-audit fix set: proc abilities (Counterattack, Mongoose Bite,
  Overpower, Riposte) moved from the Cooldowns HUD to the Buff/Proc rows,
  the Hunter cast-bar clip tint actually paints, the stop path settles the
  swing pause, Cooldown HUD secret reads are gated, Forever glow entries are
  keyed per frame, ability candidates merge into the buff container only,
  the plain-unlock cooldown handle and combat-lockdown frame creation are
  fixed, and the diagnostics `events` check and orphan rogue colour swatch
  are corrected. Suite 312 → 321; version bumped in TOC, Constants
  fallback, harness mock and test assertion. No DB change (stays `v75`).
- Commit subjects are **not** a version source of truth: `c67d074` says
  "release v0.3.5" while the same tree moved through v0.3.6 to v0.3.7.
  Always read TOC / Constants / test surfaces.
- Older quirk retained: the v0.2.7 commit (`448fc9b`) carried v0.2.6 code
  changes too; the v0.2.8 bump was v0.2.7 → v0.2.8 with no skip.

**Verification path**

- In-game verification is `/sst diag` (plus `/sst diag cooldownHud`,
  `/sst diag auraGroup`); the operator no longer uses WoWUnit in-game.
  `SuperSwingTimer_Tests.lua` is not in the production TOC and is only
  the input to the headless suite (`lua5.1 run_tests.lua`, 357 tests).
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
  (229/229 tests, analyzer 0/0 in 16 files, syntax clean; the analyzer
  was `luacheck` then, since retired in favour of `wowlua_ls`).
- New surface: `SuperSwingTimer_CooldownHUD.lua` (1546 lines), 800×1100
  nine-tab dashboard (since resized to 1080×760 with a 216px sidebar and
  64px header in v0.4.5), diagnostics console with error-handler re-chaining,
  gated CLEU scrubbing, wider `CanAccess*` guards, DB migrations v68–v70.
- No new shipped-code defect. Latent vendored `offset` defect
  (`Lib/LibClassicSwingTimerAPI/...:638` and `:647`) is unreachable and already
  in Mnemon; repository `MEMORY.md` was stale in that audit (it now reads
  v0.4.5/DB76/16 files/341 tests, kept in sync with this map). Open item
  needing in-game proof: CooldownHUD `:2091` treats an unknown
  `knownRealCd` as on-cooldown — see the bench report.
- Full report: `bench/findings-sst-v0.3.7-2026-11-16.md`. Mnemon anchor:
  Document `816ea2d2-a881-4074-8303-3ac8b947070a`; 5 new atomic facts.
