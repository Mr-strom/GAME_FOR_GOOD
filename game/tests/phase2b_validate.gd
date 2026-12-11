extends SceneTree

## Phase 2B Forward+ validation, performance benchmark, and screenshot capture.

const OUT_DIR := "res://../docs/phase_2b"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	call_deferred("_run")

func _run() -> void:
	var market_scene := load("res://scenes/phase2/old_market.tscn") as PackedScene
	var market := market_scene.instantiate() as Node3D
	root.add_child(market)
	await _wait_frames(15)

	await create_timer(1.25).timeout
	var fade := market.get_node("HUD/Fade") as ColorRect
	fade.color.a = 0.0
	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var npc_mgr := market.get_node("NPCManager")
	var traffic_mgr := market.get_node("TrafficManager")

	# Verify NPCs & animations
	var npcs: Array = npc_mgr.get_all_npcs()
	print("VALIDATE_2B: Total NPCs=", npcs.size())
	var anim_ok := 0
	for n in npcs:
		if n._anim and n._anim.is_playing():
			anim_ok += 1
	print("VALIDATE_2B: NPCs actively animating=", anim_ok, "/", npcs.size())

	# Shot 1: Arrival view from 1996 residence spawn
	await _capture("01_arrival_old_market.png")

	# Measure pedestrian & traffic movement over ~2 seconds
	var ped01: CharacterBody3D = npc_mgr.get_npc("ped_01")
	var ped_start := ped01.global_position
	var rick0: Node3D = traffic_mgr.get_node("TrafficRickshaw_0")
	var rick_start := rick0.position

	# Walk player along the street to benchmark live outdoor performance
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var fps_samples: Array[float] = []
	Input.action_press("forward")
	for i in range(90):
		await physics_frame
		if i % 15 == 0:
			fps_samples.append(Engine.get_frames_per_second())
	Input.action_release("forward")

	var ped_dist := ped_start.distance_to(ped01.global_position)
	var rick_dist := rick_start.distance_to(rick0.position)
	print("VALIDATE_2B: ped_01 moved=", snappedf(ped_dist, 0.01), "m, rickshaw_0 moved=", snappedf(rick_dist, 0.01), "m")
	var avg_fps := 0.0
	for f in fps_samples:
		avg_fps += f
	avg_fps /= max(1, fps_samples.size())
	print("VALIDATE_2B: High-preset outdoor FPS samples=", fps_samples, " avg=", snappedf(avg_fps, 0.1))

	# Shot 2: Main street with pedestrians & Devanagari signs
	_place_view(player, cam, Vector3(0.4, 0.16, -24.5), Vector3(0.0, 2.5, 10.0))
	await _capture("02_main_street_pedestrians.png")

	# Shot 3: Tea stall with vendor, customer & steam
	_place_view(player, cam, Vector3(1.5, 0.16, -28.0), Vector3(6.2, 1.5, -25.8))
	await _capture("03_tea_stall_vendor.png")

	# Shot 4: Vegetable market & Fatima Sheikh
	_place_view(player, cam, Vector3(1.8, 0.16, -2.5), Vector3(7.0, 1.6, 3.0))
	await _capture("04_vegetable_market.png")

	# Shot 5: Moving autorickshaw traffic
	_place_view(player, cam, rick0.position + Vector3(3.2, 0.2, -4.5), rick0.position + Vector3(0.0, 1.1, 0.0))
	await _capture("05_moving_traffic.png")

	# Shot 6: Drainage rubble & construction site with Bhalerao
	_place_view(player, cam, Vector3(0.5, 0.16, 15.0), Vector3(-6.2, 1.4, 21.5))
	await _capture("06_drainage_and_construction.png")

	# Shot 7: Municipal Office with Nair & Arjun Rane
	_place_view(player, cam, Vector3(0.8, 0.16, 29.0), Vector3(0.0, 3.2, 41.0))
	await _capture("07_story_npcs_municipal.png")

	# Shot 8: Wide elevated district overview
	_place_view(player, cam, Vector3(-2.5, 11.5, -40.0), Vector3(0.5, 2.2, 15.0))
	await _capture("08_wide_district_overview.png")

	# Shot 9: Story NPC interaction contract test (Fatima Sheikh)
	var fatima: CharacterBody3D = npc_mgr.get_npc("fatima_sheikh")
	_place_view(player, cam, fatima.global_position + Vector3(-1.8, 0.0, 0.5), fatima.global_position + Vector3(0.0, 1.4, 0.0))
	var sig_count := [0]
	npc_mgr.npc_interaction_requested.connect(func(_id): sig_count[0] += 1)
	var line: String = npc_mgr.request_interaction("fatima_sheikh", player)
	market.get_node("HUD/Dialogue").text = line
	market.get_node("HUD/Dialogue").show()
	await _capture("09_npc_interaction_preview.png")
	npc_mgr.end_interaction("fatima_sheikh")
	print("VALIDATE_2B: NPC interaction signal count=", sig_count[0], " line=", line)

	# Verify Phase 1 -> Old Market transition still works
	root.remove_child(market)
	market.queue_free()
	await _wait_frames(4)
	var p1 := (load("res://scenes/phase1/phase1.tscn") as PackedScene).instantiate()
	root.add_child(p1)
	await _wait_frames(4)
	p1.stage = p1.Stage.ROOM_1996
	p1._reach_boundary()
	await _wait_frames(6)
	print("VALIDATE_2B: Phase1 transition -> OldMarket present=", p1.has_node("OldMarket"))

	quit(0 if (anim_ok == npcs.size() and ped_dist > 0.5 and rick_dist > 1.0 and sig_count[0] == 1 and p1.has_node("OldMarket")) else 1)

func _place_view(player: CharacterBody3D, cam: Camera3D, pos: Vector3, look_target: Vector3) -> void:
	player.global_position = pos
	player.look_at(Vector3(look_target.x, pos.y, look_target.z), Vector3.UP)
	cam.look_at(look_target, Vector3.UP)

func _wait_frames(count: int) -> void:
	for _i in range(count):
		await process_frame

func _capture(filename: String) -> void:
	await _wait_frames(4)
	var img := root.get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUT_DIR.path_join(filename))
	img.save_png(path)
	print("CAPTURED:", path)
