extends "res://scenes/levels/sisyphus_level_base.gd"

## Level 1: San Francisco Endless Hill
## Lombard Street S-bends to Coit Tower — 560m of relentless 35% Bay Area asphalt,
## Painted Lady Victorians, cable-car tracks, Karl the Fog, Golden Gate vistas,
## and Sourdough Sam the Cable-Car Sea Lion cheering you upward!


static func get_level_info() -> Dictionary:
	return {
		"id": "san_francisco",
		"name": "1. San Francisco Endless Hill",
		"subtitle": "Lombard to Coit Tower — 560m of brutal 35% SF asphalt!",
		"mascot_name": "Sourdough Sam",
		"length_m": 560,
		"height_m": 185,
	}


func _build_level() -> void:
	build_long_hill({
		"length": 560.0,
		"height": 185.0,
		"half_width": 6.4,
		"friction": 0.9,
		"roughness": 0.86,
		"metallic": 0.04,
		"guard_curb_height": 0.36,
		"path_color": Color(0.22, 0.23, 0.26),
		"path_stripe_color": Color(0.96, 0.78, 0.16),
		"shoulder_color": Color(0.76, 0.75, 0.71),
		"slope_color": Color(0.46, 0.58, 0.42),
		"cliff_color": Color(0.56, 0.44, 0.36),
		"pad_color": Color(0.68, 0.66, 0.62),
		"summit_accent": Color(0.94, 0.87, 0.72),
		"mascot_accent": Color(0.88, 0.24, 0.18),
		"opening_sign": "SAN FRANCISCO — 35% GRADE!\nDRAG THAT LEG TO COIT TOWER!",
		"mascot_name": "Sourdough Sam",
		"mascot_bubble_height": 3.0,
		"milestones": [
			{
				"t": 0.15,
				"title": "15% — PIER 39 WARMUP",
				"sign_text": "THE BAY BREEZE BELIEVES IN YOU!\nWATCH THE CABLE CAR TRACKS!",
				"mascot_quote": "ARK ARK! YOU'RE HAULING THAT LEG LIKE A TRUE BAY LEGEND!",
				"cheer_quotes": [
					"ARK ARK! YOU'RE HAULING THAT LEG LIKE A TRUE BAY LEGEND!",
					"KEEP MOVING UP 1. SAN FRANCISCO ENDLESS HILL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"FRESH SOURDOUGH WAITS FOR CLIMBERS WHO DON'T ROLL BACK!",
					"EVEN THE PIER 39 SEA LIONS ARE GIVING YOU A STANDING OVATION!"
				],
			},
			{
				"t": 0.32,
				"title": "32% — LOMBARD SWITCHBACKS",
				"sign_text": "EIGHT CROOKED TURNS?\nTRY EIGHTY WITH A THIRD LEG!",
				"mascot_quote": "NICE TURN, CHAMP! EVEN THE TOURISTS STOPPED TAKING SELFIES!",
				"cheer_quotes": [
					"NICE TURN, CHAMP! EVEN THE TOURISTS STOPPED TAKING SELFIES!",
					"KEEP MOVING UP 1. SAN FRANCISCO ENDLESS HILL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"MIND THE HYDRANGEAS — THAT GIANT LEG HAS A WIDE TURNING RADIUS!",
					"CURB YOUR WHEELS AND HEAVE THAT MAGNIFICENT LIMB!"
				],
			},
			{
				"t": 0.5,
				"title": "50% — CHINATOWN GATE",
				"sign_text": "HALFWAY UP NOB HILL!\nSOURDOUGH FUEL WAITS ABOVE!",
				"mascot_quote": "HALFWAY THERE! YOUR CALVES ARE NOW OFFICIAL SAN FRANCISCO LANDMARKS!",
				"cheer_quotes": [
					"HALFWAY THERE! YOUR CALVES ARE NOW OFFICIAL SAN FRANCISCO LANDMARKS!",
					"KEEP MOVING UP 1. SAN FRANCISCO ENDLESS HILL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"FORTUNE COOKIE SAYS: GREAT GRIP BRINGS GLORIOUS SUMMIT!",
					"HALF A HILL BEHIND YOU, ONLY PURE BAY GLORY AHEAD!"
				],
			},
			{
				"t": 0.68,
				"title": "68% — CABLE CAR BARN",
				"sign_text": "THE RING-A-DING BELL\nTOLLS FOR YOUR GLORY!",
				"mascot_quote": "DING DING! NO TROLLEY NEEDED — YOU ARE PURE UNSTOPPABLE GRIT!",
				"cheer_quotes": [
					"DING DING! NO TROLLEY NEEDED — YOU ARE PURE UNSTOPPABLE GRIT!",
					"KEEP MOVING UP 1. SAN FRANCISCO ENDLESS HILL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"ALL ABOARD THE LEG EXPRESS — NEXT STOP, TELEGRAPH HILL!",
					"MY BRASS BELL IS RINGING DOUBLE TIME FOR THAT WHEELBARROW WORK!"
				],
			},
			{
				"t": 0.85,
				"title": "85% — RUSSIAN HILL STEEP",
				"sign_text": "31.5% GRADE?!\nSISYPHUS WOULD CRY HERE!",
				"mascot_quote": "ALMOST AT COIT TOWER! ONE MORE HEAVE PAST THE FOG LINE!",
				"cheer_quotes": [
					"ALMOST AT COIT TOWER! ONE MORE HEAVE PAST THE FOG LINE!",
					"KEEP MOVING UP 1. SAN FRANCISCO ENDLESS HILL!",
					"SISYPHUS NEVER QUIT — AND NEITHER WILL YOU!",
					"KARL THE FOG CAN'T HIDE YOUR LEGENDARY CLIMBING FORM!",
					"I CAN SEE COIT TOWER FROM HERE — DON'T LET GRAVITY WIN NOW!"
				],
			},
		],
		"summit_title": "COIT TOWER SUMMIT",
		"summit_sign_text": "TOP OF SAN FRANCISCO!\n185m OF PURE GRIT!",
		"summit_mascot_quote": "ARK ARK ARK! YOU CONQUERED THE STEEPEST STREET ON EARTH!",
		"boulder_ts": [0.24, 0.41, 0.59, 0.77, 0.92],
		"slip_ts": [0.20, 0.38, 0.56, 0.74, 0.89],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_01_san_francisco",
		"sky_energy": 1.06,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.28,
		"cloud_drift_speed": 0.0036,
		"cloud_lit_color": Color(1.0, 0.91, 0.76),
		"cloud_shadow_color": Color(0.36, 0.42, 0.52),
		"cloud_silver_lining": 0.95,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 14.5,
		"sun_disc_color": Color(1.0, 0.88, 0.66),
		"sun_disc_intensity": 2.45,
		"mie_intensity": 0.18,
		"horizon_haze_color": Color(0.92, 0.82, 0.70),
		"horizon_haze_strength": 0.22,
		"ground_mist_color": Color(0.88, 0.84, 0.78),
		"sky_top": Color(0.14, 0.42, 0.82),
		"sky_horizon": Color(0.94, 0.82, 0.68),
		"ground_bottom": Color(0.16, 0.28, 0.38),
		"ground_horizon": Color(0.76, 0.74, 0.70),
		"ambient_sky_contrib": 0.84,
		"ambient_color": Color(0.70, 0.72, 0.76),
		"ambient_energy": 0.76,
		"fog_enabled": true,
		"fog_color": Color(0.86, 0.82, 0.78),
		"fog_density": 0.0016,
		"fog_depth_begin": 85.0,
		"fog_depth_end": 580.0,
		"fog_aerial": 0.40,
		"sun_color": Color(1.0, 0.90, 0.74),
		"sun_energy": 1.48,
		"sun_rot_deg": Vector3(-24.0, 28.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.56,
		"glow_bloom": 0.16,
	})


func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 2.2) * 20.0 + sin(t * TAU * 0.7) * 8.0


func _eval_height_curve(t: float) -> float:
	return lerpf(t, pow(t, 1.18), 0.65)


func _create_mascot_visual(milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "SourdoughSam"

	var fur_dark := make_mat(Color(0.34, 0.22, 0.14), 0.52, 0.04)
	var fur_belly := make_mat(Color(0.56, 0.41, 0.28), 0.58, 0.02)
	var snout_mat := make_mat(Color(0.64, 0.49, 0.36), 0.55)
	var eye_mat := make_mat(Color(0.05, 0.05, 0.06), 0.12, 0.15)
	var whisker_mat := make_mat(Color(0.92, 0.89, 0.82), 0.45)
	var cap_red := make_mat(Color(0.86, 0.18, 0.14), 0.42, 0.05)
	var visor_mat := make_mat(Color(0.10, 0.10, 0.12), 0.20, 0.25)

	# Vary scarf accent & brass bell gleam per milestone for extra charm
	var scarf_palette: Array[Color] = [
		Color(0.96, 0.92, 0.82),
		Color(0.98, 0.80, 0.22),
		Color(0.24, 0.74, 0.52),
		Color(0.28, 0.62, 0.92),
		Color(0.94, 0.56, 0.22),
		Color(1.0, 0.88, 0.30),
	]
	var stripe_col: Color = scarf_palette[posmod(milestone_idx, scarf_palette.size())]
	var scarf_stripe := make_mat(stripe_col, 0.62)
	var bell_glow: float = 0.20 + float(clampi(milestone_idx, 1, 6)) * 0.14
	var brass_mat := make_mat(Color(0.96, 0.78, 0.26), 0.22, 0.85, Color(1.0, 0.84, 0.30), bell_glow)
	var handle_mat := make_mat(Color(0.32, 0.17, 0.09), 0.72)

	# 1-2. Splayed hind flippers resting flat at y = 0.0 (balancing upright!)
	add_sphere(root, Vector3(-0.24, 0.11, 0.12), 0.22, fur_dark, Vector3(0.95, 0.48, 1.45))
	add_sphere(root, Vector3(0.24, 0.11, 0.12), 0.22, fur_dark, Vector3(0.95, 0.48, 1.45))

	# 3. Curled tail balance prop behind
	add_sphere(root, Vector3(0.0, 0.22, -0.34), 0.20, fur_dark, Vector3(0.85, 0.72, 1.35))

	# 4-5. Sleek plump sea lion body + warm tan belly patch
	add_capsule(root, Vector3(0.0, 0.68, 0.0), 0.36, 1.05, fur_dark, Vector3(4.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.72, 0.20), 0.28, fur_belly, Vector3(0.86, 1.35, 0.68))

	# 6. Sleek tapered neck rising to head
	add_cylinder(root, Vector3(0.0, 1.28, 0.04), 0.21, 0.30, 0.46, fur_dark, Vector3(6.0, 0.0, 0.0))

	# 7-8. Expressive front flippers (left bracing hip, right raised with brass trolley bell!)
	add_capsule(root, Vector3(-0.42, 0.88, 0.10), 0.10, 0.56, fur_dark, Vector3(14.0, 0.0, 34.0))
	add_capsule(root, Vector3(0.42, 1.04, 0.18), 0.10, 0.58, fur_dark, Vector3(-28.0, 0.0, -48.0))

	# 9-11. Head, whiskered snout, and shiny black nose facing +Z
	add_sphere(root, Vector3(0.0, 1.66, 0.08), 0.26, fur_dark, Vector3(0.96, 0.96, 1.05))
	add_sphere(root, Vector3(0.0, 1.60, 0.30), 0.15, snout_mat, Vector3(1.12, 0.78, 1.10))
	add_sphere(root, Vector3(0.0, 1.66, 0.44), 0.058, eye_mat, Vector3(1.15, 0.85, 0.90))

	# 12-13. Cute round black eyes
	add_sphere(root, Vector3(-0.11, 1.74, 0.29), 0.048, eye_mat)
	add_sphere(root, Vector3(0.11, 1.74, 0.29), 0.048, eye_mat)

	# 14-15. Two pairs of jaunty whiskers crossing the snout
	add_box(root, Vector3(0.0, 1.61, 0.36), Vector3(0.56, 0.014, 0.014), whisker_mat, Vector3(0.0, 0.0, 7.0))
	add_box(root, Vector3(0.0, 1.56, 0.35), Vector3(0.52, 0.014, 0.014), whisker_mat, Vector3(0.0, 0.0, -8.0))

	# 16-18. Striped conductor scarf around neck + hanging striped tails
	add_cylinder(root, Vector3(0.0, 1.38, 0.06), 0.25, 0.27, 0.14, cap_red)
	add_box(root, Vector3(-0.14, 1.12, 0.29), Vector3(0.13, 0.40, 0.06), scarf_stripe, Vector3(-8.0, 0.0, 6.0))
	add_box(root, Vector3(-0.14, 1.06, 0.31), Vector3(0.135, 0.11, 0.065), cap_red, Vector3(-8.0, 0.0, 6.0))

	# 19-21. Bright red cable-car conductor cap + glossy visor + gold badge
	add_cylinder(root, Vector3(0.0, 1.94, 0.06), 0.25, 0.22, 0.20, cap_red, Vector3(-8.0, 0.0, 0.0))
	add_box(root, Vector3(0.0, 1.86, 0.27), Vector3(0.32, 0.038, 0.20), visor_mat, Vector3(10.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 1.96, 0.28), 0.055, brass_mat, Vector3(1.1, 1.1, 0.5))

	# 22-23. Gleaming brass trolley bell held aloft in right flipper
	add_cylinder(root, Vector3(0.56, 1.24, 0.28), 0.032, 0.032, 0.18, handle_mat, Vector3(12.0, 0.0, -24.0))
	add_cylinder(root, Vector3(0.62, 1.40, 0.30), 0.06, 0.16, 0.22, brass_mat, Vector3(12.0, 0.0, -24.0))

	# Summit celebration crown star for final mascot (milestone_idx >= 6)
	if milestone_idx >= 6:
		add_prism(root, Vector3(0.0, 2.15, 0.05), Vector3(0.24, 0.22, 0.12), brass_mat)

	return root


func _build_milestone_landmark(milestone_idx: int, _title: String, pos: Vector3, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "SFMilestoneLandmark_%d" % milestone_idx
	root.position = pos
	parent.add_child(root)

	# Keep road completely clear inside abs(x) < path_half_width + 1.5 and below y = 7.4m
	var pillar_x: float = path_half_width + 1.85
	var span_w: float = pillar_x * 2.0 + 1.6

	var gg_red := make_mat(Color(0.79, 0.23, 0.15), 0.52, 0.28)
	var cream_mat := make_mat(Color(0.95, 0.91, 0.82), 0.72)
	var brick_mat := make_mat(Color(0.62, 0.27, 0.20), 0.85)
	var jade_mat := make_mat(Color(0.16, 0.54, 0.36), 0.48, 0.12)
	var gold_mat := make_mat(Color(0.96, 0.78, 0.22), 0.28, 0.72, Color(1.0, 0.80, 0.25), 0.35)
	var wood_mat := make_mat(Color(0.42, 0.26, 0.15), 0.82)
	var dark_iron := make_mat(Color(0.16, 0.18, 0.20), 0.45, 0.65)
	var lantern_glow := make_mat(Color(1.0, 0.36, 0.18), 0.30, 0.0, Color(1.0, 0.42, 0.18), 1.6)
	var sage_mat := make_mat(Color(0.55, 0.70, 0.56), 0.74)

	match milestone_idx:
		1:
			# Milestone 1: Pier 39 Cable-Car Turnaround Stop & Boarding Shelter
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				add_box(root, Vector3(sx, -0.6, 0.0), Vector3(2.4, 2.2, 5.2), wood_mat)
				add_cylinder(root, Vector3(sx - float(s_i) * 0.7, 2.2, -1.8), 0.16, 0.18, 4.4, dark_iron)
				add_cylinder(root, Vector3(sx - float(s_i) * 0.7, 2.2, 1.8), 0.16, 0.18, 4.4, dark_iron)
				add_cylinder(root, Vector3(sx + float(s_i) * 0.7, 2.2, -1.8), 0.16, 0.18, 4.4, dark_iron)
				add_cylinder(root, Vector3(sx + float(s_i) * 0.7, 2.2, 1.8), 0.16, 0.18, 4.4, dark_iron)
				add_box(root, Vector3(sx, 4.45, 0.0), Vector3(2.6, 0.28, 5.2), gg_red)
				add_prism(root, Vector3(sx, 5.15, 0.0), Vector3(2.8, 1.15, 5.2), cream_mat)
				# Vintage cable-car stop sign post
				add_cylinder(root, Vector3(sx - float(s_i) * 0.3, 1.8, 2.9), 0.08, 0.09, 3.6, dark_iron)
				add_box(root, Vector3(sx - float(s_i) * 0.3, 3.3, 2.9), Vector3(0.9, 0.9, 0.12), gold_mat)
		2:
			# Milestone 2: Lombard Red Golden Gate Mini-Arch + Brick Flower Planters
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				add_box(root, Vector3(sx, 4.2, 0.0), Vector3(1.15, 11.4, 1.15), gg_red)
				add_box(root, Vector3(sx, 9.8, 0.0), Vector3(1.55, 0.75, 1.55), gg_red)
				add_box(root, Vector3(sx, 11.1, 0.0), Vector3(0.85, 2.0, 0.85), gg_red)
				add_sphere(root, Vector3(sx, 12.4, 0.0), 0.32, gold_mat)
				# Lombard terracotta brick flowerbeds flanking the arch
				add_box(root, Vector3(sx + float(s_i) * 1.4, 0.15, 2.4), Vector3(2.2, 1.5, 3.2), brick_mat)
				add_sphere(root, Vector3(sx + float(s_i) * 1.4, 1.2, 2.0), 0.85, jade_mat)
				add_sphere(root, Vector3(sx + float(s_i) * 1.4, 1.45, 2.8), 0.65, make_mat(Color(0.95, 0.44, 0.68), 0.75))
			# High overhead Art-Deco struts (bottom at y >= 7.6m)
			add_box(root, Vector3(0.0, 8.1, 0.0), Vector3(span_w, 0.9, 0.95), gg_red)
			add_box(root, Vector3(0.0, 10.2, 0.0), Vector3(span_w - 0.6, 0.65, 0.75), gg_red)
			add_box(root, Vector3(0.0, 9.15, 0.0), Vector3(0.55, 1.4, 0.55), gold_mat)
		3:
			# Milestone 3: Chinatown Dragon Gate Arch with Tiered Jade Pagoda Roof & Lanterns
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				add_box(root, Vector3(sx, 0.3, 0.0), Vector3(1.7, 2.2, 1.7), cream_mat)
				add_cylinder(root, Vector3(sx, 4.7, 0.0), 0.48, 0.56, 7.6, gg_red)
				add_box(root, Vector3(sx, 8.2, 0.0), Vector3(1.5, 0.45, 1.5), gold_mat)
			# Overhead pagoda beams & double-tier jade roofs (clearance >= 7.6m)
			add_box(root, Vector3(0.0, 8.1, 0.0), Vector3(span_w + 0.8, 0.85, 1.25), gg_red)
			add_box(root, Vector3(0.0, 8.8, 0.0), Vector3(span_w + 2.0, 0.42, 2.4), jade_mat)
			add_prism(root, Vector3(0.0, 9.8, 0.0), Vector3(span_w + 1.8, 1.65, 2.4), jade_mat)
			add_prism(root, Vector3(0.0, 11.4, 0.0), Vector3(span_w * 0.62, 1.45, 1.8), jade_mat)
			add_sphere(root, Vector3(0.0, 12.35, 0.0), 0.38, gold_mat)
			# Glowing red lanterns hanging safely at y = 7.45m (bottom at 7.0m)
			for lx: float in [-4.5, -1.5, 1.5, 4.5]:
				add_sphere(root, Vector3(lx, 7.45, 0.0), 0.36, lantern_glow, Vector3(1.0, 1.25, 1.0))
		4:
			# Milestone 4: Victorian Bay-Window Gazebo & Cable Car Barn Powerhouse Arch
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * (pillar_x + 0.4)
				# Red brick Cable Car Barn pillars + Victorian sage gazebo side turret
				add_box(root, Vector3(sx, 3.8, 0.0), Vector3(2.2, 9.6, 2.4), brick_mat)
				add_box(root, Vector3(sx, 8.9, 0.0), Vector3(2.6, 0.55, 2.8), cream_mat)
				add_prism(root, Vector3(sx, 10.3, 0.0), Vector3(2.5, 2.3, 2.6), sage_mat)
				# Victorian bay-window alcove facing the road
				add_box(root, Vector3(sx - float(s_i) * 1.1, 4.4, 0.0), Vector3(0.55, 2.4, 1.5), cream_mat)
			# Overhead brick/iron truss + giant golden cable-sheave wheel emblem (y >= 7.8m)
			add_box(root, Vector3(0.0, 8.3, 0.0), Vector3(span_w + 1.0, 0.95, 1.2), dark_iron)
			add_cylinder(root, Vector3(0.0, 10.4, 0.0), 1.65, 1.65, 0.38, gold_mat, Vector3(90.0, 0.0, 0.0))
			add_cylinder(root, Vector3(0.0, 10.4, 0.0), 0.55, 0.55, 0.55, gg_red, Vector3(90.0, 0.0, 0.0))
		_:
			# Milestone 5: Grand Russian Hill Twin Golden Gate Suspension Gateway
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				add_box(root, Vector3(sx, 5.5, 0.0), Vector3(1.3, 14.0, 1.3), gg_red)
				add_box(root, Vector3(sx, 11.2, 0.0), Vector3(1.75, 0.7, 1.75), gg_red)
				add_box(root, Vector3(sx, 13.0, 0.0), Vector3(1.05, 1.6, 1.05), gg_red)
				add_sphere(root, Vector3(sx, 14.2, 0.0), 0.42, lantern_glow)
			# Stepped Art-Deco crossbeams high above road (y >= 7.8m)
			add_box(root, Vector3(0.0, 8.2, 0.0), Vector3(span_w, 0.85, 1.0), gg_red)
			add_box(root, Vector3(0.0, 10.4, 0.0), Vector3(span_w - 0.3, 0.72, 0.85), gg_red)
			add_box(root, Vector3(0.0, 12.4, 0.0), Vector3(span_w - 0.6, 0.62, 0.75), gg_red)


func _populate_level_scenery(parent: Node3D) -> void:
	# Shared StandardMaterial3D pool created once for crisp 240 FPS batching
	var house_mats: Array[StandardMaterial3D] = [
		make_mat(Color(0.84, 0.49, 0.38), 0.78), # Terracotta Painted Lady
		make_mat(Color(0.56, 0.70, 0.57), 0.78), # Sage Victorian
		make_mat(Color(0.94, 0.88, 0.72), 0.76), # Buttercream Victorian
		make_mat(Color(0.71, 0.64, 0.80), 0.78), # Dusty Lavender
		make_mat(Color(0.55, 0.74, 0.82), 0.78), # Bay Robin-Egg Blue
		make_mat(Color(0.92, 0.70, 0.55), 0.78), # Warm Peach
	]
	var car_mats: Array[StandardMaterial3D] = [
		make_mat(Color(0.82, 0.22, 0.18), 0.32, 0.35), # Cable-car red
		make_mat(Color(0.20, 0.54, 0.66), 0.32, 0.35), # Bay teal
		make_mat(Color(0.90, 0.72, 0.20), 0.32, 0.35), # Taxi mustard
		make_mat(Color(0.90, 0.89, 0.84), 0.34, 0.25), # Fog white
		make_mat(Color(0.28, 0.48, 0.36), 0.34, 0.32), # Presidio green
	]
	var flower_mats: Array[StandardMaterial3D] = [
		make_mat(Color(0.94, 0.42, 0.66), 0.74), # Pink hydrangea
		make_mat(Color(0.45, 0.62, 0.96), 0.74), # Blue hydrangea
		make_mat(Color(0.96, 0.86, 0.92), 0.74), # White hydrangea
	]

	var trim_cream := make_mat(Color(0.96, 0.94, 0.88), 0.72)
	var roof_slate := make_mat(Color(0.26, 0.27, 0.31), 0.82)
	var window_glass := make_mat(Color(0.22, 0.34, 0.46), 0.18, 0.35)
	var concrete_mat := make_mat(Color(0.64, 0.63, 0.60), 0.88)
	var iron_mat := make_mat(Color(0.16, 0.22, 0.19), 0.42, 0.65)
	var lamp_glow := make_mat(Color(1.0, 0.93, 0.72), 0.20, 0.0, Color(1.0, 0.88, 0.56), 1.7)
	var brick_mat := make_mat(Color(0.66, 0.28, 0.20), 0.86)
	var bush_mat := make_mat(Color(0.22, 0.46, 0.24), 0.82)
	var tire_mat := make_mat(Color(0.10, 0.10, 0.11), 0.88)
	var rail_steel := make_mat(Color(0.58, 0.60, 0.64), 0.26, 0.88)
	var gg_orange := make_mat(Color(0.80, 0.22, 0.14), 0.50, 0.28)
	var coit_cream := make_mat(Color(0.93, 0.89, 0.80), 0.68)
	var bay_water := make_mat(Color(0.16, 0.42, 0.62), 0.22, 0.20)
	var skyline_haze := make_mat(Color(0.68, 0.73, 0.79), 0.70)

	# 1. Main Scenic Loop along the 560m hillside (~30 dense SF neighborhood clusters)
	var cluster_idx: int = 0
	var z: float = -12.0
	var z_end: float = -total_length + 10.0
	while z >= z_end:
		var sp: Dictionary = sample_spine(z)
		var cx: float = float(sp["x"])
		var cy: float = float(sp["y"])
		var slope_deg: float = rad_to_deg(float(sp["slope_rad"]))
		var fwd: Vector3 = sp["forward"] as Vector3
		var yaw_deg: float = rad_to_deg(atan2(-fwd.x, -fwd.z))

		# Check proximity to any milestone terrace so sidewalk props never overlap signs/mascots
		var progress: float = float(sp["progress"])
		var near_milestone: bool = false
		for mt in _milestone_ts:
			if absf(progress - mt) < 0.024:
				near_milestone = true
				break

		# A. Embedded steel cable-car track rails along road edges (flat 0.03m, zero collision!)
		var rail_seg_len: float = 18.6
		var rail_rot := Vector3(slope_deg, yaw_deg, 0.0)
		for side_sign in [-1.0, 1.0]:
			var outer_rx: float = cx + side_sign * (path_half_width - 0.55)
			var inner_rx: float = cx + side_sign * (path_half_width - 1.30)
			add_box(parent, Vector3(outer_rx, cy + 0.02, z), Vector3(0.09, 0.03, rail_seg_len), rail_steel, rail_rot)
			add_box(parent, Vector3(inner_rx, cy + 0.02, z), Vector3(0.09, 0.03, rail_seg_len), rail_steel, rail_rot)

		# B. Painted Lady Victorian Houses lining both flanks safely outside the road
		for side_i in [-1, 1]:
			var side_f: float = float(side_i)
			var house_ox: float = side_f * (path_half_width + 7.6 + float((cluster_idx + (1 if side_i > 0 else 0)) % 3) * 1.4)
			var house_mat: StandardMaterial3D = house_mats[(cluster_idx * 2 + (0 if side_i < 0 else 3)) % house_mats.size()]
			var h_width: float = 5.4 + float(posmod(cluster_idx + side_i, 2)) * 1.0
			var h_height: float = 8.4 + float((cluster_idx * 3 + (1 if side_i > 0 else 0)) % 4) * 1.5
			var h_depth: float = 7.4
			var house_pos := Vector3(cx + house_ox, cy - 2.2, z + side_f * 2.5)
			_build_painted_lady(
				parent,
				house_pos,
				side_f,
				h_width,
				h_height,
				h_depth,
				house_mat,
				trim_cream,
				roof_slate,
				window_glass,
				concrete_mat
			)

		# C. Sidewalk props safely outside road (offset >= path_half_width + 2.3m)
		if not near_milestone:
			# Vintage SF Streetlights alternating sides
			var lamp_side: float = 1.0 if (cluster_idx % 2 == 0) else -1.0
			var lamp_x: float = cx + lamp_side * (path_half_width + 2.35)
			add_box(parent, Vector3(lamp_x, cy - 0.5, z), Vector3(0.55, 1.6, 0.55), concrete_mat)
			add_cylinder(parent, Vector3(lamp_x, cy + 2.5, z), 0.10, 0.16, 5.2, iron_mat)
			add_box(parent, Vector3(lamp_x - lamp_side * 0.45, cy + 5.05, z), Vector3(1.1, 0.12, 0.12), iron_mat)
			add_sphere(parent, Vector3(lamp_x - lamp_side * 0.9, cy + 4.82, z), 0.28, lamp_glow)

			# Lombard brick flowerbed & hydrangea cluster on opposite side
			var bed_side: float = -lamp_side
			var bed_x: float = cx + bed_side * (path_half_width + 2.55)
			add_box(parent, Vector3(bed_x, cy - 0.35, z - 2.0), Vector3(1.8, 1.55, 4.2), brick_mat, Vector3(slope_deg, 0.0, 0.0))
			add_sphere(parent, Vector3(bed_x, cy + 0.72, z - 1.0), 0.78, bush_mat)
			add_sphere(parent, Vector3(bed_x, cy + 0.85, z - 2.5), 0.72, bush_mat)
			var fl_mat: StandardMaterial3D = flower_mats[cluster_idx % flower_mats.size()]
			add_sphere(parent, Vector3(bed_x - bed_side * 0.15, cy + 1.15, z - 1.5), 0.46, fl_mat)
			add_sphere(parent, Vector3(bed_x + bed_side * 0.12, cy + 1.05, z - 3.0), 0.42, fl_mat)

			# Tilted parked SF hatchback clinging to the steep sidewalk every 2nd cluster
			if cluster_idx % 2 == 1:
				var car_side: float = 1.0 if (((cluster_idx >> 1) % 2) == 0) else -1.0
				var car_x: float = cx + car_side * (path_half_width + 2.75)
				var car_mat: StandardMaterial3D = car_mats[cluster_idx % car_mats.size()]
				_build_parked_hatchback(
					parent,
					Vector3(car_x, cy - 0.15, z + 5.5),
					slope_deg,
					yaw_deg,
					car_mat,
					window_glass,
					tire_mat,
					concrete_mat
				)

		cluster_idx += 1
		z -= 18.0

	# 2. Grand Summit Coit Tower Art-Deco Tribute rising right behind Summit Plaza!
	_build_coit_tower_tribute(parent, _summit_pos + Vector3(0.0, 0.0, -24.5), coit_cream, concrete_mat, window_glass, lamp_glow, gg_orange)

	# 3. Giant Distant Golden Gate Bridge Towers rising out of San Francisco Bay fog on the left vista
	_build_golden_gate_vista(parent, gg_orange, concrete_mat, bay_water, lamp_glow)

	# 4. Distant Downtown SF Transamerica Pyramid & Foggy Skyline Silhouette on the right vista
	_build_distant_skyline(parent, skyline_haze, coit_cream, lamp_glow)


func _build_painted_lady(
	parent: Node3D,
	pos: Vector3,
	side_f: float,
	w: float,
	h: float,
	d: float,
	wall_mat: Material,
	trim_mat: Material,
	roof_mat: Material,
	glass_mat: Material,
	foundation_mat: Material
) -> void:
	var house := Node3D.new()
	house.position = pos
	parent.add_child(house)

	# Tall hillside concrete foundation plinth so house is grounded on steep SF terrain
	add_box(house, Vector3(0.0, -3.4, 0.0), Vector3(w + 0.3, 7.2, d + 0.3), foundation_mat)
	# Main Victorian facade box
	add_box(house, Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d), wall_mat)
	# Steep pitched Victorian gable roof
	add_prism(house, Vector3(0.0, h + 1.55, 0.0), Vector3(w + 0.5, 3.1, d + 0.4), roof_mat)
	# Cream horizontal cornice trim
	add_box(house, Vector3(0.0, h - 0.15, 0.0), Vector3(w + 0.35, 0.34, d + 0.35), trim_mat)
	# Signature protruding bay window facing the road (-side_f direction)
	var face_x: float = -side_f * (w * 0.5 + 0.42)
	add_box(house, Vector3(face_x, h * 0.56, 0.0), Vector3(0.88, h * 0.54, d * 0.52), trim_mat)
	add_box(house, Vector3(face_x - side_f * 0.36, h * 0.62, 0.0), Vector3(0.22, h * 0.36, d * 0.38), glass_mat)


func _build_parked_hatchback(
	parent: Node3D,
	pos: Vector3,
	slope_deg: float,
	yaw_deg: float,
	body_mat: Material,
	glass_mat: Material,
	tire_mat: Material,
	curb_mat: Material
) -> void:
	var car := Node3D.new()
	car.position = pos
	car.rotation_degrees = Vector3(slope_deg, yaw_deg, 0.0)
	parent.add_child(car)

	# Small sidewalk parking pad beneath wheels so it never floats on the slope edge
	add_box(car, Vector3(0.0, -0.55, 0.0), Vector3(2.2, 1.1, 4.4), curb_mat)
	# Lower hatchback chassis
	add_box(car, Vector3(0.0, 0.62, 0.0), Vector3(1.68, 0.68, 3.45), body_mat)
	# Upper greenhouse cabin
	add_box(car, Vector3(0.0, 1.18, 0.22), Vector3(1.48, 0.54, 1.95), body_mat)
	# Tinted windshield & side glass band
	add_box(car, Vector3(0.0, 1.18, 0.22), Vector3(1.52, 0.36, 1.65), glass_mat)
	# Four wheels (slightly turned into the curb like a lawful San Franciscan!)
	for wx in [-0.78, 0.78]:
		for wz in [-1.05, 1.05]:
			add_cylinder(car, Vector3(wx, 0.30, wz), 0.30, 0.30, 0.22, tire_mat, Vector3(0.0, 12.0, 90.0))


func _build_coit_tower_tribute(
	parent: Node3D,
	pos: Vector3,
	cream_mat: Material,
	base_mat: Material,
	glass_mat: Material,
	beacon_mat: Material,
	accent_mat: Material
) -> void:
	var tower := Node3D.new()
	tower.name = "CoitTowerTribute"
	tower.position = pos
	parent.add_child(tower)

	# Telegraph Hill plinth foundation extending deep into terrain
	add_box(tower, Vector3(0.0, -6.0, 0.0), Vector3(14.0, 14.0, 14.0), base_mat)
	add_box(tower, Vector3(0.0, 2.2, 0.0), Vector3(11.4, 4.4, 11.4), cream_mat)
	# Iconic fluted Art-Deco cylindrical shaft
	add_cylinder(tower, Vector3(0.0, 18.0, 0.0), 3.6, 4.1, 28.0, cream_mat)
	# Vertical fluted Art-Deco ribs around the shaft
	for rib_i in range(8):
		var ang: float = float(rib_i) * (TAU / 8.0)
		var rx: float = cos(ang) * 3.85
		var rz: float = sin(ang) * 3.85
		add_box(tower, Vector3(rx, 17.5, rz), Vector3(0.55, 25.0, 0.55), cream_mat, Vector3(0.0, -rad_to_deg(ang), 0.0))
	# Observation deck belvedere & arched glass band
	add_cylinder(tower, Vector3(0.0, 32.8, 0.0), 3.45, 3.6, 3.2, glass_mat)
	add_cylinder(tower, Vector3(0.0, 35.4, 0.0), 3.85, 3.85, 2.2, cream_mat)
	# Stepped Art-Deco crown + glowing Telegraph Hill beacon
	add_cylinder(tower, Vector3(0.0, 38.2, 0.0), 2.5, 3.0, 3.6, cream_mat)
	add_sphere(tower, Vector3(0.0, 41.2, 0.0), 1.35, beacon_mat)
	# Commemorative red/gold banner ring
	add_cylinder(tower, Vector3(0.0, 5.2, 0.0), 4.35, 4.35, 0.8, accent_mat)


func _build_golden_gate_vista(
	parent: Node3D,
	gg_orange: Material,
	concrete_mat: Material,
	bay_water: Material,
	beacon_mat: Material
) -> void:
	var vista := Node3D.new()
	vista.name = "GoldenGateVista"
	parent.add_child(vista)

	# Shimmering San Francisco Bay water sheet far below left flank
	add_box(vista, Vector3(-185.0, -34.0, -300.0), Vector3(260.0, 2.0, 720.0), bay_water)

	# Giant Golden Gate Bridge running parallel in the bay fog off to the left
	var bx: float = -132.0
	var deck_y: float = 34.0
	var tower_zs: Array[float] = [-210.0, -390.0]

	# Long suspension roadway deck
	add_box(vista, Vector3(bx, deck_y, -300.0), Vector3(11.0, 3.2, 420.0), gg_orange)

	# Two colossal International Orange Art-Deco towers rising from the bay!
	for tz in tower_zs:
		# Concrete pier bases in the bay
		add_box(vista, Vector3(bx, -14.0, tz), Vector3(28.0, 44.0, 18.0), concrete_mat)
		# Twin vertical steel legs per tower
		for leg_dx in [-8.5, 8.5]:
			add_box(vista, Vector3(bx + leg_dx, 74.0, tz), Vector3(4.2, 148.0, 5.2), gg_orange)
		# Four iconic Art-Deco horizontal cross-braces
		for brace_y in [58.0, 86.0, 114.0, 140.0]:
			add_box(vista, Vector3(bx, brace_y, tz), Vector3(18.5, 4.4, 3.8), gg_orange)
		# Aviation red/gold beacons on top of each tower
		add_sphere(vista, Vector3(bx - 8.5, 150.0, tz), 1.6, beacon_mat)
		add_sphere(vista, Vector3(bx + 8.5, 150.0, tz), 1.6, beacon_mat)

	# Sweeping main suspension cables approximated cleanly by angled steel spans
	for c_dx in [-8.5, 8.5]:
		add_box(vista, Vector3(bx + c_dx, 102.0, -145.0), Vector3(1.1, 1.1, 138.0), gg_orange, Vector3(-34.0, 0.0, 0.0))
		add_box(vista, Vector3(bx + c_dx, 98.0, -255.0), Vector3(1.1, 1.1, 110.0), gg_orange, Vector3(32.0, 0.0, 0.0))
		add_box(vista, Vector3(bx + c_dx, 98.0, -345.0), Vector3(1.1, 1.1, 110.0), gg_orange, Vector3(-32.0, 0.0, 0.0))
		add_box(vista, Vector3(bx + c_dx, 102.0, -455.0), Vector3(1.1, 1.1, 138.0), gg_orange, Vector3(34.0, 0.0, 0.0))

	# Distant Alcatraz Island silhouette in the bay
	add_box(vista, Vector3(-210.0, -26.0, -475.0), Vector3(58.0, 18.0, 34.0), concrete_mat)
	add_box(vista, Vector3(-206.0, -10.0, -475.0), Vector3(32.0, 14.0, 14.0), concrete_mat)
	add_cylinder(vista, Vector3(-224.0, -2.0, -472.0), 1.8, 2.6, 22.0, concrete_mat)
	add_sphere(vista, Vector3(-224.0, 10.5, -472.0), 1.8, beacon_mat)


func _build_distant_skyline(
	parent: Node3D,
	haze_mat: Material,
	pyramid_mat: Material,
	beacon_mat: Material
) -> void:
	var skyline := Node3D.new()
	skyline.name = "SFSkylines"
	parent.add_child(skyline)

	# Iconic Transamerica Pyramid rising in the coastal haze off to the right
	var px: float = 135.0
	var pz: float = -340.0
	add_prism(skyline, Vector3(px, 82.0, pz), Vector3(26.0, 160.0, 26.0), pyramid_mat)
	add_box(skyline, Vector3(px - 11.0, 62.0, pz), Vector3(7.0, 72.0, 8.0), pyramid_mat)
	add_box(skyline, Vector3(px + 11.0, 62.0, pz), Vector3(7.0, 72.0, 8.0), pyramid_mat)
	add_sphere(skyline, Vector3(px, 164.0, pz), 1.8, beacon_mat)

	# Surrounding misty Financial District high-rises
	var towers: Array[Vector4] = [
		Vector4(152.0, 52.0, -295.0, 96.0),
		Vector4(122.0, 44.0, -265.0, 82.0),
		Vector4(160.0, 62.0, -395.0, 118.0),
		Vector4(130.0, 48.0, -440.0, 92.0),
		Vector4(148.0, 38.0, -210.0, 74.0),
	]
	for t_vec in towers:
		add_box(skyline, Vector3(t_vec.x, t_vec.y, t_vec.z), Vector3(18.0, t_vec.w, 18.0), haze_mat)
