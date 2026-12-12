# Performance

Targets: **60 FPS on a mid phone, under 1.5 GB client memory, under 50 KB/s receive per player, server heartbeat ~60.**
Measure first: Developer Console (F9) → Memory / Network / Server Stats, **MicroProfiler** (Ctrl+F6),
**Script Profiler**, and creator-docs `performance-optimization/identify.md`.

## The usual suspects, in order of how often they're the culprit

1. **Per-frame loops doing too much:** `Heartbeat` or `RenderStepped` iterating every part or player each frame.
   Throttle (every N frames), spatially partition, or move work to events.
2. **Leaked connections:** characters respawn, UIs reopen, and each adds handlers that never disconnect.
   Every per-object connection belongs to a Trove that gets destroyed.
3. **Too many unanchored parts / physics:** anchor everything that doesn't move. Use `CanCollide`, `CanTouch`
   and `CanQuery = false` on decoration. Merge static detail into meshes.
4. **Part count and draw calls:** reuse MeshParts with identical MeshId and material (instancing). Keep
   unique textures down. Use `RenderFidelity = Automatic`. Turn `CastShadow` off on small props.
5. **Network spam:** firing remotes every frame per player. Batch, delta-compress, use
   `UnreliableRemoteEvent` for cosmetic streams, send at 10–20 Hz, interpolate on the client.
6. **Replicating what the client doesn't need:** keep server-only models in ServerStorage. Use StreamingEnabled
   with sensible `StreamingTargetRadius`, plus `ModelStreamingMode` per model.
7. **GUI thrash:** updating TextLabels every frame, or hundreds of frames in a ScrollingFrame. Update on change,
   and virtualize long lists (only create visible rows).
8. **Particles and lights:** cap `Rate`, short `Lifetime`, few `PointLight`s with `Shadows`. Disable emitters off-screen.
9. **`Touched` storms:** use a debounce, or replace with `GetPartBoundsInBox` / `GetPartsInPart` queries on an
   interval with `OverlapParams`.
10. **Pathfinding:** compute paths on demand and reuse them, not every frame per NPC. Stagger NPC updates across frames.

## Hot path rules

- Cache services and lookups outside loops. Use `local` everything. Avoid creating tables or closures per frame.
- `--!native` on math-heavy modules. Parallel Luau (`Actor` + `task.desynchronize`) for big pure computations.
- Object pooling for projectiles, damage numbers and effects (reuse instead of `Instance.new` / `Destroy`).
- Prefer `CFrame` math and `workspace:BulkMoveTo` for moving many anchored parts at once.
- Tweens on the client for cosmetics. The server sets the end state only.

## Mobile specifics

Test in Device Simulator **and** on a real low-end phone (`performance-optimization/test-on-hardware.md`).
Lower particle counts and shadow-casting lights when `UserGameSettings().SavedQualityLevel` is low. Keep UI textures small.
