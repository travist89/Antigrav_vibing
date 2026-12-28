extends Node3D

## Climbable Grab Point (3D Swing-Climbing Hook / Cliff Bush / Piton / Halo Ring)
## Used by Adult & Old 3rd-leg true pendulum swing-climbing (lifecycle_cast_vault.gd).
## Registers itself in group "climbable_grab_points" with a glowing golden-cyan halo ring
## that pulses brightly when the player enters magnetic snap range.

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

@export var grab_radius: float = 2.35
@export var theme: String = "default"
@export var anchor_offset: Vector3 = Vector3.ZERO

var highlight_ring: MeshInstance3D = null

var _visual_root: Node3D = null
var _ring_mat: StandardMaterial3D = null
var _accent_mat: StandardMaterial3D = null
var _is_highlighted: bool = false
var _is_grabbed: bool = false
var _pulse_time: float = 0.0
var _visual_built: bool = false

var _ring_idle_color: Color = Color(0.28, 0.90, 1.0, 0.58)
var _ring_highlight_color: Color = Color(1.0, 0.90, 0.25, 0.95)
var _ring_grabbed_color: Color = Color(0.35, 1.0, 0.65, 0.98)


func _ready() -> void:
	if not is_in_group("climbable_grab_points"):
		add_to_group("climbable_grab_points")
	if not _visual_built:
		make_grab_visual(theme)


func get_grab_world_pos() -> Vector3:
	if is_inside_tree():
		return to_global(anchor_offset)
	return position + anchor_offset


func set_highlighted(active: bool) -> void:
	if _is_highlighted == active:
		return
	_is_highlighted = active
	_apply_feedback_state()


func set_grabbed(active: bool) -> void:
	if _is_grabbed == active:
		return
	_is_grabbed = active
	_apply_feedback_state()


func _process(delta: float) -> void:
	_pulse_time += delta
	if highlight_ring != null and is_instance_valid(highlight_ring):
		if _is_grabbed:
			var s := 1.16 + 0.08 * sin(_pulse_time * 11.0)
			highlight_ring.scale = Vector3(s, s, s)
			highlight_ring.rotate_z(delta * 2.6)
			if _ring_mat != null:
				_ring_mat.emission_energy_multiplier = 3.6 + 0.8 * sin(_pulse_time * 11.0)
		elif _is_highlighted:
			var s := 1.12 + 0.16 * sin(_pulse_time * 8.0)
			highlight_ring.scale = Vector3(s, s, s)
			highlight_ring.rotate_z(delta * 1.8)
			if _ring_mat != null:
				var blend := 0.5 + 0.5 * sin(_pulse_time * 8.0)
				var col := _ring_idle_color.lerp(_ring_highlight_color, 0.55 + 0.45 * blend)
				_ring_mat.albedo_color = col
				_ring_mat.emission = Color(col.r, col.g, col.b)
				_ring_mat.emission_energy_multiplier = 2.6 + 1.4 * blend
		else:
			var s := 0.90 + 0.06 * sin(_pulse_time * 2.8)
			highlight_ring.scale = Vector3(s, s, s)
			highlight_ring.rotate_z(delta * 0.45)
			if _ring_mat != null:
				_ring_mat.emission_energy_multiplier = 1.05 + 0.30 * sin(_pulse_time * 2.8)

	if _visual_root != null and is_instance_valid(_visual_root):
		var target_scale := Vector3.ONE
		if _is_grabbed:
			target_scale = Vector3(1.14, 0.84, 1.14)
		elif _is_highlighted:
			var p := 1.04 + 0.04 * sin(_pulse_time * 6.5)
			target_scale = Vector3(p, p, p)
		_visual_root.scale = _visual_root.scale.lerp(target_scale, clampf(delta * 14.0, 0.0, 1.0))


func _apply_feedback_state() -> void:
	if _ring_mat == null:
		return
	if _is_grabbed:
		_ring_mat.albedo_color = _ring_grabbed_color
		_ring_mat.emission = Color(_ring_grabbed_color.r, _ring_grabbed_color.g, _ring_grabbed_color.b)
		_ring_mat.emission_energy_multiplier = 3.8
	elif _is_highlighted:
		_ring_mat.albedo_color = _ring_highlight_color
		_ring_mat.emission = Color(_ring_highlight_color.r, _ring_highlight_color.g, _ring_highlight_color.b)
		_ring_mat.emission_energy_multiplier = 3.2
	else:
		_ring_mat.albedo_color = _ring_idle_color
		_ring_mat.emission = Color(_ring_idle_color.r, _ring_idle_color.g, _ring_idle_color.b)
		_ring_mat.emission_energy_multiplier = 1.1

	if _accent_mat != null:
		if _is_grabbed:
			_accent_mat.emission_energy_multiplier = 2.4
		elif _is_highlighted:
			_accent_mat.emission_energy_multiplier = 1.7
		else:
			_accent_mat.emission_energy_multiplier = 0.85


func make_grab_visual(p_theme: String = "") -> Node3D:
	if not p_theme.is_empty():
		theme = p_theme
	if _visual_root != null and is_instance_valid(_visual_root):
		_visual_root.queue_free()
	if highlight_ring != null and is_instance_valid(highlight_ring):
		highlight_ring.queue_free()

	_visual_root = Node3D.new()
	_visual_root.name = "GrabVisualRoot"
	add_child(_visual_root)

	var t := theme.to_lower()
	if t == "beanstalk" or t == "knoll" or t.contains("bean") or t.contains("knoll"):
		_build_bush_vine_visual(_visual_root)
	elif t == "san_francisco" or t == "tokyo" or t.contains("francisco") or t.contains("tokyo"):
		_build_street_bracket_visual(_visual_root, t.contains("tokyo"))
	elif t == "great_wall" or t == "olympus" or t == "mustard_heaven" or t.contains("wall") or t.contains("olympus") or t.contains("mustard"):
		_build_golden_halo_visual(_visual_root, t.contains("mustard"))
	else:
		_build_iron_piton_visual(_visual_root, t)

	# 3D Golden-Cyan Halo Ring (100% readable magnetic snap indicator)
	highlight_ring = MeshInstance3D.new()
	highlight_ring.name = "HighlightHaloRing"
	highlight_ring.mesh = HighPolyMeshKit.make_torus(0.68, 0.048, 28, 12)
	highlight_ring.position = anchor_offset
	highlight_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	highlight_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_ring_mat = StandardMaterial3D.new()
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ring_mat.albedo_color = _ring_idle_color
	_ring_mat.emission_enabled = true
	_ring_mat.emission = Color(_ring_idle_color.r, _ring_idle_color.g, _ring_idle_color.b)
	_ring_mat.emission_energy_multiplier = 1.1
	highlight_ring.material_override = _ring_mat
	add_child(highlight_ring)

	_visual_built = true
	_apply_feedback_state()
	return _visual_root


func _build_bush_vine_visual(root: Node3D) -> void:
	var moss_mat := _make_mat(Color(0.20, 0.56, 0.22), 0.78, 0.05)
	var vine_mat := _make_mat(Color(0.36, 0.25, 0.14), 0.72, 0.08)
	_accent_mat = _make_mat(Color(0.76, 1.0, 0.26), 0.35, 0.15, Color(0.72, 1.0, 0.22), 0.95)

	# Protruding lush mossy cliff bush
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.56, 3, Vector3(1.22, 0.78, 0.88)), moss_mat, Vector3(0.0, 0.08, -0.08))
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.38, 7, Vector3(1.05, 0.85, 0.82)), moss_mat, Vector3(-0.36, -0.04, 0.02))
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.36, 5, Vector3(1.05, 0.82, 0.82)), moss_mat, Vector3(0.36, -0.02, 0.02))

	# Curled vine root handle protruding forward
	_add_part(root, HighPolyMeshKit.make_horn(0.11, 0.70, 0.32, 12), vine_mat, Vector3(-0.22, -0.10, -0.05), Vector3(82.0, 22.0, 0.0))
	_add_part(root, HighPolyMeshKit.make_horn(0.11, 0.70, 0.32, 12), vine_mat, Vector3(0.22, -0.10, -0.05), Vector3(82.0, -22.0, 0.0))
	_add_part(root, HighPolyMeshKit.make_torus(0.32, 0.068, 24, 10), vine_mat, Vector3(0.0, -0.10, 0.22), Vector3(72.0, 0.0, 0.0))

	# Bright lime/gold blooms for clear visual affordance
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.17, 2, Vector3(1.1, 0.72, 1.1)), _accent_mat, Vector3(0.0, 0.34, 0.24))
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.13, 4, Vector3(1.1, 0.72, 1.1)), _accent_mat, Vector3(-0.28, 0.20, 0.28))
	_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.13, 6, Vector3(1.1, 0.72, 1.1)), _accent_mat, Vector3(0.28, 0.18, 0.28))


func _build_street_bracket_visual(root: Node3D, is_tokyo: bool) -> void:
	var iron_mat := _make_mat(Color(0.18, 0.20, 0.24), 0.42, 0.82)
	var bar_col := Color(0.18, 0.96, 1.0) if is_tokyo else Color(0.96, 0.76, 0.28)
	var bar_em := Color(0.15, 0.92, 1.0) if is_tokyo else Color(1.0, 0.72, 0.20)
	_accent_mat = _make_mat(bar_col, 0.25, 0.75 if not is_tokyo else 0.25, bar_em, 1.25 if is_tokyo else 0.85)

	# Heavy iron wall mounting beam extending solidly back into the cliff/crossbar (zero floating!)
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.46, 0.56, 0.22), 0.04), iron_mat, Vector3(0.0, 0.0, -0.18))
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.24, 0.24, 2.80), 0.03), iron_mat, Vector3(0.0, 0.08, -1.32))
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.14, 0.14, 0.54), 0.03), iron_mat, Vector3(0.0, 0.12, 0.08))
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.10, 0.42, 0.10), 0.02), iron_mat, Vector3(0.0, -0.06, 0.04), Vector3(38.0, 0.0, 0.0))

	# Glowing brass / neon grab bar & ring
	_add_part(root, HighPolyMeshKit.make_curved_arch(0.84, 0.38, 0.08, 0.10, 18), _accent_mat, Vector3(0.0, 0.04, 0.30), Vector3(90.0, 0.0, 0.0))
	_add_part(root, HighPolyMeshKit.make_torus(0.28, 0.056, 24, 10), _accent_mat, Vector3(0.0, -0.08, 0.26), Vector3(90.0, 0.0, 0.0))


func _build_golden_halo_visual(root: Node3D, is_cloud: bool) -> void:
	var mount_mat := _make_mat(
		Color(0.98, 0.96, 0.90) if is_cloud else Color(0.76, 0.72, 0.64),
		0.72 if is_cloud else 0.65,
		0.05
	)
	_accent_mat = _make_mat(Color(1.0, 0.84, 0.26), 0.22, 0.90, Color(1.0, 0.78, 0.18), 0.95)

	# Carved stone medallion or billowy cloud bracket
	if is_cloud:
		_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.50, 5, Vector3(1.30, 0.68, 0.82)), mount_mat, Vector3(0.0, 0.04, -0.08))
		_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.34, 8, Vector3(1.15, 0.72, 0.78)), mount_mat, Vector3(-0.34, -0.02, -0.04))
		_add_part(root, HighPolyMeshKit.make_sculpted_canopy(0.34, 9, Vector3(1.15, 0.72, 0.78)), mount_mat, Vector3(0.34, -0.02, -0.04))
	else:
		_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.58, 0.58, 0.22), 0.07), mount_mat, Vector3(0.0, 0.0, -0.14))
		_add_part(root, HighPolyMeshKit.make_curved_arch(0.56, 0.30, 0.10, 0.16, 16), mount_mat, Vector3(0.0, 0.12, -0.02))

	# Gleaming golden ring / ornate halo hoop
	_add_part(root, HighPolyMeshKit.make_torus(0.38, 0.068, 28, 12), _accent_mat, Vector3(0.0, -0.06, 0.22), Vector3(82.0, 0.0, 0.0))
	_add_part(root, HighPolyMeshKit.make_torus(0.24, 0.030, 22, 8), _accent_mat, Vector3(0.0, -0.06, 0.22), Vector3(82.0, 0.0, 0.0))


func _build_iron_piton_visual(root: Node3D, t: String) -> void:
	var iron_mat := _make_mat(Color(0.24, 0.26, 0.30), 0.48, 0.85)
	var glow_col := Color(0.25, 0.90, 1.0)
	if t == "volcano" or t == "mars" or t.contains("volc") or t.contains("mars"):
		glow_col = Color(1.0, 0.44, 0.12)
	elif t == "valhalla" or t.contains("valhalla"):
		glow_col = Color(0.42, 0.88, 1.0)
	_accent_mat = _make_mat(glow_col, 0.28, 0.55, glow_col, 1.15)

	# Heavy forged iron piton plate, deep cliff anchor strut & spike driven into cliff
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.38, 0.48, 0.20), 0.04), iron_mat, Vector3(0.0, 0.0, -0.14))
	_add_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.20, 0.20, 2.40), 0.03), iron_mat, Vector3(0.0, 0.0, -1.25))
	_add_part(root, HighPolyMeshKit.make_horn(0.11, 0.64, 0.16, 10), iron_mat, Vector3(0.0, 0.04, 0.02), Vector3(86.0, 0.0, 0.0))

	# Glowing rune / magma / cyan grab ring
	_add_part(root, HighPolyMeshKit.make_torus(0.35, 0.064, 26, 12), _accent_mat, Vector3(0.0, -0.08, 0.24), Vector3(78.0, 0.0, 0.0))


func _add_part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _make_mat(
	albedo: Color,
	roughness: float = 0.6,
	metallic: float = 0.1,
	emission_col: Color = Color.BLACK,
	emission_energy: float = 0.0
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_col
		mat.emission_energy_multiplier = emission_energy
	return mat


static func spawn_grab_point(parent: Node3D, pos: Vector3, p_theme: String = "default", cfg: Dictionary = {}) -> Node3D:
	var script_res := ResourceLoader.load("res://scenes/levels/climbable_grab_point.gd") as GDScript
	var gp: Node3D = script_res.new()
	gp.name = str(cfg.get("name", "ClimbableGrabPoint"))
	gp.set("theme", p_theme)
	gp.set("grab_radius", float(cfg.get("grab_radius", 2.35)))
	if cfg.has("anchor_offset") and cfg["anchor_offset"] is Vector3:
		gp.set("anchor_offset", cfg["anchor_offset"] as Vector3)

	if is_instance_valid(parent):
		parent.add_child(gp)
	if gp.is_inside_tree():
		gp.global_position = pos
	else:
		gp.position = pos

	if cfg.has("normal") and cfg["normal"] is Vector3:
		var n := (cfg["normal"] as Vector3)
		var flat_n := Vector3(n.x, 0.0, n.z)
		if flat_n.length_squared() > 0.001:
			flat_n = flat_n.normalized()
			gp.rotation.y = atan2(flat_n.x, flat_n.z)
	elif cfg.has("yaw"):
		gp.rotation.y = float(cfg["yaw"])

	if gp.has_method("make_grab_visual") and not bool(gp.get("_visual_built")):
		gp.make_grab_visual(p_theme)
	return gp


static func spawn_hook_wall_chain(
	parent: Node3D,
	base_pos: Vector3,
	wall_normal: Vector3,
	height: float,
	p_theme: String = "default",
	cfg: Dictionary = {}
) -> Array[Node3D]:
	var hooks: Array[Node3D] = []
	var n := wall_normal
	if n.length_squared() < 0.0001:
		n = Vector3.BACK
	else:
		n = n.normalized()

	var flat_n := Vector3(n.x, 0.0, n.z)
	if flat_n.length_squared() < 0.0001:
		flat_n = Vector3.BACK
	else:
		flat_n = flat_n.normalized()

	var wall_right := Vector3.UP.cross(flat_n)
	if wall_right.length_squared() < 0.0001:
		wall_right = Vector3.RIGHT
	else:
		wall_right = wall_right.normalized()

	var first_y := float(cfg.get("first_y", 3.0))
	var step_y := maxf(1.2, float(cfg.get("step_y", 4.0)))
	var zigzag_x := float(cfg.get("zigzag_x", 1.8))
	var outset := float(cfg.get("outset", 0.25))
	var max_y := maxf(first_y, height - 0.5)

	var y := first_y
	var idx := 0
	while y <= max_y + 0.01:
		var side := -1.0 if (idx % 2 == 0) else 1.0
		var hook_pos := base_pos + Vector3(0.0, y, 0.0) + wall_right * (side * zigzag_x) + flat_n * outset
		var hook_cfg := cfg.duplicate()
		hook_cfg["normal"] = flat_n
		hook_cfg["name"] = "%s_%d" % [str(cfg.get("name_prefix", "ClimbHook")), idx]
		if not hook_cfg.has("anchor_offset"):
			hook_cfg["anchor_offset"] = Vector3(0.0, 0.0, 0.24)
		var gp := spawn_grab_point(parent, hook_pos, p_theme, hook_cfg)
		hooks.append(gp)
		y += step_y
		idx += 1

	return hooks
