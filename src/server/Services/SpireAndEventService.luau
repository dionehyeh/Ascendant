--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local Remotes = require(Shared.Net.Remotes)

local EnemyService = require(script.Parent.EnemyService)
local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)
local ProgressionService = require(script.Parent.ProgressionService)
local WorldArtHelper = require(script.Parent.WorldArtHelper)
local WorldBuilderService = require(script.Parent.WorldBuilderService)

type RemotesTable = Remotes.RemotesTable

local SpireAndEventService = {}

local spireBusy = false

local function runSpireFloor(player: Player, floor: number, remotes: RemotesTable)
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	if not outpost or not outpost:IsA("Folder") or spireBusy then
		remotes.NotifyToast:FireClient(player, "Abyssal Spire trial is already active.")
		return
	end
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end

	spireBusy = true
	root.CFrame = CFrame.new(0, 146, -182)
	remotes.NotifyToast:FireClient(
		player,
		string.format("ABYSSAL SPIRE FLOOR %d — Defeat the Guardian!", floor)
	)

	local baseSpec = if floor % 3 == 0
		then CombatTuning.Enemies.Archon
		elseif floor % 2 == 0 then CombatTuning.Enemies.Warden
		else CombatTuning.Enemies.Stalker

	local scaledSpec = table.clone(baseSpec)
	scaledSpec.MaxHealth = math.floor(baseSpec.MaxHealth * (1 + (floor - 1) * 0.25))
	scaledSpec.RewardXP = 50 + floor * 30
	scaledSpec.RewardAurels = 30 + floor * 20

	local enemy = WorldBuilderService.SpawnEnemyModel(
		outpost,
		scaledSpec,
		Vector3.new(0, 142.5, -220),
		Color3.fromRGB(66, 42, 84),
		Color3.fromRGB(255, 175, 68),
		1.0 + math.min(0.6, floor * 0.1)
	)
	EnemyService.StartEnemy(enemy, scaledSpec, remotes, true)

	local hum = enemy:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Died:Connect(function()
			local profile = ProfileStoreService.Get(player)
			if profile and floor > profile.HighestSpireFloor then
				profile.HighestSpireFloor = floor
				if floor >= 2 then
					ProgressionService.UnlockTitle(player, "SanctumConqueror")
				end
				ProfileStoreService.Sync(player)
			end
			remotes.NotifyToast:FireClient(
				player,
				string.format(
					"FLOOR %d CLEARED! (+%d XP, +%dA)",
					floor,
					scaledSpec.RewardXP,
					scaledSpec.RewardAurels
				)
			)
			task.delay(2.0, function()
				if enemy.Parent then
					enemy:Destroy()
				end
				spireBusy = false
			end)
		end)
	else
		spireBusy = false
	end
end

local function spawnWorldRift(outpost: Folder, remotes: RemotesTable)
	local rift = WorldArtHelper.MakePart({
		Name = "AetherRiftCrystal",
		Size = Vector3.new(3.5, 8.5, 3.5),
		CFrame = CFrame.new(16, 6.0, -14) * CFrame.Angles(0.2, 0.4, 0.15),
		Color = Color3.fromRGB(212, 115, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		DetailTier = 1,
		Parent = outpost,
	})
	rift:SetAttribute("AnimatedSpin", true)
	WorldArtHelper.AddLight(rift, Color3.fromRGB(212, 115, 255), 30, 1.8)
	remotes.WorldEventSync:FireAllClients(
		"Aether Rift Opened at Shrine Plaza! Harvest it [E] for 40s!"
	)

	local claimed = false
	WorldArtHelper.AttachPrompt(rift, "Seal Rift", "Aether Rift (+100 XP, +70A)", {
		InteractKind = "RiftCrystal",
	})
	local prompt = rift:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(function(player: Player)
			if claimed then
				return
			end
			claimed = true
			local profile = ProfileStoreService.Get(player)
			if profile then
				profile.Aurels += 70
				profile.Inventory.AstralShard = (profile.Inventory.AstralShard or 0) + 2
				remotes.NotifyToast:FireClient(
					player,
					"Sealed Aether Rift! (+100 XP, +70A, +2 Astral Shards)"
				)
				ProgressionService.GrantXP(player, 100)
			end
			remotes.WorldEventSync:FireAllClients("")
			rift:Destroy()
		end)
	end

	task.delay(40, function()
		if not claimed and rift.Parent then
			rift:Destroy()
			remotes.WorldEventSync:FireAllClients("")
		end
	end)
end

function SpireAndEventService.Init(outpost: Folder, remotes: RemotesTable)
	remotes.SpireAction.OnServerEvent:Connect(
		function(player: Player, action: unknown, floorArg: unknown)
			if action == "StartFloor" then
				local profile = ProfileStoreService.Get(player)
				local maxAllowed = if profile then (profile.HighestSpireFloor + 1) else 1
				local floor = if typeof(floorArg) == "number"
					then math.clamp(math.floor(floorArg), 1, maxAllowed)
					else maxAllowed
				runSpireFloor(player, floor, remotes)
			end
		end
	)

	-- Periodic Aether Rift World Event
	task.spawn(function()
		while outpost.Parent do
			task.wait(55)
			if #Players:GetPlayers() > 0 then
				spawnWorldRift(outpost, remotes)
			end
		end
	end)
end

return SpireAndEventService
