extends CenterContainer

## Phase 3B Final Decision & Temporary Investigation Summary overlay.
## Emits decision_selected(decision_id) to the backend adapter.

signal decision_selected(decision_id: String)
signal decision_closed

var _list_box: VBoxContainer
var _summary_box: VBoxContainer
var _summary_lbl: RichTextLabel
var _close_btn: Button

func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 560)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.085, 0.96)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.84, 0.72, 0.44, 0.90)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var hdr := Label.new()
	hdr.text = "WARD 04 MUNICIPAL RULING — 1996"
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_font_size_override("font_size", 22)
	hdr.add_theme_color_override("font_color", Color(0.96, 0.90, 0.74))
	top.add_child(hdr)

	_close_btn = Button.new()
	_close_btn.text = "Return [Esc]"
	_close_btn.pressed.connect(close)
	top.add_child(_close_btn)

	var sub := Label.new()
	sub.text = "Select your official action on Old Market's drainage and construction irregularities."
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.60, 0.78, 0.73))
	vbox.add_child(sub)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	vbox.add_child(_list_box)

	_summary_box = VBoxContainer.new()
	_summary_box.visible = false
	_summary_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_box.add_theme_constant_override("separation", 12)
	vbox.add_child(_summary_box)

	_summary_lbl = RichTextLabel.new()
	_summary_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_lbl.add_theme_font_size_override("normal_font_size", 15)
	_summary_lbl.add_theme_color_override("default_color", Color(0.92, 0.91, 0.86))
	_summary_box.add_child(_summary_lbl)

	var done_btn := Button.new()
	done_btn.text = "Continue Exploring Old Market"
	done_btn.pressed.connect(close)
	_summary_box.add_child(done_btn)

func open_decisions(decisions: Dictionary) -> void:
	_summary_box.hide()
	_list_box.show()
	for ch in _list_box.get_children():
		ch.queue_free()

	for did in ["halt_and_audit", "mandate_corrective_work", "escalate_to_state_vigilance", "approve_continued_work"]:
		if not decisions.has(did):
			continue
		var d: Dictionary = decisions[did]
		var card := PanelContainer.new()
		var cstyle := StyleBoxFlat.new()
		cstyle.bg_color = Color(0.12, 0.14, 0.13, 0.9)
		cstyle.border_width_left = 1
		cstyle.border_width_right = 1
		cstyle.border_width_top = 1
		cstyle.border_width_bottom = 1
		cstyle.border_color = Color(0.45, 0.65, 0.60, 0.5)
		cstyle.content_margin_left = 14
		cstyle.content_margin_right = 14
		cstyle.content_margin_top = 10
		cstyle.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", cstyle)
		_list_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(txt_col)

		var t := Label.new()
		t.text = String(d["title"])
		t.add_theme_font_size_override("font_size", 16)
		t.add_theme_color_override("font_color", Color(0.96, 0.92, 0.80))
		txt_col.add_child(t)

		var s := Label.new()
		s.text = "%s\nRisk / Trade-off: %s" % [String(d["summary"]), String(d["tradeoff"])]
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.add_theme_font_size_override("font_size", 13)
		s.add_theme_color_override("font_color", Color(0.80, 0.82, 0.78))
		txt_col.add_child(s)

		var pick := Button.new()
		pick.text = "Issue Ruling"
		pick.pressed.connect(func(): decision_selected.emit(did))
		row.add_child(pick)

	show()

func show_summary(payload: Dictionary) -> void:
	_list_box.hide()
	var ev_count := (payload.get("evidence_ids", []) as Array).size()
	var m_count := (payload.get("completed_missions", []) as Array).size()
	_summary_lbl.text = (
		"[Temporary 1996 Ruling Recorded]\n\n"
		+ "Selected Ruling: %s (%s)\n\n" % [String(payload.get("decision_title", "")), String(payload.get("decision_id", ""))]
		+ "Summary: %s\n\n" % String(payload.get("decision_summary", ""))
		+ "Trade-off: %s\n\n" % String(payload.get("tradeoff", ""))
		+ "Completed Missions: %d / 3   •   Collected Evidence: %d\n\n" % [m_count, ev_count]
		+ "Note: In Phase 4–5, this structured decision payload will feed the deterministic Chandrapur city simulation and 2026 return sequence."
	)
	_summary_box.show()
	show()

func close() -> void:
	if not visible:
		return
	hide()
	decision_closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
