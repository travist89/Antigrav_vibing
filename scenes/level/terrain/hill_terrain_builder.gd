extends RefCounted

## Generates the high-polygon sculpted mountain heightfield mesh,
## matching ConcavePolygonShape3D (backface_collision = true),
## and HillTerrainData query asset.

const HillTerrainDataScript = preload("res://scenes/level/terrain/hill_terrain_data.gd")

const CLIFF_BASE_Y := -3.0
const BOSS_Z_CLEARANCE := -82.0
const BOSS_MAX_SURFACE_Y := 24.5


static func build_hill_terrain(rng: RandomNumberGenerator, config: Dictionary = {}) -> Dictionary:
	var local_rng := rng if rng != null else RandomNumberGenerator.new()
	var seed_val := int(config.get("seed", local_rng.randi()))

	var data := HillTerrainDataScript.new()
	data.seed_value = seed_val
	data.start_pos = Vector3(0.0, 0.0, -5.0)

	var total_length_z := clampf(
		float(config.get("total_length_z", local_rng.randf_range(165.0, 179.0))),
		155.0,
		185.0
	)
	var summit_height := clampf(
		float(config.get("summit_height", local_rng.randf_range(72.0, 81.0))),
		68.0,
		86.0
	)
	var x_half_extent := clampf(float(config.get("x_half_extent", 42.0)), 32.0, 52.0)
	var z_step := clampf(float(config.get("z_step", 0.65)), 0.45, 0.85)
	var x_step := clampf(float(config.get("x_step", 0.84)), 0.55, 1.05)

	var grid_rows := maxi(220, int(round(total_length_z / z_step)) + 1)
	var grid_cols := maxi(85, int(round((2.0 * x_half_extent) / x_step)) + 1)
	if grid_cols % 2 == 0:
		grid_cols += 1

	data.total_length_z = total_length_z
	data.summit_height = summit_height
	data.z_max = data.start_pos.z
	data.z_min = data.start_pos.z - total_length_z
	data.x_half_extent = x_half_extent
	data.grid_cols = grid_cols
	data.grid_rows = grid_rows

	# Build spine waypoints across 6 stages (5 intermediate rest terraces + summit).
	var enable_bridges := bool(config.get("enable_bridge_gaps", false))
	var phase_a := local_rng.randf_range(0.0, TAU)
	var phase_b := local_rng.randf_range(0.0, TAU)
	var phase_c := local_rng.randf_range(0.0, TAU)
	var meander_amp := local_rng.randf_range(3.2, 4.4)
	var summit_x_offset := clampf(sin(phase_a * 0.7) * 2.2, -2.5, 2.5)

	data.summit_pos = Vector3(summit_x_offset, summit_height, data.z_min)

	# Stage boundaries in progress p in [0, 1].
	# Lower/mid stages stay ~17-23 deg so z=-82 stays <= 24.5m (art_07 ScorpionKingTankBoss clearance).
	# Upper stages steepen to ~34-42 deg up to summit_height (68..86m).
	var stage_p := PackedFloat32Array([0.0, 0.16, 0.32, 0.47, 0.64, 0.82, 1.0])
	var y1 := local_rng.randf_range(5.6, 6.8)
	var y2 := y1 + local_rng.randf_range(7.2, 8.6)
	var y3 := minf(23.5, y2 + local_rng.randf_range(7.4, 8.8))
	var mid_span := summit_height - y3
	var y4 := y3 + mid_span * local_rng.randf_range(0.28, 0.32)
	var y5 := y3 + mid_span * local_rng.randf_range(0.62, 0.66)
	var stage_y := PackedFloat32Array([0.0, y1, y2, y3, y4, y5, summit_height])

	var terrace_half_len_p := 0.017 # ~2.9m half-length => ~5.8m flat terrace

	var row_spine_y := PackedFloat32Array()
	var row_terrace_mask := PackedFloat32Array()
	row_spine_y.resize(grid_rows)
	row_terrace_mask.resize(grid_rows)
	data.path_center_xs.resize(grid_rows)
	data.path_half_widths.resize(grid_rows)

	var bridge_gaps: Array[Dictionary] = []
	if enable_bridges:
		for b_stage in [1, 3]:
			var bp := stage_p[b_stage] + terrace_half_len_p * 0.4
			var bz_start := data.z_max - bp * total_length_z
			var bz_end := bz_start - 10.5
			bridge_gaps.append({
				"z_start": bz_start,
				"z_end": bz_end,
				"y": stage_y[b_stage],
				"half_width": 3.6,
			})
	data.bridge_gaps = bridge_gaps

	for r in range(grid_rows):
		var p := float(r) / float(grid_rows - 1)
		var z := lerpf(data.z_max, data.z_min, p)

		# Find stage index s in [0..5]
		var s := 0
		for k in range(6):
			if p >= stage_p[k] and (p <= stage_p[k + 1] or k == 5):
				s = k
				break

		var p0 := stage_p[s]
		var p1 := stage_p[s + 1]
		var ya := stage_y[s]
		var yb := stage_y[s + 1]

		# Flat zone around intermediate stage boundaries (p0 if s>0, p1 if s<5)
		var ramp_p0 := p0 + (terrace_half_len_p if s > 0 else 0.015)
		var ramp_p1 := p1 - (terrace_half_len_p if s < 5 else 0.018)
		var u_ramp := clampf((p - ramp_p0) / maxf(0.005, ramp_p1 - ramp_p0), 0.0, 1.0)
		# Smooth C1 ramp entry/exit (blends linear slope with smoothstep)
		var u_smooth := u_ramp * u_ramp * (3.0 - 2.0 * u_ramp)
		var u_blend := lerpf(u_ramp, u_smooth, 0.22)
		var sy := lerpf(ya, yb, u_blend)

		# Compute terrace mask (1.0 on flat terraces and Start/Summit seams, 0.0 on steep ramps)
		var t_mask := 0.0
		if p <= 0.025 or p >= 0.975:
			t_mask = 1.0
		else:
			for k in range(1, 6):
				var dist_t := absf(p - stage_p[k])
				if dist_t < terrace_half_len_p * 1.45:
					t_mask = maxf(t_mask, 1.0 - _smoothstep(terrace_half_len_p * 0.65, terrace_half_len_p * 1.45, dist_t))

		row_spine_y[r] = sy
		row_terrace_mask[r] = t_mask

		# Gentle switchback meandering center_x (±4.4m), anchored at 0.0 at StartPad and summit_x_offset at SummitPad
		var start_env := _smoothstep(0.0, 0.10, p)
		var end_env := _smoothstep(0.86, 1.0, p)
		var wave := (
			sin(p * PI * 3.0 + phase_a) * 0.68
			+ sin(p * PI * 5.0 + phase_b) * 0.32
		) * meander_amp
		var cx := wave * start_env * (1.0 - end_env) + summit_x_offset * end_env
		if p <= 0.005:
			cx = 0.0
		data.path_center_xs[r] = cx

		# Path half-width: 6.2m at start, narrows to ~4.3m on upper pitches, widens on terraces & summit
		var base_hw := lerpf(5.8, 4.3, pow(p, 0.85))
		base_hw += t_mask * 0.75
		base_hw = lerpf(base_hw, 6.2, 1.0 - _smoothstep(0.0, 0.06, p))
		base_hw = lerpf(base_hw, 6.0, _smoothstep(0.92, 1.0, p))
		data.path_half_widths[r] = base_hw

	# Enforce boss clearance around z = -82.0 cleanly if random roll came close
	var boss_p := clampf((data.z_max - BOSS_Z_CLEARANCE) / maxf(1.0, total_length_z), 0.0, 1.0)
	var boss_row := clampi(int(round(boss_p * float(grid_rows - 1))), 0, grid_rows - 1)
	if row_spine_y[boss_row] > BOSS_MAX_SURFACE_Y:
		var excess := row_spine_y[boss_row] - BOSS_MAX_SURFACE_Y
		for r in range(grid_rows):
			var rp := float(r) / float(grid_rows - 1)
			var w := exp(-pow((rp - boss_p) / 0.14, 2.0))
			row_spine_y[r] = maxf(0.0, row_spine_y[r] - excess * w)

	# Build stage_terraces metadata
	var terraces: Array[Dictionary] = []
	for k in range(1, 6):
		var tp := stage_p[k]
		var tr := clampi(int(round(tp * float(grid_rows - 1))), 0, grid_rows - 1)
		var tz := lerpf(data.z_max, data.z_min, tp)
		terraces.append({
			"center": Vector3(data.path_center_xs[tr], row_spine_y[tr], tz),
			"width": data.path_half_widths[tr] * 2.0,
			"length": terrace_half_len_p * 2.0 * total_length_z,
			"progress": tp,
			"stage": k - 1,
		})
	data.stage_terraces = terraces

	# Populate full 2D heightfield + vertex colors
	var total_verts := grid_rows * grid_cols
	data.heights.resize(total_verts)
	data.normals.resize(total_verts)

	var positions := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	positions.resize(total_verts)
	uvs.resize(total_verts)
	colors.resize(total_verts)

	for r in range(grid_rows):
		var p := float(r) / float(grid_rows - 1)
		var z := lerpf(data.z_max, data.z_min, p)
		var sy := row_spine_y[r]
		var t_mask := row_terrace_mask[r]
		var cx := data.path_center_xs[r]
		var hw := data.path_half_widths[r]
		var seam_fade := _smoothstep(0.0, 0.025, p) * (1.0 - _smoothstep(0.975, 1.0, p))

		# Check if row falls inside an optional bridge chasm
		var in_bridge_gap := false
		var bridge_drop := 0.0
		for gap in bridge_gaps:
			var gz_hi := maxf(float(gap.z_start), float(gap.z_end))
			var gz_lo := minf(float(gap.z_start), float(gap.z_end))
			if z <= gz_hi and z >= gz_lo:
				in_bridge_gap = true
				var mid_z := 0.5 * (gz_hi + gz_lo)
				var half_span := maxf(0.5, 0.5 * (gz_hi - gz_lo))
				var gap_t := 1.0 - absf(z - mid_z) / half_span
				bridge_drop = 11.0 * _smoothstep(0.0, 0.32, gap_t)
				break

		for c in range(grid_cols):
			var u := float(c) / float(grid_cols - 1)
			var x := lerpf(-x_half_extent, x_half_extent, u)
			var dx := x - cx
			var abs_dx := absf(dx)
			var idx := r * grid_cols + c

			var y := sy
			var grit := _fbm_2d(x * 0.42 + 17.0, z * 0.42 - 9.0, seed_val)

			if abs_dx <= hw:
				# Climbable path surface: micro-terraced sandstone ledges + subtle rock undulation
				var ramp_activity := (1.0 - t_mask) * seam_fade
				var strata_coord := (-z + dx * 0.14) * 1.12 + phase_c
				var micro_ledge := (sin(strata_coord) + 0.32 * sin(strata_coord * 2.0)) * 0.11 * ramp_activity
				var path_bump := (_fbm_2d(x * 0.24, z * 0.24, seed_val + 31) - 0.5) * 0.28 * seam_fade * (1.0 - 0.65 * t_mask)
				# Slight raised lip along path edges so the player feels the shoulder before stepping off
				var edge_t := _smoothstep(hw * 0.72, hw, abs_dx)
				var lip := edge_t * 0.12 * seam_fade * (1.0 - 0.5 * t_mask)
				y += micro_ledge + path_bump + lip
			else:
				# Flanking sculpted 55-72 deg craggy mountain cliff walls dropping to y = -3.0
				var d_out := abs_dx - hw
				# Keep StartPad edge smooth near z = -5.0
				var flank_slope := lerpf(1.78, 2.28, _fbm_2d(x * 0.08, z * 0.08, seed_val + 77))
				# Near start row (z = -5), keep flank slope crisp so flanks tuck beneath desert floor by |x| ~ 12m
				if p < 0.06:
					flank_slope = maxf(flank_slope, 2.05)

				var cliff_drop := pow(d_out, 1.04) * flank_slope
				# Sculpted ridged multifractal sandstone crags along flanks
				var ridge_n := _ridged_2d(x * 0.13, z * 0.13, seed_val + 101)
				var strata_cliff := sin((-z * 0.45 + y * 0.35) + ridge_n * 2.5) * 0.55
				var crag_amp := _smoothstep(0.5, 4.5, d_out) * lerpf(1.1, 3.2, clampf(sy / 45.0, 0.0, 1.0))
				var crag := (ridge_n - 0.45) * crag_amp + strata_cliff * _smoothstep(1.2, 6.0, d_out) * 0.45

				# Ensure row 0 (StartPad) doesn't poke above y = 0.0 on the flanks
				var start_cap := 1.0 - _smoothstep(0.0, 0.035, p)
				y = sy - cliff_drop + crag * (1.0 - start_cap)
				if start_cap > 0.01:
					y = minf(y, sy - d_out * 1.45 * start_cap)

				y = maxf(CLIFF_BASE_Y, y)

			if in_bridge_gap and abs_dx <= hw + 1.5:
				var wall_blend := 1.0 - _smoothstep(hw * 0.75, hw + 1.5, abs_dx)
				y = maxf(CLIFF_BASE_Y, y - bridge_drop * wall_blend)

			# Exact zero-seam anchors on StartPad & SummitPad rows
			if r == 0 and abs_dx <= hw:
				y = 0.0
			elif r == grid_rows - 1 and abs_dx <= hw:
				y = summit_height

			data.heights[idx] = y
			positions[idx] = Vector3(x, y, z)
			uvs[idx] = Vector2(x * 0.12, z * 0.12)

			var path_mask := 1.0 - _smoothstep(hw * 0.85, hw + 1.8, abs_dx)
			if in_bridge_gap and abs_dx <= hw + 1.0:
				path_mask = 0.0
			var elev_norm := clampf(y / maxf(1.0, summit_height), 0.0, 1.0)
			colors[idx] = Color(path_mask, 1.0, elev_norm, clampf(grit, 0.0, 1.0))

	# Compute crevice_ao (Color.g) from local height Laplacian so canyons/ledges get crisp shading
	for r in range(1, grid_rows - 1):
		for c in range(1, grid_cols - 1):
			var idx := r * grid_cols + c
			var h_c := data.heights[idx]
			var h_avg := 0.25 * (
				data.heights[idx - 1]
				+ data.heights[idx + 1]
				+ data.heights[idx - grid_cols]
				+ data.heights[idx + grid_cols]
			)
			var concavity := h_avg - h_c
			var ao := clampf(0.88 - concavity * 0.55, 0.30, 1.0)
			if h_c <= CLIFF_BASE_Y + 0.6:
				ao *= 0.72
			var col_c := colors[idx]
			col_c.g = ao
			colors[idx] = col_c

	# Build ArrayMesh via SurfaceTool for smooth normals + tangents
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for i in range(total_verts):
		st.set_uv(uvs[i])
		st.set_color(colors[i])
		st.add_vertex(positions[i])

	for r in range(grid_rows - 1):
		var row_a := r * grid_cols
		var row_b := (r + 1) * grid_cols
		for c in range(grid_cols - 1):
			var i00 := row_a + c
			var i01 := i00 + 1
			var i10 := row_b + c
			var i11 := i10 + 1
			# Godot clockwise front-face winding for +Y normals (col increases +X, row increases -Z)
			st.add_index(i00)
			st.add_index(i10)
			st.add_index(i01)

			st.add_index(i01)
			st.add_index(i10)
			st.add_index(i11)

	st.generate_normals()
	st.generate_tangents()
	var mesh: ArrayMesh = st.commit()

	# Copy smooth mesh normals into HillTerrainData.normals
	if mesh.get_surface_count() > 0:
		var arrays := mesh.surface_get_arrays(0)
		var mesh_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		if mesh_normals.size() == total_verts:
			data.normals = mesh_normals
		else:
			_compute_fallback_normals(data)
	else:
		_compute_fallback_normals(data)

	var collision_shape: ConcavePolygonShape3D = mesh.create_trimesh_shape()
	if collision_shape != null:
		collision_shape.backface_collision = true

	return {
		"mesh": mesh,
		"collision_shape": collision_shape,
		"data": data,
	}


static func _compute_fallback_normals(data: RefCounted) -> void:
	var cols: int = data.grid_cols
	var rows: int = data.grid_rows
	var dx: float = (2.0 * float(data.x_half_extent)) / maxf(1.0, float(cols - 1))
	var dz: float = (float(data.z_max) - float(data.z_min)) / maxf(1.0, float(rows - 1))
	data.normals.resize(cols * rows)
	for r in range(rows):
		var r_prev := maxi(0, r - 1)
		var r_next := mini(rows - 1, r + 1)
		for c in range(cols):
			var c_prev := maxi(0, c - 1)
			var c_next := mini(cols - 1, c + 1)
			var h_l: float = float(data.heights[r * cols + c_prev])
			var h_r: float = float(data.heights[r * cols + c_next])
			var h_b: float = float(data.heights[r_prev * cols + c])
			var h_f: float = float(data.heights[r_next * cols + c])
			var dh_dx: float = (h_r - h_l) / (dx * float(maxi(1, c_next - c_prev)))
			var dh_dz: float = (h_b - h_f) / (dz * float(maxi(1, r_next - r_prev)))
			var n := Vector3(-dh_dx, 1.0, -dh_dz).normalized()
			data.normals[r * cols + c] = n if n.is_finite() else Vector3.UP


static func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t := clampf((x - edge0) / maxf(0.00001, edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _hash2(ix: int, iz: int, seed_val: int) -> float:
	var n := ix * 374761393 + iz * 668265263 + seed_val * 1442695041
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0x7fffffff) / 2147483647.0


static func _value_noise_2d(x: float, z: float, seed_val: int) -> float:
	var ix := int(floor(x))
	var iz := int(floor(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := _hash2(ix, iz, seed_val)
	var b := _hash2(ix + 1, iz, seed_val)
	var c := _hash2(ix, iz + 1, seed_val)
	var d := _hash2(ix + 1, iz + 1, seed_val)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _fbm_2d(x: float, z: float, seed_val: int) -> float:
	var total := 0.0
	var amp := 0.5
	var freq := 1.0
	var norm := 0.0
	for i in range(3):
		total += _value_noise_2d(x * freq, z * freq, seed_val + i * 97) * amp
		norm += amp
		amp *= 0.5
		freq *= 2.03
	return total / maxf(0.001, norm)


static func _ridged_2d(x: float, z: float, seed_val: int) -> float:
	var total := 0.0
	var amp := 0.5
	var freq := 1.0
	var norm := 0.0
	for i in range(3):
		var v := _value_noise_2d(x * freq, z * freq, seed_val + i * 131)
		var r := 1.0 - absf(v * 2.0 - 1.0)
		total += r * r * amp
		norm += amp
		amp *= 0.5
		freq *= 2.11
	return total / maxf(0.001, norm)
