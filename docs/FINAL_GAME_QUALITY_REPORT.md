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

## Frontend Release Candidate V1 validation

The release candidate descends from Stable Foundation V1 (v0.4.0-stable) and includes the Old Market expansion, NPC interaction and spatial voice work, cinematic frontend overhaul, physical investigation fixtures, road and plaza collision fixes, and the standalone reconstructed 2026 preview. The Python backend was outside this checkpoint. The [frontend integration handoff](FRONTEND_OVERHAUL_HANDOFF.md) records the actual adapter boundary.

| Validation | Result |
| --- | --- |
| Cinematic introduction, rendered at 960 × 540 | Passed at normal playback speed. Both cinematics finished naturally. The test opened both doors, selected CHRONICLE, and reached the playable Old Market. |
| Investigation regression, rendered at 1280 × 720 | Passed. Walking, both curb crossings, wall occlusion, modal keyboard handling, the journal, ray interactions, the measurement gate, five evidence items, three missions, and halt_and_audit submission completed. The test positions the player at investigation sites and invokes some UI callbacks. |
| Continuous Old Market route, rendered at 960 × 540 | Passed after adding a waypoint to the automated return walk from the municipal office. The initial run timed out on that leg. The rerun at 2× simulation speed used keyboard and mouse inputs to collect all five items, present the blueprint to Bhalerao and open the ruling. The waypoint change affects the harness only. |
| Delayed evidence response, rendered at 960 × 540 | Passed. The UI blocked a duplicate submission, ignored a stale reply after reopening and restored player control. |
| Resource integrity | 306 literal resource references checked against the tracked runtime tree. No missing tracked reference or working file. Git LFS pointer and object integrity checks passed. All five runtime OGVs are hydrated with Ogg headers. The candidate uses the existing verified runtime encodes. |

The rendered RC checks used Godot 4.7.2 Forward+, Vulkan and the integrated AMD Radeon graphics on an AMD Ryzen 7 6800HS. At 1920 × 1080 the two three-second Old Market walking samples averaged 60.0 FPS on High and 60.0 FPS on Balanced, with 19.9 ms and 17.7 ms p95 frame intervals respectively. Each walked 5.57 metres. Godot reported 579 MiB on High and 464 MiB on Balanced for render allocations. These are short samples with the default display and synchronization settings. Intel demonstration-platform testing, long samples and concurrent OpenVINO profiling remain pending.

Earlier runs logged f.is_null() in ShaderRD::_save_to_cache when Godot used the default user cache in AppData. RC validation redirected APPDATA for the test process to a writable directory under game/.godot. Godot created its user cache there and the error did not recur in the checks. The validation used the normal shader settings and engine logging. On managed Windows environments, ensure that the Godot process can write its local AppData cache, or redirect APPDATA for the validation process only. Cache files and logs stay outside Git. [Godot shader cache source](https://github.com/godotengine/godot/blob/master/servers/rendering/renderer_rd/shader_rd.cpp).

### Repository and asset clearance

The configured GitHub origin is public. The local candidate includes 11 temporary Windows SAPI WAVs added since Stable Foundation V1. Public redistribution clearance for these specific outputs remains unverified. The stable branch already contains the cinematic and television runtime media. The media's original generation provenance, provider terms and prior temporary voices remain items for the project owner to review before broader distribution. The existing runtime video files preserve their provenance marks.

The Indian Bazaar model pack, Poly Haven textures and the exact Quaternius animation pack publish CC0 terms. The teak colour map was generated for the project. OpenAI's consumer terms assign its interest in output to the user to the extent applicable law permits. That does not grant rights in third-party material. See [attributions](../licenses/ATTRIBUTIONS.md), [Indian Bazaar pack terms](https://3dassets.dev/packs/indian-bazaar-street-and-temple), [Poly Haven licence](https://polyhaven.com/license), [Quaternius Universal Animation Library](https://quaternius.com/packs/universalanimationlibrary.html) and [OpenAI Terms of Use](https://openai.com/policies/terms-of-use/).

GitHub write authentication was unavailable in the dry run. The RC is staged for an authorized publish after the pending clearance decision and write access. The release checkpoint is local to the feature branch.
