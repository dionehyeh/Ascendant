--!strict
--[[
	CombatService
	Server-authoritative 3-hit melee combo, starter Arcane Bolt projectile validation,
	and defense resolution (dodge i-frames, timed parry, and block damage mitigation).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatConstants = require(Shared.Constants.CombatConstants)
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local ResourceService = require(script.Parent.ResourceService)
local MovementService = require(script.Parent.MovementService)
local TargetDummyService = require(script.Parent.TargetDummyService)

type CombatIntentKind = CombatTypes.CombatIntentKind
type CombatIntentPayload = CombatTypes.CombatIntentPayload
type CombatFeedbackPayload = CombatTypes.CombatFeedbackPayload

type PlayerCombatState = {
	comboStep: number,
	lastSwingAt: number,
	nextSwingAllowedAt: number,
	nextBoltAllowedAt: number,
}

local INTENT_CHANNEL = NetworkConstants.CHANNELS.COMBAT_INTENT.name
local FEEDBACK_CHANNEL = NetworkConstants.CHANNELS.COMBAT_FEEDBACK.name

local CombatService = {
	Name = "CombatService",
	Dependencies = { "NetworkRouter", "ResourceService", "MovementService", "TargetDummyService" },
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

local function applyDamageToTarget(target: Model, damage: number, attackerUserId: number?)
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	local root = target.PrimaryPart or target:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end

	humanoid:TakeDamage(damage)
	broadcastFeedback({
		kind = "Hit",
		attackerUserId = attackerUserId,
		position = root.Position + Vector3.new(0, 1.5, 0),
		damage = damage,
	})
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

	local damage = CombatConstants.MELEE.COMBO_DAMAGE[state.comboStep] or CombatConstants.MELEE.COMBO_DAMAGE[1]

	broadcastFeedback({
		kind = "MeleeSwing",
		attackerUserId = player.UserId,
		origin = root.Position + dir * 2.2,
		direction = dir,
		comboStep = state.comboStep,
	})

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
						applyDamageToTarget(tagged, damage, player.UserId)
					end
				end
			end
		end
	end
end

local function handleCastPrimary(player: Player, state: PlayerCombatState, aimDirection: Vector3?)
	local character = player.Character
	local _, root = getCharacterParts(player)
	if not character or not root then
		return
	end

	if character:GetAttribute(MovementConstants.ATTRIBUTES.IS_DODGING) == true then
		return
	end

	local now = os.clock()
	if now < state.nextBoltAllowedAt then
		return
	end
	if not ResourceService.SpendMana(player, CombatConstants.ARCANE_BOLT.MANA_COST) then
		return
	end

	state.nextBoltAllowedAt = now + CombatConstants.ARCANE_BOLT.COOLDOWN_SECONDS

	local dir = sanitizeDirection(aimDirection, root.CFrame.LookVector)
	local origin = root.Position + Vector3.new(0, 1.0, 0) + dir * 2.0
	local maxRange = CombatConstants.ARCANE_BOLT.RANGE
	local hitRadius = CombatConstants.ARCANE_BOLT.HIT_RADIUS

	local bestTarget: Model? = nil
	local bestDistance = maxRange

	for _, tagged in ipairs(CollectionService:GetTagged(CombatConstants.TAGS.COMBAT_TARGET)) do
		if tagged:IsA("Model") and tagged ~= character then
			local targetHumanoid = tagged:FindFirstChildOfClass("Humanoid")
			local targetRoot = tagged.PrimaryPart or tagged:FindFirstChild("HumanoidRootPart")
			if targetHumanoid and targetHumanoid.Health > 0 and targetRoot and targetRoot:IsA("BasePart") then
				local toTarget = targetRoot.Position - origin
				local proj = toTarget:Dot(dir)
				if proj >= 0 and proj <= maxRange then
					local closestPoint = origin + dir * proj
					local perpDist = (targetRoot.Position - closestPoint).Magnitude
					if perpDist <= hitRadius and proj < bestDistance then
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
		origin = origin,
		direction = dir,
		duration = travelTime,
		radius = bestDistance,
	})

	if bestTarget then
		local hitTarget = bestTarget
		task.delay(travelTime, function()
			applyDamageToTarget(hitTarget, CombatConstants.ARCANE_BOLT.DAMAGE, player.UserId)
		end)
	end
end

local function onTotemPulse(pulsePos: Vector3, radius: number, baseDamage: number)
	for _, player in ipairs(Players:GetPlayers()) do
		local humanoid, root = getCharacterParts(player)
		if humanoid and root then
			local dist = (root.Position - pulsePos).Magnitude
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
			nextBoltAllowedAt = 0,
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
			handleCastPrimary(player, state, payload.aimDirection)
		end
	end, function(rawPayload: unknown): boolean
		if not Validation.IsTable(rawPayload) then
			return false
		end
		local payload = rawPayload :: { action: unknown }
		return payload.action == "LightAttack" or payload.action == "CastPrimary"
	end)

	TargetDummyService.PulseFired:Connect(onTotemPulse)
end

return CombatService
