extends RefCounted

## Obstacle Expansion A + World Physics Modifiers (Godot 4.6.1-stable, Jolt-Safe).
## Provides 4 high-poly themed dynamic obstacles + 2 world physics modifiers:
##   1. spawn_sweeper_bar        - Wipeout rotating padded boom on grounded motor pedestal
##   2. spawn_wrecking_ball      - Giant themed swinging pendulum with moving ground-shadow disc
##   3. spawn_boulder_chute      - Grounded dispenser gate with 0.6s telegraph & pooled rolling boulders
##   4. spawn_wind_gust_zone     - CALM -> TELEGRAPH -> GUST crosswind with grab/brace counterplay
##   5. apply_world_gravity_scale- Level-wide Area3D gravity override volume
##   6. spawn_ice_slide_zone     - True low-friction (0.02) beveled ice/obsidian slide deck with chevrons
##
## Every spawned obstacle Node3D extends ObstacleNodeBase and supports:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool

const AdvancedKit = preload("res://scenes/levels/advanced_obstacle_kit.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# Shared Base Class & Jolt-Safe Player Helpers
# ==============================================================================

class ExpansionObstacleBase extends AdvancedKit.ObstacleNodeBase:
	func _resolve_player() -> Node3D:
		if is_instance_valid(_player):
			return _player
		if not is_inside_tree():
			return null
		var tree := get_tree()
		if tree == null:
			return null
		for grp in ["players", "player"]:
			var nodes := tree.get_nodes_in_group(grp)
			for n in nodes:
				if n is Node3D and is_instance_valid(n):
					_player = n as Node3D
					return _player
		return null

	static func _get_player_pos(player: Node3D) -> Vector3:
		var torso := _get_torso(player)
		if torso != null:
			return torso.global_position
		if is_instance_valid(player):
			return player.global_position
		return Vector3(INF, INF, INF)

	static func _apply_player_knockback(
		player: Node3D,
		knock_vel: Vector3,
		impact_pos: Vector3,
		crunch_strength: float = 0.85,
		deal_damage: bool = true,
		tree_node: Node = null
	) -> void:
		if not is_instance_valid(player) or not knock_vel.is_finite():
			return
		var clamped_vel := knock_vel
		if clamped_vel.length() > 36.0:
			clamped_vel = clamped_vel.normalized() * 36.0

		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				rb.linear_velocity = rb.linear_velocity * 0.22 + clamped_vel
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			cb.velocity = cb.velocity * 0.22 + clamped_vel
		elif player is RigidBody3D:
			var rb_single := player as RigidBody3D
			rb_single.sleeping = false
			rb_single.linear_velocity = rb_single.linear_velocity * 0.22 + clamped_vel

		if deal_damage and player.has_method("take_hazard_damage"):
			player.call("take_hazard_damage", "moving_obstacle")
		if player.has_method("trigger_impact_crunch"):
			player.call("trigger_impact_crunch", impact_pos, crunch_strength)
		if is_instance_valid(tree_node):
			var am := tree_node.get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_patrol_bonk"):
				am.call("play_patrol_bonk")

	static func _is_player_grabbing_or_bracing(player: Node3D) -> bool:
		if not is_instance_valid(player):
			return false
		var grabbing_prop: Variant = player.get("is_grabbing")
		if grabbing_prop is bool and grabbing_prop:
			return true
		if player.has_method("is_foot_grab_locked") and bool(player.call("is_foot_grab_locked")):
			return true
		var bracing_prop: Variant = player.get("is_bracing")
		if bracing_prop is bool and bracing_prop:
			return true
		var priv_bracing: Variant = player.get("_is_bracing")
		if priv_bracing is bool and priv_bracing:
			return true
		if player.has_method("get_hud_state"):
			var hud: Variant = player.call("get_hud_state")
			if hud is Dictionary and bool((hud as Dictionary).get("is_bracing", false)):
				return true
		return false

	static func _sample_ground_y(ground_fn: Callable, x: float, z: float, fallback_y: float) -> float:
		if ground_fn.is_valid():
			var gy: Variant = ground_fn.call(x, z)
			if (gy is float or gy is int) and is_finite(float(gy)):
				return float(gy)
		return fallback_y

	static func _orthonormal_basis_from_z(z_dir: Vector3) -> Basis:
		var z := z_dir
		if not z.is_finite() or z.length_squared() < 1e-6:
			z = Vector3.FORWARD
		else:
			z = z.normalized()
		var up_ref := Vector3.UP
		if absf(z.dot(up_ref)) > 0.96:
			up_ref = Vector3.RIGHT
		var x := up_ref.cross(z).normalized()
		var y := z.cross(x).normalized()
		return Basis(x, y, z).orthonormalized()


# ==============================================================================
# 1. WIPEOUT SWEEPER BAR
# ==============================================================================

class SweeperBarObstacle extends ExpansionObstacleBase:
	var _origin: Vector3 = Vector3.ZERO
	var _bar_length: float = 9.0
	var _speed_rad: float = 1.65
	var _height_offset: float = 0.85
	var _dual_arms: bool = true
	var _arm_radius: float = 0.34
	var _knock_speed: float = 16.5
	var _hit_cooldown_duration: float = 0.85
	var _phase: float = 0.0
	var _theme: String = "knoll"

	var _angle: float = 0.0
	var _time: float = 0.0
	var _hit_cooldown: float = 0.0

	var _arm_body: AnimatableBody3D = null
	var _beacon_mat: StandardMaterial3D = null
	var _cap_mat: StandardMaterial3D = null
	var _glow_col: Color = Color(1.0, 0.78, 0.22)

	func setup(
		origin: Vector3,
		bar_length: float,
		speed_rad: float,
		height_offset: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_bar_length = maxf(2.4, bar_length)
		_speed_rad = speed_rad if is_finite(speed_rad) else 1.65
		if bool(cfg.get("reverse", false)):
			_speed_rad = -absf(_speed_rad)
		_height_offset = maxf(0.35, height_offset)
		_dual_arms = bool(cfg.get("dual_arms", true))
		_arm_radius = clampf(float(cfg.get("arm_radius", 0.34)), 0.20, 0.60)
		_knock_speed = maxf(6.0, float(cfg.get("knock_speed", 16.5)))
		_hit_cooldown_duration = maxf(0.30, float(cfg.get("hit_cooldown", 0.85)))
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.60, 0.30)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.65)
		var pad_bright := ThemeFactory._mat(pal["accent"], 0.42, 0.12)
		var pad_dark := ThemeFactory._mat(Color(0.14, 0.15, 0.18), 0.55, 0.20)
		_beacon_mat = _make_dynamic_mat(Color(1.0, 0.52, 0.10), 0.18, 0.10, Color(1.0, 0.45, 0.08), 1.8)
		_cap_mat = _make_dynamic_mat(_glow_col, 0.20, 0.25, _glow_col, 1.5)

		# 1. Grounded sculpted central motor pedestal (-2.5m embed so never floats)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var base_ground_y := _origin.y
		if ground_fn is Callable and (ground_fn as Callable).is_valid():
			base_ground_y = minf(_origin.y, _sample_ground_y(ground_fn as Callable, _origin.x, _origin.z, _origin.y))
		var ped_bottom_local_y := (base_ground_y - 2.5) - _origin.y
		var ped_top_local_y := _height_offset + _arm_radius + 0.35
		var ped_height := maxf(2.8, ped_top_local_y - ped_bottom_local_y)
		var ped_center_y := (ped_bottom_local_y + ped_top_local_y) * 0.5

		var ped_root := Node3D.new()
		ped_root.name = "MotorPedestal"
		add_child(ped_root)

		# Deep anchor footing column
		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_fluted_column(0.84, ped_height, 12, 24),
			under_mat,
			Vector3(0.0, ped_center_y, 0.0)
		)
		# Armored motor housing collar at surface
		ThemeFactory._add_mesh(
			ped_root,
			ThemeFactory._cyl(0.92, 1.06, 0.55, 18),
			body_mat,
			Vector3(0.0, 0.22, 0.0)
		)
		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_torus(0.94, 0.09, 24, 10),
			trim_mat,
			Vector3(0.0, 0.48, 0.0)
		)
		# Turret cap + glowing warning beacon on top
		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_ornate_dome(0.74, 0.34, 8, 18),
			trim_mat,
			Vector3(0.0, ped_top_local_y, 0.0)
		)
		ThemeFactory._add_mesh(
			ped_root,
			ThemeFactory._sphere(0.28, 16, 10),
			_beacon_mat,
			Vector3(0.0, ped_top_local_y + 0.42, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Static collider for central pedestal so player cannot clip through the motor hub
		var hub_body := StaticBody3D.new()
		hub_body.name = "MotorHubCollider"
		hub_body.collision_layer = 1
		hub_body.collision_mask = 0
		add_child(hub_body)
		var hub_col := CollisionShape3D.new()
		var hub_cyl := CylinderShape3D.new()
		hub_cyl.radius = 0.88
		hub_cyl.height = maxf(1.2, ped_top_local_y + 0.6)
		hub_col.shape = hub_cyl
		hub_col.position = Vector3(0.0, ped_top_local_y * 0.5, 0.0)
		hub_body.add_child(hub_col)

		# 2. Rotating padded boom arm (AnimatableBody3D, Jolt-safe orthonormal transform)
		_arm_body = AnimatableBody3D.new()
		_arm_body.name = "SweeperBoom"
		_arm_body.sync_to_physics = false
		_arm_body.collision_layer = 1
		_arm_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.12
		pmat.bounce = 0.25
		_arm_body.physics_material_override = pmat
		add_child(_arm_body)

		var total_span := _bar_length if _dual_arms else (_bar_length * 0.55)
		var arm_center_x := 0.0 if _dual_arms else (total_span * 0.5)

		var col := CollisionShape3D.new()
		col.name = "BoomCollider"
		var box := BoxShape3D.new()
		box.size = Vector3(total_span, _arm_radius * 2.0, _arm_radius * 2.0)
		col.shape = box
		col.position = Vector3(arm_center_x, 0.0, 0.0)
		_arm_body.add_child(col)

		# Central rotating hub ring
		ThemeFactory._add_mesh(
			_arm_body,
			ThemeFactory._cyl(0.84, 0.84, _arm_radius * 2.2, 18),
			trim_mat,
			Vector3.ZERO
		)

		# Striped padded boom segments along X
		var seg_count := maxi(4, int(round(total_span / 0.9)))
		var seg_len := total_span / float(seg_count)
		var start_x := arm_center_x - total_span * 0.5
		for i in range(seg_count):
			var cx := start_x + (float(i) + 0.5) * seg_len
			var smat: Material = pad_bright if (i % 2 == 0) else pad_dark
			ThemeFactory._add_mesh(
				_arm_body,
				ThemeFactory._cyl(_arm_radius, _arm_radius, seg_len * 0.96, 18),
				smat,
				Vector3(cx, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)

		# Glowing end caps + rings
		var end_xs: Array[float] = []
		if _dual_arms:
			end_xs = [-total_span * 0.5, total_span * 0.5]
		else:
			end_xs = [total_span]
		for ex in end_xs:
			ThemeFactory._add_mesh(
				_arm_body,
				ThemeFactory._sphere(_arm_radius * 1.12, 16, 10),
				_cap_mat,
				Vector3(ex, 0.0, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)
			ThemeFactory._add_mesh(
				_arm_body,
				MeshKit.make_torus(_arm_radius * 1.05, 0.055, 18, 10),
				trim_mat,
				Vector3(ex - signf(ex) * 0.22, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)

		reset_platform()

	func _apply_arm_transform() -> void:
		if not is_instance_valid(_arm_body):
			return
		var basis := Basis(Vector3.UP, _angle).orthonormalized()
		_arm_body.transform = Transform3D(basis, Vector3(0.0, _height_offset, 0.0))

	func reset_platform() -> void:
		_time = 0.0
		_angle = _phase
		_hit_cooldown = 0.0
		if is_inside_tree():
			global_transform = Transform3D(Basis.IDENTITY, _origin)
		else:
			transform = Transform3D(Basis.IDENTITY, _origin)
		_apply_arm_transform()

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_arm_body):
			return
		_time += delta
		_angle = wrapf(_angle + _speed_rad * delta, -PI, PI)
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		_apply_arm_transform()

		# Pulse warning beacon
		if _beacon_mat != null:
			var pulse := 0.5 + 0.5 * sin(_time * 8.5)
			_beacon_mat.emission_energy_multiplier = lerpf(0.9, 3.0, pulse)

		var player := _resolve_player()
		if _hit_cooldown > 0.0 or player == null or not _is_climbing(player):
			return

		var ppos := _get_player_pos(player)
		if not ppos.is_finite():
			return

		var bar_world_y := _origin.y + _height_offset
		if absf(ppos.y - bar_world_y) > _arm_radius + 0.88:
			return

		# Check distance to rotating horizontal segment in XZ
		var arm_dir := _arm_body.global_transform.basis.x
		arm_dir.y = 0.0
		if arm_dir.length_squared() < 1e-6:
			arm_dir = Vector3.RIGHT
		else:
			arm_dir = arm_dir.normalized()

		var total_span := _bar_length if _dual_arms else (_bar_length * 0.55)
		var min_t := -total_span * 0.5 if _dual_arms else 0.35
		var max_t := total_span * 0.5 if _dual_arms else total_span

		var rel := ppos - _origin
		var rel_xz := Vector3(rel.x, 0.0, rel.z)
		var proj := rel_xz.dot(arm_dir)
		if proj < min_t - 0.55 or proj > max_t + 0.55:
			return

		var clamped_proj := clampf(proj, min_t, max_t)
		var closest_xz := arm_dir * clamped_proj
		var perp_dist := (rel_xz - closest_xz).length()
		if perp_dist <= _arm_radius + 0.72:
			_hit_cooldown = _hit_cooldown_duration
			var radial_dir := arm_dir if clamped_proj >= 0.0 else -arm_dir
			# Tangential sweep direction: rotation around +Y moves radial_dir toward Vector3.UP.cross(radial_dir) * sign(speed)
			var spin_sign := 1.0 if _speed_rad >= 0.0 else -1.0
			var tangent := Vector3.UP.cross(radial_dir).normalized() * spin_sign
			var knock_dir := (tangent * 0.82 + radial_dir * 0.28 + Vector3(0.0, 0.42, 0.0)).normalized()
			var tip_factor := clampf(absf(clamped_proj) / maxf(1.0, max_t), 0.55, 1.15)
			var knock_vel := knock_dir * (_knock_speed * tip_factor)
			var impact_world := Vector3(_origin.x + closest_xz.x, bar_world_y, _origin.z + closest_xz.z)
			_apply_player_knockback(player, knock_vel, impact_world, 0.88, true, self)


static func spawn_sweeper_bar(
	parent: Node3D,
	origin: Vector3,
	bar_length: float = 9.0,
	speed_rad: float = 1.65,
	height_offset: float = 0.85,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	var node := SweeperBarObstacle.new()
	node.name = str(cfg.get("name", "SweeperBar"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, bar_length, speed_rad, height_offset, theme, cfg)
	return node


# ==============================================================================
# 2. GIANT SWINGING WRECKING BALL / TEMPLE BELL / MJOLNIR PENDULUM
# ==============================================================================

class WreckingBallObstacle extends ExpansionObstacleBase:
	var _pivot_pos: Vector3 = Vector3.ZERO
	var _rope_length: float = 9.5
	var _swing_axis: Vector3 = Vector3.RIGHT
	var _max_angle_rad: float = deg_to_rad(48.0)
	var _speed: float = 1.55
	var _head_radius: float = 1.35
	var _knock_speed: float = 18.5
	var _hit_cooldown_duration: float = 0.90
	var _phase: float = 0.0
	var _theme: String = "great_wall"
	var _ground_fn: Callable = Callable()
	var _fallback_ground_y: float = 0.0

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _prev_head_pos: Vector3 = Vector3.ZERO

	var _swing_pivot: Node3D = null
	var _head_body: AnimatableBody3D = null
	var _shadow_disc: Node3D = null
	var _shadow_ring_mat: StandardMaterial3D = null

	func setup(
		pivot_pos: Vector3,
		rope_length: float,
		swing_axis: Vector3,
		max_angle_deg: float,
		speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_pivot_pos = pivot_pos
		_rope_length = maxf(3.0, rope_length)
		if swing_axis.is_finite() and swing_axis.length_squared() > 1e-6:
			_swing_axis = swing_axis.normalized()
		else:
			_swing_axis = Vector3.RIGHT
		_max_angle_rad = deg_to_rad(clampf(max_angle_deg, 10.0, 80.0))
		_speed = maxf(0.25, speed)
		_head_radius = clampf(float(cfg.get("head_radius", 1.35)), 0.70, 2.50)
		_knock_speed = maxf(7.0, float(cfg.get("knock_speed", 18.5)))
		_hit_cooldown_duration = maxf(0.35, float(cfg.get("hit_cooldown", 0.90)))
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		var gfn: Variant = cfg.get("ground_fn", Callable())
		if gfn is Callable and (gfn as Callable).is_valid():
			_ground_fn = gfn as Callable
		_fallback_ground_y = float(cfg.get("ground_y", _pivot_pos.y - _rope_length - _head_radius - 0.55))

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.25, 0.72)
		var chain_mat := ThemeFactory._mat(Color(0.34, 0.32, 0.30), 0.36, 0.80)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.20, 0.20, 1.8)

		# 1. Overhead grounded arched gantry OR ceiling anchor
		var no_gantry := bool(cfg.get("no_gantry", false))
		var gantry_root := Node3D.new()
		gantry_root.name = "PendulumGantry"
		add_child(gantry_root)

		# Orient gantry span perpendicular to swing plane (along swing_axis)
		var axis_xz := Vector3(_swing_axis.x, 0.0, _swing_axis.z)
		if axis_xz.length_squared() < 1e-4:
			axis_xz = Vector3.RIGHT
		else:
			axis_xz = axis_xz.normalized()
		var gantry_z := Vector3.UP.cross(axis_xz).normalized()
		gantry_root.transform = Transform3D(Basis(axis_xz, Vector3.UP, gantry_z).orthonormalized(), Vector3.ZERO)

		if no_gantry:
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_beveled_box(Vector3(1.8, 0.45, 1.8), 0.08),
				under_mat,
				Vector3(0.0, 0.32, 0.0)
			)
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_torus(0.55, 0.12, 20, 10),
				trim_mat,
				Vector3(0.0, 0.05, 0.0),
				Vector3(90.0, 0.0, 0.0)
			)
		else:
			var half_span := maxf(3.8, _head_radius * 2.4 + 2.2)
			var left_world := _pivot_pos - axis_xz * half_span
			var right_world := _pivot_pos + axis_xz * half_span
			var left_gy := _sample_ground_y(_ground_fn, left_world.x, left_world.z, _fallback_ground_y)
			var right_gy := _sample_ground_y(_ground_fn, right_world.x, right_world.z, _fallback_ground_y)
			var min_gy := minf(left_gy, right_gy)
			var col_bot_local_y := (min_gy - 2.6) - _pivot_pos.y
			var col_top_local_y := 0.85
			var col_h := maxf(4.0, col_top_local_y - col_bot_local_y)
			var col_cy := (col_bot_local_y + col_top_local_y) * 0.5

			for sx in [-1.0, 1.0]:
				ThemeFactory._add_mesh(
					gantry_root,
					MeshKit.make_fluted_column(0.52, col_h, 12, 24),
					under_mat,
					Vector3(sx * half_span, col_cy, 0.0)
				)
				ThemeFactory._add_mesh(
					gantry_root,
					MeshKit.make_beveled_box(Vector3(1.15, 0.42, 1.15), 0.07),
					trim_mat,
					Vector3(sx * half_span, col_top_local_y, 0.0)
				)
			# Arched overhead beam
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_curved_arch(half_span * 2.0, 1.35, 0.55, 0.72, 18),
				body_mat,
				Vector3(0.0, col_top_local_y - 0.15, 0.0)
			)
			ThemeFactory._add_mesh(
				gantry_root,
				MeshKit.make_beveled_box(Vector3(half_span * 2.18, 0.52, 0.88), 0.08),
				trim_mat,
				Vector3(0.0, 0.36, 0.0)
			)
			# Pivot axle drum
			ThemeFactory._add_mesh(
				gantry_root,
				ThemeFactory._cyl(0.44, 0.44, 1.15, 16),
				chain_mat,
				Vector3.ZERO,
				Vector3(0.0, 0.0, 90.0)
			)

		# 2. Swinging arm + segmented chain + themed heavy head
		_swing_pivot = Node3D.new()
		_swing_pivot.name = "SwingPivot"
		add_child(_swing_pivot)

		var chain_len := maxf(1.0, _rope_length - _head_radius * 0.75)
		var link_step := 0.44
		var link_count := maxi(4, int(round(chain_len / link_step)))
		var actual_step := chain_len / float(link_count)
		var link_mesh := MeshKit.make_torus(0.20, 0.055, 14, 8)
		for i in range(link_count):
			var ly := -(float(i) + 0.5) * actual_step
			var rot_deg := Vector3(90.0, 0.0, 0.0) if (i % 2 == 0) else Vector3(90.0, 90.0, 0.0)
			ThemeFactory._add_mesh(_swing_pivot, link_mesh, chain_mat, Vector3(0.0, ly, 0.0), rot_deg)

		# Swinging head AnimatableBody3D (orthonormal, Jolt-safe SphereShape3D)
		_head_body = AnimatableBody3D.new()
		_head_body.name = "WreckingHead"
		_head_body.sync_to_physics = false
		_head_body.collision_layer = 1
		_head_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.15
		pmat.bounce = 0.30
		_head_body.physics_material_override = pmat
		_head_body.position = Vector3(0.0, -_rope_length, 0.0)
		_swing_pivot.add_child(_head_body)

		var col := CollisionShape3D.new()
		col.name = "HeadCollider"
		var sph := SphereShape3D.new()
		sph.radius = _head_radius
		col.shape = sph
		_head_body.add_child(col)

		_build_themed_head(_head_body, _theme, _head_radius, pal, trim_mat, glow_mat, chain_mat)

		# 3. Moving dark ground-shadow warning disc directly beneath swinging head
		_shadow_disc = Node3D.new()
		_shadow_disc.name = "GroundWarningShadow"
		add_child(_shadow_disc)

		var shadow_mat := _make_dynamic_mat(Color(0.03, 0.03, 0.05), 0.95, 0.0, Color(0, 0, 0), 0.0, 0.52)
		_shadow_ring_mat = _make_dynamic_mat(Color(1.0, 0.28, 0.12), 0.20, 0.0, Color(1.0, 0.24, 0.08), 1.6, 0.78)
		ThemeFactory._add_mesh(
			_shadow_disc,
			ThemeFactory._cyl(_head_radius * 1.15, _head_radius * 1.15, 0.04, 24),
			shadow_mat,
			Vector3(0.0, 0.04, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			_shadow_disc,
			MeshKit.make_torus(_head_radius * 1.18, 0.08, 24, 8),
			_shadow_ring_mat,
			Vector3(0.0, 0.06, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		reset_platform()

	static func _build_themed_head(
		parent: Node3D,
		theme_id: String,
		r: float,
		pal: Dictionary,
		trim_mat: Material,
		glow_mat: Material,
		iron_mat: Material
	) -> void:
		match theme_id:
			"great_wall":
				# Bronze temple bell
				var bronze := ThemeFactory._mat(Color(0.62, 0.46, 0.20), 0.30, 0.78)
				ThemeFactory._add_mesh(parent, ThemeFactory._cyl(r * 0.62, r * 1.05, r * 1.55, 24), bronze, Vector3(0.0, -r * 0.05, 0.0))
				ThemeFactory._add_mesh(parent, MeshKit.make_ornate_dome(r * 0.64, r * 0.55, 8, 20), bronze, Vector3(0.0, r * 0.70, 0.0))
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.96, r * 0.09, 24, 10), glow_mat, Vector3(0.0, -r * 0.65, 0.0), Vector3.ZERO, Vector3.ONE, false)
				ThemeFactory._add_mesh(parent, ThemeFactory._sphere(r * 0.32, 14, 10), trim_mat, Vector3(0.0, -r * 0.88, 0.0))
			"tokyo":
				# Giant glowing neon lantern
				var dark_frame := ThemeFactory._mat(Color(0.10, 0.11, 0.15), 0.24, 0.82)
				var neon_core := ThemeFactory._mat(Color(1.0, 0.16, 0.68), 0.15, 0.10, 2.4)
				ThemeFactory._add_mesh(parent, ThemeFactory._cyl(r * 0.88, r * 0.88, r * 1.55, 20), neon_core, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
				ThemeFactory._add_mesh(parent, ThemeFactory._cyl(r * 0.68, r * 0.95, r * 0.30, 18), dark_frame, Vector3(0.0, r * 0.88, 0.0))
				ThemeFactory._add_mesh(parent, ThemeFactory._cyl(r * 0.95, r * 0.68, r * 0.30, 18), dark_frame, Vector3(0.0, -r * 0.88, 0.0))
				for ry in [-0.45, 0.0, 0.45]:
					ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.92, r * 0.07, 22, 8), dark_frame, Vector3(0.0, ry * r, 0.0))
			"olympus":
				# Golden celestial chandelier
				var gold := ThemeFactory._mat(Color(0.96, 0.78, 0.24), 0.20, 0.88)
				var sun_core := ThemeFactory._mat(Color(1.0, 0.92, 0.55), 0.12, 0.10, 2.2)
				ThemeFactory._add_mesh(parent, ThemeFactory._sphere(r * 0.72, 20, 14), sun_core, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 1.02, r * 0.11, 24, 10), gold, Vector3.ZERO)
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.86, r * 0.08, 22, 10), gold, Vector3(0.0, r * 0.42, 0.0))
				ThemeFactory._add_mesh(parent, MeshKit.make_ornate_dome(r * 0.52, r * 0.50, 8, 18), gold, Vector3(0.0, r * 0.72, 0.0))
			"valhalla":
				# Giant Mjolnir / rune hammer
				var runic_iron := ThemeFactory._mat(Color(0.32, 0.36, 0.44), 0.28, 0.82)
				var frost_rune := ThemeFactory._mat(Color(0.48, 0.88, 1.0), 0.15, 0.20, 2.2)
				ThemeFactory._add_mesh(parent, MeshKit.make_beveled_box(Vector3(r * 2.15, r * 1.25, r * 1.25), r * 0.18), runic_iron)
				for sx in [-0.65, 0.65]:
					ThemeFactory._add_mesh(parent, MeshKit.make_beveled_box(Vector3(r * 0.16, r * 1.32, r * 1.32), r * 0.04), frost_rune, Vector3(sx * r, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)
				ThemeFactory._add_mesh(parent, ThemeFactory._cyl(r * 0.22, r * 0.24, r * 0.70, 14), trim_mat, Vector3(0.0, r * 0.82, 0.0))
			_:
				# Spiked iron wrecking ball
				var dark_iron := ThemeFactory._mat(Color(0.20, 0.21, 0.24), 0.32, 0.84)
				ThemeFactory._add_mesh(parent, ThemeFactory._sphere(r * 0.96, 22, 16), dark_iron)
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.96, r * 0.085, 22, 10), glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
				var spike_mesh := ThemeFactory._cyl(0.02, r * 0.19, r * 0.56, 10)
				for i in range(8):
					var a := (float(i) / 8.0) * TAU
					var dir := Vector3(cos(a), 0.0, sin(a))
					var s_pos := dir * (r * 1.04)
					var s_rot := Vector3(0.0, -rad_to_deg(a), -90.0)
					ThemeFactory._add_mesh(parent, spike_mesh, iron_mat, s_pos, s_rot)
				ThemeFactory._add_mesh(parent, spike_mesh, iron_mat, Vector3(0.0, -r * 1.04, 0.0), Vector3(180.0, 0.0, 0.0))
				var _unused_pal := pal

	func _apply_swing_angle(angle: float) -> void:
		if not is_instance_valid(_swing_pivot):
			return
		_swing_pivot.transform = Transform3D(Basis(_swing_axis, angle).orthonormalized(), Vector3.ZERO)
		if is_instance_valid(_shadow_disc) and is_instance_valid(_head_body):
			var head_world := _head_body.global_position if _head_body.is_inside_tree() else (_pivot_pos + _swing_pivot.transform * Vector3(0.0, -_rope_length, 0.0))
			var gy := _sample_ground_y(_ground_fn, head_world.x, head_world.z, _fallback_ground_y)
			var local_shadow_pos := Vector3(head_world.x - _pivot_pos.x, gy - _pivot_pos.y, head_world.z - _pivot_pos.z)
			_shadow_disc.position = local_shadow_pos
			var height_above := maxf(0.0, (head_world.y - _head_radius) - gy)
			var proximity := clampf(1.0 - height_above / maxf(2.0, _rope_length * 0.65), 0.35, 1.15)
			_shadow_disc.scale = Vector3(proximity, 1.0, proximity)
			if _shadow_ring_mat != null:
				_shadow_ring_mat.emission_energy_multiplier = lerpf(0.7, 2.8, clampf(proximity, 0.0, 1.0))

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		if is_inside_tree():
			global_transform = Transform3D(Basis.IDENTITY, _pivot_pos)
		else:
			transform = Transform3D(Basis.IDENTITY, _pivot_pos)
		_apply_swing_angle(sin(_phase) * _max_angle_rad)
		if is_instance_valid(_head_body):
			_prev_head_pos = _head_body.global_position if _head_body.is_inside_tree() else (_pivot_pos + Vector3(0.0, -_rope_length, 0.0))

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_head_body):
			return
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var angle := sin(_time * _speed + _phase) * _max_angle_rad
		_apply_swing_angle(angle)

		var head_pos := _head_body.global_position
		var head_vel := (head_pos - _prev_head_pos) / delta
		_prev_head_pos = head_pos

		var player := _resolve_player()
		if _hit_cooldown > 0.0 or player == null or not _is_climbing(player):
			return

		var ppos := _get_player_pos(player)
		if not ppos.is_finite():
			return

		if ppos.distance_to(head_pos) <= _head_radius + 0.90:
			_hit_cooldown = _hit_cooldown_duration
			var horiz := Vector3(head_vel.x, 0.0, head_vel.z)
			if horiz.length_squared() < 0.35:
				horiz = ppos - head_pos
				horiz.y = 0.0
			if horiz.length_squared() < 0.01:
				horiz = Vector3.UP.cross(_swing_axis)
			var knock_dir := (horiz.normalized() + Vector3(0.0, 0.38, 0.0)).normalized()
			var knock_vel := knock_dir * _knock_speed
			_apply_player_knockback(player, knock_vel, head_pos, 0.95, true, self)


static func spawn_wrecking_ball(
	parent: Node3D,
	pivot_pos: Vector3,
	rope_length: float = 9.5,
	swing_axis: Vector3 = Vector3(1, 0, 0),
	max_angle_deg: float = 48.0,
	speed: float = 1.55,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	var node := WreckingBallObstacle.new()
	node.name = str(cfg.get("name", "WreckingBall"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(pivot_pos, rope_length, swing_axis, max_angle_deg, speed, theme, cfg)
	return node


# ==============================================================================
# 3. ROLLING BOULDER / AVALANCHE SPAWNER CHUTE
# ==============================================================================

class BoulderChuteObstacle extends ExpansionObstacleBase:
	var _spawn_pos: Vector3 = Vector3.ZERO
	var _roll_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
	var _roll_dir_xz: Vector3 = Vector3(0.0, 0.0, 1.0)
	var _roll_spin_axis: Vector3 = Vector3.RIGHT
	var _travel_distance: float = 34.0
	var _interval: float = 3.2
	var _roll_speed: float = 11.5
	var _boulder_radius: float = 1.18
	var _max_active: int = 4
	var _knock_speed: float = 16.0
	var _hit_cooldown_duration: float = 0.85
	var _telegraph_duration: float = 0.60
	var _phase: float = 0.0
	var _theme: String = "snowy"
	var _ground_fn: Callable = Callable()

	var _time: float = 0.0
	var _spawn_timer: float = 0.0
	var _hit_cooldown: float = 0.0

	var _warn_mat: StandardMaterial3D = null
	var _pool: Array[Dictionary] = []

	func setup(
		spawn_pos: Vector3,
		roll_dir: Vector3,
		travel_distance: float,
		interval: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_spawn_pos = spawn_pos
		if roll_dir.is_finite() and roll_dir.length_squared() > 1e-6:
			_roll_dir = roll_dir.normalized()
		else:
			_roll_dir = Vector3(0.0, 0.0, 1.0)
		_roll_dir_xz = Vector3(_roll_dir.x, 0.0, _roll_dir.z)
		if _roll_dir_xz.length_squared() < 1e-5:
			_roll_dir_xz = Vector3(0.0, 0.0, 1.0)
		else:
			_roll_dir_xz = _roll_dir_xz.normalized()
		_roll_spin_axis = Vector3.UP.cross(_roll_dir_xz).normalized()

		_travel_distance = maxf(6.0, travel_distance)
		_interval = maxf(1.0, interval)
		_roll_speed = maxf(3.0, float(cfg.get("roll_speed", 11.5)))
		_boulder_radius = clampf(float(cfg.get("boulder_radius", 1.18)), 0.60, 2.20)
		_max_active = clampi(int(cfg.get("max_active", 4)), 1, 4)
		_knock_speed = maxf(6.0, float(cfg.get("knock_speed", 16.0)))
		_hit_cooldown_duration = maxf(0.30, float(cfg.get("hit_cooldown", 0.85)))
		_telegraph_duration = clampf(float(cfg.get("telegraph_duration", 0.60)), 0.25, _interval * 0.65)
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		var gfn: Variant = cfg.get("ground_fn", Callable())
		if gfn is Callable and (gfn as Callable).is_valid():
			_ground_fn = gfn as Callable

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.65, 0.28)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.30, 0.65)
		_warn_mat = _make_dynamic_mat(Color(1.0, 0.64, 0.12), 0.18, 0.10, Color(1.0, 0.56, 0.06), 0.5)

		# 1. Grounded sculpted dispenser gate / chute oriented along _roll_dir_xz
		var gate_root := Node3D.new()
		gate_root.name = "DispenserGate"
		gate_root.transform = Transform3D(_orthonormal_basis_from_z(_roll_dir_xz), Vector3.ZERO)
		add_child(gate_root)

		var gate_w := _boulder_radius * 2.75
		var gate_h := _boulder_radius * 2.55
		# Grounded plinth (-2.5m embed so never floats)
		ThemeFactory._add_mesh(
			gate_root,
			MeshKit.make_beveled_box(Vector3(gate_w + 0.9, 2.8, 2.8), 0.10),
			under_mat,
			Vector3(0.0, -1.4, -0.4)
		)
		# Left & right frame piers
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				gate_root,
				MeshKit.make_beveled_box(Vector3(0.68, gate_h, 2.2), 0.09),
				body_mat,
				Vector3(sx * (gate_w * 0.5 + 0.28), gate_h * 0.5, -0.3)
			)
		# Top lintel & curved arch
		ThemeFactory._add_mesh(
			gate_root,
			MeshKit.make_curved_arch(gate_w + 0.55, 0.95, 0.45, 2.1, 16),
			trim_mat,
			Vector3(0.0, gate_h - 0.12, -0.3)
		)
		# Dark tunnel backplate
		var dark_mat := ThemeFactory._mat(Color(0.06, 0.06, 0.08), 0.95, 0.0)
		ThemeFactory._add_mesh(
			gate_root,
			MeshKit.make_beveled_box(Vector3(gate_w, gate_h, 0.35), 0.04),
			dark_mat,
			Vector3(0.0, gate_h * 0.5, -1.25)
		)
		# Flashing amber telegraph warning lights (twin beacons + top bar)
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				gate_root,
				ThemeFactory._sphere(0.28, 14, 10),
				_warn_mat,
				Vector3(sx * (gate_w * 0.5 + 0.28), gate_h + 0.28, 0.65),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)
		ThemeFactory._add_mesh(
			gate_root,
			MeshKit.make_beveled_box(Vector3(gate_w * 0.82, 0.22, 0.24), 0.05),
			_warn_mat,
			Vector3(0.0, gate_h + 0.68, 0.72),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# 2. Pooled rolling boulders (max 4 active)
		_pool.clear()
		for i in range(_max_active):
			var b_body := AnimatableBody3D.new()
			b_body.name = "RollingBoulder_%d" % i
			b_body.sync_to_physics = false
			b_body.collision_layer = 1
			b_body.collision_mask = 0
			var pmat := PhysicsMaterial.new()
			pmat.friction = 0.15
			pmat.bounce = 0.25
			b_body.physics_material_override = pmat
			b_body.visible = false
			add_child(b_body)

			var col := CollisionShape3D.new()
			col.name = "BoulderCollider"
			var sph := SphereShape3D.new()
			sph.radius = _boulder_radius
			col.shape = sph
			col.disabled = true
			b_body.add_child(col)

			var vis := Node3D.new()
			vis.name = "BoulderVisual"
			b_body.add_child(vis)
			_build_themed_boulder_visual(vis, _theme, _boulder_radius, i + 1, pal, _roll_spin_axis)

			_pool.append({
				"body": b_body,
				"col": col,
				"vis": vis,
				"active": false,
				"dist": 0.0,
				"spin": 0.0,
				"world_pos": _spawn_pos,
			})

		reset_platform()

	static func _build_themed_boulder_visual(
		parent: Node3D,
		theme_id: String,
		r: float,
		seed_val: int,
		pal: Dictionary,
		spin_axis: Vector3
	) -> void:
		match theme_id:
			"snowy":
				# Giant snowball
				var snow_mat := ThemeFactory._mat(Color(0.92, 0.96, 1.0), 0.35, 0.04)
				var ice_mat := ThemeFactory._mat(Color(0.62, 0.88, 1.0), 0.18, 0.12)
				ThemeFactory._add_mesh(parent, MeshKit.make_sculpted_rock(r * 0.98, seed_val * 3, Vector3.ONE, 18, 12), snow_mat)
				ThemeFactory._add_mesh(parent, MeshKit.make_sculpted_rock(r * 0.42, seed_val * 7, Vector3(1.1, 0.8, 1.0), 12, 8), ice_mat, Vector3(r * 0.55, r * 0.32, 0.0))
			"knoll":
				# Rolling hay bale oriented along spin_axis
				var hay_mat := ThemeFactory._mat(Color(0.84, 0.68, 0.24), 0.86, 0.02)
				var twine_mat := ThemeFactory._mat(Color(0.32, 0.20, 0.10), 0.78, 0.05)
				var bale_holder := Node3D.new()
				var x_ax := spin_axis.normalized()
				var z_ax := x_ax.cross(Vector3.UP).normalized()
				if z_ax.length_squared() < 1e-4:
					z_ax = Vector3.FORWARD
				var y_ax := z_ax.cross(x_ax).normalized()
				bale_holder.transform = Transform3D(Basis(x_ax, y_ax, z_ax).orthonormalized(), Vector3.ZERO)
				parent.add_child(bale_holder)
				ThemeFactory._add_mesh(bale_holder, ThemeFactory._cyl(r * 0.95, r * 0.95, r * 1.65, 20), hay_mat, Vector3.ZERO, Vector3(0.0, 0.0, 90.0))
				for sx in [-0.48, 0.48]:
					ThemeFactory._add_mesh(bale_holder, MeshKit.make_torus(r * 0.96, 0.06, 20, 8), twine_mat, Vector3(sx * r, 0.0, 0.0), Vector3(0.0, 0.0, 90.0))
			"great_wall":
				# Dragon war-drum
				var red_lacquer := ThemeFactory._mat(Color(0.72, 0.12, 0.12), 0.26, 0.22)
				var gold_rim := ThemeFactory._mat(Color(0.94, 0.76, 0.24), 0.24, 0.78)
				var drum_head := ThemeFactory._mat(Color(0.90, 0.82, 0.62), 0.65, 0.04)
				var drum_holder := Node3D.new()
				var x_ax := spin_axis.normalized()
				var z_ax := x_ax.cross(Vector3.UP).normalized()
				if z_ax.length_squared() < 1e-4:
					z_ax = Vector3.FORWARD
				var y_ax := z_ax.cross(x_ax).normalized()
				drum_holder.transform = Transform3D(Basis(x_ax, y_ax, z_ax).orthonormalized(), Vector3.ZERO)
				parent.add_child(drum_holder)
				ThemeFactory._add_mesh(drum_holder, ThemeFactory._cyl(r * 0.96, r * 0.96, r * 1.50, 22), red_lacquer, Vector3.ZERO, Vector3(0.0, 0.0, 90.0))
				ThemeFactory._add_mesh(drum_holder, ThemeFactory._cyl(r * 0.84, r * 0.84, r * 1.56, 22), drum_head, Vector3.ZERO, Vector3(0.0, 0.0, 90.0))
				for sx in [-0.62, 0.62]:
					ThemeFactory._add_mesh(drum_holder, MeshKit.make_torus(r * 0.97, 0.075, 22, 8), gold_rim, Vector3(sx * r, 0.0, 0.0), Vector3(0.0, 0.0, 90.0))
			"volcano":
				# Flaming lava rock
				var basalt := ThemeFactory._mat(Color(0.16, 0.13, 0.12), 0.76, 0.15)
				var magma := ThemeFactory._mat(Color(1.0, 0.34, 0.04), 0.18, 0.05, 2.6)
				ThemeFactory._add_mesh(parent, MeshKit.make_sculpted_rock(r * 0.98, seed_val * 5, Vector3.ONE, 18, 12), basalt)
				ThemeFactory._add_mesh(parent, ThemeFactory._sphere(r * 0.78, 14, 10), magma, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
			"mars":
				# Red meteorite
				var rust := ThemeFactory._mat(Color(0.68, 0.24, 0.14), 0.56, 0.32)
				var ember := ThemeFactory._mat(Color(1.0, 0.50, 0.12), 0.20, 0.10, 1.9)
				ThemeFactory._add_mesh(parent, MeshKit.make_sculpted_rock(r * 0.98, seed_val * 11, Vector3(1.05, 0.95, 1.0), 18, 12), rust)
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.72, r * 0.09, 16, 8), ember, Vector3.ZERO, Vector3(35.0, 20.0, 0.0), Vector3.ONE, false)
			_:
				var rock_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
				var accent_mat := ThemeFactory._mat(pal["accent"], 0.30, 0.35, 0.8)
				ThemeFactory._add_mesh(parent, MeshKit.make_sculpted_rock(r * 0.98, seed_val * 9, Vector3.ONE, 18, 12), rock_mat)
				ThemeFactory._add_mesh(parent, MeshKit.make_torus(r * 0.88, r * 0.07, 18, 8), accent_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)

	func _spawn_one_boulder() -> void:
		for slot in _pool:
			if not bool(slot["active"]):
				slot["active"] = true
				slot["dist"] = 0.0
				slot["spin"] = 0.0
				var start_world := _compute_boulder_world_pos(0.0)
				slot["world_pos"] = start_world
				var b_body: AnimatableBody3D = slot["body"]
				var col: CollisionShape3D = slot["col"]
				var vis: Node3D = slot["vis"]
				b_body.position = start_world - _spawn_pos
				vis.transform = Transform3D.IDENTITY
				col.disabled = false
				b_body.visible = true
				return

	func _compute_boulder_world_pos(dist: float) -> Vector3:
		if _ground_fn.is_valid():
			var p_xz := _spawn_pos + _roll_dir_xz * dist
			var gy := _sample_ground_y(_ground_fn, p_xz.x, p_xz.z, _spawn_pos.y)
			return Vector3(p_xz.x, gy + _boulder_radius * 0.92, p_xz.z)
		return _spawn_pos + _roll_dir * dist + Vector3(0.0, _boulder_radius * 0.92, 0.0)

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		_spawn_timer = fposmod(_phase, _interval)
		if is_inside_tree():
			global_transform = Transform3D(Basis.IDENTITY, _spawn_pos)
		else:
			transform = Transform3D(Basis.IDENTITY, _spawn_pos)
		for slot in _pool:
			slot["active"] = false
			slot["dist"] = 0.0
			slot["spin"] = 0.0
			var b_body: AnimatableBody3D = slot["body"]
			var col: CollisionShape3D = slot["col"]
			b_body.visible = false
			col.disabled = true
			b_body.position = Vector3.ZERO

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		_spawn_timer += delta
		var time_to_spawn := _interval - _spawn_timer
		if _warn_mat != null:
			if time_to_spawn <= _telegraph_duration:
				var flash := 0.5 + 0.5 * sin(_time * 28.0)
				_warn_mat.albedo_color = Color(1.0, lerpf(0.28, 0.85, flash), 0.08)
				_warn_mat.emission = Color(1.0, lerpf(0.20, 0.72, flash), 0.04)
				_warn_mat.emission_energy_multiplier = lerpf(1.4, 4.2, flash)
			else:
				_warn_mat.albedo_color = Color(0.55, 0.36, 0.12)
				_warn_mat.emission = Color(0.55, 0.32, 0.08)
				_warn_mat.emission_energy_multiplier = 0.35

		if _spawn_timer >= _interval:
			_spawn_timer = fposmod(_spawn_timer, _interval)
			_spawn_one_boulder()

		var player := _resolve_player()
		var can_hit := (_hit_cooldown <= 0.0 and player != null and _is_climbing(player))
		var ppos := _get_player_pos(player) if can_hit else Vector3(INF, INF, INF)

		for slot in _pool:
			if not bool(slot["active"]):
				continue
			var dist := float(slot["dist"]) + _roll_speed * delta
			if dist >= _travel_distance:
				slot["active"] = false
				var b_done: AnimatableBody3D = slot["body"]
				var c_done: CollisionShape3D = slot["col"]
				b_done.visible = false
				c_done.disabled = true
				continue

			slot["dist"] = dist
			var world_p := _compute_boulder_world_pos(dist)
			slot["world_pos"] = world_p
			var spin := wrapf(float(slot["spin"]) + (_roll_speed * delta) / maxf(0.25, _boulder_radius), -PI, PI)
			slot["spin"] = spin

			var b_body: AnimatableBody3D = slot["body"]
			var vis: Node3D = slot["vis"]
			b_body.position = world_p - _spawn_pos
			vis.transform = Transform3D(Basis(_roll_spin_axis, spin).orthonormalized(), Vector3.ZERO)

			if can_hit and ppos.is_finite() and ppos.distance_to(world_p) <= _boulder_radius + 0.85:
				_hit_cooldown = _hit_cooldown_duration
				can_hit = false
				var side := (ppos - world_p)
				side.y = 0.0
				if side.length_squared() < 0.04:
					side = _roll_spin_axis
				else:
					side = side.normalized()
				var knock_dir := (_roll_dir_xz * 0.55 + side * 0.55 + Vector3(0.0, 0.48, 0.0)).normalized()
				_apply_player_knockback(player, knock_dir * _knock_speed, world_p, 0.90, true, self)


static func spawn_boulder_chute(
	parent: Node3D,
	spawn_pos: Vector3,
	roll_dir: Vector3,
	travel_distance: float = 34.0,
	interval: float = 3.2,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	var node := BoulderChuteObstacle.new()
	node.name = str(cfg.get("name", "BoulderChute"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(spawn_pos, roll_dir, travel_distance, interval, theme, cfg)
	return node


# ==============================================================================
# 4. CROSSWIND GUST ZONE
# ==============================================================================

class WindGustZoneObstacle extends ExpansionObstacleBase:
	var _origin: Vector3 = Vector3.ZERO
	var _zone_size: Vector3 = Vector3(14.0, 8.0, 14.0)
	var _wind_dir: Vector3 = Vector3.RIGHT
	var _gust_force: float = 16.0
	var _calm_duration: float = 2.6
	var _telegraph_duration: float = 1.0
	var _gust_duration: float = 2.8
	var _max_wind_speed: float = 14.5
	var _phase: float = 0.0
	var _theme: String = "snowy"

	var _time: float = 0.0
	var _ribbons: Array[Dictionary] = []
	var _ribbon_mat: StandardMaterial3D = null
	var _beacon_mat: StandardMaterial3D = null
	var _wind_basis: Basis = Basis.IDENTITY

	func setup(
		origin: Vector3,
		zone_size: Vector3,
		wind_dir: Vector3,
		gust_force: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_zone_size = Vector3(
			maxf(2.0, zone_size.x),
			maxf(2.0, zone_size.y),
			maxf(2.0, zone_size.z)
		)
		if wind_dir.is_finite() and wind_dir.length_squared() > 1e-6:
			_wind_dir = wind_dir.normalized()
		else:
			_wind_dir = Vector3.RIGHT
		_gust_force = maxf(2.0, gust_force)
		_calm_duration = maxf(0.5, float(cfg.get("calm_duration", 2.6)))
		_telegraph_duration = maxf(0.35, float(cfg.get("telegraph_duration", 1.0)))
		_gust_duration = maxf(0.5, float(cfg.get("gust_duration", 2.8)))
		_max_wind_speed = maxf(6.0, float(cfg.get("max_wind_speed", 14.5)))
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		_wind_basis = _orthonormal_basis_from_z(_wind_dir)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.28)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.62)
		var streak_col := Color(0.84, 0.96, 1.0)
		if _theme == "volcano" or _theme == "mars":
			streak_col = Color(1.0, 0.68, 0.36)
		elif _theme == "tokyo":
			streak_col = Color(0.45, 0.96, 1.0)
		elif _theme == "knoll" or _theme == "beanstalk":
			streak_col = Color(0.92, 0.98, 0.84)

		_ribbon_mat = _make_dynamic_mat(streak_col, 0.15, 0.0, streak_col, 0.8, 0.18)
		_ribbon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_beacon_mat = _make_dynamic_mat(pal["glow"], 0.20, 0.15, pal["glow"], 0.6)

		# Subtle upwind emitter pylons (grounded -2.0m so never floating)
		var half_x := _zone_size.x * 0.5
		var half_y := _zone_size.y * 0.5
		var half_z := _zone_size.z * 0.5
		var upwind_center := -_wind_dir * (minf(half_x, half_z) * 0.88)
		var perp := _wind_basis.x
		var pylon_span := minf(half_x, half_z) * 0.72
		for sx in [-1.0, 1.0]:
			var px: Vector3 = upwind_center + perp * (float(sx) * pylon_span)
			px.y = -half_y
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_fluted_column(0.28, 3.6, 10, 20),
				under_mat,
				px + Vector3(0.0, -0.2, 0.0)
			)
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_torus(0.30, 0.05, 16, 8),
				trim_mat,
				px + Vector3(0.0, 1.4, 0.0)
			)
			ThemeFactory._add_mesh(
				self,
				ThemeFactory._sphere(0.20, 12, 8),
				_beacon_mat,
				px + Vector3(0.0, 1.72, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

		# Animated translucent wind ribbons sweeping along _wind_dir
		_ribbons.clear()
		var ribbon_count := clampi(int(cfg.get("ribbon_count", 14)), 6, 20)
		var travel_len := maxf(4.0, absf(_wind_dir.x) * _zone_size.x + absf(_wind_dir.z) * _zone_size.z)
		var lateral_span := maxf(3.0, absf(perp.x) * _zone_size.x + absf(perp.z) * _zone_size.z)
		var streak_mesh := BoxMesh.new()
		streak_mesh.size = Vector3(0.11, 0.08, 3.4)

		for i in range(ribbon_count):
			var mi := MeshInstance3D.new()
			mi.name = "WindRibbon_%d" % i
			mi.mesh = streak_mesh
			mi.material_override = _ribbon_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.transform = Transform3D(_wind_basis, Vector3.ZERO)
			add_child(mi)

			var frac := float(i) / float(ribbon_count)
			var lat := (fposmod(frac * 3.7 + 0.17, 1.0) - 0.5) * lateral_span * 0.90
			var elev := (fposmod(frac * 5.3 + 0.29, 1.0) - 0.5) * _zone_size.y * 0.78
			_ribbons.append({
				"node": mi,
				"u": frac,
				"lat": lat,
				"elev": elev,
				"speed_mul": 0.78 + fposmod(frac * 7.1, 0.45),
				"travel_len": travel_len,
			})

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		if is_inside_tree():
			global_transform = Transform3D(Basis.IDENTITY, _origin)
		else:
			transform = Transform3D(Basis.IDENTITY, _origin)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_time += delta

		var t_calm := _calm_duration
		var t_tele := t_calm + _telegraph_duration
		var period := t_tele + _gust_duration
		var lt := fposmod(_time + _phase, period)

		var is_telegraph := false
		var is_gust := false
		var intensity := 0.0
		if lt < t_calm:
			intensity = 0.08
		elif lt < t_tele:
			is_telegraph = true
			var u := (lt - t_calm) / _telegraph_duration
			intensity = lerpf(0.20, 0.72, u)
		else:
			is_gust = true
			var u := (lt - t_tele) / _gust_duration
			var env := sin(clampf(u, 0.0, 1.0) * PI)
			intensity = lerpf(0.75, 1.0, env)

		# Update wind ribbon visuals & beacon indicators
		if _ribbon_mat != null:
			var c := _ribbon_mat.albedo_color
			_ribbon_mat.albedo_color = Color(c.r, c.g, c.b, lerpf(0.08, 0.54, intensity))
			_ribbon_mat.emission_energy_multiplier = lerpf(0.2, 2.2, intensity)
		if _beacon_mat != null:
			if is_gust:
				_beacon_mat.emission_energy_multiplier = 2.8 + 0.8 * sin(_time * 20.0)
			elif is_telegraph:
				_beacon_mat.emission_energy_multiplier = 1.2 + 1.2 * (0.5 + 0.5 * sin(_time * 16.0))
			else:
				_beacon_mat.emission_energy_multiplier = 0.25

		var ribbon_speed := lerpf(3.2, 24.0, intensity)
		var perp := _wind_basis.x
		var len_scale := lerpf(0.55, 1.55, intensity)
		for r_data in _ribbons:
			var tlen := float(r_data["travel_len"])
			var u := fposmod(float(r_data["u"]) + (ribbon_speed * float(r_data["speed_mul"]) * delta) / tlen, 1.0)
			r_data["u"] = u
			var along := (u - 0.5) * tlen
			var pos := _wind_dir * along + perp * float(r_data["lat"]) + Vector3(0.0, float(r_data["elev"]), 0.0)
			var mi: MeshInstance3D = r_data["node"]
			mi.position = pos
			mi.scale = Vector3(1.0, 1.0, len_scale)

		if not is_gust:
			return

		var player := _resolve_player()
		if player == null or not _is_climbing(player):
			return
		var ppos := _get_player_pos(player)
		if not ppos.is_finite():
			return

		# Check if player is inside zone_size AABB centered at _origin
		var lp := ppos - _origin
		if (
			absf(lp.x) > _zone_size.x * 0.5
			or absf(lp.y) > _zone_size.y * 0.5
			or absf(lp.z) > _zone_size.z * 0.5
		):
			return

		# Tactical counterplay: grabbing with 3rd leg / bracing strongly resists the gust!
		if _is_player_grabbing_or_bracing(player):
			return

		var push_dv := _wind_dir * (_gust_force * delta)
		if not push_dv.is_finite():
			return

		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				var proj := rb.linear_velocity.dot(_wind_dir)
				if proj < _max_wind_speed:
					rb.linear_velocity += push_dv
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			if cb.velocity.dot(_wind_dir) < _max_wind_speed:
				cb.velocity += push_dv


static func spawn_wind_gust_zone(
	parent: Node3D,
	origin: Vector3,
	zone_size: Vector3,
	wind_dir: Vector3,
	gust_force: float = 16.0,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	var node := WindGustZoneObstacle.new()
	node.name = str(cfg.get("name", "WindGustZone"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, zone_size, wind_dir, gust_force, theme, cfg)
	return node


# ==============================================================================
# 5. WORLD LOW-GRAVITY VOLUME
# ==============================================================================

static func apply_world_gravity_scale(
	level_root: Node3D,
	gravity_scale: float = 0.50,
	bounds_size: Vector3 = Vector3(460.0, 340.0, 620.0),
	center: Vector3 = Vector3(0.0, 50.0, -210.0)
) -> Area3D:
	var area := Area3D.new()
	area.name = "WorldGravityScaleVolume"
	area.gravity_space_override = Area3D.SPACE_OVERRIDE_REPLACE
	area.gravity = 9.8 * clampf(gravity_scale, 0.25, 1.5)
	area.gravity_direction = Vector3.DOWN
	area.monitoring = true
	area.monitorable = false
	area.collision_layer = 0
	area.collision_mask = 0xFFFFFFFF
	area.position = center

	var col := CollisionShape3D.new()
	col.name = "GravityVolumeBounds"
	var box := BoxShape3D.new()
	box.size = Vector3(
		maxf(1.0, bounds_size.x),
		maxf(1.0, bounds_size.y),
		maxf(1.0, bounds_size.z)
	)
	col.shape = box
	area.add_child(col)

	if is_instance_valid(level_root):
		level_root.add_child(area)
	return area


# ==============================================================================
# 6. TRUE SLIPPERY ICE / GLAZED OBSIDIAN SLIDE RAMP
# ==============================================================================

class IceSlideZoneObstacle extends ExpansionObstacleBase:
	var _origin: Vector3 = Vector3.ZERO
	var _size: Vector3 = Vector3(6.0, 0.6, 16.0)
	var _slope_dir: Vector3 = Vector3(0.0, 0.0, -1.0)
	var _glide_accel: float = 5.5
	var _max_slide_speed: float = 15.0
	var _theme: String = "snowy"

	var _time: float = 0.0
	var _chevrons: Array[MeshInstance3D] = []
	var _chevron_spacing: float = 2.6
	var _basis: Basis = Basis.IDENTITY

	func setup(
		origin: Vector3,
		size: Vector3,
		slope_dir: Vector3,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_size = Vector3(
			maxf(1.2, size.x),
			maxf(0.25, size.y),
			maxf(1.5, size.z)
		)
		if slope_dir.is_finite() and slope_dir.length_squared() > 1e-6:
			_slope_dir = slope_dir.normalized()
		else:
			_slope_dir = Vector3(0.0, 0.0, -1.0)
		_glide_accel = maxf(0.0, float(cfg.get("glide_accel", 5.5)))
		_max_slide_speed = maxf(6.0, float(cfg.get("max_slide_speed", 15.0)))
		_theme = ThemeFactory._norm_theme(theme)

		_basis = _orthonormal_basis_from_z(_slope_dir)

		var is_obsidian := _theme in ["volcano", "mars", "tokyo"]
		var deck_col := Color(0.11, 0.10, 0.16) if is_obsidian else Color(0.72, 0.92, 1.0)
		var sheen_col := Color(0.95, 0.36, 0.14) if _theme == "volcano" else (
			Color(0.24, 0.94, 1.0) if _theme == "tokyo" else Color(0.86, 0.98, 1.0)
		)
		var rim_col := Color(1.0, 0.44, 0.12) if is_obsidian else Color(0.45, 0.95, 1.0)
		if _theme == "tokyo":
			rim_col = Color(0.18, 0.94, 1.0)

		var deck_mat := _make_dynamic_mat(deck_col, 0.06, 0.32 if is_obsidian else 0.12)
		var sheen_mat := _make_dynamic_mat(sheen_col, 0.04, 0.15, sheen_col, 0.45, 0.32)
		var rim_mat := ThemeFactory._mat(rim_col, 0.18, 0.25, 1.5)
		var chev_mat := _make_dynamic_mat(rim_col, 0.14, 0.10, rim_col, 2.2, 0.82)
		chev_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

		# 1. StaticBody3D with ultra-low friction (0.02) Jolt-safe BoxShape3D
		var body := StaticBody3D.new()
		body.name = "IceSlideBody"
		body.collision_layer = 1
		body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.02
		pmat.bounce = 0.02
		body.physics_material_override = pmat
		add_child(body)

		var col := CollisionShape3D.new()
		col.name = "IceSlideCollider"
		var box := BoxShape3D.new()
		box.size = _size
		col.shape = box
		body.add_child(col)

		# 2. Sleek beveled ice/obsidian deck + crystalline translucent sheen layer
		var bevel := clampf(minf(_size.x, minf(_size.y, _size.z)) * 0.18, 0.04, 0.16)
		ThemeFactory._add_mesh(body, MeshKit.make_beveled_box(_size, bevel), deck_mat)
		ThemeFactory._add_mesh(
			body,
			MeshKit.make_beveled_box(Vector3(_size.x * 0.96, 0.05, _size.z * 0.97), 0.015),
			sheen_mat,
			Vector3(0.0, _size.y * 0.5 + 0.02, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_glow_rim_bars(body, _size, rim_mat, _size.y * 0.5 - 0.04, 0.08)

		# 3. Animated scrolling speed chevron streaks along local +Z (_slope_dir)
		_chevrons.clear()
		var chev_count := maxi(3, int(floor(_size.z / 2.6)))
		_chevron_spacing = _size.z / float(chev_count)
		var arm_len := clampf(_size.x * 0.34, 0.65, 2.2)
		var arm_mesh := MeshKit.make_beveled_box(Vector3(arm_len, 0.04, 0.18), 0.015)

		for i in range(chev_count):
			var holder := MeshInstance3D.new()
			holder.name = "SpeedChevron_%d" % i
			holder.position = Vector3(0.0, _size.y * 0.5 + 0.055, 0.0)
			body.add_child(holder)

			# V-shaped chevron pointing along +Z
			ThemeFactory._add_mesh(
				holder,
				arm_mesh,
				chev_mat,
				Vector3(-arm_len * 0.34, 0.0, -arm_len * 0.18),
				Vector3(0.0, -32.0, 0.0),
				Vector3.ONE,
				false
			)
			ThemeFactory._add_mesh(
				holder,
				arm_mesh,
				chev_mat,
				Vector3(arm_len * 0.34, 0.0, -arm_len * 0.18),
				Vector3(0.0, 32.0, 0.0),
				Vector3.ONE,
				false
			)
			_chevrons.append(holder)

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		var xform := Transform3D(_basis, _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform

	func is_point_safe(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		var lp := to_local(world_pos) if is_inside_tree() else (Transform3D(_basis, _origin).affine_inverse() * world_pos)
		return (
			absf(lp.x) <= _size.x * 0.5 + 1.2
			and absf(lp.z) <= _size.z * 0.5 + 1.2
			and lp.y >= _size.y * 0.5 - 1.5
			and lp.y <= _size.y * 0.5 + 8.0
		)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_time += delta

		# Scroll chevrons along local +Z (_slope_dir)
		var half_z := _size.z * 0.5
		var scroll := fposmod(_time * 4.8, _chevron_spacing)
		for i in range(_chevrons.size()):
			var z_pos := -half_z + fposmod(float(i) * _chevron_spacing + scroll, _size.z)
			var chev := _chevrons[i]
			chev.position.z = z_pos
			var edge_fade := clampf((half_z - absf(z_pos)) / 1.1, 0.0, 1.0)
			chev.visible = edge_fade > 0.05

		var player := _resolve_player()
		if player == null or not _is_climbing(player):
			return
		var ppos := _get_player_pos(player)
		if not ppos.is_finite():
			return

		var lp := to_local(ppos)
		if (
			absf(lp.x) > _size.x * 0.5 + 0.45
			or absf(lp.z) > _size.z * 0.5 + 0.45
		):
			return
		var dy := lp.y - (_size.y * 0.5)
		if dy < -0.35 or dy > 2.25:
			return

		# Preserve forward momentum and impart thrilling low-friction glide along _slope_dir
		var glide_dv := _slope_dir * (_glide_accel * delta)
		if not glide_dv.is_finite():
			return
		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				var cur_along := rb.linear_velocity.dot(_slope_dir)
				if cur_along < _max_slide_speed:
					rb.linear_velocity += glide_dv
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			if cb.velocity.dot(_slope_dir) < _max_slide_speed:
				cb.velocity += glide_dv


static func spawn_ice_slide_zone(
	parent: Node3D,
	origin: Vector3,
	size: Vector3,
	slope_dir: Vector3 = Vector3(0, 0, -1),
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	var node := IceSlideZoneObstacle.new()
	node.name = str(cfg.get("name", "IceSlideZone"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, size, slope_dir, theme, cfg)
	return node
