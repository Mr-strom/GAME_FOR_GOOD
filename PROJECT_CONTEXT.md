# PROJECT CONTEXT — WHO'S GONNA BE THE NEXT? — CITY OF ECHOES

This document is the living source of truth for **City of Echoes**. It is written so that any teammate or future AI coding agent can understand what we are building, why we are building it, what has been achieved through **Frontend Release Candidate V1**, and where backend integration begins.

---

## Frontend Release Candidate V1

The candidate on feature/final-game-quality preserves Stable Foundation V1, the expanded Old Market district, the cinematic introduction and three playable Ward 04 missions. It includes character-specific conversation presentation, voice playback, hands-on field tools, municipal records, a local ruling and a standalone 2026 appearance preview.

Major independent frontend feature work is frozen. The remaining development order is live Python/OpenVINO integration, authoritative mission and evidence state, simulation-driven consequences, reconstructed 2026 and endings, bug fixes and performance, then Windows packaging and submission. The mock remains available for offline frontend validation. See the [integration handoff](docs/FRONTEND_OVERHAUL_HANDOFF.md) and [release validation](docs/FINAL_GAME_QUALITY_REPORT.md).

## A. Project Identity

- **Project Title:** **WHO'S GONNA BE THE NEXT? — CITY OF ECHOES**
- **Genre:** First-person cinematic narrative, urban mystery, investigation, and city-development simulation
- **Setting:** **Chandrapur**, a fictionalized medium-sized Indian city (Maharashtra) across two timelines: **2026** and **1996**
- **Central Message:**
  > *"You cannot control everything that happens to a city. But you can influence how prepared it is to face the future."*

---

## B. Original Vision

**City of Echoes** is an AAA-inspired narrative game prototype combining:

- Realistic 3D first-person exploration
- Environmental storytelling
- Time travel between 2026 and 1996
- Historical investigation and physical infrastructure inspection
- Intelligent, memory-capable NPC interactions
- Evidence-based decision-making
- Consequential, deterministic city simulation

Rather than attempting to build a massive, shallow open world, the prototype concentrates on **one detailed, walkable district (Old Market)**. Meaningful physical gameplay, cultural authenticity, and visual quality take priority over map size.

---

## C. Complete Story Context

### The 2026 Crisis
In **2026**, Chandrapur suffers from severe flooding, traffic congestion, drainage failure, water scarcity, waste accumulation, corruption, crime, and political unrest.

### The Protagonist & CHRONICLE
The protagonist is a **municipal historical records archivist** in 2026. While reviewing civic archives (including Ward 04 drainage surveys), he discovers that many of Chandrapur's 2026 crises trace back to infrastructure, contracting, and governance decisions made thirty years earlier in **1996**.

Using an experimental AI system called **CHRONICLE**, the protagonist initiates a historical reconstruction and travels back thirty years to **1996**, assuming the temporary identity of a **junior municipal officer**.

### Investigation & Consequence
In 1996 Chandrapur, the player explores Old Market, speaks with citizens and officials, inspects physical infrastructure (such as blocked roadside drains and active construction sites), gathers evidence, and confronts corrupt or negligent decision-makers. Historical choices feed into a deterministic city simulation that shapes how prepared Chandrapur is when the protagonist eventually returns to **2026**.

### Full Vision vs. Competition Prototype
- **Full Long-Term Vision:** Multi-role/multi-district progression, deep political and civic branching, multiple endings upon returning to 2026, full voiced dialogue, and rich city-wide simulation.
- **Focused Competition Prototype:** Concentrates the playable 3D experience on the **2026/1996 bedrooms** and the **~96-metre 1996 Old Market district**, delivering a tight, high-impact vertical slice of investigation, infrastructure inspection, contractor confrontation, local Intel OpenVINO AI, and deterministic consequences.

---

## D. Current Player Experience

When someone launches the game today (`phase1.tscn` via **F5**), the playable experience flows chronologically as follows:

1. The player wakes up inside a dark, rain-soaked **2026 bedroom** through a 6-second first-person wake-up sequence.
2. A CRT television broadcasts fictional Chandrapur news covering crime, politics, and urban infrastructure failures.
3. The player gains WASD and mouse-look controls, inspects the room, and walks to the entrance door.
4. Opening the door triggers the **opening cinematic** (`56.5 s`), showcasing Chandrapur's 2026 crises and the historical records linking them to 1996.
5. **CHRONICLE** appears, presenting the temporal displacement (`2026 → 1996`) and the interactive **REBUILD CHANDRAPUR** prompt.
6. Selecting **REBUILD CHANDRAPUR** (click or `E`) triggers the **time-travel cinematic** (`15.0 s`).
7. The player wakes up in the **same bedroom in 1996** — warmer morning light, clean plaster, 1996 appointment letter and July 1996 calendar, analog clock, and morning birds outside.
8. Walking to the 1996 door and pressing `E` fades to black and transitions directly into **Old Market (1996)**.
9. The player steps out onto the pavement in front of the protagonist's 3-storey residential building and sees a **living ~96-metre Indian market street** leading toward the **Chandrapur Municipal Office**.
10. While exploring, the player sees **20 animated NPCs** (pedestrians walking loops, vendors at the tea stall and vegetable market, construction workers, and named story characters), **3 moving autorickshaws** with seated drivers in left-hand lanes, Marathi/English 1996 shop signboards, rising tea-stall steam, rotating shop fans, swaying trees, circling birds, and localized spatial street audio.
11. Approaching named characters or vendors shows `[E] Talk to <Name>` and plays **temporary scripted greeting lines** (e.g., Fatima Sheikh pointing out choked Ward 04 drains).

**Where the current playtest ends.** The player follows three linked Ward 04 missions, collects five evidence items, and submits a municipal ruling. Story NPC responses and progression run locally through the Godot mock adapter. A separate 2026 appearance preview can be launched from the editor. Live OpenVINO responses and consequence-driven return to 2026 remain pending. [Current build and verification](docs/FINAL_GAME_QUALITY_REPORT.md).

---

## E. Development Journey

### Phase 1A — 2026 Bedroom & Core Controls
- **Why:** Establish the first-person perspective, movement feel, and room-exit transition hook.
- **What Changed:** Built the 2026 bedroom shell, capsule `CharacterBody3D` controller, 6-second wake-up camera handoff, and hinged door emitting `opening_cinematic_requested`.
- **Player Experience:** Wake up, walk around the 2026 room, and exit through the door.
- **Supports Game:** Provides the reusable first-person controller and door interaction pattern.
- **Incomplete at Stage:** Placeholder room art and no cinematics.

### Phase 1B — Bedroom Art, Materials & Atmosphere
- **Why:** Replace greybox room geometry with grounded realism.
- **What Changed:** Added Blender-authored furniture (`room_2026_furniture.glb`), 1K PBR materials, rainy window shader, warm desk practical, and spatial audio (rain, fan, CRT hiss, door creak).
- **Player Experience:** Believable, atmospheric 2026 apartment interior.
- **Supports Game:** Established the Blender-to-Godot PBR workflow.
- **Incomplete at Stage:** Cinematics, CRT video playback, and 1996 room.

### Phase 1C — Continuous Introduction & 1996 Bedroom
- **Why:** Connect the 2026 bedroom, cinematics, CHRONICLE, and 1996 arrival into one continuous sequence.
- **What Changed:** Added `phase1.tscn` sequence controller, CRT `SubViewport` news broadcast, opening and time-travel OGV playback, interactive CHRONICLE screen, and inherited `room_1996.tscn` emitting `old_market_requested`.
- **Player Experience:** Complete playable introduction from 2026 wake-up through time travel to 1996.
- **Supports Game:** Connects Phase 1 narrative directly to Phase 2's entry boundary.
- **Incomplete at Stage:** 1996 Old Market exterior and cinematic polish.

### Phase 1D — Playable Polish Pass *(Approved by Project Owner)*
- **Why:** Elevate visual quality, input safety, and presentation consistency to an AAA-inspired standard.
- **What Changed:** Upgraded to `room_2026_polished.glb` and 2K surfaces, added eyelid/blink wake-up with cloth audio, firmer movement deceleration, survey-themed CHRONICLE UI, guarded hold-`Space` cinematic skip, `F8` High/Balanced presets (4× MSAA + SSIL + 1080p vs. 2× MSAA + 720p), and a framed neighbouring 1996 facade.
- **Player Experience:** Cohesive, responsive, visually approved introduction.
- **Supports Game:** Locked in Phase 1 quality so Phase 2 can build forward without revisiting the intro.
- **Incomplete at Stage:** Playable 1996 city outside the bedroom door.

### Phase 2A — Old Market Environment Foundation
- **Why:** Replace the `old_market_requested` development boundary with a walkable 3D Indian market district.
- **What Changed:** Built the ~96 m Old Market street using 47 CC0 modular GLBs (from *Indian Bazaar Street and Temple*) and Poly Haven 1K PBR textures, with residence spawn, 2–3 storey buildings, tea stall, general stores, vegetable market, open drainage channel, construction site, Municipal Office landmark, parked vehicles, colliders, 7 `MissionMarkers`, and `IntegrationPoints`.
- **Player Experience:** Walk out of 1996 into a structured, sunlit Chandrapur market street.
- **Supports Game:** Provides the physical stage and markers for all Phase 3–4 missions.
- **Incomplete at Stage:** Static street with no people, moving traffic, signage, or street audio.

### Experience Upgrade B — NPC Interaction, Voice & Human Behavior Polish *(Current Feature Branch)*
- **Why:** Make Chandrapur's 26 inhabitants feel like believable human beings with distinct social roles, spoken voices, natural conversation framing, and non-blocking street life—without replacing or duplicating the planned Python/OpenVINO backend.
- **What Changed:** Added 3-tier NPC classification (`story`, `community`, `pedestrian`) in `npc_manager.gd` and `interaction_controller.gd`; redesigned `conversation_ui.gd` as an unobtrusive bottom-third cinematic ribbon with `SPEAKING` / `LISTENING` / `THINKING...` status, duplicate-request guard, and late-response cancellation; added `NpcVoicePlayer` (`AudioStreamPlayer3D`) with 11 temporary local Windows TTS `.wav` clips (`Microsoft Heera`, `Microsoft Ravi`, `Microsoft David`); added dynamic contextual suggested questions, Tier 2 organic location discovery (`discovered_locations` in `investigation_journal_state.gd`), Tier 3 non-blocking pedestrian barks, smooth NPC facing + `"listen"`/`"bark"` reactions, and 34 m distant-NPC animation throttling.
- **Player Experience:** Story NPCs speak aloud in 3D space while remaining visible above the dialogue ribbon; community vendors/residents share local rumors and note Ward 04 landmarks in the Journal without granting false mission evidence; ordinary pedestrians greet the player on the move without locking controls.
- **Supports Game:** Keeps all interaction, voice playback (`audio_path` / `audio_stream`), and `location_discovered` hooks backend-ready via `docs/BACKEND_INTEGRATION_CONTRACT.md`.
- **Incomplete:** Live Python/OpenVINO dialogue generation, persistent NPC memory, cleared/recorded voice acting, and deterministic 2026 city simulation.

### Experience Upgrade A — Expanded Semi-Open-World Chandrapur
- **Why:** Transform the linear 96 m street into a loopable, explorable 84 m × 108 m (`X = -38..+46`, `Z = -46..+62`) 1996 Indian neighbourhood supporting future side missions and deeper storytelling.
- **What Changed:** Added `old_market_expansion.gd` with Shanti Nagar Residential Courtyard (Area A), Jal Kendra Public Water Supply (Area B), accessible Municipal Office interior (Area C), Expanded Culvert Yard (Area D), Karigar Galli & Cycle Workshop + Neem Chowk (Area E), 6 ambient NPCs (26 total), 6 new `MissionMarkers`, and an in-game `Ward 04 Map` in `JournalUI`.
- **Player Experience:** Explore interconnected alleys, courtyards, a cycle workshop, a public water station, and the Municipal Office interior while all existing Phase 1–3C missions remain intact.
- **Supports Game:** Prepares physical locations for future side missions (*Every Drop Matters*, *A Road Divided*, *The Missing File*, *Promises on Paper*, *The People's Voice*).
- **Incomplete:** New side-mission rules, NPC voice audio, live OpenVINO AI, and deterministic 2026 city simulation.
- **Why:** Resolve manual gameplay runtime errors (`event.echo()`) and verify real player input paths.
- **What Changed:** Fixed `event.is_echo()` in `old_market_scene.gd`, moved the Municipal Office `layer 1` collider behind the records desk so `InteractionRay` reaches the Blueprint and File #409, moved `ui_cancel` to `_input()` in modal UIs, guarded post-`await` HUD hides, and added `phase3c_regression.gd` using real `Input.parse_input_event()` events.
- **Player Experience:** Reliable keyboard/mouse controls, first-press `Esc`/`J` modal closing, and unobstructed access to all 5 evidence items and 3 missions from F5 through Final Ruling.
- **Supports Game:** Ensures the entire Phase 1 → Phase 3B vertical slice is stable before Phase 4 OpenVINO integration.
- **Incomplete:** Live Python/OpenVINO AI, persistent character memory, deterministic 2026 city simulation, and return-to-2026 ending.
- **Why:** Connect the Phase 3A investigation mechanics into a complete, consequential 1996 narrative arc.
- **What Changed:** Added 3 interconnected missions (`mission_1_voices_of_old_market`, `mission_2_beneath_the_surface`, `mission_3_price_of_progress`) in `mock_backend_adapter.gd`, suggested questions & `Present Evidence` in `conversation_ui.gd`, field-vs-blueprint comparison (`~300 mm` vs. `450 mm`) in `inspection_ui.gd`, completed-objectives/findings tracking in `journal_ui.gd`, and `decision_ui.gd` with 4 Ward 04 rulings (`halt_and_audit`, `mandate_corrective_work`, `escalate_to_state_vigilance`, `approve_continued_work`).
- **Player Experience:** Complete a continuous investigation from Fatima Sheikh's complaint through drain/site inspection, blueprint comparison, Bhalerao's evidence confrontation, and a final municipal ruling.
- **Supports Game:** Produces a structured `investigation_completed` payload ready for Phase 4's OpenVINO dialogue and deterministic city simulation.
- **Incomplete:** Live Python/OpenVINO AI, persistent character memory, deterministic 2026 city simulation, and return-to-2026 ending.
- **Why:** Turn the populated Old Market street into a playable investigation space with reusable mechanics.
- **What Changed:** Added raycast world interaction (`interaction_controller.gd`, `interactable.gd`), NPC conversation UI with free-text input (`conversation_ui.gd`), physical/document inspection UI (`inspection_ui.gd`), municipal Investigation Journal (`journal_ui.gd`, `J`/`Tab`), 5 inspectable 1996 evidence items (`evidence_catalog.gd`), objective HUD updates, and a replaceable `mock_backend_adapter.gd` implementing `docs/BACKEND_INTEGRATION_CONTRACT.md`.
- **Player Experience:** Approach story NPCs for multi-turn mock conversations, inspect notices/drains/construction materials/municipal blueprints, collect evidence without duplicates, and review discoveries and updated objectives in the Journal.
- **Supports Game:** Decouples Godot presentation from Phase 3B mission rules and Phase 4 Python/OpenVINO AI.
- **Incomplete:** Full interconnected mission progression, Python/OpenVINO inference, and return to 2026.
- **Why:** Give Old Market community life, historical 1996 identity, and spatial atmosphere.
- **What Changed:** Added 20 animated CC0 characters (`UAL1_Standard.glb`), 4 named story NPCs, 6 workers/customers, 10 waypoint pedestrians, 3 moving autorickshaws with seated drivers on left-hand lanes, 7 Devanagari/English 1996 signboards, blocked-drain rubble storytelling, Municipal records porch, tea-stall steam, rotating fans, swaying trees/bunting, circling birds, `ReflectionProbe`, and 5 localized spatial audio loops.
- **Player Experience:** Stepping into 1996 immediately feels like a functioning Indian neighborhood with daily activity and subtle clues of underlying drainage/construction issues.
- **Supports Game:** Establishes the NPC interaction contract and mission-ready locations for Phase 3A.
- **Incomplete:** Physical evidence collection, missions, OpenVINO AI dialogue, and return to 2026.

---

## F. Main Characters

- **The Protagonist (Player):** A 2026 municipal historical records archivist assuming the role of a 1996 junior municipal officer to uncover why Chandrapur's infrastructure failed.
- **CHRONICLE:** The experimental AI historical reconstruction system bridging 2026 and 1996; currently an interactive terminal in Phase 1, planned for deeper analytical guidance in Phase 4.
- **Fatima Sheikh (`fatima_sheikh`):** Community representative stationed near the Sabzi Mandi and Ward 04 Noticeboard. Currently implemented visually with `Idle`/`Idle_Talking` animations and a temporary scripted greeting; future role involves voicing residents' drainage complaints and guiding early investigation.
- **Bhalerao (`bhalerao`):** Construction contractor and key antagonist stationed at the Construction Site. Currently implemented visually; future role involves defending substandard/unauthorized work and facing confrontation with gathered evidence.
- **Chief Engineer Nair (`chief_engineer_nair`):** Senior municipal engineer stationed at the Chandrapur Municipal Office porch. Currently implemented visually; future role involves technical approvals, blueprints, and institutional accountability.
- **Arjun Rane (`arjun_rane`):** Political rival stationed near the Municipal Plaza. Currently implemented visually (with Gandhi cap); future role involves public/political pressure and civic consequences.

---

## G. City & Mission Locations

1. **Protagonist's Residence (`ResidenceExit`):** Safe exterior spawn on the west pavement at the south end of the street; frames the first impression of Old Market.
2. **Tea Stall — महाराष्ट्र चहा दुकान (`TeaStall`):** Social hub with vendor, seated regular, rising steam, and spatial utensil audio; supports gathering neighborhood rumors.
3. **General Stores — चंद्रपूर किराणा स्टोअर्स / जनता सायकल रिपेअरिंग / STD-PCO (`GeneralStore`):** Commercial heart of the street providing period identity and citizen foot traffic.
4. **Vegetable Market — गणेश भाजी मंडई (`VegetableMarket`):** Stone-paved east plaza with produce stalls, spice stall, corner shrine, and bustling crowd audio.
5. **Community Noticeboard (`सूचना फलक — प्रभाग ०४`):** Positioned beside Fatima Sheikh at the market corner; highlights Ward 04 drainage and road notices.
6. **Open Roadside Drainage Channel (`DrainageChannel`):** West curb drain with flowing water ribbon, public tap, and spilled contractor rubble—physical site for *The Blocked Drain*.
7. **Small Construction Site (`ConstructionSite`):** West-side fenced yard with scaffolding, brick stacks, mason, and Bhalerao—physical site for *Infrastructure Inspection*.
8. **Chandrapur Municipal Office (`MunicipalOffice`):** 3-storey civic landmark (`चंद्रपूर नगर परिषद — प्रभाग ०४`) at the north end with arched colonnade and warm lantern-lit records porch—physical site for *Contractor Confrontation*.

---

## H. Core Game Design Principles

- Focus on **one detailed district** (~96 m) rather than a massive empty open world.
- Only **1996 Old Market** is fully playable in 3D; **2026** is framed through the bedroom and pre-rendered cinematics.
- **Reuse vetted CC0/MIT assets** and PBR materials rather than modelling every prop from scratch.
- Aim for **grounded, AAA-inspired realism** rather than low-poly abstraction or exaggerated stereotypes.
- **First-person physical exploration** and inspection over menu-driven gameplay.
- **AI intelligence reserved for key characters**; background pedestrians and traffic use lightweight deterministic/waypoint logic.
- **Deterministic numerical simulation** for city state—an LLM must never invent or mutate numerical simulation metrics directly.
- **Local, offline AI inference** (Intel OpenVINO) as the target backend architecture.
- **Preserve working, approved systems** (Phase 1D, Phase 2A/2B) during subsequent iterations.

---

## I. Current Architecture at a High Level

- **Godot 4.7.2 (Frontend / Simulation Presentation)** handles:
  - 3D rendering (Forward+), lighting, and PBR materials
  - First-person player movement and collision
  - NPC visuals, clothing variations, and `AnimationPlayer` state blending
  - Waypoint pedestrians and left-hand lane autorickshaw traffic
  - Cinematics, UI prompts, and spatial 3D audio
- **Future Python / Intel OpenVINO Backend (Not Yet Connected)** will handle:
  - Contextual NPC dialogue and character memory
  - Evidence reasoning and relationship tracking
  - Mission state progression
  - Deterministic city simulation and 2026 outcome calculation

**Existing NPC Integration Contract (`npc_manager.gd` & `npc_character.gd`):**
- `npc_interaction_requested(npc_id: String)` — emitted when the player initiates interaction with an NPC.
- `npc_interaction_ended(npc_id: String)` — emitted when interaction concludes.
- `apply_npc_action(npc_id: String, action: Dictionary, player_node: Node3D = null)` — executes explicit, safe engine actions (`idle`, `face_player`, `talk`, `walk_to`, `work`, `return_idle`) without allowing arbitrary code execution.

---

## J. Current Project Status

- **Completed:**
  - Phase 1A–1D playable introduction (approved by project owner)
  - Phase 2A Old Market district geometry, PBR materials, collisions, and 7 mission markers
  - Phase 2B living city: 20 animated NPCs, 4 story characters, 3 moving autorickshaws, 7 Marathi/English 1996 signs, environmental animations, and 5 spatial audio loops
- **Implemented with Known Limitations (Stable Foundation V1 — Phase 1 through Phase 3C):**
  - Phase 1A–1D introduction, Phase 2A–2B living Old Market, Phase 3A–3B investigation mechanics & 3 missions, and Phase 3C runtime input stabilization are all implemented and verified.
  - Experience Upgrade A expanded Old Market (`84 m × 108 m`, `X = -38..+46`, `Z = -46..+62`) with Shanti Nagar, Jal Kendra, Municipal Office interior, Culvert Yard, Karigar Galli, and `Ward 04 Map`.
  - Experience Upgrade B added 3-tier NPC interactions (`story`, `community`, `pedestrian`), bottom-third cinematic `ConversationUI`, spatial `NpcVoicePlayer` with 11 temporary local Windows TTS `.wav` clips (`Heera`, `Ravi`, `David`), dynamic contextual suggestions, organic location discovery, non-blocking pedestrian barks, and 34 m distant-NPC animation throttling.
  - Mission progression and NPC dialogue currently use temporary local mock logic (`mock_backend_adapter.gd`) rather than live AI; the backend adapter is ready for independent Python/OpenVINO integration, and the permanent Python backend will own authoritative narrative and simulation state.
  - Stylized CC0 `UAL1_Standard.glb` character proportions rather than bespoke realistic South Asian character meshes.
  - Deterministic waypoint loops for background pedestrians rather than dynamic crowd avoidance.
  - Pre-rendered AI cinematics and temporary Windows TTS recordings (`Microsoft Zira`, `Heera`, `Ravi`, `David`) remain unverified for public redistribution.

### Project Owner Playtesting Feedback (Future Development Requirements)
The project owner has approved the current city and environment as **Stable Foundation V1** and recorded the following requirements for the next development track (not yet implemented; detailed in `docs/EXPERIENCE_IMPROVEMENT_ROADMAP.md`):
1. NPC conversations should feel natural and interactive rather than scripted.
2. Questions and dialogue presentation should be improved.
3. Important characters should actually speak using voice audio where feasible.
4. Ordinary background NPCs should provide meaningful small interactions.
5. Missions need more engaging physical activities and better narrative pacing.
6. The city should offer more exploration opportunities and optional side activities.
7. The map may be selectively expanded.
8. Graphical fidelity, character realism, and environmental detail should continue improving.
- **Not Yet Implemented (Planned):**
  - Evidence collection, physical inspection mechanics, and mission progression
  - Python/OpenVINO local AI inference and deterministic city simulation
  - Return to 2026 and final endings
  - Intel-platform hardware validation

**Measured Experience Upgrade B Performance:**
- Hardware: **AMD Radeon RX 6700S** (Vulkan 1.4.315, Forward+), **1280×720**, **High preset**
- Result: **77.4 avg FPS** (`40.0` min FPS) while moving through the populated Old Market + expanded district with 26 NPCs and 34 m animation throttling (`phase4b_validate.gd`).

---

## K. Upcoming Development Roadmap

1. **Phase 3B — Interconnected Investigation Missions *(Next Milestone)*:** Playable *The First Complaint*, *The Blocked Drain*, *Infrastructure Inspection*, and *Contractor Confrontation*.
3. **Phase 4A — Local OpenVINO Inference & Contextual Dialogue:** Connect Godot's `npc_interaction_requested` / `apply_npc_action` contract to the Python/OpenVINO backend for CHRONICLE and story NPCs.
4. **Phase 4B — NPC Memory & Deterministic City Simulation:** Persistent character memory, relationship shifts, and numerical city-state consequences.
5. **Phase 5 — Return to 2026 & Final Integration:** 2026 outcome sequence, ending states, final visual/audio polish, and Intel-platform validation.

---

## L. Team Collaboration

- **Game-World Development (Godot / Blender):** Environment art, modular architecture, NPC models and animations, physical interaction mechanics, mission presentation, spatial audio, and Godot integration.
- **AI & Backend Development (Python / OpenVINO):** Local inference pipeline, contextual NPC intelligence, memory and relationship state, evidence reasoning, mission logic, deterministic city simulation, and maintaining the backend side of the Godot–Python contract.

---

## M. Instructions for Future AI Agents

Any AI coding agent continuing work on **City of Echoes** should:

1. Read `PROJECT_CONTEXT.md` first.
2. Read `story/PHASE_1_STORY.md` and `docs/PRODUCTION_TRACKER.md`.
3. Inspect the actual Godot scenes and scripts in `game/`.
4. Read the latest entry in `CHANGELOG.md`.
5. Confirm the current milestone target (**Phase 4A Python/OpenVINO backend integration** or further **Phase 4 polish**).
6. Preserve previously approved features (especially Phase 1D and Phase 2A/2B) unless a specific bug fix is required.
7. Use the established `npc_manager.gd` integration contract and `MissionMarkers` / `IntegrationPoints`.
8. Make focused, modular changes.
9. Run Godot Forward+ validation and visually inspect rendered screenshots after changes.
10. Update `PROJECT_CONTEXT.md`, `CHANGELOG.md`, and `docs/` after significant milestones.

## Latest frontend milestone

Experience Upgrades C + D add original story character heads, torso garments, pipe measurement, document magnification, municipal corridor repair, dialogue and voice handling fixes, and a separate 2026 drainage preview. The 1996 investigation still runs with the Upgrade B standalone mock. See [overhaul report](docs/FRONTEND_OVERHAUL_REPORT.md) and [integration handoff](docs/FRONTEND_OVERHAUL_HANDOFF.md).
