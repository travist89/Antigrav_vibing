extends "res://scenes/levels/sculpted_level_base.gd"

## Level 7 (ADULT): 7. Infinite Shibuya Escalator (Tokyo)
## 100% UNIQUE 24m-WIDE 3-LANE STRAIGHT-SHOT SHIBUYA CYBER HIGHWAY!
## Built on SculptedLevelBase with ONE seamless 380m x 500m continuous Neon Tokyo
## Rooftop/Hillside Massif (`build_full_mountain`) + grounded 3-Tier LOD neon skyline
## scenery (`populate_entire_mountain_world`) + Tokyo Vista Landmarks (`spawn_distant_vista_landmarks`).
##
## Features 4 Acts straight North along x ≈ 0 (ZERO switchbacks!), 4 Checkpoints,
## 4 carved subway-shaft chasms with Tokyo pit hazard spikes, and signature Tokyo obstacles:
##   - Act 1 (0 -> 28m): Clean Start Plaza framed by Glowing Neon Torii Arch -> 3 PARALLEL
##     SIDE-BY-SIDE FALL GUYS ESCALATOR LANES over Subway Trench #1 (Left: Boost Up-Escalator +
##     Subway Glass Door Dash Gate; Center: Slow Down-Escalator + Neon Sweeper Sign Boom;
##     Right: Boost Up-Escalator guarded by 2 Robo-Shiba Biters) -> 3-Lane Neon Boulevard.
##   - Act 2 (28 -> 58m): 26m-wide Akihabara Pachinko Pinball Arena tilted uphill with
##     10 Neon Pinball Bumpers in a Pachinko diamond grid, 2 Giant Swinging Neon Lanterns,
##     2 Robo-Shiba Biters, and a strategic ED Pill.
##   - Act 3 (58 -> 88m): Shibuya Crossing Abyss bridged by 3 Interlocking Neon Sushi-Turntable
##     Discs -> Shinjuku Concourse with 2 Stacked Subway Glass Door Dash Gates + 1 Robo-Shiba
##     Biter -> Sole Rare +1 Life on a glowing side Neon Penthouse reached via a Neon Arcade Catapult.
##   - Act 4 (88 -> 114m): Neon Skyscraper Zipline across the final Shibuya chasm -> Twin Neon
##     Sweeper Booms + 2 Robo-Shiba Biters + Sumo Mecha Charger -> Tokyo Tower & Giant Shiba Shrine Summit!

const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const ObstacleExpansionKit := preload("res://scenes/levels/obstacle_expansion_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ThemedLevelMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")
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

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -450.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 48.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 114.0, -372.0)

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
		"subtitle": "24m-wide 3-lane Neon Shibuya cyber-highway, Pachinko arena & Shinkansen zipline — 114m to Tokyo Tower!",
		"mascot_name": "Shiba-Senpai",
		"length_m": 380,
		"height_m": 114,
	}


func _build_level() -> void:
	total_length = 380.0
	total_height = 114.0
	ground_friction = 0.88
	fall_below_path_margin = 18.0
	off_path_death_reason = "DERAILED OFF THE SHIBUYA CYBER HIGHWAY! LOST IN THE NEON RAIN!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 500m Continuous Neon Tokyo Massif carved for a straight-shot 24m 3-lane highway
	_build_continuous_tokyo_mountain()

	# 1. Start Plaza at (0, 0, 0) — 100% clean, framed by the Glowing Shibuya Neon Torii Arch
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.24, 0.26, 0.34),
		"opening_sign": "INFINITE SHIBUYA ESCALATOR!\n3-LANE NEON HIGHWAY: PICK LEFT, CENTER, OR RIGHT!",
	}))
	_build_start_plaza_shibuya_torii()

	# 2. Act 1 — Shibuya 3-Lane Mega-Escalator Boulevard (y: 0 -> 28m)
	_build_act_1_three_lane_escalator_boulevard()

	# 3. Act 2 — Akihabara Pachinko Pinball Arena (y: 28 -> 58m)
	_build_act_2_akihabara_pachinko_arena()

	# 4. Act 3 — Shinjuku Turntable Sky-Deck, Subway Door Dash & Catapult Penthouse +1 Life (y: 58 -> 88m)
	_build_act_3_turntable_skydeck_and_door_dash()

	# 5. Act 4 — Express Shinkansen Zipline, Twin Sweepers, Sumo Mecha & Tokyo Tower Summit (y: 88 -> 114m)
	_build_act_4_shinkansen_zipline_and_summit()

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
	var curb_mat := make_mat(TOKYO_SHOULDER_COLOR, 0.76, 0.08)
	for sx in [-8.88, 8.88]:
		add_beveled_box(_props_root, Vector3(sx, 0.12, 0.0), Vector3(0.24, 0.24, 15.6), curb_mat, Vector3.ZERO, 0.04)
		var strip_mat := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(sx, 0.27, 0.0), Vector3(0.10, 0.06, 15.0), strip_mat, Vector3.ZERO, 0.02)
	for sx in [-8.4, 8.4]:
		add_beveled_box(_props_root, Vector3(sx, 0.48, 7.55), Vector3(0.65, 0.96, 0.65), _steel_dark_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.00, 7.55), Vector3(0.74, 0.10, 0.74), _neon_amber_mat, Vector3.ZERO, 0.02)

	# Monumental Glowing Shibuya Neon Torii Arch framing the 24m 3-lane highway exit (z = -8.6)
	var arch := Node3D.new()
	arch.name = "ShibuyaNeonToriiArch"
	arch.position = Vector3(0.0, 0.0, -8.6)
	_props_root.add_child(arch)

	for sx in [-11.4, 11.4]:
		var gy := _eval_mountain_y(sx, -8.6) - 1.2
		var col_top := 11.2
		var col_h := maxf(8.5, col_top - gy)
		add_fluted_column(arch, Vector3(sx, gy + col_h * 0.5, 0.0), 0.62, col_h, _tower_red_mat, 12)
		add_beveled_box(arch, Vector3(sx, 0.60, 0.0), Vector3(1.65, 1.20, 1.65), _steel_dark_mat, Vector3.ZERO, 0.10)
		add_torus(arch, Vector3(sx, 4.4, 0.0), 0.78, 0.11, _neon_cyan_mat)
		add_torus(arch, Vector3(sx, 7.8, 0.0), 0.78, 0.11, _neon_pink_mat)

	# Lower Torii tie-beam (Nuki) at y = 8.8m and upper Kasagi lintel at y = 11.0m
	add_beveled_box(arch, Vector3(0.0, 8.8, 0.0), Vector3(26.4, 0.72, 0.92), _tower_red_mat, Vector3.ZERO, 0.08)
	add_beveled_box(arch, Vector3(0.0, 8.8, 0.52), Vector3(22.4, 0.18, 0.10), _neon_cyan_mat, Vector3.ZERO, 0.02)
	add_beveled_box(arch, Vector3(0.0, 8.8, -0.52), Vector3(22.4, 0.18, 0.10), _neon_pink_mat, Vector3.ZERO, 0.02)

	add_beveled_box(arch, Vector3(0.0, 11.0, 0.0), Vector3(28.8, 0.90, 1.24), _steel_dark_mat, Vector3.ZERO, 0.12)
	add_beveled_box(arch, Vector3(0.0, 11.54, 0.0), Vector3(29.6, 0.26, 1.38), _tower_red_mat, Vector3.ZERO, 0.06)
	# Center Torii tablet plaque (Gakuzuka) linking the two beams
	add_beveled_box(arch, Vector3(0.0, 9.9, 0.0), Vector3(1.6, 1.45, 0.58), _steel_dark_mat, Vector3.ZERO, 0.06)
	add_beveled_box(arch, Vector3(0.0, 9.9, 0.35), Vector3(1.08, 1.02, 0.08), _neon_amber_mat, Vector3.ZERO, 0.02)

	# Shibuya Crossing zebra-stripe inlays on Start Plaza exit (raised +0.04m, zero Z-fighting)
	for ix in [-5.4, -3.6, -1.8, 0.0, 1.8, 3.6, 5.4]:
		add_beveled_box(arch, Vector3(ix, 0.04, 1.6), Vector3(1.05, 0.04, 2.6), _tower_white_mat, Vector3.ZERO, 0.01)


func _spawn_cyber_highway_gantry(z_pos: float, width_span: float, is_pink_primary: bool) -> void:
	# Grounded overhead neon highway gantry spanning the 24m-wide straight-shot Shibuya cyber highway
	var half_w := width_span * 0.5
	var center_y := _eval_mountain_y(0.0, z_pos)
	var arch_top_y := center_y + 9.2
	var primary_neon := _neon_pink_mat if is_pink_primary else _neon_cyan_mat
	var accent_neon := _neon_cyan_mat if is_pink_primary else _neon_amber_mat

	for sx in [-half_w, half_w]:
		var gy := _eval_mountain_y(sx, z_pos) - 2.2
		var col_h := maxf(7.5, arch_top_y - gy)
		add_beveled_box(_props_root, Vector3(sx, gy + col_h * 0.5, z_pos), Vector3(0.95, col_h, 0.95), _steel_dark_mat, Vector3.ZERO, 0.08)
		add_beveled_box(_props_root, Vector3(sx, arch_top_y - 3.2, z_pos + 0.52), Vector3(0.18, 5.4, 0.12), primary_neon, Vector3.ZERO, 0.02)

	add_beveled_box(_props_root, Vector3(0.0, arch_top_y, z_pos), Vector3(width_span + 1.6, 0.72, 0.88), _steel_dark_mat, Vector3.ZERO, 0.08)
	add_beveled_box(_props_root, Vector3(0.0, arch_top_y, z_pos + 0.48), Vector3(width_span - 0.6, 0.22, 0.10), primary_neon, Vector3.ZERO, 0.02)
	add_beveled_box(_props_root, Vector3(0.0, arch_top_y + 0.55, z_pos), Vector3(6.8, 0.45, 0.42), accent_neon, Vector3.ZERO, 0.04)


# ==============================================================================
# CONTINUOUS 380m x 500m STRAIGHT-SHOT 24m-WIDE SHIBUYA CYBER HIGHWAY MASSIF
# ==============================================================================

func _build_continuous_tokyo_mountain() -> void:
	# 100% STRAIGHT NORTH ALONG x ≈ 0 — ZERO switchbacks!
	# Every boulevard segment is 24m-26m wide so players constantly weave across 3 parallel lanes.
	var path_chains: Array = [
		# Act 1A: Start Plaza -> South Escalator Staging Deck (y: 0 -> 6m)
		{
			"width": 24.0,
			"waypoints": [
				Vector3(0.0, 0.0, -8.0),
				Vector3(0.0, 3.0, -16.0),
				Vector3(0.0, 6.0, -24.0),
			],
		},
		# Act 1B: North Escalator Landing Deck -> CP1 Shibuya Mega-Boulevard (y: 6 -> 28m)
		{
			"width": 24.0,
			"waypoints": [
				Vector3(0.0, 6.0, -64.0),
				Vector3(0.0, 17.0, -83.0),
				Vector3(0.0, 28.0, -101.0),
			],
		},
		# Act 2: 26m-wide Akihabara Pachinko Pinball Arena tilted uphill -> CP2 (y: 28 -> 58m)
		{
			"width": 26.0,
			"waypoints": [
				Vector3(0.0, 28.0, -112.0),
				Vector3(0.0, 38.0, -135.0),
				Vector3(0.0, 48.0, -158.0),
				Vector3(0.0, 58.0, -180.0),
			],
		},
		# Act 3: Shinjuku Door-Dash Concourse climbing from Turntable Landing -> CP3 (y: 61 -> 88m)
		{
			"width": 24.0,
			"waypoints": [
				Vector3(0.0, 61.0, -244.0),
				Vector3(0.0, 74.5, -262.0),
				Vector3(0.0, 88.0, -280.0),
			],
		},
		# Act 4: Final 24m-wide Tokyo Tower Summit Gauntlet from CP4 Zipline Landing -> Summit (y: 96 -> 114m)
		{
			"width": 24.0,
			"waypoints": [
				Vector3(0.0, 96.0, -334.0),
				Vector3(0.0, 105.0, -349.5),
				Vector3(0.0, 114.0, -364.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 14.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 South Escalator Staging Deck (south rim of Carved Subway Trench #1)
		{"pos": Vector3(0.0, 6.0, -28.0), "rx": 14.0, "rz": 6.0, "cliff_transition": 0.22},
		# Act 1 North Escalator Landing Deck (north rim of Carved Subway Trench #1)
		{"pos": Vector3(0.0, 6.0, -61.5), "rx": 14.0, "rz": 5.5, "cliff_transition": 0.22},
		# CP1 — Shibuya Mega-Boulevard Overlook (y = 28m)
		{"pos": Vector3(0.0, 28.0, -107.0), "rx": 14.0, "rz": 8.0, "cliff_transition": 0.22},
		# CP2 — Akihabara Pachinko Deck (y = 58m, south rim of Shibuya Crossing Abyss #2)
		{"pos": Vector3(0.0, 58.0, -186.0), "rx": 14.0, "rz": 8.0, "cliff_transition": 0.22},
		# Act 3 Shinjuku Door-Dash Landing Deck (north rim of Shibuya Crossing Abyss #2)
		{"pos": Vector3(0.0, 61.0, -239.0), "rx": 14.0, "rz": 6.0, "cliff_transition": 0.22},
		# CP3 — Shinjuku Sky-Deck (y = 88m, south rim of Final Shibuya Chasm #4 + Catapult Launch)
		{"pos": Vector3(0.0, 88.0, -286.0), "rx": 14.0, "rz": 8.0, "cliff_transition": 0.22},
		# Act 3 SOLE RARE +1 LIFE Secret: Glowing Side Neon Penthouse east across Chasm #3!
		{"pos": Vector3(36.0, 95.0, -286.0), "rx": 6.5, "rz": 6.0, "cliff_transition": 0.22},
		# CP4 — Roppongi Express Zipline Deck (y = 96m, north rim of Final Shibuya Chasm #4)
		{"pos": Vector3(0.0, 96.0, -330.0), "rx": 14.0, "rz": 6.5, "cliff_transition": 0.22},
		# Tokyo Tower Summit Plaza (y = 114m)
		{"pos": SUMMIT_POS, "rx": 15.0, "rz": 13.5, "cliff_transition": 0.30},
	]

	_chasms = [
		# Carved Subway Trench #1: Spanned by 3 Parallel Side-by-Side Fall Guys Escalator Lanes (z = -34 -> -57)
		{"center": Vector3(0.0, 6.0, -45.5), "rx": 16.0, "rz": 10.5, "depth": 36.0},
		# Carved Shibuya Crossing Abyss #2: Spanned by 3 Interlocking Neon Sushi-Turntable Discs (z = -194 -> -234)
		{"center": Vector3(0.0, 59.0, -214.0), "rx": 18.0, "rz": 18.5, "depth": 38.0},
		# Carved Penthouse Chasm #3: Drop beneath the Neon Arcade Catapult to the +1 Life Penthouse!
		{"center": Vector3(23.5, 88.0, -286.0), "rx": 7.5, "rz": 10.0, "depth": 38.0},
		# Carved Final Shibuya Chasm #4: Spanned by the Express Shinkansen Zipline Rail (z = -294 -> -324)
		{"center": Vector3(0.0, 90.0, -309.5), "rx": 18.0, "rz": 14.0, "depth": 40.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "Tokyo_ShibuyaCyberHighwayMassif",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 256,
		"mist_base_y": MIST_BASE_Y,
		"seed": 7071,
		"ridge_amp": 24.0,
		"path_blend_width": 16.0,
		"shoulder_width": 1.8,
		"trail_crown": 0.03,
		"material": _terrain_mat,
		"path_color": TOKYO_PATH_COLOR,
		"shoulder_color": TOKYO_SHOULDER_COLOR,
		"slope_color": TOKYO_SLOPE_COLOR,
		"cliff_color": TOKYO_CLIFF_COLOR,
		"accent_color": Color(0.20, 0.24, 0.36),
	})


# ==============================================================================
# ACT 1: SHIBUYA 3-LANE MEGA-ESCALATOR BOULEVARD (y = 0m -> 28m)
# ==============================================================================

func _build_act_1_three_lane_escalator_boulevard() -> void:
	spawn_sign(
		_course_root,
		Vector3(0.0, 6.0, -26.5),
		"3-LANE MEGA-ESCALATOR TRENCH!\nLEFT: BOOST + GLASS DOORS | CENTER: SLOW + SWEEPER | RIGHT: BOOST + ROBO-SHIBAS!",
		0.0
	)

	# --- 3 PARALLEL SIDE-BY-SIDE FALL GUYS ESCALATOR LANES OVER SUBWAY TRENCH #1 ---
	# Span from South Staging Deck (z = -33.5) to North Landing Deck (z = -57.5), length 24.0m
	# Left Lane (x = -7.0): Fast Forward Up-Escalator (belt_dir = -Z, mode = "boost") + Subway Glass Door Dash Gate
	var left_escalator := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-7.0, 5.75, -45.5),
		Vector3(5.2, 0.55, 24.0),
		Vector3(0.0, 0.0, -1.0),
		6.8,
		THEME_ID,
		{
			"name": "ShibuyaEscalator_LeftBoost",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(left_escalator)

	var left_door_dash := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		Vector3(-7.0, 6.02, -45.5),
		3,
		5.0,
		0.0,
		THEME_ID,
		{
			"name": "Act1_SubwayGlassDoorDash",
			"seed": 701,
			"gate_height": 3.8,
		}
	)
	register_moving_platform(left_door_dash)

	# Center Lane (x = 0.0): Backward Down-Escalator (belt_dir = +Z, mode = "slow") + Neon Sweeper Sign Boom
	var center_escalator := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 5.75, -45.5),
		Vector3(5.4, 0.55, 24.0),
		Vector3(0.0, 0.0, 1.0),
		4.6,
		THEME_ID,
		{
			"name": "ShibuyaEscalator_CenterSlow",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(center_escalator)

	var center_sweeper := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(0.0, 6.02, -45.5),
		6.0,
		1.65,
		0.85,
		THEME_ID,
		{
			"name": "Act1_NeonSweeperSignBoom",
			"dual_arms": true,
			"phase": 0.4,
		}
	)
	register_moving_platform(center_sweeper)

	# Right Lane (x = +7.0): Fast Forward Up-Escalator (belt_dir = -Z, mode = "boost") guarded by 2 Robo-Shiba Biters!
	var right_escalator := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(7.0, 5.75, -45.5),
		Vector3(5.2, 0.55, 24.0),
		Vector3(0.0, 0.0, -1.0),
		6.8,
		THEME_ID,
		{
			"name": "ShibuyaEscalator_RightBoost",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(right_escalator)

	# 2 Robo-Shiba Biters guarding the Right Lane entry & exit decks!
	_spawn_robo_shiba_biter(1, Vector3(7.2, _eval_mountain_y(7.2, -30.5) + 0.05, -30.5), 3.4)
	_spawn_robo_shiba_biter(2, Vector3(7.2, _eval_mountain_y(7.2, -60.5) + 0.05, -60.5), 3.8)

	# Explicit abyss kill volume deep beneath Carved Subway Trench #1
	add_abyss_kill_box(AABB(Vector3(-22.0, -32.0, -58.0), Vector3(44.0, 22.0, 26.0)))

	# Moving Neon Laser Wall Barrier gliding back-and-forth along the uphill 3-lane highway after the escalators!
	var laser_wall_start := Vector3(0.0, _eval_mountain_y(0.0, -70.0), -70.0)
	var laser_wall_end := Vector3(0.0, _eval_mountain_y(0.0, -92.0), -92.0)
	var laser_wall := ObstacleExpansionKit.spawn_moving_laser_wall(
		_hazards_root,
		laser_wall_start,
		laser_wall_end,
		16.0,
		2.6,
		5.2,
		THEME_ID,
		{
			"name": "Act1_MovingNeonLaserWall",
			"beam_y": 0.90,
		}
	)
	register_moving_platform(laser_wall)

	# Overhead Cyber Highway Gantries framing the 24m-wide 3-lane climb to CP1
	_spawn_cyber_highway_gantry(-32.5, 24.0, false)
	_spawn_cyber_highway_gantry(-58.5, 24.0, true)
	_spawn_cyber_highway_gantry(-83.0, 24.0, false)

	# Checkpoint 1 — Shibuya Mega-Boulevard Overlook (y = 28m)
	add_checkpoint_plaza(1, "1. SHIBUYA MEGA-BOULEVARD", Vector3(0.0, 28.0, -107.0), _terrain_cfg({
		"radius_x": 13.0,
		"radius_z": 7.5,
		"progress": 0.25,
		"mascot_accent": NEON_PINK,
		"mascot_quote": "SUGOI! YOU SURVIVED THE 3-LANE MEGA-ESCALATOR TRENCH!",
		"cheer_quotes": [
			"SUGOI! YOU SURVIVED THE 3-LANE MEGA-ESCALATOR TRENCH!",
			"NEXT UP: THE 26m-WIDE AKIHABARA PACHINKO PINBALL ARENA!",
			"DODGE THE SWINGING NEON LANTERNS & BOUNCE LIKE A SILVER BALL!",
		],
		"sign_text": "SHIBUYA MEGA-BOULEVARD — 28m\nAKIHABARA PACHINKO PINBALL ARENA AHEAD!",
	}))


# ==============================================================================
# ACT 2: AKIHABARA PACHINKO PINBALL ARENA (y = 28m -> 58m)
# ==============================================================================

func _build_act_2_akihabara_pachinko_arena() -> void:
	spawn_sign(
		_course_root,
		Vector3(9.5, 28.0, -112.5),
		"AKIHABARA PACHINKO ARENA!\n10 NEON PINBALL BUMPERS + GIANT SWINGING LANTERNS!",
		-24.0
	)

	# 10 Neon Pinball Bumpers arranged in a giant playable Pachinko diamond grid across the 26m-wide tilted plaza!
	var bumper_coords: Array[Vector2] = [
		Vector2(0.0, -124.0),                               # Row 1: 1 bumper (diamond tip)
		Vector2(-5.8, -134.0), Vector2(5.8, -134.0),        # Row 2: 2 bumpers
		Vector2(-9.5, -145.0), Vector2(0.0, -145.0), Vector2(9.5, -145.0),  # Row 3: 3 bumpers (widest!)
		Vector2(-5.8, -156.0), Vector2(5.8, -156.0),        # Row 4: 2 bumpers
		Vector2(-3.6, -167.0), Vector2(3.6, -167.0),        # Row 5: 2 bumpers (closing funnel)
	]
	for i in range(bumper_coords.size()):
		var bc: Vector2 = bumper_coords[i]
		var by := _eval_mountain_y(bc.x, bc.y)
		var bumper := AdvancedObstacleKit.spawn_pinball_bumper(
			_hazards_root,
			Vector3(bc.x, by, bc.y),
			1.55,
			15.5,
			THEME_ID,
			{
				"name": "PachinkoPinballBumper_%02d" % (i + 1),
				"callout": "PACHINKO JACKPOT!",
			}
		)
		register_moving_platform(bumper)

	# Twin Sweeping Neon Laser Turrets on the Akihabara Pachinko deck (jump over the cyan/magenta beams!)
	var laser_1_y := _eval_mountain_y(0.0, -134.0)
	var laser_1 := ObstacleExpansionKit.spawn_laser_beam_sweeper(
		_hazards_root,
		Vector3(0.0, laser_1_y, -134.0),
		9.5,
		1.35,
		0.72,
		THEME_ID,
		{
			"name": "PachinkoNeonLaser_1",
			"phase": 0.0,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(laser_1)

	var laser_2_y := _eval_mountain_y(0.0, -156.0)
	var laser_2 := ObstacleExpansionKit.spawn_laser_beam_sweeper(
		_hazards_root,
		Vector3(0.0, laser_2_y, -156.0),
		9.5,
		1.35,
		0.72,
		THEME_ID,
		{
			"name": "PachinkoNeonLaser_2",
			"reverse": true,
			"phase": 1.1,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(laser_2)

	# 2 Robo-Shiba Biters patrolling the left & right Pachinko flanks!
	_spawn_robo_shiba_biter(3, Vector3(-8.2, _eval_mountain_y(-8.2, -150.5) + 0.05, -150.5), 4.2)
	_spawn_robo_shiba_biter(4, Vector3(8.2, _eval_mountain_y(8.2, -150.5) + 0.05, -150.5), 4.2)

	# Strategic ED Pill on the lower-left Pachinko apron for super-sized third-leg ricochet chaos!
	var ed_y := _eval_mountain_y(-8.2, -126.5)
	spawn_ed_pill(Vector3(-8.2, ed_y + 0.18, -126.5), 1.72, 16.0)

	# Neon arcade gantry framing the top of the Pachinko Arena
	_spawn_cyber_highway_gantry(-174.0, 26.0, true)

	# Checkpoint 2 — Akihabara Pachinko Deck (y = 58m)
	add_checkpoint_plaza(2, "2. AKIHABARA PACHINKO DECK", Vector3(0.0, 58.0, -186.0), _terrain_cfg({
		"radius_x": 13.0,
		"radius_z": 7.5,
		"progress": 0.52,
		"mascot_accent": NEON_CYAN,
		"mascot_quote": "JACKPOT! YOU PINBALLED STRAIGHT THROUGH AKIHABARA ARENA!",
		"cheer_quotes": [
			"JACKPOT! YOU PINBALLED STRAIGHT THROUGH AKIHABARA ARENA!",
			"RIDE THE 3 INTERLOCKING SUSHI-TURNTABLE DISCS OVER SHIBUYA ABYSS!",
			"THEN SMASH THROUGH THE STACKED SUBWAY GLASS DOOR DASH!",
		],
		"sign_text": "AKIHABARA PACHINKO DECK — 58m\n3 INTERLOCKING SUSHI-TURNTABLE DISCS AHEAD!",
	}))


# ==============================================================================
# ACT 3: SHINJUKU TURNTABLE SKY-DECK, DOOR DASH & CATAPULT PENTHOUSE (y = 58m -> 88m)
# ==============================================================================

func _build_act_3_turntable_skydeck_and_door_dash() -> void:
	# --- CARVED SHIBUYA CROSSING ABYSS #2: 3 INTERLOCKING NEON SUSHI-TURNTABLE DISCS ---
	# Spans z = -194.0 -> -234.0 across a massive 40m Shibuya Crossing chasm!
	var disc_1 := ObstacleExpansionKit.spawn_turntable_disc(
		_course_root,
		Vector3(-2.5, 58.2, -201.5),
		6.6,
		1.05,
		THEME_ID,
		{"name": "SushiTurntableDisc_1"}
	)
	register_moving_platform(disc_1)

	var disc_2 := ObstacleExpansionKit.spawn_turntable_disc(
		_course_root,
		Vector3(2.5, 59.2, -214.0),
		6.8,
		-1.20,
		THEME_ID,
		{"name": "SushiTurntableDisc_2"}
	)
	register_moving_platform(disc_2)

	var disc_3 := ObstacleExpansionKit.spawn_turntable_disc(
		_course_root,
		Vector3(-2.0, 60.2, -226.5),
		6.6,
		1.10,
		THEME_ID,
		{"name": "SushiTurntableDisc_3"}
	)
	register_moving_platform(disc_3)

	# Grounded deep central neon piers under the 3 turntable discs so they look architecturally supported!
	for dpos in [Vector3(-2.5, 58.2, -201.5), Vector3(2.5, 59.2, -214.0), Vector3(-2.0, 60.2, -226.5)]:
		var floor_y := _eval_mountain_y(dpos.x, dpos.z) - 3.0
		var pier_h := maxf(14.0, (dpos.y - 0.6) - floor_y)
		add_fluted_column(_props_root, Vector3(dpos.x, floor_y + pier_h * 0.5, dpos.z), 1.05, pier_h, _steel_dark_mat, 10)
		add_torus(_props_root, Vector3(dpos.x, dpos.y - 0.9, dpos.z), 1.45, 0.16, _neon_pink_mat)

	# Explicit abyss kill volume deep beneath Shibuya Crossing Abyss #2
	add_abyss_kill_box(AABB(Vector3(-24.0, 14.0, -236.0), Vector3(48.0, 22.0, 44.0)))

	# --- SHINJUKU CONCOURSE: GIANT NEON HAMSTER WHEEL + 2 STACKED SUBWAY GLASS DOOR DASH GATES ---
	spawn_sign(
		_course_root,
		Vector3(-9.5, 61.0, -241.0),
		"SHINJUKU SUBWAY DOOR DASH!\nRUN THROUGH THE NEON HAMSTER WHEEL & CRASH REAL GLASS DOORS!",
		22.0
	)

	var gate_1_y := _eval_mountain_y(0.0, -254.0)
	var gate_1 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		Vector3(0.0, gate_1_y, -254.0),
		4,
		16.0,
		0.0,
		THEME_ID,
		{
			"name": "ShinjukuDoorDash_Gate1",
			"seed": 702,
			"gate_height": 4.0,
		}
	)
	register_moving_platform(gate_1)
	_build_door_dash_flank_walls(-254.0, gate_1_y)

	var gate_2_y := _eval_mountain_y(0.0, -268.0)
	var gate_2 := ObstacleExpansionKit.spawn_breakaway_gate(
		_hazards_root,
		Vector3(0.0, gate_2_y, -268.0),
		4,
		16.0,
		0.0,
		THEME_ID,
		{
			"name": "ShinjukuDoorDash_Gate2",
			"seed": 703,
			"gate_height": 4.0,
		}
	)
	register_moving_platform(gate_2)
	_build_door_dash_flank_walls(-268.0, gate_2_y)

	# Robo-Shiba Biter #5 patrolling between the two stacked Subway Glass Door Dash Gates!
	_spawn_robo_shiba_biter(5, Vector3(0.0, _eval_mountain_y(0.0, -261.0) + 0.05, -261.0), 5.5)

	# Checkpoint 3 — Shinjuku Sky-Deck (y = 88m)
	add_checkpoint_plaza(3, "3. SHINJUKU SKY-DECK", Vector3(0.0, 88.0, -286.0), _terrain_cfg({
		"radius_x": 13.0,
		"radius_z": 7.5,
		"progress": 0.76,
		"mascot_accent": NEON_AMBER,
		"mascot_quote": "SHINJUKU SKY-DECK CLEARED! LOOK EAST FOR THE NEON ARCADE CATAPULT TO +1 LIFE!",
		"cheer_quotes": [
			"SHINJUKU SKY-DECK CLEARED! LOOK EAST FOR THE NEON ARCADE CATAPULT TO +1 LIFE!",
			"OR STEP NORTH ONTO THE EXPRESS SHINKANSEN ZIPLINE!",
			"TOKYO TOWER SUMMIT IS RIGHT ACROSS THE FINAL CHASM!",
		],
		"sign_text": "SHINJUKU SKY-DECK — 88m\nEAST: ARCADE CATAPULT (+1 LIFE) | NORTH: SHINKANSEN ZIPLINE!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET IN TOKYO ---
	# Glowing Side Neon Penthouse at (36.0, 95.0, -286.0) reached via a Neon Arcade Catapult!
	var penthouse_catapult := ObstacleExpansionKit.spawn_catapult_pad(
		_course_root,
		Vector3(10.8, 88.02, -286.0),
		Vector3(35.5, 95.6, -286.0),
		14.0,
		THEME_ID,
		{
			"name": "NeonArcadeCatapult_ToPenthouse",
			"callout": "PENTHOUSE LAUNCH!",
		}
	)
	register_moving_platform(penthouse_catapult)

	# Return Catapult on the Neon Penthouse so the player can zip right back to CP3!
	var return_catapult := ObstacleExpansionKit.spawn_catapult_pad(
		_course_root,
		Vector3(31.8, 95.02, -282.5),
		Vector3(5.5, 88.6, -286.0),
		10.0,
		THEME_ID,
		{
			"name": "NeonArcadeCatapult_Return",
			"callout": "RETURN TO SKY-DECK!",
		}
	)
	register_moving_platform(return_catapult)

	# Explicit abyss kill volume beneath Carved Penthouse Chasm #3
	add_abyss_kill_box(AABB(Vector3(15.0, 42.0, -297.0), Vector3(17.0, 20.0, 22.0)))

	# Glowing Neon Penthouse glass railing & skyline trim
	for bz in [-290.5, -281.5]:
		add_beveled_box(_props_root, Vector3(41.2, 95.6, bz), Vector3(0.24, 1.25, 0.24), _chrome_mat)
	add_beveled_box(_props_root, Vector3(41.2, 96.2, -286.0), Vector3(0.18, 0.18, 9.2), _neon_pink_mat)
	add_beveled_box(_props_root, Vector3(41.2, 95.55, -286.0), Vector3(0.10, 1.0, 8.8), _glass_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(37.5, 95.0, -286.0),
		_player_node,
		{
			"name": "OneUp_Tokyo_NeonPenthouse",
			"claim_reason": "NEON PENTHOUSE +1 LIFE!",
			"accent_color": NEON_PINK,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


func _build_door_dash_flank_walls(z_pos: float, base_y: float) -> void:
	# Neon-trimmed subway concrete flank walls on outer edges (x = +-10.4) so players charge the glass doors!
	for sx in [-10.4, 10.4]:
		var gy := _eval_mountain_y(sx, z_pos)
		add_box(_course_root, Vector3(sx, gy + 1.8, z_pos), Vector3(4.6, 3.8, 0.85), _steel_dark_mat, Vector3.ZERO, true)
		var trim := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
		add_beveled_box(_props_root, Vector3(sx, gy + 3.75, z_pos), Vector3(4.7, 0.16, 0.96), trim, Vector3.ZERO, 0.02)
	# Overhead subway station header linking the gate
	add_beveled_box(_props_root, Vector3(0.0, base_y + 4.45, z_pos), Vector3(24.0, 0.55, 0.72), _steel_dark_mat, Vector3.ZERO, 0.06)
	add_beveled_box(_props_root, Vector3(0.0, base_y + 4.45, z_pos + 0.40), Vector3(20.0, 0.16, 0.08), _neon_amber_mat, Vector3.ZERO, 0.02)


# ==============================================================================
# ACT 4: EXPRESS SHINKANSEN ZIPLINE, TWIN SWEEPERS & TOKYO TOWER SUMMIT (y = 88 -> 114m)
# ==============================================================================

func _build_act_4_shinkansen_zipline_and_summit() -> void:
	# --- CARVED FINAL SHIBUYA CHASM #4: NEON SKYSCRAPER ZIPLINE RAIL ---
	var shinkansen_zipline := ObstacleExpansionKit.spawn_zipline_rail(
		_course_root,
		Vector3(0.0, 88.02, -292.2),
		Vector3(0.0, 96.02, -326.2),
		18.0,
		THEME_ID,
		{
			"name": "ShinkansenSkyscraperZipline",
			"callout": "SHINKANSEN ZIPLINE!",
		}
	)
	register_moving_platform(shinkansen_zipline)

	# Explicit abyss kill volume deep beneath Final Shibuya Chasm #4
	add_abyss_kill_box(AABB(Vector3(-24.0, 46.0, -325.0), Vector3(48.0, 22.0, 32.0)))

	# Checkpoint 4 — Roppongi Express Zipline Deck (y = 96m)
	add_checkpoint_plaza(4, "4. ROPPONGI EXPRESS DECK", Vector3(0.0, 96.0, -330.0), _terrain_cfg({
		"radius_x": 13.0,
		"radius_z": 6.5,
		"progress": 0.88,
		"mascot_accent": NEON_CYAN,
		"mascot_quote": "FULL SHINKANSEN VELOCITY! DODGE THE TWIN SWEEPERS & SUMO MECHA TO THE SUMMIT!",
		"cheer_quotes": [
			"FULL SHINKANSEN VELOCITY! DODGE THE TWIN SWEEPERS & SUMO MECHA TO THE SUMMIT!",
			"THE TOKYO TOWER SPIRE AND GIANT SHIBA SHRINE ARE RIGHT ABOVE YOU!",
			"FINAL 18 METERS — DON'T GET RINGED OUT BY SUMO MECHA!",
		],
		"sign_text": "ROPPONGI EXPRESS DECK — 96m\nTWIN NEON SWEEPERS & SUMO MECHA GUARD TOKYO TOWER!",
	}))

	# Strategic Wank It Pickup on CP4 for agile footwork past the Twin Sweepers & Sumo Mecha!
	spawn_wank_it(Vector3(-8.2, 96.18, -331.5), 0.48, 14.0)

	# --- TWIN COUNTER-ROTATING NEON SWEEPER BOOMS ACROSS THE 24m-WIDE SUMMIT GAUNTLET ---
	var sw_left_y := _eval_mountain_y(-5.6, -345.0)
	var sweeper_left := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(-5.6, sw_left_y + 0.05, -345.0),
		9.0,
		1.75,
		0.85,
		THEME_ID,
		{
			"name": "TwinNeonSweeper_Left",
			"dual_arms": true,
			"phase": 0.0,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(sweeper_left)

	var sw_right_y := _eval_mountain_y(5.6, -345.0)
	var sweeper_right := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(5.6, sw_right_y + 0.05, -345.0),
		9.0,
		1.75,
		0.85,
		THEME_ID,
		{
			"name": "TwinNeonSweeper_Right",
			"dual_arms": true,
			"reverse": true,
			"phase": 1.15,
			"ground_fn": Callable(self, "_eval_mountain_y"),
		}
	)
	register_moving_platform(sweeper_right)

	# 2 Robo-Shiba Biters (#6 & #7) flanking the final summit gauntlet!
	_spawn_robo_shiba_biter(6, Vector3(-7.4, _eval_mountain_y(-7.4, -354.5) + 0.05, -354.5), 4.0)
	_spawn_robo_shiba_biter(7, Vector3(7.4, _eval_mountain_y(7.4, -354.5) + 0.05, -354.5), 4.0)

	# Final Boss Guardian: Sumo Mecha Charger defending the Tokyo Tower Summit approach!
	var sumo_mecha := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(0.0, _eval_mountain_y(0.0, -358.5) + 0.05, -358.5),
		THEME_ID,
		{"name": "Sumo Mecha"}
	)
	register_monster(sumo_mecha)

	# Illuminated neon cyber-torii bollards lining the final Tokyo Tower summit highway
	for i in range(5):
		var u := float(i) / 4.0
		var rz := lerpf(-338.0, -362.0, u)
		for sx in [-12.2, 12.2]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 1.45, rz), Vector3(0.36, 3.3, 0.36), _tower_red_mat)
			var orb_mat := _neon_cyan_mat if sx < 0.0 else _neon_pink_mat
			add_sphere(_props_root, Vector3(sx, gy + 3.25, rz), 0.26, orb_mat)

	# Tokyo Tower Summit Plaza (y = 114m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 14.0,
		"radius_z": 12.5,
		"summit_accent": TOKYO_TOWER_RED,
		"mascot_accent": NEON_CYAN,
		"summit_title": "TOKYO TOWER SUMMIT",
		"summit_sign_text": "TOP OF SHIBUYA CYBER HIGHWAY!\n114m OF NEON CHAOS CONQUERED!",
		"summit_mascot_quote": "BORK BORK! YOU CONQUERED THE 3-LANE SHIBUYA HIGHWAY — SHIBA SHRINE BLESSINGS!",
	}))


# ==============================================================================
# ROBO-SHIBA BITER (THEMED LEVEL MONSTER — 7 PATROLLING THE LANES & DECKS)
# ==============================================================================

func _spawn_robo_shiba_biter(idx: int, pos: Vector3, patrol_r: float = 4.0) -> Node3D:
	var monster := ThemedLevelMonsterScript.new()
	monster.name = "RoboShibaBiter_%d" % idx
	_hazards_root.add_child(monster)
	var vis := _create_robo_shiba_visual(idx)
	monster.setup(self, vis, pos, {
		"behavior": ThemedLevelMonsterScript.MonsterBehavior.BITER,
		"name": "Robo-Shiba Biter",
		"patrol_radius": patrol_r,
		"move_speed": 4.0,
		"detect_radius": 8.0,
		"tug_force": 34.0,
		"melee_hp": 2,
	})
	register_monster(monster)
	return monster


func _create_robo_shiba_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "RoboShibaVisual_%d" % idx

	var gold_plate := make_mat(Color(0.86, 0.56, 0.22), 0.34, 0.62)
	var dark_chassis := _steel_dark_mat
	var cream_plate := make_mat(Color(0.92, 0.90, 0.84), 0.38, 0.45)

	# Cybernetic Shiba body & armored belly
	add_sphere(root, Vector3(0.0, 0.52, -0.04), 0.40, gold_plate, Vector3(0.98, 0.82, 1.44))
	add_beveled_box(root, Vector3(0.0, 0.46, 0.02), Vector3(0.62, 0.28, 0.84), dark_chassis, Vector3.ZERO, 0.05)
	# Head + cyber snout + glowing neon visor
	add_sphere(root, Vector3(0.0, 0.68, 0.50), 0.30, gold_plate, Vector3(1.06, 0.92, 1.05))
	add_sphere(root, Vector3(0.0, 0.62, 0.74), 0.14, cream_plate, Vector3(1.05, 0.80, 1.15))
	add_beveled_box(root, Vector3(0.0, 0.74, 0.72), Vector3(0.54, 0.14, 0.14), _neon_cyan_mat, Vector3.ZERO, 0.03)
	# Perky cyber-Shiba ears with neon pink tips
	add_horn(root, Vector3(-0.18, 0.94, 0.46), 0.10, 0.28, dark_chassis, 0.12, Vector3(10.0, 12.0, 18.0))
	add_horn(root, Vector3(0.18, 0.94, 0.46), 0.10, 0.28, dark_chassis, 0.12, Vector3(10.0, -12.0, -18.0))
	add_sphere(root, Vector3(-0.22, 1.14, 0.48), 0.055, _neon_pink_mat)
	add_sphere(root, Vector3(0.22, 1.14, 0.48), 0.055, _neon_pink_mat)
	# Neon collar ring
	add_torus(root, Vector3(0.0, 0.58, 0.28), 0.26, 0.045, _neon_pink_mat, Vector3(72.0, 0.0, 0.0))
	# 4 articulated metallic robo-paws
	for paw_pos in [
		Vector3(-0.26, 0.18, 0.30),
		Vector3(0.26, 0.18, 0.30),
		Vector3(-0.26, 0.18, -0.34),
		Vector3(0.26, 0.18, -0.34),
	]:
		add_capsule(root, paw_pos, 0.09, 0.34, dark_chassis)
		add_sphere(root, paw_pos + Vector3(0.0, -0.13, 0.04), 0.09, _chrome_mat, Vector3(1.0, 0.65, 1.25))

	return root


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
			var rot_z := 14.0 if sx > 0.0 else -14.0
			var rot_x := -12.0 if sz > 0.0 else 12.0
			add_beveled_box(tower, Vector3(sx * 0.70, 9.5, sz * 0.70), Vector3(1.8, 19.5, 1.8), _tower_red_mat, Vector3(rot_x, 0.0, rot_z), 0.10)

	# Alternating Red-and-White tapered Tokyo Tower tiers (visible straight down the 3-lane highway from Start Plaza!)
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
	build_mountain_ring(Vector3(0.0, 0.0, -195.0), 580.0, -36.0, 96.0, skyline_ring_mat, 707)

	# 2. Populate the ENTIRE 380m x 500m Tokyo massif with grounded 3-Tier LOD skyscrapers,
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

		# 2b. Line ALL carved subway-shaft chasms with Tokyo pit hazard spikes!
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
			"center_z": -195.0,
		}
	)

	# 4. Grounded Tokyo Monorail Arch Landmarks flanking the straight-shot cyber highway
	var monorail_spots: Array[Array] = [
		[-64.0, -78.0, 32.0, 2.2],
		[66.0, -152.0, -40.0, 2.3],
		[-66.0, -252.0, 52.0, 2.4],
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

	# 5. Grounded Neon Shibuya Streetlamps lining the 24m-wide straight-shot cyber highway & checkpoints
	var lamp_spots: Array[Array] = [
		[-8.2, 5.2, true, true],
		[8.2, 5.2, false, false],
		[-12.8, -26.0, true, true],
		[12.8, -26.0, false, false],
		[-12.8, -64.0, false, true],
		[12.8, -64.0, true, false],
		[-12.8, -106.0, true, true],
		[12.8, -106.0, false, false],
		[-13.5, -145.0, true, false],
		[13.5, -145.0, false, true],
		[-12.8, -186.0, true, true],
		[12.8, -186.0, false, false],
		[-12.8, -240.0, false, true],
		[12.8, -240.0, true, false],
		[-12.8, -286.0, true, true],
		[12.8, -286.0, false, false],
		[-12.8, -330.0, true, false],
		[12.8, -330.0, false, true],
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
		"mist_center_z": -195.0,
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
