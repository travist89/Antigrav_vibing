extends RefCounted

## High-Poly Sculpted 3D Character Models for Meme NPCs #9–#12 (Godot 4.6.1).
## Characters:
##   9. "ram_ranch_cowboys" — 3-Cowboy Formation + Whirling Golden Lasso
##  10. "rubber_johnny"     — Custom Wheelchair Rubber Johnny (1:1 form match)
##  11. "mustard_dog_sage"  — Chibi Golden-Kimono Sage + Giant Mustard Hotdog
##  12. "jabba_trump_vance" — Colossal Jabba-Trump Overlord + Chained Mini Sidekick
##
## Every model sits cleanly grounded at local y = 0.0, faces +Z, and exposes
## named child nodes ("AnimRoot", "Head", "LeftArm", "RightArm", "PropNode",
## and "Wheels" for wheeled characters) for MemeNpcKit animation.

const HighPolyMeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PropPBRMaterials = preload("res://scenes/levels/prop_pbr_materials.gd")


static func build_model(npc_id: String) -> Node3D:
	match npc_id:
		"ram_ranch_cowboys":
			return _build_ram_ranch_cowboys()
		"rubber_johnny":
			return _build_rubber_johnny()
		"mustard_dog_sage":
			return _build_mustard_dog_sage()
		"jabba_trump_vance":
			return _build_jabba_trump_vance()
		_:
			push_warning("MemeNpcModelsC: unknown npc_id '%s'" % npc_id)
			return Node3D.new()


# ==============================================================================
# SHARED SCULPTING & MATERIAL HELPERS
# ==============================================================================

static func _mat(
	col: Color,
	roughness: float = 0.55,
	metallic: float = 0.0,
	emission: Color = Color(0, 0, 0, 0),
	emission_energy: float = 0.0,
	clearcoat: float = 0.0
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = clampf(roughness, 0.05, 1.0)
	m.metallic = clampf(metallic, 0.0, 1.0)
	if emission_energy > 0.01:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	if clearcoat > 0.01:
		m.clearcoat_enabled = true
		m.clearcoat = clampf(clearcoat, 0.0, 1.0)
		m.clearcoat_roughness = 0.22
	return m


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_v: Vector3 = Vector3.ONE,
	node_name: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale_v
	parent.add_child(mi)
	return mi


static func _add_sphere(
	parent: Node3D,
	pos: Vector3,
	scale_v: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 20,
	rings: int = 12
) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = segs
	sm.rings = rings
	return _add_mesh(parent, sm, pos, mat, rot_deg, scale_v)


static func _add_capsule(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	height: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_v: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = maxf(height, radius * 2.02)
	cm.radial_segments = 16
	cm.rings = 6
	return _add_mesh(parent, cm, pos, mat, rot_deg, scale_v)


static func _add_cyl(
	parent: Node3D,
	pos: Vector3,
	top_r: float,
	bot_r: float,
	height: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_v: Vector3 = Vector3.ONE,
	segs: int = 18
) -> MeshInstance3D:
	var cy := CylinderMesh.new()
	cy.top_radius = top_r
	cy.bottom_radius = bot_r
	cy.height = height
	cy.radial_segments = segs
	return _add_mesh(parent, cy, pos, mat, rot_deg, scale_v)


static func _add_box(
	parent: Node3D,
	pos: Vector3,
	size: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	bevel: float = 0.03
) -> MeshInstance3D:
	var mesh := HighPolyMeshKit.make_beveled_box(size, bevel)
	return _add_mesh(parent, mesh, pos, mat, rot_deg)


static func _add_torus(
	parent: Node3D,
	pos: Vector3,
	major_r: float,
	minor_r: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_v: Vector3 = Vector3.ONE,
	rings: int = 24,
	ring_segs: int = 12
) -> MeshInstance3D:
	var tm := HighPolyMeshKit.make_torus(major_r, minor_r, rings, ring_segs)
	return _add_mesh(parent, tm, pos, mat, rot_deg, scale_v)


## Connects two 3D points with a smoothly oriented tapered cylinder limb/bar.
static func _add_tube(
	parent: Node3D,
	p0: Vector3,
	p1: Vector3,
	r0: float,
	r1: float,
	mat: Material,
	segs: int = 12
) -> MeshInstance3D:
	var delta := p1 - p0
	var length := delta.length()
	if length < 0.001:
		return null
	var cy := CylinderMesh.new()
	cy.bottom_radius = r0
	cy.top_radius = r1
	cy.height = length
	cy.radial_segments = segs
	var mi := MeshInstance3D.new()
	mi.mesh = cy
	mi.material_override = mat
	var dir := delta / length
	var up := Vector3.UP
	var xform := Transform3D.IDENTITY
	if absf(dir.dot(up)) > 0.999:
		if dir.y < 0.0:
			xform.basis = Basis(Vector3.RIGHT, PI)
	else:
		var axis := up.cross(dir).normalized()
		var angle := acos(clampf(up.dot(dir), -1.0, 1.0))
		xform.basis = Basis(axis, angle)
	xform.origin = (p0 + p1) * 0.5
	mi.transform = xform
	parent.add_child(mi)
	return mi


## Curved Western Stetson cowboy hat with upturned side brims, pinched crown & leather band.
static func _add_stetson_hat(
	parent: Node3D,
	pos: Vector3,
	hat_mat: Material,
	band_mat: Material,
	scale_f: float = 1.0,
	rot_deg: Vector3 = Vector3.ZERO
) -> Node3D:
	var hat := Node3D.new()
	hat.position = pos
	hat.rotation_degrees = rot_deg
	hat.scale = Vector3.ONE * scale_f
	parent.add_child(hat)

	# Center flat-curved brim base
	_add_cyl(hat, Vector3(0.0, 0.0, 0.0), 0.29, 0.30, 0.028, hat_mat, Vector3.ZERO, Vector3(1.12, 1.0, 1.28), 24)
	# Sweeping upturned left & right brim wings (iconic Western curl!)
	_add_sphere(hat, Vector3(-0.27, 0.065, 0.01), Vector3(0.24, 0.055, 0.62), hat_mat, Vector3(0.0, 0.0, -34.0))
	_add_sphere(hat, Vector3(0.27, 0.065, 0.01), Vector3(0.24, 0.055, 0.62), hat_mat, Vector3(0.0, 0.0, 34.0))
	# Slight downward front & back brim dip
	_add_sphere(hat, Vector3(0.0, -0.012, 0.33), Vector3(0.36, 0.042, 0.22), hat_mat, Vector3(14.0, 0.0, 0.0))
	_add_sphere(hat, Vector3(0.0, -0.008, -0.32), Vector3(0.35, 0.042, 0.20), hat_mat, Vector3(-10.0, 0.0, 0.0))
	# Sculpted pinched crown (two side ridges forming a cattleman's center crease)
	_add_cyl(hat, Vector3(0.0, 0.13, 0.0), 0.155, 0.188, 0.25, hat_mat, Vector3.ZERO, Vector3(0.95, 1.0, 1.14), 20)
	_add_sphere(hat, Vector3(-0.055, 0.245, -0.01), Vector3(0.14, 0.11, 0.30), hat_mat, Vector3(0.0, 0.0, 10.0))
	_add_sphere(hat, Vector3(0.055, 0.245, -0.01), Vector3(0.14, 0.11, 0.30), hat_mat, Vector3(0.0, 0.0, -10.0))
	# Leather hatband + tiny brass side buckle
	_add_torus(hat, Vector3(0.0, 0.045, 0.0), 0.184, 0.022, band_mat, Vector3.ZERO, Vector3(0.96, 1.15, 1.14), 22, 10)
	return hat


# ==============================================================================
# 9. RAM RANCH COWBOYS — 3-Cowboy Formation + Glowing Golden Lasso (~2.45m tall)
# ==============================================================================

static func _build_ram_ranch_cowboys() -> Node3D:
	var root := Node3D.new()
	root.name = "RamRanchCowboys"
	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Shared materials
	var bronze_skin := _mat(Color(0.42, 0.20, 0.12), 0.26, 0.06, Color(0, 0, 0, 0), 0.0, 0.38)
	var bronze_deep := _mat(Color(0.33, 0.15, 0.09), 0.32, 0.04, Color(0, 0, 0, 0), 0.0, 0.25)
	var tan_skin_l := _mat(Color(0.68, 0.44, 0.33), 0.36, 0.03, Color(0, 0, 0, 0), 0.0, 0.20)
	var tan_skin_r := _mat(Color(0.64, 0.41, 0.29), 0.38, 0.03, Color(0, 0, 0, 0), 0.0, 0.18)
	var denim_mat := _mat(Color(0.24, 0.40, 0.57), 0.78, 0.02)
	var pants_dark := _mat(Color(0.24, 0.23, 0.18), 0.80, 0.02)
	var teal_tank := _mat(Color(0.27, 0.55, 0.50), 0.72, 0.02)
	var leather_mat := PropPBRMaterials.get_bark_mat(Color(0.38, 0.21, 0.11), 0.75)
	var boot_mat := _mat(Color(0.22, 0.12, 0.07), 0.45, 0.06)
	var hat_brown := _mat(Color(0.48, 0.28, 0.15), 0.68, 0.02)
	var hat_warm := _mat(Color(0.56, 0.35, 0.20), 0.66, 0.02)
	var hat_grey := _mat(Color(0.75, 0.72, 0.67), 0.65, 0.02)
	var hat_band := _mat(Color(0.14, 0.08, 0.05), 0.48, 0.05)
	var hair_black := _mat(Color(0.08, 0.06, 0.06), 0.55, 0.04)
	var chest_hair := _mat(Color(0.16, 0.10, 0.07), 0.85, 0.0)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.98, 0.80, 0.26), 0.92, 0.28)
	var steel_mat := PropPBRMaterials.get_metal_mat(Color(0.70, 0.74, 0.80), 0.86, 0.35)
	var eye_white := _mat(Color(0.97, 0.96, 0.94), 0.20, 0.0)
	var pupil_mat := _mat(Color(0.05, 0.04, 0.04), 0.15, 0.0)
	var lasso_mat := _mat(Color(0.98, 0.84, 0.30), 0.30, 0.35, Color(1.0, 0.82, 0.22), 0.85)

	# ------------------------------------------------------------------
	# CENTER HERO COWBOY (x = 0.0, z = 0.0, ~2.40m tall)
	# ------------------------------------------------------------------
	var hero := Node3D.new()
	hero.name = "HeroCowboy"
	anim_root.add_child(hero)

	# Cowboy boots grounded cleanly at y = 0.0
	for sx: float in [-1.0, 1.0]:
		var bx: float = sx * 0.20
		_add_box(hero, Vector3(bx, 0.055, 0.06), Vector3(0.17, 0.11, 0.31), boot_mat, Vector3.ZERO, 0.03)
		_add_cyl(hero, Vector3(bx, 0.20, -0.01), 0.085, 0.095, 0.26, boot_mat)
		# Denim calves & muscular thighs
		_add_capsule(hero, Vector3(bx, 0.44, 0.0), 0.105, 0.38, denim_mat)
		_add_capsule(hero, Vector3(bx * 0.96, 0.77, 0.01), 0.135, 0.42, denim_mat, Vector3(0.0, 0.0, sx * -3.0))

	# Denim pelvis / hips
	_add_sphere(hero, Vector3(0.0, 0.96, 0.0), Vector3(0.50, 0.28, 0.32), denim_mat)
	# Wide leather belt + GIANT ornate gleaming gold belt buckle + right-hip holster
	_add_cyl(hero, Vector3(0.0, 1.05, 0.0), 0.255, 0.265, 0.11, leather_mat, Vector3.ZERO, Vector3(1.02, 1.0, 0.70), 24)
	_add_sphere(hero, Vector3(0.0, 1.055, 0.19), Vector3(0.24, 0.17, 0.055), gold_mat)
	_add_torus(hero, Vector3(0.0, 1.055, 0.205), 0.085, 0.018, gold_mat, Vector3(90.0, 0.0, 0.0), Vector3(1.25, 0.95, 1.0), 20, 8)
	_add_sphere(hero, Vector3(0.0, 1.055, 0.215), Vector3(0.07, 0.07, 0.035), gold_mat)
	# Leather holster & revolver grip on character's right hip (-X)
	_add_box(hero, Vector3(-0.29, 0.96, 0.06), Vector3(0.09, 0.24, 0.13), leather_mat, Vector3(10.0, 0.0, 12.0), 0.025)
	_add_capsule(hero, Vector3(-0.31, 1.10, 0.08), 0.026, 0.12, boot_mat, Vector3(-28.0, 0.0, 18.0))
	_add_cyl(hero, Vector3(-0.29, 1.08, 0.11), 0.016, 0.016, 0.09, steel_mat, Vector3(12.0, 0.0, 8.0))

	# V-taper hyper-muscular glossy bronze torso
	_add_cyl(hero, Vector3(0.0, 1.38, -0.02), 0.36, 0.22, 0.62, bronze_skin, Vector3.ZERO, Vector3(1.08, 1.0, 0.66), 22)
	# Massive sculpted pecs (left & right hemispheres with dramatic cleavage cleft)
	_add_sphere(hero, Vector3(-0.19, 1.56, 0.16), Vector3(0.39, 0.29, 0.28), bronze_skin, Vector3(8.0, -10.0, 6.0))
	_add_sphere(hero, Vector3(0.19, 1.56, 0.16), Vector3(0.39, 0.29, 0.28), bronze_skin, Vector3(8.0, 10.0, -6.0))
	# Sculpted 6-pack abs (3 rows x 2 columns) + serratus obliques
	for row in range(3):
		var ay := 1.37 - float(row) * 0.105
		var aw := 0.145 - float(row) * 0.010
		for sx in [-1.0, 1.0]:
			_add_sphere(hero, Vector3(sx * 0.085, ay, 0.165 - float(row) * 0.008), Vector3(aw, 0.095, 0.095), bronze_skin)
	for sx in [-1.0, 1.0]:
		_add_sphere(hero, Vector3(sx * 0.21, 1.24, 0.08), Vector3(0.13, 0.24, 0.16), bronze_deep, Vector3(0.0, 0.0, sx * -12.0))
		# Massive flaring lats + bulging traps
		_add_sphere(hero, Vector3(sx * 0.29, 1.48, -0.04), Vector3(0.24, 0.34, 0.22), bronze_deep, Vector3(0.0, 0.0, sx * -20.0))
		_add_sphere(hero, Vector3(sx * 0.17, 1.72, -0.02), Vector3(0.28, 0.18, 0.24), bronze_skin, Vector3(0.0, 0.0, sx * 24.0))

	# Thick muscular neck
	_add_cyl(hero, Vector3(0.0, 1.80, 0.0), 0.105, 0.135, 0.22, bronze_skin)

	# Hero Left & Right Arms (named for MemeNpcKit animation!)
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.45, 1.63, 0.0)
	anim_root.add_child(left_arm)
	_add_sphere(left_arm, Vector3(0.02, 0.02, 0.0), Vector3(0.28, 0.26, 0.26), bronze_skin)  # Cannonball delt
	_add_capsule(left_arm, Vector3(0.09, -0.19, 0.03), 0.115, 0.34, bronze_skin, Vector3(8.0, 0.0, -14.0))  # Huge bicep
	_add_capsule(left_arm, Vector3(0.11, -0.45, 0.11), 0.092, 0.32, bronze_skin, Vector3(-22.0, 0.0, 8.0))  # Forearm
	_add_sphere(left_arm, Vector3(0.08, -0.62, 0.18), Vector3(0.13, 0.13, 0.13), bronze_deep)  # Clenched fist

	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.45, 1.63, 0.0)
	anim_root.add_child(right_arm)
	_add_sphere(right_arm, Vector3(-0.02, 0.02, 0.0), Vector3(0.28, 0.26, 0.26), bronze_skin)  # Cannonball delt
	_add_capsule(right_arm, Vector3(-0.10, -0.17, 0.06), 0.115, 0.34, bronze_skin, Vector3(-16.0, 0.0, 18.0))
	_add_capsule(right_arm, Vector3(-0.14, -0.34, 0.22), 0.092, 0.32, bronze_skin, Vector3(-56.0, 0.0, -6.0))
	_add_sphere(right_arm, Vector3(-0.15, -0.42, 0.36), Vector3(0.13, 0.13, 0.13), bronze_deep)

	# Hero Head ("Head")
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.98, 0.02)
	anim_root.add_child(head)
	_add_sphere(head, Vector3(0.0, 0.02, 0.0), Vector3(0.28, 0.34, 0.30), bronze_skin)
	_add_box(head, Vector3(0.0, -0.07, 0.05), Vector3(0.21, 0.16, 0.22), bronze_skin, Vector3.ZERO, 0.055)  # Chiseled jaw
	_add_sphere(head, Vector3(0.0, -0.13, 0.11), Vector3(0.13, 0.08, 0.12), bronze_deep)  # Strong cleft chin
	# Ears
	_add_sphere(head, Vector3(-0.145, 0.01, -0.01), Vector3(0.05, 0.09, 0.06), bronze_skin)
	_add_sphere(head, Vector3(0.145, 0.01, -0.01), Vector3(0.05, 0.09, 0.06), bronze_skin)
	# Intense furrowed eyebrows, eyes, nose, neat mustache & full lips
	for sx in [-1.0, 1.0]:
		_add_box(head, Vector3(sx * 0.058, 0.068, 0.142), Vector3(0.088, 0.024, 0.032), hair_black, Vector3(0.0, 0.0, sx * -16.0), 0.008)
		_add_sphere(head, Vector3(sx * 0.056, 0.036, 0.136), Vector3(0.056, 0.034, 0.032), eye_white)
		_add_sphere(head, Vector3(sx * 0.056, 0.036, 0.150), Vector3(0.024, 0.024, 0.016), pupil_mat)
	_add_box(head, Vector3(0.0, -0.005, 0.155), Vector3(0.044, 0.075, 0.055), bronze_skin, Vector3(-8.0, 0.0, 0.0), 0.016)
	# Mustache
	_add_box(head, Vector3(-0.030, -0.052, 0.158), Vector3(0.064, 0.022, 0.024), hair_black, Vector3(0.0, 0.0, 10.0), 0.007)
	_add_box(head, Vector3(0.030, -0.052, 0.158), Vector3(0.064, 0.022, 0.024), hair_black, Vector3(0.0, 0.0, -10.0), 0.007)
	# Full lips
	_add_sphere(head, Vector3(0.0, -0.080, 0.152), Vector3(0.095, 0.036, 0.038), bronze_deep)
	# Short hairline + Hero Brown Stetson Hat
	_add_sphere(head, Vector3(0.0, 0.11, -0.01), Vector3(0.275, 0.15, 0.29), hair_black)
	_add_stetson_hat(head, Vector3(0.0, 0.145, 0.0), hat_brown, hat_band, 1.08, Vector3(-3.0, 0.0, 0.0))

	# Glowing Golden Lasso ("PropNode") held ready to whirl by right hand!
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(-0.62, 1.32, 0.42)
	anim_root.add_child(prop_node)
	_add_torus(prop_node, Vector3(0.0, 0.24, 0.16), 0.34, 0.024, lasso_mat, Vector3(28.0, 12.0, -16.0), Vector3(1.15, 1.0, 0.85), 28, 10)
	_add_torus(prop_node, Vector3(0.0, 0.24, 0.16), 0.30, 0.014, gold_mat, Vector3(28.0, 12.0, -16.0), Vector3(1.15, 1.0, 0.85), 24, 8)
	_add_tube(prop_node, Vector3(0.02, -0.10, -0.04), Vector3(-0.08, 0.16, 0.08), 0.022, 0.018, lasso_mat)
	_add_torus(prop_node, Vector3(0.02, -0.12, -0.05), 0.09, 0.020, lasso_mat, Vector3(72.0, 0.0, 18.0), Vector3.ONE, 18, 8)

	# ------------------------------------------------------------------
	# LEFT FLANKING COWBOY (x = -0.95, z = -0.35, teal ribbed tank top, brown Stetson)
	# ------------------------------------------------------------------
	var left_cb := Node3D.new()
	left_cb.name = "LeftFlankCowboy"
	left_cb.position = Vector3(-0.95, 0.0, -0.35)
	left_cb.rotation_degrees = Vector3(0.0, 14.0, 0.0)
	anim_root.add_child(left_cb)

	for sx in [-1.0, 1.0]:
		_add_box(left_cb, Vector3(sx * 0.18, 0.05, 0.05), Vector3(0.15, 0.10, 0.28), boot_mat, Vector3.ZERO, 0.025)
		_add_capsule(left_cb, Vector3(sx * 0.18, 0.48, 0.0), 0.105, 0.78, pants_dark)
	_add_sphere(left_cb, Vector3(0.0, 0.90, 0.0), Vector3(0.45, 0.25, 0.28), pants_dark)
	_add_cyl(left_cb, Vector3(0.0, 0.98, 0.0), 0.22, 0.23, 0.09, leather_mat, Vector3.ZERO, Vector3(1.0, 1.0, 0.72), 18)
	# Teal ribbed tank top torso + shoulder straps
	_add_cyl(left_cb, Vector3(0.0, 1.32, 0.0), 0.30, 0.21, 0.60, teal_tank, Vector3.ZERO, Vector3(1.05, 1.0, 0.66), 20)
	_add_sphere(left_cb, Vector3(0.0, 1.46, 0.08), Vector3(0.50, 0.26, 0.24), teal_tank)
	for sx in [-1.0, 1.0]:
		_add_capsule(left_cb, Vector3(sx * 0.18, 1.60, 0.03), 0.045, 0.20, teal_tank, Vector3(0.0, 0.0, sx * 12.0))
		# Muscular tan arms
		_add_sphere(left_cb, Vector3(sx * 0.38, 1.54, 0.0), Vector3(0.22, 0.22, 0.22), tan_skin_l)
		_add_capsule(left_cb, Vector3(sx * 0.43, 1.24, 0.03), 0.088, 0.56, tan_skin_l, Vector3(-6.0, 0.0, sx * -6.0))
	# Neck + chiseled smirking head + brown Stetson
	_add_cyl(left_cb, Vector3(0.0, 1.69, 0.0), 0.095, 0.125, 0.20, tan_skin_l)
	_add_sphere(left_cb, Vector3(0.0, 1.87, 0.02), Vector3(0.26, 0.32, 0.28), tan_skin_l)
	_add_box(left_cb, Vector3(0.0, 1.79, 0.07), Vector3(0.19, 0.14, 0.20), tan_skin_l, Vector3.ZERO, 0.05)
	for sx in [-1.0, 1.0]:
		_add_box(left_cb, Vector3(sx * 0.052, 1.91, 0.148), Vector3(0.075, 0.022, 0.028), hair_black, Vector3(0.0, 0.0, sx * -10.0), 0.006)
		_add_sphere(left_cb, Vector3(sx * 0.052, 1.88, 0.140), Vector3(0.048, 0.028, 0.026), eye_white)
		_add_sphere(left_cb, Vector3(sx * 0.052, 1.88, 0.152), Vector3(0.020, 0.020, 0.014), pupil_mat)
	_add_box(left_cb, Vector3(0.012, 1.795, 0.158), Vector3(0.075, 0.018, 0.020), bronze_deep, Vector3(0.0, 0.0, 8.0), 0.005)  # Smirk
	_add_sphere(left_cb, Vector3(0.0, 1.94, -0.02), Vector3(0.26, 0.14, 0.27), hair_black)
	_add_stetson_hat(left_cb, Vector3(0.0, 1.99, 0.01), hat_warm, hat_band, 1.02, Vector3(-4.0, 6.0, -8.0))

	# ------------------------------------------------------------------
	# RIGHT FLANKING COWBOY (x = +0.95, z = -0.35, broad hairy chest, thick beard, light-grey Stetson)
	# ------------------------------------------------------------------
	var right_cb := Node3D.new()
	right_cb.name = "RightFlankCowboy"
	right_cb.position = Vector3(0.95, 0.0, -0.35)
	right_cb.rotation_degrees = Vector3(0.0, -14.0, 0.0)
	anim_root.add_child(right_cb)

	for sx in [-1.0, 1.0]:
		_add_box(right_cb, Vector3(sx * 0.19, 0.05, 0.05), Vector3(0.16, 0.10, 0.29), boot_mat, Vector3.ZERO, 0.025)
		_add_capsule(right_cb, Vector3(sx * 0.19, 0.49, 0.0), 0.115, 0.80, pants_dark)
	_add_sphere(right_cb, Vector3(0.0, 0.92, 0.0), Vector3(0.48, 0.26, 0.30), pants_dark)
	_add_cyl(right_cb, Vector3(0.0, 1.00, 0.0), 0.24, 0.25, 0.09, leather_mat, Vector3.ZERO, Vector3(1.02, 1.0, 0.74), 18)
	# Broad muscular tan torso + hairy chest patches
	_add_cyl(right_cb, Vector3(0.0, 1.35, 0.0), 0.35, 0.24, 0.62, tan_skin_r, Vector3.ZERO, Vector3(1.08, 1.0, 0.70), 20)
	for sx in [-1.0, 1.0]:
		_add_sphere(right_cb, Vector3(sx * 0.17, 1.50, 0.15), Vector3(0.34, 0.26, 0.24), tan_skin_r)
		_add_sphere(right_cb, Vector3(sx * 0.16, 1.49, 0.23), Vector3(0.24, 0.18, 0.09), chest_hair)  # Hairy chest tuft
		_add_sphere(right_cb, Vector3(sx * 0.42, 1.56, 0.0), Vector3(0.26, 0.25, 0.24), tan_skin_r)
		_add_capsule(right_cb, Vector3(sx * 0.47, 1.24, 0.03), 0.100, 0.58, tan_skin_r, Vector3(-6.0, 0.0, sx * -8.0))
	_add_sphere(right_cb, Vector3(0.0, 1.34, 0.21), Vector3(0.18, 0.20, 0.08), chest_hair)  # Center chest hair
	# Neck + thick full dark sculpted beard + light-grey Stetson
	_add_cyl(right_cb, Vector3(0.0, 1.72, 0.0), 0.105, 0.135, 0.20, tan_skin_r)
	_add_sphere(right_cb, Vector3(0.0, 1.90, 0.02), Vector3(0.27, 0.33, 0.29), tan_skin_r)
	# Full thick sculpted dark beard & mustache
	_add_sphere(right_cb, Vector3(0.0, 1.80, 0.07), Vector3(0.275, 0.21, 0.25), hair_black)
	_add_sphere(right_cb, Vector3(0.0, 1.76, 0.11), Vector3(0.22, 0.14, 0.18), hair_black)
	_add_box(right_cb, Vector3(0.0, 1.845, 0.165), Vector3(0.14, 0.032, 0.035), hair_black, Vector3.ZERO, 0.01)
	for sx in [-1.0, 1.0]:
		_add_box(right_cb, Vector3(sx * 0.055, 1.94, 0.150), Vector3(0.080, 0.024, 0.030), hair_black, Vector3(0.0, 0.0, sx * -15.0), 0.006)
		_add_sphere(right_cb, Vector3(sx * 0.054, 1.91, 0.142), Vector3(0.050, 0.030, 0.028), eye_white)
		_add_sphere(right_cb, Vector3(sx * 0.054, 1.91, 0.154), Vector3(0.022, 0.022, 0.014), pupil_mat)
	_add_sphere(right_cb, Vector3(0.0, 1.97, -0.02), Vector3(0.27, 0.14, 0.28), hair_black)
	_add_stetson_hat(right_cb, Vector3(0.0, 2.02, 0.01), hat_grey, hat_band, 1.06, Vector3(-3.0, -4.0, 5.0))

	return root


# ==============================================================================
# 10. RUBBER JOHNNY — 1:1 Form Match to User's Custom Screenshot (~2.15m tall)
# ==============================================================================

static func _build_rubber_johnny() -> Node3D:
	var root := Node3D.new()
	root.name = "RubberJohnny"
	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Materials matching the exact eerie pale-grey / glossy-forehead / ginger-mane palette
	var pale_skin := _mat(Color(0.84, 0.82, 0.80), 0.56, 0.02)
	var pale_shadow := _mat(Color(0.68, 0.66, 0.64), 0.65, 0.02)
	var skull_gloss := _mat(Color(0.91, 0.89, 0.87), 0.24, 0.02, Color(0, 0, 0, 0), 0.0, 0.42)
	var hollow_dark := _mat(Color(0.11, 0.09, 0.08), 0.92, 0.0)
	var ginger_hair := _mat(Color(0.75, 0.43, 0.25), 0.62, 0.02)
	var ginger_hi := _mat(Color(0.84, 0.54, 0.34), 0.52, 0.02)
	var eye_socket_red := _mat(Color(0.66, 0.26, 0.26), 0.42, 0.02)
	var eye_bloodshot := _mat(Color(0.92, 0.72, 0.70), 0.14, 0.02, Color(0, 0, 0, 0), 0.0, 0.65)
	var pupil_mat := _mat(Color(0.06, 0.03, 0.03), 0.10, 0.0)
	var mouth_cav := _mat(Color(0.07, 0.02, 0.02), 0.95, 0.0)
	var gum_mat := _mat(Color(0.68, 0.24, 0.26), 0.38, 0.0)
	var teeth_yellow := _mat(Color(0.86, 0.80, 0.56), 0.28, 0.04)
	var ear_red := _mat(Color(0.76, 0.36, 0.34), 0.48, 0.0)
	var chair_frame := PropPBRMaterials.get_metal_mat(Color(0.10, 0.10, 0.11), 0.55, 0.72)
	var chair_pad := _mat(Color(0.07, 0.07, 0.08), 0.74, 0.04)
	var tire_rubber := _mat(Color(0.09, 0.09, 0.10), 0.88, 0.02)
	var spoke_metal := PropPBRMaterials.get_metal_mat(Color(0.28, 0.28, 0.30), 0.78, 0.42)

	# ------------------------------------------------------------------
	# BLACK WHEELCHAIR FRAME & PADDED SEAT / HIGH BACKREST
	# ------------------------------------------------------------------
	var chair := Node3D.new()
	chair.name = "Wheelchair"
	anim_root.add_child(chair)

	# Padded black seat cushion & tall padded backrest
	_add_box(chair, Vector3(0.0, 0.57, 0.06), Vector3(0.76, 0.08, 0.64), chair_pad, Vector3.ZERO, 0.03)
	_add_box(chair, Vector3(0.0, 0.96, -0.26), Vector3(0.74, 0.78, 0.09), chair_pad, Vector3(-6.0, 0.0, 0.0), 0.03)

	# Tubular matte-black metal frame rails, vertical posts, cross-brace, armrests & push handles
	for sx: float in [-1.0, 1.0]:
		var fx: float = sx * 0.41
		# Lower horizontal frame rail
		_add_tube(chair, Vector3(fx, 0.42, -0.22), Vector3(fx, 0.42, 0.44), 0.022, 0.022, chair_frame)
		# Seat support rail
		_add_tube(chair, Vector3(fx, 0.56, -0.28), Vector3(fx, 0.56, 0.42), 0.022, 0.022, chair_frame)
		# Front vertical leg post down to caster fork
		_add_tube(chair, Vector3(fx, 0.56, 0.42), Vector3(fx, 0.13, 0.44), 0.020, 0.018, chair_frame)
		# Rear backrest upright + push handle
		_add_tube(chair, Vector3(fx, 0.42, -0.26), Vector3(fx, 1.38, -0.32), 0.022, 0.022, chair_frame)
		_add_tube(chair, Vector3(fx, 1.38, -0.32), Vector3(fx, 1.38, -0.48), 0.024, 0.024, chair_pad)
		# Twin side armrests
		_add_tube(chair, Vector3(fx, 0.56, 0.36), Vector3(fx, 0.86, 0.36), 0.018, 0.018, chair_frame)
		_add_tube(chair, Vector3(fx, 0.56, -0.22), Vector3(fx, 0.86, -0.22), 0.018, 0.018, chair_frame)
		_add_box(chair, Vector3(fx, 0.87, 0.07), Vector3(0.075, 0.048, 0.62), chair_pad, Vector3.ZERO, 0.018)
	# Under-seat crossbars
	_add_tube(chair, Vector3(-0.41, 0.44, 0.36), Vector3(0.41, 0.44, 0.36), 0.018, 0.018, chair_frame)
	_add_tube(chair, Vector3(-0.41, 0.42, -0.14), Vector3(0.41, 0.42, -0.14), 0.022, 0.022, chair_frame)
	_add_tube(chair, Vector3(-0.41, 0.44, -0.10), Vector3(0.41, 0.54, 0.28), 0.016, 0.016, chair_frame)
	_add_tube(chair, Vector3(0.41, 0.44, -0.10), Vector3(-0.41, 0.54, 0.28), 0.016, 0.016, chair_frame)

	# ------------------------------------------------------------------
	# WHEELCHAIR WHEELS ("Wheels" child for spinning animation! Grounded at y = 0.0)
	# ------------------------------------------------------------------
	var wheels := Node3D.new()
	wheels.name = "Wheels"
	anim_root.add_child(wheels)

	# Twin large spoked rear wheels (r = 0.42, center at y = 0.42 => bottom cleanly at y = 0.0!)
	for sx in [-1.0, 1.0]:
		var rw := Node3D.new()
		rw.name = "RearWheelL" if sx > 0.0 else "RearWheelR"
		rw.position = Vector3(sx * 0.48, 0.42, -0.14)
		wheels.add_child(rw)
		# Rubber outer tire (radius = 0.385 + minor 0.035 = 0.420 exact!)
		_add_torus(rw, Vector3.ZERO, 0.385, 0.035, tire_rubber, Vector3(0.0, 0.0, 90.0), Vector3.ONE, 28, 12)
		# Metallic inner rim + outer hand push-rim
		_add_torus(rw, Vector3.ZERO, 0.345, 0.016, spoke_metal, Vector3(0.0, 0.0, 90.0), Vector3.ONE, 24, 8)
		_add_torus(rw, Vector3(sx * 0.042, 0.0, 0.0), 0.315, 0.012, chair_frame, Vector3(0.0, 0.0, 90.0), Vector3.ONE, 22, 8)
		# Central axle hub
		_add_cyl(rw, Vector3.ZERO, 0.048, 0.048, 0.085, spoke_metal, Vector3(0.0, 0.0, 90.0))
		# 8 radial spokes per wheel
		for sp in range(8):
			var ang := float(sp) * (TAU / 8.0)
			var p_end := Vector3(0.0, cos(ang) * 0.345, sin(ang) * 0.345)
			_add_tube(rw, Vector3.ZERO, p_end, 0.008, 0.008, spoke_metal, 6)

	# Twin small front caster wheels (r = 0.13, center at y = 0.13 => bottom cleanly at y = 0.0!)
	for sx in [-1.0, 1.0]:
		var fw := Node3D.new()
		fw.name = "FrontCasterL" if sx > 0.0 else "FrontCasterR"
		fw.position = Vector3(sx * 0.41, 0.13, 0.44)
		wheels.add_child(fw)
		_add_torus(fw, Vector3.ZERO, 0.105, 0.025, tire_rubber, Vector3(0.0, 0.0, 90.0), Vector3.ONE, 18, 10)
		_add_cyl(fw, Vector3.ZERO, 0.088, 0.088, 0.032, spoke_metal, Vector3(0.0, 0.0, 90.0), Vector3.ONE, 14)

	# ------------------------------------------------------------------
	# GAUNT PALE HUMANOID BODY (Exact silhouette from user's custom image!)
	# ------------------------------------------------------------------
	var body := Node3D.new()
	body.name = "GauntBody"
	anim_root.add_child(body)

	# Thin sunken ribcage torso & narrow waist
	_add_cyl(body, Vector3(0.0, 0.98, 0.01), 0.21, 0.155, 0.56, pale_skin, Vector3(5.0, 0.0, 0.0), Vector3(1.10, 1.0, 0.68), 20)
	_add_sphere(body, Vector3(0.0, 1.20, 0.03), Vector3(0.46, 0.22, 0.24), pale_skin)  # Narrow bony shoulders/collar
	# Subtle sunken ribs & abdomen hollow
	_add_sphere(body, Vector3(0.0, 0.96, 0.115), Vector3(0.24, 0.20, 0.09), pale_shadow)
	for r_i in range(3):
		var ry := 1.09 - float(r_i) * 0.068
		_add_torus(body, Vector3(0.0, ry, 0.03), 0.165 - float(r_i) * 0.012, 0.016, pale_skin, Vector3.ZERO, Vector3(1.12, 0.85, 0.72), 18, 8)

	# ICONIC DETAIL: Two deep dark recessed collarbone hollows right below the neck!
	for sx in [-1.0, 1.0]:
		# Raised pale bony collarbone rim above
		_add_capsule(body, Vector3(sx * 0.12, 1.275, 0.125), 0.022, 0.16, pale_skin, Vector3(0.0, 0.0, 82.0 * sx))
		# Deep dark recessed circular-oval hollow cavity
		_add_sphere(body, Vector3(sx * 0.115, 1.215, 0.135), Vector3(0.115, 0.105, 0.055), hollow_dark, Vector3(0.0, sx * -10.0, 0.0))
		_add_torus(body, Vector3(sx * 0.115, 1.215, 0.138), 0.056, 0.015, pale_shadow, Vector3(90.0, sx * -10.0, 0.0), Vector3(1.0, 0.92, 1.0), 16, 8)

	# Narrow gaunt pelvis seated on cushion
	_add_sphere(body, Vector3(0.0, 0.67, 0.05), Vector3(0.42, 0.20, 0.28), pale_skin)
	# Smooth stylized pale rounded anatomical nub centered on pelvis between thighs (exact image silhouette!)
	_add_capsule(body, Vector3(0.0, 0.625, 0.23), 0.052, 0.23, pale_skin, Vector3(72.0, 0.0, 0.0), Vector3(1.05, 1.0, 0.92))
	_add_sphere(body, Vector3(0.0, 0.590, 0.325), Vector3(0.082, 0.072, 0.095), pale_skin)

	# Thin bony pale thighs, protruding knobby knees, slender shins & dangling feet
	for sx in [-1.0, 1.0]:
		var hip_p := Vector3(sx * 0.16, 0.66, 0.08)
		var knee_p := Vector3(sx * 0.27, 0.58, 0.48)
		var ankle_p := Vector3(sx * 0.30, 0.11, 0.52)
		_add_tube(body, hip_p, knee_p, 0.078, 0.058, pale_skin, 14)
		# Protruding knobby bony knee
		_add_sphere(body, knee_p + Vector3(0.0, 0.01, 0.02), Vector3(0.125, 0.135, 0.125), pale_skin)
		_add_tube(body, knee_p, ankle_p, 0.052, 0.036, pale_skin, 12)
		# Slender dangling pale foot cleanly above/at y = 0.04
		_add_capsule(body, ankle_p + Vector3(0.0, -0.05, 0.06), 0.035, 0.15, pale_skin, Vector3(76.0, sx * 8.0, 0.0))

	# ------------------------------------------------------------------
	# LONG ULTRA-SPINDLY PALE ARMS & SPLAYED SKELETAL HANDS ("RightArm", "LeftArm")
	# ------------------------------------------------------------------
	# Character's Right Arm (-X, viewer's left in image — hangs long and spindly past the wheel!)
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.24, 1.24, 0.03)
	anim_root.add_child(right_arm)
	_add_sphere(right_arm, Vector3.ZERO, Vector3(0.12, 0.12, 0.12), pale_skin)
	var r_elbow := Vector3(-0.26, -0.44, 0.08)
	var r_wrist := Vector3(-0.40, -0.88, 0.16)
	_add_tube(right_arm, Vector3.ZERO, r_elbow, 0.046, 0.035, pale_skin, 12)
	_add_sphere(right_arm, r_elbow, Vector3(0.082, 0.082, 0.082), pale_skin)
	_add_tube(right_arm, r_elbow, r_wrist, 0.034, 0.025, pale_skin, 12)
	# Elongated skeletal hand + 5 splayed spindly fingers!
	_add_sphere(right_arm, r_wrist + Vector3(-0.01, -0.05, 0.01), Vector3(0.075, 0.11, 0.042), pale_skin)
	for f_i in range(5):
		var spread := (float(f_i) - 2.0) * 0.024
		var flen := 0.115 if (f_i == 1 or f_i == 2) else 0.095
		var f_base := r_wrist + Vector3(-0.01 + spread * 0.6, -0.09, 0.01 + (0.02 if f_i == 0 else 0.0))
		var f_tip := f_base + Vector3(spread * 1.4, -flen, 0.03 + float(f_i % 2) * 0.015)
		_add_tube(right_arm, f_base, f_tip, 0.011, 0.006, pale_skin, 8)

	# Character's Left Arm (+X, viewer's right in image — angles down past armrest with splayed hand!)
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.24, 1.24, 0.03)
	anim_root.add_child(left_arm)
	_add_sphere(left_arm, Vector3.ZERO, Vector3(0.12, 0.12, 0.12), pale_skin)
	var l_elbow := Vector3(0.22, -0.38, 0.12)
	var l_wrist := Vector3(0.30, -0.66, 0.30)
	_add_tube(left_arm, Vector3.ZERO, l_elbow, 0.046, 0.035, pale_skin, 12)
	_add_sphere(left_arm, l_elbow, Vector3(0.082, 0.082, 0.082), pale_skin)
	_add_tube(left_arm, l_elbow, l_wrist, 0.034, 0.025, pale_skin, 12)
	_add_sphere(left_arm, l_wrist + Vector3(0.02, -0.04, 0.03), Vector3(0.075, 0.10, 0.042), pale_skin)
	for f_i in range(5):
		var spread := (float(f_i) - 2.0) * 0.022
		var f_base := l_wrist + Vector3(0.03 + spread * 0.5, -0.07, 0.04)
		var f_tip := f_base + Vector3(0.06 + spread * 1.1, -0.085, 0.055)
		_add_tube(left_arm, f_base, f_tip, 0.011, 0.006, pale_skin, 8)

	# Thin sinewy neck
	_add_cyl(body, Vector3(0.0, 1.35, 0.03), 0.062, 0.078, 0.22, pale_skin, Vector3(12.0, 0.0, 0.0))

	# ------------------------------------------------------------------
	# UNMISTAKABLE HEAD ("Head") — HUGE Bulbous Forehead, Swept Ginger Mane,
	# Bulging Red Bloodshot Eyes, Wide Manic Yellow-Teeth Grin!
	# ------------------------------------------------------------------
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.02, 1.62, 0.14)
	head.rotation_degrees = Vector3(10.0, -4.0, -5.0)
	anim_root.add_child(head)

	# HUGE glossy pale-white bulbous elongated forehead & cranium!
	_add_sphere(head, Vector3(0.0, 0.22, -0.01), Vector3(0.46, 0.56, 0.48), skull_gloss, Vector3(-12.0, 0.0, 0.0), 26, 16)
	_add_sphere(head, Vector3(0.0, 0.34, 0.01), Vector3(0.42, 0.40, 0.44), skull_gloss, Vector3(-14.0, 0.0, 0.0), 24, 14)
	# Tapered lower face & pointed narrow chin
	_add_sphere(head, Vector3(0.0, -0.06, 0.04), Vector3(0.32, 0.30, 0.32), pale_skin)
	_add_sphere(head, Vector3(0.0, -0.22, 0.09), Vector3(0.18, 0.14, 0.18), pale_skin)
	# Sharp protruding pale cheekbones flaring outward below eyes
	_add_sphere(head, Vector3(-0.18, -0.02, 0.12), Vector3(0.18, 0.11, 0.16), skull_gloss, Vector3(0.0, -18.0, 14.0))
	_add_sphere(head, Vector3(0.18, -0.02, 0.12), Vector3(0.18, 0.11, 0.16), skull_gloss, Vector3(0.0, 18.0, -14.0))

	# Small reddish-pink ears sticking out on the sides
	_add_sphere(head, Vector3(-0.24, 0.07, -0.02), Vector3(0.075, 0.125, 0.065), ear_red, Vector3(0.0, -24.0, 22.0))
	_add_sphere(head, Vector3(0.24, 0.07, -0.02), Vector3(0.075, 0.125, 0.065), ear_red, Vector3(0.0, 24.0, -22.0))

	# GIANT bulging pinkish-red bloodshot eye sockets & staring manic pupils!
	for sx: float in [-1.0, 1.0]:
		var ex: float = sx * 0.118
		# Puffy fleshy pinkish-red eye socket / upper & lower eyelids
		_add_sphere(head, Vector3(ex, 0.055, 0.175), Vector3(0.165, 0.125, 0.12), eye_socket_red, Vector3(0.0, sx * 14.0, sx * 12.0))
		# Bulging glossy bloodshot eyeball
		_add_sphere(head, Vector3(ex, 0.055, 0.215), Vector3(0.115, 0.088, 0.088), eye_bloodshot)
		# Small manic staring dark pupil
		_add_sphere(head, Vector3(ex + sx * 0.008, 0.052, 0.256), Vector3(0.036, 0.036, 0.022), pupil_mat)
		# Heavy red upper eyelid hood
		_add_sphere(head, Vector3(ex, 0.095, 0.205), Vector3(0.155, 0.048, 0.105), eye_socket_red, Vector3(12.0, sx * 14.0, sx * 14.0))

	# Small pinched nose with flared nostrils
	_add_sphere(head, Vector3(0.0, -0.015, 0.225), Vector3(0.075, 0.068, 0.085), pale_skin)
	_add_sphere(head, Vector3(-0.026, -0.038, 0.242), Vector3(0.026, 0.020, 0.024), hollow_dark)
	_add_sphere(head, Vector3(0.026, -0.038, 0.242), Vector3(0.026, 0.020, 0.024), hollow_dark)

	# WIDE STRETCHING MANIC GRIN with dark mouth cavity & rows of yellowed teeth!
	_add_sphere(head, Vector3(0.0, -0.115, 0.165), Vector3(0.275, 0.145, 0.135), mouth_cav)
	# Stretched reddish lips/gums framing the wide grin
	_add_torus(head, Vector3(0.0, -0.112, 0.188), 0.118, 0.022, gum_mat, Vector3(90.0, 0.0, 0.0), Vector3(1.18, 0.62, 1.0), 22, 8)
	# Upper row of 7 detailed yellowed teeth
	for t_i in range(7):
		var tf := (float(t_i) - 3.0) / 3.0
		var tx := tf * 0.102
		var tz := 0.222 - absf(tf) * 0.032
		_add_box(head, Vector3(tx, -0.088, tz), Vector3(0.026, 0.038, 0.024), teeth_yellow, Vector3(0.0, tf * 24.0, 0.0), 0.006)
	# Lower row of 6 yellowed teeth
	for t_i in range(6):
		var tf := (float(t_i) - 2.5) / 2.5
		var tx := tf * 0.088
		var tz := 0.214 - absf(tf) * 0.028
		_add_box(head, Vector3(tx, -0.140, tz), Vector3(0.024, 0.034, 0.022), teeth_yellow, Vector3(0.0, tf * 22.0, 0.0), 0.006)

	# SWEPT-BACK VOLUMINOUS GINGER / LIGHT-AUBURN HAIR MANE cascading behind head & shoulders!
	# High swept-back hairline crest (leaves the huge glossy pale forehead completely exposed!)
	_add_sphere(head, Vector3(0.0, 0.44, -0.10), Vector3(0.50, 0.34, 0.46), ginger_hi, Vector3(-18.0, 0.0, 0.0))
	_add_sphere(head, Vector3(-0.14, 0.36, -0.16), Vector3(0.42, 0.38, 0.42), ginger_hair, Vector3(-12.0, -14.0, 14.0))
	_add_sphere(head, Vector3(0.12, 0.36, -0.18), Vector3(0.38, 0.34, 0.40), ginger_hair, Vector3(-12.0, 14.0, -12.0))
	# Flowing cascading mane lobes sweeping down behind head, neck & back (heavier on viewer's left/-X just like image!)
	_add_sphere(head, Vector3(-0.24, 0.10, -0.22), Vector3(0.38, 0.56, 0.38), ginger_hair, Vector3(-10.0, -10.0, 16.0))
	_add_sphere(head, Vector3(-0.28, -0.24, -0.25), Vector3(0.34, 0.52, 0.34), ginger_hair, Vector3(-8.0, -8.0, 12.0))
	_add_sphere(head, Vector3(-0.26, -0.52, -0.24), Vector3(0.28, 0.40, 0.28), ginger_hair, Vector3(-6.0, 0.0, 8.0))
	_add_sphere(head, Vector3(0.0, 0.04, -0.28), Vector3(0.44, 0.58, 0.34), ginger_hair)
	_add_sphere(head, Vector3(0.0, -0.32, -0.30), Vector3(0.38, 0.46, 0.28), ginger_hair)
	_add_sphere(head, Vector3(0.18, 0.08, -0.24), Vector3(0.30, 0.44, 0.32), ginger_hair, Vector3(-8.0, 10.0, -12.0))

	# Clean PropNode anchor (no distracting clutter so 1:1 silhouette stays pure)
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.0, 1.0, 0.0)
	anim_root.add_child(prop_node)

	return root


# ==============================================================================
# 11. CHIBI MUSTARD-DOG SAGE — Golden Silk Kimono + Giant Mustard Hotdog (~1.92m)
# ==============================================================================

static func _build_mustard_dog_sage() -> Node3D:
	var root := Node3D.new()
	root.name = "MustardDogSage"
	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Materials
	var kimono_gold := _mat(Color(0.92, 0.72, 0.14), 0.36, 0.18, Color(0.95, 0.72, 0.10), 0.14)
	var kimono_trim := _mat(Color(0.66, 0.44, 0.06), 0.42, 0.24)
	var kimono_bright := _mat(Color(0.99, 0.86, 0.32), 0.26, 0.42, Color(1.0, 0.86, 0.24), 0.25)
	var obi_mat := _mat(Color(0.76, 0.56, 0.12), 0.44, 0.16)
	var skin_mat := _mat(Color(0.98, 0.85, 0.76), 0.48, 0.0)
	var blush_mat := _mat(Color(0.95, 0.46, 0.50), 0.55, 0.0)
	var hair_dark := _mat(Color(0.20, 0.14, 0.14), 0.52, 0.04)
	var beard_dark := _mat(Color(0.23, 0.17, 0.18), 0.62, 0.02)
	var eye_line := _mat(Color(0.10, 0.07, 0.07), 0.30, 0.0)
	var mouth_dark := _mat(Color(0.24, 0.08, 0.10), 0.75, 0.0)
	var tongue_pink := _mat(Color(0.88, 0.42, 0.46), 0.42, 0.0)
	var clover_gold := _mat(Color(0.98, 0.82, 0.16), 0.22, 0.55, Color(1.0, 0.84, 0.20), 0.35)
	# Hotdog materials
	var bun_crust := _mat(Color(0.86, 0.60, 0.24), 0.58, 0.02)
	var bun_crumb := _mat(Color(0.97, 0.92, 0.82), 0.76, 0.0)
	var sausage_red := _mat(Color(0.82, 0.18, 0.14), 0.18, 0.04, Color(0, 0, 0, 0), 0.0, 0.68)
	var mustard_bright := _mat(Color(0.99, 0.84, 0.06), 0.24, 0.05, Color(1.0, 0.84, 0.08), 0.30, 0.45)

	# ------------------------------------------------------------------
	# SEATED CHIBI GOLDEN-MUSTARD SILK KIMONO BODY (cleanly grounded at y = 0.0)
	# ------------------------------------------------------------------
	var body := Node3D.new()
	body.name = "KimonoBody"
	anim_root.add_child(body)

	# Flared seated kimono skirt base resting cleanly on y = 0.0
	_add_cyl(body, Vector3(0.0, 0.14, 0.0), 0.52, 0.62, 0.28, kimono_gold, Vector3.ZERO, Vector3(1.15, 1.0, 0.96), 24)
	_add_torus(body, Vector3(0.0, 0.035, 0.0), 0.58, 0.036, kimono_trim, Vector3.ZERO, Vector3(1.15, 1.0, 0.96), 24, 8)
	# Seated golden-mustard kimono torso
	_add_cyl(body, Vector3(0.0, 0.58, 0.0), 0.36, 0.50, 0.64, kimono_gold, Vector3.ZERO, Vector3(1.12, 1.0, 0.88), 24)
	# Overlapping V-neck kimono collar & ornate darker-gold lapel trim
	_add_box(body, Vector3(-0.12, 0.74, 0.28), Vector3(0.11, 0.42, 0.06), kimono_trim, Vector3(-12.0, -14.0, -32.0), 0.02)
	_add_box(body, Vector3(0.12, 0.74, 0.27), Vector3(0.11, 0.42, 0.06), kimono_trim, Vector3(-12.0, 14.0, 32.0), 0.02)
	_add_box(body, Vector3(-0.10, 0.75, 0.30), Vector3(0.04, 0.38, 0.04), kimono_bright, Vector3(-12.0, -14.0, -32.0), 0.01)
	_add_box(body, Vector3(0.10, 0.75, 0.29), Vector3(0.04, 0.38, 0.04), kimono_bright, Vector3(-12.0, 14.0, 32.0), 0.01)
	# Folded golden obi sash around waist + traditional rectangular obi bow on back (matches image!)
	_add_cyl(body, Vector3(0.0, 0.40, 0.0), 0.48, 0.50, 0.16, obi_mat, Vector3.ZERO, Vector3(1.12, 1.0, 0.88), 22)
	_add_box(body, Vector3(-0.26, 0.54, -0.34), Vector3(0.24, 0.46, 0.14), obi_mat, Vector3(-14.0, -18.0, 14.0), 0.03)
	_add_box(body, Vector3(-0.26, 0.54, -0.34), Vector3(0.26, 0.08, 0.16), kimono_trim, Vector3(-14.0, -18.0, 14.0), 0.02)

	# ------------------------------------------------------------------
	# WIDE KIMONO SLEEVES & HANDS PRESSED TOGETHER IN CHEERFUL PRAYER
	# ------------------------------------------------------------------
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.36, 0.76, 0.06)
	anim_root.add_child(left_arm)
	# Draped golden kimono sleeve + bright embroidered gold cuff trim
	_add_capsule(left_arm, Vector3(-0.08, -0.10, 0.18), 0.16, 0.44, kimono_gold, Vector3(68.0, 0.0, 38.0), Vector3(1.0, 1.0, 1.25))
	_add_torus(left_arm, Vector3(-0.20, -0.12, 0.34), 0.135, 0.028, kimono_bright, Vector3(68.0, 0.0, 38.0), Vector3(1.0, 1.0, 1.15), 18, 8)
	# Cute chibi left hand pressed flat at center chest
	_add_sphere(left_arm, Vector3(-0.31, -0.02, 0.44), Vector3(0.085, 0.24, 0.15), skin_mat, Vector3(-12.0, 0.0, 6.0))
	_add_capsule(left_arm, Vector3(-0.315, 0.10, 0.45), 0.032, 0.12, skin_mat, Vector3(-14.0, 0.0, 6.0))

	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.36, 0.76, 0.06)
	anim_root.add_child(right_arm)
	_add_capsule(right_arm, Vector3(0.08, -0.10, 0.18), 0.16, 0.44, kimono_gold, Vector3(68.0, 0.0, -38.0), Vector3(1.0, 1.0, 1.25))
	_add_torus(right_arm, Vector3(0.20, -0.12, 0.34), 0.135, 0.028, kimono_bright, Vector3(68.0, 0.0, -38.0), Vector3(1.0, 1.0, 1.15), 18, 8)
	_add_sphere(right_arm, Vector3(0.31, -0.02, 0.44), Vector3(0.085, 0.24, 0.15), skin_mat, Vector3(-12.0, 0.0, -6.0))
	_add_capsule(right_arm, Vector3(0.315, 0.10, 0.45), 0.032, 0.12, skin_mat, Vector3(-14.0, 0.0, -6.0))

	# ------------------------------------------------------------------
	# BIG EXPRESSIVE CHIBI HEAD ("Head") — Joyful Squint, Fluffy Beard,
	# Wavy Brown Hair & Two Tiny Golden 4-Leaf Clover Hairpins!
	# ------------------------------------------------------------------
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.32, 0.04)
	anim_root.add_child(head)

	# Plump adorable chibi head sphere
	_add_sphere(head, Vector3(0.0, 0.0, 0.0), Vector3(0.76, 0.72, 0.70), skin_mat, Vector3.ZERO, 26, 16)
	# Cute round chibi ears
	_add_sphere(head, Vector3(-0.38, -0.02, 0.0), Vector3(0.11, 0.14, 0.08), skin_mat)
	_add_sphere(head, Vector3(0.38, -0.02, 0.0), Vector3(0.11, 0.14, 0.08), skin_mat)

	# Joyful curved squinting laughing eyes + expressive warm-brown brows + rosy cheeks!
	for sx in [-1.0, 1.0]:
		# Happy closed squinting eye arc
		_add_box(head, Vector3(sx * 0.155, 0.055, 0.335), Vector3(0.145, 0.028, 0.030), eye_line, Vector3(0.0, sx * -16.0, sx * -4.0), 0.010)
		# Expressive arched eyebrow above
		_add_box(head, Vector3(sx * 0.155, 0.155, 0.330), Vector3(0.125, 0.034, 0.030), hair_dark, Vector3(0.0, sx * -14.0, sx * 14.0), 0.012)
		# Bright rosy anime blush cheek
		_add_sphere(head, Vector3(sx * 0.235, -0.035, 0.305), Vector3(0.125, 0.068, 0.042), blush_mat, Vector3(0.0, sx * -26.0, 0.0))

	# Wide happy open-mouth laugh with cute pink tongue!
	_add_sphere(head, Vector3(0.0, -0.125, 0.315), Vector3(0.24, 0.19, 0.11), mouth_dark)
	_add_sphere(head, Vector3(0.0, -0.175, 0.345), Vector3(0.17, 0.095, 0.075), tongue_pink)

	# Fluffy sculpted dark beard wrapping around cheeks, jaw & mustache
	_add_sphere(head, Vector3(0.0, -0.23, 0.16), Vector3(0.62, 0.28, 0.44), beard_dark)
	_add_sphere(head, Vector3(-0.24, -0.14, 0.18), Vector3(0.28, 0.28, 0.32), beard_dark)
	_add_sphere(head, Vector3(0.24, -0.14, 0.18), Vector3(0.28, 0.28, 0.32), beard_dark)
	_add_sphere(head, Vector3(0.0, -0.29, 0.22), Vector3(0.42, 0.18, 0.28), beard_dark)
	# Mustache rim over laughing mouth
	_add_box(head, Vector3(0.0, -0.048, 0.348), Vector3(0.24, 0.036, 0.040), beard_dark, Vector3.ZERO, 0.014)

	# Warm dark-brown wavy shoulder-length anime hair (crown, parted bangs, wavy side curls)
	_add_sphere(head, Vector3(0.0, 0.16, -0.05), Vector3(0.86, 0.68, 0.78), hair_dark)
	# Sweeping parted bangs framing the forehead
	_add_sphere(head, Vector3(-0.18, 0.26, 0.22), Vector3(0.42, 0.28, 0.32), hair_dark, Vector3(12.0, -18.0, 26.0))
	_add_sphere(head, Vector3(0.20, 0.25, 0.20), Vector3(0.40, 0.26, 0.30), hair_dark, Vector3(12.0, 18.0, -24.0))
	_add_capsule(head, Vector3(-0.02, 0.28, 0.31), 0.085, 0.26, hair_dark, Vector3(18.0, 0.0, -28.0))
	# Wavy shoulder-length side & back curls flaring out playfully
	for sx in [-1.0, 1.0]:
		_add_sphere(head, Vector3(sx * 0.40, 0.02, -0.04), Vector3(0.26, 0.50, 0.42), hair_dark, Vector3(0.0, 0.0, sx * 12.0))
		_add_sphere(head, Vector3(sx * 0.46, -0.20, -0.08), Vector3(0.26, 0.26, 0.30), hair_dark, Vector3(0.0, 0.0, sx * 28.0))
		_add_capsule(head, Vector3(sx * 0.50, -0.28, 0.02), 0.075, 0.22, hair_dark, Vector3(0.0, 0.0, sx * 48.0))
	_add_sphere(head, Vector3(0.0, -0.14, -0.32), Vector3(0.76, 0.48, 0.32), hair_dark)

	# TWO TINY GOLDEN 4-LEAF CLOVER HAIRPINS on viewer's top-left (-X side of bangs, matching image!)
	_add_clover_pin(head, Vector3(-0.32, 0.30, 0.26), Vector3(-14.0, -34.0, 18.0), clover_gold)
	_add_clover_pin(head, Vector3(-0.20, 0.35, 0.31), Vector3(-18.0, -22.0, 10.0), clover_gold)

	# ------------------------------------------------------------------
	# GIANT GLISTENING HOTDOG ("PropNode") floating/held right in front!
	# ------------------------------------------------------------------
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.14, 0.38, 0.72)
	prop_node.rotation_degrees = Vector3(6.0, -14.0, 8.0)
	anim_root.add_child(prop_node)

	# Golden toasted split bun (front & back plump halves + pale soft inner split)
	_add_capsule(prop_node, Vector3(0.0, -0.05, 0.11), 0.145, 0.86, bun_crust, Vector3(0.0, 0.0, 90.0), Vector3(0.88, 1.0, 1.05))
	_add_capsule(prop_node, Vector3(0.0, -0.03, -0.11), 0.145, 0.86, bun_crust, Vector3(0.0, 0.0, 90.0), Vector3(0.88, 1.0, 1.05))
	_add_capsule(prop_node, Vector3(0.0, -0.10, 0.0), 0.125, 0.82, bun_crust, Vector3(0.0, 0.0, 90.0))
	_add_capsule(prop_node, Vector3(0.0, 0.03, 0.0), 0.115, 0.80, bun_crumb, Vector3(0.0, 0.0, 90.0))

	# Thick glossy red sausage poking generously out both ends!
	_add_capsule(prop_node, Vector3(0.0, 0.10, 0.0), 0.108, 1.14, sausage_red, Vector3(0.0, 0.0, 90.0))

	# Bold squiggly bright-yellow mustard stripe along the entire top of the sausage!
	var prev_pt := Vector3.ZERO
	var steps := 18
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var mx := lerpf(-0.46, 0.46, t)
		var mz := sin(t * TAU * 2.5) * 0.068
		var my := 0.205 - absf(mz) * 0.22
		var cur_pt := Vector3(mx, my, mz)
		if i > 0:
			_add_tube(prop_node, prev_pt, cur_pt, 0.024, 0.024, mustard_bright, 8)
		_add_sphere(prop_node, cur_pt, Vector3(0.048, 0.044, 0.048), mustard_bright, Vector3.ZERO, 10, 8)
		prev_pt = cur_pt
	# Comedic little golden mustard puddle/drip under the bun
	_add_sphere(prop_node, Vector3(0.0, -0.22, 0.04), Vector3(0.24, 0.035, 0.14), mustard_bright)

	return root


static func _add_clover_pin(parent: Node3D, pos: Vector3, rot_deg: Vector3, mat: Material) -> Node3D:
	var pin := Node3D.new()
	pin.position = pos
	pin.rotation_degrees = rot_deg
	parent.add_child(pin)
	for i in range(4):
		var ang := float(i) * (PI * 0.5) + PI * 0.25
		var lx := cos(ang) * 0.034
		var ly := sin(ang) * 0.034
		_add_sphere(pin, Vector3(lx, ly, 0.0), Vector3(0.048, 0.048, 0.022), mat, Vector3.ZERO, 10, 8)
	_add_sphere(pin, Vector3(0.0, 0.0, 0.008), Vector3(0.028, 0.028, 0.024), mat, Vector3.ZERO, 10, 8)
	return pin


# ==============================================================================
# 12. JABBA-TRUMP & MINI LEIA-VANCE — Colossal Hutt Overlord + Chained Sidekick
# ==============================================================================

static func _build_jabba_trump_vance() -> Node3D:
	var root := Node3D.new()
	root.name = "JabbaTrumpVance"
	var anim_root := Node3D.new()
	anim_root.name = "AnimRoot"
	root.add_child(anim_root)

	# Materials
	var hutt_skin := _mat(Color(0.84, 0.64, 0.54), 0.60, 0.02)
	var hutt_fold := _mat(Color(0.73, 0.52, 0.42), 0.68, 0.02)
	var mantle_tan := _mat(Color(0.54, 0.40, 0.28), 0.84, 0.02)
	var mantle_dark := _mat(Color(0.38, 0.27, 0.18), 0.88, 0.02)
	var blonde_hair := _mat(Color(0.95, 0.82, 0.42), 0.46, 0.05)
	var blonde_hi := _mat(Color(0.98, 0.90, 0.60), 0.38, 0.06)
	var pout_lip := _mat(Color(0.72, 0.43, 0.40), 0.46, 0.0)
	var eye_white := _mat(Color(0.96, 0.96, 0.95), 0.22, 0.0)
	var pupil_dark := _mat(Color(0.08, 0.08, 0.10), 0.15, 0.0)
	var chain_silver := PropPBRMaterials.get_metal_mat(Color(0.76, 0.80, 0.86), 0.90, 0.30)

	# Mini Sidekick materials
	var sk_skin := _mat(Color(0.93, 0.74, 0.64), 0.50, 0.0)
	var sk_rosy := _mat(Color(0.92, 0.52, 0.46), 0.54, 0.0)
	var sk_blue_iris := _mat(Color(0.18, 0.62, 0.96), 0.18, 0.04, Color(0.12, 0.48, 0.88), 0.18)
	var sk_brown_hair := _mat(Color(0.36, 0.21, 0.13), 0.72, 0.02)
	var sk_brown_hi := _mat(Color(0.46, 0.28, 0.18), 0.68, 0.02)
	var leia_gold := PropPBRMaterials.get_metal_mat(Color(0.96, 0.78, 0.24), 0.92, 0.22)
	var leia_skirt := _mat(Color(0.52, 0.10, 0.14), 0.76, 0.04)

	# ------------------------------------------------------------------
	# COLOSSAL JABBA-TRUMP OVERLORD (~2.7m wide, ~2.6m tall, grounded at y = 0.0)
	# ------------------------------------------------------------------
	var overlord := Node3D.new()
	overlord.name = "JabbaTrumpOverlord"
	anim_root.add_child(overlord)

	# Massive heavy Hutt slug base seated solidly at y = 0.0
	_add_sphere(overlord, Vector3(0.0, 0.48, -0.05), Vector3(2.55, 1.00, 1.85), hutt_skin, Vector3.ZERO, 26, 16)
	# Curling Hutt slug tail sweeping behind & to character's left (+X, -Z)
	_add_sphere(overlord, Vector3(0.75, 0.38, -0.82), Vector3(1.45, 0.76, 1.15), hutt_fold, Vector3(0.0, -28.0, 0.0))
	_add_sphere(overlord, Vector3(1.38, 0.28, -1.28), Vector3(1.05, 0.56, 0.85), hutt_fold, Vector3(0.0, -48.0, 0.0))
	_add_sphere(overlord, Vector3(1.78, 0.19, -1.52), Vector3(0.68, 0.38, 0.56), hutt_skin, Vector3(0.0, -62.0, 0.0))

	# Sculpted concentric belly & chest folds
	_add_sphere(overlord, Vector3(0.0, 0.74, 0.28), Vector3(2.22, 0.66, 1.48), hutt_skin)
	_add_torus(overlord, Vector3(0.0, 0.62, 0.14), 0.96, 0.22, hutt_fold, Vector3.ZERO, Vector3(1.18, 0.85, 0.90), 26, 12)
	_add_sphere(overlord, Vector3(0.0, 1.16, 0.12), Vector3(2.10, 0.78, 1.44), hutt_skin)
	_add_torus(overlord, Vector3(0.0, 1.04, 0.10), 0.88, 0.19, hutt_fold, Vector3.ZERO, Vector3(1.16, 0.80, 0.88), 26, 12)

	# Draped ragged tan mantle wrapped over shoulders & massive collar folds (iconic from image!)
	_add_torus(overlord, Vector3(0.0, 1.46, 0.04), 0.92, 0.22, mantle_tan, Vector3(8.0, 0.0, 0.0), Vector3(1.20, 0.88, 0.94), 26, 12)
	_add_torus(overlord, Vector3(0.0, 1.28, 0.14), 0.86, 0.15, mantle_dark, Vector3(10.0, 0.0, 0.0), Vector3(1.18, 0.76, 0.92), 24, 10)
	for sx in [-1.0, 1.0]:
		_add_sphere(overlord, Vector3(sx * 1.08, 1.10, -0.05), Vector3(0.56, 0.92, 0.88), mantle_tan, Vector3(0.0, 0.0, sx * -16.0))
		_add_sphere(overlord, Vector3(sx * 1.04, 0.60, -0.18), Vector3(0.58, 0.86, 0.92), mantle_dark, Vector3(0.0, 0.0, sx * -10.0))

	# Slumped stubby muscular slug arms resting forward on belly folds ("RightArm", "LeftArm")
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-1.05, 1.30, 0.18)
	anim_root.add_child(right_arm)
	_add_capsule(right_arm, Vector3(-0.08, -0.14, 0.24), 0.22, 0.56, hutt_fold, Vector3(62.0, -18.0, 18.0))
	_add_capsule(right_arm, Vector3(0.18, -0.26, 0.50), 0.17, 0.48, hutt_skin, Vector3(78.0, 38.0, 0.0))
	_add_sphere(right_arm, Vector3(0.38, -0.28, 0.58), Vector3(0.24, 0.20, 0.22), hutt_skin)  # Chubby right hand gripping chain

	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(1.05, 1.30, 0.18)
	anim_root.add_child(left_arm)
	_add_capsule(left_arm, Vector3(0.08, -0.14, 0.24), 0.22, 0.56, hutt_fold, Vector3(62.0, 18.0, -18.0))
	_add_capsule(left_arm, Vector3(-0.18, -0.26, 0.50), 0.17, 0.48, hutt_skin, Vector3(78.0, -38.0, 0.0))
	_add_sphere(left_arm, Vector3(-0.34, -0.28, 0.56), Vector3(0.24, 0.20, 0.22), hutt_skin)

	# ------------------------------------------------------------------
	# COLOSSAL BROAD NECK & HEAD ("Head") — Serious Pouty Face + Sweeping Golden Comb-Over!
	# ------------------------------------------------------------------
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.88, 0.06)
	anim_root.add_child(head)

	# Massive broad sloped Hutt-neck dome seamlessly merging into face (iconic trapezoid silhouette!)
	_add_sphere(head, Vector3(0.0, -0.04, -0.02), Vector3(1.88, 0.92, 1.24), hutt_skin, Vector3.ZERO, 26, 16)
	_add_sphere(head, Vector3(0.0, 0.14, 0.06), Vector3(1.42, 0.84, 1.06), hutt_skin, Vector3.ZERO, 24, 14)
	# Heavy double chin & jowl roll
	_add_sphere(head, Vector3(0.0, -0.22, 0.34), Vector3(0.92, 0.36, 0.52), hutt_fold)
	_add_sphere(head, Vector3(0.0, -0.10, 0.44), Vector3(0.56, 0.24, 0.34), hutt_skin)

	# Serious sculpted pouty face features
	for sx in [-1.0, 1.0]:
		# Furrowed pale-blonde eyebrows
		_add_box(head, Vector3(sx * 0.16, 0.26, 0.53), Vector3(0.18, 0.042, 0.055), blonde_hi, Vector3(0.0, sx * -14.0, sx * -12.0), 0.014)
		# Narrowed squinting eyes
		_add_sphere(head, Vector3(sx * 0.155, 0.19, 0.515), Vector3(0.105, 0.056, 0.052), eye_white)
		_add_sphere(head, Vector3(sx * 0.155, 0.19, 0.540), Vector3(0.044, 0.044, 0.022), pupil_dark)
		# Heavy upper eyelid squint
		_add_box(head, Vector3(sx * 0.155, 0.222, 0.532), Vector3(0.12, 0.028, 0.040), hutt_fold, Vector3(0.0, sx * -14.0, sx * -6.0), 0.010)
	# Sculpted nose
	_add_box(head, Vector3(0.0, 0.08, 0.56), Vector3(0.11, 0.17, 0.14), hutt_skin, Vector3(-12.0, 0.0, 0.0), 0.036)
	# Pronounced downturned pouty mouth
	_add_torus(head, Vector3(0.0, -0.08, 0.525), 0.095, 0.028, pout_lip, Vector3(90.0, 0.0, 0.0), Vector3(1.22, 0.58, 1.0), 18, 8)
	_add_box(head, Vector3(0.0, -0.068, 0.552), Vector3(0.18, 0.024, 0.032), hutt_fold, Vector3.ZERO, 0.008)

	# ICONIC SWEEPING GOLDEN-BLONDE COMB-OVER HAIR perched on top!
	_add_sphere(head, Vector3(-0.08, 0.54, 0.08), Vector3(0.92, 0.28, 0.72), blonde_hair, Vector3(-8.0, 12.0, -6.0))
	_add_sphere(head, Vector3(0.14, 0.56, 0.24), Vector3(0.76, 0.22, 0.54), blonde_hi, Vector3(6.0, -10.0, 10.0))
	_add_capsule(head, Vector3(0.10, 0.48, 0.42), 0.11, 0.62, blonde_hi, Vector3(12.0, 14.0, 80.0))
	_add_sphere(head, Vector3(-0.36, 0.46, 0.14), Vector3(0.32, 0.22, 0.48), blonde_hair, Vector3(0.0, 0.0, 18.0))

	# ------------------------------------------------------------------
	# SILVER CHAIN connecting Jabba-Trump's right hand to Mini Sidekick!
	# ------------------------------------------------------------------
	var chain_node := Node3D.new()
	chain_node.name = "SilverChain"
	anim_root.add_child(chain_node)
	var c_start := Vector3(-0.67, 1.02, 0.76)
	var c_end := Vector3(0.35, 0.84, 0.95)
	var c_links := 14
	for i in range(c_links + 1):
		var t := float(i) / float(c_links)
		var p := c_start.lerp(c_end, t)
		p.y -= sin(t * PI) * 0.24  # Natural heavy catenary droop
		p.z += sin(t * PI) * 0.08
		var rot_x := 90.0 if (i % 2 == 0) else 0.0
		_add_torus(chain_node, p, 0.038, 0.011, chain_silver, Vector3(rot_x, 18.0, 0.0), Vector3(1.25, 0.85, 1.0), 14, 6)
	# Trailing chain length hanging down from right hand to the ground
	for i in range(9):
		var t := float(i) / 8.0
		var p := Vector3(-0.74 - t * 0.14, lerpf(0.96, 0.12, t), 0.72 - t * 0.06)
		var rot_y := 90.0 if (i % 2 == 0) else 0.0
		_add_torus(chain_node, p, 0.038, 0.011, chain_silver, Vector3(0.0, rot_y, 90.0), Vector3(1.25, 0.85, 1.0), 14, 6)

	# ------------------------------------------------------------------
	# MINI LEIA-VANCE SIDEKICK ("PropNode" at x = +0.35, z = +0.95, ~1.35m tall!)
	# ------------------------------------------------------------------
	var sidekick := Node3D.new()
	sidekick.name = "PropNode"
	sidekick.position = Vector3(0.35, 0.0, 0.95)
	anim_root.add_child(sidekick)

	# Grounded lower body & crimson/burgundy Leia draped skirt wrap (sits cleanly at y = 0.0)
	_add_cyl(sidekick, Vector3(0.0, 0.22, 0.0), 0.18, 0.24, 0.44, leia_skirt, Vector3.ZERO, Vector3(1.06, 1.0, 0.86), 20)
	# Gleaming metallic gold Leia waist belt & center buckle
	_add_torus(sidekick, Vector3(0.0, 0.44, 0.0), 0.175, 0.026, leia_gold, Vector3.ZERO, Vector3(1.05, 1.0, 0.82), 20, 8)
	_add_sphere(sidekick, Vector3(0.0, 0.43, 0.155), Vector3(0.11, 0.09, 0.045), leia_gold)

	# Slender miniature torso & midriff
	_add_cyl(sidekick, Vector3(0.0, 0.64, 0.0), 0.17, 0.145, 0.38, sk_skin, Vector3.ZERO, Vector3(1.08, 1.0, 0.76), 18)

	# GLEAMING METALLIC GOLD PRINCESS-LEIA-STYLE ARMORED TOP!
	_add_sphere(sidekick, Vector3(-0.088, 0.70, 0.105), Vector3(0.165, 0.135, 0.115), leia_gold)
	_add_sphere(sidekick, Vector3(0.088, 0.70, 0.105), Vector3(0.165, 0.135, 0.115), leia_gold)
	_add_torus(sidekick, Vector3(-0.088, 0.70, 0.148), 0.048, 0.012, leia_gold, Vector3(90.0, -14.0, 0.0), Vector3.ONE, 14, 6)
	_add_torus(sidekick, Vector3(0.088, 0.70, 0.148), 0.048, 0.012, leia_gold, Vector3(90.0, 14.0, 0.0), Vector3.ONE, 14, 6)
	# Ornate gold center bridge, shoulder straps & neck collar ring
	_add_box(sidekick, Vector3(0.0, 0.69, 0.145), Vector3(0.06, 0.075, 0.045), leia_gold, Vector3.ZERO, 0.012)
	_add_torus(sidekick, Vector3(0.0, 0.635, 0.01), 0.168, 0.018, leia_gold, Vector3.ZERO, Vector3(1.06, 1.0, 0.80), 20, 8)
	_add_torus(sidekick, Vector3(0.0, 0.84, 0.0), 0.095, 0.022, leia_gold, Vector3.ZERO, Vector3.ONE, 18, 8)
	# Slender arms with gold upper armlet band
	for sx in [-1.0, 1.0]:
		_add_capsule(sidekick, Vector3(sx * 0.23, 0.62, 0.02), 0.048, 0.38, sk_skin, Vector3(0.0, 0.0, sx * 12.0))
		if sx > 0.0:
			_add_torus(sidekick, Vector3(sx * 0.24, 0.68, 0.02), 0.056, 0.012, leia_gold, Vector3(0.0, 0.0, 12.0), Vector3.ONE, 14, 6)
			_add_torus(sidekick, Vector3(sx * 0.245, 0.655, 0.02), 0.056, 0.012, leia_gold, Vector3(0.0, 0.0, 12.0), Vector3.ONE, 14, 6)

	# OVERSIZED ROUND ROSY MEME HEAD (~1.12m center, top ~1.38m)
	var sk_head := Node3D.new()
	sk_head.name = "SidekickHead"
	sk_head.position = Vector3(0.0, 1.08, 0.02)
	sidekick.add_child(sk_head)

	# Plump oversized round rosy face
	_add_sphere(sk_head, Vector3(0.0, 0.0, 0.0), Vector3(0.46, 0.45, 0.44), sk_skin, Vector3.ZERO, 24, 14)
	# Bright rosy chubby cheeks
	_add_sphere(sk_head, Vector3(-0.13, -0.02, 0.175), Vector3(0.15, 0.12, 0.08), sk_rosy)
	_add_sphere(sk_head, Vector3(0.13, -0.02, 0.175), Vector3(0.15, 0.12, 0.08), sk_rosy)

	# WIDE BRIGHT-BLUE STARING EYES!
	for sx in [-1.0, 1.0]:
		_add_sphere(sk_head, Vector3(sx * 0.095, 0.065, 0.195), Vector3(0.095, 0.072, 0.052), eye_white)
		_add_sphere(sk_head, Vector3(sx * 0.095, 0.065, 0.214), Vector3(0.058, 0.058, 0.026), sk_blue_iris)
		_add_sphere(sk_head, Vector3(sx * 0.095, 0.065, 0.224), Vector3(0.028, 0.028, 0.014), pupil_dark)
		_add_box(sk_head, Vector3(sx * 0.095, 0.125, 0.205), Vector3(0.095, 0.022, 0.024), sk_brown_hair, Vector3(0.0, sx * -12.0, sx * 4.0), 0.006)
	# Small round nose & soft pink lips
	_add_sphere(sk_head, Vector3(0.0, 0.005, 0.225), Vector3(0.062, 0.052, 0.055), sk_rosy)
	_add_sphere(sk_head, Vector3(0.0, -0.068, 0.215), Vector3(0.11, 0.042, 0.038), pout_lip)

	# THICK FULL BROWN BEARD & MUSTACHE wrapping around jaw and cheeks!
	_add_sphere(sk_head, Vector3(0.0, -0.155, 0.09), Vector3(0.44, 0.22, 0.34), sk_brown_hair)
	_add_sphere(sk_head, Vector3(-0.16, -0.10, 0.11), Vector3(0.20, 0.20, 0.22), sk_brown_hi)
	_add_sphere(sk_head, Vector3(0.16, -0.10, 0.11), Vector3(0.20, 0.20, 0.22), sk_brown_hi)
	_add_sphere(sk_head, Vector3(0.0, -0.20, 0.14), Vector3(0.32, 0.16, 0.22), sk_brown_hair)
	_add_box(sk_head, Vector3(0.0, -0.035, 0.222), Vector3(0.15, 0.032, 0.032), sk_brown_hair, Vector3.ZERO, 0.012)

	# THICK CURLY BROWN SHOULDER-LENGTH HAIR (dense sculpted curls framing entire head!)
	_add_sphere(sk_head, Vector3(0.0, 0.14, -0.04), Vector3(0.56, 0.44, 0.52), sk_brown_hair)
	# Curly bangs across the forehead
	for b_i in range(5):
		var bf := (float(b_i) - 2.0) * 0.095
		var by := 0.20 - absf(bf) * 0.18
		_add_sphere(sk_head, Vector3(bf, by, 0.175), Vector3(0.135, 0.125, 0.125), sk_brown_hi if (b_i % 2 == 0) else sk_brown_hair)
	# Voluminous curly shoulder-length locks on left, right, and back
	for sx in [-1.0, 1.0]:
		_add_sphere(sk_head, Vector3(sx * 0.26, 0.08, 0.02), Vector3(0.20, 0.24, 0.26), sk_brown_hair)
		_add_sphere(sk_head, Vector3(sx * 0.29, -0.08, 0.0), Vector3(0.20, 0.24, 0.26), sk_brown_hi)
		_add_sphere(sk_head, Vector3(sx * 0.27, -0.21, -0.02), Vector3(0.18, 0.20, 0.22), sk_brown_hair)
	_add_sphere(sk_head, Vector3(0.0, -0.06, -0.22), Vector3(0.54, 0.42, 0.24), sk_brown_hair)

	return root
