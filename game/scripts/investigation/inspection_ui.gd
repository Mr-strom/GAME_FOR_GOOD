extends CenterContainer

## Physical object & document inspection overlay with Phase 3B field-vs-blueprint comparison.

signal collect_requested(evidence_id: String)
signal inspection_closed

var _evidence_id := ""
var _mode_lbl: Label
var _title_lbl: Label
var _loc_lbl: Label
var _tex_rect: TextureRect
var _desc_lbl: Label
var _compare_lbl: Label
var _collect_btn: Button
var _close_btn: Button

func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 550)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.095, 0.09, 0.95)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.82, 0.70, 0.44, 0.85)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 22)
	_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.92, 0.80))
	top.add_child(_title_lbl)

	_mode_lbl = Label.new()
	_mode_lbl.add_theme_font_size_override("font_size", 13)
	_mode_lbl.add_theme_color_override("font_color", Color(0.82, 0.70, 0.44))
	top.add_child(_mode_lbl)

	_loc_lbl = Label.new()
	_loc_lbl.add_theme_font_size_override("font_size", 14)
	_loc_lbl.add_theme_color_override("font_color", Color(0.56, 0.76, 0.71))
	vbox.add_child(_loc_lbl)

	_tex_rect = TextureRect.new()
	_tex_rect.custom_minimum_size = Vector2(680, 275)
	_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_tex_rect)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_font_size_override("font_size", 15)
	_desc_lbl.add_theme_color_override("font_color", Color(0.90, 0.89, 0.84))
	vbox.add_child(_desc_lbl)

	_compare_lbl = Label.new()
	_compare_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_compare_lbl.visible = false
	_compare_lbl.add_theme_font_size_override("font_size", 14)
	_compare_lbl.add_theme_color_override("font_color", Color(0.96, 0.80, 0.45))
	vbox.add_child(_compare_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	_collect_btn = Button.new()
	_collect_btn.text = "Collect Evidence"
	_collect_btn.pressed.connect(_on_collect)
	btn_row.add_child(_collect_btn)

	_close_btn = Button.new()
	_close_btn.text = "Close [Esc]"
	_close_btn.pressed.connect(close)
	btn_row.add_child(_close_btn)

func open_inspection(entry: Dictionary, mode: String, already_collected: bool, comparison_note: String = "") -> void:
	_evidence_id = String(entry.get("evidence_id", ""))
	_title_lbl.text = String(entry.get("title", "Object"))
	_mode_lbl.text = "DOCUMENT EXAMINATION" if mode == "document" else "IN-WORLD INSPECTION"
	_loc_lbl.text = "Location: %s" % String(entry.get("source_location", "Old Market"))
	_desc_lbl.text = String(entry.get("description", ""))

	if comparison_note != "":
		_compare_lbl.text = comparison_note
		_compare_lbl.show()
	else:
		_compare_lbl.hide()

	var tex_path := String(entry.get("texture_path", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		_tex_rect.texture = load(tex_path)
		_tex_rect.show()
	else:
		_tex_rect.hide()

	_update_collect_button(already_collected)
	show()
	_close_btn.grab_focus()

func _update_collect_button(collected: bool) -> void:
	if _evidence_id == "":
		_collect_btn.hide()
		return
	_collect_btn.show()
	_collect_btn.disabled = collected
	_collect_btn.text = "Evidence Collected" if collected else "Collect Evidence"

func _on_collect() -> void:
	if _evidence_id == "":
		return
	_update_collect_button(true)
	collect_requested.emit(_evidence_id)

func close() -> void:
	if not visible:
		return
	_evidence_id = ""
	hide()
	inspection_closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
