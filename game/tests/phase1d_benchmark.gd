extends SceneTree
var samples: Array[float] = []
var sampling := false
var report := {}
var phase

func _initialize() -> void:
	run.call_deferred()

func _process(delta: float) -> bool:
	if sampling:
		samples.append(delta)
	return false

func delay(seconds: float) -> void:
	await create_timer(seconds).timeout

func stats() -> Dictionary:
	var total: float = samples.reduce(func(a,b): return a+b,0.0)
	samples.sort()
	return {"fps":samples.size()/total, "p95_ms":samples[int(samples.size()*.95)]*1000,
		"p99_ms":samples[int(samples.size()*.99)]*1000, "max_ms":samples[-1]*1000,
		"sample_seconds":total,"frames":samples.size(),
		"render_memory_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0}

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	phase = current_scene
	await delay(6.3)
	var player = phase.room.player
	player.set_process_unhandled_input(false)
	player.rotation.y = PI
	for quality in ["High","Balanced"]:
		if quality == "Balanced":
			var key := InputEventKey.new()
			key.physical_keycode = KEY_F8
			key.pressed = true
			Input.parse_input_event(key)
			await process_frame
			key = key.duplicate()
			key.pressed = false
			Input.parse_input_event(key)
			assert(root.get_meta("balanced", false))
		await delay(.5)
		samples.clear()
		sampling = true
		for i in range(6):
			Input.action_press("forward")
			await delay(1.0)
			Input.action_release("forward")
			Input.action_press("back")
			await delay(1.0)
			Input.action_release("back")
		sampling = false
		report[quality] = stats()
		print(quality,": ",report[quality])
	phase._leave_room()
	phase.overlay.show()
	phase.stage = phase.Stage.OPENING
	for quality in ["720p","1080p"]:
		var stream = phase.OPENING if quality == "720p" else phase.OPENING_HIGH
		phase._play_cinematic(stream)
		await delay(1.0)
		var start: float = phase.video.stream_position
		var ticks := Time.get_ticks_msec()
		samples.clear()
		sampling = true
		await delay(10.0)
		sampling = false
		var result := stats()
		result["wall_seconds"] = (Time.get_ticks_msec()-ticks)/1000.0
		result["media_seconds"] = phase.video.stream_position-start
		report[quality] = result
		print(quality,": ",result)
		phase.video.stop()
	var output := FileAccess.open("res://../docs/phase_1d/performance.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	phase.queue_free()
	await process_frame
	quit()


