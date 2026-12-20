# Project Status

**Current Phase:** Phase 3–5 Vertical Slice (Progression, Smithing, Party, Multi-Enemy Outpost — Built; Pending Playtest)  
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

- **Phases 1–4 Vertical Slice built on Linux** (Vinegar + Rojo workflow; dual-boot Windows sync retired per `TD-006`).
- **Pending Live Playtest:** Reopen `Ascendant.rbxl` in Studio via Vinegar and hit **Play** to test:
  - Target Lock `[F]` with 3D diamond reticle (`LOCKED [F]`),
  - Gathering (`IronVein` / `AstralCrystal`), Smithing (`ForgeAnvil` / `[C]`), visible equipped blades (`Bag [I]`),
  - Level/XP + Astral Mastery scaling, Obelisk landmark discovery, `Master Kaelen` NPC prompt,
  - Two telegraphed enemies (`Warden` Slam + `Stalker` Lunge), and `Party [P]` shared credit.

## Next Steps

1. Reopen `Ascendant.rbxl` in Studio (via Vinegar) and press **Play**.
2. Test `F` Target Lock, `[E]` prompts on Ore/Crystals/NPC/Obelisk/Anvil, `[C]` Forge, `[I]` Equip Blade, and `[J]` Quests.
3. Report balance, feel, or UI feedback before Phase 5 expansion (dungeons, player trading, additional regions).
