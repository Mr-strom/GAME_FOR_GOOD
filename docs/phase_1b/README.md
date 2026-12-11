# Phase 1B visual review

- [Before and after](before_after.jpg)
- [Lying down](01_lying_down.png)
- [Sitting up](02_sitting_up.png)
- [Television](03_television.png)
- [Archivist desk](04_archivist_desk.png)
- [Rainy window](05_rainy_window.png)
- [Entrance door](06_entrance_door.png)
- [Room overview](07_room_overview.png)
- [Door walkthrough, 5.6 seconds, silent capture](gameplay_door.mp4)

Godot 4.7.2 Forward+ ran at 1920 × 1080 on an AMD Radeon RX 6700S. The uncapped 2.5-second stationary room sample averaged 340 FPS over 856 frames. The 95th-percentile frame time was 3.33 ms. Recording was off during sampling.

Scripted input verified wake-up locking, grounded handoff, mouse-look, walking, bed and wall collision, near/far and look-away prompts, E interaction, hinge motion, black fade and a single completion event after repeated input. The editor reported a settings-save warning.

## Optional scan upgrades

The download host did not resolve from the workspace, so the delivered room uses original assets. For a scan-based pass, download 2K JPG Diffuse, Normal (GL) and Rough maps from [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall), [Concrete Floor Worn 001](https://polyhaven.com/a/concrete_floor_worn_001), or [Wood Cabinet Worn Long](https://polyhaven.com/a/wood_cabinet_worn_long). The timber item is a surface texture. Poly Haven lists its assets under [CC0](https://polyhaven.com/license). [Painted Wooden Chair 01](https://polyhaven.com/a/painted_wooden_chair_01) is an optional mesh trial. Select its 2K glTF package and fit the mesh to the existing chair footprint. The delivered room runs without these downloads.
