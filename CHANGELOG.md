# Changelog — Broken Leg Sisyphus

## 2026-12-23 — CC0 Audio Overhaul, JRPG Soundtrack + Media Player, Pause/Debug Separation, Age Vocals & Floor-Clipping Fix

### Full CC0 Audio Overhaul & Deep Gameplay SFX (`scenes/audio/audio_manager.*`, `default_bus_layout.tres`, `assets/audio/`)
- **Multi-Bus Audio Architecture:** Added 5-bus `default_bus_layout.tres` (`Master`, `SFX`, `Voice`, `UI`, `Music`) and autoloaded `AudioManager` (`scenes/audio/audio_manager.tscn` / `.gd`) in `project.godot`.
- **117 Curated Kenney CC0 SFX (`assets/audio/{drag,sfx,jingles,voiceover,ui}/`):** Replaced all old static-heavy recordings and permanently eliminated the constant fan/wind noise loop.
- **Surface-Aware Movement & Dragging Engine:** Velocity-scaled footsteps, scrapes, brushes, and creaks (`stone`, `grass`, `snow`, `wood`, `metal`) trigger dynamically only while moving on ground, plus velocity-scaled landing thuds.
- **Deep Per-Mechanic Integration across 18 Scripts:**
  - **Combat & Pickups:** Young melee weapon pickups, directional swing swooshes (bat, frying pan, crowbar, etc.), hit impacts, and knockback (`young_melee_pickup.gd`, `young_walk_crawl.gd`).
  - **Obstacles, Monsters & Hazards:** Rolling boulders, slip zones, biting hazard latches/bleed ticks, pyramid patrols, themed level monsters, themed obstacles, springs, ice/mud/boost terrain toys, and Jolt moving platform activation/riding cues (`rolling_boulder.gd`, `slip_zone.gd`, `biting_hazard_base.gd`, `pyramid_patrol_npc.gd`, `themed_level_monster.gd`, `themed_level_obstacle.gd`, `level_terrain_toys.gd`, `moving_platform_kit.gd`).
  - **Lifecycle, Milestones & Afterlife:** Milestone mascot cheers/fanfare, Age-Up / cast-vault exertions, Duat river creature splashes & bites, Osiris ferryman ambiance, and UI button/hover clicks (`milestone_mascot.gd`, `lifecycle_cast_vault.gd`, `river_creatures.gd`, `afterlife_crossing.gd`, `title_screen.gd`, `debug_menu.gd`).

### 6-Track CC0 Orchestral JRPG Soundtrack & In-Game HUD Media Player (`assets/audio/music/`, `scenes/ui/music_hud_player.gd`)
- **6 Verified CC0 1.0 Orchestral Tracks** (`assets/audio/MUSIC_CC0_LICENSE.txt`) with `1.2s` dual-player crossfading and automatic context switching (`title`, `act_1`, `act_2`, `act_3`, `duat`, `mustard_heaven`):
  1. `01_title_once_upon_a_time.mp3` — *Once Upon a Time* (TAD) — Title Screen
  2. `02_act1_at_home.mp3` — *Town Theme RPG* (cynicmusic) — Act I (Young)
  3. `03_act2_fantasy_orchestral.mp3` — *Fantasy Orchestral Theme* (Joth) — Act II (Adult)
  4. `04_act3_hope_battle.ogg` — *Hope (Battle)* (MintoDog) — Act III (Old)
  5. `05_duat_great_labyrinth.ogg` — *The Great Labyrinth* (MintoDog) — Death River / Duat
  6. `06_finale_fantasy_choir.mp3` — *Fantasy Choir I* (César da Rocha) — Level 11 Mustard Heaven
- **Bottom-Right HUD Media Player (`scenes/ui/music_hud_player.gd`):** Compact dark-glass bar showing current track title `(1/6)`, Previous (`◀`), Pause/Play (`⏸/▶`, respected across context switches), Next (`▶▶`), and dedicated Music Volume slider (`FOCUS_NONE`).

### Age-Stage Vocal Engine (`assets/audio/voice_age/{young,adult,old}/`, `scenes/audio/audio_manager.gd`)
- **23 Clean Formant-Filtered Age Vocal Clips** synced live via `set_age_stage(stage)` whenever the player switches age or advances Acts:
  - **Young:** High-pitched squeaker/chipmunk yelps (`490–910 Hz`) + pitched-up jump chirps.
  - **Adult:** Deep guttural chesty grunts & heavy leg-drag heaves (`62–132 Hz`) when hauling/vaulting/swinging the giant 3rd leg.
  - **Old:** Raspy, gravelly low grunts.

### Dedicated `ESC` Pause Menu & Separated `~` Debug Console (`scenes/ui/pause_menu.*`, `scenes/ui/debug_menu.gd`)
- **New `ESC` Pause Menu (`scenes/ui/pause_menu.tscn` / `.gd`):** True `get_tree().paused = true` overlay (`PROCESS_MODE_ALWAYS`, disabled on Title Screen) with **Resume**, **Restart (`R`)**, inline **Controls** card, inline **Audio Volumes** (`Master` / `Music` / `SFX` / `Voice` + Mute), **Debug Console (`~`)** shortcut, **Title Screen**, and **Quit**.
- **Separated `~` Debug Console (`scenes/ui/debug_menu.gd`):** Moved exclusively to **`~`** (`KEY_QUOTELEFT`) with `F12` fallback (`Debug [~]` top pill), freeing `ESC` cleanly for pausing.

### Floor-Clipping & Anti-Tunneling Fix (`broken_leg_player.*`, `young_variant_builder.gd`, `young_walk_crawl.gd`, `sisyphus_level_base.gd`, `moving_platform_kit.gd`)
- **Torso Collider Alignment:** Extended `CapsuleShape3D_torso` from bottom `-0.38m` to **`-0.65m`** (`radius = 0.29`, `height = 1.02`, offset `y = -0.14`) so Young, Adult, and Old feet/sandals sit flush on terrain instead of sinking calf-deep.
- **Continuous Collision Detection:** Enabled `continuous_cd = true` on `Torso`, `GiantThigh`, `BrokenShin`, and `GiantFoot`.
- **Young Model & Gecko Crawl Fix:** Aligned `YoungAnimRoot.position.y` to `-0.025` (exact `-0.650m` shoe bottom) and stopped Gecko Crawl from dropping the visual rig `-0.18m` underground.
- **5-Point Grounding & Anti-Tunnel Floor Guard:** Upgraded `is_torso_grounded()` and `_is_grounded()` to 5-point perimeter raycasts (`1.08m`, excluding player RIDs) and added `_enforce_anti_tunnel_floor()` in `broken_leg_player.gd` (reset cleanly on teleports/respawns).
- **Terrain Backface & Moving Platform Clamping:** Enabled `backface_collision = true` on `LongHillCollision` (`sisyphus_level_base.gd`) and clamped rider heights above rising platform decks in `moving_platform_kit.gd` (`torso >= deck_top + 0.655`, limbs `>= deck_top + 0.28`).

---

## Earlier Milestones (PRs #26–#42)
- **PRs #37–#42 (Chef):** Level 11 Mustard Heaven finale + Age-Up cutscene, Old character models, Live-Map Title Screen, 5 Young melee weapons, Controls Overhaul (`RMB` grab/crawl, `SHIFT` sprint, `MMB`/`ALT` camera), 30s Egypt Speedrun timer, Jolt NPC ragdolls, and full 11-map platformer rebuild with carved void gaps, sheer cliff steps, and 10 high-poly moving platform archetypes (`NOTES_FOR_TRAVIS.md`).
- **PRs #26–#36:** 6×4K PureSky cubemaps, volumetric mist sea, themed monsters/obstacles, Lifecycle Campaign Acts I–III, 34 female Checkpoint Personas, steerable Death River lagoon + 18 RNG Age powerups, ED Pill & Wank It pickups, and PR #36 legacy audio strip + `AUDIO_PLAN.md`.

---

## Future Development Goals & Speculative Roadmap
1. **Terrain & Platformer Polish Pass (`NOTES_FOR_TRAVIS.md`):** Smooth out carved void-gap edges, cliff-step colliders, and platform-landing sightlines across all 11 climbs so jumps and vault arcs feel crisp and fair.
2. **Custom Voice Acting Pack (Squad Recordings):** Drop real squad voice lines (Travis, Chef, Starfox) into `assets/audio/voice_age/` and add contextual Checkpoint Persona / Mascot voice quips (recorded cleanly with noise gate + push-to-talk).
3. **Custom Course / Level Builder & Share Codes (`feat/course-builder`):** Finish rebasing and shipping the modular piece builder with `BLS1:` Discord-pasteable share codes so friends can trade custom torture courses.
4. **Expanded Third-Leg Tools & XL Wheelbarrow (`feat/xl-wheelbarrow`):** Build the Blender-sculpted XL Dual-Wheel Contractor Wheelbarrow plus extra physics tools (pogo crutch, grapple winch, shopping cart) for mid-climb comedy variety.
5. **Progression, Speedrun Leaderboards & Unlocks:** Persist per-map best times, death/tumble counters, milestone stats, and unlockable skins/hats/weapons to `user://save.json`, with optional ghost replay playback for racing friends.
6. **Boss Encounters & Dynamic Summit Set-Pieces:** Turn select milestone gates and Level 11's finale into interactive physics boss gauntlets (e.g., dodging Scorpion King's tank treads or out-hauling a rival boulder-pusher).
7. **Co-Op / Ghost Multiplayer (Stretch Goal):** Explore lightweight Godot `ENetMultiplayerPeer` 2–4 player hill races (or shared-leg tandem mode!) once single-player physics and maps are locked in.
8. **Polish, Accessibility & Release Packaging:** Add graphics quality presets (Low/Med/High/Ultra), FOV & camera sensitivity sliders, controller/gamepad support, and automated Windows/Linux export builds via GitHub Actions.

---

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
