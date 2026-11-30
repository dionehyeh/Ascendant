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
- [ ] **User / Local Environment Gate:** Install Roblox Studio + Rokit (`rojo`, `stylua`, `selene`) + VS Code Luau extensions.
- [ ] Run `rojo build -o Ascendant.rbxl`, `selene src`, `stylua --check src`, and Studio playtest verifying `[SystemHealthService]` and `[SystemReadyController]` output with zero errors.

---

## Phase 1 — Playable Foundation (Do Not Start Until Phase 0 Gate Passes)
- [ ] Design & document Phase 1 vertical slice specs in `docs/systems/combat-prototype.md` and `docs/regions/aethelgard-outpost.md`.
- [ ] Implement `InputController` supporting Keyboard/Mouse, Gamepad, and Mobile touch controls.
- [ ] Implement `CameraController` (third-person action camera + optional target lock-on).
- [ ] Implement movement abilities: Sprint, Dodge-roll (i-frames + stamina cost), Block/Parry state.
- [ ] Implement `CombatService` server state machine & stamina/mana regeneration loop.
- [ ] Implement 3-hit light melee combo + 1 starter arcane projectile with server hit validation.
- [ ] Implement `VFXController` with object pooling for slash trails, impacts, and enemy telegraphs.
- [ ] Greybox starting micro-region (*Aethelgard Outpost* + *Whispering Glade*).
- [ ] Add 1–2 hostile training creatures with telegraphed attacks and 2 interactive NPCs.
- [ ] Playtest full Phase 1 vertical slice on PC and Roblox Studio mobile emulator.
