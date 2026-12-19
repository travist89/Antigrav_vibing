extends Node3D

## Reusable Jolt-safe themed monster for Levels 1–10.
## Supports two behaviors:
##  - BITER: patrols -> chases -> latches onto the player's leg/body via safe
##    transform tracking (zero reparent, zero physics joints), tugs downhill,
##    sprays continuous red liquid via player.spawn_red_burst(), and shakes off cleanly.
##  - PATROL_KNOCKBACK: larger themed guardian patrolling across the hill slope
##    that delivers a slapstick clamped knockback shove + red burst on contact.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")

enum MonsterBehavior {
	BITER = 0,
	PATROL_KNOCKBACK = 1,
}

enum State {
	PATROL = 0,
	CHASE = 1,
	LATCHED = 2,
	COOLDOWN = 3,
}

@export var behavior: int = MonsterBehavior.BITER
@export var monster_name: String = "Hill Creature"
@export var patrol_radius: float = 4.5
@export var move_speed: float = 3.8
@export var detect_radius: float = 7.5
@export var latch_duration: float = 1.8
@export var bite_cooldown: float = 2.6
@export var tug_force: float = 34.0
@export var knockback_impulse: float = 18.0
@export var hit_radius: float = 1.05
@export var shake_linear_threshold: float = 11.5
@export var bleed_interval: float = 0.16

var _level_ref: Node3D = null
var _player: Node3D = null
var _home_pos: Vector3 = Vector3.ZERO
var _state: int = State.PATROL
var _phase: float = 0.0
var _anim_time: float = 0.0
var _latch_timer: float = 0.0
var _cooldown_timer: float = 0.0
var _bleed_timer: float = 0.0
var _latched_body: RigidBody3D = null
var _latch_local_offset: Vector3 = Vector3.ZERO
var _visual_root: Node3D = null
var _body: StaticBody3D = null
var _body_layer: int = 1
var _solid_radius: float = 0.65


func setup(level_node: Node3D, visual: Node3D, home_pos: Vector3, cfg: Dictionary = {}) -> void:
	_level_ref = level_node
	_home_pos = home_pos
	global_position = home_pos
	_phase = randf_range(0.0, TAU)

	behavior = int(cfg.get("behavior", MonsterBehavior.BITER))
	monster_name = str(cfg.get("name", "Hill Creature"))
	patrol_radius = float(cfg.get("patrol_radius", 4.5))
	move_speed = float(cfg.get("move_speed", 3.8 if behavior == MonsterBehavior.BITER else 2.8))
	detect_radius = float(cfg.get("detect_radius", 7.8 if behavior == MonsterBehavior.BITER else 6.0))
	latch_duration = float(cfg.get("latch_duration", 1.8))
	bite_cooldown = float(cfg.get("cooldown", 2.6))
	tug_force = float(cfg.get("tug_force", 34.0))
	knockback_impulse = float(cfg.get("knockback_impulse", 18.0))
	hit_radius = float(cfg.get("hit_radius", 0.95 if behavior == MonsterBehavior.BITER else 1.45))

	if is_instance_valid(_visual_root):
		_visual_root.queue_free()
	_visual_root = visual
	if is_instance_valid(_visual_root):
		add_child(_visual_root)
	_build_collision_body()
	# Ensure biters can reach the player's limbs cleanly right at the outer surface of their tight collider.
	if behavior == MonsterBehavior.BITER:
		hit_radius = maxf(hit_radius, _solid_radius + 0.55)


func _build_collision_body() -> void:
	## Hard, exact 1:1 per-mesh compound StaticBody3D collider so the player
	## NEVER clips inside moving monsters.
	if is_instance_valid(_body):
		_body.queue_free()
	_body = StaticBody3D.new()
	_body.name = "MonsterCollider"
	_body.collision_layer = _body_layer
	_body.collision_mask = 0
	var pmat := PhysicsMaterial.new()
	pmat.friction = 0.72
	pmat.bounce = 0.16
	_body.physics_material_override = pmat
	var count := ExactColliderBuilder.populate_exact_colliders(_body, _visual_root, 0.14, 18)
	var aabb := _compute_visual_aabb(_visual_root)
	_solid_radius = clampf(maxf(aabb.size.x, aabb.size.z) * 0.5, 0.35, 2.2)
	if count == 0:
		var box := BoxShape3D.new()
		box.size = Vector3(maxf(aabb.size.x, 0.5), maxf(aabb.size.y, 0.5), maxf(aabb.size.z, 0.5))
		var cs := CollisionShape3D.new()
		cs.shape = box
		cs.position = Vector3(aabb.get_center().x, maxf(aabb.get_center().y, box.size.y * 0.5), aabb.get_center().z)
		_body.add_child(cs)
	_visual_root.add_child(_body)


func _compute_visual_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	if not is_instance_valid(root):
		return result
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var rel := _relative_xform(mi, self)
			var box := rel * mi.mesh.get_aabb()
			if first:
				result = box
				first = false
			else:
				result = result.merge(box)
	return result


func _relative_xform(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _set_body_solid(solid: bool) -> void:
	if is_instance_valid(_body):
		_body.collision_layer = _body_layer if solid else 0


func set_player(player_node: Node3D) -> void:
	_player = player_node


func reset_monster() -> void:
	_state = State.PATROL
	_latched_body = null
	_latch_timer = 0.0
	_cooldown_timer = 0.0
	_bleed_timer = 0.0
	global_position = _home_pos
	_set_body_solid(true)


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_anim_time += delta
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

	if not _is_player_climbing():
		if _state == State.LATCHED:
			_detach()
		_step_patrol(delta)
		return

	var target_body := _find_nearest_player_body()
	if target_body == null:
		_step_patrol(delta)
		return

	# Distance culling when far away from player for smooth frame rate across 550m climbs.
	var dist_sq := global_position.distance_squared_to(target_body.global_position)
	if _state != State.LATCHED and dist_sq > 1400.0:
		return

	if behavior == MonsterBehavior.PATROL_KNOCKBACK:
		_step_patrol_knockback(delta, target_body)
	else:
		_step_biter(delta, target_body)

	# Hard anti-clip separation: if the player is pushed against a solid patrolling monster,
	# reject inward velocity and push out cleanly so the player NEVER enters the monster body.
	if _state != State.LATCHED and is_instance_valid(_body) and _body.collision_layer != 0:
		_enforce_no_clip()

	# Lively bob/wiggle animation on the visual mesh.
	if is_instance_valid(_visual_root):
		var spd := 12.0 if _state == State.LATCHED else (8.0 if _state == State.CHASE else 4.5)
		_visual_root.position.y = absf(sin(_anim_time * spd + _phase)) * (0.14 if behavior == MonsterBehavior.BITER else 0.10)
		_visual_root.rotation.z = sin(_anim_time * spd * 0.8 + _phase) * (0.18 if _state == State.LATCHED else 0.08)


func _step_biter(delta: float, target_body: RigidBody3D) -> void:
	match _state:
		State.PATROL:
			_step_patrol(delta)
			if _cooldown_timer <= 0.0 and global_position.distance_to(target_body.global_position) <= detect_radius:
				_state = State.CHASE
		State.CHASE:
			var to_t := target_body.global_position - global_position
			var dist := to_t.length()
			if dist > detect_radius * 1.45:
				_state = State.PATROL
				return
			if dist <= hit_radius:
				_enter_latch(target_body)
				return
			var dir := to_t.normalized()
			var next_pos := global_position + dir * (move_speed * 1.35 * delta)
			next_pos.y = _sample_ground_y(next_pos.x, next_pos.z, next_pos.y) + 0.12
			if next_pos.is_finite():
				global_position = next_pos
			_face_dir(dir)
		State.LATCHED:
			if not is_instance_valid(_latched_body):
				_detach()
				return
			_latch_timer -= delta
			if _latch_timer <= 0.0 or _latched_body.linear_velocity.length() > shake_linear_threshold:
				_detach()
				return
			var next_p := _latched_body.global_position + _latch_local_offset
			if next_p.is_finite():
				global_position = next_p
			# Downhill & lateral slapstick tug (strictly clamped).
			var tug := Vector3(sin(_anim_time * 11.0 + _phase) * 0.45, -0.15, 0.90).normalized() * minf(tug_force, 180.0)
			if tug.is_finite():
				_latched_body.apply_central_force(tug)
			# Continuous liquid red spray while latched!
			_bleed_timer += delta
			if _bleed_timer >= maxf(0.08, bleed_interval):
				_bleed_timer = 0.0
				if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
					_player.spawn_red_burst(global_position, 3, 2.2)
		State.COOLDOWN:
			_step_patrol(delta)
			if _cooldown_timer <= 0.0:
				_state = State.PATROL


func _enforce_no_clip() -> void:
	if not is_instance_valid(_player):
		return
	var min_sep := _solid_radius + 0.42
	for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
		var candidate: Variant = _player.get(prop)
		if candidate is RigidBody3D and is_instance_valid(candidate):
			var rb := candidate as RigidBody3D
			if not rb.visible or rb.freeze:
				continue
			var delta_vec := rb.global_position - global_position
			var dy := delta_vec.y
			if dy < -0.5 or dy > 2.4:
				continue
			var horiz := Vector3(delta_vec.x, 0.0, delta_vec.z)
			var dist := horiz.length()
			if dist < min_sep:
				var push_dir := (horiz / dist) if dist > 0.02 else Vector3(0.0, 0.0, 1.0)
				var overlap := min_sep - dist
				rb.global_position += push_dir * (overlap + 0.04)
				var inward := rb.linear_velocity.dot(-push_dir)
				if inward > 0.0:
					rb.linear_velocity += push_dir * (inward + 2.8)


func _step_patrol_knockback(delta: float, target_body: RigidBody3D) -> void:
	_step_patrol(delta)
	if _cooldown_timer > 0.0:
		return
	var dist := global_position.distance_to(target_body.global_position)
	if dist <= maxf(hit_radius, _solid_radius + 0.65):
		_cooldown_timer = bite_cooldown
		var push_dir := (target_body.global_position - global_position)
		push_dir.y = 0.0
		if push_dir.length_squared() < 0.01:
			push_dir = Vector3(0.0, 0.0, 1.0)
		push_dir = (push_dir.normalized() + Vector3(0.0, 0.58, 0.35)).normalized()
		var imp := push_dir * clampf(knockback_impulse * 1.25, 10.0, 52.0)
		# Apply knockback across ALL active player rigid bodies so the heavy third leg doesn't anchor them!
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze and imp.is_finite():
					rb.sleeping = false
					rb.apply_central_impulse(imp * (0.65 if rb != target_body else 1.0))
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(target_body.global_position, 10, 3.2)


func _step_patrol(delta: float) -> void:
	var target_x := _home_pos.x + sin(_anim_time * (move_speed * 0.32) + _phase) * patrol_radius
	var target_z := _home_pos.z + cos(_anim_time * (move_speed * 0.22) + _phase) * (patrol_radius * 0.35)
	var target_y := _sample_ground_y(target_x, target_z, _home_pos.y)
	var dest := Vector3(target_x, target_y, target_z)
	var diff := dest - global_position
	var step := move_speed * delta
	if diff.length() > step and diff.length_squared() > 0.001:
		var next_p := global_position + diff.normalized() * step
		next_p.y = _sample_ground_y(next_p.x, next_p.z, next_p.y)
		if next_p.is_finite():
			global_position = next_p
		_face_dir(diff)
	elif dest.is_finite():
		global_position = dest


func _enter_latch(target_body: RigidBody3D) -> void:
	_state = State.LATCHED
	_set_body_solid(false)
	_latched_body = target_body
	_latch_timer = latch_duration
	_bleed_timer = 0.0
	var off := (global_position - target_body.global_position)
	if off.length() > 0.55:
		off = off.normalized() * 0.55
	_latch_local_offset = off
	if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
		_player.spawn_red_burst(global_position, 8, 2.8)


func _detach() -> void:
	_latched_body = null
	_state = State.COOLDOWN
	_cooldown_timer = bite_cooldown
	var gy := _sample_ground_y(global_position.x, global_position.z, _home_pos.y)
	global_position.y = gy
	_set_body_solid(true)


func _face_dir(dir: Vector3) -> void:
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() > 0.001:
		rotation.y = atan2(flat.x, flat.z)


func _sample_ground_y(x: float, z: float, fallback_y: float) -> float:
	if is_instance_valid(_level_ref) and _level_ref.has_method("sample_surface_y"):
		return float(_level_ref.sample_surface_y(x, z))
	return fallback_y


func _is_player_climbing() -> bool:
	if not is_instance_valid(_player):
		return false
	if _player.has_method("get_player_state"):
		return int(_player.get_player_state()) == 0
	return true


func _find_nearest_player_body() -> RigidBody3D:
	if not is_instance_valid(_player):
		return null
	var best: RigidBody3D = null
	var best_d := INF
	for prop in ["broken_shin", "giant_foot", "giant_thigh", "torso"]:
		var candidate: Variant = _player.get(prop)
		if candidate is RigidBody3D and is_instance_valid(candidate):
			var rb := candidate as RigidBody3D
			if not rb.visible or rb.freeze:
				continue
			var d := global_position.distance_squared_to(rb.global_position)
			if d < best_d:
				best_d = d
				best = rb
	return best
