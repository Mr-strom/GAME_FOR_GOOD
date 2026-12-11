# WHO'S GONNA BE THE NEXT? — CITY OF ECHOES

An AAA-inspired first-person 3D cinematic narrative game prototype set in **Chandrapur**, a fictional Indian city. A municipal historical records archivist uses an experimental AI system, **CHRONICLE**, to trace the city's 2026 urban crises back to decisions made in 1996.

> **Project Status:** Playable vertical-slice prototype through **Phase 2A** (complete 2026 → 1996 introduction and walkable 1996 Old Market district). NPC intelligence, dynamic traffic, missions, deterministic city simulation, and local Intel OpenVINO inference are **planned** for Phases 2B–5 and are not yet implemented.

---

## Story & Dual Timelines

- **2026 Chandrapur (Present):** Monsoon rain, failing drainage, traffic gridlock, and civic unrest. Inside a weathered bedroom, a televised news broadcast frames the city's crisis before the player steps out into an opening cinematic and accesses **CHRONICLE** — initiating a 30-year temporal reconstruction.
- **1996 Chandrapur (Past):** The player awakens in the same room thirty years earlier — warmer morning sunlight, 1996 appointment letter and calendar, analog clock, and morning birds — and steps outside into **Old Market**, a bustling ~96-metre Indian street leading to the Chandrapur Municipal Office.

---

## Implemented Features (Through Phase 2A)

- **Phase 1A — 2026 Bedroom & Controls:** First-person `CharacterBody3D` movement, mouse look, raycast interaction, hinged entrance door, and 6-second wake-up camera handoff.
- **Phase 1B — Environment & Atmosphere:** Blender-authored furniture (`room_2026_furniture.glb`), PBR plaster/timber/tile surfaces, cool rainy window shader, warm desk practical, and spatial audio (monsoon rain, ceiling fan, CRT hiss, door creak).
- **Phase 1C — Continuous Introduction:** Seamless flow from `room_2026` → CRT news broadcast (`SubViewport` + spatial audio) → opening cinematic → interactive **CHRONICLE** terminal → time-travel cinematic → `room_1996` (with period dressing and morning ambience).
- **Phase 1D — Playable Polish Pass:** Upgraded `room_2026_polished.glb` and 2K surfaces, eyelid/blink wake-up sequence, guarded hold-`Space` cinematic skip, `F8` High/Balanced quality preset toggle (4× MSAA + SSIL + 1080p cinematics vs. 2× MSAA + 720p), and survey-themed CHRONICLE UI.
- **Phase 2A — Old Market Foundation:** Playable ~96 m 1996 Indian market district connected directly to `old_market_requested`:
  - Protagonist's 3-storey residence with safe exterior spawn
  - Two- and three-storey Indian shopfronts and jali-balcony buildings
  - Tea stall (*Chai Tapri*), general stores, and vegetable market (*Sabzi Mandi*)
  - Open roadside drainage channel and small construction site
  - Chandrapur Municipal Office landmark at the north end of the street
  - Vintage scooters, motorcycles, bicycles, autorickshaws, utility poles, and overhead cables
  - Walkable road/pavement colliders, 7 `MissionMarkers`, and `IntegrationPoints` placeholders

---

## Gameplay Screenshots

| 2026 Bedroom (Phase 1D) | Old Market Spawn (Phase 2A) |
| --- | --- |
| ![2026 Bedroom](docs/phase_1d/01_2026_room.png) | ![Old Market Spawn](docs/phase_2a/01_spawn_residence.png) |

| Old Market Street (Phase 2A) | Municipal Office Landmark (Phase 2A) |
| --- | --- |
| ![Old Market Street](docs/phase_2a/03_market_street_view.png) | ![Municipal Office](docs/phase_2a/06_municipal_office.png) |

---

## Technology Stack

- **Engine:** Godot 4.7.2 (Forward+ / Vulkan)
- **Scripting:** GDScript
- **3D & Materials:** Blender 5.3, glTF/GLB modular assets, Poly Haven 1K/2K PBR textures
- **Audio & Video:** Theora/Vorbis (`.ogv`) cinematics, spatial `AudioStreamPlayer3D` WAVs
- **Planned Backend:** Python & local Intel OpenVINO inference (`backend/`, Phase 4)

---

## Project Structure

```text
CityOfEchoes/
├── game/                   # Godot 4.7.2 project (open project.godot from here)
│   ├── assets/             # Runtime GLBs, PBR textures, audio, shaders, OGV cinematics
│   ├── scenes/             # phase1/, phase2/ (old_market.tscn), player/, objects/
│   ├── scripts/            # Sequence, player controller, room dressing, Old Market builder
│   └── tests/              # Automated Godot validation & screenshot scripts
├── docs/                   # Production tracker, asset manifest, technical decisions, captures
├── licenses/               # Third-party attribution & license records (ATTRIBUTIONS.md)
├── story/                  # Approved Phase 1 narrative & scene flow
├── production/             # Editing scripts, timelines, Blender sources (large raw media excluded)
└── backend/                # Reserved for future Python / Intel OpenVINO integration
```

---

## Installation & Running the Game

### Prerequisites
- **[Godot Engine 4.7.2](https://godotengine.org/download)** (Standard build, Forward+ capable GPU)
- **[Git LFS](https://git-lfs.com/)** (used for `.ogv` runtime cinematics)

### Clone & Run
```bash
git lfs install
git clone https://github.com/Mr-strom/GAME_FOR_GOOD.git
cd GAME_FOR_GOOD
```

**Option A — Godot Editor:**
1. Open Godot 4.7.2 and import `game/project.godot`.
2. Press **F5** to play from the full Phase 1 introduction (`scenes/phase1/phase1.tscn`), or open `scenes/phase2/old_market.tscn` and press **F6** to jump directly into Old Market.

**Option B — Command Line:**
```bash
godot --path ./game
```

---

## Controls

| Input | Action |
| --- | --- |
| `W` `A` `S` `D` | Move |
| `Mouse` | Look around |
| `Left Click` | Capture mouse cursor |
| `Esc` | Release mouse cursor |
| `E` | Interact (open doors, trigger CHRONICLE reconstruction) |
| `Hold Space` | Skip opening / time-travel cinematic |
| `F8` | Toggle High / Balanced graphics preset |

---

## Development Roadmap

### Phase 2B — Living City *(Planned)*
- Dynamic pedestrians
- NPC character models and animations
- Period-appropriate shop signage
- Environmental movement
- Street sounds
- Basic traffic behavior
- Improved city graphics

### Phase 3 — Interactive Gameplay *(Planned)*
- *The First Complaint*
- *The Blocked Drain*
- Infrastructure inspection
- Evidence collection
- Contractor confrontation
- Mission progression

### Phase 4 — AI and Simulation *(Planned)*
- CHRONICLE intelligence
- Contextual NPC conversations
- NPC memory
- Local Intel OpenVINO inference
- Deterministic city simulation
- Meaningful consequences

### Phase 5 — Final Integration *(Planned)*
- Ending sequence
- Visual polish
- Performance optimization
- Intel-platform validation
- Final demonstration build

---

## Known Limitations

- **Static Phase 2A District:** Vehicles and stalls are static props; dynamic traffic, pedestrians, NPCs, missions, and OpenVINO inference are not yet implemented.
- **Signage & Street Audio:** Most shop hoardings are blank frames (except the Municipal Office signboard); street-level crowd/vehicle audio is pending.
- **Excluded Local Production Files:** Raw AI video clips (`production/generated_videos/`), duplicate checkpoint copies (`production/editing_project/phase_*_checkpoint/`), and `production/final_cinematics/*.mp4` are excluded from Git to keep the repository lightweight. All runtime `.ogv` cinematics required to play the game are included in `game/assets/` via Git LFS.

---

## Asset Credits & Licensing Notes

See [licenses/ATTRIBUTIONS.md](licenses/ATTRIBUTIONS.md) and [docs/ASSET_MANIFEST.md](docs/ASSET_MANIFEST.md) for full provenance:
- **Indian Bazaar Street and Temple** (`3dassets.dev`, modular GLBs in `game/assets/old_market/models/`): **CC0 1.0 Universal**.
- **Poly Haven PBR Textures** (`asphalt_02`, `beige_wall_001`, `blue_plaster_weathered`, `concrete_floor_02`, `brick_wall_001`): **CC0 1.0 Universal**.
- **Project-Authored Assets:** Blender room/furniture models, procedural textures, Godot scripts/scenes, and synthesized SFX.
- **Unverified / Temporary Media Notice:** The pre-rendered AI-generated cinematic clips and temporary Microsoft Zira Desktop TTS voice tracks have **unverified redistribution terms**; keep this repository **private** until usage rights and competition redistribution requirements are confirmed.
