extends SceneTree

## Experience Upgrade B (Phase 4B) real input-pipeline validation & screenshot capture.
## Verifies:
## 1. Story NPC conversation (fatima_sheikh) + spatial 3D voice + dynamic suggestions + Esc stop
## 2. Evidence presentation to bhalerao + voice clip
## 3. Tier 2 community NPCs + organic location discovery (no false mission evidence)
## 4. Tier 3 pedestrian non-blocking greeting bark
## 5. Delayed/error response resilience, duplicate-submit guard & late-response cancellation
## 6. Investigation journal + discovered locations
## 7. Populated Old Market + expanded area FPS measurement

const OUT_DIR := "res://../docs/phase_4b"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(market)
	await create_timer(1.3).timeout

	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var npc_mgr := market.get_node("NPCManager")
	var conv_ui := market.get_node("HUD/ConversationUI")
	var jour_ui := market.get_node("HUD/JournalUI")
	var bark_lbl := market.get_node("HUD/AmbientBark") as Label
	var voice_player := market.voice_player as AudioStreamPlayer3D
	var backend = market.backend_adapter
	var journal_state = market.journal_state

	# 1. Story NPC: Fatima Sheikh + spatial voice + dynamic suggestions + free text + Esc stop
	var fatima := npc_mgr.get_npc("fatima_sheikh") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, fatima.global_position + Vector3(-1.7, 0.0, 0.25), fatima.global_position + Vector3(0.0, 1.38, 0.0))
	await _wait_frames(5)
	await _tap_key(KEY_E)
	await _wait_frames(5)

	var story_open: bool = conv_ui.visible and not player.controls_enabled
	var voice_started: bool = voice_player.playing
	var dyn_questions: int = conv_ui._suggest_row.get_child_count()
	await _capture("01_story_npc_conversation.png")

	# Free-text question via real key events
	for ch in [[KEY_W, 119], [KEY_H, 104], [KEY_Y, 121]]:
		await _tap_key(ch[0], ch[1])
	await _tap_key(KEY_ENTER)
	await _wait_frames(4)
	await _tap_key(KEY_ESCAPE)
	await _wait_frames(4)
	var esc_stopped_voice: bool = (not conv_ui.visible) and (not voice_player.playing) and player.controls_enabled
	print("4B_TEST_1_STORY: open=", story_open, " voice=", voice_started, " suggestions=", dyn_questions, " esc_stop=", esc_stopped_voice)

	# 2. Collect evidence & present to Bhalerao
	market._on_collect_evidence("community_drainage_complaint")
	market._on_collect_evidence("blocked_drain_rubble")
	market._on_collect_evidence("municipal_drainage_blueprint")

	var bhalerao := npc_mgr.get_npc("bhalerao") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, bhalerao.global_position + Vector3(0.2, 0.0, 1.75), bhalerao.global_position + Vector3(0.0, 1.38, 0.0))
	await _wait_frames(5)
	await _tap_key(KEY_E)
	await _wait_frames(5)
	var bhalerao_voice: bool = voice_player.playing
	var presented_ok := false
	if conv_ui._ev_ids.size() > 0:
		conv_ui._ev_select.select(0)
		conv_ui._on_present_evidence()
		await _wait_frames(5)
		presented_ok = conv_ui._body_lbl.text.length() > 20
	await _capture("02_bhalerao_confrontation.png")
	await _tap_key(KEY_ESCAPE)
	await _wait_frames(4)
	print("4B_TEST_2_PRESENT: voice=", bhalerao_voice, " presented_ok=", presented_ok)

	# 3. Tier 2 Community NPC + Organic Location Discovery
	var ev_before: int = journal_state.collected_evidence.size()
	var tea := npc_mgr.get_npc("worker_tea_vendor") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, tea.global_position + Vector3(-1.85, 0.0, 0.25), tea.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(5)
	await _tap_key(KEY_E)
	await _wait_frames(5)
	var tier2_ok: bool = conv_ui.visible and (not conv_ui._present_row.visible) and voice_player.playing
	if conv_ui._suggest_row.get_child_count() > 0:
		var btn := conv_ui._suggest_row.get_child(0) as Button
		btn.emit_signal("pressed")
		await _wait_frames(5)
	await _capture("03_community_npc_discovery.png")
	var loc_count: int = journal_state.discovered_locations.size()
	var no_false_ev: bool = journal_state.collected_evidence.size() == ev_before
	await _tap_key(KEY_ESCAPE)
	await _wait_frames(4)
	print("4B_TEST_3_COMMUNITY: tier2_ok=", tier2_ok, " locations=", loc_count, " no_false_ev=", no_false_ev)

	# 4. Tier 3 Pedestrian Non-blocking Bark
	var ped := npc_mgr.get_npc("ped_01") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, ped.global_position + Vector3(0.0, 0.0, 1.85), ped.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	await _wait_frames(4)
	var bark_ok: bool = bark_lbl.visible and (not conv_ui.visible) and player.controls_enabled
	await _capture("04_pedestrian_bark.png")
	print("4B_TEST_4_PEDESTRIAN: bark_ok=", bark_ok)

	# 5. Delayed response, duplicate-submit guard, late cancellation & error fallback
	backend.simulate_delay_sec = 0.25
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, fatima.global_position + Vector3(-1.7, 0.0, 0.25), fatima.global_position + Vector3(0.0, 1.38, 0.0))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	await _wait_frames(3)
	conv_ui._on_submit("Drainage check?")
	await _wait_frames(2)
	var seq1: int = conv_ui._request_seq
	var awaiting_locked: bool = conv_ui._awaiting_response
	conv_ui._on_submit("Duplicate spam")
	var dup_blocked: bool = (conv_ui._request_seq == seq1)
	await _tap_key(KEY_ESCAPE)
	await create_timer(0.35).timeout
	var late_cancelled: bool = (not conv_ui.visible) and (not voice_player.playing)

	backend.simulate_delay_sec = 0.0
	backend.simulate_error = true
	await _tap_key(KEY_E)
	await _wait_frames(3)
	conv_ui._on_submit("Error check")
	await _wait_frames(3)
	var err_fallback: bool = (not conv_ui._awaiting_response) and conv_ui._body_lbl.text.length() > 10
	backend.simulate_error = false
	await _tap_key(KEY_ESCAPE)
	await _wait_frames(3)
	print("4B_TEST_5_RESILIENCE: awaiting=", awaiting_locked, " dup_blocked=", dup_blocked, " late_cancelled=", late_cancelled, " err_fallback=", err_fallback)

	# 6. Journal & Discovered Locations
	await _tap_key(KEY_J)
	await _wait_frames(5)
	var journal_ok: bool = jour_ui.visible and journal_state.discovered_locations.size() > 0
	await _capture("05_journal_locations.png")
	await _tap_key(KEY_ESCAPE)
	await _wait_frames(3)
	print("4B_TEST_6_JOURNAL: journal_ok=", journal_ok)

	# 7. Populated FPS measurement while moving in Old Market + expanded street
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(0.0, 0.30, 8.0), Vector3(0.0, 1.5, -18.0))
	var fps_sum := 0.0
	var fps_min := 999.0
	var samples := 45
	_send_key(KEY_W, true)
	for _i in range(samples):
		await process_frame
		var fps := Engine.get_frames_per_second()
		fps_sum += fps
		if fps > 0.0 and fps < fps_min:
			fps_min = fps
	_send_key(KEY_W, false)
	var fps_avg := fps_sum / float(samples)
	print("4B_TEST_7_PERF: avg_fps=", snappedf(fps_avg, 0.1), " min_fps=", snappedf(fps_min, 0.1))

	var all_ok: bool = story_open and voice_started and dyn_questions >= 2 and esc_stopped_voice \
		and bhalerao_voice and presented_ok and tier2_ok and loc_count > 0 and no_false_ev \
		and bark_ok and awaiting_locked and dup_blocked and late_cancelled and err_fallback and journal_ok
	print("PHASE_4B_VALIDATE: ALL_OK=", all_ok)
	market.queue_free()
	await _wait_frames(4)
	quit(0 if all_ok else 1)

func _place_view(player: CharacterBody3D, cam: Camera3D, pos: Vector3, look_at_pt: Vector3) -> void:
	player.global_position = pos
	var flat_dir := Vector3(look_at_pt.x - pos.x, 0.0, look_at_pt.z - pos.z)
	if flat_dir.length() > 0.01:
		player.rotation.y = atan2(-flat_dir.x, -flat_dir.z)
	var eye := pos + Vector3(0.0, 1.55, 0.0)
	var horiz := Vector2(look_at_pt.x - eye.x, look_at_pt.z - eye.z).length()
	cam.rotation.x = clampf(atan2(look_at_pt.y - eye.y, maxf(horiz, 0.01)), -1.2, 1.2)

func _send_key(keycode: Key, pressed: bool, echo: bool = false, unicode: int = 0) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	ev.echo = echo
	ev.unicode = unicode
	Input.parse_input_event(ev)

func _tap_key(keycode: Key, unicode: int = 0) -> void:
	_send_key(keycode, true, false, unicode)
	await _wait_frames(2)
	_send_key(keycode, false, false, 0)
	await _wait_frames(2)

func _capture(filename: String) -> void:
	await _wait_frames(3)
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + filename))

func _wait_frames(count: int) -> void:
	for _i in range(count):
		await process_frame
