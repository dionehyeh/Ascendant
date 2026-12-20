# Development Roadmap

Phased delivery gates per Master Blueprint Part XV. **No phase may be skipped.**

| Phase | Name | Entry Gate | Concrete Deliverables | Exit Verification |
|---|---|---|---|---|
| **0** | **Feasibility & Foundation** | Blueprint + starter context ready | Environment inspection, engine comparison, legal asset register, Phase 0 docs, clean Git repo | **Developer approves engine** |
| **1** | **Visual Prototype** | Engine approved | Toolchain installed; 1 small outdoor clearing; 1 character; 3rd-person camera; movement; 1 spell (*Astral Wave*); 4 graphics profiles | Runs at 60 FPS on Balanced/High (laptop iGPU/dGPU), readable on Potato |
| **2** | **Combat Prototype** | Phase 1 validated | 3-hit basic attack, dodge w/ i-frames, *Astral Wave*, 1 telegraphed enemy w/ counter opening, impact feedback, ability info panel, PC/mobile/controller mapping | Combat feels responsive; telegraph + counter loop verified |
| **3** | **Progression Prototype** | Phase 2 fun & readable | Character levels, skill mastery, 1 gathering/crafting profession, equipment stats, versioned save schema | Save/load + migration tested without data loss |
| **4** | **Multiplayer Prototype** | Phase 3 stable | Server-authoritative hit/reward validation, multi-client sync, rate limiting, party basics | Exploit checks pass (client cannot spoof damage/currency) |
| **5** | **First Complete Region** | Phase 4 multiplayer solid | 1 complete region (*Verdant Outpost* + dungeon/ruins), NPCs, quests, basic player trade, cohesive gameplay loop | End-to-end 30+ min playtest loop |
| **6** | **Public Validation** | Phase 5 feature-complete | Multi-tier real device profiling (entry Android through desktop), small playtest feedback & retention check | Hardware matrix meets 30/60 FPS baselines |
| **7** | **Expansion** | Phase 6 validated | Additional regions, classes, races, evolutions, guilds, world events | Per-feature perf & regression checks |
| **8** | **Long-Term MMO Systems** | Phase 7 stable | Factions, territorial politics, sovereign challenges (opt-in PvP/PvE), full player economy | Economy audit & live ops stability |
