# Combat Prototype Design (Phase 2 Plan)

Design specification for the first manual anime action-combat experiment. **Not yet implemented** (gated behind engine approval and Phase 1 movement/camera validation).

## Combat Design Goals

- Manual, movement-driven, third-person, visually readable.
- Low barrier to entry, high ceiling for skill expression (timing, positioning, dodge-counter).
- Zero repetitive farming or bloated skill trees in Phase 2.

## Core Prototype Scope (8 Required Elements)

| # | Element | Specification |
|---|---|---|
| 1 | **Basic Attack** | 3-step light sword combo (fast horizontal -> diagonal -> lunging finisher) with forward step and clean recovery. |
| 2 | **Directional Movement** | Camera-relative locomotion + sprint; attacks orient toward movement or soft-locked target. |
| 3 | **Dodge / Reposition** | Directional dash/roll with brief invulnerability window (i-frames) and stamina/cooldown gate; cancels light-attack recovery. |
| 4 | **One Core Ability** | **Astral Wave** — 0.2s rune windup, sends mid-range crescent slash wave; pierces/staggers exposed enemy; 6s cooldown. |
| 5 | **Enemy Attack Telegraph** | Training Warden dummy/construct shows a clear **0.75s crimson-amber ground zone + overhead pose** before swinging. |
| 6 | **Counterattack Opening** | After enemy misses or completes its telegraphed slam, it enters a **1.4s staggered/exposed window** (distinct glow/kneel) taking bonus stagger/damage from Astral Wave or heavy finisher. |
| 7 | **Readable Impact Feedback** | Brief hit-flash on target, 40–60ms hitstop (local feel), directional spark burst, crisp audio impact, floating single hit indicator (no spam). |
| 8 | **Ability Information Panel** | Toggleable info card explaining Astral Wave: purpose, range (12m), width (3m), cooldown (6s), cost, stagger synergy, and limitation (slow windup leaves player exposed if used mid-swing). |

## Minimal Combat Loop

```text
[Idle / Move] --(Attack)--> [3-Hit Light Combo] --(Hit)--> [Impact Feedback]
      |                               ^
   (Dodge)                            | (Counter Window)
      v                               |
[Dash w/ i-frames] ---------> [Avoid Enemy 0.75s Telegraph] --> [Punish 1.4s Exposed Opening w/ Astral Wave]
```

## Control Mapping (Phase 2 Target)

| Action | PC (Keyboard + Mouse) | Mobile (Touch) | Controller (Gamepad) |
|---|---|---|---|
| Move | `W A S D` | Left virtual thumbstick | Left stick |
| Camera | Mouse move | Drag right half of screen | Right stick |
| Basic Attack | `Left Click` | Large primary Attack button (bottom-right) | `X` / `Square` |
| Dodge / Dash | `Space` or `Left Shift` | Dodge button next to Attack | `B` / `Circle` |
| Ability (Astral Wave) | `Q` or `1` | Ability button w/ cooldown sweep | `RB` / `R1` |
| Soft Target Lock | `Middle Click` or `Tab` | Optional Lock toggle button | `R3` (Right stick click) |
| Ability Info | `H` or HUD `?` button | Tap `?` icon on Ability button | `Select` / `View` |
