extends RefCounted


static func get_display_name() -> String:
	return "2. Ultra-Veiny Olympian Titan"


static func get_tagline() -> String:
	return "Oil-glistening bronze bodybuilder Sisyphus + hyper-vascular Pisa shaft third leg"


static func apply_to_player(torso: Node3D, thigh: Node3D, shin: Node3D, foot: Node3D) -> void:
	var mats := _create_materials()
	if torso != null:
		var torso_skin := _prepare_visual_skin(torso)
		_build_torso_skin(torso_skin, mats)
	if thigh != null:
		var thigh_skin := _prepare_visual_skin(thigh)
		_build_thigh_skin(thigh_skin, mats)
	if shin != null:
		var shin_skin := _prepare_visual_skin(shin)
		_build_shin_skin(shin_skin, mats)
	if foot != null:
		var foot_skin := _prepare_visual_skin(foot)
		_build_foot_skin(foot_skin, mats)


static func _prepare_visual_skin(part: Node3D) -> Node3D:
	var existing := part.get_node_or_null("VisualSkin")
	if existing != null:
		part.remove_child(existing)
		existing.queue_free()

	for child in part.get_children():
		if child is MeshInstance3D:
			child.visible = false

	var skin := Node3D.new()
	skin.name = "VisualSkin"
	part.add_child(skin)
	return skin


static func _create_materials() -> Dictionary:
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.69, 0.42, 0.23, 1.0)
	bronze.roughness = 0.25
	bronze.metallic = 0.1
	bronze.clearcoat_enabled = true
	bronze.clearcoat = 0.72
	bronze.clearcoat_roughness = 0.16

	var bronze_deep := StandardMaterial3D.new()
	bronze_deep.albedo_color = Color(0.58, 0.34, 0.18, 1.0)
	bronze_deep.roughness = 0.25
	bronze_deep.metallic = 0.1
	bronze_deep.clearcoat_enabled = true
	bronze_deep.clearcoat = 0.65
	bronze_deep.clearcoat_roughness = 0.18

	var vein := StandardMaterial3D.new()
	vein.albedo_color = Color(0.24, 0.17, 0.48, 1.0)
	vein.roughness = 0.28
	vein.metallic = 0.08
	vein.clearcoat_enabled = true
	vein.clearcoat = 0.45
	vein.clearcoat_roughness = 0.22

	var vein_deep := StandardMaterial3D.new()
	vein_deep.albedo_color = Color(0.32, 0.14, 0.38, 1.0)
	vein_deep.roughness = 0.30
	vein_deep.metallic = 0.08

	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(0.14, 0.10, 0.08, 1.0)
	hair.roughness = 0.72

	var olive_leaf := StandardMaterial3D.new()
	olive_leaf.albedo_color = Color(0.31, 0.48, 0.19, 1.0)
	olive_leaf.roughness = 0.55

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.88, 0.69, 0.22, 1.0)
	gold.roughness = 0.28
	gold.metallic = 0.78

	var ivory := StandardMaterial3D.new()
	ivory.albedo_color = Color(0.96, 0.94, 0.87, 1.0)
	ivory.roughness = 0.74

	var crimson := StandardMaterial3D.new()
	crimson.albedo_color = Color(0.74, 0.12, 0.14, 1.0)
	crimson.roughness = 0.64

	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.36, 0.21, 0.11, 1.0)
	leather.roughness = 0.68

	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.91, 0.87, 0.78, 1.0)
	marble.roughness = 0.62

	var marble_shadow := StandardMaterial3D.new()
	marble_shadow.albedo_color = Color(0.34, 0.29, 0.25, 1.0)
	marble_shadow.roughness = 0.88

	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.54, 0.35, 0.18, 1.0)
	wood.roughness = 0.84

	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color(0.75, 0.63, 0.40, 1.0)
	rope.roughness = 0.88

	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color(0.98, 0.97, 0.94, 1.0)
	eye_white.roughness = 0.25

	var pupil := StandardMaterial3D.new()
	pupil.albedo_color = Color(0.06, 0.06, 0.08, 1.0)
	pupil.roughness = 0.15

	var toenail := StandardMaterial3D.new()
	toenail.albedo_color = Color(0.94, 0.89, 0.80, 1.0)
	toenail.roughness = 0.35

	return {
		"bronze": bronze,
		"bronze_deep": bronze_deep,
		"vein": vein,
		"vein_deep": vein_deep,
		"hair": hair,
		"olive": olive_leaf,
		"gold": gold,
		"ivory": ivory,
		"crimson": crimson,
		"leather": leather,
		"marble": marble,
		"marble_shadow": marble_shadow,
		"wood": wood,
		"rope": rope,
		"eye_white": eye_white,
		"pupil": pupil,
		"toenail": toenail,
	}


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_vec: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale_vec
	parent.add_child(mi)
	return mi


static func _sphere(radius: float, mat: Material, segs: int = 16, rings: int = 10) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = segs
	m.rings = rings
	m.material = mat
	return m


static func _cyl(top_r: float, bot_r: float, h: float, mat: Material, segs: int = 16) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = segs
	m.material = mat
	return m


static func _capsule(r: float, h: float, mat: Material, segs: int = 14) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = segs
	m.material = mat
	return m


static func _box(sz: Vector3, mat: Material) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = sz
	m.material = mat
	return m


static func _torus(inner_r: float, outer_r: float, mat: Material, rings: int = 24, ring_segs: int = 10) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner_r
	m.outer_radius = outer_r
	m.rings = rings
	m.ring_segments = ring_segs
	m.material = mat
	return m


static func _add_vein_path(parent: Node3D, points: Array, radius: float, mat: Material) -> void:
	if points.size() < 2:
		return
	var joint_mesh := _sphere(radius * 1.06, mat, 8, 6)
	for i in range(points.size() - 1):
		var p0: Vector3 = points[i]
		var p1: Vector3 = points[i + 1]
		var delta := p1 - p0
		var seg_len := delta.length()
		if seg_len < 0.002:
			continue
		var up := delta / seg_len
		var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.92 else Vector3.RIGHT
		var x_axis := up.cross(ref).normalized()
		var z_axis := x_axis.cross(up).normalized()
		var seg := MeshInstance3D.new()
		seg.mesh = _cyl(radius * 0.95, radius, seg_len, mat, 8)
		seg.transform = Transform3D(Basis(x_axis, up, z_axis), (p0 + p1) * 0.5)
		parent.add_child(seg)
		if i > 0:
			_add_mesh(parent, joint_mesh, p0)


static func _add_helix_vein(
	parent: Node3D,
	y_start: float,
	y_end: float,
	radius_profile_fn: Callable,
	angle_start: float,
	turns: float,
	steps: int,
	vein_r: float,
	wobble_amp: float,
	mat: Material
) -> void:
	var pts: Array = []
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var y := lerpf(y_start, y_end, t)
		var ang := angle_start + turns * TAU * t + sin(t * 17.0 + angle_start) * wobble_amp
		var rad: float = radius_profile_fn.call(t, ang)
		pts.append(Vector3(cos(ang) * rad, y, sin(ang) * rad))
	_add_vein_path(parent, pts, vein_r, mat)


static func _build_torso_skin(root: Node3D, mats: Dictionary) -> void:
	var bronze: Material = mats["bronze"]
	var bronze_deep: Material = mats["bronze_deep"]
	var vein: Material = mats["vein"]
	var vein_deep: Material = mats["vein_deep"]
	var hair: Material = mats["hair"]
	var olive: Material = mats["olive"]
	var gold: Material = mats["gold"]
	var ivory: Material = mats["ivory"]
	var crimson: Material = mats["crimson"]
	var leather: Material = mats["leather"]

	# V-tapered Olympian core
	_add_mesh(root, _cyl(0.36, 0.24, 0.66, bronze, 18), Vector3(0.0, 0.04, 0.0))
	# Broad upper back / lats wing flare
	for s in [-1.0, 1.0]:
		_add_mesh(
			root,
			_sphere(0.24, bronze_deep, 14, 10),
			Vector3(s * 0.22, 0.16, 0.10),
			Vector3(0.0, 0.0, s * -16.0),
			Vector3(0.95, 1.25, 0.72)
		)
	# Bull neck & mountain traps
	_add_mesh(root, _cyl(0.14, 0.17, 0.24, bronze, 14), Vector3(0.0, 0.42, 0.0))
	for s in [-1.0, 1.0]:
		_add_mesh(
			root,
			_capsule(0.11, 0.34, bronze, 12),
			Vector3(s * 0.19, 0.36, 0.03),
			Vector3(8.0, 0.0, s * 56.0)
		)

	# Colossal inflated pecs (multi-layered for absurd Greek hero shelf)
	for s in [-1.0, 1.0]:
		_add_mesh(
			root,
			_sphere(0.19, bronze, 16, 12),
			Vector3(s * 0.17, 0.19, -0.21),
			Vector3(-8.0, s * 14.0, 0.0),
			Vector3(1.12, 0.88, 0.76)
		)
		_add_mesh(
			root,
			_sphere(0.11, bronze_deep, 12, 8),
			Vector3(s * 0.19, 0.26, -0.22),
			Vector3.ZERO,
			Vector3(1.15, 0.65, 0.62)
		)

	# Deeply carved 8-pack abs + thick obliques
	for row in range(4):
		var ab_y := 0.035 - float(row) * 0.088
		var ab_z := -0.235 + float(row) * 0.010
		var ab_w := 0.082 - float(row) * 0.005
		for s in [-1.0, 1.0]:
			_add_mesh(
				root,
				_sphere(0.068, bronze, 12, 8),
				Vector3(s * ab_w, ab_y, ab_z),
				Vector3.ZERO,
				Vector3(1.02, 0.66, 0.65)
			)
	for s in [-1.0, 1.0]:
		_add_mesh(
			root,
			_capsule(0.085, 0.30, bronze_deep, 10),
			Vector3(s * 0.22, -0.09, -0.11),
			Vector3(10.0, 0.0, s * -12.0)
		)

	# Monstrous shoulders, biceps, triceps, forearms & clenched fists
	for s in [-1.0, 1.0]:
		# Tri-head cannonball deltoid
		_add_mesh(root, _sphere(0.16, bronze, 14, 10), Vector3(s * 0.41, 0.26, -0.02))
		_add_mesh(root, _sphere(0.125, bronze_deep, 12, 8), Vector3(s * 0.37, 0.24, -0.11))
		_add_mesh(root, _sphere(0.125, bronze_deep, 12, 8), Vector3(s * 0.38, 0.25, 0.08))
		# Upper arm + peaking bicep + horseshoe tricep
		_add_mesh(
			root,
			_capsule(0.115, 0.30, bronze, 12),
			Vector3(s * 0.46, 0.09, -0.05),
			Vector3(18.0, 0.0, s * 20.0)
		)
		_add_mesh(
			root,
			_sphere(0.11, bronze, 12, 10),
			Vector3(s * 0.44, 0.08, -0.12),
			Vector3.ZERO,
			Vector3(0.9, 1.25, 1.05)
		)
		_add_mesh(
			root,
			_sphere(0.095, bronze_deep, 10, 8),
			Vector3(s * 0.49, 0.10, 0.03),
			Vector3.ZERO,
			Vector3(0.85, 1.3, 0.95)
		)
		# Popeye forearm + fist
		_add_mesh(
			root,
			_cyl(0.105, 0.072, 0.28, bronze, 12),
			Vector3(s * 0.46, -0.09, -0.20),
			Vector3(62.0, s * -16.0, 0.0)
		)
		_add_mesh(root, _sphere(0.082, bronze_deep, 10, 8), Vector3(s * 0.43, -0.19, -0.32))

	# EXTREME VASCULARITY across torso, pecs, traps, delts, biceps, forearms & abs
	for s in [-1.0, 1.0]:
		# Giant pec lightning veins
		_add_vein_path(root, [
			Vector3(s * 0.03, 0.16, -0.28),
			Vector3(s * 0.11, 0.22, -0.33),
			Vector3(s * 0.21, 0.19, -0.34),
			Vector3(s * 0.30, 0.25, -0.26),
			Vector3(s * 0.39, 0.28, -0.14),
		], 0.015, vein)
		_add_vein_path(root, [
			Vector3(s * 0.14, 0.21, -0.33),
			Vector3(s * 0.18, 0.12, -0.31),
			Vector3(s * 0.26, 0.10, -0.26),
		], 0.011, vein_deep)
		# Trap & neck cords
		_add_vein_path(root, [
			Vector3(s * 0.08, 0.48, -0.06),
			Vector3(s * 0.15, 0.41, -0.04),
			Vector3(s * 0.25, 0.34, -0.05),
			Vector3(s * 0.38, 0.32, -0.03),
		], 0.013, vein)
		# Delt + bicep garden-hose vein down to forearm
		_add_vein_path(root, [
			Vector3(s * 0.39, 0.31, -0.15),
			Vector3(s * 0.47, 0.22, -0.14),
			Vector3(s * 0.44, 0.11, -0.21),
			Vector3(s * 0.49, 0.01, -0.16),
			Vector3(s * 0.45, -0.08, -0.28),
			Vector3(s * 0.43, -0.16, -0.32),
		], 0.016, vein)
		_add_vein_path(root, [
			Vector3(s * 0.46, 0.14, -0.19),
			Vector3(s * 0.54, 0.06, -0.11),
			Vector3(s * 0.52, -0.06, -0.22),
		], 0.011, vein_deep)
		# Ab & oblique veins
		_add_vein_path(root, [
			Vector3(s * 0.23, 0.04, -0.17),
			Vector3(s * 0.16, -0.03, -0.26),
			Vector3(s * 0.19, -0.12, -0.23),
			Vector3(s * 0.11, -0.20, -0.25),
		], 0.012, vein)

	# Heroic fierce Greek Olympian head, curls, beard, and olive-branch headband
	var head := Node3D.new()
	head.name = "OlympianHead"
	head.position = Vector3(0.0, 0.62, -0.02)
	root.add_child(head)

	_add_mesh(head, _sphere(0.22, bronze, 16, 12), Vector3.ZERO, Vector3.ZERO, Vector3(0.95, 1.08, 1.0))
	# Chiseled jaw & brow ridge
	_add_mesh(head, _box(Vector3(0.22, 0.14, 0.18), bronze_deep), Vector3(0.0, -0.10, -0.09))
	_add_mesh(head, _box(Vector3(0.26, 0.055, 0.12), bronze_deep), Vector3(0.0, 0.09, -0.17))
	# Aquiline nose
	_add_mesh(head, _box(Vector3(0.055, 0.11, 0.09), bronze), Vector3(0.0, 0.01, -0.22), Vector3(-16.0, 0.0, 0.0))
	# Fierce eyes + furrowed brows
	for s in [-1.0, 1.0]:
		_add_mesh(head, _sphere(0.042, mats["eye_white"], 10, 8), Vector3(s * 0.082, 0.045, -0.195))
		_add_mesh(head, _sphere(0.022, mats["pupil"], 8, 6), Vector3(s * 0.082, 0.042, -0.228))
		_add_mesh(
			head,
			_box(Vector3(0.095, 0.028, 0.04), hair),
			Vector3(s * 0.08, 0.095, -0.22),
			Vector3(0.0, 0.0, s * -18.0)
		)
	# Temple rage veins on forehead
	for s in [-1.0, 1.0]:
		_add_vein_path(head, [
			Vector3(s * 0.05, 0.11, -0.21),
			Vector3(s * 0.10, 0.15, -0.19),
			Vector3(s * 0.14, 0.10, -0.17),
		], 0.009, vein)

	# Thick sculpted Greek curls
	var curl_mesh := _sphere(0.072, hair, 10, 8)
	for i in range(11):
		var ang := lerpf(-2.45, 2.45, float(i) / 10.0)
		_add_mesh(head, curl_mesh, Vector3(sin(ang) * 0.19, 0.17 + cos(ang * 2.0) * 0.03, cos(ang) * 0.18 + 0.02))
	for i in range(7):
		var ang2 := lerpf(-1.9, 1.9, float(i) / 6.0)
		_add_mesh(head, _sphere(0.068, hair, 10, 8), Vector3(sin(ang2) * 0.14, 0.23, cos(ang2) * 0.14 + 0.03))
	for s in [-1.0, 1.0]:
		_add_mesh(head, _sphere(0.065, hair, 10, 8), Vector3(s * 0.20, 0.06, 0.04))
		_add_mesh(head, _sphere(0.072, hair, 10, 8), Vector3(s * 0.15, 0.02, 0.16))
	_add_mesh(head, _sphere(0.095, hair, 10, 8), Vector3(0.0, 0.04, 0.19))

	# Flowing sculpted Greek beard + mustache
	for s in [-1.0, 1.0]:
		_add_mesh(
			head,
			_capsule(0.042, 0.13, hair, 8),
			Vector3(s * 0.07, -0.055, -0.20),
			Vector3(0.0, 0.0, s * 64.0)
		)
		_add_mesh(head, _sphere(0.075, hair, 10, 8), Vector3(s * 0.085, -0.14, -0.14))
	_add_mesh(
		head,
		_cyl(0.11, 0.045, 0.20, hair, 12),
		Vector3(0.0, -0.21, -0.15),
		Vector3(-14.0, 0.0, 0.0)
	)
	_add_mesh(head, _sphere(0.075, hair, 10, 8), Vector3(0.0, -0.30, -0.17))

	# Olive-branch laurel headband
	_add_mesh(head, _torus(0.205, 0.235, gold, 24, 8), Vector3(0.0, 0.14, 0.0), Vector3(10.0, 0.0, 0.0))
	var leaf_mesh := _sphere(0.036, olive, 8, 6)
	for i in range(12):
		var t := float(i) / 11.0
		var a := lerpf(-2.1, 2.1, t)
		if absf(a) < 0.28:
			continue
		var lx := sin(a) * 0.225
		var lz := -cos(a) * 0.225
		_add_mesh(
			head,
			leaf_mesh,
			Vector3(lx, 0.16, lz),
			Vector3(18.0, rad_to_deg(-a), 25.0 * signf(a)),
			Vector3(0.65, 1.45, 0.35)
		)

	# Crisp ivory draped Greek loincloth + crimson sash belt + hanging linen folds
	_add_mesh(root, _cyl(0.255, 0.275, 0.19, ivory, 18), Vector3(0.0, -0.31, 0.0))
	_add_mesh(root, _cyl(0.268, 0.268, 0.075, crimson, 18), Vector3(0.0, -0.23, 0.0))
	_add_mesh(root, _torus(0.245, 0.282, gold, 20, 8), Vector3(0.0, -0.23, 0.0))
	# Crimson sash knot & hanging tail on hip
	_add_mesh(root, _sphere(0.06, crimson, 10, 8), Vector3(0.26, -0.23, -0.07))
	_add_mesh(root, _box(Vector3(0.075, 0.22, 0.03), crimson), Vector3(0.27, -0.35, -0.07), Vector3(0.0, 0.0, -10.0))
	# Front & back pleated ivory linen folds
	for z_dir in [-1.0, 1.0]:
		for pleat in [-1, 0, 1]:
			_add_mesh(
				root,
				_box(Vector3(0.11, 0.26, 0.045), ivory),
				Vector3(float(pleat) * 0.085, -0.41, z_dir * (0.255 + (0.018 if pleat == 0 else 0.0))),
				Vector3(z_dir * -8.0, 0.0, float(pleat) * 4.0)
			)
		_add_mesh(
			root,
			_box(Vector3(0.29, 0.032, 0.052), gold),
			Vector3(0.0, -0.52, z_dir * 0.275),
			Vector3(z_dir * -8.0, 0.0, 0.0)
		)

	# Two jacked stubby normal legs at (±0.22, -0.46, 0) with giant quads, veiny calves & laced Greek sandals
	for s in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "StubbyOlympianLeg_%s" % ("L" if s < 0.0 else "R")
		leg.position = Vector3(s * 0.22, -0.46, 0.0)
		root.add_child(leg)

		# Giant quad & ham
		_add_mesh(leg, _capsule(0.118, 0.26, bronze, 12), Vector3(0.0, 0.05, 0.0))
		_add_mesh(leg, _sphere(0.115, bronze, 12, 8), Vector3(s * 0.025, 0.06, -0.05), Vector3.ZERO, Vector3(0.95, 1.28, 1.0))
		# Veiny calf
		_add_mesh(leg, _sphere(0.095, bronze_deep, 12, 8), Vector3(0.0, -0.10, 0.045), Vector3.ZERO, Vector3(0.92, 1.22, 0.96))
		_add_vein_path(leg, [
			Vector3(0.0, 0.14, -0.13),
			Vector3(s * 0.04, 0.05, -0.155),
			Vector3(0.01, -0.04, -0.12),
			Vector3(s * -0.03, -0.13, -0.10),
		], 0.011, vein)

		# Laced Greek gladiator sandal
		_add_mesh(leg, _box(Vector3(0.16, 0.05, 0.24), leather), Vector3(0.0, -0.22, -0.03))
		_add_mesh(leg, _box(Vector3(0.15, 0.09, 0.06), leather), Vector3(0.0, -0.17, 0.06))
		_add_mesh(leg, _box(Vector3(0.15, 0.035, 0.05), leather), Vector3(0.0, -0.18, -0.09))
		for lace_i in range(3):
			var ly := -0.15 + float(lace_i) * 0.048
			_add_mesh(leg, _torus(0.078, 0.096, leather, 14, 6), Vector3(0.0, ly, 0.0))


static func _build_thigh_skin(root: Node3D, mats: Dictionary) -> void:
	var bronze: Material = mats["bronze"]
	var bronze_deep: Material = mats["bronze_deep"]
	var vein: Material = mats["vein"]
	var vein_deep: Material = mats["vein_deep"]
	var ivory: Material = mats["ivory"]
	var crimson: Material = mats["crimson"]

	# Massive muscular shaft cylinder (len 1.28, r ~0.40 along local +Y)
	_add_mesh(root, _capsule(0.39, 1.26, bronze, 20), Vector3.ZERO)
	# Sculpted giant quad / hamstring swells around the shaft
	for i in range(4):
		var a := float(i) * PI * 0.5 + 0.35
		_add_mesh(
			root,
			_sphere(0.24, bronze_deep if i % 2 == 1 else bronze, 14, 10),
			Vector3(cos(a) * 0.21, 0.04 + (0.06 if i < 2 else -0.06), sin(a) * 0.21),
			Vector3.ZERO,
			Vector3(0.95, 1.85, 0.95)
		)

	# Heavy twisting raised vein cords spiraling down the entire length
	var thigh_r_fn := func(t: float, ang: float) -> float:
		var env := sin(clampf(t, 0.05, 0.95) * PI)
		var base_r := 0.35 + 0.075 * env
		var bulge := 0.025 * absf(cos(ang * 2.0))
		return base_r + bulge

	for v_idx in range(6):
		var start_a := float(v_idx) * (TAU / 6.0)
		var dir := 1.0 if v_idx % 2 == 0 else -0.75
		_add_helix_vein(
			root,
			-0.56,
			0.56,
			thigh_r_fn,
			start_a,
			0.65 * dir,
			16,
			0.026 if v_idx % 2 == 0 else 0.020,
			0.18,
			vein if v_idx % 2 == 0 else vein_deep
		)

	# Taut Greek cloth thigh wraps
	for wy in [-0.30, 0.32]:
		_add_mesh(root, _cyl(0.425, 0.425, 0.14, ivory, 20), Vector3(0.0, wy, 0.0))
		_add_mesh(root, _torus(0.395, 0.445, crimson, 22, 8), Vector3(0.0, wy, 0.0))
		_add_mesh(root, _box(Vector3(0.07, 0.18, 0.04), crimson), Vector3(0.42, wy - 0.04, 0.06), Vector3(0.0, 0.0, 14.0))


static func _build_shin_skin(root: Node3D, mats: Dictionary) -> void:
	var marble: Material = mats["marble"]
	var marble_shadow: Material = mats["marble_shadow"]
	var bronze: Material = mats["bronze"]
	var vein: Material = mats["vein"]
	var vein_deep: Material = mats["vein_deep"]
	var wood: Material = mats["wood"]
	var rope: Material = mats["rope"]

	# Hyper-veiny Leaning Tower of Pisa column-shaft (len 1.58, r ~0.46 along local +Y)
	# Built as 5 tilted/progressively offset Pisa gallery tiers
	var tier_count := 5
	var y_bottom := -0.72
	var tier_h := 0.285
	for i in range(tier_count):
		var t := float(i) / float(tier_count - 1)
		var tier_y := y_bottom + (float(i) + 0.5) * tier_h
		var lean_x := lerpf(-0.04, 0.055, t)
		var lean_z := lerpf(0.02, -0.035, t)
		var tier_r := lerpf(0.41, 0.33, t)
		var cornice_r := tier_r + 0.055

		var tier := Node3D.new()
		tier.name = "PisaTier_%d" % i
		tier.position = Vector3(lean_x, tier_y, lean_z)
		tier.rotation_degrees = Vector3(2.5, 0.0, -5.5)
		root.add_child(tier)

		# Inner recessed arcade shadow drum + marble core
		_add_mesh(tier, _cyl(tier_r * 0.88, tier_r * 0.90, tier_h * 0.92, marble_shadow, 18), Vector3.ZERO)
		# Alternating bronze-flesh & travertine-marble plinth band at tier base
		var drum_mat := marble if i % 2 == 0 else bronze
		_add_mesh(tier, _cyl(tier_r * 0.96, tier_r * 0.98, tier_h * 0.28, drum_mat, 18), Vector3(0.0, -tier_h * 0.34, 0.0))

		# Ring of 10 classical Pisa colonnade pillars around the gallery
		var pillar_count := 10
		var pillar_mesh := _cyl(0.028, 0.032, tier_h * 0.72, marble, 8)
		var arch_cap_mesh := _sphere(0.036, marble, 8, 6)
		for p in range(pillar_count):
			var pa := float(p) * (TAU / float(pillar_count)) + float(i) * 0.22
			var px := cos(pa) * (tier_r - 0.02)
			var pz := sin(pa) * (tier_r - 0.02)
			_add_mesh(tier, pillar_mesh, Vector3(px, 0.02, pz))
			_add_mesh(tier, arch_cap_mesh, Vector3(px, tier_h * 0.34, pz))

		# Projecting Pisa marble balcony / cornice ring
		_add_mesh(tier, _cyl(cornice_r, cornice_r * 0.96, 0.055, marble, 22), Vector3(0.0, tier_h * 0.45, 0.0))
		_add_mesh(tier, _torus(cornice_r - 0.04, cornice_r + 0.012, marble, 22, 8), Vector3(0.0, tier_h * 0.47, 0.0))

	# Thick gnarled bulging veins climbing up the leaning stone-and-flesh tower
	var shin_r_fn := func(t: float, _ang: float) -> float:
		return lerpf(0.44, 0.36, t) + 0.025 * absf(sin(t * PI * 5.0))

	for v_idx in range(6):
		var start_a := float(v_idx) * (TAU / 6.0) + 0.2
		var lean_fn := func(t: float, ang: float) -> float:
			return shin_r_fn.call(t, ang)
		var pts: Array = []
		var steps := 18
		for s_i in range(steps + 1):
			var t := float(s_i) / float(steps)
			var y := lerpf(-0.70, 0.72, t)
			var lx := lerpf(-0.04, 0.055, t)
			var lz := lerpf(0.02, -0.035, t)
			var ang := start_a + (0.7 if v_idx % 2 == 0 else -0.55) * TAU * t + sin(t * 21.0 + start_a) * 0.16
			var rad: float = lean_fn.call(t, ang)
			pts.append(Vector3(lx + cos(ang) * rad, y, lz + sin(ang) * rad))
		_add_vein_path(root, pts, 0.030 if v_idx % 2 == 0 else 0.022, vein if v_idx % 2 == 0 else vein_deep)

	# Comical wooden Greek splint tied with rope along the side
	_add_mesh(root, _box(Vector3(0.11, 1.34, 0.17), wood), Vector3(0.45, -0.02, 0.02), Vector3(0.0, 0.0, -5.5))
	for ry in [-0.46, 0.0, 0.46]:
		var t_r := clampf((ry + 0.72) / 1.44, 0.0, 1.0)
		var ring_r := lerpf(0.43, 0.36, t_r)
		var lx := lerpf(-0.04, 0.055, t_r)
		var lz := lerpf(0.02, -0.035, t_r)
		_add_mesh(
			root,
			_torus(ring_r, ring_r + 0.045, rope, 22, 8),
			Vector3(lx + 0.04, ry, lz),
			Vector3(2.5, 0.0, -5.5)
		)
		_add_mesh(root, _sphere(0.055, rope, 8, 6), Vector3(0.51, ry, 0.04))


static func _build_foot_skin(root: Node3D, mats: Dictionary) -> void:
	var bronze: Material = mats["bronze"]
	var bronze_deep: Material = mats["bronze_deep"]
	var vein: Material = mats["vein"]
	var marble: Material = mats["marble"]
	var marble_shadow: Material = mats["marble_shadow"]
	var leather: Material = mats["leather"]
	var crimson: Material = mats["crimson"]
	var gold: Material = mats["gold"]
	var toenail: Material = mats["toenail"]

	# Absurdly huge veiny Olympian sandal-base (box bounds 0.90 x 0.62 x 1.10, +Z toward tip)
	_add_mesh(root, _box(Vector3(0.86, 0.11, 1.04), leather), Vector3(0.0, -0.24, 0.0))
	_add_mesh(root, _box(Vector3(0.88, 0.04, 1.06), gold), Vector3(0.0, -0.185, 0.0))

	# Swole oiled-bronze foot instep / bridge
	_add_mesh(
		root,
		_sphere(0.40, bronze, 18, 12),
		Vector3(0.0, -0.05, 0.06),
		Vector3.ZERO,
		Vector3(1.02, 0.56, 1.18)
	)

	# Heavy leaning Pisa-style stone dome / belfry cap fused onto the heel & ankle
	var dome := Node3D.new()
	dome.name = "PisaFootDome"
	dome.position = Vector3(0.02, 0.12, -0.18)
	dome.rotation_degrees = Vector3(4.0, 0.0, -6.5)
	root.add_child(dome)

	_add_mesh(dome, _cyl(0.32, 0.36, 0.22, marble_shadow, 18), Vector3.ZERO)
	for p in range(10):
		var pa := float(p) * (TAU / 10.0)
		_add_mesh(dome, _cyl(0.028, 0.032, 0.20, marble, 8), Vector3(cos(pa) * 0.33, 0.0, sin(pa) * 0.33))
	_add_mesh(dome, _cyl(0.38, 0.36, 0.06, marble, 20), Vector3(0.0, 0.12, 0.0))
	_add_mesh(dome, _torus(0.33, 0.39, marble, 20, 8), Vector3(0.0, 0.14, 0.0))
	_add_mesh(dome, _sphere(0.31, marble, 16, 10), Vector3(0.0, 0.14, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))

	# Gladiator sandal straps crisscrossing over the veiny bronze arch
	for strap_z in [-0.26, 0.02, 0.26]:
		_add_mesh(
			root,
			_torus(0.36, 0.41, crimson if strap_z > 0.0 else leather, 20, 8),
			Vector3(0.0, -0.06, strap_z),
			Vector3(90.0, 0.0, 0.0),
			Vector3(1.08, 1.0, 0.56)
		)

	# 5 oversized oiled-bronze toes at +Z with sculpted nails
	var toe_specs := [
		{"x": -0.30, "z": 0.48, "r": 0.135},
		{"x": -0.14, "z": 0.52, "r": 0.105},
		{"x": 0.02,  "z": 0.50, "r": 0.095},
		{"x": 0.17,  "z": 0.47, "r": 0.088},
		{"x": 0.31,  "z": 0.42, "r": 0.080},
	]
	for t_i in range(toe_specs.size()):
		var spec: Dictionary = toe_specs[t_i]
		var tx: float = spec["x"]
		var tz: float = spec["z"]
		var tr: float = spec["r"]
		var tmat: Material = bronze if t_i % 2 == 0 else bronze_deep
		_add_mesh(root, _sphere(tr, tmat, 12, 8), Vector3(tx, -0.10, tz), Vector3.ZERO, Vector3(0.92, 0.85, 1.25))
		_add_mesh(
			root,
			_box(Vector3(tr * 0.95, tr * 0.24, tr * 0.85), toenail),
			Vector3(tx, -0.10 + tr * 0.62, tz + tr * 0.42),
			Vector3(12.0, 0.0, 0.0)
		)

	# Thick bulging veins running from the Pisa dome down the instep onto the toes
	for tx_off in [-0.26, -0.09, 0.08, 0.25]:
		_add_vein_path(root, [
			Vector3(tx_off * 0.7, 0.18, -0.02),
			Vector3(tx_off * 0.85, 0.10, 0.16),
			Vector3(tx_off * 1.05, 0.03, 0.32),
			Vector3(tx_off * 1.08, -0.04, 0.44),
		], 0.020, vein)
