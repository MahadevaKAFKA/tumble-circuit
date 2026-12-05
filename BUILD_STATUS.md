# BUILD_STATUS — Tumble Circuit: Chaos Drop

**Active milestone:** owner brief 2026-11-26 "Animation, UI and Economy"
(docs/ANIMATION_UI_ECONOMY_BRIEF.md, plan + baseline in docs/ANIMATION_UI_ECONOMY_PLAN.md):
M1 baseline done, M2 speed feel + launch ramp (v32), M3 racing-spool case reveal (v33), M4 UI redesign pass (v34), M5 economy (v35). All five milestones done. v36: visible redesign after the owner's "the UI looks the same" (design system v2). v37: THREE-LAP CIRCUITS (Neon Foundry + Sky Carnival) and the new in-race HUD (docs/THREE_LAP_PLAN.md). v38–v39: Graphics/Gameplay/Ranked brief (Volcano circuit, roadside cues, readability, opt-in Ranked). v40: Challenges/Cups/Creator brief (Drop Shaft loop, mastery, rival gap, race story). v41: owner-clip fixes. v42: Shop brief (launch catalog, storefront, owner preview; paid offers off pending approval). Before that: CS:GO-style capsules, UI
motion and a race-entry drop-in (v31). Before that: hub
obstruction fix (v30); UI + environment overhaul (docs/UI_OVERHAUL_HANDOFF.md): part 1 HUD +
settings (v28), part 2 map environments (v29). Before that: Promo/Builder pack (docs/PROMO_BUILDER_PROMPTS.md): 01 audit done,
02 registry (v21), 03 map selection / ballots (v22), 04 + 07 per-map hubs (v23, gated),
05 + 06 Foundry look and Garage deck (v24, gated) done. Prompts 01–07 complete.
Baseline: docs/AUDIT_BASELINE.md.
**State:** A1–A6 played and approved on the owner's phone. The owner reported on 2026-11-26
that v16–v20 (B1–D) "work as intended". The real race times and two-player features have not
been measured yet. Nothing is purchasable: every product id is nil and paid capsules are off.
The promo pack adds no monetization. Every deploy stays private.
**Last updated:** 2026-12-01

Legend: **Done** = implemented and verified by a test that actually ran · **Implemented,
untested** = needs a Roblox runtime · **Blocked** = needs something not available here.

## 2026-12-04/05 — Store page and release (v52)

- Tip text fix (the cases button is labelled CASES).
- **Store media** via Open Cloud (new "Store media" workflow, scripts/store_media.py): the four
  generated promo images (docs/promo/concept) uploaded as Open Use Image assets; icon =
  137030468148306, thumbnails = 134880377081780, 105029785793622, 83658297923513 (confirmed on
  the place).
- **Store page** (Creator Dashboard, with the owner signed in): name fixed from "tumble cirucit"
  to "Tumble Circuit: Chaos Drop"; promotional text "Code RELEASE: 300 Coins"; description
  (modes, Ranked, collection, Weekend Rush, code, cosmetic-only); genre Sports & Racing / Racing.
- **Public release**: owner approved on 2026-12-05. Release form answered No (16+) / No (18+) and
  Publish pressed; Roblox then requires the **owner's age verification** (QR code / phone) before
  the game goes public. Waiting on that. Passes and Coin packs stay off sale.

## 2026-12-01 — Release push 8: sound (v51–v52, private)

- The game was silent (every sound id empty). Picked Roblox-uploaded audio from the Creator Store
  (creator "Roblox", usable by any experience) by name and length: race start (Notification
  High), finish (victory.wav), checkpoint (electronicpingshort.wav), respawn (swoosh.wav), bumper
  (Roblox Pinball Bumper Full 01), landing (bass.wav), boost (UI Whoosh 03), shield (UI Tonal
  Stinger), UI click (UI Bright Click), the marble roll (Roblox Pinball Rolling Single Loop 01,
  pitch and volume follow speed) and a quiet looped background track (UI Loop Calm Music, at 30%
  of the MUSIC slider; 0 stops it).
- **Not checked by ear**: none of these has been heard in the game yet.

## 2026-12-01 — Release push 7: adaptive graphics + skin animator cache (v50, private)

- **Auto graphics was Low on every phone**, which turned off finish bursts, animated skins, contact
  sparks, boost trails, bloom and the full case-opening reveal on the owner's S25 Ultra (a likely
  reason the opening animations "were not appearing"). Auto now starts at High on every device
  and drops to Low only after two 3-second windows under 38 fps (back up after 18 s over 55 fps;
  at most 2 downgrades per session; windows with a loading hitch are ignored). Low and High in
  Settings still force a level.
- Skin animator: animated parts are cached per marble (rescan every 2 s or when a look changes)
  instead of walking every marble's parts 30 times a second.
- Checks: 1101 offline. **Implemented, untested** on a device: the frame-rate thresholds are
  estimates to confirm on the phone.

## 2026-12-01 — Release push 6: codes, weekend event, kinder streak (v49, private)

- Research (Roblox marble / racing games, launch and retention guides): codes for launches and
  milestones, weekend events and forgiving daily rewards are standard.
- **Codes** (MORE > CODES): RELEASE (300 Coins), SEASON1 (150, until 21 Dec), CHAOSDROP (100,
  until 31 Jan). Server-checked, once per player, earned Coins; list in `Shared/PromoCodes.lua`.
  Schema v9 `codesRedeemed`, protocol v20 `RequestRedeemCode`.
- **Weekend Rush**: every Saturday and Sunday (UTC) season XP counts double (Coins unchanged); a
  hub chip shows "WEEKEND RUSH · 2x SEASON XP · ENDS IN ...".
- **Daily streak**: one missed day is now forgiven; two missed days in a row restart it.
- Checks: 1090 offline. **Implemented, untested** on a device.

## 2026-12-01 — Shop ids (v48, private)

- With the owner's approval (and their cloud-browser sign-in), created the 5 launch Game Passes
  and the 4 Coin pack Developer Products in the Creator Dashboard, **off sale, no price**, and set
  their ids in PLACEHOLDER_IDS.lua (table in docs/RELEASE_CHECKLIST.md). `PaidOffers` and
  `CoinPacks` stay off, so nothing is purchasable. If Roblox counts the creator as owning their
  own passes, the owner's account will show those items as owned.

## 2026-12-01 — Release push 5: animated skin previews (v47, private)

- Animated skins now move in the GARAGE and SHOP previews too (shared `SkinAnim`, the same maths
  as in races; still with Reduced Motion). Checks: 1079 offline. **Implemented, untested.**

## 2026-12-01 — Release push 4: transactions and release readiness (v46, private)

- **Daily login streak**: 7-day track (20 / 25 / 30 / 35 / 40 / 50 / 100 Coins, ~300 a week),
  claimed automatically a few seconds after joining (and at UTC midnight mid-session); day 7
  unlocks the **Seven-Day Spark** trail once (earned only). Missing a day restarts at day 1.
  DAILY card with tiles, a popping today tile and a rising +Coins counter; MORE > DAILY reopens
  it. EconomyModel now counts login Coins.
- **Coin packs** (400 / 900 / 2,000 / 4,500 Coins), **built and OFF**. Bought Coins are kept
  apart (`data.coinsBought`, Wallet.lua): never for ability unlocks; for cases only where
  PolicyService allows paid random items (fail closed). Hidden from players who couldn't use them.
- **One-time hub tips** (GARAGE, daily streak, cases, invite, challenge, ranked), one at a time,
  never while racing, 75 s apart, stored server-side (schema v8 `hintsSeen`).
- **INVITE** in MORE: Roblox's own friend-invite prompt (nothing rewarded for inviting).
- **docs/RELEASE_CHECKLIST.md**: everything left for launch (play-test list, store page, icon /
  thumbnails, questionnaire, passes / products table with keys, Coin pack decision, going public).
- Schema v8, protocol v19 (RequestHintSeen). Checks: 1078 offline (new LiveOps.spec, 44).
  **Implemented, untested** on a device.

## 2026-12-01 — Release push 3: effects and skins (v45, private)

- **8 new skins in the capsule pool**, 7 of them **animated on screen** (colour only; size, grip and
  collision unchanged): Hologram (hue drift), Sunset Glass (hue drift), Plasma Pulse and Neon
  Racer (glow breathes), Lava Lamp (lava shimmer), Galaxy Drift (twinkling stars), **Rainbow
  Road** (Mythic, full spectrum). Plus Checkered Flag. Animation is local, 30 Hz, within 160
  studs, and off on Low graphics or Reduced Motion.
- **4 new trails** (Pixel, Plasma, Lava Flow, Prism) and **3 new finish bursts** (Shockwave,
  Prism Nova, Galaxy Burst: shockwave rings, light flash and a beam).
- **Overtake pops**: "+2 · P3" (mint) / "-1 · P4" (coral) beside the place badge as you gain or
  lose places in a race.
- **Victory rain**: winning shows a gold VICTORY with confetti falling down the screen
  (Reduced Motion: the word only).
- **Contact sparks** when your marble hits another hard (local, 0.35 s cooldown).
- Capsule odds update themselves: Mythic items are now 0.5% / 3 = 0.167% each; the Capsule Lab
  lists all 43 marbles.
- Checks: 1034 offline (new Effects.spec, 18 checks). **Implemented, untested** on a device.

## 2026-12-01 — Release push 2: rank system (v44, private)

- **Divisions I-III** inside Bronze / Silver / Gold / Platinum / Diamond; Elite on top; **APEX #n**
  for the season's global top 100 (OrderedDataStore `TCRank_S1`, live servers; cached 60 s).
- **Emblems** drawn per tier (diamond shield in the tier colour, division pips, rings from
  Platinum up, rays for Elite / Apex) on the Ranked card, in the reward strip and in the
  celebration.
- **After a ranked race:** "PLACED · GOLD I" / "PROMOTED · GOLD II" celebration (emblem pop +
  rays + the reward unlocked; Reduced Motion keeps it still) or a quiet "DOWN TO SILVER III".
- **Season rewards (earned only):** reaching a tier grants its finish burst and every lower one
  — Bronze ... Elite Detonation (rings, a light flash, and a beam of light from Diamond up).
  Tiers reached before this build are granted on join.
- **Season peak**, the Apex top 10 on the card, and your rank on your nameplate for everyone
  ("GOLD II" in the tier colour before your name, placed players only).

**Verified here:** 1016 offline checks (+8: divisions, labels, change detection, rewards,
peak, celebration text and pose, nameplate rich text). **Not verified:** DataStore board, the
look of emblems and blasts on the phone.

## 2026-12-01 — Release push 1: game modes (v43, private)

Owner: "research everything ... and implement them ... full, ready to be released build".
Research and plan: docs/RELEASE_RESEARCH.md.

- **Four modes, one rotation:** CLASSIC (the map's 3 laps) · KNOCKOUT (the last places are cut
  at each lap line: 8 -> 5 -> 2, 16 -> 11 -> 5; a final of at least 2) · SPRINT (one lap, shorter
  clock) · TEAM RACE (Red / Blue alternate by grid slot; 10/8/6/5/4/3/2/1 points per finisher;
  ties go to the best single finish). Rotation Classic, Knockout, Classic, Sprint, Teams; Ranked
  is always Classic; too few racers or a map without laps falls back to Classic.
- Knocked-out racers go to the finisher deck and spectate; bots too. Standings: finishers,
  then racers still in, then later cuts above earlier cuts. The results story says "Knocked
  out at lap line 1 (P6)" or "Survived every cut and won".
- UI: phase strip "KNOCKOUT · QUEUE OPEN" (next mode in the lobby), a mode chip under the race
  strip ("KNOCKOUT · 5 LEFT", "YOU: RED · RED 12 - 9 BLUE", "SPRINT · ONE LAP"), the knockout
  banner ("KNOCKOUT! 3 OUT · 5 LEFT" / "YOU'RE OUT"), team-coloured nameplates, and a results
  heading ("RED TEAM WINS · 14 - 10"). Protocol v18 (ModeEvent).

**Verified here:** 1008 offline checks incl. Modes.spec (22: rotation, fallbacks, cut schedule
for every field size, a simulated knockout round on RoundService's own methods, standings,
teams, Sprint laps, text). **Not verified:** a real knockout / team race in Roblox.

## 2026-11-27 — Shop brief: launch catalog, storefront, owner preview, verified grants (v42, private)

Brief: Tumble-Circuit-Shop-and-Microtransactions-Claude-Master-Prompt. Details + the exact owner
configuration still needed: docs/SHOP.md. **Paid offers OFF; nothing can be bought with Robux.**

- **Catalog:** Reactor Glass (marble), Afterburn Ribbon (trail), Gridline (new **Plate** slot),
  Victory Pulse (new **Podium** slot), Pit Crew Pack - permanent Game Pass offers with stable
  skus, sections, availability windows, retired-offer handling and designed-but-unlisted future
  slots. Free Standard Plate / No podium effect for everyone; old profiles keep everything.
- **Storefront:** FEATURED / MARBLE / TRAILS / CELEBRATIONS / DRIVER PROFILE + CASES · COINS
  (separate) + OWNED filter; detail with contents, ownership, price, previews (3D drag-rotate
  marble, trail loop SLOW/FAST, podium ring, plate; MOTION OFF); bundle partial ownership with the
  standalone route and only provable savings; every checkout state; receipt with EQUIP; Garage
  opens the same shop.
- **Server:** the client only asks; the server checks listing / ownership / pending and opens
  Roblox's prompt (paid on) or, for the experience owner while paid is off, a labelled no-Robux
  **preview grant** with a reset that takes back only preview items. Pass ownership re-verified
  after the prompt (3 tries), when the shop opens and on rejoin; idempotent; overlap-safe.
- **Races:** a validated cosmetic snapshot at race start (respawns keep it; unowned/unknown ->
  free default); results podium shows plates (Gridline checkered corner) and the winner's
  Victory Pulse (Reduced Motion: steady ring). Protocol v17.

**Verified here:** 986 offline checks incl. Shop.spec (39: catalog, sections, windows, bundle
maths incl. partial / unknown / regional prices, checkout states, preview grant + reset, no
second prompt, pending, cancel, delayed verification + rejoin, overlap across sessions,
retired offer, validated looks, legacy profile, results plate / pulse, client text). **Not
verified:** a real Roblox purchase (needs configured passes + your approval), the shop's look and
previews on the phone, regional prices from Roblox.

## 2026-11-27 — Owner clip fixes: ability buttons, boost-lane lines, gap/rival clutter (v41, private)

From the owner's Sky Carnival clip + screenshot:
- **Ability cooldown:** the square black panel (a plain rectangle under the round button, plus
  a thin line from the text padding) is replaced by a **round shade that drains downward**
  inside the circle (UIGradient step); BOOST / SHIELD and the countdown stay readable (text
  outline), READY turns mint. **TRICK** now fits inside its circle.
- **Boost-lane arrows outside the lines:** each lane's two edge lines were one straight chord
  from start to end, so on the helix and banked climbs they drifted up to ~5 studs off the
  lane while the chevrons followed the road. The lines now follow the road in 6-stud segments
  (worst drift 0.10 stud on all 37 boost lanes; every chevron tip inside the lines).
- **Race clutter from v40:** the gate-gap chip moves under the CHECKPOINT banner on its own
  pill (they overlapped); the RIVAL tag is smaller and no longer drawn through walls and signs.

**Verified here:** 947 offline checks (new: boost-lane geometry on every circuit – the old
chords fail it; cooldown gradient keypoints valid at every fraction). **Not verified:** the
look on the phone.

## 2026-11-26 — Challenges/Cups/Creator brief: the Drop Shaft loop, mastery, rival gap, race story (v40, private)

Brief: Tumble-Circuit-Challenges-Cups-and-Creator-Tools-Master-Prompt. Details: docs/CHALLENGES.md.

- **The Drop Shaft** (first authored challenge, 785 studs, 3 gates): MORE › CHALLENGE card →
  TRY → frozen fair start → 3-2-1-GO → server-judged gates → finish. **One-tap RETRY** after a
  fall / reset / missed gate / time limit (2 s countdown on the start, no hub trip).
- Records per challenge key (id | revision | ruleset | scoring): best, best medal, gate splits;
  split deltas vs your best at each gate. Medals Gold 21 / Silver 24 / Bronze 28 s
  (**provisional**).
- **PB ghost** (server samples) and an explicit **SHARE MY GHOST** → friends in the same server
  on the same challenge version race it; otherwise a plain fallback note.
- **Codes** (`DROP1`) and invite launch data, resolved on the server against the allowlist.
- **Weekly Challenge** window (UTC weeks) with a per-week OrderedDataStore board (top 10 on the
  card; live servers only).
- **Map mastery, Neon Foundry:** Clean Circuit (3 laps, no reset/fall – counted in races),
  Fast Sector (Drop Shaft gold), Signature Line (land past the qualifying line) → the
  **Foundry Exhaust** trail, granted once.
- **Races:** signed **gap at every gate** ("+0.84 to MIA (P2)", "−1.20 SAM behind") plus a
  RIVAL tag on the marble just ahead; a one-line **story** on your results card from server data.
- **Clean Capture** toggle with a 9:16 guide (the game records and posts nothing).
- **Foundry Cup pilot**: rules only, staging (docs/FOUNDRY_CUP.md). **Creator capture guide**:
  docs/CREATOR_CAPTURE_GUIDE.md.
- **Not done:** Stunt Lab; cross-server friend ghosts; the cup final itself; mastery panels in
  the Garage / map selector (the challenge card shows the Foundry count).

**Verified here:** 943 offline checks incl. Challenges.spec (config, course validation, a full
mock attempt: countdown → GO → gates → finish → best/medal/splits/ghost, fail + retry, slower
times never replace a best, mastery reward once, friend-ghost sharing rules, codes, refusals;
gate order + signed gap; story lines; cup rules; client text and 9:16 maths), Luau check, place
assembly + reference check, both boot smokes (server logs the challenge course built).
**Not verified:** anything in a Roblox runtime – the course's feel and the medal times, ghost
playback, DataStore boards, launch data, the capture guide's look on the phone.

## 2026-11-26 — Graphics/gameplay brief E: opt-in Ranked Circuit test (v39, private)

- **RankRules**: pairwise expected-vs-actual model from one sealed snapshot, normalized by field
  size, ties 0.5, DNF behind finishers, placement K 48 → 24, tiers Bronze…Elite, idempotent apply
  by match id, season soft reset. Profile schema **v7** (rank, challenges, mastery; migrations
  keep every earlier field).
- **RankService** on the normal queue: ranked only when 4+ humans all opted in (else Casual with
  an honest note); no bots, no Chaos Gate boosts, no abilities in ranked rounds; results apply on
  Results, pending/neutral rules as in docs/RANKED.md. **MORE > RANKED** card (tier or placement
  n/5, bar, last result or "pending", join/leave).
- Protocol v16 (ranked + challenge remotes).

**Verified here:** 895 offline checks incl. Ranked.spec (equal/mixed fields, ties, small vs large
fields, 200-race simulation, idempotence, eligibility, season, opt-in rule, card text).
**Not verified:** a real 4-player ranked round (needs four people in the private server).

## 2026-11-26 — Graphics/gameplay brief A–C: Volcano Vault circuit, roadside speed cues, readability, race instrumentation (v38, private)

Brief: Tumble-Circuit-Graphics-Gameplay-and-Ranked-Master-Prompt (milestones A–C; D/E follow).

- **Volcano Vault circuit** (layout v2, 2,723-stud lap, clockwise rectangle of two basalt bowls,
  a rock chicane, the brake split and the final turn): vent split (inside: one big timed vent |
  outside: three small vents with frequent gaps), roofed maintenance corridor with a piston,
  brake split (inside: brake-heavy tight line | outside: long exit), roofed uphill ridge tunnel
  at 6.8° with a boost lane. Neutral-grey road against the lava. Back in rotation (all three maps
  are validated circuits). Lap MODEL 64 s.
- **Neon Foundry first slice:** banked turbine turn into a **compression valley** (dip + rise)
  before the passing straight; re-solved (climb 7.3°).
- **Roadside motion layer** on every circuit (Roadside folder, no collision): segmented rail
  inlays every 16 studs, centre dash marks, supports into the haze, passing light gantries, ribs
  on tall walls. Low graphics keeps inlays + dashes and drops the scale props.
- **Your marble reads on any surface:** a soft contact shadow (fades with height) + a thin
  outline (stronger with High contrast). Rivals stay plain (budget).
- **Instrumentation:** RaceStats counts resets, falls and "seam launches" (airborne on plain road,
  away from kickers / drums / bumpers / gaps) per gate sector per race; one-line summary in the
  server log + aggregate AnalyticsService events (recoveries / seam launches per sector).

**Verified here:** 880 offline checks (all three circuits validate; model lap times; stacked
helix; instrumentation flags a plain-road launch and ignores a kicker), Luau, place assembly,
boot smokes. **Not verified:** everything visual and physical on a device.

## 2026-11-26 — Three-lap circuits + new in-race HUD (v37, private)

Brief: three-lap races and the in-race HUD (milestones 1–3; plan, baseline and owner playtest in
docs/THREE_LAP_PLAN.md, generated sector maps in docs/CIRCUIT_MAPS.md).

- **Neon Foundry circuit** (layout v3, 2,963-stud lap, 10 gates/lap, two route choices, a 7.4°
  banked maintenance ascent with a boost lane back to the grid) and **Sky Carnival circuit**
  (layout v2, 3,305 studs, counter-clockwise, drum bounce / bridge and kicker hops / wide arc,
  cloud drop, stacked 1.5-turn ribbon helix home). Both close exactly (offline solver).
  Lap MODEL 70 s / 77 s flying; race MODEL 3.5 / 3.9 min. Volcano Vault is off rotation until
  it has a validated circuit. Fallback: `TrackDefinitions.CircuitRaces = false`.
- **Laps on the existing authority:** race distance (lap base + lap distance), ordered target list
  (gates every lap, lap lines, finish), lap times, respawn by last target, finisher deck, race
  clock 480 s + 90 s leader grace (provisional), chaos gates once per lap, Time Trial = 1 lap with
  its own key, circuit records under the new layout versions.
- **In-race HUD:** LAP n/3 · P x/N · one clock; lap stripe with checkpoint ticks, lap pips,
  CP x/y; deadline chip only when actionable; LAP / FINAL LAP / WRONG WAY / MISSED CHECKPOINT
  cues in the one callout lane; one countdown title; decluttered fixed-size name tags (bots named
  in the standings); RESET docked above the stick with a hold fill; CAM / LIST top right;
  tutorial cards → short edge cues; speed in STUDS/S; sign gantries instead of billboards.
- **Also fixed from the owner's v36 footage:** case opening now opens the case first (pop, shake,
  lid burst, then the spool; 3D build failure falls back to the ribbon; Reduced Motion = short
  fade-open); the ABILITIES dock tile no longer prints overlapping text; the map vote is a compact
  list under the hub card with no second timer.

**Verified here:** 874 offline checks (new Circuits.spec: closure, targets, early/reversed/duplicate/
skipped/neighbouring-road crossings, lap-3 finish, tracker wrap and respawn hints, stacked-helix
progress, branch-equal progress, boost lanes, deck, bots, name tags, case pose), Luau compile +
lint, place assembly, both boot smokes. **Not verified:** anything that needs a Roblox runtime —
real lap times, gap jumps, hairpin/helix feel, bots finishing three laps, frame times, HUD fit on
the phone, two-client races.

## 2026-11-26 — Visible redesign, design system v2 (v36, private)

The owner's phone screenshot and race video showed M4 only re-tinted panels: the race HUD,
touch controls, hub layout and Shop still looked the same. v36 changes what is on screen:

- **Type and shape:** Michroma display face for titles, timers, place and the countdown;
  Builder Sans for body text. Flat, square-cornered (6 px) buttons with no coloured outline;
  one bright primary action per screen (OPEN, READY, EQUIP).
- **Race HUD:** glass thumb controls (dark translucent circles, thin white ring) for the stick,
  BOOST, BRAKE, RESET and abilities; CAM / LIST as small chips; speed readout as a slim chip
  that hides in the hub. **One callout lane** under the race strip: a checkpoint flash
  replaces a toast instead of stacking on it, and the countdown keeps the lane. The "stuck?"
  hint sits above the ability hint instead of on top of it. Smaller bot name tags (BOT + name
  chip, fade beyond 60 studs).
- **Hub:** compact play card top right and a bottom icon dock (GARAGE, LAB, SHOP, QUESTS,
  LOADOUT, MAPS, MORE) replace the long button column; MORE opens season, trial, party,
  boards, settings and emotes. Phase strip: fixed segments so text can't overlap, "WAITING
  0/16" when nobody is queued (no more "NEXT RACE 0"), hidden for racers during the start.
- **Shop:** a storefront. CASES (default tab): four tall case cards with the case art in its
  colour, tier, what it holds, price in Coins and VIEW ODDS (opens the case in the Lab).
  ITEMS: a 3-wide grid of cards that draw each item in its real colours (marble disc,
  trail traces, burst rays, emote bubble), with a large preview in the detail panel.
- **Garage and Lab:** item tiles and case contents show the same colour swatches instead of
  name-only tiles; the selected tile gets a white outline.

**Verified here:** 825 offline checks (new: callout lane rules, storefront/swatch/dock/glass
source checks), Luau compile + lint, place assembly, client boot smoke (full round, intro,
reveal). **Not verified:** how any of it looks on a phone. That needs the owner's screenshots
from a real Roblox runtime.

## 2026-11-26 — Brief M5: Coins only from quests, tiered cases, gated Robux (v35, private)

- **Coins only from quests.** Races, placement, wins, the season and logins pay no Coins
  (`ProgressionConfig.RaceCoins = false`; season odd levels now pay 15 Shards). Races still
  give XP, levels, records and quest progress; results show XP and your quest progress
  ("Coins come from QUESTS"). Balances and items are kept exactly.
- **Quests:** daily 100 Coins (x3), weekly 400 (x4), and a new MILESTONES tab with nine
  one-time goals (placement-independent + skill goals, 4,050 Coins total). Claims are one
  mutation (retries / other servers see "Already claimed"); a finished quest left unclaimed
  at a reset is paid automatically at the rollover (the player is told).
- **Cases:** STARTER 250 (basic, every kind, Common + Rare), TRAIL 550, SKIN 650
  (specialist), APEX 1300 (high tier, Epic or better only). A guarantee counter per case
  (the Skin case keeps the old shared counters). The server also checks the price you saw;
  any mismatch spends nothing. The Lab shows cost, balance and how many quests you are away.
  Shop > CASES lists the four with their tier.
- **Robux:** suggested catalog and prices in docs/ANIMATION_UI_ECONOMY_PLAN.md; nothing is
  listed, every product id is nil, paid random cases stay off and unbuilt. The PolicyService
  gate is now a pure, tested function (fails closed).
- **Profile v6** (migration plan in the doc; rollback = revert + redeploy).
- **Model:** active player 450 / 5,150 / 19,450 Coins at 1 / 7 / 30 days (= 14 Apex or 29
  Skin cases in 30 days, about half as often as before); casual 350 / 2,650 / 11,050.
- **Tests:** 817 offline checks pass (+16 Economy.spec: claim retries, reset-boundary auto
  claim, milestones, v5->v6, model, policy gate, flags off; race-Coin and case specs updated).
- **Protocol v15.** Not verified in a Roblox runtime: the live quest flow across a real UTC
  reset, and two servers claiming at once (covered by profile session locking + the flag).

## 2026-11-26 — Brief M4: motorsport UI pass — phase strip, Garage, Shop sections, Driving settings (v34, private)

- **Visual language (UIKit, every screen at once):** quiet dark panels with a 1 px edge
  instead of neon outlines, medium-weight body text, ghost buttons with thin edges, and one
  filled primary action per screen in the UI accent (`UIKit.Primary`: JOIN RACE, OPEN,
  EQUIP, PLAY AGAIN). Rarity colours and warnings keep their colours; High contrast brings
  back thick opaque edges. Small drawn icons (no image assets) for categories and cases.
- **Phase strip (Dress To Impress pattern):** one compact MAP · PHASE · TIMER strip at the
  top (queue open / ready check / on the grid / starting / race live / results). It's now
  the only next-race countdown on screen: the hub card shows your queue status, the
  in-world board shows the next map and the field. Hidden for racers during the race (the
  race strip has place / time / checkpoints); the practice strip sits under it.
- **Garage (Adopt Me pattern):** category rail with icon + label (SKINS, TRAILS, LAUNCH,
  BURSTS, EMOTES), a search box, filter chips saved to your profile (`garageFilter`),
  equipped first then owned then rarest, an accent EQUIPPED bar on the tile, preview in
  context (Launch loops the real animation).
- **Shop:** two labelled sections. ITEMS · ROBUX = guaranteed direct items (all "not on sale
  yet"); CASES · COINS = the earned-Coin cases with their price in Coins and VIEW ODDS,
  which opens the Capsule Lab on that case (every item and chance before spending).
- **Settings (Driving Empire pattern):** DRIVING now holds camera, steering, control layout
  (left-handed), race HUD position (top centre / top left, RIVALS pattern), reduced motion,
  speed effects, speed trails and intro skip; RESET THIS TAB works on DRIVING and DISPLAY
  with the KEEP / UNDO preview. Speed readout now says KM/H (1 stud ~ 0.28 m).
- **Tests:** 791 offline checks pass (+8: phase strip states, one timer, Garage order and
  search, Driving tab contents, no duplicate rows).
- **Not done here / needs the phone:** screenshots of the new screens and a before/after of
  the Orbital Garage view (no Roblox runtime in this environment, and the brief's lobby
  screenshot wasn't attached); controller and small-window passes.

## 2026-11-26 — Brief M3: "racing spool" case reveal, saved-result recovery (v33, private)

- **New reveal** (`CapsuleRevealController`, full screen so the hub chrome is covered): six
  masked marbles queue on a curved launch track (0-0.35 s), race with a wide then a low chase
  angle (0.35-1.15 s), then a stable rail-side shot as the pack eases down and the
  already-chosen winner crosses the reveal line first (2.0 s, one "Reveal" sound cue), and
  only the winner is unmasked (2.05-2.5 s): real look, rarity, category, EQUIP / DONE, or the
  real Shard conversion for a duplicate. Replaces the v31 box + named reel.
- **Masks:** each entrant is a neutral silhouette of its real outline family (marble =
  its shell pattern, trail = a neutral carrier + its profile trace, burst = spikes, emote =
  a bubble); same shape = same mask at every rarity; no names, colours or filler words.
  Fillers are independent draws from the capsule's shown odds.
- **UX:** SKIP, MUTE, Reduced motion (result at once), Low graphics = one-camera ribbon of
  the same masks. Repeated taps are ignored while a request is pending. A slow server shows a
  syncing screen (never a fake animation); after 8 s it says the result is saved and asks the
  server again. EQUIP equips the new item; focus returns to the Lab.
- **Saved-result recovery:** each open is stored as "unseen" until its reveal was shown
  (`RequestCapsuleSeen`, protocol v14: bookkeeping only, grants nothing). Leave mid-reveal
  or lose connection and the next Lab visit plays it (a toast says it's waiting).
- **Tests:** 783 offline checks pass (+11: winner exactly on the line and first, continuous
  motion, shared masks, filler odds, unseen survives a reload, seen is idempotent). The boot
  smoke rejoins with an unseen result and steps the reveal through every shot to DONE.
- **Not verified in a Roblox runtime:** how the viewport spool reads on the phone screen,
  lighting of the neutral masks, frame time during the reveal.

## 2026-11-26 — Brief M2: speed trail for everyone, speed FOV/streaks, launch-ramp intro, Launch Animations (v32, private)

- **Free speed trail on every marble** (`SpeedFeelController`, maths in `Shared/MotionFeel`):
  no equipping needed. Length follows *measured* speed (position delta, smoothed) against the
  existing cap (80 studs/s): 0 below 15%, 4 studs at 35%, 12 at 65%, 24 at the cap, eased up
  and down with hysteresis (on at 17%, off at 13%); braking shortens and fades it. A marble
  spinning in place has none; a teleport, respawn, grid snap or a 0.3 s gap clears it, as do
  finishing, changing trail and switching the camera target. The ribbon's attachments follow
  the marble's position (never its spin), so it doesn't twist. An equipped trail restyles
  it (colours + a new shape profile: Ribbon / Thin / Wide / Twin). Budget: High = you + 12
  nearest rivals within 220 studs, Standard = 6 within 140, Low = your own short trail only.
  The server no longer builds a fixed Trail on the ball; it sets `TC_Trail` / `TC_Launch`.
- **Camera / feedback:** up to +8 degrees FOV from 55% to 95% of the cap (smoothed both ways),
  faint screen-edge speed streaks from 80% of the cap (never over the centre), a looped roll
  sound whose pitch/volume follow speed and short Boost / Shield / landing cues. Sounds stay
  silent until audio ids are set (`PLACEHOLDER_IDS.Sounds.Roll/Boost/Shield/Land`; none are
  invented). Reduced Motion removes the FOV kick, streaks and the intro.
- **Launch-ramp intro** (`RaceIntroController`, replaces the v31 drop-in): a map-themed ramp
  is built locally behind the grid; stand-ins (copies of the real grid marbles, so equipped
  looks show) sit at the top: wide shot 0-0.6 s, burst + ramp 0.6-1.1 s, jump with a low
  side camera from 0.95 s, each lands exactly on its own real grid slot at 1.75 s, flourish
  and hand-off to the chase view by 2.05 s (+0.1 s for the back row). Then the normal shared
  countdown. **Preparing is now 2.5 s (was 2.0)**, so start-to-control is 5.5 s after
  Preparing begins (was 5.0). Authority unchanged: the real marbles stay anchored by the
  server, the stand-ins have no collision/query/touch, the intro clock is the server's
  Preparing timestamp (a late client joins mid-way, a very late one skips it). SKIP INTRO
  (button), Settings > Driving > Skip race intro, and Reduced Motion go straight to the grid.
- **Launch Animations (Garage > LAUNCH):** Ramp Launch (free, everyone owns it), Comet Arc
  (Rare, Shard Shop: low arc + ember streak, sticks the landing), Spring Snap and Afterimage
  Drop (Epic, optional direct purchases in ShopConfig, product ids nil = not on sale). All
  take the same time to the same slot; only the arc height and landing flourish differ. The
  Garage previews each one live with your equipped marble (same maths as the race).
- **Settings:** new DRIVING tab (camera, steering sensitivity, reduced motion, speed FOV +
  streaks, speed trails Everyone / Mine only / Off, skip race intro); SOUND & MORE holds
  music, SFX, graphics, emote mute.
- **Tests:** 774 offline checks pass (Motion.spec rewritten: trail curve and guards, FOV,
  launch timeline, same end pose for every style, budgets). The boot smoke runs the client
  through a mid-intro frame (ramp built, scripted camera, trails).
- **Not measured / not verified in a Roblox runtime:** input latency, phone frame time,
  section splits (no runtime here; the perf overlay is the tool on the phone), how the trail
  reads at a sharp turn, the intro's look on each map, two clients with different graphics.
  Physics untouched, so records stay comparable.

## 2026-11-26 — Capsules per item kind with an opening reel, UI motion, race entry (v31, private)

Owner request: "rework the box menu into a cs:go style, with different boxes for each type of
skin/trail you can get and with an opening animation of the box", "animations for everything"
and "an animation of all players (balls) entering the race".

- **Four capsules (Capsule Lab → CAPSULE):** Marble 600, Trail 450, Burst 350, Emote 300
  Coins (earned only, never Robux). Each holds only its own kind. Pick a capsule on the left; the
  right shows every item it can give with its exact chance on this open, plus the tier table.
  A tier with no items of that kind (no Legendary or Mythic emotes) is removed and the rest are
  scaled up; the Lab shows it that way. The pity counters are shared by all four capsules; when
  a pity applies to a capsule without that tier, its best tier is guaranteed instead.
  - Server: `CapsuleOdds` v2 (`Boxes`, `EffectiveTiers`), per-capsule pools in
    `CapsuleService`, an unknown capsule id is refused (nothing charged), history records the
    capsule. Protocol v13 (`RequestOpenCapsule` carries the capsule id).
  - **Opening animation:** the capsule shakes and its lid pops off while the server answers,
    then a reel of 44 tiles scrolls (5.2 s, easing out) and stops on the result, which punches
    in with its rarity colour and NEW / +SHARDS. The server decides first; the reel only shows
    it. Fillers are independent draws from the shown odds and the 3 tiles on each side of the
    result are never rarer than it (no near-miss staging; tested). SKIP / CANCEL VIEW work at
    any time, Reduced motion shows the result at once, and closing the Lab mid-reel shows the
    result as a toast. MONETIZATION_COMPLIANCE.md updated.
- **Motion (UIKit `Enter` / `Show` / `Punch` / `Stagger`):** every menu (Settings, Abilities,
  Garage, Quests, Boards, Capsule Lab, Maps, Shop) pops in; Lab tabs slide; the hub card slides
  in from the left and the profile pill from the right when you come back to the hub; the
  MENU drawer and profile drawer drop in; the practice strip slides down; toasts rise in (and
  punch when replaced); each 3-2-1-GO number lands with a punch; checkpoint flashes punch;
  the results podium rises 3rd, 2nd, 1st. Entrances only: hiding is instant, so nothing
  lingers or eats a tap. Reduced motion turns all of it off.
- **Race entry (`RaceIntroController`, client only):** during Preparing every marble on the
  grid (players and bots) drops in from 26 studs up with a bounce, front row first, and a ring
  flashes where it lands; at the same time the camera swoops from a high shot of the grid down
  into the chase view (`CameraController:PlayIntro`, 2.2 s; free look cancels it). The real
  marbles never move (the server keeps them anchored until GO): each is hidden locally while a
  non-colliding copy falls into its exact place. Every drop lands inside Preparing and a
  failsafe re-shows each marble. Reduced motion turns it off.
- **Tests:** 749 offline checks pass, including 11 new motion checks and 9 new capsule checks. The boot smoke's
  event replay now really reaches the client handlers (before, proxy names dropped the child
  name, so the replay matched nothing) and runs a full round: Lobby → Intermission → Preparing
  → Countdown → Racing → Results → Lobby.
- **Not verified in a Roblox runtime:** how the reel, the drops and the camera swoop look and
  feel on the phone; TweenService on the welded marble copy; frame time during the drop-in
  with a full grid.

## 2026-11-26 — UI overhaul, part 2: a backdrop per map (v29, private)

- **`Shared/EnvironmentProfiles`**, keyed by map id. Each client builds the backdrop locally
  through `EnvironmentController`, which replaces DressingController. Every part is anchored,
  with no collision, queries, touch or shadow.
  - **Neon Foundry (cobalt dusk):** three layers of factory silhouettes (some with lit window
    bands), catwalks high over the course (High only), and the turbine as its signature.
    Hazard warning marks and gate insets stay at every level.
  - **Sky Carnival (peach daylight):** a ring island as its signature, floating islands,
    cumulus layers kept *below* the course (clear sky behind every landing), and bunting on
    poles beside the lane (High).
  - **Volcano Vault (smoky copper):** a stepped volcano with a glowing crater as its
    signature, basalt ridges, distant lava channels and smoke columns (High). The race
    surface is a neutral warm grey.
  - Lighting: the new map profiles plus an Atmosphere (sky colour and haze), now for
    **every** player (no longer gated). The server still starts on ClassicNight.
- **Hubs.**
  - Orbital Garage: assembly arms, and the Foundry turbine in view; its deck signage and MAPS
    pad come from prompt 06.
  - Balloon Terminal: balloons tethered above the practice drum, and a ticket canopy.
  - Basalt Inspection Deck: a vent field below the deck, and a warm shelter.
  - Each practice lane gets its own road colour, so the deck and the lane read as separate
    surfaces.
- **Road and edges** (local, colour/size only, no physics change):
  - Each map's floor becomes a visible midtone. The Foundry is cool blue (92, 110, 146),
    lighter than the cobalt marble.
  - Rail-top neon caps shrink from 1.3 × 0.3 studs to 0.28 × 0.14 studs: narrow guide
    lights, so the edges no longer outshine the road.
  - Foundry gate pillars are dark metal, with neon insets carrying the colour.
- **Scenery detail:**
  - Low: lighting, road, edges, hazard tells and the signature landmark only.
  - Standard: adds the middle layers, panel breaks and spines.
  - High: adds the near-course framing.
  - Changing detail, map or hub destroys the old folder before building the new one.
- Maps that don't exist (Tideworks … Pinball Metro) have no profile and stay off.
- **Results.**
  - Offline: 726 passing, including Environment.spec (29), which checks:
    - every map's profile and lighting;
    - the signature at every detail level;
    - backdrop clearance from the race line (≥ 150 studs; framing ≥ 18 studs above the
      lane);
    - road midtone and contrast with the marble, and narrow guide lights;
    - hub staging off the deck floor, and deterministic layouts.

    Boot smoke passes, with the client building the environments.
  - Backdrop parts per detail level:

    | Map | Low | Standard | High |
    | --- | --- | --- | --- |
    | Foundry | 428 | 716 | 734 |
    | Sky | 3 | 125 | 225 |
    | Volcano | 5 | 70 | 76 |

    (The Foundry's Low count is mostly hazard warning marks.)
  - Runtime: **pending.** Phone screenshots are needed for each map at Low and High.

## 2026-11-26 — UI overhaul, part 1: hub card, race strip, display settings (v28, private)

Source: docs/UI_OVERHAUL_HANDOFF.md (owner handoff). Nothing here has run in Roblox yet.

- **Hub card** (top right), replacing the old column. The same buttons and handlers are
  re-parented, so there is still one queue path. The card holds:
  - the hub name;
  - NEXT RACE with its countdown;
  - the course and queue line;
  - `[READY?][JOIN RACE | LEAVE QUEUE]`;
  - `[MAPS][SETTINGS][MENU]`.
- **MENU drawer**, closed by default: ABILITIES, GARAGE, QUESTS, TIME TRIAL, PARTY,
  LEADERBOARDS, CAPSULE LAB, SEASON, SHOP, plus the emote bar.
- **Profile pill** (LEVEL and COINS). It opens the profile drawer.
- **Next race shown once.** The MAPS pill no longer repeats it; the in-world board stays.
- **Practice.** Off the deck, the card steps aside for a strip with the hub's objective and
  EXIT PRACTICE, which sends the same Visit request Map Selection uses.
- **Race strip.** PLACE / TIME / CHECKPOINT in one bar at the top centre, with the progress
  line under it. The countdown names the course actually selected. Spectate buttons are now
  named PREV / NEXT.
- **Your marble** gets a thin local outline (a Highlight) so it never blends into the floor.
- **Settings → DISPLAY tab** (saved in the profile through the same RequestSettings path and
  sanitizer; old saves get defaults):
  - HUD size 85–125%;
  - panel opacity 75–100%;
  - HUD density (Standard / Compact);
  - UI accent (Follow map / Cyan / Amber / Violet / Neutral; only the primary accent changes,
    warnings keep their colours);
  - high contrast;
  - control layout (Default / Left-handed, which mirrors the stick and the action buttons);
  - scenery detail (applied in part 2);
  - the frame-time overlay, developers only. It is now off in the player view.

  RESET DISPLAY previews the defaults live with KEEP / UNDO, and closing Settings undoes the
  preview.
- **Development flag:** `GameConfig.UI.LegacyHud = true` brings the old HUD back.
- **Results.**
  - Offline: 686 passing, including UIOverhaul.spec (23). Boot smoke passes with the card
    layout: snapshots, destinations and render frames.
  - Runtime: **pending.** Phone screenshots are needed of the hub, practice, countdown, race,
    spectate and results, at HUD size 85% and 125%, Compact, left-handed and high contrast.

## 2026-11-26 — Fix: loading hang in v22–v26 (v27, private)

- **Owner report:** stuck on "Building the hub and race tracks...". The v26 loading screen
  showed the cause: *"Argument 1 missing or nil", ClientBootstrap line 768, while building
  the menus.*
- **Cause (my regression from prompt 03, v22).**
  - `Protocol.lua` got a second `Protocol.PlayerAttributes = {Hub, Features}` table, which
    replaced the original `{SpawnCount, LastSpawnReason}`.
  - On the phone, `player:GetAttributeChangedSignal(nil)` errored and loading stopped.
  - On the server, every marble spawn would also have failed (`SetAttribute(nil, ...)`).
  - So v22, v23, v24, v25 and v26 could not be played. v21 was fine.
- **Fix:** one `PlayerAttributes` table with all four keys.
- **Why the checks missed it:**
  - The offline specs never ran the two bootstrap scripts.
  - The first emulator I wrote accepted nil arguments.
- **New guards, all in the offline suite and CI (663 passing):**
  - **Boot smoke** (`tools/offline/boot_smoke.lua`): runs the server and client bootstrap
    main chunks end to end against proxy Roblox APIs that reject nil arguments the way Roblox
    does. It reproduces the exact v26 error on the old code.
    - Client: it then replays a lobby and an intermission snapshot with ballots, two
      destination results and three render frames, in Orbital Garage, Balloon Terminal, Basalt
      and the race zone.
    - Server: it casts a ballot, checks that a stale one is refused, picks Practice in
      Balloon Terminal, checks the practice and return spawns, and walks the round from
      Intermission to Preparing (the ballot box rolls over).
  - **ProtocolKeys.spec**: every `ATTR` / `BALL` / `REASONS` / `ZONES` / workspace-attribute
    key used in code exists, and no Protocol table is defined twice. Both checks fail on the
    old code.
  - **CI place check:** now compiles every script with the real Luau compiler.
- **Loading diagnostics kept:**
  - the loading screen shows elapsed seconds and the current stage;
  - a server start-up error (`TC_ServerError`) appears on screen;
  - a client script error while loading appears on screen.

## 2026-11-26 — Prompts 05 + 06: Neon Foundry visual language, Orbital Garage deck (v24, private)

- **All client-local and gated (NewHubs).** `Shared/Dressing` (pure specs) and
  `DressingController` build the parts on the owner's client only.
  - Nothing replicates, collides, is raycast, is touched or casts shadows.
  - Race lines, checkpoints, physics and other players' views are unchanged.
  - Turning the gate off removes every part and restores every restyled part exactly.
- **Neon Foundry (05).**
  - **Rolling surface:** the broad floor is recoloured cool blue (80, 118, 170). This is
    colour only: friction and elasticity stay the server's, and it is lighter than the cobalt
    marble so the marble keeps contrast.
  - **Structure:**
    - dark metal panel breaks every 24 studs;
    - dark-navy spine supports with cross braces every 72 studs, each shortened so it never
      pierces a lower switchback;
    - a distant static turbine, more than 300 studs from the route.
  - **Hazards and gates:**
    - amber and ink warning blocks on both edges around every hazard;
    - checkpoint gate pillars restyled as dark metal, with thin neon insets carrying the
      colour (violet checkpoints, cyan start, mint finish) so emission sits on small surfaces.
  - The cobalt marble with its coral and gold bands is unchanged. The existing cyan lane arrows
    are kept.
  - Low graphics drops the detail parts: panel breaks, spines, turbine blades. In total there
    are 675 local parts, 206 of them detail.
- **Orbital Garage deck (06).**
  - **Look:** a crisp central violet ring, and cyan edge lights around the rim (none across the
    chute).
  - **Signs and stations:**
    - an OVERLOOK window on the rim facing the Neon Foundry;
    - a PRACTICE CHUTE arch over the entrance;
    - a MAPS kiosk and selector pad beside the spawn ring (rolling onto it opens Map Selection);
    - a RACE DEPARTURES sign with a painted lane.
  - Navigation panels are static text, so they are readable on Low.
  - **Unchanged:** the GARAGE, QUESTS, PARTY and TIME TRIAL buttons. The MAPS button is still
    the direct mobile route. Race triggers stay blocked inside hubs: hub progress returns before
    any checkpoint logic (checked in the spec).
- **Results.**
  - Offline: 659 passing, including 21 new in Dressing.spec covering counts, sizes, piercing,
    turbine clearance, marble contrast, no large neon, a clear chute mouth, the pad position,
    the overlook direction, the gate, collision-off and the restore path.
  - Static: luau_check and place assembly (139 instances, 125 scripts).
  - Runtime: **pending.**
- **Owner capture** (prompt 05 asks for it): from the normal camera, on Low and on High (Settings
  → Graphics), take screenshots of:
  - a checkpoint gate;
  - the long first descent;
  - the bumper or sweeper approach;
  - the banked drop.

  Also repeat practice → hub → practice a few times and confirm the camera and steering stay
  normal.

## 2026-11-26 — Prompts 04 + 07: a hub per map, Sky Carnival slice behind a gate (v23, private)

- **Two new hubs, built from `ThemedHubBuilder`**, each with its own silhouette, materials and
  landmark:
  - **Balloon Terminal** (Sky Carnival): an octagonal canvas deck in cream and blue, with a
    tethered balloon, striped awnings and clouds.
  - **Basalt Inspection Deck** (Volcano Vault): a hexagonal basalt deck, with a furnace window,
    a chimney and amber instrument panels.
  - Both share the Garage's contract: spawn ring, next-race board, rim open to the practice
    lane. Each also has a MAPS kiosk and a selector pad next to the spawn ring (rolling onto
    the pad opens Map Selection), a RACE DEPARTURES sign with a painted lane, and a PRACTICE
    arch.
  - Each sits 120 studs below and 320 behind its course's start, mirroring the Garage, so its
    map is in view.
- **Practice lanes teach the map's skill.**
  - Balloon: one wide drum (14 studs, a softer kick than the course's), roomy rails, and a
    painted landing target. The target's spot is an estimate until someone plays it.
  - Basalt: one slow demonstration piston (a 4.6 s cycle; the course's is 3.2 s) and a BRAKE
    straight before a short drop.
  - Hazards in a hub run on your client from a fixed seed, the same model as on the course.
- **Lifecycle.**
  - The hub you choose is yours alone. Lighting changes only on your client and only in the
    zone you're in; every profile sets every field, so leaving a zone fully undoes it. A missing
    profile falls back to the night look.
  - Racers from any hub share one queue and one race, and each returns to the hub they chose. If
    that hub failed to load, they return to Orbital Garage.
- **Gate (`NewHubs`).**
  - On live servers only the experience's creator account sees the new hubs and the per-map
    lighting. Everyone else keeps Orbital Garage and the night lighting, unchanged.
  - Studio turns the gate on for everyone. The three race maps stay in rotation for everyone.
  - Sky Carnival's own route is unchanged here; prompt 08's route refinements are a separate
    milestone.
- **Compared with the baseline** (offline counts): +443 built parts (5,995 → 6,438, +7.4%),
  136 place instances, 122 scripts. Frame time, memory and load time on the phone: **pending**.
  Read them from the overlay in Orbital Garage, then in Balloon Terminal.
- **Results.** Offline: 638 passing, including 41 new in HubLifecycle.spec. It covers:
  - every hub validating;
  - placement clearances and distinct silhouettes and landmarks;
  - practice obstacles and the gate on and off;
  - card states and the two-player lifecycle (different hubs, one race, back to each hub);
  - the failed-hub fallback, queue continuity on leave, a missing practice spawn and a missing
    profile.

  Runtime: **pending**.
- **Phone test, on your account** (the gate is on for you):
  1. MAPS → Sky Carnival → VISIT HUB: you land on the octagonal deck with the balloon, and the
     sky turns to day.
  2. Roll onto the pink pad next to the MAPS kiosk: Map Selection opens.
  3. PRACTICE: you start on the bounce lane. Hit the drum and land near the rings.
  4. JOIN RACE: you race, then come back to Balloon Terminal.
  5. Visit Volcano's hub: piston lane, BRAKE sign.
  6. Visit Orbital Garage: the night lighting returns.
- **Two clients.** A friend, or a second account without the gate, stays in Orbital Garage
  with night lighting. Both join one race, and each returns to their own hub.

## 2026-11-26 — Prompt 03: Map Selection, ballots, personal destinations (v22, private)

- **MAPS button** (top centre in the hub; it also shows the map leading the vote) opens **Map
  Selection**. There is one card per map the server built.
  - Each card shows: name, difficulty, skill, a one-line obstacle description, which hub it
    belongs to, and a palette swatch. There are no preview images until real captures exist.
  - **VISIT HUB** goes to that map's hub. This is your own choice and changes nothing for
    anyone else.
  - **PRACTICE** starts you on that hub's practice lane.
  - **VOTE NEXT RACE** casts your ballot for the next race.
  - Disabled states say why: YOU'RE HERE, AFTER RACE, NOT IN ROTATION, hub still in testing.
- **One shared race queue**, unchanged. Ballots (`BallotRules`) replace B1's 8-second vote:
  - you can vote or change your vote at any time until the grid forms, including mid-race for
    the next one, and solo too (no 2-player minimum);
  - the server counts one ballot per connected *and queued* human, and only for maps that
    built;
  - stale requests (a race that was already decided) and duplicate or out-of-order requests
    (seq) are ignored;
  - a tie goes to the first tied map in rotation order from the rotation pick. No ballots
    means rotation.
  - A leaver's ballot is dropped; a reconnecting player votes again. If the winning map
    cannot be activated, the race runs on Neon Foundry.
- **Per-player hub** (`HubService`, `HubRules`; attribute `TC_Hub`).
  - Spawns, falls, the practice loop and the end of every race all send you to *your* hub. A
    hub that is missing falls back to Orbital Garage.
  - A destination picked while you are on the grid or racing becomes your return hub, so the
    race is not disturbed. Destination changes are throttled to one per 1.5 s.
  - Picking a destination during a Time Trial ends the trial.
- Protocol v12: `RequestBallot`, `RequestDestination`, `DestinationResult`; the snapshot
  `ballot` field replaces `mapVote`. Bots never vote.
- **Results.**
  - Offline: 597 passing, including 35 new in MapSelection.spec covering solo, two clients
    voting simultaneously, change, duplicate, stale, leave, reconnect, a dropped map,
    throttling, return-hub fallback and card states.
  - Static: luau_check and place assembly (134 instances, 120 scripts).
  - Runtime: **pending**.
- **Phone test** (the owner, no Studio):
  1. Tap MAPS: three cards appear.
  2. VOTE Volcano, JOIN RACE: the strip shows "(yours)"; the race runs on Volcano Vault.
  3. During that race, open MAPS from results: the card says AFTER RACE.
  4. Tap PRACTICE: you start at the top of the practice chute.
  5. Tap VISIT HUB on the Foundry card: it says YOU'RE HERE.
- **Two clients** (optional, a second device): each votes a different map at the same moment;
  both counts show, and the tie goes to rotation order. One leaves mid-vote: their count
  disappears.
- **Studio** (if ever used): Test → Start Server with 2 players; the same steps as above, with
  the Output showing `[Round] ballots:` when VerboseLogging is on.

## 2026-11-26 — Prompt 02: map + hub registry (v21, private)

- **`MapRegistry` (Shared).**
  - Three maps (Neon Foundry, Sky Carnival, Volcano Vault) and one hub (Orbital Garage).
  - Each map has: id, track, hub, builder name, visual profile, status, and client card meta
    (name, difficulty, skill, one-line blurb, preview, swatch).
  - Ids and rotation order are the B1 ones, so best times, ghosts and boards stay compatible.
  - `ValidateStatic` catches duplicate ids, unknown tracks or hubs, missing builders, gates
    and default.
- **`MapLoader` (server).**
  - Checks each course: checkpoints reachable in order, finite spawn/grid/respawn transforms
    above the kill height.
  - Checks each hub: spawns on the deck, practice entry reachable, return point present.
  - `Decide`: a failing non-default map is dropped from rotation and named in
    `TC_CourseError`. The Foundry is always kept.
- **`TrainingTrackService` builds through the registry.** It builds in a `pcall` per map and
  hub and publishes `TC_MapsEnabled` / `TC_HubsEnabled`. Hub layout, kill height and spawn ring
  are keyed by hub id, and calls without a hub id get Orbital Garage exactly as before.
- **`VisualProfiles`.** The server applies the "NeonFoundry" profile: the same night values as
  before, now as data. Profiles for Sky, Volcano and hubs are ready for prompt 04.
- **`FeatureGates` + `GameConfig.Features`.**
  - Gated race maps join rotation only in Studio.
  - Gated hubs (prompt 04) are offered per player, only to the experience's creator account on
    live.
- **Camera regression fixed** (from B1, v16). The chase camera again ignores each map's rails,
  decor, hazards, gates and features. This is the only intended behaviour change.
- **Results.**
  - Offline: 562 passing, including 36 new in MapRegistry.spec.
  - Static: luau_check and place assembly (129 instances, 115 scripts).
  - Runtime: pending. On the phone, check that the Foundry race plays as before and that the
    camera no longer pulls in when a rail or hazard is between it and the marble.

## 2026-11-26 — Prompt 01: baseline audit (shipped inside v21)

- Full write-up: docs/AUDIT_BASELINE.md. It covers:
  - the flow trace, with the file that owns each step;
  - hardcoded single-hub references;
  - the registry seam;
  - offline part counts (5,995 built parts in total);
  - the plan for 02.
- **Only code change.** The phone overlay now shows the client instance count (`inst`),
  `respawn` (seconds to control the next marble) and the server instance count, so a screenshot
  carries the whole baseline.
- The promo art is stored under docs/promo/concept. It is AI concept art, not screenshots.
  Uploading it is the owner's action.
- **Runtime baseline is pending** (owner, phone): hub idle, Foundry grid → mid race, and one
  deliberate fall. Read FPS, p95, mem, inst and respawn from the overlay.

## 2026-11-25 — Phase D: optional shop (off), receipts, anti-cheat, launch docs

- **Off as shipped:** `PLACEHOLDER_IDS.lua` gains `Products` / `GamePasses` (all nil) and
  `ENABLE_PAID_CAPSULES = false`. There is no paid random code path.
- **Optional SHOP** (MORE → SHOP, lobby only): 7 direct cosmetics, Founder's Style Pack (Game
  Pass: trail, 2 emotes, Founder tag), Season 1 premium lane (season-keyed `SeasonPremium:S1`,
  3 looks at season levels 10/20/30, only during Season 1). Prices only from Roblox product info
  (client-side); "Not on sale yet" / "Price unavailable" otherwise; PromptProductPurchaseFinished
  never grants. Exclusives never appear in capsules or the Shard Shop.
- **ProductService:** the one `ProcessReceipt`; grant + PurchaseId journal (last 200) in one
  mutation; PurchaseGranted only after `SaveNow` succeeds; NotProcessedYet for a missing player,
  loading/unsaveable profile, unknown product or failed save. Game Pass ownership re-verified with
  `UserOwnsGamePassAsync`. PolicyService read per session, fail-closed.
- **AntiCheatService:** listens to every client→server remote (malformed args, floods > 3× the
  allowed rate in 5 s), movement rejections, checkpoint rejections, capsule stale-odds refusals,
  receipt anomalies; decaying scores (60 s half-life), one warning + `TC_Suspicion` attribute per
  threshold, never a ban.
- Profile **v5** (purchases); protocol v11. Docs: OWNER_SETUP_CHECKLIST, MONETIZATION_COMPLIANCE,
  GAME_DESIGN, BALANCING_CONFIG, docs/LAUNCH_KIT (listing, 3 thumbnail briefs, 10 storyboards,
  live-ops calendar), TEST_PLAN §15 + non-programmer checklist + bug template.
- Offline: DCommerce.spec (26). The UI guards now say: Robux text and MarketplaceService only in
  the optional shop files.

### Launch-risk report (honest)
| Risk | Status | What closes it |
| --- | --- | --- |
| B1–D never run in a Roblox runtime | **open** | owner phone playtests (ANDROID_PLAYTEST) |
| New worlds' real finish times / fairness | **open** (models say 49–64 s clean runs; pack wants 90–150 s) | play each world, report times; lengthen if short |
| 2-player features (map vote, party, frost/magnet/decoy, weekly wins) | **untested** | two-account session |
| Live DataStores: ghosts, leaderboards, receipts | **untested** (Studio mock only offline) | live private-server checks |
| Performance with 16 racers, 3 worlds built (~5,600 parts), 15-min soak | **unmeasured** | stats overlay on the phone; record before raising server size |
| Free capsules vs current Roblox policy / local law | **owner review** | OWNER_SETUP_CHECKLIST B |
| Content maturity questionnaire | **owner** | Creator Dashboard |
| Any real purchase | **not enabled**; untested | OWNER_SETUP_CHECKLIST C |

### Owner action list
1. Play v20 on the phone through ANDROID_PLAYTEST (B1 → D) and report issues.
2. One two-account session (map vote, party, rival abilities, leaderboards).
3. Decide whether you want the optional shop at all; if yes, create products and send ids.
4. Before going public: questionnaire, policy/legal look at free capsules, thumbnails from real
   footage, server size from measured numbers, then switch to Public yourself.

## 2026-11-25 — Phase C: free capsules, Shard Shop, free season (earned only)

- **CapsuleOdds** (one pure module for the server roll AND the odds on screen): base 55 / 30 / 11 /
  3.5 / 0.5; after 14 opens without Epic+ the next is Epic 85 / Legendary 13 / Mythic 2 (the 15th
  is always Epic+); after 59 without Legendary+ the next is Legendary 95 / Mythic 5 (the 60th is
  always Legendary+); Legendary pity wins; no Mythic guarantee. Uniform item inside the tier
  (owned included → Shards). Offline: 100,000 base draws observed Common 55.186%, Rare 29.924%,
  Epic 10.904%, Legendary 3.474%, Mythic 0.512% (tolerance check passes; the pity-mixed long run
  is deliberately not claimed to equal the base table); pity branches 5k draws each; 20k
  sequential opens never exceed 14 / 59 misses; boundaries 13/14 and 58/59 exact.
- **Free capsule** = 600 earned Coins. One profile mutation: request id unused (a retry returns
  the stored result, no second charge), the client's odds snapshot (version + both counters)
  matches the server's or it is refused, Coins checked, debit, server Random per accepted open,
  pity update, marble or duplicate Shards (5 / 20 / 65 / 200 / 600), last-20 history. Paused with
  a clear message when saving is unavailable.
- **Shard Shop**: pick any catalog item you don't own; 60 / 180 / 600 / 1,900 / 6,000 Shards
  by rarity, debit + grant together. Shards are earned only.
- **Free season**: Season 1 "Launch Lap" configured 23 Nov – 21 Dec 2026 (UTC; owner-editable in
  SeasonConfig), 30 levels × 300 season XP from race XP and quest claims, free track (cosmetics
  every 5 levels, Coins / Shards between), claims per season; rollover resets season XP/claims
  only. No premium lane.
- **CAPSULE LAB** (MORE menu): CAPSULE (full tier + every-item odds, "Epic+ within N /
  Legendary+ within N", duplicate terms, Coins, last 20, 1.5 s reveal with SKIP, instant with
  reduced motion, no reel), SHARD SHOP, SEASON. Profile **v4**; protocol v10.
- The A5 "no capsule / season" UI guard now checks the earned-only rule: no buy / Robux /
  purchase / premium actions or prompts.
- Offline: CCapsules.spec (36). Policy note for D: these random rewards are free (earned Coins
  only); paid random items stay OFF.

## 2026-11-25 — Phase B3: garage, cosmetics, quests, leaderboards, telemetry

- **Catalog** (stable slug ids): 35 marbles (12 Common / 10 Rare / 7 Epic / 4 Legendary / 2 Mythic),
  12 trails, 8 finish bursts, 8 preset-text emotes. Looks are procedural from native materials:
  the BallRoot keeps its size, physics and collision; extra shells are massless, non-colliding
  welded parts (MarbleLook). Trails are server Trails, switched off locally on Low graphics /
  reduced motion. Bursts replace the finish confetti per player.
- **Inventory** (CosmeticService — not "CollectionService", which is a Roblox service): owned /
  equipped / favorites in profile **v3**; equip only owned items of the right kind; 3 emote slots
  (swap, never duplicate); looks rebuilt in place. Starters: Cobalt, Dust, Confetti, GG / Nice
  Save / Oops. **Level rewards** every 5 levels (10 items up to level 50), granted once.
  Everything else says "Free Coin capsules & Shard Shop (Phase C)" — no buy button, no Robux.
- **Quests**: 3 daily (picked from 7, same for everyone each UTC day) + 4 weekly (Monday 00:00
  UTC); progress from server events only; CLAIM = flag + Coins/XP in one profile mutation
  (daily 60 Coins + 100 XP, weekly 250 + 400). Bot practice counts for the first 3 bot races a
  day (shown in the panel). No streaks.
- **Leaderboards**: OrderedDataStores, humans only. Best race time per world | layout |
  variation (written on a server-verified PB, faster value kept); weekly wins (races with 2+
  humans). Budget-checked writes, 60 s read cache, display names, "friends here" from their
  profiles, your best. Studio mock mode says boards need the live game.
- **Telemetry**: TelemetryService wraps Roblox AnalyticsService (onboarding funnel Title → first
  race → first finish; race start/finish/DNF, ability used, quest claim, item granted);
  pcall-guarded, off in Studio.
- **Hub column**: [ABILITIES][GARAGE] / [QUESTS][MORE → LEADERBOARDS, SETTINGS] / [TIME TRIAL]
  [PARTY] / emotes. New modals GARAGE (tabs, filters, 3D preview, equip, favorite), QUESTS, BOARDS.
- Protocol v9. Offline: B3Progression.spec (35). Not testable here: OrderedDataStore boards,
  AnalyticsService, the garage preview on a phone.

## 2026-11-25 — Phase B2: nine play-earned abilities

- **Frost Wake** (32 s): icy 10-stud lane 24 studs behind you for 2.2 s; a rival crossing it (server
  positions) steers 25% less for 1.2 s (Shield blocks). **Magnet** (30 s): 3 pulls over 1.5 s on
  rivals within 10 studs, ≤ 9 studs/s in total (Shield blocks; no loose pickups exist in the game,
  so it only pulls rivals). **Phase** (38 s): 1.5 s through bumper posts, sweeper arms, hammer
  heads (owner-local; floor/walls/checkpoints unchanged; bots identical). **Grapple Spark** (30 s):
  server raycast to the nearest grapple ring ahead within 24 studs and before the next checkpoint
  (rings generated every 150 studs on every world); ≤ 20 studs/s zip; no ring → no cooldown spent.
  **Bounce Burst** (22 s): next landing or hit within 2 s adds one 18 studs/s bounce.
  **Gravity Glide** (35 s): −35% gravity + 1.2× steering for 2.5 s (can't exceed gravity).
  **Reverse Jet** (28 s): 16 studs/s backward hop. **Decoy** (40 s): server hologram labelled DECOY
  rolls beside you for 3 s; anchored, no collision/query/touch, never a racer.
  **Anchor** (30 s): 70% of knockback absorbed (kicks, impulses, marble bumps), steadier steering.
- Effects: EffectState.statuses to the owner's motor (shared module: bots behave the same).
- Earned only: level 3/6/10 unlocks a tier for free, or earned Coins 800/1200/1600 earlier
  (RequestUnlockAbility; debit checked inside the same profile mutation). Profile schema **v2**
  (ownedAbilityIds). No Robux anywhere.
- ABILITIES menu lists all twelve; locked ones can be **TRIED** in the hub (practice set used only
  on the platform / practice chute, never touches anyone); races always use the owned loadout.
- Protocol v8. Offline: B2Abilities.spec (30). Not testable here: 2-client interactions
  (frost/magnet/decoy vs real rivals), feel of each effect on a phone.

## 2026-11-25 — Phase B1: Sky Carnival, Volcano Vault, map vote, Time Trial, Party Race

Owner: "proceed to the last phases, re-check if everything from the A phases is in order, check
the references and then proceed with BCD if everything corresponds".

**A re-check against Build Pack v3** (A1–A6 prompts, MASTER_REFERENCE_v3, ADR): every A tuning
value matches the pack (accel 35, lateral 22, terminal 80, air 40%, brake 0.65, deadzone 0.12;
15/3/180/12 s round timers; Boost 20 s/+30%/1.6 s, Shield 28 s/2.5 s, Pulse 26 s/12 studs/18;
trick +15%/1.2 s; slipstream 12 studs/1.5 s/+12%; charge 1.5 s/3 s lockout; gate tiers; bot skills
0.8/1.0/1.2; A5 pay table; A6 vote 20 s / emotes 5 s) and is pinned by specs. One deliberate
difference: the owner's READY vote can start a full race early (A2 asked for a fixed timer; owner
request wins). Still open from A: real race times (the pack wants 90–150 s), 2-player tests.
**References re-checked** (official docs, 2026-11-25): ProcessReceipt is still the receipt API
(no BindReceiptHandler), paid-random odds rules, PolicyService fields, GetProductInfoAsync for
regional prices, party/invite APIs, Roblox AnalyticsService. The pack's service names
`CollectionService` / `AnalyticsService` clash with built-in Roblox services → ours are
CosmeticService / TelemetryService (docs/PHASE_BCD_PLAN.md).

**B1 built:**
- **Sky Carnival** (14 modules, 2530 studs) and **Volcano Vault** (14 modules, 2300 studs), each
  with 8 checkpoints, 16 grid slots, a trick ramp, 4 Chaos Gates, 3 hazard variations, own
  colours/materials. New looks on the proven hazard kinds (same contact model, bots understand
  them): balloon bumpers, ring carousel, wind lanes (open air), bouncy drum, pinball flipper
  (Sky); geyser vents, pistons, rockfall (boulders drop while the bumper warns), crumbling basalt,
  magma conveyor, stone spiral, lava sheet below (falling = respawn) (Volcano). Both pass the
  same TrackValidator as the Foundry for all 3 seeds; worlds ≥ 200 studs apart, ≥ 150 from the hub.
- All three worlds built once (pooled, ~5,600 parts total); `SetActiveWorld` switches the Race zone
  at Preparing; hazards, bots, micro-skills and Chaos Gates rebind; clients follow `worldId`.
- **Map vote**: first 8 s of Intermission when ≥ 2 humans are queued; one vote each; tie → first in
  rotation from the candidate; no votes / solo → rotation Foundry → Sky → Volcano.
- **Time Trial** (lobby button): solo run on the current world for anyone not in the race; 3 s
  frozen start past the gate; ghost marble (never touches racers); server checkpoints/finish;
  PB per world|layout|variation|TimeTrial; no Coins/XP; PB ghost = server-recorded positions (5 Hz)
  stored in DataStore TumbleGhosts_v1, replayed as a labelled non-colliding "PB GHOST". Ends with a
  reason if the course changes, after 180 s, or on JOIN RACE.
- **Party Race**: members of one Roblox party in this server (Player.PartyId, max 4) start on
  neighbouring slots; PARTY card + INVITE FRIENDS (native prompt when allowed).
- Protocol v7: RequestMapVote, RequestTimeTrial, TimeTrialState, GhostPath; snapshot worldId,
  nextWorldId, mapVote, party.
- Offline: Worlds.spec (31) + B1Rules.spec (27). Not testable here: real traversal of the new
  worlds, 2-client map vote, party (needs real Roblox parties), ghost DataStore.

## 2026-11-25 — Hub rework (owner feedback on v14)

Owner, two hub screenshots: "the buttons are all over the screen … I cannot move properly, the ball
is trying to not go in the middle and not obeying commands, just going left or right".

- **Movement cause (code reading):** on the open platform the client still steered in the Practice
  Chute's route frame. The chute loops back to the hub, so the nearest route point (and the
  "forward" direction) jumped around, and the lateral auto-align damped any motion not along the
  chute → the marble slid sideways and refused the centre.
- **Fix — free roam on the platform:** when the marble is on the round platform (Hub zone,
  ≤ radius + 1 from the centre, within 12 studs of the floor height) the stick moves it relative to
  the **camera** (up = away from the camera), with no auto-align: `MarbleMotorController` free-roam
  branch pushes the planar velocity toward stick × 30 studs/s, response 3/s, capped at 40 studs/s²
  (`PhysicsConfig.Movement.FreeRoam*`). Brake unchanged. The camera stops following the chute there:
  it keeps the player's heading, sits flat, and a drag / right stick turns it **for good** (no
  ease-back). Rolling off onto the chute or into the race returns to the normal track steering and
  camera. Server is untouched (free roam is client steering only; the server audit still applies).
- **Lobby layout:** one compact right column, top to bottom: status card (what's happening + the
  countdown, e.g. "NEXT RACE 0:12 / Waiting for players (1/16)"), READY + SIT OUT / JOIN RACE side by side,
  profile chip (level, XP, Coins, save line), LOADOUT + SETTINGS, emote row. The race HUD layer is no
  longer shown in the lobby (its status text sat on top of the 3D board). Touch CAM and LIST buttons
  are hidden in the lobby (they collided with the emote row; they come back on the grid/race).
- **Name tags:** your own name is no longer drawn over your own marble (others still see it); the
  podium name tags are sized in studs, so they shrink with distance instead of covering the screen.
- Offline: new `HubFreeRoam.spec` (9) drives the real CameraController and the real shared motor:
  heading holds when progress jumps, a 90° drag stays, steering forward = view, the camera returns to
  the track off the platform, stick up/right push along the view/right, diagonals capped, no
  sideways pull-back, track steering unchanged.

## 2026-11-25 — A6 merged onto the phone build

Three-way merge (base = A5 upload). One conflict (`GameConfig.Debug`: kept the phone stats box on
and the hitch threshold, added A6's `SoakMinutes`). A6's BotService change (bumper kick × the
Chaos Vote multiplier) merged cleanly into our fixed bot loop. Checked: A6's new server code has no
start-up waits; every new remote is created from RoundProtocol; the vote panel (top centre, during
races), emote bar (right column) and our READY button (lobby, intermission) do not overlap; the
hub podium marbles are decor, not in the marbles folder.

## 2026-11-25 — A5 merged onto the phone build

Three-way merge (base = A4 upload). Conflicts and how they were resolved:
- `RoundProtocol` / `RoundService` / TestRunner / offline runner / TEST_PLAN: kept both sides
  (RequestReady + A5's RequestSettings, ReportActive, ProfileState, RewardNotice, Dev remotes).
- `AbilitySecurity.spec`: A5's ranged-number rule inside our Selene-clean single condition.
- `MatchUIController`: A5 rebuilt it as the lobby/spectate layer (results moved to
  `ResultsController`, which also closes on PLAY AGAIN / SIT OUT — our dismiss code dropped). Our
  changes re-applied on A5's layout: queue button names its action (A5 had brought back the
  IN NEXT RACE / SITTING OUT state label that confused the owner on 2026-11-23), instant tap
  feedback, READY button on the same row left of it, "Waiting for players (n/16)" on the board.
- `AbilityController`: our phone override that moved the hub loadout panel to the upper left was
  removed — A5 moved it to the right column, clear of the stick.
- Results: PLAY AGAIN always says PLAY AGAIN; DNF on the podium shows the checkpoint reached
  (`DNF CP 3/8`) so a playtest shows how far bots got.
Found while merging: the client waited for Studio-only remotes with
`spec.StudioOnly and FindFirstChild(name) or WaitForChild(name, 5)` — when the remote is absent
(every live server) `and/or` falls through to a 5 s wait each: 10 s of extra loading on the phone.
Now an explicit if. luau_check: config helper functions (ProgressionConfig.LevelForXp) are
recognised; `RaceConfig.Bots.FixedCount` (set by the Studio dev panel) is declared.

## 2026-11-25 — A4 merged onto the phone build, plus two owner requests

Three-way merge (base = A3 upload, ours = this repo, theirs = A4 upload). A4 moved
`MarbleMotorController` to `ReplicatedStorage/Shared` (bots run it too); we had not changed it, so
the move was taken as is. Two conflicts, both resolved keeping both sides:
- `RoundService` GO: humans get a fresh free marble (our A2 playtest fix), bots use A4's release;
  checkpoint records still begin first.
- stats box: three lines — client (FPS, p95, worst frame, memory, ping), server (A4 PerfService
  attributes), hitches. The phone ABILITIES panel moved down to y 84 to clear it.
A4 still had the A3 start-up wait in `MicroSkillService` (our fix kept) and added two more
unbounded waits on the marbles folder (`BotService`, `PerfService`) — caught by the new luau_check
rule; both now read the folder MarbleCharacterService.new creates.

**Owner request 1 — free look** (not in the A4 upload). `FreeLookController` + `CameraController`
orbit offsets: hold the right mouse button and move, drag a finger anywhere outside the
steering-stick area (lower left) and off the buttons, or use the gamepad right stick. Yaw any
amount, total pitch −10°..75°. While looking, the view stays; 1.5 s after the last look input it
eases back behind the marble; a respawn resets it. Display only: the motor never reads the camera
(steering follows the track). Offline specs drive the real CameraController against a fake camera
(11 checks, mutation-tested: wrong yaw sign and no return delay both fail).

**Owner request 2 — READY vote** (not in the A4 upload). Server-judged, new remote
`RequestReady(boolean)` (schema-checked, rate limited). The race is full at min(grid slots,
server size) queued players — 16 on the Foundry — so nobody else can join. Until then the
intermission timer runs and the HUD + hub board say "Waiting for players (n/16)". When full, a
READY button appears under SIT OUT; once every queued player is READY the intermission ends at
once (Preparing → 3-2-1 as usual). Votes reset every intermission and when a player leaves or sits
out. Bots do not count as players. `RaceConfig.Ready.CapacityOverride` (0 = off) exists only to
make a private test build where fewer players count as full. 14 pure specs (rules + payloads).

## 2026-11-25 — A3 merged onto the phone build

Three-way merge (base = owner's A2 upload, ours = this repo, theirs = A3 upload): **no conflicts**.
Everything kept: TouchStarted → touch layout, CurrentCamera wait, chord-smoothed camera/steering,
stats box + hitch log, GO = fresh free marble, SIT OUT / JOIN RACE button, closable results, LIST.
- Checked by reading: A3's spawn hooks (AbilityService cancels effects, MicroSkillService resets on
  `MarbleSpawned`) are harmless with the GO respawn; abilities require an unanchored race marble.
- Touch layout checked in reference units: A3's ability buttons (above BRAKE), TRICK (left of
  RESET), CAM and LIST do not overlap.
- One phone change: the hub ABILITIES panel moves from the bottom-left corner (where the stick is
  grabbed, also in the practice chute) to the upper left on touch.
- **Start-up deadlock found on the first phone run** (see test ledger, 2026-11-25) and fixed.
- `tools/luau_check.py`: config check now reads balanced tables (a one-line `X.Owned = { ... }`
  swallowed the sections after it and reported 6 false errors in AbilityConfig users);
  mutation-tested (bad section and bad key still reported).
- Place expectations: +10 scripts (44 total); `RequestTrick` (created from RoundProtocol.Remotes by
  RoundService) and `Features` (course folder built by TrainingTrackBuilder) added as runtime names.

## 2026-11-23 — A2 merged onto the phone build

A2 (written 2026-11-21 against the original A1 source) was three-way merged with the A1 phone
changes made since (base = original A1 upload). Clean merge except four regions in
`ClientBootstrap` and two in `PrototypeHUDController`, resolved by keeping both sides:
- kept from the phone build: TouchStarted → touch layout; wait for `CurrentCamera`; chord-smoothed
  camera heading and steering frame (`RouteTracker.SmoothHorizontalTangentAtS`; the steering frame
  now uses the current zone's route — hub chute or race course); stats overlay + hitch log (hitch
  label is now `@<zone>/<piece>`).
- kept from A2: zones, spectating, stuck hint, board updates, round/race UI, everything server-side.
- one small addition for phones: a **LIST** touch button (above RESET) toggles A2's standings list,
  which otherwise needs Tab / D-pad up.
- `tests/place_expectations.json` updated for A2's 34 scripts; every new runtime-created name
  (`RoundSnapshot`, `CheckpointFeedback`, `FinishNotice`, `Gates`, `StartGate`, `OrbitalGarage`,
  `PracticeChute`, `TrainingCourse`, `Board`, `NextRaceBoard`, `BoardMain`, `BoardSub`) was checked
  to be created by server code before being whitelisted.

## 2026-11-23 — mobile playtest pipeline (no Studio, A1)

Goal: play A1 on an Android phone without installing Studio or tools on the PC.

**Added (no gameplay changes):**
- GitHub Actions **Build** workflow: Luau static checks → the A1 pure specs (this harness, Lua 5.3)
  → Selene lint → `rojo build` (.rbxl + .rbxlx) → Lune verification of the built place → artifact.
- GitHub Actions **Deploy** workflow (manual): Open Cloud publish to the owner's existing
  experience, polls the operation until Roblox confirms, refuses PUBLIC experiences unless
  `allow_public` is ticked. Secrets only in GitHub (`ROBLOX_API_KEY`; IDs as variables).
- `tools/luau_check.py` — offline Luau parser + scope checker (unknown/accidental globals, unused
  locals, `Module.field` and `XConfig.Section.Key` references). Clean on all 23 scripts;
  mutation-tested on this code (3 injected typos + 1 unused local all reported).
- `tests/verify_place.py` / `.luau` — built place has every expected instance/class/property and
  every `WaitForChild`/`FindFirstChild` target exists in the place or is created at runtime.
- `scripts/publish.py` + `tests/test_publish.py` (10 scenarios against a fake Open Cloud).
- Docs: `docs/SETUP.md`, `docs/ANDROID_PLAYTEST.md`.

**Two small client changes (mobile hardening):**
1. `InputController`: any `TouchStarted` switches the device to Touch. Before, touch controls only
   appeared if `UserInputService.PreferredInput` reported Touch; a misreport (possible in the Web
   Play beta) would have left a phone with no stick.
2. `ClientBootstrap`: waits for `workspace.CurrentCamera` before creating TouchControls/HUD
   (both read it in their constructors).

**Review:** all 23 scripts read in full. No runtime errors found by inspection; the risks listed
below ("Known issues") still stand. A1 scope is unchanged: no checkpoints beyond the two run
marks, no abilities, no jump — falls and RESET return to the start pad by design.

## Build environment (inspected 2026-11-19 / 2026-11-21)
| Tool | Available? | Notes |
|---|---|---|
| Roblox Studio | **No** | Linux container: no Play Solo, no multi-client Test, no profiler. |
| Rojo | **In CI** | Rojo 7.7.1 in GitHub Actions builds the published place (local container still has none). |
| Luau / selene | **Selene in CI** | Selene 0.32 + Lune 0.10.5 run in GitHub Actions; locally `tools/luau_check.py` (parser + scope/reference checks). |
| Lua 5.3 (`texlua`) | Yes | Syntax checks + pure-module tests with a Roblox datatype shim. |
| Python 3 | Yes | Place builder + XML validation. |

## Decisions
| ID | Decision |
|---|---|
| ADR-02 authority | Client network ownership of the marble; server spawns, freezes/releases, judges checkpoints/finish/placement from **observed** positions, audits movement. Server Authority (fully released 2026) still untried: needs IAS + `BindToSimulation` + Streaming; revisit when a Studio 2-client test exists. |
| ADR-05 lifecycle | No Character/Humanoid. One Ball (r=2) per player; every spawn = fresh ball at a **server-resolved** spot (hub ring / frozen grid / last checkpoint / finish basin). `Zone` attribute on the ball tells the client which route to use. |
| A2 rounds | RoundService state machine with an explicit transition graph (RoundProtocol), os.clock deadlines, server-time timestamps in every snapshot. Everyone autoqueued; RequestJoinRace(bool) = sit out / play again. One human is enough to race. |
| A2 start | Racers respawned **anchored** on a shuffled 4x4 grid (Park-Miller seed = roundId); GO unanchors, hands ownership, opens a physical coral gate. Recovery refused during Preparing/Countdown. |
| A2 judging | CheckpointService: crossing must be a continuous sweep inside one 20 Hz sample (jump ≤ envelope), inside the corridor, with a plausible split (≤ 80 × 1.35 studs/s). Time interpolated inside the sample; same-sample finishes ordered by time then join ordinal. Standings: finish order → checkpoint → distance capped at the next checkpoint → DNF → ordinal. |
| A2 audit | 1 s sliding-window teleport check (moved ≤ 80 × 1.35 × t + 15). Violation: logged + marble returned to last checkpoint. No bans. |
| A2 collisions | Collision groups TC_Marble / TC_Protected; 2 s ghost after every spawn and after GO. Client bump limiter: one-frame Δv from a marble contact capped at 45 (18 for 1.2 s after a big bump) via counter-impulse. |
| A2 hub | Orbital Garage minimal: round glass platform, rim, board (client-rendered text), podium blocks, 16 spawn spots, Practice Chute (174 studs) that loops back to the hub. |
| Protocol | Remotes: RequestSnapshot, RequestRecover, RequestJoinRace(boolean) [client→server, schema-checked, rate-limited]; RoundSnapshot, CheckpointFeedback, FinishNotice [server→client]. No client-sent checkpoint/time/position remote exists. |

## A3 decisions
| Topic | Decision |
|---|---|
| Authority | Server owns loadout, cooldown timestamps (server time), shield, every effect and every Pulse target (from server-observed positions). Client sends only `RequestAbility(slot 1|2)`, `RequestTrick()`, `RequestEquip(slot, id)` (lobby/results only). |
| Speed effects | Server sends timed modifiers (Boost x1.3 1.6 s, Trick x1.15 1.2 s, Slipstream x1.12 while held) to the owner's motor, which scales thrust, thrust target and terminal envelope; strongest wins (no stacking); hard cap 96 studs/s (< 108 audit envelope). Boost also pushes forward without W. |
| Pulse | ≤ 18 studs/s at the centre falling to 9 at 12 studs, horizontal, skips protected/frozen marbles, 1.2 s anti-chain per target. Delivered to the target's owner as an impulse (client ownership: a modified client could ignore it — logged limitation). |
| Shield | 2.5 s or first Pulse / active-bumper contact (server judged from positions); client also skips the bumper kick while its server-confirmed shield is up. |
| Ramp Trick | Tagged half-width kicker (26°) on the long straight. Server judges takeoff (lip crossing, launched height, speed, on the kicker), press window (0.3 s early / 0.45 s late), landing within 1.4 s. Visual spin is a separate local shell, never BallRoot. |
| Slipstream | ≤ 12 studs behind, route distance ahead 0–14, ahead dot ≥ 0.7, server raycast LOS, held 1.5 s; 0.25 s grace; ends on overtake. |
| Near Miss | One judgement per approach (16-stud radius) to the bumper while telegraphing/active, closest gap ≤ 3.5 without contact. |
| Charge | First valid trick / slipstream acquisition / near miss: −1.5 s on cooling slots, clamped at now, 3 s global lockout, no lockout if nothing was cooling. |
| UX | Two ability buttons with cooldown fill (Q/E, LB/RB, tap), TRICK button on touch, hub loadout panel, quiet toasts, 3 skippable hints, Reduced Motion switch (FOV pulse + spin off). |

## A4 decisions
| Topic | Decision |
|---|---|
| Course | `TrackDefinitions.Race` = Neon Foundry v2: 16 modules (ROUTE_MAP.md), 2931 studs, 8 checkpoints, 16 grid slots, 184-stud drop. Lengthened from 1830 studs toward the 90–150 s target; 1-D model perfect run ≈ 64 s (not a measurement). Training stays as the A1 reference definition. |
| Module contract | Module = pieces sharing a `Segment`; generator returns Entry/Exit ports (position, forward, up, width, S), route length, elevation delta. TrackValidator checks ports, widths, facing, dividers, hazard controllers, hammer-in-lane and tile passability **for every seed**. Ribbon self-clearance and hub clearance tested. |
| Hazards | Pure functions of (seed class = roundId mod 3, t = serverTime − epoch), epoch = scheduled GO time in the snapshot. Moving parts are anchored, non-colliding, unqueryable visuals CFramed by clients; contact is HazardSim on the marble's owner (bots: server). Falling tiles are the only server-toggled parts (identical floor for everyone). Kicks ≤ 45 studs/s (KickCap 30 + 15 for the pad). |
| Bots | Server-owned spheres, identical body (BotFactory), **the same MarbleMotorController module humans run** (moved to Shared), same AbilityService cooldowns, same checkpoint judging, same hazard model. BotBrain skill 0.8/1.0/1.2 changes decision interval, aim noise, route choice and ability timing only — never speed. `[BOT]` nameplates, negative ids, names from a fixed safe list. Fill to 8 racers only when ≥ 1 human races; never in the hub; despawned at Cleanup; isBot carried to results for A5 reward exclusion. Humans never wait: after the last human finishes, bots get 10 s. |
| Chaos Gates | 4 half-lane gates. Server-observed crossing (continuous sweep + lateral span), once per gate per racer per round. Tier: top 3 → +8%/1 s; else bottom half → +22%/2 s + 1 s shield; else +14%/1.5 s. Uses the single strongest-wins modifier slot (no stacking, hard cap 96). No client remote exists for gates. |
| Shield priority | A shield absorbs the next Pulse / active bumper / sweeper / hammer hit (server spends it on the first observed contact); never blocks the trampoline, fans or conveyors. Chaos Gate shields extend, never shorten, an active shield. |
| Split lanes | Progress = projection onto the centreline (checkpoint + route distance), so inside/outside lanes level with each other score the same (tested ±2 studs). |
| Perf | PerfService publishes server frame avg/p95, physics step, moving parts, instances, memory, marbles and bots every 2 s as workspace attributes; F2 overlay shows them. No FPS claim is made. |

## A5 decisions
| Topic | Decision |
|---|---|
| UI ownership | `UIController` is the single owner of visibility: screens Title / Lobby / Race / Spectate / Results, modals Settings / Loadout (allowed only on Lobby/Results, Settings also Spectate; auto-closed when the race starts). Every screen button is listed with an action (UIState.spec). Results moved to `ResultsController`; lobby = profile chip + LOADOUT + SETTINGS + queue chip in the right column (clear of chat and the touch stick). |
| Profile | `PlayerDataSchema` (one module, schema v1 + migration from nil/garbage/v0, sanitizing, bounded 25-entry reward ledger, daily bot-practice counter). `ProfileStore` (pure): session lock in `meta.jobId`, load waits 4×4 s then takes over (stale after 600 s), every save re-checks the lock and refuses after a takeover, bounded retries 3 (1/2/4 s), Unavailable / Unsaved / ReadOnly / TakenOver states. `PlayerDataService`: DataStore `TumbleProfiles_v1` live, request budget respected, autosave 60 s, lock refresh 240 s, leave = save + release, BindToClose flush (25 s), same-server rejoin waits for the leave-save. Studio = memory MOCK unless `StudioMode = "Live"`. |
| Rewards | `RewardRules.Apply` adds Coins/XP/records AND the raceId to the ledger in one mutation; raceId = JobId (or Studio GUID) + roundId. Granted only from `RoundService.RaceFinished`; no client remote grants or sets anything. AFK guard: racer must send real input (ReportActive / ability / trick / recover) during Racing. Coins 55 + 125/100/80 (4th..last linear 60→35, rounded) + 20; active DNF (CP1 or 15% route) 25 instead; idle 0. XP 100 + 60/45/30/10 + 30 PB; active DNF 20. Level 1–50, Lv2 400, +80 per level, always derived from XP. Bot practice (1 human + bots): 3 full races per UTC day, then Coins ×0.6, shown as a line + note. PB key `world|layoutVersion|seedClass|mode`; times < 8 s never count. Players who leave before Results get nothing for that race. |
| Settings | reducedMotion, cameraMode, music, sfx, sensitivity (steer ×0.5–1.5), graphicsMode (Auto = Low on touch: no bloom, fewer effects). Client sends one key per 0.25 s with the latest value; server sanitizes; saved with the next autosave. |
| Dev panel | `DevCommand`/`DevResult` remotes are created only in Studio or when `GameConfig.Dev.AuthorizedUserIds` is non-empty; every command re-checks; Coin grant / reset only on MOCK profiles. |

## A6 decisions
| Topic | Decision |
|---|---|
| Chaos Vote | SocialService + pure VoteRules. Eligible = humans who are not active racers (finished, sitting out, late joiners). A poll opens every 20 s of Racing when ≥ 1 eligible and ≥ 1 active racer and ≥ 20 s left; 5 s window; one vote per UserId per poll; stale/closed/bad votes refused; tie alternates by poll id; no votes → nothing. Winner announced 3 s ahead, lasts 8 s, cancelled when Racing ends. Options: Turbo Fans (fan push ×1.5, 42 < steering 70) and Bouncy Bumpers (kick ×1.25 = KickCap 30). Applied from shared timestamps by HazardService (bots) and each client (own marble); in the snapshot for late joiners. |
| Emotes | QuickEmote(1..3) presets GG / Nice Save! / Oops!, 5 s server cooldown + 0.5 s remote limit, broadcast as EmoteShown; bubbles ≤ 120 studs, 2.5 s; `muteEmotes` setting (schema v1 extension, default off). No free text anywhere. |
| Reactions | Perfect Dodge: server-judged pass of a sweeper/hammer with clearance ≤ 2.5 studs and no contact (SkillRules.DodgeStep + HazardSim.Clearance), commendation only (no Coins, no charge). Finish confetti (client, skipped on Reduced Motion / Low). |
| Podium & hub | Top three of each race as anchored display marbles with name tags + light on the hub podium until the next results. Hub decor: podium arch, showcase pedestal, 4 holo pylons (native parts, non-colliding). |
| Accessibility | Bumpers show "!" / "KICK" / "BOUNCY!" text; telegraphing tiles change material; fan arrows only while pushing; gamepad gets a selected button on Results / Settings / Loadout and none during races; buttons dip to 0.97 when pressed; results pop 0.25 s. |
| Cleanup | Per-player limiter entries forgotten on leave (round, social, settings); bots, poll, modifier and podium are round-scoped; VFX/emote bubbles self-expire. |

## Ledger
### Done (verified by tests that ran here)
- [x] A1: config ranges, smoothing, course generator/validator, floor geometry exactness (mutation-tested), steering-frame stability, route tracking, spawn clearance, hazard cycle, no invented ids
- [x] A2: transition graph (reachable, no dead ends, legal full cycle, no shortcuts to Racing)
- [x] A2: payload validation accepts only exact schemas; every client remote rate limited; no Set* remotes
- [x] A2: standings order incl. DNF and ordinal ties; near-simultaneous finish ordering; crossing interpolation
- [x] A2: grid shuffle deterministic permutation, varies per round; 16 grid slots validated (spacing, rails, behind gate)
- [x] A2: checkpoint judging with simulated samples — ordered CP1→CP3→finish, interpolated finish time, teleport jump rejected, corridor rejected, impossible split rejected, respawn never crosses, progress capped
- [x] A2: hub spawns spaced/inside rim, chute flush with hub edge, rim gap open, chute validates
- [x] A3: config values, cooldown readiness, charge (−1.5 s, clamp, 3 s lockout, no lockout when idle), non-stacking modifiers, hard cap, Pulse falloff/targets/bounds, loadout validation
- [x] A3: trick (early/late press, no press, flat lane, beside kicker, too slow, duplicate, no landing, respawn), slipstream (hold, single acquisition, grace, loss, no oscillation farming), near miss (once per pass, idle hazard, hit, boundary bobbing)
- [x] A3: malformed/out-of-range/NaN/inf/server-only requests rejected; every client argument bounded; no client remote names targets/positions/impulses/cooldowns
- [x] A4: Foundry validates with 0 errors; 16 modules, ports meet with same facing, metadata present, 1500–3500 studs, ordered checkpoints (max gap ≤ 650 studs), 16 grid slots, 4 gates, all 7 hazard kinds; ribbon never self-intersects; clear of the hub; 5 mutation tests caught (hammer out of lane, impassable tiles, unknown hazard, divider never rejoins, too few slots); split-lane progress unbiased
- [x] A4: hazard determinism (same seed + t identical; seeds differ; Params never mutates definitions), every kick ≤ cap, fan/conveyor only inside their zones and calm while off, sweeper/hammer visuals sit where contact is judged
- [x] A4: BotBrain steering, bumper/hammer/sweeper/tile avoidance, divider clearance, no hidden throttle above 1, deterministic RNG, ability choice only from ready slots; kinematic lane model over the whole Foundry (3 skills × 3 seeds × 3 runs): stays on course, never hits the divider, ≤ 4 hazard hits + tile drops per run at skill 1.0 (**model, not physics**)
- [x] A4: Chaos Gate tiers for 1/2/8/12 racers, one payout despite bouncing, lateral span enforced, reset per round, VFX per payout, no client claim remote; bot fill rule (0 humans → 0 bots, 1 → 7, 7 → 1, 8+ → 0, grid cap, kill switch)
- [x] A4 owner requests: free look (11 offline checks on the real CameraController), READY vote rules + RequestReady payloads (14)
- [x] A5: schema defaults deterministic + complete; migrations (nil, garbage, v0 partial, hostile NaN/inf/negative, duplicate loadout, newer schema read-only); setting sanitizing; PB keys separate variations/layouts
- [x] A5: ProfileStore — lock wait + takeover, older session can't overwrite, stale lock, bounded retries → Unsaved (never "saved"), recovery, load failure never writes defaults, newer schema never written, release on leave, same-server rejoin, mock label
- [x] A5: level curve (400/+80, cap 50, overflow/NaN safe), Coins for 1/2/3/4/8 + DNF + idle, interpolation, XP, breakdown sums, bot-practice 3/day then 60% + day reset, PB rules (first / faster / slower / other variation / implausible), level-up once, duplicate raceId pays nothing, ledger bounded, leave-at-results → rejoin pays once, raceIds unique per server
- [x] A5: UI state for every round situation, modal rules + auto-close, no dead buttons, no shop/Robux/capsule/season actions or UI strings, no MarketplaceService, settings stepping, loadout swap, PB lines
- [x] A6: vote eligibility, open timing (20 s spacing, enough time left, spectators + racers present, no overlap with an active modifier), one vote per poll, stale/closed/bad votes, ties, no votes, voter leaving; modifiers counter-steerable / within kick cap and only inside their window; Clearance agrees with the contact model; Perfect Dodge once per pass and never on contact; emote presets + bounded remotes; banner text
- [x] 81 files parse; place verified offline (79 scripts, every lookup resolves); Rojo builds it in CI

### Implemented, untested (needs Studio — TEST_PLAN sections 3 and 5)
- [ ] Everything engine-side from A1 (feel, camera, devices, UI)
- [ ] Round loop timing, snapshots on both clients, late joiner sync, 3 consecutive rounds
- [ ] Grid freeze/release, gate toggle, protection ghosting, marble bumps + limiter
- [ ] Checkpoint flashes, placement badge, standings, results, DNF, disconnect handling, spectate cycling
- [ ] Practice chute loop, hub board text

- [ ] A3 on the phone: every docs/ANDROID_PLAYTEST.md A3 item (feel of Boost/Shield, trick timing, near miss, VFX cleanup); Pulse and Slipstream need 2 players (TEST_PLAN §6)

- [ ] A4 on the phone / in Studio: every TEST_PLAN §7 item — real race time (90–150 s target), bots finishing/recovering with 1, 3, 8 racers, server p95 with 8 racers, 3-race leak check, hazards in sync on 2 clients
- [ ] Free look on the phone (finger drag beside the stick) and READY vote with a full race (needs 16 players or a CapacityOverride test build)

- [ ] A5 on the phone / in Studio: every TEST_PLAN §8 item — real DataStore only in a throwaway test universe (owner); 640x360 / console layout check

- [ ] A6 on the phone / in Studio: every TEST_PLAN §9 item — vote/emotes on 2 clients, podium, cues, gamepad focus, 15-minute soak, device emulator sizes

### Blocked
- [ ] **2-client network verification** — no Studio here. Steps + expected log order: TEST_PLAN §5.
- [ ] FPS/frame time — no device. F2 overlay + MicroProfiler procedure in TEST_PLAN §3G.

## Known risks
1. Never run in Studio; expect first-run errors (Output will name file and line).
2. Client-owned marbles colliding is resolved per-client; bumps may look asymmetric under latency.
3. Race length unproven: Foundry 1-D model ≈ 64 s perfect run vs the 90–150 s target (hazards, braking and recoveries add time, by how much is a playtest question). Lengthening is a data change.
6. Bots run the motor on the server at Heartbeat; 7 bots = 7 server-simulated spheres. Not profiled. `RaceConfig.Bots.FillTo` is the safety valve.
7. Sweeper/hammer contact for human marbles is judged on their own client (ownership); a modified client could ignore hazard kicks. Logged limitation, same as A3 Pulse.
4. A cheating client can still drive its own marble anywhere physically plausible (that is the ownership trade-off); impossible movement is rejected and logged.
5. Same-sample finish ordering assumes Heartbeat samples; extreme server hitches coarsen timing.

## Test ledger
| Date | Command | Result |
|---|---|---|
| 2026-11-19 | `texlua tools/offline/run_tests.lua .` (A1) | 26 files parse; 57 passed |
| 2026-11-21 | `texlua tools/offline/run_tests.lua .` (A1+A2) | 37 files parse; **83 passed, 0 failed** (A1 56 + A2 27) |
| 2026-11-21 | `python3 tools/build_rbxlx.py . TumbleCircuit.rbxlx` + XML parse | well-formed |
| 2026-11-22 | `texlua tools/offline/run_tests.lua .` (A1–A3, original A3 upload) | 47 files parse; **131 passed, 0 failed** |
| 2026-11-22 | `texlua tools/offline/run_tests.lua .` (A1–A4, original A4 upload) | 60 files parse; **193 passed, 0 failed** |
| 2026-11-22 | `texlua tools/offline/run_tests.lua .` (A1–A5) | 75 files parse; **273 passed, 0 failed** |
| 2026-11-23 | `python3 tools/luau_check.py src PLACEHOLDER_IDS.lua` (Linux, Python 3.13) | 23 files: 0 errors, 0 warnings; injected typos caught |
| 2026-11-23 | Offline place build (Rojo-compatible) + `tests/verify_place.py` (Python 3.13) | 35 instances, 23 scripts, all references resolve |
| 2026-11-23 | `python3 tests/test_publish.py` (Python 3.13) | 10 passed, 0 failed |
| 2026-11-23 | GitHub Actions **Build** run 45146791501 (`rojo build`, Selene 0.32.0, Lune 0.10.5, Lua 5.3 specs) (GitHub cloud, ubuntu-latest) | **success**: 57 specs passed; Selene 0 errors / 6 style warnings; Rojo built .rbxl (80 KB) + .rbxlx; Lune: 35 instances, 23 scripts, all references resolve |
| 2026-11-23 | GitHub Actions **Deploy** run 45160813071 (`scripts/publish.py`, Open Cloud Assets API) (GitHub cloud) | **success**: version 4 published; privacy guard read visibility PRIVATE |
| 2026-11-23 | First real runtime playtest of A1 (owner) (Samsung Galaxy S25 Ultra, private experience) | **owner reports it works well** (no detailed checklist results recorded yet) |
| 2026-11-23 | Owner feedback: turns "jump"/stutter, marble feels like it has corners → camera heading and steering frame now follow a chord-smoothed route tangent (±10 studs) instead of the 5°-per-vertex polyline (`RouteTracker.SmoothHorizontalTangentAtS`, `GameConfig.Camera.HeadingSmoothingStuds`, `PhysicsConfig.Movement.SteerFrameSmoothingStuds`) (texlua offline specs) | **66 passed**; simulated camera turn-rate kick at 35 studs/s, 60 fps: 1.31 °/s per frame (was 19.69); setting smoothing to 0 makes 3 new specs fail |
| 2026-11-23 | Owner playtest of v5: camera turns now fine; lag at the first S-bend, then a 1–2 s whole-screen freeze at the next bend (same run, Roblox Android app). No cause found by code review (no runtime loops, no sliver floor wedges: thinnest wedge leg 0.79 studs). Added a hitch logger (frames ≥ 0.25 s logged with course piece + run number to the overlay and the dev console) and turned the frame-time overlay on by default for private playtests (texlua offline specs, luau_check) | 66 passed; 0 lint errors. Cause **not yet known** — waiting for overlay readings |
| 2026-11-23 | Deploys v5 (smoothing) and v6 (stats box + hitch log), runs 45162969643 / 45170849945 | **success**, visibility PRIVATE both times |
| 2026-11-23 | Owner, several more runs on v6 | **no freeze again**; treated as a one-off (phone or first-time graphics setup). Stats box stays on for playtests |
| 2026-11-23 | A2 three-way merge + `luau_check` (34 files) + `texlua tools/offline/run_tests.lua .` | 0 errors, 1 warning (unused local `tangent` in HubBuilder, harmless); **92 passed, 0 failed** (A1 65 + A2 27) |
| 2026-11-23 | Offline place build + `tests/verify_place.py` (A2) | 48 instances, 34 scripts, all references resolve |
| 2026-11-23 | Smoothed heading on the A2 practice chute (offline) | defined everywhere; worst 0.92°/stud |
| 2026-11-23 | GitHub Actions **Deploy** run 45173389534 (A2 commit 84d195d: Rojo build, Selene, Lune, 92 specs, publish) | **success**: Selene 0 errors / 19 style warnings (shadowing, `_G` in tests, UDim2 style); Lune: 48 instances, 34 scripts, all references resolve; **version 7** published, visibility PRIVATE |
| 2026-11-23 | **A2 first phone playtest** (owner, v7, Roblox Android app): (1) after GO the marble could not move until a manual reset; (2) results screen: tapping the button did nothing visible until the round moved everyone to the hub; (3) in the hub the player was "sitting out", told to "press JOIN" (no such button) and no race started. | Diagnosis by code reading: (1) GO unanchored the grid ball in place; a reset (fresh, never-anchored ball on the same slot) worked → GO now takes the reset path (`MarbleCharacterService:Release` respawns, reason `Go`; checkpoint records begin first). Root cause of the stuck anchored ball not confirmed in a runtime. (2)+(3) the queue chip showed the current state ("IN NEXT RACE"), so tapping it sat the player out; results PLAY AGAIN gave no feedback → queue button now names its action (SIT OUT / JOIN RACE), updates instantly, toasts; results buttons close the panel; hint says JOIN RACE. 92 specs pass, 0 lint errors |
| 2026-11-25 | A2 phone re-test of v8 (owner, Roblox Android app) | **owner: "everything is going smoothly"** — marble moves at GO, join/sit-out and results work; A2 approved, go to A3 |
| 2026-11-25 | A3 merge + `luau_check` (44 files) + offline specs + offline place build + `verify_place.py` | 0 errors (3 unused-local warnings); **140 passed, 0 failed**; 58 instances, 44 scripts, all references resolve; smoothed heading defined on both routes (worst 0.75 / 0.92 °/stud) |
| 2026-11-25 | Cloud build run 45595559373 | **failed at Selene**: 2 `if_same_then_else` errors in `AbilitySecurity.spec.lua` (three branches all set `constrained = false`); folded into one condition, same meaning; nothing published |
| 2026-11-25 | GitHub Actions **Deploy** run 45595693660 (A3, commit f77686c: Rojo, Selene, Lune, 140 specs, publish) | **success**: Selene 0 errors; **version 9** published, visibility PRIVATE |
| 2026-11-25 | **A3 first phone playtest** (owner, v9, Roblox Android app) | **server never finished starting**: phone stuck on "Building the Orbital Garage...", then "Could not start: server remotes missing or protocol mismatch". Cause (found by reading the boot order): `MicroSkillService:Start()` did `workspace:WaitForChild("TumbleMarbles")` with no timeout, but that folder was only created by `MarbleCharacterService:Start()`, which ServerBootstrap runs after it → the boot script yielded forever (A3 upload bug; offline specs don't run services). Fix: folder created in `MarbleCharacterService.new`; MicroSkillService uses `marbles.folder`. New `luau_check` rule: server code may not `workspace:WaitForChild(x)` without a timeout (catches the original A3 file). Client failure message now names the real cause (missing remotes list / protocol versions / server not finished). All 60 client method calls and every A3 service dependency checked to exist. |
| 2026-11-25 | A3 phone re-test of v10 (owner) | **"All works fine now"** — A3 approved, go to A4 |
| 2026-11-25 | A4 merge + owner requests: `luau_check` (59 files) + offline specs + offline place build + `verify_place.py` | 0 errors (3 unused-local warnings); **227 passed, 0 failed** (A1–A4 202, READY 14, free look 11); 73 instances, 59 scripts, all references resolve; smoothed heading on the Foundry defined everywhere (worst 1.00 °/stud) |
| 2026-11-25 | GitHub Actions **Deploy** run 45599458818 (A4 + owner requests, commit a902103: Rojo, Selene, Lune, 227 specs, publish) | **success**: **version 11** published, visibility PRIVATE |
| 2026-11-25 | **A4 phone playtest** (owner, v11): you raced fine; **bots stayed at the start / vanished right at GO and all showed DNF** | Same pattern as the human GO bug (2026-11-23): `BotService:Release` unanchored the frozen grid bot ball in place. Fix: GO now respawns each bot as a fresh free marble on its slot (`Spawn(bot, Go)`), like humans. Also: each bot's step runs in `pcall` (one error used to abort the whole bot loop every frame — would also freeze bots and skip their stuck recovery); per-round diagnostics published as `Bots_Status` / `Bots_LastError` and shown as a BOTS line in the stats box (racing, moving, best checkpoint, falls/stuck/audit respawns, errors). New luau_check rule: server code may not set `<ball>.Anchored = false` (flags both original files). Root cause still unconfirmed in a runtime — the BOTS line will show it. |
| 2026-11-25 | GitHub Actions **Deploy** run 45601891384 (bot fix, commit 0827f2b) | **success**: version 12, PRIVATE |
| 2026-11-25 | A5 merge: `luau_check` (74 files) + offline specs + offline place build + `verify_place.py` | 0 errors (4 unused-local warnings); **307 passed, 0 failed**; 88 instances, 74 scripts, all references resolve |
| 2026-11-25 | GitHub Actions **Deploy** run 45602414831 (A5, commit e1d1a28: Rojo, Selene, Lune, 307 specs, publish) | **success**: **version 13** published, visibility PRIVATE |
| 2026-11-25 | **A5 + bot fix phone playtest** (owner, v13) | **"all is going as intended"** (bots race). One few-second freeze near checkpoint 2 (Bumper Field), once. Code review: nothing heavy runs on a checkpoint crossing or bumper hit (no instance creation, no saves on the client). Waiting for the stats box hitch line if it recurs |
| 2026-11-25 | A6 merge: `luau_check` (79 files) + offline specs + offline place build + `verify_place.py` | 0 errors (4 unused-local warnings); **332 passed, 0 failed**; 93 instances, 79 scripts, all references resolve |
| 2026-11-25 | GitHub Actions **Deploy** run 45603849169 (A6, commit 7973f09: Rojo, Selene, Lune, 332 specs, publish) | **success**: **version 14** published, visibility PRIVATE |
| 2026-11-25 | **A6 first look on the phone** (owner, v14, two hub screenshots) | hub buttons overlapping (race status over the board, emote row over CAM/LIST, huge podium tags, own name mid-screen); marble on the platform "just going left or right", won't go to the middle → hub rework above |
| 2026-11-25 | Hub rework: `luau_check` (80 files) + offline specs + offline place build + `verify_place.py` | 0 errors (4 unused-local warnings); **341 passed, 0 failed** (hub free roam 9 new); 94 instances, 80 scripts, all references resolve |
| 2026-11-25 | GitHub Actions **Deploy** run 45606050159 (hub rework, commit 41a534c: Rojo, Selene, Lune, 341 specs, publish) | **success**: **version 15** published, visibility PRIVATE |
| 2026-11-25 | B1: `luau_check` (88 files) + offline specs + offline place build + `verify_place.py` | 0 errors (4 unused-local warnings); **398 passed, 0 failed** (worlds 31, B1 rules 27 new); 102 instances, 88 scripts, all references resolve; 1-D model clean runs Foundry 64 s / Sky 54 s / Volcano 49 s (models, not measurements) |
| — | Hub rework phone playtest | **pending owner** |
| 2026-11-25 | GitHub Actions **Deploy** run 45609934353 (B1, Rojo, Selene 0 errors, Lune, 398 specs, publish) | **success**: **version 16** published, visibility PRIVATE |
| 2026-11-25 | B2: `luau_check` (90 files) + offline specs + offline place build + `verify_place.py` | 0 errors; **428 passed, 0 failed** (B2 abilities 30 new); 104 instances, 90 scripts, all references resolve |
| — | B1 phone playtest (3 worlds, Time Trial) | **pending owner** |
| 2026-11-25 | GitHub Actions **Deploy** run 45611643242 (B2, Selene 0 errors, 428 specs, publish) | **success**: **version 17** published, visibility PRIVATE |
| 2026-11-25 | B3: `luau_check` (99 files) + offline specs + offline place build + `verify_place.py` | 0 errors; **463 passed, 0 failed** (B3 progression 35 new); 113 instances, 99 scripts, all references resolve |
| — | B2 phone playtest (abilities) | **pending owner** |
| 2026-11-25 | GitHub Actions **Deploy** run 45685101889 (B3, Selene 0 errors, 463 specs, publish) | **success**: **version 18** published, visibility PRIVATE |
| 2026-11-25 | C: `luau_check` (105 files) + offline specs + offline place build + `verify_place.py` | 0 errors; **499 passed, 0 failed** (C capsules/season 36 new); 119 instances, 105 scripts, all references resolve |
| — | B3 phone playtest (garage, quests, boards) | **pending owner** |
| 2026-11-25 | GitHub Actions **Deploy** run 45686308265 (C, 499 specs, publish) | **success**: **version 19** published, visibility PRIVATE |
| 2026-11-25 | D: `luau_check` (110 files) + offline specs + offline place build + `verify_place.py` | 0 errors; **526 passed, 0 failed** (D commerce/security 26 new); 124 instances, 110 scripts, all references resolve |
| — | C phone playtest (capsule, shard shop, season) | **pending owner** |
| 2026-11-25 | GitHub Actions **Deploy** run 45687976977 (D, Selene 0 errors, 526 specs, publish) | **success**: **version 20** published, visibility PRIVATE |
| — | D: real purchases, live DataStore boards/ghosts/receipts, 16-racer perf | **untested — owner / live only** |
| — | A6 first phone playtest | **pending owner** |
| — | 2-client network verification | **pending** (needs a second account) |
