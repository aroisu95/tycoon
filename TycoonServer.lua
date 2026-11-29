--!strict
--[[
	TYCOON ROBLOX - Script serveur autonome
	Installation : Roblox Studio > ServerScriptService > inserer un "Script"
	et coller tout ce fichier. Tout le tycon (terrain, machines, boutons)
	est genere automatiquement au demarrage.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local cashStore
pcall(function()
	cashStore = DataStoreService:GetDataStore("TycoonCash_V1")
end)

local function newPart(props: {[string]: any}, parent: Instance): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		part[key] = value
	end
	part.Parent = parent
	return part
end

local function addLabel(parent: Instance, text: string): TextLabel
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(6, 2)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = billboard
	billboard.Parent = parent
	return label
end

local function makeLeaderstats(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Argent"
	cash.Value = 100
	cash.Parent = stats
	stats.Parent = player
end

local function loadCash(player: Player)
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Argent")
	if not (cash and cash:IsA("IntValue")) then return end
	local ok, saved = pcall(function()
		return cashStore:GetAsync("player_" .. player.UserId)
	end)
	if ok and typeof(saved) == "number" then
		cash.Value = saved
	end
end

local function saveCash(player: Player)
	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Argent")
	if not (cash and cash:IsA("IntValue")) then return end
	pcall(function()
		cashStore:SetAsync("player_" .. player.UserId, cash.Value)
	end)
end

local tycoon = Instance.new("Model")
tycoon.Name = "Tycoon"
tycoon.Parent = workspace

local base = newPart({
	Name = "Base",
	Size = Vector3.new(60, 2, 60),
	Position = Vector3.new(0, 1, 0),
	Color = Color3.fromRGB(88, 92, 100),
	Material = Enum.Material.Slate,
}, tycoon)

local spawnLocation = Instance.new("SpawnLocation")
spawnLocation.Size = Vector3.new(8, 1, 8)
spawnLocation.Position = Vector3.new(0, 2.5, 24)
spawnLocation.Anchored = true
spawnLocation.Neutral = true
spawnLocation.Parent = tycoon

local wall = newPart({
	Size = Vector3.new(60, 14, 2),
	Position = Vector3.new(0, 9, -29),
	Color = Color3.fromRGB(120, 125, 135),
}, tycoon)

local dropperBase = newPart({
	Size = Vector3.new(4, 6, 4),
	Position = Vector3.new(-20, 6, -20),
	Color = Color3.fromRGB(60, 170, 220),
	Material = Enum.Material.Metal,
}, tycoon)
addLabel(dropperBase, "Generateur")

local dropperNozzle = newPart({
	Size = Vector3.new(2, 1, 2),
	Position = Vector3.new(-20, 5, -16),
	Color = Color3.fromRGB(40, 120, 170),
	Material = Enum.Material.DiamondPlate,
}, tycoon)

local conveyor = newPart({
	Name = "Conveyor",
	Size = Vector3.new(4, 1, 22),
	Position = Vector3.new(-20, 2.5, -9),
	Color = Color3.fromRGB(50, 50, 55),
	Material = Enum.Material.DiamondPlate,
}, tycoon)
conveyor.AssemblyLinearVelocity = Vector3.new(0, 0, 14)

local collector = newPart({
	Name = "Collector",
	Size = Vector3.new(6, 4, 4),
	Position = Vector3.new(-20, 4, 4),
	Color = Color3.fromRGB(230, 160, 40),
	Material = Enum.Material.Neon,
}, tycoon)
local collectorLabel = addLabel(collector, "Collecteur")

local padsFolder = Instance.new("Folder")
padsFolder.Name = "Pads"
padsFolder.Parent = tycoon

local oreFolder = Instance.new("Folder")
oreFolder.Name = "Ores"
oreFolder.Parent = tycoon

type Upgrade = {
	name: string,
	cost: number,
	requires: string?,
	description: string,
	apply: (tycoonState: TycoonState) -> (),
}

type Pad = {
	part: Part,
	label: TextLabel,
	upgrade: Upgrade,
	unlocked: boolean,
	owned: boolean,
}

type TycoonState = {
	owner: Player?,
	oreValue: number,
	dropInterval: number,
	dropsPerCycle: number,
	pads: {Pad},
	dropperParts: {BasePart},
}

local tycoonState: TycoonState = {
	owner = nil,
	oreValue = 1,
	dropInterval = 1.5,
	dropsPerCycle = 1,
	pads = {},
	dropperParts = { dropperNozzle },
}

local upgrades: {Upgrade} = {
	{
		name = "Pieces +1",
		cost = 50,
		description = "Valeur des pieces : 1 -> 2",
		apply = function(state) state.oreValue = 2 end,
	},
	{
		name = "Debit x2",
		cost = 150,
		requires = "Pieces +1",
		description = "Les pieces tombent 2x plus vite",
		apply = function(state) state.dropInterval = 0.75 end,
	},
	{
		name = "Double Goutte",
		cost = 400,
		requires = "Debit x2",
		description = "2 pieces generees par cycle",
		apply = function(state) state.dropsPerCycle = 2 end,
	},
	{
		name = "Pieces +5",
		cost = 1000,
		requires = "Double Goutte",
		description = "Valeur des pieces : 2 -> 7",
		apply = function(state) state.oreValue = 7 end,
	},
	{
		name = "2e Generateur",
		cost = 2500,
		requires = "Pieces +5",
		description = "Un second generateur de pieces",
		apply = function(state)
			local extraNozzle = newPart({
				Name = "Generateur 2",
				Size = Vector3.new(2, 1, 2),
				Position = Vector3.new(-14, 5, -16),
				Color = Color3.fromRGB(40, 120, 170),
				Material = Enum.Material.DiamondPlate,
			}, tycoon)
			local extraBase = newPart({
				Name = "Generateur 2",
				Size = Vector3.new(4, 6, 4),
				Position = Vector3.new(-14, 6, -20),
				Color = Color3.fromRGB(60, 170, 220),
				Material = Enum.Material.Metal,
			}, tycoon)
			addLabel(extraBase, "Generateur 2")
			table.insert(state.dropperParts, extraNozzle)
		end,
	},
	{
		name = "Pieces +20",
		cost = 6000,
		requires = "2e Generateur",
		description = "Valeur des pieces : 7 -> 27",
		apply = function(state) state.oreValue = 27 end,
	},
	{
		name = "Debit x4",
		cost = 15000,
		requires = "Pieces +20",
		description = "Les pieces tombent 4x plus vite",
		apply = function(state) state.dropInterval = 0.375 end,
	},
	{
		name = "Pieces +100",
		cost = 50000,
		requires = "Debit x4",
		description = "Valeur des pieces : 27 -> 127",
		apply = function(state) state.oreValue = 127 end,
	},
}

local function padPosition(index: number): Vector3
	local columns = 4
	local x = ((index - 1) % columns) * 9 - 18
	local z = 12 + math.floor((index - 1) / columns) * 9
	return Vector3.new(x, 2, z)
end

for index, upgrade in upgrades do
	local padPart = newPart({
		Name = "Pad_" .. upgrade.name,
		Size = Vector3.new(6, 1, 6),
		Position = padPosition(index),
		Color = Color3.fromRGB(200, 60, 60),
		Material = Enum.Material.SmoothPlastic,
	}, padsFolder)
	local label = addLabel(padPart, upgrade.name)
	table.insert(tycoonState.pads, {
		part = padPart,
		label = label,
		upgrade = upgrade,
		unlocked = upgrade.requires == nil,
		owned = false,
	})
end

local function formatNumber(n: number): string
	local formatted = tostring(math.floor(n))
	while true do
		local replaced
		formatted, replaced = formatted:gsub("^(%-?%d+)(%d%d%d)", "%1 %2")
		if replaced == 0 then break end
	end
	return formatted
end

local function refreshPads()
	for _, pad in tycoonState.pads do
		local canSee = tycoonState.owner ~= nil and pad.unlocked and not pad.owned
		pad.part.Transparency = canSee and 0 or 0.6
		pad.part.CanTouch = canSee
		pad.label.Text = canSee
			and (pad.upgrade.name .. "\n" .. formatNumber(pad.upgrade.cost) .. " $")
			or (pad.owned and pad.upgrade.name .. " : OK" or "Verrouille")
		pad.part.Color = pad.owned and Color3.fromRGB(70, 180, 90)
			or Color3.fromRGB(200, 60, 60)
	end
end
refreshPads()

local claimPad = newPart({
	Name = "ClaimPad",
	Size = Vector3.new(6, 1, 6),
	Position = Vector3.new(0, 2, 14),
	Color = Color3.fromRGB(90, 220, 120),
	Material = Enum.Material.Neon,
}, tycoon)
local claimLabel = addLabel(claimPad, "Pose ton pied ici pour posseder le tycoon !")

local dropClock = 0
local oreTemplate = newPart({
	Name = "OreTemplate",
	Size = Vector3.new(1.4, 1.4, 1.4),
	Color = Color3.fromRGB(255, 200, 60),
	Material = Enum.Material.Neon,
}, oreFolder)
oreTemplate.Anchored = false
oreTemplate.CanCollide = true
oreTemplate.Transparency = 1
oreTemplate.CanTouch = false

local function collectOre(ore: BasePart)
	local player = tycoonState.owner
	local stats = player and player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Argent")
	if cash and cash:IsA("IntValue") then
		cash.Value += tycoonState.oreValue
		collectorLabel.Text = "+ " .. formatNumber(tycoonState.oreValue) .. " $"
		task.delay(0.4, function()
			if tycoonState.owner then
				collectorLabel.Text = "Collecteur"
			end
		end)
	end
	ore:Destroy()
end

collector.Touched:Connect(function(hit)
	local ore = hit.Parent == oreFolder and hit or nil
	if ore then
		collectOre(ore :: BasePart)
	end
end)

claimPad.Touched:Connect(function(hit)
	local character = hit.Parent
	local player = character and Players:GetPlayerFromCharacter(character)
	if player and tycoonState.owner == nil then
		tycoonState.owner = player
		claimLabel.Text = "Tycoon de : " .. player.Name
		claimPad.Color = Color3.fromRGB(70, 120, 240)
		refreshPads()
	end
end)

RunService.Heartbeat:Connect(function(deltaTime)
	if tycoonState.owner == nil then return end
	dropClock += deltaTime
	if dropClock < tycoonState.dropInterval then return end
	dropClock = 0
	for _, nozzle in tycoonState.dropperParts do
		for _ = 1, tycoonState.dropsPerCycle do
			local ore = oreTemplate:Clone()
			ore.Transparency = 0
			ore.CanTouch = true
			ore.Position = nozzle.Position - Vector3.new(0, 1.5, 0)
			ore.Parent = oreFolder
			task.delay(10, function()
				if ore.Parent then ore:Destroy() end
			end)
		end
	end
end)

local function resetTycoon()
	tycoonState.owner = nil
	for _, pad in tycoonState.pads do
		pad.owned = false
		pad.unlocked = pad.upgrade.requires == nil
	end
	for _, child in oreFolder:GetChildren() do
		if child ~= oreTemplate then
			child:Destroy()
		end
	end
	for _, descendant in tycoon:GetDescendants() do
		if descendant.Name == "Generateur 2" then
			descendant:Destroy()
		end
	end
	local nozzleCount = #tycoonState.dropperParts
	for i = nozzleCount, 2, -1 do
		table.remove(tycoonState.dropperParts, i)
	end
	claimLabel.Text = "Pose ton pied ici pour posseder le tycoon !"
	claimPad.Color = Color3.fromRGB(90, 220, 120)
	refreshPads()
end

for _, pad in tycoonState.pads do
	pad.part.Touched:Connect(function(hit)
		local player = tycoonState.owner
		if not player then return end
		local character = hit.Parent
		if Players:GetPlayerFromCharacter(character) ~= player then return end
		if pad.owned or not pad.unlocked then return end
		local stats = player:FindFirstChild("leaderstats")
		local cash = stats and stats:FindFirstChild("Argent")
		if not (cash and cash:IsA("IntValue")) then return end
		if cash.Value < pad.upgrade.cost then return end
		cash.Value -= pad.upgrade.cost
		pad.owned = true
		pad.upgrade.apply(tycoonState)
		for _, other in tycoonState.pads do
			if not other.unlocked and other.upgrade.requires == pad.upgrade.name then
				other.unlocked = true
			end
		end
		refreshPads()
	end)
end

Players.PlayerAdded:Connect(function(player)
	makeLeaderstats(player)
	loadCash(player)
end)

Players.PlayerRemoving:Connect(function(player)
	saveCash(player)
	if tycoonState.owner == player then
		resetTycoon()
	end
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		saveCash(player)
	end
end)
