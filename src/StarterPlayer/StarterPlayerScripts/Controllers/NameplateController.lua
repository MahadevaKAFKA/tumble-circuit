--[[
	NameplateController (2026-11-26 three-lap brief) — declutters the other racers' name tags.

	The playtest screenshot showed a row of big "BOT" tags covering the road at the start. Tags
	are now small fixed-pixel chips (BotFactory.AddNameplate) and this controller decides, a few
	times a second, which ones are shown:
	  * none on the start grid (Preparing / Countdown) and none while the HUD is in capture view
	  * not when the marble is very close to the camera (it is right there) or far away
	  * at most MaxShown, nearest first, and never two whose screen positions overlap
	Pure decision (Decide) + a thin Roblox adapter (Step). Bots are named in the standings.
]]

local RankRules = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RankRules"))

local Nameplates = {}
Nameplates.__index = Nameplates

Nameplates.MinDistance = 16 -- studs from the camera
Nameplates.MaxDistance = 70
Nameplates.MaxShown = 3
Nameplates.MinScreenGap = 70 -- px between two shown tags

-- candidates: { { id, distance, x, y, onScreen } }; opts = { hideAll }. Returns { [id] = true }.
function Nameplates.Decide(candidates, opts)
	local show = {}
	if opts and opts.hideAll then
		return show
	end
	local list = {}
	for _, c in ipairs(candidates) do
		if c.onScreen and c.distance >= Nameplates.MinDistance and c.distance <= Nameplates.MaxDistance then
			list[#list + 1] = c
		end
	end
	table.sort(list, function(a, b)
		if a.distance ~= b.distance then
			return a.distance < b.distance
		end
		return tostring(a.id) < tostring(b.id)
	end)
	local shown = {}
	for _, c in ipairs(list) do
		if #shown >= Nameplates.MaxShown then
			break
		end
		local clear = true
		for _, s in ipairs(shown) do
			local dx, dy = c.x - s.x, c.y - s.y
			if dx * dx + dy * dy < Nameplates.MinScreenGap * Nameplates.MinScreenGap then
				clear = false
				break
			end
		end
		if clear then
			shown[#shown + 1] = c
			show[c.id] = true
		end
	end
	return show
end

function Nameplates.new()
	return setmetatable({ timer = 0 }, Nameplates)
end

-- folder = the marbles folder; ownBall = never tagged; hideAll = grid / capture view
-- release push (pure): marble name -> team colour for a Teams snapshot (nil otherwise)
function Nameplates.TeamColors(snap, marbleName, teams)
	if type(snap) ~= "table" or snap.raceMode ~= "Teams" then
		return nil
	end
	local colors = {}
	for _, t in ipairs(teams) do
		colors[t.Id] = t.Color
	end
	local out = {}
	for _, r in ipairs(snap.racers or {}) do
		if r.team and colors[r.team] and r.userId then
			out[marbleName(r.userId)] = colors[r.team]
		end
	end
	return out
end

-- the rank label + tier a marble's player shows (Player attributes set by the server)
function Nameplates.RankFor(marbleName)
	local userId = tonumber(string.match(marbleName or "", "(%-?%d+)$"))
	local player = userId and userId > 0 and game:GetService("Players"):GetPlayerByUserId(userId) or nil
	if not player then
		return nil
	end
	local label, tier = player:GetAttribute("TC_RankLabel"), player:GetAttribute("TC_RankTier")
	return type(label) == "string" and { label = label, tier = tier } or nil
end

-- Pure: the nameplate text (RichText): '<font color="#FFC83C">GOLD II</font>  Name'
function Nameplates.PlateText(base, rank)
	if not rank then
		return base
	end
	local tier = RankRules.TierByName[rank.tier or ""]
	local c = tier and tier.Color or Color3.new(1, 1, 1)
	local hex = string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	local escaped = string.gsub(string.gsub(string.gsub(base, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
	return string.format('<font color="%s">%s</font>  %s', hex, rank.label, escaped)
end

function Nameplates:Step(dt, folder, ownBall, hideAll, teamColors)
	self.timer = self.timer + dt
	if self.timer < 0.15 or not folder then
		return
	end
	self.timer = 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local camPos = camera.CFrame.Position
	local candidates, plates = {}, {}
	for _, ball in ipairs(folder:GetChildren()) do
		local plate = ball ~= ownBall and ball:FindFirstChild("Nameplate")
		if plate and plate:IsA("BillboardGui") and ball:IsA("BasePart") then
			local point, onScreen = camera:WorldToViewportPoint(ball.Position + Vector3.new(0, 3.4, 0))
			local id = ball.Name
			plates[id] = plate
			candidates[#candidates + 1] = { id = id, distance = (ball.Position - camPos).Magnitude, x = point.X, y = point.Y, onScreen = onScreen and point.Z > 0 }
		end
	end
	local show = Nameplates.Decide(candidates, { hideAll = hideAll })
	for id, plate in pairs(plates) do
		local want = show[id] == true
		if plate.Enabled ~= want then
			plate.Enabled = want
		end
		-- team race: the name takes the team colour (back to white otherwise)
		local label = plate:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			local color = teamColors and teamColors[id] or Color3.new(1, 1, 1)
			if label.TextColor3 ~= color then
				label.TextColor3 = color
			end
			-- release push: a placed ranked player's rank in their tier colour before the name
			local base = label:GetAttribute("TC_Base")
			if base == nil then
				base = label.Text
				label:SetAttribute("TC_Base", base)
			end
			local text = Nameplates.PlateText(base, Nameplates.RankFor(id))
			if label.Text ~= text then
				label.RichText = true
				label.Text = text
			end
		end
	end
end

return Nameplates
