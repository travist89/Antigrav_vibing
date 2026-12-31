extends Node3D

## Base class for 3D Sculpted World levels in Broken Leg Sisyphus (Godot 4.6.1).
## Drop-in compatible with level_manager.gd, main.gd, milestone_mascot.gd,
## themed_level_monster.gd, and title_screen.gd — built on arbitrary 3D sculpted
## terrain segments, sheer cliffs, terrace plateaus, and volume/abyss death detection
## (never falsely killing players on switchbacks, wide plazas, or +1 Life side spurs).

signal player_reached_summit()
signal player_left_main_path(reason: String)
signal milestone_reached(milestone_index: int, title: String, mascot_name: String, message: String)
signal persona_checkpoint_triggered(persona: Dictionary)

const FUNNY_SIGN_SCENE := preload("res://scenes/obstacles/funny_sign.tscn")
const BOULDER_SPAWNER_SCENE := preload("res://scenes/obstacles/rolling_boulder_spawner.tscn")
const MilestoneMascotScript := preload("res://scenes/levels/milestone_mascot.gd")
const LevelAmbianceFxScript := preload("res://scenes/levels/level_ambiance_fx.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PersonaCatalog := preload("res://scenes/personas/persona_catalog.gd")
const PersonaModelBuilder := preload("res://scenes/personas/persona_model_builder.gd")
const LevelGenerationRules := preload("res://scenes/levels/level_generation_rules.gd")
const LevelTerrainToys := preload("res://scenes/levels/level_terrain_toys.gd")
const WorldTerrainBuilder := preload("res://scenes/levels/world_terrain_builder.gd")
const SkyboxLoader := preload("res://scenes/scenery/skybox_loader.gd")
const GROUND_MIST_SEA_SHADER := preload("res://scenes/scenery/ground_mist_sea.gdshader")

@export_group("Sculpted Level Tuning")
@export var total_length: float = 420.0
@export var total_height: float = 150.0
@export var ground_friction: float = 0.88
@export var enable_off_path_death: bool = true
@export var fall_below_path_margin: float = 16.0
@export var oob_ground_debounce: float = 0.16
@export var off_path_death_reason: String = "TUMBLED INTO THE ABYSS! BACK TO THE DUAT!"

var _player_node: Node3D = null
var _course_root: Node3D = null
var _props_root: Node3D = null
var _hazards_root: Node3D = null
var _ambiance_root: Node3D = null
var _phys_ground: PhysicsMaterial = null
var _level_env: Environment = null

var _mascots: Array[Node3D] = []
var _themed_monsters: Array[Node3D] = []
var _themed_obstacles: Array[Node3D] = []
var _terrain_toys: Array[Node3D] = []
var _moving_platforms: Array[Node3D] = []
var _grab_points: Array[Node3D] = []
var _one_ups: Array[Node3D] = []
var _wheelbarrows: Array[Node3D] = []

var _safe_zone_boxes: Array[AABB] = []
var _abyss_kill_boxes: Array[AABB] = []
var _abyss_floor_y: float = -28.0
var _mountain_data: RefCounted = null
var _registered_waypoints: Array[Dictionary] = []
var _registered_terraces: Array[Dictionary] = []
var _milestone_records: Array[Dictionary] = []

var _level_tier: int = 2
var _level_age_stage: int = 1
var _summit_pos: Vector3 = Vector3(0.0, 120.0, -360.0)
var _summit_emitted: bool = false
var _off_path_emitted: bool = false
var _off_path_grace: float = 0.65
var _oob_ground_timer: float = 0.0


func _ready() -> void:
	_ensure_containers()
	_infer_tier_and_age()
	if _player_node == null and get_parent() != null:
		var cand := get_parent().get_node_or_null("BrokenLegPlayer")
		if cand is Node3D:
			_player_node = cand as Node3D
	_build_level()
	_sync_all_jolt_body_transforms()


func _sync_all_jolt_body_transforms() -> void:
	## Prevents Jolt Physics frame-0 kinematic sweep sky-launches (500 m/s from origin)
	## whenever obstacles/platforms call add_child() before setup() positions them.
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Node3D:
			(n as Node3D).force_update_transform()
		if n is AnimatableBody3D:
			var ab := n as AnimatableBody3D
			var rid := ab.get_rid()
			if rid.is_valid():
				var xf := ab.global_transform
				PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
				PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		elif n is StaticBody3D:
			var sb := n as StaticBody3D
			var rid := sb.get_rid()
			if rid.is_valid():
				PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, sb.global_transform)
		for c in n.get_children():
			stack.append(c)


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


func _infer_tier_and_age() -> void:
	var lvl_id := str(get_level_info().get("id", name)).to_lower()
	if lvl_id.contains("beanstalk"):
		_level_tier = 0
	elif lvl_id.contains("grassy") or lvl_id.contains("knoll"):
		_level_tier = 1
	elif lvl_id.contains("san_francisco") or lvl_id.contains("francisco"):
		_level_tier = 2
	elif lvl_id.contains("great_wall") or lvl_id.contains("wall"):
		_level_tier = 3
	elif lvl_id.contains("snowy"):
		_level_tier = 4
	elif lvl_id.contains("tokyo") or lvl_id.contains("escalator"):
		_level_tier = 5
	elif lvl_id.contains("olympus") and not lvl_id.contains("mars"):
		_level_tier = 7
	elif lvl_id.contains("mars"):
		_level_tier = 8
	elif lvl_id.contains("volcano") or lvl_id.contains("caldera"):
		_level_tier = 9
	elif lvl_id.contains("valhalla") or lvl_id.contains("cosmic") or lvl_id.contains("mustard") or lvl_id.contains("heaven"):
		_level_tier = 10
	else:
		_level_tier = 4
	_level_age_stage = 0 if _level_tier <= 1 else (1 if _level_tier <= 6 else 2)


## Override in subclasses to build the sculpted 3D world!
func _build_level() -> void:
	pass


## Override in subclasses to return metadata for LevelManager & Debug UI.
static func get_level_info() -> Dictionary:
	return {
		"id": "sculpted_base",
		"name": "Sculpted Sisyphus World",
		"subtitle": "A hand-sculpted 3D uphill struggle.",
		"mascot_name": "Guide",
		"length_m": 420,
		"height_m": 150,
	}


## Override in subclasses to configure sky, fog, lighting, and low mist sea.
func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {})


# --- Public API Matching SisyphusLevelBase 100% ---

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
	for gp in _grab_points:
		if is_instance_valid(gp) and gp.has_method("set_player"):
			gp.call("set_player", player_node)
	for up in _one_ups:
		if is_instance_valid(up) and up.has_method("set_player"):
			up.call("set_player", player_node)
	if is_instance_valid(_ambiance_root) and _ambiance_root.has_method("set_player"):
		_ambiance_root.set_player(player_node)


func reset_course_state_preserve_checkpoints() -> void:
	reset_course_state(true)


func reset_course_state(preserve_visited_mascots: bool = false) -> void:
	_summit_emitted = false
	_off_path_emitted = false
	_off_path_grace = 0.65
	_oob_ground_timer = 0.0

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

	if not preserve_visited_mascots:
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
	for gp in _grab_points:
		if is_instance_valid(gp) and gp.has_method("reset_grab_point"):
			gp.call("reset_grab_point")
	for up in _one_ups:
		if is_instance_valid(up) and up.has_method("reset_pickup"):
			up.call("reset_pickup")


func get_milestone_positions() -> Array[Dictionary]:
	return _milestone_records.duplicate(true)


func get_summit_position() -> Vector3:
	return _summit_pos


func difficulty_at_z(z: float) -> float:
	var t := clampf((-5.0 - z) / maxf(1.0, total_length), 0.0, 1.0)
	return LevelGenerationRules.compute_difficulty(_level_tier, t)


## Returns exact mountain heightfield Y immediately when _mountain_data is active
## (even on frame 0 before physics raycasts are ready), otherwise raycasts downward
## onto layer 1 terrain/geometry with registered terrace/waypoint fallback.
func sample_ground_y(world_pos: Vector3, max_up: float = 12.0, max_down: float = 80.0) -> float:
	if _mountain_data != null and _mountain_data.has_method("eval_y"):
		return float(_mountain_data.call("eval_y", world_pos.x, world_pos.z))
	if is_inside_tree() and get_world_3d() != null:
		var space := get_world_3d().direct_space_state
		if space != null:
			var ray_from := Vector3(world_pos.x, world_pos.y + max_up, world_pos.z)
			var ray_to := Vector3(world_pos.x, world_pos.y - max_down, world_pos.z)
			var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
			query.collide_with_areas = false
			query.collide_with_bodies = true
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				return float((hit["position"] as Vector3).y)
	return _fallback_height_at_xz(world_pos.x, world_pos.z, world_pos.y)


## Compatibility wrapper matching SisyphusLevelBase.sample_surface_y(x, z).
func sample_surface_y(x: float, z: float) -> float:
	if _mountain_data != null and _mountain_data.has_method("eval_y"):
		return float(_mountain_data.call("eval_y", x, z))
	var est_y := _fallback_height_at_xz(x, z, 0.0)
	return sample_ground_y(Vector3(x, est_y, z), 14.0, 80.0)


## Compatibility helper for title_screen.gd / main.gd / tools that query spine at Z.
func sample_spine(z: float) -> Dictionary:
	var best_pos := Vector3(0.0, 0.0, z)
	var best_hw := 6.0
	var best_fwd := Vector3.FORWARD
	var best_right := Vector3.RIGHT
	var best_norm := Vector3.UP
	var best_dz := INF

	for wp in _registered_waypoints:
		var p: Vector3 = wp["pos"]
		var dz := absf(p.z - z)
		if dz < best_dz:
			best_dz = dz
			best_pos = p
			best_hw = float(wp.get("half_width", 6.0))
			best_fwd = wp.get("forward", Vector3.FORWARD)
			best_right = wp.get("right", Vector3.RIGHT)
			best_norm = wp.get("normal", Vector3.UP)

	var t := clampf((-5.0 - z) / maxf(1.0, total_length), 0.0, 1.0)
	var slope := asin(clampf(best_fwd.y, -0.99, 0.99))
	return {
		"x": best_pos.x,
		"y": best_pos.y,
		"z": z,
		"slope_rad": slope,
		"half_width": best_hw,
		"progress": t,
		"normal": best_norm,
		"forward": best_fwd,
		"right": best_right,
	}


func _fallback_height_at_xz(x: float, z: float, default_y: float = 0.0) -> float:
	if _mountain_data != null and _mountain_data.has_method("eval_y"):
		return float(_mountain_data.call("eval_y", x, z))
	# Start Plaza flat zone
	if absf(x) <= 9.5 and absf(z) <= 8.5:
		return 0.0

	# Check registered terraces first (exact flat deck height inside radius).
	for ter in _registered_terraces:
		var c: Vector3 = ter["center"]
		var rx := maxf(0.5, float(ter["radius_x"]))
		var rz := maxf(0.5, float(ter["radius_z"]))
		var dx := (x - c.x) / rx
		var dz := (z - c.z) / rz
		if dx * dx + dz * dz <= 1.05:
			return c.y

	# Nearest registered centerline waypoint in XZ.
	var best_d2 := INF
	var best_y := default_y
	for wp in _registered_waypoints:
		var p: Vector3 = wp["pos"]
		var dx := x - p.x
		var dz := z - p.z
		var d2 := dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best_y = p.y
	return best_y


# --- Registration Helpers ---

func register_moving_platform(p: Node3D) -> Node3D:
	if is_instance_valid(p):
		_moving_platforms.append(p)
		if is_instance_valid(_player_node) and p.has_method("set_player"):
			p.call("set_player", _player_node)
	return p


func register_grab_point(gp: Node3D) -> Node3D:
	if is_instance_valid(gp):
		_grab_points.append(gp)
		if is_instance_valid(_player_node) and gp.has_method("set_player"):
			gp.call("set_player", _player_node)
	return gp


func register_one_up(pickup: Node3D) -> Node3D:
	if is_instance_valid(pickup):
		_one_ups.append(pickup)
		if is_instance_valid(_player_node) and pickup.has_method("set_player"):
			pickup.call("set_player", _player_node)
	return pickup


func register_monster(m: Node3D) -> Node3D:
	if is_instance_valid(m):
		_themed_monsters.append(m)
		if is_instance_valid(_player_node) and m.has_method("set_player"):
			m.call("set_player", _player_node)
	return m


func register_obstacle(o: Node3D) -> Node3D:
	if is_instance_valid(o):
		_themed_obstacles.append(o)
		if is_instance_valid(_player_node) and o.has_method("set_player"):
			o.call("set_player", _player_node)
	return o


func register_terrain_toy(toy: Node3D) -> Node3D:
	if is_instance_valid(toy):
		_terrain_toys.append(toy)
		if is_instance_valid(_player_node) and toy.has_method("set_player"):
			toy.call("set_player", _player_node)
	return toy


func add_safe_zone_box(aabb: AABB) -> void:
	_safe_zone_boxes.append(aabb)


func set_abyss_floor_y(y: float) -> void:
	_abyss_floor_y = y


func add_abyss_kill_box(aabb: AABB) -> void:
	_abyss_kill_boxes.append(aabb)


func register_terrace(center: Vector3, radius_x: float, radius_z: float) -> void:
	_registered_terraces.append({
		"center": center,
		"radius_x": radius_x,
		"radius_z": radius_z,
	})


func register_waypoints(samples: Array) -> void:
	for s in samples:
		if s is Dictionary and s.has("pos"):
			_registered_waypoints.append(s)


# --- Volume & Abyss-Floor Death Detection ---

func _physics_process(delta: float) -> void:
	if not enable_off_path_death:
		return
	if _player_node == null or not is_instance_valid(_player_node):
		return
	if _player_node.has_method("get_player_state") and int(_player_node.get_player_state()) != 0:
		_off_path_emitted = false
		_oob_ground_timer = 0.0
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

	# 1. Hard global abyss floor check.
	if p.y < _abyss_floor_y:
		_trigger_off_path_death()
		return

	# 2. Explicit abyss kill volumes (e.g. deep chasm shafts or lava pits).
	for kill_box in _abyss_kill_boxes:
		if kill_box.has_point(p):
			_trigger_off_path_death()
			return

	# 3. Strict Entire-Body Ground-Touch Out-of-Bounds Death
	#    (flying/swinging/ziplining over bounds or keeping ANY body part inside bounds is 100% legal!).
	if _mountain_data != null and _mountain_data.has_method("is_point_inside_bounds"):
		var is_airborne := (torso is RigidBody3D and absf((torso as RigidBody3D).linear_velocity.y) > 6.5)
		if is_airborne:
			_oob_ground_timer = 0.0
		else:
			var parts := _get_active_player_body_parts()
			var all_parts_oob := not parts.is_empty()
			var any_part_touching_ground := false
			for part in parts:
				var pp := part.global_position
				if not pp.is_finite():
					all_parts_oob = false
					break
				if bool(_mountain_data.call("is_point_inside_bounds", pp.x, pp.z, 0.25)) or _is_xz_inside_safe_platform_or_zone(pp):
					all_parts_oob = false
					break
				var gy := float(_mountain_data.call("eval_y", pp.x, pp.z))
				if pp.y <= gy + 1.05:
					any_part_touching_ground = true
			if all_parts_oob and any_part_touching_ground:
				_oob_ground_timer += delta
				if _oob_ground_timer >= oob_ground_debounce:
					_trigger_off_path_death("OUT OF BOUNDS! STAY INSIDE THE LIGHT BEAMS!")
					return
			else:
				_oob_ground_timer = 0.0

	# 4. Safe zones, moving platforms, and grab points protect the player from relative-drop checks.
	if _is_point_protected(p):
		return

	# 5. Relative drop check: only kills if player has fallen > fall_below_path_margin (16m)
	#    below the nearest registered waypoint or terrace!
	var nearest_y := _nearest_anchor_y(p)
	if nearest_y > -9999.0 and p.y < nearest_y - fall_below_path_margin:
		_trigger_off_path_death()


func _get_active_player_body_parts() -> Array[Node3D]:
	var parts: Array[Node3D] = []
	if _player_node == null or not is_instance_valid(_player_node):
		return parts
	var torso := _player_node.get_node_or_null("Torso") as Node3D
	if is_instance_valid(torso):
		parts.append(torso)
	for leg_name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		var part := _player_node.get_node_or_null(leg_name) as Node3D
		if is_instance_valid(part) and part.is_visible_in_tree():
			parts.append(part)
	return parts


func _is_on_any_moving_platform(p: Vector3) -> bool:
	for plat in _moving_platforms:
		if is_instance_valid(plat) and plat.has_method("is_point_safe") and bool(plat.call("is_point_safe", p)):
			return true
	return false


func _is_xz_inside_safe_platform_or_zone(p: Vector3) -> bool:
	# Honor any terraces registered directly on the level (e.g. cliff/custom decks) with +0.25m margin.
	for ter in _registered_terraces:
		var c: Vector3 = ter["center"]
		var rx := maxf(0.5, float(ter["radius_x"]) + 0.25)
		var rz := maxf(0.5, float(ter["radius_z"]) + 0.25)
		var dx_n := (p.x - c.x) / rx
		if absf(dx_n) > 1.0:
			continue
		var dz_n := (p.z - c.z) / rz
		if absf(dz_n) > 1.0:
			continue
		if dx_n * dx_n + dz_n * dz_n <= 1.0:
			return true
	if _is_on_any_moving_platform(p):
		return true
	for box in _safe_zone_boxes:
		if box.has_point(p):
			return true
	return false


func _is_point_protected(p: Vector3) -> bool:
	for box in _safe_zone_boxes:
		if box.has_point(p):
			return true
	if _is_on_any_moving_platform(p):
		return true
	for gp in _grab_points:
		if not is_instance_valid(gp):
			continue
		if gp.has_method("is_point_safe") and bool(gp.call("is_point_safe", p)):
			return true
		if gp.global_position.distance_squared_to(p) <= 22.0:
			return true
	return false


func _nearest_anchor_y(p: Vector3) -> float:
	var best_d2 := INF
	var best_y := -10000.0
	for wp in _registered_waypoints:
		var wp_pos: Vector3 = wp["pos"]
		var dx := p.x - wp_pos.x
		var dz := p.z - wp_pos.z
		var d2 := dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best_y = wp_pos.y
	for ter in _registered_terraces:
		var c: Vector3 = ter["center"]
		var dx := p.x - c.x
		var dz := p.z - c.z
		var d2 := dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best_y = c.y
	return best_y


func _trigger_off_path_death(custom_reason: String = "") -> void:
	if _off_path_emitted:
		return
	_off_path_emitted = true
	player_left_main_path.emit(off_path_death_reason if custom_reason.is_empty() else custom_reason)


func _resolve_beam_theme_color(cfg: Dictionary) -> Color:
	if cfg.has("beam_color") and cfg["beam_color"] is Color:
		return cfg["beam_color"] as Color
	var lvl_id := str(get_level_info().get("id", name)).to_lower()
	if lvl_id.contains("beanstalk") or lvl_id.contains("knoll") or lvl_id.contains("grassy"):
		return Color(0.42, 0.96, 0.50) # Emerald-gold
	if lvl_id.contains("san_francisco") or lvl_id.contains("francisco"):
		return Color(1.0, 0.74, 0.24) # Warm amber-gold
	if lvl_id.contains("tokyo") or lvl_id.contains("escalator") or lvl_id.contains("internet") or lvl_id.contains("cyber"):
		return Color(0.20, 0.94, 1.0) # Electric cyan
	if lvl_id.contains("great_wall") or lvl_id.contains("wall"):
		return Color(1.0, 0.44, 0.22) # Crimson-gold
	if lvl_id.contains("snowy") or lvl_id.contains("glacier") or lvl_id.contains("ice"):
		return Color(0.44, 0.96, 1.0) # Icy aurora-cyan
	if lvl_id.contains("volcano") or lvl_id.contains("caldera"):
		return Color(1.0, 0.58, 0.14) # Molten gold
	if lvl_id.contains("mustard") or lvl_id.contains("heaven") or lvl_id.contains("valhalla") or lvl_id.contains("cosmic"):
		return Color(1.0, 0.88, 0.34) # Heavenly gold
	if lvl_id.contains("mars"):
		return Color(1.0, 0.62, 0.24) # Martian amber-gold
	if lvl_id.contains("olympus"):
		return Color(0.96, 0.86, 0.38) # Olympian gold
	return Color(0.28, 0.96, 1.0)


# --- Terrain & Built-In Plaza Builders ---

## Builds a continuous entire-mountain 3D heightfield (260m x 520m+ solid massif),
## caches _mountain_data for O(1) exact ground snapping (sample_ground_y / sample_surface_y),
## and registers all trail waypoints and plateaus for off-path fall detection & spine queries.
func build_full_mountain(
	path_chains: Array,
	plateaus: Array = [],
	chasms: Array = [],
	cfg: Dictionary = {}
) -> RefCounted:
	_ensure_containers()
	var merged := cfg.duplicate()
	if not merged.has("physics_material"):
		merged["physics_material"] = _phys_ground
	var data := WorldTerrainBuilder.build_full_mountain_terrain(_course_root, path_chains, plateaus, chasms, merged)
	_mountain_data = data
	if data != null and data.has_method("get_samples"):
		register_waypoints(data.get_samples())
	for raw_p in plateaus:
		if not (raw_p is Dictionary):
			continue
		var pd: Dictionary = raw_p
		var p_pos: Vector3 = pd.get("pos", pd.get("center", Vector3.ZERO)) as Vector3
		var prx := maxf(2.0, float(pd.get("rx", pd.get("radius_x", 9.0))))
		var prz := maxf(2.0, float(pd.get("rz", pd.get("radius_z", 8.5))))
		register_terrace(p_pos, prx, prz)
		add_safe_zone_box(AABB(
			Vector3(p_pos.x - prx - 2.0, p_pos.y - 4.0, p_pos.z - prz - 2.0),
			Vector3((prx + 2.0) * 2.0, 14.0, (prz + 2.0) * 2.0)
		))
	if data != null and not bool(merged.get("disable_boundary_beams", false)):
		var beam_color := _resolve_beam_theme_color(merged)
		WorldTerrainBuilder.build_path_boundary_beams(_course_root, data, path_chains, plateaus, beam_color)
	return _mountain_data


func build_hill_segment(waypoints: Array, cfg: Dictionary = {}) -> Dictionary:
	_ensure_containers()
	var merged := cfg.duplicate()
	if not merged.has("physics_material"):
		merged["physics_material"] = _phys_ground
	var res := WorldTerrainBuilder.build_sculpted_hill_segment(_course_root, waypoints, merged)
	if res.has("samples"):
		register_waypoints(res["samples"])
	return res


func build_sheer_cliff(
	bottom_center: Vector3,
	top_center: Vector3,
	width: float,
	depth: float,
	mat: Material = null,
	cfg: Dictionary = {}
) -> Dictionary:
	_ensure_containers()
	var merged := cfg.duplicate()
	if not merged.has("physics_material"):
		merged["physics_material"] = _phys_ground
	var res := WorldTerrainBuilder.build_sheer_cliff_face(_course_root, bottom_center, top_center, width, depth, mat, merged)
	register_terrace(bottom_center, width * 0.55, float(merged.get("lower_terrace_depth", 6.5)) * 0.6)
	register_terrace(top_center, width * 0.55, depth * 0.6)
	var min_p := Vector3(minf(bottom_center.x, top_center.x) - width * 0.65, bottom_center.y - 3.0, minf(bottom_center.z, top_center.z) - depth - 4.0)
	var max_p := Vector3(maxf(bottom_center.x, top_center.x) + width * 0.65, top_center.y + 8.0, maxf(bottom_center.z, top_center.z) + 10.0)
	add_safe_zone_box(AABB(min_p, max_p - min_p))
	return res


func build_terrace(
	center: Vector3,
	radius_x: float,
	radius_z: float,
	skirt_depth: float = 34.0,
	mat: Material = null,
	cfg: Dictionary = {}
) -> Dictionary:
	_ensure_containers()
	var merged := cfg.duplicate()
	if not merged.has("physics_material"):
		merged["physics_material"] = _phys_ground
	var res := WorldTerrainBuilder.build_terrace_plateau(_course_root, center, radius_x, radius_z, skirt_depth, mat, merged)
	register_terrace(center, radius_x, radius_z)
	add_safe_zone_box(AABB(
		Vector3(center.x - radius_x - 2.0, center.y - 4.0, center.z - radius_z - 2.0),
		Vector3((radius_x + 2.0) * 2.0, 14.0, (radius_z + 2.0) * 2.0)
	))
	return res


func build_mountain_ring(
	bounds_center: Vector3,
	bounds_radius: float,
	base_y: float,
	peak_height: float,
	mat: Material = null,
	seed_val: int = 101
) -> MeshInstance3D:
	_ensure_containers()
	return WorldTerrainBuilder.build_surrounding_mountain_ring(
		_props_root, bounds_center, bounds_radius, base_y, peak_height, mat, seed_val
	)


## Built-in Start Plaza at (0, 0, 0): flat top at y = 0.0, z in [-8, +8], x in [-9, +9],
## with ZERO hazards or props inside the spawn footprint.
func build_start_plaza(cfg: Dictionary = {}) -> Dictionary:
	_ensure_containers()
	var mat: Material = cfg.get("material", make_terrain_shader_mat(cfg))
	var pad_cfg := cfg.duplicate()
	pad_cfg["name"] = "StartPlaza"
	pad_cfg["edge_roughness"] = float(cfg.get("edge_roughness", 0.02))
	pad_cfg["physics_material"] = _phys_ground

	# When continuous mountain terrain is active, omit the redundant coplanar flat deck box
	# (letting the high-res PBR mountain surface at y=0 be the walkable floor with ZERO Z-fighting)
	# and frame the perimeter with a crisp raised stone border ring (+0.14m top, embedded -0.36m).
	var pad_color: Color = cfg.get("pad_color", cfg.get("path_color", Color(0.55, 0.52, 0.48)))
	var pad_body: Node3D = null
	var skirt: Dictionary = {}
	if _mountain_data == null or bool(cfg.get("force_terrace_mesh", false)):
		var pad_mat := make_mat(pad_color, float(cfg.get("roughness", 0.86)), float(cfg.get("metallic", 0.02)))
		pad_body = add_box(_course_root, Vector3(0.0, -1.0, 0.0), Vector3(18.0, 2.0, 16.0), pad_mat, Vector3.ZERO, true)
		pad_body.name = "StartPlazaDeck"
		skirt = WorldTerrainBuilder.build_terrace_plateau(
			_course_root,
			Vector3(0.0, -0.18, 0.0),
			12.5,
			11.5,
			float(cfg.get("skirt_depth", 36.0)),
			mat,
			pad_cfg
		)
	else:
		var border_root := Node3D.new()
		border_root.name = "StartPlazaBorderRing"
		_course_root.add_child(border_root)
		var curb_col: Color = cfg.get("curb_color", pad_color.lerp(Color(0.68, 0.65, 0.60), 0.55))
		var curb_mat := make_mat(curb_col, 0.78, 0.04)
		# Left, Right, and Rear raised stone border curbs (top = +0.14m, bottom = -0.36m; front -Z open for trail)
		add_beveled_box(border_root, Vector3(-9.15, -0.11, 0.2), Vector3(0.70, 0.50, 16.4), curb_mat, Vector3.ZERO, 0.08, "stone")
		add_beveled_box(border_root, Vector3(9.15, -0.11, 0.2), Vector3(0.70, 0.50, 16.4), curb_mat, Vector3.ZERO, 0.08, "stone")
		add_beveled_box(border_root, Vector3(0.0, -0.11, 8.15), Vector3(19.0, 0.50, 0.70), curb_mat, Vector3.ZERO, 0.08, "stone")
		pad_body = border_root
	register_terrace(Vector3.ZERO, 10.5, 9.5)
	add_safe_zone_box(AABB(Vector3(-12.0, -4.0, -11.0), Vector3(24.0, 16.0, 22.0)))

	# Optional opening sign placed cleanly outside the central spawn lane.
	var opening_sign := str(cfg.get("opening_sign", ""))
	if not opening_sign.is_empty():
		spawn_sign(_course_root, Vector3(8.2, 0.0, -6.8), opening_sign, -22.0)

	return {"deck": pad_body, "skirt": skirt}


## Built-in Checkpoint Breather Plaza + Persona/Milestone Mascot + Optional Sign.
func add_checkpoint_plaza(idx: int, title: String, pos: Vector3, cfg: Dictionary = {}) -> Dictionary:
	_ensure_containers()
	var rx := float(cfg.get("radius_x", 9.5))
	var rz := float(cfg.get("radius_z", 8.5))
	var skirt_d := float(cfg.get("skirt_depth", 36.0))
	var mat: Material = cfg.get("material", make_terrain_shader_mat(cfg))
	var plat_cfg := cfg.duplicate()
	plat_cfg["name"] = "CheckpointPlaza_%d" % idx

	var plateau: Dictionary = {}
	if _mountain_data == null or bool(cfg.get("force_terrace_mesh", false)):
		plateau = build_terrace(pos, rx, rz, skirt_d, mat, plat_cfg)
	else:
		register_terrace(pos, rx, rz)
		add_safe_zone_box(AABB(
			Vector3(pos.x - rx - 2.0, pos.y - 4.0, pos.z - rz - 2.0),
			Vector3((rx + 2.0) * 2.0, 14.0, (rz + 2.0) * 2.0)
		))

	var side := float(cfg.get("mascot_side", 1.0 if (idx % 2 == 0) else -1.0))
	var mascot_name := str(cfg.get("mascot_name", get_level_info().get("mascot_name", "Guide")))
	var mascot_quote := str(cfg.get("mascot_quote", "TAKE A BREATHER! YOU GOT THIS!"))
	var mascot_accent: Color = cfg.get("mascot_accent", Color(1.0, 0.85, 0.25))
	var bubble_h := float(cfg.get("mascot_bubble_height", 2.85))
	var cheers: Array[String] = []
	for q in cfg.get("cheer_quotes", []):
		cheers.append(str(q))

	var mascot_offset: Vector3 = cfg.get("mascot_offset", Vector3(-side * (rx * 0.52), 0.0, 0.5))
	var mascot := _spawn_milestone_mascot(
		idx,
		title,
		pos + mascot_offset,
		mascot_name,
		mascot_quote,
		cheers,
		mascot_accent,
		bubble_h
	)

	var sign_text := str(cfg.get("sign_text", ""))
	var sign_node: Node3D = null
	if not sign_text.is_empty():
		var sign_offset: Vector3 = cfg.get("sign_offset", Vector3(side * (rx * 0.58), 0.0, 1.2))
		sign_node = spawn_sign(_course_root, pos + sign_offset, sign_text, -side * 18.0)

	var progress := clampf(float(cfg.get("progress", float(idx) * 0.2)), 0.0, 1.0)
	_milestone_records.append({
		"index": idx,
		"title": title,
		"pos": pos,
		"progress": progress,
	})

	return {
		"plateau": plateau,
		"mascot": mascot,
		"sign": sign_node,
		"pos": pos,
	}


## Built-in Summit Plaza + Grand Victory Arch + Flag + Win Area3D Trigger + Summit Mascot.
func build_summit_plaza(pos: Vector3, cfg: Dictionary = {}) -> Dictionary:
	_ensure_containers()
	_summit_pos = pos
	var rx := float(cfg.get("radius_x", 12.0))
	var rz := float(cfg.get("radius_z", 11.0))
	var skirt_d := float(cfg.get("skirt_depth", 46.0))
	var accent_col: Color = cfg.get("summit_accent", Color(0.98, 0.82, 0.22))
	var mascot_accent: Color = cfg.get("mascot_accent", accent_col)
	var mat: Material = cfg.get("material", make_terrain_shader_mat(cfg))
	var plat_cfg := cfg.duplicate()
	plat_cfg["name"] = "SummitPlaza"

	var plateau: Dictionary = {}
	if _mountain_data == null or bool(cfg.get("force_terrace_mesh", false)):
		plateau = build_terrace(pos, rx, rz, skirt_d, mat, plat_cfg)
	else:
		register_terrace(pos, rx, rz)
		add_safe_zone_box(AABB(
			Vector3(pos.x - rx - 2.0, pos.y - 4.0, pos.z - rz - 2.0),
			Vector3((rx + 2.0) * 2.0, 14.0, (rz + 2.0) * 2.0)
		))

	# Raised victory dais (top cleanly at +0.18m above pos.y, skirt embedded -0.62m -> zero Z-fighting!)
	var summit_mat := make_mat(accent_col, 0.35, 0.45)
	var dais := add_box(_course_root, pos + Vector3(0.0, -0.22, 0.0), Vector3(rx * 1.4, 0.80, rz * 1.4), summit_mat, Vector3.ZERO, true)
	dais.name = "SummitPad"

	# Grand Victory Arch + Flagpole
	var pillar_mat := make_mat(accent_col.lightened(0.15), 0.28, 0.55, accent_col, 0.35)
	add_fluted_column(dais, Vector3(-5.0, 3.85, -2.5), 0.58, 7.0, pillar_mat, 12, Vector3.ZERO, "metal")
	add_fluted_column(dais, Vector3(5.0, 3.85, -2.5), 0.58, 7.0, pillar_mat, 12, Vector3.ZERO, "metal")
	add_curved_arch(dais, Vector3(0.0, 7.15, -2.5), 10.2, 2.8, 0.95, 1.35, pillar_mat, Vector3.ZERO, "metal")
	add_torus(dais, Vector3(-5.0, 0.55, -2.5), 0.72, 0.16, pillar_mat, Vector3.ZERO, "metal")
	add_torus(dais, Vector3(5.0, 0.55, -2.5), 0.72, 0.16, pillar_mat, Vector3.ZERO, "metal")

	var flag_mat := make_mat(mascot_accent, 0.4, 0.1, mascot_accent, 0.45)
	add_cylinder(dais, Vector3(0.0, 9.95, -2.5), 0.09, 0.11, 4.4, make_mat(Color(0.25, 0.25, 0.28), 0.3, 0.8))
	add_box(dais, Vector3(1.5, 11.15, -2.5), Vector3(2.8, 1.4, 0.12), flag_mat)

	# Win Area3D trigger (detects player collision_layer 2)
	var area := Area3D.new()
	area.name = "SummitArea"
	area.position = Vector3(0.0, 2.8, 0.0)
	area.collision_layer = 0
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(rx * 1.45, 5.2, rz * 1.45)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_summit_area_body_entered)
	dais.add_child(area)

	var summit_sign := str(cfg.get("summit_sign_text", "YOU CONQUERED THE PEAK!\n%.0fm CLIMBED!" % pos.y))
	spawn_sign(_course_root, pos + Vector3(-5.2, 0.18, 2.0), summit_sign, 18.0)

	var summit_title := str(cfg.get("summit_title", "THE SUMMIT"))
	var summit_quote := str(cfg.get("summit_mascot_quote", "LEGENDARY! SISYPHUS HIMSELF IS APPLAUDING!"))
	var mascot_name := str(cfg.get("mascot_name", get_level_info().get("mascot_name", "Guide")))
	var bubble_h := float(cfg.get("mascot_bubble_height", 3.1))
	var summit_idx := _milestone_records.size() + 1

	var mascot := _spawn_milestone_mascot(
		summit_idx,
		summit_title,
		pos + Vector3(4.5, 0.18, 1.6),
		mascot_name,
		summit_quote,
		["YOU MADE IT ALL THE WAY UP!", "THE BOULDER BOWS TO YOUR THIRD LEG!"],
		mascot_accent,
		bubble_h
	)

	_milestone_records.append({
		"index": summit_idx,
		"title": summit_title,
		"pos": pos + Vector3(0.0, 0.25, 0.0),
		"progress": 1.0,
	})

	return {
		"plateau": plateau,
		"dais": dais,
		"area": area,
		"mascot": mascot,
		"pos": pos,
	}


func _on_summit_area_body_entered(body: Node3D) -> void:
	if _summit_emitted:
		return
	if body != null and (body.collision_layer & 2) != 0:
		_summit_emitted = true
		player_reached_summit.emit()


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


# --- Sky, Lighting & Low-Altitude Mist Sea ---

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
		env.fog_density = float(cfg.get("fog_density", 0.0020))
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
		_ensure_ground_mist_sea(cfg)


func _ensure_ground_mist_sea(cfg: Dictionary) -> void:
	if get_node_or_null("GroundMistSeaRoot") != null:
		return
	var mist_root := Node3D.new()
	mist_root.name = "GroundMistSeaRoot"
	add_child(mist_root)

	var mist_col: Color = cfg.get("ground_mist_color", cfg.get("fog_color", Color(0.75, 0.82, 0.88)))
	var lit_col: Color = mist_col.lerp(Color(1.0, 0.98, 0.95), 0.32)
	var shadow_col: Color = mist_col.darkened(0.36)
	var upper_y := float(cfg.get("mist_upper_y", -18.0))
	var lower_y := float(cfg.get("mist_lower_y", -28.0))
	var mist_center_z := float(cfg.get("mist_center_z", -180.0))

	var upper_mesh := PlaneMesh.new()
	upper_mesh.size = Vector2(1400.0, 1400.0)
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
	upper_sea.position = Vector3(0.0, upper_y, mist_center_z)
	upper_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(upper_sea)

	var lower_mesh := PlaneMesh.new()
	lower_mesh.size = Vector2(1440.0, 1440.0)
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
	lower_sea.position = Vector3(0.0, lower_y, mist_center_z)
	lower_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(lower_sea)


# --- Reusable Materials, Spawners & High-Poly Mesh Helpers ---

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


func make_terrain_shader_mat(cfg: Dictionary = {}) -> ShaderMaterial:
	return WorldTerrainBuilder.make_terrain_shader_material(cfg)


func spawn_sign(parent: Node3D, pos: Vector3, text: String, yaw_deg: float = 0.0) -> Node3D:
	var sign_node := FUNNY_SIGN_SCENE.instantiate() as Node3D
	if sign_node == null:
		return null
	sign_node.position = pos - Vector3(0.0, 0.06, 0.0)
	sign_node.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	if "sign_text" in sign_node:
		sign_node.sign_text = text
	parent.add_child(sign_node)
	return sign_node


func spawn_ed_pill(pos: Vector3, target_scale: float = 1.72, duration: float = 16.0) -> Node3D:
	if _level_age_stage == 0:
		return null
	_ensure_containers()
	var pill := LevelTerrainToys.spawn_size_elixir(_hazards_root, pos, target_scale, duration, _player_node)
	if is_instance_valid(pill):
		_terrain_toys.append(pill)
	return pill


func spawn_wank_it(pos: Vector3, target_scale: float = 0.48, duration: float = 14.0) -> Node3D:
	if _level_age_stage == 0:
		return null
	_ensure_containers()
	var hand := LevelTerrainToys.spawn_size_down_elixir(_hazards_root, pos, target_scale, duration, _player_node)
	if is_instance_valid(hand):
		_terrain_toys.append(hand)
	return hand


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


func add_scalloped_pine_tier(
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
	return add_scalloped_pine_tier(parent, pos, top_r, bot_r, height, mat, lobes, rot_deg, pbr_role)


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


func add_curved_roof_eave(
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
	return add_curved_roof_eave(parent, pos, width, depth, height, mat, upturn, rot_deg, pbr_role)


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
