---
description: Shared squad rules, engine requirements, and game design context for Antigravity vibe game devving.
---

# Squad Rules — Broken Leg Sisyphus

## Engine & Build Requirements
- **Locked Engine:** **Godot `4.6.1-stable`** (3D, Forward Plus, **Jolt Physics**).
- **Primary Language:** **GDScript** (works in both Standard Godot 4.6.1 and Godot 4.6.1 `.NET`). If C# scripts are ever added later, require Godot `4.6.1` `.NET` + `.NET 8+ SDK`.
- **Always edit the real 3D Godot project (`project.godot` / `res://scenes/...`).** Do NOT create standalone 2D HTML/Canvas preview mockups as a substitute for building and testing the actual 3D Godot 4.6.1 scenes.
- **Verification:** Before committing or opening a PR, verify the project loads cleanly in Godot 4.6.1 (e.g., `godot --headless --path . --quit-after 15` with zero script/scene errors).

## Game Concept
- **Core Premise:** A **3D** physics-comedy Sisyphus climbing game where a tiny, stubby character (with two normal stubby legs) drags their absurdly large, abnormal broken third leg ("a game in between your legs") up a steep, unforgiving hill—using mouse click-and-drag physics and tools like wheelbarrows.
- **Tone & Feel:** Slapstick physics struggle (think *Getting Over It*, *QWOP*, *Sisyphus*, *Human: Fall Flat*). Physics jank should feel hilarious and readable, never frustratingly broken (no infinite clipping through terrain or instant NaN explosions).
- **Core Loop:** Crawl/brace your stubby body -> click-and-drag/heave/swing the giant third leg (or load it into a wheelbarrow/tool) over ledges -> lose balance -> tumble painfully back down the hill -> try again.

## Collaboration & Anti-Conflict Rules
1. **Never work directly on `main`.** Always sync `main` (`git checkout main && git pull origin main`) and create a feature branch (`feat/<topic>`, `fix/<topic>`, `art/<topic>`) before making changes.
2. **Keep scenes modular.** Build new tools, props, obstacles, UI widgets, or mechanics in their own standalone sub-scenes (e.g., `scenes/props/`) and scripts instead of making giant monolithic edits to `broken_leg_player.tscn` or `sisyphus_hill.tscn`.
3. **Protect shared scenes.** Before editing `scenes/main.tscn`, `scenes/player/broken_leg_player.tscn`, or `scenes/level/sisyphus_hill.tscn`, confirm you are synced with latest `origin/main` and keep diffs minimal.
4. **Respect Git LFS.** Never commit large binary files (>10MB) without verifying their extension is tracked in `.gitattributes`.
5. **Small, testable iterations.** Every commit or PR should leave the Godot 4.6.1 project runnable without new console errors.

## Coding & Tuning Standards
- Expose physics parameters (leg mass, joint limits, drag stiffness/damping, crawl force, wheelbarrow stability) as `@export` variables so the squad can tune feel rapidly in the Godot Inspector.
- Keep physics logic inside `_physics_process` for deterministic, frame-rate-independent behavior.
- Avoid relying on `global_script_class_cache` across files where `preload(...)` or base node types keep fresh clones working cleanly on first launch.
- Prefer simple, readable GDScript over over-engineered frameworks—this is a vibe-dev prototype that should stay fast to hack on.
