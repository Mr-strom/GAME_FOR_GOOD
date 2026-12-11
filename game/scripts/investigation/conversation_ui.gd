extends PanelContainer

## Restrained 1996 NPC conversation overlay supporting free-text input,
## contextual suggested questions, and presenting collected evidence.

signal question_submitted(npc_id: String, text: String)
signal evidence_presented(npc_id: String, evidence_id: String)
signal decision_requested
signal conversation_closed(npc_id: String)

var _npc_id := ""
var _name_lbl: Label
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
	anchor_top = 0.52
	anchor_bottom = 0.96
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.09, 0.085, 0.94)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.45, 0.66, 0.61, 0.85)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	_name_lbl = Label.new()
	_name_lbl.add_theme_font_size_override("font_size", 21)
	_name_lbl.add_theme_color_override("font_color", Color(0.95, 0.91, 0.78))
	header.add_child(_name_lbl)

	_role_lbl = Label.new()
	_role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_role_lbl.add_theme_font_size_override("font_size", 14)
	_role_lbl.add_theme_color_override("font_color", Color(0.55, 0.76, 0.71))
	header.add_child(_role_lbl)

	_body_lbl = RichTextLabel.new()
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.fit_content = false
	_body_lbl.scroll_following = true
	_body_lbl.add_theme_font_size_override("normal_font_size", 15)
	_body_lbl.add_theme_color_override("default_color", Color(0.92, 0.91, 0.86))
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
		suggestions: Array[String] = [], collected_evidence: Dictionary = {}, show_ruling_btn: bool = false) -> void:
	_npc_id = npc_id
	_name_lbl.text = speaker_name
	_role_lbl.text = role_label.to_upper()
	_body_lbl.text = initial_text
	_question_input.text = ""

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

	_ruling_btn.visible = show_ruling_btn
	show()
	_question_input.grab_focus()

func append_reply(speaker: String, text: String) -> void:
	_body_lbl.text += "\n\n%s: %s" % [speaker, text]

func _on_present_evidence() -> void:
	if _npc_id == "" or _ev_ids.is_empty():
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
	if clean == "" or _npc_id == "":
		return
	_body_lbl.text += "\n\nYou: %s" % clean
	_question_input.text = ""
	question_submitted.emit(_npc_id, clean)

func close() -> void:
	if not visible:
		return
	var closed_id := _npc_id
	_npc_id = ""
	hide()
	conversation_closed.emit(closed_id)

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
