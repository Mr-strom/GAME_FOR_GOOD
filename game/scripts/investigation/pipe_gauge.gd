extends VBoxContainer

signal recorded
const FIXTURE := preload("res://scripts/investigation/pipe_gauge_fixture.gd")

var _diagram: Control
var _slider: HSlider
var _reading: Label
var _record: Button

func _ready() -> void:
	var instruction := Label.new()
	instruction.text = "Slide the movable jaw to the outside edge of the pipe, then record the reading."
	add_child(instruction)
	_diagram = Control.new()
	_diagram.custom_minimum_size = Vector2(480, 205)
	_diagram.draw.connect(_draw_gauge)
	add_child(_diagram)
	_slider = HSlider.new()
	_slider.min_value = FIXTURE.MIN_SPAN_MM
	_slider.max_value = FIXTURE.MAX_SPAN_MM
	_slider.step = 5
	_slider.value_changed.connect(_update_reading)
	add_child(_slider)
	var controls := HBoxContainer.new()
	add_child(controls)
	_reading = Label.new()
	_reading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(_reading)
	_record = Button.new()
	_record.text = "Record measurement"
	_record.pressed.connect(func():
		if _aligned(_slider.value):
			recorded.emit()
	)
	controls.add_child(_record)

func reset() -> void:
	_slider.value = FIXTURE.MAX_SPAN_MM
	_update_reading(_slider.value)
	_slider.grab_focus()

func _aligned(span: float) -> bool:
	return absf(span - FIXTURE.SITE_DIAMETER_MM) <= 10.0

func _update_reading(span: float) -> void:
	var position_hint := "Jaws aligned" if _aligned(span) else "Align the movable jaw"
	_reading.text = "%d mm    ·    %s" % [roundi(span), position_hint]
	_record.disabled = not _aligned(span)
	_diagram.queue_redraw()

func _draw_gauge() -> void:
	var origin := Vector2(_diagram.size.x * 0.5 - 130.0, 104)
	var scale_px := 0.42
	var radius := FIXTURE.SITE_DIAMETER_MM * scale_px * 0.5
	var center := origin + Vector2(radius, 0)
	var silver := Color(0.65, 0.69, 0.65)
	var bar := Color(0.31, 0.36, 0.34)
	_diagram.draw_rect(Rect2(0, 0, _diagram.size.x, _diagram.size.y), Color(0.044, 0.055, 0.051))
	_diagram.draw_circle(center, radius, Color(0.47, 0.45, 0.38), true, -1, true)
	_diagram.draw_circle(center, radius * 0.76, Color(0.15, 0.15, 0.12), true, -1, true)
	_diagram.draw_arc(center, radius * 0.86, 0.0, TAU, 48, Color(0.62, 0.59, 0.50), 1.0, true)
	for tick in range(11):
		var x := origin.x + tick * 50 * scale_px
		_diagram.draw_line(Vector2(x, 21), Vector2(x, 27 if tick % 2 else 32), silver, 1.0)
	_diagram.draw_line(Vector2(origin.x, 36), Vector2(origin.x + 220, 36), bar, 9.0)
	var moving_x := origin.x + _slider.value * scale_px
	_diagram.draw_line(Vector2(origin.x - 3, 37), Vector2(origin.x - 3, 128), silver, 5.0)
	_diagram.draw_line(Vector2(moving_x + 3, 37), Vector2(moving_x + 3, 128), silver, 5.0)
	_diagram.draw_rect(Rect2(moving_x - 12, 32, 24, 18), Color(0.76, 0.62, 0.31))
