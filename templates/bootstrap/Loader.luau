--!strict
-- Loader: requires every ModuleScript in a folder, runs all Init() first, then all Start().
-- Put this in ReplicatedStorage/Shared/Loader. Used by Main.server.luau and Main.client.luau.
--
-- Module contract:
--   local MyService = {}
--   MyService.Priority = 10           -- optional: lower number initializes first (default 100)
--   function MyService.Init() end      -- optional: set up state, create remotes. Don't call other modules here.
--   function MyService.Start() end     -- optional: connect events, start loops. Other modules are ready now.
--   return MyService

local Loader = {}

type Module = {
	Priority: number?,
	Init: (() -> ())?,
	Start: (() -> ())?,
	[any]: any,
}

local function collect(folder: Instance): { { name: string, module: Module } }
	local list = {}
	for _, child in folder:GetDescendants() do
		if child:IsA("ModuleScript") and not child:GetAttribute("LoaderIgnore") then
			-- Skip modules nested inside another module (they're private helpers)
			if child.Parent and child.Parent:IsA("ModuleScript") then
				continue
			end
			-- Skip third-party code kept next to services (e.g. Services/Vendor/ProfileStore)
			if child:FindFirstAncestor("Vendor") or child:FindFirstAncestor("Packages") then
				continue
			end
			local ok, result = pcall(require, child)
			if ok and type(result) == "table" then
				table.insert(list, { name = child:GetFullName(), module = result :: Module })
			elseif not ok then
				warn(`[Loader] require failed for {child:GetFullName()}: {result}`)
			end
		end
	end
	table.sort(list, function(a, b)
		local pa, pb = a.module.Priority or 100, b.module.Priority or 100
		if pa == pb then
			return a.name < b.name
		end
		return pa < pb
	end)
	return list
end

function Loader.run(folder: Instance)
	local started = os.clock()
	local modules = collect(folder)

	for _, entry in modules do
		local init = entry.module.Init
		if init then
			local t0 = os.clock()
			local ok, err = pcall(init)
			if not ok then
				warn(`[Loader] Init failed in {entry.name}: {err}`)
			end
			local dt = os.clock() - t0
			if dt > 0.5 then
				warn(`[Loader] {entry.name}.Init took {string.format("%.2f", dt)}s (keep Init fast, no yielding)`)
			end
		end
	end

	for _, entry in modules do
		local start = entry.module.Start
		if start then
			task.spawn(function()
				local ok, err = pcall(start)
				if not ok then
					warn(`[Loader] Start failed in {entry.name}: {err}`)
				end
			end)
		end
	end

	print(`[Loader] {#modules} modules in {folder.Name} loaded in {string.format("%.3f", os.clock() - started)}s`)
end

return Loader
