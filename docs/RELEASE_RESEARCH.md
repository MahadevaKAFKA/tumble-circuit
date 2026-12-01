# Release research: what comparable games do, and what Tumble Circuit adopts (2026-12-01)

Sources: web research plus the live Roblox Sports & Racing chart, checked in the cloud browser
on 2026-12-01. Nothing below is copied from another game: we adopt patterns and build our own
versions.

## What the references do

| Pattern | Where it comes from | What we adopt |
|---|---|---|
| **Elimination racing**: the last places are cut at checkpoints until one racer is left | Mario Kart World *Knockout Tour*: 24 racers, the bottom four are out at each checkpoint (24 → 20 → 16 → 12 → 8 → 4) | **KNOCKOUT** mode: the last places are cut at each lap line, scaled to our 4–16 racer grids |
| **Mode variety in one lobby** | Mario Kart (Grand Prix, Knockout, Battle), Fall Guys / Stumble Guys (races, survival, team rounds, finals) | Mode rotation: **CLASSIC**, **KNOCKOUT**, **SPRINT** (1 lap), **TEAM RACE** (Red vs Blue). Ranked is always Classic |
| **Tiered ranks with divisions** | Rocket League: Bronze → … → Champion → Grand Champion → Supersonic Legend, each with divisions | Divisions **I–III** inside our six tiers, plus a top **Apex** title, and rank-up / rank-down moments |
| **Season rewards by highest rank** | Rocket League: wins at a rank earn that tier's season reward, e.g. a tiered goal explosion | Tiered **finish explosions** as ranked season rewards (earned, never sold) |
| **Placements, soft resets, rank decay** | RIVALS: 10 placement matches, soft resets carrying progress forward | Kept our 5 placement races and the half-way soft reset; added visible placement progress |
| **Cosmetics that never change the game** | RIVALS: monetization stays fair when skill decides rank | Everything sold stays visual only (already the rule since D1) |
| **Flashy signature moments** | Goal explosions (Rocket League), finishers (RIVALS / Overkill), victory animations (Stumble Guys) | Finish explosions, overtake pops, a knockout banner, win and rank-up celebrations |
| **Pass + products monetization** | Roblox docs: passes are one-time buys, developer products are repeatable. Industry write-ups: 50–100 Robux impulse passes, anchor pricing | Permanent cosmetic passes (done), plus a repeatable **Coin pack** developer product; the shop already reads Roblox's live price for each player |
| **Price testing** | Roblox Managed Pricing needs prices read in code, not hard-coded | Already the case: the shop shows Roblox's own price for each player |
| **Title tags and seasonal events** | Chart titles like "[UPD]", "[❄️]", "Season 1" | A `[SEASON 1]` title tag and a winter event slot in the release checklist (you choose the title) |

## Already in the game (built across earlier briefs)

Three 3-lap circuits, the Time Trial, the Drop Shaft challenge with medals, ghosts and a weekly
board, opt-in Ranked, abilities and chaos gates, bots, cases bought with earned Coins (odds shown),
the Shard Shop, the Season 1 lane, quests, map mastery, and the cosmetic shop (7 slots, 5 launch
passes, owner preview).

## Built in this push (in order)

1. **Game modes**: Classic / Knockout / Sprint / Team Race rotation, a mode chip, the knockout
   banner, team scoring, results.
2. **Rank system**: divisions, emblems, rank changes in results, a placement counter, a global
   top-100 board, tiered season-reward finish explosions.
3. **Effects and skins** (v45): animated marble skins (Hue / Rainbow / Pulse / Flicker / Twinkle),
   4 trails, 3 bursts with shockwave rings, overtake pops, a victory rain, contact sparks.
4. **Transactions and release readiness** (v46): Coin packs (built, off; bought Coins never
   unlock abilities and open cases only where paid random items are allowed), a 7-day daily
   login streak, one-time hub tips, friend invites, and docs/RELEASE_CHECKLIST.md.

## Things only you can do in the Creator Dashboard (or that need your approval)

Pass and product creation, setting prices, making the experience public, the maturity
questionnaire, the icon and thumbnails. The game is built so each of these only needs an id or a
switch.
