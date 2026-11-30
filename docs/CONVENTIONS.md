# Engineering & Luau Conventions

## 1. Luau Standards
- Every `.luau` file MUST begin with `--!strict`.
- Use `.luau` (not `.lua`) for all source files.
- Follow `stylua.toml` formatting (tabs, double quotes, 120-char line width).
- Prefix intentionally unused callback parameters with `_` (e.g., `_player: Player`).
- Use `task.spawn`, `task.wait`, `task.delay`, and `os.clock()` — never deprecated globals (`spawn`, `wait`, `tick`).

---

## 2. Naming Conventions
| Element | Convention | Example |
|---|---|---|
| Folders & Modules | `PascalCase` | `NetworkRouter.luau`, `PlayerTypes.luau` |
| Server/Client entry scripts | `*.server.luau` / `*.client.luau` | `ServerBootstrap.server.luau` |
| Types & Interfaces | `PascalCase` | `PlayerProfile`, `RaceDefinition` |
| Constants & Enum Tables | `UPPER_SNAKE_CASE` | `PROFILE_SCHEMA_VERSION`, `RANK_ORDER` |
| Functions / Methods (Public) | `PascalCase` | `NetworkRouter.OnInvoke`, `ConfigRegistry:Require` |
| Local Functions & Variables | `camelCase` | `sortTopologically`, `orderedServices` |
| Private Table Fields | `_camelCase` | `_buckets`, `_connections` |
| Config IDs (Data keys) | `snake_case` | `"aethelgard_outpost"`, `"human"` |

---

## 3. Architecture & Boundary Rules
1. **Strict Client/Server Separation:**
   - `src/shared` may contain only pure types, immutable constants, read-only config tables, and stateless/client-safe utilities.
   - `src/server` never imports from `src/client`.
   - `src/client` never accesses `ServerScriptService` or `ServerStorage` and never mutates authoritative progression/currency/inventory state.
2. **Lifecycle Discipline:**
   - Register all server services in `ServerBootstrap.server.luau` via `ServiceRegistry`.
   - Register all client controllers in `ClientBootstrap.client.luau` via `ControllerRegistry`.
   - Use `Init()` to wire dependencies, remotes, and signals; use `Start()` to spawn loops or invoke remote startup checks.
3. **Networking Discipline:**
   - Never instantiate `RemoteEvent` or `RemoteFunction` ad hoc inside gameplay modules.
   - Define every channel in `Shared/Constants/NetworkConstants.luau` with explicit rate limits and access it through `NetworkRouter` (server) and `NetworkClient` (client).
   - Validate every client-supplied argument on the server using `Shared/Utils/Validation.luau` before trusting it.
4. **Data-Driven Design:**
   - Races, regions, skills, items, organizations, and Ascension nodes belong in `Shared/Config/` wrapped with `ConfigRegistry`, never hardcoded in combat or UI logic.
