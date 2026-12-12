# roblox-forge

A Claude Code skill for building Roblox games end to end: idea → design → systems → UI → juice → monetization → ship → live ops.

Grounded in Roblox's official [creator-docs](https://github.com/Roblox/creator-docs) and the most-used open-source Roblox projects on GitHub (checked 2026-12-12).

## What's inside

| Path | What |
|---|---|
| `SKILL.md` | Router, the 11 Laws, the build-verify loop, and the companion-skill map |
| `references/engine-2026.md` | Server Authority, Input Action System, ConfigService, Studio MCP, plus a table of old habits and what replaces them |
| `references/architecture.md` | Layout, Init/Start services without Knit (archived), tag-driven world |
| `references/networking-security.md` | Threat model, 7-step remote validation, anti-cheat, dupe prevention, audit steps |
| `references/data.md` | ProfileStore, migrations, leaderboards, MemoryStore, MessagingService |
| `references/monetization.md` | Passes, products, policy rules, what sells per genre |
| `references/server-authority.md` | Competitive netcode with prediction and rollback |
| `references/performance.md`, `ui.md`, `tooling.md`, `libraries.md` | Perf targets, UI rules, Rojo toolchain, vetted library index |
| `references/genres.md`, `game-design.md`, `pipeline.md` | Genre blueprints, FTUE and economy, 13-phase pipeline |
| `references/sharp-edges.md`, `studio-mcp-playbook.md`, `ship-checklist.md` | Gotchas, MCP verify and debug loop, release gates |
| `templates/` | Production Luau: Loader bootstrap, Net (validated and rate-limited remotes), RateLimiter, PlayerData (ProfileStore), Receipts (idempotent, save-confirmed), Format, an example shop, GAME.md, Rojo/Rokit/Wally/Selene/StyLua configs |
| `scripts/new-project.ps1` | Scaffolds a full Rojo project from the templates |

## Install

Copy the folder to `~/.claude/skills/roblox-forge/` (Windows: `%USERPROFILE%\.claude\skills\roblox-forge\`).

## New project

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\roblox-forge\scripts\new-project.ps1" -Path "D:\Games\MyGame"
```

Then add `ProfileStore.luau` from [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) to `src/server/Services/Vendor/`, and run `rokit install`, `wally install` and `rojo serve`.

## License

MIT for this skill's own text and code. Third-party libraries keep their own licenses.
