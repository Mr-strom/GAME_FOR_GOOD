extends Camera3D
signal stood_up
const EYES = preload("res://assets/phase1d/eyes.gdshader")

func play(destination: Camera3D, fade: ColorRect) -> void:
	make_current()
	var cloth := AudioStreamPlayer3D.new()
	cloth.stream = preload("res://assets/phase1d/bedding_movement.wav")
	cloth.volume_db = -12.0
	cloth.bus = &"Room" if AudioServer.get_bus_index("Room") >= 0 else &"Master"
	add_child(cloth)
	position = Vector3(-1.43, 0.77, -1.24)
	rotation_degrees = Vector3(77.0, 180.0, -2.0)
	var eyelids := ColorRect.new()
	eyelids.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	eyelids.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var eyes := ShaderMaterial.new()
	eyes.shader = EYES
	eyelids.material = eyes
	fade.add_child(eyelids)
	var sequence := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sequence.tween_interval(0.90)
	sequence.tween_callback(func(): fade.color.a = 0.0)
	sequence.tween_method(func(v: float): eyes.set_shader_parameter("openness",v),0.0,0.55,0.62)
	sequence.tween_method(func(v: float): eyes.set_shader_parameter("openness",v),0.55,0.35,0.18)
	sequence.tween_method(func(v: float): eyes.set_shader_parameter("openness",v),0.35,1.0,0.55)
	sequence.parallel().tween_method(func(v: float): eyes.set_shader_parameter("softness",v),1.0,0.0,0.55)
	sequence.tween_callback(eyelids.queue_free)
	sequence.tween_callback(cloth.play)
	sequence.tween_property(self,"rotation_degrees",Vector3(9,182,1.1),1.55)
	sequence.parallel().tween_property(self,"position",Vector3(-1.25,1.20,-.96),1.55)
	sequence.tween_property(self,"position",Vector3(-.72,1.29,-.48),.85)
	sequence.parallel().tween_property(self,"rotation_degrees",Vector3(-4,180,-.7),.85)
	sequence.tween_property(self,"global_position",destination.global_position,1.35)
	sequence.parallel().tween_property(self,"rotation_degrees",Vector3(0,180,0),1.35)
	await sequence.finished
	global_transform = destination.global_transform
	destination.make_current()
	stood_up.emit()
