extends RefCounted

## 3D Sculpted World Engine — Procedural Terrain & Geology Builder (Godot 4.6.1).
## Builds full 3D mountain terrain segments along arbitrary 3D curved/switchback paths,
## sheer vertical cliff faces with flush terraces, sculpted mesa/terrace plateaus,
## and 360-degree distant mountain rings — all with smooth normals, vertex colors,
## world-space UVs, triplanar PBR terrain shader, and exact Jolt StaticBody3D colliders.

const LEVEL_TERRAIN_DETAIL_SHADER := preload("res://scenes/levels/level_terrain_detail.gdshader")
const TERRAIN_PBR_TEXTURES := preload("res://scenes/levels/terrain_pbr_textures.gd")


## Creates a configured ShaderMaterial using level_terrain_detail.gdshader.
static func make_terrain_shader_material(cfg: Dictionary = {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = LEVEL_TERRAIN_DETAIL_SHADER
	var pattern_mode := int(cfg.get("terrain_pattern", 0))
	mat.set_shader_parameter("pattern_mode", pattern_mode)
	mat.set_shader_parameter("base_roughness", float(cfg.get("roughness", 0.84)))
	mat.set_shader_parameter("base_metallic", float(cfg.get("metallic", 0.05)))
	mat.set_shader_parameter("detail_scale", float(cfg.get("terrain_detail_scale", 0.55)))
	mat.set_shader_parameter("bump_strength", float(cfg.get("terrain_bump", 0.90)))
	mat.set_shader_parameter("accent_tint", cfg.get("terrain_accent", cfg.get("accent_color", Color(0.86, 0.83, 0.78))))
	mat.set_shader_parameter("crack_emission_color", cfg.get("crack_emission_color", Color.BLACK))
	mat.set_shader_parameter("crack_emission_strength", float(cfg.get("crack_emission_strength", 0.0)))
	if cfg.has("cliff_color"):
		mat.set_shader_parameter("cliff_rock_tint", cfg["cliff_color"])
	if cfg.has("cliff_triplanar_strength"):
		mat.set_shader_parameter("cliff_triplanar_strength", float(cfg["cliff_triplanar_strength"]))
	if cfg.has("macro_variation_strength"):
		mat.set_shader_parameter("macro_variation_strength", float(cfg["macro_variation_strength"]))

	var pbr_pack: Dictionary = TERRAIN_PBR_TEXTURES.get_pbr_pack(pattern_mode)
	if not pbr_pack.is_empty():
		mat.set_shader_parameter("use_pbr_maps", true)
		mat.set_shader_parameter("trail_albedo_tex", pbr_pack["trail_albedo"])
		mat.set_shader_parameter("trail_normal_tex", pbr_pack["trail_normal"])
		mat.set_shader_parameter("trail_rough_tex", pbr_pack["trail_rough"])
		mat.set_shader_parameter("slope_albedo_tex", pbr_pack["slope_albedo"])
		mat.set_shader_parameter("slope_normal_tex", pbr_pack["slope_normal"])
		mat.set_shader_parameter("slope_rough_tex", pbr_pack["slope_rough"])
		mat.set_shader_parameter("cliff_albedo_tex", pbr_pack["cliff_albedo"])
		mat.set_shader_parameter("cliff_normal_tex", pbr_pack["cliff_normal"])
		mat.set_shader_parameter("cliff_rough_tex", pbr_pack["cliff_rough"])
		if cfg.has("pbr_uv_scale"):
			mat.set_shader_parameter("pbr_uv_scale", float(cfg["pbr_uv_scale"]))
		if cfg.has("pbr_normal_depth"):
			mat.set_shader_parameter("pbr_normal_depth", float(cfg["pbr_normal_depth"]))
	return mat


## Lightweight O(1) heightfield query handle returned by build_full_mountain_terrain().
## Evaluates exact triangle-interpolated mountain surface Y, surface normal, and
## horizontal path distance in microseconds so hundreds of buildings, trees, rocks,
## animals, and enemies snap to the exact mountain surface with ZERO floating.
class FullMountainData extends RefCounted:
	var bounds_min: Vector2 = Vector2(-130.0, -450.0)
	var bounds_max: Vector2 = Vector2(130.0, 70.0)
	var grid_x: int = 128
	var grid_z: int = 220
	var dx: float = 1.0
	var dz: float = 1.0
	var inv_dx: float = 1.0
	var inv_dz: float = 1.0
	var heights: PackedFloat32Array = PackedFloat32Array()
	var path_dists: PackedFloat32Array = PackedFloat32Array()
	var path_masks: PackedFloat32Array = PackedFloat32Array()
	var xs: PackedFloat32Array = PackedFloat32Array()
	var zs: PackedFloat32Array = PackedFloat32Array()
	var mesh_instance: MeshInstance3D = null
	var body: StaticBody3D = null
	var mesh: ArrayMesh = null
	var samples: Array[Dictionary] = []
	var path_chains: Array = []
	var plateaus: Array = []
	var plat_x: PackedFloat32Array = PackedFloat32Array()
	var plat_y: PackedFloat32Array = PackedFloat32Array()
	var plat_z: PackedFloat32Array = PackedFloat32Array()
	var plat_rx: PackedFloat32Array = PackedFloat32Array()
	var plat_rz: PackedFloat32Array = PackedFloat32Array()
	var seg_ax: PackedFloat32Array = PackedFloat32Array()
	var seg_az: PackedFloat32Array = PackedFloat32Array()
	var seg_bx: PackedFloat32Array = PackedFloat32Array()
	var seg_bz: PackedFloat32Array = PackedFloat32Array()
	var seg_hw: PackedFloat32Array = PackedFloat32Array()
	var chasm_x: PackedFloat32Array = PackedFloat32Array()
	var chasm_y: PackedFloat32Array = PackedFloat32Array()
	var chasm_z: PackedFloat32Array = PackedFloat32Array()
	var chasm_rx: PackedFloat32Array = PackedFloat32Array()
	var chasm_rz: PackedFloat32Array = PackedFloat32Array()
	var chasm_depth: PackedFloat32Array = PackedFloat32Array()

	## O(log N) cell lookup for non-uniform corridor-focused axis coordinates.
	static func _find_cell(coords: PackedFloat32Array, val: float) -> int:
		var hi := coords.size() - 2
		if val <= coords[0]:
			return 0
		if val >= coords[hi]:
			return hi
		var lo := 0
		while lo < hi:
			var mid := (lo + hi + 1) >> 1
			if coords[mid] <= val:
				lo = mid
			else:
				hi = mid - 1
		return lo

	## Exact O(log N) triangle-barycentric Y matching the smoothed rendered & Jolt collision mesh!
	func eval_y(x: float, z: float) -> float:
		if heights.is_empty() or grid_x < 2 or grid_z < 2:
			return 0.0
		var ix := 0
		var iz := 0
		var fx := 0.0
		var fz := 0.0
		if xs.size() == grid_x and zs.size() == grid_z:
			ix = _find_cell(xs, x)
			iz = _find_cell(zs, z)
			fx = clampf((x - xs[ix]) / maxf(0.0001, xs[ix + 1] - xs[ix]), 0.0, 1.0)
			fz = clampf((z - zs[iz]) / maxf(0.0001, zs[iz + 1] - zs[iz]), 0.0, 1.0)
		else:
			var gx := clampf((x - bounds_min.x) * inv_dx, 0.0, float(grid_x - 1) - 0.0001)
			var gz := clampf((z - bounds_min.y) * inv_dz, 0.0, float(grid_z - 1) - 0.0001)
			ix = int(floor(gx))
			iz = int(floor(gz))
			fx = gx - float(ix)
			fz = gz - float(iz)
		var row0 := iz * grid_x
		var row1 := (iz + 1) * grid_x
		var h00 := heights[row0 + ix]
		var h10 := heights[row0 + ix + 1]
		var h01 := heights[row1 + ix]
		var h11 := heights[row1 + ix + 1]
		# Matches the exact (i00, i10, i01) + (i10, i11, i01) diagonal split of the mesh!
		if fx + fz <= 1.0:
			return h00 + (h10 - h00) * fx + (h01 - h00) * fz
		return h11 + (h01 - h11) * (1.0 - fx) + (h10 - h11) * (1.0 - fz)

	## O(log N) bilinear horizontal distance (meters) from the nearest walkable trail/plateau.
	func path_distance_xz(x: float, z: float) -> float:
		if path_dists.is_empty() or grid_x < 2 or grid_z < 2:
			return 999.0
		var ix := 0
		var iz := 0
		var fx := 0.0
		var fz := 0.0
		if xs.size() == grid_x and zs.size() == grid_z:
			ix = _find_cell(xs, x)
			iz = _find_cell(zs, z)
			fx = clampf((x - xs[ix]) / maxf(0.0001, xs[ix + 1] - xs[ix]), 0.0, 1.0)
			fz = clampf((z - zs[iz]) / maxf(0.0001, zs[iz + 1] - zs[iz]), 0.0, 1.0)
		else:
			var gx := clampf((x - bounds_min.x) * inv_dx, 0.0, float(grid_x - 1) - 0.0001)
			var gz := clampf((z - bounds_min.y) * inv_dz, 0.0, float(grid_z - 1) - 0.0001)
			ix = int(floor(gx))
			iz = int(floor(gz))
			fx = gx - float(ix)
			fz = gz - float(iz)
		var row0 := iz * grid_x
		var row1 := (iz + 1) * grid_x
		var d0 := lerpf(path_dists[row0 + ix], path_dists[row0 + ix + 1], fx)
		var d1 := lerpf(path_dists[row1 + ix], path_dists[row1 + ix + 1], fx)
		return lerpf(d0, d1, fz)

	## O(log N) bilinear path mask (1.0 on flat walkable trail/plateau, 0.0 on mountain flank).
	func eval_path_mask(x: float, z: float) -> float:
		if path_masks.is_empty() or grid_x < 2 or grid_z < 2:
			return 0.0
		var ix := 0
		var iz := 0
		var fx := 0.0
		var fz := 0.0
		if xs.size() == grid_x and zs.size() == grid_z:
			ix = _find_cell(xs, x)
			iz = _find_cell(zs, z)
			fx = clampf((x - xs[ix]) / maxf(0.0001, xs[ix + 1] - xs[ix]), 0.0, 1.0)
			fz = clampf((z - zs[iz]) / maxf(0.0001, zs[iz + 1] - zs[iz]), 0.0, 1.0)
		else:
			var gx := clampf((x - bounds_min.x) * inv_dx, 0.0, float(grid_x - 1) - 0.0001)
			var gz := clampf((z - bounds_min.y) * inv_dz, 0.0, float(grid_z - 1) - 0.0001)
			ix = int(floor(gx))
			iz = int(floor(gz))
			fx = gx - float(ix)
			fz = gz - float(iz)
		var row0 := iz * grid_x
		var row1 := (iz + 1) * grid_x
		var m0 := lerpf(path_masks[row0 + ix], path_masks[row0 + ix + 1], fx)
		var m1 := lerpf(path_masks[row1 + ix], path_masks[row1 + ix + 1], fx)
		return lerpf(m0, m1, fz)

	## O(1) smooth surface normal at world (x, z).
	func eval_normal(x: float, z: float) -> Vector3:
		var eps_x := maxf(0.5, dx * 0.5)
		var eps_z := maxf(0.5, dz * 0.5)
		var h_l := eval_y(x - eps_x, z)
		var h_r := eval_y(x + eps_x, z)
		var h_u := eval_y(x, z - eps_z)
		var h_d := eval_y(x, z + eps_z)
		return Vector3((h_l - h_r) / (2.0 * eps_x), 1.0, (h_u - h_d) / (2.0 * eps_z)).normalized()

	func get_samples() -> Array[Dictionary]:
		return samples

	## Returns true whenever world (x, z) lies inside any carved chasm ellipse expanded by `margin`.
	func is_inside_chasm(x: float, z: float, margin: float = 4.5) -> bool:
		var count := chasm_x.size()
		for i in range(count):
			var rx := maxf(0.1, chasm_rx[i] + margin)
			var rz := maxf(0.1, chasm_rz[i] + margin)
			var dx_n := (x - chasm_x[i]) / rx
			if absf(dx_n) > 1.0:
				continue
			var dz_n := (z - chasm_z[i]) / rz
			if absf(dz_n) > 1.0:
				continue
			if dx_n * dx_n + dz_n * dz_n <= 1.0:
				return true
		return false

	## Returns true whenever world (x, z) lies inside any plateau ellipse expanded by `margin`.
	func is_inside_plateau(x: float, z: float, margin: float = 0.0) -> bool:
		var count := plat_x.size()
		for i in range(count):
			var rx := maxf(0.5, plat_rx[i] + margin)
			var rz := maxf(0.5, plat_rz[i] + margin)
			var dx_n := (x - plat_x[i]) / rx
			if absf(dx_n) > 1.0:
				continue
			var dz_n := (z - plat_z[i]) / rz
			if absf(dz_n) > 1.0:
				continue
			if dx_n * dx_n + dz_n * dz_n <= 1.0:
				return true
		return false

	## Exact boundary check matching the glowing boundary light-beams to the centimeter!
	## Returns true if (x, z) lies inside StartPad, any plateau, or any path_chain corridor (+ margin).
	func is_point_inside_bounds(x: float, z: float, margin: float = 0.0) -> bool:
		# 1. StartPad circular safe footprint.
		var start_r := 12.5 + margin
		if x * x + z * z <= start_r * start_r:
			return true
		# 2. Any plateau (checkpoints, summit, terraces, secret balconies).
		if is_inside_plateau(x, z, margin):
			return true
		# 3. Exact Catmull-Rom path_chain segments (matching build_path_boundary_beams).
		var n_segs := seg_ax.size()
		if n_segs > 0:
			for i in range(n_segs):
				var lim := seg_hw[i] + margin
				var ax := seg_ax[i]
				var bx := seg_bx[i]
				if x < minf(ax, bx) - lim or x > maxf(ax, bx) + lim:
					continue
				var az := seg_az[i]
				var bz := seg_bz[i]
				if z < minf(az, bz) - lim or z > maxf(az, bz) + lim:
					continue
				var abx := bx - ax
				var abz := bz - az
				var ab2 := abx * abx + abz * abz
				var t_seg := 0.0
				if ab2 > 0.0001:
					t_seg = clampf(((x - ax) * abx + (z - az) * abz) / ab2, 0.0, 1.0)
				var ddx := x - (ax + abx * t_seg)
				var ddz := z - (az + abz * t_seg)
				if ddx * ddx + ddz * ddz <= lim * lim:
					return true
			return false
		# 4. Fallback: walk raw path_chains if seg_* arrays were not populated.
		for raw_chain in path_chains:
			if not (raw_chain is Dictionary):
				continue
			var chain: Dictionary = raw_chain
			var chain_w := maxf(3.0, float(chain.get("width", 11.0)))
			var raw_wps: Variant = chain.get("waypoints", [])
			if not (raw_wps is Array):
				continue
			var wp_list: Array = raw_wps
			var prev_pos := Vector3.ZERO
			var prev_hw := chain_w * 0.5
			var has_prev := false
			for item in wp_list:
				var cur_pos := Vector3.ZERO
				var cur_hw := chain_w * 0.5
				if item is Vector3:
					cur_pos = item as Vector3
				elif item is Dictionary:
					var d: Dictionary = item
					cur_pos = d.get("pos", Vector3.ZERO) as Vector3
					cur_hw = maxf(1.5, float(d.get("width", chain_w)) * 0.5)
				else:
					continue
				if has_prev:
					var lim := (prev_hw + cur_hw) * 0.5 + margin
					var abx := cur_pos.x - prev_pos.x
					var abz := cur_pos.z - prev_pos.z
					var ab2 := abx * abx + abz * abz
					var t_seg := 0.0
					if ab2 > 0.0001:
						t_seg = clampf(((x - prev_pos.x) * abx + (z - prev_pos.z) * abz) / ab2, 0.0, 1.0)
					var ddx := x - (prev_pos.x + abx * t_seg)
					var ddz := z - (prev_pos.z + abz * t_seg)
					if ddx * ddx + ddz * ddz <= lim * lim:
						return true
				prev_pos = cur_pos
				prev_hw = cur_hw
				has_prev = true
		return false


## Builds a monotonically increasing 1D coordinate array from b_min to b_max with
## fine uniform spacing (~focus_step) across the playable corridor [focus_min, focus_max]
## and smoothly stretching coarser spacing on the outer flanks / unseen back face.
static func _build_focused_axis(
	b_min: float,
	b_max: float,
	focus_min: float,
	focus_max: float,
	focus_step: float,
	max_outer_step: float = 15.0
) -> PackedFloat32Array:
	var f_min := clampf(focus_min, b_min, b_max)
	var f_max := clampf(focus_max, f_min, b_max)
	var step := maxf(0.5, focus_step)

	var left_span := maxf(0.0, f_min - b_min)
	var mid_span := maxf(0.0, f_max - f_min)
	var right_span := maxf(0.0, b_max - f_max)

	var outer_avg_step := maxf(step * 1.5, (step + max_outer_step) * 0.5)
	var n_left := 0 if left_span < 0.01 else maxi(2, int(ceil(left_span / outer_avg_step)))
	var n_mid := 0 if mid_span < 0.01 else maxi(2, int(ceil(mid_span / step)))
	var n_right := 0 if right_span < 0.01 else maxi(2, int(ceil(right_span / outer_avg_step)))

	var total := n_left + n_mid + n_right + 1
	var coords := PackedFloat32Array()
	coords.resize(total)
	var ptr := 0

	if n_left > 0:
		var avg_l := left_span / float(n_left)
		var slope_ratio_l := clampf(step / maxf(0.01, avg_l), 0.25, 1.0)
		var blend_l := clampf(1.0 - slope_ratio_l, 0.0, 0.72)
		for i in range(n_left):
			var u := float(n_left - i) / float(n_left)
			var s := (1.0 - blend_l) * u + blend_l * u * u
			coords[ptr] = f_min - left_span * s
			ptr += 1
		coords[0] = b_min

	if n_mid > 0:
		for i in range(n_mid):
			var u := float(i) / float(n_mid)
			coords[ptr] = lerpf(f_min, f_max, u)
			ptr += 1

	if n_right > 0:
		var avg_r := right_span / float(n_right)
		var slope_ratio_r := clampf(step / maxf(0.01, avg_r), 0.25, 1.0)
		var blend_r := clampf(1.0 - slope_ratio_r, 0.0, 0.72)
		for i in range(n_right):
			var u := float(i) / float(n_right)
			var s := (1.0 - blend_r) * u + blend_r * u * u
			coords[ptr] = f_max + right_span * s
			ptr += 1

	coords[total - 1] = b_max
	return coords


## 0. Builds a TRUE Continuous Entire-Mountain 3D Heightfield (260m x 520m+ solid massif)
## descending all the way into the low mist sea on all sides — NEVER a thin ribbon!
##
## path_chains: Array of Dictionaries:
##   [{waypoints: Array[Vector3] (or Array[Dictionary]), width: float}]
## plateaus: Array of Dictionaries:
##   [{pos: Vector3, rx: float, rz: float, cliff_transition?: float}]
## chasms: Array of Dictionaries:
##   [{center: Vector3, rx: float, rz: float, depth: float}]
## cfg: bounds_min, bounds_max, grid_x (128), grid_z (220), mist_base_y (-34.0),
##   seed (101), ridge_amp (22.0), path_blend_width (16.0), path_color, shoulder_color,
##   slope_color, cliff_color, accent_color, material, physics_material, etc.
static func build_full_mountain_terrain(
	parent: Node3D,
	path_chains: Array,
	plateaus: Array = [],
	chasms: Array = [],
	cfg: Dictionary = {}
) -> FullMountainData:
	var data := FullMountainData.new()
	if parent == null:
		return data

	var mesh_name := str(cfg.get("name", "FullMountainTerrain"))
	var grid_x := clampi(int(cfg.get("grid_x", 128)), 24, 256)
	var grid_z := clampi(int(cfg.get("grid_z", 220)), 24, 360)
	var mist_base_y := float(cfg.get("mist_base_y", -34.0))
	var seed_val := int(cfg.get("seed", 101))
	var ridge_amp := float(cfg.get("ridge_amp", 22.0))
	var path_blend_w := clampf(float(cfg.get("path_blend_width", 16.0)), 6.0, 36.0)
	var shoulder_w := clampf(float(cfg.get("shoulder_width", 1.6)), 0.5, 4.0)
	var trail_crown := float(cfg.get("trail_crown", 0.04))
	var default_path_w := float(cfg.get("default_width", 11.0))

	var path_col: Color = cfg.get("path_color", Color(0.56, 0.52, 0.46))
	var shoulder_col: Color = cfg.get("shoulder_color", path_col.darkened(0.16))
	var slope_col: Color = cfg.get("slope_color", Color(0.32, 0.48, 0.28))
	var cliff_col: Color = cfg.get("cliff_color", Color(0.36, 0.34, 0.32))
	var accent_col: Color = cfg.get("accent_color", slope_col.lightened(0.24))

	# 1. Subdivide path_chains into smooth Catmull-Rom polyline segments + centerline samples.
	var seg_ax := PackedFloat32Array()
	var seg_ay := PackedFloat32Array()
	var seg_az := PackedFloat32Array()
	var seg_bx := PackedFloat32Array()
	var seg_by := PackedFloat32Array()
	var seg_bz := PackedFloat32Array()
	var seg_hw := PackedFloat32Array()
	var seg_cx := PackedFloat32Array()
	var seg_rx := PackedFloat32Array()
	var all_samples: Array[Dictionary] = []

	var min_px := INF
	var max_px := -INF
	var min_pz := INF
	var max_pz := -INF
	var max_py := 0.0
	var max_hw := 6.0
	var spine_pts: Array[Vector3] = []

	for raw_chain in path_chains:
		if not (raw_chain is Dictionary):
			continue
		var chain: Dictionary = raw_chain
		var chain_w := maxf(3.0, float(chain.get("width", default_path_w)))
		var raw_wps: Variant = chain.get("waypoints", [])
		if not (raw_wps is Array):
			continue
		var wp_list: Array = raw_wps
		var pts: Array[Vector3] = []
		var wts: Array[float] = []
		for item in wp_list:
			if item is Vector3:
				pts.append(item as Vector3)
				wts.append(chain_w)
			elif item is Dictionary:
				var d: Dictionary = item
				pts.append(d.get("pos", Vector3.ZERO) as Vector3)
				wts.append(maxf(3.0, float(d.get("width", chain_w))))
		var n_pts := pts.size()
		if n_pts < 2:
			continue

		var chain_pts: Array[Vector3] = []
		var chain_hws: Array[float] = []
		var arc_len := 0.0
		for i in range(n_pts - 1):
			var i0 := maxi(0, i - 1)
			var i1 := i
			var i2 := i + 1
			var i3 := mini(n_pts - 1, i + 2)
			var d_seg := pts[i1].distance_to(pts[i2])
			var sub := clampi(int(ceil(d_seg / 3.8)), 2, 32)
			var k_start := 0 if i == 0 else 1
			for k in range(k_start, sub + 1):
				var u := float(k) / float(sub)
				var p := _catmull_rom_vec3(pts[i0], pts[i1], pts[i2], pts[i3], u)
				var hw := maxf(1.5, lerpf(wts[i1], wts[i2], u) * 0.5)
				if not chain_pts.is_empty():
					arc_len += chain_pts[chain_pts.size() - 1].distance_to(p)
				chain_pts.append(p)
				chain_hws.append(hw)
				spine_pts.append(p)
				min_px = minf(min_px, p.x)
				max_px = maxf(max_px, p.x)
				min_pz = minf(min_pz, p.z)
				max_pz = maxf(max_pz, p.z)
				max_py = maxf(max_py, p.y)
				max_hw = maxf(max_hw, hw)

		var n_c := chain_pts.size()
		var prev_fwd := Vector3.FORWARD
		for r in range(n_c):
			var p := chain_pts[r]
			var r0 := maxi(0, r - 1)
			var r1 := mini(n_c - 1, r + 1)
			var tang := chain_pts[r1] - chain_pts[r0]
			var fwd_3d := tang.normalized() if tang.length_squared() > 0.0001 else prev_fwd
			var fwd_xz := Vector3(tang.x, 0.0, tang.z)
			if fwd_xz.length_squared() > 0.0001:
				fwd_xz = fwd_xz.normalized()
			else:
				fwd_xz = prev_fwd
			prev_fwd = fwd_xz
			var right := fwd_xz.cross(Vector3.UP).normalized()
			if right.length_squared() < 0.01:
				right = Vector3.RIGHT
			var up_n := right.cross(fwd_3d).normalized()
			if up_n.y < 0.0:
				up_n = -up_n
			all_samples.append({
				"pos": p,
				"width": chain_hws[r] * 2.0,
				"half_width": chain_hws[r],
				"forward": fwd_3d,
				"forward_xz": fwd_xz,
				"right": right,
				"normal": up_n,
			})
			if r < n_c - 1:
				var pb := chain_pts[r + 1]
				var hw_mid := (chain_hws[r] + chain_hws[r + 1]) * 0.5
				seg_ax.append(p.x)
				seg_ay.append(p.y)
				seg_az.append(p.z)
				seg_bx.append(pb.x)
				seg_by.append(pb.y)
				seg_bz.append(pb.z)
				seg_hw.append(hw_mid)
				seg_cx.append((p.x + pb.x) * 0.5)
				seg_rx.append(absf(pb.x - p.x) * 0.5 + hw_mid + path_blend_w + shoulder_w + 4.0)

	# 2. Normalize plateaus & chasms into flat arrays for fast inner-loop access.
	var plat_x := PackedFloat32Array()
	var plat_y := PackedFloat32Array()
	var plat_z := PackedFloat32Array()
	var plat_rx := PackedFloat32Array()
	var plat_rz := PackedFloat32Array()
	var plat_trans := PackedFloat32Array()
	var has_start_plaza := false
	for raw_p in plateaus:
		if not (raw_p is Dictionary):
			continue
		var pd: Dictionary = raw_p
		var p_pos: Vector3 = pd.get("pos", pd.get("center", Vector3.ZERO)) as Vector3
		var prx := maxf(2.0, float(pd.get("rx", pd.get("radius_x", 9.0))))
		var prz := maxf(2.0, float(pd.get("rz", pd.get("radius_z", 8.5))))
		# Guarantee Start Plaza around (0, 0, 0) is wide enough for StartPad & Elevator with zero clipping.
		if Vector2(p_pos.x, p_pos.z).length() <= 3.0 and absf(p_pos.y) <= 1.5:
			prx = maxf(prx, 10.5)
			prz = maxf(prz, 9.5)
			has_start_plaza = true
		var p_tr := clampf(float(pd.get("cliff_transition", 0.34)), 0.14, 1.2)
		plat_x.append(p_pos.x)
		plat_y.append(p_pos.y)
		plat_z.append(p_pos.z)
		plat_rx.append(prx)
		plat_rz.append(prz)
		plat_trans.append(p_tr)
		spine_pts.append(p_pos)
		min_px = minf(min_px, p_pos.x - prx)
		max_px = maxf(max_px, p_pos.x + prx)
		min_pz = minf(min_pz, p_pos.z - prz)
		max_pz = maxf(max_pz, p_pos.z + prz)
		max_py = maxf(max_py, p_pos.y)

	if not has_start_plaza:
		plat_x.append(0.0)
		plat_y.append(0.0)
		plat_z.append(0.0)
		plat_rx.append(10.5)
		plat_rz.append(9.5)
		plat_trans.append(0.34)
		spine_pts.append(Vector3.ZERO)
		min_px = minf(min_px, -10.5)
		max_px = maxf(max_px, 10.5)
		min_pz = minf(min_pz, -9.5)
		max_pz = maxf(max_pz, 9.5)

	var chasm_x := PackedFloat32Array()
	var chasm_y := PackedFloat32Array()
	var chasm_z := PackedFloat32Array()
	var chasm_rx := PackedFloat32Array()
	var chasm_rz := PackedFloat32Array()
	var chasm_depth := PackedFloat32Array()
	for raw_c in chasms:
		if not (raw_c is Dictionary):
			continue
		var cd: Dictionary = raw_c
		var c_pos: Vector3 = cd.get("center", cd.get("pos", Vector3.ZERO)) as Vector3
		var crx := maxf(2.5, float(cd.get("rx", cd.get("radius_x", 16.0))))
		var crz := maxf(2.5, float(cd.get("rz", cd.get("radius_z", 12.0))))
		var c_dep := maxf(6.0, absf(float(cd.get("depth", 35.0))))
		chasm_x.append(c_pos.x)
		chasm_y.append(c_pos.y)
		chasm_z.append(c_pos.z)
		chasm_rx.append(crx)
		chasm_rz.append(crz)
		chasm_depth.append(c_dep)

	# 3. Determine full mountain bounds (default at least 260m x 520m).
	if not is_finite(min_px):
		min_px = -10.0
		max_px = 10.0
		min_pz = -380.0
		max_pz = 10.0
	var b_min: Vector2 = cfg.get(
		"bounds_min",
		Vector2(minf(-130.0, min_px - 105.0), minf(min_pz - 90.0, -450.0))
	)
	var b_max: Vector2 = cfg.get(
		"bounds_max",
		Vector2(maxf(130.0, max_px + 105.0), maxf(max_pz + 30.0, 44.0))
	)
	var span_x := maxf(40.0, b_max.x - b_min.x)
	var span_z := maxf(40.0, b_max.y - b_min.y)

	# Build corridor-focused non-uniform X/Z axes: crisp ~1.65..1.80m resolution across the
	# playable front-facing corridor while smoothly coarsening the far flanks & unseen back face,
	# keeping total triangle count right in the ~25k-45k Forward+ sweet spot.
	var focus_step_x := clampf(float(cfg.get("corridor_step_x", 1.70)), 1.2, 3.0)
	var focus_step_z := clampf(float(cfg.get("corridor_step_z", 1.75)), 1.2, 3.0)
	var focus_min_x := maxf(b_min.x, min_px - 22.0)
	var focus_max_x := minf(b_max.x, max_px + 22.0)
	var focus_min_z := maxf(b_min.y, min_pz - 22.0)
	var focus_max_z := minf(b_max.y, minf(24.0, max_pz + 14.0))
	var xs := _build_focused_axis(b_min.x, b_max.x, focus_min_x, focus_max_x, focus_step_x, 15.0)
	var zs := _build_focused_axis(b_min.y, b_max.y, focus_min_z, focus_max_z, focus_step_z, 15.0)
	var est_tris := (xs.size() - 1) * (zs.size() - 1) * 2
	var max_target_tris := clampi(int(cfg.get("max_triangles", 45000)), 16000, 90000)
	if est_tris > max_target_tris:
		var scale_step := clampf(sqrt(float(est_tris) / float(max_target_tris - 1000)), 1.0, 1.35)
		focus_step_x = minf(2.1, focus_step_x * scale_step)
		focus_step_z = minf(2.1, focus_step_z * scale_step)
		xs = _build_focused_axis(b_min.x, b_max.x, focus_min_x, focus_max_x, focus_step_x, 16.0)
		zs = _build_focused_axis(b_min.y, b_max.y, focus_min_z, focus_max_z, focus_step_z, 16.0)
	grid_x = xs.size()
	grid_z = zs.size()
	var dx := focus_step_x
	var dz := focus_step_z

	# 4. Build Z-bucketed acceleration table for fast path segment queries.
	var n_buckets := 36
	var buckets: Array = []
	buckets.resize(n_buckets)
	for bi in range(n_buckets):
		buckets[bi] = PackedInt32Array()
	var z_pad := max_hw + path_blend_w + shoulder_w + 4.0
	var n_segs := seg_ax.size()
	for si in range(n_segs):
		var z0 := minf(seg_az[si], seg_bz[si]) - z_pad
		var z1 := maxf(seg_az[si], seg_bz[si]) + z_pad
		var b0 := clampi(int(floor(((z0 - b_min.y) / span_z) * float(n_buckets))), 0, n_buckets - 1)
		var b1 := clampi(int(floor(((z1 - b_min.y) / span_z) * float(n_buckets))), 0, n_buckets - 1)
		for bi in range(b0, b1 + 1):
			var arr: PackedInt32Array = buckets[bi]
			arr.append(si)
			buckets[bi] = arr

	# 5. Build smooth 1D mountain spine envelope (ridge_x[iz], ridge_y[iz]) along Z.
	var ridge_x := PackedFloat32Array()
	var ridge_y := PackedFloat32Array()
	ridge_x.resize(grid_z)
	ridge_y.resize(grid_z)
	var n_spine := spine_pts.size()
	for iz in range(grid_z):
		var wz := zs[iz]
		if n_spine == 0:
			ridge_x[iz] = 0.0
			ridge_y[iz] = 0.0
		else:
			var sum_w := 0.0
			var sum_x := 0.0
			var sum_y := 0.0
			var best_dz := INF
			var best_pt := spine_pts[0]
			for sp in spine_pts:
				var dzz := absf(sp.z - wz)
				if dzz < best_dz:
					best_dz = dzz
					best_pt = sp
				if dzz < 34.0:
					var w := 1.0 / (1.0 + dzz * dzz * 0.018)
					sum_w += w
					sum_x += sp.x * w
					sum_y += sp.y * w
			if sum_w > 0.001:
				ridge_x[iz] = sum_x / sum_w
				ridge_y[iz] = sum_y / sum_w
			else:
				ridge_x[iz] = best_pt.x
				ridge_y[iz] = best_pt.y

	# Smooth the 1D mountain ridge envelope so flanks transition organically without steps.
	for _pass in range(3):
		var tmp_x := ridge_x.duplicate()
		var tmp_y := ridge_y.duplicate()
		for iz in range(1, grid_z - 1):
			ridge_x[iz] = tmp_x[iz - 1] * 0.25 + tmp_x[iz] * 0.5 + tmp_x[iz + 1] * 0.25
			ridge_y[iz] = tmp_y[iz - 1] * 0.25 + tmp_y[iz] * 0.5 + tmp_y[iz + 1] * 0.25

	# 6. Evaluate the continuous 3D mountain heightfield across all grid_x x grid_z vertices!
	var vert_count := grid_x * grid_z
	var heights := PackedFloat32Array()
	var path_dists := PackedFloat32Array()
	var path_masks := PackedFloat32Array()
	var chasm_masks := PackedFloat32Array()
	heights.resize(vert_count)
	path_dists.resize(vert_count)
	path_masks.resize(vert_count)
	chasm_masks.resize(vert_count)

	var half_span_x := maxf(85.0, span_x * 0.46)
	var n_plats := plat_x.size()
	var n_chasms := chasm_x.size()
	var summit_ref_y := maxf(20.0, max_py)

	for iz in range(grid_z):
		var wz := zs[iz]
		var v_norm := clampf((wz - b_min.y) / span_z, 0.0, 1.0)
		var r_cx := ridge_x[iz]
		var r_cy := ridge_y[iz]

		# Longitudinal falloff behind start plaza and past summit ridge down to mist_base_y.
		var z_falloff := 0.0
		if wz > max_pz + 10.0:
			z_falloff = clampf((wz - (max_pz + 10.0)) / maxf(18.0, b_max.y - (max_pz + 10.0)), 0.0, 1.0)
		elif wz < min_pz - 10.0:
			z_falloff = clampf(((min_pz - 10.0) - wz) / maxf(24.0, (min_pz - 10.0) - b_min.y), 0.0, 1.0)
		var z_env := 1.0 - z_falloff * z_falloff * (3.0 - 2.0 * z_falloff)

		var bi := clampi(int(floor(v_norm * float(n_buckets))), 0, n_buckets - 1)
		var b_segs: PackedInt32Array = buckets[bi]
		var row_off := iz * grid_x

		for ix in range(grid_x):
			var wx := xs[ix]
			var u_norm := clampf((wx - b_min.x) / span_x, 0.0, 1.0)

			# --- Stage A: Base sculpted alpine mountain profile ---
			var lat := absf(wx - r_cx)
			var lat_t := clampf(lat / half_span_x, 0.0, 1.0)
			var flank_env := 1.0 - pow(lat_t, 1.32)
			var mountain_env := clampf(flank_env * z_env, 0.0, 1.0)

			var macro_n := _fbm2(wx * 0.014, wz * 0.014, seed_val, 3)
			var ridge_raw := 1.0 - absf(_fbm2(wx * 0.028 + 4.1, wz * 0.028 - 2.7, seed_val + 53, 3))
			var ridge_peak := pow(clampf(ridge_raw, 0.0, 1.0), 1.65)
			var detail_n := _fbm2(wx * 0.068, wz * 0.068, seed_val + 149, 2)

			# Flanking sub-peaks & rolling hills stronger off the central trail!
			var flank_boost := clampf((lat - 14.0) / 52.0, 0.0, 1.0) * (1.0 - pow(lat_t, 2.4))
			var sub_peak := (ridge_peak * ridge_amp * (0.45 + 0.85 * flank_boost)) + macro_n * (ridge_amp * 0.55) + detail_n * 2.8
			var base_h := lerpf(mist_base_y, r_cy - 2.4, mountain_env) + sub_peak * (0.28 + 0.72 * mountain_env)

			# Outer perimeter skirt always plunges cleanly below the mist sea on all 4 edges!
			var edge_dist := minf(minf(u_norm, 1.0 - u_norm), minf(v_norm, 1.0 - v_norm))
			if edge_dist < 0.11:
				var et := edge_dist / 0.11
				var es := et * et * (3.0 - 2.0 * et)
				base_h = lerpf(mist_base_y - 7.5, base_h, es)

			var h := base_h
			var best_path_d := 999.0
			var p_mask := 0.0

			# --- Stage B: Smoothly carve & terrace every path_chain segment ---
			var best_seg_d := 999.0
			var best_seg_y := h
			var best_seg_hw := default_path_w * 0.5
			for k in range(b_segs.size()):
				var si := b_segs[k]
				if absf(wx - seg_cx[si]) > seg_rx[si]:
					continue
				var ax := seg_ax[si]
				var az := seg_az[si]
				var abx := seg_bx[si] - ax
				var abz := seg_bz[si] - az
				var ab_len2 := abx * abx + abz * abz
				var t_seg := 0.0
				if ab_len2 > 0.0001:
					t_seg = clampf(((wx - ax) * abx + (wz - az) * abz) / ab_len2, 0.0, 1.0)
				var px := ax + abx * t_seg
				var pz := az + abz * t_seg
				var ddx := wx - px
				var ddz := wz - pz
				var dist := sqrt(ddx * ddx + ddz * ddz)
				if dist < best_seg_d:
					best_seg_d = dist
					best_seg_y = seg_ay[si] + (seg_by[si] - seg_ay[si]) * t_seg
					best_seg_hw = seg_hw[si]

			if best_seg_d < best_seg_hw + shoulder_w + path_blend_w:
				best_path_d = minf(best_path_d, best_seg_d)
				if best_seg_d <= best_seg_hw:
					var crown := (1.0 - (best_seg_d / maxf(0.1, best_seg_hw))) * trail_crown
					h = best_seg_y + crown
					p_mask = 1.0
				elif best_seg_d <= best_seg_hw + shoulder_w:
					var st_u := (best_seg_d - best_seg_hw) / shoulder_w
					var st_s := st_u * st_u * (3.0 - 2.0 * st_u)
					h = lerpf(best_seg_y, lerpf(best_seg_y - 0.25, h, 0.14), st_s)
					p_mask = lerpf(1.0, 0.48, st_s)
				else:
					var bt := (best_seg_d - (best_seg_hw + shoulder_w)) / path_blend_w
					var bs := bt * bt * (3.0 - 2.0 * bt)
					h = lerpf(best_seg_y - 0.25, h, bs)
					p_mask = lerpf(0.48, 0.0, bs)

			# --- Stage C: Cleanly flatten every plateau (Start, Checkpoints, Summit, 1-Up Terraces) ---
			# Inside dist_elliptical <= 1.0, hard-lock y = plateau.pos.y with ZERO FBM noise!
			var in_flat_plateau := false
			var flat_plateau_y := 0.0
			var best_plat_w := 0.0
			var best_plat_y := h
			for pi in range(n_plats):
				var prx := plat_rx[pi]
				var prz := plat_rz[pi]
				var tr := plat_trans[pi]
				var lim_e := 1.0 + tr
				var ddx := (wx - plat_x[pi]) / prx
				if absf(ddx) > lim_e:
					continue
				var ddz := (wz - plat_z[pi]) / prz
				if absf(ddz) > lim_e:
					continue
				var e := sqrt(ddx * ddx + ddz * ddz)
				var approx_d := maxf(0.0, (e - 1.0) * minf(prx, prz))
				best_path_d = minf(best_path_d, approx_d)
				if e <= 1.0:
					in_flat_plateau = true
					flat_plateau_y = plat_y[pi]
					best_plat_w = 1.0
					best_plat_y = plat_y[pi]
					break
				elif e < lim_e:
					var pt := 1.0 - ((e - 1.0) / tr)
					var pw := pt * pt * (3.0 - 2.0 * pt)
					if pw > best_plat_w:
						best_plat_w = pw
						best_plat_y = plat_y[pi]

			if in_flat_plateau:
				h = flat_plateau_y
				p_mask = 1.0
			elif best_plat_w > 0.001:
				h = lerpf(h, best_plat_y, best_plat_w)
				p_mask = maxf(p_mask, best_plat_w)

			# --- Stage D: Deeply carve every chasm into a dramatic rocky gorge ---
			var c_mask := 0.0
			if not in_flat_plateau:
				for ci in range(n_chasms):
					var crx := chasm_rx[ci]
					var crz := chasm_rz[ci]
					var ddx := (wx - chasm_x[ci]) / crx
					if absf(ddx) > 1.25:
						continue
					var ddz := (wz - chasm_z[ci]) / crz
					if absf(ddz) > 1.25:
						continue
					var ec := sqrt(ddx * ddx + ddz * ddz)
					if ec < 1.25:
						var ct := clampf((1.25 - ec) / 0.58, 0.0, 1.0)
						var cw := ct * ct * (3.0 - 2.0 * ct)
						var gorge_floor := chasm_y[ci] - chasm_depth[ci] + detail_n * 3.2
						h = lerpf(h, minf(h - chasm_depth[ci] * 0.85, gorge_floor), cw)
						p_mask *= (1.0 - cw)
						c_mask = maxf(c_mask, cw)

				# Smoothly taper the unseen back face (z > +28.0) cleanly down to mist_base_y
				# so vertex density stays focused on the front-facing mountain.
				if wz > 28.0:
					var back_span := maxf(12.0, b_max.y - 28.0)
					var back_t := clampf((wz - 28.0) / back_span, 0.0, 1.0)
					var back_s := back_t * back_t * (3.0 - 2.0 * back_t)
					h = lerpf(h, mist_base_y, back_s)
					p_mask *= (1.0 - back_s)

			var idx := row_off + ix
			heights[idx] = h
			path_dists[idx] = best_path_d
			path_masks[idx] = p_mask
			chasm_masks[idx] = c_mask

	# 6B. Selective 3-pass 3x3 Gaussian smoothing filter on the heightfield grid:
	# Protects flat playable surfaces (path_masks > 0.85 -> weight 0.0 so StartPad, flat trail
	# centers, checkpoint plazas, and summit plaza stay 100% dead-flat) while organically
	# rounding all slope shoulders, diagonal plateau transitions, ridges, and mountain flanks!
	var smooth_passes := clampi(int(cfg.get("smooth_passes", 3)), 0, 5)
	var smooth_strength := clampf(float(cfg.get("smooth_strength", 0.64)), 0.0, 0.85)
	if smooth_passes > 0 and smooth_strength > 0.001:
		var tmp_h := PackedFloat32Array()
		tmp_h.resize(vert_count)
		for _sp in range(smooth_passes):
			for iz in range(grid_z):
				var row_c := iz * grid_x
				if iz == 0 or iz == grid_z - 1:
					for ix in range(grid_x):
						tmp_h[row_c + ix] = heights[row_c + ix]
					continue
				var row_u := (iz - 1) * grid_x
				var row_d := (iz + 1) * grid_x
				tmp_h[row_c] = heights[row_c]
				tmp_h[row_c + grid_x - 1] = heights[row_c + grid_x - 1]
				for ix in range(1, grid_x - 1):
					var idx := row_c + ix
					var pm := path_masks[idx]
					if pm > 0.85:
						tmp_h[idx] = heights[idx]
						continue
					var protect_t := clampf((0.85 - pm) / 0.50, 0.0, 1.0)
					var w := protect_t * protect_t * (3.0 - 2.0 * protect_t) * smooth_strength
					var avg_h := (
						heights[row_u + ix - 1] + heights[row_u + ix] * 2.0 + heights[row_u + ix + 1]
						+ heights[row_c + ix - 1] * 2.0 + heights[idx] * 4.0 + heights[row_c + ix + 1] * 2.0
						+ heights[row_d + ix - 1] + heights[row_d + ix] * 2.0 + heights[row_d + ix + 1]
					) * 0.0625
					tmp_h[idx] = lerpf(heights[idx], avg_h, w)
			var swap_h := heights
			heights = tmp_h
			tmp_h = swap_h

	# 7. Build vertices, index buffer, Jolt collision faces, smooth area-weighted vertex normals,
	# tangents, world UVs, and rich vertex colors!
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var tangs := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	verts.resize(vert_count)
	norms.resize(vert_count)
	tangs.resize(vert_count * 4)
	uvs.resize(vert_count)
	cols.resize(vert_count)

	for iz in range(grid_z):
		var wz := zs[iz]
		var row_off := iz * grid_x
		for ix in range(grid_x):
			var wx := xs[ix]
			var idx := row_off + ix
			verts[idx] = Vector3(wx, heights[idx], wz)
			uvs[idx] = Vector2(wx * 0.10, wz * 0.10)
			norms[idx] = Vector3.ZERO

	# Build index buffer + Jolt collision triangle faces (matching FullMountainData.eval_y split!)
	# and accumulate exact area-weighted face normals into every shared vertex!
	var quad_count := (grid_x - 1) * (grid_z - 1)
	var indices := PackedInt32Array()
	indices.resize(quad_count * 6)
	var col_faces := PackedVector3Array()
	col_faces.resize(quad_count * 6)
	var ptr := 0

	for iz in range(grid_z - 1):
		var r0 := iz * grid_x
		var r1 := (iz + 1) * grid_x
		for ix in range(grid_x - 1):
			var i00 := r0 + ix
			var i10 := r0 + ix + 1
			var i01 := r1 + ix
			var i11 := r1 + ix + 1

			var v00 := verts[i00]
			var v10 := verts[i10]
			var v01 := verts[i01]
			var v11 := verts[i11]

			# Clockwise from +Y looking down: (i00, i10, i01) + (i10, i11, i01)
			indices[ptr] = i00
			indices[ptr + 1] = i10
			indices[ptr + 2] = i01
			indices[ptr + 3] = i10
			indices[ptr + 4] = i11
			indices[ptr + 5] = i01

			col_faces[ptr] = v00
			col_faces[ptr + 1] = v10
			col_faces[ptr + 2] = v01
			col_faces[ptr + 3] = v10
			col_faces[ptr + 4] = v11
			col_faces[ptr + 5] = v01
			ptr += 6

			# Area-weighted (+Y) triangle normals accumulated onto shared vertices
			var fn0 := (v01 - v00).cross(v10 - v00)
			norms[i00] += fn0
			norms[i10] += fn0
			norms[i01] += fn0

			var fn1 := (v01 - v10).cross(v11 - v10)
			norms[i10] += fn1
			norms[i11] += fn1
			norms[i01] += fn1

	for iz in range(grid_z):
		var wz := zs[iz]
		var row_off := iz * grid_x
		for ix in range(grid_x):
			var wx := xs[ix]
			var idx := row_off + ix
			var hy := heights[idx]
			var n := norms[idx]
			if n.length_squared() > 0.000001:
				n = n.normalized()
			else:
				n = Vector3.UP
			norms[idx] = n

			var tang := Vector3(1.0 - n.x * n.x, -n.x * n.y, -n.x * n.z)
			if tang.length_squared() < 0.0001:
				tang = Vector3(0.0, 0.0, 1.0)
			else:
				tang = tang.normalized()
			var t_off := idx * 4
			tangs[t_off] = tang.x
			tangs[t_off + 1] = tang.y
			tangs[t_off + 2] = tang.z
			tangs[t_off + 3] = 1.0

			# Blend rich RGB albedo between walkable path, shoulder, rolling alpine slope, and sheer cliff!
			var pm := path_masks[idx]
			var cm := chasm_masks[idx]
			var slope := 1.0 - clampf(n.y, 0.0, 1.0)
			var elev_t := clampf(hy / summit_ref_y, 0.0, 1.0)
			var v_noise := _fbm2(wx * 0.045, wz * 0.045, seed_val + 211, 2)
			var strata := sin(hy * 0.85 + v_noise * 2.6)

			var flank_c := slope_col.lerp(accent_col, clampf(elev_t * 0.55 + v_noise * 0.30, 0.0, 0.85))
			if v_noise < 0.0:
				flank_c = flank_c.darkened(clampf(-v_noise * 0.14, 0.0, 0.16))

			var vcol := flank_c
			if pm > 0.65:
				var center_tint := 0.04 if (path_dists[idx] < 1.6) else 0.0
				vcol = path_col.lightened(center_tint + v_noise * 0.04)
			elif pm > 0.12:
				var sh_t := clampf((pm - 0.12) / 0.53, 0.0, 1.0)
				vcol = flank_c.lerp(shoulder_col, sh_t)

			var cliff_t := clampf((slope - 0.22) / 0.34, 0.0, 1.0)
			cliff_t = maxf(cliff_t, cm * 0.85)
			if cliff_t > 0.01:
				var c_rock := cliff_col.lightened(strata * 0.08)
				vcol = vcol.lerp(c_rock, cliff_t)

			# Pack walkable trail/plateau mask into vertex alpha for PBR triplanar blending
			vcol.a = clampf(pm, 0.0, 1.0)
			cols[idx] = vcol

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TANGENT] = tangs
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = indices

	var arr_mesh := ArrayMesh.new()
	arr_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mat: Material = cfg.get("material", null)
	if mat == null:
		mat = make_terrain_shader_material(cfg)
	if arr_mesh.get_surface_count() > 0 and mat != null:
		arr_mesh.surface_set_material(0, mat)

	var mi := MeshInstance3D.new()
	mi.name = "%sMesh" % mesh_name
	mi.mesh = arr_mesh
	mi.material_override = mat
	parent.add_child(mi)

	var body := StaticBody3D.new()
	body.name = "%sCollision" % mesh_name
	body.collision_layer = 1
	body.collision_mask = 0
	var phys_mat: PhysicsMaterial = cfg.get("physics_material", null)
	if phys_mat != null:
		body.physics_material_override = phys_mat
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(col_faces)
	shape.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	parent.add_child(body)

	data.bounds_min = b_min
	data.bounds_max = b_max
	data.grid_x = grid_x
	data.grid_z = grid_z
	data.dx = dx
	data.dz = dz
	data.inv_dx = 1.0 / dx
	data.inv_dz = 1.0 / dz
	data.heights = heights
	data.path_dists = path_dists
	data.path_masks = path_masks
	data.xs = xs
	data.zs = zs
	data.mesh_instance = mi
	data.body = body
	data.mesh = arr_mesh
	data.samples = all_samples
	data.path_chains = path_chains.duplicate(true)
	data.plateaus = plateaus.duplicate(true)
	data.plat_x = plat_x
	data.plat_y = plat_y
	data.plat_z = plat_z
	data.plat_rx = plat_rx
	data.plat_rz = plat_rz
	data.seg_ax = seg_ax
	data.seg_az = seg_az
	data.seg_bx = seg_bx
	data.seg_bz = seg_bz
	data.seg_hw = seg_hw
	data.chasm_x = chasm_x
	data.chasm_y = chasm_y
	data.chasm_z = chasm_z
	data.chasm_rx = chasm_rx
	data.chasm_rz = chasm_rz
	data.chasm_depth = chasm_depth
	return data


## Builds continuous glowing path boundary light-beams + low-profile glowing boundary pylons
## along the left/right edges of every path_chain, automatically omitting intersections,
## plateau/plaza interiors, and carved chasm jump lips.
static func build_path_boundary_beams(
	parent: Node3D,
	mountain_data: FullMountainData,
	path_chains: Array,
	plateaus: Array,
	theme_color: Color = Color(0.28, 0.96, 1.0)
) -> Node3D:
	if parent == null or mountain_data == null or path_chains.is_empty():
		return null

	var beam_root := Node3D.new()
	beam_root.name = "PathBoundaryBeams"
	parent.add_child(beam_root)

	# 1. Normalize plateaus into fast flat arrays (including any passed directly).
	var p_x := PackedFloat32Array()
	var p_z := PackedFloat32Array()
	var p_rx := PackedFloat32Array()
	var p_rz := PackedFloat32Array()
	for raw_p in plateaus:
		if not (raw_p is Dictionary):
			continue
		var pd: Dictionary = raw_p
		var p_pos: Vector3 = pd.get("pos", pd.get("center", Vector3.ZERO)) as Vector3
		var prx := maxf(2.0, float(pd.get("rx", pd.get("radius_x", 9.0))))
		var prz := maxf(2.0, float(pd.get("rz", pd.get("radius_z", 8.5))))
		p_x.append(p_pos.x)
		p_z.append(p_pos.z)
		p_rx.append(prx)
		p_rz.append(prz)
	var n_local_plats := p_x.size()

	# 2. Subdivide every path_chain along its Catmull-Rom curve in ~3.2m steps.
	var parsed_chains: Array[Dictionary] = []
	var default_w := 11.0
	for raw_chain in path_chains:
		if not (raw_chain is Dictionary):
			continue
		var chain: Dictionary = raw_chain
		var chain_w := maxf(3.0, float(chain.get("width", default_w)))
		var raw_wps: Variant = chain.get("waypoints", [])
		if not (raw_wps is Array):
			continue
		var wp_list: Array = raw_wps
		var pts: Array[Vector3] = []
		var wts: Array[float] = []
		for item in wp_list:
			if item is Vector3:
				pts.append(item as Vector3)
				wts.append(chain_w)
			elif item is Dictionary:
				var d: Dictionary = item
				pts.append(d.get("pos", Vector3.ZERO) as Vector3)
				wts.append(maxf(3.0, float(d.get("width", chain_w))))
		var n_pts := pts.size()
		if n_pts < 2:
			continue

		var c_pts: Array[Vector3] = []
		var c_hws := PackedFloat32Array()
		for i in range(n_pts - 1):
			var i0 := maxi(0, i - 1)
			var i1 := i
			var i2 := i + 1
			var i3 := mini(n_pts - 1, i + 2)
			var d_seg := pts[i1].distance_to(pts[i2])
			var sub := clampi(int(ceil(d_seg / 3.2)), 1, 48)
			var k_start := 0 if i == 0 else 1
			for k in range(k_start, sub + 1):
				var u := float(k) / float(sub)
				var p := _catmull_rom_vec3(pts[i0], pts[i1], pts[i2], pts[i3], u)
				var hw := maxf(1.5, lerpf(wts[i1], wts[i2], u) * 0.5)
				c_pts.append(p)
				c_hws.append(hw)

		var n_c := c_pts.size()
		if n_c < 2:
			continue

		var c_rights: Array[Vector3] = []
		c_rights.resize(n_c)
		var prev_fwd := Vector3.FORWARD
		for r in range(n_c):
			var r0 := maxi(0, r - 1)
			var r1 := mini(n_c - 1, r + 1)
			var tang := c_pts[r1] - c_pts[r0]
			var fwd_xz := Vector3(tang.x, 0.0, tang.z)
			if fwd_xz.length_squared() > 0.0001:
				fwd_xz = fwd_xz.normalized()
			else:
				fwd_xz = prev_fwd
			prev_fwd = fwd_xz
			var right := fwd_xz.cross(Vector3.UP)
			if right.length_squared() > 0.0001:
				right = right.normalized()
			else:
				right = Vector3.RIGHT
			c_rights[r] = right

		var seg_ax := PackedFloat32Array()
		var seg_az := PackedFloat32Array()
		var seg_bx := PackedFloat32Array()
		var seg_bz := PackedFloat32Array()
		var seg_hw := PackedFloat32Array()
		var min_x := INF
		var max_x := -INF
		var min_z := INF
		var max_z := -INF
		var max_hw := 0.0
		for r in range(n_c - 1):
			var pa := c_pts[r]
			var pb := c_pts[r + 1]
			var hw_m := (c_hws[r] + c_hws[r + 1]) * 0.5
			seg_ax.append(pa.x)
			seg_az.append(pa.z)
			seg_bx.append(pb.x)
			seg_bz.append(pb.z)
			seg_hw.append(hw_m)
			min_x = minf(min_x, minf(pa.x, pb.x))
			max_x = maxf(max_x, maxf(pa.x, pb.x))
			min_z = minf(min_z, minf(pa.z, pb.z))
			max_z = maxf(max_z, maxf(pa.z, pb.z))
			max_hw = maxf(max_hw, hw_m)

		parsed_chains.append({
			"pts": c_pts,
			"hws": c_hws,
			"rights": c_rights,
			"seg_ax": seg_ax,
			"seg_az": seg_az,
			"seg_bx": seg_bx,
			"seg_bz": seg_bz,
			"seg_hw": seg_hw,
			"min_x": min_x - max_hw - 1.5,
			"max_x": max_x + max_hw + 1.5,
			"min_z": min_z - max_hw - 1.5,
			"max_z": max_z + max_hw + 1.5,
		})

	var n_chains := parsed_chains.size()
	if n_chains == 0:
		return beam_root

	# 3. Extract contiguous valid left/right boundary runs (skipping overlaps, plateaus, chasms).
	var runs_pts: Array = []
	var runs_norms: Array = []

	for ci in range(n_chains):
		var cdict: Dictionary = parsed_chains[ci]
		var c_pts: Array[Vector3] = cdict["pts"]
		var c_hws: PackedFloat32Array = cdict["hws"]
		var c_rights: Array[Vector3] = cdict["rights"]
		var own_ax: PackedFloat32Array = cdict["seg_ax"]
		var own_az: PackedFloat32Array = cdict["seg_az"]
		var own_bx: PackedFloat32Array = cdict["seg_bx"]
		var own_bz: PackedFloat32Array = cdict["seg_bz"]
		var own_hw: PackedFloat32Array = cdict["seg_hw"]
		var n_own_segs := own_ax.size()
		var n_c := c_pts.size()

		for side_sign in [-1.0, 1.0]:
			var cur_pts: Array[Vector3] = []
			var cur_norms: Array[Vector3] = []

			for r in range(n_c):
				var p := c_pts[r]
				var right := c_rights[r]
				var hw := c_hws[r]
				var out_n := Vector3(right.x * side_sign, 0.0, right.z * side_sign)
				var bx := p.x + out_n.x * hw
				var bz := p.z + out_n.z * hw

				# Skip inside Start Plaza / any mountain plateau interior (+0.35m clean rim).
				var blocked := mountain_data.is_inside_plateau(bx, bz, 0.35)
				if not blocked and n_local_plats > 0:
					for pi in range(n_local_plats):
						var rx := p_rx[pi] + 0.35
						var rz := p_rz[pi] + 0.35
						var dx_n := (bx - p_x[pi]) / rx
						if absf(dx_n) > 1.0:
							continue
						var dz_n := (bz - p_z[pi]) / rz
						if absf(dz_n) > 1.0:
							continue
						if dx_n * dx_n + dz_n * dz_n <= 1.0:
							blocked = true
							break

				# Skip inside carved chasms (keep jump lips wide open).
				if not blocked and mountain_data.is_inside_chasm(bx, bz, 1.2):
					blocked = true

				# Skip if inside ANY other path_chain (keep intersections & branches open).
				if not blocked:
					for cj in range(n_chains):
						if cj == ci:
							continue
						var od: Dictionary = parsed_chains[cj]
						if bx < float(od["min_x"]) or bx > float(od["max_x"]) or bz < float(od["min_z"]) or bz > float(od["max_z"]):
							continue
						var o_ax: PackedFloat32Array = od["seg_ax"]
						var o_az: PackedFloat32Array = od["seg_az"]
						var o_bx: PackedFloat32Array = od["seg_bx"]
						var o_bz: PackedFloat32Array = od["seg_bz"]
						var o_hw: PackedFloat32Array = od["seg_hw"]
						for si in range(o_ax.size()):
							var ax := o_ax[si]
							var az := o_az[si]
							var abx := o_bx[si] - ax
							var abz := o_bz[si] - az
							var ab2 := abx * abx + abz * abz
							var t_seg := 0.0
							if ab2 > 0.0001:
								t_seg = clampf(((bx - ax) * abx + (bz - az) * abz) / ab2, 0.0, 1.0)
							var ddx := bx - (ax + abx * t_seg)
							var ddz := bz - (az + abz * t_seg)
							var lim := o_hw[si] * 0.98
							if ddx * ddx + ddz * ddz < lim * lim:
								blocked = true
								break
						if blocked:
							break

				# Skip hairpin self-intersections on the same chain (non-adjacent segments).
				if not blocked and n_own_segs > 6:
					for si in range(n_own_segs):
						if abs(si - r) <= 3:
							continue
						var ax := own_ax[si]
						var az := own_az[si]
						var abx := own_bx[si] - ax
						var abz := own_bz[si] - az
						var ab2 := abx * abx + abz * abz
						var t_seg := 0.0
						if ab2 > 0.0001:
							t_seg = clampf(((bx - ax) * abx + (bz - az) * abz) / ab2, 0.0, 1.0)
						var ddx := bx - (ax + abx * t_seg)
						var ddz := bz - (az + abz * t_seg)
						var lim := own_hw[si] * 0.88
						if ddx * ddx + ddz * ddz < lim * lim:
							blocked = true
							break

				if blocked:
					if cur_pts.size() >= 2:
						runs_pts.append(cur_pts)
						runs_norms.append(cur_norms)
					cur_pts = []
					cur_norms = []
				else:
					var by := mountain_data.eval_y(bx, bz)
					var pt := Vector3(bx, by, bz)
					if not cur_pts.is_empty():
						var prev_pt := cur_pts[cur_pts.size() - 1]
						var jump_d := Vector2(pt.x - prev_pt.x, pt.z - prev_pt.z).length()
						if jump_d > 7.5:
							if cur_pts.size() >= 2:
								runs_pts.append(cur_pts)
								runs_norms.append(cur_norms)
							cur_pts = []
							cur_norms = []
					cur_pts.append(pt)
					cur_norms.append(out_n)

			if cur_pts.size() >= 2:
				runs_pts.append(cur_pts)
				runs_norms.append(cur_norms)

	if runs_pts.is_empty():
		return beam_root

	# 4. Build bold, chunky 3D glowing boundary light-beams:
	#    (a) Thick 3D Glowing Core Rail: 0.34m x 0.34m continuous 3D square prism tube at eval_y + 0.52m
	#    (b) Wide Glowing Ground Curb Strip: 0.72m wide flat glowing band hugging eval_y + 0.08m
	#    (c) Tall Translucent Force-Field Curtain: eval_y + 0.08m -> eval_y + 1.38m (alpha 0.34 -> 0.06)
	var st_curtain := SurfaceTool.new()
	st_curtain.begin(Mesh.PRIMITIVE_TRIANGLES)

	var st_core := SurfaceTool.new()
	st_core.begin(Mesh.PRIMITIVE_TRIANGLES)

	var st_curb := SurfaceTool.new()
	st_curb.begin(Mesh.PRIMITIVE_TRIANGLES)

	var core_tint := theme_color.lerp(Color.WHITE, 0.42)
	var col_bot := Color(theme_color.r, theme_color.g, theme_color.b, 0.34)
	var col_mid := Color(core_tint.r, core_tint.g, core_tint.b, 0.24)
	var col_top := Color(theme_color.r, theme_color.g, theme_color.b, 0.06)
	var col_core := Color(1.0, 1.0, 1.0, 1.0)
	var col_curb := Color(theme_color.r, theme_color.g, theme_color.b, 0.88)

	var pylon_positions: Array[Vector3] = []
	var pylon_spacing := 10.0

	var rail_half_w := 0.17 # 0.34m wide
	var rail_half_h := 0.17 # 0.34m tall
	var rail_center_y := 0.52
	var curb_half_w := 0.36 # 0.72m wide

	for ri in range(runs_pts.size()):
		var pts_run: Array[Vector3] = runs_pts[ri]
		var norms_run: Array[Vector3] = runs_norms[ri]
		var count := pts_run.size()
		if count < 2:
			continue

		var run_dist := 0.0
		var next_pylon_d := 0.0
		for i in range(count):
			var p := pts_run[i]
			if i > 0:
				run_dist += p.distance_to(pts_run[i - 1])
			if i == 0 or run_dist >= next_pylon_d:
				pylon_positions.append(p)
				next_pylon_d = run_dist + pylon_spacing
			elif i == count - 1 and run_dist - (next_pylon_d - pylon_spacing) >= 4.2:
				pylon_positions.append(p)

		for i in range(count - 1):
			var pa := pts_run[i]
			var pb := pts_run[i + 1]
			var na := norms_run[i]
			var nb := norms_run[i + 1]

			# (a) Tall Translucent Force-Field Curtain: eval_y + 0.08m -> eval_y + 0.52m -> eval_y + 1.38m
			var a0 := Vector3(pa.x, pa.y + 0.08, pa.z)
			var b0 := Vector3(pb.x, pb.y + 0.08, pb.z)
			var a1 := Vector3(pa.x, pa.y + 0.52, pa.z)
			var b1 := Vector3(pb.x, pb.y + 0.52, pb.z)
			var a2 := Vector3(pa.x, pa.y + 1.38, pa.z)
			var b2 := Vector3(pb.x, pb.y + 1.38, pb.z)

			# Lower curtain quad
			st_curtain.set_color(col_bot); st_curtain.add_vertex(a0)
			st_curtain.set_color(col_bot); st_curtain.add_vertex(b0)
			st_curtain.set_color(col_mid); st_curtain.add_vertex(a1)

			st_curtain.set_color(col_bot); st_curtain.add_vertex(b0)
			st_curtain.set_color(col_mid); st_curtain.add_vertex(b1)
			st_curtain.set_color(col_mid); st_curtain.add_vertex(a1)

			# Upper curtain quad
			st_curtain.set_color(col_mid); st_curtain.add_vertex(a1)
			st_curtain.set_color(col_mid); st_curtain.add_vertex(b1)
			st_curtain.set_color(col_top); st_curtain.add_vertex(a2)

			st_curtain.set_color(col_mid); st_curtain.add_vertex(b1)
			st_curtain.set_color(col_top); st_curtain.add_vertex(b2)
			st_curtain.set_color(col_top); st_curtain.add_vertex(a2)

			# (b) Thick 3D Glowing Core Rail: 0.34m x 0.34m 4-sided square prism tube at eval_y + 0.52m
			var ca := Vector3(pa.x, pa.y + rail_center_y, pa.z)
			var cb := Vector3(pb.x, pb.y + rail_center_y, pb.z)
			var a_in_bot := ca - na * rail_half_w - Vector3(0.0, rail_half_h, 0.0)
			var a_out_bot := ca + na * rail_half_w - Vector3(0.0, rail_half_h, 0.0)
			var a_out_top := ca + na * rail_half_w + Vector3(0.0, rail_half_h, 0.0)
			var a_in_top := ca - na * rail_half_w + Vector3(0.0, rail_half_h, 0.0)

			var b_in_bot := cb - nb * rail_half_w - Vector3(0.0, rail_half_h, 0.0)
			var b_out_bot := cb + nb * rail_half_w - Vector3(0.0, rail_half_h, 0.0)
			var b_out_top := cb + nb * rail_half_w + Vector3(0.0, rail_half_h, 0.0)
			var b_in_top := cb - nb * rail_half_w + Vector3(0.0, rail_half_h, 0.0)

			# Top face
			st_core.set_color(col_core); st_core.add_vertex(a_in_top)
			st_core.set_color(col_core); st_core.add_vertex(b_in_top)
			st_core.set_color(col_core); st_core.add_vertex(a_out_top)
			st_core.set_color(col_core); st_core.add_vertex(b_in_top)
			st_core.set_color(col_core); st_core.add_vertex(b_out_top)
			st_core.set_color(col_core); st_core.add_vertex(a_out_top)

			# Bottom face
			st_core.set_color(col_core); st_core.add_vertex(a_out_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_out_bot)
			st_core.set_color(col_core); st_core.add_vertex(a_in_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_out_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_in_bot)
			st_core.set_color(col_core); st_core.add_vertex(a_in_bot)

			# Outer face
			st_core.set_color(col_core); st_core.add_vertex(a_out_top)
			st_core.set_color(col_core); st_core.add_vertex(b_out_top)
			st_core.set_color(col_core); st_core.add_vertex(a_out_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_out_top)
			st_core.set_color(col_core); st_core.add_vertex(b_out_bot)
			st_core.set_color(col_core); st_core.add_vertex(a_out_bot)

			# Inner face
			st_core.set_color(col_core); st_core.add_vertex(a_in_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_in_bot)
			st_core.set_color(col_core); st_core.add_vertex(a_in_top)
			st_core.set_color(col_core); st_core.add_vertex(b_in_bot)
			st_core.set_color(col_core); st_core.add_vertex(b_in_top)
			st_core.set_color(col_core); st_core.add_vertex(a_in_top)

			# End-caps for clean solid tube terminals
			if i == 0:
				st_core.set_color(col_core); st_core.add_vertex(a_in_bot)
				st_core.set_color(col_core); st_core.add_vertex(a_in_top)
				st_core.set_color(col_core); st_core.add_vertex(a_out_bot)
				st_core.set_color(col_core); st_core.add_vertex(a_in_top)
				st_core.set_color(col_core); st_core.add_vertex(a_out_top)
				st_core.set_color(col_core); st_core.add_vertex(a_out_bot)
			if i == count - 2:
				st_core.set_color(col_core); st_core.add_vertex(b_out_bot)
				st_core.set_color(col_core); st_core.add_vertex(b_out_top)
				st_core.set_color(col_core); st_core.add_vertex(b_in_bot)
				st_core.set_color(col_core); st_core.add_vertex(b_out_top)
				st_core.set_color(col_core); st_core.add_vertex(b_in_top)
				st_core.set_color(col_core); st_core.add_vertex(b_in_bot)

			# (c) Wide Glowing Ground Curb Strip: 0.72m wide flat glowing band hugging eval_y + 0.08m
			var ain_x := pa.x - na.x * curb_half_w
			var ain_z := pa.z - na.z * curb_half_w
			var aout_x := pa.x + na.x * curb_half_w
			var aout_z := pa.z + na.z * curb_half_w
			var bin_x := pb.x - nb.x * curb_half_w
			var bin_z := pb.z - nb.z * curb_half_w
			var bout_x := pb.x + nb.x * curb_half_w
			var bout_z := pb.z + nb.z * curb_half_w

			var ga_in := Vector3(ain_x, mountain_data.eval_y(ain_x, ain_z) + 0.08, ain_z)
			var ga_out := Vector3(aout_x, mountain_data.eval_y(aout_x, aout_z) + 0.08, aout_z)
			var gb_in := Vector3(bin_x, mountain_data.eval_y(bin_x, bin_z) + 0.08, bin_z)
			var gb_out := Vector3(bout_x, mountain_data.eval_y(bout_x, bout_z) + 0.08, bout_z)

			st_curb.set_color(col_curb); st_curb.add_vertex(ga_in)
			st_curb.set_color(col_curb); st_curb.add_vertex(gb_in)
			st_curb.set_color(col_curb); st_curb.add_vertex(ga_out)

			st_curb.set_color(col_curb); st_curb.add_vertex(gb_in)
			st_curb.set_color(col_curb); st_curb.add_vertex(gb_out)
			st_curb.set_color(col_curb); st_curb.add_vertex(ga_out)

	var curtain_mesh := st_curtain.commit()
	var curtain_mat := StandardMaterial3D.new()
	curtain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	curtain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	curtain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	curtain_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	curtain_mat.vertex_color_use_as_albedo = true
	curtain_mat.albedo_color = Color(1.30, 1.30, 1.30, 1.0)
	var curtain_mi := MeshInstance3D.new()
	curtain_mi.name = "BoundaryEnergyCurtain"
	curtain_mi.mesh = curtain_mesh
	curtain_mi.material_override = curtain_mat
	curtain_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_root.add_child(curtain_mi)

	st_core.generate_normals()
	var core_mesh := st_core.commit()
	var core_mat := StandardMaterial3D.new()
	core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	core_mat.albedo_color = core_tint
	core_mat.roughness = 0.22
	core_mat.metallic = 0.12
	core_mat.emission_enabled = true
	core_mat.emission = theme_color
	core_mat.emission_energy_multiplier = 1.45
	var core_mi := MeshInstance3D.new()
	core_mi.name = "BoundaryCoreBeam"
	core_mi.mesh = core_mesh
	core_mi.material_override = core_mat
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_root.add_child(core_mi)

	var curb_mesh := st_curb.commit()
	var curb_mat := StandardMaterial3D.new()
	curb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	curb_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	curb_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	curb_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	curb_mat.vertex_color_use_as_albedo = true
	curb_mat.albedo_color = Color(1.40, 1.40, 1.40, 1.0)
	var curb_mi := MeshInstance3D.new()
	curb_mi.name = "BoundaryGroundCurb"
	curb_mi.mesh = curb_mesh
	curb_mi.material_override = curb_mat
	curb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_root.add_child(curb_mi)

	# 5. Chunkier glowing boundary pylon posts (MultiMeshInstance3D, every ~10m).
	#    1.25m tall, 0.24m wide metallic posts topped with a bright 0.32m glowing beacon orb.
	var n_pylons := pylon_positions.size()
	if n_pylons > 0:
		var post_mesh := CylinderMesh.new()
		post_mesh.top_radius = 0.105
		post_mesh.bottom_radius = 0.135
		post_mesh.height = 1.25
		post_mesh.radial_segments = 10
		var post_mat := StandardMaterial3D.new()
		post_mat.albedo_color = Color(0.16, 0.19, 0.24)
		post_mat.roughness = 0.34
		post_mat.metallic = 0.78
		post_mat.emission_enabled = true
		post_mat.emission = theme_color
		post_mat.emission_energy_multiplier = 0.45

		var post_mm := MultiMesh.new()
		post_mm.transform_format = MultiMesh.TRANSFORM_3D
		post_mm.mesh = post_mesh
		post_mm.instance_count = n_pylons

		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.16
		cap_mesh.height = 0.32
		cap_mesh.radial_segments = 12
		cap_mesh.rings = 8
		var cap_mat := StandardMaterial3D.new()
		cap_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cap_mat.albedo_color = Color(core_tint.r * 2.2, core_tint.g * 2.2, core_tint.b * 2.2, 1.0)

		var cap_mm := MultiMesh.new()
		cap_mm.transform_format = MultiMesh.TRANSFORM_3D
		cap_mm.mesh = cap_mesh
		cap_mm.instance_count = n_pylons

		for i in range(n_pylons):
			var bp := pylon_positions[i]
			# Grounded cleanly at eval_y - 0.12m -> 1.25m tall post center at eval_y + 0.505m, 0.32m orb at eval_y + 1.24m.
			post_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(bp.x, bp.y + 0.505, bp.z)))
			cap_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(bp.x, bp.y + 1.24, bp.z)))

		var post_mmi := MultiMeshInstance3D.new()
		post_mmi.name = "BoundaryPylonPosts"
		post_mmi.multimesh = post_mm
		post_mmi.material_override = post_mat
		post_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam_root.add_child(post_mmi)

		var cap_mmi := MultiMeshInstance3D.new()
		cap_mmi.name = "BoundaryPylonBeacons"
		cap_mmi.multimesh = cap_mm
		cap_mmi.material_override = cap_mat
		cap_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam_root.add_child(cap_mmi)

	return beam_root


## Deterministic 2D value noise + multi-octave FBM for organic rock strata & hillsides.
static func _hash2(ix: int, iz: int, seed_val: int) -> float:
	var n: int = ix * 374761393 + iz * 668265263 + seed_val * 1442695041
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0x7fffffff) / 2147483647.0


static func _vnoise2(x: float, z: float, seed_val: int) -> float:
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


static func _fbm2(x: float, z: float, seed_val: int, octaves: int = 3) -> float:
	var sum := 0.0
	var amp := 0.5
	var freq := 1.0
	var norm := 0.0
	for o in range(octaves):
		sum += amp * (_vnoise2(x * freq, z * freq, seed_val + o * 31) * 2.0 - 1.0)
		norm += amp
		freq *= 2.07
		amp *= 0.5
	return sum / maxf(norm, 0.001)


static func _catmull_rom_vec3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)


static func _catmull_rom_float(v0: float, v1: float, v2: float, v3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * v1)
		+ (-v0 + v2) * t
		+ (2.0 * v0 - 5.0 * v1 + 4.0 * v2 - v3) * t2
		+ (-v0 + 3.0 * v1 - 3.0 * v2 + v3) * t3
	)


static func _build_mesh_and_collider(
	parent: Node3D,
	base_name: String,
	st: SurfaceTool,
	col_faces: PackedVector3Array,
	mat: Material,
	phys_mat: PhysicsMaterial = null
) -> Dictionary:
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0 and mat != null:
		mesh.surface_set_material(0, mat)

	var mi := MeshInstance3D.new()
	mi.name = "%sMesh" % base_name
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)

	var body := StaticBody3D.new()
	body.name = "%sCollision" % base_name
	body.collision_layer = 1
	body.collision_mask = 0
	if phys_mat != null:
		body.physics_material_override = phys_mat
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(col_faces)
	shape.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	parent.add_child(body)

	return {
		"mesh_instance": mi,
		"body": body,
		"mesh": mesh,
	}


## 1. Builds a full 3D sculpted hill/trail segment along arbitrary 3D waypoints
## (straight climbs, 90-180 deg switchbacks, curves, wide flat breather plazas, steep slopes).
##
## waypoints: Array of Dictionaries:
##   {pos: Vector3, width: float, left_wall: float, right_wall: float, flat_plaza: bool}
## cfg: optional colors, shader parameters, noise seed, curb height, physics material.
static func build_sculpted_hill_segment(
	parent: Node3D,
	waypoints: Array,
	cfg: Dictionary = {}
) -> Dictionary:
	if parent == null or waypoints.size() < 2:
		return {}

	var seg_name := str(cfg.get("name", "SculptedHillSegment"))
	var seed_val := int(cfg.get("seed", 1047))
	var step_m := clampf(float(cfg.get("step_length", 2.2)), 0.8, 6.0)
	var wing_extent := clampf(float(cfg.get("wing_extent", 55.0)), 18.0, 90.0)
	var abyss_drop := clampf(float(cfg.get("abyss_drop", 38.0)), 14.0, 75.0)
	var curb_h := float(cfg.get("guard_curb_height", 0.30))
	var crown_h := float(cfg.get("trail_crown", 0.05))
	var default_w := float(cfg.get("default_width", 11.0))

	var path_col: Color = cfg.get("path_color", Color(0.54, 0.50, 0.45))
	var stripe_col: Color = cfg.get("path_stripe_color", path_col.lightened(0.16))
	var shoulder_col: Color = cfg.get("shoulder_color", path_col.darkened(0.18))
	var slope_col: Color = cfg.get("slope_color", Color(0.32, 0.46, 0.28))
	var cliff_col: Color = cfg.get("cliff_color", slope_col.darkened(0.32))

	# Normalize waypoint data.
	var wp_pos: Array[Vector3] = []
	var wp_w: Array[float] = []
	var wp_lw: Array[float] = []
	var wp_rw: Array[float] = []
	var wp_flat: Array[float] = []
	for raw in waypoints:
		if not (raw is Dictionary):
			continue
		var d: Dictionary = raw
		wp_pos.append(d.get("pos", Vector3.ZERO) as Vector3)
		wp_w.append(maxf(3.0, float(d.get("width", default_w))))
		wp_lw.append(float(d.get("left_wall", 0.0)))
		wp_rw.append(float(d.get("right_wall", 0.0)))
		wp_flat.append(1.0 if bool(d.get("flat_plaza", false)) else 0.0)

	var n_wp := wp_pos.size()
	if n_wp < 2:
		return {}

	# Sample smooth 3D Catmull-Rom centerline frames.
	var samples: Array[Dictionary] = []
	var arc_len := 0.0
	for i in range(n_wp - 1):
		var i0 := maxi(0, i - 1)
		var i1 := i
		var i2 := i + 1
		var i3 := mini(n_wp - 1, i + 2)
		var seg_dist := wp_pos[i1].distance_to(wp_pos[i2])
		var sub_steps := clampi(int(ceil(seg_dist / step_m)), 4, 48)
		var start_k := 0 if i == 0 else 1

		for k in range(start_k, sub_steps + 1):
			var u := float(k) / float(sub_steps)
			var u_smooth := u * u * (3.0 - 2.0 * u)
			var p := _catmull_rom_vec3(wp_pos[i0], wp_pos[i1], wp_pos[i2], wp_pos[i3], u)

			# If either endpoint is a flat_plaza, smoothly flatten vertical elevation near it!
			var y_lin := lerpf(wp_pos[i1].y, wp_pos[i2].y, u_smooth)
			var flat_blend := lerpf(wp_flat[i1], wp_flat[i2], u_smooth)
			if wp_flat[i1] > 0.5 or wp_flat[i2] > 0.5:
				p.y = lerpf(p.y, y_lin, clampf(flat_blend * 0.85 + 0.35, 0.0, 1.0))

			var w := maxf(3.0, _catmull_rom_float(wp_w[i0], wp_w[i1], wp_w[i2], wp_w[i3], u))
			var lw := lerpf(wp_lw[i1], wp_lw[i2], u_smooth)
			var rw := lerpf(wp_rw[i1], wp_rw[i2], u_smooth)

			if not samples.is_empty():
				arc_len += (samples[samples.size() - 1]["pos"] as Vector3).distance_to(p)

			samples.append({
				"pos": p,
				"width": w,
				"half_width": w * 0.5,
				"left_wall": lw,
				"right_wall": rw,
				"flat_plaza": flat_blend,
				"arc": arc_len,
			})

	# Compute smooth horizontal forward/right frames (prevents roll/banking on switchbacks).
	var rows := samples.size()
	var prev_fwd := Vector3.FORWARD
	for r in range(rows):
		var r0 := maxi(0, r - 1)
		var r1 := mini(rows - 1, r + 1)
		var tang := (samples[r1]["pos"] as Vector3) - (samples[r0]["pos"] as Vector3)
		var fwd_3d := tang.normalized() if tang.length_squared() > 0.0001 else prev_fwd
		var fwd_xz := Vector3(tang.x, 0.0, tang.z)
		if fwd_xz.length_squared() > 0.0001:
			fwd_xz = fwd_xz.normalized()
		else:
			fwd_xz = prev_fwd
		prev_fwd = fwd_xz
		var right := fwd_xz.cross(Vector3.UP).normalized()
		if right.length_squared() < 0.01:
			right = Vector3.RIGHT
		var up_n := right.cross(fwd_3d).normalized()
		if up_n.y < 0.0:
			up_n = -up_n
		samples[r]["forward"] = fwd_3d
		samples[r]["forward_xz"] = fwd_xz
		samples[r]["right"] = right
		samples[r]["normal"] = up_n

	# 15 cross-section columns:
	# [0..3] left wing (-55m..-5.2m), [4..5] left shoulder/curb, [6..8] walkable trail,
	# [9..10] right shoulder/curb, [11..14] right wing (+5.2m..+55m)
	var cols := 15
	var wing_fracs: Array[float] = [1.0, 0.58, 0.27, 0.095] # outer -> inner
	var wing_drop_fracs: Array[float] = [1.0, 0.58, 0.28, 0.08]
	var wing_rise_fracs: Array[float] = [1.0, 0.84, 0.52, 0.16]

	var grid_v: Array[Vector3] = []
	var grid_c: Array[Color] = []
	var grid_uv: Array[Vector2] = []
	grid_v.resize(rows * cols)
	grid_c.resize(rows * cols)
	grid_uv.resize(rows * cols)

	for r in range(rows):
		var s: Dictionary = samples[r]
		var center: Vector3 = s["pos"]
		var right: Vector3 = s["right"]
		var hw: float = float(s["half_width"])
		var lw: float = float(s["left_wall"])
		var rw: float = float(s["right_wall"])
		var flat_w: float = float(s["flat_plaza"])
		var arc: float = float(s["arc"])
		var stripe_band := (r % 5 == 0 or r % 5 == 1)
		var eff_curb := lerpf(curb_h, curb_h * 0.45, flat_w)
		var eff_crown := lerpf(crown_h, 0.0, flat_w)

		for c in range(cols):
			var lat := 0.0
			var oy := 0.0
			var vcol := path_col

			if c <= 3:
				# Left mountain flank (rising canyon wall OR rolling hillside down to mist sea)
				var wf := wing_fracs[c]
				lat = -hw - 1.35 - wf * wing_extent
				var wx_est := center.x + right.x * lat
				var wz_est := center.z + right.z * lat
				var macro_n := _fbm2(wx_est * 0.045, wz_est * 0.045, seed_val, 3)
				var ridge_n := _fbm2(wx_est * 0.11, wz_est * 0.11, seed_val + 97, 2)
				if lw > 0.01:
					var rise := lw * wing_rise_fracs[c]
					var strata := sin((center.y + rise) * 0.75 + macro_n * 2.4) * (0.45 + 0.65 * wf)
					oy = rise + macro_n * (2.2 + 3.4 * wf) + ridge_n * (0.9 + 1.4 * wf) + strata
					vcol = slope_col.lerp(cliff_col, clampf(0.35 + wing_rise_fracs[c] * 0.65, 0.0, 1.0))
					vcol = vcol.darkened(clampf(0.08 * (1.0 - strata * 0.5), -0.08, 0.16))
				else:
					var drop := -abyss_drop * wing_drop_fracs[c]
					# Terraced benches + rocky outcrops on the descending hillside
					var bench := sin(wf * PI * 3.0) * 1.15
					var outcrop := maxf(0.0, ridge_n) * (2.4 * wf)
					oy = drop + macro_n * (1.8 + 4.2 * wf) + bench + outcrop
					if c >= 2:
						vcol = slope_col.lerp(shoulder_col, 0.18)
					elif c == 1:
						vcol = slope_col.darkened(0.08 + maxf(0.0, -macro_n) * 0.10)
					else:
						vcol = cliff_col.darkened(0.08)
			elif c == 4:
				lat = -hw - 1.35
				oy = (lw * 0.04) if lw > 0.01 else (eff_curb * 0.25 - 0.18)
				vcol = shoulder_col.darkened(0.06)
			elif c == 5:
				lat = -hw - 0.50
				oy = eff_curb
				vcol = shoulder_col
			elif c == 6:
				lat = -hw + 0.12
				oy = 0.0
				vcol = path_col.darkened(0.04 if (r % 2 == 0) else 0.0)
			elif c == 7:
				lat = 0.0
				oy = eff_crown
				vcol = stripe_col if stripe_band else path_col
			elif c == 8:
				lat = hw - 0.12
				oy = 0.0
				vcol = path_col.darkened(0.04 if (r % 2 == 0) else 0.0)
			elif c == 9:
				lat = hw + 0.50
				oy = eff_curb
				vcol = shoulder_col
			elif c == 10:
				lat = hw + 1.35
				oy = (rw * 0.04) if rw > 0.01 else (eff_curb * 0.25 - 0.18)
				vcol = shoulder_col.darkened(0.06)
			else:
				# Right mountain flank (c in 11..14)
				var wi := 14 - c # 3 -> 0 (inner -> outer)
				var wf_r := wing_fracs[wi]
				lat = hw + 1.35 + wf_r * wing_extent
				var wx_r := center.x + right.x * lat
				var wz_r := center.z + right.z * lat
				var macro_nr := _fbm2(wx_r * 0.045, wz_r * 0.045, seed_val + 17, 3)
				var ridge_nr := _fbm2(wx_r * 0.11, wz_r * 0.11, seed_val + 131, 2)
				if rw > 0.01:
					var rise_r := rw * wing_rise_fracs[wi]
					var strata_r := sin((center.y + rise_r) * 0.75 + macro_nr * 2.4) * (0.45 + 0.65 * wf_r)
					oy = rise_r + macro_nr * (2.2 + 3.4 * wf_r) + ridge_nr * (0.9 + 1.4 * wf_r) + strata_r
					vcol = slope_col.lerp(cliff_col, clampf(0.35 + wing_rise_fracs[wi] * 0.65, 0.0, 1.0))
					vcol = vcol.darkened(clampf(0.08 * (1.0 - strata_r * 0.5), -0.08, 0.16))
				else:
					var drop_r := -abyss_drop * wing_drop_fracs[wi]
					var bench_r := sin(wf_r * PI * 3.0) * 1.15
					var outcrop_r := maxf(0.0, ridge_nr) * (2.4 * wf_r)
					oy = drop_r + macro_nr * (1.8 + 4.2 * wf_r) + bench_r + outcrop_r
					if wi >= 2:
						vcol = slope_col.lerp(shoulder_col, 0.18)
					elif wi == 1:
						vcol = slope_col.darkened(0.08 + maxf(0.0, -macro_nr) * 0.10)
					else:
						vcol = cliff_col.darkened(0.08)

			var v := center + right * lat + Vector3(0.0, oy, 0.0)
			var idx := r * cols + c
			grid_v[idx] = v
			grid_c[idx] = vcol
			grid_uv[idx] = Vector2(lat * 0.12, arc * 0.12)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_faces := PackedVector3Array()
	col_faces.resize((rows - 1) * (cols - 1) * 6)
	var f_ptr := 0

	for r in range(rows - 1):
		for c in range(cols - 1):
			var i00 := r * cols + c
			var i10 := r * cols + (c + 1)
			var i01 := (r + 1) * cols + c
			var i11 := (r + 1) * cols + (c + 1)

			var v00 := grid_v[i00]
			var v10 := grid_v[i10]
			var v01 := grid_v[i01]
			var v11 := grid_v[i11]

			# Upward winding: (v01 - v00) x (v10 - v00) points +Y when forward is -Z and right is +X.
			st.set_color(grid_c[i00]); st.set_uv(grid_uv[i00]); st.add_vertex(v00)
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(v01)
			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(v10)

			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(v10)
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(v01)
			st.set_color(grid_c[i11]); st.set_uv(grid_uv[i11]); st.add_vertex(v11)

			col_faces[f_ptr] = v00; col_faces[f_ptr + 1] = v01; col_faces[f_ptr + 2] = v10
			col_faces[f_ptr + 3] = v10; col_faces[f_ptr + 4] = v01; col_faces[f_ptr + 5] = v11
			f_ptr += 6

	var mat: Material = cfg.get("material", null)
	if mat == null:
		mat = make_terrain_shader_material(cfg)
	var phys_mat: PhysicsMaterial = cfg.get("physics_material", null)
	var built := _build_mesh_and_collider(parent, seg_name, st, col_faces, mat, phys_mat)
	built["samples"] = samples
	return built


## 2. Builds a dramatic 10m-24m sheer sculpted rock cliff wall with horizontal rock strata,
## jagged sculpted side buttresses, flush lower waiting terrace, and flush upper cliff-top
## landing deck + exact StaticBody3D collider.
static func build_sheer_cliff_face(
	parent: Node3D,
	bottom_center: Vector3,
	top_center: Vector3,
	width: float,
	depth: float,
	mat: Material,
	cfg: Dictionary = {}
) -> Dictionary:
	if parent == null:
		return {}

	var cliff_name := str(cfg.get("name", "SheerCliffFace"))
	var seed_val := int(cfg.get("seed", 3031))
	var lower_depth := maxf(3.0, float(cfg.get("lower_terrace_depth", 6.5)))
	var upper_depth := maxf(4.0, depth)
	var skirt_depth := maxf(10.0, float(cfg.get("skirt_depth", 26.0)))
	var buttress_w := maxf(3.0, float(cfg.get("buttress_width", 7.5)))
	var path_col: Color = cfg.get("path_color", Color(0.54, 0.50, 0.45))
	var shoulder_col: Color = cfg.get("shoulder_color", path_col.darkened(0.18))
	var cliff_col: Color = cfg.get("cliff_color", Color(0.36, 0.34, 0.32))
	var strata_col: Color = cfg.get("strata_color", cliff_col.lightened(0.16))

	var dir_xz := Vector3(top_center.x - bottom_center.x, 0.0, top_center.z - bottom_center.z)
	var horiz_run := dir_xz.length()
	if horiz_run < 0.05:
		dir_xz = Vector3.FORWARD
		horiz_run = 0.0
	else:
		dir_xz = dir_xz / horiz_run
	var right := dir_xz.cross(Vector3.UP).normalized()
	if right.length_squared() < 0.01:
		right = Vector3.RIGHT

	var hw := maxf(3.0, width * 0.5)
	var total_hw := hw + buttress_w
	var bot_y := bottom_center.y
	var top_y := maxf(bot_y + 2.0, top_center.y)
	var cliff_h := top_y - bot_y

	# Build a sheer sculpted cliff wall with ZERO coplanar horizontal decks at bot_y or top_y
	# (eliminates Z-fighting against the continuous build_full_mountain() heightfield!).
	# The cliff wall starts 0.35m BELOW bot_y and terminates 0.18m BELOW top_y, then tucks
	# cleanly into the mountain mass; the continuous mountain mesh provides the flat terraces
	# and SolidTopDeckCollider below provides invisible flush collision support at the lip.
	var nx := 22
	var profile: Array[Dictionary] = []

	var wall_bot_y := bot_y - 0.35
	var wall_top_y := maxf(wall_bot_y + 1.5, top_y - 0.18)
	var top_start_fwd := maxf(horiz_run, 1.2)

	# Buried lower foundation skirt (strictly below bot_y -> zero Z-fighting with lower plateau)
	profile.append({"fwd": -1.4, "y": bot_y - skirt_depth, "kind": "skirt"})
	profile.append({"fwd": -0.35, "y": bot_y - 2.6, "kind": "skirt"})
	profile.append({"fwd": 0.0, "y": wall_bot_y, "kind": "cliff", "v": 0.0})

	# Sheer cliff wall (12 vertical strata rows rising cleanly from wall_bot_y to wall_top_y)
	var wall_rows := 12
	for wr in range(1, wall_rows):
		var v := float(wr) / float(wall_rows)
		profile.append({
			"fwd": lerpf(0.0, top_start_fwd, v),
			"y": lerpf(wall_bot_y, wall_top_y, v),
			"kind": "cliff",
			"v": v,
		})

	# Clean recessed top lip (0.18m below top_y) & beveled back-tuck into mountain mass
	# (strictly below top_y -> zero Z-fighting with upper plateau!)
	profile.append({"fwd": top_start_fwd, "y": wall_top_y, "kind": "cliff", "v": 1.0})
	profile.append({"fwd": top_start_fwd + 1.6, "y": top_y - 0.95, "kind": "skirt"})
	profile.append({"fwd": top_start_fwd + 4.8, "y": bot_y - skirt_depth, "kind": "skirt"})

	var rows := profile.size()
	var cols := nx + 1
	var grid_v: Array[Vector3] = []
	var grid_c: Array[Color] = []
	var grid_uv: Array[Vector2] = []
	grid_v.resize(rows * cols)
	grid_c.resize(rows * cols)
	grid_uv.resize(rows * cols)

	for r in range(rows):
		var pr: Dictionary = profile[r]
		var fwd_d := float(pr["fwd"])
		var py := float(pr["y"])
		var kind := str(pr["kind"])
		var wall_v := float(pr.get("v", 0.0))

		for c in range(cols):
			var u := float(c) / float(nx)
			var lat := lerpf(-total_hw, total_hw, u)
			var abs_lat := absf(lat)
			var in_buttress := abs_lat > hw
			var buttress_t := clampf((abs_lat - hw) / maxf(0.1, buttress_w), 0.0, 1.0)

			var wx_base := bottom_center.x + dir_xz.x * fwd_d + right.x * lat
			var wz_base := bottom_center.z + dir_xz.z * fwd_d + right.z * lat
			var n1 := _fbm2(wx_base * 0.14 + py * 0.07, wz_base * 0.14 - py * 0.05, seed_val, 3)
			var strata := sin(py * 1.15 + n1 * 2.2)

			var local_fwd := fwd_d
			var local_y := py
			var vcol := cliff_col

			if kind == "cliff":
				# Horizontal rock strata ledges + bolder forward crags on side buttresses.
				var edge_bell := sin(wall_v * PI)
				var face_relief := (strata * 0.32 + n1 * 0.55) * edge_bell
				if in_buttress:
					# Dramatic jutting buttresses flanking the sheer wall, clamped below wall_top_y
					local_fwd -= buttress_t * (2.6 + 1.4 * absf(n1)) * edge_bell
					local_y = minf(wall_top_y, local_y + n1 * 0.9 * buttress_t * edge_bell)
					vcol = cliff_col.darkened(0.10 * buttress_t)
				else:
					local_fwd += face_relief
					vcol = cliff_col.lerp(strata_col, clampf(0.5 + strata * 0.4, 0.0, 1.0))
			else:
				# Buried skirts flare into the mountain mass, clamped strictly below wall_top_y
				local_y = minf(wall_top_y - 0.4, local_y + n1 * 1.2)
				if in_buttress:
					local_y -= buttress_t * 5.0
				vcol = cliff_col.darkened(0.14)

			# Pure cliff rock mask (alpha = 0.0) so triplanar cliff PBR textures blend cleanly
			vcol.a = 0.0

			var pos := Vector3(
				bottom_center.x + dir_xz.x * local_fwd + right.x * lat,
				local_y,
				bottom_center.z + dir_xz.z * local_fwd + right.z * lat
			)
			var idx := r * cols + c
			grid_v[idx] = pos
			grid_c[idx] = vcol
			grid_uv[idx] = Vector2(lat * 0.14, (fwd_d + py) * 0.14)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_faces := PackedVector3Array()
	col_faces.resize((rows - 1) * (cols - 1) * 6)
	var f_ptr := 0

	for r in range(rows - 1):
		for c in range(cols - 1):
			var i00 := r * cols + c
			var i10 := r * cols + (c + 1)
			var i01 := (r + 1) * cols + c
			var i11 := (r + 1) * cols + (c + 1)

			var v00 := grid_v[i00]
			var v10 := grid_v[i10]
			var v01 := grid_v[i01]
			var v11 := grid_v[i11]

			st.set_color(grid_c[i00]); st.set_uv(grid_uv[i00]); st.add_vertex(v00)
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(v01)
			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(v10)

			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(v10)
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(v01)
			st.set_color(grid_c[i11]); st.set_uv(grid_uv[i11]); st.add_vertex(v11)

			col_faces[f_ptr] = v00; col_faces[f_ptr + 1] = v01; col_faces[f_ptr + 2] = v10
			col_faces[f_ptr + 3] = v10; col_faces[f_ptr + 4] = v01; col_faces[f_ptr + 5] = v11
			f_ptr += 6

	var use_mat := mat if mat != null else make_terrain_shader_material(cfg)
	var phys_mat: PhysicsMaterial = cfg.get("physics_material", null)
	var built := _build_mesh_and_collider(parent, cliff_name, st, col_faces, use_mat, phys_mat)

	# Solid 1.6m-thick top deck backing collider flush beneath top_y (ZERO top bar above top_y).
	var body: StaticBody3D = built.get("body", null)
	if body != null:
		var deck_thickness := maxf(1.6, float(cfg.get("top_deck_thickness", 1.6)))
		var deck_center_fwd := top_start_fwd + upper_depth * 0.5
		var deck_center := Vector3(
			bottom_center.x + dir_xz.x * deck_center_fwd,
			top_y - deck_thickness * 0.5,
			bottom_center.z + dir_xz.z * deck_center_fwd
		)
		var deck_col := CollisionShape3D.new()
		deck_col.name = "SolidTopDeckCollider"
		var deck_box := BoxShape3D.new()
		deck_box.size = Vector3(hw * 2.0, deck_thickness, upper_depth)
		deck_col.shape = deck_box
		var deck_basis := Basis(right, Vector3.UP, -dir_xz).orthonormalized()
		deck_col.transform = Transform3D(deck_basis, deck_center)
		body.add_child(deck_col)

	built["bottom_center"] = bottom_center
	built["top_center"] = top_center
	built["cliff_height"] = cliff_h
	return built


## 3. Builds a full 3D sculpted rocky mesa/plateau (flat walkable top + tapered sculpted
## rock cliff sides extending down skirt_depth meters into the valley/mist!) + exact collider.
static func build_terrace_plateau(
	parent: Node3D,
	center: Vector3,
	radius_x: float,
	radius_z: float,
	skirt_depth: float,
	mat: Material,
	cfg: Dictionary = {}
) -> Dictionary:
	if parent == null:
		return {}

	var plat_name := str(cfg.get("name", "TerracePlateau"))
	var seed_val := int(cfg.get("seed", 5119))
	var segs := clampi(int(cfg.get("segments", 32)), 12, 64)
	var skirt_rings := clampi(int(cfg.get("skirt_rings", 8)), 4, 16)
	var edge_rough := clampf(float(cfg.get("edge_roughness", 0.05)), 0.0, 0.22)
	var base_flare := clampf(float(cfg.get("base_flare", 1.55)), 1.05, 2.4)
	var rx := maxf(2.0, radius_x)
	var rz := maxf(2.0, radius_z)
	var depth := maxf(4.0, skirt_depth)

	var top_col: Color = cfg.get("path_color", cfg.get("top_color", Color(0.56, 0.52, 0.46)))
	var rim_col: Color = cfg.get("shoulder_color", top_col.darkened(0.18))
	var cliff_col: Color = cfg.get("cliff_color", Color(0.34, 0.32, 0.30))
	var slope_col: Color = cfg.get("slope_color", cliff_col.lightened(0.14))

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_faces := PackedVector3Array()

	# Precompute rim profile around the ellipse.
	var rim_pts: Array[Vector2] = []
	rim_pts.resize(segs)
	for i in range(segs):
		var ang := (float(i) / float(segs)) * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		var rim_n := _fbm2(ca * 2.2 + center.x * 0.05, sa * 2.2 + center.z * 0.05, seed_val, 2)
		var r_mult := 1.0 + rim_n * edge_rough
		rim_pts[i] = Vector2(ca * rx * r_mult, sa * rz * r_mult)

	# Flat walkable top fan (exact center.y for smooth gameplay).
	var top_center_v := center
	var top_center_uv := Vector2(center.x * 0.12, center.z * 0.12)
	for i in range(segs):
		var j := (i + 1) % segs
		var pa := rim_pts[i]
		var pb := rim_pts[j]
		var va := Vector3(center.x + pa.x, center.y, center.z + pa.y)
		var vb := Vector3(center.x + pb.x, center.y, center.z + pb.y)
		var uva := Vector2(va.x * 0.12, va.z * 0.12)
		var uvb := Vector2(vb.x * 0.12, vb.z * 0.12)

		# Upward normal (+Y)
		st.set_color(top_col); st.set_uv(top_center_uv); st.add_vertex(top_center_v)
		st.set_color(top_col); st.set_uv(uva); st.add_vertex(va)
		st.set_color(top_col); st.set_uv(uvb); st.add_vertex(vb)

		col_faces.append(top_center_v)
		col_faces.append(va)
		col_faces.append(vb)

	# Tapered sculpted rock cliff skirt descending down skirt_depth meters.
	var ring_verts: Array[Vector3] = []
	var ring_cols: Array[Color] = []
	var ring_uvs: Array[Vector2] = []
	var total_rings := skirt_rings + 1
	ring_verts.resize(total_rings * segs)
	ring_cols.resize(total_rings * segs)
	ring_uvs.resize(total_rings * segs)

	for r in range(total_rings):
		var v := float(r) / float(skirt_rings)
		var y_drop := -pow(v, 1.12) * depth
		var flare := lerpf(1.0, base_flare, pow(v, 0.85))
		var strata := sin(v * PI * 5.0) * 0.055 * sin(v * PI)

		for i in range(segs):
			var p2 := rim_pts[i]
			var crag := 0.0
			if r > 0:
				var n_c := _fbm2(p2.x * 0.14 + float(r) * 0.37, p2.y * 0.14 - float(r) * 0.29, seed_val + 53, 3)
				crag = n_c * 0.18 * sin(v * PI)
			var scale_r := flare + strata + crag
			var wx := center.x + p2.x * scale_r
			var wz := center.z + p2.y * scale_r
			var wy := center.y + y_drop
			var col_r := rim_col if r == 0 else cliff_col.lerp(slope_col, clampf(0.45 + strata * 4.0, 0.0, 1.0)).darkened(v * 0.18)

			var idx := r * segs + i
			ring_verts[idx] = Vector3(wx, wy, wz)
			ring_cols[idx] = col_r
			ring_uvs[idx] = Vector2((float(i) / float(segs)) * 6.0, v * depth * 0.14)

	for r in range(skirt_rings):
		for i in range(segs):
			var j := (i + 1) % segs
			var i00 := r * segs + i
			var i10 := r * segs + j
			var i01 := (r + 1) * segs + i
			var i11 := (r + 1) * segs + j

			var v00 := ring_verts[i00]
			var v10 := ring_verts[i10]
			var v01 := ring_verts[i01]
			var v11 := ring_verts[i11]

			# Outward-facing normal
			st.set_color(ring_cols[i00]); st.set_uv(ring_uvs[i00]); st.add_vertex(v00)
			st.set_color(ring_cols[i01]); st.set_uv(ring_uvs[i01]); st.add_vertex(v01)
			st.set_color(ring_cols[i10]); st.set_uv(ring_uvs[i10]); st.add_vertex(v10)

			st.set_color(ring_cols[i10]); st.set_uv(ring_uvs[i10]); st.add_vertex(v10)
			st.set_color(ring_cols[i01]); st.set_uv(ring_uvs[i01]); st.add_vertex(v01)
			st.set_color(ring_cols[i11]); st.set_uv(ring_uvs[i11]); st.add_vertex(v11)

			col_faces.append(v00); col_faces.append(v01); col_faces.append(v10)
			col_faces.append(v10); col_faces.append(v01); col_faces.append(v11)

	var use_mat := mat if mat != null else make_terrain_shader_material(cfg)
	var phys_mat: PhysicsMaterial = cfg.get("physics_material", null)
	var built := _build_mesh_and_collider(parent, plat_name, st, col_faces, use_mat, phys_mat)
	built["center"] = center
	built["radius_x"] = rx
	built["radius_z"] = rz
	return built


## 4. Builds a dramatic 360-degree ring of distant sculpted mountain peaks & ridges
## rising out of the low mist sea so the world feels vast from every camera angle.
static func build_surrounding_mountain_ring(
	parent: Node3D,
	bounds_center: Vector3,
	bounds_radius: float,
	base_y: float,
	peak_height: float,
	mat: Material,
	seed_val: int = 101
) -> MeshInstance3D:
	if parent == null:
		return null

	var segs := 72
	var radial_rings := 6
	var r_inner := maxf(40.0, bounds_radius)
	var r_outer := r_inner * 2.15
	var max_h := maxf(20.0, peak_height)

	var base_col := Color(0.24, 0.27, 0.30)
	var mid_col := Color(0.38, 0.39, 0.42)
	var peak_col := Color(0.76, 0.78, 0.82)

	var grid_v: Array[Vector3] = []
	var grid_c: Array[Color] = []
	var grid_uv: Array[Vector2] = []
	grid_v.resize((radial_rings + 1) * segs)
	grid_c.resize((radial_rings + 1) * segs)
	grid_uv.resize((radial_rings + 1) * segs)

	for r in range(radial_rings + 1):
		var v := float(r) / float(radial_rings)
		var rad := lerpf(r_inner, r_outer, v)
		# Bell-shaped ridge envelope: starts low in mist at inner edge, peaks around 55%, descends at outer edge
		var env := pow(sin(v * PI), 1.15)
		for i in range(segs):
			var u := float(i) / float(segs)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var wx := bounds_center.x + ca * rad
			var wz := bounds_center.z + sa * rad

			# Ridged multi-octave noise for dramatic alpine/mesa peaks
			var n1 := 1.0 - absf(_fbm2(ca * 3.8 + v * 1.4, sa * 3.8 - v * 1.1, seed_val, 3))
			var n2 := 1.0 - absf(_fbm2(ca * 8.5 - v * 2.2, sa * 8.5 + v * 2.5, seed_val + 77, 2))
			var peak_factor := clampf(pow(n1, 1.7) * 0.75 + pow(n2, 2.0) * 0.35, 0.0, 1.15)
			var h := env * max_h * peak_factor
			var wy := base_y + h

			var h_norm := clampf(h / max_h, 0.0, 1.0)
			var col := base_col.lerp(mid_col, clampf(h_norm * 1.6, 0.0, 1.0))
			if h_norm > 0.62:
				col = col.lerp(peak_col, clampf((h_norm - 0.62) / 0.38, 0.0, 1.0))

			var idx := r * segs + i
			grid_v[idx] = Vector3(wx, wy, wz)
			grid_c[idx] = col
			grid_uv[idx] = Vector2(u * 18.0, v * 6.0)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in range(radial_rings):
		for i in range(segs):
			var j := (i + 1) % segs
			var i00 := r * segs + i
			var i10 := r * segs + j
			var i01 := (r + 1) * segs + i
			var i11 := (r + 1) * segs + j

			st.set_color(grid_c[i00]); st.set_uv(grid_uv[i00]); st.add_vertex(grid_v[i00])
			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(grid_v[i10])
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(grid_v[i01])

			st.set_color(grid_c[i10]); st.set_uv(grid_uv[i10]); st.add_vertex(grid_v[i10])
			st.set_color(grid_c[i11]); st.set_uv(grid_uv[i11]); st.add_vertex(grid_v[i11])
			st.set_color(grid_c[i01]); st.set_uv(grid_uv[i01]); st.add_vertex(grid_v[i01])

	st.index()
	st.generate_normals()
	var mesh := st.commit()
	var use_mat := mat if mat != null else make_terrain_shader_material({"terrain_pattern": 0, "roughness": 0.92})
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, use_mat)

	var mi := MeshInstance3D.new()
	mi.name = "SurroundingMountainRing"
	mi.mesh = mesh
	mi.material_override = use_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
