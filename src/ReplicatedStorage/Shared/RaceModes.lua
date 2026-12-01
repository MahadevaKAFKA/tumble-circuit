--[[
	RaceModes (release push, 2026-12-01) — the round's game mode. Pure; shared with clients.

	  CLASSIC   the map's laps (3 on circuits). First across the line wins.
	  SPRINT    one flying lap; a shorter clock.
	  KNOCKOUT  at every lap line the last places are cut (Mario Kart World's Knockout Tour idea,
	            scaled to our 4-16 racer grids) until the final lap decides it.
	  TEAMS     Red vs Blue (grid slots alternate). Every finisher scores placement points for
	            the team; most points wins.

	Rotation is fixed and visible ("NEXT: KNOCKOUT"); Ranked rounds are always Classic. A mode
	that needs more racers than the round has falls back to Classic (never a broken round).
	Modes change the rules of one round only - never physics, abilities or rewards per place.
]]

local RaceModes = {}

RaceModes.Modes = {
	Classic = { Id = "Classic", Label = "CLASSIC", Blurb = "Full race. First across the line wins.", MinRacers = 1 },
	Sprint = { Id = "Sprint", Label = "SPRINT", Blurb = "One flying lap. No room for mistakes.", Laps = 1, ClockScale = 0.45, MinRacers = 1 },
	Knockout = { Id = "Knockout", Label = "KNOCKOUT", Blurb = "Last places are cut at every lap line.", Knockout = true, MinRacers = 3 },
	Teams = { Id = "Teams", Label = "TEAM RACE", Blurb = "Red vs Blue. Every finisher scores for the team.", Teams = true, MinRacers = 4 },
}
RaceModes.Order = { "Classic", "Sprint", "Knockout", "Teams" }
RaceModes.Rotation = { "Classic", "Knockout", "Classic", "Sprint", "Teams" }

-- Team race: points by finishing place (non-finishers score 0)
RaceModes.TeamPoints = { 10, 8, 6, 5, 4, 3, 2, 1 }
RaceModes.Teams = {
	{ Id = "Red", Label = "RED", Color = Color3.fromRGB(255, 86, 96) },
	{ Id = "Blue", Label = "BLUE", Color = Color3.fromRGB(70, 150, 255) },
}

-- The mode a round plays: rotation by round id; Ranked = Classic; too few racers = Classic
function RaceModes.ForRound(roundId, ranked, racers)
	if ranked then
		return "Classic"
	end
	local id = RaceModes.Rotation[((math.max(1, math.floor(roundId or 1)) - 1) % #RaceModes.Rotation) + 1]
	local mode = RaceModes.Modes[id]
	if racers and racers < mode.MinRacers then
		return "Classic"
	end
	return id
end

-- Laps for a mode on a layout (nil = the layout's own count)
function RaceModes.Laps(modeId, layoutLaps)
	local mode = RaceModes.Modes[modeId or "Classic"]
	if mode and mode.Laps and layoutLaps and layoutLaps > 1 then
		return math.min(mode.Laps, layoutLaps)
	end
	return layoutLaps
end

-- How many survive lap line `line` (1-based) of `lines` lines, from `alive` racers. Spreads
-- the cuts so the final lap is a small final (at least 2 left, at least 1 cut per line while
-- more than 2 race).
function RaceModes.KnockoutSurvivors(alive, line, lines)
	if alive <= 2 or line > lines then
		return alive
	end
	local remaining = lines - line + 1 -- lap lines still to come, this one included
	local cut = math.floor(alive / (remaining + 1) + 0.5)
	cut = math.max(1, math.min(cut, alive - 2))
	return alive - cut
end

-- Team for a grid slot (alternating so both teams get front and back slots)
function RaceModes.TeamForSlot(slot)
	return (slot % 2 == 1) and "Red" or "Blue"
end

-- Team scores from standings entries { team, finished, place } -> { Red = n, Blue = n },
-- winner ("Red" / "Blue" / "Draw"). Ties break on the best single finish.
function RaceModes.TeamScores(entries)
	local score, best = { Red = 0, Blue = 0 }, { Red = math.huge, Blue = math.huge }
	local finishPlace = 0
	for _, e in ipairs(entries) do
		if e.finished then
			finishPlace = finishPlace + 1
			if e.team and score[e.team] then
				score[e.team] = score[e.team] + (RaceModes.TeamPoints[finishPlace] or 0)
				best[e.team] = math.min(best[e.team], finishPlace)
			end
		end
	end
	local winner = "Draw"
	if score.Red ~= score.Blue then
		winner = score.Red > score.Blue and "Red" or "Blue"
	elseif best.Red ~= best.Blue then
		winner = best.Red < best.Blue and "Red" or "Blue"
	end
	return score, winner
end

return RaceModes
