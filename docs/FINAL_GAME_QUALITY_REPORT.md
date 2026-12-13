# Final game quality pass

The current playable prototype runs from the 2026 bedroom to a municipal ruling in 1996. From Godot 4.7.2, open game/project.godot and press F5. For the direct investigation start, open game/scenes/phase2/old_market.tscn and press F6.

## What changed

- The Old Market route now has a furnished walk-in kirana with an operable door and a spanner the player can lift, rotate and put back. The street uses three moving Blender-authored autorickshaws and existing traffic routes.
- Operate the drain grate and records drawer with E to expose the existing evidence. Use E again to inspect and R to close the fixture when the prompt appears. The local tap turns and runs spatial water audio. T toggles the flashlight.
- At the pipe, a physical caliper measures the mock 300 mm opening. Use the arrow keys to align the jaws and E to confirm. The blueprint still lists 450 mm. Collection and the ruling use the existing adapter and evidence IDs.
- Four named story NPCs use new skinned clothes, hands and shoes on the existing rigs. Conversation framing eases closer to the speaker. The voices are temporary and the character art remains stylized.
- The separate 2026 preview accepts confirmed presentation values for drainage, road, waste, water and maintenance. Its demo keys choose two example states. Campaign decisions still end at the local ruling. No city simulation runs here.

## Bug found during the audit

The player could get stuck at the road-to-pavement step near the construction site and at the raised municipal plaza. Shallow collision slopes join the road to both sidewalks and the plaza while keeping the original geometry visible. The route harness also goes around a parked motorcycle whose solid collision blocked its original waypoint.

## Verification

| Check | Observed result |
| --- | --- |
| Rendered intro | Passed with normal playback through both natural cinematic endings, and again with both held skips. Both wake-up sequences, movement to both doors, CHRONICLE activation and Old Market arrival passed. The normal run used E and the skip run used the mouse for CHRONICLE. |
| CRT news | The broadcast playhead advanced and the spatial speaker was playing in the rendered 2026 bedroom. |
| Investigation regression on Forward+ at 1280 × 720 | Five of five evidence items, all three missions and the halt-and-audit ruling passed. Tested movement, wall occlusion, modal keys and the measurement gate. This test positions the player at evidence sites and invokes some UI callbacks. One earlier run stalled at mission two before the rerun passed. |
| Continuous Old Market route | The rendered keyboard and mouse input harness walked from the default residence spawn to the ruling screen at 2× simulation speed. It opened the shop, handled the spanner, spoke to Fatima, operated the grate and tap, used the caliper, collected all five evidence items and presented the blueprint to Bhalerao. The separate regression submitted the ruling. |
| Office access | Walking moved the player from Z=45 to Z=51.67 through the interior. The audit counted 26 NPC animations active at its initial sample. |
| Local water and 2026 demo | Water display and sound started and stopped. An invalid state was rejected, a valid state applied, and the demo keys could no longer override the confirmed state. |
| Delayed evidence replies | The rendered test blocked a duplicate request, ignored the stale reply after reopening, and restored movement on close. |
| Ruling guards | The mock rejected an early ruling and did not unlock a ruling when Bhalerao dismissed the petition. |

Godot 4.7.2 Forward+ ran on a Ryzen 7 6800HS with integrated AMD Radeon Graphics. Before the curb correction, two independent three-second walking samples at 1920 × 1080 measured High at 30.9 FPS (34.1 ms p95, 578 MiB engine-reported render allocations) and Balanced at 47.0 FPS (24.3 ms p95, 463 MiB). Each covered approximately 5.5 metres of the main street. The viewport was 960 × 540 in the intro test. Some runs logged a renderer shader-cache write error and continued through their checks. Headless does not provide the mouse capture needed for the live input harness. Long-run profiling, Intel qualification, manual continuous play, final voice clearance and simulated 2026 consequences remain pending. Earlier dGPU performance figures apply to a different build.

## Review captures

- [Comparison sheet](final_game_quality/before_after.jpg) pairs earlier captures with this branch. Camera angles vary.
- [29-second gameplay clip](final_game_quality/kirana_to_fatima.webm) uses continuous scripted keyboard and mouse inputs from the default spawn. The clip is silent and ends at Fatima.
- [Kirana interior](final_game_quality/screenshots/kirana_inside.jpg), [municipal room](final_game_quality/screenshots/municipal_inside.jpg), [caliper](final_game_quality/screenshots/pipe_measurement.jpg) and [open file drawer](final_game_quality/screenshots/drawer_open.jpg).
- [2026 wake-up](phase_1d/after/2026_wake.png), [1996 wake-up](phase_1d/after/1996_wake.png) and [CHRONICLE](phase_1d/after/chronicle.png) document the preserved introduction.
- [Backed-up preview](final_game_quality/screenshots/2026_stressed.jpg) and [serviced preview](final_game_quality/screenshots/2026_serviced.jpg).

## Integration and provenance

The Python backend, adapter contract, mission identifiers, original production media and playthrough transitions stay on their existing paths. Nothing connects the ruling to the 2026 demo. The preview takes a dictionary via apply_confirmed_visual_state. It requires drainage_visual (backed_up or cleared). Optional fields are road_visual (patched or resurfaced), waste_visual (overflowing or collected), water_visual (leaking or maintained), and maintenance_visual (deferred or serviced). Unrecognized values for declared fields reject the update. Omitted optional fields hide their corresponding variant.

The original GLBs and foley can be rebuilt with the production editing scripts build_quality_assets.py and build_quality_foley.py. They reuse recorded CC0 materials and project assets. The teak image is an original AI-generated colour map. No new third-party scan or model was downloaded. See the asset manifest and attribution file.
