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
| `W / A / S / D` | Camera-relative run / climb (or steer Death River / wheelbarrow) |
| `SHIFT` | Sprint |
| `SPACE` | **Jump & Double-Jump** (or Cast Vault / Turbo Surge) |
| `Right-Click (Hold)` | Grab / Gecko Crawl (Young) / 3rd-Leg Action |
| `Middle-Click Drag` or `ALT + Mouse` + `Scroll` | Camera orbit & zoom |
| `Left-Click` | Swing Young melee weapon / contextual action |
| `F` | Snap-load / unload your giant third leg into a nearby **Wheelbarrow Power-Up** |
| `ESC` | Open / close the **Pause Menu** (`Resume`, `Restart`, `Controls`, `Audio Volumes`, `Debug Console`, `Title Screen`, `Quit`) |
| `~` *(tilde)* or `F12` | Open / close the **6-Tab Debug Console** (`Levels`, `Character`, `Controls`, `Visuals`, `Physics`, `Audio & UI`) |
| `PgUp` / `PgDn` | Cycle live across all **12 Sisyphus Climbs** (Egypt Pyramid + 10 mega-long climbs + Level 11 Mustard Heaven) |
| `F1` – `F10` | Hot-swap between all 10 control schemes live |
| `0` – `5` / `Tab` | Hot-swap character models live (select Young / Adult / Old in `~ → Character`) |
| `[` / `]` | Cycle Egypt art styles on Level 0 (`0` = 6x4K Egypt sky, `7` = Scorpion King default) |
| `V` | Quick-mute / unmute audio *(also controllable via the bottom-right **HUD Media Player** & `ESC` Pause Menu)* |
| `R` | Respawn player at checkpoint / reset course |

---

## Project Structure (Modular for Squad Collab)
- `project.godot` & `default_bus_layout.tres` — Godot 4.6.1 project config (Forward Plus, Jolt Physics, 5-bus audio layout)
- `scenes/main.tscn` / `scenes/main.gd` — Main wrapper (lighting, sky, level manager, player, afterlife, HUD, pause & debug menus)
- `scenes/player/` — Player rig (`broken_leg_player.*` with CCD & anti-tunnel floor guard), Young/Adult/Old character models (`prototypes/`), and hot-swappable control schemes (`controls/`)
- `scenes/level/` — **Level 0:** Procedural Egypt Pyramid hill, terrain/grass shaders, and off-path boundary monitor
- `scenes/levels/` — **Levels 1–11:** 10 mega-long Sisyphus climbs + Level 11 Mustard Heaven (`sisyphus_level_base.gd`), Jolt moving platform kit (`moving_platform_kit.gd`), Young melee pickups, animated milestone mascots (`milestone_mascot.gd`), and `level_manager.gd`
- `scenes/afterlife/` — Duat underworld crossing with Osiris ferryman, steerable Death River lagoon, 32 swimming river creatures, and water-death swarm
- `scenes/obstacles/` & `scenes/props/` — Wheelbarrow power-up, auto-fitting signs, rolling boulders, slip zones, Jolt ragdoll NPCs, and 7-tier biting hazards
- `scenes/art/` — 10 Mummy-2 / Egypt art direction presets (for Level 0)
- `scenes/audio/` & `assets/audio/` — Autoloaded `AudioManager` (`Master/SFX/Voice/UI/Music` buses), 117 curated Kenney CC0 SFX, 6-track CC0 orchestral JRPG soundtrack, and 23 age-stage vocal clips (`young`/`adult`/`old`)
- `scenes/ui/` — Live-Map Title Screen (`title_screen.gd`), `ESC` Pause Menu (`pause_menu.*`), `~` Debug Console (`debug_menu.gd`), bottom-right **HUD Media Player** (`music_hud_player.gd`), and afterlife overlay

See [CHANGELOG.md](./CHANGELOG.md) for recent build notes and the **Future Development Roadmap**.

---

## Collaborating With The Boys
Read [CONTRIBUTING.md](./CONTRIBUTING.md) before pushing. **Always pull `main` first**, create a feature branch (`feat/<topic>`), and open a Pull Request into `main` — never push directly to `main`.
