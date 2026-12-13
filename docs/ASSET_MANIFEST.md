# Asset Manifest

Add one row per asset. Record the source URL or generation tool, the license or usage terms, and where the asset will appear. For reused assets, add credit details to [Attributions](../licenses/ATTRIBUTIONS.md).

| Filename / relative path | Source | License / usage terms | Intended usage | Approval status |
| --- | --- | --- | --- | --- |
| `production/generated_videos/opening_2026/01_chandrapur_establishing.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 01 | Used in edit |
| `production/generated_videos/opening_2026/02_traffic_congestion.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 02 | Used in edit |
| `production/generated_videos/opening_2026/03_drainage_failure.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 03 | Used in edit |
| `production/generated_videos/opening_2026/04_water_and_waste.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 04 | Used in edit |
| `production/generated_videos/opening_2026/05_public_insecurity.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 05 | Used in edit |
| `production/generated_videos/opening_2026/06_political_unrest.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 06 | Used in edit |
| `production/generated_videos/opening_2026/07_historical_records.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 07 | Used in edit |
| `production/generated_videos/opening_2026/08_chronicle_discovery.mp4` | Existing AI-generated clip, generator unverified | Requires verification | 2026 opening, shot 08 | Used in edit |
| `production/generated_videos/time_travel/09_time_distortion.mp4` | Existing AI-generated clip, generator unverified | Requires verification | Time travel, shot 09 | Used in edit |
| `production/generated_videos/time_travel/10_historical_reconstruction.mp4` | Existing AI-generated clip, generator unverified | Requires verification | Time travel, shot 10 | Used in edit |
| `production/chronicle_voice/opening_identified.wav` | Windows Microsoft Zira Desktop TTS | Redistribution terms require verification | Temporary CHRONICLE voice | Temporary |
| `production/chronicle_voice/reconstruction_initiated.wav` | Windows Microsoft Zira Desktop TTS | Redistribution terms require verification | Temporary CHRONICLE voice | Temporary |
| `production/chronicle_voice/temporal_destination.wav` | Windows Microsoft Zira Desktop TTS | Redistribution terms require verification | Temporary CHRONICLE voice | Temporary |

## Phase 1A runtime assets

| Runtime asset | Source | License / usage terms | Intended usage | Approval status |
| --- | --- | --- | --- | --- |
| `game/scenes/phase1/room_2026.tscn` geometry and embedded materials | Original project geometry and procedural plaster | Project-authored | Editable room, furniture and dressing | In use, visual refinement pending |
| `game/scenes/objects/door.tscn` | Original project geometry and materials | Project-authored | Hinged entrance door | In use |
| Dedicated room sound | No project-cleared room loop selected | Pending | `RoomAmbience` runtime audio player | Pending |

## Phase 1B runtime assets

| Asset | Source | License / usage | Use |
| --- | --- | --- | --- |
| `room_2026_furniture.glb` | Project-authored Blender geometry | Project-authored | Single bed, mattress, bedding, CRT and stand, almirah, desk, chair, fan, curtain, lamp and props |
| `plaster_*`, `floor_*`, `timber_*`, `cloth_*`, `metal_*` | Original generated 1K albedo, normal and roughness maps | Project-authored | Plaster, worn tile, wood, fabric and steel |
| `ward04_plan.jpg` | Original fictional drawing | Project-authored | Municipal drainage sheet |
| `chandrapur_window.jpg` | Crop from `01_chandrapur_establishing.mp4` | Inherits source terms, verification required | Rainy exterior backdrop |
| `monsoon.wav`, `fan_motor.wav`, `crt_hiss.wav`, `door_creak.wav` | Original synthesized audio | Project-authored | Spatial ambience and door interaction |

## Phase 1C runtime media

| Asset | Source | License / usage | Use |
| --- | --- | --- | --- |
| `game/assets/cinematics/opening_2026_final.ogv`, `time_travel_final.ogv` | Byte-identical copies of existing production exports | Inherits master source terms, verification pending | Fullscreen story cinematics |
| `chandrapur_news.ogv` | Generated opening shots 02–06 recut with original fictional graphics | Inherits original shot terms, verification pending | 2026 CRT broadcast |
| `chandrapur_news.wav` | Existing shot audio and temporary Microsoft Zira Desktop voice | Source and voice redistribution terms require verification | Spatial CRT speaker |
| `appointment_1996.png`, `calendar_1996.png`, `clock.png` | Original project art | Project-authored | 1996 room dressing |
| `morning.wav`, `terminal.wav`, `step_*.wav` | Original synthesized effects | Project-authored | Morning birds and bicycle bell, CHRONICLE hum and footsteps |

## Phase 1D — 11 December 2026

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| game/assets/phase1d/room_2026_polished.glb | Original Blender geometry, revised from Phase 1B; no external model imported | Active shared furniture; packed Blender source retained |
| phase1d/plaster_*, floor_*, timber_*, metal_* | Original generated 2K maps, project-authored | Active material upgrades; original 1K maps preserved |
| archive_notice.jpg, newspaper.jpg, file_cover.jpg, ward04_detailed.jpg | Original fictional project document art | Archive/municipal storytelling; in use |
| phase1d/bedding_movement.wav | Original synthesized effect, project-authored | Quiet wake-up cloth and bed sound; in use |
| scripts/morning_facade.gd | Original project geometry/material composition | Non-playable neighbouring facade through the 1996 window |
| assets/cinematics/*_1080p.ogv | Derivative exports from unchanged MP4 masters | High preset; inherited source rights require verification |
| docs/phase_1d/ screenshots and highlights | Actual game render captures; inherits game/media rights | Review evidence; silent captured-motion highlights |

No external scan, professional voice, clean authorized Gemini export or new stock recording was acquired. Original source-media and Microsoft TTS distribution terms remain unverified. Exact new-file inventory: phase_1d/asset_inventory.json.

## Phase 2A — Old Market environment assets

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| `game/assets/old_market/models/*.glb` (47 modular GLBs) | Extracted from `indian-bazaar-street-and-temple` starter scene (`https://cdn.3dassets.dev/assets/36582/v1/model.glb`), CC0 1.0 | Roads, pavements, drainage channel, 2-3 storey facades, tea stall, general stores, vegetable market, vehicles, utility poles, municipal office |
| `game/assets/old_market/textures/*.jpg` (15 1K PBR maps) | Poly Haven (`asphalt_02`, `beige_wall_001`, `blue_plaster_weathered`, `concrete_floor_02`, `brick_wall_001`), CC0 1.0 | Triplanar PBR asphalt, concrete, weathered plaster and brick materials |
| `third_party/opencity/` | GitHub `webgl-games/opencity`, MIT / CC0 | Reference study for future traffic, pedestrian and city systems (not imported into `game/`) |
| `docs/phase_2a/*.png` | Actual Forward+ gameplay captures | Phase 2A visual & collision validation |

## Phase 2B — Living city assets

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| `game/assets/characters/UAL1_Standard.glb` | Quaternius Universal Animation Library (via OpenCity), CC0 1.0 | 4 story NPCs, 6 workers, 10 pedestrians, 3 rickshaw drivers |
| `game/assets/old_market/signs/*.png` (7 signboards) | Project-authored Devanagari/English 1996 boards (`Nirmala UI` via DirectWrite) | Shopfronts, market, noticeboard, Municipal Office |
| `game/assets/old_market/audio/*.wav` (5 loops) | Original synthesized WAVs (`generate_phase2b_audio.py`) | Localized 3D spatial street & vehicle audio |
| `docs/phase_2b/*.png` (9 captures) | Actual Forward+ gameplay captures | Phase 2B living-city validation |

## Phase 3A — Investigation document & evidence visuals

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| `game/assets/phase3a/docs/*.png` (5 cards) | Project-authored 1996 municipal documents/records (`generate_phase3a_docs.ps1`) | Document examination & Investigation Journal thumbnails |
| `docs/phase_3a/*.png` (4 captures) | Actual Forward+ gameplay captures | Phase 3A interaction, inspection & journal validation |
| `docs/phase_3b/*.png` (6 captures) | Actual Forward+ gameplay captures | Phase 3B full mission, confrontation & decision validation |

## Experience Upgrade A — World map & expansion captures

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| `game/assets/phase4/ward04_map.png` | Project-authored coordinate-accurate 1996 Ward 04 map (`generate_world_map.py`) | In-game `JournalUI` map & Municipal Office wall map |
| `docs/world_design/expanded_old_market_map.png` | Project-authored top-down design map | World design documentation |
| `docs/world_design/screenshots/*.png` (8 captures) | Actual Forward+ gameplay captures | Experience Upgrade A validation |

## Experience Upgrade B — Temporary NPC voice clips & captures

| Asset | Source and terms | Usage and status |
| --- | --- | --- |
| `game/assets/phase4b/voices/*.wav` (11 clips) | Windows SAPI TTS (`Microsoft Heera - English (India)`, `Microsoft Ravi - English (India)`, `Microsoft David`), generated via `production/editing_project/generate_phase4b_voices.ps1`; redistribution terms require verification | **Temporary** spatial 3D NPC greetings & key replies until live OpenVINO / cleared voice recordings |
| `docs/phase_4b/*.png` (5 captures) | Actual Forward+ gameplay captures | Experience Upgrade B interaction, voice & journal validation |

## Cinematic frontend overhaul assets

| Asset | Origin | Use |
| --- | --- | --- |
| fatima.glb, bhalerao.glb, nair.glb, arjun.glb | Original project Blender geometry generated by build_ward04_heads.py | Story heads mounted on existing CC0 UAL1 rigs |
| Story clothes, pipe rims, gauge drawing, office furnishings, vehicle lenses and 2026 water visuals | Original geometry and drawing code | Runtime presentation |
| auto_rickshaw.glb, Old Market architecture and PBR textures | Existing CC0 Indian Bazaar and Poly Haven assets recorded above | Refinished surfaces and reused geometry |
| phase4b/voices/*.wav | Existing temporary Windows TTS | Voice for associated scripted mock lines |


## Final game quality assets

| Asset | Source | Intended use and status |
| --- | --- | --- |
| kirana_shop.glb, kirana_door.glb, records_cabinet.glb, records_drawer.glb | Project Blender generator using recorded CC0 texture inputs and project teak | Imported, shop interior and evidence cabinet |
| drain_grate.glb, valve_handwheel.glb, inspection_spanner.glb, caliper_beam.glb, caliper_slide.glb | Project Blender generator | Imported and wired to physical interactions |
| chandrapur_rickshaw.glb | Project Blender generator | Imported, three moving vehicles |
| teak_albedo.jpg | Original ImageGen colour map generated for the project | Used in authored GLBs, verify applicable generation terms before distribution |
| drawer_roll.wav, latch.wav, metal_lift.wav, step_stone.wav, step_wood.wav | Project Python synthesis using no third-party samples | Imported spatial fixture and movement cues |
| ward04_story_body.gd geometry | Original skinned geometry using the recorded CC0 Quaternius rig | Four story character meshes, uses existing temporary voice assets |
