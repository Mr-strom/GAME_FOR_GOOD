"""Build and export the Ward 04 physical interaction set in Blender."""
from pathlib import Path
from math import pi, sin, cos
import random
import bpy

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "game/assets/final_quality"
OUT.mkdir(exist_ok=True)
RNG = random.Random(409)

def xyz(v):
    return (v[0], -v[2], v[1])

def material(name, color, rough=.78, metal=0, image=None):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    n = m.node_tree.nodes.get("Principled BSDF")
    n.inputs["Base Color"].default_value = (*color, 1)
    n.inputs["Roughness"].default_value = rough
    n.inputs["Metallic"].default_value = metal
    if image and image.exists():
        t = m.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(str(image), check_existing=True)
        m.node_tree.links.new(t.outputs["Color"], n.inputs["Base Color"])
    return m

def finish(o, name, mat, bevel):
    o.name = name
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new("Soft manufactured edges", "BEVEL")
        b.width, b.segments = bevel, 3
        o.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    return o

def box(name, pos, size, mat, bevel=.004):
    bpy.ops.mesh.primitive_cube_add(size=1, location=xyz(pos))
    o = bpy.context.object
    o.dimensions = xyz((size[0], size[1], -size[2]))
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o,name,mat,bevel)

def cylinder(name, pos, radius, height, mat, axis="y", vertices=24, top=None):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius if top is None else top, depth=height, location=xyz(pos))
    o = bpy.context.object
    if axis == "z":
        o.rotation_euler.x = pi/2
    elif axis == "x":
        o.rotation_euler.y = pi/2
    for p in o.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    return finish(o,name,mat,.001)

def sleeve(name, pos, major, minor, mat, axis="z"):
    bpy.ops.mesh.primitive_torus_add(major_segments=36, minor_segments=9, major_radius=major, minor_radius=minor, location=xyz(pos))
    o = bpy.context.object
    if axis == "z":
        o.rotation_euler.x = pi/2
    for p in o.data.polygons:
        p.use_smooth = True
    return finish(o,name,mat,0)

def save(name):
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")), export_format="GLB", export_apply=True, export_yup=True)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def shop():
    reset()
    texture = OUT/"teak_albedo.jpg"
    if not texture.exists():
        texture = ROOT/"game/assets/phase1b/textures/timber_albedo.jpg"
    wood=material("Rubbed teak",(.20,.105,.056),image=texture)
    dark=material("Oiled end grain",(.105,.060,.038))
    lime=material("Limewash",(.53,.49,.39),image=ROOT/"game/assets/old_market/textures/plaster_warm_diff.jpg")
    chalk=material("Older cream paint",(.55,.48,.34))
    green=material("Faded green joinery",(.14,.22,.17))
    metal=material("Blackened iron",(.064,.073,.066),.54,.45)
    copper=material("Copper tea tin",(.37,.17,.083),.38,.62)
    zinc=material("Brushed tin",(.40,.42,.38),.35,.56)
    paper=material("Oxide paper",(.43,.20,.12))
    sack=material("Jute",(.42,.32,.20))
    jar=material("Opaque enamel finish",(.59,.51,.33),.37)
    stone=material("Threshold basalt",(.22,.22,.20),image=ROOT/"game/assets/phase1d/floor_albedo.jpg")
    for x in [-1.85,1.85]:
        box("Shared masonry", (x,1.46,-1.98),(.24,2.9,4.1),lime)
        box("Timber ceiling support", (x*.94,2.73,-1.99),(.14,.24,4.1),dark)
    box("Rear lime plaster", (0,1.45,-4.0),(3.7,2.9,.22),lime)
    box("Rear storage frame",(.25,1.33,-3.835),(1.31,1.82,.082),wood)
    for y in [.64,1.26,1.89]:
        box("Rear cabinet panel",(.25,y,-3.778),(1.22,.56,.04),green,.010)
        box("Rear inset joinery",(.25,y-.13,-3.738),(1.04,.032,.021),wood)
        cylinder("Rear cabinet pull",(.63,y+.06,-3.719),.019,.033,zinc,axis="z")
    box("Rear wall protected skirting",(0,.177,-3.831),(3.58,.31,.086),green,.002)
    box("Bedded stone slab", (0,-.064,-1.97),(3.8,.112,4.12),dark)
    for row in range(9):
        for col in range(8):
            x=-1.66+col*.474
            z=-.198-row*.452
            tile=box("Hand-laid basalt flag",(x,-.005,z),(.466,.014,.445),stone,.002)
            tile.rotation_euler.z=RNG.uniform(-.006,.006)
    box("Timber ceiling boards",(0,2.89,-1.99),(3.8,.12,4.16),dark)
    for z in [-.35,-1.5,-2.63,-3.75]:
        box("Ceiling joist",(0,2.77,z),(3.62,.22,.13),wood)
    for x in [-1.16,1.16]:
        box("Brick shopfront pier",(x,1.35,-.065),(1.02,2.7,.23),lime)
        box("Wall base cap",(x,.21,.067),(1.00,.42,.082),stone)
        box("Set-back display frame",(x,1.54,.079),(.65,1.02,.075),wood)
        for off in [-.17,0,.17]:
            box("Display bar",(x+off,1.54,.126),(.016,.84,.021),metal)
    for x in [-.66,.66]:
        box("Teak door jamb",(x,1.15,.092),(.122,2.32,.18),wood)
    box("Recessed head jamb",(0,2.31,.085),(1.44,.13,.18),wood)
    box("Full width sign beam",(0,2.64,.09),(3.66,.42,.19),green)
    box("Brass sign bead",(0,2.42,.192),(3.66,.037,.027),chalk)
    box("Threshold lip",(0,.01,.11),(1.31,.035,.28),stone)
    for z in [-1.15,-2.05,-2.95,-3.7]:
        box("Shelf support",(-1.52,1.11,z),(.42,2.15,.053),dark)
    for y in [.46,.87,1.33,1.78,2.16]:
        box("Warped shelf",(-1.52,y,-2.38),(.52,.060,2.66),wood)
    for k in range(28):
        row=k//7
        y=[.5,.91,1.37,1.82][row]
        z=-3.55+(k%7)*.37+RNG.uniform(-.035,.035)
        r=RNG.uniform(.075,.105)
        h=RNG.uniform(.15,.28)
        x=-1.44+RNG.uniform(-.08,.08)
        cylinder("Period tin / enamel jar",(x,y+h/2,z),r,h,[jar,zinc,copper][k%3])
        cylinder("Crimped lid",(x,y+h,z),r*1.05,.022,dark if k%3==0 else zinc)
        if k%2 == 0:
            cylinder("Paper band",(x,y+h*.42,z),r*1.007,h*.46,paper)
    box("Shop counter panel",(1.20,.48,-2.54),(.87,.96,1.85),dark,.012)
    box("Counter worktop",(1.18,1.006,-2.54),(1.01,.091,1.99),wood,.014)
    for z in [-3.15,-2.7,-2.25,-1.95]:
        box("Counter joinery",(0.737,.52,z),(.048,.80,.045),wood)
    for k in range(6):
        o=cylinder("Folded grain sack",(.96+k%2*.37,.20+(k//2)*.18,-3.57),.19,.18,sack,top=.15)
        o.scale.y=1.19
    cylinder("Tin scoop cup",(1.03,1.14,-2.13),.09,.17,zinc,top=.11)
    box("Paper sales ledger",(1.33,1.067,-2.40),(.32,.035,.22),paper,.009)
    for i in range(4):
        box("Ledger paper edge",(1.33,1.062+i*.004,-2.284),(.27,.0015,.006),chalk,0)
    save("kirana_shop")

def door():
    reset()
    wood=material("Teak door",(.19,.093,.051), image=(OUT/"teak_albedo.jpg" if (OUT/"teak_albedo.jpg").exists() else ROOT/"game/assets/phase1b/textures/timber_albedo.jpg"))
    inset=material("Dark hand rubbed panels",(.15,.082,.053))
    glazed=material("Dusty bottle glass",(.21,.28,.22),.25,.20)
    brass=material("Oiled brass",(.42,.23,.073),.36,.65)
    for x in [.057,1.153]:
        box("Vertical mortise stile",(x,1.12,0),(.115,2.22,.075),wood)
    for y in [.10,1.00,1.93,2.17]:
        box("Horizontal cross rail",(.60,y,0),(1.12,.10,.077),wood)
    box("Recessed lower panel",(.60,.55,-.005),(1.01,.82,.041),inset)
    for i in range(4):
        for j in range(2):
            box("Recessed glass",(.20+i*.27,1.25+j*.45,-.008),(.24,.40,.018),glazed)
    for x in [.33,.60,.87]:
        box("Mullion",(x,1.48,.01),(.042,.88,.061),wood)
    box("Glass rail",(.60,1.48,.009),(1.04,.035,.056),wood)
    box("Pull escutcheon",(1.075,1.04,.057),(.043,.16,.019),brass)
    for z in [-.068,.079]:
        cylinder("Lever stalk",(1.075,1.064,z),.015,.055,brass,axis="z")
        cylinder("Lever", (1.024,1.064,z),.014,.106,brass,axis="x")
    for y in [.30,1.23,1.95]:
        cylinder("Hinge barrel",(.013,y,.051),.016,.135,brass)
    save("kirana_door")

def cabinet():
    reset()
    paint=material("Aged olive enamel",(.155,.205,.169),.68,.20)
    edge=material("Paint-worn steel",(.25,.28,.24),.52,.45)
    shadow=material("Drawer cavity",(.063,.076,.066))
    for x in [-.411,.411]:
        box("Folded sheet metal side",(x,.55,0),(.035,1.10,.60),paint,.012)
    box("Stamped top",(0,1.10,0),(.86,.046,.61),paint,.012)
    box("Cabinet rear",(0,.56,.285),(.84,1.10,.027),shadow)
    box("Kick plate",(0,.085,-.018),(.84,.17,.58),paint)
    for y in [.29,.57]:
        box("Lower drawer front",(0,y,-.290),(.787,.258,.041),paint,.009)
        box("Recessed label holder",(0,y+.067,-.316),(.112,.039,.012),edge)
        box("Pressed handle",(0,y-.026,-.333),(.125,.023,.031),edge)
    for x in [-.365,.365]:
        box("Top runner",(x,.725,-.017),(.026,.029,.49),edge)
    save("records_cabinet")
    reset()
    paint=material("Aged olive enamel",(.155,.205,.169),.68,.20)
    edge=material("Paint-worn steel",(.25,.28,.24),.52,.45)
    paper=material("Dusted manila",(.50,.39,.24))
    red=material("Oxide file board",(.37,.137,.093))
    label=material("Ivory stock",(.64,.58,.46))
    box("Drawer front",(0,.858,-.291),(.788,.255,.039),paint,.010)
    box("Stamped card slot",(0,.920,-.318),(.116,.038,.014),edge)
    box("Folded steel handle",(0,.835,-.339),(.18,.027,.033),edge)
    box("Drawer bottom",(0,.754,-.03),(.75,.016,.48),edge)
    for x in [-.367,.367]:
        box("Drawer folded side",(x,.815,-.03),(.016,.13,.48),paint)
    for i in range(5):
        o=box("Manila folder",(-.14+(i%2)*.1,.774+.013*i,.035-i*.031),(.31,.012,.197),paper,.0015)
        o.rotation_euler.z=.04*i
    box("File 409 cover",(.14,.854,-.109),(.32,.034,.215),red,.006)
    box("File paper block",(.14,.856,-.217),(.28,.023,.012),paper)
    box("Folio label",(.14,.874,-.122),(.149,.003,.072),label)
    save("records_drawer")

def hardware():
    reset()
    iron=material("Damp cast iron",(.065,.072,.066),.58,.42)
    rust=material("Discoloured bearing pins",(.205,.123,.071),.70,.35)
    for x in [.024,.556]:
        box("Cast side frame",(x,.001,0),(.045,.037,1.09),iron,.009)
    for z in [-.53,.53]:
        box("End rail",(.29,.001,z),(.565,.038,.047),iron,.010)
    for i in range(-7,8):
        z=i*.068
        box("Raised traction bar",(.29,.014,z),(.524,.027,.031),iron,.006)
        for x in [.068,.509]:
            cylinder("Cast bolt", (x,.031,z),.011,.008,rust,vertices=8)
    for z in [-.41,.41]:
        cylinder("Grate hinges",(.014,.022,z),.036,.14,rust,axis="z")
    save("drain_grate")

    reset()
    iron=material("Tool steel",(.28,.30,.29),.30,.64)
    inset=material("Etched graduations",(.079,.095,.088),.55,.35)
    box("Gauge bar",(.225,.112,0),(.46,.035,.014),iron,.004)
    box("Fixed measuring jaw",(0,.058,0),(.026,.146,.026),iron,.004)
    for k in range(23):
        x=k*.020
        box("Engraved line",(x,.117,.0083),(.0017,.012 if k%5 else .020,.0014),inset,.0002)
    save("caliper_beam")
    reset()
    iron=material("Tool steel",(.28,.30,.29),.31,.64)
    dark=material("Gauge slide finish",(.12,.16,.15),.48,.28)
    box("Movable measuring jaw",(0,.055,0),(.026,.145,.026),iron,.004)
    box("Vernier slide body",(0,.113,.012),(.073,.041,.025),dark,.004)
    cylinder("Thumb adjuster",(.022,.140,.015),.013,.022,iron)
    save("caliper_slide")

    reset()
    paint=material("Spalled handwheel red",(.32,.079,.043),.62,.27)
    steel=material("Handwheel hub",(.24,.24,.20),.48,.52)
    sleeve("Valve rim",(0,0,0),.116,.017,paint)
    cylinder("Hexagon stem nut",(0,0,0),.038,.042,steel,axis="z",vertices=6)
    for i in range(3):
        a=i*2*pi/3
        o=box("Cast handwheel spoke",(.060*cos(a),.060*sin(a),0),(.107,.018,.016),paint,.004)
        o.rotation_euler.y=0
        o.rotation_euler.x=0
        o.rotation_euler.z=0
        # Godot x/y plane becomes Blender X/Z plane.
        o.rotation_euler.y=-a
    save("valve_handwheel")

    reset()
    steel=material("Forged and rubbed steel",(.22,.24,.24),.39,.71)
    dark=material("Stamped center",(.10,.11,.107),.60,.46)
    box("Rounded shaft",(0,0,0),(.032,.225,.016),steel,.008)
    box("Recessed stamped panel",(0,0,.008),(.018,.115,.003),dark,.004)
    sleeve("Box end",(0,-.124,0),.025,.008,steel)
    for x in [-.026,.026]:
        o=box("Open jaw", (x,.124,0),(.025,.052,.018),steel,.005)
        o.rotation_euler.y = .22 if x < 0 else -.22
    box("Open jaw throat",(0,.105,0),(.057,.027,.018),steel,.005)
    save("inspection_spanner")

shop()
door()
cabinet()
hardware()


def rickshaw():
    reset()
    enamel=material("teal",(.09,.218,.166),.46,.25)
    cloth=material("saffron",(.36,.278,.135),.91)
    trim=material("steel",(.21,.24,.222),.36,.68)
    rubber=material("rubber",(.042,.046,.041),.91)
    seat=material("seat vinyl",(.090,.061,.039),.55)
    lens=material("lens",(.76,.68,.41),.25)
    tail=material("tail lens",(.38,.025,.018),.37)
    under=material("underbody",(.09,.09,.075),.69,.35)
    box("Rolled underfloor",(0,.42,-.25),(1.27,.13,1.98),under,.06)
    box("Rounded rear cowling",(0,.74,-1.03),(1.34,.64,.38),enamel,.14)
    for x in [-.576,.576]:
        box("Sculpted quarter panel",(x,.70,-.70),(.17,.63,.70),enamel,.075)
        box("Lower sill",(x,.51,-.12),(.14,.17,.97),enamel,.032)
        box("Folded runner step",(x*.96,.425,.19),(.17,.049,.47),trim,.012)
        box("Rear bench back",(x*.42,.988,-.81),(.54,.28,.18),seat,.072)
        box("Canopy pillar",(x,1.48,-1.04),(.053,.99,.06),trim,.013)
        front=box("Windshield pillar",(x*.80,1.43,.58),(.045,1.01,.051),trim,.012)
        front.rotation_euler.x=.24
    box("Passenger bench",(0,.77,-.64),(1.02,.14,.49),seat,.074)
    box("Operator seat",(0,.71,.14),(.49,.17,.41),seat,.070)
    box("Operator back",(0,.94,-.07),(.41,.37,.13),seat,.048)
    box("Nose pressed panel",(0,.76,.76),(.85,.66,.51),enamel,.16)
    box("Lower grille housing",(0,.62,1.014),(.38,.246,.04),under,.048)
    for y in [.57,.615,.66]:
        box("Cooling louver",(0,y,1.039),(.31,.015,.024),trim,.005)
    cylinder("Headlamp chrome bowl",(0,.937,1.021),.108,.060,trim,axis="z")
    cylinder("Headlamp glass face",(0,.937,1.059),.094,.032,lens,axis="z")
    box("Windshield sill",(0,1.09,.752),(.93,.055,.06),trim,.012)
    box("Upper windscreen bar",(0,1.94,.512),(.99,.043,.05),trim,.011)
    box("Rear bumper",(0,.47,-1.259),(1.24,.067,.079),trim,.02)
    for x in [-.505,.505]:
        box("Rear lamp base",(x,.789,-1.238),(.14,.159,.047),trim,.025)
        box("Rear lamp red lens",(x,.782,-1.267),(.108,.112,.027),tail,.019)
    verts = []
    faces = []
    steps=20
    for j in range(17):
        t=j/16
        z=.63-1.86*t
        width=.54+.11*sin(pi*t*.80)
        brow=.090*sin(pi*t)+.055
        for i in range(steps+1):
            a=i/steps*pi
            verts.append(xyz((cos(a)*width,1.905+sin(a)*brow,z)))
    for j in range(16):
        for i in range(steps):
            a=j*(steps+1)+i
            faces.append((a,a+steps+1,a+steps+2,a+1))
    m=bpy.data.meshes.new("Canvas roof arch")
    m.from_pydata(verts,[],faces)
    m.update()
    cap=bpy.data.objects.new("Sewn canvas roof",m)
    bpy.context.collection.objects.link(cap)
    m.materials.append(cloth)
    for poly in m.polygons: poly.use_smooth=True
    solid=cap.modifiers.new("Canopy thickness","SOLIDIFY")
    solid.thickness=.031
    for name,x,z in [("Front",0,.94),("RearL",-.641,-.817),("RearR",.641,-.817)]:
        wheel=cylinder("Wheel"+name,(x,.285,z),.283,.144,rubber,axis="x",vertices=30)
        bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
        for offset in [-.077,.077]:
            hub=cylinder("WheelHub"+name,(x+offset,.285,z),.138,.024,trim,axis="x",vertices=20)
            bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
            dish=cylinder("WheelCap"+name,(x+offset*1.21,.285,z),.066,.021,trim,axis="x",vertices=12)
            bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    save("chandrapur_rickshaw")

rickshaw()
