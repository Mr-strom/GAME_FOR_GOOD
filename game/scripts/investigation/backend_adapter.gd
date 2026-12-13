extends Node

## Backend integration contract for Phase 3B -> Phase 4 Python/OpenVINO handoff.
## All methods accept and return JSON-compatible Dictionaries/Arrays/Strings with stable IDs.

signal dialogue_response_received(npc_id: String, response: Dictionary)
signal evidence_state_updated(evidence_id: String, discovered: bool)
signal objective_updated(objective_text: String)
signal mission_updated(mission_snapshot: Dictionary)
signal finding_recorded(finding_text: String)
signal decision_recorded(decision_payload: Dictionary)
signal investigation_completed(completion_payload: Dictionary)
signal location_discovered(location_id: String, label: String, hint_note: String)

func request_npc_interaction(_npc_id: String) -> Dictionary:
	return {}

func submit_player_dialogue(_npc_id: String, _player_text: String) -> Dictionary:
	return {}

func get_pedestrian_bark(_npc_id: String) -> Dictionary:
	return {}

func present_evidence_to_npc(_npc_id: String, _evidence_id: String) -> Dictionary:
	return {}

func get_suggested_questions(_npc_id: String) -> Array[String]:
	return []

func end_npc_interaction(_npc_id: String) -> void:
	pass

func request_evidence_inspection(_evidence_id: String) -> Dictionary:
	return {}

func report_evidence_discovered(_evidence_id: String, _payload: Dictionary = {}) -> bool:
	return false

func get_current_objective() -> String:
	return ""

func get_mission_snapshot() -> Dictionary:
	return {}

func is_decision_ready() -> bool:
	return false

func submit_final_decision(_decision_id: String) -> Dictionary:
	return {}
