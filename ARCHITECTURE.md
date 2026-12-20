# Architecture Overview

Proposed modular, data-driven, server-authoritative foundation per Blueprint Part XIV. **No engine project files are initialized until engine approval.**

## Core Architectural Rules

1. **Strict Authority Split:** Client owns presentation (camera, input capture, VFX, sound, UI). Server owns truth (movement validation, hit verification, damage, cooldowns, currency, inventory, progression, trades).
2. **Data-Driven Definitions:** Abilities, enemy archetypes, classes, items, and graphics presets live in declarative definition modules/resources, not hardcoded inside combat scripts.
3. **Versioned Persistence:** Every player profile carries `schemaVersion` with explicit migration functions, bounds checks, and atomic/session-locked saves.
4. **Security by Design:** Validate all client intents on the server (range, cooldown, line-of-sight/distance tolerance, state, rate limits). Never pass damage numbers or reward requests from client to server.
5. **No Premature Bloat:** Phase 1–2 implement only core character, camera, movement, 1 ability, 1 enemy dummy/encounter, and graphics presets.

## Client / Server / Shared Boundary

```text
[Client Input] -> [Client Prediction & VFX] -> [Remote Intent: RequestAttack / RequestSkill / RequestDodge]
                                                            |
                                                            v
[Shared Definitions] <---------------------------- [Server Validation & Authority]
  - AbilitySpecs                                     - Rate limit & cooldown check
  - CombatTuning                                     - Stamina / state check
  - GraphicsProfiles                                 - Hitbox / range check
                                                     - Damage & state broadcast -> [All Clients VFX/HUD]
```

## Proposed Layout — Option A: Roblox (`Luau` + `Rojo`) [Recommended Primary]

```text
ascendant/
├── default.project.json        # Rojo mapping (created ONLY after approval)
├── rokit.toml                  # Toolchain pins: rojo, selene, stylua (after approval)
├── selene.toml                 # Luau static analysis
├── stylua.toml                 # Deterministic formatting
├── src/
│   ├── shared/                 # ReplicatedStorage/Shared (definitions & pure math/types)
│   │   ├── Config/             # CombatTuning, GraphicsProfiles, InputBindings
│   │   ├── Definitions/        # AbilityDefs, EnemyDefs
│   │   ├── Net/                # Typed remote event/function contracts
│   │   └── Types/              # Shared Luau type definitions
│   ├── server/                 # ServerScriptService/Server (authoritative logic)
│   │   ├── Bootstrap.server.luau
│   │   ├── Services/           # CombatService, EnemyService, PlayerStateService
│   │   └── Persistence/        # ProfileSchema, MigrationRunner (Phase 3+)
│   └── client/                 # StarterPlayerScripts/Client (presentation & input)
│       ├── Bootstrap.client.luau
│       ├── Controllers/        # CameraController, MovementController, CombatController, GraphicsController
│       └── UI/                 # AbilityInfoPanel, HUD, MobileControls
└── docs / *.md                 # Phase 0–8 living docs
```

## Proposed Layout — Option B: Godot 4 [Alternative if Approved]

```text
ascendant/
├── project.godot               # Created ONLY after approval
├── src/
│   ├── autoload/               # NetworkManager, GraphicsManager, GameRegistry
│   ├── data/                   # Custom .tres Resources (AbilityData, EnemyData)
│   ├── entities/               # Player, Enemy, Projectile scenes + scripts
│   ├── world/                  # Prototype settlement/arena scene
│   ├── ui/                     # HUD, AbilityInfo, MobileTouch, GraphicsMenu
│   └── server/                 # Server-authoritative validation & state sync
└── assets/                     # Only licence-verified CC0/CC-BY imports
```

## Persistence & Anti-Exploit Baseline (Phase 3–4 Target)

- **Profile Schema:** `{ schemaVersion: 1, level, skills, mastery, inventory, currency, settings }`.
- **Rate Limiting:** Per-player token bucket on every remote intent; reject bursts exceeding physical cooldowns.
- **Economy Integrity:** Server-only currency mutation; atomic trade escrow before swap; audit cap on stack sizes.
