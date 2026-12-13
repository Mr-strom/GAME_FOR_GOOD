extends CharacterBody3D

## Reusable 1996 Chandrapur NPC / Pedestrian character.
## Uses Quaternius UAL1_Standard.glb (CC0) with AnimationPlayer blending,
## clothing/accessory variations, waypoint walking, and explicit backend action hooks.

const STORY_CLOTHES := preload("res://scripts/story_clothes.gd")
const STORY_HEAD := preload("res://scripts/story_head.gd")
const CHARACTER_GLB := preload("res://assets/characters/UAL1_Standard.glb")

@export var npc_id := ""
@export var display_name := ""
@export var role := "resident"
@export var interaction_tier := "pedestrian" # story | community | pedestrian
@export var walk_speed := 1.45
@export var formal_walk := false

var waypoints: PackedVector3Array = PackedVector3Array()
var waypoint_idx := 0
var stationary := true
var default_state := "idle"
var work_anim := "Interact"
var greeting_line := ""

var _state := "idle"
var _pause_timer := 0.0
var _micro_timer := 0.0
var _home_pos := Vector3.ZERO
var _home_rot_y := 0.0
var _override_target: Vector3 = Vector3.ZERO
var _has_override_target := false
var _face_target: Node3D = null

var _model: Node3D
var _anim: AnimationPlayer
var _rng := RandomNumberGenerator.new()
var _player_ref: Node3D = null
var _bark_timer := 0.0
var _story_face: Node3D
var _eyes: Array[Node3D] = []
var _lower_lip: Node3D
var _lip_rest := 0.0
var _voice_active := false
var _blink_clock := 2.0
var _face_clock := 0.0

func setup(config: Dictionary) -> void:
	npc_id = config.get("npc_id", "npc")
	display_name = config.get("display_name", "Resident")
	role = config.get("role", "resident")
	interaction_tier = config.get("interaction_tier", "pedestrian")
	walk_speed = float(config.get("walk_speed", 1.45))
	formal_walk = bool(config.get("formal_walk", false))
	stationary = bool(config.get("stationary", true))
	default_state = String(config.get("default_state", "idle"))
	work_anim = String(config.get("work_anim", "Interact"))
	greeting_line = String(config.get("greeting_line", ""))
	if config.has("waypoints"):
		waypoints = config["waypoints"]
	_home_pos = config.get("pos", Vector3.ZERO)
	_home_rot_y = deg_to_rad(float(config.get("rot_y", 0.0)))
	position = _home_pos
	rotation.y = _home_rot_y
	_rng.seed = hash(npc_id)

	_build_collision()
	_build_visual(config)

func _ready() -> void:
	add_to_group("npcs")
	if _anim:
		_micro_timer = _rng.randf_range(1.2, 4.5)
		if not stationary and waypoints.size() >= 2:
			waypoint_idx = _rng.randi_range(0, waypoints.size() - 1)
			_play_state("walk")
		else:
			_play_state(default_state)

func _build_collision() -> void:
	collision_layer = 4
	collision_mask = 1
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.65
	col.shape = cap
	col.position = Vector3(0.0, 0.85, 0.0)
	add_child(col)

func _build_visual(config: Dictionary) -> void:
	_model = CHARACTER_GLB.instantiate() as Node3D
	_model.name = "CharacterModel"
	add_child(_model)

	_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim:
		for anim_name in ["Idle", "Idle_Talking", "Walk", "Walk_Formal", "Sitting_Idle", "Sitting_Talking", "Driving", "Interact", "Fixing_Kneeling"]:
			if _anim.has_animation(anim_name):
				var anim := _anim.get_animation(anim_name)
				if anim:
					anim.loop_mode = Animation.LOOP_LINEAR

	var main_color: Color = config.get("shirt_color", Color(0.75, 0.68, 0.55))
	var accent_color: Color = config.get("accent_color", Color(0.28, 0.24, 0.22))
	var mesh := _model.find_child("Mannequin", true, false) as MeshInstance3D
	if mesh and mesh.mesh:
		for s in range(mesh.mesh.get_surface_count()):
			var mat := mesh.mesh.surface_get_material(s)
			if not mat:
				continue
			var dup := mat.duplicate() as StandardMaterial3D
			if not dup:
				continue
			var mname := mat.resource_name
			if "Main" in mname:
				dup.albedo_color = main_color
				dup.roughness = 0.82
			elif "Joints" in mname:
				dup.albedo_color = accent_color
				dup.roughness = 0.78
			mesh.set_surface_override_material(s, dup)

	# Hide helper Icosphere if present in GLB
	var ico := _model.find_child("Icosphere", true, false) as Node3D
	if ico:
		ico.hide()

	_story_face = STORY_HEAD.attach(_model, npc_id)
	if not _story_face:
		_attach_accessories(config)
		return
	STORY_CLOTHES.add_to(_model, main_color.darkened(.12), npc_id == "fatima_sheikh")
	for object_name in ["BlinkEyeL", "BlinkEyeR"]:
		var eye := _story_face.find_child(object_name, true, false) as Node3D
		if eye:
			_eyes.append(eye)
	_lower_lip = _story_face.find_child("LowerLip", true, false) as Node3D
	if _lower_lip:
		_lip_rest = _lower_lip.position.y

func set_voice_active(active: bool) -> void:
	_voice_active = active

func _update_face(delta: float) -> void:
	if not _story_face or not _player_ref or global_position.distance_squared_to(_player_ref.global_position) > 100.0:
		return
	_face_clock += delta
	_blink_clock -= delta
	if _blink_clock < 0.0:
		_blink_clock = _rng.randf_range(2.8, 5.8)
	var opening := 1.0
	if _blink_clock < 0.18:
		opening = maxf(0.10, absf(_blink_clock - 0.09) / 0.09)
	for eye in _eyes:
		eye.scale.y = opening
	if _lower_lip:
		var drop := (0.5 + 0.5 * sin(_face_clock * 31.0)) * 0.003 if _voice_active else 0.0
		_lower_lip.position.y = _lip_rest - drop

func _attach_accessories(config: Dictionary) -> void:
	var skel := _model.find_child("Skeleton3D", true, false) as Skeleton3D
	if not skel:
		return
	var head_idx := skel.find_bone("Head")
	if head_idx == -1:
		head_idx = skel.find_bone("head")
	if head_idx != -1:
		var head_attach := BoneAttachment3D.new()
		head_attach.bone_name = skel.get_bone_name(head_idx)
		skel.add_child(head_attach)

		var hair_color: Color = config.get("hair_color", Color(0.11, 0.09, 0.08))
		var hair_mat := StandardMaterial3D.new()
		hair_mat.albedo_color = hair_color
		hair_mat.roughness = 0.85

		# Hair cap
		var hair := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.115
		hm.height = 0.16
		hm.material = hair_mat
		hair.mesh = hm
		hair.position = Vector3(0.0, 0.175, -0.025)
		head_attach.add_child(hair)

		# Optional cap / turban / dupatta hood
		var headwear := String(config.get("headwear", "none"))
		if headwear == "gandhi_cap":
			var cap_m := BoxMesh.new()
			cap_m.size = Vector3(0.16, 0.08, 0.24)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = Color(0.95, 0.94, 0.90)
			cap_m.material = cmat
			var cap := MeshInstance3D.new()
			cap.mesh = cap_m
			cap.position = Vector3(0.0, 0.20, 0.0)
			head_attach.add_child(cap)
		elif headwear == "helmet":
			var helm_m := SphereMesh.new()
			helm_m.radius = 0.145
			helm_m.height = 0.18
			var hmat := StandardMaterial3D.new()
			hmat.albedo_color = Color(0.88, 0.72, 0.18)
			helm_m.material = hmat
			var helm := MeshInstance3D.new()
			helm.mesh = helm_m
			helm.position = Vector3(0.0, 0.14, 0.0)
			head_attach.add_child(helm)

func _physics_process(delta: float) -> void:
	# Distance-based animation throttling for performance across 26+ NPCs
	if not _player_ref:
		_player_ref = get_tree().get_first_node_in_group("player") as Node3D
	if _anim and _player_ref and is_instance_valid(_player_ref):
		var d_sq := global_position.distance_squared_to(_player_ref.global_position)
		_anim.active = d_sq < 1156.0 # 34m active radius

	_update_face(delta)

	if _bark_timer > 0.0:
		_bark_timer -= delta
		if _bark_timer <= 0.0:
			apply_action({"type": "return_idle"})

	if not is_on_floor():
		velocity.y -= 9.8 * delta

	if _face_target and is_instance_valid(_face_target):
		var to_p := _face_target.global_position - global_position
		to_p.y = 0.0
		if to_p.length_squared() > 0.01:
			rotation.y = lerp_angle(rotation.y, atan2(to_p.x, to_p.z), 5.5 * delta)

	if _has_override_target:
		_move_toward_point(_override_target, delta, true)
		return

	if not stationary and waypoints.size() >= 2:
		if _pause_timer > 0.0:
			_pause_timer -= delta
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			if _pause_timer <= 0.0:
				_play_state("walk")
			return
		_move_toward_point(waypoints[waypoint_idx], delta, false)
		return

	# Stationary worker / story NPC subtle micro-variations
	velocity.x = 0.0
	velocity.z = 0.0
	move_and_slide()
	if _state != "talk" and _state != "sit" and not _face_target:
		_micro_timer -= delta
		if _micro_timer <= 0.0:
			_micro_timer = _rng.randf_range(3.5, 7.5)
			if default_state == "work":
				_play_state("idle" if _state == "work" else "work")
			elif default_state == "idle":
				_play_state("talk" if _rng.randf() < 0.28 and _state == "idle" else "idle")

func _move_toward_point(target: Vector3, delta: float, is_override: bool) -> void:
	var to := target - global_position
	to.y = 0.0
	if to.length() < 0.45:
		if is_override:
			_has_override_target = false
			_play_state(default_state)
		else:
			waypoint_idx = (waypoint_idx + 1) % waypoints.size()
			if _rng.randf() < 0.35:
				_pause_timer = _rng.randf_range(1.4, 3.8)
				_play_state("idle")
		return

	var dir := to.normalized()
	velocity.x = dir.x * walk_speed
	velocity.z = dir.z * walk_speed
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 7.5 * delta)
	move_and_slide()
	_play_state("walk")

func _play_state(new_state: String) -> void:
	if _state == new_state and _anim and _anim.is_playing():
		return
	_state = new_state
	if not _anim:
		return
	var anim_name := "Idle"
	var speed := 1.0
	match new_state:
		"walk":
			anim_name = "Walk_Formal" if (formal_walk and _anim.has_animation("Walk_Formal")) else "Walk"
			speed = clampf(walk_speed / 1.45, 0.75, 1.3)
		"talk":
			anim_name = "Idle_Talking"
		"listen":
			anim_name = "Idle"
		"work":
			anim_name = work_anim if _anim.has_animation(work_anim) else "Interact"
		"sit":
			anim_name = "Sitting_Talking" if _rng.randf() < 0.5 else "Sitting_Idle"
		"drive":
			anim_name = "Driving"
		_:
			anim_name = "Idle"

	if _anim.has_animation(anim_name):
		_anim.play(anim_name, 0.25, speed)

## Explicit backend / interaction action contract (no arbitrary code execution).
func apply_action(action: Dictionary, player_node: Node3D = null) -> void:
	var kind := String(action.get("type", "idle"))
	match kind:
		"face_player":
			_face_target = player_node
		"listen":
			_face_target = player_node
			_pause_timer = 999.0
			_play_state("listen")
		"talk":
			_face_target = player_node
			_pause_timer = 999.0
			_play_state("talk")
		"bark":
			_face_target = player_node
			_pause_timer = 2.4
			_bark_timer = 2.4
			_play_state("talk")
		"walk_to":
			if action.has("target") and action["target"] is Vector3:
				_face_target = null
				_override_target = action["target"]
				_has_override_target = true
		"work":
			_face_target = null
			_play_state("work")
		"return_idle", "idle":
			_face_target = null
			_has_override_target = false
			_pause_timer = 0.0
			_play_state(default_state if stationary else "walk")
