extends Node3D

## Playable Phase 2B Old Market (1996 Chandrapur) entry controller.
## Orchestrates district, NPCs, traffic, environmental animations, and interaction prompts.

const NPC_MANAGER := preload("res://scripts/npc_manager.gd")
const TRAFFIC_MANAGER := preload("res://scripts/old_market_traffic.gd")
const ENV_ANIM := preload("res://scripts/old_market_env_anim.gd")

@onready var player = $Player
@onready var district = $District
@onready var fade: ColorRect = $HUD/Fade
@onready var title_label: Label = $HUD/Title
@onready var controls_label: Label = $HUD/Controls
@onready var interact_prompt: Label = $HUD/InteractPrompt
@onready var dialogue_label: Label = $HUD/Dialogue

var npc_manager: Node3D
var traffic_manager: Node3D
var env_anim: Node3D

var _nearby_npc: CharacterBody3D = null
var _dialogue_timer := 0.0

func _ready() -> void:
	var quality := Node3D.new()
	quality.name = "Quality"
	quality.set_script(preload("res://scripts/room_quality.gd"))
	add_child(quality)

	npc_manager = Node3D.new()
	npc_manager.name = "NPCManager"
	npc_manager.set_script(NPC_MANAGER)
	add_child(npc_manager)

	traffic_manager = Node3D.new()
	traffic_manager.name = "TrafficManager"
	traffic_manager.set_script(TRAFFIC_MANAGER)
	add_child(traffic_manager)
	traffic_manager.setup_traffic(player)

	env_anim = Node3D.new()
	env_anim.name = "EnvAnimations"
	env_anim.set_script(ENV_ANIM)
	add_child(env_anim)
	env_anim.setup_animations(district, district.mats.drain_water_mat)

	player.set_controls(true)
	fade.color.a = 1.0
	var fade_in := create_tween()
	fade_in.tween_property(fade, "color:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)

	title_label.modulate.a = 1.0
	var title_fade := create_tween()
	title_fade.tween_interval(3.2)
	title_fade.tween_property(title_label, "modulate:a", 0.0, 1.0)

	await get_tree().create_timer(5.5).timeout
	controls_label.hide()

func _physics_process(delta: float) -> void:
	if _dialogue_timer > 0.0:
		_dialogue_timer -= delta
		if _dialogue_timer <= 0.0:
			dialogue_label.hide()
			npc_manager.end_interaction()

	_nearby_npc = _find_nearby_npc()
	if _nearby_npc and _dialogue_timer <= 0.0:
		interact_prompt.text = "[E] Talk to %s" % _nearby_npc.display_name
		interact_prompt.show()
	else:
		interact_prompt.hide()

func _find_nearby_npc() -> CharacterBody3D:
	if not player.controls_enabled:
		return null
	var cam := player.get_node("Camera") as Camera3D
	var cam_fwd := -cam.global_basis.z.normalized()
	var best: CharacterBody3D = null
	var best_dist := 2.7
	for npc: CharacterBody3D in npc_manager.get_all_npcs():
		if npc.greeting_line == "":
			continue
		var to_npc := npc.global_position + Vector3(0, 1.3, 0) - cam.global_position
		var d := to_npc.length()
		if d < best_dist and cam_fwd.dot(to_npc.normalized()) > 0.68:
			best_dist = d
			best = npc
	return best

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and _nearby_npc:
		var line: String = npc_manager.request_interaction(_nearby_npc.npc_id, player)
		if line != "":
			dialogue_label.text = line
			dialogue_label.show()
			_dialogue_timer = 4.5
			get_viewport().set_input_as_handled()
