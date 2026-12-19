extends RefCounted
## Prototype 4: Sculpted Organic Greek Colossus
## Uses Godot 4.6.1 SurfaceTool + ArrayMesh with smooth normals, parallel-transport
## 3D vein tubes, and sculpted Greco-Roman / Leaning Tower of Pisa architecture.


static func get_display_name() -> String:
	return "4. Sculpted Organic Greek Colossus"


static func get_tagline() -> String:
	return "Smooth-sculpted SurfaceTool muscular Greek torso + spiraled leaning Pisa shaft"


static func apply_to_player(torso: Node3D, thigh: Node3D, shin: Node3D, foot: Node3D) -> void:
	var mats := _create_palette()

	if torso != null:
		var torso_skin := _prepare_visual_skin(torso)
		_build_torso_visuals(torso_skin, mats)

	if thigh != null:
		var thigh_skin := _prepare_visual_skin(thigh)
		_build_thigh_visuals(thigh_skin, mats)

	if shin != null:
		var shin_skin := _prepare_visual_skin(shin)
		_build_pisa_shin_visuals(shin_skin, mats)

	if foot != null:
		var foot_skin := _prepare_visual_skin(foot)
		_build_foot_visuals(foot_skin, mats)


# ------------------------------------------------------------------------------
# Setup & Materials
# ------------------------------------------------------------------------------

static func _prepare_visual_skin(parent: Node3D) -> Node3D:
	var existing := parent.get_node_or_null("VisualSkin")
	if existing != null:
		parent.remove_child(existing)
		existing.queue_free()

	_hide_default_meshes(parent)

	var skin := Node3D.new()
	skin.name = "VisualSkin"
	parent.add_child(skin)
	return skin


static func _hide_default_meshes(node: Node3D) -> void:
	for child in node.get_children():
		if child.name == "VisualSkin":
			continue
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
		if child is Node3D and not (child is CollisionShape3D):
			_hide_default_meshes(child as Node3D)


static func _create_palette() -> Dictionary:
	var cloth_mat := _make_vc_material(0.82, 0.0)
	cloth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return {
		"skin": _make_vc_material(0.52, 0.04),
		"vein": _make_vc_material(0.30, 0.08),
		"marble": _make_vc_material(0.66, 0.03),
		"gold": _make_vc_material(0.24, 0.88),
		"cloth": cloth_mat,
		"hair": _make_vc_material(0.68, 0.02),
	}


static func _make_vc_material(roughness: float, metallic: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = roughness
	mat.metallic = metallic
	return mat


static func _add_mesh_node(
	parent: Node3D,
	node_name: String,
	mesh: ArrayMesh,
	xform: Transform3D = Transform3D.IDENTITY
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.transform = xform
	parent.add_child(mi)
	return mi


static func _finish_st(st: SurfaceTool, mat: Material) -> ArrayMesh:
	st.generate_normals()
	st.set_material(mat)
	return st.commit()


# ------------------------------------------------------------------------------
# Core SurfaceTool Mesh Builders (Lathe, Parallel-Transport Tubes, Vein Curves)
# ------------------------------------------------------------------------------

static func _add_ring_grid_indices(
	st: SurfaceTool,
	base_idx: int,
	ring_count: int,
	seg_count: int
) -> void:
	for i in range(ring_count - 1):
		var r0 := base_idx + i * seg_count
		var r1 := base_idx + (i + 1) * seg_count
		for j in range(seg_count):
			var j_next := (j + 1) % seg_count
			var v00 := r0 + j
			var v10 := r1 + j
			var v01 := r0 + j_next
			var v11 := r1 + j_next
			st.add_index(v00)
			st.add_index(v10)
			st.add_index(v01)
			st.add_index(v10)
			st.add_index(v11)
			st.add_index(v01)


static func _append_tube(
	st: SurfaceTool,
	points: PackedVector3Array,
	radii: PackedFloat32Array,
	colors: PackedColorArray,
	radial_segs: int,
	cap_start: bool,
	cap_end: bool,
	vertex_counter: Array
) -> void:
	var count := points.size()
	if count < 2:
		return

	var base_idx: int = vertex_counter[0]
	var prev_t := (points[1] - points[0]).normalized()
	if prev_t.length_squared() < 0.0001:
		prev_t = Vector3.UP

	var ref := Vector3.RIGHT if absf(prev_t.dot(Vector3.RIGHT)) < 0.85 else Vector3.FORWARD
	var n_vec := (ref - prev_t * ref.dot(prev_t)).normalized()
	var b_vec := n_vec.cross(prev_t).normalized()

	for i in range(count):
		var tangent: Vector3
		if i == 0:
			tangent = (points[1] - points[0]).normalized()
		elif i == count - 1:
			tangent = (points[count - 1] - points[count - 2]).normalized()
		else:
			tangent = (points[i + 1] - points[i - 1]).normalized()
		if tangent.length_squared() < 0.0001:
			tangent = prev_t

		if i > 0:
			var rot := Quaternion(prev_t, tangent)
			n_vec = (rot * n_vec)
			n_vec = (n_vec - tangent * n_vec.dot(tangent)).normalized()
			b_vec = n_vec.cross(tangent).normalized()
		prev_t = tangent

		var r := radii[i]
		var col := colors[i]
		var v_uv := float(i) / float(count - 1)

		for j in range(radial_segs):
			var theta := (float(j) / float(radial_segs)) * TAU
			var radial := cos(theta) * n_vec + sin(theta) * b_vec
			st.set_smooth_group(0)
			st.set_color(col)
			st.set_uv(Vector2(float(j) / float(radial_segs), v_uv))
			st.add_vertex(points[i] + radial * r)

	vertex_counter[0] += count * radial_segs
	_add_ring_grid_indices(st, base_idx, count, radial_segs)

	if cap_start:
		var c0_idx: int = vertex_counter[0]
		st.set_smooth_group(0)
		st.set_color(colors[0])
		st.set_uv(Vector2(0.5, 0.0))
		st.add_vertex(points[0])
		vertex_counter[0] += 1
		for j in range(radial_segs):
			var j_next := (j + 1) % radial_segs
			st.add_index(c0_idx)
			st.add_index(base_idx + j)
			st.add_index(base_idx + j_next)

	if cap_end:
		var c1_idx: int = vertex_counter[0]
		var last_ring := base_idx + (count - 1) * radial_segs
		st.set_smooth_group(0)
		st.set_color(colors[count - 1])
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(points[count - 1])
		vertex_counter[0] += 1
		for j in range(radial_segs):
			var j_next := (j + 1) % radial_segs
			st.add_index(c1_idx)
			st.add_index(last_ring + j_next)
			st.add_index(last_ring + j)


static func _append_vein_curve(
	st: SurfaceTool,
	pts: PackedVector3Array,
	base_radius: float,
	pulse_freq: float,
	radial_segs: int,
	base_col: Color,
	peak_col: Color,
	vertex_counter: Array
) -> void:
	var n := pts.size()
	if n < 2:
		return
	var radii := PackedFloat32Array()
	var colors := PackedColorArray()
	radii.resize(n)
	colors.resize(n)
	for i in range(n):
		var t := float(i) / float(n - 1)
		var end_taper := pow(maxf(0.05, sin(PI * t)), 0.42)
		var pulse := 1.0 + 0.28 * sin(t * pulse_freq * TAU)
		radii[i] = base_radius * end_taper * pulse
		var highlight := 0.5 + 0.5 * sin(t * pulse_freq * TAU)
		colors[i] = base_col.lerp(peak_col, highlight * 0.65)
	_append_tube(st, pts, radii, colors, radial_segs, true, true, vertex_counter)


static func _append_oriented_cylinder(
	st: SurfaceTool,
	p0: Vector3,
	p1: Vector3,
	r0: float,
	r1: float,
	col0: Color,
	col1: Color,
	segs: int,
	cap_ends: bool,
	vertex_counter: Array
) -> void:
	var pts := PackedVector3Array([p0, p1])
	var rads := PackedFloat32Array([r0, r1])
	var cols := PackedColorArray([col0, col1])
	_append_tube(st, pts, rads, cols, segs, cap_ends, cap_ends, vertex_counter)


# ------------------------------------------------------------------------------
# 1. TORSO: Muscular Greek Warrior + Sinusoidal Veins + Head/Beard/Laurel + Loincloth + Stubby Legs
# ------------------------------------------------------------------------------

static func _build_torso_visuals(skin: Node3D, mats: Dictionary) -> void:
	var skin_col := Color(0.95, 0.69, 0.52)
	var highlight_col := Color(1.0, 0.80, 0.63)
	var crevice_col := Color(0.67, 0.39, 0.29)

	# A. Sculpted Muscular V-Tapered Torso
	_add_mesh_node(
		skin,
		"GreekMuscularTorso",
		_build_greek_torso_mesh(mats["skin"], skin_col, highlight_col, crevice_col)
	)

	# B. Sculpted Muscular Arms (Heroic Straining Pose)
	_add_mesh_node(
		skin,
		"LeftHeroArm",
		_build_greek_arm_mesh(-1.0, mats["skin"], skin_col, highlight_col, crevice_col)
	)
	_add_mesh_node(
		skin,
		"RightHeroArm",
		_build_greek_arm_mesh(1.0, mats["skin"], skin_col, highlight_col, crevice_col)
	)

	# C. Sinusoidal 3D Vein Tubes across Chest, Biceps & Forearms
	_add_mesh_node(skin, "TorsoVeinNetwork", _build_torso_veins_mesh(mats["vein"]))

	# D. Chiseled Greek Head + Curly Beard + Hair + Eyes + Radiant Gold Laurel Wreath
	_build_greek_head_and_wreath(skin, mats, skin_col, highlight_col, crevice_col)

	# E. Draped Wavy Greek Loincloth & Gold Belt
	_add_mesh_node(skin, "GreekLoincloth", _build_loincloth_mesh(mats["cloth"]))
	_add_mesh_node(skin, "GoldGreekBelt", _build_gold_belt_mesh(mats["gold"]))

	# F. Two Sculpted Muscular Stubby Normal Legs at (±0.22, -0.46, 0)
	_add_mesh_node(
		skin,
		"StubbyLeftLeg",
		_build_stubby_greek_leg_mesh(mats["skin"]),
		Transform3D(Basis.IDENTITY, Vector3(-0.22, -0.46, 0.0))
	)
	_add_mesh_node(
		skin,
		"StubbyRightLeg",
		_build_stubby_greek_leg_mesh(mats["skin"]),
		Transform3D(Basis.IDENTITY, Vector3(0.22, -0.46, 0.0))
	)


static func _build_greek_torso_mesh(
	mat: Material,
	skin_col: Color,
	highlight_col: Color,
	crevice_col: Color
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var u_steps := 36
	var v_steps := 36
	var base_idx := 0

	for i in range(u_steps):
		var u := float(i) / float(u_steps - 1)
		var y := lerpf(-0.34, 0.43, u)

		# Base heroic V-taper silhouette
		var rx := 0.24
		var rz := 0.175
		if u < 0.25:
			var t := u / 0.25
			rx = lerpf(0.27, 0.225, smoothstep(0.0, 1.0, t))
			rz = lerpf(0.19, 0.165, smoothstep(0.0, 1.0, t))
		elif u < 0.72:
			var t := (u - 0.25) / 0.47
			rx = lerpf(0.225, 0.395, pow(t, 0.85))
			rz = lerpf(0.165, 0.235, pow(t, 0.9))
		elif u < 0.88:
			var t := (u - 0.72) / 0.16
			rx = lerpf(0.395, 0.23, smoothstep(0.0, 1.0, t))
			rz = lerpf(0.235, 0.165, smoothstep(0.0, 1.0, t))
		else:
			var t := (u - 0.88) / 0.12
			rx = lerpf(0.23, 0.118, smoothstep(0.0, 1.0, t))
			rz = lerpf(0.165, 0.120, smoothstep(0.0, 1.0, t))

		for j in range(v_steps):
			var theta := (float(j) / float(v_steps)) * TAU
			var cx := cos(theta)
			var sz := sin(theta)
			# -Z is forward
			var front := maxf(0.0, -sz)
			var back := maxf(0.0, sz)
			var lat_side := absf(cx)

			var r_x := rx
			var r_z := rz
			var shade := 0.0 # >0 highlight, <0 crevice

			# 1. Sculpted Pec Shelf (u in 0.54..0.78, front)
			if u > 0.50 and u < 0.82 and front > 0.15:
				var pec_v := exp(-pow((u - 0.66) / 0.105, 2.0))
				var pec_h := exp(-pow((lat_side - 0.46) / 0.28, 2.0))
				var sternum_cleft := exp(-pow(cx / 0.11, 2.0))
				var pec_bulge := pec_v * pec_h * front * 0.058
				var cleft_cut := pec_v * sternum_cleft * front * 0.028
				r_z += pec_bulge - cleft_cut
				shade += pec_v * pec_h * front * 0.45 - pec_v * sternum_cleft * front * 0.75

			# 2. Sculpted 6-Pack Abs (u in 0.14..0.52, front)
			if u > 0.12 and u < 0.54 and front > 0.28:
				var ab_zone := sin(clampf((u - 0.12) / 0.42, 0.0, 1.0) * PI)
				var ab_rows := absf(sin((u - 0.12) / 0.42 * 3.0 * PI))
				var ab_h := exp(-pow((lat_side - 0.22) / 0.16, 2.0))
				var linea_alba := exp(-pow(cx / 0.085, 2.0))
				var ab_bump := ab_zone * pow(ab_rows, 0.65) * ab_h * front * 0.032
				var ab_grooves := ab_zone * (1.0 - pow(ab_rows, 0.65)) * 0.012 + ab_zone * linea_alba * 0.016
				r_z += ab_bump - ab_grooves * front
				shade += ab_bump * 10.0 - ab_grooves * front * 24.0

			# 3. Serratus / Rib Flanks (u in 0.36..0.60, sides)
			if u > 0.34 and u < 0.62 and lat_side > 0.55:
				var rib_wave := sin((u - 0.34) * 42.0) * 0.008 * pow(lat_side, 2.0)
				r_x += rib_wave
				shade += rib_wave * 20.0

			# 4. Muscular Back Lats & Spinal Furrow (back > 0.15)
			if u > 0.22 and u < 0.85 and back > 0.15:
				var lat_v := exp(-pow((u - 0.64) / 0.22, 2.0))
				var spine_cut := exp(-pow(cx / 0.12, 2.0))
				var lat_ridge := exp(-pow((lat_side - 0.48) / 0.28, 2.0))
				r_z += lat_v * lat_ridge * back * 0.038 - lat_v * spine_cut * back * 0.025
				r_x += lat_v * lat_side * 0.024
				shade += lat_v * lat_ridge * back * 0.35 - lat_v * spine_cut * back * 0.70

			# 5. Heroic Traps leading into Neck (u > 0.78)
			if u > 0.76:
				var trap_t := exp(-pow((u - 0.85) / 0.06, 2.0))
				r_z += trap_t * back * 0.028

			var pos := Vector3(cx * r_x, y, sz * r_z)
			var col := skin_col
			if shade >= 0.0:
				col = skin_col.lerp(highlight_col, clampf(shade, 0.0, 0.75))
			else:
				col = skin_col.lerp(crevice_col, clampf(-shade, 0.0, 0.85))

			st.set_smooth_group(0)
			st.set_color(col)
			st.set_uv(Vector2(float(j) / float(v_steps), u))
			st.add_vertex(pos)

	_add_ring_grid_indices(st, base_idx, u_steps, v_steps)

	# Bottom & top caps
	var c_bot := u_steps * v_steps
	st.set_smooth_group(0)
	st.set_color(crevice_col)
	st.set_uv(Vector2(0.5, 0.0))
	st.add_vertex(Vector3(0.0, -0.34, 0.0))
	for j in range(v_steps):
		st.add_index(c_bot)
		st.add_index(j)
		st.add_index((j + 1) % v_steps)

	var c_top := c_bot + 1
	var top_ring := (u_steps - 1) * v_steps
	st.set_smooth_group(0)
	st.set_color(skin_col)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(Vector3(0.0, 0.43, 0.0))
	for j in range(v_steps):
		st.add_index(c_top)
		st.add_index(top_ring + (j + 1) % v_steps)
		st.add_index(top_ring + j)

	return _finish_st(st, mat)


static func _arm_spine_points(side: float) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(side * 0.34, 0.25, -0.01),
		Vector3(side * 0.43, 0.19, -0.03),
		Vector3(side * 0.48, 0.07, -0.06),
		Vector3(side * 0.49, -0.03, -0.09),
		Vector3(side * 0.46, -0.10, -0.17),
		Vector3(side * 0.42, -0.14, -0.25),
		Vector3(side * 0.39, -0.16, -0.31),
	])


static func _build_greek_arm_mesh(
	side: float,
	mat: Material,
	skin_col: Color,
	highlight_col: Color,
	crevice_col: Color
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ctrl := _arm_spine_points(side)
	var samples := 26
	var pts := PackedVector3Array()
	var rads := PackedFloat32Array()
	var cols := PackedColorArray()
	pts.resize(samples)
	rads.resize(samples)
	cols.resize(samples)

	for i in range(samples):
		var t := float(i) / float(samples - 1)
		pts[i] = _sample_polyline(ctrl, t)
		# Deltoid -> Bicep -> Elbow -> Forearm -> Wrist -> Clenched Fist
		var r := 0.085
		var col := skin_col
		if t < 0.22:
			var u := t / 0.22
			r = lerpf(0.115, 0.135, sin(u * PI * 0.7))
			col = skin_col.lerp(highlight_col, 0.35 * sin(u * PI))
		elif t < 0.46:
			var u := (t - 0.22) / 0.24
			r = lerpf(0.125, 0.080, pow(u, 1.3)) + 0.025 * sin(u * PI)
			col = skin_col.lerp(highlight_col, 0.3 * sin(u * PI))
		elif t < 0.76:
			var u := (t - 0.46) / 0.30
			r = lerpf(0.080, 0.064, u) + 0.032 * sin(pow(u, 0.65) * PI)
			col = skin_col.lerp(crevice_col, 0.15 * (1.0 - sin(u * PI)))
		else:
			var u := (t - 0.76) / 0.24
			r = lerpf(0.064, 0.092, sin(u * PI * 0.85))
			col = skin_col.lerp(crevice_col, 0.2 * u)
		rads[i] = r
		cols[i] = col

	var vc := [0]
	_append_tube(st, pts, rads, cols, 16, true, true, vc)
	return _finish_st(st, mat)


static func _build_torso_veins_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var vein_base := Color(0.42, 0.22, 0.36)
	var vein_peak := Color(0.62, 0.30, 0.40)

	for side: float in [-1.0, 1.0]:
		# Chest / Pec sinusoidal vein
		var chest_pts := PackedVector3Array()
		for i in range(16):
			var t := float(i) / 15.0
			var x := side * lerpf(0.32, 0.08, t)
			var y := lerpf(0.24, 0.07, t) + 0.026 * sin(t * 3.0 * PI)
			var z := -0.225 - 0.030 * sin(t * PI) + 0.008 * cos(t * 4.0 * PI)
			chest_pts.append(Vector3(x, y, z))
		_append_vein_curve(st, chest_pts, 0.013, 3.0, 8, vein_base, vein_peak, vc)

		# Secondary lower ab / rib vein
		var ab_pts := PackedVector3Array()
		for i in range(12):
			var t := float(i) / 11.0
			var x := side * lerpf(0.23, 0.13, t) + side * 0.012 * sin(t * 2.5 * PI)
			var y := lerpf(-0.16, 0.06, t)
			var z := -0.185 - 0.018 * sin(t * PI)
			ab_pts.append(Vector3(x, y, z))
		_append_vein_curve(st, ab_pts, 0.009, 2.5, 7, vein_base, vein_peak, vc)

		# Bicep & Forearm sinusoidal vein riding along the outer/front arm ridge
		var arm_ctrl := _arm_spine_points(side)
		var arm_vein := PackedVector3Array()
		for i in range(18):
			var t := lerpf(0.16, 0.80, float(i) / 17.0)
			var p := _sample_polyline(arm_ctrl, t)
			var offset_dir := Vector3(side * 0.35, 0.15, -0.92).normalized()
			var r_surf := 0.105 if t < 0.48 else 0.086
			var wiggle := Vector3(side * 0.014 * sin(t * 24.0), 0.012 * cos(t * 20.0), 0.0)
			arm_vein.append(p + offset_dir * (r_surf + 0.005) + wiggle)
		_append_vein_curve(st, arm_vein, 0.011, 4.0, 8, vein_base, vein_peak, vc)

	return _finish_st(st, mat)


static func _build_greek_head_and_wreath(
	skin: Node3D,
	mats: Dictionary,
	skin_col: Color,
	highlight_col: Color,
	crevice_col: Color
) -> void:
	# 1. Chiseled Greek Head (center around y=0.58, z=-0.02)
	var head_st := SurfaceTool.new()
	head_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_steps := 24
	var v_steps := 28
	for i in range(u_steps):
		var u := float(i) / float(u_steps - 1)
		var phi := lerpf(0.08, PI - 0.08, u) # Avoid zero-area degenerate pole rings
		var y := 0.57 - cos(phi) * 0.215
		var ring_r := sin(phi) * 0.195

		for j in range(v_steps):
			var theta := (float(j) / float(v_steps)) * TAU
			var cx := cos(theta)
			var sz := sin(theta)
			var front := maxf(0.0, -sz)
			var rx := ring_r * 0.90
			var rz := ring_r * 1.05
			var shade := 0.0

			# Square heroic jawline (lower third)
			if u > 0.14 and u < 0.42 and front > 0.2:
				rx *= 1.08
				rz += 0.018 * front

			# Brow ridge (u ~ 0.62)
			var brow := exp(-pow((u - 0.62) / 0.065, 2.0)) * front
			rz += brow * 0.030
			shade += brow * 0.35

			# Sunken eye sockets beneath brow (u ~ 0.54)
			var eye_socket := exp(-pow((u - 0.54) / 0.055, 2.0)) * exp(-pow((absf(cx) - 0.38) / 0.18, 2.0)) * front
			rz -= eye_socket * 0.028
			shade -= eye_socket * 0.65

			# Strong Greek nose bridge (u in 0.38..0.60, center front)
			var nose_v := exp(-pow((u - 0.48) / 0.09, 2.0))
			var nose_h := exp(-pow(cx / 0.13, 2.0))
			if front > 0.4:
				rz += nose_v * nose_h * front * 0.052
				shade += nose_v * nose_h * 0.45

			var col := skin_col.lerp(highlight_col, clampf(shade, 0.0, 0.7))
			if shade < 0.0:
				col = skin_col.lerp(crevice_col, clampf(-shade, 0.0, 0.85))

			head_st.set_smooth_group(0)
			head_st.set_color(col)
			head_st.set_uv(Vector2(float(j) / float(v_steps), u))
			head_st.add_vertex(Vector3(cx * rx, y, sz * rz - 0.02))

	_add_ring_grid_indices(head_st, 0, u_steps, v_steps)
	var hc_bot := u_steps * v_steps
	head_st.set_smooth_group(0)
	head_st.set_color(crevice_col)
	head_st.set_uv(Vector2(0.5, 0.0))
	head_st.add_vertex(Vector3(0.0, 0.57 - 0.215, -0.02))
	for j in range(v_steps):
		head_st.add_index(hc_bot)
		head_st.add_index(j)
		head_st.add_index((j + 1) % v_steps)

	var hc_top := hc_bot + 1
	var htop_ring := (u_steps - 1) * v_steps
	head_st.set_smooth_group(0)
	head_st.set_color(skin_col)
	head_st.set_uv(Vector2(0.5, 1.0))
	head_st.add_vertex(Vector3(0.0, 0.57 + 0.215, -0.02))
	for j in range(v_steps):
		head_st.add_index(hc_top)
		head_st.add_index(htop_ring + (j + 1) % v_steps)
		head_st.add_index(htop_ring + j)

	_add_mesh_node(skin, "GreekHead", _finish_st(head_st, mats["skin"]))

	# 2. Expressive Slapstick Greek Eyes
	var eye_st := SurfaceTool.new()
	eye_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc_eye := [0]
	for side in [-1.0, 1.0]:
		var eye_pos := Vector3(side * 0.068, 0.59, -0.195)
		_append_oriented_cylinder(
			eye_st,
			eye_pos + Vector3(0, 0, 0.025),
			eye_pos - Vector3(0, 0, 0.015),
			0.036,
			0.026,
			Color(0.98, 0.97, 0.94),
			Color(0.98, 0.97, 0.94),
			12,
			true,
			vc_eye
		)
		_append_oriented_cylinder(
			eye_st,
			eye_pos - Vector3(0, 0, 0.014),
			eye_pos - Vector3(0, 0, 0.024),
			0.019,
			0.012,
			Color(0.10, 0.09, 0.12),
			Color(0.06, 0.06, 0.08),
			10,
			true,
			vc_eye
		)
	_add_mesh_node(skin, "GreekEyes", _finish_st(eye_st, mats["cloth"]))

	# 3. Sculpted Curly Greek Beard & Wavy Hair
	_add_mesh_node(skin, "GreekBeardAndHair", _build_beard_and_hair_mesh(mats["hair"]))

	# 4. Radiant Gold Laurel Wreath
	_add_mesh_node(skin, "GoldLaurelWreath", _build_laurel_wreath_mesh(mats["gold"]))


static func _build_beard_and_hair_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hair_dark := Color(0.20, 0.13, 0.10)
	var hair_hi := Color(0.36, 0.24, 0.17)
	var vc := [0]

	# Sculpted curly beard locks wrapping around lower jaw/chin
	for k in range(9):
		var frac := (float(k) / 8.0) - 0.5 # -0.5 .. +0.5
		var angle := frac * 1.95
		var bx := sin(angle) * 0.168
		var bz := -cos(angle) * 0.178 - 0.02
		var len_scale := 1.0 - absf(frac) * 0.45
		var lock_pts := PackedVector3Array([
			Vector3(bx * 0.96, 0.50, bz * 0.96),
			Vector3(bx * 1.05, 0.44 - 0.02 * len_scale, bz * 1.06 - 0.025),
			Vector3(bx * 0.92, 0.37 - 0.05 * len_scale, bz * 0.95 - 0.03),
		])
		var lock_rads := PackedFloat32Array([0.036, 0.044 * len_scale, 0.016])
		var lock_cols := PackedColorArray([hair_dark, hair_hi, hair_dark])
		_append_tube(st, lock_pts, lock_rads, lock_cols, 8, true, true, vc)

	# Mustache curls framing the heroic scowl
	for side in [-1.0, 1.0]:
		var stache_pts := PackedVector3Array([
			Vector3(side * 0.015, 0.495, -0.222),
			Vector3(side * 0.068, 0.482, -0.205),
			Vector3(side * 0.115, 0.460, -0.175),
		])
		_append_tube(
			st,
			stache_pts,
			PackedFloat32Array([0.022, 0.026, 0.016]),
			PackedColorArray([hair_hi, hair_hi, hair_dark]),
			8,
			true,
			true,
			vc
		)

	# Sculpted wavy Greek crown hair (back & top curls)
	for c in range(14):
		var theta := -0.35 + (float(c) / 13.0) * (PI + 0.70) # across back/sides (+Z)
		var dir_x := cos(theta)
		var dir_z := sin(theta)
		var p_top := Vector3(dir_x * 0.12, 0.75, dir_z * 0.13 - 0.02)
		var p_mid := Vector3(dir_x * 0.195, 0.67, dir_z * 0.205 - 0.02)
		var p_low := Vector3(dir_x * 0.185, 0.56, dir_z * 0.195 - 0.02)
		_append_tube(
			st,
			PackedVector3Array([p_top, p_mid, p_low]),
			PackedFloat32Array([0.042, 0.052, 0.030]),
			PackedColorArray([hair_hi, hair_hi, hair_dark]),
			8,
			true,
			true,
			vc
		)

	return _finish_st(st, mat)


static func _build_laurel_wreath_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gold_bright := Color(1.0, 0.84, 0.30)
	var gold_deep := Color(0.78, 0.56, 0.14)
	var vc := [0]

	# Curved gold headband arc around forehead & temples
	var band_pts := PackedVector3Array()
	var band_rads := PackedFloat32Array()
	var band_cols := PackedColorArray()
	var band_steps := 18
	for i in range(band_steps):
		var t := float(i) / float(band_steps - 1)
		var ang := lerpf(-2.4, 2.4, t) # wraps from back-left around front/sides to back-right
		var rx := sin(ang) * 0.202
		var rz := cos(ang) * 0.215 - 0.02
		var y := 0.695 + 0.035 * cos(ang * 0.7)
		band_pts.append(Vector3(rx, y, rz))
		band_rads.append(0.014)
		band_cols.append(gold_deep)
	_append_tube(st, band_pts, band_rads, band_cols, 7, true, true, vc)

	# 16 Sculpted Gold Laurel Leaves fanning upward along both sides
	for side: float in [-1.0, 1.0]:
		for k in range(8):
			var t := float(k) / 7.0
			var ang := side * lerpf(0.32, 2.25, t)
			var base_p := Vector3(sin(ang) * 0.205, 0.70 + 0.025 * cos(ang * 0.7), cos(ang) * 0.215 - 0.02)
			var tangent_dir := Vector3(cos(ang) * side, 0.55, -sin(ang) * side).normalized()
			var out_dir := Vector3(sin(ang), 0.35, cos(ang)).normalized()
			var leaf_tip := base_p + (tangent_dir * 0.65 + out_dir * 0.35 + Vector3.UP * 0.45).normalized() * 0.095
			var leaf_mid := base_p.lerp(leaf_tip, 0.52) + out_dir * 0.012
			_append_tube(
				st,
				PackedVector3Array([base_p, leaf_mid, leaf_tip]),
				PackedFloat32Array([0.008, 0.026, 0.004]),
				PackedColorArray([gold_deep, gold_bright, gold_bright]),
				6,
				true,
				true,
				vc
			)

	return _finish_st(st, mat)


static func _build_loincloth_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var linen_light := Color(0.97, 0.94, 0.88)
	var linen_shadow := Color(0.78, 0.73, 0.64)
	var crimson := Color(0.78, 0.16, 0.18)

	var u_steps := 14
	var v_steps := 40
	for i in range(u_steps):
		var h_frac := float(i) / float(u_steps - 1) # 0 = bottom hem, 1 = waist belt
		var u := 1.0 - h_frac # 1 at hem, 0 at waist
		var y := lerpf(-0.20, -0.50, u)
		for j in range(v_steps):
			var theta := (float(j) / float(v_steps)) * TAU
			var cx := cos(theta)
			var sz := sin(theta)
			var front := maxf(0.0, -sz)

			var pleat := cos(theta * 10.0)
			var flare := lerpf(1.0, 1.32, pow(u, 0.85))
			var rx := 0.255 * flare + pleat * 0.028 * u
			var rz := 0.185 * flare + pleat * 0.024 * u
			# Extra royal front drapery apron hanging down (-Z)
			var apron := exp(-pow(cx / 0.34, 2.0)) * front * u * 0.045
			var y_hem_wave := y - exp(-pow(cx / 0.32, 2.0)) * front * u * 0.055 + pleat * 0.012 * u

			var col := linen_light.lerp(linen_shadow, clampf(0.5 - pleat * 0.5, 0.0, 0.7))
			if u > 0.80:
				col = crimson.lerp(Color(0.52, 0.09, 0.11), 0.35 * (1.0 - pleat))

			st.set_smooth_group(0)
			st.set_color(col)
			st.set_uv(Vector2(float(j) / float(v_steps), u))
			st.add_vertex(Vector3(cx * rx, y_hem_wave, sz * (rz + apron)))

	_add_ring_grid_indices(st, 0, u_steps, v_steps)
	return _finish_st(st, mat)


static func _build_gold_belt_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gold_hi := Color(1.0, 0.83, 0.28)
	var gold_lo := Color(0.75, 0.54, 0.14)
	var vc := [0]

	var belt_pts := PackedVector3Array()
	var belt_rads := PackedFloat32Array()
	var belt_cols := PackedColorArray()
	var segs := 28
	for j in range(segs + 1):
		var theta := (float(j) / float(segs)) * TAU
		var x := cos(theta) * 0.265
		var z := sin(theta) * 0.195
		belt_pts.append(Vector3(x, -0.20, z))
		belt_rads.append(0.032)
		belt_cols.append(gold_hi if sin(theta) < 0.0 else gold_lo)
	_append_tube(st, belt_pts, belt_rads, belt_cols, 8, false, false, vc)

	# Central front gold buckle medallion
	_append_oriented_cylinder(
		st,
		Vector3(0.0, -0.20, -0.19),
		Vector3(0.0, -0.20, -0.245),
		0.068,
		0.056,
		gold_lo,
		gold_hi,
		14,
		true,
		vc
	)
	return _finish_st(st, mat)


static func _build_stubby_greek_leg_mesh(skin_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var skin_col := Color(0.95, 0.68, 0.50)
	var skin_hi := Color(1.0, 0.80, 0.62)
	var skin_sh := Color(0.72, 0.44, 0.34)
	var vc := [0]

	# Muscular comical stubby thigh -> knee -> diamond calf -> ankle -> tiny foot
	var leg_pts := PackedVector3Array([
		Vector3(0.0, 0.14, 0.0),
		Vector3(0.0, 0.05, -0.01),
		Vector3(0.0, -0.04, -0.02),
		Vector3(0.0, -0.13, 0.005),
		Vector3(0.0, -0.20, -0.01),
		Vector3(0.0, -0.22, -0.09),
		Vector3(0.0, -0.22, -0.16),
	])
	var leg_rads := PackedFloat32Array([0.105, 0.115, 0.082, 0.098, 0.058, 0.068, 0.044])
	var leg_cols := PackedColorArray([
		skin_col,
		skin_hi,
		skin_sh,
		skin_hi,
		skin_col,
		Color(0.55, 0.34, 0.18), # Greek sandal strap area
		skin_col,
	])
	_append_tube(st, leg_pts, leg_rads, leg_cols, 14, true, true, vc)
	return _finish_st(st, skin_mat)


# ------------------------------------------------------------------------------
# 2. GIANT THIGH: Ribbed/Organic Tapered Shaft + Spiraling 3D Vein Helices
# ------------------------------------------------------------------------------

static func _build_thigh_visuals(skin: Node3D, mats: Dictionary) -> void:
	_add_mesh_node(skin, "SculptedGiantThigh", _build_giant_thigh_mesh(mats["skin"]))
	_add_mesh_node(skin, "ThighVeinHelices", _build_thigh_veins_mesh(mats["vein"]))


static func _thigh_radius_at(u: float, theta: float) -> float:
	# u in [0, 1], y in [-0.64, +0.64], target r ~ 0.40
	var base_r := 0.38
	if u < 0.25:
		base_r = lerpf(0.32, 0.42, pow(u / 0.25, 0.65))
	elif u < 0.68:
		var t := (u - 0.25) / 0.43
		base_r = lerpf(0.42, 0.39, t) + 0.032 * sin(t * PI)
	else:
		var t := (u - 0.68) / 0.32
		base_r = lerpf(0.39, 0.30, smoothstep(0.0, 1.0, t))

	# Ribbed anatomical quad / hamstring muscle lobes
	var lobes := 0.024 * cos(theta * 4.0 + u * 0.8) + 0.014 * sin(theta * 8.0)
	return base_r + lobes * sin(u * PI)


static func _build_giant_thigh_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var base_col := Color(0.94, 0.59, 0.49)
	var peak_col := Color(1.0, 0.76, 0.63)
	var groove_col := Color(0.68, 0.34, 0.30)

	var u_steps := 32
	var v_steps := 32
	for i in range(u_steps):
		var u := float(i) / float(u_steps - 1)
		var y := lerpf(-0.64, 0.64, u)
		for j in range(v_steps):
			var theta := (float(j) / float(v_steps)) * TAU
			var r := _thigh_radius_at(u, theta)
			var lobe_factor := cos(theta * 4.0 + u * 0.8)
			var col := base_col.lerp(peak_col, maxf(0.0, lobe_factor) * 0.55)
			if lobe_factor < 0.0:
				col = col.lerp(groove_col, -lobe_factor * 0.55)

			st.set_smooth_group(0)
			st.set_color(col)
			st.set_uv(Vector2(float(j) / float(v_steps), u))
			st.add_vertex(Vector3(cos(theta) * r, y, sin(theta) * r))

	_add_ring_grid_indices(st, 0, u_steps, v_steps)

	# Bottom & top caps
	var c_bot := u_steps * v_steps
	st.set_smooth_group(0)
	st.set_color(groove_col)
	st.set_uv(Vector2(0.5, 0.0))
	st.add_vertex(Vector3(0.0, -0.64, 0.0))
	for j in range(v_steps):
		st.add_index(c_bot)
		st.add_index(j)
		st.add_index((j + 1) % v_steps)

	var c_top := c_bot + 1
	var top_ring := (u_steps - 1) * v_steps
	st.set_smooth_group(0)
	st.set_color(base_col)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(Vector3(0.0, 0.64, 0.0))
	for j in range(v_steps):
		st.add_index(c_top)
		st.add_index(top_ring + (j + 1) % v_steps)
		st.add_index(top_ring + j)

	return _finish_st(st, mat)


static func _build_thigh_veins_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var vein_base := Color(0.42, 0.20, 0.36)
	var vein_peak := Color(0.66, 0.28, 0.42)

	for h in range(3):
		var start_angle := float(h) * (TAU / 3.0)
		var pts := PackedVector3Array()
		var steps := 30
		for i in range(steps):
			var t := float(i) / float(steps - 1)
			var u := lerpf(0.05, 0.95, t)
			var y := lerpf(-0.64, 0.64, u)
			var theta := start_angle + t * TAU * 1.45 + 0.35 * sin(t * 5.0 * PI)
			var r := _thigh_radius_at(u, theta) + 0.016
			pts.append(Vector3(cos(theta) * r, y, sin(theta) * r))
		_append_vein_curve(st, pts, 0.025, 4.5, 9, vein_base, vein_peak, vc)

	return _finish_st(st, mat)


# ------------------------------------------------------------------------------
# 3. BROKEN SHIN: Leaning Tower of Pisa Architectural Shaft + 5 Recessed Colonnades + Arches + Veins
# ------------------------------------------------------------------------------

static func _pisa_center_at_y(y: float) -> Vector3:
	# Progressive Leaning Tower of Pisa tilt along +X over length 1.58 (-0.79..+0.79)
	var u := (y + 0.79) / 1.58
	var lean_x := (u - 0.35) * 0.14 + 0.02 * sin(u * PI)
	return Vector3(lean_x, y, 0.0)


static func _build_pisa_shin_visuals(skin: Node3D, mats: Dictionary) -> void:
	_add_mesh_node(skin, "LeaningPisaTowerShaft", _build_pisa_tower_mesh(mats["marble"]))
	_add_mesh_node(skin, "PisaHeroBandageWrap", _build_pisa_bandage_mesh(mats["cloth"]))
	_add_mesh_node(skin, "PisaTowerVeins", _build_pisa_veins_mesh(mats["vein"]))


static func _build_pisa_tower_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var marble_light := Color(0.95, 0.92, 0.85)
	var marble_warm := Color(0.87, 0.82, 0.73)
	var marble_recess := Color(0.58, 0.53, 0.46)
	var vc := [0]

	# A. Continuous Lathe Shell: Base Plinth + 5 Recessed Gallery Tiers + Cornice Rings + Top Cap
	# Build profile (y, radius, color)
	var profile_y := PackedFloat32Array()
	var profile_r := PackedFloat32Array()
	var profile_c := PackedColorArray()

	# Base plinth (-0.79 to -0.62)
	profile_y.append(-0.79); profile_r.append(0.32); profile_c.append(marble_warm)
	profile_y.append(-0.75); profile_r.append(0.45); profile_c.append(marble_light)
	profile_y.append(-0.64); profile_r.append(0.44); profile_c.append(marble_light)
	profile_y.append(-0.62); profile_r.append(0.46); profile_c.append(marble_warm)

	var tier_count := 5
	var tier_start := -0.61
	var tier_h := 0.246
	for t in range(tier_count):
		var y0 := tier_start + float(t) * tier_h
		var y_rec_bot := y0 + 0.012
		var y_rec_top := y0 + tier_h - 0.042
		var y_cornice := y0 + tier_h - 0.015
		var y_top := y0 + tier_h

		var r_recess := 0.345 - float(t) * 0.006
		var r_cornice := 0.455 - float(t) * 0.006

		# Recessed shaded gallery drum
		profile_y.append(y_rec_bot); profile_r.append(r_recess); profile_c.append(marble_recess)
		profile_y.append(y_rec_top); profile_r.append(r_recess); profile_c.append(marble_recess)
		# Protruding cornice ledge
		profile_y.append(y_cornice); profile_r.append(r_cornice); profile_c.append(marble_light)
		profile_y.append(y_top); profile_r.append(r_cornice * 0.985); profile_c.append(marble_warm)

	# Upper collar (+0.62 to +0.79)
	profile_y.append(0.66); profile_r.append(0.415); profile_c.append(marble_light)
	profile_y.append(0.75); profile_r.append(0.39); profile_c.append(marble_warm)
	profile_y.append(0.79); profile_r.append(0.30); profile_c.append(marble_light)

	var ring_segs := 32
	var ring_count := profile_y.size()
	var base_idx: int = vc[0]
	for i in range(ring_count):
		var y := profile_y[i]
		var r := profile_r[i]
		var c := profile_c[i]
		var center := _pisa_center_at_y(y)
		for j in range(ring_segs):
			var theta := (float(j) / float(ring_segs)) * TAU
			var pos := center + Vector3(cos(theta) * r, 0.0, sin(theta) * r)
			st.set_smooth_group(0)
			st.set_color(c)
			st.set_uv(Vector2(float(j) / float(ring_segs), (y + 0.79) / 1.58))
			st.add_vertex(pos)

	vc[0] += ring_count * ring_segs
	_add_ring_grid_indices(st, base_idx, ring_count, ring_segs)

	# Bottom & Top Caps of the Tower
	var c_bot: int = vc[0]
	st.set_smooth_group(0)
	st.set_color(marble_warm)
	st.set_uv(Vector2(0.5, 0.0))
	st.add_vertex(_pisa_center_at_y(profile_y[0]))
	vc[0] += 1
	for j in range(ring_segs):
		st.add_index(c_bot)
		st.add_index(base_idx + j)
		st.add_index(base_idx + (j + 1) % ring_segs)

	var c_top: int = vc[0]
	var last_ring := base_idx + (ring_count - 1) * ring_segs
	st.set_smooth_group(0)
	st.set_color(marble_light)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(_pisa_center_at_y(profile_y[ring_count - 1]))
	vc[0] += 1
	for j in range(ring_segs):
		st.add_index(c_top)
		st.add_index(last_ring + (j + 1) % ring_segs)
		st.add_index(last_ring + j)

	# B. 5 Tiers of Miniature Sculpted Columns & Semicircular Roman Arches
	var col_per_tier := 12
	for t in range(tier_count):
		var y0 := tier_start + float(t) * tier_h
		var y_col_bot := y0 + 0.008
		var y_col_top := y0 + tier_h - 0.056
		var r_ring := 0.412 - float(t) * 0.006

		for k in range(col_per_tier):
			var ang := (float(k) / float(col_per_tier)) * TAU
			var dir := Vector3(cos(ang), 0.0, sin(ang))
			var p_bot := _pisa_center_at_y(y_col_bot) + dir * r_ring
			var p_top := _pisa_center_at_y(y_col_top) + dir * r_ring

			# Column shaft + subtle capital flare
			_append_oriented_cylinder(
				st,
				p_bot,
				p_top,
				0.024,
				0.021,
				marble_warm,
				marble_light,
				7,
				false,
				vc
			)
			# Column capital ring
			_append_oriented_cylinder(
				st,
				p_top,
				p_top + Vector3(0.0, 0.018, 0.0),
				0.028,
				0.032,
				marble_light,
				marble_light,
				7,
				true,
				vc
			)

			# Semicircular Roman Arch bridging column k to k+1
			var next_ang := (float(k + 1) / float(col_per_tier)) * TAU
			var arch_pts := PackedVector3Array()
			var arch_rads := PackedFloat32Array()
			var arch_cols := PackedColorArray()
			var arch_segs := 6
			for a in range(arch_segs):
				var frac := float(a) / float(arch_segs - 1)
				var mid_ang := lerpf(ang, next_ang, frac)
				var mid_dir := Vector3(cos(mid_ang), 0.0, sin(mid_ang))
				var arch_y := y_col_top + 0.012 + sin(frac * PI) * 0.034
				arch_pts.append(_pisa_center_at_y(arch_y) + mid_dir * (r_ring + 0.004))
				arch_rads.append(0.018)
				arch_cols.append(marble_light if a > 0 and a < arch_segs - 1 else marble_warm)
			_append_tube(st, arch_pts, arch_rads, arch_cols, 6, false, false, vc)

	return _finish_st(st, mat)


static func _build_pisa_bandage_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var crimson_a := Color(0.82, 0.18, 0.20)
	var crimson_b := Color(0.62, 0.12, 0.14)

	# Heroic crooked fracture wrap between tiers 2 & 3
	for band: float in [-0.12, 0.12]:
		var pts := PackedVector3Array()
		var rads := PackedFloat32Array()
		var cols := PackedColorArray()
		var segs := 28
		for j in range(segs + 1):
			var theta := (float(j) / float(segs)) * TAU
			var y := band + 0.025 * sin(theta)
			var c := _pisa_center_at_y(y)
			var r := 0.452
			pts.append(c + Vector3(cos(theta) * r, 0.0, sin(theta) * r))
			rads.append(0.034)
			cols.append(crimson_a if cos(theta * 2.0) > 0.0 else crimson_b)
		_append_tube(st, pts, rads, cols, 8, false, false, vc)

	return _finish_st(st, mat)


static func _build_pisa_veins_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var vein_base := Color(0.40, 0.22, 0.36)
	var vein_peak := Color(0.66, 0.30, 0.42)

	# 3 thick spiraling organic veins climbing up the outside of the Leaning Tower of Pisa!
	for h in range(3):
		var start_ang := float(h) * (TAU / 3.0) + 0.4
		var pts := PackedVector3Array()
		var steps := 36
		for i in range(steps):
			var t := float(i) / float(steps - 1)
			var y := lerpf(-0.70, 0.72, t)
			var c := _pisa_center_at_y(y)
			var theta := start_ang + t * TAU * 1.75 + 0.22 * sin(t * 7.0 * PI)
			var r := lerpf(0.458, 0.425, t) + 0.012 * sin(t * 10.0 * PI)
			pts.append(c + Vector3(cos(theta) * r, 0.0, sin(theta) * r))
		_append_vein_curve(st, pts, 0.028, 5.0, 9, vein_base, vein_peak, vc)

	return _finish_st(st, mat)


# ------------------------------------------------------------------------------
# 4. GIANT FOOT: Sculpted Pisa Dome-Cap + Colossal Marble-and-Flesh Foot + 5 Sculpted Toes
# ------------------------------------------------------------------------------

static func _build_foot_visuals(skin: Node3D, mats: Dictionary) -> void:
	_add_mesh_node(skin, "ColossalMarbleFleshFoot", _build_foot_base_mesh(mats["marble"]))
	_add_mesh_node(skin, "PisaBelfryDomeCap", _build_foot_pisa_dome_mesh(mats["marble"]))
	_add_mesh_node(skin, "PisaBelfryGoldFinial", _build_foot_pisa_finial_mesh(mats["gold"]))
	_add_mesh_node(skin, "FiveSculptedToes", _build_five_toes_mesh(mats["skin"]))
	_add_mesh_node(skin, "FootInstepVeins", _build_foot_veins_mesh(mats["vein"]))


static func _build_foot_base_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var marble_col := Color(0.94, 0.90, 0.83)
	var flesh_col := Color(0.93, 0.64, 0.52)
	var sole_shadow := Color(0.66, 0.58, 0.50)

	# Foot runs along Z from heel (-0.52) to forefoot (+0.44), fitting 0.90 x 0.62 x 1.10
	var u_steps := 26
	var v_steps := 28
	for i in range(u_steps):
		var u := float(i) / float(u_steps - 1)
		var z := lerpf(-0.52, 0.44, u)

		# Width & height profile along Z
		var half_w := 0.28
		var h_top := 0.24
		var h_bot := -0.29
		if u < 0.25:
			var t := u / 0.25
			half_w = lerpf(0.24, 0.34, smoothstep(0.0, 1.0, t))
			h_top = lerpf(0.14, 0.28, smoothstep(0.0, 1.0, t))
			h_bot = lerpf(-0.20, -0.30, smoothstep(0.0, 1.0, t))
		elif u < 0.70:
			var t := (u - 0.25) / 0.45
			half_w = lerpf(0.34, 0.43, smoothstep(0.0, 1.0, t))
			h_top = lerpf(0.28, 0.16, t)
			h_bot = -0.30
		else:
			var t := (u - 0.70) / 0.30
			half_w = lerpf(0.43, 0.39, t)
			h_top = lerpf(0.16, 0.02, smoothstep(0.0, 1.0, t))
			h_bot = lerpf(-0.30, -0.24, t)

		for j in range(v_steps):
			var theta := -(float(j) / float(v_steps)) * TAU
			var cx := cos(theta)
			var sy := sin(theta)

			var x := cx * half_w
			var y: float
			if sy >= 0.0:
				# Rounded heroic instep & ankle arch
				y = sy * h_top
			else:
				# Flatter weight-bearing sole with subtle plantar arch
				var arch := 0.045 * exp(-pow((u - 0.42) / 0.18, 2.0)) * maxf(0.0, -cx)
				y = -pow(-sy, 0.65) * absf(h_bot) + arch

			# Smooth blend from Carrara marble at heel/ankle (-Z) to warm giant flesh at toes (+Z)
			var col := marble_col.lerp(flesh_col, smoothstep(0.35, 0.90, u))
			if sy < -0.35:
				col = col.lerp(sole_shadow, 0.45)

			st.set_smooth_group(0)
			st.set_color(col)
			st.set_uv(Vector2(float(j) / float(v_steps), u))
			st.add_vertex(Vector3(x, y, z))

	_add_ring_grid_indices(st, 0, u_steps, v_steps)

	# Heel (-Z) and Forefoot (+Z) caps
	var c_heel := u_steps * v_steps
	st.set_smooth_group(0)
	st.set_color(marble_col)
	st.set_uv(Vector2(0.5, 0.0))
	st.add_vertex(Vector3(0.0, -0.02, -0.52))
	for j in range(v_steps):
		st.add_index(c_heel)
		st.add_index(j)
		st.add_index((j + 1) % v_steps)

	var c_fore := c_heel + 1
	var last_ring := (u_steps - 1) * v_steps
	st.set_smooth_group(0)
	st.set_color(flesh_col)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(Vector3(0.0, -0.10, 0.44))
	for j in range(v_steps):
		st.add_index(c_fore)
		st.add_index(last_ring + (j + 1) % v_steps)
		st.add_index(last_ring + j)

	return _finish_st(st, mat)


static func _build_foot_pisa_dome_mesh(marble_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var marble_hi := Color(0.96, 0.93, 0.86)
	var marble_recess := Color(0.60, 0.54, 0.47)
	var vc := [0]

	# Leaning Pisa Belfry Dome-Cap crowning the ankle/instep (slightly tilted!)
	var base_center := Vector3(0.02, 0.16, -0.24)
	var tilt := Vector3(0.04, 0.0, 0.0)

	# Miniature recessed belfry drum + stepped cornice + classical dome
	var prof_y := PackedFloat32Array([0.0, 0.12, 0.14, 0.18, 0.23, 0.28])
	var prof_r := PackedFloat32Array([0.28, 0.27, 0.31, 0.25, 0.21, 0.11])
	var prof_c := PackedColorArray([
		marble_recess,
		marble_recess,
		marble_hi,
		marble_hi,
		marble_hi,
		marble_hi,
	])

	var segs := 24
	var base_idx: int = vc[0]
	for i in range(prof_y.size()):
		var t := float(i) / float(prof_y.size() - 1)
		var c := base_center + Vector3(0.0, prof_y[i], 0.0) + tilt * t
		for j in range(segs):
			var theta := (float(j) / float(segs)) * TAU
			st.set_smooth_group(0)
			st.set_color(prof_c[i])
			st.set_uv(Vector2(float(j) / float(segs), t))
			st.add_vertex(c + Vector3(cos(theta) * prof_r[i], 0.0, sin(theta) * prof_r[i]))

	vc[0] += prof_y.size() * segs
	_add_ring_grid_indices(st, base_idx, prof_y.size(), segs)

	# Cap dome top
	var dome_cap_idx: int = vc[0]
	var dome_top_ring := base_idx + (prof_y.size() - 1) * segs
	st.set_smooth_group(0)
	st.set_color(marble_hi)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(base_center + Vector3(0.0, prof_y[prof_y.size() - 1], 0.0) + tilt)
	vc[0] += 1
	for j in range(segs):
		st.add_index(dome_cap_idx)
		st.add_index(dome_top_ring + (j + 1) % segs)
		st.add_index(dome_top_ring + j)

	# 8 Miniature Belfry Columns around the dome drum
	for k in range(8):
		var ang := (float(k) / 8.0) * TAU
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var p0 := base_center + Vector3(0.0, 0.01, 0.0) + dir * 0.29
		var p1 := base_center + Vector3(0.0, 0.13, 0.0) + tilt * 0.2 + dir * 0.29
		_append_oriented_cylinder(st, p0, p1, 0.020, 0.018, marble_hi, marble_hi, 7, true, vc)

	return _finish_st(st, marble_mat)


static func _build_foot_pisa_finial_mesh(gold_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var gold_hi := Color(1.0, 0.85, 0.30)
	var gold_lo := Color(0.78, 0.56, 0.14)
	var dome_top := Vector3(0.06, 0.44, -0.24)
	_append_oriented_cylinder(
		st,
		dome_top - Vector3(0.0, 0.02, 0.0),
		dome_top + Vector3(0.01, 0.10, 0.0),
		0.11,
		0.012,
		gold_lo,
		gold_hi,
		14,
		true,
		vc
	)
	return _finish_st(st, gold_mat)


static func _build_five_toes_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]

	var flesh_col := Color(0.94, 0.63, 0.52)
	var knuckle_hi := Color(1.0, 0.78, 0.66)
	var nail_col := Color(0.96, 0.90, 0.82)

	# 5 smooth sculpted toes along +Z: Big Toe (-X) down to Pinky Toe (+X)
	var toe_specs := [
		{"x": -0.30, "z_len": 0.28, "r": 0.118, "y": -0.14},
		{"x": -0.14, "z_len": 0.26, "r": 0.090, "y": -0.15},
		{"x": 0.02, "z_len": 0.24, "r": 0.082, "y": -0.16},
		{"x": 0.17, "z_len": 0.21, "r": 0.075, "y": -0.17},
		{"x": 0.31, "z_len": 0.18, "r": 0.066, "y": -0.18},
	]

	for spec in toe_specs:
		var tx: float = spec["x"]
		var tlen: float = spec["z_len"]
		var tr: float = spec["r"]
		var ty: float = spec["y"]

		var pts := PackedVector3Array([
			Vector3(tx, ty + 0.02, 0.36),
			Vector3(tx, ty + 0.035, 0.36 + tlen * 0.35),
			Vector3(tx, ty + 0.015, 0.36 + tlen * 0.72),
			Vector3(tx, ty - 0.015, 0.36 + tlen),
		])
		var rads := PackedFloat32Array([tr * 0.95, tr * 0.82, tr * 1.04, tr * 0.62])
		var cols := PackedColorArray([flesh_col, knuckle_hi, flesh_col, nail_col])
		_append_tube(st, pts, rads, cols, 12, true, true, vc)

	return _finish_st(st, mat)


static func _build_foot_veins_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc := [0]
	var vein_base := Color(0.42, 0.22, 0.36)
	var vein_peak := Color(0.66, 0.30, 0.42)

	# Vein 1 snaking down the instep toward the Big Toe
	var v1 := PackedVector3Array()
	for i in range(14):
		var t := float(i) / 13.0
		var x := lerpf(-0.06, -0.26, t) + 0.035 * sin(t * 3.0 * PI)
		var z := lerpf(-0.08, 0.40, t)
		var y := lerpf(0.26, -0.02, pow(t, 0.85))
		v1.append(Vector3(x, y, z))
	_append_vein_curve(st, v1, 0.020, 3.5, 8, vein_base, vein_peak, vc)

	# Vein 2 branching toward the middle toes
	var v2 := PackedVector3Array()
	for i in range(12):
		var t := float(i) / 11.0
		var x := lerpf(0.08, 0.14, t) - 0.03 * sin(t * 2.5 * PI)
		var z := lerpf(-0.06, 0.38, t)
		var y := lerpf(0.24, -0.04, pow(t, 0.85))
		v2.append(Vector3(x, y, z))
	_append_vein_curve(st, v2, 0.017, 3.0, 8, vein_base, vein_peak, vc)

	return _finish_st(st, mat)


# ------------------------------------------------------------------------------
# Polyline Resampling Helper
# ------------------------------------------------------------------------------

static func _sample_polyline(pts: PackedVector3Array, t: float) -> Vector3:
	var n := pts.size()
	if n == 0:
		return Vector3.ZERO
	if n == 1:
		return pts[0]
	var clamped := clampf(t, 0.0, 1.0)
	var scaled := clamped * float(n - 1)
	var idx := mini(int(scaled), n - 2)
	var frac := scaled - float(idx)
	return pts[idx].lerp(pts[idx + 1], frac)
