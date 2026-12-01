--[[
	RaceHUDController — A2 match HUD driven only by server snapshots + the shared server clock:
	  top centre    status line (next race countdown / race timer / results) + sub line
	  top left      placement badge (2ND of 5) and checkpoint chip (CP 2/3) while you race
	  centre        3-2-1-GO (same server timestamp on every client), checkpoint flash
	  right         Tab / D-pad up standings list
	  bottom centre "Stuck? hold R" hint (client heuristic: trying to move, no progress, slow)
	The client never decides placement or checkpoints; it only displays what the server sent.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RaceConfig = require(Shared:WaitForChild("RaceConfig"))
local RoundProtocol = require(Shared:WaitForChild("RoundProtocol"))
local Utility = require(Shared:WaitForChild("Utility"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local RaceHUD = {}
RaceHUD.__index = RaceHUD

local S = RoundProtocol.States
local palette = UIKit.Palette

local RECOVER_HINT = {
	KeyboardMouse = "Stuck? Hold R to recover",
	Gamepad = "Stuck? Hold Y to recover",
	Touch = "Stuck? Hold RESET to recover",
}

function RaceHUD.new()
	local self = setmetatable({}, RaceHUD)
	local gui, root, maid = UIKit.screen("TumbleRaceHUD", 6)
	self.gui, self.root, self.maid = gui, root, maid
	self.snapshot = nil
	self.localUserId = nil
	self.flashUntil = 0
	self.standingsVisible = false

	self.status = UIKit.Title(root, {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(460, 40),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.6,
	})
	self.sub = UIKit.label(root, {
		Name = "Sub",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 64),
		Size = UDim2.fromOffset(560, 24),
		TextColor3 = palette.Cyan,
		TextStrokeTransparency = 0.5,
	})

	local badge = UIKit.panel(root, {
		Name = "Placement",
		AnchorPoint = Vector2.new(1, 0), -- top right: Roblox chat lives top left
		Position = UDim2.new(1, -14, 0, 112),
		Size = UDim2.fromOffset(150, 96),
		Visible = false,
	})
	-- v2 timing-tower look: display face for place and time, white on a flat dark strip
	self.place = UIKit.Title(badge, { Size = UDim2.new(1, 0, 0.62, 0), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = palette.White, Text = "-" })
	self.placeOf = UIKit.label(badge, { Position = UDim2.fromScale(0, 0.58), Size = UDim2.new(1, 0, 0.2, 0), Font = Enum.Font.Gotham, Text = "" })
	self.checkpoint = UIKit.label(badge, { Position = UDim2.fromScale(0, 0.78), Size = UDim2.new(1, 0, 0.2, 0), TextColor3 = palette.Violet, Text = "" })
	self.badge = badge

	self.countdown = UIKit.Title(root, {
		Name = "Countdown",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.36),
		Size = UDim2.fromOffset(360, 150),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = palette.White,
		TextStrokeTransparency = 0.5,
		Visible = false,
	})
	self.flash = UIKit.label(root, {
		Name = "Flash",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.24),
		Size = UDim2.fromOffset(560, 48),
		Font = Enum.Font.GothamBlack,
		TextColor3 = palette.Violet,
		TextStrokeTransparency = 0.3,
		Visible = false,
	})
	UIKit.LaneJoin(self.flash, 2)
	UIKit.LaneJoin(self.countdown, 3, false)
	self.stuck = UIKit.label(root, {
		Name = "Stuck",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -166), -- above the ability hint / tutorial card
		Size = UDim2.fromOffset(460, 30),
		TextColor3 = palette.Yellow,
		TextStrokeTransparency = 0.3,
		Visible = false,
	})

	-- A4 course progress bar (own marble's route distance; display only)
	local bar = UIKit.panel(root, {
		Name = "Progress",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 92),
		Size = UDim2.fromOffset(420, 10),
		Visible = false,
	})
	self.progressFill = UIKit.new("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = palette.Cyan, BorderSizePixel = 0 }, bar)
	UIKit.corner(self.progressFill, 0.5)
	self.progressMarks = {}
	self.progressBar = bar
	self.rivalDots = {}
	for i = 1, 12 do
		local dot = UIKit.new("Frame", { Name = "Rival" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = palette.Coral, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, bar)
		UIKit.corner(dot, 0.5)
		self.rivalDots[i] = dot
	end
	self.youDot = UIKit.new("Frame", { Name = "You", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = palette.Mint, BorderSizePixel = 0, ZIndex = 4 }, bar)
	UIKit.corner(self.youDot, 0.5)

	local list = UIKit.panel(root, {
		Name = "Standings",
		AnchorPoint = Vector2.new(1, 0), -- above the right thumb cluster (never over BOOST / SHIELD)
		Position = UDim2.new(1, -14, 0, 104),
		Size = UDim2.fromOffset(300, 300),
		Visible = false,
	})
	self.standingsTitle = UIKit.label(list, { Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 26), Font = Enum.Font.GothamBlack, TextColor3 = palette.Cyan, Text = "STANDINGS", TextXAlignment = Enum.TextXAlignment.Left })
	self.rows = {}
	for i = 1, 8 do
		self.rows[i] = UIKit.label(list, {
			Position = UDim2.fromOffset(12, 40 + (i - 1) * 31),
			Size = UDim2.new(1, -24, 0, 26),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.Gotham,
		})
	end
	self.list = list
	return self
end

function RaceHUD:SetVisible(visible)
	self.gui.Enabled = visible
end

function RaceHUD:ApplySnapshot(snapshot, localUserId)
	self.snapshot = snapshot
	self.localUserId = localUserId
end

function RaceHUD:GetLocalEntry()
	local snap = self.snapshot
	if not snap then
		return nil
	end
	for _, entry in ipairs(snap.racers or {}) do
		if entry.userId == self.localUserId then
			return entry
		end
	end
	return nil
end

function RaceHUD:FlashCheckpoint(index, total)
	self.flash.Text = string.format("CHECKPOINT %d / %d", index, total)
	self.flash.Visible = true
	if not UIKit.LaneClaim(self.flash) then
		return
	end
	UIKit.Punch(self.flash, 1.35, 0.35)
	UIKit.Punch(self.checkpoint, 1.4, 0.3)
	self.flashUntil = os.clock() + 1.4
end

function RaceHUD:Flash(text, color, seconds)
	self.flash.Text = text
	self.flash.TextColor3 = color or palette.Violet
	self.flash.Visible = true
	if not UIKit.LaneClaim(self.flash) then
		return
	end
	UIKit.Punch(self.flash, 1.3, 0.3)
	self.flashUntil = os.clock() + (seconds or 1.4)
end

function RaceHUD:ToggleStandings()
	self.standingsVisible = not self.standingsVisible
end

local function remaining(snap, now)
	if not snap.stateEndsAt then
		return nil
	end
	return math.max(0, snap.stateEndsAt - now)
end

-- A4: checkpoint ticks on the progress bar (fractions 0..1 of the route).
function RaceHUD:SetCheckpointMarks(fractions)
	for _, mark in ipairs(self.progressMarks) do
		mark:Destroy()
	end
	self.progressMarks = {}
	for i, f in ipairs(fractions) do
		self.progressMarks[i] = UIKit.new("Frame", { Name = "Mark" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(f, 0.5), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = palette.Violet, BorderSizePixel = 0 }, self.progressBar)
	end
end

-- Lap / checkpoint / deadline elements of the strip (circuits; a single-run course shows LAP 1/1)
function RaceHUD:_updateLaps(snap, me, now, left)
	if not self.lapPips then
		return
	end
	local show = self.badge.Visible and me ~= nil and not me.finished
	local laps = snap.laps or 1
	local per = snap.checkpointTotal or 0
	local lap, cp = 1, me and me.checkpoint or 0
	if self.TD and self.raceLayout then
		local l, c, p = self.TD.LapState(self.raceLayout, me and me.checkpoint or 0, laps)
		lap, cp, per = l, c, p
	end
	self.lapLabel.Visible, self.lapValue.Visible = show, show
	if show then
		UIKit.setText(self.lapValue, string.format("%d/%d", lap, laps))
		self.lapValue.TextColor3 = (lap == laps and laps > 1) and palette.Yellow or palette.White
		UIKit.setText(self.checkpoint, string.format("CP %d/%d", cp, per))
	end
	self.checkpoint.Visible = show
	for i, pip in ipairs(self.lapPips) do
		pip.Visible = show and laps > 1 and i <= laps
		if pip.Visible then
			pip.BackgroundTransparency = i < lap and 0 or (i == lap and 0.25 or 0.75)
			pip.BackgroundColor3 = i < lap and palette.Mint or palette.White
		end
	end
	local urgent = show and left ~= nil and (snap.finishGrace == true or left <= 60)
	self.deadline.Visible = urgent
	if urgent then
		UIKit.setText(self.deadline, string.format("FINISH WITHIN %s", (Utility.formatTime(left):gsub("%.%d+$", ""))))
	end
end

-- ctx = { now = serverTime, device, queued, spectatingName, stuck, progress (0..1 or nil),
--         rivals = { fraction, ... } (other racers' progress, computed locally from their marbles) }
-- UI overhaul (2026-11-26): the compact race strip. The placement badge becomes one bar at the
-- top centre - PLACE | TIME | CHECKPOINT - with the course progress line under it; the big
-- status line is only used for countdown / results / spectating. Same labels, same data.
function RaceHUD:UseStrip()
	self.stripMode = true
	local strip = self.badge
	strip.AnchorPoint = Vector2.new(0.5, 0)
	strip.Position = UDim2.new(0.5, 0, 0, 8)
	strip.Size = UDim2.fromOffset(440, 46)
	-- three-lap brief: LAP 2/3 | P3 / 8 | one clock (elapsed). Checkpoints live under the bar.
	self.lapLabel = UIKit.label(strip, { Name = "LapLabel", Position = UDim2.fromOffset(12, 5), Size = UDim2.fromOffset(110, 12), Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "LAP" })
	self.lapValue = UIKit.Title(strip, { Name = "LapValue", Position = UDim2.fromOffset(12, 17), Size = UDim2.fromOffset(110, 24), TextColor3 = palette.White, Text = "" })
	self.place.Position, self.place.Size = UDim2.fromOffset(150, 4), UDim2.fromOffset(70, 38)
	self.place.TextXAlignment = Enum.TextXAlignment.Right
	self.placeOf.Position, self.placeOf.Size = UDim2.fromOffset(224, 14), UDim2.fromOffset(46, 22)
	self.placeOf.TextXAlignment = Enum.TextXAlignment.Left
	self.stripTime = UIKit.Title(strip, { Name = "Time", Position = UDim2.fromOffset(282, 8), Size = UDim2.fromOffset(146, 30), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = palette.White, Text = "" })
	self.checkpoint.Parent = strip.Parent
	self.checkpoint.AnchorPoint = Vector2.new(1, 0)
	self.checkpoint.Size = UDim2.fromOffset(90, 16)
	self.checkpoint.TextXAlignment = Enum.TextXAlignment.Right
	self.checkpoint.TextColor3 = palette.White
	self.progressBar.Position = UDim2.new(0.5, 0, 0, 60)
	self.progressBar.Size = UDim2.fromOffset(440, 6)
	-- lap pips (completed / current / ahead) under the bar's left end
	self.lapPips = {}
	local root = strip.Parent
	for i = 1, 5 do
		local pip = UIKit.new("Frame", { Name = "LapPip" .. i, Size = UDim2.fromOffset(22, 4), BackgroundColor3 = palette.White, BackgroundTransparency = 0.7, BorderSizePixel = 0, Visible = false }, root)
		self.lapPips[i] = pip
	end
	-- the deadline only when it matters (finish grace running, or under a minute left)
	-- release push: the mode chip ("KNOCKOUT · 5 LEFT", "RED  12 - 9  BLUE", "SPRINT")
	self.modeChip = UIKit.label(root, { Name = "ModeChip", AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(150, 20), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 12, TextColor3 = palette.Yellow, BackgroundColor3 = UIKit.Colors.Surface, BackgroundTransparency = 0.3, Text = "", Visible = false })
	UIKit.corner(self.modeChip, 0.3)
	self.deadline = UIKit.label(root, { Name = "Deadline", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(240, 22), Font = Enum.Font.GothamBold, TextColor3 = palette.Coral, BackgroundColor3 = UIKit.Colors.Surface, BackgroundTransparency = 0.3, Text = "", Visible = false })
	UIKit.corner(self.deadline, 0.1)
	self:_placeUnderStrip()
end

-- checkpoint count, lap pips and the deadline chip follow the strip (centre or left aligned)
function RaceHUD:_placeUnderStrip()
	if not self.lapPips then
		return
	end
	local left = self.align == "Left"
	local x0 = left and 14 or nil
	for i, pip in ipairs(self.lapPips) do
		pip.AnchorPoint = left and Vector2.new(0, 0) or Vector2.new(0.5, 0)
		pip.Position = left and UDim2.fromOffset(x0 + (i - 1) * 26, 72) or UDim2.new(0.5, -220 + 11 + (i - 1) * 26, 0, 72)
	end
	self.checkpoint.Position = left and UDim2.fromOffset(14 + 440, 68) or UDim2.new(0.5, 220, 0, 68)
	self.checkpoint.AnchorPoint = Vector2.new(1, 0)
	self.deadline.AnchorPoint = left and Vector2.new(0, 0) or Vector2.new(0.5, 0)
	self.deadline.Position = left and UDim2.fromOffset(14 + 150, 70) or UDim2.new(0.5, 0, 0, 70)
	if self.modeChip then
		self.modeChip.Position = left and UDim2.fromOffset(14, 82) or UDim2.new(0.5, -220, 0, 82)
	end
end

-- release push (pure): the mode chip text + colour for a snapshot (nil = hide: Classic)
function RaceHUD.ModeChipText(snap, localUserId)
	if type(snap) ~= "table" then
		return nil
	end
	if snap.raceMode == "Knockout" then
		return string.format("KNOCKOUT  ·  %d LEFT", snap.knockoutAlive or 0), "Coral"
	elseif snap.raceMode == "Sprint" then
		return "SPRINT  ·  ONE LAP", "Cyan"
	elseif snap.raceMode == "Teams" and snap.teamScore then
		local mine
		for _, r in ipairs(snap.racers or {}) do
			if r.userId == localUserId then
				mine = r.team
			end
		end
		return string.format("%sRED %d  -  %d BLUE", mine and (mine == "Red" and "YOU: RED  ·  " or "YOU: BLUE  ·  ") or "", snap.teamScore.Red or 0, snap.teamScore.Blue or 0), mine == "Blue" and "Cyan" or "Coral"
	end
	return nil
end

-- The race layout (circuit lap state, targets for the missed-checkpoint cue)
function RaceHUD:SetRaceLayout(layout, TrackDefinitions)
	self.raceLayout = layout
	self.TD = TrackDefinitions
end

-- challenges brief: the signed gap at a gate (pure). Positive = you are behind.
--   crossing a gate behind someone: "+0.84  to MIA (P2)"   (coral)
--   someone crossed it behind you:  "-1.20  SAM behind"     (mint)
--   first through the gate:         "P1 AT THIS GATE"
function RaceHUD.GapText(data)
	if type(data) ~= "table" then
		return nil
	end
	local function who(name, isBot)
		return (isBot and "[BOT] " or "") .. string.upper(tostring(name or "?"))
	end
	if data.kind == "GapBehind" and type(data.gap) == "number" then
		return string.format("-%.2f  %s behind", math.abs(data.gap), who(data.behindName, data.behindIsBot)), "ahead"
	end
	if type(data.gatePlace) ~= "number" then
		return nil
	end
	if not data.aheadName or type(data.aheadGap) ~= "number" then
		return string.format("P%d AT THIS GATE", data.gatePlace), "lead"
	end
	return string.format("+%.2f  to %s (P%d)", math.abs(data.aheadGap), who(data.aheadName, data.aheadIsBot), data.gatePlace - 1), "behind"
end

function RaceHUD:ShowGap(text, tone)
	if not self.gapChip then
		-- v41 (owner clip): directly under the callout lane (CHECKPOINT n / N sits at 112-156),
		-- on its own pill, so the two never overlap
		self.gapChip = UIKit.label(self.root, { Name = "GateGap", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 162), Size = UDim2.fromOffset(300, 28), TextScaled = false, TextSize = 18, Font = Enum.Font.GothamBlack, TextStrokeTransparency = 1, BackgroundColor3 = UIKit.Colors.Surface, BackgroundTransparency = 0.3, Visible = false })
		UIKit.corner(self.gapChip, 0.5)
	end
	self.gapChip.Text = text
	self.gapChip.TextColor3 = tone == "behind" and palette.Coral or (tone == "ahead" and palette.Mint or palette.Yellow)
	self.gapChip.Visible = true -- the whole HUD hides with gui.Enabled
	self.gapUntil = os.clock() + 2.6
end

-- the rival marker: a small RIVAL tag over the marble just ahead of you at the last gate
function RaceHUD:SetRival(ball, text)
	if self.rivalTag then
		self.rivalTag:Destroy()
		self.rivalTag = nil
	end
	if not ball then
		return
	end
	local tag = Instance.new("BillboardGui")
	tag.Name = "TC_RivalTag"
	-- v41: smaller and no longer drawn through walls and signs
	tag.Size = UDim2.fromOffset(86, 20)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 4.2, 0)
	tag.AlwaysOnTop = false
	tag.MaxDistance = 180
	tag.LightInfluence = 0
	tag.Adornee = ball
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = palette.Coral
	label.TextStrokeTransparency = 0.4
	label.Text = text or "RIVAL"
	label.Parent = tag
	tag.Parent = self.gui.Parent or self.gui
	self.rivalTag = tag
	self.rivalUntil = os.clock() + 6
end

-- Lap feedback from the server: "LAP 2 / 3  1:04.2" and a distinct FINAL LAP cue (yellow)
function RaceHUD:FlashLap(lap, laps, lapSeconds)
	local final = lap == laps
	local text = final and "FINAL LAP" or string.format("LAP %d / %d", lap, laps)
	if lapSeconds then
		text = text .. "   " .. Utility.formatTime(lapSeconds)
	end
	self:Flash(text, final and palette.Yellow or palette.Cyan, final and 2.2 or 1.8)
end

-- Race strip position (Settings > Driving > Race HUD position): top centre or top left, so
-- the centre of the track can stay completely clear (brief 2026-11-26, RIVALS pattern)
function RaceHUD:SetAlign(align)
	if not self.stripMode then
		return
	end
	self.align = align
	local left = align == "Left"
	self.badge.AnchorPoint = left and Vector2.new(0, 0) or Vector2.new(0.5, 0)
	self.badge.Position = left and UDim2.fromOffset(14, 8) or UDim2.new(0.5, 0, 0, 8)
	self.progressBar.AnchorPoint = left and Vector2.new(0, 0) or self.progressBar.AnchorPoint
	if left then
		self.progressBar.Position = UDim2.fromOffset(14, 60)
	else
		self.progressBar.AnchorPoint = Vector2.new(0.5, 0)
		self.progressBar.Position = UDim2.new(0.5, 0, 0, 60)
	end
	self:_placeUnderStrip()
end

function RaceHUD:SetDensity(density)
	self.density = density
end

-- the course being raced (countdown cue says which one)
function RaceHUD:SetCourseName(name)
	self.courseName = name
end

-- release push (pure): an overtake pop for a place change during the race (nil = none)
function RaceHUD.PlacePop(before, after)
	if type(before) ~= "number" or type(after) ~= "number" or before == after then
		return nil
	end
	if after < before then
		return string.format("+%d  ·  P%d", before - after, after), "Mint"
	end
	return string.format("-%d  ·  P%d", after - before, after), "Coral"
end

function RaceHUD:_placePop(text, tone)
	if not self.popLabel then
		self.popLabel = UIKit.label(self.root, { Name = "PlacePop", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 200, 0, 34), Size = UDim2.fromOffset(150, 30), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 24, TextStrokeTransparency = 0.35, Visible = false })
		self.popScale = UIKit.new("UIScale", { Scale = 1 }, self.popLabel)
	end
	UIKit.setText(self.popLabel, text)
	self.popLabel.TextColor3 = palette[tone] or palette.White
	self.popLabel.Visible = true
	self.popStart = os.clock()
end

-- release push: you won - a gold "VICTORY" with confetti raining down the screen (2 s);
-- Reduced Motion shows the word only
function RaceHUD:Victory(reduced)
	if not self.victory then
		local frame = UIKit.new("Frame", { Name = "Victory", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ClipsDescendants = true }, self.root)
		self.victory = frame
		self.victoryWord = UIKit.label(frame, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(600, 90), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 72, TextColor3 = palette.Yellow, TextStrokeTransparency = 0.2, Text = "VICTORY" })
		self.victoryScale = UIKit.new("UIScale", { Scale = 1 }, self.victoryWord)
		self.victoryBits = {}
		local colors = { palette.Yellow, palette.Coral, palette.Cyan, palette.Mint, palette.Violet, palette.White }
		for i = 1, 40 do
			local bit = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8 + (i % 3) * 3, 14), BorderSizePixel = 0, BackgroundColor3 = colors[(i % #colors) + 1] }, frame)
			self.victoryBits[i] = bit
		end
	end
	self.victory.Visible = true
	self.victoryStart = os.clock()
	self.victoryReduced = reduced == true
	for _, bit in ipairs(self.victoryBits) do
		bit.Visible = not reduced
	end
end

-- Pure: a confetti bit's screen position (scale) and rotation at time t
function RaceHUD.VictoryBit(i, t)
	local x = ((i * 37) % 100) / 100
	local fall = 0.45 + ((i * 13) % 7) / 14
	local y = -0.1 + t * fall + ((i * 7) % 10) / 40
	return x + math.sin(t * 3 + i) * 0.02, y, (t * 220 + i * 40) % 360
end

function RaceHUD:_stepPops()
	local now = os.clock()
	if self.popLabel and self.popStart then
		local t = now - self.popStart
		if t > 1.3 then
			self.popLabel.Visible = false
			self.popStart = nil
		else
			self.popScale.Scale = t < 0.12 and (0.6 + t / 0.12 * 0.7) or math.max(1, 1.3 - (t - 0.12) * 1.5)
		end
	end
	if self.victory and self.victoryStart then
		local t = now - self.victoryStart
		if t > 2.6 then
			self.victory.Visible = false
			self.victoryStart = nil
		else
			self.victoryScale.Scale = self.victoryReduced and 1 or (t < 0.2 and (0.4 + t * 4) or math.max(1, 1.2 - (t - 0.2)))
			self.victoryWord.TextTransparency = t > 2.1 and (t - 2.1) * 2 or 0
			if not self.victoryReduced then
				for i, bit in ipairs(self.victoryBits) do
					local x, y, rot = RaceHUD.VictoryBit(i, t)
					bit.Position = UDim2.fromScale(x, y)
					bit.Rotation = rot
				end
			end
		end
	end
end

function RaceHUD:Update(ctx)
	self:_stepPops()
	-- release push: overtake pops while racing (place from the live standings)
	local snap = self.snapshot
	if snap and snap.state == "Racing" and ctx and ctx.localUserId then
		local place
		for _, r in ipairs(snap.racers or {}) do
			if r.userId == ctx.localUserId and not r.finished and not r.eliminated then
				place = r.place
			end
		end
		if place and self.lastPlace and self.lastPlaceRound == snap.roundId then
			local text, tone = RaceHUD.PlacePop(self.lastPlace, place)
			if text then
				self:_placePop(text, tone)
			end
		end
		self.lastPlace, self.lastPlaceRound = place, snap.roundId
	elseif snap and snap.state ~= "Racing" then
		self.lastPlace = nil
	end
	if self.modeChip then
		local text, tone = RaceHUD.ModeChipText(self.snapshot, ctx and ctx.localUserId)
		self.modeChip.Visible = text ~= nil and self.snapshot ~= nil and self.snapshot.state == "Racing"
		if text then
			UIKit.setText(self.modeChip, text)
			self.modeChip.TextColor3 = palette[tone] or palette.Yellow
			self.modeChip.Size = UDim2.fromOffset(#text > 20 and 210 or 150, 20)
		end
	end
	if self.gapChip and self.gapUntil and os.clock() > self.gapUntil then
		self.gapChip.Visible = false
		self.gapUntil = nil
	end
	if self.rivalTag and (not self.rivalTag.Adornee or not self.rivalTag.Adornee.Parent or (self.rivalUntil and os.clock() > self.rivalUntil)) then
		self:SetRival(nil)
	end
	local snap = self.snapshot
	if not snap then
		UIKit.setText(self.status, "CONNECTING...")
		return
	end
	local now = ctx.now
	local me = self:GetLocalEntry()
	local racing = me ~= nil and (snap.state == S.Racing or snap.state == S.Countdown or snap.state == S.Preparing)
	local left = remaining(snap, now)
	local status, sub = "", ""

	if snap.state == S.Lobby or snap.state == S.Boot then
		status, sub = "WAITING FOR RACERS", "Roll down the practice chute"
	elseif snap.state == S.Intermission then
		status = "NEXT RACE  " .. Utility.formatTime(left or 0):gsub("%.%d+$", "")
		-- owner request 2026-11-25: the timer keeps running with "Waiting for players" under it
		-- until the race is full; then READY can start it early
		if snap.readyOpen then
			sub = string.format("Race full - tap READY to start now (%d/%d ready)", snap.readyCount or 0, snap.queuedCount or 0)
		else
			sub = string.format("Waiting for players (%d/%d)", snap.queuedCount or 0, snap.raceCapacity or 16)
		end
		if not ctx.queued then
			sub = sub .. " - tap JOIN RACE to race"
		end
	elseif snap.state == S.Preparing then
		status, sub = "GET READY", me and "" or "Racers to the grid" -- one title + the countdown cue
		if self.stripMode and self.courseName then
			status = string.upper(self.courseName) -- one cue: the course actually selected
		end
	elseif snap.state == S.Countdown then
		status, sub = "GET READY", me and "" or "Race starting"
		if self.stripMode and self.courseName then
			status = string.upper(self.courseName)
		end
	elseif snap.state == S.Racing then
		local elapsed = snap.raceStartedAt and (now - snap.raceStartedAt) or 0
		if me and me.finished then
			status = "FINISHED  " .. UIKit.ordinal(me.place)
			sub = me.seconds and Utility.formatTime(me.seconds) or ""
		elseif me then
			status = Utility.formatTime(elapsed)
			sub = "" -- one clock: the deadline chip appears only when it is actionable
		else
			status = "RACE IN PROGRESS  " .. Utility.formatTime(elapsed):gsub("%.%d+$", "")
			sub = ctx.queued and "You're in the next race - SPECTATE to watch" or "Sitting out - SPECTATE to watch"
		end
	elseif snap.state == S.Results then
		status, sub = "RESULTS", "Next race soon"
	elseif snap.state == S.Cleanup then
		status, sub = "NEXT RACE SOON", ""
	end
	if ctx.spectatingName then
		sub = "SPECTATING  " .. ctx.spectatingName .. "   (PREV / NEXT to switch)"
	end
	local stripRacing = self.stripMode and snap.state == S.Racing and me ~= nil and not me.finished
	if stripRacing then
		-- the strip carries place / time / checkpoint; the big status line stays clear of the track
		UIKit.setText(self.stripTime, status)
		status = ""
		sub = self.density == "Compact" and "" or sub
	end
	UIKit.setText(self.status, status)
	UIKit.setText(self.sub, sub)
	self.sub.Visible = not (self.density == "Compact" and snap.state == S.Racing and me ~= nil)

	-- placement + checkpoint chip
	self.badge.Visible = racing and snap.state == S.Racing and me ~= nil
	self:_updateLaps(snap, me, now, left)
	if self.badge.Visible then
		UIKit.setText(self.place, self.stripMode and ("P" .. tostring(me.place or "-")) or UIKit.ordinal(me.place))
		UIKit.setText(self.placeOf, (self.stripMode and "/ " or "of ") .. #snap.racers)
		if self.stripMode and me.finished then
			UIKit.setText(self.stripTime, me.seconds and Utility.formatTime(me.seconds) or "")
		end
		UIKit.setText(self.checkpoint, me.finished and "FINISHED" or string.format("CP %d / %d", me.checkpoint, snap.checkpointTotal))
	end

	self.progressBar.Visible = ctx.progress ~= nil and snap.state == S.Racing and me ~= nil and not me.finished
	if self.progressBar.Visible then
		local f = math.clamp(ctx.progress, 0, 1)
		self.progressFill.Size = UDim2.fromScale(f, 1)
		self.youDot.Position = UDim2.fromScale(f, 0.5)
		for i, dot in ipairs(self.rivalDots) do
			local rf = ctx.rivals and ctx.rivals[i]
			dot.Visible = rf ~= nil and self.density ~= "Compact"
			if rf then
				dot.Position = UDim2.fromScale(math.clamp(rf, 0, 1), 0.5)
			end
		end
	end

	-- 3-2-1-GO from the shared server clock
	local countdownText = nil
	if me and snap.state == S.Countdown and left then
		countdownText = tostring(math.max(1, math.ceil(left)))
	elseif me and snap.state == S.Racing and snap.raceStartedAt and now - snap.raceStartedAt < RaceConfig.Timers.GoBannerSeconds then
		countdownText = "GO!"
	end
	self.countdown.Visible = countdownText ~= nil
	if countdownText ~= nil then
		UIKit.LaneClaim(self.countdown)
	end
	if countdownText then
		if countdownText ~= self.lastCountdown then
			UIKit.Punch(self.countdown, countdownText == "GO!" and 1.8 or 1.55, 0.4) -- each number lands with a punch
		end
		UIKit.setText(self.countdown, countdownText)
		self.countdown.TextColor3 = countdownText == "GO!" and palette.Mint or palette.White
	end

	self.lastCountdown = countdownText
	if self.flash.Visible and os.clock() > self.flashUntil then
		self.flash.Visible = false
	end
	self.stuck.Visible = ctx.stuck == true
	if ctx.stuck then
		UIKit.setText(self.stuck, RECOVER_HINT[ctx.device] or RECOVER_HINT.KeyboardMouse)
	end

	-- standings list
	local showList = self.standingsVisible and #(snap.racers or {}) > 0
	self.list.Visible = showList
	if showList then
		local bots = 0
		for _, entry in ipairs(snap.racers) do
			if entry.isBot then
				bots = bots + 1
			end
		end
		UIKit.setText(self.standingsTitle, bots > 0 and string.format("STANDINGS  ·  %d RACERS (%d BOTS)", #snap.racers, bots) or string.format("STANDINGS  ·  %d RACERS", #snap.racers))
		for i, row in ipairs(self.rows) do
			local entry = snap.racers[i]
			if entry then
				local detail
				if entry.finished then
					detail = entry.seconds and Utility.formatTime(entry.seconds) or "FIN"
				elseif entry.dnf then
					detail = "DNF"
				elseif self.TD and self.raceLayout and (snap.laps or 1) > 1 then
					local lap = self.TD.LapState(self.raceLayout, entry.checkpoint or 0, snap.laps)
					detail = "LAP " .. lap
				else
					detail = "CP " .. entry.checkpoint
				end
				local tag = entry.isBot and "BOT  " or ""
				UIKit.setText(row, string.format("%d. %s%s   %s", entry.place, tag, entry.name, detail))
				row.TextColor3 = entry.userId == self.localUserId and palette.Yellow or palette.White
				row.Visible = true
			else
				row.Visible = false
			end
		end
	end
end

function RaceHUD:Destroy()
	self.maid:Cleanup()
end

return RaceHUD
