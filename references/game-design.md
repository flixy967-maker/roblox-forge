# Game design essentials for Roblox

Go deeper with the companion skills `roblox-game-design`, `roblox-player-psychology` and `roblox-growth-design`.

## What wins on Roblox

- **Instant clarity:** within 10 seconds a new player knows what to do. Within 60 seconds they've been rewarded.
- **Short loops inside long loops:** a ~10 s action loop (click, hit, collect) inside a ~5 min goal loop (afford the
  upgrade, hatch the egg) inside a ~1 h+ meta loop (zone, rebirth, collection completion).
- **Visible progress:** numbers go up, new areas open, the character looks stronger, and other players can see it (social proof).
- **Social:** playing with friends must be easier and better than playing alone (shared servers, trading, co-op bonuses, invite rewards via `SocialService`).
- **Mobile-friendly controls:** one-thumb play wherever possible.

## FTUE (first-time user experience), the first 5 minutes

| Time | Beat |
|---|---|
| 0–10 s | Spawn facing the main action. One glowing arrow or beam to the first interactable. No menus. |
| 10–60 s | First action → immediate reward with juice (VFX, sound, number pop). |
| 1–3 min | First purchase or upgrade they can afford → feels more powerful. |
| 3–5 min | First "wow" (egg hatch, new zone, boss) plus a hint of the long goal. |
| 5+ min | Daily reward, a goal list, a starter-pack offer (once). |

Track every beat with `AnalyticsService:LogOnboardingFunnelStepEvent`.

## Economy design

1. List **sources** (how currency enters) and **sinks** (how it leaves) per currency.
2. Write cost and rate curves as formulas in `Config` (`cost(n) = base * growth^n`, growth 1.12–1.25 for upgrades).
3. Simulate: given income per minute at each stage, compute minutes to each milestone. Flag any wait over ~10 minutes
   without a new reward. (A small Lune or Python script, or a spreadsheet, is fine.)
4. Two currencies at most for most games: soft (earned) and maybe premium (gems, earned slowly or bought).
5. Every multiplier stacks multiplicatively and is visible in the UI.

## Retention hooks (use honestly)

Daily login rewards (streaks with a grace day), timed boosts, limited events (via ConfigService toggles), collection
books (pet index), goals and quests, leaderboards, rebirths, updates on a steady cadence (weekly or biweekly).

## Juice checklist (per action)

Sound, particle or VFX, UI tween, camera micro-shake (big moments only), number popup, haptics (`HapticService` on
mobile/gamepad), and a short animation. Unjuiced actions feel broken to players.

## Kill list (common reasons players quit)

Slow start, unclear goal, walls of text, an early paywall, lag on phones, losing progress, empty servers (set max
players sensibly and use `TeleportService` to consolidate), no reason to come back tomorrow.
