extends RefCounted

## Synthesizes seamless, deterministic 256x256 procedural albedo and normal
## ImageTextures for the sculpted Egyptian desert hill terrain and binds them
## to hill_terrain.gdshader.
##
## No class_name by design (loaded via preload per AGENTS.md / SPEC.md).

const TERRAIN_SHADER := preload("res://scenes/level/terrain/hill_terrain.gdshader")
const TEX_SIZE: int = 256


static func create_terrain_material(seed_val: int = 1337) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = TERRAIN_SHADER

	var sandstone_pair := _generate_sandstone_maps(seed_val + 11)
	var cliff_pair := _generate_cliff_rock_maps(seed_val + 107)
	var sand_pair := _generate_sand_maps(seed_val + 293)

	mat.set_shader_parameter("sandstone_albedo", sandstone_pair["albedo"])
	mat.set_shader_parameter("sandstone_normal", sandstone_pair["normal"])
	mat.set_shader_parameter("cliff_rock_albedo", cliff_pair["albedo"])
	mat.set_shader_parameter("cliff_rock_normal", cliff_pair["normal"])
	mat.set_shader_parameter("sand_albedo", sand_pair["albedo"])
	mat.set_shader_parameter("sand_normal", sand_pair["normal"])

	mat.set_shader_parameter("triplanar_scale", 0.22)
	mat.set_shader_parameter("triplanar_sharpness", 4.0)
	mat.set_shader_parameter("normal_strength", 1.05)
	mat.set_shader_parameter("roughness_min", 0.72)
	mat.set_shader_parameter("roughness_max", 0.96)
	mat.set_shader_parameter("crevice_ao_strength", 0.55)
	mat.set_shader_parameter("summit_gilded_tint", Color(1.0, 0.84, 0.40, 1.0))
	mat.set_shader_parameter("summit_gilded_strength", 0.58)
	mat.set_shader_parameter("macro_variation_strength", 0.14)

	return mat


static func _hash2d(ix: int, iy: int, seed_val: int) -> float:
	var h: int = (ix * 374761393 + iy * 668265263 + seed_val * 1442695041) & 0x7FFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF
	h = h ^ (h >> 16)
	return float(h & 0xFFFF) / 65535.0


static func _periodic_noise(u: float, v: float, period: int, seed_val: int) -> float:
	var fx: float = u * float(period)
	var fy: float = v * float(period)
	var ix0: int = int(floor(fx)) % period
	var iy0: int = int(floor(fy)) % period
	if ix0 < 0:
		ix0 += period
	if iy0 < 0:
		iy0 += period
	var ix1: int = (ix0 + 1) % period
	var iy1: int = (iy0 + 1) % period

	var tx: float = fx - floor(fx)
	var ty: float = fy - floor(fy)
	var ux: float = tx * tx * (3.0 - 2.0 * tx)
	var uy: float = ty * ty * (3.0 - 2.0 * ty)

	var v00: float = _hash2d(ix0, iy0, seed_val)
	var v10: float = _hash2d(ix1, iy0, seed_val)
	var v01: float = _hash2d(ix0, iy1, seed_val)
	var v11: float = _hash2d(ix1, iy1, seed_val)

	var nx0: float = v00 + (v10 - v00) * ux
	var nx1: float = v01 + (v11 - v01) * ux
	return nx0 + (nx1 - nx0) * uy


static func _periodic_fbm(u: float, v: float, base_period: int, octaves: int, seed_val: int) -> float:
	var sum: float = 0.0
	var amp: float = 0.5
	var norm: float = 0.0
	var period: int = base_period
	for i in range(octaves):
		sum += _periodic_noise(u, v, period, seed_val + i * 71) * amp
		norm += amp
		amp *= 0.5
		period *= 2
	return sum / maxf(norm, 0.0001)


static func _periodic_worley_edge(u: float, v: float, period: int, seed_val: int) -> float:
	var fx: float = u * float(period)
	var fy: float = v * float(period)
	var cx: int = int(floor(fx))
	var cy: int = int(floor(fy))

	var d1: float = 99.0
	var d2: float = 99.0

	for dy in range(-1, 2):
		var cy_n: int = cy + dy
		var wy: int = cy_n % period
		if wy < 0:
			wy += period
		for dx in range(-1, 2):
			var cx_n: int = cx + dx
			var wx: int = cx_n % period
			if wx < 0:
				wx += period
			var jx: float = 0.15 + 0.70 * _hash2d(wx, wy, seed_val)
			var jy: float = 0.15 + 0.70 * _hash2d(wx, wy, seed_val + 997)
			var px: float = float(cx_n) + jx - fx
			var py: float = float(cy_n) + jy - fy
			var dist: float = sqrt(px * px + py * py)
			if dist < d1:
				d2 = d1
				d1 = dist
			elif dist < d2:
				d2 = dist

	return clampf((d2 - d1) * 1.85, 0.0, 1.0)


static func _build_normal_texture(heights: PackedFloat32Array, size: int, strength: float) -> ImageTexture:
	var bytes := PackedByteArray()
	bytes.resize(size * size * 3)
	var idx: int = 0

	for y in range(size):
		var ym: int = (y - 1 + size) % size
		var yp: int = (y + 1) % size
		var row_m: int = ym * size
		var row_0: int = y * size
		var row_p: int = yp * size

		for x in range(size):
			var xm: int = (x - 1 + size) % size
			var xp: int = (x + 1) % size

			var tl: float = heights[row_m + xm]
			var t: float = heights[row_m + x]
			var tr: float = heights[row_m + xp]
			var l: float = heights[row_0 + xm]
			var r: float = heights[row_0 + xp]
			var bl: float = heights[row_p + xm]
			var b: float = heights[row_p + x]
			var br: float = heights[row_p + xp]

			# Sobel 3x3 gradient (wrap-safe).
			var gx: float = (tr + 2.0 * r + br) - (tl + 2.0 * l + bl)
			var gy: float = (bl + 2.0 * b + br) - (tl + 2.0 * t + tr)

			var nx: float = -gx * strength
			var ny: float = -gy * strength
			var nz: float = 1.0
			var inv_len: float = 1.0 / sqrt(nx * nx + ny * ny + nz * nz)
			nx *= inv_len
			ny *= inv_len
			nz *= inv_len

			bytes[idx] = clampi(int((nx * 0.5 + 0.5) * 255.0 + 0.5), 0, 255)
			bytes[idx + 1] = clampi(int((ny * 0.5 + 0.5) * 255.0 + 0.5), 0, 255)
			bytes[idx + 2] = clampi(int((nz * 0.5 + 0.5) * 255.0 + 0.5), 0, 255)
			idx += 3

	var img := Image.create_from_data(size, size, false, Image.FORMAT_RGB8, bytes)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _build_albedo_texture(bytes: PackedByteArray, size: int) -> ImageTexture:
	var img := Image.create_from_data(size, size, false, Image.FORMAT_RGB8, bytes)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _generate_sandstone_maps(seed_val: int) -> Dictionary:
	var size: int = TEX_SIZE
	var inv_size: float = 1.0 / float(size)
	var heights := PackedFloat32Array()
	heights.resize(size * size)
	var albedo_bytes := PackedByteArray()
	albedo_bytes.resize(size * size * 3)

	var p_idx: int = 0
	var b_idx: int = 0

	for y in range(size):
		var v: float = float(y) * inv_size
		for x in range(size):
			var u: float = float(x) * inv_size

			var warp: float = _periodic_fbm(u, v, 4, 3, seed_val)
			var grain: float = _periodic_fbm(u, v, 16, 3, seed_val + 313)
			var fine: float = _periodic_noise(u, v, 64, seed_val + 701)

			# Sedimentary sandstone strata (integer periods for exact edge wrap).
			var strata_phase: float = v * TAU * 5.0 + (warp - 0.5) * 2.4
			var strata: float = 0.5 + 0.5 * sin(strata_phase)
			strata = pow(strata, 0.75)

			# Carved ashlar stone block courses (4 rows, 2 staggered blocks per row).
			var rows: float = 4.0
			var cols: float = 2.0
			var row_f: float = (v + (warp - 0.5) * 0.012) * rows
			var row_i: int = int(floor(row_f)) % 4
			if row_i < 0:
				row_i += 4
			var row_frac: float = row_f - floor(row_f)
			var stagger: float = 0.5 if (row_i % 2 == 1) else 0.0
			var col_f: float = (u + (warp - 0.5) * 0.012) * cols + stagger
			var col_frac: float = col_f - floor(col_f)

			var edge_v: float = minf(row_frac, 1.0 - row_frac) * 2.0
			var edge_h: float = minf(col_frac, 1.0 - col_frac) * 2.0
			var seam_dist: float = minf(edge_v * 1.15, edge_h * 1.85)
			var block_bevel: float = clampf((seam_dist - 0.03) / 0.14, 0.0, 1.0)
			var mortar_mask: float = 1.0 - block_bevel

			# Per-block warm tonal variation.
			var col_i: int = int(floor(col_f)) % 2
			if col_i < 0:
				col_i += 2
			var block_tone: float = _hash2d(col_i, row_i, seed_val + 409)

			var h: float = 0.34 * strata + 0.28 * grain + 0.10 * fine + 0.28 * block_bevel
			h = clampf(h - mortar_mask * 0.18, 0.0, 1.0)
			heights[p_idx] = h
			p_idx += 1

			# Warm Egyptian ochre/sandstone palette.
			var r_col: float = lerpf(0.66, 0.87, 0.45 * strata + 0.35 * grain + 0.20 * block_tone)
			var g_col: float = lerpf(0.51, 0.72, 0.45 * strata + 0.35 * grain + 0.20 * block_tone)
			var b_col: float = lerpf(0.30, 0.47, 0.42 * strata + 0.38 * grain + 0.20 * block_tone)

			# Quartz mineral flecks and mortar groove darkening.
			var fleck: float = maxf(0.0, fine - 0.78) * 0.32
			var darken: float = 1.0 - mortar_mask * 0.34
			r_col = clampf((r_col + fleck) * darken, 0.0, 1.0)
			g_col = clampf((g_col + fleck * 0.9) * darken, 0.0, 1.0)
			b_col = clampf((b_col + fleck * 0.7) * darken, 0.0, 1.0)

			albedo_bytes[b_idx] = int(r_col * 255.0 + 0.5)
			albedo_bytes[b_idx + 1] = int(g_col * 255.0 + 0.5)
			albedo_bytes[b_idx + 2] = int(b_col * 255.0 + 0.5)
			b_idx += 3

	return {
		"albedo": _build_albedo_texture(albedo_bytes, size),
		"normal": _build_normal_texture(heights, size, 2.6),
	}


static func _generate_cliff_rock_maps(seed_val: int) -> Dictionary:
	var size: int = TEX_SIZE
	var inv_size: float = 1.0 / float(size)
	var heights := PackedFloat32Array()
	heights.resize(size * size)
	var albedo_bytes := PackedByteArray()
	albedo_bytes.resize(size * size * 3)

	var p_idx: int = 0
	var b_idx: int = 0

	for y in range(size):
		var v: float = float(y) * inv_size
		for x in range(size):
			var u: float = float(x) * inv_size

			var fbm_low: float = _periodic_fbm(u, v, 4, 4, seed_val)
			var fbm_detail: float = _periodic_fbm(u, v, 16, 3, seed_val + 211)
			var ridge: float = 1.0 - absf(2.0 * fbm_low - 1.0)
			ridge = ridge * ridge

			# Angular desert cliff fractures via periodic Worley edge distance.
			var warp_u: float = u + (fbm_low - 0.5) * 0.08
			var warp_v: float = v + (fbm_detail - 0.5) * 0.08
			var crack_macro: float = _periodic_worley_edge(warp_u, warp_v, 5, seed_val + 503)
			var crack_micro: float = _periodic_worley_edge(warp_u, warp_v, 10, seed_val + 811)
			var cracks: float = clampf(crack_macro * 0.68 + crack_micro * 0.32, 0.0, 1.0)

			# Tilted rock strata seams.
			var strata: float = 0.5 + 0.5 * sin((v * 7.0 + u * 2.0) * TAU + fbm_low * 3.8)

			var h: float = 0.38 * cracks + 0.30 * ridge + 0.18 * strata + 0.14 * fbm_detail
			h = clampf(h, 0.0, 1.0)
			heights[p_idx] = h
			p_idx += 1

			# Craggy dark limestone/basalt palette with warm dusty highlights.
			var crack_darken: float = lerpf(0.55, 1.0, smoothstep(0.06, 0.42, cracks))
			var tone: float = clampf(0.45 * ridge + 0.35 * fbm_detail + 0.20 * strata, 0.0, 1.0)
			var r_col: float = lerpf(0.32, 0.55, tone) * crack_darken
			var g_col: float = lerpf(0.26, 0.45, tone) * crack_darken
			var b_col: float = lerpf(0.20, 0.34, tone) * crack_darken

			albedo_bytes[b_idx] = clampi(int(r_col * 255.0 + 0.5), 0, 255)
			albedo_bytes[b_idx + 1] = clampi(int(g_col * 255.0 + 0.5), 0, 255)
			albedo_bytes[b_idx + 2] = clampi(int(b_col * 255.0 + 0.5), 0, 255)
			b_idx += 3

	return {
		"albedo": _build_albedo_texture(albedo_bytes, size),
		"normal": _build_normal_texture(heights, size, 3.4),
	}


static func _generate_sand_maps(seed_val: int) -> Dictionary:
	var size: int = TEX_SIZE
	var inv_size: float = 1.0 / float(size)
	var heights := PackedFloat32Array()
	heights.resize(size * size)
	var albedo_bytes := PackedByteArray()
	albedo_bytes.resize(size * size * 3)

	var p_idx: int = 0
	var b_idx: int = 0

	for y in range(size):
		var v: float = float(y) * inv_size
		for x in range(size):
			var u: float = float(x) * inv_size

			var drift: float = _periodic_fbm(u, v, 3, 3, seed_val)
			var spark_grain: float = _periodic_noise(u, v, 64, seed_val + 613)
			var fine_grain: float = _periodic_noise(u, v, 32, seed_val + 337)

			# Wind-rippled Sahara dunes (integer wave counts in both u & v for seamlessness).
			var ripple_phase: float = (u * 3.0 + v * 11.0) * TAU + (drift - 0.5) * 3.2
			var ripple: float = 0.5 + 0.5 * sin(ripple_phase)
			ripple = pow(ripple, 1.35)

			var sub_phase: float = (u * 6.0 + v * 21.0) * TAU + (drift - 0.5) * 2.1
			var sub_ripple: float = 0.5 + 0.5 * sin(sub_phase)

			var h: float = 0.62 * ripple + 0.18 * sub_ripple + 0.12 * drift + 0.08 * fine_grain
			h = clampf(h, 0.0, 1.0)
			heights[p_idx] = h
			p_idx += 1

			var sparkle: float = maxf(0.0, spark_grain - 0.82) * 0.25
			var r_col: float = clampf(lerpf(0.76, 0.91, h) + sparkle, 0.0, 1.0)
			var g_col: float = clampf(lerpf(0.61, 0.77, h) + sparkle * 0.9, 0.0, 1.0)
			var b_col: float = clampf(lerpf(0.38, 0.52, h) + sparkle * 0.7, 0.0, 1.0)

			albedo_bytes[b_idx] = int(r_col * 255.0 + 0.5)
			albedo_bytes[b_idx + 1] = int(g_col * 255.0 + 0.5)
			albedo_bytes[b_idx + 2] = int(b_col * 255.0 + 0.5)
			b_idx += 3

	return {
		"albedo": _build_albedo_texture(albedo_bytes, size),
		"normal": _build_normal_texture(heights, size, 1.9),
	}
