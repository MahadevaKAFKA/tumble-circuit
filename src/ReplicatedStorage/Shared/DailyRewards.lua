--[[
	DailyRewards (release push, 2026-12-01) — the 7-day login streak. Pure rules, shared by the
	server (LiveOpsService grants) and the client (the calendar card).

	* One claim per UTC day, granted automatically when you join (or when the day rolls over
	  while you play). Claiming on the day after your last claim continues the streak.
	  Release push 6: ONE missed day is forgiven (research: don't punish a missed day so hard
	  that players quit); missing two days in a row starts again at day 1.
	* Days 1-6 pay a few earned Coins; day 7 pays 100 Coins and, the first time, the Seven-Day
	  Spark trail (earned only, never sold). Later weeks repeat the Coins.
	* About 300 Coins a week for a daily player (~8% of an active player's quest Coins), so the
	  quest economy stays the main source (EconomyModel counts it).
]]

local DailyRewards = {}

DailyRewards.Track = {
	{ coins = 20 },
	{ coins = 25 },
	{ coins = 30 },
	{ coins = 35 },
	{ coins = 40 },
	{ coins = 50 },
	{ coins = 100, item = "trail_streak_spark" },
}
DailyRewards.Length = #DailyRewards.Track
DailyRewards.MaxStreak = 100000
DailyRewards.GraceDays = 1 -- missed days forgiven between two claims

function DailyRewards.Today(now)
	return math.floor((now or os.time()) / 86400)
end

function DailyRewards.Default()
	return { lastDay = 0, streak = 0, best = 0 }
end

local function count(v, max)
	if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
		return 0
	end
	return math.clamp(math.floor(v), 0, max or 1e9)
end

function DailyRewards.Sanitize(raw)
	local out = DailyRewards.Default()
	if type(raw) == "table" then
		out.lastDay = count(raw.lastDay)
		out.streak = count(raw.streak, DailyRewards.MaxStreak)
		out.best = math.max(count(raw.best, DailyRewards.MaxStreak), out.streak)
	end
	return out
end

-- Which slot (1..7) the next claim pays, whether it continues the streak, whether it can be
-- claimed today
function DailyRewards.Next(state, today)
	if state.lastDay == today and state.streak > 0 then
		return ((state.streak - 1) % DailyRewards.Length) + 1, true, false
	end
	local gap = today - state.lastDay
	local continues = state.streak > 0 and gap >= 1 and gap <= 1 + DailyRewards.GraceDays
	local slot = continues and (state.streak % DailyRewards.Length) + 1 or 1
	return slot, continues, true
end

-- Claim today's reward (mutates state). ownsItem(id) -> bool decides whether day 7's item is
-- new. Returns { slot, streak, coins, item (new item id or nil), reset } or nil when already
-- claimed today.
function DailyRewards.Claim(state, today, ownsItem)
	local slot, continues, ok = DailyRewards.Next(state, today)
	if not ok then
		return nil
	end
	local reset = state.streak > 0 and not continues
	state.streak = math.min(continues and state.streak + 1 or 1, DailyRewards.MaxStreak)
	state.lastDay = today
	state.best = math.max(state.best or 0, state.streak)
	local def = DailyRewards.Track[slot]
	local item = def.item
	if item and ownsItem and ownsItem(item) then
		item = nil
	end
	return { slot = slot, streak = state.streak, coins = def.coins, item = item, reset = reset }
end

-- The calendar as the client draws it: 7 cells { slot, coins, item, state = Claimed / Today /
-- Ahead }
function DailyRewards.Calendar(state, today)
	local slot, _, claimable = DailyRewards.Next(state, today)
	local cells = {}
	for i, def in ipairs(DailyRewards.Track) do
		local cellState
		if i < slot or (i == slot and not claimable) then
			cellState = "Claimed"
		elseif i == slot then
			cellState = "Today"
		else
			cellState = "Ahead"
		end
		cells[i] = { slot = i, coins = def.coins, item = def.item, state = cellState }
	end
	return cells
end

-- Coins a player collects over `days` days claiming `run` days in a row then missing `miss`
-- days (default 2, which breaks the streak; run >= days = every day). Used by EconomyModel.
function DailyRewards.CoinsOver(days, run, miss)
	miss = miss or 2
	local state = DailyRewards.Default()
	local total = 0
	for day = 1, days do
		local inRun = run >= days or ((day - 1) % (run + miss)) < run
		if inRun then
			local reward = DailyRewards.Claim(state, 1000 + day, function()
				return true
			end)
			total = total + (reward and reward.coins or 0)
		end
	end
	return total
end

return DailyRewards
