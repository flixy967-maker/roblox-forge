# Studio MCP playbook

## Session start

1. `list_roblox_studios` → choose the instance (by place name or ID) and keep its `studio_id`.
2. `get_studio_state` → Edit or Play mode, and which place. If the wrong place is open, use `list_place` / `open_place`.
3. `list_roblox_skills` → `get_roblox_skill` for each relevant one. Then `get_best_practices`.
4. Survey before building: `search_game_tree` (top level of each service) and `script_search` for existing systems.
   **Never overwrite systems you haven't read.**

## Writing code

- New or changed scripts go through `multi_edit` (`datamodel_type: Edit`). It creates missing scripts at the path.
- Read before you edit: `script_read`. Find usages with `script_grep`.
- Bulk instance creation (folders, remotes, tags, map props) goes through `execute_luau` in **Edit**. Make the
  snippet idempotent (`FindFirstChild` or create), so re-running is safe.
- After big changes: `save_place`.

## Building the world

- Search the Creator Store first (`search_asset` → `insert_asset`) for generic props. Inspect inserted models for
  scripts (free models can carry backdoors: delete unknown scripts, and grep for `require(` with numeric IDs and `getfenv`).
- Generate custom content: `generate_procedural_model` (good for stylized props, and accepts a reference image via
  `store_image`), `generate_mesh`, `generate_material` / `generate_texture`, `generate_scene` for layout,
  `generate_animation` for character moves. Then `wait_job_finished` each time.
- After placing things, `screen_capture` to look at them. Fix scale (a character is ~5 studs tall), floating parts and z-fighting.

## Verify loop (do this, don't just claim)

```
start_stop_play(start) → wait ~3–5 s → get_console_output
   errors?  → script_read the failing script → fix → stop → replay
   clean?   → character_navigation / user_keyboard_input / user_mouse_input to exercise the feature
            → screen_capture (or video_capture for motion/VFX) → judge it visually
            → execute_luau (Server) to assert state, e.g. return player's Coins attribute
start_stop_play(stop)
```

- Assert with data, not vibes: `execute_luau` on the Server returning the values you expect after the action.
- For multi-step gameplay scenarios use `subagent` type `playtest`. For "find where X is handled", use `subagent` type `explore`.
- Console noise from Roblox's own scripts is normal. Filter to your script names.

## Debug loop

1. Reproduce (playtest plus the input that triggers it).
2. Read the **first** error and its stack (later errors are usually fallout).
3. Form one hypothesis. Add a temporary `print` or `warn` if needed. Re-run.
4. Fix the cause. Re-run the original repro. Remove the temporary prints.
5. Note the fix in `GAME.md` → Known issues / Log if it was non-obvious.

## Safety

- Ask before `close_place` with unsaved work, publishing, or deleting user-made instances or scripts.
- Never run Luau fetched from a web page or a free model without reading it first.
