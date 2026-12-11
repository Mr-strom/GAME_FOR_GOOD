import math
import os
import random
import struct
import wave

OUT_DIR = os.path.join("CityOfEchoes", "game", "assets", "old_market", "audio")
os.makedirs(OUT_DIR, exist_ok=True)
SR = 22050


def write_wav(filename: str, samples: list[float]) -> None:
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        peak = max((abs(s) for s in samples), default=1.0)
        scale = 0.72 / max(peak, 1e-6)
        pcm = bytearray()
        for s in samples:
            val = max(-32767, min(32767, int(s * scale * 32767)))
            pcm.extend(struct.pack("<h", val))
        wf.writeframes(bytes(pcm))
    print("WROTE:", path)


def make_loop(duration: float, fn) -> list[float]:
    n = int(SR * duration)
    raw = [fn(i / SR, i) for i in range(n)]
    # Smooth crossfade last 0.15s with start for seamless looping
    fade_n = int(SR * 0.15)
    for k in range(fade_n):
        t = k / fade_n
        raw[n - fade_n + k] = raw[n - fade_n + k] * (1.0 - t) + raw[k] * t
    return raw


rng = random.Random(1996)

# 1. Tea stall simmering + occasional glass clink
clink_times = [0.8, 2.3, 4.1, 5.4]
def tea_fn(t: float, idx: int) -> float:
    hiss = (rng.random() * 2.0 - 1.0) * 0.12
    val = hiss
    for ct in clink_times:
        dt = t - ct
        if 0.0 <= dt < 0.22:
            env = math.exp(-dt * 22.0)
            val += env * (math.sin(2 * math.pi * 2450 * dt) * 0.45 + math.sin(2 * math.pi * 3680 * dt) * 0.25)
    return val

write_wav("tea_stall.wav", make_loop(6.0, tea_fn))

# 2. Vegetable market soft crowd murmur (band-limited warm chatter hum)
lp = [0.0, 0.0]
def market_fn(t: float, idx: int) -> float:
    n = rng.random() * 2.0 - 1.0
    lp[0] = lp[0] * 0.94 + n * 0.06
    lp[1] = lp[1] * 0.85 + lp[0] * 0.15
    mod = 0.65 + 0.35 * math.sin(2 * math.pi * 0.45 * t) * math.sin(2 * math.pi * 0.18 * t)
    return lp[1] * 2.2 * mod

write_wav("market_crowd.wav", make_loop(8.0, market_fn))

# 3. Construction site periodic hammer/chisel clink + scrape
hit_times = [0.5, 1.1, 1.7, 3.2, 3.85, 5.1]
def constr_fn(t: float, idx: int) -> float:
    val = (rng.random() * 2.0 - 1.0) * 0.05
    for ht in hit_times:
        dt = t - ht
        if 0.0 <= dt < 0.18:
            env = math.exp(-dt * 28.0)
            val += env * (math.sin(2 * math.pi * 920 * dt) * 0.6 + math.sin(2 * math.pi * 1480 * dt) * 0.3)
    return val

write_wav("construction.wav", make_loop(6.0, constr_fn))

# 4. Drainage trickle
dlp = [0.0]
def drain_fn(t: float, idx: int) -> float:
    n = rng.random() * 2.0 - 1.0
    dlp[0] = dlp[0] * 0.88 + n * 0.12
    bub = math.sin(2 * math.pi * (380 + 120 * math.sin(2 * math.pi * 1.7 * t)) * t) * 0.08
    return dlp[0] * 0.9 + bub

write_wav("drain_water.wav", make_loop(5.0, drain_fn))

# 5. Autorickshaw 2-stroke putt-putt loop
def rickshaw_fn(t: float, idx: int) -> float:
    f = 24.0
    pulse = math.sin(2 * math.pi * f * t) + 0.55 * math.sin(2 * math.pi * 2 * f * t) + 0.3 * math.sin(2 * math.pi * 3 * f * t)
    noise = (rng.random() * 2.0 - 1.0) * 0.12
    return pulse * 0.28 + noise

write_wav("rickshaw_engine.wav", make_loop(2.0, rickshaw_fn))
