# Pipeline: idea → live game

Each phase lists **produces** and **gate** (how you know it's done). Update `GAME.md` at every gate.
Gates marked 🔒 need the user's OK before you move on.

| # | Phase | Produces | Gate | Load |
|---|---|---|---|---|
| 1 | **Concept** | Pitch (1 sentence), target player, genre, 3 pillars, session length, art style | 🔒 User approves the pitch | `game-design.md`, `genres.md` |
| 2 | **Design** | Core loop diagram, progression (zones/rebirths/levels), economy table (sources, sinks, prices, rates), FTUE script (first 5 minutes beat by beat), monetization plan | 🔒 User approves; economy sanity-simulated (time to each milestone) | `game-design.md`, `monetization.md`, companion `roblox-game-design` |
| 3 | **Foundation** | Project layout, bootstrap, Net, PlayerData, Receipts, Config tables, leaderstats | Playtest: join → data loads → leave → rejoin → data persists (Mock or a test universe) | `architecture.md`, `data.md`, templates |
| 4 | **Graybox world** | Blocked-out map (spawn, zones, shop, paths), correct scale | Walkable start to end, `screen_capture` from spawn | `roblox-building` |
| 5 | **Core systems** | The loop working end to end on the server with validation | Scripted playtest: a new player completes the loop once, with no console errors | genre blueprint |
| 6 | **UI** | HUD, shop, inventory, settings, mobile-ready | Device Simulator phone and tablet screenshots, and a gamepad-navigable pass | `ui.md`, `roblox-gui` |
| 7 | **Art pass** | Final models, materials, lighting, skybox | Screenshots match the art direction in `GAME.md` | `roblox-building`, `roblox-lighting`, references folder |
| 8 | **Juice** | VFX, SFX, music, camera shake, tweens, number pops | Every player action has feedback (sight + sound) | `roblox-vfx`, `roblox-audio` |
| 9 | **Monetization** | Passes, products, starter pack, shop placement, policy checks | Test purchases in Studio grant exactly once, and survive a rejoin | `monetization.md` |
| 10 | **Analytics** | Onboarding funnel, economy events, custom events | Events show in Studio output and Creator Hub | `roblox-analytics` |
| 11 | **QA + perf** | Security audit, perf pass, bug list cleared | `ship-checklist.md` all green | `networking-security.md`, `performance.md` |
| 12 | **Ship** | Icon, thumbnails, description, age questionnaire, publish | 🔒 User publishes, or approves publishing | `ship-checklist.md`, `roblox-trailer` |
| 13 | **Live ops** | Update cadence, events via ConfigService, experiments | Weekly metrics review: D1, D7, session length, conversion | `roblox-growth-design` |

## Rules of the road

- Build **vertical slices**: one zone fully working beats five half-built zones.
- The first playable (phases 3–5) should exist within the first session of work. Don't polish a loop that isn't fun yet.
- Keep a `Log` in `GAME.md`: date, what changed, what was verified.
- New session on an existing game: read `GAME.md`, survey the place, continue from the first phase that isn't marked done.
