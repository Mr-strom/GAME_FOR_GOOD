extends Node

## Phase 2 can connect here and replace the temporary boundary.
signal old_market_requested

enum Stage { ROOM_2026, OPENING, CHRONICLE, RECONSTRUCTION, TRAVEL, ROOM_1996, OLD_MARKET }

const ROOM_2026 = preload("res://scenes/phase1/room_2026.tscn")
const ROOM_1996 = preload("res://scenes/phase1/room_1996.tscn")
const OLD_MARKET = preload("res://scenes/phase2/old_market.tscn")
const OPENING = preload("res://assets/cinematics/opening_2026_final.ogv")
const TRAVEL = preload("res://assets/cinematics/time_travel_final.ogv")

@onready var overlay: Control = $Presentation
@onready var video_frame: AspectRatioContainer = $Presentation/VideoFrame
@onready var video: VideoStreamPlayer = $Presentation/VideoFrame/Video
@onready var chronicle: CenterContainer = $Presentation/Chronicle
@onready var rebuild: Button = $Presentation/Chronicle/Copy/Rebuild
@onready var terminal_audio: AudioStreamPlayer = $TerminalAudio

var stage := Stage.ROOM_2026
var room: Node3D
var backdrop: Control
var skip_hint: Label
var skip_hold := 0.0
var skip_down := false
var consume_skip_release := false
const OPENING_HIGH = preload("res://assets/cinematics/opening_2026_1080p.ogv")
const TRAVEL_HIGH = preload("res://assets/cinematics/time_travel_1080p.ogv")

func _ready() -> void:
	backdrop = Control.new()
	backdrop.set_script(preload("res://scripts/chronicle_backdrop.gd"))
	overlay.add_child(backdrop)
	overlay.move_child(backdrop, 0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.hide()
	skip_hint = Label.new()
	skip_hint.text = "Hold Space to skip"
	skip_hint.add_theme_font_size_override("font_size", 14)
	skip_hint.modulate = Color(.7,.75,.73,.65)
	overlay.add_child(skip_hint)
	skip_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_hint.position -= Vector2(180,38)
	skip_hint.hide()
	video.finished.connect(_cinematic_finished)
	rebuild.pressed.connect(_begin_reconstruction)
	_enter_room(false)

func _enter_room(past: bool) -> void:
	stage = Stage.ROOM_1996 if past else Stage.ROOM_2026
	room = (ROOM_1996 if past else ROOM_2026).instantiate() as Node3D
	room.opening_cinematic_requested.connect(_depart_2026)
	room.old_market_requested.connect(_reach_boundary)
	add_child(room)
	overlay.hide()

func _leave_room() -> void:
	# Removing the room immediately also removes every spatial audio source and the CRT viewport.
	remove_child(room)
	room.queue_free()
	room = null

func _depart_2026() -> void:
	if stage != Stage.ROOM_2026:
		return
	stage = Stage.OPENING
	overlay.show()
	_leave_room()
	_play_cinematic(OPENING if get_tree().root.get_meta("balanced", false) else OPENING_HIGH)

func _play_cinematic(stream: VideoStream) -> void:
	video.stop()
	video.stream = stream
	video_frame.show()
	video.play()
	skip_hold = 0.0
	skip_down = false
	skip_hint.show()

func _cinematic_finished() -> void:
	if stage not in [Stage.OPENING, Stage.TRAVEL]:
		return
	consume_skip_release = skip_down
	skip_hint.hide()
	video.stop()
	video_frame.hide()
	if stage == Stage.OPENING:
		_show_chronicle()
	elif stage == Stage.TRAVEL:
		_enter_room(true)

func _show_chronicle() -> void:
	stage = Stage.CHRONICLE
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	chronicle.modulate.a = 0.0
	chronicle.show()
	backdrop.show()
	rebuild.disabled = false
	rebuild.grab_focus()
	terminal_audio.volume_db = -30.0
	terminal_audio.play()
	create_tween().tween_property(chronicle, "modulate:a", 1.0, 0.75)

func _unhandled_input(event: InputEvent) -> void:
	if stage == Stage.CHRONICLE and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_begin_reconstruction()

func _begin_reconstruction() -> void:
	if stage != Stage.CHRONICLE:
		return
	stage = Stage.RECONSTRUCTION
	rebuild.disabled = true
	var fade := create_tween().set_parallel()
	fade.tween_property(chronicle, "modulate:a", 0.0, 0.6)
	fade.tween_property(terminal_audio, "volume_db", -60.0, 0.6)
	await fade.finished
	terminal_audio.stop()
	chronicle.hide()
	backdrop.hide()
	stage = Stage.TRAVEL
	_play_cinematic(TRAVEL if get_tree().root.get_meta("balanced", false) else TRAVEL_HIGH)

func _reach_boundary() -> void:
	if stage != Stage.ROOM_1996:
		return
	stage = Stage.OLD_MARKET
	_leave_room()
	overlay.hide()
	var market := OLD_MARKET.instantiate() as Node3D
	add_child(market)
	old_market_requested.emit()


func _process(delta: float) -> void:
	if stage not in [Stage.OPENING, Stage.TRAVEL]:
		return
	skip_hold = skip_hold + delta if skip_down else 0.0
	skip_hint.modulate.a = 0.45 + minf(skip_hold, 1.0) * 0.5
	if skip_hold >= 1.0:
		skip_hold = 0.0
		_cinematic_finished()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_SPACE:
		if stage in [Stage.OPENING, Stage.TRAVEL] or consume_skip_release:
			get_viewport().set_input_as_handled()
			skip_down = event.pressed
			if not event.pressed:
				consume_skip_release = false
				skip_hold = 0.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		skip_down = false
		skip_hold = 0.0
