--!strict
-- Example service showing the whole pattern: Config data + Net validation + atomic spend + reply.
-- ServerScriptService/Services/ShopService. Delete or adapt.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Receipts = require(script.Parent:WaitForChild("Receipts"))

-- Normally in Shared/Config/Items.luau so the client can show prices too
local ITEMS: { [string]: { Price: number, Currency: string } } = {
	speed_coil = { Price = 250, Currency = "Coins" },
	gravity_coil = { Price = 500, Currency = "Coins" },
}
local COIN_PACK_PRODUCT_ID = 0 -- replace with your Developer Product ID

local ShopService = {}

function ShopService.Init()
	local notify = Net.event("ShopResult")

	-- itemId is guaranteed to be a key of ITEMS; max 4 requests/sec per player
	Net.handle("RequestBuyItem", { Net.check.oneOf(ITEMS) }, 4, function(player, itemId: string)
		local item = ITEMS[itemId]
		local data = PlayerData.get(player)
		if not data then
			return
		end
		for _, entry in data.Inventory do
			if entry.Id == itemId then
				notify:FireClient(player, false, "Already owned")
				return
			end
		end
		if not PlayerData.spend(player, item.Currency, item.Price, itemId) then
			notify:FireClient(player, false, "Not enough " .. item.Currency)
			return
		end
		data.Inventory[game:GetService("HttpService"):GenerateGUID(false)] = { Id = itemId, Level = 1 }
		notify:FireClient(player, true, itemId)
	end)

	if COIN_PACK_PRODUCT_ID ~= 0 then
		Receipts.register(COIN_PACK_PRODUCT_ID, function(player, data)
			data.Coins += 1000
			player:SetAttribute("Coins", data.Coins)
		end)
	end
end

return ShopService
