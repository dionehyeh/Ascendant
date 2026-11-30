--!strict
--[[
	AssetResolver
	Optional Studio/Blender asset lookup inside ReplicatedStorage.Assets.
	If a custom Model exists under Assets/<Category>/<AssetName>, clones it cleanly;
	otherwise callers fall back to procedural greybox placeholders.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetResolver = {}

function AssetResolver.TryCloneModel(category: string, assetName: string): Model?
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if not assetsFolder then
		return nil
	end

	local categoryFolder = assetsFolder:FindFirstChild(category)
	if not categoryFolder then
		return nil
	end

	local template = categoryFolder:FindFirstChild(assetName)
	if template and template:IsA("Model") then
		return template:Clone()
	end

	return nil
end

return AssetResolver
