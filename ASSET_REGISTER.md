# Asset Register

Legal, zero-budget asset candidates evaluated in Phase 0. **No assets have been downloaded or imported yet.** Every candidate must have its exact pack page, creator, and licence verified before import.

## Licensing Rules (Blueprint Part X)

- **Zero AI-generated 3D models** as the default pipeline.
- **No ripping** from games, videos, or websites.
- **Roblox Creator Store assets** are restricted to the Roblox platform only; never extract them for external engines.
- **OpenGameArt** mixes `CC0`, `CC-BY`, and `CC-BY-SA`; check individual asset pages before use (`CC-BY-SA` requires share-alike compliance).

## Candidate Asset Inventory (Phase 0 Research)

### 1. Godot / Engine-Agnostic CC0 Libraries (`.glb` / `.fbx` / `.png` / `.ogg`)

| Name | Source URL | Creator | Licence | Commercial Use | Attribution | Modifications | Intended Use | Technical Compatibility | Performance Concerns |
|---|---|---|---|---|---|---|---|---|---|
| **Kenney — Castle Kit, Nature Kit, Animated Characters** | `https://kenney.nl/assets` | Kenney | CC0 1.0 | Yes | Not required | Allowed | Modular outpost walls, trees/rocks, placeholder rigs | OBJ, FBX, glTF; native Godot & Studio MeshPart import | Low poly; watch material slots on combined kits |
| **Kenney — Fantasy UI Borders & UI Pack** | `https://kenney.nl/assets` | Kenney | CC0 1.0 | Yes | Not required | Allowed | 9-slice dialogue/HUD frames, icons, input prompts | PNG/SVG sprites; works in both engines | Keep UI atlased to minimise draw calls |
| **Kenney — RPG Audio** | `https://kenney.nl/assets` | Kenney | CC0 1.0 | Yes | Not required | Allowed | UI clicks, footsteps, weapon impacts | OGG/WAV; universal | Compress/stream long audio on mobile |
| **Quaternius — Medieval Village & Fantasy Props MegaKits** | `https://quaternius.com` | Quaternius | CC0 | Yes | Not required | Allowed | Phase 1 settlement buildings, stalls, crates, weapons | Grid-snapping modular FBX/glTF | Low poly; merge static props or use MultiMesh/streaming |
| **Quaternius — Stylized Nature MegaKit** | `https://quaternius.com` | Quaternius | CC0 | Yes | Not required | Allowed | Ghibli-inspired trees, bushes, rocks, flowers | FBX/glTF; fits anime fantasy palette | Alpha-cutout foliage overdraw on Potato mobile; keep sparse |
| **Quaternius — Characters (Fantasy Races) & Bestiary** | `https://quaternius.com` | Quaternius | CC0 | Yes | Not required | Allowed | Temporary hero/enemy humanoid rigs | Humanoid rig, retargetable | Low-poly aesthetic (not true anime face/hair) |
| **Quaternius — Universal Animation Library (1 & 2)** | `https://quaternius.com` | Quaternius | CC0 | Yes | Not required | Allowed | Idle, 8-way locomotion, melee combat animations | Humanoid rig compatible with Godot & Roblox R15/retarget | Trim unused animation tracks to save RAM |
| **KayKit — Character Pack: Adventurers, Dungeon, Forest Nature** | `https://kaylousberg.itch.io` | Kay Lousberg | CC0 (free tier) | Yes | Not required | Allowed | Stylized low-poly heroes, dungeons, nature props | Clean glTF/FBX, shared palette texture | Blocky/toy proportions; temporary until anime rig |
| **Poly Haven — PBR Textures & HDRIs** | `https://polyhaven.com` | Poly Haven | CC0 | Yes | Not required | Allowed | Skyboxes (HDRIs) & subtle ground/stone base textures | EXR/HDR, PNG/JPG textures | **Never import 4K/8K textures raw**; downscale to 256–512px for stylised mobile |
| **Godot Asset Library — VRM Importer & MToon Shader (ID 3297)** | `https://godotengine.org/asset-library/asset/3297` | V-Sekai contributors | MIT | Yes | Preserve MIT notice | Allowed | True anime cel-shading & `.vrm` character loading (Godot only) | Godot 4 plugin | MToon outline pass adds geometry cost; disable outline on Potato |
| **Godot Asset Library — Flexible Toon Shader (ID 1792)** | `https://godotengine.org/asset-library/asset/1792` | CaptainProton42 | MIT | Yes | Preserve MIT notice | Allowed | Stepped cel lighting + rim light (Godot only) | Godot 4 shader | Test fallback on `gl_compatibility` mobile GPUs |
| **Godot Asset Library — Third Person Controller (ID 2466 / 3133)** | `https://godotengine.org/asset-library/asset/2466` | Jeh3no / waffleawt | MIT | Yes | Preserve MIT notice | Allowed | Reference camera/movement prototype only (Godot only) | Godot 4 scripts | Inspect before use; avoid bloated template dependencies |

### 2. Roblox Creator Store Candidates (Roblox Platform Exclusive)

| Name | Source URL | Creator | Licence | Commercial Use | Attribution | Modifications | Intended Use | Technical Compatibility | Performance Concerns |
|---|---|---|---|---|---|---|---|---|---|
| **Synty Nature Pack (Official Roblox Release)** | `https://create.roblox.com` (Toolbox -> `@Roblox`) | Synty Studios / Roblox | Roblox Creator Store / Terms of Use | Within Roblox experiences only | Per Roblox terms | Allowed in Roblox | Phase 1 outdoor trees, rocks, terrain props | Native Roblox `MeshPart` | Audit triangle count & texture resolution for Potato mobile |
| **Synty Dungeon Packs (Cave, Castle Interiors, Goblin Camp)** | `https://create.roblox.com` (Toolbox -> `@Roblox`) | Synty Studios / Roblox | Roblox Creator Store / Terms of Use | Within Roblox experiences only | Per Roblox terms | Allowed in Roblox | Outpost ruins, stonework, props | Native Roblox `MeshPart` | Use `CollisionFidelity = Box/Hull` on props to cut physics cost |

## Identified Asset Gaps & Greybox Policy

1. **Anime-Proportioned Hero Character (High Gap):** Free CC0 kits (Quaternius, KayKit, Kenney) are low-poly/stylised rather than true anime proportions.
   - *Temporary Phase 1 Plan:* Use **Quaternius Universal Base/Fantasy Character** (CC0) or a **clean primitive greybox rig** (clearly marked `[TEMP_GREYBOX]`) to validate movement, camera, and hitboxes first. Replace later with custom/VRoid-made original anime character once core combat feels good.
2. **Anime Spell VFX (Runes, Slash Crescents):** Few cohesive free CC0 packs exist.
   - *Temporary Phase 1 Plan:* Build clean geometric slash arcs (simple curved ribbon/crescent mesh or decal + tintable sprite emitter) rather than downloading unverified marketplace VFX packs.
3. **OpenGameArt Audio/Icons:** Deferred until specific SFX/icons are needed; each chosen entry must be logged here with its exact item URL and licence before import.
