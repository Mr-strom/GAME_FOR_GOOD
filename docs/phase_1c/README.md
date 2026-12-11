# Phase 1C playable introduction

Open `game/project.godot` in Godot 4.7.2 and press F5. Use WASD and mouse-look in both bedrooms, and E at each door. Select **REBUILD CHANDRAPUR** with the mouse or E. Both story videos advance on their natural endings.

| View | Capture |
| --- | --- |
| 2026 wake-up | [01_2026_wake.png](01_2026_wake.png) |
| 2026 CRT | [02b_broadcast_close.png](02b_broadcast_close.png) |
| 2026 exit | [03_2026_door.png](03_2026_door.png) |
| Opening cinematic | [04_opening_cinematic.png](04_opening_cinematic.png) |
| CHRONICLE | [05_chronicle.png](05_chronicle.png) |
| Time-travel cinematic | [06_time_travel.png](06_time_travel.png) |
| 1996 wake-up | [07_1996_wake.png](07_1996_wake.png) |
| 1996 objective | [08_1996_bedside.png](08_1996_bedside.png) |
| 1996 appointment letter | [09_1996_desk.png](09_1996_desk.png) |
| Phase 1 boundary | [10_old_market_boundary.png](10_old_market_boundary.png) |

The television edit can be rebuilt by running `python production/television_news/render_news.py` with FFmpeg on PATH. The newsreader is temporary Microsoft Zira Desktop English. The runtime video and speaker track both run for 34 seconds. The original cinematics are preserved and the runtime OGV copies were hash-verified.

## Verification

A rendered run from the configured F5 entry point exercised the entire introduction on Godot 4.7.2 Forward+ and Radeon RX 6700S. It confirmed live CRT playback, its natural 34-second loop with the spatial speaker, 2026 door controls, removal of the room and CRT audio before playback, the 16:9 player, both natural video endings, mouse activation of CHRONICLE, the 1996 wake-up, bed and wall collisions in both rooms, and a single Old Market completion event. A separate input test verified E at CHRONICLE.

The 1920 × 1080 uncapped movement sample with the television playing covered 750 frames over 1.77 s, about 425 FPS with a 2.78 ms 95th-percentile frame time. This is a short room-only measurement, not an Intel-platform result.

[Gameplay highlights](intro_highlights.mp4) are a silent viewport capture with long cinematic waits cut out. There is no skip control in the game itself.
