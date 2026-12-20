# Art Direction — Visual Identity & Phase 1 Prototype Spec

## Visual Identity (Blueprint Part IX)

- **Style:** Stylised anime fantasy 3D. **Not photorealistic.**
- **Core Rule:** Must read cleanly on **Potato** settings without relying on bloom, heavy DOF, or expensive post-processing.
- **Color & Contrast:** High-value separation between playable ground, interactive props, character silhouette, and combat telegraphs.

## Phase 1 Visual Prototype Slice

Goal: Validate anime fantasy mood, third-person feel, 1 readable spell, and 4 graphics tiers in **one small outdoor clearing + watchpost/shrine ruin** (approx. 80m × 80m playable bounds — no sprawling map).

### Environment Composition (First Settlement / Outskirts)

- **Zone:** *Verdant Outpost Clearing* — sunlit grassy plateau, stone archway/ruin shrine, wooden outpost signpost, scattered stylized boulders and wind-sway trees, distant low-detail boundary hills.
- **Palette:**
  - Terrain & foliage: warm emerald & sage greens (`#4B8F56`, `#74B86E`).
  - Stone & ruins: cool slate grey with warm moss accents (`#7A828E`).
  - Wood & roofs: warm cedar/ochre (`#8C583A`, `#C98A4B`).
  - Interactive / mana accents: luminous cyan-blue (`#38D4FF`) vs enemy telegraph crimson-amber (`#FF4D38`).

### Lighting & Atmosphere

- Crisp directional sunlight (~45° elevation) for readable ground shadows and character form.
- Soft sky ambient fill (cool sky blue shadows, warm sunlit highlights) so shadow sides stay readable without crushing contrast.
- Light atmospheric distance fog tinted to horizon sky to give depth cheaply on mobile GPUs.

### Character, Camera & Spell Presentation

- **Playable Character:** Single stylised adventurer placeholder from verified library (humanoid rig, clear silhouette, weapon in hand). No AI-generated 3D mesh.
- **Third-Person Camera:** Over-shoulder / slightly offset follow camera with smooth spring damping, collision prevention against walls/ground, mouse/right-stick orbit + touch drag on mobile, and soft target-lock framing option.
- **Sample Magical Ability — *Aether Slash / Astral Wave*:**
  - Windup (0.2s): bright cyan rune ring + blade glow (visible even with particles off).
  - Active (0.25s): crisp crescent arc mesh/trail travelling forward with clear ground footprint.
  - Impact: brief hit-flash, directional spark burst (scaled by graphics profile), crisp chime/whoosh SFX.
- **UI Readability:** Minimal HUD (HP/Resource bars, Dodge + 1 Ability icon with cooldown sweep, toggleable Ability Info tooltip explaining range, cooldown, and effect).

## Four Graphics Profiles (Visual Rules)

| Profile | Shadows | Particles | Foliage & Props | Post-Processing | Combat Clarity Guarantee |
|---|---|---|---|---|---|
| **Potato** | Off / blob shadow | Essential hit/telegraph emitters only (≤25% count) | Minimal rocks/trees; low draw distance | None | Ground telegraph rings, cast glows, and spell silhouettes remain 100% visible |
| **Balanced** | Soft low-res shadows | Moderate trails & ambient motes (50%) | Standard props & trees; medium distance | Minimal color grading | Same combat readability + subtle trail polish |
| **High** | Crisp shadows | Full combat sparks & atmospheric motes (100%) | Full prop density + grass patches | Subtle bloom on emissives | Enhanced atmosphere without obscuring telegraphs |
| **Ultra** | High-res far shadows | Rich secondary embers/leaves | Maximum view distance & detail props | Soft bloom + sun shafts | Visual spectacle capped to never blind player |
