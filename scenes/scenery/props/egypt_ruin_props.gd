extends RefCounted

## Procedural Egyptian ruin props & Layer-1 StaticBody3D builders:
## - Faceted craggy sandstone boulders (ConvexPolygonShape3D)
## - Weathered sandstone pillars & broken capitals
## - Fallen / fractured obelisk shards (with golden pyramidion tips)
## - Iron anchor posts & sagging chains along steep ledge borders
## - Flaming Egyptian torch braziers (shadow-free OmniLight3D + emissive flame)


static func create_palette() -> Dictionary:
	var stone_phys := PhysicsMaterial.new()
	stone_phys.friction = 0.86
	stone_phys.rough = true

	var mat_boulder := StandardMaterial3D.new()
	mat_boulder.vertex_color_use_as_albedo = true
	mat_boulder.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	mat_boulder.roughness = 0.94
	mat_boulder.metallic = 0.02

	var mat_sandstone := StandardMaterial3D.new()
	mat_sandstone.albedo_color = Color(0.82, 0.68, 0.44, 1.0)
	mat_sandstone.roughness = 0.91
	mat_sandstone.metallic = 0.02

	var mat_sandstone_dark := StandardMaterial3D.new()
	mat_sandstone_dark.albedo_color = Color(0.65, 0.52, 0.33, 1.0)
	mat_sandstone_dark.roughness = 0.95

	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.95, 0.78, 0.24, 1.0)
	mat_gold.metallic = 0.68
	mat_gold.roughness = 0.28

	var mat_lapis := StandardMaterial3D.new()
	mat_lapis.albedo_color = Color(0.16, 0.28, 0.46, 1.0)
	mat_lapis.roughness = 0.74
	mat_lapis.metallic = 0.12

	var mat_iron := StandardMaterial3D.new()
	mat_iron.albedo_color = Color(0.22, 0.21, 0.24, 1.0)
	mat_iron.metallic = 0.78
	mat_iron.roughness = 0.42

	var mat_bronze := StandardMaterial3D.new()
	mat_bronze.albedo_color = Color(0.48, 0.35, 0.18, 1.0)
	mat_bronze.metallic = 0.72
	mat_bronze.roughness = 0.38

	var mat_ember := StandardMaterial3D.new()
	mat_ember.albedo_color = Color(0.28, 0.09, 0.03, 1.0)
	mat_ember.emission_enabled = true
	mat_ember.emission = Color(1.0, 0.34, 0.06, 1.0)
	mat_ember.emission_energy_multiplier = 2.4
	mat_ember.roughness = 0.9

	var mat_flame_outer := StandardMaterial3D.new()
	mat_flame_outer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_outer.albedo_color = Color(1.0, 0.52, 0.12, 0.92)
	mat_flame_outer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_flame_outer.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mat_flame_core := StandardMaterial3D.new()
	mat_flame_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_core.albedo_color = Color(1.0, 0.92, 0.58, 1.0)
	mat_flame_core.cull_mode = BaseMaterial3D.CULL_DISABLED

	return {
		"stone_phys": stone_phys,
		"boulder": mat_boulder,
		"sandstone": mat_sandstone,
		"sandstone_dark": mat_sandstone_dark,
		"gold": mat_gold,
		"lapis": mat_lapis,
		"iron": mat_iron,
		"bronze": mat_bronze,
		"ember": mat_ember,
		"flame_outer": mat_flame_outer,
		"flame_core": mat_flame_core,
	}


static func build_sandstone_boulder(
	radius: float,
	rng: RandomNumberGenerator,
	palette: Dictionary = {}
) -> StaticBody3D:
	var pal := palette if not palette.is_empty() else create_palette()
	var safe_r := clampf(radius, 0.35, 6.0)

	var body := StaticBody3D.new()
	body.name = "SandstoneBoulder"
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = pal["stone_phys"]

	var mesh_data := _generate_craggy_rock_mesh(safe_r, rng, pal["boulder"])
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Mesh"
	mesh_inst.mesh = mesh_data["mesh"]
	body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	col.name = "Collision"
	var hull_points: PackedVector3Array = mesh_data["points"]
	if hull_points.size() >= 4:
		var convex := ConvexPolygonShape3D.new()
		convex.points = hull_points
		col.shape = convex
	else:
		var sphere := SphereShape3D.new()
		sphere.radius = safe_r * 0.88
		col.shape = sphere
	body.add_child(col)

	return body


static func build_ruined_pillar(
	height: float,
	radius: float,
	broken_top: bool,
	rng: RandomNumberGenerator,
	palette: Dictionary = {}
) -> StaticBody3D:
	var pal := palette if not palette.is_empty() else create_palette()
	var safe_h := clampf(height, 1.4, 12.0)
	var safe_r := clampf(radius, 0.35, 2.2)

	var body := StaticBody3D.new()
	body.name = "RuinedPillar"
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = pal["stone_phys"]

	# 1. Square stepped sandstone plinth at base.
	var plinth_h := clampf(safe_h * 0.14, 0.28, 0.65)
	var plinth_w := safe_r * 2.55
	var plinth_mesh := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(plinth_w, plinth_h, plinth_w)
	pb.material = pal["sandstone_dark"]
	plinth_mesh.mesh = pb
	plinth_mesh.position = Vector3(0.0, plinth_h * 0.5, 0.0)
	body.add_child(plinth_mesh)

	var plinth_col := CollisionShape3D.new()
	var p_shape := BoxShape3D.new()
	p_shape.size = Vector3(plinth_w, plinth_h, plinth_w)
	plinth_col.shape = p_shape
	plinth_col.position = Vector3(0.0, plinth_h * 0.5, 0.0)
	body.add_child(plinth_col)

	# 2. Fluted weathered shaft (angled fracture if broken_top).
	var shaft_h := safe_h - plinth_h
	var shaft_data := _generate_pillar_shaft_mesh(
		shaft_h,
		safe_r,
		safe_r * 0.86,
		broken_top,
		rng,
		pal["sandstone"]
	)
	var shaft_mesh := MeshInstance3D.new()
	shaft_mesh.mesh = shaft_data["mesh"]
	shaft_mesh.position = Vector3(0.0, plinth_h, 0.0)
	body.add_child(shaft_mesh)

	# Decorative carved lapis & gold Egyptian collar band near base/mid.
	var band_h := clampf(shaft_h * 0.08, 0.14, 0.28)
	var band_mesh := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = safe_r * 0.99
	bm.bottom_radius = safe_r * 1.02
	bm.height = band_h
	bm.radial_segments = 10
	bm.material = pal["lapis"]
	band_mesh.mesh = bm
	band_mesh.position = Vector3(0.0, plinth_h + shaft_h * 0.24, 0.0)
	body.add_child(band_mesh)

	var shaft_col := CollisionShape3D.new()
	var shaft_pts: PackedVector3Array = shaft_data["points"]
	if broken_top and shaft_pts.size() >= 4:
		var convex := ConvexPolygonShape3D.new()
		convex.points = shaft_pts
		shaft_col.shape = convex
		shaft_col.position = Vector3(0.0, plinth_h, 0.0)
	else:
		var cyl := CylinderShape3D.new()
		cyl.radius = safe_r * 0.93
		cyl.height = shaft_h
		shaft_col.shape = cyl
		shaft_col.position = Vector3(0.0, plinth_h + shaft_h * 0.5, 0.0)
	body.add_child(shaft_col)

	# 3. Optional papyrus capital + gold abacus if pillar is mostly intact.
	if not broken_top:
		var cap_h := clampf(safe_r * 0.85, 0.35, 0.9)
		var cap_mesh := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = safe_r * 1.28
		cm.bottom_radius = safe_r * 0.86
		cm.height = cap_h
		cm.radial_segments = 10
		cm.material = pal["sandstone_dark"]
		cap_mesh.mesh = cm
		cap_mesh.position = Vector3(0.0, plinth_h + shaft_h + cap_h * 0.5, 0.0)
		body.add_child(cap_mesh)

		var trim_mesh := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = safe_r * 0.94
		tm.bottom_radius = safe_r * 0.94
		tm.height = 0.11
		tm.radial_segments = 10
		tm.material = pal["gold"]
		trim_mesh.mesh = tm
		trim_mesh.position = Vector3(0.0, plinth_h + shaft_h - 0.04, 0.0)
		body.add_child(trim_mesh)

		var cap_col := CollisionShape3D.new()
		var cap_box := BoxShape3D.new()
		cap_box.size = Vector3(safe_r * 2.2, cap_h, safe_r * 2.2)
		cap_col.shape = cap_box
		cap_col.position = Vector3(0.0, plinth_h + shaft_h + cap_h * 0.5, 0.0)
		body.add_child(cap_col)

	return body


static func build_obelisk_fragment(
	length: float,
	base_width: float,
	is_tip: bool,
	rng: RandomNumberGenerator,
	palette: Dictionary = {}
) -> StaticBody3D:
	var pal := palette if not palette.is_empty() else create_palette()
	var safe_len := clampf(length, 1.4, 9.0)
	var safe_w := clampf(base_width, 0.45, 2.2)

	var body := StaticBody3D.new()
	body.name = "ObeliskFragment"
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = pal["stone_phys"]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hw_bot := safe_w * 0.5
	var hw_top := safe_w * (0.28 if is_tip else 0.38)
	var shaft_len := safe_len * (0.76 if is_tip else 1.0)

	var b0 := Vector3(-hw_bot, 0.0, -hw_bot)
	var b1 := Vector3(hw_bot, 0.0, -hw_bot)
	var b2 := Vector3(hw_bot, 0.0, hw_bot)
	var b3 := Vector3(-hw_bot, 0.0, hw_bot)

	# Slight jagged fracture tilt if broken shard rather than pyramidion tip.
	var j0 := 0.0 if is_tip else rng.randf_range(-0.18, 0.16)
	var j1 := 0.0 if is_tip else rng.randf_range(-0.18, 0.16)
	var j2 := 0.0 if is_tip else rng.randf_range(-0.18, 0.16)
	var j3 := 0.0 if is_tip else rng.randf_range(-0.18, 0.16)

	var t0 := Vector3(-hw_top, shaft_len + j0, -hw_top)
	var t1 := Vector3(hw_top, shaft_len + j1, -hw_top)
	var t2 := Vector3(hw_top, shaft_len + j2, hw_top)
	var t3 := Vector3(-hw_top, shaft_len + j3, hw_top)

	var c_base := Color(0.68, 0.54, 0.34, 1.0)
	var c_top := Color(0.84, 0.70, 0.45, 1.0)
	var c_break := Color(0.56, 0.44, 0.28, 1.0)

	# Bottom cap
	_add_tri(st, b0, b2, b1, c_base, c_base, c_base)
	_add_tri(st, b0, b3, b2, c_base, c_base, c_base)

	# 4 tapered obelisk faces
	_add_quad_faceted(st, b0, b1, t1, t0, c_base, c_top)
	_add_quad_faceted(st, b1, b2, t2, t1, c_base, c_top)
	_add_quad_faceted(st, b2, b3, t3, t2, c_base, c_top)
	_add_quad_faceted(st, b3, b0, t0, t3, c_base, c_top)

	var hull_pts := PackedVector3Array([b0, b1, b2, b3, t0, t1, t2, t3])

	if not is_tip:
		_add_tri(st, t0, t1, t2, c_break, c_break, c_break)
		_add_tri(st, t0, t2, t3, c_break, c_break, c_break)
	else:
		_add_tri(st, t0, t1, t2, c_top, c_top, c_top)
		_add_tri(st, t0, t2, t3, c_top, c_top, c_top)

	st.generate_normals()
	var shaft_mesh := st.commit()

	var shaft_inst := MeshInstance3D.new()
	shaft_inst.mesh = shaft_mesh
	var ob_mat := (pal["boulder"] as StandardMaterial3D)
	shaft_inst.material_override = ob_mat
	body.add_child(shaft_inst)

	if is_tip:
		# Golden electrum pyramidion capstone.
		var cap_st := SurfaceTool.new()
		cap_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var apex := Vector3(0.0, safe_len, 0.0)
		var c_gold := Color(1.0, 1.0, 1.0, 1.0)
		_add_tri(cap_st, t0, t1, apex, c_gold, c_gold, c_gold)
		_add_tri(cap_st, t1, t2, apex, c_gold, c_gold, c_gold)
		_add_tri(cap_st, t2, t3, apex, c_gold, c_gold, c_gold)
		_add_tri(cap_st, t3, t0, apex, c_gold, c_gold, c_gold)
		cap_st.generate_normals()
		var cap_inst := MeshInstance3D.new()
		cap_inst.mesh = cap_st.commit()
		cap_inst.material_override = pal["gold"]
		body.add_child(cap_inst)
		hull_pts.append(apex)

	var col := CollisionShape3D.new()
	var convex := ConvexPolygonShape3D.new()
	convex.points = hull_pts
	col.shape = convex
	body.add_child(col)

	return body


static func build_anchor_chain_span(
	start_pos: Vector3,
	end_pos: Vector3,
	post_height: float = 1.25,
	links: int = 8,
	sag: float = 0.45,
	palette: Dictionary = {}
) -> Node3D:
	var pal := palette if not palette.is_empty() else create_palette()
	var root := Node3D.new()
	root.name = "AnchorChainSpan"

	var safe_links := clampi(links, 3, 18)
	var post_r := 0.14

	# Solid iron anchor posts at each endpoint (StaticBody3D Layer 1).
	for idx in range(2):
		var pos := start_pos if idx == 0 else end_pos
		var post := StaticBody3D.new()
		post.name = "AnchorPost_%d" % idx
		post.position = pos
		post.collision_layer = 1
		post.collision_mask = 0
		post.physics_material_override = pal["stone_phys"]

		var p_mesh := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = post_r * 0.85
		cm.bottom_radius = post_r * 1.1
		cm.height = post_height
		cm.radial_segments = 8
		cm.material = pal["iron"]
		p_mesh.mesh = cm
		p_mesh.position = Vector3(0.0, post_height * 0.5 - 0.15, 0.0)
		post.add_child(p_mesh)

		var cap_mesh := MeshInstance3D.new()
		var cap_m := CylinderMesh.new()
		cap_m.top_radius = post_r * 1.22
		cap_m.bottom_radius = post_r * 1.22
		cap_m.height = 0.14
		cap_m.radial_segments = 8
		cap_m.material = pal["bronze"]
		cap_mesh.mesh = cap_m
		cap_mesh.position = Vector3(0.0, post_height - 0.15, 0.0)
		post.add_child(cap_mesh)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = post_r * 1.15
		cs.height = post_height
		col.shape = cs
		col.position = Vector3(0.0, post_height * 0.5 - 0.15, 0.0)
		post.add_child(col)

		root.add_child(post)

	# Visual sagging iron chain links spanning between the post collars.
	var anchor_a := start_pos + Vector3(0.0, post_height * 0.72 - 0.15, 0.0)
	var anchor_b := end_pos + Vector3(0.0, post_height * 0.72 - 0.15, 0.0)
	var span_dist := anchor_a.distance_to(anchor_b)
	if span_dist > 0.4:
		var seg_len := (span_dist / float(safe_links)) * 1.12
		var link_mesh := BoxMesh.new()
		link_mesh.size = Vector3(0.14, 0.14, seg_len)
		link_mesh.material = pal["iron"]

		for i in range(safe_links):
			var t0 := float(i) / float(safe_links)
			var t1 := float(i + 1) / float(safe_links)
			var p0 := anchor_a.lerp(anchor_b, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
			var p1 := anchor_a.lerp(anchor_b, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
			var dir := p1 - p0
			if dir.length_squared() <= 0.0001:
				continue
			var seg := MeshInstance3D.new()
			seg.mesh = link_mesh
			seg.position = (p0 + p1) * 0.5
			var n_dir := dir.normalized()
			var up_ref := Vector3.UP if absf(n_dir.dot(Vector3.UP)) < 0.94 else Vector3.FORWARD
			var basis := Basis.looking_at(n_dir, up_ref)
			if i % 2 == 1:
				basis = basis.rotated(n_dir, PI * 0.25)
			seg.basis = basis
			root.add_child(seg)

	return root


static func build_torch_brazier(
	scale_factor: float = 1.0,
	enable_light: bool = true,
	palette: Dictionary = {}
) -> StaticBody3D:
	var pal := palette if not palette.is_empty() else create_palette()
	var sc := clampf(scale_factor, 0.65, 2.0)

	var body := StaticBody3D.new()
	body.name = "TorchBrazier"
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = pal["stone_phys"]

	# Sandstone pedestal base.
	var ped_h := 1.05 * sc
	var ped_mesh := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.28 * sc
	pm.bottom_radius = 0.42 * sc
	pm.height = ped_h
	pm.radial_segments = 8
	pm.material = pal["sandstone_dark"]
	ped_mesh.mesh = pm
	ped_mesh.position = Vector3(0.0, ped_h * 0.5, 0.0)
	body.add_child(ped_mesh)

	# Bronze fire bowl.
	var bowl_h := 0.34 * sc
	var bowl_mesh := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.52 * sc
	bm.bottom_radius = 0.26 * sc
	bm.height = bowl_h
	bm.radial_segments = 10
	bm.material = pal["bronze"]
	bowl_mesh.mesh = bm
	bowl_mesh.position = Vector3(0.0, ped_h + bowl_h * 0.5, 0.0)
	body.add_child(bowl_mesh)

	# Glowing ember bed.
	var ember_mesh := MeshInstance3D.new()
	var em := CylinderMesh.new()
	em.top_radius = 0.42 * sc
	em.bottom_radius = 0.38 * sc
	em.height = 0.08 * sc
	em.radial_segments = 10
	em.material = pal["ember"]
	ember_mesh.mesh = em
	ember_mesh.position = Vector3(0.0, ped_h + bowl_h - 0.02 * sc, 0.0)
	body.add_child(ember_mesh)

	# Outer & inner emissive flame cones.
	var flame_y := ped_h + bowl_h
	var outer_flame := MeshInstance3D.new()
	var ofm := CylinderMesh.new()
	ofm.top_radius = 0.03 * sc
	ofm.bottom_radius = 0.32 * sc
	ofm.height = 0.92 * sc
	ofm.radial_segments = 7
	ofm.material = pal["flame_outer"]
	outer_flame.mesh = ofm
	outer_flame.position = Vector3(0.0, flame_y + 0.42 * sc, 0.0)
	outer_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(outer_flame)

	var core_flame := MeshInstance3D.new()
	var cfm := CylinderMesh.new()
	cfm.top_radius = 0.02 * sc
	cfm.bottom_radius = 0.16 * sc
	cfm.height = 0.56 * sc
	cfm.radial_segments = 6
	cfm.material = pal["flame_core"]
	core_flame.mesh = cfm
	core_flame.position = Vector3(0.0, flame_y + 0.25 * sc, 0.0)
	core_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(core_flame)

	# Shadow-free OmniLight3D for warm illumination within FPS budget.
	if enable_light:
		var light := OmniLight3D.new()
		light.name = "TorchLight"
		light.shadow_enabled = false
		light.light_color = Color(1.0, 0.62, 0.24, 1.0)
		light.light_energy = 2.8
		light.omni_range = 15.0 * sc
		light.omni_attenuation = 1.35
		light.position = Vector3(0.0, flame_y + 0.65 * sc, 0.0)
		body.add_child(light)

	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = 0.44 * sc
	cs.height = ped_h + bowl_h
	col.shape = cs
	col.position = Vector3(0.0, (ped_h + bowl_h) * 0.5, 0.0)
	body.add_child(col)

	return body


static func _generate_craggy_rock_mesh(
	radius: float,
	rng: RandomNumberGenerator,
	mat: Material
) -> Dictionary:
	# Start with an octahedron and subdivide twice for 128 crisp rock facets.
	var verts: Array[Vector3] = [
		Vector3(0.0, 1.0, 0.0),
		Vector3(1.0, 0.0, 0.0),
		Vector3(0.0, 0.0, 1.0),
		Vector3(-1.0, 0.0, 0.0),
		Vector3(0.0, 0.0, -1.0),
		Vector3(0.0, -1.0, 0.0),
	]
	var tris: Array[Vector3i] = [
		Vector3i(0, 1, 2),
		Vector3i(0, 2, 3),
		Vector3i(0, 3, 4),
		Vector3i(0, 4, 1),
		Vector3i(5, 2, 1),
		Vector3i(5, 3, 2),
		Vector3i(5, 4, 3),
		Vector3i(5, 1, 4),
	]

	for _sub in range(2):
		var next_tris: Array[Vector3i] = []
		var edge_cache: Dictionary = {}
		for t in tris:
			var ab := _get_midpoint_index(t.x, t.y, verts, edge_cache)
			var bc := _get_midpoint_index(t.y, t.z, verts, edge_cache)
			var ca := _get_midpoint_index(t.z, t.x, verts, edge_cache)
			next_tris.append(Vector3i(t.x, ab, ca))
			next_tris.append(Vector3i(t.y, bc, ab))
			next_tris.append(Vector3i(t.z, ca, bc))
			next_tris.append(Vector3i(ab, bc, ca))
		tris = next_tris

	var p1 := rng.randf_range(0.0, TAU)
	var p2 := rng.randf_range(0.0, TAU)
	var p3 := rng.randf_range(0.0, TAU)
	var squash_y := rng.randf_range(0.74, 0.94)
	var stretch_x := rng.randf_range(0.92, 1.18)
	var stretch_z := rng.randf_range(0.92, 1.18)

	var displaced := PackedVector3Array()
	displaced.resize(verts.size())
	for i in range(verts.size()):
		var dir := verts[i].normalized()
		var strata := sin(dir.y * 5.2 + p1) * 0.10
		var ridge := cos(dir.x * 4.1 + dir.z * 3.7 + p2) * 0.14
		var chip := sin(dir.z * 6.3 - dir.x * 2.9 + p3) * 0.08
		var r_scale := radius * clampf(0.88 + strata + ridge + chip, 0.62, 1.24)
		var v := Vector3(
			dir.x * r_scale * stretch_x,
			dir.y * r_scale * squash_y,
			dir.z * r_scale * stretch_z
		)
		# Flatten bottom slightly so boulders sit naturally in sand/rock.
		if v.y < -radius * 0.45:
			v.y = lerpf(v.y, -radius * 0.45, 0.55)
		displaced[i] = v

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_low := Color(0.56, 0.44, 0.29, 1.0)
	var c_mid := Color(0.74, 0.60, 0.39, 1.0)
	var c_high := Color(0.88, 0.75, 0.50, 1.0)

	for t in tris:
		var va := displaced[t.x]
		var vb := displaced[t.y]
		var vc := displaced[t.z]
		var ca := _rock_vertex_color(va, radius, c_low, c_mid, c_high)
		var cb := _rock_vertex_color(vb, radius, c_low, c_mid, c_high)
		var cc := _rock_vertex_color(vc, radius, c_low, c_mid, c_high)
		_add_tri(st, va, vb, vc, ca, cb, cc)

	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)

	return {
		"mesh": mesh,
		"points": displaced,
	}


static func _generate_pillar_shaft_mesh(
	height: float,
	bot_r: float,
	top_r: float,
	broken_top: bool,
	rng: RandomNumberGenerator,
	mat: Material
) -> Dictionary:
	var sides := 10
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var bot_ring: Array[Vector3] = []
	var top_ring: Array[Vector3] = []
	var hull_pts := PackedVector3Array()

	var break_tilt_x := rng.randf_range(-0.35, 0.35) if broken_top else 0.0
	var break_tilt_z := rng.randf_range(-0.35, 0.35) if broken_top else 0.0

	for i in range(sides):
		var ang := (float(i) / float(sides)) * TAU
		var flute := 1.0 - 0.04 * float(i % 2)
		var bx := cos(ang) * bot_r * flute
		var bz := sin(ang) * bot_r * flute
		var tx := cos(ang) * top_r * flute
		var tz := sin(ang) * top_r * flute
		var jag := 0.0
		if broken_top:
			jag = tx * break_tilt_x + tz * break_tilt_z + rng.randf_range(-0.14, 0.14) * top_r
		var bv := Vector3(bx, 0.0, bz)
		var tv := Vector3(tx, maxf(0.4, height + jag), tz)
		bot_ring.append(bv)
		top_ring.append(tv)
		hull_pts.append(bv)
		hull_pts.append(tv)

	var col_side := Color(1.0, 1.0, 1.0, 1.0)
	for i in range(sides):
		var j := (i + 1) % sides
		_add_quad_faceted(st, bot_ring[i], bot_ring[j], top_ring[j], top_ring[i], col_side, col_side)

	# Cap top & bottom.
	var bot_center := Vector3.ZERO
	var top_center := Vector3(0.0, height, 0.0)
	for i in range(sides):
		var j := (i + 1) % sides
		_add_tri(st, bot_center, bot_ring[j], bot_ring[i], col_side, col_side, col_side)
		_add_tri(st, top_center, top_ring[i], top_ring[j], col_side, col_side, col_side)

	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)

	return {
		"mesh": mesh,
		"points": hull_pts,
	}


static func _get_midpoint_index(a: int, b: int, verts: Array[Vector3], cache: Dictionary) -> int:
	var lo := mini(a, b)
	var hi := maxi(a, b)
	var key := (lo << 16) | hi
	if cache.has(key):
		return int(cache[key])
	var mid := ((verts[a] + verts[b]) * 0.5).normalized()
	var idx := verts.size()
	verts.append(mid)
	cache[key] = idx
	return idx


static func _rock_vertex_color(
	v: Vector3,
	radius: float,
	c_low: Color,
	c_mid: Color,
	c_high: Color
) -> Color:
	var h_norm := clampf((v.y / maxf(0.1, radius)) * 0.5 + 0.5, 0.0, 1.0)
	if h_norm < 0.5:
		return c_low.lerp(c_mid, h_norm * 2.0)
	return c_mid.lerp(c_high, (h_norm - 0.5) * 2.0)


static func _add_quad_faceted(
	st: SurfaceTool,
	p0: Vector3,
	p1: Vector3,
	p2: Vector3,
	p3: Vector3,
	c_bot: Color,
	c_top: Color
) -> void:
	_add_tri(st, p0, p1, p2, c_bot, c_bot, c_top)
	_add_tri(st, p0, p2, p3, c_bot, c_top, c_top)


static func _add_tri(
	st: SurfaceTool,
	va: Vector3,
	vb: Vector3,
	vc: Vector3,
	ca: Color,
	cb: Color,
	cc: Color
) -> void:
	st.set_color(ca)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(va)
	st.set_color(cb)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(vb)
	st.set_color(cc)
	st.set_uv(Vector2(0.5, 1.0))
	st.add_vertex(vc)
