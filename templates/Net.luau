--!strict
-- Net: validated, rate-limited remotes. ReplicatedStorage/Shared/Net. Works on both sides.
--
-- SERVER (in a service's Init):
--   Net.handle("RequestBuyItem", { Net.check.oneOf(Items) }, 4, function(player, itemId)
--       -- itemId is guaranteed to be a key of Items; player is rate-limited to 4/sec
--   end)
--   Net.handleInvoke("RequestHatch", { Net.check.str(32) }, 2, function(player, eggId) return result end)
--   local notify = Net.event("Notify")          -- server -> client:  notify:FireClient(player, "Hi")
--   local fx = Net.unreliable("EffectBurst")    -- cosmetic, droppable
--
-- CLIENT:
--   Net.fire("RequestBuyItem", "sword")
--   local result = Net.invoke("RequestHatch", "egg_forest")
--   Net.on("Notify", function(text) ... end)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RateLimiter = require(script.Parent:WaitForChild("RateLimiter"))

local IS_SERVER = RunService:IsServer()
local FOLDER_NAME = "Net"
local CLIENT_TIMEOUT = 15

export type Check = (value: any) -> boolean

local Net = {}

local function getFolder(): Folder
	if IS_SERVER then
		local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = FOLDER_NAME
			folder.Parent = ReplicatedStorage
		end
		return folder :: Folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

local function create<T>(className: string, name: string): T
	assert(IS_SERVER, "Remotes are created on the server")
	local folder = getFolder()
	assert(folder:FindFirstChild(name) == nil, `Remote '{name}' already exists`)
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = folder
	return (remote :: any) :: T
end

local function getRemote(name: string): Instance
	local remote = getFolder():WaitForChild(name, CLIENT_TIMEOUT)
	assert(remote, `Remote '{name}' not found (did the server create it in Init?)`)
	return remote
end

-- Returns true if args match checks exactly (no extra args allowed)
local function validate(checks: { Check }, ...: any): boolean
	if select("#", ...) > #checks then
		return false
	end
	for i, check in checks do
		local ok, passed = pcall(check, (select(i, ...)))
		if not ok or not passed then
			return false
		end
	end
	return true
end

-- ===================== Built-in checks =====================
local function finite(n: number): boolean
	return n == n and math.abs(n) ~= math.huge
end

Net.check = {
	str = function(maxLen: number): Check
		return function(v)
			return type(v) == "string" and #v <= maxLen and utf8.len(v) ~= nil
		end
	end,
	num = function(min: number, max: number): Check
		return function(v)
			return type(v) == "number" and finite(v) and v >= min and v <= max
		end
	end,
	int = function(min: number, max: number): Check
		return function(v)
			return type(v) == "number" and finite(v) and v % 1 == 0 and v >= min and v <= max
		end
	end,
	bool = function(): Check
		return function(v)
			return type(v) == "boolean"
		end
	end,
	-- value must be a key in the given table (e.g. an item config)
	oneOf = function(set: { [any]: any }): Check
		return function(v)
			return (type(v) == "string" or type(v) == "number") and set[v] ~= nil
		end
	end,
	instance = function(className: string): Check
		return function(v)
			return typeof(v) == "Instance" and v:IsA(className)
		end
	end,
	vector3 = function(maxMagnitude: number): Check
		return function(v)
			return typeof(v) == "Vector3" and finite(v.X) and finite(v.Y) and finite(v.Z) and v.Magnitude <= maxMagnitude
		end
	end,
	cframe = function(): Check
		return function(v)
			if typeof(v) ~= "CFrame" then
				return false
			end
			for _, c in { v:GetComponents() } do
				if not finite(c) then
					return false
				end
			end
			return true
		end
	end,
	optional = function(inner: Check): Check
		return function(v)
			return v == nil or inner(v)
		end
	end,
	-- array of up to maxCount items, each passing `inner`
	array = function(inner: Check, maxCount: number): Check
		return function(v)
			if type(v) ~= "table" then
				return false
			end
			local n = 0
			for k, item in v do
				n += 1
				if type(k) ~= "number" or n > maxCount or not inner(item) then
					return false
				end
			end
			return n == #v
		end
	end,
}

-- ===================== Server API =====================
function Net.handle(name: string, checks: { Check }, ratePerSecond: number, handler: (Player, ...any) -> ())
	local remote = create("RemoteEvent", name) :: RemoteEvent
	local limiter = RateLimiter.new(ratePerSecond, math.max(1, math.ceil(ratePerSecond * 2)))
	remote.OnServerEvent:Connect(function(player, ...)
		if not limiter.allow(player) then
			return
		end
		if not validate(checks, ...) then
			return
		end
		handler(player, ...)
	end)
	return remote
end

function Net.handleInvoke(name: string, checks: { Check }, ratePerSecond: number, handler: (Player, ...any) -> ...any)
	local remote = create("RemoteFunction", name) :: RemoteFunction
	local limiter = RateLimiter.new(ratePerSecond, math.max(1, math.ceil(ratePerSecond * 2)))
	remote.OnServerInvoke = function(player, ...)
		if not limiter.allow(player) then
			return nil
		end
		if not validate(checks, ...) then
			return nil
		end
		return handler(player, ...)
	end
	return remote
end

-- server -> client
function Net.event(name: string): RemoteEvent
	return create("RemoteEvent", name)
end

function Net.unreliable(name: string): UnreliableRemoteEvent
	return create("UnreliableRemoteEvent", name)
end

-- ===================== Client API =====================
function Net.fire(name: string, ...: any)
	local remote = getRemote(name)
	if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
		(remote :: any):FireServer(...)
	end
end

function Net.invoke(name: string, ...: any): ...any
	return (getRemote(name) :: RemoteFunction):InvokeServer(...)
end

function Net.on(name: string, callback: (...any) -> ()): RBXScriptConnection
	local remote = getRemote(name) :: any
	return remote.OnClientEvent:Connect(callback)
end

return Net
