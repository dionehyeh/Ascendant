# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 0 — Project Foundation (**Complete & Verified**)  
**Build Status:** Phase 0 green (`rojo build`, `selene src`, `stylua --check src`, and Studio Playtest verified)  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- Git repository initialized with `.gitignore`, `.gitattributes`, and branch/PR workflow on GitHub (`origin`).
- Rojo 7 (`default.project.json`), Luau (`.luaurc`), StyLua (`stylua.toml`), Selene (`selene.toml`), Rokit (`rokit.toml`), and VS Code workspace configs configured and verified.
- Shared types, constants, utilities, and data-driven config shells implemented in `src/shared/`.
- Server (`ServerBootstrap`, `ServiceRegistry`, `NetworkRouter`, `SystemHealthService`) and Client (`ClientBootstrap`, `ControllerRegistry`, `NetworkClient`, `SystemReadyController`) architecture implemented and verified live in Roblox Studio (`SystemPing` handshake succeeded with zero errors).
- **Ready for Phase 1** once PR #2 is merged into `main`.

---

## 2. Implemented Systems (Phase 0 Only)
| System | Location | Status | Notes |
|---|---|---|---|
| Shared Types | `src/shared/Types/` | Complete | `CommonTypes`, `PlayerTypes`, `ConfigTypes`, `NetworkTypes` |
| Shared Constants | `src/shared/Constants/` | Complete | `GameConstants`, `NetworkConstants` |
| Shared Utilities | `src/shared/Utils/` | Complete | `LifecycleRegistry`, `Signal`, `RateLimiter`, `Validation` |
| Data Config Shells | `src/shared/Config/` | Complete | `ConfigRegistry`, `RacesConfig` (`human` stub), `RegionsConfig` (`aethelgard_outpost` stub) |
| Server Core | `src/server/Core/` & `ServerBootstrap.server.luau` | Complete | Topological `Init`/`Start` lifecycle & rate-limited `NetworkRouter` |
| Client Core | `src/client/Core/` & `ClientBootstrap.client.luau` | Complete | Topological `Init`/`Start` lifecycle & `NetworkClient` |
| Diagnostic Ping | `SystemHealthService` / `SystemReadyController` | Verified in Studio | Confirmed server-to-client `SystemPing` handshake in Output |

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
