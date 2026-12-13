extends Node3D

## Builds the compact ~96m Old Market (1996 Chandrapur) district from modular CC0 assets,
## upgrades surfaces with Poly Haven CC0 PBR materials, and creates collision & mission markers.

const KIRANA_SHOP := preload("res://assets/final_quality/kirana_shop.glb")
const MAT_LIB := preload("res://scripts/old_market_materials.gd")
const INTERACTABLE := preload("res://scripts/investigation/interactable.gd")
const EXPANSION := preload("res://scripts/old_market_expansion.gd")

const SIGN_TEA := preload("res://assets/old_market/signs/sign_tea_stall.png")
const SIGN_KIRANA := preload("res://assets/old_market/signs/sign_kirana.png")
const SIGN_CYCLE := preload("res://assets/old_market/signs/sign_cycle_repair.png")
const SIGN_MARKET := preload("res://assets/old_market/signs/sign_veg_market.png")
const SIGN_PCO := preload("res://assets/old_market/signs/sign_pco.png")
const SIGN_MUNICIPAL := preload("res://assets/old_market/signs/sign_municipal.png")
const SIGN_NOTICE := preload("res://assets/old_market/signs/sign_noticeboard.png")

const SFX_TEA := preload("res://assets/old_market/audio/tea_stall.wav")
const SFX_MARKET := preload("res://assets/old_market/audio/market_crowd.wav")
const SFX_CONSTR := preload("res://assets/old_market/audio/construction.wav")
const SFX_DRAIN := preload("res://assets/old_market/audio/drain_water.wav")

const MODELS := {
	"road": preload("res://assets/old_market/models/road_module.glb"),
	"pavement": preload("res://assets/old_market/models/pavement_module.glb"),
	"drain": preload("res://assets/old_market/models/pavement_drain_module.glb"),
	"stone_paving": preload("res://assets/old_market/models/stone_paving_module.glb"),
	"shop_open": preload("res://assets/old_market/models/shopfront_open.glb"),
	"shop_shutter": preload("res://assets/old_market/models/shopfront_shutter.glb"),
	"balcony": preload("res://assets/old_market/models/balcony_jali.glb"),
	"tank": preload("res://assets/old_market/models/rooftop_tank.glb"),
	"dish": preload("res://assets/old_market/models/satellite_dish.glb"),
	"wall_cable": preload("res://assets/old_market/models/wall_cable_bundle.glb"),
	"compound_gate": preload("res://assets/old_market/models/compound_wall_gate.glb"),
	"staircase": preload("res://assets/old_market/models/external_staircase.glb"),
	"corner_block": preload("res://assets/old_market/models/corner_building_block.glb"),
	"doorway": preload("res://assets/old_market/models/stepped_doorway.glb"),
	"wall_run": preload("res://assets/old_market/models/plaster_wall_run.glb"),
	"shrine": preload("res://assets/old_market/models/street_shrine.glb"),
	"porch": preload("res://assets/old_market/models/pillared_porch.glb"),
	"plants": preload("res://assets/old_market/models/potted_plants.glb"),
	"bunting": preload("res://assets/old_market/models/bunting_line.glb"),
	"bin": preload("res://assets/old_market/models/street_bin.glb"),
	"pots": preload("res://assets/old_market/models/water_pot_set.glb"),
	"colonnade": preload("res://assets/old_market/models/arched_colonnade_bay.glb"),
	"pole": preload("res://assets/old_market/models/utility_pole.glb"),
	"hoarding": preload("res://assets/old_market/models/hoarding_frame.glb"),
	"charpoy": preload("res://assets/old_market/models/charpoy.glb"),
	"stool": preload("res://assets/old_market/models/plastic_stool.glb"),
	"stool_blue": preload("res://assets/old_market/models/plastic_stool_blue.glb"),
	"sacks": preload("res://assets/old_market/models/jute_sack_stack.glb"),
	"crates": preload("res://assets/old_market/models/produce_crate_stack.glb"),
	"awning": preload("res://assets/old_market/models/awning_poles.glb"),
	"awning_red": preload("res://assets/old_market/models/awning_poles_crimson.glb"),
	"veg_stall": preload("res://assets/old_market/models/veg_stall.glb"),
	"spice_stall": preload("res://assets/old_market/models/spice_stall.glb"),
	"tea_stall": preload("res://assets/old_market/models/tea_stall.glb"),
	"sweet_counter": preload("res://assets/old_market/models/sweet_counter.glb"),
	"cloth_stall": preload("res://assets/old_market/models/cloth_stall.glb"),
	"stool_stack": preload("res://assets/old_market/models/plastic_stool_stack.glb"),
	"trunks": preload("res://assets/old_market/models/tin_trunk_stack.glb"),
	"scale": preload("res://assets/old_market/models/weighing_scale.glb"),
	"barrow": preload("res://assets/old_market/models/vending_barrow.glb"),
	"cables": preload("res://assets/old_market/models/overhead_cable_span.glb"),
	"rickshaw": preload("res://assets/old_market/models/auto_rickshaw.glb"),
	"handcart": preload("res://assets/old_market/models/handcart.glb"),
	"scooter": preload("res://assets/old_market/models/scooter.glb"),
	"motorcycle": preload("res://assets/old_market/models/motorcycle.glb"),
	"bicycle": preload("res://assets/old_market/models/bicycle.glb"),
	"tap": preload("res://assets/old_market/models/public_tap.glb"),
}

const PLASTER_PALETTE := [
	Color(0.95, 0.89, 0.76), # Warm cream
	Color(0.92, 0.78, 0.54), # Ochre
	Color(0.84, 0.87, 0.84), # Limewash grey-green
	Color(0.88, 0.68, 0.56), # Dusty terracotta
	Color(0.76, 0.85, 0.83), # Faded teal
]

var mats
var _colliders: StaticBody3D
var _markers_root: Node3D

func _ready() -> void:
	mats = MAT_LIB.new()
	_colliders = StaticBody3D.new()
	_colliders.name = "DistrictColliders"
	_colliders.collision_layer = 1
	_colliders.collision_mask = 0
	add_child(_colliders)

	_markers_root = Node3D.new()
	_markers_root.name = "MissionMarkers"
	add_child(_markers_root)

	_build_ground_and_street()
	_build_west_buildings()
	_build_east_buildings()
	_build_residence_exterior()
	_build_tea_stall()
	_build_general_stores()
	_build_vegetable_market()
	_build_drainage_station()
	_build_construction_site()
	_build_municipal_office()
	_build_vehicles()
	_build_utilities_and_cables()
	_build_surrounding_city_backdrop()
	_build_signboards()
	_build_spatial_audio()
	_build_inspectables()
	_build_mission_markers()
	EXPANSION.build_all(self)
	_build_integration_points()

func _spawn(key: String, pos: Vector3, rot_y_deg: float = 0.0, scale_vec: Vector3 = Vector3.ONE,
		plaster_tint: Color = Color(0.95, 0.89, 0.76), kind: String = "building") -> Node3D:
	var scene: PackedScene = MODELS[key]
	var inst := scene.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees.y = rot_y_deg
	inst.scale = scale_vec
	mats.upgrade_module(inst, plaster_tint, kind)
	add_child(inst)
	return inst

func _add_box_collider(pos: Vector3, size: Vector3, rot_y_deg: float = 0.0) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees.y = rot_y_deg
	_colliders.add_child(cs)

func _add_ground_slope(low: Vector3, high: Vector3, half_width: Vector3) -> void:
	var points := PackedVector3Array()
	for edge in [-half_width, half_width]:
		points.append(low + edge)
		points.append(high + edge)
		points.append(Vector3(low.x, low.y - 0.05, low.z) + edge)
		points.append(Vector3(high.x, low.y - 0.05, high.z) + edge)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	var collision := CollisionShape3D.new()
	collision.shape = shape
	_colliders.add_child(collision)

func _build_ground_and_street() -> void:
	# Main 96m street from Z = -46 to +46 (step 4m)
	for z_idx in range(-12, 12):
		var z := float(z_idx) * 4.0 + 2.0
		# Two 4m road lanes side-by-side (X = -2, +2)
		_spawn("road", Vector3(-2.0, 0.0, z), 0.0, Vector3.ONE, Color.WHITE, "road")
		_spawn("road", Vector3(2.0, 0.0, z), 180.0, Vector3.ONE, Color.WHITE, "road")
		# West roadside open drainage channel + pavement (X = -5.2)
		_spawn("drain", Vector3(-5.2, 0.0, z), 0.0, Vector3.ONE, Color.WHITE, "pavement")
		# East pavement (X = +5.2)
		_spawn("pavement", Vector3(5.2, 0.0, z), 180.0, Vector3.ONE, Color.WHITE, "pavement")

	# Continuous walkable road & pavement colliders (smooth curb step-up)
	_add_box_collider(Vector3(0.0, 0.065, 0.0), Vector3(8.4, 0.13, 102.0))
	_add_box_collider(Vector3(-5.5, 0.135, 0.0), Vector3(2.8, 0.27, 102.0))
	_add_box_collider(Vector3(5.5, 0.135, 0.0), Vector3(2.8, 0.27, 102.0))

	# Sloped collision joins the road and pavement across the visible curbs.
	for side in [-1.0, 1.0]:
		_add_ground_slope(Vector3(side * 3.70, 0.13, 0.0), Vector3(side * 4.10, 0.27, 0.0), Vector3(0.0, 0.0, 49.0))

	# Subtle water ribbon inside the West open roadside drainage channel
	var drain_mesh := BoxMesh.new()
	drain_mesh.size = Vector3(0.36, 0.04, 96.0)
	drain_mesh.material = mats.drain_water_mat
	var drain_water := MeshInstance3D.new()
	drain_water.name = "DrainageWaterRibbon"
	drain_water.mesh = drain_mesh
	drain_water.position = Vector3(-4.35, 0.12, 0.0)
	add_child(drain_water)

	# South street boundary and two edge returns beside the Municipal Office corridor.
	_add_box_collider(Vector3(0.0, 2.0, -47.5), Vector3(24.0, 4.0, 1.0))
	for side in [-1.0, 1.0]:
		_add_box_collider(Vector3(side * 13.2, 2.0, 48.5), Vector3(2.0, 4.0, 1.0))

func _build_west_buildings() -> void:
	# Continuous 2-3 storey Indian street frontage on West side (X = -8.4), facing East (+X)
	var bays := [
		{"z": -42.0, "type": "shop_shutter", "floors": 2, "tint": PLASTER_PALETTE[2]},
		{"z": -38.0, "type": "residence", "floors": 3, "tint": PLASTER_PALETTE[0]},
		{"z": -34.0, "type": "shop_shutter", "floors": 3, "tint": PLASTER_PALETTE[0]},
		# Z = -30.0 left open as South-West Alley to Karigar Galli & Cycle Workshop
		{"z": -26.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[3]},
		{"z": -22.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[0]},
		{"z": -18.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[4]},
		{"z": -14.0, "type": "shop_shutter", "floors": 2, "tint": PLASTER_PALETTE[1]},
		{"z": -10.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[2]},
		{"z": -6.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[0]},
		{"z": -2.0, "type": "shop_shutter", "floors": 3, "tint": PLASTER_PALETTE[3]},
		{"z": 2.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[1]},
		{"z": 6.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[4]},
		{"z": 10.0, "type": "shop_shutter", "floors": 2, "tint": PLASTER_PALETTE[0]},
		{"z": 14.0, "type": "corner_block", "floors": 2, "tint": PLASTER_PALETTE[2]},
		# Z = 18..28 is the Small Construction Site!
		{"z": 30.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[1]},
	]
	for b in bays:
		var z: float = b["z"]
		var tint: Color = b["tint"]
		var t: String = b["type"]
		if t == "residence":
			_spawn("doorway", Vector3(-7.4, 0.25, z), 90.0, Vector3.ONE, tint)
			_spawn("wall_run", Vector3(-8.2, 0.25, z), 90.0, Vector3(1.0, 1.25, 1.0), tint)
		elif is_equal_approx(z, -18.0):
			_build_walk_in_kirana()
		elif t == "corner_block":
			_spawn("corner_block", Vector3(-9.2, 0.25, z), 0.0, Vector3.ONE, tint)
		else:
			_spawn(t, Vector3(-8.4, 0.25, z), 0.0, Vector3.ONE, tint)
		if b["floors"] >= 2 and t != "corner_block":
			_spawn("balcony", Vector3(-8.4, 4.15, z), 0.0, Vector3.ONE, tint)
		if b["floors"] >= 3 and t != "corner_block":
			_spawn("balcony", Vector3(-8.4, 7.95, z), 0.0, Vector3.ONE, tint)
			if int(abs(z)) % 8 == 2:
				_spawn("tank", Vector3(-8.6, 11.75, z), 0.0, Vector3.ONE, tint)
		if int(abs(z)) % 12 == 6:
			_spawn("dish", Vector3(-7.8, 7.95, z), 45.0, Vector3.ONE, tint)
			_spawn("wall_cable", Vector3(-6.6, 2.2, z + 1.5), 0.0, Vector3.ONE, tint)

	# West building line colliders (leaving open South-West Alley Z=-32..-28 and Infra Yard Z=15..29)
	_add_box_collider(Vector3(-8.6, 4.0, -39.25), Vector3(3.8, 8.0, 13.5))
	_add_box_collider(Vector3(-8.6, 4.0, -23.65), Vector3(3.8, 8.0, 7.7))
	_add_box_collider(Vector3(-8.6, 4.0, -.65), Vector3(3.8, 8.0, 31.3))
	_add_box_collider(Vector3(-8.6, 4.0, 31.0), Vector3(3.8, 8.0, 4.5))

func _build_walk_in_kirana() -> void:
	var shop := KIRANA_SHOP.instantiate() as Node3D
	shop.name = "WalkInKirana"
	shop.position = Vector3(-6.74,.27,-18.0)
	shop.rotation_degrees.y = 90
	add_child(shop)
	# Solid walls and furniture, plus a continuous floor with a clear entrance.
	_add_box_collider(Vector3(-8.72, .135, -18.0), Vector3(4.32,.27,3.85))
	_add_box_collider(Vector3(-10.74, 1.70, -18.0), Vector3(.23,2.9,3.80))
	for z in [-19.85,-16.15]:
		_add_box_collider(Vector3(-8.71,1.70,z), Vector3(4.11,2.9,.25))
	for z in [-19.16,-16.84]:
		_add_box_collider(Vector3(-6.775,1.62,z), Vector3(.24,2.75,1.02))
	_add_box_collider(Vector3(-9.12, 1.34, -16.49), Vector3(2.66,2.15,.49))
	_add_box_collider(Vector3(-9.28,.75,-19.20), Vector3(1.88,1.0,.89))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-8.32,2.84,-17.8)
	lamp.light_color = Color(.97,.83,.59)
	lamp.light_energy = 1.02
	lamp.omni_range = 4.2
	add_child(lamp)

func _build_east_buildings() -> void:
	# East side buildings (X = +8.4), facing West (-X), rotated 180 deg
	var bays := [
		{"z": -42.0, "type": "shop_shutter", "floors": 2, "tint": PLASTER_PALETTE[1]},
		{"z": -38.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[0]},
		{"z": -34.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[3]},
		# Z = -30.0 left open as South-East Alley to Shanti Nagar Residential Courtyard
		# Z = -26 is Tea Stall recess
		{"z": -22.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[0]},
		{"z": -18.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[4]},
		{"z": -14.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[1]},
		{"z": -10.0, "type": "shop_shutter", "floors": 3, "tint": PLASTER_PALETTE[0]},
		{"z": -6.0, "type": "corner_block", "floors": 2, "tint": PLASTER_PALETTE[3]},
		# Z = -2..+14 is the Vegetable Market Plaza (open bay recessed to X = +13)
		{"z": 18.0, "type": "corner_block", "floors": 2, "tint": PLASTER_PALETTE[2]},
		{"z": 22.0, "type": "shop_open", "floors": 3, "tint": PLASTER_PALETTE[0]},
		{"z": 26.0, "type": "shop_open", "floors": 2, "tint": PLASTER_PALETTE[1]},
		{"z": 30.0, "type": "shop_shutter", "floors": 3, "tint": PLASTER_PALETTE[4]},
	]
	for b in bays:
		var z: float = b["z"]
		var tint: Color = b["tint"]
		var t: String = b["type"]
		if t == "corner_block":
			_spawn("corner_block", Vector3(9.2, 0.25, z), 180.0, Vector3.ONE, tint)
		else:
			_spawn(t, Vector3(8.4, 0.25, z), 180.0, Vector3.ONE, tint)
		if b["floors"] >= 2 and t != "corner_block":
			_spawn("balcony", Vector3(8.4, 4.15, z), 180.0, Vector3.ONE, tint)
		if b["floors"] >= 3 and t != "corner_block":
			_spawn("balcony", Vector3(8.4, 7.95, z), 180.0, Vector3.ONE, tint)
			if int(abs(z)) % 8 == 2:
				_spawn("tank", Vector3(8.6, 11.75, z), 180.0, Vector3.ONE, tint)
		if int(abs(z)) % 12 == 2:
			_spawn("hoarding", Vector3(6.8, 3.8, z), 180.0, Vector3.ONE, tint)

	# East building line colliders (leaving open SE Alley Z=-32..-28 and Sabzi Mandi->Water Supply Z=-3..+16)
	_add_box_collider(Vector3(8.6, 4.0, -38.25), Vector3(3.8, 8.0, 11.5))
	_add_box_collider(Vector3(8.6, 4.0, -14.5), Vector3(3.8, 8.0, 19.0))
	_add_box_collider(Vector3(8.6, 4.0, 24.5), Vector3(3.8, 8.0, 15.0))

func _build_residence_exterior() -> void:
	# Protagonist's residence details at Z = -38, West side
	_spawn("staircase", Vector3(-6.7, 0.25, -35.5), 0.0, Vector3.ONE, PLASTER_PALETTE[0])
	_spawn("plants", Vector3(-6.3, 0.27, -39.2), 0.0, Vector3.ONE)
	_spawn("bicycle", Vector3(-6.0, 0.27, -34.2), 18.0, Vector3.ONE)
	_add_box_collider(Vector3(-6.7, 1.5, -35.5), Vector3(1.2, 3.0, 2.2))

func _build_tea_stall() -> void:
	# Tea stall backing shopfront so no sky gap appears behind the stall
	_spawn("shop_shutter", Vector3(8.6, 0.25, -26.0), 180.0, Vector3.ONE, PLASTER_PALETTE[1])
	_spawn("balcony", Vector3(8.6, 4.15, -26.0), 180.0, Vector3.ONE, PLASTER_PALETTE[1])
	# Chai Tapri on East pavement/recess around Z = -26
	_spawn("tea_stall", Vector3(6.6, 0.27, -26.0), 180.0, Vector3.ONE, PLASTER_PALETTE[1])
	_spawn("awning_red", Vector3(5.6, 0.27, -26.0), 180.0, Vector3.ONE)
	_spawn("stool", Vector3(5.3, 0.27, -24.8), 15.0)
	_spawn("stool_blue", Vector3(5.6, 0.27, -24.3), -20.0)
	_spawn("stool_stack", Vector3(6.2, 0.27, -27.2), 0.0)
	_spawn("pots", Vector3(6.1, 0.27, -24.9), 30.0)
	_spawn("charpoy", Vector3(6.3, 0.27, -28.6), 90.0)
	_add_box_collider(Vector3(6.6, 1.2, -26.0), Vector3(1.0, 2.4, 2.2))
	_add_box_collider(Vector3(6.3, 0.4, -28.6), Vector3(1.5, 0.8, 2.1))

func _build_general_stores() -> void:
	# Props along the General Store stretch (Z = -20 to -10)
	_spawn("awning", Vector3(-6.1, 0.27, -18.0), 0.0)
	_spawn("trunks", Vector3(-6.1, 0.27, -15.84), 10.0)
	_spawn("scale", Vector3(-6.0, 0.27, -19.2), 0.0)
	_spawn("cloth_stall", Vector3(6.2, 0.27, -18.0), 180.0)
	_spawn("sweet_counter", Vector3(6.2, 0.27, -14.2), 180.0)
	_spawn("bunting", Vector3(0.0, 5.2, -16.0), 0.0, Vector3(2.2, 1.0, 1.0))
	_add_box_collider(Vector3(-6.1, 0.6, -15.84), Vector3(.92, 1.2, .82))
	_add_box_collider(Vector3(6.2, 1.0, -16.0), Vector3(1.2, 2.0, 5.0))

func _build_vegetable_market() -> void:
	# Stone-paved Sabzi Mandi plaza on East side (X = 6.5..13.5, Z = -2..+14)
	for x in [8.0, 12.0]:
		for z in [0.0, 4.0, 8.0, 12.0]:
			_spawn("stone_paving", Vector3(x, 0.0, z), 0.0, Vector3.ONE, Color.WHITE, "pavement")
	_add_box_collider(Vector3(10.0, 0.135, 6.0), Vector3(8.0, 0.27, 16.0))
	# Back buildings framing the market plaza (leaving Z = +12..+16 open to Public Water Supply)
	for z in [0.0, 4.0, 8.0]:
		_spawn("shop_open", Vector3(14.5, 0.25, z), 180.0, Vector3.ONE, PLASTER_PALETTE[0])
		_spawn("balcony", Vector3(14.5, 4.15, z), 180.0, Vector3.ONE, PLASTER_PALETTE[0])
	_add_box_collider(Vector3(15.2, 4.0, 4.0), Vector3(3.0, 8.0, 12.5))

	# Market stalls, spice stall, barrows, crates, sacks
	_spawn("veg_stall", Vector3(8.2, 0.27, 1.0), 180.0)
	_spawn("veg_stall", Vector3(8.2, 0.27, 5.5), 180.0)
	_spawn("spice_stall", Vector3(8.4, 0.27, 10.0), 180.0)
	_spawn("awning_red", Vector3(7.4, 0.27, 3.0), 180.0)
	_spawn("awning", Vector3(7.4, 0.27, 9.5), 180.0)
	_spawn("crates", Vector3(6.6, 0.27, 2.5), 25.0)
	_spawn("sacks", Vector3(6.8, 0.27, 7.6), -15.0)
	_spawn("barrow", Vector3(10.5, 0.27, 3.5), 140.0)
	_spawn("handcart", Vector3(10.8, 0.27, 11.2), -25.0)
	# Neighbourhood corner shrine beside the market
	_spawn("shrine", Vector3(11.6, 0.27, -2.2), 180.0, Vector3.ONE, PLASTER_PALETTE[1])
	_add_box_collider(Vector3(8.2, 1.0, 5.5), Vector3(1.6, 2.0, 11.0))
	_add_box_collider(Vector3(11.6, 2.0, -2.2), Vector3(3.6, 4.0, 3.6))

func _build_drainage_station() -> void:
	# West roadside public tap & drainage inspection props (Z = +8..+12)
	_spawn("tap", Vector3(-6.0, 0.27, 9.5), 0.0)
	_spawn("pots", Vector3(-5.8, 0.27, 11.0), 40.0)
	_spawn("bin", Vector3(-4.8, 0.27, 7.2), 0.0)
	# Blocked drain storytelling: spilled contractor rubble, cement sack, and pipe segment near grate
	_box_prop(Vector3(-4.45, 0.24, 10.2), Vector3(0.45, 0.16, 0.65), mats.brick_mat)
	_box_prop(Vector3(-4.55, 0.22, 11.1), Vector3(0.32, 0.14, 0.48), mats.concrete_mat)
	_add_box_collider(Vector3(-6.0, 0.8, 9.5), Vector3(1.2, 1.6, 1.5))

func _build_construction_site() -> void:
	# Small construction site on West side (Z = +18 to +28, X = -6.5 to -13.0)
	for x in [-8.0, -12.0]:
		for z in [19.0, 23.0, 27.0]:
			_spawn("stone_paving", Vector3(x, 0.0, z), 0.0, Vector3.ONE, Color.WHITE, "pavement")
	_add_box_collider(Vector3(-10.0, 0.135, 23.0), Vector3(8.0, 0.27, 12.0))

	_spawn("compound_gate", Vector3(-6.6, 0.27, 20.0), 0.0, Vector3.ONE, PLASTER_PALETTE[3])
	_spawn("compound_gate", Vector3(-6.6, 0.27, 26.0), 0.0, Vector3.ONE, PLASTER_PALETTE[3])
	_spawn("wall_run", Vector3(-11.5, 0.27, 22.0), 0.0, Vector3(1.4, 0.8, 1.0), PLASTER_PALETTE[3])
	_spawn("sacks", Vector3(-8.5, 0.27, 20.5), 15.0)
	_spawn("handcart", Vector3(-8.2, 0.27, 24.5), 35.0)

	# Half-built brick pillars, brick pallet & steel/bamboo scaffolding
	for i in range(3):
		var pz := 19.5 + float(i) * 3.5
		_box_prop(Vector3(-10.5, 1.6, pz), Vector3(0.45, 2.8, 0.45), mats.brick_mat)
	# Scaffolding poles & planks
	for sx in [-10.0, -11.2]:
		for sz in [19.0, 23.0, 27.0]:
			_box_prop(Vector3(sx, 2.2, sz), Vector3(0.08, 4.2, 0.08), mats.metal_dark_mat)
	_box_prop(Vector3(-10.6, 2.4, 23.0), Vector3(0.7, 0.08, 8.2), mats.wood_mat)
	# Brick stack & sand mound
	_box_prop(Vector3(-8.4, 0.72, 18.8), Vector3(1.4, 0.9, 1.1), mats.brick_mat)
	_box_prop(Vector3(-9.2, 0.55, 26.5), Vector3(2.2, 0.6, 1.8), mats.concrete_mat)
	_add_box_collider(Vector3(-10.5, 2.0, 23.0), Vector3(2.0, 4.0, 9.0))

func _build_municipal_office() -> void:
	# Major visual landmark at the North end (Z = +36 to +48), facing South (-Z) down the street!
	for x in [-6.0, -2.0, 2.0, 6.0]:
		for z in [36.0, 40.0, 44.0]:
			_spawn("stone_paving", Vector3(x, 0.0, z), 0.0, Vector3.ONE, Color.WHITE, "pavement")
	_add_box_collider(Vector3(0.0, 0.135, 40.0), Vector3(16.0, 0.27, 12.0))
	_add_ground_slope(Vector3(0.0, 0.13, 33.6), Vector3(0.0, 0.27, 34.0), Vector3(4.1, 0.0, 0.0))

	var civic_cream := Color(0.96, 0.92, 0.82)
	# Ground floor arched colonnade & grand porch facing South (+90 deg rotation); doorway opens into Area C interior
	for x in [-4.2, 4.2]:
		_spawn("colonnade", Vector3(x, 0.27, 43.0), 90.0, Vector3.ONE, civic_cream)
	_spawn("porch", Vector3(0.0, 0.27, 41.2), 90.0, Vector3(1.15, 1.05, 1.15), civic_cream)

	# 2nd & 3rd floor civic facade facing South (+90 deg rotation)
	for x in [-4.2, 0.0, 4.2]:
		_spawn("balcony", Vector3(x, 4.15, 43.2), 90.0, Vector3.ONE, civic_cream)
		_spawn("balcony", Vector3(x, 7.95, 43.2), 90.0, Vector3.ONE, civic_cream)
	_spawn("tank", Vector3(-4.0, 11.75, 43.5), 0.0, Vector3.ONE, civic_cream)
	_spawn("tank", Vector3(4.0, 11.75, 43.5), 0.0, Vector3.ONE, civic_cream)

	# Compound wall & gate flanking the Municipal Plaza
	_spawn("compound_gate", Vector3(-6.2, 0.27, 36.2), -90.0, Vector3.ONE, civic_cream)
	_spawn("compound_gate", Vector3(6.2, 0.27, 36.2), -90.0, Vector3.ONE, civic_cream)
	_spawn("plants", Vector3(-2.4, 0.27, 39.0), 0.0)
	_spawn("plants", Vector3(2.4, 0.27, 39.0), 0.0)

	# Signboard: CHANDRAPUR MUNICIPAL CORPORATION - WARD 04 (Marathi + English)
	_mount_sign(SIGN_MUNICIPAL, Vector3(0.0, 4.45, 40.52), Vector3(0, 180, 0), Vector2(5.4, 1.5))

	# Warm interior lantern light & records desk visible inside the Municipal porch
	var porch_light := OmniLight3D.new()
	porch_light.position = Vector3(0.0, 2.8, 42.5)
	porch_light.light_color = Color(1.0, 0.86, 0.62)
	porch_light.light_energy = 1.4
	porch_light.omni_range = 6.5
	add_child(porch_light)
	_box_prop(Vector3(-.42, 0.68, 43.2), Vector3(.91, 0.78, 0.7), mats.wood_mat)

	_add_box_collider(Vector3(-6.2, 1.5, 36.2), Vector3(4.5, 3.0, 0.6))
	_add_box_collider(Vector3(6.2, 1.5, 36.2), Vector3(4.5, 3.0, 0.6))

func _build_vehicles() -> void:
	# Autorickshaws, vintage scooters, motorcycles, bicycles parked authentically along curbs
	var vehicles := [
		{"k": "rickshaw", "p": Vector3(3.1, 0.13, -30.5), "r": 174.0, "c": Vector3(1.8, 2.0, 2.8)},
		{"k": "rickshaw", "p": Vector3(-3.0, 0.13, -4.0), "r": 5.0, "c": Vector3(1.8, 2.0, 2.8)},
		{"k": "rickshaw", "p": Vector3(3.0, 0.13, 28.0), "r": -170.0, "c": Vector3(1.8, 2.0, 2.8)},
		{"k": "scooter", "p": Vector3(-3.5, 0.13, -24.0), "r": 32.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "scooter", "p": Vector3(3.5, 0.13, -15.5), "r": -38.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "scooter", "p": Vector3(-3.4, 0.13, 14.0), "r": 20.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "scooter", "p": Vector3(5.0, 0.27, 34.0), "r": -45.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "motorcycle", "p": Vector3(3.6, 0.13, -21.0), "r": -28.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "motorcycle", "p": Vector3(-3.5, 0.13, 3.0), "r": 18.0, "c": Vector3(0.8, 1.2, 1.8)},
		{"k": "bicycle", "p": Vector3(4.8, 0.27, -23.5), "r": 80.0, "c": Vector3(0.7, 1.1, 1.8)},
		{"k": "bicycle", "p": Vector3(-5.0, 0.27, 12.2), "r": 95.0, "c": Vector3(0.7, 1.1, 1.8)},
	]
	for v in vehicles:
		_spawn(v["k"], v["p"], v["r"])
		_add_box_collider(v["p"] + Vector3(0, v["c"].y * 0.5, 0), v["c"], v["r"])

func _build_utilities_and_cables() -> void:
	for z in [-38.0, -18.0, 2.0, 22.0]:
		_spawn("pole", Vector3(-4.3, 0.27, z), 0.0)
		_spawn("pole", Vector3(4.3, 0.27, z + 6.0), 180.0)
		_add_box_collider(Vector3(-4.3, 2.5, z), Vector3(0.45, 5.0, 0.45))
		_add_box_collider(Vector3(4.3, 2.5, z + 6.0), Vector3(0.45, 5.0, 0.45))
	# Overhead cables spanning between poles (hide the embedded pole meshes in overhead_cable_span)
	for z in [-38.0, -18.0, 2.0, 22.0]:
		var span := _spawn("cables", Vector3(0.0, 4.35, z), 90.0, Vector3(1.0, 1.0, 1.42))
		for mi in span.find_children("*", "MeshInstance3D", true, false):
			var n := String(mi.name).to_lower()
			if not n.ends_with("charcoal"):
				mi.hide()

func _build_surrounding_city_backdrop() -> void:
	# Distant outer city blocks outside the expanded ~155m x 100m playable perimeter
	for z in [-44.0, -24.0, -4.0, 16.0, 36.0]:
		_spawn("corner_block", Vector3(-47.0, 0.0, z), 0.0, Vector3(1.5, 1.6, 1.5), PLASTER_PALETTE[2])
		_spawn("corner_block", Vector3(53.0, 0.0, z), 180.0, Vector3(1.5, 1.6, 1.5), PLASTER_PALETTE[0])
	# South street closure (behind the player's residence)
	_spawn("corner_block", Vector3(-4.0, 0.0, -52.0), 90.0, Vector3(1.4, 1.3, 1.4), PLASTER_PALETTE[1])
	_spawn("corner_block", Vector3(4.0, 0.0, -52.0), 90.0, Vector3(1.4, 1.4, 1.4), PLASTER_PALETTE[3])
	# North skyline behind Municipal Office Interior
	_spawn("corner_block", Vector3(-11.0, 0.0, 68.0), -90.0, Vector3(1.5, 1.8, 1.5), PLASTER_PALETTE[0])
	_spawn("corner_block", Vector3(11.0, 0.0, 68.0), -90.0, Vector3(1.5, 1.7, 1.5), PLASTER_PALETTE[4])

func _build_mission_markers() -> void:
	var markers := [
		{"name": "ResidenceExit", "pos": Vector3(-5.6, 0.30, -36.0), "cat": "spawn", "label": "1996 Residence"},
		{"name": "TeaStall", "pos": Vector3(4.8, 0.30, -26.0), "cat": "npc", "label": "Chai Tapri"},
		{"name": "GeneralStore", "pos": Vector3(-4.8, 0.30, -16.0), "cat": "investigation", "label": "General Stores"},
		{"name": "VegetableMarket", "pos": Vector3(7.2, 0.30, 5.0), "cat": "npc", "label": "Sabzi Mandi"},
		{"name": "DrainageChannel", "pos": Vector3(-4.6, 0.30, 10.0), "cat": "infrastructure", "label": "Ward 04 Open Drain"},
		{"name": "ConstructionSite", "pos": Vector3(-6.2, 0.30, 23.0), "cat": "infrastructure", "label": "Construction Site"},
		{"name": "MunicipalOffice", "pos": Vector3(0.0, 0.30, 38.0), "cat": "landmark", "label": "Municipal Office"},
	]
	for m in markers:
		var mk := Marker3D.new()
		mk.name = m["name"]
		mk.position = m["pos"]
		mk.set_meta("category", m["cat"])
		mk.set_meta("display_name", m["label"])
		mk.add_to_group("mission_markers")
		_markers_root.add_child(mk)

func _build_integration_points() -> void:
	var hooks := Node3D.new()
	hooks.name = "IntegrationPoints"
	add_child(hooks)
	for sub in ["NPCSpawnPoints", "TrafficWaypoints", "OpenVINOServiceHook"]:
		var n := Node3D.new()
		n.name = sub
		hooks.add_child(n)

func _mount_sign(tex: Texture2D, pos: Vector3, rot_deg: Vector3, size: Vector2) -> void:
	var board := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size
	var smat := StandardMaterial3D.new()
	smat.albedo_texture = tex
	smat.roughness = 0.72
	qm.material = smat
	board.mesh = qm
	board.position = pos
	board.rotation_degrees = rot_deg
	add_child(board)

	# Backing timber/metal board
	var back := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x + 0.08, size.y + 0.08, 0.06)
	bm.material = mats.wood_mat
	back.mesh = bm
	back.position = pos - (Basis.from_euler(rot_deg * PI / 180.0).z * 0.035)
	back.rotation_degrees = rot_deg
	add_child(back)

func _build_signboards() -> void:
	# East side signs (facing West = -90 deg around Y)
	_mount_sign(SIGN_TEA, Vector3(6.55, 3.15, -26.0), Vector3(0, -90, 0), Vector2(3.2, 1.0))
	_mount_sign(SIGN_CYCLE, Vector3(6.55, 3.40, -18.0), Vector3(0, -90, 0), Vector2(3.4, 1.05))
	_mount_sign(SIGN_MARKET, Vector3(6.65, 3.45, 5.0), Vector3(0, -90, 0), Vector2(3.8, 1.15))
	_mount_sign(SIGN_NOTICE, Vector3(6.05, 1.70, -2.5), Vector3(0, -90, 0), Vector2(1.6, 0.52))
	# West side signs (facing East = +90 deg around Y)
	_mount_sign(SIGN_KIRANA, Vector3(-6.54, 2.91, -18.0), Vector3(0, 90, 0), Vector2(3.34, .42))
	_mount_sign(SIGN_PCO, Vector3(-6.55, 3.40, -10.0), Vector3(0, 90, 0), Vector2(3.2, 1.0))

func _build_spatial_audio() -> void:
	var zones := [
		{"name": "TeaStallAudio", "stream": SFX_TEA, "pos": Vector3(6.0, 1.5, -26.0), "db": -12.0, "dist": 18.0},
		{"name": "MarketAudio", "stream": SFX_MARKET, "pos": Vector3(8.5, 1.8, 5.0), "db": -11.0, "dist": 24.0},
		{"name": "ConstructionAudio", "stream": SFX_CONSTR, "pos": Vector3(-8.5, 1.5, 22.0), "db": -13.0, "dist": 22.0},
		{"name": "DrainAudio", "stream": SFX_DRAIN, "pos": Vector3(-4.5, 0.5, 10.0), "db": -15.0, "dist": 12.0},
	]
	for z in zones:
		var wav := (z["stream"] as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		var p := AudioStreamPlayer3D.new()
		p.name = z["name"]
		p.stream = wav
		p.position = z["pos"]
		p.volume_db = float(z["db"])
		p.max_distance = float(z["dist"])
		p.unit_size = 3.0
		p.autoplay = true
		add_child(p)


func _add_interactable(pos: Vector3, config: Dictionary) -> StaticBody3D:
	var item := StaticBody3D.new()
	item.set_script(INTERACTABLE)
	item.position = pos
	item.setup(config)
	add_child(item)
	return item

func _build_inspectables() -> void:
	# 1. Community Noticeboard (Sabzi Mandi corner)
	_add_interactable(Vector3(6.05, 1.65, -2.5), {
		"interactable_id": "inspect_community_noticeboard",
		"prompt_action": "Examine",
		"display_title": "municipal notice",
		"interaction_type": "document",
		"inspection_mode": "document",
		"interaction_distance": 2.5,
		"evidence_id": "community_drainage_complaint",
		"collider_size": Vector3(0.35, 0.85, 1.75),
	})

	# 2. Blocked Drain (West roadside drainage channel)
	_add_interactable(Vector3(-4.50, 0.35, 10.6), {
		"interactable_id": "inspect_blocked_drain",
		"prompt_action": "Inspect",
		"display_title": "drainage channel",
		"interaction_type": "infrastructure",
		"inspection_mode": "in_world",
		"interaction_distance": 2.6,
		"evidence_id": "blocked_drain_rubble",
		"collider_size": Vector3(0.95, 0.75, 1.9),
	})

	# 3. Construction Materials (accessible inside Construction Site entrance)
	var pipe_mat := StandardMaterial3D.new()
	pipe_mat.albedo_color = Color(0.56, 0.54, 0.50)
	pipe_mat.roughness = 0.88
	for off_y in [0.42, 0.73]:
		var pipe := MeshInstance3D.new()
		pipe.mesh = _field_pipe_mesh(pipe_mat)
		pipe.position = Vector3(-7.4, off_y, 22.8)
		add_child(pipe)
	_add_interactable(Vector3(-7.4, 0.55, 22.8), {
		"interactable_id": "inspect_construction_materials",
		"prompt_action": "Examine",
		"display_title": "construction materials",
		"interaction_type": "evidence",
		"inspection_mode": "in_world",
		"interaction_distance": 2.6,
		"evidence_id": "construction_material_sample",
		"collider_size": Vector3(0.9, 0.8, 1.7),
	})

	# 4. Municipal Engineering Blueprint (Municipal Office records desk)
	var bp_mat := StandardMaterial3D.new()
	bp_mat.albedo_color = Color(0.14, 0.30, 0.46)
	bp_mat.roughness = 0.75
	_box_prop(Vector3(-0.35, 1.09, 43.2), Vector3(0.48, 0.02, 0.34), bp_mat)
	_add_interactable(Vector3(-0.35, 1.12, 43.2), {
		"interactable_id": "inspect_municipal_blueprint",
		"prompt_action": "Read",
		"display_title": "engineering blueprint",
		"interaction_type": "document",
		"inspection_mode": "document",
		"interaction_distance": 2.5,
		"evidence_id": "municipal_drainage_blueprint",
		"collider_size": Vector3(0.52, 0.25, 0.42),
	})

	# 5. Municipal Approval Record (Municipal Office records desk)
	_add_interactable(Vector3(0.46, 1.13, 42.94), {
		"interactable_id": "inspect_historical_record",
		"prompt_action": "Examine",
		"display_title": "File 409 drawer",
		"interaction_type": "document",
		"inspection_mode": "document",
		"interaction_distance": 2.5,
		"evidence_id": "historical_approval_record",
		"collider_size": Vector3(.68, .39, .65),
	})

func _field_pipe_mesh(material: Material) -> ArrayMesh:
	var gauge_fixture := preload("res://scripts/investigation/pipe_gauge_fixture.gd")
	var outer: float = gauge_fixture.SITE_DIAMETER_MM / 2000.0
	var inner := outer * 0.76
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for segment in range(32):
		var a := TAU * float(segment) / 32.0
		var b := TAU * float(segment + 1) / 32.0
		var u := Vector3(cos(a), sin(a), 0.0)
		var v := Vector3(cos(b), sin(b), 0.0)
		var n := Vector3(0.0, 0.0, -0.8)
		var f := Vector3(0.0, 0.0, 0.8)
		_pipe_quad(surface, u * outer + n, u * outer + f, v * outer + f, v * outer + n)
		_pipe_quad(surface, v * inner + n, v * inner + f, u * inner + f, u * inner + n)
		_pipe_quad(surface, u * outer + f, u * inner + f, v * inner + f, v * outer + f)
		_pipe_quad(surface, v * outer + n, v * inner + n, u * inner + n, u * outer + n)
	surface.generate_normals()
	return surface.commit()

func _pipe_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point in [a, b, c, a, c, d]:
		surface.add_vertex(point)

func _box_prop(pos: Vector3, size: Vector3, mat: Material) -> void:
	var m := BoxMesh.new()
	m.size = size
	m.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = pos
	add_child(mi)
