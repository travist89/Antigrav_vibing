extends Node3D

## Shared base class for all long-form Sisyphus climbing levels.
## Generates a silky-smooth, Jolt-friendly sculpted mountain ribbon (~520-620m long),
## flat milestone terraces with motivational signs & unique animated 3D mascots,
## checkpoint wheelbarrows, rolling/slip hazards, summit shrine, and bespoke sky lighting.

signal player_reached_summit()
signal player_left_main_path(reason: String)
signal milestone_reached(milestone_index: int, title: String, mascot_name: String, message: String)
signal persona_checkpoint_triggered(persona: Dictionary)

const WHEELBARROW_SCENE := preload("res://scenes/props/wheelbarrow.tscn")
const FUNNY_SIGN_SCENE := preload("res://scenes/obstacles/funny_sign.tscn")
const SLIP_ZONE_SCENE := preload("res://scenes/obstacles/slip_zone.tscn")
const BOULDER_SPAWNER_SCENE := preload("res://scenes/obstacles/rolling_boulder_spawner.tscn")
const MilestoneMascotScript := preload("res://scenes/levels/milestone_mascot.gd")

@export_group("Long Hill Tuning")
@export var total_length: float = 540.0
@export var total_height: float = 175.0
@export var path_half_width: float = 6.2
@export var ground_friction: float = 0.88
@export var enable_rolling_hazards: bool = true
@export var enable_slip_zones: bool = false
@export var enable_off_path_death: bool = true
@export var off_path_margin: float = 0.95
@export var fall_depth_margin: float = 3.2
@export var pad_edge_margin: float = 0.50
@export var off_path_death_reason: String = "STEPPED OFF THE PATH! BACK TO THE DUAT!"

const LEVEL_TERRAIN_DETAIL_SHADER := preload("res://scenes/levels/level_terrain_detail.gdshader")
const ThemedMonsterScript := preload("res://scenes/levels/themed_level_monster.gd")
const ThemedObstacleScript := preload("res://scenes/levels/themed_level_obstacle.gd")
const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const LevelAmbianceFxScript := preload("res://scenes/levels/level_ambiance_fx.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PersonaCatalog := preload("res://scenes/personas/persona_catalog.gd")
const PersonaModelBuilder := preload("res://scenes/personas/persona_model_builder.gd")
const LevelGenerationRules := preload("res://scenes/levels/level_generation_rules.gd")
const LevelTerrainToys := preload("res://scenes/levels/level_terrain_toys.gd")
const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")

var _player_node: Node3D = null
var _course_root: Node3D = null
var _props_root: Node3D = null
var _hazards_root: Node3D = null
var _ambiance_root: Node3D = null
var _mascots: Array[Node3D] = []
var _themed_monsters: Array[Node3D] = []
var _themed_obstacles: Array[Node3D] = []
var _terrain_toys: Array[Node3D] = []
var _moving_platforms: Array[Node3D] = []
var _shortcut_safe_boxes: Array[AABB] = []
var _blueprint: Variant = null
var _planned_chasms: Array[Dictionary] = []
var _void_gaps: Array[Dictionary] = []
var _cliff_steps: Array[Dictionary] = []
var _level_tier: int = 2
var _level_age_stage: int = 1
var _curb_h: float = 0.34
var _milestone_records: Array[Dictionary] = []
var _wheelbarrows: Array[Node3D] = []
var _summit_pos: Vector3 = Vector3(0.0, 175.0, -545.0)
var _summit_emitted: bool = false
var _off_path_emitted: bool = false
var _off_path_grace: float = 0.65

# Spine lookup arrays sampled uniformly along Z from Z_START (-5.0) to -total_length - 5.0
const Z_START: float = -5.0
const SPINE_SAMPLES: int = 240
var _spine_z: PackedFloat32Array = PackedFloat32Array()
var _spine_x: PackedFloat32Array = PackedFloat32Array()
var _spine_y: PackedFloat32Array = PackedFloat32Array()
var _spine_slope: PackedFloat32Array = PackedFloat32Array()
var _spine_hw: PackedFloat32Array = PackedFloat32Array()
var _milestone_ts: PackedFloat32Array = PackedFloat32Array([0.14, 0.30, 0.48, 0.66, 0.83, 1.0])

var _phys_ground: PhysicsMaterial = null
var _level_env: Environment = null


func _ready() -> void:
	_ensure_containers()
	if _player_node == null and get_parent() != null:
		var cand := get_parent().get_node_or_null("BrokenLegPlayer")
		if cand is Node3D:
			_player_node = cand as Node3D
	_build_level()


func _ensure_containers() -> void:
	if _phys_ground == null:
		_phys_ground = PhysicsMaterial.new()
		_phys_ground.friction = ground_friction

	if _course_root == null:
		_course_root = Node3D.new()
		_course_root.name = "CourseRoot"
		add_child(_course_root)
	if _props_root == null:
		_props_root = Node3D.new()
		_props_root.name = "PropsRoot"
		add_child(_props_root)
	if _hazards_root == null:
		_hazards_root = Node3D.new()
		_hazards_root.name = "HazardsRoot"
		add_child(_hazards_root)
	if _ambiance_root == null:
		_ambiance_root = LevelAmbianceFxScript.new()
		_ambiance_root.name = "AmbianceRoot"
		add_child(_ambiance_root)


## Override in subclasses to build the level using build_long_hill(...) + themed props!
func _build_level() -> void:
	pass


## Override in subclasses to return metadata for the Level Manager & Debug UI.
static func get_level_info() -> Dictionary:
	return {
		"id": "base",
		"name": "Unnamed Sisyphus Hill",
		"subtitle": "An endless uphill struggle.",
		"mascot_name": "Mascot",
		"length_m": 540,
		"height_m": 175,
	}


## Override in subclasses to configure sky, fog, lighting, and atmosphere.
func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {})


## Override in subclasses for unique curved hill paths (t in 0..1).
func _eval_center_x(t: float) -> float:
	return sin(t * TAU * 1.5) * 18.0 + sin(t * TAU * 0.6) * 10.0


## Override in subclasses to tweak hill steepness profile (returns raw 0..1 elevation factor).
func _eval_height_curve(t: float) -> float:
	# Smooth S-grade that starts approachable and ramps into an epic final climb.
	return pow(t, 1.08)


## Override in subclasses to return a procedural 3D Node3D for the level's unique mascot.
func _create_mascot_visual(_milestone_idx: int) -> Node3D:
	var root := Node3D.new()
	var mat := make_mat(Color(0.95, 0.82, 0.32), 0.5)
	add_sphere(root, Vector3(0.0, 0.6, 0.0), 0.45, mat)
	return root


## Override in subclasses to construct a bespoke architectural landmark at each milestone terrace.
func _build_milestone_landmark(_milestone_idx: int, _title: String, _pos: Vector3, _parent: Node3D) -> void:
	pass


## Override in subclasses to populate scenic props, trees, buildings, arches, and vistas along the entire hill.
func _populate_level_scenery(_parent: Node3D) -> void:
	pass


## Override in subclasses to add extra custom hazards or interactive obstacles.
func _populate_level_hazards(_parent: Node3D) -> void:
	pass


## Override in subclasses to add themed lighting, glowing beacons, and atmospheric GPU particles.
func _populate_level_ambiance(_ambiance: Node3D) -> void:
	pass


## Override in subclasses if a level has any extra walkable bridge/platform outside the main ribbon.
func _is_point_on_custom_safe_zone(p: Vector3) -> bool:
	for box in _shortcut_safe_boxes:
		if box.has_point(p):
			return true
	for plat in _moving_platforms:
		if is_instance_valid(plat) and plat.has_method("is_point_safe") and bool(plat.call("is_point_safe", p)):
			return true
	return false


func register_moving_platform(plat: Node3D) -> Node3D:
	if is_instance_valid(plat):
		_moving_platforms.append(plat)
		if is_instance_valid(_player_node) and plat.has_method("set_player"):
			plat.call("set_player", _player_node)
	return plat


func add_chasm_span(t_start: float, t_end: float) -> void:
	var t0 := clampf(minf(t_start, t_end), 0.01, 0.99)
	var t1 := clampf(maxf(t_start, t_end), t0 + 0.002, 0.995)
	var z_start := Z_START - t0 * total_length
	var z_end := Z_START - t1 * total_length
	_planned_chasms.append({
		"t_start": t0,
		"t_end": t1,
		"z_start": z_start,
		"z_end": z_end,
		"length_m": z_start - z_end,
		"needs_elixir": false,
		"needs_geyser": false,
	})


func configure_player(player_node: Node3D) -> void:
	_player_node = player_node
	for m in _mascots:
		if is_instance_valid(m) and m.has_method("configure_player"):
			m.configure_player(player_node)
	for tm in _themed_monsters:
		if is_instance_valid(tm) and tm.has_method("set_player"):
			tm.set_player(player_node)
	for ob in _themed_obstacles:
		if is_instance_valid(ob) and ob.has_method("set_player"):
			ob.set_player(player_node)
	for toy in _terrain_toys:
		if is_instance_valid(toy) and toy.has_method("set_player"):
			toy.set_player(player_node)
	for plat in _moving_platforms:
		if is_instance_valid(plat) and plat.has_method("set_player"):
			plat.call("set_player", player_node)
	if is_instance_valid(_ambiance_root) and _ambiance_root.has_method("set_player"):
		_ambiance_root.set_player(player_node)


func get_milestone_positions() -> Array[Dictionary]:
	return _milestone_records.duplicate(true)


func get_summit_position() -> Vector3:
	return _summit_pos


func reset_course_state() -> void:
	_summit_emitted = false
	_off_path_emitted = false
	_off_path_grace = 0.65

	if is_instance_valid(_hazards_root):
		for child in _hazards_root.get_children():
			if not is_instance_valid(child):
				continue
			if "_active_boulders" in child:
				var active_list: Variant = child.get("_active_boulders")
				if active_list is Array:
					for b in active_list:
						if b != null and is_instance_valid(b):
							b.queue_free()
					active_list.clear()
				if "_timer" in child and "spawn_interval" in child:
					child.set("_timer", float(child.get("spawn_interval")) * 0.5)

	if is_inside_tree():
		get_tree().call_group("rolling_boulders", "queue_free")
		get_tree().call_group("resettable_tools", "reset_tool")
	else:
		for wb in _wheelbarrows:
			if is_instance_valid(wb) and wb.has_method("reset_tool"):
				wb.reset_tool()

	for m in _mascots:
		if is_instance_valid(m) and m.has_method("reset_mascot"):
			m.reset_mascot()
	for tm in _themed_monsters:
		if is_instance_valid(tm) and tm.has_method("reset_monster"):
			tm.reset_monster()
	for ob in _themed_obstacles:
		if is_instance_valid(ob) and ob.has_method("reset_obstacle"):
			ob.reset_obstacle()
	for toy in _terrain_toys:
		if is_instance_valid(toy) and toy.has_method("reset_toy"):
			toy.reset_toy()
	for plat in _moving_platforms:
		if is_instance_valid(plat) and plat.has_method("reset_platform"):
			plat.call("reset_platform")


func _physics_process(delta: float) -> void:
	if not enable_off_path_death:
		return
	if _player_node == null or not is_instance_valid(_player_node):
		return
	if _player_node.has_method("get_player_state") and int(_player_node.get_player_state()) != 0:
		_off_path_emitted = false
		return
	if _off_path_emitted or _summit_emitted:
		return
	if _off_path_grace > 0.0:
		_off_path_grace -= delta
		return

	var torso := _player_node.get_node_or_null("Torso") as Node3D
	if not is_instance_valid(torso):
		return
	var p := torso.global_position
	if not p.is_finite():
		return

	if _is_point_on_custom_safe_zone(p):
		return

	var torso_grounded := bool(_player_node.is_torso_grounded()) if _player_node.has_method("is_torso_grounded") else false
	var outer_ground_y := sample_surface_y(p.x, p.z)
	var touching_outside_ground := torso_grounded or (p.y <= outer_ground_y + 1.05)

	# 1. StartPad bounds: ground-only off-path death (jumping high over the edge is allowed!)
	if p.z > Z_START:
		var start_half_w := path_half_width + 1.5 + pad_edge_margin
		var start_back_z := 7.0 + pad_edge_margin
		var outside_start := absf(p.x) > start_half_w or p.z > start_back_z
		if (outside_start and touching_outside_ground) or p.y < -6.0:
			_trigger_off_path_death()
		return

	# 2. SummitPad bounds: ground-only off-path death
	if p.z < _summit_pos.z:
		var summit_half_w := path_half_width + 3.0 + pad_edge_margin
		var summit_back_z := _summit_pos.z - 18.0 - pad_edge_margin
		var outside_summit := absf(p.x - _summit_pos.x) > summit_half_w or p.z < summit_back_z
		if (outside_summit and touching_outside_ground) or p.y < _summit_pos.y - 8.0:
			_trigger_off_path_death()
		return

	# 3. Main climbing ribbon: ground-only off-path death — soaring wide or flying high is allowed!
	var spine := sample_spine(p.z)
	var cx := float(spine["x"])
	var sy := float(spine["y"])
	var hw := float(spine["half_width"])

	# Void-gap & chasm fall floor: inside true void gaps, falling below the lip kills you!
	var in_void_gap := false
	for vg in _void_gaps:
		if p.z <= float(vg["z_start"]) + 1.5 and p.z >= float(vg["z_end"]) - 1.5:
			in_void_gap = true
			break

	var effective_fall_margin := fall_depth_margin
	for ch in _planned_chasms:
		if p.z <= float(ch["z_start"]) + 2.5 and p.z >= float(ch["z_end"]) - 2.5:
			effective_fall_margin = maxf(fall_depth_margin, 13.5)
			break

	if in_void_gap:
		# Inside a true carved void gap: if not safe on a moving platform and you drop below the gap lip, you die!
		if p.y < sy - 6.5:
			_trigger_off_path_death()
		return

	# Deep abyss / chasm bottom fall check
	if p.y < sy - maxf(effective_fall_margin, 9.5):
		_trigger_off_path_death()
		return

	var is_outside_xz := absf(p.x - cx) > hw + off_path_margin
	if is_outside_xz:
		if touching_outside_ground or p.y < sy - maxf(effective_fall_margin, 8.5):
			_trigger_off_path_death()


func _trigger_off_path_death() -> void:
	if _off_path_emitted:
		return
	_off_path_emitted = true
	player_left_main_path.emit(off_path_death_reason)


## Core builder called by every subclass inside _build_level().
## cfg keys (all optional with clean defaults):
##   length, height, half_width, friction
##   path_color, path_stripe_color, shoulder_color, slope_color, cliff_color, pad_color
##   roughness, metallic
##   opening_sign, mascot_name, mascot_accent, mascot_bubble_height
##   milestones: Array[Dictionary] -> [{title, sign_text, mascot_quote, cheer_quotes, t}]
##   summit_title, summit_sign_text, summit_mascot_quote, summit_accent
##   boulder_ts: Array[float], slip_ts: Array[float]
##   guard_curb_height: float (default 0.38)
func build_long_hill(cfg: Dictionary) -> void:
	_ensure_containers()
	total_length = float(cfg.get("length", total_length))
	total_height = float(cfg.get("height", total_height))
	path_half_width = float(cfg.get("half_width", path_half_width))
	ground_friction = float(cfg.get("friction", ground_friction))
	off_path_margin = float(cfg.get("off_path_margin", off_path_margin))
	fall_depth_margin = float(cfg.get("fall_depth_margin", fall_depth_margin))
	pad_edge_margin = float(cfg.get("pad_edge_margin", pad_edge_margin))
	off_path_death_reason = str(cfg.get("off_path_death_reason", off_path_death_reason))
	_phys_ground.friction = ground_friction

	var milestones_cfg: Array = cfg.get("milestones", [])
	if not milestones_cfg.is_empty():
		_milestone_ts.clear()
		for idx in range(milestones_cfg.size()):
			var default_t := float(idx + 1) / float(milestones_cfg.size() + 1)
			_milestone_ts.append(float(milestones_cfg[idx].get("t", default_t)))
		_milestone_ts.append(1.0)

	# 1. Parse bespoke true Void Gaps & Sheer Vertical Cliff Steps declared by this map!
	_void_gaps.clear()
	for vg_raw in cfg.get("void_gaps", []):
		if vg_raw is Dictionary:
			var t0 := clampf(float(vg_raw.get("t_start", 0.0)), 0.05, 0.96)
			var t1 := clampf(float(vg_raw.get("t_end", 0.0)), t0 + 0.01, 0.97)
			_void_gaps.append({
				"t_start": t0,
				"t_end": t1,
				"z_start": Z_START - t0 * total_length,
				"z_end": Z_START - t1 * total_length,
				"length_m": (t1 - t0) * total_length,
			})
	_cliff_steps.clear()
	for cs_raw in cfg.get("cliff_steps", []):
		if cs_raw is Dictionary:
			_cliff_steps.append({
				"t": clampf(float(cs_raw.get("t", 0.3)), 0.06, 0.94),
				"height": clampf(float(cs_raw.get("height", 6.5)), 2.5, 14.0),
			})

	# 1b. Configure Strategic Level Generation Blueprint (if map defines bespoke void_gaps, skip random generic chasms!)
	_configure_strategic_blueprint()
	if _void_gaps.is_empty():
		_planned_chasms = _blueprint.plan_strategic_chasms(2 if _level_age_stage == 0 else 3)
	else:
		_planned_chasms.clear()

	# 1c. Precompute smooth hill spine with flattened terraces & sheer vertical cliff steps!
	_compute_spine()

	# 2. Build StartPad (identical coordinates to Egypt StartPad) + opening sign.
	var pad_color: Color = cfg.get("pad_color", cfg.get("path_color", Color(0.55, 0.54, 0.52)))
	var pad_mat := make_mat(pad_color, float(cfg.get("roughness", 0.88)), float(cfg.get("metallic", 0.0)))
	add_box(_course_root, Vector3(0.0, -1.0, 1.0), Vector3(path_half_width * 2.0 + 3.0, 2.0, 12.0), pad_mat, Vector3.ZERO, true)

	var opening_sign := str(cfg.get("opening_sign", "LONG WAY UP!\nDRAG THAT LEG!"))
	spawn_sign(_course_root, Vector3(path_half_width - 1.2, 0.0, -3.2), opening_sign, -16.0)

	# 3. Build single continuous vertex-colored terrain & road ribbon + Jolt ConcavePolygonShape3D.
	_build_ribbon_terrain(cfg)

	# 4. Build Milestones (terrace landmark + motivational sign + unique animated mascot + checkpoint wheelbarrows).
	var mascot_name := str(cfg.get("mascot_name", "Hill Mascot"))
	var mascot_accent: Color = cfg.get("mascot_accent", Color(1.0, 0.85, 0.25))
	var mascot_bubble_h := float(cfg.get("mascot_bubble_height", 2.85))
	_milestone_records.clear()

	for i in range(milestones_cfg.size()):
		var mc: Dictionary = milestones_cfg[i]
		var t_val := float(mc.get("t", float(i + 1) / float(milestones_cfg.size() + 1)))
		var z_val := Z_START - t_val * total_length
		var sp := sample_spine(z_val)
		var pos := Vector3(float(sp["x"]), float(sp["y"]), z_val)
		var title := str(mc.get("title", "Milestone %d" % (i + 1)))
		var sign_text := str(mc.get("sign_text", title))
		var mascot_quote := str(mc.get("mascot_quote", "YOU GOT THIS!"))
		var cheers: Array[String] = []
		for q in mc.get("cheer_quotes", []):
			cheers.append(str(q))

		var side := 1.0 if (i % 2 == 0) else -1.0
		var sign_pos := pos + Vector3(side * (path_half_width - 1.25), 0.0, 1.2)
		spawn_sign(_course_root, sign_pos, sign_text, -side * 18.0)

		var mascot_pos := pos + Vector3(-side * (path_half_width - 1.65), 0.0, 0.4)
		_spawn_milestone_mascot(i + 1, title, mascot_pos, mascot_name, mascot_quote, cheers, mascot_accent, mascot_bubble_h)

		_build_milestone_landmark(i + 1, title, pos, _props_root)
		_milestone_records.append({
			"index": i + 1,
			"title": title,
			"pos": pos,
			"progress": t_val,
		})

	# 5. Build Grand Summit Plaza, Monument, Final Mascot Celebration & Win Area3D!
	var summit_sp := sample_spine(Z_START - total_length)
	_summit_pos = Vector3(float(summit_sp["x"]), float(summit_sp["y"]), Z_START - total_length)
	_build_summit_plaza(cfg, _summit_pos, mascot_name, mascot_accent, mascot_bubble_h)
	_milestone_records.append({
		"index": milestones_cfg.size() + 1,
		"title": str(cfg.get("summit_title", "THE SUMMIT")),
		"pos": _summit_pos + Vector3(0.0, 0.2, -3.0),
		"progress": 1.0,
	})

	# 6. Spawn standard slope hazards (boulders).
	if enable_rolling_hazards:
		var boulder_ts: Array = cfg.get("boulder_ts", [0.22, 0.40, 0.58, 0.76, 0.91])
		for idx_b in range(boulder_ts.size()):
			var bt := float(boulder_ts[idx_b])
			var bz := Z_START - bt * total_length
			spawn_rolling_boulder_spawner(bz, lerpf(6.5, 4.0, bt), 2 if bt < 0.5 else 3)

	# 7. Populate subclass scenic world, strategic terrain toys, bespoke obstacles & ambiance!
	_populate_level_scenery(_props_root)
	_attach_solid_prop_colliders(_props_root)
	_build_strategic_set_pieces(cfg)
	_populate_level_hazards(_hazards_root)
	if is_instance_valid(_ambiance_root):
		if _player_node != null and _ambiance_root.has_method("set_player"):
			_ambiance_root.set_player(_player_node)
		_populate_level_ambiance(_ambiance_root)


func _attach_solid_prop_colliders(props_root: Node3D) -> void:
	## Gives all nearby roadside props & milestone landmarks (within ±18m of the
	## climbable path) tight, 1:1 exact StaticBody3D collision matching their 3D meshes.
	if not is_instance_valid(props_root):
		return
	var col_body := StaticBody3D.new()
	col_body.name = "PropsExactCollision"
	col_body.collision_layer = 1
	col_body.collision_mask = 0
	var pmat := PhysicsMaterial.new()
	pmat.friction = 0.78
	pmat.bounce = 0.10
	col_body.physics_material_override = pmat

	var added := 0
	var stack: Array[Node] = [props_root]
	while not stack.is_empty() and added < 900:
		var node: Node = stack.pop_back()
		if node is StaticBody3D or node is RigidBody3D or node is MultiMeshInstance3D:
			continue
		for child in node.get_children():
			stack.append(child)
		if not (node is MeshInstance3D):
			continue
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		var rel_xf := ExactColliderBuilder._relative_transform(mi, props_root)
		var pos := rel_xf.origin
		# Only build collision for props reachable from the climbable path (±18m laterally),
		# and NEVER put solid prop colliders inside the StartPad or carved void gaps!
		if pos.z > 8.0 or pos.z < Z_START - total_length - 25.0:
			continue
		if pos.z > -8.5 and absf(pos.x) < path_half_width + 1.8:
			continue
		var in_vg := false
		for vg in _void_gaps:
			if pos.z <= float(vg["z_start"]) + 1.0 and pos.z >= float(vg["z_end"]) - 1.0:
				in_vg = true
				break
		if in_vg:
			continue
		var sp := sample_spine(pos.z)
		if absf(pos.x - float(sp["x"])) > path_half_width + 12.0:
			continue
		if pos.y - float(sp["y"]) > 12.0:
			continue

		var mat := mi.material_override as StandardMaterial3D
		if mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and mat.albedo_color.a < 0.65:
			continue

		var scl := rel_xf.basis.get_scale()
		var mesh := mi.mesh
		var shape: Shape3D = null
		var local_center_offset := Vector3.ZERO
		if mesh is BoxMesh:
			var bm := mesh as BoxMesh
			var sz := Vector3(bm.size.x * absf(scl.x), bm.size.y * absf(scl.y), bm.size.z * absf(scl.z))
			if maxf(sz.x, maxf(sz.y, sz.z)) < 0.30:
				continue
			var bs := BoxShape3D.new()
			bs.size = Vector3(maxf(sz.x, 0.12), maxf(sz.y, 0.12), maxf(sz.z, 0.12))
			shape = bs
		elif mesh is CylinderMesh:
			var cm := mesh as CylinderMesh
			var r := maxf(cm.top_radius, cm.bottom_radius) * maxf(absf(scl.x), absf(scl.z))
			var h := cm.height * absf(scl.y)
			if maxf(r * 2.0, h) < 0.30:
				continue
			var cs := CylinderShape3D.new()
			cs.radius = maxf(0.10, r)
			cs.height = maxf(0.12, h)
			shape = cs
		elif mesh is SphereMesh:
			var sm := mesh as SphereMesh
			var rx := sm.radius * absf(scl.x)
			var ry := (sm.height * 0.5) * absf(scl.y)
			var rz := sm.radius * absf(scl.z)
			if maxf(rx, maxf(ry, rz)) * 2.0 < 0.35:
				continue
			var ss := SphereShape3D.new()
			ss.radius = maxf(0.12, (rx + ry + rz) / 3.0)
			shape = ss
		elif mesh is CapsuleMesh:
			var capm := mesh as CapsuleMesh
			var cr := capm.radius * maxf(absf(scl.x), absf(scl.z))
			var ch := capm.height * absf(scl.y)
			if maxf(cr * 2.0, ch) < 0.30:
				continue
			var caps := CapsuleShape3D.new()
			caps.radius = maxf(0.10, cr)
			caps.height = maxf(cr * 2.0 + 0.04, ch)
			shape = caps
		elif mesh is PrismMesh:
			var pm := mesh as PrismMesh
			var psz := Vector3(pm.size.x * absf(scl.x), pm.size.y * absf(scl.y), pm.size.z * absf(scl.z))
			if maxf(psz.x, maxf(psz.y, psz.z)) < 0.30:
				continue
			var pbs := BoxShape3D.new()
			pbs.size = Vector3(maxf(psz.x * 0.85, 0.12), maxf(psz.y * 0.85, 0.12), maxf(psz.z * 0.85, 0.12))
			shape = pbs
		elif mesh is TorusMesh:
			var tm := mesh as TorusMesh
			var tr := tm.outer_radius * maxf(absf(scl.x), absf(scl.z))
			var th := maxf(0.14, (tm.outer_radius - tm.inner_radius) * absf(scl.y))
			if tr * 2.0 < 0.30:
				continue
			var tcs := CylinderShape3D.new()
			tcs.radius = maxf(0.10, tr)
			tcs.height = th
			shape = tcs
		elif mesh is ArrayMesh:
			var aabb := mesh.get_aabb()
			var asz := Vector3(aabb.size.x * absf(scl.x), aabb.size.y * absf(scl.y), aabb.size.z * absf(scl.z))
			if maxf(asz.x, maxf(asz.y, asz.z)) < 0.30:
				continue
			var abs_box := BoxShape3D.new()
			abs_box.size = Vector3(maxf(asz.x * 0.88, 0.12), maxf(asz.y * 0.88, 0.12), maxf(asz.z * 0.88, 0.12))
			shape = abs_box
			local_center_offset = Vector3(aabb.get_center().x * scl.x, aabb.get_center().y * scl.y, aabb.get_center().z * scl.z)

		if shape == null:
			continue
		var col := CollisionShape3D.new()
		col.shape = shape
		var clean_basis := rel_xf.basis.orthonormalized()
		col.transform = Transform3D(clean_basis, pos + clean_basis * local_center_offset)
		col_body.add_child(col)
		added += 1

	if added > 0:
		props_root.add_child(col_body)


func _compute_spine() -> void:
	_spine_z.resize(SPINE_SAMPLES + 1)
	_spine_x.resize(SPINE_SAMPLES + 1)
	_spine_y.resize(SPINE_SAMPLES + 1)
	_spine_slope.resize(SPINE_SAMPLES + 1)
	_spine_hw.resize(SPINE_SAMPLES + 1)

	# Build warped progress curve so every milestone has a gentle flat rest terrace (~14m long).
	var raw_y: PackedFloat32Array = PackedFloat32Array()
	raw_y.resize(SPINE_SAMPLES + 1)

	var accum := 0.0
	raw_y[0] = 0.0
	var dt := 1.0 / float(SPINE_SAMPLES)
	for i in range(1, SPINE_SAMPLES + 1):
		var t_prev := float(i - 1) * dt
		var t_curr := float(i) * dt
		var t_mid := 0.5 * (t_prev + t_curr)
		var base_dy := _eval_height_curve(t_curr) - _eval_height_curve(t_prev)

		# Smoothly flatten slope near StartPad (t < 0.025), around milestones, and before/after sheer cliff steps!
		var flat_mult := 1.0
		if t_mid < 0.025:
			flat_mult = smoothstep(0.0, 0.025, t_mid)
		for mt in _milestone_ts:
			var d := absf(t_mid - mt)
			var terrace_half_t := 7.5 / maxf(100.0, total_length)
			if d < terrace_half_t * 1.8:
				var f := smoothstep(terrace_half_t * 0.55, terrace_half_t * 1.8, d)
				flat_mult = minf(flat_mult, lerpf(0.04, 1.0, f))
		for cs in _cliff_steps:
			var ct := float(cs["t"])
			var d_cs := absf(t_mid - ct)
			var pad_t := 8.5 / maxf(100.0, total_length)
			if d_cs < pad_t:
				flat_mult = minf(flat_mult, 0.04)

		accum += maxf(0.0, base_dy) * flat_mult
		raw_y[i] = accum

	var norm_scale := total_height / maxf(0.001, accum)
	for i in range(SPINE_SAMPLES + 1):
		var t := float(i) * dt
		_spine_z[i] = Z_START - t * total_length
		# Smoothly blend X away from 0 so StartPad meets the hill seamlessly!
		var x_blend := smoothstep(0.0, 0.04, t)
		_spine_x[i] = _eval_center_x(t) * x_blend
		var cliff_lift := 0.0
		for cs in _cliff_steps:
			var ct := float(cs["t"])
			var ch_m := float(cs["height"])
			var riser_half := 1.1 / maxf(100.0, total_length)
			cliff_lift += ch_m * smoothstep(ct - riser_half, ct + riser_half, t)
		_spine_y[i] = raw_y[i] * norm_scale + cliff_lift
		_spine_hw[i] = float(_blueprint.eval_half_width(t)) if _blueprint != null else path_half_width

	var step_dz := total_length / float(SPINE_SAMPLES)
	for i in range(SPINE_SAMPLES + 1):
		var i0 := maxi(0, i - 1)
		var i1 := mini(SPINE_SAMPLES, i + 1)
		var dy := _spine_y[i1] - _spine_y[i0]
		var dz := float(i1 - i0) * step_dz
		_spine_slope[i] = atan2(dy, maxf(0.001, dz))


func sample_spine(z: float) -> Dictionary:
	if _spine_z.is_empty():
		return {
			"x": 0.0, "y": 0.0, "z": z, "slope_rad": 0.0,
			"half_width": path_half_width, "progress": 0.0,
			"normal": Vector3.UP, "forward": Vector3.FORWARD, "right": Vector3.RIGHT,
		}
	var t := clampf((Z_START - z) / maxf(1.0, total_length), 0.0, 1.0)
	var f_idx := t * float(SPINE_SAMPLES)
	var i0 := clampi(int(floor(f_idx)), 0, SPINE_SAMPLES - 1)
	var i1 := i0 + 1
	var frac := clampf(f_idx - float(i0), 0.0, 1.0)

	var x := lerpf(_spine_x[i0], _spine_x[i1], frac)
	var y := lerpf(_spine_y[i0], _spine_y[i1], frac)
	var slope := lerpf(_spine_slope[i0], _spine_slope[i1], frac)
	var hw := lerpf(_spine_hw[i0], _spine_hw[i1], frac) if _spine_hw.size() == SPINE_SAMPLES + 1 else path_half_width

	var dx := _spine_x[i1] - _spine_x[i0]
	var dy := _spine_y[i1] - _spine_y[i0]
	var dz := _spine_z[i1] - _spine_z[i0]
	var fwd := Vector3(dx, dy, dz).normalized()
	if not fwd.is_finite() or fwd.length_squared() < 0.01:
		fwd = Vector3(0.0, sin(slope), -cos(slope)).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	if right.length_squared() < 0.01:
		right = Vector3.RIGHT
	var normal := right.cross(fwd).normalized()
	if normal.y < 0.0:
		normal = -normal

	return {
		"x": x,
		"y": y,
		"z": z,
		"slope_rad": slope,
		"half_width": hw,
		"progress": t,
		"normal": normal,
		"forward": fwd,
		"right": right,
	}


func _build_ribbon_terrain(cfg: Dictionary) -> void:
	var path_col: Color = cfg.get("path_color", Color(0.54, 0.52, 0.49))
	var stripe_col: Color = cfg.get("path_stripe_color", path_col.lightened(0.18))
	var shoulder_col: Color = cfg.get("shoulder_color", path_col.darkened(0.20))
	var slope_col: Color = cfg.get("slope_color", Color(0.32, 0.46, 0.28))
	var cliff_col: Color = cfg.get("cliff_color", slope_col.darkened(0.32))
	var curb_h := float(cfg.get("guard_curb_height", 0.34))
	_curb_h = curb_h

	# 13 cross-section profile points (left cliff -> left slope -> curb -> road -> center -> road -> curb -> right slope -> right cliff)
	var y_offsets: Array[float] = [
		-26.0, -9.5, -2.6, 0.15, curb_h,
		0.0, 0.0, 0.0,
		curb_h, 0.15, -2.6, -9.5, -26.0
	]

	var cols := 13
	var rows := SPINE_SAMPLES + 1

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var grid_verts: Array[Vector3] = []
	var grid_cols: Array[Color] = []
	var grid_uvs: Array[Vector2] = []
	grid_verts.resize(rows * cols)
	grid_cols.resize(rows * cols)
	grid_uvs.resize(rows * cols)

	for r in range(rows):
		var cx := _spine_x[r]
		var cy := _spine_y[r]
		var cz := _spine_z[r]
		var t := float(r) / float(SPINE_SAMPLES)
		var hw := _spine_hw[r] if _spine_hw.size() == rows else path_half_width
		var stripe_band := (r % 6 == 0 or r % 6 == 1)

		var row_x_offsets: Array[float] = [
			-hw - 42.0, -hw - 20.0, -hw - 7.5, -hw - 1.4, -hw - 0.55,
			-hw + 0.1, 0.0, hw - 0.1,
			hw + 0.55, hw + 1.4, hw + 7.5, hw + 20.0, hw + 42.0
		]

		# Check if this row sits inside a planned strategic chasm gap!
		var chasm_drop := 0.0
		for ch in _planned_chasms:
			var t0: float = float(ch["t_start"])
			var t1: float = float(ch["t_end"])
			if t > t0 and t < t1:
				var edge_fade := minf(smoothstep(t0, t0 + 0.0028, t), smoothstep(t1, t1 - 0.0028, t))
				chasm_drop = maxf(chasm_drop, 16.0 * edge_fade)

		# Subtle organic mountain noise ONLY on outer flanking terrain (never on playable road!)
		for c in range(cols):
			var ox := row_x_offsets[c]
			var oy := y_offsets[c] - chasm_drop
			if c <= 2 or c >= cols - 3:
				var ridge := sin(cz * 0.075 + ox * 0.11) * 1.9 + cos(cz * 0.17 - ox * 0.06) * 0.95
				oy += ridge

			var v := Vector3(cx + ox, cy + oy, cz)
			var col := path_col
			if c == 6:
				col = stripe_col if stripe_band else path_col
			elif c == 5 or c == 7:
				col = path_col.darkened(0.04 if (r % 2 == 0) else 0.0)
			elif c == 4 or c == 8 or c == 3 or c == 9:
				col = shoulder_col
			elif c == 2 or c == 10:
				col = slope_col.lerp(shoulder_col, 0.25)
			elif c == 1 or c == 11:
				col = slope_col.darkened(0.08 + 0.06 * sin(t * 24.0))
			else:
				col = cliff_col

			var idx := r * cols + c
			grid_verts[idx] = v
			grid_cols[idx] = col
			grid_uvs[idx] = Vector2(float(c) / float(cols - 1), t * 60.0)

	var col_faces := PackedVector3Array()
	col_faces.resize((rows - 1) * (cols - 1) * 6)
	var f_ptr := 0

	for r in range(rows - 1):
		var t_seg := (float(r) + 0.5) / float(SPINE_SAMPLES)
		var skip_void := false
		for vg in _void_gaps:
			if t_seg >= float(vg["t_start"]) and t_seg <= float(vg["t_end"]):
				skip_void = true
				break
		if skip_void:
			continue
		for c in range(cols - 1):
			var i00 := r * cols + c
			var i10 := r * cols + (c + 1)
			var i01 := (r + 1) * cols + c
			var i11 := (r + 1) * cols + (c + 1)

			var v00 := grid_verts[i00]
			var v10 := grid_verts[i10]
			var v01 := grid_verts[i01]
			var v11 := grid_verts[i11]

			# Triangle 1 (upward normal: +X crossed with -Z gives +Y)
			st.set_color(grid_cols[i00]); st.set_uv(grid_uvs[i00]); st.add_vertex(v00)
			st.set_color(grid_cols[i01]); st.set_uv(grid_uvs[i01]); st.add_vertex(v01)
			st.set_color(grid_cols[i10]); st.set_uv(grid_uvs[i10]); st.add_vertex(v10)

			# Triangle 2
			st.set_color(grid_cols[i10]); st.set_uv(grid_uvs[i10]); st.add_vertex(v10)
			st.set_color(grid_cols[i01]); st.set_uv(grid_uvs[i01]); st.add_vertex(v01)
			st.set_color(grid_cols[i11]); st.set_uv(grid_uvs[i11]); st.add_vertex(v11)

			col_faces[f_ptr] = v00; col_faces[f_ptr + 1] = v01; col_faces[f_ptr + 2] = v10
			col_faces[f_ptr + 3] = v10; col_faces[f_ptr + 4] = v01; col_faces[f_ptr + 5] = v11
			f_ptr += 6

	col_faces.resize(f_ptr)

	# Build crisp vertical cliff end-caps & glowing takeoff/landing rims at every true Void Gap!
	var cap_mat := make_mat(cliff_col, 0.86, 0.05)
	var accent_lip: Color = cfg.get("mascot_accent", Color(1.0, 0.84, 0.25))
	var lip_mat := make_mat(accent_lip, 0.28, 0.35, accent_lip, 1.15)
	for vg in _void_gaps:
		for z_edge in [float(vg["z_start"]), float(vg["z_end"])]:
			var esp := sample_spine(z_edge)
			var ehw := float(esp["half_width"])
			var ecx := float(esp["x"])
			var ecy := float(esp["y"])
			add_box(_course_root, Vector3(ecx, ecy - 9.0, z_edge), Vector3(ehw * 2.15, 18.0, 1.2), cap_mat, Vector3.ZERO, true)
			add_beveled_box(_course_root, Vector3(ecx, ecy + 0.12, z_edge), Vector3(ehw * 1.95, 0.24, 0.65), lip_mat, Vector3.ZERO, 0.05, "metal")

	st.index()
	st.generate_normals()
	var mesh := st.commit()

	var mat := ShaderMaterial.new()
	mat.shader = LEVEL_TERRAIN_DETAIL_SHADER
	mat.set_shader_parameter("pattern_mode", int(cfg.get("terrain_pattern", 0)))
	mat.set_shader_parameter("base_roughness", float(cfg.get("roughness", 0.84)))
	mat.set_shader_parameter("base_metallic", float(cfg.get("metallic", 0.05)))
	mat.set_shader_parameter("detail_scale", float(cfg.get("terrain_detail_scale", 0.55)))
	mat.set_shader_parameter("bump_strength", float(cfg.get("terrain_bump", 0.90)))
	mat.set_shader_parameter("accent_tint", cfg.get("terrain_accent", Color(0.86, 0.83, 0.78)))
	mat.set_shader_parameter("crack_emission_color", cfg.get("crack_emission_color", Color.BLACK))
	mat.set_shader_parameter("crack_emission_strength", float(cfg.get("crack_emission_strength", 0.0)))
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)

	var mi := MeshInstance3D.new()
	mi.name = "LongHillMesh"
	mi.mesh = mesh
	mi.material_override = mat
	_course_root.add_child(mi)

	var body := StaticBody3D.new()
	body.name = "LongHillCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = _phys_ground
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(col_faces)
	shape.backface_collision = true
	var col_node := CollisionShape3D.new()
	col_node.shape = shape
	body.add_child(col_node)
	_course_root.add_child(body)


func _spawn_milestone_mascot(
	milestone_idx: int,
	title: String,
	pos: Vector3,
	mascot_name: String,
	quote: String,
	cheer_quotes: Array[String],
	accent: Color,
	bubble_h: float
) -> Node3D:
	var mascot := MilestoneMascotScript.new()
	mascot.name = "Mascot_%d" % milestone_idx
	mascot.position = pos
	_course_root.add_child(mascot)

	# Build a 3D female Checkpoint Persona Greeter matching this level & checkpoint!
	var lvl_id := str(get_level_info().get("id", name))
	var is_young_lvl := PersonaCatalog.is_young_tutorial_level(lvl_id)
	var persona := PersonaCatalog.get_persona_for_checkpoint(lvl_id, milestone_idx, is_young_lvl)
	var visual: Node3D = PersonaModelBuilder.build_persona_model(persona)
	var p_name := str(persona.get("name", mascot_name))
	var p_quote := str(persona.get("narration", quote))
	var p_effect := str(persona.get("effect", ""))
	var p_accent := accent
	if p_effect == PersonaCatalog.EFFECT_INCREASE:
		p_accent = Color(0.32, 0.96, 0.56)
	elif p_effect == PersonaCatalog.EFFECT_DECREASE:
		p_accent = Color(1.0, 0.42, 0.48)
	elif p_effect == PersonaCatalog.EFFECT_YOUNG_MECHANIC:
		p_accent = Color(0.38, 0.84, 1.0)

	mascot.setup(p_name, milestone_idx, title, p_quote, cheer_quotes, visual, p_accent, maxf(bubble_h, 2.85))
	mascot.set_persona_data(persona)
	mascot.configure_player(_player_node)
	mascot.mascot_greeted.connect(_on_mascot_greeted)
	mascot.persona_activated.connect(_on_persona_activated)
	_mascots.append(mascot)
	return mascot


func _on_mascot_greeted(m_idx: int, title: String, m_name: String, message: String) -> void:
	milestone_reached.emit(m_idx, title, m_name, message)


func _on_persona_activated(persona: Dictionary) -> void:
	persona_checkpoint_triggered.emit(persona)


func _build_summit_plaza(
	cfg: Dictionary,
	summit_pos: Vector3,
	mascot_name: String,
	mascot_accent: Color,
	bubble_h: float
) -> void:
	var pad_len := 18.0
	var pad_w := path_half_width * 2.0 + 6.0
	var pad_center := summit_pos + Vector3(0.0, -1.0, -pad_len * 0.5)
	var accent_col: Color = cfg.get("summit_accent", Color(0.98, 0.82, 0.22))
	var summit_mat := make_mat(accent_col, 0.35, 0.45)

	var summit := add_box(_course_root, pad_center, Vector3(pad_w, 2.0, pad_len), summit_mat, Vector3.ZERO, true)
	summit.name = "SummitPad"

	# Grand Victory Arch + Flagpole + Beacon Light (sculpted fluted columns + curved triumphal arch!)
	var pillar_mat := make_mat(accent_col.lightened(0.15), 0.28, 0.55, accent_col, 0.35)
	add_fluted_column(summit, Vector3(-5.0, 4.5, -3.5), 0.58, 7.0, pillar_mat, 12, Vector3.ZERO, "metal")
	add_fluted_column(summit, Vector3(5.0, 4.5, -3.5), 0.58, 7.0, pillar_mat, 12, Vector3.ZERO, "metal")
	add_curved_arch(summit, Vector3(0.0, 7.8, -3.5), 10.2, 2.8, 0.95, 1.35, pillar_mat, Vector3.ZERO, "metal")
	add_torus(summit, Vector3(-5.0, 1.2, -3.5), 0.72, 0.16, pillar_mat, Vector3.ZERO, "metal")
	add_torus(summit, Vector3(5.0, 1.2, -3.5), 0.72, 0.16, pillar_mat, Vector3.ZERO, "metal")

	var flag_mat := make_mat(mascot_accent, 0.4, 0.1, mascot_accent, 0.45)
	add_cylinder(summit, Vector3(0.0, 10.6, -3.5), 0.09, 0.11, 4.4, make_mat(Color(0.25, 0.25, 0.28), 0.3, 0.8))
	add_box(summit, Vector3(1.5, 11.8, -3.5), Vector3(2.8, 1.4, 0.12), flag_mat)

	# Win Area3D trigger
	var area := Area3D.new()
	area.name = "SummitArea"
	area.position = Vector3(0.0, 3.0, 0.0)
	area.collision_layer = 0
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(pad_w - 2.0, 5.0, pad_len - 2.0)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_summit_area_body_entered)
	summit.add_child(area)

	var summit_sign := str(cfg.get("summit_sign_text", "YOU CONQUERED THE PEAK!\n%.0fm CLIMBED!" % summit_pos.y))
	spawn_sign(_course_root, summit_pos + Vector3(-5.2, 0.0, -5.0), summit_sign, 18.0)

	var summit_quote := str(cfg.get("summit_mascot_quote", "LEGENDARY! SISYPHUS HIMSELF IS APPLAUDING!"))
	var summit_title := str(cfg.get("summit_title", "THE SUMMIT"))
	_spawn_milestone_mascot(
		6,
		summit_title,
		summit_pos + Vector3(4.5, 0.0, -5.0),
		mascot_name,
		summit_quote,
		["YOU MADE IT ALL THE WAY UP!", "THE BOULDER BOWS TO YOUR THIRD LEG!"],
		mascot_accent,
		bubble_h + 0.3
	)


func _on_summit_area_body_entered(body: Node3D) -> void:
	if _summit_emitted:
		return
	if body != null and (body.collision_layer & 2) != 0:
		_summit_emitted = true
		player_reached_summit.emit()


# --- Reusable Spawners & Primitives for All 10 Level Subclasses ---

func nudge_z_clear_of_chasms(z: float, clearance_m: float = 5.5) -> float:
	## Ensures a world Z coordinate is kept strictly off the StartPad and outside any chasm or void gap!
	var min_z := Z_START - total_length + 12.0
	var max_z := Z_START - 18.0
	var out_z := clampf(z, min_z, max_z)
	var all_gaps: Array[Dictionary] = []
	for ch in _planned_chasms:
		all_gaps.append(ch)
	for vg in _void_gaps:
		all_gaps.append(vg)
	if all_gaps.is_empty():
		return out_z
	for _pass in range(2):
		var shifted := false
		for ch in all_gaps:
			var z_a := float(ch.get("z_start", 0.0))
			var z_b := float(ch.get("z_end", 0.0))
			var z_hi := maxf(z_a, z_b) + clearance_m
			var z_lo := minf(z_a, z_b) - clearance_m
			if out_z <= z_hi and out_z >= z_lo:
				if absf(z_hi - out_z) <= absf(out_z - z_lo):
					out_z = z_hi + 0.5
				else:
					out_z = z_lo - 0.5
				out_z = clampf(out_z, min_z, max_z)
				shifted = true
		if not shifted:
			break
	return out_z


func spawn_sign(parent: Node3D, pos: Vector3, text: String, yaw_deg: float) -> Node3D:
	var sign_node := FUNNY_SIGN_SCENE.instantiate() as Node3D
	if sign_node == null:
		return null
	var safe_z := pos.z if pos.z > Z_START - 6.0 else nudge_z_clear_of_chasms(pos.z, 5.5)
	var safe_x := pos.x
	if not is_equal_approx(safe_z, pos.z):
		var old_sp := sample_spine(pos.z)
		var new_sp := sample_spine(safe_z)
		safe_x = float(new_sp["x"]) + (pos.x - float(old_sp["x"]))
	var grounded_y := sample_surface_y(safe_x, safe_z) - 0.08
	sign_node.position = Vector3(safe_x, grounded_y, safe_z)
	sign_node.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	if "sign_text" in sign_node:
		sign_node.sign_text = text
	parent.add_child(sign_node)
	return sign_node


func sample_surface_y(x: float, z: float) -> float:
	## Exact terrain surface height at ANY world (x, z), matching the 13-point
	## ribbon cross-section and outer flanking ridge noise so ZERO props float.
	if z >= Z_START:
		return 0.0
	var sp := sample_spine(z)
	var cx := float(sp["x"])
	var cy := float(sp["y"])
	var ox := x - cx
	var hw := float(sp.get("half_width", path_half_width))

	var x_offsets: Array[float] = [
		-hw - 42.0, -hw - 20.0, -hw - 7.5, -hw - 1.4, -hw - 0.55,
		-hw + 0.1, 0.0, hw - 0.1,
		hw + 0.55, hw + 1.4, hw + 7.5, hw + 20.0, hw + 42.0
	]
	var y_offsets: Array[float] = [
		-26.0, -9.5, -2.6, 0.15, _curb_h,
		0.0, 0.0, 0.0,
		_curb_h, 0.15, -2.6, -9.5, -26.0
	]
	var cols := x_offsets.size()

	var eval_col_y := func(ci: int) -> float:
		var oy := y_offsets[ci]
		if ci <= 2 or ci >= cols - 3:
			oy += sin(z * 0.075 + x_offsets[ci] * 0.11) * 1.9 + cos(z * 0.17 - x_offsets[ci] * 0.06) * 0.95
		return cy + oy

	if ox <= x_offsets[0]:
		return eval_col_y.call(0)
	if ox >= x_offsets[cols - 1]:
		return eval_col_y.call(cols - 1)

	for i in range(cols - 1):
		if ox >= x_offsets[i] and ox <= x_offsets[i + 1]:
			var span := maxf(0.0001, x_offsets[i + 1] - x_offsets[i])
			var frac := (ox - x_offsets[i]) / span
			return lerpf(float(eval_col_y.call(i)), float(eval_col_y.call(i + 1)), frac)
	return cy


func progressive_ts(count: int, t_start: float = 0.06, t_end: float = 0.95, density_bias: float = 1.7, seed_val: int = 4242) -> Array[float]:
	## Returns `count` climb fractions between t_start..t_end that get progressively DENSER
	## toward the summit (density_bias > 1 packs more spawns near the top), with slight jitter.
	var out: Array[float] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	for i in range(maxi(count, 0)):
		var u := (float(i) + 0.5) / float(maxi(count, 1))
		var shaped := 1.0 - pow(1.0 - u, density_bias)
		var jitter := rng.randf_range(-0.35, 0.35) / float(maxi(count, 1))
		out.append(clampf(lerpf(t_start, t_end, shaped) + jitter, t_start, t_end))
	return out


func difficulty_at_z(z: float) -> float:
	## Combines campaign level progression (0..10) and climb altitude (0..1) via LevelGenerationRules.
	var t := clampf((Z_START - z) / maxf(1.0, total_length), 0.0, 1.0)
	return LevelGenerationRules.compute_difficulty(_level_tier, t)


func _scale_monster_cfg(cfg: Dictionary, z: float, is_patrol: bool) -> Dictionary:
	## Auto-scales any spawned monster harder the further up the climb it sits.
	var c := cfg.duplicate()
	if bool(c.get("no_difficulty_scale", false)):
		return c
	var d := difficulty_at_z(z)
	c["move_speed"] = float(c.get("move_speed", 2.8 if is_patrol else 3.8)) * lerpf(0.85, 1.55, d)
	c["detect_radius"] = float(c.get("detect_radius", 6.0 if is_patrol else 7.8)) * lerpf(0.85, 1.45, d)
	c["patrol_radius"] = float(c.get("patrol_radius", 4.5)) * lerpf(0.9, 1.3, d)
	c["cooldown"] = float(c.get("cooldown", 2.6)) * lerpf(1.2, 0.55, d)
	c["latch_duration"] = float(c.get("latch_duration", 1.8)) * lerpf(0.8, 1.5, d)
	c["tug_force"] = float(c.get("tug_force", 34.0)) * lerpf(0.75, 1.6, d)
	c["knockback_impulse"] = float(c.get("knockback_impulse", 18.0)) * lerpf(0.75, 1.55, d)
	return c


func _scale_obstacle_cfg(cfg: Dictionary, z: float) -> Dictionary:
	var c := cfg.duplicate()
	if bool(c.get("no_difficulty_scale", false)):
		return c
	var d := difficulty_at_z(z)
	c["speed"] = float(c.get("speed", 2.4)) * lerpf(0.8, 1.65, d)
	c["knock_impulse"] = float(c.get("knock_impulse", 16.0)) * lerpf(0.8, 1.5, d)
	c["push_force"] = float(c.get("push_force", 52.0)) * lerpf(0.75, 1.6, d)
	c["burst_interval"] = float(c.get("burst_interval", 3.2)) * lerpf(1.25, 0.6, d)
	return c


func spawn_themed_biter(z: float, x_offset: float, visual: Node3D, cfg: Dictionary = {}) -> Node3D:
	z = nudge_z_clear_of_chasms(z, 5.5)
	var sp := sample_spine(z)
	var hw := float(sp["half_width"])
	var final_z := z
	var final_ox := clampf(x_offset, -hw + 1.1, hw - 1.1)
	if _blueprint != null and not bool(cfg.get("bypass_rules", false)):
		var res: Dictionary = _blueprint.try_reserve_placement(final_z, final_ox, 1.1, "biter", hw)
		if not bool(res.get("allowed", true)):
			if is_instance_valid(visual):
				visual.queue_free()
			return null
		final_z = nudge_z_clear_of_chasms(float(res["z"]), 5.5)
		final_ox = float(res["x_offset"])
		sp = sample_spine(final_z)
	var wx := float(sp["x"]) + final_ox
	var wy := sample_surface_y(wx, final_z)
	var m := ThemedMonsterScript.new() as Node3D
	var m_cfg := _scale_monster_cfg(cfg, final_z, false)
	m_cfg["behavior"] = ThemedMonsterScript.MonsterBehavior.BITER
	_hazards_root.add_child(m)
	m.setup(self, visual, Vector3(wx, wy, final_z), m_cfg)
	if is_instance_valid(_player_node):
		m.set_player(_player_node)
	_themed_monsters.append(m)
	return m


func spawn_themed_patrol(z: float, x_offset: float, visual: Node3D, cfg: Dictionary = {}) -> Node3D:
	z = nudge_z_clear_of_chasms(z, 5.5)
	var sp := sample_spine(z)
	var hw := float(sp["half_width"])
	var final_z := z
	var final_ox := clampf(x_offset, -hw + 1.3, hw - 1.3)
	if _blueprint != null and not bool(cfg.get("bypass_rules", false)):
		var res: Dictionary = _blueprint.try_reserve_placement(final_z, final_ox, 1.5, "patrol", hw)
		if not bool(res.get("allowed", true)):
			if is_instance_valid(visual):
				visual.queue_free()
			return null
		final_z = nudge_z_clear_of_chasms(float(res["z"]), 5.5)
		final_ox = float(res["x_offset"])
		sp = sample_spine(final_z)
	var wx := float(sp["x"]) + final_ox
	var wy := sample_surface_y(wx, final_z)
	var m := ThemedMonsterScript.new() as Node3D
	var m_cfg := _scale_monster_cfg(cfg, final_z, true)
	m_cfg["behavior"] = ThemedMonsterScript.MonsterBehavior.PATROL_KNOCKBACK
	_hazards_root.add_child(m)
	m.setup(self, visual, Vector3(wx, wy, final_z), m_cfg)
	if is_instance_valid(_player_node):
		m.set_player(_player_node)
	_themed_monsters.append(m)
	return m


func spawn_themed_obstacle(z: float, x_offset: float, visual: Node3D, cfg: Dictionary = {}) -> Node3D:
	z = nudge_z_clear_of_chasms(z, 5.5)
	var sp := sample_spine(z)
	var hw := float(sp["half_width"])
	var final_z := z
	var final_ox := clampf(x_offset, -hw + 1.1, hw - 1.1)
	if _blueprint != null and not bool(cfg.get("bypass_rules", false)):
		var ob_r := clampf(float(cfg.get("zone_radius", 2.4)) * 0.65, 1.1, 2.5)
		var res: Dictionary = _blueprint.try_reserve_placement(final_z, final_ox, ob_r, "obstacle", hw)
		if not bool(res.get("allowed", true)):
			if is_instance_valid(visual):
				visual.queue_free()
			return null
		final_z = nudge_z_clear_of_chasms(float(res["z"]), 5.5)
		final_ox = float(res["x_offset"])
		sp = sample_spine(final_z)
	var wx := float(sp["x"]) + final_ox
	var wy := sample_surface_y(wx, final_z)
	var ob := ThemedObstacleScript.new() as Node3D
	_hazards_root.add_child(ob)
	ob.setup(visual, Vector3(wx, wy, final_z), _scale_obstacle_cfg(cfg, final_z))
	if is_instance_valid(_player_node):
		ob.set_player(_player_node)
	_themed_obstacles.append(ob)
	return ob


func _configure_strategic_blueprint() -> void:
	var lvl_id := str(get_level_info().get("id", name)).to_lower()
	_level_tier = _infer_lifecycle_tier(lvl_id)
	_level_age_stage = 0 if _level_tier <= 1 else (1 if _level_tier <= 6 else 2)
	_blueprint = LevelGenerationRules.new()
	_blueprint.configure(lvl_id, _level_age_stage, _level_tier, total_length, path_half_width, _milestone_ts)


func _infer_lifecycle_tier(lvl_id: String) -> int:
	if lvl_id.contains("beanstalk"): return 0
	if lvl_id.contains("grassy") or lvl_id.contains("knoll"): return 1
	if lvl_id.contains("san_francisco") or lvl_id.contains("francisco"): return 2
	if lvl_id.contains("great_wall") or lvl_id.contains("wall"): return 3
	if lvl_id.contains("snowy"): return 4
	if lvl_id.contains("tokyo") or lvl_id.contains("escalator"): return 5
	if lvl_id.contains("olympus") and not lvl_id.contains("mars"): return 7
	if lvl_id.contains("mars"): return 8
	if lvl_id.contains("volcano") or lvl_id.contains("caldera"): return 9
	if lvl_id.contains("valhalla") or lvl_id.contains("cosmic"): return 10
	if lvl_id.contains("mustard") or lvl_id.contains("heaven"): return 10
	return 4


func _build_strategic_set_pieces(cfg: Dictionary) -> void:
	if _blueprint == null:
		return
	var accent: Color = cfg.get("mascot_accent", Color(1.0, 0.82, 0.24))
	var stone_col: Color = cfg.get("shoulder_color", Color(0.45, 0.44, 0.42))

	# 1. Chasm takeoff warning rims + Vitality Size-Up Elixirs (no auto-launch pads — pure skill vaulting & ledge-hooking!)
	var rim_mat := make_mat(accent, 0.25, 0.4, accent, 1.4)
	for ch in _planned_chasms:
		var z_takeoff: float = float(ch["z_start"]) + 1.2
		var z_land: float = float(ch["z_end"]) - 1.2
		for z_lip in [z_takeoff, z_land]:
			var sp := sample_spine(z_lip)
			var hw := float(sp["half_width"])
			add_beveled_box(_course_root, Vector3(float(sp["x"]), float(sp["y"]) + 0.12, z_lip), Vector3(hw * 1.85, 0.22, 0.55), rim_mat, Vector3.ZERO, 0.05, "metal")
		if bool(ch.get("needs_elixir", false)) or _level_age_stage == 2:
			var ez := nudge_z_clear_of_chasms(z_takeoff + 6.8, 5.5)
			var esp := sample_spine(ez)
			var ex := float(esp["x"])
			var ey := sample_surface_y(ex, ez)
			var elixir := LevelTerrainToys.spawn_size_elixir(_hazards_root, Vector3(ex, ey, ez), 1.72, 16.0, _player_node)
			if is_instance_valid(elixir):
				_terrain_toys.append(elixir)

	# 2. Breakable Cracked Shortcut Walls (with guaranteed Size-Up Elixir before them whenever needed!)
	var walls: Array[Dictionary] = _blueprint.plan_breakable_walls(1 if _level_age_stage == 0 else 2)
	for w in walls:
		var wz: float = nudge_z_clear_of_chasms(float(w["z"]), 5.5)
		var wsp := sample_spine(wz)
		var whw := float(wsp["half_width"])
		var w_width := (whw * 1.85) if bool(w.get("blocks_full_width", true)) else (whw * 1.05)
		var wx_off := 0.0 if bool(w.get("blocks_full_width", true)) else (-whw * 0.35)
		var wall_x := float(wsp["x"]) + wx_off
		var wall := LevelTerrainToys.spawn_breakable_wall(
			_hazards_root,
			Vector3(wall_x, sample_surface_y(wall_x, wz), wz),
			w_width,
			3.8,
			stone_col,
			accent,
			_player_node
		)
		if is_instance_valid(wall):
			_terrain_toys.append(wall)
		if bool(w.get("needs_elixir", false)):
			var ez: float = nudge_z_clear_of_chasms(float(w.get("elixir_z", wz + 8.5)), 5.5)
			var esp := sample_spine(ez)
			var ex := float(esp["x"])
			var ey := sample_surface_y(ex, ez)
			var elixir := LevelTerrainToys.spawn_size_elixir(_hazards_root, Vector3(ex, ey, ez), 1.72, 16.0, _player_node)
			if is_instance_valid(elixir):
				_terrain_toys.append(elixir)

	# 3. Strategic "Wank It" Size-Down pickups before Squeeze Gauntlet sections (Adult & Old)!
	if _level_age_stage != 0 and _blueprint != null:
		var secs: Array = _blueprint.get("_sections") if _blueprint.get("_sections") != null else []
		for sec in secs:
			if int(sec.get("archetype", -1)) == LevelGenerationRules.SectionArchetype.SQUEEZE_GAUNTLET:
				var wz := float(sec.get("z_start", -50.0)) - 10.0
				spawn_wank_it(wz, 0.0)


func spawn_ed_pill(z: float, x_offset: float = 0.0, target_scale: float = 1.72, duration: float = 16.0) -> Node3D:
	## Places a glowing 3D "ED Pill" (Size-Up) pickup grounded cleanly on the hill.
	if _level_age_stage == 0:
		return null
	z = nudge_z_clear_of_chasms(z, 5.5)
	var sp := sample_spine(z)
	var hw := float(sp["half_width"])
	var ox := clampf(x_offset, -hw + 1.2, hw - 1.2)
	var wx := float(sp["x"]) + ox
	var wy := sample_surface_y(wx, z)
	var pill := LevelTerrainToys.spawn_size_elixir(_hazards_root, Vector3(wx, wy, z), target_scale, duration, _player_node)
	if is_instance_valid(pill):
		_terrain_toys.append(pill)
	return pill


func spawn_wank_it(z: float, x_offset: float = 0.0, target_scale: float = 0.48, duration: float = 14.0) -> Node3D:
	## Places a glowing 3D "Wank It" (Size-Down open hand) pickup grounded cleanly on the hill.
	if _level_age_stage == 0:
		return null
	z = nudge_z_clear_of_chasms(z, 5.5)
	var sp := sample_spine(z)
	var hw := float(sp["half_width"])
	var ox := clampf(x_offset, -hw + 1.2, hw - 1.2)
	var wx := float(sp["x"]) + ox
	var wy := sample_surface_y(wx, z)
	var hand := LevelTerrainToys.spawn_size_down_elixir(_hazards_root, Vector3(wx, wy, z), target_scale, duration, _player_node)
	if is_instance_valid(hand):
		_terrain_toys.append(hand)
	return hand


func scatter_grounded_details(parent: Node3D, cfg: Dictionary = {}) -> void:
	## Scatters dense, theme-matched 3D ground details (rocks, tufts, crystals, debris)
	## via MultiMeshInstance3D — every single instance grounded via sample_surface_y().
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.get("seed", 1337))

	var rock_count := int(cfg.get("rock_count", 160))
	var tuft_count := int(cfg.get("tuft_count", 180))
	var rock_color: Color = cfg.get("rock_color", Color(0.45, 0.42, 0.38))
	var tuft_color: Color = cfg.get("tuft_color", Color(0.28, 0.48, 0.22))
	var tuft_emission: Color = cfg.get("tuft_emission", Color.BLACK)
	var tuft_emission_energy: float = float(cfg.get("tuft_emission_energy", 0.0))
	var rock_scale_range: Vector2 = cfg.get("rock_scale", Vector2(0.35, 1.25))
	var tuft_scale_range: Vector2 = cfg.get("tuft_scale", Vector2(0.45, 1.35))

	if rock_count > 0:
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 0.42
		rock_mesh.height = 0.62
		rock_mesh.radial_segments = 7
		rock_mesh.rings = 4
		rock_mesh.material = make_mat(rock_color, 0.88, 0.05)

		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = rock_mesh
		mm.instance_count = rock_count

		for i in range(rock_count):
			var t := rng.randf_range(0.02, 0.98)
			var z := Z_START - t * total_length
			var sp := sample_spine(z)
			var side := 1.0 if (i % 2 == 0) else -1.0
			var off_x := side * rng.randf_range(path_half_width + 0.4, path_half_width + 16.0)
			var wx := float(sp["x"]) + off_x
			var wy := sample_surface_y(wx, z) - 0.14
			var sc := rng.randf_range(rock_scale_range.x, rock_scale_range.y)
			var basis := Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0.0, TAU), rng.randf_range(-0.3, 0.3)))
			basis = basis.scaled(Vector3(sc * rng.randf_range(0.8, 1.4), sc * rng.randf_range(0.55, 1.05), sc * rng.randf_range(0.8, 1.4)))
			mm.set_instance_transform(i, Transform3D(basis, Vector3(wx, wy, z)))

		var mmi := MultiMeshInstance3D.new()
		mmi.name = "GroundedDetailRocks"
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mmi)

	if tuft_count > 0:
		var tuft_mesh := PrismMesh.new()
		tuft_mesh.size = Vector3(0.42, 0.72, 0.36)
		tuft_mesh.material = make_mat(tuft_color, 0.78, 0.04, tuft_emission, tuft_emission_energy)

		var mm2 := MultiMesh.new()
		mm2.transform_format = MultiMesh.TRANSFORM_3D
		mm2.mesh = tuft_mesh
		mm2.instance_count = tuft_count

		for j in range(tuft_count):
			var t2 := rng.randf_range(0.01, 0.99)
			var z2 := Z_START - t2 * total_length
			var sp2 := sample_spine(z2)
			var side2 := 1.0 if (j % 2 == 0) else -1.0
			var off_x2 := side2 * rng.randf_range(path_half_width + 0.2, path_half_width + 14.5)
			var wx2 := float(sp2["x"]) + off_x2
			var wy2 := sample_surface_y(wx2, z2) + 0.12
			var sc2 := rng.randf_range(tuft_scale_range.x, tuft_scale_range.y)
			var basis2 := Basis.from_euler(Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(0.0, TAU), rng.randf_range(-0.18, 0.18)))
			basis2 = basis2.scaled(Vector3(sc2, sc2 * rng.randf_range(0.7, 1.45), sc2))
			mm2.set_instance_transform(j, Transform3D(basis2, Vector3(wx2, wy2, z2)))

		var mmi2 := MultiMeshInstance3D.new()
		mmi2.name = "GroundedDetailTufts"
		mmi2.multimesh = mm2
		mmi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mmi2)


func spawn_rolling_boulder_spawner(z: float, interval: float = 5.2, max_boulders: int = 3) -> Node3D:
	var sp := sample_spine(z)
	var spawner := BOULDER_SPAWNER_SCENE.instantiate() as Node3D
	if spawner == null:
		return null
	spawner.position = Vector3(float(sp["x"]), float(sp["y"]) + 1.4, z + 0.6)
	if "spawn_interval" in spawner:
		spawner.spawn_interval = interval
	if "spawn_width" in spawner:
		spawner.spawn_width = float(sp["half_width"]) * 1.15
	if "max_active_boulders" in spawner:
		spawner.max_active_boulders = max_boulders
	_hazards_root.add_child(spawner)
	return spawner


func spawn_slip_zone(_z: float, _slide_force: float = 26.0) -> Node3D:
	# Blue slip/ice rectangles are disabled across all levels.
	return null


const SkyboxLoader = preload("res://scenes/scenery/skybox_loader.gd")


func apply_sky_environment(world_env: WorldEnvironment, sun: DirectionalLight3D, cfg: Dictionary) -> void:
	if _level_env == null:
		var sky: Sky = null
		var skybox_dir: String = str(cfg.get("skybox_dir", ""))
		if not skybox_dir.is_empty():
			sky = SkyboxLoader.build_layered_sky(skybox_dir, cfg)

		var using_cubemap := sky != null
		if sky == null:
			var sky_mat := ProceduralSkyMaterial.new()
			sky_mat.sky_top_color = cfg.get("sky_top", Color(0.18, 0.45, 0.85))
			sky_mat.sky_horizon_color = cfg.get("sky_horizon", Color(0.68, 0.82, 0.94))
			sky_mat.ground_bottom_color = cfg.get("ground_bottom", Color(0.18, 0.22, 0.20))
			sky_mat.ground_horizon_color = cfg.get("ground_horizon", Color(0.48, 0.56, 0.58))
			sky_mat.sun_angle_max = float(cfg.get("sun_angle_max", 22.0))
			sky_mat.energy_multiplier = float(cfg.get("sky_energy", 1.1))
			sky = Sky.new()
			sky.sky_material = sky_mat

		var env := Environment.new()
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.sky_rotation = Vector3(
			deg_to_rad(float(cfg.get("sky_pitch_deg", 0.0))),
			deg_to_rad(float(cfg.get("sky_yaw_deg", 0.0))),
			0.0
		)
		if using_cubemap:
			env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
			env.ambient_light_sky_contribution = float(cfg.get("ambient_sky_contrib", 0.82))
			env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		else:
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = cfg.get("ambient_color", Color(0.55, 0.62, 0.72))
		env.ambient_light_energy = float(cfg.get("ambient_energy", 0.65))
		env.tonemap_mode = Environment.TONE_MAPPER_ACES
		env.tonemap_exposure = float(cfg.get("tonemap_exposure", 1.06))
		env.tonemap_white = float(cfg.get("tonemap_white", 6.0))
		env.ssao_enabled = bool(cfg.get("ssao_enabled", true))
		env.ssao_intensity = float(cfg.get("ssao_intensity", 1.95))
		env.ssao_radius = float(cfg.get("ssao_radius", 1.35))
		env.fog_enabled = bool(cfg.get("fog_enabled", true))
		env.fog_mode = Environment.FOG_MODE_DEPTH if using_cubemap else Environment.FOG_MODE_EXPONENTIAL
		env.fog_light_color = cfg.get("fog_color", Color(0.66, 0.76, 0.86))
		env.fog_light_energy = float(cfg.get("fog_light_energy", 1.05))
		env.fog_density = float(cfg.get("fog_density", 0.0022))
		env.fog_depth_begin = float(cfg.get("fog_depth_begin", 55.0))
		env.fog_depth_end = float(cfg.get("fog_depth_end", 620.0))
		env.fog_sky_affect = 0.0 if using_cubemap else 1.0
		env.fog_aerial_perspective = float(cfg.get("fog_aerial", 0.35))
		env.glow_enabled = bool(cfg.get("glow_enabled", true))
		env.glow_intensity = float(cfg.get("glow_intensity", 0.72))
		env.glow_strength = float(cfg.get("glow_strength", 0.95))
		env.glow_bloom = float(cfg.get("glow_bloom", 0.26))
		env.glow_hdr_threshold = float(cfg.get("glow_hdr_threshold", 0.88))
		env.adjustment_enabled = bool(cfg.get("adjustment_enabled", true))
		env.adjustment_brightness = float(cfg.get("adjustment_brightness", 1.01))
		env.adjustment_contrast = float(cfg.get("adjustment_contrast", 1.18))
		env.adjustment_saturation = float(cfg.get("adjustment_saturation", 1.18))
		_level_env = env

	if world_env != null:
		world_env.environment = _level_env

	if sun != null:
		sun.light_color = cfg.get("sun_color", Color(1.0, 0.95, 0.86))
		sun.light_energy = float(cfg.get("sun_energy", 1.35))
		sun.shadow_enabled = true
		sun.shadow_blur = float(cfg.get("sun_shadow_blur", 1.35))
		sun.shadow_bias = float(cfg.get("sun_shadow_bias", 0.03))
		sun.rotation_degrees = cfg.get("sun_rot_deg", Vector3(-38.0, 28.0, 0.0))

	if bool(cfg.get("blur_below_horizon", true)):
		_ensure_ground_mist_particles(cfg)


const GROUND_MIST_SEA_SHADER := preload("res://scenes/scenery/ground_mist_sea.gdshader")


func _ensure_ground_mist_particles(cfg: Dictionary) -> void:
	if get_node_or_null("GroundMistSeaRoot") != null:
		return
	var mist_root := Node3D.new()
	mist_root.name = "GroundMistSeaRoot"
	add_child(mist_root)

	var mist_col: Color = cfg.get("ground_mist_color", cfg.get("fog_color", Color(0.75, 0.82, 0.88)))
	var lit_col: Color = mist_col.lerp(Color(1.0, 0.98, 0.95), 0.32)
	var shadow_col: Color = mist_col.darkened(0.36)

	# 1. Upper 4-slice parallax volumetric cloud-mist deck at y = -7.2 (zero JPEG cutouts, soft proximity fade!).
	var upper_mesh := PlaneMesh.new()
	upper_mesh.size = Vector2(1200.0, 1200.0)
	upper_mesh.subdivide_width = 56
	upper_mesh.subdivide_depth = 56
	var upper_mat := ShaderMaterial.new()
	upper_mat.shader = GROUND_MIST_SEA_SHADER
	upper_mat.set_shader_parameter("mist_color_lit", lit_col)
	upper_mat.set_shader_parameter("mist_color_shadow", shadow_col)
	upper_mat.set_shader_parameter("mist_opacity", 0.82)
	upper_mat.set_shader_parameter("mist_scale", 0.012)
	upper_mat.set_shader_parameter("mist_speed", 0.018)
	upper_mat.set_shader_parameter("wave_height", 1.15)
	upper_mat.set_shader_parameter("parallax_depth", 7.0)
	upper_mat.set_shader_parameter("proximity_fade_distance", 20.0)
	upper_mat.set_shader_parameter("start_clear_radius", 14.0)
	var upper_sea := MeshInstance3D.new()
	upper_sea.name = "GroundMistUpperDeck"
	upper_sea.mesh = upper_mesh
	upper_sea.material_override = upper_mat
	upper_sea.position = Vector3(0.0, -7.2, -220.0)
	upper_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(upper_sea)

	# 2. Deeper counter-flowing volumetric mist sea at y = -15.5 for rich abyssal depth.
	var lower_mesh := PlaneMesh.new()
	lower_mesh.size = Vector2(1240.0, 1240.0)
	lower_mesh.subdivide_width = 36
	lower_mesh.subdivide_depth = 36
	var lower_mat := ShaderMaterial.new()
	lower_mat.shader = GROUND_MIST_SEA_SHADER
	lower_mat.set_shader_parameter("mist_color_lit", mist_col)
	lower_mat.set_shader_parameter("mist_color_shadow", shadow_col.darkened(0.26))
	lower_mat.set_shader_parameter("mist_opacity", 0.94)
	lower_mat.set_shader_parameter("mist_scale", 0.008)
	lower_mat.set_shader_parameter("mist_speed", -0.011)
	lower_mat.set_shader_parameter("wave_height", 1.55)
	lower_mat.set_shader_parameter("parallax_depth", 9.0)
	lower_mat.set_shader_parameter("proximity_fade_distance", 16.0)
	lower_mat.set_shader_parameter("start_clear_radius", 6.0)
	var lower_sea := MeshInstance3D.new()
	lower_sea.name = "GroundMistLowerDeck"
	lower_sea.mesh = lower_mesh
	lower_sea.material_override = lower_mat
	lower_sea.position = Vector3(0.0, -15.5, -220.0)
	lower_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(lower_sea)


func make_mat(
	color: Color,
	roughness: float = 0.85,
	metallic: float = 0.0,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	alpha: float = 1.0
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	m.roughness = roughness
	m.metallic = metallic
	if emission_energy > 0.001:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func add_box(
	parent: Node3D,
	pos: Vector3,
	box_size: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	with_collision: bool = false
) -> Node3D:
	var bm := BoxMesh.new()
	bm.size = box_size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat
	if not with_collision:
		mi.position = pos
		mi.rotation_degrees = rot_deg
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		return mi

	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = rot_deg
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = _phys_ground
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = box_size
	col.shape = sh
	body.add_child(col)
	body.add_child(mi)
	parent.add_child(body)
	return body


func add_cylinder(
	parent: Node3D,
	pos: Vector3,
	top_r: float,
	bot_r: float,
	height: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	with_collision: bool = false
) -> Node3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = height
	cm.radial_segments = 24
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	if not with_collision:
		mi.position = pos
		mi.rotation_degrees = rot_deg
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		return mi

	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = rot_deg
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = _phys_ground
	var col := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = maxf(top_r, bot_r)
	sh.height = height
	col.shape = sh
	body.add_child(col)
	body.add_child(mi)
	parent.add_child(body)
	return body


func add_sphere(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	mat: Material,
	scale_vec: Vector3 = Vector3.ONE,
	with_collision: bool = false
) -> Node3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 24
	sm.rings = 14
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = mat
	mi.scale = scale_vec
	if not with_collision:
		mi.position = pos
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		return mi

	var body := StaticBody3D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = _phys_ground
	var col := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = radius * maxf(scale_vec.x, maxf(scale_vec.y, scale_vec.z))
	col.shape = sh
	body.add_child(col)
	body.add_child(mi)
	parent.add_child(body)
	return body


func add_capsule(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	height: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	cm.radial_segments = 20
	cm.rings = 10
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func add_prism(
	parent: Node3D,
	pos: Vector3,
	size: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var pm := PrismMesh.new()
	pm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


# --- High-Poly Sculptural Mesh Helpers (UV-ready for upcoming PBR Texture Pass) ---

func _spawn_kit_mesh(
	parent: Node3D,
	mesh: Mesh,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not pbr_role.is_empty():
		mi.set_meta("pbr_role", pbr_role)
	parent.add_child(mi)
	return mi


func add_beveled_box(
	parent: Node3D,
	pos: Vector3,
	box_size: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	bevel: float = 0.09,
	pbr_role: String = ""
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_beveled_box(box_size, bevel), pos, mat, rot_deg, pbr_role)


func add_sculpted_rock(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	mat: Material,
	seed_val: int = 1,
	stretch: Vector3 = Vector3.ONE,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "rock"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_sculpted_rock(radius, seed_val, stretch), pos, mat, rot_deg, pbr_role)


func add_fluted_column(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	height: float,
	mat: Material,
	flutes: int = 12,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "stone"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_fluted_column(radius, height, flutes), pos, mat, rot_deg, pbr_role)


func add_curved_arch(
	parent: Node3D,
	pos: Vector3,
	span: float,
	rise: float,
	thickness: float,
	depth: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "stone"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_curved_arch(span, rise, thickness, depth), pos, mat, rot_deg, pbr_role)


func add_sculpted_canopy(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	mat: Material,
	seed_val: int = 1,
	stretch: Vector3 = Vector3(1.12, 0.86, 1.12),
	pbr_role: String = "foliage"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_sculpted_canopy(radius, seed_val, stretch), pos, mat, Vector3.ZERO, pbr_role)


func add_pine_tier(
	parent: Node3D,
	pos: Vector3,
	top_r: float,
	bot_r: float,
	height: float,
	mat: Material,
	lobes: int = 9,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "foliage"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_scalloped_pine_tier(top_r, bot_r, height, lobes), pos, mat, rot_deg, pbr_role)


func add_ornate_dome(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	height: float,
	mat: Material,
	ribs: int = 12,
	pbr_role: String = "metal"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_ornate_dome(radius, height, ribs), pos, mat, Vector3.ZERO, pbr_role)


func add_curved_eave(
	parent: Node3D,
	pos: Vector3,
	width: float,
	depth: float,
	height: float,
	mat: Material,
	upturn: float = 0.42,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "roof"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_curved_roof_eave(width, depth, height, upturn), pos, mat, rot_deg, pbr_role)


func add_torus(
	parent: Node3D,
	pos: Vector3,
	major_r: float,
	minor_r: float,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "metal"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_torus(major_r, minor_r), pos, mat, rot_deg, pbr_role)


func add_horn(
	parent: Node3D,
	pos: Vector3,
	base_r: float,
	length: float,
	mat: Material,
	curve: float = 0.35,
	rot_deg: Vector3 = Vector3.ZERO,
	pbr_role: String = "organic"
) -> MeshInstance3D:
	return _spawn_kit_mesh(parent, HighPolyMeshKit.make_horn(base_r, length, curve), pos, mat, rot_deg, pbr_role)
