extends Node3D

## Procedurally generated sculpted Egyptian desert mountain climb.
## Static background (Cairo panorama, horizon pyramids, desert cacti, off-path landmarks)
## stays in EgyptBackdrop, while the sculpted terrain, props, hazards, and course obstacles
## build cleanly from HillTerrainData on each run.
signal player_reached_summit()
signal player_left_main_path(reason: String)

const FUNNY_SIGN_SCENE := preload("res://scenes/obstacles/funny_sign.tscn")
const SLIP_ZONE_SCENE := preload("res://scenes/obstacles/slip_zone.tscn")
const WOBBLY_BRIDGE_SCENE := preload("res://scenes/obstacles/wobbly_bridge.tscn")
const BOULDER_SPAWNER_SCENE := preload("res://scenes/obstacles/rolling_boulder_spawner.tscn")
const MUMMY_SCENE := preload("res://scenes/obstacles/mummy_npc.tscn")
const SCARAB_SCENE := preload("res://scenes/obstacles/scarab_npc.tscn")
const ANUBIS_SCENE := preload("res://scenes/obstacles/anubis_guardian_npc.tscn")

const HillTerrainBuilder = preload("res://scenes/level/terrain/hill_terrain_builder.gd")
const HillTerrainMaterial = preload("res://scenes/level/terrain/hill_terrain_material.gd")
const HillDetailScatterer = preload("res://scenes/level/terrain/hill_detail_scatterer.gd")
const HazardSpawnerScript = preload("res://scenes/obstacles/hazards/hazard_spawner.gd")
const PathBoundaryMonitorScript = preload("res://scenes/level/path_boundary_monitor.gd")

@export_group("Procedural Pyramid Generation")
## Leave 0 for a brand-new random mountain every time the game starts.
@export var random_seed: int = 0
@export var pyramid_stages: int = 6
@export var base_ramp_width: float = 11.5
@export var enable_npcs: bool = true
@export var enable_boulders: bool = true
@export var enable_slip_zones: bool = true
@export var enable_wobbly_bridges: bool = false
@export var enable_hazards: bool = true

@export_group("Egypt Speedrun Mode")
@export var speedrun_time_limit: float = 30.0

@onready var procedural_root: Node3D = $ProceduralPyramidRoot
@onready var sculpted_hill_root: Node3D = get_node_or_null("SculptedHillRoot") as Node3D

var _rng := RandomNumberGenerator.new()
var _phys_ground: PhysicsMaterial
var _mat_terrace: StandardMaterial3D
var _mat_gold: StandardMaterial3D
var _mat_chain: StandardMaterial3D
var _mat_flag: StandardMaterial3D

var _terrain_data: RefCounted = null
var _player_node: Node3D = null
var _hazard_spawner: Node3D = null
var _path_monitor: Node3D = null

var _speedrun_time_left: float = 30.0
var _speedrun_finished: bool = false
var _speedrun_exploded: bool = false
var _speedrun_hud_layer: CanvasLayer = null
var _speedrun_panel: PanelContainer = null
var _speedrun_panel_style: StyleBoxFlat = null
var _speedrun_time_label: Label = null
var _speedrun_sub_label: Label = null
var _speedrun_pulse_t: float = 0.0

const EGYPT_SIGNS: Array[String] = [
	"\"BECOMING A MAN MEANS\nCARRYING WHAT YOU NEVER ASKED FOR.\"",
	"\"GROWING UP IS REALIZING\nNOBODY WILL HAUL IT FOR YOU.\"",
	"\"EVERY BOY STUMBLES.\nA MAN DRAGS HIS AWKWARDNESS UPHILL.\"",
	"\"AT EIGHTEEN, THE HILL GETS STEEPER.\nSO DOES EVERYTHING ELSE.\"",
	"\"PUBERTY WAS JUST THE WARMUP.\nKEEP CLIMBING.\"",
	"\"MATURITY IS LEARNING TO CARRY\nYOUR HEAVY BAGGAGE WITH GRACE.\"",
	"\"THE SUMMIT DOESN'T CARE\nHOW AWKWARD THE JOURNEY LOOKED.\"",
	"\"ONE DAY YOU'LL LAUGH AT THIS.\nTODAY IS NOT THAT DAY.\"",
]


func _ready() -> void:
	_purge_wheelbarrows_and_chariots()
	_ensure_roots()
	_init_materials()
	_build_speedrun_hud()
	_reset_speedrun_timer()
	if _player_node == null and get_parent() != null:
		var candidate := get_parent().get_node_or_null("BrokenLegPlayer")
		if candidate is Node3D:
			_player_node = candidate as Node3D
	generate_pyramid_course()


func _purge_wheelbarrows_and_chariots() -> void:
	# Remove any static Wheelbarrow / StartWheelbarrow / Chariot nodes from sisyphus_hill.tscn
	# without touching the shared .tscn file, and scrub any wheelbarrow/chariot sign text.
	var to_free: Array[Node] = []
	for child in get_children():
		if child == null or not is_instance_valid(child):
			continue
		var lower_name := child.name.to_lower()
		if lower_name.contains("wheelbarrow") or lower_name.contains("chariot"):
			if child is Node3D:
				(child as Node3D).visible = false
			to_free.append(child)
	for n in to_free:
		remove_child(n)
		n.queue_free()
	_scrub_chariot_sign_text(self)


func _scrub_chariot_sign_text(root_node: Node) -> void:
	for child in root_node.get_children():
		if child == null or not is_instance_valid(child):
			continue
		if "sign_text" in child:
			var txt := str(child.get("sign_text"))
			var low := txt.to_lower()
			if low.contains("wheelbarrow") or low.contains("chariot"):
				child.set("sign_text", EGYPT_SIGNS[0])
		if child is Label3D:
			var lbl := child as Label3D
			var low := lbl.text.to_lower()
			if low.contains("wheelbarrow") or low.contains("chariot"):
				lbl.text = EGYPT_SIGNS[0]
		_scrub_chariot_sign_text(child)


func _ensure_roots() -> void:
	if procedural_root == null:
		procedural_root = get_node_or_null("ProceduralPyramidRoot") as Node3D
		if procedural_root == null:
			procedural_root = Node3D.new()
			procedural_root.name = "ProceduralPyramidRoot"
			add_child(procedural_root)

	if sculpted_hill_root == null:
		sculpted_hill_root = get_node_or_null("SculptedHillRoot") as Node3D
		if sculpted_hill_root == null:
			sculpted_hill_root = Node3D.new()
			sculpted_hill_root.name = "SculptedHillRoot"
			add_child(sculpted_hill_root)


func _init_materials() -> void:
	if _phys_ground != null:
		return

	_phys_ground = PhysicsMaterial.new()
	_phys_ground.friction = 0.86

	_mat_terrace = StandardMaterial3D.new()
	_mat_terrace.albedo_color = Color(0.78, 0.65, 0.41, 1.0)
	_mat_terrace.roughness = 0.9

	_mat_gold = StandardMaterial3D.new()
	_mat_gold.albedo_color = Color(0.96, 0.8, 0.22, 1.0)
	_mat_gold.metallic = 0.55
	_mat_gold.roughness = 0.28

	_mat_chain = StandardMaterial3D.new()
	_mat_chain.albedo_color = Color(0.24, 0.23, 0.26, 1.0)
	_mat_chain.metallic = 0.75
	_mat_chain.roughness = 0.42

	_mat_flag = StandardMaterial3D.new()
	_mat_flag.albedo_color = Color(0.92, 0.2, 0.22, 1.0)
	_mat_flag.roughness = 0.6


func configure_player(player_node: Node3D) -> void:
	_player_node = player_node

	if _path_monitor != null and is_instance_valid(_path_monitor) and _path_monitor.has_method("configure"):
		_path_monitor.configure(_terrain_data, _player_node)

	if _hazard_spawner != null and is_instance_valid(_hazard_spawner):
		var spawned: Array = []
		if _hazard_spawner.has_method("get_spawned_hazards"):
			spawned = _hazard_spawner.get_spawned_hazards()
		if spawned.is_empty() and enable_hazards and _terrain_data != null and _hazard_spawner.has_method("populate_hazards"):
			_hazard_spawner.populate_hazards(_terrain_data, _player_node, _rng)
		else:
			var coord: Node = _hazard_spawner.get_coordinator() if _hazard_spawner.has_method("get_coordinator") else null
			for h in spawned:
				if h != null and is_instance_valid(h) and h.has_method("configure"):
					h.configure(coord, _terrain_data, _player_node)


func get_terrain_data() -> RefCounted:
	return _terrain_data


func get_hazard_spawner() -> Node:
	return _hazard_spawner


func get_path_monitor() -> Node:
	return _path_monitor


func reset_course_state() -> void:
	# 1. Reset RollingBoulderSpawners first (unparenting & freeing tracked boulders),
	# then free any remaining RollingBoulder nodes still parented under procedural_root.
	if procedural_root != null and is_instance_valid(procedural_root):
		for child in procedural_root.get_children():
			if child == null or not is_instance_valid(child):
				continue
			if child.name.begins_with("RollingBoulderSpawner") or ("_active_boulders" in child):
				var active_list: Variant = child.get("_active_boulders")
				if active_list is Array:
					for b in active_list:
						if b != null and is_instance_valid(b):
							var b_parent: Node = b.get_parent()
							if b_parent != null:
								b_parent.remove_child(b)
							b.queue_free()
					active_list.clear()
				if "_timer" in child and "spawn_interval" in child:
					child.set("_timer", float(child.get("spawn_interval")) * 0.5)

		for child in procedural_root.get_children():
			if child == null or not is_instance_valid(child) or child.get_parent() != procedural_root:
				continue
			if child is RigidBody3D and (
				child.scene_file_path.ends_with("rolling_boulder.tscn")
				or child.name.begins_with("RollingBoulder")
			):
				procedural_root.remove_child(child)
				child.queue_free()

	if is_inside_tree():
		get_tree().call_group("rolling_boulders", "queue_free")

	# 2. Reset any remaining resettable tools.
	if is_inside_tree():
		get_tree().call_group("resettable_tools", "reset_tool")

	# 3. Reset all biting hazards via BiteCoordinator group.
	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "reset_all_hazards")
	elif _hazard_spawner != null and is_instance_valid(_hazard_spawner) and _hazard_spawner.has_method("get_coordinator"):
		var coord: Node = _hazard_spawner.get_coordinator()
		if coord != null and is_instance_valid(coord) and coord.has_method("reset_all_hazards"):
			coord.reset_all_hazards()

	# 4. Reset PathBoundaryMonitor state for the new climb.
	if _path_monitor != null and is_instance_valid(_path_monitor) and _path_monitor.has_method("reset_monitor"):
		_path_monitor.reset_monitor()

	# 5. Reset Egypt 60-Second Speedrun Countdown Timer!
	_reset_speedrun_timer()


func generate_pyramid_course() -> void:
	_ensure_roots()
	_init_materials()

	_clear_children_immediate(procedural_root)
	_clear_children_immediate(sculpted_hill_root)

	if _hazard_spawner != null and is_instance_valid(_hazard_spawner):
		if _hazard_spawner.get_parent() != null:
			_hazard_spawner.get_parent().remove_child(_hazard_spawner)
		_hazard_spawner.queue_free()
		_hazard_spawner = null

	if _path_monitor != null and is_instance_valid(_path_monitor):
		if _path_monitor.get_parent() != null:
			_path_monitor.get_parent().remove_child(_path_monitor)
		_path_monitor.queue_free()
		_path_monitor = null

	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	var terrain_seed := _rng.randi()

	# 1. Build sculpted high-poly mountain terrain & single-source-of-truth HillTerrainData.
	var terrain_config := {
		"seed": terrain_seed,
		"enable_bridge_gaps": enable_wobbly_bridges,
	}
	var terrain_result: Dictionary = HillTerrainBuilder.build_hill_terrain(_rng, terrain_config)
	_terrain_data = terrain_result.get("data", null)
	var terrain_mesh := terrain_result.get("mesh", null) as ArrayMesh
	var terrain_col := terrain_result.get("collision_shape", null) as ConcavePolygonShape3D

	var terrain_body := StaticBody3D.new()
	terrain_body.name = "HillTerrainBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	terrain_body.physics_material_override = _phys_ground
	var terrain_col_node := CollisionShape3D.new()
	terrain_col_node.name = "CollisionShape3D"
	terrain_col_node.shape = terrain_col
	terrain_body.add_child(terrain_col_node)
	sculpted_hill_root.add_child(terrain_body)

	var terrain_mat: ShaderMaterial = HillTerrainMaterial.create_terrain_material(terrain_seed)
	if terrain_mesh != null and terrain_mesh.get_surface_count() > 0:
		terrain_mesh.surface_set_material(0, terrain_mat)
	var terrain_mesh_inst := MeshInstance3D.new()
	terrain_mesh_inst.name = "HillTerrainMesh"
	terrain_mesh_inst.mesh = terrain_mesh
	# Set both surface material and material_override so ArtManager._restore_defaults
	# never strips the procedural triplanar shader off the sculpted mountain mesh.
	terrain_mesh_inst.material_override = terrain_mat
	sculpted_hill_root.add_child(terrain_mesh_inst)

	# 2. Populate wind-animated grass, pebbles under SculptedHillRoot, and Layer-1 ruin props under ProceduralPyramidRoot.
	HillDetailScatterer.populate_details(
		sculpted_hill_root,
		_terrain_data,
		_rng,
		{
			"props_parent": procedural_root,
		}
	)

	# 3. Opening Egyptian sign on StartPad.
	_spawn_sign(Vector3(4.6, 0.0, -3.2), EGYPT_SIGNS[0], -15.0)
	var sign_index := 1

	# 4. Anchor terrace signs and terrace NPCs to HillTerrainData.stage_terraces.
	var terraces: Array = _terrain_data.get("stage_terraces") if _terrain_data != null else []
	for t_i in range(terraces.size()):
		var terrace: Dictionary = terraces[t_i]
		var t_center: Vector3 = terrace.get("center", Vector3.ZERO)
		var t_width := float(terrace.get("width", base_ramp_width))
		var t_progress := float(terrace.get("progress", 0.5))
		var stage_idx := int(terrace.get("stage", t_i))

		var sign_side := 1.0 if (stage_idx % 2 == 0) else -1.0
		var sx := t_center.x + sign_side * (t_width * 0.5 - 1.3)
		var sz := t_center.z + 1.0
		var sign_y := _sample_y(sx, sz, t_center.y)
		var sign_text := EGYPT_SIGNS[sign_index % EGYPT_SIGNS.size()]
		sign_index += 1
		_spawn_sign(Vector3(sx, sign_y, sz), sign_text, -sign_side * 16.0)

		if enable_npcs and (stage_idx == 0 or stage_idx == 2 or stage_idx == 4):
			var mx := t_center.x
			var mz := t_center.z - 0.8
			var my := _sample_y(mx, mz, t_center.y)
			_spawn_mummy(Vector3(mx, my + 0.05, mz), t_width * 0.34, 1.55 + t_progress * 0.6)

	# 5. Optional WobblyBridges (only when bridge_gaps is non-empty).
	var bridge_gaps: Array = _terrain_data.get("bridge_gaps") if _terrain_data != null else []
	if enable_wobbly_bridges and not bridge_gaps.is_empty():
		_spawn_bridges_for_gaps(bridge_gaps)

	# 6. Slope-aligned SlipZones, RollingBoulderSpawners, and slope NPCs along ramp segments.
	_populate_slope_obstacles(terraces, bridge_gaps)

	# 7. Grand Golden Pharaoh's Summit Capstone anchored cleanly at summit_pos!
	var summit_pos: Vector3 = _terrain_data.get("summit_pos") if _terrain_data != null else Vector3(0.0, 76.0, -177.0)
	_build_summit(summit_pos)

	# 8. Escalating 7-Tier Biting Hazards (HazardSpawner + BiteCoordinator).
	if enable_hazards:
		_hazard_spawner = HazardSpawnerScript.new()
		_hazard_spawner.name = "HazardSpawner"
		add_child(_hazard_spawner)
		_hazard_spawner.populate_hazards(_terrain_data, _player_node, _rng)

	# 9. Off-path detector (PathBoundaryMonitor).
	_path_monitor = PathBoundaryMonitorScript.new()
	_path_monitor.name = "PathBoundaryMonitor"
	add_child(_path_monitor)
	if not _path_monitor.off_path_detected.is_connected(_on_path_monitor_off_path_detected):
		_path_monitor.off_path_detected.connect(_on_path_monitor_off_path_detected)
	_path_monitor.configure(_terrain_data, _player_node)


func _clear_children_immediate(parent_node: Node) -> void:
	if parent_node == null or not is_instance_valid(parent_node):
		return
	var children := parent_node.get_children()
	for child in children:
		if child != null and is_instance_valid(child) and child.get_parent() == parent_node:
			parent_node.remove_child(child)
			child.queue_free()


func _sample_y(x: float, z: float, fallback_y: float = 0.0) -> float:
	if _terrain_data == null:
		return fallback_y
	var sample: Dictionary = _terrain_data.sample_height_and_normal(x, z)
	if bool(sample.get("in_bounds", false)):
		return float(sample.get("y", fallback_y))
	return fallback_y


func _is_in_bridge_gap(z: float, bridge_gaps: Array, pad: float = 2.0) -> bool:
	for gap_var in bridge_gaps:
		if typeof(gap_var) != TYPE_DICTIONARY:
			continue
		var gap: Dictionary = gap_var
		var z0 := float(gap.get("z_start", 0.0))
		var z1 := float(gap.get("z_end", 0.0))
		if z >= minf(z0, z1) - pad and z <= maxf(z0, z1) + pad:
			return true
	return false


func _spawn_bridges_for_gaps(bridge_gaps: Array) -> void:
	for gap_var in bridge_gaps:
		if typeof(gap_var) != TYPE_DICTIONARY:
			continue
		var gap: Dictionary = gap_var
		var z_start := float(gap.get("z_start", 0.0))
		var z_end := float(gap.get("z_end", 0.0))
		var z_mid := 0.5 * (z_start + z_end)
		var spine_start: Dictionary = _terrain_data.get_path_spine_at_z(z_start + 0.6)
		var spine_end: Dictionary = _terrain_data.get_path_spine_at_z(z_end - 0.6)
		var spine_mid: Dictionary = _terrain_data.get_path_spine_at_z(z_mid)

		var p_start := Vector3(
			float(spine_start.get("center_x", 0.0)),
			float(spine_start.get("surface_y", gap.get("y", 0.0))),
			z_start
		)
		var p_end := Vector3(
			float(spine_end.get("center_x", 0.0)),
			float(spine_end.get("surface_y", gap.get("y", 0.0))),
			z_end
		)
		var mid_pos := (p_start + p_end) * 0.5
		mid_pos.x = float(spine_mid.get("center_x", mid_pos.x))
		mid_pos.y -= 0.08

		var bridge := WOBBLY_BRIDGE_SCENE.instantiate() as Node3D
		if bridge == null:
			continue
		var span_dir := (p_end - p_start).normalized()
		var bridge_basis := Basis.IDENTITY
		if span_dir.length_squared() > 0.001:
			bridge_basis = Basis.looking_at(span_dir, Vector3.UP)
		bridge.transform = Transform3D(bridge_basis, mid_pos)
		procedural_root.add_child(bridge)


func _populate_slope_obstacles(terraces: Array, bridge_gaps: Array) -> void:
	if _terrain_data == null:
		return

	var start_pos: Vector3 = _terrain_data.get("start_pos")
	var summit_pos: Vector3 = _terrain_data.get("summit_pos")

	var waypoints_z: Array[float] = [start_pos.z]
	for t_var in terraces:
		var t: Dictionary = t_var
		waypoints_z.append(float((t.get("center", Vector3.ZERO) as Vector3).z))
	waypoints_z.append(summit_pos.z)

	var seg_count := maxi(1, waypoints_z.size() - 1)
	for stage in range(seg_count):
		var z_a := waypoints_z[stage]
		var z_b := waypoints_z[stage + 1]
		var z_mid := lerpf(z_a, z_b, 0.5)
		var progress := float(_terrain_data.get_progress_at_z(z_mid))

		# 1. Slippery sand/oil zone aligned cleanly to terrain surface normal & slope.
		if enable_slip_zones and stage >= 1 and _rng.randf() < 0.55 and not _is_in_bridge_gap(z_mid, bridge_gaps, 3.5):
			var spine_mid: Dictionary = _terrain_data.get_path_spine_at_z(z_mid)
			var cx := float(spine_mid.get("center_x", 0.0))
			var hw := float(spine_mid.get("half_width", 4.5))
			var sample_mid: Dictionary = _terrain_data.sample_height_and_normal(cx, z_mid)
			if bool(sample_mid.get("in_bounds", false)):
				var surf_y := float(sample_mid.get("y", 0.0))
				var up_n: Vector3 = (sample_mid.get("normal", Vector3.UP) as Vector3).normalized()
				var fwd_down := Vector3(0.0, 0.0, 1.0) - up_n * up_n.z
				if fwd_down.length_squared() < 0.001:
					fwd_down = Vector3(0.0, 0.0, 1.0)
				else:
					fwd_down = fwd_down.normalized()
				var right_n := up_n.cross(fwd_down).normalized()
				fwd_down = right_n.cross(up_n).normalized()

				var slip := SLIP_ZONE_SCENE.instantiate() as Node3D
				if slip != null:
					slip.transform = Transform3D(Basis(right_n, up_n, fwd_down), Vector3(cx, surf_y + 0.06, z_mid))
					slip.scale.x = clampf((hw * 1.45) / 7.5, 0.65, 1.15)
					if "slide_force" in slip:
						slip.slide_force = lerpf(24.0, 34.0, progress)
					procedural_root.add_child(slip)

		# 2. RollingBoulderSpawner placed above steep ramps along spine.
		if enable_boulders and stage >= 1 and (_rng.randf() < 0.6 or stage == seg_count - 1):
			var z_spawn := lerpf(z_a, z_b, 0.82)
			if not _is_in_bridge_gap(z_spawn, bridge_gaps, 3.0):
				var spine_top: Dictionary = _terrain_data.get_path_spine_at_z(z_spawn)
				var sp_x := float(spine_top.get("center_x", 0.0))
				var sp_hw := float(spine_top.get("half_width", 4.5))
				var sp_y := _sample_y(sp_x, z_spawn, float(spine_top.get("surface_y", 0.0)))
				var spawner := BOULDER_SPAWNER_SCENE.instantiate() as Node3D
				if spawner != null:
					spawner.position = Vector3(sp_x, sp_y + 1.35, z_spawn + 0.8)
					if "spawn_interval" in spawner:
						spawner.spawn_interval = lerpf(6.2, 3.8, progress)
					if "spawn_width" in spawner:
						spawner.spawn_width = sp_hw * 1.18
					if "max_active_boulders" in spawner:
						spawner.max_active_boulders = 2 if progress < 0.5 else 4
					procedural_root.add_child(spawner)

		# 3. Pyramid-themed patrolling NPCs aligned to terrain slope (skip boss zone near z=-82).
		if not enable_npcs:
			continue
		if _is_in_bridge_gap(z_mid, bridge_gaps, 3.0) or absf(z_mid + 82.0) < 7.0:
			continue

		var spine_npc: Dictionary = _terrain_data.get_path_spine_at_z(z_mid)
		var npc_cx := float(spine_npc.get("center_x", 0.0))
		var npc_hw := float(spine_npc.get("half_width", 4.5))
		var slope_rad := deg_to_rad(clampf(float(spine_npc.get("slope_deg", 22.0)), 5.0, 48.0))
		var npc_roll := _rng.randi_range(0, 2)

		if npc_roll == 0 or stage == 1:
			var scarab := SCARAB_SCENE.instantiate() as Node3D
			if scarab != null:
				var sx := npc_cx + _rng.randf_range(-npc_hw * 0.45, npc_hw * 0.45)
				var sy := _sample_y(sx, z_mid, float(spine_npc.get("surface_y", 0.0)))
				scarab.position = Vector3(sx, sy + 0.15, z_mid)
				scarab.move_axis = Vector3(0.0, sin(slope_rad), -cos(slope_rad))
				scarab.patrol_distance = 5.0
				scarab.move_speed = 1.3 + progress * 0.55
				scarab.phase_offset = _rng.randf_range(0.0, TAU)
				procedural_root.add_child(scarab)
		elif npc_roll == 1:
			var anubis := ANUBIS_SCENE.instantiate() as Node3D
			if anubis != null:
				var ax := npc_cx + _rng.randf_range(-npc_hw * 0.42, npc_hw * 0.42)
				var ay := _sample_y(ax, z_mid, float(spine_npc.get("surface_y", 0.0)))
				anubis.position = Vector3(ax, ay + 1.8, z_mid)
				anubis.move_axis = Vector3(0.0, 1.0, 0.0)
				anubis.patrol_distance = 1.9
				anubis.move_speed = 1.9 + progress * 0.5
				anubis.phase_offset = _rng.randf_range(0.0, TAU)
				procedural_root.add_child(anubis)
		else:
			var my := _sample_y(npc_cx, z_mid, float(spine_npc.get("surface_y", 0.0)))
			_spawn_mummy(Vector3(npc_cx, my + 0.1, z_mid), npc_hw * 0.65, 1.6 + progress * 0.55)


func _spawn_mummy(pos: Vector3, patrol_dist: float, speed: float) -> void:
	var mummy := MUMMY_SCENE.instantiate() as Node3D
	if mummy == null:
		return
	mummy.position = pos
	mummy.move_axis = Vector3(1.0, 0.0, 0.0)
	mummy.patrol_distance = patrol_dist
	mummy.move_speed = speed
	mummy.phase_offset = _rng.randf_range(0.0, TAU)
	procedural_root.add_child(mummy)


func _spawn_sign(pos: Vector3, text: String, yaw_deg: float) -> void:
	var sign_node := FUNNY_SIGN_SCENE.instantiate() as Node3D
	if sign_node == null:
		return
	sign_node.position = pos
	sign_node.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	if "sign_text" in sign_node:
		sign_node.sign_text = text
	procedural_root.add_child(sign_node)


func _add_static_box(
	node_name: String,
	pos: Vector3,
	box_size: Vector3,
	rot: Vector3,
	mat: StandardMaterial3D
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation = rot
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = _phys_ground

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box_size
	bm.material = mat
	mesh_inst.mesh = bm
	body.add_child(mesh_inst)

	procedural_root.add_child(body)
	return body


func _build_summit(summit_pos: Vector3) -> void:
	var pad_len := 12.0
	var pad_center := summit_pos + Vector3(0.0, -1.0, -pad_len * 0.5)
	var summit := _add_static_box(
		"SummitPad",
		pad_center,
		Vector3(13.5, 2.0, pad_len),
		Vector3.ZERO,
		_mat_gold
	)

	# Golden Pharaoh's Flagpole + Banner.
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.09
	pm.bottom_radius = 0.09
	pm.height = 5.2
	pm.material = _mat_chain
	pole.mesh = pm
	pole.position = Vector3(0.0, 3.6, -2.5)
	summit.add_child(pole)

	var banner := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 1.1, 0.08)
	bm.material = _mat_flag
	banner.mesh = bm
	banner.position = Vector3(1.15, 1.9, 0.0)
	pole.add_child(banner)

	# Summit Win Trigger Area3D.
	var area := Area3D.new()
	area.name = "SummitArea"
	area.position = Vector3(0.0, 2.5, 0.0)
	area.collision_layer = 0
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(11.5, 4.5, 10.0)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_summit_area_body_entered)
	summit.add_child(area)

	_spawn_sign(
		summit_pos + Vector3(-4.5, 0.0, -3.5),
		"PHARAOH'S SUMMIT!\n%.0fm PEAK!" % summit_pos.y,
		15.0
	)


func _on_summit_area_body_entered(body: Node3D) -> void:
	if body != null and (body.collision_layer & 2) != 0:
		_speedrun_finished = true
		_update_speedrun_hud_visuals()
		player_reached_summit.emit()


func _on_path_monitor_off_path_detected(reason: String, _world_pos: Vector3) -> void:
	player_left_main_path.emit(reason)


func _build_speedrun_hud() -> void:
	if is_instance_valid(_speedrun_hud_layer):
		return
	_speedrun_hud_layer = CanvasLayer.new()
	_speedrun_hud_layer.name = "EgyptSpeedrunHud"
	_speedrun_hud_layer.layer = 14
	_speedrun_hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_speedrun_hud_layer)

	_speedrun_panel = PanelContainer.new()
	_speedrun_panel.name = "SpeedrunTimerPanel"
	_speedrun_panel.anchor_left = 1.0
	_speedrun_panel.anchor_right = 1.0
	_speedrun_panel.anchor_top = 0.0
	_speedrun_panel.anchor_bottom = 0.0
	_speedrun_panel.offset_left = -265.0
	_speedrun_panel.offset_right = -18.0
	_speedrun_panel.offset_top = 18.0
	_speedrun_panel.offset_bottom = 112.0
	_speedrun_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_speedrun_panel_style = StyleBoxFlat.new()
	_speedrun_panel_style.bg_color = Color(0.08, 0.06, 0.03, 0.86)
	_speedrun_panel_style.border_color = Color(0.98, 0.78, 0.22, 0.92)
	_speedrun_panel_style.set_border_width_all(2)
	_speedrun_panel_style.set_corner_radius_all(10)
	_speedrun_panel_style.content_margin_left = 14.0
	_speedrun_panel_style.content_margin_right = 14.0
	_speedrun_panel_style.content_margin_top = 8.0
	_speedrun_panel_style.content_margin_bottom = 8.0
	_speedrun_panel.add_theme_stylebox_override("panel", _speedrun_panel_style)
	_speedrun_hud_layer.add_child(_speedrun_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	_speedrun_panel.add_child(vbox)

	var header := Label.new()
	header.text = "EGYPT SPEEDRUN"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_font_size_override("font_size", 13)
	header.add_theme_color_override("font_color", Color(1.0, 0.86, 0.40, 1.0))
	vbox.add_child(header)

	_speedrun_time_label = Label.new()
	_speedrun_time_label.text = "30.0s"
	_speedrun_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speedrun_time_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speedrun_time_label.add_theme_font_size_override("font_size", 34)
	_speedrun_time_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.78, 1.0))
	vbox.add_child(_speedrun_time_label)

	_speedrun_sub_label = Label.new()
	_speedrun_sub_label.text = "REACH THE SUMMIT BEFORE 0!"
	_speedrun_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speedrun_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speedrun_sub_label.add_theme_font_size_override("font_size", 11)
	_speedrun_sub_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.60, 0.92))
	vbox.add_child(_speedrun_sub_label)
	_speedrun_panel.visible = false


func _reset_speedrun_timer() -> void:
	_speedrun_time_left = maxf(5.0, speedrun_time_limit)
	_speedrun_finished = false
	_speedrun_exploded = false
	_speedrun_pulse_t = 0.0
	_update_speedrun_hud_visuals()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_instance_valid(_speedrun_panel):
		if not visible:
			_speedrun_panel.visible = false


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_speedrun_panel):
		return
	var player_active := is_instance_valid(_player_node) and _player_node.visible
	var is_climbing := player_active
	if player_active and _player_node.has_method("get_player_state"):
		is_climbing = int(_player_node.get_player_state()) == 0
	var show_hud := visible and player_active and process_mode != Node.PROCESS_MODE_DISABLED
	_speedrun_panel.visible = show_hud
	if not show_hud or not is_climbing or _speedrun_finished or _speedrun_exploded:
		return

	_speedrun_pulse_t += delta
	_speedrun_time_left = maxf(0.0, _speedrun_time_left - delta)
	_update_speedrun_hud_visuals()

	if _speedrun_time_left <= 0.0 and not _speedrun_exploded:
		_speedrun_exploded = true
		if is_instance_valid(_player_node) and _player_node.has_method("trigger_sky_launch_death"):
			_player_node.trigger_sky_launch_death("TIME'S UP! CURSE OF THE PHARAOH!")


func _update_speedrun_hud_visuals() -> void:
	if not is_instance_valid(_speedrun_time_label):
		return
	if _speedrun_finished:
		_speedrun_time_label.text = "%.1fs" % _speedrun_time_left
		_speedrun_time_label.add_theme_color_override("font_color", Color(0.32, 1.0, 0.52, 1.0))
		if is_instance_valid(_speedrun_sub_label):
			_speedrun_sub_label.text = "PYRAMID CONQUERED!"
		if _speedrun_panel_style != null:
			_speedrun_panel_style.border_color = Color(0.32, 1.0, 0.52, 0.95)
			_speedrun_panel_style.bg_color = Color(0.04, 0.14, 0.07, 0.90)
		return

	_speedrun_time_label.text = "%.1fs" % _speedrun_time_left
	if _speedrun_time_left <= 8.0:
		var flash := 0.5 + 0.5 * sin(_speedrun_pulse_t * 14.0)
		_speedrun_time_label.add_theme_color_override("font_color", Color(1.0, 0.18 + 0.25 * flash, 0.18, 1.0))
		if is_instance_valid(_speedrun_sub_label):
			_speedrun_sub_label.text = "HURRY!! EXPLOSION IMMINENT!"
		if _speedrun_panel_style != null:
			_speedrun_panel_style.border_color = Color(1.0, 0.22, 0.18, 0.98)
			_speedrun_panel_style.bg_color = Color(0.24 + 0.18 * flash, 0.03, 0.03, 0.92)
	elif _speedrun_time_left <= 15.0:
		_speedrun_time_label.add_theme_color_override("font_color", Color(1.0, 0.64, 0.16, 1.0))
		if is_instance_valid(_speedrun_sub_label):
			_speedrun_sub_label.text = "FINAL 15 SECONDS!"
		if _speedrun_panel_style != null:
			_speedrun_panel_style.border_color = Color(1.0, 0.62, 0.16, 0.95)
			_speedrun_panel_style.bg_color = Color(0.14, 0.08, 0.02, 0.88)
	else:
		_speedrun_time_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.78, 1.0))
		if is_instance_valid(_speedrun_sub_label):
			_speedrun_sub_label.text = "REACH THE SUMMIT BEFORE 0!"
		if _speedrun_panel_style != null:
			_speedrun_panel_style.border_color = Color(0.98, 0.78, 0.22, 0.92)
			_speedrun_panel_style.bg_color = Color(0.08, 0.06, 0.03, 0.86)
