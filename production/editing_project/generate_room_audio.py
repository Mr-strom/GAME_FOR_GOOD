"""Original synthesized in-room sound beds, with seamless periodic loops."""
from pathlib import Path
import wave
import numpy as np
out = Path(__file__).resolve().parents[2] / "game/assets/phase1b"
rate = 24000
rng = np.random.default_rng(2026)

def noise(t, lo, hi):
    x = rng.normal(size=t.size)
    frequencies = np.fft.rfftfreq(x.size, 1/rate)
    response = (frequencies / (frequencies + lo))**3 / (1 + (frequencies/hi)**4)
    result = np.fft.irfft(np.fft.rfft(x)*response, n=x.size)
    return result / max(np.std(result), .001)

def write(name, values):
    with wave.open(str(out / (name + ".wav")), "wb") as f:
        f.setparams((1,2,rate,0,"NONE","not compressed"))
        f.writeframes(np.int16(np.clip(values,-1,1)*32767).tobytes())

t = np.arange(rate*32)/rate
rain = noise(t, 160, 1250)*.11 + noise(t, 950, 4500)*.024
thunder = noise(t, 17, 71)*.075*np.exp(-((t-21.5)/2.4)**2)
write("monsoon", rain*(.86+.11*np.sin(2*np.pi*t/16))+thunder)
t = np.arange(rate*4)/rate
write("fan_motor", .078*np.sin(2*np.pi*100*t)*(1+.22*np.sin(2*np.pi*7*t)) + .035*noise(t,50,250))
write("crt_hiss", .044*noise(t,510,2800)+.023*np.sin(2*np.pi*100*t))
t = np.arange(round(rate*1.23))/rate
envelope = np.sin(np.pi*t/1.23)**2
creak = np.sin(2*np.pi*(90*t + 28*np.sin(t*3))) * (.45+.55*np.sin(t*29)**4)
write("door_creak", envelope*(.13*creak + .078*noise(t,170,1250)) + .07*noise(t,600,4200)*np.exp(-((t-.06)/.025)**2))
