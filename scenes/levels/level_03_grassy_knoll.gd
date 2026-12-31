extends "res://scenes/levels/sculpted_level_base.gd"

## Level 3 (Map 2 — YOUNG): Endless Grassy Knoll (Full Continuous 3D Mountain Engine)
## 100% UNIQUE 3D Path Silhouette & Signature Obstacles:
##   - Playful downhill dip into a sunlit emerald valley (y: 0 -> -5.5m) with wide 15m rolling
##     meadow S-curves sweeping far WEST (x = -38m), wide EAST (x = +34m), and across broad
##     rolling terraced farmland to the 104m Grand Highland Windmill Summit!
##   - Act 1 (y: 0 -> -5.5 -> +14m): Sunlit Hollow dip through 2 Barn "Door Dash" Breakaway Gates,
##     first Young melee weapons & 2 Rabid Highland Badger Biters.
##   - Act 2 (y: 14 -> 42m): Carved Meadow Gorge #1 crossed via a 4-Pad Bouncy Red-Spotted Mushroom
##     Chain, sweeping wide east to Twin Windmill Sweeper Bars & 2 Badger Biters.
##   - Act 3 (y: 42 -> 76m): Steep sunny pasture hill with 2 Rolling Hay-Bale Chutes, 10m Young
##     Climbable Ivy Wall (proud of cliff toe with flush boarding step), 2 Badger Biters, and
##     the SOLE Rare +1 Life on a high side Druid Spire reached via a 3-Pad Bouncy Mushroom Chain!
##   - Act 4 (y: 76 -> 104m): Highland Timber Catapult launching across a massive valley chasm
##     onto the final terraced approach, Final Barn Door Dash, Badger Biter Pack (8 Biters total
##     + all 5 Young melee weapons), and the Grand Highland Windmill Castle at 104m!

const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const ObstacleExpansionKit := preload("res://scenes/levels/obstacle_expansion_kit.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const YoungMeleePickupScript := preload("res://scenes/levels/young_melee_pickup.gd")
const ThemedLevelMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")

const THEME_ID := "knoll"

var _summit_windmill_hub: Node3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "grassy_knoll",
		"name": "3. Endless Grassy Knoll",
		"subtitle": "Sunlit Emerald Highlands — Valley dip, Barn Door Dash, bouncy mushrooms, windmill sweepers, hay bales & timber catapult!",
		"mascot_name": "Sir Baa-siphus",
		"length_m": 486,
		"height_m": 104,
	}


func _process(delta: float) -> void:
	if is_instance_valid(_summit_windmill_hub):
		_summit_windmill_hub.rotate_z(delta * 0.72)


func _build_level() -> void:
	total_length = 486.0
	total_height = 104.0
	ground_friction = 0.92
	enable_off_path_death = true
	fall_below_path_margin = 16.0
	off_path_death_reason = "ROLLED OFF THE EMERALD KNOLL! BACK TO THE PASTURE!"
	set_abyss_floor_y(-28.0)

	var terrain_cfg := _make_grassy_terrain_cfg()
	var terrain_mat := make_terrain_shader_mat(terrain_cfg)
	terrain_cfg["material"] = terrain_mat

	# =========================================================================
	# 0. FULL CONTINUOUS 3D EMERALD HIGHLANDS MOUNTAIN (400m x 590m Massif)
	#    Unique rolling meadow S-curves: playful valley dip (0 -> -5.5m),
	#    far WEST sweep (x = -38m), wide EAST sweep (x = +34m), terraced ascent!
	# =========================================================================
	var path_chains: Array = [
		# Act 1 — Playful Valley Dip (y: 0 -> -5.5m) & Wide Westward Meadow Climb (y: -5.5 -> 14m)
		{
			"width": 15.0,
			"waypoints": [
				Vector3(0.0, 0.0, -10.0),
				Vector3(-6.0, -3.0, -24.0),
				Vector3(-16.0, -5.5, -42.0),
				Vector3(-28.0, -4.0, -60.0),
				Vector3(-38.0, 2.0, -78.0),
				Vector3(-38.0, 8.5, -96.0),
				Vector3(-34.0, 14.0, -112.0),
			],
		},
		# Act 2a — Wide Eastward Meadow Sweep from Mushroom Gorge Landing to Sweeper Deck (y: 20 -> 38m)
		{
			"width": 15.0,
			"waypoints": [
				Vector3(-22.0, 20.0, -164.0),
				Vector3(-6.0, 24.5, -176.0),
				Vector3(12.0, 29.0, -186.0),
				Vector3(28.0, 34.0, -196.0),
				Vector3(34.0, 38.0, -210.0),
			],
		},
		# Act 2b — Terraced Climb from Sweeper Deck to CP2 (y: 38 -> 42m)
		{
			"width": 14.5,
			"waypoints": [
				Vector3(34.0, 38.0, -236.0),
				Vector3(30.0, 40.2, -246.0),
				Vector3(24.0, 42.0, -256.0),
			],
		},
		# Act 3a — Steep Sunny Rolling Hay-Bale Pasture Hill (y: 42 -> 60m)
		{
			"width": 15.0,
			"waypoints": [
				Vector3(24.0, 42.0, -266.0),
				Vector3(18.0, 48.0, -284.0),
				Vector3(10.0, 54.0, -302.0),
				Vector3(2.0, 60.0, -320.0),
			],
		},
		# Act 3b — Upper Pasture from 10m Ivy Cliff Top to CP3 Druid Overlook (y: 70 -> 76m)
		{
			"width": 14.0,
			"waypoints": [
				Vector3(2.0, 70.0, -340.0),
				Vector3(-2.0, 73.0, -350.0),
				Vector3(-4.0, 76.0, -360.0),
			],
		},
		# Act 4a — Catapult Launch Approach (y: 76 -> 79m)
		{
			"width": 13.5,
			"waypoints": [
				Vector3(-4.0, 76.0, -372.0),
				Vector3(-2.0, 78.0, -380.0),
				Vector3(0.0, 79.0, -387.0),
			],
		},
		# Act 4b — Final Terraced Highland Ascent from CP4 to 104m Grand Windmill Summit (y: 85 -> 104m)
		{
			"width": 14.5,
			"waypoints": [
				Vector3(0.0, 85.0, -435.0),
				Vector3(0.0, 91.5, -450.0),
				Vector3(0.0, 98.0, -465.0),
				Vector3(0.0, 104.0, -478.0),
			],
		},
	]

	var secret_spire_center := Vector3(-36.0, 81.5, -365.0)
	var summit_pos := Vector3(0.0, 104.0, -486.0)

	var plateaus: Array = [
		# Start Plaza (100% clear 12m radius flat sunlit meadow at exact y = 0.000m!)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 12.5, "rz": 11.5},
		# CP1: Sunlit Hollow Rim (14m) — Launches onto 4-Pad Bouncy Mushroom Gorge
		{"pos": Vector3(-34.0, 14.0, -116.0), "rx": 11.5, "rz": 9.5, "cliff_transition": 0.22},
		# Act 2 Mushroom Gorge Landing Plateau (20m)
		{"pos": Vector3(-22.0, 20.0, -160.0), "rx": 11.0, "rz": 8.0, "cliff_transition": 0.22},
		# Act 2 Broad Windmill Sweeper Meadow Deck (38m)
		{"pos": Vector3(34.0, 38.0, -224.0), "rx": 13.5, "rz": 15.0, "cliff_transition": 0.22},
		# CP2: Windmill Meadow (42m)
		{"pos": Vector3(24.0, 42.0, -260.0), "rx": 12.0, "rz": 9.5, "cliff_transition": 0.22},
		# Act 3 10m Ivy Cliff Lower Deck & Top Deck (60m -> 70m)
		{"pos": Vector3(2.0, 60.0, -326.0), "rx": 10.0, "rz": 6.0, "cliff_transition": 0.22},
		{"pos": Vector3(2.0, 70.0, -336.5), "rx": 10.0, "rz": 6.0, "cliff_transition": 0.22},
		# CP3: Druid Overlook (76m)
		{"pos": Vector3(-4.0, 76.0, -365.0), "rx": 12.0, "rz": 9.5, "cliff_transition": 0.22},
		# Optional Sole Rare +1 Life Ancient Druid Spire (across Secret Mushroom Chasm)
		{"pos": secret_spire_center, "rx": 6.8, "rz": 6.5, "cliff_transition": 0.24},
		# Act 4 Highland Catapult Launch Rim (79m)
		{"pos": Vector3(0.0, 79.0, -389.5), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		# CP4: Highland Gate Catapult Landing Plaza (85m)
		{"pos": Vector3(0.0, 85.0, -428.0), "rx": 12.5, "rz": 10.0, "cliff_transition": 0.22},
		# Grand Highland Windmill Summit Plaza (104m)
		{"pos": summit_pos, "rx": 15.0, "rz": 14.0},
	]

	var chasms: Array = [
		# Carved Meadow Gorge #1 — 4-Pad Bouncy Red-Spotted Mushroom Chain (z: -125 to -151)
		{"center": Vector3(-29.5, 14.0, -138.0), "rx": 18.0, "rz": 13.5, "depth": 36.0},
		# Carved Druid Secret Gorge #2 — 3-Pad Bouncy Mushroom Secret Chain to +1 Life (x: -11 to -29)
		{"center": Vector3(-20.0, 76.0, -365.0), "rx": 9.5, "rz": 8.0, "depth": 38.0},
		# Carved Massive Valley Chasm #3 — Highland Timber Catapult Launch (z: -395 to -421)
		{"center": Vector3(0.0, 79.0, -408.0), "rx": 22.0, "rz": 13.0, "depth": 46.0},
	]

	var mountain_cfg := terrain_cfg.duplicate()
	mountain_cfg["name"] = "EndlessGrassyKnollMountain"
	mountain_cfg["bounds_min"] = Vector2(-200.0, -555.0)
	mountain_cfg["bounds_max"] = Vector2(200.0, 35.0)
	mountain_cfg["grid_x"] = 160
	mountain_cfg["grid_z"] = 236
	mountain_cfg["mist_base_y"] = -32.0
	mountain_cfg["seed"] = 3031
	mountain_cfg["ridge_amp"] = 22.0
	mountain_cfg["path_blend_width"] = 16.0
	mountain_cfg["accent_color"] = Color(0.28, 0.66, 0.22)
	var mountain := build_full_mountain(path_chains, plateaus, chasms, mountain_cfg)

	# Register abyss kill boxes for every carved stone ravine/gorge
	for ch in chasms:
		var c: Vector3 = ch["center"]
		var rx: float = float(ch["rx"])
		var rz: float = float(ch["rz"])
		var depth: float = float(ch["depth"])
		var kill_top_y := c.y - 6.5
		var kill_bot_y := c.y - depth - 12.0
		var box_pos := Vector3(c.x - rx * 1.15, kill_bot_y, c.z - rz * 1.10)
		var box_size := Vector3(rx * 2.30, maxf(8.0, kill_top_y - kill_bot_y), rz * 2.20)
		add_abyss_kill_box(AABB(box_pos, box_size))

	# =========================================================================
	# 1. START VISTA PLAZA (0, 0, 0) — 12m radius guaranteed 100% clear!
	# =========================================================================
	var start_cfg := terrain_cfg.duplicate()
	start_cfg["pad_color"] = Color(0.30, 0.60, 0.24)
	start_cfg["opening_sign"] = "SUNLIT EMERALD HOLLOW!\nDASH DOWN THROUGH THE BARN DOORS!"
	build_start_plaza(start_cfg)

	# =========================================================================
	# 2. ACT 1 — SUNLIT HOLLOW & BARN DOOR DASH (y: 0 -> -5.5 -> +14m)
	# =========================================================================
	# Barn "Door Dash" Breakaway Gate #1 on the playful downhill dip (29m from Start)
	var barn_gate_1 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		_ground_pos(mountain, -8.5, -28.0),
		3,
		11.5,
		24.0,
		THEME_ID,
		{"name": "Act1_BarnDoorDash_1", "seed": 3101}
	)
	register_moving_platform(barn_gate_1)
	spawn_sign(_course_root, _ground_pos(mountain, -1.5, -21.0), "BARN DOOR DASH!\nSMASH THE REAL BARN DOORS!", -18.0)

	# Weapon 1: Slap Stick right in the emerald valley floor
	_spawn_melee_weapon(_ground_pos(mountain, -15.0, -40.0), "slap_stick")

	# Barn "Door Dash" Breakaway Gate #2 at the bottom of the sunlit hollow
	var barn_gate_2 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		_ground_pos(mountain, -22.0, -51.0),
		3,
		11.5,
		32.0,
		THEME_ID,
		{"name": "Act1_BarnDoorDash_2", "seed": 3102}
	)
	register_moving_platform(barn_gate_2)

	# Grazing sheep flanking the opening emerald hollow (well clear of 12m start radius!)
	_build_grazing_sheep(_props_root, _ground_pos(mountain, 15.5, -18.0, -0.04), -35.0, 1.0)
	_build_grazing_sheep(_props_root, _ground_pos(mountain, -25.0, -29.0, -0.04), 48.0, 0.94)
	_build_grazing_sheep(_props_root, _ground_pos(mountain, 9.5, -48.0, -0.04), -110.0, 1.05)

	# First 2 Highland Badger Biters patrolling the westward climb out of the hollow
	_spawn_highland_badger(0, _ground_pos(mountain, -31.0, -66.0), 3.6, 1)
	_spawn_highland_badger(1, _ground_pos(mountain, -38.0, -88.0), 3.8, 2)

	# Checkpoint 1: Sunlit Hollow Rim (14m)
	add_checkpoint_plaza(1, "20% — SUNLIT HOLLOW RIM", Vector3(-34.0, 14.0, -116.0), {
		"radius_x": 11.5,
		"radius_z": 9.5,
		"progress": 0.20,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA! SMASHING WORK THROUGH THE BARN DOORS — BOUNCY MUSHROOMS AHEAD!",
		"cheer_quotes": [
			"BAAA! SMASHING WORK THROUGH THE BARN DOORS — BOUNCY MUSHROOMS AHEAD!",
			"BOUNCE PAD TO PAD ACROSS THE MEADOW GORGE!",
			"FRESH HIGHLAND CLOVER MAKES FOR LEGENDARY TRACTION!",
		],
		"sign_text": "SUNLIT HOLLOW RIM (14m)\nBOUNCY MUSHROOM GORGE AHEAD!",
	})

	# Weapon 2: Thorny Vine Staff on CP1 edge
	_spawn_melee_weapon(_ground_pos(mountain, -28.0, -115.0), "vine_staff")

	# =========================================================================
	# 3. ACT 2 — BOUNCY MUSHROOM MEADOW & WINDMILL SWEEPERS (y: 14 -> 42m)
	# =========================================================================
	# Carved Meadow Gorge #1 crossed via a 4-Pad Bouncy Red-Spotted Mushroom Chain!
	var mushroom_gorge_pads: Array[Vector3] = [
		Vector3(-33.0, 14.6, -126.5),
		Vector3(-31.0, 16.2, -134.5),
		Vector3(-28.5, 17.8, -142.5),
		Vector3(-25.5, 19.4, -150.5),
	]
	var mushroom_chain_main := ObstacleExpansionKit.spawn_bounce_chain(
		_hazards_root,
		mushroom_gorge_pads,
		16.0,
		7.0,
		THEME_ID,
		{"name": "Act2_BouncyMushroomGorgeChain", "pad_radius": 2.15}
	)
	register_moving_platform(mushroom_chain_main)
	add_safe_zone_box(AABB(Vector3(-42.0, 12.0, -158.0), Vector3(26.0, 22.0, 38.0)))
	spawn_sign(_course_root, _ground_pos(mountain, -39.5, -121.0), "BOUNCY MUSHROOM CHAIN!\nSPRING PAD-TO-PAD ACROSS THE GORGE!", 24.0)

	# Badger Biter #2 patrolling the wide eastward rolling meadow sweep
	_spawn_highland_badger(2, _ground_pos(mountain, 12.0, -186.0), 4.2, 2)

	# Broad Windmill Sweeper Meadow Deck (38m) — Twin Counter-Rotating Windmill Sweeper Bars!
	var sweeper_1 := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(34.0, 38.0, -217.5),
		11.0,
		1.35,
		0.85,
		THEME_ID,
		{"name": "Act2_WindmillSweeper_1", "phase": 0.0}
	)
	var sweeper_2 := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(34.0, 38.0, -230.5),
		11.0,
		-1.45,
		0.85,
		THEME_ID,
		{"name": "Act2_WindmillSweeper_2", "phase": 1.57}
	)
	register_moving_platform(sweeper_1)
	register_moving_platform(sweeper_2)
	spawn_sign(_course_root, _ground_pos(mountain, 26.5, -210.0), "TWIN WINDMILL SWEEPERS!\nHOP OVER THE SPINNING TIMBER BOOMS!", -22.0)

	# Badger Biter #3 guarding the space between the Twin Windmill Sweepers
	_spawn_highland_badger(3, _ground_pos(mountain, 34.0, -224.0), 3.6, 2)

	# Checkpoint 2: Windmill Meadow (42m)
	add_checkpoint_plaza(2, "44% — WINDMILL MEADOW", Vector3(24.0, 42.0, -260.0), {
		"radius_x": 12.0,
		"radius_z": 9.5,
		"progress": 0.44,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA-VO! WATCH FOR ROLLING HAY BALES TUMBLING DOWN THE PASTURE SLOPE!",
		"cheer_quotes": [
			"BAAA-VO! WATCH FOR ROLLING HAY BALES TUMBLING DOWN THE PASTURE SLOPE!",
			"LOOK BACK ACROSS THE ENTIRE EMERALD S-CURVE VALLEY!",
			"NO WINDMILL BOOM OR HAY BALE CAN STOP A TRUE HIGHLANDER!",
		],
		"sign_text": "WINDMILL MEADOW (42m)\nDODGE THE ROLLING HAY BALES AHEAD!",
	})

	# Weapon 3: Toy Katana on CP2 edge
	_spawn_melee_weapon(_ground_pos(mountain, 30.0, -259.0), "toy_katana")

	# =========================================================================
	# 4. ACT 3 — ROLLING HAY-BALE SLOPE, 10m IVY CLIMB & DRUID SPIRE (y: 42 -> 76m)
	# =========================================================================
	# Weapon 4: Oak Mallet on the lower pasture bend
	_spawn_melee_weapon(_ground_pos(mountain, 20.0, -276.0), "oak_mallet")

	# 2 Rolling Hay-Bale Chutes tumbling down the steep sunny pasture hill!
	var hay_roll_dir := Vector3(22.0, 0.0, 54.0).normalized()
	var hay_chute_1 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		_ground_pos(mountain, -1.0, -318.0, 1.25),
		hay_roll_dir,
		52.0,
		3.2,
		THEME_ID,
		{
			"name": "Act3_RollingHayBaleChute_Left",
			"ground_fn": Callable(mountain, "eval_y"),
			"roll_speed": 10.5,
			"boulder_radius": 1.22,
			"phase": 0.0,
		}
	)
	var hay_chute_2 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		_ground_pos(mountain, 6.5, -315.0, 1.25),
		hay_roll_dir,
		52.0,
		3.5,
		THEME_ID,
		{
			"name": "Act3_RollingHayBaleChute_Right",
			"ground_fn": Callable(mountain, "eval_y"),
			"roll_speed": 11.2,
			"boulder_radius": 1.22,
			"phase": 1.65,
		}
	)
	register_moving_platform(hay_chute_1)
	register_moving_platform(hay_chute_2)
	spawn_sign(_course_root, _ground_pos(mountain, 17.5, -267.0), "ROLLING HAY-BALE SLOPE!\nWEAVE BETWEEN THE TUMBLING BALES!", 20.0)

	# Badger Biter #4 patrolling mid-slope
	_spawn_highland_badger(4, _ground_pos(mountain, 13.0, -295.0), 3.6, 2)

	# 10m Crisp Sheer Hedgerow Cliff (y: 60 -> 70m)
	var cliff_cfg := terrain_cfg.duplicate()
	cliff_cfg["name"] = "Act3_10mHedgerowCliff"
	cliff_cfg["seed"] = 3321
	cliff_cfg["lower_terrace_depth"] = 7.0
	cliff_cfg["buttress_width"] = 8.0
	build_sheer_cliff(
		Vector3(2.0, 60.0, -330.5),
		Vector3(2.0, 70.0, -331.7),
		16.0,
		9.0,
		terrain_mat,
		cliff_cfg
	)

	# 10m Young Climbable Ivy Wall pulled cleanly proud of the cliff toe (z = -328.85)
	# with bottom at 60.35m (zero bottom terrain clipping!) + flush boarding step + top lip!
	var ivy_lower_y := 60.0
	var ivy_upper_y := 70.0
	var ivy_bot_y := ivy_lower_y + 0.35
	var ivy_top_y := ivy_upper_y + 0.40
	var ivy_height := ivy_top_y - ivy_bot_y
	var ivy_center_y := (ivy_bot_y + ivy_top_y) * 0.5
	var ivy_climb_wall := AdvancedObstacleKit.spawn_young_climb_wall(
		_hazards_root,
		Vector3(2.0, ivy_center_y, -328.85),
		7.4,
		ivy_height,
		Vector3(0.0, 0.0, 1.0),
		THEME_ID,
		{"name": "Act3_YoungIvyClimbWall"}
	)
	register_moving_platform(ivy_climb_wall)

	var lip_mat := make_mat(Color(0.32, 0.58, 0.24), 0.84, 0.02)
	var board_timber_mat := make_mat(Color(0.44, 0.29, 0.16), 0.78, 0.04)
	var board_stone_mat := make_mat(Color(0.48, 0.50, 0.44), 0.86, 0.04)
	add_box(_course_root, Vector3(2.0, ivy_lower_y + 0.0, -328.40), Vector3(7.8, 0.60, 2.6), board_timber_mat, Vector3.ZERO, true)
	add_box(_course_root, Vector3(2.0, ivy_lower_y - 0.10, -326.85), Vector3(7.4, 0.48, 0.7), board_stone_mat, Vector3.ZERO, true)
	add_box(_course_root, Vector3(2.0, 69.89, -330.45), Vector3(7.6, 0.30, 3.2), lip_mat, Vector3.ZERO, true)
	spawn_sign(_course_root, _ground_pos(mountain, -3.5, -325.5), "HOLD [RMB] ON THE 10m IVY WALL\nTO CLIMB STRAIGHT UP THE CLIFF!", 24.0)

	# Badger Biter #5 guarding the upper pasture above the Ivy Wall
	_spawn_highland_badger(5, _ground_pos(mountain, 0.0, -346.0), 3.6, 2)

	# Checkpoint 3: Druid Overlook (76m)
	add_checkpoint_plaza(3, "72% — DRUID OVERLOOK", Vector3(-4.0, 76.0, -365.0), {
		"radius_x": 12.0,
		"radius_z": 9.5,
		"progress": 0.72,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA-RILLIANT! BOUNCE LEFT ACROSS THE SECRET MUSHROOMS FOR THE +1 LIFE!",
		"cheer_quotes": [
			"BAAA-RILLIANT! BOUNCE LEFT ACROSS THE SECRET MUSHROOMS FOR THE +1 LIFE!",
			"THE HIGHLAND TIMBER CATAPULT AWAITS JUST AHEAD!",
			"ANCIENT DRUID MONOLITHS WATCH OVER YOUR CLIMB!",
		],
		"sign_text": "DRUID OVERLOOK (76m)\nSECRET MUSHROOM +1 LIFE TO YOUR LEFT!",
	})
	_build_stonehenge_ring(_props_root, Vector3(-4.0, 76.0, -365.0), 11.2)

	# Weapon 5: Golden Frying Pan on CP3 edge (all 5 Young melee weapons placed!)
	_spawn_melee_weapon(_ground_pos(mountain, 2.5, -364.0), "frying_pan")

	# --- THE SOLE RARE +1 LIFE SECRET: High Side Druid Spire via 3-Pad Bouncy Mushroom Chain ---
	var druid_mushroom_pads: Array[Vector3] = [
		Vector3(-13.5, 76.8, -365.0),
		Vector3(-20.5, 78.6, -365.0),
		Vector3(-27.5, 80.4, -365.0),
	]
	var druid_bounce_chain := ObstacleExpansionKit.spawn_bounce_chain(
		_hazards_root,
		druid_mushroom_pads,
		15.8,
		6.8,
		THEME_ID,
		{"name": "Act3_DruidSpire_SecretMushroomChain", "pad_radius": 2.05}
	)
	register_moving_platform(druid_bounce_chain)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		secret_spire_center + Vector3(-1.5, 0.05, 0.0),
		_player_node,
		{
			"name": "OneUp_AncientDruidSpire",
			"claim_reason": "ANCIENT DRUID SPIRE +1 LIFE!",
			"beacon_height": 30.0,
		}
	)
	register_one_up(rare_one_up)
	_build_druid_spire_monoliths(_props_root, secret_spire_center)
	add_safe_zone_box(AABB(Vector3(-44.0, 74.0, -374.0), Vector3(36.0, 22.0, 18.0)))

	# =========================================================================
	# 5. ACT 4 — HIGHLAND WINDMILL CATAPULT & GRAND WINDMILL SUMMIT (y: 76 -> 104m)
	# =========================================================================
	# Highland Timber Catapult flinging across the massive valley chasm onto CP4!
	var highland_catapult := ObstacleExpansionKit.spawn_catapult_pad(
		_hazards_root,
		Vector3(0.0, 79.0, -389.5),
		Vector3(0.0, 86.2, -427.0),
		17.5,
		THEME_ID,
		{
			"name": "Act4_HighlandTimberCatapult",
			"callout": "HIGHLAND CATAPULT LAUNCH!",
			"cup_radius": 1.9,
		}
	)
	register_moving_platform(highland_catapult)
	# Safe-zone envelope covering the full catapult arc across the valley chasm
	add_safe_zone_box(AABB(Vector3(-14.0, 77.0, -432.0), Vector3(28.0, 36.0, 48.0)))
	spawn_sign(_course_root, _ground_pos(mountain, -5.8, -386.0), "HIGHLAND TIMBER CATAPULT!\nSTEP ON THE PAD TO FLY ACROSS THE VALLEY!", 20.0)

	# Checkpoint 4: Highland Gate (85m)
	add_checkpoint_plaza(4, "86% — HIGHLAND GATE", Vector3(0.0, 85.0, -428.0), {
		"radius_x": 12.5,
		"radius_z": 10.0,
		"progress": 0.86,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "WHAT A FLIGHT! SMASH THE FINAL BARN DOORS TO CLAIM THE GRAND WINDMILL!",
		"cheer_quotes": [
			"WHAT A FLIGHT! SMASH THE FINAL BARN DOORS TO CLAIM THE GRAND WINDMILL!",
			"ONE FINAL HIGHLAND SPRINT TO ETERNAL MEADOW GLORY!",
		],
		"sign_text": "HIGHLAND GATE (85m)\nFINAL BARN DOOR DASH TO THE SUMMIT!",
	})

	# Final Barn "Door Dash" Breakaway Gate on the terraced summit approach!
	var final_barn_gate := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		_ground_pos(mountain, 0.0, -452.0),
		4,
		12.5,
		0.0,
		THEME_ID,
		{"name": "Act4_FinalBarnDoorDash", "seed": 3404}
	)
	register_moving_platform(final_barn_gate)

	# Final Badger Biter Pack guarding the Grand Windmill approach (8 Biters total!)
	_spawn_highland_badger(6, _ground_pos(mountain, -3.5, -462.0), 3.4, 2)
	_spawn_highland_badger(7, _ground_pos(mountain, 3.5, -469.0), 3.4, 2)

	# Grand Highland Windmill Summit Plaza (104m)
	build_summit_plaza(summit_pos, {
		"radius_x": 15.0,
		"radius_z": 14.0,
		"skirt_depth": 56.0,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"summit_accent": Color(0.98, 0.82, 0.24),
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_name": "Sir Baa-siphus",
		"summit_title": "EMERALD KNOLL CROWN",
		"summit_sign_text": "KING OF THE HIGHLANDS!\n104m ENDLESS GRASSY KNOLL CONQUERED!",
		"summit_mascot_quote": "BAAA-GNIFICENT! I HEREBY KNIGHT THEE CHAMPION OF THE EMERALD HIGHLANDS!",
	})

	# =========================================================================
	# 6. GRAND HIGHLAND WINDMILL & STONE ARCHWAY + LIVING WORLD SCENERY + FX
	# =========================================================================
	_build_summit_grand_windmill_castle(summit_pos)
	_build_living_world_scenery(mountain, terrain_mat, chasms)
	_populate_level_ambiance()

	# CRITICAL JOLT FIX: Immediately commit all obstacle/platform/prop transforms
	# to Jolt Physics so ZERO colliders sit stale at (0, 0, 0) on frame 0/1!
	_sync_all_physics_transforms(self)


func _sync_all_physics_transforms(node: Node) -> void:
	if node is Node3D:
		var n3 := node as Node3D
		n3.force_update_transform()
		if n3 is AnimatableBody3D:
			var ab := n3 as AnimatableBody3D
			var rid := ab.get_rid()
			if rid.is_valid():
				# Jolt treats BODY_STATE_TRANSFORM on kinematic bodies as a velocity-generating sweep
				# from (0,0,0). Flipping to STATIC -> set transform -> KINEMATIC teleports cleanly!
				PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, ab.global_transform)
				PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		elif n3 is PhysicsBody3D:
			var rid := (n3 as PhysicsBody3D).get_rid()
			if rid.is_valid():
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, n3.global_transform)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		elif n3 is Area3D:
			var arid := (n3 as Area3D).get_rid()
			if arid.is_valid():
				PhysicsServer3D.area_set_transform(arid, n3.global_transform)
	for child in node.get_children():
		_sync_all_physics_transforms(child)


func _ground_pos(mountain: RefCounted, x: float, z: float, y_offset: float = 0.0) -> Vector3:
	var gy := 0.0
	if mountain != null and mountain.has_method("eval_y"):
		gy = float(mountain.call("eval_y", x, z))
	return Vector3(x, gy + y_offset, z)


func _make_grassy_terrain_cfg() -> Dictionary:
	return {
		"roughness": 0.86,
		"metallic": 0.02,
		"terrain_pattern": 6,
		"terrain_detail_scale": 0.58,
		"terrain_bump": 1.08,
		"terrain_accent": Color(0.24, 0.58, 0.20),
		"guard_curb_height": 0.34,
		"path_color": Color(0.58, 0.50, 0.36),
		"path_stripe_color": Color(0.44, 0.78, 0.28),
		"shoulder_color": Color(0.36, 0.54, 0.22),
		"slope_color": Color(0.20, 0.58, 0.20),
		"cliff_color": Color(0.42, 0.45, 0.39),
		"strata_color": Color(0.54, 0.56, 0.48),
	}


func _spawn_melee_weapon(pos: Vector3, weapon_id: String) -> Node3D:
	var pickup := YoungMeleePickupScript.spawn_pickup(_props_root, pos, weapon_id, _player_node)
	register_terrain_toy(pickup)
	return pickup


func _spawn_highland_badger(idx: int, pos: Vector3, patrol_r: float = 3.5, hp: int = 2) -> Node3D:
	var monster := ThemedLevelMonsterScript.new()
	monster.name = "HighlandBadgerMonster_%d" % idx
	_hazards_root.add_child(monster)
	var vis := _create_badger_visual(idx)
	monster.setup(self, vis, pos, {
		"behavior": ThemedLevelMonsterScript.MonsterBehavior.BITER,
		"name": "Rabid Highland Badger",
		"patrol_radius": patrol_r,
		"move_speed": 3.5,
		"detect_radius": 7.5,
		"tug_force": 24.0,
		"melee_hp": hp,
	})
	register_monster(monster)
	return monster


func _create_badger_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "HighlandBadger_%d" % idx
	var dark := make_mat(Color(0.14, 0.14, 0.16), 0.85, 0.04)
	var grey := make_mat(Color(0.38, 0.38, 0.40), 0.88, 0.02)
	var white := make_mat(Color(0.95, 0.95, 0.92), 0.82, 0.0)
	var eye := make_mat(Color(1.0, 0.86, 0.14), 0.18, 0.10, Color(1.0, 0.82, 0.10), 1.8)

	# Low stout furry badger body
	add_sphere(root, Vector3(0.0, 0.44, -0.05), 0.38, grey, Vector3(1.02, 0.78, 1.48))
	add_sphere(root, Vector3(0.0, 0.46, 0.48), 0.24, white, Vector3(0.92, 0.82, 1.15))
	# Iconic black face stripes & snout
	add_beveled_box(root, Vector3(-0.14, 0.50, 0.54), Vector3(0.09, 0.12, 0.38), dark, Vector3.ZERO, 0.02, "organic")
	add_beveled_box(root, Vector3(0.14, 0.50, 0.54), Vector3(0.09, 0.12, 0.38), dark, Vector3.ZERO, 0.02, "organic")
	add_sphere(root, Vector3(0.0, 0.43, 0.74), 0.08, dark)
	add_sphere(root, Vector3(-0.13, 0.53, 0.65), 0.055, eye)
	add_sphere(root, Vector3(0.13, 0.53, 0.65), 0.055, eye)
	# Stubby dark paws
	for lo in [
		Vector3(-0.26, 0.16, 0.28),
		Vector3(0.26, 0.16, 0.28),
		Vector3(-0.26, 0.16, -0.32),
		Vector3(0.26, 0.16, -0.32),
	]:
		add_cylinder(root, lo, 0.09, 0.11, 0.32, dark)
	return root


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "SirBaaSiphus_%d" % milestone_idx

	var wool_mat := make_mat(Color(0.97, 0.96, 0.92), 0.94, 0.0)
	var wool_alt := make_mat(Color(0.92, 0.89, 0.83), 0.94, 0.0)
	var dark_mat := make_mat(Color(0.17, 0.16, 0.18), 0.72, 0.05)
	var nose_mat := make_mat(Color(0.86, 0.56, 0.58), 0.55, 0.0)
	var horn_mat := make_mat(Color(0.80, 0.62, 0.30), 0.48, 0.15)
	var eye_mat := make_mat(Color(0.98, 0.98, 0.94), 0.65, 0.0)
	var crown_energy := 0.35 + 0.09 * float(milestone_idx)
	var laurel_mat := make_mat(Color(0.99, 0.83, 0.22), 0.25, 0.72, Color(1.0, 0.84, 0.24), crown_energy)

	var scarf_palette: Array[Color] = [
		Color(0.20, 0.68, 0.30),
		Color(0.86, 0.26, 0.24),
		Color(0.22, 0.48, 0.86),
		Color(0.92, 0.62, 0.16),
		Color(0.98, 0.82, 0.22),
	]
	var scarf_col: Color = scarf_palette[clampi(milestone_idx - 1, 0, scarf_palette.size() - 1)]
	var scarf_mat := make_mat(scarf_col, 0.72, 0.05)

	for lo in [
		Vector3(-0.27, 0.27, 0.30),
		Vector3(0.27, 0.27, 0.30),
		Vector3(-0.27, 0.27, -0.32),
		Vector3(0.27, 0.27, -0.32),
	]:
		add_cylinder(root, lo, 0.085, 0.105, 0.54, dark_mat)
		add_torus(root, Vector3(lo.x, 0.05, lo.z), 0.085, 0.032, dark_mat, Vector3.ZERO, "organic")

	add_sculpted_canopy(root, Vector3(0.0, 0.92, 0.0), 0.56, wool_mat, 31 + milestone_idx, Vector3(1.08, 0.94, 1.24), "organic")
	add_sculpted_canopy(root, Vector3(-0.34, 0.94, 0.10), 0.38, wool_alt, 32, Vector3(1.0, 0.95, 1.05), "organic")
	add_sculpted_canopy(root, Vector3(0.34, 0.94, 0.10), 0.38, wool_alt, 33, Vector3(1.0, 0.95, 1.05), "organic")
	add_sculpted_canopy(root, Vector3(0.0, 1.18, -0.10), 0.40, wool_mat, 34, Vector3(1.08, 0.88, 1.08), "organic")
	add_sculpted_canopy(root, Vector3(0.0, 0.96, -0.66), 0.24, wool_mat, 35, Vector3.ONE, "organic")

	add_sculpted_canopy(root, Vector3(0.0, 1.34, 0.38), 0.34, wool_mat, 36, Vector3(1.05, 0.92, 1.05), "organic")
	add_torus(root, Vector3(0.0, 1.30, 0.46), 0.28, 0.085, scarf_mat, Vector3(18.0, 0.0, 0.0), "cloth")
	add_beveled_box(root, Vector3(0.24, 1.08, 0.62), Vector3(0.14, 0.40, 0.07), scarf_mat, Vector3(-16.0, 12.0, -14.0), 0.025, "cloth")

	add_sphere(root, Vector3(0.0, 1.62, 0.64), 0.27, dark_mat, Vector3(0.96, 0.94, 1.26))
	add_sphere(root, Vector3(0.0, 1.56, 0.96), 0.075, nose_mat)
	add_sphere(root, Vector3(-0.14, 1.70, 0.84), 0.068, eye_mat)
	add_sphere(root, Vector3(0.14, 1.70, 0.84), 0.068, eye_mat)
	add_capsule(root, Vector3(-0.33, 1.60, 0.54), 0.08, 0.30, dark_mat, Vector3(10.0, 0.0, 58.0))
	add_capsule(root, Vector3(0.33, 1.60, 0.54), 0.08, 0.30, dark_mat, Vector3(10.0, 0.0, -58.0))

	add_sculpted_canopy(root, Vector3(0.0, 1.88, 0.58), 0.24, wool_mat, 37, Vector3(1.15, 0.82, 1.05), "organic")
	add_horn(root, Vector3(-0.22, 1.82, 0.54), 0.078, 0.44, horn_mat, 0.65, Vector3(-18.0, 26.0, 62.0), "organic")
	add_horn(root, Vector3(0.22, 1.82, 0.54), 0.078, 0.44, horn_mat, 0.65, Vector3(-18.0, -26.0, -62.0), "organic")
	add_torus(root, Vector3(0.0, 2.04, 0.58), 0.22, 0.052, laurel_mat, Vector3(8.0, 0.0, 0.0), "metal")

	return root


func _build_grazing_sheep(parent: Node3D, pos: Vector3, yaw_deg: float, s: float = 1.0) -> void:
	var sheep := Node3D.new()
	sheep.name = "GrazingSheep"
	sheep.position = pos
	sheep.rotation_degrees.y = yaw_deg
	sheep.scale = Vector3.ONE * s
	parent.add_child(sheep)

	var wool := make_mat(Color(0.96, 0.95, 0.90), 0.94, 0.0)
	var dark := make_mat(Color(0.18, 0.17, 0.19), 0.76, 0.04)
	for lo in [
		Vector3(-0.22, 0.22, 0.24),
		Vector3(0.22, 0.22, 0.24),
		Vector3(-0.22, 0.22, -0.26),
		Vector3(0.22, 0.22, -0.26),
	]:
		add_cylinder(sheep, lo, 0.065, 0.08, 0.44, dark)
	add_sculpted_canopy(sheep, Vector3(0.0, 0.72, 0.0), 0.46, wool, 17, Vector3(1.05, 0.88, 1.25), "organic")
	add_sphere(sheep, Vector3(0.0, 0.68, 0.62), 0.21, dark, Vector3(0.92, 0.90, 1.25))


func _build_stonehenge_ring(parent: Node3D, center: Vector3, radius: float) -> void:
	var ring := Node3D.new()
	ring.name = "StonehengeRing"
	ring.position = center
	parent.add_child(ring)

	var stone_mat := make_mat(Color(0.52, 0.53, 0.48), 0.92, 0.03)
	var moss_mat := make_mat(Color(0.36, 0.50, 0.34), 0.90, 0.02)
	var angles: Array[float] = [-145.0, -110.0, 110.0, 145.0]
	for deg in angles:
		var rad := deg_to_rad(deg)
		var px := sin(rad) * radius
		var pz := cos(rad) * radius
		var yaw := rad_to_deg(atan2(px, pz))
		add_beveled_box(ring, Vector3(px - cos(rad) * 1.1, 2.2, pz + sin(rad) * 1.1), Vector3(1.1, 5.2, 1.0), stone_mat, Vector3(0.0, yaw, 0.0), 0.14, "stone")
		add_beveled_box(ring, Vector3(px + cos(rad) * 1.1, 2.2, pz - sin(rad) * 1.1), Vector3(1.1, 5.2, 1.0), moss_mat, Vector3(0.0, yaw, 0.0), 0.14, "stone")
		add_beveled_box(ring, Vector3(px, 4.95, pz), Vector3(3.6, 0.95, 1.15), stone_mat, Vector3(0.0, yaw, 0.0), 0.12, "stone")


func _build_druid_spire_monoliths(parent: Node3D, center: Vector3) -> void:
	var druid := Node3D.new()
	druid.name = "AncientDruidMonoliths"
	druid.position = center
	parent.add_child(druid)

	var stone_mat := make_mat(Color(0.46, 0.50, 0.44), 0.90, 0.04)
	var rune_mat := make_mat(Color(0.36, 0.96, 0.52), 0.24, 0.15, Color(0.24, 0.92, 0.42), 1.45)
	for deg in [-125.0, -55.0, 180.0]:
		var rad := deg_to_rad(deg)
		var mx := sin(rad) * 4.9
		var mz := cos(rad) * 4.9
		add_beveled_box(druid, Vector3(mx, 2.2, mz), Vector3(1.15, 5.4, 0.95), stone_mat, Vector3(0.0, deg, 0.0), 0.14, "stone")
		add_beveled_box(druid, Vector3(mx, 2.7, mz), Vector3(0.28, 2.8, 1.02), rune_mat, Vector3(0.0, deg, 0.0), 0.03, "metal")


func _build_summit_grand_windmill_castle(summit_pos: Vector3) -> void:
	var castle := Node3D.new()
	castle.name = "GrandHighlandWindmillCastle"
	castle.position = summit_pos
	_props_root.add_child(castle)

	var stone_mat := make_mat(Color(0.76, 0.74, 0.68), 0.84, 0.04)
	var stone_moss := make_mat(Color(0.54, 0.60, 0.48), 0.88, 0.03)
	var oak_mat := make_mat(Color(0.42, 0.26, 0.14), 0.82, 0.04)
	var thatch_mat := make_mat(Color(0.84, 0.68, 0.26), 0.86, 0.02)
	var sail_mat := make_mat(Color(0.98, 0.95, 0.86), 0.72, 0.0)
	var gold_mat := make_mat(Color(0.98, 0.82, 0.22), 0.24, 0.76, Color(0.98, 0.78, 0.18), 0.35)
	var banner_mat := make_mat(Color(0.18, 0.66, 0.26), 0.70, 0.05)

	var arch_x := 10.6
	var back_z := -14.2

	# Twin flanking stone viaduct turrets & Highland emerald banners
	for side: float in [-1.0, 1.0]:
		var tx := side * arch_x
		add_beveled_box(castle, Vector3(tx, 7.2, back_z), Vector3(4.8, 22.0, 4.8), stone_mat, Vector3.ZERO, 0.55, "stone")
		add_fluted_column(castle, Vector3(tx, 7.2, back_z), 2.55, 22.0, stone_moss, 12, Vector3.ZERO, "stone")
		add_torus(castle, Vector3(tx, 18.2, back_z), 2.85, 0.32, gold_mat, Vector3.ZERO, "metal")
		add_cylinder(castle, Vector3(tx, 22.6, back_z), 0.16, 3.10, 8.2, thatch_mat)
		add_cylinder(castle, Vector3(tx, 27.4, back_z), 0.09, 0.11, 2.6, gold_mat)
		add_beveled_box(castle, Vector3(tx + 1.25 * side, 28.1, back_z), Vector3(2.4, 1.05, 0.14), banner_mat, Vector3.ZERO, 0.04, "cloth")

	# Monumental Curved Highland Stone Archway spanning between the turrets
	add_curved_arch(castle, Vector3(0.0, 10.8, back_z), arch_x * 2.0 - 1.2, 4.8, 2.2, 3.0, stone_mat, Vector3.ZERO, "stone")
	add_curved_arch(castle, Vector3(0.0, 11.4, back_z), arch_x * 2.0 - 0.6, 5.05, 0.44, 3.25, gold_mat, Vector3.ZERO, "metal")

	# Central Monumental Grand Highland Windmill Tower rising behind the archway (visible from Start!)
	var mill_z := back_z - 5.2
	add_cylinder(castle, Vector3(0.0, 10.0, mill_z), 3.6, 5.4, 28.0, stone_mat)
	add_torus(castle, Vector3(0.0, 23.8, mill_z), 3.85, 0.36, oak_mat, Vector3.ZERO, "wood")
	add_ornate_dome(castle, Vector3(0.0, 24.0, mill_z), 3.9, 3.4, thatch_mat, 14, "roof")
	add_cylinder(castle, Vector3(0.0, 29.0, mill_z), 0.14, 0.18, 3.4, gold_mat)
	add_torus(castle, Vector3(0.0, 30.8, mill_z), 1.35, 0.22, gold_mat, Vector3.ZERO, "metal")

	# Rotating Giant Timber & Cream-Canvas Windmill Sails facing +Z toward the climber!
	var hub := Node3D.new()
	hub.name = "GrandWindmillSailHub"
	hub.position = Vector3(0.0, 21.8, mill_z + 4.1)
	castle.add_child(hub)
	_summit_windmill_hub = hub

	add_cylinder(hub, Vector3.ZERO, 0.72, 0.72, 1.8, oak_mat, Vector3(90.0, 0.0, 0.0))
	add_torus(hub, Vector3(0.0, 0.0, 0.85), 0.78, 0.16, gold_mat, Vector3(90.0, 0.0, 0.0), "metal")
	for i in range(4):
		var arm := Node3D.new()
		arm.rotation_degrees.z = float(i) * 90.0 + 18.0
		hub.add_child(arm)
		add_beveled_box(arm, Vector3(0.0, 6.8, 0.45), Vector3(0.46, 13.6, 0.34), oak_mat, Vector3.ZERO, 0.05, "wood")
		add_beveled_box(arm, Vector3(1.15, 7.6, 0.55), Vector3(2.15, 10.8, 0.14), sail_mat, Vector3(0.0, 8.0, 0.0), 0.03, "cloth")

	# Celebratory summit sheep flanking the plaza
	_build_grazing_sheep(castle, Vector3(-9.2, 0.0, -7.8), 42.0, 1.05)
	_build_grazing_sheep(castle, Vector3(9.2, 0.0, -8.2), -38.0, 1.05)


func _build_living_world_scenery(mountain: RefCounted, terrain_mat: Material, chasms: Array = []) -> void:
	# 1. 360-degree distant sculpted emerald horizon mountain ring
	build_mountain_ring(Vector3(0.0, 0.0, -240.0), 410.0, -34.0, 155.0, terrain_mat, 303)

	# 2. Blanket the ENTIRE Front-Facing Mountain Panorama with ~2,200+ 3-Tier LOD Grounded Items!
	if mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 3031,
			"mist_y": -32.0,
			"front_max_z": 22.0,
			"min_clearance": 5.5,
			"building_clearance": 10.0,
			"wildlife_clearance": 6.2,
			"near_tree_count": 135,
			"mid_tree_count": 490,
			"mid_bush_count": 340,
			"mid_rock_count": 210,
			"mid_building_count": 90,
			"far_tree_count": 700,
			"far_rock_count": 225,
			"far_building_count": 95,
			"building_count": 36,
			"wildlife_count": 44,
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

		# Foreground wind-swaying emerald grass, wildflowers, ferns & trail-edge pebbles
		var foliage_rng := RandomNumberGenerator.new()
		foliage_rng.seed = 3039
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, mountain, "grassy", foliage_rng)

		# Menacing thorny bramble spikes lining EVERY carved stone ravine/chasm floor!
		for ch in chasms:
			var c: Vector3 = ch["center"]
			var rx: float = float(ch["rx"])
			var rz: float = float(ch["rz"])
			var pit_floor_y: float = _ground_pos(mountain, c.x, c.z).y
			LivingWorldSceneryKit.spawn_pit_hazard_spikes(
				_props_root,
				Vector3(c.x, pit_floor_y, c.z),
				Vector2(rx * 1.4, rz * 1.4),
				"grassy"
			)

	# 3. Iconic Distant Vista Landmarks ("knoll" emerald highlands vistas & pastoral valley)
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		"knoll",
		{
			"mist_y": -32.0,
			"center_z": -240.0,
		}
	)

	# 4. Spinning wooden windmills anchored on the flanking emerald hills!
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, -64.0, -68.0, -0.35),
		32.0,
		THEME_ID,
		1.45
	)
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, 44.0, -62.0, -0.35),
		-28.0,
		THEME_ID,
		1.38
	)
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, 64.0, -218.0, -0.35),
		-34.0,
		THEME_ID,
		1.52
	)
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, -46.0, -295.0, -0.35),
		26.0,
		THEME_ID,
		1.48
	)

	# 5. 2 Cascading Hillside Waterfalls plunging into the sunlit valley mist!
	var wf1_y := _ground_pos(mountain, 22.0, -138.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(22.0, wf1_y, -138.0),
		maxf(46.0, wf1_y + 34.0),
		4.8,
		-70.0,
		THEME_ID
	)
	var wf2_y := _ground_pos(mountain, -34.0, -275.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(-34.0, wf2_y, -275.0),
		maxf(66.0, wf2_y + 34.0),
		5.4,
		68.0,
		THEME_ID
	)


func _populate_level_ambiance() -> void:
	if not is_instance_valid(_ambiance_root) or not _ambiance_root.has_method("add_follow_particles"):
		return
	_ambiance_root.add_follow_particles({
		"name": "HighlandDandelionPollen",
		"amount": 120,
		"lifetime": 5.8,
		"box_extents": Vector3(26.0, 11.0, 26.0),
		"offset": Vector3(0.0, 5.5, -10.0),
		"direction": Vector3(0.65, 0.25, 0.15),
		"spread": 48.0,
		"velocity_min": 0.55,
		"velocity_max": 1.65,
		"gravity": Vector3(0.12, -0.06, 0.05),
		"scale_min": 0.08,
		"scale_max": 0.20,
		"color": Color(0.98, 0.94, 0.68, 0.82),
		"emission": Color(0.98, 0.90, 0.52),
		"emission_energy": 1.35,
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_03_grassy_knoll",
		"sky_top": Color(0.16, 0.48, 0.86),
		"sky_horizon": Color(0.76, 0.88, 0.86),
		"ground_bottom": Color(0.10, 0.26, 0.16),
		"ground_horizon": Color(0.52, 0.72, 0.54),
		"ground_mist_color": Color(0.62, 0.78, 0.68),
		"mist_upper_y": -18.0,
		"mist_lower_y": -32.0,
		"mist_center_z": -240.0,
		"sun_angle_max": 28.0,
		"sky_energy": 1.05,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.32,
		"cloud_drift_speed": 0.0038,
		"cloud_lit_color": Color(1.0, 0.96, 0.86),
		"cloud_shadow_color": Color(0.32, 0.46, 0.56),
		"cloud_silver_lining": 0.84,
		"sun_azimuth_deg": -32.0,
		"sun_elevation_deg": 32.0,
		"sun_disc_color": Color(1.0, 0.94, 0.74),
		"sun_disc_intensity": 1.8,
		"mie_intensity": 0.20,
		"horizon_haze_color": Color(0.74, 0.84, 0.76),
		"horizon_haze_strength": 0.26,
		"ambient_sky_contrib": 0.72,
		"ambient_color": Color(0.46, 0.64, 0.52),
		"ambient_energy": 0.50,
		"tonemap_exposure": 1.0,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 1.75,
		"ssao_radius": 1.35,
		"fog_enabled": true,
		"fog_color": Color(0.62, 0.76, 0.70),
		"fog_light_energy": 0.96,
		"fog_density": 0.0014,
		"fog_depth_begin": 68.0,
		"fog_depth_end": 540.0,
		"fog_aerial": 0.48,
		"sun_color": Color(1.0, 0.94, 0.80),
		"sun_energy": 1.35,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.03,
		"sun_rot_deg": Vector3(-34.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.45,
		"glow_strength": 0.86,
		"glow_bloom": 0.14,
		"glow_hdr_threshold": 1.08,
		"adjustment_enabled": true,
		"adjustment_brightness": 1.0,
		"adjustment_contrast": 1.08,
		"adjustment_saturation": 1.14,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "grassy", world_env, sun)
