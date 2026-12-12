# Ship checklist

Mark each item ✅ with evidence (a screenshot, console output or test). If the `roblox-publish-checklist` skill is installed, run it as well.

## Correctness
- [ ] Fresh player: join → FTUE → complete the core loop once with **no console errors** (server and client).
- [ ] Data: earn → leave → rejoin → everything persists. Two quick rejoins → no loss (session lock works).
- [ ] Server shutdown (`BindToClose`) saves everyone.
- [ ] Death, respawn and reset mid-action don't break state or UI.

## Security
- [ ] Every remote passes the 7-step checklist (`networking-security.md`).
- [ ] No currency, stat or ownership writes from the client.
- [ ] `ProcessReceipt` is idempotent. Test the same product twice, plus a rejoin mid-purchase.
- [ ] No secrets (webhooks, keys) in replicated containers. Free models scanned for backdoors.

## Performance
- [ ] Phone in Device Simulator plus a real low-end device: 60 FPS (30 at minimum in the busiest area).
- [ ] Client memory under 1.5 GB. No growth over a 15-minute session (leak check: Developer Console → Memory).
- [ ] Network receive under ~50 KB/s per player in normal play.

## Platform
- [ ] UI tested on phone, tablet, desktop and console (gamepad only).
- [ ] Every action has keyboard, gamepad and touch input.
- [ ] Player text is filtered. Chat via TextChatService.
- [ ] PolicyService checks for paid random items, trading and external links.

## Store page
- [ ] Icon 512×512, clear subject, readable at small size.
- [ ] 3+ thumbnails (1920×1080) showing real gameplay. Optional video trailer (`roblox-trailer`).
- [ ] Title and description: genre and hook in the first line. No keyword spam.
- [ ] Maturity and compliance questionnaire completed honestly.
- [ ] Server size and genre set. Private servers decided.

## Live
- [ ] Analytics: onboarding funnel, economy events and key custom events firing.
- [ ] ConfigService keys for prices, rates and event toggles, with code defaults.
- [ ] `GAME.md` updated with place and universe IDs, product IDs and the release notes.
- [ ] 🔒 The user publishes, or explicitly approves publishing.
