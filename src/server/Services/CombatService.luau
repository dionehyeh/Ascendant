--!strict
--[[
	CombatService
	Server-authoritative 3-hit melee combo, data-driven Phase 3 SkillsConfig abilities
	(Arcane Bolt, Ember Cleave + Burn DoT, Tempest Surge, Sanctuary Mend),
	mastery progression, and Dodge/Parry/Block mitigation.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatConstants = require(Shared.Constants.CombatConstants)
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local SkillsConfig = require(Shared.Config.SkillsConfig)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local ResourceService = require(script.Parent.ResourceService)
local MovementService = require(script.Parent.MovementService)
local TargetDummyService = require(script.Parent.TargetDummyService)
local ProgressionService = require(script.Parent.ProgressionService)
local InventoryService = require(script.Parent.InventoryService)
local QuestService = require(script.Parent.QuestService)

type CombatIntentPayload = CombatTypes.CombatIntentPayload
type CombatFeedbackPayload = CombatTypes.CombatFeedbackPayload
type Phase3SkillDefinition = SkillsConfig.Phase3SkillDefinition

type PlayerCombatState = {
	comboStep: number,
	lastSwingAt: number,
	nextSwingAllowedAt: number,
	skillCooldowns: { [string]: number },
}

local INTENT_CHANNEL = NetworkConstants.CHANNELS.COMBAT_INTENT.name
local FEEDBACK_CHANNEL = NetworkConstants.CHANNELS.COMBAT_FEEDBACK.name

local CombatService = {
	Name = "CombatService",
	Dependencies = {
		"NetworkRouter",
		"ResourceService",
		"MovementService",
		"TargetDummyService",
		"ProgressionService",
		"InventoryService",
		"QuestService",
	},
}

local playerCombat: { [Player]: PlayerCombatState } = {}

local function getCharacterParts(player: Player): (Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil
	end
	return humanoid, root
end

local function sanitizeDirection(rawDir: unknown, fallbackLook: Vector3): Vector3
	if typeof(rawDir) ~= "Vector3" then
		return fallbackLook
	end
	local vec = rawDir :: Vector3
	if vec.X ~= vec.X or vec.Y ~= vec.Y or vec.Z ~= vec.Z or vec.Magnitude < 0.01 then
		return fallbackLook
	end
	return vec.Unit
end

local function broadcastFeedback(payload: CombatFeedbackPayload)
	NetworkRouter.FireAllClients(FEEDBACK_CHANNEL, payload)
end

local function rewardTargetDefeat(attacker: Player?, target: Model)
	if not attacker or not attacker.Parent then
		return
	end

	local targetKind = target:GetAttribute("TargetKind")
	if targetKind == "GladeCreature" then
		local xpReward = target:GetAttribute("XpReward")
		local crownsReward = target:GetAttribute("CrownsReward")
		local dropItemId = target:GetAttribute("DropItemId")

		if type(xpReward) == "number" and xpReward > 0 then
			ProgressionService.AddExperience(attacker, xpReward)
		end
		if type(crownsReward) == "number" and crownsReward > 0 then
			ProgressionService.AddCrowns(attacker, crownsReward)
		end
		if type(dropItemId) == "string" and #dropItemId > 0 then
			InventoryService.AddItem(attacker, dropItemId, 1)
		end

		QuestService.RecordProgress(attacker, "KillCreature", "GladeCreature", 1)
	end
end

local function applyDamageToTarget(target: Model, damage: number, attacker: Player?, isBurnTick: boolean?)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	local root = target.PrimaryPart or target:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end

	local wasAlive = humanoid.Health > 0
	humanoid:TakeDamage(damage)

	broadcastFeedback({
		kind = if isBurnTick then "BurnTick" else "Hit",
		attackerUserId = if attacker then attacker.UserId else nil,
		position = root.Position + Vector3.new(0, 1.5, 0),
		damage = damage,
	})

	if attacker and not isBurnTick and target:GetAttribute("TargetKind") == "TrainingDummy" then
		QuestService.RecordProgress(attacker, "HitTarget", "TrainingDummy", 1)
	end

	if wasAlive and humanoid.Health <= 0 then
		rewardTargetDefeat(attacker, target)
	end
end

local function applyBurnDoT(target: Model, damagePerTick: number, ticks: number, attacker: Player)
	task.spawn(function()
		for _ = 1, ticks do
			task.wait(1.0)
			local humanoid = target:FindFirstChildOfClass("Humanoid")
			if not target.Parent or not humanoid or humanoid.Health <= 0 then
				return
			end
			applyDamageToTarget(target, damagePerTick, attacker, true)
		end
	end)
end

local function handleLightAttack(player: Player, state: PlayerCombatState, aimDirection: Vector3?)
	local character = player.Character
	local _, root = getCharacterParts(player)
	if not character or not root then
		return
	end

	if character:GetAttribute(MovementConstants.ATTRIBUTES.IS_DODGING) == true then
		return
	end
	if character:GetAttribute(MovementConstants.ATTRIBUTES.IS_BLOCKING) == true then
		return
	end

	local now = os.clock()
	if now < state.nextSwingAllowedAt then
		return
	end
	if not ResourceService.SpendStamina(player, CombatConstants.MELEE.STAMINA_COST) then
		return
	end

	if (now - state.lastSwingAt) > CombatConstants.MELEE.COMBO_RESET_SECONDS then
		state.comboStep = 1
	else
		state.comboStep = (state.comboStep % #CombatConstants.MELEE.COMBO_DAMAGE) + 1
	end
	state.lastSwingAt = now
	state.nextSwingAllowedAt = now + CombatConstants.MELEE.SWING_COOLDOWN_SECONDS

	local flatLook = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	local baseForward = if flatLook.Magnitude > 0.05 then flatLook.Unit else root.CFrame.LookVector
	local dir = sanitizeDirection(aimDirection, baseForward)
	local flatDir = Vector3.new(dir.X, 0, dir.Z)
	if flatDir.Magnitude > 0.05 then
		dir = flatDir.Unit
	end

	local baseDamage = CombatConstants.MELEE.COMBO_DAMAGE[state.comboStep] or CombatConstants.MELEE.COMBO_DAMAGE[1]
	local meleeBonus, _ = ProgressionService.GetDamageBonuses(player)
	local masteryMult = ProgressionService.GetMasteryBonusMultiplier(player, "Swordsmanship")
	local finalDamage = math.floor((baseDamage + meleeBonus) * masteryMult)

	broadcastFeedback({
		kind = "MeleeSwing",
		attackerUserId = player.UserId,
		origin = root.Position + dir * 2.2,
		direction = dir,
		comboStep = state.comboStep,
	})

	local landedHit = false
	for _, tagged in ipairs(CollectionService:GetTagged(CombatConstants.TAGS.COMBAT_TARGET)) do
		if tagged:IsA("Model") and tagged ~= character then
			local targetHumanoid = tagged:FindFirstChildOfClass("Humanoid")
			local targetRoot = tagged.PrimaryPart or tagged:FindFirstChild("HumanoidRootPart")
			if targetHumanoid and targetHumanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
				local offset = targetRoot.Position - root.Position
				local flatOffset = Vector3.new(offset.X, 0, offset.Z)
				local distance = flatOffset.Magnitude
				if distance <= CombatConstants.MELEE.RANGE then
					local withinCloseRange = distance <= CombatConstants.MELEE.HIT_RADIUS
					local inCone = distance > 0.05 and dir:Dot(flatOffset.Unit) >= CombatConstants.MELEE.MIN_DOT
					if withinCloseRange or inCone then
						applyDamageToTarget(tagged, finalDamage, player, false)
						landedHit = true
					end
				end
			end
		end
	end

	if landedHit then
		ProgressionService.IncrementMastery(player, "Swordsmanship", 1)
	end
end

local function handleSkillCast(player: Player, state: PlayerCombatState, skillId: string, aimDirection: Vector3?)
	local character = player.Character
	local _, root = getCharacterParts(player)
	if not character or not root then
		return
	end

	if character:GetAttribute(MovementConstants.ATTRIBUTES.IS_DODGING) == true then
		return
	end

	local skill = SkillsConfig:Get(skillId) :: Phase3SkillDefinition?
	if not skill then
		return
	end

	local now = os.clock()
	if now < (state.skillCooldowns[skill.id] or 0) then
		return
	end
	if skill.staminaCost > 0 and ResourceService.GetStamina(player) < skill.staminaCost then
		return
	end
	if skill.manaCost > 0 and not ResourceService.SpendMana(player, skill.manaCost) then
		return
	end
	if skill.staminaCost > 0 then
		ResourceService.SpendStamina(player, skill.staminaCost)
	end

	state.skillCooldowns[skill.id] = now + skill.cooldownSeconds

	local _, magicBonus = ProgressionService.GetDamageBonuses(player)
	local masteryMult = ProgressionService.GetMasteryBonusMultiplier(player, skill.affinity)
	local scaledDamage = math.floor((skill.baseDamage + magicBonus) * masteryMult)

	if skill.kind == "Projectile" then
		local dir = sanitizeDirection(aimDirection, root.CFrame.LookVector)
		local origin = root.Position + Vector3.new(0, 1.0, 0) + dir * 2.0
		local bestTarget: Model? = nil
		local bestDistance = skill.range

		for _, tagged in ipairs(CollectionService:GetTagged(CombatConstants.TAGS.COMBAT_TARGET)) do
			if tagged:IsA("Model") and tagged ~= character then
				local targetHumanoid = tagged:FindFirstChildOfClass("Humanoid")
				local targetRoot = tagged.PrimaryPart or tagged:FindFirstChild("HumanoidRootPart")
				if targetHumanoid and targetHumanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
					local toTarget = targetRoot.Position - origin
					local proj = toTarget:Dot(dir)
					if proj >= 0 and proj <= skill.range then
						local closestPoint = origin + dir * proj
						local perpDist = (targetRoot.Position - closestPoint).Magnitude
						if perpDist <= skill.radius and proj < bestDistance then
							bestDistance = proj
							bestTarget = tagged
						end
					end
				end
			end
		end

		local travelTime = bestDistance / CombatConstants.ARCANE_BOLT.SPEED
		broadcastFeedback({
			kind = "BoltCast",
			attackerUserId = player.UserId,
			skillId = skill.id,
			origin = origin,
			direction = dir,
			duration = travelTime,
			radius = bestDistance,
			color = skill.accentColor,
		})

		if bestTarget then
			local hitTarget = bestTarget
			task.delay(travelTime, function()
				applyDamageToTarget(hitTarget, scaledDamage, player, false)
			end)
		end
	elseif skill.kind == "Cone" then
		local flatLook = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		local baseForward = if flatLook.Magnitude > 0.05 then flatLook.Unit else root.CFrame.LookVector
		local dir = sanitizeDirection(aimDirection, baseForward)
		local flatDir = Vector3.new(dir.X, 0, dir.Z)
		if flatDir.Magnitude > 0.05 then
			dir = flatDir.Unit
		end

		broadcastFeedback({
			kind = "SkillWave",
			attackerUserId = player.UserId,
			skillId = skill.id,
			origin = root.Position + dir * 3.0,
			direction = dir,
			radius = skill.range,
			color = skill.accentColor,
		})

		for _, tagged in ipairs(CollectionService:GetTagged(CombatConstants.TAGS.COMBAT_TARGET)) do
			if tagged:IsA("Model") and tagged ~= character then
				local targetHumanoid = tagged:FindFirstChildOfClass("Humanoid")
				local targetRoot = tagged.PrimaryPart or tagged:FindFirstChild("HumanoidRootPart")
				if targetHumanoid and targetHumanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
					local offset =
						Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
					local dist = offset.Magnitude
					if
						dist <= skill.range
						and (dist <= skill.radius or (dist > 0.05 and dir:Dot(offset.Unit) >= -0.05))
					then
						applyDamageToTarget(tagged, scaledDamage, player, false)
						if skill.burnDamagePerTick and skill.burnTicks then
							applyBurnDoT(tagged, skill.burnDamagePerTick, skill.burnTicks, player)
						end
					end
				end
			end
		end
	elseif skill.kind == "Nova" then
		broadcastFeedback({
			kind = "TotemPulse",
			attackerUserId = player.UserId,
			skillId = skill.id,
			position = root.Position - Vector3.new(0, 2.2, 0),
			radius = skill.radius,
			color = skill.accentColor,
		})

		for _, tagged in ipairs(CollectionService:GetTagged(CombatConstants.TAGS.COMBAT_TARGET)) do
			if tagged:IsA("Model") and tagged ~= character then
				local targetHumanoid = tagged:FindFirstChildOfClass("Humanoid")
				local targetRoot = tagged.PrimaryPart or tagged:FindFirstChild("HumanoidRootPart")
				if targetHumanoid and targetHumanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
					if (targetRoot.Position - root.Position).Magnitude <= skill.radius then
						applyDamageToTarget(tagged, scaledDamage, player, false)
					end
				end
			end
		end
	elseif skill.kind == "Heal" then
		local healAmt = skill.healAmount or 35
		ResourceService.Heal(player, healAmt)
		broadcastFeedback({
			kind = "HealPulse",
			targetUserId = player.UserId,
			position = root.Position,
			damage = healAmt,
			radius = skill.radius,
			color = skill.accentColor,
		})
	end

	ProgressionService.IncrementMastery(player, skill.affinity, 1)
end

function CombatService.ApplyAreaAttackOnPlayers(originPos: Vector3, radius: number, baseDamage: number)
	for _, player in ipairs(Players:GetPlayers()) do
		local humanoid, root = getCharacterParts(player)
		if humanoid and root then
			local dist = (root.Position - originPos).Magnitude
			if dist <= radius then
				if MovementService.IsInvulnerable(player) then
					broadcastFeedback({
						kind = "Dodged",
						targetUserId = player.UserId,
						position = root.Position + Vector3.new(0, 2, 0),
					})
				else
					local isBlocking, isParry = MovementService.GetBlockState(player)
					if isParry then
						ResourceService.RestoreMana(player, 15)
						broadcastFeedback({
							kind = "Parried",
							targetUserId = player.UserId,
							position = root.Position + Vector3.new(0, 2, 0),
						})
					elseif isBlocking then
						local mitigated =
							math.max(1, math.floor(baseDamage * MovementConstants.BLOCK.BLOCK_DAMAGE_MULTIPLIER))
						humanoid:TakeDamage(mitigated)
						broadcastFeedback({
							kind = "Blocked",
							targetUserId = player.UserId,
							position = root.Position + Vector3.new(0, 2, 0),
							damage = mitigated,
						})
					else
						humanoid:TakeDamage(baseDamage)
						broadcastFeedback({
							kind = "Hit",
							targetUserId = player.UserId,
							position = root.Position + Vector3.new(0, 2, 0),
							damage = baseDamage,
						})
					end
				end
			end
		end
	end
end

function CombatService:Init()
	local function setupPlayer(player: Player)
		playerCombat[player] = {
			comboStep = 0,
			lastSwingAt = 0,
			nextSwingAllowedAt = 0,
			skillCooldowns = {},
		}
	end

	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		playerCombat[player] = nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		setupPlayer(player)
	end

	NetworkRouter.OnEvent(INTENT_CHANNEL, function(player: Player, rawPayload: unknown)
		local state = playerCombat[player]
		if not state then
			return
		end
		local payload = rawPayload :: CombatIntentPayload
		if payload.action == "LightAttack" then
			handleLightAttack(player, state, payload.aimDirection)
		elseif payload.action == "CastPrimary" then
			handleSkillCast(player, state, "arcane_bolt", payload.aimDirection)
		elseif payload.action == "CastSkill" and type(payload.skillId) == "string" then
			handleSkillCast(player, state, payload.skillId, payload.aimDirection)
		end
	end, function(rawPayload: unknown): boolean
		if not Validation.IsTable(rawPayload) then
			return false
		end
		local payload = rawPayload :: { action: unknown, skillId: unknown }
		if payload.action == "LightAttack" or payload.action == "CastPrimary" then
			return true
		end
		if payload.action == "CastSkill" then
			return Validation.IsNonEmptyString(payload.skillId, 32)
		end
		return false
	end)

	TargetDummyService.PulseFired:Connect(CombatService.ApplyAreaAttackOnPlayers)
end

return CombatService
