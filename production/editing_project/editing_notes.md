# Editing Notes

Run `python production/editing_project/render_cinematics.py` from the project root. Pass `opening_2026` or `time_travel` to render one sequence. Requires FFmpeg on PATH with libass, libx264, and AAC. Theora and Vorbis encoders enable OGV output.

Edit `cinematic_timeline.json` to change source paths, source in-points, shot durations, vertical framing, audio gain, voice assets, or timed text. Adjust cues after changing shot durations. Source replacements should have a usable audio stream and enough footage for the selected in-point and duration. The delivered masters include open subtitles, and separate SRTs carry the same lines.

The render opens on black with source city ambience, uses hard visual cuts with overlapping ambience, and shifts to the quieter archive at the records reveal. Shot 06 shows the municipal complaints office. Clean text identifies the records and CHRONICLE independently of the generated text. Time travel narrows the street sound, adds a quiet synthesized rumble, and uses the 2026–1996 counter before the flash and black handoff. No external music, birds, or bicycle bell assets were available or used.

The 720p footage is upscaled on a 1080p canvas with a 1920 × 804 active picture. All shots use their original 24 fps motion. Godot can play the OGV deliverables in a VideoStreamPlayer and transition on its finished signal. The opening hands off to the reconstruction menu. Time travel hands off to the 1996 room.

The Godot OGV exports use a 1280 × 720 canvas for playback, with the same scope framing. To add recorded protagonist lines, save each WAV in production/narration and add its filename as the cue's asset field. CHRONICLE WAVs are read from production/chronicle_voice.
