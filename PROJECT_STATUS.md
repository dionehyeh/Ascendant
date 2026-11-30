# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 3A — Combat Depth, Magic Skills, Mini-Boss & Asset/Lighting Polish  
**Build Status:** Phase 3A authored on `feat/phase3-skills-boss-polish`; lint & Rojo build pending verification  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- **Phase 0, Phase 1, and Phase 2 Core** merged to `main`.
- **Phase 3A + Visual/Feel Polish** implemented:
  - Data-driven `SkillsConfig` with 4 active abilities across slots `1–4` (`Arcane Bolt`, `Ember Cleave` + Burn DoT, `Tempest Surge`, `Sanctuary Mend`) + affinity mastery scaling (`combatMasteries`).
  - **Mini-Boss Encounter (`AIService`):** *Aethel-Drakon, The Rift Sentinel* (`Lv. 6`, `450 HP`) with **Phase 2 Enrage (`Rift Surge` at ≤ 50% HP)**.
  - **Visual & Feel Upgrades:** `EnvironmentService` (anime golden-hour lighting/atmosphere + `ReplicatedStorage.Assets` folders), `AssetResolver` model-swapping for `Weapons` & `Enemies`, live weapon-swap visuals (Iron Blade ↔ Glade Runestaff) with `Trail` ribbons, and `CameraController.Shake` on heavy hits/parries.
  - **FPS / TPS View (`V`):** Smooth toggling with first-person blade visibility and center crosshair.

---

## 2. Implemented Systems
| System | Location | Status | Notes |
|---|---|---|---|
| Phase 0 Core & Grounding | `src/shared/`, `src/server/Core/` | Verified in Studio | Lifecycle, `NetworkRouter`, `GroundFinder`, `AssetResolver` |
| Input, Camera (FPS/TPS) & Haptics | `InputController`, `CameraController`, `HapticController` | Verified / Extended | `V` FPS/TPS toggle, camera micro-shake, `HapticService` vibrations |
| Movement & Resources | `ResourceService`, `MovementService`, `MovementController`, `HUDController` | Verified in Studio | Dynamic pools, Sprint, Dodge i-frames, Block/Parry, FPS crosshair |
| Skills, Combat & VFX | `SkillsConfig`, `CombatService`, `CombatController`, `VFXController` | Authored (3A) | 3-hit combo, 4 skills (`1–4`), Burn DoT, weapon swap + `Trail`, pooled VFX |
| World, NPCs, AI & Boss | `EnvironmentService`, `WorldBuilderService`, `TargetDummyService`, `NPCService`, `AIService` | Authored (3A) | Custom-map safe, Training Dolls, 2 NPCs, Boars, Wisp, 2-phase Mini-Boss |
| RPG Core & UI | `DataService`, `ProgressionService`, `InventoryService`, `QuestService`, `RPGUIController` | Authored | Profiles, XP/Attributes/Masteries, Bag/Equip, Quests, 4-slot Skill Bar |

---

## 3. Active Milestones
| Milestone | Status | Notes |
|---|---|---|
| Phase 0 — Foundation | Completed & Verified | Merged to `main` |
| Phase 1 & 2 Core — Vertical Slice | Completed & Verified | Merged to `main` |
| Phase 3A — Skills, Mini-Boss & Polish | Authored (PR #5) | 4-slot skill bar, Burn DoT, Boss Phase 2, weapon trails, lighting |
| Phase 3B — Party & Instanced Dungeons | Next | Party system + `TeleportService:ReserveServer` dungeon instance |

---

## 4. Known Bugs & Limitations
- **Unpublished Studio Persistence:** `DataStoreService` falls back cleanly to in-memory session profiles in local unpublished places.
- **Asset-Swap Folders:** `ReplicatedStorage.Assets/{Weapons,Enemies,NPCs,Dummies}` start empty; procedural placeholders render until custom Studio/Blender models are added.

---

## 5. Technical Debt Register
| ID | Area | Description | Severity | Target Resolution |
|---|---|---|---|---|
| TD-001 | Tooling | Add `rojo sourcemap` + `luau-lsp` CI workflow on GitHub Actions | Low | Phase 3B |
| TD-002 | Testing | Add Lune / TestEZ unit tests for `ProgressionConfig`, `InventoryService`, `RateLimiter`, `Validation` | Medium | Phase 3B |
| TD-003 | World Scale | Re-enable `Workspace.StreamingEnabled = true` with `ModelStreamingMode` rules when expanding world size | Medium | Phase 4 |
| TD-004 | Multi-Place | Finalize Place ID registry mapping inside `RegionsConfig` once secondary Places are created | High | Phase 3B / 4 |
