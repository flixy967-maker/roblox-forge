# The 2026 engine: what's new and what it replaces

Checked against `Roblox/creator-docs` on 2026-12-12. When in doubt, re-read the
source page (paths below are relative to `content/en-us/`).

## Quick replace table

| Old habit | Use now | Why |
|---|---|---|
| `UserInputService.InputBegan` / `ContextActionService` for gameplay | **Input Action System** (`InputContext` → `InputAction` → `InputBinding`) | One action, every device. Required for Server Authority. |
| Client-owned characters + server sanity checks | **Server Authority** (`Workspace.AuthorityMode = Server`) for competitive games | Prediction and rollback built in. Kills speed and fly hacks by design. |
| `wait()`, `spawn()`, `delay()` | `task.wait`, `task.spawn`, `task.defer`, `task.delay` | Old ones throttle and are deprecated. |
| `Chat` service / legacy chat | `TextChatService` | Legacy chat is retired. |
| Hard-coded tuning numbers, republish to change | **`ConfigService`** (`GetConfigAsync`, `GetConfigForPlayerAsync`) | Live tuning and per-player targeting without a republish. Server only. |
| A/B testing by hand | **Experiments** (`production/experiments.md`) | Built in, with stats. |
| `RemoteEvent` for 30 Hz cosmetic data | `UnreliableRemoteEvent` | No resend and no ordering cost. Fine to drop packets. |
| `Signal` behavior `Immediate` | `Workspace.SignalBehavior = Deferred` | The default going forward, and required for Server Authority. Handlers run later in the frame, so don't assume immediate side effects. |
| Knit framework | Plain ModuleScript services (`architecture.md`) | Knit is **archived** on GitHub (since 2024). |
| `Roblox/studio-rust-mcp-server` | **Built-in Studio MCP server** | The standalone repo is archived. Studio ships its own MCP. |
| ProfileService | **ProfileStore** (same author, MadStudioRoblox) | `StartSessionAsync` API, better session-conflict handling. |
| Roact | React-Lua (`jsdotlua`), Vide, or Fusion | Roact is legacy. See `ui.md`. |
| `Instance.new("Part", parent)` | Create, set properties, then set `.Parent` last | Performance and replication correctness. |

## Server Authority (`projects/server-authority/index.md`, `techniques.md`)

The server is the source of truth. Clients send inputs only. Clients **predict** a few
frames ahead, and on a mismatch they **roll back and resimulate**. Setting
`Workspace.AuthorityMode = Enum.AuthorityMode.Server` auto-enables:
`NextGenerationReplication`, `PlayerScriptsUseInputActionSystem`, `SignalBehavior = Deferred`,
`UseFixedSimulation`, `StreamingEnabled`.

- Core logic goes in functions bound with `RunService:BindToSimulation(fn)`, inside a
  ModuleScript required by **both** a server Script and a client LocalScript.
- Inside the simulation, use only APIs labelled **Simulation Access** (for example `BasePart.CFrame`).
- Use `time()` for time logic. It's synced and rewinds during resimulation. Never use
  `tick()`, `os.time()` or `os.clock()` there.
- Custom synced state goes in **attributes** on predicted instances. Limits: first 64 attributes per
  instance, names of 50 characters or fewer, string values of 50 characters or fewer. Write them only inside bound functions.
- Create instances inside the simulation (they get stitched). You can't destroy or reparent there:
  set a flag attribute and `Destroy()` in a server `RunService.PostSimulation` handler.
- `Tool`s aren't fully supported. Weld a Model to the character and track "equipped" with an attribute.
- Gameplay input goes through **InputActions**, read for every player inside the simulation. `InputContext`s
  must be descendants of the `Player` (clone a folder into each player on `PlayerAdded`).
- Gameplay animations play inside the simulation. Don't cache `AnimationTrack`. Use
  `Animator:GetTrackByAnimationId()` each frame.
- Prediction control: `RunService:SetPredictionMode()`, `RunService:GetPredictionStatus()` (client).
- RemoteEvents still work for discrete events (score, pickup), but they're **not ordered**
  relative to property and attribute replication.
- Set `VRService.AvatarGestures = false`, since gestures aren't supported.

Use it for FPS, fighting, racing, sports and anything competitive. Skip it for casual
simulators and tycoons, where the classic model plus server validation is simpler.

## Input Action System (`input/input-action-system.md`)

```
ReplicatedStorage/Inputs (Folder)
  PlayContext   (InputContext; Priority, Sink, Enabled)
    Sprint      (InputAction; Type = Bool)
      KB        (InputBinding; KeyCode = LeftShift)
      Pad       (InputBinding; KeyCode = ButtonY)
      Touch     (InputBinding; UIButton = <GuiButton>)
    Move        (InputAction; Type = Direction2D; binding with Up/Down/Left/Right keys, or Thumbstick1)
  MenuContext   (InputContext; Enabled = false until a menu opens)
```

- Action types: `Bool`, `Direction1D`, `Direction2D`, `Direction3D`, `ViewportPosition`.
- Events: `Pressed`, `Released` (Bool only), `StateChanged` (all types). Read with `GetState()`.
- `InputAction.PreferredBinding` gives the binding for the player's current device, for showing button hints.
- `MouseDelta` and `TouchDelta` report pixels: set `InputBinding.Scale = 0.01` for camera use.
- Switch contexts (`Enabled`) when menus open or close instead of checking flags in every handler.
- Every action gets keyboard, gamepad **and** touch bindings. No exceptions.

## ConfigService (`production/configs.md`)

```lua
local ConfigService = game:GetService("ConfigService") -- SERVER ONLY
local snap = ConfigService:GetConfigAsync()            -- global values
local value = snap:GetValue("egg_luck_multiplier")
local perPlayer = ConfigService:GetConfigForPlayerAsync(player):GetValue("starter_coins") -- applies targeting
```

Put every tunable number here (prices, drop rates, timers, event toggles). Wrap calls in
`pcall` and keep code defaults for when the service fails.

## Studio MCP server (`studio/mcp.md`)

Built into Studio, with stdio transport. Every call takes a `studio_id` (get it from `list_roblox_studios`,
and look it up again after `close_place`, because the ID can change). Tool groups:

- **Scripts:** `script_read`, `script_search`, `script_grep`, `multi_edit` (creates if missing, `datamodel_type` Edit)
- **Scene:** `search_game_tree`, `inspect_instance`, `execute_luau` (Edit / Client / Server)
- **Generate:** `generate_mesh`, `generate_material`, `generate_texture`, `generate_procedural_model`,
  `generate_animation`, `generate_avatar`, `generate_scene` (async, so follow with `wait_job_finished`)
- **Assets:** `search_asset`, `insert_asset`, `upload_image`, `store_image`
- **Play and verify:** `get_studio_state`, `start_stop_play`, `get_console_output`, `screen_capture`,
  `video_capture`, `character_navigation`, `user_keyboard_input`, `user_mouse_input`
- **Places:** `list_place`, `open_place`, `save_place`, `close_place`
- **Knowledge:** `list_roblox_skills`, `get_roblox_skill`, `get_best_practices`, `http_get`
- **Delegation:** `subagent` (`explore` or `playtest`)

**Ephemeral APIs** (`scripting/ephemeral-apis.md`): temporary engine methods callable only from
plugins, the command bar and MCP or Assistant, never from game scripts. Find them with
`ReflectionService:GetMethodsOfClass()` (`ReleaseState == "Ephemeral"`). Don't build game code on them.

## Other current facts worth knowing

- **StreamingEnabled** is the default for new places. Client code must `WaitForChild` or use
  `CollectionService` instance-added signals, never assume a far part exists. Use
  `Model.ModelStreamingMode = Atomic` or `Persistent` for things the client must have whole.
- **Parallel Luau:** put scripts under an `Actor`, call `task.desynchronize()` for heavy pure math,
  and `task.synchronize()` before touching the DataModel. Use `SharedTable` for cross-actor data.
- **Native code gen:** add `--!native` at the top of hot, math-heavy modules (`luau/native-code-gen.md`).
- **Bans:** `Players:BanAsync` and `UnbanAsync` (`production/bans.md`) include alt-account detection.
- **Text filtering** is mandatory for any player-written text shown to others (`TextService:FilterStringAsync`).
- **PolicyService:GetPolicyInfoForPlayerAsync** gates paid random items, trading and external links by region and age.
