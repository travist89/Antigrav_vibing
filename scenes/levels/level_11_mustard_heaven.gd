extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 12: Mustard Heaven — Final Playable Summit Ascent
## 460m radiant golden-mustard traditional heaven suspended on fluffy mustard clouds,
## cascading mustard waterfalls, Pearly Mustard Gates, Corinthian colonnades,
## celestial harps, Golden Cherub Biters, Archangel Patrol Guards, and
## MUSTARD MARY waiting at the summit altar to carry you into the golden sky!

signal mustard_mary_ascent_completed()

const ASCENT_DURATION: float = 3.6
const MUSTARD_MARY_MOUNT_RADIUS: float = 4.0
const MUSTARD_FADE_COLOR := Color(0.88, 0.70, 0.16, 1.0)

# Pure Mustard Heaven palette (zero food items — pure radiant mustard-colored traditional heaven)
const COL_RADIANT_MUSTARD := Color(0.92, 0.74, 0.16)
const COL_DIJON_GOLD := Color(0.76, 0.56, 0.10)
const COL_HONEY_CLOUD := Color(0.99, 0.93, 0.72)
const COL_AMBER_GLOW := Color(1.0, 0.82, 0.22)
const COL_IVORY_MARBLE := Color(0.97, 0.92, 0.78)
const COL_DEEP_MUSTARD := Color(0.58, 0.42, 0.08)

var _mustard_mary_root: Node3D = null
var _mustard_mary_back_socket: Node3D = null
var _mustard_mary_halo: Node3D = null
var _mustard_mary_label: Label3D = null
var _mustard_mary_home_pos: Vector3 = Vector3.ZERO

var _ascent_active: bool = false
var _ascent_completed: bool = false
var _ascent_timer: float = 0.0
var _ascent_fade_layer: CanvasLayer = null
var _ascent_fade_rect: ColorRect = null
var _mounted_bodies: Array[RigidBody3D] = []
var _mounted_offsets: Array[Vector3] = []

var _animated_waterfalls: Array[Dictionary] = []
var _floating_halos: Array[Dictionary] = []
var _anim_time: float = 0.0


static func get_level_info() -> Dictionary:
	return {
		"id": "mustard_heaven",
		"name": "Mustard Heaven",
		"subtitle": "Ascend the Golden Mustard Clouds to meet Mustard Mary",
		"mascot_name": "Mustard Cherub",
		"length_m": 460,
		"height_m": 165,
	}


func _build_level() -> void:
	_animated_waterfalls.clear()
	_floating_halos.clear()

	build_long_hill({
		"length": 460.0,
		"height": 165.0,
		"half_width": 6.4,
		"friction": 0.90,
		"roughness": 0.36,
		"metallic": 0.22,
		"terrain_pattern": 5,
		"terrain_detail_scale": 0.48,
		"terrain_bump": 0.85,
		"terrain_accent": COL_RADIANT_MUSTARD,
		"crack_emission_color": COL_AMBER_GLOW,
		"crack_emission_strength": 1.35,
		"guard_curb_height": 0.40,
		"off_path_margin": 0.90,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.52,
		"off_path_death_reason": "FELL THROUGH THE MUSTARD CLOUDS! BACK TO THE PEARLY GATES!",
		"path_color": Color(0.76, 0.64, 0.34),
		"path_stripe_color": Color(0.84, 0.64, 0.14),
		"shoulder_color": Color(0.62, 0.45, 0.10),
		"slope_color": Color(0.80, 0.68, 0.32),
		"cliff_color": Color(0.46, 0.32, 0.08),
		"pad_color": Color(0.78, 0.66, 0.34),
		"summit_accent": COL_RADIANT_MUSTARD,
		"mascot_accent": COL_AMBER_GLOW,
		"opening_sign": "WELCOME TO MUSTARD HEAVEN!\nASCEND THE GOLDEN CLOUDS TO MUSTARD MARY!",
		"mascot_name": "Mustard Cherub",
		"mascot_bubble_height": 3.1,
		"milestones": [
			{
				"t": 0.16,
				"title": "16% — PEARLY MUSTARD GATES",
				"sign_text": "SAINT DIJON OPENED THE GATES!\nTHE GOLDEN CLOUDS AWAIT!",
				"mascot_quote": "HALLELUJAH! YOUR MIGHTY THIRD LEG SHINES LIKE PURE GOLD!",
				"cheer_quotes": [
					"HALLELUJAH! YOUR MIGHTY THIRD LEG SHINES LIKE PURE GOLD!",
					"KEEP CLIMBING THROUGH MUSTARD HEAVEN!",
					"THE ANGELS SING OF YOUR UNSTOPPABLE STRIDE!",
					"NOT EVEN HEAVEN'S GRAVITY CAN HOLD YOU DOWN!",
				],
			},
			{
				"t": 0.33,
				"title": "33% — COLONNADE OF DIJON",
				"sign_text": "FLUTED MARBLE & HONEY CLOUDS!\nTHE HEAVENS APPLAUD YOU!",
				"mascot_quote": "BEHOLD THE GOLDEN COLONNADE! MUSTARD MARY SEES YOUR DEVOTION!",
				"cheer_quotes": [
					"BEHOLD THE GOLDEN COLONNADE! MUSTARD MARY SEES YOUR DEVOTION!",
					"KEEP CLIMBING THROUGH MUSTARD HEAVEN!",
					"EVERY HEAVE BRINGS YOU CLOSER TO ETERNAL RADIANCE!",
					"HARPS ARE PLAYING IN YOUR HONOR — KEEP GOING!",
				],
			},
			{
				"t": 0.50,
				"title": "50% — GOLDEN HARP TERRACE",
				"sign_text": "HALFWAY THROUGH MUSTARD HEAVEN!\nHEAR THE CELESTIAL CHOIR!",
				"mascot_quote": "GLORY ON HIGH! HALFWAY UP THE GOLDEN CLOUDS — DON'T STOP NOW!",
				"cheer_quotes": [
					"GLORY ON HIGH! HALFWAY UP THE GOLDEN CLOUDS — DON'T STOP NOW!",
					"KEEP CLIMBING THROUGH MUSTARD HEAVEN!",
					"THE CHERUBS ARE CHEERING FROM EVERY CLOUD BANK!",
					"YOUR GIANT THIRD LEG IS BLESSED WITH GOLDEN MOMENTUM!",
				],
			},
			{
				"t": 0.68,
				"title": "68% — SERAPHIM WATERFALL OVERLOOK",
				"sign_text": "CASCADING MUSTARD FALLS!\nSOAR ABOVE THE GOLDEN MIST!",
				"mascot_quote": "FEEL THAT GOLDEN MIST! THE SERAPHIM BOW TO YOUR GRIT!",
				"cheer_quotes": [
					"FEEL THAT GOLDEN MIST! THE SERAPHIM BOW TO YOUR GRIT!",
					"KEEP CLIMBING THROUGH MUSTARD HEAVEN!",
					"OVER THE WATERFALLS, STRAIGHT INTO ETERNITY!",
					"THE RADIANT SUMMIT HALO IS ALMOST IN REACH!",
				],
			},
			{
				"t": 0.85,
				"title": "85% — SANCTUARY OF THE HALO",
				"sign_text": "MUSTARD MARY AWAITS ABOVE!\nONE FINAL HEAVENLY PUSH!",
				"mascot_quote": "THE FINAL SANCTUARY! CLIMB TO MUSTARD MARY AND ASCEND!",
				"cheer_quotes": [
					"THE FINAL SANCTUARY! CLIMB TO MUSTARD MARY AND ASCEND!",
					"KEEP CLIMBING THROUGH MUSTARD HEAVEN!",
					"SHE IS WAITING AT THE ALTAR WITH OPEN ARMS!",
					"ONE LAST HEAVE INTO ETERNAL MUSTARD GLORY!",
				],
			},
		],
		"summit_title": "ALTAR OF MUSTARD MARY",
		"summit_sign_text": "BEHOLD MUSTARD MARY!\nCLIMB ONTO HER BACK TO ASCEND!",
		"summit_mascot_quote": "HALLELUJAH! APPROACH MUSTARD MARY TO RIDE INTO ETERNAL GOLD!",
		"boulder_ts": [0.13, 0.29, 0.52, 0.71],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.370, "t_end": 0.406},
			{"t_start": 0.435, "t_end": 0.469},
			{"t_start": 0.610, "t_end": 0.646},
			{"t_start": 0.745, "t_end": 0.781},
		],
		"cliff_steps": [
			{"t": 0.23, "height": 6.5},
			{"t": 0.56, "height": 6.8},
		],
	})

	_build_mustard_mary_summit_sanctuary()


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	# Rich, readable golden-amber celestial mustard heaven (controlled exposure & bloom — never washed out!)
	apply_sky_environment(world_env, sun, {
		"blur_below_horizon": true,
		"ground_mist_color": Color(0.72, 0.54, 0.14),
		"sky_top": Color(0.42, 0.30, 0.06),
		"sky_horizon": Color(0.74, 0.58, 0.22),
		"ground_bottom": Color(0.32, 0.22, 0.04),
		"ground_horizon": Color(0.68, 0.52, 0.18),
		"sky_energy": 0.62,
		"sun_angle_max": 24.0,
		"ambient_color": Color(0.76, 0.62, 0.28),
		"ambient_energy": 0.24,
		"tonemap_exposure": 0.80,
		"tonemap_white": 6.5,
		"ssao_enabled": true,
		"ssao_intensity": 2.0,
		"ssao_radius": 1.35,
		"fog_enabled": true,
		"fog_color": Color(0.72, 0.56, 0.20),
		"fog_light_energy": 0.52,
		"fog_density": 0.00115,
		"fog_depth_begin": 75.0,
		"fog_depth_end": 560.0,
		"fog_aerial": 0.24,
		"glow_enabled": true,
		"glow_intensity": 0.30,
		"glow_strength": 0.65,
		"glow_bloom": 0.08,
		"glow_hdr_threshold": 1.22,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.94,
		"adjustment_contrast": 1.18,
		"adjustment_saturation": 1.16,
		"sun_color": Color(0.98, 0.86, 0.52),
		"sun_energy": 0.72,
		"sun_shadow_blur": 1.35,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-34.0, 22.0, 0.0),
	})


func _spawn_milestone_mascot(
	m_idx: int,
	title: String,
	pos: Vector3,
	m_name: String,
	quote: String,
	cheers: Array[String],
	accent: Color,
	bubble_h: float
) -> Node3D:
	# At the summit of Mustard Heaven (index >= 6), ONLY Mustard Mary stands at the altar — no persona!
	if m_idx >= 6:
		return null
	return super._spawn_milestone_mascot(m_idx, title, pos, m_name, quote, cheers, accent, bubble_h)


func _eval_center_x(t: float) -> float:
	# Graceful celestial ribbon curving gently through the golden mustard clouds
	return sin(t * TAU * 1.45) * 20.0 + cos(t * TAU * 0.65) * 10.0


func _eval_height_curve(t: float) -> float:
	# Smooth strictly-monotonic heavenly ascent
	return lerpf(t, pow(t, 1.12), 0.55)


func _local_ground_y(origin: Vector3, local_x: float, local_z: float) -> float:
	return sample_surface_y(origin.x + local_x, origin.z + local_z) - origin.y


# ==============================================================================
#  MUSTARD CHERUB MASCOT
# ==============================================================================

func _create_mascot_visual(milestone_idx: int) -> Node3D:
	# Adorable winged Mustard Cherub floating atop a creamy honey-mustard cloud puff
	var root := Node3D.new()
	root.name = "MustardCherubMascot"
	var glow_boost := 1.0 + float(clampi(milestone_idx, 1, 6)) * 0.16

	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.86, 0.02, Color(0.98, 0.90, 0.62), 0.18)
	var mat_robe := make_mat(COL_RADIANT_MUSTARD, 0.42, 0.18, COL_AMBER_GLOW, 0.16 * glow_boost)
	var mat_sash := make_mat(COL_DIJON_GOLD, 0.30, 0.55)
	var mat_skin := make_mat(Color(1.0, 0.91, 0.74), 0.55, 0.04)
	var mat_hair := make_mat(Color(0.95, 0.76, 0.18), 0.38, 0.28)
	var mat_wing := make_mat(COL_HONEY_CLOUD, 0.36, 0.12, Color(1.0, 0.94, 0.72), 0.35 * glow_boost)
	var mat_halo := make_mat(COL_AMBER_GLOW, 0.14, 0.72, COL_AMBER_GLOW, 1.85 * glow_boost)
	var mat_eye := make_mat(Color(0.24, 0.16, 0.04), 0.18, 0.15)
	var mat_cheek := make_mat(Color(0.96, 0.68, 0.24), 0.55, 0.05)

	# Creamy honey-mustard cloud cushion at y = 0.0
	add_sphere(root, Vector3(0.0, 0.24, 0.0), 0.46, mat_cloud, Vector3(1.25, 0.62, 1.15))
	add_sphere(root, Vector3(-0.34, 0.20, 0.10), 0.32, mat_cloud, Vector3(1.05, 0.65, 1.0))
	add_sphere(root, Vector3(0.34, 0.20, -0.06), 0.32, mat_cloud, Vector3(1.05, 0.65, 1.0))

	# Plump mustard-gold tunic body & dijon sash
	add_cylinder(root, Vector3(0.0, 0.88, 0.0), 0.28, 0.44, 0.88, mat_robe)
	add_torus(root, Vector3(0.0, 0.84, 0.0), 0.36, 0.065, mat_sash, Vector3.ZERO, "metal")

	# Cherubic head, golden curls, rosy cheeks & joyful eyes facing +Z
	add_sphere(root, Vector3(0.0, 1.54, 0.04), 0.34, mat_skin)
	add_sphere(root, Vector3(0.0, 1.76, -0.04), 0.32, mat_hair, Vector3(1.08, 0.72, 1.06))
	add_sphere(root, Vector3(-0.26, 1.66, -0.04), 0.15, mat_hair)
	add_sphere(root, Vector3(0.26, 1.66, -0.04), 0.15, mat_hair)
	add_sphere(root, Vector3(-0.12, 1.56, 0.32), 0.052, mat_eye)
	add_sphere(root, Vector3(0.12, 1.56, 0.32), 0.052, mat_eye)
	add_sphere(root, Vector3(-0.21, 1.46, 0.27), 0.065, mat_cheek)
	add_sphere(root, Vector3(0.21, 1.46, 0.27), 0.065, mat_cheek)

	# Outstretched golden-feathered cherub wings
	for s: float in [-1.0, 1.0]:
		add_capsule(root, Vector3(s * 0.56, 1.18, -0.18), 0.17, 0.68, mat_wing, Vector3(14.0, s * -16.0, s * -38.0))
		add_capsule(root, Vector3(s * 0.42, 0.96, -0.22), 0.13, 0.48, mat_wing, Vector3(18.0, s * -10.0, s * -26.0))
		# Little raised cheering arms
		add_capsule(root, Vector3(s * 0.42, 1.12, 0.18), 0.09, 0.38, mat_skin, Vector3(-28.0, 0.0, s * -32.0))

	# Radiant floating golden halo above the cherub's curls
	add_torus(root, Vector3(0.0, 2.08, 0.02), 0.34, 0.055, mat_halo, Vector3(8.0, 0.0, 0.0), "metal")

	# Mini golden harp held proudly on later milestones
	if milestone_idx >= 3:
		add_torus(root, Vector3(0.46, 1.08, 0.34), 0.22, 0.035, mat_halo, Vector3(0.0, 28.0, 0.0), "metal")
	if milestone_idx >= 6:
		add_torus(root, Vector3(0.0, 2.26, 0.02), 0.48, 0.045, mat_halo, Vector3(-6.0, 0.0, 0.0), "metal")

	return root


# ==============================================================================
#  SCULPTURAL MUSTARD HEAVEN HELPERS (CLOUDS, WATERFALLS, HARPS, OBELISKS)
# ==============================================================================

func _add_mustard_cloud_cluster(parent: Node3D, pos: Vector3, scale_f: float, mat_cloud: Material, mat_gold_puff: Material, seed_val: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cluster := Node3D.new()
	cluster.position = pos
	parent.add_child(cluster)

	# Central billowing cloud dome + flanking fluffy lobes
	add_sphere(cluster, Vector3.ZERO, 2.4 * scale_f, mat_cloud, Vector3(1.45, 0.72, 1.25))
	var offsets: Array[Vector3] = [
		Vector3(-2.1, -0.25, 0.65),
		Vector3(2.2, -0.20, -0.55),
		Vector3(-1.1, 0.45, -1.25),
		Vector3(1.25, 0.52, 1.15),
		Vector3(0.0, -0.45, 1.65),
	]
	for i in range(offsets.size()):
		var off: Vector3 = offsets[i] * scale_f
		var r := rng.randf_range(1.25, 1.95) * scale_f
		var m := mat_gold_puff if (i % 3 == 0) else mat_cloud
		add_sphere(cluster, off, r, m, Vector3(rng.randf_range(1.05, 1.35), rng.randf_range(0.62, 0.85), rng.randf_range(1.0, 1.3)))


func _add_mustard_waterfall(parent: Node3D, cliff_top_pos: Vector3, drop_height: float, width: float, yaw_deg: float, mat_cliff: Material, mat_fall: Material, mat_foam: Material, phase: float) -> void:
	var wf_root := Node3D.new()
	wf_root.name = "MustardWaterfall"
	wf_root.position = cliff_top_pos
	wf_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(wf_root)

	# Floating marble-mustard cliff ledge & golden spillway basin
	add_sculpted_rock(wf_root, Vector3(0.0, -0.9, -1.8), width * 0.72, mat_cliff, int(phase * 100.0) + 17, Vector3(1.35, 0.65, 1.15), Vector3.ZERO, "stone")
	add_beveled_box(wf_root, Vector3(0.0, 0.15, -0.9), Vector3(width * 1.18, 0.45, 2.4), mat_cliff, Vector3.ZERO, 0.08, "stone")
	# Shimmering golden-mustard pool lip
	add_beveled_box(wf_root, Vector3(0.0, 0.36, -0.55), Vector3(width * 0.96, 0.18, 1.7), mat_fall, Vector3.ZERO, 0.05, "water")

	# Primary cascading mustard waterfall ribbon + translucent outer shimmer sheet
	var ribbon := add_beveled_box(wf_root, Vector3(0.0, -drop_height * 0.5 + 0.25, 0.32), Vector3(width * 0.92, drop_height, 0.32), mat_fall, Vector3.ZERO, 0.06, "water")
	var shimmer := add_beveled_box(wf_root, Vector3(0.0, -drop_height * 0.5 + 0.25, 0.52), Vector3(width * 0.72, drop_height * 0.96, 0.16), mat_foam, Vector3.ZERO, 0.04, "water")

	# Billowing misty golden splash puffs at the bottom cloud deck
	var splash_group := Node3D.new()
	splash_group.position = Vector3(0.0, -drop_height + 0.4, 0.55)
	wf_root.add_child(splash_group)
	for sx: float in [-width * 0.38, 0.0, width * 0.38]:
		add_sphere(splash_group, Vector3(sx, 0.25, 0.0), width * 0.36, mat_foam, Vector3(1.2, 0.78, 1.15))
	add_sphere(splash_group, Vector3(0.0, 0.85, 0.35), width * 0.30, mat_foam, Vector3(1.3, 0.72, 1.1))

	_animated_waterfalls.append({
		"ribbon": ribbon,
		"shimmer": shimmer,
		"splash": splash_group,
		"base_y": -drop_height * 0.5 + 0.25,
		"phase": phase,
	})


func _add_celestial_harp(parent: Node3D, pos: Vector3, scale_f: float, yaw_deg: float, mat_gold: Material, mat_glow: Material, mat_marble: Material) -> void:
	var harp := Node3D.new()
	harp.position = pos
	harp.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	harp.scale = Vector3.ONE * scale_f
	parent.add_child(harp)

	# Grounded marble-gold pedestal
	add_beveled_box(harp, Vector3(0.0, 0.35, 0.0), Vector3(2.2, 0.70, 1.3), mat_marble, Vector3.ZERO, 0.10, "stone")
	# Fluted front pillar + curved harmonic neck + angled soundbox
	add_fluted_column(harp, Vector3(-0.78, 2.75, 0.0), 0.16, 4.4, mat_gold, 10, Vector3.ZERO, "metal")
	add_cylinder(harp, Vector3(0.28, 2.55, 0.0), 0.14, 0.26, 4.2, mat_gold, Vector3(0.0, 0.0, 24.0))
	add_curved_arch(harp, Vector3(0.0, 4.55, 0.0), 2.05, 0.95, 0.22, 0.26, mat_gold, Vector3.ZERO, "metal")
	# Gleaming glowing golden harp strings
	for s_i in range(5):
		var sx := lerpf(-0.56, 0.56, float(s_i) / 4.0)
		var sh := lerpf(3.95, 2.35, float(s_i) / 4.0)
		add_cylinder(harp, Vector3(sx, 0.70 + sh * 0.5, 0.0), 0.022, 0.022, sh, mat_glow)


func _add_angel_wing_obelisk(parent: Node3D, pos: Vector3, height: float, yaw_deg: float, mat_marble: Material, mat_gold: Material, mat_glow: Material) -> void:
	var ob := Node3D.new()
	ob.position = pos
	ob.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(ob)

	# Stepped pedestal + tapered marble-gold shaft + glowing pyramidion cap
	add_beveled_box(ob, Vector3(0.0, 0.55, 0.0), Vector3(2.1, 1.1, 2.1), mat_marble, Vector3.ZERO, 0.12, "stone")
	add_cylinder(ob, Vector3(0.0, 1.1 + height * 0.5, 0.0), 0.42, 0.78, height, mat_marble)
	add_prism(ob, Vector3(0.0, 1.1 + height + 0.75, 0.0), Vector3(0.95, 1.5, 0.95), mat_glow)
	# Sweeping sculpted golden angel wings flanking the obelisk
	for s: float in [-1.0, 1.0]:
		add_capsule(ob, Vector3(s * 1.15, height * 0.62, 0.0), 0.24, height * 0.52, mat_gold, Vector3(0.0, 0.0, s * -28.0))
		add_capsule(ob, Vector3(s * 0.92, height * 0.42, -0.08), 0.19, height * 0.36, mat_gold, Vector3(0.0, 0.0, s * -18.0))
	# Floating radiant halo orbiting the pinnacle
	var halo := add_torus(ob, Vector3(0.0, 1.1 + height + 1.95, 0.0), 0.88, 0.11, mat_glow, Vector3(12.0, 0.0, 0.0), "metal")
	_floating_halos.append({"node": halo, "base_y": 1.1 + height + 1.95, "phase": pos.z * 0.08})


# ==============================================================================
#  MILESTONE LANDMARKS (TRADITIONAL MUSTARD HEAVEN ARCHITECTURE)
# ==============================================================================

func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MustardHeavenLandmark_%d" % milestone_idx
	root.position = pos
	parent.add_child(root)

	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.34, 0.14)
	var mat_mustard := make_mat(COL_RADIANT_MUSTARD, 0.24, 0.68, COL_AMBER_GLOW, 0.28)
	var mat_dijon := make_mat(COL_DIJON_GOLD, 0.26, 0.74, COL_DIJON_GOLD, 0.18)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.14, 0.42, COL_AMBER_GLOW, 1.75)
	var mat_stained := make_mat(Color(1.0, 0.86, 0.30), 0.12, 0.18, Color(1.0, 0.82, 0.22), 1.35, 0.76)
	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.86, 0.02, Color(0.98, 0.90, 0.62), 0.15)
	var mat_gold_puff := make_mat(Color(0.96, 0.83, 0.38), 0.82, 0.04, Color(0.96, 0.80, 0.26), 0.22)

	var px := path_half_width + 2.1  # Cleanly outside walkable terrace (8.5m from center)

	if milestone_idx == 1:
		# 1. PEARLY MUSTARD GATES: Monumental ivory-gold marble pillars, ornate curved arch & radiant halo crest
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_bot := gy - 1.0
			var col_top := 9.2
			var col_h := maxf(6.0, col_top - col_bot)
			var col_mid := (col_bot + col_top) * 0.5
			add_fluted_column(root, Vector3(s * px, col_mid, 0.0), 1.08, col_h, mat_marble, 14, Vector3.ZERO, "stone")
			add_torus(root, Vector3(s * px, gy + 0.6, 0.0), 1.28, 0.22, mat_mustard, Vector3.ZERO, "metal")
			add_beveled_box(root, Vector3(s * px, 9.5, 0.0), Vector3(2.4, 0.85, 2.4), mat_mustard, Vector3.ZERO, 0.16, "metal")
			# Open swinging golden-mustard gate wings angled outward
			add_beveled_box(root, Vector3(s * (px - 1.5), 4.6, 1.35), Vector3(2.6, 6.8, 0.22), mat_dijon, Vector3(0.0, s * 42.0, 0.0), 0.06, "metal")
			_add_mustard_cloud_cluster(root, Vector3(s * (px + 4.8), gy - 0.8, 0.0), 1.25, mat_cloud, mat_gold_puff, 1101 + int(s > 0.0))
		add_curved_arch(root, Vector3(0.0, 9.6, 0.0), px * 2.0, 4.2, 1.15, 1.65, mat_mustard, Vector3.ZERO, "metal")
		var halo1 := add_torus(root, Vector3(0.0, 14.6, 0.0), 2.15, 0.24, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
		_floating_halos.append({"node": halo1, "base_y": 14.6, "phase": 0.4})

	elif milestone_idx == 2:
		# 2. COLONNADE OF DIJON: Twin flanking Corinthian mustard-gold column rows + stained-glass arch
		for s: float in [-1.0, 1.0]:
			for dz: float in [-4.0, 0.0, 4.0]:
				var gy := _local_ground_y(pos, s * px, dz)
				var col_bot := gy - 1.0
				var col_top := 8.6
				var col_h := maxf(5.5, col_top - col_bot)
				add_fluted_column(root, Vector3(s * px, (col_bot + col_top) * 0.5, dz), 0.76, col_h, mat_marble, 14, Vector3.ZERO, "stone")
				add_beveled_box(root, Vector3(s * px, 8.85, dz), Vector3(1.85, 0.65, 1.85), mat_mustard, Vector3.ZERO, 0.12, "metal")
			# Longitudinal entablature cornice beam
			add_beveled_box(root, Vector3(s * px, 9.45, 0.0), Vector3(2.1, 0.75, 10.6), mat_dijon, Vector3.ZERO, 0.14, "metal")
			_add_mustard_cloud_cluster(root, Vector3(s * (px + 4.5), -1.2, 0.0), 1.3, mat_cloud, mat_gold_puff, 1120 + int(s > 0.0))
		add_curved_arch(root, Vector3(0.0, 9.5, 0.0), px * 2.0, 3.6, 0.95, 1.35, mat_mustard, Vector3.ZERO, "metal")

	elif milestone_idx == 3:
		# 3. GOLDEN HARP TERRACE: Towering celestial golden harps + stained-glass mustard halo arch
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * (px + 1.0), 0.0)
			_add_celestial_harp(root, Vector3(s * (px + 1.0), gy - 0.15, 0.0), 1.65, s * -28.0, mat_mustard, mat_glow, mat_marble)
			_add_mustard_cloud_cluster(root, Vector3(s * (px + 5.2), gy - 1.4, -1.5), 1.35, mat_cloud, mat_gold_puff, 1130 + int(s > 0.0))
		add_curved_arch(root, Vector3(0.0, 9.2, 0.0), (px + 1.0) * 2.0, 4.4, 1.05, 1.45, mat_stained, Vector3.ZERO, "metal")
		var halo3 := add_torus(root, Vector3(0.0, 14.3, 0.0), 2.35, 0.22, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
		_floating_halos.append({"node": halo3, "base_y": 14.3, "phase": 1.7})

	elif milestone_idx == 4:
		# 4. SERAPHIM WATERFALL OVERLOOK: Angel-wing obelisks + cascading golden mustard waterfalls!
		var mat_fall := make_mat(COL_RADIANT_MUSTARD, 0.14, 0.22, COL_AMBER_GLOW, 0.85, 0.86)
		var mat_foam := make_mat(COL_HONEY_CLOUD, 0.45, 0.05, Color(1.0, 0.94, 0.68), 0.55, 0.78)
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			_add_angel_wing_obelisk(root, Vector3(s * px, gy - 0.2, 0.0), 7.8, s * -18.0, mat_marble, mat_mustard, mat_glow)
			_add_mustard_waterfall(
				root,
				Vector3(s * (px + 5.8), gy + 5.2, -2.5),
				16.5,
				3.8,
				s * -62.0,
				mat_marble,
				mat_fall,
				mat_foam,
				2.4 + s
			)
		add_curved_arch(root, Vector3(0.0, 9.8, 0.0), px * 2.0, 3.9, 0.95, 1.35, mat_mustard, Vector3.ZERO, "metal")

	else:
		# 5. SANCTUARY OF THE HALO: Grand domed Corinthian columns + triple concentric floating halos
		for s: float in [-1.0, 1.0]:
			var gy := _local_ground_y(pos, s * px, 0.0)
			var col_h := maxf(6.5, 9.6 - (gy - 1.0))
			add_fluted_column(root, Vector3(s * px, (gy - 1.0 + 9.6) * 0.5, 0.0), 1.12, col_h, mat_marble, 16, Vector3.ZERO, "stone")
			add_ornate_dome(root, Vector3(s * px, 9.8, 0.0), 1.85, 2.4, mat_mustard, 12, "metal")
			add_sphere(root, Vector3(s * px, 12.6, 0.0), 0.48, mat_glow)
			_add_mustard_cloud_cluster(root, Vector3(s * (px + 4.4), gy - 1.0, 0.0), 1.45, mat_cloud, mat_gold_puff, 1150 + int(s > 0.0))
		add_curved_arch(root, Vector3(0.0, 9.6, 0.0), px * 2.0, 4.6, 1.15, 1.65, mat_mustard, Vector3.ZERO, "metal")
		for hi in range(3):
			var hr := 2.9 - float(hi) * 0.65
			var hy := 14.8 + float(hi) * 1.15
			var h_node := add_torus(root, Vector3(0.0, hy, 0.0), hr, 0.16, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
			_floating_halos.append({"node": h_node, "base_y": hy, "phase": float(hi) * 1.1})


# ==============================================================================
#  LEVEL SCENERY: PEARLY GATES, MUSTARD CLOUDS, WATERFALLS & HEAVENLY VISTAS
# ==============================================================================

func _populate_level_scenery(scenery: Node3D) -> void:
	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.34, 0.12)
	var mat_mustard := make_mat(COL_RADIANT_MUSTARD, 0.24, 0.68, COL_AMBER_GLOW, 0.24)
	var mat_dijon := make_mat(COL_DIJON_GOLD, 0.28, 0.72)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.12, 0.35, COL_AMBER_GLOW, 1.75)
	var mat_stained := make_mat(Color(1.0, 0.86, 0.32), 0.12, 0.15, Color(1.0, 0.80, 0.20), 1.25, 0.74)
	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.86, 0.02, Color(0.98, 0.90, 0.62), 0.16)
	var mat_gold_puff := make_mat(Color(0.95, 0.81, 0.34), 0.82, 0.04, Color(0.95, 0.78, 0.24), 0.22)
	var mat_fall := make_mat(COL_RADIANT_MUSTARD, 0.14, 0.22, COL_AMBER_GLOW, 0.88, 0.86)
	var mat_foam := make_mat(COL_HONEY_CLOUD, 0.45, 0.05, Color(1.0, 0.94, 0.70), 0.52, 0.78)

	# 1. Grand PEARLY MUSTARD GATES framing the StartPad entrance!
	var gate_root := Node3D.new()
	gate_root.name = "StartPearlyMustardGates"
	gate_root.position = Vector3(0.0, 0.0, Z_START + 1.2)
	scenery.add_child(gate_root)
	var start_px := path_half_width + 2.2
	for s: float in [-1.0, 1.0]:
		add_fluted_column(gate_root, Vector3(s * start_px, 4.8, 0.0), 1.15, 10.2, mat_marble, 16, Vector3.ZERO, "stone")
		add_torus(gate_root, Vector3(s * start_px, 0.45, 0.0), 1.38, 0.24, mat_mustard, Vector3.ZERO, "metal")
		add_ornate_dome(gate_root, Vector3(s * start_px, 10.1, 0.0), 1.75, 2.2, mat_mustard, 12, "metal")
		add_sphere(gate_root, Vector3(s * start_px, 12.6, 0.0), 0.45, mat_glow)
		# Ornate golden pearly gate doors swung welcomingly open
		add_beveled_box(gate_root, Vector3(s * (start_px - 1.6), 4.2, -1.6), Vector3(3.1, 7.2, 0.24), mat_dijon, Vector3(0.0, s * -48.0, 0.0), 0.06, "metal")
		_add_mustard_cloud_cluster(gate_root, Vector3(s * (start_px + 5.0), -1.2, 1.0), 1.5, mat_cloud, mat_gold_puff, 1200 + int(s > 0.0))
	add_curved_arch(gate_root, Vector3(0.0, 9.8, 0.0), start_px * 2.0, 4.4, 1.25, 1.8, mat_mustard, Vector3.ZERO, "metal")
	var start_halo := add_torus(gate_root, Vector3(0.0, 15.0, 0.0), 2.45, 0.24, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
	_floating_halos.append({"node": start_halo, "base_y": 15.0, "phase": 0.0})

	# 2. Grounded celestial detail scatter (golden marble chips & glowing amber crystal tufts)
	scatter_grounded_details(scenery, {
		"seed": 11120,
		"rock_count": 150,
		"tuft_count": 160,
		"rock_color": COL_IVORY_MARBLE,
		"tuft_color": COL_RADIANT_MUSTARD,
		"tuft_emission": COL_AMBER_GLOW,
		"tuft_emission_energy": 0.95,
		"rock_scale": Vector2(0.42, 1.30),
		"tuft_scale": Vector2(0.40, 1.15),
	})

	# 3. Continuous flanking Fluffy Mustard Clouds, Corinthian Colonnades, Angel-Wing Obelisks,
	#    Celestial Harps, Stained-Glass Mustard Arches & Floating Halos along the entire 460m climb!
	var z := minf(-24.0, Z_START - 24.0)
	var z_end := Z_START - total_length + 14.0
	var idx := 0

	while z > z_end:
		var sp := sample_spine(z)
		var cx := float(sp["x"])
		var cy := float(sp["y"])
		var hw := float(sp["half_width"])
		var side := 1.0 if (idx % 2 == 0) else -1.0

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		# Billowing fluffy mustard-colored clouds flanking BOTH sides and tucked beneath the path!
		for cs: float in [-1.0, 1.0]:
			var cloud_dist := hw + 6.5 + float((idx + int(cs > 0.0)) % 4) * 3.8
			var cloud_x := cx + cs * cloud_dist
			var cloud_y := cy - 2.6 - float((idx * 3 + int(cs > 0.0)) % 3) * 1.4
			var cloud_sc := 1.15 + float((idx + int(cs > 0.0)) % 3) * 0.32
			_add_mustard_cloud_cluster(scenery, Vector3(cloud_x, cloud_y, z), cloud_sc, mat_cloud, mat_gold_puff, 12100 + idx * 7 + int(cs > 0.0))

		# Deep under-terrace cloud bank every other step so the entire mountain floats on mustard clouds
		if not in_void_scenery and idx % 2 == 0:
			_add_mustard_cloud_cluster(scenery, Vector3(cx + side * 3.0, cy - 8.2, z), 1.95, mat_cloud, mat_gold_puff, 12500 + idx)

		# Alternating Traditional Heaven Mustard Architecture along the flanks (skip over carved void chasms!)
		if not in_void_scenery:
			var prop_x := cx + side * (hw + 3.4)
			var prop_y := sample_surface_y(prop_x, z)
			var kind := idx % 4
			if kind == 0:
				# Fluted Golden Corinthian Column with glowing capital orb
				add_fluted_column(scenery, Vector3(prop_x, prop_y + 3.8, z), 0.72, 8.2, mat_marble, 14, Vector3.ZERO, "stone")
				add_beveled_box(scenery, Vector3(prop_x, prop_y + 8.05, z), Vector3(1.75, 0.55, 1.75), mat_mustard, Vector3.ZERO, 0.12, "metal")
				add_sphere(scenery, Vector3(prop_x, prop_y + 8.85, z), 0.42, mat_glow)
			elif kind == 1:
				# Angel-Wing Obelisk (grounded at actual offset X)
				var ob_x := prop_x + side * 1.2
				var ob_y := sample_surface_y(ob_x, z)
				_add_angel_wing_obelisk(scenery, Vector3(ob_x, ob_y - 0.25, z), 6.4, side * -24.0, mat_marble, mat_mustard, mat_glow)
			elif kind == 2:
				# Celestial Golden Harp (grounded at actual offset X)
				var harp_x := prop_x + side * 0.8
				var harp_y := sample_surface_y(harp_x, z)
				_add_celestial_harp(scenery, Vector3(harp_x, harp_y - 0.15, z), 1.32, side * -32.0, mat_mustard, mat_glow, mat_marble)
			else:
				# Stained-Glass Mustard Archway framing a flanking cloud vista
				var arch_x := cx + side * (hw + 4.8)
				var arch_y := sample_surface_y(arch_x, z)
				var arch_node := Node3D.new()
				arch_node.position = Vector3(arch_x, arch_y, z)
				arch_node.rotation_degrees = Vector3(0.0, side * -18.0, 0.0)
				scenery.add_child(arch_node)
				for as_dir: float in [-1.0, 1.0]:
					add_fluted_column(arch_node, Vector3(as_dir * 2.1, 3.2, 0.0), 0.42, 6.8, mat_marble, 10, Vector3.ZERO, "stone")
				add_curved_arch(arch_node, Vector3(0.0, 6.4, 0.0), 4.4, 2.2, 0.55, 0.65, mat_mustard, Vector3.ZERO, "metal")
				add_beveled_box(arch_node, Vector3(0.0, 3.6, 0.0), Vector3(3.4, 5.4, 0.14), mat_stained, Vector3.ZERO, 0.04, "rune")

		# Glowing floating halos hovering high above the climb
		if idx % 3 == 0:
			var hx := cx + (-side) * (hw + 5.5)
			var hy := cy + 7.5 + float(idx % 3) * 1.6
			var h_orb := add_torus(scenery, Vector3(hx, hy, z), 1.35, 0.15, mat_glow, Vector3(16.0 * side, 0.0, 12.0), "metal")
			_floating_halos.append({"node": h_orb, "base_y": hy, "phase": float(idx) * 0.7})

		z -= 17.5
		idx += 1

	# 4. 7 Cascading Mustard Waterfalls pouring off floating marble-mustard cliffs into the clouds below!
	var wf_specs: Array[Dictionary] = [
		{"t": 0.11, "side": -1.0, "drop": 17.0, "w": 3.4},
		{"t": 0.25, "side": 1.0, "drop": 19.0, "w": 3.8},
		{"t": 0.41, "side": -1.0, "drop": 21.0, "w": 4.2},
		{"t": 0.56, "side": 1.0, "drop": 18.5, "w": 3.6},
		{"t": 0.74, "side": -1.0, "drop": 22.0, "w": 4.4},
		{"t": 0.88, "side": 1.0, "drop": 20.0, "w": 4.0},
		{"t": 0.96, "side": -1.0, "drop": 24.0, "w": 4.6},
	]
	for wi in range(wf_specs.size()):
		var spec: Dictionary = wf_specs[wi]
		var wz := Z_START - float(spec["t"]) * total_length
		var wsp := sample_spine(wz)
		var wside := float(spec["side"])
		var wx := float(wsp["x"]) + wside * (float(wsp["half_width"]) + 10.5)
		var wy := float(wsp["y"]) + 6.0
		_add_mustard_waterfall(
			scenery,
			Vector3(wx, wy, wz),
			float(spec["drop"]),
			float(spec["w"]),
			wside * -72.0,
			mat_marble,
			mat_fall,
			mat_foam,
			float(wi) * 1.15
		)


# ==============================================================================
#  HEAVENLY MUSTARD OBSTACLES, ENEMIES & POWERUP GAUNTLET
# ==============================================================================

func _resolve_spaced_z(target_z: float, placed_zs: Array[float], min_gap: float) -> float:
	var z_min := Z_START - 0.90 * total_length
	var z_max := Z_START - 20.0
	var cand := _nudge_z_outside_chasms(clampf(target_z, z_min, z_max), 6.0)
	for step in range(28):
		var ok := true
		for ez in placed_zs:
			if absf(cand - ez) < min_gap:
				ok = false
				break
		if ok:
			return cand
		var dir := 1.0 if (step % 2 == 0) else -1.0
		var mag := float((step >> 1) + 1) * 2.4
		cand = _nudge_z_outside_chasms(clampf(target_z + dir * mag, z_min, z_max), 6.0)
	return cand


func _nudge_z_outside_chasms(z: float, margin: float = 6.0) -> float:
	var cand := nudge_z_clear_of_chasms(z, margin)
	var z_min := Z_START - 0.90 * total_length
	var z_max := Z_START - 20.0
	cand = clampf(cand, z_min, z_max)
	# Keep obstacles/enemies cleanly off sheer cliff faces & elevator/spring terraces!
	for cs in _cliff_steps:
		var c_z := Z_START - float(cs["t"]) * total_length
		var lo := c_z - 9.0
		var hi := c_z + 9.0
		if cand >= lo and cand <= hi:
			cand = (hi + 1.0) if (absf(hi - cand) <= absf(cand - lo) and hi + 1.0 <= z_max) else maxf(z_min, lo - 1.0)
	# Keep clear of the Golden Censer Pendulum arch at t = 0.875
	var pend_z := Z_START - 0.875 * total_length
	if absf(cand - pend_z) < 7.0:
		cand = minf(z_max, pend_z + 7.5) if (cand >= pend_z) else maxf(z_min, pend_z - 7.5)
	return cand


func _populate_level_hazards(parent: Node3D) -> void:
	var x_max := maxf(1.5, path_half_width - 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11012

	# 1. 14 Golden Cherub Biters (cute winged mustard cherubs with halos that latch onto the player!)
	var cherub_ts := progressive_ts(14, 0.08, 0.90, 1.55, 11013)
	for i in range(cherub_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - cherub_ts[i] * total_length, 6.0)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(x_max * 0.30, x_max * 0.95)
		spawn_themed_biter(z, x_off, _create_golden_cherub_biter_visual(), {
			"name": "Golden Cherub",
			"patrol_radius": 4.2,
			"move_speed": 4.0 + float(i % 3) * 0.18,
			"detect_radius": 8.2,
			"latch_duration": 1.85,
			"tug_force": 38.0,
			"hit_radius": 1.0,
		})

	# 2. 8 Archangel Patrol Guards (robed mustard angels with glowing golden spears)
	var angel_ts := progressive_ts(8, 0.14, 0.89, 1.70, 11024)
	for j in range(angel_ts.size()):
		var z := _nudge_z_outside_chasms(Z_START - angel_ts[j] * total_length, 6.0)
		var side := 1.0 if (j % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(x_max * 0.25, x_max * 0.85)
		spawn_themed_patrol(z, x_off, _create_archangel_patrol_visual(), {
			"name": "Archangel Guard",
			"patrol_radius": 4.4,
			"move_speed": 2.95 + float(j % 3) * 0.16,
			"knockback_impulse": 21.0,
			"hit_radius": 1.55,
			"cooldown": 2.35,
		})

	var placed_obstacle_zs: Array[float] = []

	# 3. 10 Seraphim Halo Sweepers (SWEEPER_BAR — spinning golden rings of wings & halos)
	var sweeper_ts := progressive_ts(10, 0.09, 0.89, 1.60, 11035)
	for k in range(sweeper_ts.size()):
		var z := _resolve_spaced_z(Z_START - sweeper_ts[k] * total_length, placed_obstacle_zs, 6.8)
		placed_obstacle_zs.append(z)
		var side := -1.0 if (k % 2 == 0) else 1.0
		var x_off := side * rng.randf_range(0.2, x_max * 0.42)
		spawn_themed_obstacle(z, x_off, _create_seraphim_halo_sweeper_visual(), {
			"kind": ThemedObstacleScript.ObstacleKind.SWEEPER_BAR,
			"speed": 1.75 + float(k % 3) * 0.18,
			"zone_radius": 2.9,
			"knock_impulse": 16.5,
		})

	# 4. 8 Celestial Trumpet Vortex Launchers (GEYSER_BOUNCE — punishing heavenly sky-blasts!)
	var trumpet_ts: Array[float] = [0.12, 0.28, 0.35, 0.49, 0.59, 0.72, 0.81, 0.895]
	for ti in range(trumpet_ts.size()):
		var raw_tz := _nudge_z_outside_chasms(Z_START - trumpet_ts[ti] * total_length, 6.0)
		var z := _resolve_spaced_z(raw_tz, placed_obstacle_zs, 6.2)
		placed_obstacle_zs.append(z)
		var is_center := (ti % 2 == 0)
		var push_dir := Vector3(0.0, 0.14, -1.0) if is_center else Vector3(1.0 if (ti % 4 == 1) else -1.0, 0.10, -0.25)
		var x_off := 0.0 if is_center else (-1.1 if push_dir.x > 0.0 else 1.1)
		spawn_themed_obstacle(z, x_off, _create_celestial_trumpet_visual(push_dir), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.55,
			"zone_radius": 3.0,
			"knock_impulse": 32.0 if is_center else 30.0,
		})

	# 5. 10 Mustard Cloud-Burst Geysers (GEYSER_BOUNCE)
	var geyser_ts := progressive_ts(10, 0.10, 0.89, 1.55, 11056)
	for g in range(geyser_ts.size()):
		var z := _resolve_spaced_z(Z_START - geyser_ts[g] * total_length, placed_obstacle_zs, 6.4)
		placed_obstacle_zs.append(z)
		var side := 1.0 if (g % 2 == 0) else -1.0
		var x_off := side * rng.randf_range(x_max * 0.18, x_max * 0.82)
		spawn_themed_obstacle(z, x_off, _create_mustard_cloud_geyser_visual(), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.85,
			"zone_radius": 2.45,
			"knock_impulse": 18.0,
		})

	# 6. 3 Mustard Marble Breakable Gates paired with ED Pill pickups + 2 Narrow Pearly-Column Squeezes paired with Wank It pickups!
	_build_mustard_heaven_powerup_gauntlet()

	# 7. 7 Heavenly Mustard-Cloud Platformer Set-Pieces built into the 2 sheer cliff steps & 4 carved void gaps!
	_build_mustard_heaven_platformer_challenges(parent)


func _build_mustard_heaven_powerup_gauntlet() -> void:
	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.34, 0.14)
	var mat_mustard := make_mat(COL_RADIANT_MUSTARD, 0.22, 0.72, COL_AMBER_GLOW, 0.35)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.14, 0.45, COL_AMBER_GLOW, 1.85)

	# 6a. 3 Mustard Marble Breakable Gates paired with ED Pill pickups
	var gate_ts: Array[float] = [0.19, 0.515, 0.815]
	for gi in range(gate_ts.size()):
		var gz := _nudge_z_outside_chasms(Z_START - gate_ts[gi] * total_length, 6.0)
		var gsp := sample_spine(gz)
		var gcx := float(gsp["x"])
		var ghw := float(gsp["half_width"])
		var gy := sample_surface_y(gcx, gz)
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(gcx, gy, gz),
			maxf(3.8, ghw * 1.92),
			4.0,
			COL_IVORY_MARBLE,
			COL_RADIANT_MUSTARD,
			_player_node
		)
		if is_instance_valid(wall):
			wall.name = "MustardMarbleBreakableGate_%d" % (gi + 1)
			_terrain_toys.append(wall)
		# ED Pill pickup positioned downhill (+Z) on the approach so you power up & smash straight through!
		var pill_z := _nudge_z_outside_chasms(gz + 11.0, 6.0)
		var pill_x := 1.2 if (gi % 2 == 0) else -1.2
		spawn_ed_pill(pill_z, pill_x, 1.78, 16.0)

	# 6b. 2 Narrow Pearly-Column Squeezes paired with Wank It pickups
	var squeeze_ts: Array[float] = [0.295, 0.710]
	for si in range(squeeze_ts.size()):
		var sz := _nudge_z_outside_chasms(Z_START - squeeze_ts[si] * total_length, 6.0)
		var ssp := sample_spine(sz)
		var scx := float(ssp["x"])
		var shw := float(ssp["half_width"])
		var gap_half := 1.55  # 3.1m pearly-column squeeze — crisp & smooth after Wank It shrink!
		var block_w := maxf(1.4, (shw + 1.3) - gap_half)
		var block_off := gap_half + block_w * 0.5
		for side: float in [-1.0, 1.0]:
			var bx := scx + side * block_off
			var bgy := sample_surface_y(bx, sz)
			var wall_h := 3.9
			add_box(
				_hazards_root,
				Vector3(bx, bgy + wall_h * 0.5 - 0.5, sz),
				Vector3(block_w, wall_h, 3.6),
				mat_marble,
				Vector3.ZERO,
				true
			)
			# Ornate pearly-mustard Corinthian framing columns on the squeeze jaws
			var inner_x := scx + side * (gap_half + 0.16)
			var inner_gy := sample_surface_y(inner_x, sz)
			add_fluted_column(_hazards_root, Vector3(inner_x, inner_gy + 2.3, sz + 1.35), 0.36, 4.6, mat_marble, 12, Vector3.ZERO, "stone")
			add_fluted_column(_hazards_root, Vector3(inner_x, inner_gy + 2.3, sz - 1.35), 0.36, 4.6, mat_marble, 12, Vector3.ZERO, "stone")
			add_beveled_box(_hazards_root, Vector3(inner_x, inner_gy + 4.75, sz), Vector3(0.95, 0.42, 3.5), mat_mustard, Vector3.ZERO, 0.08, "metal")
			add_sphere(_hazards_root, Vector3(inner_x, inner_gy + 5.35, sz), 0.34, mat_glow)
		# Wank It pickup right before each Pearly-Column Squeeze
		var wank_z := _nudge_z_outside_chasms(sz + 10.5, 6.0)
		spawn_wank_it(wank_z, 0.0, 0.48, 15.0)


func _build_mustard_heaven_platformer_challenges(parent: Node3D) -> void:
	## All 7 Heavenly Mustard-Cloud platformer set-pieces are built directly into
	## the 2 REAL sheer vertical cliff steps (t=0.23, t=0.56), 4 TRUE carved void
	## gaps (t=0.370..0.406, 0.435..0.469, 0.610..0.646, 0.745..0.781), and the
	## final Overhead Golden Censer Pendulum Arch at t=0.875 right before Mustard Mary!
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.23, +6.5m) — Golden Mustard-Cloud Vertical Elevator!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.23 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.5, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.6, -1.0, "SHEER CLOUD TIER AHEAD!\nRIDE THE GOLDEN MUSTARD-CLOUD ELEVATOR UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("mustard_heaven", elev_deck_size),
		{
			"name": "MustardCloudElevator",
			"speed": 2.0,
			"pause_sec": 1.05,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.370..0.406, 16.56m heavenly sky abyss)
	#    2-Deck Opposite-Phase Lateral Mustard-Cloud Shuttles (at 32% & 68%)
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.370 * total_length
	var vg1_z_end := Z_START - 0.406 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "CELESTIAL CLOUD ABYSS!\nRIDE THE GLIDING MUSTARD-CLOUD SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("mustard_heaven", shut_size),
		{
			"name": "MustardCloudShuttle_1",
			"speed": 1.45,
			"pause_sec": 0.85,
			"phase": 0.0,
		}
	))

	var shut2_z := lerpf(vg1_z_start, vg1_z_end, 0.68)
	var shut2_sp := sample_spine(shut2_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut2_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.68) + 0.12, shut2_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("mustard_heaven", shut_size),
		{
			"name": "MustardCloudShuttle_2",
			"speed": 1.45,
			"pause_sec": 0.85,
			"phase": 4.71,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.435..0.469, 15.64m heavenly sky abyss)
	#    Horizontal Golden Halo Cloud-Carousel Orbiter (4 decks, r=5.4)
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.435 * total_length
	var vg2_z_end := Z_START - 0.469 * total_length
	var vg2_mid_z := (vg2_z_start + vg2_z_end) * 0.5
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var vg2_mid_sp := sample_spine(vg2_mid_z)
	var orb_deck_size := Vector3(4.6, 0.55, 4.6)
	place_plat_sign.call(vg2_z_start + 5.2, -1.0, "GOLDEN HALO CAROUSEL!\nSTEP ONTO THE ORBITING MUSTARD CLOUDS!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(float(vg2_mid_sp["x"]), (vg2_y_start + vg2_y_end) * 0.5 + 0.14, vg2_mid_z),
		5.4,
		4,
		orb_deck_size,
		func(_idx: int) -> Node3D:
			return PlatformThemeFactory.make_deck_visual("mustard_heaven", orb_deck_size),
		{
			"name": "MustardHaloCarouselOrbiter",
			"vertical_wheel": false,
			"speed": 0.72,
			"individual_spin_speed": 0.55,
		}
	))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.56, +6.8m)
	#    Twin Heavenly Mustard-Cloud Spring-Pads at the cliff base!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.56 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "HEAVENLY CLOUD WALL!\nBOUNCE OFF A MUSTARD-CLOUD SPRING-PAD!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.5, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("mustard_heaven", 2.2),
			{
				"name": "MustardCloudSpringPad_%d" % (s_i + 1),
				"callout": "HEAVENLY CLOUD LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.610..0.646, 16.56m heavenly sky abyss)
	#    2 Living Mustard-Cherub NPC-Carried Cloud Platforms (at 32% & 68%)
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.610 * total_length
	var vg3_z_end := Z_START - 0.646 * total_length
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var cherub_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg3_z_start + 5.2, -1.0, "SERAPHIM SKY CHASM!\nHOP ABOARD THE MUSTARD-CHERUB CARRIERS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg3_z_start, vg3_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg3_y_start, vg3_y_end, frac) + 0.12, cz),
			2.8,
			cherub_deck,
			PlatformThemeFactory.make_npc_carrier_visual("mustard_heaven", cherub_deck),
			{
				"name": "MustardCherubCarrier_%d" % (c_i + 1),
				"speed": 1.40,
				"pause_sec": 0.80,
				"phase": 0.0 if c_i == 0 else 4.80,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.745..0.781, 16.56m heavenly sky abyss)
	#    4-Block Heavenly Rhythm Phase-Cloud Bridge (Group A 0 / Group B 1)
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.745 * total_length
	var vg4_z_end := Z_START - 0.781 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var phase_size := Vector3(5.0, 0.55, 4.4)
	var phase_fracs: Array[float] = [0.20, 0.40, 0.60, 0.80]
	var phase_x_offs: Array[float] = [-0.65, 0.65, -0.65, 0.65]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "CELESTIAL RHYTHM BRIDGE!\nFOLLOW THE ALTERNATING GOLDEN BEAT!")

	for p_idx in range(phase_fracs.size()):
		var frac := phase_fracs[p_idx]
		var pz := lerpf(vg4_z_start, vg4_z_end, frac)
		var psp := sample_spine(pz)
		var px := float(psp["x"]) + phase_x_offs[p_idx]
		var py := lerpf(vg4_y_start, vg4_y_end, frac) + 0.12
		register_moving_platform(MovingPlatformKit.spawn_phase_block(
			_hazards_root,
			Vector3(px, py, pz),
			phase_size,
			PlatformThemeFactory.make_deck_visual("mustard_heaven", phase_size),
			{
				"name": "MustardRhythmPhaseCloud_%d" % (p_idx + 1),
				"group_idx": p_idx % 2,
				"beat_period": 2.5,
				"warn_window": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 7. FINAL GAUNTLET (t = 0.875, solid ground before Mustard Mary's Summit)
	#    Overhead Golden Halo Censer Pendulum suspended from a Celestial Arch!
	# -------------------------------------------------------------------------
	var pend_z := Z_START - 0.875 * total_length
	var pend_sp := sample_spine(pend_z)
	var pend_cx := float(pend_sp["x"])
	var pend_hw := float(pend_sp["half_width"])
	var pend_ground_y := sample_surface_y(pend_cx, pend_z)
	var pend_arm_len := 6.2
	var pend_bob_r := 1.15
	var pend_pivot_y := pend_ground_y + pend_arm_len + 1.25
	place_plat_sign.call(pend_z + 6.0, -1.0, "GOLDEN HALO CENSER!\nTIME YOUR DASH UNDER THE FINAL ARCH!")

	# Ornate celestial archway framing the overhead swinging censer
	var mat_arch_marble := make_mat(COL_IVORY_MARBLE, 0.34, 0.14)
	var mat_arch_gold := make_mat(COL_RADIANT_MUSTARD, 0.22, 0.72, COL_AMBER_GLOW, 0.32)
	var arch_span_half := pend_hw + 1.8
	for a_side: float in [-1.0, 1.0]:
		var ax := pend_cx + a_side * arch_span_half
		var a_bot := sample_surface_y(ax, pend_z) - 1.2
		var a_h := maxf(6.0, pend_pivot_y - a_bot)
		add_fluted_column(_hazards_root, Vector3(ax, (a_bot + pend_pivot_y) * 0.5, pend_z), 0.72, a_h, mat_arch_marble, 12, Vector3.ZERO, "stone")
		add_beveled_box(_hazards_root, Vector3(ax, pend_pivot_y + 0.35, pend_z), Vector3(1.65, 0.65, 1.65), mat_arch_gold, Vector3.ZERO, 0.12, "metal")
	add_beveled_box(_hazards_root, Vector3(pend_cx, pend_pivot_y + 0.45, pend_z), Vector3(arch_span_half * 2.0 + 1.2, 0.75, 1.25), mat_arch_gold, Vector3.ZERO, 0.12, "metal")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_cx, pend_pivot_y, pend_z),
		pend_arm_len,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("mustard_heaven", pend_arm_len, pend_bob_r),
		{
			"name": "MustardGoldenCenserPendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 52.0,
			"speed": 1.85,
			"knock_speed": 14.0,
			"hit_cooldown": 1.0,
		}
	))


# ==============================================================================
#  ENEMY & OBSTACLE VISUAL BUILDERS
# ==============================================================================

func _create_golden_cherub_biter_visual() -> Node3D:
	# Cute winged mustard cherub with glowing halo that swoops and latches onto the player!
	var root := Node3D.new()
	root.name = "GoldenCherubBiter"
	var mat_body := make_mat(COL_RADIANT_MUSTARD, 0.34, 0.25, COL_AMBER_GLOW, 0.22)
	var mat_skin := make_mat(Color(1.0, 0.90, 0.72), 0.52, 0.04)
	var mat_wing := make_mat(COL_HONEY_CLOUD, 0.32, 0.10, Color(1.0, 0.95, 0.72), 0.42)
	var mat_halo := make_mat(COL_AMBER_GLOW, 0.14, 0.72, COL_AMBER_GLOW, 2.2)
	var mat_eye := make_mat(Color(0.22, 0.12, 0.02), 0.15, 0.12)

	add_sphere(root, Vector3(0.0, 0.52, 0.0), 0.32, mat_body, Vector3(0.95, 1.05, 0.95))
	add_sphere(root, Vector3(0.0, 0.96, 0.05), 0.26, mat_skin)
	add_sphere(root, Vector3(-0.10, 0.98, 0.28), 0.048, mat_eye)
	add_sphere(root, Vector3(0.10, 0.98, 0.28), 0.048, mat_eye)
	for s: float in [-1.0, 1.0]:
		add_capsule(root, Vector3(s * 0.42, 0.72, -0.14), 0.13, 0.52, mat_wing, Vector3(12.0, s * -18.0, s * -38.0))
	add_torus(root, Vector3(0.0, 1.38, 0.04), 0.26, 0.045, mat_halo, Vector3(8.0, 0.0, 0.0), "metal")
	return root


func _create_archangel_patrol_visual() -> Node3D:
	# Robed mustard Archangel Guard with sweeping golden wings, radiant halo & glowing spear
	var root := Node3D.new()
	root.name = "ArchangelPatrolGuard"
	var mat_robe := make_mat(COL_RADIANT_MUSTARD, 0.36, 0.28, COL_DIJON_GOLD, 0.18)
	var mat_armor := make_mat(COL_DIJON_GOLD, 0.22, 0.82, COL_AMBER_GLOW, 0.28)
	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.38, 0.12)
	var mat_wing := make_mat(COL_HONEY_CLOUD, 0.30, 0.15, Color(1.0, 0.94, 0.72), 0.48)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.12, 0.55, COL_AMBER_GLOW, 2.35)

	# Flowing mustard-gold robe resting cleanly at y = 0.0
	add_cylinder(root, Vector3(0.0, 0.65, 0.0), 0.34, 0.58, 1.30, mat_robe)
	# Gilded dijon breastplate & shoulder pauldrons
	add_beveled_box(root, Vector3(0.0, 1.52, 0.0), Vector3(0.86, 0.74, 0.50), mat_armor, Vector3.ZERO, 0.09, "metal")
	add_sphere(root, Vector3(-0.56, 1.76, 0.0), 0.24, mat_armor)
	add_sphere(root, Vector3(0.56, 1.76, 0.0), 0.24, mat_armor)
	# Serene ivory-gold helm + glowing eyes + radiant floating halo
	add_sphere(root, Vector3(0.0, 2.16, 0.02), 0.28, mat_marble)
	add_sphere(root, Vector3(-0.10, 2.18, 0.26), 0.055, mat_glow)
	add_sphere(root, Vector3(0.10, 2.18, 0.26), 0.055, mat_glow)
	add_torus(root, Vector3(0.0, 2.66, 0.02), 0.42, 0.06, mat_glow, Vector3(6.0, 0.0, 0.0), "metal")
	# Sweeping archangel wings
	for s: float in [-1.0, 1.0]:
		add_capsule(root, Vector3(s * 0.92, 1.72, -0.32), 0.22, 1.35, mat_wing, Vector3(14.0, s * -22.0, s * -34.0))
		add_capsule(root, Vector3(s * 0.68, 1.32, -0.36), 0.16, 0.92, mat_wing, Vector3(16.0, s * -14.0, s * -22.0))
	# Radiant golden spear held in right hand
	add_cylinder(root, Vector3(0.74, 1.58, 0.28), 0.045, 0.055, 2.45, mat_armor, Vector3(22.0, 0.0, -6.0))
	add_prism(root, Vector3(0.82, 2.75, 0.72), Vector3(0.32, 0.72, 0.14), mat_glow, Vector3(22.0, 0.0, -6.0))
	return root


func _create_seraphim_halo_sweeper_visual() -> Node3D:
	# Spinning golden rings of seraphim wings & radiant halos
	var root := Node3D.new()
	root.name = "SeraphimHaloSweeper"
	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.34, 0.14)
	var mat_gold := make_mat(COL_RADIANT_MUSTARD, 0.20, 0.80, COL_AMBER_GLOW, 0.55)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.12, 0.40, COL_AMBER_GLOW, 2.1)
	var mat_wing := make_mat(COL_HONEY_CLOUD, 0.30, 0.12, Color(1.0, 0.94, 0.70), 0.48)

	add_fluted_column(root, Vector3(0.0, 0.56, 0.0), 0.48, 1.25, mat_marble, 12, Vector3.ZERO, "stone")
	add_torus(root, Vector3(0.0, 1.24, 0.0), 0.62, 0.10, mat_gold, Vector3.ZERO, "metal")
	add_sphere(root, Vector3(0.0, 1.58, 0.0), 0.32, mat_glow)
	# Sweeping golden halo-wing arms
	add_beveled_box(root, Vector3(0.0, 1.05, 0.0), Vector3(6.0, 0.24, 0.38), mat_gold, Vector3.ZERO, 0.06, "metal")
	for s: float in [-1.0, 1.0]:
		add_torus(root, Vector3(s * 2.85, 1.08, 0.0), 0.55, 0.09, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
		add_capsule(root, Vector3(s * 1.95, 1.22, 0.0), 0.18, 0.95, mat_wing, Vector3(0.0, 0.0, s * -68.0))
	return root


func _create_celestial_trumpet_visual(push_dir: Vector3) -> Node3D:
	# Gleaming golden heavenly trumpet blasting shimmering amber wind-rings
	var root := Node3D.new()
	root.name = "CelestialTrumpetWindConveyor"
	var mat_gold := make_mat(COL_RADIANT_MUSTARD, 0.18, 0.84, COL_AMBER_GLOW, 0.55)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.12, 0.30, COL_AMBER_GLOW, 1.95, 0.78)
	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.78, 0.04, Color(1.0, 0.94, 0.72), 0.24)

	var dir_xz := Vector2(push_dir.x, push_dir.z)
	var yaw := rad_to_deg(atan2(dir_xz.x, dir_xz.y)) if dir_xz.length_squared() > 0.001 else 180.0
	root.rotation_degrees = Vector3(0.0, yaw, 0.0)

	# Cloud pedestal + gleaming golden celestial horn oriented along local +Z
	add_sphere(root, Vector3(0.0, 0.25, -0.8), 0.65, mat_cloud, Vector3(1.25, 0.65, 1.25))
	add_cylinder(root, Vector3(0.0, 1.05, -0.55), 0.08, 0.16, 1.55, mat_gold, Vector3(90.0, 0.0, 0.0))
	add_cylinder(root, Vector3(0.0, 1.05, 0.45), 0.16, 0.52, 0.65, mat_gold, Vector3(90.0, 0.0, 0.0))
	# Radiating golden sound/wind blast rings ahead of the trumpet bell
	add_torus(root, Vector3(0.0, 1.05, 1.15), 0.68, 0.08, mat_glow, Vector3(90.0, 0.0, 0.0), "rune")
	add_torus(root, Vector3(0.0, 1.05, 1.85), 0.98, 0.07, mat_glow, Vector3(90.0, 0.0, 0.0), "rune")
	return root


func _create_mustard_cloud_geyser_visual() -> Node3D:
	# Billowing golden mustard cloud-burst geyser
	var root := Node3D.new()
	root.name = "MustardCloudBurstGeyser"
	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.78, 0.04, Color(1.0, 0.93, 0.68), 0.24)
	var mat_gold := make_mat(COL_RADIANT_MUSTARD, 0.18, 0.65, COL_AMBER_GLOW, 1.45)
	var mat_plume := make_mat(COL_AMBER_GLOW, 0.16, 0.18, COL_AMBER_GLOW, 1.75, 0.72)

	add_sphere(root, Vector3(0.0, 0.22, 0.0), 1.35, mat_cloud, Vector3(1.25, 0.42, 1.25))
	add_torus(root, Vector3(0.0, 0.36, 0.0), 1.20, 0.11, mat_gold, Vector3.ZERO, "rune")
	add_torus(root, Vector3(0.0, 0.78, 0.0), 0.88, 0.085, mat_plume, Vector3.ZERO, "rune")
	add_cylinder(root, Vector3(0.0, 1.05, 0.0), 0.42, 0.24, 1.85, mat_plume)
	return root


# ==============================================================================
#  AMBIANCE: GOLDEN MOTES, SUNBEAM STREAKS & HEAVENLY BEACON LIGHTS
# ==============================================================================

func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1a. Drifting radiant golden-mustard celestial motes
	ambiance.add_follow_particles({
		"name": "MustardHeavenGoldMotes",
		"shape": "sphere",
		"radius": 0.09,
		"additive": true,
		"emissive_boost": 1.65,
		"amount": 210,
		"lifetime": 5.0,
		"box_extents": Vector3(26.0, 15.0, 32.0),
		"offset": Vector3(0.0, 6.5, -10.0),
		"direction": Vector3(0.0, 0.75, -0.15),
		"spread": 70.0,
		"velocity_min": 0.7,
		"velocity_max": 2.3,
		"gravity": Vector3(0.0, 0.25, 0.0),
		"scale_min": 0.55,
		"scale_max": 1.55,
		"turbulence": 1.9,
		"turbulence_scale": 3.2,
		"color_start": Color(1.0, 0.94, 0.64, 0.0),
		"color_mid": Color(0.98, 0.82, 0.24, 0.92),
		"color_end": Color(1.0, 0.96, 0.78, 0.0),
	})

	# 1b. Ascending honey-gold celestial light streaks
	ambiance.add_follow_particles({
		"name": "MustardHeavenSunStreaks",
		"shape": "streak",
		"mesh_size": Vector3(0.055, 1.55, 0.055),
		"additive": true,
		"emissive_boost": 1.55,
		"amount": 150,
		"lifetime": 3.6,
		"box_extents": Vector3(28.0, 14.0, 34.0),
		"offset": Vector3(0.0, 5.5, -10.0),
		"direction": Vector3(0.0, 1.0, -0.08),
		"spread": 14.0,
		"velocity_min": 2.2,
		"velocity_max": 5.0,
		"gravity": Vector3(0.0, 0.55, 0.0),
		"scale_min": 0.70,
		"scale_max": 1.50,
		"turbulence": 1.1,
		"turbulence_scale": 3.6,
		"color_start": Color(1.0, 0.92, 0.55, 0.0),
		"color_mid": Color(0.96, 0.78, 0.20, 0.78),
		"color_end": Color(1.0, 0.95, 0.72, 0.0),
	})

	# 2. 18 warm golden-mustard & amber-ivory heavenly accent lights
	var palette: Array[Color] = [
		COL_RADIANT_MUSTARD,
		COL_AMBER_GLOW,
		COL_HONEY_CLOUD,
	]
	var beacon_ts: Array[float] = [
		0.03, 0.10, 0.16, 0.23, 0.30, 0.33, 0.41, 0.50, 0.58,
		0.64, 0.68, 0.75, 0.81, 0.85, 0.91, 0.96,
	]
	var milestone_set: Array[float] = [0.16, 0.33, 0.50, 0.68, 0.85]
	var edge_ox := path_half_width + 2.4

	for i in range(beacon_ts.size()):
		var t_val := beacon_ts[i]
		var z := Z_START - t_val * total_length
		var sp := sample_spine(z)
		var is_milestone := false
		for mt in milestone_set:
			if absf(t_val - mt) < 0.005:
				is_milestone = true
				break
		var side := 0.0 if is_milestone else (1.0 if (i % 2 == 0) else -1.0)
		var lx := float(sp["x"]) + side * edge_ox
		var base_y := float(sp["y"]) if is_milestone else sample_surface_y(lx, z)
		var ly := base_y + (9.0 if is_milestone else 5.6)
		var col := palette[i % palette.size()]
		ambiance.add_accent_light(
			Vector3(lx, ly, z),
			col,
			9.5 if is_milestone else 7.4,
			30.0 if is_milestone else 24.0,
			0.54 if is_milestone else 0.38,
			1.8 + float(i % 4) * 0.35
		)

	# Radiant golden beacon bathing Mustard Mary's Summit Altar
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 9.5, -9.0),
		COL_AMBER_GLOW,
		14.0,
		42.0,
		0.78,
		1.4
	)
	ambiance.add_accent_light(
		_summit_pos + Vector3(0.0, 4.2, -9.0),
		COL_HONEY_CLOUD,
		9.5,
		28.0,
		0.46,
		2.1
	)


# ==============================================================================
#  SUMMIT SANCTUARY — MUSTARD MARY & HEAVENLY ASCENT SEQUENCE
# ==============================================================================

func _build_mustard_mary_summit_sanctuary() -> void:
	_mustard_mary_home_pos = _summit_pos + Vector3(0.0, 0.0, -9.0)

	var mat_marble := make_mat(COL_IVORY_MARBLE, 0.30, 0.16)
	var mat_mustard := make_mat(COL_RADIANT_MUSTARD, 0.24, 0.56, COL_AMBER_GLOW, 0.35)
	var mat_dijon := make_mat(COL_DIJON_GOLD, 0.26, 0.68, COL_DIJON_GOLD, 0.22)
	var mat_veil := make_mat(Color(0.98, 0.86, 0.34), 0.34, 0.28, COL_AMBER_GLOW, 0.32)
	var mat_skin := make_mat(Color(1.0, 0.92, 0.76), 0.48, 0.04)
	var mat_glow := make_mat(COL_AMBER_GLOW, 0.10, 0.45, COL_AMBER_GLOW, 2.35)
	var mat_cloud := make_mat(COL_HONEY_CLOUD, 0.84, 0.02, Color(1.0, 0.93, 0.66), 0.24)
	var mat_gold_puff := make_mat(Color(0.96, 0.82, 0.32), 0.80, 0.04, Color(0.98, 0.82, 0.24), 0.28)
	var mat_eye := make_mat(Color(0.24, 0.15, 0.03), 0.16, 0.14)

	# 1. Stationary Celestial Altar & Cloud Sanctuary Ring surrounding Mustard Mary
	var altar := Node3D.new()
	altar.name = "MustardMarySummitAltar"
	altar.position = _mustard_mary_home_pos
	_course_root.add_child(altar)

	# Glowing circular marble-gold dais
	add_cylinder(altar, Vector3(0.0, 0.18, 0.0), 3.6, 4.1, 0.36, mat_marble)
	add_torus(altar, Vector3(0.0, 0.38, 0.0), 3.75, 0.16, mat_glow, Vector3.ZERO, "metal")
	# Encircling mustard clouds & golden sanctuary columns behind the altar
	for ci in range(6):
		var ang := (float(ci) / 6.0) * TAU
		var cx := cos(ang) * 7.8
		var cz := sin(ang) * 7.8
		_add_mustard_cloud_cluster(altar, Vector3(cx, -0.9, cz), 1.35, mat_cloud, mat_gold_puff, 13000 + ci)
	for s: float in [-1.0, 1.0]:
		add_fluted_column(altar, Vector3(s * 6.4, 5.2, -5.2), 0.82, 10.6, mat_marble, 14, Vector3.ZERO, "stone")
		add_ornate_dome(altar, Vector3(s * 6.4, 10.7, -5.2), 1.45, 1.85, mat_mustard, 12, "metal")
		add_sphere(altar, Vector3(s * 6.4, 12.85, -5.2), 0.42, mat_glow)
	add_curved_arch(altar, Vector3(0.0, 10.6, -5.2), 13.0, 4.4, 1.05, 1.45, mat_mustard, Vector3.ZERO, "metal")
	# Radiant golden sun-beam rising behind the altar
	add_cylinder(altar, Vector3(0.0, 32.0, -5.2), 1.0, 2.4, 58.0, make_mat(COL_AMBER_GLOW, 0.15, 0.10, COL_AMBER_GLOW, 1.45, 0.32))

	# 2. Sculpted MUSTARD MARY (lifts cleanly into the golden mustard sky with the player on her back!)
	_mustard_mary_root = Node3D.new()
	_mustard_mary_root.name = "MustardMary"
	_mustard_mary_root.position = _mustard_mary_home_pos
	_course_root.add_child(_mustard_mary_root)

	# Creamy mustard cloud pedestal beneath Mustard Mary's feet (rises with her!)
	add_sphere(_mustard_mary_root, Vector3(0.0, 0.42, 0.0), 1.15, mat_cloud, Vector3(1.35, 0.52, 1.25))
	add_sphere(_mustard_mary_root, Vector3(-0.92, 0.34, 0.25), 0.72, mat_gold_puff, Vector3(1.1, 0.55, 1.1))
	add_sphere(_mustard_mary_root, Vector3(0.92, 0.34, -0.20), 0.72, mat_gold_puff, Vector3(1.1, 0.55, 1.1))

	# Flowing mustard-gold gown & dijon-gold mantle
	add_cylinder(_mustard_mary_root, Vector3(0.0, 2.05, 0.0), 0.52, 1.18, 3.15, mat_mustard)
	add_cylinder(_mustard_mary_root, Vector3(0.0, 2.30, -0.18), 0.62, 1.28, 2.95, mat_dijon)
	add_torus(_mustard_mary_root, Vector3(0.0, 2.38, 0.0), 0.68, 0.09, mat_glow, Vector3.ZERO, "metal")

	# Graceful outstretched welcoming arms (+Z facing the approaching climber)
	for s: float in [-1.0, 1.0]:
		add_capsule(_mustard_mary_root, Vector3(s * 1.18, 3.15, 0.36), 0.22, 1.42, mat_mustard, Vector3(32.0, s * -18.0, s * -58.0))
		add_sphere(_mustard_mary_root, Vector3(s * 1.82, 3.38, 0.66), 0.19, mat_skin)

	# Serene face, flowing golden-mustard veil & radiant golden halo
	add_sphere(_mustard_mary_root, Vector3(0.0, 4.02, 0.06), 0.46, mat_skin)
	add_sphere(_mustard_mary_root, Vector3(-0.15, 4.06, 0.46), 0.055, mat_eye)
	add_sphere(_mustard_mary_root, Vector3(0.15, 4.06, 0.46), 0.055, mat_eye)
	# Flowing veil framing her head and cascading down her shoulders
	add_sphere(_mustard_mary_root, Vector3(0.0, 4.18, -0.08), 0.56, mat_veil, Vector3(1.08, 1.04, 1.08))
	add_capsule(_mustard_mary_root, Vector3(-0.48, 3.45, -0.12), 0.24, 1.55, mat_veil, Vector3(6.0, 0.0, 12.0))
	add_capsule(_mustard_mary_root, Vector3(0.48, 3.45, -0.12), 0.24, 1.55, mat_veil, Vector3(6.0, 0.0, -12.0))
	add_beveled_box(_mustard_mary_root, Vector3(0.0, 2.85, -0.58), Vector3(1.32, 2.55, 0.24), mat_veil, Vector3(8.0, 0.0, 0.0), 0.08, "cloth")

	# Radiant golden halo behind & above Mustard Mary's head
	_mustard_mary_halo = Node3D.new()
	_mustard_mary_halo.name = "MustardMaryHalo"
	_mustard_mary_halo.position = Vector3(0.0, 4.32, -0.34)
	_mustard_mary_root.add_child(_mustard_mary_halo)
	add_torus(_mustard_mary_halo, Vector3.ZERO, 1.12, 0.13, mat_glow, Vector3(90.0, 0.0, 0.0), "metal")
	add_torus(_mustard_mary_halo, Vector3.ZERO, 1.55, 0.075, mat_mustard, Vector3(90.0, 0.0, 0.0), "metal")
	for ray_i in range(8):
		var r_ang := float(ray_i) * (TAU / 8.0)
		add_prism(
			_mustard_mary_halo,
			Vector3(cos(r_ang) * 1.85, sin(r_ang) * 1.85, 0.0),
			Vector3(0.24, 0.62, 0.10),
			mat_glow,
			Vector3(0.0, 0.0, rad_to_deg(r_ang) - 90.0)
		)

	# Back mount socket where the player clings onto Mustard Mary's back during the ascent!
	_mustard_mary_back_socket = Node3D.new()
	_mustard_mary_back_socket.name = "BackMountSocket"
	_mustard_mary_back_socket.position = Vector3(0.0, 3.05, -0.92)
	_mustard_mary_root.add_child(_mustard_mary_back_socket)

	# Floating 3D prompt label above Mustard Mary
	_mustard_mary_label = Label3D.new()
	_mustard_mary_label.name = "MustardMaryLabel"
	_mustard_mary_label.text = "MUSTARD MARY\nCLIMB ONTO HER BACK TO ASCEND"
	_mustard_mary_label.position = Vector3(0.0, 6.45, 0.0)
	_mustard_mary_label.pixel_size = 0.012
	_mustard_mary_label.font_size = 54
	_mustard_mary_label.outline_size = 14
	_mustard_mary_label.modulate = Color(1.0, 0.94, 0.56)
	_mustard_mary_label.outline_modulate = Color(0.32, 0.20, 0.02)
	_mustard_mary_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mustard_mary_label.no_depth_test = false
	_mustard_mary_root.add_child(_mustard_mary_label)


func _on_summit_area_body_entered(body: Node3D) -> void:
	# Override base summit handler: do NOT emit player_reached_summit prematurely!
	# Only begin the Mustard Mary ascent when the player reaches within 4.0m of Mustard Mary's altar.
	if _ascent_active or _ascent_completed or _summit_emitted:
		return
	if body != null and (body.collision_layer & 2) != 0 and is_instance_valid(_mustard_mary_root):
		if body.global_position.distance_to(_mustard_mary_home_pos) <= MUSTARD_MARY_MOUNT_RADIUS:
			_begin_mustard_mary_ascent()


func _process(delta: float) -> void:
	_anim_time += delta

	# Animate cascading mustard waterfalls (shimmering pulse + billowing mist splash puffs)
	for wf in _animated_waterfalls:
		var phase: float = float(wf["phase"])
		var shimmer := wf.get("shimmer") as Node3D
		var splash := wf.get("splash") as Node3D
		if is_instance_valid(shimmer):
			var wave := sin(_anim_time * 4.2 + phase)
			shimmer.position.y = float(wf["base_y"]) + wave * 0.28
			shimmer.scale.x = 1.0 + sin(_anim_time * 3.1 + phase) * 0.06
		if is_instance_valid(splash):
			var puff := 1.0 + sin(_anim_time * 3.6 + phase * 1.4) * 0.14
			splash.scale = Vector3(puff, 1.0 + cos(_anim_time * 2.9 + phase) * 0.12, puff)

	# Gently float & spin heavenly halos along the climb
	for h in _floating_halos:
		var node := h.get("node") as Node3D
		if is_instance_valid(node):
			var ph: float = float(h["phase"])
			node.position.y = float(h["base_y"]) + sin(_anim_time * 1.6 + ph) * 0.35
			node.rotation.y += delta * 0.55

	# Radiant rotation on Mustard Mary's halo
	if is_instance_valid(_mustard_mary_halo):
		_mustard_mary_halo.rotation.z += delta * (1.8 if _ascent_active else 0.45)


func _physics_process(delta: float) -> void:
	if _ascent_active:
		_update_mustard_mary_ascent(delta)
		return

	if _ascent_completed:
		return

	super._physics_process(delta)

	# Check proximity to Mustard Mary's summit altar (within 4.0m)
	if _player_node == null or not is_instance_valid(_player_node):
		return
	if _player_node.has_method("get_player_state") and int(_player_node.get_player_state()) != 0:
		return
	var torso := _player_node.get_node_or_null("Torso") as Node3D
	if not is_instance_valid(torso):
		return
	var torso_pos := torso.global_position
	if not torso_pos.is_finite():
		return
	var flat_dist := Vector2(torso_pos.x - _mustard_mary_home_pos.x, torso_pos.z - _mustard_mary_home_pos.z).length()
	var vert_diff := absf(torso_pos.y - (_mustard_mary_home_pos.y + 1.2))
	if flat_dist <= MUSTARD_MARY_MOUNT_RADIUS and vert_diff <= 4.2:
		_begin_mustard_mary_ascent()


func _begin_mustard_mary_ascent() -> void:
	if _ascent_active or _ascent_completed:
		return
	_ascent_active = true
	_ascent_timer = 0.0
	_off_path_emitted = false

	# Update label to celebrate the ascent
	if is_instance_valid(_mustard_mary_label):
		_mustard_mary_label.text = "ASCENDING INTO ETERNAL MUSTARD!"

	# Freeze & mount all player RigidBody3D limbs cleanly onto Mustard Mary's back socket
	_mounted_bodies.clear()
	_mounted_offsets.clear()
	if is_instance_valid(_player_node):
		if _player_node.has_method("hide_tether"):
			_player_node.hide_tether()
		var torso := _player_node.get_node_or_null("Torso") as RigidBody3D
		var torso_pos := torso.global_position if is_instance_valid(torso) else _mustard_mary_home_pos
		for body_name in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
			var rb := _player_node.get_node_or_null(body_name) as RigidBody3D
			if not is_instance_valid(rb):
				continue
			var rel := rb.global_position - torso_pos
			# Clamp extreme ragdoll stretch so the climber sits tidily on Mustard Mary's back
			if rel.length() > 3.2:
				rel = rel.normalized() * 3.2
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rb.freeze = true
			_mounted_bodies.append(rb)
			_mounted_offsets.append(rel)

	_ensure_ascent_fade_overlay()
	_sync_mounted_player_to_mary()


func _update_mustard_mary_ascent(delta: float) -> void:
	_ascent_timer += delta
	var u := clampf(_ascent_timer / ASCENT_DURATION, 0.0, 1.0)

	# Smooth accelerating heavenly lift high into the golden mustard sky
	if is_instance_valid(_mustard_mary_root):
		var lift_y := pow(u, 1.45) * 90.0
		var sway_x := sin(u * TAU * 1.2) * (1.2 * (1.0 - u * 0.5))
		_mustard_mary_root.position = _mustard_mary_home_pos + Vector3(sway_x, lift_y, -u * 6.0)
		_mustard_mary_root.rotation_degrees.y = sin(u * PI) * 14.0

	_sync_mounted_player_to_mary()

	# Smoothly fade full-screen overlay to rich golden mustard (100% opaque at u == 1.0)
	if is_instance_valid(_ascent_fade_rect):
		var fade_t := clampf((u - 0.18) / 0.82, 0.0, 1.0)
		var smooth_alpha := fade_t * fade_t * (3.0 - 2.0 * fade_t)
		_ascent_fade_rect.color = Color(MUSTARD_FADE_COLOR.r, MUSTARD_FADE_COLOR.g, MUSTARD_FADE_COLOR.b, smooth_alpha)

	if u >= 1.0:
		_ascent_active = false
		_ascent_completed = true
		_summit_emitted = true
		# Unfreeze player & remove our layer-120 fade overlay IMMEDIATELY so the Mustard Jesus
		# cutscene (which opens on full mustard and fades into the clouds) is 100% visible!
		_unfreeze_mounted_player_bodies()
		_cleanup_ascent_overlay()
		mustard_mary_ascent_completed.emit()


func _sync_mounted_player_to_mary() -> void:
	if not is_instance_valid(_mustard_mary_back_socket):
		return
	var socket_pos := _mustard_mary_back_socket.global_position
	for i in range(_mounted_bodies.size()):
		var rb := _mounted_bodies[i]
		if is_instance_valid(rb):
			rb.global_position = socket_pos + _mounted_offsets[i]
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO


func _ensure_ascent_fade_overlay() -> void:
	_cleanup_ascent_overlay()
	_ascent_fade_layer = CanvasLayer.new()
	_ascent_fade_layer.name = "MustardMaryAscentFadeLayer"
	_ascent_fade_layer.layer = 120
	add_child(_ascent_fade_layer)

	_ascent_fade_rect = ColorRect.new()
	_ascent_fade_rect.name = "MustardGoldenFade"
	_ascent_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ascent_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ascent_fade_rect.color = Color(MUSTARD_FADE_COLOR.r, MUSTARD_FADE_COLOR.g, MUSTARD_FADE_COLOR.b, 0.0)
	_ascent_fade_layer.add_child(_ascent_fade_rect)


func _unfreeze_mounted_player_bodies() -> void:
	for rb in _mounted_bodies:
		if is_instance_valid(rb):
			rb.freeze = false
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
	_mounted_bodies.clear()
	_mounted_offsets.clear()


func _cleanup_ascent_overlay() -> void:
	if is_instance_valid(_ascent_fade_layer):
		_ascent_fade_layer.queue_free()
	_ascent_fade_layer = null
	_ascent_fade_rect = null


func reset_course_state() -> void:
	_unfreeze_mounted_player_bodies()
	_cleanup_ascent_overlay()
	_ascent_active = false
	_ascent_completed = false
	_ascent_timer = 0.0
	if is_instance_valid(_mustard_mary_root):
		_mustard_mary_root.position = _mustard_mary_home_pos
		_mustard_mary_root.rotation_degrees = Vector3.ZERO
	if is_instance_valid(_mustard_mary_label):
		_mustard_mary_label.text = "MUSTARD MARY\nCLIMB ONTO HER BACK TO ASCEND"
	super.reset_course_state()


func _exit_tree() -> void:
	_unfreeze_mounted_player_bodies()
	_cleanup_ascent_overlay()
