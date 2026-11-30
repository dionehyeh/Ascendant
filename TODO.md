# TODO — ASCENDANT: REALMS OF ETERNITY

> **Rule:** Keep tasks small, concrete, and verifiable. Mark items `[x]` only after verifying on disk or via test output.

---

## Phase 0 — Project Foundation
- [x] Initialize Git repository with `.gitignore` and `.gitattributes`.
- [x] Create `default.project.json` for Rojo 7 mapping `src/shared`, `src/server`, `src/client`.
- [x] Configure Luau development (`.luaurc`, `stylua.toml`, `selene.toml`, `rokit.toml`, `.vscode/`).
- [x] Create shared type definitions (`CommonTypes`, `PlayerTypes`, `ConfigTypes`, `NetworkTypes`).
- [x] Create shared constants, utilities (`LifecycleRegistry`, `Signal`, `RateLimiter`, `Validation`), and config shells (`ConfigRegistry`, `RacesConfig`, `RegionsConfig`).
- [x] Create initial server/client core architecture (`ServerBootstrap`, `ServiceRegistry`, `NetworkRouter`, `SystemHealthService`, `ClientBootstrap`, `ControllerRegistry`, `NetworkClient`, `SystemReadyController`).
- [x] Create project documentation (`README.md`, `docs/CONVENTIONS.md`, `ARCHITECTURE.md`, `ROADMAP.md`, `PROJECT_STATUS.md`).
- [x] **User / Local Environment Gate:** Install Roblox Studio + Rokit (`rojo`, `stylua`, `selene`) + VS Code Luau extensions.
- [x] Run `rojo build -o Ascendant.rbxl`, `selene src`, `stylua --check src`, and Studio playtest verifying `[SystemHealthService]` and `[SystemReadyController]` output with zero errors.

---

## Phase 1 — Playable Foundation (Authored — Awaiting Studio Playtest)
- [x] Design & document Phase 1 vertical slice specs in `docs/systems/combat-and-movement.md` and `docs/regions/aethelgard-outpost.md`.
- [x] Implement `InputController` supporting Keyboard/Mouse, Gamepad, and Mobile touch controls (Sprint, Dodge, Block, Lock-On, LightAttack, CastPrimary).
- [x] Implement `HapticController` for Gamepad controller vibrations (`HapticService`).
- [x] Implement `CameraController` (sprint FOV response + `LockableTarget` lock-on).
- [x] Implement `ResourceService` + `HUDController` (server-authoritative HP/Stamina/Mana + regen + client HUD).
- [x] Implement movement abilities: `MovementService` + `MovementController` (Sprint, Dodge-roll with i-frames, Block/Parry state).
- [x] Implement `CombatService` + `CombatController` + `VFXController` + `TargetDummyService` (3-hit melee combo, Arcane Bolt, pooled VFX, 2 Training Dolls w/ health bars, Sparring Pulse Totem).
- [x] Greybox starting micro-region (`WorldBuilderService`: *Aethelgard Outpost* + *Whispering Glade*).
- [x] Add interactive NPCs (`NPCService`: Instructor Kaelen & Warden Veylan) and hostile telegraphed AI creatures (`AIService`: Ash-Horn Boars & Rift Wisp).
- [ ] Playtest full Phase 1 + Phase 2 vertical slice in Roblox Studio (`Ascendant.rbxl`).

---

## Phase 2 — RPG Foundations (Core Implemented — Expand & Polish)
- [x] Implement `DataService` with session-locked `DataStoreService` + safe local in-memory fallback.
- [x] Implement `ProgressionService` + `ProgressionConfig` (XP curve, Level-ups, attribute allocation scaling derived stats).
- [x] Implement `InventoryService` + `ItemsConfig` (item stacks, weapon/armor equipment swapping, healing consumables, creature drops).
- [x] Implement `QuestService` + `QuestsConfig` + `RPGUIController` (quest tracking, NPC dialogue, stats/bag/quest panels).
- [ ] Add pure Luau automated unit tests (`tests/`) for XP math, inventory stacking, and validation guards.
- [x] Enable Roblox Studio API Services on published place (or use local in-memory fallback cleanly).

---

## Phase 3 — Combat Depth, Magic, AI & Dungeons (In Progress — 3A)
- [x] Implement data-driven `SkillsConfig` and 4-slot Skill Bar (`Arcane Bolt`, `Ember Cleave` + Burn DoT, `Tempest Surge`, `Sanctuary Mend`).
- [x] Implement `combatMasteries` progression scaling for `Swordsmanship` and magic affinities (`Arcane`, `Fire`, `Lightning`, `Light`).
- [x] Add multi-phase Mini-Boss (*Aethel-Drakon, The Rift Sentinel*) with Phase 2 Enrage (`Rift Surge`).
- [x] Add `EnvironmentService` (anime lighting/atmosphere) + `AssetResolver` (`ReplicatedStorage.Assets` model swapper) + weapon `Trail` & camera micro-shake.
- [ ] Playtest Phase 3A skills, Burn DoT, weapon swap visuals, and Boss Phase 2 in Roblox Studio.
- [ ] **Phase 3B:** Implement Party system + instanced Dungeon prototype via `TeleportService:ReserveServer`.
