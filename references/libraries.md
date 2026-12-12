# Library index (GitHub, checked 2026-12-12)

Stars and status are from GitHub on that date. **Prefer active projects. Avoid archived ones in new code.**
Before adding a dependency, run `gh repo view <repo> --json isArchived,pushedAt,latestRelease`.

## Use these

| Need | Library | Stars | Status |
|---|---|---|---|
| Player data, session locking | MadStudioRoblox/ProfileStore | 380 | Stable (single file, last push 2025-07) |
| Cleanup (connections, instances) | Sleitnick/RbxUtil → **Trove** | 481 | Active |
| Signals | Sleitnick/RbxUtil → **Signal** | 481 | Active |
| Other utilities (Comm, Timer, TableUtil, Streamable, Input) | Sleitnick/RbxUtil | 481 | Active |
| Cleanup (alternative) | howmanysmall/Janitor | 158 | Active (v1.17) |
| Runtime type checks for remotes | osyrisrblx/t | 337 | Stable |
| Promises | evaera/roblox-lua-promise | 359 | Stable (v4) |
| Admin / debug commands | evaera/Cmdr | 562 | Active (v1.13) |
| ECS | Ukendio/jecs | 490 | Active (v1.0.x) |
| Networking IDL (fast, typed, generated) | 1Axen/blink | 208 | Active (v0.18) |
| Networking IDL (alternative) | red-blox/zap | 193 | Active (v0.6) |
| Reactive UI | centau/vide | 375 | Active |
| Reactive UI | dphfox/Fusion | 836 | v0.3 |
| Reactive state + sync | littensy/charm | 280 | Active (v0.11) |
| Large utility framework | Quenty/NevermoreEngine | 649 | Very active (heavy, all-in) |

## Avoid in new projects

| Library | Why |
|---|---|
| Sleitnick/Knit | **Archived.** Use plain services (`architecture.md`). |
| MadStudioRoblox/ProfileService | Superseded by ProfileStore. |
| Roblox/studio-rust-mcp-server | **Archived.** Studio has a built-in MCP server. |
| boshyxd/robloxstudio-mcp | **Archived.** The active community fork is Chrrxs/robloxstudio-mcp (v3.6). |
| matter-ecs/matter | Mostly dormant since 2024. Prefer jecs. |
| Roact | Legacy. Use React-Lua, Vide or Fusion. |

## Choosing networking

- Start with **`templates/Net.luau`**: plain remotes plus `t` validation plus rate limiting. Enough for most games.
- Move to **Blink** or **Zap** when bandwidth matters (many players, frequent updates). You write an IDL
  file, they generate typed and buffer-packed remotes, and validation is built in.

## Studio MCP servers

- **Official** (built into Studio, tools `mcp__Roblox_Studio__*`): asset generation, playtest input,
  screen capture, place management, Roblox skills. Use it by default.
- **Community** Chrrxs/robloxstudio-mcp: extra runtime debugging and playtest tooling. Fine alongside it,
  but send all writes through one server per session.

## Other AI-skill projects seen (for ideas, not dependencies)

`gogolumo/rbsmithy-roblox-claude-skill`, `mvvthw/roblox-claude-skills`, `Quenty/NevermoreEngine`
(ships a `nevermore-claude` release). Read them for ideas. Don't copy their text.
