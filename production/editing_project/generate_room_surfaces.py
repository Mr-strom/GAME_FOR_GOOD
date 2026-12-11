"""Generate original, compact PBR surface maps and desk paperwork."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "game/assets/phase1b/textures"
OUT.mkdir(parents=True, exist_ok=True)
N = 1024
rng = np.random.default_rng(26)
y, x = np.mgrid[0:N, 0:N] / N

def noise(w, h):
    grid = Image.fromarray(np.pad(rng.integers(0, 255, (h, w), dtype=np.uint8), 2, mode="wrap"))
    return np.asarray(grid.resize((N, N), Image.Resampling.BICUBIC, box=(2, 2, w+2, h+2)), dtype=np.float32) / 255 - .5

def save(name, base, variation, height, rough):
    rgb = np.clip(np.asarray(base)[None,None,:] + variation[:,:,None], 0, 255).astype("uint8")
    Image.fromarray(rgb).save(OUT / f"{name}_albedo.jpg", quality=91)
    gy, gx = np.gradient(height)
    normal = np.stack((-gx, -gy, np.ones_like(height)), axis=-1)
    normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
    Image.fromarray(np.uint8(np.clip(normal * 127.5 + 127.5, 0, 255))).save(OUT / f"{name}_normal.png")
    Image.fromarray(np.uint8(np.clip(rough, 0, 255))).save(OUT / f"{name}_rough.jpg", quality=90)

fine, medium, broad = noise(375, 375), noise(70, 68), noise(13, 12)
save("plaster", [150, 146, 130], 8*fine + 15*medium + 18*broad,
     .28*fine + .95*medium, 224 + 15*medium + 15*broad)
specks = noise(560, 525)
save("floor", [118, 112, 98], 13*specks + 12*medium + 21*broad,
     .24*specks + .55*medium, 177 + 30*broad + 22*medium)
grain = noise(190, 15) + .12 * np.sin((x*101 + broad*2.8 + medium*.45)*6.283)
save("timber", [108, 77, 52], 27*grain + 16*broad + 7*fine,
     .17*fine + .46*grain, 169 + 32*grain + 14*broad)
weave = np.sin(x*N*np.pi/2) * np.sin(y*N*np.pi/2)
save("cloth", [119, 123, 102], 8*weave + 15*broad + 10*medium,
     .14*weave + .25*fine, 226 + 12*broad + 8*weave)
save("metal", [104, 111, 106], 13*fine + 20*medium + 9*broad,
     .19*fine + .35*medium, 155 + 30*medium)

paper = Image.new("RGB", (1024, 1024), (203, 191, 159))
d = ImageDraw.Draw(paper)
for i in range(32, 994, 34):
    d.line((32, i, 992, i), fill=(171, 180, 163), width=1)
    d.line((i, 32, i, 992), fill=(171, 180, 163), width=1)
d.rectangle((27, 27, 997, 997), outline=(68, 97, 98), width=4)
d.text((68, 63), "CHANDRAPUR MUNICIPAL ARCHIVE  /  DRAINAGE SECTION", fill=(29, 62, 66))
d.text((68, 93), "WARD 04  |  CULVERT SURVEY  |  JUL 1996  |  SHEET 3 OF 7", fill=(29, 62, 66))
for i, line in enumerate([[(110,610),(340,610),(340,415),(585,415),(585,267),(833,267)],
                          [(110,639),(366,639),(366,443),(614,443),(614,295),(833,295)]]):
    d.line(line,fill=(38,73,80),width=6)
for px, py in [(337,625),(600,426),(700,282),(228,625)]:
    d.ellipse((px-21,py-21,px+21,py+21),outline=(49,91,94),width=4)
d.text((644,739),"COPY FOR RECORDS", fill=(132,65,47))
paper.save(OUT / "ward04_plan.jpg", quality=92)
