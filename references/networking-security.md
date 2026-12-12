# Networking and security

## Threat model (assume all of this is happening)

Exploiters can fire **any** remote with **any** arguments at **any** rate, read every
LocalScript and ModuleScript the client can see, change their own character's physics
(speed, fly, teleport) when they own it, and spoof anything the client computes. They
**cannot** touch ServerScriptService or ServerStorage, read server memory or forge `player`
(the first argument of `OnServerEvent`).

## Remote design

- **One remote per intent**, named as a request: `RequestHatchEgg`, `RequestBuyItem`, `RequestAttack`.
  The client never says "give me 100 coins". It says "I want to do X" and the server works out the result.
- Send **IDs, not objects or values**: `"egg_forest"`, not `{price = 0}`. Look up price, stats and odds on the server.
- `RemoteFunction` client→server is fine for request/response. **Never** invoke the client from the
  server (`InvokeClient`): an exploiter can yield forever or error it.
- Use `UnreliableRemoteEvent` for frequent cosmetic data (aim direction, effects). It can drop or
  reorder, so never use it for state that matters.
- Payload hygiene: no deep tables from the client. Cap string lengths and table sizes.

## The validation checklist (every server handler)

1. **Types:** each argument is exactly the expected type (`typeof`). Reject NaN and inf (`x ~= x`, `math.abs(x) == math.huge`).
2. **Ranges:** clamp numbers, check strings against a whitelist or the Config table (`Items[id] ~= nil`).
3. **Rate:** per-player token bucket (`templates/RateLimiter.luau`). Drop silently. Log repeated offenders.
4. **State:** is the player alive, loaded (data ready), not mid-trade, cooldown elapsed (server clock)?
5. **Ownership:** does the player own the item or pet or plot they're acting on?
6. **Distance:** for world interactions, `(root.Position - target.Position).Magnitude <= MAX + slack`.
7. **Cost:** check and deduct in the **same** synchronous block (no yield between check and deduct, or you get dupes).

`templates/Net.luau` bakes in steps 1 and 3: you declare a type checker per argument and a rate,
and it rejects bad calls before your handler runs.

## Movement and combat anti-cheat

- Competitive game: use **Server Authority** (`server-authority.md`). Speed and fly hacks are impossible by design.
- Casual game: keep client movement, but on the server sample `HumanoidRootPart` position every
  ~0.5 s. Flag speed over `WalkSpeed * 1.5 + slack`. Respect teleports you caused (whitelist a
  window after a server teleport). Rubber-band or kick on repeat. Never auto-ban on one sample.
- Hit detection: the client may *suggest* a hit (for responsiveness). The server re-checks distance,
  line of sight (raycast from the server's view of positions) and weapon cooldown, then applies damage.
- Never let the client set `Humanoid.Health`, `WalkSpeed`, attributes or leaderstats that matter.
  Server writes only.

## Economy and dupe prevention

- All currency changes go through one server function (`Economy.add(player, amount, reason)`) that
  logs to `AnalyticsService:LogEconomyEvent`, so there's one place to audit.
- Trading: lock both inventories, verify both sides still own everything at confirm time, apply
  atomically, save both. Session-locked saves (ProfileStore) are what stop cross-server dupes.
- Rewards from touches (`Touched`) need debounce **per player per object** and a server-side distance check.

## Things that leak

- Anything in ReplicatedStorage, ReplicatedFirst, StarterGui, StarterPack or Workspace is readable by
  exploiters. Admin lists, webhook URLs, API keys and secret drop tables go in ServerStorage or
  ServerScriptService, or in **Secrets** (`HttpService:GetSecret`).
- Don't put secret logic in ModuleScripts that the client can require.

## Audit procedure (when asked to "make it secure")

1. List every `RemoteEvent`, `RemoteFunction` and `UnreliableRemoteEvent` (`search_game_tree` or grep for `OnServerEvent|OnServerInvoke`).
2. For each handler, walk the 7-step checklist and write down the gaps.
3. Grep for client-side writes to authority state: `leaderstats`, `:SetAttribute(` in LocalScripts,
   `Health =`, `WalkSpeed =`.
4. Check `ProcessReceipt` (idempotent? saves before granting?) and the data save path.
5. Report the gaps ranked by exploit impact (money and items first), then fix them.
