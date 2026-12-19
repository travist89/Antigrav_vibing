# Vibe Game Devving With The Boys — Git & GitHub Playbook

Welcome to the squad repo. Follow this lightweight workflow so we can ship fast, vibe-code with Antigravity, and never blow up each other's scenes.

## First-Time Setup (Every Boy Runs Once)

1. Install the **Build Requirements** listed in [README.md](./README.md):
   - **Godot `4.6.1-stable`** (Standard GDScript recommended; Godot `4.6.1` .NET + `.NET 8+ SDK` also works if you want C# support)
   - **Git** (with **Git LFS** checked during install)
   - *(Optional)* **Blender `5.3+`** for 3D modeling and **GitHub CLI (`gh`)** for terminal PRs
2. Clone the repo and verify LFS is active:
   ```bash
   git clone https://github.com/travist89/Antigrav_vibing.git
   cd Antigrav_vibing
   git lfs install
   git lfs pull
   ```
3. Open `project.godot` in **Godot 4.6.1** and press **F5** to confirm the 3D game runs.
4. Open this folder in **Antigravity** — it will automatically load our shared `AGENTS.md` rules and `.agents/skills/` workflows.

## Daily Workflow (The 5-Step Loop)

1. **ALWAYS sync `main` before starting anything new** (so your branch has everyone's latest features and doesn't diverge!):
   ```bash
   git checkout main
   git pull origin main
   git lfs pull
   ```
2. **Create a feature branch** (never commit directly to `main`):
   - `feat/<name>` — new gameplay, physics, tools, level section, audio, UI
   - `fix/<name>` — bug fix or tuning tweak
   - `art/<name>` — 3D models, textures, materials
   - Example: `git checkout -b feat/skateboard-tool`
3. **Build & test in Godot 4.6.1 on your branch.** Commit small, working checkpoints often:
   ```bash
   git add -A
   git commit -m "feat: add skateboard tool for giant third leg"
   ```
4. **Push and open a Pull Request on GitHub:**
   ```bash
   git push -u origin feat/skateboard-tool
   ```
   Open a PR into `main`, fill out the short checklist, and merge (Squash & Merge keeps `main` clean).
5. **Delete merged branches** and pull fresh `main` before starting the next feature.

## Golden Rules to Avoid Scene Merge Conflicts

Game engine scene files (`.tscn`) are the #1 cause of painful merges. Keep them painless:

1. **One owner per core scene at a time.** Call out in Discord if you're editing `broken_leg_player.tscn`, `sisyphus_hill.tscn`, or `hud.tscn`.
2. **Build modular sub-scenes.** Put new tools/obstacles in `scenes/props/` (like `wheelbarrow.tscn`) or new mechanics in their own scene + script, then drop a single instance into the main level when ready.
3. **Always verify in Godot 4.6.1 (3D) before opening a PR.** Do not rely on 2D HTML preview mockups as a substitute for testing the real Godot 3D scene (`scenes/main.tscn`).
4. **Never commit raw huge binaries without LFS.** `.gitattributes` already tracks `.glb`, `.fbx`, `.blend`, `.png`, `.wav`, `.ogg`, etc. Check `git lfs status` if you add a new asset format.
5. **Use Antigravity's built-in Git workflow skill.** Tell Antigravity: *"Pull latest main and start a new feature branch for hill boulders"* or *"Commit, push, and open a PR"*.
