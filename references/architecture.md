# Architecture

## Layout (Studio tree; the Rojo mapping is in `templates/project/default.project.json`)

```
ReplicatedStorage/
  Shared/            -- ModuleScripts used by both sides: Config, Types, Util, item definitions
    Config/          -- static data tables (Items, Eggs, Zones, Prices). No logic.
  Packages/          -- Wally packages (Trove, Signal, t, ...)
  Net/               -- created at runtime by Net.luau (RemoteEvents/Functions)
  Inputs/            -- InputContexts (cloned into each Player)
ServerScriptService/
  Main.server.luau   -- the ONLY server Script: requires Services in order
  Services/          -- one ModuleScript per system: PlayerData, Economy, Pets, Combat ...
ServerStorage/
  Assets/            -- server-only models (enemies, loot) cloned on demand
StarterPlayer/StarterPlayerScripts/
  Main.client.luau   -- the ONLY client LocalScript: requires Controllers in order
  Controllers/       -- one ModuleScript per client system: UI, Camera, Effects, Input
StarterGui/          -- ScreenGuis (or build UI from code with Vide/React)
Workspace/           -- map only. No scripts inside parts. Tag interactables with CollectionService.
```

## Service and controller contract (no framework needed)

Every service or controller is a ModuleScript that returns a table with optional `Init`
and `Start` functions:

- `Init()`: set up state and remotes. Runs for **all** modules before any `Start`. No yielding on other modules.
- `Start()`: connect events, start loops. May use other services (all are initialized by now).

`templates/bootstrap/Loader.luau` does this: it requires every module in a folder, calls
every `Init` (in protected calls, timing each), then spawns every `Start`. A module that fails
logs loudly but doesn't take the whole game down.

Why not Knit: Knit is archived. This 40-line loader gives the same Init/Start lifecycle
with zero magic, full types and nothing to update.

## Dependency rules

1. Services may require other services (via `require(script.Parent.Other)`) but only **call**
   them in `Start` or later.
2. `Shared/` never requires server or client code.
3. Config tables are data only, so designers can edit them and ConfigService can override them.
4. Cross-system notifications use Signals (sleitnick/signal) owned by the emitting service:
   `PetService.PetHatched:Connect(...)`. No global event bus soup.
5. Client→server traffic goes only through `Net` (one remote per intent, validated).

## Per-player lifecycle

```lua
local function onPlayerAdded(player: Player)
    local trove = Trove.new()          -- everything for this player is owned here
    playerTroves[player] = trove
    -- load data, create leaderstats, give starter items ...
end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do task.spawn(onPlayerAdded, p) end   -- catch early joiners
Players.PlayerRemoving:Connect(function(p)
    local trove = playerTroves[p]; playerTroves[p] = nil
    if trove then trove:Destroy() end
end)
```

Always handle players who joined before your `PlayerAdded` connection (the loop above).

## Tag-driven world objects

Don't put scripts in parts. Tag them (`CollectionService:AddTag(part, "Coin")`) and let one
service handle every tagged instance, including streamed-in ones:

```lua
for _, inst in CollectionService:GetTagged("Coin") do setup(inst) end
CollectionService:GetInstanceAddedSignal("Coin"):Connect(setup)
CollectionService:GetInstanceRemovedSignal("Coin"):Connect(cleanup)
```

## State that the client displays

The server writes player state to **attributes** on the Player (or a folder under it), for
example `player:SetAttribute("Coins", 120)`. The client reads them with
`GetAttributeChangedSignal`. That's free replication with no remotes for display data. For big
or nested state (inventories), send a snapshot once and then deltas through a remote, or use a
replication library (see `libraries.md`).

## Scaling up: ECS

For hundreds of similar entities (enemies, projectiles, crops), consider **jecs**
(Ukendio/jecs, active, v1.x). Keep normal services for players, data and UI. Don't ECS everything.
