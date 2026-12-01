--[[
	PromoCodes (release push 6, 2026-12-01) — codes players type in MORE > CODES for a free gift,
	the way most Roblox games reward launches, like milestones and updates. Server-checked; each
	code once per player. Rewards are EARNED Coins (never bought Coins) or an earned-only item.

	The owner edits this list (add a code for each update or likes milestone, give it an endsAt).
	Codes are matched without case, spaces or punctuation ("release" = "RELEASE").
]]

local PromoCodes = {}

-- endsAt / startsAt: unix seconds UTC (nil = open-ended)
PromoCodes.List = {
	{ code = "RELEASE", coins = 300, label = "Launch gift" },
	{ code = "SEASON1", coins = 150, label = "Season 1 gift", endsAt = 1797811200 }, -- until 21 Dec 2026
	{ code = "CHAOSDROP", coins = 100, label = "Chaos Drop gift", endsAt = 1801353600 }, -- until 31 Jan 2027
}
PromoCodes.MaxLength = 20
PromoCodes.MaxRedeemed = 100

function PromoCodes.Normalize(text)
	if type(text) ~= "string" then
		return ""
	end
	local out = string.upper(text):gsub("[^%w]", "")
	return string.sub(out, 1, PromoCodes.MaxLength)
end

-- def or nil, reason
function PromoCodes.Find(text, now)
	local key = PromoCodes.Normalize(text)
	if key == "" then
		return nil, "Type a code first"
	end
	for _, def in ipairs(PromoCodes.List) do
		if PromoCodes.Normalize(def.code) == key then
			if def.startsAt and now < def.startsAt then
				return nil, "That code isn't active yet"
			end
			if def.endsAt and now >= def.endsAt then
				return nil, "That code has expired"
			end
			return def
		end
	end
	return nil, "That code doesn't exist"
end

-- Redeem on a profile (inside the caller's mutation). ownsItem(id) -> bool.
-- Returns { code, coins, item, label } or nil, reason
function PromoCodes.RedeemOn(data, text, now, ownsItem)
	local def, reason = PromoCodes.Find(text, now)
	if not def then
		return nil, reason
	end
	data.codesRedeemed = data.codesRedeemed or {}
	local key = PromoCodes.Normalize(def.code)
	for _, done in ipairs(data.codesRedeemed) do
		if done == key then
			return nil, "You've already used that code"
		end
	end
	if #data.codesRedeemed >= PromoCodes.MaxRedeemed then
		return nil, "Code list full"
	end
	table.insert(data.codesRedeemed, key)
	data.coins = data.coins + (def.coins or 0)
	local item = def.item
	if item and ownsItem and ownsItem(item) then
		item = nil
	end
	return { code = key, coins = def.coins or 0, item = item, label = def.label }
end

function PromoCodes.Sanitize(raw)
	local out, seen = {}, {}
	for _, v in ipairs(type(raw) == "table" and raw or {}) do
		local key = PromoCodes.Normalize(v)
		if key ~= "" and not seen[key] and #out < PromoCodes.MaxRedeemed then
			seen[key] = true
			out[#out + 1] = key
		end
	end
	return out
end

return PromoCodes
