import os
from PIL import Image, ImageDraw, ImageFont

W, H = 1400, 1100
# World bounds: X in [-46, +54] (100m), Z in [-52, +68] (120m)
# Map North (+Z) up, East (+X) right
MIN_X, MAX_X = -46.0, 54.0
MIN_Z, MAX_Z = -52.0, 68.0

def wx(x: float) -> int:
    return int(80 + (x - MIN_X) / (MAX_X - MIN_X) * (W - 160))

def wz(z: float) -> int:
    # +Z is UP (North)
    return int(H - 90 - (z - MIN_Z) / (MAX_Z - MIN_Z) * (H - 180))

def wrect(draw, x0, z0, x1, z1, fill, outline=None, width=2):
    px0, px1 = min(wx(x0), wx(x1)), max(wx(x0), wx(x1))
    pz0, pz1 = min(wz(z0), wz(z1)), max(wz(z0), wz(z1))
    draw.rectangle([px0, pz0, px1, pz1], fill=fill, outline=outline, width=width)

img = Image.new("RGB", (W, H), "#EFE6D0")
draw = ImageDraw.Draw(img)

# Paper border & subtle grid
draw.rectangle([24, 24, W - 24, H - 24], outline="#5A4A38", width=4)
draw.rectangle([34, 34, W - 34, H - 34], outline="#8B775F", width=1)
for gx in range(-40, 55, 10):
    draw.line([(wx(gx), 80), (wx(gx), H - 80)], fill="#E2D6BC", width=1)
for gz in range(-50, 70, 10):
    draw.line([(70, wz(gz)), (W - 70, wz(gz))], fill="#E2D6BC", width=1)

# Roads & Walkable Lanes
wrect(draw, -4.0, -46.0, 4.0, 40.0, "#6E6A62", "#3E3B36", 2)      # Old Market Main Road
wrect(draw, -6.5, -46.0, -4.0, 36.0, "#B8AD96")                     # West Pavement & Drain
wrect(draw, 4.0, -46.0, 6.5, 36.0, "#B8AD96")                       # East Pavement
wrect(draw, -4.5, -46.0, -4.0, 36.0, "#3A5F6F")                     # West Open Drainage Channel

# New East Residential Lane & Courtyard (Shanti Nagar)
wrect(draw, 6.5, -32.0, 44.0, -27.5, "#9A907C", "#5E5548", 1)       # South Residential Alley
wrect(draw, 16.0, -32.0, 44.0, -6.0, "#CFC3AA", "#6E6352", 1)       # Shanti Nagar Courtyard
wrect(draw, 22.0, -6.0, 38.0, 26.0, "#A89E88", "#5E5548", 1)        # North-East Connector to Water Supply
wrect(draw, 6.5, 12.0, 24.0, 16.5, "#9A907C", "#5E5548", 1)         # Sabzi Mandi -> Water Supply Connector

# New West Side Street & Infrastructure Loop (Karigar Galli)
wrect(draw, -36.0, -32.0, -6.5, -27.5, "#9A907C", "#5E5548", 1)     # South-West Alley
wrect(draw, -36.0, -32.0, -20.0, 30.0, "#9A907C", "#5E5548", 1)     # Karigar Galli N-S Street
wrect(draw, -38.0, 10.0, -6.5, 32.0, "#C4B497", "#6B5A42", 2)       # Expanded Infrastructure & Culvert Yard

# Landmarks & Buildings
wrect(draw, -10.5, -41.0, -6.5, -34.0, "#C89B54", "#4A3620", 2)     # Protagonist Residence
wrect(draw, 6.5, -27.0, 10.5, -24.0, "#C85A3C", "#4A2018", 2)       # Tea Stall (Accessible Alcove)
wrect(draw, -10.5, -20.0, -6.5, -10.0, "#4B7A72", "#1E3A35", 2)     # Kirana / STD-PCO
wrect(draw, 6.5, -2.0, 15.0, 14.0, "#6E9B56", "#2B4A1E", 2)         # Sabzi Mandi Plaza
wrect(draw, -12.0, 40.0, 12.0, 62.0, "#3D625B", "#162A26", 3)       # Municipal Office + Accessible Interior
wrect(draw, 24.0, 14.0, 38.0, 26.0, "#4B86A8", "#1D3B4D", 2)        # Public Water Supply (Jal Kendra)
wrect(draw, -20.0, -25.0, -14.0, -17.0, "#4E6888", "#1E2C3E", 2)    # Cycle & Scooter Workshop (Accessible)
wrect(draw, -27.0, -10.0, -21.0, -2.0, "#B88A4A", "#4A3618", 2)     # Neem Chowk & Shrine

# Residential buildings framing courtyard
for rx0, rz0, rx1, rz1 in [(18,-39,28,-33), (30,-39,40,-33), (18,-5,26,3), (39,-26,46,-10)]:
    wrect(draw, rx0, rz0, rx1, rz1, "#B89A74", "#5A4832", 2)

# Traffic Loop Arrows (Left-hand Indian lanes)
draw.line([(wx(-1.65), wz(-38)), (wx(-1.65), wz(30)), (wx(1.65), wz(30)), (wx(1.65), wz(-38)), (wx(-1.65), wz(-38))], fill="#B5382A", width=3)

# Labels
try:
    font_title = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 26)
    font_lbl = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 14)
    font_sm = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 12)
except Exception:
    font_title = font_lbl = font_sm = ImageFont.load_default()

draw.text((54, 44), "CHANDRAPUR — WARD 04 (1996)  |  EXPANDED OLD MARKET DISTRICT (~155m x 100m)", fill="#241C14", font=font_title)

labels = [
    (-8.5, -37.5, "1996 Residence\n(Spawn)", "#1E160E"),
    (8.5, -25.5, "Tea Stall\n(Alcove)", "#FFFFFF"),
    (10.8, 6.0, "Sabzi Mandi\n& Fatima", "#FFFFFF"),
    (0.0, 51.0, "MUNICIPAL OFFICE\n(Reception, Records, Engineer)", "#FFF4D2"),
    (29.0, -19.0, "SHANTI NAGAR\nRESIDENTIAL COURTYARD", "#2B2218"),
    (31.0, 20.0, "PUBLIC WATER\nSUPPLY (Jal Kendra)", "#FFFFFF"),
    (-28.0, 21.0, "EXPANDED INFRASTRUCTURE\n& CULVERT YARD (Bhalerao)", "#2B1E12"),
    (-17.0, -21.0, "Cycle\nWorkshop", "#FFFFFF"),
    (-24.0, -6.0, "Neem Chowk", "#1E160E"),
    (0.0, -8.0, "OLD MARKET\nMAIN ROAD\n(96m)", "#FFFFFF"),
    (-4.5, 10.6, "Blocked Drain", "#122630"),
]
for lx, lz, txt, col in labels:
    draw.multiline_text((wx(lx) - 45, wz(lz) - 12), txt, fill=col, font=font_lbl, align="center")

# Legend
wrect(draw, 33.0, 44.0, 52.0, 65.0, "#F7F0DF", "#5A4A38", 2)
draw.text((wx(34.0), wz(63.5)), "LEGEND", fill="#241C14", font=font_lbl)
legend_items = [
    ("#6E6A62", "Main Road (Left-hand Traffic)"),
    ("#CFC3AA", "Walkable Lanes & Courtyards"),
    ("#3A5F6F", "West Open Drainage Channel"),
    ("#3D625B", "Accessible Municipal Interior"),
    ("#4B86A8", "Public Water Supply"),
    ("#B5382A", "Autorickshaw Traffic Loop"),
]
for idx, (col, desc) in enumerate(legend_items):
    y0 = wz(60.0 - idx * 2.8)
    draw.rectangle([wx(34.0), y0, wx(35.8), y0 + 14], fill=col, outline="#333")
    draw.text((wx(36.4), y0), desc, fill="#2B2218", font=font_sm)

for out_path in [
    "CityOfEchoes/docs/world_design/expanded_old_market_map.png",
    "CityOfEchoes/game/assets/phase4/ward04_map.png",
]:
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path)
    print("SAVED:", out_path)
