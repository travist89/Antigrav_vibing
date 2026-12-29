extends "res://scenes/levels/sculpted_level_base.gd"

## Level 7 (ADULT): 7. Infinite Shibuya Escalator (Tokyo)
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous Neon Tokyo
## Rooftop/Hillside Massif (`build_full_mountain`) + grounded 3-Tier LOD neon skyline
## scenery (`populate_entire_mountain_world`) + Tokyo Vista Landmarks (`spawn_distant_vista_landmarks`).
## Features 4 Acts, 4 Checkpoints, 5 carved subway-shaft chasms with hazard spikes,
## Shibuya Neon Torii & Crossing Arch, 10m Neon Billboard Bracket Swing-Hook Wall,
## 14m Open-Sky Shinkansen Glass Elevator, Narrow Railed Broken Down-Escalator Headwind
## Bridge + Auto-Grounded Subway-Door Wall Pistons, Neon Sushi-Carousel Chasm,
## Spinning Neon Lantern Drum Roller Pit, 16m Tokyo Tower Steel Pylon Hook Wall,
## 1 sole rare +1 Life on a high Neon Penthouse Balcony via a genuine 3-Hook Aerial
## Pendulum Swing over a 36m drop, Narrow Railed Express Up-Escalator Speed-Boost Runway,
## 4-Block Hologram Phase-Block Bridge, and Glowing Tokyo Tower Spire & Giant Shiba Shrine!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")

const THEME_ID := "tokyo"

const TOKYO_PATH_COLOR := Color(0.20, 0.22, 0.28)
const TOKYO_STRIPE_COLOR := Color(0.98, 0.82, 0.16)
const TOKYO_SHOULDER_COLOR := Color(0.34, 0.38, 0.46)
const TOKYO_SLOPE_COLOR := Color(0.14, 0.16, 0.24)
const TOKYO_CLIFF_COLOR := Color(0.18, 0.20, 0.29)
const TOKYO_STRATA_COLOR := Color(0.28, 0.30, 0.40)

const TOKYO_TOWER_RED := Color(0.92, 0.18, 0.14)
const TOKYO_TOWER_WHITE := Color(0.94, 0.96, 0.99)
const NEON_CYAN := Color(0.14, 0.94, 1.0)
const NEON_PINK := Color(1.0, 0.20, 0.68)
const NEON_AMBER := Color(1.0, 0.74, 0.18)

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -472.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 48.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 116.0, -396.0)

var _mountain: RefCounted = null
var _chasms: Array = []
var _terrain_mat: Material = null
var _steel_dark_mat: StandardMaterial3D = null
var _chrome_mat: StandardMaterial3D = null
var _glass_mat: StandardMaterial3D = null
var _tower_red_mat: StandardMaterial3D = null
var _tower_white_mat: StandardMaterial3D = null
var _neon_cyan_mat: StandardMaterial3D = null
var _neon_pink_mat: StandardMaterial3D = null
var _neon_amber_mat: StandardMaterial3D = null
var _shrine_gold_mat: StandardMaterial3D = null


static func get_level_info() -> Dictionary:
	return {
		"id": "tokyo_escalator",
		"name": "7. Infinite Shibuya Escalator",
		"subtitle": "Neon Shibuya cyber-skyline & broken subway escalators — 116m to the Tokyo Tower Summit!",
		"mascot_name": "Shiba-Senpai",
		"length_m": 400,
		"height_m": 116,
	}


func _build_level() -> void:
	total_length = 400.0
	total_height = 116.0
	ground_friction = 0.88
	fall_below_path_margin = 18.0
	off_path_death_reason = "DERAILED OFF THE SHIBUYA ESCALATOR! LOST IN THE NEON RAIN!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 520m Continuous Neon Tokyo Rooftop/Hillside Massif
	_build_continuous_tokyo_mountain()

	# 1. Start Plaza at (0, 0, 0) — 100% clean, framed by the Shibuya Neon Torii & Crossing Arch
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.24, 0.26, 0.34),
		"opening_sign": "INFINITE SHIBUYA ESCALATOR!\nADULT 3RD LEG: RMB GRAB HOOKS, WASD SWING, SPACE LAUNCH!",
	}))
	_build_start_plaza_shibuya_torii()

	# 2. Act 1 — Shibuya Crossing & 10m Neon Billboard Bracket Swing-Hook Wall -> CP1 (y = 24m)
	_build_act_1_shibuya_crossing_and_billboard_wall()

	# 3. Act 2 — 14m Open-Sky Shinkansen Glass Lift & Broken Down-Escalator Trench -> CP2 (y = 54m)
	_build_act_2_glass_lift_and_down_escalator()

	# 4. Act 3 — Neon Sushi-Carousel, Neon Lantern Drum Roller, 16m Tokyo Tower Pylon + Rare +1 Life -> CP3 (y = 86m)
	_build_act_3_carousel_roller_and_pylon()

	# 5. Act 4 — Express Up-Escalator Speed-Boost Launch & Hologram Phase-Bridge -> Summit (y = 116m)
	_build_act_4_express_launch_and_summit()

	# 6. Global Landmark: Glowing Red-and-White Tokyo Tower Spire & Giant Shiba Shrine crowning Summit Plaza
	_build_tokyo_tower_and_shiba_shrine_landmark(SUMMIT_POS)

	# 7. Living Neon Tokyo World (3-Tier LOD skyscrapers, cherry blossoms, billboards + Distant Vista + Foliage)
	_build_living_tokyo_world_scenery()


func _init_shared_materials() -> void:
	_terrain_mat = make_terrain_shader_mat({
		"terrain_pattern": 1,
		"roughness": 0.78,
		"metallic": 0.10,
		"terrain_detail_scale": 0.64,
		"terrain_bump": 1.0,
		"terrain_accent": Color(0.36, 0.42, 0.56),
		"cliff_color": TOKYO_CLIFF_COLOR,
	})
	_steel_dark_mat = make_mat(Color(0.14, 0.16, 0.22), 0.38, 0.78)
	_chrome_mat = make_mat(Color(0.78, 0.84, 0.92), 0.22, 0.88)
	_glass_mat = make_mat(Color(0.28, 0.82, 0.98), 0.12, 0.25, Color(0.12, 0.68, 0.92), 0.45, 0.36)
	_tower_red_mat = make_mat(TOKYO_TOWER_RED, 0.38, 0.62)
	_tower_white_mat = make_mat(TOKYO_TOWER_WHITE, 0.36, 0.54)
	_neon_cyan_mat = make_mat(NEON_CYAN, 0.16, 0.15, NEON_CYAN, 2.8)
	_neon_pink_mat = make_mat(NEON_PINK, 0.16, 0.15, NEON_PINK, 2.8)
	_neon_amber_mat = make_mat(NEON_AMBER, 0.18, 0.15, NEON_AMBER, 2.6)
	_shrine_gold_mat = make_mat(Color(0.96, 0.76, 0.24), 0.26, 0.84, Color(0.85, 0.62, 0.12), 0.45)


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": TOKYO_PATH_COLOR,
		"path_stripe_color": TOKYO_STRIPE_COLOR,
		"shoulder_color": TOKYO_SHOULDER_COLOR,
		"slope_color": TOKYO_SLOPE_COLOR,
		"cliff_color": TOKYO_CLIFF_COLOR,
		"strata_color": TOKYO_STRATA_COLOR,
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


func _build_start_plaza_shibuya_torii() -> void:
	# Clean granite + neon curb trim along the outer E/W borders of StartPlazaDeck (x = +-8.88)
	# and south corner illuminated bollards — zero overlap with spawn lane or opening sign (8.2, -6.8).
	var curb_mat := make_mat(TOKYO_SHOULDER_COLOR, 0.76, 0.08)
	for sx in [-8.88, 8.88]:
		add_beveled_box(_props_root, Vector3(sx, 0.12, 0.0), Vector3(0.24, 0.24, 15.6), curb_mat, Vector3.ZERO, 0.04)
		var strip_mat := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(sx, 0.27, 0.0), Vector3(0.10, 0.06, 15.0), strip_mat, Vector3.ZERO, 0.02)
	for sx in [-8.4, 8.4]:
		add_beveled_box(_props_root, Vector3(sx, 0.48, 7.55), Vector3(0.65, 0.96, 0.65), _steel_dark_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.00, 7.55), Vector3(0.74, 0.10, 0.74), _neon_amber_mat, Vector3.ZERO, 0.02)

	# Glowing Shibuya Neon Torii & Crossing Arch framing the Start Plaza exit (z = -8.6, zero Z-fighting!)
	var arch := Node3D.new()
	arch.name = "ShibuyaNeonToriiArch"
	arch.position = Vector3(0.0, 0.0, -8.6)
	_props_root.add_child(arch)

	for sx in [-9.6, 9.6]:
		var gy := _eval_mountain_y(sx, -8.6) - 1.2
		var col_top := 10.2
		var col_h := maxf(8.0, col_top - gy)
		add_fluted_column(arch, Vector3(sx, gy + col_h * 0.5, 0.0), 0.56, col_h, _tower_red_mat, 12)
		add_beveled_box(arch, Vector3(sx, 0.55, 0.0), Vector3(1.55, 1.15, 1.55), _steel_dark_mat, Vector3.ZERO, 0.10)
		add_torus(arch, Vector3(sx, 4.2, 0.0), 0.72, 0.10, _neon_cyan_mat)
		add_torus(arch, Vector3(sx, 7.4, 0.0), 0.72, 0.10, _neon_pink_mat)

	# Lower Torii tie-beam (Nuki) at y = 8.0m and upper curved Kasagi lintel at y = 10.1m (cleanly separated!)
	add_beveled_box(arch, Vector3(0.0, 8.0, 0.0), Vector3(22.4, 0.68, 0.88), _tower_red_mat, Vector3.ZERO, 0.08)
	add_beveled_box(arch, Vector3(0.0, 8.0, 0.50), Vector3(18.8, 0.16, 0.10), _neon_cyan_mat, Vector3.ZERO, 0.02)
	add_beveled_box(arch, Vector3(0.0, 8.0, -0.50), Vector3(18.8, 0.16, 0.10), _neon_pink_mat, Vector3.ZERO, 0.02)

	add_beveled_box(arch, Vector3(0.0, 10.1, 0.0), Vector3(24.6, 0.86, 1.18), _steel_dark_mat, Vector3.ZERO, 0.12)
	add_beveled_box(arch, Vector3(0.0, 10.62, 0.0), Vector3(25.4, 0.24, 1.32), _tower_red_mat, Vector3.ZERO, 0.06)
	# Center Torii tablet plaque (Gakuzuka) linking the two beams
	add_beveled_box(arch, Vector3(0.0, 9.05, 0.0), Vector3(1.4, 1.35, 0.56), _steel_dark_mat, Vector3.ZERO, 0.06)
	add_beveled_box(arch, Vector3(0.0, 9.05, 0.34), Vector3(0.95, 0.95, 0.08), _neon_amber_mat, Vector3.ZERO, 0.02)

	# Subtle warm Shibuya crossing zebra-stripe inlays on Start Plaza exit (raised +0.03m, zero Z-fighting!)
	for ix in [-4.2, -2.1, 0.0, 2.1, 4.2]:
		add_beveled_box(arch, Vector3(ix, 0.04, 1.6), Vector3(1.15, 0.04, 2.6), _tower_white_mat, Vector3.ZERO, 0.01)


# ==============================================================================
# CONTINUOUS 380m x 520m NEON TOKYO ROOFTOP/HILLSIDE MASSIF
# ==============================================================================

func _build_continuous_tokyo_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Shibuya Neon Street Switchback climbing east (+X) then north to 10m Billboard Wall base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(0.0, 0.0, -7.5),
				Vector3(12.0, 4.0, -22.0),
				Vector3(28.0, 8.2, -34.0),
				Vector3(26.0, 11.8, -48.0),
				Vector3(18.0, 14.0, -56.0),
			],
		},
		# Act 2A: Approach road curving west from CP1 Hachiko Overlook to 14m Shinkansen Glass Lift Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(18.0, 24.0, -77.0),
				Vector3(5.0, 27.0, -87.0),
				Vector3(-8.0, 30.0, -93.0),
			],
		},
		# Act 2B: Uphill Akihabara arcade ramp from Battle Plaza -> CP2 Akihabara Arcade Deck
		# (Player MUST cross the Narrow Railed Broken Down-Escalator Headwind Bridge over Carved Shaft #1!)
		{
			"width": 10.8,
			"waypoints": [
				Vector3(-10.0, 44.6, -136.0),
				Vector3(-13.0, 49.5, -146.0),
				Vector3(-14.0, 54.0, -155.0),
			],
		},
		# Act 3A: Switchback curving east from Sushi-Carousel Landing -> Neon Lantern Roller Staging Deck
		{
			"width": 11.5,
			"waypoints": [
				Vector3(-14.0, 57.0, -195.0),
				Vector3(-4.0, 60.0, -203.0),
				Vector3(6.0, 62.0, -208.0),
			],
		},
		# Act 3B: Approach ramp from Neon Lantern Roller Landing -> 16m Tokyo Tower Pylon Base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(6.0, 63.0, -239.0),
				Vector3(9.0, 66.8, -248.0),
				Vector3(12.0, 70.0, -256.0),
			],
		},
		# Act 4A: Skyway approach from CP3 Shinjuku Skydeck -> CP4 Roppongi Express Launch Deck
		{
			"width": 12.2,
			"waypoints": [
				Vector3(12.0, 86.0, -280.0),
				Vector3(6.0, 89.5, -291.0),
				Vector3(0.0, 93.0, -301.0),
			],
		},
		# Act 4B: Final Neon Tokyo Tower Ramp from Hologram Bridge Landing -> Summit Plaza (y = 116m)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(0.0, 97.5, -359.0),
				Vector3(0.0, 106.8, -373.0),
				Vector3(0.0, 116.0, -386.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0, zero sub-ground clipping)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 Billboard Hook Catch Terrace (bottom of 10m Neon Billboard Wall)
		{"pos": Vector3(18.0, 14.0, -56.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# CP1 — Hachiko Overlook (top of 10m Neon Billboard Wall, y = 24m)
		{"pos": Vector3(18.0, 24.0, -71.0), "rx": 10.5, "rz": 9.2, "cliff_transition": 0.22},
		# Act 2 Shinkansen Glass Lift Waiting Deck (bottom of 14m Lift Cliff)
		{"pos": Vector3(-8.0, 30.0, -93.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Act 2 Shinkansen Lift Top Deck (launch ledge for Broken Down-Escalator Bridge over Shaft #1)
		{"pos": Vector3(-8.0, 44.0, -106.0), "rx": 9.2, "rz": 6.0, "cliff_transition": 0.22},
		# Act 2 Battle Plaza (landing ledge of Down-Escalator Bridge + Sumo Mecha arena)
		{"pos": Vector3(-10.0, 44.6, -132.5), "rx": 10.5, "rz": 6.2, "cliff_transition": 0.22},
		# CP2 — Akihabara Arcade Deck (y = 54m)
		{"pos": Vector3(-14.0, 54.0, -160.0), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Act 3 Neon Sushi-Carousel Landing Terrace (across Carved Shaft #2)
		{"pos": Vector3(-14.0, 57.0, -190.5), "rx": 8.5, "rz": 6.5, "cliff_transition": 0.22},
		# Act 3 Neon Lantern Roller Staging Deck (south edge of Carved Shaft #3)
		{"pos": Vector3(6.0, 62.0, -209.0), "rx": 8.5, "rz": 6.0, "cliff_transition": 0.22},
		# Act 3 Neon Lantern Roller Landing Terrace (north edge of Carved Shaft #3)
		{"pos": Vector3(6.0, 63.0, -236.0), "rx": 8.5, "rz": 6.0, "cliff_transition": 0.22},
		# Act 3 Tokyo Tower Pylon Base Staging Terrace (bottom of 16m Tokyo Tower Pylon Wall)
		{"pos": Vector3(12.0, 70.0, -257.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# CP3 — Shinjuku Skydeck (top of 16m Tokyo Tower Pylon Wall, y = 86m)
		{"pos": Vector3(12.0, 86.0, -273.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 3 SOLE RARE +1 LIFE Secret: High Neon Penthouse Balcony east across Carved Shaft #4!
		{"pos": Vector3(38.5, 94.5, -272.0), "rx": 5.6, "rz": 5.4, "cliff_transition": 0.20},
		# CP4 — Roppongi Express Launch Deck (launch ledge for Express Up-Escalator Speed-Boost Runway!)
		{"pos": Vector3(0.0, 93.0, -306.0), "rx": 11.0, "rz": 8.5, "cliff_transition": 0.22},
		# Act 4 Summit Approach Landing Deck (north edge of Carved Shaft #5 after 4-Block Hologram Bridge)
		{"pos": Vector3(0.0, 97.5, -356.0), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		# Tokyo Tower Summit Plaza (y = 116m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	_chasms = [
		# Carved Shaft #1: Broken Down-Escalator Subway Trench (between Lift Top z=-112 and Battle Plaza z=-126.3)
		{"center": Vector3(-8.0, 44.0, -119.5), "rx": 15.0, "rz": 6.6, "depth": 36.0},
		# Carved Shaft #2: Neon Sushi-Carousel Chasm (between CP2 z=-168.5 and Carousel Landing z=-184.0)
		{"center": Vector3(-14.0, 55.0, -176.5), "rx": 18.0, "rz": 7.4, "depth": 38.0},
		# Carved Shaft #3: Spinning Neon Lantern Roller Pit (between Staging z=-215.0 and Landing z=-230.0)
		{"center": Vector3(6.0, 62.0, -222.5), "rx": 15.0, "rz": 6.8, "depth": 38.0},
		# Carved Shaft #4: 36m Drop beneath the 3-Hook Aerial Pendulum Swing to the Neon Penthouse Balcony!
		{"center": Vector3(28.0, 86.0, -272.0), "rx": 4.8, "rz": 9.5, "depth": 36.0},
		# Carved Shaft #5: Express Up-Escalator Boost Launch & 4-Block Hologram Phase-Bridge Chasm!
		{"center": Vector3(0.0, 95.0, -332.5), "rx": 18.0, "rz": 18.5, "depth": 40.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "Tokyo_FullShibuyaMassif",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 256,
		"mist_base_y": MIST_BASE_Y,
		"seed": 7071,
		"ridge_amp": 22.0,
		"path_blend_width": 15.0,
		"shoulder_width": 1.6,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": TOKYO_PATH_COLOR,
		"shoulder_color": TOKYO_SHOULDER_COLOR,
		"slope_color": TOKYO_SLOPE_COLOR,
		"cliff_color": TOKYO_CLIFF_COLOR,
		"accent_color": Color(0.20, 0.24, 0.36),
	})


# ==============================================================================
# ACT 1: SHIBUYA CROSSING & 10m NEON BILLBOARD BRACKET WALL (y = 0m -> 24m)
# ==============================================================================

func _build_act_1_shibuya_crossing_and_billboard_wall() -> void:
	# Original Tokyo NPC 1 — Vending-Machine Lobber tossing chilled Boss Coffee cans on the switchback!
	var lobber_pos := Vector3(24.5, _eval_mountain_y(24.5, -34.0) + 0.05, -34.0)
	var vending_lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		lobber_pos,
		THEME_ID,
		{"name": "Vending-Machine Lobber"}
	)
	register_monster(vending_lobber)

	# Original Tokyo NPC 2 — Salaryman Pusher rushing for the last Yamanote Line train!
	var pusher_pos := Vector3(23.5, _eval_mountain_y(23.5, -49.5) + 0.05, -49.5)
	var salaryman_pusher := AdvancedEnemyKit.spawn_pusher(
		_hazards_root,
		self,
		pusher_pos,
		Vector3(-0.6, 0.0, 0.8).normalized(),
		THEME_ID,
		{"name": "Salaryman Pusher"}
	)
	register_monster(salaryman_pusher)

	spawn_sign(
		_course_root,
		Vector3(24.6, 14.0, -54.2),
		"NEON BILLBOARD HOOK WALL (10m)!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-28.0
	)

	# 10m Sheer Retaining Cliff cleanly embedded into the hillside + Neon Billboard Bracket Hook Wall
	build_sheer_cliff(
		Vector3(18.0, 14.0, -61.0),
		Vector3(18.0, 24.0, -63.0),
		14.0,
		9.0,
		_terrain_mat,
		_terrain_cfg({"name": "Act1_NeonBillboardCliff", "seed": 7073, "lower_terrace_depth": 7.0})
	)

	# Steel billboard side stanchions + vertical neon edge bars framing the 10m climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(18.0 + sx, 19.0, -60.9), Vector3(1.3, 10.8, 1.5), _steel_dark_mat)
		var bar_mat := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(18.0 + sx, 19.0, -60.08), Vector3(0.24, 9.8, 0.14), bar_mat)

	var intro_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(18.0, 14.0, -60.6),
		Vector3(0.0, 0.0, 1.0),
		10.0,
		THEME_ID,
		{
			"name_prefix": "Act1BillboardHook",
			"first_y": 2.6,
			"step_y": 3.4,
			"zigzag_x": 1.65,
			"outset": 0.48,
			"grab_radius": 2.45,
		}
	)
	for i in range(intro_hooks.size()):
		var gp: Node3D = intro_hooks[i]
		register_grab_point(gp)
		# Bolted neon-trimmed steel crossbar aligned to EXACT hook Y & Z!
		add_beveled_box(_props_root, Vector3(18.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(13.8, 0.44, 0.56), _steel_dark_mat)
		var trim_mat := _neon_cyan_mat if (i % 2 == 0) else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(18.0, gp.position.y + 0.08, gp.position.z - 0.02), Vector3(13.2, 0.10, 0.08), trim_mat)

	# Checkpoint 1 — Hachiko Overlook (y = 24m)
	add_checkpoint_plaza(1, "1. HACHIKO OVERLOOK", Vector3(18.0, 24.0, -71.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 9.0,
		"progress": 0.22,
		"mascot_accent": NEON_PINK,
		"mascot_quote": "GANBATTE! YOU SWUNG UP THOSE NEON BILLBOARDS LIKE A SHIBUYA LEGEND!",
		"cheer_quotes": [
			"GANBATTE! YOU SWUNG UP THOSE NEON BILLBOARDS LIKE A SHIBUYA LEGEND!",
			"STAND ON THE LEFT, DRAG YOUR GIANT THIRD LEG ON THE RIGHT!",
			"THE SHINKANSEN GLASS LIFT WAITS JUST WEST OF HACHIKO!",
		],
		"sign_text": "HACHIKO OVERLOOK — 24m\nEXPRESS SHINKANSEN GLASS LIFT AHEAD!",
	}))


# ==============================================================================
# ACT 2: 14m OPEN-SKY SHINKANSEN GLASS LIFT & BROKEN DOWN-ESCALATOR (y = 24m -> 54m)
# ==============================================================================

func _build_act_2_glass_lift_and_down_escalator() -> void:
	# 14m Sheer Skyscraper Retaining Wall (y = 30m -> 44m)
	build_sheer_cliff(
		Vector3(-8.0, 30.0, -98.5),
		Vector3(-8.0, 44.0, -100.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act2_ShinkansenLiftCliff", "seed": 7075, "lower_terrace_depth": 7.5})
	)

	# Flush upper step-off lip at y = 44.0 (front edge at z = -98.5 -> exact 0.6m from elevator deck!)
	add_box(_course_root, Vector3(-8.0, 43.75, -99.3), Vector3(8.2, 0.5, 1.6), _steel_dark_mat, Vector3.ZERO, true)

	# Open-Sky Shinkansen Glass Elevator Side Guide Rails ONLY — ZERO top bar (100% open sky!)
	for sx in [-3.4, 3.4]:
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 37.0, -98.0), Vector3(0.46, 14.4, 0.46), _chrome_mat)
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 37.0, -95.4), Vector3(0.18, 14.0, 0.18), _steel_dark_mat)
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 37.0, -96.7), Vector3(0.12, 13.6, 2.3), _glass_mat)
		var rail_neon := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 37.0, -97.68), Vector3(0.10, 13.8, 0.10), rail_neon)

	# 14m Open-Sky Shinkansen Glass Elevator:
	#   - deck size: 5.6 x 0.55 x 5.0 (half_y = 0.275, half_z = 2.5)
	#   - center_z = -95.4 -> back edge = -97.9 -> exact 0.6m clearance from cliff at z = -98.5!
	var lower_terrace_y := 30.0
	var upper_terrace_y := 44.0
	var lift_size := Vector3(5.6, 0.55, 5.0)
	var lift_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, lift_size)
	lift_vis.position.y = lift_size.y * 0.5
	var lift_origin_y := lower_terrace_y + lift_size.y * 0.5 + 0.04
	var lift_travel_h := (upper_terrace_y - lower_terrace_y) - lift_size.y
	var shinkansen_lift := MovingPlatformKit.spawn_elevator(
		_course_root,
		Vector3(-8.0, lift_origin_y, -95.4),
		lift_travel_h,
		lift_size,
		lift_vis,
		{
			"name": "Tokyo_ShinkansenGlassLift",
			"speed": 3.4,
			"pause_sec": 1.30,
			"phase": 0.0,
		}
	)
	register_moving_platform(shinkansen_lift)

	spawn_sign(
		_course_root,
		Vector3(-14.2, 30.0, -93.5),
		"SHINKANSEN EXPRESS GLASS LIFT!\nRIDE 14m STRAIGHT UP THE TOWER!",
		24.0
	)

	# --- CARVED SHAFT #1: NARROW RAILED BROKEN DOWN-ESCALATOR HEADWIND BRIDGE ---
	# Spans Carved Shaft #1 (z = -112.2 to z = -126.8) with belt_dir = +Z (headwind pushback!)
	var down_escalator := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-8.0, 43.92, -119.5),
		Vector3(4.6, 0.55, 14.6),
		Vector3(0.0, 0.0, 1.0),
		4.9,
		THEME_ID,
		{
			"name": "BrokenDownEscalatorBridge",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(down_escalator)

	spawn_sign(
		_course_root,
		Vector3(-3.0, 44.0, -110.5),
		"BROKEN DOWN-ESCALATOR TRENCH!\nFIGHT UPSTREAM & TIME THE SUBWAY DOOR PISTON!",
		-22.0
	)
	# Explicit abyss kill volume deep beneath Carved Shaft #1
	add_abyss_kill_box(AABB(Vector3(-24.0, 8.0, -128.0), Vector3(32.0, 20.0, 18.0)))

	# Auto-grounded Subway-Door Wall Piston #1 beside the middle of the Down-Escalator Bridge
	var piston_1 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		Vector3(-4.4, 45.55, -119.5),
		Vector3(-1.0, 0.0, 0.0),
		3.4,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "SubwayDoorWallPiston_1",
			"phase": 0.0,
			"recess_duration": 1.60,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_1)

	# Auto-grounded Subway-Door Wall Piston #2 guarding the uphill Akihabara ramp
	var piston_2 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		Vector3(-7.6, 50.8, -146.0),
		Vector3(-1.0, 0.0, 0.0),
		3.5,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "SubwayDoorWallPiston_2",
			"phase": 1.4,
			"recess_duration": 1.50,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_2)

	# Original Tokyo NPC 3 — Sumo Mecha Charger patrolling the Battle Plaza after the Down-Escalator!
	var sumo_mecha := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(-10.5, 44.65, -132.5),
		THEME_ID,
		{"name": "Sumo Mecha"}
	)
	register_monster(sumo_mecha)

	# Strategic ED Pill on the Battle Plaza for giant-leg counter-charge against Sumo Mecha!
	var ed1_y := _eval_mountain_y(-15.5, -130.5)
	spawn_ed_pill(Vector3(-15.5, ed1_y + 0.18, -130.5), 1.72, 16.0)

	# Checkpoint 2 — Akihabara Arcade Deck (y = 54m)
	add_checkpoint_plaza(2, "2. AKIHABARA ARCADE DECK", Vector3(-14.0, 54.0, -160.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.48,
		"mascot_accent": NEON_CYAN,
		"mascot_quote": "HIGH SCORE ALERT! YOU OUT-CHARGED THE SUMO MECHA ON AKIHABARA DECK!",
		"cheer_quotes": [
			"HIGH SCORE ALERT! YOU OUT-CHARGED THE SUMO MECHA ON AKIHABARA DECK!",
			"RIDE THE NEON SUSHI-CAROUSEL ACROSS SUBWAY SHAFT #2!",
			"NO COIN NEEDED — INFINITE THIRD-LEG CONTINUES!",
		],
		"sign_text": "AKIHABARA ARCADE DECK — 54m\nNEON SUSHI-CAROUSEL & DRUM ROLLER AHEAD!",
	}))


# ==============================================================================
# ACT 3: SUSHI-CAROUSEL, LANTERN ROLLER, 16m TOKYO TOWER PYLON & RARE +1 LIFE
# ==============================================================================

func _build_act_3_carousel_roller_and_pylon() -> void:
	# --- CARVED SHAFT #2: NEON SUSHI-CAROUSEL CHASM (z = -168.5 -> -184.0) ---
	var carousel_deck_size := Vector3(4.8, 0.55, 4.8)
	var sushi_carousel := MovingPlatformKit.spawn_orbiter(
		_course_root,
		Vector3(-14.0, 55.4, -176.5),
		5.6,
		4,
		carousel_deck_size,
		func() -> Node3D:
			return PlatformThemeFactory.make_deck_visual(THEME_ID, carousel_deck_size),
		{
			"name": "NeonSushiCarousel",
			"vertical_wheel": false,
			"speed": 0.56,
			"phase": 0.0,
		}
	)
	register_moving_platform(sushi_carousel)

	# Central glowing neon pachinko/sushi-bar hub pylon grounded deep into Carved Shaft #2!
	var hub_floor_y := _eval_mountain_y(-14.0, -176.5) - 3.0
	var hub_h := maxf(18.0, 55.4 - hub_floor_y)
	add_fluted_column(_props_root, Vector3(-14.0, hub_floor_y + hub_h * 0.5, -176.5), 1.15, hub_h, _steel_dark_mat, 10)
	add_torus(_props_root, Vector3(-14.0, 55.2, -176.5), 1.55, 0.22, _neon_pink_mat)
	add_torus(_props_root, Vector3(-14.0, 56.2, -176.5), 1.10, 0.16, _neon_cyan_mat)
	add_sphere(_props_root, Vector3(-14.0, 57.1, -176.5), 0.58, _neon_amber_mat)

	# Explicit abyss kill volume deep beneath Carved Shaft #2
	add_abyss_kill_box(AABB(Vector3(-34.0, 14.0, -187.0), Vector3(40.0, 20.0, 22.0)))

	# --- CARVED SHAFT #3: SPINNING NEON LANTERN ROLLER PIT (z = -215.0 -> -230.0) ---
	var roller_r := 1.20
	var roller_len := 15.2
	var lantern_roller := MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(6.0, 61.30, -222.5),
		roller_r,
		roller_len,
		PlatformThemeFactory.make_roller_visual(THEME_ID, roller_r, roller_len),
		{
			"name": "NeonLanternDrumRoller",
			"spin_speed": 2.0,
			"push_strength": 1.0,
		}
	)
	register_moving_platform(lantern_roller)

	spawn_sign(
		_course_root,
		Vector3(0.4, 62.0, -212.5),
		"SPINNING NEON LANTERN ROLLER!\nKEEP YOUR BALANCE OVER SUBWAY SHAFT #3!",
		22.0
	)
	# Explicit abyss kill volume deep beneath Carved Shaft #3
	add_abyss_kill_box(AABB(Vector3(-12.0, 20.0, -233.0), Vector3(36.0, 20.0, 20.0)))

	# Strategic Wank It Pickup on the Roller Landing Terrace for agile footwork!
	var wank_y := _eval_mountain_y(6.0, -236.5)
	spawn_wank_it(Vector3(6.0, wank_y + 0.18, -236.5), 0.48, 14.0)

	# Original Tokyo NPC 4 — Cyber-Drone Swooper patrolling above the Pylon approach!
	var cyber_drone := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(8.5, 72.5, -242.0),
		THEME_ID,
		{"name": "Cyber-Drone Swooper"}
	)
	register_monster(cyber_drone)

	# --- 16m TOKYO TOWER STEEL PYLON SWING-HOOK WALL (y = 70m -> 86m) ---
	spawn_sign(
		_course_root,
		Vector3(18.2, 70.0, -255.0),
		"16m TOKYO TOWER PYLON WALL!\nSWING THE RED-AND-WHITE STEEL CROSSBARS!",
		-26.0
	)

	build_sheer_cliff(
		Vector3(12.0, 70.0, -263.0),
		Vector3(12.0, 86.0, -265.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_TokyoTowerPylonCliff", "seed": 7079, "lower_terrace_depth": 7.5})
	)

	# Alternating Red-and-White Tokyo Tower Steel Pylon Ribs flanking the 16m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(12.0 + sx, 74.2, -262.4), Vector3(1.5, 8.6, 1.8), _tower_red_mat)
		add_beveled_box(_props_root, Vector3(12.0 + sx, 82.6, -262.4), Vector3(1.5, 8.2, 1.8), _tower_white_mat)
	# Crown top crossbar
	add_beveled_box(_props_root, Vector3(12.0, 85.8, -262.4), Vector3(14.6, 0.65, 0.90), _tower_red_mat)

	var pylon_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(12.0, 70.0, -262.5),
		Vector3(0.0, 0.0, 1.0),
		16.0,
		THEME_ID,
		{
			"name_prefix": "Act3TokyoPylonHook",
			"first_y": 2.8,
			"step_y": 3.55,
			"zigzag_x": 1.85,
			"outset": 0.50,
			"grab_radius": 2.35,
		}
	)
	for i in range(pylon_hooks.size()):
		var gp: Node3D = pylon_hooks[i]
		register_grab_point(gp)
		# Bolted red-and-white steel crossbar aligned to EXACT hook Y & Z!
		var bar_mat := _tower_red_mat if (i % 2 == 0) else _tower_white_mat
		add_beveled_box(_props_root, Vector3(12.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.56, 0.72), bar_mat)

	# Checkpoint 3 — Shinjuku Skydeck (y = 86m)
	add_checkpoint_plaza(3, "3. SHINJUKU SKYDECK", Vector3(12.0, 86.0, -273.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.74,
		"mascot_accent": NEON_AMBER,
		"mascot_quote": "16 METERS OF TOKYO TOWER PYLON BEATEN! LOOK EAST FOR THE NEON PENTHOUSE +1 LIFE!",
		"cheer_quotes": [
			"16 METERS OF TOKYO TOWER PYLON BEATEN! LOOK EAST FOR THE NEON PENTHOUSE +1 LIFE!",
			"SHINJUKU SKYDECK SALUTES YOUR THIRD-LEG PENDULUM FORM!",
			"ONLY THE EXPRESS UP-ESCALATOR LAUNCH STANDS BEFORE THE SUMMIT!",
		],
		"sign_text": "SHINJUKU SKYDECK — 86m\nLOOK EAST: 3-HOOK CRANE PENDULUM SWING FOR +1 LIFE!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET IN TOKYO ---
	# High Neon Penthouse Balcony at (38.5, 94.5, -272.0) east across Carved Shaft #4 (36m Drop)!
	# Requires completing a genuine 3-Hook Aerial Pendulum Swing on bolted overhead steel crane jibs!
	var secret_hook_positions: Array[Vector3] = [
		Vector3(24.2, 89.0, -272.2),
		Vector3(28.0, 91.8, -271.6),
		Vector3(31.8, 94.6, -272.2),
	]
	for i in range(secret_hook_positions.size()):
		var hp: Vector3 = secret_hook_positions[i]
		var mast_x := hp.x
		var mast_z := hp.z - 5.8
		var mast_base_y := _eval_mountain_y(mast_x, mast_z) - 3.0
		var mast_top_y := hp.y + 2.0
		var mast_h := maxf(6.0, mast_top_y - mast_base_y)
		# Grounded Tokyo construction crane mast anchored into the northern hillside behind the 36m drop
		add_beveled_box(_props_root, Vector3(mast_x, mast_base_y + mast_h * 0.5, mast_z), Vector3(0.68, mast_h, 0.68), _tower_red_mat)
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y - 0.22, (mast_z + hp.z) * 0.5), Vector3(0.44, 0.44, 6.2), _tower_white_mat)
		add_beveled_box(_props_root, hp + Vector3(0.0, 0.9, 0.0), Vector3(0.18, 1.8, 0.18), _steel_dark_mat)
		var gp := ClimbableGrabPoint.spawn_grab_point(
			_course_root,
			hp,
			THEME_ID,
			{
				"name": "PenthouseCraneHook_%d" % i,
				"normal": Vector3(-1.0, 0.0, 0.0),
				"grab_radius": 2.35,
			}
		)
		register_grab_point(gp)

	# Deep abyss kill volume inside Carved Shaft #4 (36m Drop beneath the 3 aerial crane hooks)
	add_abyss_kill_box(AABB(Vector3(22.0, 42.0, -283.0), Vector3(12.0, 18.0, 22.0)))

	# Decorative neon glass railing crowning the High Neon Penthouse Balcony
	for bz in [-276.2, -267.8]:
		add_beveled_box(_props_root, Vector3(42.8, 95.1, bz), Vector3(0.24, 1.2, 0.24), _chrome_mat)
	add_beveled_box(_props_root, Vector3(42.8, 95.65, -272.0), Vector3(0.16, 0.16, 8.6), _neon_pink_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(39.2, 94.5, -272.0),
		_player_node,
		{
			"name": "OneUp_Tokyo_NeonPenthouseBalcony",
			"claim_reason": "NEON PENTHOUSE BALCONY +1 LIFE!",
			"accent_color": NEON_PINK,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: EXPRESS UP-ESCALATOR LAUNCH & TOKYO TOWER SUMMIT (y = 86m -> 116m)
# ==============================================================================

func _build_act_4_express_launch_and_summit() -> void:
	# Checkpoint 4 — Roppongi Express Deck (y = 93m)
	add_checkpoint_plaza(4, "4. ROPPONGI EXPRESS DECK", Vector3(0.0, 93.0, -306.0), _terrain_cfg({
		"radius_x": 11.0,
		"radius_z": 8.5,
		"progress": 0.86,
		"mascot_accent": NEON_CYAN,
		"mascot_quote": "RIDE THE EXPRESS UP-ESCALATOR BOOST RUNWAY & CROSS THE HOLOGRAM BRIDGE!",
		"cheer_quotes": [
			"RIDE THE EXPRESS UP-ESCALATOR BOOST RUNWAY & CROSS THE HOLOGRAM BRIDGE!",
			"THE TOKYO TOWER SPIRE AND GIANT SHIBA SHRINE ARE RIGHT ABOVE YOU!",
			"FULL SHINKANSEN VELOCITY TO THE SUMMIT, SENPAI!",
		],
		"sign_text": "ROPPONGI EXPRESS DECK — 93m\nEXPRESS UP-ESCALATOR BOOST & HOLOGRAM BRIDGE AHEAD!",
	}))

	# --- CARVED SHAFT #5: NARROW RAILED EXPRESS UP-ESCALATOR SPEED-BOOST RUNWAY ---
	# belt_dir = -Z (tailwind turbo boost!) launching across a thrilling pit jump onto the mid-landing deck!
	var boost_runway := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 92.85, -320.3),
		Vector3(4.6, 0.55, 12.2),
		Vector3(0.0, 0.0, -1.0),
		8.2,
		THEME_ID,
		{
			"name": "ExpressUpEscalatorBoostRunway",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(boost_runway)

	spawn_sign(
		_course_root,
		Vector3(5.6, 93.0, -313.2),
		"EXPRESS UP-ESCALATOR TURBO LAUNCH!\nRIDE THE BOOST & TIME THE HOLOGRAM BLOCKS!",
		-24.0
	)

	# Solid Neon Mid-Landing Deck anchored on deep grounded steel piers inside Carved Shaft #5
	# (spans z = -329.8 to -334.4, catching the 3.4m boost launch cleanly before the 4-block hologram bridge!)
	add_box(_course_root, Vector3(0.0, 92.65, -332.1), Vector3(7.4, 0.70, 4.6), _steel_dark_mat, Vector3.ZERO, true)
	add_beveled_box(_props_root, Vector3(0.0, 93.04, -332.1), Vector3(7.2, 0.06, 4.4), _neon_cyan_mat, Vector3.ZERO, 0.02)
	for px in [-2.8, 2.8]:
		var pier_bot := _eval_mountain_y(px, -332.1) - 3.0
		var pier_h := maxf(18.0, 92.3 - pier_bot)
		add_beveled_box(_props_root, Vector3(px, pier_bot + pier_h * 0.5, -332.1), Vector3(0.85, pier_h, 0.85), _tower_red_mat)

	# --- 4-BLOCK HOLOGRAM PHASE-BLOCK BRIDGE across north half of Carved Shaft #5 (z = -336.6 -> -348.6) ---
	var block_size := Vector3(5.4, 0.55, 3.6)
	var block_positions: Array[Vector3] = [
		Vector3(0.0, 93.8, -336.6),
		Vector3(0.0, 94.8, -340.6),
		Vector3(0.0, 95.8, -344.6),
		Vector3(0.0, 96.8, -348.6),
	]
	for i in range(block_positions.size()):
		var group_idx := i % 2
		var accent := NEON_CYAN if group_idx == 0 else NEON_PINK
		var b_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, block_size, accent)
		var pblock := MovingPlatformKit.spawn_phase_block(
			_course_root,
			block_positions[i],
			block_size,
			b_vis,
			{
				"name": "HologramPhaseBlock_%d" % i,
				"group_idx": group_idx,
				"beat_period": 2.8,
				"warn_window": 0.60,
			}
		)
		register_moving_platform(pblock)

	# Explicit abyss kill volume deep beneath Carved Shaft #5
	add_abyss_kill_box(AABB(Vector3(-22.0, 48.0, -354.0), Vector3(44.0, 22.0, 42.0)))

	# Illuminated neon cyber-torii bollards lining the final Tokyo Tower summit ramp (grounded via eval_y!)
	for i in range(6):
		var u := float(i) / 5.0
		var rz := lerpf(-360.0, -385.0, u)
		for sx in [-6.8, 6.8]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 1.35, rz), Vector3(0.32, 3.2, 0.32), _tower_red_mat)
			var orb_mat := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
			add_sphere(_props_root, Vector3(sx, gy + 3.10, rz), 0.24, orb_mat)

	# Tokyo Tower Summit Plaza (y = 116m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": TOKYO_TOWER_RED,
		"mascot_accent": NEON_CYAN,
		"summit_title": "TOKYO TOWER SUMMIT",
		"summit_sign_text": "TOP OF SHIBUYA SKYLINE!\n116m OF BROKEN ESCALATOR CONQUERED!",
		"summit_mascot_quote": "BORK BORK! YOU BEAT THE INFINITE SHIBUYA ESCALATOR — SHIBA SHRINE BLESSINGS!",
	}))


# ==============================================================================
# GLOBAL LANDMARK: GLOWING TOKYO TOWER SPIRE & GIANT SHIBA SHRINE (GROUNDED!)
# ==============================================================================

func _build_tokyo_tower_and_shiba_shrine_landmark(summit_pos: Vector3) -> void:
	var landmark := Node3D.new()
	landmark.name = "TokyoTowerAndShibaShrineLandmark"
	landmark.position = summit_pos
	_props_root.add_child(landmark)

	# 1. Monumental Glowing Red-and-White Tokyo Tower Spire anchored behind Summit Plaza (z = -17.5 local)
	var tower := Node3D.new()
	tower.name = "TokyoTowerSpire"
	tower.position = Vector3(0.0, 0.0, -17.5)
	landmark.add_child(tower)

	# 4 wide-splayed red steel foundation legs grounded deep into _eval_mountain_y
	for sx in [-7.5, 7.5]:
		for sz in [-6.5, 6.5]:
			var wx: float = summit_pos.x + float(sx)
			var wz: float = summit_pos.z - 17.5 + float(sz)
			var base_local_y := _eval_mountain_y(wx, wz) - summit_pos.y - 4.0
			var pier_h := maxf(5.0, 0.5 - base_local_y)
			add_beveled_box(tower, Vector3(sx, base_local_y + pier_h * 0.5, sz), Vector3(2.8, pier_h, 2.8), _steel_dark_mat, Vector3.ZERO, 0.12)
			# Slanted lower tower leg rising toward the Main Observation Deck (y = 18m)
			var rot_z := 14.0 if sx > 0.0 else -14.0
			var rot_x := -12.0 if sz > 0.0 else 12.0
			add_beveled_box(tower, Vector3(sx * 0.70, 9.5, sz * 0.70), Vector3(1.8, 19.5, 1.8), _tower_red_mat, Vector3(rot_x, 0.0, rot_z), 0.10)

	# Alternating Red-and-White tapered Tokyo Tower tiers (visible all the way from Start Plaza!)
	add_beveled_box(tower, Vector3(0.0, 18.5, 0.0), Vector3(10.8, 3.2, 10.8), _tower_white_mat, Vector3.ZERO, 0.16)
	add_beveled_box(tower, Vector3(0.0, 18.5, 5.52), Vector3(8.8, 1.1, 0.16), _neon_amber_mat, Vector3.ZERO, 0.03)
	add_torus(tower, Vector3(0.0, 20.4, 0.0), 6.2, 0.24, _neon_cyan_mat)

	add_beveled_box(tower, Vector3(0.0, 26.5, 0.0), Vector3(6.4, 13.0, 6.4), _tower_red_mat, Vector3.ZERO, 0.14)
	add_beveled_box(tower, Vector3(0.0, 36.5, 0.0), Vector3(4.6, 8.5, 4.6), _tower_white_mat, Vector3.ZERO, 0.12)
	add_beveled_box(tower, Vector3(0.0, 42.5, 0.0), Vector3(5.6, 2.4, 5.6), _tower_red_mat, Vector3.ZERO, 0.12)
	add_torus(tower, Vector3(0.0, 44.0, 0.0), 3.4, 0.20, _neon_pink_mat)

	# Glowing white-and-red broadcast antenna spire + aviation beacon at y = 58m above summit!
	add_cylinder(tower, Vector3(0.0, 50.0, 0.0), 0.22, 1.25, 13.5, _tower_white_mat)
	add_torus(tower, Vector3(0.0, 52.5, 0.0), 1.4, 0.14, _neon_amber_mat)
	add_sphere(tower, Vector3(0.0, 57.2, 0.0), 0.72, _neon_pink_mat)

	# 2. Giant Golden Shiba Shrine flanking the east overlook of Summit Plaza (x = +12.5, z = -3.5)
	var shrine := Node3D.new()
	shrine.name = "GiantShibaShrine"
	shrine.position = Vector3(12.5, 0.0, -3.5)
	shrine.rotation_degrees = Vector3(0.0, -32.0, 0.0)
	landmark.add_child(shrine)

	var shrine_g := _eval_mountain_y(summit_pos.x + 12.5, summit_pos.z - 3.5) - summit_pos.y - 3.5
	var ped_h := maxf(4.0, 1.2 - shrine_g)
	add_beveled_box(shrine, Vector3(0.0, shrine_g + ped_h * 0.5, 0.0), Vector3(5.8, ped_h, 5.8), _steel_dark_mat, Vector3.ZERO, 0.16)
	add_beveled_box(shrine, Vector3(0.0, 1.4, 0.0), Vector3(5.2, 0.42, 5.2), _tower_red_mat, Vector3.ZERO, 0.08)

	# Monumental Golden Shiba Statue (body, proud chest, head, perky ears, glowing cyber-visor!)
	add_sphere(shrine, Vector3(0.0, 3.4, 0.0), 1.65, _shrine_gold_mat, Vector3(1.05, 1.22, 0.95))
	add_sphere(shrine, Vector3(0.0, 5.8, 0.15), 1.35, _shrine_gold_mat, Vector3(1.08, 0.98, 1.04))
	add_sphere(shrine, Vector3(0.0, 5.5, 1.32), 0.52, _tower_white_mat, Vector3(1.05, 0.82, 1.15))
	add_horn(shrine, Vector3(-0.78, 6.8, 0.10), 0.42, 1.15, _shrine_gold_mat, 0.14, Vector3(8.0, 10.0, 18.0))
	add_horn(shrine, Vector3(0.78, 6.8, 0.10), 0.42, 1.15, _shrine_gold_mat, 0.14, Vector3(8.0, -10.0, -18.0))
	add_beveled_box(shrine, Vector3(0.0, 5.95, 1.25), Vector3(2.1, 0.48, 0.34), _neon_cyan_mat, Vector3.ZERO, 0.08)
	add_torus(shrine, Vector3(0.0, 7.8, 0.15), 1.55, 0.14, _neon_amber_mat, Vector3(14.0, 0.0, 0.0))

	# Warm crimson-amber summit beacon light illuminating the Tokyo Tower & Shiba Shrine
	var spire_light := OmniLight3D.new()
	spire_light.light_color = Color(1.0, 0.56, 0.38)
	spire_light.light_energy = 2.2
	spire_light.omni_range = 42.0
	spire_light.position = Vector3(0.0, 22.0, -6.0)
	landmark.add_child(spire_light)


# ==============================================================================
# SHIBA-SENPAI MASCOT VISUAL (FOR CHECKPOINTS 1-4 & SUMMIT)
# ==============================================================================

func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ShibaSenpai_%d" % milestone_idx

	var gold_fur := make_mat(Color(0.86, 0.55, 0.22), 0.78)
	var cream_fur := make_mat(Color(0.97, 0.93, 0.82), 0.80)
	var inner_ear := make_mat(Color(0.92, 0.68, 0.64), 0.75)
	var nose_mat := make_mat(Color(0.09, 0.08, 0.10), 0.25, 0.15)
	var collar_white := make_mat(Color(0.96, 0.97, 0.99), 0.50)
	var tie_red := make_mat(Color(0.88, 0.12, 0.18), 0.42, 0.08, Color(0.45, 0.04, 0.08), 0.18)

	# Hind paws resting cleanly at y = 0, facing +Z
	add_sphere(root, Vector3(-0.22, 0.10, 0.08), 0.14, cream_fur, Vector3(1.0, 0.72, 1.35))
	add_sphere(root, Vector3(0.22, 0.10, 0.08), 0.14, cream_fur, Vector3(1.0, 0.72, 1.35))
	add_capsule(root, Vector3(-0.22, 0.34, 0.02), 0.13, 0.44, gold_fur)
	add_capsule(root, Vector3(0.22, 0.34, 0.02), 0.13, 0.44, gold_fur)

	# Plump golden torso & cream Shiba belly
	add_sphere(root, Vector3(0.0, 0.92, 0.0), 0.52, gold_fur, Vector3(1.05, 1.18, 0.95))
	add_sphere(root, Vector3(0.0, 0.88, 0.22), 0.38, cream_fur, Vector3(0.96, 1.16, 0.82))

	# Cheering arms
	add_capsule(root, Vector3(-0.56, 1.08, 0.12), 0.11, 0.52, gold_fur, Vector3(-24.0, 0.0, 46.0))
	add_capsule(root, Vector3(0.56, 1.08, 0.12), 0.11, 0.52, gold_fur, Vector3(-24.0, 0.0, -46.0))
	add_sphere(root, Vector3(-0.74, 1.24, 0.24), 0.11, cream_fur)
	add_sphere(root, Vector3(0.74, 1.24, 0.24), 0.11, cream_fur)

	# Salaryman shirt collar & red necktie
	add_torus(root, Vector3(0.0, 1.38, 0.02), 0.30, 0.075, collar_white)
	add_torus(root, Vector3(0.0, 1.34, 0.02), 0.32, 0.025, _neon_cyan_mat)
	add_beveled_box(root, Vector3(0.0, 1.31, 0.34), Vector3(0.15, 0.14, 0.10), tie_red, Vector3.ZERO, 0.025)
	add_beveled_box(root, Vector3(0.0, 1.00, 0.44), Vector3(0.16, 0.52, 0.065), tie_red, Vector3(-11.0, 0.0, 0.0), 0.018)

	# Plump Shiba head, cheeks, snout, nose, ears & glowing cyan cyberpunk visor
	add_sphere(root, Vector3(0.0, 1.74, 0.04), 0.45, gold_fur, Vector3(1.08, 0.96, 1.02))
	add_sphere(root, Vector3(-0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.24, 1.63, 0.27), 0.21, cream_fur, Vector3(1.15, 0.84, 0.95))
	add_sphere(root, Vector3(0.0, 1.64, 0.43), 0.18, cream_fur, Vector3(1.05, 0.80, 1.18))
	add_sphere(root, Vector3(0.0, 1.69, 0.60), 0.065, nose_mat, Vector3(1.15, 0.85, 0.90))
	add_horn(root, Vector3(-0.26, 2.02, 0.02), 0.14, 0.36, gold_fur, 0.14, Vector3(10.0, 12.0, 18.0))
	add_horn(root, Vector3(0.26, 2.02, 0.02), 0.14, 0.36, gold_fur, 0.14, Vector3(10.0, -12.0, -18.0))
	add_horn(root, Vector3(-0.26, 2.04, 0.08), 0.08, 0.23, inner_ear, 0.12, Vector3(10.0, 12.0, 18.0))
	add_horn(root, Vector3(0.26, 2.04, 0.08), 0.08, 0.23, inner_ear, 0.12, Vector3(10.0, -12.0, -18.0))
	add_beveled_box(root, Vector3(0.0, 1.80, 0.42), Vector3(0.76, 0.18, 0.14), _neon_cyan_mat, Vector3.ZERO, 0.035)
	add_horn(root, Vector3(0.0, 0.82, -0.44), 0.16, 0.56, gold_fur, -0.58, Vector3(24.0, 0.0, 0.0))

	if milestone_idx >= 4:
		add_torus(root, Vector3(0.0, 2.26, 0.04), 0.22, 0.045, _shrine_gold_mat)

	return root


# ==============================================================================
# LIVING NEON TOKYO WORLD (3-TIER LOD + DISTANT VISTA + GROUND FOLIAGE + SPIKES)
# ==============================================================================

func _build_living_tokyo_world_scenery() -> void:
	# 1. Far Tokyo Bay & Mount Fuji Silhouette Ring (pushed to radius 580m so skyline vistas stay wide open!)
	var skyline_ring_mat := make_terrain_shader_mat({
		"terrain_pattern": 0,
		"roughness": 0.88,
		"metallic": 0.06,
		"terrain_accent": Color(0.18, 0.22, 0.34),
	})
	build_mountain_ring(Vector3(0.0, 0.0, -205.0), 580.0, -36.0, 96.0, skyline_ring_mat, 707)

	# 2. Populate the ENTIRE 380m x 520m Tokyo massif with grounded 3-Tier LOD skyscrapers,
	#    cherry blossoms, glowing billboards, and solid Jolt colliders!
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 7070,
			"front_max_z": 24.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 4.8,
			"building_clearance": 8.5,
			"wildlife_clearance": 5.6,
			"building_count": 42,
			"mid_building_count": 170,
			"far_building_count": 190,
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
		foliage_rng.seed = 7079
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, _mountain, "san_francisco", foliage_rng)

		# 2b. Line ALL 5 carved subway-shaft chasms with Tokyo pit hazard spikes!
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

	# 3. Iconic Distant Tokyo Vista Landmarks (Tokyo skyline, neon bay horizon & landmarks)
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		THEME_ID,
		{
			"mist_y": MIST_BASE_Y,
			"center_z": -205.0,
		}
	)

	# 4. Grounded Tokyo Monorail Arch Landmarks flanking the hillside
	var monorail_spots: Array[Array] = [
		[-66.0, -82.0, 32.0, 2.2],
		[68.0, -162.0, -40.0, 2.3],
		[-68.0, -258.0, 52.0, 2.4],
	]
	for ms in monorail_spots:
		var mx := float(ms[0])
		var mz := float(ms[1])
		var my := _eval_mountain_y(mx, mz)
		if my > MIST_BASE_Y + 2.0:
			LivingWorldSceneryKit.spawn_spinning_windmill_or_landmark(
				_props_root,
				Vector3(mx, my - 0.85, mz),
				float(ms[2]),
				THEME_ID,
				float(ms[3])
			)

	# 5. Grounded Neon Shibuya Streetlamps framing Start Plaza & Checkpoints 1-4
	var lamp_spots: Array[Array] = [
		[-8.2, 5.2, true, true],
		[8.2, 5.2, false, false],
		[10.5, -53.5, true, true],
		[25.5, -68.0, true, false],
		[11.5, -74.5, false, true],
		[-14.8, -90.0, false, false],
		[-1.8, -104.5, true, true],
		[-21.2, -156.0, true, false],
		[-6.8, -163.5, false, true],
		[19.0, -260.0, false, false],
		[4.8, -270.0, true, true],
		[19.5, -276.0, false, false],
		[-8.5, -303.5, true, true],
		[8.5, -308.5, false, false],
	]
	for ls in lamp_spots:
		var lx := float(ls[0])
		var lz := float(ls[1])
		var ly := _eval_mountain_y(lx, lz)
		_spawn_neon_streetlamp(Vector3(lx, ly - 0.12, lz), bool(ls[2]), bool(ls[3]))


func _spawn_neon_streetlamp(pos: Vector3, with_light: bool, is_cyan: bool) -> void:
	var lamp := Node3D.new()
	lamp.name = "TokyoNeonLamp"
	lamp.position = pos
	_props_root.add_child(lamp)

	var glow_mat := _neon_cyan_mat if is_cyan else _neon_pink_mat
	var light_col := NEON_CYAN if is_cyan else NEON_PINK

	add_cylinder(lamp, Vector3(0.0, 0.35, 0.0), 0.22, 0.32, 0.70, _steel_dark_mat)
	add_fluted_column(lamp, Vector3(0.0, 2.85, 0.0), 0.10, 4.4, _steel_dark_mat, 8)
	add_torus(lamp, Vector3(0.0, 4.90, 0.0), 0.24, 0.05, _chrome_mat)
	add_sphere(lamp, Vector3(0.0, 5.30, 0.0), 0.34, glow_mat)
	add_cylinder(lamp, Vector3(0.0, 5.72, 0.0), 0.04, 0.34, 0.26, _steel_dark_mat)

	if with_light:
		var omni := OmniLight3D.new()
		omni.light_color = light_col
		omni.light_energy = 0.9
		omni.omni_range = 13.0
		omni.position = Vector3(0.0, 5.15, 0.0)
		lamp.add_child(omni)


# ==============================================================================
# ELECTRIC NEON SHIBUYA TWILIGHT ATMOSPHERE
# ==============================================================================

func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"sky_energy": 0.95,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.26,
		"cloud_drift_speed": 0.0040,
		"cloud_lit_color": Color(0.56, 0.42, 0.74),
		"cloud_shadow_color": Color(0.08, 0.08, 0.18),
		"cloud_silver_lining": 0.65,
		"sun_azimuth_deg": -40.0,
		"sun_elevation_deg": 32.0,
		"sun_disc_color": Color(0.92, 0.86, 1.0),
		"sun_disc_intensity": 0.90,
		"mie_intensity": 0.12,
		"horizon_haze_color": Color(0.36, 0.22, 0.44),
		"horizon_haze_strength": 0.22,
		"ground_mist_color": Color(0.24, 0.18, 0.36),
		"mist_upper_y": -28.0,
		"mist_lower_y": -38.0,
		"mist_center_z": -205.0,
		"sky_top": Color(0.06, 0.09, 0.24),
		"sky_horizon": Color(0.46, 0.24, 0.48),
		"ground_bottom": Color(0.05, 0.06, 0.12),
		"ground_horizon": Color(0.28, 0.18, 0.36),
		"ambient_sky_contrib": 0.74,
		"ambient_color": Color(0.36, 0.42, 0.68),
		"ambient_energy": 0.52,
		"tonemap_exposure": 1.04,
		"tonemap_white": 5.4,
		"ssao_enabled": true,
		"ssao_intensity": 1.65,
		"ssao_radius": 1.35,
		"fog_enabled": true,
		"fog_color": Color(0.28, 0.22, 0.42),
		"fog_light_energy": 0.96,
		"fog_density": 0.0010,
		"fog_depth_begin": 95.0,
		"fog_depth_end": 720.0,
		"fog_aerial": 0.38,
		"sun_color": Color(0.86, 0.84, 1.0),
		"sun_energy": 1.18,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-32.0, -40.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.44,
		"glow_strength": 0.92,
		"glow_bloom": 0.12,
		"glow_hdr_threshold": 1.08,
		"adjustment_enabled": true,
		"adjustment_brightness": 1.01,
		"adjustment_contrast": 1.08,
		"adjustment_saturation": 1.14,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "tokyo", world_env, sun)
