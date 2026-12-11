"""Render the two Phase 1 cinematics from the editable timeline with FFmpeg."""
import argparse
import json
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
OUTPUT = ROOT / "production/final_cinematics"
WIDTH, HEIGHT, ACTIVE_HEIGHT = 1920, 1080, 804

ASS_HEADER = """[Script Info]
ScriptType: v4.00+
PlayResX: 1920
PlayResY: 1080
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding
Style: Subtitle,Segoe UI,35,&H00F1F2F3,&H00000000,&H00111111,&H00000000,0,0,0,0,100,100,0,0,1,1,0,2,130,130,39,1
Style: Title,Segoe UI Semibold,60,&H00F1F2F3,&H00000000,&H00302720,&H00000000,0,0,0,0,100,100,6,0,1,1,1,5,40,40,30,1
Style: Label,Segoe UI Semibold,27,&H00EEEAE1,&H00000000,&H00352B23,&H00000000,0,0,0,0,100,100,2,0,1,1,0,7,105,105,169,1
Style: Date,Consolas,32,&H00DBF0D7,&H00000000,&H00342C20,&H00000000,0,0,0,0,100,100,2,0,1,1,0,7,105,105,169,1

[Events]
Format: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text
"""


def run(*args):
    subprocess.run(["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "warning", *args],
                   cwd=HERE, check=True)


def stamp(seconds, precision):
    units = round(seconds * 10**precision)
    seconds, fraction = divmod(units, 10**precision)
    minutes, seconds = divmod(seconds, 60)
    hours, minutes = divmod(minutes, 60)
    separator = "," if precision == 3 else "."
    return f"{hours:02}:{minutes:02}:{seconds:02}{separator}{fraction:0{precision}}"


def subtitle_text(cue):
    prefix = "CHRONICLE: " if cue["voice"] == "CHRONICLE" else ""
    return prefix + cue["text"]


def ass_event(start, end, style, line):
    return f"Dialogue: 0,{stamp(start, 2)},{stamp(end, 2)},{style},,0,0,0,,{line}\n"


def render(name, edit):
    clips = edit["shots"]
    opening = name == "opening_2026"
    length = edit["lead"] + sum(shot["duration"] for shot in clips) + edit["tail"]
    args = []
    graph = []
    video = []
    audio = []
    playhead = edit["lead"]

    def black(duration, label):
        graph.append(f"color=c=black:s={WIDTH}x{HEIGHT}:r=24:d={duration},setsar=1[{label}]")
        video.append(f"[{label}]")

    if edit["lead"]:
        black(edit["lead"], "intro")
    for i, shot in enumerate(clips):
        args.extend(("-threads", "1", "-i", str(ROOT / shot["source"])))
        start, duration = shot["inPoint"], shot["duration"]
        # Scale to a 16:9 working frame and crop vertically into the scope matte.
        # Source replacement retains aspect ratio via the scale and pad pair.
        vf = (f"trim=start={start}:duration={duration},setpts=PTS-STARTPTS,fps=24,"
              "scale=1280:720:force_original_aspect_ratio=decrease:force_divisible_by=2,"
              "pad=1280:720:(ow-iw)/2:(oh-ih)/2,"
              f"crop=1280:536:0:{shot['cropY']},scale={WIDTH}:{ACTIVE_HEIGHT}:flags=lanczos,"
              "setsar=1,eq=saturation=0.94:gamma=1.025")
        if opening and i == 0:
            vf += ",fade=t=in:d=0.75"
        if i == len(clips) - 1:
            vf += f",fade=t=out:st={duration - 0.8 if opening else duration - 0.125}:"
            vf += "d=0.8" if opening else "d=0.125:color=0xD8E5E2"
        vf += f",pad={WIDTH}:{HEIGHT}:0:(oh-ih)/2,format=yuv420p"
        graph.append(f"[{i}:v]{vf}[v{i}]")
        video.append(f"[v{i}]")

        # Extend the ambience around the visual cut where source handles allow.
        pre = min(start, 1 if i == 0 and opening else 0.25, playhead)
        post = min(0.45, 10 - start - duration) if i < len(clips)-1 else 0
        bed_duration = pre + duration + max(0, post)
        fade_out = 0.35 if opening else (1.25 if i == 0 else 0.7)
        af = (f"atrim=start={start-pre}:duration={bed_duration},asetpts=PTS-STARTPTS,"
              "aresample=48000,aformat=channel_layouts=stereo,highpass=f=55,"
              "acompressor=threshold=0.1:ratio=2.5:attack=12:release=200,"
              f"volume={shot['gainDb']}dB,afade=t=in:d=0.3,"
              f"afade=t=out:st={bed_duration-fade_out}:d={fade_out},"
              f"adelay={round((playhead-pre)*1000)}:all=1")
        if not opening and i == 0:
            af = af.replace("highpass=f=55,", "highpass=f=55,lowpass=f=1650,aecho=0.8:0.4:75:0.22,")
            af = af.replace(",adelay=", f",atrim=duration={bed_duration},adelay=")
        graph.append(f"[{i}:a]{af}[a{i}]")
        audio.append(f"[a{i}]")
        playhead += duration
    black(edit["tail"], "outro")

    events = []
    for start, end, style, line in edit["graphics"]:
        fades = r"{\fad(550,450)}" if style == "Title" else (
            r"{\fad(100,100)}" if style == "Date" else r"{\fad(220,220)}")
        events.append(ass_event(start, end, style, fades + line))

    srt = []
    voice_input = len(clips)
    for i, cue in enumerate(edit["cues"], 1):
        start, end = cue["start"], cue["end"]
        line = subtitle_text(cue)
        events.append(ass_event(start, end, "Subtitle", line))
        srt.append(f"{i}\n{stamp(start, 3)} --> {stamp(end, 3)}\n{line}\n")
        if "asset" in cue:
            folder = "chronicle_voice" if cue["voice"] == "CHRONICLE" else "narration"
            args.extend(("-i", str(ROOT / "production" / folder / cue["asset"])))
            graph.append(
                f"[{voice_input}:a]aresample=48000,aformat=channel_layouts=stereo,"
                f"atempo={cue.get('tempo', 1)},highpass=f=105,lowpass=f=6500,"
                "acompressor=threshold=0.1:ratio=2,volume=-1dB,"
                f"adelay={round(start*1000)}:all=1[voice{voice_input}]")
            audio.append(f"[voice{voice_input}]")
            voice_input += 1

    if not opening:
        graph.append("anoisesrc=color=pink:r=48000:a=0.14:d=13.85:seed=1996,"
                     "highpass=f=65,lowpass=f=240,afade=t=in:d=9,"
                     "afade=t=out:st=13.25:d=0.6,aformat=channel_layouts=stereo[rumble]")
        audio.append("[rumble]")

    ass = HERE / f".{name}.ass"
    ass.write_text(ASS_HEADER + "".join(events), encoding="utf-8")
    try:
        graph.append("".join(video) + f"concat=n={len(video)}:v=1:a=0,ass={ass.name}[picture]")
        graph.append("".join(audio) + f"amix=inputs={len(audio)}:normalize=0,"
                     f"alimiter=limit=0.88:level=0:latency=1,apad,atrim=duration={length}[sound]")
        mp4 = OUTPUT / f"{name}_final.mp4"
        partial = mp4.with_suffix(".rendering.mp4")
        run("-y", *args, "-filter_complex_threads", "2", "-filter_complex", ";".join(graph),
            "-map", "[picture]", "-map", "[sound]", "-c:v", "libx264", "-threads:v", "6",
            "-preset", "fast", "-crf", "18", "-c:a", "aac", "-b:a", "192k",
            "-movflags", "+faststart", str(partial))
        partial.replace(mp4)
        (OUTPUT / f"{name}_subtitles.srt").write_text("\n".join(srt), encoding="utf-8")

        encoders = subprocess.check_output(["ffmpeg", "-hide_banner", "-encoders"], text=True)
        if "libtheora" in encoders and "libvorbis" in encoders:
            ogv = OUTPUT / f"{name}_final.ogv"
            partial_ogv = ogv.with_suffix(".rendering.ogv")
            run("-y", "-threads", "2", "-i", str(mp4), "-vf", "scale=1280:720:flags=lanczos", "-c:v", "libtheora", "-threads:v", "1", "-q:v", "8",
                "-c:a", "libvorbis", "-q:a", "5", str(partial_ogv))
            partial_ogv.replace(ogv)
        else:
            print(f"{name}: Theora/Vorbis encoders unavailable.", flush=True)
    finally:
        ass.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sequence", nargs="?", choices=["opening_2026", "time_travel"])
    selected = parser.parse_args().sequence
    timeline = json.loads((HERE / "cinematic_timeline.json").read_text(encoding="utf-8"))
    for name, edit in timeline.items():
        if selected is None or name == selected:
            print(f"Rendering {name}", flush=True)
            render(name, edit)
