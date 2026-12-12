--!strict
-- The ONLY server Script. Lives in ServerScriptService. Loads every service in ServerScriptService/Services.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Loader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Loader"))

Loader.run(ServerScriptService:WaitForChild("Services"))
