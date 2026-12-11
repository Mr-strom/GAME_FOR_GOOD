"""Build editable Phase 1B furniture and export the runtime glTF."""
from pathlib import Path
from math import sin, cos, pi, radians
import bpy

root = Path(__file__).resolve().parents[2]
runtime = root / "game/assets/phase1d"
bpy.ops.wm.read_factory_settings(use_empty=True)

def material(name, color, rough=.8, metal=0, maps=None):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.use_backface_culling = False
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if maps:
        for kind, channel in [("albedo", "Base Color"), ("rough", "Roughness"), ("normal", "Normal")]:
            tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
            ext = "png" if kind == "normal" else "jpg"
            tex.image = bpy.data.images.load(str(runtime / f"{maps}_{kind}.{ext}"), check_existing=True)
            if kind != "albedo":
                tex.image.colorspace_settings.name = "Non-Color"
            output = tex.outputs["Color"]
            if kind == "normal":
                normal = mat.node_tree.nodes.new("ShaderNodeNormalMap")
                mat.node_tree.links.new(output, normal.inputs["Color"])
                output = normal.outputs["Normal"]
            mat.node_tree.links.new(output, bsdf.inputs[channel])
    return mat

wood = material("Worn teak", (.23,.105,.047), maps="timber")
olive = material("Olive cotton", (.24,.25,.19), .96, maps=None)
cream = material("Unbleached cotton", (.54,.48,.37), .94)
steel = material("Aged steel", (.23,.26,.23), .78, .05, "metal")
dark = material("Dark enamel", (.036,.039,.034), .41, .2)
bakelite = material("Textured charcoal plastic", (.055,.059,.057), .48)
cream_plastic = material("Yellowed switch plastic", (.44,.37,.25), .65)
paper = material("Yellowing pages", (.53,.44,.29))
navy = material("Cloth ledger", (.037,.073,.076))
red = material("Oxide file cover", (.28,.093,.049))
brass = material("Tarnished brass", (.30,.19,.073), .45,.48)
glass = material("CRT glass", (.13,.2,.21), .24)
lamp = material("Warm diffuser", (.86,.62,.28), .4)
lamp.node_tree.nodes.get("Principled BSDF").inputs["Emission Color"].default_value = (1,.59,.24,1)
lamp.node_tree.nodes.get("Principled BSDF").inputs["Emission Strength"].default_value = 2.2
plan = material("Ward 04 drainage survey", (.58,.56,.44))
img = plan.node_tree.nodes.new("ShaderNodeTexImage")
img.image = bpy.data.images.load(str(runtime/"ward04_detailed.jpg"))
plan.node_tree.links.new(img.outputs["Color"], plan.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])
group = None

def xyz(p):
    return (p[0], -p[2], p[1])

def assembly(name):
    global group
    group = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(group)

def finish(ob, name, mat):
    ob.name = name
    ob.parent = group
    ob.data.materials.append(mat)
    return ob

def box(name, p, size, mat, bevel=.008, yaw=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=xyz(p))
    ob = bpy.context.object
    ob.dimensions = (size[0],size[2],size[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.rotation_euler.z = radians(yaw)
    if bevel:
        mod=ob.modifiers.new("Soft worn edges","BEVEL")
        mod.width=bevel
        mod.segments=5
        mod=ob.modifiers.new("Face-weighted normals","WEIGHTED_NORMAL")
    return finish(ob,name,mat)

def cylinder(name,p,radius,height,mat,radius_top=None):
    bpy.ops.mesh.primitive_cone_add(vertices=48,radius1=radius,radius2=radius if radius_top is None else radius_top,
                                  depth=height,location=xyz(p))
    ob = finish(bpy.context.object,name,mat)
    for face in ob.data.polygons:
        face.use_smooth = len(face.vertices) == 4
    return ob

def cable(name,points,radius,mat):
    curve=bpy.data.curves.new(name,"CURVE")
    curve.dimensions="3D"
    curve.bevel_depth=radius
    curve.bevel_resolution=2
    spline=curve.splines.new("BEZIER")
    spline.bezier_points.add(len(points)-1)
    for bp,p in zip(spline.bezier_points,points):
        bp.co=xyz(p)
        bp.handle_left_type=bp.handle_right_type="AUTO"
    ob=bpy.data.objects.new(name,curve)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.ops.object.convert(target="MESH")
    return finish(bpy.context.object,name,mat)

def grid(name, steps_u, steps_v, fn, mat, thickness=.01):
    verts=[xyz(fn(i/steps_u,j/steps_v)) for j in range(steps_v+1) for i in range(steps_u+1)]
    stride=steps_u+1
    faces=[(j*stride+i,(j+1)*stride+i,(j+1)*stride+i+1,j*stride+i+1)
           for j in range(steps_v) for i in range(steps_u)]
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    uv=mesh.uv_layers.new()
    for face in mesh.polygons:
        face.use_smooth=True
        for loop in face.loop_indices:
            k=mesh.loops[loop].vertex_index
            uv.data[loop].uv=(k%stride/steps_u,1-k//stride/steps_v)
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(ob)
    if thickness:
        solid=ob.modifiers.new("Material thickness","SOLIDIFY")
        solid.thickness=thickness
    return finish(ob,name,mat)

assembly("SingleBed")
for x in (-1.91,-1.01):
    box("Rounded side rail",(x,.343,-.64),(.065,.18,1.99),wood,.015)
    for z in (-1.65,.34):
        box("Bed post",(x,.31 if z>0 else .45,z),(.082,.60 if z>0 else .90,.082),wood,.015)
for z in (-1.65,.34):
    box("End rail",(-1.46,.345,z),(.95,.18,.07),wood,.018)
for y in (.55,.72,.86):
    box("Headboard slat",(-1.46,y,-1.65),(.91,.10,.045),wood,.016)
box("Rounded mattress",(-1.46,.498,-.62),(.94,.17,1.93),cream,.060)
for dy in (-.047,.048):
    cable("Mattress piping",[(-1.91,.495+dy,-1.56),(-1.92,.495+dy,-.62),
          (-1.90,.495+dy,.30),(-1.48,.495+dy,.342),(-1.02,.495+dy,.30),
          (-.995,.495+dy,-.62),(-1.025,.495+dy,-1.55)],.005,cream)

def blanket(u,v):
    edge=max(0,(u-.92)/.08)
    pleat=.008*sin(12*u+3*v)+.003*sin(59*u+9*sin(v*3))*(.3+.7*v)
    pleat += .022*sin(8*u+2*v)*sin(pi*v)**2
    return (-1.94+u*.99+.012*sin(24*v)*edge,
            .629+pleat-.21*edge**1.6 + .007*sin(v*25+u*3),
            -.71+v*1.07+.026*sin(u*20)*v)
grid("Folded cotton blanket",48,52,blanket,olive,.012)

def pillow(u,v):
    puff=max(0,sin(pi*u)*sin(pi*v))**.58
    return (-1.78+.64*u+.028*sin(v*pi),.598+.094*puff+.004*sin(14*u+22*v)*puff,
            -1.53+.37*v+.013*sin(u*8))
grid("Soft pillow",32,26,pillow,cream,.025)

assembly("CRT")
box("Injection molded rear shell",(-1.26,.94,1.92),(.70,.45,.31),bakelite,.063)
box("Front control fascia",(-1.26,.94,1.765),(.70,.438,.085),dark,.038)
box("Rubber screen surround",(-1.31,.957,1.716),(.56,.368,.035),bakelite,.032)
def crt(u,v):
    sx, sy=2*u-1,2*v-1
    return (-1.315+.255*sx*(1-.048*sy*sy), .957+.158*sy*(1-.060*sx*sx),
            1.701-.029*(1-sx*sx)*(1-sy*sy))
grid("CRTScreen",24,18,crt,glass,.002)
for i in range(8):
    box("Speaker slot",(-.953,.995-i*.013,1.715),(.044,.004,.007),bakelite,.001)
for i in range(4):
    button=cylinder("Physical button",(-.953,.850+i*.016,1.71),.008,.015,cream_plastic)
    button.rotation_euler.x=pi/2
for i in range(9):
    box("Vent slot",(-1.50+i*.052,1.164,1.925),(.029,.005,.083),dark,.002)
cable("CRT mains cable",[(-1.03,.84,2.06),(-.90,.54,2.13),(-.80,.084,2.13),
      (-.62,.035,2.17),(-.32,.063,2.18),(-.24,.32,2.215)],.009,dark)

assembly("TVStand")
box("Bevelled veneer cabinet",(-1.26,.387,1.88),(.98,.52,.54),wood,.024)
for x in (-1.69,-.83):
    for z in (1.67,2.09):
        box("Cabinet foot",(x,.083,z),(.074,.16,.074),wood,.014)
box("Stand top",(-1.26,.66,1.88),(1.03,.053,.57),wood,.014)
for x in (-1.49,-1.03):
    box("Inset cabinet leaf",(x,.351,1.598),(.43,.385,.026),wood,.014)
    box("Cabinet pull",(x+.07,.37,1.573),(.018,.095,.024),brass,.006)

assembly("SteelAlmirah")
box("Pressed steel case",(1.76,1.08,.78),(.62,2.01,1.05),steel,.037)
box("Recessed kick plate",(1.78,.11,.78),(.55,.15,.945),dark,.019)
for z in (.524,1.035):
    box("Pressed steel leaf",(1.435,1.07,z),(.058,1.90,.477),steel,.017)
    for j in range(5):
        box("Almirah vent",(1.402,1.85-j*.018,z),(.010,.006,.175),dark,.002)
    for yy in (.42,1.69):
        box("Surface hinge",(1.402,yy,z+(.222 if z>1 else -.222)),(.026,.075,.025),steel,.006)
cable("Almirah pull",[(1.407,.97,.755),(1.366,1.016,.755),(1.366,1.117,.755),(1.407,1.15,.755)],.012,brass)

assembly("ArchivistDesk")
box("Rounded desk top",(1.31,.766,-1.80),(1.26,.080,.64),wood,.023)
for x in (.75,1.87):
    for z in (-2.06,-1.54):
        box("Tapered-looking desk leg",(x,.365,z),(.07,.73,.066),wood,.012)
    box("Desk stretcher",(x,.25,-1.80),(.043,.055,.51),wood,.009)
box("Drawer shell",(1.62,.657,-1.78),(.56,.127,.53),wood,.012)
box("Drawer face",(1.62,.656,-1.503),(.52,.109,.028),wood,.009)
box("Drawer hardware",(1.62,.658,-1.476),(.092,.027,.031),brass,.006)
for i,(m,a) in enumerate([(red,14),(navy,-5),(red,2)]):
    box("File folder",(1.67,.818+i*.023,-1.92),(.33,.019,.245),m,.003,a)
    box("Loose file pages",(1.67,.83+i*.023,-1.914),(.30,.011,.22),paper,.001,a)
grid("Drainage survey, Ward 04",12,12,lambda u,v:(.77+.48*u,.812+.009*sin(v*pi)+.003*sin(u*13),-1.62-.36*v),plan,.0008)
box("Field notebook",(1.42,.822,-1.60),(.16,.029,.115),navy,.007,-12)
cable("Fountain pen",[(1.24,.832,-1.56),(1.38,.833,-1.53)],.007,dark)
cylinder("Steel drinking cup",(1.85,.855,-1.65),.034,.10,steel,.044)
cylinder("Cup lip",(1.85,.904,-1.65),.045,.009,steel)
cylinder("Dark cup interior",(1.85,.909,-1.65),.037,.001,dark)
cylinder("Desk lamp foot",(.83,.82,-2.02),.086,.029,dark)
cable("Desk lamp neck",[(.83,.83,-2.02),(.83,1.16,-2.02),(.97,1.25,-1.93)],.014,brass)
cylinder("Spun metal lamp shade",(.98,1.23,-1.93),.105,.102,dark,.062)
cylinder("Lamp inner reflector",(.98,1.18,-1.93),.088,.016,lamp)
cable("Desk lamp cable",[(.83,.819,-2.04),(.78,.76,-2.16),(.78,.15,-2.19),(.65,.031,-2.17)],.006,dark)

assembly("WoodenChair")
box("Saddle seat",(1.26,.458,-1.03),(.45,.065,.46),wood,.034)
for x in (1.08,1.44):
    for z in (-1.22,-.845):
        box("Rounded chair leg",(x,.225,z),(.042,.45,.043),wood,.009)
    box("Back upright",(x,.659,-.83),(.052,.41,.057),wood,.010)
    box("Lower chair stretcher",(x,.182,-1.03),(.034,.043,.38),wood,.008)
for y in (.68,.805):
    box("Shaped back slat",(1.26,y,-.819),(.41,.078,.053),wood,.019)

assembly("RoomDetails")
cylinder("Tapered waste basket",(1.83,.148,-1.21),.11,.29,steel,.137)
cylinder("Basket rim",(1.83,.294,-1.21),.140,.022,steel)
cylinder("Basket dark interior",(1.83,.306,-1.21),.126,.003,dark)
box("Wall socket",(-.23,.32,2.230),(.13,.10,.026),cream_plastic,.009)
for x in (-.263,-.217):
    box("Socket slot",(x,.32,2.213),(.009,.025,.005),dark,.002)
for i in range(2):
    x=-1.69+i*.225
    box("Slipper sole",(x,.025,.62),(.137,.026,.237),dark,.012,-12)
    cable("Slipper strap",[(x-.059,.036,.64),(x,.087,.60),(x+.060,.036,.64)],.017,bakelite)


assembly("CurtainArt")
def curtain(u,v):
    return (-.715+.38*u+.032*v*v,
            2.235-1.097*v-.017*cos(u*17)*v**3,
            -2.067+.044*sin(u*26+v*.6)+.014*sin(v*13+u*11)*v)
grid("Cotton curtain folds",50,34,curtain,olive,.006)

assembly("FanRotor")
cylinder("Spun motor bottom",(0,-.028,0),.103,.075,dark,.114)
cylinder("Enamel outer motor",(0,.015,0),.120,.056,steel,.108)
cylinder("Rotor cap",(0,-.074,0),.061,.023,steel)
for i in range(3):
    a = i*2*pi/3
    def blade(u,v):
        reach = .083 + .58*v
        chord = (u-.5)*(.125-.029*v)*sin(pi*(.14+.78*v)) + .085*v*v
        return (reach*cos(a)+chord*sin(a), .008+.015*u*v-.026*v*v,
                -reach*sin(a)+chord*cos(a))
    grid("Stamped tapered fan blade",9,17,blade,steel,.006)
group.location=xyz((0,2.618,-.2))


# Dense construction detail where the player sees and touches the furniture.
assembly("ArchiveStory")
def printed(name,filename):
    m=material(name,(.6,.55,.45),.92)
    tex=m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image=bpy.data.images.load(str(runtime/filename))
    m.node_tree.links.new(tex.outputs["Color"],m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])
    return m
notice=printed("Archive task sheet","archive_notice.jpg")
news=printed("Local paper","newspaper.jpg")
filemat=printed("Docket lettering","file_cover.jpg")
box("Cork board timber frame",(-2.055,1.49,-.37),(.06,.65,.91),wood,.011)
box("Fibre board",(-2.016,1.49,-.37),(.025,.59,.85),paper,.004)
# Normal points into the room. The reading plane is vertical.
grid("Pinned archive task sheet",1,1,lambda u,v:(-1.999,1.72-v*.43,-.65+u*.32),notice,.001)
for yy in (1.708,1.302):
    pin=cylinder("Notice pin",(-1.99,yy,-.49),.007,.013,brass)
    pin.rotation_euler.y=pi/2
grid("Folded local newspaper",14,12,lambda u,v:(-1.62+.43*u,.700+.009*sin(u*pi),1.85+.30*v),news,.002)
grid("Labelled case file",1,1,lambda u,v:(1.54+.23*u,.883,-1.85-.17*v),filemat,.001)
# Individually modeled paper edges break up solid file blocks.
for k in range(11):
    box("Individual paper edge",(1.665,.839+k*.0017,-1.914),(.297,.0007,.219),cream,.0001,2)
# Cotton pillow welt and blanket stitching.
cable("Pillow stitched edge",[(-1.77,.604,-1.49),(-1.76,.604,-1.20),(-1.43,.604,-1.15),(-1.16,.604,-1.20),(-1.15,.604,-1.49),(-1.45,.604,-1.53),(-1.77,.604,-1.49)],.0023,cream)
for k in range(2):
    cable("Blanket hem",[(-1.93+u*.94,.638+.008*sin(12*u+3),.285+k*.014) for u in [i/36 for i in range(37)]],.0014,cream)
# A steel water bottle and cotton satchel belong to an occupied room.
cylinder("Water flask body",(1.81,.941,-2.02),.036,.26,steel,.037)
cylinder("Flask shoulder",(1.81,1.082,-2.02),.037,.024,steel,.025)
cylinder("Flask lid",(1.81,1.102,-2.02),.027,.025,dark)
box("Cloth satchel",(-1.74,.20,1.11),(.32,.34,.14),olive,.045,-7)
cable("Satchel strap",[(-1.87,.34,1.11),(-1.84,.61,1.12),(-1.64,.62,1.12),(-1.59,.34,1.11)],.012,navy)
# Electrical conduit and a spare brass hook.
assembly("ConstructionDetails")
cable("Surface conduit",[(-2.072,.38,1.62),(-2.072,2.59,1.62),(-2.072,2.67,.25),(0,2.84,-.2)],.008,cream_plastic)
for yy in (.72,1.35,2.02,2.50):
    box("Conduit clip",(-2.06,yy,1.62),(.026,.026,.044),cream_plastic,.004)
for z in (-1.2,.2):
    for yy in (.38,.77):
        cylinder("Exposed bed joinery",(-1.90,yy,z),.008,.007,brass)

bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(root/"production/editing_project/room_2026_polished.blend"))
bpy.ops.export_scene.gltf(filepath=str(runtime/"room_2026_polished.glb"),export_format="GLB",export_apply=True)
