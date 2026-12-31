extends "res://scenes/levels/sculpted_level_base.gd"

## Map 5 (ADULT): Level 6 — Sky Dragon Great Wall
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous misty Chinese
## mountain range heightfield (`build_full_mountain`) + grounded 3-Tier LOD imperial
## scenery (`populate_entire_mountain_world`) + distant mountain pagoda vistas
## (`spawn_distant_vista_landmarks`) + foreground mountain foliage (`GroundFoliageKit`)
## + golden-hour atmosphere (`WorldAtmosphereKit`).
##
## 100% UNIQUE IMPERIAL FORTRESS ARCHITECTURE & OBSTACLE GAUNTLET:
## - Narrow 6.8–7.6m stone battlement wall-top with sheer cliff drop-offs on BOTH sides
##   and sharp 90-degree right-angle fortress turns (North -> East -> North -> West -> North).
## - Act 1 (0 -> 20m): Vermilion Imperial Gate Arch + Straight Battlement Bridge with
##   2 Crimson Palace "Door Dash" Breakaway Gates + 2 Terracotta Biters.
## - Act 2 (20 -> 50m): Sharp 90° East-then-North Fortress Walkway guarded by 3 Giant
##   Swinging Bronze Temple Bells + Steep Stone Ramp with Giant War-Drum Steamroller &
##   2 Dragon War-Drum Boulder Chutes + 2 Terracotta Biters + strategic ED Pill.
## - Act 3 (50 -> 84m): Huge Carved Mountain Abyss spanned by 4 Interlocking Counter-Rotating
##   Stone Gear Floors (+1.15 / -1.25 rad/s) + Pop-Up Imperial Pillar Grid Courtyard +
##   Monumental Square Watchtower Exterior Spiral + 14m Watchtower Golden-Ring Hook Climb
##   + Sole Rare +1 Life on a Side Pagoda Spire reached via an Imperial War-Catapult!
## - Act 4 (84 -> 114m): Overhead Imperial Dragon Crusher + Dual Gorge Crossing
##   (Dragon-Spine Tilting Imperial Domino Plank Bridge paired with Swinging Imperial Rope
##   Bridge) + Final Swinging Temple Bell + 2 Terracotta Biters + Imperial Lion Charger
##   -> Three-Tier Golden Imperial Pagoda Temple Summit (114m)!

const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ObstacleExpansionKit := preload("res://scenes/levels/obstacle_expansion_kit.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")
const ThemedLevelMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")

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
const SUMMIT_POS := Vector3(0.0, 114.0, -394.0)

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
var _terracotta_mat: StandardMaterial3D = null
var _bronze_mat: StandardMaterial3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "great_wall",
		"name": "6. Sky Dragon Great Wall",
		"subtitle": "Narrow imperial battlements, swinging temple bells, stone gears & watchtower spiral — 114m!",
		"mascot_name": "Master Bao",
		"length_m": 400,
		"height_m": 114,
	}


func _build_level() -> void:
	total_length = 400.0
	total_height = 114.0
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
		"opening_sign": "SKY DRAGON GREAT WALL — 114m!\nSMASH PALACE DOORS, DODGE BRONZE BELLS & CONQUER THE WATCHTOWER!",
	}))
	_build_start_plaza_imperial_gate()

	# 2. Act 1 — Imperial Gate & Palace Door Dash (y: 0 -> 20m)
	_build_act_1_imperial_gate_and_door_dash()

	# 3. Act 2 — Giant Swinging Bronze Temple Bells & Dragon-Drum Chute (y: 20 -> 50m)
	_build_act_2_temple_bells_and_dragon_drums()

	# 4. Act 3 — Interlocking Stone Gear Courtyard, Watchtower Spiral & 14m Hook Climb + Catapult +1 Life (y: 50 -> 84m)
	_build_act_3_gear_courtyard_spiral_and_hooks()

	# 5. Act 4 — Dragon-Spine Tilting Domino Bridge & Celestial Pagoda Summit (y: 84 -> 114m)
	_build_act_4_domino_bridge_and_summit()

	# 6. Global Landmark: Three-Tier Golden Imperial Pagoda Temple crowning Summit Plaza
	_build_celestial_pagoda_temple_landmark(SUMMIT_POS)

	# 7. Living World: Grounded Pagodas, Cherry Blossoms, Mountain Pines, Pit Spikes & Vistas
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
	_terracotta_mat = make_mat(Color(0.66, 0.38, 0.26), 0.78, 0.06)
	_bronze_mat = make_mat(Color(0.56, 0.42, 0.20), 0.34, 0.72)


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": GW_PATH_COLOR,
		"path_stripe_color": GW_STRIPE_COLOR,
		"shoulder_color": GW_SHOULDER_COLOR,
		"slope_color": GW_SLOPE_COLOR,
		"cliff_color": GW_CLIFF_COLOR,
		"strata_color": GW_STRATA_COLOR,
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
		add_cylinder(gate, Vector3(s_f * (px - 1.35), 7.65, 0.0), 0.03, 0.03, 0.90, _gold_mat)
		add_sphere(gate, Vector3(s_f * (px - 1.35), 6.90, 0.0), 0.44, _lantern_glow_mat, Vector3(1.0, 1.25, 1.0))

	var span := px * 2.0 + 2.4
	add_beveled_box(gate, Vector3(0.0, 8.45, 0.0), Vector3(span, 0.86, 1.45), _crimson_mat, Vector3.ZERO, 0.08)
	add_beveled_box(gate, Vector3(0.0, 9.08, 0.0), Vector3(span + 1.0, 0.34, 1.72), _gold_mat, Vector3.ZERO, 0.05)
	add_beveled_box(gate, Vector3(0.0, 8.48, 0.84), Vector3(4.2, 1.15, 0.22), _gold_mat, Vector3.ZERO, 0.04)
	add_beveled_box(gate, Vector3(0.0, 8.48, 0.98), Vector3(3.6, 0.78, 0.12), _jade_glow_mat, Vector3.ZERO, 0.03)
	add_curved_roof_eave(gate, Vector3(0.0, 9.35, 0.0), span + 3.8, 3.8, 1.85, _jade_roof_mat, 0.72)
	add_horn(gate, Vector3(-span * 0.5 - 1.5, 10.15, 0.0), 0.18, 1.10, _gold_mat, 0.42, Vector3(0.0, 90.0, 30.0))
	add_horn(gate, Vector3(span * 0.5 + 1.5, 10.15, 0.0), 0.18, 1.10, _gold_mat, 0.42, Vector3(0.0, -90.0, -30.0))


# ==============================================================================
# CONTINUOUS 380m x 520m MISTY CHINESE MOUNTAIN RANGE HEIGHTFIELD
# NARROW 6.8–7.6m CASTLE BATTLEMENT WALL-TOP + 90-DEGREE FORTRESS TURNS
# + MONUMENTAL SQUARE WATCHTOWER EXTERIOR SPIRAL!
# ==============================================================================

func _build_continuous_great_wall_mountain() -> void:
	var path_chains: Array = [
		# Act 1 (NORTH): Narrow straight imperial battlement bridge — Door Dash gauntlet (y: 0 -> 20m)
		{
			"width": 7.4,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(0.0, 5.0, -24.0),
				Vector3(0.0, 10.0, -42.0),
				Vector3(0.0, 15.0, -58.0),
				Vector3(0.0, 20.0, -74.0),
			],
		},
		# Act 2A (SHARP 90° TURN EAST): Razor-narrow 6.8m swinging-bell battlement walkway (y: 20 -> 26m)
		{
			"width": 6.8,
			"waypoints": [
				Vector3(7.0, 20.0, -80.0),
				Vector3(20.0, 22.0, -80.0),
				Vector3(36.0, 24.0, -80.0),
				Vector3(48.0, 26.0, -80.0),
			],
		},
		# Act 2B (SHARP 90° TURN NORTH): 3rd Temple Bell walkway -> Dragon War-Drum Chute Ramp (y: 26 -> 50m)
		{
			"width": 7.4,
			"waypoints": [
				Vector3(52.0, 26.0, -86.0),
				Vector3(52.0, 29.0, -98.0),
				Vector3(52.0, 32.0, -112.0),
				Vector3(52.0, 38.0, -126.0),
				Vector3(52.0, 44.0, -140.0),
				Vector3(52.0, 50.0, -153.0),
			],
		},
		# Act 3A (SQUARE WATCHTOWER EXTERIOR SPIRAL — South -> West -> North around giant fortress!)
		# Hugs the outside of the towering 17m x 21m Crimson Watchtower Core centered at (-18, -182)
		{
			"width": 7.0,
			"waypoints": [
				Vector3(-6.0, 53.5, -165.0),
				Vector3(-19.0, 55.8, -165.0),
				Vector3(-32.0, 58.0, -165.0),
			],
		},
		{
			"width": 6.8,
			"waypoints": [
				Vector3(-32.0, 58.0, -168.0),
				Vector3(-32.0, 61.0, -182.0),
				Vector3(-32.0, 64.0, -196.0),
			],
		},
		{
			"width": 7.2,
			"waypoints": [
				Vector3(-30.0, 64.0, -198.0),
				Vector3(-17.0, 67.0, -198.0),
				Vector3(-4.0, 70.0, -198.0),
			],
		},
		# Act 4A (NORTH): Narrow fortress ridge from CP3 Sky Watchtower -> Domino Bridgehead (y: 84 -> 88m)
		{
			"width": 7.2,
			"waypoints": [
				Vector3(-4.0, 84.0, -231.0),
				Vector3(-2.0, 86.0, -242.0),
				Vector3(0.0, 88.0, -252.0),
			],
		},
		# Act 4B (NORTH): Final Imperial Battlement Gauntlet from CP4 -> Celestial Pagoda Summit (y: 88.5 -> 114m)
		{
			"width": 7.4,
			"waypoints": [
				Vector3(0.0, 88.5, -300.0),
				Vector3(0.0, 95.0, -322.0),
				Vector3(0.0, 101.5, -344.0),
				Vector3(0.0, 108.0, -366.0),
				Vector3(0.0, 114.0, -384.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 10.5, "rz": 9.5, "cliff_transition": 0.26},
		# Checkpoint 1 — Imperial Gate Bastion (y = 20m, 90° turn East!)
		{"pos": Vector3(0.0, 20.0, -80.0), "rx": 8.6, "rz": 7.6, "cliff_transition": 0.22},
		# Act 2 East Corner Bastion (y = 26m, 90° turn North!)
		{"pos": Vector3(52.0, 26.0, -80.0), "rx": 7.4, "rz": 7.4, "cliff_transition": 0.22},
		# Act 2 Dragon-Drum Staging Bastion (y = 32m, mid-way between Bell #3 and Boulder Chutes)
		{"pos": Vector3(52.0, 32.0, -112.0), "rx": 6.8, "rz": 5.8, "cliff_transition": 0.22},
		# Checkpoint 2 — Bronze Bell Watchtower (y = 50m, 90° turn West into Gear Courtyard Abyss!)
		{"pos": Vector3(52.0, 50.0, -160.0), "rx": 9.2, "rz": 8.2, "cliff_transition": 0.22},
		# Act 3 West Gear Landing Courtyard (y = 53.5m, entrance to Square Watchtower Exterior Spiral)
		{"pos": Vector3(-6.0, 53.5, -160.0), "rx": 7.8, "rz": 7.6, "cliff_transition": 0.22},
		# Act 3 Watchtower Spiral SW & NW 90° Corner Bastions
		{"pos": Vector3(-32.0, 58.0, -165.0), "rx": 5.6, "rz": 5.6, "cliff_transition": 0.20},
		{"pos": Vector3(-32.0, 64.0, -198.0), "rx": 5.6, "rz": 5.6, "cliff_transition": 0.20},
		# Act 3 Watchtower Hook-Climb Staging Terrace (base of 14m Hook Cliff)
		{"pos": Vector3(-4.0, 70.0, -206.0), "rx": 8.8, "rz": 7.5, "cliff_transition": 0.22},
		# Checkpoint 3 — Sky Watchtower Terrace (y = 84m, top of 14m Hook Cliff + Imperial War-Catapult!)
		{"pos": Vector3(-4.0, 84.0, -224.0), "rx": 10.2, "rz": 8.6, "cliff_transition": 0.22},
		# Act 3 Sole Rare +1 Life Side Pagoda Spire (reached ONLY via Imperial War-Catapult!)
		{"pos": Vector3(34.0, 90.0, -224.0), "rx": 6.4, "rz": 6.2, "cliff_transition": 0.20},
		# Act 4 Dragon-Spine Domino Bridgehead (launch rim for Tilting Domino Bridge)
		{"pos": Vector3(0.0, 88.0, -254.0), "rx": 8.2, "rz": 5.8, "cliff_transition": 0.22},
		# Checkpoint 4 — Celestial Gate Courtyard (landing rim of Tilting Domino Bridge)
		{"pos": Vector3(0.0, 88.5, -293.5), "rx": 9.6, "rz": 7.6, "cliff_transition": 0.22},
		# Celestial Pagoda Summit Plaza (y = 114m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.28},
	]

	_chasms = [
		# Carved Chasm #1: Huge Imperial Stone Gear Abyss (spanned by 4 Counter-Rotating Stone Gears!)
		{"center": Vector3(22.0, 51.0, -160.0), "rx": 20.5, "rz": 11.5, "depth": 40.0},
		# Carved Chasm #2: War-Catapult Abyss (between CP3 Sky Watchtower and Side Pagoda Spire +1 Life!)
		{"center": Vector3(18.5, 84.0, -224.0), "rx": 10.5, "rz": 10.0, "depth": 38.0},
		# Carved Chasm #3: Dragon-Spine Gorge (spanned by Tilting Imperial Domino Plank Bridge!)
		{"center": Vector3(0.0, 88.0, -273.0), "rx": 16.0, "rz": 11.5, "depth": 40.0},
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
		"path_blend_width": 8.6,
		"shoulder_width": 1.2,
		"trail_crown": 0.03,
		"material": _terrain_mat,
		"path_color": GW_PATH_COLOR,
		"shoulder_color": GW_SHOULDER_COLOR,
		"slope_color": GW_SLOPE_COLOR,
		"cliff_color": GW_CLIFF_COLOR,
		"accent_color": Color(0.28, 0.46, 0.34),
	})


# ==============================================================================
# ACT 1: IMPERIAL GATE & PALACE DOOR DASH (y: 0 -> 20m)
# ==============================================================================

func _build_act_1_imperial_gate_and_door_dash() -> void:
	# Crenellated stone battlement merlons lining the narrow straight Act 1 wall-top
	_build_battlement_parapets_z(0.0, -14.0, -70.0, 4.15, 7.0)

	# Crimson Palace "Door Dash" Breakaway Gate #1 (3 imperial doors — smash through the real one!)
	var g1_y := _eval_mountain_y(0.0, -30.0)
	var gate_1 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		Vector3(0.0, g1_y, -30.0),
		3,
		7.0,
		0.0,
		THEME_ID,
		{"name": "PalaceDoorDash_1", "seed": 6101, "real_count": 1, "gate_height": 3.8}
	)
	register_moving_platform(gate_1)

	spawn_sign(
		_course_root,
		Vector3(-4.2, _eval_mountain_y(-4.2, -22.5), -22.5),
		"CRIMSON PALACE DOOR DASH!\nFIND THE REAL SHIMMERING DOOR — FAKE DOORS BONK!",
		24.0
	)

	# Terracotta Biter #1 patrolling between Door Dash #1 and #2
	_spawn_terracotta_biter(1, Vector3(0.0, _eval_mountain_y(0.0, -43.0), -43.0), 2.8)

	# Crimson Palace "Door Dash" Breakaway Gate #2
	var g2_y := _eval_mountain_y(0.0, -54.0)
	var gate_2 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		Vector3(0.0, g2_y, -54.0),
		3,
		7.0,
		0.0,
		THEME_ID,
		{"name": "PalaceDoorDash_2", "seed": 6102, "real_count": 1, "gate_height": 3.8}
	)
	register_moving_platform(gate_2)

	# Terracotta Biter #2 patrolling the approach to Checkpoint 1
	_spawn_terracotta_biter(2, Vector3(0.0, _eval_mountain_y(0.0, -65.0), -65.0), 2.8)

	# Checkpoint 1 — Imperial Gate Bastion (y = 20m, sharp 90° turn EAST!)
	add_checkpoint_plaza(1, "1. IMPERIAL GATE BASTION", Vector3(0.0, 20.0, -80.0), _terrain_cfg({
		"radius_x": 8.4,
		"radius_z": 7.4,
		"progress": 0.20,
		"mascot_accent": IMPERIAL_VERMILION,
		"mascot_quote": "WELL SMASHED, DISCIPLE! TURN 90 DEGREES EAST — THE BRONZE TEMPLE BELLS TOLL FOR YOU!",
		"cheer_quotes": [
			"WELL SMASHED, DISCIPLE! TURN 90 DEGREES EAST — THE BRONZE TEMPLE BELLS TOLL FOR YOU!",
			"WATCH THE MOVING SHADOW DISCS BENEATH EACH SWINGING BELL!",
			"EVEN A BROKEN LEG CAN RING A TEMPLE BELL — JUST NOT WITH YOUR FACE!",
		],
		"sign_text": "IMPERIAL GATE BASTION — 20m\n90° TURN EAST -> SWINGING TEMPLE BELLS!",
	}))


# ==============================================================================
# ACT 2: GIANT SWINGING BRONZE TEMPLE BELLS & DRAGON-DRUM CHUTE (y: 20 -> 50m)
# ==============================================================================

func _build_act_2_temple_bells_and_dragon_drums() -> void:
	# Crenellated stone battlements along the 90° East walkway (z = -80) & 90° North ramp (x = 52)
	_build_battlement_parapets_x(-80.0, 12.0, 44.0, 3.85, 6.8)
	_build_battlement_parapets_z(52.0, -88.0, -148.0, 4.15, 7.5)

	# --- 3 GIANT SWINGING BRONZE TEMPLE BELLS WITH MOVING GROUND-SHADOW DISCS ---
	# Bell #1 & #2 sweep perpendicularly (across Z, swing_axis = X) over the narrow East battlement
	for bell_spec in [
		{"name": "BronzeTempleBell_1", "x": 20.0, "z": -80.0, "axis": Vector3(1, 0, 0), "angle": 44.0, "speed": 1.45, "phase": 0.0, "span_z": true},
		{"name": "BronzeTempleBell_2", "x": 36.0, "z": -80.0, "axis": Vector3(1, 0, 0), "angle": 46.0, "speed": 1.58, "phase": 2.1, "span_z": true},
		# Bell #3 sweeps perpendicularly (across X, swing_axis = Z) over the narrow North battlement
		{"name": "BronzeTempleBell_3", "x": 52.0, "z": -98.0, "axis": Vector3(0, 0, 1), "angle": 45.0, "speed": 1.50, "phase": 1.0, "span_z": false},
	]:
		var bx := float(bell_spec["x"])
		var bz := float(bell_spec["z"])
		var b_gy := _eval_mountain_y(bx, bz)
		var pivot := Vector3(bx, b_gy + 10.6, bz)
		var bell := ObstacleExpansionKit.spawn_wrecking_ball(
			_hazards_root,
			pivot,
			8.35,
			bell_spec["axis"] as Vector3,
			float(bell_spec["angle"]),
			float(bell_spec["speed"]),
			THEME_ID,
			{
				"name": str(bell_spec["name"]),
				"phase": float(bell_spec["phase"]),
				"head_radius": 1.38,
				"knock_speed": 17.5,
				"no_gantry": true,
				"ground_fn": Callable(self, "_eval_mountain_y"),
			}
		)
		register_moving_platform(bell)
		_build_temple_bell_gantry(pivot, bool(bell_spec["span_z"]))

	spawn_sign(
		_course_root,
		Vector3(56.4, 26.0, -83.5),
		"SHARP 90° TURN NORTH!\nDODGE THE FINAL TEMPLE BELL & DRAGON WAR-DRUMS!",
		-32.0
	)

	# Mid-Act 2 Staging Bastion (y = 32m): Terracotta Biter #3 + Strategic ED Pill!
	_spawn_terracotta_biter(3, Vector3(52.0, _eval_mountain_y(52.0, -110.5), -110.5), 2.8)

	var ed1_y := _eval_mountain_y(48.0, -113.5)
	add_cylinder(_props_root, Vector3(48.0, ed1_y + 0.32, -113.5), 0.68, 0.82, 0.64, _stone_dark_mat, Vector3.ZERO, true)
	add_torus(_props_root, Vector3(48.0, ed1_y + 0.64, -113.5), 0.72, 0.08, _gold_mat)
	spawn_ed_pill(Vector3(48.0, ed1_y + 0.74, -113.5), 1.72, 16.0)

	# --- GIANT WAR-DRUM STEAMROLLER ROLLING UP & DOWN THE ACT 2 STONE BATTLEMENT RAMP ---
	var sr_start := Vector3(52.0, _eval_mountain_y(52.0, -121.0) + 0.05, -121.0)
	var sr_end := Vector3(52.0, _eval_mountain_y(52.0, -143.0) + 0.05, -143.0)
	var war_drum_roller := ObstacleExpansionKit.spawn_steamroller_ramp(
		_hazards_root,
		sr_start,
		sr_end,
		5.8,
		1.1,
		6.8,
		THEME_ID,
		{"name": "Act2_ImperialWarDrumSteamroller"}
	)
	register_moving_platform(war_drum_roller)

	# --- 2 DRAGON WAR-DRUM BOULDER CHUTES ON THE STEEP NORTH STONE RAMP ---
	var gfn := Callable(_mountain, "eval_y") if (_mountain != null and _mountain.has_method("eval_y")) else Callable(self, "_eval_mountain_y")
	var chute_1_pos := Vector3(49.6, _eval_mountain_y(49.6, -151.0), -151.0)
	var chute_1 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		chute_1_pos,
		Vector3(0.0, 0.0, 1.0),
		38.0,
		3.4,
		THEME_ID,
		{
			"name": "DragonWarDrumChute_West",
			"roll_speed": 10.6,
			"boulder_radius": 1.08,
			"phase": 0.0,
			"ground_fn": gfn,
		}
	)
	register_moving_platform(chute_1)

	var chute_2_pos := Vector3(54.4, _eval_mountain_y(54.4, -151.0), -151.0)
	var chute_2 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		chute_2_pos,
		Vector3(0.0, 0.0, 1.0),
		38.0,
		3.4,
		THEME_ID,
		{
			"name": "DragonWarDrumChute_East",
			"roll_speed": 10.6,
			"boulder_radius": 1.08,
			"phase": 1.7,
			"ground_fn": gfn,
		}
	)
	register_moving_platform(chute_2)

	# Terracotta Biter #4 guarding the upper half of the Dragon-Drum ramp
	_spawn_terracotta_biter(4, Vector3(52.0, _eval_mountain_y(52.0, -135.0), -135.0), 2.6)

	# Checkpoint 2 — Bronze Bell Watchtower (y = 50m, sharp 90° turn WEST into Stone Gear Courtyard!)
	add_checkpoint_plaza(2, "2. BRONZE BELL WATCHTOWER", Vector3(52.0, 50.0, -160.0), _terrain_cfg({
		"radius_x": 9.0,
		"radius_z": 8.0,
		"progress": 0.44,
		"mascot_accent": IMPERIAL_GOLD,
		"mascot_quote": "MAGNIFICENT! TURN 90 DEGREES WEST AND HOP THE COUNTER-ROTATING IMPERIAL STONE GEARS!",
		"cheer_quotes": [
			"MAGNIFICENT! TURN 90 DEGREES WEST AND HOP THE COUNTER-ROTATING IMPERIAL STONE GEARS!",
			"RIDE THE SPIN — THEN SPIRAL AROUND THE GREAT CRIMSON WATCHTOWER!",
			"WATCH THE SPIKED ABYSS BENEATH THE GEARS!",
		],
		"sign_text": "BRONZE BELL WATCHTOWER — 50m\n90° TURN WEST -> INTERLOCKING STONE GEARS!",
	}))

	# Ornamental Paifang Gate framing the western exit over the Gear Courtyard Abyss
	_build_paifang_gate_arch(Vector3(44.2, 50.0, -160.0), 90.0)


# ==============================================================================
# ACT 3: INTERLOCKING STONE GEAR COURTYARD, SQUARE WATCHTOWER SPIRAL,
#        14m GOLDEN-RING HOOK CLIMB & CATAPULT +1 LIFE SPIRE (y: 50 -> 84m)
# ==============================================================================

func _build_act_3_gear_courtyard_spiral_and_hooks() -> void:
	# --- 4 INTERLOCKING COUNTER-ROTATING STONE GEAR FLOORS OVER CARVED CHASM #1 ---
	var gear_specs: Array[Dictionary] = [
		{"name": "ImperialStoneGear_1", "pos": Vector3(38.2, 50.0, -160.0), "r": 5.4, "spd": 1.15},
		{"name": "ImperialStoneGear_2", "pos": Vector3(27.6, 51.0, -161.2), "r": 5.4, "spd": -1.25},
		{"name": "ImperialStoneGear_3", "pos": Vector3(17.0, 52.0, -158.8), "r": 5.4, "spd": 1.15},
		{"name": "ImperialStoneGear_4", "pos": Vector3(6.4, 53.0, -160.0), "r": 5.4, "spd": -1.25},
	]
	for gs in gear_specs:
		var gear := ObstacleExpansionKit.spawn_turntable_disc(
			_hazards_root,
			gs["pos"] as Vector3,
			float(gs["r"]),
			float(gs["spd"]),
			THEME_ID,
			{"name": str(gs["name"])}
		)
		register_moving_platform(gear)
		# Deep grounded crimson-and-stone axle column anchoring each gear to the chasm floor
		var gp: Vector3 = gs["pos"] as Vector3
		var floor_y := _eval_mountain_y(gp.x, gp.z) - 2.5
		var col_h := maxf(8.0, (gp.y - 1.2) - floor_y)
		add_fluted_column(_props_root, Vector3(gp.x, floor_y + col_h * 0.5, gp.z), 1.05, col_h, _stone_dark_mat, 10)

	# Explicit abyss kill volume deep beneath Carved Chasm #1 (Gear Courtyard Abyss)
	add_abyss_kill_box(AABB(Vector3(1.0, 10.0, -173.0), Vector3(42.0, 20.0, 26.0)))

	# --- POP-UP IMPERIAL PILLAR GRID ON THE FLAT ACT 3 GEAR LANDING COURTYARD ---
	var pillar_grid_y := _eval_mountain_y(-6.0, -160.0) + 0.04
	var pillar_grid := ObstacleExpansionKit.spawn_pop_up_pillars(
		_hazards_root,
		Vector3(-6.0, pillar_grid_y, -160.0),
		3,
		3,
		3.0,
		2.6,
		THEME_ID,
		{"name": "Act3_ImperialPopUpPillarGrid"}
	)
	register_moving_platform(pillar_grid)

	# --- MONUMENTAL SQUARE WATCHTOWER EXTERIOR SPIRAL ---
	# Colossal crimson-and-stone square fortress rising right inside the spiral loop
	# (x in [-26.5, -9.5], z in [-192.5, -171.5]) so the player climbs around its outer battlements!
	_build_square_watchtower_fortress_core(Vector3(-18.0, 53.5, -182.0))

	# Outer battlement merlons along the exposed cliff edge of the spiral
	_build_battlement_parapets_x(-165.0, -28.0, -13.0, 3.85, 6.0, false, true)
	_build_battlement_parapets_z(-32.0, -170.0, -194.0, 3.85, 6.0, true, false)
	_build_battlement_parapets_x(-198.0, -28.0, -8.0, 3.85, 6.0, true, false)

	# Strategic Wank It Pickup on the SW Spiral Corner for agile dodges
	var wank_y := _eval_mountain_y(-32.0, -165.0)
	spawn_wank_it(Vector3(-32.0, wank_y + 0.18, -165.0), 0.48, 14.0)

	# Terracotta Biter #5 patrolling the West exterior ledge of the Watchtower Spiral
	_spawn_terracotta_biter(5, Vector3(-32.0, _eval_mountain_y(-32.0, -182.0), -182.0), 3.0)

	# Strategic ED Pill on a stone pedestal at the base of the 14m Golden-Ring Hook Climb
	var ed2_y := _eval_mountain_y(-9.2, -205.5)
	add_cylinder(_props_root, Vector3(-9.2, ed2_y + 0.35, -205.5), 0.72, 0.88, 0.70, _stone_dark_mat, Vector3.ZERO, true)
	add_torus(_props_root, Vector3(-9.2, ed2_y + 0.70, -205.5), 0.76, 0.08, _gold_mat)
	spawn_ed_pill(Vector3(-9.2, ed2_y + 0.80, -205.5), 1.72, 18.0)

	spawn_sign(
		_course_root,
		Vector3(1.8, 70.0, -205.0),
		"14m WATCHTOWER GOLDEN-RING CLIMB!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-28.0
	)

	# --- 14m WATCHTOWER GOLDEN-RING HOOK CLIMB (y: 70 -> 84m) ---
	build_sheer_cliff(
		Vector3(-4.0, 70.0, -212.5),
		Vector3(-4.0, 84.0, -214.5),
		14.6,
		9.2,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_WatchtowerHookCliff", "seed": 6114, "lower_terrace_depth": 7.2})
	)

	# Monumental crimson-and-gold fortress pilasters flanking the 14m climb
	for sx in [-6.6, 6.6]:
		add_beveled_box(_props_root, Vector3(-4.0 + sx, 77.2, -212.0), Vector3(1.50, 15.2, 1.80), _crimson_mat)
		add_beveled_box(_props_root, Vector3(-4.0 + sx, 84.9, -212.0), Vector3(1.80, 0.38, 2.10), _gold_mat)
	add_beveled_box(_props_root, Vector3(-4.0, 83.8, -212.0), Vector3(14.2, 0.62, 0.86), _crimson_mat)

	var watchtower_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(-4.0, 70.0, -212.0),
		Vector3(0.0, 0.0, 1.0),
		14.0,
		THEME_ID,
		{
			"name_prefix": "Act3WatchtowerHook",
			"first_y": 2.6,
			"step_y": 3.45,
			"zigzag_x": 1.75,
			"outset": 0.48,
			"grab_radius": 2.40,
		}
	)
	for gp in watchtower_hooks:
		register_grab_point(gp)
		# Bolted crimson-and-gold horizontal crossbar aligned to exact hook Y & Z!
		add_beveled_box(_props_root, Vector3(-4.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.0, 0.50, 0.66), _crimson_mat)
		add_beveled_box(_props_root, Vector3(-4.0, gp.position.y + 0.08, gp.position.z + 0.02), Vector3(13.4, 0.15, 0.10), _gold_mat)

	# Checkpoint 3 — Sky Watchtower Terrace (y = 84m)
	add_checkpoint_plaza(3, "3. SKY WATCHTOWER TERRACE", Vector3(-4.0, 84.0, -224.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.4,
		"progress": 0.72,
		"mascot_accent": Color(0.24, 0.86, 0.58),
		"mascot_quote": "14 METERS OF WATCHTOWER CONQUERED! RIDE THE IMPERIAL WAR-CATAPULT EAST FOR +1 LIFE!",
		"cheer_quotes": [
			"14 METERS OF WATCHTOWER CONQUERED! RIDE THE IMPERIAL WAR-CATAPULT EAST FOR +1 LIFE!",
			"STEP INTO THE CATAPULT CUP TO FLY TO THE SIDE PAGODA SPIRE!",
			"NEXT UP: THE TILTING DRAGON-SPINE DOMINO BRIDGE!",
		],
		"sign_text": "SKY WATCHTOWER TERRACE — 84m\nLOOK EAST: IMPERIAL WAR-CATAPULT TO +1 LIFE SPIRE!",
	}))

	# --- SOLE RARE +1 LIFE ON SIDE PAGODA SPIRE REACHED VIA IMPERIAL WAR-CATAPULT! ---
	var catapult_out := ObstacleExpansionKit.spawn_catapult_pad(
		_hazards_root,
		Vector3(3.8, 84.0, -224.0),
		Vector3(33.5, 90.4, -224.0),
		14.0,
		THEME_ID,
		{
			"name": "ImperialWarCatapult_ToSpire",
			"callout": "IMPERIAL CATAPULT LAUNCH!",
		}
	)
	register_moving_platform(catapult_out)

	# Return catapult on the Side Pagoda Spire so the player flies right back to CP3!
	var catapult_return := ObstacleExpansionKit.spawn_catapult_pad(
		_hazards_root,
		Vector3(30.4, 90.0, -220.6),
		Vector3(-2.5, 84.6, -224.0),
		12.0,
		THEME_ID,
		{
			"name": "ImperialWarCatapult_Return",
			"callout": "RETURN LAUNCH TO WATCHTOWER!",
		}
	)
	register_moving_platform(catapult_return)

	# Explicit abyss kill volume beneath Carved Chasm #2 (War-Catapult Abyss)
	add_abyss_kill_box(AABB(Vector3(7.0, 42.0, -236.0), Vector3(22.0, 18.0, 24.0)))

	# Ornate crimson-and-gold Pagoda Spire railing & canopy crowning the +1 Life Spire
	for bz in [-228.5, -219.5]:
		add_beveled_box(_props_root, Vector3(38.6, 90.65, bz), Vector3(0.28, 1.30, 0.28), _crimson_mat)
		add_sphere(_props_root, Vector3(38.6, 91.42, bz), 0.18, _gold_mat)
	add_beveled_box(_props_root, Vector3(38.6, 91.18, -224.0), Vector3(0.16, 0.16, 9.2), _gold_mat)
	add_fluted_column(_props_root, Vector3(38.6, 93.0, -224.0), 0.30, 6.0, _crimson_mat, 10)
	add_curved_roof_eave(_props_root, Vector3(38.6, 96.2, -224.0), 5.2, 5.2, 1.45, _jade_roof_mat, 0.45)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(35.0, 90.0, -224.0),
		_player_node,
		{
			"name": "OneUp_GreatWall_PagodaSpire",
			"claim_reason": "PAGODA SPIRE +1 LIFE!",
			"accent_color": IMPERIAL_GOLD,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: DRAGON-SPINE TILTING DOMINO BRIDGE & CELESTIAL PAGODA SUMMIT (y: 84 -> 114m)
# ==============================================================================

func _build_act_4_domino_bridge_and_summit() -> void:
	# --- OVERHEAD IMPERIAL DRAGON CRUSHER GUARDING THE NARROW BATTLEMENT BEFORE CP4 ---
	var crusher_y := _eval_mountain_y(-2.0, -242.0)
	var dragon_crusher := ObstacleExpansionKit.spawn_overhead_crusher(
		_hazards_root,
		Vector3(-2.0, crusher_y, -242.0),
		6.2,
		Vector3(4.0, 2.0, 4.0),
		3.2,
		THEME_ID,
		{
			"name": "Act4_ImperialDragonCrusher",
			"yaw_deg": -10.8,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(dragon_crusher)

	# --- DUAL GORGE CROSSING OVER CARVED GORGE #3 (z = -258.2 -> -287.4) ---
	# West lane: Tilting Imperial Domino Plank Bridge
	var domino_bridge := ObstacleExpansionKit.spawn_domino_walkway(
		_hazards_root,
		Vector3(-3.1, 88.1, -259.5),
		6,
		4.2,
		4.0,
		0.0,
		THEME_ID,
		{
			"name": "DragonSpineDominoBridge",
			"gap": 0.30,
			"max_tilt_deg": 32.0,
			"stiffness": 6.4,
			"damping": 3.4,
			"torque_strength": 10.2,
		}
	)
	register_moving_platform(domino_bridge)

	# East lane: Dramatic Swinging Imperial Rope Bridge spanning cleanly between the gorge rims!
	var sb_start := Vector3(3.3, _eval_mountain_y(3.3, -258.2), -258.2)
	var sb_end := Vector3(3.3, _eval_mountain_y(3.3, -287.4), -287.4)
	var sway_bridge := ObstacleExpansionKit.spawn_sway_bridge(
		_hazards_root,
		sb_start,
		sb_end,
		4.2,
		8,
		THEME_ID,
		{"name": "Act4_SwingingImperialRopeBridge"}
	)
	register_moving_platform(sway_bridge)

	spawn_sign(
		_course_root,
		Vector3(0.1, 88.0, -255.8),
		"CHOOSE YOUR GORGE CROSSING!\nLEFT: TILTING DOMINO BRIDGE  |  RIGHT: SWINGING ROPE BRIDGE!",
		0.0
	)

	# Explicit abyss kill volume deep beneath Carved Gorge #3
	add_abyss_kill_box(AABB(Vector3(-20.0, 44.0, -287.0), Vector3(40.0, 20.0, 28.0)))

	# Checkpoint 4 — Celestial Gate Courtyard (y = 88.5m)
	add_checkpoint_plaza(4, "4. CELESTIAL GATE COURTYARD", Vector3(0.0, 88.5, -293.5), _terrain_cfg({
		"radius_x": 9.4,
		"radius_z": 7.4,
		"progress": 0.85,
		"mascot_accent": IMPERIAL_VERMILION,
		"mascot_quote": "BALANCE WORTHY OF A DRAGON! ONE FINAL TEMPLE BELL & IMPERIAL LION STAND BEFORE THE SUMMIT!",
		"cheer_quotes": [
			"BALANCE WORTHY OF A DRAGON! ONE FINAL TEMPLE BELL & IMPERIAL LION STAND BEFORE THE SUMMIT!",
			"THE THREE-TIER GOLDEN PAGODA SHINES AT 114 METERS!",
			"STOMP THOSE TERRACOTTA BITERS AND CLAIM THE CELESTIAL CROWN!",
		],
		"sign_text": "CELESTIAL GATE COURTYARD — 88.5m\nFINAL TEMPLE BELL & IMPERIAL LION GUARDIAN AHEAD!",
	}))

	# Crenellated battlements & crimson lantern pillars along the final summit ramp
	_build_battlement_parapets_z(0.0, -304.0, -380.0, 4.25, 7.6)

	# Final Swinging Bronze Temple Bell #4 sweeping across the upper battlement ramp
	var b4_gy := _eval_mountain_y(0.0, -320.0)
	var b4_pivot := Vector3(0.0, b4_gy + 10.6, -320.0)
	var bell_4 := ObstacleExpansionKit.spawn_wrecking_ball(
		_hazards_root,
		b4_pivot,
		8.35,
		Vector3(0.0, 0.0, 1.0),
		46.0,
		1.62,
		THEME_ID,
		{
			"name": "BronzeTempleBell_Final",
			"phase": 0.7,
			"head_radius": 1.42,
			"knock_speed": 18.0,
			"no_gantry": true,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(bell_4)
	_build_temple_bell_gantry(b4_pivot, false)

	# 2 Terracotta Biters (#6 & #7) guarding the grand ascent to the Celestial Pagoda
	_spawn_terracotta_biter(6, Vector3(-1.4, _eval_mountain_y(-1.4, -338.0), -338.0), 2.8)
	_spawn_terracotta_biter(7, Vector3(1.4, _eval_mountain_y(1.4, -352.0), -352.0), 2.8)

	# Imperial Lion Charger guarding the final courtyard approach!
	var lion_y := _eval_mountain_y(0.0, -366.0)
	var lion_charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(0.0, lion_y + 0.05, -366.0),
		THEME_ID,
		{"name": "Imperial Lion Guardian"}
	)
	register_monster(lion_charger)

	# Imperial stone & crimson lantern columns lining the final Celestial Pagoda approach
	for i in range(5):
		var u := float(i) / 4.0
		var rz := lerpf(-308.0, -380.0, u)
		for sx in [-5.6, 5.6]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 0.35, rz), Vector3(0.90, 1.2, 0.90), _stone_mat)
			add_fluted_column(_props_root, Vector3(sx, gy + 2.35, rz), 0.22, 3.2, _crimson_mat, 10)
			add_sphere(_props_root, Vector3(sx, gy + 4.25, rz), 0.34, _lantern_glow_mat, Vector3(1.0, 1.2, 1.0))

	# Summit Plaza — Celestial Pagoda Summit (y = 114m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": IMPERIAL_GOLD,
		"mascot_accent": IMPERIAL_VERMILION,
		"summit_title": "CELESTIAL SKY DRAGON PAGODA",
		"summit_sign_text": "GRANDMASTER OF THE GREAT WALL!\n114m TO THE CELESTIAL PAGODA!",
		"summit_mascot_quote": "BOW TO THE NEW GRANDMASTER! EVEN SISYPHUS WOULD STUDY UNDER YOUR THIRD LEG!",
	}))


# ==============================================================================
# TERRACOTTA BITERS (ThemedLevelMonsterScript — 7 patrolling warriors!)
# ==============================================================================

func _spawn_terracotta_biter(idx: int, pos: Vector3, patrol_r: float = 2.8) -> Node3D:
	var monster := ThemedLevelMonsterScript.new()
	monster.name = "TerracottaBiter_%d" % idx
	_hazards_root.add_child(monster)
	var vis := _create_terracotta_biter_visual(idx)
	monster.setup(self, vis, pos, {
		"behavior": ThemedLevelMonsterScript.MonsterBehavior.BITER,
		"name": "Terracotta Biter",
		"patrol_radius": patrol_r,
		"move_speed": 3.5,
		"detect_radius": 7.5,
		"tug_force": 25.0,
		"melee_hp": 2,
	})
	register_monster(monster)
	return monster


func _create_terracotta_biter_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "TerracottaWarriorVisual_%d" % idx
	var eye_glow := make_mat(Color(1.0, 0.24, 0.12), 0.16, 0.10, Color(1.0, 0.20, 0.08), 2.2)

	# Armored terracotta boots & lower tunic
	add_beveled_box(root, Vector3(-0.18, 0.24, 0.0), Vector3(0.22, 0.48, 0.28), _stone_dark_mat, Vector3.ZERO, 0.04)
	add_beveled_box(root, Vector3(0.18, 0.24, 0.0), Vector3(0.22, 0.48, 0.28), _stone_dark_mat, Vector3.ZERO, 0.04)
	# Terracotta lamellar torso & crimson waist sash
	add_beveled_box(root, Vector3(0.0, 0.78, 0.0), Vector3(0.68, 0.72, 0.44), _terracotta_mat, Vector3.ZERO, 0.06)
	add_beveled_box(root, Vector3(0.0, 0.50, 0.0), Vector3(0.72, 0.16, 0.48), _crimson_mat, Vector3.ZERO, 0.03)
	# Bronze shoulder pauldrons
	add_beveled_box(root, Vector3(-0.42, 0.96, 0.0), Vector3(0.24, 0.24, 0.34), _bronze_mat, Vector3(0.0, 0.0, 18.0), 0.04)
	add_beveled_box(root, Vector3(0.42, 0.96, 0.0), Vector3(0.24, 0.24, 0.34), _bronze_mat, Vector3(0.0, 0.0, -18.0), 0.04)
	# Fierce terracotta warrior head + topknot + glowing eyes
	add_sphere(root, Vector3(0.0, 1.32, 0.04), 0.26, _terracotta_mat, Vector3(0.95, 1.05, 0.95))
	add_cylinder(root, Vector3(0.0, 1.60, -0.02), 0.09, 0.11, 0.22, _stone_dark_mat)
	add_torus(root, Vector3(0.0, 1.50, -0.02), 0.12, 0.03, _gold_mat)
	add_sphere(root, Vector3(-0.10, 1.35, 0.26), 0.06, eye_glow)
	add_sphere(root, Vector3(0.10, 1.35, 0.26), 0.06, eye_glow)
	return root


# ==============================================================================
# GREAT WALL BATTLEMENT ARCHITECTURE, BELL GANTRIES & SQUARE WATCHTOWER CORE
# ==============================================================================

func _build_battlement_parapets_z(
	center_x: float,
	z_start: float,
	z_end: float,
	half_offset: float,
	step: float,
	build_west: bool = true,
	build_east: bool = true
) -> void:
	var lo := minf(z_start, z_end)
	var hi := maxf(z_start, z_end)
	var z := lo
	while z <= hi + 0.01:
		var sides: Array[float] = []
		if build_west:
			sides.append(-1.0)
		if build_east:
			sides.append(1.0)
		for s in sides:
			var mx := center_x + s * half_offset
			var gy := _eval_mountain_y(mx, z)
			# Grounded stone merlon embedded -1.4m into the battlement shoulder (zero floating!)
			add_beveled_box(_props_root, Vector3(mx, gy - 0.15, z), Vector3(0.72, 2.5, 2.3), _stone_mat, Vector3.ZERO, 0.06)
			add_beveled_box(_props_root, Vector3(mx, gy + 1.18, z), Vector3(0.84, 0.18, 2.45), _stone_dark_mat, Vector3.ZERO, 0.03)
		z += step


func _build_battlement_parapets_x(
	center_z: float,
	x_start: float,
	x_end: float,
	half_offset: float,
	step: float,
	build_north: bool = true,
	build_south: bool = true
) -> void:
	var lo := minf(x_start, x_end)
	var hi := maxf(x_start, x_end)
	var x := lo
	while x <= hi + 0.01:
		var sides: Array[float] = []
		if build_north:
			sides.append(-1.0)
		if build_south:
			sides.append(1.0)
		for s in sides:
			var mz := center_z + s * half_offset
			var gy := _eval_mountain_y(x, mz)
			add_beveled_box(_props_root, Vector3(x, gy - 0.15, mz), Vector3(2.3, 2.5, 0.72), _stone_mat, Vector3.ZERO, 0.06)
			add_beveled_box(_props_root, Vector3(x, gy + 1.18, mz), Vector3(2.45, 0.18, 0.84), _stone_dark_mat, Vector3.ZERO, 0.03)
		x += step


func _build_temple_bell_gantry(pivot: Vector3, span_along_z: bool) -> void:
	var gantry := Node3D.new()
	gantry.name = "TempleBellGantry"
	gantry.position = pivot
	if span_along_z:
		gantry.rotation_degrees.y = 90.0
	_props_root.add_child(gantry)

	var half_span := 5.2
	for s in [-1.0, 1.0]:
		var world_col := pivot + (Vector3(0.0, 0.0, s * half_span) if span_along_z else Vector3(s * half_span, 0.0, 0.0))
		var gy := _eval_mountain_y(world_col.x, world_col.z) - pivot.y - 2.6
		var col_h := maxf(6.0, 0.8 - gy)
		add_fluted_column(gantry, Vector3(s * half_span, gy + col_h * 0.5, 0.0), 0.48, col_h, _crimson_mat, 10)
		add_torus(gantry, Vector3(s * half_span, 0.25, 0.0), 0.62, 0.10, _gold_mat)

	# Heavy crimson & gold crossbeam + upturned jade roof capping the bell frame
	add_beveled_box(gantry, Vector3(0.0, 0.42, 0.0), Vector3(half_span * 2.0 + 1.6, 0.72, 1.05), _crimson_mat, Vector3.ZERO, 0.06)
	add_beveled_box(gantry, Vector3(0.0, 0.88, 0.0), Vector3(half_span * 2.0 + 2.2, 0.24, 1.24), _gold_mat, Vector3.ZERO, 0.04)
	add_curved_roof_eave(gantry, Vector3(0.0, 1.15, 0.0), half_span * 2.0 + 3.4, 3.0, 1.35, _jade_roof_mat, 0.55)


func _build_square_watchtower_fortress_core(base_center: Vector3) -> void:
	var tower := Node3D.new()
	tower.name = "SquareWatchtowerFortressCore"
	tower.position = base_center
	_props_root.add_child(tower)

	var ground_y := _eval_mountain_y(base_center.x, base_center.z) - base_center.y - 12.0
	var top_y := 32.0
	var core_h := maxf(34.0, top_y - ground_y)

	# Massive weathered stone fortress bastion rising straight up inside the exterior spiral
	add_beveled_box(tower, Vector3(0.0, ground_y + core_h * 0.5, 0.0), Vector3(16.6, core_h, 20.6), _stone_mat, Vector3.ZERO, 0.22)
	add_beveled_box(tower, Vector3(0.0, top_y - 1.2, 0.0), Vector3(17.4, 1.1, 21.4), _stone_dark_mat, Vector3.ZERO, 0.10)

	# Crimson & gold upper watchtower pavilion crowning the fortress
	add_beveled_box(tower, Vector3(0.0, top_y + 3.6, 0.0), Vector3(13.2, 7.2, 16.4), _crimson_mat, Vector3.ZERO, 0.14)
	for cx in [-6.8, 6.8]:
		for cz in [-8.4, 8.4]:
			add_fluted_column(tower, Vector3(cx, top_y + 3.6, cz), 0.44, 7.4, _gold_mat, 10)
	add_curved_roof_eave(tower, Vector3(0.0, top_y + 7.5, 0.0), 19.6, 23.0, 2.8, _jade_roof_mat, 0.90)
	add_beveled_box(tower, Vector3(0.0, top_y + 11.4, 0.0), Vector3(8.2, 4.4, 10.2), _crimson_mat, Vector3.ZERO, 0.10)
	add_curved_roof_eave(tower, Vector3(0.0, top_y + 13.8, 0.0), 13.2, 15.6, 2.4, _gold_mat, 0.80)
	add_sphere(tower, Vector3(0.0, top_y + 17.6, 0.0), 0.85, _lantern_glow_mat)


# ==============================================================================
# GLOBAL LANDMARK: THREE-TIER GOLDEN IMPERIAL PAGODA TEMPLE (GROUNDED!)
# ==============================================================================

func _build_celestial_pagoda_temple_landmark(summit_pos: Vector3) -> void:
	var temple := Node3D.new()
	temple.name = "CelestialPagodaTempleLandmark"
	temple.position = summit_pos + Vector3(0.0, 0.0, -14.5)
	_props_root.add_child(temple)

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

	var temple_light := OmniLight3D.new()
	temple_light.light_color = Color(1.0, 0.78, 0.42)
	temple_light.light_energy = 2.0
	temple_light.omni_range = 36.0
	temple_light.position = Vector3(0.0, 14.0, 9.0)
	temple.add_child(temple_light)


func _build_paifang_gate_arch(pos: Vector3, yaw_deg: float = 0.0) -> void:
	var gate := Node3D.new()
	gate.name = "CrimsonWatchtowerPaifang"
	gate.position = pos
	gate.rotation_degrees.y = yaw_deg
	_props_root.add_child(gate)

	var yaw_rad := deg_to_rad(yaw_deg)
	for sx in [-5.8, 5.8]:
		var world_col := pos + Vector3(cos(yaw_rad) * sx, 0.0, -sin(yaw_rad) * sx)
		var gy := _eval_mountain_y(world_col.x, world_col.z) - pos.y - 1.2
		var col_h := maxf(7.8, 7.8 - gy)
		add_fluted_column(gate, Vector3(sx, gy + col_h * 0.5, 0.0), 0.48, col_h, _crimson_mat, 10)
		add_torus(gate, Vector3(sx, maxf(0.4, gy + 1.4), 0.0), 0.65, 0.14, _gold_mat)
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
	#    mountain pines, rocks & wildlife — respecting all carved chasms via chasm_checker!
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 6080,
			"front_max_z": 22.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 4.8,
			"building_clearance": 8.8,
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
		[-64.0, -78.0, 32.0, 2.1],
		[92.0, -142.0, -40.0, 2.2],
		[-68.0, -264.0, 52.0, 2.3],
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
		[-6.2, -76.5, true],
		[6.2, -85.5, false],
		[57.2, -75.5, true],
		[58.5, -155.5, true],
		[46.5, -165.5, false],
		[-11.5, -156.0, true],
		[-10.5, -220.0, true],
		[2.5, -229.5, false],
		[-7.2, -290.0, true],
		[7.2, -296.5, false],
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
