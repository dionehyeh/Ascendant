# ROADMAP — ASCENDANT: REALMS OF ETERNITY

This roadmap organizes development into sequential, testable phases with explicit dependencies. No phase begins extensive implementation until its prerequisite phase passes core verification.

---

## Dependency Overview
`Phase 0 (Foundation)` -> `Phase 1 (Playable Vertical Slice)` -> `Phase 2 (RPG Core & Persistence)` -> `Phase 3 (Combat Depth, Magic & Bosses)` -> `Phase 4 (Races, Ascension, Guilds & Professions)` -> `Phase 5 (Player Economy & Crafting)` -> `Phase 6 (Sovereign System & Political Sandbox)` -> `Phase 7 (World Expansion)` -> `Phase 8 (Commercial Release)`

---

## Phase 0 — Project Foundation
**Goal:** Establish a clean, version-controlled Rojo + Luau codebase and engineering workflow.
- **Deliverables:**
  - `default.project.json` (Rojo mapping for `ReplicatedStorage`, `ServerScriptService`, `StarterPlayer`).
  - Core documentation (`ARCHITECTURE.md`, `ROADMAP.md`, `PROJECT_STATUS.md`, `TODO.md`).
  - Shared Luau type modules (`src/shared/Types/`) and constants (`src/shared/Constants/`).
  - Server/Client bootstrapper + centralized `NetworkRouter` with rate-limiting skeleton.
- **Exit Criteria:** Project syncs cleanly into Roblox Studio via Rojo with zero runtime errors on playtest.

## Phase 1 — Playable Foundation (Smallest Playable Prototype)
**Goal:** Deliver a responsive, fun-to-control micro-vertical slice in one small region (*Aethelgard Outpost & Whispering Glade*).
- **Depends On:** Phase 0.
- **Deliverables:**
  - Cross-platform `InputController` (Keyboard/Mouse, Gamepad, Mobile touch) and `CameraController`.
  - Movement extensions (sprint, dodge-roll with i-frames, block/parry window).
  - Basic action combat prototype: 3-hit melee combo + 1 starter arcane projectile, server-validated hit detection, stamina/mana resource bars, client VFX feedback.
  - 1 small playable map: safe outpost plaza + adjacent training clearing.
  - 2 basic NPCs (Guide/Quest stub, Combat Trainer) + 1–2 hostile creature archetypes with telegraphed attacks.
  - Minimal character spawn/creation stub (extensible to full race/appearance system later).
- **Exit Criteria:** A player can spawn, move/dodge/block smoothly on PC & mobile, fight a telegraphed creature, take/deal validated damage, and interact with an NPC.

## Phase 2 — RPG Foundations & Persistence
**Goal:** Make player progress durable, measurable, and data-driven.
- **Depends On:** Phase 1.
- **Deliverables:**
  - Session-locked `DataStoreService` persistence with versioned profile schema & migration pipeline.
  - Character level, XP curves, attribute allocation, and derived stat calculator.
  - Data-driven Inventory & Equipment system (weapons, armor, consumables, stack limits, equip slots).
  - Starter Quest engine (kill, gather, talk, explore objectives) + dialogue UI.
  - Basic HUD & character sheet UI.
- **Exit Criteria:** Progress, attributes, equipped gear, and quest state persist reliably across rejoins without duplication or data loss.

## Phase 3 — Combat Depth, Magic, AI & Dungeons
**Goal:** Expand combat into a deep, multi-style anime fantasy system with real challenges.
- **Depends On:** Phase 2.
- **Deliverables:**
  - Modular Skill & Spell framework (affinity tags, cooldowns, mana/stamina costs, cast times, combo chaining).
  - Multiple combat disciplines (e.g., Swordsmanship, Great Weapon, Bow/Ranged, Elemental Magic, Healing/Support).
  - Skill proficiency & mastery progression (usage + milestone unlocks).
  - Improved Enemy AI state machines, aggro/threat tables, telegraphed AoEs, and multi-phase Boss encounters.
  - Party system + instanced Dungeon prototype via `TeleportService:ReserveServer`.
- **Exit Criteria:** Parties can enter an instanced dungeon, coordinate roles/magic/melee styles, and clear a multi-phase boss.

## Phase 4 — World Systems (Races, Ascension, Guilds, Professions)
**Goal:** Realize the core identity & sandbox freedom pillars.
- **Depends On:** Phase 2 & Phase 3.
- **Deliverables:**
  - Extensible Race system (initial playable subset: e.g., Human, Elf, Dwarf, Beastfolk, Dragonkin) with cultural traits, affinities, and faction modifiers.
  - **ASCENSION** evolution framework (unlock conditions via quests/mastery/exploration; visual + ability + passive transformations).
  - NPC Organizations (Adventurer Guild, Merchant Guild, Mage Academy, etc.) with independent multi-tier Rank tracks (`F -> EX`).
  - Gathering & core Professions (Mining, Herbalism, Blacksmithing, Alchemy) tied to regional resource nodes.
  - Regional Exploration & Discovery records (waypoints, lore discoveries, hidden achievements).
- **Exit Criteria:** Two players of the same level can play completely different builds, hold different organization ranks, gather/craft, and unlock distinct Ascension paths.

## Phase 5 — Multiplayer Economy & Player Organizations
**Goal:** Launch a secure, player-driven economy and social sandbox.
- **Depends On:** Phase 2 & Phase 4.
- **Deliverables:**
  - Secure player-to-player escrow trading (two-step confirmation, atomic DataStore commit).
  - Cross-server Auction Marketplace (`MemoryStoreService` + `DataStoreService`).
  - Full production chains, crafting quality/enchanting, and currency sinks (repairs, guild upkeep, auction fees, fast-travel/taxes).
  - Player-created Guilds/Organizations (roster, permissions, shared storage, guild missions, alliances/rivalries).
- **Exit Criteria:** Players can gather, craft, trade, list items on the marketplace, and manage player guilds without duplication exploits or runaway inflation.

## Phase 6 — Advanced Sandbox: Sovereign System & World Events
**Goal:** Implement the signature Sovereign & opt-in World-Boss endgame.
- **Depends On:** Phase 3, Phase 4 & Phase 5.
- **Deliverables:**
  - Sovereign qualification & hidden stronghold/faction creation.
  - NPC follower recruitment & territory development mechanics.
  - Opt-in World-Boss Challenge system (entry requirements, bounded player caps, privacy-respecting identity rules, anti-griefing protections).
  - Server-wide & cross-server world events (`MessagingService`).
- **Exit Criteria:** An eligible player can establish a Sovereign stronghold and host balanced, opt-in world-boss challenges without disrupting normal player progression.

## Phase 7 — World Expansion
**Goal:** Scale content using the modular world & config pipelines built in Phases 1–6.
- **Depends On:** Phase 4 & Phase 6.
- **Deliverables:**
  - Additional continents, kingdoms, city-states, and biome Places.
  - Additional races, rare magical affinities (Space, Time, etc.), and deep Ascension branches.
  - New dungeon types (elemental domains, magical towers, forgotten temples).
- **Exit Criteria:** New regions and races deploy primarily through configuration, map Places, and asset packs without core engine rewrites.

## Phase 8 — Commercial Release & Live Ops
**Goal:** Harden security, performance, onboarding, and ethical monetization for public launch.
- **Depends On:** Phases 1–7 (or targeted Early Access scope).
- **Deliverables:**
  - Fair, transparent cosmetic/convenience store (`MarketplaceService` idempotent receipts, zero pay-to-win stats).
  - First-time user onboarding & tutorial pacing polish.
  - Roblox Analytics funnel & economy telemetry dashboards.
  - Load testing, exploit penetration audit, mobile frame-time optimization.
  - Public launch & live-ops patch pipeline.
