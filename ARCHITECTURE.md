# ARCHITECTURE — ASCENDANT: REALMS OF ETERNITY

## 1. Architectural Principles
1. **Strict Server Authority:** The client renders, predicts visuals, and sends input *intents*. The server owns progression, currency, inventory, combat validation, hit resolution, cooldowns, and world state.
2. **Data-Driven Configuration:** Races, Ascension branches, combat skills, spells, items, recipes, quests, ranks, and regions are defined as typed data tables in `ReplicatedStorage.Shared.Config`, not hardcoded inside gameplay scripts.
3. **Composable, Non-Class Progression:** Characters have no fixed class lock. Capabilities are derived from equipped gear, learned skills/spells, weapon/magic proficiencies, racial traits, and Ascension nodes.
4. **Cross-Platform First:** Input handling abstracts Keyboard/Mouse, Gamepad, and Mobile touch into unified player intents (`Move`, `LightAttack`, `HeavyAttack`, `Dodge`, `Block`, `CastSlot`, `Interact`).
5. **Performance & Mobile Budget:** `Workspace.StreamingEnabled = true`, client-side pooled VFX/SFX, minimal server-side cosmetic parts, and throttled/unreliable replication for transient effects.

---

## 2. Roblox Multi-Place Universe Topology
A single Roblox server cannot safely host an entire multi-continent MMORPG world with 100+ concurrent entities and isolated dungeons. The experience will use a **Multi-Place Universe**:

- **Hub / Starting Region Place (`Aethelgard`):** Entry point, character creation/loading, starter town, basic training grounds, NPC guides.
- **Regional Continent Places (Phase 4 / 7):** Separate Places per major region/continent to keep instance part counts, memory, and NPC simulation budgets bounded.
- **Instanced Dungeon / Boss / Sovereign Places (Phase 3 / 6):** Dynamically reserved private servers (`TeleportService:ReserveServer`) for solo/party dungeons and opt-in Sovereign World-Boss encounters.

> **Security Rule for Teleports:** `TeleportData` is never trusted for player inventory, currency, stats, or rewards. Only pass routing intent (destination zone, instance ticket ID) and reload authoritative state from DataStores with session-lock handoff.

---

## 3. Repository & Rojo Structure
```text
Ascendant/
├── .gitattributes               # LF line endings for Luau & config files
├── .gitignore                   # Studio builds, sourcemap, OS temp files
├── .luaurc                      # Strict Luau mode & linting flags
├── .vscode/                     # Luau LSP / Rojo / StyLua workspace settings
├── default.project.json         # Rojo 7 tree mapping to Roblox services
├── rokit.toml                   # Toolchain manifest (rojo, stylua, selene)
├── selene.toml                  # Roblox Luau lint config
├── stylua.toml                  # Luau formatting rules
├── README.md                    # Setup & Rojo sync instructions
├── ARCHITECTURE.md              # System architecture & boundaries
├── PROJECT_STATUS.md            # Live implementation status & debt log
├── ROADMAP.md                   # Phased plan & dependency graph
├── TODO.md                      # Actionable task queue
├── docs/
│   └── CONVENTIONS.md           # Naming, typing, and boundary rules
└── src/
    ├── shared/                  # ReplicatedStorage.Shared
    │   ├── Types/               # CommonTypes, PlayerTypes, ConfigTypes, NetworkTypes
    │   ├── Config/              # ConfigRegistry, RacesConfig, RegionsConfig
    │   ├── Constants/           # GameConstants, NetworkConstants
    │   └── Utils/               # LifecycleRegistry, Signal, RateLimiter, Validation
    ├── server/                  # ServerScriptService.Server
    │   ├── ServerBootstrap.server.luau
    │   ├── Core/                # ServiceRegistry, NetworkRouter
    │   └── Services/            # SystemHealthService (Phase 1+ adds gameplay services)
    └── client/                  # StarterPlayer.StarterPlayerScripts.Client
        ├── ClientBootstrap.client.luau
        ├── Core/                # ControllerRegistry, NetworkClient
        └── Controllers/         # SystemReadyController (Phase 1+ adds gameplay controllers)
```

> **Future Folders (Added in Phase 1+):** `src/server/Components/`, `src/server/World/`, `src/client/UI/`, `src/client/VFX/`, `docs/systems/`, `docs/regions/`, and `tests/`.

---

## 4. Service & Controller Architecture

### 4.1 Server Services (`ServerScriptService`)
Services follow a two-phase lifecycle (`Init()` to bind dependencies/remotes, `Start()` to begin loops/listeners) managed by a single `ServerBootstrap` script:
- **`NetworkRouter`:** Central registration of `RemoteEvent` / `RemoteFunction` / `UnreliableRemoteEvent` channels with per-player token-bucket rate limiting and payload schema validation.
- **`DataService` (Phase 2):** Session-locked `DataStoreService` persistence, schema versioning, automatic migrations, and graceful release before `TeleportService` transitions.
- **`CharacterService`:** Manages race identity, active appearance state, Ascension form flags, and derived stat recalculation.
- **`CombatService`:** Server-side combat state machine per entity (Idle, Attacking, Blocking, Staggered, Dodging, Dead), stamina/mana authority, latency-tolerant hit validation, and damage/status resolution.
- **`ProgressionService` (Phase 2–4):** XP curves, attribute allocation, skill/proficiency mastery, multi-organization ranks, titles, and Ascension unlock verification.
- **`NPCService` & `AIService`:** Tag-based (`CollectionService`) NPCs and enemies; server owns AI state, target selection, and attack telegraphs; clients render smooth visuals.
- **`InventoryService` & `EconomyService` (Phase 2 & 5):** Atomic item/currency mutations, anti-duplication transaction logs, NPC shops, player-to-player escrow trades, and cross-server marketplace integration.
- **`GuildService` & `SovereignService` (Phase 4 & 6):** Organization standing, cross-server guild persistence, and opt-in Sovereign challenge orchestration.
- **`MonetizationService` (Phase 8):** Idempotent `MarketplaceService.ProcessReceipt` handler strictly isolated from combat power tables.

### 4.2 Client Controllers (`StarterPlayerScripts`)
- **`InputController`:** Unified action mapping across Mouse/Keyboard, Touch, and Gamepad.
- **`CameraController`:** Action-RPG over-the-shoulder / lock-on camera with smooth target framing.
- **`CombatController`:** Plays immediate local swing/cast animations and responsiveness cues while sending validated action requests to the server.
- **`VFXController`:** Object-pooled particles, weapon trails, spell projectiles, and enemy telegraph indicators driven by lightweight server cues.
- **`UIController`:** HUD (HP/Stamina/Mana, skill bar, target frame), character sheet, inventory, dialogue, and rank panels.

---

## 5. Combat & Networking Model (Hybrid Server-Authoritative)
1. **Input & Prediction:** Client presses attack/dodge -> plays responsive local animation & sends intent (`ActionId`, `Direction`, `TargetHint`, `ClientTimestamp`).
2. **Server Validation:** Server checks player state (not stunned/dead), sufficient stamina/mana, cooldown elapsed, and rate limits.
3. **Hit Detection:** Server validates hit geometry (capsule/sphere/raycast with bounded ping compensation) against entity positions, checks target block/dodge i-frames, applies damage/status effects, and updates resources.
4. **Replication:** Server broadcasts compact combat outcome (`Attacker`, `Target`, `Damage`, `HitType`, `VFXId`) so nearby clients render impacts and floating damage numbers locally.

---

## 6. Persistence & Cross-Server Strategy
- **Player Data (`DataStoreService`):** Versioned JSON profile with session locking (`UpdateAsync` lock token + timestamp TTL) to prevent multi-server duplication on crashes or fast teleports.
- **Cross-Server Ephemeral State (`MemoryStoreService`):** Active auction listings index, matchmaking/party dungeon queues, Sovereign challenge cooldowns, and live server directory.
- **Cross-Server Events (`MessagingService`):** World-boss alerts, Sovereign announcements, and guild notifications (best-effort; never relied on as durable source of truth).

---

## 7. Major Technical Risks & Mitigations
| Risk | Impact | Mitigation |
|---|---|---|
| **Item Duplication / Race Conditions** | Economy collapse | Mandatory DataStore session locking; release lock cleanly before teleport; atomic two-phase trade escrow; never trust `TeleportData`. |
| **Lag vs. Exploit Tension in Combat** | Unfair PvP / exploits | Server owns state/resources/cooldowns; bounded latency compensation; strict remote payload validation & rate limiting. |
| **Mobile FPS & Memory Limits** | High mobile crash/churn | `StreamingEnabled`, VFX object pooling, capped particle emitters, client-only cosmetic rendering, regular Studio microprofiler checks. |
| **Scope Explosion** | Unfinished prototype | Strict phased gates; data-driven configs so new races/skills/regions require zero engine rewrites. |
| **Sovereign Griefing / Power Creep** | New-player quit rate | Strict opt-in challenge rules, level/party brackets or normalized instance rules, privacy controls for secret factions. |
| **Pay-to-Win Creep** | Loss of player trust | Separate `MonetizationService` & `CosmeticConfig` from `CombatConfig` and `ProgressionConfig`. |
