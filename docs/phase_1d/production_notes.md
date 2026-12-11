# Phase 1D production notes

## Scope and recovery
The existing Phase 1C architecture, collisions, door signals, production masters and source clips are preserved. A full runtime recovery copy is in production/editing_project/phase_1c_checkpoint. Restore its contents to game to return to Phase 1C. Do not delete production masters.

## Creative decisions
- Replace the same cloudy texture across unrelated surfaces with separate 2K chalk, timber, painted-steel and tile maps. Weathering belongs near the floor and the window rather than uniformly across every wall.
- Two-tone olive lower walls and warm grey plaster give the apartment a modest residential identity. Keep the cold window and a small warm desk pool; reduce the blue ambient wash.
- Refine the existing Blender furniture, including bevels, bedding shape, stitched edges, page edges, conduit, an archive notice, local newspaper, labelled file, satchel and flask. The new GLB remains divided into named assemblies.
- Make the desk more specific to a municipal archivist through an original labelled Old Market drainage survey.
- Replace the 1996 window's flat shader rectangles with one non-playable neighbouring facade, with recessed openings, grilles, ledges and pipework. This is a framed exterior detail, not a playable city.
- Keep the six-second wake-up and exact standing-camera handoff. Add a brief eyelid opening/blink and resolving softness; no gameplay blur, camera sway or forced head bob.
- Walking speed is 1.9 m/s, with separate acceleration and firmer deceleration. Released mouse capture also suppresses walking input.
- CHRONICLE prioritizes the human question and reconstruction action. Quiet survey lines, spacing, border treatment and hover/focus states replace the flat default presentation.
- High uses 4x MSAA and SSIL. Balanced uses 2x MSAA without SSIL. F8 toggles during the room and persists through this run only. SSAO, modest glow and motivated shadowed lights remain.
- Add original quiet bedding friction/bed movement and a light room reverb bus for local sounds. Keep outdoor rain separate. Footsteps are slightly quieter with three pitch variations.
- Keep actual moving footage, baked subtitles, letterboxing, fictional channel and original provenance indicators intact. Hold Space for one second skips each cinematic through its normal next-stage handler.

## Media limitations
All ten discovered original clips are 1280 x 720. The existing MP4 masters are 1920 x 1080 canvases; they do not contain native 1080p detail throughout. New 1080p Theora quality-8 / Vorbis quality-5 runtime exports are separate files. They preserve the master's subtitle composition and avoid the extra 720p reduction. Previous runtime OGVs remain the Balanced fallback. No production master was re-edited or overwritten.

The protagonist remains subtitle-only. Microsoft Zira remains a temporary voice for CHRONICLE/news; no suitable professional local replacement was established. These voices and the existing AI source media still require distribution-terms verification. No authorized clean generation-source export was available locally. No watermark or provenance indicator was removed.

## Remaining art limitations
This is improved original procedural/Blender art, not scanned furniture or AAA photorealism. Bedding, curtain, plastic and wood still benefit from professional asset replacement; weathering and exterior detail remain economical. The rain backdrop inherits source-media terms. The new 1996 facade is only scenery through the existing window.

External asset download failed at DNS resolution for the Poly Haven download host. No downloaded scan assets or external models are claimed. No purchases, new software, new NPCs, backend, city or Phase 2 systems were introduced.

## Validation approach
Tests launch the configured main scene in a rendered Forward+ Godot process. A test harness injects movement and interaction input, checks stage changes and captures actual framebuffer images. This is automated rendered validation, not a claimed manual controller playtest. Mouse input is isolated during automated door aiming to prevent desktop movement from perturbing the test.

Representative frames from all ten source clips were reviewed; source metadata is saved. Both complete cinematics were allowed to finish during the normal-playback test. Final visual changes are followed by a skip-path regression run. Audio streams and bus routing are checked in implementation; headphone listening and subjective voice quality review remain recommended.

The highlights are a silent 10 FPS capture edit from actual rendered frames. Capture overhead is excluded from dedicated gameplay/playback benchmarks. They are evidence of rendering and presentation, not a claim of 10 FPS game performance.

