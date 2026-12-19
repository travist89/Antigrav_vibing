extends RefCounted

const GRASS_SHADER := preload("res://scenes/level/terrain/grass_wind.gdshader")
const RuinProps := preload("res://scenes/scenery/props/egypt_ruin_props.gd")

const SHARED_CUSTOM_AABB := AABB(Vector3(-90.0, -15.0, -240.0), Vector3(180.0, 140.0, 260.0))


static func populate_details(
	parent: Node3D,
	data: RefCounted,
	rng: RandomNumberGenerator,
	config: Dictionary = {}
) -> Dictionary:
	var result := {
		"grass_count": 0,
		"pebble_count": 0,
		"prop_count": 0,
	}
	if parent == null or data == null:
		return result

	var local_rng := rng
	if local_rng == null:
		local_rng = RandomNumberGenerator.new()
		var seed_val := int(data.get("seed_value")) if "seed_value" in data else 1337
		local_rng.seed = seed_val if seed_val != 0 else 1337

	var start_pos: Vector3 = data.get("start_pos") if "start_pos" in data else Vector3(0.0, 0.0, -5.0)
	var summit_pos: Vector3 = data.get("summit_pos") if "summit_pos" in data else Vector3(0.0, 72.0, -170.0)
	var bridge_gaps: Array = data.get("bridge_gaps") if "bridge_gaps" in data else []
	var stage_terraces: Array = data.get("stage_terraces") if "stage_terraces" in data else []

	var z_start := start_pos.z - 0.8
	var z_end := summit_pos.z + 1.0
	if z_end >= z_start:
		return result

	# 1. MultiMesh Wind Grass Tufts (1,200 - 1,600)
	var target_grass := clampi(int(config.get("grass_count", 1400)), 0, 2400)
	var grass_placed := _scatter_grass_tufts(
		parent,
		data,
		local_rng,
		z_start,
		z_end,
		bridge_gaps,
		target_grass
	)
	result["grass_count"] = grass_placed

	# 2. MultiMesh Angular Pebbles & Scree (700 - 1,000)
	var target_pebbles := clampi(int(config.get("pebble_count", 850)), 0, 1600)
	var pebbles_placed := _scatter_pebbles(
		parent,
		data,
		local_rng,
		z_start,
		z_end,
		bridge_gaps,
		target_pebbles
	)
	result["pebble_count"] = pebbles_placed

	# 3. Sculpted Layer-1 Egyptian Ruin Props & Boulders
	var props_parent: Node3D = config.get("props_parent", parent) as Node3D
	if props_parent == null:
		props_parent = parent
	var max_torches := mini(6, maxi(0, int(config.get("max_torches", 6))))
	var props_placed := _scatter_ruin_props(
		props_parent,
		data,
		local_rng,
		start_pos,
		summit_pos,
		bridge_gaps,
		stage_terraces,
		max_torches
	)
	result["prop_count"] = props_placed

	return result


static func _scatter_grass_tufts(
	parent: Node3D,
	data: RefCounted,
	rng: RandomNumberGenerator,
	z_start: float,
	z_end: float,
	bridge_gaps: Array,
	target_count: int
) -> int:
	if target_count <= 0:
		return 0

	var transforms: Array[Transform3D] = []
	var custom_data: Array[Color] = []
	transforms.resize(0)
	custom_data.resize(0)

	var max_attempts := target_count * 5
	for _attempt in range(max_attempts):
		if transforms.size() >= target_count:
			break

		var z := rng.randf_range(z_end, z_start)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		var slope_deg := float(spine.get("slope_deg", 22.0))

		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var lat_roll := rng.randf()
		var offset_x: float
		if lat_roll < 0.62:
			# Primary tufts along path borders and rock shoulders.
			offset_x = rng.randf_range(half_w * 0.72, half_w + 4.8)
		elif lat_roll < 0.88:
			# Outer crevice tufts on rocky shoulders.
			offset_x = rng.randf_range(half_w + 4.8, half_w + 10.5)
		else:
			# Occasional sparse edge tufts just inside path border (never center).
			offset_x = rng.randf_range(half_w * 0.50, half_w * 0.74)

		var x := center_x + side * offset_x
		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 1.0, 4.0):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var normal: Vector3 = sample.get("normal", Vector3.UP)
		if normal.y < 0.40:
			continue

		var y := float(sample.get("y", 0.0))
		var pos := Vector3(x, y - 0.045, z)

		var up_dir := Vector3.UP.lerp(normal, 0.35).normalized()
		var yaw := rng.randf_range(0.0, TAU)
		var ref_fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var right_dir := up_dir.cross(ref_fwd)
		if right_dir.length_squared() < 0.0001:
			right_dir = Vector3.RIGHT
		else:
			right_dir = right_dir.normalized()
		var fwd_dir := right_dir.cross(up_dir).normalized()

		# Slightly shorter scrub on very steep upper slopes.
		var slope_factor := clampf(1.12 - slope_deg / 90.0, 0.72, 1.05)
		var sc_xz := rng.randf_range(0.75, 1.42) * slope_factor
		var sc_y := rng.randf_range(0.68, 1.38) * slope_factor
		var basis := Basis(right_dir * sc_xz, up_dir * sc_y, fwd_dir * sc_xz)

		transforms.append(Transform3D(basis, pos))
		custom_data.append(Color(
			rng.randf(),
			rng.randf(),
			rng.randf(),
			rng.randf()
		))

	if transforms.is_empty():
		return 0

	var grass_mesh := _build_grass_tuft_mesh()
	var grass_mat := ShaderMaterial.new()
	grass_mat.shader = GRASS_SHADER

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = grass_mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_custom_data(i, custom_data[i])

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "GrassTufts"
	mmi.multimesh = mm
	mmi.material_override = grass_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = SHARED_CUSTOM_AABB
	parent.add_child(mmi)

	return transforms.size()


static func _scatter_pebbles(
	parent: Node3D,
	data: RefCounted,
	rng: RandomNumberGenerator,
	z_start: float,
	z_end: float,
	bridge_gaps: Array,
	target_count: int
) -> int:
	if target_count <= 0:
		return 0

	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []

	var max_attempts := target_count * 5
	for _attempt in range(max_attempts):
		if transforms.size() >= target_count:
			break

		var z := rng.randf_range(z_end, z_start)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))

		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var roll := rng.randf()
		var offset_x: float
		if roll < 0.55:
			offset_x = rng.randf_range(half_w * 0.52, half_w + 2.8)
		else:
			offset_x = rng.randf_range(half_w + 2.8, half_w + 11.5)

		var x := center_x + side * offset_x
		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 1.0, 4.0):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var normal: Vector3 = sample.get("normal", Vector3.UP)
		if normal.y < 0.30:
			continue

		var y := float(sample.get("y", 0.0))
		var pos := Vector3(x, y - 0.025, z)

		var rot := Basis.from_euler(Vector3(
			rng.randf_range(-0.4, 0.4),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.4, 0.4)
		))
		var sx := rng.randf_range(0.09, 0.28)
		var sy := rng.randf_range(0.06, 0.18)
		var sz := rng.randf_range(0.09, 0.27)
		var basis := rot.scaled(Vector3(sx, sy, sz))

		transforms.append(Transform3D(basis, pos))
		var shade := rng.randf_range(0.76, 1.12)
		colors.append(Color(shade, shade * rng.randf_range(0.92, 1.02), shade * rng.randf_range(0.84, 0.96), 1.0))

	if transforms.is_empty():
		return 0

	var pebble_mesh := _build_pebble_mesh()
	var pebble_mat := StandardMaterial3D.new()
	pebble_mat.vertex_color_use_as_albedo = true
	pebble_mat.roughness = 0.93
	pebble_mat.metallic = 0.02

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = pebble_mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i])

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "PebblesScree"
	mmi.multimesh = mm
	mmi.material_override = pebble_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = SHARED_CUSTOM_AABB
	parent.add_child(mmi)

	return transforms.size()


static func _scatter_ruin_props(
	props_parent: Node3D,
	data: RefCounted,
	rng: RandomNumberGenerator,
	start_pos: Vector3,
	summit_pos: Vector3,
	bridge_gaps: Array,
	stage_terraces: Array,
	max_torches: int
) -> int:
	var props_root := Node3D.new()
	props_root.name = "RuinProps"
	props_parent.add_child(props_root)

	var palette := RuinProps.create_palette()
	var placed_spots: Array[Dictionary] = []
	var prop_count := 0

	var z_span := start_pos.z - summit_pos.z
	if z_span <= 10.0:
		return 0

	# 1. Flaming Egyptian Torch Braziers (strictly <= 6 for FPS budget, shadow-free).
	var torch_progresses: Array[float] = [0.24, 0.35, 0.46, 0.57, 0.68, 0.78, 0.87, 0.94]
	var torch_placed := 0
	for i in range(torch_progresses.size()):
		if torch_placed >= max_torches:
			break
		var prog := torch_progresses[i]
		var z := lerpf(start_pos.z, summit_pos.z, prog)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x := center_x + side * (half_w + 0.55)
		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 1.5, 5.0):
			continue
		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var y := float(sample.get("y", 0.0))
		var pos := Vector3(x, y - 0.12, z)
		if not _is_spot_clear(pos, 2.2, placed_spots):
			continue
		var torch := RuinProps.build_torch_brazier(rng.randf_range(0.92, 1.15), true, palette)
		torch.position = pos
		props_root.add_child(torch)
		placed_spots.append({"pos": pos, "radius": 1.6})
		torch_placed += 1
		prop_count += 1

	# 2. Ruined Sandstone Pillars along terrace corners & dramatic flank borders.
	var pillar_count := 10
	for i in range(pillar_count):
		var prog := lerpf(0.10, 0.91, float(i) / float(maxi(1, pillar_count - 1)))
		var z := lerpf(start_pos.z, summit_pos.z, prog) + rng.randf_range(-2.2, 2.2)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		var side := 1.0 if (i % 2 == 0) else -1.0
		var x := center_x + side * (half_w + rng.randf_range(1.2, 3.0))

		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 2.0, 5.5):
			continue
		if _is_in_boss_zone(x, z):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var normal: Vector3 = sample.get("normal", Vector3.UP)
		if normal.y < 0.45:
			continue
		var pos := Vector3(x, float(sample.get("y", 0.0)) - 0.25, z)
		if not _is_spot_clear(pos, 2.6, placed_spots):
			continue

		var broken := rng.randf() < 0.65
		var p_h := rng.randf_range(2.3, 4.4)
		var p_r := rng.randf_range(0.45, 0.72)
		var pillar := RuinProps.build_ruined_pillar(p_h, p_r, broken, rng, palette)
		pillar.position = pos
		pillar.rotation = Vector3(
			rng.randf_range(-0.08, 0.08),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.08, 0.08)
		)
		props_root.add_child(pillar)
		placed_spots.append({"pos": pos, "radius": 2.0})
		prop_count += 1

	# Extra terrace sentinel pillars if stage_terraces metadata is provided.
	for t_idx in range(mini(4, stage_terraces.size())):
		var terrace: Dictionary = stage_terraces[t_idx]
		var tc: Vector3 = terrace.get("center", Vector3.ZERO)
		var tw := float(terrace.get("width", 10.0))
		var side := -1.0 if (t_idx % 2 == 0) else 1.0
		var tx := tc.x + side * (tw * 0.5 + 0.85)
		var tz := tc.z
		if _is_in_boss_zone(tx, tz) or _is_in_bridge_gap(tx, tz, tc.x, bridge_gaps, 2.0, 5.0):
			continue
		var sample: Dictionary = data.sample_height_and_normal(tx, tz)
		if not bool(sample.get("in_bounds", false)):
			continue
		var pos := Vector3(tx, float(sample.get("y", tc.y)) - 0.2, tz)
		if not _is_spot_clear(pos, 2.4, placed_spots):
			continue
		var pillar := RuinProps.build_ruined_pillar(rng.randf_range(2.6, 3.9), 0.52, t_idx % 2 == 1, rng, palette)
		pillar.position = pos
		props_root.add_child(pillar)
		placed_spots.append({"pos": pos, "radius": 2.0})
		prop_count += 1

	# 3. Broken / Tilted Obelisk Fragments on outer rock shoulders.
	var obelisk_count := 6
	for i in range(obelisk_count):
		var prog := lerpf(0.16, 0.89, float(i) / float(maxi(1, obelisk_count - 1)))
		var z := lerpf(start_pos.z, summit_pos.z, prog) + rng.randf_range(-3.0, 3.0)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		var side := -1.0 if (i % 2 == 1) else 1.0
		var x := center_x + side * (half_w + rng.randf_range(2.2, 5.2))

		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 2.0, 6.0):
			continue
		if _is_in_boss_zone(x, z):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var normal: Vector3 = sample.get("normal", Vector3.UP)
		if normal.y < 0.35:
			continue
		var pos := Vector3(x, float(sample.get("y", 0.0)) - 0.35, z)
		if not _is_spot_clear(pos, 2.8, placed_spots):
			continue

		var is_tip := (i % 2 == 0)
		var obelisk := RuinProps.build_obelisk_fragment(
			rng.randf_range(2.4, 4.6),
			rng.randf_range(0.85, 1.35),
			is_tip,
			rng,
			palette
		)
		obelisk.position = pos
		obelisk.rotation = Vector3(
			rng.randf_range(-0.55, 0.35),
			rng.randf_range(0.0, TAU),
			side * rng.randf_range(0.18, 0.62)
		)
		props_root.add_child(obelisk)
		placed_spots.append({"pos": pos, "radius": 2.4})
		prop_count += 1

	# 4. Iron Anchor Posts & Chains along steep edge borders.
	var chain_progresses: Array[float] = [0.22, 0.48, 0.72, 0.87]
	for i in range(chain_progresses.size()):
		var prog := chain_progresses[i]
		var z_a := lerpf(start_pos.z, summit_pos.z, prog)
		var z_b := z_a - 4.4
		var spine_a: Dictionary = data.get_path_spine_at_z(z_a)
		var spine_b: Dictionary = data.get_path_spine_at_z(z_b)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x_a := float(spine_a.get("center_x", 0.0)) + side * (float(spine_a.get("half_width", 5.0)) + 0.45)
		var x_b := float(spine_b.get("center_x", 0.0)) + side * (float(spine_b.get("half_width", 5.0)) + 0.45)

		if _is_in_bridge_gap(x_a, z_a, float(spine_a.get("center_x", 0.0)), bridge_gaps, 2.0, 5.0):
			continue
		if _is_in_bridge_gap(x_b, z_b, float(spine_b.get("center_x", 0.0)), bridge_gaps, 2.0, 5.0):
			continue

		var samp_a: Dictionary = data.sample_height_and_normal(x_a, z_a)
		var samp_b: Dictionary = data.sample_height_and_normal(x_b, z_b)
		if not bool(samp_a.get("in_bounds", false)) or not bool(samp_b.get("in_bounds", false)):
			continue
		var pos_a := Vector3(x_a, float(samp_a.get("y", 0.0)), z_a)
		var pos_b := Vector3(x_b, float(samp_b.get("y", 0.0)), z_b)
		if not _is_spot_clear(pos_a, 1.5, placed_spots) or not _is_spot_clear(pos_b, 1.5, placed_spots):
			continue

		var span := RuinProps.build_anchor_chain_span(pos_a, pos_b, 1.25, 8, 0.42, palette)
		props_root.add_child(span)
		placed_spots.append({"pos": pos_a, "radius": 1.2})
		placed_spots.append({"pos": pos_b, "radius": 1.2})
		prop_count += 1

	# 5. Faceted Sandstone Boulders on flanks (framing corridor).
	var flank_boulder_target := 28
	var flank_placed := 0
	for _attempt in range(flank_boulder_target * 4):
		if flank_placed >= flank_boulder_target:
			break
		var z := rng.randf_range(summit_pos.z + 3.0, start_pos.z - 2.5)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var x := center_x + side * rng.randf_range(half_w + 0.75, half_w + 6.5)

		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 1.5, 5.0):
			continue
		if _is_in_boss_zone(x, z):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var normal: Vector3 = sample.get("normal", Vector3.UP)
		if normal.y < 0.34:
			continue

		var radius := rng.randf_range(0.65, 1.85)
		var pos := Vector3(x, float(sample.get("y", 0.0)) + radius * 0.22, z)
		if not _is_spot_clear(pos, radius + 1.1, placed_spots):
			continue

		var boulder := RuinProps.build_sandstone_boulder(radius, rng, palette)
		boulder.position = pos
		boulder.rotation = Vector3(
			rng.randf_range(-0.25, 0.25),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.25, 0.25)
		)
		props_root.add_child(boulder)
		placed_spots.append({"pos": pos, "radius": radius})
		flank_placed += 1
		prop_count += 1

	# 6. Occasional Climb-Around Path Boulders (never blocking full width!).
	var path_boulder_slots := 7
	for i in range(path_boulder_slots):
		var prog := lerpf(0.14, 0.86, float(i) / float(maxi(1, path_boulder_slots - 1)))
		var z := lerpf(start_pos.z, summit_pos.z, prog) + rng.randf_range(-2.5, 2.5)
		var spine: Dictionary = data.get_path_spine_at_z(z)
		var center_x := float(spine.get("center_x", 0.0))
		var half_w := float(spine.get("half_width", 5.0))
		if half_w < 3.6:
			continue

		var side := -1.0 if (i % 2 == 0) else 1.0
		var x := center_x + side * rng.randf_range(half_w * 0.32, half_w * 0.62)
		if _is_in_bridge_gap(x, z, center_x, bridge_gaps, 2.5, 5.0):
			continue

		var sample: Dictionary = data.sample_height_and_normal(x, z)
		if not bool(sample.get("in_bounds", false)):
			continue
		var radius := rng.randf_range(0.52, 0.84)
		# Keep >= 60% of path width completely open around this boulder.
		if (half_w * 2.0 - radius * 2.0) < half_w * 1.2:
			continue

		var pos := Vector3(x, float(sample.get("y", 0.0)) + radius * 0.28, z)
		if not _is_spot_clear(pos, 4.5, placed_spots):
			continue

		var boulder := RuinProps.build_sandstone_boulder(radius, rng, palette)
		boulder.position = pos
		boulder.rotation = Vector3(
			rng.randf_range(-0.2, 0.2),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.2, 0.2)
		)
		props_root.add_child(boulder)
		placed_spots.append({"pos": pos, "radius": radius + 1.2})
		prop_count += 1

	return prop_count


static func _build_grass_tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 6 crisp crossed/angled blades forming a natural desert scrub tuft.
	var blade_count := 6
	for b in range(blade_count):
		var angle := (float(b) / float(blade_count)) * TAU + (0.28 if (b % 2 == 0) else -0.18)
		var radial := Vector3(cos(angle), 0.0, sin(angle))
		var tangent := Vector3(-sin(angle), 0.0, cos(angle))

		var root_offset := radial * (0.04 + 0.03 * float(b % 2))
		var blade_h := 0.36 + 0.08 * float((b * 3) % 3)
		var lean := 0.13 + 0.05 * float(b % 2)
		var base_w := 0.042

		var segs := 3
		for s in range(segs):
			var t0 := float(s) / float(segs)
			var t1 := float(s + 1) / float(segs)

			var w0 := base_w * (1.0 - t0 * 0.82)
			var w1 := base_w * (1.0 - t1 * 0.82)

			var arch0 := t0 * t0 * lean
			var arch1 := t1 * t1 * lean
			var c0 := root_offset + radial * arch0 + Vector3(0.0, t0 * blade_h, 0.0)
			var c1 := root_offset + radial * arch1 + Vector3(0.0, t1 * blade_h, 0.0)

			var l0 := c0 - tangent * w0
			var r0 := c0 + tangent * w0
			var l1 := c1 - tangent * w1
			var r1 := c1 + tangent * w1

			st.set_uv(Vector2(0.0, t0))
			st.add_vertex(l0)
			st.set_uv(Vector2(1.0, t0))
			st.add_vertex(r0)
			st.set_uv(Vector2(1.0, t1))
			st.add_vertex(r1)

			st.set_uv(Vector2(0.0, t0))
			st.add_vertex(l0)
			st.set_uv(Vector2(1.0, t1))
			st.add_vertex(r1)
			st.set_uv(Vector2(0.0, t1))
			st.add_vertex(l1)

	st.generate_normals()
	return st.commit()


static func _build_pebble_mesh() -> ArrayMesh:
	# Angular faceted stone mesh (subdivided octahedron depth 1 -> 32 flat-shaded facets).
	var verts: Array[Vector3] = [
		Vector3(0.0, 0.85, 0.0),
		Vector3(1.05, 0.05, 0.0),
		Vector3(0.0, -0.05, 0.95),
		Vector3(-0.92, 0.08, 0.0),
		Vector3(0.0, 0.02, -1.05),
		Vector3(0.0, -0.68, 0.0),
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

	var edge_cache: Dictionary = {}
	var sub_tris: Array[Vector3i] = []
	for t in tris:
		var ab := _pebble_mid(t.x, t.y, verts, edge_cache)
		var bc := _pebble_mid(t.y, t.z, verts, edge_cache)
		var ca := _pebble_mid(t.z, t.x, verts, edge_cache)
		sub_tris.append(Vector3i(t.x, ab, ca))
		sub_tris.append(Vector3i(t.y, bc, ab))
		sub_tris.append(Vector3i(t.z, ca, bc))
		sub_tris.append(Vector3i(ab, bc, ca))

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_bot := Color(0.56, 0.45, 0.30, 1.0)
	var c_top := Color(0.84, 0.72, 0.49, 1.0)

	for t in sub_tris:
		var va := verts[t.x]
		var vb := verts[t.y]
		var vc := verts[t.z]
		st.set_color(c_bot.lerp(c_top, clampf(va.y * 0.5 + 0.5, 0.0, 1.0)))
		st.add_vertex(va)
		st.set_color(c_bot.lerp(c_top, clampf(vb.y * 0.5 + 0.5, 0.0, 1.0)))
		st.add_vertex(vb)
		st.set_color(c_bot.lerp(c_top, clampf(vc.y * 0.5 + 0.5, 0.0, 1.0)))
		st.add_vertex(vc)

	st.generate_normals()
	return st.commit()


static func _pebble_mid(a: int, b: int, verts: Array[Vector3], cache: Dictionary) -> int:
	var lo := mini(a, b)
	var hi := maxi(a, b)
	var key := (lo << 16) | hi
	if cache.has(key):
		return int(cache[key])
	var mid := ((verts[a] + verts[b]) * 0.5)
	var len_val := mid.length()
	if len_val > 0.001:
		mid = mid / len_val * (0.9 + 0.14 * sin(float(lo) * 2.1 + float(hi) * 1.7))
	var idx := verts.size()
	verts.append(mid)
	cache[key] = idx
	return idx


static func _is_in_bridge_gap(
	x: float,
	z: float,
	center_x: float,
	bridge_gaps: Array,
	z_pad: float,
	x_pad: float
) -> bool:
	for g in bridge_gaps:
		if not (g is Dictionary):
			continue
		var gap: Dictionary = g
		var z0 := float(gap.get("z_start", 0.0))
		var z1 := float(gap.get("z_end", 0.0))
		var z_lo := minf(z0, z1) - z_pad
		var z_hi := maxf(z0, z1) + z_pad
		if z >= z_lo and z <= z_hi:
			var hw := float(gap.get("half_width", 3.5)) + x_pad
			if absf(x - center_x) <= hw:
				return true
	return false


static func _is_in_boss_zone(x: float, z: float) -> bool:
	# Keep art_07 ScorpionKingTankBoss clearance near z = -82.0.
	return absf(z + 82.0) < 7.0 and absf(x) < 9.5


static func _is_spot_clear(pos: Vector3, min_dist: float, placed_spots: Array[Dictionary]) -> bool:
	for spot in placed_spots:
		var other_pos: Vector3 = spot["pos"]
		var other_r := float(spot["radius"])
		var req := min_dist + other_r * 0.5
		if pos.distance_squared_to(other_pos) < req * req:
			return false
	return true
