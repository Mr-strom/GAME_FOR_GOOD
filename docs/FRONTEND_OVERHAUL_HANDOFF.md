# Frontend Release Candidate V1 integration handoff

The Godot 4.7.2 Forward+ branch is feature/final-game-quality. The release candidate uses tag v0.5.0-frontend-rc1. Major independent frontend feature work is frozen. The current game runs locally against mock_backend_adapter.gd. Follow [the existing adapter contract](BACKEND_INTEGRATION_CONTRACT.md) for the base interface and use this handoff for the points the current scene actually calls.

## Ownership and entry points

Godot owns input, collision, scene transitions, cameras, local props, NPC animation, spatial audio and presentation of state. The independent Python/OpenVINO backend owns authoritative missions, objectives, NPC intelligence and memory, evidence validation, municipal finances, simulation, decisions and endings. The mock supplies sample rules and readings for offline playtests.

The F5 entrance is game/scenes/phase1/phase1.tscn. The sequence's 2026 door listens for opening_cinematic_requested. The 1996 door uses old_market_requested. Open game/scenes/phase2/old_market.tscn and press F6 for direct investigation. Old Market currently constructs the mock in game/scripts/old_market_scene.gd. Replace or inject the adapter there when the transport is ready. Preserve the photo, document, cinematic and world resource paths used by the current project.

## NPC identifiers

| Presentation tier | Registered IDs |
| --- | --- |
| Story | fatima_sheikh, bhalerao, chief_engineer_nair, arjun_rane |
| Community | worker_tea_vendor, worker_tea_customer, worker_veg_vendor_1, worker_veg_vendor_2, worker_construction_1, worker_municipal_clerk, res_shanti_1, res_shanti_2, water_resident_1, water_resident_2, worker_mechanic, worker_records_clerk |
| Pedestrian | ped_01, ped_02, ped_03, ped_04, ped_05, ped_06, ped_07, ped_08, ped_09, ped_10 |

Story NPCs support conversation and presenting collected evidence. Community NPCs can reveal a named location through location_discovered. Pedestrian greetings leave player movement active. Decorative autorickshaw drivers and the two bedroom doors have no Ward 04 NPC or evidence IDs.

## Interactables and evidence

| World interactable ID | Evidence ID | Current input and behavior |
| --- | --- | --- |
| inspect_community_noticeboard | community_drainage_complaint | E opens the residents' petition. Collect requests discovery. |
| inspect_blocked_drain | blocked_drain_rubble | First E opens the grate. Second E opens inspection. R closes an open grate when targeted. |
| inspect_construction_materials | construction_material_sample | E opens the world-space pipe caliper. Left and Right move the sliding jaw in 5 mm steps. E records an aligned measurement and opens inspection. Esc cancels. The mock uses a 300 mm site pipe and 450 mm blueprint. |
| inspect_municipal_blueprint | municipal_drainage_blueprint | E opens CMC/W4/1995-B. Read close and drag magnify the document. |
| inspect_historical_record | historical_approval_record | First E opens the drawer. Second E opens File #409. R closes the open drawer when targeted. |
| local_kirana_door | None | E opens or closes the shop door. Closing checks player clearance. |
| local_shop_spanner | None | E lifts the tool. Mouse rotates it. E or Esc returns it. |
| local_tap_valve | None | E toggles the handwheel, local water display and spatial sound. |

The flashlight uses T. Fixture animation, caliper alignment, document zoom and local water are client presentation. The caliper confirmation leads to the existing inspection and collection calls. The current evidence payload carries catalog fields. A measured value needs an explicit mapping during integration. The two hard-coded comparison lines in Old Market need mapping if live values differ. The live adapter must confirm collection before the journal marks an entry as collected.

## Adapter calls and signals

The signatures below describe the frontend-facing GDScript interface. The transport and backend API shape are separate decisions.

~~~gdscript
request_npc_interaction(npc_id: String) -> Dictionary
submit_player_dialogue(npc_id: String, player_text: String) -> Dictionary
present_evidence_to_npc(npc_id: String, evidence_id: String) -> Dictionary
get_suggested_questions(npc_id: String) -> Array[String]
get_pedestrian_bark(npc_id: String) -> Dictionary
end_npc_interaction(npc_id: String) -> void
request_evidence_inspection(evidence_id: String) -> Dictionary
report_evidence_discovered(evidence_id: String, payload: Dictionary = {}) -> bool
get_current_objective() -> String
get_mission_snapshot() -> Dictionary
is_decision_ready() -> bool
submit_final_decision(decision_id: String) -> Dictionary
~~~

~~~gdscript
signal dialogue_response_received(npc_id: String, response: Dictionary)
signal evidence_state_updated(evidence_id: String, discovered: bool)
signal objective_updated(objective_text: String)
signal mission_updated(mission_snapshot: Dictionary)
signal finding_recorded(finding_text: String)
signal decision_recorded(decision_payload: Dictionary)
signal investigation_completed(completion_payload: Dictionary)
signal location_discovered(location_id: String, label: String, hint_note: String)
~~~

Old Market subscribes to objective_updated, mission_updated and location_discovered. Questions and evidence presentations consume the awaited return value. The current UI completes from that returned reply. Evidence collection consumes a true return from report_evidence_discovered. Restoring authoritative evidence after a reload or receiving a server-side delta needs explicit frontend wiring. Objective rendering reads the journal's latest mission snapshot. Publish a mission snapshot when objectives or state change.

NPCManager also emits npc_interaction_requested(npc_id) and npc_interaction_ended(npc_id). Its apply_npc_action(npc_id, action, player_node) interface supports idle, face_player, listen, talk, bark, walk_to, work and return_idle. Map a validated wire coordinate to a Godot Vector3 before walk_to. The current scene animates its own speaking/listening cues. A live adapter needs explicit wiring for any additional backend actions it wants displayed.

## Conversation and spatial voice

The frontend guards one pending question or evidence reply at a time. It tracks the active NPC and conversation sequence. Closing, switching, or reopening a conversation invalidates stale UI replies. Submitting a new request or closing stops prior voice playback. Keep request timeouts, cancellation handling and backend-side idempotency in the transport or backend. The UI guard protects presentation only.

Question and evidence replies may be awaited. Greeting, suggestions, evidence inspection, collection, snapshots and the ruling are synchronous at their current scene call sites. Use a local cache or explicitly adapt those call sites when integrating transport. Keep network waits asynchronous so rendering remains responsive.

The NPC player accepts text and an optional imported audio_path or an actual Godot AudioStream via audio_stream. Decode received WAV bytes into AudioStreamWAV in Godot. Construct the Godot audio resource after decoding the transport payload. voice_pitch defaults to 1.0. A missing or invalid audio asset leaves the text reply available. Bundled Windows SAPI samples serve temporary local playback and have unresolved public redistribution clearance. See [asset attributions](../licenses/ATTRIBUTIONS.md).

## Missions, journal and ruling

| Type | Current stable values |
| --- | --- |
| Missions | mission_1_voices_of_old_market, mission_2_beneath_the_surface, mission_3_price_of_progress |
| Rulings | halt_and_audit, mandate_corrective_work, escalate_to_state_vigilance, approve_continued_work |

The journal opens with J or Tab and shows collected evidence, people, locations, objectives and findings. The mission snapshot uses active_mission, active_mission_title, current_objective, completed_missions, completed_objectives, findings, discrepancy_found, decision_ready and final_decision. The mock convenience counter assumes three missions. Map mission counts for any expanded authoritative campaign.

When ready, F or the Nair conversation opens the ruling. Old Market currently reads DECISIONS directly from the mock adapter for the cards. Supply compatible labels and tradeoffs or wire a vetted catalog before swapping adapters. A nonempty submit_final_decision result drives the summary. The mock result includes decision_id, decision_title, decision_summary, tradeoff, evidence_ids, completed_missions, completed_objectives, character_interactions and findings. The backend must own approval, evidence checks and effects. Routing from the ruling to an ending is a pending integration task.

## Reconstructed 2026 preview

Open game/scenes/phase2/ward04_2026_preview.tscn and press F6 for the standalone preview. Keys 1 and 2 apply fixture versions. apply_confirmed_visual_state(state) accepts the presentation fields below. Missing optional fields hide their variants. Invalid values for declared fields reject the update. A confirmed update locks out the demo keys for that scene instance.

| Field | Appearance values |
| --- | --- |
| drainage_visual (required) | backed_up, cleared |
| road_visual | patched, resurfaced |
| waste_visual | overflowing, collected |
| water_visual | leaking, maintained |
| maintenance_visual | deferred, serviced |

Map confirmed simulation state to these choices and handle the return-to-2026 transition. The preview renders the confirmed appearance fields provided by the caller.

## Integration order

1. Wire the Godot adapter to the local Python/OpenVINO transport, with nonblocking requests and text fallback.
2. Connect authoritative missions, objectives, evidence and NPC state. Restore that state after a reload and map known actions and locations.
3. Connect simulation, finance and ruling results, including rejected or retryable transactions.
4. Map confirmed outcomes to the 2026 presentation and route the appropriate ending.
5. Fix integration bugs and profile the Intel demonstration platform with local inference enabled.
6. Clear release media rights and prepare a Windows package and submission.

Playtest evidence and remaining release limits are recorded in [the final game quality report](FINAL_GAME_QUALITY_REPORT.md).
