extends PanelContainer

## Cinematic 1996 NPC conversation ribbon supporting:
## - Unobtrusive bottom-third framing (keeps speaking NPC visible)
## - Speaking / Listening / Thinking status indicator
## - Duplicate-request prevention & late-response cancellation
## - Contextual suggested questions, free-text input, and evidence presentation

signal question_submitted(npc_id: String, text: String, req_seq: int)
signal evidence_presented(npc_id: String, evidence_id: String)
signal decision_requested
signal conversation_closed(npc_id: String)

var _npc_id := ""
var _tier := "story"
var _awaiting_response := false
var _request_seq := 0

var _name_lbl: Label
var _status_lbl: Label
var _role_lbl: Label
var _body_lbl: RichTextLabel
var _suggest_row: HBoxContainer
var _present_row: HBoxContainer
var _ev_select: OptionButton
var _ev_ids: Array[String] = []
var _present_btn: Button
var _ruling_btn: Button
var _question_input: LineEdit
var _send_btn: Button
var _close_btn: Button

func _init() -> void:
	visible = false
	anchor_left = 0.14
	anchor_right = 0.86
	anchor_top = 0.58
	anchor_bottom = 0.96
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.075, 0.90)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.48, 0.68, 0.62, 0.82)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 7)
	add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)

	_name_lbl = Label.new()
	_name_lbl.add_theme_font_size_override("font_size", 20)
	_name_lbl.add_theme_color_override("font_color", Color(0.96, 0.92, 0.78))
	header.add_child(_name_lbl)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44))
	header.add_child(_status_lbl)

	_role_lbl = Label.new()
	_role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_role_lbl.add_theme_font_size_override("font_size", 13)
	_role_lbl.add_theme_color_override("font_color", Color(0.56, 0.78, 0.72))
	header.add_child(_role_lbl)

	_body_lbl = RichTextLabel.new()
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.fit_content = false
	_body_lbl.scroll_following = true
	_body_lbl.add_theme_font_size_override("normal_font_size", 15)
	_body_lbl.add_theme_color_override("default_color", Color(0.93, 0.92, 0.87))
	vbox.add_child(_body_lbl)

	_suggest_row = HBoxContainer.new()
	_suggest_row.add_theme_constant_override("separation", 8)
	vbox.add_child(_suggest_row)

	_present_row = HBoxContainer.new()
	_present_row.add_theme_constant_override("separation", 8)
	vbox.add_child(_present_row)

	var pres_lbl := Label.new()
	pres_lbl.text = "Present Evidence:"
	pres_lbl.add_theme_font_size_override("font_size", 13)
	pres_lbl.add_theme_color_override("font_color", Color(0.82, 0.72, 0.48))
	_present_row.add_child(pres_lbl)

	_ev_select = OptionButton.new()
	_ev_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_present_row.add_child(_ev_select)

	_present_btn = Button.new()
	_present_btn.text = "Present"
	_present_btn.pressed.connect(_on_present_evidence)
	_present_row.add_child(_present_btn)

	_ruling_btn = Button.new()
	_ruling_btn.text = "Submit Ward 04 Ruling"
	_ruling_btn.visible = false
	_ruling_btn.pressed.connect(func():
		close()
		decision_requested.emit()
	)
	_present_row.add_child(_ruling_btn)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	vbox.add_child(row)

	_question_input = LineEdit.new()
	_question_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_question_input.placeholder_text = "Ask a question... (Press Enter to send)"
	_question_input.text_submitted.connect(_on_submit)
	row.add_child(_question_input)

	_send_btn = Button.new()
	_send_btn.text = "Ask"
	_send_btn.pressed.connect(func(): _on_submit(_question_input.text))
	row.add_child(_send_btn)

	_close_btn = Button.new()
	_close_btn.text = "End Conversation [Esc]"
	_close_btn.pressed.connect(close)
	row.add_child(_close_btn)

func open_conversation(npc_id: String, speaker_name: String, role_label: String, initial_text: String,
		suggestions: Array[String] = [], collected_evidence: Dictionary = {}, show_ruling_btn: bool = false,
		tier: String = "story") -> void:
	_npc_id = npc_id
	_tier = tier
	_awaiting_response = false
	_request_seq += 1
	_name_lbl.text = speaker_name
	_role_lbl.text = role_label.to_upper()
	_body_lbl.text = initial_text
	_question_input.text = ""
	set_status("LISTENING")

	for ch in _suggest_row.get_children():
		ch.queue_free()
	for q in suggestions:
		var btn := Button.new()
		btn.text = q
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func(): _on_submit(q))
		_suggest_row.add_child(btn)
	_suggest_row.visible = not suggestions.is_empty()

	_ev_select.clear()
	_ev_ids.clear()
	for eid in collected_evidence.keys():
		var e: Dictionary = collected_evidence[eid]
		_ev_ids.append(eid)
		_ev_select.add_item(String(e.get("title", eid)))
	_present_btn.disabled = _ev_ids.is_empty()
	_ev_select.disabled = _ev_ids.is_empty()
	if _ev_ids.is_empty():
		_ev_select.add_item("(No evidence collected yet)")

	_present_row.visible = (_tier == "story")
	_ruling_btn.visible = show_ruling_btn
	modulate.a = 0.0
	show()
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)
	_set_input_busy(false)
	_question_input.grab_focus()

func set_status(status_text: String) -> void:
	_status_lbl.text = "• %s" % status_text if status_text != "" else ""

func get_request_seq() -> int:
	return _request_seq

func is_active_for(npc_id: String, req_seq: int) -> bool:
	return visible and _npc_id == npc_id and _request_seq == req_seq

func append_reply(speaker: String, text: String, req_seq: int = -1) -> void:
	if req_seq != -1 and req_seq != _request_seq:
		return
	_awaiting_response = false
	_set_input_busy(false)
	_body_lbl.text += "\n\n%s: %s" % [speaker, text]

func _set_input_busy(busy: bool) -> void:
	_present_btn.disabled = busy or _ev_ids.is_empty()
	_ev_select.disabled = busy or _ev_ids.is_empty()
	_send_btn.disabled = busy
	_question_input.editable = not busy
	if busy:
		set_status("THINKING...")

func begin_reply() -> int:
	_awaiting_response = true
	_request_seq += 1
	_set_input_busy(true)
	return _request_seq

func _on_present_evidence() -> void:
	if _npc_id == "" or _ev_ids.is_empty() or _awaiting_response:
		return
	var idx := _ev_select.selected
	if idx < 0 or idx >= _ev_ids.size():
		return
	var eid := _ev_ids[idx]
	var title := _ev_select.get_item_text(idx)
	_body_lbl.text += "\n\nYou present [%s]." % title
	evidence_presented.emit(_npc_id, eid)

func _on_submit(text: String) -> void:
	var clean := text.strip_edges()
	if clean == "" or _npc_id == "" or _awaiting_response:
		return
	_awaiting_response = true
	_request_seq += 1
	_set_input_busy(true)
	_body_lbl.text += "\n\nYou: %s" % clean
	_question_input.text = ""
	question_submitted.emit(_npc_id, clean, _request_seq)

func close() -> void:
	if not visible:
		return
	var closed_id := _npc_id
	_npc_id = ""
	_awaiting_response = false
	_request_seq += 1
	hide()
	conversation_closed.emit(closed_id)

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
