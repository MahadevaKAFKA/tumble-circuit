--[[
	LiveOpsService (release push 4, 2026-12-01) — the daily login streak and the one-time hub
	tips.

	* Daily: claimed automatically a few seconds after your profile loads, and again if the UTC
	  day rolls over while you play (checked once a minute). Coins are EARNED Coins (they are
	  not from a purchase). Day 7 grants the Seven-Day Spark trail once. Nothing is claimed for
	  a read-only or unavailable profile (it couldn't be saved). The client gets a
	  ProgressionNotice { kind = "Daily", slot, streak, coins, item, reset, best }.
	* Hints: RequestHintSeen(id) records a valid Onboarding id (bounded list; rate limited).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared:WaitForChild("Catalog"))
local DailyRewards = require(Shared:WaitForChild("DailyRewards"))
local Onboarding = require(Shared:WaitForChild("Onboarding"))
local PromoCodes = require(Shared:WaitForChild("PromoCodes"))
local RoundProtocol = require(Shared:WaitForChild("RoundProtocol"))
local Utility = require(Shared:WaitForChild("Utility"))

local LiveOpsService = {}
LiveOpsService.__index = LiveOpsService
LiveOpsService.ClaimDelay = 4 -- seconds after the profile loads (the hub UI is up by then)
LiveOpsService.CheckEvery = 60

-- Pure: claim today's login reward on a profile (inside the caller's mutation)
function LiveOpsService.ClaimOn(data, today)
	data.daily = data.daily or DailyRewards.Default()
	local owned = {}
	for _, id in ipairs(data.cosmetics.owned) do
		owned[id] = true
	end
	local reward = DailyRewards.Claim(data.daily, today, function(id)
		return owned[id] == true
	end)
	if not reward then
		return nil
	end
	data.coins = data.coins + reward.coins
	if reward.item and Catalog.Get(reward.item) and not owned[reward.item] then
		table.insert(data.cosmetics.owned, reward.item)
	else
		reward.item = nil
	end
	return reward
end

function LiveOpsService.new(deps)
	local self = setmetatable({}, LiveOpsService)
	self.data = deps.data
	self.remotes = deps.remotes
	self.cosmetics = deps.cosmetics
	self.telemetry = deps.telemetry
	self.clock = deps.clock or os.time
	self.maid = Utility.Maid.new()
	return self
end

function LiveOpsService:_writable(player)
	local profile = self.data:GetProfile(player)
	return profile ~= nil and profile.status ~= "Loading" and profile.status ~= "Unavailable" and profile.status ~= "ReadOnly", profile
end

function LiveOpsService:Claim(player)
	local ok, profile = self:_writable(player)
	if not ok or not player.Parent then
		return nil
	end
	local today = DailyRewards.Today(self.clock())
	local _, _, claimable = DailyRewards.Next(profile.data.daily, today)
	if not claimable then
		return nil
	end
	local reward
	self.data:Update(player, function(data)
		reward = LiveOpsService.ClaimOn(data, today)
	end)
	if not reward then
		return nil
	end
	self.data:SaveSoon(player)
	if reward.item and self.cosmetics then
		self.cosmetics:SendState(player)
	end
	self.remotes.ProgressionNotice:FireClient(player, {
		kind = "Daily",
		slot = reward.slot,
		streak = reward.streak,
		best = profile.data.daily.best,
		coins = reward.coins,
		item = reward.item,
		reset = reward.reset,
		text = string.format("DAY %d  ·  +%d COINS", reward.slot, reward.coins),
	})
	if self.telemetry then
		self.telemetry:Economy(player, "Source", "Coins", reward.coins, profile.data.coins, "Daily:" .. reward.slot)
	end
	return reward
end

function LiveOpsService:MarkHint(player, id)
	local ok = self:_writable(player)
	if not ok or type(id) ~= "string" or not Onboarding.ById[id] then
		return false
	end
	local changed = false
	self.data:Update(player, function(data)
		data.hintsSeen = data.hintsSeen or {}
		changed = Onboarding.MarkSeen(data.hintsSeen, id)
	end)
	if changed then
		self.data:SaveSoon(player)
	end
	return changed
end

-- release push 6: promo codes (MORE > CODES). Result: ProgressionNotice { kind = "Code", ok, text }
function LiveOpsService:RedeemCode(player, text)
	local ok = self:_writable(player)
	local reward, reason
	if ok then
		self.data:Update(player, function(data)
			local owned = {}
			for _, id in ipairs(data.cosmetics.owned) do
				owned[id] = true
			end
			reward, reason = PromoCodes.RedeemOn(data, text, self.clock(), function(id)
				return owned[id] == true
			end)
			if reward and reward.item and Catalog.Get(reward.item) then
				table.insert(data.cosmetics.owned, reward.item)
			elseif reward then
				reward.item = nil
			end
		end)
	else
		reason = "Your progress isn't loaded yet - try again in a moment"
	end
	if reward then
		self.data:SaveSoon(player)
		if reward.item and self.cosmetics then
			self.cosmetics:SendState(player)
		end
		if self.telemetry then
			local profile = self.data:GetProfile(player)
			self.telemetry:Economy(player, "Source", "Coins", reward.coins, profile and profile.data.coins or 0, "Code:" .. reward.code)
		end
	end
	self.remotes.ProgressionNotice:FireClient(player, {
		kind = "Code",
		ok = reward ~= nil,
		text = reward and string.format("CODE %s  ·  +%d COINS", reward.code, reward.coins) or (reason or "That code didn't work"),
	})
	return reward, reason
end

function LiveOpsService:Start()
	local remote = self.remotes:FindFirstChild("RequestHintSeen")
	if remote then
		local limiter = Utility.RateLimiter.new(RoundProtocol.Remotes.RequestHintSeen.MinInterval)
		self.maid:Give(remote.OnServerEvent:Connect(function(player, id)
			if RoundProtocol.ValidateArgs("RequestHintSeen", id) and limiter:Try(player) then
				self:MarkHint(player, id)
			end
		end))
	end
	local codeRemote = self.remotes:FindFirstChild("RequestRedeemCode")
	if codeRemote then
		local codeLimiter = Utility.RateLimiter.new(RoundProtocol.Remotes.RequestRedeemCode.MinInterval)
		self.maid:Give(codeRemote.OnServerEvent:Connect(function(player, text)
			if RoundProtocol.ValidateArgs("RequestRedeemCode", text) and codeLimiter:Try(player) then
				self:RedeemCode(player, text)
			end
		end))
	end
	self.maid:Give(self.data.ProfileLoaded:Connect(function(player)
		task.delay(LiveOpsService.ClaimDelay, function()
			self:Claim(player)
		end)
	end))
	-- the UTC day can roll over mid-session
	task.spawn(function()
		while self.maid do
			task.wait(LiveOpsService.CheckEvery)
			for _, player in ipairs(Players:GetPlayers()) do
				pcall(function()
					self:Claim(player)
				end)
			end
		end
	end)
end

function LiveOpsService:Destroy()
	self.maid:Cleanup()
	self.maid = nil
end

return LiveOpsService
