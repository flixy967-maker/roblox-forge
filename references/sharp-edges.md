# Sharp edges: things that bite every Roblox dev

## Lifecycle and replication
- `PlayerAdded` fires before your script connects for players already in game (Studio solo especially). Loop `GetPlayers()` too.
- `CharacterAdded` fires on **every** respawn. Per-character connections must clean up on `Humanoid.Died` / `CharacterRemoving`.
- Client `WaitForChild` without a timeout can hang forever (StreamingEnabled!). Use a timeout, or tag-based signals.
- `Instance.new(..., parent)` then setting properties = many replication events. Set `Parent` **last**.
- With `SignalBehavior = Deferred`, handlers run later in the frame. Code that fires an event and then immediately reads a value the handler sets will break.
- Attributes can't hold tables or Instances. Use a folder of ValueObjects, a ModuleScript snapshot, or a remote.
- ServerStorage and ServerScriptService contents **don't exist** on the client. A client `require` of a module there errors.
- `LocalScript`s don't run in Workspace (except inside the player's character) or in ServerScriptService. Use `Script` with `RunContext = Client` if you must.

## Physics and characters
- Unanchored parts near a player get network-owned by that client: exploitable, and they jitter. `SetNetworkOwner(nil)` for server-controlled physics.
- Welds: use `WeldConstraint` or `Weld`. Moving an anchored part's CFrame drags welded unanchored parts. Moving a part in a welded model: use `Model:PivotTo`.
- `Humanoid:MoveTo` times out after 8 s. Re-issue it for long paths.
- `Touched` fires many times per contact and for every limb. Debounce per player, and check `hit.Parent:FindFirstChildOfClass("Humanoid")`.
- Teleporting a character: `character:PivotTo(cf)` (not setting `HumanoidRootPart.Position`, which breaks joints).

## Data and money
- `ProcessReceipt` can be called again for the same purchase (crash, rejoin). It must be idempotent.
- Only **one** `ProcessReceipt` assignment per game. A second one silently replaces the first.
- Studio DataStores hit the real store when API access is on. Use `ProfileStore.Mock` or a separate test universe.
- Changing a DataStore name = everyone's data "disappears".
- `UserOwnsGamePassAsync` is cached per server. After an in-game purchase, trust `PromptGamePassPurchaseFinished`.

## Luau
- `#t` on a dictionary is 0 and on arrays with holes it's undefined. Track counts yourself.
- `table.remove` in a forward loop skips elements. Iterate backwards, or rebuild.
- Integer overflow doesn't exist (doubles), but precision dies above 2^53. Abbreviate big simulator numbers, or use log-based storage for leaderboards.
- `tostring(0.1 + 0.2)` shows the float error. Round for display.
- String patterns aren't regex: `%` is the escape, and `-` is a lazy quantifier.
- `pcall` returns `ok, resultOrErr`. Never ignore `ok`.

## UI
- `ResetOnSpawn = true` (the default!) rebuilds the GUI on death and loses state. Set it to false.
- `TextScaled` without `UITextSizeConstraint` gives giant or tiny text across devices.
- `ZIndexBehavior` defaults to Sibling. Layering surprises usually come from parent order.
- `GuiButton.Activated` works for mouse, touch and gamepad. `MouseButton1Click` is mouse-centric.

## Studio MCP specifics
- Several Studio windows may have places with the same name. Always confirm `studio_id` and the place before writing.
- `execute_luau` in **Edit** changes the saved place. In **Server/Client** (during play) changes vanish when play stops.
- Scripts edited while a playtest runs don't hot-reload. Stop, edit, play again.
- Generation tools are async. Always `wait_job_finished` before using the result.
- `close_place` can change the `studio_id`. Call `list_roblox_studios` again.
