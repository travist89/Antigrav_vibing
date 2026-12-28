extends "res://scenes/levels/sculpted_level_base.gd"

## Pilot Map 2: Level 3 — San Francisco Lombard Climb
## Built on SculptedLevelBase with ONE seamless 380m x 484m continuous sunlit
## California daytime San Francisco Bay-Hill mountain heightfield (`build_full_mountain`)
## + ~2,200+ grounded 3-Tier LOD city-hill scenery items (`populate_entire_mountain_world`)
## + Iconic Bay & City Horizon Landmarks (`spawn_distant_vista_landmarks`).
## Features Lombard hairpins, 10m safe-intro Brass Swing-Hook wall, 16m open-sky
## Street-Lift Elevator cliff, Cable-Car conveyors & wall-pistons, carved Bay Fog
## Carousel Chasm, 16m Golden Gate Pylon Hook Wall, 1 truly rare & challenging +1 Life
## via a 3-hook aerial swing-climb over a sheer drop, 4-block Rhythm Phase-Bridge +
## Overhead Pendulum, and Twin Golden Gate Summit Towers!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")

const THEME_ID := "san_francisco"

const SF_PATH_COLOR := Color(0.23, 0.24, 0.28)
const SF_STRIPE_COLOR := Color(0.96, 0.78, 0.16)
const SF_SHOULDER_COLOR := Color(0.68, 0.65, 0.60)
const SF_SLOPE_COLOR := Color(0.24, 0.42, 0.28)
const SF_CLIFF_COLOR := Color(0.46, 0.33, 0.27)
const SF_STRATA_COLOR := Color(0.60, 0.44, 0.35)
const GOLDEN_GATE_RED := Color(0.80, 0.21, 0.14)
const LAMP_AMBER := Color(1.0, 0.82, 0.44)

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -440.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 44.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 112.0, -356.0)

var _mountain: RefCounted = null
var _chasms: Array = []
var _terrain_mat: Material = null
var _gg_red_mat: StandardMaterial3D = null
var _steel_dark_mat: StandardMaterial3D = null
var _brass_mat: StandardMaterial3D = null
var _lamp_glow_mat: StandardMaterial3D = null
var _beacon_red_mat: StandardMaterial3D = null
var _brick_mat: StandardMaterial3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "san_francisco",
		"name": "1. San Francisco Lombard Climb",
		"subtitle": "Sunlit California Bay Lombard switchbacks & Golden Gate pylon swing-climbs — 112m to the Sky-Bridge!",
		"mascot_name": "Sourdough Sam",
		"length_m": 360,
		"height_m": 112,
	}


func _build_level() -> void:
	total_length = 360.0
	total_height = 112.0
	ground_friction = 0.90
	fall_below_path_margin = 18.0
	off_path_death_reason = "CURBED OFF LOMBARD! LOST IN THE BAY FOG!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 484m Continuous Daytime San Francisco Bay-Hill Massif
	_build_continuous_sf_mountain()

	# 1. Start Vista Plaza at (0, 0, 0) — 100% clean, facing the Golden Gate Sky-Bridge Summit!
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.32, 0.33, 0.37),
		"opening_sign": "SAN FRANCISCO LOMBARD CLIMB!\nADULT 3RD LEG: RMB GRAB HOOKS, WASD SWING, SPACE LAUNCH!",
	}))
	_build_start_plaza_trim()

	# 2. Act 1 — Lombard Hairpin & Safe 10m Swing-Hook Wall -> Checkpoint 1 (y = 22m)
	_build_act_1_lombard_and_intro_hooks()

	# 3. Act 2 — 16m Open-Sky Street-Lift Cliff + Cable-Car Conveyors -> Checkpoint 2 (y = 48m)
	_build_act_2_street_lift_and_cable_cars()

	# 4. Act 3 — Bay Fog Carousel Chasm + 16m Golden Gate Pylon Hook Wall + Hard 3-Hook +1 Life -> CP3 (y = 76m)
	_build_act_3_fog_chasm_and_pylon_climb()

	# 5. Act 4 — Sky-Bridge Finale (Pusher, Swooper, 4-Block Rhythm Bridge, Pendulum) -> Summit (y = 112m)
	_build_act_4_golden_gate_finale()

	# 6. Global Landmark: Illuminated Golden Gate Sky-Bridge Towers crowning Summit Plaza (grounded!)
	_build_golden_gate_skybridge_landmark(SUMMIT_POS)

	# 7. Dense Grounded Daytime Bay City World (~2,200+ 3-Tier LOD items + Bay Landmarks)
	_build_living_bay_city_scenery()


func _init_shared_materials() -> void:
	_terrain_mat = make_terrain_shader_mat({
		"terrain_pattern": 1,
		"roughness": 0.86,
		"metallic": 0.04,
		"terrain_detail_scale": 0.62,
		"terrain_bump": 1.0,
		"terrain_accent": Color(0.76, 0.72, 0.66),
		"cliff_color": SF_CLIFF_COLOR,
	})
	_gg_red_mat = make_mat(GOLDEN_GATE_RED, 0.42, 0.58)
	_steel_dark_mat = make_mat(Color(0.16, 0.18, 0.22), 0.40, 0.76)
	_brass_mat = make_mat(Color(0.92, 0.74, 0.28), 0.28, 0.82)
	_lamp_glow_mat = make_mat(Color(1.0, 0.90, 0.62), 0.15, 0.0, LAMP_AMBER, 3.2)
	_beacon_red_mat = make_mat(Color(1.0, 0.24, 0.14), 0.15, 0.0, Color(1.0, 0.22, 0.12), 4.2)
	_brick_mat = make_mat(Color(0.56, 0.27, 0.22), 0.84, 0.05)


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": SF_PATH_COLOR,
		"path_stripe_color": SF_STRIPE_COLOR,
		"shoulder_color": SF_SHOULDER_COLOR,
		"slope_color": SF_SLOPE_COLOR,
		"cliff_color": SF_CLIFF_COLOR,
		"strata_color": SF_STRATA_COLOR,
		"guard_curb_height": 0.34,
		"wing_extent": 48.0,
		"abyss_drop": 38.0,
	}
	for k in extra.keys():
		cfg[k] = extra[k]
	return cfg


func _eval_mountain_y(x: float, z: float) -> float:
	if _mountain != null and _mountain.has_method("eval_y"):
		return float(_mountain.call("eval_y", x, z))
	return sample_surface_y(x, z)


func _build_start_plaza_trim() -> void:
	# Clean SF granite curb edging along the outer E/W borders of StartPlazaDeck (x = ±8.88)
	# and brick-and-brass overlook corner bollards at the south edge — zero overlap with
	# the central spawn lane, opening sign (8.2, -6.8), or streetlamps (-8.2, -6.5 / 8.2, 5.5).
	var curb_mat := make_mat(SF_SHOULDER_COLOR, 0.80, 0.04)
	for sx in [-8.88, 8.88]:
		add_beveled_box(_props_root, Vector3(sx, 0.12, 0.0), Vector3(0.24, 0.24, 15.6), curb_mat, Vector3.ZERO, 0.04)
	for sx in [-8.4, 8.4]:
		add_beveled_box(_props_root, Vector3(sx, 0.48, 7.55), Vector3(0.65, 0.96, 0.65), _brick_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.00, 7.55), Vector3(0.76, 0.10, 0.76), _brass_mat, Vector3.ZERO, 0.02)


# ==============================================================================
# CONTINUOUS 380m x 484m DAYTIME SAN FRANCISCO BAY-HILL HEIGHTFIELD
# ==============================================================================

func _build_continuous_sf_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Winding Lombard brick hairpin climbing east (+X) then north to 10m Hook Wall base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(11.0, 3.2, -21.0),
				Vector3(28.0, 7.2, -31.0),
				Vector3(27.5, 10.2, -45.0),
				Vector3(18.0, 12.0, -52.0),
			],
		},
		# Act 2A: Approach road curving west from Checkpoint 1 to Street-Lift Waiting Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(18.0, 22.0, -73.0),
				Vector3(6.0, 24.0, -82.0),
				Vector3(-6.0, 26.0, -86.5),
			],
		},
		# Act 2B: Narrow uphill approach from Trolley Battle Plaza -> CP2 Chinatown Terrace
		# (Player MUST cross the narrow Headwind Treadmill Bridge over the carved Cable-Car Pit
		#  between Street-Lift Top Deck z=-105.5 and Battle Plaza z=-119.5 — zero walking around it!)
		{
			"width": 10.5,
			"waypoints": [
				Vector3(-12.0, 43.0, -128.0),
				Vector3(-14.0, 45.6, -133.5),
				Vector3(-14.0, 48.0, -138.0),
			],
		},
		# Act 3: Switchback climbing east from Chasm Landing to 16m Golden Gate Pylon Base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(-14.0, 51.0, -172.0),
				Vector3(-2.0, 55.4, -180.0),
				Vector3(10.0, 60.0, -184.0),
			],
		},
		# Act 4A: Wide Sky-Bridge Approach from Telegraph Hill CP3 -> Phase Bridge Staging Deck
		{
			"width": 12.2,
			"waypoints": [
				Vector3(10.0, 76.0, -207.0),
				Vector3(4.2, 80.2, -217.5),
				Vector3(0.0, 84.0, -228.0),
			],
		},
		# Act 4B: Landing Ramp from Rhythm Bridge -> Checkpoint 4 Tower Plaza
		{
			"width": 12.4,
			"waypoints": [
				Vector3(0.0, 88.0, -251.0),
				Vector3(0.0, 92.2, -261.5),
				Vector3(0.0, 96.0, -272.0),
			],
		},
		# Act 4C: Final Golden Gate Sky-Bridge Ramp from Boost Landing Deck -> Summit Plaza
		# (CP4 exits directly onto the Narrow Tailwind Boost Treadmill Runway launching over a carved pit!)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(0.0, 95.5, -311.0),
				Vector3(0.0, 103.8, -328.5),
				Vector3(0.0, 112.0, -346.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0, zero sub-ground clipping)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 Hook Catch Terrace (bottom of 10m Hook Cliff)
		{"pos": Vector3(18.0, 12.0, -52.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# Checkpoint 1 — Fisherman's Overlook (top of 10m Hook Cliff)
		{"pos": Vector3(18.0, 22.0, -67.0), "rx": 10.5, "rz": 9.2, "cliff_transition": 0.22},
		# Act 2 Street-Lift Waiting Deck (bottom of 16m Street-Lift Cliff)
		{"pos": Vector3(-6.0, 26.0, -86.5), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Act 2 Street-Lift Top Deck (launch ledge for the Narrow Headwind Treadmill Pit Bridge!)
		{"pos": Vector3(-6.0, 42.0, -99.5), "rx": 9.2, "rz": 6.0, "cliff_transition": 0.22},
		# Act 2 Battle Plaza (landing ledge of the Headwind Treadmill Bridge + Trolley Bull arena)
		{"pos": Vector3(-10.0, 42.6, -125.5), "rx": 10.5, "rz": 6.2, "cliff_transition": 0.22},
		# Checkpoint 2 — Chinatown Terrace
		{"pos": Vector3(-14.0, 48.0, -142.0), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Act 3 Bay Fog Chasm Landing Terrace
		{"pos": Vector3(-14.0, 51.0, -170.0), "rx": 8.5, "rz": 6.8, "cliff_transition": 0.22},
		# Act 3 Golden Gate Pylon Base Staging Terrace (bottom of 16m Pylon Cliff)
		{"pos": Vector3(10.0, 60.0, -184.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Checkpoint 3 — Telegraph Hill Plaza (top of 16m Pylon Cliff)
		{"pos": Vector3(10.0, 76.0, -200.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 3 Optional High +1 Life Secret Balcony (reached ONLY via 3-hook aerial swing-climb!)
		{"pos": Vector3(36.5, 84.5, -199.0), "rx": 5.6, "rz": 5.4, "cliff_transition": 0.20},
		# Act 4 Phase Bridge Staging Deck
		{"pos": Vector3(0.0, 84.0, -228.0), "rx": 8.5, "rz": 6.2, "cliff_transition": 0.22},
		# Act 4 Phase Bridge Landing Deck
		{"pos": Vector3(0.0, 88.0, -254.0), "rx": 8.2, "rz": 5.5, "cliff_transition": 0.22},
		# Checkpoint 4 — Golden Gate Tower Plaza (launch ledge for Tailwind Boost Treadmill Runway!)
		{"pos": Vector3(0.0, 96.0, -276.0), "rx": 11.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 4C Boost Landing Deck (across the 4.8m spiked pit jump from the Boost Treadmill Runway)
		{"pos": Vector3(0.0, 95.5, -307.0), "rx": 8.5, "rz": 5.2, "cliff_transition": 0.22},
		# Golden Gate Sky-Bridge Summit Plaza
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	_chasms = [
		# Act 2B Cable-Car Headwind Trench (between Street-Lift Top z=-105.5 and Battle Plaza z=-119.3)
		{"center": Vector3(-6.0, 42.0, -113.0), "rx": 14.0, "rz": 6.4, "depth": 36.0},
		# Bay Fog Carousel Chasm (between CP2 z=-142 and Chasm Landing z=-170)
		{"center": Vector3(-14.0, 49.0, -157.5), "rx": 18.0, "rz": 7.2, "depth": 38.0},
		# Phase Bridge Chasm (under the 4-block Rhythm Phase-Bridge z=-235..-247)
		{"center": Vector3(0.0, 86.0, -241.2), "rx": 18.0, "rz": 7.2, "depth": 40.0},
		# Sheer Drop Gorge beneath the optional 3-hook aerial swing-climb off Act 3!
		{"center": Vector3(26.0, 76.0, -199.0), "rx": 4.8, "rz": 9.5, "depth": 34.0},
		# Act 4C Sky-Bridge Boost Chasm (under & ahead of the Narrow Tailwind Boost Treadmill Runway!)
		{"center": Vector3(0.0, 96.0, -293.5), "rx": 16.0, "rz": 8.6, "depth": 40.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "SF_FullBayHillMountain",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 240,
		"mist_base_y": MIST_BASE_Y,
		"seed": 4151,
		"ridge_amp": 20.0,
		"path_blend_width": 15.0,
		"shoulder_width": 1.6,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": SF_PATH_COLOR,
		"shoulder_color": SF_SHOULDER_COLOR,
		"slope_color": SF_SLOPE_COLOR,
		"cliff_color": SF_CLIFF_COLOR,
		"accent_color": Color(0.32, 0.48, 0.34),
	})


# ==============================================================================
# ACT 1: LOMBARD HAIRPIN & SAFE 10m SWING-HOOK WALL (y = 0m -> 22m)
# ==============================================================================

func _build_act_1_lombard_and_intro_hooks() -> void:
	spawn_sign(
		_course_root,
		Vector3(24.6, 12.0, -50.2),
		"FIRST SWING-HOOK WALL (SAFE CATCH)!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE CATAPULT!",
		-28.0
	)

	# 10m Sheer Retaining Cliff cleanly embedded into the continuous hillside + Brass Swing-Hook Chain
	build_sheer_cliff(
		Vector3(18.0, 12.0, -57.0),
		Vector3(18.0, 22.0, -59.0),
		14.0,
		9.0,
		_terrain_mat,
		_terrain_cfg({"name": "Act1_IntroHookCliff", "seed": 4153, "lower_terrace_depth": 7.0})
	)

	# Decorative brick pilasters framing the 10m wall
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(18.0 + sx, 17.0, -56.9), Vector3(1.4, 10.6, 1.6), _brick_mat)

	var intro_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(18.0, 12.0, -56.6),
		Vector3(0.0, 0.0, 1.0),
		10.0,
		THEME_ID,
		{
			"name_prefix": "Act1IntroHook",
			"first_y": 2.6,
			"step_y": 3.4,
			"zigzag_x": 1.65,
			"outset": 0.48,
			"grab_radius": 2.45,
		}
	)
	for gp in intro_hooks:
		register_grab_point(gp)
		# Bolted horizontal iron crossbar aligned to the exact Y & Z of every hook!
		add_beveled_box(_props_root, Vector3(18.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(13.8, 0.42, 0.56), _steel_dark_mat)

	# Checkpoint 1 — Fisherman's Overlook (y = 22m)
	add_checkpoint_plaza(1, "1. FISHERMAN'S OVERLOOK", Vector3(18.0, 22.0, -67.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 9.0,
		"progress": 0.20,
		"mascot_accent": Color(0.92, 0.28, 0.20),
		"mascot_quote": "ARK ARK! YOU SWUNG UP THAT BRICK WALL LIKE A BAY ACROBAT!",
		"cheer_quotes": [
			"ARK ARK! YOU SWUNG UP THAT BRICK WALL LIKE A BAY ACROBAT!",
			"HOLD RMB TO GRAB, PUMP WITH WASD, AND LAUNCH WITH SPACE!",
			"FRESH SOURDOUGH WAITS AT THE GOLDEN GATE SUMMIT!",
		],
		"sign_text": "FISHERMAN'S OVERLOOK — 22m\nCABLE-CAR STREET LIFT AHEAD!",
	}))


# ==============================================================================
# ACT 2: 16m OPEN-SKY STREET-LIFT CLIFF + CABLE-CAR CONVEYORS (y = 22m -> 48m)
# ==============================================================================

func _build_act_2_street_lift_and_cable_cars() -> void:
	# 16m Sheer Urban Cliff cleanly embedded into the hillside (y = 26m -> 42m)
	build_sheer_cliff(
		Vector3(-6.0, 26.0, -92.0),
		Vector3(-6.0, 42.0, -93.4),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act2_StreetLiftCliff", "seed": 4155, "lower_terrace_depth": 7.5})
	)

	# Flush upper step-off lip at y = 42.0 (front edge at z = -92.0 -> exact 0.6m from elevator deck!)
	add_box(_course_root, Vector3(-6.0, 41.75, -92.8), Vector3(8.2, 0.5, 1.6), _steel_dark_mat, Vector3.ZERO, true)

	# Side Steel Guide Rails ONLY — ZERO top bar above the elevator (100% open sky!)
	for sx in [-3.4, 3.4]:
		add_beveled_box(_props_root, Vector3(-6.0 + sx, 34.0, -91.5), Vector3(0.45, 16.4, 0.45), _gg_red_mat)
		add_beveled_box(_props_root, Vector3(-6.0 + sx, 34.0, -88.9), Vector3(0.18, 16.0, 0.18), _steel_dark_mat)

	# Cable-Car Street-Lift Vertical Elevator:
	#   - deck size: 5.6 x 0.55 x 5.0 (half_y = 0.275, half_z = 2.5)
	#   - center_z = -88.9 -> back edge = -91.4 -> exact 0.6m clearance from cliff at z = -92.0!
	#   - visual shifted +half_y so its lowest surface sits at -half_y (aligned with deck bottom)
	#   - bottom rest: origin.y = lower_terrace_y + deck_height * 0.5 + 0.04 = 26.315 (bottom = 26.04 > 26.0!)
	#   - top stop: deck top rises flush to upper_terrace_y + 0.04 = 42.04 (travel_height = 15.45)
	var lower_terrace_y := 26.0
	var upper_terrace_y := 42.0
	var lift_size := Vector3(5.6, 0.55, 5.0)
	var lift_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, lift_size)
	lift_vis.position.y = lift_size.y * 0.5
	var lift_origin_y := lower_terrace_y + lift_size.y * 0.5 + 0.04
	var lift_travel_h := (upper_terrace_y - lower_terrace_y) - lift_size.y
	var street_lift := MovingPlatformKit.spawn_elevator(
		_course_root,
		Vector3(-6.0, lift_origin_y, -88.9),
		lift_travel_h,
		lift_size,
		lift_vis,
		{
			"name": "SF_CableCarStreetLift",
			"speed": 3.2,
			"pause_sec": 1.35,
			"phase": 0.0,
		}
	)
	register_moving_platform(street_lift)

	spawn_sign(
		_course_root,
		Vector3(-12.2, 26.0, -87.0),
		"POWELL ST. VERTICAL LIFT!\nRIDE THE CABLE-CAR PLATFORM 16m UP!",
		24.0
	)

	# --- ENCOUNTER 1: NARROW HEADWIND (SLOW-DOWN) TREADMILL BRIDGE OVER CARVED PIT ---
	# Spans the carved 36m Cable-Car Headwind Trench (z=-105.9 to z=-120.1) so the player
	# MUST fight upstream across the narrow 4.6m bridge (no walking around it!) while timing a Wall Piston!
	var headwind_bridge := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-6.0, 41.92, -113.0),
		Vector3(4.6, 0.55, 14.2),
		Vector3(0.0, 0.0, 1.0),
		4.8,
		THEME_ID,
		{
			"name": "CableCarHeadwindBridge",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(headwind_bridge)
	spawn_sign(
		_course_root,
		Vector3(-1.2, 42.0, -104.2),
		"HEADWIND TREADMILL BRIDGE!\nFIGHT UPSTREAM & TIME THE PISTON!",
		-22.0
	)
	# Explicit abyss kill volume deep beneath the Cable-Car Headwind Trench
	add_abyss_kill_box(AABB(Vector3(-22.0, 8.0, -122.0), Vector3(32.0, 18.0, 18.0)))

	# Wall Piston 1 mounted beside the middle of the Headwind Bridge (auto ground-cleared + pedestal!)
	var p1_pos := Vector3(-2.4, 43.55, -113.0)
	var piston_1 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		p1_pos,
		Vector3(-1.0, 0.0, 0.0),
		3.4,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "StreetWallPiston_1",
			"phase": 0.0,
			"recess_duration": 1.65,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_1)

	# Wall Piston 2 guarding the narrow uphill ramp from Battle Plaza toward Chinatown Terrace
	# Uses engine-level ground_fn footprint+stroke clearance + auto_pedestal so it NEVER clips terrain!
	var p2_pos := Vector3(-8.2, 46.5, -133.2)
	var piston_2 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		p2_pos,
		Vector3(-1.0, 0.0, 0.0),
		3.6,
		Vector3(2.2, 2.2, 0.85),
		THEME_ID,
		{
			"name": "StreetWallPiston_2",
			"phase": 1.5,
			"recess_duration": 1.50,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_2)

	# Original SF NPC — Wharf Crab Lobber guarding the Lombard bayfront approach!
	var wharf_pos := Vector3(13.5, _eval_mountain_y(13.5, -44.0) + 0.05, -44.0)
	var wharf_npc := AdvancedEnemyKit.spawn_lobber(_hazards_root, self, wharf_pos, THEME_ID, {"name": "Wharf Crab Lobber"})
	register_monster(wharf_npc)

	# Original SF NPC — Chinatown Gate Bouncer patrolling Chinatown Terrace approach!
	var bouncer_pos := Vector3(-12.0, _eval_mountain_y(-12.0, -149.0) + 0.05, -149.0)
	var bouncer_npc := AdvancedEnemyKit.spawn_pusher(_hazards_root, self, bouncer_pos, Vector3(1.0, 0.0, 0.0), THEME_ID, {"name": "Chinatown Gate Bouncer"})
	register_monster(bouncer_npc)

	# Trolley Charger patrolling the Battle Plaza right after the Headwind Treadmill Bridge
	var charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(-11.5, 42.65, -125.5),
		THEME_ID,
		{"name": "Trolley Bull"}
	)
	register_monster(charger)

	# Strategic ED Pill on the Battle Plaza for brute-force fun against the Trolley Bull!
	var ed1_y := _eval_mountain_y(-15.5, -123.0)
	spawn_ed_pill(Vector3(-15.5, ed1_y + 0.18, -123.0), 1.72, 16.0)

	# Bell Lobber perched on a grounded Victorian brick balcony overlooking the Battle Plaza!
	var balcony_pos := Vector3(-19.5, 48.2, -124.0)
	var balc_ground_y := _eval_mountain_y(balcony_pos.x, balcony_pos.z) - 2.5
	var balc_pier_h := maxf(4.0, (balcony_pos.y - 0.7) - balc_ground_y)
	add_box(_course_root, balcony_pos + Vector3(0.0, -0.35, 0.0), Vector3(4.8, 0.7, 4.4), _brick_mat, Vector3.ZERO, true)
	add_beveled_box(_props_root, Vector3(balcony_pos.x, balc_ground_y + balc_pier_h * 0.5, balcony_pos.z + 0.4), Vector3(4.4, balc_pier_h, 3.6), _brick_mat)
	for bx in [-2.0, 2.0]:
		add_beveled_box(_props_root, balcony_pos + Vector3(bx, 0.55, -2.0), Vector3(0.22, 1.1, 0.22), _brass_mat)
	add_beveled_box(_props_root, balcony_pos + Vector3(0.0, 1.05, -2.0), Vector3(4.3, 0.16, 0.16), _brass_mat)

	var lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		balcony_pos + Vector3(0.0, 0.05, 0.0),
		THEME_ID,
		{"name": "Brass Bell Ringer"}
	)
	register_monster(lobber)

	# Checkpoint 2 — Chinatown Terrace (y = 48m)
	add_checkpoint_plaza(2, "2. CHINATOWN TERRACE", Vector3(-14.0, 48.0, -142.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.45,
		"mascot_accent": Color(0.95, 0.30, 0.18),
		"mascot_quote": "FORTUNE COOKIE SAYS: GREAT GRIP BRINGS GLORIOUS SUMMIT!",
		"cheer_quotes": [
			"FORTUNE COOKIE SAYS: GREAT GRIP BRINGS GLORIOUS SUMMIT!",
			"RIDE THE BAY FOG CAROUSEL ACROSS THE 15m CHASM!",
			"DING DING! NO TROLLEY CAN STOP YOUR THIRD LEG!",
		],
		"sign_text": "CHINATOWN TERRACE — 48m\nBAY FOG CAROUSEL CHASM AHEAD!",
	}))

	# Ornamental Chinatown Vermilion Gate Arch framing the exit toward the Fog Chasm
	_build_chinatown_gate_arch(Vector3(-14.0, 48.0, -149.2))


# ==============================================================================
# ACT 3: BAY FOG CAROUSEL CHASM + 16m PYLON HOOK WALL + RARE 3-HOOK +1 LIFE
# ==============================================================================

func _build_act_3_fog_chasm_and_pylon_climb() -> void:
	# --- Bay Fog Chasm (carved into the continuous mountain between z = -150 and z = -165) ---
	var carousel_deck_size := Vector3(4.8, 0.55, 4.8)
	var carousel := MovingPlatformKit.spawn_orbiter(
		_course_root,
		Vector3(-14.0, 49.4, -157.5),
		5.4,
		4,
		carousel_deck_size,
		func() -> Node3D:
			return PlatformThemeFactory.make_deck_visual(THEME_ID, carousel_deck_size),
		{
			"name": "BayFogCarouselOrbiter",
			"vertical_wheel": false,
			"speed": 0.56,
			"phase": 0.0,
		}
	)
	register_moving_platform(carousel)

	# Central glowing buoy-pylon hub grounded deep into the carved Bay Fog gorge floor!
	var hub_floor_y := _eval_mountain_y(-14.0, -157.5) - 3.0
	var hub_h := maxf(18.0, 49.4 - hub_floor_y)
	add_fluted_column(_props_root, Vector3(-14.0, hub_floor_y + hub_h * 0.5, -157.5), 1.15, hub_h, _gg_red_mat, 10)
	add_torus(_props_root, Vector3(-14.0, 49.2, -157.5), 1.5, 0.22, _brass_mat)
	add_sphere(_props_root, Vector3(-14.0, 50.8, -157.5), 0.55, _lamp_glow_mat)

	# Explicit abyss kill volume deep beneath the Bay Fog Chasm
	add_abyss_kill_box(AABB(Vector3(-34.0, 8.0, -168.0), Vector3(40.0, 20.0, 20.0)))

	# Strategic ED Pill on a grounded brass-trimmed pedestal at the base of the 16m Pylon!
	var ped_y := _eval_mountain_y(4.2, -182.2)
	add_cylinder(_props_root, Vector3(4.2, ped_y + 0.35, -182.2), 0.72, 0.88, 0.7, _steel_dark_mat, Vector3.ZERO, true)
	add_torus(_props_root, Vector3(4.2, ped_y + 0.70, -182.2), 0.76, 0.08, _brass_mat)
	spawn_ed_pill(Vector3(4.2, ped_y + 0.80, -182.2), 1.72, 18.0)

	spawn_sign(
		_course_root,
		Vector3(16.2, 60.0, -182.2),
		"16m GOLDEN GATE PYLON WALL!\nGRAB THE ED PILL FOR GIANT-LEG SWING REACH!",
		-26.0
	)

	# 16m Sheer Golden Gate Pylon Cliff cleanly embedded into the hillside (y = 60m -> 76m)
	build_sheer_cliff(
		Vector3(10.0, 60.0, -190.0),
		Vector3(10.0, 76.0, -192.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_GoldenGatePylonCliff", "seed": 4162, "lower_terrace_depth": 7.5})
	)

	# Vermilion Art-Deco Pylon Steel Ribs flanking the 16m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(10.0 + sx, 68.4, -189.4), Vector3(1.5, 17.2, 1.8), _gg_red_mat)
	# Top crown crossbar
	add_beveled_box(_props_root, Vector3(10.0, 75.8, -189.4), Vector3(14.6, 0.65, 0.90), _gg_red_mat)

	var pylon_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(10.0, 60.0, -189.5),
		Vector3(0.0, 0.0, 1.0),
		16.0,
		THEME_ID,
		{
			"name_prefix": "Act3PylonHook",
			"first_y": 2.8,
			"step_y": 3.55,
			"zigzag_x": 1.85,
			"outset": 0.50,
			"grab_radius": 2.35,
		}
	)
	for gp in pylon_hooks:
		register_grab_point(gp)
		# Bolted vermilion Art-Deco steel crossbar aligned to the EXACT Y & Z of every pylon hook!
		add_beveled_box(_props_root, Vector3(10.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.56, 0.72), _gg_red_mat)

	# Checkpoint 3 — Telegraph Hill Plaza (y = 76m)
	add_checkpoint_plaza(3, "3. TELEGRAPH HILL PLAZA", Vector3(10.0, 76.0, -200.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.70,
		"mascot_accent": Color(1.0, 0.74, 0.22),
		"mascot_quote": "16 METERS OF SHEER PYLON CONQUERED! DARE THE 3-HOOK AERIAL CLIMB EAST FOR +1 LIFE!",
		"cheer_quotes": [
			"16 METERS OF SHEER PYLON CONQUERED! DARE THE 3-HOOK AERIAL CLIMB EAST FOR +1 LIFE!",
			"TELEGRAPH HILL SALUTES YOUR THIRD-LEG SWING FORM!",
			"THE GOLDEN GATE SKY-BRIDGE IS RIGHT ABOVE YOU!",
		],
		"sign_text": "TELEGRAPH HILL PLAZA — 76m\nLOOK EAST: HARD 3-HOOK AERIAL SWING FOR +1 LIFE!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET IN SAN FRANCISCO ---
	# Visible high balcony at (36.5, 84.5, -199.0) across a sheer 34m carved drop!
	# Requires completing a genuine 3-hook aerial pendulum swing-climb with tightened 2.35m grab radius!
	var secret_hook_positions: Array[Vector3] = [
		Vector3(22.2, 79.0, -199.2),
		Vector3(26.0, 81.8, -198.6),
		Vector3(29.8, 84.6, -199.2),
	]
	for i in range(secret_hook_positions.size()):
		var hp: Vector3 = secret_hook_positions[i]
		# Grounded vermilion steel cantilever mast anchored into the northern hillside behind the drop!
		var mast_x := hp.x
		var mast_z := hp.z - 5.8
		var mast_base_y := _eval_mountain_y(mast_x, mast_z) - 3.0
		var mast_top_y := hp.y + 2.0
		var mast_h := maxf(6.0, mast_top_y - mast_base_y)
		add_beveled_box(_props_root, Vector3(mast_x, mast_base_y + mast_h * 0.5, mast_z), Vector3(0.65, mast_h, 0.65), _gg_red_mat)
		# Horizontal cantilever jib extending south over the sheer drop + vertical drop rod to the hook
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y - 0.22, (mast_z + hp.z) * 0.5), Vector3(0.42, 0.42, 6.2), _gg_red_mat)
		add_beveled_box(_props_root, hp + Vector3(0.0, 0.9, 0.0), Vector3(0.18, 1.8, 0.18), _steel_dark_mat)
		var gp := ClimbableGrabPoint.spawn_grab_point(
			_course_root,
			hp,
			THEME_ID,
			{
				"name": "SecretAerialHook_%d" % i,
				"normal": Vector3(-1.0, 0.0, 0.0),
				"grab_radius": 2.35,
			}
		)
		register_grab_point(gp)

	# Deep abyss kill volume inside the sheer drop gorge beneath the 3 aerial hooks
	add_abyss_kill_box(AABB(Vector3(20.0, 34.0, -210.0), Vector3(12.0, 18.0, 22.0)))

	# Decorative brass railing posts crowning the high secret balcony
	for bz in [-203.2, -194.8]:
		add_beveled_box(_props_root, Vector3(40.8, 85.1, bz), Vector3(0.24, 1.2, 0.24), _brass_mat)
	add_beveled_box(_props_root, Vector3(40.8, 85.65, -199.0), Vector3(0.16, 0.16, 8.6), _brass_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(37.2, 84.5, -199.0),
		_player_node,
		{
			"name": "OneUp_SF_TelegraphAerialBalcony",
			"claim_reason": "TELEGRAPH AERIAL BALCONY +1 LIFE!",
			"accent_color": Color(1.0, 0.86, 0.24),
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: GOLDEN GATE FINALE -> SUMMIT PLAZA (y = 76m -> 112m)
# ==============================================================================

func _build_act_4_golden_gate_finale() -> void:
	# Strategic Wank It Pickup on approach for agile footwork past the Pusher & Rhythm Bridge!
	var wank_y := _eval_mountain_y(7.4, -212.5)
	spawn_wank_it(Vector3(7.4, wank_y + 0.18, -212.5), 0.48, 14.0)

	# Bridge Pusher guarding the Rhythm Bridge entrance
	var pusher := AdvancedEnemyKit.spawn_pusher(
		_hazards_root,
		self,
		Vector3(0.0, 84.05, -224.2),
		Vector3(0.0, 0.0, 1.0),
		THEME_ID,
		{"name": "Bridge Bouncer"}
	)
	register_monster(pusher)

	# Pier Seagull Swooper circling overhead above the Sky-Bridge approach
	var swooper := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(0.0, 91.5, -220.0),
		THEME_ID,
		{"name": "Pier Seagull"}
	)
	register_monster(swooper)

	# --- 4-Block Rhythm Phase-Bridge over carved 16m Chasm (z = -233 -> -249, y = 84m -> 88m) ---
	var block_size := Vector3(5.4, 0.55, 3.6)
	var block_positions: Array[Vector3] = [
		Vector3(0.0, 84.6, -235.2),
		Vector3(0.0, 85.6, -239.2),
		Vector3(0.0, 86.6, -243.2),
		Vector3(0.0, 87.6, -247.2),
	]
	for i in range(block_positions.size()):
		var group_idx := i % 2
		var accent := Color(0.22, 0.78, 1.0) if group_idx == 0 else Color(1.0, 0.44, 0.18)
		var b_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, block_size, accent)
		var pblock := MovingPlatformKit.spawn_phase_block(
			_course_root,
			block_positions[i],
			block_size,
			b_vis,
			{
				"name": "GoldenGatePhaseBlock_%d" % i,
				"group_idx": group_idx,
				"beat_period": 2.8,
				"warn_window": 0.60,
			}
		)
		register_moving_platform(pblock)

	# Overhead Golden Gate Pendulum mounted on a grounded Vermilion Gantry Arch spanning the chasm
	var pend_pivot := Vector3(0.0, 96.4, -241.2)
	for sx in [-6.2, 6.2]:
		var leg_base_y := _eval_mountain_y(sx, -241.2) - 3.0
		var leg_h := maxf(18.0, 97.2 - leg_base_y)
		add_beveled_box(_props_root, Vector3(sx, leg_base_y + leg_h * 0.5, -241.2), Vector3(1.15, leg_h, 1.15), _gg_red_mat)
	add_beveled_box(_props_root, Vector3(0.0, 96.8, -241.2), Vector3(13.6, 0.95, 1.25), _gg_red_mat)

	var pend_vis := PlatformThemeFactory.make_pendulum_visual(THEME_ID, 7.6, 1.15)
	var pendulum := MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		pend_pivot,
		7.6,
		1.15,
		pend_vis,
		{
			"name": "GoldenGatePendulum",
			"visual_at_pivot": true,
			"swing_axis": "z",
			"max_angle_deg": 48.0,
			"speed": 1.65,
			"knock_speed": 14.0,
		}
	)
	register_moving_platform(pendulum)

	# Abyss kill volume deep under the Rhythm Bridge Chasm
	add_abyss_kill_box(AABB(Vector3(-22.0, 44.0, -252.0), Vector3(44.0, 22.0, 24.0)))

	# Checkpoint 4 — Golden Gate Tower Plaza (y = 96m)
	add_checkpoint_plaza(4, "4. GOLDEN GATE TOWER PLAZA", Vector3(0.0, 96.0, -276.0), _terrain_cfg({
		"radius_x": 11.0,
		"radius_z": 9.0,
		"progress": 0.86,
		"mascot_accent": GOLDEN_GATE_RED,
		"mascot_quote": "RIDE THE TURBO BOOST RUNWAY TO LAUNCH OVER THE SKY-BRIDGE PIT!",
		"cheer_quotes": [
			"RIDE THE TURBO BOOST RUNWAY TO LAUNCH OVER THE SKY-BRIDGE PIT!",
			"YOU BEAT THE RHYTHM BRIDGE AND THE PENDULUM!",
			"THE TWIN VERMILION TOWERS AWAIT AT THE SUMMIT!",
		],
		"sign_text": "GOLDEN GATE TOWER PLAZA — 96m\nTURBO BOOST RUNWAY -> PIT LAUNCH AHEAD!",
	}))

	# --- ENCOUNTER 2: NARROW TAILWIND (SPEED-UP) BOOST TREADMILL RUNWAY OVER/INTO A PIT JUMP ---
	# Extends 12.2m over the carved 40m Sky-Bridge Boost Chasm (z=-284.8 to z=-297.0) with a
	# thrilling 4.8m pit jump gap (z=-297.0 to z=-301.8) onto the Boost Landing Deck!
	var boost_runway := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 95.85, -290.9),
		Vector3(4.6, 0.55, 12.2),
		Vector3(0.0, 0.0, -1.0),
		8.0,
		THEME_ID,
		{
			"name": "GoldenGateBoostRunway",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(boost_runway)
	spawn_sign(
		_course_root,
		Vector3(5.6, 96.0, -283.6),
		"TURBO BOOST RUNWAY!\nRIDE THE TAILWIND & LAUNCH ACROSS THE PIT!",
		-24.0
	)
	# Explicit abyss kill volume deep beneath the Sky-Bridge Boost Chasm
	add_abyss_kill_box(AABB(Vector3(-22.0, 52.0, -306.0), Vector3(44.0, 22.0, 24.0)))

	# Vermilion suspension railing posts & illuminated cables lining the final sky-bridge ramp (grounded!)
	for i in range(6):
		var u := float(i) / 5.0
		var rz := lerpf(-312.0, -345.0, u)
		for sx in [-6.8, 6.8]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 1.25, rz), Vector3(0.32, 3.1, 0.32), _gg_red_mat)
			add_sphere(_props_root, Vector3(sx, gy + 2.95, rz), 0.22, _lamp_glow_mat)

	# Golden Gate Sky-Bridge Summit Plaza (y = 112m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": GOLDEN_GATE_RED,
		"mascot_accent": Color(1.0, 0.84, 0.24),
		"summit_title": "GOLDEN GATE SKY-BRIDGE SUMMIT",
		"summit_sign_text": "TOP OF SAN FRANCISCO!\n112m OF PURE BAY GRIT!",
		"summit_mascot_quote": "ARK ARK ARK! YOU CONQUERED LOMBARD AND THE GOLDEN GATE SKY-BRIDGE!",
	}))


# ==============================================================================
# GLOBAL LANDMARK: ILLUMINATED GOLDEN GATE SKY-BRIDGE TOWERS (GROUNDED!)
# ==============================================================================

func _build_golden_gate_skybridge_landmark(summit_pos: Vector3) -> void:
	var landmark := Node3D.new()
	landmark.name = "GoldenGateSkyBridgeLandmark"
	landmark.position = summit_pos
	_props_root.add_child(landmark)

	# Twin Art-Deco Vermilion Suspension Towers flanking the summit (38m tall, visible from Start Plaza!)
	for side_z in [-9.5, 9.5]:
		var tower_root := Node3D.new()
		tower_root.position = Vector3(0.0, 0.0, side_z)
		landmark.add_child(tower_root)

		for sx in [-10.5, 10.5]:
			# Deep grounded concrete & steel foundation pier extending cleanly into mountain.eval_y
			var wx: float = summit_pos.x + float(sx)
			var wz: float = summit_pos.z + float(side_z)
			var pier_bot_local := _eval_mountain_y(wx, wz) - summit_pos.y - 4.0
			var pier_h := maxf(4.5, 0.4 - pier_bot_local)
			add_beveled_box(tower_root, Vector3(sx, pier_bot_local + pier_h * 0.5, 0.0), Vector3(3.4, pier_h, 3.4), _steel_dark_mat, Vector3.ZERO, 0.14)

			# Stepped Art-Deco tower legs
			add_beveled_box(tower_root, Vector3(sx, 11.0, 0.0), Vector3(2.8, 22.0, 2.8), _gg_red_mat, Vector3.ZERO, 0.16)
			add_beveled_box(tower_root, Vector3(sx, 26.5, 0.0), Vector3(2.2, 13.0, 2.2), _gg_red_mat, Vector3.ZERO, 0.14)
			add_beveled_box(tower_root, Vector3(sx, 35.5, 0.0), Vector3(1.6, 6.5, 1.6), _gg_red_mat, Vector3.ZERO, 0.10)
			# Illuminated vertical Art-Deco accent strips
			add_beveled_box(tower_root, Vector3(sx, 19.5, 1.38), Vector3(0.32, 30.0, 0.12), _lamp_glow_mat, Vector3.ZERO, 0.02)
			# Glowing red aviation beacon atop each spire
			add_cylinder(tower_root, Vector3(sx, 39.8, 0.0), 0.10, 0.18, 2.4, _steel_dark_mat)
			add_sphere(tower_root, Vector3(sx, 41.2, 0.0), 0.58, _beacon_red_mat)

		# 4 Iconic Horizontal Art-Deco Cross-Struts between the twin legs
		for sy in [14.0, 22.0, 29.5, 36.2]:
			add_beveled_box(tower_root, Vector3(0.0, sy, 0.0), Vector3(21.6, 1.65, 1.85), _gg_red_mat, Vector3.ZERO, 0.10)
			add_beveled_box(tower_root, Vector3(0.0, sy, 0.98), Vector3(18.0, 0.24, 0.14), _lamp_glow_mat, Vector3.ZERO, 0.02)

	# Sweeping Suspension Cables connecting the twin towers and anchoring into the hillside along the approach
	for sx in [-10.5, 10.5]:
		add_cylinder(landmark, Vector3(sx, 36.8, 0.0), 0.34, 0.34, 19.6, _gg_red_mat, Vector3(90.0, 0.0, 0.0))
		add_cylinder(landmark, Vector3(sx, 20.5, 29.0), 0.32, 0.32, 50.0, _gg_red_mat, Vector3(53.0, 0.0, 0.0))
		for k in range(5):
			var u := float(k + 1) / 6.0
			var cz := lerpf(9.5, 45.0, u)
			var cy_top := lerpf(36.0, 6.0, u)
			var cy_bot: float = _eval_mountain_y(summit_pos.x + float(sx), summit_pos.z + cz) - summit_pos.y - 1.5
			var h := maxf(2.0, cy_top - cy_bot)
			add_cylinder(landmark, Vector3(sx, (cy_top + cy_bot) * 0.5, cz), 0.08, 0.08, h, _steel_dark_mat)

	# Subtle warm accent uplight on the Vermilion Landmark
	var tower_light := OmniLight3D.new()
	tower_light.light_color = Color(1.0, 0.78, 0.54)
	tower_light.light_energy = 1.8
	tower_light.omni_range = 34.0
	tower_light.position = Vector3(0.0, 24.0, 12.0)
	landmark.add_child(tower_light)


func _build_chinatown_gate_arch(pos: Vector3) -> void:
	var gate := Node3D.new()
	gate.name = "ChinatownGateArch"
	gate.position = pos
	_props_root.add_child(gate)

	var jade_roof := make_mat(Color(0.14, 0.42, 0.34), 0.48, 0.16)
	for sx in [-5.8, 5.8]:
		var gy := _eval_mountain_y(pos.x + sx, pos.z) - pos.y - 0.8
		var col_h := maxf(7.6, 7.6 - gy)
		add_fluted_column(gate, Vector3(sx, gy + col_h * 0.5, 0.0), 0.48, col_h, _gg_red_mat, 10)
		add_torus(gate, Vector3(sx, maxf(0.4, gy + 1.2), 0.0), 0.65, 0.16, _brass_mat)
	add_beveled_box(gate, Vector3(0.0, 7.4, 0.0), Vector3(13.2, 0.85, 1.1), _gg_red_mat)
	add_curved_roof_eave(gate, Vector3(0.0, 8.2, 0.0), 14.8, 3.2, 1.5, jade_roof, 0.52)

	# Hanging glowing red-gold paper lanterns
	var lantern_mat := make_mat(Color(1.0, 0.42, 0.14), 0.22, 0.0, Color(1.0, 0.46, 0.12), 3.0)
	for lx in [-3.4, 0.0, 3.4]:
		add_sphere(gate, Vector3(lx, 6.45, 0.0), 0.42, lantern_mat, Vector3(1.0, 1.25, 1.0))


# ==============================================================================
# DENSE GROUNDED DAYTIME BAY CITY WORLD (~2,200+ 3-TIER LOD + BAY LANDMARKS!)
# ==============================================================================

func _build_living_bay_city_scenery() -> void:
	# 1. Far Marin Headlands Silhouette Ring framing the distant sunlit Bay horizon
	#    (pushed to radius 560m so Golden Gate Bridge, Alcatraz, Coit Tower & Skyline stay 100% unobstructed!)
	var headlands_mat := make_terrain_shader_mat({
		"terrain_pattern": 0,
		"roughness": 0.90,
		"metallic": 0.02,
		"terrain_accent": Color(0.32, 0.44, 0.30),
	})
	build_mountain_ring(Vector3(0.0, 0.0, -190.0), 560.0, -36.0, 92.0, headlands_mat, 415)

	# 2. Blanket the ENTIRE 380m x 484m daytime hillside with ~2,200+ 3-Tier LOD grounded city-hill items:
	#    - Hundreds of colorful Painted Ladies / Victorian townhouses & mid-rise SF city blocks (8.5m deep foundations!)
	#    - GPU-instanced coastal cypress trees, hillside shrubs & coastal rocks across Near/Mid/Far tiers
	#    - Vintage parked cable-cars, streetlamps & circling coastal seagull flocks
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 4150,
			"front_max_z": 22.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 4.8,
			"building_clearance": 8.5,
			"wildlife_clearance": 5.6,
			"building_count": 40,
			"mid_building_count": 165,
			"far_building_count": 185,
			"wildlife_count": 36,
			"flock_count": 6,
			"max_building_slope": 1.45,
		}
		if _mountain.has_method("is_inside_chasm"):
			pop_cfg["chasm_checker"] = Callable(_mountain, "is_inside_chasm")
		LivingWorldSceneryKit.populate_entire_mountain_world(
			_props_root,
			Callable(_mountain, "eval_y"),
			Callable(_mountain, "path_distance_xz"),
			MOUNTAIN_BOUNDS_MIN,
			MOUNTAIN_BOUNDS_MAX,
			THEME_ID,
			pop_cfg
		)
		var foliage_rng := RandomNumberGenerator.new()
		foliage_rng.seed = 4159
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, _mountain, THEME_ID, foliage_rng)

		# 2b. Menacing rusted iron rebar hazard spikes lining EVERY carved pit/chasm floor!
		for ch in _chasms:
			var c: Vector3 = ch["center"]
			var rx: float = float(ch["rx"])
			var rz: float = float(ch["rz"])
			var pit_floor_y: float = _eval_mountain_y(c.x, c.z)
			LivingWorldSceneryKit.spawn_pit_hazard_spikes(
				_props_root,
				Vector3(c.x, pit_floor_y, c.z),
				Vector2(rx * 1.4, rz * 1.4),
				THEME_ID
			)

	# 3. Iconic San Francisco Bay & City Horizon Landmarks:
	#    Sparkling Bay + 16 sailboats, Golden Gate Bridge, Alcatraz Island, Coit Tower,
	#    and Transamerica Pyramid + Salesforce Tower + Downtown SF Skyline!
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		THEME_ID,
		{
			"mist_y": MIST_BASE_Y,
			"center_z": -190.0,
		}
	)

	# 4. Coastal Bay Lighthouse Landmarks — strictly grounded on the continuous mountain surface!
	var lighthouse_spots: Array[Array] = [
		[-64.0, -76.0, 35.0, 2.2],
		[68.0, -148.0, -45.0, 2.3],
		[-66.0, -236.0, 60.0, 2.4],
	]
	for lh in lighthouse_spots:
		var lx := float(lh[0])
		var lz := float(lh[1])
		var ly := _eval_mountain_y(lx, lz)
		if ly > MIST_BASE_Y + 2.0:
			LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
				_props_root,
				Vector3(lx, ly - 0.85, lz),
				float(lh[2]),
				THEME_ID,
				float(lh[3])
			)

	# 4. Warm Illuminated Vintage Streetlamps framing Start Plaza & Checkpoints 1-4 (all grounded via eval_y!)
	var lamp_spots: Array[Array] = [
		[-8.2, -6.5, true],
		[8.2, 5.5, false],
		[10.5, -49.5, true],
		[25.5, -64.0, true],
		[11.5, -70.5, false],
		[-12.8, -83.5, false],
		[-1.5, -98.5, true],
		[-21.2, -138.0, true],
		[-6.8, -145.5, false],
		[16.8, -187.5, false],
		[2.8, -197.5, true],
		[17.5, -203.0, false],
		[-8.5, -273.5, true],
		[8.5, -278.5, false],
	]
	for ls in lamp_spots:
		var lx := float(ls[0])
		var lz := float(ls[1])
		var ly := _eval_mountain_y(lx, lz)
		_spawn_vintage_streetlamp(Vector3(lx, ly - 0.12, lz), bool(ls[2]))


func _spawn_vintage_streetlamp(pos: Vector3, with_light: bool) -> void:
	var lamp := Node3D.new()
	lamp.name = "SFStreetlamp"
	lamp.position = pos
	_props_root.add_child(lamp)

	add_cylinder(lamp, Vector3(0.0, 0.35, 0.0), 0.24, 0.34, 0.70, _steel_dark_mat)
	add_fluted_column(lamp, Vector3(0.0, 2.85, 0.0), 0.11, 4.4, _steel_dark_mat, 8)
	add_torus(lamp, Vector3(0.0, 4.95, 0.0), 0.24, 0.05, _brass_mat)
	add_sphere(lamp, Vector3(0.0, 5.35, 0.0), 0.34, _lamp_glow_mat)
	add_cylinder(lamp, Vector3(0.0, 5.76, 0.0), 0.04, 0.34, 0.28, _steel_dark_mat)

	if with_light:
		var omni := OmniLight3D.new()
		omni.light_color = LAMP_AMBER
		omni.light_energy = 0.8
		omni.omni_range = 12.0
		omni.position = Vector3(0.0, 5.2, 0.0)
		lamp.add_child(omni)


# ==============================================================================
# BRIGHT, CRISP CALIFORNIA DAYTIME SAN FRANCISCO BAY ATMOSPHERE
# ==============================================================================

func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"sky_energy": 1.05,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.28,
		"cloud_drift_speed": 0.0032,
		"cloud_lit_color": Color(1.0, 0.99, 0.96),
		"cloud_shadow_color": Color(0.66, 0.78, 0.90),
		"cloud_silver_lining": 0.95,
		"sun_azimuth_deg": -32.0,
		"sun_elevation_deg": 42.0,
		"sun_disc_color": Color(1.0, 0.97, 0.88),
		"sun_disc_intensity": 1.80,
		"mie_intensity": 0.14,
		"horizon_haze_color": Color(0.64, 0.80, 0.94),
		"horizon_haze_strength": 0.18,
		"ground_mist_color": Color(0.76, 0.88, 0.96),
		"mist_upper_y": -28.0,
		"mist_lower_y": -38.0,
		"mist_center_z": -190.0,
		"sky_top": Color(0.16, 0.44, 0.86),
		"sky_horizon": Color(0.62, 0.80, 0.96),
		"ground_bottom": Color(0.10, 0.28, 0.48),
		"ground_horizon": Color(0.52, 0.74, 0.90),
		"ambient_sky_contrib": 0.72,
		"ambient_color": Color(0.56, 0.68, 0.84),
		"ambient_energy": 0.56,
		"tonemap_exposure": 0.95,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 1.65,
		"ssao_radius": 1.25,
		"fog_enabled": true,
		"fog_color": Color(0.64, 0.80, 0.94),
		"fog_light_energy": 1.00,
		"fog_density": 0.0008,
		"fog_depth_begin": 140.0,
		"fog_depth_end": 900.0,
		"fog_aerial": 0.30,
		"sun_color": Color(1.0, 0.96, 0.88),
		"sun_energy": 1.35,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-42.0, 32.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.42,
		"glow_strength": 0.72,
		"glow_bloom": 0.14,
		"glow_hdr_threshold": 1.15,
		"adjustment_enabled": true,
		"adjustment_brightness": 1.00,
		"adjustment_contrast": 1.08,
		"adjustment_saturation": 1.12,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "daytime_sf", world_env, sun)
