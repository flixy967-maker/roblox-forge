# Genre blueprints

Each one gives the core loop, the systems to build (in order) and the key numbers. These are genres and
mechanics. Never copy a specific game's name, characters, art or levels.

## Simulator (click / collect / pets / rebirth)
**Loop:** collect currency → buy upgrades or pets → collect faster → unlock zone → rebirth for a multiplier.
**Build order:** PlayerData → Currency + leaderstats → collect action (tool or tap, server-validated cooldown) →
upgrade shop → zones (gates with costs) → pets/eggs → rebirth → boosts → daily rewards → leaderboards.
**Numbers:** each zone costs ~3–5x the previous. Rebirth multiplier +50–100% per rebirth. Target ~2–5 minutes to the
first upgrade, ~10 minutes to zone 2, ~45–60 minutes to the first rebirth. Abbreviate numbers. Use `Shared/Util/Format.luau`.

## Pets and eggs (sub-system, usually inside a simulator)
- `Config/Eggs.luau`: `{ id, price, currency, pets = { {id, weight} } }`. Show the odds in the UI (required for paid eggs).
- Hatch: the server rolls with `Random.new()` (server-only seed), deducts, adds the pet with a UUID (`HttpService:GenerateGUID(false)`),
  saves, and replies with the result. The client plays the hatch animation **after** the server answers.
- Rarities: Common, Uncommon, Rare, Epic, Legendary, Mythic (+ Shiny or Golden variants). Pity counter optional (stored in the profile).
- Equip: max equipped count (raise it via a pass). Pets follow with client-side `AlignPosition` or CFrame lerp. The server stores only the equipped IDs.
- Merge or craft: 5 of a kind → golden. Server-validated ownership of all inputs.
- Policy: `ArePaidRandomItemsRestricted` → hide Robux eggs or offer a direct buy.

## Tycoon
**Loop:** claim plot → droppers make cash → buy buttons unlock more droppers and walls → rebirth.
**Build order:** plot claim and assignment (one per player, released on leave) → cash collector → button purchase chain
(each button depends on the previous one, data-driven from `Config/Buttons.luau`) → save purchased buttons → rebuild the plot on join → rebirth.
**Gotchas:** spawn dropper parts from a pool, not infinitely. Despawn them on collect or after a timeout. Anchor the plot geometry.

## Obby
**Loop:** run stages → checkpoint → reach the end → (stage count leaderboard, skips, cosmetics).
**Build order:** stage folders numbered 1..N with a `Checkpoint` part → server tracks the highest stage (only +1 at a time, distance-checked
touch) → respawn at the checkpoint → kill bricks via tags → stage counter UI → skip-stage product → trails shop.
**Numbers:** difficulty curve with a rest stage every ~5. First stages are trivially easy (FTUE).

## Combat / arena / PvP
**Loop:** spawn → fight → earn XP or currency → unlock weapons or abilities → rank up.
**Build order:** decide on Server Authority (yes for competitive, see `server-authority.md`) → weapon/ability definitions in Config →
input via the Input Action System → server-side hit validation (or simulation) → damage, death, respawn → kill feed → rounds or matchmaking → progression.
**Must have:** server-side cooldowns, raycast hit checks, spawn protection, anti-teleport.

## Tower defense
**Loop:** place towers → waves of enemies walk a path → earn cash per kill → upgrade → survive.
**Build order:** waypoint path → enemy movement (server, CFrame along the path; the client renders smoothly) → wave definitions in Config →
tower placement (server checks the placement grid and cost) → targeting (first, last, strong) on a server tick at 10 Hz → upgrades → lives and game over → lobby and teleports.
**Perf:** many enemies → consider jecs, and send enemy positions as compact snapshots, not per-part replication.

## Horror
**Loop:** explore → find items or clues → avoid the monster → escape.
**Build order:** lighting first (dark, fog via `Atmosphere`, a flashlight on the client) → monster AI (PathfindingService with a patrol/chase/search
state machine, line of sight by raycast) → objectives → jump-scare system (client-side camera and sound, triggered by the server) → co-op revive.
**Juice:** sound design is 50% of horror. Use 3D sounds with `RollOffMaxDistance`, plus heartbeat when the monster is near.

## RPG / adventure
**Loop:** quest → fight or explore → loot → level up → harder area.
**Build order:** stats and XP curve (`xpToLevel(n) = floor(100 * n^1.5)`) → inventory and equipment (server-authoritative, slot-based) → NPC dialogue
(data-driven) → quest system (objectives as data, server-tracked progress) → enemies and loot tables → zones.

## Racing
**Loop:** pick car → race → earn → upgrade or buy cars.
Use Server Authority for vehicles in competitive racing. Checkpoints are validated in order on the server. Lap timing uses server `time()`.
