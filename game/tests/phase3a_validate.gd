extends SceneTree

## Phase 3A Forward+ validation & screenshot capture for physical interaction,
## NPC conversation UI, document/drain inspection, duplicate-prevention, and journal UI.

const OUT_DIR := "res://../docs/phase_3a"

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
	var ictrl := market.get_node("InteractionController")
	var prompt := market.get_node("HUD/InteractPrompt") as Label
	var conv_ui := market.get_node("HUD/ConversationUI")
	var insp_ui := market.get_node("HUD/InspectionUI")
	var jour_ui := market.get_node("HUD/JournalUI")

	# 1. Wall-blocking check: look at noticeboard from behind the East building wall (X = 11.5)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(11.5, 0.30, -2.5), Vector3(6.05, 1.65, -2.5))
	await _wait_frames(5)
	var blocked_prompt := prompt.visible
	print("VALIDATE_3A: Wall-blocked prompt visible (expect false)=", blocked_prompt)

	# 2. Approach Fatima Sheikh & open Conversation UI
	var fatima := npc_mgr.get_npc("fatima_sheikh") as CharacterBody3D
	_place_view(player, cam, fatima.global_position + Vector3(-1.7, 0.0, 0.2), fatima.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(5)
	print("VALIDATE_3A: Fatima prompt=", prompt.text, " visible=", prompt.visible)
	var req_sig := [0]
	var end_sig := [0]
	npc_mgr.npc_interaction_requested.connect(func(_id): req_sig[0] += 1)
	npc_mgr.npc_interaction_ended.connect(func(_id): end_sig[0] += 1)

	ictrl.npc_triggered.emit(fatima)
	await _wait_frames(4)
	conv_ui._on_submit("Where is the blocked drain?")
	await _wait_frames(4)
	await _capture("01_npc_conversation.png")
	conv_ui.close()
	await _wait_frames(4)
	print("VALIDATE_3A: Conv signals req=", req_sig[0], " end=", end_sig[0], " controls_restored=", player.controls_enabled)

	# 3. Inspect Blocked Drain & collect evidence + verify duplicate prevention + objective update
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(-3.1, 0.16, 10.6), Vector3(-4.50, 0.35, 10.6))
	await _wait_frames(5)
	print("VALIDATE_3A: Drain prompt=", prompt.text, " visible=", prompt.visible)
	var drain_item := market.get_node("District/inspect_blocked_drain") as StaticBody3D
	ictrl.interactable_triggered.emit(drain_item)
	await create_timer(.58).timeout
	ictrl.interactable_triggered.emit(drain_item)
	await _wait_frames(4)
	await _capture("02_drain_inspection.png")
	insp_ui._on_collect()
	await _wait_frames(4)
	var dup_ok: bool = not market.backend_adapter.report_evidence_discovered("blocked_drain_rubble")
	print("VALIDATE_3A: Duplicate prevented=", dup_ok, " objective=", market.journal_state.current_objective)
	insp_ui.close()
	await _wait_frames(4)

	# 4. Inspect Municipal Engineering Blueprint
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(-0.35, 0.30, 41.8), Vector3(-0.35, 1.12, 43.2))
	await _wait_frames(5)
	print("VALIDATE_3A: Blueprint prompt=", prompt.text, " visible=", prompt.visible)
	var bp_item := market.get_node("District/inspect_municipal_blueprint") as StaticBody3D
	ictrl.interactable_triggered.emit(bp_item)
	await _wait_frames(4)
	await _capture("03_document_blueprint.png")
	insp_ui._on_collect()
	await _wait_frames(3)
	insp_ui.close()
	await _wait_frames(4)

	# 5. Open Investigation Journal & verify collected evidence + character
	market._enter_modal()
	jour_ui.open()
	await _wait_frames(5)
	await _capture("04_investigation_journal.png")
	var ev_count: int = market.journal_state.collected_evidence.size()
	var ch_count: int = market.journal_state.known_characters.size()
	jour_ui.close()
	await _wait_frames(4)
	var controls_ok: bool = player.controls_enabled
	print("VALIDATE_3A: Journal ev=", ev_count, " chars=", ch_count, " controls_restored=", controls_ok)

	# 6. Verify Phase 1 transition still works
	root.remove_child(market)
	market.queue_free()
	await _wait_frames(4)
	var p1 := (load("res://scenes/phase1/phase1.tscn") as PackedScene).instantiate()
	root.add_child(p1)
	await _wait_frames(4)
	p1.stage = p1.Stage.ROOM_1996
	p1._reach_boundary()
	await _wait_frames(6)
	print("VALIDATE_3A: Phase1 transition -> OldMarket present=", p1.has_node("OldMarket"))

	var ok: bool = (not blocked_prompt) and req_sig[0] == 1 and end_sig[0] == 1 and dup_ok and ev_count == 2 and ch_count == 1 and controls_ok and p1.has_node("OldMarket")
	quit(0 if ok else 1)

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
