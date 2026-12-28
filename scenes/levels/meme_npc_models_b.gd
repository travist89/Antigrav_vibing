extends RefCounted

## High-Poly Sculpted 3D Character Models for Meme NPCs #5-#8 (Godot 4.6.1).
## Characters:
##   5. "draxx_sklounst_duo" — Key & Peele "Draxx Them Sklounst" hype duo (2 full characters)
##   6. "wololo_monk"        — Age of Empires II "Wololo" Monk with tome & glowing crook staff
##   7. "oil_can_maniac"     — Victorian top-hat arsonist with capelet & glowing tin oil can
##   8. "buff_shrek"         — Towering holographic-sticker Buff Shirtless Shrek
##
## Every model sits cleanly at local y = 0.0, faces +Z, stands ~2.05m-2.45m tall,
## and exposes named animation pivots: "AnimRoot", "Head", "LeftArm", "RightArm", "PropNode".

const HighPolyMeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PropPBRMaterials = preload("res://scenes/levels/prop_pbr_materials.gd")

static var _custom_mat_cache: Dictionary = {}


static func build_model(npc_id: String) -> Node3D:
	match npc_id:
		"draxx_sklounst_duo":
			return _build_draxx_sklounst_duo()
		"wololo_monk":
			return _build_wololo_monk()
		"oil_can_maniac":
			return _build_oil_can_maniac()
		"buff_shrek":
			return _build_buff_shrek()
		_:
			return null


# ==============================================================================
# SHARED MATERIAL & SCULPTING HELPERS
# ==============================================================================

static func _mat(
	col: Color,
	roughness: float = 0.65,
	metallic: float = 0.0,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0,
	rim_strength: float = 0.0,
	rim_tint: float = 0.5,
	clearcoat: float = 0.0,
	alpha: float = 1.0
) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f|%.2f|%.2f|%.2f|%.2f" % [
		col.to_html(true), roughness, metallic,
		emissive.to_html(false), emissive_energy,
		rim_strength, rim_tint, clearcoat, alpha
	]
	if _custom_mat_cache.has(key):
		return _custom_mat_cache[key] as StandardMaterial3D

	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = clampf(roughness, 0.04, 1.0)
	m.metallic = clampf(metallic, 0.0, 1.0)
	if emissive_energy > 0.005:
		m.emission_enabled = true
		m.emission = emissive
		m.emission_energy_multiplier = emissive_energy
	if rim_strength > 0.005:
		m.rim_enabled = true
		m.rim = rim_strength
		m.rim_tint = rim_tint
	if clearcoat > 0.005:
		m.clearcoat_enabled = true
		m.clearcoat = clearcoat
		m.clearcoat_roughness = 0.18
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_custom_mat_cache[key] = m
	return m


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	node_name: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func _add_sphere(
	parent: Node3D,
	radius: float,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	segs: int = 20,
	rings: int = 12
) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = rings
	return _add_mesh(parent, sm, mat, pos, rot_deg, scl)


static func _add_capsule(
	parent: Node3D,
	radius: float,
	height: float,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	segs: int = 18
) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = maxf(height, radius * 2.02)
	cm.radial_segments = segs
	cm.rings = 6
	return _add_mesh(parent, cm, mat, pos, rot_deg, scl)


static func _add_cyl(
	parent: Node3D,
	top_r: float,
	bot_r: float,
	height: float,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	segs: int = 20
) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = height
	cm.radial_segments = segs
	cm.rings = 2
	return _add_mesh(parent, cm, mat, pos, rot_deg, scl)


static func _add_bevel_box(
	parent: Node3D,
	size: Vector3,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	bevel: float = 0.03
) -> MeshInstance3D:
	var bm := HighPolyMeshKit.make_beveled_box(size, bevel)
	return _add_mesh(parent, bm, mat, pos, rot_deg, Vector3.ONE)


static func _add_torus(
	parent: Node3D,
	major_r: float,
	minor_r: float,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	rings: int = 24
) -> MeshInstance3D:
	var tm := HighPolyMeshKit.make_torus(major_r, minor_r, rings, 12)
	return _add_mesh(parent, tm, mat, pos, rot_deg, scl)


static func _add_eye(
	parent: Node3D,
	pos: Vector3,
	eye_r: float,
	iris_col: Color,
	look_offset: Vector3 = Vector3.ZERO,
	bulge: float = 1.0
) -> void:
	var sclera_mat := _mat(Color(0.96, 0.96, 0.94), 0.18, 0.0, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.65)
	var iris_mat := _mat(iris_col, 0.14, 0.05, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.85)
	var pupil_mat := _mat(Color(0.03, 0.03, 0.04), 0.08, 0.0, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.95)
	var glint_mat := _mat(Color(1.0, 1.0, 1.0), 0.05, 0.0, Color(1.0, 1.0, 1.0), 0.9)

	_add_sphere(parent, eye_r, sclera_mat, pos, Vector3.ZERO, Vector3(1.05, 0.96, bulge), 16, 10)
	var iris_pos := pos + Vector3(look_offset.x, look_offset.y, eye_r * 0.72 * bulge)
	_add_sphere(parent, eye_r * 0.56, iris_mat, iris_pos, Vector3.ZERO, Vector3(1.0, 1.0, 0.52), 14, 8)
	var pupil_pos := pos + Vector3(look_offset.x * 1.15, look_offset.y * 1.15, eye_r * 0.92 * bulge)
	_add_sphere(parent, eye_r * 0.30, pupil_mat, pupil_pos, Vector3.ZERO, Vector3(1.0, 1.0, 0.45), 12, 8)
	_add_sphere(parent, eye_r * 0.12, glint_mat, pupil_pos + Vector3(eye_r * 0.18, eye_r * 0.16, eye_r * 0.12), Vector3.ZERO, Vector3.ONE, 8, 6)


static func _add_sneaker(
	parent: Node3D,
	pos: Vector3,
	upper_mat: Material,
	sole_mat: Material,
	accent_mat: Material,
	yaw_deg: float = 0.0,
	scale_mult: float = 1.0
) -> void:
	var shoe := Node3D.new()
	shoe.position = pos
	shoe.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	shoe.scale = Vector3.ONE * scale_mult
	parent.add_child(shoe)

	# Outsole sits cleanly on y = 0.0 (height 0.05 -> center y = 0.025)
	_add_bevel_box(shoe, Vector3(0.145, 0.05, 0.30), sole_mat, Vector3(0.0, 0.025, 0.04), Vector3.ZERO, 0.015)
	# Main upper body
	_add_capsule(shoe, 0.068, 0.24, upper_mat, Vector3(0.0, 0.085, 0.03), Vector3(90.0, 0.0, 0.0), Vector3(1.02, 1.0, 0.85))
	# Rounded toe cap
	_add_sphere(shoe, 0.068, sole_mat, Vector3(0.0, 0.068, 0.145), Vector3.ZERO, Vector3(1.0, 0.72, 0.95), 14, 8)
	# Ankle collar & tongue
	_add_cyl(shoe, 0.066, 0.072, 0.085, upper_mat, Vector3(0.0, 0.125, -0.02))
	_add_bevel_box(shoe, Vector3(0.075, 0.06, 0.09), accent_mat, Vector3(0.0, 0.118, 0.055), Vector3(-22.0, 0.0, 0.0), 0.012)


# ==============================================================================
# 5. KEY & PEELE "DRAXX THEM SKLOUNST" DUO
# ==============================================================================

static func _build_draxx_sklounst_duo() -> Node3D:
	var root := Node3D.new()
	root.name = "draxx_sklounst_duo"

	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# --- LEFT CHARACTER: JORDAN PEELE (x = -0.68) ---
	_build_peele_character(anim_root, Vector3(-0.68, 0.0, 0.0))

	# --- RIGHT CHARACTER: KEEGAN-MICHAEL KEY (x = +0.68) ---
	_build_key_character(anim_root, Vector3(0.68, 0.0, 0.0))

	return root


static func _build_peele_character(anim_root: Node3D, base_pos: Vector3) -> void:
	var peele := Node3D.new()
	peele.name = "PeeleCharacter"
	peele.position = base_pos
	peele.rotation_degrees = Vector3(0.0, 12.0, 0.0) # Angled slightly toward Key
	anim_root.add_child(peele)

	var skin := _mat(Color(0.55, 0.35, 0.23), 0.58)
	var lip_mat := _mat(Color(0.46, 0.24, 0.21), 0.42)
	var teeth_mat := _mat(Color(0.95, 0.94, 0.90), 0.22)
	var mouth_dark := _mat(Color(0.14, 0.04, 0.05), 0.85)
	var hair := _mat(Color(0.10, 0.07, 0.05), 0.95)
	var cardigan_tan := _mat(Color(0.49, 0.34, 0.21), 0.88)
	var cardigan_dark := _mat(Color(0.24, 0.14, 0.08), 0.90)
	var black_tee := _mat(Color(0.08, 0.08, 0.09), 0.86)
	var jeans := _mat(Color(0.16, 0.22, 0.34), 0.84)
	var belt_mat := _mat(Color(0.14, 0.10, 0.07), 0.55)
	var buckle_mat := PropPBRMaterials.get_metal_mat(Color(0.76, 0.66, 0.42), 0.82, 0.65)
	var shoe_upper := _mat(Color(0.32, 0.20, 0.12), 0.62)
	var shoe_sole := _mat(Color(0.92, 0.90, 0.85), 0.72)

	# Sneakers grounded at y = 0.0
	_add_sneaker(peele, Vector3(-0.14, 0.0, 0.02), shoe_upper, shoe_sole, cardigan_tan, -8.0)
	_add_sneaker(peele, Vector3(0.14, 0.0, 0.02), shoe_upper, shoe_sole, cardigan_tan, 10.0)

	# Legs (relaxed wide hype stance)
	_add_cyl(peele, 0.098, 0.082, 0.42, jeans, Vector3(-0.14, 0.34, 0.0), Vector3(0, 0, 2.0))
	_add_cyl(peele, 0.118, 0.096, 0.42, jeans, Vector3(-0.13, 0.70, 0.0), Vector3(0, 0, -2.0))
	_add_cyl(peele, 0.098, 0.082, 0.42, jeans, Vector3(0.14, 0.34, 0.0), Vector3(0, 0, -2.0))
	_add_cyl(peele, 0.118, 0.096, 0.42, jeans, Vector3(0.13, 0.70, 0.0), Vector3(0, 0, 2.0))

	# Pelvis & belt
	_add_sphere(peele, 0.21, jeans, Vector3(0.0, 0.88, 0.0), Vector3.ZERO, Vector3(1.12, 0.72, 0.86))
	_add_cyl(peele, 0.225, 0.225, 0.06, belt_mat, Vector3(0.0, 0.95, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.82))
	_add_bevel_box(peele, Vector3(0.07, 0.065, 0.03), buckle_mat, Vector3(0.0, 0.95, 0.185), Vector3.ZERO, 0.008)

	# Torso: Black t-shirt core + cozy brown-and-tan vertical-ribbed cardigan jacket
	_add_cyl(peele, 0.23, 0.20, 0.54, black_tee, Vector3(0.0, 1.22, 0.01), Vector3.ZERO, Vector3(1.05, 1.0, 0.78))
	# Left & right cardigan front panels (leaving open V for black tee)
	_add_bevel_box(peele, Vector3(0.20, 0.56, 0.34), cardigan_tan, Vector3(-0.145, 1.21, 0.0), Vector3(0, 0, 2.0), 0.04)
	_add_bevel_box(peele, Vector3(0.20, 0.56, 0.34), cardigan_tan, Vector3(0.145, 1.21, 0.0), Vector3(0, 0, -2.0), 0.04)
	# Back panel of cardigan
	_add_bevel_box(peele, Vector3(0.46, 0.56, 0.18), cardigan_tan, Vector3(0.0, 1.21, -0.09), Vector3.ZERO, 0.04)
	# Bold dark-brown vertical cardigan stripes & ribbed texture bands
	for sx in [-0.21, -0.11, 0.11, 0.21]:
		_add_bevel_box(peele, Vector3(0.042, 0.54, 0.035), cardigan_dark, Vector3(sx, 1.21, 0.165), Vector3.ZERO, 0.008)
	# Thick ribbed cardigan shawl/lapel collar wrapping up around neck
	_add_capsule(peele, 0.055, 0.36, cardigan_tan, Vector3(-0.10, 1.38, 0.14), Vector3(12.0, 0.0, -24.0), Vector3(0.95, 1.0, 0.65))
	_add_capsule(peele, 0.055, 0.36, cardigan_tan, Vector3(0.10, 1.38, 0.14), Vector3(12.0, 0.0, 24.0), Vector3(0.95, 1.0, 0.65))
	_add_torus(peele, 0.15, 0.042, cardigan_dark, Vector3(0.0, 1.49, -0.02), Vector3(16.0, 0.0, 0.0), Vector3(1.05, 1.0, 0.95))

	# Neck
	_add_cyl(peele, 0.072, 0.084, 0.14, skin, Vector3(0.0, 1.53, 0.01))

	# --- HEAD (Named "Head" for MemeNpcKit animation) ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.60, 0.01)
	peele.add_child(head)

	# Full rounded skull & cheeks
	_add_sphere(head, 0.155, skin, Vector3(0.0, 0.13, 0.0), Vector3.ZERO, Vector3(0.96, 1.12, 0.98), 24, 16)
	_add_sphere(head, 0.105, skin, Vector3(0.0, 0.06, 0.04), Vector3.ZERO, Vector3(1.12, 0.88, 0.96), 18, 12) # Jaw/cheeks
	# Ears
	_add_sphere(head, 0.036, skin, Vector3(-0.148, 0.115, -0.01), Vector3(0, 0, 10.0), Vector3(0.45, 1.05, 0.72))
	_add_sphere(head, 0.036, skin, Vector3(0.148, 0.115, -0.01), Vector3(0, 0, -10.0), Vector3(0.45, 1.05, 0.72))

	# TOWERING POMPADOUR-FLATTOP AFRO overhanging his brow!
	# Main towering afro column
	_add_cyl(head, 0.165, 0.152, 0.25, hair, Vector3(0.0, 0.34, 0.01), Vector3(6.0, 0.0, 0.0), Vector3(1.02, 1.0, 1.06), 24)
	# Rounded flattop crown
	_add_sphere(head, 0.162, hair, Vector3(0.0, 0.44, 0.015), Vector3.ZERO, Vector3(1.02, 0.42, 1.08), 22, 12)
	# Dramatic overhanging front pompadour shelf jutting over forehead (+Z)
	_add_capsule(head, 0.072, 0.26, hair, Vector3(0.0, 0.275, 0.125), Vector3(0.0, 0.0, 90.0), Vector3(1.0, 1.0, 1.22))
	_add_sphere(head, 0.115, hair, Vector3(0.0, 0.32, 0.115), Vector3.ZERO, Vector3(1.22, 0.74, 0.88), 20, 12)
	# Tapered side & back hair wrap
	_add_sphere(head, 0.152, hair, Vector3(0.0, 0.19, -0.045), Vector3.ZERO, Vector3(1.03, 0.96, 0.92), 20, 12)
	_add_bevel_box(head, Vector3(0.032, 0.14, 0.065), hair, Vector3(-0.142, 0.145, 0.02), Vector3.ZERO, 0.008)
	_add_bevel_box(head, Vector3(0.032, 0.14, 0.065), hair, Vector3(0.142, 0.145, 0.02), Vector3.ZERO, 0.008)

	# Eyes (looking slightly right toward Key with hype intensity)
	_add_eye(head, Vector3(-0.054, 0.145, 0.128), 0.022, Color(0.16, 0.09, 0.05), Vector3(0.006, 0.001, 0.0), 0.95)
	_add_eye(head, Vector3(0.054, 0.145, 0.128), 0.022, Color(0.16, 0.09, 0.05), Vector3(0.006, 0.001, 0.0), 0.95)

	# DOUBLE-NOTCHED EYEBROWS (3 discrete segments per brow!)
	for side in [-1.0, 1.0]:
		_add_bevel_box(head, Vector3(0.024, 0.011, 0.014), hair, Vector3(side * 0.030, 0.178, 0.140), Vector3(0, 0, side * -8.0), 0.003)
		_add_bevel_box(head, Vector3(0.016, 0.011, 0.014), hair, Vector3(side * 0.058, 0.181, 0.138), Vector3(0, 0, side * 4.0), 0.003)
		_add_bevel_box(head, Vector3(0.016, 0.011, 0.014), hair, Vector3(side * 0.082, 0.176, 0.131), Vector3(0, 0, side * 14.0), 0.003)

	# Broad nose with nostrils
	_add_sphere(head, 0.026, skin, Vector3(0.0, 0.105, 0.154), Vector3.ZERO, Vector3(1.18, 0.85, 0.92), 14, 10)
	_add_sphere(head, 0.016, skin, Vector3(-0.020, 0.098, 0.148))
	_add_sphere(head, 0.016, skin, Vector3(0.020, 0.098, 0.148))

	# Expressive open grin showing upper teeth
	_add_sphere(head, 0.042, mouth_dark, Vector3(0.0, 0.046, 0.132), Vector3.ZERO, Vector3(1.12, 0.56, 0.55))
	_add_bevel_box(head, Vector3(0.058, 0.016, 0.018), teeth_mat, Vector3(0.0, 0.054, 0.145), Vector3.ZERO, 0.004)
	_add_capsule(head, 0.012, 0.072, lip_mat, Vector3(0.0, 0.065, 0.146), Vector3(0, 0, 90.0))
	_add_capsule(head, 0.014, 0.068, lip_mat, Vector3(0.0, 0.032, 0.146), Vector3(0, 0, 90.0))

	# ICONIC PARTED MUSTACHE (two tufts under nostrils) + 3-STRIPE VERTICAL CHIN BEARD!
	_add_bevel_box(head, Vector3(0.016, 0.016, 0.014), hair, Vector3(-0.014, 0.080, 0.150), Vector3.ZERO, 0.004)
	_add_bevel_box(head, Vector3(0.016, 0.016, 0.014), hair, Vector3(0.014, 0.080, 0.150), Vector3.ZERO, 0.004)
	# 3 vertical chin stripes!
	for cx in [-0.024, 0.0, 0.024]:
		_add_bevel_box(head, Vector3(0.011, 0.048, 0.014), hair, Vector3(cx, 0.002, 0.142), Vector3(12.0, 0.0, 0.0), 0.003)
	# Thin jawline chin-strap connecting sideburns to chin
	_add_capsule(head, 0.009, 0.16, hair, Vector3(-0.105, 0.042, 0.075), Vector3(32.0, 22.0, -35.0))
	_add_capsule(head, 0.009, 0.16, hair, Vector3(0.105, 0.042, 0.075), Vector3(32.0, -22.0, 35.0))

	# --- PEELE'S ARMS (Karate-chop hype pose!) ---
	# Left arm (outer arm, raised in chop-ready hype stance)
	var peele_l_arm := Node3D.new()
	peele_l_arm.name = "PeeleLeftArm"
	peele_l_arm.position = Vector3(-0.27, 1.42, 0.0)
	peele.add_child(peele_l_arm)
	_add_sphere(peele_l_arm, 0.088, cardigan_tan, Vector3(0.0, 0.0, 0.0))
	_add_cyl(peele_l_arm, 0.075, 0.066, 0.30, cardigan_tan, Vector3(-0.06, -0.14, 0.06), Vector3(24.0, 0.0, -18.0))
	_add_cyl(peele_l_arm, 0.064, 0.056, 0.28, cardigan_dark, Vector3(-0.07, -0.22, 0.22), Vector3(78.0, 0.0, 12.0))
	# Flat karate-chop hand!
	_add_bevel_box(peele_l_arm, Vector3(0.032, 0.095, 0.135), skin, Vector3(-0.06, -0.21, 0.38), Vector3(0.0, 8.0, 0.0), 0.01)
	_add_capsule(peele_l_arm, 0.014, 0.055, skin, Vector3(-0.055, -0.155, 0.36), Vector3(50.0, 0.0, 0.0))

	# Right arm (Named "RightArm" for MemeNpcKit animation — dramatic raised karate-chop!)
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(0.27, 1.42, 0.0)
	peele.add_child(right_arm)
	_add_sphere(right_arm, 0.088, cardigan_tan, Vector3(0.0, 0.0, 0.0))
	_add_cyl(right_arm, 0.075, 0.066, 0.30, cardigan_tan, Vector3(0.07, -0.12, 0.09), Vector3(38.0, 0.0, 22.0))
	_add_cyl(right_arm, 0.064, 0.056, 0.28, cardigan_dark, Vector3(0.08, -0.06, 0.26), Vector3(112.0, 0.0, -14.0))
	# Raised karate-chop hand!
	_add_bevel_box(right_arm, Vector3(0.032, 0.098, 0.140), skin, Vector3(0.06, 0.02, 0.40), Vector3(-22.0, -10.0, 0.0), 0.01)
	_add_capsule(right_arm, 0.014, 0.055, skin, Vector3(0.055, 0.075, 0.37), Vector3(35.0, 0.0, 0.0))


static func _build_key_character(anim_root: Node3D, base_pos: Vector3) -> void:
	var key_node := Node3D.new()
	key_node.name = "KeyCharacter"
	key_node.position = base_pos
	key_node.rotation_degrees = Vector3(0.0, -14.0, 0.0) # Leaning in toward Peele
	anim_root.add_child(key_node)

	var skin := _mat(Color(0.62, 0.42, 0.28), 0.50, 0.0, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.22)
	var dome_skin := _mat(Color(0.64, 0.44, 0.30), 0.34, 0.0, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.55) # Glossy sculpted skull!
	var lip_mat := _mat(Color(0.54, 0.27, 0.24), 0.38)
	var mouth_dark := _mat(Color(0.11, 0.03, 0.04), 0.90)
	var hair_gel := _mat(Color(0.06, 0.05, 0.05), 0.22, 0.05, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.85) # Glossy wavy gel strands
	var beard_mat := _mat(Color(0.11, 0.09, 0.08), 0.88)
	var jacket_olive := _mat(Color(0.56, 0.58, 0.51), 0.78)
	var stripe_black := _mat(Color(0.07, 0.07, 0.08), 0.65)
	var dark_tee := _mat(Color(0.20, 0.21, 0.19), 0.86)
	var track_pants := _mat(Color(0.16, 0.17, 0.16), 0.82)
	var shoe_upper := _mat(Color(0.14, 0.15, 0.15), 0.55)
	var shoe_sole := _mat(Color(0.94, 0.94, 0.92), 0.68)
	var zip_metal := PropPBRMaterials.get_metal_mat(Color(0.74, 0.76, 0.78), 0.82, 0.55)

	# Sneakers grounded at y = 0.0
	_add_sneaker(key_node, Vector3(-0.14, 0.0, 0.02), shoe_upper, shoe_sole, jacket_olive, -10.0)
	_add_sneaker(key_node, Vector3(0.14, 0.0, 0.02), shoe_upper, shoe_sole, jacket_olive, 8.0)

	# Leaner, slightly taller legs
	_add_cyl(key_node, 0.088, 0.074, 0.45, track_pants, Vector3(-0.14, 0.36, 0.0))
	_add_cyl(key_node, 0.105, 0.086, 0.45, track_pants, Vector3(-0.13, 0.76, 0.0))
	_add_cyl(key_node, 0.088, 0.074, 0.45, track_pants, Vector3(0.14, 0.36, 0.0))
	_add_cyl(key_node, 0.105, 0.086, 0.45, track_pants, Vector3(0.13, 0.76, 0.0))
	# White/olive side stripes on track pants
	_add_bevel_box(key_node, Vector3(0.016, 0.82, 0.024), jacket_olive, Vector3(-0.228, 0.56, 0.0), Vector3.ZERO, 0.004)
	_add_bevel_box(key_node, Vector3(0.016, 0.82, 0.024), jacket_olive, Vector3(0.228, 0.56, 0.0), Vector3.ZERO, 0.004)

	# Pelvis & torso (olive-grey zip-up 3-stripe track jacket over dark tee)
	_add_sphere(key_node, 0.19, track_pants, Vector3(0.0, 0.96, 0.0), Vector3.ZERO, Vector3(1.08, 0.70, 0.82))
	_add_cyl(key_node, 0.21, 0.185, 0.56, dark_tee, Vector3(0.0, 1.30, 0.01), Vector3.ZERO, Vector3(1.02, 1.0, 0.74))
	# Track jacket left & right front halves
	_add_bevel_box(key_node, Vector3(0.19, 0.58, 0.31), jacket_olive, Vector3(-0.14, 1.29, 0.0), Vector3(0, 0, 2.0), 0.038)
	_add_bevel_box(key_node, Vector3(0.19, 0.58, 0.31), jacket_olive, Vector3(0.14, 1.29, 0.0), Vector3(0, 0, -2.0), 0.038)
	_add_bevel_box(key_node, Vector3(0.44, 0.58, 0.16), jacket_olive, Vector3(0.0, 1.29, -0.08), Vector3.ZERO, 0.038)
	# Zipper edges
	_add_bevel_box(key_node, Vector3(0.014, 0.52, 0.018), zip_metal, Vector3(-0.048, 1.27, 0.155), Vector3.ZERO, 0.004)
	_add_bevel_box(key_node, Vector3(0.014, 0.52, 0.018), zip_metal, Vector3(0.048, 1.27, 0.155), Vector3.ZERO, 0.004)
	# High flared track-jacket collar
	_add_bevel_box(key_node, Vector3(0.13, 0.15, 0.16), jacket_olive, Vector3(-0.12, 1.56, 0.05), Vector3(8.0, 18.0, 22.0), 0.018)
	_add_bevel_box(key_node, Vector3(0.13, 0.15, 0.16), jacket_olive, Vector3(0.12, 1.56, 0.05), Vector3(8.0, -18.0, -22.0), 0.018)
	_add_torus(key_node, 0.14, 0.032, jacket_olive, Vector3(0.0, 1.58, -0.02), Vector3(12.0, 0.0, 0.0))

	# 3 bold black stripes across BOTH shoulders!
	for side in [-1.0, 1.0]:
		for st_i in [-1, 0, 1]:
			_add_bevel_box(
				key_node,
				Vector3(0.16, 0.016, 0.022),
				stripe_black,
				Vector3(side * 0.19, 1.575, float(st_i) * 0.034),
				Vector3(0.0, 0.0, side * -12.0),
				0.004
			)

	# Neck (leaning slightly forward in intense hype!)
	_add_cyl(key_node, 0.066, 0.078, 0.16, skin, Vector3(0.0, 1.62, 0.03), Vector3(10.0, 0.0, 0.0))

	# --- KEY'S HEAD ---
	var key_head := Node3D.new()
	key_head.name = "KeyHead"
	key_head.position = Vector3(0.0, 1.70, 0.05)
	key_node.add_child(key_head)

	# Leaner elongated oval skull with glossy crown
	_add_sphere(key_head, 0.148, dome_skin, Vector3(0.0, 0.155, -0.005), Vector3.ZERO, Vector3(0.90, 1.18, 0.96), 24, 16)
	_add_sphere(key_head, 0.095, skin, Vector3(0.0, 0.045, 0.035), Vector3.ZERO, Vector3(0.98, 0.92, 0.92), 18, 12)
	# Ears
	_add_sphere(key_head, 0.036, skin, Vector3(-0.138, 0.125, -0.01), Vector3(0, 0, 8.0), Vector3(0.45, 1.08, 0.72))
	_add_sphere(key_head, 0.036, skin, Vector3(0.138, 0.125, -0.01), Vector3(0, 0, -8.0), Vector3(0.45, 1.08, 0.72))

	# Back dark hair cap + little wavy hair tuft behind ears/nape
	_add_sphere(key_head, 0.146, hair_gel, Vector3(0.0, 0.175, -0.045), Vector3.ZERO, Vector3(0.94, 1.05, 0.82), 20, 12)
	_add_sphere(key_head, 0.042, hair_gel, Vector3(0.115, 0.065, -0.065), Vector3.ZERO, Vector3(0.75, 1.15, 0.85))
	_add_sphere(key_head, 0.042, hair_gel, Vector3(-0.115, 0.065, -0.065), Vector3.ZERO, Vector3(0.75, 1.15, 0.85))

	# ICONIC WAVY-LINE HAIR-NET / SWOOPING GEL STRANDS across forehead & crown!
	# Forehead wavy border band
	_add_torus(key_head, 0.126, 0.0065, hair_gel, Vector3(0.0, 0.215, 0.025), Vector3(22.0, 0.0, 0.0), Vector3(1.02, 1.0, 0.96), 28)
	# 7 swooping S-curved gel strands arching from crown down to forehead!
	for i in range(7):
		var frac := (float(i) - 3.0) / 3.0 # -1.0 .. +1.0
		var x_pos := frac * 0.105
		var z_off := cos(frac * 1.15) * 0.115
		var wave_rot := sin(float(i) * 1.8) * 18.0
		_add_capsule(
			key_head,
			0.0062,
			0.125,
			hair_gel,
			Vector3(x_pos, 0.268 - absf(frac) * 0.032, z_off * 0.88),
			Vector3(52.0 - absf(frac) * 12.0, frac * 28.0, wave_rot)
		)
	# Cross-net horizontal wave loops on forehead
	_add_torus(key_head, 0.112, 0.0055, hair_gel, Vector3(0.0, 0.262, 0.015), Vector3(36.0, 0.0, 6.0), Vector3(0.98, 1.0, 0.95), 24)

	# WIDE BULGING INTENSE EYES + thin raised arched eyebrows
	_add_eye(key_head, Vector3(-0.048, 0.152, 0.122), 0.026, Color(0.18, 0.11, 0.06), Vector3(-0.006, 0.002, 0.0), 1.18)
	_add_eye(key_head, Vector3(0.048, 0.152, 0.122), 0.026, Color(0.18, 0.11, 0.06), Vector3(-0.006, 0.002, 0.0), 1.18)
	_add_capsule(key_head, 0.0055, 0.056, beard_mat, Vector3(-0.052, 0.194, 0.132), Vector3(0, 0, 78.0))
	_add_capsule(key_head, 0.0055, 0.056, beard_mat, Vector3(0.052, 0.194, 0.132), Vector3(0, 0, -78.0))

	# Sculpted nose
	_add_capsule(key_head, 0.016, 0.058, skin, Vector3(0.0, 0.115, 0.145), Vector3(-16.0, 0.0, 0.0))
	_add_sphere(key_head, 0.020, skin, Vector3(0.0, 0.095, 0.152), Vector3.ZERO, Vector3(1.05, 0.85, 0.95))

	# ICONIC "O"-SHAPED HYPE MOUTH ("SKLOUNST!")
	_add_torus(key_head, 0.024, 0.011, lip_mat, Vector3(0.0, 0.042, 0.140), Vector3(90.0, 0.0, 0.0), Vector3(0.92, 1.0, 1.08), 20)
	_add_sphere(key_head, 0.020, mouth_dark, Vector3(0.0, 0.042, 0.132), Vector3.ZERO, Vector3(0.95, 1.05, 0.65))

	# DRAMATIC ANGULAR GEOMETRIC CUT-OUT SIDEBURN / JAWLINE BEARD + thin mustache!
	# Thin curving mustache & goatee framing the "O" mouth
	_add_torus(key_head, 0.034, 0.0058, beard_mat, Vector3(0.0, 0.044, 0.134), Vector3(90.0, 0.0, 0.0), Vector3(1.12, 1.0, 1.15), 18)
	_add_bevel_box(key_head, Vector3(0.012, 0.036, 0.012), beard_mat, Vector3(0.0, 0.004, 0.132), Vector3(14.0, 0.0, 0.0), 0.003)
	# Geometric angular cheek/sideburn cutout wedges on BOTH sides!
	for side in [-1.0, 1.0]:
		# Upper triangle patch below temple
		_add_bevel_box(key_head, Vector3(0.014, 0.055, 0.038), beard_mat, Vector3(side * 0.118, 0.092, 0.048), Vector3(16.0, side * -28.0, side * 12.0), 0.003)
		# Lower angular trapezoid patch along jaw (with shaved diagonal gap between!)
		_add_bevel_box(key_head, Vector3(0.014, 0.046, 0.048), beard_mat, Vector3(side * 0.098, 0.032, 0.075), Vector3(24.0, side * -38.0, side * 24.0), 0.003)
		# Jawline connecting bar to chin
		_add_capsule(key_head, 0.0085, 0.095, beard_mat, Vector3(side * 0.058, 0.002, 0.112), Vector3(22.0, side * -36.0, side * 62.0))

	# --- KEY'S ARMS ---
	# Left arm (Named "LeftArm" for MemeNpcKit animation — hype pointing/gesturing toward Peele!)
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(-0.26, 1.50, 0.0)
	key_node.add_child(left_arm)
	_add_sphere(left_arm, 0.082, jacket_olive, Vector3.ZERO)
	_add_cyl(left_arm, 0.068, 0.058, 0.31, jacket_olive, Vector3(-0.07, -0.14, 0.08), Vector3(32.0, 0.0, -20.0))
	# 3-stripe accent along upper sleeve
	_add_bevel_box(left_arm, Vector3(0.020, 0.28, 0.048), stripe_black, Vector3(-0.125, -0.13, 0.08), Vector3(32.0, 0.0, -20.0), 0.004)
	_add_cyl(left_arm, 0.058, 0.050, 0.28, jacket_olive, Vector3(-0.09, -0.10, 0.25), Vector3(106.0, 0.0, 14.0))
	# Expressive hype hand with pointing index finger!
	_add_sphere(left_arm, 0.044, skin, Vector3(-0.08, -0.04, 0.39), Vector3.ZERO, Vector3(0.92, 0.95, 1.12))
	_add_capsule(left_arm, 0.011, 0.068, skin, Vector3(-0.075, -0.015, 0.455), Vector3(84.0, 0.0, 0.0))

	# Right arm (Named "PropNode" for MemeNpcKit animation — cocked hype fist!)
	var prop_arm := Node3D.new()
	prop_arm.name = "PropNode"
	prop_arm.position = Vector3(0.26, 1.50, 0.0)
	key_node.add_child(prop_arm)
	_add_sphere(prop_arm, 0.082, jacket_olive, Vector3.ZERO)
	_add_cyl(prop_arm, 0.068, 0.058, 0.31, jacket_olive, Vector3(0.08, -0.14, 0.06), Vector3(26.0, 0.0, 22.0))
	_add_bevel_box(prop_arm, Vector3(0.020, 0.28, 0.048), stripe_black, Vector3(0.135, -0.13, 0.06), Vector3(26.0, 0.0, 22.0), 0.004)
	_add_cyl(prop_arm, 0.058, 0.050, 0.28, jacket_olive, Vector3(0.10, -0.18, 0.23), Vector3(86.0, 0.0, -14.0))
	# Clenched hype fist
	_add_bevel_box(prop_arm, Vector3(0.078, 0.082, 0.092), skin, Vector3(0.09, -0.18, 0.38), Vector3.ZERO, 0.022)


# ==============================================================================
# 6. AGE OF EMPIRES II "WOLOLO" MONK
# ==============================================================================

static func _build_wololo_monk() -> Node3D:
	var root := Node3D.new()
	root.name = "wololo_monk"

	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Materials
	var skin := _mat(Color(0.76, 0.56, 0.42), 0.48, 0.0, Color(0, 0, 0, 0), 0.0, 0.0, 0.5, 0.18) # Tanned dome with specular shine
	var hair_grey := _mat(Color(0.24, 0.24, 0.26), 0.90)
	var eye_shadow := _mat(Color(0.24, 0.15, 0.12), 0.85)
	var robe_burlap := PropPBRMaterials.get_siding_mat(Color(0.72, 0.59, 0.41), 1.25)
	var tabard_blue := PropPBRMaterials.get_siding_mat(Color(0.08, 0.36, 0.78), 1.15)
	var stole_white := PropPBRMaterials.get_siding_mat(Color(0.88, 0.88, 0.86), 1.15)
	var rope_mat := _mat(Color(0.54, 0.44, 0.28), 0.94)
	var sandal_mat := _mat(Color(0.28, 0.18, 0.11), 0.82)
	var sleeve_inside := _mat(Color(0.14, 0.11, 0.08), 0.95)

	# Tome materials
	var tome_cover := PropPBRMaterials.get_rock_mat(Color(0.56, 0.52, 0.44), 1.05)
	var tome_frame := PropPBRMaterials.get_bark_mat(Color(0.38, 0.24, 0.13), 0.95)
	var tome_pages := _mat(Color(0.84, 0.79, 0.67), 0.88)

	# Staff & Wololo energy materials
	var staff_wood := PropPBRMaterials.get_bark_mat(Color(0.70, 0.49, 0.28), 0.92)
	var wololo_blue := _mat(Color(0.20, 0.72, 1.0), 0.15, 0.1, Color(0.18, 0.72, 1.0), 2.8, 0.6, 0.5, 0.0, 0.82)
	var wololo_gold := _mat(Color(1.0, 0.86, 0.38), 0.18, 0.2, Color(1.0, 0.82, 0.28), 2.2)

	# --- FEET & SANDALS (grounded at y = 0.0) ---
	for side in [-1.0, 1.0]:
		_add_bevel_box(anim_root, Vector3(0.13, 0.036, 0.27), sandal_mat, Vector3(side * 0.14, 0.018, 0.04), Vector3(0, side * 7.0, 0), 0.01)
		_add_capsule(anim_root, 0.052, 0.20, skin, Vector3(side * 0.14, 0.062, 0.04), Vector3(90.0, side * 7.0, 0.0), Vector3(1.0, 1.0, 0.68))
		_add_bevel_box(anim_root, Vector3(0.115, 0.018, 0.04), sandal_mat, Vector3(side * 0.14, 0.086, 0.06), Vector3(0, side * 7.0, 0), 0.005)

	# --- FULL-LENGTH BURLAP MONASTIC ROBE ---
	# Flared lower robe skirt (bottom at y = 0.06 so sandals peek out cleanly)
	_add_cyl(anim_root, 0.24, 0.39, 1.02, robe_burlap, Vector3(0.0, 0.57, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.92), 26)
	# Upper monastic torso
	_add_cyl(anim_root, 0.28, 0.23, 0.58, robe_burlap, Vector3(0.0, 1.32, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.84), 24)
	# Broad draped robe shoulders
	_add_sphere(anim_root, 0.24, robe_burlap, Vector3(0.0, 1.54, 0.0), Vector3.ZERO, Vector3(1.42, 0.56, 0.92), 22, 12)

	# --- ICONIC ROYAL-BLUE CENTER TABARD (front & back!) ---
	_add_bevel_box(anim_root, Vector3(0.32, 1.44, 0.055), tabard_blue, Vector3(0.0, 0.86, 0.24), Vector3(-6.0, 0.0, 0.0), 0.016)
	_add_bevel_box(anim_root, Vector3(0.32, 1.44, 0.055), tabard_blue, Vector3(0.0, 0.86, -0.22), Vector3(6.0, 0.0, 0.0), 0.016)
	# Royal-blue shoulder yoke
	_add_sphere(anim_root, 0.245, tabard_blue, Vector3(0.0, 1.56, 0.01), Vector3.ZERO, Vector3(1.36, 0.44, 0.96), 20, 10)

	# --- THICK OFF-WHITE / SILVER VERTICAL STOLE BANDS DRAPED OVER BOTH SHOULDERS ---
	for side in [-1.0, 1.0]:
		# Front hanging stole band framing the blue tabard
		_add_bevel_box(anim_root, Vector3(0.095, 1.42, 0.042), stole_white, Vector3(side * 0.168, 0.89, 0.262), Vector3(-6.0, 0.0, side * -2.0), 0.012)
		# Shoulder arch of stole
		_add_capsule(anim_root, 0.052, 0.26, stole_white, Vector3(side * 0.18, 1.60, 0.02), Vector3(88.0, 0.0, side * -12.0), Vector3(1.0, 1.0, 0.62))
		# Back hanging stole band
		_add_bevel_box(anim_root, Vector3(0.095, 1.38, 0.042), stole_white, Vector3(side * 0.168, 0.89, -0.238), Vector3(6.0, 0.0, side * 2.0), 0.012)

	# Knotted hemp rope cincture / waist belt
	_add_torus(anim_root, 0.245, 0.024, rope_mat, Vector3(0.0, 1.06, 0.01), Vector3.ZERO, Vector3(1.12, 1.0, 0.96), 28)
	_add_capsule(anim_root, 0.018, 0.34, rope_mat, Vector3(-0.14, 0.88, 0.26), Vector3(8.0, 0.0, 6.0))

	# Neck
	_add_cyl(anim_root, 0.082, 0.098, 0.14, skin, Vector3(0.0, 1.66, 0.03), Vector3(12.0, 0.0, 0.0))

	# --- HEAD (Smooth tanned bald dome + horseshoe grey hair + furrowed AoE II brow!) ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.74, 0.05)
	anim_root.add_child(head)

	# Smooth tanned bald cranium & strong angular AoE II jaw
	_add_sphere(head, 0.165, skin, Vector3(0.0, 0.17, 0.0), Vector3.ZERO, Vector3(0.95, 1.16, 1.02), 24, 16)
	_add_bevel_box(head, Vector3(0.185, 0.135, 0.185), skin, Vector3(0.0, 0.055, 0.032), Vector3(6.0, 0.0, 0.0), 0.048)
	# Ears
	_add_sphere(head, 0.036, skin, Vector3(-0.155, 0.135, -0.01), Vector3(0, 0, 8.0), Vector3(0.45, 1.05, 0.72))
	_add_sphere(head, 0.036, skin, Vector3(0.155, 0.135, -0.01), Vector3(0, 0, -8.0), Vector3(0.45, 1.05, 0.72))

	# HORSESHOE RING OF DARK-GREY HAIR wrapping around back & temples!
	_add_torus(head, 0.152, 0.026, hair_grey, Vector3(0.0, 0.165, -0.038), Vector3(-16.0, 0.0, 0.0), Vector3(1.04, 1.0, 0.92), 24)
	# Clean forehead mask? No — position the hair ring cleanly behind x/z so forehead is completely bald,
	# and add curved temple tufts above the ears!
	_add_capsule(head, 0.024, 0.10, hair_grey, Vector3(-0.145, 0.162, 0.015), Vector3(72.0, 12.0, 0.0))
	_add_capsule(head, 0.024, 0.10, hair_grey, Vector3(0.145, 0.162, 0.015), Vector3(72.0, -12.0, 0.0))
	_add_sphere(head, 0.142, hair_grey, Vector3(0.0, 0.145, -0.068), Vector3.ZERO, Vector3(1.05, 0.78, 0.72), 18, 10)

	# INTENSE FURROWED BROW & DEEP-SET SHADOWED EYES
	_add_bevel_box(head, Vector3(0.195, 0.034, 0.052), skin, Vector3(0.0, 0.188, 0.142), Vector3(12.0, 0.0, 0.0), 0.012)
	# Deep eye socket shadows
	_add_sphere(head, 0.034, eye_shadow, Vector3(-0.052, 0.154, 0.138), Vector3.ZERO, Vector3(1.22, 0.78, 0.65))
	_add_sphere(head, 0.034, eye_shadow, Vector3(0.052, 0.154, 0.138), Vector3.ZERO, Vector3(1.22, 0.78, 0.65))
	# Intense piercing eyes nestled under brow
	_add_eye(head, Vector3(-0.052, 0.152, 0.148), 0.018, Color(0.14, 0.10, 0.07), Vector3(0.0, -0.002, 0.0), 0.85)
	_add_eye(head, Vector3(0.052, 0.152, 0.148), 0.018, Color(0.14, 0.10, 0.07), Vector3(0.0, -0.002, 0.0), 0.85)
	# Furrowed V-angled brow creases
	_add_bevel_box(head, Vector3(0.068, 0.014, 0.018), hair_grey, Vector3(-0.052, 0.180, 0.160), Vector3(0, 0, -14.0), 0.004)
	_add_bevel_box(head, Vector3(0.068, 0.014, 0.018), hair_grey, Vector3(0.052, 0.180, 0.160), Vector3(0, 0, 14.0), 0.004)

	# Aquiline sculpted nose & stern set mouth
	_add_bevel_box(head, Vector3(0.032, 0.068, 0.044), skin, Vector3(0.0, 0.118, 0.164), Vector3(-18.0, 0.0, 0.0), 0.010)
	_add_capsule(head, 0.008, 0.062, eye_shadow, Vector3(0.0, 0.048, 0.152), Vector3(0, 0, 90.0))

	# --- RIGHT ARM (Clutching oversized heavy bound Scripture Tome!) ---
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.34, 1.50, 0.02)
	anim_root.add_child(right_arm)

	# Wide burlap bell sleeve
	_add_cyl(right_arm, 0.105, 0.145, 0.38, robe_burlap, Vector3(-0.06, -0.17, 0.08), Vector3(26.0, 0.0, -16.0))
	_add_cyl(right_arm, 0.132, 0.132, 0.03, sleeve_inside, Vector3(-0.11, -0.34, 0.16), Vector3(26.0, 0.0, -16.0))
	# Muscular forearm & hand cradling the bottom of the tome
	_add_cyl(right_arm, 0.058, 0.048, 0.24, skin, Vector3(-0.08, -0.38, 0.24), Vector3(68.0, 0.0, 12.0))
	_add_bevel_box(right_arm, Vector3(0.082, 0.065, 0.105), skin, Vector3(-0.04, -0.43, 0.36), Vector3(0, 0, 0), 0.02)

	# OVERSIZED BOUND SCRIPTURE TOME (tucked under right arm!)
	var tome := Node3D.new()
	tome.name = "ScriptureTome"
	tome.position = Vector3(-0.06, -0.22, 0.28)
	tome.rotation_degrees = Vector3(14.0, 26.0, -18.0)
	right_arm.add_child(tome)
	# Heavy textured linen/leather covers
	_add_bevel_box(tome, Vector3(0.032, 0.56, 0.44), tome_cover, Vector3(-0.072, 0.0, 0.0), Vector3.ZERO, 0.010)
	_add_bevel_box(tome, Vector3(0.032, 0.56, 0.44), tome_cover, Vector3(0.072, 0.0, 0.0), Vector3.ZERO, 0.010)
	# Thick rounded book spine
	_add_cyl(tome, 0.092, 0.092, 0.56, tome_cover, Vector3(0.0, 0.0, -0.21), Vector3.ZERO, Vector3(0.95, 1.0, 0.55))
	# Thick stacked parchment pages block
	_add_bevel_box(tome, Vector3(0.118, 0.51, 0.40), tome_pages, Vector3(0.0, 0.0, 0.01), Vector3.ZERO, 0.008)
	# Raised dark-wood rectangular frame on the outer front cover!
	_add_bevel_box(tome, Vector3(0.026, 0.38, 0.048), tome_frame, Vector3(-0.092, 0.0, -0.12), Vector3.ZERO, 0.006)
	_add_bevel_box(tome, Vector3(0.026, 0.38, 0.048), tome_frame, Vector3(-0.092, 0.0, 0.12), Vector3.ZERO, 0.006)
	_add_bevel_box(tome, Vector3(0.026, 0.048, 0.28), tome_frame, Vector3(-0.092, 0.17, 0.0), Vector3.ZERO, 0.006)
	_add_bevel_box(tome, Vector3(0.026, 0.048, 0.28), tome_frame, Vector3(-0.092, -0.17, 0.0), Vector3.ZERO, 0.006)

	# --- LEFT ARM (Holding gnarled Shepherd's Staff + Wololo Halo!) ---
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.34, 1.50, 0.02)
	anim_root.add_child(left_arm)

	# Wide burlap bell sleeve angled outward then forward
	_add_cyl(left_arm, 0.105, 0.150, 0.42, robe_burlap, Vector3(0.12, -0.18, 0.06), Vector3(18.0, 0.0, 26.0))
	_add_cyl(left_arm, 0.136, 0.136, 0.03, sleeve_inside, Vector3(0.20, -0.36, 0.12), Vector3(18.0, 0.0, 26.0))
	# Forearm reaching inward across body to grip the staff
	_add_cyl(left_arm, 0.056, 0.048, 0.28, skin, Vector3(0.11, -0.40, 0.24), Vector3(68.0, 0.0, -42.0))
	# Gripping hand
	_add_bevel_box(left_arm, Vector3(0.088, 0.085, 0.092), skin, Vector3(0.01, -0.45, 0.34), Vector3.ZERO, 0.024)

	# --- PROP NODE: GNARLED CROOKED WOODEN SHEPHERD'S STAFF + WOLOLO ENERGY RING ---
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.01, -0.45, 0.34)
	prop_node.rotation_degrees = Vector3(10.0, 0.0, 26.0)
	left_arm.add_child(prop_node)

	# Main thick gnarled wooden shaft (extends down to ground & up to crook)
	_add_cyl(prop_node, 0.042, 0.034, 1.48, staff_wood, Vector3(0.0, -0.08, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 1.0), 14)
	# Upper crook bend (thick carved wooden shepherd's hook just like AoE II portrait!)
	_add_cyl(prop_node, 0.052, 0.044, 0.26, staff_wood, Vector3(-0.04, 0.72, 0.02), Vector3(8.0, 0.0, 22.0), Vector3(1.0, 1.0, 1.0), 12)
	_add_sphere(prop_node, 0.064, staff_wood, Vector3(-0.09, 0.84, 0.04), Vector3.ZERO, Vector3(1.15, 0.95, 1.05), 14, 10)
	_add_cyl(prop_node, 0.046, 0.058, 0.24, staff_wood, Vector3(-0.14, 0.75, 0.06), Vector3(14.0, 0.0, -34.0), Vector3(1.0, 1.0, 1.0), 12)
	_add_cyl(prop_node, 0.038, 0.048, 0.18, staff_wood, Vector3(-0.18, 0.59, 0.09), Vector3(18.0, 0.0, -14.0), Vector3(1.0, 1.0, 1.0), 12)

	# Subtle glowing Wololo conversion energy ring & floating rune orbs around the crook!
	_add_torus(prop_node, 0.22, 0.014, wololo_blue, Vector3(-0.09, 0.78, 0.05), Vector3(68.0, 14.0, 0.0), Vector3.ONE, 28)
	_add_torus(prop_node, 0.16, 0.009, wololo_gold, Vector3(-0.09, 0.78, 0.05), Vector3(-52.0, 25.0, 0.0), Vector3.ONE, 24)
	for orb_i in range(4):
		var ang := float(orb_i) * (TAU * 0.25)
		_add_sphere(prop_node, 0.020, wololo_blue, Vector3(-0.09 + cos(ang) * 0.22, 0.78 + sin(ang) * 0.12, 0.05 + sin(ang) * 0.18), Vector3.ZERO, Vector3.ONE, 10, 8)

	var wololo_light := OmniLight3D.new()
	wololo_light.light_color = Color(0.24, 0.72, 1.0)
	wololo_light.light_energy = 1.15
	wololo_light.omni_range = 2.6
	wololo_light.position = Vector3(-0.09, 0.78, 0.12)
	prop_node.add_child(wololo_light)

	return root


# ==============================================================================
# 7. TOP-HAT OIL-CAN MANIAC (Victorian Arsonist)
# ==============================================================================

static func _build_oil_can_maniac() -> Node3D:
	var root := Node3D.new()
	root.name = "oil_can_maniac"

	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Dramatic warm fire-lit Victorian palette
	var coat_brown := _mat(Color(0.32, 0.18, 0.10), 0.84, 0.0, Color(0.22, 0.08, 0.02), 0.18, 0.55, 0.7)
	var coat_dark := _mat(Color(0.21, 0.11, 0.06), 0.88)
	var vest_dark := _mat(Color(0.14, 0.09, 0.07), 0.80)
	var cravat_cream := _mat(Color(0.76, 0.66, 0.54), 0.78)
	var hat_black := _mat(Color(0.10, 0.07, 0.06), 0.72, 0.04, Color(0.16, 0.06, 0.02), 0.12, 0.45, 0.65)
	var hat_band := _mat(Color(0.22, 0.10, 0.06), 0.45)
	var leather_glove := _mat(Color(0.18, 0.11, 0.07), 0.42, 0.08)
	var boot_leather := _mat(Color(0.13, 0.08, 0.05), 0.48, 0.08)
	var brass_mat := PropPBRMaterials.get_metal_mat(Color(0.86, 0.68, 0.34), 0.88, 0.45)
	var skin := _mat(Color(0.72, 0.52, 0.39), 0.58)
	var skin_shadow := _mat(Color(0.30, 0.16, 0.10), 0.85)
	var hair_wild := _mat(Color(0.32, 0.22, 0.15), 0.90)
	var teeth_mat := _mat(Color(0.95, 0.91, 0.82), 0.25)
	var mouth_cav := _mat(Color(0.10, 0.02, 0.02), 0.95)
	var tin_metal := PropPBRMaterials.get_metal_mat(Color(0.46, 0.36, 0.26), 0.82, 0.68)
	var fire_glow := _mat(Color(1.0, 0.56, 0.18), 0.2, 0.0, Color(1.0, 0.48, 0.10), 2.4, 0.0, 0.5, 0.0, 0.85)

	# --- WIDE PLANTED VICTORIAN BOOTS (y = 0.0) & DARK TROUSERS ---
	for side in [-1.0, 1.0]:
		_add_bevel_box(anim_root, Vector3(0.14, 0.05, 0.30), boot_leather, Vector3(side * 0.26, 0.025, 0.05), Vector3(0, side * 14.0, 0), 0.014)
		_add_capsule(anim_root, 0.068, 0.22, boot_leather, Vector3(side * 0.26, 0.08, 0.05), Vector3(90.0, side * 14.0, 0.0), Vector3(1.0, 1.0, 0.80))
		_add_cyl(anim_root, 0.076, 0.068, 0.32, boot_leather, Vector3(side * 0.25, 0.22, 0.0), Vector3(0, 0, side * -8.0))
		_add_cyl(anim_root, 0.098, 0.078, 0.56, vest_dark, Vector3(side * 0.20, 0.62, 0.0), Vector3(0, 0, side * -12.0))

	# --- FLOWING DOUBLE-BREASTED VICTORIAN OVERCOAT WITH FLARED SPLIT SKIRTS ---
	# Left & right dramatic windswept flaring coat skirts!
	_add_bevel_box(anim_root, Vector3(0.32, 0.94, 0.34), coat_brown, Vector3(-0.24, 0.52, 0.0), Vector3(0, 10.0, -18.0), 0.042)
	_add_bevel_box(anim_root, Vector3(0.32, 0.94, 0.34), coat_brown, Vector3(0.24, 0.52, 0.0), Vector3(0, -10.0, 18.0), 0.042)
	# Extra billowing outer coat-skirt folds
	_add_bevel_box(anim_root, Vector3(0.24, 0.86, 0.22), coat_dark, Vector3(-0.42, 0.44, -0.06), Vector3(6.0, 18.0, -28.0), 0.036)
	_add_bevel_box(anim_root, Vector3(0.24, 0.86, 0.22), coat_dark, Vector3(0.40, 0.44, -0.06), Vector3(6.0, -18.0, 26.0), 0.036)
	# Back coat tail
	_add_bevel_box(anim_root, Vector3(0.56, 0.92, 0.16), coat_dark, Vector3(0.0, 0.52, -0.15), Vector3(8.0, 0.0, 0.0), 0.038)

	# Tailored double-breasted upper coat torso
	_add_cyl(anim_root, 0.23, 0.19, 0.62, coat_brown, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.82), 24)
	# Dark waistcoat V & Victorian cravat at chest/throat
	_add_bevel_box(anim_root, Vector3(0.14, 0.26, 0.06), vest_dark, Vector3(0.0, 1.44, 0.16), Vector3(-6.0, 0.0, 0.0), 0.012)
	_add_capsule(anim_root, 0.046, 0.12, cravat_cream, Vector3(0.0, 1.54, 0.15), Vector3.ZERO, Vector3(1.0, 1.0, 0.65))
	# Wide coat lapels & hip pocket flaps
	_add_bevel_box(anim_root, Vector3(0.11, 0.26, 0.045), coat_dark, Vector3(-0.11, 1.42, 0.17), Vector3(0, 12.0, -22.0), 0.010)
	_add_bevel_box(anim_root, Vector3(0.11, 0.26, 0.045), coat_dark, Vector3(0.11, 1.42, 0.17), Vector3(0, -12.0, 22.0), 0.010)
	_add_bevel_box(anim_root, Vector3(0.12, 0.055, 0.035), coat_dark, Vector3(-0.17, 0.96, 0.18), Vector3(0, 15.0, -8.0), 0.008)
	_add_bevel_box(anim_root, Vector3(0.12, 0.055, 0.035), coat_dark, Vector3(0.17, 0.96, 0.18), Vector3(0, -15.0, 8.0), 0.008)

	# 4 gleaming brass buttons down center placket!
	for bi in range(4):
		_add_sphere(anim_root, 0.016, brass_mat, Vector3(0.015, 1.32 - float(bi) * 0.105, 0.188), Vector3.ZERO, Vector3(1.0, 1.0, 0.55), 12, 8)

	# --- SWEEPING WIDE VICTORIAN SHOULDER CAPELET (Inverness Cape!) ---
	# Main shoulder mantle dome
	_add_cyl(anim_root, 0.22, 0.48, 0.34, coat_brown, Vector3(0.0, 1.44, -0.03), Vector3(6.0, 0.0, 0.0), Vector3(1.18, 1.0, 0.88), 26)
	# Dramatic billowing right-side capelet fan flaring out behind raised right arm (just like the photo!)
	_add_cyl(anim_root, 0.06, 0.44, 0.04, coat_dark, Vector3(-0.34, 1.24, -0.14), Vector3(84.0, 12.0, -18.0), Vector3(1.15, 1.0, 0.85), 22)
	# Left-side billowing capelet wing
	_add_cyl(anim_root, 0.06, 0.34, 0.04, coat_dark, Vector3(0.32, 1.28, -0.14), Vector3(82.0, -14.0, 16.0), Vector3(1.08, 1.0, 0.78), 20)

	# Neck
	_add_cyl(anim_root, 0.068, 0.080, 0.12, skin, Vector3(0.0, 1.62, 0.02))

	# --- HEAD (Shadowed manic laughing face + wild windswept hair + tall stovepipe TOP HAT!) ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.69, 0.02)
	head.rotation_degrees = Vector3(-12.0, 0.0, 0.0) # Head thrown slightly back in maniacal laughter!
	anim_root.add_child(head)

	# Sculpted face
	_add_sphere(head, 0.142, skin, Vector3(0.0, 0.13, 0.0), Vector3.ZERO, Vector3(0.92, 1.12, 0.96), 22, 14)
	# Deep shadowed eye hollows & squinting manic brows
	_add_sphere(head, 0.034, skin_shadow, Vector3(-0.048, 0.152, 0.118), Vector3.ZERO, Vector3(1.22, 0.72, 0.65))
	_add_sphere(head, 0.034, skin_shadow, Vector3(0.048, 0.152, 0.118), Vector3.ZERO, Vector3(1.22, 0.72, 0.65))
	_add_eye(head, Vector3(-0.048, 0.150, 0.128), 0.017, Color(0.28, 0.16, 0.08), Vector3.ZERO, 0.82)
	_add_eye(head, Vector3(0.048, 0.150, 0.128), 0.017, Color(0.28, 0.16, 0.08), Vector3.ZERO, 0.82)
	# Sharp prominent nose
	_add_bevel_box(head, Vector3(0.028, 0.056, 0.042), skin, Vector3(0.0, 0.118, 0.146), Vector3(-20.0, 0.0, 0.0), 0.009)
	# HUGE WIDE-OPEN MANIACAL LAUGHING MOUTH with upper & lower teeth!
	_add_sphere(head, 0.052, mouth_cav, Vector3(0.0, 0.052, 0.118), Vector3.ZERO, Vector3(1.08, 1.12, 0.65))
	_add_bevel_box(head, Vector3(0.072, 0.018, 0.020), teeth_mat, Vector3(0.0, 0.082, 0.136), Vector3.ZERO, 0.005)
	_add_bevel_box(head, Vector3(0.064, 0.015, 0.018), teeth_mat, Vector3(0.0, 0.024, 0.132), Vector3.ZERO, 0.004)
	# Laugh-line cheekbones
	_add_sphere(head, 0.032, skin, Vector3(-0.072, 0.105, 0.112), Vector3.ZERO, Vector3(1.0, 0.75, 0.8))
	_add_sphere(head, 0.032, skin, Vector3(0.072, 0.105, 0.112), Vector3.ZERO, Vector3(1.0, 0.75, 0.8))

	# WILD SHOULDER-LENGTH WINDSWEPT HAIR flaring from beneath hat!
	for side in [-1.0, 1.0]:
		_add_capsule(head, 0.036, 0.22, hair_wild, Vector3(side * 0.138, 0.075, -0.02), Vector3(14.0, 0.0, side * -22.0))
		_add_capsule(head, 0.032, 0.20, hair_wild, Vector3(side * 0.155, 0.042, -0.06), Vector3(22.0, 0.0, side * -34.0))
		_add_capsule(head, 0.028, 0.18, hair_wild, Vector3(side * 0.112, 0.038, -0.09), Vector3(26.0, 0.0, side * -14.0))
	_add_sphere(head, 0.145, hair_wild, Vector3(0.0, 0.10, -0.075), Vector3.ZERO, Vector3(1.12, 0.95, 0.75))

	# TALL VICTORIAN STOVEPIPE TOP HAT!
	# Wide curled hat brim
	_add_cyl(head, 0.235, 0.245, 0.024, hat_black, Vector3(0.0, 0.245, 0.0), Vector3(-4.0, 0.0, 0.0), Vector3(1.02, 1.0, 1.12), 28)
	_add_torus(head, 0.232, 0.012, hat_black, Vector3(0.0, 0.252, 0.0), Vector3(-4.0, 0.0, 0.0), Vector3(1.02, 1.0, 1.12), 28)
	# Tall bell-flared stovepipe crown (~0.34m tall!)
	_add_cyl(head, 0.168, 0.142, 0.34, hat_black, Vector3(0.0, 0.42, -0.01), Vector3(-4.0, 0.0, 0.0), Vector3(1.0, 1.0, 1.04), 28)
	# Satin ribbon band & small brass buckle
	_add_cyl(head, 0.149, 0.146, 0.058, hat_band, Vector3(0.0, 0.282, -0.003), Vector3(-4.0, 0.0, 0.0), Vector3(1.0, 1.0, 1.04), 24)
	_add_bevel_box(head, Vector3(0.042, 0.044, 0.018), brass_mat, Vector3(-0.085, 0.282, 0.132), Vector3(0, -32.0, 0), 0.005)

	# --- RIGHT ARM (Flung wide & high in triumphant theatrical gesture!) ---
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.28, 1.50, 0.0)
	anim_root.add_child(right_arm)

	_add_sphere(right_arm, 0.092, coat_brown, Vector3.ZERO)
	_add_cyl(right_arm, 0.078, 0.068, 0.36, coat_brown, Vector3(-0.18, 0.08, 0.04), Vector3(6.0, 0.0, 68.0))
	_add_cyl(right_arm, 0.068, 0.074, 0.34, coat_brown, Vector3(-0.48, 0.20, 0.08), Vector3(8.0, 0.0, 66.0))
	# Turned-back cuff & dramatic splayed gloved hand
	_add_cyl(right_arm, 0.076, 0.072, 0.06, coat_dark, Vector3(-0.62, 0.25, 0.10), Vector3(8.0, 0.0, 66.0))
	_add_bevel_box(right_arm, Vector3(0.115, 0.042, 0.105), leather_glove, Vector3(-0.72, 0.29, 0.11), Vector3(18.0, 0.0, 26.0), 0.014)
	_add_capsule(right_arm, 0.016, 0.072, leather_glove, Vector3(-0.70, 0.35, 0.13), Vector3(0, 0, -18.0)) # Raised thumb

	# --- LEFT ARM (Flung outward holding weathered tin kerosene/oil can!) ---
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.28, 1.50, 0.0)
	anim_root.add_child(left_arm)

	_add_sphere(left_arm, 0.092, coat_brown, Vector3.ZERO)
	_add_cyl(left_arm, 0.078, 0.068, 0.34, coat_brown, Vector3(0.16, -0.06, 0.04), Vector3(12.0, 0.0, -68.0))
	_add_cyl(left_arm, 0.068, 0.074, 0.30, coat_brown, Vector3(0.42, -0.04, 0.10), Vector3(14.0, 0.0, -96.0))
	_add_cyl(left_arm, 0.076, 0.072, 0.06, coat_dark, Vector3(0.54, -0.02, 0.12), Vector3(14.0, 0.0, -96.0))
	# Gloved left hand gripping the oil-can wire handle!
	_add_bevel_box(left_arm, Vector3(0.105, 0.055, 0.098), leather_glove, Vector3(0.64, 0.01, 0.13), Vector3(12.0, 0.0, -24.0), 0.016)
	_add_capsule(left_arm, 0.016, 0.070, leather_glove, Vector3(0.63, 0.07, 0.14), Vector3(0, 0, 14.0)) # Dramatic thumb up!

	# --- PROP NODE: WEATHERED TIN KEROSENE / OIL CAN WITH WARM FIRELIGHT GLOW ---
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.65, -0.02, 0.14)
	prop_node.rotation_degrees = Vector3(4.0, 0.0, 16.0)
	left_arm.add_child(prop_node)

	# Wire bail handle looped over gloved hand
	_add_torus(prop_node, 0.075, 0.008, tin_metal, Vector3(0.0, -0.05, 0.0), Vector3(90.0, 0.0, 0.0), Vector3(1.15, 1.0, 0.92), 20)
	# Sloped conical top shoulder & main tin canister cylinder
	_add_cyl(prop_node, 0.075, 0.155, 0.075, tin_metal, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, Vector3.ONE, 24)
	_add_cyl(prop_node, 0.155, 0.155, 0.34, tin_metal, Vector3(0.0, -0.345, 0.0), Vector3.ZERO, Vector3.ONE, 24)
	# Beaded reinforcement rims top & bottom
	_add_torus(prop_node, 0.156, 0.011, tin_metal, Vector3(0.0, -0.18, 0.0), Vector3.ZERO, Vector3.ONE, 24)
	_add_torus(prop_node, 0.156, 0.011, tin_metal, Vector3(0.0, -0.51, 0.0), Vector3.ZERO, Vector3.ONE, 24)
	# Side pouring grip handle & angled brass-capped spout
	_add_bevel_box(prop_node, Vector3(0.022, 0.12, 0.045), tin_metal, Vector3(0.168, -0.38, 0.0), Vector3.ZERO, 0.006)
	_add_cyl(prop_node, 0.016, 0.026, 0.11, brass_mat, Vector3(-0.085, -0.095, 0.055), Vector3(24.0, 0.0, 32.0))
	_add_cyl(prop_node, 0.022, 0.022, 0.026, brass_mat, Vector3(-0.115, -0.045, 0.075), Vector3(24.0, 0.0, 32.0))
	# Warm glowing amber ember/flame glint at the oil spout + warm OmniLight3D firelight!
	_add_sphere(prop_node, 0.024, fire_glow, Vector3(-0.125, -0.022, 0.082), Vector3.ZERO, Vector3(0.85, 1.35, 0.85), 12, 8)

	var fire_light := OmniLight3D.new()
	fire_light.light_color = Color(1.0, 0.54, 0.16)
	fire_light.light_energy = 1.65
	fire_light.omni_range = 3.4
	fire_light.position = Vector3(-0.10, -0.22, 0.24)
	prop_node.add_child(fire_light)

	return root


# ==============================================================================
# 8. BUFF SHIRTLESS SHREK (Holographic Sticker Towering Unit ~2.45m!)
# ==============================================================================

static func _build_buff_shrek() -> Node3D:
	var root := Node3D.new()
	root.name = "buff_shrek"

	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Iconic olive-green ogre skin with subtle holographic iridescent rim glow!
	var ogre_skin := _mat(Color(0.50, 0.61, 0.25), 0.54, 0.04, Color(0.14, 0.22, 0.20), 0.12, 0.85, 0.72, 0.18)
	var ogre_dark := _mat(Color(0.36, 0.45, 0.17), 0.68, 0.02, Color(0.08, 0.14, 0.12), 0.06, 0.55, 0.65)
	var ear_inner := _mat(Color(0.16, 0.20, 0.07), 0.90)
	var brow_mat := _mat(Color(0.18, 0.17, 0.09), 0.88)
	var smile_mat := _mat(Color(0.24, 0.28, 0.10), 0.72)
	var pants_burlap := PropPBRMaterials.get_siding_mat(Color(0.38, 0.28, 0.17), 1.18)
	var belt_leather := _mat(Color(0.20, 0.13, 0.07), 0.55)
	var buckle_brass := PropPBRMaterials.get_metal_mat(Color(0.82, 0.68, 0.34), 0.85, 0.48)
	var boot_leather := _mat(Color(0.19, 0.12, 0.07), 0.58)
	var boot_sole := _mat(Color(0.10, 0.07, 0.05), 0.85)
	# Subtle iridescent holographic sticker accent materials
	var holo_cyan := _mat(Color(0.58, 0.96, 1.0), 0.12, 0.35, Color(0.42, 0.88, 1.0), 1.65, 0.9, 0.8, 0.9, 0.42)
	var holo_pink := _mat(Color(1.0, 0.66, 0.94), 0.12, 0.35, Color(1.0, 0.55, 0.90), 1.55, 0.9, 0.8, 0.9, 0.38)

	# --- HEAVY LEATHER OGRE BOOTS (y = 0.0) ---
	for side in [-1.0, 1.0]:
		_add_bevel_box(anim_root, Vector3(0.22, 0.06, 0.38), boot_sole, Vector3(side * 0.24, 0.03, 0.05), Vector3(0, side * 10.0, 0), 0.018)
		_add_capsule(anim_root, 0.102, 0.28, boot_leather, Vector3(side * 0.24, 0.105, 0.05), Vector3(90.0, side * 10.0, 0.0), Vector3(1.05, 1.0, 0.82))
		_add_cyl(anim_root, 0.118, 0.104, 0.30, boot_leather, Vector3(side * 0.24, 0.24, 0.0))
		# Folded boot cuff
		_add_torus(anim_root, 0.116, 0.026, boot_leather, Vector3(side * 0.24, 0.37, 0.0), Vector3.ZERO, Vector3.ONE, 20)

	# --- MUSCULAR LEGS IN BROWN BURLAP OGRE TROUSERS ---
	for side in [-1.0, 1.0]:
		# Heavy calves & massive quads
		_add_cyl(anim_root, 0.145, 0.118, 0.38, pants_burlap, Vector3(side * 0.24, 0.54, 0.0))
		_add_cyl(anim_root, 0.185, 0.148, 0.46, pants_burlap, Vector3(side * 0.23, 0.92, 0.0), Vector3(0, 0, side * 3.0))
	# Pelvis & thick leather belt + brass buckle
	_add_sphere(anim_root, 0.34, pants_burlap, Vector3(0.0, 1.12, 0.0), Vector3.ZERO, Vector3(1.18, 0.72, 0.86), 24, 14)
	_add_cyl(anim_root, 0.355, 0.355, 0.085, belt_leather, Vector3(0.0, 1.22, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.82), 24)
	_add_bevel_box(anim_root, Vector3(0.115, 0.098, 0.045), buckle_brass, Vector3(0.0, 1.22, 0.29), Vector3.ZERO, 0.012)

	# --- MASSIVE SHIRTLESS BODYBUILDER TORSO (V-taper + huge pecs + thick traps + 6-pack & ogre gut!) ---
	# Core barrel torso
	_add_cyl(anim_root, 0.42, 0.32, 0.72, ogre_skin, Vector3(0.0, 1.58, 0.0), Vector3.ZERO, Vector3(1.16, 1.0, 0.76), 26)
	# Flaring lats (left & right back/side slabs)
	_add_sphere(anim_root, 0.25, ogre_skin, Vector3(-0.34, 1.66, -0.05), Vector3(0, 0, 16.0), Vector3(0.88, 1.25, 0.82), 18, 12)
	_add_sphere(anim_root, 0.25, ogre_skin, Vector3(0.34, 1.66, -0.05), Vector3(0, 0, -16.0), Vector3(0.88, 1.25, 0.82), 18, 12)
	# HUGE ROUNDED PECTORAL MUSCLES (with sternum cleft & subtle nipples!)
	for side in [-1.0, 1.0]:
		_add_sphere(anim_root, 0.225, ogre_skin, Vector3(side * 0.215, 1.72, 0.19), Vector3(0, side * -12.0, 0), Vector3(1.08, 0.82, 0.78), 22, 14)
		_add_sphere(anim_root, 0.016, ogre_dark, Vector3(side * 0.275, 1.665, 0.345), Vector3.ZERO, Vector3(1.0, 1.0, 0.55), 10, 8)
	# MASSIVE SLOPING TRAPEZIUS MUSCLES from neck to shoulders!
	_add_capsule(anim_root, 0.145, 0.42, ogre_skin, Vector3(-0.22, 1.94, -0.01), Vector3(0.0, 0.0, 60.0), Vector3(1.0, 1.0, 0.85))
	_add_capsule(anim_root, 0.145, 0.42, ogre_skin, Vector3(0.22, 1.94, -0.01), Vector3(0.0, 0.0, -60.0), Vector3(1.0, 1.0, 0.85))
	# RIPPLED 6-PACK ABS + SLIGHT OGRE BELLY & BELLY BUTTON!
	for row in range(3):
		var ay := 1.52 - float(row) * 0.095
		var az := 0.255 + float(row) * 0.014
		_add_sphere(anim_root, 0.072, ogre_skin, Vector3(-0.088, ay, az), Vector3.ZERO, Vector3(1.12, 0.72, 0.58), 14, 10)
		_add_sphere(anim_root, 0.072, ogre_skin, Vector3(0.088, ay, az), Vector3.ZERO, Vector3(1.12, 0.72, 0.58), 14, 10)
	# Slight rounded lower ogre gut & belly button
	_add_sphere(anim_root, 0.24, ogre_skin, Vector3(0.0, 1.32, 0.13), Vector3.ZERO, Vector3(1.18, 0.68, 0.86), 20, 12)
	_add_sphere(anim_root, 0.016, ogre_dark, Vector3(0.0, 1.30, 0.33), Vector3.ZERO, Vector3(1.0, 0.85, 0.45), 10, 8)
	# Subtle olive chest-hair / freckle stipple cluster (matching the sticker!)
	for si in range(5):
		var sx := (float(si) - 2.0) * 0.11
		_add_sphere(anim_root, 0.048, ogre_dark, Vector3(sx, 1.80 + (0.03 if si % 2 == 0 else -0.02), 0.26), Vector3.ZERO, Vector3(1.2, 0.65, 0.25), 10, 6)

	# Thick bull neck
	_add_cyl(anim_root, 0.138, 0.165, 0.16, ogre_skin, Vector3(0.0, 1.98, 0.02))

	# --- ICONIC SHREK HEAD (~2.45m top of bald dome!) ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 2.05, 0.04)
	anim_root.add_child(head)

	# Rounded bald green ogre dome + broad lower cheeks & strong chin
	_add_sphere(head, 0.205, ogre_skin, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, Vector3(0.96, 1.12, 0.98), 26, 18)
	_add_sphere(head, 0.178, ogre_skin, Vector3(0.0, 0.10, 0.025), Vector3.ZERO, Vector3(1.12, 0.82, 0.96), 22, 14)
	_add_sphere(head, 0.115, ogre_skin, Vector3(0.0, 0.035, 0.055), Vector3.ZERO, Vector3(1.10, 0.68, 0.88), 18, 12)

	# TWIN FLARING TRUMPET-SHAPED OGRE EARS ON ANGLED STALKS!
	for side in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(side * 0.185, 0.245, -0.01)
		ear.rotation_degrees = Vector3(0.0, side * -10.0, side * -54.0)
		head.add_child(ear)
		# Angled ear stalk
		_add_cyl(ear, 0.028, 0.020, 0.115, ogre_skin, Vector3(0.0, 0.055, 0.0), Vector3.ZERO, Vector3.ONE, 14)
		# Flared trumpet bell cup
		_add_cyl(ear, 0.056, 0.028, 0.068, ogre_skin, Vector3(0.0, 0.125, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.82), 18)
		_add_torus(ear, 0.050, 0.014, ogre_skin, Vector3(0.0, 0.156, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.82), 18)
		# Dark inner ear cavity
		_add_sphere(ear, 0.036, ear_inner, Vector3(0.0, 0.154, 0.008), Vector3.ZERO, Vector3(0.95, 0.45, 0.78), 12, 8)

	# Warm expressive brown eyes + friendly thick arched eyebrows
	_add_eye(head, Vector3(-0.066, 0.205, 0.168), 0.028, Color(0.28, 0.16, 0.08), Vector3(0.0, 0.002, 0.0), 0.92)
	_add_eye(head, Vector3(0.066, 0.205, 0.168), 0.028, Color(0.28, 0.16, 0.08), Vector3(0.0, 0.002, 0.0), 0.92)
	_add_capsule(head, 0.015, 0.088, brow_mat, Vector3(-0.072, 0.258, 0.175), Vector3(0, 0, 74.0), Vector3(1.0, 1.0, 0.65))
	_add_capsule(head, 0.015, 0.088, brow_mat, Vector3(0.072, 0.258, 0.175), Vector3(0, 0, -74.0), Vector3(1.0, 1.0, 0.65))

	# Broad rounded ogre nose with flared nostrils
	_add_sphere(head, 0.048, ogre_skin, Vector3(0.0, 0.152, 0.198), Vector3.ZERO, Vector3(1.28, 0.82, 0.92), 18, 12)
	_add_sphere(head, 0.026, ogre_skin, Vector3(-0.042, 0.142, 0.186), Vector3.ZERO, Vector3(1.0, 0.85, 0.85))
	_add_sphere(head, 0.026, ogre_skin, Vector3(0.042, 0.142, 0.186), Vector3.ZERO, Vector3(1.0, 0.85, 0.85))
	_add_sphere(head, 0.011, ear_inner, Vector3(-0.032, 0.130, 0.206), Vector3.ZERO, Vector3(1.0, 0.65, 0.65))
	_add_sphere(head, 0.011, ear_inner, Vector3(0.032, 0.130, 0.206), Vector3.ZERO, Vector3(1.0, 0.65, 0.65))

	# SERENE CONFIDENT CLOSED-MOUTH SHREK SMILE! (Front arc curves upward at cheek corners; back arc sits inside head)
	_add_torus(head, 0.104, 0.0075, smile_mat, Vector3(0.0, 0.092, 0.102), Vector3(18.0, 0.0, 0.0), Vector3(1.06, 1.0, 0.96), 24)
	# Subtle cheek-dimple smile corners
	_add_sphere(head, 0.026, ogre_skin, Vector3(-0.106, 0.094, 0.148), Vector3.ZERO, Vector3(1.0, 0.78, 0.75))
	_add_sphere(head, 0.026, ogre_skin, Vector3(0.106, 0.094, 0.148), Vector3.ZERO, Vector3(1.0, 0.78, 0.75))

	# --- MASSIVE MUSCULAR ARMS (Bulging deltoids, biceps, thick forearms, meaty ogre hands!) ---
	# LeftArm
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(-0.52, 1.82, 0.0)
	anim_root.add_child(left_arm)
	_build_shrek_arm(left_arm, -1.0, ogre_skin)

	# RightArm
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(0.52, 1.82, 0.0)
	anim_root.add_child(right_arm)
	_build_shrek_arm(right_arm, 1.0, ogre_skin)

	# --- PROP NODE: HOLOGRAPHIC STICKER IRIDESCENT AURA RINGS (behind shoulders) ---
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.0, 1.82, -0.26)
	anim_root.add_child(prop_node)

	_add_torus(prop_node, 0.72, 0.018, holo_cyan, Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3(1.08, 1.0, 1.04), 32)
	_add_torus(prop_node, 0.64, 0.014, holo_pink, Vector3(0.0, 0.02, -0.02), Vector3(90.0, 0.0, 12.0), Vector3(1.04, 1.0, 1.08), 32)

	return root


static func _build_shrek_arm(arm_root: Node3D, side: float, ogre_skin: Material) -> void:
	# Massive bulging deltoid cap
	_add_sphere(arm_root, 0.175, ogre_skin, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(1.02, 1.08, 0.98), 20, 14)
	# Huge bicep + tricep upper arm
	_add_cyl(arm_root, 0.145, 0.125, 0.36, ogre_skin, Vector3(side * 0.08, -0.22, 0.02), Vector3(8.0, 0.0, side * 16.0))
	_add_sphere(arm_root, 0.135, ogre_skin, Vector3(side * 0.09, -0.22, 0.07), Vector3.ZERO, Vector3(0.92, 1.18, 0.95), 16, 12) # Bicep peak!
	# Elbow & thick vascular forearm angled forward in confident stance
	_add_sphere(arm_root, 0.108, ogre_skin, Vector3(side * 0.14, -0.40, 0.05))
	_add_cyl(arm_root, 0.118, 0.088, 0.36, ogre_skin, Vector3(side * 0.14, -0.56, 0.14), Vector3(28.0, 0.0, side * -6.0))
	# Broad meaty ogre fist/hand
	_add_bevel_box(arm_root, Vector3(0.145, 0.138, 0.155), ogre_skin, Vector3(side * 0.12, -0.74, 0.23), Vector3(12.0, 0.0, 0.0), 0.036)
	_add_capsule(arm_root, 0.030, 0.095, ogre_skin, Vector3(side * 0.05, -0.72, 0.28), Vector3(45.0, 0.0, side * -28.0))
