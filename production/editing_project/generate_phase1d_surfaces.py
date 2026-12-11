"""Original Phase 1D close-range surfaces and archive graphics."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[2]
out=root/"game/assets/phase1d"
out.mkdir(parents=True,exist_ok=True)
n=2048
rng=np.random.default_rng(1926)
y,x=np.mgrid[0:n,0:n]/n
def field(w,h):
    a=rng.random((h,w)).astype(np.float32)
    a=np.pad(a,2,mode="wrap")
    return np.array(Image.fromarray(a).resize((n,n),Image.Resampling.BICUBIC,box=(2,2,w+2,h+2)))-.5
fine=field(610,610)
broad=field(9,9)
def maps(name,base,variation,height,rough):
    Image.fromarray(np.uint8(np.clip(np.array(base)[None,None,:]+variation[:,:,None],0,255))).save(out/(name+"_albedo.jpg"),quality=94)
    gy,gx=np.gradient(height)
    normals=np.stack((-gx,-gy,np.ones_like(gx)),axis=-1)
    normals/=np.linalg.norm(normals,axis=-1,keepdims=True)
    Image.fromarray(np.uint8(normals*127.5+127.5)).save(out/(name+"_normal.png"))
    Image.fromarray(np.uint8(np.clip(rough,0,255))).save(out/(name+"_rough.jpg"),quality=93)
maps("plaster",[181,176,158],3*fine+3*broad,.25*fine,229+7*fine)
grain=field(380,19)*.55+field(107,7)*.23
knots=np.sin((x*115+field(7,15)*.8)*np.pi*2)*.045
maps("timber",[103,77,53],31*(grain+knots)+5*fine,.13*fine+.24*grain,184+16*grain)
maps("metal",[94,105,99],2.5*fine+3*broad,.08*fine,189+8*fine)
maps("floor",[137,132,119],5*fine+8*broad+4*field(51,51),.25*fine,182+14*broad)
# Original readable fictional documents.
def font(size,bold=False):
    return ImageFont.truetype("C:/Windows/Fonts/"+("segoeuib.ttf" if bold else "segoeui.ttf"),size)
for name,title,sub in [("archive_notice","CHANDRAPUR MUNICIPAL RECORDS","DRAINAGE / WARD 04"),
                       ("newspaper","THE CHANDRAPUR POST","WATER RISES. ANSWERS WAIT."),
                       ("file_cover","PUBLIC WORKS DEPARTMENT","UNRESOLVED COMPLAINTS / 1996")]:
    im=Image.new("RGB",(1024,1400),(210,199,170));d=ImageDraw.Draw(im)
    d.rectangle((39,39,985,1361),outline=(104,101,82),width=2)
    d.text((72,90),title,font=font(36,True),fill=(43,53,49))
    d.line((72,156,952,156),fill=(63,70,58),width=3)
    d.text((72,190),sub,font=font(32,True),fill=(70,76,61))
    if name=="archive_notice":
        for i,line in enumerate(["Missing drainage blueprints.","Unresolved citizen complaints.","Contractor payment records.","","ORIGIN YEAR: 1996","","Return original files to the archive."]):
            d.text((72,310+i*80),line,font=font(29),fill=(67,66,54))
        d.rectangle((530,1060,911,1190),outline=(132,64,47),width=4)
        d.text((555,1102),"REVIEW PENDING",font=font(31,True),fill=(132,64,47))
    elif name=="newspaper":
        d.text((74,273),"MONSOON SPECIAL  |  2026",font=font(22),fill=(67,66,54))
        for col in range(3):
            for row in range(39):
                yy=365+row*22
                length=int(rng.integers(160,260))
                d.line((73+col*301,yy,73+col*301+length,yy),fill=(100,95,78),width=3)
    else:
        d.text((75,410),"REFERENCE 04 / 17",font=font(31),fill=(70,76,61))
        d.text((75,505),"Municipal drainage works",font=font(31),fill=(70,76,61))
        d.text((75,600),"Historical records division",font=font(26),fill=(70,76,61))
    im.save(out/(name+".jpg"),quality=95)
