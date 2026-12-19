extends RefCounted

## Prototype Skin 3: Spartan 300 & Stone Pisa
## Shredded 300-style Spartan Sisyphus + chained Leaning Tower of Pisa third leg.


static func get_display_name() -> String:
	return "3. Spartan 300 & Stone Pisa"


static func get_tagline() -> String:
	return "Shredded Spartan warrior in loincloth & red cape + chained Leaning Tower of Pisa leg"


static func apply_to_player(torso: Node3D, thigh: Node3D, shin: Node3D, foot: Node3D) -> void:
	var mats := _create_materials()
	if torso != null:
		var skin := _reset_visual_skin(torso)
		_build_spartan_torso(skin, mats)
	if thigh != null:
		var skin := _reset_visual_skin(thigh)
		_build_veiny_thigh(skin, mats)
	if shin != null:
		var skin := _reset_visual_skin(shin)
		_build_pisa_shin(skin, mats)
	if foot != null:
		var skin := _reset_visual_skin(foot)
		_build_pisa_foot(skin, mats)


static func _reset_visual_skin(parent: Node3D) -> Node3D:
	var existing := parent.get_node_or_null("VisualSkin")
	if existing != null:
		parent.remove_child(existing)
		existing.queue_free()
	var skin := Node3D.new()
	skin.name = "VisualSkin"
	parent.add_child(skin)
	return skin


static func _create_materials() -> Dictionary:
	var bronze_skin := StandardMaterial3D.new()
	bronze_skin.albedo_color = Color(0.76, 0.48, 0.31, 1.0)
	bronze_skin.roughness = 0.36
	bronze_skin.metallic = 0.08

	var vein := StandardMaterial3D.new()
	vein.albedo_color = Color(0.42, 0.12, 0.17, 1.0)
	vein.roughness = 0.34
	vein.emission_enabled = true
	vein.emission = Color(0.32, 0.05, 0.09, 1.0)
	vein.emission_energy_multiplier = 0.35

	var spartan_bronze := StandardMaterial3D.new()
	spartan_bronze.albedo_color = Color(0.86, 0.59, 0.22, 1.0)
	spartan_bronze.metallic = 0.88
	spartan_bronze.roughness = 0.25

	var dark_bronze := StandardMaterial3D.new()
	dark_bronze.albedo_color = Color(0.48, 0.31, 0.13, 1.0)
	dark_bronze.metallic = 0.82
	dark_bronze.roughness = 0.38

	var crimson := StandardMaterial3D.new()
	crimson.albedo_color = Color(0.70, 0.07, 0.08, 1.0)
	crimson.roughness = 0.66
	crimson.cull_mode = BaseMaterial3D.CULL_DISABLED

	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.20, 0.11, 0.07, 1.0)
	leather.roughness = 0.74

	var iron_chain := StandardMaterial3D.new()
	iron_chain.albedo_color = Color(0.23, 0.24, 0.27, 1.0)
	iron_chain.metallic = 0.86
	iron_chain.roughness = 0.42

	var pisa_marble := StandardMaterial3D.new()
	pisa_marble.albedo_color = Color(0.93, 0.88, 0.78, 1.0)
	pisa_marble.roughness = 0.70

	var pisa_recess := StandardMaterial3D.new()
	pisa_recess.albedo_color = Color(0.64, 0.59, 0.50, 1.0)
	pisa_recess.roughness = 0.86

	var pisa_vein := StandardMaterial3D.new()
	pisa_vein.albedo_color = Color(0.56, 0.18, 0.38, 1.0)
	pisa_vein.metallic = 0.32
	pisa_vein.roughness = 0.30
	pisa_vein.emission_enabled = true
	pisa_vein.emission = Color(0.58, 0.16, 0.38, 1.0)
	pisa_vein.emission_energy_multiplier = 0.78

	var shadow := StandardMaterial3D.new()
	shadow.albedo_color = Color(0.05, 0.04, 0.04, 1.0)
	shadow.roughness = 0.95

	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color(0.98, 0.96, 0.92, 1.0)
	eye_white.emission_enabled = true
	eye_white.emission = Color(0.95, 0.90, 0.78, 1.0)
	eye_white.emission_energy_multiplier = 0.45

	var pupil := StandardMaterial3D.new()
	pupil.albedo_color = Color(0.08, 0.05, 0.04, 1.0)

	var beard := StandardMaterial3D.new()
	beard.albedo_color = Color(0.16, 0.10, 0.07, 1.0)
	beard.roughness = 0.88

	return {
		"skin": bronze_skin,
		"vein": vein,
		"bronze": spartan_bronze,
		"dark_bronze": dark_bronze,
		"crimson": crimson,
		"leather": leather,
		"iron": iron_chain,
		"marble": pisa_marble,
		"recess": pisa_recess,
		"pisa_vein": pisa_vein,
		"shadow": shadow,
		"eye_white": eye_white,
		"pupil": pupil,
		"beard": beard,
	}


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


static func _cyl(top_r: float, bot_r: float, h: float, segs: int = 16) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = segs
	return m


static func _cap(r: float, h: float, segs: int = 14) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = segs
	return m


static func _sph(r: float, h: float = -1.0, segs: int = 14) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = h if h > 0.0 else r * 2.0
	m.radial_segments = segs
	m.rings = 8
	return m


static func _box(sz: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = sz
	return m


static func _torus(inner_r: float, outer_r: float, rings: int = 16, segs: int = 8) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner_r
	m.outer_radius = outer_r
	m.rings = rings
	m.ring_segments = segs
	return m


# ==============================================================================
# 1. TORSO: Shredded 300 Spartan Warrior (+Y up, -Z forward, center (0,0,0))
# ==============================================================================
static func _build_spartan_torso(skin: Node3D, mats: Dictionary) -> void:
	# V-tapered bronzed ribcage & waist
	_add_mesh(skin, _cyl(0.32, 0.22, 0.56, 18), mats["skin"], Vector3(0, 0.04, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.80), "Ribcage")
	_add_mesh(skin, _cyl(0.24, 0.25, 0.20, 16), mats["skin"], Vector3(0, -0.22, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.82), "WaistCore")

	# Broad traps & sculpted upper back
	_add_mesh(skin, _sph(0.22, 0.26), mats["skin"], Vector3(0, 0.30, 0.03), Vector3.ZERO, Vector3(1.35, 0.8, 0.85), "Traps")
	_add_mesh(skin, _cap(0.11, 0.42), mats["skin"], Vector3(-0.14, 0.12, 0.14), Vector3(8, 0, 18), Vector3.ONE, "LatL")
	_add_mesh(skin, _cap(0.11, 0.42), mats["skin"], Vector3(0.14, 0.12, 0.14), Vector3(8, 0, -18), Vector3.ONE, "LatR")

	# Bulging sculpted pecs
	_add_mesh(skin, _sph(0.14, 0.22), mats["skin"], Vector3(-0.145, 0.16, -0.15), Vector3(10, -14, 0), Vector3(1.12, 0.88, 0.72), "PecL")
	_add_mesh(skin, _sph(0.14, 0.22), mats["skin"], Vector3(0.145, 0.16, -0.15), Vector3(10, 14, 0), Vector3(1.12, 0.88, 0.72), "PecR")

	# Carved 6-pack abs + lower V-line obliques
	for row in range(3):
		var ay: float = 0.01 - float(row) * 0.088
		var az: float = -0.19 + float(row) * 0.008
		for side in [-1.0, 1.0]:
			_add_mesh(
				skin,
				_sph(0.055, 0.085, 10),
				mats["skin"],
				Vector3(side * 0.072, ay, az),
				Vector3(0, side * 10.0, 0),
				Vector3(1.12, 0.85, 0.65),
				"Ab_%d_%d" % [row, int(side)]
			)
	for side in [-1.0, 1.0]:
		_add_mesh(skin, _cap(0.048, 0.24), mats["skin"], Vector3(side * 0.20, -0.06, -0.08), Vector3(15, 0, side * -18.0), Vector3.ONE)

	# Chest vein & shoulder veins
	_add_mesh(skin, _cap(0.014, 0.18), mats["vein"], Vector3(-0.16, 0.22, -0.20), Vector3(0, 0, 58), Vector3.ONE)
	_add_mesh(skin, _cap(0.013, 0.16), mats["vein"], Vector3(0.17, 0.20, -0.20), Vector3(0, 0, -52), Vector3.ONE)

	# Leather & bronze diagonal baldric strap
	_add_mesh(skin, _torus(0.24, 0.275, 20, 8), mats["leather"], Vector3(0, 0.09, 0.0), Vector3(12, 0, 46), Vector3(1.05, 1.0, 0.84), "Baldric")
	_add_mesh(skin, _cyl(0.055, 0.055, 0.03, 14), mats["bronze"], Vector3(-0.17, 0.21, -0.21), Vector3(78, -20, 0), Vector3.ONE, "BaldricBoss")

	# Massive delts, biceps, veins, bronze wrist bracers, fists
	for side in [-1.0, 1.0]:
		var arm_pivot := Node3D.new()
		arm_pivot.name = "Arm_%s" % ("L" if side < 0 else "R")
		arm_pivot.position = Vector3(side * 0.37, 0.23, -0.02)
		skin.add_child(arm_pivot)

		# Huge shoulder delt
		_add_mesh(arm_pivot, _sph(0.145, 0.26), mats["skin"], Vector3.ZERO, Vector3(0, 0, side * -15), Vector3(1.0, 1.05, 0.95), "Delt")
		# Bulging bicep
		_add_mesh(arm_pivot, _cap(0.105, 0.30), mats["skin"], Vector3(side * 0.09, -0.15, -0.04), Vector3(18, 0, side * -16), Vector3.ONE, "Bicep")
		_add_mesh(arm_pivot, _sph(0.095, 0.16), mats["skin"], Vector3(side * 0.09, -0.14, -0.09), Vector3.ZERO, Vector3(0.95, 1.1, 0.95), "BicepPeak")
		# Heavy raised bicep & forearm veins
		_add_mesh(arm_pivot, _cap(0.016, 0.20), mats["vein"], Vector3(side * 0.12, -0.14, -0.13), Vector3(22, 0, side * -22), Vector3.ONE, "ArmVein1")
		_add_mesh(arm_pivot, _cap(0.013, 0.18), mats["vein"], Vector3(side * 0.14, -0.29, -0.17), Vector3(50, 0, side * 12), Vector3.ONE, "ArmVein2")
		# Forearm flexing forward
		_add_mesh(arm_pivot, _cap(0.088, 0.28), mats["skin"], Vector3(side * 0.10, -0.32, -0.16), Vector3(58, 0, side * 10), Vector3.ONE, "Forearm")
		# Gleaming bronze wrist bracer + raised rims
		_add_mesh(arm_pivot, _cyl(0.096, 0.086, 0.16, 14), mats["bronze"], Vector3(side * 0.09, -0.35, -0.21), Vector3(58, 0, side * 10), Vector3.ONE, "WristBracer")
		_add_mesh(arm_pivot, _torus(0.082, 0.098, 14, 6), mats["dark_bronze"], Vector3(side * 0.08, -0.38, -0.25), Vector3(58, 0, side * 10), Vector3.ONE, "BracerRim")
		# Clenched Spartan fist
		_add_mesh(arm_pivot, _sph(0.085, 0.16), mats["skin"], Vector3(side * 0.07, -0.42, -0.31), Vector3.ZERO, Vector3(0.95, 0.9, 1.15), "Fist")

	# Spartan leather & crimson battle loincloth + bronze belt & clasp
	_add_mesh(skin, _cyl(0.26, 0.27, 0.11, 18), mats["leather"], Vector3(0, -0.26, 0.0), Vector3.ZERO, Vector3(1.10, 1.0, 0.88), "WarBelt")
	_add_mesh(skin, _cyl(0.272, 0.272, 0.03, 18), mats["bronze"], Vector3(0, -0.22, 0.0), Vector3.ZERO, Vector3(1.10, 1.0, 0.88), "BeltRimTop")
	_add_mesh(skin, _cyl(0.072, 0.072, 0.04, 16), mats["bronze"], Vector3(0, -0.26, -0.235), Vector3(90, 0, 0), Vector3.ONE, "BeltClasp")
	_add_mesh(skin, _cyl(0.042, 0.042, 0.05, 12), mats["crimson"], Vector3(0, -0.26, -0.24), Vector3(90, 0, 0), Vector3.ONE, "ClaspGem")

	# Crimson center loincloth front & back drapes + dark leather battle pteruges
	_add_mesh(skin, _box(Vector3(0.20, 0.30, 0.05)), mats["crimson"], Vector3(0, -0.41, -0.22), Vector3(-10, 0, 0), Vector3.ONE, "LoinclothFront")
	_add_mesh(skin, _box(Vector3(0.22, 0.04, 0.06)), mats["bronze"], Vector3(0, -0.54, -0.24), Vector3(-10, 0, 0), Vector3.ONE, "LoinclothHem")
	_add_mesh(skin, _box(Vector3(0.22, 0.26, 0.05)), mats["crimson"], Vector3(0, -0.40, 0.21), Vector3(12, 0, 0), Vector3.ONE, "LoinclothBack")
	for i in range(8):
		var angle: float = float(i) * TAU / 8.0
		var lx: float = sin(angle) * 0.26
		var lz: float = cos(angle) * 0.21
		if absf(lx) > 0.09:
			_add_mesh(
				skin,
				_box(Vector3(0.085, 0.21, 0.035)),
				mats["leather"],
				Vector3(lx, -0.39, lz),
				Vector3(0, rad_to_deg(angle), 0),
				Vector3.ONE,
				"Pteruge_%d" % i
			)

	# Two muscular stubby normal legs at (+-0.22, -0.46, 0) with bronze shin greaves
	for side in [-1.0, 1.0]:
		var leg_node := Node3D.new()
		leg_node.name = "StubbyLeg_%s" % ("L" if side < 0 else "R")
		leg_node.position = Vector3(side * 0.22, -0.46, 0.0)
		skin.add_child(leg_node)

		# Chunky muscular thigh & calf
		_add_mesh(leg_node, _cap(0.115, 0.28), mats["skin"], Vector3(0, 0.06, 0), Vector3.ZERO, Vector3.ONE, "StubThigh")
		_add_mesh(leg_node, _sph(0.10, 0.16), mats["skin"], Vector3(0, -0.05, 0.045), Vector3.ZERO, Vector3.ONE, "CalfBulge")
		_add_mesh(leg_node, _cap(0.085, 0.24), mats["skin"], Vector3(0, -0.11, 0), Vector3.ZERO, Vector3.ONE, "StubShin")
		# Bronze shin greave + knee dome
		_add_mesh(leg_node, _cyl(0.095, 0.078, 0.21, 14), mats["bronze"], Vector3(0, -0.11, -0.015), Vector3.ZERO, Vector3(0.95, 1.0, 1.05), "Greave")
		_add_mesh(leg_node, _sph(0.075, 0.12), mats["bronze"], Vector3(0, 0.01, -0.07), Vector3.ZERO, Vector3(1.0, 0.9, 0.65), "KneeGuard")
		# Stubby Spartan sandal foot
		_add_mesh(leg_node, _box(Vector3(0.13, 0.08, 0.22)), mats["leather"], Vector3(0, -0.25, -0.04), Vector3.ZERO, Vector3.ONE, "SandalSole")
		_add_mesh(leg_node, _sph(0.055, 0.09), mats["skin"], Vector3(0, -0.22, -0.11), Vector3.ZERO, Vector3(1.2, 0.8, 0.9), "SandalToes")

	# Dramatic billowing crimson Spartan cape down +Z
	_add_mesh(skin, _cyl(0.055, 0.055, 0.04, 12), mats["bronze"], Vector3(-0.22, 0.27, 0.14), Vector3(70, 0, 0), Vector3.ONE, "CapeClaspL")
	_add_mesh(skin, _cyl(0.055, 0.055, 0.04, 12), mats["bronze"], Vector3(0.22, 0.27, 0.14), Vector3(70, 0, 0), Vector3.ONE, "CapeClaspR")
	_add_mesh(skin, _build_spartan_cape_mesh(), mats["crimson"], Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "CrimsonCape")

	# Head, rugged beard & crested bronze Corinthian Greek helmet + tall red plume
	var head := Node3D.new()
	head.name = "SpartanHead"
	head.position = Vector3(0, 0.54, 0)
	skin.add_child(head)

	# Bronzed jaw & bearded face
	_add_mesh(head, _sph(0.20, 0.38), mats["skin"], Vector3(0, -0.01, -0.02), Vector3.ZERO, Vector3.ONE, "Face")
	_add_mesh(head, _sph(0.14, 0.22), mats["beard"], Vector3(0, -0.11, -0.11), Vector3(20, 0, 0), Vector3(1.05, 1.0, 0.85), "SpartanBeard")

	# Recessed dark eye-slit & glaring Spartan eyes
	_add_mesh(head, _box(Vector3(0.22, 0.075, 0.08)), mats["shadow"], Vector3(0, 0.035, -0.175), Vector3.ZERO, Vector3.ONE, "HelmetSlit")
	_add_mesh(head, _sph(0.036, 0.06), mats["eye_white"], Vector3(-0.065, 0.038, -0.195), Vector3.ZERO, Vector3(1.2, 0.8, 0.7), "EyeL")
	_add_mesh(head, _sph(0.036, 0.06), mats["eye_white"], Vector3(0.065, 0.038, -0.195), Vector3.ZERO, Vector3(1.2, 0.8, 0.7), "EyeR")
	_add_mesh(head, _sph(0.018, 0.036), mats["pupil"], Vector3(-0.065, 0.038, -0.215), Vector3.ZERO, Vector3.ONE, "PupilL")
	_add_mesh(head, _sph(0.018, 0.036), mats["pupil"], Vector3(0.065, 0.038, -0.215), Vector3.ZERO, Vector3.ONE, "PupilR")

	# Bronze Corinthian helmet bowl, swept neck guard, cheek guards, brow & nasal guard
	_add_mesh(head, _sph(0.245, 0.48, 18), mats["bronze"], Vector3(0, 0.05, 0.01), Vector3(0, 0, 0), Vector3(0.98, 1.05, 1.08), "HelmetDome")
	_add_mesh(head, _cyl(0.23, 0.27, 0.16, 16), mats["bronze"], Vector3(0, -0.07, 0.08), Vector3(18, 0, 0), Vector3(0.92, 1.0, 0.75), "NeckGuard")
	_add_mesh(head, _box(Vector3(0.25, 0.045, 0.08)), mats["dark_bronze"], Vector3(0, 0.095, -0.21), Vector3(10, 0, 0), Vector3.ONE, "BrowGuard")
	_add_mesh(head, _box(Vector3(0.044, 0.14, 0.06)), mats["bronze"], Vector3(0, 0.02, -0.235), Vector3(-6, 0, 0), Vector3.ONE, "NasalGuard")
	_add_mesh(head, _box(Vector3(0.06, 0.16, 0.17)), mats["bronze"], Vector3(-0.18, -0.04, -0.10), Vector3(10, 18, -10), Vector3.ONE, "CheekGuardL")
	_add_mesh(head, _box(Vector3(0.06, 0.16, 0.17)), mats["bronze"], Vector3(0.18, -0.04, -0.10), Vector3(10, -18, 10), Vector3.ONE, "CheekGuardR")

	# Raised bronze crest spine + tall crimson horsehair plume
	_add_mesh(head, _build_helmet_crest_holder(), mats["dark_bronze"], Vector3(0, 0.05, 0.01), Vector3.ZERO, Vector3.ONE, "CrestHolder")
	_add_mesh(head, _build_helmet_plume_mesh(), mats["crimson"], Vector3(0, 0.05, 0.01), Vector3.ZERO, Vector3.ONE, "RedHorsehairPlume")


static func _build_spartan_cape_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rows := 10
	var cols := 9
	var verts: Array[Vector3] = []
	var uvs: Array[Vector2] = []

	for r in range(rows):
		var v: float = float(r) / float(rows - 1)
		var y: float = lerpf(0.28, -0.62, v)
		var half_w: float = lerpf(0.24, 0.50, pow(v, 0.8))
		var base_z: float = lerpf(0.15, 0.44, pow(v, 0.75))
		for c in range(cols):
			var u: float = float(c) / float(cols - 1)
			var nx: float = (u - 0.5) * 2.0
			var x: float = nx * half_w
			var fold_z: float = sin(nx * PI * 3.0) * 0.045 * v + absf(nx) * 0.06 * v
			var hem_notch: float = sin(nx * PI * 2.5) * 0.03 * v
			verts.append(Vector3(x, y + hem_notch, base_z + fold_z))
			uvs.append(Vector2(u, v))

	for r in range(rows - 1):
		for c in range(cols - 1):
			var i0 := r * cols + c
			var i1 := i0 + 1
			var i2 := (r + 1) * cols + c
			var i3 := i2 + 1
			st.set_uv(uvs[i0])
			st.add_vertex(verts[i0])
			st.set_uv(uvs[i2])
			st.add_vertex(verts[i2])
			st.set_uv(uvs[i1])
			st.add_vertex(verts[i1])

			st.set_uv(uvs[i1])
			st.add_vertex(verts[i1])
			st.set_uv(uvs[i2])
			st.add_vertex(verts[i2])
			st.set_uv(uvs[i3])
			st.add_vertex(verts[i3])

	st.generate_normals()
	return st.commit()


static func _build_helmet_crest_holder() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 14
	var half_w := 0.028
	var r_in := 0.23
	var r_out := 0.30
	var start_a := deg_to_rad(-65.0)
	var end_a := deg_to_rad(135.0)

	for i in range(segs):
		var a0 := lerpf(start_a, end_a, float(i) / float(segs))
		var a1 := lerpf(start_a, end_a, float(i + 1) / float(segs))
		var p0_in := Vector3(0, cos(a0) * r_in, sin(a0) * r_in)
		var p0_out := Vector3(0, cos(a0) * r_out, sin(a0) * r_out)
		var p1_in := Vector3(0, cos(a1) * r_in, sin(a1) * r_in)
		var p1_out := Vector3(0, cos(a1) * r_out, sin(a1) * r_out)
		for side in [-1.0, 1.0]:
			var off := Vector3(side * half_w, 0, 0)
			if side < 0.0:
				st.add_vertex(p0_in + off)
				st.add_vertex(p1_in + off)
				st.add_vertex(p0_out + off)
				st.add_vertex(p0_out + off)
				st.add_vertex(p1_in + off)
				st.add_vertex(p1_out + off)
			else:
				st.add_vertex(p0_in + off)
				st.add_vertex(p0_out + off)
				st.add_vertex(p1_in + off)
				st.add_vertex(p0_out + off)
				st.add_vertex(p1_out + off)
				st.add_vertex(p1_in + off)
		# Top ridge strip
		st.add_vertex(p0_out - Vector3(half_w, 0, 0))
		st.add_vertex(p1_out - Vector3(half_w, 0, 0))
		st.add_vertex(p0_out + Vector3(half_w, 0, 0))
		st.add_vertex(p0_out + Vector3(half_w, 0, 0))
		st.add_vertex(p1_out - Vector3(half_w, 0, 0))
		st.add_vertex(p1_out + Vector3(half_w, 0, 0))

	st.generate_normals()
	return st.commit()


static func _build_helmet_plume_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 18
	var r_in := 0.29
	var start_a := deg_to_rad(-72.0)
	var end_a := deg_to_rad(152.0)

	# Build thick volumetric crest fan + trailing tail
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var a0 := lerpf(start_a, end_a, t0)
		var a1 := lerpf(start_a, end_a, t1)
		var h0 := lerpf(0.14, 0.24, sin(t0 * PI)) + (0.04 if t0 > 0.75 else 0.0)
		var h1 := lerpf(0.14, 0.24, sin(t1 * PI)) + (0.04 if t1 > 0.75 else 0.0)
		var w0 := lerpf(0.032, 0.055, sin(t0 * PI))
		var w1 := lerpf(0.032, 0.055, sin(t1 * PI))

		var b0 := Vector3(0, cos(a0) * r_in, sin(a0) * r_in)
		var t_p0 := Vector3(0, cos(a0) * (r_in + h0), sin(a0) * (r_in + h0))
		var b1 := Vector3(0, cos(a1) * r_in, sin(a1) * r_in)
		var t_p1 := Vector3(0, cos(a1) * (r_in + h1), sin(a1) * (r_in + h1))

		for s in [-1.0, 1.0]:
			var off0 := Vector3(s * w0 * 0.4, 0, 0)
			var off1 := Vector3(s * w1 * 0.4, 0, 0)
			var top_off0 := Vector3(s * w0, 0, 0)
			var top_off1 := Vector3(s * w1, 0, 0)
			st.add_vertex(b0 + off0)
			st.add_vertex(b1 + off1)
			st.add_vertex(t_p0 + top_off0)
			st.add_vertex(t_p0 + top_off0)
			st.add_vertex(b1 + off1)
			st.add_vertex(t_p1 + top_off1)

		# Top tufted edge of plume
		st.add_vertex(t_p0 - Vector3(w0, 0, 0))
		st.add_vertex(t_p1 - Vector3(w1, 0, 0))
		st.add_vertex(t_p0 + Vector3(w0, 0, 0))
		st.add_vertex(t_p0 + Vector3(w0, 0, 0))
		st.add_vertex(t_p1 - Vector3(w1, 0, 0))
		st.add_vertex(t_p1 + Vector3(w1, 0, 0))

	st.generate_normals()
	return st.commit()


# ==============================================================================
# 2. GIANT THIGH: Veiny bronzed shaft + heavy iron Sisyphus chains (len 1.28, r 0.40)
# ==============================================================================
static func _build_veiny_thigh(skin: Node3D, mats: Dictionary) -> void:
	# Main swollen muscular thigh core
	_add_mesh(skin, _cap(0.39, 1.28, 20), mats["skin"], Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "ThighCore")

	# Sculpted quad muscle ridges around shaft
	for i in range(4):
		var ang := float(i) * PI * 0.5 + 0.35
		_add_mesh(
			skin,
			_cap(0.16, 0.96, 12),
			mats["skin"],
			Vector3(cos(ang) * 0.27, 0.02, sin(ang) * 0.27),
			Vector3.ZERO,
			Vector3(1.0, 1.0, 0.95),
			"QuadMuscle_%d" % i
		)

	# Heavy raised vascular vein ridges snaking along the thigh
	for i in range(6):
		var ang := float(i) * TAU / 6.0
		var y_base := -0.34 + float(i % 3) * 0.28
		var r_v := 0.40
		var pos := Vector3(cos(ang) * r_v, y_base, sin(ang) * r_v)
		var rot := Vector3(24.0 * sin(ang), rad_to_deg(-ang), 28.0 * cos(ang))
		_add_mesh(skin, _cap(0.024, 0.46, 8), mats["vein"], pos, rot, Vector3.ONE, "ThighVeinA_%d" % i)
		var branch_ang := ang + 0.28
		_add_mesh(
			skin,
			_cap(0.017, 0.26, 8),
			mats["vein"],
			Vector3(cos(branch_ang) * (r_v - 0.01), y_base + 0.14, sin(branch_ang) * (r_v - 0.01)),
			Vector3(-26.0, rad_to_deg(-branch_ang), 22.0),
			Vector3.ONE,
			"ThighVeinB_%d" % i
		)

	# Two bolted iron collar shackles at top & bottom of thigh
	for idx in range(2):
		var cy := -0.44 if idx == 0 else 0.42
		_add_mesh(skin, _cyl(0.435, 0.435, 0.09, 20), mats["iron"], Vector3(0, cy, 0), Vector3.ZERO, Vector3.ONE, "ThighShackle_%d" % idx)
		for b in range(6):
			var ba := float(b) * TAU / 6.0
			_add_mesh(
				skin,
				_cyl(0.028, 0.028, 0.05, 8),
				mats["dark_bronze"],
				Vector3(cos(ba) * 0.44, cy, sin(ba) * 0.44),
				Vector3(0, rad_to_deg(-ba), 90),
				Vector3.ONE
			)

	# Heavy iron Sisyphus chain links coiled helically around the thigh
	_add_coiled_chain(skin, mats["iron"], 0.445, -0.42, 0.40, 2.2, 22, "ThighChain")


# ==============================================================================
# 3. BROKEN SHIN: Tilted Doric / Leaning Tower of Pisa Stone Shaft (len 1.58, r 0.46)
# ==============================================================================
static func _build_pisa_shin(skin: Node3D, mats: Dictionary) -> void:
	# Tilted Pisa tower pivot inside the shin bounds
	var tower := Node3D.new()
	tower.name = "PisaTowerRig"
	tower.rotation_degrees = Vector3(4.5, 0.0, -7.2)
	skin.add_child(tower)

	# Shadowed stone inner core + fluted Doric marble ribs
	_add_mesh(tower, _cyl(0.36, 0.38, 1.50, 20), mats["recess"], Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "TowerCore")
	var num_ribs := 12
	for i in range(num_ribs):
		var a := float(i) * TAU / float(num_ribs)
		_add_mesh(
			tower,
			_cyl(0.058, 0.062, 1.44, 10),
			mats["marble"],
			Vector3(cos(a) * 0.355, 0.0, sin(a) * 0.355),
			Vector3.ZERO,
			Vector3.ONE,
			"DoricRib_%d" % i
		)

	# 4 iconic angled Pisa gallery rings with miniature Romanesque colonnade pillars
	var tier_ys := [-0.52, -0.17, 0.18, 0.53]
	for t_idx in range(tier_ys.size()):
		var ty: float = tier_ys[t_idx]
		# Cornice floor & upper ring ledge
		_add_mesh(tower, _cyl(0.465, 0.455, 0.065, 22), mats["marble"], Vector3(0, ty - 0.10, 0), Vector3.ZERO, Vector3.ONE, "GalleryBase_%d" % t_idx)
		_add_mesh(tower, _cyl(0.475, 0.465, 0.045, 22), mats["marble"], Vector3(0, ty + 0.10, 0), Vector3.ZERO, Vector3.ONE, "GalleryTop_%d" % t_idx)
		_add_mesh(tower, _torus(0.435, 0.475, 22, 8), mats["recess"], Vector3(0, ty + 0.125, 0), Vector3.ZERO, Vector3.ONE, "GalleryTrim_%d" % t_idx)

		# 10 Pisa arcade columns around the tier
		var num_cols := 10
		for c in range(num_cols):
			var ca := float(c) * TAU / float(num_cols) + float(t_idx) * 0.15
			var px := cos(ca) * 0.425
			var pz := sin(ca) * 0.425
			_add_mesh(tower, _cyl(0.030, 0.034, 0.17, 8), mats["marble"], Vector3(px, ty, pz), Vector3.ZERO, Vector3.ONE, "PisaCol_%d_%d" % [t_idx, c])
			# Tiny capital & arch block atop each column
			_add_mesh(tower, _box(Vector3(0.075, 0.035, 0.075)), mats["marble"], Vector3(px, ty + 0.085, pz), Vector3(0, rad_to_deg(-ca), 0), Vector3.ONE)

	# Raised glowing-bronze / purple comedy veins bursting along the Pisa marble shaft
	for v_idx in range(6):
		var va := float(v_idx) * TAU / 6.0 + 0.25
		var vy := -0.35 + float(v_idx % 3) * 0.34
		_add_mesh(
			tower,
			_cap(0.025, 0.48, 8),
			mats["pisa_vein"],
			Vector3(cos(va) * 0.42, vy, sin(va) * 0.42),
			Vector3(18.0 * sin(va), rad_to_deg(-va), 24.0 * cos(va)),
			Vector3.ONE,
			"PisaGlowVein_%d" % v_idx
		)
		_add_mesh(
			tower,
			_cap(0.018, 0.26, 8),
			mats["pisa_vein"],
			Vector3(cos(va + 0.32) * 0.41, vy + 0.16, sin(va + 0.32) * 0.41),
			Vector3(-22.0, rad_to_deg(-(va + 0.32)), -18.0),
			Vector3.ONE
		)

	# Heavy Sisyphus iron anchor collars & bolted chains wrapped around the tilted shaft
	for c_idx in range(2):
		var cy := -0.35 if c_idx == 0 else 0.36
		_add_mesh(tower, _cyl(0.49, 0.49, 0.07, 22), mats["iron"], Vector3(0, cy, 0), Vector3.ZERO, Vector3.ONE, "PisaIronBand_%d" % c_idx)
		for b in range(8):
			var ba := float(b) * TAU / 8.0
			_add_mesh(
				tower,
				_cyl(0.028, 0.028, 0.05, 8),
				mats["bronze"],
				Vector3(cos(ba) * 0.495, cy, sin(ba) * 0.495),
				Vector3(0, rad_to_deg(-ba), 90),
				Vector3.ONE
			)

	_add_coiled_chain(tower, mats["iron"], 0.495, -0.36, 0.38, 1.8, 22, "PisaChain")


# ==============================================================================
# 4. GIANT FOOT: Chiseled Pisa bell-tower cap / Greek greave-foot (+Z toward tip, 0.90 x 0.62 x 1.10)
# ==============================================================================
static func _build_pisa_foot(skin: Node3D, mats: Dictionary) -> void:
	# Stepped travertine marble pedestal sole
	_add_mesh(skin, _box(Vector3(0.88, 0.14, 1.00)), mats["recess"], Vector3(0, -0.23, -0.02), Vector3.ZERO, Vector3.ONE, "PedestalSole")
	_add_mesh(skin, _box(Vector3(0.84, 0.28, 0.92)), mats["marble"], Vector3(0, -0.04, -0.04), Vector3.ZERO, Vector3.ONE, "MarbleFootBlock")
	_add_mesh(skin, _box(Vector3(0.88, 0.08, 0.96)), mats["marble"], Vector3(0, 0.12, -0.04), Vector3.ZERO, Vector3.ONE, "PedestalLedge")

	# Pisa bell-tower cap / octagonal turret rising from the ankle/heel
	var turret_pos := Vector3(0, 0.25, -0.14)
	_add_mesh(skin, _cyl(0.32, 0.36, 0.22, 16), mats["recess"], turret_pos, Vector3.ZERO, Vector3.ONE, "BellTurretCore")
	_add_mesh(skin, _cyl(0.37, 0.37, 0.055, 16), mats["marble"], turret_pos + Vector3(0, 0.12, 0), Vector3.ZERO, Vector3.ONE, "BellTurretCap")
	for i in range(8):
		var a := float(i) * TAU / 8.0
		_add_mesh(
			skin,
			_cyl(0.032, 0.035, 0.18, 8),
			mats["marble"],
			turret_pos + Vector3(cos(a) * 0.33, 0.0, sin(a) * 0.33),
			Vector3.ZERO,
			Vector3.ONE,
			"BellCol_%d" % i
		)

	# Armored bronze Spartan greave instep plate & sandal straps
	_add_mesh(skin, _box(Vector3(0.64, 0.16, 0.56)), mats["bronze"], Vector3(0, 0.17, 0.14), Vector3(14, 0, 0), Vector3.ONE, "BronzeInstepGuard")
	_add_mesh(skin, _box(Vector3(0.88, 0.06, 0.12)), mats["leather"], Vector3(0, 0.08, 0.26), Vector3.ZERO, Vector3.ONE, "SandalStrapFront")
	_add_mesh(skin, _box(Vector3(0.88, 0.06, 0.12)), mats["leather"], Vector3(0, 0.08, -0.02), Vector3.ZERO, Vector3.ONE, "SandalStrapMid")

	# Heavy iron shackle ring around heel/ankle
	_add_mesh(skin, _torus(0.36, 0.41, 18, 8), mats["iron"], Vector3(0, 0.16, -0.14), Vector3.ZERO, Vector3.ONE, "AnkleShackle")

	# 5 massive sculpted marble/bronze toes at +Z
	var toe_xs := [-0.30, -0.14, 0.02, 0.17, 0.31]
	var toe_radii := [0.125, 0.105, 0.095, 0.085, 0.072]
	var toe_zs := [0.49, 0.50, 0.48, 0.45, 0.41]
	for i in range(5):
		var tx: float = toe_xs[i]
		var tr: float = toe_radii[i]
		var tz: float = toe_zs[i]
		_add_mesh(
			skin,
			_cap(tr, tr * 2.5, 12),
			mats["marble"],
			Vector3(tx, -0.12, tz),
			Vector3(85, 0, 0),
			Vector3.ONE,
			"SculptedToe_%d" % i
		)
		# Bronze armored toenail cap
		_add_mesh(
			skin,
			_box(Vector3(tr * 1.25, 0.04, tr * 1.1)),
			mats["bronze"],
			Vector3(tx, -0.12 + tr * 0.85, tz + tr * 0.35),
			Vector3(10, 0, 0),
			Vector3.ONE,
			"ToeArmor_%d" % i
		)


# ==============================================================================
# Shared Helper: Coiled Heavy Iron Sisyphus Chain Links
# ==============================================================================
static func _add_coiled_chain(
	parent: Node3D,
	mat: Material,
	radius: float,
	y_start: float,
	y_end: float,
	turns: float,
	num_links: int,
	prefix: String
) -> void:
	for i in range(num_links):
		var t := float(i) / float(maxi(num_links - 1, 1))
		var ang := t * turns * TAU
		var y := lerpf(y_start, y_end, t)
		var pos := Vector3(cos(ang) * radius, y, sin(ang) * radius)
		# Tangent orientation along helix + alternating 90-degree link twist
		var twist := 90.0 if (i % 2 == 1) else 0.0
		var rot := Vector3(16.0 + twist * 0.5, rad_to_deg(-ang), 75.0 + twist)
		_add_mesh(
			parent,
			_torus(0.035, 0.065, 12, 6),
			mat,
			pos,
			rot,
			Vector3(1.35, 1.0, 0.95),
			"%s_%d" % [prefix, i]
		)
