# Server Authority: competitive games done right

Source: creator-docs `projects/server-authority/index.md` and `techniques.md`. Read `techniques.md`
in full before tuning (simulation radius, instance stitching, smoothing, masking mispredictions).

## When to use it

Use it for FPS, fighting, racing, sports, PvP arenas, anything where speed or fly hacks or "I hit him first"
matters. Skip it for casual simulators, tycoons and obbies (classic model plus validation is simpler).

## Setup checklist

- [ ] `Workspace.AuthorityMode = Server` (auto-sets NextGenerationReplication, PlayerScriptsUseInputActionSystem,
      SignalBehavior Deferred, UseFixedSimulation, StreamingEnabled). Confirm all six in Properties.
- [ ] `ReplicatedStorage/Inputs` folder with `InputContext`s. A server script clones it into every `Player`.
- [ ] `ReplicatedStorage/Simulation` ModuleScript, plus a child `ServerLoader` (Script) and a child `ClientLoader`
      (LocalScript, `RunContext = Client` if needed), both calling `Simulation.Initialize()`.
- [ ] `VRService.AvatarGestures = false`.

## Skeleton

```lua
--!strict
-- ReplicatedStorage/Simulation
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local SPRINT_SPEED, WALK_SPEED = 24, 16
local Simulation = {}

local function getAction(player: Player, ctx: string, name: string): InputAction?
    local inputs = player:FindFirstChild("Inputs")
    local context = inputs and inputs:FindFirstChild(ctx)
    return context and context:FindFirstChild(name) :: InputAction?
end

function Simulation.Initialize()
    RunService:BindToSimulation(function(dt: number)
        for _, player in Players:GetPlayers() do
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not humanoid then continue end
            local sprint = getAction(player, "PlayContext", "Sprint")
            local wantsSprint = sprint ~= nil and sprint:GetState() == true
            -- Sanity: stamina lives in an attribute so it rolls back with everything else
            local stamina = (character:GetAttribute("Stamina") :: number?) or 100
            if wantsSprint and stamina > 0 then
                stamina = math.max(0, stamina - 20 * dt)
                humanoid.WalkSpeed = SPRINT_SPEED
            else
                stamina = math.min(100, stamina + 10 * dt)
                humanoid.WalkSpeed = WALK_SPEED
            end
            character:SetAttribute("Stamina", stamina)
        end
    end)
end

return Simulation
```

## Rules inside `BindToSimulation`

- Only APIs labelled **Simulation Access**. No `Destroy` or reparenting (set a flag attribute and destroy
  in a server `PostSimulation` handler). No `Humanoid:EquipTool`.
- Time comes from `time()` only. Randomness comes from `Random.new(seed)` where the seed derives from synced
  state (frame or time), so client and server agree.
- All game state that must roll back lives in properties with Simulation Access, or in attributes on predicted
  instances (64 attributes max, names and string values of 50 characters or fewer).
- Don't cache `AnimationTrack`s. Use `Animator:GetTrackByAnimationId()` each frame.
- Read inputs from `InputAction`s, never `UserInputService`.

## Outside the simulation

- RemoteEvents carry discrete messages (kill feed, score, purchase). They're **not ordered** with
  attribute replication, so don't depend on that ordering.
- Cosmetics (muzzle flash, hit sparks, UI) run on the client outside the simulation and react to synced state.
- Hit registration: the server decides inside the simulation using the authoritative positions. The client
  shows predicted hits instantly, and corrections are rare and small when tuned.

## Debugging

- Studio → Network Simulator (`studio/network-simulator.md`): add 150–250 ms latency and packet loss, and play.
- Visualize the simulation radius (Studio debug option, see the docs image `Server-Authority-Simulation-Radius`).
- Big snaps or teleports usually mean server-only logic is changing predicted state outside the simulation, or
  the code is using `tick()` or `os.clock()` in it.
