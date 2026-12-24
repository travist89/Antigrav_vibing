extends Node3D

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

## Isolated Duat Underworld River Crossing (world offset Vector3(0, -450, 0)).
## Combines the stationary-XZ AfterlifeBoat, animated OsirisFerryman, drifting
## AfterlifeGhosts, scrolling duat_water.gdshader river plane, scrolling
## Egyptian riverbank cliffs/pillars/Anubis braziers/reeds, approaching golden
## Underworld Gate, Torso-only WaterHazardArea, and 16-mouth WaterMummySwarm.

signal osiris_dialogue_changed(line: String)
signal crossing_completed()
signal water_grab_completed()
signal player_fell_in_water(player_pos: Vector3)
signal portal_whiteout_progress(ratio: float)
signal age_powerup_selected(powerup: Dictionary)

const AgePowerupCatalog := preload("res://scenes/afterlife/age_powerup_catalog.gd")

@export var crossing_duration: float = 8.0
@export var portal_whiteout_duration: float = 1.5
@export var scroll_speed: float = 4.8
@export var bank_wrap_z_min: float = -56.0
@export var bank_wrap_z_max: float = 56.0
@export var gate_start_z: float = -58.0
@export var gate_end_z: float = 0.0

@onready var boat: Node3D = $AfterlifeBoat
@onready var osiris: Node3D = $OsirisFerryman
@onready var ghosts: Node3D = $AfterlifeGhosts
@onready var water_plane: MeshInstance3D = $WaterPlane
@onready var water_hazard_area: Area3D = $WaterHazardArea
@onready var scrolling_world: Node3D = $ScrollingRiverWorld
@onready var water_swarm: Node3D = $WaterMummySwarm
@onready var river_creatures: Node3D = $RiverCreatures

var _player: Node3D = null
var _crossing_active: bool = false
var _water_grabbed: bool = false
var _crossing_completed: bool = false
var _crossing_elapsed: float = 0.0
var _scroll_time: float = 0.0

var _river_built: bool = false
var _scrolling_segments: Array[Dictionary] = []
var _bank_flame_meshes: Array[MeshInstance3D] = []
var _underworld_gate: Node3D = null
var _gate_portal_mat: StandardMaterial3D = null
var _gate_portal_light: OmniLight3D = null
var _last_whiteout_ratio: float = 0.0
var _water_shader_mat: ShaderMaterial = null
var _underwater_built: bool = false
var _underwater_root: Node3D = null
var _underwater_kelp: Array[Node3D] = []
var _is_submerged_fog: bool = false
var _ambiance_built: bool = false
var _ambiance_root: Node3D = null
var _duat_accent_lights: Array[Dictionary] = []
var _boon_gates_root: Node3D = null
var _boon_gate_nodes: Array[Dictionary] = []
var _current_age_powerups: Array[Dictionary] = []
var _selected_gate_idx: int = 1
var _boon_emitted: bool = false
var _is_steering_boat: bool = false
var _boat_pos_xz: Vector2 = Vector2.ZERO
var _boat_yaw: float = 0.0
var _boat_speed: float = 0.0
var _boat_wheel_spin: float = 0.0
var _entering_portal_idx: int = -1
var _portal_whiteout_elapsed: float = 0.0
var _world_mats_cache: Dictionary = {}


func _ready() -> void:
	_setup_water_shader_material()
	_build_scrolling_river_world()
	_build_underwater_environment()
	_sync_osiris_to_boat()
	_build_duat_ambiance()

	if is_instance_valid(water_hazard_area):
		water_hazard_area.collision_layer = 0
		water_hazard_area.collision_mask = 2
		water_hazard_area.monitoring = true
		water_hazard_area.monitorable = false
		if not water_hazard_area.body_entered.is_connected(_on_water_hazard_body_entered):
			water_hazard_area.body_entered.connect(_on_water_hazard_body_entered)

	if is_instance_valid(osiris) and osiris.has_signal("dialogue_line_changed"):
		if not osiris.dialogue_line_changed.is_connected(_on_osiris_dialogue_line_changed):
			osiris.dialogue_line_changed.connect(_on_osiris_dialogue_line_changed)

	if is_instance_valid(water_swarm) and water_swarm.has_signal("swarm_drag_completed"):
		if not water_swarm.swarm_drag_completed.is_connected(_on_swarm_drag_completed):
			water_swarm.swarm_drag_completed.connect(_on_swarm_drag_completed)


func start_crossing(player: Node3D) -> void:
	_player = player
	_crossing_active = true
	_water_grabbed = false
	_crossing_completed = false
	_crossing_elapsed = 0.0
	_boon_emitted = false
	_is_steering_boat = false
	_boat_pos_xz = Vector2.ZERO
	_boat_yaw = 0.0
	_boat_speed = 0.0
	_boat_wheel_spin = 0.0
	_entering_portal_idx = -1
	_portal_whiteout_elapsed = 0.0
	var am_duat := get_node_or_null("/root/AudioManager")
	if am_duat != null and am_duat.has_method("set_surface"):
		am_duat.set_surface("wood")
	if is_instance_valid(boat) and boat.has_method("reset_sailing_pose"):
		boat.reset_sailing_pose()
	if is_instance_valid(player):
		player.set_meta("steering_duat_boat", false)

	var age_stage := int(player.get_age_stage()) if (is_instance_valid(player) and player.has_method("get_age_stage")) else 1
	_setup_boon_gates_for_age(age_stage, player)

	if is_instance_valid(water_swarm) and water_swarm.has_method("reset_swarm"):
		water_swarm.reset_swarm()
	if is_instance_valid(river_creatures) and river_creatures.has_method("reset_creatures"):
		river_creatures.reset_creatures()
	if is_instance_valid(ghosts) and ghosts.has_method("reset_ghosts"):
		ghosts.reset_ghosts()
	_reset_scrolling_segments()

	if is_instance_valid(_underworld_gate):
		_underworld_gate.visible = false
	_last_whiteout_ratio = 0.0
	portal_whiteout_progress.emit(0.0)
	# Keep the Death River screen clean & simple (no crazy Osiris text spam).
	osiris_dialogue_changed.emit("")

	_sync_osiris_to_boat()

	if is_instance_valid(player) and player.has_method("enter_afterlife_ferry") and is_instance_valid(boat) and boat.has_method("get_player_spawn_transform"):
		boat.force_update_transform()
		player.enter_afterlife_ferry(boat.get_player_spawn_transform())

	if is_instance_valid(osiris):
		if osiris.has_method("reset_dialogue"):
			osiris.reset_dialogue()
		if osiris.has_method("set_target_player"):
			osiris.set_target_player(player)


func reset_crossing() -> void:
	_crossing_active = false
	_water_grabbed = false
	_crossing_completed = false
	_crossing_elapsed = 0.0
	_is_steering_boat = false
	_entering_portal_idx = -1
	_portal_whiteout_elapsed = 0.0
	if is_instance_valid(_player):
		_player.set_meta("steering_duat_boat", false)
	_player = null
	_set_underwater_fog(false)
	if is_instance_valid(boat) and boat.has_method("reset_sailing_pose"):
		boat.reset_sailing_pose()

	if is_instance_valid(water_swarm) and water_swarm.has_method("reset_swarm"):
		water_swarm.reset_swarm()
	if is_instance_valid(river_creatures) and river_creatures.has_method("reset_creatures"):
		river_creatures.reset_creatures()
	if is_instance_valid(ghosts) and ghosts.has_method("reset_ghosts"):
		ghosts.reset_ghosts()
	if is_instance_valid(osiris):
		if osiris.has_method("reset_dialogue"):
			osiris.reset_dialogue()
		if osiris.has_method("set_target_player"):
			osiris.set_target_player(null)
	_reset_scrolling_segments()

	if is_instance_valid(_underworld_gate):
		_underworld_gate.position.z = gate_start_z
	if _gate_portal_mat != null:
		_gate_portal_mat.emission_energy_multiplier = 3.5
	if is_instance_valid(_gate_portal_light):
		_gate_portal_light.light_energy = 3.2
	if _last_whiteout_ratio > 0.0:
		_last_whiteout_ratio = 0.0
		portal_whiteout_progress.emit(0.0)


func get_water_swarm() -> Node:
	return water_swarm


func get_boat() -> Node:
	return boat


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return

	_scroll_time += delta
	_sync_osiris_to_boat()
	_animate_bank_flames()
	_animate_duat_ambiance_lights()
	_animate_underwater_kelp()
	_update_underwater_camera_fog()

	if not _crossing_active or _water_grabbed or _crossing_completed:
		return

	_crossing_elapsed += delta

	# If we've sailed into one of the 3 monumental white portals, play the smooth whiteout rebirth!
	if _entering_portal_idx >= 0:
		_portal_whiteout_elapsed += delta
		var whiteout_span := maxf(0.4, portal_whiteout_duration)
		var raw := clampf(_portal_whiteout_elapsed / whiteout_span, 0.0, 1.0)
		var whiteout_ratio := raw * raw * (3.0 - 2.0 * raw)
		_last_whiteout_ratio = whiteout_ratio
		portal_whiteout_progress.emit(whiteout_ratio)
		if _entering_portal_idx < _boon_gate_nodes.size():
			var entry: Dictionary = _boon_gate_nodes[_entering_portal_idx]
			var pmat := entry.get("portal_mat") as StandardMaterial3D
			var plight := entry.get("portal_light") as OmniLight3D
			if pmat != null:
				pmat.emission_energy_multiplier = lerpf(4.0, 18.0, raw)
			if is_instance_valid(plight):
				plight.light_energy = lerpf(4.0, 22.0, raw)
		if _portal_whiteout_elapsed >= whiteout_span:
			if not _boon_emitted and _entering_portal_idx < _current_age_powerups.size():
				_boon_emitted = true
				age_powerup_selected.emit(_current_age_powerups[_entering_portal_idx].duplicate(true))
			if is_instance_valid(_player):
				_player.set_meta("steering_duat_boat", false)
			_crossing_completed = true
			_crossing_active = false
			_last_whiteout_ratio = 1.0
			portal_whiteout_progress.emit(1.0)
			crossing_completed.emit()
		return

	# No time limit! Player grabs the ship's steering wheel [F]/[E] and sails freely with WASD into any of the 3 portals.
	_step_helm_and_sailing(delta)

	# Fallback Torso-only water check (only when NOT steering at the helm).
	var torso := _get_player_torso()
	if not _is_steering_boat and _crossing_elapsed >= 0.75 and is_instance_valid(torso):
		var water_world_y := global_position.y
		var over_deck := false
		if is_instance_valid(boat) and boat.has_method("is_point_over_deck"):
			over_deck = bool(boat.is_point_over_deck(torso.global_position))
		if torso.global_position.y < water_world_y + 0.25 and not over_deck:
			_trigger_water_grab()
			return


func _on_water_hazard_body_entered(body: Node3D) -> void:
	if not _crossing_active or _water_grabbed or _crossing_completed or _crossing_elapsed < 0.75:
		return
	var torso := _get_player_torso()
	# CRITICAL: Trigger ONLY on player.torso, never from a dangling GiantThigh/BrokenShin/GiantFoot.
	if not is_instance_valid(torso) or body != torso:
		return
	if is_instance_valid(boat) and boat.has_method("is_point_over_deck") and boat.is_point_over_deck(torso.global_position):
		return
	_trigger_water_grab()


func _trigger_water_grab() -> void:
	if _water_grabbed or _crossing_completed or not _crossing_active:
		return
	_water_grabbed = true
	if _last_whiteout_ratio > 0.0:
		_last_whiteout_ratio = 0.0
		portal_whiteout_progress.emit(0.0)

	var torso := _get_player_torso()
	var fell_pos := torso.global_position if is_instance_valid(torso) else global_position
	var am_splash := get_node_or_null("/root/AudioManager")
	if am_splash != null and am_splash.has_method("play_water_splash"):
		am_splash.play_water_splash()
	player_fell_in_water.emit(fell_pos)

	if is_instance_valid(_player) and _player.has_method("on_water_grabbed"):
		_player.on_water_grabbed()

	osiris_dialogue_changed.emit("SWARMED AND RIPPED APART BY DUAT RIVER CREATURES!")

	var water_center := Vector3(fell_pos.x, global_position.y, fell_pos.z)
	if is_instance_valid(water_swarm) and water_swarm.has_method("trigger_swarm"):
		water_swarm.trigger_swarm(_player, water_center)
	if is_instance_valid(river_creatures) and river_creatures.has_method("trigger_frenzy"):
		river_creatures.trigger_frenzy(_player, water_center)


func _on_swarm_drag_completed() -> void:
	if _water_grabbed:
		_crossing_active = false
		water_grab_completed.emit()


func _on_osiris_dialogue_line_changed(line: String) -> void:
	if not _water_grabbed:
		osiris_dialogue_changed.emit(line)


func _get_player_torso() -> RigidBody3D:
	if not is_instance_valid(_player):
		return null
	var torso_prop: Variant = _player.get("torso")
	if torso_prop is RigidBody3D and is_instance_valid(torso_prop):
		return torso_prop as RigidBody3D
	return _player.find_child("Torso", true, false) as RigidBody3D


func _sync_osiris_to_boat() -> void:
	if is_instance_valid(osiris) and is_instance_valid(boat) and boat.has_method("get_osiris_mount_transform"):
		var mount_xform: Transform3D = boat.get_osiris_mount_transform()
		if mount_xform.is_finite():
			osiris.global_transform = mount_xform


func _setup_water_shader_material() -> void:
	if not is_instance_valid(water_plane):
		return
	var mat := water_plane.material_override as ShaderMaterial
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = preload("res://scenes/afterlife/duat_water.gdshader")
		water_plane.material_override = mat
	_water_shader_mat = mat
	_water_shader_mat.set_shader_parameter("scroll_speed", scroll_speed)


func _build_underwater_environment() -> void:
	if _underwater_built:
		return
	_underwater_built = true

	_underwater_root = Node3D.new()
	_underwater_root.name = "UnderwaterEnvironment"
	add_child(_underwater_root)

	# 1. Sculpted, caustic-lit textured underwater riverbed plane at y = -6.8.
	var bed_mesh := PlaneMesh.new()
	bed_mesh.size = Vector2(260.0, 260.0)
	bed_mesh.subdivide_width = 48
	bed_mesh.subdivide_depth = 48
	var bed_mat := ShaderMaterial.new()
	bed_mat.shader = preload("res://scenes/afterlife/underwater_bed.gdshader")
	bed_mat.set_shader_parameter("scroll_speed", scroll_speed)
	bed_mat.set_shader_parameter("caustic_strength", 1.45)

	var bed_inst := MeshInstance3D.new()
	bed_inst.name = "UnderwaterBed"
	bed_inst.mesh = bed_mesh
	bed_inst.material_override = bed_mat
	bed_inst.position = Vector3(0.0, -6.8, 0.0)
	bed_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_underwater_root.add_child(bed_inst)

	# Solid riverbed collision so the player and ripped-apart limbs rest on the floor instead of falling through.
	var bed_body := StaticBody3D.new()
	bed_body.name = "UnderwaterBedCollision"
	bed_body.collision_layer = 1
	bed_body.collision_mask = 0
	bed_body.position = Vector3(0.0, -7.8, 0.0)
	var bed_phys_mat := PhysicsMaterial.new()
	bed_phys_mat.friction = 0.85
	bed_phys_mat.bounce = 0.05
	bed_body.physics_material_override = bed_phys_mat
	var bed_shape := CollisionShape3D.new()
	var bed_box := BoxShape3D.new()
	bed_box.size = Vector3(260.0, 2.0, 260.0)
	bed_shape.shape = bed_box
	bed_body.add_child(bed_shape)
	_underwater_root.add_child(bed_body)

	# 2. Submerged rocky boulders, toppled Egyptian columns, and swaying underwater kelp.
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.09, 0.16, 0.15, 1.0)
	rock_mat.roughness = 0.88

	var ruin_mat := StandardMaterial3D.new()
	ruin_mat.albedo_color = Color(0.18, 0.22, 0.18, 1.0)
	ruin_mat.roughness = 0.82

	var kelp_mat := StandardMaterial3D.new()
	kelp_mat.albedo_color = Color(0.04, 0.24, 0.17, 1.0)
	kelp_mat.emission_enabled = true
	kelp_mat.emission = Color(0.02, 0.16, 0.14, 1.0)
	kelp_mat.emission_energy_multiplier = 0.45
	kelp_mat.roughness = 0.72

	var rng := RandomNumberGenerator.new()
	rng.seed = 909123

	# Submerged mossy sculpted boulders across the riverbed.
	for i in range(28):
		var rx := rng.randf_range(-24.0, 24.0)
		var rz := rng.randf_range(-28.0, 28.0)
		var boulder_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, (i % 7) + 1, Vector3(1.15, 0.72, 1.05))
		var bi := _add_mesh(_underwater_root, boulder_mesh, rock_mat, Vector3(rx, -6.4, rz), Vector3(rng.randf_range(-15, 15), rng.randf_range(0, 360), rng.randf_range(-15, 15)), "SunkenBoulder_%d" % i, "rock")
		bi.scale = Vector3(rng.randf_range(0.8, 2.4), rng.randf_range(0.5, 1.4), rng.randf_range(0.8, 2.2))

	# Toppled sunken fluted Egyptian sandstone columns.
	var col_mesh := HighPolyMeshKit.make_fluted_column(0.52, 4.6, 12)
	for c in range(8):
		var cx := rng.randf_range(-18.0, 18.0)
		var cz := rng.randf_range(-22.0, 22.0)
		_add_mesh(_underwater_root, col_mesh, ruin_mat, Vector3(cx, -6.1, cz), Vector3(rng.randf_range(68, 92), rng.randf_range(0, 360), rng.randf_range(-12, 12)), "SunkenColumn_%d" % c, "stone")

	# Swaying underwater kelp/reeds rising from the riverbed.
	var kelp_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.20, 3.6, 0.06), 0.02)
	for k in range(36):
		var kx := rng.randf_range(-20.0, 20.0)
		var kz := rng.randf_range(-24.0, 24.0)
		var k_pivot := Node3D.new()
		k_pivot.name = "UnderwaterKelp_%d" % k
		k_pivot.position = Vector3(kx, -6.8, kz)
		k_pivot.rotation.y = rng.randf_range(0.0, TAU)
		_underwater_root.add_child(k_pivot)
		var h_scale := rng.randf_range(0.65, 1.45)
		var k_inst := _add_mesh(k_pivot, kelp_mesh, kelp_mat, Vector3(0.0, 1.8 * h_scale, 0.0), Vector3.ZERO, "KelpBlade", "foliage")
		k_inst.scale = Vector3(1.0, h_scale, 1.0)
		_underwater_kelp.append(k_pivot)


func _animate_underwater_kelp() -> void:
	for i in range(_underwater_kelp.size()):
		var k := _underwater_kelp[i]
		if is_instance_valid(k):
			k.rotation.x = 0.16 + sin(_scroll_time * 1.9 + float(i) * 0.7) * 0.14
			k.rotation.z = cos(_scroll_time * 1.5 + float(i) * 0.9) * 0.12


func _update_underwater_camera_fog() -> void:
	var submerged := false
	if _crossing_active or _water_grabbed:
		var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
		if is_instance_valid(cam) and cam.global_position.y < global_position.y - 0.1:
			submerged = true
		elif _water_grabbed:
			var torso := _get_player_torso()
			if is_instance_valid(torso) and torso.global_position.y < global_position.y - 0.5:
				submerged = true
	if submerged != _is_submerged_fog:
		_set_underwater_fog(submerged)


func _set_underwater_fog(submerged: bool) -> void:
	_is_submerged_fog = submerged
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	var we := tree.current_scene.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if not is_instance_valid(we) or we.environment == null:
		return
	if submerged:
		we.environment.fog_light_color = Color(0.02, 0.21, 0.23, 1.0)
		we.environment.fog_light_energy = 1.25
		we.environment.fog_density = 0.045
		we.environment.ambient_light_color = Color(0.10, 0.40, 0.38, 1.0)
	else:
		we.environment.fog_light_color = Color(0.025, 0.085, 0.11, 1.0)
		we.environment.fog_light_energy = 1.15
		we.environment.fog_density = 0.011
		we.environment.fog_sky_affect = 0.0
		we.environment.ambient_light_color = Color(0.05, 0.14, 0.17, 1.0)


func _build_scrolling_river_world() -> void:
	if _river_built or not is_instance_valid(scrolling_world):
		return
	_river_built = true

	var mats := _create_world_materials()
	_world_mats_cache = mats
	var rng := RandomNumberGenerator.new()
	rng.seed = 77341

	# Scrolling Egyptian underworld riverbanks (8 paired segments wrapping across [-56, +56]).
	var segment_count := 8
	var span := maxf(10.0, bank_wrap_z_max - bank_wrap_z_min)
	var step_z := span / float(segment_count)

	for i in range(segment_count):
		var z_init := bank_wrap_z_min + (float(i) + 0.5) * step_z
		var seg := Node3D.new()
		seg.name = "RiverBankSegment_%d" % i
		seg.position = Vector3(0.0, 0.0, z_init)
		scrolling_world.add_child(seg)

		_populate_riverbank_segment(seg, mats, rng, i)
		_scrolling_segments.append({
			"node": seg,
			"initial_z": z_init,
			"z": z_init,
		})

	# Monumental Winged-Sun Underworld Gate approaching from z = -58.0 toward z = 0.0.
	_underworld_gate = Node3D.new()
	_underworld_gate.name = "UnderworldGate"
	_underworld_gate.position = Vector3(0.0, 0.0, gate_start_z)
	scrolling_world.add_child(_underworld_gate)
	_build_underworld_gate(_underworld_gate, mats)


func _populate_riverbank_segment(seg: Node3D, mats: Dictionary, rng: RandomNumberGenerator, idx: int) -> void:
	var pillar_shaft := HighPolyMeshKit.make_fluted_column(0.84, 9.5, 14)

	var capital_mesh := CylinderMesh.new()
	capital_mesh.top_radius = 1.32
	capital_mesh.bottom_radius = 0.78
	capital_mesh.height = 0.95
	capital_mesh.radial_segments = 20

	var plinth_mesh := HighPolyMeshKit.make_beveled_box(Vector3(2.45, 1.4, 2.45), 0.16)
	var rune_torus := HighPolyMeshKit.make_torus(0.92, 0.14)
	var capital_torus := HighPolyMeshKit.make_torus(1.30, 0.12)
	var ledge_mesh := HighPolyMeshKit.make_beveled_box(Vector3(5.2, 2.4, 14.2), 0.28)

	var reed_stalk := CylinderMesh.new()
	reed_stalk.top_radius = 0.03
	reed_stalk.bottom_radius = 0.07
	reed_stalk.height = 2.6
	reed_stalk.radial_segments = 8

	var reed_plume := SphereMesh.new()
	reed_plume.radius = 0.14
	reed_plume.height = 0.48
	reed_plume.radial_segments = 10
	reed_plume.rings = 6

	for side: float in [-1.0, 1.0]:
		# Towering sculpted obsidian riverbank cliff crags (visual-only so SpringArm3D never clips).
		var cliff_h := rng.randf_range(9.0, 16.5)
		var cliff_w := rng.randf_range(8.5, 13.5)
		var cliff_l := rng.randf_range(12.5, 15.5)
		var cliff_x := side * rng.randf_range(44.0, 50.0)
		var cliff_seed := (idx * 2 + (1 if side > 0.0 else 0)) % 9 + 1
		var cliff_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, cliff_seed, Vector3(0.58, 0.62, 0.56))
		var cliff_mi := _add_mesh(seg, cliff_mesh, mats["obsidian_rock"], Vector3(cliff_x, cliff_h * 0.36 - 1.2, 0.0), Vector3(0.0, rng.randf_range(-14.0, 14.0), side * -5.0), "CliffMass", "rock")
		cliff_mi.scale = Vector3(cliff_w, cliff_h, cliff_l)

		# Sculpted secondary riverbank outcrop boulders along the water's edge.
		var rock_mesh := HighPolyMeshKit.make_sculpted_rock(1.8, (cliff_seed + 3) % 9 + 1, Vector3(1.25, 0.72, 1.35))
		_add_mesh(seg, rock_mesh, mats["obsidian_rock"], Vector3(side * 41.0, 0.9, 4.6 * side), Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0), "BankOutcrop", "rock")

		# Beveled stepped shoreline sandstone quay ledge.
		_add_mesh(seg, ledge_mesh, mats["dark_sandstone"], Vector3(side * 40.0, 0.35, 0.0), Vector3.ZERO, "ShoreLedge", "stone")

		# Fluted Egyptian temple column with beveled plinth & glowing torus hieroglyph ring.
		var pillar_x := side * 37.5
		_add_mesh(seg, plinth_mesh, mats["dark_sandstone"], Vector3(pillar_x, 0.7, 0.0), Vector3.ZERO, "PillarPlinth", "stone")
		_add_mesh(seg, pillar_shaft, mats["dark_sandstone"], Vector3(pillar_x, 6.1, 0.0), Vector3.ZERO, "PillarShaft", "stone")
		_add_mesh(seg, capital_mesh, mats["gold"], Vector3(pillar_x, 11.2, 0.0), Vector3.ZERO, "PillarCapital", "metal")
		_add_mesh(seg, capital_torus, mats["gold"], Vector3(pillar_x, 11.65, 0.0), Vector3.ZERO, "PillarCapitalRim", "metal")

		var rune_mat: Material = mats["cyan_glow"] if ((idx + int(side > 0.0)) % 2 == 0) else mats["gold_glow"]
		_add_mesh(seg, rune_torus, rune_mat, Vector3(pillar_x, 4.6, 0.0), Vector3.ZERO, "PillarRuneBand", "rune")

		# Anubis Torch Brazier standing near the water edge.
		_build_anubis_brazier(seg, mats, Vector3(side * 15.2, 0.1, -3.5 if side < 0.0 else 3.5), side, idx)

		# Glowing spectral Duat reeds along the shoreline.
		for r_i in range(4):
			var rx := side * rng.randf_range(14.8, 17.6)
			var rz := rng.randf_range(-5.8, 5.8)
			var tilt_x := rng.randf_range(-10.0, 10.0)
			var tilt_z := side * rng.randf_range(-12.0, -3.0)
			var stalk_pos := Vector3(rx, 1.05, rz)
			_add_mesh(seg, reed_stalk, mats["reed_stem"], stalk_pos, Vector3(tilt_x, 0.0, tilt_z), "ReedStalk", "foliage")
			var tip_mat: Material = mats["cyan_glow"] if (r_i % 2 == 0) else mats["emerald_glow"]
			_add_mesh(seg, reed_plume, tip_mat, stalk_pos + Vector3(-side * 0.12, 1.35, 0.0), Vector3.ZERO, "ReedPlume")


func _build_anubis_brazier(parent: Node3D, mats: Dictionary, pos: Vector3, side: float, idx: int) -> void:
	var brazier := Node3D.new()
	brazier.name = "AnubisBrazier_%s" % ("L" if side < 0.0 else "R")
	brazier.position = pos
	brazier.rotation_degrees = Vector3(0.0, 90.0 if side < 0.0 else -90.0, 0.0)
	parent.add_child(brazier)

	var ped := HighPolyMeshKit.make_beveled_box(Vector3(1.18, 2.2, 1.18), 0.14)
	_add_mesh(brazier, ped, mats["obsidian_rock"], Vector3(0.0, 1.1, 0.0), Vector3.ZERO, "Pedestal", "stone")
	var ped_collar := HighPolyMeshKit.make_torus(0.66, 0.09)
	_add_mesh(brazier, ped_collar, mats["gold"], Vector3(0.0, 2.18, 0.0), Vector3.ZERO, "PedestalCollar", "metal")

	# Sculpted beveled Anubis jackal head & curved pointed ears crowning the brazier pedestal.
	var head := HighPolyMeshKit.make_beveled_box(Vector3(0.56, 0.52, 0.72), 0.09)
	_add_mesh(brazier, head, mats["obsidian_rock"], Vector3(0.0, 2.45, 0.08), Vector3.ZERO, "JackalHead", "stone")

	var snout := HighPolyMeshKit.make_beveled_box(Vector3(0.28, 0.26, 0.56), 0.06)
	_add_mesh(brazier, snout, mats["obsidian_rock"], Vector3(0.0, 2.38, 0.56), Vector3(8.0, 0.0, 0.0), "JackalSnout", "stone")

	var ear := HighPolyMeshKit.make_horn(0.09, 0.56, 0.10)
	_add_mesh(brazier, ear, mats["gold"], Vector3(-0.18, 2.66, -0.04), Vector3(-6.0, 0.0, 8.0), "JackalEarL", "metal")
	_add_mesh(brazier, ear, mats["gold"], Vector3(0.18, 2.66, -0.04), Vector3(-6.0, 0.0, -8.0), "JackalEarR", "metal")

	var eye := SphereMesh.new()
	eye.radius = 0.055
	eye.height = 0.09
	for ex in [-0.14, 0.14]:
		_add_mesh(brazier, eye, mats["gold_glow"], Vector3(ex, 2.52, 0.42), Vector3.ZERO, "JackalEye")

	# Golden torus-rimmed fire bowl & flickering eternal soul flame on top of the Anubis brazier.
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.54
	bowl.bottom_radius = 0.24
	bowl.height = 0.30
	bowl.radial_segments = 18
	_add_mesh(brazier, bowl, mats["gold"], Vector3(0.0, 3.34, 0.06), Vector3.ZERO, "FireBowl", "metal")
	var bowl_rim := HighPolyMeshKit.make_torus(0.56, 0.11)
	_add_mesh(brazier, bowl_rim, mats["gold"], Vector3(0.0, 3.48, 0.06), Vector3.ZERO, "FireBowlRim", "metal")

	var flame := SphereMesh.new()
	flame.radius = 0.32
	flame.height = 0.85
	flame.radial_segments = 12
	flame.rings = 8
	var f_mat: Material = mats["cyan_glow"] if (idx % 2 == 0) else mats["emerald_glow"]
	var f_mi := _add_mesh(brazier, flame, f_mat, Vector3(0.0, 3.84, 0.06), Vector3.ZERO, "SoulFlame")
	_bank_flame_meshes.append(f_mi)


func _build_underworld_gate(gate: Node3D, mats: Dictionary) -> void:
	# Twin monumental beveled Egyptian temple pylons & fluted inner columns flanking the river channel (x = +/- 10.8m).
	var pylon_base := HighPolyMeshKit.make_beveled_box(Vector3(5.6, 1.8, 4.6), 0.24)
	var pylon_lower := HighPolyMeshKit.make_beveled_box(Vector3(4.8, 7.2, 3.8), 0.24)
	var pylon_upper := HighPolyMeshKit.make_beveled_box(Vector3(4.2, 6.2, 3.2), 0.22)
	var cornice_cap := HighPolyMeshKit.make_beveled_box(Vector3(5.0, 0.85, 4.0), 0.16)
	var gate_col := HighPolyMeshKit.make_fluted_column(0.95, 11.8, 16)
	var gate_col_ring := HighPolyMeshKit.make_torus(1.08, 0.16)
	var strip := HighPolyMeshKit.make_beveled_box(Vector3(0.45, 11.6, 0.16), 0.04)

	var obelisk_shaft := CylinderMesh.new()
	obelisk_shaft.top_radius = 0.22
	obelisk_shaft.bottom_radius = 0.62
	obelisk_shaft.height = 5.4
	obelisk_shaft.radial_segments = 4

	for side: float in [-1.0, 1.0]:
		var px := side * 10.8
		_add_mesh(gate, pylon_base, mats["obsidian_rock"], Vector3(px, 0.4, 0.0), Vector3.ZERO, "PylonBase", "stone")
		_add_mesh(gate, pylon_lower, mats["dark_sandstone"], Vector3(px, 4.8, 0.0), Vector3(0.0, 0.0, side * 3.0), "PylonLower", "stone")
		_add_mesh(gate, pylon_upper, mats["dark_sandstone"], Vector3(px, 11.2, 0.0), Vector3(0.0, 0.0, side * 3.0), "PylonUpper", "stone")
		_add_mesh(gate, cornice_cap, mats["gold"], Vector3(px, 14.5, 0.0), Vector3.ZERO, "PylonCornice", "metal")

		# Monumental fluted columns framing the inner archway opening.
		var inner_cx := side * 8.6
		_add_mesh(gate, gate_col, mats["dark_sandstone"], Vector3(inner_cx, 6.0, 0.9), Vector3.ZERO, "GateFlutedCol", "stone")
		_add_mesh(gate, gate_col_ring, mats["gold"], Vector3(inner_cx, 11.6, 0.9), Vector3.ZERO, "GateColCapitalRing", "metal")
		_add_mesh(gate, gate_col_ring, mats["gold"], Vector3(inner_cx, 1.0, 0.9), Vector3.ZERO, "GateColBaseRing", "metal")

		# Vertical glowing lapis/cyan hieroglyph strips facing the oncoming boat (+Z).
		_add_mesh(gate, strip, mats["cyan_glow"], Vector3(px - side * 1.15, 7.6, 1.85), Vector3.ZERO, "GateRuneStripInner", "rune")
		_add_mesh(gate, strip, mats["gold_glow"], Vector3(px + side * 1.15, 7.6, 1.85), Vector3.ZERO, "GateRuneStripOuter", "rune")

		# Obelisks guarding the front of each pylon.
		_add_mesh(gate, obelisk_shaft, mats["obsidian_rock"], Vector3(px - side * 1.8, 3.6, 3.4), Vector3(0.0, 45.0, 0.0), "GateObelisk", "stone")
		var tip := CylinderMesh.new()
		tip.top_radius = 0.01
		tip.bottom_radius = 0.24
		tip.height = 0.72
		tip.radial_segments = 4
		_add_mesh(gate, tip, mats["gold_glow"], Vector3(px - side * 1.8, 6.65, 3.4), Vector3(0.0, 45.0, 0.0), "GateObeliskTip", "metal")

	# Colossal curved gilded archway spanning across both pylons (springing at y = 11.2m).
	var arch_main := HighPolyMeshKit.make_curved_arch(20.6, 4.4, 1.65, 2.9, 22)
	_add_mesh(gate, arch_main, mats["dark_sandstone"], Vector3(0.0, 11.2, 0.0), Vector3.ZERO, "ArchCurvedLintel", "stone")

	var arch_gold_outer := HighPolyMeshKit.make_curved_arch(21.0, 4.85, 0.55, 3.25, 22)
	_add_mesh(gate, arch_gold_outer, mats["gold"], Vector3(0.0, 11.35, 0.0), Vector3.ZERO, "ArchCorniceGold", "metal")
	var arch_gold_inner := HighPolyMeshKit.make_curved_arch(19.6, 3.75, 0.42, 3.15, 22)
	_add_mesh(gate, arch_gold_inner, mats["gold"], Vector3(0.0, 11.05, 0.0), Vector3.ZERO, "ArchSoffitGold", "metal")

	# Radiant golden torus halo & Winged Solar Disc (Behdety) crowning the Underworld Gate arch apex.
	var sun_halo := HighPolyMeshKit.make_torus(2.15, 0.24)
	_add_mesh(gate, sun_halo, mats["gold"], Vector3(0.0, 15.6, 1.55), Vector3(90.0, 0.0, 0.0), "GateSolarHalo", "metal")
	var sun_halo_glow := HighPolyMeshKit.make_torus(1.65, 0.12)
	_add_mesh(gate, sun_halo_glow, mats["gold_glow"], Vector3(0.0, 15.6, 1.62), Vector3(90.0, 0.0, 0.0), "GateSolarHaloGlow", "rune")

	var sun_disc := SphereMesh.new()
	sun_disc.radius = 1.15
	sun_disc.height = 2.3
	var disc_mi := _add_mesh(gate, sun_disc, mats["gold_glow"], Vector3(0.0, 15.6, 1.60), Vector3.ZERO, "GateSunDisc", "metal")
	disc_mi.scale = Vector3(1.0, 1.0, 0.45)

	var wing_tier_top := HighPolyMeshKit.make_beveled_box(Vector3(6.8, 0.75, 0.25), 0.07)
	var wing_tier_low := HighPolyMeshKit.make_beveled_box(Vector3(5.6, 0.55, 0.22), 0.06)
	for side: float in [-1.0, 1.0]:
		_add_mesh(gate, wing_tier_top, mats["gold"], Vector3(side * 4.5, 15.75, 1.48), Vector3(0.0, 0.0, side * -8.0), "GateSunWingTop", "metal")
		_add_mesh(gate, wing_tier_low, mats["lapis"], Vector3(side * 4.0, 15.10, 1.44), Vector3(0.0, 0.0, side * -11.0), "GateSunWingLapis", "stone")

	# Blinding, radiant pure-white heavenly rebirth portal inside the 16.8m-wide archway.
	var portal_mat := StandardMaterial3D.new()
	portal_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	portal_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	portal_mat.emission_enabled = true
	portal_mat.emission = Color(1.0, 0.99, 0.96, 1.0)
	portal_mat.emission_energy_multiplier = 3.5
	_gate_portal_mat = portal_mat

	var portal_plane := BoxMesh.new()
	portal_plane.size = Vector3(16.8, 11.4, 0.14)
	_add_mesh(gate, portal_plane, portal_mat, Vector3(0.0, 5.6, 0.0), Vector3.ZERO, "DuatPortalVeil")

	# Radiant white beacon OmniLight3D illuminating the gate archway and brightening on approach.
	var gate_light := OmniLight3D.new()
	gate_light.name = "GatePortalLight"
	gate_light.position = Vector3(0.0, 7.2, 2.5)
	gate_light.light_color = Color(1.0, 0.99, 0.96, 1.0)
	gate_light.light_energy = 3.2
	gate_light.omni_range = 32.0
	gate_light.omni_attenuation = 1.0
	gate_light.shadow_enabled = false
	gate.add_child(gate_light)
	_gate_portal_light = gate_light


func _reset_scrolling_segments() -> void:
	for rec in _scrolling_segments:
		var seg: Node3D = rec["node"]
		var init_z: float = float(rec["initial_z"])
		rec["z"] = init_z
		if is_instance_valid(seg):
			seg.position.z = init_z


func _step_scrolling_segments(delta: float) -> void:
	var span := maxf(1.0, bank_wrap_z_max - bank_wrap_z_min)
	for rec in _scrolling_segments:
		var seg: Node3D = rec["node"]
		if not is_instance_valid(seg):
			continue
		var z_val := float(rec["z"]) + scroll_speed * delta
		if z_val > bank_wrap_z_max:
			z_val -= span * floorf((z_val - bank_wrap_z_min) / span)
		rec["z"] = z_val
		seg.position.z = z_val


func _animate_bank_flames() -> void:
	for i in range(_bank_flame_meshes.size()):
		var flame := _bank_flame_meshes[i]
		if is_instance_valid(flame):
			var flicker := 1.0 + 0.16 * sin(_scroll_time * 7.8 + float(i) * 1.7)
			flame.scale = Vector3(1.0, flicker, 1.0)


func _build_duat_ambiance() -> void:
	if _ambiance_built:
		return
	_ambiance_built = true

	_ambiance_root = Node3D.new()
	_ambiance_root.name = "DuatAmbiance"
	add_child(_ambiance_root)

	# 1. Flickering warm Pharaoh-gold boat lanterns (attached to boat so they bob natively).
	if is_instance_valid(boat):
		_add_duat_accent_light(
			boat,
			"BoatForeLanternLight",
			Vector3(0.0, 2.55, -1.6),
			Color(1.0, 0.72, 0.28, 1.0),
			2.6,
			13.5,
			1.2,
			0.38,
			6.4,
			0.4
		)
		_add_duat_accent_light(
			boat,
			"BoatSternLanternLight",
			Vector3(0.0, 2.45, 4.6),
			Color(1.0, 0.58, 0.20, 1.0),
			2.2,
			12.0,
			1.25,
			0.34,
			7.1,
			2.1
		)

	# 2. Eerie turquoise-emerald Osiris staff-glow OmniLight3D (contrasts with warm boat gold).
	if is_instance_valid(osiris):
		_add_duat_accent_light(
			osiris,
			"OsirisStaffGlowLight",
			Vector3(0.65, 2.4, 0.35),
			Color(0.16, 0.96, 0.78, 1.0),
			2.45,
			11.5,
			1.2,
			0.35,
			3.2,
			1.2
		)

	# 3. 6 pulsing bankside Anubis brazier OmniLight3Ds flanking the river corridor (no shadows).
	var bank_z_positions: Array[float] = [-24.0, -4.0, 16.0]
	var bank_idx := 0
	for bz: float in bank_z_positions:
		for side: float in [-1.0, 1.0]:
			var warm_brazier := (bank_idx % 2 == 0)
			var col := Color(1.0, 0.48, 0.14, 1.0) if warm_brazier else Color(0.14, 0.94, 0.74, 1.0)
			var base_e := 3.4 if warm_brazier else 2.85
			_add_duat_accent_light(
				_ambiance_root,
				"BankBrazierLight_%d" % bank_idx,
				Vector3(side * 13.8, 4.4, bz),
				col,
				base_e,
				24.0,
				1.25,
				0.55,
				5.2 + float(bank_idx) * 0.45,
				float(bank_idx) * 1.35
			)
			bank_idx += 1

	# Shared soft radial glow texture for additive GPUParticles3D layers.
	var glow_tex := _make_radial_glow_texture()

	# 4a. Above-river GPUParticles3D: rising ethereal turquoise-and-gold Duat soul-wisps.
	var wisps := GPUParticles3D.new()
	wisps.name = "DuatSoulWisps"
	wisps.position = Vector3(0.0, 0.35, -4.0)
	wisps.amount = 96
	wisps.lifetime = 5.5
	wisps.preprocess = 2.5
	wisps.emitting = true
	wisps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wisps.visibility_aabb = AABB(Vector3(-24.0, -2.0, -40.0), Vector3(48.0, 20.0, 80.0))

	var wisp_proc := ParticleProcessMaterial.new()
	wisp_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	wisp_proc.emission_box_extents = Vector3(16.0, 0.4, 34.0)
	wisp_proc.direction = Vector3(0.0, 1.0, 0.12)
	wisp_proc.spread = 28.0
	wisp_proc.initial_velocity_min = 0.55
	wisp_proc.initial_velocity_max = 1.35
	wisp_proc.gravity = Vector3(0.0, 0.12, 0.25)
	wisp_proc.scale_min = 0.65
	wisp_proc.scale_max = 1.65
	wisp_proc.turbulence_enabled = true
	wisp_proc.turbulence_noise_strength = 0.85
	wisp_proc.turbulence_noise_scale = 3.2
	wisp_proc.turbulence_noise_speed_random = 0.4
	wisp_proc.color_initial_ramp = _make_gradient_tex_1d([
		Color(0.18, 0.96, 0.90, 1.0),
		Color(0.24, 0.88, 1.0, 1.0),
		Color(1.0, 0.82, 0.34, 1.0),
	], [0.0, 0.62, 1.0])
	wisp_proc.color_ramp = _make_gradient_tex_1d([
		Color(0.25, 0.95, 0.92, 0.0),
		Color(0.32, 0.98, 0.95, 0.85),
		Color(1.0, 0.86, 0.45, 0.72),
		Color(0.20, 0.80, 0.85, 0.0),
	], [0.0, 0.22, 0.70, 1.0])
	wisps.process_material = wisp_proc
	wisps.draw_pass_1 = _make_additive_particle_quad(Vector2(0.42, 0.42), glow_tex)
	_ambiance_root.add_child(wisps)

	# 4b. Above-river GPUParticles3D: drifting underworld ember-sparks & ghostly mist motes sweeping along +Z current.
	var embers := GPUParticles3D.new()
	embers.name = "DuatCurrentEmbers"
	embers.position = Vector3(0.0, 3.2, -16.0)
	embers.amount = 120
	embers.lifetime = 4.2
	embers.preprocess = 2.0
	embers.emitting = true
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	embers.visibility_aabb = AABB(Vector3(-24.0, -3.5, -36.0), Vector3(48.0, 16.0, 84.0))

	var ember_proc := ParticleProcessMaterial.new()
	ember_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ember_proc.emission_box_extents = Vector3(17.5, 3.2, 26.0)
	ember_proc.direction = Vector3(0.0, 0.08, 1.0)
	ember_proc.spread = 16.0
	ember_proc.initial_velocity_min = 3.6
	ember_proc.initial_velocity_max = 6.2
	ember_proc.gravity = Vector3(0.0, -0.05, 0.6)
	ember_proc.scale_min = 0.5
	ember_proc.scale_max = 1.45
	ember_proc.turbulence_enabled = true
	ember_proc.turbulence_noise_strength = 0.45
	ember_proc.turbulence_noise_scale = 4.5
	ember_proc.turbulence_noise_speed_random = 0.35
	ember_proc.color_initial_ramp = _make_gradient_tex_1d([
		Color(1.0, 0.62, 0.20, 1.0),
		Color(1.0, 0.84, 0.36, 1.0),
		Color(0.32, 0.92, 0.88, 0.85),
	], [0.0, 0.55, 1.0])
	ember_proc.color_ramp = _make_gradient_tex_1d([
		Color(1.0, 0.72, 0.32, 0.0),
		Color(1.0, 0.78, 0.40, 0.9),
		Color(0.95, 0.52, 0.22, 0.65),
		Color(0.25, 0.65, 0.70, 0.0),
	], [0.0, 0.18, 0.72, 1.0])
	embers.process_material = ember_proc
	embers.draw_pass_1 = _make_additive_particle_quad(Vector2(0.24, 0.24), glow_tex)
	_ambiance_root.add_child(embers)

	# 5. Underwater bioluminescent GPUParticles3D layer inside _underwater_root (cyan-jade spores/bubbles).
	if is_instance_valid(_underwater_root):
		var spores := GPUParticles3D.new()
		spores.name = "UnderwaterBiolumSpores"
		spores.position = Vector3(0.0, -3.4, 0.0)
		spores.amount = 110
		spores.lifetime = 5.0
		spores.preprocess = 2.5
		spores.emitting = true
		spores.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spores.visibility_aabb = AABB(Vector3(-24.0, -4.5, -26.0), Vector3(48.0, 8.5, 52.0))

		var spore_proc := ParticleProcessMaterial.new()
		spore_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		spore_proc.emission_box_extents = Vector3(20.0, 2.8, 22.0)
		spore_proc.direction = Vector3(0.0, 1.0, 0.35)
		spore_proc.spread = 45.0
		spore_proc.initial_velocity_min = 0.25
		spore_proc.initial_velocity_max = 0.85
		spore_proc.gravity = Vector3(0.0, 0.14, 0.22)
		spore_proc.scale_min = 0.55
		spore_proc.scale_max = 1.5
		spore_proc.turbulence_enabled = true
		spore_proc.turbulence_noise_strength = 0.65
		spore_proc.turbulence_noise_scale = 3.6
		spore_proc.turbulence_noise_speed_random = 0.4
		spore_proc.color_initial_ramp = _make_gradient_tex_1d([
			Color(0.14, 0.96, 0.86, 1.0),
			Color(0.22, 1.0, 0.68, 1.0),
			Color(0.42, 0.94, 1.0, 1.0),
		], [0.0, 0.5, 1.0])
		spore_proc.color_ramp = _make_gradient_tex_1d([
			Color(0.14, 0.92, 0.84, 0.0),
			Color(0.24, 1.0, 0.82, 0.82),
			Color(0.18, 0.90, 0.96, 0.68),
			Color(0.10, 0.65, 0.72, 0.0),
		], [0.0, 0.22, 0.75, 1.0])
		spores.process_material = spore_proc
		spores.draw_pass_1 = _make_additive_particle_quad(Vector2(0.30, 0.30), glow_tex)
		_underwater_root.add_child(spores)


func _add_duat_accent_light(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	color: Color,
	base_energy: float,
	omni_range: float,
	attenuation: float,
	flicker_amp: float,
	flicker_speed: float,
	flicker_phase: float
) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = pos
	light.light_color = color
	light.light_energy = base_energy
	light.omni_range = omni_range
	light.omni_attenuation = attenuation
	light.shadow_enabled = false
	parent.add_child(light)
	_duat_accent_lights.append({
		"light": light,
		"base_energy": base_energy,
		"amp": flicker_amp,
		"speed": flicker_speed,
		"phase": flicker_phase,
	})
	return light


func _animate_duat_ambiance_lights() -> void:
	for rec in _duat_accent_lights:
		var light: OmniLight3D = rec["light"]
		if not is_instance_valid(light):
			continue
		var base_e := float(rec["base_energy"])
		var amp := float(rec["amp"])
		var spd := float(rec["speed"])
		var ph := float(rec["phase"])
		var wave := sin(_scroll_time * spd + ph) * 0.65 + cos(_scroll_time * (spd * 1.73) + ph * 0.7) * 0.35
		light.light_energy = maxf(0.1, base_e + amp * wave)


func _make_radial_glow_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.65),
		Color(1.0, 1.0, 1.0, 0.16),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	return tex


func _make_gradient_tex_1d(colors: Array[Color], offsets: Array[float]) -> GradientTexture1D:
	var grad := Gradient.new()
	var packed_colors := PackedColorArray()
	var packed_offsets := PackedFloat32Array()
	for c in colors:
		packed_colors.append(c)
	for o in offsets:
		packed_offsets.append(o)
	grad.offsets = packed_offsets
	grad.colors = packed_colors
	var tex := GradientTexture1D.new()
	tex.gradient = grad
	return tex


func _make_additive_particle_quad(quad_size: Vector2, glow_tex: Texture2D) -> QuadMesh:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = glow_tex
	var quad := QuadMesh.new()
	quad.size = quad_size
	quad.material = mat
	return quad


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String, pbr_role: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if not pbr_role.is_empty():
		mi.set_meta("pbr_role", pbr_role)
	parent.add_child(mi)
	return mi


func _create_world_materials() -> Dictionary:
	var obsidian_rock := StandardMaterial3D.new()
	obsidian_rock.albedo_color = Color(0.06, 0.06, 0.09, 1.0)
	obsidian_rock.roughness = 0.72
	obsidian_rock.metallic = 0.18

	var dark_sandstone := StandardMaterial3D.new()
	dark_sandstone.albedo_color = Color(0.24, 0.19, 0.13, 1.0)
	dark_sandstone.roughness = 0.86

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.76, 0.24, 1.0)
	gold.metallic = 0.9
	gold.roughness = 0.24

	var lapis := StandardMaterial3D.new()
	lapis.albedo_color = Color(0.08, 0.20, 0.54, 1.0)
	lapis.metallic = 0.24
	lapis.roughness = 0.34

	var reed_stem := StandardMaterial3D.new()
	reed_stem.albedo_color = Color(0.14, 0.28, 0.24, 1.0)
	reed_stem.roughness = 0.82

	var cyan_glow := StandardMaterial3D.new()
	cyan_glow.albedo_color = Color(0.24, 0.95, 1.0, 1.0)
	cyan_glow.emission_enabled = true
	cyan_glow.emission = Color(0.18, 0.90, 1.0, 1.0)
	cyan_glow.emission_energy_multiplier = 3.2
	cyan_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var emerald_glow := StandardMaterial3D.new()
	emerald_glow.albedo_color = Color(0.22, 0.98, 0.66, 1.0)
	emerald_glow.emission_enabled = true
	emerald_glow.emission = Color(0.18, 0.94, 0.58, 1.0)
	emerald_glow.emission_energy_multiplier = 3.0
	emerald_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var gold_glow := StandardMaterial3D.new()
	gold_glow.albedo_color = Color(1.0, 0.88, 0.34, 1.0)
	gold_glow.emission_enabled = true
	gold_glow.emission = Color(1.0, 0.80, 0.20, 1.0)
	gold_glow.emission_energy_multiplier = 3.8
	gold_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	return {
		"obsidian_rock": obsidian_rock,
		"dark_sandstone": dark_sandstone,
		"gold": gold,
		"lapis": lapis,
		"reed_stem": reed_stem,
		"cyan_glow": cyan_glow,
		"emerald_glow": emerald_glow,
		"gold_glow": gold_glow,
	}


func _setup_boon_gates_for_age(age_stage: int, _player_ref: Node3D) -> void:
	if is_instance_valid(_boon_gates_root):
		_boon_gates_root.queue_free()
	_boon_gate_nodes.clear()

	_current_age_powerups = AgePowerupCatalog.get_random_three_for_age(age_stage)
	var mats := _world_mats_cache if not _world_mats_cache.is_empty() else _create_world_materials()

	_boon_gates_root = Node3D.new()
	_boon_gates_root.name = "ThreeMonumentalPortals"
	add_child(_boon_gates_root)

	# 3 monumental Egyptian Underworld Portals arranged in an open navigable semicircle across the Duat lagoon!
	var portal_positions: Array[Vector3] = [
		Vector3(-22.0, 0.0, -44.0),
		Vector3(0.0, 0.0, -52.0),
		Vector3(22.0, 0.0, -44.0),
	]
	var portal_yaws_deg: Array[float] = [26.0, 0.0, -26.0]

	for i in range(mini(3, _current_age_powerups.size())):
		var p: Dictionary = _current_age_powerups[i]
		var col: Color = p.get("color", Color(1.0, 0.95, 0.85))

		var gate := Node3D.new()
		gate.name = "PowerupPortal_%d" % i
		gate.position = portal_positions[i]
		gate.rotation_degrees = Vector3(0.0, portal_yaws_deg[i], 0.0)
		gate.scale = Vector3.ONE * 0.68
		_boon_gates_root.add_child(gate)

		# Reuse the full monumental Egyptian Underworld Gate architecture (pylons, fluted columns, curved arch, Winged Solar Disc, glowing white portal!).
		_build_underworld_gate(gate, mats)
		var pmat := _gate_portal_mat
		var plight := _gate_portal_light

		# Big, crystal-clear minimal label above the portal arch (easy to read across the lagoon!).
		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, 22.4, 2.2)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.no_depth_test = true
		lbl.pixel_size = 0.032
		lbl.font_size = 56
		lbl.outline_size = 18
		lbl.modulate = col.lightened(0.38)
		lbl.outline_modulate = Color(0.03, 0.03, 0.06, 0.98)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text = "%s\n%s" % [str(p.get("name", "")), str(p.get("short_desc", ""))]
		gate.add_child(lbl)

		_boon_gate_nodes.append({
			"gate": gate,
			"pos": portal_positions[i],
			"portal_mat": pmat,
			"portal_light": plight,
			"label": lbl,
			"powerup": p,
		})


func _step_helm_and_sailing(delta: float) -> void:
	if not is_instance_valid(boat):
		return

	# Press [F] (interact_tool) or [E] on the boat to grab or release the steering wheel!
	if Input.is_action_just_pressed("interact_tool") or (Input.is_key_pressed(KEY_E) and _crossing_elapsed > 0.4 and not _is_steering_boat):
		var torso := _get_player_torso()
		var can_grab := true
		if not _is_steering_boat and is_instance_valid(torso) and boat.has_method("get_helm_world_position"):
			can_grab = torso.global_position.distance_to(boat.get_helm_world_position()) <= 6.5
		if _is_steering_boat or can_grab:
			_is_steering_boat = not _is_steering_boat
			var am_wheel := get_node_or_null("/root/AudioManager")
			if am_wheel != null and am_wheel.has_method("play_boat_wheel"):
				am_wheel.play_boat_wheel(_is_steering_boat)
			if is_instance_valid(_player):
				_player.set_meta("steering_duat_boat", _is_steering_boat)

	var throttle := 0.0
	var turn := 0.0
	if _is_steering_boat:
		if Input.is_action_pressed("move_forward") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			throttle += 1.0
		if Input.is_action_pressed("move_back") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			throttle -= 0.65
		if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			turn += 1.0
		if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			turn -= 1.0

	var target_spd := throttle * 15.5
	_boat_speed = lerpf(_boat_speed, target_spd, clampf(delta * (3.2 if absf(throttle) > 0.05 else 2.2), 0.0, 1.0))
	if absf(turn) > 0.05:
		_boat_yaw += turn * 1.35 * delta
		_boat_wheel_spin += turn * 4.2 * delta

	var prev_pos := _boat_pos_xz
	var fwd_xz := Vector2(-sin(_boat_yaw), -cos(_boat_yaw))
	_boat_pos_xz += fwd_xz * (_boat_speed * delta)
	# Keep boat inside the wide open Duat lagoon!
	_boat_pos_xz.x = clampf(_boat_pos_xz.x, -34.0, 34.0)
	_boat_pos_xz.y = clampf(_boat_pos_xz.y, -60.0, 22.0)

	var bank := clampf(-turn * 0.12, -0.14, 0.14)
	if boat.has_method("set_sailing_pose"):
		boat.set_sailing_pose(_boat_pos_xz, _boat_yaw, bank, _boat_wheel_spin, _is_steering_boat)

	# Keep player cleanly standing behind the steering wheel while sailing!
	if _is_steering_boat and is_instance_valid(_player) and boat.has_method("get_helm_stand_world_position"):
		var stand_pos: Vector3 = boat.get_helm_stand_world_position()
		var torso := _get_player_torso()
		if is_instance_valid(torso):
			var shift := stand_pos - torso.global_position
			for part_name in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
				var b := _player.get_node_or_null(part_name) as RigidBody3D
				if is_instance_valid(b) and b.visible and not b.freeze:
					b.global_position += shift
					b.linear_velocity = Vector3.ZERO
					b.angular_velocity = Vector3.ZERO
	elif (_boat_pos_xz - prev_pos).length_squared() > 0.00001 and is_instance_valid(_player):
		var d2 := _boat_pos_xz - prev_pos
		for part_name in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
			var b := _player.get_node_or_null(part_name) as RigidBody3D
			if is_instance_valid(b) and b.visible and not b.freeze:
				b.global_position.x += d2.x
				b.global_position.z += d2.y

	# Pulse portal glow & check if the boat has sailed into any of the 3 monumental white portals!
	var boat_world := Vector3(_boat_pos_xz.x, 0.0, _boat_pos_xz.y)
	for i in range(_boon_gate_nodes.size()):
		var entry: Dictionary = _boon_gate_nodes[i]
		var gpos: Vector3 = entry["pos"]
		var pmat := entry.get("portal_mat") as StandardMaterial3D
		var dist := Vector2(boat_world.x - gpos.x, boat_world.z - gpos.z).length()
		if pmat != null:
			var proximity_boost := clampf(1.0 - dist / 28.0, 0.0, 1.0)
			pmat.emission_energy_multiplier = 3.6 + proximity_boost * 4.5 + 0.4 * sin(_scroll_time * 3.8 + float(i))
		if dist <= 8.2:
			_entering_portal_idx = i
			_portal_whiteout_elapsed = 0.0
			var am_portal := get_node_or_null("/root/AudioManager")
			if am_portal != null and am_portal.has_method("play_pickup"):
				am_portal.play_pickup("portal")
			return
