extends RefCounted

## Shared High-Poly Sculptural Mesh Kit (Godot 4.6.1).
## Generates cached, smooth-normal, UV-mapped ArrayMesh & high-segment primitive meshes
## to eliminate boxy silhouettes across all maps, landmarks, props, enemies, and obstacles,
## while keeping clean UVs ready for the upcoming PBR texture pass.

static var _mesh_cache: Dictionary = {}


static func _cache_key(prefix: String, vals: Array) -> String:
	var parts := PackedStringArray([prefix])
	for v in vals:
		if v is float:
			parts.append("%.3f" % v)
		elif v is Vector3:
			parts.append("%.3f_%.3f_%.3f" % [v.x, v.y, v.z])
		else:
			parts.append(str(v))
	return "|".join(parts)


## Chamfered / beveled architectural block (smoothly catches specular rim highlights).
static func make_beveled_box(size: Vector3, bevel: float = 0.08) -> ArrayMesh:
	var b := clampf(bevel, 0.01, minf(size.x, minf(size.y, size.z)) * 0.35)
	var key := _cache_key("bbox", [size, b])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	# Build a 3-ring rounded/beveled prism along Y using SurfaceTool for clean UVs & normals.
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var ix := maxf(0.01, hx - b)
	var iz := maxf(0.01, hz - b)
	var iy := maxf(0.01, hy - b)

	# 8-point chamfered octagon profile in XZ
	var profile_outer: Array[Vector2] = [
		Vector2(-ix, -hz), Vector2(ix, -hz),
		Vector2(hx, -iz), Vector2(hx, iz),
		Vector2(ix, hz), Vector2(-ix, hz),
		Vector2(-hx, iz), Vector2(-hx, -iz),
	]
	var inset_scale := 0.0
	if hx > 0.01 and hz > 0.01:
		inset_scale = minf(ix / hx, iz / hz)
	var profile_cap: Array[Vector2] = []
	for pt in profile_outer:
		profile_cap.append(Vector2(
			clampf(pt.x, -ix, ix),
			clampf(pt.y, -iz, iz)
		))
	if inset_scale < 0.01:
		profile_cap = profile_outer

	var rings_y: Array[float] = [-hy, -iy, iy, hy]
	var rings_pts: Array = [profile_cap, profile_outer, profile_outer, profile_cap]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n := profile_outer.size()
	for r in range(rings_y.size() - 1):
		var y0: float = rings_y[r]
		var y1: float = rings_y[r + 1]
		var p0: Array = rings_pts[r]
		var p1: Array = rings_pts[r + 1]
		var v0 := float(r) / 3.0
		var v1 := float(r + 1) / 3.0
		for i in range(n):
			var j := (i + 1) % n
			var u0 := float(i) / float(n)
			var u1 := float(i + 1) / float(n)
			var a := Vector3(p0[i].x, y0, p0[i].y)
			var b_pt := Vector3(p0[j].x, y0, p0[j].y)
			var c := Vector3(p1[j].x, y1, p1[j].y)
			var d := Vector3(p1[i].x, y1, p1[i].y)
			_add_quad(st, a, b_pt, c, d, Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1))

	# Top cap
	var top_center := Vector3(0.0, hy, 0.0)
	for i in range(n):
		var j := (i + 1) % n
		var p_a := Vector3(profile_cap[i].x, hy, profile_cap[i].y)
		var p_b := Vector3(profile_cap[j].x, hy, profile_cap[j].y)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(top_center)
		st.set_uv(Vector2(0.5 + p_a.x / maxf(0.1, size.x), 0.5 + p_a.z / maxf(0.1, size.z)))
		st.add_vertex(p_a)
		st.set_uv(Vector2(0.5 + p_b.x / maxf(0.1, size.x), 0.5 + p_b.z / maxf(0.1, size.z)))
		st.add_vertex(p_b)

	# Bottom cap
	var bot_center := Vector3(0.0, -hy, 0.0)
	for i in range(n):
		var j := (i + 1) % n
		var p_a := Vector3(profile_cap[i].x, -hy, profile_cap[i].y)
		var p_b := Vector3(profile_cap[j].x, -hy, profile_cap[j].y)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(bot_center)
		st.set_uv(Vector2(0.5 + p_b.x / maxf(0.1, size.x), 0.5 + p_b.z / maxf(0.1, size.z)))
		st.add_vertex(p_b)
		st.set_uv(Vector2(0.5 + p_a.x / maxf(0.1, size.x), 0.5 + p_a.z / maxf(0.1, size.z)))
		st.add_vertex(p_a)

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Organically displaced high-poly boulder / crag / volcanic rock (zero boxy rocks!).
static func make_sculpted_rock(
	radius: float,
	seed_val: int = 1,
	stretch: Vector3 = Vector3.ONE,
	lon_segs: int = 18,
	lat_segs: int = 12
) -> ArrayMesh:
	var s_mod := seed_val % 11
	var key := _cache_key("rock", [radius, s_mod, stretch, lon_segs, lat_segs])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ph := float(s_mod) * 1.73

	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((lat_segs + 1) * (lon_segs + 1))
	uvs.resize((lat_segs + 1) * (lon_segs + 1))

	for lat in range(lat_segs + 1):
		var v := float(lat) / float(lat_segs)
		var theta := v * PI
		var sin_t := sin(theta)
		var cos_t := cos(theta)
		for lon in range(lon_segs + 1):
			var u := float(lon) / float(lon_segs)
			var phi := u * TAU
			var dir := Vector3(sin_t * cos(phi), cos_t, sin_t * sin(phi))
			# Multi-octave organic rock displacement (seamless in phi via dir coordinates).
			var n1 := sin(dir.x * 3.1 + ph) * cos(dir.y * 2.7 - ph * 0.6) * sin(dir.z * 3.4 + ph * 0.4)
			var n2 := sin(dir.x * 6.3 - dir.z * 5.2 + ph * 1.3) * cos(dir.y * 5.8 + ph)
			var crag := 1.0 + n1 * 0.22 + n2 * 0.09
			# Slightly flatten bottom so rocks seat solidly into ground.
			var y_flat := dir.y
			if y_flat < -0.55:
				y_flat = lerpf(y_flat, -0.58, 0.45)
			var pos := Vector3(dir.x * stretch.x, y_flat * stretch.y, dir.z * stretch.z) * (radius * crag)
			var idx := lat * (lon_segs + 1) + lon
			grid[idx] = pos
			uvs[idx] = Vector2(u * 2.0, v * 2.0)

	for lat in range(lat_segs):
		for lon in range(lon_segs):
			var i00 := lat * (lon_segs + 1) + lon
			var i10 := i00 + 1
			var i01 := (lat + 1) * (lon_segs + 1) + lon
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i01], grid[i11], grid[i10], uvs[i00], uvs[i01], uvs[i11], uvs[i10])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Classical / monumental fluted column with entasis taper and molded top/bottom rings.
static func make_fluted_column(
	radius: float,
	height: float,
	flutes: int = 12,
	segments: int = 36
) -> ArrayMesh:
	var key := _cache_key("fcol", [radius, height, flutes, segments])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings := 10
	var hy := height * 0.5
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((rings + 1) * (segments + 1))
	uvs.resize((rings + 1) * (segments + 1))

	for r in range(rings + 1):
		var v := float(r) / float(rings)
		var y := lerpf(-hy, hy, v)
		# Entasis + molded base/capital flare
		var profile_r := radius * lerpf(1.06, 0.90, v)
		var flute_mask := 1.0
		if v < 0.08 or v > 0.92:
			profile_r *= 1.18
			flute_mask = 0.0
		elif v < 0.14 or v > 0.86:
			flute_mask = 0.45
		for s in range(segments + 1):
			var u := float(s) / float(segments)
			var ang := u * TAU
			var groove := -absf(sin(ang * float(flutes) * 0.5)) * 0.095 * radius * flute_mask
			var rr := profile_r + groove
			var idx := r * (segments + 1) + s
			grid[idx] = Vector3(cos(ang) * rr, y, sin(ang) * rr)
			uvs[idx] = Vector2(u * 2.0, v * maxf(1.0, height / maxf(0.5, radius * 2.0)))

	for r in range(rings):
		for s in range(segments):
			var i00 := r * (segments + 1) + s
			var i10 := i00 + 1
			var i01 := (r + 1) * (segments + 1) + s
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i10], grid[i11], grid[i01], uvs[i00], uvs[i10], uvs[i11], uvs[i01])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## True curved semicircular archway / rib / bridge span (in XY plane, extruded along Z).
static func make_curved_arch(
	span: float,
	rise: float,
	thickness: float = 0.75,
	depth: float = 1.2,
	segments: int = 18
) -> ArrayMesh:
	var key := _cache_key("arch", [span, rise, thickness, depth, segments])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rx := span * 0.5
	var ry := rise
	var hd := depth * 0.5
	var ht := thickness * 0.5

	var inner_f: Array[Vector3] = []
	var outer_f: Array[Vector3] = []
	var inner_b: Array[Vector3] = []
	var outer_b: Array[Vector3] = []

	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var ang := lerpf(PI, 0.0, t)
		var cx := cos(ang) * rx
		var cy := sin(ang) * ry
		var nrm := Vector2(cos(ang) / maxf(0.1, rx), sin(ang) / maxf(0.1, ry)).normalized()
		var ix := cx - nrm.x * ht
		var iy := cy - nrm.y * ht
		var ox := cx + nrm.x * ht
		var oy := cy + nrm.y * ht
		inner_f.append(Vector3(ix, iy, hd))
		outer_f.append(Vector3(ox, oy, hd))
		inner_b.append(Vector3(ix, iy, -hd))
		outer_b.append(Vector3(ox, oy, -hd))

	for i in range(segments):
		var u0 := float(i) / float(segments)
		var u1 := float(i + 1) / float(segments)
		# Front face
		_add_quad(st, inner_f[i], inner_f[i + 1], outer_f[i + 1], outer_f[i], Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1))
		# Back face
		_add_quad(st, outer_b[i], outer_b[i + 1], inner_b[i + 1], inner_b[i], Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1))
		# Outer rim
		_add_quad(st, outer_f[i], outer_f[i + 1], outer_b[i + 1], outer_b[i], Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1))
		# Inner soffit
		_add_quad(st, inner_b[i], inner_b[i + 1], inner_f[i + 1], inner_f[i], Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Organic multi-lobed tree canopy / bush foliage (zero plain spheres or boxes!).
static func make_sculpted_canopy(
	radius: float,
	seed_val: int = 1,
	stretch: Vector3 = Vector3(1.12, 0.86, 1.12)
) -> ArrayMesh:
	var s_mod := seed_val % 9
	var key := _cache_key("canopy", [radius, s_mod, stretch])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lon_segs := 20
	var lat_segs := 14
	var ph := float(s_mod) * 2.13

	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((lat_segs + 1) * (lon_segs + 1))
	uvs.resize((lat_segs + 1) * (lon_segs + 1))

	for lat in range(lat_segs + 1):
		var v := float(lat) / float(lat_segs)
		var theta := v * PI
		var sin_t := sin(theta)
		var cos_t := cos(theta)
		for lon in range(lon_segs + 1):
			var u := float(lon) / float(lon_segs)
			var phi := u * TAU
			var dir := Vector3(sin_t * cos(phi), cos_t, sin_t * sin(phi))
			var puffs := 1.0 + 0.16 * sin(dir.x * 4.5 + ph) * cos(dir.z * 4.5 - ph) + 0.10 * sin(dir.y * 5.2 + dir.x * 3.0)
			var pos := Vector3(dir.x * stretch.x, dir.y * stretch.y, dir.z * stretch.z) * (radius * puffs)
			var idx := lat * (lon_segs + 1) + lon
			grid[idx] = pos
			uvs[idx] = Vector2(u * 2.0, v * 2.0)

	for lat in range(lat_segs):
		for lon in range(lon_segs):
			var i00 := lat * (lon_segs + 1) + lon
			var i10 := i00 + 1
			var i01 := (lat + 1) * (lon_segs + 1) + lon
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i01], grid[i11], grid[i10], uvs[i00], uvs[i01], uvs[i11], uvs[i10])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Scalloped / drooping alpine pine tier (replaces plain smooth cones on trees!).
static func make_scalloped_pine_tier(
	top_r: float,
	bot_r: float,
	height: float,
	lobes: int = 9,
	segments: int = 28
) -> ArrayMesh:
	var key := _cache_key("pine", [top_r, bot_r, height, lobes, segments])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings := 5
	var hy := height * 0.5
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((rings + 1) * (segments + 1))
	uvs.resize((rings + 1) * (segments + 1))

	for r in range(rings + 1):
		var v := float(r) / float(rings)
		var base_y := lerpf(hy, -hy, v)
		var base_r := lerpf(top_r, bot_r, pow(v, 0.88))
		for s in range(segments + 1):
			var u := float(s) / float(segments)
			var ang := u * TAU
			var bough := sin(ang * float(lobes))
			var rr := maxf(0.02, base_r * (1.0 + bough * 0.16 * v))
			var droop := -maxf(0.0, bough) * 0.14 * height * v
			var idx := r * (segments + 1) + s
			grid[idx] = Vector3(cos(ang) * rr, base_y + droop, sin(ang) * rr)
			uvs[idx] = Vector2(u * 2.0, v)

	for r in range(rings):
		for s in range(segments):
			var i00 := r * (segments + 1) + s
			var i10 := i00 + 1
			var i01 := (r + 1) * (segments + 1) + s
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i01], grid[i11], grid[i10], uvs[i00], uvs[i01], uvs[i11], uvs[i10])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Ribbed architectural / geodesic / temple dome.
static func make_ornate_dome(
	radius: float,
	height: float,
	ribs: int = 12,
	segments: int = 28
) -> ArrayMesh:
	var key := _cache_key("dome", [radius, height, ribs, segments])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lat_segs := 10
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((lat_segs + 1) * (segments + 1))
	uvs.resize((lat_segs + 1) * (segments + 1))

	for lat in range(lat_segs + 1):
		var v := float(lat) / float(lat_segs)
		var theta := v * (PI * 0.5)
		var y := cos(theta) * height
		var rr_base := sin(theta) * radius
		for s in range(segments + 1):
			var u := float(s) / float(segments)
			var ang := u * TAU
			var rib := pow(absf(cos(ang * float(ribs) * 0.5)), 6.0) * 0.06 * radius * sin(theta)
			var rr := rr_base + rib
			var idx := lat * (segments + 1) + s
			grid[idx] = Vector3(cos(ang) * rr, y, sin(ang) * rr)
			uvs[idx] = Vector2(u * 2.0, v)

	for lat in range(lat_segs):
		for s in range(segments):
			var i00 := lat * (segments + 1) + s
			var i10 := i00 + 1
			var i01 := (lat + 1) * (segments + 1) + s
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i01], grid[i11], grid[i10], uvs[i00], uvs[i01], uvs[i11], uvs[i10])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Sweeping curved pagoda / dynasty roof eave (replaces flat boxy pagoda roofs!).
static func make_curved_roof_eave(
	width: float,
	depth: float,
	height: float,
	upturn: float = 0.42
) -> ArrayMesh:
	var key := _cache_key("eave", [width, depth, height, upturn])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 6
	var hw := width * 0.5
	var hd := depth * 0.5

	var ring_verts: Array = []
	for r in range(rings + 1):
		var t := float(r) / float(rings)  # 0 = apex, 1 = outer eave tip
		var sx := lerpf(0.14, 1.0, t) * hw
		var sz := lerpf(0.14, 1.0, t) * hd
		# Concave sweep downward then graceful upturned corners
		var drop := pow(t, 1.35) * height
		var corner_lift := pow(t, 3.0) * upturn
		var pts: Array[Vector3] = [
			Vector3(-sx, height - drop + corner_lift, -sz),
			Vector3(0.0, height - drop, -sz),
			Vector3(sx, height - drop + corner_lift, -sz),
			Vector3(sx, height - drop, 0.0),
			Vector3(sx, height - drop + corner_lift, sz),
			Vector3(0.0, height - drop, sz),
			Vector3(-sx, height - drop + corner_lift, sz),
			Vector3(-sx, height - drop, 0.0),
		]
		ring_verts.append(pts)

	var n := 8
	for r in range(rings):
		var v0 := float(r) / float(rings)
		var v1 := float(r + 1) / float(rings)
		var r0: Array = ring_verts[r]
		var r1: Array = ring_verts[r + 1]
		for i in range(n):
			var j := (i + 1) % n
			var u0 := float(i) / float(n)
			var u1 := float(i + 1) / float(n)
			_add_quad(st, r0[i], r1[i], r1[j], r0[j], Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0))

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Curved tapered horn / claw / vine tendril / dragon prow.
static func make_horn(
	base_r: float,
	length: float,
	curve: float = 0.35,
	segments: int = 12
) -> ArrayMesh:
	var key := _cache_key("horn", [base_r, length, curve, segments])
	if _mesh_cache.has(key):
		return _mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 10
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((rings + 1) * (segments + 1))
	uvs.resize((rings + 1) * (segments + 1))

	for r in range(rings + 1):
		var t := float(r) / float(rings)
		var rr := maxf(0.008, base_r * pow(1.0 - t, 1.15))
		var cy := t * length
		var cz := -curve * length * (t * t)
		for s in range(segments + 1):
			var u := float(s) / float(segments)
			var ang := u * TAU
			var idx := r * (segments + 1) + s
			grid[idx] = Vector3(cos(ang) * rr, cy, cz + sin(ang) * rr)
			uvs[idx] = Vector2(u, t)

	for r in range(rings):
		for s in range(segments):
			var i00 := r * (segments + 1) + s
			var i10 := i00 + 1
			var i01 := (r + 1) * (segments + 1) + s
			var i11 := i01 + 1
			_add_quad(st, grid[i00], grid[i10], grid[i11], grid[i01], uvs[i00], uvs[i10], uvs[i11], uvs[i01])

	st.generate_normals()
	var mesh := st.commit()
	_mesh_cache[key] = mesh
	return mesh


static func make_torus(major_r: float, minor_r: float, rings: int = 28, ring_segs: int = 14) -> TorusMesh:
	var tm := TorusMesh.new()
	tm.inner_radius = maxf(0.02, major_r - minor_r)
	tm.outer_radius = major_r + minor_r
	tm.rings = rings
	tm.ring_segments = ring_segs
	return tm


static func _add_quad(
	st: SurfaceTool,
	a: Vector3, b: Vector3, c: Vector3, d: Vector3,
	uva: Vector2, uvb: Vector2, uvc: Vector2, uvd: Vector2
) -> void:
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvb)
	st.add_vertex(b)
	st.set_uv(uvc)
	st.add_vertex(c)
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvc)
	st.add_vertex(c)
	st.set_uv(uvd)
	st.add_vertex(d)
