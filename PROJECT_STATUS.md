# Project Status

**Current Phase:** Phase 0 — Feasibility and Foundation (Pending Engine Approval)  
**Target Budget:** ₹0  
**Repository:** `https://github.com/dionehyeh/Ascendant.git` (cleaned for fresh Phase 0 restart)

## Confirmed Environment Inspection (2026-12-20)

| Component | Confirmed Value |
|---|---|
| Hostname / OS | `IdeaPad-Gaming-15ACH6` / CachyOS Linux (Arch-based, rolling) |
| Kernel | `7.3.9-1-cachyos` (`x86_64`) |
| CPU | AMD Ryzen 5 5500H (4 cores / 8 threads) |
| RAM / Swap | 7.1 GiB RAM (2.1 GiB available at inspection) / 15 GiB Swap |
| GPUs | NVIDIA GeForce RTX 2050 (4 GiB VRAM, driver `620.85.02`) + AMD Radeon Vega iGPU (`Mesa 26.3.2`, OpenGL 4.6) |
| Free Disk | 168 GiB available on `/dev/nvme0n1p5` (`/`, `/home`) |
| Installed CLI / Dev Tools | `git`, `gh` (logged in as `dionehyeh`), `python3`, `node`, `npm`, `rustc`, `cargo`, `nvim`, `vim`, `agy`, `tokless`, `codegraph` |
| Missing Tools (Not Installed) | `code` (VS Code), `blender`, `godot` / `godot4`, `rojo`, `rokit`, `aftman`, `wally`, `selene`, `stylua`, `wine`, `proton`, `steam`, `lutris`, `vinegar`, `sober`, `java` (OpenJDK), `adb`, `vulkaninfo`, `flatpak`, `snap` |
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

- **Gate:** Engine approval required from developer (`Roblox` vs `Godot`) before initializing project files, installing engine toolchains, or starting Phase 1 prototype.
- **No gameplay code, models, or engine project files created yet** per `starter.md` stop condition.

## Next Steps (After Approval)

1. Approve target engine (`Roblox` or `Godot`).
2. Install only the approved engine's minimal Linux toolchain (`rokit`/`rojo`/`selene`/`stylua` + `vinegar` for Roblox; OR `godot` + `blender` for Godot).
3. Initialize engine project skeleton per [ARCHITECTURE.md](ARCHITECTURE.md).
4. Execute Phase 1 Visual Prototype (small outdoor settlement slice, 1 character, camera, movement, 1 ability, 4 graphics profiles).
