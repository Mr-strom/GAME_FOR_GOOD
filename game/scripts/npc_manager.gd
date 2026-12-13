extends Node3D

## Manages Old Market story NPCs, working shopkeepers/laborers, and dynamic pedestrians.
## Exposes the Phase 2B -> Phase 4 Python/OpenVINO backend integration contract.

signal npc_interaction_requested(npc_id: String)
signal npc_interaction_ended(npc_id: String)

const NPC_SCRIPT := preload("res://scripts/npc_character.gd")

var _npcs: Dictionary = {}
var _active_npc_id := ""

func _ready() -> void:
	_spawn_story_npcs()
	_spawn_working_npcs()
	_spawn_pedestrians()
	_spawn_expansion_npcs()

func get_npc(npc_id: String) -> CharacterBody3D:
	return _npcs.get(npc_id, null)

func get_all_npcs() -> Array:
	return _npcs.values()

func apply_npc_action(npc_id: String, action: Dictionary, player_node: Node3D = null) -> bool:
	var npc := get_npc(npc_id)
	if not npc:
		return false
	npc.apply_action(action, player_node)
	return true

func request_interaction(npc_id: String, player_node: Node3D = null) -> String:
	var npc := get_npc(npc_id)
	if not npc:
		return ""
	if _active_npc_id != "" and _active_npc_id != npc_id:
		end_interaction(_active_npc_id)
	_active_npc_id = npc_id
	npc.apply_action({"type": "talk"}, player_node)
	npc_interaction_requested.emit(npc_id)
	return npc.greeting_line

func end_interaction(npc_id: String = "") -> void:
	var target_id := npc_id if npc_id != "" else _active_npc_id
	if target_id == "":
		return
	var npc := get_npc(target_id)
	if npc:
		npc.apply_action({"type": "return_idle"})
	if _active_npc_id == target_id:
		_active_npc_id = ""
	npc_interaction_ended.emit(target_id)

func _spawn_one(cfg: Dictionary) -> CharacterBody3D:
	var npc := CharacterBody3D.new()
	npc.set_script(NPC_SCRIPT)
	npc.name = cfg.get("npc_id", "npc")
	npc.setup(cfg)
	add_child(npc)
	_npcs[npc.npc_id] = npc
	return npc

func _spawn_story_npcs() -> void:
	_spawn_one({
		"npc_id": "fatima_sheikh",
		"display_name": "Fatima Sheikh",
		"role": "community_representative",
		"interaction_tier": "story",
		"pos": Vector3(5.0, 0.28, -1.2),
		"rot_y": -115.0,
		"shirt_color": Color(0.18, 0.48, 0.46),
		"accent_color": Color(0.86, 0.78, 0.62),
		"stationary": true,
		"default_state": "idle",
		"greeting_line": "Fatima Sheikh: \"Officer, half the Ward 04 drains are choked with contractor rubble again.\"",
	})
	_spawn_one({
		"npc_id": "bhalerao",
		"display_name": "Contractor Bhalerao",
		"role": "contractor",
		"interaction_tier": "story",
		"pos": Vector3(-5.8, 0.28, 21.5),
		"rot_y": 82.0,
		"shirt_color": Color(0.92, 0.90, 0.85),
		"accent_color": Color(0.24, 0.22, 0.20),
		"stationary": true,
		"default_state": "idle",
		"greeting_line": "Bhalerao: \"Everything here is passed by the Municipal Office, sahab. Just routine work.\"",
	})
	_spawn_one({
		"npc_id": "chief_engineer_nair",
		"display_name": "Chief Engineer Nair",
		"role": "municipal_engineer",
		"interaction_tier": "story",
		"pos": Vector3(-1.4, 0.28, 39.2),
		"rot_y": 175.0,
		"shirt_color": Color(0.78, 0.82, 0.86),
		"accent_color": Color(0.18, 0.22, 0.28),
		"formal_walk": true,
		"stationary": true,
		"default_state": "idle",
		"greeting_line": "Chief Engineer Nair: \"The Ward 04 drainage blueprint is inside the Municipal Records room.\"",
	})
	_spawn_one({
		"npc_id": "arjun_rane",
		"display_name": "Arjun Rane",
		"role": "political_rival",
		"interaction_tier": "story",
		"pos": Vector3(4.5, 0.28, 33.8),
		"rot_y": -145.0,
		"shirt_color": Color(0.95, 0.93, 0.88),
		"accent_color": Color(0.32, 0.26, 0.20),
		"headwear": "gandhi_cap",
		"formal_walk": true,
		"stationary": true,
		"default_state": "idle",
		"greeting_line": "Arjun Rane: \"People are watching how the Council handles these complaints before the monsoon.\"",
	})

func _spawn_working_npcs() -> void:
	_spawn_one({
		"npc_id": "worker_tea_vendor",
		"display_name": "Chaiwala",
		"role": "tea_vendor",
		"interaction_tier": "community",
		"pos": Vector3(6.0, 0.28, -26.0),
		"rot_y": -90.0,
		"shirt_color": Color(0.82, 0.65, 0.42),
		"accent_color": Color(0.34, 0.25, 0.18),
		"stationary": true,
		"default_state": "work",
		"work_anim": "Interact",
		"greeting_line": "Chaiwala: \"Cutting chai, sahab? Fresh ginger just boiled.\"",
	})
	_spawn_one({
		"npc_id": "worker_tea_customer",
		"display_name": "Morning Regular",
		"role": "resident",
		"interaction_tier": "community",
		"pos": Vector3(5.3, 0.22, -24.8),
		"rot_y": 15.0,
		"shirt_color": Color(0.45, 0.56, 0.66),
		"accent_color": Color(0.22, 0.22, 0.24),
		"stationary": true,
		"default_state": "sit",
	})
	_spawn_one({
		"npc_id": "worker_veg_vendor_1",
		"display_name": "Sabzi Vendor",
		"role": "vegetable_vendor",
		"interaction_tier": "community",
		"pos": Vector3(7.4, 0.28, 1.2),
		"rot_y": -95.0,
		"shirt_color": Color(0.76, 0.44, 0.34),
		"accent_color": Color(0.28, 0.24, 0.20),
		"stationary": true,
		"default_state": "work",
		"work_anim": "Interact",
		"greeting_line": "Vendor: \"Fresh tomatoes and bhindi from the morning mandi!\"",
	})
	_spawn_one({
		"npc_id": "worker_veg_vendor_2",
		"display_name": "Spice Merchant",
		"role": "spice_vendor",
		"interaction_tier": "community",
		"pos": Vector3(7.5, 0.28, 9.8),
		"rot_y": -85.0,
		"shirt_color": Color(0.84, 0.72, 0.38),
		"accent_color": Color(0.30, 0.22, 0.16),
		"stationary": true,
		"default_state": "work",
		"work_anim": "Interact",
	})
	_spawn_one({
		"npc_id": "worker_construction_1",
		"display_name": "Mason",
		"role": "construction_worker",
		"interaction_tier": "community",
		"pos": Vector3(-8.8, 0.28, 22.0),
		"rot_y": 75.0,
		"shirt_color": Color(0.68, 0.62, 0.54),
		"accent_color": Color(0.26, 0.24, 0.22),
		"headwear": "helmet",
		"stationary": true,
		"default_state": "work",
		"work_anim": "Fixing_Kneeling",
	})
	_spawn_one({
		"npc_id": "worker_municipal_clerk",
		"display_name": "Municipal Clerk",
		"role": "municipal_employee",
		"interaction_tier": "community",
		"pos": Vector3(1.6, 0.28, 40.4),
		"rot_y": 180.0,
		"shirt_color": Color(0.86, 0.86, 0.82),
		"accent_color": Color(0.22, 0.25, 0.30),
		"formal_walk": true,
		"stationary": true,
		"default_state": "work",
		"work_anim": "Interact",
	})

func _spawn_pedestrians() -> void:
	# 10 dynamic pedestrians walking natural Old Market pavement & plaza loops
	var west_loop := PackedVector3Array([
		Vector3(-5.3, 0.28, -32.0),
		Vector3(-5.3, 0.28, -14.0),
		Vector3(-5.3, 0.28, 6.0),
		Vector3(-5.3, 0.28, 28.0),
		Vector3(-5.7, 0.28, 12.0),
		Vector3(-5.7, 0.28, -10.0),
	])
	var east_loop := PackedVector3Array([
		Vector3(5.1, 0.28, -30.0),
		Vector3(5.1, 0.28, -12.0),
		Vector3(6.4, 0.28, 3.0),
		Vector3(5.1, 0.28, 20.0),
		Vector3(5.1, 0.28, 34.0),
		Vector3(5.6, 0.28, 10.0),
		Vector3(5.6, 0.28, -18.0),
	])
	var market_plaza_loop := PackedVector3Array([
		Vector3(6.2, 0.28, -1.0),
		Vector3(9.8, 0.28, 2.5),
		Vector3(9.8, 0.28, 10.5),
		Vector3(6.2, 0.28, 12.0),
	])
	var civic_cross_loop := PackedVector3Array([
		Vector3(-4.8, 0.28, 36.5),
		Vector3(4.8, 0.28, 36.5),
		Vector3(4.8, 0.28, 39.0),
		Vector3(-4.8, 0.28, 39.0),
	])

	var specs := [
		{"id": "ped_01", "loop": west_loop, "pos": Vector3(-5.3, 0.28, -28.0), "spd": 1.38, "col": Color(0.78, 0.52, 0.42)},
		{"id": "ped_02", "loop": west_loop, "pos": Vector3(-5.5, 0.28, -4.0),  "spd": 1.50, "col": Color(0.48, 0.62, 0.72)},
		{"id": "ped_03", "loop": west_loop, "pos": Vector3(-5.3, 0.28, 16.0),  "spd": 1.30, "col": Color(0.84, 0.76, 0.56)},
		{"id": "ped_04", "loop": east_loop, "pos": Vector3(5.1, 0.28, -20.0),  "spd": 1.44, "col": Color(0.36, 0.55, 0.44)},
		{"id": "ped_05", "loop": east_loop, "pos": Vector3(5.4, 0.28, 16.0),   "spd": 1.52, "col": Color(0.72, 0.40, 0.46)},
		{"id": "ped_06", "loop": east_loop, "pos": Vector3(5.1, 0.28, 29.0),   "spd": 1.35, "col": Color(0.86, 0.84, 0.78)},
		{"id": "ped_07", "loop": market_plaza_loop, "pos": Vector3(9.6, 0.28, 3.0),  "spd": 1.25, "col": Color(0.62, 0.48, 0.70)},
		{"id": "ped_08", "loop": market_plaza_loop, "pos": Vector3(6.4, 0.28, 9.5),  "spd": 1.32, "col": Color(0.80, 0.64, 0.36)},
		{"id": "ped_09", "loop": civic_cross_loop,  "pos": Vector3(-3.0, 0.28, 36.8), "spd": 1.40, "col": Color(0.38, 0.46, 0.58)},
		{"id": "ped_10", "loop": civic_cross_loop,  "pos": Vector3(3.2, 0.28, 38.8),  "spd": 1.36, "col": Color(0.70, 0.58, 0.44)},
	]
	for s in specs:
		_spawn_one({
			"npc_id": s["id"],
			"display_name": "Citizen",
			"role": "pedestrian",
			"pos": s["pos"],
			"shirt_color": s["col"],
			"accent_color": Color(0.24, 0.22, 0.20),
			"walk_speed": s["spd"],
			"stationary": false,
			"waypoints": s["loop"],
		})

func _spawn_expansion_npcs() -> void:
	# Ambient residents, water-supply visitors, workshop mechanic, and records clerk in new areas
	var courtyard_loop := PackedVector3Array([
		Vector3(20.0, 0.28, -28.0),
		Vector3(34.0, 0.28, -28.0),
		Vector3(36.0, 0.28, -12.0),
		Vector3(24.0, 0.28, -12.0),
	])
	_spawn_one({
		"npc_id": "res_shanti_1", "display_name": "Shanti Nagar Resident", "role": "resident",
		"interaction_tier": "community",
		"pos": Vector3(22.0, 0.28, -26.0), "shirt_color": Color(0.68, 0.50, 0.42),
		"walk_speed": 1.32, "stationary": false, "waypoints": courtyard_loop,
	})
	_spawn_one({
		"npc_id": "res_shanti_2", "display_name": "Courtyard Resident", "role": "resident",
		"interaction_tier": "community",
		"pos": Vector3(31.5, 0.28, -29.5), "rot_y": 170.0, "shirt_color": Color(0.45, 0.60, 0.56),
		"stationary": true, "default_state": "idle",
	})
	_spawn_one({
		"npc_id": "water_resident_1", "display_name": "Jal Kendra Resident", "role": "resident",
		"interaction_tier": "community",
		"pos": Vector3(26.5, 0.28, 19.0), "rot_y": 90.0, "shirt_color": Color(0.76, 0.64, 0.44),
		"stationary": true, "default_state": "work", "work_anim": "Interact",
	})
	_spawn_one({
		"npc_id": "water_resident_2", "display_name": "Water Queue Resident", "role": "resident",
		"interaction_tier": "community",
		"pos": Vector3(26.8, 0.28, 21.5), "rot_y": 110.0, "shirt_color": Color(0.54, 0.46, 0.64),
		"stationary": true, "default_state": "idle",
	})
	_spawn_one({
		"npc_id": "worker_mechanic", "display_name": "Cycle Mechanic", "role": "mechanic",
		"interaction_tier": "community",
		"pos": Vector3(-16.0, 0.28, -21.5), "rot_y": -90.0, "shirt_color": Color(0.36, 0.46, 0.58),
		"stationary": true, "default_state": "work", "work_anim": "Fixing_Kneeling",
	})
	_spawn_one({
		"npc_id": "worker_records_clerk", "display_name": "Records Clerk", "role": "municipal_employee",
		"interaction_tier": "community",
		"pos": Vector3(-7.2, 0.28, 54.8), "rot_y": 0.0, "shirt_color": Color(0.84, 0.84, 0.80),
		"formal_walk": true, "stationary": true, "default_state": "work", "work_anim": "Interact",
	})
