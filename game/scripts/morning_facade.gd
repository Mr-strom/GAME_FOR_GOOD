extends RefCounted

## A single neighbouring facade seen through the window, never a playable city.
static func add_to(room: Node3D) -> void:
	var backdrop := Node3D.new()
	backdrop.name = "NeighbouringFacade1996"
	room.add_child(backdrop)
	var plaster := StandardMaterial3D.new()
	plaster.albedo_color = Color(.57,.52,.40)
	plaster.albedo_texture = preload("res://assets/phase1d/plaster_albedo.jpg")
	plaster.normal_enabled = true
	plaster.normal_texture = preload("res://assets/phase1d/plaster_normal.png")
	plaster.normal_scale = .2
	plaster.roughness = .92
	plaster.uv1_triplanar = true
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(.32,.34,.29)
	trim.roughness = .83
	var shade := StandardMaterial3D.new()
	shade.albedo_color = Color(.09,.12,.11)
	shade.roughness = .65
	_box(backdrop,Vector3(0,2.1,-7.6),Vector3(8,6,.24),plaster)
	for y in [-.6,1.65,3.9]:
		_box(backdrop,Vector3(0,y-.7,-7.36),Vector3(8,.12,.28),trim)
		for x in [-2.8,-.5,1.8]:
			_box(backdrop,Vector3(x,y,-7.43),Vector3(1.15,1.25,.12),shade)
			for side in [-1,1]:
				_box(backdrop,Vector3(x+side*.60,y,-7.30),Vector3(.09,1.4,.18),trim)
			for dy in [-.68,.68]:
				_box(backdrop,Vector3(x,y+dy,-7.3),Vector3(1.29,.10,.23),trim)
			for bar in [-.42,-.21,0,.21,.42]:
				_box(backdrop,Vector3(x+bar,y,-7.19),Vector3(.018,1.26,.02),trim)
			_box(backdrop,Vector3(x,y+.79,-7.05),Vector3(1.55,.10,.86),plaster)
			_box(backdrop,Vector3(x,y-.62,-7.03),Vector3(1.55,.12,.84),plaster)
	_box(backdrop,Vector3(3.1,2,-7.24),Vector3(.07,5.8,.07),trim)
	var sun := OmniLight3D.new()
	sun.position = Vector3(-3,5,-4.5)
	sun.light_color = Color(1,.90,.72)
	sun.light_energy = 2.0
	sun.omni_range = 10
	sun.shadow_enabled = true
	backdrop.add_child(sun)

static func _box(parent: Node3D, point: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh.material = material
	var object := MeshInstance3D.new()
	object.mesh = mesh
	object.position = point
	parent.add_child(object)

