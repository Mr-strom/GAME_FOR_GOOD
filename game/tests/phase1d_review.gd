extends SceneTree
var phase
var folder := "res://../docs/phase_1d/before/"
var measurements: Array[float] = []
var sampling := false
var video_frames: Array[float] = []
var peak_vram := 0.0
var recording_index := 0
var recorded := false

func _initialize() -> void:
	if "--after" in OS.get_cmdline_user_args():
		folder = "res://../docs/phase_1d/after/"
	if "--current" in OS.get_cmdline_user_args():
		folder = "res://.godot/overhaul_intro/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	run.call_deferred()

func _process(delta: float) -> bool:
	if sampling:
		measurements.append(delta)
	if phase and is_instance_valid(phase) and phase.stage in [1,4]:
		video_frames.append(delta)
	peak_vram = maxf(peak_vram,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)
	return false

func wait(seconds: float) -> void:
	await create_timer(seconds).timeout
	await physics_frame

func record(seconds: float) -> void:
	if not "--record" in OS.get_cmdline_user_args():
		return
	for i in range(int(seconds * 10)):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(folder + "record/%05d.jpg" % recording_index, .90)
		recording_index += 1
		await wait(.1)

func capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder + name + ".png")
	print("Captured ",name)

func stage(target: int) -> void:
	var deadline := Time.get_ticks_msec() + 80000
	while phase.stage != target and Time.get_ticks_msec() < deadline:
		await process_frame
	assert(phase.stage == target)

func press_e() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)

func skip_if_requested() -> void:
	if not "--skip" in OS.get_cmdline_user_args():
		return
	var old_stage: int = phase.stage
	var event := InputEventKey.new()
	event.physical_keycode = KEY_SPACE
	event.pressed = true
	Input.parse_input_event(event)
	await wait(1.2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await wait(.2)
	assert(phase.stage == (2 if old_stage == 1 else 5))
	print("PASS held skip -> correct next stage ",phase.stage)

func views(year: String) -> void:
	var room = phase.room
	var camera := Camera3D.new()
	room.add_child(camera)
	camera.make_current()
	room.get_node("HUD").hide()
	for view in [
		["wide",Vector3(.79,2.03,1.83),Vector3(-.56,1.03,-.72),82.0],
		["desk",Vector3(.49,1.46,-.66),Vector3(1.29,.79,-1.81),63.0],
		["bed",Vector3(.06,1.50,.57),Vector3(-1.48,.64,-.76),65.0],
		["tv",Vector3(-.24,1.41,.40),Vector3(-1.24,.98,1.85),63.0],
		["window",Vector3(.30,1.68,-.8),Vector3(.14,1.67,-2.35),60.0],
		["door",Vector3(.10,1.69,.55),Vector3(.92,1.3,2.2),67.0]
	]:
		camera.position = view[1]
		camera.look_at(view[2])
		camera.fov = view[3]
		await wait(.2)
		print("Capturing ",year," ",view[0])
		await capture(year + "_" + view[0])
		await record(1.5)
	phase.room.player.camera.make_current()
	room.get_node("HUD").show()
	camera.queue_free()

func door() -> void:
	var player = phase.room.player
	player.set_process_unhandled_input(false)
	player.rotation.y = PI
	player.camera.rotation.x = 0.0
	sampling = true
	Input.action_press("forward")
	await wait(1.60)
	Input.action_release("forward")
	sampling = false
	await wait(.2)
	assert(player.position.z > 1.3 and player.position.z < 2.04)
	var aim: Vector3 = Vector3(.92,1.2,2.262) - player.camera.global_position
	player.rotation.y = atan2(-aim.x,-aim.z)
	player.camera.rotation.x = atan2(aim.y,Vector2(aim.x,aim.z).length())
	await wait(.2)
	print("Door diagnostics position=",player.position," ray=",player.interaction_ray.get_collider()," mode=",Input.mouse_mode)
	assert(phase.room.prompt.visible)
	await press_e()

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	phase = current_scene
	await wait(1.85)
	await capture("2026_wake")
	await wait(4.5)
	print("Wake control ready: ",phase.room.player.controls_enabled)
	assert(phase.room.player.controls_enabled)
	await views("2026")
	if "--preview" in OS.get_cmdline_user_args():
		quit()
		return
	await door()
	await stage(1)
	await wait(3.0)
	await capture("opening")
	await record(1.5)
	await skip_if_requested()
	await stage(2)
	await wait(1.2)
	await capture("chronicle")
	await record(2.0)
	if "--skip" in OS.get_cmdline_user_args():
		var mouse := InputEventMouseButton.new()
		mouse.position = phase.rebuild.get_global_rect().get_center()
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = true
		Input.parse_input_event(mouse)
		await process_frame
		mouse = mouse.duplicate()
		mouse.pressed = false
		Input.parse_input_event(mouse)
	else:
		await press_e()
	await press_e() # A repeated activation must be ignored by the stage guard.
	await stage(4)
	await wait(5.0)
	await capture("time_travel")
	await record(1.5)
	await skip_if_requested()
	await stage(5)
	await wait(1.85)
	await capture("1996_wake")
	await wait(4.5)
	print("Wake control ready: ",phase.room.player.controls_enabled)
	assert(phase.room.player.controls_enabled)
	await views("1996")
	await door()
	await stage(6)
	if "--current" in OS.get_cmdline_user_args():
		var market: Node = phase.get_node_or_null("OldMarket")
		assert(market != null and market.player.controls_enabled)
		await wait(1.2)
		await capture("market_arrival")
	else:
		await capture("boundary")
	await record(1.0)
	var seconds: float = measurements.reduce(func(total, value): return total + value, 0.0)
	measurements.sort()
	print("PASS COMPLETE FLOW. movement fps=",measurements.size()/seconds,
		" p95ms=", measurements[int(measurements.size()*.95)]*1000,
		" video_memory_mb=",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)
	video_frames.sort()
	print("Video render p95ms=",video_frames[int(video_frames.size()*.95)]*1000," peak reported VRAM MB=",peak_vram)
	phase.queue_free()
	await process_frame
	quit()
