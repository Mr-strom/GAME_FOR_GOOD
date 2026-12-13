extends SceneTree

class DelayedReply extends "res://scripts/investigation/mock_backend_adapter.gd":
	var request_count := 0
	func present_evidence_to_npc(npc_id: String, evidence_id: String) -> Dictionary:
		request_count += 1
		await get_tree().create_timer(.35).timeout
		return super.present_evidence_to_npc(npc_id, evidence_id)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var market := (load("res://scenes/phase2/old_market.tscn") as PackedScene).instantiate()
	root.add_child(market)
	await create_timer(1.25).timeout
	var delayed := DelayedReply.new()
	market.add_child(delayed)
	market.backend_adapter = delayed
	market._on_collect_evidence("municipal_drainage_blueprint")
	var npc: CharacterBody3D = market.npc_manager.get_npc("bhalerao")
	var p: CharacterBody3D = market.player
	var cam := p.get_node("Camera") as Camera3D
	p.set_process_unhandled_input(false)
	p.global_position = npc.global_position + Vector3(1.8,0,.2)
	p.look_at(Vector3(npc.global_position.x,p.global_position.y,npc.global_position.z))
	cam.look_at(npc.global_position + Vector3(0,1.35,0))
	await create_timer(.1).timeout
	await tap(KEY_E)
	var ui = market.conversation_ui
	if not ui.visible:
		print("FAIL Bhalerao did not open")
		quit(1)
		return
	ui._on_present_evidence()
	ui._on_present_evidence()
	var blocked: bool = ui._awaiting_response and delayed.request_count == 1 and ui._present_btn.disabled
	await tap(KEY_ESCAPE)
	await tap(KEY_E)
	await create_timer(.45).timeout
	var kept_new: bool = ui.visible and not ui._body_lbl.text.contains("The 450 mm stock was delayed")
	await tap(KEY_ESCAPE)
	var controls: bool = p.get("controls_enabled")
	var passed: bool = blocked and kept_new and controls
	print("EVIDENCE_ASYNC duplicate_guard=",blocked," stale_reply_ignored=",kept_new," controls_restored=",controls)
	market.queue_free()
	await process_frame
	quit(0 if passed else 1)

func tap(key: Key) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
