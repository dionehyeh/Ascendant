# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 1 & Phase 2 Core — Complete Playable Vertical Slice  
**Build Status:** Full Phase 1 + Phase 2 RPG Core authored and built into `Ascendant.rbxl`; awaiting Studio playtest  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- **Phase 0** complete and verified in Studio.
- **Phase 1 (Complete Vertical Slice)** implemented:
  - Cross-platform `InputController` (Keyboard/Mouse, Gamepad, Mobile Touch), `CameraController` (sprint FOV + Lock-On), and `HapticController` (`HapticService` vibrations).
  - Server-authoritative `MovementService` (Sprint, Dodge i-frames, Block/Parry) and `CombatService` (3-hit melee combo, Arcane Bolt, area-attack mitigation).
  - Pooled `VFXController` (slash arcs, Arcane Bolt orbs, hit bursts, floating damage/status popups, warning rings).
  - `WorldBuilderService` (*Aethelgard Outpost* safe plaza, watchtower, lanterns, rune gate, and *Whispering Glade*).
  - `TargetDummyService` (2 Training Dolls w/ overhead health bars + Sparring Pulse Totem).
  - `NPCService` (Instructor Kaelen & Warden Veylan with `ProximityPrompt` + quest-aware dialogue) and `AIService` (2× Ash-Horn Boar + 1× Rift Wisp with telegraphed attacks and respawns).
- **Phase 2 (RPG Foundations)** implemented:
  - `DataService` (session-locked `DataStoreService` with safe in-memory fallback for local unpublished Studio tests).
  - `ProgressionService` + `ProgressionConfig` (XP curve, Level-Ups, attribute allocation scaling HP/Stamina/Mana/Melee/Magic, Crowns).
  - `InventoryService` + `ItemsConfig` (item stacks, weapon/armor equip swapping, consumable healing draughts, creature loot drops).
  - `QuestService` + `QuestsConfig` (quest tracking, hit/kill progression, XP/Crowns/item rewards).
  - `RPGUIController` (Level/XP bar, top-right quest tracker, toast notifications, `[C]` Stats, `[I]` Bag, `[J]` Quests, `[1]` Potion quick-slot, and NPC Dialogue UI).

---

## 2. Implemented Systems
| System | Location | Status | Notes |
|---|---|---|---|
| Phase 0 Core & Diagnostics | `src/shared/`, `src/server/Core/`, `src/client/Core/` | Verified in Studio | Lifecycle, `NetworkRouter`, `ConfigRegistry`, `SystemPing` |
| Input, Camera & Haptics | `InputController`, `CameraController`, `HapticController` | Authored | Keyboard/Mouse/Gamepad/Touch + `HapticService` vibrations |
| Movement & Resources | `ResourceService`, `MovementService`, `MovementController`, `HUDController` | Authored | Dynamic MaxHP/Stamina/Mana, Sprint, Dodge i-frames, Block/Parry |
| Combat, Dummies & VFX | `CombatService`, `TargetDummyService`, `CombatController`, `VFXController` | Authored | 3-hit combo, Arcane Bolt, Training Dolls, Sparring Totem, pooled VFX |
| World, NPCs & Hostile AI | `WorldBuilderService`, `NPCService`, `AIService` | Authored | Aethelgard Outpost, Whispering Glade, 2 NPCs, Boars & Rift Wisp |
| RPG Core & UI | `DataService`, `ProgressionService`, `InventoryService`, `QuestService`, `RPGUIController` | Authored | Persistence/fallback, XP/Attributes, Bag/Equip, Quests, Dialogue UI |

---

## 3. Active Milestones
| Milestone | Status | Notes |
|---|---|---|
| Phase 0 — Foundation | Completed & Verified | Merged to `main` |
| Phase 1 — Playable Vertical Slice | Authored (Ready for Playtest) | World, NPCs, AI, Combat, Haptics, VFX |
| Phase 2 — RPG Foundations | Authored (Ready for Playtest) | Profiles, Levels, Attributes, Bag/Equip, Quests |
| Phase 3 — Combat Depth, Magic & Dungeons | Next Major Phase | Multi-discipline skills, boss phases, reserved dungeon instances |

---

## 4. Known Bugs & Limitations
- **Unpublished Studio Persistence:** `DataStoreService` requires a published Roblox experience with Studio API access enabled; when running locally in an unpublished `.rbxl`, `DataService` cleanly falls back to in-memory session profiles (resetting on Studio restart).
- **World Streaming:** `StreamingEnabled` is temporarily `false` in `default.project.json` for Phase 1's small single-region map to avoid local streaming delays; re-enable in Phase 4+ for large multi-zone maps.

---

## 5. Technical Debt Register
| ID | Area | Description | Severity | Target Resolution |
|---|---|---|---|---|
| TD-001 | Tooling | Add `rojo sourcemap` + `luau-lsp` CI workflow on GitHub Actions | Low | Phase 2 Polish |
| TD-002 | Testing | Add Lune / TestEZ unit tests for `ProgressionConfig`, `InventoryService`, `RateLimiter`, `Validation` | Medium | Phase 2 / 3 |
| TD-003 | World Scale | Re-enable `Workspace.StreamingEnabled = true` with `ModelStreamingMode` rules when expanding world size | Medium | Phase 4 |
| TD-004 | Multi-Place | Finalize Place ID registry mapping inside `RegionsConfig` once secondary Places are created | High | Phase 3 / 4 Prep |
