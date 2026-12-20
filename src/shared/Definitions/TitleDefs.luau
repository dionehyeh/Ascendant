--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type TitleSpec = GameTypes.TitleSpec

local TITLES: { TitleSpec } = {
	{
		Id = "OutpostWanderer",
		Name = "Outpost Wanderer",
		RequirementText = "Starter Title",
		Color = Color3.fromRGB(205, 220, 236),
	},
	{
		Id = "ParryAdept",
		Name = "Blade Counter",
		RequirementText = "Land 3 Perfect Parries [Z]",
		Color = Color3.fromRGB(255, 224, 96),
	},
	{
		Id = "MasterArtisan",
		Name = "Grand Forge Artisan",
		RequirementText = "Reach Smithing Level 3",
		Color = Color3.fromRGB(110, 225, 255),
	},
	{
		Id = "SanctumConqueror",
		Name = "Sanctum Conqueror",
		RequirementText = "Defeat Archon of Ash or Clear Spire Floor 2",
		Color = Color3.fromRGB(220, 130, 255),
	},
	{
		Id = "SovereignAscendant",
		Name = "Sovereign of Eternity",
		RequirementText = "Unlock Astral Sovereign & Evolve your Race",
		Color = Color3.fromRGB(255, 165, 85),
	},
}

local BY_ID: { [string]: TitleSpec } = {}
for _, t in TITLES do
	BY_ID[t.Id] = t
end

return {
	List = TITLES,
	ById = BY_ID,
}
