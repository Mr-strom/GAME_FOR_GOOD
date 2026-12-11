extends "res://scripts/investigation/backend_adapter.gd"

## Replaceable local mock adapter for standalone Phase 3A frontend validation.
## Clearly marks all responses as temporary scripted placeholders (not AI).

const CATALOG := preload("res://scripts/investigation/evidence_catalog.gd")

const MOCK_GREETINGS := {
	"fatima_sheikh": {
		"display_name": "Fatima Sheikh",
		"role": "Community Representative",
		"text": "[Temporary Script] Officer, the west roadside drains near Old Market have been overflowing since Bhalerao's crew started dumping rubble beside the grates. Please check the blocked drain and the noticeboard.",
		"summary": "Community representative raising drainage overflow complaints in Ward 04.",
	},
	"bhalerao": {
		"display_name": "Contractor Bhalerao",
		"role": "Civil Contractor",
		"text": "[Temporary Script] Every trench and pipe here was cleared by the Municipal Office, sahab. Don't listen to market gossip—our work is completely by the book.",
		"summary": "Contractor overseeing the Ward 04 Old Market culvert and paving work.",
	},
	"chief_engineer_nair": {
		"display_name": "Chief Engineer Nair",
		"role": "Municipal Engineer",
		"text": "[Temporary Script] I signed the 1995 Ward 04 storm-drainage blueprint for 450 mm culverts. Check the blueprint on the table and compare it with what is actually stacked at the site.",
		"summary": "Senior municipal engineer responsible for Ward 04 technical specifications.",
	},
	"arjun_rane": {
		"display_name": "Arjun Rane",
		"role": "Political Rival",
		"text": "[Temporary Script] Half of Old Market is watching how the Council handles these drainage complaints before the monsoon arrives.",
		"summary": "Local political figure monitoring civic dissatisfaction in Ward 04.",
	},
	"worker_tea_vendor": {
		"display_name": "Chaiwala",
		"role": "Tea Stall Vendor",
		"text": "[Temporary Script] Cutting chai, sahab? People at the market have been talking about the choked drain all morning.",
		"summary": "Tea stall owner near the south end of Old Market.",
	},
	"worker_veg_vendor_1": {
		"display_name": "Sabzi Vendor",
		"role": "Market Vendor",
		"text": "[Temporary Script] Water pools right outside our stalls whenever it drizzles. Fatima-ji posted the residents' petition on the board.",
		"summary": "Vegetable vendor at Ganesh Sabzi Mandi.",
	},
}

var _discovered: Dictionary = {}
var _current_objective := "Investigate the drainage complaints near Old Market."

func request_npc_interaction(npc_id: String) -> Dictionary:
	var data: Dictionary = MOCK_GREETINGS.get(npc_id, {
		"display_name": npc_id.capitalize(),
		"role": "Citizen",
		"text": "[Temporary Script] Good morning, officer.",
		"summary": "",
	})
	var resp := {
		"npc_id": npc_id,
		"display_name": data["display_name"],
		"role": data["role"],
		"text": data["text"],
		"summary": data.get("summary", ""),
		"action": {"type": "talk"},
		"is_temporary": true,
	}
	dialogue_response_received.emit(npc_id, resp)
	return resp

func submit_player_dialogue(npc_id: String, player_text: String) -> Dictionary:
	var clean := player_text.strip_edges()
	var reply_text := ""
	if npc_id == "fatima_sheikh":
		reply_text = "[Temporary Script] You asked: \"%s\" — Check the west roadside drain channel across from the market; the rubble is right there." % clean
	elif npc_id == "bhalerao":
		reply_text = "[Temporary Script] You asked: \"%s\" — Take it up with the Municipal Office if you have questions about File #409." % clean
	elif npc_id == "chief_engineer_nair":
		reply_text = "[Temporary Script] You asked: \"%s\" — The blueprint and approval file #409 are both here at the Municipal porch." % clean
	else:
		reply_text = "[Temporary Script] Received your question (\"%s\"). Full contextual AI dialogue will be handled by the Phase 4 OpenVINO backend." % clean

	var resp := {
		"npc_id": npc_id,
		"text": reply_text,
		"action": {"type": "talk"},
		"is_temporary": true,
	}
	dialogue_response_received.emit(npc_id, resp)
	return resp

func request_evidence_inspection(evidence_id: String) -> Dictionary:
	var entry := CATALOG.get_entry(evidence_id)
	if entry.is_empty():
		return {}
	entry["discovered"] = _discovered.has(evidence_id)
	return entry

func report_evidence_discovered(evidence_id: String, _payload: Dictionary = {}) -> bool:
	if _discovered.has(evidence_id):
		return false
	_discovered[evidence_id] = true
	evidence_state_updated.emit(evidence_id, true)
	if evidence_id == "blocked_drain_rubble":
		_current_objective = "Evidence collected — blocked drainage channel."
		objective_updated.emit(_current_objective)
	elif _discovered.size() >= 3 and _current_objective == "Evidence collected — blocked drainage channel.":
		_current_objective = "Review Municipal records & evidence in your Journal [J]."
		objective_updated.emit(_current_objective)
	return true

func get_current_objective() -> String:
	return _current_objective
