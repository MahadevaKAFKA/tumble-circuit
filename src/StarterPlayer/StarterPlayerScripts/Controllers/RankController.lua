--[[
	RankController (brief 3 E, 2026-11-26; release push 2026-12-01) — the Ranked card. Display +
	requests only; the server seals rounds and applies ratings.

	Shows: your emblem and rank ("GOLD II", "ELITE", "APEX #12", or placement progress), rating,
	the bar to the next division, season peak, the tier rewards (finish bursts, earned only),
	the Apex board (global top 10 of the season's top 100), the last result, and an honest wait
	note when there are not enough ranked players ("Casual races continue").
	After a ranked race: a short celebration when you're placed / promoted (emblem pop, rays,
	the reward you unlocked) or a quiet note when demoted. Opened from MORE > RANKED.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared:WaitForChild("Catalog"))
local RankRules = require(Shared:WaitForChild("RankRules"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local palette = UIKit.Palette

local Rank = {}
Rank.__index = Rank

-- Pure: the card's lines for a RankState payload
function Rank.Lines(state)
	if type(state) ~= "table" or not state.enabled then
		return { title = "RANKED", status = "Ranked is off.", detail = "", button = nil }
	end
	local title
	if state.tier == "Provisional" then
		title = string.format("PLACEMENT  %d / %d", state.placements or 0, state.placementRaces or RankRules.PlacementRaces)
	else
		title = string.format("%s  ·  %d", state.label or string.upper(state.tier or "?"), state.rating or 0)
	end
	local last = ""
	if type(state.last) == "table" then
		if state.last.pending then
			last = "Last race: result pending (saving) - nothing is lost."
		elseif type(state.last.delta) == "number" then
			last = string.format("Last race: %s%d rating%s", state.last.delta >= 0 and "+" or "", state.last.delta, state.last.change and ("  ·  " .. string.upper(state.last.change)) or "")
		end
	end
	local status = state.optIn and ("You're in Ranked. " .. (state.waitNote or "Your next race with enough ranked players counts.")) or "Ranked is opt-in. Casual races are unchanged."
	return {
		title = title,
		status = status,
		detail = string.format("Counts: your finishing order against the other ranked players (no bots, no abilities, no comeback boosts). Needs %d ranked players. Divisions I-III in every tier; Apex = the season's top %d.", state.minHumans or RankRules.MinHumans, RankRules.ApexSize),
		last = last,
		button = state.optIn and "LEAVE RANKED" or "JOIN RANKED",
	}
end

-- Pure: the celebration for a result (nil = none). { headline, sub, tone }
function Rank.Celebration(last)
	if type(last) ~= "table" or last.pending or not last.change then
		return nil
	end
	local reward = last.reward and Catalog.Get(last.reward)
	if last.change == "Placed" then
		return { headline = "PLACED  ·  " .. tostring(last.to), sub = reward and ("Unlocked: " .. reward.Name) or "Your season starts here", tone = "Mint" }
	elseif last.change == "Promoted" then
		return { headline = "PROMOTED  ·  " .. tostring(last.to), sub = reward and ("Unlocked: " .. reward.Name) or string.format("from %s", tostring(last.from)), tone = "Yellow" }
	elseif last.change == "Demoted" then
		return { headline = "DOWN TO " .. tostring(last.to), sub = "One good race and you're back", tone = "Coral" }
	end
	return nil
end

-- Draw a tier emblem in `parent` (a square holder): a diamond shield in the tier colour, an
-- inner core, division pips, rings from Platinum up, rays for Elite / Apex. Returns the holder.
function Rank.Emblem(parent, tierName, division, apex)
	local tier = RankRules.TierByName[tierName or ""]
	local color = tier and tier.Color or Color3.fromRGB(140, 146, 160)
	local holder = UIKit.new("Frame", { Name = "Emblem", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, parent)
	local index = tier and tier.Index or 0
	if index >= 6 or apex then
		for i = 0, 7 do
			UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.06, 0.98), Rotation = i * 22.5, BorderSizePixel = 0, BackgroundColor3 = apex and palette.Yellow or color, BackgroundTransparency = 0.35 }, holder)
		end
	end
	for r = 1, math.max(0, index - 3) do
		local ring = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78 + r * 0.1, 0.78 + r * 0.1), BackgroundTransparency = 1 }, holder)
		UIKit.corner(ring, 0.5)
		UIKit.new("UIStroke", { Color = color, Thickness = 2, Transparency = 0.15 * r }, ring)
	end
	local shield = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.58, 0.58), Rotation = 45, BorderSizePixel = 0, BackgroundColor3 = color }, holder)
	UIKit.corner(shield, 0.18)
	UIKit.new("UIStroke", { Color = palette.White, Thickness = 2, Transparency = 0.2 }, shield)
	UIKit.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.35), color:Lerp(Color3.new(0, 0, 0), 0.35)) }, shield)
	local core = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = palette.Ink, BackgroundTransparency = 0.35 }, shield)
	UIKit.corner(core, 0.2)
	for i = 1, division or 0 do
		UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (i - (division + 1) / 2) * 8, 0.86, 0), Size = UDim2.fromOffset(5, 5), Rotation = 45, BorderSizePixel = 0, BackgroundColor3 = palette.White }, holder)
	end
	return holder
end

function Rank.new(deps)
	local self = setmetatable({}, Rank)
	self.remotes = deps.remotes
	self.toast = deps.toast
	self.reducedMotion = false
	local gui, root, maid = UIKit.screen("TumbleRank", 24)
	self.gui, self.maid, self.root = gui, maid, root
	local panel = UIKit.panel(root, { Name = "Ranked", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(760, 380), Visible = false })
	self.panel = panel
	self.emblemBox = UIKit.new("Frame", { Name = "EmblemBox", Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1 }, panel)
	self.title = UIKit.Title(panel, { Position = UDim2.fromOffset(92, 18), Size = UDim2.fromOffset(380, 32), Text = "RANKED" })
	self.peak = UIKit.label(panel, { Position = UDim2.fromOffset(92, 50), Size = UDim2.fromOffset(380, 18), TextScaled = false, TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	local close = UIKit.button(panel, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(44, 36), Text = "X" }, palette.White)
	maid:Give(close.Activated:Connect(function()
		self:Close()
	end))
	local barBack = UIKit.new("Frame", { Position = UDim2.fromOffset(20, 86), Size = UDim2.fromOffset(452, 8), BackgroundColor3 = palette.White, BackgroundTransparency = 0.8, BorderSizePixel = 0 }, panel)
	self.bar = UIKit.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = palette.Mint, BorderSizePixel = 0 }, barBack)
	self.status = UIKit.label(panel, { Position = UDim2.fromOffset(20, 102), Size = UDim2.fromOffset(452, 40), TextWrapped = true, TextScaled = false, TextSize = 16, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	self.last = UIKit.label(panel, { Position = UDim2.fromOffset(20, 144), Size = UDim2.fromOffset(452, 20), TextScaled = false, TextSize = 15, Font = Enum.Font.GothamBold, TextColor3 = palette.Yellow, TextXAlignment = Enum.TextXAlignment.Left })
	self.detail = UIKit.label(panel, { Position = UDim2.fromOffset(20, 168), Size = UDim2.fromOffset(452, 70), TextWrapped = true, TextScaled = false, TextSize = 13, Font = Enum.Font.Gotham, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	-- tier reward strip: six small emblems, lit when earned
	UIKit.label(panel, { Position = UDim2.fromOffset(20, 240), Size = UDim2.fromOffset(452, 16), TextScaled = false, TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "SEASON REWARDS  ·  a finish burst for each tier you reach" })
	self.rewardSlots = {}
	for i, tier in ipairs(RankRules.Tiers) do
		local slot = UIKit.new("Frame", { Position = UDim2.fromOffset(20 + (i - 1) * 76, 258), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1 }, panel)
		Rank.Emblem(slot, tier.Name, nil, false)
		UIKit.label(panel, { Position = UDim2.fromOffset(4 + (i - 1) * 76, 298), Size = UDim2.fromOffset(72, 14), TextScaled = false, TextSize = 10, Font = Enum.Font.GothamBold, Text = string.upper(tier.Name) })
		self.rewardSlots[tier.Name] = slot
	end
	self.toggle = UIKit.Primary(UIKit.button(panel, { Name = "RankedToggle", Position = UDim2.fromOffset(20, 320), Size = UDim2.fromOffset(260, 46), Text = "JOIN RANKED" }, palette.Mint))
	maid:Give(self.toggle.Activated:Connect(function()
		local want = not (self.state and self.state.optIn)
		self.remotes.RequestRankedOptIn:FireServer(want)
	end))
	-- Apex board (right column)
	local board = UIKit.panel(panel, { Name = "ApexBoard", Position = UDim2.fromOffset(490, 60), Size = UDim2.fromOffset(252, 306), BackgroundColor3 = palette.NavyFloor, BackgroundTransparency = 0.15 })
	UIKit.label(board, { Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(228, 20), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 15, TextColor3 = palette.Yellow, TextXAlignment = Enum.TextXAlignment.Left, Text = "APEX  ·  SEASON TOP 10" })
	self.boardText = UIKit.label(board, { Position = UDim2.fromOffset(12, 34), Size = UDim2.fromOffset(228, 264), Font = Enum.Font.Code, TextScaled = false, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = "(open to load)" })
	-- the MORE-drawer entry (MatchUI adopts it)
	self.openButton = UIKit.button(root, { Name = "Ranked", Size = UDim2.fromOffset(121, 44), Text = "RANKED", Visible = false }, palette.Violet)
	maid:Give(self.openButton.Activated:Connect(function()
		self:Open()
	end))
	-- celebration overlay (placed / promoted / demoted)
	local cele = UIKit.new("Frame", { Name = "RankCelebration", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(420, 230), BackgroundTransparency = 1, Visible = false }, root)
	self.cele = cele
	self.celeRays = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 70), Size = UDim2.fromOffset(180, 180), BackgroundTransparency = 1 }, cele)
	for i = 0, 11 do
		UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.03, 1), Rotation = i * 15, BorderSizePixel = 0, BackgroundColor3 = palette.Yellow, BackgroundTransparency = 0.55 }, self.celeRays)
	end
	self.celeEmblem = UIKit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 70), Size = UDim2.fromOffset(110, 110), BackgroundTransparency = 1 }, cele)
	self.celeScale = UIKit.new("UIScale", { Scale = 1 }, self.celeEmblem)
	self.celeHead = UIKit.label(cele, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 134), Size = UDim2.fromOffset(420, 40), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 30, TextStrokeTransparency = 0.3, Text = "" })
	self.celeSub = UIKit.label(cele, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 178), Size = UDim2.fromOffset(420, 24), Font = Enum.Font.GothamBold, TextScaled = false, TextSize = 17, TextStrokeTransparency = 0.4, Text = "" })
	maid:Give(game:GetService("RunService").RenderStepped:Connect(function()
		self:_stepCelebration()
	end))
	maid:Give(self.remotes.RankState.OnClientEvent:Connect(function(state)
		self:_apply(state)
	end))
	return self
end

function Rank:_renderEmblem(state)
	for _, child in ipairs(self.emblemBox:GetChildren()) do
		child:Destroy()
	end
	if state.tier and state.tier ~= "Provisional" then
		Rank.Emblem(self.emblemBox, state.tier, state.division, state.apex ~= nil)
	else
		Rank.Emblem(self.emblemBox, nil, nil, false)
	end
end

function Rank:_renderBoard(state)
	if type(state.board) ~= "table" then
		self.boardText.Text = state.boardNote or "(open to load)"
		return
	end
	local rows = {}
	for _, r in ipairs(state.board) do
		rows[#rows + 1] = { rank = r.rank, userId = r.userId, rating = r.rating }
	end
	local function draw()
		local lines = {}
		if #rows == 0 then
			lines[1] = state.boardNote or "No placed players yet this season"
		end
		for _, r in ipairs(rows) do
			lines[#lines + 1] = string.format("%2d  %-12s %4d", r.rank or 0, string.sub(r.name or ("#" .. tostring(r.userId)), 1, 12), r.rating or 0)
		end
		if state.apex then
			lines[#lines + 1] = ""
			lines[#lines + 1] = string.format("YOU: APEX #%d", state.apex)
		end
		self.boardText.Text = table.concat(lines, "\n")
	end
	draw()
	task.spawn(function()
		for _, r in ipairs(rows) do
			local ok, name = pcall(function()
				return Players:GetNameFromUserIdAsync(r.userId)
			end)
			r.name = ok and name or nil
		end
		draw()
	end)
end

function Rank:_apply(state)
	if type(state) ~= "table" then
		return
	end
	local previous = self.state
	self.state = state
	local lines = Rank.Lines(state)
	self.title.Text = lines.title
	self.status.Text = lines.status
	self.detail.Text = lines.detail
	self.last.Text = lines.last or ""
	self.peak.Text = (state.peak and state.peak > 0) and string.format("SEASON PEAK %d  ·  %s", state.peak, RankRules.Label(state.peak, RankRules.PlacementRaces)) or "Season 1"
	self.bar.Size = UDim2.fromScale(state.tier == "Provisional" and math.clamp((state.placements or 0) / (state.placementRaces or 5), 0, 1) or (state.progress or 0), 1)
	local tier = RankRules.TierByName[state.tier or ""]
	self.bar.BackgroundColor3 = tier and tier.Color or palette.Mint
	self.toggle.Visible = lines.button ~= nil
	self.toggle.Text = lines.button or ""
	self.openButton.Text = state.optIn and "RANKED  ON" or "RANKED"
	self:_renderEmblem(state)
	self:_renderBoard(state)
	-- reward strip: lit when this tier's burst is earned (tier reached this season)
	local reached = tier and tier.Index or 0
	for name, slot in pairs(self.rewardSlots) do
		local t = RankRules.TierByName[name]
		local lit = t.Index <= reached
		for _, d in ipairs(slot:GetDescendants()) do
			if d:IsA("Frame") then
				d.BackgroundTransparency = lit and d.BackgroundTransparency or math.max(d.BackgroundTransparency, 0.7)
			end
		end
	end
	-- a new result after a race: celebration (placed / promoted / demoted) or one short toast
	local fresh = previous and type(state.last) == "table" and type(previous.last) == "table" and state.last.rating ~= previous.last.rating and not state.last.pending
	if not previous and type(state.last) == "table" and state.last.change then
		fresh = true
	end
	if fresh then
		local cele = Rank.Celebration(state.last)
		if cele then
			self:_celebrate(cele, state)
		elseif self.toast then
			self.toast(string.format("RANKED  %s%d  ·  %s", state.last.delta >= 0 and "+" or "", state.last.delta or 0, lines.title), 3)
		end
	end
end

function Rank:_celebrate(cele, state)
	for _, child in ipairs(self.celeEmblem:GetChildren()) do
		if not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	Rank.Emblem(self.celeEmblem, state.tier, state.division, state.apex ~= nil)
	self.celeHead.Text = cele.headline
	self.celeHead.TextColor3 = palette[cele.tone] or palette.Yellow
	self.celeSub.Text = cele.sub
	self.celeRays.Visible = cele.tone ~= "Coral"
	self.cele.Visible = true
	self.celeStart = os.clock()
	self.celeEnd = os.clock() + (cele.tone == "Coral" and 2.2 or 3.6)
end

-- Pure: the emblem pop (scale) and ray spin at time t (s) after a celebration starts
function Rank.CelePose(t, reduced)
	if reduced then
		return 1, 0
	end
	local scale
	if t < 0.25 then
		scale = 0.2 + 1.1 * (t / 0.25)
	elseif t < 0.45 then
		scale = 1.3 - 0.3 * ((t - 0.25) / 0.2)
	else
		scale = 1
	end
	return scale, t * 40
end

function Rank:_stepCelebration()
	if not self.celeEnd then
		return
	end
	local now = os.clock()
	if now >= self.celeEnd then
		self.cele.Visible = false
		self.celeEnd = nil
		return
	end
	local scale, spin = Rank.CelePose(now - self.celeStart, self.reducedMotion)
	self.celeScale.Scale = scale
	self.celeRays.Rotation = spin
end

function Rank:SetReducedMotion(on)
	self.reducedMotion = on == true
end

function Rank:Open()
	self.panel.Visible = true
	UIKit.Enter(self.panel, "FromBelow", 0.2)
	self.remotes.RequestRankedOptIn:FireServer(self.state and self.state.optIn == true or false) -- refresh (+ Apex board)
end

function Rank:Close()
	self.panel.Visible = false
end

function Rank:Destroy()
	self.maid:Cleanup()
end

return Rank
