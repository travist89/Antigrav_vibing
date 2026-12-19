# Vibe Game Devving With The Boys — Git & GitHub Playbook

Welcome to the squad repo. Follow this lightweight workflow so we can ship fast, vibe-code with Antigravity, and never blow up each other's scenes.

## First-Time Setup (Every Boy Runs Once)

1. Install **Git** (with Git LFS included) and the pinned engine version in `README.md`.
2. Clone the repo and verify LFS is active:
   ```bash
   git clone <REPO_URL>
   cd Antigrav_vibing
   git lfs install
   git lfs pull
   ```
3. Open this folder in **Antigravity** — it will automatically load our shared `AGENTS.md` rules and `.agents/skills/` workflows.

## Daily Workflow (The 5-Step Loop)

1. **Sync `main` before starting anything new:**
   ```bash
   git checkout main
   git pull origin main
   ```
2. **Create a feature branch** (never commit directly to `main`):
   - `feat/<name>` — new gameplay, physics, level section, audio, UI
   - `fix/<name>` — bug fix or tuning tweak
   - `art/<name>` — 3D models, textures, materials
   - Example: `git checkout -b feat/leg-ragdoll-joints`
3. **Build & vibe-code on your branch.** Commit small, working checkpoints often:
   ```bash
   git add -A
   git commit -m "feat: add floppy knee hinge joint on oversized leg"
   ```
4. **Push and open a Pull Request on GitHub:**
   ```bash
   git push -u origin feat/leg-ragdoll-joints
   ```
   Open a PR into `main`, fill out the short checklist, and have one of the boys sanity-check & merge (Squash & Merge keeps `main` super clean).
5. **Delete merged branches** and pull fresh `main` before the next feature.

## Golden Rules to Avoid Scene Merge Conflicts

Game engine scene files (`.tscn` in Godot, `.unity`/`.prefab` in Unity) are the #1 cause of painful merges. Keep them painless:

1. **One owner per scene at a time.** Call out in Discord/chat if you're editing the main hill/level scene.
2. **Build modular prefabs/sub-scenes.** Work on your obstacle, player rig, or UI in its own dedicated scene/prefab + script, then drop a single instance into the main level when ready.
3. **Keep PRs small and fast.** Merging every few hours beats merging 3 days of work.
4. **Never commit raw huge binaries without LFS.** `.gitattributes` already tracks `.glb`, `.fbx`, `.blend`, `.png`, `.wav`, `.ogg`, etc. Check `git lfs status` if you add a new asset format.
5. **Use Antigravity's built-in Git workflow skill.** You can literally tell Antigravity: *"Start a new feature branch for hill boulders"* or *"Sync my branch with main and prep a PR"*.

## Recommended GitHub Repo Settings (Repo Owner)

Once pushed to GitHub, enable under **Settings -> Branches -> Branch protection rules (`main`)**:
- Require a pull request before merging (1 approval optional when moving fast, or allow self-merge after CI passes)
- Require status checks to pass (`Repo Hygiene Check`)
- Enable **Automatically delete head branches** under **Settings -> General**
