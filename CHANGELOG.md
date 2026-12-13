# Changelog

Chronological record of milestones for **Who's Gonna Be the Next? — City of Echoes**.

---

## Frontend Release Candidate V1 (v0.5.0-frontend-rc1)

- Freezes major frontend work on feature/final-game-quality. The candidate descends from Stable Foundation V1 and includes Old Market, story NPC presentation, both cinematics, physical investigation and the road-to-pavement collision fixes.
- Documents adapter call sites, stable identifiers, the standalone 2026 preview and the remaining backend mappings.
- Records resource integrity, media rights items and the consolidated playtest in the [quality report](docs/FINAL_GAME_QUALITY_REPORT.md).

## Experience Upgrades C + D — frontend overhaul

- Added four original story NPC heads, blink and voice-driven mouth cues, continuous torso garments, field caliper, and document zoom with drag.
- Restored access to the municipal hall, corrected rickshaw orientation, and tuned street/interior presentation.
- Fixed early and incorrectly unlocked mock rulings, safeguarded delayed evidence replies, and removed the probe responsible for the shutdown texture warnings.
- Added a separate 2026 drainage-state demo. Existing introductions, missions and adapter interfaces remain in place. See [the report](docs/FRONTEND_OVERHAUL_REPORT.md).

## Experience Upgrade B — NPC Interaction, Voice & Human Behavior Polish (13 December 2026)

- **Features Added:**
  - **3-Tier NPC Interaction Architecture** (`npc_manager.gd`, `interaction_controller.gd`, `npc_character.gd`):
    - **Tier 1 (`story`)**: `fatima_sheikh`, `bhalerao`, `chief_engineer_nair`, `arjun_rane` — full cinematic dialogue, evidence presentation, dynamic contextual suggestions, and spatial voice playback.
    - **Tier 2 (`community`)**: Chaiwala, residents, clerk, mechanic, and vendors — contextual local rumors and organic Ward 04 location discovery (`location_discovered` → `journal_state.discovered_locations`) without granting false mission evidence.
    - **Tier 3 (`pedestrian`)**: 10 strolling citizens — lightweight non-blocking `AmbientBark` greetings (`[E] Greet Citizen`) and brief turns without locking player controls.
  - **Cinematic Conversation Ribbon & Async Safety** (`conversation_ui.gd`, `old_market_scene.gd`):
    - Bottom-third unobtrusive framing (`0.58..0.96`) keeping the speaking NPC visible, with `SPEAKING` / `LISTENING` / `THINKING...` status, fade-in, duplicate-submit guard (`_awaiting_response`), and late-response sequence cancellation (`_request_seq`).
  - **Spatial 3D Voice Playback** (`npc_voice_player.gd`, `game/assets/phase4b/voices/*.wav`):
    - Added `NpcVoicePlayer` (`AudioStreamPlayer3D`) supporting `audio_path` and runtime `audio_stream` buffers, plus 11 temporary local Windows TTS clips (`Microsoft Heera`, `Microsoft Ravi`, `Microsoft David`).
  - **Human Behavior & Performance Polish** (`npc_character.gd`):
    - Smooth yaw facing (`5.5` rad/s), `"listen"` / `"bark"` animation states, and 34 m distance-based `_anim.active` throttling.
- **Testing Results:**
  - `game/tests/phase4b_validate.gd` passed (`ALL_OK=true`, `exit 0`, zero script errors): verified story voice + `Esc` stop, evidence presentation to Bhalerao, Tier 2 location discovery without false evidence, Tier 3 non-blocking bark, delayed/error resilience + duplicate-submit lock + late-response cancellation, Journal view, **77.4 avg FPS** (`40.0` min FPS) at 1280×720 High preset, and 5 screenshots in `docs/phase_4b/`.
  - `game/tests/phase3c_regression.gd` passed (`old_market_input=true phase1_f5=true`, `exit 0`, zero script errors).
- **Known Limitations:**
  - Dialogue responses and the 11 Windows TTS `.wav` clips remain temporary local placeholders until the Python/OpenVINO backend and cleared voice recordings are integrated.

---

## Experience Upgrade A — World Expansion & Level Design (12 December 2026)

- **Features Added:**
  - Expanded Old Market from a ~96 m single street into an interconnected 84 m × 108 m (`X = -38..+46`, `Z = -46..+62`) semi-open-world neighbourhood (`game/scripts/old_market_expansion.gd`):
    - **Area A (Shanti Nagar Residential Courtyard)** with 2-storey apartments, external stairs, charpoys, laundry/bunting lines, and strolling residents.
    - **Area B (Public Water Supply / Jal Kendra)** with elevated tank, public tap, storage drums, water pots, and wet drainage puddle.
    - **Area C (Municipal Office Ground-Floor Interior)** with Public Reception, Records Room, Chief Engineer's Office/Meeting Table, and wall-mounted Ward 04 Map.
    - **Area D (Expanded Infrastructure & Culvert Yard)** with open drainage trench, 450 mm culvert pipes, and worker shelter.
    - **Area E (Karigar Galli & Accessible Cycle Workshop + Neem Chowk)** creating a complete west-side exploration loop.
  - Added 6 ambient NPCs in the new areas (26/26 total NPCs animating), 6 new `MissionMarkers`, distance-based `visibility_range_end` culling on small clutter, and an in-game **Ward 04 Map** viewer in `JournalUI`.
  - Created `docs/world_design/expanded_old_market_map.png` and `docs/world_design/WORLD_DESIGN.md`.
- **Testing Results:**
  - `game/tests/phase4_world_validate.gd` passed (`exit 0`, zero script errors): 26/26 NPCs animating, 35.3 avg FPS (High preset, 1280×720 on AMD Radeon Graphics), 8 screenshots captured in `docs/world_design/screenshots/`.
  - `game/tests/phase3c_regression.gd` passed (`exit 0`, zero script errors) confirming Phase 1 → Old Market → Missions 1–3 → Final Ruling remain 100% functional.
- **Known Limitations:**
  - New side-mission areas and background NPCs are physical/ambient foundations; new mission rules, voice audio, and OpenVINO dialogue remain planned for subsequent tracks.
- **Next Direction:** Experience Upgrade B (NPC voice/dialogue polish, background interactions) or Backend Phase 4A (Python/OpenVINO integration).

---

## Stable Foundation V1 (`v0.4.0-stable`) — Integrated Release (11 December 2026)

- **Milestone Summary:**
  - Integrated Phases 3A, 3B, and 3C onto `main` as a recoverable, validated shared foundation for parallel Backend (Python/OpenVINO) and Game Experience development.
  - Added `docs/EXPERIENCE_IMPROVEMENT_ROADMAP.md` capturing the project owner's post-playtest feedback and parallel track responsibilities.
- **Validation:**
  - `game/tests/phase3c_regression.gd` passed (`exit 0`, zero script errors) confirming Phase 1 → Old Market transition, real `Input.parse_input_event()` controls, all 5 evidence collections, Missions 1–3, and Final Ruling submission.
  - Godot `--headless --quit` load check passed cleanly.

---

## Phase 3C — Runtime Debugging, Stabilization & Input Regression (11 December 2026)

- **Root-Cause Fixes:**
  - Fixed `Invalid call. Nonexistent function 'echo' in base 'InputEventKey'` in `game/scripts/old_market_scene.gd` (`event.echo()` → `event.is_echo()`).
  - Moved the Municipal Office `layer 1` building collider behind the porch (`Z = 45.3`, depth `2.8`) in `game/scripts/old_market_district.gd` so it no longer blocks `InteractionRay` from reaching the Engineering Blueprint and Approval File #409 on the records desk.
  - Moved `ui_cancel` (`Esc`) handling into `_input()` across `conversation_ui.gd`, `inspection_ui.gd`, `journal_ui.gd`, and `decision_ui.gd` (renaming `ConversationUI._input` to `_question_input` and setting `ItemList.allow_search = false` in `journal_ui.gd`) so `Esc` and `J` close modals on the first press even when `LineEdit` or `ItemList` has focus.
  - Added `is_instance_valid()` guards around post-`await` HUD label hides in `old_market_scene.gd` and `room_sequence.gd`, and shifted `Toast` Y offset (`56`) so it never overlaps `HUD/Objective`.
- **Validation Improvements:**
  - Added `game/tests/phase3c_regression.gd`, which exercises real `Input.parse_input_event()` key events (`W`, `E`, `J`, `Tab`, `F`, `F8`, `Esc`, `echo=true`, and `LineEdit` typing with conflicting keys `w/j/f/e`) plus full Phase 1 → Old Market → Missions 1–3 → Final Ruling playthrough with zero `SCRIPT ERROR`s.
- **Known Limitations:**
  - Headless/automated `Input.parse_input_event()` tests do not replace subjective manual playtesting with physical mouse-look, headphone audio review, or Intel-platform hardware validation.
- **Next Direction:** Manual playtest confirmation, then Phase 4A — Python + Intel OpenVINO backend integration.

---

## Phase 3B — Complete Interconnected Investigation Missions (11 December 2026)

- **Features Added:**
  - Three interconnected missions (`mock_backend_adapter.gd`) with flexible, order-independent progression: `mission_1_voices_of_old_market` (*Voices of Old Market*), `mission_2_beneath_the_surface` (*Beneath the Surface*), and `mission_3_price_of_progress` (*The Price of Progress*).
  - Evidence presentation inside `conversation_ui.gd` (`Present Evidence` selector + `evidence_presented` signal) and clickable contextual suggested questions (`get_suggested_questions`).
  - Field-vs-blueprint comparison in `inspection_ui.gd` contrasting observed `~300 mm` site pipes against Blueprint `CMC/W4/1995-B` (`450 mm` standard).
  - Final Ward 04 Municipal Ruling UI (`decision_ui.gd`) with 4 consequential choices (`halt_and_audit`, `mandate_corrective_work`, `escalate_to_state_vigilance`, `approve_continued_work`), duplicate-decision prevention, and `investigation_completed` structured payload.
  - Extended `journal_ui.gd` and `investigation_journal_state.gd` to track active mission, completed objectives, and recorded findings.
- **Testing Results:**
  - `game/tests/phase3b_validate.gd` passed (`exit 0`) in Forward+ (Radeon RX 6700S): verified full normal playthrough (Missions 1 → 2 → 3 → `mandate_corrective_work`, duplicate decision blocked, controls restored) and out-of-order alternative discovery path (pre-collected blueprint & materials). 6 captures in `docs/phase_3b/`.
- **Known Limitations:**
  - Temporary scripted dialogue and progression in `mock_backend_adapter.gd`; Python/OpenVINO AI, deterministic city simulation, and return to 2026 remain planned for Phases 4–5.
- **Next Direction:** Phase 4A — Local Python + Intel OpenVINO inference backend integration.

---

## Phase 3A — Physical Interaction, Investigation & Evidence Foundation (11 December 2026)

- **Features Added:**
  - Reusable raycast world interaction system (`interaction_controller.gd`, `interactable.gd`) supporting NPCs (layer 4) and physical interactables (layer 8) while world geometry (layer 1) blocks rays through walls.
  - NPC Conversation UI (`conversation_ui.gd`) with speaker role, free-text question input (`LineEdit`), temporary mock replies, and clean movement/mouse restoration on close.
  - Physical Object & Document Inspection UI (`inspection_ui.gd`) supporting document examination and in-world inspection with duplicate-safe evidence collection.
  - Municipal Investigation Journal (`journal_ui.gd`, `investigation_journal_state.gd`) toggled via `J` or `Tab`, displaying Current Objective, Collected Evidence (with details & visual cards), Known Characters, and Investigation Notes.
  - 5 configurable evidence objects (`evidence_catalog.gd`) and 1996 document visuals (`game/assets/phase3a/docs/*.png`): `community_drainage_complaint`, `blocked_drain_rubble`, `construction_material_sample`, `municipal_drainage_blueprint`, and `historical_approval_record`.
  - Backend integration contract (`backend_adapter.gd`, `docs/BACKEND_INTEGRATION_CONTRACT.md`) and replaceable local mock (`mock_backend_adapter.gd`) with objective updates.
- **Testing Results:**
  - `game/tests/phase3a_validate.gd` exited `0` in Forward+ (Radeon RX 6700S): verified wall-blocked raycast (`false`), Fatima Sheikh conversation + `npc_interaction_requested`/`ended` signals, blocked drain inspection, duplicate prevention, objective update, 2-item journal display, mouse/control restoration, and Phase 1 → Old Market transition. 4 screenshots captured in `docs/phase_3a/`.
- **Known Limitations:**
  - Uses `mock_backend_adapter.gd` temporary scripted responses; full mission progression rules and Python/OpenVINO AI inference remain planned for Phases 3B–4.
- **Next Direction:** Phase 3B — Interconnected investigation missions and contractor confrontation.

---

## Phase 2B — Living City & Environment Polish (11 December 2026)

- **Features Added:**
  - Reusable NPC/pedestrian character foundation (`game/scripts/npc_character.gd`, `game/scripts/npc_manager.gd`) using Quaternius `UAL1_Standard.glb` (CC0) with `AnimationPlayer` crossfade blending (`Idle`, `Idle_Talking`, `Walk`, `Walk_Formal`, `Sitting_Idle`, `Sitting_Talking`, `Driving`, `Interact`, `Fixing_Kneeling`).
  - 20 active animated characters: 4 named story NPCs (`fatima_sheikh`, `bhalerao`, `chief_engineer_nair`, `arjun_rane`), 6 stationary workers/customers, and 10 pedestrians walking deterministic pavement, market, and civic loops.
  - 3 moving autorickshaws (`old_market_traffic.gd`) with seated `Driving` drivers cruising Indian left-hand lanes, rotating wheels, yielding to obstacles, and carrying positional engine audio.
  - 7 DirectWrite-rendered Devanagari/English 1996 signboards (`महाराष्ट्र चहा दुकान`, `चंद्रपूर किराणा स्टोअर्स`, `जनता सायकल रिपेअरिंग`, `गणेश भाजी मंडई`, `एस.टी.डी. / आय.एस.डी. / पी.सी.ओ.`, `चंद्रपूर नगर परिषद — प्रभाग ०४`, `सूचना फलक — प्रभाग ०४`).
  - Environmental animations (`old_market_env_anim.gd`): tea-stall steam, rotating shop fans, swaying trees/bunting, scrolling drain water, and circling birds, plus a street `ReflectionProbe`, blocked-drain rubble storytelling, and warm Municipal porch lighting.
  - 5 original spatial 3D WAV loops (`tea_stall.wav`, `market_crowd.wav`, `construction.wav`, `drain_water.wav`, `rickshaw_engine.wav`).
  - Backend integration contract (`npc_interaction_requested`, `npc_interaction_ended`, `apply_npc_action`) with temporary scripted `[E] Talk` previews.
- **Bug Fixes:**
  - Corrected Godot glTF-imported animation names (stripping `_Loop` suffix) so all 20/20 NPCs animate instead of falling back to T-pose.
  - Adjusted hair cap attachment offset on `Mannequin` `Head` bone.
- **Testing Results:**
  - `game/tests/phase2b_validate.gd` passed on AMD Radeon RX 6700S (Forward+, 1280×720 High preset): 20/20 NPCs animating, `ped_01` moved 2.05 m, `rickshaw_0` moved 6.17 m, **97.3 avg FPS**, `npc_interaction_requested` verified, Phase 1 → Old Market transition verified. 9 screenshots captured in `docs/phase_2b/`.
- **Known Limitations:**
  - Stylized CC0 character proportions; waypoint-based pedestrian movement; temporary scripted NPC greetings; no evidence collection, missions, OpenVINO inference, or Intel-platform validation yet.
- **Next Direction:** Phase 3A — Physical interactions, inspection mechanics, evidence collection, and mission foundations.

---

## Phase 2A — Old Market Environment Foundation (11 December 2026)

- **Features Added:**
  - Playable ~96 m Old Market district (`game/scenes/phase2/old_market.tscn`, `old_market_district.gd`, `old_market_materials.gd`) connected to `old_market_requested` in `phase1_sequence.gd`.
  - 47 modular CC0 GLBs extracted from *Indian Bazaar Street and Temple* and upgraded with Poly Haven 1K PBR textures (`asphalt_02`, `beige_wall_001`, `blue_plaster_weathered`, `concrete_floor_02`, `brick_wall_001`).
  - Protagonist's 3-storey residence with safe spawn, 2–3 storey Indian street buildings, tea stall, general stores, vegetable market plaza, open roadside drainage channel, small construction site, Chandrapur Municipal Office landmark, parked vehicles, utility poles, overhead cables, 7 `MissionMarkers`, and `IntegrationPoints`.
- **Bug Fixes:**
  - Fixed `room_quality.gd` attachment in `old_market_scene.gd`, Municipal Office balcony facing, tea-stall backing wall, and hidden pole-top meshes on `overhead_cable_span.glb`.
- **Testing Results:**
  - `game/tests/phase2a_validate.gd` verified grounded spawn, scripted walking (`1.25 m`), west-wall collision, 7 mission markers, and Phase 1 → Old Market transition. 6 screenshots saved in `docs/phase_2a/`.
- **Known Limitations:** Static props with no NPCs, moving traffic, shop signage, or localized street audio (addressed in Phase 2B).
- **Next Direction:** Phase 2B — Living city population, traffic, signage, and spatial soundscape.

---

## Phase 1D — Playable Polish Pass (11 December 2026)

- **Features Added & Improvements:**
  - Upgraded shared bedroom art (`room_2026_polished.glb`) and 2K PBR surfaces, two-tone plaster, localized window dampness, and Ward 04 drainage survey props.
  - Refined 6-second wake-up with eyelids/blink and quiet bedding cloth audio; firmer player deceleration (`16.0`); survey-themed CHRONICLE UI; guarded hold-`Space` cinematic skip; `F8` High/Balanced quality presets (4× MSAA + SSIL + 1080p vs. 2× MSAA + 720p); framed neighbouring 1996 facade outside the 1996 window.
  - Visually reviewed and approved by the project owner.
- **Testing Results:**
  - Automated normal and skip-path playthroughs passed on Radeon RX 6700S; documented in `docs/phase_1d/README.md`.
- **Known Limitations:** Custom modeled interior prototype; temporary Microsoft Zira TTS and unverified AI-footage redistribution terms; Intel-platform validation pending.
- **Next Direction:** Phase 2A — Playable 1996 Old Market environment foundation.

---

## Phase 1C — Continuous Introduction & 1996 Bedroom *(Date unrecorded in project logs)*

- **Features Added:**
  - Main sequence controller (`phase1.tscn`, `phase1_sequence.gd`) connecting `room_2026` → opening cinematic → CHRONICLE terminal → time-travel cinematic → `room_1996` → `old_market_requested` boundary.
  - CRT `SubViewport` news broadcast (`chandrapur_news.ogv` + spatial WAV) and inherited 1996 bedroom dressing (appointment letter, July 1996 calendar, analog clock, morning ambience).
- **Testing Results:** Uninterrupted rendered playthrough passed from both wake-ups through `old_market_requested` (`docs/phase_1c/README.md`).

---

## Phase 1B — Bedroom Art, Materials & Atmosphere *(Date unrecorded in project logs)*

- **Features Added:**
  - Blender-authored furniture (`room_2026_furniture.glb`), 1K PBR materials, rainy window shader, warm desk practical, and spatial audio (`monsoon.wav`, `fan_motor.wav`, `crt_hiss.wav`, `door_creak.wav`).
- **Testing Results:** 1080p review captures and wake-up/collision/door handoff retested (`docs/phase_1b/README.md`).

---

## Phase 1A — 2026 Bedroom & Core Controls *(Date unrecorded in project logs)*

- **Features Added:**
  - Initial 2026 bedroom shell (`4.2 × 4.5 × 2.85 m`), `CharacterBody3D` first-person movement (`1.9 m/s`), mouse look, 6-second wake-up camera tween, and hinged entrance door emitting `opening_cinematic_requested`.
- **Testing Results:** Forward+ runtime verified on Radeon RX 6700S (movement, bed collision, door prompts, fade-to-black signal).


## Final game quality pass

Added a walk-in kirana, physical Ward 04 engineering and records fixtures, Blender-built rickshaws, new story-character meshes and a separate two-state 2026 appearance demo. Fixed a movement blocker at the roadside curb. [Verification and captures](docs/FINAL_GAME_QUALITY_REPORT.md).
