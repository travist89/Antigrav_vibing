# Audio Plan & Recording List — Broken Leg Sisyphus

> **Status:** All legacy audio (`SfxManager`, synth `.wav`s, `desert_wind_loop.wav`, and old headset voice clips) has been **completely removed** for a clean slate.  
> *(Note: the old `desert_wind_loop.wav` background loop was the main source of the constant fan-like noise in previous builds!)*

---

## How to Record (Windows Sound Recorder — Keep It Simple!)
1. Open **Sound Recorder** in Windows (`Win` → type `Sound Recorder`).
2. Record **one short clip per sound** (or say a few takes in a row and clap between them so they're easy to slice).
3. Save/drop your recordings into a folder using the **suggested filename** below (`.m4a` from Sound Recorder is totally fine — we can batch-trim, denoise, and convert them to `.wav` in Blender/Python later!).
4. **Target lengths:**
   - **One-shots (grunts, bites, thuds, clicks):** `0.2 – 0.6s`
   - **Reactions (tumbles, yells, deaths):** `0.5 – 1.5s`
   - **Loops (dragging, wind, rain, water, river):** `3 – 6s` (steady continuous sound)
5. **Tip for cleaner audio:** Move the mic slightly off to the side of your mouth (cuts breath pops) and record in a quiet moment.

---

## 1. Dragging Sounds *(Core Game Feel!)*
Since dragging yourself and the giant third leg uphill is the whole game, these are **Priority #1**.

| Filename | What to Record / Make | Length | Used For |
| :--- | :--- | :---: | :--- |
| `drag_stone` | Rub something heavy/gritty across concrete, tile, or sandpaper | 3–5s loop | Dragging 3rd leg on **Egypt, SF asphalt, Great Wall, Olympus** |
| `drag_dirt_grass` | Slide a boot or cardboard box over carpet/grass/dirt | 3–5s loop | Dragging on **Grassy Knoll, Beanstalk, Mars dust** |
| `drag_snow_ice` | Crunch salt/rice in a bag or scrape a plastic lid on ice | 3–5s loop | Dragging on **Snowy Mountain** |
| `drag_metal` | Scrape a pan lid or mug lightly across a smooth metal surface | 3–5s loop | Dragging on **Tokyo Escalator** |
| `drag_heavy_thud` | Drop a pillow/shoe on floor or pat couch arm firmly | 0.3s | Giant 3rd leg slamming/landing on ground |
| `drag_scrape_short` | Quick gritty scrape | 0.25s | Ledge-hook / stone-bite grabbing terrain |

---

## 2. Player Voice & Actions (You + Squad!)
Record 2–3 fun variations of each so it never sounds robotic.

| Filename | What to Say / Make | Length | Used For |
| :--- | :--- | :---: | :--- |
| `voice_grunt_1..3` | Short punchy *"Hup!"*, *"Hngh!"*, *"Unf!"* | 0.2–0.3s | Heaving, pole-vaulting, lifting the 3rd leg |
| `voice_roll` | Quick *"Whoop!"* or breathy spin whoosh | 0.3s | **`Q` / `E` sideways barrel-roll** |
| `voice_jump` | Short *"Hop!"* / *"Ha!"* | 0.25s | Young **Charged Leap** / jump |
| `voice_pain_bite` | Quick *"Ow!"* / *"Hey!"* / *"Yowch!"* | 0.3s | Getting latched/bitten by a hazard |
| `voice_tumble_1..2` | Dramatic *"Whoa-oa-oa!"* or *"Oof!"* | 0.6–1.2s | Tumbling back down the hill |
| `voice_death` | Funny over-the-top *"AAAHH!"* or cartoon splat yell | 0.8–1.2s | Off-path death explosion / falling in Duat |
| `voice_summit` | *"YES!"* / *"WOOHOO!"* | 0.8–1.5s | Reaching any level summit |
| `sfx_splat_pop` | Wet mouth pop / slap thigh / pop a cheek | 0.4s | Death explosion & blood puddle burst |
| `sfx_chariot_dock` | Solid wooden/metal clunk (tap table + keys) | 0.4s | Docking 3rd leg into **Golden War Chariot** (`[F]`) |
| `sfx_chariot_roll` | Rolling toy wheels or rattling plastic cup | 3–5s loop | Driving the Chariot uphill |
| `sfx_chariot_ram` | Loud *"VROOM"* / desk slam + whoosh | 0.6s | Chariot **Turbo Surge** / `[E]` **Battering Ram** |
| `sfx_chariot_spill` | Clatter of keys/utensils + *"oops"* thud | 0.5s | Chariot tipping over & spilling out |

---

## 3. NPCs, Monsters & Hazards *(And Everything They Do)*

### A. Egypt Pyramid Biting Hazards (`scenes/obstacles/hazards/`)
| NPC / Hazard | Sounds Needed | Suggested Recordings |
| :--- | :--- | :--- |
| **Tiny Crab** | Scuttle, pinch snap | Tap fingernails fast on desk (`crab_scuttle`); click two spoons/snaps (`crab_pinch`) |
| **Shrimp** | Flop/flick, tiny bite | Wet lip flick (`shrimp_flick`); tiny *"nip!"* snap (`shrimp_bite`) |
| **Little Mouth** | Chomp, chewing | Loud teeth clack / mouth *"CHOMP-CHOMP"* (`mouth_chomp`) |
| **Scary Face** | Jump-scare hiss/shriek | Sudden *"BOO!"* or spooky whisper hiss (`scary_hiss`) |
| **Mummy Face** | Groan, bandage rip | Low *"Uuurgh..."* (`mummy_groan`); rip a sheet of paper (`bandage_rip`) |
| **Pyramid Ghost** | Wail, float hum | Classic spooky *"Oooooh~"* (`ghost_wail`) |
| **Unwrapped Mummy** | Shamble step, latch groan | Drag foot + low zombie sigh (`mummy_latch`) |

### B. Egypt Patrol NPCs & Rolling Boulders (`scenes/obstacles/`)
| NPC / Obstacle | Sounds Needed | Suggested Recordings |
| :--- | :--- | :--- |
| **Scarab NPC** | Bug buzz / skitter | Low *"bzzzz"* + fast finger taps (`scarab_buzz`) |
| **Anubis Guardian** | Heavy stomp, warning bark/roar | Deep chest *"HMPH!"* / stern *"NO!"* (`anubis_bark`) |
| **Mummy Patrol** | Slow moan | Short zombie *"Mmmmrrh"* (`mummy_patrol`) |
| **Rolling Boulder** | Heavy rumble, impact smash | Shake a pebble/jar or low *"rrrRRRUMBLE"* (`boulder_roll`); punch pillow (`boulder_hit`) |
| **Slip Zone** | Cartoon slip whoosh | Fast whistle up/down *"WHEEP!"* (`slip_slide`) |
| **Wobbly Bridge** | Wood creak | Creak a chair or groan low like wood (`bridge_creak`) |

### C. Custom Level Monsters & Dynamic Obstacles (`scenes/levels/`)
| Element | Sounds Needed | Suggested Recordings |
| :--- | :--- | :--- |
| **Themed Biter** (all 10 levels) | Latch bite + **3rd-leg smash kill!** | Sharp *"CHOMP!"* (`biter_latch`); juicy slap/crunch (`biter_smash`) |
| **Themed Patrol** | Bump/knockback | Goofy hollow *"BONK!"* (`patrol_bonk`) |
| **Geyser** (uphill +25m Sky-Vault!) | Rumble warning + huge blast | Blow hard into palm *"WHOOOSSH!"* (`geyser_blast`) |
| **Sweeper** (Big Yeetus Vault!) | Swish + metal bat hit | Swing ruler/shirt (`sweeper_whoosh`); *"DING/THWACK!"* (`sweeper_yeet`) |
| **Wind Zone** | Gusty whoosh | Gentle steady blow across mic (`wind_gust`) |
| **Twister / Tornado** | Swirling vortex | Swirl air / *"whoo-whoo-whoo"* loop (`twister_loop`) |

### D. Pickups, Terrain Toys & 34 Checkpoint Personas
| Element | Sounds Needed | Suggested Recordings |
| :--- | :--- | :--- |
| **ED Pill** (Size-Up) | Gulp + power-up swell | *"Gulp!"* + ascending *"DING!"* (`pickup_ed_pill`) |
| **Wank It** (Size-Down) | Comedic swoosh / shrink | Fast downward slide whistle / *"pew!"* (`pickup_wank_it`) |
| **Breakable Cracked Wall** | Crack + shatter smash | Snap a dry twig/cracker + clap (`wall_shatter`) |
| **Checkpoint Persona (34 greeters)** | Friendly greet chime + card pop | Nice chime/glass clink (`persona_chime`); paper flick (`card_pop`) |

---

## 4. Death River / Duat Afterlife (`scenes/afterlife/`)
| Element | Sounds Needed | Suggested Recordings |
| :--- | :--- | :--- |
| **Duat River & Lagoon** | Dark lapping water loop | Swish water gently in a bowl (`duat_water_loop`) |
| **Osiris Boat & Steering Wheel** | Wooden creak, splash oar | Creaky wood (`boat_creak`); soft water pat (`boat_sail`) |
| **River Creatures** (crocs, serpents, skull-fish, mummy hands) | Jaw snap, splash, frenzy | Clap hands flat like jaws (`croc_snap`); splash water (`river_splash`) |
| **Water Swarm Rip-Apart** | Underwater bubbles + chaos | Blow bubbles in water with straw (`underwater_bubbles`) |
| **3 RNG Egyptian Portals** | Hum + teleport burst | Deep *"HUUUMMM"* (`portal_hum`); dramatic *"WHOOSH-DING!"* (`portal_enter`) |

---

## 5. Weather & Level Ambience (`scenes/ui/debug_menu.gd` + `scenes/levels/`)
Keep these **very quiet and gentle** when mixed so they never sound like loud headset static!

| Filename | What to Record / Make | Length | Used For |
| :--- | :--- | :---: | :--- |
| `amb_wind_desert` | Soft breeze across mouth/hand (low volume!) | 4–6s loop | **Egypt, Mars, Sandstorm** weather |
| `amb_blizzard` | Hollow winter wind *"whooo"* | 4–6s loop | **Snowy Mountain** |
| `amb_rain_storm` | Gentle pattering on paper/shower + distant low boom | 4–6s loop + 1s boom | **Desert Storm + Lightning, Tokyo** |
| `amb_volcano_rumble` | Soft crackle (crinkle cellophane) + low hum | 4–6s loop | **Volcano Caldera, Cursed Embers** weather |
| `amb_nature_breeze` | Light airy hum / birds / rustling leaves | 4–6s loop | **Grassy Knoll, Giant Beanstalk, Great Wall** |
| `amb_city_night` | Quiet muffled room/traffic hum | 4–6s loop | **San Francisco, Tokyo Escalator** |
| `amb_cosmic_hum` | Soft glowing *"oooommm"* synth/voice hum | 4–6s loop | **Mount Olympus, Valhalla, Underworld Mist** |

---

## 6. UI Sounds
| Filename | What to Record / Make | Length | Used For |
| :--- | :--- | :---: | :--- |
| `ui_click` | Soft mouse/finger snap or tap | 0.1s | Menu tabs & buttons (`ESC` / `P`) |
| `ui_menu_open` | Gentle pop / soft clap | 0.15s | Opening/closing `ESC` menu |
| `ui_level_switch` | Crisp chime or bell tap on a mug | 0.4s | Switching levels (`PgUp` / `PgDn`) |

---

## Recommended Recording Order (Start Small!)
If you just want to knock out the highest-impact batch first in ~10 minutes:
1. **Batch 1 — Core Feel (10 clips):** `drag_stone`, `drag_dirt_grass`, `drag_heavy_thud`, `voice_grunt_1..3`, `voice_tumble_1`, `voice_death`, `sfx_splat_pop`, `sfx_chariot_dock`.
2. **Batch 2 — Monsters & Obstacles (10 clips):** `biter_latch`, `biter_smash`, `patrol_bonk`, `boulder_roll`, `geyser_blast`, `sweeper_yeet`, `wall_shatter`, `pickup_ed_pill`, `pickup_wank_it`, `slip_slide`.
3. **Batch 3 — Afterlife, Weather & UI (8 clips):** `duat_water_loop`, `croc_snap`, `underwater_bubbles`, `portal_enter`, `amb_wind_desert`, `amb_blizzard`, `ui_click`, `persona_chime`.

Once your recordings are ready, drop them into a folder (we'll pick a clean `assets/audio/` layout when we rebuild `SfxManager`), and we'll wire them cleanly with proper audio buses (`Master`, `SFX`, `Ambience`, `Voice`, `UI`) and volume sliders!
