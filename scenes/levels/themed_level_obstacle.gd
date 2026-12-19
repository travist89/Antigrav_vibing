extends Node3D

## Reusable Jolt-safe dynamic themed obstacle for Levels 1–10.
## Archetypes:
##  - SWEEPER_BAR: oscillating/rotating barrier beam across the path (knocks player sideways)
##  - MOVING_CROSSER: themed vehicle/prop gliding back and forth across the path (cable car, snowplow, etc.)
##  - GEYSER_BOUNCE: periodic upward launch burst (lava geyser, steam vent, giant leaf bounce, Bifrost pulse)
##  - WIND_CONVEYOR: directional push zone (blizzard gust, escalator conveyor belt, Martian dust devil)

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")

enum ObstacleKind {
	SWEEPER_BAR = 0,
	MOVING_CROSSER = 1,
	GEYSER_BOUNCE = 2,
	WIND_CONVEYOR = 3,
}

@export var kind: int = ObstacleKind.MOVING_CROSSER
@export var speed: float = 2.4
@export var travel_span: float = 5.0
@export var knock_impulse: float = 16.0
@export var zone_radius: float = 2.6
@export var push_direction: Vector3 = Vector3(1.0, 0.0, 0.4)
@export var push_force: float = 52.0
@export var burst_interval: float = 3.2

var _player: Node3D = null
var _home_pos: Vector3 = Vector3.ZERO
var _visual_root: Node3D = null
var _body: StaticBody3D = null
var _solid_half_extents: Vector3 = Vector3(0.8, 0.8, 0.8)
var _solid_center_local: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _phase: float = 0.0
var _hit_cooldown: float = 0.0


func setup(visual: Node3D, home_pos: Vector3, cfg: Dictionary = {}) -> void:
	_home_pos = home_pos
	global_position = home_pos
	_phase = randf_range(0.0, TAU)

	kind = int(cfg.get("kind", ObstacleKind.MOVING_CROSSER))
	speed = float(cfg.get("speed", 2.4))
	travel_span = float(cfg.get("travel_span", 5.0))
	knock_impulse = float(cfg.get("knock_impulse", 16.0))
	zone_radius = float(cfg.get("zone_radius", 2.6))
	push_direction = (cfg.get("push_direction", Vector3(1.0, 0.0, 0.4)) as Vector3).normalized()
	push_force = float(cfg.get("push_force", 52.0))
	burst_interval = float(cfg.get("burst_interval", 3.2))

	if is_instance_valid(_visual_root):
		_visual_root.queue_free()
	_visual_root = visual
	if is_instance_valid(_visual_root):
		add_child(_visual_root)
	_build_collision_body()


func _build_collision_body() -> void:
	## Hard, exact 1:1 per-mesh compound StaticBody3D collider matching the obstacle's
	## actual 3D structure so the player NEVER clips inside solid moving obstacles.
	## WIND_CONVEYOR: pass-through vortex/belt zone (punishing launch/shove forces).
	if kind == ObstacleKind.WIND_CONVEYOR or not is_instance_valid(_visual_root):
		return
	if is_instance_valid(_body):
		_body.queue_free()

	_body = StaticBody3D.new()
	_body.name = "ObstacleCollider"
	_body.collision_layer = 1
	_body.collision_mask = 0
	var pmat := PhysicsMaterial.new()
	pmat.friction = 0.72
	pmat.bounce = 0.22
	_body.physics_material_override = pmat

	var aabb := _compute_visual_aabb(_visual_root)
	_solid_half_extents = Vector3(
		clampf(aabb.size.x * 0.5, 0.3, 6.0),
		clampf(aabb.size.y * 0.5, 0.3, 3.5),
		clampf(aabb.size.z * 0.5, 0.3, 6.0)
	)
	_solid_center_local = aabb.get_center()

	if kind == ObstacleKind.GEYSER_BOUNCE:
		# Solid crater/base only (erupting plume launches the player skyward).
		var base_h := clampf(aabb.size.y * 0.22, 0.25, 0.65)
		var base_r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.42, 0.45, 1.35)
		var cyl := CylinderShape3D.new()
		cyl.radius = base_r
		cyl.height = base_h
		var cs := CollisionShape3D.new()
		cs.shape = cyl
		cs.position = Vector3(0.0, base_h * 0.5, 0.0)
		_body.add_child(cs)
		add_child(_body)
	else:
		var count := ExactColliderBuilder.populate_exact_colliders(_body, _visual_root, 0.14, 20)
		if count == 0 and aabb.size.length() > 0.05:
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(aabb.size.x, 0.4), maxf(aabb.size.y, 0.4), maxf(aabb.size.z, 0.4))
			var cs2 := CollisionShape3D.new()
			cs2.shape = box
			cs2.position = aabb.get_center()
			_body.add_child(cs2)
		_visual_root.add_child(_body)


func _compute_visual_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var xf := Transform3D.IDENTITY
			var cur: Node = mi
			while cur != null and cur != root:
				if cur is Node3D:
					xf = (cur as Node3D).transform * xf
				cur = cur.get_parent()
			var box := xf * mi.mesh.get_aabb()
			if first:
				result = box
				first = false
			else:
				result = result.merge(box)
	return result


func set_player(player_node: Node3D) -> void:
	_player = player_node


func reset_obstacle() -> void:
	_time = 0.0
	_hit_cooldown = 0.0
	global_position = _home_pos
	if is_instance_valid(_visual_root):
		_visual_root.position = Vector3.ZERO
		_visual_root.rotation = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	# Distance culling for smooth frame rate with dense obstacle counts on 550m+ climbs.
	var t_cull := _get_player_torso()
	if t_cull != null and global_position.distance_squared_to(t_cull.global_position) > 3600.0:
		return
	_time += delta
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

	match kind:
		ObstacleKind.SWEEPER_BAR:
			if is_instance_valid(_visual_root):
				_visual_root.rotation.y = sin(_time * speed + _phase) * 1.15
			_enforce_obstacle_no_clip()
			_check_knock_player(Vector3(cos(_time * speed + _phase), 0.48, 0.32).normalized())

		ObstacleKind.MOVING_CROSSER:
			var offset_x := sin(_time * speed + _phase) * travel_span
			if is_instance_valid(_visual_root):
				_visual_root.position.x = offset_x
			var vel_sign := 1.0 if cos(_time * speed + _phase) >= 0.0 else -1.0
			_enforce_obstacle_no_clip()
			_check_knock_player(Vector3(vel_sign, 0.50, 0.28).normalized(), _home_pos + Vector3(offset_x, 0.0, 0.0))

		ObstacleKind.GEYSER_BOUNCE:
			var cycle := fmod(_time + _phase, maxf(1.2, burst_interval))
			var erupting := cycle < 1.15
			if is_instance_valid(_visual_root):
				var sy := 1.0 + (2.15 if erupting else 0.08 * sin(_time * 6.0))
				_visual_root.scale = Vector3(1.0, lerpf(_visual_root.scale.y, sy, clampf(delta * 10.0, 0.0, 1.0)), 1.0)
			if erupting:
				_launch_player_geyser()

		ObstacleKind.WIND_CONVEYOR:
			if is_instance_valid(_visual_root):
				_visual_root.rotation.y += delta * speed * 2.2
			_apply_punishing_wind_vortex()


func _enforce_obstacle_no_clip() -> void:
	## Hard anti-penetration push-out in obstacle local space so moving crossers &
	## sweeper bars NEVER allow the player's RigidBody3Ds to clip inside them.
	if not is_instance_valid(_visual_root) or not is_instance_valid(_player):
		return
	var inv_xf := _visual_root.global_transform.affine_inverse()
	var pad := Vector3(0.36, 0.25, 0.36)
	var half := _solid_half_extents + pad
	for rb in _get_all_player_bodies():
		var lp := inv_xf * rb.global_position - _solid_center_local
		if absf(lp.x) < half.x and absf(lp.y) < half.y and absf(lp.z) < half.z:
			var dx := half.x - absf(lp.x)
			var dy := half.y - absf(lp.y)
			var dz := half.z - absf(lp.z)
			var push_local := Vector3.ZERO
			if dx <= dy and dx <= dz:
				push_local.x = (dx + 0.05) * (1.0 if lp.x >= 0.0 else -1.0)
			elif dz <= dx and dz <= dy:
				push_local.z = (dz + 0.05) * (1.0 if lp.z >= 0.0 else -1.0)
			else:
				push_local.y = (dy + 0.05) * (1.0 if lp.y >= 0.0 else -1.0)
			var push_world := _visual_root.global_transform.basis * push_local
			if push_world.is_finite():
				rb.global_position += push_world
				var n := push_world.normalized()
				var inward := rb.linear_velocity.dot(-n)
				if inward > 0.0:
					rb.linear_velocity += n * (inward + 3.5)


func _launch_player_geyser() -> void:
	## Punishing geyser / steam vent / lightning / bounce launch across ALL player bodies —
	## blasts you high into the air with sideways risk of blowing you off the climb!
	if _hit_cooldown > 0.0 or not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	var dist_xz := Vector2(torso.global_position.x - _home_pos.x, torso.global_position.z - _home_pos.z).length()
	var dy := torso.global_position.y - _home_pos.y
	if dist_xz <= maxf(zone_radius, 2.8) and dy >= -1.2 and dy <= 6.5:
		_hit_cooldown = 0.65
		var side_sign := 1.0 if sin(_time * 7.3 + _phase) >= 0.0 else -1.0
		var up_mag := clampf(knock_impulse * 2.85, 48.0, 76.0)
		var side_mag := clampf(knock_impulse * 1.25, 18.0, 32.0)
		var back_mag := clampf(knock_impulse * 0.90, 12.0, 24.0)
		for rb in _get_all_player_bodies():
			var mass_scale := clampf(rb.mass / 3.8, 0.75, 1.55)
			var imp := Vector3(side_sign * side_mag, up_mag, back_mag) * mass_scale
			if imp.is_finite():
				rb.sleeping = false
				rb.apply_central_impulse(imp)
			var spin := Vector3(side_sign * 13.0, 9.5, -side_sign * 12.0) * mass_scale
			if spin.is_finite():
				rb.apply_torque_impulse(spin)


func _check_knock_player(dir: Vector3, center: Vector3 = _home_pos) -> void:
	if _hit_cooldown > 0.0 or not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	if torso.global_position.distance_to(center) <= zone_radius:
		_hit_cooldown = 0.75
		var base_imp := dir.normalized() * clampf(knock_impulse * 1.45, 12.0, 48.0)
		for rb in _get_all_player_bodies():
			var mass_scale := clampf(rb.mass / 3.8, 0.7, 1.35)
			var imp := base_imp * mass_scale
			if imp.is_finite():
				rb.sleeping = false
				rb.apply_central_impulse(imp)


func _apply_punishing_wind_vortex() -> void:
	## Punishing twister / dust devil / blizzard gust / reverse conveyor across ALL player bodies!
	## Swirling vortices (lateral push_direction) lift the player UPWARD and fling them sideways,
	## creating real danger of being blown right off the climb.
	if not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	var to_p := torso.global_position - _home_pos
	var dist_xz := Vector2(to_p.x, to_p.z).length()
	var effective_r := maxf(zone_radius * 1.85, 4.5)
	if dist_xz <= effective_r and to_p.y >= -2.0 and to_p.y <= 14.0:
		var is_twister := absf(push_direction.x) > 0.30
		var proximity := clampf(1.0 - (dist_xz / effective_r) * 0.45, 0.45, 1.0)
		for rb in _get_all_player_bodies():
			rb.sleeping = false
			var mass_scale := clampf(rb.mass / 3.8, 0.75, 1.55)
			if is_twister:
				# Swirling upward tornado lift + violent sideways blow-off force!
				var swirl_dir := Vector3(-to_p.z, 0.0, to_p.x)
				swirl_dir = swirl_dir.normalized() if swirl_dir.length_squared() > 0.01 else Vector3.RIGHT
				var lift := Vector3.UP * clampf(push_force * 2.15, 95.0, 175.0)
				var blow := push_direction * clampf(push_force * 2.0, 90.0, 175.0)
				var swirl := swirl_dir * 65.0
				var total_f := (lift + blow + swirl) * proximity * mass_scale
				if total_f.is_finite():
					rb.apply_central_force(total_f.limit_length(320.0))
				var tq := Vector3(sin(_time * 9.0) * 14.0, 26.0, cos(_time * 9.0) * 14.0) * proximity
				if tq.is_finite():
					rb.apply_torque(tq)
			else:
				# Relentless downhill reverse-escalator conveyor shove!
				var conv_f := (push_direction * clampf(push_force * 1.45, 45.0, 165.0) + Vector3.UP * 14.0) * proximity * mass_scale
				if conv_f.is_finite():
					rb.apply_central_force(conv_f.limit_length(220.0))


func _get_all_player_bodies() -> Array[RigidBody3D]:
	var out: Array[RigidBody3D] = []
	if not is_instance_valid(_player):
		return out
	for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
		var c: Variant = _player.get(prop)
		if c is RigidBody3D and is_instance_valid(c):
			var rb := c as RigidBody3D
			if rb.visible and not rb.freeze:
				out.append(rb)
	return out


func _is_player_climbing() -> bool:
	if not is_instance_valid(_player):
		return false
	if _player.has_method("get_player_state"):
		return int(_player.get_player_state()) == 0
	return true


func _get_player_torso() -> RigidBody3D:
	if not is_instance_valid(_player):
		return null
	var t: Variant = _player.get("torso")
	if t is RigidBody3D and is_instance_valid(t):
		return t as RigidBody3D
	return null
