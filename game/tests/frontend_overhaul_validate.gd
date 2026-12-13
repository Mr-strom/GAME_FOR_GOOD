extends SceneTree
## Rendered checks for the office walk, the fixture scene and the original story heads.
## Run with -- --captures to save actual framebuffer evidence.

const MARKET := preload("res://scenes/phase2/old_market.tscn")
const PREVIEW := preload("res://scenes/phase2/ward04_2026_preview.tscn")
const MOCK := preload("res://scripts/investigation/mock_backend_adapter.gd")
const OUT_DIR := "res://../docs/frontend_overhaul/screenshots"
var passed := true

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if "--captures" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var market := MARKET.instantiate()
	root.add_child(market)
	await create_timer(1.3).timeout
	var player = market.player
	player.set_process_unhandled_input(false)
	player.global_position = Vector3(1.1, .30, 45.0)
	player.rotation.y = PI
	player.camera.rotation.x = 0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_key(KEY_W, true)
	if "--record" in OS.get_cmdline_user_args():
		var clip_dir := "res://.godot/overhaul_reel"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(clip_dir))
		for frame in range(45):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(clip_dir.path_join("%03d.jpg" % frame), .88)
			await create_timer(.07).timeout
	else:
		await create_timer(3.7).timeout
	_key(KEY_W, false)
	check(player.global_position.z > 50.0, "Walk from municipal reception into inner hall, z=%s" % player.global_position.z)
	await capture("municipal_walk")
	for npc_id in ["fatima_sheikh", "bhalerao", "chief_engineer_nair", "arjun_rane"]:
		var npc: CharacterBody3D = market.npc_manager.get_npc(npc_id)
		check(is_instance_valid(npc.get("_story_face")), "Attached face for " + npc_id)
		var start := npc.global_position
		player.global_position = start + Vector3(-.95, 0, .70)
		npc.rotation.y = atan2(-.95, .70)
		player.look_at(Vector3(start.x, player.global_position.y, start.z))
		player.camera.look_at(start + Vector3(0, 1.68, 0))
		await create_timer(.22).timeout
		await capture(npc_id)
	player.global_position = Vector3(-.35, .30, 41.8)
	player.look_at(Vector3(-.35, .30, 43.2))
	player.camera.look_at(Vector3(-.35, 1.12, 43.2))
	await create_timer(.10).timeout
	_key(KEY_E, true)
	await process_frame
	_key(KEY_E, false)
	await create_timer(.1).timeout
	var inspection = market.inspection_ui
	check(inspection.visible and inspection._zoom_btn.visible, "Blueprint opens in raycast inspection")
	if inspection.visible:
		var click := InputEventMouseButton.new()
		click.position = inspection._zoom_btn.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		Input.parse_input_event(click)
		await process_frame
		click = click.duplicate()
		click.pressed = false
		Input.parse_input_event(click)
		await process_frame
		check(inspection._tex_rect.texture is AtlasTexture, "Mouse opens blueprint close reading")
		await capture("blueprint_close_reading")
		_key(KEY_ESCAPE, true)
		await process_frame
		_key(KEY_ESCAPE, false)
		check(player.controls_enabled, "Escape restores movement after document inspection")
	market.queue_free()
	await process_frame

	var mock := MOCK.new()
	root.add_child(mock)
	check(mock.submit_final_decision("halt_and_audit").is_empty(), "Reject early ruling")
	mock.request_npc_interaction("fatima_sheikh")
	mock.request_npc_interaction("chief_engineer_nair")
	for id in ["community_drainage_complaint", "blocked_drain_rubble", "construction_material_sample", "municipal_drainage_blueprint", "historical_approval_record"]:
		mock.report_evidence_discovered(id)
	mock.present_evidence_to_npc("bhalerao", "community_drainage_complaint")
	check(not mock.is_decision_ready(), "Rejected petition does not unlock ruling")
	mock.present_evidence_to_npc("bhalerao", "municipal_drainage_blueprint")
	check(mock.is_decision_ready(), "Blueprint unlocks ruling")
	check(not mock.submit_final_decision("halt_and_audit").is_empty() and mock.submit_final_decision("halt_and_audit").is_empty(), "Record ruling once")
	mock.queue_free()

	var preview := PREVIEW.instantiate()
	root.add_child(preview)
	await create_timer(.8).timeout
	var cam := preview.get_node("Player/Camera") as Camera3D
	var observer := preview.get_node("Player") as CharacterBody3D
	observer.global_position = Vector3(-.8,.30,1.6)
	observer.look_at(Vector3(-4.0,.30,10.0))
	cam.look_at(Vector3(-4.0,.26,10.0))
	check(preview.get_node("BackedUp").visible, "2026 visual demo opens on backed-up drain")
	await capture("2026_backed_up")
	_key(KEY_2, true)
	await process_frame
	_key(KEY_2, false)
	check(preview.get_node("Cleared").visible and not preview.get_node("BackedUp").visible, "2026 visual demo switches fixture using 2")
	await capture("2026_cleared")
	check(not preview.apply_confirmed_visual_state({"drainage_visual": "unknown"}) and preview.get_node("Cleared").visible, "Unknown state leaves scenery unchanged")
	check(preview.apply_confirmed_visual_state({"drainage_visual": "backed_up"}), "Confirmed state applied")
	_key(KEY_2, true)
	await process_frame
	_key(KEY_2, false)
	check(preview.get_node("BackedUp").visible, "Demo key cannot replace confirmed state")
	preview.queue_free()
	await process_frame
	print("FRONTEND_OVERHAUL: ", passed)
	quit(0 if passed else 1)

func check(ok: bool, label: String) -> void:
	passed = passed and ok
	print("Pass: " if ok else "FAIL: ", label)

func _key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)

func capture(name: String) -> void:
	if "--captures" not in OS.get_cmdline_user_args():
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.save_png(OUT_DIR.path_join(name + ".png")) == OK, "Saved " + name)
