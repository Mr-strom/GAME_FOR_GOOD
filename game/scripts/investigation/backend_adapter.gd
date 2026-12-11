extends Node

## Base backend integration contract for Phase 3A -> Phase 4 Python/OpenVINO handoff.
## All methods accept and return JSON-compatible Dictionaries/Strings with stable IDs.

signal dialogue_response_received(npc_id: String, response: Dictionary)
signal evidence_state_updated(evidence_id: String, discovered: bool)
signal objective_updated(objective_text: String)

func request_npc_interaction(_npc_id: String) -> Dictionary:
	return {}

func submit_player_dialogue(_npc_id: String, _player_text: String) -> Dictionary:
	return {}

func end_npc_interaction(_npc_id: String) -> void:
	pass

func request_evidence_inspection(_evidence_id: String) -> Dictionary:
	return {}

func report_evidence_discovered(_evidence_id: String, _payload: Dictionary = {}) -> bool:
	return false

func get_current_objective() -> String:
	return ""
