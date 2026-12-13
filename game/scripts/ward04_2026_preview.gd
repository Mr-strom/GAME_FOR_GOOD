extends Node3D
## Standalone visual preview. A caller selects a visual state explicitly.
## This scene owns scenery only and never derives an outcome from a ruling.

const DRAIN_STATES := ["backed_up", "cleared"]
const OPTIONAL_STATES := {
	"road_visual": ["patched", "resurfaced"],
	"waste_visual": ["overflowing", "collected"],
	"water_visual": ["leaking", "maintained"],
	"maintenance_visual": ["deferred", "serviced"],
}
const STRESS := {
	"drainage_visual": "backed_up", "road_visual": "patched", "waste_visual": "overflowing",
	"water_visual": "leaking", "maintenance_visual": "deferred",
}
const SERVICE := {
	"drainage_visual": "cleared", "road_visual": "resurfaced", "waste_visual": "collected",
	"water_visual": "maintained", "maintenance_visual": "serviced",
}
var _visual_nodes: Dictionary = {}
var _demo_mode := true
@onready var environment_node: WorldEnvironment = $WorldEnvironment
@onready var sun: DirectionalLight3D = $Sun
@onready var district: Node3D = $District
@onready var backed_up: Node3D = $BackedUp
@onready var cleared: Node3D = $Cleared
@onready var caption: Label = $HUD/Objective

func _ready() -> void:
	for child in $HUD.get_children():
		if child is Control and child != caption and child.name != "Crosshair":
			child.hide()
	$Player.set_controls(true)
	var env := environment_node.environment.duplicate() as Environment
	environment_node.environment = env
	var overcast := ProceduralSkyMaterial.new()
	overcast.sky_top_color = Color(0.31, 0.38, 0.43)
	overcast.sky_horizon_color = Color(0.62, 0.66, 0.64)
	overcast.ground_horizon_color = Color(0.44, 0.47, 0.42)
	var sky := Sky.new()
	sky.sky_material = overcast
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.73, 0.75)
	env.ambient_light_energy = 0.63
	env.fog_light_color = Color(0.56, 0.63, 0.65)
	env.fog_density = 0.008
	env.glow_enabled = false
	sun.light_color = Color(0.76, 0.84, 0.93)
	sun.light_energy = 0.65
	var rain := preload("res://assets/phase1b/monsoon.wav").duplicate() as AudioStreamWAV
	rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rain.loop_end = roundi(rain.get_length() * rain.mix_rate)
	$Ambience.stream = rain
	$Ambience.play()
	for object in get_tree().get_nodes_in_group("interactables"):
		if district.is_ancestor_of(object):
			object.collision_layer = 0
	for z in range(3, 16, 4):
		_puddle(Vector3(-3.15, .134, z), Vector2(1.37, 1.95))
		_surface(backed_up, Vector3(-4.4, .27, z + .8), Vector3(.52, .2, .72), Color(.32, .22, .15), .96)
		_surface(cleared, Vector3(-4.33, .22, z), Vector3(.38, .06, 3.85), Color(.27, .31, .30), .82)
		for offset in [-1.2, -.4, .4, 1.2]:
			_surface(cleared, Vector3(-4.33, .255, z + offset), Vector3(.32, .012, .055), Color(.10,.13,.12), .75)
	_build_optional_visuals()
	_apply_fixture("backed_up")

## Accepted data describes presentation only. Future mappings can call this entry point.
func apply_confirmed_visual_state(state: Dictionary) -> bool:
	var drainage := String(state.get("drainage_visual", ""))
	if drainage not in DRAIN_STATES:
		return false
	for variant in OPTIONAL_STATES:
		if state.has(variant) and String(state[variant]) not in OPTIONAL_STATES[variant]:
			return false
	_demo_mode = false
	_show_drainage(drainage)
	for variant in OPTIONAL_STATES:
		_show_variant(variant, String(state.get(variant, "")))
	caption.text = "CHANDRAPUR 2026    /    OLD MARKET"
	return true

func _apply_fixture(drainage: String) -> void:
	_show_drainage(drainage)
	var fixture: Dictionary = STRESS if drainage == "backed_up" else SERVICE
	for variant in OPTIONAL_STATES:
		_show_variant(variant, fixture[variant])
	var label := "Backed-up drain" if drainage == "backed_up" else "Cleared channel"
	caption.text = "CHANDRAPUR 2026  /  VISUAL DEMO  •  %s    [1] Backed-up   [2] Cleared" % label

func _show_drainage(drainage: String) -> void:
	backed_up.visible = drainage == "backed_up"
	cleared.visible = drainage == "cleared"

func _unhandled_key_input(event: InputEvent) -> void:
	if _demo_mode and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_1:
			_apply_fixture("backed_up")
		elif event.physical_keycode == KEY_2:
			_apply_fixture("cleared")

func _surface(parent: Node3D, location: Vector3, size: Vector3, color: Color, roughness: float) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	mesh.material = material
	node.mesh = mesh
	node.position = location
	parent.add_child(node)


func _show_variant(key: String, active: String) -> void:
	var states: Dictionary = _visual_nodes[key]
	for option in states:
		states[option].visible = (option == active)

func _build_optional_visuals() -> void:
	for key in OPTIONAL_STATES:
		var variants := {}
		for option in OPTIONAL_STATES[key]:
			var variant := Node3D.new()
			variant.name = option
			add_child(variant)
			variants[option] = variant
		_visual_nodes[key] = variants
	# Fixed set dressing layers. No values are inferred across categories.
	for n in range(5):
		var z := 4.0 + n * 2.5
		_surface(_visual_nodes.road_visual.patched, Vector3(-1.72,.141,z), Vector3(.73,.009,.64), Color(.13,.16,.15), .86)
		_surface(_visual_nodes.road_visual.resurfaced, Vector3(-.18,.139,z), Vector3(.095,.008,.82), Color(.72,.73,.66), .89)
	for n in range(5):
		var pos := Vector3(-4.37 - .22 * (n%2),.34,7.1+n*.18)
		_model_prop(_visual_nodes.waste_visual.overflowing,"jute_sack_stack",pos,Vector3.ONE*.30,n*.58)
	_model_prop(_visual_nodes.waste_visual.collected,"street_bin",Vector3(-5.10,.27,7.8),Vector3.ONE,0)
	_puddle(Vector3(-5.92,.28,9.39), Vector2(.65,1.00), _visual_nodes.water_visual.leaking)
	for n in range(3):
		_surface(_visual_nodes.water_visual.maintained,Vector3(-5.95,.36,9.54+n*.06),Vector3(.73,.14,.035),Color(.39,.42,.40),.75)
	_model_prop(_visual_nodes.maintenance_visual.deferred,"jute_sack_stack",Vector3(-5.69,.27,6.05),Vector3.ONE*.8,1.10)
	_model_prop(_visual_nodes.maintenance_visual.serviced,"potted_plants",Vector3(-5.84,.27,6.05),Vector3.ONE*.72,.3)
	var panel := Label3D.new()
	panel.text = "CMC · WARD 04 / CHANNEL 03"
	panel.pixel_size = .0028
	panel.font_size = 44
	panel.outline_size = 8
	panel.position = Vector3(-3.37,1.05,14.8)
	panel.modulate = Color(.76,.80,.72)
	panel.rotation_degrees.y = 180
	_visual_nodes.maintenance_visual.serviced.add_child(panel)

func _model_prop(parent: Node3D, key: String, point: Vector3, measure: Vector3, yaw: float) -> void:
	var asset := load("res://assets/old_market/models/" + key + ".glb") as PackedScene
	var prop := asset.instantiate() as Node3D
	prop.position = point
	prop.scale = measure
	prop.rotation.y = yaw
	parent.add_child(prop)

func _puddle(location: Vector3, radius: Vector2, layer: Node3D = null) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(28):
		surface.add_vertex(Vector3.ZERO)
		for edge in [i + 1, i]:
			var a := float(edge) * TAU / 28.0
			var uneven := .83 + .11 * sin(5.0 * a + location.z) + .065 * cos(9.0 * a)
			surface.add_vertex(Vector3(cos(a) * radius.x, 0.0, sin(a) * radius.y) * uneven)
	surface.generate_normals()
	var puddle := MeshInstance3D.new()
	puddle.mesh = surface.commit()
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(.25,.33,.32)
	water.metallic = .32
	water.roughness = .20
	water.cull_mode = BaseMaterial3D.CULL_DISABLED
	puddle.material_override = water
	puddle.position = location
	(layer if layer else backed_up).add_child(puddle)
