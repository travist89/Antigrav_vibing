# Notes for Travis — Project Status & Handoff

## Latest Status Update (Dec 31 — 30-Obstacle Expansion Kit, Thick Boundary Light-Beams, Exact OOB Death & Wave 1)

### What Landed on `main`
- **30-Obstacle Expansion Kit (`obstacle_expansion_a..f.gd` + `obstacle_expansion_kit.gd`):** 30 brand-new Jolt-safe physics-comedy obstacles + Low-Gravity & True Ice physics modifiers (Wipeout Sweeper Bars, Swinging Bells/Wrecking Balls, Rolling Boulder Chutes, Crosswind Gust Zones, Ballistic Catapults, Interlocking Spinning Gears, 3rd-Leg Ziplines, Clearer Fall Guys Door Dash Gates, Bouncy Mushroom/Cloud Chains, Tilting Domino Planks, Takeshi's Castle Stepping Stones, Updraft Tornado Vortices, Mousetrap Flippers, 360° Tilt Arenas, Sweeping Lasers, Overhead Crushers, Spring-Loaded Boxing Gloves, Giant Hamster Wheels, Pop-Up Pillar Grids, Magnetic Repulsor Pillars, Swinging Rope Bridges, Giant Steamrollers, Buzzsaw Pendulums, Seesaw Catapults, Sliding Wall-Crushers, Rotating Multi-Arm Bridge Spokes, Proximity Blast Mines, Bumper Slaloms, Moving Laser Walls, & Giant Tipping Splash Buckets).
- **Thick 3D Path Boundary Light-Beams + Strict Entire-Body Ground-Touch OOB Death (`world_terrain_builder.gd`, `sculpted_level_base.gd`):** Chunky glowing 3D energy rail + ground curb + force-field curtain + pylons tracing exact playable bounds; touching ground outside the beams with your **entire body** kills you (`0.16s` debounce), while airborne jumps/swings or having 1 foot inside stays legal.
- **Universal Frame-0 Sky-Spawn Fix (`sculpted_level_base.gd`):** `_sync_all_jolt_body_transforms()` teleports all `AnimatableBody3D` obstacles cleanly before frame 0.
- **Beanstalk StartPad Fix & Wave 1 Maps Overhauled:** Removed stray StartPad mushroom cap on Beanstalk; rebuilt **Grassy Knoll**, **Great Wall**, **Snowy Mountain**, and focused **Tokyo Escalator** with unique 3D path silhouettes and restored themed Biters.

### Important Next-Pass Note — Redo Pass Across All Maps (Except Egypt & Death River)
- **ALL campaign maps EXCEPT Egypt 30s Speedrun and Death River need a dedicated redo/polish pass** using this new locked structure & difficulty progression plan:
  - **3–4 focused obstacle types per level** (2–3 brand-new debut toys + 1–2 returning favorites, spaced cleanly for Young → Adult → Old difficulty progression — zero kitchen-sink clutter).
  - **Unique 3D path silhouette** per world (no two maps sharing the same ramp/switchback layout).
  - **Thick glowing Boundary Light-Beams + verified entire-body OOB ground death** + **restored themed Biters** + **1 rare hard `+1 Life`** per map.
  - Remaining Old worlds (**Mount Olympus**, **Mars Olympus Mons**, **Volcano Caldera**, **Cosmic Valhalla**, **Mustard Heaven**) plus alignment passes on earlier maps will all follow this structure.

---

## Previous Status Update (Dec 28 — 3D World Rebuild, Inside the Internet & Next Priorities)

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
