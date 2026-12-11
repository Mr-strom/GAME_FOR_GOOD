extends Node3D

@onready var art: Node3D = $"../RoomArt"
@onready var rotor: Node3D = art.find_child("FanRotor", true, false)
@onready var curtain: Node3D = art.find_child("CurtainArt", true, false)
@onready var television_light: OmniLight3D = $TelevisionLight

const MORNING = preload("res://assets/phase1c/morning.wav")
const STEPS = [
	preload("res://assets/phase1c/step_1.wav"),
	preload("res://assets/phase1c/step_2.wav"),
	preload("res://assets/phase1c/step_3.wav")
]

@onready var player = $"../Player"
@onready var historical: bool = get_parent().historical_room
var footsteps: AudioStreamPlayer3D
var step_length := 0.0
var next_step := 0
var elapsed := 0.0
var creak_started := false

func _ready() -> void:
	if AudioServer.get_bus_index("Room") < 0:
		AudioServer.add_bus()
		var bus := AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, "Room")
		var room_reverb := AudioEffectReverb.new()
		room_reverb.room_size = 0.32
		room_reverb.damping = 0.72
		room_reverb.wet = 0.08
		AudioServer.add_bus_effect(bus, room_reverb)
	$FanMotor.bus = &"Room"
	$DoorCreak.bus = &"Room"
	var screen := art.find_child("CRTScreen", true, false) as MeshInstance3D
	if screen and not historical:
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/phase1b/crt.gdshader")
		screen.material_override = material
	$"../EntranceDoor".opened.connect(_door_settled)
	if historical:
		$Rain.stream = MORNING
		$Rain.volume_db = -8.0
	var sources := [$Rain, $FanMotor] if historical else [$Rain, $FanMotor, $TelevisionHiss]
	for source in sources:
		var stream := source.stream.duplicate() as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
		source.stream = stream
		source.play()
	footsteps = AudioStreamPlayer3D.new()
	footsteps.volume_db = -11.0
	footsteps.bus = &"Room"
	footsteps.unit_size = 2.0
	add_child(footsteps)

func _physics_process(delta: float) -> void:
	if not player.controls_enabled or not player.is_on_floor():
		step_length = 0.0
		return
	var velocity: Vector3 = player.get_real_velocity()
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < 0.30:
		step_length = 0.0
		return
	step_length += speed * delta
	if step_length >= 0.67:
		step_length -= 0.67
		footsteps.global_position = player.global_position + Vector3(0, 0.15, 0)
		footsteps.stream = STEPS[next_step]
		next_step = (next_step + 1) % STEPS.size()
		footsteps.pitch_scale = [0.97, 1.02, 1.0][next_step]
		footsteps.play()

func _process(delta: float) -> void:
	elapsed += delta
	rotor.rotate_y(delta * 2.4)
	television_light.light_energy = 0.24 + 0.023 * sin(elapsed * 3.3) + 0.011 * sin(elapsed * 8.2)
	curtain.rotation.z = 0.004 * sin(elapsed * 1.5)
	if $"../EntranceDoor".opening_started and not creak_started:
		creak_started = true
		$DoorCreak.play()

func _door_settled() -> void:
	var mix := create_tween().set_parallel()
	for source in [$Rain, $FanMotor, $TelevisionHiss]:
		mix.tween_property(source, "volume_db", -55.0, 1.1)
