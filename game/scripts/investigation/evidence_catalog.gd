extends RefCounted

## Configurable catalog of Phase 3A inspectable evidence definitions.
## Content is kept separate from interaction mechanics so missions/backend can extend or override it.

const ITEMS := {
	"community_drainage_complaint": {
		"evidence_id": "community_drainage_complaint",
		"title": "Ward 04 Residents' Drainage Petition",
		"description": "Signed by 18 Old Market shopkeepers and Sabzi Mandi vendors. Reports recurring storm-drain overflow along the west curb caused by dumped construction rubble.",
		"category": "document",
		"source_location": "Community Noticeboard (Sabzi Mandi)",
		"related_npc_ids": ["fatima_sheikh"],
		"texture_path": "res://assets/phase3a/docs/community_drainage_complaint.png",
		"note": "Residents point to contractor rubble near the west curb grates.",
	},
	"blocked_drain_rubble": {
		"evidence_id": "blocked_drain_rubble",
		"title": "Choked Roadside Drain Rubble",
		"description": "Broken brickbats, hardened mortar lumps, and discarded cement sacks obstructing water flow inside the west roadside drainage channel.",
		"category": "infrastructure",
		"source_location": "West Roadside Drainage Channel",
		"related_npc_ids": ["fatima_sheikh", "bhalerao"],
		"texture_path": "res://assets/phase3a/docs/blocked_drain_rubble.png",
		"note": "West roadside drain is physically blocked by construction debris.",
	},
	"construction_material_sample": {
		"evidence_id": "construction_material_sample",
		"title": "Substandard Pipe & Aggregate Sample",
		"description": "Culvert pipes stacked at Bhalerao's work site appear narrower than the 450 mm municipal specification, alongside silty aggregate and unsealed cement sacks.",
		"category": "physical_evidence",
		"source_location": "Old Market Construction Site",
		"related_npc_ids": ["bhalerao", "chief_engineer_nair"],
		"texture_path": "res://assets/phase3a/docs/construction_material_sample.png",
		"note": "Site pipes do not match the 450 mm storm-drain standard.",
	},
	"municipal_drainage_blueprint": {
		"evidence_id": "municipal_drainage_blueprint",
		"title": "Ward 04 Storm Drainage Blueprint (1995)",
		"description": "Engineering drawing CMC/W4/1995-B signed by Chief Engineer Nair. Mandates 450 mm reinforced concrete culverts and prohibits debris within 5.0 m of the drain.",
		"category": "document",
		"source_location": "Chandrapur Municipal Office",
		"related_npc_ids": ["chief_engineer_nair", "bhalerao"],
		"texture_path": "res://assets/phase3a/docs/municipal_drainage_blueprint.png",
		"note": "Blueprint requires 450 mm culverts—contradicts materials on site.",
	},
	"historical_approval_record": {
		"evidence_id": "historical_approval_record",
		"title": "Contract Approval File #409",
		"description": "Municipal accounts record showing payment tranches 1 & 2 cleared for Bhalerao Constructions without a completed site-inspection sign-off.",
		"category": "document",
		"source_location": "Municipal Records Porch",
		"related_npc_ids": ["chief_engineer_nair", "bhalerao", "arjun_rane"],
		"texture_path": "res://assets/phase3a/docs/historical_approval_record.png",
		"note": "Contractor payments were cleared without inspection sign-off.",
	},
}

static func get_entry(evidence_id: String) -> Dictionary:
	return ITEMS.get(evidence_id, {}).duplicate(true)
