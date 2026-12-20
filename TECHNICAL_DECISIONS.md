# Technical Decisions Log

Concise record of Phase 0 engineering decisions and open gates. Follows Blueprint Section 53 (developer owns major platform decisions).

| ID | Date | Decision | Status | Rationale |
|---|---|---|---|---|
| **TD-001** | 2026-12-20 | Clean restart on `dionehyeh/Ascendant.git` | **Approved (User)** | User requested wiping prior stalled branch/code history and restarting cleanly from Phase 0 docs (`blueprint.md` + `starter.md`). |
| **TD-002** | 2026-12-20 | Keep Git repo lean (no raw assets or `.codegraph/` cache) | **Approved (User)** | `.gitignore` excludes `.codegraph/`, raw archives (`*.zip`, `*.blend1`), engine caches, and compiled binaries to prevent repo size bloat. |
| **TD-003** | 2026-12-20 | Engine Selection: **Roblox (`Luau` + `Rojo` + `Git`)** | **Approved (User)** | Developer approved Roblox for ₹0 managed multiplayer servers, cross-platform reach, and discovery. Development on CachyOS Linux (Zed + Rojo + Selene + StyLua); Studio testing on dual-boot Windows installation. |
| **TD-004** | 2026-12-20 | Asset Pipeline: Legal Free Libraries First, Zero AI 3D | **Active Policy** | Kenney, Quaternius, KayKit, Poly Haven, Godot Asset Library (if Godot), or Roblox official Synty packs (if Roblox). Use clean temporary placeholder/greybox for missing anime hero rig in Phase 1. |
| **TD-005** | 2026-12-20 | Permanent Project Memory via `.projectmem` + `blueprint.md` | **Active** | `.projectmem` tracks durable decisions, gotchas, and map; `blueprint.md` remains the immutable Phase 0–8 constitution. |
| **TD-006** | 2026-12-20 | Linux-only dev & test workflow (Vinegar + Rojo) | **Approved (User)** | User runs Roblox Studio natively on Linux via Flatpak Vinegar (`org.vinegarhq.Vinegar`); dropped dual-boot Windows file syncing. |
