extends Node3D

## Lightweight environmental animations for Old Market:
## tea stall steam, rotating ceiling fans, bunting breeze, tree sway, water ripple, and distant birds.

var _time := 0.0
var _fans: Array[Node3D] = []
var _buntings: Array[Node3D] = []
var _trees: Array[Node3D] = []
var _birds: Array[Node3D] = []
var _drain_mat: StandardMaterial3D = null

func setup_animations(district: Node3D, drain_water_mat: StandardMaterial3D) -> void:
	_drain_mat = drain_water_mat
	_add_tea_steam(district)
	_add_shop_fans(district)
	_add_trees(district)
	_add_birds(district)
	for child in district.get_children():
		if "bunting" in String(child.name).to_lower():
			_buntings.append(child)

func _add_tea_steam(district: Node3D) -> void:
	var particles := CPUParticles3D.new()
	particles.name = "TeaStallSteam"
	particles.position = Vector3(6.35, 1.55, -25.8)
	particles.amount = 14
	particles.lifetime = 2.2
	particles.randomness = 0.35
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.12
	particles.direction = Vector3(0.05, 1.0, 0.0)
	particles.spread = 16.0
	particles.gravity = Vector3(0.08, 0.12, 0.0)
	particles.initial_velocity_min = 0.25
	particles.initial_velocity_max = 0.45
	particles.scale_amount_min = 0.12
	particles.scale_amount_max = 0.34
	var mesh := SphereMesh.new()
	mesh.radius = 0.18
	mesh.height = 0.36
	mesh.radial_segments = 6
	mesh.rings = 4
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.95, 0.94, 0.90, 0.18)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	particles.mesh = mesh
	district.add_child(particles)

func _add_shop_fans(district: Node3D) -> void:
	var fan_mat := StandardMaterial3D.new()
	fan_mat.albedo_color = Color(0.28, 0.24, 0.20)
	fan_mat.metallic = 0.4
	fan_mat.roughness = 0.5
	for pos in [Vector3(-7.4, 3.1, -22.0), Vector3(-7.4, 3.1, -18.0), Vector3(7.4, 3.1, -18.0), Vector3(0.0, 3.2, 42.4)]:
		var fan := Node3D.new()
		fan.position = pos
		var hub := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.07
		hm.bottom_radius = 0.07
		hm.height = 0.24
		hm.material = fan_mat
		hub.mesh = hm
		fan.add_child(hub)
		for a in range(3):
			var blade := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.55, 0.015, 0.09)
			bm.material = fan_mat
			blade.mesh = bm
			blade.rotation_degrees.y = float(a) * 120.0
			blade.position = Vector3(cos(deg_to_rad(float(a) * 120.0)) * 0.30, -0.08, -sin(deg_to_rad(float(a) * 120.0)) * 0.30)
			fan.add_child(blade)
		district.add_child(fan)
		_fans.append(fan)

func _add_trees(district: Node3D) -> void:
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.30, 0.22, 0.15)
	trunk_mat.roughness = 0.92
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.22, 0.38, 0.18)
	leaf_mat.roughness = 0.85

	var positions := [
		Vector3(-6.2, 0.27, -42.5),
		Vector3(12.2, 0.27, 13.8),
		Vector3(-7.6, 0.27, 34.5),
		Vector3(7.6, 0.27, 34.5),
	]
	for p in positions:
		var tree := Node3D.new()
		tree.position = p
		var trunk := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.16
		tm.bottom_radius = 0.24
		tm.height = 3.2
		tm.material = trunk_mat
		trunk.mesh = tm
		trunk.position = Vector3(0.0, 1.6, 0.0)
		tree.add_child(trunk)

		var canopy := Node3D.new()
		canopy.position = Vector3(0.0, 3.4, 0.0)
		for off in [Vector3.ZERO, Vector3(0.7, -0.3, 0.4), Vector3(-0.6, -0.2, -0.5), Vector3(0.2, 0.5, -0.3)]:
			var puff := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 1.25
			sm.height = 1.7
			sm.radial_segments = 10
			sm.rings = 6
			sm.material = leaf_mat
			puff.mesh = sm
			puff.position = off
			canopy.add_child(puff)
		tree.add_child(canopy)
		district.add_child(tree)
		_trees.append(canopy)

func _add_birds(district: Node3D) -> void:
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.14, 0.14, 0.16)
	bmat.roughness = 0.9
	for i in range(5):
		var bird := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.45, 0.04, 0.12)
		bm.material = bmat
		bird.mesh = bm
		bird.set_meta("phase", float(i) * 1.25)
		bird.set_meta("radius", 12.0 + float(i) * 2.5)
		bird.set_meta("height", 15.5 + float(i) * 1.1)
		district.add_child(bird)
		_birds.append(bird)

func _process(delta: float) -> void:
	_time += delta
	for fan in _fans:
		fan.rotation.y += delta * 3.8
	for i in range(_buntings.size()):
		_buntings[i].rotation.x = sin(_time * 1.8 + float(i)) * 0.04
	for i in range(_trees.size()):
		_trees[i].rotation.z = sin(_time * 1.1 + float(i) * 0.9) * 0.025
	for bird in _birds:
		var ph := float(bird.get_meta("phase")) + _time * 0.35
		var r := float(bird.get_meta("radius"))
		var h := float(bird.get_meta("height"))
		bird.position = Vector3(cos(ph) * r, h + sin(_time * 1.6 + ph) * 0.4, 8.0 + sin(ph) * r * 1.5)
		bird.rotation.y = -ph
	if _drain_mat:
		_drain_mat.uv1_offset.z = fmod(_time * 0.15, 1.0)
