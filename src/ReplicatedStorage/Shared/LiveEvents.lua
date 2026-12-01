--[[
	LiveEvents (release push 6, 2026-12-01) — recurring limited-time events. Pure: both the
	server (rewards) and the client (the hub banner) read the same clock rules.

	* Weekend Rush: every Saturday and Sunday (UTC), season XP from races and quests counts
	  double. Coins are unchanged, so the economy model is untouched; it only speeds up the
	  free season track.
]]

local LiveEvents = {}

LiveEvents.WeekendRush = { id = "WeekendRush", title = "WEEKEND RUSH", text = "2x SEASON XP", xpMultiplier = 2 }

-- The event running at `now` (unix seconds UTC) with its end time, or nil
function LiveEvents.Active(now)
	local t = os.date("!*t", math.floor(now))
	-- wday: 1 = Sunday ... 7 = Saturday
	if t.wday == 7 or t.wday == 1 then
		local dayStart = math.floor(now / 86400) * 86400
		local endsAt = dayStart + (t.wday == 7 and 2 or 1) * 86400 -- Monday 00:00 UTC
		return LiveEvents.WeekendRush, endsAt
	end
	return nil
end

function LiveEvents.XpMultiplier(now)
	local event = LiveEvents.Active(now)
	return event and event.xpMultiplier or 1
end

-- "ENDS IN 1D 4H" / "ENDS IN 3H 20M"
function LiveEvents.EndsIn(seconds)
	seconds = math.max(0, math.floor(seconds))
	local d = math.floor(seconds / 86400)
	local h = math.floor((seconds % 86400) / 3600)
	local m = math.floor((seconds % 3600) / 60)
	if d > 0 then
		return string.format("ENDS IN %dD %dH", d, h)
	end
	return string.format("ENDS IN %dH %dM", h, m)
end

return LiveEvents
