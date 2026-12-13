extends SceneTree
## Continuous normal-input tour of the vertical slice, starting at the residence spawn.
## Neither the player nor the camera is placed by the harness.

var market: Node3D
var player: CharacterBody3D
var camera: Camera3D
var success := true
var frame_count := 0
var next_frame := 0
var recording := false
const RECORD_DIR := "res://.godot/quality_route_frames/"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	market = (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate()
	root.add_child(market)
	await create_timer(1.5).timeout
	player = market.player
	camera = player.get_node("Camera") as Camera3D
	if "--record" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RECORD_DIR))
		recording = true
		RenderingServer.frame_post_draw.connect(_record)
	await tap(KEY_F8)

	if not await walk_path([Vector2(-5.32,-32.8),Vector2(-5.30,-20.5),Vector2(-5.41,-18.04)]):
		finish()
		return
	await use("local_kirana_door", Vector3(-6.56,1.34,-18.49))
	await create_timer(.62).timeout
	if not await walk_path([Vector2(-7.83,-18.05),Vector2(-8.10,-18.04)]):
		finish()
		return
	await use("local_shop_spanner", Vector3(-8.63,1.32,-17.06))
	check(market.ward_tools.active(),"Lifted spanner")
	_motion(Vector2(85,-40))
	await create_timer(.45).timeout
	await tap(KEY_E)
	check(not market.ward_tools.active() and player.get("controls_enabled"),"Set down spanner")
	if not await walk_path([Vector2(-5.29,-18.04),Vector2(-5.27,-7.6),Vector2(-3.10,-7.60),Vector2(2.80,-7.60),Vector2(4.56,-6.7),Vector2(4.60,-2.55)]):
		finish()
		return

	var fatima: CharacterBody3D = market.npc_manager.get_npc("fatima_sheikh")
	await use("fatima_sheikh",fatima.global_position+Vector3(0,1.35,0))
	check(market.conversation_ui.visible and market.voice_player.playing, "Talked to Fatima with voice")
	await create_timer(2.2).timeout
	await tap(KEY_ESCAPE)
	await use("inspect_community_noticeboard",Vector3(6.05,1.65,-2.5))
	await collect("community_drainage_complaint")
	if not await walk_path([Vector2(3.32,2.5),Vector2(-1.80,5.55),Vector2(-3.10,5.55),Vector2(-3.12,10.6)]):
		finish()
		return
	await use("inspect_blocked_drain",Vector3(-4.5,.35,10.6))
	check(not market.inspection_ui.visible,"Lifted grate before inspecting")
	await create_timer(.61).timeout
	await tap(KEY_E)
	await collect("blocked_drain_rubble")
	if not await walk_path([Vector2(-4.08,9.43)]):
		finish()
		return
	await use("local_tap_valve", Vector3(-5.19,.94,9.36))
	await create_timer(.53).timeout
	check(market.ward_tools._water.visible, "Tested water flow locally")
	await tap(KEY_E)
	await create_timer(.53).timeout
	check(not market.ward_tools._water.visible, "Closed tap")
	if not await walk_path([Vector2(-3.07,10.2)]):
		finish()
		return
	if not await walk_path([Vector2(-3.07,22.8),Vector2(-5.60,22.8)]):
		finish()
		return
	await use("inspect_construction_materials",Vector3(-7.4,.55,22.8))
	check(market.ward_tools.active(), "Physical caliper view")
	for i in range(40):
		key(KEY_LEFT,true)
		await process_frame
		key(KEY_LEFT,false)
		await process_frame
	await tap(KEY_E)
	await collect("construction_material_sample")
	if not await walk_path([Vector2(-3.30,22.8),Vector2(-2.80,34.5),Vector2(-1.4,37.6)]):
		finish()
		return
	var nair: CharacterBody3D = market.npc_manager.get_npc("chief_engineer_nair")
	await use("chief_engineer_nair",nair.global_position+Vector3(0,1.35,0))
	check(market.conversation_ui.visible,"Talked to Chief Engineer Nair")
	await create_timer(1.0).timeout
	await tap(KEY_ESCAPE)
	if not await walk_path([Vector2(.05,38.0),Vector2(.02,41.75)]):
		finish()
		return
	await use("inspect_municipal_blueprint",Vector3(-.35,1.12,43.2))
	await collect("municipal_drainage_blueprint")
	await use("inspect_historical_record",Vector3(.46,1.13,42.94))
	await create_timer(.62).timeout
	await tap(KEY_E)
	await collect("historical_approval_record")
	if not await walk_path([Vector2(.2,37.05),Vector2(-2.90,34.50),Vector2(-2.85,26.50),Vector2(-3.87,21.65)]):
		finish()
		return
	var contractor: CharacterBody3D = market.npc_manager.get_npc("bhalerao")
	await use("bhalerao", contractor.global_position + Vector3(0,1.35,0))
	var ui = market.conversation_ui
	if ui.visible:
		var index: int = ui._ev_ids.find("municipal_drainage_blueprint")
		var select_center: Vector2 = ui._ev_select.get_global_rect().get_center()
		await click_at(select_center)
		await tap(KEY_HOME)
		for slot in range(maxi(index,0)):
			await tap(KEY_DOWN)
		await tap(KEY_ENTER)
		await click_at(ui._present_btn.get_global_rect().get_center())
		await create_timer(.35).timeout
		check(market.backend_adapter.is_decision_ready(),"Presented blueprint to Bhalerao")
		await tap(KEY_ESCAPE)
	await tap(KEY_F)
	check(market.decision_ui.visible,"Ruling is available after confrontation")
	finish()

func use(id: String, point: Vector3) -> void:
	aim(point)
	await physics_frame
	await physics_frame
	await process_frame
	var target = market.interaction_ctrl._current_target
	var target_id := String(target.name) if target else ""
	check(target_id == id, "Ray target %s (expected %s)" % [target_id,id])
	if target_id == id:
		await tap(KEY_E)

func click_at(hit: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = hit
		Input.parse_input_event(event)
		await process_frame

func collect(evidence: String) -> void:
	check(market.inspection_ui.visible, "Inspection open for "+evidence)
	if not market.inspection_ui.visible:
		return
	var button: Button = market.inspection_ui._collect_btn
	await click_at(button.get_global_rect().get_center())
	check(market.journal_state.has_evidence(evidence), "Collected "+evidence)
	await tap(KEY_ESCAPE)

func walk_path(points: Array) -> bool:
	for point in points:
		if not await walk_to(point):
			return false
	return true

func walk_to(point: Vector2) -> bool:
	var start := player.global_position
	var max_seconds := maxf(3.2,Vector2(start.x,start.z).distance_to(point)*.88+2.0)
	var deadline := Time.get_ticks_msec()+roundi(max_seconds*1000)
	var reached := false
	await process_frame
	key(KEY_W,true)
	while Time.get_ticks_msec() < deadline:
		var current := player.global_position
		var delta := point-Vector2(current.x,current.z)
		if delta.length() < .24:
			reached = true
			break
		aim(Vector3(point.x,camera.global_position.y,point.y))
		await physics_frame
	key(KEY_W,false)
	await create_timer(.22).timeout
	check(reached, "Walk to %s from %s, ended %s" % [point,start,player.global_position])
	return reached

func aim(point: Vector3) -> void:
	var d := point-camera.global_position
	var yaw := atan2(-d.x,-d.z)
	var pitch := atan2(d.y,Vector2(d.x,d.z).length())
	_motion(Vector2(-wrapf(yaw-player.rotation.y,-PI,PI),camera.rotation.x-pitch)/.0022)

func _motion(delta: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.relative = delta
	ev.screen_relative = delta
	Input.parse_input_event(ev)

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: Key) -> void:
	key(code,true)
	await process_frame
	key(code,false)
	await process_frame

func check(result: bool, label: String) -> void:
	success = success and result
	print("PASS " if result else "FAIL ",label)

func _record() -> void:
	if not recording or Time.get_ticks_msec() < next_frame:
		return
	next_frame = Time.get_ticks_msec()+105
	root.get_texture().get_image().save_jpg(RECORD_DIR.path_join("%05d.jpg" % frame_count),.82)
	frame_count += 1

func finish() -> void:
	recording = false
	print("WARD04_CONTINUOUS_INPUT result=",success," frames=",frame_count)
	market.queue_free()
	await process_frame
	quit(0 if success else 1)
