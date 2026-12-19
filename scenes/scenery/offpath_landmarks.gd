extends RefCounted

## High-detail physical off-path Egyptian landmarks flanking SisyphusHill.
## Every landmark sits at |x| >= min_x(z) (or behind the [-190..+12] corridor)
## and carries Layer-1 StaticBody3D colliders matching its visual geometry.


static func get_mountain_clearance_x(z: float) -> float:
	return 22.0 + clampf((-z - 5.0) / 160.0, 0.0, 1.0) * 34.0


static func build_landmarks(parent: Node3D, rng: RandomNumberGenerator) -> void:
	var existing := parent.get_node_or_null("OffPathLandmarks")
	if existing:
		existing.queue_free()

	var root := Node3D.new()
	root.name = "OffPathLandmarks"
	parent.add_child(root)

	var mats := _create_palette()
	var phys_mat := PhysicsMaterial.new()
	phys_mat.friction = 0.85

	# 1. Monumental Giza Smooth Limestone-Capped Pyramids (ConvexPolygonShape3D)
	_build_smooth_pyramid(root, "GizaPyramid_Left", Vector3(-96.0, -2.0, -130.0), 25.0, 42.0, 90.0, mats, phys_mat)
	_build_smooth_pyramid(root, "GizaPyramid_Right", Vector3(98.0, -2.0, -108.0), 23.0, 38.0, -90.0, mats, phys_mat)
	_build_smooth_pyramid(root, "GizaPyramid_HorizonLeft", Vector3(-52.0, -2.0, -256.0), 30.0, 52.0, 8.0, mats, phys_mat)
	_build_smooth_pyramid(root, "GizaPyramid_HorizonRight", Vector3(64.0, -2.0, -242.0), 20.0, 34.0, -12.0, mats, phys_mat)

	# 2. Stepped Sandstone Pyramids (BoxShape3D tiers)
	_build_stepped_pyramid(root, "SteppedPyramid_LeftMid", Vector3(-76.0, -2.0, -48.0), 15.5, 23.0, 5, mats, phys_mat)
	_build_stepped_pyramid(root, "SteppedPyramid_RightNear", Vector3(78.0, -2.0, -22.0), 14.5, 21.5, 5, mats, phys_mat)
	_build_stepped_pyramid(root, "SteppedPyramid_LeftFar", Vector3(-116.0, -2.0, -196.0), 17.0, 26.0, 6, mats, phys_mat)

	# 3. Sandstone Mesa Cliffs flanking the corridor
	var mesa_specs: Array[Dictionary] = [
		{"x": -56.0, "z": 6.0, "w": 20.0, "d": 22.0, "h": 13.0, "yaw": 14.0},
		{"x": 58.0, "z": -6.0, "w": 22.0, "d": 24.0, "h": 15.0, "yaw": -18.0},
		{"x": -84.0, "z": -88.0, "w": 24.0, "d": 28.0, "h": 21.0, "yaw": 22.0},
		{"x": 86.0, "z": -66.0, "w": 24.0, "d": 26.0, "h": 19.0, "yaw": -24.0},
		{"x": 96.0, "z": -160.0, "w": 28.0, "d": 30.0, "h": 24.0, "yaw": 12.0},
		{"x": -104.0, "z": -168.0, "w": 26.0, "d": 28.0, "h": 22.0, "yaw": -15.0},
	]
	for idx in range(mesa_specs.size()):
		var sp: Dictionary = mesa_specs[idx]
		var half_diag := 0.5 * sqrt(float(sp["w"]) * float(sp["w"]) + float(sp["d"]) * float(sp["d"]))
		var safe_x := _ensure_offpath_clearance(float(sp["x"]), float(sp["z"]), half_diag, half_diag)
		_build_mesa_cliff(
			root,
			"SandstoneMesa_%d" % idx,
			Vector3(safe_x, -2.0, float(sp["z"])),
			float(sp["w"]),
			float(sp["d"]),
			float(sp["h"]),
			float(sp["yaw"]),
			mats,
			phys_mat
		)

	# 4. Sculpted Desert Dune Ridges (ConvexPolygonShape3D multi-segment dunes)
	var dune_specs: Array[Dictionary] = [
		{"x": -40.0, "z": 18.0, "len": 26.0, "w": 11.0, "h": 4.2, "yaw": 24.0},
		{"x": 42.0, "z": 16.0, "len": 28.0, "w": 12.0, "h": 4.6, "yaw": -22.0},
		{"x": -46.0, "z": -24.0, "len": 30.0, "w": 12.0, "h": 4.8, "yaw": -18.0},
		{"x": 48.0, "z": -40.0, "len": 32.0, "w": 13.0, "h": 5.2, "yaw": 20.0},
		{"x": -62.0, "z": -72.0, "len": 32.0, "w": 13.0, "h": 5.4, "yaw": 16.0},
		{"x": 64.0, "z": -92.0, "len": 34.0, "w": 14.0, "h": 5.8, "yaw": -14.0},
		{"x": -78.0, "z": -112.0, "len": 34.0, "w": 14.0, "h": 6.0, "yaw": -25.0},
		{"x": 78.0, "z": -138.0, "len": 36.0, "w": 14.0, "h": 6.2, "yaw": 22.0},
		{"x": -82.0, "z": -162.0, "len": 32.0, "w": 13.0, "h": 5.5, "yaw": 12.0},
		{"x": 80.0, "z": -186.0, "len": 32.0, "w": 13.0, "h": 5.5, "yaw": -16.0},
		{"x": -22.0, "z": -218.0, "len": 40.0, "w": 15.0, "h": 6.5, "yaw": 8.0},
		{"x": 28.0, "z": -226.0, "len": 38.0, "w": 14.0, "h": 6.0, "yaw": -10.0},
	]
	for idx in range(dune_specs.size()):
		var ds: Dictionary = dune_specs[idx]
		var jitter_z := rng.randf_range(-2.5, 2.5)
		var jitter_h := float(ds["h"]) * rng.randf_range(0.92, 1.1)
		var cz := float(ds["z"]) + jitter_z
		var half_len := float(ds["len"]) * 0.55
		var safe_x := _ensure_offpath_clearance(float(ds["x"]), cz, half_len, half_len)
		_build_dune_ridge(
			root,
			"DesertDune_%d" % idx,
			Vector3(safe_x, -2.0, cz),
			float(ds["len"]),
			float(ds["w"]),
			jitter_h,
			float(ds["yaw"]) + rng.randf_range(-6.0, 6.0),
			mats,
			phys_mat
		)

	# 5. Tall Carved Obelisks flanking the corridor
	var obelisk_coords: Array[Vector3] = [
		Vector3(-31.0, -2.0, -10.0),
		Vector3(31.0, -2.0, -10.0),
		Vector3(-52.0, -2.0, -62.0),
		Vector3(52.0, -2.0, -62.0),
		Vector3(-72.0, -2.0, -128.0),
		Vector3(72.0, -2.0, -128.0),
	]
	for idx in range(obelisk_coords.size()):
		var pos := obelisk_coords[idx]
		var safe_x := _ensure_offpath_clearance(pos.x, pos.z, 2.8, 2.8)
		var h := 14.5 + float(idx / 2) * 3.0
		_build_obelisk(root, "CarvedObelisk_%d" % idx, Vector3(safe_x, pos.y, pos.z), h, mats, phys_mat)

	# 6. Ruined Colonnades (sandstone columns + fallen lintels)
	var colonnade_specs: Array[Dictionary] = [
		{"x": -37.0, "z": -34.0, "yaw": 12.0},
		{"x": 39.0, "z": -38.0, "yaw": -14.0},
		{"x": -62.0, "z": -100.0, "yaw": 18.0},
		{"x": 64.0, "z": -104.0, "yaw": -16.0},
	]
	for idx in range(colonnade_specs.size()):
		var cs: Dictionary = colonnade_specs[idx]
		var safe_x := _ensure_offpath_clearance(float(cs["x"]), float(cs["z"]), 6.5, 9.5)
		_build_ruined_colonnade(
			root,
			"RuinedColonnade_%d" % idx,
			Vector3(safe_x, -2.0, float(cs["z"])),
			float(cs["yaw"]),
			rng,
			mats,
			phys_mat
		)

	# 7. Desert Sphinx & Anubis Guardian Statues
	_build_sphinx_statue(
		root,
		"DesertSphinx_Left",
		Vector3(_ensure_offpath_clearance(-36.0, -18.0, 6.0, 6.0), -2.0, -18.0),
		78.0,
		mats,
		phys_mat
	)
	_build_sphinx_statue(
		root,
		"DesertSphinx_Right",
		Vector3(_ensure_offpath_clearance(36.0, -18.0, 6.0, 6.0), -2.0, -18.0),
		-78.0,
		mats,
		phys_mat
	)
	_build_anubis_statue(
		root,
		"AnubisGuardian_Left",
		Vector3(_ensure_offpath_clearance(-56.0, -76.0, 4.0, 4.0), -2.0, -76.0),
		70.0,
		mats,
		phys_mat
	)
	_build_anubis_statue(
		root,
		"AnubisGuardian_Right",
		Vector3(_ensure_offpath_clearance(56.0, -76.0, 4.0, 4.0), -2.0, -76.0),
		-70.0,
		mats,
		phys_mat
	)


static func _ensure_offpath_clearance(cx: float, cz: float, hx: float, hz: float) -> float:
	# Keep any structure that overlaps the [-190..+12] central hill corridor strictly outside min_x(z).
	if cz + hz < -194.0 or cz - hz > 16.0:
		return cx
	var z_worst := clampf(cz - hz, -194.0, 16.0)
	var min_required := get_mountain_clearance_x(z_worst) + hx + 2.0
	if absf(cx) >= min_required:
		return cx
	return (1.0 if cx >= 0.0 else -1.0) * min_required


static func _create_palette() -> Dictionary:
	var limestone := StandardMaterial3D.new()
	limestone.albedo_color = Color(0.87, 0.78, 0.58, 1.0)
	limestone.roughness = 0.88

	var sandstone := StandardMaterial3D.new()
	sandstone.albedo_color = Color(0.79, 0.63, 0.40, 1.0)
	sandstone.roughness = 0.92

	var sandstone_dark := StandardMaterial3D.new()
	sandstone_dark.albedo_color = Color(0.65, 0.47, 0.30, 1.0)
	sandstone_dark.roughness = 0.94

	var dune_sand := StandardMaterial3D.new()
	dune_sand.albedo_color = Color(0.86, 0.69, 0.44, 1.0)
	dune_sand.roughness = 0.96

	var granite := StandardMaterial3D.new()
	granite.albedo_color = Color(0.36, 0.31, 0.28, 1.0)
	granite.roughness = 0.84

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.77, 0.24, 1.0)
	gold.metallic = 0.72
	gold.roughness = 0.26

	return {
		"limestone": limestone,
		"sandstone": sandstone,
		"sandstone_dark": sandstone_dark,
		"dune_sand": dune_sand,
		"granite": granite,
		"gold": gold,
	}


static func _make_static_body(
	parent: Node3D,
	body_name: String,
	pos: Vector3,
	yaw_deg: float,
	phys_mat: PhysicsMaterial
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = pos
	body.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = phys_mat
	parent.add_child(body)
	return body


static func _add_box_part(
	body: StaticBody3D,
	pos: Vector3,
	box_size: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> void:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	body.add_child(mi)

	var shape := BoxShape3D.new()
	shape.size = box_size
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = pos
	col.rotation_degrees = rot_deg
	body.add_child(col)


static func _add_cylinder_part(
	body: StaticBody3D,
	pos: Vector3,
	radius: float,
	height: float,
	radial_segments: int,
	rot_deg: Vector3,
	mat: Material
) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	mesh.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	body.add_child(mi)

	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = pos
	col.rotation_degrees = rot_deg
	body.add_child(col)


static func _add_convex_frustum(
	body: StaticBody3D,
	pos: Vector3,
	bot_hx: float,
	bot_hz: float,
	top_hx: float,
	top_hz: float,
	height: float,
	rot_deg: Vector3,
	mat: Material
) -> void:
	var is_pyramid := top_hx <= 0.02 and top_hz <= 0.02
	var b0 := Vector3(-bot_hx, 0.0, -bot_hz)
	var b1 := Vector3(bot_hx, 0.0, -bot_hz)
	var b2 := Vector3(bot_hx, 0.0, bot_hz)
	var b3 := Vector3(-bot_hx, 0.0, bot_hz)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var points := PackedVector3Array([b0, b1, b2, b3])

	# Bottom cap (outward -Y)
	_st_add_quad_outward(st, b0, b3, b2, b1, Vector3.DOWN)

	if is_pyramid:
		var apex := Vector3(0.0, height, 0.0)
		points.append(apex)
		_st_add_tri_outward(st, b0, b1, apex, Vector3(0.0, bot_hz, -height))
		_st_add_tri_outward(st, b1, b2, apex, Vector3(height, bot_hx, 0.0))
		_st_add_tri_outward(st, b2, b3, apex, Vector3(0.0, bot_hz, height))
		_st_add_tri_outward(st, b3, b0, apex, Vector3(-height, bot_hx, 0.0))
	else:
		var t0 := Vector3(-top_hx, height, -top_hz)
		var t1 := Vector3(top_hx, height, -top_hz)
		var t2 := Vector3(top_hx, height, top_hz)
		var t3 := Vector3(-top_hx, height, top_hz)
		points.append_array(PackedVector3Array([t0, t1, t2, t3]))

		_st_add_quad_outward(st, t0, t1, t2, t3, Vector3.UP)
		_st_add_quad_outward(st, b0, b1, t1, t0, Vector3(0.0, 0.25, -1.0))
		_st_add_quad_outward(st, b1, b2, t2, t1, Vector3(1.0, 0.25, 0.0))
		_st_add_quad_outward(st, b2, b3, t3, t2, Vector3(0.0, 0.25, 1.0))
		_st_add_quad_outward(st, b3, b0, t0, t3, Vector3(-1.0, 0.25, 0.0))

	st.set_material(mat)
	var mesh := st.commit()

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	body.add_child(mi)

	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = pos
	col.rotation_degrees = rot_deg
	body.add_child(col)


static func _st_add_tri_outward(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	outward_hint: Vector3
) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 0.000001:
		return
	if n.dot(outward_hint) < 0.0:
		var tmp := b
		b = c
		c = tmp
		n = -n
	n = n.normalized()
	st.set_normal(n)
	st.add_vertex(a)
	st.set_normal(n)
	st.add_vertex(b)
	st.set_normal(n)
	st.add_vertex(c)


static func _st_add_quad_outward(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	outward_hint: Vector3
) -> void:
	_st_add_tri_outward(st, a, b, c, outward_hint)
	_st_add_tri_outward(st, a, c, d, outward_hint)


static func _build_smooth_pyramid(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	base_half: float,
	height: float,
	yaw_deg: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# Stepped foundation plinth
	_add_box_part(
		body,
		Vector3(0.0, 0.75, 0.0),
		Vector3(base_half * 2.12, 1.5, base_half * 2.12),
		Vector3.ZERO,
		mats["sandstone_dark"]
	)

	# Main sandstone pyramid body (tapered frustum supporting limestone cap)
	var cap_ratio := 0.22
	var main_h := height * (1.0 - cap_ratio)
	var cap_half := base_half * cap_ratio
	_add_convex_frustum(
		body,
		Vector3(0.0, 1.5, 0.0),
		base_half,
		base_half,
		cap_half,
		cap_half,
		main_h,
		Vector3.ZERO,
		mats["sandstone"]
	)

	# Gleaming smooth limestone casing cap
	var cap_h := height * cap_ratio * 0.72
	var gold_half := cap_half * 0.35
	_add_convex_frustum(
		body,
		Vector3(0.0, 1.5 + main_h, 0.0),
		cap_half,
		cap_half,
		gold_half,
		gold_half,
		cap_h,
		Vector3.ZERO,
		mats["limestone"]
	)

	# Golden pyramidion apex
	var gold_h := height * cap_ratio * 0.32
	_add_convex_frustum(
		body,
		Vector3(0.0, 1.5 + main_h + cap_h, 0.0),
		gold_half,
		gold_half,
		0.0,
		0.0,
		gold_h,
		Vector3.ZERO,
		mats["gold"]
	)

	# Mortuary temple portico along +Z face
	var portico_z := base_half + 2.2
	_add_box_part(body, Vector3(0.0, 0.6, portico_z), Vector3(7.6, 1.2, 4.4), Vector3.ZERO, mats["sandstone_dark"])
	for sx in [-2.6, 2.6]:
		_add_box_part(body, Vector3(sx, 2.8, portico_z + 1.0), Vector3(1.1, 3.2, 1.1), Vector3.ZERO, mats["limestone"])
	_add_box_part(body, Vector3(0.0, 4.8, portico_z + 0.6), Vector3(7.2, 0.9, 2.2), Vector3.ZERO, mats["limestone"])


static func _build_stepped_pyramid(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	base_half: float,
	height: float,
	tiers: int,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, 0.0, phys_mat)
	var tier_h := height / float(tiers)

	for t in range(tiers):
		var frac := float(t) / float(tiers)
		var w := base_half * 2.0 * (1.0 - frac * 0.72)
		var mat: Material = mats["sandstone"] if (t % 2 == 0) else mats["sandstone_dark"]
		_add_box_part(
			body,
			Vector3(0.0, tier_h * (float(t) + 0.5), 0.0),
			Vector3(w, tier_h, w),
			Vector3.ZERO,
			mat
		)

	# Top altar cap
	var top_w := base_half * 0.42
	_add_box_part(
		body,
		Vector3(0.0, height + 0.45, 0.0),
		Vector3(top_w, 0.9, top_w),
		Vector3.ZERO,
		mats["limestone"]
	)


static func _build_mesa_cliff(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	width: float,
	depth: float,
	height: float,
	yaw_deg: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# Broad talus base frustum
	var base_h := height * 0.42
	_add_convex_frustum(
		body,
		Vector3.ZERO,
		width * 0.52,
		depth * 0.52,
		width * 0.40,
		depth * 0.40,
		base_h,
		Vector3.ZERO,
		mats["sandstone_dark"]
	)

	# Mid stratified sandstone cliff slab
	var mid_h := height * 0.34
	_add_box_part(
		body,
		Vector3(0.4, base_h + mid_h * 0.5, -0.3),
		Vector3(width * 0.74, mid_h, depth * 0.72),
		Vector3(0.0, 6.0, 0.0),
		mats["sandstone"]
	)

	# Upper plateau caprock
	var top_h := height * 0.24
	_add_box_part(
		body,
		Vector3(-0.3, base_h + mid_h + top_h * 0.5, 0.2),
		Vector3(width * 0.62, top_h, depth * 0.58),
		Vector3(0.0, -4.0, 0.0),
		mats["sandstone_dark"]
	)


static func _build_dune_ridge(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	length: float,
	width: float,
	height: float,
	yaw_deg: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# 3 overlapping convex swept sand-dune segments forming a curved desert ridge
	var seg_len := length * 0.42
	var offsets := [
		{"pos": Vector3(-length * 0.26, 0.0, 1.4), "yaw": 16.0, "h": height * 0.78},
		{"pos": Vector3(0.0, 0.0, 0.0), "yaw": 0.0, "h": height},
		{"pos": Vector3(length * 0.26, 0.0, 1.4), "yaw": -16.0, "h": height * 0.76},
	]
	for seg in offsets:
		_add_convex_frustum(
			body,
			seg["pos"] as Vector3,
			seg_len * 0.5,
			width * 0.5,
			seg_len * 0.34,
			0.9,
			float(seg["h"]),
			Vector3(0.0, float(seg["yaw"]), 0.0),
			mats["dune_sand"]
		)


static func _build_obelisk(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	total_height: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, 0.0, phys_mat)

	# Stepped granite base
	_add_box_part(body, Vector3(0.0, 0.7, 0.0), Vector3(4.2, 1.4, 4.2), Vector3.ZERO, mats["sandstone_dark"])
	_add_box_part(body, Vector3(0.0, 2.0, 0.0), Vector3(3.1, 1.2, 3.1), Vector3.ZERO, mats["granite"])

	# Tapered obelisk shaft
	var shaft_h := total_height - 4.4
	_add_convex_frustum(
		body,
		Vector3(0.0, 2.6, 0.0),
		1.1,
		1.1,
		0.65,
		0.65,
		shaft_h,
		Vector3.ZERO,
		mats["granite"]
	)

	# Gold collar & gilded pyramidion tip
	_add_box_part(body, Vector3(0.0, 2.6 + shaft_h - 0.2, 0.0), Vector3(1.42, 0.36, 1.42), Vector3.ZERO, mats["gold"])
	_add_convex_frustum(
		body,
		Vector3(0.0, 2.6 + shaft_h, 0.0),
		0.66,
		0.66,
		0.0,
		0.0,
		1.8,
		Vector3.ZERO,
		mats["gold"]
	)


static func _build_ruined_colonnade(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	rng: RandomNumberGenerator,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# Stylobate platform
	_add_box_part(body, Vector3(0.0, 0.55, 0.0), Vector3(6.2, 1.1, 16.0), Vector3.ZERO, mats["sandstone_dark"])

	var col_z := [-5.6, -1.9, 1.9, 5.6]
	var col_heights := [7.4, 7.4, 4.6, 6.2]

	for i in range(col_z.size()):
		var h: float = col_heights[i]
		var zc: float = col_z[i]
		_add_box_part(body, Vector3(0.0, 1.35, zc), Vector3(1.8, 0.5, 1.8), Vector3.ZERO, mats["sandstone"])
		_add_cylinder_part(body, Vector3(0.0, 1.6 + h * 0.5, zc), 0.68, h, 10, Vector3.ZERO, mats["limestone"])
		if h >= 7.0:
			_add_box_part(body, Vector3(0.0, 1.6 + h + 0.35, zc), Vector3(1.9, 0.7, 1.9), Vector3.ZERO, mats["sandstone"])

	# Surviving architrave bridging columns 0 and 1
	_add_box_part(body, Vector3(0.0, 9.75, -3.75), Vector3(1.7, 0.9, 6.2), Vector3.ZERO, mats["sandstone"])

	# Fallen column drum & tilted broken lintel resting on sand
	_add_cylinder_part(body, Vector3(2.8, 0.68, 2.5), 0.66, 2.6, 10, Vector3(0.0, rng.randf_range(-25.0, 25.0), 90.0), mats["limestone"])
	_add_box_part(body, Vector3(-2.4, 1.2, 4.2), Vector3(1.5, 0.85, 5.0), Vector3(18.0, 14.0, -24.0), mats["sandstone_dark"])


static func _build_sphinx_statue(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# Pedestal
	_add_box_part(body, Vector3(0.0, 0.7, 0.0), Vector3(5.6, 1.4, 11.2), Vector3.ZERO, mats["sandstone_dark"])
	# Crouched lion body
	_add_box_part(body, Vector3(0.0, 2.9, -0.8), Vector3(3.8, 3.0, 6.8), Vector3.ZERO, mats["sandstone"])
	# Extended forepaws (+Z facing)
	for sx in [-1.25, 1.25]:
		_add_box_part(body, Vector3(sx, 1.95, 3.6), Vector3(1.1, 1.1, 3.8), Vector3.ZERO, mats["sandstone"])
	# Chest & Nemes headdress shoulders
	_add_box_part(body, Vector3(0.0, 4.6, 1.9), Vector3(3.4, 2.2, 2.4), Vector3.ZERO, mats["limestone"])
	# Sculpted pharaoh head + crown
	_add_box_part(body, Vector3(0.0, 6.2, 2.1), Vector3(2.4, 2.1, 2.2), Vector3.ZERO, mats["limestone"])
	_add_box_part(body, Vector3(0.0, 7.3, 2.3), Vector3(0.55, 0.85, 0.55), Vector3.ZERO, mats["gold"])


static func _build_anubis_statue(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	yaw_deg: float,
	mats: Dictionary,
	phys_mat: PhysicsMaterial
) -> void:
	var body := _make_static_body(parent, node_name, pos, yaw_deg, phys_mat)

	# Granite pedestal
	_add_box_part(body, Vector3(0.0, 1.0, 0.0), Vector3(4.6, 2.0, 4.6), Vector3.ZERO, mats["sandstone_dark"])
	# Seated/standing guardian torso
	_add_box_part(body, Vector3(0.0, 4.4, 0.0), Vector3(2.8, 4.8, 2.2), Vector3.ZERO, mats["granite"])
	# Golden usekh collar
	_add_box_part(body, Vector3(0.0, 6.4, 0.1), Vector3(3.0, 0.45, 2.4), Vector3.ZERO, mats["gold"])
	# Jackal head & snout (+Z)
	_add_box_part(body, Vector3(0.0, 7.6, 0.2), Vector3(1.6, 1.8, 1.8), Vector3.ZERO, mats["granite"])
	_add_box_part(body, Vector3(0.0, 7.35, 1.5), Vector3(0.95, 0.85, 1.6), Vector3.ZERO, mats["granite"])
	# Tall pointed Anubis ears
	for sx in [-0.55, 0.55]:
		_add_convex_frustum(
			body,
			Vector3(sx, 8.5, 0.0),
			0.34,
			0.28,
			0.08,
			0.08,
			2.1,
			Vector3.ZERO,
			mats["granite"]
		)
