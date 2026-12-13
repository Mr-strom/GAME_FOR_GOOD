extends Node3D

const BODY_COLORS := [Color(0.18, 0.27, 0.25), Color(0.21, 0.31, 0.19), Color(0.28, 0.23, 0.16)]

## Lightweight Phase 2B traffic loop for Old Market.
## Drives enclosed autorickshaws (with seated drivers) along the Indian left-hand lanes,
## with smooth turns, obstacle yielding, and positional 2-stroke engine audio.

const RICKSHAW_GLB := preload("res://assets/old_market/models/auto_rickshaw.glb")
const DRIVER_GLB := preload("res://assets/characters/UAL1_Standard.glb")
const ENGINE_WAV := preload("res://assets/old_market/audio/rickshaw_engine.wav")

var _vehicles: Array[Dictionary] = []
var _player: Node3D = null

func setup_traffic(player_node: Node3D) -> void:
	_player = player_node
	# Left-hand Indian traffic: Northbound (+Z) on West lane (X = -1.65), Southbound (-Z) on East lane (X = +1.65)
	var loop := PackedVector3Array([
		Vector3(-1.65, 0.13, -38.0),
		Vector3(-1.65, 0.13, 30.0),
		Vector3(0.0,   0.13, 33.0),
		Vector3(1.65,  0.13, 30.0),
		Vector3(1.65,  0.13, -38.0),
		Vector3(0.0,   0.13, -41.0),
	])
	var specs := [
		{"idx": 0, "pos": Vector3(-1.65, 0.13, -24.0), "speed": 4.2, "tint": Color(0.18, 0.52, 0.48)},
		{"idx": 1, "pos": Vector3(-1.65, 0.13, 8.0),   "speed": 3.8, "tint": Color(0.22, 0.44, 0.28)},
		{"idx": 4, "pos": Vector3(1.65,  0.13, 14.0),  "speed": 4.0, "tint": Color(0.72, 0.56, 0.16)},
	]
	for i in range(specs.size()):
		_spawn_rickshaw(i, specs[i], loop)

func _spawn_rickshaw(idx: int, spec: Dictionary, loop: PackedVector3Array) -> void:
	var root := Node3D.new()
	root.name = "TrafficRickshaw_%d" % idx
	root.position = spec["pos"]

	var body := RICKSHAW_GLB.instantiate() as Node3D
	# The source single front wheel is at +Z, matching forward motion.
	root.add_child(body)
	_dress_body(body, BODY_COLORS[idx])

	# Seated driver inside the cab
	var driver := DRIVER_GLB.instantiate() as Node3D
	driver.position = Vector3(0.0, 0.38, 0.26)
	driver.scale = Vector3.ONE * 0.85
	var ap := driver.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap and ap.has_animation("Driving"):
		var anim := ap.get_animation("Driving")
		if anim:
			anim.loop_mode = Animation.LOOP_LINEAR
		ap.play("Driving")
	var ico := driver.find_child("Icosphere", true, false) as Node3D
	if ico:
		ico.hide()
	root.add_child(driver)

	# Positional 2-stroke engine audio
	var sfx := AudioStreamPlayer3D.new()
	sfx.stream = ENGINE_WAV
	sfx.volume_db = -14.0
	sfx.max_distance = 26.0
	sfx.unit_size = 3.5
	sfx.autoplay = true
	root.add_child(sfx)

	add_child(root)
	var wheels: Array[Node3D] = []
	for ch in body.find_children("*", "MeshInstance3D", true, false):
		if "wheel" in String(ch.name).to_lower():
			wheels.append(ch)

	_vehicles.append({
		"node": root,
		"loop": loop,
		"wp": spec["idx"],
		"max_speed": float(spec["speed"]),
		"speed": float(spec["speed"]),
		"wheels": wheels,
	})

func _dress_body(body: Node3D, paint: Color) -> void:
	for mesh in body.find_children("*", "MeshInstance3D", true, false):
		var source := mesh.mesh.surface_get_material(0) as StandardMaterial3D
		if not source:
			continue
		var material := source.duplicate() as StandardMaterial3D
		match source.resource_name.to_lower():
			"teal":
				material.albedo_color = paint
				material.roughness = 0.44
				material.metallic = 0.28
			"saffron":
				material.albedo_color = Color(0.72, 0.55, 0.18)
				material.roughness = 0.88
			"steel":
				material.albedo_color = Color(0.30, 0.32, 0.30)
				material.metallic = 0.54
				material.roughness = 0.54
		mesh.set_surface_override_material(0, material)
	_marker_light(body, Vector3(0.03, 0.83, 0.98), Vector3(.18,.12,.045), Color(.78,.72,.58))
	for x in [-0.44, 0.44]:
		_marker_light(body, Vector3(x, .67, -.99), Vector3(.12,.08,.04), Color(.46,.053,.034))

func _marker_light(parent: Node3D, location: Vector3, size: Vector3, color: Color) -> void:
	var marker := MeshInstance3D.new()
	var lens := BoxMesh.new()
	lens.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .27
	lens.material = material
	marker.mesh = lens
	marker.position = location
	parent.add_child(marker)

func _physics_process(delta: float) -> void:
	for v in _vehicles:
		var node: Node3D = v["node"]
		var loop: PackedVector3Array = v["loop"]
		var wp: int = v["wp"]
		var target := loop[wp]
		var to := target - node.position
		to.y = 0.0
		if to.length() < 1.2:
			wp = (wp + 1) % loop.size()
			v["wp"] = wp
			target = loop[wp]
			to = target - node.position
			to.y = 0.0

		var desired := float(v["max_speed"])
		var fwd := node.global_basis.z.normalized()
		# Yield for player or another vehicle ahead
		if _player and is_instance_valid(_player):
			var to_p := _player.global_position - node.position
			to_p.y = 0.0
			if to_p.length() < 4.5 and fwd.dot(to_p.normalized()) > 0.65:
				desired = 0.0
		for other in _vehicles:
			if other == v:
				continue
			var onode: Node3D = other["node"]
			var to_o := onode.position - node.position
			to_o.y = 0.0
			if to_o.length() < 5.5 and fwd.dot(to_o.normalized()) > 0.7:
				desired = 0.0

		v["speed"] = move_toward(float(v["speed"]), desired, 4.5 * delta)
		var spd: float = v["speed"]
		if spd > 0.05 and to.length_squared() > 0.01:
			var dir := to.normalized()
			node.position += dir * spd * delta
			node.rotation.y = lerp_angle(node.rotation.y, atan2(dir.x, dir.z), 4.5 * delta)
			for w: Node3D in v["wheels"]:
				w.rotation.x += spd * delta * 3.33
