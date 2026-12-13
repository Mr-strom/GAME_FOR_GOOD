extends Node3D
## Local prop state, animation and tool operation for the Ward 04 investigation.
## Emits no authoritative evidence or world-state changes.

signal inspection_confirmed(item: StaticBody3D)

const FIXTURE := preload("res://scripts/investigation/pipe_gauge_fixture.gd")
const MATERIALS := "res://assets/final_quality/"
const GRATE_ID := "inspect_blocked_drain"
const FILE_ID := "inspect_historical_record"
const PIPE_ID := "inspect_construction_materials"

var _market: Node3D
var _district: Node3D
var _player: CharacterBody3D
var _camera: Camera3D
var _working_camera: Camera3D
var _hint: Label
var _targets: Dictionary = {}
var _motions: Dictionary = {}
var _states: Dictionary = {}
var _sounds: Dictionary = {}
var _busy: Dictionary = {}
var _water: MeshInstance3D
var _water_audio: AudioStreamPlayer3D
var _gauge: Node3D
var _slider: Node3D
var _spanner: Node3D
var _carrying: Node3D
var _mode := ""
var _sample: StaticBody3D
var _span := 500.0
var _field_reading := false
var _flashlight: SpotLight3D
var _steps: AudioStreamPlayer3D
var _step_distance := 0.0
var _step_index := 0
const STEP_STONE := preload("res://assets/final_quality/step_stone.wav")
const STEP_WOOD := preload("res://assets/final_quality/step_wood.wav")

func setup(market: Node3D) -> void:
	_market = market
	_district = market.district
	_player = market.player
	_camera = _player.get_node("Camera") as Camera3D
	_working_camera = Camera3D.new()
	_working_camera.fov = 49.0
	_working_camera.near = .025
	add_child(_working_camera)
	_flashlight = _add_light(_camera)
	_steps = AudioStreamPlayer3D.new()
	_steps.volume_db = -10
	_steps.unit_size = 1.3
	_player.add_child(_steps)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 18)
	_hint.add_theme_color_override("font_shadow_color", Color(0.0,0.0,0.0,.95))
	_hint.add_theme_constant_override("shadow_offset_y", 2)
	_market.hud.add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -87
	_hint.offset_bottom = -43
	_hint.hide()
	_install_props()

func active() -> bool:
	return not _mode.is_empty()

func pipe_measured() -> bool:
	return _field_reading

func _install_props() -> void:
	var grate := _model("drain_grate", Vector3(-4.82,.293,10.64))
	_bind(_district.get_node("inspect_blocked_drain"), grate, "Lift", "Inspect", "metal_lift")
	_model("records_cabinet", Vector3(.48,.272,43.45))
	var drawer := _model("records_drawer", Vector3(.48,.272,43.45))
	var folio := Label3D.new()
	folio.text = "409"
	folio.font_size = 44
	folio.pixel_size = .0011
	folio.outline_size = 0
	folio.modulate = Color(.13,.12,.09)
	folio.rotation_degrees.x = -90.0
	folio.position = Vector3(.14,.879,-.122)
	drawer.add_child(folio)
	_bind(_district.get_node("inspect_historical_record"), drawer, "Pull", "Read", "drawer_roll")

	var door := _model("kirana_door", Vector3(-6.655,.27,-17.39))
	door.rotation_degrees.y = 90
	var barrier := AnimatableBody3D.new()
	barrier.sync_to_physics = false
	barrier.collision_layer = 1
	door.add_child(barrier)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.17,2.19,.080)
	collider.shape = shape
	collider.position = Vector3(.595,1.11,0)
	barrier.add_child(collider)
	var latch := _local_target("local_kirana_door", "shop door", Vector3(-6.56,1.34,-18.49), Vector3(.22,.40,.29))
	# Handle on the jamb side of the fixed ray target. Floor traffic and collision use the moving leaf.
	_bind(latch, door, "Open", "Close", "latch")

	var valve_at := Vector3(-5.30,.94,9.36)
	var neck := MeshInstance3D.new()
	var iron := CylinderMesh.new()
	iron.height = .63
	iron.top_radius = .034
	iron.bottom_radius = .034
	iron.material = _district.mats.metal_dark_mat
	neck.mesh = iron
	neck.rotation_degrees.z = 90
	neck.position = Vector3(-5.60,.94,9.36)
	add_child(neck)
	var valve := _model("valve_handwheel", valve_at)
	valve.rotation_degrees.y = 88
	_bind(_local_target("local_tap_valve", "public tap handwheel", valve_at + Vector3(.11,0,0), Vector3(.26,.28,.28)), valve, "Open", "Close", "latch")
	_water = _create_water(Vector3(-5.29,.68,9.36))
	_water.hide()
	_water_audio = AudioStreamPlayer3D.new()
	_water_audio.stream = _loop(load("res://assets/old_market/audio/drain_water.wav") as AudioStreamWAV)
	_water_audio.unit_size = 1.0
	_water_audio.max_distance = 7.0
	_water_audio.volume_db = -15.0
	add_child(_water_audio)
	_water_audio.position = _water.position

	var place := Vector3(-8.63, 1.32, -17.06)
	_spanner = _model("inspection_spanner", place)
	_spanner.rotation_degrees = Vector3(-90,95,0)
	_bind(_local_target("local_shop_spanner", "forged spanner", place, Vector3(.33,.19,.34)), _spanner, "Lift", "Return", "metal_lift")

	_gauge = _model("caliper_beam", Vector3(-7.55,.73,21.96))
	_slider = _model("caliper_slide", Vector3.ZERO, _gauge)
	_gauge.hide()
	var sample: StaticBody3D = _district.get_node("inspect_construction_materials")
	sample.prompt_action = "Measure"
	sample.display_title = "site pipe"

func _bind(item: StaticBody3D, prop: Node3D, off_verb: String, on_verb: String, sound: String) -> void:
	var key: String = item.interactable_id
	_targets[key] = item
	_motions[key] = {
		"prop": prop, "closed_position": prop.position, "closed_rotation": prop.rotation,
		"off_verb": off_verb, "on_verb": on_verb,
	}
	_states[key] = false
	item.prompt_action = off_verb
	var player := AudioStreamPlayer3D.new()
	player.stream = load(MATERIALS + sound + ".wav") as AudioStream
	player.volume_db = -9.0
	player.max_distance = 10.0
	item.add_child(player)
	_sounds[key] = player

func use(item: StaticBody3D) -> bool:
	var key: String = item.interactable_id
	if key == PIPE_ID and not _field_reading and not _market.journal_state.has_evidence(FIXTURE.EVIDENCE_ID):
		_begin_measurement(item)
		return true
	if not _motions.has(key):
		return false
	if _busy.get(key, false):
		return true
	if key == GRATE_ID or key == FILE_ID:
		if _states[key]:
			return false
		_toggle(key)
		return true
	if key == "local_shop_spanner":
		_lift()
	else:
		_toggle(key)
	return true

func _toggle(key: String) -> void:
	var opening: bool = not _states[key]
	if key == "local_kirana_door" and not opening:
		var door: Node3D = _motions[key]["prop"]
		if _player.global_position.distance_to(door.global_position + Vector3(0.0,-.02,-.61)) < .65:
			return
	_states[key] = opening
	_busy[key] = true
	var cfg: Dictionary = _motions[key]
	var prop: Node3D = cfg["prop"]
	var target_rotation: Vector3 = cfg["closed_rotation"]
	var target_position: Vector3 = cfg["closed_position"]
	if opening:
		match key:
			GRATE_ID:
				target_rotation.z = deg_to_rad(103)
			FILE_ID:
				target_position.z -= .36
			"local_kirana_door":
				target_rotation.y += deg_to_rad(96)
			"local_tap_valve":
				target_rotation.z += deg_to_rad(108)
	var tween := create_tween().set_parallel()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(prop, "rotation", target_rotation, .47)
	tween.tween_property(prop, "position", target_position, .47)
	_sounds[key].play()
	if key == "local_tap_valve":
		_water.visible = opening
		if opening:
			_water_audio.play()
		else:
			_water_audio.stop()
	_targets[key].prompt_action = cfg["on_verb"] if opening else cfg["off_verb"]
	await tween.finished
	_busy.erase(key)

func _begin_measurement(item: StaticBody3D) -> void:
	_market._enter_modal()
	_mode = "gauge"
	_sample = item
	_span = FIXTURE.MAX_SPAN_MM
	_working_camera.global_position = Vector3(-7.37,1.005,20.96)
	_working_camera.look_at(Vector3(-7.34,.75,22.02))
	_working_camera.make_current()
	_gauge.show()
	_update_gauge()

func _update_gauge() -> void:
	_slider.position.x = _span * .001
	var hint := "Rim contact"
	if not _aligned():
		hint = "Align the sliding jaw"
	_hint.text = "%.0f mm  ·  %s    [←/→] Slide   [E] Record   [Esc] Back" % [_span, hint]
	_hint.show()

func _aligned() -> bool:
	return absf(_span - FIXTURE.SITE_DIAMETER_MM) <= 10.0

func _lift() -> void:
	_market._enter_modal()
	_mode = "carry"
	_carrying = _spanner.duplicate() as Node3D
	_camera.add_child(_carrying)
	_carrying.position = Vector3(.20,-.15,-.51)
	_carrying.rotation = Vector3(.20,-.20,.24)
	_spanner.hide()
	_sounds["local_shop_spanner"].play()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_hint.text = "Forged spanner   ·   Move mouse to turn   ·   [E / Esc] Set down"
	_hint.show()

func _close() -> void:
	_mode = ""
	_gauge.hide()
	_camera.make_current()
	_hint.hide()
	if is_instance_valid(_carrying):
		_carrying.queue_free()
		_carrying = null
		_spanner.show()
		_sounds["local_shop_spanner"].play()
	_market._on_modal_closed()

func _physics_process(delta: float) -> void:
	if not _steps or not _player.controls_enabled or not _player.is_on_floor():
		_step_distance = 0.0
		return
	var velocity := _player.get_real_velocity()
	var speed := Vector2(velocity.x,velocity.z).length()
	if speed < .25:
		_step_distance = 0.0
		return
	_step_distance += speed * delta
	if _step_distance >= .76:
		_step_distance -= .76
		var at := _player.global_position
		var inside_shop := at.x < -6.7 and at.z > -19.67 and at.z < -16.34
		_steps.stream = STEP_WOOD if inside_shop else STEP_STONE
		_steps.pitch_scale = [1.0,.93,1.035,.97][_step_index % 4]
		_steps.play()
		_step_index += 1

func _input(event: InputEvent) -> void:
	if not _market:
		return
	if _mode == "carry" and event is InputEventMouseMotion:
		_carrying.rotate_y(event.relative.x * .012)
		_carrying.rotate_x(event.relative.y * .012)
		get_viewport().set_input_as_handled()
	if not event is InputEventKey or not event.pressed:
		return
	if _mode == "gauge":
		get_viewport().set_input_as_handled()
		if event.physical_keycode == KEY_ESCAPE:
			_close()
		elif event.physical_keycode == KEY_LEFT or event.physical_keycode == KEY_RIGHT:
			_span = clampf(_span + (5.0 if event.physical_keycode == KEY_RIGHT else -5.0), FIXTURE.MIN_SPAN_MM, FIXTURE.MAX_SPAN_MM)
			_update_gauge()
		elif event.physical_keycode == KEY_E and not event.echo and _aligned():
			_field_reading = true
			var item := _sample
			_close()
			inspection_confirmed.emit(item)
		return
	if _mode == "carry" and not event.echo and event.physical_keycode in [KEY_E,KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		_close()
		return
	if not _player.controls_enabled or event.echo:
		return
	if event.physical_keycode == KEY_T:
		_flashlight.visible = not _flashlight.visible
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_R:
		var hit = _market.interaction_ctrl._current_target
		if hit is StaticBody3D and hit.get("interactable_id") in [FILE_ID, GRATE_ID]:
			var key: String = hit.interactable_id
			if _states.get(key, false) and not _busy.get(key, false):
				_toggle(key)
				get_viewport().set_input_as_handled()

func _model(key: String, location: Vector3, parent: Node3D = null) -> Node3D:
	var scene := load(MATERIALS + key + ".glb") as PackedScene
	var prop := scene.instantiate() as Node3D
	prop.position = location
	(parent if parent else self).add_child(prop)
	return prop

func _local_target(id: String, title: String, point: Vector3, size: Vector3) -> StaticBody3D:
	return _district._add_interactable(point, {
		"interactable_id": id, "display_title": title, "interaction_type": "local",
		"collider_size": size, "interaction_distance": 2.25,
	})

func _create_water(point: Vector3) -> MeshInstance3D:
	var stream := MeshInstance3D.new()
	var pipe := CylinderMesh.new()
	pipe.height = .43
	pipe.top_radius = .012
	pipe.bottom_radius = .019
	pipe.radial_segments = 8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(.49,.63,.59,.58)
	material.roughness = .25
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pipe.material = material
	stream.mesh = pipe
	stream.position = point
	add_child(stream)
	return stream

func _loop(source: AudioStreamWAV) -> AudioStreamWAV:
	var copy := source.duplicate() as AudioStreamWAV
	copy.loop_mode = AudioStreamWAV.LOOP_FORWARD
	copy.loop_end = roundi(copy.get_length() * copy.mix_rate)
	return copy

func _add_light(parent: Camera3D) -> SpotLight3D:
	var lamp := SpotLight3D.new()
	lamp.spot_range = 12.0
	lamp.spot_angle = 28.0
	lamp.light_color = Color(.94,.87,.70)
	lamp.light_energy = 1.1
	lamp.position = Vector3(.17,-.105,0)
	lamp.hide()
	parent.add_child(lamp)
	return lamp
