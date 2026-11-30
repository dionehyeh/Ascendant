# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 1 — Playable Foundation (Increment 1B: Combat, Training Dolls, Haptics & Pooled VFX)  
**Build Status:** Increment 1B authored on `feat/phase1-combat-haptics-dummies`; awaiting Studio playtest verification  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- Phase 0 and Phase 1A merged to `main`.
- Increment 1B implemented:
  - Server-authoritative `CombatService` (3-hit melee combo, starter Arcane Bolt, dodge/parry/block defense mitigation).
  - `TargetDummyService` spawning two Training Dolls with overhead health bars/auto-regen and a Sparring Pulse Totem for testing Dodge i-frames and Block/Parry.
  - Gamepad `HapticController` (`HapticService` vibrations on swings, hits, casts, dodges, blocks, parries, and damage).
  - Object-pooled `VFXController` (slash arcs, Arcane Bolt orbs, hit bursts, floating combat text, and telegraph rings) + `CombatController`.
- **Next:** Playtest Increment 1B in Roblox Studio, then proceed to Increment 1C (greybox *Aethelgard Outpost* + *Whispering Glade*, interactive NPCs, and telegraphed AI creatures).

---

## 2. Implemented Systems
| System | Location | Status | Notes |
|---|---|---|---|
| Phase 0 Core & Diagnostics | `src/shared/`, `src/server/Core/`, `src/client/Core/` | Verified in Studio | Lifecycle, `NetworkRouter`, `ConfigRegistry`, `SystemPing` |
| Cross-Platform Input & Camera | `InputController`, `CameraController`, `HapticController` | Verified (1A) / Authored (1B) | Keyboard/Gamepad/Touch bindings, sprint FOV, lock-on, controller haptics |
| Server Resources & Movement | `ResourceService`, `MovementService` | Verified in Studio (1A) | Server-authoritative HP/Stamina/Mana, sprint drain, dodge i-frames, block/parry window |
| Combat & Training Ground | `CombatService`, `TargetDummyService`, `CombatController`, `VFXController` | Authored (1B) | 3-hit melee combo, Arcane Bolt, 2 Training Dolls w/ HP bars, Sparring Pulse Totem, pooled VFX |

---

## 3. Active Milestones
| Milestone | Status | Notes |
|---|---|---|
| Master Spec Analysis & Planning Docs | Completed | `ARCHITECTURE.md`, `ROADMAP.md`, `PROJECT_STATUS.md`, `TODO.md` |
| Phase 0 Code & Repo Structure | Completed | Verified via `selene`, `stylua`, and `rojo build` |
| Phase 0 Tooling & Studio Playtest | Completed | Rokit, Rojo, Selene, StyLua, and Roblox Studio Playtest verified |
| Phase 1 Vertical Slice Prototype | Ready to Start | Awaiting user green light to begin Phase 1 |

---

## 4. Known Bugs & Limitations
- **Config coverage:** `RacesConfig` and `RegionsConfig` contain only single placeholder starter records (`human`, `aethelgard_outpost`) to validate `ConfigRegistry`.
- **Unit test runner:** Pure Luau automated test execution (e.g., Lune or TestEZ) is not set up yet (`TD-002`).

---

## 5. Technical Debt Register
| ID | Area | Description | Severity | Target Resolution |
|---|---|---|---|---|
| TD-001 | Tooling | Optional: configure `luau-lsp` sourcemap generation (`rojo sourcemap`) in CI/local workflow | Low | Phase 1 |
| TD-002 | Testing | Add pure Luau unit test runner (e.g., Lune or TestEZ) for `RateLimiter`, `Validation`, `LifecycleRegistry` | Medium | Phase 1 / Phase 2 |
| TD-003 | Persistence | Choose & implement session-locked `DataStoreService` wrapper before any inventory or currency features | High | Phase 2 Prep |
| TD-004 | Multi-Place | Finalize Place ID registry mapping inside `RegionsConfig` once secondary Places are created | High | Phase 3 / 4 Prep |
