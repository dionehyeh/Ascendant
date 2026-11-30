# Phase 1 Region Spec: Aethelgard Outpost & Whispering Glade

**Region ID:** `aethelgard_outpost`  
**Continent:** `valen_frontier`  
**Recommended Level:** 1–5  
**Purpose:** Small, polished Phase 1 vertical-slice micro-region proving movement, combat, NPC interaction, and atmosphere without premature world bloat.

---

## 1. Layout (Greybox Zones)
1. **Aethelgard Outpost (Safe Plaza — Center `(0, 0, 0)`):**
   - Stone-paved watch-post clearing with `SpawnLocation`, watchtower silhouette, lantern posts, and wooden supply crates.
   - Safe zone (`CombatDisabled = false` or protected guard perimeter in later phases).
   - **NPC 1 — Warden Veylan (Outpost Guide):** Explains controls and frontier lore via `ProximityPrompt` + clean dialogue popup.
   - **NPC 2 — Instructor Kaelen (Combat Trainer):** Demonstrates combat basics and points players toward Whispering Glade.
2. **Whispering Glade (Training Clearing — North/East of Outpost):**
   - Forested highland clearing bordered by stylized rocks/trees and a glowing ancient boundary rune.
   - **Hostile Creature 1 — Ash-Horn Boar:** Telegraphed ground charge (red windup indicator -> dash).
   - **Hostile Creature 2 — Rift Wisp:** Telegraphed arcane pulse / ranged spark to test dodging and blocking.

---

## 2. Modularity Notes
- All region geometry in Phase 1 lives under a single cleanly grouped `Workspace/Regions/AethelgardOutpost` container (or Rojo-synced greybox builder in Phase 1C) so it can be replaced by full Studio terrain/assets in later phases without touching gameplay services.
- Targets (`Ash-Horn Boar`, `Rift Wisp`) use `CollectionService` tags (`Targetable`, `HostileEntity`, `LockableTarget`) so `CameraController` and `CombatService` never hardcode model names.
