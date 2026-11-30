# ASCENDANT: Realms of Eternity

An original, anime-inspired fantasy sandbox MMORPG built for Roblox in strict Luau using a modular Rojo architecture.

---

## Project Documentation
- [ARCHITECTURE.md](ARCHITECTURE.md) — Technical architecture, multi-place topology, networking, and risk mitigations.
- [ROADMAP.md](ROADMAP.md) — Phased development plan (Phase 0 through Phase 8) and dependency graph.
- [PROJECT_STATUS.md](PROJECT_STATUS.md) — Current implementation status, known issues, and technical debt register.
- [TODO.md](TODO.md) — Active Phase 0 and upcoming Phase 1 task checklist.
- [docs/CONVENTIONS.md](docs/CONVENTIONS.md) — Luau style, naming, typing, and security conventions.

---

## Local Development Setup

### 1. Required Tools
- **Git** (version control)
- **Roblox Studio** (place testing, visual worldbuilding, Rojo plugin)
- **Rokit** (recommended toolchain manager) or standalone installs of:
  - **Rojo** (`default.project.json` live sync & `.rbxl` builds)
  - **StyLua** (`stylua.toml` code formatting)
  - **Selene** (`selene.toml` Luau linting)
  - **Luau LSP** (VS Code extension for strict Luau type checking)

### 2. Installing Toolchain via Rokit
Once Rokit is installed on Windows:
```powershell
rokit install
```
This reads `rokit.toml` and installs `rojo`, `stylua`, and `selene`.

### 3. Syncing with Roblox Studio
1. Start the Rojo serve process in the project root:
   ```powershell
   rojo serve
   ```
2. Open Roblox Studio and connect via the **Rojo** plugin (`localhost:34872`).
3. Alternatively, build a standalone place file:
   ```powershell
   rojo build -o Ascendant.rbxl
   ```

### 4. Recommended VS Code Extensions
See `.vscode/extensions.json`:
- `johnnymorganz.luau-lsp`
- `evaera.vscode-rojo`
- `johnnymorganz.stylua`
- `kampfkarren.selene-vscode`

To generate a sourcemap for `luau-lsp`:
```powershell
rojo sourcemap default.project.json --output sourcemap.json
```
