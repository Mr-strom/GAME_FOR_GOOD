# Technical Decisions

| Area | Decision |
| --- | --- |
| Engine | Godot 4 for first-person controls, room scenes, transitions, and playback. |
| Content tools | Blender for 3D assets and Audacity for audio editing. |
| 2026 scope | One playable room. Present the wider city through a pre-rendered cinematic. |
| 1996 scope | Phase 1 ends at the 1996 room door. The playable city belongs to Phase 2. |
| CHRONICLE | Phase 1 requires an interactive reconstruction prompt. NPC intelligence and the Python/OpenVINO backend are deferred. |
| Asset layout | Keep original media and edits in `production/`, game-ready assets in `assets/`, and imported runtime copies in `game/`. |
| Image pipeline | Approve the first Chandrapur still as the master visual reference and prepare all stills before starting image-to-video production. |

## Phase 1A implementation

- Godot 4.7.2 with Forward+ (Vulkan). The room is 4.2 × 4.5 × 2.85 m, with a shared editable structural shell and named furniture, light and dressing groups.
- The wake-up uses a separate camera and a six-second tween. Its final global transform matches the standing player camera. The CharacterBody3D uses a capsule, separate movement and look, and a camera ray limited to 1.95 m.
- The door uses an AnimatableBody3D with the pivot at its hinge. The room locks input on interaction, waits for the door animation, fades to black and emits `opening_cinematic_requested`.
- Godot and Blender 5.3 were found locally. No identifiable Kenney first-person kit or suitable room models were found in the checked locations. The scene uses original Godot geometry and materials.
- Run by importing `game/project.godot` in Godot and pressing F6 with `room_2026.tscn` open, or F5 from any scene. For command-line launch, run `godot --path .\game` from CityOfEchoes using the Godot executable available locally.

## Phase 1B runtime

- Blender 5.3 produced a packed, editable source file and a GLB with named assemblies. The original collision bodies remain in Godot. The hinge and player state code are unchanged.
- Forward+ uses SSAO, ACES tonemapping, subtle thresholded glow, 2× MSAA and shadowed window and desk lights. The room uses low ambient fill without a baked or real-time GI volume.
- The glass shader animates rain over a crop from the existing project footage. The television's curved screen is independently addressable. Fan and curtain motion run separately from gameplay. Positional ambience fades during the door transition.

## Phase 1C sequencing

- `phase1.tscn` is the main scene. The sequence controller owns the current room and one fullscreen VideoStreamPlayer. It removes the inactive room and its spatial sources, then waits on the video's actual finished signal before advancing.
- The CRT uses a 576 × 432 SubViewport and a dedicated AudioStreamPlayer3D. The 34-second silent OGV and filtered WAV begin together and restart from the video finished signal. Television playback ends when the room is removed.
- `room_1996.tscn` inherits the existing bedroom. The 1996 dressing changes lighting, plaster weathering, window, desk, calendar and audio while retaining the same shell, collisions, player and wake-up path. Phase 2 can connect to `old_market_requested` in the main scene.
- The footage keeps the baked 16:9 frame, letterbox and subtitles. The presentation layer preserves aspect ratio through an AspectRatioContainer.

The WASD and E bindings accept any keyboard device. The editor-generated device-specific value was removed after the physical E test caught a mismatch.

## Phase 1D — 11 December 2026

- Recovery copy: production/editing_project/phase_1c_checkpoint.
- Shared layout, inherited 1996 scene, collisions and transition events remain. Art now uses phase1d/room_2026_polished.glb; the source Blender file and generator are separate from Phase 1B.
- Materials: quiet 2K textures, two-tone plaster with localized dampness, restrained normals/roughness. One neighbouring facade replaces the flat 1996 window graphic.
- High: 4x MSAA, SSIL and 1080p cinematic derivatives. Balanced: 2x MSAA, SSIL off and original 720p videos. F8 toggles during the room and persists through this run; High is the launch default. No new GI volume or postprocessing framework.
- Wake-up: same six-second handoff with transient eyelids, blink, resolving softness and quiet cloth audio. Blur disappears before gameplay.
- Movement: 1.9 m/s, separate acceleration/deceleration; released mouse capture suppresses walking input. No added head bob or camera lag.
- Audio: light Room-bus reverb for local sources, quieter alternating footsteps, preserved outdoor rain and temporary CRT voice.
- Cinematic masters remain unchanged. New Theora/Vorbis runtime exports retain the master's 1080p canvas, while source footage remains 720p. Reproduction script: production/editing_project/export_runtime_high.py.
- Hold Space consumes its release across transitions, protecting the reconstruction button from the skip key. E/mouse activation and stage guards remain. Finished signals advance normal playback.
- CHRONICLE adds a survey backdrop and revised spacing, hierarchy and focus/hover styling.
- Rendered automated tests and comparisons: phase_1d/README.md. They are not a claim of manual playtesting or Intel compliance.

## Phase 2A & 2B — Old Market living city

- **Modular district (`old_market_district.gd`)**: ~96 m street built from 47 CC0 modular GLBs extracted from `indian-bazaar-street-and-temple` and upgraded with triplanar Poly Haven 1K PBR maps (`old_market_materials.gd`), `ReflectionProbe`, and `BoxShape3D` road/pavement/curb/building colliders.
- **NPC foundation (`npc_character.gd`, `npc_manager.gd`)**: Uses Quaternius `UAL1_Standard.glb` (CC0) with Godot-imported animation names (`Idle`, `Idle_Talking`, `Walk`, `Walk_Formal`, `Sitting_Idle`, `Sitting_Talking`, `Driving`, `Interact`, `Fixing_Kneeling`), per-NPC material tinting, and `BoneAttachment3D` accessories.
- **Backend integration contract**: `npc_manager.gd` exposes `npc_interaction_requested(npc_id)`, `npc_interaction_ended(npc_id)`, and `apply_npc_action(npc_id, action, player_node)` supporting explicit actions (`idle`, `face_player`, `talk`, `walk_to`, `work`, `return_idle`) for future Phase 4 Python/OpenVINO integration.
- **Traffic (`old_market_traffic.gd`)**: 3 enclosed autorickshaws with seated drivers cruising left-hand Indian lanes with wheel rotation, player/vehicle yield checks, and positional engine audio.
- **Performance (Radeon RX 6700S, 1280×720 High preset: 4× MSAA, SSIL, SSAO)**: `phase2b_validate.gd` measured 97.3 avg FPS (`[106.0, 106.0, 93.0, 93.0, 93.0, 93.0]`) while walking through the populated district. Intel demonstration hardware validation remains pending.

## Phase 3A — Investigation & backend contract

- **Raycast occlusion**: `InteractionController` configures `InteractionRay` in Old Market to `collision_mask = 1 | 4 | 8` (`2.75 m` range) so world geometry (layer 1) blocks interactions through walls while NPCs (layer 4) and `Interactable` nodes (layer 8) share one prompt pipeline. Phase 1's `1.95 m` door raycast remains untouched.
- **Decoupled backend contract**: `backend_adapter.gd` defines JSON-compatible methods/signals (`docs/BACKEND_INTEGRATION_CONTRACT.md`); `mock_backend_adapter.gd` provides standalone testing without Python/OpenVINO.

## Phase 3B — Mission progression & evidence presentation

- **Replaceable mock progression**: `mock_backend_adapter.gd` evaluates mission completion from sets of discovered evidence and NPC interactions rather than rigid step counters, allowing out-of-order discovery without duplicating rewards or completions.
- **Evidence presentation & decisions**: `conversation_ui.gd` exposes collected evidence to `present_evidence_to_npc(npc_id, evidence_id)`, and `decision_ui.gd` emits `submit_final_decision(decision_id)` producing a single `investigation_completed` payload for Phase 4–5.

## Phase 3C — Input & modal stabilization

- **Input-pipeline testing**: Automated tests must dispatch real `Input.parse_input_event()` key events rather than calling UI handlers directly (`phase3c_regression.gd`), preventing API typos (`event.echo()`) and `layer 1` collider occlusion from slipping past QA.
- **Modal `Esc` priority**: Investigation modals handle `ui_cancel` in `_input()` while `visible` so focused `LineEdit` or `ItemList` controls do not swallow the first `Esc` press.

## Experience Upgrade A — Expanded world architecture

- **Modular expansion (`old_market_expansion.gd`)**: Keeps the core Old Market spine and all Phase 3A–3C evidence/NPC coordinates intact while opening West/East alleys (`Z = -32..-28`), Sabzi Mandi → Water Supply (`Z = +12..+16`), and the Municipal Office central doorway (`Z = +44.3`) into an 84 m × 108 m (`X = -38..+46`, `Z = -46..+62`) loopable neighbourhood.
- **Clutter culling**: Small street props (`stools`, `pots`, `crates`, `plants`, `sacks`) use `visibility_range_end = 70.0` to preserve outdoor frame rate (`35.3` avg FPS at 1280×720 High preset on integrated/laptop AMD Radeon Graphics in `phase4_world_validate.gd`).

## Experience Upgrade B — 3-tier NPCs, spatial voice & async safety

- **Tiered social interactions**: `npc_manager.gd` classifies all 26 NPCs into `story` (full dialogue, evidence presentation, voice), `community` (rumors & organic `location_discovered` hints without false mission evidence), and `pedestrian` (non-blocking `AmbientBark` without locking movement).
- **Async dialogue safety**: `conversation_ui.gd` tracks `_awaiting_response` and `_request_seq` so delayed or failed backend responses cannot duplicate submissions or overwrite a closed/switched conversation.
- **Distant-NPC animation throttling**: `npc_character.gd` disables `_anim.active` beyond `34 m` from the player, raising populated district frame rate to `77.4` avg FPS (`40.0` min FPS) in `phase4b_validate.gd`.

## Cinematic frontend overhaul

- Preserve UAL1 skin bindings and use bone-attached visual heads. Four local meshes replace head triangles for story characters only. Keep face updates local to ten metres.
- Field caliper and document manipulation reuse InspectionUI. Collection stays on the established adapter path.
- Keep confirmed 2026 visual state separate from mock demo controls. No ruling-to-state mapping is implemented in Godot.
- Use the existing conversation sequence guard for evidence requests. Remove the oversized street probe after a rendered A/B test isolated the seven leaked textures.


## Final game quality pass

Physical fixture state belongs to Ward04Tools. Only the existing interaction and collection path sends evidence to the adapter. A local valve preview affects only scenery and sound. The separate 2026 presentation scene accepts explicit confirmed appearance values and locks demo controls once applied. Character meshes keep the existing UAL1 skin and animation setup. Cinematics and Phase 1 transitions retain the previously validated resources and wiring.
