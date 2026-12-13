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

### `backend_adapter.gd` (Extended in Phase 3A & 3B)
- **Signals:**
  - `dialogue_response_received(npc_id: String, response: Dictionary)`
  - `evidence_state_updated(evidence_id: String, discovered: bool)`
  - `objective_updated(objective_text: String)`
  - `mission_updated(mission_snapshot: Dictionary)`
  - `finding_recorded(finding_text: String)`
  - `decision_recorded(decision_payload: Dictionary)`
  - `investigation_completed(completion_payload: Dictionary)`
- **Methods:**
  - `request_npc_interaction(npc_id: String) -> Dictionary`
  - `submit_player_dialogue(npc_id: String, player_text: String) -> Dictionary`
  - `present_evidence_to_npc(npc_id: String, evidence_id: String) -> Dictionary`
  - `get_suggested_questions(npc_id: String) -> Array[String]`
  - `end_npc_interaction(npc_id: String) -> void`
  - `request_evidence_inspection(evidence_id: String) -> Dictionary`
  - `report_evidence_discovered(evidence_id: String, payload: Dictionary = {}) -> bool`
  - `get_pedestrian_bark(npc_id: String) -> Dictionary` *(Tier 3 non-blocking citizen greetings)*
  - `get_suggested_questions(npc_id: String) -> Array[String]` *(dynamic context-aware prompt chips)*
  - `get_current_objective() -> String`
  - `get_mission_snapshot() -> Dictionary`
  - `is_decision_ready() -> bool`
  - `submit_final_decision(decision_id: String) -> Dictionary`
- **New Signal (`backend_adapter.gd`)**:
  - `location_discovered(location_id: String, label: String, hint_note: String)` *(emitted when Tier 2 community NPCs mention a Ward 04 landmark without granting mission evidence)*
- **NPC Interaction Tiers**: `"story"` (Tier 1: full dialogue, evidence presentation, voice), `"community"` (Tier 2: local rumors & organic location discovery), `"pedestrian"` (Tier 3: non-blocking `AmbientBark`).

### Phase 3B Mission & Decision Identifiers
- **Missions (`mission_id`)**: `mission_1_voices_of_old_market`, `mission_2_beneath_the_surface`, `mission_3_price_of_progress` (`available` | `active` | `completed`).
- **Decisions (`decision_id`)**: `halt_and_audit`, `mandate_corrective_work`, `escalate_to_state_vigilance`, `approve_continued_work`.

**Investigation Completion Payload Example (`investigation_completed`):**
```json
{
  "decision_id": "mandate_corrective_work",
  "decision_title": "Mandate Corrective 450 mm Culverts & Drain Clearance",
  "evidence_ids": ["community_drainage_complaint", "blocked_drain_rubble", "construction_material_sample", "municipal_drainage_blueprint", "historical_approval_record"],
  "completed_missions": ["mission_1_voices_of_old_market", "mission_2_beneath_the_surface", "mission_3_price_of_progress"],
  "character_interactions": ["fatima_sheikh", "chief_engineer_nair", "bhalerao"]
}
```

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
  "audio_path": "res://assets/phase4b/voices/fatima_drain.wav",
  "voice_pitch": 1.0,
  "is_temporary": false
}
```
*(Optional `audio_stream`: runtime `AudioStreamWAV` buffer supported by `NpcVoicePlayer` when streaming synthesized audio from the Python backend.)*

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

---

## 6. Current Backend Repository Status

- `backend/` currently contains only `backend/README.md` (no Python service code has been committed yet).
- `game/scripts/investigation/mock_backend_adapter.gd` remains the active local adapter for standalone Godot development and testing until the Python/OpenVINO service is connected.
