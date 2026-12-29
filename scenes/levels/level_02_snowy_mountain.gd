extends "res://scenes/levels/sculpted_level_base.gd"

## Map 6 (ADULT): Level 2 — Frostbite Peak (Snowy Mountain)
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous Alpine
## Glacier Massif heightfield (`build_full_mountain`, 1K snow_crisp + glacial
## granite PBR) descending into alpine cloud-mist (`MIST_BASE_Y = -32.0`)
## + grounded 3-Tier LOD alpine chalets, snow-capped pines & glacier boulders
## (`populate_entire_mountain_world` with `chasm_checker`) + distant snowy vistas.
## Features 4 Acts, 4 Checkpoints, 5 carved glacial crevasses lined with ice
## spikes, 10m Ice-Piton Hook Wall, 14m Open-Sky Alpine Gondola Lift, Narrow
## Railed Blizzard Headwind Bridge + auto-grounded Snowplow Wall Pistons,
## Glacial Carousel Chasm, Spinning Frosted Pine-Log Roller Pit, 16m Everest
## Icefall Hook Wall, 1 rare +1 Life via 3-hook aerial swing over a 36m drop,
## Narrow Railed Ski-Jump Boost Runway, 4-Block Thin-Ice Phase-Bridge, and a
## monumental Alpine Summit Observatory & Glowing Aurora Beacon at 118m!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const AdvancedEnemyKit := preload("res://scenes/levels/advanced_enemy_kit.gd")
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
const SUMMIT_POS := Vector3(0.0, 118.0, -396.0)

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
		"subtitle": "Crisp Alpine Everest Ridge & Aurora Peaks — 118m of ice-piton swing walls, gondolas & glacial crevasses!",
		"mascot_name": "Yeti Bro Barnaby",
		"length_m": 400,
		"height_m": 118,
	}


func _build_level() -> void:
	total_length = 400.0
	total_height = 118.0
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
		"opening_sign": "FROSTBITE PEAK — 118m ALPINE CLIMB!\nADULT 3RD LEG: RMB GRAB PITONS, WASD SWING, SPACE LAUNCH!",
	}))
	_build_start_plaza_alpine_arch()

	# 2. Act 1 — Basecamp & 10m Ice-Piton Wall -> CP1: Alpine Basecamp (y = 24m)
	_build_act_1_basecamp_and_ice_piton_wall()

	# 3. Act 2 — 14m Open-Sky Gondola Lift & Blizzard Headwind Bridge -> CP2: Yeti Lodge Terrace (y = 54m)
	_build_act_2_gondola_and_headwind_bridge()

	# 4. Act 3 — Crevasse Carousel, Pine-Log Roller Pit & 16m Everest Icefall + Rare +1 Life -> CP3: Aurora Ridge (y = 88m)
	_build_act_3_carousel_roller_and_icefall()

	# 5. Act 4 — Ski-Jump Speed Boost, 4-Block Thin-Ice Phase Bridge -> Summit Plaza (y = 118m)
	_build_act_4_ski_jump_and_summit()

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
	# Clean snow-timber edging along outer E/W borders of StartPlazaDeck (zero Z-fighting)
	for sx in [-8.92, 8.92]:
		add_beveled_box(_props_root, Vector3(sx, 0.14, 0.0), Vector3(0.26, 0.28, 15.6), _timber_mat, Vector3.ZERO, 0.04)

	# Alpine timber ski-lift gateway arch framing the north exit of Start Plaza (z = -7.8)
	_spawn_prayer_flag_arch(Vector3(0.0, 0.0, -7.8), 8.6, 8.4)

	# Cozy south overlook timber bollards with warm expedition lanterns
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

	# Curved timber ski-lift lintel + snow cap safely high overhead (clearance >= 7.8m)
	add_curved_arch(arch, Vector3(0.0, arch_h - 0.15, 0.0), half_span_x * 2.0, 1.45, 0.44, 0.54, _timber_mat)
	add_curved_arch(arch, Vector3(0.0, arch_h + 0.12, 0.0), half_span_x * 2.0 + 0.18, 1.48, 0.22, 0.60, _snow_cap_mat)

	# Fluttering Tibetan prayer flags strung beneath the arch (catenary stays >= 7.1m)
	var flag_count := 11
	for i in range(flag_count):
		var frac := float(i) / float(flag_count - 1)
		var fx := lerpf(-(half_span_x - 0.8), half_span_x - 0.8, frac)
		var sag := 0.45 * (1.0 - pow((frac - 0.5) * 2.0, 2.0))
		var tilt := (1.0 if i % 2 == 0 else -1.0) * 6.0
		var fmat: Material = _flag_mats[i % _flag_mats.size()]
		add_beveled_box(arch, Vector3(fx, arch_h - 0.82 - sag, 0.0), Vector3(0.76, 0.64, 0.06), fmat, Vector3(4.0, 0.0, tilt), 0.02)


# ==============================================================================
# CONTINUOUS 380m x 520m SMOOTHED 3D ALPINE GLACIER MASSIF HEIGHTFIELD
# ==============================================================================

func _build_continuous_alpine_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Winding alpine snow trail climbing east then north to 10m Ice-Piton Wall base
		{
			"width": 12.0,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(12.0, 3.8, -22.0),
				Vector3(27.0, 8.2, -36.0),
				Vector3(25.0, 11.8, -50.0),
				Vector3(16.0, 14.0, -58.0),
			],
		},
		# Act 2A: Snow switchback curving west from CP1 to Gondola Waiting Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(16.0, 24.0, -79.0),
				Vector3(4.0, 26.2, -88.0),
				Vector3(-8.0, 28.0, -94.0),
			],
		},
		# Act 2B: Steep uphill trail from Yeti Battle Plaza -> CP2 Yeti Lodge Terrace
		# (Player MUST cross the Narrow Railed Headwind Ski-Slope Conveyor Bridge over Crevasse #1!)
		{
			"width": 10.8,
			"waypoints": [
				Vector3(-11.0, 43.2, -136.5),
				Vector3(-14.0, 48.6, -148.0),
				Vector3(-14.0, 54.0, -158.0),
			],
		},
		# Act 3A: Snow ridge curving east from Carousel Landing -> Pine-Log Roller Launch Terrace
		{
			"width": 11.5,
			"waypoints": [
				Vector3(-14.0, 57.0, -195.0),
				Vector3(-6.0, 59.5, -201.0),
				Vector3(2.0, 62.0, -206.0),
			],
		},
		# Act 3B: Glacier climb from Roller Landing -> 16m Everest Icefall Base Terrace
		{
			"width": 12.0,
			"waypoints": [
				Vector3(2.0, 62.0, -234.0),
				Vector3(8.0, 67.0, -241.0),
				Vector3(12.0, 72.0, -248.0),
			],
		},
		# Act 4A: High aurora ridge road from CP3 -> CP4 Ski-Jump Launch Plaza
		{
			"width": 12.2,
			"waypoints": [
				Vector3(12.0, 88.0, -271.0),
				Vector3(5.0, 92.0, -283.0),
				Vector3(0.0, 96.0, -296.0),
			],
		},
		# Act 4B: Climb from Ski-Jump Landing Deck -> Thin-Ice Phase-Block Staging Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(0.0, 95.5, -335.0),
				Vector3(0.0, 98.8, -342.0),
				Vector3(0.0, 102.0, -349.0),
			],
		},
		# Act 4C: Final Summit Ramp from Phase-Block Landing -> Summit Observatory Plaza (118m!)
		{
			"width": 12.6,
			"waypoints": [
				Vector3(0.0, 107.0, -378.0),
				Vector3(0.0, 112.5, -384.5),
				Vector3(0.0, 118.0, -390.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 Ice-Piton Wall Base Catch Terrace (y = 14m)
		{"pos": Vector3(16.0, 14.0, -58.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# CP1 — Alpine Basecamp (y = 24m)
		{"pos": Vector3(16.0, 24.0, -73.0), "rx": 10.5, "rz": 9.2, "cliff_transition": 0.22},
		# Act 2 Gondola Waiting Deck (y = 28m)
		{"pos": Vector3(-8.0, 28.0, -94.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Act 2 Gondola Top Deck (y = 42m, launch ledge for Headwind Ski-Slope Bridge)
		{"pos": Vector3(-8.0, 42.0, -107.0), "rx": 9.2, "rz": 6.0, "cliff_transition": 0.22},
		# Act 2 Yeti Battle Plaza (y = 42.8m, landing ledge of Headwind Bridge)
		{"pos": Vector3(-10.0, 42.8, -133.2), "rx": 10.5, "rz": 6.4, "cliff_transition": 0.22},
		# CP2 — Yeti Lodge Terrace (y = 54m)
		{"pos": Vector3(-14.0, 54.0, -162.0), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Act 3 Carousel Landing Terrace (y = 57m)
		{"pos": Vector3(-14.0, 57.0, -190.5), "rx": 8.8, "rz": 6.8, "cliff_transition": 0.22},
		# Act 3 Pine-Log Roller Launch Terrace (y = 62m)
		{"pos": Vector3(2.0, 62.0, -208.0), "rx": 8.5, "rz": 5.5, "cliff_transition": 0.22},
		# Act 3 Pine-Log Roller Landing Terrace (y = 62m)
		{"pos": Vector3(2.0, 62.0, -231.5), "rx": 9.0, "rz": 5.8, "cliff_transition": 0.22},
		# Act 3 Everest Icefall Base Staging Terrace (y = 72m)
		{"pos": Vector3(12.0, 72.0, -248.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# CP3 — Aurora Ridge (y = 88m)
		{"pos": Vector3(12.0, 88.0, -264.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 3 Sole Rare +1 Life Secret Ice-Crystal Observatory Balcony (reached ONLY via 3-hook aerial swing!)
		{"pos": Vector3(38.5, 96.5, -263.0), "rx": 5.6, "rz": 5.4, "cliff_transition": 0.20},
		# CP4 — Ski-Jump Launch Plaza (y = 96m)
		{"pos": Vector3(0.0, 96.0, -300.0), "rx": 11.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 4 Ski-Jump Landing Deck (y = 95.5m)
		{"pos": Vector3(0.0, 95.5, -331.0), "rx": 8.5, "rz": 5.2, "cliff_transition": 0.22},
		# Act 4 Thin-Ice Phase-Block Staging Deck (y = 102m)
		{"pos": Vector3(0.0, 102.0, -349.0), "rx": 8.5, "rz": 5.5, "cliff_transition": 0.22},
		# Act 4 Thin-Ice Phase-Block Landing Deck (y = 107m)
		{"pos": Vector3(0.0, 107.0, -374.0), "rx": 8.8, "rz": 5.2, "cliff_transition": 0.22},
		# Frostbite Peak Summit Plaza (y = 118m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	# 5 Carved Glacial Crevasses — each lined with snowy ice spikes & explicit abyss kill volumes!
	_chasms = [
		# Crevasse #1: Blizzard Headwind Bridge Crevasse (between Gondola Top z=-113 and Battle Plaza z=-126.8)
		{"center": Vector3(-8.0, 42.0, -120.5), "rx": 14.5, "rz": 6.5, "depth": 36.0},
		# Crevasse #2: Glacial Carousel Chasm (between CP2 z=-170.5 and Carousel Landing z=-183.7)
		{"center": Vector3(-14.0, 55.0, -177.5), "rx": 18.0, "rz": 7.2, "depth": 38.0},
		# Crevasse #3: Spinning Frosted Pine-Log Roller Pit (between z=-213.5 and z=-225.7)
		{"center": Vector3(2.0, 62.0, -220.0), "rx": 15.0, "rz": 6.5, "depth": 36.0},
		# Crevasse #4: Sheer 36m Drop Gorge beneath the optional 3-Hook Aerial Swing off Aurora Ridge!
		{"center": Vector3(28.0, 88.0, -263.0), "rx": 4.8, "rz": 9.5, "depth": 36.0},
		# Crevasse #5: Ski-Jump Speed Boost Chasm (under & ahead of the Tailwind Ski-Jump Boost Runway!)
		{"center": Vector3(0.0, 96.0, -317.5), "rx": 16.5, "rz": 8.6, "depth": 40.0},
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
		"path_blend_width": 15.0,
		"shoulder_width": 1.6,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": SNOW_PATH_COLOR,
		"shoulder_color": SNOW_SHOULDER_COLOR,
		"slope_color": ALPINE_SLOPE_COLOR,
		"cliff_color": GLACIER_CLIFF_COLOR,
		"accent_color": Color(0.56, 0.76, 0.90),
	})


# ==============================================================================
# ACT 1: BASECAMP & 10m ICE-PITON SWING-HOOK WALL (y = 0m -> 24m)
# ==============================================================================

func _build_act_1_basecamp_and_ice_piton_wall() -> void:
	# Original Alpine NPC — Snowball Lobber perched on the sunlit snow bend!
	var lobber_pos := Vector3(25.0, _eval_mountain_y(25.0, -39.0) + 0.05, -39.0)
	var snowball_lobber := AdvancedEnemyKit.spawn_lobber(
		_hazards_root,
		self,
		lobber_pos,
		THEME_ID,
		{"name": "Snowball Lobber"}
	)
	register_monster(snowball_lobber)

	# Original Alpine NPC — Ski-Patrol Pusher guarding the upper Basecamp approach!
	var pusher_pos := Vector3(21.5, _eval_mountain_y(21.5, -52.5) + 0.05, -52.5)
	var ski_pusher := AdvancedEnemyKit.spawn_pusher(
		_hazards_root,
		self,
		pusher_pos,
		Vector3(-0.6, 0.0, 0.8).normalized(),
		THEME_ID,
		{"name": "Ski-Patrol Pusher"}
	)
	register_monster(ski_pusher)

	spawn_sign(
		_course_root,
		Vector3(22.6, 14.0, -56.2),
		"10m GLACIER ICE-PITON WALL!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-28.0
	)

	# 10m Sheer Glacier Ice-Piton Cliff cleanly embedded into the hillside (y = 14m -> 24m)
	build_sheer_cliff(
		Vector3(16.0, 14.0, -63.0),
		Vector3(16.0, 24.0, -65.0),
		14.0,
		9.0,
		_terrain_mat,
		_terrain_cfg({"name": "Act1_IcePitonCliff", "seed": 2028, "lower_terrace_depth": 7.0})
	)

	# Alpine timber-and-steel vertical cliff framing posts
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(16.0 + sx, 19.0, -62.9), Vector3(1.15, 10.8, 1.35), _timber_mat)
		add_beveled_box(_props_root, Vector3(16.0 + sx, 24.45, -62.9), Vector3(1.32, 0.24, 1.48), _snow_cap_mat)

	var intro_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(16.0, 14.0, -62.6),
		Vector3(0.0, 0.0, 1.0),
		10.0,
		THEME_ID,
		{
			"name_prefix": "Act1IcePitonHook",
			"first_y": 2.6,
			"step_y": 3.4,
			"zigzag_x": 1.65,
			"outset": 0.48,
			"grab_radius": 2.45,
		}
	)
	for gp in intro_hooks:
		register_grab_point(gp)
		# Bolted timber-and-steel horizontal crossbar aligned to the EXACT Y & Z of every piton hook!
		add_beveled_box(_props_root, Vector3(16.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(13.8, 0.46, 0.56), _timber_mat)
		add_beveled_box(_props_root, Vector3(gp.position.x, gp.position.y + 0.08, gp.position.z - 0.16), Vector3(0.86, 0.54, 0.34), _steel_mat)

	# CP1 — Alpine Basecamp (y = 24m)
	add_checkpoint_plaza(1, "1. ALPINE BASECAMP", Vector3(16.0, 24.0, -73.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 9.0,
		"progress": 0.20,
		"mascot_accent": Color(1.0, 0.46, 0.12),
		"mascot_quote": "YO BRO! YOU SWUNG UP THAT ICE-PITON WALL LIKE AN EVEREST PRO!",
		"cheer_quotes": [
			"YO BRO! YOU SWUNG UP THAT ICE-PITON WALL LIKE AN EVEREST PRO!",
			"GRAB SOME HOT COCOA — THE GONDOLA SKI-LIFT IS JUST WEST!",
			"WHO NEEDS CRAMPONS WHEN YOU HAVE A THIRD-LEG ICE AXE?",
		],
		"sign_text": "ALPINE BASECAMP — 24m\nGONDOLA SKI-LIFT CLIFF AHEAD!",
	}))


# ==============================================================================
# ACT 2: 14m OPEN-SKY GONDOLA LIFT & BLIZZARD HEADWIND BRIDGE (y = 24m -> 54m)
# ==============================================================================

func _build_act_2_gondola_and_headwind_bridge() -> void:
	# 14m Sheer Glacial Cliff cleanly embedded into the hillside (y = 28m -> 42m)
	build_sheer_cliff(
		Vector3(-8.0, 28.0, -99.5),
		Vector3(-8.0, 42.0, -101.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act2_GondolaCliff", "seed": 2030, "lower_terrace_depth": 7.5})
	)

	# Flush upper step-off lip at y = 42.0 (front edge at z = -99.5 -> exact 0.6m from gondola deck!)
	add_box(_course_root, Vector3(-8.0, 41.75, -100.3), Vector3(8.2, 0.5, 1.6), _steel_mat, Vector3.ZERO, true)

	# Side Steel Gondola Guide Rails ONLY — ZERO top bar above the lift (100% open sky!)
	for sx in [-3.4, 3.4]:
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 35.0, -99.0), Vector3(0.46, 14.6, 0.46), _steel_mat)
		add_beveled_box(_props_root, Vector3(-8.0 + sx, 35.0, -96.4), Vector3(0.18, 14.2, 0.18), _timber_mat)

	# 14m Open-Sky Alpine Gondola Platform Lift
	var lower_y := 28.0
	var upper_y := 42.0
	var lift_size := Vector3(5.6, 0.55, 5.0)
	var lift_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, lift_size)
	lift_vis.position.y = lift_size.y * 0.5
	var lift_origin_y := lower_y + lift_size.y * 0.5 + 0.04
	var lift_travel_h := (upper_y - lower_y) - lift_size.y
	var gondola_lift := MovingPlatformKit.spawn_elevator(
		_course_root,
		Vector3(-8.0, lift_origin_y, -96.4),
		lift_travel_h,
		lift_size,
		lift_vis,
		{
			"name": "AlpineGondolaSkiLift",
			"speed": 3.1,
			"pause_sec": 1.35,
			"phase": 0.0,
		}
	)
	register_moving_platform(gondola_lift)

	spawn_sign(
		_course_root,
		Vector3(-14.2, 28.0, -94.2),
		"OPEN-SKY GONDOLA SKI-LIFT!\nRIDE THE PLATFORM 14m UP THE GLACIER!",
		24.0
	)

	# --- NARROW RAILED BLIZZARD HEADWIND SKI-SLOPE CONVEYOR BRIDGE OVER CREVASSE #1 ---
	var headwind_bridge := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-8.0, 41.92, -120.5),
		Vector3(4.6, 0.55, 14.4),
		Vector3(0.0, 0.0, 1.0),
		4.8,
		THEME_ID,
		{
			"name": "BlizzardHeadwindBridge",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(headwind_bridge)

	spawn_sign(
		_course_root,
		Vector3(-3.0, 42.0, -111.8),
		"BLIZZARD HEADWIND BRIDGE!\nFIGHT UPSTREAM & DODGE THE SNOWPLOW PISTON!",
		-22.0
	)

	# Explicit abyss kill volume deep beneath Crevasse #1
	add_abyss_kill_box(AABB(Vector3(-24.0, 6.0, -130.0), Vector3(32.0, 18.0, 19.0)))

	# Auto-grounded Snowplow Wall Piston #1 mounted beside the Headwind Bridge
	var p1_pos := Vector3(-4.4, 43.55, -120.5)
	var piston_1 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		p1_pos,
		Vector3(-1.0, 0.0, 0.0),
		3.4,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "SnowplowWallPiston_1",
			"phase": 0.0,
			"recess_duration": 1.65,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_1)

	# Abominable Yeti Charger patrolling the Battle Plaza after the Headwind Bridge!
	var yeti_charger := AdvancedEnemyKit.spawn_charger(
		_hazards_root,
		self,
		Vector3(-10.5, 42.85, -133.2),
		THEME_ID,
		{"name": "Abominable Yeti"}
	)
	register_monster(yeti_charger)

	# Strategic ED Pill on the Yeti Battle Plaza!
	var ed_y := _eval_mountain_y(-15.5, -131.5)
	spawn_ed_pill(Vector3(-15.5, ed_y + 0.18, -131.5), 1.72, 16.0)

	# Auto-grounded Snowplow Wall Piston #2 guarding the steep snow switchback to CP2
	var p2_pos := Vector3(-8.4, 49.4, -148.0)
	var piston_2 := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		p2_pos,
		Vector3(-1.0, 0.0, 0.0),
		3.5,
		Vector3(2.1, 2.1, 0.85),
		THEME_ID,
		{
			"name": "SnowplowWallPiston_2",
			"phase": 1.45,
			"recess_duration": 1.55,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(piston_2)

	# CP2 — Yeti Lodge Terrace (y = 54m)
	add_checkpoint_plaza(2, "2. YETI LODGE TERRACE", Vector3(-14.0, 54.0, -162.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.45,
		"mascot_accent": GLACIER_CYAN,
		"mascot_quote": "RADICAL CLIMB, DUDE! RIDE THE GLACIAL CAROUSEL OVER THE CREVASSE!",
		"cheer_quotes": [
			"RADICAL CLIMB, DUDE! RIDE THE GLACIAL CAROUSEL OVER THE CREVASSE!",
			"NOT EVEN THE ABOMINABLE YETI COULD STOP YOUR THIRD LEG!",
			"WATCH OUT FOR THE SPINNING FROSTED PINE-LOG ROLLER BEYOND!",
		],
		"sign_text": "YETI LODGE TERRACE — 54m\nGLACIAL CAROUSEL CHASM AHEAD!",
	}))

	# Alpine Prayer-Flag Arch framing the exit toward the Glacial Carousel Chasm
	_spawn_prayer_flag_arch(Vector3(-14.0, 54.0, -169.5), 6.2, 7.8)


# ==============================================================================
# ACT 3: CREVASSE CAROUSEL, PINE-LOG ROLLER & 16m EVEREST ICEFALL (y = 54m -> 88m)
# ==============================================================================

func _build_act_3_carousel_roller_and_icefall() -> void:
	# --- Carved Crevasse #2: Glacial Carousel Chasm (z = -170.5 -> -184.5) ---
	var carousel_deck_size := Vector3(4.8, 0.55, 4.8)
	var carousel := MovingPlatformKit.spawn_orbiter(
		_course_root,
		Vector3(-14.0, 55.4, -177.5),
		5.4,
		4,
		carousel_deck_size,
		func() -> Node3D:
			return PlatformThemeFactory.make_deck_visual(THEME_ID, carousel_deck_size),
		{
			"name": "GlacialCarouselOrbiter",
			"vertical_wheel": false,
			"speed": 0.56,
			"phase": 0.0,
		}
	)
	register_moving_platform(carousel)

	# Grounded glacier-crystal pylon hub anchored deep into Crevasse #2 floor!
	var hub_floor_y := _eval_mountain_y(-14.0, -177.5) - 3.0
	var hub_h := maxf(18.0, 55.4 - hub_floor_y)
	add_fluted_column(_props_root, Vector3(-14.0, hub_floor_y + hub_h * 0.5, -177.5), 1.15, hub_h, _glacier_ice_mat, 10)
	add_torus(_props_root, Vector3(-14.0, 55.2, -177.5), 1.48, 0.22, _steel_mat)
	add_sphere(_props_root, Vector3(-14.0, 56.8, -177.5), 0.56, _aurora_glow_mat)

	# Explicit abyss kill volume deep beneath Crevasse #2
	add_abyss_kill_box(AABB(Vector3(-34.0, 12.0, -188.0), Vector3(40.0, 20.0, 20.0)))

	# --- Carved Crevasse #3: Spinning Frosted Pine-Log Roller Pit (z = -213.5 -> -226.5) ---
	spawn_sign(
		_course_root,
		Vector3(7.6, 62.0, -211.2),
		"FROSTED PINE-LOG ROLLER PIT!\nBALANCE ACROSS THE SPINNING LOG & WATCH THE SNOW OWL!",
		-24.0
	)

	var roller_r := 1.65
	var roller_len := 14.0
	var roller_vis := PlatformThemeFactory.make_roller_visual(THEME_ID, roller_r, roller_len, true)
	var pine_roller := MovingPlatformKit.spawn_roller(
		_course_root,
		Vector3(2.0, 62.10 - roller_r, -220.0),
		roller_r,
		roller_len,
		roller_vis,
		{
			"name": "FrostedPineLogRoller",
			"along_z": true,
			"spin_speed": 1.35,
			"friction": 0.86,
			"push_strength": 0.85,
		}
	)
	register_moving_platform(pine_roller)

	# Timber axle cradles at both ends of the spinning pine-log roller (grounded into lip)
	for rz in [-212.9, -227.1]:
		var cradle_y := _eval_mountain_y(2.0, rz)
		add_beveled_box(_props_root, Vector3(2.0, cradle_y - 1.2, rz), Vector3(3.8, 2.4, 0.75), _dark_timber_mat)

	# Explicit abyss kill volume deep beneath Crevasse #3
	add_abyss_kill_box(AABB(Vector3(-16.0, 20.0, -229.0), Vector3(36.0, 18.0, 18.0)))

	# Original Alpine NPC — Snow Owl Swooper circling above the Roller Pit!
	var snow_owl := AdvancedEnemyKit.spawn_swooper(
		_hazards_root,
		self,
		Vector3(2.0, 69.5, -220.0),
		THEME_ID,
		{"name": "Snow Owl"}
	)
	register_monster(snow_owl)

	# Strategic Wank It pickup along the glacier climb before the 16m Everest Icefall!
	var wank_y := _eval_mountain_y(7.5, -240.5)
	spawn_wank_it(Vector3(7.5, wank_y + 0.18, -240.5), 0.48, 15.0)

	spawn_sign(
		_course_root,
		Vector3(18.4, 72.0, -246.2),
		"16m EVEREST ICEFALL WALL!\nCHAIN THE ICE-PITONS ALL THE WAY TO AURORA RIDGE!",
		-26.0
	)

	# 16m Sheer Everest Icefall Cliff cleanly embedded into the hillside (y = 72m -> 88m)
	build_sheer_cliff(
		Vector3(12.0, 72.0, -254.0),
		Vector3(12.0, 88.0, -256.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_EverestIcefallCliff", "seed": 2036, "lower_terrace_depth": 7.5})
	)

	# Glacial Steel & Icefall Truss Ribs flanking the 16m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(12.0 + sx, 80.4, -253.4), Vector3(1.4, 17.2, 1.65), _steel_mat)
		add_beveled_box(_props_root, Vector3(12.0 + sx, 80.4, -252.5), Vector3(0.45, 16.4, 0.32), _glacier_ice_mat)
	add_beveled_box(_props_root, Vector3(12.0, 87.8, -253.4), Vector3(14.8, 0.68, 0.92), _steel_mat)

	var icefall_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(12.0, 72.0, -253.5),
		Vector3(0.0, 0.0, 1.0),
		16.0,
		THEME_ID,
		{
			"name_prefix": "Act3IcefallHook",
			"first_y": 2.8,
			"step_y": 3.55,
			"zigzag_x": 1.85,
			"outset": 0.50,
			"grab_radius": 2.35,
		}
	)
	for gp in icefall_hooks:
		register_grab_point(gp)
		# Bolted timber-and-steel crossbar aligned to the EXACT Y & Z of every icefall hook!
		add_beveled_box(_props_root, Vector3(12.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.54, 0.70), _steel_mat)
		add_beveled_box(_props_root, Vector3(gp.position.x, gp.position.y + 0.08, gp.position.z - 0.14), Vector3(0.90, 0.62, 0.36), _timber_mat)

	# CP3 — Aurora Ridge (y = 88m)
	add_checkpoint_plaza(3, "3. AURORA RIDGE", Vector3(12.0, 88.0, -264.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.70,
		"mascot_accent": AURORA_TEAL,
		"mascot_quote": "16 METERS OF SHEER EVEREST ICEFALL CONQUERED! LOOK EAST FOR THE +1 LIFE AERIAL SWING!",
		"cheer_quotes": [
			"16 METERS OF SHEER EVEREST ICEFALL CONQUERED! LOOK EAST FOR THE +1 LIFE AERIAL SWING!",
			"THE NORTHERN LIGHTS ARE DOING THE WAVE FOR YOU RIGHT NOW!",
			"SKI-JUMP BOOST RUNWAY & SUMMIT OBSERVATORY DEAD AHEAD!",
		],
		"sign_text": "AURORA RIDGE — 88m\nLOOK EAST: 3-HOOK AERIAL SWING FOR RARE +1 LIFE!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET IN FROSTBITE PEAK ---
	# High Ice-Crystal Observatory Balcony east across Carved Crevasse #4 (36m Drop!)
	# Requires a genuine 3-hook aerial pendulum swing on bolted alpine steel jib arms!
	var secret_hooks: Array[Vector3] = [
		Vector3(24.2, 91.0, -263.2),
		Vector3(28.0, 93.8, -262.6),
		Vector3(31.8, 96.6, -263.2),
	]
	for i in range(secret_hooks.size()):
		var hp: Vector3 = secret_hooks[i]
		# Grounded alpine steel cantilever mast anchored into the northern hillside behind the drop!
		var mast_x := hp.x
		var mast_z := hp.z - 5.8
		var mast_base_y := _eval_mountain_y(mast_x, mast_z) - 3.0
		var mast_top_y := hp.y + 2.0
		var mast_h := maxf(6.0, mast_top_y - mast_base_y)
		add_beveled_box(_props_root, Vector3(mast_x, mast_base_y + mast_h * 0.5, mast_z), Vector3(0.68, mast_h, 0.68), _steel_mat)
		# Bolted horizontal alpine steel jib arm + vertical drop rod to the hook
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y - 0.22, (mast_z + hp.z) * 0.5), Vector3(0.44, 0.44, 6.2), _steel_mat)
		add_beveled_box(_props_root, hp + Vector3(0.0, 0.9, 0.0), Vector3(0.18, 1.8, 0.18), _glacier_ice_mat)
		var gp := ClimbableGrabPoint.spawn_grab_point(
			_course_root,
			hp,
			THEME_ID,
			{
				"name": "AuroraSecretAerialHook_%d" % i,
				"normal": Vector3(-1.0, 0.0, 0.0),
				"grab_radius": 2.35,
			}
		)
		register_grab_point(gp)

	# Explicit abyss kill volume deep beneath Crevasse #4
	add_abyss_kill_box(AABB(Vector3(22.0, 44.0, -274.0), Vector3(12.0, 18.0, 22.0)))

	# Ice-Crystal Observatory Balcony crystalline railing & corner spires
	for bz in [-267.2, -258.8]:
		add_fluted_column(_props_root, Vector3(42.8, 97.6, bz), 0.24, 2.2, _glacier_ice_mat, 8)
		add_sphere(_props_root, Vector3(42.8, 98.9, bz), 0.26, _aurora_glow_mat)
	add_beveled_box(_props_root, Vector3(42.8, 97.7, -263.0), Vector3(0.18, 0.18, 8.6), _steel_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(39.2, 96.5, -263.0),
		_player_node,
		{
			"name": "OneUp_Frostbite_CrystalObservatory",
			"claim_reason": "ICE-CRYSTAL OBSERVATORY +1 LIFE!",
			"accent_color": AURORA_TEAL,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: SKI-JUMP SPEED BOOST, THIN-ICE BRIDGE & SUMMIT PEAK (y = 88m -> 118m)
# ==============================================================================

func _build_act_4_ski_jump_and_summit() -> void:
	# CP4 — Ski-Jump Launch Plaza (y = 96m)
	add_checkpoint_plaza(4, "4. SKI-JUMP LAUNCH PLAZA", Vector3(0.0, 96.0, -300.0), _terrain_cfg({
		"radius_x": 11.0,
		"radius_z": 9.0,
		"progress": 0.85,
		"mascot_accent": Color(1.0, 0.54, 0.16),
		"mascot_quote": "FINAL PUSH, CHAMPION! RIDE THE SKI-JUMP BOOST RUNWAY OVER THE CREVASSE!",
		"cheer_quotes": [
			"FINAL PUSH, CHAMPION! RIDE THE SKI-JUMP BOOST RUNWAY OVER THE CREVASSE!",
			"TIME THE THIN-ICE PHASE BLOCKS RIGHT TO THE OBSERVATORY!",
			"THE YETI COUNCIL ALREADY VOTED YOU ALPINE MVP!",
		],
		"sign_text": "SKI-JUMP LAUNCH PLAZA — 96m\nTAILWIND BOOST RUNWAY -> CREVASSE JUMP AHEAD!",
	}))

	# --- NARROW RAILED TAILWIND SKI-JUMP BOOST RUNWAY OVER CREVASSE #5 ---
	var boost_runway := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 95.85, -314.9),
		Vector3(4.6, 0.55, 12.2),
		Vector3(0.0, 0.0, -1.0),
		8.2,
		THEME_ID,
		{
			"name": "AlpineSkiJumpBoostRunway",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(boost_runway)

	spawn_sign(
		_course_root,
		Vector3(5.6, 96.0, -307.6),
		"SKI-JUMP SPEED BOOST!\nRIDE THE TAILWIND & LAUNCH OVER CREVASSE #5!",
		-24.0
	)

	# Explicit abyss kill volume deep beneath Crevasse #5
	add_abyss_kill_box(AABB(Vector3(-22.0, 50.0, -330.0), Vector3(44.0, 22.0, 24.0)))

	# --- 4-BLOCK THIN-ICE PHASE-BLOCK BRIDGE (z = -356.2 -> -368.2, y = 102.8 -> 106.4) ---
	spawn_sign(
		_course_root,
		Vector3(-5.8, 102.0, -350.5),
		"THIN-ICE PHASE BRIDGE!\nSTEP ON THE GLOWING ICE BLOCKS IN RHYTHM!",
		24.0
	)

	var block_size := Vector3(5.4, 0.55, 3.6)
	var block_positions: Array[Vector3] = [
		Vector3(0.0, 102.8, -356.2),
		Vector3(0.0, 104.0, -360.2),
		Vector3(0.0, 105.2, -364.2),
		Vector3(0.0, 106.4, -368.2),
	]
	for i in range(block_positions.size()):
		var group_idx := i % 2
		var accent := GLACIER_CYAN if group_idx == 0 else AURORA_TEAL
		var b_vis := PlatformThemeFactory.make_deck_visual(THEME_ID, block_size, accent)
		var pblock := MovingPlatformKit.spawn_phase_block(
			_course_root,
			block_positions[i],
			block_size,
			b_vis,
			{
				"name": "ThinIcePhaseBlock_%d" % i,
				"group_idx": group_idx,
				"beat_period": 2.75,
				"warn_window": 0.60,
			}
		)
		register_moving_platform(pblock)

	# Illuminated alpine beacon posts flanking the final summit ramp (grounded!)
	for i in range(4):
		var u := float(i) / 3.0
		var rz := lerpf(-378.0, -389.0, u)
		for sx in [-6.8, 6.8]:
			var gy := _eval_mountain_y(sx, rz)
			add_beveled_box(_props_root, Vector3(sx, gy + 1.25, rz), Vector3(0.32, 3.0, 0.32), _steel_mat)
			add_sphere(_props_root, Vector3(sx, gy + 2.95, rz), 0.24, _aurora_glow_mat)

	# Summit Plaza (y = 118m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": AURORA_TEAL,
		"mascot_accent": Color(1.0, 0.56, 0.16),
		"summit_title": "FROSTBITE PEAK SUMMIT",
		"summit_sign_text": "TOP OF FROSTBITE PEAK!\n118m ALPINE LEGEND!",
		"summit_mascot_quote": "WHOA BRO! YOU SUMMITED FROSTBITE PEAK & LIT THE AURORA BEACON! COCOA ON ME!",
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
	build_mountain_ring(Vector3(0.0, 0.0, -200.0), 560.0, -36.0, 118.0, peak_ring_mat, 202)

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

		# 2b. Jagged Glacial Ice-Hazard Spikes lining EVERY ONE of the 5 carved crevasses!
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
			"center_z": -200.0,
		}
	)

	# 4. Warm Illuminated Alpine Expedition Lantern Posts framing Checkpoints 1-4 (grounded!)
	var lantern_spots: Array[Array] = [
		[-8.4, -6.5, true],
		[8.4, 5.5, false],
		[9.0, -55.5, true],
		[23.5, -70.0, true],
		[9.0, -76.5, false],
		[-14.8, -91.0, false],
		[-1.2, -106.0, true],
		[-21.2, -158.0, true],
		[-6.8, -165.5, false],
		[19.2, -245.0, false],
		[4.8, -261.0, true],
		[19.5, -267.0, false],
		[-8.5, -297.0, true],
		[8.5, -303.0, false],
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
		"mist_center_z": -200.0,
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
