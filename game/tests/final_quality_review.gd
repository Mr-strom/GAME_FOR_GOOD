extends SceneTree

const PHOTO_DIR := "res://../docs/final_game_quality/screenshots"
var market: Node3D
var player: CharacterBody3D
var body_view: Camera3D

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PHOTO_DIR))
	market = (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate()
	root.add_child(market)
	await create_timer(1.8).timeout
	market.get_node("HUD/Title").hide()
	player = market.player
	player.set_process_unhandled_input(false)
	body_view = player.get_node("Camera") as Camera3D
	body_view.fov = 73.0
	for sample in [
		["kirana_inside", Vector3(-7.60,.30,-18.0),Vector3(-10.15,1.20,-17.05)],
		["street_eye", Vector3(-4.60,.30,-20.82),Vector3(-6.64,1.54,-17.91)],
		["market_eye", Vector3(5.15,.30,2.0),Vector3(8.30,1.36,7.1)],

		["municipal_inside", Vector3(0.0,.30,47.0),Vector3(-3.3,1.60,50.9)],
		["residential",Vector3(16.5,.30,-29.5),Vector3(32.0,2.2,-18.0)],
	]:
		_aim(sample[1], sample[2])
		await _shot(sample[0])
	var vehicle := market.get_node("TrafficManager/TrafficRickshaw_0") as Node3D
	market.traffic_manager.set_physics_process(false)
	var vehicle_position := vehicle.global_position
	_aim(vehicle_position + Vector3(-2.4, .18, 2.05),vehicle_position + Vector3(0,1.02,0))
	await _shot("vehicle")
	for id in ["fatima_sheikh", "bhalerao", "chief_engineer_nair", "arjun_rane"]:
		var npc: CharacterBody3D = market.npc_manager.get_npc(id)
		var origin := npc.global_position
		_aim(origin+Vector3(-1.18,0,.92), origin+Vector3(0,1.11,0))
		npc.rotation.y = atan2(-1.18,.92)
		await _shot(id + "_full")
		body_view.fov = 54.0
		_aim(origin+Vector3(-.82,0,.65), origin+Vector3(0,1.63,.02))
		await _shot(id + "_detail")
		body_view.fov = 73.0
	_aim(Vector3(-5.8,.30,22.8),Vector3(-7.4,.55,22.8))
	await physics_frame
	await physics_frame
	await _tap(KEY_E)
	if market.ward_tools.active():
		await _shot("pipe_measurement")
		await _tap(KEY_ESCAPE)
	# Open the office evidence fixture via the normal ray, then capture the revealed file.
	_aim(Vector3(.40,.30,41.7),Vector3(.46,1.13,42.94))
	await physics_frame
	await physics_frame
	await _tap(KEY_E)
	await create_timer(.62).timeout
	await _shot("drawer_open")
	_aim(Vector3(-4.14,.16,9.44),Vector3(-5.19,.94,9.36))
	await physics_frame
	await physics_frame
	await _tap(KEY_E)
	await create_timer(.55).timeout
	var tap_open: bool = market.ward_tools._water.visible and market.ward_tools._water_audio.playing
	await _shot("tap_open")
	await _tap(KEY_E)
	await create_timer(.55).timeout
	var tap_closed: bool = not market.ward_tools._water.visible and not market.ward_tools._water_audio.playing
	print("LOCAL_WATER ",tap_open," ",tap_closed)
	market.queue_free()
	await process_frame
	var preview := (load("res://scenes/phase2/ward04_2026_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	await create_timer(.9).timeout
	player = preview.get_node("Player")
	body_view = player.get_node("Camera")
	_aim(Vector3(-.8,.30,1.6),Vector3(-4.0,.26,10.0))
	await _shot("2026_stressed")
	await _tap(KEY_2)
	await _shot("2026_serviced")
	var rejected: bool = not preview.apply_confirmed_visual_state({"drainage_visual":"backed_up","road_visual":"unknown"})
	var accepted: bool = preview.apply_confirmed_visual_state({"drainage_visual":"cleared", "road_visual":"resurfaced", "water_visual":"maintained"})
	await _tap(KEY_1)
	var protected: bool = preview.get_node("Cleared").visible and not preview._visual_nodes.waste_visual.overflowing.visible
	print("PRESENTATION_2026 invalid_rejected=",rejected," confirmed=",accepted," demo_override_blocked=",protected)
	preview.queue_free()
	await process_frame
	quit(0 if tap_open and tap_closed and rejected and accepted and protected else 1)

func _aim(point: Vector3, target: Vector3) -> void:
	player.global_position = point
	player.velocity = Vector3.ZERO
	player.look_at(Vector3(target.x, point.y, target.z))
	body_view.look_at(target)

func _tap(key: Key) -> void:
	for state in [true,false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = state
		Input.parse_input_event(ev)
		await process_frame

func _shot(key: String) -> void:
	await create_timer(.30).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_jpg(PHOTO_DIR.path_join(key+".jpg"),.91)
	print("PHOTO ",key," ",result)
