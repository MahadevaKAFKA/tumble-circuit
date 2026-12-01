--[[
	LiveOpsController (release push 4, 2026-12-01) — the client side of the daily login streak,
	the one-time hub tips and friend invites.

	* DAILY card: 7 tiles (days 1-6 Coins, day 7 Coins + the Seven-Day Spark trail the first
	  time); opens by itself when the server grants today's reward (ProgressionNotice "Daily"),
	  or from MORE > DAILY. Today's tile pops and a +Coins counter rises (Reduced Motion: still).
	* Tips: one at a time, in the hub only (never while you're on the grid or racing), at most
	  one every 75 s, each shown once (the server keeps the seen list).
	* INVITE (MORE drawer): Roblox's own friend-invite prompt (SocialService), if this account
	  may send invites. Nothing is rewarded for inviting.
	The controller listens to its own remotes, so the bootstrap only builds it.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared:WaitForChild("Catalog"))
local DailyRewards = require(Shared:WaitForChild("DailyRewards"))
local Onboarding = require(Shared:WaitForChild("Onboarding"))
local LiveEvents = require(Shared:WaitForChild("LiveEvents"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local ItemSwatch = require(script.Parent:WaitForChild("ItemSwatch"))

local palette = UIKit.Palette

local LiveOps = {}
LiveOps.__index = LiveOps
LiveOps.HintGap = 75 -- seconds between tips
LiveOps.FirstHintAfter = 10 -- seconds after joining
LiveOps.BusyStates = { Preparing = true, Countdown = true, Racing = true }

-- Pure: the text on a day tile
function LiveOps.TileText(cell, ownsItem)
	local top = string.format("DAY %d", cell.slot)
	local mid = string.format("+%d", cell.coins)
	local bottom = "COINS"
	if cell.item and not ownsItem then
		bottom = "+ TRAIL"
	end
	return top, mid, bottom
end

-- Pure: the header line ("DAY 3 OF 7  ·  STREAK 10  ·  BEST 12")
function LiveOps.Header(slot, streak, best)
	local text = string.format("DAY %d OF %d  ·  STREAK %d", slot, DailyRewards.Length, streak or 0)
	if best and best > (streak or 0) then
		text = text .. string.format("  ·  BEST %d", best)
	end
	return text
end

-- Pure: may a tip be shown now? busy = on the grid / racing; open = a card is open
function LiveOps.CanHint(now, joinedAt, lastHintAt, busy, open)
	return not busy and not open and now - joinedAt >= LiveOps.FirstHintAfter and (lastHintAt == nil or now - lastHintAt >= LiveOps.HintGap)
end

function LiveOps.new(deps)
	local self = setmetatable({}, LiveOps)
	LiveOps.Current = self -- the bootstrap reads the drawer buttons from here (no new locals there)
	self.remotes = deps.remotes
	self.toast = deps.toast
	self.player = Players.LocalPlayer
	self.profile = nil
	self.owned = {}
	self.seen = {}
	self.busy = false
	self.reduced = false
	self.joinedAt = os.clock()
	self.lastHintAt = nil
	local gui, root, maid = UIKit.screen("TumbleLiveOps", 24)
	self.gui, self.root, self.maid = gui, root, maid

	-- MORE drawer entries (MatchUI adopts them) --------------------------------------------
	self.dailyButton = UIKit.button(root, { Name = "Daily", Size = UDim2.fromOffset(121, 44), Text = "DAILY", Visible = false }, palette.Yellow)
	maid:Give(self.dailyButton.Activated:Connect(function()
		self:OpenDaily(nil)
	end))
	self.inviteButton = UIKit.button(root, { Name = "Invite", Size = UDim2.fromOffset(121, 44), Text = "INVITE", Visible = false }, palette.Mint)
	maid:Give(self.inviteButton.Activated:Connect(function()
		self:Invite()
	end))
	-- release push 6: promo codes
	self.codesButton = UIKit.button(root, { Name = "Codes", Size = UDim2.fromOffset(121, 44), Text = "CODES", Visible = false }, palette.Violet)
	maid:Give(self.codesButton.Activated:Connect(function()
		self:OpenCodes()
	end))
	local codes = UIKit.panel(root, { Name = "CodesCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(440, 210), Visible = false, ZIndex = 20 })
	self.codesCard = codes
	UIKit.Title(codes, { Position = UDim2.fromOffset(20, 12), Size = UDim2.fromOffset(300, 30), Text = "CODES" })
	UIKit.label(codes, { Position = UDim2.fromOffset(20, 44), Size = UDim2.fromOffset(400, 18), Font = Enum.Font.Gotham, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Codes come with updates and milestones. Each works once." })
	local closeCodes = UIKit.button(codes, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(44, 36), Text = "X" }, palette.White)
	maid:Give(closeCodes.Activated:Connect(function()
		UIKit.Show(self.codesCard, false, "Pop", 0.15)
	end))
	self.codeBox = UIKit.new("TextBox", { Name = "PromoCodeBox", Position = UDim2.fromOffset(20, 76), Size = UDim2.fromOffset(260, 46), PlaceholderText = "TYPE A CODE", Text = "", ClearTextOnFocus = false, TextSize = 20, TextScaled = false, Font = Enum.Font.GothamBold, TextColor3 = palette.White, PlaceholderColor3 = Color3.fromRGB(150, 160, 180), BackgroundColor3 = Color3.fromRGB(20, 26, 40), BackgroundTransparency = 0.1 }, codes)
	UIKit.new("UICorner", { CornerRadius = UDim.new(0, 8) }, self.codeBox)
	self.redeem = UIKit.button(codes, { Name = "Redeem", Position = UDim2.fromOffset(292, 76), Size = UDim2.fromOffset(128, 46), Text = "REDEEM" }, palette.Violet)
	maid:Give(self.redeem.Activated:Connect(function()
		self:Redeem()
	end))
	maid:Give(self.codeBox.FocusLost:Connect(function(enter)
		if enter then
			self:Redeem()
		end
	end))
	self.codeResult = UIKit.label(codes, { Position = UDim2.fromOffset(20, 134), Size = UDim2.fromOffset(400, 54), TextWrapped = true, Font = Enum.Font.GothamBold, TextScaled = false, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })

	-- release push 6: the weekend event chip (hub only; hidden on the grid / in a race)
	self.eventChip = UIKit.label(root, { Name = "EventChip", Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(270, 30), Font = Enum.Font.GothamBlack, TextScaled = false, TextSize = 14, TextColor3 = palette.Yellow, BackgroundColor3 = UIKit.Colors.Surface, BackgroundTransparency = 0.25, Text = "", Visible = false })
	UIKit.new("UICorner", { CornerRadius = UDim.new(0, 8) }, self.eventChip)

	-- DAILY card ---------------------------------------------------------------------------
	local card = UIKit.panel(root, { Name = "DailyCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(600, 290), Visible = false, ZIndex = 20 })
	self.card = card
	UIKit.Title(card, { Position = UDim2.fromOffset(20, 12), Size = UDim2.fromOffset(400, 30), Text = "DAILY STREAK" })
	self.header = UIKit.label(card, { Position = UDim2.fromOffset(20, 44), Size = UDim2.fromOffset(560, 18), Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	local close = UIKit.button(card, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(44, 36), Text = "X" }, palette.White)
	maid:Give(close.Activated:Connect(function()
		self:CloseDaily()
	end))
	self.tiles = {}
	for i = 1, DailyRewards.Length do
		local tile = UIKit.new("Frame", { Name = "Day" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(20 + 39 + (i - 1) * 81, 136), Size = UDim2.fromOffset(74, 108), BackgroundColor3 = UIKit.Colors.Raised, BorderSizePixel = 0 }, card)
		UIKit.new("UICorner", { CornerRadius = UDim.new(0, 10) }, tile)
		local stroke = UIKit.new("UIStroke", { Thickness = 2, Color = palette.Yellow, Transparency = 1 }, tile)
		local scale = UIKit.new("UIScale", { Scale = 1 }, tile)
		local top = UIKit.label(tile, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, Text = "" })
		local art = UIKit.new("Frame", { Position = UDim2.fromOffset(17, 24), Size = UDim2.fromOffset(40, 34), BackgroundTransparency = 1 }, tile)
		local mid = UIKit.label(tile, { Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, 24), Font = Enum.Font.GothamBlack, TextColor3 = palette.Yellow, Text = "" })
		local bottom = UIKit.label(tile, { Position = UDim2.fromOffset(0, 84), Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, TextColor3 = UIKit.Colors.Muted, Text = "" })
		self.tiles[i] = { frame = tile, stroke = stroke, scale = scale, top = top, art = art, mid = mid, bottom = bottom }
	end
	self.gain = UIKit.label(card, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(300, 214), Size = UDim2.fromOffset(300, 30), Font = Enum.Font.GothamBlack, TextColor3 = palette.Yellow, Text = "", TextStrokeTransparency = 0.4 })
	self.note = UIKit.label(card, { Position = UDim2.fromOffset(20, 234), Size = UDim2.fromOffset(400, 40), TextWrapped = true, Font = Enum.Font.Gotham, TextColor3 = UIKit.Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	self.ok = UIKit.button(card, { Name = "Collect", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -14), Size = UDim2.fromOffset(150, 44), Text = "NICE!" }, palette.Yellow)
	maid:Give(self.ok.Activated:Connect(function()
		self:CloseDaily()
	end))

	-- Tip card (bottom left) ---------------------------------------------------------------
	local tip = UIKit.panel(root, { Name = "TipCard", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -100), Size = UDim2.fromOffset(360, 118), Visible = false, ZIndex = 15 })
	self.tip = tip
	local bar = UIKit.new("Frame", { Size = UDim2.new(0, 4, 1, 0), BorderSizePixel = 0, BackgroundColor3 = palette.Cyan }, tip)
	bar.Name = "AccentBar"
	self.tipTitle = UIKit.label(tip, { Position = UDim2.fromOffset(16, 8), Size = UDim2.fromOffset(330, 18), Font = Enum.Font.GothamBlack, TextColor3 = palette.Cyan, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	self.tipText = UIKit.label(tip, { Position = UDim2.fromOffset(16, 28), Size = UDim2.fromOffset(330, 42), TextWrapped = true, Font = Enum.Font.Gotham, TextScaled = false, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "" })
	self.tipOk = UIKit.button(tip, { Name = "GotIt", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Size = UDim2.fromOffset(110, 34), Text = "GOT IT" }, palette.White)
	self.tipAction = UIKit.button(tip, { Name = "TipAction", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -128, 1, -8), Size = UDim2.fromOffset(110, 34), Text = "INVITE", Visible = false }, palette.Mint)
	maid:Give(self.tipOk.Activated:Connect(function()
		UIKit.Show(self.tip, false, "FromBelow", 0.15)
	end))
	maid:Give(self.tipAction.Activated:Connect(function()
		UIKit.Show(self.tip, false, "FromBelow", 0.15)
		self:Invite()
	end))

	-- remotes ------------------------------------------------------------------------------
	local r = self.remotes
	maid:Give(r.ProfileState.OnClientEvent:Connect(function(p)
		if type(p) ~= "table" then
			return
		end
		self.profile = p
		self.reduced = type(p.settings) == "table" and p.settings.reducedMotion == true
		for _, id in ipairs(type(p.hintsSeen) == "table" and p.hintsSeen or {}) do
			if not table.find(self.seen, id) then
				self.seen[#self.seen + 1] = id
			end
		end
	end))
	maid:Give(r.ProgressionNotice.OnClientEvent:Connect(function(data)
		if type(data) == "table" and data.kind == "Daily" and type(data.slot) == "number" then
			self:OpenDaily(data)
		elseif type(data) == "table" and data.kind == "Code" then
			self:_codeResult(data.ok == true, tostring(data.text or ""))
		end
	end))
	maid:Give(r.CosmeticState.OnClientEvent:Connect(function(state)
		if type(state) == "table" and type(state.owned) == "table" then
			self.owned = {}
			for _, id in ipairs(state.owned) do
				self.owned[id] = true
			end
		end
	end))
	maid:Give(r.RoundSnapshot.OnClientEvent:Connect(function(snap)
		if type(snap) ~= "table" then
			return
		end
		local busy = false
		if LiveOps.BusyStates[snap.state] then
			for _, racer in ipairs(snap.racers or {}) do
				if racer.userId == self.player.UserId and not racer.finished and not racer.eliminated then
					busy = true
				end
			end
		end
		self.busy = busy
		if busy and self.tip.Visible then
			self.tip.Visible = false
		end
		if busy then
			self.eventChip.Visible = false
		end
	end))
	-- tips are checked every 2 s (cheap: a few table reads)
	maid:Give(task.spawn(function()
		while true do
			task.wait(2)
			self:_maybeHint()
		end
	end))
	return self
end

function LiveOps:_render(slot, streak, best, claimedNow)
	UIKit.setText(self.header, LiveOps.Header(slot, streak, best))
	for i, t in ipairs(self.tiles) do
		local def = DailyRewards.Track[i]
		local cell = { slot = i, coins = def.coins, item = def.item }
		local top, mid, bottom = LiveOps.TileText(cell, def.item and self.owned[def.item] and not (claimedNow and i == slot))
		UIKit.setText(t.top, top)
		UIKit.setText(t.mid, mid)
		UIKit.setText(t.bottom, bottom)
		for _, child in ipairs(t.art:GetChildren()) do
			child:Destroy()
		end
		if def.item then
			ItemSwatch.Draw(t.art, def.item)
		else
			UIKit.label(t.art, { Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack, TextColor3 = palette.Yellow, Text = "$" })
		end
		local done = i < slot or (i == slot and claimedNow ~= nil)
		t.frame.BackgroundTransparency = (i > slot) and 0.35 or 0
		t.stroke.Transparency = i == slot and 0 or 1
		t.top.TextColor3 = done and palette.Mint or UIKit.Colors.Muted
		if done then
			UIKit.setText(t.top, "DONE")
		end
	end
end

-- data = the server's Daily notice (just claimed) or nil (view from MORE > DAILY)
function LiveOps:OpenDaily(data)
	local slot, streak, best = 1, 0, 0
	if data then
		slot, streak, best = data.slot, data.streak or data.slot, data.best or data.streak
	elseif self.profile and type(self.profile.daily) == "table" then
		local d = self.profile.daily
		local state = { lastDay = d.lastDay or 0, streak = d.streak or 0, best = d.best or 0 }
		local today = d.today or DailyRewards.Today(os.time())
		slot = DailyRewards.Next(state, today)
		streak, best = state.streak, state.best
	end
	self:_render(slot, streak, best, data)
	if data then
		local item = data.item and Catalog.Get(data.item)
		UIKit.setText(self.note, item and ("New trail unlocked: " .. item.Name .. ". Equip it in the GARAGE.") or (data.reset and "Your streak restarted at day 1. Come back tomorrow for day 2." or "Come back tomorrow to keep the streak going."))
		self.ok.Text = "NICE!"
	else
		UIKit.setText(self.note, "A reward every day you join. Miss one day and the streak is safe; miss two in a row and it restarts.")
		UIKit.setText(self.gain, "")
		self.ok.Text = "CLOSE"
	end
	self.tip.Visible = false
	UIKit.Show(self.card, true, "Pop", 0.2)
	if data then
		self:_celebrate(slot, data.coins or 0)
	end
end

function LiveOps:_celebrate(slot, coins)
	local tile = self.tiles[slot]
	if self.reduced or not tile then
		UIKit.setText(self.gain, string.format("+%d COINS", coins))
		return
	end
	local started = os.clock()
	self.celebrating = true
	task.spawn(function()
		while self.celebrating and self.card.Visible do
			local t = os.clock() - started
			if t > 1.4 then
				break
			end
			tile.scale.Scale = t < 0.18 and (1 + t / 0.18 * 0.25) or math.max(1, 1.25 - (t - 0.18) * 0.8)
			local shown = math.floor(coins * math.clamp(t / 0.8, 0, 1) + 0.5)
			UIKit.setText(self.gain, string.format("+%d COINS", shown))
			self.gain.Position = UDim2.fromOffset(300, 214 - math.min(t, 0.4) * 20)
			task.wait()
		end
		tile.scale.Scale = 1
		UIKit.setText(self.gain, string.format("+%d COINS", coins))
	end)
end

function LiveOps:CloseDaily()
	self.celebrating = false
	UIKit.Show(self.card, false, "Pop", 0.15)
end

function LiveOps:Invite()
	local okCan, can = pcall(function()
		return SocialService:CanSendGameInviteAsync(self.player)
	end)
	if okCan and can then
		local okPrompt = pcall(function()
			SocialService:PromptGameInvite(self.player)
		end)
		if okPrompt then
			return
		end
	end
	if self.toast then
		self.toast("Invites aren't available for this account right now", 3)
	end
end

function LiveOps:OpenCodes()
	UIKit.setText(self.codeResult, "")
	self.tip.Visible = false
	UIKit.Show(self.codesCard, true, "Pop", 0.2)
end

function LiveOps:Redeem()
	local text = self.codeBox.Text
	if text == "" then
		self:_codeResult(false, "Type a code first")
		return
	end
	if self.redeemWait and os.clock() < self.redeemWait then
		return
	end
	self.redeemWait = os.clock() + 2.1
	UIKit.setText(self.codeResult, "CHECKING...")
	self.codeResult.TextColor3 = UIKit.Colors.Muted
	pcall(function()
		self.remotes.RequestRedeemCode:FireServer(string.sub(text, 1, 30))
	end)
end

function LiveOps:_codeResult(ok, text)
	UIKit.setText(self.codeResult, text)
	self.codeResult.TextColor3 = ok and palette.Mint or palette.Coral
	if ok then
		self.codeBox.Text = ""
		UIKit.Punch(self.codeResult, 1.2, 0.3)
	end
end

-- Pure: the event chip's text ("WEEKEND RUSH · 2x SEASON XP · ENDS IN 1D 4H") or nil
function LiveOps.EventText(now)
	local event, endsAt = LiveEvents.Active(now)
	if not event then
		return nil
	end
	return string.format("%s  ·  %s  ·  %s", event.title, event.text, LiveEvents.EndsIn(endsAt - now))
end

function LiveOps:_maybeHint()
	local eventText = LiveOps.EventText(workspace:GetServerTimeNow())
	self.eventChip.Visible = eventText ~= nil and not self.busy
	if eventText then
		UIKit.setText(self.eventChip, eventText)
	end
	if not self.profile or self.tip.Visible then
		return
	end
	if not LiveOps.CanHint(os.clock(), self.joinedAt, self.lastHintAt, self.busy, self.card.Visible or self.codesCard.Visible) then
		return
	end
	local hint = Onboarding.Next(self.profile, self.seen)
	if not hint then
		return
	end
	self.lastHintAt = os.clock()
	self.seen[#self.seen + 1] = hint.id
	pcall(function()
		self.remotes.RequestHintSeen:FireServer(hint.id)
	end)
	UIKit.setText(self.tipTitle, hint.title)
	UIKit.setText(self.tipText, hint.text)
	self.tipAction.Visible = hint.action == "invite"
	UIKit.Show(self.tip, true, "FromBelow", 0.2)
end

function LiveOps:Destroy()
	self.celebrating = false
	self.maid:Cleanup()
end

return LiveOps
