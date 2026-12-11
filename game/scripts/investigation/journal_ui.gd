extends CenterContainer

## Municipal notebook / document-folder Investigation Journal UI.
## Displays only discovered evidence, met characters, current objective, and notes.

signal journal_closed

var _state
var _obj_lbl: Label
var _ev_list: ItemList
var _ev_ids: Array[String] = []
var _detail_title: Label
var _detail_meta: Label
var _detail_tex: TextureRect
var _detail_desc: Label
var _chars_lbl: RichTextLabel
var _notes_lbl: RichTextLabel

func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(920, 560)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.10, 0.085, 0.96)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.76, 0.65, 0.42, 0.90)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 12)
	panel.add_child(root_box)

	var top := HBoxContainer.new()
	root_box.add_child(top)
	var hdr := Label.new()
	hdr.text = "CHANDRAPUR ARCHIVE  —  INVESTIGATION JOURNAL"
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_font_size_override("font_size", 21)
	hdr.add_theme_color_override("font_color", Color(0.95, 0.89, 0.72))
	top.add_child(hdr)

	var close_btn := Button.new()
	close_btn.text = "Close [J / Esc]"
	close_btn.pressed.connect(close)
	top.add_child(close_btn)

	_obj_lbl = Label.new()
	_obj_lbl.add_theme_font_size_override("font_size", 15)
	_obj_lbl.add_theme_color_override("font_color", Color(0.55, 0.80, 0.74))
	root_box.add_child(_obj_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	root_box.add_child(split)

	# Left column: Evidence list + Known characters + Notes
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(320, 0)
	left.add_theme_constant_override("separation", 8)
	split.add_child(left)

	var ev_hdr := Label.new()
	ev_hdr.text = "COLLECTED EVIDENCE"
	ev_hdr.add_theme_font_size_override("font_size", 13)
	ev_hdr.add_theme_color_override("font_color", Color(0.82, 0.72, 0.48))
	left.add_child(ev_hdr)

	_ev_list = ItemList.new()
	_ev_list.custom_minimum_size = Vector2(0, 170)
	_ev_list.item_selected.connect(_on_select_evidence)
	left.add_child(_ev_list)

	var ch_hdr := Label.new()
	ch_hdr.text = "KNOWN CHARACTERS"
	ch_hdr.add_theme_font_size_override("font_size", 13)
	ch_hdr.add_theme_color_override("font_color", Color(0.82, 0.72, 0.48))
	left.add_child(ch_hdr)

	_chars_lbl = RichTextLabel.new()
	_chars_lbl.custom_minimum_size = Vector2(0, 105)
	_chars_lbl.add_theme_font_size_override("normal_font_size", 13)
	left.add_child(_chars_lbl)

	var nt_hdr := Label.new()
	nt_hdr.text = "INVESTIGATION NOTES"
	nt_hdr.add_theme_font_size_override("font_size", 13)
	nt_hdr.add_theme_color_override("font_color", Color(0.82, 0.72, 0.48))
	left.add_child(nt_hdr)

	_notes_lbl = RichTextLabel.new()
	_notes_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_notes_lbl.add_theme_font_size_override("normal_font_size", 13)
	left.add_child(_notes_lbl)

	# Right column: Selected evidence detail
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	split.add_child(right)

	_detail_title = Label.new()
	_detail_title.add_theme_font_size_override("font_size", 19)
	_detail_title.add_theme_color_override("font_color", Color(0.96, 0.92, 0.82))
	right.add_child(_detail_title)

	_detail_meta = Label.new()
	_detail_meta.add_theme_font_size_override("font_size", 13)
	_detail_meta.add_theme_color_override("font_color", Color(0.60, 0.78, 0.73))
	right.add_child(_detail_meta)

	_detail_tex = TextureRect.new()
	_detail_tex.custom_minimum_size = Vector2(520, 280)
	_detail_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	right.add_child(_detail_tex)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_font_size_override("font_size", 15)
	_detail_desc.add_theme_color_override("font_color", Color(0.90, 0.89, 0.84))
	right.add_child(_detail_desc)

func bind_state(journal_state) -> void:
	_state = journal_state
	_state.journal_changed.connect(refresh)
	refresh()

func refresh() -> void:
	if not _state:
		return
	_obj_lbl.text = "Current Objective: %s" % _state.current_objective

	_ev_list.clear()
	_ev_ids.clear()
	for eid in _state.collected_evidence.keys():
		var e: Dictionary = _state.collected_evidence[eid]
		_ev_ids.append(eid)
		_ev_list.add_item(String(e.get("title", eid)))

	if _ev_ids.is_empty():
		_detail_title.text = "No evidence collected yet"
		_detail_meta.text = "Inspect notices, drains, construction materials, or municipal records in Old Market."
		_detail_tex.hide()
		_detail_desc.text = ""
	else:
		_ev_list.select(0)
		_on_select_evidence(0)

	var char_lines := ""
	if _state.known_characters.is_empty():
		char_lines = "No key individuals logged yet."
	else:
		for cid in _state.known_characters.keys():
			var c: Dictionary = _state.known_characters[cid]
			char_lines += "• %s (%s)\n" % [c["display_name"], c["role"]]
	_chars_lbl.text = char_lines.strip_edges()

	if _state.notes.is_empty():
		_notes_lbl.text = "No field notes recorded yet."
	else:
		var ntxt := ""
		for n in _state.notes:
			ntxt += "- %s\n" % n
		_notes_lbl.text = ntxt.strip_edges()

func _on_select_evidence(index: int) -> void:
	if index < 0 or index >= _ev_ids.size():
		return
	var e: Dictionary = _state.collected_evidence[_ev_ids[index]]
	_detail_title.text = String(e.get("title", ""))
	_detail_meta.text = "Category: %s  •  Source: %s" % [String(e.get("category", "")).capitalize(), String(e.get("source_location", ""))]
	_detail_desc.text = String(e.get("description", ""))
	var tex_path := String(e.get("texture_path", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		_detail_tex.texture = load(tex_path)
		_detail_tex.show()
	else:
		_detail_tex.hide()

func open() -> void:
	refresh()
	show()

func close() -> void:
	if not visible:
		return
	hide()
	journal_closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
