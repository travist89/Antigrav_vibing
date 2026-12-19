extends Node3D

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

@export var crossing_duration: float = 12.0
@export var portal_whiteout_duration: float = 2.2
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


func _ready() -> void:
	_setup_water_shader_material()
	_build_scrolling_river_world()
	_build_underwater_environment()
	_sync_osiris_to_boat()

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

	if is_instance_valid(water_swarm) and water_swarm.has_method("reset_swarm"):
		water_swarm.reset_swarm()
	if is_instance_valid(river_creatures) and river_creatures.has_method("reset_creatures"):
		river_creatures.reset_creatures()
	if is_instance_valid(ghosts) and ghosts.has_method("reset_ghosts"):
		ghosts.reset_ghosts()
	_reset_scrolling_segments()

	if is_instance_valid(_underworld_gate):
		_underworld_gate.position.z = gate_start_z
	if _gate_portal_mat != null:
		_gate_portal_mat.emission_energy_multiplier = 3.5
	if is_instance_valid(_gate_portal_light):
		_gate_portal_light.light_energy = 3.2
	_last_whiteout_ratio = 0.0
	portal_whiteout_progress.emit(0.0)

	_sync_osiris_to_boat()

	if is_instance_valid(player) and player.has_method("enter_afterlife_ferry") and is_instance_valid(boat) and boat.has_method("get_player_spawn_transform"):
		player.enter_afterlife_ferry(boat.get_player_spawn_transform())

	if is_instance_valid(osiris):
		if osiris.has_method("reset_dialogue"):
			osiris.reset_dialogue()
		if osiris.has_method("set_target_player"):
			osiris.set_target_player(player)
		if osiris.has_method("step_dialogue"):
			osiris.step_dialogue(0.0)


func reset_crossing() -> void:
	_crossing_active = false
	_water_grabbed = false
	_crossing_completed = false
	_crossing_elapsed = 0.0
	_player = null
	_set_underwater_fog(false)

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
	_step_scrolling_segments(delta)
	_animate_bank_flames()
	_animate_underwater_kelp()
	_update_underwater_camera_fog()

	if not _crossing_active or _water_grabbed or _crossing_completed:
		return

	var duration := maxf(0.2, crossing_duration)
	_crossing_elapsed += delta

	if is_instance_valid(osiris) and osiris.has_method("step_dialogue"):
		osiris.step_dialogue(_crossing_elapsed)

	var progress := clampf(_crossing_elapsed / duration, 0.0, 1.0)
	if is_instance_valid(_underworld_gate):
		_underworld_gate.position.z = lerpf(gate_start_z, gate_end_z, progress)
	if _gate_portal_mat != null:
		var pulse := 0.45 * sin(_scroll_time * 4.2)
		_gate_portal_mat.emission_energy_multiplier = lerpf(3.5, 14.0, pow(progress, 1.6)) + pulse
	if is_instance_valid(_gate_portal_light):
		_gate_portal_light.light_energy = lerpf(3.2, 16.0, pow(progress, 1.8))

	var whiteout_span := minf(maxf(0.1, portal_whiteout_duration), duration)
	var remaining := maxf(0.0, duration - _crossing_elapsed)
	var whiteout_ratio := 0.0
	if remaining <= whiteout_span:
		var raw := clampf(1.0 - (remaining / whiteout_span), 0.0, 1.0)
		whiteout_ratio = raw * raw * (3.0 - 2.0 * raw)
	if whiteout_ratio > 0.0 or _last_whiteout_ratio > 0.0:
		_last_whiteout_ratio = whiteout_ratio
		portal_whiteout_progress.emit(whiteout_ratio)

	# Fallback Torso-only water check (with brief spawn grace so teleporting onto the boat never false-triggers).
	var torso := _get_player_torso()
	if _crossing_elapsed >= 0.75 and is_instance_valid(torso):
		var water_world_y := global_position.y
		var over_deck := false
		if is_instance_valid(boat) and boat.has_method("is_point_over_deck"):
			over_deck = bool(boat.is_point_over_deck(torso.global_position))
		if torso.global_position.y < water_world_y + 0.25 and not over_deck:
			_trigger_water_grab()
			return

	if _crossing_elapsed >= duration:
		_crossing_completed = true
		_crossing_active = false
		_last_whiteout_ratio = 1.0
		portal_whiteout_progress.emit(1.0)
		crossing_completed.emit()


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

	# Submerged mossy boulders across the riverbed.
	var boulder_mesh := SphereMesh.new()
	boulder_mesh.radius = 1.0
	boulder_mesh.height = 1.4
	for i in range(28):
		var rx := rng.randf_range(-24.0, 24.0)
		var rz := rng.randf_range(-28.0, 28.0)
		var bi := _add_mesh(_underwater_root, boulder_mesh, rock_mat, Vector3(rx, -6.4, rz), Vector3(rng.randf_range(-15, 15), rng.randf_range(0, 360), rng.randf_range(-15, 15)), "SunkenBoulder_%d" % i)
		bi.scale = Vector3(rng.randf_range(0.8, 2.4), rng.randf_range(0.5, 1.4), rng.randf_range(0.8, 2.2))

	# Toppled sunken Egyptian sandstone columns.
	var col_mesh := CylinderMesh.new()
	col_mesh.top_radius = 0.48
	col_mesh.bottom_radius = 0.56
	col_mesh.height = 4.6
	for c in range(8):
		var cx := rng.randf_range(-18.0, 18.0)
		var cz := rng.randf_range(-22.0, 22.0)
		_add_mesh(_underwater_root, col_mesh, ruin_mat, Vector3(cx, -6.1, cz), Vector3(rng.randf_range(68, 92), rng.randf_range(0, 360), rng.randf_range(-12, 12)), "SunkenColumn_%d" % c)

	# Swaying underwater kelp/reeds rising from the riverbed.
	var kelp_mesh := BoxMesh.new()
	kelp_mesh.size = Vector3(0.18, 3.6, 0.06)
	for k in range(36):
		var kx := rng.randf_range(-20.0, 20.0)
		var kz := rng.randf_range(-24.0, 24.0)
		var k_pivot := Node3D.new()
		k_pivot.name = "UnderwaterKelp_%d" % k
		k_pivot.position = Vector3(kx, -6.8, kz)
		k_pivot.rotation.y = rng.randf_range(0.0, TAU)
		_underwater_root.add_child(k_pivot)
		var h_scale := rng.randf_range(0.65, 1.45)
		var k_inst := _add_mesh(k_pivot, kelp_mesh, kelp_mat, Vector3(0.0, 1.8 * h_scale, 0.0), Vector3.ZERO, "KelpBlade")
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
		we.environment.fog_light_color = Color(0.02, 0.19, 0.21, 1.0)
		we.environment.fog_density = 0.045
		we.environment.ambient_light_color = Color(0.10, 0.38, 0.36, 1.0)
	else:
		we.environment.fog_light_color = Color(0.03, 0.09, 0.11, 1.0)
		we.environment.fog_density = 0.011
		we.environment.fog_sky_affect = 0.0
		we.environment.ambient_light_color = Color(0.06, 0.16, 0.18, 1.0)


func _build_scrolling_river_world() -> void:
	if _river_built or not is_instance_valid(scrolling_world):
		return
	_river_built = true

	var mats := _create_world_materials()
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
	var cliff_box := BoxMesh.new()
	var pillar_shaft := CylinderMesh.new()
	pillar_shaft.top_radius = 0.72
	pillar_shaft.bottom_radius = 0.88
	pillar_shaft.height = 9.5
	pillar_shaft.radial_segments = 10

	var capital_mesh := CylinderMesh.new()
	capital_mesh.top_radius = 1.28
	capital_mesh.bottom_radius = 0.74
	capital_mesh.height = 0.95
	capital_mesh.radial_segments = 10

	var plinth_mesh := BoxMesh.new()
	plinth_mesh.size = Vector3(2.4, 1.4, 2.4)

	var reed_stalk := CylinderMesh.new()
	reed_stalk.top_radius = 0.03
	reed_stalk.bottom_radius = 0.07
	reed_stalk.height = 2.6
	reed_stalk.radial_segments = 6

	var reed_plume := SphereMesh.new()
	reed_plume.radius = 0.14
	reed_plume.height = 0.48
	reed_plume.radial_segments = 6
	reed_plume.rings = 4

	for side: float in [-1.0, 1.0]:
		# Towering obsidian & sandstone riverbank cliff wall (visual-only so SpringArm3D never clips).
		var cliff_h := rng.randf_range(9.0, 16.5)
		var cliff_w := rng.randf_range(8.5, 13.5)
		var cliff_l := rng.randf_range(12.5, 15.5)
		cliff_box.size = Vector3(cliff_w, cliff_h, cliff_l)
		var cliff_x := side * rng.randf_range(23.5, 27.5)
		_add_mesh(seg, cliff_box.duplicate(), mats["obsidian_rock"], Vector3(cliff_x, cliff_h * 0.42 - 1.2, 0.0), Vector3(0.0, rng.randf_range(-8.0, 8.0), side * -5.0), "CliffMass")

		# Stepped shoreline ledge.
		var ledge_mesh := BoxMesh.new()
		ledge_mesh.size = Vector3(5.2, 2.4, 14.2)
		_add_mesh(seg, ledge_mesh, mats["dark_sandstone"], Vector3(side * 18.8, 0.35, 0.0), Vector3.ZERO, "ShoreLedge")

		# Ruined Egyptian temple column on alternating segments.
		var pillar_x := side * 16.6
		_add_mesh(seg, plinth_mesh, mats["dark_sandstone"], Vector3(pillar_x, 0.7, 0.0), Vector3.ZERO, "PillarPlinth")
		_add_mesh(seg, pillar_shaft, mats["dark_sandstone"], Vector3(pillar_x, 6.1, 0.0), Vector3.ZERO, "PillarShaft")
		_add_mesh(seg, capital_mesh, mats["gold"], Vector3(pillar_x, 11.2, 0.0), Vector3.ZERO, "PillarCapital")

		# Glowing cyan/gold hieroglyphic band wrapping the column.
		var rune_band := CylinderMesh.new()
		rune_band.top_radius = 0.82
		rune_band.bottom_radius = 0.82
		rune_band.height = 0.32
		rune_band.radial_segments = 10
		var rune_mat: Material = mats["cyan_glow"] if ((idx + int(side > 0.0)) % 2 == 0) else mats["gold_glow"]
		_add_mesh(seg, rune_band, rune_mat, Vector3(pillar_x, 4.6, 0.0), Vector3.ZERO, "PillarRuneBand")

		# Anubis Torch Brazier standing near the water edge.
		_build_anubis_brazier(seg, mats, Vector3(side * 15.2, 0.1, -3.5 if side < 0.0 else 3.5), side, idx)

		# Glowing spectral Duat reeds along the shoreline.
		for r_i in range(4):
			var rx := side * rng.randf_range(14.8, 17.6)
			var rz := rng.randf_range(-5.8, 5.8)
			var tilt_x := rng.randf_range(-10.0, 10.0)
			var tilt_z := side * rng.randf_range(-12.0, -3.0)
			var stalk_pos := Vector3(rx, 1.05, rz)
			_add_mesh(seg, reed_stalk, mats["reed_stem"], stalk_pos, Vector3(tilt_x, 0.0, tilt_z), "ReedStalk")
			var tip_mat: Material = mats["cyan_glow"] if (r_i % 2 == 0) else mats["emerald_glow"]
			_add_mesh(seg, reed_plume, tip_mat, stalk_pos + Vector3(-side * 0.12, 1.35, 0.0), Vector3.ZERO, "ReedPlume")


func _build_anubis_brazier(parent: Node3D, mats: Dictionary, pos: Vector3, side: float, idx: int) -> void:
	var brazier := Node3D.new()
	brazier.name = "AnubisBrazier_%s" % ("L" if side < 0.0 else "R")
	brazier.position = pos
	brazier.rotation_degrees = Vector3(0.0, 90.0 if side < 0.0 else -90.0, 0.0)
	parent.add_child(brazier)

	var ped := BoxMesh.new()
	ped.size = Vector3(1.15, 2.2, 1.15)
	_add_mesh(brazier, ped, mats["obsidian_rock"], Vector3(0.0, 1.1, 0.0), Vector3.ZERO, "Pedestal")

	# Stylized Anubis jackal head & tall pointed ears crowning the brazier pedestal.
	var head := BoxMesh.new()
	head.size = Vector3(0.55, 0.52, 0.72)
	_add_mesh(brazier, head, mats["obsidian_rock"], Vector3(0.0, 2.45, 0.08), Vector3.ZERO, "JackalHead")

	var snout := BoxMesh.new()
	snout.size = Vector3(0.28, 0.26, 0.56)
	_add_mesh(brazier, snout, mats["obsidian_rock"], Vector3(0.0, 2.38, 0.56), Vector3(8.0, 0.0, 0.0), "JackalSnout")

	var ear := BoxMesh.new()
	ear.size = Vector3(0.11, 0.54, 0.16)
	_add_mesh(brazier, ear, mats["gold"], Vector3(-0.18, 2.94, -0.04), Vector3(-6.0, 0.0, 8.0), "JackalEarL")
	_add_mesh(brazier, ear, mats["gold"], Vector3(0.18, 2.94, -0.04), Vector3(-6.0, 0.0, -8.0), "JackalEarR")

	var eye := SphereMesh.new()
	eye.radius = 0.055
	eye.height = 0.09
	for ex in [-0.14, 0.14]:
		_add_mesh(brazier, eye, mats["gold_glow"], Vector3(ex, 2.52, 0.42), Vector3.ZERO, "JackalEye")

	# Fire bowl & flickering eternal soul flame on top of the Anubis brazier.
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.58
	bowl.bottom_radius = 0.26
	bowl.height = 0.34
	bowl.radial_segments = 10
	_add_mesh(brazier, bowl, mats["gold"], Vector3(0.0, 3.36, 0.06), Vector3.ZERO, "FireBowl")

	var flame := SphereMesh.new()
	flame.radius = 0.32
	flame.height = 0.85
	flame.radial_segments = 8
	flame.rings = 4
	var f_mat: Material = mats["cyan_glow"] if (idx % 2 == 0) else mats["emerald_glow"]
	var f_mi := _add_mesh(brazier, flame, f_mat, Vector3(0.0, 3.84, 0.06), Vector3.ZERO, "SoulFlame")
	_bank_flame_meshes.append(f_mi)


func _build_underworld_gate(gate: Node3D, mats: Dictionary) -> void:
	# Twin monumental battered Egyptian temple pylons flanking the river channel (x = +/- 10.8m).
	var pylon_base := BoxMesh.new()
	pylon_base.size = Vector3(5.6, 1.8, 4.6)

	var pylon_lower := BoxMesh.new()
	pylon_lower.size = Vector3(4.8, 7.2, 3.8)

	var pylon_upper := BoxMesh.new()
	pylon_upper.size = Vector3(4.2, 6.2, 3.2)

	var cornice_cap := BoxMesh.new()
	cornice_cap.size = Vector3(5.0, 0.85, 4.0)

	var obelisk_shaft := CylinderMesh.new()
	obelisk_shaft.top_radius = 0.22
	obelisk_shaft.bottom_radius = 0.62
	obelisk_shaft.height = 5.4
	obelisk_shaft.radial_segments = 4

	for side: float in [-1.0, 1.0]:
		var px := side * 10.8
		_add_mesh(gate, pylon_base, mats["obsidian_rock"], Vector3(px, 0.4, 0.0), Vector3.ZERO, "PylonBase")
		_add_mesh(gate, pylon_lower, mats["dark_sandstone"], Vector3(px, 4.8, 0.0), Vector3(0.0, 0.0, side * 3.0), "PylonLower")
		_add_mesh(gate, pylon_upper, mats["dark_sandstone"], Vector3(px, 11.2, 0.0), Vector3(0.0, 0.0, side * 3.0), "PylonUpper")
		_add_mesh(gate, cornice_cap, mats["gold"], Vector3(px, 14.5, 0.0), Vector3.ZERO, "PylonCornice")

		# Vertical glowing lapis/cyan hieroglyph strips facing the oncoming boat (+Z).
		var strip := BoxMesh.new()
		strip.size = Vector3(0.45, 11.6, 0.16)
		_add_mesh(gate, strip, mats["cyan_glow"], Vector3(px - side * 1.15, 7.6, 1.85), Vector3.ZERO, "GateRuneStripInner")
		_add_mesh(gate, strip, mats["gold_glow"], Vector3(px + side * 1.15, 7.6, 1.85), Vector3.ZERO, "GateRuneStripOuter")

		# Obelisks guarding the front of each pylon.
		_add_mesh(gate, obelisk_shaft, mats["obsidian_rock"], Vector3(px - side * 1.8, 3.6, 3.4), Vector3(0.0, 45.0, 0.0), "GateObelisk")
		var tip := CylinderMesh.new()
		tip.top_radius = 0.01
		tip.bottom_radius = 0.24
		tip.height = 0.72
		tip.radial_segments = 4
		_add_mesh(gate, tip, mats["gold_glow"], Vector3(px - side * 1.8, 6.65, 3.4), Vector3(0.0, 45.0, 0.0), "GateObeliskTip")

	# Colossal gilded archway lintel spanning across both pylons (y ~ 12.2m).
	var lintel_main := BoxMesh.new()
	lintel_main.size = Vector3(24.5, 2.2, 2.8)
	_add_mesh(gate, lintel_main, mats["dark_sandstone"], Vector3(0.0, 12.5, 0.0), Vector3.ZERO, "ArchLintel")

	var lintel_gold := BoxMesh.new()
	lintel_gold.size = Vector3(25.2, 0.65, 3.15)
	_add_mesh(gate, lintel_gold, mats["gold"], Vector3(0.0, 13.75, 0.0), Vector3.ZERO, "ArchCorniceGold")
	_add_mesh(gate, lintel_gold, mats["gold"], Vector3(0.0, 11.35, 0.0), Vector3.ZERO, "ArchSoffitGold")

	# Winged Solar Disc (Behdety) crowning the center of the Underworld Gate.
	var sun_disc := SphereMesh.new()
	sun_disc.radius = 1.15
	sun_disc.height = 2.3
	var disc_mi := _add_mesh(gate, sun_disc, mats["gold_glow"], Vector3(0.0, 12.6, 1.55), Vector3.ZERO, "GateSunDisc")
	disc_mi.scale = Vector3(1.0, 1.0, 0.45)

	var wing_tier_top := BoxMesh.new()
	wing_tier_top.size = Vector3(6.8, 0.75, 0.25)
	var wing_tier_low := BoxMesh.new()
	wing_tier_low.size = Vector3(5.6, 0.55, 0.22)
	for side: float in [-1.0, 1.0]:
		_add_mesh(gate, wing_tier_top, mats["gold"], Vector3(side * 4.4, 12.8, 1.48), Vector3(0.0, 0.0, side * -5.0), "GateSunWingTop")
		_add_mesh(gate, wing_tier_low, mats["lapis"], Vector3(side * 3.9, 12.15, 1.44), Vector3(0.0, 0.0, side * -7.0), "GateSunWingLapis")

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


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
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
