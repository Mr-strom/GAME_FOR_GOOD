extends Node3D

## Playable Phase 2A Old Market (1996 Chandrapur) entry controller.
## Reuses the Phase 1 first-person controller and quality preset convention.

@onready var player = $Player
@onready var fade: ColorRect = $HUD/Fade
@onready var title_label: Label = $HUD/Title
@onready var controls_label: Label = $HUD/Controls

func _ready() -> void:
	var quality := Node3D.new()
	quality.name = "Quality"
	quality.set_script(preload("res://scripts/room_quality.gd"))
	add_child(quality)

	player.set_controls(true)
	fade.color.a = 1.0
	var fade_in := create_tween()
	fade_in.tween_property(fade, "color:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)

	title_label.modulate.a = 1.0
	var title_fade := create_tween()
	title_fade.tween_interval(3.0)
	title_fade.tween_property(title_label, "modulate:a", 0.0, 1.0)

	await get_tree().create_timer(5.5).timeout
	controls_label.hide()
