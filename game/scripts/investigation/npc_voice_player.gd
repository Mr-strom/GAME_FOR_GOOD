extends AudioStreamPlayer3D

## Spatial 3D voice playback controller for Old Market NPCs.
## Supports pre-generated WAV paths, runtime AudioStreamWAV buffers, and clean cancellation.

signal voice_started(npc_id: String)
signal voice_finished(npc_id: String)

var _active_npc_id := ""

func _ready() -> void:
	max_distance = 16.0
	unit_size = 2.5
	volume_db = -3.0
	finished.connect(_on_finished)

func play_from_response(npc_id: String, npc_node: Node3D, response: Dictionary) -> bool:
	stop_voice()
	if npc_node and is_instance_valid(npc_node):
		global_position = npc_node.global_position + Vector3(0.0, 1.55, 0.0)

	var audio_stream: AudioStream = null
	if response.has("audio_stream") and response["audio_stream"] is AudioStream:
		audio_stream = response["audio_stream"]
	elif response.has("audio_path"):
		var path := String(response["audio_path"])
		if path != "" and ResourceLoader.exists(path):
			audio_stream = load(path) as AudioStream

	if not audio_stream:
		return false

	_active_npc_id = npc_id
	stream = audio_stream
	pitch_scale = float(response.get("voice_pitch", 1.0))
	play()
	voice_started.emit(npc_id)
	return true

func stop_voice() -> void:
	var prev := _active_npc_id
	_active_npc_id = ""
	if playing:
		stop()
	if prev != "":
		voice_finished.emit(prev)

func _on_finished() -> void:
	var prev := _active_npc_id
	_active_npc_id = ""
	if prev != "":
		voice_finished.emit(prev)
