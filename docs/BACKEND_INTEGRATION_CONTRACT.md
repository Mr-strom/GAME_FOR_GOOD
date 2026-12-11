# Backend Integration Contract (Phase 3A → Phase 4)

This document defines the boundary between the **Godot 4.7.2 frontend** and the future **Python + Intel OpenVINO backend**.

---

## 1. Division of Responsibilities

- **Godot Frontend Owns:**
  - 3D rendering, lighting, camera, animations, and spatial audio
  - First-person player movement, raycast targeting, and collision
  - UI presentation (Conversation overlay, Physical Inspection overlay, Investigation Journal, Objective HUD)
  - Executing explicit, validated NPC visual/movement actions
- **Python / OpenVINO Backend Owns (Phase 4):**
  - Contextual NPC dialogue generation and local LLM inference
  - Persistent NPC memory and relationship state
  - Evidence reasoning and mission state progression
  - Authoritative deterministic city simulation (an LLM must never invent or directly mutate numerical city metrics)

---

## 2. Stable Identifiers

### Story NPCs (`npc_id`)
- `fatima_sheikh` — Community Representative
- `bhalerao` — Construction Contractor
- `chief_engineer_nair` — Municipal Engineer
- `arjun_rane` — Political Rival

### Phase 3A Evidence (`evidence_id`)
- `community_drainage_complaint` — Ward 04 Residents' Drainage Petition (`document`)
- `blocked_drain_rubble` — Choked Roadside Drain Rubble (`infrastructure`)
- `construction_material_sample` — Substandard Pipe & Aggregate Sample (`physical_evidence`)
- `municipal_drainage_blueprint` — Ward 04 Storm Drainage Blueprint (1995) (`document`)
- `historical_approval_record` — Contract Approval File #409 (`document`)

---

## 3. Preserved & Extended Engine Interfaces

### `npc_manager.gd` (Preserved from Phase 2B)
- `signal npc_interaction_requested(npc_id: String)`
- `signal npc_interaction_ended(npc_id: String)`
- `apply_npc_action(npc_id: String, action: Dictionary, player_node: Node3D = null) -> bool`

### Supported Explicit `action` Dictionaries (No Arbitrary Code Execution)
- `{"type": "idle"}`
- `{"type": "face_player"}`
- `{"type": "talk"}`
- `{"type": "walk_to", "target": Vector3(...)}`
- `{"type": "work"}`
- `{"type": "return_idle"}`

### `backend_adapter.gd` (Added in Phase 3A)
- **Signals:**
  - `dialogue_response_received(npc_id: String, response: Dictionary)`
  - `evidence_state_updated(evidence_id: String, discovered: bool)`
  - `objective_updated(objective_text: String)`
- **Methods:**
  - `request_npc_interaction(npc_id: String) -> Dictionary`
  - `submit_player_dialogue(npc_id: String, player_text: String) -> Dictionary`
  - `end_npc_interaction(npc_id: String) -> void`
  - `request_evidence_inspection(evidence_id: String) -> Dictionary`
  - `report_evidence_discovered(evidence_id: String, payload: Dictionary = {}) -> bool`
  - `get_current_objective() -> String`

---

## 4. Example JSON-Compatible Payloads

**Player Question Request:**
```json
{
  "npc_id": "fatima_sheikh",
  "player_text": "Where is the blocked drain?"
}
```

**Backend Dialogue Response:**
```json
{
  "npc_id": "fatima_sheikh",
  "display_name": "Fatima Sheikh",
  "role": "Community Representative",
  "text": "Check the west roadside drain channel across from the market.",
  "action": { "type": "talk" },
  "is_temporary": false
}
```

**Evidence Discovery Event:**
```json
{
  "evidence_id": "blocked_drain_rubble",
  "category": "infrastructure",
  "source_location": "West Roadside Drainage Channel",
  "related_npc_ids": ["fatima_sheikh", "bhalerao"]
}
```

---

## 5. Replacing the Mock Adapter (`mock_backend_adapter.gd`)

1. Keep `backend_adapter.gd` as the base interface in `old_market_scene.gd`.
2. Implement a subclass (e.g. `http_backend_adapter.gd` or `openvino_backend_adapter.gd`) that forwards `request_npc_interaction`, `submit_player_dialogue`, and `report_evidence_discovered` to the local Python service over localhost HTTP/WebSocket and emits the same signals (`dialogue_response_received`, `evidence_state_updated`, `objective_updated`).
3. Swap `MOCK_BACKEND` in `old_market_scene.gd` without changing `interaction_controller.gd`, `conversation_ui.gd`, `inspection_ui.gd`, or `journal_ui.gd`.
