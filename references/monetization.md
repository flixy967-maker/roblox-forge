# Monetization

## Product types

| Type | Use for | API |
|---|---|---|
| **Game Pass** | Permanent perks: 2x coins, VIP, extra pet slots, auto-collect | `MarketplaceService:UserOwnsGamePassAsync`, `PromptGamePassPurchase`, `PromptGamePassPurchaseFinished` |
| **Developer Product** | Repeatable: currency packs, boosts, revives, skips, eggs | `PromptProductPurchase` + **`ProcessReceipt`** (server, exactly one handler per game) |
| **Subscriptions** | Monthly perks (VIP club) | `MarketplaceService` subscription APIs (see creator-docs `production/monetization/subscriptions.md`) |
| **Private servers** | Social and grind games | Place settings |
| **Rewarded video ads** | Free boosts for watching | `production/rewarded-video-guides.md` |
| **Premium payouts** | Engagement-based, automatic | Keep Premium players playing (perks for Premium are allowed) |

## Rules that keep revenue and accounts safe

1. Grant developer products **only** in `ProcessReceipt`, idempotently (`templates/Receipts.luau`).
2. Game pass ownership: check on join (cache it in an attribute), and grant immediately on
   `PromptGamePassPurchaseFinished` (re-verify on the server with `UserOwnsGamePassAsync` if in doubt).
3. **Paid random items** (eggs and crates bought with Robux, directly or via Robux-bought currency) must
   show odds and are blocked in some regions. Check `PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted`
   and offer a direct-purchase alternative when it's restricted.
4. Never sell a raw power advantage in PvP without a free path. It kills retention and reviews.
5. Prices come from Config or ConfigService so you can test them. Product IDs live in one `Shared/Config/Products.luau`.

## What sells (by genre)

- **Simulator / pets:** 2x currency pass, extra equip slots, lucky or shiny egg odds boost (limited time),
  auto-hatch, triple hatch, teleport to zones, exclusive pet bundles, rebirth multipliers.
- **Tycoon:** 2x cash, auto-collect, VIP dropper, extra floor, premium cosmetics.
- **Obby:** skip stage (dev product), checkpoint save, trails and cosmetics, gravity coil.
- **Combat / RPG:** cosmetics and skins, battle pass, extra inventory or loadouts, XP boosts, revives.
- **Everything:** a **starter pack** (deep discount, shown once after the first ~5 minutes of play), and limited-time offers.

## Shop UX

- The first purchase prompt comes after the player understands the value (not on join).
- One-tap purchase from the context: the "Need more coins?" prompt appears when they can't afford something.
- Show the effect ("2x coins!") with juice. Confirm with VFX and sound when a purchase lands.
- Track the funnel: `AnalyticsService:LogFunnelStepEvent` for shop open → item view → prompt → granted.

## Pricing anchors

Offer 3–5 currency packs with increasing value per Robux (best value tagged). Put game passes from
~49 to ~999 R$. Hero items cluster at 99–499. Test with **Experiments** instead of guessing.
