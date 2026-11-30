--!strict
--[[
	NPCService
	Spawns interactive Outpost NPCs (Instructor Kaelen & Warden Veylan) with
	ProximityPrompts (R / Gamepad R2 / Mobile tap) and quest-aware dialogue payloads.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local RPGTypes = require(Shared.Types.RPGTypes)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local GroundFinder = require(script.Parent.Parent.Core.GroundFinder)
local QuestService = require(script.Parent.QuestService)

type DialoguePayload = RPGTypes.DialoguePayload
type DialogueLine = RPGTypes.DialogueLine

type NPCSpec = {
	id: string,
	name: string,
	role: string,
	forwardOffset: number,
	rightOffset: number,
	cloakColor: Color3,
	questId: string,
	buildLines: (status: "Available" | "InProgress" | "ReadyToTurnIn" | "Completed") -> { DialogueLine },
}

local DIALOGUE_CHANNEL = NetworkConstants.CHANNELS.NPC_DIALOGUE.name

local NPCService = {
	Name = "NPCService",
	Dependencies = { "NetworkRouter", "QuestService", "WorldBuilderService" },
}

local NPC_SPECS: { NPCSpec } = {
	{
		id = "instructor_kaelen",
		name = "Instructor Kaelen",
		role = "Combat Trainer",
		forwardOffset = 10,
		rightOffset = -8,
		cloakColor = Color3.fromRGB(66, 128, 198),
		questId = "prove_your_mettle",
		buildLines = function(status)
			if status == "Available" then
				return {
					{
						speaker = "Instructor Kaelen",
						text = "Welcome to Aethelgard Outpost, initiate. Here, no class locks you in—only mastery.",
					},
					{
						speaker = "Instructor Kaelen",
						text = "Strike with Left Click (or X), loose an Arcane Bolt with E (or Y), Dodge with Q (B), and Block with F (LB).",
					},
					{
						speaker = "Instructor Kaelen",
						text = "Prove your form on the Training Dolls ahead, and I'll issue you a Glade Runestaff and Healing Draughts.",
					},
				}
			elseif status == "InProgress" then
				return {
					{
						speaker = "Instructor Kaelen",
						text = "Land 5 hits on the Ashwood or Ironbark Training Dolls right ahead. Time your Block or Dodge against the Totem too!",
					},
				}
			elseif status == "ReadyToTurnIn" then
				return {
					{
						speaker = "Instructor Kaelen",
						text = "Clean footwork! Take this Runestaff and Draughts—speak with Warden Veylan near the North Gate next.",
					},
				}
			end
			return {
				{
					speaker = "Instructor Kaelen",
					text = "Keep sharpening your combos. Even an F-rank initiate can surpass legends with discipline.",
				},
			}
		end,
	},
	{
		id = "warden_veylan",
		name = "Warden Veylan",
		role = "Outpost Guide",
		forwardOffset = 14,
		rightOffset = 8,
		cloakColor = Color3.fromRGB(68, 148, 96),
		questId = "glade_culling",
		buildLines = function(status)
			if status == "Available" then
				return {
					{
						speaker = "Warden Veylan",
						text = "Beyond the North Gate lies the Whispering Glade—quiet once, now stirred by Ash-Horn Boars and Rift Wisps.",
					},
					{
						speaker = "Warden Veylan",
						text = "Watch for their crimson ground telegraphs before they strike. Clear 3 creatures and report back.",
					},
				}
			elseif status == "InProgress" then
				return {
					{
						speaker = "Warden Veylan",
						text = "Head North through the rune gate and defeat 3 creatures in Whispering Glade. Press H anytime to drink a Healing Draught, or 1–4 for skills.",
					},
				}
			elseif status == "ReadyToTurnIn" then
				return {
					{
						speaker = "Warden Veylan",
						text = "Well fought! Wear this Outpost Brigandine with pride—the frontier needs warriors like you.",
					},
				}
			end
			return {
				{
					speaker = "Warden Veylan",
					text = "The Glade remains restless. Hunt whenever you wish to temper your attributes and gather materials.",
				},
			}
		end,
	},
}

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function spawnNPC(parent: Folder, spec: NPCSpec)
	local model = Instance.new("Model")
	model.Name = spec.name

	local spawnOrigin = GroundFinder.GetSpawnOrigin()
	local npcPos = GroundFinder.SnapToGround(GroundFinder.BuildRelativeOffset(spec.forwardOffset, spec.rightOffset))
	local lookTarget = Vector3.new(spawnOrigin.X, npcPos.Y, spawnOrigin.Z)
	local facing = CFrame.lookAt(npcPos + Vector3.new(0, 3, 0), lookTarget + Vector3.new(0, 3, 0))
	local torso = makePart(model, "Torso", Vector3.new(2, 2.2, 1), facing, spec.cloakColor, Enum.Material.SmoothPlastic)
	makePart(
		model,
		"Head",
		Vector3.new(1.3, 1.3, 1.3),
		facing * CFrame.new(0, 1.85, 0),
		Color3.fromRGB(232, 198, 168),
		Enum.Material.SmoothPlastic
	)
	makePart(
		model,
		"LeftLeg",
		Vector3.new(0.9, 2, 0.9),
		facing * CFrame.new(-0.5, -2.0, 0),
		Color3.fromRGB(48, 52, 64),
		Enum.Material.SmoothPlastic
	)
	makePart(
		model,
		"RightLeg",
		Vector3.new(0.9, 2, 0.9),
		facing * CFrame.new(0.5, -2.0, 0),
		Color3.fromRGB(48, 52, 64),
		Enum.Material.SmoothPlastic
	)
	makePart(
		model,
		"LeftArm",
		Vector3.new(0.8, 2, 0.8),
		facing * CFrame.new(-1.5, 0, 0),
		spec.cloakColor,
		Enum.Material.SmoothPlastic
	)
	makePart(
		model,
		"RightArm",
		Vector3.new(0.8, 2, 0.8),
		facing * CFrame.new(1.5, 0, 0),
		spec.cloakColor,
		Enum.Material.SmoothPlastic
	)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(170, 40)
	billboard.StudsOffset = Vector3.new(0, 3.6, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 65
	billboard.Adornee = torso
	billboard.Parent = model

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(1, 1)
	nameLabel.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
	nameLabel.BackgroundTransparency = 0.25
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = `{spec.name}\n[{spec.role}]`
	nameLabel.TextColor3 = Color3.fromRGB(148, 224, 255)
	nameLabel.TextSize = 11
	nameLabel.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = nameLabel

	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = spec.name
	prompt.ActionText = "Talk (R)"
	prompt.KeyboardKeyCode = Enum.KeyCode.R
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonR2
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = torso

	prompt.Triggered:Connect(function(player: Player)
		local status = QuestService.GetQuestStatus(player, spec.questId)
		local payload: DialoguePayload = {
			npcId = spec.id,
			npcName = spec.name,
			npcRole = spec.role,
			lines = spec.buildLines(status),
			questId = spec.questId,
			questStatus = status,
		}
		NetworkRouter.FireClient(DIALOGUE_CHANNEL, player, payload)
	end)

	model.PrimaryPart = torso
	model.Parent = parent
end

function NPCService:Init()
	local folder = Workspace:FindFirstChild("OutpostNPCs")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "OutpostNPCs"
		created.Parent = Workspace
		folder = created
	end

	for _, spec in ipairs(NPC_SPECS) do
		spawnNPC(folder :: Folder, spec)
	end
end

return NPCService
