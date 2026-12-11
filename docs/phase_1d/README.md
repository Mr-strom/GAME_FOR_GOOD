# City of Echoes — Phase 1D review

The playable introduction now has a revised shared room art pass, more deliberate lighting/materials, a refined wake-up, a clearer CHRONICLE decision screen, safer cinematic skipping and selectable runtime quality. It remains a custom modeled prototype; it does not match the realism of the AI footage in every close-up.

## Open and play
Import ../../game/project.godot in Godot 4.7.2 and press **F5**. The main scene remains scenes/phase1/phase1.tscn.

- WASD / mouse: walk and look.
- E: interact or initiate reconstruction. CHRONICLE also supports clicking.
- Escape releases the mouse; click to recapture.
- Hold Space for one second during either cinematic to skip.
- F8 in a bedroom switches High / Balanced for the current run. High is the launch default.

From CityOfEchoes in PowerShell, run the existing executable with --path .\game:
Godot_v4.7.2-stable_win64_console.exe

## Review evidence
- [Before/after comparison](before_after.jpg)
- [24-second silent gameplay highlights](polish_highlights.mp4)
- [2026 room](after/2026_wide.png), [desk / materials](after/2026_desk.png), [bed](after/2026_bed.png), [television](after/2026_tv.png), [window](after/2026_window.png), [door](after/2026_door.png)
- [1996 room](after/1996_wide.png), [desk](after/1996_desk.png), [window](after/1996_window.png)
- [CHRONICLE](after/chronicle.png), [wake-up](after/2026_wake.png), [boundary](after/boundary.png)
- [Ten source-clip reference frames](source_review.jpg)

The comparison uses matching camera positions. Highlights contain captured moving game frames at 10 FPS, edited into a 24-second H.264 clip; they are silent and do not represent the game's frame rate. Screenshots are 1920 x 1080.

## What changed
- Revised editable Blender furniture: softer bevels/bedding, pillow welt, blanket hems, paper edges, archive notice, newspaper, file label, flask, satchel, electrical conduit and joinery.
- Original 2K plaster, floor, timber and painted-metal maps; quiet material variation replaces the earlier coarse repeated noise. Two-tone lower walls and localized window dampness.
- Less blue ambient fill, a stronger neutral-cold window source, existing warm desk practical, SSAO and restrained glow. High adds SSIL and 4x MSAA.
- A labelled fictional Old Market drainage survey strengthens the archivist's desk.
- Recognizable inherited 1996 architecture, clean warm materials and period documents; a single framed neighbouring facade replaces the flat window graphic.
- Six-second wake-up preserves input locking and handoff, with eyelids, a brief blink, temporary softness and quiet original bedding audio.
- Walking is 1.9 m/s with distinct acceleration/deceleration. No forced sway/bob. Movement stops accepting input while the mouse is released.
- CHRONICLE has revised typography, hierarchy, spacing, survey-line backdrop and button states.
- Small-room reverb on local sources and quieter varied footsteps. Rain remains outside the room bus. Existing CRT playback, spatial broadcast, fan and door sounds are preserved.
- Guarded hold-Space skipping consumes the key release across transitions. It cannot serve as the reconstruction choice.

## Cinematic exports
High now uses opening_2026_1080p.ogv (83.4 MiB) and time_travel_1080p.ogv (23.0 MiB), 1920 x 1080, 24 FPS, Theora/Vorbis, 56.5 and 15 seconds. Balanced retains the previous 720p exports.

These are separate derivatives from the existing MP4 masters. All ten original shots are 720p, so this preserves the master's subtitle canvas and compression quality rather than adding native detail. Original provenance marks, subtitles, bars and audio remain. Runtime fallback hashes match production OGV masters and the recovery copy. No master was overwritten.

## Actual tests
Godot 4.7.2 / Forward+, Vulkan 1.4.315, AMD Radeon RX 6700S, AMD Ryzen 7 6800HS.

- Rendered normal playback completed the whole introduction and advanced from actual video endings.
- The final rendered skip run explicitly checked that held Space advances opening to CHRONICLE and travel to the 1996 room.
- Mouse reconstruction activation and an immediately repeated E input produced one transition.
- Both wake-ups enabled control; scripted walking reached the wall without crossing it; door ray prompts, E interaction, opening/fade and Old Market completion passed.
- The original broader Phase 1A collision checks remain historical evidence; this pass did not independently retest every furniture face.
- Both presets were exercised through F8. Cinematic benchmarks ran after removing the room.
- Original television media and spatial routing remain. No new professional voice or full headphone listening review is claimed.
- Evidence: after/full_flow.log, after/skip_verified.log, benchmark.log and performance.json.
- One early test was interrupted when desktop input perturbed automated aiming. The harness now isolates the player mouse handler during its door check.
- A benchmark-script type error was corrected before collecting the reported measurements. Production scripts completed the rendered runs without parser errors.
- Desktop UI automation was unavailable in the resumed environment (usable CODEX_CLI_PATH missing). The tests above ran the real rendered Godot process using a scripted harness, not manual desktop input.

## Performance
Dedicated 1920 x 1080 samples, with no image recording during timing:

| Sample | Duration | Render loop FPS | p95 / p99 frame time | Maximum frame |
| --- | ---: | ---: | ---: | ---: |
| High, repeated forward/back walking | 12.03 s | 144.7 | 6.94 / 7.14 ms | 14.04 ms |
| Balanced, repeated forward/back walking | 12.02 s | 144.8 | 6.93 / 6.94 ms | 11.22 ms |
| 720p cinematic playback | 10.00 s | 144.5 | 6.94 / 6.94 ms | 13.89 ms |
| 1080p cinematic playback | 10.01 s | 141.3 | 8.20 / 10.84 ms | 25.14 ms |

The longer samples plateau near 144 FPS despite requesting disabled VSync; do not treat these as the GPU's uncapped ceiling. Shorter flow samples varied around 260–343 FPS. Avoid comparing those directly to the earlier 408 FPS baseline as if all timing conditions were identical.

Playback media time advanced 10.0059 seconds during 10.006 wall-clock seconds for 1080p. The above FPS measures the rendering loop, not the video's 24 FPS or an independently measured decoded-frame drop count. Godot-reported render memory was about 516–524 MiB in the dedicated test; this is not total driver-measured VRAM. No GPU bottleneck trace or future AI-inference concurrency benchmark was collected.

The results support High on this available AMD machine. **Qualifying Intel development/demo hardware validation remains pending.**

## Files and recovery
- Runtime changes: room_2026.tscn, phase1.tscn; player_controller, wake_up_controller, room_atmosphere, room_television, room_1996_dressing and phase1_sequence scripts.
- New helpers: room_quality.gd, chronicle_backdrop.gd, morning_facade.gd; new art/shaders/audio in game/assets/phase1d.
- Editable production: production/editing_project/build_room_polished.py, room_2026_polished.blend, generate_phase1d_surfaces.py, generate_phase1d_audio.py, export_runtime_high.py.
- Review harnesses: game/tests/phase1d_review.gd and phase1d_benchmark.gd. Run with --path game --resolution 1920x1080 --script tests/phase1d_review.gd -- --after --skip (omit --skip for normal playback; add --record for captured frames).
- Recovery: copy the contents of production/editing_project/phase_1c_checkpoint back into game. The checkpoint stores project.godot, assets, scenes and scripts directly.
- Production tracker, checklist, technical decisions, asset manifest and attributions updated.

## Remaining limitations
No external scanned assets could be acquired because the asset-host download failed. Custom furniture, fabric and exterior geometry still look simpler than the cinematic footage. No claim of AAA-quality assets is made.

The protagonist remains subtitle-only. Microsoft Zira remains temporary for CHRONICLE/news; source-video and voice redistribution terms require verification. Clean authorized generation exports were not found; branding was preserved. Optional realistic traffic/sirens/vendor recordings remain pending.

The playable flow is ready for continued development. Art approval, distribution rights, headphone listening, subjective movement review and Intel-machine validation remain before a public demonstration. Phase 2 has not been started.

