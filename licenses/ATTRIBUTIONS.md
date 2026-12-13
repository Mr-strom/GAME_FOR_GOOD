# Attributions

Record reused assets here, including stock footage, music, sound effects, textures, and models. Keep required credit wording with the entry and note modifications where relevant.

| Asset filename | Creator | Source URL | License / terms | Required credit | Modifications |
| --- | --- | --- | --- | --- | --- |

## Phase 1D asset provenance

New Blender geometry, procedural 2K maps, fictional document artwork, interface vector drawing and bedding sound were created for this project. They contain no downloaded model collections or copied commercial-game assets.

The upgraded runtime OGVs derive from existing project MP4 masters. Original AI generation terms, provider and permitted distribution rights require verification by the project owner. Existing provenance/branding remains intact; no clean source export was supplied or discovered.

Microsoft Zira narration remains temporary. No claim of redistribution permission is made; verify the voice terms before public release. The existing rainy exterior backdrop inherits the establishing footage's terms.

No new third-party asset license is asserted. A Poly Haven download attempt failed at DNS resolution; no external asset was imported.

## Phase 2A — Old Market assets (11 December 2026)

| Asset / Pack | Source URL | License | Attribution Required | Usage & Modifications |
| --- | --- | --- | --- | --- |
| Indian Bazaar Street and Temple (47 extracted modular GLBs from starter scene) | https://3dassets.dev/packs/indian-bazaar-street-and-temple (`https://cdn.3dassets.dev/assets/36582/v1/model.glb`) | CC0 1.0 Universal | No | Split into modular GLBs in `game/assets/old_market/models/` via Blender; surface materials upgraded in Godot. |
| Poly Haven 1K PBR Texture Sets (`asphalt_02`, `beige_wall_001`, `blue_plaster_weathered`, `concrete_floor_02`, `brick_wall_001`) | https://polyhaven.com/ | CC0 1.0 Universal | No | Stored in `game/assets/old_market/textures/` and applied via triplanar `StandardMaterial3D` in `old_market_materials.gd`. |
| OpenCity (reference only) | https://github.com/webgl-games/opencity | MIT (code) / CC0 (assets) | Yes if code/assets reused | Cloned into `third_party/opencity/` for architectural study of traffic/pedestrian/city systems; not directly shipped in `game/`. |
| Quaternius Universal Animation Library (`UAL1_Standard.glb`) | Quaternius (via OpenCity `assets/characters/`, `LICENSE-Quaternius-UAL.txt`) | CC0 1.0 Universal | No (credit appreciated) | Copied to `game/assets/characters/UAL1_Standard.glb`; used for all Phase 2B NPCs, pedestrians, workers, and drivers. |

## Experience Upgrade B — Temporary Local TTS Voice Clips (13 December 2026)

Eleven temporary WAV clips (`game/assets/phase4b/voices/*.wav`) were synthesized locally via Windows SAPI (`Microsoft Heera - English (India)`, `Microsoft Ravi - English (India)`, `Microsoft David`) using `production/editing_project/generate_phase4b_voices.ps1`. Like the earlier Microsoft Zira narration, these recordings are **temporary** development assets; no claim of public redistribution permission is made, and they must be cleared or replaced before public release.

## Cinematic frontend overhaul

The four head meshes, woven torso geometry and new scenery details were authored for this project. The head mounts reuse the existing Quaternius CC0 skeleton and body, and the rickshaw still uses the credited CC0 Indian Bazaar asset. No MakeHuman or other new external mesh was redistributed. The temporary Windows voices retain the existing clearance requirement.


## Final game quality pass

The ten new GLBs and project-generated foley use the generators in production/editing_project. The geometry incorporates previously credited CC0 Poly Haven texture inputs where indicated by the build script. The new story bodies use the previously credited CC0 Quaternius rig. The teak colour map was created for this project with ImageGen. Confirm applicable generation terms before distributing the map. Existing cinematic provenance and temporary Windows voice clearance requirements continue to apply.
