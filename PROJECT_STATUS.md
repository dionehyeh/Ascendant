# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 1 — Playable Foundation (Increment 1A: Input, Camera, Movement & Resources)  
**Build Status:** Increment 1A authored on `feat/phase1-input-camera-movement`; awaiting Studio playtest verification  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- Phase 0 foundation verified and merged to `main`.
- Phase 1 design specs written (`docs/systems/combat-and-movement.md`, `docs/regions/aethelgard-outpost.md`).
- Increment 1A implemented: cross-platform `InputController`, `CameraController` (sprint FOV + lock-on), server-authoritative `ResourceService` (HP/Stamina/Mana + regen) and `MovementService` (Sprint/Dodge/Block), client `MovementController` (dash impulse + state highlights), and `HUDController`.
- **Next:** Run Studio playtest for Increment 1A, then proceed to Increment 1B (melee combo, arcane projectile, `CombatService`, `VFXController`).

---

## 2. Implemented Systems
| System | Location | Status | Notes |
|---|---|---|---|
| Phase 0 Core & Diagnostics | `src/shared/`, `src/server/Core/`, `src/client/Core/` | Verified in Studio | Lifecycle, `NetworkRouter`, `ConfigRegistry`, `SystemPing` |
| Cross-Platform Input & Camera | `InputController`, `CameraController` | Authored (1A) | Keyboard/Gamepad/Touch bindings; sprint FOV & `LockableTarget` camera |
| Server Resources & Movement | `ResourceService`, `MovementService` | Authored (1A) | Server-authoritative HP/Stamina/Mana, sprint drain, dodge i-frames, block/parry window |
| Client Movement & Resource HUD | `MovementController`, `HUDController` | Authored (1A) | Dash impulse, dodge/block highlights, HP/Stamina/Mana bars |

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
