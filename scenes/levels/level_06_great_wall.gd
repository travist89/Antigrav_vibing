extends "res://scenes/levels/sculpted_level_base.gd"

## Map 5 (ADULT): Level 6 — Sky Dragon Great Wall
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous misty Chinese
## mountain range heightfield (`build_full_mountain`) + grounded 3-Tier LOD imperial
## scenery (`populate_entire_mountain_world`) + distant mountain pagoda vistas
## (`spawn_distant_vista_landmarks`) + foreground mountain foliage (`GroundFoliageKit`).
## Features a Vermilion & Gold Imperial Gate Arch, winding weathered stone battlements,
## 10m Watchtower Golden-Ring Swing-Hook Wall, 14m Open-Sky Imperial Lantern-Lift
## Elevator, Narrow Railed Headwind Stone-Gear Treadmill Bridge + Dragon-Ram Pistons,
## Jade Lantern Carousel Chasm, Spinning Imperial Drum Roller Pit, 16m Imperial Fortress
## Pylon Swing-Hook Wall, 1 rare +1 Life Cloud-Pagoda Balcony via a 3-hook aerial
## pendulum swing over a 36m drop, Tailwind Dragon-Draft Speed-Boost Runway, 4-Block
## Jade Phase-Block Bridge, and a Three-Tier Golden Imperial Pagoda Temple Summit!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")

const THEME_ID := "great_wall"

const GW_PATH_COLOR := Color(0.55, 0.51, 0.44)
const GW_STRIPE_COLOR := Color(0.78, 0.17, 0.14)
const GW_SHOULDER_COLOR := Color(0.45, 0.43, 0.38)
const GW_SLOPE_COLOR := Color(0.20, 0.42, 0.28)
const GW_CLIFF_COLOR := Color(0.26, 0.31, 0.29)
const GW_STRATA_COLOR := Color(0.38, 0.40, 0.36)
const IMPERIAL_VERMILION := Color(0.78, 0.15, 0.12)
const IMPERIAL_GOLD := Color(0.95, 0.76, 0.24)
const JADE_ROOF_COLOR := Color(0.15, 0.46, 0.36)
const LANTERN_GLOW := Color(1.0, 0.48, 0.16)

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -476.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 44.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 116.0, -396.0)

var _mountain: RefCounted = null
var _chasms: Array = []
var _terrain_mat: Material = null
var _stone_mat: StandardMaterial3D = null
var _stone_dark_mat: StandardMaterial3D = null
var _crimson_mat: StandardMaterial3D = null
var _gold_mat: StandardMaterial3D = null
var _jade_roof_mat: StandardMaterial3D = null
var _jade_glow_mat: StandardMaterial3D = null
var _lantern_glow_mat: StandardMaterial3D = null
var _dark_timber_mat: StandardMaterial3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "great_wall",
		"name": "6. Sky Dragon Great Wall",
		"subtitle": "Imperial mountain battlements & golden watchtower swing-climbs — 116m to the Celestial Temple!",
		"mascot_name": "Master Bao",
		"length_m": 400,
		"height_m": 116,
	}


func _build_level() -> void:
	total_length = 400.0
	total_height = 116.0
	ground_friction = 0.90
	fall_below_path_margin = 18.0
	off_path_death_reason = "TUMBLED OFF THE GREAT WALL! LOST IN THE JADE MIST!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 520m Continuous Misty Chinese Mountain Range
	_build_continuous_great_wall_mountain()

	# 1. Start Plaza at (0, 0, 0) framed by a monumental Vermilion & Gold Imperial Gate Arch
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.56, 0.52, 0.45),
		"opening_sign": "SKY DRAGON GREAT WALL — 116m!\nADULT 3RD LEG: RMB GRAB RINGS, WASD SWING, SPACE LAUNCH!",
	}))
	_build_start_plaza_imperial_gate()

	# 2. Act 1 — Imperial Gate & 10m Watchtower Golden-Ring Swing-Hook Wall -> CP1 (y = 24m)
	_build_act_1_gate_and_watchtower_climb()

	# 3. Act 2 — 14m Pagoda Lift & Battlement Headwind Trench -> CP2 (y = 54m)
	_build_act_2_pagoda_lift_and_headwind_trench()

	# 4. Act 3 — Dragon Gorge (Carousel + Drum Roller) & 16m Fortress Pylon Wall + Rare +1 Life -> CP3 (y = 86m)
	_build_act_3_dragon_gorge_and_fortress_pylon()

	# 5. Act 4 — Dragon's Spine Boost Runway & Jade Phase-Block Bridge -> Summit (y = 116m)
	_build_act_4_dragons_spine_and_summit()

	# 6. Global Landmark: Three-Tier Golden Imperial Pagoda Temple crowning Summit Plaza
	_build_celestial_pagoda_temple_landmark(SUMMIT_POS)

	# 7. Living World: Grounded Pagodas, Cherry Blossoms, Mountain Pines, Chasm Spikes & Vistas
	_build_living_great_wall_scenery()


func _init_shared_materials() -> void:
	_terrain_mat = make_terrain_shader_mat({
		"terrain_pattern": 3,
		"roughness": 0.86,
		"metallic": 0.04,
		"terrain_detail_scale": 0.60,
		"terrain_bump": 1.04,
		"terrain_accent": Color(0.64, 0.60, 0.52),
		"cliff_color": GW_CLIFF_COLOR,
	})
	_stone_mat = make_mat(Color(0.54, 0.51, 0.45), 0.88, 0.03)
	_stone_dark_mat = make_mat(Color(0.36, 0.35, 0.32), 0.90, 0.04)
	_crimson_mat = make_mat(IMPERIAL_VERMILION, 0.40, 0.14)
	_gold_mat = make_mat(IMPERIAL_GOLD, 0.26, 0.78, Color(0.95, 0.74, 0.20), 0.18)
	_jade_roof_mat = make_mat(JADE_ROOF_COLOR, 0.44, 0.16)
	_jade_glow_mat = make_mat(Color(0.22, 0.88, 0.58), 0.20, 0.16, Color(0.20, 0.94, 0.62), 2.4)
	_lantern_glow_mat = make_mat(Color(1.0, 0.44, 0.16), 0.18, 0.0, LANTERN_GLOW, 3.2)
	_dark_timber_mat = make_mat(Color(0.24, 0.16, 0.12), 0.76, 0.06)


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": GW_PATH_COLOR,
		"path_stripe_color": GW_STRIPE_COLOR,
		"shoulder_color": GW_SHOULDER_COLOR,
		"slope_color": GW_SLOPE_COLOR,
		"cliff_color": GW_CLIFF_COLOR,
		"strata_color": GW_STRATA_COLOR,
		"guard_curb_height": 0.38,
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


func _build_start_plaza_imperial_gate() -> void:
	# Weathered stone curb borders along outer E/W edges of StartPlazaDeck (x = +-8.88)
	# and crimson-and-gold lantern bollards at south overlook corners — zero Z-fighting!
	for sx in [-8.88, 8.88]:
		add_beveled_box(_props_root, Vector3(sx, 0.14, 0.0), Vector3(0.26, 0.28, 15.4), _stone_dark_mat, Vector3.ZERO, 0.04)
	for sx in [-8.35, 8.35]:
		add_beveled_box(_props_root, Vector3(sx, 0.50, 7.55), Vector3(0.72, 1.00, 0.72), _stone_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.05, 7.55), Vector3(0.84, 0.12, 0.84), _gold_mat, Vector3.ZERO, 0.02)
		add_sphere(_props_root, Vector3(sx, 1.42, 7.55), 0.28, _lantern_glow_mat, Vector3(1.0, 1.2, 1.0))

	# Monumental Vermilion & Gold Imperial Gate Arch framing the northern exit (z = -7.8, pillars outside deck)
	var gate := Node3D.new()
	gate.name = "ImperialStartGateArch"
	gate.position = Vector3(0.0, 0.0, -7.8)
	_props_root.add_child(gate)

	var px := 9.45
	for side_i in [-1, 1]:
		var s_f := float(side_i)
		var gy := _eval_mountain_y(s_f * px, -7.8) - 1.4
		var base_h := maxf(2.6, 2.2 - gy)
		add_beveled_box(gate, Vector3(s_f * px, gy + base_h * 0.5, 0.0), Vector3(2.4, base_h, 2.4), _stone_mat, Vector3.ZERO, 0.12)
		add_beveled_box(gate, Vector3(s_f * px, 2.34, 0.0), Vector3(2.62, 0.28, 2.62), _stone_dark_mat, Vector3.ZERO, 0.06)
		add_fluted_column(gate, Vector3(s_f * px, 5.55, 0.0), 0.44, 6.4, _crimson_mat, 12)
		add_torus(gate, Vector3(s_f * px, 2.68, 0.0), 0.54, 0.09, _gold_mat)
		add_torus(gate, Vector3(s_f * px, 8.20, 0.0), 0.52, 0.09, _gold_mat)
		# Hanging imperial silk lanterns well clear of the central lane
		add_cylinder(gate, Vector3(s_f * (px - 1.35), 7.65, 0.0), 0.03, 0.03, 0.90, _gold_mat)
		add_sphere(gate, Vector3(s_f * (px - 1.35), 6.90, 0.0), 0.44, _lantern_glow_mat, Vector3(1.0, 1.25, 1.0))

	var span := px * 2.0 + 2.4
	add_beveled_box(gate, Vector3(0.0, 8.45, 0.0), Vector3(span, 0.86, 1.45), _crimson_mat, Vector3.ZERO, 0.08)
	add_beveled_box(gate, Vector3(0.0, 9.08, 0.0), Vector3(span + 1.0, 0.34, 1.72), _gold_mat, Vector3.ZERO, 0.05)
	# Central jade imperial plaque offset forward (+0.84) to guarantee zero Z-fighting
	add_beveled_box(gate, Vector3(0.0, 8.48, 0.84), Vector3(4.2, 1.15, 0.22), _gold_mat, Vector3.ZERO, 0.04)
	add_beveled_box(gate, Vector3(0.0, 8.48, 0.98), Vector3(3.6, 0.78, 0.12), _jade_glow_mat, Vector3.ZERO, 0.03)
	# Sweeping upturned jade pagoda eave crowning the gate
	add_curved_roof_eave(gate, Vector3(0.0, 9.35, 0.0), span + 3.8, 3.8, 1.85, _jade_roof_mat, 0.72)
	add_horn(gate, Vector3(-span * 0.5 - 1.5, 10.15, 0.0), 0.18, 1.10, _gold_mat, 0.42, Vector3(0.0, 90.0, 30.0))
	add_horn(gate, Vector3(span * 0.5 + 1.5, 10.15, 0.0), 0.18, 1.10, _gold_mat, 0.42, Vector3(0.0, -90.0, -30.0))


# ==============================================================================
# CONTINUOUS 380m x 520m MISTY CHINESE MOUNTAIN RANGE HEIGHTFIELD
# ==============================================================================

func _build_continuous_great_wall_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Winding imperial stone battlement climb from Start Plaza -> 10m Watchtower Hook Wall
		{
			"width": 12.0,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(12.0, 3.6, -22.0),
				Vector3(26.0, 8.0, -35.0),
				Vector3(22.0, 11.6, -49.0),
				Vector3(16.0, 14.0, -58.0),
			],
		},
		# Act 2A: Battlement approach curving west from CP1 -> Pagoda Lift Waiting Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(16.0, 24.0, -79.0),
				Vector3(4.0, 27.5, -89.0),
				Vector3(-8.0, 31.0, -96.0),
			],
		},
		# Act 2B: Narrow uphill ramp from Battle Plaza -> CP2 Crimson Watchtower
		# (Player MUST cross the narrow Headwind Stone-Gear Treadmill Bridge over Carved Chasm #1!)
		{
			"width": 10.5,
			"waypoints": [
				Vector3(-12.0, 45.6, -138.0),
				Vector3(-14.0, 50.0, -147.0),
				Vector3(-14.0, 54.0, -155.0),
			],
		},
		# Act 3: Switchback climbing east from Drum Roller Landing -> 16m Fortress Pylon Base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(-14.0, 58.0, -215.0),
				Vector3(-2.0, 64.0, -225.0),
				Vector3(10.0, 70.0, -231.0),
			],
		},
		# Act 4A: Ridge approach from CP3 Sky Pagoda Terrace -> CP4 Dragon's Spine Gate
		{
			"width": 12.2,
			"waypoints": [
				Vector3(10.0, 86.0, -254.0),
				Vector3(4.0, 90.0, -264.0),
				Vector3(0.0, 94.0, -274.0),
			],
		},
		# Act 4B: Final Celestial Temple Summit Ramp from Jade Phase-Bridge Landing -> Summit Plaza
		{
			"width": 12.6,
			"waypoints": [
				Vector3(0.0, 101.0, -340.0),
				Vector3(0.0, 108.5, -363.0),
				Vector3(0.0, 116.0, -385.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 Watchtower Hook Catch Terrace (base of 10m Watchtower Hook Cliff)
		{"pos": Vector3(16.0, 14.0, -58.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# Checkpoint 1 — Jade Dragon Gate (top of 10m Watchtower Hook Cliff)
		{"pos": Vector3(16.0, 24.0, -73.0), "rx": 10.5, "rz": 9.2, "cliff_transition": 0.22},
		# Act 2 Pagoda Lift Waiting Deck (base of 14m Lantern-Lift Cliff)
		{"pos": Vector3(-8.0, 31.0, -96.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Act 2 Pagoda Lift Top Deck (launch ledge for Narrow Headwind Treadmill Bridge)
		{"pos": Vector3(-8.0, 45.0, -109.0), "rx": 9.2, "rz": 6.0, "cliff_transition": 0.22},
		# Act 2 Battle Plaza (landing ledge after Headwind Bridge + Imperial Lion Charger arena)
		{"pos": Vector3(-12.0, 45.6, -135.0), "rx": 10.5, "rz": 6.4, "cliff_transition": 0.22},
		# Checkpoint 2 — Crimson Watchtower
		{"pos": Vector3(-14.0, 54.0, -159.0), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Act 3 Mid-Gorge Terrace (between Jade Lantern Carousel Chasm #2 & Drum Roller Pit #3)
		{"pos": Vector3(-14.0, 57.0, -187.0), "rx": 8.8, "rz": 6.5, "cliff_transition": 0.22},
		# Act 3 Drum Roller Landing Terrace (north side of Carved Chasm #3)
		{"pos": Vector3(-14.0, 58.0, -212.0), "rx": 8.5, "rz": 6.8, "cliff_transition": 0.22},
		# Act 3 Imperial Fortress Pylon Base Staging Terrace (base of 16m Pylon Cliff)
		{"pos": Vector3(10.0, 70.0, -231.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Checkpoint 3 — Sky Pagoda Terrace (top of 16m Fortress Pylon Cliff)
		{"pos": Vector3(10.0, 86.0, -247.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 3 Sole Rare +1 Life High Cloud-Pagoda Balcony (reached ONLY via 3-hook aerial swing!)
		{"pos": Vector3(36.5, 94.5, -246.0), "rx": 5.6, "rz": 5.4, "cliff_transition": 0.20},
		# Checkpoint 4 — Dragon's Spine Gate (launch ledge for Tailwind Dragon-Draft Boost Runway)
		{"pos": Vector3(0.0, 94.0, -278.0), "rx": 11.2, "rz": 9.0, "cliff_transition": 0.22},
		# Act 4 Boost Landing & Jade Phase-Bridge Staging Deck
		{"pos": Vector3(0.0, 93.5, -309.0), "rx": 8.8, "rz": 5.5, "cliff_transition": 0.22},
		# Act 4 Jade Phase-Bridge Landing Deck
		{"pos": Vector3(0.0, 101.0, -337.0), "rx": 8.5, "rz": 5.5, "cliff_transition": 0.22},
		# Celestial Temple Summit Plaza (y = 116m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	_chasms = [
		# Carved Chasm #1: Battlement Headwind Trench (spanned by Narrow Headwind Treadmill Bridge)
		{"center": Vector3(-8.0, 45.0, -122.5), "rx": 14.5, "rz": 6.6, "depth": 36.0},
		# Carved Chasm #2: Jade Lantern Carousel Chasm (between CP2 and Mid-Gorge Terrace)
		{"center": Vector3(-14.0, 55.0, -174.5), "rx": 18.0, "rz": 7.2, "depth": 38.0},
		# Carved Chasm #3: Spinning Imperial Drum Roller Pit (spanned directly by RollerPlatform)
		{"center": Vector3(-14.0, 57.0, -199.5), "rx": 16.0, "rz": 6.2, "depth": 38.0},
		# Carved Chasm #4: 36m Drop beneath the 3-Hook Cloud-Pagoda +1 Life Aerial Swing!
		{"center": Vector3(26.0, 86.0, -246.0), "rx": 4.8, "rz": 9.5, "depth": 36.0},
		# Carved Chasm #5: Dragon's Spine Boost Chasm (spanned by Tailwind Boost Runway + jump gap)
		{"center": Vector3(0.0, 94.0, -296.0), "rx": 16.5, "rz": 8.6, "depth": 40.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "GreatWall_MistyMountainRange",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 256,
		"mist_base_y": MIST_BASE_Y,
		"seed": 6088,
		"ridge_amp": 24.0,
		"path_blend_width": 15.0,
		"shoulder_width": 1.6,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": GW_PATH_COLOR,
		"shoulder_color": GW_SHOULDER_COLOR,
		"slope_color": GW_SLOPE_COLOR,
		"cliff_color": GW_CLIFF_COLOR,
		"accent_color": Color(0.28, 0.46, 0.34),
	})


# ==============================================================================
# ACT 1: IMPERIAL GATE & 10m WATCHTOWER SWING-HOOK WALL (y = 0m -> 24m)
# ==============================================================================

func _build_act_1_gate_and_watchtower_climb() -> void:
	# Original Themed NPCs on the winding battlement climb:
	# 1. Imperial Terracotta Pusher guarding the east hairpin bend
	var pusher_pos := Vector3(24.5, _eval_mountain_y(24.5, -38.0) + 0.05, -38.0)
	var terracotta_pusher := AdvancedEnemyKit.spawn_pusher(
		_hazards_root,
		self,
		pusher_pos,
		Vector3(-1.0, 0.0, 0.0),
		THEME_ID,
		{"name": "Imperial Terracotta Pusher"}
	)
	register_monster(terracotta_pusher)

	# 2. Firework Lobber overlooking the upper Act 1 battlement curve
	var lobber_pos := Vector3(18.0, _eval_mountain_y(18.0, -49.5) + 0.05, -49.5)
	var firework_lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		lobber_pos,
		THEME_ID,
		{"name": "Imperial Firework Lobber"}
	)
	register_monster(firework_lobber)

	spawn_sign(
		_course_root,
		Vector3(22.6, 14.0, -56.0),
		"WATCHTOWER GOLDEN-RING WALL (10m)!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-28.0
	)

	# 10m Sheer Watchtower Cliff embedded into the continuous mountain (y = 14m -> 24m)
	build_sheer_cliff(
		Vector3(16.0, 14.0, -63.0),
		Vector3(16.0, 24.0, -65.0),
		14.0,
		9.0,
		_terrain_mat,
		_terrain_cfg({"name": "Act1_WatchtowerHookCliff", "seed": 6091, "lower_terrace_depth": 7.0})
	)

	# Weathered stone & crimson pilasters framing the 10m watchtower climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(16.0 + sx, 19.0, -62.9), Vector3(1.5, 10.8, 1.7), _stone_mat)
		add_beveled_box(_props_root, Vector3(16.0 + sx, 24.5, -62.9), Vector3(1.75, 0.36, 1.95), _stone_dark_mat)

	var watchtower_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(16.0, 14.0, -62.6),
		Vector3(0.0, 0.0, 1.0),
		10.0,
		THEME_ID,
		{
			"name_prefix": "Act1WatchtowerHook",
			"first_y": 2.6,
			"step_y": 3.4,
			"zigzag_x": 1.65,
			"outset": 0.48,
			"grab_radius": 2.45,
		}
	)
	for gp in watchtower_hooks:
		register_grab_point(gp)
		# Bolted crimson-and-gold horizontal crossbar aligned to exact hook Y & Z!
		add_beveled_box(_props_root, Vector3(16.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(13.8, 0.44, 0.56), _crimson_mat)
		add_beveled_box(_props_root, Vector3(16.0, gp.position.y + 0.08, gp.position.z - 0.04), Vector3(13.4, 0.14, 0.10), _gold_mat)

	# Checkpoint 1 — Jade Dragon Gate (y = 24m)
	add_checkpoint_plaza(1, "1. JADE DRAGON GATE", Vector3(16.0, 24.0, -73.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 9.0,
		"progress": 0.22,
		"mascot_accent": IMPERIAL_VERMILION,
		"mascot_quote": "AH, YOUNG DISCIPLE! GOLDEN RINGS AND A HEAVY THIRD LEG BRING ENLIGHTENMENT!",
		"cheer_quotes": [
			"AH, YOUNG DISCIPLE! GOLDEN RINGS AND A HEAVY THIRD LEG BRING ENLIGHTENMENT!",
			"HOLD RMB TO GRAB, PUMP WITH WASD, AND LAUNCH WITH SPACE!",
			"THE CELESTIAL TEMPLE SHINES ABOVE THE JADE MIST!",
		],
		"sign_text": "JADE DRAGON GATE — 24m\nIMPERIAL LANTERN-LIFT AHEAD!",
	}))


# ==============================================================================
# ACT 2: 14m PAGODA LIFT & BATTLEMENT HEADWIND TRENCH (y = 24m -> 54m)
# ==============================================================================

func _build_act_2_pagoda_lift_and_headwind_trench() -> void:
	# 14m Sheer Carved Granite Cliff cleanly embedded into the hillside (y = 31m -> 45m)
	build_sheer_cliff(
		Vector3(-8.0, 31.0, -101.5),
		Vector3(-8.0, 45.0, -103.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act2_PagodaLiftCliff", "seed": 6095, "lower_terrace_depth": 7.5})
	)

	# Flush upper step-off lip at y = 45.0 (front edge at z = -101.5 -> exact 0.6m from elevator deck!)
	add_box(_course_root, Vector3(-8.0, 44.75, -102.3), Vector3(8.2, 0.5, 1.6), _stone_dark_mat, Vector3.ZERO, true)

	# Side Vermilion & Gold Guide Rails ONLY — ZERO top bar above the elevator (100% open sky!)
	for sx in [-3.4, 3.4]:
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 38.0, -101.0), Vector3(0.46, 14.4, 0.46), _crimson_mat)
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 38.0, -98.4), Vector3(0.18, 14.0, 0.18), _gold_mat)

	# 14m Open-Sky Imperial Lantern-Lift Elevator (y = 31m -> 45m)
	var lower_terrace_y := 31.0
	var upper_terrace_y := 45.0
	var lift_size := Vector3(5.6, 0.55, 5.0)
	var lift_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, lift_size)
	lift_vis.position.y = lift_size.y * 0.5
	var lift_origin_y := lower_terrace_y + lift_size.y * 0.5 + 0.04
	var lift_travel_h := (upper_terrace_y - lower_terrace_y) - lift_size.y
	var pagoda_lift := MovingPlatformKit.spawn_elevator(
		_course_root,
		Vector3(-8.0, lift_origin_y, -98.4),
		lift_travel_h,
		lift_size,
		lift_vis,
		{
			"name": "ImperialLanternLift",
			"speed": 3.2,
			"pause_sec": 1.35,
			"phase": 0.0,
		}
	)
	register_moving_platform(pagoda_lift)

	spawn_sign(
		_course_root,
		Vector3(-14.2, 31.0, -96.4),
		"IMPERIAL LANTERN-LIFT (14m)!\nRIDE THE OPEN-SKY ELEVATOR UP THE GRANITE CLIFF!",
		24.0
	)

	# --- CARVED CHASM #1: NARROW RAILED HEADWIND STONE-GEAR TREADMILL BRIDGE ---
	# Spans Carved Chasm #1 (z = -115.4 to z = -129.6) so the player MUST fight upstream (+Z)
	# while timing the auto-grounded Dragon-Ram Wall Piston!
	var headwind_bridge := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-8.0, 44.92, -122.5),
		Vector3(4.6, 0.55, 14.2),
		Vector3(0.0, 0.0, 1.0),
		4.8,
		THEME_ID,
		{
			"name": "ImperialHeadwindBridge",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(headwind_bridge)

	spawn_sign(
		_course_root,
		Vector3(-3.0, 45.0, -113.8),
		"HEADWIND STONE-GEAR BRIDGE!\nFIGHT UPSTREAM & DODGE THE DRAGON-RAM PISTON!",
		-22.0
	)

	# Explicit abyss kill box deep beneath Carved Chasm #1
	add_abyss_kill_box(AABB(Vector3(-24.0, 10.0, -132.0), Vector3(32.0, 18.0, 19.0)))

	# Auto-grounded Dragon-Ram Wall Piston #1 beside the Headwind Bridge
	var piston_1 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		Vector3(-4.4, 46.55, -122.5),
		Vector3(-1.0, 0.0, 0.0),
		3.4,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "DragonRamPiston_1",
			"phase": 0.0,
			"recess_duration": 1.65,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_1)

	# Auto-grounded Dragon-Ram Wall Piston #2 guarding the narrow uphill ramp toward CP2
	var piston_2 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		Vector3(-8.2, 51.0, -147.0),
		Vector3(-1.0, 0.0, 0.0),
		3.6,
		Vector3(2.2, 2.2, 0.85),
		THEME_ID,
		{
			"name": "DragonRamPiston_2",
			"phase": 1.5,
			"recess_duration": 1.50,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_2)

	# Imperial Lion Charger patrolling the Battle Plaza after the Headwind Bridge
	var lion_charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(-12.5, 45.65, -135.0),
		THEME_ID,
		{"name": "Imperial Lion Guardian"}
	)
	register_monster(lion_charger)

	# Strategic ED Pill on Battle Plaza for brute-force swing & push power!
	var ed1_y := _eval_mountain_y(-17.0, -133.5)
	spawn_ed_pill(Vector3(-17.0, ed1_y + 0.18, -133.5), 1.72, 16.0)

	# Checkpoint 2 — Crimson Watchtower (y = 54m)
	add_checkpoint_plaza(2, "2. CRIMSON WATCHTOWER", Vector3(-14.0, 54.0, -159.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.45,
		"mascot_accent": IMPERIAL_GOLD,
		"mascot_quote": "MAGNIFICENT KUNG-FU BALANCE! RIDE THE JADE LANTERN CAROUSEL ACROSS DRAGON GORGE!",
		"cheer_quotes": [
			"MAGNIFICENT KUNG-FU BALANCE! RIDE THE JADE LANTERN CAROUSEL ACROSS DRAGON GORGE!",
			"BE LIKE WATER — EXCEPT HEAVIER AND SLIGHTLY SQUEAKY!",
			"WATCH YOUR STEP ON THE SPINNING IMPERIAL DRUM ROLLER!",
		],
		"sign_text": "CRIMSON WATCHTOWER — 54m\nDRAGON GORGE CAROUSEL & DRUM ROLLER AHEAD!",
	}))

	# Ornamental Crimson & Jade Paifang Gate framing the exit toward Dragon Gorge
	_build_paifang_gate_arch(Vector3(-14.0, 54.0, -166.2))


# ==============================================================================
# ACT 3: DRAGON GORGE (CAROUSEL + DRUM ROLLER) & 16m FORTRESS PYLON WALL
# ==============================================================================

func _build_act_3_dragon_gorge_and_fortress_pylon() -> void:
	# --- CARVED CHASM #2: JADE LANTERN CAROUSEL CHASM (z = -167 -> -181) ---
	var carousel_deck_size := Vector3(4.8, 0.55, 4.8)
	var carousel := MovingPlatformKit.spawn_orbiter(
		_course_root,
		Vector3(-14.0, 55.4, -174.5),
		5.4,
		4,
		carousel_deck_size,
		func() -> Node3D:
			return PlatformThemeFactory.make_deck_visual(THEME_ID, carousel_deck_size),
		{
			"name": "JadeLanternCarousel",
			"vertical_wheel": false,
			"speed": 0.56,
			"phase": 0.0,
		}
	)
	register_moving_platform(carousel)

	# Central grounded Jade Lantern Hub Pillar rising from the gorge floor
	var hub_floor_y := _eval_mountain_y(-14.0, -174.5) - 3.0
	var hub_h := maxf(18.0, 55.4 - hub_floor_y)
	add_fluted_column(_props_root, Vector3(-14.0, hub_floor_y + hub_h * 0.5, -174.5), 1.15, hub_h, _crimson_mat, 10)
	add_torus(_props_root, Vector3(-14.0, 55.2, -174.5), 1.55, 0.24, _gold_mat)
	add_sphere(_props_root, Vector3(-14.0, 57.0, -174.5), 0.62, _jade_glow_mat)

	# Explicit abyss kill volume deep beneath Carved Chasm #2
	add_abyss_kill_box(AABB(Vector3(-34.0, 14.0, -185.0), Vector3(40.0, 20.0, 20.0)))

	# --- CARVED CHASM #3: SPINNING IMPERIAL DRUM ROLLER PIT (z = -193 -> -206) ---
	# Spanned directly by a cylindrical RollerPlatform (radius 1.65, length 13.0, along Z)
	var drum_radius := 1.65
	var drum_length := 13.0
	var drum_origin := Vector3(-14.0, 57.05 - drum_radius, -199.5)
	var drum_vis := PlatformThemeFactory.make_roller_visual(THEME_ID, drum_radius, drum_length, true)
	var drum_roller := MovingPlatformKit.spawn_roller(
		_course_root,
		drum_origin,
		drum_radius,
		drum_length,
		drum_vis,
		{
			"name": "ImperialDrumRoller",
			"along_z": true,
			"spin_speed": 1.35,
			"push_strength": 0.80,
		}
	)
	register_moving_platform(drum_roller)

	# Grounded stone drum-axle cradles at both ends of Carved Chasm #3
	for ez in [-192.9, -206.1]:
		var cradle_y := _eval_mountain_y(-14.0, ez) - 2.0
		var cradle_h := maxf(3.0, (drum_origin.y + 0.3) - cradle_y)
		add_beveled_box(_props_root, Vector3(-14.0, cradle_y + cradle_h * 0.5, ez), Vector3(2.4, cradle_h, 0.9), _stone_dark_mat)

	spawn_sign(
		_course_root,
		Vector3(-8.4, 57.0, -191.8),
		"SPINNING IMPERIAL DRUM ROLLER!\nCOUNTER-STEER THE SPIN ACROSS THE GORGE!",
		-24.0
	)

	# Explicit abyss kill volume deep beneath Carved Chasm #3
	add_abyss_kill_box(AABB(Vector3(-32.0, 16.0, -208.0), Vector3(36.0, 20.0, 18.0)))

	# Swooping Crane/Dragon patrolling the switchback above Dragon Gorge
	var swooping_dragon := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(-2.0, 71.0, -224.0),
		THEME_ID,
		{"name": "Jade Sky Crane"}
	)
	register_monster(swooping_dragon)

	# Strategic Wank It Pickup on the switchback for agile dodges past the Jade Sky Crane!
	var wank_y := _eval_mountain_y(-5.0, -222.0)
	spawn_wank_it(Vector3(-5.0, wank_y + 0.18, -222.0), 0.48, 14.0)

	# Strategic ED Pill on a grounded imperial pedestal at the base of the 16m Fortress Pylon!
	var ped_y := _eval_mountain_y(4.2, -229.2)
	add_cylinder(_props_root, Vector3(4.2, ped_y + 0.35, -229.2), 0.72, 0.88, 0.70, _stone_dark_mat, Vector3.ZERO, true)
	add_torus(_props_root, Vector3(4.2, ped_y + 0.70, -229.2), 0.76, 0.08, _gold_mat)
	spawn_ed_pill(Vector3(4.2, ped_y + 0.80, -229.2), 1.72, 18.0)

	spawn_sign(
		_course_root,
		Vector3(16.2, 70.0, -229.2),
		"16m IMPERIAL FORTRESS PYLON WALL!\nGRAB THE ED PILL FOR GIANT-LEG SWING REACH!",
		-26.0
	)

	# 16m Sheer Imperial Fortress Pylon Cliff cleanly embedded into the hillside (y = 70m -> 86m)
	build_sheer_cliff(
		Vector3(10.0, 70.0, -237.0),
		Vector3(10.0, 86.0, -239.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_FortressPylonCliff", "seed": 6102, "lower_terrace_depth": 7.5})
	)

	# Monumental crimson-and-stone fortress ribs flanking the 16m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(10.0 + sx, 78.4, -236.4), Vector3(1.55, 17.2, 1.85), _crimson_mat)
		add_beveled_box(_props_root, Vector3(10.0 + sx, 87.1, -236.4), Vector3(1.85, 0.40, 2.15), _gold_mat)
	# Top crown crossbar
	add_beveled_box(_props_root, Vector3(10.0, 85.8, -236.4), Vector3(14.6, 0.65, 0.90), _crimson_mat)

	var fortress_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(10.0, 70.0, -236.5),
		Vector3(0.0, 0.0, 1.0),
		16.0,
		THEME_ID,
		{
			"name_prefix": "Act3FortressHook",
			"first_y": 2.8,
			"step_y": 3.55,
			"zigzag_x": 1.85,
			"outset": 0.50,
			"grab_radius": 2.35,
		}
	)
	for gp in fortress_hooks:
		register_grab_point(gp)
		# Bolted crimson-and-gold horizontal crossbar aligned to exact hook Y & Z!
		add_beveled_box(_props_root, Vector3(10.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.54, 0.70), _crimson_mat)
		add_beveled_box(_props_root, Vector3(10.0, gp.position.y + 0.08, gp.position.z + 0.03), Vector3(14.0, 0.16, 0.10), _gold_mat)

	# Checkpoint 3 — Sky Pagoda Terrace (y = 86m)
	add_checkpoint_plaza(3, "3. SKY PAGODA TERRACE", Vector3(10.0, 86.0, -247.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.72,
		"mascot_accent": Color(0.24, 0.86, 0.58),
		"mascot_quote": "16 METERS OF FORTRESS STONE CONQUERED! DARE THE 3-HOOK CLOUD BALCONY EAST FOR +1 LIFE!",
		"cheer_quotes": [
			"16 METERS OF FORTRESS STONE CONQUERED! DARE THE 3-HOOK CLOUD BALCONY EAST FOR +1 LIFE!",
			"YOU ARE ABOVE THE CLOUDS — FOCUS YOUR CHI INTO THAT THIRD LEG!",
			"DRAGON'S SPINE BOOST RUNWAY AWAITS JUST AHEAD!",
		],
		"sign_text": "SKY PAGODA TERRACE — 86m\nLOOK EAST: 3-HOOK AERIAL SWING TO CLOUD BALCONY (+1 LIFE)!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET: HIGH CLOUD-PAGODA BALCONY EAST ACROSS CARVED CHASM #4 ---
	# Requires completing a genuine 3-hook aerial pendulum swing on bolted crimson-and-gold
	# overhead cantilever jibs across a sheer 36m drop!
	var secret_hook_positions: Array[Vector3] = [
		Vector3(22.2, 89.0, -246.2),
		Vector3(26.0, 91.8, -245.6),
		Vector3(29.8, 94.6, -246.2),
	]
	for i in range(secret_hook_positions.size()):
		var hp: Vector3 = secret_hook_positions[i]
		# Grounded crimson-and-gold cantilever mast anchored into the northern mountainside
		var mast_x := hp.x
		var mast_z := hp.z - 5.8
		var mast_base_y := _eval_mountain_y(mast_x, mast_z) - 3.0
		var mast_top_y := hp.y + 2.1
		var mast_h := maxf(6.0, mast_top_y - mast_base_y)
		add_beveled_box(_props_root, Vector3(mast_x, mast_base_y + mast_h * 0.5, mast_z), Vector3(0.68, mast_h, 0.68), _crimson_mat)
		# Bolted crimson-and-gold overhead cantilever jib extending south over the 36m drop + drop rod
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y - 0.22, (mast_z + hp.z) * 0.5), Vector3(0.46, 0.44, 6.2), _crimson_mat)
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y + 0.04, (mast_z + hp.z) * 0.5), Vector3(0.24, 0.12, 6.3), _gold_mat)
		add_beveled_box(_props_root, hp + Vector3(0.0, 0.95, 0.0), Vector3(0.18, 1.9, 0.18), _gold_mat)
		var gp := ClimbableGrabPoint.spawn_grab_point(
			_course_root,
			hp,
			THEME_ID,
			{
				"name": "CloudPagodaAerialHook_%d" % i,
				"normal": Vector3(-1.0, 0.0, 0.0),
				"grab_radius": 2.35,
			}
		)
		register_grab_point(gp)

	# Deep abyss kill volume inside Carved Chasm #4 (36m Drop) beneath the 3 aerial hooks
	add_abyss_kill_box(AABB(Vector3(20.0, 42.0, -257.0), Vector3(12.0, 18.0, 22.0)))

	# Decorative crimson-and-gold pagoda railing posts crowning the Cloud-Pagoda Balcony
	for bz in [-250.2, -241.8]:
		add_beveled_box(_props_root, Vector3(40.8, 95.1, bz), Vector3(0.26, 1.25, 0.26), _crimson_mat)
		add_sphere(_props_root, Vector3(40.8, 95.85, bz), 0.18, _gold_mat)
	add_beveled_box(_props_root, Vector3(40.8, 95.62, -246.0), Vector3(0.16, 0.16, 8.6), _gold_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(37.2, 94.5, -246.0),
		_player_node,
		{
			"name": "OneUp_GreatWall_CloudPagodaBalcony",
			"claim_reason": "CLOUD PAGODA BALCONY +1 LIFE!",
			"accent_color": IMPERIAL_GOLD,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: DRAGON'S SPINE BOOST & CELESTIAL TEMPLE SUMMIT (y = 86m -> 116m)
# ==============================================================================

func _build_act_4_dragons_spine_and_summit() -> void:
	# Checkpoint 4 — Dragon's Spine Gate (y = 94m)
	add_checkpoint_plaza(4, "4. DRAGON'S SPINE GATE", Vector3(0.0, 94.0, -278.0), _terrain_cfg({
		"radius_x": 10.8,
		"radius_z": 9.0,
		"progress": 0.86,
		"mascot_accent": IMPERIAL_VERMILION,
		"mascot_quote": "RIDE THE DRAGON-DRAFT BOOST RUNWAY OVER THE CHASM TO THE CELESTIAL TEMPLE!",
		"cheer_quotes": [
			"RIDE THE DRAGON-DRAFT BOOST RUNWAY OVER THE CHASM TO THE CELESTIAL TEMPLE!",
			"TIME THE FOUR JADE PHASE-BLOCKS WITH INNER PEACE!",
			"THE THREE-TIER GOLDEN PAGODA AWAITS AT 116 METERS!",
		],
		"sign_text": "DRAGON'S SPINE GATE — 94m\nTAILWIND BOOST RUNWAY -> JADE PHASE-BRIDGE AHEAD!",
	}))

	# --- CARVED CHASM #5: NARROW RAILED TAILWIND DRAGON-DRAFT SPEED-BOOST RUNWAY ---
	# Extends 12.2m over Carved Chasm #5 (z = -286.9 to z = -299.1) with a thrilling
	# 4.8m chasm launch gap (z = -299.1 to z = -303.9) onto the Boost Landing Deck!
	var boost_runway := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 93.85, -293.0),
		Vector3(4.6, 0.55, 12.2),
		Vector3(0.0, 0.0, -1.0),
		8.2,
		THEME_ID,
		{
			"name": "DragonDraftBoostRunway",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(boost_runway)

	spawn_sign(
		_course_root,
		Vector3(5.6, 94.0, -285.8),
		"DRAGON-DRAFT BOOST RUNWAY!\nRIDE THE TAILWIND & LAUNCH ACROSS THE CHASM!",
		-24.0
	)

	# Explicit abyss kill volume deep beneath Carved Chasm #5
	add_abyss_kill_box(AABB(Vector3(-22.0, 50.0, -308.0), Vector3(44.0, 22.0, 24.0)))

	# --- 4-BLOCK JADE PHASE-BLOCK BRIDGE (z = -316.8 -> -329.4, ascending y = 94.6m -> 100.0m) ---
	var block_size := Vector3(5.4, 0.55, 3.6)
	var block_positions: Array[Vector3] = [
		Vector3(0.0, 94.6, -316.8),
		Vector3(0.0, 96.4, -321.0),
		Vector3(0.0, 98.2, -325.2),
		Vector3(0.0, 100.0, -329.4),
	]
	for i in range(block_positions.size()):
		var group_idx := i % 2
		var accent := Color(0.22, 0.90, 0.60) if group_idx == 0 else Color(0.98, 0.72, 0.20)
		var b_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, block_size, accent)
		var pblock := MovingPlatformKit.spawn_phase_block(
			_course_root,
			block_positions[i],
			block_size,
			b_vis,
			{
				"name": "JadePhaseBlock_%d" % i,
				"group_idx": group_idx,
				"beat_period": 2.8,
				"warn_window": 0.60,
			}
		)
		register_moving_platform(pblock)

	# Imperial stone & crimson lantern columns lining the final Celestial Temple summit ascent (grounded!)
	for i in range(6):
		var u := float(i) / 5.0
		var rz := lerpf(-343.0, -382.0, u)
		for sx in [-6.8, 6.8]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 0.35, rz), Vector3(0.95, 1.2, 0.95), _stone_mat)
			add_fluted_column(_props_root, Vector3(sx, gy + 2.35, rz), 0.22, 3.2, _crimson_mat, 10)
			add_sphere(_props_root, Vector3(sx, gy + 4.25, rz), 0.34, _lantern_glow_mat, Vector3(1.0, 1.2, 1.0))

	# Summit Plaza — Celestial Temple Summit (y = 116m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": IMPERIAL_GOLD,
		"mascot_accent": IMPERIAL_VERMILION,
		"summit_title": "CELESTIAL SKY DRAGON TEMPLE",
		"summit_sign_text": "GRANDMASTER OF THE GREAT WALL!\n116m TO THE CELESTIAL TEMPLE!",
		"summit_mascot_quote": "BOW TO THE NEW GRANDMASTER! EVEN SISYPHUS WOULD STUDY UNDER YOUR THIRD LEG!",
	}))


# ==============================================================================
# GLOBAL LANDMARK: THREE-TIER GOLDEN IMPERIAL PAGODA TEMPLE (GROUNDED!)
# ==============================================================================

func _build_celestial_pagoda_temple_landmark(summit_pos: Vector3) -> void:
	var temple := Node3D.new()
	temple.name = "CelestialPagodaTempleLandmark"
	temple.position = summit_pos + Vector3(0.0, 0.0, -14.5)
	_props_root.add_child(temple)

	# Deep grounded imperial stone dais anchored cleanly into _eval_mountain_y
	var dais_floor_y := _eval_mountain_y(temple.position.x, temple.position.z) - summit_pos.y - 6.0
	var dais_h := maxf(8.0, 1.4 - dais_floor_y)
	add_beveled_box(temple, Vector3(0.0, dais_floor_y + dais_h * 0.5, 0.0), Vector3(23.0, dais_h, 16.0), _stone_mat, Vector3.ZERO, 0.24)
	add_beveled_box(temple, Vector3(0.0, 1.75, 0.0), Vector3(19.2, 1.10, 13.0), _stone_dark_mat, Vector3.ZERO, 0.16)

	# Tier 1 — Grand Vermilion Sanctuary Hall + Fluted Colonnade + Sweeping Jade & Gold Eave
	add_beveled_box(temple, Vector3(0.0, 5.6, 0.0), Vector3(14.8, 6.6, 10.0), _crimson_mat, Vector3.ZERO, 0.14)
	add_beveled_box(temple, Vector3(0.0, 5.5, 5.12), Vector3(6.8, 3.8, 0.20), _jade_glow_mat, Vector3.ZERO, 0.04)
	for cx in [-8.0, -4.0, 4.0, 8.0]:
		add_fluted_column(temple, Vector3(cx, 5.6, 5.4), 0.42, 6.8, _crimson_mat, 12)
		add_torus(temple, Vector3(cx, 2.45, 5.4), 0.52, 0.09, _gold_mat)
		add_torus(temple, Vector3(cx, 8.70, 5.4), 0.50, 0.09, _gold_mat)
	add_curved_roof_eave(temple, Vector3(0.0, 9.15, 0.0), 21.8, 15.2, 2.6, _jade_roof_mat, 0.92)
	add_beveled_box(temple, Vector3(0.0, 9.05, 0.0), Vector3(16.2, 0.36, 11.2), _gold_mat, Vector3.ZERO, 0.06)

	# Tier 2 — Golden Imperial Pavilion Chamber + Sweeping Jade Roof
	add_beveled_box(temple, Vector3(0.0, 14.3, 0.0), Vector3(10.8, 5.4, 7.8), _crimson_mat, Vector3.ZERO, 0.12)
	add_beveled_box(temple, Vector3(0.0, 14.3, 4.02), Vector3(5.0, 2.6, 0.18), _jade_glow_mat, Vector3.ZERO, 0.04)
	for cx in [-5.8, 5.8]:
		for cz in [-4.2, 4.2]:
			add_fluted_column(temple, Vector3(cx, 14.3, cz), 0.34, 5.6, _gold_mat, 10)
	add_curved_roof_eave(temple, Vector3(0.0, 17.25, 0.0), 16.8, 12.4, 2.5, _jade_roof_mat, 0.86)
	add_beveled_box(temple, Vector3(0.0, 17.15, 0.0), Vector3(11.8, 0.32, 8.8), _gold_mat, Vector3.ZERO, 0.05)

	# Tier 3 — Celestial Golden Pagoda Crown + Dragon-Horn Ridge Finials + Jade Beacon Spire
	add_beveled_box(temple, Vector3(0.0, 21.8, 0.0), Vector3(7.4, 4.4, 5.6), _crimson_mat, Vector3.ZERO, 0.10)
	add_beveled_box(temple, Vector3(0.0, 21.8, 2.92), Vector3(3.4, 2.0, 0.16), _lantern_glow_mat, Vector3.ZERO, 0.03)
	add_curved_roof_eave(temple, Vector3(0.0, 24.2, 0.0), 12.6, 9.6, 2.8, _gold_mat, 0.88)
	add_horn(temple, Vector3(-4.2, 26.8, 0.0), 0.22, 1.4, _gold_mat, 0.44, Vector3(0.0, 90.0, 24.0))
	add_horn(temple, Vector3(4.2, 26.8, 0.0), 0.22, 1.4, _gold_mat, 0.44, Vector3(0.0, -90.0, -24.0))
	add_ornate_dome(temple, Vector3(0.0, 27.2, 0.0), 1.15, 1.45, _gold_mat, 12)
	add_cylinder(temple, Vector3(0.0, 29.8, 0.0), 0.14, 0.26, 3.8, _gold_mat)
	add_sphere(temple, Vector3(0.0, 32.0, 0.0), 0.78, _jade_glow_mat)

	# Warm golden sanctuary uplight
	var temple_light := OmniLight3D.new()
	temple_light.light_color = Color(1.0, 0.78, 0.42)
	temple_light.light_energy = 2.0
	temple_light.omni_range = 36.0
	temple_light.position = Vector3(0.0, 14.0, 9.0)
	temple.add_child(temple_light)


func _build_paifang_gate_arch(pos: Vector3) -> void:
	var gate := Node3D.new()
	gate.name = "CrimsonWatchtowerPaifang"
	gate.position = pos
	_props_root.add_child(gate)

	for sx in [-5.8, 5.8]:
		var gy := _eval_mountain_y(pos.x + sx, pos.z) - pos.y - 0.8
		var col_h := maxf(7.8, 7.8 - gy)
		add_fluted_column(gate, Vector3(sx, gy + col_h * 0.5, 0.0), 0.48, col_h, _crimson_mat, 10)
		add_torus(gate, Vector3(sx, maxf(0.4, gy + 1.2), 0.0), 0.65, 0.14, _gold_mat)
	add_beveled_box(gate, Vector3(0.0, 7.5, 0.0), Vector3(13.2, 0.85, 1.15), _crimson_mat, Vector3.ZERO, 0.08)
	add_beveled_box(gate, Vector3(0.0, 8.05, 0.0), Vector3(13.8, 0.28, 1.35), _gold_mat, Vector3.ZERO, 0.04)
	add_curved_roof_eave(gate, Vector3(0.0, 8.35, 0.0), 15.2, 3.4, 1.65, _jade_roof_mat, 0.62)

	for lx in [-3.4, 0.0, 3.4]:
		add_sphere(gate, Vector3(lx, 6.50, 0.0), 0.40, _lantern_glow_mat, Vector3(1.0, 1.25, 1.0))


# ==============================================================================
# LIVING WORLD SCENERY: PAGODAS, CHERRY BLOSSOMS, PINES, SPIKES & VISTAS
# ==============================================================================

func _build_living_great_wall_scenery() -> void:
	# 1. Distant misty mountain ring framing the horizon (radius 580m so vistas stay unobstructed)
	var vista_ridge_mat := make_terrain_shader_mat({
		"terrain_pattern": 0,
		"roughness": 0.90,
		"metallic": 0.02,
		"terrain_accent": Color(0.24, 0.36, 0.30),
	})
	build_mountain_ring(Vector3(0.0, 0.0, -200.0), 580.0, -36.0, 108.0, vista_ridge_mat, 606)

	# 2. Populate the ENTIRE 380m x 520m mountain range with 3-Tier LOD pagodas, cherry blossoms,
	#    mountain pines, rocks & wildlife — respecting all 5 carved chasms via chasm_checker!
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 6080,
			"front_max_z": 22.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 4.8,
			"building_clearance": 8.6,
			"wildlife_clearance": 5.6,
			"building_count": 36,
			"mid_building_count": 145,
			"far_building_count": 170,
			"wildlife_count": 34,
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
		foliage_rng.seed = 6089
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, _mountain, "grassy", foliage_rng)

		# 2b. Imperial pit hazard spikes lining EVERY carved mountain chasm floor!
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

	# 3. Distant Great Wall Horizon Landmarks (karst peaks, misty ridges & distant watchtowers)
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		THEME_ID,
		{
			"mist_y": MIST_BASE_Y,
			"center_z": -200.0,
		}
	)

	# 4. Grounded Flanking Imperial Watchtower Landmarks perched on adjacent mountain spurs
	var watchtower_spots: Array[Array] = [
		[-62.0, -78.0, 32.0, 2.1],
		[66.0, -162.0, -40.0, 2.2],
		[-64.0, -264.0, 52.0, 2.3],
	]
	for wt in watchtower_spots:
		var wx := float(wt[0])
		var wz := float(wt[1])
		var wy := _eval_mountain_y(wx, wz)
		if wy > MIST_BASE_Y + 2.0:
			LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
				_props_root,
				Vector3(wx, wy - 0.85, wz),
				float(wt[2]),
				THEME_ID,
				float(wt[3])
			)

	# 5. Warm Illuminated Crimson Imperial Lantern Posts framing plazas & checkpoints (grounded!)
	var lantern_spots: Array[Array] = [
		[-8.2, -5.5, true],
		[8.2, 5.5, false],
		[9.5, -55.5, true],
		[23.5, -70.0, true],
		[9.5, -76.5, false],
		[-14.8, -93.0, false],
		[-2.5, -108.0, true],
		[-21.2, -155.0, true],
		[-6.8, -162.5, false],
		[16.8, -234.5, false],
		[2.8, -244.5, true],
		[17.5, -250.0, false],
		[-8.5, -275.5, true],
		[8.5, -280.5, false],
	]
	for ls in lantern_spots:
		var lx := float(ls[0])
		var lz := float(ls[1])
		var ly := _eval_mountain_y(lx, lz)
		_spawn_imperial_lantern_post(Vector3(lx, ly - 0.12, lz), bool(ls[2]))


func _spawn_imperial_lantern_post(pos: Vector3, with_light: bool) -> void:
	var post := Node3D.new()
	post.name = "ImperialLanternPost"
	post.position = pos
	_props_root.add_child(post)

	add_beveled_box(post, Vector3(0.0, 0.38, 0.0), Vector3(0.62, 0.76, 0.62), _stone_dark_mat, Vector3.ZERO, 0.06)
	add_fluted_column(post, Vector3(0.0, 2.85, 0.0), 0.12, 4.4, _crimson_mat, 8)
	add_torus(post, Vector3(0.0, 4.95, 0.0), 0.24, 0.05, _gold_mat)
	add_sphere(post, Vector3(0.0, 5.38, 0.0), 0.36, _lantern_glow_mat, Vector3(1.0, 1.25, 1.0))
	add_curved_roof_eave(post, Vector3(0.0, 5.86, 0.0), 1.10, 1.10, 0.38, _jade_roof_mat, 0.22)

	if with_light:
		var omni := OmniLight3D.new()
		omni.light_color = LANTERN_GLOW
		omni.light_energy = 0.85
		omni.omni_range = 12.5
		omni.position = Vector3(0.0, 5.2, 0.0)
		post.add_child(omni)


# ==============================================================================
# GOLDEN-HOUR IMPERIAL MOUNTAIN ATMOSPHERE
# ==============================================================================

func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"sky_energy": 1.04,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.30,
		"cloud_drift_speed": 0.0030,
		"cloud_lit_color": Color(1.0, 0.94, 0.82),
		"cloud_shadow_color": Color(0.58, 0.64, 0.72),
		"cloud_silver_lining": 0.92,
		"sun_azimuth_deg": -36.0,
		"sun_elevation_deg": 32.0,
		"sun_disc_color": Color(1.0, 0.90, 0.72),
		"sun_disc_intensity": 1.75,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.84, 0.74, 0.60),
		"horizon_haze_strength": 0.22,
		"ground_mist_color": Color(0.72, 0.76, 0.74),
		"mist_upper_y": -28.0,
		"mist_lower_y": -38.0,
		"mist_center_z": -200.0,
		"sky_top": Color(0.18, 0.36, 0.68),
		"sky_horizon": Color(0.88, 0.76, 0.60),
		"ground_bottom": Color(0.18, 0.22, 0.20),
		"ground_horizon": Color(0.62, 0.58, 0.50),
		"ambient_sky_contrib": 0.74,
		"ambient_color": Color(0.66, 0.64, 0.68),
		"ambient_energy": 0.52,
		"tonemap_exposure": 1.00,
		"tonemap_white": 5.8,
		"ssao_enabled": true,
		"ssao_intensity": 1.70,
		"ssao_radius": 1.35,
		"fog_enabled": true,
		"fog_color": Color(0.74, 0.72, 0.68),
		"fog_light_energy": 1.00,
		"fog_density": 0.0009,
		"fog_depth_begin": 120.0,
		"fog_depth_end": 880.0,
		"fog_aerial": 0.36,
		"sun_color": Color(1.0, 0.88, 0.70),
		"sun_energy": 1.40,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-30.0, 38.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.38,
		"glow_strength": 0.78,
		"glow_bloom": 0.10,
		"glow_hdr_threshold": 1.15,
		"adjustment_enabled": true,
		"adjustment_brightness": 1.00,
		"adjustment_contrast": 1.07,
		"adjustment_saturation": 1.10,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "great_wall", world_env, sun)
