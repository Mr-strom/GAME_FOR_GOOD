extends SceneTree

## Phase 3C real input-pipeline regression test.
## Exercises Input.parse_input_event() (WASD, E, J, Tab, F, F8, Esc, echo, LineEdit typing)
## and verifies the full Phase 1 (F5) -> Old Market -> Missions 1-3 -> Final Ruling flow.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var ok_input := await _test_old_market_real_input()
	var ok_p1 := await _test_full_phase1_to_old_market()
	print("REGRESSION_3C: old_market_input=", ok_input, " phase1_f5=", ok_p1)
	quit(0 if (ok_input and ok_p1) else 1)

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

func _test_old_market_real_input() -> bool:
	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(market)
	await create_timer(1.25).timeout

	var player := market.get_node("Player") as CharacterBody3D
	var cam := player.get_node("Camera") as Camera3D
	var npc_mgr := market.get_node("NPCManager")
	var conv_ui := market.get_node("HUD/ConversationUI")
	var insp_ui := market.get_node("HUD/InspectionUI")
	var jour_ui := market.get_node("HUD/JournalUI")
	var dec_ui := market.get_node("HUD/DecisionUI")

	# 1. Test WASD real input movement
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var p0 := player.global_position
	_send_key(KEY_W, true)
	for _i in range(25):
		await physics_frame
	_send_key(KEY_W, false)
	await _wait_frames(3)
	var walked := p0.distance_to(player.global_position)
	print("REG_3C: Real W movement dist=", snappedf(walked, 0.01))

	# Walk from the road onto the construction-side pavement and municipal plaza.
	var curbs_crossed := true
	for crossing in [
		[Vector3(-3.06, 0.14, 22.75), Vector3(-5.8, 1.83, 22.75)],
		[Vector3(-2.83, 0.14, 32.90), Vector3(-2.83, 1.83, 36.0)],
	]:
		_place_view(player, cam, crossing[0], crossing[1])
		await physics_frame
		_send_key(KEY_W, true)
		for _i in range(85):
			await physics_frame
		_send_key(KEY_W, false)
		await _wait_frames(3)
		var landed := player.global_position
		var crossed: bool = landed.y > 0.24 and landed.distance_to(crossing[0]) > 1.6
		curbs_crossed = curbs_crossed and crossed
		print("REG_3C: Curb crossed=", crossed, " position=", landed)

	# 2. Test F8 quality toggle via real key event
	var b0 := bool(root.get_meta("balanced", false))
	await _tap_key(KEY_F8)
	var b1 := bool(root.get_meta("balanced", false))
	await _tap_key(KEY_F8)
	var f8_ok: bool = (b0 != b1) and (bool(root.get_meta("balanced", false)) == b0)

	# 3. Test J open/close & echo ignore
	_send_key(KEY_J, true, true) # echo=true must be ignored
	await _wait_frames(2)
	_send_key(KEY_J, false)
	var echo_ignored: bool = not jour_ui.visible
	await _tap_key(KEY_J)
	var j_opened: bool = jour_ui.visible and not player.controls_enabled
	await _tap_key(KEY_J)
	var j_closed: bool = (not jour_ui.visible) and player.controls_enabled

	# 4. Test Tab open + Esc close
	await _tap_key(KEY_TAB)
	var tab_opened: bool = jour_ui.visible
	await _tap_key(KEY_ESCAPE)
	var esc_closed: bool = (not jour_ui.visible) and player.controls_enabled
	print("REG_3C: F8=", f8_ok, " echo_ignored=", echo_ignored, " J=", j_opened and j_closed, " Tab/Esc=", tab_opened and esc_closed)

	# 5. Wall occlusion: look at noticeboard through wall & press E
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, Vector3(11.5, 0.30, -2.5), Vector3(6.05, 1.65, -2.5))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	var wall_blocked: bool = not insp_ui.visible

	# 6. Mission 1: Fatima Sheikh via real E + LineEdit typing conflict check + Noticeboard via real E
	var fatima := npc_mgr.get_npc("fatima_sheikh") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, fatima.global_position + Vector3(-1.7, 0.0, 0.2), fatima.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	var conv_opened: bool = conv_ui.visible and not player.controls_enabled
	var pos_before_type := player.global_position
	# Type conflicting keys (w, j, f, e) inside LineEdit + Enter
	for ch in [[KEY_W, 119], [KEY_J, 106], [KEY_F, 102], [KEY_E, 101]]:
		await _tap_key(ch[0], ch[1])
	await _tap_key(KEY_ENTER)
	var no_conflict: bool = (not jour_ui.visible) and (not dec_ui.visible) and pos_before_type.distance_to(player.global_position) < 0.01
	await _tap_key(KEY_ESCAPE)
	var conv_closed: bool = (not conv_ui.visible) and player.controls_enabled
	print("REG_3C: Fatima E=", conv_opened, " typing_safe=", no_conflict, " Esc_close=", conv_closed)

	# Helper to inspect & collect via real E + Esc
	var inspect_and_collect := func(pos: Vector3, look: Vector3) -> bool:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_place_view(player, cam, pos, look)
		await physics_frame
		await physics_frame
		var aimed = market.interaction_ctrl._current_target
		var evidence_id := String(aimed.get("evidence_id")) if aimed else ""
		await _tap_key(KEY_E)
		if market.ward_tools.active():
			await _tap_key(KEY_E) # Misaligned measurement must not open evidence.
			if insp_ui.visible:
				return false
			for _step in range(40):
				await _tap_key(KEY_LEFT)
			await _tap_key(KEY_E)
		elif evidence_id in ["blocked_drain_rubble", "historical_approval_record"] and not insp_ui.visible:
			if market.journal_state.has_evidence(evidence_id):
				return false
			await create_timer(.58).timeout
			await _tap_key(KEY_E)
		if not insp_ui.visible:
			var ic := market.get_node("InteractionController")
			print("REG_3C_MISS at ", pos, " target=", ic._current_target, " collider=", ic._ray.get_collider())
			return false
		insp_ui._on_collect()
		if not market.journal_state.has_evidence(evidence_id):
			return false
		await _wait_frames(2)
		await _tap_key(KEY_ESCAPE)
		return (not insp_ui.visible) and player.controls_enabled

	var got_notice: bool = await inspect_and_collect.call(Vector3(4.6, 0.30, -2.5), Vector3(6.05, 1.65, -2.5))
	var got_drain: bool = await inspect_and_collect.call(Vector3(-3.1, 0.16, 10.6), Vector3(-4.50, 0.35, 10.6))
	var got_mat: bool = await inspect_and_collect.call(Vector3(-5.8, 0.30, 22.8), Vector3(-7.4, 0.55, 22.8))
	var got_bp: bool = await inspect_and_collect.call(Vector3(-0.35, 0.30, 41.8), Vector3(-0.35, 1.12, 43.2))

	# Nair via real E + Esc
	var nair := npc_mgr.get_npc("chief_engineer_nair") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, nair.global_position + Vector3(0.0, 0.0, -1.6), nair.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	var nair_open := bool(conv_ui.visible and conv_ui._npc_id == "chief_engineer_nair")
	print("REG_3C Nair=", nair_open, " target=", market.interaction_ctrl._current_target)
	await _tap_key(KEY_ESCAPE)

	var got_rec: bool = await inspect_and_collect.call(Vector3(0.35, 0.30, 41.8), Vector3(0.46, 1.13, 42.94))

	# Bhalerao via real E + present blueprint + Esc
	var bhalerao := npc_mgr.get_npc("bhalerao") as CharacterBody3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_place_view(player, cam, bhalerao.global_position + Vector3(1.8, 0.0, 0.2), bhalerao.global_position + Vector3(0.0, 1.35, 0.0))
	await _wait_frames(4)
	await _tap_key(KEY_E)
	print("REG_3C Bhalerao=", conv_ui.visible, " id=",conv_ui._npc_id," target=",market.interaction_ctrl._current_target)
	conv_ui.evidence_presented.emit("bhalerao", "municipal_drainage_blueprint")
	await _wait_frames(3)
	await _tap_key(KEY_ESCAPE)

	# 7. Open DecisionUI via real F key, submit ruling, close via Esc
	await _tap_key(KEY_F)
	var dec_opened: bool = dec_ui.visible
	dec_ui.decision_selected.emit("halt_and_audit")
	await _wait_frames(3)
	await _tap_key(KEY_ESCAPE)
	var dec_closed: bool = (not dec_ui.visible) and player.controls_enabled

	var snap: Dictionary = market.backend_adapter.get_mission_snapshot()
	print("REG_3C: items=", [got_notice, got_drain, got_mat, got_bp, got_rec], " missions=", snap["completed_missions"].size(), " dec=", dec_opened and dec_closed, " final=", snap["final_decision"])

	root.remove_child(market)
	market.queue_free()
	await _wait_frames(4)
	return walked > 0.3 and curbs_crossed and f8_ok and echo_ignored and j_opened and j_closed and tab_opened and esc_closed and wall_blocked and conv_opened and no_conflict and conv_closed and got_notice and got_drain and got_mat and got_bp and got_rec and snap["completed_missions"].size() == 3 and dec_opened and dec_closed and snap["final_decision"] == "halt_and_audit"

func _test_full_phase1_to_old_market() -> bool:
	var p1 := (load("res://scenes/phase1/phase1.tscn") as PackedScene).instantiate()
	root.add_child(p1)
	await _wait_frames(6)
	# Advance 2026 room -> opening -> CHRONICLE (real E) -> travel -> 1996 room -> Old Market
	p1.room.opening_cinematic_requested.emit()
	await _wait_frames(4)
	p1._cinematic_finished() # opening -> CHRONICLE
	await _wait_frames(4)
	await _tap_key(KEY_E) # real E on CHRONICLE -> reconstruction -> travel
	await create_timer(0.8).timeout
	p1._cinematic_finished() # travel -> ROOM_1996
	await _wait_frames(4)
	p1.room.old_market_requested.emit()
	await _wait_frames(6)
	var market := p1.get_node_or_null("OldMarket")
	var ok: bool = market != null and market.player.controls_enabled
	print("REG_3C_P1: OldMarket loaded=", market != null, " controls=", ok)
	root.remove_child(p1)
	p1.queue_free()
	await _wait_frames(3)
	return ok

func _place_view(player: CharacterBody3D, cam: Camera3D, pos: Vector3, look_target: Vector3) -> void:
	player.global_position = pos
	player.look_at(Vector3(look_target.x, pos.y, look_target.z), Vector3.UP)
	cam.look_at(look_target, Vector3.UP)

func _wait_frames(count: int) -> void:
	for _i in range(count):
		await process_frame
