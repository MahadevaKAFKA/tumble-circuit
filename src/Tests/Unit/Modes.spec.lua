--[[
	Modes.spec (release push, 2026-12-01) — Classic / Sprint / Knockout / Team Race offline:
	rotation and fallbacks, knockout cut schedule, a simulated knockout round on RoundService's
	own methods (mock track / judge / marbles), standings with knocked-out racers, team scoring,
	the story line, the HUD chip, phase strip, results heading and nameplate team colours.
	No Roblox runtime: the round object is a stub with RoundService's metatable.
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
	local RM, RR = m.RaceModes, m.RaceRules
	if not RM then
		check("RaceModes loads", false)
		return results
	end

	-------------------------------------------------------------------- rotation + fallbacks
	local seen = {}
	for r = 1, #RM.Rotation do
		seen[RM.ForRound(r, false, 8)] = true
	end
	check("the rotation plays all four modes", seen.Classic and seen.Sprint and seen.Knockout and seen.Teams)
	local allClassic = true
	for r = 1, 10 do
		allClassic = allClassic and RM.ForRound(r, true, 8) == "Classic"
	end
	check("Ranked rounds are always Classic", allClassic)
	local koRound, teamRound
	for r = 1, #RM.Rotation do
		if RM.Rotation[r] == "Knockout" then
			koRound = r
		elseif RM.Rotation[r] == "Teams" then
			teamRound = r
		end
	end
	check("too few racers fall back to Classic (Knockout needs 3, Teams 4)", RM.ForRound(koRound, false, 2) == "Classic" and RM.ForRound(koRound, false, 3) == "Knockout" and RM.ForRound(teamRound, false, 3) == "Classic")
	check("Sprint = one lap on a 3-lap circuit; Classic keeps the map's laps", RM.Laps("Sprint", 3) == 1 and RM.Laps("Classic", 3) == 3 and RM.Laps("Sprint", 1) == 1)

	-------------------------------------------------------------------- knockout schedule
	local function schedule(n, lines)
		local alive, out = n, {}
		for line = 1, lines do
			alive = RM.KnockoutSurvivors(alive, line, lines)
			out[#out + 1] = alive
		end
		return out
	end
	local s8, s16, s4, s3 = schedule(8, 2), schedule(16, 2), schedule(4, 2), schedule(3, 2)
	check("knockout cuts: 8 -> 5 -> 2, 16 -> 11 -> 5, 4 -> 3 -> 2, 3 -> 2 -> 2 (a final of at least 2)", s8[1] == 5 and s8[2] == 2 and s16[1] == 11 and s16[2] == 5 and s4[1] == 3 and s4[2] == 2 and s3[1] == 2 and s3[2] == 2, table.concat(s8, ",") .. " " .. table.concat(s16, ","))
	local monotone = true
	for n = 3, 16 do
		local prev = n
		for _, a in ipairs(schedule(n, 2)) do
			monotone = monotone and a <= prev and a >= 2
			prev = a
		end
	end
	check("every field size 3..16: never below 2 left, never grows", monotone)

	-------------------------------------------------------------------- simulated knockout round
	local RS = m.RoundServicePure
	if RS then
		local okSim, simErr = pcall(function()
			local function racer(i, bot)
				local p = { UserId = bot and -i or i, Parent = true, DisplayName = "R" .. i }
				return { player = p, userId = p.UserId, name = p.DisplayName, ordinal = i, slot = i, finished = false, dnf = false, isBot = bot == true }
			end
			local racers = {}
			for i = 1, 8 do
				racers[i] = racer(i, i > 6)
			end
			local events, respawns = {}, {}
			local remote = { FireAllClients = function(_, payload)
				events[#events + 1] = payload
			end }
			local progressS = {}
			local round = setmetatable({
				roundId = 3,
				racers = racers,
				racerByPlayer = {},
				track = { GetLayout = function()
					return { Loop = true, Laps = 3 }
				end },
				checkpoints = { SetLaps = function(self, laps)
					self.laps = laps
				end },
				progress = { Standings = function(_, list)
					local entries = {}
					for _, r in ipairs(list) do
						entries[#entries + 1] = { userId = r.userId, ordinal = r.ordinal, finished = r.finished, finishOrdinal = r.finishOrdinal or math.huge, dnf = r.dnf, checkpoint = 0, progressS = progressS[r.userId] or 0, eliminated = r.eliminated, knockoutOrder = r.knockoutOrder }
					end
					return RR.SortStandings(entries)
				end },
				remotes = { FindFirstChild = function(_, name)
					return name == "ModeEvent" and remote or nil
				end },
				marbles = { ScheduleRespawn = function(_, p, reason)
					respawns[#respawns + 1] = { p = p, reason = reason }
				end },
				bots = { ScheduleRespawn = function(_, p, reason)
					respawns[#respawns + 1] = { p = p, reason = reason, bot = true }
				end },
			}, { __index = RS })
			round._maybeBroadcastStandings = function() end
			round._checkRaceComplete = function() end
			-- pick a knockout round id
			round.roundId = koRound
			round:_chooseMode()
			check("a Knockout round on a 3-lap circuit: 2 cut lines, 8 alive", round.mode == "Knockout" and round.knockout.lines == 2 and round.knockout.alive == 8 and round.raceLaps == 3 and round.checkpoints.laps == nil)
			-- progress order R1..R8 (R1 leads)
			for i = 1, 8 do
				progressS[i] = 1000 - i * 10
				progressS[-i] = 1000 - i * 10
			end
			-- R1..R4 cross lap line 1: not enough yet (5 survive)
			for i = 1, 4 do
				round:_knockoutCross(racers[i], 1)
			end
			check("no cut until the line's survivors are through", #events == 0)
			round:_knockoutCross(racers[5], 1)
			local ev = events[1]
			check("the 5th crossing closes line 1: R6, R7, R8 are out (bots too), 5 left", ev and ev.line == 1 and ev.survivors == 5 and #ev.out == 3 and racers[6].eliminated == 1 and racers[8].eliminated == 1 and racers[8].knockoutOrder == 3 and #respawns == 3, ev and #ev.out)
			round:_knockoutCross(racers[6], 1)
			check("a knocked-out racer can't cross back in", #events == 1 and round.knockout.gates[1].count == 5)
			-- line 2: 5 alive -> 2 survive
			round:_knockoutCross(racers[2], 2)
			round:_knockoutCross(racers[1], 2)
			local ev2 = events[2]
			check("line 2 closes after 2 crossings: R3, R4, R5 out, a final of 2", ev2 and ev2.survivors == 2 and #ev2.out == 3 and racers[3].eliminated == 2 and racers[5].eliminated == 2)
			-- standings: finishers, then still racing, then later cuts above earlier cuts
			racers[2].finished, racers[2].finishOrdinal = true, 1
			local st = round.progress:Standings(racers)
			local order = {}
			for i, e in ipairs(st) do
				order[i] = e.userId
			end
			check("standings: winner, finalist, line-2 cuts (best first), then line-1 cuts", order[1] == 2 and order[2] == 1 and order[3] == 3 and order[5] == 5 and order[6] == 6 and order[8] == -8, table.concat(order, ","))
			-- team round
			for _, r in ipairs(racers) do
				r.eliminated, r.knockoutOrder, r.finished = nil, nil, false
			end
			round.roundId = teamRound
			round:_chooseMode()
			check("a Team round alternates Red / Blue by grid slot", round.mode == "Teams" and racers[1].team == "Red" and racers[2].team == "Blue" and racers[8].team == "Blue")
			round.roundId = 4 -- Sprint in the rotation
			if RM.ForRound(4, false, 8) == "Sprint" then
				round:_chooseMode()
				check("a Sprint round sets the judge to 1 lap", round.mode == "Sprint" and round.raceLaps == 1 and round.checkpoints.laps == 1)
			end
		end)
		check("the simulated mode rounds ran", okSim, simErr)
	end

	-------------------------------------------------------------------- team scoring + text
	local score, winner = RM.TeamScores({
		{ team = "Blue", finished = true },
		{ team = "Red", finished = true },
		{ team = "Red", finished = true },
		{ team = "Blue", finished = false },
	})
	check("team points 10 / 8 / 6: Red 14 beats Blue 10", score.Red == 14 and score.Blue == 10 and winner == "Red")
	local _, tie = RM.TeamScores({ { team = "Blue", finished = true }, { team = "Red", finished = true }, { team = "Red", finished = true }, { team = "Blue", finished = true } })
	check("a points tie goes to the team with the best single finish", tie == "Blue")
	local story = RR.StoryLine({ place = 6, field = 8, grid = 2, finished = false, eliminated = 1, recoveries = 0 })
	check("story line for a knockout: 'Knocked out at lap line 1 (P6)'", story and story:find("Knocked out at lap line 1 (P6)", 1, true) ~= nil, story)
	local HUD, Res, NP, PH = m.RaceHUDPure, m.ResultsPure, m.NameplatePure, m.PhaseStripPure
	if HUD and HUD.ModeChipText then
		local t1 = HUD.ModeChipText({ raceMode = "Knockout", knockoutAlive = 5 }, 1)
		local t2 = HUD.ModeChipText({ raceMode = "Teams", teamScore = { Red = 12, Blue = 9 }, racers = { { userId = 1, team = "Blue" } } }, 1)
		check("HUD chip: 'KNOCKOUT · 5 LEFT', team score with your team; Classic shows nothing", t1 == "KNOCKOUT  ·  5 LEFT" and t2 == "YOU: BLUE  ·  RED 12  -  9 BLUE" and HUD.ModeChipText({ raceMode = "Classic" }, 1) == nil, t2)
	end
	if Res and Res.Heading then
		check("results heading: 'RED TEAM WINS · 14 - 10' / 'KNOCKOUT RESULTS'", Res.Heading({ raceMode = "Teams", teamScore = { Red = 14, Blue = 10 }, teamWinner = "Red" }) == "RED TEAM WINS  ·  14 - 10" and Res.Heading({ raceMode = "Knockout" }) == "KNOCKOUT RESULTS")
	end
	if NP and NP.TeamColors then
		local colors = NP.TeamColors({ raceMode = "Teams", racers = { { userId = 5, team = "Red" } } }, function(id)
			return "Marble_" .. id
		end, RM.Teams)
		check("nameplates take team colours only in a team race", colors and colors.Marble_5 == RM.Teams[1].Color and NP.TeamColors({ raceMode = "Classic" }, tostring, RM.Teams) == nil)
	end
	if PH and PH.ModeTag then
		check("phase strip: 'KNOCKOUT · ' before the phase; Classic adds nothing", PH.ModeTag("Knockout") == "KNOCKOUT  ·  " and PH.ModeTag("Classic") == "")
	end
	return results
end

return Spec
