"""Build original Phase 1C desk documents and compact positional audio."""
from pathlib import Path
import wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont

out = Path(__file__).resolve().parents[2] / "game/assets/phase1c"
out.mkdir(parents=True, exist_ok=True)

def font(size, bold=False):
    path = Path("C:/Windows/Fonts") / ("segoeuib.ttf" if bold else "segoeui.ttf")
    return ImageFont.truetype(str(path), size) if path.exists() else ImageFont.load_default(size=size)

paper = Image.new("RGB",(770,990),(221,208,175))
draw = ImageDraw.Draw(paper)
draw.rectangle((29,27,741,961), outline=(123,105,72),width=3)
ink=(50,58,52)
for y,label,size in [(102,"CHANDRAPUR MUNICIPAL OFFICE",35),(174,"APPOINTMENT LETTER",32),
                     (285,"JUNIOR MUNICIPAL OFFICER",41),(357,"YEAR: 1996",39),
                     (502,"Report to the Old Market ward office.",29),
                     (550,"Bring the printed drainage records.",29)]:
    draw.text((385,y),label,anchor="ma",font=font(size,y < 400),fill=ink)
draw.line((90,245,680,245),fill=ink,width=2)
draw.ellipse((488,712,673,892),outline=(118,65,57),width=5)
draw.text((581,799),"WARD 04",anchor="mm",font=font(25,True),fill=(118,65,57))
paper.save(out/"appointment_1996.png")

cal = Image.new("RGB",(480,650),(225,215,181))
d = ImageDraw.Draw(cal)
d.rectangle((0,0,480,152),fill=(123,73,53))
d.text((240,77),"CHANDRAPUR 1996",anchor="mm",font=font(33,True),fill=(248,231,190))
d.text((240,202),"JULY",anchor="mm",font=font(45,True),fill=ink)
for i,ch in enumerate("MTWTFSS"):
    d.text((60+i*60,279),ch,anchor="mm",font=font(28,True),fill=ink)
for i in range(31):
    d.text((60+i%7*60,337+i//7*57),str(i+1),anchor="mm",font=font(29),fill=ink)
cal.save(out/"calendar_1996.png")

clock=Image.new("RGBA",(256,256),(0,0,0,0))
d=ImageDraw.Draw(clock)
d.ellipse((1,1,254,254),fill=(77,66,50))
d.ellipse((13,13,242,242),fill=(223,212,181))
for i in range(12):
    a=i*np.pi/6
    d.text((128+87*np.sin(a),128-87*np.cos(a)),str(i or 12),anchor="mm",font=font(19,True),fill=ink)
d.line((128,128,84,91),fill=ink,width=7)
d.line((128,128,147,65),fill=ink,width=4)
clock.save(out/"clock.png")

rate=24000
rng=np.random.default_rng(1996)
def band(t,lo,hi):
    signal=rng.normal(size=t.size)
    f=np.fft.rfftfreq(t.size,1/rate)
    out=np.fft.irfft(np.fft.rfft(signal)*(f/(lo+f))**4/(1+(f/hi)**5),n=t.size)
    return out / max(np.std(out),.001)

def write(name,y):
    with wave.open(str(out/(name+".wav")),"wb") as wav:
        wav.setparams((1,2,rate,0,"NONE","not compressed"))
        wav.writeframes(np.int16(np.clip(y,-1,1)*32767).tobytes())

t=np.arange(rate*24)/rate
morning=.034*band(t,140,760)+.012*band(t,500,2600)
for when,hz in [(1.4,2770),(1.64,3020),(4.2,2420),(4.41,2690),(10.2,3150),
                (15.4,2570),(15.65,2790),(19.2,3130),(22.0,2520)]:
    u=t-when
    k=(u>=0)&(u<.20)
    z=u[k]
    morning[k] += .13*np.sin(np.pi*z/.20)**2*np.sin(2*np.pi*(hz*z+370*z*z+11*z*np.sin(z*24)))
for when in (6.7,7.03):
    u=t-when
    k=(u>=0)&(u<1.2)
    z=u[k]
    morning[k]+=(.12*np.sin(2*np.pi*1880*z)+.042*np.sin(2*np.pi*2531*z))*(1-np.exp(-200*z))*np.exp(-7*z)
write("morning",morning)
t=np.arange(rate*9)/rate
hum=(np.sin(2*np.pi*82*t)*.062+np.sin(2*np.pi*123*t)*.021+.017*band(t,150,700))
write("terminal",hum*(.56+.09*np.sin(2*np.pi*t/3)))
for i in range(3):
    t=np.arange(int(rate*.19))/rate
    foot=(.12*band(t,60,220)+.042*band(t,210,1700)+.019*band(t,680,3100))
    foot*= (1-np.exp(-320*t))*np.exp(-26*t)*np.minimum(1,(.19-t)*42)
    write(f"step_{i+1}",foot)
