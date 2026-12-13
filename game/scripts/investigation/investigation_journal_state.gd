extends RefCounted

## Presentation-layer investigation journal state.
## Mirrors externally supplied mission, objective, evidence, character, and finding state.

signal journal_changed

var active_mission_title := "Mission 1: Voices of Old Market"
var current_objective := "Speak to Fatima Sheikh near the vegetable market and examine the community noticeboard."
var completed_objectives: Array[String] = []
var collected_evidence: Dictionary = {} # evidence_id -> Dictionary
var known_characters: Dictionary = {}   # npc_id -> Dictionary
var discovered_locations: Dictionary = {} # location_id -> Dictionary
var notes: Array[String] = []
var discrepancy_found := false

func apply_mission_snapshot(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	active_mission_title = String(snap.get("active_mission_title", active_mission_title))
	current_objective = String(snap.get("current_objective", current_objective))
	discrepancy_found = bool(snap.get("discrepancy_found", discrepancy_found))
	var comp: Array = snap.get("completed_objectives", [])
	completed_objectives.clear()
	for c in comp:
		completed_objectives.append(String(c))
	for f in snap.get("findings", []):
		var ft := String(f)
		if ft != "" and not notes.has(ft):
			notes.append(ft)
	journal_changed.emit()

func set_objective(text: String) -> void:
	if text == "" or text == current_objective:
		return
	current_objective = text
	journal_changed.emit()

func has_evidence(evidence_id: String) -> bool:
	return collected_evidence.has(evidence_id)

func add_evidence(entry: Dictionary) -> bool:
	var eid := String(entry.get("evidence_id", ""))
	if eid == "" or collected_evidence.has(eid):
		return false
	var copy := entry.duplicate(true)
	copy["discovered"] = true
	collected_evidence[eid] = copy
	var note_text := String(copy.get("note", ""))
	if note_text != "" and not notes.has(note_text):
		notes.append(note_text)
	journal_changed.emit()
	return true

func register_character(npc_id: String, display_name: String, role_label: String, summary: String = "") -> void:
	if npc_id == "":
		return
	var is_new := not known_characters.has(npc_id)
	known_characters[npc_id] = {
		"npc_id": npc_id,
		"display_name": display_name,
		"role": role_label,
		"summary": summary,
	}
	if is_new:
		journal_changed.emit()

func register_location(location_id: String, label: String, hint_note: String) -> bool:
	if location_id == "" or discovered_locations.has(location_id):
		return false
	discovered_locations[location_id] = {
		"location_id": location_id,
		"label": label,
		"hint": hint_note,
	}
	add_note("[Location] %s — %s" % [label, hint_note])
	journal_changed.emit()
	return true

func add_note(text: String) -> void:
	if text == "" or notes.has(text):
		return
	notes.append(text)
	journal_changed.emit()
