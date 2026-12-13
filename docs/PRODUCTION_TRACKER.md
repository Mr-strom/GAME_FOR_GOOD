# Production Tracker

## Cinematic images

Save the PNGs in the folders listed below, relative to the project root. The first approved Chandrapur image becomes the master visual reference. Keep its approved file in its shot folder and record its path here for reuse.

**Master visual reference:** Pending

| Filename | Folder | Status |
| --- | --- | --- |
| `01_chandrapur_establishing.png` | `production/cinematic_images/opening_2026/` | Pending |
| `02_traffic_congestion.png` | `production/cinematic_images/opening_2026/` | Pending |
| `03_drainage_failure.png` | `production/cinematic_images/opening_2026/` | Pending |
| `04_water_and_waste.png` | `production/cinematic_images/opening_2026/` | Pending |
| `05_public_insecurity.png` | `production/cinematic_images/opening_2026/` | Pending |
| `06_political_unrest.png` | `production/cinematic_images/opening_2026/` | Pending |
| `07_historical_records.png` | `production/cinematic_images/opening_2026/` | Pending |
| `08_chronicle_discovery.png` | `production/cinematic_images/opening_2026/` | Pending |
| `09_time_distortion.png` | `production/cinematic_images/time_travel/` | Pending |
| `10_historical_reconstruction.png` | `production/cinematic_images/time_travel/` | Pending |

## Video, voice, sound, and final edits

Add one row per clip, recording, or sound effect as it is planned. Mark an item complete only after its actual file exists. Record sources and usage rights in the [asset manifest](ASSET_MANIFEST.md).

| Type | Planned item | Folder | Filename | Status |
| --- | --- | --- | --- | --- |
| Generated video | Opening shots | `production/generated_videos/opening_2026/` | Shots 01–08, see source table below | Found and used |
| Generated video | Time-travel shots | `production/generated_videos/time_travel/` | Shots 09–10, see source table below | Found and used |
| Voice recording | Fictional TV news | `production/television_news/` | TBD | Pending |
| Voice recording | Protagonist narration | `production/narration/` | See narration script | Subtitle-only |
| Voice recording | CHRONICLE dialogue | `production/chronicle_voice/` | `opening_identified.wav` | Temporary synthetic voice, used |
| Voice recording | CHRONICLE dialogue | `production/chronicle_voice/` | `reconstruction_initiated.wav` | Temporary synthetic voice, used |
| Voice recording | CHRONICLE dialogue | `production/chronicle_voice/` | `temporal_destination.wav` | Temporary synthetic voice, used |
| Sound effect | Room and door audio | `production/sound_effects/` | TBD | Pending |
| Sound effect | Time-travel audio | `production/sound_effects/` | TBD | Pending |
| Final cinematic | 2026 opening | `production/final_cinematics/` | `opening_2026_final.mp4`, `opening_2026_final.ogv`, `opening_2026_subtitles.srt` | Rendered and verified, 56.5 s |
| Final cinematic | Time travel | `production/final_cinematics/` | `time_travel_final.mp4`, `time_travel_final.ogv`, `time_travel_subtitles.srt` | Rendered and verified, 15.0 s |

## Phase 1 edit

All ten expected source videos were found and used. Each source has H.264 video at 1280 × 720 and 24 fps with AAC audio. The sixth video shows the municipal complaints office. No PNGs or separate ambience, music, or protagonist voice recordings were present in the project at ingest.

| Source video | Sequence | Source in | Selected duration | Timeline in |
| --- | --- | --- | --- | --- |
| `01_chandrapur_establishing.mp4` | Opening | 1.0 s | 6.0 s | 1.0 s |
| `02_traffic_congestion.mp4` | Opening | 1.0 s | 6.0 s | 7.0 s |
| `03_drainage_failure.mp4` | Opening | 1.0 s | 6.0 s | 13.0 s |
| `04_water_and_waste.mp4` | Opening | 1.0 s | 6.0 s | 19.0 s |
| `05_public_insecurity.mp4` | Opening | 1.0 s | 5.0 s | 25.0 s |
| `06_political_unrest.mp4` | Opening | 1.0 s | 6.0 s | 30.0 s |
| `07_historical_records.mp4` | Opening | 1.0 s | 8.0 s | 36.0 s |
| `08_chronicle_discovery.mp4` | Opening | 0.0 s | 10.0 s | 44.0 s |
| `09_time_distortion.mp4` | Time travel | 1.0 s | 7.0 s | 0.0 s |
| `10_historical_reconstruction.mp4` | Time travel | 1.0 s | 7.0 s | 7.0 s |

The edit retains the source audio with overlap at cuts and adds a synthesized temporal rumble. CHRONICLE has three temporary synthetic recordings. The protagonist is subtitle-only. Exact lines and timestamps are in [narration_script.md](../production/editing_project/narration_script.md).

## Phase 1A — 2026 bedroom

The Godot bedroom, first-person wake-up, playable controls, and door handoff are implemented. The door fades to black and emits `opening_cinematic_requested`. The current endpoint displays a development confirmation. Existing cinematic masters remain in `production/final_cinematics/`.

Visual replacements still needed for the realism pass: cloth and bedding, television and cupboard detailing, chair and fan models, and higher fidelity plaster, timber, and floor materials. No dedicated bedroom reference images were found in the project reference folders. The screen mesh and RoomAmbience node are the integration points for video and audio.

QA: Forward+ runtime verified on Radeon RX 6700S with scripted movement, mouse input, bed collision, near/far/away door prompts, door opening, repeat interaction, and one fade-to-black completion signal. The regular main-scene command also loaded headlessly. Editor scan reported a settings save warning in the managed environment, with no project script errors on the final scan.

## Phase 1B — environment art and atmosphere

The playable 2026 bedroom now uses Blender-authored furniture, PBR surfaces, localized plaster weathering, cool rainy window light, a muted CRT, and a warm desk practical. The original room shell and gameplay scripts remain the foundation. Spatial audio includes original rain and thunder, fan, CRT hiss and door creak. Traffic, sirens, footsteps and television dialogue remain pending.

See the [Phase 1B review](phase_1b/README.md). The recovery copy is in `production/editing_project/phase_1a_checkpoint/`.

## Phase 1C production

The project entry point is now the continuous two-room introduction. The original cinematic masters were preserved and copied into the runtime directory. The fictional news loop uses five existing generated shots. The edit script, timeline, ASS graphics, spoken script and temporary Zira WAV are in `production/television_news/`. The runtime CRT has its own band-limited spatial WAV.

The 1996 room has the warmer inherited layout, 1996 appointment letter and calendar, analog clock, and original bird, bicycle bell and quiet morning ambience. The Old Market exit lands on a temporary boundary. Street vendors, distinct street traffic and sirens are pending. Cinematic skip was omitted for this prototype.

The uninterrupted rendered playthrough passed from both wake-ups through the single Old Market completion event. See [captures, hardware and movement performance](phase_1c/README.md).

## Phase 1D — playable polish pass

Shared bedroom upgrades include the revised Blender GLB, original 2K materials, painted lower walls, window dampness, bedding and archive props. Window/ambient lighting is rebalanced; High adds SSIL and 4x MSAA. The inherited 1996 room retains the architecture with warm clean surfaces, period dressing and one framed neighbouring facade.

The six-second wake-up has eyelids/blink and quiet cloth sound. Movement has firmer deceleration. CHRONICLE has a survey-themed presentation. Both cinematics support guarded hold-Space skipping.

Separate 1080p runtime OGVs exist with original branding. Production masters and previous 720p OGVs remain unchanged. Voice status is still temporary Zira / subtitle-only protagonist. No external stock assets were imported.

Rendered normal and skip-path checks reach Old Market. Screenshots, silent captured-motion highlights, benchmarks and limitations are in [Phase 1D review](phase_1d/README.md). This remains a custom modeled prototype, not a scanned or AAA-quality interior.

## Phase 2A — Old Market environment foundation

Built the ~96 m walkable 1996 Old Market district (`game/scenes/phase2/old_market.tscn`) connected to `old_market_requested` in `phase1_sequence.gd`. Includes protagonist's residence with safe exterior spawn, 2- and 3-storey Indian buildings, tea stall, general stores, vegetable market, open roadside drainage channel, small construction site, Chandrapur Municipal Office landmark, parked vehicles, utility poles, overhead cables, 7 `MissionMarkers`, and `IntegrationPoints`.

## Phase 2B — Living city & environment polish

Transformed Old Market into a populated, animated 1996 Chandrapur street:
- **Characters & NPCs**: 20 animated characters (`UAL1_Standard.glb`, CC0) — 4 story NPCs (`fatima_sheikh`, `bhalerao`, `chief_engineer_nair`, `arjun_rane`), 6 stationary workers/customers, and 10 pedestrians walking pavement & market loops (`npc_character.gd`, `npc_manager.gd`).
- **Authentic 1996 Signage & Storytelling**: 7 Devanagari/English hand-painted signboards (`महाराष्ट्र चहा दुकान`, `चंद्रपूर किराणा स्टोअर्स`, `जनता सायकल रिपेअरिंग`, `गणेश भाजी मंडई`, `एस.टी.डी. / आय.एस.डी. / पी.सी.ओ.`, `चंद्रपूर नगर परिषद — प्रभाग ०४`, `सूचना फलक — प्रभाग ०४`), blocked drain rubble, and warm Municipal Office records porch.
- **Traffic & Environmental Life**: 3 moving autorickshaws with seated `Driving` drivers following left-hand lanes (`old_market_traffic.gd`), tea-stall steam, rotating shop ceiling fans, swaying trees/bunting, scrolling drain water, circling birds (`old_market_env_anim.gd`), and `ReflectionProbe`.
- **Spatial Audio**: 5 original synthesized loops (`tea_stall.wav`, `market_crowd.wav`, `construction.wav`, `drain_water.wav`, `rickshaw_engine.wav`).
- **QA**: `game/tests/phase2b_validate.gd` passed on Radeon RX 6700S (Forward+, 1280×720 High preset): 20/20 NPCs animating, `ped_01` moved 2.05 m, `rickshaw_0` moved 6.17 m, 97.3 avg FPS, `npc_interaction_requested` verified, Phase 1 transition verified. Captures in `docs/phase_2b/`.

## Phase 3A — Physical interaction, investigation & evidence foundation

Implemented reusable investigation mechanics on branch `feature/phase-3a-investigation`:
- Raycast interaction (`interaction_controller.gd`, `interactable.gd`) supporting NPCs and physical interactables with wall occlusion.
- Conversation UI (`conversation_ui.gd`) with free-text input, Inspection UI (`inspection_ui.gd`), and Investigation Journal (`journal_ui.gd`, `J`/`Tab`).
- 5 inspectable 1996 evidence items (`evidence_catalog.gd`, `game/assets/phase3a/docs/*.png`) and replaceable `mock_backend_adapter.gd` (`docs/BACKEND_INTEGRATION_CONTRACT.md`).
- **QA**: `game/tests/phase3a_validate.gd` passed (`exit 0`) in Forward+ with 4 captures in `docs/phase_3a/`.

## Phase 3B — Complete interconnected investigation missions

Implemented on branch `feature/phase-3b-missions`:
- 3 interconnected missions (`mission_1_voices_of_old_market`, `mission_2_beneath_the_surface`, `mission_3_price_of_progress`) with order-independent evidence discovery in `mock_backend_adapter.gd`.
- Evidence presentation (`present_evidence_to_npc`) and suggested questions in `conversation_ui.gd`, field-vs-blueprint comparison (`300 mm` vs `450 mm`) in `inspection_ui.gd`, and `decision_ui.gd` with 4 Ward 04 rulings.
- **QA**: `game/tests/phase3b_validate.gd` passed (`exit 0`) for both normal and alternative out-of-order discovery paths; 6 captures in `docs/phase_3b/`.

## Phase 3C — Runtime debugging & stabilization

Stabilized input, raycast collision, and modal focus on `feature/phase-3c-stabilization`:
- Fixed `event.echo()` → `event.is_echo()` in `old_market_scene.gd`, Municipal porch collider occlusion in `old_market_district.gd`, and first-press `Esc`/`J` modal closing in `conversation_ui.gd`, `inspection_ui.gd`, `journal_ui.gd`, and `decision_ui.gd`.
- **QA**: `game/tests/phase3c_regression.gd` passed (`exit 0`, zero script errors) via `Input.parse_input_event()` across Phase 1 → Old Market → Missions 1–3 → `halt_and_audit`.

## Stable Foundation V1 (`v0.4.0-stable`)

Integrated Phases 1A–3C onto `main` as the shared baseline for parallel Backend (Python/OpenVINO) and Game Experience development. Added [EXPERIENCE_IMPROVEMENT_ROADMAP.md](EXPERIENCE_IMPROVEMENT_ROADMAP.md) capturing the project owner's playtesting feedback and next-track priorities.

## Experience Upgrade A — World expansion & level design

Expanded Old Market on branch `feature/experience-upgrade-a-world` (84 m × 108 m walkable footprint, `X = -38..+46, Z = -46..+62`) in `old_market_expansion.gd`:
- Added Shanti Nagar Residential Courtyard, Public Water Supply (Jal Kendra), accessible Municipal Office interior (Reception, Records, Engineer's Office), Expanded Culvert Yard, and Karigar Galli + Cycle Workshop + Neem Chowk.
- Added 6 ambient NPCs (26/26 animating), 6 new `MissionMarkers`, `Ward 04 Map` in `JournalUI`, and `docs/world_design/WORLD_DESIGN.md` + `expanded_old_market_map.png`.
- **QA**: `phase4_world_validate.gd` (`exit 0`, 35.3 avg FPS High preset, 8 captures) and `phase3c_regression.gd` (`exit 0`) both passed with zero script errors.

## Experience Upgrade B — NPC interaction, voice & human behavior polish

Implemented on branch `feature/experience-upgrade-b-interaction`:
- Added 3 NPC interaction tiers (`story`, `community`, `pedestrian`), bottom-third cinematic `ConversationUI` with `SPEAKING`/`LISTENING`/`THINKING...` status, duplicate-submit guard, and late-response cancellation.
- Added `NpcVoicePlayer` (`AudioStreamPlayer3D`) and 11 temporary local Windows TTS `.wav` clips (`Microsoft Heera`, `Microsoft Ravi`, `Microsoft David`) in `game/assets/phase4b/voices/`.
- Added dynamic contextual suggested questions, Tier 2 organic location discovery (`discovered_locations` in `JournalUI`), Tier 3 non-blocking `AmbientBark` greetings, smooth facing + `"listen"`/`"bark"` reactions, and 34 m distant-NPC animation throttling.
- **QA**: `phase4b_validate.gd` (`ALL_OK=true`, `exit 0`, 77.4 avg FPS, 5 captures in `docs/phase_4b/`) and `phase3c_regression.gd` (`old_market_input=true phase1_f5=true`, `exit 0`) both passed with zero script errors.

## Experience Upgrade C + D

Original story head models and torso garments, interactive caliper and document magnification, office route and furnishing improvements, voice/async fixes, vehicle presentation, and a standalone 2026 drainage preview are implemented. The cinematic masters and prior review captures remain available. [Evidence and testing](FRONTEND_OVERHAUL_REPORT.md).


## Final game quality pass

The walk-in kirana, physical field fixtures, story character clothes, moving rickshaw models and standalone 2026 presentation variants are on the final game quality branch. The rendered intro and three-mission ruling regression passed in separate tests. Full manual route, Intel-platform testing and live consequence simulation remain pending. [Current tests and captures](FINAL_GAME_QUALITY_REPORT.md).

## Frontend Release Candidate V1

- Major frontend feature work is frozen on feature/final-game-quality. The local checkpoint v0.5.0-frontend-rc1 preserves Stable Foundation V1 and main.
- The introduction, Old Market investigation, voice presentation, physical evidence activities, mock ruling and separate 2026 preview define the integration scope.
- Next milestones are the live Python/OpenVINO bridge, authoritative missions and evidence, simulation consequences, reconstructed 2026 and endings, performance and bug fixes, then Windows packaging and submission.
- Track public publication, asset clearance and Intel validation separately. See [frontend integration handoff](FRONTEND_OVERHAUL_HANDOFF.md) and [release checks](FINAL_GAME_QUALITY_REPORT.md).
