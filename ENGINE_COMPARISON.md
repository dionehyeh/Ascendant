# Engine Comparison — Roblox vs. Godot

Evaluation against ASCENDANT's exact constraints: solo beginner backend-focused developer, ₹0 initial budget, Linux primary workstation, multiplayer anime fantasy RPG, cross-platform target.

## 16-Point Feasibility Matrix

| # | Criterion | Roblox (Luau + Rojo) | Godot 4 (4.3 / 4.4+) |
|---|---|---|---|
| 1 | **Linux development support** | **Mixed.** Luau, Rojo, Selene, StyLua, and Git run natively on Linux. Roblox Studio is **officially Windows/macOS only**; stock Proton/Wine fails out-of-the-box. Community wrapper **Vinegar** runs Studio via custom Wine patches, with occasional Wayland cursor-lock or prefix issues and no official support. | **Excellent.** First-class native Linux editor, headless server, and CLI export. Runs smoothly on CachyOS with Mesa/NVIDIA. |
| 2 | **Android support** | **Built-in.** Publish once; runs inside official Roblox Android app. No Android SDK, keystore, or Google Play account required. | **Supported.** Requires OpenJDK 17 + Android SDK + Google Play developer fee (\$25 one-time) to distribute publicly. |
| 3 | **iOS support** | **Built-in.** Publish once; runs inside official Roblox iOS app without macOS hardware or Apple fee. | **Requires macOS + Xcode.** Godot exports an Xcode project; signing/TestFlight/App Store requires macOS hardware and \$99/year Apple Developer fee. |
| 4 | **Windows and macOS support** | **Built-in** via Roblox client. | **Built-in** native exports (`.exe` / `.app`), self-distributed (Steam/itch.io/direct). |
| 5 | **Console possibilities** | **Built-in (PS4, PS5, Xbox One, Series X\|S, Quest).** Enable gamepad + 10-foot UI + maturity questionnaire; no Nintendo Switch app. | **Restricted.** W4 Games donated console porting tech to Godot Foundation (Dec 2026), targeting free rollout in 2027 (PS5/Xbox priority, Switch in progress); still requires official manufacturer dev status and devkits. |
| 6 | **Graphics scalability** | Built-in quality levels (1–10), StreamingEnabled, LODs, ShadowMap/Future lighting. Less low-level shader freedom (no custom GLSL post-processing). | Full control over `Forward+`, `Mobile`, and `Compatibility` (`gl_compatibility`, OpenGL ES 3.0) renderers plus custom toon/cel shaders. |
| 7 | **Mobile performance** | Proven mobile runtime with automatic scaling, though heavy scripts/particles still drop frames on budget Android. | Good with `Compatibility` / `Mobile` renderer and disciplined poly/draw-call budgets; requires manual testing on low-end GPUs. |
| 8 | **Multiplayer infrastructure** | **Free, managed, built-in.** Dedicated game servers, matchmaking, replication (`RemoteEvent`), voice/chat, and instance scaling hosted by Roblox at ₹0. | **Self-managed.** Built-in `MultiplayerAPI` / `ENetMultiplayerPeer` + `--headless` export, but you must rent, secure, scale, and operate VPS/cloud servers yourself. |
| 9 | **Server authority** | Enforced cleanly via `ServerScriptService` + client-server boundary (`ReplicatedStorage` remotes). | Enforced by your own headless Godot server; requires building lobby, auth, reconnection, and anti-cheat validation yourself. |
| 10 | **Persistence** | **Free, managed** (`DataStoreService`, `MemoryStoreService`), strict rate limits requiring session-locking wrappers (e.g. ProfileStore/SessionLocking). | **Self-managed.** Requires external database (PostgreSQL/SQLite/Redis), backup strategy, auth tokens, and hosting. |
| 11 | **Asset availability** | Huge **Creator Store** (including official free **Synty** packs), usable **only inside Roblox**. Custom meshes/animations importable via Studio. | Massive **CC0** ecosystem (Kenney, Quaternius, KayKit, Poly Haven, VRM/MToon, Godot Asset Library) usable anywhere with no lock-in. |
| 12 | **Free development tools** | Free (Studio, Luau, Rojo, Rokit, Selene, StyLua, Wally). | Free and MIT open source (Godot, Blender, GIMP/Krita). |
| 13 | **Monetisation** | Built-in Game Passes, Developer Products, Subscriptions, Creator Rewards. DevEx pays \$0.0038/Earned Robux standard (\$0.0054 enhanced 18+ US), after platform cuts; 30,000 Robux minimum cashout. | 100% revenue minus store/payment processor fees (e.g. Steam 30% + \$100/app fee, Google/Apple 15–30%, Stripe/itch.io). Requires building payment backend and receipt verification. |
| 14 | **Player discovery** | **Built-in** algorithm, search, recommendations, and social graph (zero marketing budget still has discovery path). | **Zero built-in discovery.** Must build community/marketing/store presence externally. |
| 15 | **Long-term operating costs** | **₹0 infrastructure cost** at any player count (Roblox absorbs server bandwidth/hosting). | **Scales with players.** Dedicated servers, database hosting, CDN/auth, and store fees violate ₹0 budget as soon as multiplayer grows. |
| 16 | **Solo developer complexity** | **Moderate.** Focus on gameplay, combat, systems, and data design; networking/hosting/accounts/payments solved by platform. | **Very High for an MMORPG.** Solo dev must build both the game AND backend ops, auth, DB, matchmaking, hosting, and cross-platform store pipelines. |

## Honest Limitations

- **Roblox limitations:** Platform lock-in; Roblox Studio requires Wine/Vinegar on Linux (unsupported by Roblox, can break on Studio updates); custom cel/anime shaders are harder than Godot; Roblox keeps the majority of gross consumer spend before DevEx; 7.1 GiB RAM is tight when running Studio under Wine.
- **Godot limitations:** No free MMO server hosting; no free iOS publishing (needs macOS + \$99/yr Apple fee); no free Google Play publishing (\$25 fee); no built-in player discovery; building an MMORPG backend solo dramatically delays playable gameplay.

## Recommendation (Pending Developer Approval)

- **Primary Recommendation for ASCENDANT (₹0 Multiplayer Anime RPG): Roblox (`Luau` + `Rojo` + `Git`)**
  - **Why:** It is the only option here that keeps server hosting, cross-platform mobile/desktop/console distribution, accounts, persistence, payments, and player discovery at **₹0** for a solo developer. Your backend strengths transfer directly to server-authoritative Luau services, DataStore schema versioning, and anti-exploit validation.
  - **Linux mitigation:** Keep 95% of code/config in native Linux (`nvim`/`agy` + `Rojo` + `Selene` + `StyLua` + `Git`), and use **Vinegar** (not generic Proton) for Studio scene/asset assembly when ready.
- **Alternative if You Prioritise Native Linux + Full Ownership Over MMORPG Scale: Godot 4 (`Compatibility` renderer)**
  - Choose Godot only if you are willing to pivot Phase 4+ from a public ₹0-hosted MMORPG to small-scale peer-hosted co-op / singleplayer or pay for VPS hosting and store developer accounts later.

**Status:** **Approved by developer — Roblox (`Luau` + `Rojo` + `Git`)** on 2026-12-20. Linux primary development (`Zed` + `Rojo`), dual-boot Windows Roblox Studio testing.
