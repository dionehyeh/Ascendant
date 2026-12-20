--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)

type RemotesTable = Remotes.RemotesTable

local ProgressionService = {}

local remotesRef: RemotesTable

local function notify(player: Player, text: string)
	remotesRef.NotifyToast:FireClient(player, text)
end

local function attachWeaponVisual(character: Model, itemId: string)
	local existing = character:FindFirstChild("EquippedBlade_TEMP_GREYBOX")
	if existing then
		existing:Destroy()
	end

	local item = ItemDefs[itemId] or ItemDefs.StarterBlade
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end

	local sword = Instance.new("Model")
	sword.Name = "EquippedBlade_TEMP_GREYBOX"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.28, 1.0, 0.28)
	handle.Color = Color3.fromRGB(58, 44, 34)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.CFrame = hand.CFrame * CFrame.new(0, -0.8, -0.4) * CFrame.Angles(math.rad(-90), 0, 0)
	handle.Parent = sword

	local guard = Instance.new("Part")
	guard.Name = "Guard"
	guard.Size = Vector3.new(0.9, 0.2, 0.36)
	guard.Color = Color3.fromRGB(185, 165, 105)
	guard.Material = Enum.Material.Metal
	guard.CanCollide = false
	guard.Massless = true
	guard.CFrame = handle.CFrame * CFrame.new(0, 0.55, 0)
	guard.Parent = sword

	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.24, 3.6, 0.1)
	blade.Color = item.BladeColor or Color3.fromRGB(200, 208, 220)
	blade.Material = item.BladeMaterial or Enum.Material.Metal
	blade.CanCollide = false
	blade.Massless = true
	blade.CFrame = handle.CFrame * CFrame.new(0, 2.4, 0)
	blade.Parent = sword

	for _, part in { handle, guard, blade } do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = part
		weld.Parent = part
	end

	sword.PrimaryPart = handle
	sword.Parent = character
end

local function advanceQuest(player: Player, targetType: string, targetId: string, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return
	end

	for _, quest in QuestDefs do
		if
			not profile.CompletedQuests[quest.Id]
			and quest.TargetType == targetType
			and quest.TargetId == targetId
		then
			local prev = profile.QuestProgress[quest.Id] or 0
			local nextCount = math.min(quest.RequiredCount, prev + amount)
			profile.QuestProgress[quest.Id] = nextCount
			if nextCount >= quest.RequiredCount then
				profile.CompletedQuests[quest.Id] = true
				notify(
					player,
					"Quest Complete: " .. quest.Title .. " (+" .. tostring(quest.RewardXP) .. " XP)"
				)
				ProgressionService.GrantXP(player, quest.RewardXP)
			end
		end
	end
end

function ProgressionService.GrantXP(player: Player, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile or amount <= 0 then
		return
	end
	profile.XP += amount
	while profile.XP >= CombatTuning.Progression.XpForNextLevel(profile.Level) do
		profile.XP -= CombatTuning.Progression.XpForNextLevel(profile.Level)
		profile.Level += 1
		notify(player, "LEVEL UP! You reached Level " .. tostring(profile.Level))
	end
	ProfileStoreService.Sync(player)
end

function ProgressionService.GrantAstralMasteryXP(player: Player, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile or amount <= 0 then
		return
	end
	profile.AstralMasteryXP += amount
	local req = CombatTuning.Progression.AstralMasteryXpPerRank
	while profile.AstralMasteryXP >= req do
		profile.AstralMasteryXP -= req
		profile.AstralMasteryRank += 1
		notify(
			player,
			"Astral Wave Mastery Rank " .. tostring(profile.AstralMasteryRank) .. " (+4 dmg/rank)"
		)
	end
	ProfileStoreService.Sync(player)
end

function ProgressionService.GetWeaponDamageBonus(player: Player): number
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return 0
	end
	local item = ItemDefs[profile.EquippedWeapon]
	local weaponBonus = if item then item.DamageBonus else 0
	local levelBonus = (profile.Level - 1) * 2
	return weaponBonus + levelBonus
end

function ProgressionService.GetAstralBonus(player: Player): number
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return 0
	end
	return (profile.AstralMasteryRank - 1) * 4
end

function ProgressionService.RecordEnemyDefeat(
	recipients: { Player },
	enemyId: string,
	rewardXP: number,
	dropItemId: string?
)
	for _, player in recipients do
		local profile = ProfileStoreService.Get(player)
		if profile then
			if dropItemId and ItemDefs[dropItemId] then
				profile.Inventory[dropItemId] = (profile.Inventory[dropItemId] or 0) + 1
				notify(
					player,
					"+" .. tostring(rewardXP) .. " XP · Found " .. ItemDefs[dropItemId].Name
				)
			else
				notify(player, "+" .. tostring(rewardXP) .. " XP")
			end
			advanceQuest(player, "Defeat", enemyId, 1)
			ProgressionService.GrantXP(player, rewardXP)
		end
	end
end

function ProgressionService.BindWorldInteractables(outpost: Folder)
	for _, desc in outpost:GetDescendants() do
		if desc:IsA("ProximityPrompt") then
			desc.Triggered:Connect(function(player: Player)
				local kind = desc:GetAttribute("InteractKind")
				local profile = ProfileStoreService.Get(player)
				if not profile then
					return
				end

				if kind == "ResourceNode" then
					local itemId = desc:GetAttribute("DropItemId") :: string?
					local part = desc.Parent
					if not itemId or not part or not part:IsA("BasePart") or not desc.Enabled then
						return
					end
					desc.Enabled = false
					part.Transparency = 0.72
					profile.Inventory[itemId] = (profile.Inventory[itemId] or 0) + 1
					notify(player, "Gathered " .. ItemDefs[itemId].Name)
					ProfileStoreService.Sync(player)
					task.delay(CombatTuning.Progression.GatherCooldownSeconds, function()
						if part.Parent then
							part.Transparency = 0
							desc.Enabled = true
						end
					end)
				elseif kind == "Landmark" then
					local landmarkId = desc:GetAttribute("LandmarkId") :: string?
					if landmarkId and not profile.Discoveries[landmarkId] then
						profile.Discoveries[landmarkId] = true
						notify(player, "Landmark Discovered: Ancient Shrine Obelisk (+40 XP)")
						advanceQuest(player, "Discover", landmarkId, 1)
						ProgressionService.GrantXP(player, 40)
					else
						notify(player, "Ancient Shrine Obelisk — runes hum with old astral mana.")
					end
				elseif kind == "NpcSmith" then
					notify(
						player,
						'Master Kaelen: "Mine Verdant Ore, dodge the Warden\'s slam, and forge at my Anvil [C]."'
					)
				elseif kind == "ForgeAnvil" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_FORGE")
				end
			end)
		end
	end
end

local function findRecipe(recipeId: string)
	for _, recipe in RecipeDefs do
		if recipe.Id == recipeId then
			return recipe
		end
	end
	return nil
end

local function isNearForge(player: Player): boolean
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	local anvil = if outpost then outpost:FindFirstChild("ForgeAnvil") else nil
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not anvil or not anvil:IsA("BasePart") or not root or not root:IsA("BasePart") then
		return false
	end
	return (anvil.Position - root.Position).Magnitude <= CombatTuning.Security.MaxInteractDistance
end

function ProgressionService.Init(remotes: RemotesTable)
	remotesRef = remotes

	Players.PlayerAdded:Connect(function(player: Player)
		local profile = ProfileStoreService.Load(player)
		player.CharacterAdded:Connect(function(character: Model)
			task.wait(0.1)
			attachWeaponVisual(character, profile.EquippedWeapon)
		end)
		if player.Character then
			attachWeaponVisual(player.Character, profile.EquippedWeapon)
		end
	end)

	for _, player in Players:GetPlayers() do
		local profile = ProfileStoreService.Load(player)
		if player.Character then
			attachWeaponVisual(player.Character, profile.EquippedWeapon)
		end
	end

	remotes.CraftRecipe.OnServerEvent:Connect(function(player: Player, recipeId: unknown)
		if typeof(recipeId) ~= "string" then
			return
		end
		local recipe = findRecipe(recipeId)
		local profile = ProfileStoreService.Get(player)
		if not recipe or not profile or not isNearForge(player) then
			notify(player, "Stand near the Forge Anvil to craft.")
			return
		end
		if profile.SmithingLevel < recipe.RequiredLevel then
			notify(player, "Requires Smithing Lv." .. tostring(recipe.RequiredLevel))
			return
		end
		for _, ing in recipe.Ingredients do
			if (profile.Inventory[ing.ItemId] or 0) < ing.Count then
				notify(player, "Missing materials for " .. ItemDefs[recipe.ResultItemId].Name)
				return
			end
		end
		for _, ing in recipe.Ingredients do
			profile.Inventory[ing.ItemId] -= ing.Count
		end

		profile.Inventory[recipe.ResultItemId] = (profile.Inventory[recipe.ResultItemId] or 0) + 1
		profile.SmithingXP += recipe.SmithingXP
		while profile.SmithingXP >= CombatTuning.Progression.SmithingXpPerLevel do
			profile.SmithingXP -= CombatTuning.Progression.SmithingXpPerLevel
			profile.SmithingLevel += 1
			notify(player, "Smithing Level " .. tostring(profile.SmithingLevel) .. "!")
		end

		profile.EquippedWeapon = recipe.ResultItemId
		if player.Character then
			attachWeaponVisual(player.Character, profile.EquippedWeapon)
		end
		notify(player, "Forged & Equipped: " .. ItemDefs[recipe.ResultItemId].Name)
		advanceQuest(player, "Craft", recipe.ResultItemId, 1)
		ProfileStoreService.Sync(player)
	end)

	remotes.EquipItem.OnServerEvent:Connect(function(player: Player, itemId: unknown)
		if typeof(itemId) ~= "string" then
			return
		end
		local profile = ProfileStoreService.Get(player)
		local item = ItemDefs[itemId]
		if
			not profile
			or not item
			or item.Kind ~= "Weapon"
			or (profile.Inventory[itemId] or 0) < 1
		then
			return
		end
		profile.EquippedWeapon = itemId
		if player.Character then
			attachWeaponVisual(player.Character, itemId)
		end
		notify(player, "Equipped " .. item.Name)
		ProfileStoreService.Sync(player)
	end)
end

return ProgressionService
