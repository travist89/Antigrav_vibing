# Broken Leg Sisyphus

> A **3D** physics-comedy Sisyphus climbing game built in **Godot 4.6.1 (Jolt Physics)** where a tiny, stubby character drags their absurdly large, abnormal broken third leg up an unforgiving hill — with tools like wheelbarrows to help haul it.

---

## Build & Dev Requirements

Everyone working on this repo needs the same core toolchain so scenes, physics, and assets stay 100% compatible:

| Tool | Required? | Version / Notes | Download |
| :--- | :--- | :--- | :--- |
| **Godot Engine** | **Required** | **Godot `4.6.1-stable`** (3D, Forward Plus, Jolt Physics). **Standard (GDScript)** is recommended because the codebase is pure GDScript. **Godot `4.6.1` .NET** also works (if you already use it or we add C# scripts later) — just install the **.NET 8+ SDK** alongside Godot .NET. | [godotengine.org/download](https://godotengine.org/download/) |
| **Git + Git LFS** | **Required** | **Git `2.40+`** with **Git LFS** enabled (`git lfs install`). Required so 3D models, textures, and audio don't bloat the repo. | [git-scm.com/downloads](https://git-scm.com/downloads) |
| **Vulkan 1.2+ GPU** | **Required** | Required for Forward Plus 3D rendering. *(Older laptops can launch with `--rendering-method gl_compatibility`.)* | — |
| **Antigravity** | **Recommended** | Open the repo root folder in Antigravity — it automatically loads `AGENTS.md` and our shared `.agents/skills/git-team-workflow` skill. | — |
| **Blender** | **Optional (Art)** | **Blender `5.3+`** for sculpting/rigging custom `.glb` / `.blend` 3D assets. | [blender.org/download](https://www.blender.org/download/) |
| **GitHub CLI (`gh`)** | **Optional** | Helpful for creating/merging PRs straight from the terminal (`winget install GitHub.cli`). | [cli.github.com](https://cli.github.com/) |

> **Important:** This is a **3D Godot 4.6.1** project. Always build and playtest inside **Godot 4.6.1** (`project.godot` -> `scenes/main.tscn`), not standalone 2D HTML preview mockups.

---

## Quickstart: Clone, Build & Play

1. **Clone the repo & pull Git LFS assets:**
   ```bash
   git clone https://github.com/travist89/Antigrav_vibing.git
   cd Antigrav_vibing
   git lfs install
   git lfs pull
   ```
2. **Open in Godot 4.6.1:**
   - Launch **Godot 4.6.1** -> click **Import** -> select `project.godot` -> press **F5** to play!
   - *(Optional CLI launch if `godot` is on your PATH: `godot --path .`)*
3. **Verify build cleanly before opening a PR (headless check):**
   ```bash
   godot --headless --path . --quit-after 15
   ```
   Must exit with **0 errors**.

---

## Controls
| Input | Action |
| :--- | :--- |
| `Left-Click & Drag` | Grab & sling your giant third leg **or** grab a Wheelbarrow / tool |
| `F` | Snap-load / unload your giant third leg into a nearby **Wheelbarrow Power-Up** (`+95%` speed, `-78%` leg weight, powered uphill drive!) |
| `W / A / S / D` | Crawl your stubby body uphill / drive powered wheelbarrow |
| `SHIFT` (hold) | Brace / anchor your torso for extra drag leverage |
| `SPACE` | **Wheelbarrow Turbo Surge** (when docked) or quick heave on foot |
| `Q / E` | Whip the third leg left / right |
| `Right-Click Drag` + `Scroll` | Orbit & zoom camera |
| `R` | Respawn player & reset wheelbarrows |

---

## Project Structure (Modular for Squad Collab)
- `project.godot` — Godot 4.6.1 project config (Forward Plus + Jolt Physics + Input Map)
- `scenes/main.tscn` — Main level wrapper (lighting, sky, hill, player, HUD)
- `scenes/player/broken_leg_player.tscn` — Stubby torso (2 normal stubby legs + 3-segment giant broken third leg via `Generic6DOFJoint3D`) + LMB drag physics + camera rig
- `scenes/props/wheelbarrow.tscn` — Physics-simulated rolling wheelbarrow tool (drop your giant third leg in the tray and haul it uphill!)
- `scenes/level/sisyphus_hill.tscn` — Multi-stage hill course, ledges, boulders, wheelbarrows, summit flag
- `scenes/ui/hud.tscn` — Altitude, Best, Painful Tumbles, Drag/Heave bar, Wheelbarrow badge, Controls

---

## Collaborating With The Boys
Read [CONTRIBUTING.md](./CONTRIBUTING.md) before pushing. **Always pull `main` first**, create a feature branch (`feat/<topic>`), and open a Pull Request into `main` — never push directly to `main`.
