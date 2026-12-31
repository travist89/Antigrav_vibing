extends RefCounted

## Obstacle Expansion F — 8 Physics-Comedy Obstacles (#23–#30) (Godot 4.6.1-stable, Jolt-Safe).
## Provides 8 high-poly themed dynamic obstacles:
##  23. spawn_pendulum_saw      - Overhead gantry + swinging spinning buzzsaw + moving ground shadow
##  24. spawn_teeter_launch     - Spring-loaded seesaw catapult bridge with far-end launch pad
##  25. spawn_closing_walls     - Twin sliding wall-crusher corridor with 0.5s telegraph & 1.8m slit
##  26. spawn_spiral_carousel   - Rotating multi-arm bridge spokes with smooth rider carry
##  27. spawn_proximity_geyser  - Flush proximity mine / pressure geyser with 0.65s red telegraph
##  28. spawn_bumper_slalom     - Staggered pinball bumper slalom with squash-and-stretch ricochet
##  29. spawn_moving_laser_wall - Twin emitter rails + gliding laser/flame barrier with jump/duck gap
##  30. spawn_tipping_bucket    - Elevated tipping vat/cauldron unleashing a rushing splash wave
##
## Every spawned obstacle Node3D extends PartA.ExpansionObstacleBase and supports:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool

const PartA = preload("res://scenes/levels/obstacle_expansion_a.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# Shared Helpers (Jolt-Safe Orthonormal Colliders & Sound)
# ==============================================================================

class ExpansionFBase extends PartA.ExpansionObstacleBase:
	static func _add_box_collider(
		body: CollisionObject3D,
		size: Vector3,
		local_pos: Vector3 = Vector3.ZERO,
		local_basis: Basis = Basis.IDENTITY
	) -> CollisionShape3D:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(maxf(0.05, size.x), maxf(0.05, size.y), maxf(0.05, size.z))
		cs.shape = box
		cs.transform = Transform3D(local_basis.orthonormalized(), local_pos)
		body.add_child(cs)
		return cs

	static func _add_cyl_collider(
		body: CollisionObject3D,
		radius: float,
		height: float,
		local_pos: Vector3 = Vector3.ZERO,
		local_basis: Basis = Basis.IDENTITY
	) -> CollisionShape3D:
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = maxf(0.05, radius)
		cyl.height = maxf(0.05, height)
		cs.shape = cyl
		cs.transform = Transform3D(local_basis.orthonormalized(), local_pos)
		body.add_child(cs)
		return cs

	static func _apply_bounce_impulse(
		player: Node3D,
		launch_vel: Vector3,
		impact_pos: Vector3,
		crunch_strength: float = 0.65,
		deal_damage: bool = false,
		tree_node: Node = null
	) -> void:
		if not is_instance_valid(player) or not launch_vel.is_finite():
			return
		var clamped := launch_vel
		if clamped.length() > 38.0:
			clamped = clamped.normalized() * 38.0
		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				rb.linear_velocity = Vector3(
					rb.linear_velocity.x * 0.28 + clamped.x,
					maxf(rb.linear_velocity.y * 0.15, 0.0) + clamped.y,
					rb.linear_velocity.z * 0.28 + clamped.z
				)
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			cb.velocity = Vector3(
				cb.velocity.x * 0.28 + clamped.x,
				maxf(cb.velocity.y * 0.15, 0.0) + clamped.y,
				cb.velocity.z * 0.28 + clamped.z
			)
		elif player is RigidBody3D:
			var rb_single := player as RigidBody3D
			rb_single.sleeping = false
			rb_single.linear_velocity = Vector3(
				rb_single.linear_velocity.x * 0.28 + clamped.x,
				maxf(rb_single.linear_velocity.y * 0.15, 0.0) + clamped.y,
				rb_single.linear_velocity.z * 0.28 + clamped.z
			)
		if deal_damage and player.has_method("take_hazard_damage"):
			player.call("take_hazard_damage", "moving_obstacle")
		if player.has_method("trigger_impact_crunch"):
			player.call("trigger_impact_crunch", impact_pos, crunch_strength)
		if is_instance_valid(tree_node):
			var am := tree_node.get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_patrol_bonk"):
				am.call("play_patrol_bonk")

	static func _closest_point_on_segment(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
		var ab := b - a
		var len_sq := ab.length_squared()
		if len_sq < 1e-6:
			return a
		var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
		return a + ab * t


# ==============================================================================
# 23. SPINNING BUZZSAW PENDULUM
# ==============================================================================

class PendulumSawObstacle extends ExpansionFBase:
	var _pivot_pos: Vector3 = Vector3.ZERO
	var _arm_length: float = 7.5
	var _swing_axis: Vector3 = Vector3(1, 0, 0)
	var _swing_plane_dir: Vector3 = Vector3(0, 0, 1)
	var _max_angle_rad: float = deg_to_rad(52.0)
	var _speed: float = 1.8
	var _phase: float = 0.0
	var _blade_radius: float = 1.55
	var _blade_spin_speed: float = 13.5
	var _knock_side: float = 17.0
	var _knock_up: float = 8.5
	var _hit_cooldown_duration: float = 0.85
	var _ground_y: float = 0.0
	var _ground_fn: Callable = Callable()
	var _theme: String = "tokyo"

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _prev_blade_pos: Vector3 = Vector3.ZERO

	var _arm_pivot: Node3D = null
	var _blade_spinner: Node3D = null
	var _blade_body: AnimatableBody3D = null
	var _shadow_node: Node3D = null
	var _glow_mat: StandardMaterial3D = null
	var _glow_col: Color = Color(1.0, 0.20, 0.74)

	func setup(
		pivot_pos: Vector3,
		arm_length: float,
		swing_axis: Vector3,
		max_angle_deg: float,
		speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_pivot_pos = pivot_pos
		_arm_length = maxf(2.8, arm_length)
		var ax := swing_axis
		if not ax.is_finite() or ax.length_squared() < 1e-6:
			ax = Vector3.RIGHT
		else:
			ax = ax.normalized()
		if absf(ax.dot(Vector3.UP)) > 0.96:
			ax = Vector3.RIGHT
		_swing_axis = Vector3(ax.x, 0.0, ax.z).normalized()
		_swing_plane_dir = Vector3.UP.cross(_swing_axis).normalized()
		_max_angle_rad = deg_to_rad(clampf(absf(max_angle_deg), 12.0, 78.0))
		_speed = maxf(0.35, absf(speed))
		_phase = float(cfg.get("phase", 0.0))
		_blade_radius = clampf(float(cfg.get("blade_radius", 1.55)), 0.85, 2.8)
		_blade_spin_speed = float(cfg.get("blade_spin_speed", 13.5))
		_knock_side = maxf(8.0, float(cfg.get("knock_side", 17.0)))
		_knock_up = maxf(4.0, float(cfg.get("knock_up", 8.5)))
		_hit_cooldown_duration = maxf(0.35, float(cfg.get("hit_cooldown", 0.85)))
		var gfn: Variant = cfg.get("ground_fn", Callable())
		if gfn is Callable:
			_ground_fn = gfn as Callable
		_ground_y = _sample_ground_y(_ground_fn, pivot_pos.x, pivot_pos.z, pivot_pos.y - _arm_length - _blade_radius - 0.65)
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.55, 0.40)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.70)
		var blade_steel := ThemeFactory._mat(Color(0.76, 0.80, 0.86), 0.18, 0.92)
		_glow_mat = _make_dynamic_mat(_glow_col, 0.20, 0.30, _glow_col, 2.4)

		# Grounded overhead gantry spanning the swing plane.
		var gantry_root := Node3D.new()
		gantry_root.name = "Gantry"
		gantry_root.position = _pivot_pos
		var gantry_basis := Basis(_swing_axis, Vector3.UP, _swing_plane_dir).orthonormalized()
		gantry_root.basis = gantry_basis
		add_child(gantry_root)

		var span_half := maxf(3.8, _arm_length * sin(_max_angle_rad) + _blade_radius + 1.4)
		var leg_height := maxf(4.0, (_pivot_pos.y - _ground_y) + 2.2)

		# Top crossbar & central motor housing.
		ThemeFactory._add_mesh(
			gantry_root,
			MeshKit.make_beveled_box(Vector3(0.95, 0.85, span_half * 2.0 + 1.4), 0.10),
			body_mat,
			Vector3(0.0, 0.55, 0.0)
		)
		ThemeFactory._add_mesh(
			gantry_root,
			ThemeFactory._cyl(0.68, 0.68, 1.35, 20),
			trim_mat,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)
		ThemeFactory._add_mesh(
			gantry_root,
			MeshKit.make_torus(0.74, 0.10, 20, 10),
			_glow_mat,
			Vector3(0.0, 0.0, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)

		# Twin grounded gantry legs with static colliders and footings.
		var gantry_body := StaticBody3D.new()
		gantry_body.name = "GantryLegsBody"
		gantry_root.add_child(gantry_body)
		for side in [-1.0, 1.0]:
			var z_leg: float = side * span_half
			var leg_center_y := -leg_height * 0.5 + 0.55
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_beveled_box(Vector3(0.90, leg_height, 0.90), 0.10),
				under_mat,
				Vector3(0.0, leg_center_y, z_leg)
			)
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_beveled_box(Vector3(1.65, 0.70, 1.65), 0.12),
				trim_mat,
				Vector3(0.0, -(_pivot_pos.y - _ground_y) + 0.25, z_leg)
			)
			_add_box_collider(
				gantry_body,
				Vector3(0.90, leg_height, 0.90),
				Vector3(0.0, leg_center_y, z_leg)
			)

		# Swinging arm pivot.
		_arm_pivot = Node3D.new()
		_arm_pivot.name = "SawArmPivot"
		_arm_pivot.position = _pivot_pos
		_arm_pivot.basis = gantry_basis
		add_child(_arm_pivot)

		# Twin steel struts connecting pivot to saw hub.
		for sx in [-0.22, 0.22]:
			ThemeFactory._add_mesh(
				_arm_pivot,
				ThemeFactory._cyl(0.11, 0.13, _arm_length, 14),
				under_mat,
				Vector3(sx, -_arm_length * 0.5, 0.0)
			)
		ThemeFactory._add_mesh(
			_arm_pivot,
			MeshKit.make_beveled_box(Vector3(0.62, 0.40, 0.48), 0.06),
			trim_mat,
			Vector3(0.0, -_arm_length * 0.5, 0.0)
		)

		# Spinning circular sawblade assembly at bottom of arm.
		_blade_spinner = Node3D.new()
		_blade_spinner.name = "BladeSpinner"
		_blade_spinner.position = Vector3(0.0, -_arm_length, 0.0)
		_arm_pivot.add_child(_blade_spinner)

		# Main metallic disc (rotated so flat faces face +/-X, blade cuts in Y-Z swing plane).
		ThemeFactory._add_mesh(
			_blade_spinner,
			ThemeFactory._cyl(_blade_radius * 0.88, _blade_radius * 0.88, 0.18, 28),
			blade_steel,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)
		# Glowing cutting rim torus.
		ThemeFactory._add_mesh(
			_blade_spinner,
			MeshKit.make_torus(_blade_radius * 0.90, 0.09, 28, 12),
			_glow_mat,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)
		# Central axle hub cap.
		ThemeFactory._add_mesh(
			_blade_spinner,
			ThemeFactory._cyl(0.42, 0.42, 0.52, 16),
			trim_mat,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)
		# 16 angled saw teeth around perimeter.
		var tooth_count := 16
		var tooth_mesh := MeshKit.make_beveled_box(Vector3(0.14, 0.36, 0.24), 0.03)
		for i in range(tooth_count):
			var a := (TAU * float(i)) / float(tooth_count)
			var ty := cos(a) * (_blade_radius * 0.96)
			var tz := sin(a) * (_blade_radius * 0.96)
			ThemeFactory._add_mesh(
				_blade_spinner,
				tooth_mesh,
				_glow_mat if (i % 2 == 0) else blade_steel,
				Vector3(0.0, ty, tz),
				Vector3(rad_to_deg(a) + 22.0, 0.0, 0.0)
			)

		# Orthonormalized AnimatableBody3D hub collider for solid physical push.
		_blade_body = AnimatableBody3D.new()
		_blade_body.name = "SawBladeBody"
		_blade_body.sync_to_physics = false
		add_child(_blade_body)
		_add_cyl_collider(
			_blade_body,
			_blade_radius * 0.78,
			0.36,
			Vector3.ZERO,
			Basis(Vector3.FORWARD, PI * 0.5)
		)

		# Moving ground shadow strip directly below the blade.
		_shadow_node = Node3D.new()
		_shadow_node.name = "GroundShadowStrip"
		add_child(_shadow_node)
		var shadow_mat := ThemeFactory._mat(Color(0.04, 0.04, 0.06), 0.95, 0.0, 0.0, 0.58)
		var warn_strip_mat := ThemeFactory._mat(_glow_col, 0.30, 0.10, 1.4, 0.42)
		ThemeFactory._add_mesh(
			_shadow_node,
			MeshKit.make_beveled_box(Vector3(0.75, 0.05, _blade_radius * 2.1), 0.02),
			shadow_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			_shadow_node,
			MeshKit.make_beveled_box(Vector3(0.22, 0.07, _blade_radius * 2.2), 0.02),
			warn_strip_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		_update_pose(0.0)
		if is_instance_valid(_blade_spinner):
			_prev_blade_pos = _blade_spinner.global_position

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _update_pose(delta: float) -> void:
		if not is_instance_valid(_arm_pivot):
			return
		var swing_angle := sin(_time * _speed + _phase) * _max_angle_rad
		var base_basis := Basis(_swing_axis, Vector3.UP, _swing_plane_dir).orthonormalized()
		var swung_basis := (base_basis * Basis(Vector3.RIGHT, swing_angle)).orthonormalized()
		_arm_pivot.transform = Transform3D(swung_basis, _pivot_pos)

		if is_instance_valid(_blade_spinner):
			_blade_spinner.rotate_x(_blade_spin_speed * delta)

		var blade_world_pos := _pivot_pos + swung_basis * Vector3(0.0, -_arm_length, 0.0)
		if is_instance_valid(_blade_body):
			_blade_body.transform = Transform3D(swung_basis, blade_world_pos)

		if is_instance_valid(_shadow_node):
			var gy := _sample_ground_y(_ground_fn, blade_world_pos.x, blade_world_pos.z, _ground_y)
			var h_above := maxf(0.0, blade_world_pos.y - gy)
			var width_factor := clampf(1.15 - h_above * 0.045, 0.45, 1.15)
			_shadow_node.transform = Transform3D(base_basis, Vector3(blade_world_pos.x, gy + 0.06, blade_world_pos.z))
			_shadow_node.scale = Vector3(width_factor, 1.0, width_factor)

		if _glow_mat != null:
			var pulse := 1.8 + 0.9 * absf(cos(_time * _speed + _phase))
			_glow_mat.emission_energy_multiplier = pulse

	func _physics_process(delta: float) -> void:
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var prev_pos := _prev_blade_pos
		_update_pose(delta)

		var blade_pos := _blade_body.global_position if is_instance_valid(_blade_body) else _pivot_pos
		var blade_vel := Vector3.ZERO
		if delta > 1e-4:
			blade_vel = (blade_pos - prev_pos) / delta
		_prev_blade_pos = blade_pos

		var player := _resolve_player()
		if player == null or _hit_cooldown > 0.0:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return

		# Check distance to blade disc in local blade frame.
		var rel := p_pos - blade_pos
		var axial := absf(rel.dot(_swing_axis))
		var radial_vec := rel - _swing_axis * rel.dot(_swing_axis)
		var radial_dist := radial_vec.length()
		if axial <= 0.85 and radial_dist <= (_blade_radius + 0.55):
			_hit_cooldown = _hit_cooldown_duration
			var push_dir := Vector3(blade_vel.x, 0.0, blade_vel.z)
			if push_dir.length_squared() < 0.25:
				push_dir = Vector3(rel.x, 0.0, rel.z)
			if push_dir.length_squared() < 1e-4:
				push_dir = _swing_axis
			push_dir = push_dir.normalized()
			# Blend swing direction with slight sideways kick out of blade plane.
			var side_sign := 1.0 if rel.dot(_swing_axis) >= 0.0 else -1.0
			var knock_horiz := (push_dir * 0.72 + _swing_axis * side_sign * 0.55).normalized()
			var knock_vel := knock_horiz * _knock_side + Vector3.UP * _knock_up
			_apply_player_knockback(player, knock_vel, blade_pos, 0.95, true, self)


static func spawn_pendulum_saw(
	parent: Node3D,
	pivot_pos: Vector3,
	arm_length: float = 7.5,
	swing_axis: Vector3 = Vector3(1, 0, 0),
	max_angle_deg: float = 52.0,
	speed: float = 1.8,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := PendulumSawObstacle.new()
	node.name = str(cfg.get("name", "PendulumSaw"))
	parent.add_child(node)
	node.setup(pivot_pos, arm_length, swing_axis, max_angle_deg, speed, theme, cfg)
	return node


# ==============================================================================
# 24. SPRING-LOADED SEESAW CATAPULT BRIDGE (TEETER LAUNCH)
# ==============================================================================

class TeeterLaunchObstacle extends ExpansionFBase:
	enum State { IDLE, CHARGING, LAUNCHING, RECOVERING }

	var _origin: Vector3 = Vector3.ZERO
	var _length: float = 9.0
	var _width: float = 3.6
	var _yaw_rad: float = 0.0
	var _launch_up: float = 16.5
	var _forward_boost: float = 5.5
	var _charge_duration: float = 0.42
	var _theme: String = "olympus"

	var _state: int = State.IDLE
	var _state_timer: float = 0.0
	var _pitch_rad: float = deg_to_rad(5.0)
	var _launched_this_cycle: bool = false

	var _plank_body: AnimatableBody3D = null
	var _pad_visual: Node3D = null
	var _pad_glow_mat: StandardMaterial3D = null
	var _glow_col: Color = Color(1.0, 0.88, 0.44)

	func setup(
		origin: Vector3,
		length: float,
		width: float,
		yaw_deg: float,
		launch_up: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_length = maxf(4.5, length)
		_width = maxf(2.0, width)
		_yaw_rad = deg_to_rad(yaw_deg)
		_launch_up = maxf(8.0, launch_up)
		_forward_boost = float(cfg.get("forward_boost", 5.5))
		_charge_duration = clampf(float(cfg.get("charge_sec", 0.42)), 0.18, 1.2)
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.55, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.68)
		_pad_glow_mat = _make_dynamic_mat(_glow_col, 0.22, 0.18, _glow_col, 1.5)

		var base_basis := Basis(Vector3.UP, _yaw_rad).orthonormalized()

		# Grounded fulcrum pedestal.
		var fulcrum := StaticBody3D.new()
		fulcrum.name = "FulcrumPedestal"
		fulcrum.transform = Transform3D(base_basis, _origin)
		add_child(fulcrum)

		ThemeFactory._add_mesh(
			fulcrum,
			MeshKit.make_beveled_box(Vector3(_width + 0.8, 3.6, 1.5), 0.14),
			under_mat,
			Vector3(0.0, -1.55, 0.0)
		)
		ThemeFactory._add_mesh(
			fulcrum,
			ThemeFactory._cyl(0.36, 0.36, _width + 1.1, 18),
			trim_mat,
			Vector3(0.0, 0.35, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)
		_add_box_collider(fulcrum, Vector3(_width + 0.6, 3.4, 1.3), Vector3(0.0, -1.55, 0.0))

		# Pivoting balance plank (AnimatableBody3D, sync_to_physics = false).
		_plank_body = AnimatableBody3D.new()
		_plank_body.name = "TeeterPlank"
		_plank_body.sync_to_physics = false
		add_child(_plank_body)

		var deck_size := Vector3(_width, 0.52, _length)
		var deck_vis := ThemeFactory.make_deck_visual(_theme, deck_size)
		deck_vis.position = Vector3(0.0, 0.26, 0.0)
		_plank_body.add_child(deck_vis)
		_add_box_collider(_plank_body, deck_size, Vector3(0.0, 0.0, 0.0))

		# Center pivot brackets on plank underside.
		ThemeFactory._add_mesh(
			_plank_body,
			MeshKit.make_beveled_box(Vector3(_width * 0.86, 0.36, 1.1), 0.08),
			body_mat,
			Vector3(0.0, -0.34, 0.0)
		)

		# Glowing spring-loaded launch pad on the far (-Z) end.
		var pad_z := -_length * 0.34
		var pad_radius := minf(_width * 0.42, _length * 0.18)
		_pad_visual = Node3D.new()
		_pad_visual.name = "SpringLaunchPad"
		_pad_visual.position = Vector3(0.0, 0.28, pad_z)
		_plank_body.add_child(_pad_visual)

		var spring_vis := ThemeFactory.make_spring_pad_visual(_theme, pad_radius)
		_pad_visual.add_child(spring_vis)
		ThemeFactory._add_mesh(
			_pad_visual,
			MeshKit.make_torus(pad_radius * 0.96, 0.11, 24, 12),
			_pad_glow_mat,
			Vector3(0.0, 0.16, 0.0)
		)
		# Upward chevron indicator bar.
		ThemeFactory._add_mesh(
			_pad_visual,
			MeshKit.make_beveled_box(Vector3(pad_radius * 1.1, 0.08, 0.24), 0.02),
			_pad_glow_mat,
			Vector3(0.0, 0.22, -pad_radius * 0.25)
		)

		reset_platform()

	func reset_platform() -> void:
		_state = State.IDLE
		_state_timer = 0.0
		_pitch_rad = deg_to_rad(5.0)
		_launched_this_cycle = false
		_apply_plank_transform()

	func is_point_safe(world_pos: Vector3) -> bool:
		if not is_instance_valid(_plank_body):
			return false
		var local := _plank_body.global_transform.affine_inverse() * world_pos
		return absf(local.x) <= _width * 0.55 and absf(local.z) <= _length * 0.52 and local.y >= -0.3 and local.y <= 2.4

	func _apply_plank_transform() -> void:
		if not is_instance_valid(_plank_body):
			return
		var b := (Basis(Vector3.UP, _yaw_rad) * Basis(Vector3.RIGHT, _pitch_rad)).orthonormalized()
		_plank_body.transform = Transform3D(b, _origin + Vector3(0.0, 0.58, 0.0))

	func _physics_process(delta: float) -> void:
		var player := _resolve_player()
		var p_local := Vector3(INF, INF, INF)
		var on_plank := false
		var on_far_pad := false

		if player != null and is_instance_valid(_plank_body):
			var p_pos := _get_player_pos(player)
			if p_pos.is_finite():
				p_local = _plank_body.global_transform.affine_inverse() * p_pos
				on_plank = (
					absf(p_local.x) <= _width * 0.55
					and absf(p_local.z) <= _length * 0.52
					and p_local.y >= -0.25
					and p_local.y <= 2.35
				)
				on_far_pad = on_plank and p_local.z <= -_length * 0.14

		match _state:
			State.IDLE:
				var target_pitch := deg_to_rad(5.0)
				if on_plank:
					# Slight gentle teeter response to player position on near half.
					var norm_z := clampf(p_local.z / (_length * 0.5), -1.0, 1.0)
					target_pitch = -norm_z * deg_to_rad(10.0)
				_pitch_rad = lerpf(_pitch_rad, target_pitch, minf(1.0, delta * 5.0))
				if is_instance_valid(_pad_visual):
					_pad_visual.scale = _pad_visual.scale.lerp(Vector3.ONE, minf(1.0, delta * 8.0))
				if _pad_glow_mat != null:
					_pad_glow_mat.emission = _glow_col
					_pad_glow_mat.emission_energy_multiplier = 1.4
				if on_far_pad:
					_state = State.CHARGING
					_state_timer = 0.0
					_launched_this_cycle = false

			State.CHARGING:
				_state_timer += delta
				var t := clampf(_state_timer / _charge_duration, 0.0, 1.0)
				# Dip far (-Z) end down (+pitch in Godot right-handed X rotation raises -Z? Wait:
				# Rotating around +X by +angle sends (0, 0, -1) to (0, +sin(a), -cos(a)) -> UP!
				# So negative pitch dips the -Z far end DOWN, and positive pitch snaps -Z UP!)
				_pitch_rad = lerpf(_pitch_rad, deg_to_rad(-18.0), minf(1.0, delta * 10.0))
				if is_instance_valid(_pad_visual):
					_pad_visual.scale = Vector3(1.0 + t * 0.12, maxf(0.55, 1.0 - t * 0.42), 1.0 + t * 0.12)
				if _pad_glow_mat != null:
					var flash := 2.4 + 3.2 * (0.5 + 0.5 * sin(_state_timer * 28.0))
					_pad_glow_mat.emission = _glow_col.lerp(Color(1.0, 1.0, 0.85), t * 0.7)
					_pad_glow_mat.emission_energy_multiplier = flash
				if _state_timer >= _charge_duration:
					_state = State.LAUNCHING
					_state_timer = 0.0

			State.LAUNCHING:
				_state_timer += delta
				var snap_t := clampf(_state_timer / 0.18, 0.0, 1.0)
				_pitch_rad = lerpf(deg_to_rad(-18.0), deg_to_rad(25.0), snap_t)
				if is_instance_valid(_pad_visual):
					_pad_visual.scale = Vector3(0.86, 1.48, 0.86)
				if _pad_glow_mat != null:
					_pad_glow_mat.emission = Color(1.0, 1.0, 0.92)
					_pad_glow_mat.emission_energy_multiplier = 6.0
				if not _launched_this_cycle and player != null and on_plank:
					_launched_this_cycle = true
					var fwd_dir := (Basis(Vector3.UP, _yaw_rad) * Vector3(0.0, 0.0, -1.0)).normalized()
					var launch_vel := Vector3.UP * _launch_up + fwd_dir * _forward_boost
					_apply_bounce_impulse(player, launch_vel, _plank_body.global_position, 0.75, false, self)
				if _state_timer >= 0.24:
					_state = State.RECOVERING
					_state_timer = 0.0

			State.RECOVERING:
				_state_timer += delta
				_pitch_rad = lerpf(_pitch_rad, deg_to_rad(5.0), minf(1.0, delta * 4.5))
				if is_instance_valid(_pad_visual):
					_pad_visual.scale = _pad_visual.scale.lerp(Vector3.ONE, minf(1.0, delta * 6.0))
				if _pad_glow_mat != null:
					_pad_glow_mat.emission = _glow_col
					_pad_glow_mat.emission_energy_multiplier = 1.2
				if _state_timer >= 0.78:
					_state = State.IDLE
					_state_timer = 0.0

		_apply_plank_transform()


static func spawn_teeter_launch(
	parent: Node3D,
	origin: Vector3,
	length: float = 9.0,
	width: float = 3.6,
	yaw_deg: float = 0.0,
	launch_up: float = 16.5,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var node := TeeterLaunchObstacle.new()
	node.name = str(cfg.get("name", "TeeterLaunch"))
	parent.add_child(node)
	node.setup(origin, length, width, yaw_deg, launch_up, theme, cfg)
	return node


# ==============================================================================
# 25. SLIDING WALL-CRUSHER CORRIDOR (CLOSING WALLS)
# ==============================================================================

class ClosingWallsObstacle extends ExpansionFBase:
	var _origin: Vector3 = Vector3.ZERO
	var _corridor_width: float = 10.0
	var _wall_height: float = 4.2
	var _wall_length: float = 6.5
	var _wall_thickness: float = 1.6
	var _slit_width: float = 1.8
	var _cycle_sec: float = 3.4
	var _phase: float = 0.0
	var _yaw_rad: float = 0.0
	var _theme: String = "tokyo"

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0

	var _left_wall: AnimatableBody3D = null
	var _right_wall: AnimatableBody3D = null
	var _left_vis: Node3D = null
	var _right_vis: Node3D = null
	var _warn_mat: StandardMaterial3D = null
	var _glow_col: Color = Color(1.0, 0.20, 0.74)

	func setup(
		origin: Vector3,
		corridor_width: float,
		wall_height: float,
		wall_length: float,
		cycle_sec: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_corridor_width = maxf(4.2, corridor_width)
		_wall_height = maxf(2.2, wall_height)
		_wall_length = maxf(3.0, wall_length)
		_wall_thickness = clampf(float(cfg.get("wall_thickness", 1.6)), 0.9, 2.8)
		_slit_width = clampf(float(cfg.get("slit_width", 1.8)), 1.4, maxf(1.5, _corridor_width - 1.2))
		_cycle_sec = maxf(1.8, cycle_sec)
		_phase = float(cfg.get("phase", 0.0))
		_yaw_rad = deg_to_rad(yaw_deg)
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.58, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.26, 0.72)
		var pad_mat := ThemeFactory._mat(pal["accent"], 0.42, 0.16)
		_warn_mat = _make_dynamic_mat(_glow_col, 0.22, 0.20, _glow_col, 1.2)

		var root_basis := Basis(Vector3.UP, _yaw_rad).orthonormalized()
		transform = Transform3D(root_basis, _origin)

		# Grounded floor track rails so walls look anchored and industrial.
		var rail_span := _corridor_width + _wall_thickness * 2.2
		for rz in [-_wall_length * 0.34, _wall_length * 0.34]:
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(rail_span, 0.22, 0.52), 0.04),
				under_mat,
				Vector3(0.0, 0.04, rz)
			)
		# Center safe-slit visual guide strip on the floor.
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(_slit_width - 0.18, 0.06, _wall_length * 0.96), 0.02),
			ThemeFactory._mat(_glow_col, 0.35, 0.10, 0.9, 0.38),
			Vector3(0.0, 0.03, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Twin opposing walls.
		_left_wall = _build_wall("LeftCrusherWall", -1.0, body_mat, trim_mat, pad_mat)
		_right_wall = _build_wall("RightCrusherWall", 1.0, body_mat, trim_mat, pad_mat)
		_left_vis = _left_wall.get_node("Visual") as Node3D
		_right_vis = _right_wall.get_node("Visual") as Node3D

		reset_platform()

	func _build_wall(
		wall_name: String,
		side: float,
		body_mat: Material,
		trim_mat: Material,
		pad_mat: Material
	) -> AnimatableBody3D:
		var wb := AnimatableBody3D.new()
		wb.name = wall_name
		wb.sync_to_physics = false
		add_child(wb)

		_add_box_collider(
			wb,
			Vector3(_wall_thickness, _wall_height, _wall_length),
			Vector3(0.0, _wall_height * 0.5, 0.0)
		)

		var vis := Node3D.new()
		vis.name = "Visual"
		wb.add_child(vis)

		# Main heavy body.
		ThemeFactory._add_mesh(
			vis,
			MeshKit.make_beveled_box(Vector3(_wall_thickness, _wall_height, _wall_length), 0.14),
			body_mat,
			Vector3(0.0, _wall_height * 0.5, 0.0)
		)
		# Top & bottom steel caps.
		ThemeFactory._add_mesh(
			vis,
			MeshKit.make_beveled_box(Vector3(_wall_thickness + 0.16, 0.34, _wall_length + 0.14), 0.06),
			trim_mat,
			Vector3(0.0, _wall_height - 0.14, 0.0)
		)
		ThemeFactory._add_mesh(
			vis,
			MeshKit.make_beveled_box(Vector3(_wall_thickness + 0.22, 0.38, _wall_length + 0.18), 0.06),
			trim_mat,
			Vector3(0.0, 0.19, 0.0)
		)
		# Padded/ribbed inner impact face + glowing telegraph bars.
		var face_x := -side * (_wall_thickness * 0.5 + 0.05)
		for i in range(3):
			var fy := _wall_height * (0.24 + float(i) * 0.26)
			ThemeFactory._add_mesh(
				vis,
				MeshKit.make_beveled_box(Vector3(0.14, 0.42, _wall_length * 0.88), 0.04),
				pad_mat if (i == 1) else _warn_mat,
				Vector3(face_x, fy, 0.0)
			)
		return wb

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		_apply_wall_positions(0.0, 0.0)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _apply_wall_positions(close_alpha: float, rumble: float) -> void:
		var open_x := _corridor_width * 0.5 + _wall_thickness * 0.5
		var closed_x := _slit_width * 0.5 + _wall_thickness * 0.5
		var x_pos := lerpf(open_x, closed_x, clampf(close_alpha, 0.0, 1.0))

		if is_instance_valid(_left_wall):
			_left_wall.transform = Transform3D(Basis.IDENTITY, Vector3(-x_pos, 0.0, 0.0))
		if is_instance_valid(_right_wall):
			_right_wall.transform = Transform3D(Basis.IDENTITY, Vector3(x_pos, 0.0, 0.0))

		var jx := sin(_time * 62.0) * rumble
		var jy := cos(_time * 54.0) * rumble * 0.5
		if is_instance_valid(_left_vis):
			_left_vis.position = Vector3(jx, jy, 0.0)
		if is_instance_valid(_right_vis):
			_right_vis.position = Vector3(-jx, jy, 0.0)

	func _physics_process(delta: float) -> void:
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var cyc := fposmod(_time + _phase, _cycle_sec)
		var telegraph_dur := minf(0.50, _cycle_sec * 0.24)
		var open_dur := _cycle_sec * 0.34
		var slam_dur := maxf(0.24, _cycle_sec * 0.13)
		var hold_dur := maxf(0.28, _cycle_sec * 0.14)
		var retract_dur := maxf(0.30, _cycle_sec - open_dur - telegraph_dur - slam_dur - hold_dur)

		var close_alpha := 0.0
		var rumble := 0.0
		var is_slamming := false

		if cyc < open_dur:
			close_alpha = 0.0
			if _warn_mat != null:
				_warn_mat.emission = _glow_col
				_warn_mat.emission_energy_multiplier = 1.1
		elif cyc < open_dur + telegraph_dur:
			# 0.5s rumble & bright amber/red flash telegraph.
			close_alpha = 0.04
			rumble = 0.09
			if _warn_mat != null:
				var fl := 0.5 + 0.5 * sin(_time * 36.0)
				_warn_mat.emission = Color(1.0, 0.18, 0.10).lerp(Color(1.0, 0.78, 0.15), fl)
				_warn_mat.emission_energy_multiplier = 4.2
		elif cyc < open_dur + telegraph_dur + slam_dur:
			var t := (cyc - open_dur - telegraph_dur) / slam_dur
			close_alpha = t * t
			is_slamming = true
			if _warn_mat != null:
				_warn_mat.emission = Color(1.0, 0.12, 0.08)
				_warn_mat.emission_energy_multiplier = 5.2
		elif cyc < open_dur + telegraph_dur + slam_dur + hold_dur:
			close_alpha = 1.0
			is_slamming = (cyc - open_dur - telegraph_dur - slam_dur) < 0.12
			if _warn_mat != null:
				_warn_mat.emission = Color(1.0, 0.25, 0.12)
				_warn_mat.emission_energy_multiplier = 2.6
		else:
			var t := clampf((cyc - open_dur - telegraph_dur - slam_dur - hold_dur) / retract_dur, 0.0, 1.0)
			close_alpha = 1.0 - (t * t * (3.0 - 2.0 * t))
			if _warn_mat != null:
				_warn_mat.emission = _glow_col
				_warn_mat.emission_energy_multiplier = 1.3

		_apply_wall_positions(close_alpha, rumble)

		# Anti-pinning safety bounce: if player is squeezed by closing walls, eject cleanly out & up!
		if not is_slamming or _hit_cooldown > 0.0:
			return
		var player := _resolve_player()
		if player == null:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return
		var local := global_transform.affine_inverse() * p_pos
		if absf(local.z) <= _wall_length * 0.54 and local.y >= -0.3 and local.y <= _wall_height + 0.35:
			var current_half_gap := lerpf(_corridor_width * 0.5, _slit_width * 0.5, close_alpha)
			if absf(local.x) >= maxf(0.45, current_half_gap - 0.55):
				_hit_cooldown = 0.78
				var exit_z_sign := 1.0 if local.z >= 0.0 else -1.0
				var eject_local := Vector3(-signf(local.x) * 0.35, 0.0, exit_z_sign).normalized()
				var eject_world := (global_transform.basis * eject_local).normalized()
				var knock_vel := eject_world * 16.0 + Vector3.UP * 10.5
				_apply_player_knockback(player, knock_vel, p_pos, 0.90, true, self)


static func spawn_closing_walls(
	parent: Node3D,
	origin: Vector3,
	corridor_width: float = 10.0,
	wall_height: float = 4.2,
	wall_length: float = 6.5,
	cycle_sec: float = 3.4,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := ClosingWallsObstacle.new()
	node.name = str(cfg.get("name", "ClosingWalls"))
	parent.add_child(node)
	node.setup(origin, corridor_width, wall_height, wall_length, cycle_sec, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 26. ROTATING MULTI-ARM BRIDGE SPOKES (SPIRAL CAROUSEL)
# ==============================================================================

class SpiralCarouselObstacle extends ExpansionFBase:
	var _origin: Vector3 = Vector3.ZERO
	var _arm_count: int = 4
	var _arm_length: float = 6.5
	var _arm_width: float = 2.6
	var _hub_radius: float = 2.2
	var _speed_rad: float = 0.95
	var _phase: float = 0.0
	var _theme: String = "valhalla"

	var _angle: float = 0.0
	var _rotator: AnimatableBody3D = null

	func setup(
		origin: Vector3,
		arm_count: int,
		arm_length: float,
		speed_rad: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_arm_count = clampi(arm_count, 2, 8)
		_arm_length = maxf(3.0, arm_length)
		_arm_width = clampf(float(cfg.get("arm_width", 2.6)), 1.6, 4.4)
		_hub_radius = clampf(float(cfg.get("hub_radius", 2.2)), 1.4, 3.6)
		_speed_rad = speed_rad if is_finite(speed_rad) else 0.95
		if bool(cfg.get("reverse", false)):
			_speed_rad = -absf(_speed_rad)
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.56, 0.32)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.26, 0.72)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.20, 0.25, 2.0)

		# Grounded central pedestal beneath the rotating hub.
		var pedestal := StaticBody3D.new()
		pedestal.name = "CarouselPedestal"
		pedestal.position = _origin
		add_child(pedestal)

		var ped_h := maxf(4.0, float(cfg.get("pedestal_height", 5.5)))
		ThemeFactory._add_mesh(
			pedestal,
			MeshKit.make_fluted_column(_hub_radius * 0.68, ped_h, 16),
			under_mat,
			Vector3(0.0, -ped_h * 0.5 - 0.32, 0.0)
		)
		ThemeFactory._add_mesh(
			pedestal,
			ThemeFactory._cyl(_hub_radius * 0.95, _hub_radius * 0.85, 0.55, 24),
			trim_mat,
			Vector3(0.0, -0.58, 0.0)
		)
		_add_cyl_collider(pedestal, _hub_radius * 0.68, ped_h, Vector3(0.0, -ped_h * 0.5 - 0.32, 0.0))

		# Single unified rotating AnimatableBody3D for central hub + all bridge spokes.
		_rotator = AnimatableBody3D.new()
		_rotator.name = "CarouselRotator"
		_rotator.sync_to_physics = false
		add_child(_rotator)

		# Central walkable circular hub.
		ThemeFactory._add_mesh(
			_rotator,
			ThemeFactory._cyl(_hub_radius, _hub_radius * 1.04, 0.56, 28),
			body_mat,
			Vector3(0.0, -0.28, 0.0)
		)
		ThemeFactory._add_mesh(
			_rotator,
			MeshKit.make_torus(_hub_radius * 0.98, 0.09, 28, 12),
			glow_mat,
			Vector3(0.0, -0.02, 0.0)
		)
		# Decorative centerpiece spire (non-obstructive thin finial in dead center).
		ThemeFactory._add_mesh(
			_rotator,
			ThemeFactory._cyl(0.28, 0.55, 1.35, 16),
			trim_mat,
			Vector3(0.0, 0.68, 0.0)
		)
		ThemeFactory._add_mesh(
			_rotator,
			ThemeFactory._sphere(0.34, 16, 12),
			glow_mat,
			Vector3(0.0, 1.48, 0.0)
		)
		_add_cyl_collider(_rotator, _hub_radius, 0.56, Vector3(0.0, -0.28, 0.0))

		# Walkable bridge spokes radiating symmetrically.
		var spoke_deck_len := maxf(1.8, _arm_length - _hub_radius * 0.65)
		var spoke_center_r := _hub_radius * 0.65 + spoke_deck_len * 0.5
		var spoke_size := Vector3(_arm_width, 0.52, spoke_deck_len)

		for i in range(_arm_count):
			var a := (TAU * float(i)) / float(_arm_count)
			var spoke_basis := Basis(Vector3.UP, a).orthonormalized()
			var spoke_pos := spoke_basis * Vector3(0.0, -0.26, -spoke_center_r)

			var spoke_holder := Node3D.new()
			spoke_holder.name = "SpokeVisual_%d" % i
			spoke_holder.transform = Transform3D(spoke_basis, spoke_pos)
			_rotator.add_child(spoke_holder)

			var deck_vis := ThemeFactory.make_deck_visual(_theme, spoke_size)
			deck_vis.position = Vector3(0.0, 0.26, 0.0)
			spoke_holder.add_child(deck_vis)

			# Outer end-cap trim accent.
			ThemeFactory._add_mesh(
				spoke_holder,
				MeshKit.make_beveled_box(Vector3(_arm_width + 0.14, 0.20, 0.24), 0.04),
				glow_mat,
				Vector3(0.0, 0.18, -spoke_deck_len * 0.5)
			)

			_add_box_collider(_rotator, spoke_size, spoke_pos, spoke_basis)

		reset_platform()

	func reset_platform() -> void:
		_angle = _phase
		if is_instance_valid(_rotator):
			_rotator.transform = Transform3D(Basis(Vector3.UP, _angle).orthonormalized(), _origin)

	func _is_world_pos_on_carousel(world_pos: Vector3, angle_rad: float) -> bool:
		var rel := world_pos - _origin
		if rel.y < -0.55 or rel.y > 2.35:
			return false
		var horiz := Vector2(rel.x, rel.z)
		var r := horiz.length()
		if r <= _hub_radius + 0.45:
			return true
		if r > _arm_length + 0.45:
			return false
		# Rotate into carousel local space and check each spoke.
		var inv_b := Basis(Vector3.UP, -angle_rad)
		var local := inv_b * rel
		for i in range(_arm_count):
			var a := (TAU * float(i)) / float(_arm_count)
			var sp_local := Basis(Vector3.UP, -a) * local
			if absf(sp_local.x) <= _arm_width * 0.56 and sp_local.z <= 0.2 and sp_local.z >= -(_arm_length + 0.40):
				return true
		return false

	func is_point_safe(world_pos: Vector3) -> bool:
		return _is_world_pos_on_carousel(world_pos, _angle)

	func _physics_process(delta: float) -> void:
		if not is_instance_valid(_rotator):
			return
		var prev_angle := _angle
		var delta_yaw := _speed_rad * delta
		_angle = wrapf(_angle + delta_yaw, -PI, PI)
		_rotator.transform = Transform3D(Basis(Vector3.UP, _angle).orthonormalized(), _origin)

		# Smoothly carry standing players around the hub without Jolt slip.
		var player := _resolve_player()
		if player == null:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return
		if not _is_world_pos_on_carousel(p_pos, prev_angle):
			return

		var rot_step := Basis(Vector3.UP, delta_yaw)
		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				var rel := rb.global_position - _origin
				var rotated := rot_step * rel
				var d_pos := rotated - rel
				rb.sleeping = false
				rb.global_position += Vector3(d_pos.x, 0.0, d_pos.z)
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			var rel := cb.global_position - _origin
			var rotated := rot_step * rel
			var d_pos := rotated - rel
			cb.global_position += Vector3(d_pos.x, 0.0, d_pos.z)


static func spawn_spiral_carousel(
	parent: Node3D,
	origin: Vector3,
	arm_count: int = 4,
	arm_length: float = 6.5,
	speed_rad: float = 0.95,
	theme: String = "valhalla",
	cfg: Dictionary = {}
) -> Node3D:
	var node := SpiralCarouselObstacle.new()
	node.name = str(cfg.get("name", "SpiralCarousel"))
	parent.add_child(node)
	node.setup(origin, arm_count, arm_length, speed_rad, theme, cfg)
	return node


# ==============================================================================
# 27. EXPLODING PROXIMITY MINE / PRESSURE GEYSER
# ==============================================================================

class ProximityGeyserObstacle extends ExpansionFBase:
	enum State { ARMED, TELEGRAPH, ERUPTING, RECHARGE }

	var _origin: Vector3 = Vector3.ZERO
	var _trigger_radius: float = 3.2
	var _blast_up: float = 19.5
	var _telegraph_sec: float = 0.65
	var _erupt_sec: float = 0.55
	var _recharge_sec: float = 3.5
	var _deal_damage: bool = false
	var _theme: String = "tokyo"

	var _state: int = State.ARMED
	var _timer: float = 0.0
	var _blasted_this_cycle: bool = false

	var _dome_vis: Node3D = null
	var _column_vis: Node3D = null
	var _shock_ring: Node3D = null
	var _ring_mat: StandardMaterial3D = null
	var _column_mat: StandardMaterial3D = null
	var _glow_col: Color = Color(1.0, 0.20, 0.74)

	func setup(
		origin: Vector3,
		trigger_radius: float,
		blast_up: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_trigger_radius = maxf(1.4, trigger_radius)
		_blast_up = maxf(10.0, blast_up)
		_telegraph_sec = clampf(float(cfg.get("telegraph_sec", 0.65)), 0.25, 1.5)
		_erupt_sec = clampf(float(cfg.get("erupt_sec", 0.55)), 0.25, 1.5)
		_recharge_sec = maxf(1.0, float(cfg.get("recharge_sec", 3.5)))
		_deal_damage = bool(cfg.get("deal_damage", false))
		_theme = ThemeFactory._norm_theme(theme)

		position = _origin

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.26, 0.72)
		_ring_mat = _make_dynamic_mat(_glow_col, 0.20, 0.20, _glow_col, 1.6)
		_column_mat = _make_dynamic_mat(_glow_col, 0.15, 0.05, _glow_col, 4.5, 0.62)

		# Flush embedded mine housing & trigger perimeter ring.
		ThemeFactory._add_mesh(
			self,
			ThemeFactory._cyl(_trigger_radius * 0.44, _trigger_radius * 0.52, 0.26, 24),
			body_mat,
			Vector3(0.0, 0.05, 0.0)
		)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_torus(_trigger_radius * 0.92, 0.08, 32, 10),
			_ring_mat,
			Vector3(0.0, 0.06, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_torus(_trigger_radius * 0.46, 0.09, 24, 10),
			trim_mat,
			Vector3(0.0, 0.16, 0.0)
		)

		# Swelling central pressure dome (visual only).
		_dome_vis = Node3D.new()
		_dome_vis.name = "PressureDome"
		_dome_vis.position = Vector3(0.0, 0.14, 0.0)
		add_child(_dome_vis)
		ThemeFactory._add_mesh(
			_dome_vis,
			ThemeFactory._sphere(_trigger_radius * 0.30, 20, 14),
			_ring_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3(1.0, 0.55, 1.0)
		)

		# Tall glowing blast column (hidden until eruption).
		_column_vis = Node3D.new()
		_column_vis.name = "BlastColumn"
		_column_vis.visible = false
		add_child(_column_vis)
		var col_h := 10.5
		ThemeFactory._add_mesh(
			_column_vis,
			ThemeFactory._cyl(_trigger_radius * 0.62, _trigger_radius * 0.44, col_h, 24),
			_column_mat,
			Vector3(0.0, col_h * 0.5, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			_column_vis,
			ThemeFactory._cyl(_trigger_radius * 0.28, _trigger_radius * 0.22, col_h * 1.04, 18),
			ThemeFactory._mat(Color(1.0, 0.98, 0.92), 0.10, 0.0, 6.0, 0.78),
			Vector3(0.0, col_h * 0.52, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Expanding shockwave ring.
		_shock_ring = Node3D.new()
		_shock_ring.name = "ShockRing"
		_shock_ring.visible = false
		add_child(_shock_ring)
		ThemeFactory._add_mesh(
			_shock_ring,
			MeshKit.make_torus(_trigger_radius * 0.75, 0.18, 28, 12),
			_column_mat,
			Vector3(0.0, 0.35, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		reset_platform()

	func reset_platform() -> void:
		_state = State.ARMED
		_timer = 0.0
		_blasted_this_cycle = false
		if is_instance_valid(_dome_vis):
			_dome_vis.scale = Vector3.ONE
		if is_instance_valid(_column_vis):
			_column_vis.visible = false
			_column_vis.scale = Vector3.ONE
		if is_instance_valid(_shock_ring):
			_shock_ring.visible = false
			_shock_ring.scale = Vector3.ONE

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _player_in_radius(player: Node3D, radius: float) -> bool:
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return false
		var rel := p_pos - _origin
		var horiz_sq := rel.x * rel.x + rel.z * rel.z
		return horiz_sq <= radius * radius and rel.y >= -1.6 and rel.y <= 3.4

	func _physics_process(delta: float) -> void:
		_timer += delta
		var player := _resolve_player()

		match _state:
			State.ARMED:
				if _ring_mat != null:
					_ring_mat.emission = _glow_col
					_ring_mat.emission_energy_multiplier = 1.35 + 0.45 * sin(_timer * 3.5)
				if is_instance_valid(_dome_vis):
					var s := 1.0 + 0.05 * sin(_timer * 3.5)
					_dome_vis.scale = Vector3(s, s, s)
				if player != null and _player_in_radius(player, _trigger_radius):
					_state = State.TELEGRAPH
					_timer = 0.0
					_blasted_this_cycle = false

			State.TELEGRAPH:
				var t := clampf(_timer / _telegraph_sec, 0.0, 1.0)
				if _ring_mat != null:
					var beep := 0.5 + 0.5 * sin(_timer * 38.0)
					_ring_mat.emission = Color(1.0, 0.10, 0.08).lerp(Color(1.0, 0.85, 0.25), beep)
					_ring_mat.emission_energy_multiplier = 3.5 + 3.5 * beep
				if is_instance_valid(_dome_vis):
					var swell := 1.0 + t * 0.55 + 0.08 * sin(_timer * 42.0)
					_dome_vis.scale = Vector3(swell, swell * (1.0 + t * 0.45), swell)
				if _timer >= _telegraph_sec:
					_state = State.ERUPTING
					_timer = 0.0
					if is_instance_valid(_column_vis):
						_column_vis.visible = true
					if is_instance_valid(_shock_ring):
						_shock_ring.visible = true

			State.ERUPTING:
				var t := clampf(_timer / _erupt_sec, 0.0, 1.0)
				if is_instance_valid(_column_vis):
					var y_s := clampf(t * 4.5, 0.15, 1.15) * (1.0 - t * 0.35)
					var xz_s := maxf(0.15, 1.18 - t * 0.72)
					_column_vis.scale = Vector3(xz_s, maxf(0.1, y_s), xz_s)
				if is_instance_valid(_shock_ring):
					var sr := 1.0 + t * 1.45
					_shock_ring.scale = Vector3(sr, 1.0, sr)
					_shock_ring.position = Vector3(0.0, t * 4.5, 0.0)
				if _column_mat != null:
					_column_mat.albedo_color.a = clampf((1.0 - t) * 0.75, 0.05, 0.75)
				if _ring_mat != null:
					_ring_mat.emission = Color(1.0, 0.95, 0.85)
					_ring_mat.emission_energy_multiplier = lerpf(7.0, 1.5, t)

				# Launch player high into the air during active blast window.
				if not _blasted_this_cycle and t <= 0.45 and player != null and _player_in_radius(player, _trigger_radius * 1.12):
					_blasted_this_cycle = true
					var p_pos := _get_player_pos(player)
					var out_dir := Vector3(p_pos.x - _origin.x, 0.0, p_pos.z - _origin.z)
					if out_dir.length_squared() > 0.04:
						out_dir = out_dir.normalized() * 5.2
					else:
						out_dir = Vector3.ZERO
					var launch_vel := Vector3.UP * _blast_up + out_dir
					_apply_bounce_impulse(player, launch_vel, _origin + Vector3.UP * 0.5, 0.95, _deal_damage, self)

				if _timer >= _erupt_sec:
					_state = State.RECHARGE
					_timer = 0.0
					if is_instance_valid(_column_vis):
						_column_vis.visible = false
					if is_instance_valid(_shock_ring):
						_shock_ring.visible = false
					if is_instance_valid(_dome_vis):
						_dome_vis.scale = Vector3(0.85, 0.65, 0.85)

			State.RECHARGE:
				var t := clampf(_timer / _recharge_sec, 0.0, 1.0)
				if _ring_mat != null:
					_ring_mat.emission = _glow_col
					_ring_mat.emission_energy_multiplier = lerpf(0.25, 1.35, t)
				if is_instance_valid(_dome_vis):
					_dome_vis.scale = Vector3(lerpf(0.85, 1.0, t), lerpf(0.65, 1.0, t), lerpf(0.85, 1.0, t))
				if _timer >= _recharge_sec:
					_state = State.ARMED
					_timer = 0.0


static func spawn_proximity_geyser(
	parent: Node3D,
	origin: Vector3,
	trigger_radius: float = 3.2,
	blast_up: float = 19.5,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := ProximityGeyserObstacle.new()
	node.name = str(cfg.get("name", "ProximityGeyser"))
	parent.add_child(node)
	node.setup(origin, trigger_radius, blast_up, theme, cfg)
	return node


# ==============================================================================
# 28. STAGGERED PINBALL BUMPER SLALOM
# ==============================================================================

class BumperSlalomObstacle extends ExpansionFBase:
	var _origin: Vector3 = Vector3.ZERO
	var _rows: int = 4
	var _corridor_width: float = 9.0
	var _row_spacing: float = 4.2
	var _yaw_rad: float = 0.0
	var _bumper_radius: float = 1.05
	var _bumper_height: float = 1.45
	var _bounce_speed: float = 15.5
	var _bounce_up: float = 5.5
	var _theme: String = "tokyo"

	# Each entry: { "world_pos": Vector3, "vis": Node3D, "mat": StandardMaterial3D, "cooldown": float, "squash": float }
	var _bumpers: Array[Dictionary] = []
	var _glow_col: Color = Color(1.0, 0.20, 0.74)

	func setup(
		origin: Vector3,
		rows: int,
		corridor_width: float,
		row_spacing: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_rows = clampi(rows, 1, 12)
		_corridor_width = maxf(4.0, corridor_width)
		_row_spacing = maxf(2.4, row_spacing)
		_yaw_rad = deg_to_rad(yaw_deg)
		_bumper_radius = clampf(float(cfg.get("bumper_radius", 1.05)), 0.65, 1.8)
		_bumper_height = clampf(float(cfg.get("bumper_height", 1.45)), 0.9, 2.4)
		_bounce_speed = maxf(8.0, float(cfg.get("bounce_speed", 15.5)))
		_bounce_up = maxf(2.0, float(cfg.get("bounce_up", 5.5)))
		_theme = ThemeFactory._norm_theme(theme)

		var gfn: Callable = Callable()
		var gfn_v: Variant = cfg.get("ground_fn", Callable())
		if gfn_v is Callable:
			gfn = gfn_v as Callable

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.55, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.26, 0.70)
		var cap_mat := ThemeFactory._mat(pal["accent"], 0.30, 0.25)

		var root_basis := Basis(Vector3.UP, _yaw_rad).orthonormalized()
		var static_body := StaticBody3D.new()
		static_body.name = "SlalomBumpersBody"
		add_child(static_body)

		_bumpers.clear()
		var idx := 0
		for r in range(_rows):
			var local_z := -float(r) * _row_spacing
			var x_offsets: Array[float] = []
			if r % 2 == 0:
				var half_x := _corridor_width * 0.27
				x_offsets = [-half_x, half_x]
			else:
				var edge_x := _corridor_width * 0.42
				if _corridor_width >= 7.5:
					x_offsets = [-edge_x, 0.0, edge_x]
				else:
					x_offsets = [0.0]

			for lx in x_offsets:
				var world_pos := _origin + root_basis * Vector3(lx, 0.0, local_z)
				world_pos.y = _sample_ground_y(gfn, world_pos.x, world_pos.z, _origin.y)

				# Orthonormalized cylinder collider seated cleanly on ground.
				_add_cyl_collider(
					static_body,
					_bumper_radius,
					_bumper_height,
					world_pos + Vector3(0.0, _bumper_height * 0.5, 0.0)
				)

				# Visual bumper assembly (squash-stretch applied only to this Node3D!).
				var vis := Node3D.new()
				vis.name = "BumperVis_%d" % idx
				vis.position = world_pos
				add_child(vis)

				var ring_mat := _make_dynamic_mat(_glow_col, 0.20, 0.20, _glow_col, 2.0)

				# Grounded heavy base socket extending slightly into terrain.
				ThemeFactory._add_mesh(
					vis,
					ThemeFactory._cyl(_bumper_radius * 0.86, _bumper_radius * 1.04, 0.90, 20),
					under_mat,
					Vector3(0.0, -0.20, 0.0)
				)
				# Core rubberized/neon bumper drum.
				ThemeFactory._add_mesh(
					vis,
					ThemeFactory._cyl(_bumper_radius * 0.96, _bumper_radius * 0.88, _bumper_height * 0.68, 22),
					body_mat,
					Vector3(0.0, _bumper_height * 0.48, 0.0)
				)
				# Glowing high-energy ricochet torus ring.
				ThemeFactory._add_mesh(
					vis,
					MeshKit.make_torus(_bumper_radius * 0.98, 0.16, 24, 12),
					ring_mat,
					Vector3(0.0, _bumper_height * 0.60, 0.0)
				)
				# Crown dome cap.
				ThemeFactory._add_mesh(
					vis,
					ThemeFactory._sphere(_bumper_radius * 0.86, 20, 14),
					cap_mat,
					Vector3(0.0, _bumper_height * 0.84, 0.0),
					Vector3.ZERO,
					Vector3(1.0, 0.46, 1.0)
				)
				ThemeFactory._add_mesh(
					vis,
					MeshKit.make_torus(_bumper_radius * 0.62, 0.07, 18, 10),
					trim_mat,
					Vector3(0.0, _bumper_height * 0.98, 0.0)
				)

				_bumpers.append({
					"world_pos": world_pos,
					"vis": vis,
					"mat": ring_mat,
					"cooldown": 0.0,
					"squash": 0.0,
				})
				idx += 1

		reset_platform()

	func reset_platform() -> void:
		for b in _bumpers:
			b["cooldown"] = 0.0
			b["squash"] = 0.0
			var vis := b["vis"] as Node3D
			if is_instance_valid(vis):
				vis.scale = Vector3.ONE
			var mat := b["mat"] as StandardMaterial3D
			if mat != null:
				mat.emission = _glow_col
				mat.emission_energy_multiplier = 2.0

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		var player := _resolve_player()
		var p_pos := _get_player_pos(player) if player != null else Vector3(INF, INF, INF)
		var has_player := player != null and p_pos.is_finite()
		var hit_r := _bumper_radius + 0.68

		for b in _bumpers:
			var cd := float(b["cooldown"])
			if cd > 0.0:
				cd = maxf(0.0, cd - delta)
				b["cooldown"] = cd

			var sq := float(b["squash"])
			if sq > 0.0:
				sq = maxf(0.0, sq - delta * 3.8)
				b["squash"] = sq
				var vis := b["vis"] as Node3D
				if is_instance_valid(vis):
					var wobble := sin(sq * PI * 2.5) * sq * 0.32
					vis.scale = Vector3(1.0 + wobble, maxf(0.65, 1.0 - wobble * 0.85), 1.0 + wobble)
				var mat := b["mat"] as StandardMaterial3D
				if mat != null:
					mat.emission = _glow_col.lerp(Color(1.0, 1.0, 0.92), sq)
					mat.emission_energy_multiplier = 2.0 + sq * 5.0

			if not has_player or cd > 0.0:
				continue
			var bpos := b["world_pos"] as Vector3
			var rel := p_pos - bpos
			if rel.y < -0.45 or rel.y > _bumper_height + 0.75:
				continue
			var horiz := Vector3(rel.x, 0.0, rel.z)
			if horiz.length_squared() <= hit_r * hit_r:
				b["cooldown"] = 0.38
				b["squash"] = 1.0
				var push_dir := horiz.normalized() if horiz.length_squared() > 1e-4 else Vector3.BACK
				var launch_vel := push_dir * _bounce_speed + Vector3.UP * _bounce_up
				_apply_bounce_impulse(player, launch_vel, bpos + Vector3.UP * (_bumper_height * 0.6), 0.72, false, self)


static func spawn_bumper_slalom(
	parent: Node3D,
	origin: Vector3,
	rows: int = 4,
	corridor_width: float = 9.0,
	row_spacing: float = 4.2,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := BumperSlalomObstacle.new()
	node.name = str(cfg.get("name", "BumperSlalom"))
	parent.add_child(node)
	node.setup(origin, rows, corridor_width, row_spacing, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 29. MOVING LASER / FLAME WALL BARRIER
# ==============================================================================

class MovingLaserWallObstacle extends ExpansionFBase:
	var _start_pos: Vector3 = Vector3.ZERO
	var _end_pos: Vector3 = Vector3(0, 0, -14)
	var _wall_width: float = 10.0
	var _wall_height: float = 3.4
	var _speed: float = 5.5
	var _beam_y: float = 0.95
	var _beam_radius: float = 0.30
	var _pause_sec: float = 0.35
	var _phase: float = 0.0
	var _hit_cooldown_duration: float = 0.85
	var _theme: String = "tokyo"

	var _travel_dist: float = 14.0
	var _travel_dir: Vector3 = Vector3.FORWARD
	var _side_dir: Vector3 = Vector3.RIGHT
	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _flash_timer: float = 0.0
	var _prev_carriage_pos: Vector3 = Vector3.ZERO

	var _carriage: Node3D = null
	var _beam_mat: StandardMaterial3D = null
	var _beam_col: Color = Color(1.0, 0.14, 0.72)

	func setup(
		start_pos: Vector3,
		end_pos: Vector3,
		wall_width: float,
		wall_height: float,
		speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_start_pos = start_pos
		_end_pos = end_pos
		var delta_vec := _end_pos - _start_pos
		_travel_dist = maxf(1.5, delta_vec.length())
		_travel_dir = delta_vec.normalized() if delta_vec.length_squared() > 1e-4 else Vector3.FORWARD
		var flat_dir := Vector3(_travel_dir.x, 0.0, _travel_dir.z)
		if flat_dir.length_squared() < 1e-4:
			flat_dir = Vector3.FORWARD
		else:
			flat_dir = flat_dir.normalized()
		_side_dir = flat_dir.cross(Vector3.UP).normalized()

		_wall_width = maxf(3.0, wall_width)
		_wall_height = maxf(1.8, wall_height)
		_speed = maxf(0.8, absf(speed))
		_beam_y = clampf(float(cfg.get("beam_y", 0.95)), 0.40, _wall_height - 0.35)
		_beam_radius = clampf(float(cfg.get("beam_radius", 0.30)), 0.18, 0.65)
		_pause_sec = clampf(float(cfg.get("pause_sec", 0.35)), 0.0, 1.5)
		_phase = float(cfg.get("phase", 0.0))
		_hit_cooldown_duration = maxf(0.35, float(cfg.get("hit_cooldown", 0.85)))
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_beam_col = _theme_gate_beam_color(_theme, pal)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.55, 0.38)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.25, 0.72)
		_beam_mat = _make_dynamic_mat(_beam_col, 0.12, 0.05, _beam_col, 4.8, 0.84)
		var core_mat := ThemeFactory._mat(Color(1.0, 0.98, 0.94), 0.10, 0.0, 6.5)

		var mid_pos := (_start_pos + _end_pos) * 0.5
		var rail_basis := _orthonormal_basis_from_z(_travel_dir)

		# Twin grounded side emitter rails spanning start_pos -> end_pos.
		var rails_root := Node3D.new()
		rails_root.name = "EmitterRails"
		rails_root.transform = Transform3D(rail_basis, mid_pos)
		add_child(rails_root)

		var half_w := _wall_width * 0.5
		for side in [-1.0, 1.0]:
			var sx: float = float(side) * half_w
			ThemeFactory._add_mesh(
				rails_root,
				MeshKit.make_beveled_box(Vector3(0.46, 0.30, _travel_dist + 1.2), 0.06),
				under_mat,
				Vector3(sx, 0.10, 0.0)
			)
			# Glowing rail strip.
			ThemeFactory._add_mesh(
				rails_root,
				MeshKit.make_beveled_box(Vector3(0.14, 0.34, _travel_dist + 0.8), 0.02),
				ThemeFactory._mat(_beam_col, 0.20, 0.10, 1.8),
				Vector3(sx, 0.12, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)
			# End bumper posts.
			for ez in [-_travel_dist * 0.5 - 0.45, _travel_dist * 0.5 + 0.45]:
				ThemeFactory._add_mesh(
					rails_root,
					MeshKit.make_beveled_box(Vector3(0.76, 1.15, 0.76), 0.08),
					trim_mat,
					Vector3(sx, 0.45, ez)
				)

		# Moving laser carriage with twin emitter pylons + horizontal beam.
		_carriage = Node3D.new()
		_carriage.name = "LaserCarriage"
		_carriage.basis = rail_basis
		add_child(_carriage)

		for side in [-1.0, 1.0]:
			var sx: float = float(side) * half_w
			ThemeFactory._add_mesh(
				_carriage,
				MeshKit.make_beveled_box(Vector3(0.68, _wall_height, 0.74), 0.09),
				body_mat,
				Vector3(sx, _wall_height * 0.5, 0.0)
			)
			ThemeFactory._add_mesh(
				_carriage,
				ThemeFactory._cyl(0.32, 0.38, 0.46, 16),
				trim_mat,
				Vector3(sx - float(side) * 0.36, _beam_y, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)
			ThemeFactory._add_mesh(
				_carriage,
				MeshKit.make_torus(0.36, 0.07, 18, 10),
				_beam_mat,
				Vector3(sx - float(side) * 0.56, _beam_y, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)

		# Horizontal laser / flame barrier beam at _beam_y.
		ThemeFactory._add_mesh(
			_carriage,
			ThemeFactory._cyl(_beam_radius, _beam_radius, _wall_width - 0.6, 20),
			_beam_mat,
			Vector3(0.0, _beam_y, 0.0),
			Vector3(0.0, 0.0, 90.0),
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			_carriage,
			ThemeFactory._cyl(_beam_radius * 0.42, _beam_radius * 0.42, _wall_width - 0.5, 16),
			core_mat,
			Vector3(0.0, _beam_y, 0.0),
			Vector3(0.0, 0.0, 90.0),
			Vector3.ONE,
			false
		)
		# Overhead non-blocking gantry bar if beam is high, or subtle top tie-rod above jump clearance.
		ThemeFactory._add_mesh(
			_carriage,
			ThemeFactory._cyl(0.10, 0.10, _wall_width, 12),
			trim_mat,
			Vector3(0.0, _wall_height - 0.14, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		_flash_timer = 0.0
		_update_carriage()
		if is_instance_valid(_carriage):
			_prev_carriage_pos = _carriage.global_position

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _compute_progress() -> float:
		var leg_time := _travel_dist / _speed
		var half_cycle := leg_time + _pause_sec
		var full_cycle := maxf(0.2, half_cycle * 2.0)
		var cyc := fposmod(_time + _phase, full_cycle)
		var raw_t := 0.0
		if cyc < leg_time:
			raw_t = cyc / leg_time
		elif cyc < half_cycle:
			raw_t = 1.0
		elif cyc < half_cycle + leg_time:
			raw_t = 1.0 - (cyc - half_cycle) / leg_time
		else:
			raw_t = 0.0
		return raw_t * raw_t * (3.0 - 2.0 * raw_t)

	func _update_carriage() -> void:
		if not is_instance_valid(_carriage):
			return
		var t := _compute_progress()
		var pos := _start_pos.lerp(_end_pos, t)
		_carriage.position = pos

	func _physics_process(delta: float) -> void:
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
		if _flash_timer > 0.0:
			_flash_timer = maxf(0.0, _flash_timer - delta)

		var prev_pos := _prev_carriage_pos
		_update_carriage()
		var cur_pos := _carriage.global_position if is_instance_valid(_carriage) else _start_pos
		var move_vel := (cur_pos - prev_pos) / maxf(1e-4, delta)
		_prev_carriage_pos = cur_pos

		if _beam_mat != null:
			if _flash_timer > 0.0:
				_beam_mat.emission = Color(1.0, 1.0, 0.96)
				_beam_mat.emission_energy_multiplier = 8.0
			else:
				_beam_mat.emission = _beam_col
				_beam_mat.emission_energy_multiplier = 4.2 + 1.2 * sin(_time * 16.0)

		var player := _resolve_player()
		if player == null or _hit_cooldown > 0.0:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return

		var beam_center := cur_pos + Vector3(0.0, _beam_y, 0.0)
		var half_span := _side_dir * (_wall_width * 0.5 - 0.25)
		var seg_a := beam_center - half_span
		var seg_b := beam_center + half_span
		var closest := _closest_point_on_segment(p_pos, seg_a, seg_b)
		var dist := p_pos.distance_to(closest)
		if dist <= (_beam_radius + 0.48):
			_hit_cooldown = _hit_cooldown_duration
			_flash_timer = 0.22
			var knock_dir := Vector3(move_vel.x, 0.0, move_vel.z)
			if knock_dir.length_squared() < 0.25:
				knock_dir = Vector3(p_pos.x - closest.x, 0.0, p_pos.z - closest.z)
			if knock_dir.length_squared() < 1e-4:
				knock_dir = _travel_dir
			knock_dir = knock_dir.normalized()
			var knock_vel := knock_dir * 15.5 + Vector3.UP * 8.2
			_apply_player_knockback(player, knock_vel, closest, 0.90, true, self)


static func spawn_moving_laser_wall(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	wall_width: float = 10.0,
	wall_height: float = 3.4,
	speed: float = 5.5,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := MovingLaserWallObstacle.new()
	node.name = str(cfg.get("name", "MovingLaserWall"))
	parent.add_child(node)
	node.setup(start_pos, end_pos, wall_width, wall_height, speed, theme, cfg)
	return node


# ==============================================================================
# 30. GIANT TIPPING BUCKET / SPLASH WAVE
# ==============================================================================

class TippingBucketObstacle extends ExpansionFBase:
	var _origin: Vector3 = Vector3.ZERO
	var _push_dir: Vector3 = Vector3(0, 0, 1)
	var _wave_length: float = 16.0
	var _wave_width: float = 5.6
	var _wave_height: float = 2.2
	var _interval: float = 4.5
	var _pivot_height: float = 5.2
	var _push_force: float = 22.0
	var _phase: float = 0.0
	var _theme: String = "mustard_heaven"

	var _time: float = 0.0
	var _wave_active: bool = false
	var _wave_progress: float = 0.0
	var _wave_duration: float = 1.65
	var _last_cycle_idx: int = -1

	var _bucket_pivot: Node3D = null
	var _liquid_fill: Node3D = null
	var _wave_node: Node3D = null
	var _rim_mat: StandardMaterial3D = null
	var _wave_mat: StandardMaterial3D = null
	var _liquid_col: Color = Color(1.0, 0.84, 0.16)

	func setup(
		origin: Vector3,
		push_dir: Vector3,
		wave_length: float,
		interval: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		var pd := Vector3(push_dir.x, 0.0, push_dir.z)
		_push_dir = pd.normalized() if pd.length_squared() > 1e-4 else Vector3.BACK
		_wave_length = maxf(6.0, wave_length)
		_wave_width = clampf(float(cfg.get("wave_width", 5.6)), 3.0, 11.0)
		_wave_height = clampf(float(cfg.get("wave_height", 2.2)), 1.2, 4.0)
		_interval = maxf(2.4, interval)
		_pivot_height = clampf(float(cfg.get("pivot_height", 5.2)), 3.2, 9.0)
		_push_force = maxf(10.0, float(cfg.get("push_force", 22.0)))
		_wave_duration = clampf(float(cfg.get("wave_duration", 1.65)), 0.8, _interval * 0.65)
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_liquid_col = pal["accent"] if _theme != "mustard_heaven" else Color(1.0, 0.84, 0.14)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.28)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.68)
		_rim_mat = _make_dynamic_mat(pal["glow"], 0.24, 0.25, pal["glow"], 1.2)
		_wave_mat = _make_dynamic_mat(_liquid_col, 0.18, 0.08, _liquid_col, 1.35, 0.68)

		# Orient obstacle so local +Z points along _push_dir!
		var root_basis := _orthonormal_basis_from_z(_push_dir)
		transform = Transform3D(root_basis, _origin)

		# Twin grounded stilts supporting the bucket axle.
		var stilts_body := StaticBody3D.new()
		stilts_body.name = "BucketStilts"
		add_child(stilts_body)

		var stilt_x := 2.45
		var stilt_h := _pivot_height + 1.8
		for side in [-1.0, 1.0]:
			var sx: float = float(side) * stilt_x
			ThemeFactory._add_mesh(
				stilts_body,
				MeshKit.make_beveled_box(Vector3(0.58, stilt_h, 0.68), 0.08),
				under_mat,
				Vector3(sx, _pivot_height * 0.5 - 0.6, 0.0)
			)
			ThemeFactory._add_mesh(
				stilts_body,
				MeshKit.make_beveled_box(Vector3(1.15, 0.55, 1.25), 0.10),
				trim_mat,
				Vector3(sx, 0.20, 0.0)
			)
			_add_box_collider(
				stilts_body,
				Vector3(0.58, stilt_h, 0.68),
				Vector3(sx, _pivot_height * 0.5 - 0.6, 0.0)
			)

		# Axle rod between stilts.
		ThemeFactory._add_mesh(
			self,
			ThemeFactory._cyl(0.24, 0.24, stilt_x * 2.0 + 0.8, 16),
			trim_mat,
			Vector3(0.0, _pivot_height, 0.0),
			Vector3(0.0, 0.0, 90.0)
		)

		# Pivoting giant ornate barrel / cauldron / mustard-vat.
		_bucket_pivot = Node3D.new()
		_bucket_pivot.name = "BucketPivot"
		_bucket_pivot.position = Vector3(0.0, _pivot_height, 0.0)
		add_child(_bucket_pivot)

		var vat_r_top := 1.85
		var vat_r_bot := 1.38
		var vat_h := 2.65
		ThemeFactory._add_mesh(
			_bucket_pivot,
			ThemeFactory._cyl(vat_r_top, vat_r_bot, vat_h, 24),
			body_mat,
			Vector3(0.0, 0.35, 0.0)
		)
		# Ornate metal barrel hoops.
		for hy in [-0.45, 0.35, 1.25]:
			var hr := lerpf(vat_r_bot, vat_r_top, (hy + 0.95) / vat_h)
			ThemeFactory._add_mesh(
				_bucket_pivot,
				MeshKit.make_torus(hr + 0.05, 0.09, 24, 10),
				trim_mat,
				Vector3(0.0, hy, 0.0)
			)
		# Glowing warning rim lip.
		ThemeFactory._add_mesh(
			_bucket_pivot,
			MeshKit.make_torus(vat_r_top + 0.04, 0.11, 24, 12),
			_rim_mat,
			Vector3(0.0, 1.65, 0.0)
		)
		# Liquid fill disc inside vat.
		_liquid_fill = Node3D.new()
		_liquid_fill.name = "LiquidFill"
		_bucket_pivot.add_child(_liquid_fill)
		ThemeFactory._add_mesh(
			_liquid_fill,
			ThemeFactory._cyl(vat_r_top * 0.90, vat_r_top * 0.90, 0.16, 22),
			_wave_mat,
			Vector3.ZERO,
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Visible rushing translucent splash wave moving along local +Z.
		_wave_node = Node3D.new()
		_wave_node.name = "SplashWave"
		_wave_node.visible = false
		add_child(_wave_node)

		ThemeFactory._add_mesh(
			_wave_node,
			MeshKit.make_beveled_box(Vector3(_wave_width, _wave_height, 2.4), 0.38),
			_wave_mat,
			Vector3(0.0, _wave_height * 0.5, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		# Curling crest cylinder & foam beads on top front of the wave.
		var foam_mat := ThemeFactory._mat(_liquid_col.lerp(Color.WHITE, 0.55), 0.25, 0.0, 1.8, 0.82)
		ThemeFactory._add_mesh(
			_wave_node,
			ThemeFactory._cyl(0.55, 0.55, _wave_width * 0.98, 18),
			foam_mat,
			Vector3(0.0, _wave_height * 0.92, 0.82),
			Vector3(0.0, 0.0, 90.0),
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			_wave_node,
			ThemeFactory._cyl(0.38, 0.38, _wave_width * 0.92, 16),
			foam_mat,
			Vector3(0.0, 0.35, 1.18),
			Vector3(0.0, 0.0, 90.0),
			Vector3.ONE,
			false
		)

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		_wave_active = false
		_wave_progress = 0.0
		_last_cycle_idx = -1
		if is_instance_valid(_bucket_pivot):
			_bucket_pivot.rotation.x = deg_to_rad(-10.0)
		if is_instance_valid(_wave_node):
			_wave_node.visible = false

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		_time += delta
		var total_t := _time + _phase
		var cycle_idx := int(floor(total_t / _interval))
		var cyc := fposmod(total_t, _interval)

		var warn_dur := minf(0.60, _interval * 0.22)
		var fill_dur := _interval * 0.56
		var dump_dur := minf(0.55, _interval * 0.16)
		var reset_dur := maxf(0.35, _interval - fill_dur - warn_dur - dump_dur)

		var pitch_deg := -10.0
		var fill_y := 0.55
		var warn_energy := 1.1

		if cyc < fill_dur:
			var t := cyc / fill_dur
			pitch_deg = lerpf(-10.0, 34.0, t)
			fill_y = lerpf(0.35, 1.48, t)
			warn_energy = lerpf(0.9, 1.8, t)
		elif cyc < fill_dur + warn_dur:
			# 0.6s warning pause at the brink with shudder & bright glow.
			var shudder := sin(_time * 44.0) * 2.4
			pitch_deg = 36.0 + shudder
			fill_y = 1.54
			warn_energy = 4.6 + 2.0 * sin(_time * 32.0)
		elif cyc < fill_dur + warn_dur + dump_dur:
			var t := (cyc - fill_dur - warn_dur) / dump_dur
			pitch_deg = lerpf(36.0, 108.0, t * t)
			fill_y = lerpf(1.54, 0.20, t)
			warn_energy = 3.2
			if _last_cycle_idx != cycle_idx:
				_last_cycle_idx = cycle_idx
				_wave_active = true
				_wave_progress = 0.0
				if is_instance_valid(_wave_node):
					_wave_node.visible = true
		else:
			var t := clampf((cyc - fill_dur - warn_dur - dump_dur) / reset_dur, 0.0, 1.0)
			var smooth := t * t * (3.0 - 2.0 * t)
			pitch_deg = lerpf(108.0, -10.0, smooth)
			fill_y = 0.25
			warn_energy = 0.9

		if is_instance_valid(_bucket_pivot):
			# Positive rotation around +X tips the top (+Y) of the vat forward toward +Z (_push_dir)!
			_bucket_pivot.rotation.x = deg_to_rad(pitch_deg)
		if is_instance_valid(_liquid_fill):
			_liquid_fill.position = Vector3(0.0, fill_y, 0.0)
		if _rim_mat != null:
			_rim_mat.emission_energy_multiplier = warn_energy

		# Advance rushing splash wave down _wave_length along local +Z (_push_dir).
		if not _wave_active:
			return
		_wave_progress += delta / _wave_duration
		if _wave_progress >= 1.0:
			_wave_active = false
			if is_instance_valid(_wave_node):
				_wave_node.visible = false
			return

		var wave_z := lerpf(1.4, _wave_length, _wave_progress)
		var fade := 1.0 - maxf(0.0, (_wave_progress - 0.72) / 0.28)
		if is_instance_valid(_wave_node):
			_wave_node.position = Vector3(0.0, 0.0, wave_z)
			_wave_node.scale = Vector3(1.0 + _wave_progress * 0.22, maxf(0.35, fade), 1.0)
		if _wave_mat != null:
			_wave_mat.albedo_color.a = 0.68 * fade

		# Shove un-grabbed players caught in the splash wave along _push_dir.
		var player := _resolve_player()
		if player == null:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return
		var local := global_transform.affine_inverse() * p_pos
		var cur_half_w := _wave_width * 0.5 * (1.0 + _wave_progress * 0.22) + 0.45
		if (
			absf(local.x) <= cur_half_w
			and absf(local.z - wave_z) <= 2.15
			and local.y >= -0.6
			and local.y <= _wave_height + 0.85
		):
			var grabbed := _is_player_grabbing_or_bracing(player)
			var force_mult := 0.15 if grabbed else 1.0
			var accel := _push_dir * (_push_force * force_mult) + Vector3.UP * (3.5 * force_mult)
			var bodies := _get_active_bodies(player)
			if not bodies.is_empty():
				for rb in bodies:
					rb.sleeping = false
					rb.linear_velocity += accel * delta
			elif player is CharacterBody3D:
				var cb := player as CharacterBody3D
				cb.velocity += accel * delta
			elif player is RigidBody3D:
				var rb_single := player as RigidBody3D
				rb_single.sleeping = false
				rb_single.linear_velocity += accel * delta


static func spawn_tipping_bucket(
	parent: Node3D,
	origin: Vector3,
	push_dir: Vector3 = Vector3(0, 0, 1),
	wave_length: float = 16.0,
	interval: float = 4.5,
	theme: String = "mustard_heaven",
	cfg: Dictionary = {}
) -> Node3D:
	var node := TippingBucketObstacle.new()
	node.name = str(cfg.get("name", "TippingBucket"))
	parent.add_child(node)
	node.setup(origin, push_dir, wave_length, interval, theme, cfg)
	return node
