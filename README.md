# Broken Leg Sisyphus

> A physics-driven Sisyphus comedy-masocore game where a tiny, stubby character drags their absurdly large, abnormal broken leg up a steep, unforgiving hill.

## Tool Stack
- **Engine:** Godot **4.6.1** (3D, Forward Plus, **Jolt Physics**)
- **3D Art & Rigging:** Blender 5.3+
- **Version Control:** Git + Git LFS + GitHub (`travist89/Antigrav_vibing`)
- **AI Pair Dev:** Antigravity with shared squad rules (`AGENTS.md`) and Git skill (`.agents/skills/git-team-workflow`)

## Play the Prototype
1. Open this folder (`project.godot`) in **Godot 4.6.1** (or run `godot` from a terminal).
2. Press **F5** to launch `scenes/main.tscn`.

### Controls
| Input | Action |
| :--- | :--- |
| `Left-Click & Drag` | Grab & sling the giant third leg over ledges and obstacles |
| `W / A / S / D` | Crawl your stubby body uphill |
| `SHIFT` (hold) | Brace / dig in your torso for extra drag leverage |
| `SPACE` | Quick heave / yank the third leg upward |
| `Q / E` | Whip the third leg left / right |
| `Right-Click Drag` + `Scroll` | Orbit & zoom camera |
| `R` | Respawn at the bottom of the hill |

## Project Structure (Modular for Squad Collab)
- `scenes/main.tscn` — Main level wrapper (lighting, sky, hill, player, HUD)
- `scenes/player/broken_leg_player.tscn` — Stubby torso (2 normal stubby legs + 3-segment giant broken third leg via `Generic6DOFJoint3D`) + LMB drag physics + camera rig
- `scenes/props/wheelbarrow.tscn` — Physics-simulated rolling wheelbarrow tool (drop your giant third leg in the tray and haul it uphill!)
- `scenes/level/sisyphus_hill.tscn` — Multi-stage hill course, ledges, boulders, wheelbarrows, summit flag
- `scenes/ui/hud.tscn` — Altitude, Best, Painful Tumbles, Drag/Heave bar, Wheelbarrow badge, Controls

## Collaborating With The Boys
Read [CONTRIBUTING.md](./CONTRIBUTING.md) before pushing. Every squad member should branch from `main` and open a PR — never push directly to `main`.
