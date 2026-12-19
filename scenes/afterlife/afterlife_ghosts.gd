extends Node3D

## Spawns 8 translucent glowing cyan/emerald/gold Egyptian spirit apparitions
## around AfterlifeBoat and along the flanking Duat riverbanks.
## Spirits bob, gently orbit/sway, wave wispy lower robes, and scroll toward +Z
## (~4.8 m/s, wrapping seamlessly from +34 to -34) to sell forward sailing motion.
## Purely visual (ZERO physics colliders, NO class_name).

@export var ghost_count: int = 8
@export var scroll_speed: float = 4.8
@export var wrap_z_min: float = -34.0
@export var wrap_z_max: float = 34.0
@export var seed_value: int = 90210

var _ghost_records: Array[Dictionary] = []
var _time: float = 0.0
var _spawned: bool = false


func _ready() -> void:
	_spawn_ghosts()


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta
	var span := maxf(1.0, wrap_z_max - wrap_z_min)

	for rec in _ghost_records:
		var root_node: Node3D = rec["root"]
		var visual_pivot: Node3D = rec["pivot"]
		if not is_instance_valid(root_node) or not is_instance_valid(visual_pivot):
			continue

		var z_anchor: float = float(rec["z_anchor"]) + scroll_speed * delta
		if z_anchor > wrap_z_max:
			z_anchor -= span * floorf((z_anchor - wrap_z_min) / span)
		rec["z_anchor"] = z_anchor

		var base_x: float = float(rec["base_x"])
		var base_y: float = float(rec["base_y"])
		var phase: float = float(rec["phase"])
		var bob_freq: float = float(rec["bob_freq"])
		var bob_amp: float = float(rec["bob_amp"])
		var orbit_rx: float = float(rec["orbit_rx"])
		var orbit_rz: float = float(rec["orbit_rz"])
		var orbit_freq: float = float(rec["orbit_freq"])

		var bob_y := sin(_time * bob_freq + phase) * bob_amp
		var orbit_x := cos(_time * orbit_freq + phase) * orbit_rx
		var orbit_z := sin(_time * orbit_freq + phase * 1.3) * orbit_rz

		var next_pos := Vector3(base_x + orbit_x, base_y + bob_y, z_anchor + orbit_z)
		if next_pos.is_finite():
			root_node.position = next_pos

		# Gentle spectral sway & yaw drift toward the boat.
		var base_yaw: float = float(rec["base_yaw"])
		visual_pivot.rotation = Vector3(
			deg_to_rad(sin(_time * 1.7 + phase) * 7.0),
			base_yaw + sin(_time * 0.9 + phase) * 0.22,
			deg_to_rad(cos(_time * 1.4 + phase) * 8.0)
		)

		# Animate wispy lower robe tendrils.
		var wisps: Array = rec["wisps"]
		for w_i in range(wisps.size()):
			var wisp: Node3D = wisps[w_i]
			if is_instance_valid(wisp):
				var w_phase := phase + float(w_i) * 1.4
				wisp.rotation.x = deg_to_rad(sin(_time * 3.1 + w_phase) * 14.0)
				wisp.rotation.z = deg_to_rad(cos(_time * 2.6 + w_phase) * 11.0)


func reset_ghosts() -> void:
	_time = 0.0
	for rec in _ghost_records:
		rec["z_anchor"] = rec["initial_z"]
		var root_node: Node3D = rec["root"]
		if is_instance_valid(root_node):
			root_node.position = Vector3(float(rec["base_x"]), float(rec["base_y"]), float(rec["initial_z"]))


func get_ghost_count() -> int:
	return _ghost_records.size()


func _spawn_ghosts() -> void:
	if _spawned:
		return
	_spawned = true

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var palette: Array[Color] = [
		Color(0.24, 0.92, 1.0, 0.56),   # Spectral cyan
		Color(0.22, 0.95, 0.66, 0.56),  # Duat emerald
		Color(1.0, 0.85, 0.34, 0.54),   # Osirian gold
	]

	var span := maxf(1.0, wrap_z_max - wrap_z_min)
	var count := maxi(1, ghost_count)

	for i in range(count):
		var tint: Color = palette[i % palette.size()]
		var side := -1.0 if (i % 2 == 0) else 1.0
		var dist_x := rng.randf_range(4.9, 13.5)
		var base_x := side * dist_x
		var base_y := rng.randf_range(1.15, 3.65)
		var init_z := wrap_z_min + (float(i) + 0.5) * (span / float(count)) + rng.randf_range(-1.6, 1.6)
		init_z = wrapf(init_z - wrap_z_min, 0.0, span) + wrap_z_min

		var ghost_root := Node3D.new()
		ghost_root.name = "AfterlifeGhost_%d" % i
		ghost_root.position = Vector3(base_x, base_y, init_z)
		add_child(ghost_root)

		var visual_pivot := Node3D.new()
		visual_pivot.name = "VisualPivot"
		ghost_root.add_child(visual_pivot)

		var wisps := _build_ghost_silhouette(visual_pivot, tint)
		var sc := rng.randf_range(0.92, 1.32)
		visual_pivot.scale = Vector3(sc, sc, sc)

		var base_yaw := atan2(-base_x, 3.0)
		visual_pivot.rotation.y = base_yaw

		_ghost_records.append({
			"root": ghost_root,
			"pivot": visual_pivot,
			"wisps": wisps,
			"base_x": base_x,
			"base_y": base_y,
			"initial_z": init_z,
			"z_anchor": init_z,
			"base_yaw": base_yaw,
			"phase": rng.randf_range(0.0, TAU),
			"bob_freq": rng.randf_range(1.3, 2.2),
			"bob_amp": rng.randf_range(0.28, 0.52),
			"orbit_rx": rng.randf_range(0.45, 0.95),
			"orbit_rz": rng.randf_range(0.4, 0.9),
			"orbit_freq": rng.randf_range(0.65, 1.15),
		})


func _build_ghost_silhouette(parent: Node3D, tint: Color) -> Array[Node3D]:
	var shroud_mat := StandardMaterial3D.new()
	shroud_mat.albedo_color = tint
	shroud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shroud_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shroud_mat.roughness = 0.25
	shroud_mat.emission_enabled = true
	shroud_mat.emission = Color(tint.r, tint.g, tint.b, 1.0)
	shroud_mat.emission_energy_multiplier = 1.65

	var inner_mat := StandardMaterial3D.new()
	inner_mat.albedo_color = Color(tint.r, tint.g, tint.b, 0.34)
	inner_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	inner_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	inner_mat.emission_enabled = true
	inner_mat.emission = Color(tint.r, tint.g, tint.b, 1.0)
	inner_mat.emission_energy_multiplier = 2.1

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.96, 0.72, 1.0)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.92, 0.45, 1.0)
	eye_mat.emission_energy_multiplier = 4.5
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Translucent spectral torso mantle.
	var mantle := CylinderMesh.new()
	mantle.top_radius = 0.22
	mantle.bottom_radius = 0.44
	mantle.height = 1.18
	mantle.radial_segments = 10
	var mantle_mi := MeshInstance3D.new()
	mantle_mi.name = "SpiritMantle"
	mantle_mi.mesh = mantle
	mantle_mi.material_override = shroud_mat
	mantle_mi.position = Vector3(0.0, 0.25, 0.0)
	parent.add_child(mantle_mi)

	# Hooded Pharaoh Nemes Headcloth & head silhouette.
	var hood := CylinderMesh.new()
	hood.top_radius = 0.14
	hood.bottom_radius = 0.34
	hood.height = 0.46
	hood.radial_segments = 10
	var hood_mi := MeshInstance3D.new()
	hood_mi.name = "NemesHood"
	hood_mi.mesh = hood
	hood_mi.material_override = shroud_mat
	hood_mi.position = Vector3(0.0, 1.04, -0.02)
	hood_mi.scale = Vector3(1.25, 1.0, 0.95)
	parent.add_child(hood_mi)

	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.34
	head.radial_segments = 10
	head.rings = 6
	var head_mi := MeshInstance3D.new()
	head_mi.name = "SpiritHead"
	head_mi.mesh = head
	head_mi.material_override = inner_mat
	head_mi.position = Vector3(0.0, 1.02, 0.04)
	parent.add_child(head_mi)

	# Glowing spectral eyes peering from under the hood.
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.032
	eye_mesh.height = 0.05
	for sx in [-0.065, 0.065]:
		var eye_mi := MeshInstance3D.new()
		eye_mi.name = "GhostEye"
		eye_mi.mesh = eye_mesh
		eye_mi.material_override = eye_mat
		eye_mi.position = Vector3(sx, 1.04, 0.16)
		parent.add_child(eye_mi)

	# Subtle outstretched spectral arms.
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.11, 0.54, 0.14)
	for side in [-1.0, 1.0]:
		var arm_mi := MeshInstance3D.new()
		arm_mi.name = "SpiritArm"
		arm_mi.mesh = arm_mesh
		arm_mi.material_override = inner_mat
		arm_mi.position = Vector3(side * 0.34, 0.58, 0.14)
		arm_mi.rotation_degrees = Vector3(-42.0, 0.0, side * -18.0)
		parent.add_child(arm_mi)

	# Multi-layered wispy trailing lower robes.
	var wisps: Array[Node3D] = []
	var wisp_mesh := CylinderMesh.new()
	wisp_mesh.top_radius = 0.18
	wisp_mesh.bottom_radius = 0.02
	wisp_mesh.height = 1.05
	wisp_mesh.radial_segments = 8

	var wisp_offsets := [
		Vector3(0.0, -0.32, 0.0),
		Vector3(-0.22, -0.28, -0.06),
		Vector3(0.22, -0.28, -0.06),
		Vector3(0.0, -0.26, -0.18),
	]
	for w_i in range(wisp_offsets.size()):
		var wisp_pivot := Node3D.new()
		wisp_pivot.name = "RobeWispPivot_%d" % w_i
		wisp_pivot.position = wisp_offsets[w_i]
		parent.add_child(wisp_pivot)

		var wisp_mi := MeshInstance3D.new()
		wisp_mi.name = "RobeWispMesh"
		wisp_mi.mesh = wisp_mesh
		wisp_mi.material_override = inner_mat
		wisp_mi.position = Vector3(0.0, -0.5, 0.0)
		wisp_mi.scale = Vector3(0.9 if w_i == 0 else 0.58, 1.15 if w_i == 0 else 0.95, 0.9)
		wisp_pivot.add_child(wisp_mi)
		wisps.append(wisp_pivot)

	return wisps
