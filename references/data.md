# Data: saves, leaderboards, cross-server

## Pick the right store

| Need | Use |
|---|---|
| Player progress (coins, inventory, stats) | **ProfileStore** (session-locked) via `templates/PlayerData.luau` |
| Global top-100 leaderboard | `OrderedDataStore` (write on save, read every 60 s or more, cache) |
| Live cross-server state (matchmaking queue, server list, live event counters) | `MemoryStoreService` (SortedMap, Queue, HashMap). Expires, so it's not permanent |
| Broadcast to all servers (global announcement, shutdown) | `MessagingService:PublishAsync` / `SubscribeAsync` |
| Gifting or admin grants to an offline player | `ProfileStore:MessageAsync` (one UpdateAsync, delivered when their session starts) |
| Tunable numbers | `ConfigService`, not DataStores |

Read `cloud-services/data-stores-vs-memory-stores.md` in creator-docs if unsure.

## ProfileStore essentials (MadStudioRoblox/ProfileStore, one file: `ProfileStore.luau`)

```lua
local PlayerStore = ProfileStore.New("PlayerData_v1", TEMPLATE)
local profile = PlayerStore:StartSessionAsync(tostring(player.UserId), {
    Cancel = function() return player.Parent ~= Players end,  -- stop waiting if they left
})
if profile == nil then player:Kick("Data failed to load, please rejoin.") return end
profile:AddUserId(player.UserId)     -- GDPR right-to-erasure
profile:Reconcile()                  -- fill missing keys from TEMPLATE
profile.OnSessionEnd:Connect(function() player:Kick("Data session ended, please rejoin.") end)
if player.Parent ~= Players then profile:EndSession() return end  -- left during load
-- ... on PlayerRemoving: profile:EndSession()
```

- `PlayerStore.Mock` gives a non-saving store for Studio tests (no DataStore API needed).
- `ProfileStore` auto-saves and handles `BindToClose`. You **must** `EndSession()` on leave.
- **Get it:** copy `ProfileStore.luau` from GitHub or the Creator Store asset into `ServerScriptService/Services/Vendor/` or `ServerStorage`. Never put it in ReplicatedStorage.
- Not for leaderboards or global state (its author says so).

## Schema and migrations

- The template holds every key with a default. Add a `Version` field.
- Migrate on load in an ordered list: `MIGRATIONS[n](data)` turns version n−1 into n. Never rename a key
  without a migration. Never change a key's type in place.
- Store IDs and counts, not instances or display strings: `Pets = { [uuid] = {Id="dog", Level=3} }`.
- Keep a profile well under the 4 MB DataStore value limit. Cap inventories (for example 500 pets).

## Leaderboards (OrderedDataStore)

- Values are integers only. Store `math.floor(value)`. For huge numbers store `math.floor(log10(x) * 1e6)`-style
  encodings and decode for display.
- Write when the player's profile saves (not on every change). Read the top N with
  `GetSortedAsync(false, 100)` every 60–120 s on the server, cache it, and replicate it to clients.
- Wrap every DataStore call in `pcall`, back off on failure, and respect the budget
  (`DataStoreService:GetRequestBudgetForRequestType`).

## Robux purchases and data

`ProcessReceipt` must write the grant **into the profile** and only then return
`Enum.ProductPurchaseDecision.PurchaseGranted`. Keep a capped list of processed `PurchaseId`s in the
profile to stay idempotent. See `templates/Receipts.luau`.

## Never

- Save on every change (that burns budget). ProfileStore batches. For raw DataStores, use dirty flags plus intervals.
- Use `SetAsync` for read-modify-write. Use `UpdateAsync`.
- Trust a save succeeded without checking. Never wipe data on a failed load (kick instead).
- Change the store name casually: `PlayerData_v1` → `PlayerData_v2` **is** a data wipe unless you migrate.
