"""Generate the four original Ward 04 story heads. Run from Blender background."""
from pathlib import Path
from math import sin, cos, pi, exp, sqrt
import bpy

root = Path(__file__).resolve().parents[2]
out = root / "game/assets/frontend_overhaul"
out.mkdir(parents=True, exist_ok=True)

def mat(name, color, roughness=.72):
    material = bpy.data.materials.new(name)
    material.diffuse_color = (*color, 1)
    material.use_nodes = True
    bsdf = material.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Roughness"].default_value = roughness
    return material

def point(x,y,z):
    return (x,-z,y)

def oval(name, x,y,z, sx,sy,sz, material, parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, location=point(x,y,z))
    obj=bpy.context.object
    obj.name=name
    obj.scale=(sx,sz,sy)
    obj.data.materials.append(material)
    for poly in obj.data.polygons:
        poly.use_smooth=True
    if parent:
        obj.parent=parent
        obj.matrix_parent_inverse=parent.matrix_world.inverted()
    return obj

def g(x,y,cx,cy,w,h):
    return exp(-((x-cx)/w)**2-((y-cy)/h)**2)

def face(profile, width, height, skin, hair, old=False, mustache=False, bun=False, glasses=False, cap=False):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    complexion=mat("Skin",skin)
    cheek=mat("Warm skin",tuple(c*e for c,e in zip(skin,(1.05,.94,.91))))
    dark=mat("Hair",hair)
    lip=mat("Lips",tuple(c*e for c,e in zip(skin,(.60,.42,.41))))
    mouth=mat("Mouth shadow",(.032,.011,.009))
    white=mat("Warm sclera",(.36,.30,.23))
    iris=mat("Dark brown iris",(.042,.024,.013))
    pupil=mat("Pupil",(.009,.006,.004))
    rim=mat("Frame metal",(.080,.074,.060),.42)
    ivory=mat("Cotton cap",(.62,.57,.45))
    gold=mat("Brass",(.44,.27,.063),.42)
    vertices=[]; faces=[]; colors=[]
    rings=78; steps=112
    for j in range(rings+1):
        latitude=-pi/2 + pi*j/rings
        t=sin(latitude); taper=cos(latitude)
        y=.128+height*t
        jaw=1-.16*g(0,y,0,.052,1,.034)+.045*g(0,y,0,.105,1,.036)
        for i in range(steps):
            a=2*pi*i/steps
            front=max(0,cos(a))
            x=sin(a)*taper*width*jaw
            z=cos(a)*taper*.092-.012
            if front>0:
                relief=.034*g(x,y,0,.120,.020,.020)+.024*g(x,y,0,.142,.012,.037)
                relief+=.010*g(abs(x),y,.015,.114,.008,.010)
                relief+=.011*g(abs(x),y,.045,.126,.023,.028)
                relief-=.021*g(abs(x),y,.033,.156,.021,.013)
                relief+=.012*g(abs(x),y,.034,.174,.028,.010)
                relief+=.014*g(x,y,0,.092,.033,.023)+.021*g(x,y,0,.055,.030,.021)
                relief-=.003*g(x,y,0,.081,.031,.004)
                if old:
                    relief-=.004*g(abs(x),y,.046,.137,.027,.004)
                z+=front**3*relief
            vertices.append(point(x,y,z))
            colors.append(1 if front>.5 and (.078<y<.092 and abs(x)<.029 or g(abs(x),y,.042,.125,.020,.018)>.75) else 0)
    for j in range(rings):
        for i in range(steps):
            a=j*steps+i; b=j*steps+(i+1)%steps
            faces.append((a,b,b+steps,a+steps))
    mesh=bpy.data.meshes.new("Sculpted face");mesh.from_pydata(vertices,[],faces);mesh.update()
    head=bpy.data.objects.new("Skin",mesh);bpy.context.collection.objects.link(head)
    mesh.materials.append(complexion);mesh.materials.append(cheek)
    for polygon in mesh.polygons:
        polygon.use_smooth=True
        polygon.material_index=colors[polygon.vertices[0]]
    # Bone origin is at the base of the head.
    oval("Neck",0,.026,-.008,.051,.064,.052,complexion)
    for side in (-1,1):
        oval("Ear",side*width*.97,.125,-.006,.017,.034,.022,complexion)
        oval("Ear recess",side*(width+.002),.130,.010,.007,.018,.012,cheek)
        if bun:
            oval("Brass earring",side*(width+.006),.099,.012,.006,.008,.005,gold)
        x=side*.033
        aperture=bpy.data.objects.new("BlinkEyeL" if side<0 else "BlinkEyeR",None)
        bpy.context.collection.objects.link(aperture)
        aperture.location=point(x,.156,.067)
        bpy.context.view_layer.update()
        oval("Eye aperture",x,.156,.069,.018,.0057,.012,white,aperture)
        oval("Iris",x,.156,.080,.008,.006,.002,iris,aperture)
        oval("Pupil",x,.156,.081,.003,.003,.001,pupil,aperture)
        oval("Brow",x,.178,.080,.022,.0035,.006,dark)
        oval("Nostril",side*.011,.113,.107,.005,.003,.002,mouth)
        if glasses:
            bpy.ops.mesh.primitive_torus_add(major_segments=36,minor_segments=8,location=point(x,.156,.085),rotation=(pi/2,0,0),major_radius=.021,minor_radius=.0015)
            ob=bpy.context.object;ob.name="Spectacle rim";ob.scale.y=.73
            ob.data.materials.append(rim)
    if glasses:
        oval("Spectacle bridge",0,.159,.085,.018,.002,.002,rim)
    oval("Mouth line",0,.086,.097,.026,.0025,.003,mouth)
    oval("LowerLip",0,.081,.095,.022,.0035,.005,lip)
    if mustache:
        for side in (-1,1):
            ob=oval("Moustache",side*.013,.096,.094,.016,.004,.006,dark)
            ob.rotation_euler.y=side*.15
    # Hairline follows a scalp cap, with exposed temples and a distinct rear silhouette.
    vertices=[];faces=[]
    for j in range(27):
        for i in range(64):
            a=2*pi*i/64
            end=1.29 + .54*(1-cos(a))*.5 + (.09*sin(a*2) if not bun else 0)
            t=.001+end*j/26
            vertices.append(point(sin(a)*sin(t)*width*1.035,.139+cos(t)*height*1.00,cos(a)*sin(t)*.094-.016))
    for j in range(26):
        for i in range(64):
            a=j*64+i;b=j*64+(i+1)%64
            faces.append((a,a+64,b+64,b))
    hair_mesh=bpy.data.meshes.new("Hairline")
    hair_mesh.from_pydata(vertices,[],faces);hair_mesh.update()
    hair_obj=bpy.data.objects.new("Hairline",hair_mesh);bpy.context.collection.objects.link(hair_obj)
    hair_mesh.materials.append(dark)
    for poly in hair_mesh.polygons: poly.use_smooth=True
    if bun:
        oval("Tied hair",0,.138,-.108,.050,.054,.038,dark)
    if cap:
        oval("Folded cotton topi",0,.237,-.007,.089,.036,.099,ivory)
    bpy.ops.export_scene.gltf(filepath=str(out/(profile+".glb")),export_format="GLB",export_yup=True)

face("fatima",.075,.114,(.31,.158,.090),(.023,.014,.010),bun=True)
face("bhalerao",.084,.122,(.29,.137,.073),(.033,.023,.015),mustache=True)
face("nair",.077,.123,(.34,.175,.100),(.088,.081,.072),old=True,mustache=True,glasses=True)
face("arjun",.078,.117,(.37,.187,.105),(.025,.014,.010),cap=True)
