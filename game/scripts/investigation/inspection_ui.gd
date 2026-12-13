extends CenterContainer

## Physical object & document inspection overlay with Phase 3B field-vs-blueprint comparison.

signal collect_requested(evidence_id: String)
signal inspection_closed

const PIPE_GAUGE := preload("res://scripts/investigation/pipe_gauge.gd")
const PIPE_FIXTURE := preload("res://scripts/investigation/pipe_gauge_fixture.gd")

var _evidence_id := ""
var _gauge: VBoxContainer
var _reading_recorded := false
var _inspection_note := ""
var _recorded_description := ""
var _document: Texture2D
var _detail_view := false
var _dragging := false
var _document_center := Vector2(.5,.5)
var _zoom_btn: Button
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
	_tex_rect.gui_input.connect(_on_document_input)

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

	_gauge = PIPE_GAUGE.new()
	_gauge.hide()
	_gauge.recorded.connect(_on_measurement_recorded)
	vbox.add_child(_gauge)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	_zoom_btn = Button.new()
	_zoom_btn.text = "Read close"
	_zoom_btn.pressed.connect(_toggle_document_zoom)
	btn_row.add_child(_zoom_btn)

	_collect_btn = Button.new()
	_collect_btn.text = "Collect Evidence"
	_collect_btn.pressed.connect(_on_collect)
	btn_row.add_child(_collect_btn)

	_close_btn = Button.new()
	_close_btn.text = "Close [Esc]"
	_close_btn.pressed.connect(close)
	btn_row.add_child(_close_btn)

func open_inspection(entry: Dictionary, mode: String, already_collected: bool, comparison_note: String = "", measured_in_world: bool = false) -> void:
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

	_document = null
	_detail_view = false
	_dragging = false
	_document_center = Vector2(.5,.5)
	_zoom_btn.text = "Read close"
	var tex_path := String(entry.get("texture_path", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		_tex_rect.texture = load(tex_path) as Texture2D
		if mode == "document":
			_document = _tex_rect.texture
		_tex_rect.show()
	else:
		_tex_rect.hide()

	_zoom_btn.visible = _document != null
	_recorded_description = _desc_lbl.text
	_inspection_note = comparison_note
	var field_measurement := _evidence_id == PIPE_FIXTURE.EVIDENCE_ID and not already_collected and not measured_in_world
	_reading_recorded = not field_measurement
	_gauge.visible = field_measurement
	if field_measurement:
		_desc_lbl.text = "Set the field caliper against the pipe rim."
		_tex_rect.hide()
		_compare_lbl.hide()

	_update_collect_button(already_collected)
	show()
	if field_measurement:
		_gauge.reset()
	else:
		_close_btn.grab_focus()

func _toggle_document_zoom() -> void:
	if not _document:
		return
	_detail_view = not _detail_view
	_dragging = false
	_zoom_btn.text = "Full sheet" if _detail_view else "Read close"
	_tex_rect.tooltip_text = "Drag to inspect another part of the document" if _detail_view else ""
	_refresh_document()

func _on_document_input(event: InputEvent) -> void:
	if not _detail_view:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_tex_rect.accept_event()
	elif event is InputEventMouseMotion and _dragging:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_dragging = false
			return
		_document_center -= event.relative / _tex_rect.size * .50
		_document_center = _document_center.clamp(Vector2(.25,.25), Vector2(.75,.75))
		_refresh_document()
		_tex_rect.accept_event()

func _refresh_document() -> void:
	if not _detail_view:
		_tex_rect.texture = _document
		return
	var pixels := _document.get_size()
	var cropped := AtlasTexture.new()
	cropped.atlas = _document
	cropped.region = Rect2((_document_center - Vector2(.25,.25)) * pixels, pixels * .5)
	cropped.filter_clip = true
	_tex_rect.texture = cropped

func _on_measurement_recorded() -> void:
	_reading_recorded = true
	_gauge.hide()
	_desc_lbl.text = _recorded_description
	_compare_lbl.text = _inspection_note
	_compare_lbl.visible = not _inspection_note.is_empty()
	_update_collect_button(false)
	_collect_btn.grab_focus()

func _update_collect_button(collected: bool) -> void:
	if _evidence_id == "":
		_collect_btn.hide()
		return
	_collect_btn.show()
	_collect_btn.disabled = collected or not _reading_recorded
	_collect_btn.text = "Evidence Collected" if collected else "Collect Evidence"

func _on_collect() -> void:
	if _evidence_id == "" or not _reading_recorded or _collect_btn.disabled:
		return
	collect_requested.emit(_evidence_id)

func acknowledge_collection() -> void:
	_update_collect_button(true)

func close() -> void:
	if not visible:
		return
	_evidence_id = ""
	_document = null
	_tex_rect.texture = null
	_dragging = false
	hide()
	inspection_closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
