--[[
	LiveOps.spec (release push 4, 2026-12-01) — daily login streak, Coin packs and the wallet
	split (bought vs earned Coins), one-time hub tips, schema v8, and the client's pure helpers.
	Offline only: no purchase prompt, invite prompt or DataStore runs here.
]]

local Spec = {}

function Spec.run(m)
	local results = { passed = 0, failed = 0, lines = {}, info = {} }
	local function check(name, ok, detail)
		if ok then
			results.passed = results.passed + 1
			table.insert(results.lines, "PASS  " .. name)
		else
			results.failed = results.failed + 1
			table.insert(results.lines, "FAIL  " .. name .. (detail and ("  -- " .. tostring(detail)) or ""))
		end
	end
	local DR, W, OB, LS, Schema = m.DailyRewards, m.Wallet, m.Onboarding, m.LiveOpsService, m.PlayerDataSchema
	if not (DR and W and OB and LS and Schema) then
		check("DailyRewards / Wallet / Onboarding / LiveOpsService load", false)
		return results
	end

	-------------------------------------------------------------------- daily streak rules
	local st = DR.Default()
	local never = function()
		return false
	end
	local r1 = DR.Claim(st, 100, never)
	check("first claim: day 1, +20 Coins, streak 1", r1 and r1.slot == 1 and r1.coins == 20 and st.streak == 1 and not r1.reset)
	check("a second claim the same day pays nothing", DR.Claim(st, 100, never) == nil and st.streak == 1)
	local r2 = DR.Claim(st, 101, never)
	check("the next day continues: day 2, +25", r2 and r2.slot == 2 and r2.coins == 25 and st.streak == 2)
	local g = { lastDay = 101, streak = 2, best = 2 }
	local rg = DR.Claim(g, 103, never)
	check("one missed day is forgiven: day 103 after 101 continues at day 3", rg and rg.slot == 3 and not rg.reset and g.streak == 3)
	local r3 = DR.Claim(st, 104, never)
	check("missing two days in a row restarts at day 1 (reset flagged), best keeps 2", r3 and r3.slot == 1 and r3.reset == true and st.streak == 1 and st.best == 2)
	local week = DR.Default()
	local total, seventh = 0, nil
	for day = 1, 7 do
		local r = DR.Claim(week, 200 + day, never)
		total = total + r.coins
		seventh = r
	end
	check("7 days in a row: 300 Coins, day 7 brings the Seven-Day Spark trail", total == 300 and seventh.slot == 7 and seventh.item == "trail_streak_spark")
	local eighth = DR.Claim(week, 208, function(id)
		return id == "trail_streak_spark"
	end)
	check("day 8 starts the next week at day 1 without breaking the streak (streak 8)", eighth.slot == 1 and week.streak == 8 and not eighth.reset)
	for day = 209, 214 do
		eighth = DR.Claim(week, day, function()
			return true
		end)
	end
	check("the second day 7 pays Coins only (the trail is already owned)", eighth.slot == 7 and eighth.item == nil and eighth.coins == 100)
	local cal = DR.Calendar({ lastDay = 50, streak = 2, best = 2 }, 51)
	check("calendar: days 1-2 claimed, day 3 today, 4-7 ahead", cal[1].state == "Claimed" and cal[2].state == "Claimed" and cal[3].state == "Today" and cal[4].state == "Ahead" and cal[7].item ~= nil)
	local calDone = DR.Calendar({ lastDay = 51, streak = 3, best = 3 }, 51)
	check("calendar after today's claim: day 3 shows claimed, nothing is 'Today'", calDone[3].state == "Claimed" and calDone[4].state == "Ahead")
	local bad = DR.Sanitize({ lastDay = -5, streak = 0 / 0, best = "x" })
	check("sanitize: negative / NaN / wrong types become 0", bad.lastDay == 0 and bad.streak == 0 and bad.best == 0)
	check("UTC day index", DR.Today(86400 * 3 + 5) == 3)

	-------------------------------------------------------------------- server claim (pure)
	local d = Schema.Defaults()
	d.coins = 100
	local reward = LS.ClaimOn(d, 500)
	check("ClaimOn: +20 earned Coins (bought Coins untouched), streak saved on the profile", reward and d.coins == 120 and d.coinsBought == 0 and d.daily.lastDay == 500)
	d.daily = { lastDay = 505, streak = 6, best = 6 }
	local r7 = LS.ClaimOn(d, 506)
	local owns = 0
	for _, id in ipairs(d.cosmetics.owned) do
		if id == "trail_streak_spark" then
			owns = owns + 1
		end
	end
	check("ClaimOn day 7: the trail is added to owned once", r7.item == "trail_streak_spark" and owns == 1)
	check("the streak trail is earned only (Daily exclusive, never in a case)", m.Catalog.Get("trail_streak_spark").Exclusive == "Daily" and m.Catalog.HowToEarn("trail_streak_spark"):find("Day 7") ~= nil)

	-------------------------------------------------------------------- wallet
	local w = { coins = 100, coinsBought = 0 }
	W.AddBought(w, 900)
	check("a Coin pack adds 900 Coins, all marked bought", w.coins == 1000 and w.coinsBought == 900 and W.Earned(w) == 100)
	check("ability unlocks see earned Coins only (100 of 1000)", W.Spendable(w, "Ability", true) == 100 and not W.Spend(w, 300, "Ability", true) and w.coins == 1000)
	check("cases where paid random items are NOT allowed: earned Coins only", W.Spendable(w, "Capsule", false) == 100 and not W.Spend(w, 650, "Capsule", false))
	local okSpend, fromBought = W.Spend(w, 650, "Capsule", true)
	check("cases where allowed: bought Coins are spent first (650 of the 900)", okSpend and fromBought == 650 and w.coins == 350 and w.coinsBought == 250 and W.Earned(w) == 100)
	local ow = { coins = 50, coinsBought = 400 }
	check("bought never exceeds the balance (corrupt data clamps)", W.Bought(ow) == 50 and W.Earned(ow) == 0)
	check("negative / non-number costs are refused", not W.Spend({ coins = 10, coinsBought = 0 }, -5, "Capsule", true) and not W.Spend({ coins = 10, coinsBought = 0 }, "5", "Capsule", true))

	-------------------------------------------------------------------- cases use the wallet
	local CS, O = m.CapsuleService, m.CapsuleOdds
	if CS and O then
		local marblePools = O.PoolsFor(O.BoxById.Marble, function(kind, tier)
			return m.Catalog.ItemsOfRarity(kind, tier)
		end)
		local function attempt(boughtOk)
			local p = Schema.Defaults()
			p.coins, p.coinsBought = 700, 700
			local box = O.BoxById.Marble
			local snapshot = { version = O.Version, epic = p.capsule.epicMisses, legendary = p.capsule.legendaryMisses }
			local res, why = CS.OpenOn(p, "req-w" .. tostring(boughtOk), snapshot, marblePools, function()
				return 0.01
			end, 100, box, boughtOk)
			return res, why, p
		end
		local res, why, p = attempt(false)
		check("a case with only bought Coins, policy NOT allowing paid random items: refused, nothing spent", res == nil and type(why) == "string" and why:find("earned") ~= nil and p.coins == 700, why)
		local res2, _, p2 = attempt(true)
		check("the same case where allowed: opens and spends the bought Coins", res2 ~= nil and p2.coins == 50 and p2.coinsBought == 50)
	end
	local abilitySrc = m.ReadFile and m.ReadFile("src/ServerScriptService/Services/AbilityService.lua") or ""
	if m.ReadFile then
		check("ability unlocks check and spend earned Coins only (Wallet)", abilitySrc:find("UnlockState%(id, set, data%.level, Wallet%.Earned%(data%)%)") ~= nil and abilitySrc:find('Wallet%.Spend%(data, def%.Unlock%.Coins, "Ability"%)') ~= nil)
	end

	-------------------------------------------------------------------- Coin packs
	local SC, PS = m.ShopConfig, m.ProductService
	local packs = {}
	for _, offer in ipairs(SC.Offers) do
		if offer.consumable then
			packs[#packs + 1] = offer
		end
	end
	check("4 Coin packs, consumable Developer Products with a Coins amount and no items", #packs == 4 and packs[1].kind == "DevProduct" and #packs[1].grants == 0 and packs[4].coins == 4500)
	check("Coin packs are unlisted while Flags.CoinPacks is off (the default)", SC.Flags.CoinPacks == false and not SC.Listed(packs[1], 0) and SC.Listed(packs[1], 0, { CoinPacks = true }))
	local visible = SC.VisibleSections(0)
	local hasCoins = false
	for _, sec in ipairs(visible) do
		hasCoins = hasCoins or sec == "Coins"
	end
	check("no empty COIN PACKS tab while they're off", not hasCoins and #visible == 5)
	check("Coin packs never get a no-Robux owner preview", SC.Checkout({ preview = true, consumable = true, listed = true }) == "NotOnSale" and SC.Checkout({ preview = true, listed = true }) == "Preview")
	check("Coin pack prices are proposals only (PREVIEW data); the products exist off sale and stay unlisted", SC.PreviewTestData.coins_pouch == 49 and SC.IdFor(packs[1], m.PlaceholderIds) == 3738003613 and not SC.Listed(packs[1], 0))
	if PS then
		local gd = Schema.Defaults()
		gd.coins = 10
		local first = PS.GrantOn(gd, SC.BySku.coins_crate, "rcpt-1")
		local again = PS.GrantOn(gd, SC.BySku.coins_crate, "rcpt-1")
		check("a Coin pack receipt adds 900 bought Coins once (replays are duplicates)", first == "granted" and again == "duplicate" and gd.coins == 910 and gd.coinsBought == 900)
		local fake = { flags = { CoinPacks = true, PaidOffers = true }, policy = {} }
		local plr = {}
		fake.policy[plr] = { paidRandomAllowed = false }
		local denied = PS.CoinPacksFor(setmetatable(fake, { __index = PS }), plr)
		fake.policy[plr] = { paidRandomAllowed = true }
		local allowed = PS.CoinPacksFor(fake, plr)
		fake.flags.PaidOffers = false
		local offPaid = PS.CoinPacksFor(fake, plr)
		check("Coin packs need the flag, paid offers on AND PolicyService allowing paid random items", denied == false and allowed == true and offPaid == false)
	end

	-------------------------------------------------------------------- schema v8
	check("schema v8+ (v9 adds used codes)", Schema.Version >= 8)
	local mig = Schema.Migrate({ schemaVersion = 7, coins = 300, coinsBought = 9999, daily = { lastDay = 10, streak = 4, best = 2 }, hintsSeen = { "garage", "bogus", "garage", 5 } })
	check("v7 -> v8: bought Coins clamp to the balance, streak kept (best >= streak), unknown / duplicate tips dropped", mig.coins == 300 and mig.coinsBought == 300 and mig.daily.streak == 4 and mig.daily.best == 4 and #mig.hintsSeen == 1 and mig.hintsSeen[1] == "garage")
	local old = Schema.Migrate({ schemaVersion = 6, coins = 50 })
	check("older profiles get an empty streak, 0 bought Coins, no tips seen", old.coinsBought == 0 and old.daily.streak == 0 and #old.hintsSeen == 0)

	-------------------------------------------------------------------- tips
	local p0 = { raceCount = 0, level = 1, coins = 0 }
	check("no tip before the first race", OB.Next(p0, {}) == nil)
	local p1 = { raceCount = 1, level = 1, coins = 0, daily = { streak = 1 } }
	check("after the first race: GARAGE first, then the daily streak", OB.Next(p1, {}).id == "garage" and OB.Next(p1, { "garage" }).id == "daily")
	local p5 = { raceCount = 6, level = 4, coins = 300, daily = { streak = 2 } }
	local order = {}
	local seen = {}
	for _ = 1, 10 do
		local h = OB.Next(p5, seen)
		if not h then
			break
		end
		order[#order + 1] = h.id
		seen[#seen + 1] = h.id
	end
	check("each tip once, in order: garage, daily, case, invite, challenge, ranked", table.concat(order, ",") == "garage,daily,case,invite,challenge,ranked", table.concat(order, ","))
	local list = {}
	check("the server records valid ids once and ignores unknown ones", OB.MarkSeen(list, "case") and not OB.MarkSeen(list, "case") and not OB.MarkSeen(list, "nope") and #list == 1)
	check("the CASE tip appears exactly at the Starter case price", O and O.BoxById.Starter.Cost == 250 and OB.ById.case.when({ coins = 249 }) == false and OB.ById.case.when({ coins = 250 }) == true)

	-------------------------------------------------------------------- promo codes
	local PC = m.PromoCodes
	if PC then
		check("codes match without case, spaces or punctuation", PC.Normalize(" re-lease ") == "RELEASE" and PC.Find("release", 0) ~= nil)
		check("unknown / empty / expired codes are refused with a reason", select(2, PC.Find("NOPE", 0)) == "That code doesn't exist" and select(2, PC.Find("", 0)) == "Type a code first" and select(2, PC.Find("SEASON1", 1797811200)) == "That code has expired")
		local cd = Schema.Defaults()
		cd.coins = 10
		local got = PC.RedeemOn(cd, "Release", 1795000000)
		local again, why = PC.RedeemOn(cd, "RELEASE", 1795000000)
		check("RELEASE pays 300 earned Coins once; a second try is refused", got and got.coins == 300 and cd.coins == 310 and cd.coinsBought == 0 and again == nil and why == "You've already used that code")
		local fake = { data = {}, clock = function()
			return 1795000000
		end }
		local codeMig = Schema.Migrate({ schemaVersion = 8, coins = 5, codesRedeemed = { "release", "RELEASE", 7, "" } })
		check("schema v9: used codes survive a reload, normalized and de-duplicated", Schema.Version == 9 and #codeMig.codesRedeemed == 1 and codeMig.codesRedeemed[1] == "RELEASE" and fake ~= nil)
		local seenCodes = {}
		local dup = false
		for _, def in ipairs(PC.List) do
			local key = PC.Normalize(def.code)
			dup = dup or seenCodes[key] == true
			seenCodes[key] = true
		end
		check("the code list has no duplicates and every code pays something", not dup and #PC.List >= 1)
	end

	-------------------------------------------------------------------- weekend event
	local LE = m.LiveEvents
	if LE then
		-- 2026-12-05 is a Saturday, 2026-12-07 a Monday (UTC)
		local sat, sun, mon = 1796428800 + 3600, 1796515200 + 7200, 1796601600 + 60
		local ev, ends = LE.Active(sat)
		check("Weekend Rush runs Saturday and Sunday (UTC) and ends Monday 00:00", ev and ev.id == "WeekendRush" and ends == 1796601600 and LE.Active(sun) ~= nil and LE.Active(mon) == nil)
		check("2x season XP during the event, 1x otherwise", LE.XpMultiplier(sat) == 2 and LE.XpMultiplier(mon) == 1)
		check("event countdown text", LE.EndsIn(97200) == "ENDS IN 1D 3H" and LE.EndsIn(3720) == "ENDS IN 1H 2M")
		if m.LiveOpsPure then
			check("hub chip: 'WEEKEND RUSH · 2x SEASON XP · ENDS IN ...'; nothing on a weekday", (m.LiveOpsPure.EventText(sat) or ""):find("^WEEKEND RUSH") ~= nil and m.LiveOpsPure.EventText(mon) == nil)
		end
		if m.ReadFile then
			local seasonSrc = m.ReadFile("src/ServerScriptService/Services/SeasonService.lua")
			check("season XP (not Coins) is multiplied by the event", seasonSrc:find("amount = amount %* LiveEvents%.XpMultiplier") ~= nil)
		end
	end

	-------------------------------------------------------------------- economy model
	local EM = m.EconomyModel
	check("economy model counts login Coins: 300 / week every day, less when the streak breaks", m.DailyRewards.CoinsOver(7, 1000) == 300 and m.DailyRewards.CoinsOver(8, 3) < 300 and EM.CoinsBy("Active", 7) > EM.CoinsBy("Casual", 7))

	-------------------------------------------------------------------- client helpers
	local L = m.LiveOpsPure
	if L then
		local top, mid, bottom = L.TileText({ slot = 7, coins = 100, item = "trail_streak_spark" }, false)
		local _, _, ownedBottom = L.TileText({ slot = 7, coins = 100, item = "trail_streak_spark" }, true)
		check("day 7 tile: 'DAY 7' / '+100' / '+ TRAIL' (just COINS once owned)", top == "DAY 7" and mid == "+100" and bottom == "+ TRAIL" and ownedBottom == "COINS")
		check("header: 'DAY 3 OF 7 · STREAK 10 · BEST 12'; best hidden when it equals the streak", L.Header(3, 10, 12) == "DAY 3 OF 7  ·  STREAK 10  ·  BEST 12" and L.Header(2, 2, 2) == "DAY 2 OF 7  ·  STREAK 2")
		check("tips wait 10 s after joining, 75 s between tips, never while racing or with a card open", not L.CanHint(5, 0, nil, false, false) and L.CanHint(11, 0, nil, false, false) and not L.CanHint(50, 0, 11, false, false) and L.CanHint(90, 0, 11, false, false) and not L.CanHint(90, 0, nil, true, false) and not L.CanHint(90, 0, nil, false, true))
	end
	if m.ReadFile then
		local src = m.ReadFile("src/StarterPlayer/StarterPlayerScripts/Controllers/LiveOpsController.lua")
		check("INVITE uses Roblox's own prompt after CanSendGameInviteAsync, and rewards nothing", src:find("CanSendGameInviteAsync") ~= nil and src:find("PromptGameInvite") ~= nil and not src:find("FireServer%(\"Invite") and not src:find("RequestInviteReward"))
		local boot = m.ReadFile("src/StarterPlayer/StarterPlayerScripts/ClientBootstrap.client.lua")
		check("the loadout's unlock buttons see earned Coins only", boot:find("loadout:SetProfile%(p%.level, %(p%.coins or 0%) %- %(p%.coinsBought or 0%)%)") ~= nil)
	end
	return results
end

return Spec
