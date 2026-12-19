---
description: Shared squad rules and game design context for Antigravity vibe game devving.
---

# Squad Rules — Broken Leg Sisyphus

## Game Concept
- **Core Premise:** A physics-comedy Sisyphus climbing game where a tiny, stubby character drags their absurdly large, abnormal broken leg up a steep, unforgiving hill ("a game in between your legs").
- **Tone & Feel:** Slapstick physics struggle (think *Getting Over It*, *QWOP*, *Sisyphus*, *Chained Together*). Physics jank should feel hilarious and readable, never frustratingly broken (no infinite clipping through terrain or instant NaN explosions).
- **Core Loop:** Crawl/pull/leverage your stubby body -> drag/heave/swing the giant broken leg over ledges -> lose balance -> tumble painfully back down the hill -> try again.

## Collaboration & Anti-Conflict Rules
1. **Never work directly on `main`.** Always create or switch to a feature branch (`feat/<topic>`, `fix/<topic>`, `art/<topic>`) before making changes.
2. **Keep scenes modular.** Build new props, obstacles, UI widgets, or mechanics in their own standalone sub-scenes/prefabs and scripts instead of making giant monolithic edits to the main level scene.
3. **Protect shared scenes.** Before editing the main level or player rig scene, confirm no unrelated changes are mixed in and keep diffs minimal.
4. **Respect Git LFS.** Never commit large binary files (>10MB) without verifying their extension is tracked in `.gitattributes`.
5. **Small, testable iterations.** Every commit or PR should leave the project runnable without new console errors.

## Coding & Tuning Standards
- Expose physics parameters (leg mass, joint stiffness/damping, drag friction, pull force, slope angles) as inspector-exported variables so the squad can tune feel rapidly during playtests.
- Keep physics logic inside fixed physics ticks (`_physics_process` in Godot / `FixedUpdate` in Unity) for deterministic, frame-rate-independent behavior.
- Prefer simple, readable code over over-engineered frameworks—this is a vibe-dev prototype that should stay fast to hack on.
