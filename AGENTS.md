# MEMORY.md — file map, key decisions, version/schema
- `WIRING.md` — init order, event flow, `OnUpdate` pipeline, `ns.*` surface
- `.commandcode/taste/taste/taste.md` — learned preferences; they override defaults
- `docs/QA.md` — manual QA checklist before a release
- `README.md` — user-facing features & slash commands

## Clients

One codebase, four clients, detected at runtime: Era/SoD `11509`,
TBC Anniversary `20506`, Titanforge `38002`, WoW Forever `16001`.
Verify APIs per-client (`wow-ui-source`: `classic_era`,
`classic_anniversary`, `classic_titan`, `origin/forever`) — don't conflate.

## Commands

```bash
lua5.1 run_tests.lua      # headless suite (~341 tests); system lua is 5.5 — use lua5.1
```

- Analyzer: `wowlua_ls` only (`luacheck` is retired). Use the LSP tool
  `lsp_diagnostics <file>` after each edit; save one `wowlua_ls check .`
  for the final gate before a release.
- After every edit: diagnostics on the touched file, run the suite, compare to
  baseline. Never claim a check passed that you didn't run.
- Files: 17 first-party files listed in `MEMORY.md`; `run_tests.lua` holds
  the mocked WoW harness. `Lib/` is vendored — don't edit.
- Load order (`SuperSwingTimer.toc`): Diag → LibStub/LibCustomGlow →
  Constants → Glow → State → Weaving → Hooks → UI → ClassMods →
  CooldownHUD → Config → Migrations → main → SoD → Forever. Diag is first on purpose.

## Rules that bite

- Lua 5.1 only (`unpack`, no `goto`/integer division). One shared `ns`
  table (`local _, ns = ...`); no new globals.
- Forever can return **secret** values: never arithmetic/compare/format
  a raw API return. Nil-check first, `ns.SafeNumber(x) or 0`, and
  `ns.IsSecretValue` / `ns.CanAccessValue` before branching.
- `OnUpdate` runs every frame: reuse `ns.IteratePlayerAuras` (shared
  snapshot), no per-frame allocations, throwing hooks are quarantined.
- Migrations are seed-if-unset only — never rewrite a player's values.
- DB schema `v76`; version bumps move: `.toc`, README, `DB_CURRENT_VERSION`,
  test counts. Behaviour change → update README/MEMORY/CHANGELOG/TOC help.
- No destructive git ops without permission. Commit only when asked.
