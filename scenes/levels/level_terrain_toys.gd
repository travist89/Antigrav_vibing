extends RefCounted

## Interactive Terrain Set-Piece Toys (Godot 4.6.1 / Jolt-safe).
## Factory helpers for breakable shortcut walls, vitality size-up elixirs,
## and elevated shortcut catwalks with high-poly sculptural silhouettes.

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")


static func _make_mat(
	albedo: Color,
	roughness: float = 0.72,
	metallic: float = 0.08,
	emission: Color = Color(0.0, 0.0, 0.0, 1.0),
	emission_energy: float = 0.0
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	return mat


class BreakableWallNode extends Node3D:
	const SHATTER_DURATION := 2.2
	const LEG_SMASH_RANGE := 2.2
	const LEG_SMASH_SPEED := 4.8
	const LEG_MIN_SCALE := 1.15
	const CHARIOT_SMASH_RANGE := 2.8
	const CHARIOT_SMASH_SPEED := 10.0
	const WALL_DEPTH := 1.05
	const DEBRIS_GRAVITY := 22.0

	var _player: Node3D = null
	var _wall_width: float = 4.0
	var _wall_height: float = 3.2
	var _collider_body: StaticBody3D = null
	var _collider_shape: CollisionShape3D = null
	var _crack_group: Node3D = null
	var _callout_label: Label3D = null

	var _blocks: Array[MeshInstance3D] = []
	var _block_home_pos: Array[Vector3] = []
	var _block_home_rot: Array[Vector3] = []
	var _block_vel: Array[Vector3] = []
	var _block_ang_vel: Array[Vector3] = []

	var _is_shattered: bool = false
	var _shatter_timer: float = 0.0

	func setup(
		width: float,
		height: float,
		wall_color: Color,
		crack_color: Color,
		player: Node3D
	) -> void:
		_wall_width = maxf(1.4, width)
		_wall_height = maxf(1.4, height)
		_player = player
		_build_geometry(wall_color, crack_color)

	func set_player(p: Node3D) -> void:
		_player = p

	func reset_toy() -> void:
		_is_shattered = false
		_shatter_timer = 0.0
		if is_instance_valid(_collider_body):
			_collider_body.collision_layer = 1
		if is_instance_valid(_collider_shape):
			_collider_shape.disabled = false
		if is_instance_valid(_crack_group):
			_crack_group.visible = true
		if is_instance_valid(_callout_label):
			_callout_label.visible = true
		for i in range(_blocks.size()):
			var blk := _blocks[i]
			if is_instance_valid(blk):
				blk.visible = true
				blk.position = _block_home_pos[i]
				blk.rotation = _block_home_rot[i]
				blk.scale = Vector3.ONE
			_block_vel[i] = Vector3.ZERO
			_block_ang_vel[i] = Vector3.ZERO

	func _build_geometry(wall_color: Color, crack_color: Color) -> void:
		# Solid Jolt-safe StaticBody3D blocking the lane width.
		_collider_body = StaticBody3D.new()
		_collider_body.name = "WallCollider"
		_collider_body.collision_layer = 1
		_collider_body.collision_mask = 0
		add_child(_collider_body)

		_collider_shape = CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = Vector3(_wall_width, _wall_height, WALL_DEPTH)
		_collider_shape.shape = box_shape
		_collider_shape.position = Vector3(0.0, _wall_height * 0.5, 0.0)
		_collider_body.add_child(_collider_shape)

		# 6 sculpted beveled masonry blocks (3 columns x 2 staggered rows).
		var cols := 3
		var rows := 2
		var gap := 0.07
		var block_h := (_wall_height - gap) / float(rows)
		var base_mat := StandardMaterial3D.new()
		base_mat.albedo_color = wall_color
		base_mat.roughness = 0.76
		base_mat.metallic = 0.12

		var alt_mat := StandardMaterial3D.new()
		alt_mat.albedo_color = wall_color.darkened(0.11)
		alt_mat.roughness = 0.80
		alt_mat.metallic = 0.10

		var row_col_fracs: Array = [
			[0.34, 0.32, 0.34],
			[0.28, 0.44, 0.28],
		]

		for r in range(rows):
			var fracs: Array = row_col_fracs[r]
			var cursor_x := -_wall_width * 0.5
			var cy := block_h * 0.5 + float(r) * (block_h + gap)
			for c in range(cols):
				var frac := float(fracs[c])
				var bw := maxf(0.32, _wall_width * frac - gap)
				var cx := cursor_x + (_wall_width * frac) * 0.5
				cursor_x += _wall_width * frac

				var depth_jitter := WALL_DEPTH + (0.08 if ((r + c) % 2 == 0) else -0.04)
				var blk := MeshInstance3D.new()
				blk.name = "WallBlock_%d_%d" % [r, c]
				blk.mesh = HighPolyMeshKit.make_beveled_box(
					Vector3(bw, block_h, depth_jitter),
					minf(0.11, minf(bw, block_h) * 0.16)
				)
				blk.material_override = base_mat if ((r + c) % 2 == 0) else alt_mat
				var home_pos := Vector3(cx, cy, 0.0)
				var home_rot := Vector3(
					0.0,
					deg_to_rad(1.4 if ((r + c) % 2 == 0) else -1.4),
					deg_to_rad(0.8 if (c == 0) else (-0.8 if (c == 2) else 0.0))
				)
				blk.position = home_pos
				blk.rotation = home_rot
				add_child(blk)

				_blocks.append(blk)
				_block_home_pos.append(home_pos)
				_block_home_rot.append(home_rot)
				_block_vel.append(Vector3.ZERO)
				_block_ang_vel.append(Vector3.ZERO)

		# Glowing fissure crack strips across mortar lines & diagonal stress fractures.
		_crack_group = Node3D.new()
		_crack_group.name = "CrackFissures"
		add_child(_crack_group)

		var crack_mat := StandardMaterial3D.new()
		crack_mat.albedo_color = crack_color
		crack_mat.roughness = 0.28
		crack_mat.emission_enabled = true
		crack_mat.emission = crack_color
		crack_mat.emission_energy_multiplier = 2.6

		# Horizontal central fissure
		_add_crack_strip(
			Vector3(_wall_width * 0.94, 0.085, WALL_DEPTH + 0.14),
			Vector3(0.0, _wall_height * 0.5, 0.0),
			Vector3.ZERO,
			crack_mat
		)
		# Two angled fracture cracks
		var diag_len := minf(_wall_width * 0.58, _wall_height * 0.92)
		_add_crack_strip(
			Vector3(diag_len, 0.075, WALL_DEPTH + 0.16),
			Vector3(-_wall_width * 0.16, _wall_height * 0.52, 0.0),
			Vector3(0.0, 0.0, deg_to_rad(36.0)),
			crack_mat
		)
		_add_crack_strip(
			Vector3(diag_len * 0.92, 0.075, WALL_DEPTH + 0.16),
			Vector3(_wall_width * 0.18, _wall_height * 0.48, 0.0),
			Vector3(0.0, 0.0, deg_to_rad(-32.0)),
			crack_mat
		)
		# Vertical stress crack near center
		_add_crack_strip(
			Vector3(0.08, _wall_height * 0.78, WALL_DEPTH + 0.15),
			Vector3(0.0, _wall_height * 0.52, 0.0),
			Vector3(0.0, 0.0, deg_to_rad(7.0)),
			crack_mat
		)

		# Crisp floating Label3D callout.
		_callout_label = Label3D.new()
		_callout_label.name = "WallHintLabel"
		_callout_label.text = "SMASH WITH BIG 3RD LEG\nOR CHARIOT RAM!"
		_callout_label.font_size = 44
		_callout_label.outline_size = 12
		_callout_label.modulate = Color(1.0, 0.95, 0.76, 1.0)
		_callout_label.outline_modulate = Color(0.10, 0.05, 0.02, 0.95)
		_callout_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_callout_label.no_depth_test = false
		_callout_label.position = Vector3(0.0, _wall_height + 1.05, 0.0)
		add_child(_callout_label)

	func _add_crack_strip(size: Vector3, pos: Vector3, rot: Vector3, mat: Material) -> void:
		var strip := MeshInstance3D.new()
		strip.mesh = HighPolyMeshKit.make_beveled_box(size, 0.02)
		strip.material_override = mat
		strip.position = pos
		strip.rotation = rot
		_crack_group.add_child(strip)

	func _distance_to_wall_surface(world_pos: Vector3) -> float:
		var local_p := to_local(world_pos)
		var clamped := Vector3(
			clampf(local_p.x, -_wall_width * 0.5, _wall_width * 0.5),
			clampf(local_p.y, 0.0, _wall_height),
			clampf(local_p.z, -WALL_DEPTH * 0.5, WALL_DEPTH * 0.5)
		)
		return local_p.distance_to(clamped)

	func _physics_process(delta: float) -> void:
		if _is_shattered:
			_update_debris(delta)
			return

		var impact_origin := Vector3.ZERO
		var impact_dir := Vector3.ZERO
		var should_shatter := false

		# 1. Check player's giant_foot or broken_shin with enlarged 3rd leg.
		if is_instance_valid(_player):
			var leg_scale := 1.35
			if _player.has_method("get_third_leg_scale"):
				leg_scale = float(_player.call("get_third_leg_scale"))
			if leg_scale >= LEG_MIN_SCALE:
				var foot_rb := LevelTerrainToysHelper.resolve_player_body(_player, "giant_foot", "GiantFoot")
				var shin_rb := LevelTerrainToysHelper.resolve_player_body(_player, "broken_shin", "BrokenShin")
				var leg_bodies: Array[RigidBody3D] = []
				if is_instance_valid(foot_rb):
					leg_bodies.append(foot_rb)
				if is_instance_valid(shin_rb):
					leg_bodies.append(shin_rb)
				for rb in leg_bodies:
					var speed: float = rb.linear_velocity.length()
					if speed >= LEG_SMASH_SPEED and _distance_to_wall_surface(rb.global_position) <= LEG_SMASH_RANGE:
						should_shatter = true
						impact_origin = rb.global_position
						impact_dir = rb.linear_velocity.normalized()
						break

		# 2. Check any Chariot / wheelbarrow_tools body ramming the wall.
		if not should_shatter and is_inside_tree():
			var tools := get_tree().get_nodes_in_group("wheelbarrow_tools")
			for wb in tools:
				var rb := LevelTerrainToysHelper.resolve_wheelbarrow_body(wb)
				if not is_instance_valid(rb):
					continue
				var speed := rb.linear_velocity.length()
				if speed >= CHARIOT_SMASH_SPEED and _distance_to_wall_surface(rb.global_position) <= CHARIOT_SMASH_RANGE:
					should_shatter = true
					impact_origin = rb.global_position
					impact_dir = rb.linear_velocity.normalized()
					break

		if should_shatter:
			_shatter(impact_origin, impact_dir)

	func _shatter(impact_origin: Vector3, impact_dir: Vector3) -> void:
		_is_shattered = true
		_shatter_timer = SHATTER_DURATION

		if is_instance_valid(_collider_shape):
			_collider_shape.disabled = true
		if is_instance_valid(_collider_body):
			_collider_body.collision_layer = 0
		if is_instance_valid(_crack_group):
			_crack_group.visible = false
		if is_instance_valid(_callout_label):
			_callout_label.visible = false

		var local_hit := to_local(impact_origin)
		var local_dir := (global_transform.basis.inverse() * impact_dir).normalized()
		if local_dir.length_squared() < 0.01:
			local_dir = Vector3(0.0, 0.25, -1.0).normalized()

		for i in range(_blocks.size()):
			var home := _block_home_pos[i]
			var radial := (home - local_hit)
			if radial.length_squared() < 0.04:
				radial = Vector3((float(i % 3) - 1.0) * 0.8, 0.6, -1.0)
			radial = radial.normalized()
			var blast_dir := (local_dir * 0.72 + radial * 0.68 + Vector3(0.0, 0.45 + 0.12 * float(i % 2), 0.0)).normalized()
			var launch_speed := 10.5 + float((i * 37) % 5) * 1.45
			_block_vel[i] = blast_dir * launch_speed
			_block_ang_vel[i] = Vector3(
				3.8 * (1.0 if (i % 2 == 0) else -1.0),
				4.5 * (1.0 if (i % 3 == 0) else -1.0),
				3.2 * (-1.0 if (i >= 3) else 1.0)
			)

		if is_instance_valid(_player):
			if _player.has_method("trigger_trick_callout"):
				_player.call("trigger_trick_callout", "WALL SHATTERED!", 1.8)
			if _player.has_method("trigger_impact_crunch"):
				_player.call("trigger_impact_crunch", global_position + Vector3(0.0, _wall_height * 0.5, 0.0), 1.0)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_wall_shatter"):
			am.play_wall_shatter()

	func _update_debris(delta: float) -> void:
		if _shatter_timer <= 0.0:
			return
		_shatter_timer = maxf(0.0, _shatter_timer - delta)
		var t_norm := _shatter_timer / SHATTER_DURATION
		var scale_factor := clampf(t_norm * 2.2, 0.02, 1.0)
		for i in range(_blocks.size()):
			var blk := _blocks[i]
			if not is_instance_valid(blk):
				continue
			if _shatter_timer <= 0.0:
				blk.visible = false
				continue
			_block_vel[i].y -= DEBRIS_GRAVITY * delta
			blk.position += _block_vel[i] * delta
			blk.rotation += _block_ang_vel[i] * delta
			blk.scale = Vector3.ONE * scale_factor


class SizeElixirNode extends Node3D:
	const PICKUP_RANGE := 2.2
	const RESPAWN_SECONDS := 9.0
	const CRYSTAL_BASE_Y := 2.08

	var _player: Node3D = null
	var _target_scale: float = 1.65
	var _duration: float = 16.0
	var _is_size_down: bool = false
	var _active: bool = true
	var _respawn_timer: float = 0.0
	var _anim_time: float = 0.0

	var _crystal_pivot: Node3D = null
	var _halo_ring: MeshInstance3D = null
	var _glow_light: OmniLight3D = null
	var _label: Label3D = null

	func setup(target_scale: float, duration: float, player: Node3D, is_size_down: bool = false) -> void:
		_target_scale = target_scale
		_duration = duration
		_player = player
		_is_size_down = is_size_down or (target_scale < 1.0)
		_build_geometry()

	func set_player(p: Node3D) -> void:
		_player = p

	func reset_toy() -> void:
		_active = true
		_respawn_timer = 0.0
		_set_active_visuals(true)

	func _set_active_visuals(is_on: bool) -> void:
		if is_instance_valid(_crystal_pivot):
			_crystal_pivot.visible = is_on
		if is_instance_valid(_glow_light):
			_glow_light.visible = is_on
		if is_instance_valid(_label):
			_label.visible = is_on
			_label.text = "WANK IT\nSIZE DOWN!" if _is_size_down else "ED PILL\nSIZE UP!"

	func _build_geometry() -> void:
		var stone_mat := StandardMaterial3D.new()
		stone_mat.albedo_color = Color(0.76, 0.73, 0.68, 1.0)
		stone_mat.roughness = 0.72
		stone_mat.metallic = 0.08

		var accent_col := Color(1.0, 0.56, 0.44, 1.0) if _is_size_down else Color(0.24, 0.62, 1.0, 1.0)
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = accent_col
		ring_mat.roughness = 0.22
		ring_mat.metallic = 0.68
		ring_mat.emission_enabled = true
		ring_mat.emission = accent_col
		ring_mat.emission_energy_multiplier = 1.65

		# Fluted stone plinth with beveled base and glowing collar ring.
		var base_slab := MeshInstance3D.new()
		base_slab.mesh = HighPolyMeshKit.make_beveled_box(Vector3(1.56, 0.24, 1.56), 0.06)
		base_slab.material_override = stone_mat
		base_slab.position = Vector3(0.0, 0.12, 0.0)
		add_child(base_slab)

		var plinth := MeshInstance3D.new()
		plinth.mesh = HighPolyMeshKit.make_fluted_column(0.56, 0.86, 12, 32)
		plinth.material_override = stone_mat
		plinth.position = Vector3(0.0, 0.67, 0.0)
		add_child(plinth)

		var collar := MeshInstance3D.new()
		collar.mesh = HighPolyMeshKit.make_torus(0.58, 0.075, 24, 12)
		collar.material_override = ring_mat
		collar.position = Vector3(0.0, 1.12, 0.0)
		add_child(collar)

		# Floating spinning icon pivot (3D Pill Capsule for ED Pill, 3D Open Human Hand for Wank It!)
		_crystal_pivot = Node3D.new()
		_crystal_pivot.name = "PickupIconPivot"
		_crystal_pivot.position = Vector3(0.0, CRYSTAL_BASE_Y, 0.0)
		add_child(_crystal_pivot)

		if _is_size_down:
			_build_open_hand_icon(_crystal_pivot)
		else:
			_build_pill_capsule_icon(_crystal_pivot)

		_halo_ring = MeshInstance3D.new()
		_halo_ring.name = "OrbitHalo"
		_halo_ring.mesh = HighPolyMeshKit.make_torus(0.86, 0.055, 28, 12)
		_halo_ring.material_override = ring_mat
		_halo_ring.rotation_degrees = Vector3(62.0, 0.0, 18.0)
		_crystal_pivot.add_child(_halo_ring)

		_glow_light = OmniLight3D.new()
		_glow_light.name = "PickupGlow"
		_glow_light.light_color = Color(1.0, 0.72, 0.56, 1.0) if _is_size_down else Color(0.32, 0.72, 1.0, 1.0)
		_glow_light.light_energy = 2.2
		_glow_light.omni_range = 6.5
		_glow_light.position = Vector3(0.0, CRYSTAL_BASE_Y, 0.0)
		add_child(_glow_light)

		_label = Label3D.new()
		_label.name = "PickupLabel"
		_label.text = "WANK IT\nSIZE DOWN!" if _is_size_down else "ED PILL\nSIZE UP!"
		_label.font_size = 46
		_label.outline_size = 12
		_label.modulate = Color(1.0, 0.88, 0.78, 1.0) if _is_size_down else Color(0.82, 0.94, 1.0, 1.0)
		_label.outline_modulate = Color(0.24, 0.08, 0.06, 0.95) if _is_size_down else Color(0.04, 0.14, 0.34, 0.95)
		_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_label.position = Vector3(0.0, 3.38, 0.0)
		add_child(_label)

	func _build_pill_capsule_icon(pivot: Node3D) -> void:
		# Iconic two-tone glossy blue & white 3D Pill Capsule tilted at 34 degrees!
		var pill_root := Node3D.new()
		pill_root.rotation_degrees = Vector3(0.0, 0.0, -34.0)
		pivot.add_child(pill_root)

		var blue_mat := StandardMaterial3D.new()
		blue_mat.albedo_color = Color(0.14, 0.52, 0.98, 1.0)
		blue_mat.roughness = 0.12
		blue_mat.metallic = 0.12
		blue_mat.clearcoat_enabled = true
		blue_mat.clearcoat = 0.9
		blue_mat.emission_enabled = true
		blue_mat.emission = Color(0.16, 0.54, 1.0, 1.0)
		blue_mat.emission_energy_multiplier = 0.75

		var white_mat := StandardMaterial3D.new()
		white_mat.albedo_color = Color(0.96, 0.97, 0.99, 1.0)
		white_mat.roughness = 0.14
		white_mat.metallic = 0.08
		white_mat.clearcoat_enabled = true
		white_mat.clearcoat = 0.85
		white_mat.emission_enabled = true
		white_mat.emission = Color(0.85, 0.92, 1.0, 1.0)
		white_mat.emission_energy_multiplier = 0.35

		var seam_mat := StandardMaterial3D.new()
		seam_mat.albedo_color = Color(0.85, 0.90, 0.98, 1.0)
		seam_mat.metallic = 0.65
		seam_mat.roughness = 0.25

		var r := 0.29
		var half_cyl := 0.32

		# Top blue half (cylinder + hemisphere cap)
		var top_cyl_mesh := CylinderMesh.new()
		top_cyl_mesh.top_radius = r
		top_cyl_mesh.bottom_radius = r
		top_cyl_mesh.height = half_cyl
		top_cyl_mesh.radial_segments = 24
		var top_cyl := MeshInstance3D.new()
		top_cyl.mesh = top_cyl_mesh
		top_cyl.material_override = blue_mat
		top_cyl.position = Vector3(0.0, half_cyl * 0.5, 0.0)
		pill_root.add_child(top_cyl)

		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = r
		cap_mesh.height = r * 2.0
		cap_mesh.radial_segments = 24
		cap_mesh.rings = 14
		var top_cap := MeshInstance3D.new()
		top_cap.mesh = cap_mesh
		top_cap.material_override = blue_mat
		top_cap.position = Vector3(0.0, half_cyl, 0.0)
		pill_root.add_child(top_cap)

		# Bottom white half (slightly narrower inner sleeve + hemisphere cap)
		var bot_cyl_mesh := CylinderMesh.new()
		bot_cyl_mesh.top_radius = r * 0.95
		bot_cyl_mesh.bottom_radius = r * 0.95
		bot_cyl_mesh.height = half_cyl
		bot_cyl_mesh.radial_segments = 24
		var bot_cyl := MeshInstance3D.new()
		bot_cyl.mesh = bot_cyl_mesh
		bot_cyl.material_override = white_mat
		bot_cyl.position = Vector3(0.0, -half_cyl * 0.5, 0.0)
		pill_root.add_child(bot_cyl)

		var bot_cap_mesh := SphereMesh.new()
		bot_cap_mesh.radius = r * 0.95
		bot_cap_mesh.height = r * 1.90
		bot_cap_mesh.radial_segments = 24
		bot_cap_mesh.rings = 14
		var bot_cap := MeshInstance3D.new()
		bot_cap.mesh = bot_cap_mesh
		bot_cap.material_override = white_mat
		bot_cap.position = Vector3(0.0, -half_cyl, 0.0)
		pill_root.add_child(bot_cap)

		# Crisp capsule seam ring
		var seam := MeshInstance3D.new()
		seam.mesh = HighPolyMeshKit.make_torus(r * 0.99, 0.022, 24, 10)
		seam.material_override = seam_mat
		pill_root.add_child(seam)

	func _build_open_hand_icon(pivot: Node3D) -> void:
		# Sculpted 3D open human hand (palm + wrist + 4 splayed fingers + thumb)!
		var hand_root := Node3D.new()
		hand_root.position = Vector3(0.0, -0.10, 0.0)
		pivot.add_child(hand_root)

		var skin_mat := StandardMaterial3D.new()
		skin_mat.albedo_color = Color(0.96, 0.76, 0.62, 1.0)
		skin_mat.roughness = 0.42
		skin_mat.metallic = 0.04
		skin_mat.emission_enabled = true
		skin_mat.emission = Color(0.98, 0.62, 0.46, 1.0)
		skin_mat.emission_energy_multiplier = 0.48

		# Rounded palm
		var palm := MeshInstance3D.new()
		palm.mesh = HighPolyMeshKit.make_beveled_box(Vector3(0.54, 0.56, 0.16), 0.06)
		palm.material_override = skin_mat
		palm.position = Vector3(0.0, 0.0, 0.0)
		hand_root.add_child(palm)

		# Wrist base
		var wrist_mesh := CylinderMesh.new()
		wrist_mesh.top_radius = 0.19
		wrist_mesh.bottom_radius = 0.17
		wrist_mesh.height = 0.24
		wrist_mesh.radial_segments = 18
		var wrist := MeshInstance3D.new()
		wrist.mesh = wrist_mesh
		wrist.material_override = skin_mat
		wrist.position = Vector3(0.0, -0.34, 0.0)
		hand_root.add_child(wrist)

		# 4 splayed fingers (Index, Middle, Ring, Pinky)
		var finger_specs := [
			{"x": -0.20, "len": 0.46, "r": 0.058, "tilt": 11.0},
			{"x": -0.065, "len": 0.54, "r": 0.060, "tilt": 3.0},
			{"x": 0.075, "len": 0.49, "r": 0.058, "tilt": -4.0},
			{"x": 0.20, "len": 0.38, "r": 0.052, "tilt": -13.0},
		]
		for fs in finger_specs:
			var f_pivot := Node3D.new()
			f_pivot.position = Vector3(float(fs["x"]), 0.25, 0.0)
			f_pivot.rotation_degrees = Vector3(0.0, 0.0, float(fs["tilt"]))
			hand_root.add_child(f_pivot)
			var cap := CapsuleMesh.new()
			cap.radius = float(fs["r"])
			cap.height = float(fs["len"])
			cap.radial_segments = 14
			cap.rings = 6
			var f_mi := MeshInstance3D.new()
			f_mi.mesh = cap
			f_mi.material_override = skin_mat
			f_mi.position = Vector3(0.0, float(fs["len"]) * 0.46, 0.0)
			f_pivot.add_child(f_mi)

		# Angled thumb on the left side
		var thumb_pivot := Node3D.new()
		thumb_pivot.position = Vector3(-0.27, -0.06, 0.02)
		thumb_pivot.rotation_degrees = Vector3(0.0, 0.0, 48.0)
		hand_root.add_child(thumb_pivot)
		var thumb_cap := CapsuleMesh.new()
		thumb_cap.radius = 0.068
		thumb_cap.height = 0.38
		thumb_cap.radial_segments = 14
		thumb_cap.rings = 6
		var thumb_mi := MeshInstance3D.new()
		thumb_mi.mesh = thumb_cap
		thumb_mi.material_override = skin_mat
		thumb_mi.position = Vector3(0.0, 0.16, 0.0)
		thumb_pivot.add_child(thumb_mi)

	func _physics_process(delta: float) -> void:
		_anim_time += delta
		if not _active:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				_active = true
				_respawn_timer = 0.0
				_set_active_visuals(true)
			return

		if is_instance_valid(_crystal_pivot):
			_crystal_pivot.position.y = CRYSTAL_BASE_Y + sin(_anim_time * 2.8) * 0.20
			_crystal_pivot.rotation.y += delta * 1.45
		if is_instance_valid(_halo_ring):
			_halo_ring.rotation.y -= delta * 2.4
			_halo_ring.rotation.z = deg_to_rad(18.0) + sin(_anim_time * 2.1) * 0.28

		if not is_instance_valid(_player):
			return
		var torso_rb := LevelTerrainToysHelper.resolve_player_body(_player, "torso", "Torso")
		if not is_instance_valid(torso_rb):
			return

		var torso_pos := torso_rb.global_position
		var pickup_center := global_position + Vector3(0.0, 1.25, 0.0)
		if torso_pos.distance_to(pickup_center) <= PICKUP_RANGE or torso_pos.distance_to(global_position) <= PICKUP_RANGE:
			if _player.has_method("apply_size_elixir"):
				_player.call("apply_size_elixir", _target_scale, _duration)
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_pickup"):
				am.play_pickup("wank_it" if _is_size_down else "ed_pill")
			_active = false
			_respawn_timer = RESPAWN_SECONDS
			_set_active_visuals(false)


class LevelTerrainToysHelper extends RefCounted:
	static func resolve_player_body(player: Node3D, prop_name: String, node_name: String) -> RigidBody3D:
		if not is_instance_valid(player):
			return null
		var prop_val: Variant = player.get(prop_name)
		if prop_val is RigidBody3D and is_instance_valid(prop_val):
			return prop_val as RigidBody3D
		var child := player.get_node_or_null(node_name)
		if child is RigidBody3D and is_instance_valid(child):
			return child as RigidBody3D
		return null

	static func resolve_wheelbarrow_body(wb: Node) -> RigidBody3D:
		if not is_instance_valid(wb):
			return null
		if wb is RigidBody3D:
			return wb as RigidBody3D
		var body_prop: Variant = wb.get("body")
		if body_prop is RigidBody3D and is_instance_valid(body_prop):
			return body_prop as RigidBody3D
		var child := wb.get_node_or_null("WheelbarrowBody")
		if child is RigidBody3D and is_instance_valid(child):
			return child as RigidBody3D
		return null


## 1. Breakable Cracked Shortcut Wall
static func spawn_breakable_wall(
	parent: Node3D,
	pos: Vector3,
	width: float,
	height: float,
	wall_color: Color,
	crack_color: Color,
	player: Node3D = null
) -> Node3D:
	var wall := BreakableWallNode.new()
	wall.name = "BreakableShortcutWall"
	wall.position = pos
	wall.setup(width, height, wall_color, crack_color, player)
	if is_instance_valid(parent):
		parent.add_child(wall)
	return wall


## 2a. ED Pill (Size-Up Pickup — 3D Pill Capsule)
static func spawn_size_elixir(
	parent: Node3D,
	pos: Vector3,
	target_scale: float = 1.65,
	duration: float = 16.0,
	player: Node3D = null
) -> Node3D:
	var elixir := SizeElixirNode.new()
	elixir.name = "EDPillPickup"
	elixir.position = pos
	elixir.setup(target_scale, duration, player, false)
	if is_instance_valid(parent):
		parent.add_child(elixir)
	return elixir


## 2b. Wank It (Size-Down Pickup — 3D Open Human Hand)
static func spawn_size_down_elixir(
	parent: Node3D,
	pos: Vector3,
	target_scale: float = 0.48,
	duration: float = 14.0,
	player: Node3D = null
) -> Node3D:
	var pickup := SizeElixirNode.new()
	pickup.name = "WankItPickup"
	pickup.position = pos
	pickup.setup(target_scale, duration, player, true)
	if is_instance_valid(parent):
		parent.add_child(pickup)
	return pickup


## 3. Elevated Shortcut Catwalk
static func spawn_shortcut_catwalk(
	parent: Node3D,
	points: Array[Vector3],
	width: float,
	deck_color: Color,
	rail_color: Color
) -> Dictionary:
	var catwalk_root := Node3D.new()
	catwalk_root.name = "ElevatedShortcutCatwalk"
	if is_instance_valid(parent):
		parent.add_child(catwalk_root)

	var safe_boxes: Array[AABB] = []
	if points.size() < 2:
		return {"node": catwalk_root, "safe_boxes": safe_boxes}

	var deck_w := maxf(1.2, width)
	var deck_thick := 0.36
	var stilt_height := 14.0
	var post_height := 1.02

	var deck_mat := _make_mat(deck_color, 0.72, 0.14)
	var stilt_mat := _make_mat(deck_color.darkened(0.24), 0.80, 0.10)
	var rail_mat := _make_mat(rail_color, 0.42, 0.35, rail_color, 0.35)
	var beacon_mat := _make_mat(rail_color.lightened(0.22), 0.22, 0.15, rail_color, 2.2)

	var stilt_mesh := HighPolyMeshKit.make_fluted_column(0.24, stilt_height, 10, 24)
	var post_mesh := HighPolyMeshKit.make_fluted_column(0.085, post_height, 8, 16)
	var beacon_cap_mesh := HighPolyMeshKit.make_ornate_dome(0.14, 0.18, 8, 16)

	for i in range(points.size() - 1):
		var p0 := points[i]
		var p1 := points[i + 1]
		var seg_vec := p1 - p0
		var seg_len := seg_vec.length()
		if seg_len < 0.05:
			continue

		var forward := seg_vec / seg_len
		var right := forward.cross(Vector3.UP)
		if right.length_squared() < 0.001:
			right = Vector3.RIGHT
		else:
			right = right.normalized()
		var up := right.cross(forward).normalized()
		var seg_basis := Basis(right, up, -forward).orthonormalized()
		var mid := (p0 + p1) * 0.5
		var span_len := seg_len + 0.36

		# Solid beveled deck slab (top sits flush at the point spline).
		var slab_body := StaticBody3D.new()
		slab_body.name = "CatwalkDeck_%d" % i
		slab_body.collision_layer = 1
		slab_body.collision_mask = 0
		slab_body.transform = Transform3D(seg_basis, mid)
		catwalk_root.add_child(slab_body)

		var slab_col := CollisionShape3D.new()
		var slab_shape := BoxShape3D.new()
		slab_shape.size = Vector3(deck_w, deck_thick, span_len)
		slab_col.shape = slab_shape
		slab_col.position = Vector3(0.0, -deck_thick * 0.5, 0.0)
		slab_body.add_child(slab_col)

		var slab_vis := MeshInstance3D.new()
		slab_vis.mesh = HighPolyMeshKit.make_beveled_box(
			Vector3(deck_w, deck_thick, span_len),
			minf(0.07, deck_thick * 0.25)
		)
		slab_vis.material_override = deck_mat
		slab_vis.position = Vector3(0.0, -deck_thick * 0.5, 0.0)
		slab_body.add_child(slab_vis)

		# Subtle outer-edge rail bar + low curb trim.
		var outer_x := deck_w * 0.46
		var rail_bar := MeshInstance3D.new()
		rail_bar.mesh = HighPolyMeshKit.make_beveled_box(Vector3(0.09, 0.10, span_len), 0.025)
		rail_bar.material_override = rail_mat
		rail_bar.position = Vector3(outer_x, post_height * 0.82, 0.0)
		slab_body.add_child(rail_bar)

		var curb_trim := MeshInstance3D.new()
		curb_trim.mesh = HighPolyMeshKit.make_beveled_box(Vector3(0.12, 0.14, span_len), 0.03)
		curb_trim.material_override = stilt_mat
		curb_trim.position = Vector3(-outer_x, 0.05, 0.0)
		slab_body.add_child(curb_trim)

		# Fluted support stilts grounded downward at each waypoint (plus final point).
		var stilt_indices: Array[int] = [i]
		if i == points.size() - 2:
			stilt_indices.append(i + 1)
		for pt_idx in stilt_indices:
			var wp := points[pt_idx]
			for side_sign in [-1.0, 1.0]:
				var stilt := MeshInstance3D.new()
				stilt.mesh = stilt_mesh
				stilt.material_override = stilt_mat
				stilt.position = wp + right * (side_sign * deck_w * 0.36) + Vector3(0.0, -deck_thick - stilt_height * 0.5, 0.0)
				catwalk_root.add_child(stilt)

			# Subtle glowing guide post along the outer edge.
			var post_base := wp + right * outer_x
			var post := MeshInstance3D.new()
			post.mesh = post_mesh
			post.material_override = rail_mat
			post.position = post_base + Vector3(0.0, post_height * 0.5, 0.0)
			catwalk_root.add_child(post)

			var cap := MeshInstance3D.new()
			cap.mesh = beacon_cap_mesh
			cap.material_override = beacon_mat
			cap.position = post_base + Vector3(0.0, post_height, 0.0)
			catwalk_root.add_child(cap)

		# Register generous safe-zone AABB for sisyphus_level_base._is_point_on_custom_safe_zone.
		var pad_xz := deck_w * 0.5 + 1.35
		var min_pt := Vector3(
			minf(p0.x, p1.x) - pad_xz,
			minf(p0.y, p1.y) - 3.0,
			minf(p0.z, p1.z) - pad_xz
		)
		var max_pt := Vector3(
			maxf(p0.x, p1.x) + pad_xz,
			maxf(p0.y, p1.y) + 4.5,
			maxf(p0.z, p1.z) + pad_xz
		)
		safe_boxes.append(AABB(min_pt, max_pt - min_pt))

	return {
		"node": catwalk_root,
		"safe_boxes": safe_boxes,
	}


## Spawns a directional glowing Launch Pad at a chasm takeoff lip that catapults
## the player on an exact ballistic arc cleanly onto the opposite landing lip!
static func spawn_chasm_launcher(
	parent: Node3D,
	takeoff_pos: Vector3,
	landing_pos: Vector3,
	accent_color: Color,
	player: Node3D = null
) -> Node3D:
	if not is_instance_valid(parent):
		return null
	var pad := ChasmLauncherNode.new()
	pad.name = "ChasmLaunchPad"
	pad.position = takeoff_pos
	parent.add_child(pad)
	pad.setup(landing_pos, accent_color, player)
	return pad


class ChasmLauncherNode extends Node3D:
	const TRIGGER_RADIUS := 3.1
	const COOLDOWN_SECONDS := 1.05

	var _player: Node3D = null
	var _landing_pos: Vector3 = Vector3.ZERO
	var _accent_color: Color = Color(0.25, 0.95, 1.0)
	var _cooldown: float = 0.0
	var _anim_time: float = 0.0
	var _ring_mesh: MeshInstance3D = null
	var _plate_mesh: MeshInstance3D = null
	var _label: Label3D = null

	func setup(landing_pos: Vector3, accent_color: Color, player: Node3D) -> void:
		_landing_pos = landing_pos
		_accent_color = accent_color
		_player = player
		_build_visuals()

	func set_player(p: Node3D) -> void:
		_player = p

	func reset_toy() -> void:
		_cooldown = 0.0

	func _build_visuals() -> void:
		var base_mat := StandardMaterial3D.new()
		base_mat.albedo_color = Color(0.22, 0.24, 0.28)
		base_mat.metallic = 0.65
		base_mat.roughness = 0.32

		var glow_col := _accent_color.lerp(Color(0.25, 0.95, 1.0), 0.45)
		var glow_mat := StandardMaterial3D.new()
		glow_mat.albedo_color = glow_col
		glow_mat.roughness = 0.18
		glow_mat.metallic = 0.25
		glow_mat.emission_enabled = true
		glow_mat.emission = glow_col
		glow_mat.emission_energy_multiplier = 2.8

		# Wide beveled launch base plate (hard to miss!)
		var base := MeshInstance3D.new()
		base.mesh = HighPolyMeshKit.make_beveled_box(Vector3(4.6, 0.22, 2.8), 0.06)
		base.material_override = base_mat
		base.position = Vector3(0.0, 0.11, 0.0)
		add_child(base)

		# Glowing springboard surface
		_plate_mesh = MeshInstance3D.new()
		_plate_mesh.mesh = HighPolyMeshKit.make_beveled_box(Vector3(4.1, 0.12, 2.3), 0.04)
		_plate_mesh.material_override = glow_mat
		_plate_mesh.position = Vector3(0.0, 0.24, 0.0)
		add_child(_plate_mesh)

		# Rising energy ring showing upward+forward launch
		_ring_mesh = MeshInstance3D.new()
		_ring_mesh.mesh = HighPolyMeshKit.make_torus(1.55, 0.095, 24, 10)
		_ring_mesh.material_override = glow_mat
		_ring_mesh.position = Vector3(0.0, 0.55, 0.0)
		add_child(_ring_mesh)

		# Clear readable floating sign right above the pad
		_label = Label3D.new()
		_label.text = "CHASM LAUNCH PAD\nSTEP ON TO LAUNCH ACROSS!"
		_label.font_size = 44
		_label.pixel_size = 0.010
		_label.outline_size = 10
		_label.modulate = Color(1.0, 0.96, 0.78)
		_label.outline_modulate = Color(0.08, 0.08, 0.12)
		_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_label.position = Vector3(0.0, 2.55, 0.0)
		add_child(_label)

	func _physics_process(delta: float) -> void:
		_anim_time += delta
		if _cooldown > 0.0:
			_cooldown = maxf(0.0, _cooldown - delta)

		if is_instance_valid(_ring_mesh):
			var cycle := fmod(_anim_time * 1.4, 1.0)
			_ring_mesh.position.y = 0.35 + cycle * 1.45
			var s := lerpf(1.05, 0.55, cycle)
			_ring_mesh.scale = Vector3(s, 1.0, s)

		if _cooldown > 0.0 or not is_instance_valid(_player):
			return

		var torso_var: Variant = _player.get("torso")
		if not (torso_var is RigidBody3D) or not is_instance_valid(torso_var):
			return
		var torso := torso_var as RigidBody3D
		var p_pos := torso.global_position
		var delta_xz := Vector2(p_pos.x - global_position.x, p_pos.z - global_position.z)
		if delta_xz.length() <= TRIGGER_RADIUS and absf(p_pos.y - global_position.y) <= 2.6:
			_launch_player(torso)

	func _launch_player(torso: RigidBody3D) -> void:
		_cooldown = COOLDOWN_SECONDS
		# Exact ballistic arc accounting for REAL project gravity (18.0 m/s^2) + torso linear_damp (0.9)!
		var start_p := torso.global_position
		var target_p := _landing_pos + Vector3(0.0, 2.4, -3.5)
		var base_g := float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
		var g := base_g * clampf(torso.gravity_scale, 0.5, 2.0)
		var dist := start_p.distance_to(target_p)
		var flight_t := clampf(dist / 13.0, 0.78, 1.25)

		# Exponential drag compensation for Jolt linear_damp: x(t) = v0 * (1 - exp(-k*t)) / k
		var k := maxf(0.05, torso.linear_damp)
		var drag_horiz := (k * flight_t) / maxf(0.15, 1.0 - exp(-k * flight_t))
		var drag_vert := 1.0 + k * flight_t * 0.32

		var vx := ((target_p.x - start_p.x) / flight_t) * drag_horiz
		var vz := ((target_p.z - start_p.z) / flight_t) * drag_horiz
		var vy := ((target_p.y - start_p.y + 0.5 * g * flight_t * flight_t) / flight_t) * drag_vert
		vy = clampf(vy, 15.5, 28.0)
		var launch_vel := Vector3(vx, vy, vz)
		if not launch_vel.is_finite():
			return

		# Apply identical launch velocity to torso AND all 3rd-leg rigid bodies so nothing anchors you back!
		torso.linear_velocity = launch_vel
		for part_name in ["giant_thigh", "broken_shin", "giant_foot"]:
			var part_var: Variant = _player.get(part_name)
			if part_var is RigidBody3D and is_instance_valid(part_var):
				var rb := part_var as RigidBody3D
				rb.linear_velocity = launch_vel

		if _player.has_method("trigger_trick_callout"):
			_player.call("trigger_trick_callout", "CHASM VAULT LAUNCH!", 1.5)
		if _player.has_method("trigger_impact_crunch"):
			_player.call("trigger_impact_crunch", global_position, 0.75)
