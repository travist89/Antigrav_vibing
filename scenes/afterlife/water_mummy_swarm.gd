extends Node3D

## Spawns 16 chomping aged-linen Mummy Mouths bursting out of the glowing Duat
## water around the player, visually swarming Torso/BrokenShin/GiantFoot (without
## reparent() or rigid physics joints) and pulling the player downward with clamped,
## finite forces over drag_duration before emitting swarm_drag_completed.

signal swarm_drag_completed()

@export var mouth_count: int = 16
@export var drag_duration: float = 5.4
@export var float_phase_duration: float = 1.45
@export var burst_duration: float = 0.75
@export var ring_radius_min: float = 1.05
@export var ring_radius_max: float = 2.45
@export var downward_drag_force: float = 85.0
@export var inward_swirl_force: float = 55.0
@export var max_force_magnitude: float = 340.0
@export var max_torque_magnitude: float = 32.0
@export var chomp_speed: float = 14.0

var _active: bool = false
var _completed_emitted: bool = false
var _elapsed: float = 0.0
var _player: Node3D = null
var _water_center: Vector3 = Vector3.ZERO
var _target_bodies: Array[RigidBody3D] = []
var _mouth_records: Array[Dictionary] = []
var _mouth_container: Node3D = null
var _shared_mats: Dictionary = {}


func _ready() -> void:
	_mouth_container = get_node_or_null("MouthContainer") as Node3D
	if _mouth_container == null:
		_mouth_container = Node3D.new()
		_mouth_container.name = "MouthContainer"
		add_child(_mouth_container)
	_ensure_materials()


func trigger_swarm(player_node: Node3D, water_center: Vector3) -> void:
	reset_swarm()

	_player = player_node
	_water_center = water_center if water_center.is_finite() else global_position
	_target_bodies = _resolve_target_bodies(player_node)
	_elapsed = 0.0
	_completed_emitted = false
	_active = true

	_spawn_mummy_mouths()


func reset_swarm() -> void:
	_active = false
	_completed_emitted = false
	_elapsed = 0.0
	_player = null
	_target_bodies.clear()

	for rec in _mouth_records:
		var root_node: Node3D = rec.get("root") as Node3D
		if is_instance_valid(root_node):
			root_node.queue_free()
	_mouth_records.clear()

	if is_instance_valid(_mouth_container):
		for child in _mouth_container.get_children():
			child.queue_free()


func get_spawned_mouth_count() -> int:
	return _mouth_records.size()


func _physics_process(delta: float) -> void:
	if not _active or delta <= 0.0 or not is_finite(delta):
		return

	_elapsed += delta
	var duration := maxf(0.2, drag_duration)
	var progress := clampf(_elapsed / duration, 0.0, 1.0)

	_apply_drag_forces(progress)
	_animate_mouths(progress)

	if _elapsed >= duration and not _completed_emitted:
		_completed_emitted = true
		_active = false
		swarm_drag_completed.emit()


func _resolve_target_bodies(player_node: Node3D) -> Array[RigidBody3D]:
	var bodies: Array[RigidBody3D] = []
	if not is_instance_valid(player_node):
		return bodies

	var prop_names := ["torso", "broken_shin", "giant_foot"]
	var node_names := ["Torso", "BrokenShin", "GiantFoot"]

	for i in range(prop_names.size()):
		var found: Variant = player_node.get(prop_names[i])
		var rb: RigidBody3D = found as RigidBody3D if found is RigidBody3D else null
		if not is_instance_valid(rb):
			rb = player_node.find_child(node_names[i], true, false) as RigidBody3D
		if is_instance_valid(rb) and not bodies.has(rb):
			bodies.append(rb)

	return bodies


func _apply_drag_forces(progress: float) -> void:
	if _target_bodies.is_empty():
		return

	var is_floating := _elapsed < maxf(0.2, float_phase_duration)
	var sink_t := clampf((_elapsed - float_phase_duration) / maxf(0.5, drag_duration - float_phase_duration), 0.0, 1.0)
	var down_cap := maxf(10.0, max_force_magnitude)
	var swirl_angle := _elapsed * 4.2

	for i in range(_target_bodies.size()):
		var rb := _target_bodies[i]
		if not is_instance_valid(rb):
			continue
		rb.sleeping = false

		var pos := rb.global_position
		if not pos.is_finite():
			continue

		var mass_scale := clampf(rb.mass / 3.8, 0.65, 1.85)
		var to_center_xz := Vector3(_water_center.x - pos.x, 0.0, _water_center.z - pos.z)
		var dist_xz := to_center_xz.length()
		var inward_dir := to_center_xz.normalized() if dist_xz > 0.08 else Vector3.ZERO
		var tangent_dir := Vector3(-inward_dir.z, 0.0, inward_dir.x)
		if dist_xz <= 0.08:
			tangent_dir = Vector3(cos(swirl_angle + float(i)), 0.0, sin(swirl_angle + float(i)))

		var vertical_force := Vector3.ZERO
		if is_floating:
			# Buoyant float at the water surface while the creatures swarm in!
			rb.linear_damp = 3.2
			rb.angular_damp = 2.2
			var target_y := _water_center.y - 0.12 + sin(_elapsed * 5.0 + float(i)) * 0.14
			var depth_err := target_y - pos.y
			var gravity_cancel := 9.8 * rb.mass
			var buoy_lift := clampf(depth_err * 38.0 * rb.mass - rb.linear_velocity.y * 7.5 * rb.mass, -120.0, 240.0)
			vertical_force = Vector3.UP * (gravity_cancel + buoy_lift)
		else:
			# Once ripped apart, transition into a slow, heavy underwater sink!
			rb.linear_damp = 1.65
			rb.angular_damp = 1.15
			var sink_force := downward_drag_force * mass_scale * (0.35 + sink_t * 0.95)
			vertical_force = Vector3.DOWN * sink_force

		var raw_force := (
			vertical_force
			+ inward_dir * (minf(dist_xz * 22.0, inward_swirl_force) * mass_scale)
			+ tangent_dir * (inward_swirl_force * 0.45 * mass_scale)
		)
		if raw_force.is_finite():
			rb.apply_central_force(raw_force.limit_length(down_cap))

		var raw_torque := Vector3(
			sin(_elapsed * 7.5 + float(i) * 1.7),
			cos(_elapsed * 5.8 + float(i) * 2.1) * 0.85,
			cos(_elapsed * 8.1 + float(i) * 1.3)
		) * (max_torque_magnitude * 0.65)
		if raw_torque.is_finite():
			rb.apply_torque(raw_torque.limit_length(maxf(1.0, max_torque_magnitude)))


func _animate_mouths(progress: float) -> void:
	var burst_t := clampf(_elapsed / maxf(0.1, burst_duration), 0.0, 1.0)
	var ease_burst := 1.0 - pow(1.0 - burst_t, 3.0)
	var sink_offset := maxf(0.0, progress - 0.55) / 0.45 * 1.15

	for rec in _mouth_records:
		var root_node: Node3D = rec["root"]
		var upper_jaw: Node3D = rec["upper_jaw"]
		var lower_jaw: Node3D = rec["lower_jaw"]
		var mist_ring: MeshInstance3D = rec["mist_ring"]
		if not is_instance_valid(root_node):
			continue

		var start_pos: Vector3 = rec["start_pos"]
		var local_offset: Vector3 = rec["attach_offset"]
		var target_idx: int = int(rec["target_idx"])
		var phase: float = float(rec["phase"])
		var scale_val: float = float(rec["scale"])

		var target_pos := _water_center + local_offset * 0.55
		if target_idx >= 0 and target_idx < _target_bodies.size():
			var tb := _target_bodies[target_idx]
			if is_instance_valid(tb) and tb.global_position.is_finite():
				target_pos = tb.global_position + local_offset

		# Keep mouths surging up out of the glowing water then dragging beneath the surface.
		target_pos.y = minf(target_pos.y, _water_center.y + 0.95) - sink_offset * 0.45
		var cur_pos := start_pos.lerp(target_pos, ease_burst)

		# Rapid jittery lunge/tug vibration while latched.
		var thrash := Vector3(
			sin(_elapsed * 13.0 + phase) * 0.07,
			cos(_elapsed * 16.0 + phase * 1.3) * 0.06,
			sin(_elapsed * 11.5 + phase * 0.7) * 0.07
		) * burst_t
		cur_pos += thrash

		if cur_pos.is_finite():
			root_node.global_position = cur_pos

		# Orient jaws inward toward the player limb center.
		var look_target := target_pos
		if target_idx >= 0 and target_idx < _target_bodies.size():
			var tb2 := _target_bodies[target_idx]
			if is_instance_valid(tb2) and tb2.global_position.is_finite():
				look_target = tb2.global_position
		var dir := look_target - cur_pos
		if dir.is_finite() and dir.length_squared() > 0.002:
			var yaw := atan2(dir.x, dir.z)
			var horiz := Vector2(dir.x, dir.z).length()
			var pitch := -atan2(dir.y, maxf(0.15, horiz))
			root_node.rotation = Vector3(
				pitch + sin(_elapsed * 9.0 + phase) * 0.14,
				yaw + cos(_elapsed * 7.5 + phase) * 0.12,
				sin(_elapsed * 11.0 + phase) * 0.22
			)

		# Snap jaws open & shut aggressively.
		var chomp_wave := 0.5 + 0.5 * sin(_elapsed * chomp_speed + phase)
		var bite_angle := lerpf(0.06, 0.68, pow(chomp_wave, 1.8))
		if is_instance_valid(upper_jaw):
			upper_jaw.rotation.x = -bite_angle
		if is_instance_valid(lower_jaw):
			lower_jaw.rotation.x = bite_angle * 1.15

		# Pulse cursed mist ring at base.
		if is_instance_valid(mist_ring):
			var mist_pulse := scale_val * (0.9 + 0.35 * sin(_elapsed * 8.0 + phase))
			mist_ring.scale = Vector3(mist_pulse, 1.0, mist_pulse)


func _spawn_mummy_mouths() -> void:
	_ensure_materials()
	if not is_instance_valid(_mouth_container):
		return

	var count := maxi(1, mouth_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40416

	for i in range(count):
		var angle := (float(i) / float(count)) * TAU + rng.randf_range(-0.14, 0.14)
		var radius := rng.randf_range(ring_radius_min, ring_radius_max)
		var start_pos := Vector3(
			_water_center.x + cos(angle) * radius,
			_water_center.y - rng.randf_range(0.95, 1.55),
			_water_center.z + sin(angle) * radius
		)

		var target_idx := i % maxi(1, _target_bodies.size())
		var attach_dir := Vector3(cos(angle), rng.randf_range(-0.22, 0.24), sin(angle)).normalized()
		var attach_dist := rng.randf_range(0.32, 0.62)
		var attach_offset := attach_dir * attach_dist

		var mouth_root := Node3D.new()
		mouth_root.name = "MummyMouth_%d" % i
		_mouth_container.add_child(mouth_root)
		mouth_root.global_position = start_pos

		var sc := rng.randf_range(0.88, 1.24)
		mouth_root.scale = Vector3(sc, sc, sc)

		var built := _build_mummy_mouth_mesh(mouth_root, i)
		_mouth_records.append({
			"root": mouth_root,
			"upper_jaw": built["upper_jaw"],
			"lower_jaw": built["lower_jaw"],
			"mist_ring": built["mist_ring"],
			"start_pos": start_pos,
			"attach_offset": attach_offset,
			"target_idx": target_idx,
			"phase": rng.randf_range(0.0, TAU),
			"scale": sc,
		})


func _build_mummy_mouth_mesh(parent: Node3D, idx: int) -> Dictionary:
	# Aged-linen wrapped cranium base + glowing cursed mist collar.
	var neck_wrap := CylinderMesh.new()
	neck_wrap.top_radius = 0.24
	neck_wrap.bottom_radius = 0.34
	neck_wrap.height = 0.48
	neck_wrap.radial_segments = 10
	_add_mesh(parent, neck_wrap, _shared_mats["linen_dark"], Vector3(0.0, -0.04, -0.18), Vector3(72.0, 0.0, 0.0), "LinenNeck")

	# Tattered linen bandage collar strips.
	var strip_mesh := BoxMesh.new()
	strip_mesh.size = Vector3(0.54, 0.09, 0.44)
	_add_mesh(parent, strip_mesh, _shared_mats["linen_aged"], Vector3(0.0, 0.02, -0.14), Vector3(12.0, 0.0, -8.0), "WrapBandA")
	_add_mesh(parent, strip_mesh, _shared_mats["linen_aged"], Vector3(0.0, -0.05, -0.22), Vector3(-16.0, 0.0, 10.0), "WrapBandB")

	# Dark gaping gullet core inside the mouth.
	var maw_core := SphereMesh.new()
	maw_core.radius = 0.18
	maw_core.height = 0.32
	maw_core.radial_segments = 8
	maw_core.rings = 4
	_add_mesh(parent, maw_core, _shared_mats["maw_void"], Vector3(0.0, 0.0, 0.0), Vector3.ZERO, "MawVoid")

	# Upper Jaw Pivot (hinges upward).
	var upper_jaw := Node3D.new()
	upper_jaw.name = "UpperJawPivot"
	upper_jaw.position = Vector3(0.0, 0.05, -0.04)
	parent.add_child(upper_jaw)

	var upper_snout := BoxMesh.new()
	upper_snout.size = Vector3(0.42, 0.15, 0.46)
	_add_mesh(upper_jaw, upper_snout, _shared_mats["linen_aged"], Vector3(0.0, 0.09, 0.20), Vector3.ZERO, "UpperSnout")

	var upper_wrap := BoxMesh.new()
	upper_wrap.size = Vector3(0.45, 0.08, 0.16)
	_add_mesh(upper_jaw, upper_wrap, _shared_mats["linen_dark"], Vector3(0.0, 0.14, 0.16), Vector3(0.0, 0.0, 6.0), "UpperWrapStrip")

	# Glowing cursed green/amber eye-slits peering over the upper jaw wrap.
	var eye_slit := BoxMesh.new()
	eye_slit.size = Vector3(0.095, 0.038, 0.05)
	var eye_mat: Material = _shared_mats["eye_green"] if (idx % 2 == 0) else _shared_mats["eye_amber"]
	for sx in [-0.12, 0.12]:
		_add_mesh(upper_jaw, eye_slit, eye_mat, Vector3(sx, 0.15, 0.31), Vector3(0.0, 0.0, -14.0 if sx < 0.0 else 14.0), "EyeSlit")

	# Jagged yellowed upper fangs.
	var fang_mesh := CylinderMesh.new()
	fang_mesh.top_radius = 0.032
	fang_mesh.bottom_radius = 0.004
	fang_mesh.height = 0.14
	fang_mesh.radial_segments = 5
	for f_x in [-0.15, -0.075, 0.0, 0.075, 0.15]:
		var f_z := 0.38 - absf(f_x) * 0.28
		var fang := _add_mesh(upper_jaw, fang_mesh, _shared_mats["fang"], Vector3(f_x, -0.02, f_z), Vector3(-12.0, 0.0, 0.0), "UpperFang")
		if absf(f_x) > 0.12:
			fang.scale = Vector3(1.15, 1.35, 1.15)

	# Lower Jaw Pivot (hinges downward).
	var lower_jaw := Node3D.new()
	lower_jaw.name = "LowerJawPivot"
	lower_jaw.position = Vector3(0.0, -0.05, -0.04)
	parent.add_child(lower_jaw)

	var lower_mandible := BoxMesh.new()
	lower_mandible.size = Vector3(0.38, 0.12, 0.44)
	_add_mesh(lower_jaw, lower_mandible, _shared_mats["linen_aged"], Vector3(0.0, -0.07, 0.19), Vector3.ZERO, "LowerMandible")

	var lower_wrap := BoxMesh.new()
	lower_wrap.size = Vector3(0.41, 0.07, 0.14)
	_add_mesh(lower_jaw, lower_wrap, _shared_mats["linen_dark"], Vector3(0.0, -0.10, 0.22), Vector3(0.0, 0.0, -7.0), "LowerWrapStrip")

	# Jagged yellowed lower fangs pointing upward.
	var lower_fang := CylinderMesh.new()
	lower_fang.top_radius = 0.004
	lower_fang.bottom_radius = 0.030
	lower_fang.height = 0.13
	lower_fang.radial_segments = 5
	for f_x in [-0.13, -0.045, 0.045, 0.13]:
		var f_z := 0.36 - absf(f_x) * 0.25
		_add_mesh(lower_jaw, lower_fang, _shared_mats["fang"], Vector3(f_x, 0.02, f_z), Vector3(10.0, 0.0, 0.0), "LowerFang")

	# Cursed glowing emerald mist aura ring behind the head.
	var mist_mesh := CylinderMesh.new()
	mist_mesh.top_radius = 0.34
	mist_mesh.bottom_radius = 0.48
	mist_mesh.height = 0.06
	mist_mesh.radial_segments = 10
	var mist_ring := _add_mesh(parent, mist_mesh, _shared_mats["cursed_mist"], Vector3(0.0, -0.04, -0.25), Vector3(90.0, 0.0, 0.0), "CursedMist")

	return {
		"upper_jaw": upper_jaw,
		"lower_jaw": lower_jaw,
		"mist_ring": mist_ring,
	}


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _ensure_materials() -> void:
	if not _shared_mats.is_empty():
		return

	var linen_aged := StandardMaterial3D.new()
	linen_aged.albedo_color = Color(0.76, 0.68, 0.48, 1.0)
	linen_aged.roughness = 0.90

	var linen_dark := StandardMaterial3D.new()
	linen_dark.albedo_color = Color(0.46, 0.39, 0.26, 1.0)
	linen_dark.roughness = 0.94

	var fang := StandardMaterial3D.new()
	fang.albedo_color = Color(0.92, 0.85, 0.56, 1.0)
	fang.roughness = 0.42
	fang.metallic = 0.06

	var maw_void := StandardMaterial3D.new()
	maw_void.albedo_color = Color(0.04, 0.02, 0.05, 1.0)
	maw_void.roughness = 0.95

	var eye_green := StandardMaterial3D.new()
	eye_green.albedo_color = Color(0.28, 1.0, 0.54, 1.0)
	eye_green.emission_enabled = true
	eye_green.emission = Color(0.24, 1.0, 0.48, 1.0)
	eye_green.emission_energy_multiplier = 4.2
	eye_green.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var eye_amber := StandardMaterial3D.new()
	eye_amber.albedo_color = Color(1.0, 0.72, 0.18, 1.0)
	eye_amber.emission_enabled = true
	eye_amber.emission = Color(1.0, 0.64, 0.12, 1.0)
	eye_amber.emission_energy_multiplier = 4.2
	eye_amber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var cursed_mist := StandardMaterial3D.new()
	cursed_mist.albedo_color = Color(0.16, 0.92, 0.66, 0.42)
	cursed_mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cursed_mist.cull_mode = BaseMaterial3D.CULL_DISABLED
	cursed_mist.emission_enabled = true
	cursed_mist.emission = Color(0.14, 0.88, 0.62, 1.0)
	cursed_mist.emission_energy_multiplier = 1.9

	_shared_mats = {
		"linen_aged": linen_aged,
		"linen_dark": linen_dark,
		"fang": fang,
		"maw_void": maw_void,
		"eye_green": eye_green,
		"eye_amber": eye_amber,
		"cursed_mist": cursed_mist,
	}
