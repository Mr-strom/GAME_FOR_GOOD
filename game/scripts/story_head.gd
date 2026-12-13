extends RefCounted
## Original visual heads on the existing UAL1 skeleton. Collision stays on the parent NPC.

const HEADS := {
	"fatima_sheikh": "res://assets/frontend_overhaul/fatima.glb",
	"bhalerao": "res://assets/frontend_overhaul/bhalerao.glb",
	"chief_engineer_nair": "res://assets/frontend_overhaul/nair.glb",
	"arjun_rane": "res://assets/frontend_overhaul/arjun.glb",
}

static var _body_without_head: ArrayMesh

static func attach(model: Node3D, npc_id: String) -> Node3D:
	if not HEADS.has(npc_id):
		return null
	var skeleton := model.find_child("Skeleton3D", true, false) as Skeleton3D
	var body := model.find_child("Mannequin", true, false) as MeshInstance3D
	var scene := load(HEADS[npc_id]) as PackedScene
	if not skeleton or not body or not scene:
		return null
	var head_idx := skeleton.find_bone("Head")
	if head_idx < 0:
		return null
	if not _body_without_head:
		_body_without_head = _trim_head(body.mesh, body.skin, head_idx)
	if not _body_without_head:
		return null
	var materials: Array[Material] = []
	for surface in range(body.get_surface_override_material_count()):
		materials.append(body.get_surface_override_material(surface))
	body.mesh = _body_without_head
	for surface in range(materials.size()):
		body.set_surface_override_material(surface, materials[surface])

	var mount := BoneAttachment3D.new()
	mount.bone_idx = head_idx
	skeleton.add_child(mount)
	var head := scene.instantiate() as Node3D
	head.name = "StoryFace"
	mount.add_child(head)
	return head

static func _trim_head(mesh: Mesh, skin: Skin, head_idx: int) -> ArrayMesh:
	var head_bind := -1
	for bind in range(skin.get_bind_count()):
		if skin.get_bind_name(bind) == &"Head" or skin.get_bind_bone(bind) == head_idx:
			head_bind = bind
			break
	if head_bind < 0:
		return null
	# The original UAL1 rig has separate head geometry above the collar.
	# Keep the vertex layout, weights and skin binds; omit only head triangles.
	var result := ArrayMesh.new()
	for surface in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var binds_per_vertex := bones.size() / vertices.size()
		var is_head := PackedByteArray()
		is_head.resize(vertices.size())
		for vertex in range(vertices.size()):
			var weight := 0.0
			for j in range(binds_per_vertex):
				var n: int = vertex * binds_per_vertex + j
				if bones[n] == head_bind:
					weight += weights[n]
			var point: Vector3 = vertices[vertex]
			is_head[vertex] = 1 if weight > 0.40 and point.y > 1.53 else 0
		var kept := PackedInt32Array()
		for i in range(0, indices.size(), 3):
			if is_head[indices[i]] + is_head[indices[i + 1]] + is_head[indices[i + 2]] >= 2:
				continue
			kept.append(indices[i])
			kept.append(indices[i + 1])
			kept.append(indices[i + 2])
		arrays[Mesh.ARRAY_INDEX] = kept
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		result.surface_set_material(surface, mesh.surface_get_material(surface))
	return result
