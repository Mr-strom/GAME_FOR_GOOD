extends RefCounted

## A lightweight continuous garment over the original story rig.
## Ring weights refer to the UAL1 pelvis / spine bindings and share that skin.
static var _mesh: ArrayMesh

static func add_to(model: Node3D, color: Color, long_hem: bool) -> void:
	var body := model.find_child("Mannequin", true, false) as MeshInstance3D
	if not body:
		return
	var shirt := MeshInstance3D.new()
	shirt.name = "WovenOuterLayer"
	shirt.mesh = _build() if long_hem else _standard_mesh()
	shirt.skin = body.skin
	shirt.skeleton = body.skeleton
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = color
	cloth.vertex_color_use_as_albedo = true
	cloth.roughness = .95
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	shirt.material_override = cloth
	body.get_parent().add_child(shirt)

static func _standard_mesh() -> ArrayMesh:
	if not _mesh:
		_mesh = _build(false)
	return _mesh

static func _build(long_hem := true) -> ArrayMesh:
	var rings := [
		Vector4(.94 if long_hem else 1.03,.162,.144,0.0),
		Vector4(1.08,.161,.144,0.0),
		Vector4(1.16,.158,.133,0.0),
		Vector4(1.25,.186,.148,0.0),
		Vector4(1.36,.191,.172,-.013),
		Vector4(1.44,.175,.167,-.019),
		Vector4(1.51,.084,.116,-.012),
		Vector4(1.535,.069,.092,-.012),
	]
	var bind_ids := [1, 2, 2, 3, 4, 4, 4, 5]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(rings.size() - 1):
		for j in range(32):
			_vertex(tool, rings[i], bind_ids[i], j)
			_vertex(tool, rings[i+1], bind_ids[i+1], j)
			_vertex(tool, rings[i+1], bind_ids[i+1], j+1)
			_vertex(tool, rings[i], bind_ids[i], j)
			_vertex(tool, rings[i+1], bind_ids[i+1], j+1)
			_vertex(tool, rings[i], bind_ids[i], j+1)
	tool.index()
	tool.generate_normals()
	return tool.commit()

static func _vertex(tool: SurfaceTool, ring: Vector4, bind: int, segment: int) -> void:
	var a := TAU * float(segment) / 32.0
	var fold := 1.0 + .026 * sin(9.0 * a + ring.x * 13.0)
	var shade := .91 + .09 * sin(8.0 * a + 1.25) * sin(9.0 * ring.x)
	if segment % 32 == 0:
		shade *= .78
	tool.set_color(Color(shade,shade,shade))
	tool.set_bones(PackedInt32Array([bind, 0, 0, 0]))
	tool.set_weights(PackedFloat32Array([1, 0, 0, 0]))
	tool.add_vertex(Vector3(sin(a) * ring.y * fold, ring.x, cos(a) * ring.z * fold + ring.w))
