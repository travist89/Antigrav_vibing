extends "res://scenes/levels/sculpted_level_base.gd"

## Map 6 (ADULT): Level 2 — Frostbite Peak (Snowy Mountain)
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous Alpine
## Glacier Massif heightfield (`build_full_mountain`, 1K snow_crisp + glacial
## granite PBR) descending into alpine cloud-mist (`MIST_BASE_Y = -32.0`)
## + grounded 3-Tier LOD alpine chalets, snow-capped pines & glacier boulders
## (`populate_entire_mountain_world` with `chasm_checker`) + distant snowy vistas.
##
## Unique Alpine Ski-Mountaineering Silhouette (116m Summit):
## - Act 1 (0 -> 26m): Clean Start Plaza + wide snowy slalom slope with 2 Avalanche
##   Snowball Chutes & 2 Frost Yeti-Pup Biters -> CP1 Alpine Basecamp (26m)
## - Act 2 (26 -> 36 -> 24 -> 52m): Narrow 7.5m knife-edge ridge swept by 2 periodic
##   Blizzard Crosswind Gust Zones + THRILLING DOWNHILL Glacier Ice-Slide (36m -> 24m)
##   into a Ski-Jump Snow Catapult launching UP across a massive glacial crevasse to 52m
##   + 2 Frost Yeti-Pup Biters + strategic ED Pill -> CP2 Glacier Landing (52m)
## - Act 3 (52 -> 86m): Forked High-Road / Low-Road Canyon (2 Alpine Ski-Lift Ziplines
##   over spiked gorge OR windy Low-Road Ice Bridge + Frost Yeti-Pup Biter) -> 14m
##   Ice-Piton Swing-Hook Wall -> CP3 Aurora Ridge (86m) + Secret High-Altitude Zipline
##   to side Ice-Crystal Peak with the Sole Rare +1 Life!
## - Act 4 (86 -> 116m): Blizzard Sweeper Ridge (Wind-Gust + Alpine Sweeper Bar +
##   Thin-Ice Domino Planks) + 2 Frost Yeti-Pup Biters + Abominable Yeti Charger ->
##   Aurora Observatory Summit & Glowing Aurora Beacon at 116m!

const ObstacleExpansionKit := preload("res://scenes/levels/obstacle_expansion_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
const ThemedLevelMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const LivingWorldSceneryKit := preload("res://scenes/levels/living_world_scenery_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")

const THEME_ID := "snowy"

const SNOW_PATH_COLOR := Color(0.84, 0.90, 0.96)
const SNOW_STRIPE_COLOR := Color(0.30, 0.78, 0.96)
const SNOW_SHOULDER_COLOR := Color(0.94, 0.97, 1.0)
const ALPINE_SLOPE_COLOR := Color(0.70, 0.80, 0.89)
const GLACIER_CLIFF_COLOR := Color(0.24, 0.31, 0.40)
const GLACIER_STRATA_COLOR := Color(0.42, 0.56, 0.70)
const AURORA_TEAL := Color(0.22, 0.96, 0.82)
const GLACIER_CYAN := Color(0.32, 0.86, 1.0)
const LANTERN_AMBER := Color(1.0, 0.72, 0.30)

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -472.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 48.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 116.0, -418.0)

var _mountain: RefCounted = null
var _chasms: Array = []
var _terrain_mat: Material = null
var _timber_mat: StandardMaterial3D = null
var _dark_timber_mat: StandardMaterial3D = null
var _steel_mat: StandardMaterial3D = null
var _glacier_ice_mat: StandardMaterial3D = null
var _aurora_glow_mat: StandardMaterial3D = null
var _lantern_glow_mat: StandardMaterial3D = null
var _snow_cap_mat: StandardMaterial3D = null
var _slate_mat: StandardMaterial3D = null
var _flag_mats: Array[StandardMaterial3D] = []


static func get_level_info() -> Dictionary:
	return {
		"id": "snowy_mountain",
		"name": "2. Frostbite Peak (Snowy Mountain)",
		"subtitle": "Alpine Ski-Mountaineering — 116m of avalanche slaloms, knife-edge blizzards, downhill glacier ice-slides & ski-lift ziplines!",
		"mascot_name": "Yeti Bro Barnaby",
		"length_m": 420,
		"height_m": 116,
	}


func _build_level() -> void:
	total_length = 420.0
	total_height = 116.0
	ground_friction = 0.80
	fall_below_path_margin = 18.0
	off_path_death_reason = "SLIPPED INTO A GLACIAL CREVASSE! FROZEN SOLID!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 520m Continuous Alpine Glacier Massif Heightfield
	_build_continuous_alpine_mountain()

	# 1. Start Plaza at (0, 0, 0) framed by alpine timber ski-lift arches & fluttering Tibetan prayer flags
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.78, 0.86, 0.94),
		"opening_sign": "FROSTBITE PEAK — 116m ALPINE SKI-MOUNTAINEERING!\nDODGE AVALANCHES, RIDE GLACIER ICE-SLIDES & ZIP THE CREVASSES!",
	}))
	_build_start_plaza_alpine_arch()

	# 2. Act 1 — Basecamp & Avalanche Snowball Slalom (y: 0 -> 26m)
	_build_act_1_avalanche_slalom()

	# 3. Act 2 — Blizzard Crosswind Knife-Edge & Downhill Glacier Ice-Slide (y: 26 -> 36 -> 24 -> 52m)
	_build_act_2_knife_edge_and_glacier_slide()

	# 4. Act 3 — Forked Ski-Lift Zipline Canyon & 14m Everest Icefall + Rare +1 Life (y: 52 -> 86m)
	_build_act_3_forked_zipline_canyon_and_icefall()

	# 5. Act 4 — Blizzard Sweeper Ridge, Thin-Ice Domino Planks & Aurora Observatory Summit (y: 86 -> 116m)
	_build_act_4_blizzard_sweeper_and_summit()

	# 6. Global Landmark: Monumental Alpine Summit Observatory & Glowing Aurora Beacon (grounded!)
	_build_summit_observatory_landmark(SUMMIT_POS)

	# 7. Living World Alpine Scenery + Foreground Ground Cover + Distant Snowy Vistas + Pit Spikes
	_build_living_alpine_world_scenery()

	# 8. Drifting Alpine Snow & Diamond-Dust Ambiance Particles
	_build_alpine_snow_ambiance()


func _init_shared_materials() -> void:
	_terrain_mat = make_terrain_shader_mat({
		"terrain_pattern": 2,
		"roughness": 0.78,
		"metallic": 0.05,
		"terrain_detail_scale": 0.56,
		"terrain_bump": 0.96,
		"terrain_accent": Color(0.84, 0.92, 0.99),
		"cliff_color": GLACIER_CLIFF_COLOR,
	})
	_timber_mat = make_mat(Color(0.42, 0.27, 0.16), 0.86, 0.04)
	_dark_timber_mat = make_mat(Color(0.26, 0.17, 0.10), 0.88, 0.04)
	_steel_mat = make_mat(Color(0.22, 0.27, 0.34), 0.38, 0.78)
	_glacier_ice_mat = make_mat(Color(0.48, 0.88, 0.98), 0.18, 0.14, Color(0.16, 0.72, 0.92), 0.55, 0.92)
	_aurora_glow_mat = make_mat(Color(0.32, 0.98, 0.84), 0.14, 0.12, AURORA_TEAL, 3.6)
	_lantern_glow_mat = make_mat(Color(1.0, 0.86, 0.54), 0.18, 0.0, LANTERN_AMBER, 3.2)
	_snow_cap_mat = make_mat(Color(0.94, 0.98, 1.0), 0.76, 0.02)
	_slate_mat = make_mat(Color(0.25, 0.31, 0.39), 0.82, 0.08)
	_flag_mats = [
		make_mat(Color(0.16, 0.46, 0.94), 0.74),
		make_mat(Color(0.96, 0.98, 1.0), 0.76),
		make_mat(Color(0.90, 0.20, 0.18), 0.74),
		make_mat(Color(0.18, 0.76, 0.40), 0.74),
		make_mat(Color(0.98, 0.82, 0.14), 0.74),
	]


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": SNOW_PATH_COLOR,
		"path_stripe_color": SNOW_STRIPE_COLOR,
		"shoulder_color": SNOW_SHOULDER_COLOR,
		"slope_color": ALPINE_SLOPE_COLOR,
		"cliff_color": GLACIER_CLIFF_COLOR,
		"strata_color": GLACIER_STRATA_COLOR,
		"guard_curb_height": 0.36,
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


func _build_start_plaza_alpine_arch() -> void:
	for sx in [-8.92, 8.92]:
		add_beveled_box(_props_root, Vector3(sx, 0.14, 0.0), Vector3(0.26, 0.28, 15.6), _timber_mat, Vector3.ZERO, 0.04)

	_spawn_prayer_flag_arch(Vector3(0.0, 0.0, -7.8), 8.6, 8.4)

	for sx in [-8.4, 8.4]:
		add_beveled_box(_props_root, Vector3(sx, 0.52, 7.6), Vector3(0.66, 1.04, 0.66), _timber_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.09, 7.6), Vector3(0.76, 0.12, 0.76), _snow_cap_mat, Vector3.ZERO, 0.03)
		add_sphere(_props_root, Vector3(sx, 1.38, 7.6), 0.22, _lantern_glow_mat)


func _spawn_prayer_flag_arch(anchor: Vector3, half_span_x: float, arch_h: float) -> void:
	var arch := Node3D.new()
	arch.name = "AlpinePrayerFlagArch"
	arch.position = anchor
	_props_root.add_child(arch)

	for side in [-1.0, 1.0]:
		var px: float = side * half_span_x
		var gy: float = _eval_mountain_y(anchor.x + px, anchor.z) - anchor.y - 0.6
		var p_bot: float = minf(-0.4, gy - 0.8)
		var p_h: float = arch_h - p_bot
		add_fluted_column(arch, Vector3(px, p_bot + p_h * 0.5, 0.0), 0.34, p_h, _timber_mat, 8)
		add_torus(arch, Vector3(px, arch_h - 0.28, 0.0), 0.42, 0.08, _steel_mat)
		add_beveled_box(arch, Vector3(px, arch_h + 0.14, 0.0), Vector3(0.92, 0.24, 0.92), _snow_cap_mat, Vector3.ZERO, 0.05)

	add_curved_arch(arch, Vector3(0.0, arch_h - 0.15, 0.0), half_span_x * 2.0, 1.45, 0.44, 0.54, _timber_mat)
	add_curved_arch(arch, Vector3(0.0, arch_h + 0.12, 0.0), half_span_x * 2.0 + 0.18, 1.48, 0.22, 0.60, _snow_cap_mat)

	var flag_count := 11
	for i in range(flag_count):
		var frac := float(i) / float(flag_count - 1)
		var fx := lerpf(-(half_span_x - 0.8), half_span_x - 0.8, frac)
		var sag := 0.45 * (1.0 - pow((frac - 0.5) * 2.0, 2.0))
		var tilt := (1.0 if i % 2 == 0 else -1.0) * 6.0
		var fmat: Material = _flag_mats[i % _flag_mats.size()]
		add_beveled_box(arch, Vector3(fx, arch_h - 0.82 - sag, 0.0), Vector3(0.76, 0.64, 0.06), fmat, Vector3(4.0, 0.0, tilt), 0.02)


# ==============================================================================
# FROST YETI-PUP BITER HELPER (ThemedLevelMonsterScript)
# ==============================================================================

func _spawn_yeti_pup_biter(idx: int, pos: Vector3, patrol_r: float = 3.8) -> Node3D:
	var monster := ThemedLevelMonsterScript.new()
	monster.name = "FrostYetiPupBiter_%d" % idx
	_hazards_root.add_child(monster)
	var vis := _create_yeti_pup_visual(idx)
	monster.setup(self, vis, pos, {
		"behavior": ThemedLevelMonsterScript.MonsterBehavior.BITER,
		"name": "Frost Yeti-Pup",
		"patrol_radius": patrol_r,
		"move_speed": 3.6,
		"detect_radius": 8.0,
		"tug_force": 26.0,
	})
	register_monster(monster)
	return monster


func _create_yeti_pup_visual(idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "FrostYetiPupVisual_%d" % idx
	var fur_white := make_mat(Color(0.92, 0.96, 1.0), 0.86, 0.02)
	var frost_blue := make_mat(Color(0.56, 0.78, 0.94), 0.76, 0.06)
	var snout_dark := make_mat(Color(0.20, 0.28, 0.38), 0.68, 0.08)
	var eye_glow := make_mat(Color(0.28, 0.96, 1.0), 0.14, 0.10, GLACIER_CYAN, 2.2)
	var horn_ice := make_mat(Color(0.45, 0.86, 0.98), 0.22, 0.18, GLACIER_CYAN, 0.5)

	# Chubby shaggy yeti-pup torso & ice-blue back tuft
	add_sphere(root, Vector3(0.0, 0.52, -0.04), 0.44, fur_white, Vector3(1.06, 0.92, 1.24))
	add_sphere(root, Vector3(0.0, 0.68, -0.18), 0.26, frost_blue, Vector3(0.95, 0.82, 1.10))
	# Big round yeti head + chompy frosty snout
	add_sphere(root, Vector3(0.0, 0.82, 0.36), 0.32, fur_white, Vector3(1.04, 0.96, 1.02))
	add_beveled_box(root, Vector3(0.0, 0.72, 0.60), Vector3(0.32, 0.20, 0.24), snout_dark, Vector3.ZERO, 0.04, "organic")
	# Glowing icy eyes + little curved glacier horns
	for sx in [-1.0, 1.0]:
		add_sphere(root, Vector3(sx * 0.13, 0.90, 0.62), 0.06, eye_glow)
		add_cylinder(root, Vector3(sx * 0.20, 1.10, 0.32), 0.02, 0.075, 0.24, horn_ice, Vector3(-12.0, 0.0, sx * -22.0))
		# Little white chomp fangs
		add_cylinder(root, Vector3(sx * 0.09, 0.62, 0.70), 0.01, 0.032, 0.10, fur_white)
	# Stubby furry yeti paws
	for lo in [
		Vector3(-0.28, 0.18, 0.26),
		Vector3(0.28, 0.18, 0.26),
		Vector3(-0.28, 0.18, -0.32),
		Vector3(0.28, 0.18, -0.32),
	]:
		add_cylinder(root, lo, 0.11, 0.13, 0.34, frost_blue)
	return root


# ==============================================================================
# CONTINUOUS 380m x 520m SMOOTHED 3D ALPINE GLACIER MASSIF HEIGHTFIELD
# ==============================================================================

func _build_continuous_alpine_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Wide snowy avalanche slalom slope climbing E -> W -> N to CP1 (y: 0 -> 26m)
		{
			"width": 13.5,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(16.0, 7.5, -28.0),
				Vector3(-8.0, 16.0, -52.0),
				Vector3(4.0, 22.5, -70.0),
				Vector3(0.0, 26.0, -80.0),
			],
		},
		# Act 2A: Narrow KNIFE-EDGE SNOWY RIDGE CREST (7.5m wide!) with steep alpine drops (y: 26 -> 36m)
		{
			"width": 7.5,
			"waypoints": [
				Vector3(0.0, 26.0, -90.0),
				Vector3(-6.0, 31.0, -108.0),
				Vector3(-12.0, 36.0, -126.0),
			],
		},
		# Act 2B: THRILLING DOWNHILL GLACIER ICE-SLIDE CHUTE (y: 36m -> 24m DOWNHILL!)
		{
			"width": 9.2,
			"waypoints": [
				Vector3(-12.0, 36.0, -136.0),
				Vector3(-12.0, 30.0, -151.0),
				Vector3(-12.0, 24.0, -166.0),
			],
		},
		# Act 3 — HIGH-ROAD approach from CP2 to Ski-Lift Zipline Tower #1 (y: 52 -> 58m)
		{
			"width": 9.0,
			"waypoints": [
				Vector3(-12.0, 52.0, -216.0),
				Vector3(-16.0, 55.0, -222.0),
				Vector3(-20.0, 58.0, -228.0),
			],
		},
		# Act 3 — LOW-ROAD WIND-SWEPT ICE BRIDGE ALTERNATIVE skirting the eastern canyon rim (y: 52 -> 72m)
		{
			"width": 7.5,
			"waypoints": [
				Vector3(-12.0, 52.0, -216.0),
				Vector3(8.0, 55.0, -228.0),
				Vector3(16.0, 61.0, -252.0),
				Vector3(14.0, 67.0, -272.0),
				Vector3(10.0, 72.0, -284.0),
			],
		},
		# Act 4A: High Knife-Edge Blizzard Sweeper Ridge from CP3 -> Sweeper Deck (y: 86 -> 96m)
		{
			"width": 8.5,
			"waypoints": [
				Vector3(10.0, 86.0, -314.0),
				Vector3(4.0, 91.5, -327.0),
				Vector3(0.0, 96.0, -339.0),
			],
		},
		# Act 4B: Final Aurora Summit Ramp from CP4 -> Aurora Observatory Summit (y: 97 -> 116m)
		{
			"width": 11.5,
			"waypoints": [
				Vector3(0.0, 97.0, -382.0),
				Vector3(0.0, 106.5, -396.0),
				Vector3(0.0, 116.0, -410.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# CP1 — Alpine Basecamp (y = 26m)
		{"pos": Vector3(0.0, 26.0, -83.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 2 Knife-Edge Summit Crest & Ice-Slide Launch Terrace (y = 36m)
		{"pos": Vector3(-12.0, 36.0, -131.0), "rx": 8.0, "rz": 6.5, "cliff_transition": 0.20},
		# Act 2 Downhill Ski-Jump Basin & Catapult Pad (y = 24m)
		{"pos": Vector3(-12.0, 24.0, -172.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# CP2 — Glacier Catapult Landing (y = 52m, generous landing zone!)
		{"pos": Vector3(-12.0, 52.0, -208.0), "rx": 12.5, "rz": 11.0, "cliff_transition": 0.22},
		# Act 3 High-Road Ski-Lift Zipline Launch Tower #1 (y = 58m)
		{"pos": Vector3(-20.0, 58.0, -230.0), "rx": 6.5, "rz": 6.0, "cliff_transition": 0.20},
		# Act 3 Mid-Canyon Glacier Spire Island between Ziplines #1 and #2 (y = 63m)
		{"pos": Vector3(-6.0, 63.0, -256.0), "rx": 7.5, "rz": 6.8, "cliff_transition": 0.20},
		# Act 3 Everest Icefall Base Staging Terrace (y = 72m — High & Low roads merge here!)
		{"pos": Vector3(10.0, 72.0, -288.0), "rx": 11.0, "rz": 8.5, "cliff_transition": 0.22},
		# CP3 — Aurora Ridge (y = 86m)
		{"pos": Vector3(10.0, 86.0, -306.0), "rx": 11.0, "rz": 9.5, "cliff_transition": 0.22},
		# Act 3 Sole Rare +1 Life Secret Ice-Crystal Peak (reached via Secret High-Altitude Zipline!)
		{"pos": Vector3(41.0, 92.0, -306.0), "rx": 6.8, "rz": 6.8, "cliff_transition": 0.20},
		# Act 4 Blizzard Sweeper Ridge Deck (y = 96m)
		{"pos": Vector3(0.0, 96.0, -344.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# CP4 — Aurora Summit Gate (y = 97m, landing deck of Thin-Ice Domino Planks)
		{"pos": Vector3(0.0, 97.0, -375.5), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Aurora Observatory Summit Plaza (y = 116m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	# 4 Carved Glacial Crevasses — each lined with jagged ice spikes & explicit abyss kill volumes!
	_chasms = [
		# Crevasse #1: Massive Ski-Jump Catapult Crevasse (between 24m basin z=-180 and 52m CP2 z=-197)
		{"center": Vector3(-12.0, 24.0, -190.0), "rx": 18.0, "rz": 11.0, "depth": 38.0},
		# Crevasse #2: Massive Glacial Zipline Gorge (beneath the 2 High-Road Alpine Ski-Lift Ziplines!)
		{"center": Vector3(-8.0, 52.0, -255.0), "rx": 14.5, "rz": 22.0, "depth": 38.0},
		# Crevasse #3: Sheer 38m Secret Drop Gorge beneath the High-Altitude +1 Life Zipline!
		{"center": Vector3(27.0, 86.0, -306.0), "rx": 6.8, "rz": 11.0, "depth": 38.0},
		# Crevasse #4: Thin-Ice Domino Planks Crevasse (between 96m Sweeper Deck z=-352 and 97m CP4 z=-367)
		{"center": Vector3(0.0, 96.0, -361.0), "rx": 15.0, "rz": 10.0, "depth": 38.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "FrostbitePeak_FullAlpineMassif",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 256,
		"mist_base_y": MIST_BASE_Y,
		"seed": 2026,
		"ridge_amp": 24.0,
		"path_blend_width": 14.0,
		"shoulder_width": 1.4,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": SNOW_PATH_COLOR,
		"shoulder_color": SNOW_SHOULDER_COLOR,
		"slope_color": ALPINE_SLOPE_COLOR,
		"cliff_color": GLACIER_CLIFF_COLOR,
		"accent_color": Color(0.56, 0.76, 0.90),
	})


# ==============================================================================
# ACT 1: BASECAMP & AVALANCHE SNOWBALL SLALOM (y: 0m -> 26m)
# ==============================================================================

func _build_act_1_avalanche_slalom() -> void:
	spawn_sign(
		_course_root,
		Vector3(6.8, _eval_mountain_y(6.8, -11.5), -11.5),
		"AVALANCHE SLALOM SLOPE!\nDODGE GIANT SNOWBALLS & FROST YETI-PUPS!",
		-24.0
	)

	# Avalanche Snowball Chute #1 rolling down the lower slalom leg
	var chute_1_pos := Vector3(16.5, _eval_mountain_y(16.5, -29.0), -29.0)
	var chute_1 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		chute_1_pos,
		Vector3(-0.62, 0.0, 0.78).normalized(),
		25.0,
		3.3,
		THEME_ID,
		{
			"name": "AvalancheSnowballChute_1",
			"roll_speed": 11.2,
			"boulder_radius": 1.25,
			"ground_fn": Callable(_mountain, "eval_y"),
			"phase": 0.4,
		}
	)
	register_moving_platform(chute_1)

	# Avalanche Snowball Chute #2 rolling down the upper slalom leg
	var chute_2_pos := Vector3(4.5, _eval_mountain_y(4.5, -71.0), -71.0)
	var chute_2 := ObstacleExpansionKit.spawn_boulder_chute(
		_hazards_root,
		chute_2_pos,
		Vector3(-0.48, 0.0, 0.88).normalized(),
		26.0,
		3.5,
		THEME_ID,
		{
			"name": "AvalancheSnowballChute_2",
			"roll_speed": 11.8,
			"boulder_radius": 1.25,
			"ground_fn": Callable(_mountain, "eval_y"),
			"phase": 1.7,
		}
	)
	register_moving_platform(chute_2)

	# 2 Frost Yeti-Pup Biters patrolling the snowy slalom terraces!
	_spawn_yeti_pup_biter(1, Vector3(10.0, _eval_mountain_y(10.0, -22.0) + 0.05, -22.0), 4.0)
	_spawn_yeti_pup_biter(2, Vector3(-6.5, _eval_mountain_y(-6.5, -51.0) + 0.05, -51.0), 4.2)

	# CP1 — Alpine Basecamp (y = 26m)
	add_checkpoint_plaza(1, "1. ALPINE BASECAMP", Vector3(0.0, 26.0, -83.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.22,
		"mascot_accent": Color(1.0, 0.46, 0.12),
		"mascot_quote": "NICE SLALOM, BRO! NEXT UP: KNIFE-EDGE BLIZZARD RIDGE & THE DOWNHILL GLACIER SLIDE!",
		"cheer_quotes": [
			"NICE SLALOM, BRO! NEXT UP: KNIFE-EDGE BLIZZARD RIDGE & THE DOWNHILL GLACIER SLIDE!",
			"HOLD RMB DURING THE ROARING BLIZZARD GUSTS SO YOU DON'T BLOW OFF THE RIDGE!",
			"SHRED THAT 36m->24m GLACIER ICE-SLIDE RIGHT INTO THE SKI-JUMP CATAPULT!",
		],
		"sign_text": "ALPINE BASECAMP — 26m\nKNIFE-EDGE BLIZZARD RIDGE AHEAD!\nHOLD RMB IN GUSTS — SPRINT IN THE CALM!",
	}))


# ==============================================================================
# ACT 2: BLIZZARD KNIFE-EDGE RIDGE & DOWNHILL GLACIER ICE-SLIDE (26->36->24->52m)
# ==============================================================================

func _build_act_2_knife_edge_and_glacier_slide() -> void:
	# Periodic Blizzard Crosswind Gust Zone #1 blowing +X across lower 7.5m knife-edge ridge
	var gust_1 := ObstacleExpansionKit.spawn_wind_gust_zone(
		_hazards_root,
		Vector3(-4.0, 32.5, -101.0),
		Vector3(13.5, 8.5, 14.0),
		Vector3(1.0, 0.0, 0.0),
		15.0,
		THEME_ID,
		{
			"name": "KnifeEdgeBlizzardGust_1",
			"calm_duration": 2.5,
			"telegraph_duration": 1.0,
			"gust_duration": 2.7,
			"phase": 0.0,
		}
	)
	register_moving_platform(gust_1)

	# Periodic Blizzard Crosswind Gust Zone #2 blowing -X across upper 7.5m knife-edge ridge
	var gust_2 := ObstacleExpansionKit.spawn_wind_gust_zone(
		_hazards_root,
		Vector3(-10.5, 37.0, -119.0),
		Vector3(13.5, 8.5, 14.0),
		Vector3(-1.0, 0.0, 0.0),
		15.5,
		THEME_ID,
		{
			"name": "KnifeEdgeBlizzardGust_2",
			"calm_duration": 2.5,
			"telegraph_duration": 1.0,
			"gust_duration": 2.7,
			"phase": 2.4,
		}
	)
	register_moving_platform(gust_2)

	# Frost Yeti-Pup Biter #3 patrolling the Knife-Edge Crest (y = 36m)
	_spawn_yeti_pup_biter(3, Vector3(-10.0, 36.05, -130.5), 3.6)

	# Strategic ED Pill on the Knife-Edge Crest before the downhill glacier slide!
	spawn_ed_pill(Vector3(-16.0, 36.18, -130.0), 1.72, 16.0)

	spawn_sign(
		_course_root,
		Vector3(-6.8, 36.0, -133.2),
		"DOWNHILL GLACIER ICE-SLIDE (36m -> 24m)!\nSHRED FAST INTO THE SKI-JUMP CATAPULT!",
		-24.0
	)

	# THRILLING DOWNHILL TRUE SLIPPERY GLACIER ICE-SLIDE (y: 36m -> 24m downhill!)
	var slide_start := Vector3(-12.0, 35.6, -137.0)
	var slide_end := Vector3(-12.0, 24.4, -165.0)
	var slide_dir := (slide_end - slide_start).normalized()
	var slide_mid := (slide_start + slide_end) * 0.5 + Vector3(0.0, -0.18, 0.0)
	var glacier_slide := ObstacleExpansionKit.spawn_ice_slide_zone(
		_course_root,
		slide_mid,
		Vector3(6.8, 0.75, 29.2),
		slide_dir,
		THEME_ID,
		{
			"name": "DownhillGlacierIceSlide",
			"glide_accel": 7.2,
			"max_slide_speed": 17.5,
		}
	)
	register_moving_platform(glacier_slide)

	# Translucent ice guard-rails framing the downhill glacier chute
	for sx in [-3.75, 3.75]:
		add_beveled_box(
			_props_root,
			slide_mid + Vector3(sx, 0.55, 0.0),
			Vector3(0.32, 0.65, 28.8),
			_glacier_ice_mat,
			Vector3(-21.8, 0.0, 0.0),
			0.05
		)

	# Ski-Jump Snow Catapult at the bottom of the slide (24m) launching UP across Crevasse #1 to 52m!
	var ski_catapult := ObstacleExpansionKit.spawn_catapult_pad(
		_course_root,
		Vector3(-12.0, 24.0, -174.0),
		Vector3(-12.0, 52.0, -206.0),
		9.0,
		THEME_ID,
		{
			"name": "SkiJumpSnowCatapult",
			"cup_radius": 2.1,
			"callout": "ALPINE SKI-JUMP LAUNCH!",
		}
	)
	register_moving_platform(ski_catapult)

	# Explicit abyss kill volume deep beneath Crevasse #1
	add_abyss_kill_box(AABB(Vector3(-32.0, -14.0, -202.0), Vector3(40.0, 20.0, 24.0)))

	# CP2 — Glacier Catapult Landing (y = 52m)
	add_checkpoint_plaza(2, "2. GLACIER CATAPULT LANDING", Vector3(-12.0, 52.0, -208.0), _terrain_cfg({
		"radius_x": 11.5,
		"radius_z": 10.0,
		"progress": 0.48,
		"mascot_accent": GLACIER_CYAN,
		"mascot_quote": "10/10 TELEMARK LANDING! PICK YOUR ROUTE: HIGH-ROAD ZIPLINES OR WINDY LOW-ROAD ICE BRIDGE!",
		"cheer_quotes": [
			"10/10 TELEMARK LANDING! PICK YOUR ROUTE: HIGH-ROAD ZIPLINES OR WINDY LOW-ROAD ICE BRIDGE!",
			"LOOK WEST FOR THE ALPINE SKI-LIFT ZIPLINES OVER THE SPIKED GORGE!",
			"OR BRAVE THE EAST LOW-ROAD ICE BRIDGE IF YOU DARE!",
		],
		"sign_text": "GLACIER LANDING — 52m\nFORKED CANYON AHEAD!\nWEST: HIGH-ROAD ZIPLINES  |  EAST: LOW-ROAD ICE BRIDGE",
	}))

	# Frost Yeti-Pup Biter #4 patrolling the CP2 crevasse rim!
	_spawn_yeti_pup_biter(4, Vector3(-17.5, 52.05, -206.0), 3.4)

	# Prayer-Flag Arch framing the Forked Canyon entrance
	_spawn_prayer_flag_arch(Vector3(-12.0, 52.0, -216.5), 7.0, 8.0)


# ==============================================================================
# ACT 3: FORKED SKI-LIFT ZIPLINE CANYON & 14m EVEREST ICEFALL (y: 52m -> 86m)
# ==============================================================================

func _build_act_3_forked_zipline_canyon_and_icefall() -> void:
	# --- HIGH-ROAD ROUTE: 2 ALPINE SKI-LIFT ZIPLINES OVER MASSIVE GLACIAL GORGE ---
	spawn_sign(
		_course_root,
		Vector3(-23.8, 58.0, -228.0),
		"HIGH-ROAD SKI-LIFT ZIPLINE!\nJUMP OR HOLD RMB TO ZIP ACROSS THE GORGE!",
		28.0
	)

	var zipline_1 := ObstacleExpansionKit.spawn_zipline_rail(
		_course_root,
		Vector3(-20.0, 58.0, -232.0),
		Vector3(-6.0, 63.0, -254.0),
		16.5,
		THEME_ID,
		{
			"name": "AlpineSkiLiftZipline_1",
			"callout": "SKI-LIFT ZIPLINE!",
		}
	)
	register_moving_platform(zipline_1)

	var zipline_2 := ObstacleExpansionKit.spawn_zipline_rail(
		_course_root,
		Vector3(-6.0, 63.0, -258.5),
		Vector3(10.0, 72.0, -283.0),
		17.5,
		THEME_ID,
		{
			"name": "AlpineSkiLiftZipline_2",
			"callout": "GLACIER EXPRESS ZIP!",
		}
	)
	register_moving_platform(zipline_2)

	# --- LOW-ROAD ROUTE: WIND-SWEPT EASTERN ICE BRIDGE + FROST YETI-PUP BITER ---
	spawn_sign(
		_course_root,
		Vector3(4.5, _eval_mountain_y(4.5, -225.5), -225.5),
		"LOW-ROAD WIND-SWEPT ICE BRIDGE!\nFIGHT CROSSWINDS & YETI-PUPS TO THE ICEFALL!",
		-26.0
	)

	var low_road_gust := ObstacleExpansionKit.spawn_wind_gust_zone(
		_hazards_root,
		Vector3(15.5, 64.0, -252.0),
		Vector3(12.0, 8.5, 16.0),
		Vector3(-1.0, 0.0, 0.0),
		14.0,
		THEME_ID,
		{
			"name": "LowRoadIceBridgeGust",
			"calm_duration": 2.6,
			"telegraph_duration": 1.0,
			"gust_duration": 2.5,
			"phase": 1.1,
		}
	)
	register_moving_platform(low_road_gust)

	# Frost Yeti-Pup Biter #5 guarding the windy Low-Road Ice Bridge!
	_spawn_yeti_pup_biter(5, Vector3(15.5, _eval_mountain_y(15.5, -254.0) + 0.05, -254.0), 3.6)

	# Explicit abyss kill volume deep beneath Crevasse #2 (Massive Glacial Zipline Gorge)
	add_abyss_kill_box(AABB(Vector3(-26.0, 12.0, -278.0), Vector3(36.0, 22.0, 48.0)))

	# Strategic Wank It pickup on the Everest Icefall Base Staging Terrace!
	spawn_wank_it(Vector3(4.0, 72.18, -287.0), 0.48, 15.0)

	# --- 14m ICE-PITON SWING-HOOK WALL (y: 72m -> 86m) ---
	spawn_sign(
		_course_root,
		Vector3(16.8, 72.0, -287.5),
		"14m EVEREST ICE-PITON WALL!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-26.0
	)

	build_sheer_cliff(
		Vector3(10.0, 72.0, -294.5),
		Vector3(10.0, 86.0, -296.5),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_EverestIcefallCliff", "seed": 2036, "lower_terrace_depth": 7.5})
	)

	# Glacial Steel & Icefall Truss Ribs flanking the 14m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(10.0 + sx, 79.2, -293.9), Vector3(1.35, 15.2, 1.55), _steel_mat)
		add_beveled_box(_props_root, Vector3(10.0 + sx, 79.2, -293.0), Vector3(0.42, 14.4, 0.30), _glacier_ice_mat)
	add_beveled_box(_props_root, Vector3(10.0, 85.8, -293.9), Vector3(14.8, 0.66, 0.90), _steel_mat)

	var icefall_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(10.0, 72.0, -294.0),
		Vector3(0.0, 0.0, 1.0),
		14.0,
		THEME_ID,
		{
			"name_prefix": "Act3IcePitonHook",
			"first_y": 2.6,
			"step_y": 3.55,
			"zigzag_x": 1.75,
			"outset": 0.50,
			"grab_radius": 2.40,
		}
	)
	for gp in icefall_hooks:
		register_grab_point(gp)
		# Bolted timber-and-steel crossbar aligned to the EXACT Y & Z of every ice-piton hook!
		add_beveled_box(_props_root, Vector3(10.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.52, 0.68), _steel_mat)
		add_beveled_box(_props_root, Vector3(gp.position.x, gp.position.y + 0.08, gp.position.z - 0.14), Vector3(0.88, 0.60, 0.36), _timber_mat)

	# CP3 — Aurora Ridge (y = 86m)
	add_checkpoint_plaza(3, "3. AURORA RIDGE", Vector3(10.0, 86.0, -306.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.72,
		"mascot_accent": AURORA_TEAL,
		"mascot_quote": "14 METERS OF SHEER ICEFALL CONQUERED! LOOK EAST FOR THE SECRET HIGH-ALTITUDE +1 LIFE ZIPLINE!",
		"cheer_quotes": [
			"14 METERS OF SHEER ICEFALL CONQUERED! LOOK EAST FOR THE SECRET HIGH-ALTITUDE +1 LIFE ZIPLINE!",
			"THE NORTHERN LIGHTS ARE HYPED FOR YOUR FINAL SUMMIT PUSH!",
			"WATCH OUT FOR THE BLIZZARD SWEEPER BAR & THIN-ICE DOMINO PLANKS AHEAD!",
		],
		"sign_text": "AURORA RIDGE — 86m\nLOOK EAST: SECRET HIGH-ALTITUDE ZIPLINE TO RARE +1 LIFE!",
	}))

	# --- SOLE RARE +1 LIFE: ICE-CRYSTAL PEAK VIA SECRET HIGH-ALTITUDE ZIPLINE ---
	var secret_zipline_out := ObstacleExpansionKit.spawn_zipline_rail(
		_course_root,
		Vector3(18.5, 86.0, -306.5),
		Vector3(38.0, 92.0, -306.5),
		16.0,
		THEME_ID,
		{
			"name": "SecretHighAltitudeZipline_Out",
			"callout": "SECRET PEAK ZIPLINE!",
		}
	)
	register_moving_platform(secret_zipline_out)

	var secret_zipline_back := ObstacleExpansionKit.spawn_zipline_rail(
		_course_root,
		Vector3(38.0, 92.0, -301.8),
		Vector3(18.5, 86.0, -301.8),
		16.0,
		THEME_ID,
		{
			"name": "SecretHighAltitudeZipline_Return",
			"callout": "RETURN ZIPLINE!",
		}
	)
	register_moving_platform(secret_zipline_back)

	# Explicit abyss kill volume deep beneath Crevasse #3 (Secret Gorge)
	add_abyss_kill_box(AABB(Vector3(19.0, 44.0, -318.0), Vector3(16.0, 18.0, 24.0)))

	# Ice-Crystal Peak crystalline spires & aurora railing
	for bz in [-310.5, -301.5]:
		add_fluted_column(_props_root, Vector3(45.2, 93.2, bz), 0.24, 2.4, _glacier_ice_mat, 8)
		add_sphere(_props_root, Vector3(45.2, 94.6, bz), 0.28, _aurora_glow_mat)
	add_beveled_box(_props_root, Vector3(45.2, 93.3, -306.0), Vector3(0.18, 0.18, 9.2), _steel_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(42.5, 92.0, -306.0),
		_player_node,
		{
			"name": "OneUp_Frostbite_IceCrystalPeak",
			"claim_reason": "ICE-CRYSTAL PEAK +1 LIFE!",
			"accent_color": AURORA_TEAL,
			"beacon_height": 36.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: BLIZZARD SWEEPER RIDGE & AURORA OBSERVATORY SUMMIT (y: 86m -> 116m)
# ==============================================================================

func _build_act_4_blizzard_sweeper_and_summit() -> void:
	# Frost Yeti-Pup Biter #6 patrolling the approach to Blizzard Sweeper Ridge
	_spawn_yeti_pup_biter(6, Vector3(4.5, _eval_mountain_y(4.5, -326.0) + 0.05, -326.0), 3.6)

	spawn_sign(
		_course_root,
		Vector3(6.2, 96.0, -338.2),
		"BLIZZARD SWEEPER RIDGE!\nJUMP THE SWEEPER BAR, BRACE THE GUST & CROSS THE DOMINO ICE!",
		-24.0
	)

	# Wind-Gust + Alpine Sweeper Bar combo on Blizzard Sweeper Ridge (y = 96m)
	var ridge_sweeper := ObstacleExpansionKit.spawn_sweeper_bar(
		_hazards_root,
		Vector3(0.0, 96.0, -344.0),
		9.0,
		1.55,
		0.85,
		THEME_ID,
		{
			"name": "AlpineBlizzardSweeperBar",
			"dual_arms": true,
			"ground_fn": Callable(_mountain, "eval_y"),
		}
	)
	register_moving_platform(ridge_sweeper)

	var ridge_gust := ObstacleExpansionKit.spawn_wind_gust_zone(
		_hazards_root,
		Vector3(0.0, 99.0, -344.0),
		Vector3(14.0, 8.0, 14.0),
		Vector3(1.0, 0.0, 0.0),
		14.5,
		THEME_ID,
		{
			"name": "SweeperRidgeBlizzardGust",
			"calm_duration": 2.8,
			"telegraph_duration": 1.0,
			"gust_duration": 2.4,
			"phase": 0.8,
		}
	)
	register_moving_platform(ridge_gust)

	# Thin-Ice Domino Planks bridging Crevasse #4 (z = -352.0 -> -369.8)
	var domino_planks := ObstacleExpansionKit.spawn_domino_walkway(
		_course_root,
		Vector3(0.0, 96.3, -352.0),
		4,
		4.2,
		4.0,
		0.0,
		THEME_ID,
		{
			"name": "ThinIceDominoPlanks",
			"max_tilt_deg": 32.0,
			"stiffness": 6.4,
			"damping": 3.4,
		}
	)
	register_moving_platform(domino_planks)

	# Explicit abyss kill volume deep beneath Crevasse #4
	add_abyss_kill_box(AABB(Vector3(-22.0, 50.0, -372.0), Vector3(44.0, 22.0, 22.0)))

	# CP4 — Aurora Summit Gate (y = 97m)
	add_checkpoint_plaza(4, "4. AURORA SUMMIT GATE", Vector3(0.0, 97.0, -375.5), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 8.5,
		"progress": 0.88,
		"mascot_accent": Color(1.0, 0.54, 0.16),
		"mascot_quote": "FINAL PUSH, LEGEND! DODGE THE ABOMINABLE YETI CHARGER & LIGHT THE AURORA BEACON!",
		"cheer_quotes": [
			"FINAL PUSH, LEGEND! DODGE THE ABOMINABLE YETI CHARGER & LIGHT THE AURORA BEACON!",
			"ONE LAST SPRINT UP THE AURORA RAMP TO 116 METERS!",
			"THE YETI COUNCIL ALREADY VOTED YOU ALPINE MVP!",
		],
		"sign_text": "AURORA SUMMIT GATE — 97m\nABOMINABLE YETI CHARGER GUARDING THE 116m SUMMIT!",
	}))

	# Frost Yeti-Pup Biter #7 patrolling the final Aurora Summit Ramp!
	_spawn_yeti_pup_biter(7, Vector3(-3.2, _eval_mountain_y(-3.2, -394.0) + 0.05, -394.0), 3.6)

	# Abominable Yeti Charger guarding the final Summit Approach!
	var yeti_charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(0.0, 116.05, -408.5),
		THEME_ID,
		{"name": "Abominable Yeti"}
	)
	register_monster(yeti_charger)

	# Illuminated alpine beacon posts flanking the final summit ramp (grounded!)
	for i in range(4):
		var u := float(i) / 3.0
		var rz := lerpf(-384.0, -408.0, u)
		for sx in [-6.8, 6.8]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 1.25, rz), Vector3(0.32, 3.0, 0.32), _steel_mat)
			add_sphere(_props_root, Vector3(sx, gy + 2.95, rz), 0.24, _aurora_glow_mat)

	# Summit Plaza (y = 116m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": AURORA_TEAL,
		"mascot_accent": Color(1.0, 0.56, 0.16),
		"summit_title": "AURORA OBSERVATORY SUMMIT",
		"summit_sign_text": "TOP OF FROSTBITE PEAK!\n116m ALPINE LEGEND!",
		"summit_mascot_quote": "WHOA BRO! YOU CONQUERED FROSTBITE PEAK & LIT THE AURORA OBSERVATORY! COCOA ON ME!",
	}))


# ==============================================================================
# GLOBAL LANDMARK: MONUMENTAL ALPINE SUMMIT OBSERVATORY & GLOWING AURORA BEACON
# ==============================================================================

func _build_summit_observatory_landmark(summit_pos: Vector3) -> void:
	var landmark := Node3D.new()
	landmark.name = "AlpineSummitObservatoryLandmark"
	landmark.position = summit_pos
	_props_root.add_child(landmark)

	# Anchored behind the summit pad at local z = -12.0 so the summit plaza stays wide open!
	var obs_z := -12.0
	var base_local_y := _eval_mountain_y(summit_pos.x, summit_pos.z + obs_z) - summit_pos.y - 4.0
	var plinth_h := maxf(6.0, 2.2 - base_local_y)

	# Deep grounded glacial-slate observatory plinth
	add_beveled_box(landmark, Vector3(0.0, base_local_y + plinth_h * 0.5, obs_z), Vector3(18.0, plinth_h, 14.0), _slate_mat, Vector3.ZERO, 0.24)
	add_beveled_box(landmark, Vector3(0.0, 2.5, obs_z), Vector3(18.6, 0.55, 14.6), _snow_cap_mat, Vector3.ZERO, 0.10)

	# Central Rotunda Tower + Ornate Geodesic Observatory Dome (visible from Start Plaza!)
	add_fluted_column(landmark, Vector3(0.0, 9.5, obs_z), 5.6, 14.0, _slate_mat, 16)
	add_torus(landmark, Vector3(0.0, 16.5, obs_z), 5.9, 0.45, _steel_mat)
	add_ornate_dome(landmark, Vector3(0.0, 16.7, obs_z), 5.7, 7.2, _glacier_ice_mat, 16)

	# Glowing Telescope Slit + Tall Aurora Beacon Spire crowning the Observatory (42m above summit!)
	add_beveled_box(landmark, Vector3(0.0, 20.6, obs_z + 4.4), Vector3(1.6, 6.2, 2.2), _steel_mat, Vector3(-22.0, 0.0, 0.0))
	add_cylinder(landmark, Vector3(0.0, 28.5, obs_z), 0.42, 0.95, 12.0, _steel_mat)
	add_torus(landmark, Vector3(0.0, 32.5, obs_z), 2.8, 0.24, _aurora_glow_mat)
	add_torus(landmark, Vector3(0.0, 35.5, obs_z), 1.9, 0.20, _aurora_glow_mat)
	add_sphere(landmark, Vector3(0.0, 37.8, obs_z), 1.35, _aurora_glow_mat)

	# Vertical translucent Aurora Light Column rising into the arctic sky
	var beam_mat := make_mat(AURORA_TEAL, 0.1, 0.0, AURORA_TEAL, 2.4, 0.28)
	add_cylinder(landmark, Vector3(0.0, 56.0, obs_z), 0.75, 1.45, 36.0, beam_mat)

	# Twin Flanking Glacier Buttress Towers (grounded into mountain surface!)
	for sx in [-10.5, 10.5]:
		var tx := summit_pos.x + float(sx)
		var tz := summit_pos.z + obs_z + 2.0
		var t_bot := _eval_mountain_y(tx, tz) - summit_pos.y - 4.0
		var t_h := maxf(8.0, 18.0 - t_bot)
		add_fluted_column(landmark, Vector3(sx, t_bot + t_h * 0.5, obs_z + 2.0), 1.85, t_h, _glacier_ice_mat, 10)
		add_torus(landmark, Vector3(sx, 18.2, obs_z + 2.0), 2.05, 0.22, _steel_mat)
		add_prism(landmark, Vector3(sx, 21.8, obs_z + 2.0), Vector3(2.8, 6.8, 2.8), _aurora_glow_mat)

	# Warm Observatory Beacon OmniLight
	var beacon_light := OmniLight3D.new()
	beacon_light.light_color = AURORA_TEAL
	beacon_light.light_energy = 2.4
	beacon_light.omni_range = 42.0
	beacon_light.position = Vector3(0.0, 24.0, obs_z + 8.0)
	landmark.add_child(beacon_light)


# ==============================================================================
# LIVING WORLD ALPINE SCENERY + FOREGROUND FOLIAGE + DISTANT VISTAS + PIT SPIKES
# ==============================================================================

func _build_living_alpine_world_scenery() -> void:
	# 1. Far Himalayan / Alpine Peak Horizon Ring framing the distant snowy vista
	var peak_ring_mat := make_terrain_shader_mat({
		"terrain_pattern": 2,
		"roughness": 0.86,
		"metallic": 0.04,
		"terrain_accent": Color(0.84, 0.92, 0.99),
		"cliff_color": GLACIER_CLIFF_COLOR,
	})
	build_mountain_ring(Vector3(0.0, 0.0, -210.0), 560.0, -36.0, 118.0, peak_ring_mat, 202)

	# 2. Blanket the ENTIRE 380m x 520m Alpine Massif with grounded 3-Tier LOD chalets,
	#    snow-capped pines, glacier boulders, wildlife & circling alpine birds!
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 2020,
			"front_max_z": 24.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 4.8,
			"building_clearance": 8.5,
			"wildlife_clearance": 5.6,
			"building_count": 36,
			"mid_building_count": 140,
			"far_building_count": 160,
			"wildlife_count": 32,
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
		foliage_rng.seed = 2029
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, _mountain, THEME_ID, foliage_rng)

		# 2b. Jagged Glacial Ice-Hazard Spikes lining EVERY ONE of the 4 carved crevasses!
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

	# 3. Iconic Distant Snowy Mountain Vista Landmarks
	LivingWorldSceneryKit.spawn_distant_vista_landmarks(
		_props_root,
		THEME_ID,
		{
			"mist_y": MIST_BASE_Y,
			"center_z": -210.0,
		}
	)

	# 4. Warm Illuminated Alpine Expedition Lantern Posts framing Checkpoints 1-4 (grounded!)
	var lantern_spots: Array[Array] = [
		[-8.4, -6.5, true],
		[8.4, 5.5, false],
		[-8.2, -80.0, true],
		[8.2, -86.0, false],
		[-18.0, -129.0, false],
		[-19.5, -170.0, true],
		[-21.5, -205.0, true],
		[-2.5, -211.0, false],
		[18.0, -286.0, false],
		[2.2, -303.0, true],
		[18.2, -309.5, false],
		[-8.5, -372.5, true],
		[8.5, -378.5, false],
	]
	for ls in lantern_spots:
		var lx := float(ls[0])
		var lz := float(ls[1])
		var ly := _eval_mountain_y(lx, lz)
		_spawn_alpine_lantern_post(Vector3(lx, ly - 0.12, lz), bool(ls[2]))


func _spawn_alpine_lantern_post(pos: Vector3, with_light: bool) -> void:
	var post := Node3D.new()
	post.name = "AlpineLanternPost"
	post.position = pos
	_props_root.add_child(post)

	add_beveled_box(post, Vector3(0.0, 0.35, 0.0), Vector3(0.62, 0.70, 0.62), _slate_mat)
	add_fluted_column(post, Vector3(0.0, 2.75, 0.0), 0.13, 4.2, _timber_mat, 8)
	add_beveled_box(post, Vector3(0.0, 4.90, 0.0), Vector3(0.56, 0.16, 0.56), _steel_mat)
	add_sphere(post, Vector3(0.0, 5.26, 0.0), 0.32, _lantern_glow_mat)
	add_prism(post, Vector3(0.0, 5.72, 0.0), Vector3(0.76, 0.42, 0.76), _snow_cap_mat)

	if with_light:
		var omni := OmniLight3D.new()
		omni.light_color = LANTERN_AMBER
		omni.light_energy = 0.85
		omni.omni_range = 13.0
		omni.position = Vector3(0.0, 5.2, 0.0)
		post.add_child(omni)


# ==============================================================================
# DRIFTING ALPINE SNOW & DIAMOND-DUST AMBIANCE PARTICLES
# ==============================================================================

func _build_alpine_snow_ambiance() -> void:
	if _ambiance_root == null:
		return
	if _ambiance_root.has_method("add_follow_particles"):
		_ambiance_root.add_follow_particles({
			"name": "AlpineSnowDrift",
			"amount": 280,
			"lifetime": 4.4,
			"box_extents": Vector3(26.0, 14.0, 30.0),
			"offset": Vector3(-5.0, 9.0, -8.0),
			"direction": Vector3(0.78, -0.54, 0.28),
			"spread": 28.0,
			"velocity_min": 3.6,
			"velocity_max": 6.8,
			"gravity": Vector3(1.2, -1.6, 0.4),
			"scale_min": 0.55,
			"scale_max": 1.35,
			"shape": "flake",
			"mesh_size": Vector3(0.14, 0.04, 0.14),
			"color_start": Color(0.84, 0.92, 1.0, 0.0),
			"color_mid": Color(0.90, 0.96, 1.0, 0.82),
			"color_end": Color(0.68, 0.84, 0.96, 0.0),
			"additive": false,
			"emissive_boost": 1.0,
			"turbulence": 1.9,
			"turbulence_scale": 2.6,
		})
		_ambiance_root.add_follow_particles({
			"name": "AlpineDiamondDust",
			"amount": 130,
			"lifetime": 3.8,
			"box_extents": Vector3(22.0, 12.0, 26.0),
			"offset": Vector3(0.0, 5.5, -6.0),
			"direction": Vector3(0.45, -0.15, 0.15),
			"spread": 42.0,
			"velocity_min": 1.0,
			"velocity_max": 2.8,
			"gravity": Vector3(0.3, -0.22, 0.0),
			"scale_min": 0.45,
			"scale_max": 1.05,
			"shape": "sphere",
			"radius": 0.06,
			"color_start": Color(0.32, 0.90, 0.98, 0.0),
			"color_mid": Color(0.72, 0.98, 1.0, 0.90),
			"color_end": Color(0.20, 0.80, 0.96, 0.0),
			"additive": true,
			"emissive_boost": 1.45,
			"turbulence": 1.0,
			"turbulence_scale": 3.8,
		})
	if _ambiance_root.has_method("add_player_rim_light"):
		_ambiance_root.add_player_rim_light(Color(0.68, 0.90, 1.0), 2.0, 15.0, Vector3(2.4, 3.8, 2.8))


# ==============================================================================
# CRISP ALPINE EVEREST RIDGE & AURORA PEAKS ATMOSPHERE
# ==============================================================================

func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_02_snowy_mountain",
		"sky_energy": 0.92,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.30,
		"cloud_drift_speed": 0.0040,
		"cloud_lit_color": Color(0.92, 0.97, 1.0),
		"cloud_shadow_color": Color(0.42, 0.56, 0.72),
		"cloud_silver_lining": 1.10,
		"sun_azimuth_deg": 24.0,
		"sun_elevation_deg": 26.0,
		"sun_disc_color": Color(0.92, 0.97, 1.0),
		"sun_disc_intensity": 1.90,
		"mie_intensity": 0.15,
		"horizon_haze_color": Color(0.56, 0.74, 0.90),
		"horizon_haze_strength": 0.22,
		"ground_mist_color": Color(0.72, 0.85, 0.96),
		"mist_upper_y": -28.0,
		"mist_lower_y": -38.0,
		"mist_center_z": -210.0,
		"sky_top": Color(0.10, 0.28, 0.56),
		"sky_horizon": Color(0.54, 0.74, 0.92),
		"ground_bottom": Color(0.08, 0.18, 0.32),
		"ground_horizon": Color(0.46, 0.66, 0.84),
		"ambient_sky_contrib": 0.68,
		"ambient_color": Color(0.46, 0.62, 0.82),
		"ambient_energy": 0.54,
		"tonemap_exposure": 0.94,
		"tonemap_white": 6.2,
		"ssao_enabled": true,
		"ssao_intensity": 1.75,
		"ssao_radius": 1.30,
		"fog_enabled": true,
		"fog_color": Color(0.58, 0.76, 0.92),
		"fog_light_energy": 0.96,
		"fog_density": 0.0009,
		"fog_depth_begin": 130.0,
		"fog_depth_end": 860.0,
		"fog_aerial": 0.32,
		"sun_color": Color(0.90, 0.96, 1.0),
		"sun_energy": 1.24,
		"sun_shadow_blur": 1.20,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-28.0, 24.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.48,
		"glow_strength": 0.78,
		"glow_bloom": 0.18,
		"glow_hdr_threshold": 1.10,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.98,
		"adjustment_contrast": 1.10,
		"adjustment_saturation": 1.14,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "snowy", world_env, sun)
