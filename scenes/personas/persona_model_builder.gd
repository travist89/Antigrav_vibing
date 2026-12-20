extends RefCounted

## Builds sculpted high-poly 3D female Persona Greeter models tailored to each
## Persona's visual archetype from PersonaCatalog (hairstyle, gown/outfit,
## silhouette proportions, accessories, and expressive face).

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

static var _fluted_skirt_cache: Dictionary = {}


static func build_persona_model(persona: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "PersonaModel_%s" % str(persona.get("id", "unknown"))

	var skin_col: Color = persona.get("skin", Color(0.94, 0.80, 0.72))
	var hair_col: Color = persona.get("hair", Color(0.18, 0.12, 0.08))
	var outfit_col: Color = persona.get("outfit", Color(0.75, 0.16, 0.24))
	var accent_col: Color = persona.get("outfit_accent", Color(0.95, 0.80, 0.24))
	var lip_col: Color = persona.get("lip", Color(0.84, 0.18, 0.24))
	var body_w: float = clampf(float(persona.get("body_w", 1.0)), 0.85, 1.32)
	var face_h: float = clampf(float(persona.get("face_h", 1.0)), 0.92, 1.22)
	var hair_style := str(persona.get("hair_style", "long_waves"))
	var outfit_style := str(persona.get("outfit_style", "glam_gown"))
	var accessory := str(persona.get("accessory", ""))

	# Rich material palette tailored to the persona's style
	var skin_mat := _mat(skin_col, 0.56, 0.02)
	var blush_mat := _mat(skin_col.lerp(lip_col, 0.26), 0.62, 0.0)
	var hair_mat := _mat(hair_col, 0.36, 0.08)
	var hair_hi_mat := _mat(hair_col.lightened(0.16), 0.30, 0.14)

	var outfit_rough := 0.44
	var outfit_metal := 0.04
	match outfit_style:
		"catsuit":
			outfit_rough = 0.18
			outfit_metal = 0.24
		"glam_gown", "royal_gown", "halter_gown":
			outfit_rough = 0.32
			outfit_metal = 0.15
		"cocktail_dress":
			outfit_rough = 0.38
			outfit_metal = 0.08
		"lifeguard":
			outfit_rough = 0.36
			outfit_metal = 0.05
		"mourning_gown":
			outfit_rough = 0.68
			outfit_metal = 0.04
		_:
			outfit_rough = 0.58
			outfit_metal = 0.02

	var outfit_mat := _mat(outfit_col, outfit_rough, outfit_metal)
	var outfit_dark_mat := _mat(outfit_col.darkened(0.24), minf(0.85, outfit_rough + 0.10), outfit_metal * 0.6)
	var outfit_trim_mat := _mat(outfit_col.lightened(0.16), maxf(0.18, outfit_rough - 0.08), minf(0.5, outfit_metal + 0.12))
	var blouse_mat := _mat(accent_col.lerp(Color(0.97, 0.96, 0.94), 0.68), 0.46, 0.02)
	var accent_mat := _mat(accent_col, 0.24, 0.72)
	var gem_mat := _mat(accent_col.lerp(Color(0.96, 0.18, 0.36), 0.45), 0.12, 0.36)
	var pearl_mat := _mat(Color(0.98, 0.96, 0.93), 0.16, 0.24)
	var lip_mat := _mat(lip_col, 0.20, 0.06)
	var white_mat := _mat(Color(0.98, 0.98, 0.99), 0.14, 0.0)
	var iris_col := _pick_iris_color(hair_col, accent_col)
	var iris_mat := _mat(iris_col, 0.14, 0.10)
	var pupil_mat := _mat(Color(0.03, 0.03, 0.05), 0.08, 0.05)
	var lash_mat := _mat(Color(0.05, 0.04, 0.05), 0.45, 0.0)
	var shoe_mat := _mat(outfit_col.darkened(0.45), 0.22, 0.18)

	var mats := {
		"skin": skin_mat,
		"blush": blush_mat,
		"hair": hair_mat,
		"hair_hi": hair_hi_mat,
		"outfit": outfit_mat,
		"outfit_dark": outfit_dark_mat,
		"outfit_trim": outfit_trim_mat,
		"blouse": blouse_mat,
		"accent": accent_mat,
		"gem": gem_mat,
		"pearl": pearl_mat,
		"lip": lip_mat,
		"white": white_mat,
		"iris": iris_mat,
		"pupil": pupil_mat,
		"lash": lash_mat,
		"shoe": shoe_mat,
	}

	# 1. Sculpted heels, ankles, calves, knees & thighs (grounded cleanly at y = 0)
	var leg_mat: Material = skin_mat
	if outfit_style == "catsuit":
		leg_mat = outfit_mat
	elif outfit_style == "blazer":
		leg_mat = outfit_dark_mat
	_build_legs_and_heels(root, body_w, leg_mat, shoe_mat, accent_mat, outfit_style)

	# 2. Sculpted feminine pelvis, waist, ribcage, bust, shoulders, collarbones & neck
	_build_torso(root, body_w, outfit_style, mats)

	# 3. Layered Outfit Details (skirts, pleats, sashes, capes, lapels, trims)
	_build_outfit(root, body_w, outfit_style, mats)

	# 4. Sculpted Arms & Hands (posed left hand on hip + animated WaveArmPivot right arm)
	var has_sleeves := (outfit_style == "blazer" or outfit_style == "cardigan" or outfit_style == "catsuit")
	var arm_mat: Material = outfit_mat if has_sleeves else skin_mat
	_build_arms(root, body_w, arm_mat, skin_mat, accent_mat, outfit_style)

	# 5. Expressive Sculpted Face
	var head_y := 1.74
	_build_face(root, head_y, face_h, mats)

	# 6. Lush Multi-Layered Hairstyle
	_build_hair(root, head_y, face_h, hair_style, hair_mat, hair_hi_mat, accent_mat)

	# 7. Detailed Signature Accessory
	_build_accessory(root, head_y, body_w, accessory, mats)

	return root


static func _pick_iris_color(hair_col: Color, accent_col: Color) -> Color:
	# Choose a lively natural iris hue that complements hair & outfit palette
	var lum := hair_col.r * 0.3 + hair_col.g * 0.59 + hair_col.b * 0.11
	if lum > 0.65:
		return Color(0.24, 0.50, 0.72)  # bright sapphire/blue
	elif hair_col.r > hair_col.b * 1.45 and hair_col.r > 0.45:
		return Color(0.22, 0.56, 0.36)  # emerald green
	elif accent_col.b > 0.72:
		return Color(0.26, 0.48, 0.68)  # cool slate blue
	else:
		return Color(0.38, 0.24, 0.12)  # rich warm hazel/amber


static func _build_legs_and_heels(
	root: Node3D,
	body_w: float,
	leg_mat: Material,
	shoe_mat: Material,
	accent_mat: Material,
	outfit_style: String
) -> void:
	var hip_x := 0.118 * body_w
	for side in [-1.0, 1.0]:
		var sx: float = side * hip_x
		var foot_x: float = side * (0.108 * body_w)
		var toe_yaw: float = -side * 6.0

		# Stiletto heel post + sculpted sole + pointed toe box + foot arch
		_add_cyl(root, Vector3(foot_x, 0.042, -0.052), 0.015, 0.011, 0.084, shoe_mat)
		_add_box(root, Vector3(foot_x, 0.022, 0.045), Vector3(0.086, 0.036, 0.165), shoe_mat, Vector3(0.0, toe_yaw, 0.0))
		_add_sphere(root, Vector3(foot_x, 0.042, 0.110), 0.042, shoe_mat, Vector3(0.95, 0.62, 1.35))
		_add_cap(root, Vector3(foot_x, 0.072, 0.015), 0.036, 0.13, shoe_mat, Vector3(52.0, toe_yaw, 0.0))
		# Ankle strap accent on heels
		_add_torus(root, Vector3(foot_x, 0.115, -0.008), 0.042, 0.009, accent_mat if outfit_style != "lifeguard" else shoe_mat)

		# Sculpted ankle
		_add_cyl(root, Vector3(foot_x, 0.175, -0.008), 0.049 * body_w, 0.037 * body_w, 0.14, leg_mat)
		# Sculpted calf (fuller upper curve tapering smoothly into ankle)
		_add_cyl(root, Vector3(foot_x, 0.345, -0.014), 0.064 * body_w, 0.048 * body_w, 0.24, leg_mat)
		_add_sphere(root, Vector3(foot_x, 0.375, -0.024), 0.064 * body_w, leg_mat, Vector3(0.92, 1.45, 0.98))
		# Sculpted knee joint
		_add_sphere(root, Vector3(lerpf(foot_x, sx, 0.55), 0.505, 0.006), 0.058 * body_w, leg_mat, Vector3(0.96, 1.08, 0.98))
		# Sculpted thigh tapering from hip to knee
		_add_cyl(root, Vector3(lerpf(foot_x, sx, 0.78), 0.695, 0.0), 0.098 * body_w, 0.062 * body_w, 0.36, leg_mat)
		_add_sphere(root, Vector3(sx, 0.76, 0.0), 0.098 * body_w, leg_mat, Vector3(0.98, 1.32, 1.02))


static func _build_torso(root: Node3D, body_w: float, outfit_style: String, mats: Dictionary) -> void:
	var skin_mat: Material = mats["skin"]
	var outfit_mat: Material = mats["outfit"]
	var bodice_mat: Material = mats["blouse"] if (outfit_style == "blazer" or outfit_style == "cardigan") else outfit_mat

	# Sculpted pelvis / curvy hips
	_add_sphere(root, Vector3(0.0, 0.89, -0.008), 0.225 * body_w, outfit_mat, Vector3(1.14, 0.76, 0.88))
	for side in [-1.0, 1.0]:
		_add_sphere(root, Vector3(side * 0.115 * body_w, 0.895, -0.015), 0.145 * body_w, outfit_mat, Vector3(0.95, 0.92, 0.96))

	# Hourglass cinched waist
	_add_cyl(root, Vector3(0.0, 1.055, 0.0), 0.168 * body_w, 0.195 * body_w, 0.22, bodice_mat)
	# Tapered ribcage / upper bodice
	_add_cyl(root, Vector3(0.0, 1.245, 0.0), 0.212 * body_w, 0.158 * body_w, 0.28, bodice_mat)

	# Sculpted feminine bust
	for side in [-1.0, 1.0]:
		_add_sphere(root, Vector3(side * 0.088 * body_w, 1.285, 0.108 * body_w), 0.118 * body_w, bodice_mat, Vector3(1.02, 0.92, 0.94))
	# Soft upper chest / decolletage
	var upper_chest_mat: Material = outfit_mat if outfit_style == "catsuit" else skin_mat
	_add_sphere(root, Vector3(0.0, 1.385, 0.032), 0.165 * body_w, upper_chest_mat, Vector3(1.24, 0.56, 0.72))

	# Defined shoulders & deltoid caps
	var shoulder_mat: Material = outfit_mat if (outfit_style == "blazer" or outfit_style == "cardigan" or outfit_style == "catsuit") else skin_mat
	for side in [-1.0, 1.0]:
		_add_sphere(root, Vector3(side * 0.232 * body_w, 1.395, 0.0), 0.072 * body_w, shoulder_mat, Vector3(1.05, 0.92, 0.95))

	# Delicate collarbones (visible on non-catsuit outfits)
	if outfit_style != "catsuit":
		for side in [-1.0, 1.0]:
			_add_cap(root, Vector3(side * 0.095 * body_w, 1.435, 0.074), 0.017, 0.145 * body_w, skin_mat, Vector3(0.0, side * 14.0, side * 78.0))

	# Graceful tapered neck
	_add_cyl(root, Vector3(0.0, 1.525, -0.005), 0.062, 0.078, 0.21, skin_mat)


static func _build_outfit(root: Node3D, body_w: float, outfit_style: String, mats: Dictionary) -> void:
	var outfit_mat: Material = mats["outfit"]
	var outfit_dark: Material = mats["outfit_dark"]
	var outfit_trim: Material = mats["outfit_trim"]
	var accent_mat: Material = mats["accent"]

	match outfit_style:
		"royal_gown", "glam_gown", "halter_gown", "mourning_gown":
			# Inner underskirt lining for fullness
			_add_cyl(root, Vector3(0.0, 0.54, 0.0), 0.19 * body_w, 0.42 * body_w, 0.98, outfit_dark)
			# Sculpted fluted / pleated flaring outer gown skirt
			var skirt_bot := 0.50 * body_w if (outfit_style == "royal_gown" or outfit_style == "mourning_gown") else 0.45 * body_w
			_add_fluted_skirt(root, Vector3(0.0, 0.55, 0.0), 0.185 * body_w, skirt_bot, 1.00, 14, 0.028, outfit_mat)
			# Lower hem trim ring
			_add_torus(root, Vector3(0.0, 0.065, 0.0), skirt_bot * 0.99, 0.022, accent_mat)
			# Beveled waist sash + diagonal hip drape ribbon
			_add_torus(root, Vector3(0.0, 1.035, 0.0), 0.185 * body_w, 0.032, accent_mat)
			_add_torus(root, Vector3(0.0, 1.00, 0.0), 0.198 * body_w, 0.020, outfit_trim, Vector3(12.0, 0.0, -10.0))
			_add_box(root, Vector3(0.11 * body_w, 0.96, 0.175 * body_w), Vector3(0.065, 0.18, 0.025), accent_mat, Vector3(-12.0, 18.0, -14.0))

			# Sweetheart / V-neckline trim
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.088 * body_w, 1.355, 0.155 * body_w), 0.015, 0.155 * body_w, accent_mat, Vector3(14.0, -side * 16.0, side * 52.0))

			# Halter neck straps for halter_gown
			if outfit_style == "halter_gown":
				for side in [-1.0, 1.0]:
					_add_cap(root, Vector3(side * 0.075 * body_w, 1.445, 0.085), 0.018, 0.22, outfit_mat, Vector3(-26.0, 0.0, side * 24.0))
				_add_torus(root, Vector3(0.0, 1.50, -0.005), 0.078, 0.018, accent_mat)

			# Flowing royal cape / mourning train + shoulder clasps
			if outfit_style == "royal_gown" or outfit_style == "mourning_gown":
				var cape_mat: Material = outfit_dark if outfit_style == "mourning_gown" else outfit_trim
				_add_box(root, Vector3(0.0, 0.78, -0.25 * body_w), Vector3(0.46 * body_w, 1.34, 0.045), cape_mat, Vector3(11.0, 0.0, 0.0))
				_add_box(root, Vector3(0.0, 0.14, -0.40 * body_w), Vector3(0.58 * body_w, 0.12, 0.24), cape_mat, Vector3(0.0, 0.0, 0.0))
				for side in [-1.0, 1.0]:
					_add_sphere(root, Vector3(side * 0.195 * body_w, 1.41, 0.04), 0.032, accent_mat)
					_add_cap(root, Vector3(side * 0.19 * body_w, 1.36, -0.10), 0.022, 0.22, cape_mat, Vector3(45.0, 0.0, 0.0))

		"cocktail_dress":
			# Sleek tailored knee-length skirt
			_add_cyl(root, Vector3(0.0, 0.76, 0.0), 0.185 * body_w, 0.265 * body_w, 0.56, outfit_mat)
			# Pleated flare hem ruffle at knee
			_add_fluted_skirt(root, Vector3(0.0, 0.49, 0.0), 0.255 * body_w, 0.315 * body_w, 0.16, 16, 0.022, outfit_trim)
			_add_torus(root, Vector3(0.0, 0.415, 0.0), 0.312 * body_w, 0.014, accent_mat)
			# Tailored waist belt + metallic buckle
			_add_torus(root, Vector3(0.0, 1.04, 0.0), 0.182 * body_w, 0.026, accent_mat)
			_add_box(root, Vector3(0.0, 1.04, 0.195 * body_w), Vector3(0.075, 0.052, 0.026), accent_mat)
			# Delicate shoulder straps & neckline edge
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.145 * body_w, 1.40, 0.03), 0.015, 0.18, outfit_mat, Vector3(8.0, 0.0, side * 12.0))
				_add_cap(root, Vector3(side * 0.082 * body_w, 1.35, 0.155 * body_w), 0.013, 0.14 * body_w, accent_mat, Vector3(10.0, -side * 12.0, side * 66.0))

		"lifeguard":
			# Iconic one-piece red swimsuit high-cut hip contour + yellow stripe trims
			_add_torus(root, Vector3(0.0, 1.03, 0.0), 0.175 * body_w, 0.020, accent_mat)
			for side in [-1.0, 1.0]:
				# Athletic swimsuit shoulder straps
				_add_cap(root, Vector3(side * 0.135 * body_w, 1.405, 0.03), 0.022, 0.19, outfit_mat, Vector3(8.0, 0.0, side * 10.0))
				# Yellow racing side-stripes along torso
				_add_cap(root, Vector3(side * 0.182 * body_w, 1.15, 0.045), 0.016, 0.34, accent_mat, Vector3(0.0, 0.0, -side * 10.0))
			# Chest emblem stripe + lifeguard whistle on lanyard
			_add_box(root, Vector3(0.0, 1.29, 0.195 * body_w), Vector3(0.16 * body_w, 0.036, 0.020), accent_mat)
			_add_torus(root, Vector3(0.0, 1.46, 0.02), 0.095, 0.008, accent_mat, Vector3(32.0, 0.0, 0.0))
			_add_cap(root, Vector3(0.0, 1.355, 0.185 * body_w), 0.016, 0.055, accent_mat, Vector3(0.0, 0.0, 90.0))

		"catsuit":
			# Sleek armored seam trims across bust & shoulders
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.115 * body_w, 1.33, 0.155 * body_w), 0.014, 0.20, accent_mat, Vector3(12.0, -side * 18.0, side * 42.0))
				_add_box(root, Vector3(side * 0.22 * body_w, 1.43, 0.0), Vector3(0.09, 0.032, 0.11), outfit_trim, Vector3(0.0, 0.0, -side * 16.0))
				# Tactical thigh bands
				_add_torus(root, Vector3(side * 0.115 * body_w, 0.72, 0.0), 0.098 * body_w, 0.015, accent_mat)
			# High collar + utility belt with metallic buckle & tactical pouches
			_add_torus(root, Vector3(0.0, 1.45, 0.0), 0.095, 0.022, outfit_trim)
			_add_torus(root, Vector3(0.0, 1.02, 0.0), 0.188 * body_w, 0.030, outfit_dark)
			_add_box(root, Vector3(0.0, 1.02, 0.205 * body_w), Vector3(0.088, 0.062, 0.032), accent_mat)
			for side in [-1.0, 1.0]:
				_add_box(root, Vector3(side * 0.195 * body_w, 1.01, 0.05), Vector3(0.055, 0.075, 0.075), accent_mat)

		_:
			# Tailored blazer or cozy cardigan with sculpted open lapels, inner blouse & metallic buttons
			var is_blazer := (outfit_style == "blazer")
			# Outer open jacket/cardigan sides wrapping around torso
			for side in [-1.0, 1.0]:
				_add_box(
					root,
					Vector3(side * 0.138 * body_w, 1.18, 0.045),
					Vector3(0.145 * body_w, 0.46, 0.24 * body_w),
					outfit_mat,
					Vector3(0.0, side * 8.0, -side * 4.0)
				)
				# Sculpted open lapel framing the inner blouse
				_add_box(
					root,
					Vector3(side * 0.092 * body_w, 1.31, 0.155 * body_w),
					Vector3(0.068 * body_w, 0.24, 0.032),
					outfit_trim,
					Vector3(-12.0, -side * 16.0, side * 18.0)
				)
				# Hip pocket flap
				_add_box(
					root,
					Vector3(side * 0.155 * body_w, 0.99, 0.145 * body_w),
					Vector3(0.092 * body_w, 0.032, 0.025),
					outfit_dark
				)
			# Back jacket panel
			_add_box(root, Vector3(0.0, 1.17, -0.105 * body_w), Vector3(0.36 * body_w, 0.48, 0.09), outfit_mat)
			# Metallic front buttons
			for bi in range(3):
				var by := 1.03 + float(bi) * 0.085
				_add_sphere(root, Vector3(0.072 * body_w, by, 0.175 * body_w), 0.015, accent_mat)

			if is_blazer:
				# Crisp trouser waistband + belt buckle + structured shoulder pads
				_add_torus(root, Vector3(0.0, 0.95, 0.0), 0.205 * body_w, 0.024, outfit_dark)
				_add_box(root, Vector3(0.0, 0.95, 0.215 * body_w), Vector3(0.072, 0.048, 0.024), accent_mat)
				for side in [-1.0, 1.0]:
					_add_box(root, Vector3(side * 0.21 * body_w, 1.43, 0.0), Vector3(0.105, 0.038, 0.12), outfit_mat, Vector3(0.0, 0.0, -side * 10.0))
			else:
				# Tailored pencil skirt + ribbed cardigan hem trim
				_add_cyl(root, Vector3(0.0, 0.68, 0.0), 0.215 * body_w, 0.235 * body_w, 0.60, outfit_dark)
				_add_torus(root, Vector3(0.0, 0.39, 0.0), 0.235 * body_w, 0.014, outfit_trim)
				_add_torus(root, Vector3(0.0, 0.95, 0.0), 0.215 * body_w, 0.024, outfit_trim)


static func _build_arms(
	root: Node3D,
	body_w: float,
	arm_mat: Material,
	skin_mat: Material,
	accent_mat: Material,
	outfit_style: String
) -> void:
	var has_sleeves := (outfit_style == "blazer" or outfit_style == "cardigan" or outfit_style == "catsuit")
	var hand_mat: Material = arm_mat if outfit_style == "catsuit" else skin_mat

	# Left Arm — poised hand-on-hip silhouette (upper arm -> elbow -> forearm -> sculpted hand)
	var left_arm := Node3D.new()
	left_arm.name = "LeftArmPose"
	left_arm.position = Vector3(-0.245 * body_w, 1.40, 0.0)
	root.add_child(left_arm)

	# Upper arm angling gently outward to elbow
	_add_cyl(left_arm, Vector3(-0.072, -0.125, 0.01), 0.048 * body_w, 0.041 * body_w, 0.26, arm_mat, Vector3(4.0, 0.0, -28.0))
	# Elbow joint
	_add_sphere(left_arm, Vector3(-0.135, -0.245, 0.02), 0.042 * body_w, arm_mat)
	# Forearm angling smoothly back in toward the hip
	_add_cyl(left_arm, Vector3(-0.088, -0.355, 0.055), 0.040 * body_w, 0.031 * body_w, 0.23, arm_mat, Vector3(-16.0, 0.0, 26.0))
	# Wrist bracelet / sleeve cuff
	_add_torus(left_arm, Vector3(-0.042, -0.450, 0.085), 0.036, 0.010, accent_mat, Vector3(12.0, 0.0, 22.0))
	# Sculpted left hand resting on hip
	_add_sphere(left_arm, Vector3(-0.028, -0.485, 0.095), 0.040, hand_mat, Vector3(0.85, 1.15, 0.62))
	_add_cap(left_arm, Vector3(-0.008, -0.515, 0.105), 0.016, 0.068, hand_mat, Vector3(-10.0, 0.0, 28.0))

	# Right Arm — animated waving greeting! (MUST remain direct child named "WaveArmPivot")
	var right_arm := Node3D.new()
	right_arm.name = "WaveArmPivot"
	right_arm.position = Vector3(0.245 * body_w, 1.40, 0.0)
	right_arm.rotation_degrees = Vector3(0.0, 0.0, -135.0)
	root.add_child(right_arm)

	# Upper arm
	_add_cyl(right_arm, Vector3(0.018, -0.13, 0.02), 0.048 * body_w, 0.040 * body_w, 0.26, arm_mat)
	# Elbow joint
	_add_sphere(right_arm, Vector3(0.022, -0.26, 0.025), 0.042 * body_w, arm_mat)
	# Forearm
	_add_cyl(right_arm, Vector3(0.026, -0.38, 0.032), 0.039 * body_w, 0.030 * body_w, 0.24, arm_mat)
	# Wrist cuff or glamour bracelet
	_add_torus(right_arm, Vector3(0.028, -0.485, 0.036), 0.035, 0.010, accent_mat if not has_sleeves else arm_mat)
	# Sculpted open waving hand (palm + thumb + 4 delicate fingers)
	_add_sphere(right_arm, Vector3(0.030, -0.525, 0.038), 0.042, hand_mat, Vector3(1.05, 1.12, 0.56))
	_add_cap(right_arm, Vector3(-0.012, -0.535, 0.044), 0.011, 0.055, hand_mat, Vector3(0.0, 0.0, -36.0))
	for fi in range(4):
		var fx := 0.006 + float(fi) * 0.016
		var flen := 0.068 if (fi == 1 or fi == 2) else 0.056
		_add_cap(right_arm, Vector3(fx, -0.578, 0.038), 0.0085, flen, hand_mat, Vector3(0.0, 0.0, float(fi - 1.5) * 4.5))


static func _build_face(root: Node3D, head_y: float, face_h: float, mats: Dictionary) -> void:
	var skin_mat: Material = mats["skin"]
	var blush_mat: Material = mats["blush"]
	var hair_mat: Material = mats["hair"]
	var lip_mat: Material = mats["lip"]
	var white_mat: Material = mats["white"]
	var iris_mat: Material = mats["iris"]
	var pupil_mat: Material = mats["pupil"]
	var lash_mat: Material = mats["lash"]

	# Sculpted cranium + tapered feminine chin/jawline
	_add_sphere(root, Vector3(0.0, head_y + 0.015, -0.005), 0.215, skin_mat, Vector3(0.92, 0.98 * face_h, 0.95))
	_add_sphere(root, Vector3(0.0, head_y - 0.108 * face_h, 0.032), 0.125, skin_mat, Vector3(0.92, 0.86 * face_h, 0.96))

	# Sculpted cheekbones with subtle rosy blush + sculpted ears
	for side in [-1.0, 1.0]:
		_add_sphere(root, Vector3(side * 0.102, head_y - 0.022, 0.145), 0.052, blush_mat, Vector3(0.92, 0.64, 0.56))
		_add_sphere(root, Vector3(side * 0.194, head_y - 0.008, -0.012), 0.036, skin_mat, Vector3(0.45, 1.12, 0.72))

	# Expressive almond eyes: sclera + colored iris + pupil + specular catchlight + winged lash line + arched brows
	for side in [-1.0, 1.0]:
		var sx: float = side * 0.072
		# Almond sclera
		_add_sphere(root, Vector3(sx, head_y + 0.028, 0.175), 0.030, white_mat, Vector3(1.30, 0.84, 0.56))
		# Colored iris
		_add_sphere(root, Vector3(sx, head_y + 0.028, 0.193), 0.021, iris_mat, Vector3(1.0, 1.0, 0.52))
		# Deep pupil
		_add_sphere(root, Vector3(sx, head_y + 0.028, 0.201), 0.012, pupil_mat, Vector3(1.0, 1.0, 0.45))
		# Crisp white specular catchlight
		_add_sphere(root, Vector3(sx + 0.007, head_y + 0.036, 0.206), 0.0055, white_mat)
		# Winged upper lash line
		_add_cap(root, Vector3(sx + side * 0.004, head_y + 0.050, 0.186), 0.0075, 0.078, lash_mat, Vector3(0.0, -side * 12.0, 90.0 + side * 12.0))
		# Two-segment sculpted arched eyebrow
		_add_cap(root, Vector3(sx - side * 0.014, head_y + 0.082, 0.184), 0.0085, 0.052, hair_mat, Vector3(0.0, 0.0, 90.0 + side * 18.0))
		_add_cap(root, Vector3(sx + side * 0.022, head_y + 0.082, 0.176), 0.0072, 0.046, hair_mat, Vector3(0.0, -side * 16.0, 90.0 - side * 20.0))

	# Sculpted nose bridge + delicate nose tip
	_add_cap(root, Vector3(0.0, head_y + 0.006, 0.196), 0.015, 0.068, skin_mat, Vector3(-16.0, 0.0, 0.0))
	_add_sphere(root, Vector3(0.0, head_y - 0.026, 0.214), 0.021, skin_mat, Vector3(0.95, 0.78, 0.96))

	# Fuller sculpted upper lip (cupid's bow) + lower lip
	for side in [-1.0, 1.0]:
		_add_sphere(root, Vector3(side * 0.017, head_y - 0.078, 0.195), 0.024, lip_mat, Vector3(1.22, 0.58, 0.62))
	_add_sphere(root, Vector3(0.0, head_y - 0.094, 0.192), 0.034, lip_mat, Vector3(1.42, 0.56, 0.64))


static func _build_hair(
	root: Node3D,
	head_y: float,
	face_h: float,
	style: String,
	hair_mat: Material,
	hair_hi_mat: Material,
	accent_mat: Material
) -> void:
	# Sculpted base hair crown with layered volume
	_add_sphere(root, Vector3(0.0, head_y + 0.065 * face_h, -0.026), 0.228, hair_mat, Vector3(1.04, 0.96, 1.06))
	_add_sphere(root, Vector3(0.0, head_y + 0.115 * face_h, -0.020), 0.195, hair_hi_mat, Vector3(1.02, 0.72, 1.00))

	match style:
		"egyptian_bob":
			# Thick blunt bangs + geometric layered side curtains + gold bands
			_add_box(root, Vector3(0.0, head_y + 0.142, 0.152), Vector3(0.30, 0.088, 0.11), hair_mat)
			_add_torus(root, Vector3(0.0, head_y + 0.185, 0.0), 0.218, 0.026, accent_mat)
			for side in [-1.0, 1.0]:
				var sx: float = side * 0.205
				_add_cyl(root, Vector3(sx, head_y - 0.16, 0.01), 0.066, 0.088, 0.48, hair_mat)
				_add_cyl(root, Vector3(sx * 0.92, head_y - 0.14, -0.08), 0.058, 0.078, 0.46, hair_hi_mat)
				_add_torus(root, Vector3(sx, head_y - 0.24, 0.01), 0.080, 0.014, accent_mat)
			_add_box(root, Vector3(0.0, head_y - 0.16, -0.175), Vector3(0.36, 0.46, 0.10), hair_mat)

		"updo":
			# Swept sides + sculpted high chignon bun + coiled base + face-framing tendrils
			_add_sphere(root, Vector3(0.0, head_y + 0.285, -0.045), 0.138, hair_mat, Vector3(1.06, 1.12, 1.04))
			_add_sphere(root, Vector3(0.0, head_y + 0.34, -0.045), 0.092, hair_hi_mat, Vector3(1.04, 0.82, 1.02))
			_add_torus(root, Vector3(0.0, head_y + 0.205, -0.038), 0.132, 0.022, accent_mat)
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.175, head_y + 0.02, 0.105), 0.026, 0.22, hair_mat, Vector3(12.0, 0.0, -side * 16.0))
				_add_cap(root, Vector3(side * 0.145, head_y + 0.12, 0.115), 0.036, 0.18, hair_hi_mat, Vector3(10.0, 0.0, side * 46.0))

		"wavy_bob":
			# Swept side-part bangs + bouncy overlapping curls around cheeks & nape
			_add_cap(root, Vector3(-0.07, head_y + 0.155, 0.135), 0.058, 0.22, hair_hi_mat, Vector3(14.0, 18.0, 62.0))
			_add_cap(root, Vector3(0.11, head_y + 0.145, 0.125), 0.050, 0.18, hair_mat, Vector3(12.0, -22.0, -56.0))
			for side in [-1.0, 1.0]:
				_add_sphere(root, Vector3(side * 0.205, head_y - 0.02, 0.02), 0.112, hair_mat, Vector3(0.88, 1.15, 0.96))
				_add_sphere(root, Vector3(side * 0.215, head_y - 0.135, -0.01), 0.118, hair_hi_mat, Vector3(0.95, 1.05, 1.02))
				_add_sphere(root, Vector3(side * 0.165, head_y - 0.12, -0.12), 0.115, hair_mat)
			_add_sphere(root, Vector3(0.0, head_y - 0.10, -0.175), 0.168, hair_mat, Vector3(1.12, 1.05, 0.92))

		"long_waves", "voluminous_waves":
			var vol := 1.24 if style == "voluminous_waves" else 1.0
			# Swept curtain bangs
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.105, head_y + 0.14, 0.135), 0.048 * vol, 0.21, hair_hi_mat, Vector3(14.0, -side * 18.0, -side * 46.0))
				# Cascading multi-tier wave locks over shoulders
				_add_cap(root, Vector3(side * 0.205, head_y - 0.14, 0.02), 0.082 * vol, 0.44, hair_mat, Vector3(6.0, 0.0, -side * 8.0))
				_add_sphere(root, Vector3(side * 0.225, head_y - 0.34, 0.035), 0.095 * vol, hair_hi_mat, Vector3(0.92, 1.28, 0.96))
				_add_cap(root, Vector3(side * 0.195, head_y - 0.32, -0.10), 0.088 * vol, 0.56, hair_mat)
			# Lush flowing back wave cascade
			_add_cap(root, Vector3(0.0, head_y - 0.26, -0.175), 0.155 * vol, 0.68, hair_mat)
			_add_sphere(root, Vector3(0.0, head_y - 0.46, -0.185), 0.165 * vol, hair_hi_mat, Vector3(1.22, 1.08, 0.82))

		"long_sleek", "sleek_mid":
			var len_h := 0.68 if style == "long_sleek" else 0.44
			# Center-parted sleek framing curtains
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.105, head_y + 0.135, 0.128), 0.042, 0.20, hair_hi_mat, Vector3(12.0, -side * 16.0, -side * 42.0))
				_add_cyl(root, Vector3(side * 0.192, head_y - len_h * 0.36, 0.01), 0.068, 0.056, len_h, hair_mat)
				_add_cyl(root, Vector3(side * 0.165, head_y - len_h * 0.38, -0.10), 0.068, 0.058, len_h, hair_hi_mat)
			_add_cyl(root, Vector3(0.0, head_y - len_h * 0.38, -0.165), 0.145, 0.125, len_h, hair_mat)

		"short_curls", "structured_helmet":
			var is_helmet := (style == "structured_helmet")
			# Bouffant sculpted crown + ring of soft textured curls
			_add_sphere(root, Vector3(0.0, head_y + 0.165, -0.015), 0.195, hair_mat, Vector3(1.18, 0.84 if is_helmet else 0.78, 1.08))
			_add_cap(root, Vector3(-0.04, head_y + 0.155, 0.135), 0.052, 0.22, hair_hi_mat, Vector3(12.0, 14.0, 72.0))
			for side in [-1.0, 1.0]:
				_add_sphere(root, Vector3(side * 0.195, head_y + 0.06, 0.01), 0.112, hair_mat)
				_add_sphere(root, Vector3(side * 0.185, head_y - 0.04, -0.05), 0.102, hair_hi_mat)
				_add_sphere(root, Vector3(side * 0.145, head_y + 0.13, -0.08), 0.105, hair_mat)
			_add_sphere(root, Vector3(0.0, head_y + 0.02, -0.175), 0.155, hair_mat)

		_:
			# Chic feathered pixie cut with side-swept bangs
			_add_sphere(root, Vector3(0.0, head_y + 0.125, -0.02), 0.192, hair_mat, Vector3(1.06, 0.86, 1.04))
			_add_cap(root, Vector3(-0.05, head_y + 0.145, 0.135), 0.046, 0.21, hair_hi_mat, Vector3(16.0, 20.0, 66.0))
			for side in [-1.0, 1.0]:
				_add_cap(root, Vector3(side * 0.185, head_y + 0.02, 0.04), 0.032, 0.14, hair_mat, Vector3(8.0, 0.0, -side * 12.0))
			_add_sphere(root, Vector3(0.0, head_y + 0.01, -0.165), 0.145, hair_mat)


static func _build_accessory(
	root: Node3D,
	head_y: float,
	body_w: float,
	accessory: String,
	mats: Dictionary
) -> void:
	var accent_mat: Material = mats["accent"]
	var gem_mat: Material = mats["gem"]
	var pearl_mat: Material = mats["pearl"]
	var dark_mat: Material = mats["pupil"]
	var outfit_trim: Material = mats["outfit_trim"]

	match accessory:
		"gold_crown":
			# Detailed royal crown with beveled circlet, 5 sculpted spires, and set gems
			_add_torus(root, Vector3(0.0, head_y + 0.225, 0.0), 0.168, 0.028, accent_mat)
			_add_torus(root, Vector3(0.0, head_y + 0.250, 0.0), 0.172, 0.014, accent_mat)
			for i in range(5):
				var ang := float(i) * TAU / 5.0 - PI * 0.5
				var cx := cos(ang) * 0.162
				var cz := sin(ang) * 0.162
				var spire_h := 0.165 if i == 2 else 0.125
				_add_horn(root, Vector3(cx, head_y + 0.235, cz), 0.028, spire_h, accent_mat, 0.12)
				_add_sphere(root, Vector3(cx * 1.05, head_y + 0.238, cz * 1.05), 0.020, gem_mat)
			_add_sphere(root, Vector3(0.0, head_y + 0.365, 0.158), 0.024, gem_mat)

		"pearls_tiara":
			# Multi-pearl graduated necklace (12 individual lustrous pearls)
			for i in range(12):
				var ang := float(i) * TAU / 12.0
				var px := cos(ang) * 0.118
				var pz := sin(ang) * 0.118 + 0.012
				var pr := 0.019 if (sin(ang) > 0.3) else 0.015
				_add_sphere(root, Vector3(px, 1.465 - maxf(0.0, sin(ang)) * 0.022, pz), pr, pearl_mat)
			# Sparkling arched tiara with central jewel
			_add_torus(root, Vector3(0.0, head_y + 0.205, 0.038), 0.145, 0.016, accent_mat, Vector3(24.0, 0.0, 0.0))
			for ti in [-1.0, 0.0, 1.0]:
				_add_sphere(root, Vector3(ti * 0.055, head_y + 0.265 - absf(ti) * 0.018, 0.115), 0.020 if ti == 0.0 else 0.015, gem_mat if ti == 0.0 else pearl_mat)

		"sunglasses":
			# Sleek cat-eye dark lenses + metallic frame + bridge + temple arms
			for side in [-1.0, 1.0]:
				var sx: float = side * 0.080
				_add_box(root, Vector3(sx, head_y + 0.032, 0.222), Vector3(0.115, 0.062, 0.020), dark_mat, Vector3(0.0, -side * 10.0, side * 9.0))
				_add_box(root, Vector3(sx, head_y + 0.062, 0.220), Vector3(0.122, 0.012, 0.024), accent_mat, Vector3(0.0, -side * 10.0, side * 9.0))
				# Temple arm reaching back to ear
				_add_box(root, Vector3(side * 0.155, head_y + 0.036, 0.115), Vector3(0.014, 0.016, 0.22), accent_mat, Vector3(0.0, side * 12.0, 0.0))
			_add_box(root, Vector3(0.0, head_y + 0.040, 0.225), Vector3(0.055, 0.014, 0.018), accent_mat)

		"glasses":
			# Stylish sculpted frames + nose bridge + temple arms
			for side in [-1.0, 1.0]:
				var sx: float = side * 0.075
				_add_torus(root, Vector3(sx, head_y + 0.030, 0.218), 0.048, 0.009, dark_mat, Vector3(90.0, 0.0, 0.0))
				_add_box(root, Vector3(side * 0.148, head_y + 0.034, 0.112), Vector3(0.011, 0.012, 0.21), dark_mat, Vector3(0.0, side * 11.0, 0.0))
			_add_box(root, Vector3(0.0, head_y + 0.036, 0.220), Vector3(0.052, 0.011, 0.012), dark_mat)

		"rescue_buoy":
			# Sculpted iconic red rescue torpedo buoy with grip handles + crossbody strap
			var buoy_mat := _mat(Color(0.95, 0.12, 0.10), 0.28, 0.08)
			var strap_mat := _mat(Color(0.96, 0.94, 0.88), 0.58, 0.0)
			_add_cap(root, Vector3(-0.37 * body_w, 1.08, 0.16), 0.095, 0.64, buoy_mat, Vector3(18.0, 0.0, 16.0))
			# Molded grip handles on buoy
			for gy in [-0.14, 0.14]:
				_add_torus(root, Vector3(-0.37 * body_w - gy * 0.25, 1.08 + gy, 0.16), 0.098, 0.014, buoy_mat, Vector3(18.0, 0.0, 16.0))
			# Crossbody nylon strap draped from right shoulder to buoy
			_add_cap(root, Vector3(-0.08 * body_w, 1.24, 0.175 * body_w), 0.014, 0.56, strap_mat, Vector3(12.0, 0.0, -52.0))

		"mourning_veil":
			# Ornate coronet + flowing multi-layer dark mourning veil cascading down back
			var veil_mat := _mat(Color(0.06, 0.06, 0.08), 0.84, 0.02)
			veil_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			_add_torus(root, Vector3(0.0, head_y + 0.23, 0.0), 0.155, 0.026, accent_mat)
			_add_fluted_skirt(root, Vector3(0.0, head_y - 0.14, -0.15), 0.145, 0.40, 0.88, 12, 0.024, veil_mat)
			for side in [-1.0, 1.0]:
				_add_box(root, Vector3(side * 0.20, head_y - 0.16, -0.06), Vector3(0.075, 0.62, 0.025), veil_mat, Vector3(8.0, side * 18.0, -side * 8.0))

		"scarf":
			# Plush draped neck scarf + two asymmetric hanging front tails
			_add_torus(root, Vector3(0.0, 1.475, 0.005), 0.145, 0.052, accent_mat)
			_add_box(root, Vector3(-0.075 * body_w, 1.25, 0.175 * body_w), Vector3(0.095, 0.38, 0.032), accent_mat, Vector3(-12.0, 8.0, -6.0))
			_add_box(root, Vector3(0.085 * body_w, 1.29, 0.172 * body_w), Vector3(0.088, 0.30, 0.030), outfit_trim, Vector3(-12.0, -8.0, 8.0))

		"beauty_mark":
			# Signature beauty mark + classic Hollywood diamond stud earrings
			_add_sphere(root, Vector3(-0.062, head_y - 0.062, 0.206), 0.010, dark_mat)
			for side in [-1.0, 1.0]:
				_add_sphere(root, Vector3(side * 0.205, head_y - 0.032, 0.005), 0.018, pearl_mat)

		"choker":
			# Fitted dark choker band + sparkling jeweled center drop pendant
			_add_torus(root, Vector3(0.0, 1.505, -0.004), 0.082, 0.018, dark_mat)
			_add_sphere(root, Vector3(0.0, 1.495, 0.088), 0.022, gem_mat)

		"glam_earrings":
			# Multi-tier chandelier earrings on both ears
			for side in [-1.0, 1.0]:
				var ex: float = side * 0.206
				_add_sphere(root, Vector3(ex, head_y - 0.032, 0.006), 0.016, accent_mat)
				_add_cyl(root, Vector3(ex, head_y - 0.062, 0.008), 0.007, 0.007, 0.048, accent_mat)
				_add_sphere(root, Vector3(ex, head_y - 0.094, 0.010), 0.024, gem_mat, Vector3(0.75, 1.35, 0.75))

		_:
			# Statement metallic belt / waist accent
			_add_torus(root, Vector3(0.0, 1.04, 0.0), 0.205 * body_w, 0.026, accent_mat)
			_add_box(root, Vector3(0.0, 1.04, 0.215 * body_w), Vector3(0.082, 0.056, 0.028), accent_mat)


static func _mat(col: Color, rough: float = 0.55, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


static func _add_sphere(parent: Node3D, pos: Vector3, r: float, mat: Material, scl: Vector3 = Vector3.ONE) -> void:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 12
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)


static func _add_cyl(
	parent: Node3D,
	pos: Vector3,
	top_r: float,
	bot_r: float,
	h: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 20
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _add_cap(
	parent: Node3D,
	pos: Vector3,
	r: float,
	h: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(h, r * 2.02)
	cm.radial_segments = 16
	cm.rings = 8
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _add_box(
	parent: Node3D,
	pos: Vector3,
	sz: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = HighPolyMeshKit.make_beveled_box(sz, minf(sz.x, minf(sz.y, sz.z)) * 0.18)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _add_torus(
	parent: Node3D,
	pos: Vector3,
	major_r: float,
	minor_r: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = HighPolyMeshKit.make_torus(major_r, minor_r, 24, 10)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _add_horn(parent: Node3D, pos: Vector3, base_r: float, length: float, mat: Material, curve: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = HighPolyMeshKit.make_horn(base_r, length, curve, 10)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)


## Sculpted pleated / fluted flaring skirt or veil mesh (cached by quantized dimensions).
static func _add_fluted_skirt(
	parent: Node3D,
	pos: Vector3,
	top_r: float,
	bot_r: float,
	h: float,
	pleats: int,
	pleat_amp: float,
	mat: Material
) -> void:
	var key := "%.3f|%.3f|%.3f|%d|%.3f" % [top_r, bot_r, h, pleats, pleat_amp]
	var mesh: ArrayMesh
	if _fluted_skirt_cache.has(key):
		mesh = _fluted_skirt_cache[key] as ArrayMesh
	else:
		var segs := maxi(24, pleats * 3)
		var rings := 6
		var hy := h * 0.5
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

		for r in range(rings):
			var t0 := float(r) / float(rings)
			var t1 := float(r + 1) / float(rings)
			# Smooth S-curve flare from waist down to hem
			var f0 := t0 * t0 * (3.0 - 2.0 * t0)
			var f1 := t1 * t1 * (3.0 - 2.0 * t1)
			var y0 := lerpf(hy, -hy, t0)
			var y1 := lerpf(hy, -hy, t1)
			var base_r0 := lerpf(top_r, bot_r, f0)
			var base_r1 := lerpf(top_r, bot_r, f1)
			var amp0 := pleat_amp * f0
			var amp1 := pleat_amp * f1

			for i in range(segs):
				var j := (i + 1) % segs
				var u0 := float(i) / float(segs)
				var u1 := float(i + 1) / float(segs)
				var a0 := u0 * TAU
				var a1 := u1 * TAU

				var r00 := base_r0 + sin(a0 * float(pleats)) * amp0
				var r01 := base_r0 + sin(a1 * float(pleats)) * amp0
				var r10 := base_r1 + sin(a0 * float(pleats)) * amp1
				var r11 := base_r1 + sin(a1 * float(pleats)) * amp1

				var v_tl := Vector3(cos(a0) * r00, y0, sin(a0) * r00)
				var v_tr := Vector3(cos(a1) * r01, y0, sin(a1) * r01)
				var v_br := Vector3(cos(a1) * r11, y1, sin(a1) * r11)
				var v_bl := Vector3(cos(a0) * r10, y1, sin(a0) * r10)

				# Clockwise outward winding in Godot right-handed coordinates
				st.set_uv(Vector2(u0, t0))
				st.add_vertex(v_tl)
				st.set_uv(Vector2(u0, t1))
				st.add_vertex(v_bl)
				st.set_uv(Vector2(u1, t1))
				st.add_vertex(v_br)

				st.set_uv(Vector2(u0, t0))
				st.add_vertex(v_tl)
				st.set_uv(Vector2(u1, t1))
				st.add_vertex(v_br)
				st.set_uv(Vector2(u1, t0))
				st.add_vertex(v_tr)

		st.generate_normals()
		mesh = st.commit()
		_fluted_skirt_cache[key] = mesh

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
