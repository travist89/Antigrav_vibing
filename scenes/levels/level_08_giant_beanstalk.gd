extends "res://scenes/levels/sculpted_level_base.gd"

## Pilot Map 1: Level 1 — Jack's Skyward Beanstalk (Full Continuous 3D Mountain Engine)
## ONE seamless 380m x 554m continuous emerald mountain massif (build_full_mountain)
## descending into the low-altitude mist sea, blanketed with 2,000+ 3-Tier LOD grounded
## living-world props (GPU-instanced trees/ferns/boulders, smoking storybook cottages
## with deep foundations, grazing wildlife, spinning wooden windmill, 2 cascading
## waterfalls, sky flocks, sunlit valley farmlands, colossal secondary beanstalks &
## floating sky-island castles), 2 crisp sheer rock cliffs (14m open-sky Leaf Elevator
## & 12m Young Climbable Vine-Wall), twin Sky Gorges + Crumbling Leaf Chasm, EXACTLY 1
## rare hard +1 LIFE optional spire gauntlet, all 5 Young melee weapons, and the Gothic
## Cloud Castle!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const YoungMeleePickupScript := preload("res://scenes/levels/young_melee_pickup.gd")
const ThemedLevelMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")

const THEME_ID := "beanstalk"


static func get_level_info() -> Dictionary:
	return {
		"id": "giant_beanstalk",
		"name": "8. Jack's Skyward Beanstalk",
		"subtitle": "Magic Vine to the Clouds — Continuous emerald mountain, sky gorges & cloud castles!",
		"mascot_name": "Sir Goosey",
		"length_m": 440,
		"height_m": 108,
	}


func _build_level() -> void:
	total_length = 440.0
	total_height = 108.0
	ground_friction = 0.91
	enable_off_path_death = true
	fall_below_path_margin = 16.0
	off_path_death_reason = "TUMBLED OFF THE GIANT BEANSTALK!"
	set_abyss_floor_y(-28.0)

	var terrain_cfg := _make_beanstalk_terrain_cfg()
	var terrain_mat := make_terrain_shader_mat(terrain_cfg)
	terrain_cfg["material"] = terrain_mat

	# =========================================================================
	# 0. FULL CONTINUOUS 3D MOUNTAIN HEIGHTFIELD (260m x 520m Emerald Massif)
	#    Built FIRST so _mountain_data is active for Start/Checkpoints/Summit
	#    and O(1) exact ground snapping (mountain.eval_y) across the whole map!
	# =========================================================================
	var path_chains: Array = [
		# Act 1 — Safe Meadow Vine Trail (y: 0m -> 16m)
		{
			"width": 12.8,
			"waypoints": [
				Vector3(0.0, 0.0, -6.0),
				Vector3(-4.0, 3.2, -22.0),
				Vector3(-12.0, 7.6, -38.0),
				Vector3(-18.5, 12.4, -54.0),
				Vector3(-18.0, 16.0, -68.0),
			],
		},
		# Act 2a — Approach to 14m Sheer Vine Cliff (y: 16m -> 22m)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(-18.0, 16.0, -76.0),
				Vector3(-14.5, 19.2, -91.5),
				Vector3(-10.0, 22.0, -104.0),
			],
		},
		# Act 2b — Canopy Ridge from 14m Cliff Top to Checkpoint 2 (y: 36m -> 38m)
		{
			"width": 13.2,
			"waypoints": [
				Vector3(-10.0, 36.0, -118.0),
				Vector3(-6.0, 38.0, -136.0),
			],
		},
		# Act 3a — Right Switchback to Sky Gorge 1 (y: 38m -> 46m)
		{
			"width": 12.4,
			"waypoints": [
				Vector3(-6.0, 38.0, -148.0),
				Vector3(8.0, 41.2, -158.0),
				Vector3(22.0, 44.5, -166.0),
				Vector3(28.0, 46.0, -174.0),
			],
		},
		# Act 3b — Cloud-Line Turn from 12m Vine Cliff Top to Checkpoint 3 (y: 58.5m -> 64m)
		{
			"width": 12.8,
			"waypoints": [
				Vector3(28.0, 58.5, -210.0),
				Vector3(23.0, 61.5, -220.5),
				Vector3(18.0, 64.0, -230.0),
			],
		},
		# Act 4a — Amphitheater Climb from Sky Gorge 2 to Spring Terrace (y: 65m -> 74m)
		{
			"width": 15.5,
			"waypoints": [
				Vector3(18.0, 65.0, -264.0),
				Vector3(11.5, 69.5, -280.0),
				Vector3(4.0, 74.0, -296.0),
			],
		},
		# Act 4b — Castle-Gate Terrace Ramp to Crumble Sprint (y: 83m -> 86.5m)
		{
			"width": 13.0,
			"waypoints": [
				Vector3(4.0, 83.0, -315.0),
				Vector3(4.0, 86.5, -325.0),
			],
		},
		# Act 4c — Grand Final Drawbridge Ascent to Cloud Castle Summit (y: 90m -> 108m)
		{
			"width": 14.2,
			"waypoints": [
				Vector3(4.0, 90.0, -382.0),
				Vector3(4.0, 99.0, -403.0),
				Vector3(4.0, 108.0, -424.0),
			],
		},
	]

	var secret_spire_center := Vector3(-28.8, 76.8, -296.0)
	var summit_pos := Vector3(4.0, 108.0, -432.0)

	var plateaus: Array = [
		# Start Plaza
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0},
		# Checkpoint 1
		{"pos": Vector3(-18.0, 16.0, -72.0), "rx": 10.5, "rz": 9.5},
		# Act 2 14m Cliff Waiting Deck & Top Deck
		{"pos": Vector3(-10.0, 22.0, -106.5), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		{"pos": Vector3(-10.0, 36.0, -117.5), "rx": 9.5, "rz": 6.5, "cliff_transition": 0.22},
		# Checkpoint 2 Canopy Overlook
		{"pos": Vector3(-6.0, 38.0, -142.0), "rx": 11.0, "rz": 9.5},
		# Sky Gorge 1 Launch & Landing / 12m Vine Cliff Waiting Deck
		{"pos": Vector3(28.0, 46.0, -174.0), "rx": 7.5, "rz": 4.8, "cliff_transition": 0.22},
		{"pos": Vector3(28.0, 46.5, -198.5), "rx": 8.5, "rz": 5.0, "cliff_transition": 0.22},
		# Act 3 12m Vine Cliff Top Deck
		{"pos": Vector3(28.0, 58.5, -209.0), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		# Checkpoint 3 Cloud Line
		{"pos": Vector3(18.0, 64.0, -234.0), "rx": 10.5, "rz": 9.5},
		# Sky Gorge 2 Landing / Act 4 Amphitheater Entrance
		{"pos": Vector3(18.0, 65.0, -264.0), "rx": 8.5, "rz": 5.5, "cliff_transition": 0.22},
		# Act 4 Spring Launch Terrace
		{"pos": Vector3(4.0, 74.0, -296.0), "rx": 9.5, "rz": 6.5, "cliff_transition": 0.22},
		# Optional Rare +1 Life High Rock Spire (off Act 4 Amphitheater)
		{"pos": secret_spire_center, "rx": 6.0, "rz": 5.8, "cliff_transition": 0.24},
		# Act 4 Castle-Gate Top Deck
		{"pos": Vector3(4.0, 83.0, -311.5), "rx": 9.0, "rz": 6.0, "cliff_transition": 0.22},
		# Act 4 Crumble Sprint Launch Rim & Mid-Bridge Ledge before Roller Chasm
		{"pos": Vector3(4.0, 86.5, -326.0), "rx": 7.2, "rz": 4.0, "cliff_transition": 0.22},
		{"pos": Vector3(4.0, 88.8, -348.0), "rx": 7.8, "rz": 4.2, "cliff_transition": 0.22},
		# Checkpoint 4 Drawbridge Plaza (landing rim of the Mossy Log Roller Chasm)
		{"pos": Vector3(4.0, 90.0, -375.5), "rx": 11.0, "rz": 9.0, "cliff_transition": 0.22},
		# Cloud Castle Summit Plaza
		{"pos": summit_pos, "rx": 14.5, "rz": 13.5},
	]

	var chasms: Array = [
		# Sky Gorge 1 (between z = -178.8 and z = -193.5 at x = 28.0)
		{"center": Vector3(28.0, 46.0, -186.0), "rx": 16.0, "rz": 7.4, "depth": 38.0},
		# Sky Gorge 2 (between z = -243.5 and z = -258.5 at x = 18.0)
		{"center": Vector3(18.0, 64.0, -251.0), "rx": 16.0, "rz": 7.2, "depth": 42.0},
		# Crumbling Leaf Chasm (between z = -330.0 and z = -343.8 at x = 4.0)
		{"center": Vector3(4.0, 86.5, -337.2), "rx": 15.0, "rz": 7.0, "depth": 40.0},
		# Mossy Log Roller Chasm (between z = -352.2 and z = -366.5 at x = 4.0 — spinning roller spans directly over this pit!)
		{"center": Vector3(4.0, 89.2, -359.4), "rx": 15.0, "rz": 6.8, "depth": 42.0},
		# Optional 1-Up Spire Chasm (between Act 4 Terrace x = -5.5 and Spire x = -22.8)
		{"center": Vector3(-14.4, 74.0, -296.0), "rx": 7.2, "rz": 7.5, "depth": 34.0},
	]

	var mountain_cfg := terrain_cfg.duplicate()
	mountain_cfg["name"] = "GiantBeanstalkMountain"
	mountain_cfg["bounds_min"] = Vector2(-190.0, -510.0)
	mountain_cfg["bounds_max"] = Vector2(190.0, 44.0)
	mountain_cfg["grid_x"] = 152
	mountain_cfg["grid_z"] = 236
	mountain_cfg["mist_base_y"] = -34.0
	mountain_cfg["seed"] = 8081
	mountain_cfg["ridge_amp"] = 24.0
	mountain_cfg["path_blend_width"] = 16.0
	mountain_cfg["accent_color"] = Color(0.28, 0.62, 0.26)
	var mountain := build_full_mountain(path_chains, plateaus, chasms, mountain_cfg)

	# =========================================================================
	# 1. START VISTA PLAZA (0, 0, 0) — Clean sightline up to Cloud Castle!
	# =========================================================================
	var start_cfg := terrain_cfg.duplicate()
	start_cfg["pad_color"] = Color(0.26, 0.54, 0.23)
	start_cfg["opening_sign"] = "MAGIC BEANS PLANTED!\nDRAG THAT LEG TO THE CLOUDS!"
	build_start_plaza(start_cfg)

	# =========================================================================
	# 2. ACT 1 — SAFE MEADOW VINE TRAIL (y: 0m -> 16m)
	# =========================================================================
	# Weapon 1: Slap Stick right before the introductory Giant Hornet pocket
	_spawn_melee_weapon(_ground_pos(mountain, -3.8, -21.5), "slap_stick")

	# Small Giant Hornet pocket (2 scouts along the wide Act 1 trail)
	_spawn_giant_hornet(0, _ground_pos(mountain, -9.5, -33.0), 3.4, 1)
	_spawn_giant_hornet(1, _ground_pos(mountain, -14.2, -42.0), 3.8, 2)

	# Introductory Pinball Dewdrop Bumpers (lateral ricochet fun, zero sky-launcher spam!)
	for b_spec in [
		{"x": -15.8, "z": -48.0, "r": 1.25, "spd": 13.0, "name": "DewdropBumper_1"},
		{"x": -21.0, "z": -53.5, "r": 1.25, "spd": 13.5, "name": "DewdropBumper_2"},
		{"x": -15.2, "z": -58.5, "r": 1.25, "spd": 13.0, "name": "DewdropBumper_3"},
	]:
		var b_pos := _ground_pos(mountain, float(b_spec["x"]), float(b_spec["z"]))
		var bumper := AdvancedObstacleKit.spawn_pinball_bumper(
			_hazards_root,
			b_pos,
			float(b_spec["r"]),
			float(b_spec["spd"]),
			THEME_ID,
			{"name": str(b_spec["name"]), "callout": "DEWDROP BOING!"}
		)
		register_moving_platform(bumper)

	# Checkpoint 1 Breather Plaza (y = 16m)
	add_checkpoint_plaza(1, "20% — MAGIC BEAN SPROUT", Vector3(-18.0, 16.0, -72.0), {
		"radius_x": 10.5,
		"radius_z": 9.5,
		"progress": 0.20,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Goosey",
		"mascot_accent": Color(1.0, 0.82, 0.20),
		"mascot_quote": "HONK HONK! UP THE VINE WE GO — THE GIANT'S TREASURE AWAITS!",
		"cheer_quotes": [
			"HONK HONK! UP THE VINE WE GO — THE GIANT'S TREASURE AWAITS!",
			"HOIST THAT THIRD LEG HIGHER THAN A MAGIC SPROUT!",
			"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
		],
		"sign_text": "TRADED A COW FOR MAGIC BEANS.\nGOT A 108-METER MOUNTAIN CLIMB!",
	})

	# Weapon 2: Thorny Vine Staff on Checkpoint 1 edge
	_spawn_melee_weapon(_ground_pos(mountain, -12.2, -73.0), "vine_staff")

	# =========================================================================
	# 3. ACT 2 — VERTICAL DRAMA: 14m SHEER VINE CLIFF + OPEN-SKY LEAF ELEVATOR
	#    (y: 16m -> 38m, rising to Checkpoint 2 Canopy Overlook Plaza)
	# =========================================================================
	# 14m Crisp Sheer Sculpted Rock/Vine Cliff embedded cleanly into the mountain
	var cliff1_cfg := terrain_cfg.duplicate()
	cliff1_cfg["name"] = "Act2_14mSheerVineCliff"
	cliff1_cfg["seed"] = 8211
	cliff1_cfg["lower_terrace_depth"] = 8.0
	cliff1_cfg["buttress_width"] = 8.5
	build_sheer_cliff(
		Vector3(-10.0, 22.0, -111.0),
		Vector3(-10.0, 36.0, -112.2),
		16.0,
		10.5,
		terrain_mat,
		cliff1_cfg
	)

	# Flush mossy boarding lip at cliff top (front edge at z = -111.0 -> 0.6m clear of elevator deck;
	# top at 36.06m avoids coplanar Z-fighting with the 36.0m upper terrace!)
	var lip_mat := make_mat(Color(0.24, 0.56, 0.22), 0.84, 0.02)
	add_box(_course_root, Vector3(-10.0, 35.91, -111.7), Vector3(6.8, 0.30, 1.4), lip_mat, Vector3.ZERO, true)

	# Giant Leaf Vertical Elevator:
	# - 100% open sky above deck (ZERO top bar!)
	# - 0.6m clearance from cliff face (cliff front z = -111.0 -> deck back z = -110.4 -> center z = -107.9)
	# - Zero sub-ground clipping: lowest collider/mesh sits strictly ON TOP of lower terrace (+0.04m)
	#   and rises cleanly to flush +0.04m at the upper terrace!
	var lower_terrace_y := 22.0
	var upper_terrace_y := 36.0
	var elev_size := Vector3(5.6, 0.55, 5.0)
	var elev_origin_y := lower_terrace_y + elev_size.y * 0.5 + 0.04
	var elev_travel_h := upper_terrace_y - lower_terrace_y
	var elev_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, elev_size, Color(0.98, 0.86, 0.28))
	var leaf_elevator := MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(-10.0, elev_origin_y, -107.9),
		elev_travel_h,
		elev_size,
		elev_vis,
		{
			"name": "GiantLeafElevator",
			"speed": 2.9,
			"pause_sec": 1.15,
			"phase": 0.0,
		}
	)
	register_moving_platform(leaf_elevator)
	spawn_sign(_course_root, _ground_pos(mountain, -15.5, -106.5), "STEP ON THE GIANT LEAF!\nEXPRESS LIFT TO THE CANOPY!", 22.0)

	# Checkpoint 2 Canopy Overlook Plaza (y = 38m — looks back down over the living valley!)
	add_checkpoint_plaza(2, "40% — CANOPY OVERLOOK", Vector3(-6.0, 38.0, -142.0), {
		"radius_x": 11.0,
		"radius_z": 9.5,
		"progress": 0.40,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Goosey",
		"mascot_accent": Color(1.0, 0.82, 0.20),
		"mascot_quote": "GOLDEN EFFORT! TURN AROUND — LOOK AT THE VILLAGE BELOW!",
		"cheer_quotes": [
			"GOLDEN EFFORT! TURN AROUND — LOOK AT THE VILLAGE BELOW!",
			"THE WHOLE EMERALD MOUNTAIN SPREADS OUT BENEATH YOUR BOOTS!",
			"LEAF NOTHING BEHIND — EXCEPT GRAVITY!",
		],
		"sign_text": "DON'T LOOK DOWN AT THE FARM!\nYOU'RE ALREADY ABOVE THE BIRDS!",
	})

	# =========================================================================
	# 4. ACT 3 — SWITCHBACK, SKY GORGE 1, 12m VINE WALL & SKY GORGE 2
	#    (y: 38m -> 64m -> Sky Gorge 2)
	# =========================================================================
	# Weapon 3: Toy Katana on the switchback before the Hornet scout
	_spawn_melee_weapon(_ground_pos(mountain, 6.2, -157.2), "toy_katana")
	_spawn_giant_hornet(2, _ground_pos(mountain, 18.5, -164.0), 3.6, 2)

	# 2 Opposite-Phase Leaf Shuttles (5.4 x 0.55 x 4.8) across Sky Gorge 1 (gaps <= 2.1m!)
	var shuttle_size := Vector3(5.4, 0.55, 4.8)
	var shuttle1 := MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(28.0, 46.1, -183.0),
		4.2,
		shuttle_size,
		PlatformThemeFactory.make_deck_visual(THEME_ID, shuttle_size, Color(0.56, 0.96, 0.34)),
		{"name": "SkyGorge1_LeafShuttle_A", "speed": 2.6, "pause_sec": 0.55, "phase": 0.0}
	)
	var shuttle2 := MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(28.0, 46.3, -189.0),
		4.2,
		shuttle_size,
		PlatformThemeFactory.make_deck_visual(THEME_ID, shuttle_size, Color(0.56, 0.96, 0.34)),
		{"name": "SkyGorge1_LeafShuttle_B", "speed": 2.6, "pause_sec": 0.55, "phase": 3.2}
	)
	register_moving_platform(shuttle1)
	register_moving_platform(shuttle2)

	# 12m Crisp Sheer Vine-Climb Cliff (y: 46.5 -> 58.5) + Young Climbable Vine-Wall!
	var cliff2_cfg := terrain_cfg.duplicate()
	cliff2_cfg["name"] = "Act3_12mSheerVineClimbCliff"
	cliff2_cfg["seed"] = 8321
	cliff2_cfg["lower_terrace_depth"] = 7.0
	cliff2_cfg["buttress_width"] = 8.0
	build_sheer_cliff(
		Vector3(28.0, 46.5, -203.0),
		Vector3(28.0, 58.5, -204.2),
		16.0,
		9.0,
		terrain_mat,
		cliff2_cfg
	)

	# Pull Young Vine-Climb Wall cleanly forward to z = -201.35 (+0.70m proud of the Gaussian-smoothed
	# cliff toe) and start its bottom at lower_terrace_y + 0.35m (46.85m) so ZERO terrain clips into the vines!
	var vine_lower_y := 46.5
	var vine_upper_y := 58.5
	var vine_bot_y := vine_lower_y + 0.35
	var vine_top_y := vine_upper_y + 0.40
	var vine_height := vine_top_y - vine_bot_y
	var vine_center_y := (vine_bot_y + vine_top_y) * 0.5
	var vine_climb_wall := AdvancedObstacleKit.spawn_young_climb_wall(
		_hazards_root,
		Vector3(28.0, vine_center_y, -201.35),
		7.2,
		vine_height,
		Vector3(0.0, 0.0, 1.0),
		THEME_ID,
		{"name": "Act3_YoungVineClimbWall"}
	)
	register_moving_platform(vine_climb_wall)
	# Crisp solid timber/stone boarding deck flush at the foot of the vine wall (top = 46.80m)
	# bridging cleanly from the lower terrace right up to the vine lattice!
	var board_timber_mat := make_mat(Color(0.42, 0.28, 0.16), 0.78, 0.05)
	var board_stone_mat := make_mat(Color(0.40, 0.44, 0.38), 0.86, 0.04)
	add_box(_course_root, Vector3(28.0, vine_lower_y + 0.0, -200.90), Vector3(7.8, 0.60, 2.6), board_timber_mat, Vector3.ZERO, true)
	add_box(_course_root, Vector3(28.0, vine_lower_y - 0.10, -199.35), Vector3(7.4, 0.48, 0.7), board_stone_mat, Vector3.ZERO, true)
	# Mossy top step-off lip bridging from the top of the vine wall (z=-201.35) onto the upper terrace (z=-204.5)
	add_box(_course_root, Vector3(28.0, 58.39, -202.95), Vector3(7.6, 0.30, 3.2), lip_mat, Vector3.ZERO, true)
	spawn_sign(_course_root, _ground_pos(mountain, 22.8, -198.5), "HOLD [RMB] ON THE VINES\nTO CLIMB STRAIGHT UP!", 24.0)

	# Checkpoint 3 Cloud-Line Plaza (y = 64m)
	add_checkpoint_plaza(3, "60% — THE CLOUD LINE", Vector3(18.0, 64.0, -234.0), {
		"radius_x": 10.5,
		"radius_z": 9.5,
		"progress": 0.60,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Goosey",
		"mascot_accent": Color(1.0, 0.82, 0.20),
		"mascot_quote": "HONK-TASTIC! ABOVE THE CLOUD LINE — RIDE THE BUMBLEBEES NEXT!",
		"cheer_quotes": [
			"HONK-TASTIC! ABOVE THE CLOUD LINE — RIDE THE BUMBLEBEES NEXT!",
			"RUMOR HAS IT A SINGLE +1 LIFE SHINES ON A PERILOUS SPIRE IN THE AMPHITHEATER!",
			"CUMULUS CLARITY! NOTHING CAN STOP THIS GOOSE-BOOSTED CLIMB!",
		],
		"sign_text": "WELCOME TO FLUFFY ALTITUDE!\nBUMBLEBEE EXPRESS AHEAD!",
	})

	# Weapon 4: Oak Mallet on Checkpoint 3
	_spawn_melee_weapon(_ground_pos(mountain, 13.2, -234.5), "oak_mallet")

	# Twin Giant Bumblebee NPC Carriers across Sky Gorge 2 (gaps <= 2.2m!)
	var bee_size := Vector3(5.2, 0.55, 4.6)
	var bee1 := MovingPlatformKit.spawn_npc_carrier(
		_hazards_root,
		Vector3(18.0, 64.2, -248.0),
		4.0,
		bee_size,
		PlatformThemeFactory.make_npc_carrier_visual(THEME_ID, bee_size),
		{"name": "GiantBumblebee_A", "speed": 2.4, "pause_sec": 0.45, "bob_height": 0.22, "phase": 0.0}
	)
	var bee2 := MovingPlatformKit.spawn_npc_carrier(
		_hazards_root,
		Vector3(18.0, 64.6, -254.0),
		4.0,
		bee_size,
		PlatformThemeFactory.make_npc_carrier_visual(THEME_ID, bee_size),
		{"name": "GiantBumblebee_B", "speed": 2.4, "pause_sec": 0.45, "bob_height": 0.22, "phase": 3.0}
	)
	register_moving_platform(bee1)
	register_moving_platform(bee2)

	# =========================================================================
	# 5. ACT 4 — CLIMAX AMPHITHEATER, RARE +1 LIFE HIGH SPIRE GAUNTLET,
	#    FAIRY-SHROOM LAUNCH, CRUMBLE SPRINT, MOSSY LOG ROLLER & SUMMIT
	# =========================================================================
	# Weapon 5: Golden Frying Pan right at the Amphitheater entrance!
	_spawn_melee_weapon(_ground_pos(mountain, 15.2, -267.0), "frying_pan")

	# Amphitheater Climax Enemy Trio:
	# 1) Rhino Beetle Charger
	var climax_charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		_ground_pos(mountain, 9.5, -286.0, 0.05),
		THEME_ID,
		{"name": "Rhino Beetle Bull", "detect_radius": 13.0, "melee_hp": 2}
	)
	register_monster(climax_charger)

	# 2) Acorn Lobber perched on a grounded side boulder
	var boulder_mat := make_mat(Color(0.46, 0.44, 0.40), 0.88, 0.04)
	var lobber_boulder_pos := _ground_pos(mountain, 18.2, -282.5, 0.65)
	add_sculpted_rock(_props_root, lobber_boulder_pos, 2.3, boulder_mat, 14, Vector3(1.15, 0.85, 1.15))
	var climax_lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		lobber_boulder_pos + Vector3(0.0, 1.75, 0.0),
		THEME_ID,
		{"name": "Acorn Lobber", "detect_radius": 24.0, "throw_interval": 3.4, "melee_hp": 2}
	)
	register_monster(climax_lobber)

	# 3) Crow / Canopy Hawk Swooper circling overhead
	var climax_swooper := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(6.5, 81.5, -291.0),
		THEME_ID,
		{"name": "Cloud Crow Swooper", "orbit_radius": 6.5, "detect_radius": 18.0, "melee_hp": 1}
	)
	register_monster(climax_swooper)

	# --- THE ONE AND ONLY RARE +1 LIFE SECRET: High Rock Spire Mini-Gauntlet ---
	# Clearly visible from the Act 4 Amphitheater! Requires completing 3 narrow
	# crumbling leaf hops over a 34m carved sky-chasm AND dodging/defeating the
	# Rhino Beetle Charger guarding the spire!
	var gauntlet_leaf_size := Vector3(3.0, 0.45, 3.0)
	var gauntlet_hops: Array[Vector3] = [
		Vector3(-9.2, 74.7, -296.0),
		Vector3(-14.4, 75.5, -296.0),
		Vector3(-19.6, 76.3, -296.0),
	]
	for i in range(gauntlet_hops.size()):
		var c_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, gauntlet_leaf_size, Color(0.96, 0.56, 0.18))
		var c_tile := MovingPlatformKit.spawn_crumbling_tile(
			_hazards_root,
			gauntlet_hops[i],
			gauntlet_leaf_size,
			c_vis,
			{
				"name": "SecretSpire_CrumbleLeaf_%d" % i,
				"crumble_delay": 1.25,
				"reform_delay": 3.8,
			}
		)
		register_moving_platform(c_tile)

	var spire_guardian := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		secret_spire_center + Vector3(1.8, 0.05, 0.0),
		THEME_ID,
		{"name": "Spire Guardian Rhino", "detect_radius": 11.5, "melee_hp": 2}
	)
	register_monster(spire_guardian)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		secret_spire_center + Vector3(-2.6, 0.05, 0.0),
		_player_node,
		{
			"name": "OneUp_SkySpireGauntlet",
			"claim_reason": "SKY SPIRE GAUNTLET +1 LIFE!",
			"beacon_height": 30.0,
		}
	)
	register_one_up(rare_one_up)
	# Safe zone covers the gauntlet hops & spire deck; falling below y = 71.0 into the chasm still kills!
	add_safe_zone_box(AABB(Vector3(-36.5, 71.0, -304.0), Vector3(33.0, 14.0, 16.0)))

	# 9m Sheer Castle-Gate Terrace Cliff (y: 74m -> 83m) + Fairy-Shroom Spring-Pad
	var cliff3_cfg := terrain_cfg.duplicate()
	cliff3_cfg["name"] = "Act4_CastleGateTerraceCliff"
	cliff3_cfg["seed"] = 8421
	cliff3_cfg["lower_terrace_depth"] = 6.5
	cliff3_cfg["buttress_width"] = 8.0
	build_sheer_cliff(
		Vector3(4.0, 74.0, -304.0),
		Vector3(4.0, 83.0, -306.5),
		16.0,
		12.0,
		terrain_mat,
		cliff3_cfg
	)

	var spring_pos := Vector3(4.0, 74.15, -301.2)
	var shroom_vis := PlatformThemeFactory.make_spring_pad_visual(THEME_ID, 2.3)
	var fairy_spring := MovingPlatformKit.spawn_spring_pad(
		_hazards_root,
		spring_pos,
		2.3,
		Vector3(0.0, 17.8, -7.4),
		shroom_vis,
		{"name": "FairyShroomSpringPad", "callout": "FAIRY SHROOM LAUNCH!", "cooldown": 0.55}
	)
	# Stationary spring pad: disable sync_to_physics so Jolt never snaps SpringPadBody back to (0,0,0) on StartPad!
	var spring_body := fairy_spring.get_node_or_null("SpringPadBody") as AnimatableBody3D
	if spring_body != null:
		spring_body.sync_to_physics = false
		spring_body.position = spring_pos
		spring_body.global_position = spring_pos
	register_moving_platform(fairy_spring)
	spawn_sign(_course_root, _ground_pos(mountain, -1.8, -299.2), "STEP ON THE FAIRY SHROOM\nTO LEAP TO THE CASTLE GATE!", -20.0)

	# 3-Tile Crumbling Leaf Sprint across Crumbling Leaf Chasm (z: -331.2 to -341.6)
	var sprint_leaf_size := Vector3(4.4, 0.48, 3.6)
	var sprint_specs: Array[Vector3] = [
		Vector3(4.0, 86.9, -331.2),
		Vector3(2.4, 87.5, -336.4),
		Vector3(5.2, 88.2, -341.6),
	]
	for i in range(sprint_specs.size()):
		var tile := MovingPlatformKit.spawn_crumbling_tile(
			_hazards_root,
			sprint_specs[i],
			sprint_leaf_size,
			PlatformThemeFactory.make_deck_visual(THEME_ID, sprint_leaf_size, Color(0.95, 0.64, 0.22)),
			{"name": "Act4_CrumbleSprint_%d" % i, "crumble_delay": 1.50, "reform_delay": 3.5}
		)
		register_moving_platform(tile)

	# Mossy Log Roller spanning DIRECTLY over the carved 42m Mossy Log Roller Chasm (z: -352.0 to -366.8)!
	# Fall off the spinning log -> tumble straight into the thorny bramble pit below!
	var roller_r := 1.15
	var roller_len := 14.8
	var mossy_roller := MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(4.0, 88.15, -359.4),
		roller_r,
		roller_len,
		PlatformThemeFactory.make_roller_visual(THEME_ID, roller_r, roller_len),
		{"name": "Act4_MossyLogRoller", "spin_speed": 2.1, "push_speed": 5.8}
	)
	register_moving_platform(mossy_roller)
	spawn_sign(_course_root, _ground_pos(mountain, -1.2, -348.0), "SPINNING MOSSY LOG BRIDGE!\nDON'T ROLL INTO THE THORNS!", -18.0)

	# Checkpoint 4 Drawbridge Plaza (y = 90m)
	add_checkpoint_plaza(4, "85% — CASTLE DRAWBRIDGE", Vector3(4.0, 90.0, -375.5), {
		"radius_x": 11.0,
		"radius_z": 9.0,
		"progress": 0.85,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Goosey",
		"mascot_accent": Color(1.0, 0.82, 0.20),
		"mascot_quote": "ALMOST THERE, HERO! THE GOLDEN EGGS ARE POLISHED JUST FOR YOU!",
		"cheer_quotes": [
			"ALMOST THERE, HERO! THE GOLDEN EGGS ARE POLISHED JUST FOR YOU!",
			"HEAVE HO! THE GIANT'S DRAWBRIDGE IS WIDE OPEN!",
		],
		"sign_text": "THE CLOUD KINGDOM TOWERS ABOVE!\nONE FINAL MAGIC HEAVE!",
	})

	# Grand Cloud Castle Summit Plaza (y = 108m)
	build_summit_plaza(summit_pos, {
		"radius_x": 14.0,
		"radius_z": 12.5,
		"skirt_depth": 56.0,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"summit_accent": Color(0.98, 0.84, 0.28),
		"mascot_accent": Color(1.0, 0.82, 0.20),
		"mascot_name": "Sir Goosey",
		"summit_title": "CLOUD CASTLE SUMMIT",
		"summit_sign_text": "KING OF THE CLOUDS!\n108m GIANT BEANSTALK CONQUERED!",
		"summit_mascot_quote": "HONK HONK HOORAY! YOU OUT-CLIMBED THE GIANT AND WON THE GOLDEN CROWN!",
	})

	# =========================================================================
	# 6. CLOUD CASTLE SUMMIT GATEHOUSE, 300+ GROUNDED MOUNTAIN SCENERY & FX
	# =========================================================================
	_build_summit_cloud_castle_gate(summit_pos)
	_build_living_world_scenery(mountain, terrain_mat, chasms)
	_populate_level_ambiance()


func _ground_pos(mountain: RefCounted, x: float, z: float, y_offset: float = 0.0) -> Vector3:
	var gy := 0.0
	if mountain != null and mountain.has_method("eval_y"):
		gy = float(mountain.call("eval_y", x, z))
	return Vector3(x, gy + y_offset, z)


func _make_beanstalk_terrain_cfg() -> Dictionary:
	return {
		"roughness": 0.84,
		"metallic": 0.03,
		"terrain_pattern": 6,
		"terrain_detail_scale": 0.56,
		"terrain_bump": 1.15,
		"terrain_accent": Color(0.18, 0.42, 0.16),
		"guard_curb_height": 0.34,
		"path_color": Color(0.24, 0.56, 0.22),
		"path_stripe_color": Color(0.58, 0.86, 0.30),
		"shoulder_color": Color(0.36, 0.25, 0.14),
		"slope_color": Color(0.16, 0.44, 0.19),
		"cliff_color": Color(0.30, 0.38, 0.32),
		"strata_color": Color(0.46, 0.54, 0.42),
	}


func _spawn_melee_weapon(pos: Vector3, weapon_id: String) -> Node3D:
	var pickup := YoungMeleePickupScript.spawn_pickup(_props_root, pos, weapon_id, _player_node)
	register_terrain_toy(pickup)
	return pickup


func _spawn_giant_hornet(idx: int, pos: Vector3, patrol_r: float = 3.5, hp: int = 2) -> Node3D:
	var monster := ThemedLevelMonsterScript.new()
	monster.name = "GiantHornetMonster_%d" % idx
	_hazards_root.add_child(monster)
	var vis := _create_giant_hornet_visual(idx)
	monster.setup(self, vis, pos, {
		"behavior": ThemedLevelMonsterScript.MonsterBehavior.BITER,
		"name": "Giant Hornet",
		"patrol_radius": patrol_r,
		"move_speed": 3.4,
		"detect_radius": 7.5,
		"tug_force": 24.0,
		"melee_hp": hp,
	})
	register_monster(monster)
	return monster


func _create_giant_hornet_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "GiantHornet_%d" % idx
	var yellow := make_mat(Color(1.0, 0.82, 0.08), 0.35, 0.12)
	var black := make_mat(Color(0.08, 0.08, 0.10), 0.28, 0.25)
	var eye_red := make_mat(Color(1.0, 0.14, 0.10), 0.16, 0.10, Color(1.0, 0.10, 0.06), 1.9)
	var wing_mat := make_mat(Color(0.86, 0.95, 1.0), 0.14, 0.10, Color(0.75, 0.90, 1.0), 0.35, 0.45)

	add_sphere(root, Vector3(0.0, 0.62, -0.34), 0.30, yellow, Vector3(0.85, 0.82, 1.45))
	add_torus(root, Vector3(0.0, 0.62, -0.22), 0.25, 0.045, black, Vector3(90.0, 0.0, 0.0), "organic")
	add_torus(root, Vector3(0.0, 0.62, -0.46), 0.22, 0.045, black, Vector3(90.0, 0.0, 0.0), "organic")
	add_horn(root, Vector3(0.0, 0.60, -0.72), 0.075, 0.36, black, 0.22, Vector3(-102.0, 0.0, 0.0), "organic")
	add_sphere(root, Vector3(0.0, 0.68, 0.14), 0.24, black, Vector3(0.95, 0.90, 1.1))
	add_sphere(root, Vector3(0.0, 0.70, 0.44), 0.20, yellow, Vector3(1.05, 0.95, 0.92))
	add_sphere(root, Vector3(-0.14, 0.75, 0.56), 0.085, eye_red)
	add_sphere(root, Vector3(0.14, 0.75, 0.56), 0.085, eye_red)
	add_beveled_box(root, Vector3(-0.46, 0.92, 0.04), Vector3(0.76, 0.04, 0.32), wing_mat, Vector3(0.0, 18.0, 26.0), 0.015, "glass")
	add_beveled_box(root, Vector3(0.46, 0.92, 0.04), Vector3(0.76, 0.04, 0.32), wing_mat, Vector3(0.0, -18.0, -26.0), 0.015, "glass")
	return root


func _build_summit_cloud_castle_gate(summit_pos: Vector3) -> void:
	var castle := Node3D.new()
	castle.name = "CloudCastleSummitGate"
	castle.position = summit_pos
	_props_root.add_child(castle)

	var mat_cloud := make_mat(Color(0.95, 0.96, 1.0), 0.88, 0.02, Color(0.84, 0.78, 0.96), 0.18)
	var mat_stone := make_mat(Color(0.88, 0.86, 0.82), 0.72, 0.06)
	var mat_blue := make_mat(Color(0.24, 0.34, 0.72), 0.42, 0.22)
	var mat_gold := make_mat(Color(0.98, 0.82, 0.22), 0.24, 0.78, Color(0.98, 0.78, 0.18), 0.35)
	var mat_harp_string := make_mat(Color(1.0, 0.96, 0.65), 0.16, 0.2, Color(1.0, 0.90, 0.42), 1.8)

	var tower_x := 11.2
	var back_z := -14.5

	# Sculpted cumulus cloud cushions framing the summit fortress
	for c_spec in [
		[Vector3(-tower_x - 2.2, -1.6, -7.5), 5.6],
		[Vector3(tower_x + 2.2, -1.6, -7.5), 5.6],
		[Vector3(0.0, -2.4, back_z - 3.5), 7.6],
	]:
		var c_pos: Vector3 = c_spec[0] as Vector3
		var r: float = float(c_spec[1])
		add_sculpted_canopy(castle, c_pos, r, mat_cloud, 3, Vector3(1.35, 0.55, 1.25), "cloud")
		add_sculpted_canopy(castle, c_pos + Vector3(r * 0.55, 0.4, 0.4), r * 0.72, mat_cloud, 7, Vector3(1.25, 0.60, 1.15), "cloud")

	# Twin colossal Gothic Cloud-Giant Castle Turrets + Flanking Golden Harps
	for side: float in [-1.0, 1.0]:
		var tx := side * tower_x
		var t_bot := -6.0
		var t_top := 22.0
		add_beveled_box(castle, Vector3(tx, (t_bot + t_top) * 0.5, back_z), Vector3(5.8, t_top - t_bot, 5.8), mat_stone, Vector3.ZERO, 0.85, "stone")
		add_fluted_column(castle, Vector3(tx, (t_bot + t_top) * 0.5, back_z), 3.1, t_top - t_bot, mat_stone, 14, Vector3.ZERO, "stone")
		add_torus(castle, Vector3(tx, 11.0, back_z), 3.35, 0.30, mat_gold, Vector3.ZERO, "metal")
		add_torus(castle, Vector3(tx, 22.2, back_z), 3.45, 0.38, mat_gold, Vector3.ZERO, "metal")
		add_ornate_dome(castle, Vector3(tx, 22.3, back_z), 3.45, 2.4, mat_blue, 14, "roof")
		add_cylinder(castle, Vector3(tx, 27.6, back_z), 0.14, 3.55, 9.2, mat_blue)
		add_cylinder(castle, Vector3(tx, 33.2, back_z), 0.10, 0.12, 2.8, mat_gold)
		add_beveled_box(castle, Vector3(tx + 1.3 * side, 33.9, back_z), Vector3(2.6, 1.1, 0.14), mat_gold, Vector3.ZERO, 0.05, "metal")

		# Flanking Golden Harps on cloud-stone plinths
		var hx := side * (tower_x + 1.0)
		add_fluted_column(castle, Vector3(hx, -1.6, -7.8), 1.9, 3.6, mat_stone, 12, Vector3.ZERO, "stone")
		add_torus(castle, Vector3(hx, 0.35, -7.8), 1.8, 0.18, mat_gold, Vector3.ZERO, "metal")
		add_fluted_column(castle, Vector3(hx, 3.4, -7.8), 0.36, 6.8, mat_gold, 10, Vector3.ZERO, "metal")
		add_horn(castle, Vector3(hx, 6.4, -7.8), 0.32, 2.9, mat_gold, 0.42, Vector3(0.0, 0.0, side * 72.0), "metal")
		add_cylinder(castle, Vector3(hx - side * 1.1, 3.2, -7.8), 0.055, 0.055, 5.4, mat_harp_string)
		add_cylinder(castle, Vector3(hx - side * 1.65, 3.1, -7.8), 0.055, 0.055, 5.0, mat_harp_string)

	# Monumental Curved Gothic Gatehouse Archway & Central Crown Spire (visible from Start!)
	add_curved_arch(castle, Vector3(0.0, 12.0, back_z), tower_x * 2.0 - 1.4, 5.2, 2.4, 3.2, mat_stone, Vector3.ZERO, "stone")
	add_curved_arch(castle, Vector3(0.0, 12.7, back_z), tower_x * 2.0 - 0.8, 5.45, 0.48, 3.45, mat_gold, Vector3.ZERO, "metal")
	for m_idx in range(-5, 6):
		var mx := float(m_idx) * 2.05
		var my_m := 18.2 + (1.0 - absf(float(m_idx)) * 0.14) * 1.0
		add_beveled_box(castle, Vector3(mx, my_m, back_z), Vector3(1.15, 1.4, 2.7), mat_stone, Vector3.ZERO, 0.14, "stone")

	add_beveled_box(castle, Vector3(0.0, 22.8, back_z), Vector3(4.2, 8.4, 4.2), mat_stone, Vector3.ZERO, 0.55, "stone")
	add_torus(castle, Vector3(0.0, 27.0, back_z), 2.55, 0.30, mat_gold, Vector3.ZERO, "metal")
	add_cylinder(castle, Vector3(0.0, 30.6, back_z), 0.14, 2.75, 7.2, mat_blue)
	add_ornate_dome(castle, Vector3(0.0, 34.2, back_z), 1.10, 1.45, mat_gold, 10, "metal")


func _build_living_world_scenery(mountain: RefCounted, terrain_mat: Material, chasms: Array = []) -> void:
	# 1. 360-degree distant sculpted horizon mountain ring beyond the 380m x 554m massif
	build_mountain_ring(Vector3(0.0, 0.0, -220.0), 390.0, -36.0, 165.0, terrain_mat, 808)

	# 2. Blanket the ENTIRE Front-Facing Mountain Panorama with ~2,000+ 3-Tier LOD Grounded Items!
	#    - Tier 1 (5–45m): hero smoking storybook cottages, grazing wildlife, detailed trees
	#    - Tier 2 (45–115m): dense GPU-instanced trees, ferns/bushes, boulders, hillside cottages
	#    - Tier 3 (115–230m): far-slope conifer/vine forests, crags, distant hamlets & sky flocks
	if mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 8081,
			"mist_y": -34.0,
			"front_max_z": 22.0,
			"min_clearance": 5.2,
			"building_clearance": 9.5,
			"wildlife_clearance": 6.0,
			"near_tree_count": 125,
			"mid_tree_count": 460,
			"mid_bush_count": 320,
			"mid_rock_count": 200,
			"mid_building_count": 85,
			"far_tree_count": 680,
			"far_rock_count": 220,
			"far_building_count": 95,
			"building_count": 34,
			"wildlife_count": 36,
			"flock_count": 5,
		}
		if mountain.has_method("is_inside_chasm"):
			pop_cfg["chasm_checker"] = Callable(mountain, "is_inside_chasm")
		LivingWorldSceneryKit.populate_entire_mountain_world(
			_props_root,
			Callable(mountain, "eval_y"),
			Callable(mountain, "path_distance_xz"),
			mountain.bounds_min,
			mountain.bounds_max,
			THEME_ID,
			pop_cfg
		)
		var foliage_rng := RandomNumberGenerator.new()
		foliage_rng.seed = 8089
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, mountain, THEME_ID, foliage_rng)

		# 2b. Menacing thorny bramble spikes lining EVERY carved pit/chasm floor!
		for ch in chasms:
			var c: Vector3 = ch["center"]
			var rx: float = float(ch["rx"])
			var rz: float = float(ch["rz"])
			var pit_floor_y: float = _ground_pos(mountain, c.x, c.z).y
			LivingWorldSceneryKit.spawn_pit_hazard_spikes(
				_props_root,
				Vector3(c.x, pit_floor_y, c.z),
				Vector2(rx * 1.4, rz * 1.4),
				THEME_ID
			)

	# 3. Iconic Distant Vista Landmarks: sunlit valley farmlands & winding river below,
	#    3 colossal secondary spiraling emerald beanstalks, and 5 floating cloud-archipelago
	#    sky-islands with storybook castles!
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		"beanstalk",
		{
			"mist_y": -34.0,
			"center_z": -220.0,
		}
	)

	# 3. Spinning wooden windmill grounded cleanly on the lower valley hillside!
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, -34.0, -42.0, -0.35),
		34.0,
		THEME_ID,
		1.45
	)

	# 4. 2 Cascading Waterfalls anchored to the mountain flanks & plunging into the mist sea!
	var wf1_y := _ground_pos(mountain, 12.0, -118.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(12.0, wf1_y, -118.0),
		maxf(48.0, wf1_y + 36.0),
		4.8,
		-72.0,
		THEME_ID
	)
	var wf2_y := _ground_pos(mountain, -2.0, -222.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(-2.0, wf2_y, -222.0),
		maxf(68.0, wf2_y + 36.0),
		5.4,
		68.0,
		THEME_ID
	)


func _populate_level_ambiance() -> void:
	if not is_instance_valid(_ambiance_root) or not _ambiance_root.has_method("add_follow_particles"):
		return
	_ambiance_root.add_follow_particles({
		"name": "BeanstalkFairySpores",
		"amount": 110,
		"lifetime": 5.5,
		"box_extents": Vector3(26.0, 12.0, 26.0),
		"offset": Vector3(0.0, 6.0, -10.0),
		"direction": Vector3(0.15, 1.0, -0.1),
		"spread": 55.0,
		"velocity_min": 0.4,
		"velocity_max": 1.3,
		"gravity": Vector3(0.0, 0.12, 0.0),
		"scale_min": 0.08,
		"scale_max": 0.22,
		"color": Color(0.86, 0.96, 0.58, 0.85),
		"emission": Color(0.76, 1.0, 0.44),
		"emission_energy": 2.2,
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_08_giant_beanstalk",
		"sky_top": Color(0.06, 0.05, 0.19),
		"sky_horizon": Color(0.30, 0.20, 0.46),
		"ground_bottom": Color(0.04, 0.10, 0.14),
		"ground_horizon": Color(0.22, 0.28, 0.38),
		"ground_mist_color": Color(0.24, 0.34, 0.42),
		"mist_upper_y": -18.0,
		"mist_lower_y": -28.0,
		"mist_center_z": -210.0,
		"sun_angle_max": 26.0,
		"sky_energy": 0.44,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.28,
		"cloud_drift_speed": 0.0040,
		"cloud_lit_color": Color(0.84, 0.68, 0.94),
		"cloud_shadow_color": Color(0.12, 0.14, 0.28),
		"cloud_silver_lining": 0.75,
		"sun_azimuth_deg": -22.0,
		"sun_elevation_deg": 28.0,
		"sun_disc_color": Color(0.96, 0.80, 0.94),
		"sun_disc_intensity": 1.25,
		"mie_intensity": 0.16,
		"horizon_haze_color": Color(0.36, 0.24, 0.48),
		"horizon_haze_strength": 0.26,
		"ambient_sky_contrib": 0.58,
		"ambient_color": Color(0.20, 0.24, 0.42),
		"ambient_energy": 0.38,
		"tonemap_exposure": 0.89,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 2.05,
		"ssao_radius": 1.40,
		"fog_enabled": true,
		"fog_color": Color(0.22, 0.26, 0.40),
		"fog_light_energy": 0.72,
		"fog_density": 0.0017,
		"fog_depth_begin": 70.0,
		"fog_depth_end": 660.0,
		"fog_aerial": 0.42,
		"sun_color": Color(0.92, 0.78, 0.96),
		"sun_energy": 0.84,
		"sun_shadow_blur": 1.30,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-32.0, 34.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.82,
		"glow_strength": 0.96,
		"glow_bloom": 0.32,
		"glow_hdr_threshold": 0.96,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.92,
		"adjustment_contrast": 1.18,
		"adjustment_saturation": 1.22,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "fairytale_beanstalk", world_env, sun)
