extends "res://scenes/levels/sculpted_level_base.gd"

## Level 3 (Map 2 — YOUNG): Endless Grassy Knoll (Full Continuous 3D Mountain Engine)
## ONE seamless 380m x 520m sunlit emerald highlands mountain massif (build_full_mountain)
## descending into sunlit valley mist (mist_base_y = -32m), blanketed with 2,200+ 3-Tier LOD
## grounded living-world props (cottages, oak trees, wildflowers, boulders, grazing sheep,
## spinning wooden windmills, 2 cascading hillside waterfalls, distant vistas), 4 distinct Acts,
## 4 Checkpoints, carved stone ravines lined with thorny brambles & abyss kill boxes,
## 14m Open-Sky Timber Hay-Lift Elevator, Narrow Railed Headwind Meadow Conveyor,
## Auto-Grounded Hay-Bale Wall Piston, 12m Young Climbable Ivy/Hedge Wall with flush boarding
## step, Spinning Mossy Hay-Log Roller Pit, Crumbling Cobble Bridge Chasm, Narrow Railed
## Tailwind Speed-Boost Grass Ramp + Tipping Stone Seesaw Bridge, EXACTLY 1 rare hard +1 LIFE
## optional Ancient Druid Spire gauntlet, all 5 Young melee weapons, and the Grand Highland
## Windmill & Stone Archway at the 106m Summit!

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

const THEME_ID := "knoll"

var _summit_windmill_hub: Node3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "grassy_knoll",
		"name": "3. Endless Grassy Knoll",
		"subtitle": "Sunlit Emerald Highlands — Rolling meadows, spinning windmills, sheep, stone viaducts & timber elevators!",
		"mascot_name": "Sir Baa-siphus",
		"length_m": 420,
		"height_m": 106,
	}


func _process(delta: float) -> void:
	if is_instance_valid(_summit_windmill_hub):
		_summit_windmill_hub.rotate_z(delta * 0.72)


func _build_level() -> void:
	total_length = 420.0
	total_height = 106.0
	ground_friction = 0.92
	enable_off_path_death = true
	fall_below_path_margin = 16.0
	off_path_death_reason = "ROLLED OFF THE EMERALD KNOLL! BACK TO THE PASTURE!"
	set_abyss_floor_y(-28.0)

	var terrain_cfg := _make_grassy_terrain_cfg()
	var terrain_mat := make_terrain_shader_mat(terrain_cfg)
	terrain_cfg["material"] = terrain_mat

	# =========================================================================
	# 0. FULL CONTINUOUS 3D EMERALD HIGHLANDS MOUNTAIN (380m x 520m Massif)
	#    Built FIRST so _mountain_data is active for Start/Checkpoints/Summit
	#    and O(1) exact ground snapping (mountain.eval_y) across the whole map!
	# =========================================================================
	var path_chains: Array = [
		# Act 1 — Sunlit Meadow Trail to Chasm #1 (y: 0m -> 16m)
		{
			"width": 13.0,
			"waypoints": [
				Vector3(0.0, 0.0, -6.0),
				Vector3(-6.0, 4.5, -22.0),
				Vector3(-12.0, 10.0, -38.0),
				Vector3(-14.0, 16.0, -53.5),
			],
		},
		# Act 2a — Approach from CP1 to 14m Mossy Limestone Cliff (y: 18m -> 24m)
		{
			"width": 12.8,
			"waypoints": [
				Vector3(-14.0, 18.0, -88.0),
				Vector3(-10.0, 21.0, -102.0),
				Vector3(-6.0, 24.0, -114.0),
			],
		},
		# Act 2b — Windmill Ridge from 14m Cliff Top to Chasm #2 (y: 38m -> 43m)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(-6.0, 38.0, -132.0),
				Vector3(2.0, 40.5, -142.0),
				Vector3(10.0, 43.0, -151.5),
			],
		},
		# Act 3a — Switchback from CP2 to 12m Hedgerow Cliff (y: 44m -> 50m)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(10.0, 44.0, -190.0),
				Vector3(18.0, 47.0, -200.0),
				Vector3(24.0, 50.0, -210.0),
			],
		},
		# Act 3b — Upper Pasture from 12m Hedgerow Cliff Top to Chasm #3 (y: 62m -> 69m)
		{
			"width": 12.8,
			"waypoints": [
				Vector3(24.0, 62.0, -228.0),
				Vector3(18.0, 65.5, -238.0),
				Vector3(12.0, 69.0, -248.0),
			],
		},
		# Act 3c — Stonehenge Approach from Chasm #4 to CP3 (y: 73m -> 78m)
		{
			"width": 13.5,
			"waypoints": [
				Vector3(12.0, 73.0, -295.5),
				Vector3(6.5, 75.5, -304.5),
				Vector3(2.0, 78.0, -312.5),
			],
		},
		# Act 4a — Tailwind Speed-Boost Grass Ramp Approach (y: 78m -> 83.5m)
		{
			"width": 13.0,
			"waypoints": [
				Vector3(2.0, 78.0, -323.0),
				Vector3(2.0, 81.2, -332.5),
				Vector3(2.0, 83.5, -340.5),
			],
		},
		# Act 4b — Grand Highland Ascent from CP4 to 106m Summit (y: 85m -> 106m)
		{
			"width": 14.5,
			"waypoints": [
				Vector3(2.0, 85.0, -374.0),
				Vector3(2.0, 95.5, -394.0),
				Vector3(2.0, 106.0, -414.0),
			],
		},
	]

	var secret_spire_center := Vector3(-31.0, 80.6, -316.0)
	var summit_pos := Vector3(2.0, 106.0, -420.0)

	var plateaus: Array = [
		# Start Plaza (clean flat sunlit meadow)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0},
		# Chasm #1 Launch Rim
		{"pos": Vector3(-14.0, 16.0, -54.0), "rx": 8.0, "rz": 4.5, "cliff_transition": 0.22},
		# CP1: Shepherd's Crossing (18m)
		{"pos": Vector3(-14.0, 18.0, -82.0), "rx": 11.0, "rz": 9.0, "cliff_transition": 0.22},
		# Act 2 14m Cliff Lower Waiting Deck & Top Deck
		{"pos": Vector3(-6.0, 24.0, -116.5), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		{"pos": Vector3(-6.0, 38.0, -127.5), "rx": 9.5, "rz": 6.5, "cliff_transition": 0.22},
		# Chasm #2 Launch Rim
		{"pos": Vector3(10.0, 43.0, -151.5), "rx": 8.0, "rz": 4.5, "cliff_transition": 0.22},
		# CP2: Windmill Overlook (44m)
		{"pos": Vector3(10.0, 44.0, -184.0), "rx": 11.5, "rz": 9.5, "cliff_transition": 0.22},
		# Act 3 12m Hedgerow Cliff Lower Deck & Top Deck
		{"pos": Vector3(24.0, 50.0, -213.0), "rx": 8.5, "rz": 5.0, "cliff_transition": 0.22},
		{"pos": Vector3(24.0, 62.0, -223.5), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		# Chasm #3 Launch Rim & Mid-Gorge Ledge (between Chasm #3 and Chasm #4)
		{"pos": Vector3(12.0, 69.0, -249.0), "rx": 8.0, "rz": 4.2, "cliff_transition": 0.22},
		{"pos": Vector3(12.0, 70.0, -271.5), "rx": 8.5, "rz": 4.5, "cliff_transition": 0.22},
		# Chasm #4 Landing Rim
		{"pos": Vector3(12.0, 73.0, -295.5), "rx": 8.5, "rz": 4.8, "cliff_transition": 0.22},
		# CP3: Stonehenge Meadow (78m)
		{"pos": Vector3(2.0, 78.0, -316.0), "rx": 12.0, "rz": 9.5, "cliff_transition": 0.22},
		# Optional Sole Rare +1 Life Ancient Druid Spire (across Chasm #5)
		{"pos": secret_spire_center, "rx": 6.2, "rz": 6.0, "cliff_transition": 0.24},
		# Act 4 Tailwind Launch Rim
		{"pos": Vector3(2.0, 83.5, -341.0), "rx": 8.5, "rz": 4.5, "cliff_transition": 0.22},
		# CP4: Highland Gate (85m)
		{"pos": Vector3(2.0, 85.0, -367.5), "rx": 11.0, "rz": 8.5, "cliff_transition": 0.22},
		# Grand Highland Summit Plaza (106m)
		{"pos": summit_pos, "rx": 14.5, "rz": 13.5},
	]

	var chasms: Array = [
		# Carved Chasm #1 — Twin Horizontal Sliding Stone Bridges (z: -59.0 to -73.4)
		{"center": Vector3(-14.0, 16.0, -66.2), "rx": 16.0, "rz": 7.2, "depth": 34.0},
		# Carved Chasm #2 — Narrow Railed Headwind Meadow Conveyor (z: -156.5 to -175.5)
		{"center": Vector3(10.0, 43.0, -166.0), "rx": 16.0, "rz": 9.5, "depth": 38.0},
		# Carved Chasm #3 — Spinning Mossy Hay-Log Roller Pit (z: -253.6 to -267.2)
		{"center": Vector3(12.0, 69.0, -260.4), "rx": 15.5, "rz": 6.8, "depth": 40.0},
		# Carved Chasm #4 — Crumbling Cobble Bridge Chasm (z: -276.6 to -291.4)
		{"center": Vector3(12.0, 70.5, -284.0), "rx": 15.5, "rz": 7.4, "depth": 40.0},
		# Carved Chasm #5 — Optional Ancient Druid Spire +1 Life Chasm (x: -10.0 to -24.8)
		{"center": Vector3(-16.5, 78.0, -316.0), "rx": 7.4, "rz": 7.6, "depth": 36.0},
		# Carved Chasm #6 — Act 4 Tailwind Launch & Tipping Stone Seesaw Ravine (z: -346.1 to -358.9)
		{"center": Vector3(2.0, 84.0, -352.5), "rx": 15.0, "rz": 6.4, "depth": 42.0},
	]

	var mountain_cfg := terrain_cfg.duplicate()
	mountain_cfg["name"] = "EndlessGrassyKnollMountain"
	mountain_cfg["bounds_min"] = Vector2(-190.0, -490.0)
	mountain_cfg["bounds_max"] = Vector2(190.0, 30.0)
	mountain_cfg["grid_x"] = 152
	mountain_cfg["grid_z"] = 224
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
	# 1. START VISTA PLAZA (0, 0, 0) — Clean sightline up the sunlit knoll!
	# =========================================================================
	var start_cfg := terrain_cfg.duplicate()
	start_cfg["pad_color"] = Color(0.30, 0.60, 0.24)
	start_cfg["opening_sign"] = "SUNLIT EMERALD HIGHLANDS!\nCLIMB THE KNOLL TO THE GRAND WINDMILL!"
	build_start_plaza(start_cfg)

	# =========================================================================
	# 2. ACT 1 — SUNLIT MEADOW TRAIL (y: 0m -> 18m)
	# =========================================================================
	# Weapon 1: Slap Stick right along the opening meadow bend
	_spawn_melee_weapon(_ground_pos(mountain, -5.2, -20.5), "slap_stick")

	# Grazing sheep flanking the opening meadow + first Rabid Badger biter pack
	_build_grazing_sheep(_props_root, _ground_pos(mountain, 8.8, -15.5, -0.04), -35.0, 1.0)
	_build_grazing_sheep(_props_root, _ground_pos(mountain, -14.2, -25.0, -0.04), 48.0, 0.92)
	_build_grazing_sheep(_props_root, _ground_pos(mountain, 6.2, -33.5, -0.04), -110.0, 1.05)

	_spawn_highland_badger(0, _ground_pos(mountain, -10.2, -31.0), 3.4, 1)
	_spawn_highland_badger(1, _ground_pos(mountain, -13.5, -41.5), 3.6, 2)

	# Carved Chasm #1 spanned by Twin Horizontal Sliding Stone Bridges
	var bridge_size := Vector3(5.6, 0.55, 4.8)
	var bridge_a := MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(-14.0, 16.3, -63.2),
		4.0,
		bridge_size,
		PlatformThemeFactory.make_deck_visual(THEME_ID, bridge_size, Color(0.66, 0.64, 0.56)),
		{"name": "Chasm1_SlidingStoneBridge_A", "speed": 2.5, "pause_sec": 0.55, "phase": 0.0}
	)
	var bridge_b := MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(-14.0, 16.9, -69.2),
		4.0,
		bridge_size,
		PlatformThemeFactory.make_deck_visual(THEME_ID, bridge_size, Color(0.66, 0.64, 0.56)),
		{"name": "Chasm1_SlidingStoneBridge_B", "speed": 2.5, "pause_sec": 0.55, "phase": 3.14}
	)
	register_moving_platform(bridge_a)
	register_moving_platform(bridge_b)
	spawn_sign(_course_root, _ground_pos(mountain, -19.2, -54.0), "SLIDING STONE VIADUCT!\nTIME THE CROSSING OVER THE RAVINE!", 20.0)

	# Checkpoint 1: Shepherd's Crossing (18m)
	add_checkpoint_plaza(1, "20% — SHEPHERD'S CROSSING", Vector3(-14.0, 18.0, -82.0), {
		"radius_x": 11.0,
		"radius_z": 9.0,
		"progress": 0.20,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA! SPLENDID FOOTWORK ACROSS THE RAVINE — TIMBER LIFT AHEAD!",
		"cheer_quotes": [
			"BAAA! SPLENDID FOOTWORK ACROSS THE RAVINE — TIMBER LIFT AHEAD!",
			"FRESH HIGHLAND CLOVER MAKES FOR LEGENDARY TRACTION!",
			"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
		],
		"sign_text": "SHEPHERD'S CROSSING (18m)\nTHE TIMBER HAY-LIFT AWAITS!",
	})

	# Weapon 2: Thorny Vine Staff on CP1 edge
	_spawn_melee_weapon(_ground_pos(mountain, -8.5, -81.0), "vine_staff")

	# =========================================================================
	# 3. ACT 2 — WINDMILL RIDGE & OPEN-SKY TIMBER LIFT (y: 18m -> 44m)
	# =========================================================================
	# 14m Crisp Sheer Mossy Limestone Cliff
	var cliff1_cfg := terrain_cfg.duplicate()
	cliff1_cfg["name"] = "Act2_14mMossyLimestoneCliff"
	cliff1_cfg["seed"] = 3211
	cliff1_cfg["lower_terrace_depth"] = 8.0
	cliff1_cfg["buttress_width"] = 8.5
	build_sheer_cliff(
		Vector3(-6.0, 24.0, -121.0),
		Vector3(-6.0, 38.0, -122.2),
		16.0,
		10.5,
		terrain_mat,
		cliff1_cfg
	)

	# Flush mossy stone/timber boarding lip at cliff top (0.6m clear of lift deck)
	var lip_mat := make_mat(Color(0.32, 0.58, 0.24), 0.84, 0.02)
	add_box(_course_root, Vector3(-6.0, 37.91, -121.7), Vector3(6.8, 0.30, 1.4), lip_mat, Vector3.ZERO, true)

	# 14m Open-Sky Timber Hay-Lift Elevator (ZERO top bar, clean clearance!)
	var lower_terrace_y := 24.0
	var upper_terrace_y := 38.0
	var elev_size := Vector3(5.6, 0.55, 5.0)
	var elev_origin_y := lower_terrace_y + elev_size.y * 0.5 + 0.04
	var elev_travel_h := upper_terrace_y - lower_terrace_y
	var elev_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, elev_size, Color(0.86, 0.68, 0.28))
	var hay_elevator := MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(-6.0, elev_origin_y, -117.9),
		elev_travel_h,
		elev_size,
		elev_vis,
		{
			"name": "OpenSkyTimberHayLift",
			"speed": 2.9,
			"pause_sec": 1.15,
			"phase": 0.0,
		}
	)
	register_moving_platform(hay_elevator)
	spawn_sign(_course_root, _ground_pos(mountain, -11.5, -116.5), "OPEN-SKY TIMBER HAY-LIFT!\nEXPRESS RIDE UP WINDMILL RIDGE!", 22.0)

	# Highland Ram Charger patrolling Windmill Ridge
	var ridge_ram := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		_ground_pos(mountain, 2.5, -139.0, 0.05),
		THEME_ID,
		{"name": "Highland Ram Charger", "detect_radius": 13.0, "melee_hp": 2}
	)
	register_monster(ridge_ram)

	# Auto-Grounded Hay-Bale Wall Piston on Windmill Ridge (ground_fn + auto_pedestal!)
	var hay_piston := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		_ground_pos(mountain, 9.2, -145.5, 1.15),
		Vector3(-1.0, 0.0, 0.0),
		4.8,
		Vector3(2.2, 2.0, 0.9),
		THEME_ID,
		{
			"name": "WindmillRidge_HayBalePiston",
			"ground_fn": Callable(mountain, "eval_y"),
			"auto_pedestal": true,
			"recess_duration": 1.35,
			"warn_duration": 0.55,
			"knock_speed": 15.0,
		}
	)
	register_moving_platform(hay_piston)

	# Narrow Railed Headwind Meadow Conveyor (+Z headwind, mode="slow", add_side_rails=true)
	# spanning directly over Carved Chasm #2!
	var headwind_conv := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(10.0, 43.25, -166.0),
		Vector3(4.2, 0.55, 20.5),
		Vector3(0.0, 0.0, 1.0),
		3.8,
		THEME_ID,
		{
			"name": "Chasm2_HeadwindMeadowConveyor",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(headwind_conv)
	spawn_sign(_course_root, _ground_pos(mountain, 4.6, -151.5), "HIGHLAND HEADWIND CONVEYOR!\nLEAN FORWARD AGAINST THE GALE!", -18.0)

	# Checkpoint 2: Windmill Overlook (44m)
	add_checkpoint_plaza(2, "42% — WINDMILL OVERLOOK", Vector3(10.0, 44.0, -184.0), {
		"radius_x": 11.5,
		"radius_z": 9.5,
		"progress": 0.42,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA-VO! FEEL THAT HIGHLAND BREEZE — THE HEDGEROW CLIFF RISES NEXT!",
		"cheer_quotes": [
			"BAAA-VO! FEEL THAT HIGHLAND BREEZE — THE HEDGEROW CLIFF RISES NEXT!",
			"LOOK BACK OVER THE SPINNING WINDMILLS & GOLDEN MEADOWS!",
			"NOT A SINGLE HAY BALE OR HEADWIND CAN STOP YOU!",
		],
		"sign_text": "WINDMILL OVERLOOK (44m)\nTURN AROUND FOR THE VALLEY VIEW!",
	})

	# Weapon 3: Toy Katana on CP2 edge
	_spawn_melee_weapon(_ground_pos(mountain, 15.5, -183.5), "toy_katana")

	# =========================================================================
	# 4. ACT 3 — HEDGEROW CLIFF, SPINNING HAY-LOG GORGE & DRUID SPIRE
	#    (y: 44m -> 78m)
	# =========================================================================
	# 12m Crisp Sheer Hedgerow Cliff
	var cliff2_cfg := terrain_cfg.duplicate()
	cliff2_cfg["name"] = "Act3_12mHedgerowCliff"
	cliff2_cfg["seed"] = 3321
	cliff2_cfg["lower_terrace_depth"] = 7.0
	cliff2_cfg["buttress_width"] = 8.0
	build_sheer_cliff(
		Vector3(24.0, 50.0, -217.5),
		Vector3(24.0, 62.0, -218.7),
		16.0,
		9.0,
		terrain_mat,
		cliff2_cfg
	)

	# 12m Young Climbable Ivy/Hedge Wall pulled cleanly proud of the cliff toe (z = -215.85)
	# with bottom at 50.35m (zero bottom terrain clipping!) + flush timber/stone boarding step + top lip!
	var hedge_lower_y := 50.0
	var hedge_upper_y := 62.0
	var hedge_bot_y := hedge_lower_y + 0.35
	var hedge_top_y := hedge_upper_y + 0.40
	var hedge_height := hedge_top_y - hedge_bot_y
	var hedge_center_y := (hedge_bot_y + hedge_top_y) * 0.5
	var hedge_climb_wall := AdvancedObstacleKit.spawn_young_climb_wall(
		_hazards_root,
		Vector3(24.0, hedge_center_y, -215.85),
		7.2,
		hedge_height,
		Vector3(0.0, 0.0, 1.0),
		THEME_ID,
		{"name": "Act3_YoungIvyHedgeWall"}
	)
	register_moving_platform(hedge_climb_wall)

	# Flush timber/stone boarding step at base of ivy wall + mossy top step-off lip
	var board_timber_mat := make_mat(Color(0.44, 0.29, 0.16), 0.78, 0.04)
	var board_stone_mat := make_mat(Color(0.48, 0.50, 0.44), 0.86, 0.04)
	add_box(_course_root, Vector3(24.0, hedge_lower_y + 0.0, -215.40), Vector3(7.8, 0.60, 2.6), board_timber_mat, Vector3.ZERO, true)
	add_box(_course_root, Vector3(24.0, hedge_lower_y - 0.10, -213.85), Vector3(7.4, 0.48, 0.7), board_stone_mat, Vector3.ZERO, true)
	add_box(_course_root, Vector3(24.0, 61.89, -217.45), Vector3(7.6, 0.30, 3.2), lip_mat, Vector3.ZERO, true)
	spawn_sign(_course_root, _ground_pos(mountain, 18.8, -213.0), "HOLD [RMB] ON THE IVY HEDGE\nTO CLIMB STRAIGHT UP THE CLIFF!", 24.0)

	# Weapon 4: Oak Mallet on the upper pasture before the Spinning Hay-Log Gorge
	_spawn_melee_weapon(_ground_pos(mountain, 18.5, -236.5), "oak_mallet")

	# Carved Chasm #3 (Spinning Mossy Hay-Log Roller Pit) spanned directly by cylindrical RollerPlatform
	var roller_r := 1.15
	var roller_len := 14.8
	var hay_log_roller := MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(12.0, 68.25, -260.4),
		roller_r,
		roller_len,
		PlatformThemeFactory.make_roller_visual(THEME_ID, roller_r, roller_len),
		{"name": "Chasm3_SpinningHayLogRoller", "spin_speed": 2.0, "push_speed": 5.5}
	)
	register_moving_platform(hay_log_roller)
	spawn_sign(_course_root, _ground_pos(mountain, 6.8, -249.0), "SPINNING MOSSY HAY-LOG!\nKEEP YOUR BALANCE OVER THE PIT!", -18.0)

	# Carved Chasm #4 (Crumbling Cobble Bridge Chasm) — 3 crumbling cobble platforms
	var cobble_size := Vector3(4.4, 0.48, 3.6)
	var cobble_positions: Array[Vector3] = [
		Vector3(12.0, 70.8, -278.4),
		Vector3(10.2, 71.4, -283.6),
		Vector3(13.2, 72.1, -288.8),
	]
	for i in range(cobble_positions.size()):
		var c_tile := MovingPlatformKit.spawn_crumbling_tile(
			_hazards_root,
			cobble_positions[i],
			cobble_size,
			PlatformThemeFactory.make_deck_visual(THEME_ID, cobble_size, Color(0.72, 0.68, 0.58)),
			{"name": "Chasm4_CrumblingCobble_%d" % i, "crumble_delay": 1.45, "reform_delay": 3.5}
		)
		register_moving_platform(c_tile)

	# Eagle Swooper & Shepherd Lobber defending the Stonehenge approach
	var eagle_swooper := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(8.0, 84.5, -302.0),
		THEME_ID,
		{"name": "Highland Eagle Swooper", "orbit_radius": 6.5, "detect_radius": 18.0, "melee_hp": 1}
	)
	register_monster(eagle_swooper)

	var boulder_mat := make_mat(Color(0.50, 0.49, 0.45), 0.88, 0.03)
	var lobber_boulder_pos := _ground_pos(mountain, 16.5, -303.5, 0.65)
	add_sculpted_rock(_props_root, lobber_boulder_pos, 2.2, boulder_mat, 34, Vector3(1.15, 0.85, 1.15))
	var shepherd_lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		lobber_boulder_pos + Vector3(0.0, 1.75, 0.0),
		THEME_ID,
		{"name": "Shepherd Acorn Lobber", "detect_radius": 24.0, "throw_interval": 3.4, "melee_hp": 2}
	)
	register_monster(shepherd_lobber)

	# Checkpoint 3: Stonehenge Meadow (78m)
	add_checkpoint_plaza(3, "70% — STONEHENGE MEADOW", Vector3(2.0, 78.0, -316.0), {
		"radius_x": 12.0,
		"radius_z": 9.5,
		"progress": 0.70,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "BAAA-RILLIANT! LEGEND SPEAKS OF A +1 LIFE ON THE DRUID SPIRE TO YOUR LEFT!",
		"cheer_quotes": [
			"BAAA-RILLIANT! LEGEND SPEAKS OF A +1 LIFE ON THE DRUID SPIRE TO YOUR LEFT!",
			"ANCIENT MEGALITHS WATCH OVER YOUR HIGHLAND CLIMB!",
			"ONE FINAL TAILWIND RAMP TO THE GRAND WINDMILL SUMMIT!",
		],
		"sign_text": "STONEHENGE MEADOW (78m)\nDRUID SPIRE SECRET TO THE LEFT!",
	})
	_build_stonehenge_ring(_props_root, Vector3(2.0, 78.0, -316.0), 11.2)

	# Weapon 5: Golden Frying Pan on CP3 edge (all 5 Young melee weapons now placed!)
	_spawn_melee_weapon(_ground_pos(mountain, 8.5, -315.0), "frying_pan")

	# --- THE SOLE RARE +1 LIFE SECRET: Ancient Druid Spire across Carved Chasm #5 ---
	var druid_step_size := Vector3(3.0, 0.45, 3.0)
	var druid_hops: Array[Vector3] = [
		Vector3(-11.4, 78.7, -316.0),
		Vector3(-16.5, 79.5, -316.0),
		Vector3(-21.6, 80.2, -316.0),
	]
	for i in range(druid_hops.size()):
		var step_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, druid_step_size, Color(0.86, 0.64, 0.24))
		var step_tile := MovingPlatformKit.spawn_crumbling_tile(
			_hazards_root,
			druid_hops[i],
			druid_step_size,
			step_vis,
			{
				"name": "DruidSpire_SteppingStone_%d" % i,
				"crumble_delay": 1.25,
				"reform_delay": 3.8,
			}
		)
		register_moving_platform(step_tile)

	var druid_guardian := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		secret_spire_center + Vector3(1.8, 0.05, 0.0),
		THEME_ID,
		{"name": "Druid Spire Ram Guardian", "detect_radius": 11.5, "melee_hp": 2}
	)
	register_monster(druid_guardian)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		secret_spire_center + Vector3(-2.6, 0.05, 0.0),
		_player_node,
		{
			"name": "OneUp_AncientDruidSpire",
			"claim_reason": "ANCIENT DRUID SPIRE +1 LIFE!",
			"beacon_height": 30.0,
		}
	)
	register_one_up(rare_one_up)
	_build_druid_spire_monoliths(_props_root, secret_spire_center)
	add_safe_zone_box(AABB(Vector3(-39.0, 75.0, -324.0), Vector3(32.0, 14.0, 16.0)))

	# =========================================================================
	# 5. ACT 4 — HIGHLAND SUMMIT & GRAND WINDMILL CASTLE (y: 78m -> 106m)
	# =========================================================================
	# Narrow Railed Tailwind Speed-Boost Grass Ramp (-Z tailwind, mode="boost", add_side_rails=true)
	var tailwind_ramp := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(2.0, 83.75, -337.0),
		Vector3(4.2, 0.55, 16.0),
		Vector3(0.0, 0.0, -1.0),
		6.2,
		THEME_ID,
		{
			"name": "Act4_TailwindSpeedBoostRamp",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(tailwind_ramp)
	spawn_sign(_course_root, _ground_pos(mountain, -3.2, -328.5), "TAILWIND SPEED-BOOST RAMP!\nLAUNCH ONTO THE STONE SEESAW!", 18.0)

	# Tipping Stone Seesaw Bridge spanning Carved Chasm #6
	var seesaw_size := Vector3(5.2, 0.52, 13.0)
	var stone_seesaw := MovingPlatformKit.spawn_seesaw(
		_hazards_root,
		Vector3(2.0, 84.15, -352.5),
		seesaw_size,
		PlatformThemeFactory.make_deck_visual(THEME_ID, seesaw_size, Color(0.62, 0.60, 0.54)),
		{
			"name": "Act4_TippingStoneSeesaw",
			"tilt_axis": "x",
			"max_angle_deg": 24.0,
			"tilt_speed": 2.4,
			"restore_speed": 1.8,
		}
	)
	register_moving_platform(stone_seesaw)

	# Checkpoint 4: Highland Gate (85m)
	add_checkpoint_plaza(4, "86% — HIGHLAND GATE", Vector3(2.0, 85.0, -367.5), {
		"radius_x": 11.0,
		"radius_z": 8.5,
		"progress": 0.86,
		"material": terrain_mat,
		"path_color": terrain_cfg["path_color"],
		"shoulder_color": terrain_cfg["shoulder_color"],
		"slope_color": terrain_cfg["slope_color"],
		"cliff_color": terrain_cfg["cliff_color"],
		"mascot_name": "Sir Baa-siphus",
		"mascot_accent": Color(0.42, 0.86, 0.30),
		"mascot_quote": "ALMOST AT THE CROWN! THE GRAND WINDMILL CASTLE TOWERS RIGHT ABOVE!",
		"cheer_quotes": [
			"ALMOST AT THE CROWN! THE GRAND WINDMILL CASTLE TOWERS RIGHT ABOVE!",
			"ONE FINAL HIGHLAND SPRINT TO ETERNAL MEADOW GLORY!",
		],
		"sign_text": "HIGHLAND GATE (85m)\nGRAND WINDMILL SUMMIT STRAIGHT AHEAD!",
	})

	# Grand Highland Summit Plaza (106m)
	build_summit_plaza(summit_pos, {
		"radius_x": 14.5,
		"radius_z": 13.5,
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
		"summit_sign_text": "KING OF THE HIGHLANDS!\n106m ENDLESS GRASSY KNOLL CONQUERED!",
		"summit_mascot_quote": "BAAA-GNIFICENT! I HEREBY KNIGHT THEE CHAMPION OF THE EMERALD HIGHLANDS!",
	})

	# =========================================================================
	# 6. GRAND HIGHLAND WINDMILL & STONE ARCHWAY + LIVING WORLD SCENERY + FX
	# =========================================================================
	_build_summit_grand_windmill_castle(summit_pos)
	_build_living_world_scenery(mountain, terrain_mat, chasms)
	_populate_level_ambiance()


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
	build_mountain_ring(Vector3(0.0, 0.0, -210.0), 385.0, -34.0, 155.0, terrain_mat, 303)

	# 2. Blanket the ENTIRE Front-Facing Mountain Panorama with ~2,200+ 3-Tier LOD Grounded Items!
	#    Grounded cottages, oak trees, bushes, boulders, sheep/wildlife, windmills, solid colliders!
	if mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 3031,
			"mist_y": -32.0,
			"front_max_z": 20.0,
			"min_clearance": 5.2,
			"building_clearance": 9.5,
			"wildlife_clearance": 6.0,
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
			"center_z": -210.0,
		}
	)

	# 4. Spinning wooden windmills anchored on the flanking Act 1 & Act 2 hillsides!
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, -36.0, -34.0, -0.35),
		32.0,
		THEME_ID,
		1.45
	)
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, 34.0, -52.0, -0.35),
		-28.0,
		THEME_ID,
		1.38
	)
	LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
		_props_root,
		_ground_pos(mountain, -30.0, -144.0, -0.35),
		26.0,
		THEME_ID,
		1.50
	)

	# 5. 2 Cascading Hillside Waterfalls plunging into the sunlit valley mist!
	var wf1_y := _ground_pos(mountain, 18.0, -124.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(18.0, wf1_y, -124.0),
		maxf(46.0, wf1_y + 34.0),
		4.8,
		-70.0,
		THEME_ID
	)
	var wf2_y := _ground_pos(mountain, -14.0, -236.0).y
	LivingWorldSceneryKit.spawn_cascading_waterfall(
		_props_root,
		Vector3(-14.0, wf2_y, -236.0),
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
		"mist_center_z": -210.0,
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
