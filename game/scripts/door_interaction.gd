extends AnimatableBody3D

signal opened

@export var opening_seconds := 1.25
var opening_started := false

func open() -> void:
	if opening_started:
		return
	opening_started = true
	var motion := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.tween_property(self, "rotation:y", deg_to_rad(-96.0), opening_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await motion.finished
	opened.emit()
