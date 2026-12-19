extends RefCounted

## Prototype 5: Golden Demigod & Pisa Obelisk
## Gilded Zeus-tier muscular Sisyphus with glowing veins + giant Leaning Tower of Pisa gold-marble leg.


static func get_display_name() -> String:
	return "5. Golden Demigod & Pisa Obelisk"


static func get_tagline() -> String:
	return "Gilded Zeus-tier muscular Sisyphus with glowing veins + giant Leaning Tower of Pisa gold-marble leg"


static func apply_to_player(torso: Node3D, thigh: Node3D, shin: Node3D, foot: Node3D) -> void:
	var mats := _create_materials()
	if torso != null:
		_build_torso_skin(torso, mats)
	if thigh != null:
		_build_thigh_skin(thigh, mats)
	if shin != null:
		_build_shin_skin(shin, mats)
	if foot != null:
		_build_foot_skin(foot, mats)
	if torso != null:
		_start_vein_pulse(torso, mats)


static func _create_materials() -> Dictionary:
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.89, 0.63, 0.32, 1.0)
	bronze.metallic = 0.42
	bronze.roughness = 0.32

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.82, 0.25, 1.0)
	gold.metallic = 0.92
	gold.roughness = 0.18

	var vein_blue_gold := StandardMaterial3D.new()
	vein_blue_gold.albedo_color = Color(0.58, 0.92, 1.0, 1.0)
	vein_blue_gold.metallic = 0.25
	vein_blue_gold.roughness = 0.2
	vein_blue_gold.emission_enabled = true
	vein_blue_gold.emission = Color(0.45, 0.84, 1.0, 1.0)
	vein_blue_gold.emission_energy_multiplier = 2.6

	var vein_gold_core := StandardMaterial3D.new()
	vein_gold_core.albedo_color = Color(1.0, 0.9, 0.42, 1.0)
	vein_gold_core.metallic = 0.4
	vein_gold_core.roughness = 0.22
	vein_gold_core.emission_enabled = true
	vein_gold_core.emission = Color(1.0, 0.82, 0.28, 1.0)
	vein_gold_core.emission_energy_multiplier = 2.2

	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.96, 0.94, 0.89, 1.0)
	marble.metallic = 0.05
	marble.roughness = 0.28

	var marble_recess := StandardMaterial3D.new()
	marble_recess.albedo_color = Color(0.32, 0.24, 0.38, 1.0)
	marble_recess.metallic = 0.12
	marble_recess.roughness = 0.52

	var cloth_white := StandardMaterial3D.new()
	cloth_white.albedo_color = Color(0.98, 0.96, 0.92, 1.0)
	cloth_white.roughness = 0.72

	var royal_purple := StandardMaterial3D.new()
	royal_purple.albedo_color = Color(0.46, 0.12, 0.64, 1.0)
	royal_purple.metallic = 0.18
	royal_purple.roughness = 0.44

	var zeus_hair := StandardMaterial3D.new()
	zeus_hair.albedo_color = Color(0.93, 0.91, 0.85, 1.0)
	zeus_hair.metallic = 0.1
	zeus_hair.roughness = 0.55

	var eye_glow := StandardMaterial3D.new()
	eye_glow.albedo_color = Color(0.75, 0.96, 1.0, 1.0)
	eye_glow.emission_enabled = true
	eye_glow.emission = Color(0.5, 0.9, 1.0, 1.0)
	eye_glow.emission_energy_multiplier = 2.8

	return {
		"bronze": bronze,
		"gold": gold,
		"vein_blue": vein_blue_gold,
		"vein_gold": vein_gold_core,
		"marble": marble,
		"recess": marble_recess,
		"cloth": cloth_white,
		"purple": royal_purple,
		"hair": zeus_hair,
		"eye": eye_glow,
	}


static func _prepare_skin(parent: Node3D) -> Node3D:
	var old := parent.get_node_or_null("VisualSkin")
	if old != null:
		parent.remove_child(old)
		old.queue_free()
	var skin := Node3D.new()
	skin.name = "VisualSkin"
	parent.add_child(skin)
	return skin


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scale_vec: Vector3 = Vector3.ONE,
	node_name: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if not node_name.is_empty():
		mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale_vec
	parent.add_child(mi)
	return mi


static func _sphere(radius: float, height: float = -1.0) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = height if height > 0.0 else radius * 2.0
	m.radial_segments = 20
	m.rings = 10
	return m


static func _capsule(radius: float, height: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = 18
	m.rings = 4
	return m


static func _cylinder(top_r: float, bottom_r: float, height: float, segments: int = 20) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bottom_r
	m.height = height
	m.radial_segments = segments
	return m


static func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


static func _build_torso_skin(torso: Node3D, mats: Dictionary) -> void:
	var skin := _prepare_skin(torso)
	var bronze: Material = mats["bronze"]
	var gold: Material = mats["gold"]
	var vein_b: Material = mats["vein_blue"]
	var vein_g: Material = mats["vein_gold"]
	var cloth: Material = mats["cloth"]
	var purple: Material = mats["purple"]
	var hair: Material = mats["hair"]
	var eye: Material = mats["eye"]

	# Heroic V-tapered muscular torso & broad back
	_add_mesh(skin, _cylinder(0.36, 0.24, 0.56), bronze, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.92), "HeroChest")
	_add_mesh(skin, _cylinder(0.25, 0.27, 0.26), bronze, Vector3(0.0, -0.22, 0.0), Vector3.ZERO, Vector3(1.04, 1.0, 0.9), "HeroWaist")

	# Huge sculpted pecs (-Z is front)
	for side in [-1.0, 1.0]:
		_add_mesh(
			skin,
			_sphere(0.18, 0.28),
			bronze,
			Vector3(side * 0.165, 0.16, -0.21),
			Vector3(12.0, side * -14.0, side * -6.0),
			Vector3(1.15, 0.85, 0.78)
		)
		# Chest lightning veins branching across pecs
		_add_mesh(
			skin,
			_capsule(0.014, 0.20),
			vein_b,
			Vector3(side * 0.17, 0.20, -0.32),
			Vector3(6.0, 0.0, side * 58.0)
		)
		_add_mesh(
			skin,
			_capsule(0.011, 0.14),
			vein_g,
			Vector3(side * 0.24, 0.13, -0.29),
			Vector3(0.0, 0.0, side * 24.0)
		)

	# 6-pack abs
	for row in range(3):
		var y_ab := 0.01 - float(row) * 0.095
		for side in [-1.0, 1.0]:
			_add_mesh(
				skin,
				_sphere(0.068, 0.095),
				bronze,
				Vector3(side * 0.075, y_ab, -0.245),
				Vector3.ZERO,
				Vector3(1.05, 0.92, 0.65)
			)

	# Broad traps / neck pillar
	_add_mesh(skin, _cylinder(0.11, 0.18, 0.22), bronze, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3(1.2, 1.0, 0.95))

	# Massive muscular arms + glowing veins + golden bracers
	for side in [-1.0, 1.0]:
		# Deltoid cap
		_add_mesh(skin, _sphere(0.165, 0.31), bronze, Vector3(side * 0.42, 0.23, -0.02))
		# Bicep
		_add_mesh(
			skin,
			_capsule(0.125, 0.34),
			bronze,
			Vector3(side * 0.49, 0.05, -0.08),
			Vector3(-18.0, 0.0, side * -22.0)
		)
		# Forearm & clenched fist
		_add_mesh(
			skin,
			_capsule(0.105, 0.30),
			bronze,
			Vector3(side * 0.52, -0.14, -0.20),
			Vector3(-52.0, 0.0, side * -8.0)
		)
		_add_mesh(skin, _sphere(0.095, 0.18), bronze, Vector3(side * 0.50, -0.24, -0.32))
		# Golden wrist bracer
		_add_mesh(
			skin,
			_cylinder(0.115, 0.112, 0.13),
			gold,
			Vector3(side * 0.51, -0.18, -0.25),
			Vector3(-52.0, 0.0, side * -8.0)
		)
		# Glowing blue-gold lightning veins down shoulder, bicep & forearm
		_add_mesh(
			skin,
			_capsule(0.015, 0.26),
			vein_b,
			Vector3(side * 0.52, 0.14, -0.15),
			Vector3(-14.0, 0.0, side * -20.0)
		)
		_add_mesh(
			skin,
			_capsule(0.012, 0.22),
			vein_g,
			Vector3(side * 0.56, -0.04, -0.18),
			Vector3(-34.0, 0.0, side * -12.0)
		)

	# Head, glowing eyes, Zeus beard & mane, glowing golden laurel crown
	var head_pos := Vector3(0.0, 0.56, -0.01)
	_add_mesh(skin, _sphere(0.23, 0.48), bronze, head_pos, Vector3.ZERO, Vector3(1.0, 1.04, 1.02), "DemigodHead")
	# Brow ridge
	_add_mesh(skin, _box(Vector3(0.24, 0.055, 0.08)), bronze, head_pos + Vector3(0.0, 0.075, -0.20))
	# Glowing divine eyes
	for side in [-1.0, 1.0]:
		_add_mesh(skin, _sphere(0.042, 0.075), eye, head_pos + Vector3(side * 0.08, 0.035, -0.21))

	# Flowing Zeus hair mane & royal beard
	_add_mesh(skin, _sphere(0.245, 0.42), hair, head_pos + Vector3(0.0, 0.06, 0.06), Vector3(-12.0, 0.0, 0.0), Vector3(1.08, 1.0, 1.15))
	_add_mesh(skin, _capsule(0.16, 0.34), hair, head_pos + Vector3(0.0, -0.14, 0.14), Vector3(18.0, 0.0, 0.0), Vector3(1.25, 1.0, 0.85))
	# Mustache + sculpted cascading beard
	for side in [-1.0, 1.0]:
		_add_mesh(skin, _capsule(0.045, 0.14), hair, head_pos + Vector3(side * 0.065, -0.055, -0.22), Vector3(0.0, 0.0, side * 62.0))
	_add_mesh(skin, _cylinder(0.14, 0.05, 0.28, 14), hair, head_pos + Vector3(0.0, -0.19, -0.18), Vector3(-12.0, 0.0, 0.0))
	_add_mesh(skin, _sphere(0.12, 0.18), hair, head_pos + Vector3(0.0, -0.11, -0.19))

	# Glowing Golden Laurel Crown
	var crown_pivot := Node3D.new()
	crown_pivot.position = head_pos + Vector3(0.0, 0.14, 0.01)
	crown_pivot.rotation_degrees = Vector3(14.0, 0.0, 0.0)
	skin.add_child(crown_pivot)
	_add_mesh(crown_pivot, _cylinder(0.255, 0.255, 0.05, 24), gold, Vector3.ZERO)
	# Laurel leaves radiating around the crown
	for i in range(12):
		var ang := float(i) * TAU / 12.0
		var leaf_pos := Vector3(sin(ang) * 0.265, 0.04, -cos(ang) * 0.265)
		var leaf_rot := Vector3(28.0, -rad_to_deg(ang), 0.0)
		_add_mesh(crown_pivot, _box(Vector3(0.055, 0.11, 0.018)), gold, leaf_pos, leaf_rot)
	# Radiant lightning crest on forehead
	_add_mesh(crown_pivot, _box(Vector3(0.06, 0.16, 0.03)), vein_g, Vector3(0.0, 0.08, -0.27), Vector3(-10.0, 0.0, 12.0))

	# Royal white-and-purple-trimmed Greek loincloth
	_add_mesh(skin, _cylinder(0.295, 0.305, 0.11), purple, Vector3(0.0, -0.27, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.94))
	_add_mesh(skin, _cylinder(0.305, 0.305, 0.05), gold, Vector3(0.0, -0.25, 0.0), Vector3.ZERO, Vector3(1.07, 1.0, 0.95))
	# Golden Zeus buckle at front
	_add_mesh(skin, _box(Vector3(0.11, 0.09, 0.04)), gold, Vector3(0.0, -0.25, -0.29))
	# Front & back draped loincloth panels with purple trim
	for z_dir in [-1.0, 1.0]:
		_add_mesh(
			skin,
			_box(Vector3(0.30, 0.32, 0.045)),
			cloth,
			Vector3(0.0, -0.43, z_dir * 0.24),
			Vector3(z_dir * -12.0, 0.0, 0.0)
		)
		_add_mesh(
			skin,
			_box(Vector3(0.32, 0.055, 0.05)),
			purple,
			Vector3(0.0, -0.57, z_dir * 0.27),
			Vector3(z_dir * -12.0, 0.0, 0.0)
		)
		_add_mesh(
			skin,
			_box(Vector3(0.33, 0.025, 0.052)),
			gold,
			Vector3(0.0, -0.59, z_dir * 0.275),
			Vector3(z_dir * -12.0, 0.0, 0.0)
		)

	# Two muscular stubby normal legs at (±0.22, -0.46, 0)
	for side in [-1.0, 1.0]:
		var leg_x: float = side * 0.22
		_add_mesh(skin, _capsule(0.115, 0.34), bronze, Vector3(leg_x, -0.46, 0.0), Vector3.ZERO, Vector3(1.05, 1.0, 1.05))
		# Sculpted stubby calf bump
		_add_mesh(skin, _sphere(0.095, 0.17), bronze, Vector3(leg_x, -0.51, 0.04))
		# Golden greave cuff & sandal
		_add_mesh(skin, _cylinder(0.105, 0.098, 0.10), gold, Vector3(leg_x, -0.57, 0.0))
		_add_mesh(skin, _box(Vector3(0.15, 0.06, 0.22)), purple, Vector3(leg_x, -0.64, -0.04))
		_add_mesh(skin, _box(Vector3(0.16, 0.025, 0.23)), gold, Vector3(leg_x, -0.665, -0.04))


static func _build_pisa_colonnade_tier(
	parent: Node3D,
	y_center: float,
	tier_radius: float,
	tier_height: float,
	pillar_count: int,
	mats: Dictionary
) -> void:
	var marble: Material = mats["marble"]
	var gold: Material = mats["gold"]
	var recess: Material = mats["recess"]

	# Recessed inner core behind colonnade arches
	_add_mesh(parent, _cylinder(tier_radius * 0.84, tier_radius * 0.85, tier_height, 24), recess, Vector3(0.0, y_center, 0.0))
	# White marble upper/lower drum bands
	_add_mesh(parent, _cylinder(tier_radius, tier_radius * 0.98, tier_height * 0.26, 24), marble, Vector3(0.0, y_center + tier_height * 0.36, 0.0))
	_add_mesh(parent, _cylinder(tier_radius * 0.98, tier_radius, tier_height * 0.22, 24), marble, Vector3(0.0, y_center - tier_height * 0.38, 0.0))
	# Gleaming gold cornice balcony ring
	_add_mesh(parent, _cylinder(tier_radius * 1.07, tier_radius * 1.04, 0.065, 24), gold, Vector3(0.0, y_center + tier_height * 0.50, 0.0))
	_add_mesh(parent, _cylinder(tier_radius * 1.04, tier_radius * 1.07, 0.055, 24), gold, Vector3(0.0, y_center - tier_height * 0.50, 0.0))

	# Ring of gleaming gold colonnade pillars around the tier
	var p_radius := tier_radius * 0.95
	var p_height := tier_height * 0.72
	for i in range(pillar_count):
		var ang := float(i) * TAU / float(pillar_count)
		var px := cos(ang) * p_radius
		var pz := sin(ang) * p_radius
		_add_mesh(parent, _cylinder(0.042, 0.048, p_height, 10), gold, Vector3(px, y_center, pz))


static func _build_spiraling_veins(
	parent: Node3D,
	y_start: float,
	y_end: float,
	radius: float,
	turns: float,
	segments: int,
	mats: Dictionary
) -> void:
	var vein_b: Material = mats["vein_blue"]
	var vein_g: Material = mats["vein_gold"]
	var span := y_end - y_start

	for strand in range(2):
		var phase := float(strand) * PI
		var mat: Material = vein_b if strand == 0 else vein_g
		for i in range(segments):
			var t0 := float(i) / float(segments)
			var t1 := float(i + 1) / float(segments)
			var a0 := phase + t0 * turns * TAU
			var a1 := phase + t1 * turns * TAU
			var p0 := Vector3(cos(a0) * radius, y_start + t0 * span, sin(a0) * radius)
			var p1 := Vector3(cos(a1) * radius, y_start + t1 * span, sin(a1) * radius)
			var seg_vec := p1 - p0
			var seg_len := seg_vec.length()
			var seg_mesh := _capsule(0.022 if strand == 0 else 0.017, seg_len + 0.03)
			var mi := _add_mesh(parent, seg_mesh, mat, (p0 + p1) * 0.5)
			# Align capsule (+Y) along seg_vec
			var up_dir := seg_vec.normalized()
			var ref := Vector3.FORWARD if absf(up_dir.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
			var right := up_dir.cross(ref).normalized()
			var fwd := right.cross(up_dir).normalized()
			mi.basis = Basis(right, up_dir, fwd)


static func _build_thigh_skin(thigh: Node3D, mats: Dictionary) -> void:
	var skin := _prepare_skin(thigh)
	var marble: Material = mats["marble"]
	var gold: Material = mats["gold"]
	var purple: Material = mats["purple"]

	# Dramatic Leaning Tower of Pisa cant along +Y lengthwise
	var tower := Node3D.new()
	tower.name = "PisaThighTower"
	tower.rotation_degrees = Vector3(0.0, 0.0, 6.0)
	skin.add_child(tower)

	# 3 Marble & Gold Pisa Colonnade Tiers (-0.58 to +0.58)
	_build_pisa_colonnade_tier(tower, -0.38, 0.39, 0.36, 10, mats)
	_build_pisa_colonnade_tier(tower, 0.0, 0.41, 0.38, 10, mats)
	_build_pisa_colonnade_tier(tower, 0.38, 0.39, 0.36, 10, mats)

	# Marble base & knee cap domes
	_add_mesh(tower, _sphere(0.38, 0.36), marble, Vector3(0.0, -0.56, 0.0))
	_add_mesh(tower, _sphere(0.38, 0.36), gold, Vector3(0.0, 0.56, 0.0), Vector3.ZERO, Vector3(1.0, 0.72, 1.0))

	# Royal purple & gold ceremonial wrap band
	_add_mesh(tower, _cylinder(0.435, 0.435, 0.11, 24), purple, Vector3(0.0, -0.18, 0.0), Vector3(8.0, 0.0, -7.0))
	_add_mesh(tower, _cylinder(0.44, 0.44, 0.03, 24), gold, Vector3(0.0, -0.18, 0.0), Vector3(8.0, 0.0, -7.0))

	_build_spiraling_veins(tower, -0.55, 0.55, 0.43, 1.35, 16, mats)


static func _build_shin_skin(shin: Node3D, mats: Dictionary) -> void:
	var skin := _prepare_skin(shin)
	var marble: Material = mats["marble"]
	var gold: Material = mats["gold"]
	var purple: Material = mats["purple"]

	# Opposite crooked Leaning Tower of Pisa tilt for maximum slapstick architectural silhouette
	var tower := Node3D.new()
	tower.name = "PisaShinTower"
	tower.rotation_degrees = Vector3(0.0, 0.0, -6.5)
	skin.add_child(tower)

	# 4 Grand Marble & Gold Pisa Colonnade Tiers (-0.72 to +0.72)
	_build_pisa_colonnade_tier(tower, -0.54, 0.44, 0.34, 12, mats)
	_build_pisa_colonnade_tier(tower, -0.18, 0.46, 0.34, 12, mats)
	_build_pisa_colonnade_tier(tower, 0.18, 0.46, 0.34, 12, mats)
	_build_pisa_colonnade_tier(tower, 0.54, 0.43, 0.34, 12, mats)

	# Marble end domes
	_add_mesh(tower, _sphere(0.43, 0.34), marble, Vector3(0.0, -0.72, 0.0))
	_add_mesh(tower, _sphere(0.42, 0.34), marble, Vector3(0.0, 0.72, 0.0))

	# Gilded Greek Temple Pilaster Splint on +X + royal purple-and-gold bandage straps
	_add_mesh(tower, _box(Vector3(0.13, 1.38, 0.19)), gold, Vector3(0.49, 0.0, 0.0))
	_add_mesh(tower, _box(Vector3(0.15, 1.32, 0.11)), marble, Vector3(0.50, 0.0, 0.0))
	for y_band in [-0.34, 0.34]:
		_add_mesh(tower, _cylinder(0.50, 0.50, 0.12, 24), purple, Vector3(0.0, y_band, 0.0))
		_add_mesh(tower, _cylinder(0.508, 0.508, 0.032, 24), gold, Vector3(0.0, y_band, 0.0))

	_build_spiraling_veins(tower, -0.72, 0.72, 0.48, 1.85, 22, mats)


static func _build_foot_skin(foot: Node3D, mats: Dictionary) -> void:
	var skin := _prepare_skin(foot)
	var bronze: Material = mats["bronze"]
	var gold: Material = mats["gold"]
	var marble: Material = mats["marble"]
	var purple: Material = mats["purple"]
	var vein_b: Material = mats["vein_blue"]
	var vein_g: Material = mats["vein_gold"]

	# White marble Pisa pedestal foot base
	_add_mesh(skin, _box(Vector3(0.88, 0.44, 1.02)), marble, Vector3(0.0, -0.08, -0.02))
	_add_mesh(skin, _box(Vector3(0.94, 0.08, 1.08)), gold, Vector3(0.0, -0.27, -0.02))
	_add_mesh(skin, _box(Vector3(0.92, 0.07, 1.06)), purple, Vector3(0.0, 0.14, -0.02))

	# Royal Golden-Crowned Pisa Belfry Cap rising atop the foot
	var cap := Node3D.new()
	cap.name = "PisaRoyalCrownCap"
	cap.position = Vector3(0.0, 0.24, -0.10)
	cap.rotation_degrees = Vector3(-5.0, 0.0, 5.0)
	skin.add_child(cap)
	_build_pisa_colonnade_tier(cap, 0.12, 0.34, 0.26, 8, mats)
	# Royal spiked 24k golden diadem crown on the Pisa belfry top
	_add_mesh(cap, _cylinder(0.32, 0.28, 0.16, 16), gold, Vector3(0.0, 0.34, 0.0))
	for i in range(8):
		var ang := float(i) * TAU / 8.0
		var spike_pos := Vector3(cos(ang) * 0.29, 0.48, sin(ang) * 0.29)
		_add_mesh(cap, _cylinder(0.01, 0.06, 0.16, 8), gold, spike_pos)
	# Radiant lightning orb atop the royal Pisa crown
	_add_mesh(cap, _sphere(0.11, 0.22), vein_b, Vector3(0.0, 0.46, 0.0))

	# Glowing veins running across top of foot toward the toes (+Z)
	for x_off in [-0.20, 0.0, 0.20]:
		_add_mesh(skin, _capsule(0.018, 0.56), vein_b, Vector3(x_off, 0.19, 0.26), Vector3(84.0, 0.0, 0.0))
	_add_mesh(skin, _capsule(0.015, 0.52), vein_g, Vector3(0.10, 0.18, 0.26), Vector3(84.0, 12.0, 0.0))

	# 5 Colossal sun-kissed bronze-gold toes jutting toward +Z with golden toenails!
	var toe_specs := [
		{"x": -0.32, "y": -0.10, "z": 0.57, "r": 0.145, "len": 0.28}, # Big toe
		{"x": -0.14, "y": -0.11, "z": 0.59, "r": 0.115, "len": 0.27},
		{"x":  0.03, "y": -0.12, "z": 0.57, "r": 0.108, "len": 0.25},
		{"x":  0.19, "y": -0.13, "z": 0.54, "r": 0.098, "len": 0.23},
		{"x":  0.34, "y": -0.14, "z": 0.50, "r": 0.088, "len": 0.20}, # Pinky toe
	]
	for idx in range(toe_specs.size()):
		var spec: Dictionary = toe_specs[idx]
		var t_pos := Vector3(spec["x"], spec["y"], spec["z"])
		var r: float = spec["r"]
		var t_len: float = spec["len"]
		_add_mesh(skin, _capsule(r, t_len), bronze, t_pos, Vector3(90.0, 0.0, 0.0))
		# Gleaming 24k golden toenail
		_add_mesh(
			skin,
			_box(Vector3(r * 1.15, 0.035, r * 0.95)),
			gold,
			t_pos + Vector3(0.0, r * 0.78, t_len * 0.28)
		)
		# Royal golden toe-ring on the giant big toe
		if idx == 0:
			_add_mesh(skin, _cylinder(r * 1.09, r * 1.09, 0.05, 16), gold, t_pos + Vector3(0.0, 0.0, -0.02), Vector3(90.0, 0.0, 0.0))


static func _start_vein_pulse(anchor: Node3D, mats: Dictionary) -> void:
	if not anchor.is_inside_tree():
		return
	var vein_b: StandardMaterial3D = mats["vein_blue"]
	var vein_g: StandardMaterial3D = mats["vein_gold"]
	var skin := anchor.get_node_or_null("VisualSkin")
	if skin == null:
		return
	var tween := skin.create_tween()
	tween.set_loops()
	tween.tween_property(vein_b, "emission_energy_multiplier", 4.0, 0.75).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(vein_g, "emission_energy_multiplier", 3.4, 0.75).set_trans(Tween.TRANS_SINE)
	tween.tween_property(vein_b, "emission_energy_multiplier", 1.8, 0.75).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(vein_g, "emission_energy_multiplier", 1.5, 0.75).set_trans(Tween.TRANS_SINE)
