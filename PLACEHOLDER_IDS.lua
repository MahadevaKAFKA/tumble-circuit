--[[
	PLACEHOLDER_IDS — mapped by Rojo to ReplicatedStorage.Shared.PlaceholderIds

	No asset IDs are invented. Every slot is nil (commented out) until the owner uploads or
	licenses an asset and pastes its id as "rbxassetid://<number>".
	Code treats a missing id as "silent / hidden" — the game is fully playable with this file as is.

	D: product / Game Pass ids live below, ALL nil until the owner creates them in the Creator
	Dashboard and pastes the number. A nil id = that offer shows "Not on sale yet" and cannot be
	bought. Nothing is purchasable with this file as shipped.
]]

return {
	Sounds = {
		-- RunStart = "rbxassetid://<id>",
		-- Finish = "rbxassetid://<id>",
		-- BumperKick = "rbxassetid://<id>",
		-- Respawn = "rbxassetid://<id>",
		-- Checkpoint = "rbxassetid://<id>",
		-- UIClick = "rbxassetid://<id>",
		-- 2026-11-26 speed feel (a looped roll + short distinct cues)
		-- Roll = "rbxassetid://<id>", -- looped; pitch and volume follow speed
		-- Boost = "rbxassetid://<id>",
		-- Shield = "rbxassetid://<id>",
		-- Land = "rbxassetid://<id>",
	},
	Music = {
		-- Practice = "rbxassetid://<id>",
	},
	-- D: optional direct-sale cosmetics (Developer Products). Number ids only, e.g. 1234567890.
	Products = {
		-- MarblePolishedCopper = <id>,
		-- MarbleQuantumChrome = <id>,
		-- MarblePhoenixEmber = <id>,
		-- TrailEmber = <id>,
		-- TrailRainbow = <id>,
		-- BurstLightning = <id>,
		-- EmoteRematch = <id>,
		-- SeasonPremium_S1 = <id>, -- season-keyed: only Season 1's premium lane
		-- LaunchSpringSnap = <id>, -- 2026-11-26 launch animations
		-- LaunchAfterimage = <id>,
		-- release push 4: Coin packs (consumable; also needs ShopConfig.Flags.CoinPacks and
		-- ENABLE_PAID_CAPSULES below - see docs/RELEASE_CHECKLIST.md)
		-- CoinsPouch = <id>,
		-- CoinsCrate = <id>,
		-- CoinsVault = <id>,
		-- CoinsTreasury = <id>,
	},
	-- D: Founder's Style Pack (a permanent Game Pass)
	GamePasses = {
		-- FounderPack = <id>,
		-- 2026-11-27 launch catalog (permanent passes; create them, paste the ids, then the
		-- owner switches ShopConfig.Flags.PaidOffers on - see docs/SHOP.md)
		-- Gridline = <id>,
		-- ReactorGlass = <id>,
		-- AfterburnRibbon = <id>,
		-- VictoryPulse = <id>,
		-- PitCrewPack = <id>,
	},
	-- D2: paid random capsules. OFF. Changing this needs the owner's explicit, informed decision.
	-- Release push 4: the only paid route to a case is Coins bought in a Coin pack, and only
	-- where Roblox's PolicyService allows paid random items for that player (Wallet.lua).
	ENABLE_PAID_CAPSULES = false,
	-- Keys the code may ask for. Tests check that anything you fill in is well-formed.
	KnownSoundKeys = { "RunStart", "Finish", "BumperKick", "Respawn", "UIClick", "Checkpoint", "Roll", "Boost", "Shield", "Land" },
}
