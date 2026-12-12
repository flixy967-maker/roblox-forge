# UI

For deep work load `roblox-gui` (layout and cross-platform) or `roblox-ui-maker` / `stud-ui-clean-roblox` (styled
simulator UI). This file holds the non-negotiables and the framework choice.

## Non-negotiables

- **Scale, not Offset**, for size and position. Add `UIAspectRatioConstraint` on anything that must keep its shape.
  `UISizeConstraint` and `UITextSizeConstraint` cap extremes. `TextScaled` only with a size constraint.
- **Safe areas:** `ScreenGui.ScreenInsets = DeviceSafeInsets` for HUDs (notches, the top bar). Leave the top-left
  Roblox buttons clear.
- **Touch targets** are at least 44 px. Primary actions sit bottom-right in thumb reach. Every button has an
  Input Action System binding so gamepad works too (`InputBinding.UIButton`).
- **One ScreenGui per screen** (HUD, Shop, Inventory, Settings). `ResetOnSpawn = false`. Toggle `Enabled`.
  Don't destroy and rebuild.
- When a menu opens, enable its `InputContext` (`Sink = true`) and disable gameplay input.
- **Feedback on everything:** hover and press scale tween (0.95 → 1), click sound, open and close tween (0.15–0.25 s,
  `Quad`/`Back` easing). Numbers that change should count up.
- Use `UIListLayout` with Flex (`ui/list-flex-layouts.md`) and `UIGridLayout` instead of hand-positioning lists.
- Long lists are virtualized or paginated. Never 500 frames.
- Player-written text shown to others goes through `TextService` filtering.

## Framework choice (all active on GitHub)

| Option | Pick when |
|---|---|
| **Plain instances + a small UI module** | Small games, Studio-built UI, beginners |
| **Vide** (`centau/vide`) | Code-built UI, fine-grained reactivity, small and fast. Good default for Rojo projects |
| **Fusion** (`dphfox/Fusion`, v0.3) | Declarative reactive UI with a strong community and docs |
| **React-Lua** (`jsdotlua` packages) | Big teams, React experience, large component trees |
| **Charm** (`littensy/charm`) | Shared reactive **state** (atoms) for any of the above, with client-server sync |

Don't mix two UI frameworks in one game.

## Simulator HUD standard layout

Currencies top-center or left (icon + abbreviated number `1.2M`), buttons for Shop, Pets, Rebirth and Settings
on the left edge, the main action bottom-right, toasts top-center, the boost timer under the currencies.
Number abbreviation lives in `Shared/Util/Format.luau` (K, M, B, T, Qa, Qi ...).
