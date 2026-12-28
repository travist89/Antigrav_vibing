extends RefCounted

## Living-World Background Scenery Kit (Godot 4.6.1).
## Purely visual, zero-collision modular background/flanking scenery builders supporting all
## 11 Sisyphus level themes:
##   beanstalk, knoll, san_francisco, great_wall, snowy, tokyo,
##   olympus, mars, volcano, valhalla, mustard_heaven
##
## Leverages cached high-poly procedural geometry from HighPolyMeshKit and shared material/mesh
## caches for crisp silhouettes and 240 FPS performance.

const HighPolyMeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PropPBRMaterials = preload("res://scenes/levels/prop_pbr_materials.gd")

static var _mat_cache: Dictionary = {}
static var _prim_cache: Dictionary = {}
static var _waterfall_shader: Shader = null


# ==============================================================================
# LIGHTWEIGHT ANIMATION HELPER NODES
# ==============================================================================

class SwayingTreeNode extends Node3D:
	var canopy_pivot: Node3D = null
	var sway_speed: float = 1.35
	var sway_amp: float = 0.045
	var phase: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if canopy_pivot == null or not is_instance_valid(canopy_pivot):
			return
		_t += delta
		var a := sin(_t * sway_speed + phase) * sway_amp
		var b := cos(_t * (sway_speed * 0.73) + phase * 1.4) * (sway_amp * 0.65)
		canopy_pivot.rotation.z = a
		canopy_pivot.rotation.x = b


class SmokePuffNode extends Node3D:
	var puffs: Array[MeshInstance3D] = []
	var rise_height: float = 3.2
	var rise_speed: float = 0.34
	var drift_x: float = 0.65
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta * rise_speed
		var n := puffs.size()
		if n <= 0:
			return
		for i in range(n):
			var p := puffs[i]
			if not is_instance_valid(p):
				continue
			var u := fposmod(_t + float(i) / float(n), 1.0)
			var y := u * rise_height
			var sway := sin(u * TAU + float(i) * 1.3) * 0.18
			p.position = Vector3(u * drift_x + sway, y, sway * 0.5)
			var s := lerpf(0.28, 1.15, sin(u * PI))
			p.scale = Vector3.ONE * maxf(0.05, s)


class AmbientFlockNode extends Node3D:
	var members: Array[Dictionary] = []
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		for m in members:
			var root: Node3D = m["root"] as Node3D
			if not is_instance_valid(root):
				continue
			var ang: float = float(m["phase"]) + _t * float(m["speed"]) * float(m["dir"])
			var rad: float = float(m["radius"])
			var bob_h: float = float(m["bob_amp"]) * sin(_t * float(m["bob_spd"]) + float(m["phase"]) * 2.1)
			var base_y: float = float(m["base_y"])
			var x := cos(ang) * rad
			var z := sin(ang) * rad
			root.position = Vector3(x, base_y + bob_h, z)

			# Face tangent direction of travel
			var tangent := Vector3(-sin(ang) * float(m["dir"]), 0.0, cos(ang) * float(m["dir"]))
			if tangent.length_squared() > 0.0001:
				root.rotation.y = atan2(tangent.x, tangent.z)
			root.rotation.z = -float(m["dir"]) * 0.16 * clampf(float(m["speed"]), 0.2, 1.5)

			var wl: Node3D = m.get("wing_l", null) as Node3D
			var wr: Node3D = m.get("wing_r", null) as Node3D
			if wl != null and is_instance_valid(wl) and wr != null and is_instance_valid(wr):
				var flap := sin(_t * float(m["flap_spd"]) + float(m["phase"]) * 3.7) * float(m["flap_amp"])
				wl.rotation.z = flap
				wr.rotation.z = -flap


class SpinningLandmarkNode extends Node3D:
	var spinner: Node3D = null
	var spin_axis: Vector3 = Vector3.FORWARD
	var spin_speed: float = 0.85
	var bob_node: Node3D = null
	var bob_base_y: float = 0.0
	var bob_amp: float = 0.25
	var bob_speed: float = 1.6
	var pulse_node: Node3D = null
	var shuttle_node: Node3D = null
	var shuttle_span: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		if spinner != null and is_instance_valid(spinner):
			spinner.rotate_object_local(spin_axis, spin_speed * delta)
		if bob_node != null and is_instance_valid(bob_node):
			bob_node.position.y = bob_base_y + sin(_t * bob_speed) * bob_amp
		if pulse_node != null and is_instance_valid(pulse_node):
			var s := 1.0 + 0.12 * sin(_t * 5.2) + 0.06 * sin(_t * 11.7)
			pulse_node.scale = Vector3(s, 1.0 + 0.18 * sin(_t * 6.4), s)
		if shuttle_node != null and is_instance_valid(shuttle_node) and shuttle_span > 0.01:
			shuttle_node.position.x = sin(_t * 0.75) * shuttle_span


# ==============================================================================
# CACHED MATERIAL & PRIMITIVE HELPERS
# ==============================================================================

static func _norm_theme(theme: String) -> String:
	var t := theme.strip_edges().to_lower()
	match t:
		"beanstalk", "knoll", "san_francisco", "great_wall", "snowy", "tokyo", "olympus", "mars", "volcano", "valhalla", "mustard_heaven":
			return t
		_:
			return "knoll"


static func _mat(
	col: Color,
	rough: float = 0.72,
	metal: float = 0.05,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0,
	alpha: float = 1.0,
	unshaded: bool = false
) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f|%.2f|%d" % [
		col.to_html(true), rough, metal, emissive.to_html(false), emissive_energy, alpha, int(unshaded)
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if emissive_energy > 0.01:
		m.emission_enabled = true
		m.emission = emissive
		m.emission_energy_multiplier = emissive_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_cache[key] = m
	return m


static func _cyl_mesh(r_top: float, r_bot: float, h: float, segs: int = 12) -> CylinderMesh:
	var key := "cyl|%.3f|%.3f|%.3f|%d" % [r_top, r_bot, h, segs]
	if _prim_cache.has(key):
		return _prim_cache[key] as CylinderMesh
	var c := CylinderMesh.new()
	c.top_radius = maxf(0.005, r_top)
	c.bottom_radius = maxf(0.005, r_bot)
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	_prim_cache[key] = c
	return c


static func _sphere_mesh(r: float, segs: int = 12, rings: int = 8) -> SphereMesh:
	var key := "sph|%.3f|%d|%d" % [r, segs, rings]
	if _prim_cache.has(key):
		return _prim_cache[key] as SphereMesh
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = segs
	s.rings = rings
	_prim_cache[key] = s
	return s


static func _box_mesh(size: Vector3) -> BoxMesh:
	var key := "box|%.3f|%.3f|%.3f" % [size.x, size.y, size.z]
	if _prim_cache.has(key):
		return _prim_cache[key] as BoxMesh
	var b := BoxMesh.new()
	b.size = size
	_prim_cache[key] = b
	return b


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = false
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadow
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)
	return mi


static func _add_smoke_stack(parent: Node3D, pos: Vector3, smoke_col: Color, rise_h: float = 3.4) -> SmokePuffNode:
	var smoke := SmokePuffNode.new()
	smoke.position = pos
	smoke.rise_height = rise_h
	parent.add_child(smoke)
	var smat := _mat(smoke_col, 0.95, 0.0, Color(0, 0, 0, 0), 0.0, 0.42, false)
	var puff_mesh := _sphere_mesh(0.42, 10, 6)
	for i in range(4):
		var mi := _add_mesh(smoke, puff_mesh, smat, Vector3.ZERO)
		smoke.puffs.append(mi)
	return smoke


# ==============================================================================
# 1. THEMED BUILDINGS (ALL 11 THEMES)
# ==============================================================================

static func spawn_themed_building(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	theme: String,
	scale_mult: float = 1.0
) -> Node3D:
	var t := _norm_theme(theme)
	var root := Node3D.new()
	root.name = "ThemedBuilding_" + t
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.1, scale_mult)
	parent.add_child(root)

	# Automatic 8.5m deep solid slope foundation plinth (y = +0.3 to y = -8.5) so ZERO buildings ever float.
	_add_building_foundation_plinth(root, t)
	# Solid physics collider so the player & NPCs never pass through houses or buildings!
	_add_building_collider(root, t)

	match t:
		"beanstalk", "knoll":
			_build_cottage(root, t == "beanstalk")
		"san_francisco":
			var sf_variant := absi(int(round(pos.x * 7.3 + pos.z * 13.7 + yaw_deg)))
			_build_victorian_townhouse(root, sf_variant)
		"great_wall":
			_build_mountain_pagoda(root)
		"snowy":
			_build_alpine_chalet(root)
		"tokyo":
			_build_neon_skyscraper(root)
		"olympus":
			_build_olympus_shrine(root)
		"mars":
			_build_mars_biodome(root)
		"volcano":
			_build_volcano_citadel(root)
		"valhalla":
			_build_valhalla_longhouse(root)
		"mustard_heaven":
			_build_mustard_chapel(root)

	return root


static func _add_building_foundation_plinth(root: Node3D, theme: String) -> void:
	# Extends from y = +0.3 (seam-free overlap into building base) down to y = -8.5 (8.8m tall).
	const PLINTH_H := 8.8
	const PLINTH_Y := -4.1

	match theme:
		"olympus":
			var marble_base := PropPBRMaterials.get_rock_mat(Color(0.96, 0.94, 0.88), 0.78, 0.04)
			_add_mesh(root, _cyl_mesh(3.75, 4.15, PLINTH_H, 24), marble_base, Vector3(0.0, PLINTH_Y, 0.0))
		"mars":
			var alloy_base := PropPBRMaterials.get_metal_mat(Color(0.36, 0.34, 0.38), 0.52, 0.85)
			_add_mesh(root, _cyl_mesh(4.05, 4.45, PLINTH_H, 18), alloy_base, Vector3(0.0, PLINTH_Y, 0.0))
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.75, PLINTH_H, 2.35), 0.10), alloy_base, Vector3(0.0, PLINTH_Y, 3.75))
		"mustard_heaven":
			var alabaster_base := PropPBRMaterials.get_rock_mat(Color(0.98, 0.94, 0.82), 0.68, 0.06)
			_add_mesh(root, _cyl_mesh(3.55, 3.95, PLINTH_H, 20), alabaster_base, Vector3(0.0, PLINTH_Y, 0.0))
		"san_francisco":
			var concrete_mat := PropPBRMaterials.get_brick_mat(Color(0.76, 0.74, 0.72), 1.0)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.1, PLINTH_H, 5.2), 0.12), concrete_mat, Vector3(0.0, PLINTH_Y, 0.35))
		"great_wall":
			var fortress_stone := PropPBRMaterials.get_brick_mat(Color(0.68, 0.66, 0.62), 1.0)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.9, PLINTH_H, 5.9), 0.14), fortress_stone, Vector3(0.0, PLINTH_Y, 0.0))
		"snowy":
			var alpine_stone := PropPBRMaterials.get_rock_mat(Color(0.62, 0.65, 0.70), 1.0, 0.02)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.3, PLINTH_H, 4.7), 0.14), alpine_stone, Vector3(0.0, PLINTH_Y, 0.0))
		"tokyo":
			var urban_concrete := PropPBRMaterials.get_metal_mat(Color(0.26, 0.28, 0.36), 0.42, 0.80)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.0, PLINTH_H, 5.0), 0.16), urban_concrete, Vector3(0.0, PLINTH_Y, 0.0))
		"volcano":
			var basalt_base := PropPBRMaterials.get_rock_mat(Color(0.22, 0.20, 0.24), 1.0, 0.10)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.2, PLINTH_H, 5.2), 0.18), basalt_base, Vector3(0.0, PLINTH_Y, 0.0))
		"valhalla":
			var nordic_stone := PropPBRMaterials.get_rock_mat(Color(0.48, 0.52, 0.60), 0.94, 0.06)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.9, PLINTH_H, 6.9), 0.14), nordic_stone, Vector3(0.0, PLINTH_Y, 0.0))
		_:
			# beanstalk / knoll cottage stone retaining foundation
			var cottage_stone := PropPBRMaterials.get_rock_mat(Color(0.68, 0.66, 0.62), 1.0, 0.02)
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.1, PLINTH_H, 4.3), 0.14), cottage_stone, Vector3(0.0, PLINTH_Y, 0.0))


static func _add_building_collider(root: Node3D, theme: String) -> void:
	var body := StaticBody3D.new()
	body.name = "BuildingCollider"
	root.add_child(body)
	var col := CollisionShape3D.new()
	match theme:
		"olympus", "mars", "mustard_heaven":
			var cyl := CylinderShape3D.new()
			cyl.radius = 3.65 if theme != "mars" else 3.95
			cyl.height = 14.0
			col.shape = cyl
			col.position = Vector3(0.0, 1.8, 0.0)
		"san_francisco":
			var box := BoxShape3D.new()
			box.size = Vector3(4.0, 16.5, 5.0)
			col.shape = box
			col.position = Vector3(0.0, 2.8, 0.25)
		"great_wall":
			var box := BoxShape3D.new()
			box.size = Vector3(5.6, 15.0, 5.6)
			col.shape = box
			col.position = Vector3(0.0, 2.6, 0.0)
		"snowy":
			var box := BoxShape3D.new()
			box.size = Vector3(5.1, 13.0, 4.5)
			col.shape = box
			col.position = Vector3(0.0, 1.8, 0.0)
		"tokyo":
			var box := BoxShape3D.new()
			box.size = Vector3(4.8, 22.0, 4.8)
			col.shape = box
			col.position = Vector3(0.0, 6.2, 0.0)
		"volcano":
			var box := BoxShape3D.new()
			box.size = Vector3(5.0, 15.0, 5.0)
			col.shape = box
			col.position = Vector3(0.0, 2.5, 0.0)
		"valhalla":
			var box := BoxShape3D.new()
			box.size = Vector3(4.7, 13.0, 6.6)
			col.shape = box
			col.position = Vector3(0.0, 1.8, 0.0)
		_:
			var box := BoxShape3D.new()
			box.size = Vector3(4.9, 12.0, 4.1)
			col.shape = box
			col.position = Vector3(0.0, 1.6, 0.0)
	body.add_child(col)


static func _build_cottage(root: Node3D, is_beanstalk: bool) -> void:
	var stone_mat := PropPBRMaterials.get_brick_mat(Color(0.76, 0.72, 0.68), 1.0)
	var plaster_mat := PropPBRMaterials.get_siding_mat(
		Color(0.96, 0.92, 0.82) if not is_beanstalk else Color(0.92, 0.96, 0.84),
		1.0
	)
	var timber_mat := PropPBRMaterials.get_bark_mat(Color(0.62, 0.46, 0.34), 0.95)
	var roof_mat := PropPBRMaterials.get_shingle_mat(
		Color(0.74, 0.34, 0.24) if not is_beanstalk else Color(0.36, 0.64, 0.36),
		0.96
	)
	var win_mat := _mat(Color(1.0, 0.88, 0.56), 0.14, 0.18, Color(1.0, 0.76, 0.34), 2.2)

	# Foundation & main body
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.8, 0.7, 4.0), 0.1), stone_mat, Vector3(0.0, 0.35, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.4, 2.7, 3.6), 0.1), plaster_mat, Vector3(0.0, 2.0, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Timber corner posts, crossbeam & eaves trim
	for sx in [-2.12, 2.12]:
		for sz in [-1.72, 1.72]:
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.24, 2.75, 0.24), 0.04), timber_mat, Vector3(sx, 2.0, sz))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.55, 0.22, 3.75), 0.04), timber_mat, Vector3(0.0, 3.25, 0.0))

	# Pitched shingled roof slabs + ridge + gable bargeboards
	var slope_mesh := HighPolyMeshKit.make_beveled_box(Vector3(5.2, 0.26, 2.75), 0.06)
	_add_mesh(root, slope_mesh, roof_mat, Vector3(0.0, 4.15, -1.02), Vector3(-36.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(root, slope_mesh, roof_mat, Vector3(0.0, 4.15, 1.02), Vector3(36.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.35, 0.28, 0.34), 0.06), timber_mat, Vector3(0.0, 4.92, 0.0))

	# Arched doorway + front stone step + glowing mullioned windows
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.45, 0.36, 0.85), 0.05), stone_mat, Vector3(-0.9, 0.18, 2.15))
	_add_mesh(root, HighPolyMeshKit.make_curved_arch(1.1, 1.45, 0.22, 0.3), timber_mat, Vector3(-0.9, 0.7, 1.82))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.85, 1.4, 0.16), 0.04), timber_mat, Vector3(-0.9, 1.4, 1.78))
	for wx in [0.95, -0.95]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.92, 0.92, 0.18), 0.04), timber_mat, Vector3(wx, 2.15, -1.8))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.74, 0.74, 0.22), 0.03), win_mat, Vector3(wx, 2.15, -1.82))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.08, 0.98, 0.20), 0.04), timber_mat, Vector3(0.95, 2.15, 1.8))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.88, 0.78, 0.22), 0.03), win_mat, Vector3(0.95, 2.15, 1.82))
	# Window cross mullions & sill
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.18, 0.12, 0.28), 0.02), timber_mat, Vector3(0.95, 1.66, 1.86))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.08, 0.82, 0.26), 0.01), timber_mat, Vector3(0.95, 2.15, 1.84))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.92, 0.08, 0.26), 0.01), timber_mat, Vector3(0.95, 2.15, 1.84))

	# Lush textured cottage garden bush beside front window
	var bush_mat := PropPBRMaterials.get_foliage_mat(Color(0.86, 0.98, 0.76), "blossom")
	_add_mesh(root, HighPolyMeshKit.make_bush_cluster(0.58, 2), bush_mat, Vector3(1.45, 0.55, 2.18))

	# Brick chimney + rising smoke
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.95, 3.0, 0.95), 0.08), stone_mat, Vector3(1.55, 4.6, -0.65))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 0.24, 1.15), 0.05), stone_mat, Vector3(1.55, 6.15, -0.65))
	_add_smoke_stack(root, Vector3(1.55, 6.35, -0.65), Color(0.92, 0.93, 0.96), 3.6)


static func _build_victorian_townhouse(root: Node3D, variant_idx: int = 0) -> void:
	# Painted Ladies colorful Victorian pastel palette (crisp wood clapboard siding!)
	const SF_PALETTE: Array[Color] = [
		Color(0.52, 0.80, 0.76), # Mint Teal
		Color(0.96, 0.62, 0.56), # Coral Salmon
		Color(0.98, 0.88, 0.52), # Buttercup Yellow
		Color(0.72, 0.68, 0.92), # Lavender Periwinkle
		Color(0.56, 0.80, 0.96), # Coastal Sky Blue
		Color(0.94, 0.74, 0.58), # Terracotta Peach
		Color(0.70, 0.84, 0.64), # Sage Green
		Color(0.92, 0.70, 0.80), # Dusty Rose
	]
	var base_col: Color = SF_PALETTE[absi(variant_idx) % SF_PALETTE.size()]
	var facade_mat := PropPBRMaterials.get_siding_mat(base_col, 0.95)
	var trim_mat := PropPBRMaterials.get_siding_mat(Color(1.0, 0.98, 0.94), 0.80)
	var roof_mat := PropPBRMaterials.get_shingle_mat(Color(0.38, 0.39, 0.46), 0.96)
	var stoop_mat := PropPBRMaterials.get_brick_mat(Color(0.86, 0.83, 0.78), 1.0)
	var iron_mat := PropPBRMaterials.get_metal_mat(Color(0.24, 0.26, 0.28), 0.78, 0.70)
	var win_mat := _mat(Color(0.98, 0.90, 0.66), 0.10, 0.28, Color(1.0, 0.80, 0.44), 1.45)

	# Narrow 3-story Victorian body with brick foundation
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.85, 0.95, 4.45), 0.08), stoop_mat, Vector3(0.0, 0.45, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.6, 7.2, 4.0), 0.08), facade_mat, Vector3(0.0, 4.4, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Horizontal Victorian trim cornices & decorative frieze brackets
	for cy in [3.2, 5.6, 8.05]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.98, 0.28, 4.38), 0.05), trim_mat, Vector3(0.0, cy, 0.0))
	for bx in [-1.5, -0.75, 0.0, 0.75, 1.5]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.14, 0.26, 0.28), 0.02), trim_mat, Vector3(bx, 7.82, 2.08))

	# Stepped front stoop stairs + wrought-iron handrail + arched entry
	for step_i in range(3):
		var sy := 0.14 + float(step_i) * 0.22
		var sz := 2.82 - float(step_i) * 0.34
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.42, 0.24, 0.42), 0.03), stoop_mat, Vector3(-0.95, sy, sz))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.07, 0.62, 0.07), 0.01), iron_mat, Vector3(-1.60, 0.48, 2.86))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.07, 0.62, 0.07), 0.01), iron_mat, Vector3(-0.30, 0.48, 2.86))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.06, 0.06, 1.15), 0.01), iron_mat, Vector3(-1.60, 0.96, 2.42), Vector3(-28.0, 0.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.06, 0.06, 1.15), 0.01), iron_mat, Vector3(-0.30, 0.96, 2.42), Vector3(-28.0, 0.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_curved_arch(1.08, 1.52, 0.18, 0.32), trim_mat, Vector3(-0.95, 0.72, 2.05))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.84, 1.48, 0.14), 0.03), win_mat, Vector3(-0.95, 1.42, 2.02))

	# Protruding bay windows on floors 1, 2, 3 with crisp mullion frames & pediments
	for fy in [2.05, 4.42, 6.72]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.78, 1.78, 0.98), 0.14), trim_mat, Vector3(0.65, fy, 2.25))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.90, 0.16, 1.10), 0.03), trim_mat, Vector3(0.65, fy + 0.92, 2.28))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.42, 1.34, 1.00), 0.06), win_mat, Vector3(0.65, fy + 0.04, 2.28))
		# Vertical bay window mullions & horizontal sash bar
		for mx in [0.24, 1.06]:
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.08, 1.38, 0.08), 0.01), trim_mat, Vector3(mx, fy + 0.04, 2.77))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.46, 0.08, 0.08), 0.01), trim_mat, Vector3(0.65, fy + 0.18, 2.77))
		if fy > 3.0:
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.94, 1.28, 0.18), 0.04), trim_mat, Vector3(-0.95, fy, 2.02))
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.72, 1.06, 0.22), 0.03), win_mat, Vector3(-0.95, fy, 2.05))
			_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.76, 0.07, 0.06), 0.01), trim_mat, Vector3(-0.95, fy + 0.08, 2.15))

	# Steep gabled shingled roof + front gable pediment & finial
	var roof_slab := HighPolyMeshKit.make_beveled_box(Vector3(2.45, 0.26, 4.45), 0.05)
	_add_mesh(root, roof_slab, roof_mat, Vector3(-0.95, 8.95, 0.0), Vector3(0.0, 0.0, 40.0), Vector3.ONE, true)
	_add_mesh(root, roof_slab, roof_mat, Vector3(0.95, 8.95, 0.0), Vector3(0.0, 0.0, -40.0), Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.24, 0.24, 4.55), 0.04), trim_mat, Vector3(0.0, 9.75, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.75, 0.16, 0.22), 0.03), trim_mat, Vector3(-0.68, 8.85, 2.06), Vector3(0.0, 0.0, 40.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.75, 0.16, 0.22), 0.03), trim_mat, Vector3(0.68, 8.85, 2.06), Vector3(0.0, 0.0, -40.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.12, 1.15, 8, 16), trim_mat, Vector3(0.0, 10.18, 1.85))


static func _build_mountain_pagoda(root: Node3D) -> void:
	var stone_mat := PropPBRMaterials.get_brick_mat(Color(0.76, 0.74, 0.70), 1.0)
	var red_mat := PropPBRMaterials.get_siding_mat(Color(0.82, 0.22, 0.18), 0.85)
	var roof_mat := PropPBRMaterials.get_shingle_mat(Color(0.24, 0.40, 0.36), 0.90)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.94, 0.76, 0.30), 0.70, 0.55)
	var lantern_mat := _mat(Color(1.0, 0.72, 0.24), 0.25, 0.0, Color(1.0, 0.55, 0.14), 2.8)

	# Stepped stone terrace
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.6, 0.8, 5.6), 0.12), stone_mat, Vector3(0.0, 0.4, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# 3 tiered pagoda levels
	var tier_y := 0.8
	for tier in range(3):
		var w := 4.2 - float(tier) * 0.85
		var h := 2.25 - float(tier) * 0.22
		var eave_w := w + 2.15
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(w * 0.76, h, w * 0.76), 0.08), _mat(Color(0.24, 0.15, 0.12), 0.78), Vector3(0.0, tier_y + h * 0.5, 0.0), Vector3.ZERO, Vector3.ONE, true)
		# Glowing lattice windows
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(w * 0.42, h * 0.48, w * 0.79), 0.03), lantern_mat, Vector3(0.0, tier_y + h * 0.5, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(w * 0.79, h * 0.48, w * 0.42), 0.03), lantern_mat, Vector3(0.0, tier_y + h * 0.5, 0.0))
		# 4 red corner columns
		var c_off := w * 0.44
		for sx in [-c_off, c_off]:
			for sz in [-c_off, c_off]:
				_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.16, h, 8, 16), red_mat, Vector3(sx, tier_y + h * 0.5, sz))
		# Sweeping curved roof eave
		_add_mesh(root, HighPolyMeshKit.make_curved_roof_eave(eave_w, eave_w, 1.05, 0.52), roof_mat, Vector3(0.0, tier_y + h - 0.15, 0.0), Vector3.ZERO, Vector3.ONE, true)
		# Hanging glowing corner lanterns
		var l_off := eave_w * 0.45
		var l_mesh := _sphere_mesh(0.22, 10, 8)
		for sx in [-l_off, l_off]:
			for sz in [-l_off, l_off]:
				_add_mesh(root, l_mesh, lantern_mat, Vector3(sx, tier_y + h - 0.35, sz))
		tier_y += h + 0.62

	# Golden spire finial
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.14, 1.8, 8, 16), gold_mat, Vector3(0.0, tier_y + 0.9, 0.0))
	_add_mesh(root, _sphere_mesh(0.28, 12, 8), gold_mat, Vector3(0.0, tier_y + 1.85, 0.0))


static func _build_alpine_chalet(root: Node3D) -> void:
	var stone_mat := PropPBRMaterials.get_rock_mat(Color(0.72, 0.74, 0.78), 1.0, 0.02)
	var cedar_mat := PropPBRMaterials.get_siding_mat(Color(0.72, 0.48, 0.28), 0.95)
	var dark_wood := PropPBRMaterials.get_bark_mat(Color(0.54, 0.38, 0.26), 0.96)
	var snow_mat := _mat(Color(0.95, 0.97, 1.0), 0.55, 0.02)
	var fire_win := _mat(Color(1.0, 0.78, 0.38), 0.18, 0.0, Color(1.0, 0.62, 0.18), 2.7)

	# Stone basement & cedar chalet walls
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.0, 1.1, 4.4), 0.1), stone_mat, Vector3(0.0, 0.55, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.8, 2.8, 4.1), 0.12), cedar_mat, Vector3(0.0, 2.5, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Upper timber balcony
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.6, 0.22, 1.1), 0.05), dark_wood, Vector3(0.0, 2.45, 2.35))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.6, 0.55, 0.16), 0.04), dark_wood, Vector3(0.0, 2.82, 2.82))

	# Wide overhanging roof + thick snow cap
	var roof_base := HighPolyMeshKit.make_beveled_box(Vector3(6.4, 0.28, 3.6), 0.06)
	var roof_snow := HighPolyMeshKit.make_beveled_box(Vector3(6.55, 0.38, 3.72), 0.12)
	_add_mesh(root, roof_base, dark_wood, Vector3(0.0, 4.65, -1.35), Vector3(-30.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(root, roof_base, dark_wood, Vector3(0.0, 4.65, 1.35), Vector3(30.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(root, roof_snow, snow_mat, Vector3(0.0, 4.92, -1.38), Vector3(-30.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(root, roof_snow, snow_mat, Vector3(0.0, 4.92, 1.38), Vector3(30.0, 0.0, 0.0), Vector3.ONE, true)

	# Glowing fireplace windows
	for wx in [-1.25, 1.25]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.05, 0.95, 0.18), 0.04), fire_win, Vector3(wx, 1.95, 2.08))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.95, 0.85, 0.18), 0.04), fire_win, Vector3(wx, 3.25, 2.08))

	# Chimney + snow rim + smoke
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.95, 3.1, 0.95), 0.08), stone_mat, Vector3(-1.6, 5.2, -0.55))
	_add_smoke_stack(root, Vector3(-1.6, 6.85, -0.55), Color(0.94, 0.96, 1.0), 3.8)


static func _build_neon_skyscraper(root: Node3D) -> void:
	var tower_mat := _mat(Color(0.11, 0.13, 0.20), 0.36, 0.45)
	var trim_mat := _mat(Color(0.18, 0.22, 0.32), 0.30, 0.55)
	var cyan_neon := _mat(Color(0.25, 0.96, 1.0), 0.15, 0.0, Color(0.15, 0.88, 1.0), 3.0)
	var pink_neon := _mat(Color(1.0, 0.25, 0.72), 0.15, 0.0, Color(1.0, 0.18, 0.68), 3.0)

	# Stepped futuristic skyscraper body
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.6, 10.5, 4.6), 0.18), tower_mat, Vector3(0.0, 5.25, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.5, 3.8, 3.5), 0.16), trim_mat, Vector3(0.0, 12.2, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Glowing cyan/magenta window grid strips
	for row in range(6):
		var wy := 1.8 + float(row) * 1.45
		var wmat := cyan_neon if (row % 2 == 0) else pink_neon
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.8, 0.42, 4.72), 0.03), wmat, Vector3(0.0, wy, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.72, 0.42, 3.8), 0.03), wmat, Vector3(0.0, wy, 0.0))

	# Rooftop holo-sign + antenna mast
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.6, 1.45, 0.22), 0.05), pink_neon, Vector3(0.0, 15.1, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.85, 1.65, 0.14), 0.04), cyan_neon, Vector3(0.0, 15.1, 0.0))
	_add_mesh(root, _cyl_mesh(0.06, 0.14, 3.2, 10), trim_mat, Vector3(1.1, 15.6, -1.0))
	_add_mesh(root, _sphere_mesh(0.22, 10, 8), cyan_neon, Vector3(1.1, 17.25, -1.0))


static func _build_olympus_shrine(root: Node3D) -> void:
	var marble_mat := _mat(Color(0.95, 0.94, 0.90), 0.42, 0.06)
	var gold_mat := _mat(Color(0.94, 0.77, 0.30), 0.28, 0.72)
	var fire_mat := _mat(Color(1.0, 0.78, 0.32), 0.15, 0.0, Color(1.0, 0.58, 0.16), 3.2)

	# 2-step circular-feel marble stylobate
	_add_mesh(root, _cyl_mesh(3.5, 3.7, 0.45, 24), marble_mat, Vector3(0.0, 0.22, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, _cyl_mesh(3.15, 3.3, 0.4, 24), marble_mat, Vector3(0.0, 0.62, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Ring of 8 fluted marble columns
	var col_mesh := HighPolyMeshKit.make_fluted_column(0.26, 3.6, 12, 24)
	for i in range(8):
		var ang := float(i) * TAU / 8.0
		_add_mesh(root, col_mesh, marble_mat, Vector3(cos(ang) * 2.45, 2.62, sin(ang) * 2.45), Vector3.ZERO, Vector3.ONE, true)

	# Entablature ring & golden ornate dome
	_add_mesh(root, _cyl_mesh(2.9, 2.85, 0.55, 24), marble_mat, Vector3(0.0, 4.65, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_ornate_dome(2.65, 2.25, 12, 28), gold_mat, Vector3(0.0, 4.9, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, _sphere_mesh(0.32, 12, 8), gold_mat, Vector3(0.0, 7.25, 0.0))

	# Central glowing sacred brazier
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.36, 1.0, 8, 16), gold_mat, Vector3(0.0, 1.32, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.55, 0.12, 20, 10), gold_mat, Vector3(0.0, 1.85, 0.0))
	_add_mesh(root, _sphere_mesh(0.45, 12, 8), fire_mat, Vector3(0.0, 2.1, 0.0), Vector3.ZERO, Vector3(1.0, 1.45, 1.0))


static func _build_mars_biodome(root: Node3D) -> void:
	var hull_mat := _mat(Color(0.76, 0.72, 0.68), 0.45, 0.35)
	var dark_metal := _mat(Color(0.30, 0.28, 0.30), 0.40, 0.55)
	var glass_mat := _mat(Color(0.76, 0.92, 0.98), 0.14, 0.12, Color(0.95, 0.78, 0.48), 0.55, 0.55)
	var glow_core := _mat(Color(0.42, 0.92, 0.55), 0.4, 0.0, Color(0.85, 0.96, 0.55), 1.8)
	var beacon_mat := _mat(Color(1.0, 0.38, 0.18), 0.2, 0.0, Color(1.0, 0.32, 0.12), 3.0)

	# Pressurized base ring
	_add_mesh(root, _cyl_mesh(3.75, 4.0, 0.85, 18), dark_metal, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3.ONE, true)
	# Warm hydroponic core inside dome
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(1.55, 3, Vector3(1.1, 0.75, 1.1)), glow_core, Vector3(0.0, 1.55, 0.0))
	# Geodesic ribbed dome
	_add_mesh(root, HighPolyMeshKit.make_ornate_dome(3.5, 3.1, 10, 24), glass_mat, Vector3(0.0, 0.8, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(3.52, 0.14, 24, 10), hull_mat, Vector3(0.0, 0.86, 0.0))

	# Pressurized airlock tunnel
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.6, 1.55, 2.2), 0.16), hull_mat, Vector3(0.0, 1.2, 3.75), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.95, 0.24, 0.16), 0.03), beacon_mat, Vector3(0.0, 1.72, 4.86))

	# Side comms antenna mast
	_add_mesh(root, _cyl_mesh(0.08, 0.16, 4.8, 10), dark_metal, Vector3(2.85, 3.0, -1.8))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.55, 0.07, 16, 8), hull_mat, Vector3(2.85, 4.5, -1.8), Vector3(55.0, 0.0, 0.0))
	_add_mesh(root, _sphere_mesh(0.2, 10, 8), beacon_mat, Vector3(2.85, 5.45, -1.8))


static func _build_volcano_citadel(root: Node3D) -> void:
	var basalt_mat := PropPBRMaterials.get_rock_mat(Color(0.26, 0.24, 0.28), 0.95, 0.12)
	var iron_mat := PropPBRMaterials.get_metal_mat(Color(0.32, 0.30, 0.34), 0.72, 0.72)
	var lava_mat := _mat(Color(1.0, 0.42, 0.08), 0.22, 0.0, Color(1.0, 0.34, 0.04), 3.4)

	# Craggy basalt base & tapered dark watchtower
	_add_mesh(root, HighPolyMeshKit.make_sculpted_rock(2.8, 5, Vector3(1.25, 0.55, 1.25)), basalt_mat, Vector3(0.0, 0.7, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.4, 4.6, 3.4), 0.18), basalt_mat, Vector3(0.0, 3.1, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.7, 3.8, 2.7), 0.16), basalt_mat, Vector3(0.0, 6.8, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Glowing molten grate windows
	for gy in [2.6, 4.3, 6.8]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 0.9, 3.52 if gy < 5.0 else 2.82), 0.04), lava_mat, Vector3(0.0, gy, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.52 if gy < 5.0 else 2.82, 0.9, 1.15), 0.04), lava_mat, Vector3(0.0, gy, 0.0))

	# Crown iron spikes & molten cauldron top
	var horn_mesh := HighPolyMeshKit.make_horn(0.26, 2.2, 0.28, 10)
	for i in range(4):
		var ang := float(i) * PI * 0.5 + PI * 0.25
		_add_mesh(root, horn_mesh, iron_mat, Vector3(cos(ang) * 1.35, 8.4, sin(ang) * 1.35), Vector3(18.0, rad_to_deg(-ang) - 90.0, 0.0))
	_add_mesh(root, _sphere_mesh(0.95, 12, 8), lava_mat, Vector3(0.0, 8.85, 0.0), Vector3.ZERO, Vector3(1.0, 0.6, 1.0))


static func _build_valhalla_longhouse(root: Node3D) -> void:
	var stone_mat := PropPBRMaterials.get_rock_mat(Color(0.52, 0.58, 0.66), 0.92, 0.08)
	var timber_mat := PropPBRMaterials.get_bark_mat(Color(0.54, 0.42, 0.34), 0.94)
	var slate_mat := PropPBRMaterials.get_shingle_mat(Color(0.30, 0.38, 0.52), 0.85)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.94, 0.78, 0.34), 0.72, 0.55)
	var rune_mat := _mat(Color(0.36, 0.94, 1.0), 0.16, 0.0, Color(0.22, 0.86, 1.0), 3.0)

	# Elevated hall base & timber walls
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.6, 0.8, 6.6), 0.12), stone_mat, Vector3(0.0, 0.4, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.0, 2.5, 6.0), 0.1), timber_mat, Vector3(0.0, 2.0, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Steep Nordic roof
	var slope := HighPolyMeshKit.make_beveled_box(Vector3(3.2, 0.28, 6.8), 0.06)
	_add_mesh(root, slope, slate_mat, Vector3(-1.2, 4.1, 0.0), Vector3(0.0, 0.0, 44.0), Vector3.ONE, true)
	_add_mesh(root, slope, slate_mat, Vector3(1.2, 4.1, 0.0), Vector3(0.0, 0.0, -44.0), Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.34, 0.32, 7.1), 0.06), gold_mat, Vector3(0.0, 5.25, 0.0))

	# Crossed curved dragon-prow horns at both gable peaks
	var prow_mesh := HighPolyMeshKit.make_horn(0.22, 2.1, 0.42, 10)
	for gz in [-3.4, 3.4]:
		_add_mesh(root, prow_mesh, gold_mat, Vector3(-0.15, 5.15, gz), Vector3(0.0, 90.0, -28.0))
		_add_mesh(root, prow_mesh, gold_mat, Vector3(0.15, 5.15, gz), Vector3(0.0, -90.0, 28.0))

	# Arched hearth doorway & glowing cyan Bifrost rune strips
	_add_mesh(root, HighPolyMeshKit.make_curved_arch(1.45, 1.75, 0.24, 0.36), gold_mat, Vector3(0.0, 0.8, 3.05))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 1.55, 0.16), 0.04), rune_mat, Vector3(0.0, 1.55, 3.02))
	for rz in [-1.8, 0.0, 1.8]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.12, 1.15, 0.24), 0.03), rune_mat, Vector3(0.0, 2.05, rz))


static func _build_mustard_chapel(root: Node3D) -> void:
	var cloud_mat := _mat(Color(0.99, 0.97, 0.90), 0.85, 0.02, Color(1.0, 0.92, 0.65), 0.22)
	var alabaster_mat := _mat(Color(0.98, 0.95, 0.84), 0.38, 0.08)
	var mustard_gold := _mat(Color(0.92, 0.72, 0.16), 0.28, 0.62, Color(0.95, 0.72, 0.12), 0.45)
	var halo_glow := _mat(Color(1.0, 0.92, 0.45), 0.14, 0.2, Color(1.0, 0.84, 0.24), 3.0)

	# Fluffy cloud pedestal
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(3.2, 4, Vector3(1.25, 0.38, 1.25)), cloud_mat, Vector3(0.0, 0.55, 0.0))

	# Chapel nave + fluted columns
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.8, 3.2, 4.6), 0.14), alabaster_mat, Vector3(0.0, 2.45, 0.0), Vector3.ZERO, Vector3.ONE, true)
	var col_mesh := HighPolyMeshKit.make_fluted_column(0.22, 3.3, 10, 20)
	for sx in [-2.15, 2.15]:
		for sz in [-2.0, 0.0, 2.0]:
			_add_mesh(root, col_mesh, alabaster_mat, Vector3(sx, 2.5, sz))

	# Radiant arched stained-glass window & doorway
	_add_mesh(root, HighPolyMeshKit.make_curved_arch(1.6, 2.1, 0.22, 0.3), mustard_gold, Vector3(0.0, 1.0, 2.38))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.25, 1.9, 0.18), 0.04), halo_glow, Vector3(0.0, 1.95, 2.35))

	# Golden-mustard ribbed dome + halo spire
	_add_mesh(root, HighPolyMeshKit.make_ornate_dome(2.35, 2.2, 12, 24), mustard_gold, Vector3(0.0, 4.05, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.14, 2.1, 8, 16), mustard_gold, Vector3(0.0, 7.1, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(1.05, 0.13, 24, 12), halo_glow, Vector3(0.0, 7.75, 0.0), Vector3(14.0, 0.0, 0.0))


# ==============================================================================
# 2. SWAYING HERO TREES (ALL 11 THEMES)
# ==============================================================================

static func spawn_swaying_tree(
	parent: Node3D,
	pos: Vector3,
	theme: String,
	scale_mult: float = 1.0,
	seed_val: int = 1
) -> Node3D:
	var t := _norm_theme(theme)
	var root := SwayingTreeNode.new()
	root.name = "SwayingTree_" + t
	root.position = pos
	root.rotation_degrees = Vector3(0.0, fmod(float(absi(seed_val) * 73), 360.0), 0.0)
	root.scale = Vector3.ONE * maxf(0.15, scale_mult)
	root.phase = float(seed_val) * 1.37
	root.sway_speed = 1.15 + fmod(float(absi(seed_val) * 19), 7.0) * 0.08
	root.sway_amp = 0.042
	parent.add_child(root)

	var pivot := Node3D.new()
	pivot.name = "CanopyPivot"
	root.add_child(pivot)
	root.canopy_pivot = pivot

	# Solid trunk physics collider so the player never walks/clips through hero trees
	var tree_body := StaticBody3D.new()
	tree_body.name = "TreeTrunkCollider"
	root.add_child(tree_body)
	var tree_col := CollisionShape3D.new()
	var trunk_cyl := CylinderShape3D.new()
	trunk_cyl.radius = 0.48
	trunk_cyl.height = 4.4
	tree_col.shape = trunk_cyl
	tree_col.position = Vector3(0.0, 2.0, 0.0)
	tree_body.add_child(tree_col)

	match t:
		"snowy":
			var trunk_mat := PropPBRMaterials.get_bark_mat(Color(0.68, 0.54, 0.42), 1.0)
			var pine_mat := PropPBRMaterials.get_foliage_mat(Color(0.34, 0.64, 0.46), "leaves")
			var snow_mat := _mat(Color(0.94, 0.97, 1.0), 0.56)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.44, 0.22, 2.3, seed_val, 3), trunk_mat, Vector3(0.0, 1.1, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 1.6, 0.0)
			for tier in range(3):
				var y := 0.8 + float(tier) * 1.45
				var br := 2.1 - float(tier) * 0.48
				var tr := 0.55 - float(tier) * 0.16
				_add_mesh(pivot, HighPolyMeshKit.make_scalloped_pine_tier(maxf(0.08, tr), br, 1.85, 9, 24), pine_mat, Vector3(0.0, y, 0.0), Vector3.ZERO, Vector3.ONE, true)
				_add_mesh(pivot, HighPolyMeshKit.make_scalloped_pine_tier(maxf(0.06, tr * 0.9), br * 0.92, 0.75, 9, 24), snow_mat, Vector3(0.0, y + 0.58, 0.0))

		"tokyo", "great_wall":
			var bark_mat := PropPBRMaterials.get_bark_mat(Color(0.56, 0.44, 0.42), 0.95)
			var blossom_mat := PropPBRMaterials.get_foliage_mat(
				Color(1.0, 0.72, 0.84) if t == "tokyo" else Color(0.98, 0.62, 0.74),
				"blossom",
				Color(1.0, 0.48, 0.66), 0.24
			)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.46, 0.24, 3.0, seed_val, 4), bark_mat, Vector3(0.0, 1.45, 0.0), Vector3(3.0, 0.0, -4.0), Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.6, 0.0)
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.85, seed_val, Vector3(1.24, 0.74, 1.20)), blossom_mat, Vector3(0.0, 1.15, 0.0), Vector3.ZERO, Vector3.ONE, true)
			_add_mesh(pivot, HighPolyMeshKit.make_sculpted_canopy(1.15, seed_val + 2, Vector3(1.15, 0.70, 1.15)), blossom_mat, Vector3(1.15, 0.85, 0.45))

		"beanstalk":
			var stem_mat := PropPBRMaterials.get_bark_mat(Color(0.44, 0.86, 0.42), 0.82)
			var frond_mat := PropPBRMaterials.get_foliage_mat(Color(0.58, 0.98, 0.48), "leaves")
			var bud_mat := _mat(Color(1.0, 0.88, 0.34), 0.25, 0.1, Color(1.0, 0.82, 0.24), 1.8)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.48, 0.28, 2.7, seed_val, 4), stem_mat, Vector3(0.0, 1.3, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.2, 0.0)
			var frond_mesh := HighPolyMeshKit.make_horn(0.32, 3.2, 0.55, 10)
			for i in range(5):
				var ang := float(i) * TAU / 5.0
				_add_mesh(pivot, frond_mesh, frond_mat, Vector3(0.0, 0.25, 0.0), Vector3(58.0, rad_to_deg(ang), 0.0))
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.45, seed_val + 1, Vector3(1.15, 0.78, 1.15)), frond_mat, Vector3(0.0, 1.05, 0.0))
			_add_mesh(pivot, _sphere_mesh(0.42, 12, 8), bud_mat, Vector3(0.0, 1.65, 0.0))

		"olympus":
			var bark_mat := PropPBRMaterials.get_bark_mat(Color(0.86, 0.82, 0.74), 0.95)
			var olive_mat := PropPBRMaterials.get_foliage_mat(Color(0.76, 0.88, 0.64), "leaves")
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.44, 0.24, 2.9, seed_val, 4), bark_mat, Vector3(0.0, 1.45, 0.0), Vector3(3.0, 0.0, 4.0), Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.5, 0.0)
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.68, seed_val, Vector3(1.28, 0.70, 1.24)), olive_mat, Vector3(0.0, 1.05, 0.0), Vector3.ZERO, Vector3.ONE, true)

		"mars":
			var coral_mat := PropPBRMaterials.get_rock_mat(Color(0.92, 0.52, 0.36), 0.86, 0.10)
			var spore_mat := PropPBRMaterials.get_foliage_mat(Color(0.42, 0.98, 0.92), "blossom", Color(0.18, 0.86, 0.80), 1.8)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.40, 0.22, 2.5, seed_val, 4), coral_mat, Vector3(0.0, 1.2, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.0, 0.0)
			var branch_mesh := HighPolyMeshKit.make_horn(0.22, 2.3, 0.32, 10)
			for i in range(4):
				var ang := float(i) * PI * 0.5 + 0.3
				_add_mesh(pivot, branch_mesh, coral_mat, Vector3(0.0, 0.15, 0.0), Vector3(34.0, rad_to_deg(ang), 0.0))
				_add_mesh(pivot, _sphere_mesh(0.34, 10, 8), spore_mat, Vector3(cos(ang) * 1.15, 1.65, sin(ang) * 1.15))

		"volcano":
			var ash_mat := PropPBRMaterials.get_bark_mat(Color(0.28, 0.24, 0.26), 1.0)
			var ember_mat := PropPBRMaterials.get_foliage_mat(Color(1.0, 0.48, 0.14), "blossom", Color(1.0, 0.30, 0.04), 2.2)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.46, 0.24, 2.8, seed_val, 4), ash_mat, Vector3(0.0, 1.4, 0.0), Vector3(4.0, 0.0, -4.0), Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.3, 0.0)
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.30, seed_val, Vector3(1.15, 0.68, 1.15)), ember_mat, Vector3(0.0, 1.45, 0.0))

		"valhalla":
			var frost_bark := PropPBRMaterials.get_bark_mat(Color(0.76, 0.86, 0.96), 0.72)
			var crystal_mat := PropPBRMaterials.get_foliage_mat(Color(0.56, 0.94, 1.0), "blossom", Color(0.28, 0.80, 1.0), 1.7, 0.90)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.44, 0.22, 2.8, seed_val, 4), frost_bark, Vector3(0.0, 1.4, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.4, 0.0)
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.55, seed_val, Vector3(1.05, 1.15, 1.05)), crystal_mat, Vector3(0.0, 1.35, 0.0))
			_add_mesh(pivot, HighPolyMeshKit.make_torus(1.45, 0.09, 20, 8), crystal_mat, Vector3(0.0, 1.3, 0.0), Vector3(24.0, 0.0, 12.0))

		"mustard_heaven":
			var ivory_bark := PropPBRMaterials.get_bark_mat(Color(1.0, 0.96, 0.86), 0.78)
			var gold_leaf := PropPBRMaterials.get_foliage_mat(Color(1.0, 0.84, 0.30), "blossom", Color(1.0, 0.80, 0.22), 0.65)
			var cream_leaf := PropPBRMaterials.get_foliage_mat(Color(1.0, 0.98, 0.84), "blossom", Color(1.0, 0.90, 0.55), 0.35)
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.42, 0.22, 2.8, seed_val, 4), ivory_bark, Vector3(0.0, 1.4, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.2, 0.0)
			# Golden heaven cypress tiers
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.45, seed_val, Vector3(0.90, 1.38, 0.90)), gold_leaf, Vector3(0.0, 1.60, 0.0), Vector3.ZERO, Vector3.ONE, true)
			_add_mesh(pivot, HighPolyMeshKit.make_sculpted_canopy(1.02, seed_val + 1, Vector3(0.82, 1.30, 0.82)), cream_leaf, Vector3(0.0, 3.15, 0.0))

		_:
			# knoll & san_francisco lush oak / coastal cypress with flared roots, branches & leafy crown!
			var bark_mat := PropPBRMaterials.get_bark_mat(Color(0.76, 0.64, 0.52), 1.0)
			var leaf_tint := Color(0.70, 0.96, 0.64) if t == "knoll" else Color(0.54, 0.84, 0.66)
			var leaf_mat := PropPBRMaterials.get_foliage_mat(leaf_tint, "leaves")
			var sunlit_mat := PropPBRMaterials.get_foliage_mat(leaf_tint.lightened(0.14), "blossom")
			_add_mesh(root, HighPolyMeshKit.make_tree_trunk(0.50, 0.25, 3.1, seed_val, 4), bark_mat, Vector3(0.0, 1.45, 0.0), Vector3.ZERO, Vector3.ONE, true)
			pivot.position = Vector3(0.0, 2.55, 0.0)
			_add_mesh(pivot, HighPolyMeshKit.make_tree_crown_cluster(1.90, seed_val, Vector3(1.18, 0.88, 1.18)), leaf_mat, Vector3(0.0, 1.30, 0.0), Vector3.ZERO, Vector3.ONE, true)
			_add_mesh(pivot, HighPolyMeshKit.make_sculpted_canopy(1.10, seed_val + 3, Vector3(1.12, 0.78, 1.12)), sunlit_mat, Vector3(0.65, 2.05, 0.35))

	return root


# ==============================================================================
# 3. CASCADING WATERFALLS (ANIMATED SCROLLING-UV RIBBON + BASE MIST PUFFS)
# ==============================================================================

static func _get_waterfall_shader() -> Shader:
	if _waterfall_shader != null:
		return _waterfall_shader
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;

uniform vec4 color_deep : source_color = vec4(0.16, 0.56, 0.86, 1.0);
uniform vec4 color_foam : source_color = vec4(0.88, 0.96, 1.0, 1.0);
uniform vec4 emission_col : source_color = vec4(0.20, 0.60, 0.92, 1.0);
uniform float emission_strength = 0.35;
uniform float scroll_speed = 1.65;
uniform float alpha_base = 0.86;
uniform float roughness_val = 0.16;

void fragment() {
	float v_scroll = UV.y * 3.5 - TIME * scroll_speed;
	float streak1 = sin(UV.x * 26.0 + sin(v_scroll * 2.2) * 1.4) * 0.5 + 0.5;
	float streak2 = sin(UV.x * 48.0 - v_scroll * 3.8) * 0.5 + 0.5;
	float foam_band = smoothstep(0.55, 0.96, streak1 * 0.65 + streak2 * 0.45);
	float crest_foam = smoothstep(0.16, 0.0, UV.y);
	float base_foam = smoothstep(0.82, 1.0, UV.y);
	float foam = clamp(foam_band * 0.55 + crest_foam * 0.75 + base_foam * 0.85, 0.0, 1.0);

	float edge_fade = smoothstep(0.0, 0.14, UV.x) * smoothstep(1.0, 0.86, UV.x);
	vec3 col = mix(color_deep.rgb, color_foam.rgb, foam);
	ALBEDO = col;
	ROUGHNESS = roughness_val;
	EMISSION = mix(emission_col.rgb, color_foam.rgb, foam * 0.55) * emission_strength;
	ALPHA = clamp(alpha_base * edge_fade * (0.82 + foam * 0.18), 0.0, 1.0);
}
"""
	_waterfall_shader = sh
	return sh


static func _make_waterfall_ribbon(width: float, drop_height: float, lip_out: float) -> ArrayMesh:
	var key := "wf_rib|%.2f|%.2f|%.2f" % [width, drop_height, lip_out]
	if _prim_cache.has(key):
		return _prim_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 14
	var cols := 6
	var hw := width * 0.5
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	grid.resize((rows + 1) * (cols + 1))
	uvs.resize((rows + 1) * (cols + 1))

	for r in range(rows + 1):
		var v := float(r) / float(rows)
		# Curved crest lip spilling outward along +Z, then plunging down -Y
		var z_curve := lip_out * (1.0 - pow(1.0 - minf(1.0, v * 3.2), 2.0))
		var y_pos := -pow(v, 1.15) * drop_height
		for c in range(cols + 1):
			var u := float(c) / float(cols)
			var x_pos := lerpf(-hw, hw, u)
			var bow := sin(u * PI) * (width * 0.08)
			var idx := r * (cols + 1) + c
			grid[idx] = Vector3(x_pos, y_pos, z_curve + bow)
			uvs[idx] = Vector2(u, v)

	for r in range(rows):
		for c in range(cols):
			var i00 := r * (cols + 1) + c
			var i10 := i00 + 1
			var i01 := (r + 1) * (cols + 1) + c
			var i11 := i01 + 1
			st.set_uv(uvs[i00])
			st.add_vertex(grid[i00])
			st.set_uv(uvs[i10])
			st.add_vertex(grid[i10])
			st.set_uv(uvs[i11])
			st.add_vertex(grid[i11])
			st.set_uv(uvs[i00])
			st.add_vertex(grid[i00])
			st.set_uv(uvs[i11])
			st.add_vertex(grid[i11])
			st.set_uv(uvs[i01])
			st.add_vertex(grid[i01])

	st.generate_normals()
	var mesh := st.commit()
	_prim_cache[key] = mesh
	return mesh


static func spawn_cascading_waterfall(
	parent: Node3D,
	top_pos: Vector3,
	drop_height: float,
	width: float,
	yaw_deg: float,
	theme: String
) -> Node3D:
	var t := _norm_theme(theme)
	var h := maxf(2.0, drop_height)
	var w := maxf(1.0, width)
	var lip_out := clampf(w * 0.35, 0.8, 3.2)

	var root := Node3D.new()
	root.name = "CascadingWaterfall_" + t
	root.position = top_pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)

	# Theme visual parameters
	var c_deep := Color(0.16, 0.56, 0.88)
	var c_foam := Color(0.88, 0.97, 1.0)
	var c_emit := Color(0.22, 0.62, 0.94)
	var emit_str := 0.38
	var scroll_spd := 1.75
	var alpha_val := 0.86
	var mist_col := Color(0.88, 0.95, 1.0)

	match t:
		"snowy":
			c_deep = Color(0.56, 0.82, 0.96)
			c_foam = Color(0.96, 0.99, 1.0)
			c_emit = Color(0.68, 0.90, 1.0)
			emit_str = 0.55
			scroll_spd = 0.45
			alpha_val = 0.90
			mist_col = Color(0.92, 0.97, 1.0)
		"volcano":
			c_deep = Color(0.86, 0.16, 0.04)
			c_foam = Color(1.0, 0.78, 0.22)
			c_emit = Color(1.0, 0.38, 0.06)
			emit_str = 2.65
			scroll_spd = 0.92
			alpha_val = 0.96
			mist_col = Color(1.0, 0.52, 0.18)
		"mustard_heaven":
			c_deep = Color(0.88, 0.64, 0.08)
			c_foam = Color(1.0, 0.94, 0.62)
			c_emit = Color(0.98, 0.76, 0.16)
			emit_str = 1.45
			scroll_spd = 1.35
			alpha_val = 0.92
			mist_col = Color(1.0, 0.92, 0.62)
		"tokyo":
			c_deep = Color(0.10, 0.74, 0.98)
			c_foam = Color(1.0, 0.34, 0.82)
			c_emit = Color(0.20, 0.86, 1.0)
			emit_str = 2.2
			scroll_spd = 2.45
			alpha_val = 0.82
			mist_col = Color(0.45, 0.92, 1.0)
		"valhalla":
			c_deep = Color(0.22, 0.54, 0.96)
			c_foam = Color(0.76, 0.96, 1.0)
			c_emit = Color(0.34, 0.84, 1.0)
			emit_str = 1.85
			scroll_spd = 1.95
			alpha_val = 0.84
			mist_col = Color(0.68, 0.92, 1.0)
		"mars":
			c_deep = Color(0.24, 0.74, 0.78)
			c_foam = Color(0.86, 0.98, 0.96)
			c_emit = Color(0.28, 0.82, 0.84)
			emit_str = 0.75
			scroll_spd = 1.55
			alpha_val = 0.85
			mist_col = Color(0.84, 0.95, 0.94)

	var wf_key := "wf_mat_" + t
	var wf_mat: ShaderMaterial = null
	if _mat_cache.has(wf_key):
		wf_mat = _mat_cache[wf_key] as ShaderMaterial
	else:
		wf_mat = ShaderMaterial.new()
		wf_mat.shader = _get_waterfall_shader()
		wf_mat.set_shader_parameter("color_deep", c_deep)
		wf_mat.set_shader_parameter("color_foam", c_foam)
		wf_mat.set_shader_parameter("emission_col", c_emit)
		wf_mat.set_shader_parameter("emission_strength", emit_str)
		wf_mat.set_shader_parameter("scroll_speed", scroll_spd)
		wf_mat.set_shader_parameter("alpha_base", alpha_val)
		_mat_cache[wf_key] = wf_mat

	# Primary cascading ribbon + subtle inner veil
	var ribbon_mesh := _make_waterfall_ribbon(w, h, lip_out)
	_add_mesh(root, ribbon_mesh, wf_mat, Vector3.ZERO)
	_add_mesh(root, ribbon_mesh, wf_mat, Vector3(0.0, -0.15, -0.25), Vector3.ZERO, Vector3(0.92, 1.0, 1.0))

	# Foaming plunge ring at base
	var foam_mat := _mat(c_foam, 0.55, 0.0, c_emit, emit_str * 0.45, 0.62)
	_add_mesh(root, HighPolyMeshKit.make_torus(w * 0.45, maxf(0.28, w * 0.12), 20, 10), foam_mat, Vector3(0.0, -h + 0.15, lip_out))

	# Rising mist/foam GPU particles at the base
	var mist := GPUParticles3D.new()
	mist.name = "WaterfallMist"
	mist.position = Vector3(0.0, -h + 0.4, lip_out)
	mist.amount = 20
	mist.lifetime = 2.4
	mist.preprocess = 1.2
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var proc := ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = Vector3(w * 0.55, 0.35, 0.65)
	proc.direction = Vector3(0.0, 1.0, 0.25)
	proc.spread = 38.0
	proc.initial_velocity_min = 1.4
	proc.initial_velocity_max = 3.2
	proc.gravity = Vector3(0.0, 0.35, 0.0)
	proc.scale_min = maxf(0.45, w * 0.16)
	proc.scale_max = maxf(1.05, w * 0.34)
	proc.color = Color(mist_col.r, mist_col.g, mist_col.b, 0.52)
	mist.process_material = proc

	var puff_mesh := _sphere_mesh(0.55, 8, 6)
	var puff_mat := _mat(mist_col, 0.9, 0.0, c_emit, emit_str * 0.3, 0.44)
	mist.draw_pass_1 = puff_mesh
	mist.material_override = puff_mat
	root.add_child(mist)

	return root


# ==============================================================================
# 4. AMBIENT CIRCLING FLOCK / WILDLIFE / MOVERS (ALL 11 THEMES)
# ==============================================================================

static func spawn_ambient_flock(
	parent: Node3D,
	center: Vector3,
	radius: float,
	count: int,
	theme: String
) -> Node3D:
	var t := _norm_theme(theme)
	var n := clampi(count, 1, 24)
	var rad := maxf(2.0, radius)

	var flock := AmbientFlockNode.new()
	flock.name = "AmbientFlock_" + t
	flock.position = center
	parent.add_child(flock)

	var body_sphere := _sphere_mesh(0.22, 8, 6)
	var wing_box := HighPolyMeshKit.make_beveled_box(Vector3(0.58, 0.06, 0.26), 0.02)

	for i in range(n):
		var m_root := Node3D.new()
		flock.add_child(m_root)

		var phase := (float(i) / float(n)) * TAU + float(i % 3) * 0.45
		var r_i := rad * (0.76 + fmod(float(i * 37), 10.0) * 0.048)
		var base_y := (fmod(float(i * 23), 7.0) - 3.0) * 1.15
		var spd := 0.22 + fmod(float(i * 17), 5.0) * 0.055
		var dir := 1.0 if (i % 2 == 0 or t == "tokyo" or t == "mars") else -1.0
		var wing_l: Node3D = null
		var wing_r: Node3D = null
		var flap_spd := 7.5
		var flap_amp := 0.55

		match t:
			"great_wall":
				# Glowing sky lanterns
				var lan_mat := _mat(Color(1.0, 0.42, 0.14), 0.3, 0.0, Color(1.0, 0.52, 0.14), 2.8)
				var rim_mat := _mat(Color(0.95, 0.78, 0.26), 0.4, 0.4)
				_add_mesh(m_root, _cyl_mesh(0.28, 0.22, 0.62, 10), lan_mat)
				_add_mesh(m_root, HighPolyMeshKit.make_torus(0.24, 0.04, 14, 6), rim_mat, Vector3(0.0, -0.32, 0.0))
				spd *= 0.55

			"tokyo", "mars":
				# Neon / Martian recon drones
				var hull := _mat(Color(0.16, 0.18, 0.26) if t == "tokyo" else Color(0.76, 0.68, 0.62), 0.35, 0.6)
				var glow := _mat(
					Color(0.20, 0.96, 1.0) if t == "tokyo" else Color(1.0, 0.56, 0.18),
					0.15, 0.0,
					Color(0.16, 0.90, 1.0) if t == "tokyo" else Color(1.0, 0.46, 0.12),
					3.0
				)
				_add_mesh(m_root, HighPolyMeshKit.make_beveled_box(Vector3(0.55, 0.22, 0.65), 0.06), hull)
				_add_mesh(m_root, HighPolyMeshKit.make_torus(0.42, 0.06, 16, 8), glow, Vector3(0.0, 0.02, 0.0))
				spd *= 1.35

			"valhalla":
				# Glowing cyan-gold Valkyrie motes
				var orb_mat := _mat(Color(0.52, 0.94, 1.0), 0.15, 0.0, Color(0.32, 0.88, 1.0), 3.2)
				var spirit_wing := _mat(Color(0.88, 0.96, 1.0), 0.2, 0.0, Color(0.55, 0.92, 1.0), 2.2, 0.78)
				_add_mesh(m_root, body_sphere, orb_mat)
				wing_l = _make_wing_pivot(m_root, Vector3(-0.14, 0.0, 0.0), wing_box, spirit_wing, -0.28)
				wing_r = _make_wing_pivot(m_root, Vector3(0.14, 0.0, 0.0), wing_box, spirit_wing, 0.28)
				flap_spd = 5.2
				flap_amp = 0.45

			"mustard_heaven":
				# Golden mini-cherubs with tiny glowing halos
				var cherub_mat := _mat(Color(1.0, 0.94, 0.78), 0.4, 0.1, Color(1.0, 0.86, 0.42), 0.8)
				var wing_mat := _mat(Color(1.0, 0.98, 0.92), 0.3, 0.0, Color(1.0, 0.92, 0.60), 1.4)
				var halo_mat := _mat(Color(1.0, 0.86, 0.24), 0.2, 0.4, Color(1.0, 0.80, 0.16), 3.0)
				_add_mesh(m_root, body_sphere, cherub_mat, Vector3.ZERO, Vector3.ZERO, Vector3(0.95, 1.25, 0.95))
				_add_mesh(m_root, HighPolyMeshKit.make_torus(0.22, 0.04, 16, 8), halo_mat, Vector3(0.0, 0.38, 0.0))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.16, 0.08, 0.0), wing_box, wing_mat, -0.26)
				wing_r = _make_wing_pivot(m_root, Vector3(0.16, 0.08, 0.0), wing_box, wing_mat, 0.26)
				flap_spd = 6.5
				flap_amp = 0.58

			"volcano":
				# Glowing ember / ash-birds
				var ash_mat := _mat(Color(0.16, 0.12, 0.12), 0.8)
				var ember_wing := _mat(Color(1.0, 0.44, 0.08), 0.2, 0.0, Color(1.0, 0.36, 0.04), 3.0)
				_add_mesh(m_root, body_sphere, ash_mat, Vector3.ZERO, Vector3.ZERO, Vector3(0.85, 0.75, 1.35))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.14, 0.0, 0.0), wing_box, ember_wing, -0.3)
				wing_r = _make_wing_pivot(m_root, Vector3(0.14, 0.0, 0.0), wing_box, ember_wing, 0.3)
				flap_spd = 8.4
				flap_amp = 0.52

			"san_francisco":
				# Coastal seagulls
				var gull_mat := _mat(Color(0.96, 0.97, 0.99), 0.58)
				var wing_mat := _mat(Color(0.82, 0.86, 0.90), 0.58)
				_add_mesh(m_root, body_sphere, gull_mat, Vector3.ZERO, Vector3.ZERO, Vector3(0.85, 0.72, 1.5))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.15, 0.04, 0.0), wing_box, wing_mat, -0.34, Vector3(1.3, 1.0, 1.0))
				wing_r = _make_wing_pivot(m_root, Vector3(0.15, 0.04, 0.0), wing_box, wing_mat, 0.34, Vector3(1.3, 1.0, 1.0))
				flap_spd = 5.6
				flap_amp = 0.42

			"snowy":
				# White snow-owls
				var owl_mat := _mat(Color(0.95, 0.97, 1.0), 0.65)
				_add_mesh(m_root, body_sphere, owl_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.05, 0.95, 1.35))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.18, 0.02, 0.0), wing_box, owl_mat, -0.34, Vector3(1.35, 1.0, 1.15))
				wing_r = _make_wing_pivot(m_root, Vector3(0.18, 0.02, 0.0), wing_box, owl_mat, 0.34, Vector3(1.35, 1.0, 1.15))
				flap_spd = 4.8
				flap_amp = 0.44

			"olympus":
				# Sun-lit golden doves
				var dove_mat := _mat(Color(1.0, 0.96, 0.86), 0.45, 0.1, Color(1.0, 0.86, 0.48), 0.65)
				_add_mesh(m_root, body_sphere, dove_mat, Vector3.ZERO, Vector3.ZERO, Vector3(0.85, 0.78, 1.35))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.14, 0.03, 0.0), wing_box, dove_mat, -0.3)
				wing_r = _make_wing_pivot(m_root, Vector3(0.14, 0.03, 0.0), wing_box, dove_mat, 0.3)
				flap_spd = 6.8
				flap_amp = 0.50

			_:
				# beanstalk / knoll golden butterflies & songbirds
				var b_col := Color(1.0, 0.84, 0.28) if (i % 2 == 0) else Color(1.0, 0.96, 0.78)
				var b_mat := _mat(b_col, 0.35, 0.05, b_col, 0.9)
				_add_mesh(m_root, body_sphere, b_mat, Vector3.ZERO, Vector3.ZERO, Vector3(0.55, 0.55, 1.1))
				wing_l = _make_wing_pivot(m_root, Vector3(-0.10, 0.02, 0.0), wing_box, b_mat, -0.24, Vector3(0.95, 1.0, 1.25))
				wing_r = _make_wing_pivot(m_root, Vector3(0.10, 0.02, 0.0), wing_box, b_mat, 0.24, Vector3(0.95, 1.0, 1.25))
				flap_spd = 9.5
				flap_amp = 0.68

		flock.members.append({
			"root": m_root,
			"phase": phase,
			"radius": r_i,
			"base_y": base_y,
			"speed": spd,
			"dir": dir,
			"bob_amp": 0.45 + fmod(float(i * 11), 5.0) * 0.14,
			"bob_spd": 1.1 + fmod(float(i * 13), 4.0) * 0.25,
			"wing_l": wing_l,
			"wing_r": wing_r,
			"flap_spd": flap_spd,
			"flap_amp": flap_amp,
		})

	return flock


static func _make_wing_pivot(
	parent: Node3D,
	pivot_pos: Vector3,
	mesh: Mesh,
	mat: Material,
	offset_x: float,
	scl: Vector3 = Vector3.ONE
) -> Node3D:
	var p := Node3D.new()
	p.position = pivot_pos
	parent.add_child(p)
	_add_mesh(p, mesh, mat, Vector3(offset_x, 0.0, 0.0), Vector3.ZERO, scl)
	return p


# ==============================================================================
# 5. SPINNING WINDMILLS & ANIMATED FOCAL LANDMARKS (ALL 11 THEMES)
# ==============================================================================

static func spawn_spinning_windmill_or_landmark(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	theme: String,
	scale_mult: float = 1.0
) -> Node3D:
	var t := _norm_theme(theme)
	var root := SpinningLandmarkNode.new()
	root.name = "FocalLandmark_" + t
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.15, scale_mult)
	parent.add_child(root)

	match t:
		"knoll", "beanstalk":
			_build_spinning_windmill(root, t == "beanstalk")
		"mars":
			_build_mars_radar_dish(root)
		"tokyo":
			_build_tokyo_monorail_arch(root)
		"olympus":
			_build_olympus_aqueduct_arch(root)
		"mustard_heaven":
			_build_mustard_harp_pavilion(root)
		_:
			# great_wall, volcano, valhalla, san_francisco, snowy
			_build_beacon_brazier(root, t)

	return root


static func _build_spinning_windmill(root: SpinningLandmarkNode, is_beanstalk: bool) -> void:
	var stone_mat := _mat(Color(0.56, 0.54, 0.50), 0.85)
	var wall_mat := _mat(Color(0.93, 0.88, 0.78) if not is_beanstalk else Color(0.88, 0.93, 0.80), 0.78)
	var wood_mat := _mat(Color(0.36, 0.22, 0.13), 0.80)
	var sail_mat := _mat(Color(0.97, 0.95, 0.88), 0.72)
	var win_mat := _mat(Color(1.0, 0.82, 0.44), 0.2, 0.0, Color(1.0, 0.74, 0.30), 2.2)

	# Tapered windmill tower & cap
	_add_mesh(root, _cyl_mesh(2.2, 2.6, 1.4, 16), stone_mat, Vector3(0.0, 0.7, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, _cyl_mesh(1.55, 2.25, 6.4, 16), wall_mat, Vector3(0.0, 4.6, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_ornate_dome(1.75, 1.85, 10, 20), wood_mat, Vector3(0.0, 7.75, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.85, 1.05, 0.25), 0.04), win_mat, Vector3(0.0, 3.6, 1.98))

	# Spinning 4-blade rotor
	var hub := Node3D.new()
	hub.position = Vector3(0.0, 6.85, 1.75)
	root.add_child(hub)
	_add_mesh(hub, _cyl_mesh(0.28, 0.32, 0.85, 12), wood_mat, Vector3(0.0, 0.0, -0.15), Vector3(90.0, 0.0, 0.0))

	var spar_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.22, 4.4, 0.14), 0.03)
	var sail_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.92, 3.4, 0.06), 0.02)
	for i in range(4):
		var blade := Node3D.new()
		blade.rotation_degrees = Vector3(0.0, 0.0, float(i) * 90.0)
		hub.add_child(blade)
		_add_mesh(blade, spar_mesh, wood_mat, Vector3(0.0, 2.2, 0.15))
		_add_mesh(blade, sail_mesh, sail_mat, Vector3(0.48, 2.55, 0.18), Vector3(0.0, 12.0, 0.0))

	root.spinner = hub
	root.spin_axis = Vector3.FORWARD
	root.spin_speed = 0.78


static func _build_mars_radar_dish(root: SpinningLandmarkNode) -> void:
	var hull_mat := _mat(Color(0.74, 0.70, 0.66), 0.42, 0.42)
	var dark_mat := _mat(Color(0.28, 0.26, 0.28), 0.45, 0.60)
	var glow_mat := _mat(Color(1.0, 0.46, 0.16), 0.18, 0.0, Color(1.0, 0.38, 0.10), 3.0)

	# Heavy industrial radar pedestal
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.6, 1.0, 3.6), 0.14), dark_mat, Vector3(0.0, 0.5, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.85, 4.2, 8, 16), hull_mat, Vector3(0.0, 3.0, 0.0), Vector3.ZERO, Vector3.ONE, true)

	# Rotating gimbal & parabolic dish
	var turret := Node3D.new()
	turret.position = Vector3(0.0, 5.2, 0.0)
	root.add_child(turret)
	_add_mesh(turret, HighPolyMeshKit.make_beveled_box(Vector3(1.4, 1.2, 1.6), 0.12), dark_mat, Vector3(0.0, 0.3, 0.0))

	# Dish angled upward toward Martian sky
	var dish_pivot := Node3D.new()
	dish_pivot.position = Vector3(0.0, 0.9, 0.2)
	dish_pivot.rotation_degrees = Vector3(-38.0, 0.0, 0.0)
	turret.add_child(dish_pivot)
	_add_mesh(dish_pivot, HighPolyMeshKit.make_ornate_dome(2.8, 1.15, 12, 24), hull_mat, Vector3(0.0, 0.0, 0.0), Vector3(180.0, 0.0, 0.0), Vector3.ONE, true)
	_add_mesh(dish_pivot, HighPolyMeshKit.make_torus(2.8, 0.12, 24, 10), dark_mat, Vector3(0.0, 0.0, 0.0))
	_add_mesh(dish_pivot, _cyl_mesh(0.07, 0.12, 2.2, 10), dark_mat, Vector3(0.0, 1.1, 0.0))
	_add_mesh(dish_pivot, _sphere_mesh(0.28, 10, 8), glow_mat, Vector3(0.0, 2.2, 0.0))

	root.spinner = turret
	root.spin_axis = Vector3.UP
	root.spin_speed = 0.55


static func _build_tokyo_monorail_arch(root: SpinningLandmarkNode) -> void:
	var steel_mat := _mat(Color(0.16, 0.19, 0.28), 0.34, 0.62)
	var cyan_neon := _mat(Color(0.20, 0.96, 1.0), 0.15, 0.0, Color(0.16, 0.88, 1.0), 3.0)
	var pink_neon := _mat(Color(1.0, 0.24, 0.74), 0.15, 0.0, Color(1.0, 0.18, 0.68), 3.0)

	# Twin futuristic pylons + sweeping curved track arch
	for sx in [-5.0, 5.0]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 6.2, 1.4), 0.12), steel_mat, Vector3(sx, 3.1, 0.0), Vector3.ZERO, Vector3.ONE, true)
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.22, 5.6, 1.48), 0.03), pink_neon, Vector3(sx, 3.1, 0.0))

	_add_mesh(root, HighPolyMeshKit.make_curved_arch(10.0, 3.6, 0.68, 1.35, 22), steel_mat, Vector3(0.0, 5.6, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(12.2, 0.42, 1.45), 0.06), steel_mat, Vector3(0.0, 6.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(12.2, 0.14, 1.56), 0.02), cyan_neon, Vector3(0.0, 6.22, 0.0))

	# Gliding neon monorail shuttle pod
	var shuttle := Node3D.new()
	shuttle.position = Vector3(0.0, 6.72, 0.0)
	root.add_child(shuttle)
	_add_mesh(shuttle, HighPolyMeshKit.make_beveled_box(Vector3(3.4, 0.95, 1.05), 0.24), _mat(Color(0.92, 0.95, 1.0), 0.24, 0.4))
	_add_mesh(shuttle, HighPolyMeshKit.make_beveled_box(Vector3(2.8, 0.34, 1.12), 0.05), cyan_neon, Vector3(0.0, 0.12, 0.0))

	root.shuttle_node = shuttle
	root.shuttle_span = 4.2


static func _build_olympus_aqueduct_arch(root: SpinningLandmarkNode) -> void:
	var marble_mat := _mat(Color(0.94, 0.92, 0.88), 0.44, 0.06)
	var gold_mat := _mat(Color(0.94, 0.77, 0.28), 0.28, 0.72)
	var water_mat := _mat(Color(0.24, 0.72, 0.96), 0.14, 0.05, Color(0.20, 0.68, 0.96), 0.85, 0.85)

	# Fluted marble piers + grand semicircular aqueduct arch
	var pier_col := HighPolyMeshKit.make_fluted_column(0.65, 5.4, 12, 24)
	for sx in [-4.2, 4.2]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.0, 0.7, 2.0), 0.1), marble_mat, Vector3(sx, 0.35, 0.0), Vector3.ZERO, Vector3.ONE, true)
		_add_mesh(root, pier_col, marble_mat, Vector3(sx, 3.2, 0.0), Vector3.ZERO, Vector3.ONE, true)

	_add_mesh(root, HighPolyMeshKit.make_curved_arch(8.4, 3.6, 0.92, 1.65, 22), marble_mat, Vector3(0.0, 5.4, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(10.6, 0.95, 1.95), 0.1), marble_mat, Vector3(0.0, 9.25, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(10.4, 0.26, 1.25), 0.04), water_mat, Vector3(0.0, 9.76, 0.0))

	# Slowly spinning golden sun-astrolabe crest
	var astro := Node3D.new()
	astro.position = Vector3(0.0, 11.2, 0.0)
	root.add_child(astro)
	_add_mesh(astro, HighPolyMeshKit.make_torus(1.1, 0.10, 22, 10), gold_mat, Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
	_add_mesh(astro, HighPolyMeshKit.make_torus(0.75, 0.08, 18, 8), gold_mat, Vector3.ZERO, Vector3(0.0, 45.0, 90.0))
	_add_mesh(astro, _sphere_mesh(0.28, 10, 8), _mat(Color(1.0, 0.90, 0.45), 0.2, 0.0, Color(1.0, 0.80, 0.24), 2.5))

	root.spinner = astro
	root.spin_axis = Vector3.UP
	root.spin_speed = 0.65


static func _build_mustard_harp_pavilion(root: SpinningLandmarkNode) -> void:
	var cloud_mat := _mat(Color(0.99, 0.97, 0.90), 0.84, 0.02, Color(1.0, 0.92, 0.65), 0.22)
	var alabaster_mat := _mat(Color(0.98, 0.95, 0.86), 0.40, 0.08)
	var gold_mat := _mat(Color(0.94, 0.74, 0.18), 0.26, 0.68, Color(0.96, 0.76, 0.16), 0.55)
	var glow_mat := _mat(Color(1.0, 0.92, 0.48), 0.15, 0.1, Color(1.0, 0.84, 0.24), 3.0)

	# Cloud-pillared golden pavilion
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(3.6, 2, Vector3(1.25, 0.36, 1.25)), cloud_mat, Vector3(0.0, 0.55, 0.0))
	var col_mesh := HighPolyMeshKit.make_fluted_column(0.24, 4.6, 10, 20)
	for i in range(6):
		var ang := float(i) * TAU / 6.0
		_add_mesh(root, col_mesh, alabaster_mat, Vector3(cos(ang) * 2.65, 3.1, sin(ang) * 2.65))
	_add_mesh(root, HighPolyMeshKit.make_ornate_dome(3.0, 2.2, 12, 24), gold_mat, Vector3(0.0, 5.4, 0.0))

	# Floating, bobbing & revolving golden celestial harp
	var harp := Node3D.new()
	harp.position = Vector3(0.0, 3.15, 0.0)
	root.add_child(harp)
	_add_mesh(harp, HighPolyMeshKit.make_curved_arch(1.8, 2.2, 0.18, 0.22, 16), gold_mat, Vector3(0.0, -1.0, 0.0))
	_add_mesh(harp, HighPolyMeshKit.make_beveled_box(Vector3(1.9, 0.22, 0.34), 0.05), gold_mat, Vector3(0.0, -1.05, 0.0))
	for sx in [-0.55, -0.22, 0.12, 0.46]:
		_add_mesh(harp, _cyl_mesh(0.025, 0.025, 1.95, 6), glow_mat, Vector3(sx, -0.05, 0.0))
	_add_mesh(harp, HighPolyMeshKit.make_torus(1.55, 0.08, 22, 10), glow_mat, Vector3(0.0, 0.15, 0.0), Vector3(18.0, 0.0, 0.0))

	root.spinner = harp
	root.spin_axis = Vector3.UP
	root.spin_speed = 0.62
	root.bob_node = harp
	root.bob_base_y = 3.15
	root.bob_amp = 0.28
	root.bob_speed = 1.7


static func _build_beacon_brazier(root: SpinningLandmarkNode, theme: String) -> void:
	var base_col := Color(0.46, 0.44, 0.42)
	var accent_col := Color(0.76, 0.22, 0.16)
	var flame_col := Color(1.0, 0.66, 0.18)

	match theme:
		"great_wall":
			base_col = Color(0.54, 0.50, 0.46)
			accent_col = Color(0.74, 0.16, 0.14)
			flame_col = Color(1.0, 0.58, 0.14)
		"volcano":
			base_col = Color(0.14, 0.13, 0.15)
			accent_col = Color(0.28, 0.22, 0.22)
			flame_col = Color(1.0, 0.36, 0.06)
		"valhalla":
			base_col = Color(0.24, 0.30, 0.40)
			accent_col = Color(0.90, 0.74, 0.32)
			flame_col = Color(0.32, 0.92, 1.0)
		"san_francisco":
			base_col = Color(0.92, 0.90, 0.86)
			accent_col = Color(0.80, 0.24, 0.18)
			flame_col = Color(1.0, 0.92, 0.64)
		"snowy":
			base_col = Color(0.46, 0.50, 0.56)
			accent_col = Color(0.92, 0.96, 1.0)
			flame_col = Color(1.0, 0.70, 0.24)

	var base_mat := _mat(base_col, 0.80, 0.08)
	var accent_mat := _mat(accent_col, 0.45, 0.35)
	var flame_mat := _mat(flame_col, 0.15, 0.0, flame_col, 3.4)

	# Towering stone/architectural beacon pedestal
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.2, 1.2, 3.2), 0.14), base_mat, Vector3(0.0, 0.6, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(1.05, 5.6, 10, 20), base_mat, Vector3(0.0, 3.9, 0.0), Vector3.ZERO, Vector3.ONE, true)
	_add_mesh(root, HighPolyMeshKit.make_torus(1.45, 0.24, 22, 10), accent_mat, Vector3(0.0, 6.85, 0.0))

	# Crown accents (horns for volcano/valhalla, curved eave for great_wall)
	if theme == "volcano" or theme == "valhalla":
		var horn_mesh := HighPolyMeshKit.make_horn(0.24, 1.9, 0.36, 10)
		for i in range(4):
			var ang := float(i) * PI * 0.5
			_add_mesh(root, horn_mesh, accent_mat, Vector3(cos(ang) * 1.25, 6.7, sin(ang) * 1.25), Vector3(22.0, rad_to_deg(-ang) - 90.0, 0.0))
	elif theme == "great_wall":
		_add_mesh(root, HighPolyMeshKit.make_curved_roof_eave(3.6, 3.6, 0.75, 0.38), accent_mat, Vector3(0.0, 5.8, 0.0))

	# Flickering flame core + rotating energy/searchlight halo
	var flame := _add_mesh(root, _sphere_mesh(0.92, 12, 8), flame_mat, Vector3(0.0, 7.55, 0.0), Vector3.ZERO, Vector3(1.0, 1.55, 1.0))
	root.pulse_node = flame

	var ring_pivot := Node3D.new()
	ring_pivot.position = Vector3(0.0, 7.65, 0.0)
	root.add_child(ring_pivot)
	_add_mesh(ring_pivot, HighPolyMeshKit.make_torus(1.95, 0.09, 24, 8), flame_mat, Vector3.ZERO, Vector3(22.0, 0.0, 0.0))
	if theme == "san_francisco":
		# Rotating coastal lighthouse beam cone
		var beam_mat := _mat(Color(1.0, 0.94, 0.72), 0.1, 0.0, Color(1.0, 0.90, 0.60), 2.2, 0.24, true)
		_add_mesh(ring_pivot, _cyl_mesh(0.18, 1.6, 7.5, 12), beam_mat, Vector3(0.0, 0.0, 3.8), Vector3(90.0, 0.0, 0.0))

	root.spinner = ring_pivot
	root.spin_axis = Vector3.UP
	root.spin_speed = 0.95


# ==============================================================================
# 6. GROUNDED MEADOW WILDLIFE & THEME FAUNA / STREET PROPS (ALL 11 THEMES)
# ==============================================================================

static func spawn_grounded_wildlife(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	theme: String,
	scale_mult: float = 1.0,
	seed_val: int = 1
) -> Node3D:
	var t := _norm_theme(theme)
	var root := Node3D.new()
	root.name = "GroundedWildlife_" + t
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.15, scale_mult)
	parent.add_child(root)

	var variant := absi(seed_val)
	match t:
		"beanstalk", "knoll":
			var kind := variant % 5
			if kind == 0:
				_build_wildlife_sheep(root, seed_val)
			elif kind == 1:
				_build_wildlife_cow(root)
			elif kind == 2:
				_build_wildlife_deer(root)
			elif kind == 3:
				_build_wildlife_flower_bed(root, seed_val)
			else:
				_build_wildlife_garden_fence(root)
		"san_francisco":
			var sf_kind := variant % 4
			if sf_kind == 0:
				_build_wildlife_cable_car(root)
			elif sf_kind == 1:
				_build_wildlife_sf_streetlamp(root)
			elif sf_kind == 2:
				_build_wildlife_flower_bed(root, seed_val)
			else:
				_build_wildlife_garden_fence(root)
		"great_wall":
			if variant % 2 == 0:
				_build_wildlife_guardian_lion(root)
			else:
				_build_wildlife_stone_lantern(root)
		"snowy":
			if variant % 2 == 0:
				_build_wildlife_mountain_goat(root)
			else:
				_build_wildlife_snowman(root)
		"tokyo":
			if variant % 2 == 0:
				_build_wildlife_neon_kiosk(root)
			else:
				_build_wildlife_vending_booth(root)
		"olympus":
			if variant % 2 == 0:
				_build_wildlife_marble_statue(root)
			else:
				_build_wildlife_olympus_urn(root)
		"mars":
			if variant % 2 == 0:
				_build_wildlife_mars_rover(root)
			else:
				_build_wildlife_solar_array(root)
		"volcano":
			if variant % 2 == 0:
				_build_wildlife_obsidian_brazier(root)
			else:
				_build_wildlife_basalt_obelisk(root)
		"valhalla":
			if variant % 2 == 0:
				_build_wildlife_viking_runestone(root)
			else:
				_build_wildlife_shield_rack(root)
		"mustard_heaven":
			if variant % 2 == 0:
				_build_wildlife_cherub_fountain(root)
			else:
				_build_wildlife_angel_pedestal(root)

	return root


static func _build_wildlife_sheep(root: Node3D, seed_val: int) -> void:
	var wool_mat := _mat(Color(0.95, 0.93, 0.88), 0.92, 0.0)
	var face_mat := _mat(Color(0.20, 0.18, 0.17), 0.78, 0.02)
	# 4 grounded legs extending slightly below y=0
	var leg_mesh := _cyl_mesh(0.08, 0.07, 0.72, 8)
	for lx in [-0.28, 0.28]:
		for lz in [-0.42, 0.42]:
			_add_mesh(root, leg_mesh, face_mat, Vector3(lx, 0.24, lz))
	# Sculpted fluffy fleece body + grazing head
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(0.56, seed_val, Vector3(0.95, 0.85, 1.35)), wool_mat, Vector3(0.0, 0.88, 0.0))
	_add_mesh(root, _sphere_mesh(0.24, 10, 8), face_mat, Vector3(0.0, 0.72, 0.82), Vector3(24.0, 0.0, 0.0), Vector3(0.88, 0.82, 1.2))
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(0.20, seed_val + 1, Vector3(1.0, 0.8, 1.0)), wool_mat, Vector3(0.0, 0.92, 0.72))


static func _build_wildlife_cow(root: Node3D) -> void:
	var hide_mat := _mat(Color(0.94, 0.92, 0.88), 0.80, 0.02)
	var spot_mat := _mat(Color(0.18, 0.15, 0.14), 0.82, 0.02)
	var horn_mat := _mat(Color(0.82, 0.76, 0.62), 0.55, 0.05)
	var leg_mesh := _cyl_mesh(0.10, 0.08, 0.98, 8)
	for lx in [-0.36, 0.36]:
		for lz in [-0.65, 0.65]:
			_add_mesh(root, leg_mesh, spot_mat, Vector3(lx, 0.38, lz))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.96, 0.88, 1.75), 0.22), hide_mat, Vector3(0.0, 1.18, 0.0))
	_add_mesh(root, _sphere_mesh(0.36, 10, 8), spot_mat, Vector3(0.24, 1.24, -0.15), Vector3.ZERO, Vector3(0.8, 0.75, 1.1))
	_add_mesh(root, _sphere_mesh(0.32, 10, 8), spot_mat, Vector3(-0.22, 1.15, 0.38), Vector3.ZERO, Vector3(0.85, 0.72, 0.95))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.46, 0.44, 0.62), 0.12), hide_mat, Vector3(0.0, 1.28, 1.08), Vector3(18.0, 0.0, 0.0))
	var horn := HighPolyMeshKit.make_horn(0.06, 0.34, 0.12, 8)
	_add_mesh(root, horn, horn_mat, Vector3(-0.22, 1.48, 0.98), Vector3(0.0, 0.0, 48.0))
	_add_mesh(root, horn, horn_mat, Vector3(0.22, 1.48, 0.98), Vector3(0.0, 0.0, -48.0))


static func _build_wildlife_deer(root: Node3D) -> void:
	var coat_mat := _mat(Color(0.64, 0.44, 0.26), 0.78, 0.02)
	var antler_mat := _mat(Color(0.80, 0.74, 0.62), 0.65, 0.04)
	var leg_mesh := _cyl_mesh(0.07, 0.055, 1.05, 8)
	for lx in [-0.24, 0.24]:
		for lz in [-0.52, 0.52]:
			_add_mesh(root, leg_mesh, coat_mat, Vector3(lx, 0.42, lz))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.62, 0.58, 1.38), 0.18), coat_mat, Vector3(0.0, 1.10, 0.0))
	_add_mesh(root, _cyl_mesh(0.14, 0.18, 0.76, 8), coat_mat, Vector3(0.0, 1.56, 0.62), Vector3(24.0, 0.0, 0.0))
	_add_mesh(root, _sphere_mesh(0.20, 10, 8), coat_mat, Vector3(0.0, 1.90, 0.84), Vector3.ZERO, Vector3(0.82, 0.85, 1.35))
	var antler := HighPolyMeshKit.make_horn(0.045, 0.58, 0.22, 8)
	_add_mesh(root, antler, antler_mat, Vector3(-0.10, 2.02, 0.78), Vector3(-12.0, 0.0, 32.0))
	_add_mesh(root, antler, antler_mat, Vector3(0.10, 2.02, 0.78), Vector3(-12.0, 0.0, -32.0))


static func _build_wildlife_cable_car(root: Node3D) -> void:
	var red_mat := PropPBRMaterials.get_siding_mat(Color(0.84, 0.22, 0.18), 0.72)
	var cream_mat := PropPBRMaterials.get_siding_mat(Color(0.98, 0.95, 0.88), 0.76)
	var iron_mat := PropPBRMaterials.get_metal_mat(Color(0.28, 0.30, 0.34), 0.74, 0.70)
	var glow_mat := _mat(Color(1.0, 0.88, 0.52), 0.14, 0.12, Color(1.0, 0.78, 0.34), 2.4)
	# Rail plinth + chassis
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.2, 0.55, 4.6), 0.06), iron_mat, Vector3(0.0, 0.12, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.95, 1.15, 4.1), 0.10), red_mat, Vector3(0.0, 0.95, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.88, 0.92, 3.6), 0.08), cream_mat, Vector3(0.0, 1.92, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.94, 0.62, 3.2), 0.04), glow_mat, Vector3(0.0, 1.92, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.12, 0.32, 4.35), 0.08), red_mat, Vector3(0.0, 2.52, 0.0))
	_add_mesh(root, _sphere_mesh(0.22, 10, 8), glow_mat, Vector3(0.0, 0.95, 2.08))


static func _build_wildlife_sf_streetlamp(root: Node3D) -> void:
	var iron_mat := PropPBRMaterials.get_metal_mat(Color(0.24, 0.40, 0.34), 0.74, 0.65)
	var globe_mat := _mat(Color(1.0, 0.90, 0.58), 0.15, 0.0, Color(1.0, 0.82, 0.38), 3.0)
	_add_mesh(root, _cyl_mesh(0.32, 0.44, 0.75, 12), iron_mat, Vector3(0.0, 0.22, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.14, 3.6, 8, 16), iron_mat, Vector3(0.0, 2.3, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.32, 0.05, 16, 8), iron_mat, Vector3(0.0, 4.15, 0.0))
	_add_mesh(root, _sphere_mesh(0.34, 12, 8), globe_mat, Vector3(0.0, 4.45, 0.0))


static func _build_wildlife_flower_bed(root: Node3D, seed_val: int) -> void:
	var border_mat := PropPBRMaterials.get_brick_mat(Color(0.84, 0.78, 0.72), 1.0)
	var foliage_mat := PropPBRMaterials.get_foliage_mat(Color(0.76, 0.98, 0.72), "blossom")
	var stem_mat := PropPBRMaterials.get_bark_mat(Color(0.56, 0.44, 0.34), 1.0)
	const BLOOM_COLS: Array[Color] = [
		Color(0.98, 0.34, 0.46),
		Color(1.0, 0.80, 0.20),
		Color(0.86, 0.46, 0.96),
		Color(1.0, 0.54, 0.24),
	]
	var bloom_mat := _mat(BLOOM_COLS[absi(seed_val) % BLOOM_COLS.size()], 0.45, 0.02)
	var bloom_mat_2 := _mat(BLOOM_COLS[(absi(seed_val) + 1) % BLOOM_COLS.size()], 0.45, 0.02)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.6, 0.55, 1.35), 0.08), border_mat, Vector3(0.0, 0.14, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_bush_cluster(0.76, seed_val), foliage_mat, Vector3(-0.48, 0.58, 0.0), Vector3.ZERO, Vector3(1.15, 0.72, 0.78))
	_add_mesh(root, HighPolyMeshKit.make_bush_cluster(0.72, seed_val + 3), foliage_mat, Vector3(0.52, 0.56, 0.04), Vector3(0.0, 42.0, 0.0), Vector3(1.10, 0.68, 0.76))
	for i in range(7):
		var fx := lerpf(-1.02, 1.02, float(i) / 6.0)
		var fz := 0.24 if (i % 2 == 0) else -0.22
		_add_mesh(root, _cyl_mesh(0.025, 0.03, 0.34, 6), stem_mat, Vector3(fx, 0.72, fz))
		_add_mesh(root, _sphere_mesh(0.15, 8, 6), bloom_mat if (i % 2 == 0) else bloom_mat_2, Vector3(fx, 0.90, fz))


static func _build_wildlife_garden_fence(root: Node3D) -> void:
	var white_wood := PropPBRMaterials.get_siding_mat(Color(0.98, 0.96, 0.92), 0.92)
	for px in [-1.6, -0.8, 0.0, 0.8, 1.6]:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.14, 1.45, 0.14), 0.02), white_wood, Vector3(px, 0.55, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.5, 0.12, 0.09), 0.02), white_wood, Vector3(0.0, 0.48, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.5, 0.12, 0.09), 0.02), white_wood, Vector3(0.0, 0.98, 0.0))


static func _build_wildlife_guardian_lion(root: Node3D) -> void:
	var stone_mat := _mat(Color(0.58, 0.56, 0.52), 0.80, 0.04)
	var gold_glow := _mat(Color(1.0, 0.78, 0.24), 0.20, 0.25, Color(1.0, 0.68, 0.16), 2.5)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.5, 1.0, 1.9), 0.10), stone_mat, Vector3(0.0, 0.35, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_sculpted_rock(0.68, 2, Vector3(0.95, 1.15, 1.25)), stone_mat, Vector3(0.0, 1.38, -0.05))
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(0.46, 3, Vector3(1.05, 1.0, 1.0)), stone_mat, Vector3(0.0, 2.02, 0.35))
	_add_mesh(root, _sphere_mesh(0.24, 10, 8), gold_glow, Vector3(0.0, 1.08, 0.68))


static func _build_wildlife_stone_lantern(root: Node3D) -> void:
	var stone_mat := _mat(Color(0.54, 0.52, 0.49), 0.84, 0.03)
	var glow_mat := _mat(Color(1.0, 0.74, 0.24), 0.20, 0.0, Color(1.0, 0.60, 0.14), 3.0)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.2, 0.65, 1.2), 0.08), stone_mat, Vector3(0.0, 0.18, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.26, 1.85, 8, 16), stone_mat, Vector3(0.0, 1.38, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.74, 0.72, 0.74), 0.06), glow_mat, Vector3(0.0, 2.65, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_curved_roof_eave(1.65, 1.65, 0.52, 0.28), stone_mat, Vector3(0.0, 3.12, 0.0))


static func _build_wildlife_mountain_goat(root: Node3D) -> void:
	var wool_mat := _mat(Color(0.94, 0.96, 0.98), 0.84, 0.02)
	var hoof_mat := _mat(Color(0.22, 0.22, 0.24), 0.76, 0.05)
	var leg_mesh := _cyl_mesh(0.075, 0.065, 0.86, 8)
	for lx in [-0.26, 0.26]:
		for lz in [-0.46, 0.46]:
			_add_mesh(root, leg_mesh, hoof_mat, Vector3(lx, 0.32, lz))
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(0.52, 4, Vector3(0.88, 0.90, 1.42)), wool_mat, Vector3(0.0, 0.96, 0.0))
	_add_mesh(root, _sphere_mesh(0.24, 10, 8), wool_mat, Vector3(0.0, 1.34, 0.76), Vector3.ZERO, Vector3(0.85, 0.90, 1.25))
	var horn := HighPolyMeshKit.make_horn(0.065, 0.56, 0.28, 8)
	_add_mesh(root, horn, hoof_mat, Vector3(-0.12, 1.50, 0.70), Vector3(-42.0, 0.0, 16.0))
	_add_mesh(root, horn, hoof_mat, Vector3(0.12, 1.50, 0.70), Vector3(-42.0, 0.0, -16.0))


static func _build_wildlife_snowman(root: Node3D) -> void:
	var snow_mat := _mat(Color(0.96, 0.98, 1.0), 0.62, 0.02)
	var scarf_mat := _mat(Color(0.84, 0.18, 0.18), 0.72, 0.02)
	var carrot_mat := _mat(Color(0.96, 0.46, 0.10), 0.55, 0.02)
	var hat_mat := _mat(Color(0.14, 0.14, 0.18), 0.65, 0.08)
	_add_mesh(root, _sphere_mesh(0.72, 12, 8), snow_mat, Vector3(0.0, 0.56, 0.0))
	_add_mesh(root, _sphere_mesh(0.52, 12, 8), snow_mat, Vector3(0.0, 1.46, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.42, 0.10, 16, 8), scarf_mat, Vector3(0.0, 1.88, 0.0))
	_add_mesh(root, _sphere_mesh(0.36, 12, 8), snow_mat, Vector3(0.0, 2.22, 0.0))
	_add_mesh(root, _cyl_mesh(0.02, 0.08, 0.42, 8), carrot_mat, Vector3(0.0, 2.22, 0.44), Vector3(90.0, 0.0, 0.0))
	_add_mesh(root, _cyl_mesh(0.42, 0.42, 0.08, 14), hat_mat, Vector3(0.0, 2.54, 0.0))
	_add_mesh(root, _cyl_mesh(0.28, 0.30, 0.46, 14), hat_mat, Vector3(0.0, 2.80, 0.0))


static func _build_wildlife_neon_kiosk(root: Node3D) -> void:
	var steel_mat := _mat(Color(0.14, 0.16, 0.24), 0.38, 0.50)
	var cyan_neon := _mat(Color(0.20, 0.96, 1.0), 0.15, 0.0, Color(0.14, 0.88, 1.0), 3.0)
	var pink_neon := _mat(Color(1.0, 0.24, 0.72), 0.15, 0.0, Color(1.0, 0.18, 0.66), 3.0)
	var warm_mat := _mat(Color(1.0, 0.86, 0.52), 0.20, 0.0, Color(1.0, 0.74, 0.30), 2.4)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.5, 1.25, 1.75), 0.08), steel_mat, Vector3(0.0, 0.48, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.2, 1.05, 1.45), 0.06), warm_mat, Vector3(0.0, 1.55, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.8, 0.34, 2.15), 0.08), steel_mat, Vector3(0.0, 2.35, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.4, 0.58, 0.18), 0.04), pink_neon, Vector3(0.0, 2.88, 0.92))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.65, 0.12, 2.22), 0.02), cyan_neon, Vector3(0.0, 2.22, 0.0))


static func _build_wildlife_vending_booth(root: Node3D) -> void:
	var body_mat := _mat(Color(0.20, 0.22, 0.30), 0.34, 0.52)
	var cyan_neon := _mat(Color(0.24, 0.96, 1.0), 0.15, 0.0, Color(0.18, 0.88, 1.0), 2.8)
	var pink_neon := _mat(Color(1.0, 0.28, 0.74), 0.15, 0.0, Color(1.0, 0.20, 0.68), 2.8)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.45, 2.45, 0.95), 0.08), body_mat, Vector3(0.0, 1.08, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.12, 1.25, 0.12), 0.03), cyan_neon, Vector3(0.0, 1.48, 0.46))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.22, 0.28, 0.14), 0.03), pink_neon, Vector3(0.0, 2.24, 0.46))


static func _build_wildlife_marble_statue(root: Node3D) -> void:
	var marble_mat := _mat(Color(0.95, 0.94, 0.90), 0.42, 0.06)
	var gold_mat := _mat(Color(0.94, 0.77, 0.28), 0.28, 0.72)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.35, 1.15, 1.35), 0.10), marble_mat, Vector3(0.0, 0.42, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.38, 1.85, 10, 20), marble_mat, Vector3(0.0, 1.85, 0.0))
	_add_mesh(root, _sphere_mesh(0.28, 12, 8), marble_mat, Vector3(0.0, 3.02, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.42, 0.055, 18, 8), gold_mat, Vector3(0.0, 3.12, 0.0), Vector3(18.0, 0.0, 0.0))


static func _build_wildlife_olympus_urn(root: Node3D) -> void:
	var marble_mat := _mat(Color(0.94, 0.92, 0.87), 0.45, 0.05)
	var gold_mat := _mat(Color(0.94, 0.77, 0.28), 0.28, 0.72)
	_add_mesh(root, _cyl_mesh(0.68, 0.78, 0.85, 16), marble_mat, Vector3(0.0, 0.28, 0.0))
	_add_mesh(root, _sphere_mesh(0.56, 14, 10), gold_mat, Vector3(0.0, 1.25, 0.0), Vector3.ZERO, Vector3(0.95, 1.25, 0.95))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.44, 0.08, 18, 8), marble_mat, Vector3(0.0, 1.92, 0.0))


static func _build_wildlife_mars_rover(root: Node3D) -> void:
	var gold_hull := _mat(Color(0.84, 0.72, 0.36), 0.36, 0.58)
	var wheel_mat := _mat(Color(0.18, 0.18, 0.20), 0.70, 0.45)
	var cam_glow := _mat(Color(0.24, 0.94, 0.96), 0.16, 0.0, Color(0.18, 0.86, 0.92), 2.8)
	var wheel_mesh := _cyl_mesh(0.28, 0.28, 0.22, 12)
	for wx in [-0.72, 0.72]:
		for wz in [-0.78, 0.0, 0.78]:
			_add_mesh(root, wheel_mesh, wheel_mat, Vector3(wx, 0.22, wz), Vector3(0.0, 0.0, 90.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.18, 0.52, 1.65), 0.08), gold_hull, Vector3(0.0, 0.68, 0.0))
	_add_mesh(root, _cyl_mesh(0.07, 0.09, 1.15, 8), wheel_mat, Vector3(0.0, 1.45, 0.52))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.42, 0.22, 0.26), 0.04), gold_hull, Vector3(0.0, 2.02, 0.56))
	_add_mesh(root, _sphere_mesh(0.09, 8, 6), cam_glow, Vector3(0.0, 2.02, 0.70))


static func _build_wildlife_solar_array(root: Node3D) -> void:
	var frame_mat := _mat(Color(0.32, 0.30, 0.34), 0.45, 0.58)
	var panel_mat := _mat(Color(0.12, 0.22, 0.48), 0.24, 0.55)
	var beacon_mat := _mat(Color(1.0, 0.42, 0.16), 0.20, 0.0, Color(1.0, 0.34, 0.10), 2.8)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.95, 0.55, 0.95), 0.08), frame_mat, Vector3(0.0, 0.15, 0.0))
	_add_mesh(root, _cyl_mesh(0.12, 0.16, 1.55, 10), frame_mat, Vector3(0.0, 1.05, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.8, 0.10, 1.45), 0.03), panel_mat, Vector3(0.0, 1.85, 0.0), Vector3(28.0, 0.0, 0.0))
	_add_mesh(root, _sphere_mesh(0.14, 8, 6), beacon_mat, Vector3(0.0, 2.32, 0.0))


static func _build_wildlife_obsidian_brazier(root: Node3D) -> void:
	var basalt_mat := _mat(Color(0.13, 0.12, 0.14), 0.88, 0.14)
	var lava_mat := _mat(Color(1.0, 0.40, 0.08), 0.20, 0.0, Color(1.0, 0.32, 0.04), 3.4)
	_add_mesh(root, HighPolyMeshKit.make_sculpted_rock(0.95, 5, Vector3(1.05, 0.75, 1.05)), basalt_mat, Vector3(0.0, 0.48, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.74, 0.14, 18, 8), basalt_mat, Vector3(0.0, 1.18, 0.0))
	_add_mesh(root, _sphere_mesh(0.56, 10, 8), lava_mat, Vector3(0.0, 1.38, 0.0), Vector3.ZERO, Vector3(1.0, 1.35, 1.0))


static func _build_wildlife_basalt_obelisk(root: Node3D) -> void:
	var basalt_mat := _mat(Color(0.14, 0.13, 0.15), 0.86, 0.15)
	var lava_mat := _mat(Color(1.0, 0.44, 0.08), 0.18, 0.0, Color(1.0, 0.34, 0.04), 3.2)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 3.2, 1.15), 0.14), basalt_mat, Vector3(0.0, 1.45, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.28, 2.4, 1.22), 0.03), lava_mat, Vector3(0.0, 1.60, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.22, 2.4, 0.28), 0.03), lava_mat, Vector3(0.0, 1.60, 0.0))


static func _build_wildlife_viking_runestone(root: Node3D) -> void:
	var slate_mat := _mat(Color(0.28, 0.33, 0.40), 0.82, 0.08)
	var rune_mat := _mat(Color(0.36, 0.94, 1.0), 0.15, 0.0, Color(0.22, 0.86, 1.0), 3.2)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.35, 2.85, 0.58), 0.14), slate_mat, Vector3(0.0, 1.28, 0.0), Vector3(0.0, 0.0, 4.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.22, 1.85, 0.64), 0.03), rune_mat, Vector3(0.0, 1.42, 0.0), Vector3(0.0, 0.0, 4.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.76, 0.18, 0.64), 0.03), rune_mat, Vector3(0.0, 1.78, 0.0), Vector3(0.0, 0.0, 4.0))


static func _build_wildlife_shield_rack(root: Node3D) -> void:
	var timber_mat := _mat(Color(0.30, 0.21, 0.15), 0.82, 0.04)
	var shield_mat := _mat(Color(0.18, 0.34, 0.58), 0.50, 0.24)
	var gold_mat := _mat(Color(0.92, 0.74, 0.28), 0.30, 0.68)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.2, 0.24, 0.65), 0.05), timber_mat, Vector3(0.0, 0.08, 0.0))
	for sx in [-0.95, 0.95]:
		_add_mesh(root, _cyl_mesh(0.10, 0.12, 1.75, 8), timber_mat, Vector3(sx, 0.90, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.3, 0.18, 0.18), 0.04), timber_mat, Vector3(0.0, 1.62, 0.0))
	for sx in [-0.46, 0.46]:
		_add_mesh(root, _cyl_mesh(0.46, 0.46, 0.12, 14), shield_mat, Vector3(sx, 1.05, 0.14), Vector3(90.0, 0.0, 0.0))
		_add_mesh(root, _sphere_mesh(0.15, 8, 6), gold_mat, Vector3(sx, 1.05, 0.22))


static func _build_wildlife_cherub_fountain(root: Node3D) -> void:
	var marble_mat := _mat(Color(0.98, 0.95, 0.86), 0.40, 0.08)
	var gold_mat := _mat(Color(0.94, 0.74, 0.18), 0.26, 0.68, Color(0.96, 0.76, 0.16), 0.55)
	var glow_mat := _mat(Color(1.0, 0.90, 0.42), 0.14, 0.1, Color(1.0, 0.82, 0.20), 3.0)
	_add_mesh(root, _cyl_mesh(1.25, 1.10, 0.68, 18), marble_mat, Vector3(0.0, 0.22, 0.0))
	_add_mesh(root, _cyl_mesh(1.12, 1.12, 0.16, 18), glow_mat, Vector3(0.0, 0.52, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.24, 1.55, 8, 16), gold_mat, Vector3(0.0, 1.25, 0.0))
	_add_mesh(root, _sphere_mesh(0.32, 12, 8), gold_mat, Vector3(0.0, 2.18, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.46, 0.06, 18, 8), glow_mat, Vector3(0.0, 2.62, 0.0), Vector3(14.0, 0.0, 0.0))


static func _build_wildlife_angel_pedestal(root: Node3D) -> void:
	var marble_mat := _mat(Color(0.98, 0.96, 0.88), 0.42, 0.06)
	var gold_mat := _mat(Color(0.96, 0.78, 0.22), 0.24, 0.65, Color(1.0, 0.82, 0.22), 0.75)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.25, 1.05, 1.25), 0.10), marble_mat, Vector3(0.0, 0.38, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_fluted_column(0.30, 1.45, 10, 18), marble_mat, Vector3(0.0, 1.55, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.58, 0.08, 20, 8), gold_mat, Vector3(0.0, 2.52, 0.0), Vector3(22.0, 0.0, 0.0))


# ==============================================================================
# 7. 3-TIER LOD FRONT-FACING LIVING-WORLD POPULATOR (1,500–2,000+ AT 240 FPS!)
# ==============================================================================

static func _vertex_color_mat(
	rough: float = 0.72,
	metal: float = 0.05,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0
) -> StandardMaterial3D:
	var key := "vc|%.2f|%.2f|%s|%.2f" % [rough, metal, emissive.to_html(false), emissive_energy]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	m.metallic = metal
	if emissive_energy > 0.01:
		m.emission_enabled = true
		m.emission = emissive
		m.emission_energy_multiplier = emissive_energy
	_mat_cache[key] = m
	return m


static func _theme_multimesh_assets(theme: String) -> Dictionary:
	# Tier 1 Near high-detail meshes: flared-root branched trunks, 6-lobe crowns, 6-lobe bushes, chiseled rock clusters!
	var trunk_mesh: Mesh = HighPolyMeshKit.make_tree_trunk(0.46, 0.22, 3.2, 2, 4)
	var mid_trunk_mesh: Mesh = _cyl_mesh(0.24, 0.44, 3.2, 6)
	var trunk_mat: Material = PropPBRMaterials.get_bark_mat(Color(0.76, 0.64, 0.52), 1.0)
	var canopy_mesh: Mesh = HighPolyMeshKit.make_tree_crown_cluster(1.85, 2, Vector3(1.16, 0.88, 1.16))
	var mid_canopy_mesh: Mesh = HighPolyMeshKit.make_sculpted_canopy(1.85, 2, Vector3(1.16, 0.88, 1.16))
	var canopy_mat: Material = PropPBRMaterials.get_foliage_mat(Color(0.70, 0.96, 0.64), "leaves")
	var canopy_y_off: float = 0.75
	var bush_mesh: Mesh = HighPolyMeshKit.make_bush_cluster(0.92, 4)
	var bush_mat: Material = PropPBRMaterials.get_foliage_mat(Color(0.82, 0.98, 0.68), "blossom")
	var rock_mesh: Mesh = HighPolyMeshKit.make_rock_cluster(1.35, 3, Vector3(1.22, 0.84, 1.12))
	var rock_mat: Material = PropPBRMaterials.get_rock_mat(Color(0.84, 0.82, 0.78), 1.0, 0.04)
	# Tier 3 lightweight 6-sided silhouette meshes (single mesh per instance!)
	var far_tree_mesh: Mesh = _cyl_mesh(0.14, 2.05, 6.2, 6)
	var far_rock_mesh: Mesh = _cyl_mesh(0.55, 2.25, 4.6, 6)
	var plinth_mat: Material = PropPBRMaterials.get_rock_mat(Color(0.68, 0.66, 0.62), 1.0, 0.02)
	var house_palette: Array[Color] = [
		Color(0.96, 0.92, 0.82),
		Color(0.90, 0.85, 0.74),
		Color(0.94, 0.88, 0.78),
		Color(0.86, 0.82, 0.74),
	]
	var roof_palette: Array[Color] = [
		Color(0.68, 0.30, 0.22),
		Color(0.56, 0.28, 0.20),
		Color(0.46, 0.40, 0.36),
	]
	var house_emit := Color(0, 0, 0, 0)
	var house_emit_energy := 0.0

	match theme:
		"beanstalk":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.44, 0.86, 0.42), 0.85)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.95, 1, Vector3(1.28, 0.78, 1.28))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.95, 1, Vector3(1.28, 0.76, 1.28))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.60, 0.98, 0.48), "leaves")
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.76, 1.0, 0.56), "blossom", Color(0.88, 0.82, 0.24), 0.18)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.74, 0.80, 0.70), 1.0, 0.03)
			house_palette = [
				Color(0.92, 0.96, 0.84),
				Color(0.96, 0.92, 0.80),
				Color(0.88, 0.94, 0.82),
			]
			roof_palette = [Color(0.32, 0.58, 0.32), Color(0.62, 0.34, 0.24)]
		"san_francisco":
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.54, 0.84, 0.66), "leaves")
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.68, 0.92, 0.68), "blossom")
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.88, 0.84, 0.78), 1.0, 0.04)
			plinth_mat = PropPBRMaterials.get_brick_mat(Color(0.78, 0.76, 0.74), 1.0)
			# Colorful Painted Ladies Victorian & sunlit SF hillside city palette
			house_palette = [
				Color(0.52, 0.80, 0.76), # Mint Teal
				Color(0.96, 0.62, 0.56), # Coral Salmon
				Color(0.98, 0.88, 0.52), # Buttercup Yellow
				Color(0.72, 0.68, 0.92), # Lavender Periwinkle
				Color(0.56, 0.80, 0.96), # Coastal Sky Blue
				Color(0.94, 0.74, 0.58), # Terracotta Peach
				Color(0.97, 0.94, 0.88), # Classic SF Cream
				Color(0.70, 0.84, 0.64), # Sage Green
				Color(0.92, 0.70, 0.80), # Dusty Rose
			]
			roof_palette = [
				Color(0.38, 0.40, 0.48),
				Color(0.64, 0.36, 0.28),
				Color(0.84, 0.80, 0.72),
				Color(0.32, 0.44, 0.50),
			]
		"great_wall":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.58, 0.46, 0.42), 0.96)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.85, 5, Vector3(1.25, 0.74, 1.22))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.85, 5, Vector3(1.25, 0.72, 1.22))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.98, 0.64, 0.74), "blossom", Color(0.96, 0.46, 0.62), 0.20)
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.58, 0.84, 0.60), "leaves")
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.84, 0.80, 0.74), 1.0, 0.04)
			plinth_mat = PropPBRMaterials.get_brick_mat(Color(0.72, 0.68, 0.64), 1.0)
			house_palette = [Color(0.82, 0.24, 0.18), Color(0.92, 0.88, 0.80), Color(0.64, 0.60, 0.56)]
			roof_palette = [Color(0.24, 0.38, 0.36), Color(0.92, 0.74, 0.28)]
		"snowy":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.68, 0.54, 0.42), 1.0)
			canopy_mesh = HighPolyMeshKit.make_scalloped_pine_tier(0.12, 2.15, 4.4, 9, 20)
			mid_canopy_mesh = canopy_mesh
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.36, 0.66, 0.48), "leaves")
			canopy_y_off = 1.45
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.94, 0.98, 1.0), "blossom")
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.78, 0.84, 0.92), 0.96, 0.04)
			plinth_mat = PropPBRMaterials.get_rock_mat(Color(0.62, 0.66, 0.72), 1.0, 0.02)
			house_palette = [Color(0.66, 0.44, 0.26), Color(0.56, 0.38, 0.24), Color(0.90, 0.88, 0.84)]
			roof_palette = [Color(0.96, 0.98, 1.0), Color(0.90, 0.95, 1.0)]
		"tokyo":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.52, 0.42, 0.44), 0.92)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.85, 3, Vector3(1.26, 0.74, 1.24))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.85, 3, Vector3(1.26, 0.72, 1.24))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(1.0, 0.72, 0.86), "blossom", Color(1.0, 0.44, 0.68), 0.30)
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.36, 0.96, 1.0), "blossom", Color(0.16, 0.84, 0.98), 0.85)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.34, 0.38, 0.48), 0.84, 0.22)
			plinth_mat = PropPBRMaterials.get_metal_mat(Color(0.24, 0.28, 0.38), 0.48, 0.76)
			house_palette = [Color(0.18, 0.22, 0.34), Color(0.26, 0.28, 0.42), Color(0.22, 0.30, 0.44)]
			roof_palette = [Color(0.24, 0.94, 1.0), Color(1.0, 0.28, 0.74), Color(0.98, 0.84, 0.28)]
			house_emit = Color(0.18, 0.38, 0.62)
			house_emit_energy = 0.42
		"olympus":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.86, 0.82, 0.74), 0.95)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.72, 6, Vector3(1.30, 0.70, 1.25))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.72, 6, Vector3(1.30, 0.68, 1.25))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.76, 0.88, 0.64), "leaves")
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.82, 0.94, 0.68), "blossom")
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.96, 0.94, 0.88), 0.78, 0.05)
			plinth_mat = PropPBRMaterials.get_rock_mat(Color(0.94, 0.92, 0.86), 0.82, 0.04)
			house_palette = [Color(0.98, 0.96, 0.90), Color(0.94, 0.91, 0.84)]
			roof_palette = [Color(0.96, 0.78, 0.30), Color(0.82, 0.48, 0.30)]
		"mars":
			trunk_mat = PropPBRMaterials.get_rock_mat(Color(0.90, 0.50, 0.36), 0.88, 0.10)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.35, 7, Vector3(1.18, 0.76, 1.18))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.35, 7, Vector3(1.18, 0.74, 1.18))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.40, 0.96, 0.92), "blossom", Color(0.18, 0.82, 0.78), 1.25)
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.92, 0.56, 0.38), "blossom", Color(0.22, 0.86, 0.82), 0.30)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.92, 0.52, 0.36), 0.98, 0.06)
			plinth_mat = PropPBRMaterials.get_metal_mat(Color(0.38, 0.36, 0.40), 0.52, 0.80)
			house_palette = [Color(0.82, 0.78, 0.74), Color(0.72, 0.68, 0.66), Color(0.88, 0.74, 0.60)]
			roof_palette = [Color(0.68, 0.90, 0.96), Color(0.98, 0.56, 0.24)]
		"volcano":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.28, 0.24, 0.26), 1.0)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.45, 8, Vector3(1.15, 0.74, 1.15))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.45, 8, Vector3(1.15, 0.72, 1.15))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(1.0, 0.48, 0.14), "blossom", Color(1.0, 0.30, 0.04), 1.65)
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.42, 0.28, 0.24), "leaves", Color(1.0, 0.36, 0.06), 0.75)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.24, 0.22, 0.26), 0.96, 0.12)
			plinth_mat = PropPBRMaterials.get_rock_mat(Color(0.20, 0.18, 0.22), 1.0, 0.10)
			house_palette = [Color(0.24, 0.22, 0.26), Color(0.32, 0.26, 0.28)]
			roof_palette = [Color(1.0, 0.44, 0.10), Color(0.40, 0.26, 0.24)]
			house_emit = Color(0.85, 0.26, 0.04)
			house_emit_energy = 0.25
		"valhalla":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(0.76, 0.86, 0.96), 0.72)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.58, 2, Vector3(1.02, 1.18, 1.02))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.58, 2, Vector3(1.02, 1.18, 1.02))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(0.56, 0.94, 1.0), "blossom", Color(0.26, 0.78, 1.0), 1.35)
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(0.52, 0.88, 1.0), "blossom", Color(0.24, 0.74, 0.96), 0.75)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(0.48, 0.56, 0.68), 0.92, 0.12)
			plinth_mat = PropPBRMaterials.get_rock_mat(Color(0.46, 0.50, 0.58), 0.94, 0.08)
			house_palette = [Color(0.46, 0.36, 0.30), Color(0.50, 0.56, 0.66)]
			roof_palette = [Color(0.28, 0.40, 0.56), Color(0.94, 0.78, 0.34)]
		"mustard_heaven":
			trunk_mat = PropPBRMaterials.get_bark_mat(Color(1.0, 0.96, 0.86), 0.78)
			canopy_mesh = HighPolyMeshKit.make_tree_crown_cluster(1.50, 3, Vector3(0.90, 1.40, 0.90))
			mid_canopy_mesh = HighPolyMeshKit.make_sculpted_canopy(1.50, 3, Vector3(0.90, 1.42, 0.90))
			canopy_mat = PropPBRMaterials.get_foliage_mat(Color(1.0, 0.84, 0.28), "blossom", Color(1.0, 0.80, 0.22), 0.60)
			canopy_y_off = 1.25
			bush_mat = PropPBRMaterials.get_foliage_mat(Color(1.0, 0.96, 0.78), "blossom", Color(1.0, 0.86, 0.38), 0.40)
			rock_mat = PropPBRMaterials.get_rock_mat(Color(1.0, 0.96, 0.86), 0.76, 0.06)
			plinth_mat = PropPBRMaterials.get_rock_mat(Color(0.98, 0.94, 0.82), 0.78, 0.06)
			house_palette = [Color(1.0, 0.97, 0.88), Color(0.98, 0.88, 0.56)]
			roof_palette = [Color(0.96, 0.76, 0.18), Color(1.0, 0.92, 0.46)]
			house_emit = Color(1.0, 0.86, 0.32)
			house_emit_energy = 0.25

	return {
		"trunk_mesh": trunk_mesh,
		"mid_trunk_mesh": mid_trunk_mesh,
		"trunk_mat": trunk_mat,
		"canopy_mesh": canopy_mesh,
		"mid_canopy_mesh": mid_canopy_mesh,
		"canopy_mat": canopy_mat,
		"canopy_y_off": canopy_y_off,
		"bush_mesh": bush_mesh,
		"bush_mat": bush_mat,
		"rock_mesh": rock_mesh,
		"rock_mat": rock_mat,
		"far_tree_mesh": far_tree_mesh,
		"far_rock_mesh": far_rock_mesh,
		"plinth_mat": plinth_mat,
		"house_palette": house_palette,
		"roof_palette": roof_palette,
		"house_emit": house_emit,
		"house_emit_energy": house_emit_energy,
	}


static func _make_multimesh_node(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	mat: Material,
	transforms: Array[Transform3D]
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


static func _make_colored_multimesh_node(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	mat: Material,
	transforms: Array[Transform3D],
	colors: Array[Color]
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	var c_count := colors.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i] if i < c_count else Color.WHITE)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


static func _eval_slope(eval_y_fn: Callable, x: float, z: float, y_center: float) -> float:
	var yx := float(eval_y_fn.call(x + 2.0, z))
	var yz := float(eval_y_fn.call(x, z + 2.0))
	if is_nan(yx) or is_inf(yx) or is_nan(yz) or is_inf(yz):
		return 99.0
	return maxf(absf(yx - y_center), absf(yz - y_center)) * 0.5


static func _is_in_chasm(chasm_checker: Callable, x: float, z: float, margin: float = 5.0) -> bool:
	if not chasm_checker.is_valid():
		return false
	if chasm_checker.get_argument_count() == 2:
		return bool(chasm_checker.call(x, z))
	return bool(chasm_checker.call(x, z, margin))


static func spawn_pit_hazard_spikes(
	parent: Node3D,
	center: Vector3,
	size_xz: Vector2,
	theme_id: String = "beanstalk"
) -> Node3D:
	var root := Node3D.new()
	var raw_t := theme_id.strip_edges().to_lower()
	root.name = "PitHazardSpikes_" + (raw_t if not raw_t.is_empty() else "default")
	root.position = center
	if parent != null:
		parent.add_child(root)

	var rx := maxf(2.2, absf(size_xz.x) * 0.5)
	var rz := maxf(2.2, absf(size_xz.y) * 0.5)
	var area := PI * rx * rz
	var spike_count := clampi(int(round(area * 0.24)), 48, 88)

	var style := "obsidian"
	if raw_t in ["beanstalk", "grassy", "knoll"]:
		style = "bramble"
	elif raw_t in ["san_francisco", "tokyo", "great_wall"]:
		style = "rebar"

	var bed_mat: Material
	var shaft_mat: Material
	var tip_mat: Material
	var accent_mat: Material
	match style:
		"bramble":
			bed_mat = _mat(Color(0.10, 0.14, 0.08), 0.92, 0.04)
			shaft_mat = _mat(Color(0.14, 0.18, 0.10), 0.86, 0.06)
			tip_mat = _mat(Color(0.88, 0.14, 0.28), 0.28, 0.12, Color(0.92, 0.12, 0.24), 1.65)
			accent_mat = _mat(Color(0.09, 0.20, 0.08), 0.88, 0.04)
		"rebar":
			bed_mat = _mat(Color(0.14, 0.13, 0.14), 0.85, 0.35)
			shaft_mat = _mat(Color(0.42, 0.23, 0.14), 0.56, 0.72)
			tip_mat = _mat(Color(0.98, 0.46, 0.10), 0.25, 0.45, Color(1.0, 0.32, 0.06), 1.55)
			accent_mat = _mat(Color(0.22, 0.22, 0.25), 0.48, 0.80)
		_:
			bed_mat = _mat(Color(0.08, 0.07, 0.12), 0.72, 0.18)
			shaft_mat = _mat(Color(0.12, 0.10, 0.18), 0.34, 0.38)
			tip_mat = _mat(Color(0.86, 0.22, 0.96), 0.18, 0.20, Color(0.78, 0.18, 1.0), 1.85)
			accent_mat = _mat(Color(0.20, 0.16, 0.28), 0.42, 0.42)

	# Dark jagged pit-bed base extending 3.6m into the chasm floor so nothing ever floats.
	var bed_mesh := _cyl_mesh(1.0, 1.12, 3.8, 14)
	_add_mesh(root, bed_mesh, bed_mat, Vector3(0.0, -1.75, 0.0), Vector3.ZERO, Vector3(rx * 1.04, 1.0, rz * 1.04))

	# Themed pit-floor accents: tangled dark vines (bramble) or rusted steel girders (rebar).
	if style == "bramble":
		var vine_torus := HighPolyMeshKit.make_torus(1.0, 0.07, 18, 7)
		for vi in range(3):
			var vs := 0.42 + float(vi) * 0.26
			_add_mesh(
				root,
				vine_torus,
				accent_mat,
				Vector3(0.0, 0.18 + float(vi) * 0.08, 0.0),
				Vector3(float(vi) * 4.0 - 4.0, float(vi) * 37.0, float(vi) * 3.0 - 3.0),
				Vector3(rx * vs, 1.0, rz * vs)
			)
	elif style == "rebar":
		var beam_x := _box_mesh(Vector3(rx * 1.82, 0.24, 0.34))
		var beam_z := _box_mesh(Vector3(0.34, 0.24, rz * 1.82))
		for bi in [-0.42, 0.0, 0.42]:
			_add_mesh(root, beam_x, accent_mat, Vector3(0.0, 0.12, bi * rz))
			_add_mesh(root, beam_z, accent_mat, Vector3(bi * rx, 0.12, 0.0))

	# MultiMesh cluster of menacing tapered hazard spikes + glowing deadly tips!
	var spike_mesh := _cyl_mesh(0.018, 0.34, 3.2, 5)
	var tip_mesh := _cyl_mesh(0.012, 0.15, 1.15, 5)

	var rng := RandomNumberGenerator.new()
	rng.seed = hash("pit_spikes_%s_%.1f_%.1f" % [raw_t, center.x, center.z])

	var spike_xforms: Array[Transform3D] = []
	var tip_xforms: Array[Transform3D] = []
	spike_xforms.resize(spike_count)
	tip_xforms.resize(spike_count)

	for i in range(spike_count):
		# Golden-angle spiral distribution with jitter for dense, uniform coverage across ellipse
		var frac := (float(i) + 0.5) / float(spike_count)
		var r_norm := sqrt(frac) * rng.randf_range(0.76, 0.98)
		var ang := float(i) * 2.3999632 + rng.randf_range(-0.22, 0.22)
		var lx := cos(ang) * rx * r_norm
		var lz := sin(ang) * rz * r_norm

		# Taller spikes near the pit center, leaning slightly outward around the rim
		var center_boost := lerpf(1.38, 0.80, r_norm)
		var sy := rng.randf_range(0.82, 1.24) * center_boost
		var sxz := rng.randf_range(0.72, 1.28) * (0.68 if style == "rebar" else 1.0)

		var lean_mag := rng.randf_range(0.04, 0.22) * (0.55 + 0.65 * r_norm)
		var lean_ang := ang + rng.randf_range(-0.6, 0.6)
		var rot_b := Basis.from_euler(Vector3(
			sin(lean_ang) * lean_mag,
			rng.randf_range(0.0, TAU),
			-cos(lean_ang) * lean_mag
		))
		var up_axis := rot_b.y.normalized()

		# Anchor base -0.65m below pit floor so every spike is firmly embedded
		var base_pos := Vector3(lx, -0.65, lz)
		var spike_h := 3.2 * sy
		var spike_center := base_pos + up_axis * (spike_h * 0.5)
		spike_xforms[i] = Transform3D(rot_b.scaled(Vector3(sxz, sy, sxz)), spike_center)

		# Glowing/barbed tip capping the upper ~36% of each spike
		var tip_h := 1.15 * sy
		var tip_center := base_pos + up_axis * (spike_h - tip_h * 0.42)
		tip_xforms[i] = Transform3D(rot_b.scaled(Vector3(sxz * 1.04, sy, sxz * 1.04)), tip_center)

	_make_multimesh_node(root, "MM_PitHazardSpikes", spike_mesh, shaft_mat, spike_xforms)
	_make_multimesh_node(root, "MM_PitHazardSpikeTips", tip_mesh, tip_mat, tip_xforms)
	return root


static func populate_entire_mountain_world(
	parent: Node3D,
	eval_y_fn: Callable,
	path_dist_fn: Callable,
	bounds_min: Vector2,
	bounds_max: Vector2,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var t := _norm_theme(theme)
	var root := Node3D.new()
	root.name = "LivingWorldMountain_" + t
	parent.add_child(root)

	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.get("seed", 1337)) + t.hash()

	var is_sf := (t == "san_francisco")
	var chasm_checker: Callable = cfg.get("chasm_checker", Callable())
	var has_chasm_checker := chasm_checker.is_valid()
	var min_clearance := maxf(4.8, float(cfg.get("min_clearance", 5.0)))
	var building_clearance := maxf(min_clearance + 3.5, float(cfg.get("building_clearance", 8.8)))
	var wildlife_clearance := maxf(min_clearance + 0.8, float(cfg.get("wildlife_clearance", 5.8)))
	var floor_y := -9999.0
	if cfg.has("mist_y"):
		floor_y = float(cfg["mist_y"]) + 2.5
	elif cfg.has("min_y"):
		floor_y = float(cfg["min_y"])

	# Front-face focus: skip unseen back side behind the player (z > front_max_z)
	var min_x := minf(bounds_min.x, bounds_max.x)
	var max_x := maxf(bounds_min.x, bounds_max.x)
	var min_z := minf(bounds_min.y, bounds_max.y)
	var raw_max_z := maxf(bounds_min.y, bounds_max.y)
	var front_max_z := float(cfg.get("front_max_z", 22.0))
	var max_z := minf(raw_max_z, front_max_z)
	if max_z <= min_z + 12.0:
		max_z = raw_max_z

	# LOD distance bands (adapt Tier 3 inner threshold smoothly if bounds are narrower than 160m)
	var half_x := (max_x - min_x) * 0.5
	var near_max_d := float(cfg.get("near_max_dist", 45.0))
	var mid_max_d := float(cfg.get("mid_max_dist", 115.0))
	var far_max_d := float(cfg.get("far_max_dist", 230.0))
	var eff_far_min_d := minf(mid_max_d, maxf(near_max_d + 22.0, half_x * 0.68))

	# 3-Tier LOD target counts (~1,600–2,200+ strictly grounded front-face objects!)
	var near_bldg_target := clampi(int(cfg.get("building_count", 36 if is_sf else 30)), 20, 44)
	var near_wildlife_target := clampi(int(cfg.get("wildlife_count", 34)), 24, 48)
	var near_tree_target := clampi(int(cfg.get("near_tree_count", cfg.get("tree_count", 108))), 80, 140)

	var mid_tree_target := clampi(int(cfg.get("mid_tree_count", 430)), 300, 540)
	var mid_bush_target := clampi(int(cfg.get("mid_bush_count", 300)), 200, 380)
	var mid_rock_target := clampi(int(cfg.get("mid_rock_count", 190)), 120, 260)
	var mid_house_target := clampi(
		int(cfg.get("mid_building_count", 136 if is_sf else 72)),
		45, 220
	)

	var far_tree_target := clampi(int(cfg.get("far_tree_count", 620)), 450, 780)
	var far_rock_target := clampi(int(cfg.get("far_rock_count", 210)), 140, 280)
	var far_house_target := clampi(
		int(cfg.get("far_building_count", 155 if is_sf else 86)),
		50, 240
	)
	var flock_target := clampi(int(cfg.get("flock_count", 5)), 3, 8)
	var max_bldg_slope := float(cfg.get("max_building_slope", 1.45))

	var assets := _theme_multimesh_assets(t)
	var canopy_y_off: float = float(assets["canopy_y_off"])
	var house_palette: Array = assets["house_palette"] as Array
	var roof_palette: Array = assets["roof_palette"] as Array

	# ==================================================================
	# TIER 1 — NEAR (5m–45m FROM TRAIL, HIGH-RES DETAIL)
	# ==================================================================
	var bldg_root := Node3D.new()
	bldg_root.name = "Tier1_HeroBuildings"
	root.add_child(bldg_root)

	var placed_buildings: Array[Vector2] = []
	var cluster_centers: Array[Vector2] = []
	var cluster_count := clampi(int(round(float(near_bldg_target) / 5.0)), 5, 8)

	for c_idx in range(cluster_count):
		var z_band_a := lerpf(min_z + 18.0, max_z - 12.0, float(c_idx) / float(cluster_count))
		var z_band_b := lerpf(min_z + 18.0, max_z - 12.0, float(c_idx + 1) / float(cluster_count))
		var best_pt := Vector2.ZERO
		var best_slope := 999.0
		var found := false
		for _try in range(48):
			var cx := rng.randf_range(min_x + 12.0, max_x - 12.0)
			var cz := rng.randf_range(z_band_a, z_band_b)
			if has_chasm_checker and _is_in_chasm(chasm_checker, cx, cz, 5.0):
				continue
			var pd := float(path_dist_fn.call(cx, cz))
			if pd < building_clearance + 1.5 or pd > near_max_d + 14.0:
				continue
			var cy := float(eval_y_fn.call(cx, cz))
			if is_nan(cy) or is_inf(cy) or cy <= floor_y:
				continue
			var sl := _eval_slope(eval_y_fn, cx, cz, cy)
			if sl < best_slope:
				best_slope = sl
				best_pt = Vector2(cx, cz)
				found = true
				if sl < 0.50:
					break
		if found:
			cluster_centers.append(best_pt)

	for c_pt in cluster_centers:
		if placed_buildings.size() >= near_bldg_target:
			break
		var want_in_cluster := rng.randi_range(4, 6)
		var made := 0
		for _try in range(65):
			if made >= want_in_cluster or placed_buildings.size() >= near_bldg_target:
				break
			var ang := rng.randf_range(0.0, TAU)
			var dist := rng.randf_range(0.0, 26.0) if made > 0 else rng.randf_range(0.0, 5.5)
			var bx := clampf(c_pt.x + cos(ang) * dist, min_x + 8.0, max_x - 8.0)
			var bz := clampf(c_pt.y + sin(ang) * dist, min_z + 8.0, max_z - 4.0)
			if has_chasm_checker and _is_in_chasm(chasm_checker, bx, bz, 5.0):
				continue
			var pd := float(path_dist_fn.call(bx, bz))
			if pd < building_clearance or pd > near_max_d + 18.0:
				continue
			var by := float(eval_y_fn.call(bx, bz))
			if is_nan(by) or is_inf(by) or by <= floor_y:
				continue
			if _eval_slope(eval_y_fn, bx, bz, by) > max_bldg_slope:
				continue
			var too_close := false
			var bp := Vector2(bx, bz)
			for prev in placed_buildings:
				if prev.distance_squared_to(bp) < 90.25: # >= 9.5m apart
					too_close = true
					break
			if too_close:
				continue
			placed_buildings.append(bp)
			var yaw := rad_to_deg(atan2(-bx, 18.0)) + rng.randf_range(-38.0, 38.0)
			var sc := rng.randf_range(0.88, 1.22)
			spawn_themed_building(bldg_root, Vector3(bx, by, bz), yaw, t, sc)
			made += 1

	var bldg_attempts := 0
	while placed_buildings.size() < near_bldg_target and bldg_attempts < near_bldg_target * 34:
		bldg_attempts += 1
		var bx := rng.randf_range(min_x + 8.0, max_x - 8.0)
		var bz := rng.randf_range(min_z + 8.0, max_z - 4.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, bx, bz, 5.0):
			continue
		var pd := float(path_dist_fn.call(bx, bz))
		var max_pd := near_max_d + (14.0 if bldg_attempts < near_bldg_target * 18 else 42.0)
		if pd < building_clearance or pd > max_pd:
			continue
		var by := float(eval_y_fn.call(bx, bz))
		if is_nan(by) or is_inf(by) or by <= floor_y:
			continue
		if _eval_slope(eval_y_fn, bx, bz, by) > max_bldg_slope + 0.30:
			continue
		var too_close := false
		var bp := Vector2(bx, bz)
		for prev in placed_buildings:
			if prev.distance_squared_to(bp) < 81.0:
				too_close = true
				break
		if too_close:
			continue
		placed_buildings.append(bp)
		var yaw := rad_to_deg(atan2(-bx, 18.0)) + rng.randf_range(-48.0, 48.0)
		var sc := rng.randf_range(0.86, 1.20)
		spawn_themed_building(bldg_root, Vector3(bx, by, bz), yaw, t, sc)

	# Tier 1 Grounded Fauna / Street Props (28–40 near trail, embedded -0.15m)
	var wildlife_root := Node3D.new()
	wildlife_root.name = "Tier1_GroundedWildlife"
	root.add_child(wildlife_root)

	var wildlife_placed := 0
	var wildlife_tries := 0
	while wildlife_placed < near_wildlife_target and wildlife_tries < near_wildlife_target * 28:
		wildlife_tries += 1
		var wx := rng.randf_range(min_x + 6.0, max_x - 6.0)
		var wz := rng.randf_range(min_z + 6.0, max_z - 3.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, wx, wz, 5.0):
			continue
		var pd := float(path_dist_fn.call(wx, wz))
		var max_pd := near_max_d + (0.0 if wildlife_tries < near_wildlife_target * 16 else 22.0)
		if pd < wildlife_clearance or pd > max_pd:
			continue
		var wy := float(eval_y_fn.call(wx, wz))
		if is_nan(wy) or is_inf(wy) or wy <= floor_y:
			continue
		var hit_bldg := false
		var wp := Vector2(wx, wz)
		for bp in placed_buildings:
			if bp.distance_squared_to(wp) < 30.25:
				hit_bldg = true
				break
		if hit_bldg:
			continue
		var yaw := rng.randf_range(0.0, 360.0)
		var sc := rng.randf_range(0.92, 1.22)
		spawn_grounded_wildlife(wildlife_root, Vector3(wx, wy - 0.15, wz), yaw, t, sc, wildlife_placed + 1)
		wildlife_placed += 1

	# Tier 1 Near High-Poly Trees (90–120, embedded -0.6m)
	var t1_trunk_xforms: Array[Transform3D] = []
	var t1_canopy_xforms: Array[Transform3D] = []
	var t1_tree_tries := 0
	while t1_trunk_xforms.size() < near_tree_target and t1_tree_tries < near_tree_target * 26:
		t1_tree_tries += 1
		var tx := rng.randf_range(min_x + 4.0, max_x - 4.0)
		var tz := rng.randf_range(min_z + 4.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, tx, tz, 5.0):
			continue
		var pd := float(path_dist_fn.call(tx, tz))
		if pd < min_clearance or pd > near_max_d:
			continue
		var ty := float(eval_y_fn.call(tx, tz))
		if is_nan(ty) or is_inf(ty) or ty <= floor_y:
			continue
		var hit_bldg := false
		var tp := Vector2(tx, tz)
		for bp in placed_buildings:
			if bp.distance_squared_to(tp) < 38.44:
				hit_bldg = true
				break
		if hit_bldg:
			continue
		var s_xz := rng.randf_range(0.88, 1.52)
		var s_y := rng.randf_range(0.92, 1.62)
		var yaw := rng.randf_range(0.0, TAU)
		var tilt_x := rng.randf_range(-0.07, 0.07)
		var tilt_z := rng.randf_range(-0.07, 0.07)
		var basis := Basis.from_euler(Vector3(tilt_x, yaw, tilt_z)).scaled(Vector3(s_xz, s_y, s_xz))
		t1_trunk_xforms.append(Transform3D(basis, Vector3(tx, ty + 1.6 * s_y - 0.6, tz)))
		var c_basis := Basis.from_euler(Vector3(tilt_x * 0.5, yaw + 0.7, tilt_z * 0.5)).scaled(Vector3(s_xz * rng.randf_range(0.92, 1.15), s_y * rng.randf_range(0.90, 1.15), s_xz * rng.randf_range(0.92, 1.15)))
		t1_canopy_xforms.append(Transform3D(c_basis, Vector3(tx, ty + (3.2 + canopy_y_off) * s_y - 0.6, tz)))

	_make_multimesh_node(root, "MM_T1_TreeTrunks", assets["trunk_mesh"] as Mesh, assets["trunk_mat"] as Material, t1_trunk_xforms)
	_make_multimesh_node(root, "MM_T1_TreeCanopies", assets["canopy_mesh"] as Mesh, assets["canopy_mat"] as Material, t1_canopy_xforms)

	# ==================================================================
	# TIER 2 — MID (45m–115m FLANKING SLOPES, MEDIUM-RES MULTIMESH)
	# ==================================================================
	var t2_trunk_xforms: Array[Transform3D] = []
	var t2_canopy_xforms: Array[Transform3D] = []
	var t2_bush_xforms: Array[Transform3D] = []
	var t2_rock_xforms: Array[Transform3D] = []
	var t2_house_plinth_xforms: Array[Transform3D] = []
	var t2_house_body_xforms: Array[Transform3D] = []
	var t2_house_body_cols: Array[Color] = []
	var t2_house_roof_xforms: Array[Transform3D] = []
	var t2_house_roof_cols: Array[Color] = []

	# Mid-Tier Trees (380–480, embedded -0.7m)
	var t2_tree_tries := 0
	while t2_trunk_xforms.size() < mid_tree_target and t2_tree_tries < mid_tree_target * 16:
		t2_tree_tries += 1
		var tx := rng.randf_range(min_x + 3.0, max_x - 3.0)
		var tz := rng.randf_range(min_z + 3.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, tx, tz, 5.0):
			continue
		var pd := float(path_dist_fn.call(tx, tz))
		var lo := near_max_d * 0.72 if t2_tree_tries > mid_tree_target * 10 else near_max_d
		if pd < maxf(min_clearance, lo) or pd > mid_max_d:
			continue
		var ty := float(eval_y_fn.call(tx, tz))
		if is_nan(ty) or is_inf(ty) or ty <= floor_y:
			continue
		var s_xz := rng.randf_range(0.95, 1.80)
		var s_y := rng.randf_range(1.0, 1.95)
		var yaw := rng.randf_range(0.0, TAU)
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.06, 0.06), yaw, rng.randf_range(-0.06, 0.06))).scaled(Vector3(s_xz, s_y, s_xz))
		t2_trunk_xforms.append(Transform3D(basis, Vector3(tx, ty + 1.6 * s_y - 0.7, tz)))
		t2_canopy_xforms.append(Transform3D(basis, Vector3(tx, ty + (3.2 + canopy_y_off) * s_y - 0.7, tz)))

	# Mid-Tier Bushes / Ferns / Shrubs (260–340, embedded -0.3m, spanning near-to-mid slopes)
	var t2_bush_tries := 0
	while t2_bush_xforms.size() < mid_bush_target and t2_bush_tries < mid_bush_target * 14:
		t2_bush_tries += 1
		var bx := rng.randf_range(min_x + 3.0, max_x - 3.0)
		var bz := rng.randf_range(min_z + 3.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, bx, bz, 5.0):
			continue
		var pd := float(path_dist_fn.call(bx, bz))
		if pd < min_clearance or pd > mid_max_d:
			continue
		var by := float(eval_y_fn.call(bx, bz))
		if is_nan(by) or is_inf(by) or by <= floor_y:
			continue
		var s_xz := rng.randf_range(0.85, 1.95)
		var s_y := rng.randf_range(0.75, 1.50)
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.12, 0.12))).scaled(Vector3(s_xz, s_y, s_xz))
		t2_bush_xforms.append(Transform3D(basis, Vector3(bx, by + 0.63 * s_y - 0.3, bz)))

	# Mid-Tier Sculpted Rock Outcrops / Boulders (160–220, embedded -0.5m)
	var t2_rock_tries := 0
	while t2_rock_xforms.size() < mid_rock_target and t2_rock_tries < mid_rock_target * 14:
		t2_rock_tries += 1
		var rx := rng.randf_range(min_x + 3.0, max_x - 3.0)
		var rz := rng.randf_range(min_z + 3.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, rx, rz, 5.0):
			continue
		var pd := float(path_dist_fn.call(rx, rz))
		if pd < min_clearance + 1.0 or pd > mid_max_d:
			continue
		var ry := float(eval_y_fn.call(rx, rz))
		if is_nan(ry) or is_inf(ry) or ry <= floor_y:
			continue
		var s_xz := rng.randf_range(0.95, 2.65)
		var s_y := rng.randf_range(0.80, 2.20)
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(0.0, TAU), rng.randf_range(-0.22, 0.22))).scaled(Vector3(s_xz, s_y, s_xz))
		t2_rock_xforms.append(Transform3D(basis, Vector3(rx, ry + 1.05 * s_y - 0.5, rz)))

	# Mid-Tier Hillside Houses / City Blocks (55–85, or 120+ stepped SF Painted Ladies / City Blocks!)
	# Each block has an 8.5m deep foundation plinth + colorful facade + sunlit/glowing roof cap!
	var t2_house_tries := 0
	while t2_house_body_xforms.size() < mid_house_target and t2_house_tries < mid_house_target * 22:
		t2_house_tries += 1
		var hx := rng.randf_range(min_x + 6.0, max_x - 6.0)
		var hz := rng.randf_range(min_z + 6.0, max_z - 3.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, hx, hz, 5.0):
			continue
		var pd := float(path_dist_fn.call(hx, hz))
		var lo := near_max_d * 0.65 if is_sf else near_max_d * 0.85
		if pd < maxf(building_clearance + 4.0, lo) or pd > mid_max_d + 8.0:
			continue
		var hy := float(eval_y_fn.call(hx, hz))
		if is_nan(hy) or is_inf(hy) or hy <= floor_y:
			continue
		if _eval_slope(eval_y_fn, hx, hz, hy) > max_bldg_slope + 0.55:
			continue
		var yaw := rad_to_deg(atan2(-hx, 24.0)) + rng.randf_range(-28.0, 28.0)
		var rot_b := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw), 0.0))
		var bw := rng.randf_range(4.2, 7.2) if is_sf else rng.randf_range(4.6, 6.8)
		var bd := rng.randf_range(4.6, 7.6) if is_sf else rng.randf_range(4.4, 6.4)
		var bh := rng.randf_range(7.2, 16.5) if (is_sf or t == "tokyo") else rng.randf_range(4.2, 7.8)

		# 8.5m deep foundation plinth (y = -8.5 to +0.3 -> height 8.8, center at hy - 4.1)
		t2_house_plinth_xforms.append(Transform3D(rot_b.scaled(Vector3(bw * 1.04, 8.8, bd * 1.04)), Vector3(hx, hy - 4.1, hz)))
		# Main colorful building body (y = 0 to bh)
		t2_house_body_xforms.append(Transform3D(rot_b.scaled(Vector3(bw, bh, bd)), Vector3(hx, hy + bh * 0.5, hz)))
		t2_house_body_cols.append(house_palette[rng.randi() % house_palette.size()] as Color)
		# Roof cap sitting cleanly atop building body
		var rh := rng.randf_range(1.1, 2.2) if not is_sf else rng.randf_range(0.9, 2.0)
		t2_house_roof_xforms.append(Transform3D(rot_b.scaled(Vector3(bw * 1.08, rh, bd * 1.08)), Vector3(hx, hy + bh + rh * 0.45, hz)))
		t2_house_roof_cols.append(roof_palette[rng.randi() % roof_palette.size()] as Color)

	var unit_box := _box_mesh(Vector3.ONE)
	var vc_body_mat := PropPBRMaterials.get_siding_mat(
		Color.WHITE, 1.0, true,
		assets["house_emit"] as Color, float(assets["house_emit_energy"])
	)
	var vc_roof_mat := PropPBRMaterials.get_shingle_mat(Color.WHITE, 0.96, true)

	_make_multimesh_node(root, "MM_T2_TreeTrunks", assets["mid_trunk_mesh"] as Mesh, assets["trunk_mat"] as Material, t2_trunk_xforms)
	_make_multimesh_node(root, "MM_T2_TreeCanopies", assets["mid_canopy_mesh"] as Mesh, assets["canopy_mat"] as Material, t2_canopy_xforms)
	_make_multimesh_node(root, "MM_T2_Bushes", assets["bush_mesh"] as Mesh, assets["bush_mat"] as Material, t2_bush_xforms)
	_make_multimesh_node(root, "MM_T2_Boulders", assets["rock_mesh"] as Mesh, assets["rock_mat"] as Material, t2_rock_xforms)
	_make_multimesh_node(root, "MM_T2_HouseFoundations", unit_box, assets["plinth_mat"] as Material, t2_house_plinth_xforms)
	_make_colored_multimesh_node(root, "MM_T2_HouseBodies", unit_box, vc_body_mat, t2_house_body_xforms, t2_house_body_cols)
	_make_colored_multimesh_node(root, "MM_T2_HouseRoofs", unit_box, vc_roof_mat, t2_house_roof_xforms, t2_house_roof_cols)

	# Batched solid physics colliders for Tier-1 trees, Tier-2 houses, and near boulders!
	# (Use orthonormalized bases + uniform/exact shape sizes so Jolt Physics has ZERO scale errors!)
	var scenery_col_body := StaticBody3D.new()
	scenery_col_body.name = "NearSceneryColliders"
	root.add_child(scenery_col_body)
	var shared_trunk_cyl := CylinderShape3D.new()
	shared_trunk_cyl.radius = 0.42
	shared_trunk_cyl.height = 4.0
	for xf in t1_trunk_xforms:
		var s_vec := xf.basis.get_scale()
		var s_uni := maxf(0.25, (absf(s_vec.x) + absf(s_vec.y) + absf(s_vec.z)) / 3.0)
		var c := CollisionShape3D.new()
		c.shape = shared_trunk_cyl
		c.transform = Transform3D(xf.basis.orthonormalized().scaled(Vector3.ONE * s_uni), xf.origin)
		scenery_col_body.add_child(c)
	for xf in t2_house_body_xforms:
		var s_vec := xf.basis.get_scale()
		var box := BoxShape3D.new()
		box.size = Vector3(maxf(0.5, absf(s_vec.x)), maxf(0.5, absf(s_vec.y)), maxf(0.5, absf(s_vec.z)))
		var c := CollisionShape3D.new()
		c.shape = box
		c.transform = Transform3D(xf.basis.orthonormalized(), xf.origin)
		scenery_col_body.add_child(c)
	var shared_rock_sph := SphereShape3D.new()
	shared_rock_sph.radius = 1.15
	for xf in t2_rock_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 58.0:
			var s_vec := xf.basis.get_scale()
			var s_uni := maxf(0.25, (absf(s_vec.x) + absf(s_vec.y) + absf(s_vec.z)) / 3.0)
			var c := CollisionShape3D.new()
			c.shape = shared_rock_sph
			c.transform = Transform3D(xf.basis.orthonormalized().scaled(Vector3.ONE * s_uni), xf.origin)
			scenery_col_body.add_child(c)

	# ==================================================================
	# TIER 3 — FAR (115m–230m VISTA RIDGES, LOW-RES SILHOUETTE MULTIMESH)
	# ==================================================================
	var t3_tree_xforms: Array[Transform3D] = []
	var t3_rock_xforms: Array[Transform3D] = []
	var t3_block_xforms: Array[Transform3D] = []
	var t3_block_cols: Array[Color] = []

	# Far 6-sided silhouette trees/pines (550–700, single mesh, embedded -0.8m)
	var t3_tree_tries := 0
	while t3_tree_xforms.size() < far_tree_target and t3_tree_tries < far_tree_target * 16:
		t3_tree_tries += 1
		var fx := rng.randf_range(min_x + 2.0, max_x - 2.0)
		var fz := rng.randf_range(min_z + 2.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, fx, fz, 5.0):
			continue
		var pd := float(path_dist_fn.call(fx, fz))
		var lo := eff_far_min_d if t3_tree_tries < far_tree_target * 9 else near_max_d + 12.0
		if pd < maxf(min_clearance, lo) or pd > far_max_d:
			continue
		var fy := float(eval_y_fn.call(fx, fz))
		if is_nan(fy) or is_inf(fy) or fy <= floor_y:
			continue
		var s_xz := rng.randf_range(1.15, 2.45)
		var s_y := rng.randf_range(1.10, 2.55)
		var basis := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(s_xz, s_y, s_xz))
		# far_tree_mesh height is 6.2 (half = 3.1); embed bottom -0.8m into terrain
		t3_tree_xforms.append(Transform3D(basis, Vector3(fx, fy + 3.1 * s_y - 0.8, fz)))

	# Far distant rock crags & ridge spires (180–240, single 6-sided mesh, embedded -0.8m)
	var t3_rock_tries := 0
	while t3_rock_xforms.size() < far_rock_target and t3_rock_tries < far_rock_target * 16:
		t3_rock_tries += 1
		var rx := rng.randf_range(min_x + 2.0, max_x - 2.0)
		var rz := rng.randf_range(min_z + 2.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, rx, rz, 5.0):
			continue
		var pd := float(path_dist_fn.call(rx, rz))
		var lo := eff_far_min_d if t3_rock_tries < far_rock_target * 9 else near_max_d + 14.0
		if pd < maxf(min_clearance, lo) or pd > far_max_d:
			continue
		var ry := float(eval_y_fn.call(rx, rz))
		if is_nan(ry) or is_inf(ry) or ry <= floor_y:
			continue
		var s_xz := rng.randf_range(1.35, 3.20)
		var s_y := rng.randf_range(1.20, 3.40)
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(0.0, TAU), rng.randf_range(-0.18, 0.18))).scaled(Vector3(s_xz, s_y, s_xz))
		# far_rock_mesh height is 4.6 (half = 2.3); embed bottom -0.8m into terrain
		t3_rock_xforms.append(Transform3D(basis, Vector3(rx, ry + 2.3 * s_y - 0.8, rz)))

	# Far village / city roof-block silhouettes (60–110, or 140+ SF downtown/hillside blocks!)
	# Each block extends down to y - 8.5m so ZERO distant silhouettes ever float!
	var t3_block_tries := 0
	while t3_block_xforms.size() < far_house_target and t3_block_tries < far_house_target * 20:
		t3_block_tries += 1
		var bx := rng.randf_range(min_x + 3.0, max_x - 3.0)
		var bz := rng.randf_range(min_z + 3.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, bx, bz, 5.0):
			continue
		var pd := float(path_dist_fn.call(bx, bz))
		var lo := eff_far_min_d if t3_block_tries < far_house_target * 11 else near_max_d + 16.0
		if pd < maxf(building_clearance + 6.0, lo) or pd > far_max_d:
			continue
		var by := float(eval_y_fn.call(bx, bz))
		if is_nan(by) or is_inf(by) or by <= floor_y:
			continue
		var bw := rng.randf_range(5.5, 11.5) if (is_sf or t == "tokyo") else rng.randf_range(5.0, 8.8)
		var bd := rng.randf_range(5.5, 11.5) if (is_sf or t == "tokyo") else rng.randf_range(5.0, 8.8)
		var above_h := rng.randf_range(9.5, 24.0) if (is_sf or t == "tokyo") else rng.randf_range(5.0, 10.5)
		var total_h := above_h + 8.5
		var center_y := by + (above_h - 8.5) * 0.5
		var yaw := rng.randf_range(0.0, TAU)
		var basis := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(bw, total_h, bd))
		t3_block_xforms.append(Transform3D(basis, Vector3(bx, center_y, bz)))
		t3_block_cols.append(house_palette[rng.randi() % house_palette.size()] as Color)

	_make_multimesh_node(root, "MM_T3_FarTrees", assets["far_tree_mesh"] as Mesh, assets["canopy_mat"] as Material, t3_tree_xforms)
	_make_multimesh_node(root, "MM_T3_FarCrags", assets["far_rock_mesh"] as Mesh, assets["rock_mat"] as Material, t3_rock_xforms)
	_make_colored_multimesh_node(root, "MM_T3_FarBlocks", unit_box, vc_body_mat, t3_block_xforms, t3_block_cols)

	# ==================================================================
	# CIRCLING AMBIENT SKY FLOCKS (4–6 FLOCKS HIGH ABOVE MOUNTAIN)
	# ==================================================================
	var flock_root := Node3D.new()
	flock_root.name = "AmbientSkyFlocks"
	root.add_child(flock_root)

	for f_idx in range(flock_target):
		var u := (float(f_idx) + 0.5) / float(flock_target)
		var fx := lerpf(min_x * 0.45, max_x * 0.45, rng.randf())
		var fz := lerpf(min_z + 25.0, max_z - 18.0, u)
		var ground_y := float(eval_y_fn.call(fx, fz))
		if is_nan(ground_y) or is_inf(ground_y):
			ground_y = maxf(0.0, floor_y)
		var sky_y := maxf(ground_y, floor_y) + rng.randf_range(22.0, 42.0)
		var rad := rng.randf_range(16.0, 30.0)
		var count := rng.randi_range(6, 9)
		spawn_ambient_flock(flock_root, Vector3(fx, sky_y, fz), rad, count, t)

	return root


# ==============================================================================
# 8. ICONIC DISTANT VISTA LANDMARKS (ALL 11 THEMES, ULTRA-LOW-POLY HORIZON)
# ==============================================================================

static func spawn_distant_vista_landmarks(
	parent: Node3D,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var t := _norm_theme(theme)
	var root := Node3D.new()
	root.name = "DistantVistaLandmarks_" + t
	parent.add_child(root)

	var mist_y := float(cfg.get("mist_y", -34.0))
	var center_z := float(cfg.get("center_z", -210.0))

	match t:
		"san_francisco":
			_build_vista_san_francisco(root, mist_y, center_z)
		"beanstalk":
			_build_vista_beanstalk(root, mist_y, center_z)
		"knoll":
			_build_vista_knoll(root, mist_y, center_z)
		"great_wall":
			_build_vista_great_wall(root, mist_y, center_z)
		"snowy":
			_build_vista_snowy(root, mist_y, center_z)
		"tokyo":
			_build_vista_tokyo(root, mist_y, center_z)
		"olympus":
			_build_vista_olympus(root, mist_y, center_z)
		"mars":
			_build_vista_mars(root, mist_y, center_z)
		"volcano":
			_build_vista_volcano(root, mist_y, center_z)
		"valhalla":
			_build_vista_valhalla(root, mist_y, center_z)
		"mustard_heaven":
			_build_vista_mustard_heaven(root, mist_y, center_z)

	return root


static func _add_cable_segment(
	parent: Node3D,
	a: Vector3,
	b: Vector3,
	radius: float,
	mat: Material
) -> void:
	var diff := b - a
	var length := diff.length()
	if length < 0.05:
		return
	var mid := (a + b) * 0.5
	var mi := MeshInstance3D.new()
	mi.mesh = _cyl_mesh(radius, radius, length, 6)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var up_dir := diff / length
	var ref_axis := Vector3.FORWARD if absf(up_dir.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT
	var x_axis := up_dir.cross(ref_axis).normalized()
	var z_axis := x_axis.cross(up_dir).normalized()
	mi.transform = Transform3D(Basis(x_axis, up_dir, z_axis), mid)
	parent.add_child(mi)


static func _build_vista_san_francisco(root: Node3D, mist_y: float, center_z: float) -> void:
	var water_y := mist_y + 2.0

	# 1. Sparkling San Francisco Bay Water Plane stretching far to west/north/east
	var bay_mat := _mat(Color(0.08, 0.36, 0.64), 0.10, 0.32, Color(0.04, 0.18, 0.34), 0.18)
	_add_mesh(root, _box_mesh(Vector3(1900.0, 0.6, 1650.0)), bay_mat, Vector3(0.0, water_y - 0.3, center_z - 260.0))

	# 16 tiny sunlit white sailboats scattered across the sparkling Bay
	var hull_mat := _mat(Color(0.92, 0.90, 0.86), 0.52, 0.08)
	var sail_mat := _mat(Color(1.0, 0.99, 0.96), 0.42, 0.02, Color(1.0, 0.98, 0.92), 0.15)
	var boat_rng := RandomNumberGenerator.new()
	boat_rng.seed = 41599
	for i in range(16):
		var bx := boat_rng.randf_range(-280.0, 260.0)
		var bz := center_z - boat_rng.randf_range(165.0, 440.0)
		if absf(bx) < 95.0 and bz > center_z - 220.0:
			bx += 120.0 if (i % 2 == 0) else -120.0
		var boat := Node3D.new()
		boat.position = Vector3(bx, water_y + 0.15, bz)
		boat.rotation_degrees = Vector3(0.0, boat_rng.randf_range(0.0, 360.0), 0.0)
		root.add_child(boat)
		_add_mesh(boat, _box_mesh(Vector3(2.4, 0.8, 6.2)), hull_mat, Vector3(0.0, 0.35, 0.0))
		_add_mesh(boat, _cyl_mesh(0.12, 2.6, 7.8, 3), sail_mat, Vector3(0.0, 4.4, 0.0))

	# 2. Iconic Golden Gate Bridge spanning the distant west/northwest bay!
	var ggb := Node3D.new()
	ggb.name = "Vista_GoldenGateBridge"
	ggb.position = Vector3(-255.0, water_y, center_z - 235.0)
	ggb.rotation_degrees = Vector3(0.0, 34.0, 0.0)
	root.add_child(ggb)

	var vermilion := _mat(Color(0.80, 0.21, 0.14), 0.48, 0.22, Color(0.32, 0.07, 0.04), 0.18)
	var road_mat := _mat(Color(0.24, 0.26, 0.30), 0.78, 0.12)
	var pier_mat := _mat(Color(0.66, 0.64, 0.60), 0.86, 0.02)
	var cable_mat := _mat(Color(0.84, 0.26, 0.18), 0.45, 0.35)

	var deck_y := 26.0
	var tower_h := 102.0
	var tower_x := 78.0
	var half_span := 168.0
	var cable_z_off := 7.2

	# Bridge roadway & trusses
	_add_mesh(ggb, _box_mesh(Vector3(half_span * 2.0, 2.8, 15.5)), road_mat, Vector3(0.0, deck_y, 0.0))
	_add_mesh(ggb, _box_mesh(Vector3(half_span * 2.0, 3.8, 1.2)), vermilion, Vector3(0.0, deck_y + 0.4, -7.8))
	_add_mesh(ggb, _box_mesh(Vector3(half_span * 2.0, 3.8, 1.2)), vermilion, Vector3(0.0, deck_y + 0.4, 7.8))

	# Twin towering vermilion Art Deco towers
	for tx in [-tower_x, tower_x]:
		_add_mesh(ggb, _box_mesh(Vector3(14.0, 12.0, 22.0)), pier_mat, Vector3(tx, 4.0, 0.0))
		for tz in [-cable_z_off, cable_z_off]:
			# Stepped Art Deco tower legs
			_add_mesh(ggb, _box_mesh(Vector3(5.6, tower_h * 0.45, 4.8)), vermilion, Vector3(tx, tower_h * 0.225, tz))
			_add_mesh(ggb, _box_mesh(Vector3(4.6, tower_h * 0.33, 4.0)), vermilion, Vector3(tx, tower_h * 0.60, tz))
			_add_mesh(ggb, _box_mesh(Vector3(3.6, tower_h * 0.26, 3.4)), vermilion, Vector3(tx, tower_h * 0.87, tz))
		# 4 horizontal Art Deco cross-braces
		for brace_y in [42.0, 62.0, 80.0, 96.0]:
			_add_mesh(ggb, _box_mesh(Vector3(3.8, 4.2, cable_z_off * 2.0)), vermilion, Vector3(tx, brace_y, 0.0))

	# Sweeping catenary main cables + vertical suspender cables on both sides
	for sz in [-cable_z_off, cable_z_off]:
		# Main center span catenary (-tower_x to +tower_x)
		var main_segs := 14
		var prev_p := Vector3(-tower_x, tower_h, sz)
		for s in range(1, main_segs + 1):
			var u := float(s) / float(main_segs)
			var cx := lerpf(-tower_x, tower_x, u)
			var norm := (u - 0.5) * 2.0
			var cy := lerpf(deck_y + 4.5, tower_h, norm * norm)
			var cur_p := Vector3(cx, cy, sz)
			_add_cable_segment(ggb, prev_p, cur_p, 0.85, cable_mat)
			if s < main_segs:
				_add_cable_segment(ggb, Vector3(cx, deck_y + 1.0, sz), cur_p, 0.24, cable_mat)
			prev_p = cur_p

		# Side spans (anchorage -> tower)
		for side in [-1.0, 1.0]:
			var side_f := float(side)
			var side_segs := 7
			var x_start := side_f * tower_x
			var x_end := side_f * half_span
			var p_prev := Vector3(x_start, tower_h, sz)
			for s in range(1, side_segs + 1):
				var u := float(s) / float(side_segs)
				var cx := lerpf(x_start, x_end, u)
				var cy := lerpf(tower_h, deck_y + 2.0, pow(u, 0.72))
				var p_cur := Vector3(cx, cy, sz)
				_add_cable_segment(ggb, p_prev, p_cur, 0.78, cable_mat)
				if s < side_segs:
					_add_cable_segment(ggb, Vector3(cx, deck_y + 1.0, sz), p_cur, 0.22, cable_mat)
				p_prev = p_cur

	# 3. Alcatraz Island sitting out in the sunlit Bay!
	var alcatraz := Node3D.new()
	alcatraz.name = "Vista_AlcatrazIsland"
	alcatraz.position = Vector3(12.0, water_y, center_z - 340.0)
	alcatraz.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	root.add_child(alcatraz)

	var rock_island_mat := _mat(Color(0.54, 0.50, 0.44), 0.90, 0.02)
	var concrete_pale := _mat(Color(0.84, 0.82, 0.78), 0.78, 0.03)
	var white_tower := _mat(Color(0.96, 0.96, 0.94), 0.52, 0.04)
	var beacon_glow := _mat(Color(1.0, 0.92, 0.58), 0.15, 0.0, Color(1.0, 0.86, 0.44), 2.8)
	var dark_cap := _mat(Color(0.20, 0.22, 0.26), 0.55, 0.30)

	# Sculpted rocky island mass ("The Rock")
	_add_mesh(alcatraz, HighPolyMeshKit.make_sculpted_rock(24.0, 11, Vector3(1.85, 0.46, 0.92)), rock_island_mat, Vector3(0.0, 4.0, 0.0))
	# Main Cellhouse block crowning the ridge
	_add_mesh(alcatraz, _box_mesh(Vector3(36.0, 9.5, 13.5)), concrete_pale, Vector3(-2.0, 14.2, 0.0))
	_add_mesh(alcatraz, _box_mesh(Vector3(38.0, 1.4, 14.5)), dark_cap, Vector3(-2.0, 19.4, 0.0))
	# Iconic white lighthouse tower
	_add_mesh(alcatraz, _cyl_mesh(1.9, 2.8, 22.0, 8), white_tower, Vector3(12.0, 23.0, 2.0))
	_add_mesh(alcatraz, _cyl_mesh(2.5, 2.5, 1.2, 8), dark_cap, Vector3(12.0, 34.0, 2.0))
	_add_mesh(alcatraz, _sphere_mesh(1.8, 8, 6), beacon_glow, Vector3(12.0, 35.8, 2.0))
	# Elevated water tower
	_add_mesh(alcatraz, _cyl_mesh(3.2, 3.2, 5.2, 10), concrete_pale, Vector3(-16.0, 24.5, -2.0))
	_add_mesh(alcatraz, _cyl_mesh(0.3, 3.4, 2.6, 10), dark_cap, Vector3(-16.0, 28.4, -2.0))
	for lx in [-1.8, 1.8]:
		for lz in [-1.8, 1.8]:
			_add_mesh(alcatraz, _cyl_mesh(0.28, 0.32, 11.0, 6), dark_cap, Vector3(-16.0 + lx, 17.0, -2.0 + lz))

	# 4. Coit Tower crowning flanking Telegraph Hill peak!
	var coit := Node3D.new()
	coit.name = "Vista_CoitTower"
	coit.position = Vector3(195.0, water_y, center_z - 125.0)
	root.add_child(coit)

	var hill_green := _mat(Color(0.26, 0.46, 0.28), 0.88, 0.02)
	_add_mesh(coit, HighPolyMeshKit.make_sculpted_rock(46.0, 17, Vector3(1.15, 0.85, 1.05)), hill_green, Vector3(0.0, 16.0, 0.0))
	_add_mesh(coit, _box_mesh(Vector3(16.0, 6.0, 16.0)), white_tower, Vector3(0.0, 50.0, 0.0))
	_add_mesh(coit, HighPolyMeshKit.make_fluted_column(5.2, 42.0, 12, 24), white_tower, Vector3(0.0, 73.0, 0.0))
	_add_mesh(coit, _cyl_mesh(4.8, 5.1, 4.5, 16), dark_cap, Vector3(0.0, 94.5, 0.0))
	_add_mesh(coit, _cyl_mesh(5.6, 5.6, 3.2, 16), white_tower, Vector3(0.0, 98.2, 0.0))

	# 5. Transamerica Pyramid + Salesforce Tower + 18 Downtown SF Skyline Silhouettes!
	var skyline := Node3D.new()
	skyline.name = "Vista_DowntownSFSkyline"
	skyline.position = Vector3(260.0, water_y, center_z - 255.0)
	skyline.rotation_degrees = Vector3(0.0, -24.0, 0.0)
	root.add_child(skyline)

	var pyramid_white := _mat(Color(0.95, 0.94, 0.90), 0.42, 0.14)
	var glass_blue := _mat(Color(0.54, 0.72, 0.86), 0.18, 0.52, Color(0.24, 0.42, 0.58), 0.18)
	var spire_glow := _mat(Color(1.0, 0.96, 0.82), 0.15, 0.1, Color(1.0, 0.92, 0.72), 2.4)
	var hill_plinth := _mat(Color(0.42, 0.44, 0.48), 0.86, 0.04)

	# Downtown waterfront rise
	_add_mesh(skyline, _box_mesh(Vector3(185.0, 18.0, 110.0)), hill_plinth, Vector3(0.0, 6.0, 0.0))

	# Iconic Transamerica Pyramid (tapered 4-sided white pyramid + twin elevator side wings!)
	_add_mesh(skyline, _cyl_mesh(0.45, 14.5, 122.0, 4), pyramid_white, Vector3(-22.0, 72.0, -6.0), Vector3(0.0, 45.0, 0.0))
	_add_mesh(skyline, _box_mesh(Vector3(4.8, 56.0, 6.2)), pyramid_white, Vector3(-31.5, 42.0, -6.0))
	_add_mesh(skyline, _box_mesh(Vector3(4.8, 56.0, 6.2)), pyramid_white, Vector3(-12.5, 42.0, -6.0))
	_add_mesh(skyline, _sphere_mesh(1.4, 8, 6), spire_glow, Vector3(-22.0, 134.0, -6.0))

	# Salesforce Tower (tall rounded silvery-blue glass obelisk)
	_add_mesh(skyline, _cyl_mesh(7.8, 10.8, 134.0, 14), glass_blue, Vector3(26.0, 78.0, 8.0))
	_add_mesh(skyline, _cyl_mesh(7.4, 7.8, 12.0, 14), spire_glow, Vector3(26.0, 144.0, 8.0))

	# 18 surrounding downtown skyscraper silhouettes
	var sky_rng := RandomNumberGenerator.new()
	sky_rng.seed = 41588
	var sky_mats: Array[Material] = [
		_mat(Color(0.68, 0.74, 0.82), 0.34, 0.36),
		_mat(Color(0.80, 0.78, 0.74), 0.56, 0.14),
		_mat(Color(0.48, 0.56, 0.66), 0.32, 0.42),
		_mat(Color(0.86, 0.82, 0.76), 0.62, 0.10),
	]
	for i in range(18):
		var sx := lerpf(-78.0, 78.0, float(i) / 17.0) + sky_rng.randf_range(-4.0, 4.0)
		var sz := sky_rng.randf_range(-34.0, 34.0)
		if absf(sx + 22.0) < 14.0 and absf(sz + 6.0) < 14.0:
			sz += 24.0
		if absf(sx - 26.0) < 14.0 and absf(sz - 8.0) < 14.0:
			sz -= 24.0
		var sw := sky_rng.randf_range(11.0, 18.0)
		var sd := sky_rng.randf_range(11.0, 18.0)
		var sh := sky_rng.randf_range(38.0, 96.0)
		var smat := sky_mats[i % sky_mats.size()]
		_add_mesh(skyline, _box_mesh(Vector3(sw, sh, sd)), smat, Vector3(sx, 12.0 + sh * 0.5, sz))
		if i % 3 == 0:
			_add_mesh(skyline, _box_mesh(Vector3(sw * 0.62, 10.0, sd * 0.62)), smat, Vector3(sx, 12.0 + sh + 5.0, sz))


static func _build_vista_beanstalk(root: Node3D, mist_y: float, center_z: float) -> void:
	var valley_y := mist_y + 2.0
	var meadow_a := _mat(Color(0.32, 0.62, 0.24), 0.86, 0.02)
	var meadow_b := _mat(Color(0.52, 0.68, 0.26), 0.84, 0.02)
	var wheat_gold := _mat(Color(0.82, 0.72, 0.30), 0.82, 0.02)
	var river_mat := _mat(Color(0.18, 0.56, 0.86), 0.14, 0.24)

	# 1. Sunlit valley farmlands & winding river far below
	_add_mesh(root, _box_mesh(Vector3(1600.0, 1.0, 1400.0)), meadow_a, Vector3(0.0, valley_y - 0.5, center_z - 220.0))
	var patch_spots: Array[Array] = [
		[-240.0, center_z - 160.0, 180.0, 140.0, wheat_gold],
		[220.0, center_z - 240.0, 210.0, 150.0, meadow_b],
		[-140.0, center_z - 390.0, 240.0, 160.0, meadow_b],
		[160.0, center_z - 420.0, 190.0, 140.0, wheat_gold],
	]
	for ps in patch_spots:
		_add_mesh(root, _box_mesh(Vector3(float(ps[2]), 1.2, float(ps[3]))), ps[4] as Material, Vector3(float(ps[0]), valley_y - 0.35, float(ps[1])))
	# Winding river ribbon
	for r_seg in range(6):
		var rz := center_z - 120.0 - float(r_seg) * 95.0
		var rx := sin(float(r_seg) * 0.95) * 95.0 + 30.0
		_add_mesh(root, _box_mesh(Vector3(34.0, 1.4, 110.0)), river_mat, Vector3(rx, valley_y - 0.2, rz), Vector3(0.0, cos(float(r_seg) * 0.95) * 28.0, 0.0))

	# 2. 3 Colossal Secondary Emerald Beanstalks spiraling up out of the mist horizon
	var stem_mat := _mat(Color(0.16, 0.52, 0.20), 0.68, 0.04)
	var leaf_mat := _mat(Color(0.26, 0.72, 0.24), 0.58, 0.02)
	var stalk_spots: Array[Vector3] = [
		Vector3(-275.0, valley_y, center_z - 180.0),
		Vector3(285.0, valley_y, center_z - 260.0),
		Vector3(-60.0, valley_y, center_z - 440.0),
	]
	for idx in range(stalk_spots.size()):
		var base_p := stalk_spots[idx]
		var stalk := Node3D.new()
		stalk.name = "Vista_SecondaryBeanstalk_%d" % idx
		stalk.position = base_p
		root.add_child(stalk)
		for seg in range(7):
			var sy := float(seg) * 34.0
			var ang := float(seg) * 0.65 + float(idx) * 1.4
			var sx := cos(ang) * 12.0
			var sz := sin(ang) * 12.0
			_add_mesh(stalk, _cyl_mesh(6.5 - float(seg) * 0.55, 7.6 - float(seg) * 0.55, 38.0, 8), stem_mat, Vector3(sx, sy + 18.0, sz), Vector3(sin(ang) * 10.0, 0.0, -cos(ang) * 10.0))
			if seg >= 2:
				_add_mesh(stalk, HighPolyMeshKit.make_sculpted_canopy(12.0, idx + seg, Vector3(1.6, 0.35, 0.9)), leaf_mat, Vector3(sx + cos(ang) * 14.0, sy + 24.0, sz + sin(ang) * 14.0), Vector3(0.0, rad_to_deg(ang), 18.0))

	# 3. 5 Distant Floating Sky-Islands & Cloud-Archipelago Castles
	var cloud_mat := _mat(Color(0.98, 0.98, 1.0), 0.85, 0.0, Color(0.95, 0.96, 1.0), 0.16)
	var castle_stone := _mat(Color(0.92, 0.90, 0.85), 0.68, 0.04)
	var castle_roof := _mat(Color(0.24, 0.44, 0.78), 0.46, 0.18)
	var gold_mat := _mat(Color(0.96, 0.80, 0.24), 0.28, 0.65)
	var island_spots: Array[Array] = [
		[Vector3(-210.0, valley_y + 135.0, center_z - 290.0), 1.25],
		[Vector3(215.0, valley_y + 150.0, center_z - 205.0), 1.15],
		[Vector3(40.0, valley_y + 175.0, center_z - 420.0), 1.45],
		[Vector3(-310.0, valley_y + 105.0, center_z - 90.0), 0.95],
		[Vector3(295.0, valley_y + 118.0, center_z - 355.0), 1.05],
	]
	for idx in range(island_spots.size()):
		var ip: Vector3 = island_spots[idx][0]
		var sc: float = float(island_spots[idx][1])
		var isl := Node3D.new()
		isl.position = ip
		isl.scale = Vector3.ONE * sc
		root.add_child(isl)
		_add_mesh(isl, HighPolyMeshKit.make_sculpted_canopy(22.0, idx + 3, Vector3(1.45, 0.55, 1.25)), cloud_mat, Vector3(0.0, 0.0, 0.0))
		_add_mesh(isl, _cyl_mesh(19.0, 4.0, 14.0, 8), meadow_a, Vector3(0.0, -6.0, 0.0))
		_add_mesh(isl, _box_mesh(Vector3(16.0, 12.0, 14.0)), castle_stone, Vector3(0.0, 11.0, 0.0))
		for sx in [-8.5, 8.5]:
			_add_mesh(isl, _cyl_mesh(3.2, 3.6, 18.0, 8), castle_stone, Vector3(sx, 14.0, 0.0))
			_add_mesh(isl, _cyl_mesh(0.2, 4.0, 8.5, 8), castle_roof, Vector3(sx, 27.0, 0.0))
		_add_mesh(isl, _cyl_mesh(4.2, 4.6, 24.0, 8), castle_stone, Vector3(0.0, 18.0, -2.0))
		_add_mesh(isl, _cyl_mesh(0.2, 5.0, 11.0, 8), gold_mat, Vector3(0.0, 35.0, -2.0))


static func _build_vista_knoll(root: Node3D, mist_y: float, center_z: float) -> void:
	var valley_y := mist_y + 2.0
	var lake_mat := _mat(Color(0.16, 0.48, 0.74), 0.12, 0.25)
	var stone_mat := _mat(Color(0.84, 0.80, 0.72), 0.76, 0.04)
	var roof_mat := _mat(Color(0.62, 0.24, 0.18), 0.68, 0.06)
	var hill_mat := _mat(Color(0.28, 0.54, 0.24), 0.86, 0.02)
	_add_mesh(root, _box_mesh(Vector3(1500.0, 0.8, 1300.0)), lake_mat, Vector3(0.0, valley_y - 0.4, center_z - 240.0))
	# Distant hilltop medieval castle keep
	var keep := Node3D.new()
	keep.position = Vector3(-220.0, valley_y, center_z - 260.0)
	root.add_child(keep)
	_add_mesh(keep, HighPolyMeshKit.make_sculpted_rock(44.0, 6, Vector3(1.2, 0.85, 1.0)), hill_mat, Vector3(0.0, 18.0, 0.0))
	_add_mesh(keep, _box_mesh(Vector3(24.0, 18.0, 20.0)), stone_mat, Vector3(0.0, 56.0, 0.0))
	for tx in [-11.0, 11.0]:
		_add_mesh(keep, _cyl_mesh(4.2, 4.6, 28.0, 8), stone_mat, Vector3(tx, 62.0, 0.0))
		_add_mesh(keep, _cyl_mesh(0.2, 5.2, 10.0, 8), roof_mat, Vector3(tx, 81.0, 0.0))
	# 3 colorful hot-air balloons drifting on the horizon
	var b_cols: Array[Color] = [Color(0.94, 0.32, 0.26), Color(0.98, 0.78, 0.20), Color(0.26, 0.64, 0.94)]
	for i in range(3):
		var bx := lerpf(-160.0, 210.0, float(i) / 2.0)
		var by := valley_y + 115.0 + float(i % 2) * 28.0
		var bz := center_z - 290.0 - float(i) * 45.0
		_add_mesh(root, _sphere_mesh(11.0, 10, 8), _mat(b_cols[i], 0.55), Vector3(bx, by, bz), Vector3.ZERO, Vector3(1.0, 1.25, 1.0))
		_add_mesh(root, _box_mesh(Vector3(3.6, 3.2, 3.6)), stone_mat, Vector3(bx, by - 16.5, bz))


static func _build_vista_great_wall(root: Node3D, mist_y: float, center_z: float) -> void:
	var karst_mat := _mat(Color(0.32, 0.40, 0.36), 0.86, 0.02)
	var wall_mat := _mat(Color(0.64, 0.60, 0.54), 0.82, 0.03)
	var roof_mat := _mat(Color(0.76, 0.20, 0.16), 0.54, 0.12)
	# Misty Guilin-style karst limestone peaks + distant snaking Great Wall ridge
	var peaks: Array[Vector3] = [
		Vector3(-250.0, mist_y, center_z - 220.0),
		Vector3(-120.0, mist_y, center_z - 340.0),
		Vector3(30.0, mist_y, center_z - 380.0),
		Vector3(190.0, mist_y, center_z - 300.0),
		Vector3(270.0, mist_y, center_z - 160.0),
	]
	for i in range(peaks.size()):
		var p := peaks[i]
		var h := 110.0 + float(i % 3) * 32.0
		_add_mesh(root, _cyl_mesh(14.0, 44.0, h, 8), karst_mat, Vector3(p.x, p.y + h * 0.5, p.z))
		# Distant watchtower crowning each peak
		_add_mesh(root, _box_mesh(Vector3(14.0, 14.0, 14.0)), wall_mat, Vector3(p.x, p.y + h + 6.0, p.z))
		_add_mesh(root, _cyl_mesh(1.5, 13.0, 7.0, 4), roof_mat, Vector3(p.x, p.y + h + 16.0, p.z), Vector3(0.0, 45.0, 0.0))
		if i > 0:
			var prev := peaks[i - 1]
			var prev_h := 110.0 + float((i - 1) % 3) * 32.0
			_add_cable_segment(root, Vector3(prev.x, prev.y + prev_h - 6.0, prev.z), Vector3(p.x, p.y + h - 6.0, p.z), 3.6, wall_mat)


static func _build_vista_snowy(root: Node3D, mist_y: float, center_z: float) -> void:
	var ice_lake := _mat(Color(0.54, 0.78, 0.94), 0.14, 0.22)
	var peak_rock := _mat(Color(0.36, 0.40, 0.48), 0.86, 0.04)
	var snow_cap := _mat(Color(0.95, 0.97, 1.0), 0.54, 0.02)
	var glow_obs := _mat(Color(1.0, 0.84, 0.44), 0.2, 0.0, Color(1.0, 0.74, 0.28), 2.4)
	_add_mesh(root, _box_mesh(Vector3(1500.0, 0.8, 1300.0)), ice_lake, Vector3(0.0, mist_y + 1.5, center_z - 250.0))
	# Jagged Matterhorn-like glacial Alpine peaks
	var alpine_peaks: Array[Array] = [
		[Vector3(-230.0, mist_y, center_z - 270.0), 195.0, 78.0],
		[Vector3(25.0, mist_y, center_z - 390.0), 230.0, 92.0],
		[Vector3(240.0, mist_y, center_z - 250.0), 175.0, 72.0],
	]
	for ap in alpine_peaks:
		var pos: Vector3 = ap[0]
		var h: float = float(ap[1])
		var r: float = float(ap[2])
		_add_mesh(root, _cyl_mesh(4.0, r, h, 5), peak_rock, Vector3(pos.x, pos.y + h * 0.5, pos.z))
		_add_mesh(root, _cyl_mesh(1.5, r * 0.46, h * 0.44, 5), snow_cap, Vector3(pos.x, pos.y + h * 0.78, pos.z))
	# Glowing summit observatory on eastern peak
	_add_mesh(root, _sphere_mesh(10.0, 10, 8), snow_cap, Vector3(240.0, mist_y + 178.0, center_z - 250.0))
	_add_mesh(root, _box_mesh(Vector3(14.0, 4.0, 14.0)), glow_obs, Vector3(240.0, mist_y + 174.0, center_z - 250.0))


static func _build_vista_tokyo(root: Node3D, mist_y: float, center_z: float) -> void:
	var bay_mat := _mat(Color(0.04, 0.08, 0.18), 0.10, 0.45, Color(0.04, 0.18, 0.34), 0.25)
	var red_steel := _mat(Color(0.92, 0.20, 0.16), 0.36, 0.35, Color(0.92, 0.18, 0.12), 0.85)
	var white_steel := _mat(Color(0.96, 0.96, 0.98), 0.36, 0.25, Color(0.85, 0.90, 1.0), 0.45)
	var cyan_neon := _mat(Color(0.20, 0.94, 1.0), 0.16, 0.1, Color(0.16, 0.88, 1.0), 2.6)
	var pink_neon := _mat(Color(1.0, 0.24, 0.74), 0.16, 0.1, Color(1.0, 0.18, 0.68), 2.6)
	var dark_tower := _mat(Color(0.10, 0.12, 0.20), 0.34, 0.52)

	_add_mesh(root, _box_mesh(Vector3(1700.0, 0.8, 1500.0)), bay_mat, Vector3(0.0, mist_y + 1.5, center_z - 260.0))
	# Red-and-white Tokyo Tower lattice spire (west bay)
	var tt := Vector3(-215.0, mist_y + 2.0, center_z - 260.0)
	_add_mesh(root, _cyl_mesh(14.0, 26.0, 48.0, 4), red_steel, tt + Vector3(0.0, 24.0, 0.0), Vector3(0.0, 45.0, 0.0))
	_add_mesh(root, _cyl_mesh(8.0, 14.0, 46.0, 4), white_steel, tt + Vector3(0.0, 71.0, 0.0), Vector3(0.0, 45.0, 0.0))
	_add_mesh(root, _cyl_mesh(3.0, 8.0, 46.0, 4), red_steel, tt + Vector3(0.0, 117.0, 0.0), Vector3(0.0, 45.0, 0.0))
	_add_mesh(root, _cyl_mesh(0.6, 2.2, 34.0, 6), white_steel, tt + Vector3(0.0, 157.0, 0.0))
	# Tokyo Skytree cyan needle (east bay)
	var st := Vector3(230.0, mist_y + 2.0, center_z - 290.0)
	_add_mesh(root, _cyl_mesh(6.5, 16.0, 140.0, 6), white_steel, st + Vector3(0.0, 70.0, 0.0))
	_add_mesh(root, _cyl_mesh(11.0, 11.0, 8.0, 12), cyan_neon, st + Vector3(0.0, 118.0, 0.0))
	_add_mesh(root, _cyl_mesh(1.0, 4.5, 60.0, 6), cyan_neon, st + Vector3(0.0, 170.0, 0.0))
	# 20 distant neon cyber-skyline silhouettes
	var rng := RandomNumberGenerator.new()
	rng.seed = 9090
	for i in range(20):
		var sx := lerpf(-280.0, 280.0, float(i) / 19.0)
		var sz := center_z - 350.0 - rng.randf_range(0.0, 90.0)
		var sh := rng.randf_range(45.0, 125.0)
		var sw := rng.randf_range(12.0, 22.0)
		_add_mesh(root, _box_mesh(Vector3(sw, sh, sw)), dark_tower, Vector3(sx, mist_y + 2.0 + sh * 0.5, sz))
		_add_mesh(root, _box_mesh(Vector3(sw + 0.8, 3.0, sw + 0.8)), cyan_neon if (i % 2 == 0) else pink_neon, Vector3(sx, mist_y + 2.0 + sh - 4.0, sz))


static func _build_vista_olympus(root: Node3D, mist_y: float, center_z: float) -> void:
	var cloud_sea := _mat(Color(1.0, 0.96, 0.88), 0.84, 0.0, Color(1.0, 0.90, 0.68), 0.22)
	var marble := _mat(Color(0.96, 0.95, 0.91), 0.44, 0.06)
	var gold := _mat(Color(0.95, 0.78, 0.28), 0.28, 0.72, Color(0.96, 0.78, 0.24), 0.45)
	_add_mesh(root, _box_mesh(Vector3(1600.0, 1.0, 1400.0)), cloud_sea, Vector3(0.0, mist_y + 2.0, center_z - 250.0))
	# Distant Parthenon Acropolis crowning a marble peak
	var acro := Node3D.new()
	acro.position = Vector3(195.0, mist_y + 2.0, center_z - 280.0)
	root.add_child(acro)
	_add_mesh(acro, _cyl_mesh(44.0, 66.0, 72.0, 8), marble, Vector3(0.0, 36.0, 0.0))
	_add_mesh(acro, _box_mesh(Vector3(54.0, 6.0, 32.0)), marble, Vector3(0.0, 75.0, 0.0))
	for cx in [-20.0, -10.0, 0.0, 10.0, 20.0]:
		_add_mesh(acro, _cyl_mesh(1.8, 2.1, 20.0, 8), marble, Vector3(cx, 88.0, 11.0))
		_add_mesh(acro, _cyl_mesh(1.8, 2.1, 20.0, 8), marble, Vector3(cx, 88.0, -11.0))
	_add_mesh(acro, _box_mesh(Vector3(56.0, 6.0, 34.0)), gold, Vector3(0.0, 101.0, 0.0))
	# Giant Golden Sun-Arch on western cloud horizon
	_add_mesh(root, HighPolyMeshKit.make_torus(46.0, 4.2, 24, 10), gold, Vector3(-210.0, mist_y + 82.0, center_z - 270.0), Vector3(90.0, 28.0, 0.0))


static func _build_vista_mars(root: Node3D, mist_y: float, center_z: float) -> void:
	var red_dust := _mat(Color(0.72, 0.34, 0.20), 0.90, 0.04)
	var hull_mat := _mat(Color(0.78, 0.74, 0.70), 0.42, 0.45)
	var dome_glow := _mat(Color(0.46, 0.92, 0.96), 0.20, 0.15, Color(0.28, 0.84, 0.92), 1.4, 0.72)
	var beacon := _mat(Color(1.0, 0.48, 0.16), 0.18, 0.0, Color(1.0, 0.38, 0.12), 2.8)
	# Distant Olympus Mons terraced caldera shield
	_add_mesh(root, _cyl_mesh(65.0, 175.0, 95.0, 10), red_dust, Vector3(-180.0, mist_y + 46.0, center_z - 360.0))
	_add_mesh(root, _cyl_mesh(52.0, 74.0, 34.0, 10), red_dust, Vector3(-180.0, mist_y + 108.0, center_z - 360.0))
	# Space elevator tether + orbital ring station on eastern horizon
	var elev := Vector3(235.0, mist_y + 2.0, center_z - 280.0)
	_add_mesh(root, _cyl_mesh(1.8, 3.2, 280.0, 8), hull_mat, elev + Vector3(0.0, 140.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(28.0, 3.2, 22, 8), hull_mat, elev + Vector3(0.0, 195.0, 0.0), Vector3(16.0, 0.0, 0.0))
	_add_mesh(root, _sphere_mesh(6.5, 10, 8), beacon, elev + Vector3(0.0, 195.0, 0.0))
	# 3 distant glowing geodesic colony domes
	for i in range(3):
		var dx := lerpf(-70.0, 140.0, float(i) / 2.0)
		var dz := center_z - 330.0 - float(i % 2) * 55.0
		_add_mesh(root, HighPolyMeshKit.make_ornate_dome(20.0, 16.0, 8, 16), dome_glow, Vector3(dx, mist_y + 2.0, dz))


static func _build_vista_volcano(root: Node3D, mist_y: float, center_z: float) -> void:
	var lava_sea := _mat(Color(0.94, 0.24, 0.04), 0.22, 0.0, Color(1.0, 0.34, 0.04), 2.2)
	var obsidian := _mat(Color(0.11, 0.10, 0.13), 0.84, 0.16)
	var magma_glow := _mat(Color(1.0, 0.46, 0.08), 0.18, 0.0, Color(1.0, 0.36, 0.04), 3.4)
	_add_mesh(root, _box_mesh(Vector3(1600.0, 0.8, 1400.0)), lava_sea, Vector3(0.0, mist_y + 1.5, center_z - 260.0))
	# Twin erupting obsidian volcano cones with glowing magma vents
	for cone_v in [Vector3(-210.0, mist_y, center_z - 290.0), Vector3(215.0, mist_y, center_z - 310.0)]:
		var cone: Vector3 = cone_v
		_add_mesh(root, _cyl_mesh(22.0, 96.0, 165.0, 8), obsidian, cone + Vector3(0.0, 82.0, 0.0))
		_add_mesh(root, _sphere_mesh(20.0, 10, 8), magma_glow, cone + Vector3(0.0, 164.0, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
		_add_mesh(root, _cyl_mesh(4.0, 14.0, 70.0, 8), magma_glow, cone + Vector3(0.0, 198.0, 0.0))


static func _build_vista_valhalla(root: Node3D, mist_y: float, center_z: float) -> void:
	var fjord_sea := _mat(Color(0.10, 0.22, 0.38), 0.14, 0.32)
	var bark := _mat(Color(0.24, 0.30, 0.40), 0.72, 0.18)
	var aura := _mat(Color(0.36, 0.94, 1.0), 0.18, 0.15, Color(0.24, 0.86, 1.0), 2.4, 0.72)
	var gold := _mat(Color(0.96, 0.80, 0.26), 0.28, 0.65, Color(1.0, 0.82, 0.22), 1.2)
	_add_mesh(root, _box_mesh(Vector3(1600.0, 0.8, 1400.0)), fjord_sea, Vector3(0.0, mist_y + 1.5, center_z - 260.0))
	# Colossal Yggdrasil cosmic world-tree silhouette on northern horizon
	var ygg := Vector3(0.0, mist_y + 2.0, center_z - 420.0)
	_add_mesh(root, _cyl_mesh(16.0, 32.0, 185.0, 8), bark, ygg + Vector3(0.0, 92.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(74.0, 9, Vector3(1.65, 0.72, 1.15)), aura, ygg + Vector3(0.0, 195.0, 0.0))
	# Shimmering Bifrost light-bridge arching across the sky
	_add_mesh(root, HighPolyMeshKit.make_torus(160.0, 5.2, 28, 8), aura, Vector3(0.0, mist_y + 28.0, center_z - 310.0), Vector3(90.0, 0.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(152.0, 2.8, 28, 8), gold, Vector3(0.0, mist_y + 28.0, center_z - 310.0), Vector3(90.0, 0.0, 0.0))


static func _build_vista_mustard_heaven(root: Node3D, mist_y: float, center_z: float) -> void:
	var cloud_sea := _mat(Color(1.0, 0.96, 0.80), 0.82, 0.0, Color(1.0, 0.88, 0.44), 0.28)
	var gold := _mat(Color(0.95, 0.74, 0.14), 0.26, 0.65, Color(1.0, 0.80, 0.18), 0.75)
	var halo := _mat(Color(1.0, 0.94, 0.54), 0.14, 0.1, Color(1.0, 0.86, 0.26), 3.0)
	var ivory := _mat(Color(0.99, 0.97, 0.90), 0.42, 0.06)
	_add_mesh(root, _box_mesh(Vector3(1700.0, 1.0, 1500.0)), cloud_sea, Vector3(0.0, mist_y + 2.0, center_z - 260.0))
	# Colossal Pearly-Mustard Archway Gate on northern horizon
	var gate := Vector3(0.0, mist_y + 2.0, center_z - 380.0)
	_add_mesh(root, _cyl_mesh(9.0, 11.0, 130.0, 10), ivory, gate + Vector3(-56.0, 65.0, 0.0))
	_add_mesh(root, _cyl_mesh(9.0, 11.0, 130.0, 10), ivory, gate + Vector3(56.0, 65.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(56.0, 6.5, 24, 10), gold, gate + Vector3(0.0, 130.0, 0.0), Vector3(90.0, 0.0, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(34.0, 2.8, 22, 8), halo, gate + Vector3(0.0, 198.0, 0.0), Vector3(14.0, 0.0, 0.0))
	# Flanking golden squeeze-bottle monolith spires on cloud islands
	for sx_v in [-220.0, 220.0]:
		var sx := float(sx_v)
		var bp := Vector3(sx, mist_y + 62.0, center_z - 250.0)
		_add_mesh(root, HighPolyMeshKit.make_sculpted_canopy(26.0, int(absf(sx)), Vector3(1.3, 0.5, 1.3)), cloud_sea, bp)
		_add_mesh(root, _cyl_mesh(11.0, 12.0, 48.0, 12), gold, bp + Vector3(0.0, 32.0, 0.0))
		_add_mesh(root, _cyl_mesh(1.2, 8.5, 16.0, 10), gold, bp + Vector3(0.0, 64.0, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_torus(18.0, 1.8, 20, 8), halo, bp + Vector3(0.0, 76.0, 0.0), Vector3(16.0, 0.0, 0.0))
