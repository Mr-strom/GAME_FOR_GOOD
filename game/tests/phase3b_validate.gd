extends SceneTree

## Phase 3B Forward+ validation:
## 1) Normal full-investigation playthrough (Missions 1 -> 2 -> 3 -> Decision) + screenshots
## 2) Alternative out-of-order discovery path (blueprint & materials before Mission 1)

const OUT_DIR := "res://../docs/phase_3b"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	call_deferred("_run")

func _run() -> void:
	var ok_normal := await _test_normal_path()
	var ok_alt := await _test_alternative_order()
	print("VALIDATE_3B: normal=", ok_normal, " alt=", ok_alt)
	quit(0 if (ok_normal and ok_alt) else 1)

func _test_normal_path() -> bool:
	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(market)
	await create_timer(1.25).timeout

	var fade := market.get_node("HUD/Fade") as ColorRect
	fade.color.a = 0.0
	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var npc_mgr := market.get_node("NPCManager")
	var ictrl := market.get_node("InteractionController")
	var conv_ui := market.get_node("HUD/ConversationUI")
	var insp_ui := market.get_node("HUD/InspectionUI")
	var jour_ui := market.get_node("HUD/JournalUI")
	var dec_ui := market.get_node("HUD/DecisionUI")

	var completion_payload := [{}]
	market.backend_adapter.investigation_completed.connect(func(p): completion_payload[0] = p)

	# Mission 1: Talk to Fatima + Noticeboard
	var fatima := npc_mgr.get_npc("fatima_sheikh") as CharacterBody3D
	ictrl.npc_triggered.emit(fatima)
	await _wait_frames(3)
	conv_ui.close()
	await _wait_frames(3)

	var notice := market.get_node("District/inspect_community_noticeboard") as StaticBody3D
	ictrl.interactable_triggered.emit(notice)
	await _wait_frames(3)
	insp_ui._on_collect()
	await _wait_frames(3)
	insp_ui.close()
	await _wait_frames(3)
	var m1_done: bool = market.backend_adapter.get_mission_snapshot()["completed_missions"].has("mission_1_voices_of_old_market")

	# Mission 2: Blocked Drain -> Construction Materials -> Blueprint (comparison)
	var drain := market.get_node("District/inspect_blocked_drain") as StaticBody3D
	ictrl.interactable_triggered.emit(drain)
	await create_timer(.58).timeout
	ictrl.interactable_triggered.emit(drain)
	await _wait_frames(2)
	insp_ui._on_collect()
	insp_ui.close()
	await _wait_frames(2)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(-5.8, 0.30, 22.8), Vector3(-7.4, 0.55, 22.8))
	await _wait_frames(4)
	var mat_item := market.get_node("District/inspect_construction_materials") as StaticBody3D
	ictrl.interactable_triggered.emit(mat_item)
	await _wait_frames(3)
	await _capture("01_construction_inspection.png")
	for i in range(40):
		var key := InputEventKey.new()
		key.physical_keycode = KEY_LEFT
		key.pressed = true
		Input.parse_input_event(key)
		await process_frame
	var record := InputEventKey.new()
	record.physical_keycode = KEY_E
	record.pressed = true
	Input.parse_input_event(record)
	await process_frame
	insp_ui._on_collect()
	insp_ui.close()
	await _wait_frames(3)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(-0.35, 0.30, 41.8), Vector3(-0.35, 1.12, 43.2))
	await _wait_frames(4)
	var bp_item := market.get_node("District/inspect_municipal_blueprint") as StaticBody3D
	ictrl.interactable_triggered.emit(bp_item)
	await _wait_frames(3)
	await _capture("02_blueprint_comparison.png")
	insp_ui._on_collect()
	insp_ui.close()
	await _wait_frames(3)
	var m2_done: bool = market.backend_adapter.get_mission_snapshot()["completed_missions"].has("mission_2_beneath_the_surface")

	# Mission 3: Nair -> File #409 -> Confront Bhalerao with Blueprint
	var nair := npc_mgr.get_npc("chief_engineer_nair") as CharacterBody3D
	ictrl.npc_triggered.emit(nair)
	await _wait_frames(2)
	conv_ui.close()
	await _wait_frames(2)

	var rec_item := market.get_node("District/inspect_historical_record") as StaticBody3D
	ictrl.interactable_triggered.emit(rec_item)
	await create_timer(.58).timeout
	ictrl.interactable_triggered.emit(rec_item)
	await _wait_frames(2)
	insp_ui._on_collect()
	insp_ui.close()
	await _wait_frames(2)

	var bhalerao := npc_mgr.get_npc("bhalerao") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, bhalerao.global_position + Vector3(1.8, 0.0, 0.2), bhalerao.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(4)
	ictrl.npc_triggered.emit(bhalerao)
	await _wait_frames(3)
	conv_ui.evidence_presented.emit("bhalerao", "municipal_drainage_blueprint")
	await _wait_frames(4)
	await _capture("03_bhalerao_evidence_confrontation.png")
	conv_ui.close()
	await _wait_frames(3)
	var m3_done: bool = market.backend_adapter.get_mission_snapshot()["completed_missions"].has("mission_3_price_of_progress")

	# Journal check
	market._enter_modal()
	jour_ui.open()
	await _wait_frames(4)
	await _capture("04_journal_progress.png")
	jour_ui.close()
	await _wait_frames(3)

	# Final Decision
	var ready_before: bool = market.backend_adapter.is_decision_ready()
	market._open_decision_ui()
	await _wait_frames(4)
	await _capture("05_final_decision_options.png")
	dec_ui.decision_selected.emit("mandate_corrective_work")
	await _wait_frames(4)
	await _capture("06_decision_summary.png")
	var dup_dec_empty: bool = market.backend_adapter.submit_final_decision("halt_and_audit").is_empty()
	dec_ui.close()
	await _wait_frames(3)

	var controls_ok: bool = player.controls_enabled
	print("VALIDATE_3B_NORMAL: m1=", m1_done, " m2=", m2_done, " m3=", m3_done, " ready=", ready_before, " dup_dec=", dup_dec_empty, " decision_id=", completion_payload[0].get("decision_id", ""), " controls=", controls_ok)

	root.remove_child(market)
	market.queue_free()
	await _wait_frames(4)
	return m1_done and m2_done and m3_done and ready_before and dup_dec_empty and completion_payload[0].get("decision_id", "") == "mandate_corrective_work" and controls_ok

func _test_alternative_order() -> bool:
	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(market)
	await _wait_frames(6)

	var ba: Node = market.backend_adapter
	# Collect blueprint & construction materials BEFORE Mission 1 finishes
	ba.report_evidence_discovered("municipal_drainage_blueprint")
	ba.report_evidence_discovered("construction_material_sample")
	var disc_early: bool = ba.get_mission_snapshot()["discrepancy_found"]
	var m1_still_active: bool = ba.get_mission_snapshot()["active_mission"] == "mission_1_voices_of_old_market"

	# Now finish Mission 1
	ba.report_evidence_discovered("community_drainage_complaint")
	ba.request_npc_interaction("fatima_sheikh")
	var m1_done: bool = ba.get_mission_snapshot()["completed_missions"].has("mission_1_voices_of_old_market")

	# Collecting blocked_drain_rubble should immediately complete Mission 2 using pre-collected blueprint & materials!
	ba.report_evidence_discovered("blocked_drain_rubble")
	var m2_done: bool = ba.get_mission_snapshot()["completed_missions"].has("mission_2_beneath_the_surface")

	print("VALIDATE_3B_ALT: early_discrepancy=", disc_early, " m1_active_before=", m1_still_active, " m1_done=", m1_done, " m2_done=", m2_done)
	root.remove_child(market)
	market.queue_free()
	await _wait_frames(3)
	return disc_early and m1_still_active and m1_done and m2_done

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
