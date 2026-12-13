extends RefCounted
## Continuous tailored surfaces weighted to the existing UAL1 bind positions.
## Does not replace the character root, hands' articulation, Skeleton or AnimationPlayer.

static var _bodies: Dictionary

static func cover(model: Node3D, npc_id: String, fabric: Color) -> void:
	var original := model.find_child("Mannequin", true, false) as MeshInstance3D
	if not original:
		return
	var long_sleeve := npc_id != "bhalerao"
	var tunic := npc_id == "fatima_sheikh"
	var key := [long_sleeve, tunic]
	if not _bodies.has(key):
		_bodies[key] = _build(long_sleeve, tunic)
	var colors := [
		fabric.darkened(.12),
		Color(.117,.131,.123) if not tunic else Color(.36,.29,.20),
		Color(.334,.161,.083) if npc_id == "bhalerao" else Color(.37,.197,.11),
		Color(.087,.073,.056),
	]
	var avatar := MeshInstance3D.new()
	avatar.name = "TailoredBody"
	avatar.mesh = _bodies[key]
	avatar.skin = original.skin
	avatar.skeleton = original.skeleton
	avatar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	original.get_parent().add_child(avatar)
	for surface in range(colors.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[surface]
		material.vertex_color_use_as_albedo = true
		material.roughness = .90 if surface < 2 else .72
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		avatar.set_surface_override_material(surface, material)
	original.hide()

static func _build(long_sleeve: bool, tunic: bool) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := [
		_ring(0, .80 if tunic else .96, -.023, .188, .116, 1, 1, .0),
		_ring(0, .97, -.016, .166,.115,1,2,.18),
		_ring(0, 1.10, -.012, .158,.110,2,3,.18),
		_ring(0, 1.23, -.027, .167,.125,3,4,.25),
		_ring(0, 1.34, -.040, .195,.120,4,4,.0),
		_ring(0, 1.44, -.044, .199,.102,4,4,.0),
		_ring(0, 1.49, -.019, .112,.076,4,5,.40),
		_ring(0, 1.52, -.013, .052,.055,5,5,.0),
	]
	_tube(tool, body, false, 1.0, 28)
	for sign in [1, -1]:
		var upper := 8 if sign == 1 else 32
		var fore := upper + 1
		var hand := upper + 2
		var end := .737 if long_sleeve else .347
		var sleeve := [
			_ring(.155,1.442,-.063,.076,.075,4,upper,.45),
			_ring(.229,1.442,-.062,.070,.073,upper,upper,.0),
			_ring(.300,1.441,-.063,.060,.061,upper,upper,.0),
		]
		if long_sleeve:
			sleeve.append(_ring(.408,1.440,-.068,.052,.052,upper,fore,.17))
			sleeve.append(_ring(.466,1.440,-.070,.051,.049,upper,fore,.50))
			sleeve.append(_ring(.548,1.440,-.069,.051,.043,fore,fore,.0))
			sleeve.append(_ring(.685,1.440,-.066,.034,.032,fore,hand,.14))
		sleeve.append(_ring(end,1.440,-.065,.031 if long_sleeve else .055,.034 if long_sleeve else .056,fore if long_sleeve else upper,hand,.22 if long_sleeve else 0.0))
		_tube(tool,sleeve,true,float(sign),18)
	_commit(tool,mesh)

	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sign in [1,-1]:
		var thigh := 55 if sign == 1 else 60
		var calf := thigh + 1
		var foot := thigh + 2
		var leg := [
			_ring(.095,.99,-.012,.086,.092,1,thigh,.21),
			_ring(.093,.878,.005,.091,.093,1,thigh,.73),
			_ring(.091,.73,.006,.074,.075,thigh,thigh,.0),
			_ring(.089,.58,.002,.061,.060,thigh,calf,.24),
			_ring(.089,.528,-.002,.061,.063,thigh,calf,.55),
			_ring(.090,.431,-.008,.056,.060,calf,calf,.0),
			_ring(.089,.27,-.015,.047,.050,calf,calf,.0),
			_ring(.089,.137,-.027,.039,.044,calf,foot,.23),
			_ring(.089,.106,-.032,.040,.042,calf,foot,.31),
		]
		_tube(tool,leg,false,float(sign),22)
	_commit(tool,mesh)

	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sign in [1,-1]:
		var upper := 8 if sign == 1 else 32
		var fore := upper+1
		var hand := upper+2
		if not long_sleeve:
			_tube(tool, [
				_ring(.324,1.440,-.065,.052,.054,upper,upper,.0),
				_ring(.423,1.441,-.068,.043,.046,upper,fore,.17),
				_ring(.466,1.441,-.069,.039,.041,upper,fore,.50),
				_ring(.533,1.441,-.068,.040,.037,fore,fore,.0),
				_ring(.655,1.441,-.065,.028,.030,fore,hand,.10),
				_ring(.745,1.441,-.065,.025,.027,fore,hand,.45),
			],true,float(sign),18)
		_tube(tool, [
			_ring(.710,1.441,-.065,.024,.023,fore,hand,.51),
			_ring(.761,1.441,-.067,.025,.038,hand,hand,0),
			_ring(.811,1.441,-.070,.027,.046,hand,hand,0),
			_ring(.857,1.440,-.069,.018,.042,hand,hand,0),
			_ring(.870,1.440,-.069,.004,.028,hand,hand,0),
		],true,float(sign),16)
		for finger in [[hand+1,.857,-.035,.940],[hand+5,.860,-.061,.947],[hand+13,.857,-.083,.938],[hand+9,.847,-.107,.922]]:
			var bone: int = finger[0]
			var first: float = finger[1]
			var z: float = finger[2]
			var last: float = finger[3]
			var middle := lerpf(first,last,.52)
			_tube(tool, [
				_ring(first-.011,1.44,z,.012,.012,hand,bone,.46),
				_ring(first+.012,1.44,z,.012,.012,bone,bone,0),
				_ring(middle,1.439,z,.010,.010,bone,bone+1,.52),
				_ring(last-.009,1.437,z,.009,.008,bone+2,bone+2,0),
				_ring(last,1.437,z,.003,.003,bone+2,bone+2,0),
			],true,float(sign),9)
		_tube(tool, [
			_ring(.766,1.419,-.034,.018,.017,hand,hand+17,.4),
			_ring(.801,1.401,-.015,.014,.014,hand+17,hand+18,.54),
			_ring(.835,1.380,.005,.011,.011,hand+19,hand+19,0),
			_ring(.849,1.375,.010,.004,.004,hand+19,hand+19,0),
		],true,float(sign),11)
	_commit(tool,mesh)

	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sign in [1,-1]:
		var foot := 57 if sign == 1 else 62
		var shoe := [
			_ring(.089,.016,.035,.057,.132,foot,foot+1,.22),
			_ring(.089,.039,.034,.061,.136,foot,foot+1,.22),
			_ring(.089,.071,.030,.058,.123,foot,foot+1,.25),
			_ring(.089,.096,.004,.050,.080,foot,foot,.0),
			_ring(.089,.128,-.032,.038,.040,foot,foot,.0),
		]
		_tube(tool,shoe,false,float(sign),20)
	_commit(tool,mesh)
	return mesh

static func _ring(x: float,y: float,z: float,a: float,b: float,first: int,second: int,mix_value: float) -> Array:
	return [Vector3(x,y,z),Vector2(a,b),first,second,mix_value]

static func _tube(tool: SurfaceTool, rings: Array, arm_axis: bool, sign: float, steps: int) -> void:
	for id in range(rings.size()-1):
		for s in range(steps):
			var corners := [[id,s],[id+1,s],[id+1,s+1],[id,s],[id+1,s+1],[id,s+1]]
			# Mirroring reverses winding. Sleeves use a different longitudinal axis.
			if (sign < 0.0) != arm_axis:
				corners = [corners[0], corners[2], corners[1], corners[3], corners[5], corners[4]]
			for pair in corners:
				var ring: Array = rings[pair[0]]
				var a := TAU * float(pair[1]) / steps
				var origin: Vector3 = ring[0]
				var radius: Vector2 = ring[1]
				var shade := .95 + .045 * sin(a*7.0 + origin.y*12.0)
				var offset: Vector3 = Vector3(0,sin(a)*radius.x,cos(a)*radius.y) if arm_axis else Vector3(sin(a)*radius.x,0,cos(a)*radius.y)
				var position := origin + offset * shade
				position.x *= sign
				tool.set_color(Color(shade,shade,shade))
				tool.set_bones(PackedInt32Array([ring[2],ring[3],0,0]))
				tool.set_weights(PackedFloat32Array([1.0-ring[4],ring[4],0.0,0.0]))
				tool.add_vertex(position)

static func _commit(tool: SurfaceTool, mesh: ArrayMesh) -> void:
	tool.index()
	tool.generate_normals()
	tool.commit(mesh)
