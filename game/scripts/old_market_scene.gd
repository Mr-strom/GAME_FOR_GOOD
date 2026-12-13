extends Node3D

## Playable Experience Upgrade B Old Market (1996 Chandrapur) controller.
## Connects expanded district, 3-tier NPCs, spatial voice playback, traffic,
## raycast interaction, conversation/evidence presentation, journal, and ruling UI.

const WARD_TOOLS := preload("res://scripts/ward04_tools.gd")
const NPC_MANAGER := preload("res://scripts/npc_manager.gd")
const TRAFFIC_MANAGER := preload("res://scripts/old_market_traffic.gd")
const ENV_ANIM := preload("res://scripts/old_market_env_anim.gd")
const MOCK_BACKEND := preload("res://scripts/investigation/mock_backend_adapter.gd")
const JOURNAL_STATE := preload("res://scripts/investigation/investigation_journal_state.gd")
const INTERACTION_CTRL := preload("res://scripts/investigation/interaction_controller.gd")
const CONVERSATION_UI := preload("res://scripts/investigation/conversation_ui.gd")
const INSPECTION_UI := preload("res://scripts/investigation/inspection_ui.gd")
const JOURNAL_UI := preload("res://scripts/investigation/journal_ui.gd")
const DECISION_UI := preload("res://scripts/investigation/decision_ui.gd")
const VOICE_PLAYER := preload("res://scripts/investigation/npc_voice_player.gd")

@onready var player = $Player
@onready var district = $District
@onready var hud: CanvasLayer = $HUD
@onready var fade: ColorRect = $HUD/Fade
@onready var title_label: Label = $HUD/Title
@onready var objective_label: Label = $HUD/Objective
@onready var controls_label: Label = $HUD/Controls
@onready var interact_prompt: Label = $HUD/InteractPrompt

var npc_manager: Node3D
var traffic_manager: Node3D
var env_anim: Node3D
var backend_adapter: Node
var journal_state
var interaction_ctrl: Node
var voice_player: AudioStreamPlayer3D
var ward_tools: Node3D

var conversation_ui: Control
var inspection_ui: Control
var journal_ui: Control
var decision_ui: Control
var toast_label: Label
var bark_label: Label
var _toast_tween: Tween
var _bark_tween: Tween
var _last_completed_count := 0
var _conversation_lens: Tween
var _conversation_rest := Vector2.ZERO
var _conversation_framed := false

func _ready() -> void:
	player.add_to_group("player")
	var quality := Node3D.new()
	quality.name = "Quality"
	quality.set_script(preload("res://scripts/room_quality.gd"))
	add_child(quality)

	npc_manager = Node3D.new()
	npc_manager.name = "NPCManager"
	npc_manager.set_script(NPC_MANAGER)
	add_child(npc_manager)

	traffic_manager = Node3D.new()
	traffic_manager.name = "TrafficManager"
	traffic_manager.set_script(TRAFFIC_MANAGER)
	add_child(traffic_manager)
	traffic_manager.setup_traffic(player)

	env_anim = Node3D.new()
	env_anim.name = "EnvAnimations"
	env_anim.set_script(ENV_ANIM)
	add_child(env_anim)
	env_anim.setup_animations(district, district.mats.drain_water_mat)

	backend_adapter = Node.new()
	backend_adapter.name = "BackendAdapter"
	backend_adapter.set_script(MOCK_BACKEND)
	add_child(backend_adapter)

	voice_player = AudioStreamPlayer3D.new()
	voice_player.name = "NpcVoicePlayer"
	voice_player.set_script(VOICE_PLAYER)
	add_child(voice_player)
	voice_player.voice_started.connect(_on_voice_started)
	voice_player.voice_finished.connect(_on_voice_finished)

	journal_state = JOURNAL_STATE.new()
	journal_state.apply_mission_snapshot(backend_adapter.get_mission_snapshot())
	backend_adapter.objective_updated.connect(_on_objective_updated)
	backend_adapter.mission_updated.connect(_on_mission_updated)
	backend_adapter.location_discovered.connect(_on_location_discovered)

	interaction_ctrl = Node.new()
	interaction_ctrl.name = "InteractionController"
	interaction_ctrl.set_script(INTERACTION_CTRL)
	add_child(interaction_ctrl)
	interaction_ctrl.setup(player, interact_prompt)
	interaction_ctrl.npc_triggered.connect(_on_npc_triggered)
	interaction_ctrl.interactable_triggered.connect(_on_interactable_triggered)

	_build_investigation_uis()
	ward_tools = WARD_TOOLS.new()
	ward_tools.name = "WardTools"
	add_child(ward_tools)
	ward_tools.setup(self)
	ward_tools.inspection_confirmed.connect(_on_interactable_triggered)
	_refresh_objective_hud()

	controls_label.text = "WASD Move   •   Mouse Look   •   E Interact   •   J / Tab Journal   •   Esc Cursor   •   F8 Quality"
	player.set_controls(true)
	fade.color.a = 1.0
	var fade_in := create_tween()
	fade_in.tween_property(fade, "color:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)

	title_label.modulate.a = 1.0
	var title_fade := create_tween()
	title_fade.tween_interval(3.2)
	title_fade.tween_property(title_label, "modulate:a", 0.0, 1.0)

	await get_tree().create_timer(6.0).timeout
	if is_instance_valid(controls_label):
		controls_label.hide()

func _build_investigation_uis() -> void:
	conversation_ui = CONVERSATION_UI.new()
	conversation_ui.name = "ConversationUI"
	conversation_ui.question_submitted.connect(_on_question_submitted)
	conversation_ui.evidence_presented.connect(_on_evidence_presented)
	conversation_ui.decision_requested.connect(_open_decision_ui)
	conversation_ui.conversation_closed.connect(_on_conversation_closed)
	hud.add_child(conversation_ui)

	inspection_ui = INSPECTION_UI.new()
	inspection_ui.name = "InspectionUI"
	inspection_ui.collect_requested.connect(_on_collect_evidence)
	inspection_ui.inspection_closed.connect(_on_modal_closed)
	hud.add_child(inspection_ui)

	journal_ui = JOURNAL_UI.new()
	journal_ui.name = "JournalUI"
	journal_ui.bind_state(journal_state)
	journal_ui.journal_closed.connect(_on_modal_closed)
	hud.add_child(journal_ui)

	decision_ui = DECISION_UI.new()
	decision_ui.name = "DecisionUI"
	decision_ui.decision_selected.connect(_on_decision_selected)
	decision_ui.decision_closed.connect(_on_modal_closed)
	hud.add_child(decision_ui)

	toast_label = Label.new()
	toast_label.name = "Toast"
	toast_label.visible = false
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toast_label.position += Vector2(-390, 56)
	toast_label.custom_minimum_size = Vector2(350, 32)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toast_label.add_theme_font_size_override("font_size", 15)
	toast_label.add_theme_color_override("font_color", Color(0.65, 0.90, 0.80))
	toast_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hud.add_child(toast_label)

	bark_label = Label.new()
	bark_label.name = "AmbientBark"
	bark_label.visible = false
	bark_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bark_label.offset_top = -175
	bark_label.offset_bottom = -132
	bark_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bark_label.add_theme_font_size_override("font_size", 16)
	bark_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.84))
	bark_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	hud.add_child(bark_label)

func _on_npc_triggered(npc: CharacterBody3D) -> void:
	# Tier 3 pedestrians: lightweight non-blocking greeting + brief turn without locking player controls
	if npc.interaction_tier == "pedestrian":
		npc.apply_action({"type": "bark"}, player)
		var bark: Dictionary = backend_adapter.get_pedestrian_bark(npc.npc_id)
		_show_bark("Citizen: \"%s\"" % String(bark.get("text", "Good morning, officer.")))
		return

	_enter_modal()
	_frame_speaker(npc)
	npc_manager.request_interaction(npc.npc_id, player)
	var resp: Dictionary = backend_adapter.request_npc_interaction(npc.npc_id)
	var speaker := String(resp.get("display_name", npc.display_name))
	var role_lbl := String(resp.get("role", npc.role))
	var text := String(resp.get("text", npc.greeting_line))
	var suggestions: Array[String] = backend_adapter.get_suggested_questions(npc.npc_id)
	var show_ruling: bool = (npc.npc_id == "chief_engineer_nair" and backend_adapter.is_decision_ready())
	if npc.interaction_tier == "story":
		journal_state.register_character(npc.npc_id, speaker, role_lbl, String(resp.get("summary", "")))
	conversation_ui.open_conversation(npc.npc_id, speaker, role_lbl, text, suggestions, journal_state.collected_evidence, show_ruling, npc.interaction_tier)
	voice_player.play_from_response(npc.npc_id, npc, resp)

func _on_question_submitted(npc_id: String, text: String, req_seq: int) -> void:
	voice_player.stop_voice()
	conversation_ui.set_status("THINKING...")
	var resp: Dictionary = await backend_adapter.submit_player_dialogue(npc_id, text)
	if not conversation_ui.is_active_for(npc_id, req_seq):
		return
	var npc: CharacterBody3D = npc_manager.get_npc(npc_id)
	var speaker: String = npc.display_name if npc else npc_id
	conversation_ui.append_reply(speaker, String(resp.get("text", "No reply received. You can try again.")), req_seq)
	if not voice_player.play_from_response(npc_id, npc, resp):
		conversation_ui.set_status("LISTENING")

func _on_evidence_presented(npc_id: String, evidence_id: String) -> void:
	voice_player.stop_voice()
	var request_seq: int = conversation_ui.begin_reply()
	var resp: Dictionary = await backend_adapter.present_evidence_to_npc(npc_id, evidence_id)
	if not conversation_ui.is_active_for(npc_id, request_seq):
		return
	var npc: CharacterBody3D = npc_manager.get_npc(npc_id)
	var speaker: String = npc.display_name if npc else npc_id
	conversation_ui.append_reply(speaker, String(resp.get("text", "No reply received. You can try again.")), request_seq)
	if not voice_player.play_from_response(npc_id, npc, resp):
		conversation_ui.set_status("LISTENING")

func _frame_speaker(npc: CharacterBody3D) -> void:
	if npc.interaction_tier != "story":
		return
	var camera: Camera3D = player.camera
	var to_head := npc.global_position + Vector3(0.0,1.61,0.0) - camera.global_position
	var pitch := atan2(to_head.y, Vector2(to_head.x,to_head.z).length())
	_conversation_rest = Vector2(camera.rotation.x, camera.fov)
	_conversation_framed = true
	_conversation_lens = create_tween().set_parallel()
	_conversation_lens.tween_property(camera, "rotation:x", pitch, .22).set_trans(Tween.TRANS_SINE)
	_conversation_lens.tween_property(camera, "fov", maxf(62.0,camera.fov-10.0), .22).set_trans(Tween.TRANS_SINE)

func _on_conversation_closed(npc_id: String) -> void:
	if _conversation_framed:
		if _conversation_lens:
			_conversation_lens.kill()
		player.camera.rotation.x = _conversation_rest.x
		player.camera.fov = _conversation_rest.y
		_conversation_framed = false
	voice_player.stop_voice()
	if npc_id != "":
		npc_manager.end_interaction(npc_id)
		backend_adapter.end_npc_interaction(npc_id)
	_on_modal_closed()

func _on_voice_started(npc_id: String) -> void:
	if conversation_ui.visible:
		conversation_ui.set_status("SPEAKING")
	var npc: CharacterBody3D = npc_manager.get_npc(npc_id)
	if npc:
		npc.set_voice_active(true)
		npc.apply_action({"type": "talk"}, player)

func _on_voice_finished(npc_id: String) -> void:
	var npc: CharacterBody3D = npc_manager.get_npc(npc_id)
	if npc:
		npc.set_voice_active(false)
	if conversation_ui.visible:
		conversation_ui.set_status("LISTENING")
		if npc:
			npc.apply_action({"type": "listen"}, player)

func _on_interactable_triggered(item: StaticBody3D) -> void:
	if ward_tools.use(item):
		return
	var eid := String(item.evidence_id)
	var entry: Dictionary = backend_adapter.request_evidence_inspection(eid)
	if entry.is_empty():
		return
	var comp_note := ""
	if eid == "construction_material_sample":
		if journal_state.has_evidence("municipal_drainage_blueprint"):
			comp_note = "COMPARISON FACT: Measured site pipe diameter (~300 mm) is smaller than Blueprint CMC/W4/1995-B (450 mm)."
		else:
			comp_note = "FIELD MEASUREMENT: Stacked concrete pipes measure ~300 mm diameter. Cross-check against the Municipal Blueprint."
	elif eid == "municipal_drainage_blueprint":
		if journal_state.has_evidence("construction_material_sample"):
			comp_note = "COMPARISON FACT: Blueprint mandates 450 mm culverts—contradicts the ~300 mm pipes observed at Bhalerao's site."
	_enter_modal()
	inspection_ui.open_inspection(entry, item.inspection_mode, journal_state.has_evidence(eid), comp_note, ward_tools.pipe_measured())

func _on_collect_evidence(evidence_id: String) -> void:
	if journal_state.has_evidence(evidence_id):
		return
	var entry: Dictionary = backend_adapter.request_evidence_inspection(evidence_id)
	if entry.is_empty():
		return
	if backend_adapter.report_evidence_discovered(evidence_id, entry):
		journal_state.add_evidence(entry)
		inspection_ui.acknowledge_collection()
		_show_toast("Evidence Collected: %s" % String(entry.get("title", evidence_id)))

func _on_location_discovered(location_id: String, label: String, hint_note: String) -> void:
	if journal_state.register_location(location_id, label, hint_note):
		_show_toast("Location Noted: %s" % label)

func _on_objective_updated(_text: String) -> void:
	_refresh_objective_hud()
	_show_toast("Objective Updated")

func _on_mission_updated(snap: Dictionary) -> void:
	journal_state.apply_mission_snapshot(snap)
	_refresh_objective_hud()
	var comp_count: int = (snap.get("completed_missions", []) as Array).size()
	if comp_count > _last_completed_count:
		_last_completed_count = comp_count
		_show_toast("Mission Completed (%d / 3)" % comp_count)

func _open_decision_ui() -> void:
	_enter_modal()
	decision_ui.open_decisions(backend_adapter.DECISIONS)

func _on_decision_selected(decision_id: String) -> void:
	var payload: Dictionary = backend_adapter.submit_final_decision(decision_id)
	if not payload.is_empty():
		decision_ui.show_summary(payload)

func _refresh_objective_hud() -> void:
	objective_label.text = "%s  •  %s   [J] Journal" % [journal_state.active_mission_title, journal_state.current_objective]

func _show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.modulate.a = 1.0
	toast_label.show()
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.8)

func _show_bark(msg: String) -> void:
	bark_label.text = msg
	bark_label.modulate.a = 1.0
	bark_label.show()
	if _bark_tween and _bark_tween.is_valid():
		_bark_tween.kill()
	_bark_tween = create_tween()
	_bark_tween.tween_interval(2.8)
	_bark_tween.tween_property(bark_label, "modulate:a", 0.0, 0.6)

func _enter_modal() -> void:
	if bark_label:
		bark_label.hide()
	player.set_controls(false)
	interaction_ctrl.set_locked(true)

func _on_modal_closed() -> void:
	interaction_ctrl.set_locked(false)
	player.set_controls(true)

func _unhandled_input(event: InputEvent) -> void:
	if ward_tools and ward_tools.active():
		return
	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.physical_keycode == KEY_J or event.physical_keycode == KEY_TAB:
			if conversation_ui.visible or inspection_ui.visible or decision_ui.visible:
				return
			get_viewport().set_input_as_handled()
			if journal_ui.visible:
				journal_ui.close()
			else:
				_enter_modal()
				journal_ui.open()
		elif event.physical_keycode == KEY_F and backend_adapter.is_decision_ready():
			if conversation_ui.visible or inspection_ui.visible or journal_ui.visible or decision_ui.visible:
				return
			get_viewport().set_input_as_handled()
			_open_decision_ui()
