# Experience Improvement Roadmap (Post–Stable Foundation V1)

Following **Stable Foundation V1 (`v0.4.0-stable`)**, development splits into two independent, parallel tracks so the Python/OpenVINO backend and the Godot game experience can evolve without breaking shared contracts.

---

## Parallel Development Tracks

### 1. Backend Track (Python & Intel OpenVINO)
- Local Intel OpenVINO LLM inference (offline, no external APIs)
- Contextual NPC reasoning and natural dialogue generation
- Persistent NPC memory and relationship tracking
- Authoritative mission, evidence, and decision state
- Deterministic numerical city simulation (2026 consequences from 1996 rulings)
- Local HTTP/WebSocket bridge matching `docs/BACKEND_INTEGRATION_CONTRACT.md`

### 2. Game Experience Track (Godot 4.7.2 & Blender)
- Natural NPC conversation flow, voice playback, and improved dialogue UI *(Experience Upgrade B prototype implemented: 3-tier NPCs, bottom-third dialogue ribbon, dynamic suggestions, temporary local TTS WAVs, organic location discovery)*
- Background citizen micro-interactions *(Experience Upgrade B prototype implemented: Tier 3 non-blocking barks + Tier 2 community rumors)*
- Richer physical gameplay and mission activities
- Selective district expansion and accessible interiors *(Experience Upgrade A implemented: 84 m × 108 m Ward 04 district with Shanti Nagar, Jal Kendra, Municipal Office interior, Culvert Yard, Karigar Galli)*
- Higher-fidelity character models, animations, materials, and street audio
- Improved player navigation, signage, and guidance *(Ward 04 Map & organic location discovery implemented)*

---

## Essential Competition Requirements vs. Optional Improvements

### Essential Competition Requirements
1. **Natural AI-Powered NPC Conversations:** Replace `[Temporary Script]` mock responses with contextual OpenVINO-backed dialogue for `fatima_sheikh`, `bhalerao`, `chief_engineer_nair`, and `arjun_rane`, plus improved dialogue typography and pacing.
2. **Voice Presentation for Key Characters:** Add spoken voice audio (recorded or cleared local TTS) for major story NPCs where feasible, replacing temporary synthetic tracks.
3. **Engaging Physical Mission Activities:** Deepen physical inspection mechanics (e.g., interactive drain grate clearing/measurement, blueprint-to-pipe alignment check, physical document handling) so missions feel tactile rather than menu-driven.
4. **Clear Player Guidance & Navigation:** Subtle landmark cues, readable street/shop signposts, and journal hints so first-time players locate NPCs and inspection sites effortlessly.
5. **Deterministic Simulation & 2026 Return Sequence:** Connect the `investigation_completed` ruling payload to the deterministic city simulation and playable/cinematic 2026 outcome.
6. **Intel-Platform Validation & Asset Rights Clearance:** Benchmark on qualifying Intel demonstration hardware and verify/replace any media with unverified redistribution rights (AI video clips, temporary Zira TTS).

### Optional / High-Value Enhancements
1. **Background NPC Micro-Interactions:** Short, grounded greetings or ambient remarks from ordinary pedestrians, Chaiwala, and Sabzi Mandi vendors.
2. **Optional Side Missions & Community Tasks:** Small neighborhood tasks (e.g., helping a shopkeeper or checking the public tap) that enrich Chandrapur's civic life.
3. **Selective Map Expansion & Accessible Interiors:** Open 1–2 key interiors (e.g., full Municipal Records Room, Tea Stall interior seating, or a narrow side lane) without turning the prototype into a sprawling open world.
4. **Character & Material Fidelity Upgrade:** Replace stylized CC0 `UAL1_Standard.glb` meshes with more realistic South Asian 1996 civilian attire, facial expressiveness, and higher-detail street clutter.

## Frontend C + D progress

The 1996 district now includes caliper measurement, document magnification, the repaired office corridor and original story head meshes. A separate walkable 2026 visual demo illustrates drainage conditions. Next integration work is connecting confirmed outcomes, authoritative evidence and live dialogue. Full-body character art, better voices, water/waste interactions and a wider art pass remain candidates. See the [handoff](FRONTEND_OVERHAUL_HANDOFF.md).
