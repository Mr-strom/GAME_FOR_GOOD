extends Node3D

const BROADCAST = preload("res://assets/television/chandrapur_news.ogv")
const NEWS_AUDIO = preload("res://assets/television/chandrapur_news.wav")
const SCREEN = preload("res://assets/television/broadcast_screen.gdshader")

var video: VideoStreamPlayer
var speaker: AudioStreamPlayer3D
var stopping := false

func _ready() -> void:
	var surface := get_parent().get_node("RoomArt").find_child("CRTScreen", true, false) as MeshInstance3D
	var viewport := SubViewport.new()
	viewport.size = Vector2i(576, 432)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	video = VideoStreamPlayer.new()
	video.stream = BROADCAST
	video.expand = true
	video.volume_db = -80.0
	video.size = Vector2(viewport.size)
	video.finished.connect(_play_loop)
	viewport.add_child(video)
	speaker = AudioStreamPlayer3D.new()
	speaker.stream = NEWS_AUDIO
	speaker.volume_db = -15.0
	speaker.bus = &"Room" if AudioServer.get_bus_index("Room") >= 0 else &"Master"
	speaker.unit_size = 0.84
	speaker.max_distance = 8.0
	add_child(speaker)
	var material := ShaderMaterial.new()
	material.shader = SCREEN
	material.set_shader_parameter("broadcast", viewport.get_texture())
	surface.material_override = material
	_play_loop()

func _play_loop() -> void:
	if not stopping:
		video.play()
		speaker.play()

func fade_out() -> void:
	stopping = true
	create_tween().tween_property(speaker, "volume_db", -60.0, 1.05)
