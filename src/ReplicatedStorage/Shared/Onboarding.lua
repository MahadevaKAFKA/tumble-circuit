--[[
	Onboarding (release push, 2026-12-01) — one-time tips shown in the hub (never during a race),
	one at a time, in order, each only once (the server stores the seen ids). Pure: the client
	picks the next tip from the profile it already has.
]]

local Onboarding = {}

-- when(p): p = the ProfileState table (raceCount, level, coins, daily)
Onboarding.Hints = {
	{ id = "garage", title = "NEW LOOK", text = "Pick a different marble, trail or finish burst in the GARAGE.", when = function(p)
		return (p.raceCount or 0) >= 1
	end },
	{ id = "daily", title = "DAILY STREAK", text = "Come back each day: day 7 of the streak unlocks the Seven-Day Spark trail.", when = function(p)
		return (p.raceCount or 0) >= 1 and type(p.daily) == "table" and (p.daily.streak or 0) >= 1
	end },
	{ id = "case", title = "CASES", text = "You have enough Coins for a STARTER CASE. Tap CASES to open one.", when = function(p)
		return (p.coins or 0) >= 250
	end },
	{ id = "invite", title = "BRING A FRIEND", text = "Races are better with friends. Open MORE and press INVITE.", action = "invite", when = function(p)
		return (p.raceCount or 0) >= 2
	end },
	{ id = "challenge", title = "CHALLENGES", text = "Try this week's CHALLENGE in MORE for a medal and a ghost to chase.", when = function(p)
		return (p.raceCount or 0) >= 3
	end },
	{ id = "ranked", title = "RANKED", text = "Ready for more? RANKED in MORE puts you on a ladder from Bronze to Apex.", when = function(p)
		return (p.raceCount or 0) >= 5
	end },
}
Onboarding.ById = {}
for _, hint in ipairs(Onboarding.Hints) do
	Onboarding.ById[hint.id] = hint
end
Onboarding.MaxSeen = 20

-- The next tip to show (nil = none). seen: list of ids
function Onboarding.Next(profile, seen)
	if type(profile) ~= "table" then
		return nil
	end
	local set = {}
	for _, id in ipairs(seen or {}) do
		set[id] = true
	end
	for _, hint in ipairs(Onboarding.Hints) do
		if not set[hint.id] and hint.when(profile) then
			return hint
		end
	end
	return nil
end

-- Server: record a seen id (valid ids only, bounded). Returns true when it changed.
function Onboarding.MarkSeen(list, id)
	if not Onboarding.ById[id] or #list >= Onboarding.MaxSeen then
		return false
	end
	for _, seenId in ipairs(list) do
		if seenId == id then
			return false
		end
	end
	list[#list + 1] = id
	return true
end

function Onboarding.Sanitize(raw)
	local out = {}
	for _, id in ipairs(type(raw) == "table" and raw or {}) do
		if type(id) == "string" then
			Onboarding.MarkSeen(out, id)
		end
	end
	return out
end

return Onboarding
