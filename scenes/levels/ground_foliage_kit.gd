class_name GroundFoliageKit
extends RefCounted

## Living Foreground Ground Cover Kit (Godot 4.6.1 Forward+).
## Populates 2,800-3,800 GPU-instanced wind-swaying grass tufts, wildflowers,
## arching ferns, and static trail-edge pebble clusters tightly grounded onto
## any FullMountainData heightfield at near-zero FPS cost.

const FOLIAGE_WIND_SHADER := preload("res://scenes/levels/foliage_wind.gdshader")

static var _grass_mesh_cache: ArrayMesh = null
static var _flower_mesh_cache: ArrayMesh = null
static var _fern_mesh_cache: ArrayMesh = null
static var _pebble_mesh_cache: ArrayMesh = null


## Populates foreground ground cover along the trail shoulders and near hillsides
## of a FullMountainData heightfield. Returns the container Node3D added to `parent`.
static func populate_foreground_ground_cover(
	parent: Node3D,
	mountain_data,
	theme_id: String,
	rng: RandomNumberGenerator = null
) -> Node3D:
	var root := Node3D.new()
	root.name = "ForegroundGroundCover"
	if parent != null:
		parent.add_child(root)
	if mountain_data == null:
		return root

	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.seed = hash("ground_foliage_" + theme_id) ^ 0x5f3759df

	var preset := _get_theme_preset(theme_id)
	var samples: Array = []
	if mountain_data.has_method("get_samples"):
		samples = mountain_data.get_samples()
	var has_path_mask: bool = mountain_data.has_method("eval_path_mask")

	var b_min: Vector2 = mountain_data.bounds_min
	var b_max: Vector2 = mountain_data.bounds_max

	# 1. Grass tufts (trail shoulders + foreground hillside sweep)
	var grass_target: int = int(preset["grass_count"])
	var grass_xforms: Array[Transform3D] = []
	var grass_colors: Array[Color] = []
	var grass_custom: Array[Color] = []
	_scatter_grass(
		mountain_data, samples, has_path_mask, b_min, b_max, preset, rng,
		grass_target, grass_xforms, grass_colors, grass_custom
	)
	if not grass_xforms.is_empty():
		var grass_mat := _make_foliage_material(preset, false, false)
		var grass_mmi := _build_multimesh_node(
			"GrassTuftsMultiMesh", _get_grass_tuft_mesh(), grass_mat,
			grass_xforms, grass_colors, grass_custom, 95.0, 18.0
		)
		root.add_child(grass_mmi)

	# 2. Wildflowers / California Poppies (organic painterly shoulder patches)
	var flower_target: int = int(preset["flower_count"])
	var flower_xforms: Array[Transform3D] = []
	var flower_colors: Array[Color] = []
	var flower_custom: Array[Color] = []
	_scatter_wildflowers(
		mountain_data, samples, has_path_mask, b_min, b_max, preset, rng,
		flower_target, flower_xforms, flower_colors, flower_custom
	)
	if not flower_xforms.is_empty():
		var flower_mat := _make_foliage_material(preset, true, false)
		var flower_mmi := _build_multimesh_node(
			"WildflowersMultiMesh", _get_wildflower_mesh(), flower_mat,
			flower_xforms, flower_colors, flower_custom, 90.0, 16.0
		)
		root.add_child(flower_mmi)

	# 3. Arching Ferns / Broadleaf Clusters
	var fern_target: int = int(preset["fern_count"])
	var fern_xforms: Array[Transform3D] = []
	var fern_colors: Array[Color] = []
	var fern_custom: Array[Color] = []
	_scatter_ferns(
		mountain_data, samples, has_path_mask, b_min, b_max, preset, rng,
		fern_target, fern_xforms, fern_colors, fern_custom
	)
	if not fern_xforms.is_empty():
		var fern_mat := _make_foliage_material(preset, false, true)
		var fern_mmi := _build_multimesh_node(
			"FernClustersMultiMesh", _get_fern_mesh(), fern_mat,
			fern_xforms, fern_colors, fern_custom, 95.0, 18.0
		)
		root.add_child(fern_mmi)

	# 4. Trail-Edge Pebbles / Cobble Stones (static non-swaying material)
	var pebble_target: int = int(preset["pebble_count"])
	var pebble_xforms: Array[Transform3D] = []
	var pebble_colors: Array[Color] = []
	var pebble_custom: Array[Color] = []
	_scatter_pebbles(
		mountain_data, samples, has_path_mask, b_min, b_max, preset, rng,
		pebble_target, pebble_xforms, pebble_colors
	)
	if not pebble_xforms.is_empty():
		var pebble_mat := _make_pebble_material(preset)
		var pebble_mmi := _build_multimesh_node(
			"TrailEdgePebblesMultiMesh", _get_pebble_cluster_mesh(), pebble_mat,
			pebble_xforms, pebble_colors, pebble_custom, 85.0, 14.0
		)
		root.add_child(pebble_mmi)

	return root


# =============================================================================
# SCATTERING PASSES (STRICT SURFACE GROUNDING + TRAIL-SHOULDER FOCUS)
# =============================================================================

static func _scatter_grass(
	mountain_data,
	samples: Array,
	has_path_mask: bool,
	b_min: Vector2,
	b_max: Vector2,
	preset: Dictionary,
	rng: RandomNumberGenerator,
	target_count: int,
	out_xforms: Array[Transform3D],
	out_colors: Array[Color],
	out_custom: Array[Color]
) -> void:
	var max_attempts: int = target_count * 6
	var placed: int = 0
	var s_min: float = float(preset["grass_scale_min"])
	var s_max: float = float(preset["grass_scale_max"])

	for _i in range(max_attempts):
		if placed >= target_count:
			break
		var cand := _pick_candidate_xz(samples, b_min, b_max, rng, -0.35, 32.0, 1.55)
		var x: float = cand.x
		var z: float = cand.y
		var trail_hw: float = cand.z
		if not _is_valid_foliage_spot(mountain_data, has_path_mask, b_min, b_max, x, z, trail_hw, 0.60, 0.88):
			continue

		var n: Vector3 = mountain_data.eval_normal(x, z)
		if n.y < 0.72:
			continue
		var y: float = mountain_data.eval_y(x, z)
		if y < -24.0:
			continue

		var sc_xz := rng.randf_range(s_min, s_max)
		var sc_y := sc_xz * rng.randf_range(0.82, 1.32)
		var basis := _aligned_basis(n, 0.35, rng.randf_range(0.0, TAU), Vector3(sc_xz, sc_y, sc_xz))
		out_xforms.append(Transform3D(basis, Vector3(x, y - 0.04, z)))

		var tint := Color(
			rng.randf_range(0.86, 1.14),
			rng.randf_range(0.90, 1.12),
			rng.randf_range(0.84, 1.08),
			1.0
		)
		out_colors.append(tint)
		out_custom.append(Color(
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.75, 1.30),
			rng.randf(),
			rng.randf()
		))
		placed += 1


static func _scatter_wildflowers(
	mountain_data,
	samples: Array,
	has_path_mask: bool,
	b_min: Vector2,
	b_max: Vector2,
	preset: Dictionary,
	rng: RandomNumberGenerator,
	target_count: int,
	out_xforms: Array[Transform3D],
	out_colors: Array[Color],
	out_custom: Array[Color]
) -> void:
	var palette: Array = preset["flower_palette"]
	if palette.is_empty():
		return
	var placed: int = 0
	var max_clusters: int = maxi(40, target_count * 2)

	for _c in range(max_clusters):
		if placed >= target_count:
			break
		var center_cand := _pick_candidate_xz(samples, b_min, b_max, rng, 0.0, 24.0, 1.65)
		var cx: float = center_cand.x
		var cz: float = center_cand.y
		var trail_hw: float = center_cand.z
		if not _is_valid_foliage_spot(mountain_data, has_path_mask, b_min, b_max, cx, cz, trail_hw, 0.55, 0.85):
			continue

		var patch_col: Color = palette[rng.randi() % palette.size()]
		var cluster_n: int = rng.randi_range(3, 6)
		for _k in range(cluster_n):
			if placed >= target_count:
				break
			var ang := rng.randf_range(0.0, TAU)
			var rad := rng.randf_range(0.25, 2.3)
			var x := cx + cos(ang) * rad
			var z := cz + sin(ang) * rad
			if not _is_valid_foliage_spot(mountain_data, has_path_mask, b_min, b_max, x, z, trail_hw, 0.55, 0.85):
				continue
			var n: Vector3 = mountain_data.eval_normal(x, z)
			if n.y < 0.74:
				continue
			var y: float = mountain_data.eval_y(x, z)
			if y < -24.0:
				continue

			var sc := rng.randf_range(0.78, 1.28)
			var basis := _aligned_basis(n, 0.25, rng.randf_range(0.0, TAU), Vector3(sc, sc * rng.randf_range(0.88, 1.18), sc))
			out_xforms.append(Transform3D(basis, Vector3(x, y - 0.04, z)))

			var varied := Color(
				clampf(patch_col.r * rng.randf_range(0.92, 1.08), 0.0, 1.0),
				clampf(patch_col.g * rng.randf_range(0.92, 1.08), 0.0, 1.0),
				clampf(patch_col.b * rng.randf_range(0.92, 1.08), 0.0, 1.0),
				1.0
			)
			out_colors.append(varied)
			out_custom.append(Color(
				rng.randf_range(0.0, TAU),
				rng.randf_range(0.85, 1.35),
				rng.randf(),
				rng.randf()
			))
			placed += 1


static func _scatter_ferns(
	mountain_data,
	samples: Array,
	has_path_mask: bool,
	b_min: Vector2,
	b_max: Vector2,
	preset: Dictionary,
	rng: RandomNumberGenerator,
	target_count: int,
	out_xforms: Array[Transform3D],
	out_colors: Array[Color],
	out_custom: Array[Color]
) -> void:
	var max_attempts: int = target_count * 6
	var placed: int = 0
	var s_min: float = float(preset["fern_scale_min"])
	var s_max: float = float(preset["fern_scale_max"])

	for _i in range(max_attempts):
		if placed >= target_count:
			break
		var cand := _pick_candidate_xz(samples, b_min, b_max, rng, 0.5, 28.0, 1.45)
		var x: float = cand.x
		var z: float = cand.y
		var trail_hw: float = cand.z
		if not _is_valid_foliage_spot(mountain_data, has_path_mask, b_min, b_max, x, z, trail_hw, 0.40, 0.80):
			continue

		var n: Vector3 = mountain_data.eval_normal(x, z)
		if n.y < 0.72:
			continue
		var y: float = mountain_data.eval_y(x, z)
		if y < -24.0:
			continue

		var sc := rng.randf_range(s_min, s_max)
		var basis := _aligned_basis(n, 0.45, rng.randf_range(0.0, TAU), Vector3(sc, sc * rng.randf_range(0.85, 1.22), sc))
		out_xforms.append(Transform3D(basis, Vector3(x, y - 0.04, z)))

		var tint := Color(
			rng.randf_range(0.84, 1.10),
			rng.randf_range(0.88, 1.12),
			rng.randf_range(0.82, 1.06),
			1.0
		)
		out_colors.append(tint)
		out_custom.append(Color(
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.65, 1.15),
			rng.randf(),
			rng.randf()
		))
		placed += 1


static func _scatter_pebbles(
	mountain_data,
	samples: Array,
	has_path_mask: bool,
	b_min: Vector2,
	b_max: Vector2,
	preset: Dictionary,
	rng: RandomNumberGenerator,
	target_count: int,
	out_xforms: Array[Transform3D],
	out_colors: Array[Color]
) -> void:
	var max_attempts: int = target_count * 7
	var placed: int = 0
	var rock_a: Color = preset["pebble_color_a"]
	var rock_b: Color = preset["pebble_color_b"]

	for _i in range(max_attempts):
		if placed >= target_count:
			break
		# Tightly hug the exact trail shoulder where walkable trail meets the slope!
		var cand := _pick_candidate_xz(samples, b_min, b_max, rng, -0.40, 2.8, 1.30)
		var x: float = cand.x
		var z: float = cand.y
		var trail_hw: float = cand.z
		if not _is_valid_foliage_spot(mountain_data, has_path_mask, b_min, b_max, x, z, trail_hw, 0.55, 0.96):
			continue

		var n: Vector3 = mountain_data.eval_normal(x, z)
		if n.y < 0.72:
			continue
		var y: float = mountain_data.eval_y(x, z)
		if y < -24.0:
			continue

		var sc_xz := rng.randf_range(0.65, 1.45)
		var sc_y := sc_xz * rng.randf_range(0.55, 0.92)
		var basis := _aligned_basis(n, 0.80, rng.randf_range(0.0, TAU), Vector3(sc_xz, sc_y, sc_xz * rng.randf_range(0.80, 1.25)))
		out_xforms.append(Transform3D(basis, Vector3(x, y - 0.04, z)))

		var base_c := rock_a.lerp(rock_b, rng.randf())
		var shade := rng.randf_range(0.84, 1.14)
		out_colors.append(Color(
			clampf(base_c.r * shade, 0.0, 1.0),
			clampf(base_c.g * shade, 0.0, 1.0),
			clampf(base_c.b * shade, 0.0, 1.0),
			1.0
		))
		placed += 1


## Picks a candidate (x, z, trail_half_w) relative to the mountain's trail samples,
## or falls back to heightfield bounds if no samples are present.
static func _pick_candidate_xz(
	samples: Array,
	b_min: Vector2,
	b_max: Vector2,
	rng: RandomNumberGenerator,
	min_shoulder_offset: float,
	max_shoulder_offset: float,
	bias_power: float
) -> Vector3:
	if not samples.is_empty():
		var s: Dictionary = samples[rng.randi() % samples.size()]
		var pos: Vector3 = s.get("pos", Vector3.ZERO)
		var right: Vector3 = s.get("right", Vector3.RIGHT)
		var fwd: Vector3 = s.get("forward_xz", Vector3.FORWARD)
		var hw: float = maxf(2.5, float(s.get("half_width", 5.5)))
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		var u := pow(rng.randf(), bias_power)
		var lat := hw + lerpf(min_shoulder_offset, max_shoulder_offset, u)
		var along := rng.randf_range(-2.4, 2.4)
		var wx := pos.x + right.x * (side * lat) + fwd.x * along
		var wz := pos.z + right.z * (side * lat) + fwd.z * along
		return Vector3(wx, wz, hw)

	var fx := rng.randf_range(b_min.x + 6.0, b_max.x - 6.0)
	var fz := rng.randf_range(b_min.y + 6.0, minf(18.0, b_max.y - 6.0))
	return Vector3(fx, fz, 5.5)


static func _is_valid_foliage_spot(
	mountain_data,
	has_path_mask: bool,
	b_min: Vector2,
	b_max: Vector2,
	x: float,
	z: float,
	trail_hw: float,
	center_clearance: float,
	max_path_mask: float
) -> bool:
	# Skip unseen back faces and outer skirt margins.
	if z > 18.0:
		return false
	if x < b_min.x + 5.0 or x > b_max.x - 5.0:
		return false
	if z < b_min.y + 5.0 or z > b_max.y - 5.0:
		return false

	# Keep carved pits/chasms completely free of grass, flowers, ferns, and pebbles.
	if mountain_data.has_method("is_inside_chasm") and mountain_data.is_inside_chasm(x, z, 4.0):
		return false

	# Keep the center walking trail unobstructed.
	var pdist: float = mountain_data.path_distance_xz(x, z)
	if pdist < maxf(1.8, trail_hw - center_clearance):
		return false

	# Also keep flat start/checkpoint/summit plateaus clear.
	if has_path_mask:
		var pm: float = mountain_data.eval_path_mask(x, z)
		if pm > max_path_mask:
			return false
	return true


static func _aligned_basis(surface_normal: Vector3, slope_blend: float, yaw: float, scale_vec: Vector3) -> Basis:
	var up := Vector3.UP.lerp(surface_normal, slope_blend).normalized()
	var ref_fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(ref_fwd)
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	var fwd := right.cross(up).normalized()
	return Basis(right * scale_vec.x, up * scale_vec.y, fwd * scale_vec.z)


# =============================================================================
# MULTIMESH & MATERIAL BUILDERS
# =============================================================================

static func _build_multimesh_node(
	node_name: String,
	mesh: ArrayMesh,
	material: Material,
	xforms: Array[Transform3D],
	colors: Array[Color],
	custom_data: Array[Color],
	vis_end: float,
	vis_margin: float
) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = not custom_data.is_empty()
	mm.mesh = mesh
	mm.instance_count = xforms.size()

	var use_custom := mm.use_custom_data
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, colors[i])
		if use_custom:
			mm.set_instance_custom_data(i, custom_data[i])

	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = vis_end
	mmi.visibility_range_end_margin = vis_margin
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return mmi


static func _make_foliage_material(preset: Dictionary, is_flower: bool, is_fern: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FOLIAGE_WIND_SHADER
	if is_fern:
		mat.set_shader_parameter("base_color", preset["fern_base"])
		mat.set_shader_parameter("tip_color", preset["fern_tip"])
		mat.set_shader_parameter("wind_strength", float(preset["wind_strength"]) * 0.72)
		mat.set_shader_parameter("wind_gust_strength", float(preset["wind_gust"]) * 0.65)
		mat.set_shader_parameter("normal_up_blend", 0.48)
	else:
		mat.set_shader_parameter("base_color", preset["grass_base"])
		mat.set_shader_parameter("tip_color", preset["grass_tip"])
		mat.set_shader_parameter("wind_strength", float(preset["wind_strength"]) * (1.12 if is_flower else 1.0))
		mat.set_shader_parameter("wind_gust_strength", float(preset["wind_gust"]))
		mat.set_shader_parameter("normal_up_blend", 0.58 if not is_flower else 0.45)

	mat.set_shader_parameter("backlight_color", preset["backlight"])
	mat.set_shader_parameter("backlight_strength", float(preset["backlight_strength"]))
	mat.set_shader_parameter("wind_speed", float(preset["wind_speed"]))
	mat.set_shader_parameter("wind_scale", 0.14)
	mat.set_shader_parameter("wind_direction", Vector2(0.86, 0.51))
	mat.set_shader_parameter("root_ao", 0.54 if not is_flower else 0.42)
	mat.set_shader_parameter("petal_tint_mode", 1.0 if is_flower else 0.0)
	return mat


static func _make_pebble_material(preset: Dictionary) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color.WHITE
	mat.roughness = float(preset.get("pebble_roughness", 0.88))
	mat.metallic = float(preset.get("pebble_metallic", 0.04))
	return mat


# =============================================================================
# CUSTOM LIGHTWEIGHT PROCEDURAL ARRAYMESHES (CACHED)
# =============================================================================

## 1. Grass Tuft Mesh: 4 crossed tapered curved blades (12 triangles total).
## UV.y = 1.0 at soil root -> 0.0 at sunlit tip.
static func _get_grass_tuft_mesh() -> ArrayMesh:
	if _grass_mesh_cache != null:
		return _grass_mesh_cache

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()

	# 3 outer crossed blades (0, 120, 240 deg) + 1 slightly offset inner blade = 12 tris.
	var blade_specs: Array = [
		{"ang": 0.0, "off": Vector2(0.05, 0.0), "w": 0.12, "h": 0.56, "arch": 0.14},
		{"ang": 2.094, "off": Vector2(-0.04, 0.04), "w": 0.11, "h": 0.50, "arch": 0.16},
		{"ang": 4.188, "off": Vector2(-0.03, -0.05), "w": 0.12, "h": 0.54, "arch": 0.13},
		{"ang": 1.047, "off": Vector2(0.02, 0.02), "w": 0.09, "h": 0.40, "arch": 0.09},
	]

	for b in blade_specs:
		var ang: float = float(b["ang"])
		var off: Vector2 = b["off"]
		var hw: float = float(b["w"]) * 0.5
		var h: float = float(b["h"])
		var arch: float = float(b["arch"])

		var side := Vector3(cos(ang), 0.0, sin(ang))
		var out := Vector3(-sin(ang), 0.0, cos(ang))
		var base_c := Vector3(off.x, 0.0, off.y)

		var p_bl := base_c - side * hw
		var p_br := base_c + side * hw
		var mid_c := base_c + out * (arch * 0.35) + Vector3(0.0, h * 0.52, 0.0)
		var p_ml := mid_c - side * (hw * 0.58)
		var p_mr := mid_c + side * (hw * 0.58)
		var p_tip := base_c + out * arch + Vector3(0.0, h, 0.0)

		var n_base := (out * 0.32 + Vector3.UP * 0.95).normalized()
		var n_tip := (out * 0.18 + Vector3.UP * 0.98).normalized()

		# Lower quad (2 tris)
		_push_tri(verts, norms, uvs, cols, p_bl, p_br, p_mr, n_base, n_base, n_base, Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(0.85, 0.48), Color.WHITE)
		_push_tri(verts, norms, uvs, cols, p_bl, p_mr, p_ml, n_base, n_base, n_base, Vector2(0.0, 1.0), Vector2(0.85, 0.48), Vector2(0.15, 0.48), Color.WHITE)
		# Upper pointed tip (1 tri)
		_push_tri(verts, norms, uvs, cols, p_ml, p_mr, p_tip, n_base, n_base, n_tip, Vector2(0.15, 0.48), Vector2(0.85, 0.48), Vector2(0.5, 0.0), Color.WHITE)

	_grass_mesh_cache = _pack_mesh(verts, norms, uvs, cols)
	return _grass_mesh_cache


## 2. Wildflower / California Poppy Mesh: slim green stem + 2 basal leaves + 4-petal blossom cup.
## UV.x < 0.45 marks stem/leaves; UV.x >= 0.55 marks petals for vibrant per-instance flower hues.
static func _get_wildflower_mesh() -> ArrayMesh:
	if _flower_mesh_cache != null:
		return _flower_mesh_cache

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()

	var stem_h := 0.58
	var lean := Vector3(0.05, 0.0, 0.02)

	# Crossed slim stem (2 crossed cards = 4 tris)
	for card_i in range(2):
		var a := float(card_i) * (PI * 0.5)
		var side := Vector3(cos(a), 0.0, sin(a)) * 0.022
		var n := Vector3(-sin(a), 0.25, cos(a)).normalized()
		var b0 := -side
		var b1 := side
		var t0 := lean + Vector3(0.0, stem_h, 0.0) - side * 0.65
		var t1 := lean + Vector3(0.0, stem_h, 0.0) + side * 0.65
		_push_tri(verts, norms, uvs, cols, b0, b1, t1, n, n, n, Vector2(0.1, 1.0), Vector2(0.3, 1.0), Vector2(0.3, 0.12), Color.WHITE)
		_push_tri(verts, norms, uvs, cols, b0, t1, t0, n, n, n, Vector2(0.1, 1.0), Vector2(0.3, 0.12), Vector2(0.1, 0.12), Color.WHITE)

	# Two tiny basal leaves (2 tris)
	for leaf_i in range(2):
		var la := float(leaf_i) * PI + 0.6
		var l_out := Vector3(cos(la), 0.0, sin(la))
		var l_side := Vector3(-sin(la), 0.0, cos(la)) * 0.045
		var l_base := Vector3(0.0, 0.06, 0.0)
		var l_tip := l_out * 0.20 + Vector3(0.0, 0.20, 0.0)
		var ln := (Vector3.UP * 0.85 + l_out * 0.52).normalized()
		_push_tri(verts, norms, uvs, cols, l_base - l_side, l_base + l_side, l_tip, ln, ln, ln, Vector2(0.1, 0.90), Vector2(0.35, 0.90), Vector2(0.22, 0.65), Color.WHITE)

	# 4-petal angled blossom cup at stem tip (8 tris)
	var cup_c := lean + Vector3(0.0, stem_h - 0.02, 0.0)
	for pi in range(4):
		var pa := float(pi) * (PI * 0.5) + 0.35
		var out := Vector3(cos(pa), 0.0, sin(pa))
		var side := Vector3(-sin(pa), 0.0, cos(pa))
		var p_base := cup_c + out * 0.015
		var p_ml := cup_c + out * 0.11 - side * 0.085 + Vector3(0.0, 0.075, 0.0)
		var p_mr := cup_c + out * 0.11 + side * 0.085 + Vector3(0.0, 0.075, 0.0)
		var p_tip := cup_c + out * 0.19 + Vector3(0.0, 0.14, 0.0)
		var pn := (Vector3.UP * 0.88 - out * 0.46).normalized()

		_push_tri(verts, norms, uvs, cols, p_base, p_mr, p_ml, pn, pn, pn, Vector2(0.55, 0.12), Vector2(0.82, 0.05), Vector2(0.82, 0.05), Color.WHITE)
		_push_tri(verts, norms, uvs, cols, p_ml, p_mr, p_tip, pn, pn, pn, Vector2(0.82, 0.05), Vector2(0.82, 0.05), Vector2(1.0, 0.0), Color.WHITE)

	_flower_mesh_cache = _pack_mesh(verts, norms, uvs, cols)
	return _flower_mesh_cache


## 3. Fern / Broadleaf Cluster Mesh: 4 arching fronds radiating from a grounded crown (20 triangles).
static func _get_fern_mesh() -> ArrayMesh:
	if _fern_mesh_cache != null:
		return _fern_mesh_cache

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()

	var frond_count := 4
	for fi in range(frond_count):
		var ang := float(fi) * (TAU / float(frond_count)) + (0.28 if (fi % 2 == 1) else 0.0)
		var out := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-sin(ang), 0.0, cos(ang))
		var reach := 0.78 if (fi % 2 == 0) else 0.66
		var arch_h := 0.44 if (fi % 2 == 0) else 0.36
		var max_w := 0.18 if (fi % 2 == 0) else 0.15

		var p0 := out * 0.03
		var p1 := out * (reach * 0.36) + Vector3(0.0, arch_h * 0.78, 0.0)
		var p2 := out * (reach * 0.72) + Vector3(0.0, arch_h, 0.0)
		var p3 := out * reach + Vector3(0.0, arch_h * 0.72, 0.0)

		var s0 := side * (max_w * 0.28)
		var s1 := side * max_w
		var s2 := side * (max_w * 0.68)

		var n0 := (Vector3.UP * 0.90 + out * 0.42).normalized()
		var n1 := Vector3.UP
		var n2 := (Vector3.UP * 0.88 - out * 0.45).normalized()

		# Segment 0 -> 1 (2 tris)
		_push_tri(verts, norms, uvs, cols, p0 - s0, p0 + s0, p1 + s1, n0, n0, n1, Vector2(0.2, 1.0), Vector2(0.8, 1.0), Vector2(1.0, 0.62), Color.WHITE)
		_push_tri(verts, norms, uvs, cols, p0 - s0, p1 + s1, p1 - s1, n0, n1, n1, Vector2(0.2, 1.0), Vector2(1.0, 0.62), Vector2(0.0, 0.62), Color.WHITE)
		# Segment 1 -> 2 (2 tris)
		_push_tri(verts, norms, uvs, cols, p1 - s1, p1 + s1, p2 + s2, n1, n1, n2, Vector2(0.0, 0.62), Vector2(1.0, 0.62), Vector2(0.88, 0.28), Color.WHITE)
		_push_tri(verts, norms, uvs, cols, p1 - s1, p2 + s2, p2 - s2, n1, n2, n2, Vector2(0.0, 0.62), Vector2(0.88, 0.28), Vector2(0.12, 0.28), Color.WHITE)
		# Tip 2 -> 3 (1 tri)
		_push_tri(verts, norms, uvs, cols, p2 - s2, p2 + s2, p3, n2, n2, n2, Vector2(0.12, 0.28), Vector2(0.88, 0.28), Vector2(0.5, 0.0), Color.WHITE)

	_fern_mesh_cache = _pack_mesh(verts, norms, uvs, cols)
	return _fern_mesh_cache


## 4. Trail-Edge Pebble / Cobble Stone Cluster Mesh: 3 faceted low-poly stones nestled together.
static func _get_pebble_cluster_mesh() -> ArrayMesh:
	if _pebble_mesh_cache != null:
		return _pebble_mesh_cache

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()

	# Main cobble + 2 smaller companion stones
	_append_faceted_pebble(verts, norms, uvs, cols, Vector3(0.0, 0.0, 0.0), Vector3(0.24, 0.14, 0.20), 0.15, Color(1.0, 1.0, 1.0))
	_append_faceted_pebble(verts, norms, uvs, cols, Vector3(0.26, -0.01, 0.14), Vector3(0.15, 0.09, 0.13), 1.4, Color(0.92, 0.91, 0.90))
	_append_faceted_pebble(verts, norms, uvs, cols, Vector3(-0.21, -0.01, 0.16), Vector3(0.12, 0.08, 0.11), 2.7, Color(0.86, 0.87, 0.88))

	_pebble_mesh_cache = _pack_mesh(verts, norms, uvs, cols)
	return _pebble_mesh_cache


static func _append_faceted_pebble(
	verts: PackedVector3Array,
	norms: PackedVector3Array,
	uvs: PackedVector2Array,
	cols: PackedColorArray,
	center: Vector3,
	radii: Vector3,
	yaw: float,
	col: Color
) -> void:
	var sides := 5
	var ring_low: Array[Vector3] = []
	var ring_hi: Array[Vector3] = []
	var top := center + Vector3(0.02 * radii.x, radii.y, -0.02 * radii.z)

	for i in range(sides):
		var a := yaw + float(i) * (TAU / float(sides))
		var r_var := 0.86 + 0.24 * sin(float(i) * 2.3 + yaw)
		var ca := cos(a) * r_var
		var sa := sin(a) * r_var
		ring_low.append(center + Vector3(ca * radii.x, -0.03, sa * radii.z))
		ring_hi.append(center + Vector3(ca * radii.x * 0.72, radii.y * 0.62, sa * radii.z * 0.72))

	for i in range(sides):
		var j := (i + 1) % sides
		var a0 := ring_low[i]
		var a1 := ring_low[j]
		var b0 := ring_hi[i]
		var b1 := ring_hi[j]

		var fn_side := (a1 - a0).cross(b0 - a0).normalized()
		if fn_side.length_squared() < 0.01:
			fn_side = Vector3.UP
		_push_tri(verts, norms, uvs, cols, a0, a1, b1, fn_side, fn_side, fn_side, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, col)
		_push_tri(verts, norms, uvs, cols, a0, b1, b0, fn_side, fn_side, fn_side, Vector2.ZERO, Vector2.ONE, Vector2.UP, col)

		var fn_top := (b1 - b0).cross(top - b0).normalized()
		if fn_top.length_squared() < 0.01:
			fn_top = Vector3.UP
		_push_tri(verts, norms, uvs, cols, b0, b1, top, fn_top, fn_top, fn_top, Vector2.ZERO, Vector2.RIGHT, Vector2(0.5, 1.0), col)


static func _push_tri(
	verts: PackedVector3Array,
	norms: PackedVector3Array,
	uvs: PackedVector2Array,
	cols: PackedColorArray,
	v0: Vector3, v1: Vector3, v2: Vector3,
	n0: Vector3, n1: Vector3, n2: Vector3,
	uv0: Vector2, uv1: Vector2, uv2: Vector2,
	col: Color
) -> void:
	verts.append(v0)
	verts.append(v1)
	verts.append(v2)
	norms.append(n0)
	norms.append(n1)
	norms.append(n2)
	uvs.append(uv0)
	uvs.append(uv1)
	uvs.append(uv2)
	cols.append(col)
	cols.append(col)
	cols.append(col)


static func _pack_mesh(
	verts: PackedVector3Array,
	norms: PackedVector3Array,
	uvs: PackedVector2Array,
	cols: PackedColorArray
) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# =============================================================================
# THEME PRESETS (BEANSTALK, SAN FRANCISCO, GRASSY, SNOWY, VOLCANO, OLYMPUS, MUSTARD)
# =============================================================================

static func _get_theme_preset(theme_id: String) -> Dictionary:
	var key := theme_id.strip_edges().to_lower()
	match key:
		"beanstalk", "giant_beanstalk":
			return {
				"grass_base": Color(0.11, 0.28, 0.10),
				"grass_tip": Color(0.40, 0.70, 0.22),
				"fern_base": Color(0.08, 0.24, 0.09),
				"fern_tip": Color(0.28, 0.58, 0.18),
				"backlight": Color(0.52, 0.74, 0.22),
				"backlight_strength": 0.46,
				"wind_speed": 1.65,
				"wind_strength": 0.15,
				"wind_gust": 0.08,
				"grass_count": 1850,
				"flower_count": 720,
				"fern_count": 460,
				"pebble_count": 620,
				"grass_scale_min": 0.85,
				"grass_scale_max": 1.55,
				"fern_scale_min": 0.90,
				"fern_scale_max": 1.60,
				"flower_palette": [
					Color(1.00, 0.86, 0.18), # Buttercup yellow
					Color(0.36, 0.72, 1.00), # Fairytale sky-blue
					Color(1.00, 0.50, 0.72), # Storybook rose-pink
					Color(0.98, 0.96, 0.86), # Meadow daisy cream
				],
				"pebble_color_a": Color(0.48, 0.46, 0.42),
				"pebble_color_b": Color(0.36, 0.42, 0.34),
				"pebble_roughness": 0.86,
			}
		"san_francisco", "sf":
			return {
				"grass_base": Color(0.16, 0.30, 0.13),
				"grass_tip": Color(0.48, 0.60, 0.24),
				"fern_base": Color(0.11, 0.26, 0.14),
				"fern_tip": Color(0.30, 0.52, 0.24),
				"backlight": Color(0.62, 0.66, 0.24),
				"backlight_strength": 0.44,
				"wind_speed": 2.05,
				"wind_strength": 0.18,
				"wind_gust": 0.10,
				"grass_count": 1750,
				"flower_count": 760,
				"fern_count": 380,
				"pebble_count": 700,
				"grass_scale_min": 0.78,
				"grass_scale_max": 1.42,
				"fern_scale_min": 0.82,
				"fern_scale_max": 1.45,
				"flower_palette": [
					Color(1.00, 0.48, 0.06), # Golden-orange California poppy
					Color(1.00, 0.64, 0.10), # Sunlit amber poppy
					Color(0.28, 0.54, 0.96), # Coastal bluebell
					Color(0.56, 0.44, 0.94), # Bay lupine lavender
				],
				"pebble_color_a": Color(0.58, 0.52, 0.46),
				"pebble_color_b": Color(0.44, 0.43, 0.44),
				"pebble_roughness": 0.88,
			}
		"grassy", "knoll", "grassy_knoll":
			return {
				"grass_base": Color(0.14, 0.31, 0.12),
				"grass_tip": Color(0.46, 0.70, 0.25),
				"fern_base": Color(0.10, 0.25, 0.11),
				"fern_tip": Color(0.32, 0.56, 0.21),
				"backlight": Color(0.54, 0.72, 0.24),
				"backlight_strength": 0.45,
				"wind_speed": 1.75,
				"wind_strength": 0.16,
				"wind_gust": 0.08,
				"grass_count": 1900,
				"flower_count": 680,
				"fern_count": 420,
				"pebble_count": 600,
				"grass_scale_min": 0.82,
				"grass_scale_max": 1.48,
				"fern_scale_min": 0.85,
				"fern_scale_max": 1.50,
				"flower_palette": [
					Color(1.00, 0.96, 0.88), # Field daisy
					Color(1.00, 0.84, 0.16), # Meadow buttercup
					Color(0.94, 0.54, 0.72), # Clover pink
					Color(0.62, 0.54, 0.96), # Wild lavender
				],
				"pebble_color_a": Color(0.52, 0.49, 0.44),
				"pebble_color_b": Color(0.40, 0.39, 0.36),
				"pebble_roughness": 0.87,
			}
		"snowy", "snowy_mountain":
			return {
				"grass_base": Color(0.24, 0.30, 0.27),
				"grass_tip": Color(0.68, 0.74, 0.68),
				"fern_base": Color(0.18, 0.26, 0.24),
				"fern_tip": Color(0.52, 0.62, 0.58),
				"backlight": Color(0.64, 0.76, 0.86),
				"backlight_strength": 0.36,
				"wind_speed": 2.35,
				"wind_strength": 0.20,
				"wind_gust": 0.12,
				"grass_count": 1400,
				"flower_count": 380,
				"fern_count": 260,
				"pebble_count": 880,
				"grass_scale_min": 0.68,
				"grass_scale_max": 1.20,
				"fern_scale_min": 0.70,
				"fern_scale_max": 1.18,
				"flower_palette": [
					Color(0.76, 0.90, 1.00), # Alpine ice-crocus
					Color(0.96, 0.98, 1.00), # Edelweiss snow-white
					Color(0.64, 0.56, 0.96), # Frost violet
				],
				"pebble_color_a": Color(0.66, 0.70, 0.75),
				"pebble_color_b": Color(0.46, 0.50, 0.56),
				"pebble_roughness": 0.82,
			}
		"volcano", "volcano_caldera":
			return {
				"grass_base": Color(0.18, 0.14, 0.11),
				"grass_tip": Color(0.46, 0.34, 0.19),
				"fern_base": Color(0.15, 0.13, 0.11),
				"fern_tip": Color(0.38, 0.28, 0.17),
				"backlight": Color(0.88, 0.42, 0.12),
				"backlight_strength": 0.40,
				"wind_speed": 2.15,
				"wind_strength": 0.17,
				"wind_gust": 0.11,
				"grass_count": 1400,
				"flower_count": 360,
				"fern_count": 260,
				"pebble_count": 900,
				"grass_scale_min": 0.65,
				"grass_scale_max": 1.18,
				"fern_scale_min": 0.68,
				"fern_scale_max": 1.16,
				"flower_palette": [
					Color(1.00, 0.38, 0.08), # Ember poppy
					Color(1.00, 0.74, 0.14), # Sulfur bloom
					Color(0.92, 0.24, 0.14), # Magma crimson
				],
				"pebble_color_a": Color(0.24, 0.22, 0.22),
				"pebble_color_b": Color(0.34, 0.26, 0.22),
				"pebble_roughness": 0.90,
			}
		"olympus", "mount_olympus":
			return {
				"grass_base": Color(0.20, 0.30, 0.15),
				"grass_tip": Color(0.58, 0.65, 0.32),
				"fern_base": Color(0.15, 0.27, 0.14),
				"fern_tip": Color(0.40, 0.54, 0.26),
				"backlight": Color(0.72, 0.70, 0.36),
				"backlight_strength": 0.44,
				"wind_speed": 1.60,
				"wind_strength": 0.14,
				"wind_gust": 0.07,
				"grass_count": 1700,
				"flower_count": 620,
				"fern_count": 360,
				"pebble_count": 720,
				"grass_scale_min": 0.76,
				"grass_scale_max": 1.38,
				"fern_scale_min": 0.80,
				"fern_scale_max": 1.38,
				"flower_palette": [
					Color(0.28, 0.58, 0.96), # Aegean blue
					Color(0.98, 0.84, 0.26), # Golden laurel
					Color(0.94, 0.30, 0.34), # Greek anemone
					Color(0.98, 0.96, 0.90), # Marble white
				],
				"pebble_color_a": Color(0.84, 0.81, 0.76),
				"pebble_color_b": Color(0.66, 0.62, 0.56),
				"pebble_roughness": 0.80,
			}
		"mustard", "mustard_heaven":
			return {
				"grass_base": Color(0.32, 0.30, 0.10),
				"grass_tip": Color(0.86, 0.74, 0.18),
				"fern_base": Color(0.22, 0.28, 0.10),
				"fern_tip": Color(0.62, 0.60, 0.18),
				"backlight": Color(0.92, 0.82, 0.22),
				"backlight_strength": 0.48,
				"wind_speed": 1.70,
				"wind_strength": 0.16,
				"wind_gust": 0.08,
				"grass_count": 1750,
				"flower_count": 740,
				"fern_count": 380,
				"pebble_count": 620,
				"grass_scale_min": 0.82,
				"grass_scale_max": 1.48,
				"fern_scale_min": 0.85,
				"fern_scale_max": 1.48,
				"flower_palette": [
					Color(0.98, 0.82, 0.10), # Dijon gold
					Color(1.00, 0.92, 0.28), # Lemon mustard
					Color(0.92, 0.62, 0.12), # Honey mustard
					Color(1.00, 0.96, 0.76), # Cream seed blossom
				],
				"pebble_color_a": Color(0.64, 0.54, 0.32),
				"pebble_color_b": Color(0.48, 0.40, 0.24),
				"pebble_roughness": 0.86,
			}
		"internet", "inside_the_internet", "motherboard":
			return {
				# Glowing cyan/emerald fiber-optic grass + neon LED diode blossoms + SMD gold/obsidian pebbles
				"grass_base": Color(0.04, 0.34, 0.36),
				"grass_tip": Color(0.18, 0.96, 0.88),
				"fern_base": Color(0.05, 0.26, 0.34),
				"fern_tip": Color(0.14, 0.86, 0.72),
				"backlight": Color(0.16, 0.92, 1.00),
				"backlight_strength": 0.78,
				"wind_speed": 1.55,
				"wind_strength": 0.14,
				"wind_gust": 0.07,
				"grass_count": 1650,
				"flower_count": 700,
				"fern_count": 360,
				"pebble_count": 780,
				"grass_scale_min": 0.72,
				"grass_scale_max": 1.32,
				"fern_scale_min": 0.78,
				"fern_scale_max": 1.35,
				"flower_palette": [
					Color(1.00, 0.16, 0.82), # Neon magenta LED diode
					Color(0.12, 0.96, 1.00), # Electric cyan LED diode
					Color(1.00, 0.82, 0.16), # Gold bus diode
					Color(0.32, 1.00, 0.56), # Emerald packet LED
				],
				"pebble_color_a": Color(0.92, 0.74, 0.24), # Gold SMD solder pad
				"pebble_color_b": Color(0.10, 0.12, 0.18), # Obsidian SMD microchip
				"pebble_roughness": 0.24,
				"pebble_metallic": 0.85,
			}
		_:
			return {
				"grass_base": Color(0.15, 0.29, 0.12),
				"grass_tip": Color(0.44, 0.66, 0.24),
				"fern_base": Color(0.11, 0.25, 0.11),
				"fern_tip": Color(0.30, 0.54, 0.20),
				"backlight": Color(0.52, 0.68, 0.24),
				"backlight_strength": 0.42,
				"wind_speed": 1.70,
				"wind_strength": 0.15,
				"wind_gust": 0.08,
				"grass_count": 1700,
				"flower_count": 600,
				"fern_count": 360,
				"pebble_count": 640,
				"grass_scale_min": 0.80,
				"grass_scale_max": 1.42,
				"fern_scale_min": 0.82,
				"fern_scale_max": 1.42,
				"flower_palette": [
					Color(1.00, 0.86, 0.20),
					Color(0.40, 0.66, 0.98),
					Color(0.98, 0.54, 0.68),
					Color(0.98, 0.96, 0.88),
				],
				"pebble_color_a": Color(0.52, 0.50, 0.46),
				"pebble_color_b": Color(0.38, 0.37, 0.35),
				"pebble_roughness": 0.88,
			}
