extends Node3D

@export var balanced := false

func _ready() -> void:
	balanced = get_tree().root.get_meta("balanced", false)
	var env: Environment = get_parent().get_node("WorldEnvironment").environment
	env = env.duplicate()
	get_parent().get_node("WorldEnvironment").environment = env
	env.ssil_enabled = not balanced
	env.ssil_intensity = 0.65
	get_viewport().msaa_3d = Viewport.MSAA_2X if balanced else Viewport.MSAA_4X

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F8:
		balanced = not balanced
		get_tree().root.set_meta("balanced", balanced)
		_ready()
		print("Graphics: ", "Balanced" if balanced else "High")
