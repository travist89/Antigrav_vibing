# Notes for Travis — Project Status & Handoff

## Latest Status Update (Dec 28 — 3D World Rebuild, Inside the Internet & Next Priorities)

### What Landed on `main` Today
- **PR #44 (`099ab2e`) — 3D World Rebuild Engine, High-Fidelity Pilots & 360° Death River:**
  - Continuous smoothed 3D front-facing mountain engine (`world_terrain_builder.gd`, `sculpted_level_base.gd`), 1024×1024 seamless Ground PBR + 512×512 Prop PBR (`assets/textures/pbr/`), solid Jolt colliders on scenery houses/trees/boulders, GPU-instanced wind-swaying foreground ground cover (`ground_foliage_kit.gd`), and Forward+ ACES/SSAO/SSIL/aerial fog (`world_atmosphere_kit.gd`).
  - 3-Lives + rare high-skill `+1 Life` + 360° enclosed **Death River** overhaul, permanent ED Pill / Wank It pickups, auto-release 3rd-leg grab on vanishing platforms, auto-grounded `WallPiston`s, Fall Guys–style narrow railed treadmills, pit spike beds, and bolted grab-hook crossbars.
  - Rebuilt pilots on `main`: **Giant Beanstalk** (Young) & **Daytime San Francisco** (Adult).
  - Built our **12 sculpted high-detail Meme NPCs** (`meme_npc_kit.gd`, `meme_npc_models_a/b/c.gd`).
- **PR #45 (`3c58f1f`) — New 2nd Adult Map: `4. [ADULT] Inside the Internet (Mt. Motherboard)`:**
  - Dedicated memes & PC-gaming world (`level_12_inside_the_internet.gd`, `internet_scenery_kit.gd`) featuring 1K PCB/Silicon/Heatsink PBR textures, 6,791 grounded PC hardware monuments (RGB PCs, meme monitors, mouse cursors, floppy disks, headsets, routers, USB plugs, BSOD Megalith, RTX Mega-GPU, Wi-Fi Spire), and all **12 Meme Legends** together in one world.
  - **Egypt 30s Speedrun** shifted cleanly to index `7` and remains 100% untouched.

### Saved WIP Branch (NOT Replaced or Discarded)
- **`feat/3d-world-rebuild-wave1` (`f785232`):** Contains the rebuilt 3D environments for **Wave 1** (**Grassy Knoll**, **Great Wall**, **Snowy Mountain**, **Tokyo Escalator**). The environments look great and are safely preserved on this branch — **do not discard or replace them**.

### Mandatory Next Priorities (Before Building Any More Maps!)
Playtesting Wave 1 revealed 3 critical things we MUST address next before continuing to Wave 2/3:
1. **Huge Obstacle & Set-Piece Variety Expansion:** Right now the rebuilt Adult maps repeat the exact same obstacle sequence/template (10m hook wall → 14m elevator → headwind treadmill → roller → 16m hook wall → boost treadmill → phase blocks). Before modifying or building any more maps, we need to design and build **a large new library of distinct, map-specific obstacles and platforming mechanics** so every single world plays and feels genuinely unique!
2. **Restore & Expand Biters Across Maps:** Wave 1 Adult maps currently have **zero biters** — bring biters back across maps alongside themed enemies so combat/dodging pressure stays lively.
3. **Fix Grassy Knoll Sky-Spawn Bug:** Starting **Grassy Knoll** on `feat/3d-world-rebuild-wave1` currently spawns the player high in the sky — fix the spawn/start grounding on `level_03_grassy_knoll.gd` during the Wave 1 variety & biter pass.

---

# Earlier Handoff — Post-Platformer Rebuild (PR #41)

Hey Travis! Here's a quick heads-up on what landed today and what needs a polish pass next when you jump back in.

## What We Built Today (PR #41 — `9859522`)
- **3D Platformer Core Engine (`scenes/levels/moving_platform_kit.gd` & `scenes/levels/platform_theme_factory.gd`):**
  - Added 10 Jolt-safe moving platform & dynamic obstacle archetypes: Vertical Elevators, Lateral Shuttles, Horizontal Carousels & Vertical Ferris-Wheel Orbiters, Living Themed NPC Carriers, Weight-Reactive Seesaws, Crumbling Tiles, Overhead Pendulums, Spinning Rollers, Rhythm Phase Blocks, and Spring Pads.
  - Locked flat moving platform riding (`carry_rider` + `PhysicsServer3D` transform lock, `0.0000m` drift) so standing on a moving platform feels like solid ground.
  - Added a 3D Drop-Shadow Landing Ring under the player in `scenes/player/broken_leg_player.gd` to make platform landings readable.
- **True Carved Void Gaps & Sheer Vertical Cliff Steps (`scenes/levels/sisyphus_level_base.gd`):**
  - Updated all **11 custom maps** (Young: Beanstalk, Grassy Knoll; Adult: San Francisco, Great Wall, Snowy Alps, Tokyo Escalator; Old: Mount Olympus, Mars, Volcano, Cosmic Valhalla, Mustard Heaven) with real carved open void gaps (fall = death) and sheer vertical cliff steps for elevators/spring-pads.
  - **Egypt 30s Speedrun** and **Death River** were intentionally left untouched.
- **Spawn & StartPad Fixes:**
  - Enforced clean StartPad exclusion zones (zero obstacles/props on any StartPad).
  - Fixed Adult frame-0 sky-launch (freeze-bind joint reattachment) and Old detached 3rd-leg joints.

## Next Up — Terrain Design & Cleanup Polish Pass Needed
Now that all 11 maps have moving platforms, carved void gaps, and sheer cliff steps, **the maps need another dedicated polish pass for terrain design and cleanup**:
1. **Terrain sculpt & flow around void gaps / cliff steps:** Refine slopes, transitions, and sightlines entering/exiting every carved void gap and sheer cliff face across all 11 maps so each platforming set-piece feels hand-crafted and naturally integrated into the hill.
2. **Jump & difficulty tuning per age stage:** Playtest Adult and Old platformer sections end-to-end (with 3rd-leg scaling, ED Pill / Wank It pickups, and Persona checkpoints) to fine-tune platform speeds, gap widths, and spring-pad arcs where needed.
3. **Visual & prop cleanup:** Do a final visual sweep around void gap lips, cliff faces, roadside landmarks, and gantries to catch any awkward seams, floating accents, or cluttered areas introduced by the terrain cuts.
