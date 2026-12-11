"""Render the fictional loop from the existing moving shots and local narration."""
import json
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[1]
RUNTIME = PROJECT / "game/assets/television"
RUNTIME.mkdir(parents=True, exist_ok=True)
edit = json.loads((HERE / "news_timeline.json").read_text(encoding="utf-8"))

ass = """[Script Info]
ScriptType: v4.00+
PlayResX: 576
PlayResY: 432
[V4+ Styles]
Format: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding
Style: Brand,Segoe UI,25,&H00F9F4E9,&H00000000,&H00392A1A,&H00392A1A,-1,0,0,0,100,100,1,0,3,7,0,7,22,22,21,1
Style: Caption,Segoe UI,21,&H00F9F4E9,&H00000000,&H00392A1A,&H00392A1A,-1,0,0,0,100,100,0,0,3,8,0,2,26,26,35,1
Style: Note,Segoe UI,13,&H00F9F4E9,&H00000000,&H00392A1A,&H00392A1A,0,0,0,0,100,100,0,0,3,4,0,9,21,21,22,1
[Events]
Format: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text
"""
def stamp(seconds):
    return f"0:00:{seconds:05.2f}"

def caption(start, end, style, text):
    return f"Dialogue: 0,{stamp(start)},{stamp(end)},{style},,0,0,0,,{text}\n"

args, filters, video, audio = [], [], [], []
offset = 0
for i, shot in enumerate(edit["shots"]):
    args.extend(["-threads", "2", "-ss", str(shot["in"]), "-i",
                 str(PROJECT / "production/generated_videos/opening_2026" / shot["file"])])
    duration = shot["duration"]
    filters.append(f"[{i}:v]trim=duration={duration},setpts=PTS-STARTPTS,"
                   f"scale=-2:432,crop=576:432,setsar=1,fps=24[v{i}]")
    filters.append(f"[{i}:a]atrim=duration={duration},asetpts=PTS-STARTPTS,"
                   f"aresample=24000,aformat=channel_layouts=mono,volume=-13dB[a{i}]")
    video.append(f"[v{i}]")
    audio.append(f"[a{i}]")
    ass += caption(offset, offset + duration, "Caption", shot["headline"])
    offset += duration
ass += caption(0, offset, "Brand", "CHANDRAPUR NEWS")
ass += caption(0, offset, "Note", "FICTIONAL GAME BROADCAST")
(HERE / "news_graphics.ass").write_text(ass, encoding="utf-8")

def ffmpeg(*arguments):
    subprocess.run(["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
                    *arguments], cwd=HERE, check=True)

n = len(video)
filters.append("".join(video) + f"concat=n={n}:v=1:a=0,ass=news_graphics.ass[picture]")
filters.append("".join(audio) + f"concat=n={n}:v=0:a=1[bed]")
voice = HERE / "newsreader_temporary.wav"
if voice.exists():
    args.extend(["-i", str(voice)])
    filters.append(f"[{n}:a]aresample=24000,aformat=channel_layouts=mono,"
                   f"atempo={edit['voice_tempo']},adelay=400,apad[reader]")
    filters.append("[bed][reader]amix=inputs=2:normalize=0[mix]")
else:
    filters.append("[bed]anull[mix]")
filters.append(f"[mix]highpass=f=290,lowpass=f=3400,acompressor=threshold=0.13:ratio=3,"
               f"apad,atrim=duration={offset},afade=t=in:d=0.18,"
               f"afade=t=out:st={offset-.25}:d=0.25,alimiter=limit=0.87[audio]")
ffmpeg(*args, "-filter_complex_threads", "2", "-filter_complex", ";".join(filters),
       "-map", "[picture]", "-c:v", "libtheora", "-threads:v", "1", "-q:v", "6",
       str(RUNTIME / "chandrapur_news.ogv"),
       "-map", "[audio]", "-c:a", "pcm_s16le", str(RUNTIME / "chandrapur_news.wav"))
