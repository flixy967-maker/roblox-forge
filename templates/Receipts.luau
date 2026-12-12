--!strict
-- Receipts service: idempotent Developer Product handling. ServerScriptService/Services/Receipts.
-- The ONLY place in the game that assigns MarketplaceService.ProcessReceipt.
--
-- Pattern (recommended by ProfileStore's docs): grant into Profile.Data + record the PurchaseId,
-- then return PurchaseGranted only once that PurchaseId shows up in Profile.LastSavedData.
--
-- Register products from other services (in their Init):
--   Receipts.register(PRODUCT_ID, function(player, data) data.Coins += 1000 end)

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local Receipts = {}
Receipts.Priority = 1

local CACHE_SIZE = 100
local SAVE_WAIT_TIMEOUT = 60

type Grant = (player: Player, data: any) -> ()
local grants: { [number]: Grant } = {}

function Receipts.register(productId: number, grant: Grant)
	assert(grants[productId] == nil, `Product {productId} registered twice`)
	grants[productId] = grant
end

local function savedContains(profile: any, purchaseId: string): boolean
	local last = profile.LastSavedData
	return last ~= nil and last.PurchaseIdCache ~= nil and table.find(last.PurchaseIdCache, purchaseId) ~= nil
end

local function process(info: { [string]: any }): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox retries on next join
	end
	PlayerData.waitFor(player, 15)
	local profile = PlayerData.getProfile(player)
	if not profile or not profile:IsActive() then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local grant = grants[info.ProductId]
	if not grant then
		warn(`[Receipts] No handler for product {info.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local purchaseId = tostring(info.PurchaseId)
	local cache = profile.Data.PurchaseIdCache

	if table.find(cache, purchaseId) == nil then
		-- First time seeing this purchase: grant and record in the same synchronous block
		local ok, err = pcall(grant, player, profile.Data)
		if not ok then
			warn(`[Receipts] Grant failed for {info.ProductId}: {err}`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		table.insert(cache, purchaseId)
		while #cache > CACHE_SIZE do
			table.remove(cache, 1)
		end
		profile:Save()
	end

	-- Wait until the DataStore confirms the grant is saved
	local deadline = os.clock() + SAVE_WAIT_TIMEOUT
	while not savedContains(profile, purchaseId) do
		if not profile:IsActive() or os.clock() > deadline then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		task.wait(0.5) -- poll (a signal :Wait() could hang forever if the session ends)
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Receipts.Start()
	MarketplaceService.ProcessReceipt = process
end

return Receipts
