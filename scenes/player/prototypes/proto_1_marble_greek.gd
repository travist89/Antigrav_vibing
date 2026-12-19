extends RefCounted


static func get_display_name() -> String:
	return "1. Marble Greek & Leaning Pisa"


static func get_tagline() -> String:
	return "Chiseled white-marble Sisyphus in Greek loincloth + tiered Leaning Tower of Pisa third leg"


static func apply_to_player(torso: Node3D, thigh: Node3D, shin: Node3D, foot: Node3D) -> void:
	var mats := _create_materials()
	if torso != null:
		var skin := _prepare_skin_root(torso)
		_build_torso_skin(skin, mats)
	if thigh != null:
		var skin := _prepare_skin_root(thigh)
		_build_thigh_skin(skin, mats)
	if shin != null:
		var skin := _prepare_skin_root(shin)
		_build_shin_skin(skin, mats)
	if foot != null:
		var skin := _prepare_skin_root(foot)
		_build_foot_skin(skin, mats)


static func _prepare_skin_root(parent: Node3D) -> Node3D:
	var existing := parent.get_node_or_null("VisualSkin")
	if existing != null:
		parent.remove_child(existing)
		existing.queue_free()

	for child in parent.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false

	var skin := Node3D.new()
	skin.name = "VisualSkin"
	parent.add_child(skin)
	return skin


static func _create_materials() -> Dictionary:
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.95, 0.92, 0.86, 1.0)
	marble.roughness = 0.28
	marble.metallic = 0.08
	marble.rim_enabled = true
	marble.rim = 0.25
	marble.rim_tint = 0.45

	var marble_shade := StandardMaterial3D.new()
	marble_shade.albedo_color = Color(0.84, 0.80, 0.74, 1.0)
	marble_shade.roughness = 0.44
	marble_shade.metallic = 0.05

	var vein := StandardMaterial3D.new()
	vein.albedo_color = Color(0.24, 0.34, 0.56, 1.0)
	vein.roughness = 0.24
	vein.metallic = 0.14

	var deep_vein := StandardMaterial3D.new()
	deep_vein.albedo_color = Color(0.28, 0.22, 0.48, 1.0)
	deep_vein.roughness = 0.26
	deep_vein.metallic = 0.16

	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.97, 0.95, 0.90, 1.0)
	cloth.roughness = 0.82

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.90, 0.70, 0.22, 1.0)
	gold.metallic = 0.86
	gold.roughness = 0.24

	var laurel := StandardMaterial3D.new()
	laurel.albedo_color = Color(0.84, 0.68, 0.20, 1.0)
	laurel.metallic = 0.78
	laurel.roughness = 0.26

	var eye_glow := StandardMaterial3D.new()
	eye_glow.albedo_color = Color(0.86, 0.96, 1.0, 1.0)
	eye_glow.emission_enabled = true
	eye_glow.emission = Color(0.55, 0.86, 1.0, 1.0)
	eye_glow.emission_energy_multiplier = 2.4

	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.45, 0.25, 0.13, 1.0)
	leather.roughness = 0.72

	var crack := StandardMaterial3D.new()
	crack.albedo_color = Color(0.16, 0.15, 0.15, 1.0)
	crack.roughness = 0.95

	var arch_dark := StandardMaterial3D.new()
	arch_dark.albedo_color = Color(0.44, 0.40, 0.35, 1.0)
	arch_dark.roughness = 0.88

	return {
		"marble": marble,
		"marble_shade": marble_shade,
		"vein": vein,
		"deep_vein": deep_vein,
		"cloth": cloth,
		"gold": gold,
		"laurel": laurel,
		"eye_glow": eye_glow,
		"leather": leather,
		"crack": crack,
		"arch_dark": arch_dark,
	}


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	node_name: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func _make_box(size: Vector3, mat: Material) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	m.material = mat
	return m


static func _make_sphere(radius: float, height: float, mat: Material, radial: int = 16, rings: int = 10) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = radial
	m.rings = rings
	m.material = mat
	return m


static func _make_capsule(radius: float, height: float, mat: Material) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.material = mat
	return m


static func _make_cyl(top_r: float, bottom_r: float, height: float, mat: Material, radial: int = 18) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bottom_r
	m.height = height
	m.radial_segments = radial
	m.material = mat
	return m


static func _make_torus(inner_r: float, outer_r: float, mat: Material, rings: int = 24, ring_segs: int = 10) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner_r
	m.outer_radius = outer_r
	m.rings = rings
	m.ring_segments = ring_segs
	m.material = mat
	return m


static func _make_prism(size: Vector3, mat: Material, left_to_right: float = 0.5) -> PrismMesh:
	var m := PrismMesh.new()
	m.size = size
	m.left_to_right = left_to_right
	m.material = mat
	return m


static func _add_vein_segment(parent: Node3D, p_a: Vector3, p_b: Vector3, radius: float, mat: Material) -> void:
	var delta := p_b - p_a
	var length := delta.length()
	if length < 0.005:
		return
	var up := delta / length
	var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.94 else Vector3.RIGHT
	var x_axis := up.cross(ref).normalized()
	var z_axis := x_axis.cross(up).normalized()

	var mi := MeshInstance3D.new()
	mi.mesh = _make_cyl(radius * 0.92, radius, length + radius * 0.6, mat, 8)
	mi.basis = Basis(x_axis, up, z_axis)
	mi.position = (p_a + p_b) * 0.5
	parent.add_child(mi)


static func _add_helical_veins(
	parent: Node3D,
	y_start: float,
	y_end: float,
	r_start: float,
	r_end: float,
	turns: float,
	start_angle: float,
	steps: int,
	vein_radius: float,
	mat: Material
) -> void:
	var prev_pt := Vector3.ZERO
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var y := lerpf(y_start, y_end, t)
		var r := lerpf(r_start, r_end, t)
		var ang := start_angle + t * turns * TAU
		var pt := Vector3(cos(ang) * r, y, sin(ang) * r)
		if i > 0:
			_add_vein_segment(parent, prev_pt, pt, vein_radius, mat)
			# Small branching vascular fork every few segments
			if i % 4 == 2:
				var branch_ang := ang + 0.32
				var branch_pt := Vector3(cos(branch_ang) * (r + 0.006), y + 0.11, sin(branch_ang) * (r + 0.006))
				_add_vein_segment(parent, pt, branch_pt, vein_radius * 0.62, mat)
		prev_pt = pt


static func _build_torso_skin(root: Node3D, mats: Dictionary) -> void:
	var m_marble: Material = mats["marble"]
	var m_shade: Material = mats["marble_shade"]
	var m_vein: Material = mats["vein"]
	var m_cloth: Material = mats["cloth"]
	var m_gold: Material = mats["gold"]
	var m_laurel: Material = mats["laurel"]
	var m_eye: Material = mats["eye_glow"]
	var m_leather: Material = mats["leather"]

	# Heroic V-taper marble ribcage + tapered waist
	_add_mesh(root, _make_cyl(0.36, 0.25, 0.50, m_marble, 20), Vector3(0.0, 0.09, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.76), "Ribcage")
	_add_mesh(root, _make_cyl(0.25, 0.27, 0.22, m_marble, 18), Vector3(0.0, -0.22, 0.0), Vector3.ZERO, Vector3(1.02, 1.0, 0.80), "PelvisCore")

	# Sculpted Left/Right Pecs & Upper Chest
	for side in [-1.0, 1.0]:
		_add_mesh(root, _make_sphere(0.175, 0.26, m_marble, 16, 10), Vector3(side * 0.165, 0.21, -0.155), Vector3(6.0, -side * 12.0, 0.0), Vector3(1.10, 0.80, 0.68), "Pec")
		# Collarbone ridge
		_add_mesh(root, _make_cyl(0.032, 0.036, 0.24, m_marble, 10), Vector3(side * 0.16, 0.34, -0.13), Vector3(0.0, 0.0, side * 78.0), Vector3.ONE, "Clavicle")
		# Back latissimus wings (+Z)
		_add_mesh(root, _make_sphere(0.17, 0.30, m_marble, 14, 10), Vector3(side * 0.17, 0.15, 0.13), Vector3(-8.0, side * 14.0, side * -12.0), Vector3(1.05, 1.05, 0.65), "Lat")

	# 6-Pack Abs (6 distinct chiseled ab blocks)
	for row in range(3):
		var ab_y := 0.045 - float(row) * 0.095
		var ab_z := -0.20 + float(row) * 0.008
		for side in [-1.0, 1.0]:
			_add_mesh(
				root,
				_make_sphere(0.072, 0.10, m_marble, 12, 8),
				Vector3(side * 0.076, ab_y, ab_z),
				Vector3.ZERO,
				Vector3(1.02, 0.78, 0.56),
				"AbBlock"
			)

	# Oblique muscle ridges on flanks
	for side in [-1.0, 1.0]:
		_add_mesh(root, _make_capsule(0.065, 0.24, m_shade), Vector3(side * 0.24, -0.05, -0.07), Vector3(10.0, 0.0, side * -14.0), Vector3(0.85, 1.0, 0.85), "Oblique")

	# Swirling marble-blue vein ridges across pecs & abs
	for side in [-1.0, 1.0]:
		_add_vein_segment(root, Vector3(side * 0.05, 0.26, -0.23), Vector3(side * 0.18, 0.24, -0.25), 0.014, m_vein)
		_add_vein_segment(root, Vector3(side * 0.18, 0.24, -0.25), Vector3(side * 0.30, 0.28, -0.17), 0.013, m_vein)
		_add_vein_segment(root, Vector3(side * 0.20, 0.14, -0.22), Vector3(side * 0.14, 0.02, -0.23), 0.011, m_vein)

	# Thick Neck & Trapezius slopes
	_add_mesh(root, _make_cyl(0.125, 0.155, 0.20, m_marble, 14), Vector3(0.0, 0.40, -0.01), Vector3.ZERO, Vector3.ONE, "Neck")
	for side in [-1.0, 1.0]:
		_add_mesh(root, _make_cyl(0.09, 0.13, 0.24, m_marble, 12), Vector3(side * 0.18, 0.34, 0.03), Vector3(0.0, 0.0, side * 56.0), Vector3.ONE, "Trap")

	# Boulder Deltoids, Bulging Biceps, Forearms & Clenched Fists + Veins
	for side in [-1.0, 1.0]:
		# Boulder deltoid
		_add_mesh(root, _make_sphere(0.165, 0.29, m_marble, 14, 10), Vector3(side * 0.41, 0.24, -0.01), Vector3(0.0, 0.0, side * -15.0), Vector3(1.05, 0.96, 1.0), "Deltoid")
		# Upper arm + peak bicep
		_add_mesh(root, _make_capsule(0.105, 0.30, m_marble), Vector3(side * 0.46, 0.04, -0.04), Vector3(-14.0, 0.0, side * 12.0), Vector3.ONE, "UpperArm")
		_add_mesh(root, _make_sphere(0.098, 0.16, m_marble, 12, 8), Vector3(side * 0.44, 0.05, -0.10), Vector3.ZERO, Vector3(0.95, 1.10, 0.95), "BicepPeak")
		# Forearm & Fist
		_add_mesh(root, _make_cyl(0.095, 0.068, 0.30, m_marble, 12), Vector3(side * 0.46, -0.17, -0.16), Vector3(-48.0, 0.0, side * -8.0), Vector3.ONE, "Forearm")
		_add_mesh(root, _make_sphere(0.088, 0.16, m_marble, 12, 8), Vector3(side * 0.45, -0.28, -0.28), Vector3.ZERO, Vector3(1.0, 0.95, 1.05), "Fist")
		# Raised bicep & forearm vein ridges
		_add_vein_segment(root, Vector3(side * 0.43, 0.16, -0.12), Vector3(side * 0.46, 0.02, -0.16), 0.014, m_vein)
		_add_vein_segment(root, Vector3(side * 0.46, 0.02, -0.16), Vector3(side * 0.48, -0.12, -0.14), 0.013, m_vein)
		_add_vein_segment(root, Vector3(side * 0.48, -0.12, -0.14), Vector3(side * 0.44, -0.24, -0.24), 0.011, m_vein)

	# Chiseled Greek Bearded Head (-Z forward)
	var head := Node3D.new()
	head.name = "GreekHead"
	head.position = Vector3(0.0, 0.59, -0.02)
	root.add_child(head)

	_add_mesh(head, _make_sphere(0.21, 0.44, m_marble, 18, 12), Vector3.ZERO, Vector3.ZERO, Vector3(0.92, 1.05, 1.02), "Skull")
	# Strong brow ridge & aquiline Greek nose
	_add_mesh(head, _make_box(Vector3(0.22, 0.048, 0.07), m_marble), Vector3(0.0, 0.07, -0.19), Vector3.ZERO, Vector3.ONE, "BrowRidge")
	_add_mesh(head, _make_prism(Vector3(0.052, 0.11, 0.075), m_marble, 0.5), Vector3(0.0, 0.01, -0.22), Vector3(-18.0, 0.0, 0.0), Vector3.ONE, "GreekNose")

	# Heroic Glowing Eyes facing -Z
	for side in [-1.0, 1.0]:
		_add_mesh(head, _make_sphere(0.036, 0.056, m_eye, 10, 8), Vector3(side * 0.072, 0.035, -0.198), Vector3.ZERO, Vector3(1.1, 0.85, 0.7), "GlowingEye")

	# Carved Greek Beard & Curled Mustache
	_add_mesh(head, _make_sphere(0.115, 0.18, m_shade, 14, 10), Vector3(0.0, -0.135, -0.13), Vector3(12.0, 0.0, 0.0), Vector3(1.05, 1.15, 0.90), "BeardCenter")
	for side in [-1.0, 1.0]:
		_add_mesh(head, _make_sphere(0.078, 0.14, m_shade, 10, 8), Vector3(side * 0.092, -0.095, -0.12), Vector3(0.0, side * 16.0, 0.0), Vector3.ONE, "BeardJaw")
		_add_mesh(head, _make_capsule(0.028, 0.09, m_marble), Vector3(side * 0.055, -0.055, -0.20), Vector3(0.0, 0.0, side * 68.0), Vector3.ONE, "Mustache")
	# Beard curl ringlets at chin tip
	for i in range(5):
		var bx := -0.07 + float(i) * 0.035
		_add_mesh(head, _make_sphere(0.032, 0.064, m_marble, 8, 6), Vector3(bx, -0.21, -0.135 + absf(bx) * 0.25), Vector3.ZERO, Vector3.ONE, "BeardCurl")

	# Carved Curly Classical Greek Hair
	var hair_count := 12
	for i in range(hair_count):
		var ang := (float(i) / float(hair_count)) * TAU
		var hx := cos(ang) * 0.185
		var hz := sin(ang) * 0.195
		var hy := 0.11 if hz < -0.06 else 0.05
		_add_mesh(head, _make_sphere(0.075, 0.12, m_shade, 10, 8), Vector3(hx, hy, hz), Vector3.ZERO, Vector3.ONE, "HairCurl")
	# Crown top curls
	for i in range(5):
		var ang := (float(i) / 5.0) * TAU
		_add_mesh(head, _make_sphere(0.08, 0.12, m_shade, 10, 8), Vector3(cos(ang) * 0.09, 0.17, sin(ang) * 0.09), Vector3.ZERO, Vector3.ONE, "TopHairCurl")

	# Golden Laurel Wreath Crown
	_add_mesh(head, _make_torus(0.185, 0.215, m_gold, 24, 8), Vector3(0.0, 0.115, 0.0), Vector3(-12.0, 0.0, 0.0), Vector3(0.95, 1.0, 1.04), "LaurelBand")
	for side: float in [-1.0, 1.0]:
		for i in range(6):
			var t := float(i) / 5.0
			var ang := lerpf(0.25, 2.55, t)
			var lx := side * sin(ang) * 0.205
			var lz := -cos(ang) * 0.215
			var ly := 0.115 + (0.045 - t * 0.025)
			_add_mesh(
				head,
				_make_prism(Vector3(0.042, 0.088, 0.016), m_laurel, 0.5),
				Vector3(lx, ly, lz),
				Vector3(35.0, side * -rad_to_deg(ang), side * 32.0),
				Vector3.ONE,
				"LaurelLeaf"
			)

	# Draped White-and-Gold Pleated Greek Loincloth
	var loincloth := Node3D.new()
	loincloth.name = "GreekLoincloth"
	loincloth.position = Vector3(0.0, -0.24, 0.0)
	root.add_child(loincloth)

	# Golden meander trim belt
	_add_mesh(loincloth, _make_cyl(0.285, 0.295, 0.09, m_gold, 20), Vector3.ZERO, Vector3.ZERO, Vector3(1.04, 1.0, 0.84), "GoldBelt")
	for i in range(8):
		var ang := (float(i) / 8.0) * TAU
		_add_mesh(
			loincloth,
			_make_box(Vector3(0.065, 0.065, 0.028), m_cloth),
			Vector3(cos(ang) * 0.295, 0.0, sin(ang) * 0.245),
			Vector3(0.0, -rad_to_deg(ang) + 90.0, 0.0),
			Vector3.ONE,
			"MeanderPlate"
		)

	# Front & Back Pleated Loincloth Panels with Gold Hem
	for dir_z in [-1.0, 1.0]:
		_add_mesh(loincloth, _make_box(Vector3(0.32, 0.34, 0.045), m_cloth), Vector3(0.0, -0.17, dir_z * 0.22), Vector3(dir_z * 8.0, 0.0, 0.0), Vector3.ONE, "ClothPanel")
		_add_mesh(loincloth, _make_box(Vector3(0.325, 0.04, 0.052), m_gold), Vector3(0.0, -0.33, dir_z * 0.24), Vector3(dir_z * 8.0, 0.0, 0.0), Vector3.ONE, "ClothGoldHem")
		# Vertical pleats
		for p in range(-1, 2):
			_add_mesh(loincloth, _make_prism(Vector3(0.065, 0.32, 0.035), m_cloth, 0.5), Vector3(float(p) * 0.09, -0.17, dir_z * 0.245), Vector3(dir_z * 8.0 + (90.0 if dir_z < 0.0 else -90.0), 0.0, 0.0), Vector3(1.0, 0.6, 1.0), "Pleat")

	# Side hip drapes
	for side in [-1.0, 1.0]:
		_add_mesh(loincloth, _make_box(Vector3(0.045, 0.24, 0.28), m_cloth), Vector3(side * 0.28, -0.12, 0.0), Vector3(0.0, 0.0, side * -10.0), Vector3.ONE, "HipDrape")

	# Two Muscular Stubby Normal Legs at (±0.22, -0.46, 0) with Sandals
	for side in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "StubbyLeg"
		leg.position = Vector3(side * 0.22, -0.46, 0.0)
		root.add_child(leg)

		# Sculpted quad + calf + calf vein
		_add_mesh(leg, _make_capsule(0.11, 0.26, m_marble), Vector3(0.0, 0.05, -0.01), Vector3.ZERO, Vector3(1.0, 1.0, 1.08), "Quad")
		_add_mesh(leg, _make_sphere(0.092, 0.16, m_marble, 12, 8), Vector3(0.0, -0.05, 0.045), Vector3.ZERO, Vector3.ONE, "Calf")
		_add_vein_segment(leg, Vector3(side * 0.03, 0.08, -0.09), Vector3(side * 0.04, -0.09, -0.07), 0.011, m_vein)
		_add_vein_segment(leg, Vector3(0.0, -0.01, 0.12), Vector3(side * 0.02, -0.11, 0.10), 0.010, m_vein)

		# Greek Leather Sandal
		_add_mesh(leg, _make_box(Vector3(0.16, 0.045, 0.24), m_leather), Vector3(0.0, -0.16, -0.03), Vector3.ZERO, Vector3.ONE, "SandalSole")
		_add_mesh(leg, _make_torus(0.07, 0.088, m_leather, 14, 6), Vector3(0.0, -0.10, 0.0), Vector3.ZERO, Vector3.ONE, "SandalStrap")
		_add_mesh(leg, _make_box(Vector3(0.14, 0.028, 0.04), m_leather), Vector3(0.0, -0.125, -0.08), Vector3.ZERO, Vector3.ONE, "ToeStrap")
		_add_mesh(leg, _make_box(Vector3(0.04, 0.04, 0.02), m_gold), Vector3(0.0, -0.10, -0.085), Vector3.ZERO, Vector3.ONE, "SandalBuckle")


static func _build_thigh_skin(root: Node3D, mats: Dictionary) -> void:
	var m_marble: Material = mats["marble"]
	var m_shade: Material = mats["marble_shade"]
	var m_vein: Material = mats["vein"]
	var m_deep_vein: Material = mats["deep_vein"]
	var m_gold: Material = mats["gold"]

	# Thick cylindrical marble-veined shaft tapering outward along +Y (len 1.28, r 0.40)
	_add_mesh(root, _make_cyl(0.425, 0.355, 1.14, m_marble, 24), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "MarbleThighShaft")
	_add_mesh(root, _make_sphere(0.355, 0.26, m_marble, 20, 10), Vector3(0.0, -0.52, 0.0), Vector3.ZERO, Vector3.ONE, "HipCap")
	_add_mesh(root, _make_sphere(0.42, 0.28, m_marble, 20, 10), Vector3(0.0, 0.52, 0.0), Vector3.ZERO, Vector3.ONE, "KneeCap")

	# Classical fluted muscle/column ribs along thigh
	var flute_count := 8
	for i in range(flute_count):
		var ang := (float(i) / float(flute_count)) * TAU
		_add_mesh(
			root,
			_make_cyl(0.055, 0.045, 0.92, m_shade, 10),
			Vector3(cos(ang) * 0.37, 0.0, sin(ang) * 0.37),
			Vector3(0.0, 0.0, 0.0),
			Vector3.ONE,
			"ThighFlute"
		)

	# Golden Greco-Roman hip cuff ring at hip end (-Y)
	_add_mesh(root, _make_cyl(0.385, 0.385, 0.13, m_gold, 24), Vector3(0.0, -0.49, 0.0), Vector3.ZERO, Vector3.ONE, "HipGoldCuff")
	_add_mesh(root, _make_torus(0.34, 0.42, m_gold, 24, 10), Vector3(0.0, -0.42, 0.0), Vector3.ZERO, Vector3.ONE, "HipGoldRimTop")
	_add_mesh(root, _make_torus(0.33, 0.41, m_gold, 24, 10), Vector3(0.0, -0.56, 0.0), Vector3.ZERO, Vector3.ONE, "HipGoldRimBot")
	for i in range(8):
		var ang := (float(i) / 8.0) * TAU
		_add_mesh(root, _make_sphere(0.032, 0.055, m_marble, 8, 6), Vector3(cos(ang) * 0.405, -0.49, sin(ang) * 0.405), Vector3.ZERO, Vector3.ONE, "CuffBoss")

	# Bold helical dark-blue/purple marble veins wrapping the shaft
	_add_helical_veins(root, -0.42, 0.50, 0.375, 0.435, 1.35, 0.2, 18, 0.025, m_vein)
	_add_helical_veins(root, -0.38, 0.52, 0.380, 0.435, -1.15, 2.4, 16, 0.021, m_deep_vein)
	_add_helical_veins(root, -0.25, 0.48, 0.390, 0.435, 0.90, 4.1, 14, 0.018, m_vein)


static func _build_shin_skin(root: Node3D, mats: Dictionary) -> void:
	var m_marble: Material = mats["marble"]
	var m_shade: Material = mats["marble_shade"]
	var m_vein: Material = mats["vein"]
	var m_deep_vein: Material = mats["deep_vein"]
	var m_gold: Material = mats["gold"]
	var m_crack: Material = mats["crack"]
	var m_arch_dark: Material = mats["arch_dark"]

	# Leaning Tower of Pisa architectural shaft along local +Y (len 1.58, r 0.46)
	# 4 stacked tiered circular colonnade levels, slightly tilted/offset for Pisa silhouette
	var tier_count := 4
	var tier_ys := [-0.52, -0.17, 0.18, 0.53]
	var tier_radii := [0.465, 0.448, 0.430, 0.410]
	var pillar_counts := [12, 12, 10, 10]

	for t_idx in range(tier_count):
		var tier := Node3D.new()
		tier.name = "PisaTier_%d" % t_idx
		# Progressive Pisa lean offset & slight tilt!
		var lean_x := -0.025 + float(t_idx) * 0.028
		var lean_z := -0.012 + float(t_idx) * 0.014
		tier.position = Vector3(lean_x, tier_ys[t_idx], lean_z)
		tier.rotation_degrees = Vector3(1.6, 0.0, -3.2)
		root.add_child(tier)

		var r: float = tier_radii[t_idx]
		var inner_r: float = r - 0.085
		var p_count: int = pillar_counts[t_idx]

		# Recessed dark travertine inner arcade drum
		_add_mesh(tier, _make_cyl(inner_r, inner_r + 0.01, 0.28, m_arch_dark, 20), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "ArcadeDrum")

		# Bottom & top marble cornice rings + subtle gold accent trim on alternating tiers
		_add_mesh(tier, _make_cyl(r + 0.015, r + 0.015, 0.055, m_marble, 24), Vector3(0.0, -0.14, 0.0), Vector3.ZERO, Vector3.ONE, "BaseCornice")
		_add_mesh(tier, _make_cyl(r + 0.02, r + 0.01, 0.06, m_marble, 24), Vector3(0.0, 0.145, 0.0), Vector3.ZERO, Vector3.ONE, "TopCornice")
		_add_mesh(tier, _make_torus(r - 0.025, r + 0.032, m_shade if t_idx % 2 == 0 else m_gold, 24, 8), Vector3(0.0, 0.17, 0.0), Vector3.ZERO, Vector3.ONE, "CorniceRim")

		# Colonnade ring of miniature marble pillars & arch caps
		for p_i in range(p_count):
			var ang := (float(p_i) / float(p_count)) * TAU + float(t_idx) * 0.16
			var px := cos(ang) * (r - 0.022)
			var pz := sin(ang) * (r - 0.022)
			_add_mesh(tier, _make_cyl(0.026, 0.031, 0.24, m_marble, 10), Vector3(px, 0.0, pz), Vector3.ZERO, Vector3.ONE, "Colonnette")
			# Mini capital & arch lintel bridge
			_add_mesh(tier, _make_box(Vector3(0.072, 0.035, 0.065), m_shade), Vector3(px, 0.115, pz), Vector3(0.0, -rad_to_deg(ang), 0.0), Vector3.ONE, "ArchCapital")

	# Cracked stone fracture seam across the middle of the shin tower
	var crack_grp := Node3D.new()
	crack_grp.name = "FractureSeam"
	crack_grp.position = Vector3(0.01, 0.01, 0.0)
	root.add_child(crack_grp)

	_add_mesh(crack_grp, _make_torus(0.39, 0.455, m_crack, 24, 7), Vector3.ZERO, Vector3(11.0, 0.0, -9.0), Vector3(1.03, 0.45, 1.03), "CrackRing")
	for c_i in range(7):
		var ang := (float(c_i) / 7.0) * TAU
		_add_mesh(
			crack_grp,
			_make_prism(Vector3(0.09, 0.075, 0.09), m_crack, 0.4),
			Vector3(cos(ang) * 0.435, sin(ang * 2.0) * 0.04, sin(ang) * 0.435),
			Vector3(25.0 * sin(ang), -rad_to_deg(ang), 18.0),
			Vector3.ONE,
			"FractureNotch"
		)

	# Thick raised twisting marble veins snaking up the Pisa shin
	_add_helical_veins(root, -0.62, 0.62, 0.46, 0.42, 1.5, 0.6, 20, 0.026, m_vein)
	_add_helical_veins(root, -0.58, 0.60, 0.465, 0.415, -1.25, 3.6, 18, 0.022, m_deep_vein)


static func _build_foot_skin(root: Node3D, mats: Dictionary) -> void:
	var m_marble: Material = mats["marble"]
	var m_shade: Material = mats["marble_shade"]
	var m_vein: Material = mats["vein"]
	var m_gold: Material = mats["gold"]
	var m_arch_dark: Material = mats["arch_dark"]

	# GiantFoot: +Z toward tip, bounding volume ~ 0.90 x 0.62 x 1.10
	# Colossal marble-veined plinth base
	_add_mesh(root, _make_box(Vector3(0.84, 0.24, 0.92), m_marble), Vector3(0.0, -0.15, -0.05), Vector3.ZERO, Vector3.ONE, "MarbleFootBase")
	_add_mesh(root, _make_box(Vector3(0.90, 0.08, 0.98), m_shade), Vector3(0.0, -0.26, -0.05), Vector3.ZERO, Vector3.ONE, "BaseStepRim")
	_add_mesh(root, _make_box(Vector3(0.76, 0.14, 0.78), m_marble), Vector3(0.0, 0.01, -0.08), Vector3.ZERO, Vector3.ONE, "InstepBlock")

	# Iconic Pisa Belfry-Cap with miniature arched crown ring at ankle/heel
	var belfry := Node3D.new()
	belfry.name = "PisaBelfryCap"
	belfry.position = Vector3(0.0, 0.16, -0.16)
	belfry.rotation_degrees = Vector3(2.0, 0.0, -3.5)
	root.add_child(belfry)

	_add_mesh(belfry, _make_cyl(0.31, 0.36, 0.24, m_arch_dark, 18), Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "BelfryCore")
	_add_mesh(belfry, _make_cyl(0.38, 0.39, 0.055, m_marble, 20), Vector3(0.0, -0.11, 0.0), Vector3.ZERO, Vector3.ONE, "BelfryBaseRing")
	_add_mesh(belfry, _make_cyl(0.37, 0.35, 0.055, m_marble, 20), Vector3(0.0, 0.12, 0.0), Vector3.ZERO, Vector3.ONE, "BelfryCrownRing")
	_add_mesh(belfry, _make_torus(0.32, 0.39, m_gold, 20, 8), Vector3(0.0, 0.15, 0.0), Vector3.ZERO, Vector3.ONE, "BelfryGoldCrown")

	for i in range(8):
		var ang := (float(i) / 8.0) * TAU
		var bx := cos(ang) * 0.34
		var bz := sin(ang) * 0.34
		_add_mesh(belfry, _make_cyl(0.025, 0.028, 0.21, m_marble, 10), Vector3(bx, 0.0, bz), Vector3.ZERO, Vector3.ONE, "BelfryPillar")
		_add_mesh(belfry, _make_box(Vector3(0.08, 0.032, 0.06), m_shade), Vector3(bx, 0.095, bz), Vector3(0.0, -rad_to_deg(ang), 0.0), Vector3.ONE, "BelfryArch")

	# Miniature golden Pisa bell inside the belfry crown
	_add_mesh(belfry, _make_cyl(0.055, 0.11, 0.14, m_gold, 14), Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3.ONE, "MiniPisaBell")

	# Marble veins across the foot instep
	_add_vein_segment(root, Vector3(-0.18, 0.10, -0.05), Vector3(-0.24, 0.02, 0.36), 0.022, m_vein)
	_add_vein_segment(root, Vector3(0.04, 0.11, -0.02), Vector3(0.02, 0.0, 0.38), 0.020, m_vein)
	_add_vein_segment(root, Vector3(0.20, 0.08, -0.08), Vector3(0.28, -0.02, 0.32), 0.018, m_vein)

	# 5 Oversized Sculpted Marble Toes protruding at +Z
	var toe_xs := [-0.31, -0.14, 0.03, 0.19, 0.33]
	var toe_radii := [0.125, 0.098, 0.090, 0.080, 0.068]
	var toe_zs := [0.47, 0.49, 0.48, 0.45, 0.41]

	for i in range(5):
		var tx: float = toe_xs[i]
		var tr: float = toe_radii[i]
		var tz: float = toe_zs[i]
		var ty: float = -0.16 + (0.02 if i == 0 else 0.0)

		var toe := Node3D.new()
		toe.name = "MarbleToe_%d" % i
		toe.position = Vector3(tx, ty, tz)
		root.add_child(toe)

		# Sculpted marble toe phalanx
		_add_mesh(toe, _make_capsule(tr, tr * 2.1, m_marble), Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3(0.95, 1.15, 0.88), "ToePhalanx")
		# Carved marble toenail plate on top of tip
		_add_mesh(toe, _make_box(Vector3(tr * 1.15, tr * 0.24, tr * 0.95), m_shade), Vector3(0.0, tr * 0.72, tr * 0.48), Vector3(10.0, 0.0, 0.0), Vector3.ONE, "Toenail")
		if i == 0:
			# Extra heroic marble vein on the giant big toe
			_add_vein_segment(toe, Vector3(-0.04, tr * 0.7, -0.04), Vector3(-0.02, tr * 0.82, 0.08), 0.013, m_vein)
