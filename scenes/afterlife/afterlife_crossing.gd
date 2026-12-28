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
var _boon_portal_flames: Array[MeshInstance3D] = []
var _boon_portal_lights: Array[Dictionary] = []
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
	_set_underwater_fog(false)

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
		we.environment.ambient_light_energy = 0.55
	else:
		# Deep moody Duat twilight with readable canyon walls, colossi, and aqueducts — never washed out.
		we.environment.fog_light_color = Color(0.030, 0.066, 0.100, 1.0)
		we.environment.fog_light_energy = 0.82
		we.environment.fog_density = 0.0068
		we.environment.fog_sky_affect = 0.0
		we.environment.ambient_light_color = Color(0.072, 0.132, 0.178, 1.0)
		we.environment.ambient_light_energy = 0.36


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

	# Monumental Duat Cathedral Lagoon architecture: canyon amphitheater behind the 3 portals,
	# towering eroded guardian colossi, tilting hieroglyphic obelisks, and overhead ruined aqueducts.
	_build_duat_megalithic_landmarks(scrolling_world, mats, rng)

	# Monumental Winged-Sun Underworld Gate approaching from z = -58.0 toward z = 0.0.
	_underworld_gate = Node3D.new()
	_underworld_gate.name = "UnderworldGate"
	_underworld_gate.position = Vector3(0.0, 0.0, gate_start_z)
	scrolling_world.add_child(_underworld_gate)
	_build_underworld_gate(_underworld_gate, mats)


func _populate_riverbank_segment(seg: Node3D, mats: Dictionary, rng: RandomNumberGenerator, idx: int) -> void:
	var pillar_shaft_tall := HighPolyMeshKit.make_fluted_column(0.92, 13.0, 14)
	var pillar_shaft_broken := HighPolyMeshKit.make_fluted_column(0.90, 6.2, 14)
	var fallen_drum := HighPolyMeshKit.make_fluted_column(0.86, 3.8, 12)

	var capital_mesh := CylinderMesh.new()
	capital_mesh.top_radius = 1.48
	capital_mesh.bottom_radius = 0.86
	capital_mesh.height = 1.1
	capital_mesh.radial_segments = 20

	var plinth_mesh := HighPolyMeshKit.make_beveled_box(Vector3(2.8, 1.8, 2.8), 0.18)
	var rune_torus := HighPolyMeshKit.make_torus(1.02, 0.15)
	var capital_torus := HighPolyMeshKit.make_torus(1.44, 0.13)
	var ledge_mesh := HighPolyMeshKit.make_beveled_box(Vector3(6.4, 2.8, 14.4), 0.30)
	var buttress_mesh := HighPolyMeshKit.make_beveled_box(Vector3(4.2, 26.0, 3.8), 0.28)
	var architrave_mesh := HighPolyMeshKit.make_beveled_box(Vector3(2.2, 1.5, 14.2), 0.18)
	var obelisk_shaft := CylinderMesh.new()
	obelisk_shaft.top_radius = 0.34
	obelisk_shaft.bottom_radius = 1.10
	obelisk_shaft.height = 14.5
	obelisk_shaft.radial_segments = 4
	var obelisk_tip := CylinderMesh.new()
	obelisk_tip.top_radius = 0.02
	obelisk_tip.bottom_radius = 0.36
	obelisk_tip.height = 1.25
	obelisk_tip.radial_segments = 4
	var obelisk_rune := HighPolyMeshKit.make_beveled_box(Vector3(0.24, 10.2, 0.14), 0.03)

	var reed_stalk := CylinderMesh.new()
	reed_stalk.top_radius = 0.03
	reed_stalk.bottom_radius = 0.075
	reed_stalk.height = 2.8
	reed_stalk.radial_segments = 8

	var reed_plume := SphereMesh.new()
	reed_plume.radius = 0.15
	reed_plume.height = 0.50
	reed_plume.radial_segments = 10
	reed_plume.rings = 6

	for side: float in [-1.0, 1.0]:
		var cliff_seed := (idx * 2 + (1 if side > 0.0 else 0)) % 9 + 1

		# 1. TOWERING INWARD-LEANING SUBTERRANEAN CANYON WALLS (28–45m high).
		# Positive Z-rot on right (+X) and negative Z-rot on left (-X) leans the upper cliff INWARD.
		var main_h := rng.randf_range(30.0, 42.0)
		var main_w := rng.randf_range(12.0, 16.5)
		var main_l := rng.randf_range(14.0, 17.5)
		var main_x := side * rng.randf_range(46.0, 51.0)
		var inward_lean := side * rng.randf_range(10.5, 15.5)
		var cliff_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, cliff_seed, Vector3(0.56, 0.64, 0.58))
		var cliff_mi := _add_mesh(
			seg,
			cliff_mesh,
			mats["obsidian_rock"],
			Vector3(main_x, main_h * 0.44 - 2.0, 0.0),
			Vector3(rng.randf_range(-4.0, 4.0), rng.randf_range(-16.0, 16.0), inward_lean),
			"CanyonWallMain",
			"rock"
		)
		cliff_mi.scale = Vector3(main_w, main_h, main_l)

		# Lower dark-basalt stratified cliff skirt hugging the waterline.
		var lower_h := rng.randf_range(15.0, 22.0)
		var lower_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, (cliff_seed + 4) % 9 + 1, Vector3(0.62, 0.58, 0.62))
		var lower_mi := _add_mesh(
			seg,
			lower_mesh,
			mats["basalt_dark"],
			Vector3(side * rng.randf_range(40.5, 43.5), lower_h * 0.36 - 2.4, rng.randf_range(-3.0, 3.0)),
			Vector3(0.0, rng.randf_range(-20.0, 20.0), side * rng.randf_range(6.0, 10.0)),
			"CanyonLowerStrata",
			"rock"
		)
		lower_mi.scale = Vector3(rng.randf_range(8.5, 11.5), lower_h, rng.randf_range(11.5, 14.5))

		# Dramatic overhanging upper crag spire (34–45m) framing the dark underworld sky.
		var crown_h := rng.randf_range(14.0, 20.0)
		var crown_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, (cliff_seed + 6) % 9 + 1, Vector3(0.70, 0.54, 0.64))
		var crown_mi := _add_mesh(
			seg,
			crown_mesh,
			mats["obsidian_rock"],
			Vector3(side * rng.randf_range(39.0, 43.0), rng.randf_range(31.0, 38.5), rng.randf_range(-4.0, 4.0)),
			Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(-25.0, 25.0), side * rng.randf_range(16.0, 23.0)),
			"CanyonCrownOverhang",
			"rock"
		)
		crown_mi.scale = Vector3(rng.randf_range(9.5, 13.5), crown_h, rng.randf_range(10.0, 14.0))

		# Carved dark-sandstone megalithic cliff buttress embedded into the canyon face.
		_add_mesh(
			seg,
			buttress_mesh,
			mats["dark_sandstone"],
			Vector3(side * 42.5, 12.0, -3.5 * side),
			Vector3(0.0, 0.0, side * 9.5),
			"CanyonSandstoneButtress",
			"stone"
		)

		# Stepped shoreline sandstone quay ledge (kept clear of boat's [-34, 34] sailing zone).
		_add_mesh(seg, ledge_mesh, mats["dark_sandstone"], Vector3(side * 39.2, 0.25, 0.0), Vector3.ZERO, "ShoreLedge", "stone")

		# 2. SUBMERGED BROKEN DORIC / EGYPTIAN COLONNADES rising out of the water along the edges.
		var pillar_x := side * 36.2
		var is_broken_col := ((idx + (1 if side > 0.0 else 0)) % 3 == 1)
		_add_mesh(seg, plinth_mesh, mats["weathered_stone"], Vector3(pillar_x, -0.4, 0.0), Vector3.ZERO, "ColonnadePlinth", "stone")
		if is_broken_col:
			# Snapped & tilted ancient column emerging from the water with a sunken fallen drum beside it.
			var tilt_z := side * rng.randf_range(4.0, 9.5)
			var tilt_x := rng.randf_range(-6.0, 6.0)
			_add_mesh(seg, pillar_shaft_broken, mats["dark_sandstone"], Vector3(pillar_x, 3.0, 0.0), Vector3(tilt_x, 0.0, tilt_z), "BrokenColShaft", "stone")
			_add_mesh(seg, rune_torus, mats["cyan_glow"], Vector3(pillar_x, 2.2, 0.0), Vector3(tilt_x, 0.0, tilt_z), "BrokenColRune", "rune")
			_add_mesh(
				seg,
				fallen_drum,
				mats["weathered_stone"],
				Vector3(pillar_x - side * 2.2, -0.35, 2.6 * side),
				Vector3(78.0, rng.randf_range(15.0, 65.0), 12.0),
				"SubmergedFallenDrum",
				"stone"
			)
		else:
			# Towering intact fluted temple column with gilded capital & rune band.
			_add_mesh(seg, pillar_shaft_tall, mats["dark_sandstone"], Vector3(pillar_x, 6.8, 0.0), Vector3.ZERO, "ColonnadeShaft", "stone")
			_add_mesh(seg, capital_mesh, mats["gold"], Vector3(pillar_x, 13.7, 0.0), Vector3.ZERO, "ColonnadeCapital", "metal")
			_add_mesh(seg, capital_torus, mats["gold"], Vector3(pillar_x, 14.2, 0.0), Vector3.ZERO, "ColonnadeCapitalRim", "metal")
			var rune_mat: Material = mats["cyan_glow"] if ((idx + int(side > 0.0)) % 2 == 0) else mats["gold_glow"]
			_add_mesh(seg, rune_torus, rune_mat, Vector3(pillar_x, 5.4, 0.0), Vector3.ZERO, "ColonnadeRuneBand", "rune")
			# Broken stone architrave lintel spanning along the upper colonnade.
			if idx % 2 == 0:
				_add_mesh(seg, architrave_mesh, mats["dark_sandstone"], Vector3(pillar_x, 15.1, 0.0), Vector3.ZERO, "ColonnadeArchitrave", "stone")

		# 3. TILTING HIEROGLYPHIC OBELISKS emerging on alternating segments.
		if (idx + (0 if side < 0.0 else 1)) % 2 == 0:
			var ob_root := Node3D.new()
			ob_root.name = "TiltingObelisk_%s" % ("L" if side < 0.0 else "R")
			ob_root.position = Vector3(side * 37.8, -0.6, -5.0 * side)
			ob_root.rotation_degrees = Vector3(rng.randf_range(-7.0, 7.0), 45.0, side * rng.randf_range(7.0, 14.0))
			seg.add_child(ob_root)
			_add_mesh(ob_root, obelisk_shaft, mats["obsidian_rock"], Vector3(0.0, 7.25, 0.0), Vector3.ZERO, "ObeliskShaft", "stone")
			_add_mesh(ob_root, obelisk_tip, mats["gold_glow"], Vector3(0.0, 15.12, 0.0), Vector3.ZERO, "ObeliskPyramidion", "metal")
			var ob_glow: Material = mats["cyan_glow"] if (idx % 2 == 0) else mats["gold_glow"]
			_add_mesh(ob_root, obelisk_rune, ob_glow, Vector3(-side * 0.56, 6.8, 0.0), Vector3(0.0, 90.0, 0.0), "ObeliskRuneStrip", "rune")

		# 4. Warm flickering Anubis Torch Brazier perched on the quay ledge (outside sailing lane).
		_build_anubis_brazier(seg, mats, Vector3(side * 35.6, 0.85, 4.2 * side), side, idx)

		# Glowing spectral Duat reeds tucked along the dark canyon shoreline.
		for r_i in range(4):
			var rx := side * rng.randf_range(34.8, 37.8)
			var rz := rng.randf_range(-5.8, 5.8)
			var tilt_x := rng.randf_range(-10.0, 10.0)
			var tilt_z := side * rng.randf_range(-12.0, -3.0)
			var stalk_pos := Vector3(rx, 1.05, rz)
			_add_mesh(seg, reed_stalk, mats["reed_stem"], stalk_pos, Vector3(tilt_x, 0.0, tilt_z), "ReedStalk", "foliage")
			var tip_mat: Material = mats["cyan_glow"] if (r_i % 2 == 0) else mats["emerald_glow"]
			_add_mesh(seg, reed_plume, tip_mat, stalk_pos + Vector3(-side * 0.12, 1.35, 0.0), Vector3.ZERO, "ReedPlume")


func _build_duat_megalithic_landmarks(parent: Node3D, mats: Dictionary, rng: RandomNumberGenerator) -> void:
	var landmarks := Node3D.new()
	landmarks.name = "DuatMegalithicLandmarks"
	parent.add_child(landmarks)

	# 1. BACK AMPHITHEATER CANYON CLIFFS enclosing the Cathedral Lagoon behind the 3 portals (z = -66..-78m).
	var back_count := 9
	for b_i in range(back_count):
		var t := float(b_i) / float(back_count - 1)
		var ang := lerpf(-0.46 * PI, 0.46 * PI, t)
		var bx := sin(ang) * 48.0
		var bz := -54.0 - cos(ang) * 23.0
		var bh := rng.randf_range(34.0, 46.0)
		var bw := rng.randf_range(15.0, 21.0)
		var bd := rng.randf_range(11.0, 15.0)
		var b_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, (b_i % 9) + 1, Vector3(0.60, 0.64, 0.56))
		var b_mi := _add_mesh(
			landmarks,
			b_mesh,
			mats["obsidian_rock"] if (b_i % 2 == 0) else mats["basalt_dark"],
			Vector3(bx, bh * 0.44 - 2.0, bz),
			Vector3(rng.randf_range(8.0, 14.0), rad_to_deg(-ang), rng.randf_range(-5.0, 5.0)),
			"CathedralBackCliff_%d" % b_i,
			"rock"
		)
		b_mi.scale = Vector3(bw, bh, bd)

	# 2. TOWERING ERODED GUARDIAN STATUES (Anubis/Osiris Colossi) flanking the river bottleneck & lagoon.
	# Wide open 60m+ channel between them so boat steering is completely unobstructed!
	_build_guardian_colossus(landmarks, mats, Vector3(-34.5, -0.5, -16.0), 68.0, 1.15, "GuardianColossus_BottleneckL")
	_build_guardian_colossus(landmarks, mats, Vector3(34.5, -0.5, -16.0), -68.0, 1.15, "GuardianColossus_BottleneckR")
	_build_guardian_colossus(landmarks, mats, Vector3(-38.5, -0.5, -42.0), 48.0, 1.0, "GuardianColossus_LagoonL")
	_build_guardian_colossus(landmarks, mats, Vector3(38.5, -0.5, -42.0), -48.0, 1.0, "GuardianColossus_LagoonR")

	# 3. RUINED STONE AQUEDUCT ARCHWAYS spanning high overhead (y = 19–28m, generous clearance above the boat!).
	var aqueduct_z_positions: Array[float] = [-6.0, -28.0]
	for aq_i in range(aqueduct_z_positions.size()):
		var az := aqueduct_z_positions[aq_i]
		_build_overhead_aqueduct_arch(landmarks, mats, az, 76.0, 19.5 + float(aq_i) * 1.8, false, "OverheadAqueduct_%d" % aq_i)
	# Partially collapsed ruined aqueduct behind the starting area for silhouette drama.
	_build_overhead_aqueduct_arch(landmarks, mats, 16.0, 76.0, 18.5, true, "RuinedAqueduct_South")

	# 4. SOUTHERN AMPHITHEATER CANYON ENCLOSURE (+Z behind the boat, z = +28..+68m) for a full 360° underground lagoon.
	_build_southern_canyon_enclosure(landmarks, mats, rng)


func _build_southern_canyon_enclosure(parent: Node3D, mats: Dictionary, rng: RandomNumberGenerator) -> void:
	var south_root := Node3D.new()
	south_root.name = "SouthernCanyonEnclosure"
	parent.add_child(south_root)

	# 1. Primary curving southern amphitheater cliffs (32–45m tall, inward-leaning toward -Z/lagoon).
	# Spans x = -47.5..+47.5m and z = +36..+68m, overlapping seamlessly with the E/W riverbank cliffs.
	var main_count := 11
	for i in range(main_count):
		var t := float(i) / float(main_count - 1)
		var ang := lerpf(-0.50 * PI, 0.50 * PI, t)
		var sx := sin(ang) * 47.5
		var sz := 36.0 + cos(ang) * 24.0
		var sh := rng.randf_range(33.0, 45.0)
		var sw := rng.randf_range(15.0, 21.0)
		var sd := rng.randf_range(12.0, 16.0)
		var cliff_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, ((i + 3) % 9) + 1, Vector3(0.60, 0.64, 0.56))
		var cliff_mi := _add_mesh(
			south_root,
			cliff_mesh,
			mats["obsidian_rock"] if (i % 2 == 0) else mats["basalt_dark"],
			Vector3(sx, sh * 0.44 - 2.0, sz),
			Vector3(rng.randf_range(-14.5, -9.0), rad_to_deg(ang), rng.randf_range(-4.5, 4.5)),
			"SouthAmphitheaterCliff_%d" % i,
			"rock"
		)
		cliff_mi.scale = Vector3(sw, sh, sd)

	# Corner-sealing cliffs bridging the straight E/W canyon walls into the southern curve (zero peek-through gaps).
	for side: float in [-1.0, 1.0]:
		for c_i in range(2):
			var cz := 42.0 + float(c_i) * 9.5
			var ch := rng.randf_range(32.0, 41.0)
			var corner_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, ((c_i * 3 + (1 if side > 0.0 else 5)) % 9) + 1, Vector3(0.58, 0.62, 0.58))
			var corner_mi := _add_mesh(
				south_root,
				corner_mesh,
				mats["obsidian_rock"],
				Vector3(side * (47.5 - float(c_i) * 2.5), ch * 0.44 - 2.0, cz),
				Vector3(rng.randf_range(-6.0, -3.0), side * rng.randf_range(12.0, 26.0), side * rng.randf_range(10.0, 14.0)),
				"SouthCornerSeal_%s_%d" % ["L" if side < 0.0 else "R", c_i],
				"rock"
			)
			corner_mi.scale = Vector3(rng.randf_range(13.0, 16.5), ch, rng.randf_range(13.0, 16.5))

	# 2. Lower stratified dark-basalt cliff skirt hugging the southern waterline (z = +33..+53m).
	var skirt_count := 9
	for s_i in range(skirt_count):
		var st := float(s_i) / float(skirt_count - 1)
		var sang := lerpf(-0.46 * PI, 0.46 * PI, st)
		var lx := sin(sang) * 42.5
		var lz := 33.0 + cos(sang) * 19.5
		var lh := rng.randf_range(16.0, 23.0)
		var lower_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, ((s_i + 6) % 9) + 1, Vector3(0.64, 0.58, 0.62))
		var lower_mi := _add_mesh(
			south_root,
			lower_mesh,
			mats["basalt_dark"] if (s_i % 2 == 0) else mats["dark_sandstone"],
			Vector3(lx, lh * 0.36 - 2.4, lz),
			Vector3(rng.randf_range(-10.0, -5.5), rad_to_deg(sang), rng.randf_range(-4.0, 4.0)),
			"SouthLowerStrata_%d" % s_i,
			"rock"
		)
		lower_mi.scale = Vector3(rng.randf_range(11.0, 15.0), lh, rng.randf_range(10.0, 13.5))

	# 3. Dramatic overhanging upper crag spires (y = 32..39m) framing the southern cathedral dome.
	var crown_count := 7
	for cr_i in range(crown_count):
		var ct := float(cr_i) / float(crown_count - 1)
		var cang := lerpf(-0.42 * PI, 0.42 * PI, ct)
		var cx := sin(cang) * 41.0
		var cz := 32.0 + cos(cang) * 20.5
		var cr_h := rng.randf_range(14.0, 20.0)
		var crown_mesh := HighPolyMeshKit.make_sculpted_rock(1.0, ((cr_i + 2) % 9) + 1, Vector3(0.70, 0.54, 0.64))
		var crown_mi := _add_mesh(
			south_root,
			crown_mesh,
			mats["obsidian_rock"],
			Vector3(cx, rng.randf_range(31.5, 38.5), cz),
			Vector3(rng.randf_range(-22.0, -16.0), rad_to_deg(cang), rng.randf_range(-5.0, 5.0)),
			"SouthCrownOverhang_%d" % cr_i,
			"rock"
		)
		crown_mi.scale = Vector3(rng.randf_range(11.5, 15.5), cr_h, rng.randf_range(10.5, 14.0))

	# 4. Carved dark-sandstone megalithic buttresses embedded into the southern canyon face.
	var buttress_mesh := HighPolyMeshKit.make_beveled_box(Vector3(4.6, 28.0, 4.2), 0.28)
	for b_i in range(5):
		var bt := float(b_i) / 4.0
		var bang := lerpf(-0.36 * PI, 0.36 * PI, bt)
		var bx := sin(bang) * 43.0
		var bz := 33.5 + cos(bang) * 20.5
		_add_mesh(
			south_root,
			buttress_mesh,
			mats["dark_sandstone"],
			Vector3(bx, 12.5, bz),
			Vector3(-9.5, rad_to_deg(bang), 0.0),
			"SouthSandstoneButtress_%d" % b_i,
			"stone"
		)

	# 5. Submerged broken & intact fluted Egyptian columns curving along the southern rim (z >= +34m, clear of boat).
	var col_tall := HighPolyMeshKit.make_fluted_column(0.92, 13.0, 14)
	var col_broken := HighPolyMeshKit.make_fluted_column(0.90, 6.4, 14)
	var fallen_drum := HighPolyMeshKit.make_fluted_column(0.86, 3.8, 12)
	var plinth_mesh := HighPolyMeshKit.make_beveled_box(Vector3(2.8, 1.8, 2.8), 0.18)
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 1.48
	cap_mesh.bottom_radius = 0.86
	cap_mesh.height = 1.1
	cap_mesh.radial_segments = 20
	var cap_torus := HighPolyMeshKit.make_torus(1.44, 0.13)
	var rune_torus := HighPolyMeshKit.make_torus(1.02, 0.15)

	var col_count := 7
	for ci in range(col_count):
		var ct := float(ci) / float(col_count - 1)
		var cang := lerpf(-0.40 * PI, 0.40 * PI, ct)
		var col_x := sin(cang) * 38.0
		var col_z := 29.5 + cos(cang) * 17.0
		_add_mesh(south_root, plinth_mesh, mats["weathered_stone"], Vector3(col_x, -0.4, col_z), Vector3(0.0, rad_to_deg(cang), 0.0), "SouthColPlinth_%d" % ci, "stone")
		if ci % 2 == 1:
			var tilt_x := rng.randf_range(-9.5, -4.5)
			var tilt_z := rng.randf_range(-7.5, 7.5)
			_add_mesh(south_root, col_broken, mats["dark_sandstone"], Vector3(col_x, 3.1, col_z), Vector3(tilt_x, rad_to_deg(cang), tilt_z), "SouthBrokenCol_%d" % ci, "stone")
			_add_mesh(south_root, rune_torus, mats["cyan_glow"], Vector3(col_x, 2.3, col_z), Vector3(tilt_x, rad_to_deg(cang), tilt_z), "SouthBrokenColRune_%d" % ci, "rune")
			var inward_dir := Vector3(-sin(cang), 0.0, -cos(cang))
			_add_mesh(
				south_root,
				fallen_drum,
				mats["weathered_stone"],
				Vector3(col_x, -0.35, col_z) + inward_dir * 2.4,
				Vector3(78.0, rad_to_deg(cang) + rng.randf_range(15.0, 55.0), 12.0),
				"SouthFallenDrum_%d" % ci,
				"stone"
			)
		else:
			_add_mesh(south_root, col_tall, mats["dark_sandstone"], Vector3(col_x, 6.8, col_z), Vector3.ZERO, "SouthColShaft_%d" % ci, "stone")
			_add_mesh(south_root, cap_mesh, mats["gold"], Vector3(col_x, 13.7, col_z), Vector3.ZERO, "SouthColCapital_%d" % ci, "metal")
			_add_mesh(south_root, cap_torus, mats["gold"], Vector3(col_x, 14.2, col_z), Vector3.ZERO, "SouthColCapitalRim_%d" % ci, "metal")
			var rmat: Material = mats["gold_glow"] if (ci % 4 == 0) else mats["cyan_glow"]
			_add_mesh(south_root, rune_torus, rmat, Vector3(col_x, 5.4, col_z), Vector3.ZERO, "SouthColRune_%d" % ci, "rune")

	# 6. Tilted hieroglyphic obelisks rising from the southern shadows (z = +36..+49m).
	var ob_shaft := CylinderMesh.new()
	ob_shaft.top_radius = 0.34
	ob_shaft.bottom_radius = 1.12
	ob_shaft.height = 15.0
	ob_shaft.radial_segments = 4
	var ob_tip := CylinderMesh.new()
	ob_tip.top_radius = 0.02
	ob_tip.bottom_radius = 0.36
	ob_tip.height = 1.3
	ob_tip.radial_segments = 4
	var ob_rune := HighPolyMeshKit.make_beveled_box(Vector3(0.24, 10.6, 0.14), 0.03)
	var ob_angles: Array[float] = [-0.32 * PI, -0.11 * PI, 0.11 * PI, 0.32 * PI]
	for oi in range(ob_angles.size()):
		var oang := ob_angles[oi]
		var ob_root := Node3D.new()
		ob_root.name = "SouthTiltedObelisk_%d" % oi
		ob_root.position = Vector3(sin(oang) * 39.5, -0.6, 31.0 + cos(oang) * 18.0)
		ob_root.rotation_degrees = Vector3(rng.randf_range(-12.0, -5.0), rad_to_deg(oang) + 45.0, rng.randf_range(-9.0, 9.0))
		south_root.add_child(ob_root)
		_add_mesh(ob_root, ob_shaft, mats["obsidian_rock"], Vector3(0.0, 7.5, 0.0), Vector3.ZERO, "ObeliskShaft", "stone")
		_add_mesh(ob_root, ob_tip, mats["gold_glow"], Vector3(0.0, 15.65, 0.0), Vector3.ZERO, "ObeliskPyramidion", "metal")
		var ob_glow: Material = mats["gold_glow"] if (oi % 2 == 0) else mats["cyan_glow"]
		_add_mesh(ob_root, ob_rune, ob_glow, Vector3(0.0, 7.0, -0.56), Vector3.ZERO, "ObeliskRuneStrip", "rune")

	# 7. Flickering golden Anubis braziers lining the southern shoreline (facing inward toward the boat).
	var brazier_plinth := HighPolyMeshKit.make_beveled_box(Vector3(3.2, 2.2, 3.2), 0.20)
	var brazier_angles: Array[float] = [-0.36 * PI, -0.18 * PI, 0.0, 0.18 * PI, 0.36 * PI]
	for bi in range(brazier_angles.size()):
		var bang := brazier_angles[bi]
		var bx := sin(bang) * 36.2
		var bz := 28.5 + cos(bang) * 16.0
		_add_mesh(south_root, brazier_plinth, mats["dark_sandstone"], Vector3(bx, -0.2, bz), Vector3(0.0, rad_to_deg(bang), 0.0), "SouthBrazierQuay_%d" % bi, "stone")
		_build_anubis_brazier(south_root, mats, Vector3(bx, 0.85, bz), 1.0, bi, rad_to_deg(bang) + 180.0)


func _build_guardian_colossus(parent: Node3D, mats: Dictionary, pos: Vector3, yaw_deg: float, s: float, node_name: String) -> void:
	var colossus := Node3D.new()
	colossus.name = node_name
	colossus.position = pos
	colossus.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	colossus.scale = Vector3.ONE * s
	parent.add_child(colossus)

	# Stepped obsidian throne plinth rising out of the river.
	var base_plinth := HighPolyMeshKit.make_beveled_box(Vector3(6.8, 3.6, 6.8), 0.28)
	var mid_plinth := HighPolyMeshKit.make_beveled_box(Vector3(5.2, 2.2, 5.4), 0.22)
	_add_mesh(colossus, base_plinth, mats["obsidian_rock"], Vector3(0.0, 1.2, 0.0), Vector3.ZERO, "ThroneBase", "stone")
	_add_mesh(colossus, mid_plinth, mats["dark_sandstone"], Vector3(0.0, 3.8, 0.0), Vector3.ZERO, "ThroneMid", "stone")

	# Monumental fluted legs & eroded sarcophagus torso.
	var leg_mesh := HighPolyMeshKit.make_fluted_column(0.95, 5.8, 10)
	_add_mesh(colossus, leg_mesh, mats["weathered_stone"], Vector3(-1.15, 7.6, 0.2), Vector3.ZERO, "ColossusLegL", "stone")
	_add_mesh(colossus, leg_mesh, mats["weathered_stone"], Vector3(1.15, 7.6, 0.2), Vector3.ZERO, "ColossusLegR", "stone")

	var torso := HighPolyMeshKit.make_beveled_box(Vector3(4.2, 6.2, 2.6), 0.34)
	_add_mesh(colossus, torso, mats["weathered_stone"], Vector3(0.0, 13.0, 0.0), Vector3(0.0, 0.0, 0.0), "ColossusTorso", "stone")

	# Gilded broad collar (Usekh) & crossed ceremonial arms holding a glowing cyan ankh/staff.
	var collar := HighPolyMeshKit.make_torus(1.95, 0.32)
	_add_mesh(colossus, collar, mats["gold"], Vector3(0.0, 15.6, 0.15), Vector3(12.0, 0.0, 0.0), "ColossusCollar", "metal")
	var shoulder := HighPolyMeshKit.make_beveled_box(Vector3(5.4, 1.4, 2.2), 0.24)
	_add_mesh(colossus, shoulder, mats["dark_sandstone"], Vector3(0.0, 15.4, -0.05), Vector3.ZERO, "ColossusShoulders", "stone")

	var arm := HighPolyMeshKit.make_beveled_box(Vector3(3.4, 0.85, 0.95), 0.14)
	_add_mesh(colossus, arm, mats["weathered_stone"], Vector3(0.0, 13.2, 1.38), Vector3(0.0, 0.0, 22.0), "CrossedArmL", "stone")
	_add_mesh(colossus, arm, mats["weathered_stone"], Vector3(0.0, 13.2, 1.52), Vector3(0.0, 0.0, -22.0), "CrossedArmR", "stone")

	# Towering Jackal/Pharaoh head with Nemes headdress, gilded ears, and piercing glowing eyes.
	var head := HighPolyMeshKit.make_beveled_box(Vector3(2.2, 2.5, 2.5), 0.24)
	_add_mesh(colossus, head, mats["obsidian_rock"], Vector3(0.0, 17.6, 0.25), Vector3(6.0, 0.0, 0.0), "ColossusHead", "stone")
	var snout := HighPolyMeshKit.make_beveled_box(Vector3(1.05, 0.95, 1.9), 0.16)
	_add_mesh(colossus, snout, mats["obsidian_rock"], Vector3(0.0, 17.25, 1.75), Vector3(10.0, 0.0, 0.0), "ColossusSnout", "stone")
	var nemes := HighPolyMeshKit.make_beveled_box(Vector3(3.5, 3.2, 1.4), 0.22)
	_add_mesh(colossus, nemes, mats["lapis"], Vector3(0.0, 17.2, -0.55), Vector3(0.0, 0.0, 0.0), "ColossusNemes", "stone")

	var ear := HighPolyMeshKit.make_horn(0.32, 2.35, 0.14)
	_add_mesh(colossus, ear, mats["gold"], Vector3(-0.72, 18.6, 0.0), Vector3(-6.0, 0.0, 9.0), "ColossusEarL", "metal")
	_add_mesh(colossus, ear, mats["gold"], Vector3(0.72, 18.6, 0.0), Vector3(-6.0, 0.0, -9.0), "ColossusEarR", "metal")

	var eye := SphereMesh.new()
	eye.radius = 0.20
	eye.height = 0.32
	for ex in [-0.52, 0.52]:
		_add_mesh(colossus, eye, mats["amber_flame"], Vector3(ex, 17.85, 1.48), Vector3.ZERO, "ColossusEye")

	# Glowing vertical rune staff planted at the statue's feet.
	var staff := CylinderMesh.new()
	staff.top_radius = 0.16
	staff.bottom_radius = 0.18
	staff.height = 14.8
	staff.radial_segments = 12
	_add_mesh(colossus, staff, mats["gold"], Vector3(2.2, 9.2, 1.6), Vector3.ZERO, "ColossusStaff", "metal")
	var staff_orb := HighPolyMeshKit.make_torus(0.62, 0.14)
	_add_mesh(colossus, staff_orb, mats["cyan_glow"], Vector3(2.2, 16.9, 1.6), Vector3(90.0, 0.0, 0.0), "ColossusStaffAnkh", "rune")


func _build_overhead_aqueduct_arch(parent: Node3D, mats: Dictionary, z_pos: float, span: float, spring_y: float, broken: bool, node_name: String) -> void:
	var aq := Node3D.new()
	aq.name = node_name
	aq.position = Vector3(0.0, 0.0, z_pos)
	parent.add_child(aq)

	var pier_mesh := HighPolyMeshKit.make_beveled_box(Vector3(4.6, spring_y + 4.0, 4.6), 0.28)
	var pier_cap := HighPolyMeshKit.make_beveled_box(Vector3(5.6, 1.4, 5.4), 0.18)
	for side: float in [-1.0, 1.0]:
		var px := side * (span * 0.5)
		_add_mesh(aq, pier_mesh, mats["dark_sandstone"], Vector3(px, (spring_y + 4.0) * 0.5 - 2.0, 0.0), Vector3.ZERO, "AqueductPier", "stone")
		_add_mesh(aq, pier_cap, mats["gold"], Vector3(px, spring_y + 0.4, 0.0), Vector3.ZERO, "AqueductPierCap", "metal")

	if broken:
		# Dramatic collapsed/ruined aqueduct stubs jutting inward from both canyon walls.
		var stub := HighPolyMeshKit.make_beveled_box(Vector3(18.0, 2.6, 3.6), 0.24)
		for side: float in [-1.0, 1.0]:
			_add_mesh(aq, stub, mats["weathered_stone"], Vector3(side * (span * 0.5 - 9.0), spring_y + 2.2, 0.0), Vector3(0.0, 0.0, side * -12.0), "BrokenAqueductStub", "stone")
	else:
		# Monumental curved stone aqueduct arch spanning high overhead (apex at spring_y + 8.5m).
		var arch_stone := HighPolyMeshKit.make_curved_arch(span, 8.2, 2.2, 3.8, 24)
		_add_mesh(aq, arch_stone, mats["dark_sandstone"], Vector3(0.0, spring_y, 0.0), Vector3.ZERO, "AqueductArchSpan", "stone")
		var arch_trim := HighPolyMeshKit.make_curved_arch(span + 0.6, 8.9, 0.65, 4.1, 24)
		_add_mesh(aq, arch_trim, mats["gold"], Vector3(0.0, spring_y + 0.2, 0.0), Vector3.ZERO, "AqueductGoldTrim", "metal")

		# Upper weathered aqueduct channel deck & crenellated parapet blocks along the top.
		var deck := HighPolyMeshKit.make_beveled_box(Vector3(span * 0.72, 1.6, 3.4), 0.18)
		_add_mesh(aq, deck, mats["weathered_stone"], Vector3(0.0, spring_y + 8.8, 0.0), Vector3.ZERO, "AqueductChannelDeck", "stone")

		# Glowing golden/cyan keystone medallion hanging at the high center apex.
		var keystone := HighPolyMeshKit.make_torus(1.85, 0.24)
		_add_mesh(aq, keystone, mats["gold"], Vector3(0.0, spring_y + 6.8, 1.85), Vector3(90.0, 0.0, 0.0), "AqueductKeystoneRing", "metal")
		var keystone_gem := SphereMesh.new()
		keystone_gem.radius = 0.72
		keystone_gem.height = 1.44
		_add_mesh(aq, keystone_gem, mats["cyan_glow"], Vector3(0.0, spring_y + 6.8, 1.90), Vector3.ZERO, "AqueductKeystoneGem", "rune")


func _build_anubis_brazier(parent: Node3D, mats: Dictionary, pos: Vector3, side: float, idx: int, yaw_override_deg: float = NAN) -> void:
	var brazier := Node3D.new()
	brazier.name = "AnubisBrazier_%s_%d" % ["L" if side < 0.0 else "R", idx]
	brazier.position = pos
	var yaw_deg := (90.0 if side < 0.0 else -90.0) if is_nan(yaw_override_deg) else yaw_override_deg
	brazier.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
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
	flame.radius = 0.36
	flame.height = 0.98
	flame.radial_segments = 12
	flame.rings = 8
	var f_mat: Material = mats["amber_flame"] if (idx % 3 != 2) else mats["cyan_glow"]
	var f_mi := _add_mesh(brazier, flame, f_mat, Vector3(0.0, 3.88, 0.06), Vector3.ZERO, "SoulFlame")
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
			var flicker := 1.0 + 0.18 * sin(_scroll_time * 7.8 + float(i) * 1.7)
			flame.scale = Vector3(1.0 + 0.06 * cos(_scroll_time * 6.3 + float(i)), flicker, 1.0)
	for j in range(_boon_portal_flames.size()):
		var pflame := _boon_portal_flames[j]
		if is_instance_valid(pflame):
			var pflicker := 1.0 + 0.22 * sin(_scroll_time * 8.6 + float(j) * 1.9)
			pflame.scale = Vector3(1.0 + 0.08 * cos(_scroll_time * 6.9 + float(j)), pflicker, 1.0)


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

	# 3. Warm flickering amber-gold brazier pyre lights lining the canyon ledges, guardian colossi & southern amphitheater.
	var bank_z_positions: Array[float] = [-42.0, -18.0, 4.0]
	var bank_idx := 0
	for bz: float in bank_z_positions:
		for side: float in [-1.0, 1.0]:
			_add_duat_accent_light(
				_ambiance_root,
				"CanyonBrazierPyreLight_%d" % bank_idx,
				Vector3(side * 33.5, 6.2, bz),
				Color(1.0, 0.50, 0.14, 1.0),
				3.2,
				28.0,
				1.35,
				0.65,
				5.6 + float(bank_idx) * 0.5,
				float(bank_idx) * 1.4
			)
			bank_idx += 1

	# Southern amphitheater brazier pyre lights illuminating the enclosed cliffs & obelisks behind the player.
	var south_brazier_lights: Array[Vector3] = [
		Vector3(-28.0, 6.5, 34.0),
		Vector3(0.0, 7.0, 43.0),
		Vector3(28.0, 6.5, 34.0),
	]
	for sb_i in range(south_brazier_lights.size()):
		_add_duat_accent_light(
			_ambiance_root,
			"SouthBrazierPyreLight_%d" % sb_i,
			south_brazier_lights[sb_i],
			Color(1.0, 0.54, 0.18, 1.0),
			3.0,
			32.0,
			1.3,
			0.58,
			5.4 + float(sb_i) * 0.6,
			float(sb_i) * 1.9
		)

	# 3b. Subtle low-altitude bioluminescent teal/cyan upward river glow pools (high contrast, never bright/washed out).
	var cyan_pool_positions: Array[Vector3] = [
		Vector3(-24.0, 1.2, -30.0),
		Vector3(24.0, 1.2, -30.0),
		Vector3(0.0, 1.1, -18.0),
		Vector3(-26.0, 1.2, 2.0),
		Vector3(26.0, 1.2, 2.0),
		Vector3(-18.0, 1.4, 30.0),
		Vector3(18.0, 1.4, 30.0),
	]
	for cp_i in range(cyan_pool_positions.size()):
		_add_duat_accent_light(
			_ambiance_root,
			"RiverBiolumUpGlow_%d" % cp_i,
			cyan_pool_positions[cp_i],
			Color(0.08, 0.84, 0.88, 1.0),
			1.55,
			25.0,
			1.35,
			0.25,
			2.3 + float(cp_i) * 0.35,
			float(cp_i) * 1.8
		)

	# 3c. Subtle warm-gold & soft-teal upper canyon rim fill lights so the sculpted cliff strata,
	# guardian colossi, colonnades, and overhead aqueducts read clearly while preserving dark underworld contrast.
	var gold_rim_positions: Array[Vector3] = [
		Vector3(-32.0, 21.0, -34.0),
		Vector3(32.0, 21.0, -34.0),
		Vector3(-32.0, 21.0, -8.0),
		Vector3(32.0, 21.0, -8.0),
		Vector3(-30.0, 20.5, 22.0),
		Vector3(30.0, 20.5, 22.0),
	]
	for gr_i in range(gold_rim_positions.size()):
		_add_duat_accent_light(
			_ambiance_root,
			"CanyonGoldRimFill_%d" % gr_i,
			gold_rim_positions[gr_i],
			Color(1.0, 0.70, 0.34, 1.0),
			1.45,
			38.0,
			1.30,
			0.14,
			1.6 + float(gr_i) * 0.25,
			float(gr_i) * 1.1
		)

	var teal_rim_positions: Array[Vector3] = [
		Vector3(0.0, 26.0, -52.0),
		Vector3(0.0, 25.0, -16.0),
		Vector3(0.0, 24.0, 30.0),
	]
	for tr_i in range(teal_rim_positions.size()):
		_add_duat_accent_light(
			_ambiance_root,
			"CanyonTealRimFill_%d" % tr_i,
			teal_rim_positions[tr_i],
			Color(0.16, 0.72, 0.82, 1.0),
			1.35,
			46.0,
			1.25,
			0.12,
			1.3 + float(tr_i) * 0.3,
			float(tr_i) * 2.0
		)

	# Shared soft radial glow texture for additive GPUParticles3D layers.
	var glow_tex := _make_radial_glow_texture()

	# 4a. Above-river GPUParticles3D: rising ethereal turquoise-and-gold Duat soul-wisps across the whole lagoon.
	var wisps := GPUParticles3D.new()
	wisps.name = "DuatSoulWisps"
	wisps.position = Vector3(0.0, 0.4, -18.0)
	wisps.amount = 135
	wisps.lifetime = 6.2
	wisps.preprocess = 2.8
	wisps.emitting = true
	wisps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wisps.visibility_aabb = AABB(Vector3(-42.0, -2.0, -56.0), Vector3(84.0, 32.0, 108.0))

	var wisp_proc := ParticleProcessMaterial.new()
	wisp_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	wisp_proc.emission_box_extents = Vector3(34.0, 0.5, 44.0)
	wisp_proc.direction = Vector3(0.0, 1.0, 0.12)
	wisp_proc.spread = 28.0
	wisp_proc.initial_velocity_min = 0.55
	wisp_proc.initial_velocity_max = 1.45
	wisp_proc.gravity = Vector3(0.0, 0.14, 0.22)
	wisp_proc.scale_min = 0.65
	wisp_proc.scale_max = 1.75
	wisp_proc.turbulence_enabled = true
	wisp_proc.turbulence_noise_strength = 0.90
	wisp_proc.turbulence_noise_scale = 3.4
	wisp_proc.turbulence_noise_speed_random = 0.4
	wisp_proc.color_initial_ramp = _make_gradient_tex_1d([
		Color(0.16, 0.96, 0.90, 1.0),
		Color(0.24, 0.88, 1.0, 1.0),
		Color(1.0, 0.78, 0.30, 1.0),
	], [0.0, 0.62, 1.0])
	wisp_proc.color_ramp = _make_gradient_tex_1d([
		Color(0.22, 0.95, 0.92, 0.0),
		Color(0.30, 0.98, 0.95, 0.82),
		Color(1.0, 0.84, 0.42, 0.68),
		Color(0.18, 0.78, 0.85, 0.0),
	], [0.0, 0.22, 0.70, 1.0])
	wisps.process_material = wisp_proc
	wisps.draw_pass_1 = _make_additive_particle_quad(Vector2(0.44, 0.44), glow_tex)
	_ambiance_root.add_child(wisps)

	# 4b. Above-river GPUParticles3D: drifting underworld ember-sparks & ghostly mist motes sweeping along +Z current.
	var embers := GPUParticles3D.new()
	embers.name = "DuatCurrentEmbers"
	embers.position = Vector3(0.0, 4.5, -20.0)
	embers.amount = 140
	embers.lifetime = 4.6
	embers.preprocess = 2.0
	embers.emitting = true
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	embers.visibility_aabb = AABB(Vector3(-42.0, -4.5, -52.0), Vector3(84.0, 26.0, 108.0))

	var ember_proc := ParticleProcessMaterial.new()
	ember_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ember_proc.emission_box_extents = Vector3(34.0, 5.5, 40.0)
	ember_proc.direction = Vector3(0.0, 0.08, 1.0)
	ember_proc.spread = 18.0
	ember_proc.initial_velocity_min = 3.2
	ember_proc.initial_velocity_max = 5.8
	ember_proc.gravity = Vector3(0.0, -0.04, 0.55)
	ember_proc.scale_min = 0.5
	ember_proc.scale_max = 1.5
	ember_proc.turbulence_enabled = true
	ember_proc.turbulence_noise_strength = 0.48
	ember_proc.turbulence_noise_scale = 4.5
	ember_proc.turbulence_noise_speed_random = 0.35
	ember_proc.color_initial_ramp = _make_gradient_tex_1d([
		Color(1.0, 0.58, 0.18, 1.0),
		Color(1.0, 0.82, 0.34, 1.0),
		Color(0.28, 0.92, 0.88, 0.85),
	], [0.0, 0.58, 1.0])
	ember_proc.color_ramp = _make_gradient_tex_1d([
		Color(1.0, 0.70, 0.28, 0.0),
		Color(1.0, 0.76, 0.38, 0.88),
		Color(0.95, 0.50, 0.20, 0.62),
		Color(0.22, 0.62, 0.70, 0.0),
	], [0.0, 0.18, 0.72, 1.0])
	embers.process_material = ember_proc
	embers.draw_pass_1 = _make_additive_particle_quad(Vector2(0.26, 0.26), glow_tex)
	_ambiance_root.add_child(embers)

	# 4c. High-canopy ethereal soul-motes drifting slowly under the aqueduct arches & around the 3 boon portals.
	var cathedral_motes := GPUParticles3D.new()
	cathedral_motes.name = "DuatCathedralMotes"
	cathedral_motes.position = Vector3(0.0, 15.0, -34.0)
	cathedral_motes.amount = 110
	cathedral_motes.lifetime = 8.0
	cathedral_motes.preprocess = 3.5
	cathedral_motes.emitting = true
	cathedral_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cathedral_motes.visibility_aabb = AABB(Vector3(-42.0, -14.0, -36.0), Vector3(84.0, 32.0, 72.0))

	var mote_proc := ParticleProcessMaterial.new()
	mote_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mote_proc.emission_box_extents = Vector3(34.0, 11.0, 28.0)
	mote_proc.direction = Vector3(0.0, 0.35, 0.15)
	mote_proc.spread = 65.0
	mote_proc.initial_velocity_min = 0.25
	mote_proc.initial_velocity_max = 0.75
	mote_proc.gravity = Vector3(0.0, 0.04, 0.05)
	mote_proc.scale_min = 0.8
	mote_proc.scale_max = 2.1
	mote_proc.turbulence_enabled = true
	mote_proc.turbulence_noise_strength = 0.75
	mote_proc.turbulence_noise_scale = 2.8
	mote_proc.turbulence_noise_speed_random = 0.3
	mote_proc.color_initial_ramp = _make_gradient_tex_1d([
		Color(0.22, 0.95, 0.92, 0.9),
		Color(1.0, 0.88, 0.45, 0.95),
		Color(0.55, 0.92, 1.0, 0.85),
	], [0.0, 0.5, 1.0])
	mote_proc.color_ramp = _make_gradient_tex_1d([
		Color(0.35, 0.92, 0.95, 0.0),
		Color(0.85, 0.96, 0.98, 0.65),
		Color(1.0, 0.84, 0.42, 0.55),
		Color(0.25, 0.72, 0.80, 0.0),
	], [0.0, 0.25, 0.72, 1.0])
	cathedral_motes.process_material = mote_proc
	cathedral_motes.draw_pass_1 = _make_additive_particle_quad(Vector2(0.52, 0.52), glow_tex)
	_ambiance_root.add_child(cathedral_motes)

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
	for prec in _boon_portal_lights:
		var plight: OmniLight3D = prec["light"]
		if not is_instance_valid(plight):
			continue
		var base_e := float(prec["base_energy"])
		var amp := float(prec["amp"])
		var spd := float(prec["speed"])
		var ph := float(prec["phase"])
		var wave := sin(_scroll_time * spd + ph) * 0.65 + cos(_scroll_time * (spd * 1.67) + ph * 0.8) * 0.35
		plight.light_energy = maxf(0.2, base_e + amp * wave)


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
	obsidian_rock.albedo_color = Color(0.068, 0.074, 0.112, 1.0)
	obsidian_rock.roughness = 0.66
	obsidian_rock.metallic = 0.22

	var basalt_dark := StandardMaterial3D.new()
	basalt_dark.albedo_color = Color(0.052, 0.060, 0.092, 1.0)
	basalt_dark.roughness = 0.76
	basalt_dark.metallic = 0.14

	var dark_sandstone := StandardMaterial3D.new()
	dark_sandstone.albedo_color = Color(0.24, 0.185, 0.132, 1.0)
	dark_sandstone.roughness = 0.86

	var weathered_stone := StandardMaterial3D.new()
	weathered_stone.albedo_color = Color(0.18, 0.172, 0.168, 1.0)
	weathered_stone.roughness = 0.88

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.94, 0.74, 0.22, 1.0)
	gold.metallic = 0.9
	gold.roughness = 0.24

	var lapis := StandardMaterial3D.new()
	lapis.albedo_color = Color(0.06, 0.16, 0.48, 1.0)
	lapis.metallic = 0.24
	lapis.roughness = 0.34

	var reed_stem := StandardMaterial3D.new()
	reed_stem.albedo_color = Color(0.11, 0.24, 0.20, 1.0)
	reed_stem.roughness = 0.82

	var cyan_glow := StandardMaterial3D.new()
	cyan_glow.albedo_color = Color(0.20, 0.94, 1.0, 1.0)
	cyan_glow.emission_enabled = true
	cyan_glow.emission = Color(0.16, 0.88, 0.98, 1.0)
	cyan_glow.emission_energy_multiplier = 2.9
	cyan_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var emerald_glow := StandardMaterial3D.new()
	emerald_glow.albedo_color = Color(0.18, 0.96, 0.64, 1.0)
	emerald_glow.emission_enabled = true
	emerald_glow.emission = Color(0.14, 0.92, 0.56, 1.0)
	emerald_glow.emission_energy_multiplier = 2.7
	emerald_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var gold_glow := StandardMaterial3D.new()
	gold_glow.albedo_color = Color(1.0, 0.86, 0.32, 1.0)
	gold_glow.emission_enabled = true
	gold_glow.emission = Color(1.0, 0.78, 0.20, 1.0)
	gold_glow.emission_energy_multiplier = 3.4
	gold_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var amber_flame := StandardMaterial3D.new()
	amber_flame.albedo_color = Color(1.0, 0.58, 0.16, 1.0)
	amber_flame.emission_enabled = true
	amber_flame.emission = Color(1.0, 0.46, 0.08, 1.0)
	amber_flame.emission_energy_multiplier = 4.0
	amber_flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	return {
		"obsidian_rock": obsidian_rock,
		"basalt_dark": basalt_dark,
		"dark_sandstone": dark_sandstone,
		"weathered_stone": weathered_stone,
		"gold": gold,
		"lapis": lapis,
		"reed_stem": reed_stem,
		"cyan_glow": cyan_glow,
		"emerald_glow": emerald_glow,
		"gold_glow": gold_glow,
		"amber_flame": amber_flame,
	}


func _setup_boon_gates_for_age(age_stage: int, _player_ref: Node3D) -> void:
	if is_instance_valid(_boon_gates_root):
		_boon_gates_root.queue_free()
	_boon_gate_nodes.clear()
	_boon_portal_flames.clear()
	_boon_portal_lights.clear()

	_current_age_powerups = AgePowerupCatalog.get_random_three_for_age(age_stage)
	var mats := _world_mats_cache if not _world_mats_cache.is_empty() else _create_world_materials()

	_boon_gates_root = Node3D.new()
	_boon_gates_root.name = "ThreeMonumentalPortals"
	add_child(_boon_gates_root)

	# Grand "Cathedral Lagoon of Osiris": 3 colossal Egyptian pylon portals arranged in a wide,
	# obstacle-free navigable semicircle so steering the boat into any portal is effortless!
	var portal_positions: Array[Vector3] = [
		Vector3(-22.0, 0.0, -44.0),
		Vector3(0.0, 0.0, -52.0),
		Vector3(22.0, 0.0, -44.0),
	]
	var portal_yaws_deg: Array[float] = [26.0, 0.0, -26.0]

	var brazier_ped := HighPolyMeshKit.make_beveled_box(Vector3(1.8, 3.6, 1.8), 0.18)
	var brazier_bowl := CylinderMesh.new()
	brazier_bowl.top_radius = 1.15
	brazier_bowl.bottom_radius = 0.55
	brazier_bowl.height = 0.65
	brazier_bowl.radial_segments = 18
	var brazier_rim := HighPolyMeshKit.make_torus(1.16, 0.16)
	var brazier_flame := SphereMesh.new()
	brazier_flame.radius = 0.68
	brazier_flame.height = 1.75
	brazier_flame.radial_segments = 12
	brazier_flame.rings = 8

	var guard_pillar := HighPolyMeshKit.make_fluted_column(0.88, 12.6, 14)
	var guard_cap := HighPolyMeshKit.make_torus(1.12, 0.18)
	var guard_orb := SphereMesh.new()
	guard_orb.radius = 0.58
	guard_orb.height = 1.16

	for i in range(mini(3, _current_age_powerups.size())):
		var p: Dictionary = _current_age_powerups[i]
		var col: Color = p.get("color", Color(1.0, 0.95, 0.85))

		var gate := Node3D.new()
		gate.name = "PowerupPortal_%d" % i
		gate.position = portal_positions[i]
		gate.rotation_degrees = Vector3(0.0, portal_yaws_deg[i], 0.0)
		gate.scale = Vector3.ONE * 0.76
		_boon_gates_root.add_child(gate)

		# Colossal carved Egyptian pylon archway (pylons, fluted columns, curved arch, Winged Solar Disc, glowing white portal!).
		_build_underworld_gate(gate, mats)
		var pmat := _gate_portal_mat
		var plight := _gate_portal_light

		# Twin flickering golden braziers & outer guardian pillars flanking the pylon front (keeping the 16.8m archway 100% open!).
		for side: float in [-1.0, 1.0]:
			var bx := side * 12.2
			var bz := 3.6
			_add_mesh(gate, brazier_ped, mats["obsidian_rock"], Vector3(bx, 1.4, bz), Vector3.ZERO, "PortalBrazierPed", "stone")
			_add_mesh(gate, brazier_bowl, mats["gold"], Vector3(bx, 3.5, bz), Vector3.ZERO, "PortalBrazierBowl", "metal")
			_add_mesh(gate, brazier_rim, mats["gold"], Vector3(bx, 3.82, bz), Vector3.ZERO, "PortalBrazierRim", "metal")
			var pf_mi := _add_mesh(gate, brazier_flame, mats["amber_flame"], Vector3(bx, 4.65, bz), Vector3.ZERO, "PortalBrazierFlame")
			_boon_portal_flames.append(pf_mi)

			# Outer guardian pillar framing each portal pylon.
			var gx := side * 14.4
			var gz := 1.4
			_add_mesh(gate, guard_pillar, mats["dark_sandstone"], Vector3(gx, 6.0, gz), Vector3.ZERO, "PortalGuardPillar", "stone")
			_add_mesh(gate, guard_cap, mats["gold"], Vector3(gx, 12.4, gz), Vector3.ZERO, "PortalGuardCap", "metal")
			_add_mesh(gate, guard_orb, mats["gold_glow"], Vector3(gx, 13.3, gz), Vector3.ZERO, "PortalGuardBeacon", "rune")

		# Warm golden flickering light illuminating the portal's twin braziers & carved pylons.
		var brazier_light := OmniLight3D.new()
		brazier_light.name = "PortalBrazierGlow_%d" % i
		brazier_light.position = Vector3(0.0, 5.2, 5.4)
		brazier_light.light_color = Color(1.0, 0.62, 0.20, 1.0)
		brazier_light.light_energy = 2.4
		brazier_light.omni_range = 24.0
		brazier_light.omni_attenuation = 1.3
		brazier_light.shadow_enabled = false
		gate.add_child(brazier_light)
		_boon_portal_lights.append({
			"light": brazier_light,
			"base_energy": 2.4,
			"amp": 0.55,
			"speed": 6.2 + float(i) * 0.7,
			"phase": float(i) * 2.1,
		})

		# Crisp, oversized, high-contrast floating boon title + subtitle above the Winged Solar Disc!
		var title_lbl := Label3D.new()
		title_lbl.name = "BoonTitleLabel"
		title_lbl.position = Vector3(0.0, 22.8, 2.4)
		title_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		title_lbl.no_depth_test = true
		title_lbl.pixel_size = 0.036
		title_lbl.font_size = 76
		title_lbl.outline_size = 24
		title_lbl.modulate = col.lightened(0.45)
		title_lbl.outline_modulate = Color(0.02, 0.02, 0.04, 1.0)
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.text = str(p.get("name", "")).to_upper()
		gate.add_child(title_lbl)

		var desc_lbl := Label3D.new()
		desc_lbl.name = "BoonDescLabel"
		desc_lbl.position = Vector3(0.0, 19.6, 2.4)
		desc_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		desc_lbl.no_depth_test = true
		desc_lbl.pixel_size = 0.030
		desc_lbl.font_size = 46
		desc_lbl.outline_size = 16
		desc_lbl.modulate = Color(0.96, 0.94, 0.88, 1.0)
		desc_lbl.outline_modulate = Color(0.02, 0.02, 0.05, 0.98)
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_lbl.text = str(p.get("short_desc", ""))
		gate.add_child(desc_lbl)

		_boon_gate_nodes.append({
			"gate": gate,
			"pos": portal_positions[i],
			"portal_mat": pmat,
			"portal_light": plight,
			"label": title_lbl,
			"desc_label": desc_lbl,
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
