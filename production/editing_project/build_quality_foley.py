"""Produce short original contact sounds for the Ward 04 interaction props."""
from pathlib import Path
import math, random, struct, wave
output = Path(__file__).resolve().parents[2] / "game/assets/final_quality"
rate = 24000
rng = random.Random(409)
for key, hits, tone in [
    ("metal_lift", [(.02,.18,36),(.15,.14,27),(.34,.09,40)], (199,377,711,1307)),
    ("drawer_roll", [(.018,.14,45),(.10,.07,8),(.28,.11,44),(.39,.10,40)], (109,160,433)),
    ("latch", [(.034,.23,48),(.19,.07,12),(.29,.11,33)], (187,530,880)),
    ("step_stone", [(.015,.15,35),(.06,.08,42)], (72,97,153)),
    ("step_wood", [(.012,.16,47),(.08,.09,45)], (104,173,271)),
]:
    body=[]
    low=0.0
    for i in range(rate//2):
        t=i/rate
        white=rng.random()*2-1
        low=.82*low + .18*white
        v=0.0
        for start,gain,decay in hits:
            d=t-start
            if d>=0:
                carrier=.36*low + .13*white
                for j,f in enumerate(tone):
                    carrier+=.31/(j+1)*math.sin(math.tau*f*d)
                v+=gain*math.exp(-d*decay)*min(d/.005,1)*carrier
        body.append(struct.pack("<h", int(v*32767)))
    with wave.open(str(output/(key+".wav")),"wb") as w:
        w.setparams((1,2,rate,0,"NONE","not compressed"))
        w.writeframes(b"".join(body))
