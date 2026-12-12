# Tooling (Rojo workflow)

Versions as seen on GitHub on 2026-12-12. Run `rokit` installs to get the current ones, and don't
pin numbers from this file blindly.

| Tool | Repo | Latest seen | Role |
|---|---|---|---|
| Rokit | rojo-rbx/rokit | v1.2.0 | Toolchain manager (`rokit.toml`), replaces Aftman and Foreman |
| Rojo | rojo-rbx/rojo | v7.7.1 | Sync files ↔ Studio, build `.rbxl` |
| Wally | UpliftGames/wally | v0.3.2 | Package manager (most Roblox packages) |
| pesde | pesde-pkg/pesde | v0.7.x | Newer package manager (Roblox + Lune + Luau) |
| Selene | Kampfkarren/selene | 0.33.0 | Linter (`std = "roblox"`) |
| StyLua | JohnnyMorganz/StyLua | v2.6.0 | Formatter |
| luau-lsp | JohnnyMorganz/luau-lsp | 1.70.x | Type checking and autocomplete (VS Code ext.) with Rojo sourcemap |
| Lune | lune-org/lune | v0.11.x | Standalone Luau runtime for scripts, CI and build steps |
| Jest-Lua | jsdotlua/jest-lua | v3.10.0 | Unit tests (run in Studio or via `run-in-roblox` / Open Cloud Luau execution) |

## New project in 5 commands

The scaffold script in `SK/scripts/new-project.ps1` does all of this.

```powershell
rokit init; rokit add rojo-rbx/rojo; rokit add UpliftGames/wally; rokit add Kampfkarren/selene; rokit add JohnnyMorganz/StyLua; rokit add JohnnyMorganz/luau-lsp
```
```powershell
wally install
```
```powershell
rojo sourcemap default.project.json -o sourcemap.json
```
```powershell
rojo serve
```
Then, in Studio: Rojo plugin → Connect.

## Files (templates in `SK/templates/project/`)

- `default.project.json`: maps `src/server` → ServerScriptService, `src/client` → StarterPlayerScripts,
  `src/shared` → ReplicatedStorage.Shared, `Packages` → ReplicatedStorage.Packages.
- File naming: `X.server.luau` = Script, `X.client.luau` = LocalScript, `X.luau` = ModuleScript,
  `init.luau` makes the folder itself the module.
- `wally.toml`: dependencies. `selene.toml`: `std = "roblox"`. `stylua.toml`: tabs, 120 columns.
- Commit `rokit.toml`, `wally.toml`, `wally.lock`. Ignore `Packages/`, `sourcemap.json`, `*.rbxl*` builds.

## CI (GitHub Actions)

```yaml
name: CI
on: [push, pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: CompeyDev/setup-rokit@v0.2.1   # installs tools from rokit.toml (latest tag on 2026-12-12)
      - run: wally install
      - run: stylua --check src
      - run: selene src
      - run: rojo build -o build.rbxl
```

Add Open Cloud place publishing (`roblox-cloud` skill) only with an API key stored as a repository secret.

## Map and assets stay in Studio

Rojo syncs code best. Keep the map in the place file (or a `.rbxm` model synced read-only). Edit geometry
in Studio, and code on disk.
