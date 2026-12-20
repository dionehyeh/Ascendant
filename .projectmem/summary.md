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
- gotcha: Host RAM is 7.1 GiB (with 15 GiB swap); keep textures downscaled (256-512px) and close heavy apps during Studio/Godot runs (PROJECT_STATUS.md)
- Key files: blueprint.md (constitution v3.0), starter.md (Phase 0 gate), ENGINE_COMPARISON.md, ASSET_REGISTER.md, ARCHITECTURE.md
- Phase 1 Visual Prototype built (VerdantOutpost greybox, CameraController, MovementController, AbilityController, CombatService, GraphicsController, PrototypeHUD); selene 0 errors/warnings, stylua clean, rojo build ok; pending live Roblox Studio playtest on Windows
- New feature: feat(phase1): scaffold Rojo project and Phase 1 Verdant Outpost slice [default.project.json]
- Installed Flatpak Vinegar (org.vinegarhq.Vinegar 1.9.4) on Linux; added user desktop entry for Rofi drun
- Phase 2 Combat Prototype built: 3-hit light combo, server i-frames dodge with recovery cancel, soft target lock, WardenConstruct telegraphed slam + 1.4s Exposed counter window, HUD bars; selene 0 errors/warnings, rojo build ok (25.6K)
- New feature: feat(phase2): add 3-hit combo, dodge i-frames, and telegraphed Warden counter loop [src/client/Bootstrap.client.luau]
- Built Phase 3-4 Vertical Slice: versioned ProfileStoreService (schemaVersion=1), ProgressionService (Level/XP, Astral Mastery, Ore/Shard gather, Aetherforge Smithing, visible welded blades, Obelisk discovery, NPC Kaelen, Quests), PartyService shared credit, unified EnemyService (Warden Slam +...
- New feature: feat(phase3-4): add progression, smithing, party credit, Stalker AI, and 3D lock reticle [src/client/Bootstrap.client.luau]
- Phase 5 First Complete Region Slice built: procedural sword swings + BladeTrail, 3 Races (Sylvan/Drakkin/Astralborn), 3 Classes (Bladeweaver/Pyromancer/rare AstralSovereign), 5 skills + Mana, Alchemy Cauldron + potions, Merchant Lyra Aurels shop, Mana Stream Bridge + Outpost Hall + Shattered...

## Key files
- `ENGINE_COMPARISON.md`
- `PROJECT_STATUS.md`
- `TECHNICAL_DECISIONS.md`
- `src/client/Controllers/CameraController.luau`
- `src/client/Bootstrap.client.luau`
- `src/client/Controllers/AbilityController.luau`
- `src/server/Bootstrap.server.luau`
- `src/server/Services/CombatService.luau`
- `src/client/UI/PrototypeHUD.luau`
- `dionehyeh/Ascendant.git`
- `starter.md`
- `ASSET_REGISTER.md`
- `blueprint.md`
- `ARCHITECTURE.md`
- `rokit.toml`
- `default.project.json`
- `selene.toml`
- `src/client/Controllers/MovementController.luau`
- `src/client/Controllers/CombatController.luau`
- `src/client/Controllers/ProfileClientState.luau`

## Open questions
- None logged yet.
