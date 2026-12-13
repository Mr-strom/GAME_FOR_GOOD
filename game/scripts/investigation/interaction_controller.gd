extends Node

## Camera-raycast interaction controller for Old Market.
## Detects NPCs (layer 4) and Interactables (layer 8) while walls (layer 1) block rays.

signal npc_triggered(npc: CharacterBody3D)
signal interactable_triggered(item: StaticBody3D)

var player: CharacterBody3D
var prompt_label: Label
var interaction_locked := false

var _ray: RayCast3D
var _cam: Camera3D
var _current_target: Object = null

func setup(player_node: CharacterBody3D, prompt: Label) -> void:
	player = player_node
	prompt_label = prompt
	_cam = player.get_node("Camera") as Camera3D
	_ray = player.get_node("Camera/InteractionRay") as RayCast3D
	_ray.target_position = Vector3(0.0, 0.0, -2.75)
	_ray.collision_mask = 1 | 4 | 8
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true

func set_locked(locked: bool) -> void:
	interaction_locked = locked
	if locked:
		_current_target = null
		if prompt_label:
			prompt_label.hide()

func _physics_process(_delta: float) -> void:
	if interaction_locked or not player or not player.controls_enabled:
		_clear_prompt()
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_clear_prompt()
		return

	_ray.force_raycast_update()
	if not _ray.is_colliding():
		_clear_prompt()
		return

	var hit := _ray.get_collider()
	var dist := _cam.global_position.distance_to(_ray.get_collision_point())

	if hit is CharacterBody3D and hit.is_in_group("npcs"):
		if dist <= 2.6:
			_current_target = hit
			var verb := "Talk to"
			if hit.interaction_tier == "community":
				verb = "Speak with"
			elif hit.interaction_tier == "pedestrian":
				verb = "Greet"
			prompt_label.text = "[E] %s %s" % [verb, hit.display_name]
			prompt_label.show()
			return
	elif hit is StaticBody3D and hit.is_in_group("interactables"):
		if dist <= hit.interaction_distance:
			_current_target = hit
			prompt_label.text = hit.get_prompt_text()
			prompt_label.show()
			return

	_clear_prompt()

func _clear_prompt() -> void:
	_current_target = null
	if prompt_label:
		prompt_label.hide()

func _unhandled_input(event: InputEvent) -> void:
	if interaction_locked:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		_physics_process(0.0)
		if not is_instance_valid(_current_target):
			return
		if _current_target is CharacterBody3D and _current_target.is_in_group("npcs"):
			get_viewport().set_input_as_handled()
			npc_triggered.emit(_current_target)
		elif _current_target is StaticBody3D and _current_target.is_in_group("interactables"):
			get_viewport().set_input_as_handled()
			interactable_triggered.emit(_current_target)
