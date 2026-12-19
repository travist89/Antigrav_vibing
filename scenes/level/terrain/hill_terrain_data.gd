extends RefCounted

## Single source of truth for procedural hill geometry, spine queries,
## height/normal sampling, and main-path boundary checks.

var seed_value: int = 0
var start_pos: Vector3 = Vector3(0.0, 0.0, -5.0)
var summit_pos: Vector3 = Vector3(0.0, 76.0, -177.0)
var total_length_z: float = 172.0
var summit_height: float = 76.0

## Array of { "center": Vector3, "width": float, "length": float, "progress": float, "stage": int }
var stage_terraces: Array[Dictionary] = []

## Array of { "z_start": float, "z_end": float, "y": float, "half_width": float }
var bridge_gaps: Array[Dictionary] = []

var grid_cols: int = 0
var grid_rows: int = 0
var z_min: float = -177.0
var z_max: float = -5.0
var x_half_extent: float = 42.0

## Row-major arrays of size grid_rows * grid_cols.
## Row 0 corresponds to z_max (start_pos.z), row (grid_rows - 1) corresponds to z_min (summit_pos.z).
## Col 0 corresponds to -x_half_extent, col (grid_cols - 1) corresponds to +x_half_extent.
var heights: PackedFloat32Array = PackedFloat32Array()
var normals: PackedVector3Array = PackedVector3Array()

## Per-row spine metadata of size grid_rows.
var path_half_widths: PackedFloat32Array = PackedFloat32Array()
var path_center_xs: PackedFloat32Array = PackedFloat32Array()


func get_progress_at_z(z: float) -> float:
	if not is_finite(z):
		return 0.0
	return clampf((start_pos.z - z) / maxf(1.0, start_pos.z - summit_pos.z), 0.0, 1.0)


func get_path_spine_at_z(z: float) -> Dictionary:
	if not is_finite(z) or grid_rows < 2 or path_center_xs.size() < grid_rows or path_half_widths.size() < grid_rows:
		return {
			"center_x": 0.0,
			"half_width": 5.0,
			"surface_y": 0.0,
			"slope_deg": 0.0,
		}

	var v := clampf((z_max - z) / maxf(0.001, z_max - z_min), 0.0, 1.0)
	var fz := v * float(grid_rows - 1)
	var r0 := mini(int(floor(fz)), grid_rows - 2)
	var tz := clampf(fz - float(r0), 0.0, 1.0)

	var cx := lerpf(path_center_xs[r0], path_center_xs[r0 + 1], tz)
	var hw := lerpf(path_half_widths[r0], path_half_widths[r0 + 1], tz)

	var sample_center := sample_height_and_normal(cx, clampf(z, z_min, z_max))
	var surface_y := float(sample_center.get("y", 0.0))

	var z_ahead := clampf(z - 0.8, z_min, z_max)
	var z_behind := clampf(z + 0.8, z_min, z_max)
	var dz_span := maxf(0.05, z_behind - z_ahead)
	var y_ahead := float(sample_height_and_normal(cx, z_ahead).get("y", surface_y))
	var y_behind := float(sample_height_and_normal(cx, z_behind).get("y", surface_y))
	var slope_deg := rad_to_deg(atan2(y_ahead - y_behind, dz_span))
	if not is_finite(slope_deg):
		slope_deg = 0.0

	return {
		"center_x": cx,
		"half_width": hw,
		"surface_y": surface_y,
		"slope_deg": slope_deg,
	}


func sample_height_and_normal(x: float, z: float) -> Dictionary:
	if (
		not is_finite(x)
		or not is_finite(z)
		or grid_cols < 2
		or grid_rows < 2
		or heights.size() < grid_cols * grid_rows
	):
		return {
			"y": 0.0,
			"normal": Vector3.UP,
			"in_bounds": false,
		}

	var in_bounds := (
		x >= -x_half_extent
		and x <= x_half_extent
		and z >= z_min
		and z <= z_max
	)

	var u := clampf((x + x_half_extent) / maxf(0.001, 2.0 * x_half_extent), 0.0, 1.0)
	var v := clampf((z_max - z) / maxf(0.001, z_max - z_min), 0.0, 1.0)
	var fx := u * float(grid_cols - 1)
	var fz := v * float(grid_rows - 1)

	var c0 := mini(int(floor(fx)), grid_cols - 2)
	var r0 := mini(int(floor(fz)), grid_rows - 2)
	var c1 := c0 + 1
	var r1 := r0 + 1
	var tx := clampf(fx - float(c0), 0.0, 1.0)
	var tz := clampf(fz - float(r0), 0.0, 1.0)

	var i00 := r0 * grid_cols + c0
	var i01 := r0 * grid_cols + c1
	var i10 := r1 * grid_cols + c0
	var i11 := r1 * grid_cols + c1

	var h0 := lerpf(heights[i00], heights[i01], tx)
	var h1 := lerpf(heights[i10], heights[i11], tx)
	var y := lerpf(h0, h1, tz)
	if not is_finite(y):
		y = 0.0

	var normal := Vector3.UP
	if normals.size() >= grid_cols * grid_rows:
		var n0 := normals[i00].lerp(normals[i01], tx)
		var n1 := normals[i10].lerp(normals[i11], tx)
		var n_blend := n0.lerp(n1, tz)
		if n_blend.is_finite() and n_blend.length_squared() > 0.000001:
			normal = n_blend.normalized()

	return {
		"y": y,
		"normal": normal,
		"in_bounds": in_bounds,
	}


func is_on_main_path(world_pos: Vector3, lateral_grace: float = 1.6, drop_grace: float = 2.6) -> bool:
	if not world_pos.is_finite():
		return false

	# StartPad safe zone: y = 0.0, z in [-5.0, +7.0], x in [-7.0, +7.0]
	if (
		world_pos.z >= -5.5
		and world_pos.z <= 7.2
		and absf(world_pos.x) <= 7.2
		and world_pos.y >= -1.2
	):
		return true

	# SummitPad safe zone
	if (
		world_pos.z <= summit_pos.z + 0.5
		and world_pos.z >= summit_pos.z - 14.0
		and absf(world_pos.x - summit_pos.x) <= 7.5
		and world_pos.y >= summit_pos.y - 2.5
	):
		return true

	var spine := get_path_spine_at_z(world_pos.z)
	var spine_cx := float(spine.get("center_x", 0.0))
	var spine_hw := float(spine.get("half_width", 5.0))

	# Active bridge_gaps corridor: inside the chasm span, the bridge itself is the only valid path.
	for gap in bridge_gaps:
		var gz_a := float(gap.get("z_start", 0.0))
		var gz_b := float(gap.get("z_end", 0.0))
		var z_hi := maxf(gz_a, gz_b)
		var z_lo := minf(gz_a, gz_b)
		if world_pos.z <= z_hi - 0.35 and world_pos.z >= z_lo + 0.35:
			var gap_hw := maxf(3.6, float(gap.get("half_width", 3.6)))
			var gap_y := float(gap.get("y", 0.0))
			return absf(world_pos.x - spine_cx) <= gap_hw and world_pos.y >= gap_y - 2.6

	var sample := sample_height_and_normal(world_pos.x, world_pos.z)
	if not bool(sample.get("in_bounds", false)):
		return false

	var surf_y := float(sample.get("y", 0.0))
	return (
		absf(world_pos.x - spine_cx) <= (spine_hw + lateral_grace)
		and world_pos.y >= (surf_y - drop_grace)
	)
