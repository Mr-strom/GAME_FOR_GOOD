extends SceneTree

## Experience Upgrade A validation:
## Verifies expanded areas, 26/26 NPCs animating, walks new routes, benchmarks FPS,
## and captures screenshots of all new areas & in-game Ward 04 map.

const OUT_DIR := "res://../docs/world_design/screenshots"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	call_deferred("_run")

func _run() -> void:
	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(market)
	await create_timer(1.25).timeout

	var fade := market.get_node("HUD/Fade") as ColorRect
	fade.color.a = 0.0
	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var npc_mgr := market.get_node("NPCManager")

	var npcs: Array = npc_mgr.get_all_npcs()
	var anim_ok := 0
	for n in npcs:
		if n._anim and n._anim.is_playing():
			anim_ok += 1
	print("EXP_A: Total NPCs=", npcs.size(), " animating=", anim_ok)

	# Benchmark walking through Residential Courtyard
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(18.0, 0.30, -28.0), Vector3(32.0, 1.5, -18.0))
	var fps_samples: Array[float] = []
	Input.action_press("forward")
	for i in range(60):
		await physics_frame
		if i % 15 == 0:
			fps_samples.append(Engine.get_frames_per_second())
	Input.action_release("forward")
	var avg_fps := 0.0
	for f in fps_samples:
		avg_fps += f
	avg_fps /= max(1, fps_samples.size())
	print("EXP_A: Expanded High-preset FPS samples=", fps_samples, " avg=", snappedf(avg_fps, 0.1))

	# 1. Shanti Nagar Residential Courtyard
	_place_view(player, cam, Vector3(16.5, 0.30, -29.5), Vector3(32.0, 2.2, -18.0))
	await _capture("01_residential_shanti_nagar.png")

	# 2. Public Water Supply (Jal Kendra)
	_place_view(player, cam, Vector3(22.5, 0.30, 14.5), Vector3(30.0, 1.5, 20.5))
	await _capture("02_public_water_supply.png")

	# 3. Municipal Office Interior (Reception & Records)
	_place_view(player, cam, Vector3(0.0, 0.30, 45.5), Vector3(-6.0, 1.6, 55.0))
	await _capture("03_municipal_interior_reception.png")

	# 4. Municipal Office Interior (Ward 04 Map & Meeting Table)
	_place_view(player, cam, Vector3(0.0, 0.30, 52.0), Vector3(0.0, 2.1, 61.6))
	await _capture("04_municipal_interior_map.png")

	# 5. Expanded Infrastructure & Culvert Yard
	_place_view(player, cam, Vector3(-14.0, 0.30, 16.0), Vector3(-28.0, 1.4, 24.0))
	await _capture("05_expanded_infrastructure.png")

	# 6. Karigar Galli & Cycle/Scooter Workshop
	_place_view(player, cam, Vector3(-22.5, 0.30, -26.0), Vector3(-16.5, 1.4, -20.5))
	await _capture("06_side_street_workshop.png")

	# 7. Wide Elevated Overview of Expanded City
	_place_view(player, cam, Vector3(-16.0, 22.0, -48.0), Vector3(4.0, 1.5, 12.0))
	await _capture("07_wide_expanded_city.png")

	# 8. In-game Ward 04 Map inside Investigation Journal
	market._enter_modal()
	var jour_ui := market.get_node("HUD/JournalUI")
	jour_ui.open()
	jour_ui._show_ward_map()
	await _wait_frames(5)
	await _capture("08_journal_ward_map.png")
	jour_ui.close()

	root.remove_child(market)
	market.queue_free()
	await _wait_frames(3)
	quit(0 if anim_ok == npcs.size() else 1)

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
