"""Export separate High-preset runtime videos; preserve all existing masters."""
from pathlib import Path
import subprocess
root = Path(__file__).resolve().parents[2]
for stem in ("opening_2026", "time_travel"):
    source = root / "production/final_cinematics" / (stem + "_final.mp4")
    target = root / "game/assets/cinematics" / (stem + "_1080p.ogv")
    subprocess.run(["ffmpeg", "-n", "-i", str(source), "-c:v", "libtheora",
                    "-q:v", "8", "-threads", "1", "-r", "24",
                    "-c:a", "libvorbis", "-q:a", "5", str(target)], check=True)
