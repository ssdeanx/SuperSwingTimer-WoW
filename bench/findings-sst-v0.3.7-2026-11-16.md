# SST deep audit — 2026-11-16 (v0.3.7, current HEAD)

- **Desk:** `sst-forever` (resumed; prior entry 2026-11-14 audited v0.3.7 docs/changelog)
- **Scope:** current code state + recent committed changes; audit only, no addon/test/docs edits
- **Evidence grades:** `VERIFIED` (repo file:line or executed command), `OPEN` (needs in-game capture), `NON-ISSUE`
- **Operator rules honored:** no guessing, no destructive git, no subagent fan-out, no code edits

## 1. Baseline (VERIFIED)

| Item | Value | Source |
| --- | --- | --- |
| HEAD | `8cf295341327bcfa967c569eefade76490893d78` (2026-11-14 16:20:58 -0500) | `git log -1` |
| HEAD subject | `feat: add class cooldowns HUD, obsidian settings dashboard, and diagnostics console` | `git log -1` |
| Version | `v0.3.7` | `SuperSwingTimer.toc:8`, `SuperSwingTimer_Constants.lua:59`, `run_tests.lua:111`, `SuperSwingTimer_Tests.lua:170`, `CHANGELOG.md:7`, `README.md:1` |
| TOC interfaces | `11509, 20506, 38002, 16001` | `SuperSwingTimer.toc:1` |
| DB schema | `ns.DB_CURRENT_VERSION = 70` (migration ladder 60–70) | `SuperSwingTimer.lua:1199-1268` |
| Worktree | clean except `desks/sst-forever/journal.md` (pre-existing desk write) | `git status --short` |

### Gates (executed this session)

| Command | Result |
| --- | --- |
| `luac5.1 -p SuperSwingTimer*.lua run_tests.lua` | `SYNTAX OK` (exit 0) |
| `luacheck .` | `Total: 0 warnings / 0 errors in 16 files` (exit 0) |
| `lua5.1 run_tests.lua` | `RESULTS: 229 Total \| 229 Passed \| 0 Failed (0.244s)` (exit 0) |
| `git diff --check` | clean (exit 0) |

## 2. Recent changes audited

### HEAD `8cf2953` (VERIFIED)
- **New `SuperSwingTimer_CooldownHUD.lua` (1546 lines).** Cross-client catalog (10 class tables + 8 racials), known-only spell discovery with rank/override dedup, inverted dark→light cooldown swipe, 5 s coming-ready glow, anchor below `ns.playerPowerBar` with hunter/power-less fallbacks, detached Move Mode, centering layout, secret-safe DurationObject path.
- **New 800×1100 "Obsidian Studio" dashboard** with 9 sidebar tabs and cross-tab search; responsive scaling 0.50–1.0; `/sst <tab>` navigation.
- **Diagnostics console.** `D.maxErrors` 40→60, per-signature chat alerts capped at 8, `LUA_WARNING` (1- or 2-arg) + taint capture, `D.Install(forceRewrap)` / `D.EnsureInstalled()` handler re-chaining, `cooldownHud` diagnostic check, inline `RunTests()`.
- **CLEU gate change** (`SuperSwingTimer_State.lua:1498-1513`): scrub + access check now apply only on Forever or when a secret predicate global exists; previously ran unconditionally.
- **Wider `CanAccess*` hardening** across `SuperSwingTimer_Forever.lua`, `SuperSwingTimer_UI.lua`, `SuperSwingTimer_ClassMods.lua`, `SuperSwingTimer_State.lua`.
- **DB migrations v68–v70** for HUD defaults, flush 25×25/0 px geometry, and 4 px power-bar gap.

### Prior `c67d074` (VERIFIED, scope check only)
- `feat: release v0.3.5 ...` with nameplate border assets, aura glow, paladin seal-twist, optimizations. Superseded by v0.3.6/v0.3.7 bumps in the same working tree; commit *message* version labels do not track the actual version surfaces — do not infer version from commit subjects.

## 3. Findings

### F1 — Latent undefined-global defect in vendored dead code (VERIFIED, NOT FIXED)
- **Location:** `Lib/LibClassicSwingTimerAPI/LibClassicSwingTimerAPI.lua:635-648` (and sibling branches).
- `unit.mainExpirationTime = unit.mainExpirationTime + offset` / `unit.offExpirationTime = ... + offset` use `offset` with no local declaration in the enclosing scope.
- **Masked** by `.luarc.json:104` listing `offset` as a known global; `.luacheckrc` excludes `Lib/`, so neither gate sees it.
- **Impact today: none.** `SuperSwingTimer.toc:17-32` loads only `LibStub` and `LibCustomGlow-1.0`; vendored `LibClassicSwingTimerAPI` and `LibRangeCheck-2.0` are never loaded and are unreferenced outside `Lib/`.
- **Action:** document only. Restore `local offset = now - unit.pauseSwingTime` if the vendored lib is ever wired into the TOC, and drop the `.luarc` global.

### F2 — Repository `MEMORY.md` is stale (VERIFIED, HYGIENE)
- `MEMORY.md:7` says `v0.2.8` / DB `v66`; header says only Classic Era + TBC Anniversary; file index says "12 Files"; `MEMORY.md` runner line says "166 tests".
- Actual: `v0.3.7`, DB `70`, four client families including `16001`, 16 linted files, 229 tests.
- **Impact:** onboarding/agent drift only; no runtime effect.

### F3 — Harness hot-memory pointer is stale (VERIFIED, memory-layer only)
- Runtime `MEMORY.md` entry claims v0.3.6 / 210 tests / "BOTH v0.3.5 and v0.3.6 uncommitted" / "last committed v0.3.4 (7d52a77)".
- Actual: v0.3.7 is committed at HEAD `8cf2953`; 229 tests; 16 files.
- **Action:** replace the pointer with a versioned correction in this session (Mnemon step).

### F4 — README download count is not repository-verifiable (VERIFIED, NON-ISSUE)
- `README.md:11` "16,000+ downloads" is a marketing claim; no repository artifact supports or refutes it. Not a code defect.

### F5 — Secret-mode "unknown cooldown" fallback (OPEN — do NOT call a defect)
- `SuperSwingTimer_CooldownHUD.lua:1163`: `onCd = (knownRealCd == nil) or (knownRealCd == true)`. If cooldown tables are unreadable on Forever and no DurationObject is returned, icons are counted as active while rendering no swipe, which keeps the 20 Hz ticker alive.
- This is a conservative fallback; impact cannot be confirmed from code. **Requires in-game evidence** (`/sst diag cooldownHud`, combat + out-of-combat) before any change. Recorded as an open verification item, not a finding against the code.

## 4. Non-findings / verified-correct

- **Forever API usage matches client docs** (`/home/sam/wow-ui-source`, branch `forever`): `C_Spell.GetSpellCooldownDuration(spellIdentifier, ignoreGCD=false)`, `Cooldown:SetCooldownFromDurationObject(duration, clearIfZero=true)`, `DurationObject:EvaluateRemainingDuration(curve, modifier)`, `C_Secrets.ShouldCooldownsBeSecret()`, `ShouldSpellCooldownBeSecret(spellIdentifier)`.
- **Secret helpers are defined before use:** `ns.IsForeverClient` `SuperSwingTimer_Constants.lua:143`; `CanAccessValue:210`, `CanAccessTable:234`, `CanAccessAllValues:257`, `IsSecretValue:290`, `Scrub:405`. TOC loads Constants before State/UI/Forever/CooldownHUD.
- **CLEU change is fail-closed:** after scrubbing, any unreadable field returns early (`State.lua:1507-1512`); nil `subEvent` also returns (`1514`). No raw secret value reaches a comparison.
- **Fresh-install defaults match migrations:** `SuperSwingTimer_Constants.lua:1632-1650` has 25 px / 0 px / 4 px, so the v69/v70 migrations do not leave new profiles with obsolete 32/6/10 values.
- **HUD events are actually wired:** `SuperSwingTimer.lua:1624,1847,1874,1921,1932,1985,2003` dispatch to `ns.OnCooldownHUDEvent`; `PLAYER_ENTERING_WORLD` reaches the rebuild branch (`1921`). No duplicate dispatch found.
- **Error-handler re-chaining is sound:** `SuperSwingTimer_Diag.lua:228-272` guards `current == D.wrapper`, chains the previous handler once, and dedupes error recording via `_activeErrorMessage`.
- `LUA_WARNING` parser handling both 1 and 2 args (`Diag.lua:1557-1560`) is defensive; client docs declare one payload field (`ScriptWarningsDocumentation.lua:13-20`).
- No `TODO`/`FIXME`/`XXX` markers in production `SuperSwingTimer*.lua`.

## 5. Next step

No addon code change is authorized or required from this audit. Operator should verify v0.3.7 in-game (Cooldown HUD geometry/secret mode, `/sst diag cooldownHud`, four client families) and decide separately whether to clean up stale repository docs and the vendored `offset` defect.
