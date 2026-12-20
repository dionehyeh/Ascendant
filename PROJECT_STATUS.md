# Project Status

**Current Phase:** Phase 1 — Visual Prototype (Roblox `Luau` + `Rojo` Approved)  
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

- **Phase 1 Visual Prototype built and validated offline** (`stylua`, `selene` 0 errors/0 warnings, `rojo build` succeeded).
- **Pending Live Playtest:** Open `Ascendant.rbxl` (or sync via `rojo serve`) in Windows Roblox Studio to verify 3rd-person camera, dash, *Astral Wave*, dummy hit feedback, and Potato/Balanced/High/Ultra lighting tiers.

## Next Steps

1. Install Zed on Linux (`sudo pacman -S zed`) if desired for editing.
2. Boot Windows, open `Documents\Ascendant\Ascendant.rbxl` in Roblox Studio, and playtest Phase 1.
3. Report camera/movement/spell feel feedback before starting Phase 2 (Combat Prototype).
