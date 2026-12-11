extends Node3D

## Emitted once the door has opened and the screen is fully black.
signal opening_cinematic_requested
signal old_market_requested

@export var historical_room := false

const PERIOD = preload("res://scripts/room_1996_dressing.gd")
const TELEVISION = preload("res://scripts/room_television.gd")

@onready var player = $Player
@onready var wake_camera = $WakeCamera
@onready var door = $EntranceDoor
@onready var fade: ColorRect = $HUD/Fade
@onready var prompt: Label = $HUD/Prompt
@onready var crosshair: Label = $HUD/Crosshair
@onready var instructions: Label = $HUD/Instructions

func _ready() -> void:
	wake_camera.stood_up.connect(_enable_play)
	door.opened.connect(_finish_room)
	if historical_room:
		PERIOD.apply(self)
	else:
		var television := Node3D.new()
		television.position = Vector3(-1.26, 0.99, 1.68)
		television.set_script(TELEVISION)
		add_child(television)
		door.opened.connect(television.fade_out)
	wake_camera.play(player.camera, fade)

func _enable_play() -> void:
	player.set_controls(true)
	crosshair.show()
	instructions.show()
	if historical_room:
		$HUD/Year.show()
		$HUD/Objective.show()
		var title_fade := create_tween()
		title_fade.tween_interval(2.5)
		title_fade.tween_property($HUD/Year, "modulate:a", 0.0, 0.8)
	await get_tree().create_timer(4.0).timeout
	if is_instance_valid(instructions):
		instructions.hide()

func _physics_process(_delta: float) -> void:
	prompt.visible = _can_open_door()

func _can_open_door() -> bool:
	if not player.controls_enabled or door.opening_started:
		return false
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	player.interaction_ray.force_raycast_update()
	return player.interaction_ray.get_collider() == door

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and _can_open_door():
		player.set_controls(false)
		prompt.hide()
		crosshair.hide()
		instructions.hide()
		$HUD/Year.hide()
		$HUD/Objective.hide()
		door.open()
		get_viewport().set_input_as_handled()

func _finish_room() -> void:
	var transition := create_tween()
	transition.tween_property(fade, "color:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	await transition.finished
	if historical_room:
		old_market_requested.emit()
	else:
		opening_cinematic_requested.emit()
