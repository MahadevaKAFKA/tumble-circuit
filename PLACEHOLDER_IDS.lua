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
		-- 2026-12-01: Roblox-uploaded audio from the Creator Store (creator "Roblox", free for any
		-- experience), picked by name and length; not yet checked by ear in the game.
		RunStart = "rbxassetid://17208361335", -- Roblox GUI - Notification High
		Finish = "rbxassetid://12222253", -- victory.wav
		BumperKick = "rbxassetid://16480574637", -- Roblox_Pinball_Bumper_Full_01
		Respawn = "rbxassetid://12222200", -- swoosh.wav
		Checkpoint = "rbxassetid://12221990", -- electronicpingshort.wav
		UIClick = "rbxassetid://15675059323", -- Roblox_UI_Bright_Click
		-- 2026-11-26 speed feel (a looped roll + short distinct cues)
		Roll = "rbxassetid://16480554368", -- Roblox_Pinball_Rolling_Single_Loop_01 (looped; pitch and volume follow speed)
		Boost = "rbxassetid://15674975792", -- Roblox_UI_Whoosh_03
		Shield = "rbxassetid://15675043410", -- Roblox_UI_Tonal_Stinger
		Land = "rbxassetid://12221944", -- bass.wav
	},
	Music = {
		Practice = "rbxassetid://15675069601", -- Roblox_UI_Loop_Calm_Music (1:35 loop)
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
		-- created 2026-12-01 in the Creator Dashboard, OFF SALE with no price (owner approved
		-- creating them; prices and sales stay the owner's call)
		CoinsPouch = 3738003613, -- 400 Coins
		CoinsCrate = 3738003736, -- 900 Coins
		CoinsVault = 3738003834, -- 2,000 Coins
		CoinsTreasury = 3738003921, -- 4,500 Coins
	},
	-- D: Founder's Style Pack (a permanent Game Pass)
	GamePasses = {
		-- FounderPack = <id>,
		-- 2026-11-27 launch catalog (permanent passes; create them, paste the ids, then the
		-- owner switches ShopConfig.Flags.PaidOffers on - see docs/SHOP.md)
		-- created 2026-12-01, OFF SALE with no price
		Gridline = 2104096403,
		ReactorGlass = 2105596376,
		AfterburnRibbon = 2105044367,
		VictoryPulse = 2104312385,
		PitCrewPack = 2105056367,
	},
	-- D2: paid random capsules. OFF. Changing this needs the owner's explicit, informed decision.
	-- Release push 4: the only paid route to a case is Coins bought in a Coin pack, and only
	-- where Roblox's PolicyService allows paid random items for that player (Wallet.lua).
	ENABLE_PAID_CAPSULES = false,
	-- Keys the code may ask for. Tests check that anything you fill in is well-formed.
	KnownSoundKeys = { "RunStart", "Finish", "BumperKick", "Respawn", "UIClick", "Checkpoint", "Roll", "Boost", "Shield", "Land" },
}
