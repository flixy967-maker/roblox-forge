--!strict
-- The ONLY client LocalScript. Lives in StarterPlayer/StarterPlayerScripts. Loads every controller.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Loader"))

Loader.run(script.Parent:WaitForChild("Controllers"))
