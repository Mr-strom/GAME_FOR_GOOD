extends "res://scripts/investigation/backend_adapter.gd"

## Replaceable local mock adapter for standalone Phase 3B mission demonstration.
## Holds temporary progression, dialogue, evidence-presentation, and decision logic
## until the Phase 4 Python/OpenVINO backend is connected.

const CATALOG := preload("res://scripts/investigation/evidence_catalog.gd")

const MISSION_TITLES := {
	"mission_1_voices_of_old_market": "Mission 1: Voices of Old Market",
	"mission_2_beneath_the_surface": "Mission 2: Beneath the Surface",
	"mission_3_price_of_progress": "Mission 3: The Price of Progress",
}

const DECISIONS := {
	"halt_and_audit": {
		"decision_id": "halt_and_audit",
		"title": "Halt Construction & Order Formal Audit",
		"summary": "Suspend Bhalerao's Ward 04 contract immediately, clear the west drain, and audit File #409.",
		"tradeoff": "Protects long-term drainage integrity, but delays pre-monsoon works and provokes political pushback.",
	},
	"mandate_corrective_work": {
		"decision_id": "mandate_corrective_work",
		"title": "Mandate Corrective 450 mm Culverts & Drain Clearance",
		"summary": "Require the contractor to replace undersized 300 mm pipes with 450 mm culverts at their own expense.",
		"tradeoff": "Balances schedule with engineering standards, if municipal oversight strictly enforces compliance.",
	},
	"escalate_to_state_vigilance": {
		"decision_id": "escalate_to_state_vigilance",
		"title": "Escalate Evidence to Higher Municipal Authorities",
		"summary": "Forward the blueprint mismatch and File #409 payment irregularities to State Vigilance.",
		"tradeoff": "Establishes institutional accountability, but risks bureaucratic delay while drains remain vulnerable.",
	},
	"approve_continued_work": {
		"decision_id": "approve_continued_work",
		"title": "Approve Continued Construction Without Intervention",
		"summary": "Allow work to proceed on schedule without challenging File #409 or replacing the stacked pipes.",
		"tradeoff": "Avoids immediate confrontation, but leaves Ward 04 exposed to severe future flooding.",
	},
}

var _discovered: Dictionary = {}
var _talked_npcs: Dictionary = {}
var _presented_pairs: Dictionary = {} # "npc_id:evidence_id" -> true
var _findings: Array[String] = []
var _completed_missions: Array[String] = []
var _completed_objectives: Array[String] = []
var _active_mission := "mission_1_voices_of_old_market"
var _current_objective := "Speak to Fatima Sheikh near the vegetable market and examine the community noticeboard."
var _discrepancy_found := false
var _confronted_bhalerao := false
var _decision_ready := false
var _final_decision := ""
var simulate_delay_sec := 0.0
var simulate_error := false

func _ready() -> void:
	_emit_mission_snapshot()

func request_npc_interaction(npc_id: String) -> Dictionary:
	var first_time := not _talked_npcs.has(npc_id)
	_talked_npcs[npc_id] = true

	var info := _npc_greeting_for_state(npc_id, first_time)
	_evaluate_progression()
	if info.has("discover_location"):
		var dl: Dictionary = info["discover_location"]
		location_discovered.emit(String(dl["id"]), String(dl["label"]), String(dl["note"]))
	var resp := {
		"npc_id": npc_id,
		"display_name": info["display_name"],
		"role": info["role"],
		"text": info["text"],
		"summary": info["summary"],
		"audio_path": info.get("audio_path", ""),
		"action": {"type": "talk"},
		"is_temporary": true,
	}
	dialogue_response_received.emit(npc_id, resp)
	return resp

func _npc_greeting_for_state(npc_id: String, _first_time: bool) -> Dictionary:
	match npc_id:
		"fatima_sheikh":
			var txt := "[Temporary Script] Officer, thank goodness someone from the Council is finally here. Every light rain floods the west curb. Check the residents' petition on the noticeboard right behind me."
			var audio := "res://assets/phase4b/voices/fatima_greet.wav"
			if _discovered.has("blocked_drain_rubble"):
				txt = "[Temporary Script] So you saw the rubble in the west drain yourself! That debris came straight from Bhalerao's work site."
				audio = "res://assets/phase4b/voices/fatima_drain.wav"
			return {
				"display_name": "Fatima Sheikh",
				"role": "Community Representative",
				"text": txt,
				"audio_path": audio,
				"summary": "Community representative raising Ward 04 drainage overflow complaints.",
			}
		"bhalerao":
			var txt := "[Temporary Script] Morning, junior officer. Our crew is working fast to finish Ward 04 before the rains. Unless you have engineering proof, don't slow us down."
			var audio := "res://assets/phase4b/voices/bhalerao_greet.wav"
			if _confronted_bhalerao:
				txt = "[Temporary Script] Look, File #409 was cleared because the Council wanted fast results. Talk to Nair if you want to argue specifications."
				audio = "res://assets/phase4b/voices/bhalerao_confront.wav"
			return {
				"display_name": "Contractor Bhalerao",
				"role": "Civil Contractor",
				"text": txt,
				"audio_path": audio,
				"summary": "Contractor executing the Ward 04 Old Market culvert and paving work.",
			}
		"chief_engineer_nair":
			var txt := "[Temporary Script] Welcome to the Municipal Office. I approved the 1995 Ward 04 drainage blueprint—450 mm reinforced concrete culverts. The blueprint and File #409 are on my desk."
			var audio := "res://assets/phase4b/voices/nair_greet.wav"
			if _decision_ready and _final_decision == "":
				txt = "[Temporary Script] You have gathered the field evidence and confronted Bhalerao. Submit your formal Ward 04 ruling whenever you are ready."
				audio = "res://assets/phase4b/voices/nair_decision.wav"
			return {
				"display_name": "Chief Engineer Nair",
				"role": "Municipal Engineer",
				"text": txt,
				"audio_path": audio,
				"summary": "Senior municipal engineer responsible for Ward 04 technical standards.",
			}
		"arjun_rane":
			return {
				"display_name": "Arjun Rane",
				"role": "Political Rival",
				"text": "[Temporary Script] People in Old Market remember who fixed the drains—and who rushed File #409 through accounts before the monsoon.",
				"audio_path": "res://assets/phase4b/voices/arjun_greet.wav",
				"summary": "Local political figure monitoring Council accountability in Ward 04.",
			}
		"worker_tea_vendor":
			return {
				"display_name": "Chaiwala",
				"role": "Tea Stall Vendor",
				"text": "[Temporary Script] Cutting chai, sahab? Fatima-ji was just talking to shopkeepers near the Sabzi Mandi noticeboard—north up the street on this side.",
				"audio_path": "res://assets/phase4b/voices/chaiwala_greet.wav",
				"summary": "Tea stall owner near the south end of Old Market.",
				"discover_location": {"id": "VegetableMarket", "label": "Ganesh Sabzi Mandi", "note": "Chaiwala pointed toward the market & noticeboard north on the east side."},
			}
		"worker_tea_customer":
			return {
				"display_name": "Morning Regular",
				"role": "Resident",
				"text": "[Temporary Script] If you walk through the lane right behind this tea stall, you'll reach Shanti Nagar courtyard. Folks there have been worried about water supply.",
				"summary": "Regular customer at Maharashtra Tea Stall.",
				"discover_location": {"id": "ShantiNagarResidential", "label": "Shanti Nagar Courtyard", "note": "Alley behind the tea stall leads to Shanti Nagar residential courtyard."},
			}
		"worker_veg_vendor_1", "worker_veg_vendor_2":
			return {
				"display_name": "Sabzi Vendor",
				"role": "Market Vendor",
				"text": "[Temporary Script] Stagnant water backs up from that west drain every week. Check the petition on the noticeboard, or walk east behind our stalls to Jal Kendra.",
				"summary": "Vendor at Ganesh Sabzi Mandi.",
				"discover_location": {"id": "PublicWaterSupply", "label": "Jal Kendra Water Supply", "note": "East lane behind Sabzi Mandi leads to the public water tap."},
			}
		"worker_construction_1":
			return {
				"display_name": "Mason",
				"role": "Construction Worker",
				"text": "[Temporary Script] We're stacking pipes and mortar for the culvert run. Follow the yard west if you want to see the main trench and 450 mm culvert rings.",
				"summary": "Mason working at the Ward 04 construction site.",
				"discover_location": {"id": "InfrastructureYard", "label": "West Culvert Yard", "note": "Main drainage trench and culvert rings lie west of the construction gate."},
			}
		"worker_municipal_clerk":
			return {
				"display_name": "Municipal Clerk",
				"role": "Municipal Staff",
				"text": "[Temporary Script] The Ward 04 records room is inside to your left, and Chief Engineer Nair's office is on the right.",
				"audio_path": "res://assets/phase4b/voices/clerk_greet.wav",
				"summary": "Front-desk clerk at the Municipal Office.",
				"discover_location": {"id": "MunicipalInterior", "label": "Municipal Records & Offices", "note": "Records Room (left) and Engineer's Office (right) inside the Municipal doorway."},
			}
		"worker_records_clerk":
			return {
				"display_name": "Records Clerk",
				"role": "Municipal Archivist",
				"text": "[Temporary Script] Most 1995–96 Ward 04 files are logged in these cabinets, though File #409 was pulled out to the porch desk earlier.",
				"summary": "Archivist inside the Municipal Records Room.",
			}
		"res_shanti_1", "res_shanti_2":
			return {
				"display_name": "Shanti Nagar Resident",
				"role": "Local Resident",
				"text": "[Temporary Script] Morning, officer. Our courtyard stays dry, but the public water tap north at Jal Kendra barely trickles after 8 a.m.",
				"summary": "Resident of Shanti Nagar courtyard.",
				"discover_location": {"id": "PublicWaterSupply", "label": "Jal Kendra Water Supply", "note": "Shanti Nagar residents report low morning pressure at Jal Kendra."},
			}
		"water_resident_1", "water_resident_2":
			return {
				"display_name": "Jal Kendra Resident",
				"role": "Local Resident",
				"text": "[Temporary Script] The public tap at Jal Kendra barely trickles in the morning, and the pipe near the base keeps leaking into the courtyard.",
				"audio_path": "res://assets/phase4b/voices/water_res_greet.wav",
				"summary": "Resident waiting for water at Jal Kendra.",
				"discover_location": {"id": "PublicWaterSupply", "label": "Jal Kendra Water Supply", "note": "Observed leaking pipe base and uneven water availability at Jal Kendra."},
			}
		"worker_mechanic":
			return {
				"display_name": "Cycle Mechanic",
				"role": "Workshop Mechanic",
				"text": "[Temporary Script] Welcome to Karigar Galli, sahab. Follow this lane north past Neem Chowk and you'll reach the big culvert yard.",
				"audio_path": "res://assets/phase4b/voices/mechanic_greet.wav",
				"summary": "Mechanic at Janata Cycle & Scooter Repair in Karigar Galli.",
				"discover_location": {"id": "KarigarGalliWorkshop", "label": "Karigar Galli & Neem Chowk", "note": "Mechanic noted the west lane connects past Neem Chowk to the Culvert Yard."},
			}
		_:
			return {
				"display_name": npc_id.capitalize(),
				"role": "Citizen",
				"text": "[Temporary Script] Good morning, officer.",
				"summary": "",
			}

func get_suggested_questions(npc_id: String) -> Array[String]:
	match npc_id:
		"fatima_sheikh":
			var qs: Array[String] = ["What problems have residents been facing?", "How long has the drainage issue existed?"]
			if _discovered.has("blocked_drain_rubble"):
				qs.append("Has anyone reported this rubble to the Municipal Office?")
			return qs
		"bhalerao":
			var qs: Array[String] = ["Why were smaller drainage pipes installed?", "Were these material changes approved?"]
			if _discovered.has("historical_approval_record"):
				qs.append("How was File #409 cleared without inspection?")
			return qs
		"chief_engineer_nair":
			var qs: Array[String] = ["Does construction match the approved plan?", "Who authorized File #409?"]
			if _discovered.has("construction_material_sample") and _discovered.has("municipal_drainage_blueprint"):
				qs.append("Explain the 300 mm vs 450 mm pipe discrepancy.")
			return qs
		"arjun_rane":
			return ["What happens if the Council delays?", "Do you know about File #409?"]
		"worker_tea_vendor":
			return ["Where can I find Fatima Sheikh?", "What are people talking about today?"]
		"res_shanti_1", "res_shanti_2", "water_resident_1", "water_resident_2":
			return ["How is the water supply in this neighbourhood?", "Where does the water line run?"]
		"worker_municipal_clerk", "worker_records_clerk":
			return ["Where are Ward 04 records stored?", "Where is Chief Engineer Nair?"]
		_:
			return ["What have you noticed in Old Market today?"]

func get_pedestrian_bark(npc_id: String) -> Dictionary:
	var barks := [
		"Good morning, officer! Busy day at Sabzi Mandi.",
		"The Municipal Office is straight at the north end of this road.",
		"Watch your step near the west drain—it's been backed up since Tuesday.",
		"Chaiwala's ginger tea is the best way to start a shift in Ward 04.",
		"If you head east behind the tea stall, Shanti Nagar is much quieter.",
	]
	var idx := absi(hash(npc_id)) % barks.size()
	return {"npc_id": npc_id, "text": barks[idx], "is_temporary": true}

func submit_player_dialogue(npc_id: String, player_text: String) -> Dictionary:
	if simulate_delay_sec > 0.0:
		await get_tree().create_timer(simulate_delay_sec).timeout
	if simulate_error:
		return {"npc_id": npc_id, "error": true, "text": "[Connection Timeout] Backend unavailable. Please try again.", "is_temporary": true}
	var clean := player_text.strip_edges()
	var lower := clean.to_lower()
	var reply := ""
	match npc_id:
		"fatima_sheikh":
			if "rubble" in lower or "who" in lower or "contractor" in lower:
				reply = "[Temporary Script] Watch the west roadside drain across from the market—cartloads from the construction site were tipped right beside the grate."
			else:
				reply = "[Temporary Script] The west curb channel near the public tap overflows first. Please inspect it and read the noticeboard petition."
		"bhalerao":
			if "pipe" in lower or "300" in lower or "material" in lower:
				reply = "[Temporary Script] Supply delays happen, officer. Show me a signed municipal blueprint or audit order if you want to halt my crew."
			elif "payment" in lower or "409" in lower or "clear" in lower:
				reply = "[Temporary Script] Accounts cleared File #409 because the Ward needed quick paving before July."
			else:
				reply = "[Temporary Script] Don't waste time on rumors. Present concrete records if you have an objection."
		"chief_engineer_nair":
			if "409" in lower or "file" in lower or "sign" in lower:
				reply = "[Temporary Script] Tranches 1 and 2 were expedited above my desk before my final site sign-off. That irregularity is documented in File #409."
				_record_finding("Nair confirms File #409 payments were expedited without final site inspection.")
			else:
				reply = "[Temporary Script] Blueprint CMC/W4/1995-B mandates 450 mm culverts and zero debris within 5 metres of the channel."
		"arjun_rane":
			reply = "[Temporary Script] If the drains fail this monsoon, voters will blame the entire Council—not just Bhalerao."
		_:
			reply = "[Temporary Script] Thank you for asking, officer. Everything in Old Market is tied to that drainage work."

	var resp := {"npc_id": npc_id, "text": reply, "action": {"type": "talk"}, "is_temporary": true}
	dialogue_response_received.emit(npc_id, resp)
	return resp

func present_evidence_to_npc(npc_id: String, evidence_id: String) -> Dictionary:
	if not _discovered.has(evidence_id):
		return {"npc_id": npc_id, "text": "[Temporary Script] You have not collected that evidence yet.", "is_temporary": true}

	_presented_pairs["%s:%s" % [npc_id, evidence_id]] = true
	var reply := ""
	var audio := ""
	match npc_id:
		"bhalerao":
			_confronted_bhalerao = true
			if evidence_id == "municipal_drainage_blueprint" or evidence_id == "construction_material_sample":
				reply = "[Temporary Script] Wait—you pulled CMC/W4/1995-B and measured the site pipes? Fine. The 450 mm stock was back-ordered, so I used what was in the yard. File #409 already cleared my first two tranches!"
				audio = "res://assets/phase4b/voices/bhalerao_confront.wav"
				_record_finding("Confronted Bhalerao: admitted substituting narrower 300 mm pipes due to supply/schedule.")
			elif evidence_id == "blocked_drain_rubble":
				reply = "[Temporary Script] A few labourers dumped excess mortar by the curb. We can sweep it before inspection—no need to file a formal complaint."
				_record_finding("Bhalerao downplayed the blocked drain rubble as minor crew negligence.")
			elif evidence_id == "historical_approval_record":
				reply = "[Temporary Script] File #409 is signed! You can't pin administrative expedition on me alone—the Municipal Office wanted Old Market paved before monsoon."
				_record_finding("Bhalerao cited File #409's early clearance to deflect sole responsibility.")
			else:
				reply = "[Temporary Script] Residents always complain during road work, officer. That petition proves nothing."
		"chief_engineer_nair":
			if evidence_id == "construction_material_sample" or evidence_id == "blocked_drain_rubble":
				reply = "[Temporary Script] This confirms my worst fear—300 mm pipes and rubble inside the 450 mm culvert line. You have enough proof to issue a formal Ward 04 ruling."
				_record_finding("Chief Engineer Nair verified the field evidence contradicts CMC/W4/1995-B.")
			elif evidence_id == "historical_approval_record":
				reply = "[Temporary Script] File #409 bypassed my final inspection sign-off. Confront Bhalerao or prepare your formal ruling."
			else:
				reply = "[Temporary Script] Noted, officer. Keep cross-referencing the field observations with the blueprint."
		"fatima_sheikh":
			reply = "[Temporary Script] Thank you for documenting this, officer. Please make sure the Municipal Office doesn't bury it."
		"arjun_rane":
			reply = "[Temporary Script] Explosive proof, officer. How you rule on this will define Chandrapur's monsoon."
		_:
			reply = "[Temporary Script] I'm not sure what to make of that document, sahab."

	_evaluate_progression()
	var resp := {"npc_id": npc_id, "evidence_id": evidence_id, "text": reply, "audio_path": audio, "action": {"type": "talk"}, "is_temporary": true}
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

	if _discovered.has("construction_material_sample") and _discovered.has("municipal_drainage_blueprint") and not _discrepancy_found:
		_discrepancy_found = true
		_record_finding("Established Fact: Site pipes (~300 mm) violate Blueprint CMC/W4/1995-B (450 mm culvert standard).")

	_evaluate_progression()
	return true

func _record_finding(text: String) -> void:
	if text == "" or _findings.has(text):
		return
	_findings.append(text)
	finding_recorded.emit(text)

func _evaluate_progression() -> void:
	# Mission 1: Talked to Fatima Sheikh AND collected community_drainage_complaint
	if not _completed_missions.has("mission_1_voices_of_old_market"):
		if _talked_npcs.has("fatima_sheikh") and _discovered.has("community_drainage_complaint"):
			_completed_missions.append("mission_1_voices_of_old_market")
			_completed_objectives.append("Investigate community complaints and collect the Ward 04 petition.")
			_active_mission = "mission_2_beneath_the_surface"
			_set_objective("Inspect the west drainage channel, construction materials, and municipal blueprint.")

	# Mission 2: Collected blocked_drain_rubble + construction_material_sample + municipal_drainage_blueprint
	if _completed_missions.has("mission_1_voices_of_old_market") and not _completed_missions.has("mission_2_beneath_the_surface"):
		if _discovered.has("blocked_drain_rubble") and _discovered.has("construction_material_sample") and _discovered.has("municipal_drainage_blueprint"):
			_completed_missions.append("mission_2_beneath_the_surface")
			_completed_objectives.append("Document blocked drain, substandard site pipes, and Blueprint CMC/W4/1995-B.")
			_active_mission = "mission_3_price_of_progress"
			_set_objective("Question Chief Engineer Nair, examine File #409, and present evidence to Bhalerao.")

	# Mission 3: Talked to Nair + collected historical_approval_record + confronted Bhalerao with evidence
	if _completed_missions.has("mission_2_beneath_the_surface") and not _completed_missions.has("mission_3_price_of_progress"):
		if _talked_npcs.has("chief_engineer_nair") and _discovered.has("historical_approval_record") and _confronted_bhalerao:
			_completed_missions.append("mission_3_price_of_progress")
			_completed_objectives.append("Confront Bhalerao and review File #409 with Municipal Engineering.")
			_decision_ready = true
			_set_objective("Investigation complete — press [F] or speak to Chief Engineer Nair to submit your Ward 04 ruling.")

	_emit_mission_snapshot()

func _set_objective(text: String) -> void:
	if text == "" or text == _current_objective:
		return
	_current_objective = text
	objective_updated.emit(_current_objective)

func _emit_mission_snapshot() -> void:
	mission_updated.emit(get_mission_snapshot())

func get_current_objective() -> String:
	return _current_objective

func is_decision_ready() -> bool:
	return _decision_ready and _final_decision == ""

func get_mission_snapshot() -> Dictionary:
	return {
		"active_mission": _active_mission,
		"active_mission_title": MISSION_TITLES.get(_active_mission, "Investigation"),
		"current_objective": _current_objective,
		"completed_missions": _completed_missions.duplicate(),
		"completed_objectives": _completed_objectives.duplicate(),
		"findings": _findings.duplicate(),
		"discrepancy_found": _discrepancy_found,
		"decision_ready": _decision_ready,
		"final_decision": _final_decision,
	}

func submit_final_decision(decision_id: String) -> Dictionary:
	if _final_decision != "" or not DECISIONS.has(decision_id):
		return {}
	_final_decision = decision_id
	var d: Dictionary = DECISIONS[decision_id]
	var payload := {
		"decision_id": decision_id,
		"decision_title": d["title"],
		"decision_summary": d["summary"],
		"tradeoff": d["tradeoff"],
		"evidence_ids": _discovered.keys(),
		"completed_missions": _completed_missions.duplicate(),
		"completed_objectives": _completed_objectives.duplicate(),
		"character_interactions": _talked_npcs.keys(),
		"findings": _findings.duplicate(),
	}
	_set_objective("Ruling submitted: %s" % d["title"])
	_emit_mission_snapshot()
	decision_recorded.emit(payload)
	investigation_completed.emit(payload)
	return payload
