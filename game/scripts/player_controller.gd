extends CharacterBody3D

@export var walking_speed := 1.9
@export var acceleration := 10.0
@export var deceleration := 16.0
@export var mouse_sensitivity := 0.0022

@onready var camera: Camera3D = $Camera
@onready var interaction_ray: RayCast3D = $Camera/InteractionRay

var controls_enabled := false

func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	velocity = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * mouse_sensitivity, -1.4, 1.4)

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		return
	var input := Input.get_vector("left", "right", "forward", "back")
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		input = Vector2.ZERO
	var response := deceleration if input.is_zero_approx() else acceleration
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	velocity.x = move_toward(velocity.x, direction.x * walking_speed, response * delta)
	velocity.z = move_toward(velocity.z, direction.z * walking_speed, response * delta)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
