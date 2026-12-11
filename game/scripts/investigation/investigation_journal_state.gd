extends RefCounted

## Presentation-layer investigation journal state.
## Mirrors externally supplied objective, evidence, character, and note state.

signal journal_changed

var current_objective := "Investigate the drainage complaints near Old Market."
var collected_evidence: Dictionary = {} # evidence_id -> Dictionary
var known_characters: Dictionary = {}   # npc_id -> Dictionary
var notes: Array[String] = []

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

func add_note(text: String) -> void:
	if text == "" or notes.has(text):
		return
	notes.append(text)
	journal_changed.emit()
