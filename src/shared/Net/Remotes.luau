--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "AscendantRemotes"

export type RemotesTable = {
	CastAbility: RemoteEvent,
	LightAttack: RemoteEvent,
	HeavyAttack: RemoteEvent,
	GuardState: RemoteEvent,
	DodgeIntent: RemoteEvent,
	AbilityEffect: RemoteEvent,
	AttackEffect: RemoteEvent,
	HitFeedback: RemoteEvent,
	EnemyTelegraph: RemoteEvent,
	ProfileSync: RemoteEvent,
	SelectRace: RemoteEvent,
	EvolveRace: RemoteEvent,
	SwitchClass: RemoteEvent,
	CraftRecipe: RemoteEvent,
	EnchantWeapon: RemoteEvent,
	EquipItem: RemoteEvent,
	UseItem: RemoteEvent,
	TradeShop: RemoteEvent,
	PlayerTrade: RemoteEvent,
	PartyAction: RemoteEvent,
	GuildAction: RemoteEvent,
	FastTravel: RemoteEvent,
	PvpToggle: RemoteEvent,
	EquipTitle: RemoteEvent,
	UpgradeTalent: RemoteEvent,
	HousingAction: RemoteEvent,
	SpireAction: RemoteEvent,
	ToggleCompanion: RemoteEvent,
	WorldEventSync: RemoteEvent,
	NotifyToast: RemoteEvent,
}

local REMOTE_NAMES = {
	"CastAbility",
	"LightAttack",
	"HeavyAttack",
	"GuardState",
	"DodgeIntent",
	"AbilityEffect",
	"AttackEffect",
	"HitFeedback",
	"EnemyTelegraph",
	"ProfileSync",
	"SelectRace",
	"EvolveRace",
	"SwitchClass",
	"CraftRecipe",
	"EnchantWeapon",
	"EquipItem",
	"UseItem",
	"TradeShop",
	"PlayerTrade",
	"PartyAction",
	"GuildAction",
	"FastTravel",
	"PvpToggle",
	"EquipTitle",
	"UpgradeTalent",
	"HousingAction",
	"SpireAction",
	"ToggleCompanion",
	"WorldEventSync",
	"NotifyToast",
}

local function ensureFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = ReplicatedStorage
	return folder
end

local function getOrCreateRemoteEvent(folder: Folder, name: string): RemoteEvent
	local existing = folder:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	return remote
end

local Remotes = {}

function Remotes.InitServer(): RemotesTable
	local folder = ensureFolder()
	local map: { [string]: RemoteEvent } = {}
	for _, name in REMOTE_NAMES do
		map[name] = getOrCreateRemoteEvent(folder, name)
	end
	return map :: any
end

function Remotes.WaitForClient(): RemotesTable
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
	local map: { [string]: RemoteEvent } = {}
	for _, name in REMOTE_NAMES do
		map[name] = folder:WaitForChild(name) :: RemoteEvent
	end
	return map :: any
end

return Remotes
