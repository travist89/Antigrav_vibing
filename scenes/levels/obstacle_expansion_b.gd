extends RefCounted

## Obstacle Expansion B (Obstacles #5-#7) for Broken Leg Sisyphus (Godot 4.6.1, Forward+, Jolt Physics).
## Follows the PlatformNodeBase contract from moving_platform_kit.gd:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool
##
## Supports BOTH Young (CharacterBody3D / single RigidBody3D torso) AND Adult/Old
## multi-body 4-part player rigs cleanly with zero Jolt physics explosions.
##
## Exposed Static API:
##   5. spawn_catapult_pad(parent, origin, target_pos, arc_height = 14.0, theme = "olympus", cfg = {}) -> Node3D
##   6. spawn_turntable_disc(parent, origin, radius = 6.2, angular_speed_rad = 1.15, theme = "great_wall", cfg = {}) -> Node3D
##   7. spawn_zipline_rail(parent, start_pos, end_pos, speed = 16.0, theme = "snowy", cfg = {}) -> Node3D

const PlatformKit = preload("res://scenes/levels/moving_platform_kit.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# Shared Base Class & Universal Player Body Helpers
# ==============================================================================

class ExpansionObstacleBase extends PlatformKit.PlatformNodeBase:
	static func _basis_from_forward_z(forward_z: Vector3) -> Basis:
		var z_axis := forward_z
		if not z_axis.is_finite() or z_axis.length_squared() < 1e-6:
			z_axis = Vector3.BACK
		else:
			z_axis = z_axis.normalized()
		var up_ref := Vector3.UP
		if absf(z_axis.dot(up_ref)) > 0.96:
			up_ref = Vector3.FORWARD
		var x_axis := up_ref.cross(z_axis).normalized()
		var y_axis := z_axis.cross(x_axis).normalized()
		return Basis(x_axis, y_axis, z_axis)

	static func _make_dynamic_mat(
		col: Color,
		rough: float = 0.38,
		metal: float = 0.18,
		emit_col: Color = Color(0, 0, 0),
		emit_energy: float = 0.0,
		alpha: float = 1.0
	) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(col.r, col.g, col.b, alpha)
		m.roughness = rough
		m.metallic = metal
		if emit_energy > 0.001:
			m.emission_enabled = true
			m.emission = emit_col
			m.emission_energy_multiplier = emit_energy
		if alpha < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m

	static func _get_primary_body(player: Node3D) -> Node3D:
		if not is_instance_valid(player):
			return null
		var torso := _get_torso(player)
		if torso != null:
			return torso
		var raw_t: Variant = player.get("torso")
		if raw_t is Node3D and is_instance_valid(raw_t):
			return raw_t as Node3D
		if player is CharacterBody3D or player is RigidBody3D:
			return player
		if player.has_method("get_all_bodies"):
			var raw_list: Variant = player.call("get_all_bodies")
			if raw_list is Array:
				for item in raw_list:
					if item is Node3D and is_instance_valid(item):
						var n := item as Node3D
						if n.visible:
							return n
		return null

	static func _get_all_player_bodies(player: Node3D) -> Array[Node3D]:
		var out: Array[Node3D] = []
		if not is_instance_valid(player):
			return out
		if player.has_method("get_all_bodies"):
			var raw_list: Variant = player.call("get_all_bodies")
			if raw_list is Array:
				for item in raw_list:
					if item is RigidBody3D and is_instance_valid(item):
						var rb := item as RigidBody3D
						if rb.visible and not rb.freeze and not out.has(rb):
							out.append(rb)
					elif item is CharacterBody3D and is_instance_valid(item):
						var cb := item as CharacterBody3D
						if cb.visible and not out.has(cb):
							out.append(cb)
		if out.is_empty():
			for rb in _get_active_bodies(player):
				out.append(rb)
		if out.is_empty():
			var primary := _get_primary_body(player)
			if primary != null:
				out.append(primary)
		return out

	static func _get_body_linear_velocity(body: Node3D) -> Vector3:
		if not is_instance_valid(body):
			return Vector3.ZERO
		if body is RigidBody3D:
			return (body as RigidBody3D).linear_velocity
		if body is CharacterBody3D:
			return (body as CharacterBody3D).velocity
		return Vector3.ZERO

	static func _set_body_transform_safe(body: Node3D, next_xf: Transform3D) -> void:
		if not is_instance_valid(body) or not next_xf.origin.is_finite():
			return
		if body is RigidBody3D:
			var rb := body as RigidBody3D
			rb.sleeping = false
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, next_xf)
			rb.global_transform = next_xf
		else:
			body.global_transform = next_xf

	static func _set_all_player_velocities(
		player: Node3D,
		vel: Vector3,
		angular_damp_scale: float = 0.25,
		lift_y: float = 0.0
	) -> void:
		if not vel.is_finite():
			return
		for body in _get_all_player_bodies(player):
			if lift_y > 0.0001:
				var xf := body.global_transform
				xf.origin.y += lift_y
				_set_body_transform_safe(body, xf)
			if body is RigidBody3D:
				var rb := body as RigidBody3D
				rb.sleeping = false
				rb.linear_velocity = vel
				rb.angular_velocity *= angular_damp_scale
			elif body is CharacterBody3D:
				(body as CharacterBody3D).velocity = vel

	static func _get_effective_gravity(primary: Node3D) -> float:
		var base_g: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
		if base_g < 1.0 or not is_finite(base_g):
			base_g = 18.0
		if is_instance_valid(primary) and primary is RigidBody3D:
			var gs: float = (primary as RigidBody3D).gravity_scale
			if is_finite(gs) and gs > 0.05:
				return base_g * gs
		return base_g

	func _play_audio_if_present(method_name: String) -> void:
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method(method_name):
			am.call(method_name)

	static func _add_floating_label(
		parent: Node3D,
		text: String,
		pos: Vector3,
		col: Color,
		pixel_size: float = 0.012
	) -> Label3D:
		var lbl := Label3D.new()
		lbl.text = text
		lbl.position = pos
		lbl.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		lbl.font_size = 38
		lbl.outline_size = 10
		lbl.modulate = col
		lbl.outline_modulate = Color(0.05, 0.05, 0.08, 0.92)
		lbl.pixel_size = pixel_size
		lbl.no_depth_test = false
		parent.add_child(lbl)
		return lbl


# ==============================================================================
# 5. CATAPULT / TREBUCHET LAUNCHER
# ==============================================================================

class CatapultPadObstacle extends ExpansionObstacleBase:
	const STATE_IDLE: int = 0
	const STATE_WINDUP: int = 1
	const STATE_WHIP: int = 2
	const STATE_COOLDOWN: int = 3

	const WINDUP_DURATION: float = 0.35
	const WHIP_DURATION: float = 0.16
	const WHIP_ANGLE_DEG: float = 68.0
	const WINDUP_DEPRESS_DEG: float = -10.5
	const FOUNDATION_DEPTH: float = 2.5

	var _origin: Vector3 = Vector3.ZERO
	var _target_pos: Vector3 = Vector3(0.0, 0.0, 24.0)
	var _arc_height: float = 14.0
	var _theme: String = "olympus"
	var _cup_radius: float = 1.65
	var _cooldown_duration: float = 1.4
	var _callout: String = "CATAPULT LAUNCH!"

	var _state: int = STATE_IDLE
	var _state_timer: float = 0.0
	var _anim_time: float = 0.0
	var _arm_angle_deg: float = 0.0

	var _root_frame: Node3D = null
	var _arm_pivot: Node3D = null
	var _floating_ring: MeshInstance3D = null
	var _ring_mat: StandardMaterial3D = null
	var _cup_pad_mat: StandardMaterial3D = null
	var _prompt_label: Label3D = null
	var _arc_orbs: Array[MeshInstance3D] = []
	var _arc_orb_mats: Array[StandardMaterial3D] = []
	var _base_ring_color: Color = Color(1.0, 0.85, 0.30)

	func setup(
		origin: Vector3,
		target_pos: Vector3,
		arc_height: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin if origin.is_finite() else Vector3.ZERO
		_target_pos = target_pos if target_pos.is_finite() else (_origin + Vector3(0.0, 0.0, 20.0))
		_arc_height = maxf(2.5, arc_height)
		_theme = ThemeFactory._norm_theme(theme)
		_cup_radius = clampf(float(cfg.get("cup_radius", 1.65)), 1.0, 3.2)
		_cooldown_duration = maxf(0.5, float(cfg.get("cooldown", 1.4)))
		_callout = str(cfg.get("callout", "CATAPULT LAUNCH!"))

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_base_ring_color = pal["glow"]

		var dir_xz := Vector3(_target_pos.x - _origin.x, 0.0, _target_pos.z - _origin.z)
		if dir_xz.length_squared() < 0.001:
			dir_xz = Vector3.BACK
		var frame_basis := _basis_from_forward_z(dir_xz)

		_root_frame = Node3D.new()
		_root_frame.name = "CatapultFrame"
		_root_frame.transform = Transform3D(frame_basis, _origin)
		add_child(_root_frame)

		_build_frame_and_colliders(pal)
		_build_throwing_arm(pal)
		_build_arc_preview_orbs(pal)
		reset_platform()

	func _build_frame_and_colliders(pal: Dictionary) -> void:
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var top_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]) * 0.9, float(pal["metal"]))
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.30, 0.65)
		var under_mat := ThemeFactory._mat(pal["under"], 0.78, 0.10)

		# Solid StaticBody3D foundation + deck pad
		var sb := StaticBody3D.new()
		sb.name = "CatapultBaseBody"
		sb.collision_layer = 1
		sb.collision_mask = 0
		_root_frame.add_child(sb)

		# Rideable cup/platform deck collider (top surface at y = 0.0, thick 0.85m Jolt-safe)
		var deck_col := CollisionShape3D.new()
		var deck_box := BoxShape3D.new()
		deck_box.size = Vector3(_cup_radius * 2.5, 0.85, _cup_radius * 2.9)
		deck_col.shape = deck_box
		deck_col.position = Vector3(0.0, -0.425, 0.65)
		sb.add_child(deck_col)

		# Deep -2.5m grounded foundation pedestal so catapult never floats on slopes
		var found_mesh := MeshKit.make_beveled_box(Vector3(4.2, FOUNDATION_DEPTH, 5.2), 0.14)
		ThemeFactory._add_mesh(
			_root_frame,
			found_mesh,
			under_mat,
			Vector3(0.0, -FOUNDATION_DEPTH * 0.5, 0.65)
		)

		# Decorative top plinth slab
		var plinth_mesh := MeshKit.make_beveled_box(Vector3(4.45, 0.28, 5.45), 0.08)
		ThemeFactory._add_mesh(_root_frame, plinth_mesh, top_mat, Vector3(0.0, -0.06, 0.65))

		# Side timber/marble/steel rails
		var rail_mesh := MeshKit.make_beveled_box(Vector3(0.36, 0.42, 5.0), 0.06)
		ThemeFactory._add_mesh(_root_frame, rail_mesh, body_mat, Vector3(-1.82, 0.24, 0.65))
		ThemeFactory._add_mesh(_root_frame, rail_mesh, body_mat, Vector3(1.82, 0.24, 0.65))

		# Front A-frame uprights & crossbeam stopper around pivot (z = +2.15)
		var strut_mesh := MeshKit.make_beveled_box(Vector3(0.34, 2.35, 0.36), 0.05)
		for side: float in [-1.0, 1.0]:
			var sx: float = side * 1.68
			# Front angled leg
			ThemeFactory._add_mesh(
				_root_frame,
				strut_mesh,
				body_mat,
				Vector3(sx, 1.15, 2.55),
				Vector3(-18.0, 0.0, 0.0)
			)
			# Rear angled leg
			ThemeFactory._add_mesh(
				_root_frame,
				strut_mesh,
				body_mat,
				Vector3(sx, 1.15, 1.65),
				Vector3(18.0, 0.0, 0.0)
			)
			# Metallic axle bearing cap
			ThemeFactory._add_mesh(
				_root_frame,
				ThemeFactory._cyl(0.28, 0.28, 0.42, 16),
				trim_mat,
				Vector3(sx, 1.05, 2.10),
				Vector3(0.0, 0.0, 90.0)
			)

		# Heavy top crossbeam stopper (padded with metallic trim)
		var cross_mesh := MeshKit.make_beveled_box(Vector3(3.95, 0.38, 0.42), 0.07)
		ThemeFactory._add_mesh(_root_frame, cross_mesh, body_mat, Vector3(0.0, 2.22, 2.10))
		var pad_mesh := MeshKit.make_beveled_box(Vector3(1.3, 0.26, 0.48), 0.05)
		ThemeFactory._add_mesh(_root_frame, pad_mesh, trim_mat, Vector3(0.0, 2.15, 2.02))

		# Torsion axle shaft
		ThemeFactory._add_mesh(
			_root_frame,
			ThemeFactory._cyl(0.16, 0.16, 3.65, 14),
			trim_mat,
			Vector3(0.0, 1.05, 2.10),
			Vector3(0.0, 0.0, 90.0)
		)

		# Floating "STEP TO LAUNCH!" glowing halo ring + label above cup
		_ring_mat = _make_dynamic_mat(
			_base_ring_color,
			0.22,
			0.35,
			_base_ring_color,
			1.8,
			0.88
		)
		_floating_ring = ThemeFactory._add_mesh(
			_root_frame,
			MeshKit.make_torus(_cup_radius * 0.92, 0.085, 28, 12),
			_ring_mat,
			Vector3(0.0, 1.85, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		_prompt_label = _add_floating_label(
			_root_frame,
			"STEP TO LAUNCH!",
			Vector3(0.0, 2.55, 0.0),
			Color(1.0, 0.93, 0.55)
		)

	func _build_throwing_arm(pal: Dictionary) -> void:
		var arm_mat := ThemeFactory._mat(pal["body"].lightened(0.08), float(pal["rough"]), float(pal["metal"]))
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.65)
		_cup_pad_mat = _make_dynamic_mat(
			pal["accent"],
			0.25,
			0.30,
			pal["glow"],
			1.1
		)

		# Pivot positioned forward at (0, 1.05, 2.10) so the throwing cup rests right at origin (0, 0.24, 0)
		_arm_pivot = Node3D.new()
		_arm_pivot.name = "ThrowingArmPivot"
		_arm_pivot.position = Vector3(0.0, 1.05, 2.10)
		_root_frame.add_child(_arm_pivot)

		# Main tapered throwing beam stretching back from pivot (z=0) to cup (z=-2.10)
		var beam_mesh := MeshKit.make_beveled_box(Vector3(0.42, 0.30, 3.15), 0.05)
		ThemeFactory._add_mesh(
			_arm_pivot,
			beam_mesh,
			arm_mat,
			Vector3(0.0, -0.45, -1.15),
			Vector3(-19.5, 0.0, 0.0)
		)

		# Counterweight block protruding slightly forward of pivot (+Z)
		var cw_mesh := MeshKit.make_beveled_box(Vector3(1.15, 0.72, 0.75), 0.09)
		ThemeFactory._add_mesh(_arm_pivot, cw_mesh, trim_mat, Vector3(0.0, -0.10, 0.68))

		# Sculpted throwing cup + glowing launch target pad at local (0, -0.82, -2.10)
		var cup_pos := Vector3(0.0, -0.82, -2.10)
		ThemeFactory._add_mesh(
			_arm_pivot,
			ThemeFactory._cyl(_cup_radius, _cup_radius * 0.84, 0.28, 24),
			arm_mat,
			cup_pos
		)
		ThemeFactory._add_mesh(
			_arm_pivot,
			MeshKit.make_torus(_cup_radius * 0.96, 0.11, 28, 12),
			trim_mat,
			cup_pos + Vector3(0.0, 0.12, 0.0)
		)
		ThemeFactory._add_mesh(
			_arm_pivot,
			ThemeFactory._cyl(_cup_radius * 0.82, _cup_radius * 0.82, 0.12, 24),
			_cup_pad_mat,
			cup_pos + Vector3(0.0, 0.12, 0.0)
		)

	func _compute_ballistic_velocity(gravity: float) -> Vector3:
		var launch_start := _origin + Vector3(0.0, 0.85, 0.0)
		var land_goal := _target_pos + Vector3(0.0, 0.75, 0.0)
		var g := maxf(1.0, gravity)
		var apex_y := maxf(launch_start.y, land_goal.y) + _arc_height
		var dy_up := maxf(0.5, apex_y - launch_start.y)
		var vy := sqrt(2.0 * g * dy_up)
		var t_up := vy / g
		var dy_down := maxf(0.1, apex_y - land_goal.y)
		var t_down := sqrt(2.0 * dy_down / g)
		var total_t := maxf(0.25, t_up + t_down)
		var vx := (land_goal.x - launch_start.x) / total_t
		var vz := (land_goal.z - launch_start.z) / total_t
		return Vector3(vx, vy, vz)

	func _build_arc_preview_orbs(pal: Dictionary) -> void:
		_arc_orbs.clear()
		_arc_orb_mats.clear()

		var g := float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
		if g < 1.0 or not is_finite(g):
			g = 18.0
		var launch_start := _origin + Vector3(0.0, 0.85, 0.0)
		var land_goal := _target_pos + Vector3(0.0, 0.75, 0.0)
		var vel := _compute_ballistic_velocity(g)
		var apex_y := maxf(launch_start.y, land_goal.y) + _arc_height
		var total_t := maxf(0.25, (vel.y / g) + sqrt(2.0 * maxf(0.1, apex_y - land_goal.y) / g))

		var fracs: Array[float] = [0.16, 0.33, 0.50, 0.67, 0.84]
		var orb_mesh := ThemeFactory._sphere(0.32, 14, 10)
		for i in range(fracs.size()):
			var t := total_t * fracs[i]
			var world_p := launch_start + Vector3(
				vel.x * t,
				vel.y * t - 0.5 * g * t * t,
				vel.z * t
			)
			var orb_mat := _make_dynamic_mat(
				pal["glow"],
				0.15,
				0.1,
				pal["glow"],
				1.6,
				0.58
			)
			var orb := ThemeFactory._add_mesh(
				self,
				orb_mesh,
				orb_mat,
				world_p,
				Vector3.ZERO,
				Vector3.ONE,
				false
			)
			orb.name = "ArcPreviewOrb_%d" % i
			_arc_orbs.append(orb)
			_arc_orb_mats.append(orb_mat)

	func reset_platform() -> void:
		_state = STATE_IDLE
		_state_timer = 0.0
		_arm_angle_deg = 0.0
		if is_instance_valid(_arm_pivot):
			_arm_pivot.rotation_degrees.x = 0.0
		if is_instance_valid(_ring_mat):
			_ring_mat.albedo_color = Color(_base_ring_color.r, _base_ring_color.g, _base_ring_color.b, 0.88)
			_ring_mat.emission = _base_ring_color
			_ring_mat.emission_energy_multiplier = 1.8
		if is_instance_valid(_prompt_label):
			_prompt_label.visible = true

	func is_point_safe(world_pos: Vector3) -> bool:
		return _is_point_on_deck_envelope(
			world_pos,
			_origin,
			Vector3(_cup_radius + 0.9, 0.6, _cup_radius + 0.9)
		)

	func _is_player_on_cup() -> bool:
		if not _is_climbing(_player):
			return false
		var primary := _get_primary_body(_player)
		if primary == null:
			return false
		var p := primary.global_position
		if not p.is_finite():
			return false
		var dist_xz := Vector2(p.x - _origin.x, p.z - _origin.z).length()
		var dy := p.y - _origin.y
		return dist_xz <= _cup_radius + 0.45 and dy >= -0.35 and dy <= 2.25

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_anim_time += delta

		# Gentle animated pulse on the 5 dotted arc-preview orbs
		for i in range(_arc_orbs.size()):
			var orb := _arc_orbs[i]
			if is_instance_valid(orb):
				var wave := 0.5 + 0.5 * sin(_anim_time * 3.8 - float(i) * 0.85)
				var s := 0.82 + 0.34 * wave
				orb.scale = Vector3(s, s, s)
				if i < _arc_orb_mats.size() and is_instance_valid(_arc_orb_mats[i]):
					_arc_orb_mats[i].emission_energy_multiplier = 1.1 + 1.4 * wave

		# Floating ring bob
		if is_instance_valid(_floating_ring):
			_floating_ring.position.y = 1.85 + sin(_anim_time * 2.8) * 0.14
			_floating_ring.rotation.y += delta * 0.85

		match _state:
			STATE_IDLE:
				_arm_angle_deg = move_toward(_arm_angle_deg, 0.0, 90.0 * delta)
				if is_instance_valid(_arm_pivot):
					_arm_pivot.rotation_degrees.x = _arm_angle_deg
				if is_instance_valid(_ring_mat):
					var idle_pulse := 1.5 + 0.5 * sin(_anim_time * 4.0)
					_ring_mat.emission = _base_ring_color
					_ring_mat.emission_energy_multiplier = idle_pulse
				if is_instance_valid(_prompt_label):
					_prompt_label.visible = true
				if _is_player_on_cup():
					_state = STATE_WINDUP
					_state_timer = WINDUP_DURATION

			STATE_WINDUP:
				_state_timer = maxf(0.0, _state_timer - delta)
				var progress := 1.0 - (_state_timer / WINDUP_DURATION)
				# Depress arm slightly + pulse ring bright gold
				_arm_angle_deg = lerpf(0.0, WINDUP_DEPRESS_DEG, sin(progress * PI * 0.5))
				if is_instance_valid(_arm_pivot):
					_arm_pivot.rotation_degrees.x = _arm_angle_deg
				if is_instance_valid(_ring_mat):
					var gold := Color(1.0, 0.86, 0.16)
					_ring_mat.albedo_color = Color(gold.r, gold.g, gold.b, 0.96)
					_ring_mat.emission = gold
					_ring_mat.emission_energy_multiplier = 2.6 + 2.8 * (0.5 + 0.5 * sin(_anim_time * 26.0))
				if is_instance_valid(_cup_pad_mat):
					_cup_pad_mat.emission_energy_multiplier = 2.5 + 2.0 * progress
				if _state_timer <= 0.0:
					_fire_launch()

			STATE_WHIP:
				_state_timer = maxf(0.0, _state_timer - delta)
				var p := 1.0 - (_state_timer / WHIP_DURATION)
				# Snappy ease-out whip to +68 deg
				var eased := 1.0 - pow(1.0 - clampf(p, 0.0, 1.0), 3.0)
				_arm_angle_deg = lerpf(WINDUP_DEPRESS_DEG, WHIP_ANGLE_DEG, eased)
				if is_instance_valid(_arm_pivot):
					_arm_pivot.rotation_degrees.x = _arm_angle_deg
				if _state_timer <= 0.0:
					_state = STATE_COOLDOWN
					_state_timer = _cooldown_duration

			STATE_COOLDOWN:
				_state_timer = maxf(0.0, _state_timer - delta)
				var p := 1.0 - (_state_timer / _cooldown_duration)
				# Hold briefly at apex then smoothly lower back to 0 deg
				var return_p := clampf((p - 0.18) / 0.82, 0.0, 1.0)
				_arm_angle_deg = lerpf(WHIP_ANGLE_DEG, 0.0, return_p * return_p * (3.0 - 2.0 * return_p))
				if is_instance_valid(_arm_pivot):
					_arm_pivot.rotation_degrees.x = _arm_angle_deg
				if is_instance_valid(_ring_mat):
					_ring_mat.emission = _base_ring_color
					_ring_mat.emission_energy_multiplier = lerpf(0.4, 1.6, p)
				if is_instance_valid(_cup_pad_mat):
					_cup_pad_mat.emission_energy_multiplier = 1.1
				if _state_timer <= 0.0:
					_state = STATE_IDLE

	func _fire_launch() -> void:
		_state = STATE_WHIP
		_state_timer = WHIP_DURATION
		if is_instance_valid(_prompt_label):
			_prompt_label.visible = false

		if _is_climbing(_player):
			var primary := _get_primary_body(_player)
			if primary != null:
				var p := primary.global_position
				var dist_xz := Vector2(p.x - _origin.x, p.z - _origin.z).length()
				if dist_xz <= _cup_radius + 1.15 and p.y >= _origin.y - 0.5 and p.y <= _origin.y + 3.2:
					var eff_g := _get_effective_gravity(primary)
					var launch_vel := _compute_ballistic_velocity(eff_g)
					_set_all_player_velocities(_player, launch_vel, 0.2, 0.18)
					if _player.has_method("trigger_trick_callout") and not _callout.is_empty():
						_player.call("trigger_trick_callout", _callout, 1.55)
					if _player.has_method("trigger_impact_crunch"):
						_player.call("trigger_impact_crunch", _origin, 0.85)
		_play_audio_if_present("play_spring_boing")


# ==============================================================================
# 6. INTERLOCKING SPINNING GEAR / TURNTABLE FLOOR
# ==============================================================================

class TurntableDiscObstacle extends ExpansionObstacleBase:
	const DISC_HEIGHT: float = 0.85
	const TOOTH_COUNT: int = 12

	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 6.2
	var _angular_speed: float = 1.15
	var _theme: String = "great_wall"
	var _yaw: float = 0.0

	var _disc_body: AnimatableBody3D = null
	var _support_pedestal: Node3D = null

	func setup(
		origin: Vector3,
		radius: float,
		angular_speed_rad: float,
		theme: String,
		_cfg: Dictionary
	) -> void:
		_origin = origin if origin.is_finite() else Vector3.ZERO
		_radius = clampf(radius, 2.0, 18.0)
		_angular_speed = angular_speed_rad if is_finite(angular_speed_rad) else 1.15
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_build_support_pedestal(pal)
		_build_spinning_gear_disc(pal)
		reset_platform()

	func _build_support_pedestal(pal: Dictionary) -> void:
		_support_pedestal = Node3D.new()
		_support_pedestal.name = "TurntablePedestal"
		_support_pedestal.position = _origin
		add_child(_support_pedestal)

		var under_mat := ThemeFactory._mat(pal["under"], 0.75, 0.25)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.32, 0.65)
		var ped_r := clampf(_radius * 0.26, 0.85, 2.2)
		ThemeFactory._add_mesh(
			_support_pedestal,
			ThemeFactory._cyl(ped_r, ped_r * 1.18, 3.2, 18),
			under_mat,
			Vector3(0.0, -DISC_HEIGHT * 0.5 - 1.6, 0.0)
		)
		ThemeFactory._add_mesh(
			_support_pedestal,
			MeshKit.make_torus(ped_r * 1.06, 0.14, 24, 10),
			trim_mat,
			Vector3(0.0, -DISC_HEIGHT * 0.5 - 0.14, 0.0)
		)

	func _build_spinning_gear_disc(pal: Dictionary) -> void:
		_disc_body = AnimatableBody3D.new()
		_disc_body.name = "TurntableDiscBody"
		_disc_body.sync_to_physics = false
		_disc_body.collision_layer = 1
		_disc_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.0
		pmat.bounce = 0.0
		_disc_body.physics_material_override = pmat
		add_child(_disc_body)

		# Thick 0.85m Jolt-safe cylindrical collider
		var col := CollisionShape3D.new()
		col.name = "TurntableCollider"
		var cyl := CylinderShape3D.new()
		cyl.radius = _radius
		cyl.height = DISC_HEIGHT
		col.shape = cyl
		_disc_body.add_child(col)

		var top_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]) * 0.85, float(pal["metal"]))
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.68)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.20, 0.25, 1.35)
		var arrow_mat := ThemeFactory._mat(pal["accent"], 0.22, 0.20, 1.15)

		# Sculpted main cylindrical gear disc
		ThemeFactory._add_mesh(
			_disc_body,
			ThemeFactory._cyl(_radius, _radius * 0.96, DISC_HEIGHT, 36),
			body_mat,
			Vector3.ZERO
		)
		# Top inlay plate
		ThemeFactory._add_mesh(
			_disc_body,
			ThemeFactory._cyl(_radius * 0.94, _radius * 0.94, 0.06, 36),
			top_mat,
			Vector3(0.0, DISC_HEIGHT * 0.5 - 0.01, 0.0)
		)
		# Outer rim torus ring
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_torus(_radius * 0.96, 0.12, 36, 12),
			trim_mat,
			Vector3(0.0, DISC_HEIGHT * 0.5 - 0.04, 0.0)
		)

		# 12 protruding outer gear teeth
		var tooth_depth := clampf(_radius * 0.13, 0.48, 0.95)
		var tooth_width := clampf((TAU * _radius) / (float(TOOTH_COUNT) * 2.15), 0.55, 1.65)
		var tooth_mesh := MeshKit.make_beveled_box(
			Vector3(tooth_width, DISC_HEIGHT * 0.78, tooth_depth),
			0.08
		)
		for i in range(TOOTH_COUNT):
			var ang := (TAU * float(i)) / float(TOOTH_COUNT)
			var dir_x := sin(ang)
			var dir_z := cos(ang)
			var r_mid := _radius + tooth_depth * 0.42
			ThemeFactory._add_mesh(
				_disc_body,
				tooth_mesh,
				trim_mat if (i % 2 == 0) else body_mat,
				Vector3(dir_x * r_mid, 0.0, dir_z * r_mid),
				Vector3(0.0, rad_to_deg(ang), 0.0)
			)

		# Ornate center hub (low-profile so players never snag painfully on it)
		var hub_r := clampf(_radius * 0.21, 0.75, 1.65)
		ThemeFactory._add_mesh(
			_disc_body,
			ThemeFactory._cyl(hub_r, hub_r * 1.12, 0.20, 24),
			trim_mat,
			Vector3(0.0, DISC_HEIGHT * 0.5 + 0.08, 0.0)
		)
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_ornate_dome(hub_r * 0.78, 0.22, 20, 8),
			body_mat,
			Vector3(0.0, DISC_HEIGHT * 0.5 + 0.16, 0.0)
		)
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_torus(hub_r * 1.04, 0.065, 24, 10),
			glow_mat,
			Vector3(0.0, DISC_HEIGHT * 0.5 + 0.14, 0.0)
		)

		# Directional curved rotation arrows painted on top (4 arcs around 0.62 * radius)
		var dir_sign := 1.0 if _angular_speed >= 0.0 else -1.0
		var arc_r := _radius * 0.62
		var top_y := DISC_HEIGHT * 0.5 + 0.032
		var seg_count: int = 5
		var arc_span := deg_to_rad(42.0)
		var seg_len := (arc_r * arc_span) / float(seg_count) * 1.08
		var seg_mesh := BoxMesh.new()
		seg_mesh.size = Vector3(seg_len, 0.025, clampf(_radius * 0.055, 0.20, 0.42))
		var head_mesh := BoxMesh.new()
		head_mesh.size = Vector3(clampf(_radius * 0.095, 0.34, 0.66), 0.028, clampf(_radius * 0.055, 0.20, 0.38))

		for a in range(4):
			var base_ang := float(a) * (PI * 0.5)
			for s in range(seg_count):
				var frac := (float(s) + 0.5) / float(seg_count) - 0.5
				var theta := base_ang + frac * arc_span * dir_sign
				var px := sin(theta) * arc_r
				var pz := cos(theta) * arc_r
				# Tangent along CCW (+theta): (+cos(theta), 0, -sin(theta))
				# Box local +X aligns with yaw = theta
				ThemeFactory._add_mesh(
					_disc_body,
					seg_mesh,
					arrow_mat,
					Vector3(px, top_y, pz),
					Vector3(0.0, rad_to_deg(theta), 0.0),
					Vector3.ONE,
					false
				)
			# Arrowhead chevron at leading tip of arc
			var tip_theta := base_ang + 0.54 * arc_span * dir_sign
			var tip_pos := Vector3(sin(tip_theta) * arc_r, top_y + 0.004, cos(tip_theta) * arc_r)
			var tangent := Vector3(cos(tip_theta) * dir_sign, 0.0, -sin(tip_theta) * dir_sign).normalized()
			var radial := Vector3(sin(tip_theta), 0.0, cos(tip_theta)).normalized()
			for wing: float in [-1.0, 1.0]:
				var wing_dir: Vector3 = (-tangent * 0.72 + radial * (wing * 0.68)).normalized()
				var wing_yaw: float = atan2(wing_dir.x, wing_dir.z)
				var wing_pos: Vector3 = tip_pos + wing_dir * clampf(_radius * 0.04, 0.14, 0.28)
				ThemeFactory._add_mesh(
					_disc_body,
					head_mesh,
					glow_mat,
					wing_pos,
					Vector3(0.0, rad_to_deg(wing_yaw) + 90.0, 0.0),
					Vector3.ONE,
					false
				)

	func reset_platform() -> void:
		_yaw = 0.0
		if is_instance_valid(_disc_body):
			var xf := Transform3D(Basis.IDENTITY, _origin)
			_disc_body.global_transform = xf

	func is_point_safe(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		var dist_xz := Vector2(world_pos.x - _origin.x, world_pos.z - _origin.z).length()
		var top_y := _origin.y + DISC_HEIGHT * 0.5
		var dy := world_pos.y - top_y
		return dist_xz <= _radius + 1.4 and dy >= -3.5 and dy <= 14.0

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_disc_body):
			return

		var d_yaw := _angular_speed * delta
		_yaw = wrapf(_yaw + d_yaw, -TAU, TAU)
		_disc_body.global_transform = Transform3D(Basis(Vector3.UP, _yaw), _origin)

		if not _is_climbing(_player):
			return
		var primary := _get_primary_body(_player)
		if primary == null:
			return
		var pp := primary.global_position
		if not pp.is_finite():
			return

		var dist_xz := Vector2(pp.x - _origin.x, pp.z - _origin.z).length()
		var top_y := _origin.y + DISC_HEIGHT * 0.5
		var player_foot_y := pp.y - 0.65
		if dist_xz > _radius + 0.35 or absf(player_foot_y - top_y) > 1.25:
			return

		var prim_vel := _get_body_linear_velocity(primary)
		if prim_vel.y > 4.5:
			return

		# Inform player controller of instantaneous tangential carry velocity
		var rel_p := pp - _origin
		var tang_vel := Vector3.UP.cross(Vector3(rel_p.x, 0.0, rel_p.z)) * _angular_speed
		if _player.has_method("set_platform_carry") and tang_vel.is_finite():
			_player.call("set_platform_carry", tang_vel)

		if absf(d_yaw) < 1e-6:
			return

		# Rotate all active player bodies cleanly around disc origin
		for body in _get_all_player_bodies(_player):
			var cur_xf := body.global_transform
			var rel := cur_xf.origin - _origin
			var rot_rel := Vector3(rel.x, 0.0, rel.z).rotated(Vector3.UP, d_yaw)
			var next_pos := Vector3(_origin.x + rot_rel.x, cur_xf.origin.y, _origin.z + rot_rel.z)
			if next_pos.is_finite():
				var next_xf := Transform3D(cur_xf.basis, next_pos)
				_set_body_transform_safe(body, next_xf)


# ==============================================================================
# 7. 3RD-LEG ZIPLINE / PULLEY CABLE
# ==============================================================================

class ZiplineRailObstacle extends ExpansionObstacleBase:
	const STATE_READY: int = 0
	const STATE_RIDING: int = 1
	const STATE_RETURNING: int = 2

	const CABLE_HEIGHT: float = 3.6
	const FOUNDATION_DEPTH: float = 3.0
	const SUSPEND_DROP: float = 2.2
	const GRAB_RADIUS: float = 2.8
	const SPARK_POOL_COUNT: int = 8

	var _start_pos: Vector3 = Vector3.ZERO
	var _end_pos: Vector3 = Vector3(0.0, 0.0, 26.0)
	var _cable_start: Vector3 = Vector3(0.0, CABLE_HEIGHT, 0.0)
	var _cable_end: Vector3 = Vector3(0.0, CABLE_HEIGHT, 26.0)
	var _cable_dir: Vector3 = Vector3.BACK
	var _horiz_dir: Vector3 = Vector3.BACK
	var _cable_len: float = 26.0
	var _speed: float = 16.0
	var _theme: String = "snowy"
	var _callout: String = "ZIPLINE!"

	var _state: int = STATE_READY
	var _progress: float = 0.0
	var _ride_time: float = 0.0
	var _cooldown_timer: float = 0.0
	var _anim_time: float = 0.0
	var _body_offsets: Dictionary = {}

	var _trolley: Node3D = null
	var _handle_ring_mat: StandardMaterial3D = null
	var _prompt_label: Label3D = null
	var _spark_nodes: Array[MeshInstance3D] = []
	var _base_glow_color: Color = Color(0.45, 0.94, 1.0)

	func setup(
		start_pos: Vector3,
		end_pos: Vector3,
		speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_start_pos = start_pos if start_pos.is_finite() else Vector3.ZERO
		_end_pos = end_pos if end_pos.is_finite() else (_start_pos + Vector3(0.0, 0.0, 24.0))
		_speed = clampf(speed, 4.0, 45.0)
		_theme = ThemeFactory._norm_theme(theme)
		_callout = str(cfg.get("callout", "ZIPLINE!"))

		_cable_start = _start_pos + Vector3(0.0, CABLE_HEIGHT, 0.0)
		_cable_end = _end_pos + Vector3(0.0, CABLE_HEIGHT, 0.0)
		var span := _cable_end - _cable_start
		_cable_len = maxf(2.0, span.length())
		_cable_dir = span / _cable_len
		var h_span := Vector3(span.x, 0.0, span.z)
		_horiz_dir = h_span.normalized() if h_span.length_squared() > 1e-4 else Vector3.BACK

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_base_glow_color = pal["glow"]

		_build_anchor_tower(_start_pos, _horiz_dir, pal, "StartAnchorTower")
		_build_anchor_tower(_end_pos, -_horiz_dir, pal, "EndAnchorTower")
		_build_overhead_cable(pal)
		_build_trolley_and_sparks(pal)
		reset_platform()

	func _build_anchor_tower(pos: Vector3, face_dir: Vector3, pal: Dictionary, node_name: String) -> void:
		var tower := Node3D.new()
		tower.name = node_name
		tower.transform = Transform3D(_basis_from_forward_z(face_dir), pos)
		add_child(tower)

		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var top_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]) * 0.9, float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.78, 0.12)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.68)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.20, 0.25, 1.8)

		# Grounded landing/launch deck collider (top surface at y = 0.0, thick 0.85m Jolt-safe)
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		tower.add_child(sb)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.0, 0.85, 3.0)
		col.shape = box
		col.position = Vector3(0.0, -0.425, 0.0)
		sb.add_child(col)

		# Deep -3.0m foundation column
		ThemeFactory._add_mesh(
			tower,
			MeshKit.make_beveled_box(Vector3(2.85, FOUNDATION_DEPTH, 2.85), 0.14),
			under_mat,
			Vector3(0.0, -FOUNDATION_DEPTH * 0.5, 0.0)
		)
		# Top platform slab
		ThemeFactory._add_mesh(
			tower,
			MeshKit.make_beveled_box(Vector3(3.1, 0.24, 3.1), 0.07),
			top_mat,
			Vector3(0.0, -0.08, 0.0)
		)

		# Twin gantry side pylons rising to y = 4.05m
		var pylon_mesh := MeshKit.make_beveled_box(Vector3(0.38, 4.15, 0.42), 0.06)
		for side: float in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				tower,
				pylon_mesh,
				body_mat,
				Vector3(side * 1.32, 2.05, -0.25)
			)
			# Diagonal rear brace
			ThemeFactory._add_mesh(
				tower,
				MeshKit.make_beveled_box(Vector3(0.24, 2.6, 0.26), 0.04),
				trim_mat,
				Vector3(side * 1.32, 1.15, -0.95),
				Vector3(-28.0, 0.0, 0.0)
			)

		# Overhead gantry crossbar + winch drum at y = 3.6m
		ThemeFactory._add_mesh(
			tower,
			MeshKit.make_beveled_box(Vector3(3.25, 0.42, 0.52), 0.07),
			body_mat,
			Vector3(0.0, 3.92, -0.25)
		)
		ThemeFactory._add_mesh(
			tower,
			ThemeFactory._cyl(0.36, 0.36, 0.72, 18),
			trim_mat,
			Vector3(0.0, CABLE_HEIGHT, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)
		ThemeFactory._add_mesh(
			tower,
			MeshKit.make_torus(0.42, 0.07, 20, 10),
			glow_mat,
			Vector3(0.0, CABLE_HEIGHT, 0.0),
			Vector3(0.0, 0.0, 90.0),
			Vector3.ONE,
			false
		)

	func _build_overhead_cable(pal: Dictionary) -> void:
		var mid := (_cable_start + _cable_end) * 0.5
		var cable_node := Node3D.new()
		cable_node.name = "OverheadCable"
		# Align local +Y along _cable_dir for CylinderMesh
		var up_dir := _cable_dir
		var ref := Vector3.UP if absf(up_dir.dot(Vector3.UP)) < 0.96 else Vector3.RIGHT
		var x_ax := ref.cross(up_dir).normalized()
		var z_ax := x_ax.cross(up_dir).normalized()
		cable_node.transform = Transform3D(Basis(x_ax, up_dir, z_ax), mid)
		add_child(cable_node)

		var steel_mat := ThemeFactory._mat(Color(0.24, 0.28, 0.34), 0.25, 0.85)
		var energy_mat := _make_dynamic_mat(
			pal["glow"],
			0.18,
			0.2,
			pal["glow"],
			2.1,
			0.55
		)
		ThemeFactory._add_mesh(
			cable_node,
			ThemeFactory._cyl(0.065, 0.065, _cable_len, 10),
			steel_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			cable_node,
			ThemeFactory._cyl(0.115, 0.115, _cable_len, 10),
			energy_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

	func _build_trolley_and_sparks(pal: Dictionary) -> void:
		_trolley = Node3D.new()
		_trolley.name = "PulleyTrolley"
		add_child(_trolley)

		var body_mat := ThemeFactory._mat(pal["body"], 0.32, 0.72)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.25, 0.82)
		_handle_ring_mat = _make_dynamic_mat(
			_base_glow_color,
			0.18,
			0.30,
			_base_glow_color,
			2.2
		)

		# Twin grooved pulley wheels straddling the cable
		for z_off: float in [-0.30, 0.30]:
			ThemeFactory._add_mesh(
				_trolley,
				ThemeFactory._cyl(0.22, 0.22, 0.14, 16),
				trim_mat,
				Vector3(0.0, 0.08, z_off),
				Vector3(0.0, 0.0, 90.0)
			)

		# Trolley carriage housing
		ThemeFactory._add_mesh(
			_trolley,
			MeshKit.make_beveled_box(Vector3(0.42, 0.40, 0.96), 0.06),
			body_mat,
			Vector3(0.0, -0.16, 0.0)
		)

		# Vertical suspension rod + glowing grab handle ring
		ThemeFactory._add_mesh(
			_trolley,
			ThemeFactory._cyl(0.055, 0.055, 1.05, 10),
			trim_mat,
			Vector3(0.0, -0.78, 0.0)
		)
		ThemeFactory._add_mesh(
			_trolley,
			MeshKit.make_torus(0.38, 0.08, 22, 10),
			_handle_ring_mat,
			Vector3(0.0, -1.35, 0.0),
			Vector3(90.0, 0.0, 0.0),
			Vector3.ONE,
			false
		)
		# Horizontal grip bar across the handle ring
		ThemeFactory._add_mesh(
			_trolley,
			ThemeFactory._cyl(0.065, 0.065, 0.92, 12),
			trim_mat,
			Vector3(0.0, -1.35, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)

		# Prompt label above start handle
		_prompt_label = _add_floating_label(
			self,
			"JUMP / RMB TO ZIP!",
			_cable_start + Vector3(0.0, 0.95, 0.0),
			Color(0.75, 0.98, 1.0)
		)

		# Spark & wind streak pool attached to trolley (visible only while riding)
		_spark_nodes.clear()
		var spark_mat := _make_dynamic_mat(
			Color(1.0, 0.92, 0.48),
			0.1,
			0.0,
			Color(1.0, 0.78, 0.22),
			3.8,
			0.85
		)
		var spark_mesh := BoxMesh.new()
		spark_mesh.size = Vector3(0.06, 0.06, 0.75)
		for i in range(SPARK_POOL_COUNT):
			var sp := ThemeFactory._add_mesh(
				_trolley,
				spark_mesh,
				spark_mat,
				Vector3.ZERO,
				Vector3.ZERO,
				Vector3.ONE,
				false
			)
			sp.visible = false
			_spark_nodes.append(sp)

	func _update_trolley_transform() -> void:
		if not is_instance_valid(_trolley):
			return
		var pos := _cable_start.lerp(_cable_end, clampf(_progress, 0.0, 1.0))
		_trolley.global_transform = Transform3D(_basis_from_forward_z(_horiz_dir), pos)

	func _set_sparks_active(active: bool) -> void:
		for i in range(_spark_nodes.size()):
			var sp := _spark_nodes[i]
			if not is_instance_valid(sp):
				continue
			sp.visible = active
			if active:
				var phase := fposmod(_anim_time * 9.5 + float(i) * 0.37, 1.0)
				var spread_x := sin(float(i) * 2.4 + _anim_time * 14.0) * (0.22 + phase * 0.65)
				var drop_y := -phase * 0.95 - (0.0 if i < 4 else 1.55)
				var trail_z := -0.35 - phase * 2.4
				sp.position = Vector3(spread_x, drop_y, trail_z)
				var s := maxf(0.25, 1.0 - phase * 0.8)
				sp.scale = Vector3(s, s, 0.6 + phase * 1.1)

	func reset_platform() -> void:
		_state = STATE_READY
		_progress = 0.0
		_ride_time = 0.0
		_cooldown_timer = 0.0
		_body_offsets.clear()
		_update_trolley_transform()
		_set_sparks_active(false)
		if is_instance_valid(_prompt_label):
			_prompt_label.visible = true

	func is_point_safe(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		if _is_point_on_deck_envelope(world_pos, _start_pos, Vector3(2.2, 0.5, 2.2)):
			return true
		if _is_point_on_deck_envelope(world_pos, _end_pos, Vector3(2.2, 0.5, 2.2)):
			return true
		if _state == STATE_RIDING:
			return true
		return false

	func _begin_ride(primary: Node3D) -> void:
		_state = STATE_RIDING
		_progress = 0.0
		_ride_time = 0.0
		_body_offsets.clear()
		var p_pos := primary.global_position
		for body in _get_all_player_bodies(_player):
			var rel := body.global_position - p_pos
			if rel.length() > 2.35:
				rel = rel.normalized() * 2.35
			_body_offsets[body] = rel
		if is_instance_valid(_prompt_label):
			_prompt_label.visible = false
		if _player.has_method("trigger_trick_callout") and not _callout.is_empty():
			_player.call("trigger_trick_callout", _callout, 1.4)
		_play_audio_if_present("play_spring_boing")

	func _release_player() -> void:
		var hop_speed := clampf(_speed * 0.42, 4.5, 8.5)
		var hop_vel := _horiz_dir * hop_speed + Vector3(0.0, 5.2, 0.0)
		_set_all_player_velocities(_player, hop_vel, 0.25, 0.08)
		_body_offsets.clear()
		_state = STATE_RETURNING
		_cooldown_timer = 1.2
		_set_sparks_active(false)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_anim_time += delta
		if _cooldown_timer > 0.0:
			_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

		if is_instance_valid(_handle_ring_mat):
			var pulse := 1.8 + 0.8 * sin(_anim_time * 5.0)
			_handle_ring_mat.emission_energy_multiplier = 3.4 if _state == STATE_RIDING else pulse

		match _state:
			STATE_READY:
				_update_trolley_transform()
				_set_sparks_active(false)
				if is_instance_valid(_prompt_label):
					_prompt_label.visible = true
				if _cooldown_timer > 0.0 or not _is_climbing(_player):
					return
				var primary := _get_primary_body(_player)
				if primary == null:
					return
				var handle_world := _cable_start - Vector3(0.0, 1.35, 0.0)
				var dist := primary.global_position.distance_to(handle_world)
				if dist <= GRAB_RADIUS:
					var vel := _get_body_linear_velocity(primary)
					var rmb_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
					var jumped_near := (
						vel.y > 1.2
						or primary.global_position.y >= _start_pos.y + 1.05
						or Input.is_key_pressed(KEY_SPACE)
					)
					if rmb_pressed or jumped_near:
						_begin_ride(primary)

			STATE_RIDING:
				if not _is_climbing(_player):
					_state = STATE_RETURNING
					_body_offsets.clear()
					_set_sparks_active(false)
					return
				var primary := _get_primary_body(_player)
				if primary == null:
					_state = STATE_RETURNING
					_body_offsets.clear()
					_set_sparks_active(false)
					return

				_ride_time += delta
				_progress = minf(1.0, _progress + (_speed / _cable_len) * delta)
				_update_trolley_transform()
				_set_sparks_active(true)

				var trolley_pos := _cable_start.lerp(_cable_end, _progress)
				var target_primary := trolley_pos - Vector3(0.0, SUSPEND_DROP, 0.0)
				# Smooth snap on the first 0.14s, then tight lock at 2.2m below trolley
				var lock_pos := target_primary
				if _ride_time < 0.14:
					var alpha := 1.0 - exp(-22.0 * delta)
					lock_pos = primary.global_position.lerp(target_primary, alpha)

				var carry_vel := _cable_dir * _speed
				if _player.has_method("set_platform_carry"):
					_player.call("set_platform_carry", carry_vel)

				for body in _get_all_player_bodies(_player):
					var offset: Vector3 = _body_offsets.get(body, Vector3.ZERO)
					# Gentle trailing swing for the giant 3rd leg underneath
					if body != primary:
						offset += -_horiz_dir * 0.22
					var next_pos := lock_pos + offset
					var next_xf := Transform3D(body.global_transform.basis, next_pos)
					_set_body_transform_safe(body, next_xf)
					if body is RigidBody3D:
						var rb := body as RigidBody3D
						rb.linear_velocity = carry_vel
						rb.angular_velocity *= 0.2
					elif body is CharacterBody3D:
						(body as CharacterBody3D).velocity = carry_vel

				if _progress >= 1.0:
					_release_player()

			STATE_RETURNING:
				_set_sparks_active(false)
				var return_speed := maxf(10.0, _speed * 0.85)
				_progress = maxf(0.0, _progress - (return_speed / _cable_len) * delta)
				_update_trolley_transform()
				if _progress <= 0.0:
					_state = STATE_READY
					if is_instance_valid(_prompt_label):
						_prompt_label.visible = true


# ==============================================================================
# Public Static Factory API (Obstacles #5 - #7)
# ==============================================================================

static func spawn_catapult_pad(
	parent: Node3D,
	origin: Vector3,
	target_pos: Vector3,
	arc_height: float = 14.0,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var node := CatapultPadObstacle.new()
	node.name = str(cfg.get("name", "CatapultPad"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, target_pos, arc_height, theme, cfg)
	return node


static func spawn_turntable_disc(
	parent: Node3D,
	origin: Vector3,
	radius: float = 6.2,
	angular_speed_rad: float = 1.15,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	var node := TurntableDiscObstacle.new()
	node.name = str(cfg.get("name", "TurntableDisc"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, radius, angular_speed_rad, theme, cfg)
	return node


static func spawn_zipline_rail(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	speed: float = 16.0,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	var node := ZiplineRailObstacle.new()
	node.name = str(cfg.get("name", "ZiplineRail"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(start_pos, end_pos, speed, theme, cfg)
	return node
