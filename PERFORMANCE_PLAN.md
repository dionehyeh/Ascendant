# Performance Plan

Baseline strategy to keep ASCENDANT playable on budget Android phones and integrated-graphics laptops while scaling cleanly to desktops. **No performance target is claimed as achieved until measured on real hardware.**

## Frame Rate & Resource Targets

- **Baseline Target:** 60 FPS on midrange desktop, integrated-graphics PC (at Potato/Balanced), and midrange Android.
- **Fallback Target:** Stable 30 FPS on entry-level Android without thermal throttling spikes or sudden frame drops.
- **Budget Discipline:** Measure before optimising; avoid heavy post-processing, unbatched particles, and high-poly un-LODed props.

## Target Hardware Test Tiers

| Tier | Representative Hardware | Expected Profile | Target FPS |
|---|---|---|---|
| **1. Entry-Level Android** | Low-end Mali/Adreno SoC, 3–4 GB RAM | Potato | Stable 30 FPS |
| **2. Budget/Midrange Android** | Midrange Snapdragon/Dimensity, 6–8 GB RAM | Potato / Balanced | 60 FPS (or locked 30 FPS fallback) |
| **3. Integrated-Graphics PC** | Laptop iGPU (e.g. Radeon Vega iGPU on this Ryzen 5 5500H) | Potato / Balanced | 60 FPS |
| **4. Midrange Desktop/Laptop** | Entry discrete GPU (e.g. RTX 2050 4 GB VRAM on this laptop) | High | 60+ FPS |
| **5. High-End Desktop** | Modern mid-high discrete GPU, 16+ GB RAM | Ultra | 60–120+ FPS |

*Note:* This Linux laptop uniquely provides **both Tier 3 (AMD Radeon Vega iGPU)** and **Tier 4 (NVIDIA RTX 2050 4 GB)** locally for desktop testing once the engine is selected.

## Metrics & Measurement Method

| Metric | How to Measure | Red Flag Threshold |
|---|---|---|
| **Frame Time (ms)** | Engine profiler / microprofiler (`< 16.6ms` for 60 FPS, `< 33.3ms` for 30 FPS) | 99th-percentile spike `> 33ms` during spell cast |
| **FPS** | Built-in frame counter over 60s combat & camera pan | Sustained drop below tier target |
| **Memory (RAM / VRAM)** | Engine memory monitor + OS `nvidia-smi` / Android profiler | Unbounded growth over 10-minute session (leak) |
| **Loading Time** | Cold launch to playable outpost stopwatch | `> 10s` for single Phase 1 slice |
| **Network Performance** | Ping, packet rate (Hz), KB/s sent/received (Phase 4+) | `> 15 KB/s` idle per client or state rubberbanding |
| **Thermal Behaviour** | 15-minute continuous mobile playtest watching clock throttling | Severe FPS collapse after 5–10 minutes |
| **Input Responsiveness** | Input-to-animation/action latency (frame count) | Delayed dodge response or dropped buffered attack |

## Four Quality Profiles (Technical Implementation)

1. **Potato:** Shadows off, render scale lowered if needed (`0.75x–0.85x`), decorative particles culled, minimal foliage, 0 post-processing, full combat telegraphs preserved.
2. **Balanced:** Low-res soft shadows, 50% secondary particles, medium draw distance, minimal colour correction.
3. **High:** Medium-high crisp shadows, 100% combat particles, full prop/foliage density, subtle bloom.
4. **Ultra:** Maximum view distance, enhanced lighting/shadows, secondary ambient particles (leaves/embers) within strict cap.
