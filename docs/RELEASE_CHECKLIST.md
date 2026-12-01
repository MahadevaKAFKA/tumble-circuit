# Release checklist — Tumble Circuit: Chaos Drop

Last updated: 2026-12-01 (release push 4, build v46).

The build is feature-complete for a first public season, but **it has only been checked
offline** (1,078 automated checks, a place build and boot smoke tests). The game modes, ranks,
effects, skins, shop, daily streak and tips added on 2026-12-01 have **not** been played on a
device yet. Everything below is something only you can do (account, money, visibility), or a
test that needs a real Roblox runtime.

Nothing goes public and nothing is for sale until you do the steps marked **YOU**.

## 1. Play-test the private build (phone)
- [ ] Join the private experience on your phone and play at least one round of each mode:
      Classic, Sprint (1 lap), Knockout (needs 3+ racers; bots count), Team Race (needs 4+).
- [ ] Ranked: opt in (MORE > RANKED), finish 5 placement races, check the rank-up card and
      that the tier's finish burst appears in the GARAGE.
- [ ] Effects: equip an animated skin (Hologram, Rainbow Road...), check it animates in a race
      and stops on Low graphics / Reduced Motion; overtake pops; VICTORY rain on a win.
- [ ] Daily streak: the DAILY card opens a few seconds after joining (day 1, +20 Coins);
      rejoining the same day doesn't pay again.
- [ ] Tips: after your first race a GARAGE tip appears in the hub (never during a race).
- [ ] INVITE (MORE > INVITE) opens Roblox's friend-invite sheet.
- [ ] Shop: owner preview of the launch catalog, then RESET PREVIEW.
- [ ] Two-account test: Team Race colours, nameplates, a knockout with real players.
- [ ] Tell me anything odd (a clip helps); I'll fix and redeploy privately.

## 2. Store page (YOU, Creator Dashboard → your experience)
- [ ] **Name**: e.g. `[SEASON 1] Tumble Circuit: Chaos Drop` (the tag is optional; remove it when
      the season ends).
- [ ] **Description**: copy in `docs/LAUNCH_KIT.md`; mention the modes (Classic / Sprint /
      Knockout / Team Race), Ranked, daily streak, and that everything sold is cosmetic. Add the
      launch code, e.g. "Use code RELEASE for 300 Coins!" (codes live in
      `src/ReplicatedStorage/Shared/PromoCodes.lua`; ask me to add one per update or likes
      milestone).
- [ ] **Icon** (512×512) and **thumbnails** (1920×1080, 3–5 of them). Use real screenshots from
      the game: a Knockout cut line, a Rainbow Road marble mid-race, the VICTORY screen, the rank
      card. Nothing invented.
- [ ] **Genre**: Racing (or Obby & Platformer if you prefer the marble-run angle).
- [ ] **Max players**: keep the measured number (BUILD_STATUS); don't raise it without a test.
- [ ] **Devices**: phone, tablet, computer (console only after a gamepad test).
- [ ] **Private servers**: free or a price you choose (Monetization → Private Servers); every
      mode, Ranked excepted, works the same in them.
- [ ] **Sounds**: Roblox-uploaded Creator Store sounds are set for most cues and a quiet music
      loop (`PLACEHOLDER_IDS.lua` → `Sounds` / `Music`). Listen on your phone and tell me any
      that don't fit (the marble roll uses Roblox's pinball rolling loop).

## 3. Experience Questionnaire / maturity (YOU)
- [ ] Answer for what is actually in the game: cartoon marble racing, no violence, no blood, no
      free-form chat beyond Roblox's own, preset-text emotes, random cosmetic cases bought with
      earned Coins (and, only if you turn Coin packs on, with bought Coins where Roblox allows
      paid random items).
- [ ] Re-answer whenever you turn on anything paid.

## 4. Passes and products (YOU set prices and switch sales on)
On 2026-12-01 (with your approval) I created these in the Creator Dashboard, **off sale, no
price**, and put their ids in `PLACEHOLDER_IDS.lua`. To sell one: open it in Monetization, set a
price, switch it on sale, then tell me to set `ShopConfig.Flags.PaidOffers = true` (private
deploy first). The proposed numbers are only the PREVIEW labels in the shop.

| What | Type | Id | Proposed |
|---|---|---|---|
| Gridline (nameplate) | Game Pass | 2104096403 | 39 |
| Reactor Glass (marble) | Game Pass | 2105596376 | 79 |
| Afterburn Ribbon (trail) | Game Pass | 2105044367 | 79 |
| Victory Pulse (podium) | Game Pass | 2104312385 | 99 |
| Pit Crew Pack (all three) | Game Pass | 2105056367 | 149 |
| 400 Coins | Developer Product | 3738003613 | 49 |
| 900 Coins | Developer Product | 3738003736 | 99 |
| 2,000 Coins | Developer Product | 3738003834 | 199 |
| 4,500 Coins | Developer Product | 3738003921 | 399 |
| Founder's Style Pack / Season 1 premium lane / older single items | — | not created | — |

- [ ] Optional: upload an icon for each pass / product (512×512) in the dashboard.
- [ ] Set prices, put on sale, then ask me to switch `PaidOffers` on.
- [ ] Make one real test purchase per type and check: item appears, rejoin keeps it, a second
      purchase shows OWNED (passes), Coins arrive once (packs).

### Coin packs: a separate decision
Coin packs are built but **off** (`ShopConfig.Flags.CoinPacks = false`,
`ENABLE_PAID_CAPSULES = false`). Turning them on makes the cases a **paid random item** for
anyone who spends bought Coins on them, so:
- bought Coins are kept apart from earned Coins (`Wallet.lua`): they **never** pay for ability
  unlocks (no pay-to-win), and they open cases **only where Roblox's PolicyService allows paid
  random items** for that player (failing closed). Elsewhere the Coin packs aren't shown.
- odds are already shown before every case and in the Capsule Lab.
- read Roblox's current paid-random-items rules and your local rules before switching both
  flags on, and update the questionnaire.

## 5. Going public (YOU)
- [ ] `GameConfig.Features.OwnerSeesGated` decision for the gated hubs (OWNER_SETUP_CHECKLIST B).
- [ ] Creator Dashboard → Settings → **Public**. Only you do this. After that the Deploy workflow
      refuses to publish unless you tick `allow_public` when you run it.
- [ ] Watch the first day's telemetry and error reports; I can turn things off with a flag.

## What is in this build
Modes (Classic, Sprint, Knockout, Team Race) · Ranked with divisions, emblems, Apex top 100 and
tier finish bursts · 45 marbles (7 animated), 21 trails, 18 finish bursts, 10 emotes, plates, podiums,
launch animations · cases with shown odds and pity · weekly challenges with ghosts and mastery ·
daily login streak (7-day track) · quests, season track, level rewards · shop with Game Passes,
products, bundles, owner preview · Coin packs (off) · one-time hub tips · friend invites ·
overtake pops, victory rain, contact sparks, shockwave bursts.
