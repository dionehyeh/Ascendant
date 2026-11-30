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

## Phase 1 — Playable Foundation (In Progress — Increment 1B)
- [x] Design & document Phase 1 vertical slice specs in `docs/systems/combat-and-movement.md` and `docs/regions/aethelgard-outpost.md`.
- [x] Implement `InputController` supporting Keyboard/Mouse, Gamepad, and Mobile touch controls (Sprint, Dodge, Block, Lock-On, LightAttack, CastPrimary).
- [x] Implement `HapticController` for Gamepad controller vibrations (`HapticService`).
- [x] Implement `CameraController` (sprint FOV response + `LockableTarget` lock-on).
- [x] Implement `ResourceService` + `HUDController` (server-authoritative HP/Stamina/Mana + regen + client HUD).
- [x] Implement movement abilities: `MovementService` + `MovementController` (Sprint, Dodge-roll with i-frames, Block/Parry state).
- [x] **Increment 1B:** Implement `CombatService` + `CombatController` + `VFXController` + `TargetDummyService` (3-hit melee combo, Arcane Bolt, pooled VFX, 2 Training Dolls w/ health bars, Sparring Pulse Totem).
- [ ] Playtest Increment 1B in Roblox Studio (PC + controller if available).
- [ ] **Increment 1C:** Greybox starting micro-region (*Aethelgard Outpost* + *Whispering Glade*) with 1–2 telegraphed hostile creatures and 2 interactive NPCs.
