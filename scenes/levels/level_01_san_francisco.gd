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
		"terrain_pattern": 1,
		"terrain_detail_scale": 0.65,
		"terrain_bump": 1.05,
		"terrain_accent": Color(0.76, 0.72, 0.66),
		"guard_curb_height": 0.36,
		"off_path_margin": 0.90,
		"fall_depth_margin": 3.0,
		"pad_edge_margin": 0.50,
		"off_path_death_reason": "CURBED OFF LOMBARD! LOST IN THE BAY FOG!",
		"path_color": Color(0.22, 0.23, 0.26),
		"path_stripe_color": Color(0.96, 0.78, 0.16),
		"shoulder_color": Color(0.76, 0.75, 0.71),
		"slope_color": Color(0.46, 0.58, 0.42),
		"cliff_color": Color(0.56, 0.44, 0.36),
		"pad_color": Color(0.68, 0.66, 0.62),
		"summit_accent": Color(0.94, 0.87, 0.72),
		"mascot_accent": Color(0.88, 0.24, 0.18),
		"opening_sign": "SAN FRANCISCO — 35% GRADE!\nADULT 3RD LEG: LMB SWING, CAST-VAULT & Q/E ROLL!",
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
					"MY BRASS BELL IS RINGING DOUBLE TIME FOR THAT THIRD-LEG FOOTWORK!"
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
		"boulder_ts": [0.18, 0.46, 0.70, 0.92],
		"slip_ts": [],
		"void_gaps": [
			{"t_start": 0.370, "t_end": 0.3995},
			{"t_start": 0.540, "t_end": 0.5695},
			{"t_start": 0.720, "t_end": 0.7477},
			{"t_start": 0.785, "t_end": 0.8145},
		],
		"cliff_steps": [
			{"t": 0.22, "height": 6.2},
			{"t": 0.62, "height": 6.5},
		],
	})


func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"skybox_dir": "res://assets/textures/skyboxes/level_01_san_francisco",
		"sky_energy": 0.28,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.32,
		"cloud_drift_speed": 0.0038,
		"cloud_lit_color": Color(0.32, 0.44, 0.64),
		"cloud_shadow_color": Color(0.05, 0.09, 0.16),
		"cloud_silver_lining": 1.15,
		"sun_azimuth_deg": -32.0,
		"sun_elevation_deg": 16.0,
		"sun_disc_color": Color(0.80, 0.88, 1.0),
		"sun_disc_intensity": 1.85,
		"mie_intensity": 0.14,
		"horizon_haze_color": Color(0.12, 0.20, 0.34),
		"horizon_haze_strength": 0.26,
		"ground_mist_color": Color(0.09, 0.15, 0.26),
		"sky_top": Color(0.02, 0.05, 0.12),
		"sky_horizon": Color(0.12, 0.20, 0.34),
		"ground_bottom": Color(0.03, 0.06, 0.12),
		"ground_horizon": Color(0.10, 0.16, 0.26),
		"ambient_sky_contrib": 0.40,
		"ambient_color": Color(0.10, 0.16, 0.28),
		"ambient_energy": 0.34,
		"tonemap_exposure": 0.92,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 2.0,
		"ssao_radius": 1.35,
		"fog_enabled": true,
		"fog_color": Color(0.07, 0.12, 0.22),
		"fog_light_energy": 0.78,
		"fog_density": 0.0020,
		"fog_depth_begin": 70.0,
		"fog_depth_end": 520.0,
		"fog_aerial": 0.36,
		"sun_color": Color(0.68, 0.80, 0.98),
		"sun_energy": 0.52,
		"sun_shadow_blur": 1.35,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-22.0, 34.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.74,
		"glow_strength": 0.98,
		"glow_bloom": 0.28,
		"glow_hdr_threshold": 0.96,
		"adjustment_enabled": true,
		"adjustment_brightness": 0.93,
		"adjustment_contrast": 1.20,
		"adjustment_saturation": 1.18,
	})


func _populate_level_ambiance(ambiance: Node3D) -> void:
	# 1. Layered follow-player GPU particles: shimmering golden streetlamp-motes + Pacific midnight navy bay fog wisps
	ambiance.add_follow_particles({
		"name": "SFGoldenStreetlampMotes",
		"amount": 170,
		"lifetime": 5.2,
		"box_extents": Vector3(22.0, 12.0, 26.0),
		"offset": Vector3(0.0, 5.5, -6.0),
		"direction": Vector3(0.25, 0.22, -0.85),
		"spread": 42.0,
		"velocity_min": 0.6,
		"velocity_max": 1.8,
		"gravity": Vector3(0.0, 0.08, -0.15),
		"scale_min": 0.55,
		"scale_max": 1.35,
		"shape": "sphere",
		"radius": 0.08,
		"color_start": Color(1.0, 0.88, 0.48, 0.0),
		"color_mid": Color(1.0, 0.78, 0.34, 0.88),
		"color_end": Color(0.98, 0.58, 0.22, 0.0),
		"additive": true,
		"emissive_boost": 1.55,
		"turbulence": 0.75,
		"turbulence_scale": 3.2,
	})
	ambiance.add_follow_particles({
		"name": "SFNightBayFogWisps",
		"amount": 105,
		"lifetime": 6.4,
		"box_extents": Vector3(28.0, 10.0, 32.0),
		"offset": Vector3(0.0, 4.0, -10.0),
		"direction": Vector3(0.75, 0.08, -0.35),
		"spread": 32.0,
		"velocity_min": 1.4,
		"velocity_max": 3.0,
		"gravity": Vector3(0.18, 0.04, 0.0),
		"scale_min": 1.1,
		"scale_max": 2.6,
		"shape": "sphere",
		"radius": 0.55,
		"color_start": Color(0.24, 0.34, 0.50, 0.0),
		"color_mid": Color(0.22, 0.32, 0.48, 0.26),
		"color_end": Color(0.14, 0.22, 0.34, 0.0),
		"additive": false,
		"emissive_boost": 1.0,
		"turbulence": 1.25,
		"turbulence_scale": 2.2,
	})

	# 2. Warm golden-amber player rim light so the climber pops through Pacific midnight navy fog
	ambiance.add_player_rim_light(Color(1.0, 0.82, 0.54), 2.6, 16.0, Vector3(-2.6, 3.8, 2.8))

	# 3. 17 vintage warm golden-amber streetlights & Golden Gate crimson-gold tower beacons
	var amber_lamp := Color(1.0, 0.72, 0.30)
	var gg_crimson_gold := Color(1.0, 0.38, 0.16)

	# StartPad twin vintage streetlamp beacons (2)
	for side_i in [-1, 1]:
		var sx: float = float(side_i) * (path_half_width + 1.6)
		ambiance.add_accent_light(
			Vector3(sx, 5.2, 1.5),
			amber_lamp,
			9.2,
			28.0,
			0.10,
			2.1,
			float(side_i) * 1.1,
			0.30,
			4.6
		)

	# 5 Milestone landmarks: alternating Golden Gate crimson-gold & warm vintage amber beacons (5)
	for i in range(mini(5, _milestone_records.size())):
		var rec: Dictionary = _milestone_records[i]
		if float(rec.get("progress", 0.0)) >= 0.99:
			continue
		var mpos: Vector3 = rec["pos"]
		var is_arch_beacon: bool = (i == 1 or i == 2 or i == 4)
		var col: Color = gg_crimson_gold if is_arch_beacon else amber_lamp
		var y_off: float = 7.4 if is_arch_beacon else 5.6
		var side_x: float = 0.0 if is_arch_beacon else ((1.0 if i % 2 == 0 else -1.0) * (path_half_width + 1.4))
		ambiance.add_accent_light(
			mpos + Vector3(side_x, y_off, 0.0),
			col,
			11.2 if is_arch_beacon else 9.6,
			30.0,
			0.12,
			2.4 + float(i) * 0.25,
			float(i) * 1.35,
			0.34,
			4.8
		)

	# 8 Vintage amber streetlamp pools carving warm corridors along the steep night climb (8)
	var lamp_ts: Array[float] = [0.06, 0.19, 0.31, 0.44, 0.56, 0.69, 0.81, 0.93]
	for idx in range(lamp_ts.size()):
		var lz: float = Z_START - lamp_ts[idx] * total_length
		var sp: Dictionary = sample_spine(lz)
		var side_f: float = 1.0 if (idx % 2 == 0) else -1.0
		var lx: float = float(sp["x"]) + side_f * (path_half_width + 1.55)
		var ly: float = sample_surface_y(lx, lz) + 5.2
		ambiance.add_accent_light(
			Vector3(lx, ly, lz),
			amber_lamp,
			8.2,
			26.0,
			0.09,
			2.6 + float(idx % 3) * 0.3,
			float(idx) * 0.95,
			0.28,
			4.4
		)

	# SummitPad / Coit Tower twin warm Golden Gate crimson-gold & amber celebration beacons (2)
	for side_i in [-1, 1]:
		var sx: float = _summit_pos.x + float(side_i) * (path_half_width + 2.0)
		var sz: float = _summit_pos.z - 5.0
		ambiance.add_accent_light(
			Vector3(sx, _summit_pos.y + 6.2, sz),
			gg_crimson_gold if side_i < 0 else amber_lamp,
			12.2,
			32.0,
			0.12,
			2.2,
			float(side_i) * 1.4,
			0.38,
			5.2
		)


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
	add_sphere(root, Vector3(-0.24, 0.11, 0.12), 0.22, fur_dark, Vector3(0.95, 0.48, 1.48))
	add_sphere(root, Vector3(0.24, 0.11, 0.12), 0.22, fur_dark, Vector3(0.95, 0.48, 1.48))
	add_sphere(root, Vector3(-0.30, 0.08, 0.34), 0.11, fur_dark, Vector3(1.15, 0.40, 1.35))
	add_sphere(root, Vector3(0.30, 0.08, 0.34), 0.11, fur_dark, Vector3(1.15, 0.40, 1.35))

	# 3. Curled tail balance prop behind
	add_sphere(root, Vector3(0.0, 0.22, -0.34), 0.20, fur_dark, Vector3(0.85, 0.72, 1.35))

	# 4-5. Sleek plump sea lion body + warm tan belly patch
	add_capsule(root, Vector3(0.0, 0.68, 0.0), 0.36, 1.05, fur_dark, Vector3(4.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.72, 0.20), 0.28, fur_belly, Vector3(0.86, 1.35, 0.68))

	# 6. Sleek tapered neck rising to head
	add_cylinder(root, Vector3(0.0, 1.28, 0.04), 0.21, 0.30, 0.46, fur_dark, Vector3(6.0, 0.0, 0.0))

	# 7-8. Expressive front flippers with curved paddle tips (left bracing hip, right raised with brass trolley bell!)
	add_capsule(root, Vector3(-0.42, 0.88, 0.10), 0.10, 0.56, fur_dark, Vector3(14.0, 0.0, 34.0))
	add_sphere(root, Vector3(-0.54, 0.66, 0.16), 0.11, fur_dark, Vector3(0.65, 1.25, 0.45))
	add_capsule(root, Vector3(0.42, 1.04, 0.18), 0.10, 0.58, fur_dark, Vector3(-28.0, 0.0, -48.0))
	add_sphere(root, Vector3(0.56, 1.20, 0.26), 0.10, fur_dark, Vector3(0.70, 1.15, 0.50))

	# 9-11. Head, whiskered snout, and shiny black nose facing +Z
	add_sphere(root, Vector3(0.0, 1.66, 0.08), 0.26, fur_dark, Vector3(0.96, 0.96, 1.05))
	add_sphere(root, Vector3(0.0, 1.60, 0.30), 0.15, snout_mat, Vector3(1.12, 0.78, 1.10))
	add_sphere(root, Vector3(0.0, 1.66, 0.44), 0.058, eye_mat, Vector3(1.15, 0.85, 0.90))
	# Cute cheek muzzle pads
	add_sphere(root, Vector3(-0.08, 1.58, 0.36), 0.068, snout_mat, Vector3(1.05, 0.88, 0.90))
	add_sphere(root, Vector3(0.08, 1.58, 0.36), 0.068, snout_mat, Vector3(1.05, 0.88, 0.90))

	# 12-13. Cute round black eyes
	add_sphere(root, Vector3(-0.11, 1.74, 0.29), 0.048, eye_mat)
	add_sphere(root, Vector3(0.11, 1.74, 0.29), 0.048, eye_mat)

	# 14-15. Two pairs of curved jaunty whiskers sweeping out from the snout
	for w_side in [-1.0, 1.0]:
		add_horn(root, Vector3(w_side * 0.10, 1.60, 0.36), 0.013, 0.26, whisker_mat, 0.24, Vector3(0.0, 0.0, -w_side * 82.0), "organic")
		add_horn(root, Vector3(w_side * 0.10, 1.55, 0.35), 0.012, 0.24, whisker_mat, 0.28, Vector3(6.0, 0.0, -w_side * 98.0), "organic")

	# 16-18. Sculpted striped conductor scarf collar + hanging striped tails
	add_torus(root, Vector3(0.0, 1.39, 0.06), 0.24, 0.075, cap_red, Vector3.ZERO, "fabric")
	add_beveled_box(root, Vector3(-0.14, 1.12, 0.29), Vector3(0.14, 0.40, 0.06), scarf_stripe, Vector3(-8.0, 0.0, 6.0), 0.02, "fabric")
	add_beveled_box(root, Vector3(-0.14, 1.06, 0.31), Vector3(0.145, 0.11, 0.068), cap_red, Vector3(-8.0, 0.0, 6.0), 0.02, "fabric")

	# 19-21. Bright red cable-car conductor cap + beveled glossy visor + gold badge
	add_cylinder(root, Vector3(0.0, 1.94, 0.06), 0.25, 0.22, 0.20, cap_red, Vector3(-8.0, 0.0, 0.0))
	add_torus(root, Vector3(0.0, 1.85, 0.07), 0.22, 0.032, visor_mat, Vector3(-8.0, 0.0, 0.0), "fabric")
	add_beveled_box(root, Vector3(0.0, 1.86, 0.27), Vector3(0.32, 0.042, 0.20), visor_mat, Vector3(10.0, 0.0, 0.0), 0.015, "metal")
	add_sphere(root, Vector3(0.0, 1.96, 0.28), 0.055, brass_mat, Vector3(1.1, 1.1, 0.5))

	# 22-23. Gleaming brass trolley bell held aloft in right flipper
	add_cylinder(root, Vector3(0.56, 1.24, 0.28), 0.032, 0.032, 0.18, handle_mat, Vector3(12.0, 0.0, -24.0))
	add_cylinder(root, Vector3(0.62, 1.40, 0.30), 0.06, 0.16, 0.22, brass_mat, Vector3(12.0, 0.0, -24.0))
	add_torus(root, Vector3(0.66, 1.50, 0.32), 0.15, 0.024, brass_mat, Vector3(12.0, 0.0, -24.0), "metal")

	# Summit celebration crown dome & star for final mascot (milestone_idx >= 6)
	if milestone_idx >= 6:
		add_torus(root, Vector3(0.0, 2.06, 0.05), 0.16, 0.03, brass_mat, Vector3.ZERO, "metal")
		add_ornate_dome(root, Vector3(0.0, 2.06, 0.05), 0.15, 0.18, brass_mat, 8, "metal")
		add_prism(root, Vector3(0.0, 2.28, 0.05), Vector3(0.22, 0.20, 0.10), brass_mat)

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
				var base_y: float = sample_surface_y(pos.x + sx, pos.z) - pos.y - 0.25
				add_beveled_box(root, Vector3(sx, base_y - 0.35, 0.0), Vector3(2.4, 2.8, 5.2), wood_mat, Vector3.ZERO, 0.10, "wood")
				for px_off in [-0.7, 0.7]:
					for pz_off in [-1.8, 1.8]:
						add_fluted_column(root, Vector3(sx + px_off, base_y + 2.45, pz_off), 0.15, 4.4, dark_iron, 10, Vector3.ZERO, "metal")
						add_torus(root, Vector3(sx + px_off, base_y + 1.15, pz_off), 0.21, 0.045, dark_iron, Vector3.ZERO, "metal")
				# Curved Victorian iron bracket arches along the shelter eaves
				add_curved_arch(root, Vector3(sx - float(s_i) * 0.7, base_y + 3.95, 0.0), 3.6, 0.65, 0.16, 0.18, dark_iron, Vector3(0.0, 90.0, 0.0), "metal")
				add_beveled_box(root, Vector3(sx, base_y + 4.70, 0.0), Vector3(2.7, 0.32, 5.3), gg_red, Vector3.ZERO, 0.07, "metal")
				add_prism(root, Vector3(sx, base_y + 5.42, 0.0), Vector3(2.9, 1.18, 5.3), cream_mat)
				# Vintage cable-car stop sign post grounded on slope
				var post_x: float = sx - float(s_i) * 0.3
				var post_y: float = sample_surface_y(pos.x + post_x, pos.z + 2.9) - pos.y - 0.25
				add_fluted_column(root, Vector3(post_x, post_y + 1.8, 2.9), 0.085, 3.8, dark_iron, 8, Vector3.ZERO, "metal")
				add_torus(root, Vector3(post_x, post_y + 3.4, 2.9), 0.48, 0.06, dark_iron, Vector3(90.0, 0.0, 0.0), "metal")
				add_beveled_box(root, Vector3(post_x, post_y + 3.4, 2.9), Vector3(0.76, 0.76, 0.12), gold_mat, Vector3.ZERO, 0.03, "metal")
		2:
			# Milestone 2: Lombard Red Golden Gate Mini-Arch + Sculpted Brick Flower Planters
			var pink_bloom := make_mat(Color(0.95, 0.44, 0.68), 0.75)
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				var p_gy: float = sample_surface_y(pos.x + sx, pos.z) - pos.y - 0.35
				var p_bot: float = minf(-1.5, p_gy - 1.2)
				var p_h: float = 9.9 - p_bot
				# Beveled steel Art-Deco tower shaft + stepped ribbed crown + torus cable anchor
				add_beveled_box(root, Vector3(sx, p_bot + p_h * 0.5, 0.0), Vector3(1.22, p_h, 1.22), gg_red, Vector3.ZERO, 0.12, "metal")
				add_beveled_box(root, Vector3(sx, 9.8, 0.0), Vector3(1.64, 0.78, 1.64), gg_red, Vector3.ZERO, 0.10, "metal")
				add_fluted_column(root, Vector3(sx, 11.15, 0.0), 0.46, 2.1, gg_red, 8, Vector3.ZERO, "metal")
				add_torus(root, Vector3(sx, 12.15, 0.0), 0.52, 0.11, gold_mat, Vector3.ZERO, "metal")
				add_sphere(root, Vector3(sx, 12.55, 0.0), 0.32, gold_mat)
				# Lombard terracotta brick flowerbeds flanking the arch (grounded on outer slope)
				var fx: float = sx + float(s_i) * 1.4
				var f_gy: float = sample_surface_y(pos.x + fx, pos.z + 2.4) - pos.y - 0.25
				add_beveled_box(root, Vector3(fx, f_gy + 0.35, 2.4), Vector3(2.2, 2.1, 3.2), brick_mat, Vector3.ZERO, 0.10, "brick")
				add_beveled_box(root, Vector3(fx, f_gy + 1.42, 2.4), Vector3(2.38, 0.18, 3.38), cream_mat, Vector3.ZERO, 0.05, "stone")
				add_sculpted_canopy(root, Vector3(fx, f_gy + 1.82, 2.0), 0.85, jade_mat, 12 + s_i, Vector3(1.15, 0.82, 1.15), "foliage")
				add_sculpted_canopy(root, Vector3(fx, f_gy + 2.02, 2.85), 0.65, pink_bloom, 24 + s_i, Vector3(1.12, 0.88, 1.12), "foliage")
			# High overhead Art-Deco curved bracing + beveled struts (bottom at y >= 7.6m)
			add_curved_arch(root, Vector3(0.0, 8.0, 0.0), pillar_x * 2.0, 2.3, 0.68, 0.85, gg_red, Vector3.ZERO, "metal")
			add_beveled_box(root, Vector3(0.0, 8.2, 0.0), Vector3(span_w, 0.72, 0.92), gg_red, Vector3.ZERO, 0.09, "metal")
			add_beveled_box(root, Vector3(0.0, 10.45, 0.0), Vector3(span_w - 0.5, 0.62, 0.78), gg_red, Vector3.ZERO, 0.08, "metal")
			add_torus(root, Vector3(0.0, 9.35, 0.0), 0.68, 0.12, gold_mat, Vector3(90.0, 0.0, 0.0), "metal")
		3:
			# Milestone 3: Chinatown Dragon Gate Arch with Sweeping Curved Jade Pagoda Eaves & Lanterns
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				var p_gy: float = sample_surface_y(pos.x + sx, pos.z) - pos.y - 0.35
				var b_bot: float = minf(-0.8, p_gy - 1.2)
				var b_h: float = 1.4 - b_bot
				add_beveled_box(root, Vector3(sx, b_bot + b_h * 0.5, 0.0), Vector3(1.75, b_h, 1.75), cream_mat, Vector3.ZERO, 0.12, "stone")
				add_fluted_column(root, Vector3(sx, 4.7, 0.0), 0.52, 7.6, gg_red, 12, Vector3.ZERO, "wood")
				add_torus(root, Vector3(sx, 1.55, 0.0), 0.64, 0.12, gold_mat, Vector3.ZERO, "metal")
				add_beveled_box(root, Vector3(sx, 8.2, 0.0), Vector3(1.55, 0.48, 1.55), gold_mat, Vector3.ZERO, 0.08, "metal")
			# Overhead curved crimson arch + sweeping double-tier curved jade pagoda eaves (clearance >= 7.6m)
			add_curved_arch(root, Vector3(0.0, 7.95, 0.0), pillar_x * 2.0, 1.45, 0.55, 1.05, gg_red, Vector3.ZERO, "wood")
			add_beveled_box(root, Vector3(0.0, 8.25, 0.0), Vector3(span_w + 0.8, 0.78, 1.25), gg_red, Vector3.ZERO, 0.09, "wood")
			add_curved_eave(root, Vector3(0.0, 8.65, 0.0), span_w + 2.4, 3.2, 1.85, jade_mat, 0.58, Vector3.ZERO, "roof")
			add_curved_eave(root, Vector3(0.0, 10.45, 0.0), span_w * 0.68, 2.3, 1.55, jade_mat, 0.48, Vector3.ZERO, "roof")
			add_ornate_dome(root, Vector3(0.0, 11.95, 0.0), 0.56, 0.75, gold_mat, 10, "metal")
			# Glowing red lanterns with gold torus collars hanging safely at y = 7.45m (bottom at 7.0m)
			for lx: float in [-4.5, -1.5, 1.5, 4.5]:
				add_torus(root, Vector3(lx, 7.82, 0.0), 0.24, 0.05, gold_mat, Vector3.ZERO, "metal")
				add_sphere(root, Vector3(lx, 7.45, 0.0), 0.36, lantern_glow, Vector3(1.0, 1.25, 1.0))
				add_torus(root, Vector3(lx, 7.08, 0.0), 0.20, 0.04, gold_mat, Vector3.ZERO, "metal")
		4:
			# Milestone 4: Victorian Bay-Window Gazebo & Cable Car Barn Powerhouse Arch
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * (pillar_x + 0.4)
				var p_gy: float = sample_surface_y(pos.x + sx, pos.z) - pos.y - 0.35
				var p_bot: float = minf(-1.0, p_gy - 1.2)
				var p_h: float = 8.6 - p_bot
				# Beveled red brick Cable Car Barn pillars + ornate Victorian sage cupola dome
				add_beveled_box(root, Vector3(sx, p_bot + p_h * 0.5, 0.0), Vector3(2.25, p_h, 2.45), brick_mat, Vector3.ZERO, 0.14, "brick")
				add_beveled_box(root, Vector3(sx, 8.9, 0.0), Vector3(2.7, 0.58, 2.9), cream_mat, Vector3.ZERO, 0.09, "stone")
				add_ornate_dome(root, Vector3(sx, 9.18, 0.0), 1.48, 2.45, sage_mat, 10, "roof")
				add_sphere(root, Vector3(sx, 11.78, 0.0), 0.22, gold_mat)
				# Sculpted Victorian bay-window alcove facing the road
				add_beveled_box(root, Vector3(sx - float(s_i) * 1.1, 4.4, 0.0), Vector3(0.62, 2.5, 1.58), cream_mat, Vector3.ZERO, 0.08, "wood")
				add_beveled_box(root, Vector3(sx - float(s_i) * 1.38, 4.4, 0.0), Vector3(0.14, 1.85, 1.12), lantern_glow, Vector3.ZERO, 0.03, "glass")
			# Overhead curved iron arch truss + giant golden cable-sheave torus wheel (y >= 7.8m)
			add_curved_arch(root, Vector3(0.0, 8.0, 0.0), (pillar_x + 0.4) * 2.0, 2.2, 0.72, 1.05, dark_iron, Vector3.ZERO, "metal")
			add_beveled_box(root, Vector3(0.0, 8.35, 0.0), Vector3(span_w + 1.0, 0.82, 1.15), dark_iron, Vector3.ZERO, 0.09, "metal")
			add_torus(root, Vector3(0.0, 10.6, 0.0), 1.55, 0.26, gold_mat, Vector3(90.0, 0.0, 0.0), "metal")
			add_cylinder(root, Vector3(0.0, 10.6, 0.0), 0.56, 0.56, 0.55, gg_red, Vector3(90.0, 0.0, 0.0))
		_:
			# Milestone 5: Grand Russian Hill Twin Golden Gate Suspension Gateway
			for s_i in [-1, 1]:
				var sx: float = float(s_i) * pillar_x
				var p_gy: float = sample_surface_y(pos.x + sx, pos.z) - pos.y - 0.35
				var p_bot: float = minf(-1.5, p_gy - 1.5)
				var p_h: float = 12.5 - p_bot
				add_beveled_box(root, Vector3(sx, p_bot + p_h * 0.5, 0.0), Vector3(1.38, p_h, 1.38), gg_red, Vector3.ZERO, 0.14, "metal")
				add_beveled_box(root, Vector3(sx, 11.2, 0.0), Vector3(1.85, 0.74, 1.85), gg_red, Vector3.ZERO, 0.11, "metal")
				add_fluted_column(root, Vector3(sx, 12.95, 0.0), 0.58, 2.2, gg_red, 8, Vector3.ZERO, "metal")
				add_torus(root, Vector3(sx, 14.05, 0.0), 0.62, 0.13, gold_mat, Vector3.ZERO, "metal")
				add_sphere(root, Vector3(sx, 14.55, 0.0), 0.42, lantern_glow)
			# Curved Art-Deco arch bracing + stepped beveled crossbeams high above road (y >= 7.8m)
			add_curved_arch(root, Vector3(0.0, 8.0, 0.0), pillar_x * 2.0, 2.5, 0.72, 0.92, gg_red, Vector3.ZERO, "metal")
			add_beveled_box(root, Vector3(0.0, 8.25, 0.0), Vector3(span_w, 0.78, 1.0), gg_red, Vector3.ZERO, 0.09, "metal")
			add_beveled_box(root, Vector3(0.0, 10.65, 0.0), Vector3(span_w - 0.3, 0.68, 0.88), gg_red, Vector3.ZERO, 0.08, "metal")
			add_beveled_box(root, Vector3(0.0, 12.6, 0.0), Vector3(span_w - 0.6, 0.58, 0.76), gg_red, Vector3.ZERO, 0.08, "metal")
			add_torus(root, Vector3(0.0, 11.6, 0.0), 0.72, 0.12, gold_mat, Vector3(90.0, 0.0, 0.0), "metal")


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
	var window_glow := make_mat(Color(1.0, 0.82, 0.46), 0.24, 0.08, Color(1.0, 0.74, 0.30), 1.35)
	var concrete_mat := make_mat(Color(0.64, 0.63, 0.60), 0.88)
	var iron_mat := make_mat(Color(0.16, 0.22, 0.19), 0.42, 0.65)
	var chrome_mat := make_mat(Color(0.84, 0.86, 0.90), 0.18, 0.88)
	var lamp_glow := make_mat(Color(1.0, 0.88, 0.54), 0.18, 0.0, Color(1.0, 0.76, 0.32), 2.9)
	var tail_red := make_mat(Color(0.95, 0.14, 0.12), 0.22, 0.10, Color(0.98, 0.14, 0.10), 1.35)
	var brick_mat := make_mat(Color(0.66, 0.28, 0.20), 0.86)
	var bush_mat := make_mat(Color(0.22, 0.46, 0.24), 0.82)
	var tire_mat := make_mat(Color(0.10, 0.10, 0.11), 0.88)
	var rail_steel := make_mat(Color(0.58, 0.60, 0.64), 0.26, 0.88)
	var gg_orange := make_mat(Color(0.80, 0.22, 0.14), 0.50, 0.28)
	var coit_cream := make_mat(Color(0.93, 0.89, 0.80), 0.68)
	var bay_water := make_mat(Color(0.05, 0.12, 0.24), 0.18, 0.25)
	var skyline_haze := make_mat(Color(0.16, 0.22, 0.32), 0.72)

	# 1. Main Scenic Loop along the 560m hillside (~30 dense SF neighborhood clusters)
	var cluster_idx: int = 0
	var z: float = -24.0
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

		var in_void_scenery := false
		for vg in _void_gaps:
			if z <= float(vg["z_start"]) + 3.5 and z >= float(vg["z_end"]) - 3.5:
				in_void_scenery = true
				break

		# A. Embedded steel cable-car track rails along road edges (flat 0.03m, zero collision! Skip chasms & voids!)
		var in_chasm_rail := in_void_scenery
		if not in_chasm_rail:
			for ch in _planned_chasms:
				if z <= float(ch["z_start"]) + 10.0 and z >= float(ch["z_end"]) - 10.0:
					in_chasm_rail = true
					break
		if not in_chasm_rail:
			var rail_seg_len: float = 18.6
			var rail_rot := Vector3(slope_deg, yaw_deg, 0.0)
			for side_sign in [-1.0, 1.0]:
				var outer_rx: float = cx + side_sign * (path_half_width - 0.55)
				var inner_rx: float = cx + side_sign * (path_half_width - 1.30)
				add_box(parent, Vector3(outer_rx, sample_surface_y(outer_rx, z) + 0.02, z), Vector3(0.09, 0.03, rail_seg_len), rail_steel, rail_rot)
				add_box(parent, Vector3(inner_rx, sample_surface_y(inner_rx, z) + 0.02, z), Vector3(0.09, 0.03, rail_seg_len), rail_steel, rail_rot)

		# B. Painted Lady Victorian Houses lining both flanks safely outside the road (grounded via sample_surface_y)
		if not in_void_scenery:
			for side_i in [-1, 1]:
				var side_f: float = float(side_i)
				var house_ox: float = side_f * (path_half_width + 7.6 + float((cluster_idx + (1 if side_i > 0 else 0)) % 3) * 1.4)
				var house_mat: StandardMaterial3D = house_mats[(cluster_idx * 2 + (0 if side_i < 0 else 3)) % house_mats.size()]
				var h_width: float = 5.4 + float(posmod(cluster_idx + side_i, 2)) * 1.0
				var h_height: float = 8.4 + float((cluster_idx * 3 + (1 if side_i > 0 else 0)) % 4) * 1.5
				var h_depth: float = 7.4
				var hx: float = cx + house_ox
				var hz: float = z + side_f * 2.5
				var hy: float = sample_surface_y(hx, hz) - 0.35
				var house_pos := Vector3(hx, hy, hz)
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
					window_glow if ((cluster_idx + side_i) % 3 != 0) else window_glass,
					concrete_mat,
					brick_mat
				)

		# C. Sidewalk props safely outside road (offset >= path_half_width + 2.3m), grounded via sample_surface_y
		if not near_milestone and not in_void_scenery:
			# Sculpted vintage SF Streetlights (fluted cast-iron posts + torus collars + curved lantern hoods)
			var lamp_side: float = 1.0 if (cluster_idx % 2 == 0) else -1.0
			var lamp_x: float = cx + lamp_side * (path_half_width + 2.35)
			var lamp_y: float = sample_surface_y(lamp_x, z) - 0.20
			add_beveled_box(parent, Vector3(lamp_x, lamp_y + 0.15, z), Vector3(0.58, 1.8, 0.58), concrete_mat, Vector3.ZERO, 0.08, "concrete")
			add_torus(parent, Vector3(lamp_x, lamp_y + 1.08, z), 0.24, 0.055, iron_mat, Vector3.ZERO, "metal")
			add_fluted_column(parent, Vector3(lamp_x, lamp_y + 3.05, z), 0.13, 4.4, iron_mat, 10, Vector3.ZERO, "metal")
			add_torus(parent, Vector3(lamp_x, lamp_y + 5.18, z), 0.19, 0.045, iron_mat, Vector3.ZERO, "metal")
			add_curved_arch(parent, Vector3(lamp_x - lamp_side * 0.48, lamp_y + 5.10, z), 1.02, 0.52, 0.10, 0.11, iron_mat, Vector3.ZERO, "metal")
			add_ornate_dome(parent, Vector3(lamp_x - lamp_side * 0.96, lamp_y + 5.36, z), 0.34, 0.28, iron_mat, 8, "metal")
			add_sphere(parent, Vector3(lamp_x - lamp_side * 0.96, lamp_y + 5.14, z), 0.27, lamp_glow)

			# Lombard beveled brick flowerbed & sculpted hydrangea shrubs on opposite side
			var bed_side: float = -lamp_side
			var bed_z: float = z - 2.0
			var bed_x: float = cx + bed_side * (path_half_width + 2.55)
			var bed_y: float = sample_surface_y(bed_x, bed_z) - 0.25
			add_beveled_box(parent, Vector3(bed_x, bed_y + 0.20, bed_z), Vector3(1.85, 1.9, 4.2), brick_mat, Vector3(slope_deg, 0.0, 0.0), 0.10, "brick")
			add_beveled_box(parent, Vector3(bed_x, bed_y + 1.15, bed_z), Vector3(1.98, 0.16, 4.35), concrete_mat, Vector3(slope_deg, 0.0, 0.0), 0.04, "stone")
			add_sculpted_canopy(parent, Vector3(bed_x, bed_y + 1.48, z - 1.0), 0.78, bush_mat, cluster_idx + 1, Vector3(1.16, 0.82, 1.18), "foliage")
			add_sculpted_canopy(parent, Vector3(bed_x, bed_y + 1.58, z - 2.6), 0.74, bush_mat, cluster_idx + 4, Vector3(1.14, 0.86, 1.16), "foliage")
			var fl_mat: StandardMaterial3D = flower_mats[cluster_idx % flower_mats.size()]
			add_sculpted_canopy(parent, Vector3(bed_x - bed_side * 0.15, bed_y + 1.88, z - 1.5), 0.46, fl_mat, cluster_idx + 7, Vector3(1.10, 0.88, 1.10), "foliage")
			add_sculpted_canopy(parent, Vector3(bed_x + bed_side * 0.12, bed_y + 1.78, z - 3.0), 0.42, fl_mat, cluster_idx + 11, Vector3(1.10, 0.88, 1.10), "foliage")

			# Tilted parked SF vintage hatchback clinging to the steep sidewalk every 2nd cluster
			if cluster_idx % 2 == 1:
				var car_side: float = 1.0 if (((cluster_idx >> 1) % 2) == 0) else -1.0
				var car_z: float = z + 5.5
				var car_sp: Dictionary = sample_spine(car_z)
				var car_x: float = float(car_sp["x"]) + car_side * (path_half_width + 2.75)
				var car_y: float = sample_surface_y(car_x, car_z) - 0.18
				var car_slope_deg: float = rad_to_deg(float(car_sp["slope_rad"]))
				var car_fwd: Vector3 = car_sp["forward"] as Vector3
				var car_yaw_deg: float = rad_to_deg(atan2(-car_fwd.x, -car_fwd.z))
				var car_mat: StandardMaterial3D = car_mats[cluster_idx % car_mats.size()]
				_build_parked_hatchback(
					parent,
					Vector3(car_x, car_y, car_z),
					car_slope_deg,
					car_yaw_deg,
					car_mat,
					window_glass,
					tire_mat,
					concrete_mat,
					chrome_mat,
					lamp_glow,
					tail_red
				)

		cluster_idx += 1
		z -= 18.0

	# 1b. Dense grounded street-side boulders, curbs & hillside foliage tufts (zero floating!)
	scatter_grounded_details(parent, {
		"seed": 101,
		"rock_count": 150,
		"tuft_count": 190,
		"rock_color": Color(0.42, 0.40, 0.38),
		"tuft_color": Color(0.24, 0.50, 0.22),
	})

	# 2. Grand Summit Coit Tower Art-Deco Tribute rising right behind Summit Plaza!
	var coit_pos := _summit_pos + Vector3(0.0, 0.0, -24.5)
	coit_pos.y = sample_surface_y(coit_pos.x, coit_pos.z) - 0.30
	_build_coit_tower_tribute(parent, coit_pos, coit_cream, concrete_mat, window_glass, lamp_glow, gg_orange)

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
	foundation_mat: Material,
	chimney_mat: Material
) -> void:
	var house := Node3D.new()
	house.position = pos
	parent.add_child(house)

	# Tall beveled hillside concrete foundation plinth so house is grounded on steep SF terrain
	add_beveled_box(house, Vector3(0.0, -3.4, 0.0), Vector3(w + 0.35, 7.2, d + 0.35), foundation_mat, Vector3.ZERO, 0.14, "concrete")
	# Main beveled Victorian facade
	add_beveled_box(house, Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d), wall_mat, Vector3.ZERO, 0.14, "wood")
	# Steep pitched Victorian gable roof + brick chimney
	add_prism(house, Vector3(0.0, h + 1.60, 0.0), Vector3(w + 0.65, 3.25, d + 0.55), roof_mat)
	add_beveled_box(house, Vector3(side_f * w * 0.24, h + 2.45, -d * 0.24), Vector3(0.82, 2.5, 0.82), chimney_mat, Vector3.ZERO, 0.07, "brick")
	add_beveled_box(house, Vector3(side_f * w * 0.24, h + 3.74, -d * 0.24), Vector3(1.02, 0.20, 1.02), trim_mat, Vector3.ZERO, 0.04, "stone")
	# Stepped cream cornice & mid-story Victorian belt-course trim
	add_beveled_box(house, Vector3(0.0, h - 0.14, 0.0), Vector3(w + 0.45, 0.36, d + 0.45), trim_mat, Vector3.ZERO, 0.07, "wood")
	add_beveled_box(house, Vector3(0.0, h * 0.48, 0.0), Vector3(w + 0.22, 0.24, d + 0.22), trim_mat, Vector3.ZERO, 0.05, "wood")
	# Signature protruding Victorian bay window facing the road (-side_f direction)
	var face_x: float = -side_f * (w * 0.5 + 0.46)
	add_beveled_box(house, Vector3(face_x, h * 0.54, 0.0), Vector3(0.98, h * 0.58, d * 0.54), trim_mat, Vector3.ZERO, 0.10, "wood")
	add_prism(house, Vector3(face_x, h * 0.83 + 0.45, 0.0), Vector3(1.18, 0.92, d * 0.58), roof_mat)
	add_beveled_box(house, Vector3(face_x, h * 0.83, 0.0), Vector3(1.16, 0.22, d * 0.60), trim_mat, Vector3.ZERO, 0.05, "wood")
	# Recessed glowing bay-window glass panes (lower & upper tier) with crisp sill/frame relief
	var pane_x: float = face_x - side_f * 0.44
	add_beveled_box(house, Vector3(pane_x, h * 0.42, 0.0), Vector3(0.18, h * 0.19, d * 0.38), glass_mat, Vector3.ZERO, 0.03, "glass")
	add_beveled_box(house, Vector3(pane_x, h * 0.68, 0.0), Vector3(0.18, h * 0.19, d * 0.38), glass_mat, Vector3.ZERO, 0.03, "glass")
	add_beveled_box(house, Vector3(pane_x - side_f * 0.04, h * 0.55, 0.0), Vector3(0.16, 0.14, d * 0.46), trim_mat, Vector3.ZERO, 0.03, "wood")


func _build_parked_hatchback(
	parent: Node3D,
	pos: Vector3,
	slope_deg: float,
	yaw_deg: float,
	body_mat: Material,
	glass_mat: Material,
	tire_mat: Material,
	curb_mat: Material,
	chrome_mat: Material,
	headlight_mat: Material,
	taillight_mat: Material
) -> void:
	var car := Node3D.new()
	car.position = pos
	car.rotation_degrees = Vector3(slope_deg, yaw_deg, 0.0)
	parent.add_child(car)

	# Beveled sidewalk parking pad beneath wheels so it never floats on the slope edge
	add_beveled_box(car, Vector3(0.0, -0.85, 0.0), Vector3(2.25, 1.8, 4.45), curb_mat, Vector3.ZERO, 0.10, "concrete")
	# Rounded beveled vintage lower chassis + chrome front/rear bumpers
	add_beveled_box(car, Vector3(0.0, 0.64, 0.0), Vector3(1.72, 0.68, 3.55), body_mat, Vector3.ZERO, 0.20, "metal")
	add_beveled_box(car, Vector3(0.0, 0.42, -1.80), Vector3(1.64, 0.16, 0.18), chrome_mat, Vector3.ZERO, 0.04, "metal")
	add_beveled_box(car, Vector3(0.0, 0.42, 1.80), Vector3(1.64, 0.16, 0.18), chrome_mat, Vector3.ZERO, 0.04, "metal")
	# Sloped vintage greenhouse cabin + beveled tinted glass band
	add_beveled_box(car, Vector3(0.0, 1.18, 0.18), Vector3(1.46, 0.54, 1.85), body_mat, Vector3.ZERO, 0.16, "metal")
	add_prism(car, Vector3(0.0, 1.15, -0.82), Vector3(1.42, 0.50, 0.68), glass_mat, Vector3(-16.0, 0.0, 0.0))
	add_beveled_box(car, Vector3(0.0, 1.17, 0.20), Vector3(1.50, 0.34, 1.56), glass_mat, Vector3.ZERO, 0.06, "glass")
	# Warm vintage round headlights & red taillights
	for hx in [-0.56, 0.56]:
		add_sphere(car, Vector3(hx, 0.68, -1.78), 0.13, headlight_mat, Vector3(1.0, 1.0, 0.65))
		add_sphere(car, Vector3(hx, 0.68, 1.78), 0.11, taillight_mat, Vector3(1.0, 0.85, 0.55))
	# Four sculpted torus wheels with chrome hubcaps (slightly turned into the curb like a lawful San Franciscan!)
	for wx in [-0.80, 0.80]:
		for wz in [-1.06, 1.06]:
			add_torus(car, Vector3(wx, 0.30, wz), 0.22, 0.10, tire_mat, Vector3(0.0, 12.0, 90.0), "rubber")
			add_cylinder(car, Vector3(wx, 0.30, wz), 0.13, 0.13, 0.18, chrome_mat, Vector3(0.0, 12.0, 90.0))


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

	# Telegraph Hill beveled plinth foundation extending deep into terrain
	add_beveled_box(tower, Vector3(0.0, -6.0, 0.0), Vector3(14.4, 14.0, 14.4), base_mat, Vector3.ZERO, 0.45, "concrete")
	add_beveled_box(tower, Vector3(0.0, 2.2, 0.0), Vector3(11.6, 4.4, 11.6), cream_mat, Vector3.ZERO, 0.35, "concrete")
	# Iconic 16-flute Art-Deco cylindrical concrete tower shaft
	add_fluted_column(tower, Vector3(0.0, 18.0, 0.0), 4.05, 28.0, cream_mat, 16, Vector3.ZERO, "concrete")
	# Commemorative red/gold torus collar ring
	add_torus(tower, Vector3(0.0, 5.2, 0.0), 4.35, 0.38, accent_mat, Vector3.ZERO, "metal")
	# Arched Art-Deco observation crown & glass belvedere
	add_cylinder(tower, Vector3(0.0, 32.8, 0.0), 3.45, 3.6, 3.2, glass_mat)
	for arch_i in range(8):
		var ang: float = float(arch_i) * (TAU / 8.0)
		var ax: float = cos(ang) * 3.65
		var az: float = sin(ang) * 3.65
		var rot_y: float = -rad_to_deg(ang) + 90.0
		add_curved_arch(tower, Vector3(ax, 32.4, az), 2.5, 1.35, 0.38, 0.52, cream_mat, Vector3(0.0, rot_y, 0.0), "concrete")
		add_fluted_column(tower, Vector3(cos(ang + TAU / 16.0) * 3.75, 32.6, sin(ang + TAU / 16.0) * 3.75), 0.28, 3.4, cream_mat, 6, Vector3.ZERO, "concrete")
	add_torus(tower, Vector3(0.0, 34.8, 0.0), 3.85, 0.42, cream_mat, Vector3.ZERO, "concrete")
	add_fluted_column(tower, Vector3(0.0, 36.2, 0.0), 3.65, 2.2, cream_mat, 16, Vector3.ZERO, "concrete")
	# Stepped Art-Deco ribbed dome crown + glowing Telegraph Hill beacon
	add_fluted_column(tower, Vector3(0.0, 38.6, 0.0), 2.7, 3.2, cream_mat, 12, Vector3.ZERO, "concrete")
	add_ornate_dome(tower, Vector3(0.0, 40.1, 0.0), 2.45, 1.85, cream_mat, 12, "concrete")
	add_sphere(tower, Vector3(0.0, 42.6, 0.0), 1.35, beacon_mat)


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

	# Long beveled suspension roadway deck
	add_beveled_box(vista, Vector3(bx, deck_y, -300.0), Vector3(11.4, 3.4, 420.0), gg_orange, Vector3.ZERO, 0.45, "metal")

	# Two colossal International Orange Art-Deco towers rising from the bay!
	for tz in tower_zs:
		# Beveled concrete pier bases in the bay
		add_beveled_box(vista, Vector3(bx, -14.0, tz), Vector3(28.5, 44.0, 18.5), concrete_mat, Vector3.ZERO, 1.2, "concrete")
		# Twin beveled steel legs per tower with stepped Art-Deco fluted tops & torus cable saddles
		for leg_dx in [-8.5, 8.5]:
			add_beveled_box(vista, Vector3(bx + leg_dx, 72.0, tz), Vector3(4.4, 144.0, 5.4), gg_orange, Vector3.ZERO, 0.55, "metal")
			add_fluted_column(vista, Vector3(bx + leg_dx, 146.5, tz), 2.3, 6.5, gg_orange, 8, Vector3.ZERO, "metal")
			add_torus(vista, Vector3(bx + leg_dx, 149.2, tz), 2.5, 0.65, gg_orange, Vector3(0.0, 90.0, 0.0), "metal")
		# Four iconic Art-Deco horizontal cross-braces + true curved portal arches
		for brace_y in [58.0, 86.0, 114.0, 140.0]:
			add_beveled_box(vista, Vector3(bx, brace_y, tz), Vector3(18.8, 4.2, 3.9), gg_orange, Vector3.ZERO, 0.45, "metal")
			add_curved_arch(vista, Vector3(bx, brace_y - 4.2, tz), 15.5, 4.4, 1.8, 3.2, gg_orange, Vector3.ZERO, "metal")
		# Aviation red/gold beacons on top of each tower
		add_sphere(vista, Vector3(bx - 8.5, 152.0, tz), 1.7, beacon_mat)
		add_sphere(vista, Vector3(bx + 8.5, 152.0, tz), 1.7, beacon_mat)

	# Sweeping main suspension cables approximated cleanly by beveled steel spans
	for c_dx in [-8.5, 8.5]:
		add_beveled_box(vista, Vector3(bx + c_dx, 102.0, -145.0), Vector3(1.2, 1.2, 138.0), gg_orange, Vector3(-34.0, 0.0, 0.0), 0.25, "metal")
		add_beveled_box(vista, Vector3(bx + c_dx, 98.0, -255.0), Vector3(1.2, 1.2, 110.0), gg_orange, Vector3(32.0, 0.0, 0.0), 0.25, "metal")
		add_beveled_box(vista, Vector3(bx + c_dx, 98.0, -345.0), Vector3(1.2, 1.2, 110.0), gg_orange, Vector3(-32.0, 0.0, 0.0), 0.25, "metal")
		add_beveled_box(vista, Vector3(bx + c_dx, 102.0, -455.0), Vector3(1.2, 1.2, 138.0), gg_orange, Vector3(34.0, 0.0, 0.0), 0.25, "metal")

	# Distant Alcatraz Island sculpted rock silhouette in the bay
	add_sculpted_rock(vista, Vector3(-210.0, -26.0, -475.0), 26.0, concrete_mat, 3, Vector3(1.35, 0.48, 0.85), Vector3.ZERO, "rock")
	add_beveled_box(vista, Vector3(-206.0, -10.0, -475.0), Vector3(32.0, 14.0, 14.0), concrete_mat, Vector3.ZERO, 0.85, "concrete")
	add_fluted_column(vista, Vector3(-224.0, -2.0, -472.0), 2.2, 22.0, concrete_mat, 10, Vector3.ZERO, "concrete")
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
	add_beveled_box(skyline, Vector3(px - 11.0, 62.0, pz), Vector3(7.0, 72.0, 8.0), pyramid_mat, Vector3.ZERO, 0.55, "concrete")
	add_beveled_box(skyline, Vector3(px + 11.0, 62.0, pz), Vector3(7.0, 72.0, 8.0), pyramid_mat, Vector3.ZERO, 0.55, "concrete")
	add_sphere(skyline, Vector3(px, 164.0, pz), 1.8, beacon_mat)

	# Surrounding misty Financial District beveled high-rises
	var towers: Array[Vector4] = [
		Vector4(152.0, 52.0, -295.0, 96.0),
		Vector4(122.0, 44.0, -265.0, 82.0),
		Vector4(160.0, 62.0, -395.0, 118.0),
		Vector4(130.0, 48.0, -440.0, 92.0),
		Vector4(148.0, 38.0, -210.0, 74.0),
	]
	for t_vec in towers:
		add_beveled_box(skyline, Vector3(t_vec.x, t_vec.y, t_vec.z), Vector3(18.0, t_vec.w, 18.0), haze_mat, Vector3.ZERO, 0.95, "concrete")


func _populate_level_hazards(parent: Node3D) -> void:
	_build_adult_set_pieces()
	_build_sf_platformer_challenges(parent)

	var rng := RandomNumberGenerator.new()
	rng.seed = 1501
	var max_x := maxf(1.5, path_half_width - 1.3)
	var z_min := Z_START - 0.94 * total_length
	var z_max := Z_START - 20.0
	var used_obs_zs: Array[float] = []
	var upper_obs_anchors: Array[Vector2] = []

	var place_spaced_obs_z := func(raw_z: float) -> float:
		var candidate := _nudge_z_outside_chasms(clampf(raw_z, z_min, z_max), 6.0)
		for shift in [0.0, -6.8, 6.8, -13.6, 13.6, -20.4, 20.4, -27.2, 27.2]:
			var test_z := _nudge_z_outside_chasms(clampf(candidate + shift, z_min, z_max), 6.0)
			var clear := true
			for prev_z in used_obs_zs:
				if absf(test_z - prev_z) < 6.4:
					clear = false
					break
			if clear:
				used_obs_zs.append(test_z)
				return test_z
		used_obs_zs.append(candidate)
		return candidate

	# 1. 18 Rabid Bay Seagulls chasing & latching onto the third leg + spraying red liquid!
	var gull_ts: Array[float] = progressive_ts(18, 0.05, 0.94, 1.65, 1101)
	for idx in range(gull_ts.size()):
		var gt: float = gull_ts[idx]
		var gz: float = _nudge_z_outside_chasms(Z_START - gt * total_length, 6.0)
		var side: float = -1.0 if (idx % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.28, 1.0) * max_x
		spawn_themed_biter(gz, x_off, _build_bay_seagull_visual(), {
			"name": "Rabid Bay Seagull",
			"patrol_radius": 3.8,
			"move_speed": 4.0,
			"detect_radius": 8.0,
			"latch_duration": 1.75,
			"tug_force": 34.0,
			"hit_radius": 1.0,
		})

	# 2. 9 Rampaging Sea Lions patrolling across the steep street with knockback barks!
	var lion_ts: Array[float] = progressive_ts(9, 0.16, 0.94, 1.85, 1201)
	for idx in range(lion_ts.size()):
		var lt: float = lion_ts[idx]
		var lz: float = _nudge_z_outside_chasms(Z_START - lt * total_length, 6.0)
		var side: float = 1.0 if (idx % 2 == 0) else -1.0
		var x_off: float = side * rng.randf_range(0.20, 0.72) * max_x
		spawn_themed_patrol(lz, x_off, _build_rampaging_sea_lion_visual(), {
			"name": "Rampaging Sea Lion",
			"patrol_radius": 4.4,
			"move_speed": 2.9,
			"knockback_impulse": 19.0,
			"hit_radius": 1.45,
			"cooldown": 2.4,
		})

	# 3. 11 Runaway Mini Cable Cars gliding back & forth across Lombard Street (MOVING_CROSSER)
	var trolley_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 1301)
	for idx in range(trolley_ts.size()):
		var tz: float = float(place_spaced_obs_z.call(Z_START - trolley_ts[idx] * total_length))
		var x_off: float = rng.randf_range(-0.22, 0.22) * max_x
		spawn_themed_obstacle(tz, x_off, _build_mini_cable_car_visual(), {
			"kind": 1,
			"speed": 1.75 + float(idx % 3) * 0.14,
			"travel_span": maxf(3.2, max_x - absf(x_off)),
			"knock_impulse": 17.5,
			"zone_radius": 2.1,
		})
		if difficulty_at_z(tz) > 0.6:
			upper_obs_anchors.append(Vector2(tz, x_off))

	# 4. 11 Foggy Steam Manhole Vents periodically blasting steam upward (GEYSER_BOUNCE)
	var steam_ts: Array[float] = progressive_ts(11, 0.07, 0.93, 1.7, 1401)
	for idx in range(steam_ts.size()):
		var sz: float = float(place_spaced_obs_z.call(Z_START - steam_ts[idx] * total_length))
		var side: float = -1.0 if (idx % 2 == 0) else 1.0
		var x_off: float = side * rng.randf_range(0.22, 0.95) * max_x
		spawn_themed_obstacle(sz, x_off, _build_steam_manhole_visual(), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.85 + float(idx % 3) * 0.25,
			"knock_impulse": 28.0,
			"zone_radius": 2.2,
		})
		if difficulty_at_z(sz) > 0.6:
			upper_obs_anchors.append(Vector2(sz, x_off))

	# 5. Pair 4 extra flanker seagulls near upper obstacles (t > 0.6) for an intense summit push
	var pair_count := mini(4, upper_obs_anchors.size())
	for p_idx in range(pair_count):
		var anchor_idx := int((float(p_idx) + 0.5) * float(upper_obs_anchors.size()) / float(pair_count))
		var anchor: Vector2 = upper_obs_anchors[clampi(anchor_idx, 0, upper_obs_anchors.size() - 1)]
		var flank_side: float = (-signf(anchor.y) if absf(anchor.y) > 0.8 else (1.0 if p_idx % 2 == 0 else -1.0))
		var bz: float = _nudge_z_outside_chasms(anchor.x + 3.4, 6.0)
		var bx: float = flank_side * rng.randf_range(0.45, 0.95) * max_x
		spawn_themed_biter(bz, bx, _build_bay_seagull_visual(), {
			"name": "Rabid Bay Seagull",
			"patrol_radius": 3.5,
			"move_speed": 4.1,
			"detect_radius": 8.0,
			"latch_duration": 1.75,
			"tug_force": 34.0,
			"hit_radius": 1.0,
		})


func _build_bay_seagull_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "RabidBaySeagull"

	var white_mat := make_mat(Color(0.95, 0.96, 0.98), 0.72)
	var wing_grey := make_mat(Color(0.56, 0.60, 0.66), 0.68)
	var tip_black := make_mat(Color(0.10, 0.11, 0.13), 0.60)
	var beak_yellow := make_mat(Color(0.98, 0.78, 0.12), 0.36)
	var angry_red := make_mat(Color(1.0, 0.14, 0.10), 0.20, 0.0, Color(1.0, 0.16, 0.10), 1.6)
	var feet_orange := make_mat(Color(0.94, 0.46, 0.12), 0.55)

	# Plump gull torso & tail feathers (facing +Z)
	add_sphere(root, Vector3(0.0, 0.52, 0.0), 0.34, white_mat, Vector3(0.85, 0.78, 1.38))
	add_prism(root, Vector3(0.0, 0.54, -0.50), Vector3(0.36, 0.14, 0.44), white_mat, Vector3(-12.0, 0.0, 0.0))

	# Wide spread flapping grey wings with black tips
	add_box(root, Vector3(-0.56, 0.64, -0.02), Vector3(0.78, 0.08, 0.38), wing_grey, Vector3(4.0, 10.0, 22.0))
	add_box(root, Vector3(0.56, 0.64, -0.02), Vector3(0.78, 0.08, 0.38), wing_grey, Vector3(4.0, -10.0, -22.0))
	add_box(root, Vector3(-0.98, 0.78, -0.08), Vector3(0.30, 0.07, 0.28), tip_black, Vector3(4.0, 14.0, 26.0))
	add_box(root, Vector3(0.98, 0.78, -0.08), Vector3(0.30, 0.07, 0.28), tip_black, Vector3(4.0, -14.0, -26.0))

	# Neck, head, sharp hooked yellow beak, and angry glowing red eyes
	add_sphere(root, Vector3(0.0, 0.78, 0.36), 0.22, white_mat)
	add_prism(root, Vector3(0.0, 0.76, 0.66), Vector3(0.14, 0.14, 0.38), beak_yellow, Vector3(90.0, 0.0, 0.0))
	add_sphere(root, Vector3(-0.11, 0.84, 0.49), 0.048, angry_red)
	add_sphere(root, Vector3(0.11, 0.84, 0.49), 0.048, angry_red)

	# Scrappy orange legs & webbed feet
	add_cylinder(root, Vector3(-0.12, 0.18, 0.04), 0.03, 0.03, 0.34, feet_orange)
	add_cylinder(root, Vector3(0.12, 0.18, 0.04), 0.03, 0.03, 0.34, feet_orange)
	add_box(root, Vector3(-0.12, 0.03, 0.10), Vector3(0.16, 0.04, 0.20), feet_orange)
	add_box(root, Vector3(0.12, 0.03, 0.10), Vector3(0.16, 0.04, 0.20), feet_orange)
	return root


func _build_rampaging_sea_lion_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "RampagingSeaLion"

	var hide_dark := make_mat(Color(0.24, 0.17, 0.13), 0.48, 0.06)
	var belly_tan := make_mat(Color(0.46, 0.34, 0.24), 0.56)
	var fang_white := make_mat(Color(0.96, 0.95, 0.90), 0.35)
	var bandana_red := make_mat(Color(0.86, 0.16, 0.14), 0.50)
	var angry_eye := make_mat(Color(1.0, 0.32, 0.08), 0.20, 0.0, Color(1.0, 0.35, 0.10), 1.5)
	var whisker_mat := make_mat(Color(0.92, 0.89, 0.82), 0.45)

	# Chunky barrel torso & tail flipper
	add_capsule(root, Vector3(0.0, 0.72, -0.05), 0.52, 1.35, hide_dark, Vector3(62.0, 0.0, 0.0))
	add_sphere(root, Vector3(0.0, 0.68, 0.22), 0.42, belly_tan, Vector3(0.90, 0.95, 0.80))
	add_box(root, Vector3(0.0, 0.26, -0.96), Vector3(0.68, 0.16, 0.52), hide_dark, Vector3(14.0, 0.0, 0.0))

	# Wide muscular front flippers slapping the asphalt
	add_capsule(root, Vector3(-0.68, 0.28, 0.20), 0.13, 0.68, hide_dark, Vector3(0.0, 20.0, 72.0))
	add_capsule(root, Vector3(0.68, 0.28, 0.20), 0.13, 0.68, hide_dark, Vector3(0.0, -20.0, -72.0))

	# Thick neck, red cable-car bandana, barking head & curved whiskers/fangs
	add_cylinder(root, Vector3(0.0, 1.18, 0.44), 0.30, 0.42, 0.55, hide_dark, Vector3(24.0, 0.0, 0.0))
	add_torus(root, Vector3(0.0, 1.10, 0.42), 0.39, 0.09, bandana_red, Vector3(24.0, 0.0, 0.0), "fabric")
	add_sphere(root, Vector3(0.0, 1.52, 0.58), 0.34, hide_dark)
	add_sphere(root, Vector3(0.0, 1.46, 0.88), 0.20, belly_tan, Vector3(1.15, 0.82, 1.10))
	add_sphere(root, Vector3(-0.14, 1.62, 0.84), 0.06, angry_eye)
	add_sphere(root, Vector3(0.14, 1.62, 0.84), 0.06, angry_eye)
	add_horn(root, Vector3(-0.08, 1.38, 0.96), 0.036, 0.16, fang_white, 0.18, Vector3(180.0, 0.0, 0.0), "organic")
	add_horn(root, Vector3(0.08, 1.38, 0.96), 0.036, 0.16, fang_white, 0.18, Vector3(180.0, 0.0, 0.0), "organic")
	for w_s in [-1.0, 1.0]:
		add_horn(root, Vector3(w_s * 0.13, 1.44, 0.96), 0.016, 0.32, whisker_mat, 0.22, Vector3(0.0, 0.0, -w_s * 84.0), "organic")
	return root


func _build_mini_cable_car_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "RunawayMiniCableCar"

	var trolley_red := make_mat(Color(0.82, 0.16, 0.14), 0.32, 0.25)
	var gold_trim := make_mat(Color(0.96, 0.78, 0.22), 0.24, 0.78, Color(1.0, 0.82, 0.26), 0.30)
	var cream_roof := make_mat(Color(0.95, 0.91, 0.82), 0.65)
	var wood_deck := make_mat(Color(0.42, 0.25, 0.14), 0.78)
	var glass_mat := make_mat(Color(0.20, 0.36, 0.48), 0.16, 0.40)
	var iron_mat := make_mat(Color(0.14, 0.15, 0.17), 0.40, 0.72)
	var headlight_mat := make_mat(Color(1.0, 0.94, 0.68), 0.15, 0.0, Color(1.0, 0.90, 0.52), 1.9)

	# Oriented along X (glides back & forth across Lombard Street)
	add_beveled_box(root, Vector3(0.0, 0.32, 0.0), Vector3(3.3, 0.24, 1.55), wood_deck, Vector3.ZERO, 0.06, "wood")
	add_beveled_box(root, Vector3(0.0, 0.82, 0.0), Vector3(2.9, 0.78, 1.48), trolley_red, Vector3.ZERO, 0.10, "wood")
	add_beveled_box(root, Vector3(0.0, 0.82, 0.0), Vector3(3.0, 0.14, 1.54), gold_trim, Vector3.ZERO, 0.03, "metal")
	add_beveled_box(root, Vector3(0.0, 1.48, 0.0), Vector3(2.55, 0.56, 1.38), glass_mat, Vector3.ZERO, 0.07, "glass")
	# Beveled cream roof + raised clerestory monitor + brass bell
	add_beveled_box(root, Vector3(0.0, 1.84, 0.0), Vector3(3.15, 0.18, 1.62), cream_roof, Vector3.ZERO, 0.06, "wood")
	add_beveled_box(root, Vector3(0.0, 2.02, 0.0), Vector3(2.35, 0.20, 1.05), trolley_red, Vector3.ZERO, 0.05, "wood")
	add_cylinder(root, Vector3(0.0, 2.24, 0.0), 0.10, 0.20, 0.24, gold_trim)
	# Glowing brass headlights with torus bezels on both ends
	for ex in [-1.52, 1.52]:
		add_sphere(root, Vector3(ex, 0.92, 0.0), 0.18, headlight_mat)
		add_torus(root, Vector3(ex, 0.92, 0.0), 0.19, 0.035, gold_trim, Vector3(0.0, 0.0, 90.0), "metal")
	# Four flanged steel trolley wheels
	for wx in [-1.05, 1.05]:
		for wz in [-0.74, 0.74]:
			add_torus(root, Vector3(wx, 0.22, wz), 0.17, 0.06, iron_mat, Vector3(90.0, 0.0, 0.0), "metal")
	return root


func _build_steam_manhole_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "FoggySteamManhole"

	var iron_mat := make_mat(Color(0.22, 0.23, 0.26), 0.52, 0.75)
	var hazard_ring := make_mat(Color(0.95, 0.68, 0.14), 0.42, 0.20, Color(0.95, 0.60, 0.10), 0.45)
	var steam_mat := make_mat(Color(0.92, 0.96, 1.0), 0.92, 0.0, Color(0.72, 0.88, 1.0), 0.45, 0.56)

	# Heavy cast-iron SF street manhole cover + warning rim flush on asphalt
	add_cylinder(root, Vector3(0.0, 0.05, 0.0), 1.08, 1.14, 0.10, hazard_ring)
	add_cylinder(root, Vector3(0.0, 0.08, 0.0), 0.92, 0.95, 0.10, iron_mat)
	# Billowing Karl-the-Fog steam plume column (scales upward dramatically on eruption!)
	add_cylinder(root, Vector3(0.0, 0.95, 0.0), 0.42, 0.72, 1.70, steam_mat)
	add_sphere(root, Vector3(-0.22, 1.55, 0.12), 0.52, steam_mat)
	add_sphere(root, Vector3(0.24, 1.80, -0.10), 0.48, steam_mat)
	add_sphere(root, Vector3(0.0, 2.05, 0.04), 0.58, steam_mat)
	return root


func _nudge_z_outside_chasms(z: float, margin: float = 6.0) -> float:
	var cand := nudge_z_clear_of_chasms(z, margin)
	var z_min := Z_START - 0.945 * total_length
	var z_max := Z_START - 20.0
	cand = clampf(cand, z_min, z_max)
	# Also keep obstacles/enemies cleanly off sheer cliff faces & elevator/spring terraces!
	for cs in _cliff_steps:
		var c_z := Z_START - float(cs["t"]) * total_length
		var lo := c_z - 9.0
		var hi := c_z + 9.0
		if cand >= lo and cand <= hi:
			cand = (hi + 1.0) if (absf(hi - cand) <= absf(cand - lo) and hi + 1.0 <= z_max) else maxf(z_min, lo - 1.0)
	return cand


func _build_sf_platformer_challenges(parent: Node3D) -> void:
	## All 7 Adult-Early San Francisco platformer set-pieces are built directly into
	## the 2 REAL sheer vertical cliff steps (t=0.22, t=0.62) and 4 TRUE carved void
	## gaps (t=0.370..0.3995, 0.540..0.5695, 0.720..0.7477, 0.785..0.8145) plus an
	## overhead swinging cable-car pendulum on solid ground (t=0.89).
	var place_plat_sign := func(z_pos: float, side: float, text: String) -> void:
		var sp := sample_spine(z_pos)
		var hw := float(sp["half_width"])
		var sx := float(sp["x"]) + side * (hw - 1.05)
		spawn_sign(parent, Vector3(sx, sample_surface_y(sx, z_pos), z_pos), text, -side * 18.0)

	# -------------------------------------------------------------------------
	# 1. SHEER CLIFF STEP 1 (t = 0.22, +6.2m) — Cable-Car Street-Lift Elevator!
	# -------------------------------------------------------------------------
	var cs1_z := Z_START - 0.22 * total_length
	var cs1_bot_z := cs1_z + 4.4
	var cs1_top_z := cs1_z - 4.4
	var cs1_bot_sp := sample_spine(cs1_bot_z)
	var cs1_top_sp := sample_spine(cs1_top_z)
	var cs1_x := float(cs1_bot_sp["x"])
	var cs1_bot_y := float(cs1_bot_sp["y"])
	var cs1_top_y := float(cs1_top_sp["y"])
	var cs1_travel := maxf(5.0, (cs1_top_y - cs1_bot_y) + 0.35)
	var elev_deck_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(cs1_bot_z + 4.5, -1.0, "SHEER NOB HILL CLIFF!\nRIDE THE CABLE-CAR STREET LIFT UP!")

	register_moving_platform(MovingPlatformKit.spawn_elevator(
		_hazards_root,
		Vector3(cs1_x, cs1_bot_y + 0.30, cs1_bot_z - 0.6),
		cs1_travel,
		elev_deck_size,
		PlatformThemeFactory.make_deck_visual("san_francisco", elev_deck_size),
		{
			"name": "SFStreetLiftElevator",
			"speed": 2.0,
			"pause_sec": 1.0,
		}
	))

	# -------------------------------------------------------------------------
	# 2. VOID GAP 1 (t = 0.370..0.3995, ~16.5m) — 2-Deck Lateral Cable-Car Shuttles!
	# -------------------------------------------------------------------------
	var vg1_z_start := Z_START - 0.370 * total_length
	var vg1_z_end := Z_START - 0.3995 * total_length
	var vg1_y_start := float(sample_spine(vg1_z_start + 1.5)["y"])
	var vg1_y_end := float(sample_spine(vg1_z_end - 1.5)["y"])
	var shut_size := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg1_z_start + 5.2, 1.0, "LOMBARD STREET CHASM!\nHOP THE OPPOSITE-PHASE CABLE-CAR SHUTTLES!")

	var shut1_z := lerpf(vg1_z_start, vg1_z_end, 0.32)
	var shut1_sp := sample_spine(shut1_z)
	register_moving_platform(MovingPlatformKit.spawn_shuttle(
		_hazards_root,
		Vector3(float(shut1_sp["x"]), lerpf(vg1_y_start, vg1_y_end, 0.32) + 0.12, shut1_z),
		2.8,
		shut_size,
		PlatformThemeFactory.make_deck_visual("san_francisco", shut_size),
		{
			"name": "SFCableCarShuttle_1",
			"speed": 1.55,
			"pause_sec": 0.80,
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
		PlatformThemeFactory.make_deck_visual("san_francisco", shut_size),
		{
			"name": "SFCableCarShuttle_2",
			"speed": 1.55,
			"pause_sec": 0.80,
			"phase": 4.41,
		}
	))

	# -------------------------------------------------------------------------
	# 3. VOID GAP 2 (t = 0.540..0.5695, ~16.5m) — 2 Living Themed NPC-Carried Decks!
	# -------------------------------------------------------------------------
	var vg2_z_start := Z_START - 0.540 * total_length
	var vg2_z_end := Z_START - 0.5695 * total_length
	var vg2_y_start := float(sample_spine(vg2_z_start + 1.5)["y"])
	var vg2_y_end := float(sample_spine(vg2_z_end - 1.5)["y"])
	var carrier_deck := Vector3(5.4, 0.55, 4.8)
	place_plat_sign.call(vg2_z_start + 5.2, -1.0, "BAY FOG ABYSS!\nRIDE THE LIVING BAY CARRIER DECKS!")

	for c_i in range(2):
		var frac := 0.32 if c_i == 0 else 0.68
		var cz := lerpf(vg2_z_start, vg2_z_end, frac)
		var csp := sample_spine(cz)
		register_moving_platform(MovingPlatformKit.spawn_npc_carrier(
			_hazards_root,
			Vector3(float(csp["x"]), lerpf(vg2_y_start, vg2_y_end, frac) + 0.12, cz),
			2.8,
			carrier_deck,
			PlatformThemeFactory.make_npc_carrier_visual("san_francisco", carrier_deck),
			{
				"name": "SFNpcCarrier_%d" % (c_i + 1),
				"speed": 1.50,
				"pause_sec": 0.78,
				"phase": 0.0 if c_i == 0 else 4.5,
				"bob_height": 0.16,
				"bob_freq": 4.2,
			}
		))

	# -------------------------------------------------------------------------
	# 4. SHEER CLIFF STEP 2 (t = 0.62, +6.5m) — Twin Steam-Vent Spring-Pads!
	# -------------------------------------------------------------------------
	var cs2_z := Z_START - 0.62 * total_length
	var cs2_bot_z := cs2_z + 4.4
	var cs2_bot_sp := sample_spine(cs2_bot_z)
	var cs2_x := float(cs2_bot_sp["x"])
	var cs2_bot_y := float(cs2_bot_sp["y"])
	place_plat_sign.call(cs2_bot_z + 4.6, 1.0, "HIGH TELEGRAPH LEDGE!\nSTEP ON A STEAM-VENT SPRING-PAD TO LAUNCH UP!")

	for s_i in range(2):
		var sx := cs2_x + (-2.0 if s_i == 0 else 2.0)
		register_moving_platform(MovingPlatformKit.spawn_spring_pad(
			_hazards_root,
			Vector3(sx, cs2_bot_y + 0.24, cs2_bot_z - 0.6),
			2.2,
			Vector3(0.0, 22.0, -11.5),
			PlatformThemeFactory.make_spring_pad_visual("san_francisco", 2.2),
			{
				"name": "SFSteamVentSpringPad_%d" % (s_i + 1),
				"callout": "STEAM VENT LAUNCH!",
				"cooldown": 0.55,
			}
		))

	# -------------------------------------------------------------------------
	# 5. VOID GAP 3 (t = 0.720..0.7477, ~15.5m) — Horizontal Carousel Orbiter!
	# -------------------------------------------------------------------------
	var vg3_z_start := Z_START - 0.720 * total_length
	var vg3_z_end := Z_START - 0.7477 * total_length
	var vg3_mid_z := (vg3_z_start + vg3_z_end) * 0.5
	var vg3_y_start := float(sample_spine(vg3_z_start + 1.5)["y"])
	var vg3_y_end := float(sample_spine(vg3_z_end - 1.5)["y"])
	var vg3_mid_sp := sample_spine(vg3_mid_z)
	var carousel_deck := Vector3(4.6, 0.55, 4.6)
	place_plat_sign.call(vg3_z_start + 5.0, -1.0, "CABLE-CAR TURNTABLE VOID!\nRIDE THE SPINNING CAROUSEL ACROSS!")

	register_moving_platform(MovingPlatformKit.spawn_orbiter(
		_hazards_root,
		Vector3(float(vg3_mid_sp["x"]), (vg3_y_start + vg3_y_end) * 0.5 + 0.12, vg3_mid_z),
		5.4,
		4,
		carousel_deck,
		func() -> Node3D: return PlatformThemeFactory.make_deck_visual("san_francisco", carousel_deck),
		{
			"name": "SFCarouselOrbiter",
			"vertical_wheel": false,
			"speed": 0.65,
		}
	))

	# -------------------------------------------------------------------------
	# 6. VOID GAP 4 (t = 0.785..0.8145, ~16.5m) — 4-Block Rhythm Phase-Block Bridge!
	# -------------------------------------------------------------------------
	var vg4_z_start := Z_START - 0.785 * total_length
	var vg4_z_end := Z_START - 0.8145 * total_length
	var vg4_y_start := float(sample_spine(vg4_z_start + 1.5)["y"])
	var vg4_y_end := float(sample_spine(vg4_z_end - 1.5)["y"])
	var phase_size := Vector3(5.0, 0.55, 4.4)
	var phase_fracs: Array[float] = [0.20, 0.40, 0.60, 0.80]
	var phase_x_offs: Array[float] = [-1.0, 1.0, -1.0, 1.0]
	place_plat_sign.call(vg4_z_start + 5.2, 1.0, "RHYTHM PHASE BRIDGE!\nHOP TO THE BEAT — ALTERNATING BLOCKS!")

	for p_idx in range(phase_fracs.size()):
		var frac := phase_fracs[p_idx]
		var pz := lerpf(vg4_z_start, vg4_z_end, frac)
		var psp := sample_spine(pz)
		var px := float(psp["x"]) + phase_x_offs[p_idx]
		var py := lerpf(vg4_y_start, vg4_y_end, frac) + 0.12
		var group_idx := p_idx % 2
		var accent := Color(0.24, 0.82, 1.0) if group_idx == 0 else Color(1.0, 0.48, 0.18)
		register_moving_platform(MovingPlatformKit.spawn_phase_block(
			_hazards_root,
			Vector3(px, py, pz),
			phase_size,
			PlatformThemeFactory.make_deck_visual("san_francisco", phase_size, accent),
			{
				"name": "SFPhaseBlock_%d" % (p_idx + 1),
				"group_idx": group_idx,
				"beat_period": 2.8,
				"warn_window": 0.60,
			}
		))

	# -------------------------------------------------------------------------
	# 7. SOLID GROUND PENDULUM (t = 0.89) — Overhead Swinging Golden Gate Pendulum!
	# -------------------------------------------------------------------------
	var pend_z := _nudge_z_outside_chasms(Z_START - 0.89 * total_length, 6.0)
	var pend_sp := sample_spine(pend_z)
	var pend_x := float(pend_sp["x"])
	var pend_y := float(pend_sp["y"])
	var pend_arm := 4.9
	var pend_bob_r := 1.05
	place_plat_sign.call(pend_z + 5.8, -1.0, "SWINGING PENDULUM AHEAD!\nTIME YOUR DASH UNDER THE GOLDEN GATE BELL!")

	register_moving_platform(MovingPlatformKit.spawn_pendulum(
		_hazards_root,
		Vector3(pend_x, pend_y + pend_arm + 1.45, pend_z),
		pend_arm,
		pend_bob_r,
		PlatformThemeFactory.make_pendulum_visual("san_francisco", pend_arm, pend_bob_r),
		{
			"name": "SFOverheadPendulum",
			"visual_at_pivot": true,
			"max_angle_deg": 48.0,
			"speed": 1.65,
			"knock_speed": 13.0,
		}
	))


func _build_adult_set_pieces() -> void:
	# 1. Early Adult 3rd-Leg Tutorial Signs (Cast-Vault, LMB Swing, Q/E Roll)
	var tut_signs: Array[Dictionary] = [
		{
			"t": 0.042,
			"side": -1.0,
			"text": "ADULT 3RD LEG UNLOCKED!\nHOLD LMB + DRAG TO SWING & CAST-VAULT!",
		},
		{
			"t": 0.085,
			"side": 1.0,
			"text": "STEEP HILL PRO TIP:\nTAP Q / E TO ROLL & BRACE ON LEDGES!",
		},
	]
	for ts in tut_signs:
		var tz: float = _nudge_z_outside_chasms(Z_START - float(ts["t"]) * total_length, 6.0)
		var tsp: Dictionary = sample_spine(tz)
		var thw: float = float(tsp["half_width"])
		var side_f: float = float(ts["side"])
		var sx: float = float(tsp["x"]) + side_f * (thw - 1.15)
		var sy: float = sample_surface_y(sx, tz)
		spawn_sign(_course_root, Vector3(sx, sy, tz), str(ts["text"]), -side_f * 18.0)

	# 2. Bay Wind Express Lane (t = 0.255..0.295, cleanly after Cliff Step 1) — glowing Bay vortex launcher lane!
	var exp_sign_z: float = _nudge_z_outside_chasms(Z_START - 0.250 * total_length, 6.0)
	var exp_sign_sp: Dictionary = sample_spine(exp_sign_z)
	var exp_sign_x: float = float(exp_sign_sp["x"]) + (float(exp_sign_sp["half_width"]) - 1.15)
	spawn_sign(
		_course_root,
		Vector3(exp_sign_x, sample_surface_y(exp_sign_x, exp_sign_z), exp_sign_z),
		"BAY WIND EXPRESS LANE!\nDODGE OR RIDE THE BAY VORTEX LAUNCHERS!",
		-18.0
	)

	var lane_gold := make_mat(Color(1.0, 0.80, 0.20), 0.30, 0.20, Color(1.0, 0.76, 0.16), 1.35)
	var lane_cyan := make_mat(Color(0.32, 0.90, 1.0), 0.25, 0.10, Color(0.28, 0.88, 1.0), 1.45)
	for step_i in range(6):
		var lt: float = lerpf(0.256, 0.294, float(step_i) / 5.0)
		var lz: float = Z_START - lt * total_length
		var over_chasm := false
		for ch in _planned_chasms:
			if lz <= float(ch["z_start"]) + 4.5 and lz >= float(ch["z_end"]) - 4.5:
				over_chasm = true
				break
		if over_chasm:
			continue
		var lsp: Dictionary = sample_spine(lz)
		var lcx: float = float(lsp["x"])
		var slope_deg: float = rad_to_deg(float(lsp["slope_rad"]))
		var fwd: Vector3 = lsp["forward"] as Vector3
		var yaw_deg: float = rad_to_deg(atan2(-fwd.x, -fwd.z))
		var rot_v := Vector3(slope_deg, yaw_deg, 0.0)
		# Flat glowing lane boundary rails & forward chevrons (zero collision)
		for edge_x: float in [-2.0, 2.0]:
			var ex: float = lcx + edge_x
			var ey: float = sample_surface_y(ex, lz) + 0.04
			add_box(_course_root, Vector3(ex, ey, lz), Vector3(0.18, 0.04, 4.4), lane_gold, rot_v, false)
		var cy_mid: float = sample_surface_y(lcx, lz) + 0.05
		add_box(_course_root, Vector3(lcx - 0.55, cy_mid, lz), Vector3(0.22, 0.04, 1.55), lane_cyan, Vector3(slope_deg, yaw_deg + 32.0, 0.0), false)
		add_box(_course_root, Vector3(lcx + 0.55, cy_mid, lz), Vector3(0.22, 0.04, 1.55), lane_cyan, Vector3(slope_deg, yaw_deg - 32.0, 0.0), false)

	var vortex_idx := 0
	for boost_t: float in [0.260, 0.276, 0.292]:
		var bz: float = _nudge_z_outside_chasms(Z_START - boost_t * total_length, 6.0)
		spawn_themed_obstacle(bz, 0.0, _build_bay_tailwind_visual(), {
			"kind": ThemedObstacleScript.ObstacleKind.GEYSER_BOUNCE,
			"burst_interval": 2.35,
			"knock_impulse": 28.0 + float(vortex_idx) * 2.5,
			"zone_radius": 3.3,
			"no_difficulty_scale": true,
			"bypass_rules": true,
		})
		vortex_idx += 1

	# 3. Narrow Cable-Car Squeeze Alley (t = 0.43..0.455) preceded by glowing Wank It pickup + funny sign
	var alley_z: float = _nudge_z_outside_chasms(Z_START - 0.452 * total_length, 6.0)
	var wank_z: float = _nudge_z_outside_chasms(alley_z + 12.5, 6.0)
	if wank_z <= alley_z + 4.0:
		wank_z = _nudge_z_outside_chasms(alley_z + 24.0, 6.0)
	spawn_wank_it(wank_z, 0.0)
	var wank_sp: Dictionary = sample_spine(wank_z)
	var wank_sign_x: float = float(wank_sp["x"]) - (float(wank_sp["half_width"]) - 1.15)
	var wank_sign_z: float = _nudge_z_outside_chasms(wank_z + 1.4, 6.0)
	spawn_sign(
		_course_root,
		Vector3(wank_sign_x, sample_surface_y(wank_sign_x, wank_sign_z), wank_sign_z),
		"CABLE-CAR SQUEEZE ALLEY!\nGRAB 'WANK IT' TO SHRINK YOUR 3RD LEG!",
		18.0
	)
	_build_cable_car_squeeze_alley(alley_z)

	# 4. Cracked Brick Roadblock (t = 0.660, cleanly after Cliff Step 2) preceded by glowing ED Pill pickup + funny sign
	var wall_z: float = _nudge_z_outside_chasms(Z_START - 0.660 * total_length, 6.0)
	var pill_z: float = _nudge_z_outside_chasms(wall_z + 11.5, 6.0)
	if pill_z <= wall_z + 4.0:
		pill_z = _nudge_z_outside_chasms(wall_z + 22.0, 6.0)
	spawn_ed_pill(pill_z, 0.0)
	var pill_sp: Dictionary = sample_spine(pill_z)
	var pill_sign_x: float = float(pill_sp["x"]) + (float(pill_sp["half_width"]) - 1.15)
	var pill_sign_z: float = _nudge_z_outside_chasms(pill_z + 1.4, 6.0)
	spawn_sign(
		_course_root,
		Vector3(pill_sign_x, sample_surface_y(pill_sign_x, pill_sign_z), pill_sign_z),
		"CRACKED BRICK ROADBLOCK!\nPOP THE ED PILL & SMASH STRAIGHT THROUGH!",
		-18.0
	)
	var wall_sp: Dictionary = sample_spine(wall_z)
	var wall_x: float = float(wall_sp["x"])
	var wall_y: float = sample_surface_y(wall_x, wall_z)
	var wall_w: float = float(wall_sp["half_width"]) * 1.85
	var brick_wall := LevelTerrainToys.spawn_breakable_wall(
		_hazards_root,
		Vector3(wall_x, wall_y, wall_z),
		wall_w,
		3.9,
		Color(0.66, 0.28, 0.20),
		Color(1.0, 0.72, 0.22),
		_player_node
	)
	if is_instance_valid(brick_wall):
		_terrain_toys.append(brick_wall)


func _build_cable_car_squeeze_alley(alley_z: float) -> void:
	var sp: Dictionary = sample_spine(alley_z)
	var cx: float = float(sp["x"])
	var hw: float = float(sp["half_width"])
	var slope_deg: float = rad_to_deg(float(sp["slope_rad"]))
	var fwd: Vector3 = sp["forward"] as Vector3
	var yaw_deg: float = rad_to_deg(atan2(-fwd.x, -fwd.z))

	var trolley_red := make_mat(Color(0.82, 0.16, 0.14), 0.36, 0.22)
	var cream_trim := make_mat(Color(0.95, 0.91, 0.82), 0.65)
	var gold_stripe := make_mat(Color(0.96, 0.78, 0.22), 0.26, 0.75, Color(1.0, 0.80, 0.22), 0.35)
	var hazard_amber := make_mat(Color(1.0, 0.68, 0.14), 0.32, 0.15, Color(1.0, 0.62, 0.10), 0.95)

	# Leave a tight 3.2m central gap (half_gap = 1.6m) between two grounded cable-car barricades
	var half_gap: float = 1.60
	var bar_w: float = maxf(2.2, hw - half_gap + 0.65)
	var bar_h: float = 3.10
	var bar_len: float = 6.20
	var rot_v := Vector3(slope_deg, yaw_deg, 0.0)

	for side_i in [-1, 1]:
		var s_f: float = float(side_i)
		var bx: float = cx + s_f * (half_gap + bar_w * 0.5)
		var by: float = sample_surface_y(bx, alley_z)
		# Solid cable-car hull collider
		add_box(_course_root, Vector3(bx, by + bar_h * 0.5 - 0.15, alley_z), Vector3(bar_w, bar_h, bar_len), trolley_red, rot_v, true)
		# Cream roof & gold belt trim (non-colliding visual polish)
		add_box(_course_root, Vector3(bx, by + bar_h + 0.05, alley_z), Vector3(bar_w + 0.25, 0.26, bar_len + 0.35), cream_trim, rot_v, false)
		add_box(_course_root, Vector3(bx, by + 1.35, alley_z), Vector3(bar_w + 0.12, 0.18, bar_len + 0.12), gold_stripe, rot_v, false)
		# Glowing amber clearance markers on the downhill entry face
		var marker_x: float = cx + s_f * (half_gap + 0.22)
		var marker_z: float = alley_z + bar_len * 0.5 + 0.08
		var marker_y: float = sample_surface_y(marker_x, marker_z) + 1.55
		add_sphere(_course_root, Vector3(marker_x, marker_y, marker_z), 0.22, hazard_amber)


func _build_bay_tailwind_visual() -> Node3D:
	var root := Node3D.new()
	root.name = "BayTailwindStream"
	var breeze_mat := make_mat(Color(0.36, 0.92, 1.0), 0.22, 0.0, Color(0.32, 0.88, 1.0), 1.45, 0.42)
	var gold_ring := make_mat(Color(1.0, 0.84, 0.28), 0.24, 0.55, Color(1.0, 0.78, 0.22), 1.25, 0.58)
	add_torus(root, Vector3(0.0, 0.28, 0.0), 2.25, 0.07, gold_ring, Vector3.ZERO, "metal")
	add_torus(root, Vector3(0.0, 0.95, 0.0), 1.75, 0.055, breeze_mat, Vector3(8.0, 0.0, 0.0), "emissive")
	add_torus(root, Vector3(0.0, 1.60, 0.0), 1.25, 0.05, breeze_mat, Vector3(-8.0, 0.0, 0.0), "emissive")
	return root
