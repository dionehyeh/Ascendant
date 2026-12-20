# projectmem - ascendant

_Last updated: 2026-12-20_

## Project purpose
ASCENDANT: Realms of Eternity — multiplayer anime-inspired fantasy RPG built on a ₹0 initial budget with Linux-first engineering. Governed by `blueprint.md` (Constitution v3.0) and `starter.md` (Phase 0 gate).

## Recent issues
- No issues logged yet.

## Decisions
- Phase 0 restart on dionehyeh/Ascendant.git with zero gameplay code until engine approval (TECHNICAL_DECISIONS.md)
- Recommend Roblox (Luau + Rojo) as primary candidate for 0-budget multiplayer hosting, with Godot 4 as native-Linux alternative; awaiting developer approval (ENGINE_COMPARISON.md)
- Approved Roblox (Luau + Rojo + Git) as target engine; Linux dev (Zed + Rojo) and Windows Studio testing (TD-003)
- Linux-only dev and Studio testing via Flatpak Vinegar + Rojo; dropped Windows drive sync (TD-006)

## Notes
- Phase 5 First Complete Region Slice built: procedural sword swings + BladeTrail, 3 Races (Sylvan/Drakkin/Astralborn), 3 Classes (Bladeweaver/Pyromancer/rare AstralSovereign), 5 skills + Mana, Alchemy Cauldron + potions, Merchant Lyra Aurels shop, Mana Stream Bridge + Outpost Hall + Shattered...
- New feature: feat(phase5): add races, classes, alchemy, shop, sanctum boss, and blade animations [src/client/Controllers/AbilityController.luau]
- New feature: feat(phase5): add races, classes, alchemy, shop, sanctum boss, and blade animations [src/client/Controllers/AbilityController.luau]
- 10-Iteration Leap (Phases 5-8 Core) built: WorldArtHelper multi-region world (Outpost/Shrine/Frostfang/Emberpeak/Sanctum/DuelRing), Heavy Breaker [X], Guard & Perfect Parry [Z], Burn/Frostbite/Ward/Fury, 3 Races + Lv.4 Evolution, 5 Classes (9 skills), Armor + Runic Enchanting [N], Atomic...
- New feature: feat(phases5-8): 10-iteration RPG expansion with regions, parry, 5 classes, enchanting, guilds, and trade [src/client/Controllers/AbilityController.luau]
- New feature: feat(phases5-8): 10-iteration RPG expansion with regions, parry, 5 classes, enchanting, guilds, and trade [src/client/Controllers/AbilityController.luau]
- 30x Expansion built: NTE-style full-body Transform animator (360 spin Step 2, aerial slam Step 3, overhead Heavy [X], Guard [Z], Dash lean), translucent Afterimage ghosts, layered inner+outer anime slash ribbons & shockwave rings, Class Mantle, canyon cliffs + Mana Waterfall, Housing Plot [H]...
- New feature: feat(combat+world): NTE full-body animations, afterimages, cliffs, housing, spire, companion, and rift events [src/client/Bootstrap.client.luau]
- Polished Combat & World Iteration: articulated enemies w/ legs/arms/greatswords/Motor6D windup-slam poses & overhead HP plates, tapered BladeTip, battle-ready stance, combo chain HUD, screen-edge Parry/Counter/Hit vignette flash, per-biome AtmosphereController, Sky-Ruins Archipelago, Sanctuary...
- New feature: feat(polish): articulated enemies, biome atmosphere, combat stance, talents, sky-ruins, and wisp damage [src/client/Bootstrap.client.luau]

## Key files
- `PROJECT_STATUS.md`
- `src/client/Controllers/AbilityController.luau`
- `src/client/UI/PrototypeHUD.luau`
- `src/client/Controllers/CombatController.luau`
- `src/client/UI/PanelsUI.luau`
- `src/client/Controllers/ProceduralAnimController.luau`
- `src/client/Controllers/CameraController.luau`
- `src/client/Bootstrap.client.luau`
- `ENGINE_COMPARISON.md`
- `src/server/Services/CombatService.luau`
- `src/server/Bootstrap.server.luau`
- `src/client/Controllers/ProfileClientState.luau`
- `src/server/Persistence/ProfileStoreService.luau`
- `TECHNICAL_DECISIONS.md`
- `src/client/Controllers/MovementController.luau`
- `src/client/Controllers/GraphicsController.luau`
- `src/client/UI/UIStyle.luau`
- `src/client/UI/SocialPanelsUI.luau`
- `dionehyeh/Ascendant.git`
- `starter.md`

## Open questions
- None logged yet.
