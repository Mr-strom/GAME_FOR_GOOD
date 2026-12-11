extends StaticBody3D

## Reusable world interactable for documents, infrastructure, physical evidence, and props.
## Placed on collision_layer = 8 so InteractionRay detects it while walls (layer 1) block it.

@export var interactable_id := ""
@export var prompt_action := "Examine"
@export var display_title := "Object"
@export var interaction_type := "evidence" # document | infrastructure | evidence | door
@export var inspection_mode := "document"  # document | in_world
@export var interaction_distance := 2.45
@export var evidence_id := ""

func setup(config: Dictionary) -> void:
	interactable_id = String(config.get("interactable_id", "item"))
	prompt_action = String(config.get("prompt_action", "Examine"))
	display_title = String(config.get("display_title", "Object"))
	interaction_type = String(config.get("interaction_type", "evidence"))
	inspection_mode = String(config.get("inspection_mode", "document"))
	interaction_distance = float(config.get("interaction_distance", 2.45))
	evidence_id = String(config.get("evidence_id", ""))
	name = interactable_id

	collision_layer = 8
	collision_mask = 0
	add_to_group("interactables")

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = config.get("collider_size", Vector3(0.9, 0.9, 0.9))
	col.shape = box
	col.position = config.get("collider_offset", Vector3.ZERO)
	add_child(col)

func get_prompt_text() -> String:
	return "[E] %s %s" % [prompt_action, display_title]
