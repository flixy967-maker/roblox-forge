--!strict
-- PlayerData service: session-locked saves with ProfileStore.
-- Place at ServerScriptService/Services/PlayerData. Put ProfileStore.luau (from
-- github.com/MadStudioRoblox/ProfileStore) at ServerScriptService/Services/Vendor/ProfileStore.
--
-- API:
--   PlayerData.get(player) -> Data?                    -- nil until loaded
--   PlayerData.waitFor(player, timeout?) -> Data?
--   PlayerData.getProfile(player) -> Profile?          -- for Receipts / advanced use
--   PlayerData.addCurrency(player, key, amount, reason?) -> boolean
--   PlayerData.spend(player, key, amount, reason?) -> boolean   -- check + deduct atomically
--   PlayerData.onLoaded(fn(player, data))
--
-- Public fields in REPLICATED_KEYS are mirrored to player attributes so clients can display them.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local AnalyticsService = game:GetService("AnalyticsService")

local ProfileStore = require(script.Parent:WaitForChild("Vendor"):WaitForChild("ProfileStore")) :: any

local PlayerData = {}
PlayerData.Priority = 0 -- initialize before everything else

-- ============ CONFIG ============
local STORE_NAME = "PlayerData_v1" -- changing this = data wipe. Migrate instead.
local USE_MOCK_IN_STUDIO = true -- Studio sessions don't touch real saves
local CURRENT_VERSION = 1
local REPLICATED_KEYS = { "Coins", "Gems", "Rebirths" }

local TEMPLATE = {
	Version = CURRENT_VERSION,
	Coins = 0,
	Gems = 0,
	Rebirths = 0,
	Inventory = {} :: { [string]: { Id: string, Level: number } }, -- keyed by GUID
	Equipped = {} :: { string },
	Settings = { Music = true, Sfx = true },
	Stats = { PlayTime = 0, FirstJoin = 0, Logins = 0 },
	DailyReward = { LastClaim = 0, Streak = 0 },
	PurchaseIdCache = {} :: { string }, -- used by Receipts
}
export type Data = typeof(TEMPLATE)

-- MIGRATIONS[n] upgrades a profile from version n-1 to n. Never edit old entries.
local MIGRATIONS: { [number]: (data: any) -> () } = {
	-- [2] = function(data) data.Gems = data.Gems or 0 end,
}

-- ============ STATE ============
local store: any
local profiles: { [Player]: any } = {}
local loadedCallbacks: { (Player, Data) -> () } = {}

local function migrate(data: any)
	local version = data.Version or 1
	while version < CURRENT_VERSION do
		version += 1
		local step = MIGRATIONS[version]
		if step then
			step(data)
		end
		data.Version = version
	end
end

local function replicate(player: Player, data: any)
	for _, key in REPLICATED_KEYS do
		player:SetAttribute(key, data[key])
	end
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		if player.Parent == Players then
			player:Kick("Your data couldn't load. Please rejoin in a moment.")
		end
		return
	end

	profile:AddUserId(player.UserId) -- GDPR compliance
	profile:Reconcile()
	migrate(profile.Data)

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		if player.Parent == Players then
			player:Kick("Your data session ended (joined another server?). Please rejoin.")
		end
	end)

	if player.Parent ~= Players then
		profile:EndSession() -- left while loading
		return
	end

	local data = profile.Data
	if data.Stats.FirstJoin == 0 then
		data.Stats.FirstJoin = os.time()
	end
	data.Stats.Logins += 1

	profiles[player] = profile
	replicate(player, data)
	player:SetAttribute("DataLoaded", true)

	for _, callback in loadedCallbacks do
		task.spawn(callback, player, data)
	end
end

-- ============ PUBLIC API ============
function PlayerData.get(player: Player): Data?
	local profile = profiles[player]
	return profile and profile.Data
end

function PlayerData.getProfile(player: Player): any?
	return profiles[player]
end

function PlayerData.waitFor(player: Player, timeout: number?): Data?
	local deadline = os.clock() + (timeout or 15)
	while player.Parent == Players and os.clock() < deadline do
		local data = PlayerData.get(player)
		if data then
			return data
		end
		task.wait(0.1)
	end
	return PlayerData.get(player)
end

function PlayerData.onLoaded(callback: (Player, Data) -> ())
	table.insert(loadedCallbacks, callback)
	for player, profile in profiles do -- fire for players already loaded
		task.spawn(callback, player, profile.Data)
	end
end

function PlayerData.addCurrency(player: Player, key: string, amount: number, reason: string?): boolean
	local data = PlayerData.get(player) :: any
	if not data or type(data[key]) ~= "number" or amount ~= amount then
		return false
	end
	data[key] += amount
	replicate(player, data)
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Source,
			key,
			amount,
			data[key],
			Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
			reason
		)
	end)
	return true
end

-- Atomic check-and-deduct. No yielding between the check and the write.
function PlayerData.spend(player: Player, key: string, amount: number, reason: string?): boolean
	local data = PlayerData.get(player) :: any
	if not data or type(data[key]) ~= "number" or amount < 0 or amount ~= amount or data[key] < amount then
		return false
	end
	data[key] -= amount
	replicate(player, data)
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Sink,
			key,
			amount,
			data[key],
			Enum.AnalyticsEconomyTransactionType.Shop.Name,
			reason
		)
	end)
	return true
end

-- ============ LIFECYCLE ============
function PlayerData.Init()
	store = ProfileStore.New(STORE_NAME, TEMPLATE)
	if RunService:IsStudio() and USE_MOCK_IN_STUDIO then
		store = store.Mock
		warn("[PlayerData] Using MOCK store in Studio (nothing is saved). Set USE_MOCK_IN_STUDIO=false to test real saves.")
	end
end

function PlayerData.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			profile:EndSession()
		end
	end)
	-- Play time tracking
	task.spawn(function()
		while true do
			task.wait(60)
			for _, profile in profiles do
				profile.Data.Stats.PlayTime += 60
			end
		end
	end)
	-- ProfileStore handles BindToClose saving internally.
end

return PlayerData
