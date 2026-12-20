--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "AscendantRemotes"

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

function Remotes.InitServer(): {
	CastAbility: RemoteEvent,
	AbilityEffect: RemoteEvent,
	HitFeedback: RemoteEvent,
}
	local folder = ensureFolder()
	return {
		CastAbility = getOrCreateRemoteEvent(folder, "CastAbility"),
		AbilityEffect = getOrCreateRemoteEvent(folder, "AbilityEffect"),
		HitFeedback = getOrCreateRemoteEvent(folder, "HitFeedback"),
	}
end

function Remotes.WaitForClient(): {
	CastAbility: RemoteEvent,
	AbilityEffect: RemoteEvent,
	HitFeedback: RemoteEvent,
}
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
	return {
		CastAbility = folder:WaitForChild("CastAbility") :: RemoteEvent,
		AbilityEffect = folder:WaitForChild("AbilityEffect") :: RemoteEvent,
		HitFeedback = folder:WaitForChild("HitFeedback") :: RemoteEvent,
	}
end

return Remotes
