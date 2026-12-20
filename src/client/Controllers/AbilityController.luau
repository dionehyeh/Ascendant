--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)
local ClassDefs = require(Shared.Definitions.ClassDefs)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

local CameraController = require(script.Parent.CameraController)
local GraphicsController = require(script.Parent.GraphicsController)
local MovementController = require(script.Parent.MovementController)
local ProceduralAnimController = require(script.Parent.ProceduralAnimController)
local ProfileClientState = require(script.Parent.ProfileClientState)

type AbilitySpec = GameTypes.AbilitySpec
type RemotesTable = Remotes.RemotesTable

local AbilityController = {}

local remotesRef: RemotesTable
local cooldownEndsAt: { [string]: number } = {}

local function spawnWindupRing(character: Model, spec: AbilitySpec)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end

	local ring = Instance.new("Part")
	ring.Name = "SkillWindupRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.2, 6, 6)
	ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.5, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.Material = Enum.Material.Neon
	ring.Color = spec.Color
	ring.Transparency = 0.25
	ring.Parent = Workspace

	TweenService:Create(
		ring,
		TweenInfo.new(spec.WindupSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.2, 10, 10), Transparency = 1 }
	):Play()

	task.delay(spec.WindupSeconds + 0.05, function()
		ring:Destroy()
	end)
end

local function spawnSkillVfx(spec: AbilitySpec, origin: Vector3, dir: Vector3)
	local particleScale = GraphicsController.GetParticleScale()

	if spec.Kind == "Nova" or spec.Kind == "ShieldBurst" then
		local sphere = Instance.new("Part")
		sphere.Name = "RadialSkillVFX"
		sphere.Shape = Enum.PartType.Ball
		sphere.Size = Vector3.new(4, 4, 4)
		sphere.Position = origin
		sphere.Anchored = true
		sphere.CanCollide = false
		sphere.Material = Enum.Material.Neon
		sphere.Color = spec.Color
		sphere.Transparency = 0.25
		sphere.Parent = Workspace

		TweenService:Create(
			sphere,
			TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = Vector3.new(spec.WidthStuds, spec.WidthStuds * 0.45, spec.WidthStuds),
				Transparency = 1,
			}
		):Play()
		task.delay(0.35, function()
			sphere:Destroy()
		end)
		return
	end

	if spec.Kind == "Judgement" then
		CameraController.AddFovPulse(7)
		local beam = Instance.new("Part")
		beam.Name = "SovereignBeam"
		beam.Size = Vector3.new(spec.WidthStuds * 0.65, 22, spec.RangeStuds)
		beam.CFrame = CFrame.lookAt(
			origin + dir * (spec.RangeStuds * 0.5) + Vector3.new(0, 7, 0),
			origin + dir * 80
		)
		beam.Anchored = true
		beam.CanCollide = false
		beam.Material = Enum.Material.Neon
		beam.Color = spec.Color
		beam.Transparency = 0.2
		beam.Parent = Workspace

		TweenService:Create(
			beam,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(spec.WidthStuds, 2, spec.RangeStuds), Transparency = 1 }
		):Play()
		task.delay(0.48, function()
			beam:Destroy()
		end)
		return
	end

	-- Wave / Bolt / DashSlash / BlinkStrike projectile ribbon
	local travelTime = spec.RangeStuds / spec.TravelSpeed
	local part = Instance.new("Part")
	part.Name = spec.Id .. "_VFX"
	part.Size = if spec.Kind == "Bolt"
		then Vector3.new(2.0, 2.0, 6.0)
		else Vector3.new(spec.WidthStuds, 2.8, 1.8)
	part.CFrame = CFrame.lookAt(origin, origin + dir)
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.Neon
	part.Color = spec.Color
	part.Transparency = 0.12
	part.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(spec.Color, Color3.new(1, 1, 1))
	emitter.Size = NumberSequence.new(0.65, 0)
	emitter.Lifetime = NumberRange.new(0.18, 0.34)
	emitter.Speed = NumberRange.new(3, 8)
	emitter.Rate = math.max(8, math.floor(42 * particleScale))
	emitter.Parent = part

	local endCFrame =
		CFrame.lookAt(origin + dir * spec.RangeStuds, origin + dir * (spec.RangeStuds + 5))
	TweenService:Create(
		part,
		TweenInfo.new(travelTime, Enum.EasingStyle.Linear),
		{ CFrame = endCFrame, Transparency = 0.85 }
	):Play()

	task.delay(travelTime + 0.15, function()
		emitter.Enabled = false
		part.Transparency = 1
		task.delay(0.4, function()
			part:Destroy()
		end)
	end)
end

function AbilityController.GetActiveClassSkills(): (AbilitySpec, AbilitySpec, AbilitySpec?)
	local profile = ProfileClientState.GetProfile()
	local classId = if profile then profile.ActiveClassId else "Bladeweaver"
	local classSpec = ClassDefs.ById[classId] or ClassDefs.List[1]
	local primary = AbilityDefs[classSpec.PrimarySkillId]
	local secondary = AbilityDefs[classSpec.SecondarySkillId]
	local ult = if classSpec.UltimateSkillId then AbilityDefs[classSpec.UltimateSkillId] else nil
	return primary, secondary, ult
end

function AbilityController.TriggerSlot(slot: "Q" | "R" | "V"): boolean
	local qSkill, rSkill, vSkill = AbilityController.GetActiveClassSkills()
	local spec = if slot == "Q" then qSkill elseif slot == "R" then rSkill else vSkill
	if not spec then
		return false
	end

	local now = os.clock()
	if now < (cooldownEndsAt[spec.Id] or 0) then
		return false
	end

	local player = Players.LocalPlayer
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if
		not character
		or not humanoid
		or humanoid.Health <= 0
		or not root
		or not root:IsA("BasePart")
	then
		return false
	end

	local curMana = (character:GetAttribute("Mana") :: number?) or 100
	if curMana < spec.ManaCost then
		return false
	end

	local cdScale = (player:GetAttribute("CooldownScale") :: number?) or 1.0
	cooldownEndsAt[spec.Id] = now + (spec.CooldownSeconds * cdScale)

	local aimDir = CameraController.GetFlatAimDirection(root.Position)
	root.CFrame = CFrame.lookAt(root.Position, root.Position + aimDir)

	if spec.Kind == "DashSlash" or spec.Kind == "BlinkStrike" then
		CameraController.AddFovPulse(5)
		MovementController.ApplyPlaneImpulse(aimDir, 86, 0.22)
	end

	remotesRef.CastAbility:FireServer(spec.Id, aimDir)
	return true
end

function AbilityController.GetCooldownRemaining(abilityId: string): number
	return math.max(0, (cooldownEndsAt[abilityId] or 0) - os.clock())
end

function AbilityController.Init(remotes: RemotesTable)
	remotesRef = remotes

	remotes.AbilityEffect.OnClientEvent:Connect(
		function(caster: Player, abilityId: string, origin: Vector3, dir: Vector3)
			local spec = AbilityDefs[abilityId]
			if not spec then
				return
			end
			if caster.Character then
				ProceduralAnimController.PlayCast(caster.Character, spec.WindupSeconds)
				spawnWindupRing(caster.Character, spec)
			end
			task.delay(spec.WindupSeconds, function()
				spawnSkillVfx(spec, origin, dir)
			end)
		end
	)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonR1 then
			AbilityController.TriggerSlot("Q")
		elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonL1 then
			AbilityController.TriggerSlot("R")
		elseif input.KeyCode == Enum.KeyCode.V or input.KeyCode == Enum.KeyCode.ButtonY then
			AbilityController.TriggerSlot("V")
		elseif input.KeyCode == Enum.KeyCode.One then
			remotesRef.UseItem:FireServer("VitalityElixir")
		elseif input.KeyCode == Enum.KeyCode.Two then
			remotesRef.UseItem:FireServer("AetherDraught")
		elseif input.KeyCode == Enum.KeyCode.Three then
			remotesRef.UseItem:FireServer("FuryTonic")
		end
	end)
end

return AbilityController
