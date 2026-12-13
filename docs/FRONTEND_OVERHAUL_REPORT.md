# Cinematic frontend overhaul

This branch starts at Experience Upgrade B, a1ca873, with the expanded district from Upgrade A. The normal F5 journey remains the approved bedroom and cinematic introduction followed by the three Old Market missions and municipal ruling.

## What players can try

- In Old Market, press E on the construction samples. Move the field caliper with the mouse or arrow keys until both jaws align, record the reading, and collect the same investigation evidence as before. The pipe geometry and gauge share the existing standalone 300 mm mock value.
- Open an evidence document and select **Read close**. Drag around the enlarged document or return to the full sheet. This works on the blueprint, the petition, and File #409.
- Walk past the municipal reception into the inner hall through the expected route. New chairs, a reception counter, and signs dress the room.
- Talk to Fatima Sheikh, Bhalerao, Chief Engineer Nair, and Arjun Rane. They have individual Blender-modeled heads and continuous torso garments on the original rig. Eye compression gives a brief blink and the lower lip moves during voice playback. The inherited arms, hands, body proportions and idle animations are still stylized. The lip movement is a speaking cue.
- Moving rickshaws face along their direction of travel. Their paint, canvas and metal have separate finishes, with front and rear lenses. Existing drivers, routes and left-hand traffic stay in use.
- Open scenes/phase2/ward04_2026_preview.tscn and press F6 to walk through a separate presentation demo. Press 1 for a backed-up drain and 2 for a cleared channel. The scene reuses Old Market with overcast lighting, monsoon audio, puddles and drainage details. This preview has no link to the ruling or simulation.

## Reproduced fixes

| Issue | Fix |
| --- | --- |
| Invisible wall across the expanded municipal interior | Removed the centre of the old north boundary and retained the edge returns beside the office. Tested with real W input from Z=45 into the hall at Z=51.86. |
| Standalone mock accepted an early ruling | Require the existing readiness check on submission. |
| Mock accepted a petition that Bhalerao dismissed | Only the blueprint or site sample set the accepted confrontation flag. |
| Voice and reply could diverge | Align voiced mock text with the existing lines and use text-only for Bhalerao's different follow-up. Await evidence replies with the same conversation token guards used for questions. Stop earlier voice when a new request starts. |
| Seven leaked texture RIDs at shutdown | A/B tested Old Market with and without its expansive one-shot street reflection probe. The warning occurred with the probe and disappeared when it was removed before rendering. The district now uses its sky reflections and local material response. |

## Research and assets

MakeHuman and MPFB core graphics are documented as CC0. The upstream asset download timed out on this machine. The new heads, garment geometry, gauge, pipe rings and vehicle marker details are project-authored. The existing UAL1 rig and Indian Bazaar modular meshes retain their recorded CC0 provenance. See [asset manifest](ASSET_MANIFEST.md) and [attributions](../licenses/ATTRIBUTIONS.md). Existing Windows TTS is a temporary production asset. Source candidates include the [MakeHuman license](https://www.makehumancommunity.org/about/license.html) and [Godot bone attachments](https://docs.godotengine.org/en/stable/classes/class_boneattachment3d.html).

## Evidence

- [3.75-second silent clip of the municipal walkthrough](frontend_overhaul/municipal_walk.webm)
- [Comparable conversation and office before/after views](frontend_overhaul/before_after.jpg)
- Face close-ups for [Fatima](frontend_overhaul/screenshots/fatima_sheikh.png), [Bhalerao](frontend_overhaul/screenshots/bhalerao.png), [Nair](frontend_overhaul/screenshots/chief_engineer_nair.png) and [Arjun](frontend_overhaul/screenshots/arjun_rane.png)
- [Conversation and subtitle frame](frontend_overhaul/screenshots/conversation.jpg), [district overview](frontend_overhaul/screenshots/ward_overview.jpg)
- [Caliper](frontend_overhaul/screenshots/caliper.jpg), [document close reading](frontend_overhaul/screenshots/blueprint_close_reading.png), [municipal hall](frontend_overhaul/screenshots/municipal_walk.png)
- 2026 fixtures for [backed-up drainage](frontend_overhaul/screenshots/2026_backed_up.png) and [cleared drainage](frontend_overhaul/screenshots/2026_cleared.png)

## Verification and limits

Automated rendered and input-pipeline tests were used. Spawn and cinematic progression, raycast aiming, keyboard and UI controls, and camera placement differ by harness. Mission regression positions the player at each evidence site and uses E for inspection. It is not an uninterrupted manual exploration of every alley.

The art remains stylized. Higher-fidelity full-body rigs, professionally recorded voices, more natural facial animation and a broader architectural art pass are outstanding. The 2026 demo only presents two drainage states. It is separate from campaign progression. Intel demonstration-platform and live Python/OpenVINO validation remain pending. See [frontend integration handoff](FRONTEND_OVERHAUL_HANDOFF.md).


## Test commands and results

Run from the CityOfEchoes directory. Resolve godot to the installed Godot 4.7.2 console executable. For the three historical screenshot suites, redirect their OUT_DIR in a temporary copy if you need to preserve the original milestone captures. Only the capture destination was changed for those runs.

| Arguments after the Godot executable | Observed result |
| --- | --- |
| --path game --resolution 1280x720 --script tests/phase1d_review.gd -- --current | The local capture harness completed both bedroom doors, actual cinematic endings, CHRONICLE and arrival in Old Market. The committed variant also passed with --skip, including both stage transitions. |
| --path game --resolution 1280x720 --script tests/phase3c_regression.gd | All five items, three missions, ruling and Phase 1 handoff passed. Supports physical W, E, F8, J/Tab, Esc and keyboard gauge alignment. |
| --path game --resolution 1280x720 --script tests/phase3b_validate.gd | Normal and alternate evidence order passed. |
| --path game --resolution 1280x720 --script tests/phase4_world_validate.gd | 26 NPCs playing animations, all eight environment captures created. |
| --path game --resolution 1920x1080 --script tests/phase4b_validate.gd | All interaction, voice playback, delayed question, error-response and journal checks passed. |
| --path game --resolution 1280x720 --script tests/frontend_overhaul_validate.gd -- --captures --record | Physical office walk, four attached faces, mouse blueprint zoom, Esc return, ruling guards and 2026 fixtures passed. |
| --path game --resolution 1280x720 --script tests/frontend_evidence_async.gd | Delayed evidence adapter fixture confirmed duplicate blocked, stale reply ignored after reopen and movement restored on close. |

### Performance

Godot 4.7.2 Forward+, Vulkan 1.4.315, AMD Radeon RX 6700S. The same Upgrade B interaction harness at 1280 × 720 reported a 76.1 FPS average and 71 FPS sampled minimum before, versus 72.4 FPS average and 56 FPS sampled minimum after. The 1920 × 1080 High run averaged 62.5 FPS with a 30 FPS sampled minimum. These are short samples from the existing scripted movement and interaction benchmark, not frame-time percentiles or CPU/GPU bottleneck attribution. Separate expanded-world courtyard movement sampling reported 112 FPS at 1280 × 720. Intel-hardware, live-AI concurrency, and full long-run profiling remain pending.
