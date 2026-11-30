# PROJECT STATUS — ASCENDANT: REALMS OF ETERNITY

**Current Phase:** Phase 0 — Project Foundation  
**Build Status:** Phase 0 architecture & configs authored; **awaiting local Rojo/Roblox Studio runtime verification**  
**Target Platform:** Roblox (Luau `--!strict`, Rojo 7, Roblox Studio)

---

## 1. Current State Summary
- Git repository initialized with `.gitignore` and `.gitattributes`.
- Rojo 7 (`default.project.json`), Luau (`.luaurc`), StyLua (`stylua.toml`), Selene (`selene.toml`), Rokit (`rokit.toml`), and VS Code workspace configs created.
- Shared types, constants, utilities, and data-driven config shells implemented in `src/shared/`.
- Server (`ServerBootstrap`, `ServiceRegistry`, `NetworkRouter`, `SystemHealthService`) and Client (`ClientBootstrap`, `ControllerRegistry`, `NetworkClient`, `SystemReadyController`) architecture implemented with zero gameplay logic.
- **Not yet executed locally:** `rojo build` / `rojo serve`, `selene`, `stylua`, `luau-lsp` type-check, and Roblox Studio playtest (those tools are not yet installed on this machine).

---

## 2. Implemented Systems (Phase 0 Only)
| System | Location | Status | Notes |
|---|---|---|---|
| Shared Types | `src/shared/Types/` | Authored | `CommonTypes`, `PlayerTypes`, `ConfigTypes`, `NetworkTypes` |
| Shared Constants | `src/shared/Constants/` | Authored | `GameConstants`, `NetworkConstants` |
| Shared Utilities | `src/shared/Utils/` | Authored | `LifecycleRegistry`, `Signal`, `RateLimiter`, `Validation` |
| Data Config Shells | `src/shared/Config/` | Authored | `ConfigRegistry`, `RacesConfig` (`human` stub), `RegionsConfig` (`aethelgard_outpost` stub) |
| Server Core | `src/server/Core/` & `ServerBootstrap.server.luau` | Authored | Topological `Init`/`Start` lifecycle & rate-limited `NetworkRouter` |
| Diagnostic Ping | `SystemHealthService` / `SystemReadyController` | Authored | Phase 0 connectivity verification only; untested in Studio |

---

## 3. Active Milestones
| Milestone | Status | Notes |
|---|---|---|
| Master Spec Analysis & Planning Docs | Completed | `ARCHITECTURE.md`, `ROADMAP.md`, `PROJECT_STATUS.md`, `TODO.md` |
| Phase 0 Code & Repo Structure | Completed (Unverified in Studio) | Files written and JSON/Git validated |
| Phase 0 Tooling & Studio Playtest | Pending User Setup | Install Rokit/Rojo/Studio, run `rojo build` + playtest |
| Phase 1 Vertical Slice Prototype | Not Started | Blocked until Phase 0 Studio validation passes |

---

## 4. Known Bugs & Limitations
- **Unverified in Roblox runtime:** Because `rojo`, `luau-lsp`, `selene`, `stylua`, and Roblox Studio are not installed in this environment, Luau type-checking, linting, formatting, and live client-server ping have not been executed at runtime yet.
- **Config coverage:** `RacesConfig` and `RegionsConfig` contain only single placeholder starter records (`human`, `aethelgard_outpost`) to validate `ConfigRegistry`.

---

## 5. Technical Debt Register
| ID | Area | Description | Severity | Target Resolution |
|---|---|---|---|---|
| TD-001 | Tooling | Install Rokit (`rojo`, `stylua`, `selene`), `luau-lsp`, and Roblox Studio to enable automated CI/local checks | High | Phase 0 Exit |
| TD-002 | Testing | Add pure Luau unit test runner (e.g., Lune or TestEZ) for `RateLimiter`, `Validation`, `LifecycleRegistry` | Medium | Phase 1 / Phase 2 |
| TD-003 | Persistence | Choose & implement session-locked `DataStoreService` wrapper before any inventory or currency features | High | Phase 2 Prep |
| TD-004 | Multi-Place | Finalize Place ID registry mapping inside `RegionsConfig` once secondary Places are created | High | Phase 3 / 4 Prep |
