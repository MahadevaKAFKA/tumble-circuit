--[[
	Wallet (release push, 2026-12-01) — Coins bought with Robux are tracked apart from earned
	Coins so that buying Coins can never buy an advantage or a random item where that isn't
	allowed:

	* data.coins is the whole balance; data.coinsBought is how much of it came from Coin packs.
	* Ability unlocks (gameplay) spend EARNED Coins only.
	* Cases (random cosmetics) may use bought Coins only where Roblox's PolicyService allows
	  paid random items for that player (ProductService.PaidRandomAllowed). Elsewhere a case
	  spends earned Coins only.
	* When bought Coins may be used, they are spent first, so earned Coins stay available for
	  ability unlocks.
	Coin packs themselves stay unlisted until the owner turns on ShopConfig.Flags.CoinPacks and
	PlaceholderIds.ENABLE_PAID_CAPSULES (docs/RELEASE_CHECKLIST.md).
]]

local Wallet = {}

function Wallet.Bought(data)
	local bought = type(data.coinsBought) == "number" and data.coinsBought or 0
	return math.clamp(math.floor(bought), 0, math.max(0, data.coins))
end

function Wallet.Earned(data)
	return data.coins - Wallet.Bought(data)
end

-- use: "Ability" | "Capsule" ; boughtOk: paid random items allowed for this player
function Wallet.Spendable(data, use, boughtOk)
	if use == "Capsule" and boughtOk == true then
		return data.coins
	end
	return Wallet.Earned(data)
end

-- Returns ok, fromBought
function Wallet.Spend(data, cost, use, boughtOk)
	if type(cost) ~= "number" or cost < 0 or Wallet.Spendable(data, use, boughtOk) < cost then
		return false, 0
	end
	local bought = Wallet.Bought(data)
	local fromBought = (use == "Capsule" and boughtOk == true) and math.min(bought, cost) or 0
	data.coins = data.coins - cost
	data.coinsBought = bought - fromBought
	return true, fromBought
end

function Wallet.AddBought(data, amount)
	local bought = Wallet.Bought(data)
	data.coins = data.coins + amount
	data.coinsBought = bought + amount
end

return Wallet
