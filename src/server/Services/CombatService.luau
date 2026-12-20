--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local Remotes = require(Shared.Net.Remotes)

local PartyGuildService = require(script.Parent.PartyGuildService)
local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)
local ProgressionService = require(script.Parent.ProgressionService)

type RemotesTable = Remotes.RemotesTable

local CombatService = {}

local lastRequestAt: { [Player]: number } = {}
local abilityReadyAt: { [Player]: { [string]: number } } = {}
local lightReadyAt: { [Player]: number } = {}
local heavyReadyAt: { [Player]: number } = {}
local dodgeReadyAt: { [Player]: number } = {}
local parryUntil: { [Player]: number } = {}
local guarding: { [Player]: boolean } = {}
local invulnerableUntil: { [Player]: number } = {}
local enemyContributors: { [Model]: { [Player]: boolean } } = {}

local function isFiniteVector(vec: Vector3): boolean
	return vec.X == vec.X and vec.Y == vec.Y and vec.Z == vec.Z
end

local function sanitizeAimDirection(rawDir: unknown): Vector3?
	if typeof(rawDir) ~= "Vector3" then
		return nil
	end
	local vec = rawDir :: Vector3
	if not isFiniteVector(vec) then
		return nil
	end
	local flat = Vector3.new(vec.X, 0, vec.Z)
	if flat.Magnitude < 0.001 then
		return nil
	end
	return flat.Unit
end

local function getAliveCharacter(player: Player): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not rootPart or not rootPart:IsA("BasePart") then
		return nil, nil, nil
	end
	return character, humanoid, rootPart
end

local function passRateLimit(player: Player): boolean
	local now = os.clock()
	local prev = lastRequestAt[player] or 0
	if (now - prev) < CombatTuning.Security.MinRequestInterval then
		return false
	end
	lastRequestAt[player] = now
	return true
end

local function applyStatusToEnemy(
	model: Model,
	status: string,
	attacker: Player,
	remotes: RemotesTable
)
	if status == "Burn" then
		model:SetAttribute("BurnUntil", os.clock() + 2.4)
		model:SetAttribute("BurnAttacker", attacker.UserId)
	elseif status == "Frostbite" then
		model:SetAttribute("FrostUntil", os.clock() + 3.2)
		if model.PrimaryPart then
			remotes.HitFeedback:FireClient(attacker, model.PrimaryPart.Position, 0, "Frost")
		end
	end
end

local function applyAreaHits(
	remotes: RemotesTable,
	attacker: Player,
	casterModel: Model,
	centerCFrame: CFrame,
	boxSize: Vector3,
	baseDamage: number,
	counterMultiplier: number,
	statusEffect: string?,
	grantMastery: boolean
)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { casterModel }

	local parts = Workspace:GetPartBoundsInBox(centerCFrame, boxSize, params)
	local seenModels: { [Model]: boolean } = {}
	local hitAny = false

	local furyUntil = (casterModel:GetAttribute("FuryUntil") :: number?) or 0
	local furyMult = if os.clock() <= furyUntil then 1.25 else 1.0
	local counterTalentMult = ProgressionService.GetCounterBonusScale(attacker)
	local profile = ProfileStoreService.Get(attacker)
	local enchantId = if profile then profile.WeaponEnchant else nil

	for _, part in parts do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not seenModels[model] then
			seenModels[model] = true
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				continue
			end

			local targetPlayer = Players:GetPlayerFromCharacter(model)
			if targetPlayer then
				if
					PartyGuildService.ArePvpOpponents(attacker, targetPlayer)
					and not CombatService.IsPlayerInvulnerable(targetPlayer)
				then
					local pvpDmg = math.floor(baseDamage * 0.5 + 0.5)
					humanoid:TakeDamage(pvpDmg)
					local pRoot = model.PrimaryPart or part
					remotes.HitFeedback:FireClient(attacker, pRoot.Position, pvpDmg, "Hit")
					remotes.HitFeedback:FireClient(
						targetPlayer,
						pRoot.Position,
						pvpDmg,
						"PlayerHit"
					)
				end
				continue
			end

			if model:GetAttribute("CombatTarget") == true then
				hitAny = true
				if not enemyContributors[model] then
					enemyContributors[model] = {}
				end
				enemyContributors[model][attacker] = true

				local isExposed = model:GetAttribute("Exposed") == true
				local mult = (if isExposed then (counterMultiplier * counterTalentMult) else 1.0)
					* furyMult
				local finalDamage = math.floor((baseDamage * mult) + 0.5)
				humanoid:TakeDamage(finalDamage)

				if statusEffect then
					applyStatusToEnemy(model, statusEffect, attacker, remotes)
				end
				if enchantId == "EmberEdge" then
					applyStatusToEnemy(model, "Burn", attacker, remotes)
				elseif enchantId == "FrostRune" then
					applyStatusToEnemy(model, "Frostbite", attacker, remotes)
				elseif enchantId == "VampiricAether" then
					local aHum = casterModel:FindFirstChildOfClass("Humanoid")
					if aHum and aHum.Health > 0 then
						aHum.Health = math.min(aHum.MaxHealth, aHum.Health + 4)
					end
					local maxMana = (attacker:GetAttribute("MaxMana") :: number?)
						or CombatTuning.Mana.MaxMana
					local curMana = (casterModel:GetAttribute("Mana") :: number?) or 0
					casterModel:SetAttribute("Mana", math.min(maxMana, curMana + 4))
				end

				local primary = model.PrimaryPart or part
				local tag = if isExposed and counterMultiplier > 1.0 then "Counter" else "Hit"
				remotes.HitFeedback:FireClient(attacker, primary.Position, finalDamage, tag)
			end
		end
	end

	if hitAny and grantMastery then
		ProgressionService.GrantSkillMasteryXP(attacker, 15)
	end
end

local function canCastAbilityForClass(player: Player, abilityId: string): boolean
	local profile = ProfileStoreService.Get(player)
	if not profile then
		return false
	end
	local classSpec = ClassDefs.ById[profile.ActiveClassId]
	if not classSpec then
		return false
	end
	return classSpec.PrimarySkillId == abilityId
		or classSpec.SecondarySkillId == abilityId
		or classSpec.UltimateSkillId == abilityId
end

function CombatService.IsPlayerInvulnerable(player: Player): boolean
	local untilTime = invulnerableUntil[player] or 0
	return os.clock() <= untilTime
end

function CombatService.EvaluateIncomingHit(
	player: Player,
	rawDamage: number
): ("Dodged" | "Parried" | "Guarded" | "Hit", number)
	if CombatService.IsPlayerInvulnerable(player) then
		return "Dodged", 0
	end
	local now = os.clock()
	if now <= (parryUntil[player] or 0) then
		return "Parried", 0
	end
	local char = player.Character
	local wardUntil = if char then ((char:GetAttribute("WardUntil") :: number?) or 0) else 0
	if guarding[player] == true or now <= wardUntil then
		return "Guarded", math.max(1, math.floor(rawDamage * CombatTuning.Combat.GuardDamageScale))
	end
	return "Hit", rawDamage
end

function CombatService.ConsumeContributors(model: Model): { [Player]: boolean }
	local map = enemyContributors[model] or {}
	enemyContributors[model] = nil
	return map
end

function CombatService.Init(remotes: RemotesTable)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastRequestAt[player] = nil
		abilityReadyAt[player] = nil
		lightReadyAt[player] = nil
		heavyReadyAt[player] = nil
		dodgeReadyAt[player] = nil
		parryUntil[player] = nil
		guarding[player] = nil
		invulnerableUntil[player] = nil
	end)

	-- Server-authoritative Mana regen + Wisp Companion support bolt loop
	task.spawn(function()
		local wispTick = 0
		while true do
			task.wait(0.25)
			wispTick += 1
			for _, player in Players:GetPlayers() do
				local char = player.Character
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
				if char and hum and hum.Health > 0 then
					local maxMana = (player:GetAttribute("MaxMana") :: number?)
						or CombatTuning.Mana.MaxMana
					local regen = (player:GetAttribute("ManaRegen") :: number?)
						or CombatTuning.Mana.RegenPerSecond
					local cur = (char:GetAttribute("Mana") :: number?) or maxMana
					if cur < maxMana then
						char:SetAttribute("Mana", math.min(maxMana, cur + regen * 0.25))
					end

					if wispTick % 10 == 0 and root and root:IsA("BasePart") then
						local profile = ProfileStoreService.Get(player)
						local outpost = Workspace:FindFirstChild("VerdantOutpost")
						if profile and profile.CompanionActive and outpost then
							for _, child in outpost:GetChildren() do
								if
									child:IsA("Model")
									and child:GetAttribute("CombatTarget") == true
									and child.PrimaryPart
								then
									local eHum = child:FindFirstChildOfClass("Humanoid")
									if
										eHum
										and eHum.Health > 0
										and (child.PrimaryPart.Position - root.Position).Magnitude
											<= 30
									then
										local dmg = 6 + profile.Level
										eHum:TakeDamage(dmg)
										if not enemyContributors[child] then
											enemyContributors[child] = {}
										end
										enemyContributors[child][player] = true
										remotes.HitFeedback:FireClient(
											player,
											child.PrimaryPart.Position,
											dmg,
											"Hit"
										)
										break
									end
								end
							end
						end
					end
				end
			end
		end
	end)

	remotes.DodgeIntent.OnServerEvent:Connect(function(player: Player)
		local character = getAliveCharacter(player)
		if not character then
			return
		end
		local now = os.clock()
		local cdScale = (player:GetAttribute("DashCooldownScale") :: number?) or 1.0
		local readyAt = dodgeReadyAt[player] or 0
		if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
			return
		end
		guarding[player] = false
		dodgeReadyAt[player] = now + (CombatTuning.Movement.DashCooldown * cdScale)
		local extraIframe = (player:GetAttribute("ExtraIframe") :: number?) or 0
		invulnerableUntil[player] = now + CombatTuning.Movement.DodgeIframeSeconds + extraIframe
	end)

	remotes.GuardState.OnServerEvent:Connect(function(player: Player, isDown: unknown)
		if typeof(isDown) ~= "boolean" then
			return
		end
		local character = getAliveCharacter(player)
		if not character then
			guarding[player] = false
			return
		end
		guarding[player] = isDown
		if isDown then
			parryUntil[player] = os.clock() + CombatTuning.Combat.ParryWindowSeconds
		end
	end)

	remotes.LightAttack.OnServerEvent:Connect(
		function(player: Player, rawStep: unknown, rawDir: unknown)
			if typeof(rawStep) ~= "number" or not passRateLimit(player) then
				return
			end
			local stepIndex = math.floor(rawStep)
			local stepSpec = CombatTuning.Combat.LightCombo[stepIndex]
			if not stepSpec then
				return
			end

			local now = os.clock()
			local readyAt = lightReadyAt[player] or 0
			if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
				return
			end

			local character, _, rootPart = getAliveCharacter(player)
			if not character or not rootPart then
				return
			end

			lightReadyAt[player] = now + stepSpec.CooldownSeconds
			local aimDir = sanitizeAimDirection(rawDir)
				or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit

			local totalDamage = stepSpec.Damage + ProgressionService.GetWeaponDamageBonus(player)
			local origin = rootPart.Position + aimDir * 1.5
			local boxCFrame =
				CFrame.lookAt(origin + aimDir * (stepSpec.RangeStuds * 0.5), origin + aimDir * 20)
			remotes.AttackEffect:FireAllClients(player, stepIndex, origin, aimDir)
			applyAreaHits(
				remotes,
				player,
				character,
				boxCFrame,
				Vector3.new(stepSpec.WidthStuds, 8, stepSpec.RangeStuds),
				totalDamage,
				stepSpec.CounterMultiplier,
				nil,
				false
			)
		end
	)

	remotes.HeavyAttack.OnServerEvent:Connect(function(player: Player, rawDir: unknown)
		if not passRateLimit(player) then
			return
		end
		local now = os.clock()
		if (now + CombatTuning.Security.CooldownGraceSeconds) < (heavyReadyAt[player] or 0) then
			return
		end
		local character, _, rootPart = getAliveCharacter(player)
		if not character or not rootPart then
			return
		end

		heavyReadyAt[player] = now + CombatTuning.Combat.HeavyCooldown
		local aimDir = sanitizeAimDirection(rawDir)
			or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit

		local totalDamage = CombatTuning.Combat.HeavyDamage
			+ ProgressionService.GetWeaponDamageBonus(player)
		local origin = rootPart.Position + aimDir * 1.8
		local boxCFrame = CFrame.lookAt(
			origin + aimDir * (CombatTuning.Combat.HeavyRange * 0.5),
			origin + aimDir * 25
		)
		remotes.AttackEffect:FireAllClients(player, 4, origin, aimDir)
		applyAreaHits(
			remotes,
			player,
			character,
			boxCFrame,
			Vector3.new(CombatTuning.Combat.HeavyWidth, 9, CombatTuning.Combat.HeavyRange),
			totalDamage,
			CombatTuning.Combat.HeavyCounterMult,
			nil,
			true
		)
	end)

	remotes.CastAbility.OnServerEvent:Connect(
		function(player: Player, abilityId: unknown, rawDir: unknown)
			if typeof(abilityId) ~= "string" or not passRateLimit(player) then
				return
			end
			if not canCastAbilityForClass(player, abilityId) then
				return
			end

			local spec = AbilityDefs[abilityId]
			if not spec then
				return
			end

			local character, humanoid, rootPart = getAliveCharacter(player)
			if not character or not humanoid or not rootPart then
				return
			end

			local now = os.clock()
			local playerCooldowns = abilityReadyAt[player]
			if not playerCooldowns then
				playerCooldowns = {}
				abilityReadyAt[player] = playerCooldowns
			end

			local readyAt = playerCooldowns[abilityId] or 0
			if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
				return
			end

			local maxMana = (player:GetAttribute("MaxMana") :: number?) or CombatTuning.Mana.MaxMana
			local curMana = (character:GetAttribute("Mana") :: number?) or maxMana
			if curMana < spec.ManaCost then
				remotes.NotifyToast:FireClient(
					player,
					"Not enough Mana (" .. tostring(spec.ManaCost) .. " required)"
				)
				return
			end

			character:SetAttribute("Mana", curMana - spec.ManaCost)
			local cdScale = (player:GetAttribute("CooldownScale") :: number?) or 1.0
			playerCooldowns[abilityId] = now + (spec.CooldownSeconds * cdScale)

			if spec.StatusEffect == "Ward" then
				character:SetAttribute("WardUntil", now + 4.0)
				remotes.NotifyToast:FireClient(player, "Aegis Ward Active (50% DR for 4s)")
			end

			local aimDir = sanitizeAimDirection(rawDir)
				or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit

			local totalDamage = spec.BaseDamage
				+ ProgressionService.GetWeaponDamageBonus(player)
				+ ProgressionService.GetSkillMasteryBonus(player)

			local origin = rootPart.Position + aimDir * 2.5
			remotes.AbilityEffect:FireAllClients(player, abilityId, origin, aimDir)

			task.delay(spec.WindupSeconds, function()
				if not character.Parent or humanoid.Health <= 0 then
					return
				end
				local castPos = rootPart.Position
				local boxCFrame: CFrame
				local boxSize: Vector3
				if spec.Kind == "Nova" or spec.Kind == "ShieldBurst" then
					boxCFrame = CFrame.new(castPos)
					boxSize = Vector3.new(spec.WidthStuds, 10, spec.WidthStuds)
				else
					local startPos = castPos + aimDir * 2.0
					boxCFrame = CFrame.lookAt(
						startPos + aimDir * (spec.RangeStuds * 0.5),
						startPos + aimDir * 40
					)
					boxSize = Vector3.new(spec.WidthStuds, 10, spec.RangeStuds)
				end
				applyAreaHits(
					remotes,
					player,
					character,
					boxCFrame,
					boxSize,
					totalDamage,
					spec.CounterMultiplier,
					spec.StatusEffect,
					true
				)
			end)
		end
	)
end

return CombatService
