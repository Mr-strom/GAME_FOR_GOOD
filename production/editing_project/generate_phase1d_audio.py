"""Original, deliberately quiet bedding friction and bed movement."""
from pathlib import Path
import numpy as np
import wave
out = Path(__file__).resolve().parents[2] / "game/assets/phase1d"
rate = 24000
rng = np.random.default_rng(1996)
t = np.arange(rate*2)/rate
noise = rng.normal(size=len(t))
f = np.fft.rfftfreq(len(t),1/rate)
noise = np.fft.irfft(np.fft.rfft(noise)/(1+(f/1300)**4))
noise /= np.std(noise)+.001
envelope = np.exp(-((t-.34)/.17)**2)*.025 + np.exp(-((t-1.19)/.26)**2)*.018
sound = noise*envelope + .012*np.sin(2*np.pi*(88*t+6*np.sin(3*t)))*np.sin(np.pi*t/2)**2
with wave.open(str(out/"bedding_movement.wav"),"wb") as w:
    w.setparams((1,2,rate,0,"NONE","not compressed"))
    w.writeframes((sound*32767).astype(np.int16).tobytes())
