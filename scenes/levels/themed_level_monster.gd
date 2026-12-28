extends Node3D

## Reusable Jolt-safe themed monster for Levels 1–10.
## Supports two behaviors:
##  - BITER: patrols -> chases -> latches onto the player's leg/body via safe
##    transform tracking (zero reparent, zero physics joints), tugs downhill,
##    sprays continuous red liquid via player.spawn_red_burst(), and shakes off cleanly.
##  - PATROL_KNOCKBACK: larger themed guardian patrolling across the hill slope
##    that delivers a slapstick clamped knockback shove + red burst on contact.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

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
@export var melee_max_hp: int = 2

var _level_ref: Node3D = null
var _player: Node3D = null
var _home_pos: Vector3 = Vector3.ZERO
var _state: int = State.PATROL
var _phase: float = 0.0
var _anim_time: float = 0.0
var _latch_timer: float = 0.0
var _cooldown_timer: float = 0.0
var _bleed_timer: float = 0.0
var _punted_timer: float = 0.0
var _punt_vel: Vector3 = Vector3.ZERO
var _respawn_timer: float = 0.0
var _is_dead: bool = false
var _falling_to_death: bool = false
var _fall_vel: Vector3 = Vector3.ZERO
var _fall_timer: float = 0.0
var _ragdoll_body: RigidBody3D = null
var _ragdoll_timer: float = 0.0
var _melee_hp: int = 2
var _hit_recoil_timer: float = 0.0
var _knock_timer: float = 0.0
var _knock_vel: Vector3 = Vector3.ZERO
var _aggro_timer: float = 0.0
var _enraged_mat: StandardMaterial3D = null
var _orig_materials: Dictionary = {}
var _enraged_flash_active: bool = false
var _latched_body: RigidBody3D = null
var _latch_local_offset: Vector3 = Vector3.ZERO
var _visual_root: Node3D = null
var _body: StaticBody3D = null
var _body_layer: int = 1
var _solid_radius: float = 0.65
var _settle_frames: int = 2


func _ready() -> void:
	if not is_in_group("themed_monsters"):
		add_to_group("themed_monsters")


func setup(level_node: Node3D, visual: Node3D, home_pos: Vector3, cfg: Dictionary = {}) -> void:
	_level_ref = level_node
	_home_pos = home_pos
	global_position = home_pos
	_settle_frames = 2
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
	melee_max_hp = maxi(1, int(cfg.get("melee_hp", 2)))
	_melee_hp = melee_max_hp

	if is_instance_valid(_visual_root):
		_visual_root.queue_free()
	_visual_root = visual
	if is_instance_valid(_visual_root):
		add_child(_visual_root)
		_upgrade_monster_visual(_visual_root)
	_build_collision_body()
	if not is_in_group("themed_monsters"):
		add_to_group("themed_monsters")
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
	_punted_timer = 0.0
	_respawn_timer = 0.0
	_cleanup_ragdoll()
	_is_dead = false
	_falling_to_death = false
	_fall_vel = Vector3.ZERO
	_fall_timer = 0.0
	_melee_hp = melee_max_hp
	_hit_recoil_timer = 0.0
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_aggro_timer = 0.0
	_set_enraged_flash(false)
	_punt_vel = Vector3.ZERO
	visible = true
	rotation = Vector3.ZERO
	global_position = _home_pos
	_settle_frames = 2
	_set_body_solid(true)


func is_latched_to_player() -> bool:
	return _state == State.LATCHED and not _is_dead


func take_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
	## Called when a Young player swings a melee weapon (1–2 hits to kill biters, huge knockback!).
	## Hurting a PATROL guardian enrages it so it flashes red, chases at 1.65x speed, and slams the player!
	if _is_dead or _punted_timer > 0.0 or _respawn_timer > 0.0:
		return {"hit": false, "killed": false, "was_latched": false, "enraged": false, "name": monster_name}

	var was_latched := (_state == State.LATCHED)
	if was_latched:
		_latched_body = null
		_latch_timer = 0.0
		_state = State.COOLDOWN
		_cooldown_timer = maxf(bite_cooldown, 1.5)
		_set_body_solid(true)

	var flat_dir := Vector3(hit_dir.x, 0.0, hit_dir.z)
	if flat_dir.length_squared() < 0.01:
		flat_dir = Vector3(0.0, 0.0, -1.0)
	else:
		flat_dir = flat_dir.normalized()

	var kb := maxf(12.0, knockback_force)

	if behavior == MonsterBehavior.BITER:
		_melee_hp -= maxi(1, damage)
		if _melee_hp <= 0:
			var launch := flat_dir * clampf(kb * 0.65, 9.0, 19.0) + Vector3.UP * 6.8
			receive_cast_punt(launch)
			if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
				_player.spawn_red_burst(global_position + Vector3(0.0, 0.35, 0.0), 18, 5.0)
			return {"hit": true, "killed": true, "was_latched": was_latched, "enraged": false, "name": monster_name}

		# Non-lethal hit: crisp, grounded knockback without flying into orbit!
		_state = State.COOLDOWN
		_cooldown_timer = 1.05
		_hit_recoil_timer = 0.34
		_knock_vel = flat_dir * clampf(kb * 0.52, 7.5, 14.5) + Vector3.UP * 6.2
		_knock_timer = 0.38
		_set_body_solid(false)
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(global_position + Vector3(0.0, 0.35, 0.0), 10, 3.4)
		return {"hit": true, "killed": false, "was_latched": was_latched, "enraged": false, "name": monster_name}

	# PATROL guardian hurt -> ENRAGED AGGRO MODE (flashes angry red, chases at 1.65x speed & slams!).
	var was_enraged := _aggro_timer > 0.0
	_aggro_timer = 7.5
	_cooldown_timer = minf(_cooldown_timer, 0.30)
	_hit_recoil_timer = 0.28
	_knock_vel = flat_dir * (kb * 0.42) + Vector3.UP * 5.2
	_knock_timer = 0.24
	_set_body_solid(false)
	if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
		_player.spawn_red_burst(global_position + Vector3(0.0, 0.45, 0.0), 8, 3.2)
	if not was_enraged and is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
		_player.trigger_trick_callout("PATROL ENRAGED!", 2.2)
	return {"hit": true, "killed": false, "was_latched": false, "enraged": true, "name": monster_name}


func receive_cast_punt(impulse: Vector3) -> bool:
	## Smacking a BITER with the 3rd leg KILLS it permanently for this run (with real Jolt ragdoll + red splatter)!
	## Smacking a PATROL monster launches it as a real physics ragdoll and triggers ENRAGED AGGRO MODE if it stays on-path!
	if _is_dead or _punted_timer > 0.0 or _respawn_timer > 0.0 or is_instance_valid(_ragdoll_body):
		return false
	_state = State.PATROL
	_latched_body = null
	_latch_timer = 0.0
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_set_body_solid(false)
	var launch_vel := impulse.limit_length(22.0)
	launch_vel.y = clampf(launch_vel.y, 4.5, 9.5)
	if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
		_player.spawn_red_burst(global_position + Vector3(0.0, 0.3, 0.0), 10, 3.8)
	if behavior == MonsterBehavior.BITER:
		_is_dead = true
		_respawn_timer = 0.0
		_spawn_physics_ragdoll(launch_vel, 3.8)
		var am_sm := get_node_or_null("/root/AudioManager")
		if am_sm != null and am_sm.has_method("play_biter_smash"):
			am_sm.play_biter_smash()
		return true
	_aggro_timer = 7.5
	_respawn_timer = 2.6
	_spawn_physics_ragdoll(launch_vel * 0.72, 2.5)
	if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
		_player.trigger_trick_callout("PATROL ENRAGED!", 2.2)
	return false


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	if _settle_frames > 0:
		_settle_frames -= 1
		return
	_anim_time += delta
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

	if is_instance_valid(_ragdoll_body):
		_ragdoll_timer -= delta
		# If a punted Patrol ragdoll rolls off the path edge or into a chasm, kill it permanently!
		if not _is_dead and _is_outside_path_or_in_chasm(_ragdoll_body.global_position):
			_is_dead = true
			_respawn_timer = 0.0
			if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
				_player.trigger_trick_callout("RING OUT! %s FELL!" % monster_name.to_upper(), 1.6)
		if _ragdoll_timer <= 0.0:
			var landed_pos := _ragdoll_body.global_position
			_cleanup_ragdoll()
			if _is_dead:
				visible = false
			else:
				# Patrol recovered on solid ground where it landed (never teleports back if it fell off!)
				global_position = Vector3(landed_pos.x, _sample_ground_y(landed_pos.x, landed_pos.z, landed_pos.y) + 0.06, landed_pos.z)
				rotation = Vector3.ZERO
				_respawn_timer = 0.0
				_set_body_solid(true)
		return

	if _is_dead:
		return

	if _respawn_timer > 0.0:
		_respawn_timer = maxf(0.0, _respawn_timer - delta)
		if _respawn_timer <= 0.0:
			var keep_aggro := _aggro_timer
			reset_monster()
			if keep_aggro > 0.0 and behavior == MonsterBehavior.PATROL_KNOCKBACK:
				_aggro_timer = 7.5
		return

	if _knock_timer > 0.0:
		_knock_timer = maxf(0.0, _knock_timer - delta)
		_knock_vel.y -= 28.0 * delta
		var next_pos := global_position + _knock_vel * delta
		if _is_outside_path_or_in_chasm(next_pos):
			global_position = next_pos
			_begin_fall_to_death(_knock_vel)
			return
		var gy := _sample_ground_y(next_pos.x, next_pos.z, next_pos.y)
		if next_pos.y <= gy:
			next_pos.y = gy + 0.06
			_knock_vel.y = maxf(0.0, -_knock_vel.y * 0.25)
			_knock_vel.x *= 0.72
			_knock_vel.z *= 0.72
		if next_pos.is_finite():
			global_position = next_pos
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = -0.52 * clampf(_knock_timer / 0.45, 0.0, 1.0)
		if _knock_timer <= 0.0:
			_knock_vel = Vector3.ZERO
			if _is_outside_path_or_in_chasm(global_position):
				_begin_fall_to_death(Vector3(0.0, -4.0, 0.0))
				return
			global_position.y = _sample_ground_y(global_position.x, global_position.z, global_position.y) + 0.06
			_set_body_solid(true)
		return

	if _aggro_timer > 0.0:
		_aggro_timer = maxf(0.0, _aggro_timer - delta)
		_set_enraged_flash(_aggro_timer > 0.0 and sin(_anim_time * 18.0) > 0.0)
	elif _enraged_flash_active:
		_set_enraged_flash(false)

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

	# NPCs obey the exact same map ground layout, edges, and chasms as the player!
	if _state != State.LATCHED and _is_outside_path_or_in_chasm(global_position):
		_begin_fall_to_death(Vector3(0.0, -3.5, 0.0))
		return

	# Hard anti-clip separation: if the player is pushed against a solid patrolling monster,
	# reject inward velocity and push out cleanly so the player NEVER enters the monster body.
	if _state != State.LATCHED and is_instance_valid(_body) and _body.collision_layer != 0:
		_enforce_no_clip()

	# Lively bob/wiggle animation on the visual mesh.
	if _hit_recoil_timer > 0.0:
		_hit_recoil_timer = maxf(0.0, _hit_recoil_timer - delta)
	if is_instance_valid(_visual_root):
		var spd := 12.0 if _state == State.LATCHED else (8.0 if _state == State.CHASE else 4.5)
		_visual_root.position.y = absf(sin(_anim_time * spd + _phase)) * (0.14 if behavior == MonsterBehavior.BITER else 0.10)
		var recoil_tilt := (_hit_recoil_timer / 0.26) * 0.55 if _hit_recoil_timer > 0.0 else 0.0
		_visual_root.rotation.x = -recoil_tilt
		_visual_root.rotation.z = sin(_anim_time * spd * 0.8 + _phase) * (0.18 if _state == State.LATCHED else 0.08)


func _is_outside_path_or_in_chasm(pos: Vector3) -> bool:
	if not is_instance_valid(_level_ref) or not _level_ref.has_method("sample_spine"):
		return false
	# 1. Check if inside any carved chasm gap on the level!
	var chasms_var: Variant = _level_ref.get("_planned_chasms")
	if chasms_var is Array:
		for ch in chasms_var:
			if ch is Dictionary:
				var z_start := float(ch.get("z_start", 0.0))
				var z_end := float(ch.get("z_end", 0.0))
				if pos.z < z_start - 0.35 and pos.z > z_end + 0.35:
					return true
	# 2. Check if knocked or walked off the path edge!
	var sp: Dictionary = _level_ref.sample_spine(pos.z)
	var cx := float(sp.get("x", 0.0))
	var hw := float(sp.get("half_width", 5.5))
	var margin := float(_level_ref.get("off_path_margin")) if _level_ref.get("off_path_margin") != null else 0.75
	if absf(pos.x - cx) > hw + margin + 0.35:
		return true
	return false


func _begin_fall_to_death(initial_vel: Vector3) -> void:
	if _falling_to_death or is_instance_valid(_ragdoll_body):
		return
	_falling_to_death = true
	_is_dead = true
	_respawn_timer = 0.0
	_punted_timer = 0.0
	_knock_timer = 0.0
	_aggro_timer = 0.0
	_latched_body = null
	_latch_timer = 0.0
	_set_enraged_flash(false)
	_set_body_solid(false)
	var v := initial_vel
	if is_instance_valid(_level_ref) and _level_ref.has_method("sample_spine"):
		var sp_fall: Dictionary = _level_ref.sample_spine(global_position.z)
		var cx_fall := float(sp_fall.get("x", 0.0))
		var hw_fall := float(sp_fall.get("half_width", 5.5))
		if absf(global_position.x - cx_fall) > hw_fall:
			var out_sign := 1.0 if global_position.x >= cx_fall else -1.0
			v.x = out_sign * maxf(absf(v.x), 6.5)
	_spawn_physics_ragdoll(v, 3.8)
	var am_fall := get_node_or_null("/root/AudioManager")
	if am_fall != null and am_fall.has_method("play_biter_smash"):
		am_fall.play_biter_smash()
	if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
		_player.trigger_trick_callout("RING OUT! %s FELL!" % monster_name.to_upper(), 1.6)


func _spawn_physics_ragdoll(launch_vel: Vector3, duration: float) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	_cleanup_ragdoll()
	var rb := RigidBody3D.new()
	rb.name = "MonsterRagdoll_" + monster_name.replace(" ", "")
	rb.mass = 2.4 if behavior == MonsterBehavior.BITER else 6.0
	rb.collision_layer = 8   # Never blocks the player
	rb.collision_mask = 1    # Collides solidly with ALL terrain, walls & cliffs (zero ground clipping!)
	rb.continuous_cd = true
	rb.linear_damp = 0.60
	rb.angular_damp = 0.55
	var pmat := PhysicsMaterial.new()
	pmat.bounce = 0.08
	pmat.friction = 0.85
	rb.physics_material_override = pmat

	var rad := clampf(_solid_radius * 0.72, 0.44, 1.05)
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = rad
	col.shape = sph
	rb.add_child(col)

	get_parent().add_child(rb)
	rb.global_position = global_position + Vector3(0.0, rad + 0.12, 0.0)
	rb.linear_velocity = launch_vel
	rb.angular_velocity = Vector3(
		randf_range(-9.0, 9.0),
		randf_range(-11.0, 11.0),
		randf_range(-9.0, 9.0)
	)

	if is_instance_valid(_visual_root):
		_visual_root.reparent(rb, false)
		_visual_root.position = Vector3(0.0, -rad, 0.0)
		_visual_root.rotation = Vector3.ZERO

	_ragdoll_body = rb
	_ragdoll_timer = maxf(0.8, duration)


func _cleanup_ragdoll() -> void:
	if is_instance_valid(_ragdoll_body):
		if is_instance_valid(_visual_root) and _visual_root.get_parent() == _ragdoll_body:
			_visual_root.reparent(self, false)
			_visual_root.position = Vector3.ZERO
			_visual_root.rotation = Vector3.ZERO
		_ragdoll_body.queue_free()
	_ragdoll_body = null
	_ragdoll_timer = 0.0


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
	var is_enraged := _aggro_timer > 0.0
	if is_enraged:
		var to_t := target_body.global_position - global_position
		var flat_to := Vector3(to_t.x, 0.0, to_t.z)
		if flat_to.length_squared() > 0.04:
			var chase_dir := flat_to.normalized()
			var next_p := global_position + chase_dir * (move_speed * 1.65 * delta)
			next_p.y = _sample_ground_y(next_p.x, next_p.z, next_p.y)
			if next_p.is_finite():
				global_position = next_p
			_face_dir(chase_dir)
	else:
		_step_patrol(delta)

	if _cooldown_timer > 0.0:
		return
	var contact_range := maxf(hit_radius, _solid_radius + (0.80 if is_enraged else 0.65))
	var dist := global_position.distance_to(target_body.global_position)
	if dist <= contact_range:
		_cooldown_timer = 1.45 if is_enraged else bite_cooldown
		var push_dir := (target_body.global_position - global_position)
		push_dir.y = 0.0
		if push_dir.length_squared() < 0.01:
			push_dir = Vector3(0.0, 0.0, 1.0)
		push_dir = (push_dir.normalized() + Vector3(0.0, 0.62 if is_enraged else 0.58, 0.35)).normalized()
		var kb_mult := 1.65 if is_enraged else 1.25
		var imp := push_dir * clampf(knockback_impulse * kb_mult, 12.0, 56.0)
		# Apply knockback across ALL active player rigid bodies so the heavy third leg doesn't anchor them!
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze and imp.is_finite():
					rb.sleeping = false
					rb.apply_central_impulse(imp * (0.65 if rb != target_body else 1.0))
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(target_body.global_position, 14 if is_enraged else 10, 3.8 if is_enraged else 3.2)
		if is_instance_valid(_player) and _player.has_method("take_hazard_damage"):
			_player.take_hazard_damage("moving_obstacle")
		var am_bonk := get_node_or_null("/root/AudioManager")
		if am_bonk != null and am_bonk.has_method("play_patrol_bonk"):
			am_bonk.play_patrol_bonk()
		if is_enraged and is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("PATROL ENRAGED!", 1.8)


func _set_enraged_flash(active: bool) -> void:
	if active == _enraged_flash_active:
		return
	_enraged_flash_active = active
	if not is_instance_valid(_visual_root):
		return
	if active:
		if _enraged_mat == null:
			_enraged_mat = StandardMaterial3D.new()
			_enraged_mat.albedo_color = Color(1.0, 0.14, 0.10)
			_enraged_mat.roughness = 0.35
			_enraged_mat.emission_enabled = true
			_enraged_mat.emission = Color(1.0, 0.10, 0.06)
			_enraged_mat.emission_energy_multiplier = 2.0
		var stack: Array[Node] = [_visual_root]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			for ch in n.get_children():
				stack.append(ch)
			if n is MeshInstance3D:
				var mi := n as MeshInstance3D
				if not _orig_materials.has(mi):
					_orig_materials[mi] = mi.material_override
				mi.material_override = _enraged_mat
	else:
		for key in _orig_materials.keys():
			if key is MeshInstance3D and is_instance_valid(key):
				(key as MeshInstance3D).material_override = _orig_materials[key]
		_orig_materials.clear()


func _step_patrol(delta: float) -> void:
	var target_x := _home_pos.x + sin(_anim_time * (move_speed * 0.32) + _phase) * patrol_radius
	var target_z := _home_pos.z + cos(_anim_time * (move_speed * 0.22) + _phase) * (patrol_radius * 0.35)
	if is_instance_valid(_level_ref) and _level_ref.has_method("sample_spine"):
		var sp_p: Dictionary = _level_ref.sample_spine(target_z)
		var cx_p := float(sp_p.get("x", 0.0))
		var hw_p := maxf(1.5, float(sp_p.get("half_width", 5.5)) - 0.85)
		target_x = clampf(target_x, cx_p - hw_p, cx_p + hw_p)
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
	if is_instance_valid(_player) and _player.has_method("take_hazard_damage"):
		_player.take_hazard_damage("biter")
	var am_latch := get_node_or_null("/root/AudioManager")
	if am_latch != null and am_latch.has_method("play_biter_latch"):
		am_latch.play_biter_latch()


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
	var safe_fallback := fallback_y if is_finite(fallback_y) else _home_pos.y
	var sampled := safe_fallback
	if is_instance_valid(_level_ref):
		if _level_ref.has_method("sample_ground_y"):
			sampled = float(_level_ref.sample_ground_y(Vector3(x, safe_fallback, z)))
		elif _level_ref.has_method("sample_surface_y"):
			sampled = float(_level_ref.sample_surface_y(x, z))
	if not is_finite(sampled) or sampled < -500.0 or absf(sampled - _home_pos.y) > 12.0:
		return _home_pos.y
	return sampled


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


# --- High-Poly Model & Silhouette Sculpting Pass ---

func _infer_monster_base_role() -> String:
	var n := monster_name.to_lower()
	for kw in ["rover", "robot", "mech", "drone", "bronze", "knight", "draugr", "automaton", "iron"]:
		if n.contains(kw):
			return "metal"
	for kw in ["golem", "lava", "magma", "jade", "stone", "troll", "rock", "statue", "imp", "terracotta"]:
		if n.contains(kw):
			return "rock"
	for kw in ["beetle", "spider", "crab", "bug", "wasp", "hornet", "scorpion", "mantis"]:
		if n.contains(kw):
			return "chitin"
	for kw in ["wolf", "yeti", "badger", "ram", "bear", "lion", "goat", "fox", "pup", "minotaur"]:
		if n.contains(kw):
			return "fur"
	return "organic"


func _is_avian_monster() -> bool:
	var n := monster_name.to_lower()
	return n.contains("seagull") or n.contains("gull") or n.contains("harpy") or n.contains("bird") or n.contains("hawk") or n.contains("crow")


func _is_wheeled_monster() -> bool:
	var n := monster_name.to_lower()
	return n.contains("rover") or n.contains("cart") or n.contains("drone")


func _upgrade_monster_visual(root: Node3D) -> void:
	if not is_instance_valid(root):
		return
	var base_role := _infer_monster_base_role()
	var meshes: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			meshes.append(cur as MeshInstance3D)

	var primary_mat: StandardMaterial3D = null
	var accent_mat: StandardMaterial3D = null
	var has_emissive_eyes := false
	var idx := 0

	for mi in meshes:
		idx += 1
		var mat := mi.material_override as StandardMaterial3D
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0) as StandardMaterial3D
		if mat != null:
			if primary_mat == null and not mat.emission_enabled:
				primary_mat = mat
			elif accent_mat == null and (mat.emission_enabled or mat.metallic >= 0.35):
				accent_mat = mat

		var role := base_role
		if mat != null:
			if mat.metallic >= 0.45:
				role = "metal"
			elif mat.emission_enabled and mat.emission_energy_multiplier >= 0.4:
				var maabb := mi.mesh.get_aabb()
				if maxf(maabb.size.x, maxf(maabb.size.y, maabb.size.z)) < 0.28:
					has_emissive_eyes = true
		if not mi.has_meta("pbr_role"):
			mi.set_meta("pbr_role", role)

		var mesh := mi.mesh
		if mesh is BoxMesh:
			_sculpt_monster_box_mesh(mi, mesh as BoxMesh, role, idx)
		elif mesh is SphereMesh:
			var sm := mesh as SphereMesh
			sm.radial_segments = maxi(sm.radial_segments, 24)
			sm.rings = maxi(sm.rings, 14)
		elif mesh is CapsuleMesh:
			var cm := mesh as CapsuleMesh
			cm.radial_segments = maxi(cm.radial_segments, 20)
			cm.rings = maxi(cm.rings, 10)
		elif mesh is CylinderMesh:
			var cym := mesh as CylinderMesh
			cym.radial_segments = maxi(cym.radial_segments, 22)
			cym.rings = maxi(cym.rings, 4)
		elif mesh is TorusMesh:
			var tm := mesh as TorusMesh
			tm.rings = maxi(tm.rings, 28)
			tm.ring_segments = maxi(tm.ring_segments, 14)

	_add_monster_anatomical_details(root, base_role, primary_mat, accent_mat, has_emissive_eyes)


func _sculpt_monster_box_mesh(mi: MeshInstance3D, bm: BoxMesh, role: String, seed_val: int) -> void:
	var sz := bm.size
	var max_axis := maxf(sz.x, maxf(sz.y, sz.z))
	var min_axis := minf(sz.x, minf(sz.y, sz.z))
	if max_axis < 0.02:
		return

	# Tiny details (eyes/teeth/claws): replace with smooth high-seg sphere or fine bevel.
	if max_axis < 0.16:
		if role == "metal":
			mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.28, 0.01, 0.04))
		elif mi.get_child_count() == 0:
			var sp_tiny := SphereMesh.new()
			sp_tiny.radius = 0.5
			sp_tiny.height = 1.0
			sp_tiny.radial_segments = 16
			sp_tiny.rings = 10
			mi.mesh = sp_tiny
			mi.scale = mi.scale * sz
		else:
			mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.30, 0.01, 0.04))
		return

	# Armored / mechanical / rover plates -> chamfered beveled plates catching rim specular.
	if role == "metal":
		mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.24, 0.02, 0.14))
		return

	# Stone / lava / jade golems & imps -> organically displaced sculpted rock crags.
	if role == "rock":
		if min_axis / max_axis < 0.30:
			mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.25, 0.02, 0.12))
		else:
			mi.mesh = HighPolyMeshKit.make_sculpted_rock(0.5, seed_val + int(monster_name.hash() & 0xFF), sz)
		return

	# Organic / fur / chitin creatures:
	# Thin flat plates (wings/ears/fins/crests) -> generously beveled sculpted plates.
	if min_axis / max_axis < 0.26:
		mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.32, 0.015, 0.09))
		return

	# Elongated limbs / snouts / tails / torsos -> high-segment CapsuleMesh when safe (no children).
	if mi.get_child_count() == 0:
		if sz.y > maxf(sz.x, sz.z) * 1.42:
			var cap_y := CapsuleMesh.new()
			cap_y.radius = maxf(0.03, (sz.x + sz.z) * 0.26)
			cap_y.height = maxf(cap_y.radius * 2.02, sz.y)
			cap_y.radial_segments = 20
			cap_y.rings = 10
			mi.mesh = cap_y
			return
		elif sz.x > maxf(sz.y, sz.z) * 1.42:
			var cap_x := CapsuleMesh.new()
			cap_x.radius = maxf(0.03, (sz.y + sz.z) * 0.26)
			cap_x.height = maxf(cap_x.radius * 2.02, sz.x)
			cap_x.radial_segments = 20
			cap_x.rings = 10
			mi.mesh = cap_x
			mi.basis = mi.basis * Basis(Vector3.FORWARD, PI * 0.5)
			return
		elif sz.z > maxf(sz.x, sz.y) * 1.42:
			var cap_z := CapsuleMesh.new()
			cap_z.radius = maxf(0.03, (sz.x + sz.y) * 0.26)
			cap_z.height = maxf(cap_z.radius * 2.02, sz.z)
			cap_z.radial_segments = 20
			cap_z.rings = 10
			mi.mesh = cap_z
			mi.basis = mi.basis * Basis(Vector3.RIGHT, PI * 0.5)
			return
		# Compact head / torso / shell -> high-segment plump organic SphereMesh.
		var sp := SphereMesh.new()
		sp.radius = 0.5
		sp.height = 1.0
		sp.radial_segments = 24
		sp.rings = 14
		mi.mesh = sp
		mi.scale = mi.scale * (sz * 1.04)
	else:
		mi.mesh = HighPolyMeshKit.make_beveled_box(sz, clampf(min_axis * 0.34, 0.03, 0.18))


func _add_monster_anatomical_details(
	root: Node3D,
	base_role: String,
	primary_mat: StandardMaterial3D,
	accent_mat: StandardMaterial3D,
	has_emissive_eyes: bool
) -> void:
	if root.get_node_or_null("SculptedAnatomy") != null:
		return
	var aabb := _compute_visual_aabb(root)
	if aabb.size.length() < 0.22:
		return

	var anat := Node3D.new()
	anat.name = "SculptedAnatomy"
	root.add_child(anat)

	var w := clampf(aabb.size.x, 0.45, 3.2)
	var h := clampf(aabb.size.y, 0.45, 3.6)
	var d := clampf(aabb.size.z, 0.45, 3.2)
	var c := aabb.get_center()
	var top_y := aabb.position.y + aabb.size.y
	var front_z := aabb.position.z + aabb.size.z

	var base_col := primary_mat.albedo_color if primary_mat != null else Color(0.42, 0.36, 0.32)
	var horn_mat := StandardMaterial3D.new()
	if base_role == "metal":
		horn_mat.albedo_color = base_col.lightened(0.22)
		horn_mat.metallic = 0.78
		horn_mat.roughness = 0.26
	elif base_role == "rock":
		horn_mat.albedo_color = base_col.darkened(0.28)
		horn_mat.roughness = 0.82
		horn_mat.emission_enabled = true
		horn_mat.emission = Color(1.0, 0.38, 0.08)
		horn_mat.emission_energy_multiplier = 0.35
	else:
		horn_mat.albedo_color = Color(0.88, 0.82, 0.68)
		horn_mat.roughness = 0.38
		horn_mat.metallic = 0.12

	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = accent_mat.albedo_color if accent_mat != null else base_col.darkened(0.30)
	trim_mat.metallic = 0.65 if base_role == "metal" else 0.35
	trim_mat.roughness = 0.32

	var eye_mat := StandardMaterial3D.new()
	var eye_col := Color(1.0, 0.26, 0.12) if behavior == MonsterBehavior.BITER else Color(1.0, 0.76, 0.16)
	eye_mat.albedo_color = eye_col
	eye_mat.emission_enabled = true
	eye_mat.emission = eye_col
	eye_mat.emission_energy_multiplier = 2.1
	eye_mat.roughness = 0.15

	var brow_mat := StandardMaterial3D.new()
	brow_mat.albedo_color = base_col.darkened(0.45)
	brow_mat.roughness = 0.55

	# 1. Menacing glowing eyes + sculpted brow ridges on front (+Z) face (if not already present).
	if not has_emissive_eyes:
		var eye_r := clampf(w * 0.075, 0.04, 0.12)
		var eye_y := lerpf(c.y, top_y, 0.42)
		var eye_z := front_z - d * 0.06
		var eye_sep := w * 0.20
		var eye_sphere := SphereMesh.new()
		eye_sphere.radius = eye_r
		eye_sphere.height = eye_r * 2.0
		eye_sphere.radial_segments = 16
		eye_sphere.rings = 10
		var brow_mesh := HighPolyMeshKit.make_beveled_box(Vector3(eye_r * 2.9, eye_r * 0.85, eye_r * 1.4), eye_r * 0.22)
		for side in [-1.0, 1.0]:
			var eye_mi := MeshInstance3D.new()
			eye_mi.mesh = eye_sphere
			eye_mi.material_override = eye_mat
			eye_mi.position = Vector3(c.x + side * eye_sep, eye_y, eye_z)
			eye_mi.set_meta("pbr_role", "organic")
			anat.add_child(eye_mi)

			var brow_mi := MeshInstance3D.new()
			brow_mi.mesh = brow_mesh
			brow_mi.material_override = brow_mat
			brow_mi.position = Vector3(c.x + side * eye_sep, eye_y + eye_r * 1.15, eye_z + eye_r * 0.15)
			brow_mi.rotation = Vector3(0.18, 0.0, -side * 0.28)
			brow_mi.set_meta("pbr_role", base_role)
			anat.add_child(brow_mi)

	# 2. Archetype-specific curved horns, fangs, dorsal crests, collars & wheels.
	if _is_wheeled_monster():
		# Spoked torus wheels + beveled front bumper bar on rovers/mechs.
		var wr := clampf(h * 0.24, 0.18, 0.42)
		var wheel_mesh := HighPolyMeshKit.make_torus(wr, wr * 0.28, 24, 12)
		for sx in [-1.0, 1.0]:
			for sz_off in [-d * 0.30, d * 0.30]:
				var w_mi := MeshInstance3D.new()
				w_mi.mesh = wheel_mesh
				w_mi.material_override = trim_mat
				w_mi.position = Vector3(c.x + sx * (w * 0.48), aabb.position.y + wr, c.z + sz_off)
				w_mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
				w_mi.set_meta("pbr_role", "metal")
				anat.add_child(w_mi)
		var ant_horn := HighPolyMeshKit.make_horn(0.035, h * 0.45, 0.20, 10)
		var ant_mi := MeshInstance3D.new()
		ant_mi.mesh = ant_horn
		ant_mi.material_override = horn_mat
		ant_mi.position = Vector3(c.x + w * 0.22, top_y - 0.06, c.z - d * 0.18)
		ant_mi.set_meta("pbr_role", "metal")
		anat.add_child(ant_mi)
	elif behavior == MonsterBehavior.PATROL_KNOCKBACK:
		# Sweeping twin curved horns / shoulder tusks + armored torus collar + dorsal ridge plates.
		var horn_mesh := HighPolyMeshKit.make_horn(clampf(w * 0.085, 0.06, 0.16), clampf(h * 0.34, 0.32, 0.85), 0.44, 14)
		for side in [-1.0, 1.0]:
			var h_mi := MeshInstance3D.new()
			h_mi.mesh = horn_mesh
			h_mi.material_override = horn_mat
			h_mi.position = Vector3(c.x + side * w * 0.30, top_y - h * 0.12, c.z + d * 0.14)
			h_mi.rotation = Vector3(0.32, side * 0.35, -side * 0.52)
			h_mi.set_meta("pbr_role", "metal" if base_role == "metal" else "organic")
			anat.add_child(h_mi)

		# Heavy armored collar / belt torus.
		var collar_mesh := HighPolyMeshKit.make_torus(clampf(w * 0.38, 0.24, 0.85), clampf(w * 0.055, 0.035, 0.10), 26, 12)
		var collar_mi := MeshInstance3D.new()
		collar_mi.mesh = collar_mesh
		collar_mi.material_override = trim_mat
		collar_mi.position = Vector3(c.x, lerpf(c.y, top_y, 0.22), c.z)
		collar_mi.set_meta("pbr_role", "metal")
		anat.add_child(collar_mi)

		# Armored dorsal ridge plates along back.
		var ridge_mesh := HighPolyMeshKit.make_beveled_box(Vector3(w * 0.18, h * 0.14, d * 0.18), 0.03)
		for r_i in range(3):
			var frac := float(r_i) / 2.0
			var r_mi := MeshInstance3D.new()
			r_mi.mesh = ridge_mesh
			r_mi.material_override = trim_mat
			r_mi.position = Vector3(c.x, top_y - h * 0.04, lerpf(c.z + d * 0.15, aabb.position.z + d * 0.18, frac))
			r_mi.rotation = Vector3(-0.22, 0.0, 0.0)
			r_mi.set_meta("pbr_role", base_role)
			anat.add_child(r_mi)
	else:
		# BITER: curved menacing fangs / beak + dorsal crest spines + curved tail.
		var fang_len := clampf(d * 0.26, 0.14, 0.34)
		var fang_mesh := HighPolyMeshKit.make_horn(clampf(w * 0.055, 0.028, 0.075), fang_len, 0.35, 10)
		if _is_avian_monster():
			var beak_mi := MeshInstance3D.new()
			beak_mi.mesh = HighPolyMeshKit.make_horn(clampf(w * 0.08, 0.04, 0.11), fang_len * 1.25, 0.28, 12)
			beak_mi.material_override = horn_mat
			beak_mi.position = Vector3(c.x, lerpf(c.y, top_y, 0.25), front_z - 0.04)
			beak_mi.rotation = Vector3(PI * 0.56, 0.0, 0.0)
			beak_mi.set_meta("pbr_role", "organic")
			anat.add_child(beak_mi)
		else:
			for side in [-1.0, 1.0]:
				var f_mi := MeshInstance3D.new()
				f_mi.mesh = fang_mesh
				f_mi.material_override = horn_mat
				f_mi.position = Vector3(c.x + side * w * 0.16, lerpf(aabb.position.y, c.y, 0.72), front_z - 0.03)
				f_mi.rotation = Vector3(PI * 0.68, side * 0.18, -side * 0.16)
				f_mi.set_meta("pbr_role", "organic")
				anat.add_child(f_mi)

		# 3 curved dorsal spines along back crest.
		var spine_mesh := HighPolyMeshKit.make_horn(clampf(w * 0.05, 0.025, 0.065), clampf(h * 0.24, 0.14, 0.32), 0.38, 10)
		for s_i in range(3):
			var sf := float(s_i) / 2.0
			var sp_mi := MeshInstance3D.new()
			sp_mi.mesh = spine_mesh
			sp_mi.material_override = horn_mat
			sp_mi.position = Vector3(c.x, top_y - h * 0.06, lerpf(c.z + d * 0.16, aabb.position.z + d * 0.20, sf))
			sp_mi.rotation = Vector3(-0.35, 0.0, 0.0)
			sp_mi.set_meta("pbr_role", base_role)
			anat.add_child(sp_mi)

		# Curved tapered tail at rear (-Z).
		var tail_mesh := HighPolyMeshKit.make_horn(clampf(w * 0.08, 0.04, 0.10), clampf(d * 0.44, 0.22, 0.55), 0.50, 12)
		var tail_mi := MeshInstance3D.new()
		tail_mi.mesh = tail_mesh
		tail_mi.material_override = primary_mat if primary_mat != null else horn_mat
		tail_mi.position = Vector3(c.x, c.y + h * 0.04, aabb.position.z + 0.04)
		tail_mi.rotation = Vector3(-PI * 0.42, 0.0, 0.0)
		tail_mi.set_meta("pbr_role", base_role)
		anat.add_child(tail_mi)
