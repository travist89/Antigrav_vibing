---
name: git-team-workflow
description: >-
  Use this skill whenever a squad member asks to start a new feature branch,
  sync with main, check Git LFS tracking, commit game changes, or open a
  GitHub pull request in this repository.
---

# Squad Git & GitHub Workflow

Follow this procedure to keep everyone's branches clean and prevent game scene merge conflicts.

## 1. Starting New Work
1. Check working tree status: `git status`
2. If there are uncommitted changes, ask whether to stash or commit them first.
3. Switch to `main` and pull latest:
   - `git checkout main`
   - `git pull origin main`
   - `git lfs pull`
4. Create a descriptive branch:
   - `feat/<short-name>` for new gameplay, obstacles, UI, audio
   - `fix/<short-name>` for bug fixes or physics tuning
   - `art/<short-name>` for models, textures, materials
   - Command: `git checkout -b <branch-name>`

## 2. Committing Changes Safely
1. Inspect changed files: `git status` and `git diff --stat`.
2. Check if any binary assets were added/modified: `git lfs status`.
   - If a large binary asset (>5MB) is NOT listed as LFS-tracked, add its extension to `.gitattributes` BEFORE committing.
3. Verify no unresolved merge conflict markers exist (`<<<<<<<`, `=======`, `>>>>>>>`).
4. Stage and commit with a clear conventional message (`feat: ...`, `fix: ...`, `art: ...`, `chore: ...`).

## 3. Syncing With `main`
1. Fetch latest remote state: `git fetch origin`.
2. Merge or rebase `origin/main` into the feature branch (`git merge origin/main` is safest when scene files are involved).
3. If a scene/prefab conflict happens, stop and tell the user clearly which scene collided rather than blindly guessing.

## 4. Pushing & Opening a Pull Request
1. Push the branch: `git push -u origin <branch-name>`.
2. If `gh` CLI is installed and authenticated, open the PR using `.github/PULL_REQUEST_TEMPLATE.md`:
   - `gh pr create --fill` (or with a clear `--title` and `--body`).
3. If `gh` is not installed, give the user the GitHub compare URL printed by `git push` so they can open the PR in one click.
