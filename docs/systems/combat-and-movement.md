# Phase 1 System Spec: Action Combat & Movement Foundation

## 1. Design Goals
- Real-time, skill-based, player-controlled action combat (no auto-fight).
- Responsive client feel with **strict server authority** over stamina, mana, cooldowns, i-frames, block states, and damage resolution.
- Equal support for **Keyboard/Mouse**, **Gamepad**, and **Mobile Touch** via an abstract `InputAction` intent layer.

---

## 2. Increment Breakdown
### Increment 1A (Current Branch: `feat/phase1-input-camera-movement`)
- `InputController`: Maps Keyboard/Mouse, Gamepad, and Mobile Touch buttons (`ContextActionService`) into normalized intents (`Sprint`, `Dodge`, `Block`, `LightAttack`, `CastPrimary`, `LockOn`, `Interact`).
- `CameraController`: Smooth third-person offset camera with optional lock-on targeting against `CollectionService`-tagged `LockableTarget` models.
- `ResourceService` (Server): Owns Health, Stamina, and Mana pools + regeneration loop + rate-limited client sync (`ResourceSync`).
- `MovementService` (Server) & `MovementController` (Client):
  - **Sprint:** Drains stamina per second while moving; stops automatically when stamina hits 0 or while blocking.
  - **Dodge:** Instant directional dash with stamina cost, cooldown, and server-tracked invulnerability window (`DodgeIFrameUntil`).
  - **Block / Parry:** Held guard state reducing movement speed; records `BlockStartedAt` for timed parry validation in Increment 1B.
- `ResourceHUD`: Minimal bottom-left status bars (HP / Stamina / Mana) + platform control hints.

### Increment 1B (Next Branch)
- `CombatService` (Server) & `CombatController` (Client): 3-hit melee combo + 1 starter arcane projectile (`CastPrimary`), latency-tolerant hit detection, block/parry damage mitigation, and `VFXController` object-pooled slash trails & impact sparks.

### Increment 1C (Final Phase 1 Branch)
- `AIService` + greybox *Aethelgard Outpost* & *Whispering Glade* + 2 NPCs + 1–2 telegraphed hostile creatures.

---

## 3. Server Validation Rules
1. Client never sends "set my stamina" or "I dodged damage." Client sends intent (`MovementAction`: `"Dodge" | "BlockStart" | "BlockEnd" | "SprintStart" | "SprintEnd"`).
2. `NetworkRouter` enforces token-bucket rate limits and runtime type validation via `Validation`.
3. `ResourceService` deducts stamina on server; if insufficient, the server rejects the action cleanly and syncs authoritative values back.
4. Combat state flags (`IsBlocking`, `IsDodging`, `IsSprinting`) are mirrored via `Character` attributes solely for read-only client animation/VFX feedback.
