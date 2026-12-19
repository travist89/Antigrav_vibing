# Changelog — Broken Leg Sisyphus

## 2026-12-19 — Day Two (PRs #18–#25)

### PR #25 — Redesigned `ESC` Debug Menu, Mario 64 Default Controls, Initial Voice Trim & Docs
- **Uncluttered 6-Tab Debug & Game Menu (`scenes/ui/debug_menu.gd`):**
  - Easier toggle keybinds: **`ESC`** and **`P`** (with `~` and `F12` preserved as aliases; `M` kept free for art switcher).
  - Compact top pill (`Menu [ESC]` + live FPS).
  - Reorganized into 6 framed dark-glass tabs (`720x520`, scrollable, `FOCUS_NONE` on all controls):
    1. **`Levels`** — 11 Sisyphus Hills (`0–10`) + framed **Milestone Sightseeing Warp** card (`M1–M5`, `SUMMIT`).
    2. **`Character`** — Separated cleanly from Art Styles; framed **Life Stage** pills (`Young — No 3rd Leg`, `Middle Age — Giant 3rd Leg`, `Old — Coming Soon`) + **Character Models (`0–5`)**.
    3. **`Controls`** — `F1–F10` with **`F4: Mario 64 Arcade ★ Default`** badged + Quick Actions (`Respawn [R]`, `Warp +15m`).
    4. **`Visuals`** — Egypt Art Styles (`0–10`, Level 0), Day/Night Cycle, and Weather VFX.
    5. **`Physics`** — Gravity, Time Scale, Third Leg Weight, V-Sync, Reset Knobs.
    6. **`Audio & UI`** — Master Volume, Mute (`[V]`), Reload/Test Voice (`[Shift+V]`), Legacy Panels toggle, Copy Config JSON.
- **Super Mario 64 Arcade Locked as Launch Default (`scenes/main.gd`, `scenes/player/broken_leg_player.gd`, `scenes/ui/control_switcher.gd`):**
  - Launch default switched from `F1: Getting Over It` to **`F4: Mario 64 Arcade`** (`WASD` crisp run + `SPACE` jump/double-jump + `RMB` camera + `F` wheelbarrow).
  - Switching `Young → Middle Age` preserves/restores the active adult control scheme cleanly.
- **Initial Voice Clip Denoise & Tight Trim Pass (`assets/audio/voice/**/*.wav`):**
  - Trimmed all 5 custom headset-mic `.wav` clips down from up to `1.47s` to `0.16s–0.24s` (split the two identical `1.47s` 3-grunt files into distinct effort/tumble bursts) with 120 Hz HPF, 7.5 kHz LPF, spectral subtraction, fade-in/fade-out, and `-1.5 dBFS` normalization.
  - *Follow-up queued (Next Major Build):* Background fan-like noise is still noticeable during gameplay — **Overall Audio Overhaul** (root-causing remaining noise across SFX/voice/import cache + upgrading full soundscape) is next on deck.
- **Docs (`README.md`, `CHANGELOG.md`):** Updated controls, hotkeys, and modular directory structure for the squad.

### PR #24 — 10 Mega-Long Sisyphus Climbing Levels & Unique Milestone Mascots (`03ba0eb`)
- Added shared long-hill ribbon/Jolt terrain foundation (`scenes/levels/sisyphus_level_base.gd`), animated cheering 3D mascot engine (`scenes/levels/milestone_mascot.gd`), and runtime switcher (`scenes/levels/level_manager.gd`, `PgUp`/`PgDn` + Debug Menu).
- Added **10 extra-long (540m–640m, 165m–225m elevation) Sisyphus climbs**, each with 5 flat milestone terraces, grand summit monument, motivational signs, custom sky/lighting, hazards, and a unique animated 3D mascot:
  1. **San Francisco Endless Hill** (*Sourdough Sam*, Cable-Car Sea Lion)
  2. **Frostbite Peak / Snowy Mountain** (*Yeti Bro Barnaby*)
  3. **Endless Grassy Knoll** (*Sir Baa-siphus*, Laurel-Crowned Highland Sheep)
  4. **Tartarus to Mount Olympus** (*Athenios*, Hermes' Winged-Sandal Owl)
  5. **Mount Doom Caldera** (*Ignis*, Magma Gecko)
  6. **Sky Dragon Great Wall** (*Master Bao*, Jade Kung-Fu Panda)
  7. **Infinite Shibuya Broken Escalator** (*Shiba-Senpai*)
  8. **Jack's Skyward Beanstalk** (*Sir Goosey*, Crowned Golden Goose)
  9. **Mars: Olympus Mons** (*ROVR-9*, Googly-Eyed Mars Rover)
  10. **Bifrost to Valhalla** (*Huginn*, Viking Hype Raven)

### PRs #18–#23 — Chef's Day-Two Drops (`ecf662c`..`bd66633`)
- **#23:** Young character variants (all 6 models, no 3rd leg) + walk & crawl controls + Age selector in menu.
- **#22:** Continuous liquid red bleed spray while biting hazards are latched onto the player.
- **#21:** Physics-based pop-apart death explosion with colliding gibs, ground-sticking red puddles, and underwater crimson bubbles.
- **#20:** Auto-fitting wooden sign `Label3D` text sizing.
- **#19:** 32 swimming Duat river creatures, rip-apart water death, and caustic underwater riverbed.
- **#18:** Git LFS pointer renormalization for all 9 skybox/backdrop textures.
