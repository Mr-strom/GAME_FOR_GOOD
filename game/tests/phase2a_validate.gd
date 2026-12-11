extends SceneTree

## Automated Forward+ validation & screenshot capture for Phase 2A Old Market.

const OUT_DIR := "res://../docs/phase_2a"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	call_deferred("_run")

func _run() -> void:
	# 1. Test Old Market scene directly in Forward+
	var market_scene := load("res://scenes/phase2/old_market.tscn") as PackedScene
	var market := market_scene.instantiate() as Node3D
	root.add_child(market)
	await _wait_frames(8)

	# Wait for fade-in to finish
	var fade := market.get_node("HUD/Fade") as ColorRect
	fade.color.a = 0.0
	await _wait_frames(4)

	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var district := market.get_node("District") as Node3D

	print("VALIDATE: Spawn pos=", player.global_position, " on_floor=", player.is_on_floor())
	var markers := get_nodes_in_group("mission_markers")
	print("VALIDATE: Mission markers count=", markers.size())
	for m in markers:
		print("  MARKER ", m.name, " pos=", m.global_position, " cat=", m.get_meta("category"))

	# Shot 1: Spawn outside 1996 residence
	await _capture("01_spawn_residence.png")

	# Test walking forward onto street & check movement
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var start_pos := player.global_position
	Input.action_press("forward")
	for _i in range(45):
		await physics_frame
	Input.action_release("forward")
	print("VALIDATE: Walked from ", start_pos, " to ", player.global_position, " dist=", start_pos.distance_to(player.global_position))

	# Test building collision (push into West wall at X=-8.4)
	player.global_position = Vector3(-5.8, 0.30, -22.0)
	player.rotation_degrees = Vector3(0, 90, 0) # facing -X (West wall)
	await _wait_frames(3)
	Input.action_press("forward")
	for _i in range(40):
		await physics_frame
	Input.action_release("forward")
	print("VALIDATE: After pushing West wall pos=", player.global_position, " (should stay > -7.0)")

	# Shot 2: Tea Stall view
	_place_view(player, cam, Vector3(-1.8, 0.16, -30.5), Vector3(6.2, 1.5, -26.0))
	await _capture("02_tea_stall_street.png")

	# Shot 3: Main Old Market street corridor looking North
	_place_view(player, cam, Vector3(0.5, 0.16, -24.0), Vector3(0.0, 2.8, 25.0))
	await _capture("03_market_street_view.png")

	# Shot 4: Vegetable Market (Sabzi Mandi)
	_place_view(player, cam, Vector3(2.2, 0.16, 1.5), Vector3(8.5, 1.4, 5.5))
	await _capture("04_vegetable_market.png")

	# Shot 5: Open Drainage Channel & Construction Site
	_place_view(player, cam, Vector3(1.5, 0.16, 15.0), Vector3(-6.5, 1.6, 21.0))
	await _capture("05_drainage_and_construction.png")

	# Shot 6: Municipal Office Landmark
	_place_view(player, cam, Vector3(0.0, 0.16, 25.0), Vector3(0.0, 4.2, 43.0))
	await _capture("06_municipal_office.png")

	# Clean up market
	root.remove_child(market)
	market.queue_free()
	await _wait_frames(4)

	# 2. Test Phase 1 -> old_market_requested -> Old Market transition
	var p1_scene := load("res://scenes/phase1/phase1.tscn") as PackedScene
	var p1 := p1_scene.instantiate()
	root.add_child(p1)
	await _wait_frames(4)
	p1.stage = p1.Stage.ROOM_1996
	p1._reach_boundary()
	await _wait_frames(6)
	var has_market := p1.has_node("OldMarket")
	print("VALIDATE: Phase1 transition -> OldMarket present=", has_market, " stage=", p1.stage)

	quit(0 if has_market else 1)

func _place_view(player: CharacterBody3D, cam: Camera3D, pos: Vector3, look_target: Vector3) -> void:
	player.global_position = pos
	var flat_target := Vector3(look_target.x, pos.y, look_target.z)
	player.look_at(flat_target, Vector3.UP)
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
