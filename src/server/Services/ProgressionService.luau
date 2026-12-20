--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local EnchantDefs = require(Shared.Definitions.EnchantDefs)
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)

local PartyGuildService = require(script.Parent.PartyGuildService)
local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)

type RemotesTable = Remotes.RemotesTable

local WAYSTONES: { { Id: string, Name: string, Dest: Vector3 } } = {
	{ Id = "OutpostWaystone", Name = "Verdant Outpost Plaza", Dest = Vector3.new(0, 4, 36) },
	{ Id = "FrostWaystone", Name = "Frostfang Ridge", Dest = Vector3.new(152, 4, -10) },
	{ Id = "EmberWaystone", Name = "Emberpeak Caldera", Dest = Vector3.new(-152, 4, -10) },
}

local ProgressionService = {}

local remotesRef: RemotesTable

local function notify(player: Player, text: string)
	remotesRef.NotifyToast:FireClient(player, text)
end

local function applyPlayerStats(player: Player, character: Model)
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return
	end
	local race = RaceDefs.ById[profile.RaceId] or RaceDefs.List[1]
	local evolved = profile.RaceEvolved
	local cdScale = if evolved and race.Id == "Astralborn" then 0.78 else race.CooldownScale
	local speedBonus = race.SpeedBonus
		+ (if evolved and race.Id == "Sylvan" then 3 elseif evolved then 2 else 0)
	local raceHp = race.MaxHealthBonus
		+ (if evolved and race.Id == "Drakkin" then 30 elseif evolved then 15 else 0)
	local armorItem = if profile.EquippedArmor then ItemDefs[profile.EquippedArmor] else nil
	local armorHp = if armorItem and armorItem.HealthBonus then armorItem.HealthBonus else 0

	player:SetAttribute("CooldownScale", cdScale)
	player:SetAttribute("SpeedBonus", speedBonus)

	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		local maxHp = 100 + (profile.Level - 1) * 10 + raceHp + armorHp
		hum.MaxHealth = maxHp
		hum.Health = math.min(hum.Health, maxHp)
		hum.WalkSpeed = CombatTuning.Movement.BaseWalkSpeed + speedBonus
	end
end

local function attachWeaponVisual(character: Model, itemId: string, enchantId: string?)
	local existing = character:FindFirstChild("EquippedBlade_TEMP_GREYBOX")
	if existing then
		existing:Destroy()
	end

	local item = ItemDefs[itemId] or ItemDefs.StarterBlade
	local enchant = if enchantId then EnchantDefs.ById[enchantId] else nil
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
	guard.Size = Vector3.new(1.0, 0.22, 0.4)
	guard.Color = Color3.fromRGB(205, 175, 105)
	guard.Material = Enum.Material.Metal
	guard.CanCollide = false
	guard.Massless = true
	guard.CFrame = handle.CFrame * CFrame.new(0, 0.55, 0)
	guard.Parent = sword

	local bladeColor = if enchant
		then enchant.GlowColor
		else (item.BladeColor or Color3.fromRGB(200, 208, 220))
	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.28, 4.0, 0.1)
	blade.Color = bladeColor
	blade.Material = if enchant
		then Enum.Material.Neon
		else (item.BladeMaterial or Enum.Material.Metal)
	blade.CanCollide = false
	blade.Massless = true
	blade.CFrame = handle.CFrame * CFrame.new(0, 2.55, 0)
	blade.Parent = sword

	local baseAtt = Instance.new("Attachment")
	baseAtt.Position = Vector3.new(0, -1.6, 0)
	baseAtt.Parent = blade
	local tipAtt = Instance.new("Attachment")
	tipAtt.Position = Vector3.new(0, 1.9, 0)
	tipAtt.Parent = blade

	local trail = Instance.new("Trail")
	trail.Name = "BladeTrail"
	trail.Attachment0 = baseAtt
	trail.Attachment1 = tipAtt
	trail.Color = ColorSequence.new(bladeColor)
	trail.Lifetime = 0.22
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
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
						"Quest Complete: %s (+%d XP, +%dA)",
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
	local mult = if profile.FactionId == "DawnVanguard" then 1.1 else 1.0
	profile.XP += math.floor(amount * mult + 0.5)
	while profile.XP >= CombatTuning.Progression.XpForNextLevel(profile.Level) do
		profile.XP -= CombatTuning.Progression.XpForNextLevel(profile.Level)
		profile.Level += 1
		if player.Character then
			applyPlayerStats(player, player.Character)
		end
		notify(player, "LEVEL UP! Level " .. tostring(profile.Level) .. " (+10 HP, +2 Power)")
	end
	PartyGuildService.GrantGuildXP(player, math.floor(amount * 0.5))
	ProfileStoreService.Sync(player)
end

function ProgressionService.GrantSkillMasteryXP(player: Player, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile or amount <= 0 then
		return
	end
	local mult = if profile.FactionId == "ArcaneConcord" then 1.15 else 1.0
	profile.SkillMasteryXP += math.floor(amount * mult + 0.5)
	local req = CombatTuning.Progression.SkillMasteryXpPerRank
	while profile.SkillMasteryXP >= req do
		profile.SkillMasteryXP -= req
		profile.SkillMasteryRank += 1
		notify(
			player,
			"Skill Mastery Rank " .. tostring(profile.SkillMasteryRank) .. " (+4 Skill Power/rank)"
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
			local goldMult = if profile.FactionId == "IronSyndicate" then 1.12 else 1.0
			local gold = math.floor(rewardAurels * goldMult + 0.5)
			profile.Aurels += gold
			if dropItemId and ItemDefs[dropItemId] then
				profile.Inventory[dropItemId] = (profile.Inventory[dropItemId] or 0) + 1
				notify(
					player,
					string.format("+%d XP · +%dA · %s", rewardXP, gold, ItemDefs[dropItemId].Name)
				)
			else
				notify(player, string.format("+%d XP · +%dA", rewardXP, gold))
			end

			if enemyId == "Stalker" then
				unlockClass(player, "Shadowstalker", "Defeated a Ruin Stalker")
			elseif enemyId == "Archon" or enemyId == "ChronoTitan" then
				unlockClass(player, "AstralSovereign", "Vanquished a Sanctum/World Boss")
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
						if landmarkId == "ShrineObelisk" then
							unlockClass(player, "Pyromancer", "Attuned to Ancient Shrine Obelisk")
						elseif landmarkId == "EmberAltar" then
							unlockClass(
								player,
								"Shadowstalker",
								"Attuned to Emberpeak Shadow Altar"
							)
						end
						notify(player, "Landmark Discovered: " .. landmarkId .. " (+55 XP)")
						advanceQuest(player, "Discover", landmarkId, 1)
						ProgressionService.GrantXP(player, 55)
					else
						notify(player, landmarkId .. " — mana runes pulse gently.")
					end
				elseif kind == "Waystone" then
					local wid = desc:GetAttribute("LandmarkId") :: string?
					if wid and not profile.Discoveries[wid] then
						profile.Discoveries[wid] = true
						if wid == "FrostWaystone" then
							unlockClass(player, "Frostwarden", "Attuned to Frostfang Waystone")
						end
						advanceQuest(player, "Discover", wid, 1)
						ProgressionService.GrantXP(player, 50)
					end
					remotesRef.NotifyToast:FireClient(player, "OPEN_WAYSTONES")
				elseif kind == "TerritoryBanner" then
					local tid = desc:GetAttribute("TerritoryId") :: string?
					if tid then
						PartyGuildService.ClaimTerritory(player, tid)
					end
				elseif kind == "TogglePvp" then
					PartyGuildService.TogglePvp(player)
				elseif kind == "NpcSmith" then
					notify(
						player,
						'Master Kaelen: "Hold [Z] to Parry slams, press [X] for Heavy Break, [T] for Waystones!"'
					)
				elseif kind == "NpcMerchant" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_SHOP")
				elseif kind == "ForgeAnvil" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_FORGE")
				elseif kind == "AlchemyCauldron" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_ALCHEMY")
				elseif kind == "EnchantAltar" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_ENCHANT")
				elseif kind == "OpenGuild" then
					remotesRef.NotifyToast:FireClient(player, "OPEN_GUILD")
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
			applyPlayerStats(player, character)
			attachWeaponVisual(character, profile.EquippedWeapon, profile.WeaponEnchant)
		end)
		if player.Character then
			player.Character:SetAttribute("Mana", CombatTuning.Mana.MaxMana)
			applyPlayerStats(player, player.Character)
			attachWeaponVisual(player.Character, profile.EquippedWeapon, profile.WeaponEnchant)
		end
	end)

	for _, player in Players:GetPlayers() do
		local profile = ProfileStoreService.Load(player)
		if player.Character then
			player.Character:SetAttribute("Mana", CombatTuning.Mana.MaxMana)
			applyPlayerStats(player, player.Character)
			attachWeaponVisual(player.Character, profile.EquippedWeapon, profile.WeaponEnchant)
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
			applyPlayerStats(player, player.Character)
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

	remotes.EvolveRace.OnServerEvent:Connect(function(player: Player)
		local profile = ProfileStoreService.Get(player)
		if not profile or profile.RaceEvolved then
			return
		end
		if profile.Level < CombatTuning.Progression.EvolutionRequiredLevel then
			notify(
				player,
				"Race Evolution requires Level "
					.. tostring(CombatTuning.Progression.EvolutionRequiredLevel)
					.. "+"
			)
			return
		end
		profile.RaceEvolved = true
		local race = RaceDefs.ById[profile.RaceId]
		if player.Character then
			applyPlayerStats(player, player.Character)
		end
		notify(player, "EVOLVED into " .. race.EvolvedName .. " (" .. race.EvolvedBonusText .. ")!")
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
				attachWeaponVisual(player.Character, profile.EquippedWeapon, profile.WeaponEnchant)
			end
		elseif resultItem.Kind == "Armor" then
			profile.EquippedArmor = recipe.ResultItemId
			if player.Character then
				applyPlayerStats(player, player.Character)
			end
		end
		if recipe.ResultItemId == "AstralEdge" then
			unlockClass(player, "AstralSovereign", "Forged the Astral Edge")
		end

		notify(player, string.format("Crafted: %s x%d", resultItem.Name, recipe.ResultCount))
		advanceQuest(player, "Craft", recipe.ResultItemId, 1)
		ProfileStoreService.Sync(player)
	end)

	remotes.EnchantWeapon.OnServerEvent:Connect(function(player: Player, enchantId: unknown)
		if typeof(enchantId) ~= "string" then
			return
		end
		local enchant = EnchantDefs.ById[enchantId]
		local profile = ProfileStoreService.Get(player)
		if not enchant or not profile or not isNearPart(player, "EnchantAltar") then
			notify(player, "Stand near the Runic Enchanting Altar to enchant.")
			return
		end
		if (profile.Inventory[enchant.IngredientId] or 0) < enchant.IngredientCount then
			notify(player, "Missing " .. ItemDefs[enchant.IngredientId].Name)
			return
		end
		if profile.Aurels < enchant.AurelsCost then
			notify(player, "Requires " .. tostring(enchant.AurelsCost) .. " Aurels.")
			return
		end

		profile.Inventory[enchant.IngredientId] -= enchant.IngredientCount
		profile.Aurels -= enchant.AurelsCost
		profile.WeaponEnchant = enchant.Id
		profile.EnchantingXP += 60
		if profile.EnchantingXP >= CombatTuning.Progression.ProfessionXpPerLevel then
			profile.EnchantingXP -= CombatTuning.Progression.ProfessionXpPerLevel
			profile.EnchantingLevel += 1
		end
		if player.Character then
			attachWeaponVisual(player.Character, profile.EquippedWeapon, profile.WeaponEnchant)
		end
		notify(player, "Enchanted weapon with " .. enchant.Name .. "!")
		ProfileStoreService.Sync(player)
	end)

	remotes.EquipItem.OnServerEvent:Connect(function(player: Player, itemId: unknown)
		if typeof(itemId) ~= "string" then
			return
		end
		local profile = ProfileStoreService.Get(player)
		local item = ItemDefs[itemId]
		if not profile or not item or (profile.Inventory[itemId] or 0) < 1 then
			return
		end
		if item.Kind == "Weapon" then
			profile.EquippedWeapon = itemId
			if player.Character then
				attachWeaponVisual(player.Character, itemId, profile.WeaponEnchant)
			end
		elseif item.Kind == "Armor" then
			profile.EquippedArmor = itemId
			if player.Character then
				applyPlayerStats(player, player.Character)
			end
		else
			return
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
		if item.FurySeconds then
			char:SetAttribute("FuryUntil", os.clock() + item.FurySeconds)
			notify(player, string.format("%s (+25%% Power for %ds!)", item.Name, item.FurySeconds))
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
				notify(player, string.format("Bought %s (-%dA)", item.Name, item.BuyPrice))
				ProfileStoreService.Sync(player)
			elseif action == "Sell" and item.SellPrice > 0 then
				if
					(itemId == profile.EquippedWeapon or itemId == profile.EquippedArmor)
					and (profile.Inventory[itemId] or 0) <= 1
				then
					notify(player, "Unequip item before selling your last copy.")
					return
				end
				if (profile.Inventory[itemId] or 0) < 1 then
					return
				end
				profile.Inventory[itemId] -= 1
				profile.Aurels += item.SellPrice
				notify(player, string.format("Sold %s (+%dA)", item.Name, item.SellPrice))
				ProfileStoreService.Sync(player)
			end
		end
	)

	remotes.FastTravel.OnServerEvent:Connect(function(player: Player, waystoneId: unknown)
		if typeof(waystoneId) ~= "string" then
			return
		end
		local char = player.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if not root or not root:IsA("BasePart") then
			return
		end
		for _, w in WAYSTONES do
			if w.Id == waystoneId then
				root.CFrame = CFrame.new(w.Dest)
				notify(player, "Waystone Teleport: " .. w.Name)
				return
			end
		end
	end)
end

return ProgressionService
