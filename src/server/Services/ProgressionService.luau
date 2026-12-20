--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)

type RemotesTable = Remotes.RemotesTable

local ProgressionService = {}

local remotesRef: RemotesTable

local function notify(player: Player, text: string)
	remotesRef.NotifyToast:FireClient(player, text)
end

local function applyRaceStats(player: Player, character: Model)
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return
	end
	local race = RaceDefs.ById[profile.RaceId] or RaceDefs.List[1]
	player:SetAttribute("CooldownScale", race.CooldownScale)
	player:SetAttribute("SpeedBonus", race.SpeedBonus)

	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		local maxHp = 100 + (profile.Level - 1) * 10 + race.MaxHealthBonus
		hum.MaxHealth = maxHp
		hum.Health = math.min(hum.Health, maxHp)
		hum.WalkSpeed = CombatTuning.Movement.BaseWalkSpeed + race.SpeedBonus
	end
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
	guard.Size = Vector3.new(0.95, 0.22, 0.38)
	guard.Color = Color3.fromRGB(205, 175, 105)
	guard.Material = Enum.Material.Metal
	guard.CanCollide = false
	guard.Massless = true
	guard.CFrame = handle.CFrame * CFrame.new(0, 0.55, 0)
	guard.Parent = sword

	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.26, 3.8, 0.1)
	blade.Color = item.BladeColor or Color3.fromRGB(200, 208, 220)
	blade.Material = item.BladeMaterial or Enum.Material.Metal
	blade.CanCollide = false
	blade.Massless = true
	blade.CFrame = handle.CFrame * CFrame.new(0, 2.5, 0)
	blade.Parent = sword

	-- Trail attachments for crisp anime slash ribbons
	local baseAtt = Instance.new("Attachment")
	baseAtt.Position = Vector3.new(0, -1.6, 0)
	baseAtt.Parent = blade
	local tipAtt = Instance.new("Attachment")
	tipAtt.Position = Vector3.new(0, 1.85, 0)
	tipAtt.Parent = blade

	local trail = Instance.new("Trail")
	trail.Name = "BladeTrail"
	trail.Attachment0 = baseAtt
	trail.Attachment1 = tipAtt
	trail.Color = ColorSequence.new(item.BladeColor or Color3.fromRGB(165, 230, 255))
	trail.Lifetime = 0.22
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Enabled = false
	trail.Parent = blade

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
				profile.Aurels += quest.RewardAurels
				notify(
					player,
					string.format(
						"Quest Complete: %s (+%d XP, +%d Aurels)",
						quest.Title,
						quest.RewardXP,
						quest.RewardAurels
					)
				)
				ProgressionService.GrantXP(player, quest.RewardXP)
			end
		end
	end
end

local function unlockClass(player: Player, classId: string, reason: string)
	local profile = ProfileStoreService.Get(player)
	local classSpec = ClassDefs.ById[classId]
	if not profile or not classSpec or profile.UnlockedClasses[classId] then
		return
	end
	profile.UnlockedClasses[classId] = true
	notify(
		player,
		string.format("CLASS DISCOVERED: %s (%s) — %s!", classSpec.Name, classSpec.Rarity, reason)
	)
	ProfileStoreService.Sync(player)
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
		if player.Character then
			applyRaceStats(player, player.Character)
		end
		notify(player, "LEVEL UP! Level " .. tostring(profile.Level) .. " (+10 HP, +2 Power)")
	end
	ProfileStoreService.Sync(player)
end

function ProgressionService.GrantSkillMasteryXP(player: Player, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile or amount <= 0 then
		return
	end
	profile.SkillMasteryXP += amount
	local req = CombatTuning.Progression.SkillMasteryXpPerRank
	while profile.SkillMasteryXP >= req do
		profile.SkillMasteryXP -= req
		profile.SkillMasteryRank += 1
		notify(
			player,
			"Skill Mastery Rank " .. tostring(profile.SkillMasteryRank) .. " (+4 Skill Damage/rank)"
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
	return weaponBonus + (profile.Level - 1) * 2
end

function ProgressionService.GetSkillMasteryBonus(player: Player): number
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return 0
	end
	return (profile.SkillMasteryRank - 1) * 4
end

function ProgressionService.RecordEnemyDefeat(
	recipients: { Player },
	enemyId: string,
	rewardXP: number,
	rewardAurels: number,
	dropItemId: string?
)
	for _, player in recipients do
		local profile = ProfileStoreService.Get(player)
		if profile then
			profile.Aurels += rewardAurels
			if dropItemId and ItemDefs[dropItemId] then
				profile.Inventory[dropItemId] = (profile.Inventory[dropItemId] or 0) + 1
				notify(
					player,
					string.format(
						"+%d XP · +%d Aurels · %s",
						rewardXP,
						rewardAurels,
						ItemDefs[dropItemId].Name
					)
				)
			else
				notify(player, string.format("+%d XP · +%d Aurels", rewardXP, rewardAurels))
			end
			if enemyId == "Archon" then
				unlockClass(player, "AstralSovereign", "Defeated the Archon of Ash")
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
						notify(player, "Landmark Discovered: Ancient Shrine Obelisk (+45 XP)")
						unlockClass(player, "Pyromancer", "Attuned to the Ancient Shrine Obelisk")
						advanceQuest(player, "Discover", landmarkId, 1)
						ProgressionService.GrantXP(player, 45)
					else
						notify(player, "Ancient Shrine Obelisk — arcane runes resonate calmly.")
					end
				elseif kind == "NpcSmith" then
					notify(
						player,
						'Master Kaelen: "Mine Ore [E], harvest Sunleaf, forge at Anvil [C], and challenge the Sanctum!"'
					)
				elseif kind == "NpcMerchant" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_SHOP")
				elseif kind == "ForgeAnvil" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_FORGE")
				elseif kind == "AlchemyCauldron" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_ALCHEMY")
				elseif kind == "SanctumPortal" then
					local dest = desc:GetAttribute("Destination") :: Vector3?
					local char = player.Character
					local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
					if dest and root and root:IsA("BasePart") then
						root.CFrame = CFrame.new(dest)
						notify(
							player,
							(desc:GetAttribute("ArrivalMessage") :: string?) or "Entered new zone"
						)
					end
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

local function isNearPart(player: Player, partName: string): boolean
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	local target = if outpost then outpost:FindFirstChild(partName, true) else nil
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not target or not target:IsA("BasePart") or not root or not root:IsA("BasePart") then
		return false
	end
	return (target.Position - root.Position).Magnitude <= CombatTuning.Security.MaxInteractDistance
end

function ProgressionService.Init(remotes: RemotesTable)
	remotesRef = remotes

	Players.PlayerAdded:Connect(function(player: Player)
		local profile = ProfileStoreService.Load(player)
		player.CharacterAdded:Connect(function(character: Model)
			task.wait(0.1)
			character:SetAttribute("Mana", CombatTuning.Mana.MaxMana)
			applyRaceStats(player, character)
			attachWeaponVisual(character, profile.EquippedWeapon)
		end)
		if player.Character then
			player.Character:SetAttribute("Mana", CombatTuning.Mana.MaxMana)
			applyRaceStats(player, player.Character)
			attachWeaponVisual(player.Character, profile.EquippedWeapon)
		end
	end)

	for _, player in Players:GetPlayers() do
		local profile = ProfileStoreService.Load(player)
		if player.Character then
			player.Character:SetAttribute("Mana", CombatTuning.Mana.MaxMana)
			applyRaceStats(player, player.Character)
			attachWeaponVisual(player.Character, profile.EquippedWeapon)
		end
	end

	remotes.SelectRace.OnServerEvent:Connect(function(player: Player, raceId: unknown)
		if typeof(raceId) ~= "string" or not RaceDefs.ById[raceId] then
			return
		end
		local profile = ProfileStoreService.Get(player)
		if not profile then
			return
		end
		profile.RaceId = raceId
		profile.RaceChosen = true
		if player.Character then
			applyRaceStats(player, player.Character)
		end
		notify(
			player,
			"Lineage Chosen: "
				.. RaceDefs.ById[raceId].Name
				.. " ("
				.. RaceDefs.ById[raceId].BonusText
				.. ")"
		)
		ProfileStoreService.Sync(player)
	end)

	remotes.SwitchClass.OnServerEvent:Connect(function(player: Player, classId: unknown)
		if typeof(classId) ~= "string" then
			return
		end
		local profile = ProfileStoreService.Get(player)
		local spec = ClassDefs.ById[classId]
		if not profile or not spec or not profile.UnlockedClasses[classId] then
			return
		end
		profile.ActiveClassId = classId
		notify(player, "Switched Combat Path: " .. spec.Name)
		ProfileStoreService.Sync(player)
	end)

	remotes.CraftRecipe.OnServerEvent:Connect(function(player: Player, recipeId: unknown)
		if typeof(recipeId) ~= "string" then
			return
		end
		local recipe = findRecipe(recipeId)
		local profile = ProfileStoreService.Get(player)
		if not recipe or not profile then
			return
		end

		local stationName = if recipe.Profession == "Alchemy"
			then "AlchemyCauldron"
			else "ForgeAnvil"
		if not isNearPart(player, stationName) then
			notify(player, "Stand near the " .. stationName .. " to craft.")
			return
		end

		local profLevel = if recipe.Profession == "Alchemy"
			then profile.AlchemyLevel
			else profile.SmithingLevel
		if profLevel < recipe.RequiredLevel then
			notify(
				player,
				string.format("Requires %s Lv.%d", recipe.Profession, recipe.RequiredLevel)
			)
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

		profile.Inventory[recipe.ResultItemId] = (profile.Inventory[recipe.ResultItemId] or 0)
			+ recipe.ResultCount
		if recipe.Profession == "Alchemy" then
			profile.AlchemyXP += recipe.ProfessionXP
			while profile.AlchemyXP >= CombatTuning.Progression.ProfessionXpPerLevel do
				profile.AlchemyXP -= CombatTuning.Progression.ProfessionXpPerLevel
				profile.AlchemyLevel += 1
				notify(player, "Alchemy Level " .. tostring(profile.AlchemyLevel) .. "!")
			end
		else
			profile.SmithingXP += recipe.ProfessionXP
			while profile.SmithingXP >= CombatTuning.Progression.ProfessionXpPerLevel do
				profile.SmithingXP -= CombatTuning.Progression.ProfessionXpPerLevel
				profile.SmithingLevel += 1
				notify(player, "Smithing Level " .. tostring(profile.SmithingLevel) .. "!")
			end
		end

		local resultItem = ItemDefs[recipe.ResultItemId]
		if resultItem.Kind == "Weapon" then
			profile.EquippedWeapon = recipe.ResultItemId
			if player.Character then
				attachWeaponVisual(player.Character, profile.EquippedWeapon)
			end
		end
		if recipe.ResultItemId == "AstralEdge" then
			unlockClass(player, "AstralSovereign", "Forged the Astral Edge")
		end

		notify(player, string.format("Crafted: %s x%d", resultItem.Name, recipe.ResultCount))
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

	remotes.UseItem.OnServerEvent:Connect(function(player: Player, itemId: unknown)
		if typeof(itemId) ~= "string" then
			return
		end
		local profile = ProfileStoreService.Get(player)
		local item = ItemDefs[itemId]
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if
			not profile
			or not item
			or item.Kind ~= "Consumable"
			or not char
			or not hum
			or hum.Health <= 0
		then
			return
		end
		if (profile.Inventory[itemId] or 0) < 1 then
			return
		end
		profile.Inventory[itemId] -= 1
		if item.HealAmount then
			hum.Health = math.min(hum.MaxHealth, hum.Health + item.HealAmount)
			notify(player, string.format("%s (+%d HP)", item.Name, item.HealAmount))
		end
		if item.ManaAmount then
			local curMana = (char:GetAttribute("Mana") :: number?) or 0
			char:SetAttribute(
				"Mana",
				math.min(CombatTuning.Mana.MaxMana, curMana + item.ManaAmount)
			)
			notify(player, string.format("%s (+%d Mana)", item.Name, item.ManaAmount))
		end
		ProfileStoreService.Sync(player)
	end)

	remotes.TradeShop.OnServerEvent:Connect(
		function(player: Player, action: unknown, itemId: unknown)
			if typeof(action) ~= "string" or typeof(itemId) ~= "string" then
				return
			end
			local profile = ProfileStoreService.Get(player)
			local item = ItemDefs[itemId]
			if not profile or not item or not isNearPart(player, "MerchantLyra_TEMP_GREYBOX") then
				notify(player, "Stand near Merchant Lyra to trade.")
				return
			end

			if action == "Buy" and item.BuyPrice then
				if profile.Aurels < item.BuyPrice then
					notify(player, "Not enough Aurels.")
					return
				end
				profile.Aurels -= item.BuyPrice
				profile.Inventory[itemId] = (profile.Inventory[itemId] or 0) + 1
				notify(player, string.format("Bought %s (-%d Aurels)", item.Name, item.BuyPrice))
				ProfileStoreService.Sync(player)
			elseif action == "Sell" and item.SellPrice > 0 then
				if itemId == profile.EquippedWeapon and (profile.Inventory[itemId] or 0) <= 1 then
					notify(player, "Unequip weapon before selling your last copy.")
					return
				end
				if (profile.Inventory[itemId] or 0) < 1 then
					return
				end
				profile.Inventory[itemId] -= 1
				profile.Aurels += item.SellPrice
				notify(player, string.format("Sold %s (+%d Aurels)", item.Name, item.SellPrice))
				ProfileStoreService.Sync(player)
			end
		end
	)
end

return ProgressionService
