--[[
	RankRules (graphics/gameplay/ranked brief, milestone E, 2026-11-26) — the competitive rating
	model for the opt-in Ranked Circuit TEST. Pure, deterministic, shared (clients show tiers).

	Model (documented in docs/RANKED.md):
	  * Every eligible player compares their verified finishing order against every other
	    eligible HUMAN in the sealed roster: actual = 1 ahead, 0 behind, 0.5 tie (same place or
	    both DNF). Expected = logistic(rating difference / Scale) from ONE immutable snapshot of
	    the ratings taken when the roster was sealed.
	  * delta = K * sum(actual - expected) / (opponents), so a 2nd place means the same in a
	    4-player and a 12-player field. K = Provisional for the first PlacementRaces results,
	    then Established. Deltas round to whole points.
	  * Bots, purchases, Coins, cosmetics, races played and bot wins are never inputs.
	  * A round counts only with >= MinHumans eligible humans at the seal and a finalized result;
	    aborted rounds change nothing. A DNF (timeout or quitting mid-race) ranks behind every
	    finisher, tied with the other DNFs.
	  * Apply is idempotent per match id (a retry or a duplicate result never applies twice).
	Skill rank is separate from level/XP, mastery, event results and the Stunt Lab.
]]

local RankRules = {}

RankRules.Version = 2 -- release push: divisions, emblems, peak, tier rewards, Apex
RankRules.Season = "S1"
RankRules.StartRating = 1000
RankRules.Scale = 400
RankRules.KProvisional = 48
RankRules.KEstablished = 24
RankRules.PlacementRaces = 5
RankRules.MinHumans = 4 -- start of the test; tune with real traffic
RankRules.AppliedMemory = 20
RankRules.HistoryMemory = 10
RankRules.Tiers = {
	{ Name = "Bronze", Min = -math.huge, Color = Color3.fromRGB(214, 138, 74), Emblem = 1 },
	{ Name = "Silver", Min = 900, Color = Color3.fromRGB(200, 210, 226), Emblem = 2 },
	{ Name = "Gold", Min = 1050, Color = Color3.fromRGB(255, 200, 60), Emblem = 3 },
	{ Name = "Platinum", Min = 1200, Color = Color3.fromRGB(90, 226, 214), Emblem = 4 },
	{ Name = "Diamond", Min = 1350, Color = Color3.fromRGB(120, 170, 255), Emblem = 5 },
	{ Name = "Elite", Min = 1500, Color = Color3.fromRGB(255, 96, 206), Emblem = 6 },
}
RankRules.TierByName = {}
for i, tier in ipairs(RankRules.Tiers) do
	tier.Index = i
	RankRules.TierByName[tier.Name] = tier
end
-- release push (Rocket League pattern): divisions I-III inside each tier (Elite has none), the
-- Apex title for the season's global top 100, and a tier finish burst the first time you reach
-- a tier each season (lower tiers included). Earned only - never sold.
RankRules.Divisions = 3
RankRules.ApexSize = 100
RankRules.BronzeFloor = 750 -- where Bronze I starts for the division bands
RankRules.Rewards = {
	Bronze = "burst_rank_bronze",
	Silver = "burst_rank_silver",
	Gold = "burst_rank_gold",
	Platinum = "burst_rank_platinum",
	Diamond = "burst_rank_diamond",
	Elite = "burst_rank_elite",
}

function RankRules.Default()
	return { season = RankRules.Season, rating = RankRules.StartRating, placements = 0, applied = {}, history = {}, peak = 0 }
end

local function finite(x)
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

function RankRules.Sanitize(raw)
	local d = RankRules.Default()
	if type(raw) ~= "table" then
		return d
	end
	d.season = type(raw.season) == "string" and #raw.season <= 16 and raw.season or d.season
	d.rating = finite(raw.rating) and math.clamp(math.floor(raw.rating + 0.5), 0, 5000) or d.rating
	d.placements = finite(raw.placements) and math.clamp(math.floor(raw.placements), 0, 1000000) or 0
	d.peak = finite(raw.peak) and math.clamp(math.floor(raw.peak + 0.5), 0, 5000) or 0
	if type(raw.applied) == "table" then
		for _, id in ipairs(raw.applied) do
			if type(id) == "string" and #id <= 80 and #d.applied < RankRules.AppliedMemory then
				d.applied[#d.applied + 1] = id
			end
		end
	end
	if type(raw.history) == "table" then
		for _, h in ipairs(raw.history) do
			if type(h) == "table" and type(h.m) == "string" and finite(h.d) and finite(h.r) and #d.history < RankRules.HistoryMemory then
				d.history[#d.history + 1] = { m = string.sub(h.m, 1, 80), d = h.d, r = h.r, p = finite(h.p) and h.p or nil, n = finite(h.n) and h.n or nil }
			end
		end
	end
	return d
end

function RankRules.Expected(ra, rb)
	return 1 / (1 + 10 ^ ((rb - ra) / RankRules.Scale))
end

function RankRules.Tier(rating, placements)
	if (placements or 0) < RankRules.PlacementRaces then
		return "Provisional", placements or 0
	end
	local name = "Bronze"
	for _, tier in ipairs(RankRules.Tiers) do
		if rating >= tier.Min then
			name = tier.Name
		end
	end
	return name, nil
end

-- The division (1..3) inside a tier, or nil for Elite / unranked
function RankRules.Division(rating, placements)
	local name = RankRules.Tier(rating, placements)
	local tier = RankRules.TierByName[name]
	if not tier then
		return name, nil
	end
	local nextTier = RankRules.Tiers[tier.Index + 1]
	if not nextTier then
		return name, nil
	end
	local low = tier.Min == -math.huge and RankRules.BronzeFloor or tier.Min
	local span = (nextTier.Min - low) / RankRules.Divisions
	local d = math.floor((rating - low) / span) + 1
	return name, math.clamp(d, 1, RankRules.Divisions)
end

local ROMAN = { "I", "II", "III", "IV" }
-- "GOLD II", "ELITE", "PLACEMENT 2/5" (apex = global place when in the top 100)
function RankRules.Label(rating, placements, apex)
	if (placements or 0) < RankRules.PlacementRaces then
		return string.format("PLACEMENT %d/%d", placements or 0, RankRules.PlacementRaces)
	end
	if type(apex) == "number" and apex >= 1 and apex <= RankRules.ApexSize then
		return string.format("APEX #%d", apex)
	end
	local name, d = RankRules.Division(rating, placements)
	return string.upper(name) .. (d and (" " .. ROMAN[d]) or "")
end

-- A comparable step number (tier * 10 + division) for promoted / demoted checks
function RankRules.Step(rating, placements)
	if (placements or 0) < RankRules.PlacementRaces then
		return 0
	end
	local name, d = RankRules.Division(rating, placements)
	local tier = RankRules.TierByName[name]
	return (tier and tier.Index or 0) * 10 + (d or 0)
end

-- "Promoted" / "Demoted" / nil between two (rating, placements) states; "Placed" after placements
function RankRules.Change(beforeRating, beforePlacements, afterRating, afterPlacements)
	local a, b = RankRules.Step(beforeRating, beforePlacements), RankRules.Step(afterRating, afterPlacements)
	if a == 0 and b > 0 then
		return "Placed"
	elseif b > a then
		return "Promoted"
	elseif b < a and b > 0 then
		return "Demoted"
	end
	return nil
end

-- Reward ids for reaching `tierName` (that tier and every tier below it)
function RankRules.RewardsUpTo(tierName)
	local tier = RankRules.TierByName[tierName or ""]
	local out = {}
	if not tier then
		return out
	end
	for i = 1, tier.Index do
		out[#out + 1] = RankRules.Rewards[RankRules.Tiers[i].Name]
	end
	return out
end

-- Progress inside the current tier (0..1) for the UI bar
function RankRules.TierProgress(rating)
	for i, tier in ipairs(RankRules.Tiers) do
		local nextTier = RankRules.Tiers[i + 1]
		if not nextTier or rating < nextTier.Min then
			if not nextTier or tier.Min == -math.huge then
				return nextTier and math.clamp((rating - (nextTier.Min - 150)) / 150, 0, 1) or 1
			end
			return math.clamp((rating - tier.Min) / (nextTier.Min - tier.Min), 0, 1)
		end
	end
	return 1
end

-- Is this sealed roster rankable? humans = { {userId, eligible=bool} }
function RankRules.Eligible(humans, finalized)
	if not finalized then
		return false, "not finalized"
	end
	local n = 0
	for _, h in ipairs(humans) do
		if h.eligible ~= false then
			n = n + 1
		end
	end
	if n < RankRules.MinHumans then
		return false, string.format("needs %d ranked players (had %d)", RankRules.MinHumans, n)
	end
	return true, nil
end

-- roster = { { userId, rating, placements, place (number) or nil, finished (bool) } } - the
-- snapshot taken at the seal + the finalized standings. Returns { [userId] = delta } (integers).
function RankRules.Deltas(roster)
	local list = {}
	for _, p in ipairs(roster) do
		list[#list + 1] = p
	end
	table.sort(list, function(a, b)
		return a.userId < b.userId -- deterministic order
	end)
	local function order(p)
		if p.finished and p.place then
			return p.place
		end
		return math.huge -- DNF: behind every finisher, tied with the other DNFs
	end
	local out = {}
	local n = #list
	if n < 2 then
		return out
	end
	for i, a in ipairs(list) do
		local sum = 0
		for j, b in ipairs(list) do
			if i ~= j then
				local oa, ob = order(a), order(b)
				local actual = oa < ob and 1 or (oa > ob and 0 or 0.5)
				sum = sum + (actual - RankRules.Expected(a.rating, b.rating))
			end
		end
		local k = (a.placements or 0) < RankRules.PlacementRaces and RankRules.KProvisional or RankRules.KEstablished
		local raw = k * sum / (n - 1)
		out[a.userId] = raw >= 0 and math.floor(raw + 0.5) or -math.floor(-raw + 0.5)
	end
	return out
end

-- Apply one match to a profile's rank table (mutates). Returns applied(bool), newRating.
-- Idempotent: the same matchId never applies twice. A new season starts from a soft reset.
function RankRules.Apply(rank, matchId, delta, place, fieldSize)
	if rank.season ~= RankRules.Season then
		rank.season = RankRules.Season
		rank.rating = math.floor((rank.rating + RankRules.StartRating) / 2 + 0.5) -- disclosed soft reset
		rank.placements = 0
		rank.peak = 0
	end
	for _, id in ipairs(rank.applied) do
		if id == matchId then
			return false, rank.rating
		end
	end
	rank.rating = math.max(0, rank.rating + delta)
	rank.placements = rank.placements + 1
	if rank.placements >= RankRules.PlacementRaces then
		rank.peak = math.max(rank.peak or 0, rank.rating) -- season peak (rewards / profile)
	end
	table.insert(rank.applied, matchId)
	while #rank.applied > RankRules.AppliedMemory do
		table.remove(rank.applied, 1)
	end
	table.insert(rank.history, 1, { m = matchId, d = delta, r = rank.rating, p = place, n = fieldSize })
	while #rank.history > RankRules.HistoryMemory do
		table.remove(rank.history)
	end
	return true, rank.rating
end

return RankRules
