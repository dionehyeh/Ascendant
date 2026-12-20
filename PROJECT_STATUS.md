# Project Status

**Current Phase:** Phases 5–8 Complete Vertical Slice (NTE Full-Body Procedural Animator, Afterimages, Cliffs/Waterfall, Housing, Abyssal Spire, Companion, Rift Events — Built)  
**Target Budget:** ₹0  
**Repository:** `https://github.com/dionehyeh/Ascendant.git`

## Confirmed Environment Inspection (2026-12-20)

| Component | Confirmed Value |
|---|---|
| Hostname / OS | `IdeaPad-Gaming-15ACH6` / CachyOS Linux (Arch-based, rolling) |
| Kernel | `7.3.9-1-cachyos` (`x86_64`) |
| CPU | AMD Ryzen 5 5500H (4 cores / 8 threads) |
| RAM / Swap | 7.1 GiB RAM (2.1 GiB available at inspection) / 15 GiB Swap |
| GPUs | NVIDIA GeForce RTX 2050 (4 GiB VRAM, driver `620.85.02`) + AMD Radeon Vega iGPU (`Mesa 26.3.2`, OpenGL 4.6) |
| Free Disk | 168 GiB available on `/dev/nvme0n1p5` (`/`, `/home`) |
| Installed CLI / Dev Tools | `git`, `gh` (logged in as `dionehyeh`), `python3`, `node`, `npm`, `rustc`, `cargo`, `nvim`, `vim`, `agy`, `tokless`, `codegraph`, `rokit` (`1.2.0`), `rojo` (`7.8.1`), `selene` (`0.33.0`), `stylua` (`2.7.0`), `luau-lsp` (`1.71.0`) |
| Missing Tools (Not Installed) | `zed` (available via `pacman`), `blender`, `wine`, `proton`, `vinegar`, `java`, `adb` |
| Antigravity Capabilities | File read/write/edit, shell commands, web search, CodeGraph (`codegraph_explore`), Context-Mode (`ctx_*`), ProjectMem (`add_decision`, `add_note`, `log_issue`, etc.), subagents |

## Workflow Capabilities Assessment

| Workflow | Current Machine Status | Notes |
|---|---|---|
| Roblox (Luau + Rojo + Git) | Partial (Git/CLI ready; Rojo/Luau toolchain + Vinegar not yet installed) | Studio does not run natively on Linux; stock Proton fails out-of-the-box; **Vinegar** (custom Wine wrapper via Flatpak/AUR) is the viable Linux path. 7.1 GiB RAM is tight with Studio + browser + IDE, mitigated by 15 GiB swap. |
| Godot 4 (Native Linux) | Ready to install natively (not yet installed) | Native Vulkan/OpenGL support on RTX 2050 + Radeon Vega; lightweight memory footprint; requires OpenJDK 17 + Android SDK/ADB for Android builds and macOS + Xcode for iOS builds. |
| Asset inspection & optimisation | Not yet installed (`blender` missing) | Blender available natively on Linux via `pacman` when needed. |
| Version control | Ready (`git` + `gh` authenticated) | Clean `main` branch synced to `origin`. |
| Mobile & desktop testing | Not yet configured | Desktop local testing ready; Android testing requires USB debugging + `adb` (or Roblox Player on mobile). |

## Active Blockers / Gate

- **10-Iteration Feature Leap built on Linux** (`Ascendant.rbxl` ready to open and press Play).
- **Implemented Systems (30x Expansion):**
  - **NTE-Style Procedural Combat Animator:** Full-body `Motor6D.Transform` overrides (`Root` 360° spin on Step 2, aerial hop slam on Step 3, Heavy `[X]` overhead cleave, `[Z]` Guard pose), glowing Class Mantle, **translucent Dash/Skill Afterimages**, layered inner+outer anime slash ribbons & shockwave rings.
  - **Living Canyon World:** Perimeter cliff walls, glowing Mana Waterfall, rotating rune rings & Waystone spires, **Player Sanctuary Housing Plot `[H]`** (Tier 1–3 upgradeable structures), **Abyssal Spire Endless Trial**, **Astral Wisp Companion `[U]`**, **Periodic Aether Rift World Events**, and **Titles** overhead crest (`TitleDefs`).
  - **Core RPG:** 3 Races w/ Lv.4 Evolution, 5 Classes (9 skills), Smithing/Alchemy/Enchanting, Merchant Shop `[M]`, Atomic Trade `[Y]`, Guilds/Factions/Territory `[G]`, Opt-In Duel PvP, `Archon of Ash` & `Chrono Titan`, `SchemaVersion = 4`.
- **Pending Live Playtest:** Reopen `Ascendant.rbxl` in Studio via Vinegar and hit **Play**.

## Next Steps

1. Reopen `Ascendant.rbxl` in Studio (via Vinegar) and press **Play**.
2. Test `[Z]` Guard/Perfect Parry, `[X]` Heavy Breaker, `[T]` Waystone travel to Frostfang/Emberpeak, `[N]` Enchanting, `[G]` Guilds/Territory, and Boss encounters.
3. Next polish pass: swap `_TEMP_GREYBOX` models with curated Creator Store Synty/R15 assets and run Phase 6 device FPS profiling (`Potato` vs `Ultra`).
