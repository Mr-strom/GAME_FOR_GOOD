extends RefCounted

## Experience Upgrade A: Modular builder for Chandrapur's expanded 1996 semi-open-world areas.
## Builds Areas A (Residential), B (Public Water Supply), C (Municipal Interior),
## D (Expanded Infrastructure), E (Karigar Galli & Accessible Shop Alcoves), plus location markers.

const PALETTE := [
	Color(0.95, 0.89, 0.76),
	Color(0.92, 0.78, 0.54),
	Color(0.84, 0.87, 0.84),
	Color(0.88, 0.68, 0.56),
	Color(0.76, 0.85, 0.83),
]

static func build_all(district: Node3D) -> void:
	_build_area_a_residential(district)
	_build_area_b_water_supply(district)
	_build_area_c_municipal_interior(district)
	_build_area_d_infrastructure(district)
	_build_area_e_side_street_and_shops(district)
	_build_expansion_markers(district)
	_apply_visibility_culling(district)

static func _pave_area(d: Node3D, x0: float, x1: float, z0: float, z1: float, y: float = 0.0, use_stone: bool = false) -> void:
	var key := "stone_paving" if use_stone else "pavement"
	var step_x := 4.0 if use_stone else 2.4
	var x := x0 + step_x * 0.5
	while x < x1:
		var z := z0 + 2.0
		while z < z1:
			d._spawn(key, Vector3(x, y, z), 0.0, Vector3.ONE, Color.WHITE, "pavement")
			z += 4.0
		x += step_x
	d._add_box_collider(Vector3((x0 + x1) * 0.5, y + 0.135, (z0 + z1) * 0.5), Vector3(abs(x1 - x0) + 0.5, 0.27, abs(z1 - z0) + 0.5))

static func _wall_box(d: Node3D, pos: Vector3, size: Vector3, mat: Material, add_col: bool = true) -> void:
	d._box_prop(pos, size, mat)
	if add_col:
		d._add_box_collider(pos, size)

static func _build_area_a_residential(d: Node3D) -> void:
	# South-East Residential Alley (Z = -32..-27.5, X = 6.5..16.5) + Shanti Nagar Courtyard (X = 16..44, Z = -32..-6)
	_pave_area(d, 6.5, 44.0, -32.0, -27.5, 0.0, true)
	_pave_area(d, 16.0, 44.0, -27.5, -6.0, 0.0, true)

	# 2-storey residential buildings framing Shanti Nagar Courtyard
	for bx in [20.0, 24.0, 28.0, 32.0, 36.0]:
		# South block facing North (-Z -> +Z, rot 90)
		d._spawn("wall_run", Vector3(bx, 0.25, -34.5), 0.0, Vector3(1.0, 1.25, 1.0), PALETTE[0])
		d._spawn("balcony", Vector3(bx, 4.15, -34.5), 90.0, Vector3.ONE, PALETTE[0])
		# North block facing South (rot -90)
		if bx < 30.0:
			d._spawn("wall_run", Vector3(bx, 0.25, -3.5), 0.0, Vector3(1.0, 1.25, 1.0), PALETTE[2])
			d._spawn("balcony", Vector3(bx, 4.15, -3.5), -90.0, Vector3.ONE, PALETTE[2])
	d._add_box_collider(Vector3(28.0, 3.5, -35.0), Vector3(22.0, 7.0, 3.0))
	d._add_box_collider(Vector3(24.0, 3.5, -3.0), Vector3(14.0, 7.0, 3.0))

	# East block framing courtyard (X = 45.5)
	for bz in [-28.0, -24.0, -20.0, -16.0, -12.0]:
		d._spawn("shop_shutter", Vector3(45.5, 0.25, bz), 180.0, Vector3.ONE, PALETTE[3])
		d._spawn("balcony", Vector3(45.5, 4.15, bz), 180.0, Vector3.ONE, PALETTE[3])
		if int(abs(bz)) % 8 == 0:
			d._spawn("tank", Vector3(45.5, 7.95, bz), 180.0)
	d._add_box_collider(Vector3(46.0, 4.0, -20.0), Vector3(3.8, 8.0, 22.0))

	# Intimate residential details: doorways, external stairs, charpoys, laundry lines, potted plants, bicycles
	d._spawn("doorway", Vector3(22.0, 0.25, -32.2), 180.0, Vector3.ONE, PALETTE[0])
	d._spawn("doorway", Vector3(32.0, 0.25, -32.2), 180.0, Vector3.ONE, PALETTE[1])
	d._spawn("staircase", Vector3(42.8, 0.25, -24.0), 180.0, Vector3.ONE, PALETTE[3])
	d._spawn("charpoy", Vector3(25.0, 0.27, -25.5), 10.0)
	d._spawn("charpoy", Vector3(38.5, 0.27, -14.0), 85.0)
	d._spawn("plants", Vector3(20.2, 0.27, -31.2), 0.0)
	d._spawn("plants", Vector3(34.5, 0.27, -31.2), 45.0)
	d._spawn("pots", Vector3(23.5, 0.27, -31.0), 20.0)
	d._spawn("bicycle", Vector3(28.0, 0.27, -29.0), 65.0)
	d._spawn("scooter", Vector3(36.0, 0.27, -28.5), -30.0)
	d._add_box_collider(Vector3(25.0, 0.4, -25.5), Vector3(1.5, 0.8, 2.1))
	d._add_box_collider(Vector3(38.5, 0.4, -14.0), Vector3(2.1, 0.8, 1.5))

	# Overhead laundry lines across courtyard
	d._spawn("bunting", Vector3(28.0, 4.4, -20.0), 0.0, Vector3(2.8, 1.0, 1.0))
	d._spawn("bunting", Vector3(34.0, 4.6, -15.0), 90.0, Vector3(2.4, 1.0, 1.0))

static func _build_area_b_water_supply(d: Node3D) -> void:
	# North-East Connector from Residential Courtyard (X = 22..38, Z = -6..14) + Sabzi Mandi Connector (X = 14..24, Z = 12..16.5)
	_pave_area(d, 22.0, 38.0, -6.0, 26.0, 0.0, true)
	_pave_area(d, 14.0, 24.0, 12.0, 16.5, 0.0, true)

	# Jal Kendra / Public Water Supply Station (X = 24..38, Z = 14..26)
	# Elevated community water tank on concrete plinth
	_wall_box(d, Vector3(33.5, 1.2, 22.0), Vector3(3.4, 2.2, 3.4), d.mats.concrete_mat)
	d._spawn("tank", Vector3(33.5, 2.3, 22.0), 0.0, Vector3(1.4, 1.4, 1.4))

	# Public tap stand, storage drums, water pots, and wet drainage puddle
	d._spawn("tap", Vector3(28.5, 0.27, 19.5), -90.0, Vector3(1.2, 1.2, 1.2))
	d._spawn("pots", Vector3(27.2, 0.27, 18.2), 15.0)
	d._spawn("pots", Vector3(27.4, 0.27, 21.0), -35.0)
	d._add_box_collider(Vector3(28.5, 0.8, 19.5), Vector3(1.4, 1.6, 1.6))

	# Blue/steel water drums & valve maintenance box
	var drum_mat := StandardMaterial3D.new()
	drum_mat.albedo_color = Color(0.16, 0.36, 0.56)
	drum_mat.roughness = 0.55
	for dz in [16.5, 17.5, 23.0]:
		var drum := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.32
		cm.bottom_radius = 0.32
		cm.height = 0.92
		cm.material = drum_mat
		drum.mesh = cm
		drum.position = Vector3(31.2, 0.73, dz)
		d.add_child(drum)
	d._add_box_collider(Vector3(31.2, 0.7, 17.0), Vector3(0.8, 1.4, 2.0))

	# Subtle water puddle around tap (storytelling: leaking connection / poor drainage)
	var puddle := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.65
	pm.bottom_radius = 1.65
	pm.height = 0.02
	pm.material = d.mats.drain_water_mat
	puddle.mesh = pm
	puddle.position = Vector3(28.3, 0.275, 19.5)
	d.add_child(puddle)

	# Perimeter walls framing Water Supply & East boundary
	d._spawn("compound_gate", Vector3(24.0, 0.27, 25.5), 90.0, Vector3.ONE, PALETTE[2])
	_wall_box(d, Vector3(39.0, 2.2, 10.0), Vector3(1.0, 4.4, 34.0), d.mats.plaster_warm_mat)
	_wall_box(d, Vector3(29.0, 2.2, 27.0), Vector3(20.0, 4.4, 1.0), d.mats.plaster_warm_mat)

static func _build_area_c_municipal_interior(d: Node3D) -> void:
	# Accessible Ground-Floor Wing behind Municipal Porch (X = -12..+12, Z = 44..62)
	var floor_y := 0.27
	_pave_area(d, -12.0, 12.0, 44.0, 62.0, 0.0, true)
	# Ceiling slab so interior feels enclosed & grounded
	_wall_box(d, Vector3(0.0, 4.15, 53.0), Vector3(24.5, 0.35, 18.5), d.mats.concrete_mat, false)

	var wall_mat: StandardMaterial3D = d.mats.get_plaster_for_tint(Color(0.92, 0.90, 0.82))
	# Perimeter walls (leaving central 4.4m doorway open at Z=44.2, X=-2.2..+2.2)
	_wall_box(d, Vector3(-7.2, 2.2, 44.3), Vector3(10.0, 4.0, 0.45), wall_mat)
	_wall_box(d, Vector3(7.2, 2.2, 44.3), Vector3(10.0, 4.0, 0.45), wall_mat)
	_wall_box(d, Vector3(0.0, 2.2, 62.0), Vector3(24.5, 4.0, 0.5), wall_mat)
	_wall_box(d, Vector3(-12.2, 2.2, 53.0), Vector3(0.5, 4.0, 18.0), wall_mat)
	_wall_box(d, Vector3(12.2, 2.2, 53.0), Vector3(0.5, 4.0, 18.0), wall_mat)

	# Interior partitions dividing Reception (Z=44..51), Records Room (X<-4.5, Z>51), Engineer's Office (X>4.5, Z>51)
	_wall_box(d, Vector3(-8.2, 2.2, 51.0), Vector3(7.5, 4.0, 0.35), wall_mat)
	_wall_box(d, Vector3(8.2, 2.2, 51.0), Vector3(7.5, 4.0, 0.35), wall_mat)
	_wall_box(d, Vector3(-4.5, 2.2, 57.5), Vector3(0.35, 4.0, 8.5), wall_mat)
	_wall_box(d, Vector3(4.5, 2.2, 57.5), Vector3(0.35, 4.0, 8.5), wall_mat)

	# Reception Waiting Benches & Counter
	_wall_box(d, Vector3(-3.6, 0.55, 47.5), Vector3(0.7, 0.5, 2.4), d.mats.wood_mat)
	_wall_box(d, Vector3(3.6, 0.55, 47.5), Vector3(0.7, 0.5, 2.4), d.mats.wood_mat)
	_wall_box(d, Vector3(0.0, 0.72, 54.5), Vector3(3.2, 0.9, 0.8), d.mats.wood_mat) # Meeting / Engineer table

	# Records Room: Steel filing cabinets & stacked archival files
	var cab_mat := StandardMaterial3D.new()
	cab_mat.albedo_color = Color(0.38, 0.42, 0.40)
	cab_mat.metallic = 0.45
	cab_mat.roughness = 0.5
	for cz in [53.0, 55.5, 58.0]:
		_wall_box(d, Vector3(-10.8, 1.35, cz), Vector3(0.75, 2.1, 1.4), cab_mat)
	_wall_box(d, Vector3(-7.5, 0.68, 56.0), Vector3(1.5, 0.78, 0.85), d.mats.wood_mat)

	# Chief Engineer's Office: Desk + Municipal Map on wall
	_wall_box(d, Vector3(8.5, 0.68, 56.5), Vector3(1.6, 0.78, 0.9), d.mats.wood_mat)
	if ResourceLoader.exists("res://assets/phase4/ward04_map.png"):
		d._mount_sign(load("res://assets/phase4/ward04_map.png"), Vector3(0.0, 2.45, 61.65), Vector3(0, 180, 0), Vector2(2.8, 2.1))

	# Wooden chair rails, framed wayfinding and a service counter give the hall depth.
	for x in [-1.1, 0.0, 1.1]:
		for z in [53.5, 55.55]:
			_wall_box(d, Vector3(x,.47,z), Vector3(.39,.08,.36), d.mats.wood_mat, false)
			for leg_x in [-.14,.14]:
				for leg_z in [-.13,.13]:
					_wall_box(d, Vector3(x+leg_x,.36,z+leg_z), Vector3(.045,.24,.045), d.mats.wood_mat, false)
			_wall_box(d, Vector3(x,.68,z+signf(z-54.5)*.16), Vector3(.35,.35,.052), d.mats.wood_mat, false)
	_wall_box(d, Vector3(-5.4,.81,47.5), Vector3(2.1,1.08,.53), d.mats.wood_mat)
	_wall_box(d, Vector3(-5.4,1.37,47.5), Vector3(2.28,.07,.62), d.mats.concrete_mat, false)
	for x in [-8.0, 8.0]:
		_wall_box(d, Vector3(x,1.12,44.05), Vector3(6.8,.15,.10), d.mats.wood_mat, false)
		_wall_box(d, Vector3(x,2.78,44.05), Vector3(2.5,.48,.10), d.mats.wood_mat, false)
		# Brass name lettering on the porch side, above the doorway wings.
		var room_label := Label3D.new()
		room_label.text = "RECORDS & REGISTRY" if x < 0.0 else "WARD ENGINEERING"
		room_label.font_size = 40
		room_label.pixel_size = .005
		room_label.outline_size = 0
		room_label.modulate = Color(.79,.69,.47)
		room_label.rotation_degrees.y = 180
		room_label.position = Vector3(x,2.78,43.98)
		d.add_child(room_label)

	# Warm interior lighting
	for lp in [Vector3(0.0, 3.6, 48.0), Vector3(-8.0, 3.6, 56.0), Vector3(8.0, 3.6, 56.0), Vector3(0.0, 3.6, 56.0)]:
		var l := OmniLight3D.new()
		l.position = lp
		l.light_color = Color(1.0, 0.90, 0.72)
		l.light_energy = 1.35
		l.omni_range = 8.5
		d.add_child(l)

static func _build_area_d_infrastructure(d: Node3D) -> void:
	# Expanded Infrastructure & Culvert Yard (X = -38..-12, Z = 10..32)
	_pave_area(d, -38.0, -12.0, 10.0, 32.0, 0.0, true)

	# Continuous open concrete drainage trench tracing flow westward from Old Market
	var trench_mesh := BoxMesh.new()
	trench_mesh.size = Vector3(24.0, 0.05, 0.65)
	trench_mesh.material = d.mats.drain_water_mat
	var trench := MeshInstance3D.new()
	trench.mesh = trench_mesh
	trench.position = Vector3(-22.0, 0.14, 12.0)
	d.add_child(trench)

	# Stacked 300mm vs 450mm concrete culvert pipes & rings
	var pipe_mat := StandardMaterial3D.new()
	pipe_mat.albedo_color = Color(0.55, 0.53, 0.49)
	pipe_mat.roughness = 0.90
	for px in [-20.0, -24.0, -28.0]:
		var p := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.225 # 450mm diameter
		cm.bottom_radius = 0.225
		cm.height = 2.2
		cm.material = pipe_mat
		p.mesh = cm
		p.position = Vector3(px, 0.50, 24.5)
		p.rotation_degrees.z = 90.0
		d.add_child(p)
	d._add_box_collider(Vector3(-24.0, 0.6, 24.5), Vector3(9.5, 1.0, 1.2))

	# Worker shelter & brick/sand storage
	_wall_box(d, Vector3(-32.0, 1.4, 26.5), Vector3(4.5, 2.4, 3.2), d.mats.brick_mat)
	d._spawn("handcart", Vector3(-18.5, 0.27, 17.5), 40.0)
	d._spawn("sacks", Vector3(-16.0, 0.27, 27.0), -20.0)
	d._spawn("awning", Vector3(-32.0, 0.27, 23.0), 90.0)

	# Perimeter fence & North boundary
	_wall_box(d, Vector3(-39.0, 2.0, 21.0), Vector3(1.0, 4.0, 24.0), d.mats.plaster_terracotta_mat)
	_wall_box(d, Vector3(-25.0, 2.0, 33.0), Vector3(28.0, 4.0, 1.0), d.mats.plaster_terracotta_mat)

static func _build_area_e_side_street_and_shops(d: Node3D) -> void:
	# South-West Alley (Z = -32..-27.5, X = -36..-6.5) + Karigar Galli N-S Street (X = -36..-20, Z = -32..10)
	_pave_area(d, -36.0, -6.5, -32.0, -27.5, 0.0, true)
	_pave_area(d, -36.0, -20.0, -27.5, 10.0, 0.0, true)

	# Accessible Bicycle & Scooter Workshop (X = -20..-14, Z = -25..-17)
	_pave_area(d, -20.0, -14.0, -25.0, -17.0, 0.0, true)
	d._spawn("awning", Vector3(-19.5, 0.27, -21.0), 0.0)
	d._spawn("bicycle", Vector3(-16.8, 0.27, -22.5), 25.0)
	d._spawn("scooter", Vector3(-16.5, 0.27, -19.2), -15.0)
	_wall_box(d, Vector3(-15.0, 0.72, -21.0), Vector3(0.8, 0.9, 3.2), d.mats.wood_mat) # Workbench
	_wall_box(d, Vector3(-13.8, 2.2, -21.0), Vector3(0.5, 4.4, 8.5), d.mats.brick_mat)

	# Neem Chowk & Community Gathering Space (X = -27..-21, Z = -10..-2)
	d._spawn("shrine", Vector3(-24.0, 0.27, -6.0), 90.0, Vector3.ONE, PALETTE[1])
	d._add_box_collider(Vector3(-24.0, 2.0, -6.0), Vector3(3.6, 4.0, 3.6))
	d._spawn("charpoy", Vector3(-29.0, 0.27, -6.0), 0.0)
	d._spawn("pots", Vector3(-26.5, 0.27, -3.5), 0.0)
	d._spawn("plants", Vector3(-21.5, 0.27, -8.5), 0.0)

	# West Perimeter Buildings & Boundary
	for bz in [-26.0, -18.0, -10.0, -2.0, 6.0]:
		d._spawn("shop_shutter", Vector3(-37.5, 0.25, bz), 0.0, Vector3.ONE, PALETTE[2])
		d._spawn("balcony", Vector3(-37.5, 4.15, bz), 0.0, Vector3.ONE, PALETTE[2])
	d._add_box_collider(Vector3(-38.0, 4.0, -10.0), Vector3(3.8, 8.0, 42.0))
	_wall_box(d, Vector3(-28.0, 2.0, -33.5), Vector3(18.0, 4.0, 1.0), d.mats.plaster_warm_mat)

static func _build_expansion_markers(d: Node3D) -> void:
	var markers_root := d.get_node_or_null("MissionMarkers")
	if not markers_root:
		return
	var new_markers := [
		{"name": "ShantiNagarResidential", "pos": Vector3(28.0, 0.30, -20.0), "cat": "side_mission", "label": "Shanti Nagar Courtyard"},
		{"name": "PublicWaterSupply", "pos": Vector3(28.5, 0.30, 18.0), "cat": "side_mission", "label": "Jal Kendra Water Supply"},
		{"name": "MunicipalInterior", "pos": Vector3(0.0, 0.30, 52.0), "cat": "interior", "label": "Municipal Records & Offices"},
		{"name": "InfrastructureYard", "pos": Vector3(-24.0, 0.30, 20.0), "cat": "infrastructure", "label": "West Culvert Yard"},
		{"name": "KarigarGalliWorkshop", "pos": Vector3(-17.5, 0.30, -21.0), "cat": "interior", "label": "Cycle & Scooter Workshop"},
		{"name": "NeemChowk", "pos": Vector3(-24.0, 0.30, -2.0), "cat": "side_mission", "label": "Neem Chowk Gathering"},
	]
	for m in new_markers:
		var mk := Marker3D.new()
		mk.name = m["name"]
		mk.position = m["pos"]
		mk.set_meta("category", m["cat"])
		mk.set_meta("display_name", m["label"])
		mk.add_to_group("mission_markers")
		markers_root.add_child(mk)

static func _apply_visibility_culling(d: Node3D) -> void:
	# Apply lightweight visibility ranges to small street clutter to preserve FPS in expanded world
	for mi in d.find_children("*", "MeshInstance3D", true, false):
		var mesh_inst := mi as MeshInstance3D
		if not mesh_inst:
			continue
		var p_name := String(mesh_inst.get_parent().name).to_lower() if mesh_inst.get_parent() else ""
		if "stool" in p_name or "pot" in p_name or "crate" in p_name or "plant" in p_name or "sack" in p_name:
			mesh_inst.visibility_range_end = 70.0
			mesh_inst.visibility_range_end_margin = 8.0
