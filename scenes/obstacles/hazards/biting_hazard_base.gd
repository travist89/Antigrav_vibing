extends Node3D

## Base controller for all 7 escalating biting hazards on SisyphusHill.
## Uses Jolt-safe transform attachment (never reparent(), never creates joints,
## never enables RigidBody collision while latched) with clamped finite forces.

enum HazardState {
	IDLE_PATROL = 0,
	EMERGING = 1,
	CHASING_LUNGE = 2,
	LATCHED = 3,
	DETACHED_COOLDOWN = 4,
	SLEEPING = 5,
}

@export_group("Hazard Identity")
@export var hazard_name: String = "Hazard"
@export_range(1, 7, 1) var tier: int = 1
@export var prefer_third_leg: bool = true

@export_group("Movement & Aggro")
@export var aggro_radius: float = 8.5
@export var move_speed: float = 3.2
@export var lunge_speed: float = 7.5
@export var sleep_distance: float = 34.0
@export var patrol_radius: float = 2.4

@export_group("Bite & Tug Physics")
@export var bite_impulse: float = 12.0
@export var tug_force: float = 35.0
@export var latch_duration: float = 1.6
@export var bite_cooldown: float = 2.6
@export var shake_linear_threshold: float = 11.0
@export var shake_angular_threshold: float = 9.0
@export var bleed_interval: float = 0.14
@export var bleed_droplets_per_tick: int = 3
@export_range(1, 5, 1) var melee_max_hp: int = 2

const EMERGE_DURATION: float = 0.22
const MAX_LATCH_OFFSET_DIST: float = 0.65
const MAX_SAFE_FORCE: float = 280.0
const MAX_SAFE_IMPULSE: float = 65.0
const MAX_SAFE_TORQUE: float = 80.0

var _coordinator: Node = null
var _terrain_data: RefCounted = null
var _player: Node3D = null

var _torso: RigidBody3D = null
var _giant_thigh: RigidBody3D = null
var _broken_shin: RigidBody3D = null
var _giant_foot: RigidBody3D = null

var _hit_area: Area3D = null
var _visual_root: Node3D = null
var _jaw_upper: Node3D = null
var _jaw_lower: Node3D = null

var _state: int = HazardState.IDLE_PATROL
var _home_position: Vector3 = Vector3.ZERO
var _home_basis: Basis = Basis.IDENTITY
var _patrol_phase: float = 0.0
var _state_timer: float = 0.0
var _latch_timer: float = 0.0
var _cooldown_timer: float = 0.0
var _anim_time: float = 0.0

var _chase_target: RigidBody3D = null
var _latched_body: RigidBody3D = null
var _latch_local_xform: Transform3D = Transform3D.IDENTITY
var _latch_elapsed: float = 0.0
var _initial_bite_dv: float = 0.0
var _bleed_timer: float = 0.0

var _is_dead: bool = false
var _melee_hp: int = 2
var _ragdoll_body: RigidBody3D = null
var _ragdoll_timer: float = 0.0
var _reparented_visuals: Array[Node3D] = []
var _visual_home_pos: Vector3 = Vector3.ZERO
var _visual_home_rot: Vector3 = Vector3.ZERO
var _visual_home_scale: Vector3 = Vector3.ONE
var _solid_radius: float = 0.55
var _knock_timer: float = 0.0
var _knock_vel: Vector3 = Vector3.ZERO
var _hit_recoil_timer: float = 0.0


func _ready() -> void:
	if not is_in_group("themed_monsters"):
		add_to_group("themed_monsters")
	_cache_child_nodes()
	_melee_hp = maxi(1, melee_max_hp)
	_home_position = global_position
	_home_basis = global_basis
	_patrol_phase = fmod(absf(float(get_instance_id()) * 0.371 + global_position.z * 0.43), TAU)
	if _visual_root != null and is_instance_valid(_visual_root):
		_visual_home_pos = _visual_root.position
		_visual_home_rot = _visual_root.rotation
		_visual_home_scale = _visual_root.scale
	_solid_radius = _estimate_visual_radius()

	if _hit_area != null:
		_hit_area.collision_layer = 0
		_hit_area.collision_mask = 2
		if not _hit_area.body_entered.is_connected(_on_hit_area_body_entered):
			_hit_area.body_entered.connect(_on_hit_area_body_entered)


func _exit_tree() -> void:
	_cleanup_ragdoll()


func _cache_child_nodes() -> void:
	if _hit_area == null:
		_hit_area = get_node_or_null("HitArea") as Area3D
	if _visual_root == null:
		_visual_root = get_node_or_null("VisualRoot") as Node3D
	if _jaw_upper == null:
		_jaw_upper = get_node_or_null("VisualRoot/JawUpper") as Node3D
		if _jaw_upper == null:
			_jaw_upper = get_node_or_null("JawUpper") as Node3D
	if _jaw_lower == null:
		_jaw_lower = get_node_or_null("VisualRoot/JawLower") as Node3D
		if _jaw_lower == null:
			_jaw_lower = get_node_or_null("JawLower") as Node3D


func configure(coordinator: Node, terrain_data: RefCounted, player: Node3D) -> void:
	_cache_child_nodes()
	_coordinator = coordinator
	_terrain_data = terrain_data
	_player = player
	_home_position = global_position if is_inside_tree() else position
	_home_basis = global_basis if is_inside_tree() else transform.basis
	_resolve_player_bodies()

	if _coordinator != null and _coordinator.has_method("register_hazard"):
		_coordinator.register_hazard(self)

	_cleanup_ragdoll()
	_is_dead = false
	_melee_hp = maxi(1, melee_max_hp)
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_hit_recoil_timer = 0.0
	visible = true
	_state = HazardState.IDLE_PATROL
	_state_timer = 0.0
	_latch_timer = 0.0
	_cooldown_timer = 0.0
	_latched_body = null
	_chase_target = null
	_solid_radius = _estimate_visual_radius()
	_set_hit_area_monitoring(true)


func _resolve_player_bodies() -> void:
	if _player == null or not is_instance_valid(_player):
		_torso = null
		_giant_thigh = null
		_broken_shin = null
		_giant_foot = null
		return
	_torso = _player.get_node_or_null("Torso") as RigidBody3D
	_giant_thigh = _player.get_node_or_null("GiantThigh") as RigidBody3D
	_broken_shin = _player.get_node_or_null("BrokenShin") as RigidBody3D
	_giant_foot = _player.get_node_or_null("GiantFoot") as RigidBody3D


func get_hazard_state() -> int:
	return _state


func is_latched_to_player() -> bool:
	return _state == HazardState.LATCHED and not _is_dead


func _resolve_player_node(target_body: Node3D = null) -> Node3D:
	if _player != null and is_instance_valid(_player):
		return _player
	if target_body != null and is_instance_valid(target_body):
		var parent_node := target_body.get_parent()
		if parent_node is Node3D and is_instance_valid(parent_node):
			if parent_node.has_method("take_hazard_damage") or parent_node.has_method("spawn_red_burst"):
				_player = parent_node as Node3D
				return _player
	return null


func take_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 18.0) -> Dictionary:
	## Supports 1-2 hit KO from Young melee weapons & Adult/Old Roll-Crush.
	if _is_dead or is_instance_valid(_ragdoll_body):
		return {"hit": false, "killed": false, "was_latched": false, "enraged": false, "name": hazard_name}

	var was_latched := (_state == HazardState.LATCHED)
	if was_latched:
		_detach_internal(false)
		_cooldown_timer = maxf(bite_cooldown, 1.5)

	var flat_dir := Vector3(hit_dir.x, 0.0, hit_dir.z)
	if flat_dir.length_squared() < 0.01:
		flat_dir = Vector3(0.0, 0.0, -1.0)
	else:
		flat_dir = flat_dir.normalized()

	var kb := maxf(12.0, knockback_force)
	var player_node := _resolve_player_node()

	_melee_hp -= maxi(1, damage)
	if _melee_hp <= 0:
		var launch := flat_dir * clampf(kb * 0.65, 9.0, 19.0) + Vector3.UP * 6.8
		receive_cast_punt(launch)
		if player_node != null and player_node.has_method("spawn_red_burst"):
			player_node.spawn_red_burst(global_position + Vector3(0.0, 0.35, 0.0), 18, 5.0)
		return {"hit": true, "killed": true, "was_latched": was_latched, "enraged": false, "name": hazard_name}

	# Non-lethal hit: crisp, grounded knockback arc.
	_state = HazardState.DETACHED_COOLDOWN
	_cooldown_timer = 1.05
	_hit_recoil_timer = 0.34
	_knock_vel = flat_dir * clampf(kb * 0.52, 7.5, 14.5) + Vector3.UP * 6.2
	_knock_timer = 0.38
	_set_hit_area_monitoring(false)
	if player_node != null and player_node.has_method("spawn_red_burst"):
		player_node.spawn_red_burst(global_position + Vector3(0.0, 0.35, 0.0), 10, 3.4)
	return {"hit": true, "killed": false, "was_latched": was_latched, "enraged": false, "name": hazard_name}


func receive_cast_punt(impulse: Vector3) -> bool:
	## Kills this Egypt biter permanently for this run with red splatter + real Jolt RigidBody3D ragdoll.
	if _is_dead or is_instance_valid(_ragdoll_body):
		return false

	if _state == HazardState.LATCHED:
		_detach_internal(false)
	elif _coordinator != null and _coordinator.has_method("notify_detached"):
		_coordinator.notify_detached(self)

	_is_dead = true
	_chase_target = null
	_latched_body = null
	_latch_timer = 0.0
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_set_hit_area_monitoring(false)

	var safe_imp := impulse if impulse.is_finite() else Vector3(0.0, 6.5, -10.0)
	var launch_vel := safe_imp.limit_length(22.0)
	launch_vel.y = clampf(launch_vel.y, 4.5, 9.5)

	var player_node := _resolve_player_node()
	if player_node != null and player_node.has_method("spawn_red_burst"):
		player_node.spawn_red_burst(global_position + Vector3(0.0, 0.3, 0.0), 12, 4.0)

	_spawn_physics_ragdoll(launch_vel, 3.8)
	return true


func _spawn_physics_ragdoll(launch_vel: Vector3, duration: float) -> void:
	if not is_inside_tree() or get_parent() == null:
		visible = false
		return
	_cleanup_ragdoll()
	var rb := RigidBody3D.new()
	rb.name = "BiterRagdoll_" + hazard_name.replace(" ", "")
	rb.mass = 2.4
	rb.collision_layer = 8   # Never blocks the player
	rb.collision_mask = 1    # Collides solidly with pyramid steps, terrain & cliffs (zero ground clipping!)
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
	rb.linear_velocity = launch_vel if launch_vel.is_finite() else Vector3(0.0, 5.5, 0.0)
	rb.angular_velocity = Vector3(
		randf_range(-9.0, 9.0),
		randf_range(-11.0, 11.0),
		randf_range(-9.0, 9.0)
	)

	_reparented_visuals.clear()
	if _visual_root != null and is_instance_valid(_visual_root) and _visual_root.get_parent() == self:
		_visual_root.reparent(rb, false)
		_visual_root.position = Vector3(0.0, -rad, 0.0)
		_visual_root.rotation = Vector3.ZERO
		_reparented_visuals.append(_visual_root)
	else:
		for child in get_children():
			if child == _hit_area:
				continue
			if child is Node3D and is_instance_valid(child):
				var vis := child as Node3D
				vis.reparent(rb, false)
				vis.position = Vector3(0.0, -rad, 0.0)
				vis.rotation = Vector3.ZERO
				_reparented_visuals.append(vis)

	_ragdoll_body = rb
	_ragdoll_timer = maxf(0.8, duration)


func _cleanup_ragdoll() -> void:
	if is_instance_valid(_ragdoll_body):
		var can_reparent := is_inside_tree() and not is_queued_for_deletion()
		if can_reparent:
			for vis in _reparented_visuals:
				if vis != null and is_instance_valid(vis) and vis.get_parent() == _ragdoll_body:
					vis.reparent(self, false)
					if vis == _visual_root:
						vis.position = _visual_home_pos
						vis.rotation = _visual_home_rot
						vis.scale = _visual_home_scale
					else:
						vis.position = Vector3.ZERO
						vis.rotation = Vector3.ZERO
		_ragdoll_body.queue_free()
	_reparented_visuals.clear()
	_ragdoll_body = null
	_ragdoll_timer = 0.0


func _estimate_visual_radius() -> float:
	if _visual_root == null or not is_instance_valid(_visual_root):
		return 0.55
	var result := AABB()
	var first := true
	var stack: Array[Node] = [_visual_root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var box := mi.mesh.get_aabb()
			if first:
				result = box
				first = false
			else:
				result = result.merge(box)
	if first:
		return 0.55
	return clampf(maxf(result.size.x, result.size.z) * 0.5, 0.35, 1.5)


func _is_ringed_out(pos: Vector3) -> bool:
	if not pos.is_finite() or pos.y < -4.0:
		return true
	if _terrain_data != null:
		if _terrain_data.has_method("is_on_main_path"):
			if not bool(_terrain_data.is_on_main_path(pos, 3.0, 3.5)):
				return true
		elif _terrain_data.has_method("sample_height_and_normal"):
			var sample: Variant = _terrain_data.sample_height_and_normal(pos.x, pos.z)
			if typeof(sample) == TYPE_DICTIONARY and not bool(sample.get("in_bounds", true)):
				return true
	return false


func _kill_ring_out(initial_vel: Vector3) -> void:
	if _is_dead or is_instance_valid(_ragdoll_body):
		return
	if _state == HazardState.LATCHED:
		_detach_internal(false)
	elif _coordinator != null and _coordinator.has_method("notify_detached"):
		_coordinator.notify_detached(self)
	_is_dead = true
	_chase_target = null
	_latched_body = null
	_latch_timer = 0.0
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_set_hit_area_monitoring(false)
	var v := initial_vel if initial_vel.is_finite() else Vector3(0.0, -3.5, 0.0)
	_spawn_physics_ragdoll(v.limit_length(22.0), 3.8)
	var player_node := _resolve_player_node()
	if player_node != null and player_node.has_method("trigger_trick_callout"):
		player_node.trigger_trick_callout("RING OUT! %s FELL!" % hazard_name.to_upper(), 1.6)


func _is_player_climbing() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if _player.has_method("get_player_state"):
		return int(_player.get_player_state()) == 0
	return true


func _set_hit_area_monitoring(enabled: bool) -> void:
	if _hit_area == null or not is_instance_valid(_hit_area):
		return
	_hit_area.set_deferred("monitoring", enabled)


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_anim_time += delta

	if is_instance_valid(_ragdoll_body):
		_ragdoll_timer -= delta
		if _ragdoll_timer <= 0.0 or _ragdoll_body.global_position.y < -40.0:
			_cleanup_ragdoll()
			visible = false
		return

	if _is_dead:
		return

	if _knock_timer > 0.0:
		_knock_timer = maxf(0.0, _knock_timer - delta)
		_knock_vel.y -= 28.0 * delta
		var next_pos := global_position + _knock_vel * delta
		if _is_ringed_out(next_pos):
			if next_pos.is_finite():
				global_position = next_pos
			_kill_ring_out(_knock_vel)
			return
		var gy := _sample_ground_y(next_pos.x, next_pos.z, next_pos.y)
		if next_pos.y <= gy:
			next_pos.y = gy + 0.06
			_knock_vel.y = maxf(0.0, -_knock_vel.y * 0.25)
			_knock_vel.x *= 0.72
			_knock_vel.z *= 0.72
		if next_pos.is_finite():
			global_position = next_pos
		if _visual_root != null and is_instance_valid(_visual_root):
			_visual_root.rotation.x = -0.52 * clampf(_knock_timer / 0.45, 0.0, 1.0)
		if _knock_timer <= 0.0:
			_knock_vel = Vector3.ZERO
			if _is_ringed_out(global_position):
				_kill_ring_out(Vector3(0.0, -4.0, 0.0))
				return
			global_position.y = _sample_ground_y(global_position.x, global_position.z, global_position.y) + 0.06
			if _visual_root != null and is_instance_valid(_visual_root):
				_visual_root.rotation = _visual_home_rot
		return

	if _hit_recoil_timer > 0.0:
		_hit_recoil_timer = maxf(0.0, _hit_recoil_timer - delta)

	if _player == null or not is_instance_valid(_player):
		if _state == HazardState.LATCHED:
			_detach_internal(false)
		_on_hazard_animate(delta, _state)
		return

	if _torso == null or not is_instance_valid(_torso):
		_resolve_player_bodies()

	var player_climbing := _is_player_climbing()
	if not player_climbing:
		if _state == HazardState.LATCHED:
			_detach_internal(false)
		elif _state == HazardState.EMERGING or _state == HazardState.CHASING_LUNGE:
			_state = HazardState.IDLE_PATROL
			_chase_target = null

	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

	# Distance culling when not latched.
	if _state != HazardState.LATCHED and _torso != null and is_instance_valid(_torso):
		var dist_to_torso := global_position.distance_to(_torso.global_position)
		if dist_to_torso > sleep_distance:
			if _state != HazardState.SLEEPING:
				_state = HazardState.SLEEPING
				_chase_target = null
				_set_hit_area_monitoring(false)
			_on_hazard_animate(delta, _state)
			return
		elif _state == HazardState.SLEEPING:
			_state = HazardState.DETACHED_COOLDOWN if _cooldown_timer > 0.0 else HazardState.IDLE_PATROL
			_set_hit_area_monitoring(_cooldown_timer <= 0.0)

	match _state:
		HazardState.IDLE_PATROL:
			_step_idle_patrol(delta, player_climbing)
		HazardState.EMERGING:
			_step_emerging(delta, player_climbing)
		HazardState.CHASING_LUNGE:
			_step_chasing_lunge(delta, player_climbing)
		HazardState.LATCHED:
			_step_latched(delta)
		HazardState.DETACHED_COOLDOWN:
			_step_cooldown(delta)
		HazardState.SLEEPING:
			pass

	if _state != HazardState.LATCHED and _is_ringed_out(global_position):
		_kill_ring_out(Vector3(0.0, -3.5, 0.0))
		return

	_apply_default_jaw_motion(_state)
	_on_hazard_animate(delta, _state)


func _step_idle_patrol(delta: float, player_climbing: bool) -> void:
	_set_hit_area_monitoring(true)
	var patrol_offset := Vector3(
		sin(_anim_time * (0.9 + float(tier) * 0.12) + _patrol_phase) * patrol_radius,
		0.0,
		cos(_anim_time * 0.7 + _patrol_phase) * (patrol_radius * 0.35)
	)
	var desired := _home_position + patrol_offset
	desired.y = _sample_ground_y(desired.x, desired.z, desired.y)

	var to_desired := desired - global_position
	var step_dist := move_speed * 0.55 * delta
	if to_desired.length() > step_dist and to_desired.length_squared() > 0.0001:
		global_position += to_desired.normalized() * step_dist
	else:
		global_position = desired

	_face_direction(to_desired)

	if not player_climbing or _cooldown_timer > 0.0:
		return

	var target := _pick_aggro_target()
	if target != null and _can_coordinator_latch(target):
		_chase_target = target
		_state = HazardState.EMERGING
		_state_timer = EMERGE_DURATION


func _step_emerging(delta: float, player_climbing: bool) -> void:
	if not player_climbing or _chase_target == null or not is_instance_valid(_chase_target):
		_state = HazardState.IDLE_PATROL
		_chase_target = null
		return

	_face_direction(_chase_target.global_position - global_position)
	_state_timer -= delta
	if _state_timer <= 0.0:
		_state = HazardState.CHASING_LUNGE


func _step_chasing_lunge(delta: float, player_climbing: bool) -> void:
	if not player_climbing or _chase_target == null or not is_instance_valid(_chase_target):
		_state = HazardState.IDLE_PATROL
		_chase_target = null
		return

	var target_pos := _chase_target.global_position
	if global_position.distance_to(_home_position) > aggro_radius * 2.1 or global_position.distance_to(target_pos) > aggro_radius * 1.65:
		_state = HazardState.IDLE_PATROL
		_chase_target = null
		return

	if not _can_coordinator_latch(_chase_target):
		_state = HazardState.IDLE_PATROL
		_chase_target = null
		return

	var dir := target_pos - global_position
	var dist := dir.length()
	if dist <= 0.85:
		if simulate_bite_on_body(_chase_target):
			return

	if dist > 0.001:
		var step := minf(dist, lunge_speed * delta)
		var next_pos := global_position + (dir / dist) * step
		var ground_y := _sample_ground_y(next_pos.x, next_pos.z, next_pos.y)
		next_pos.y = maxf(next_pos.y, ground_y + 0.12)
		global_position = next_pos
		_face_direction(dir)


func _step_latched(delta: float) -> void:
	if _latched_body == null or not is_instance_valid(_latched_body):
		_detach_internal(false)
		return

	_latch_elapsed += delta

	# Check early shake-off thresholds (compensate briefly for our own initial bite impulse).
	var lin_speed := _latched_body.linear_velocity.length()
	var ang_speed := _latched_body.angular_velocity.length()
	var effective_lin_threshold := shake_linear_threshold + (_initial_bite_dv if _latch_elapsed < 0.18 else 0.0)
	if lin_speed > effective_lin_threshold or ang_speed > shake_angular_threshold:
		_detach_internal(true)
		return

	_latch_timer -= delta
	if _latch_timer <= 0.0:
		_detach_internal(true)
		return

	# Safe transform tracking (never reparent, never create physics joints).
	var next_xform := _latched_body.global_transform * _latch_local_xform
	if next_xform.is_finite():
		global_transform = next_xform

	# Continuously spray liquid red from the bite point until this creature detaches.
	_bleed_timer += delta
	if _bleed_timer >= maxf(0.05, bleed_interval):
		_bleed_timer = 0.0
		if _player != null and is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			var bleed_pos := global_position if global_position.is_finite() else _latched_body.global_position
			_player.spawn_red_burst(bleed_pos, maxi(1, bleed_droplets_per_tick), 2.3)

	# Apply finite clamped downhill/lateral tug force + gentle torque wiggle.
	var lateral_wiggle := sin(_anim_time * 11.0 + _patrol_phase) * 0.45
	var tug_dir := Vector3(lateral_wiggle, -0.18, 0.92).normalized()
	var raw_force := tug_dir * tug_force
	_apply_safe_force(_latched_body, raw_force, MAX_SAFE_FORCE)

	var torque_vec := Vector3(
		sin(_anim_time * 13.0) * 0.35,
		cos(_anim_time * 9.5 + _patrol_phase) * 0.45,
		sin(_anim_time * 15.0) * 0.25
	) * (tug_force * 0.28)
	_apply_safe_torque(_latched_body, torque_vec, MAX_SAFE_TORQUE)


func _step_cooldown(delta: float) -> void:
	_set_hit_area_monitoring(false)
	var retreat := _home_position - global_position
	retreat.y = _sample_ground_y(_home_position.x, _home_position.z, _home_position.y) - global_position.y
	var step_dist := move_speed * 0.75 * delta
	if retreat.length() > step_dist and retreat.length_squared() > 0.0001:
		global_position += retreat.normalized() * step_dist
		_face_direction(retreat)
	if _cooldown_timer <= 0.0:
		_state = HazardState.IDLE_PATROL
		_set_hit_area_monitoring(true)


func _on_hit_area_body_entered(body: Node3D) -> void:
	if _is_dead or is_instance_valid(_ragdoll_body) or _knock_timer > 0.0:
		return
	if not (body is RigidBody3D):
		return
	if _state == HazardState.LATCHED or _state == HazardState.DETACHED_COOLDOWN or _state == HazardState.SLEEPING:
		return
	if _cooldown_timer > 0.0:
		return
	simulate_bite_on_body(body as RigidBody3D)


func simulate_bite_on_body(target_body: RigidBody3D) -> bool:
	if _is_dead or is_instance_valid(_ragdoll_body) or _knock_timer > 0.0:
		return false
	if target_body == null or not is_instance_valid(target_body):
		return false
	if _state == HazardState.LATCHED or _state == HazardState.DETACHED_COOLDOWN:
		return false
	if _cooldown_timer > 0.0:
		return false
	if not _is_player_climbing():
		return false
	if not _is_valid_player_body(target_body):
		return false

	if _coordinator != null and _coordinator.has_method("notify_latched"):
		if not bool(_coordinator.notify_latched(self, target_body)):
			return false

	_latched_body = target_body
	_chase_target = null
	_state = HazardState.LATCHED
	_latch_timer = latch_duration
	_latch_elapsed = 0.0
	_bleed_timer = 0.0
	_set_hit_area_monitoring(false)

	# Initial bite spray right at contact point + deal health damage to player!
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_biter_latch"):
		am.play_biter_latch()
	var player_node := _resolve_player_node(target_body)
	if player_node != null and player_node.has_method("spawn_red_burst"):
		var bite_pos := global_position if global_position.is_finite() else target_body.global_position
		player_node.spawn_red_burst(bite_pos, 8, 2.9)
	if player_node != null and player_node.has_method("take_hazard_damage"):
		player_node.take_hazard_damage("biter")

	# Compute clamped local offset relative to target_body so hazard hugs the limb cleanly.
	var rel_world := global_position - target_body.global_position
	if not rel_world.is_finite() or rel_world.length_squared() < 0.0004:
		rel_world = Vector3(0.28, 0.08, 0.25)
	elif rel_world.length() > MAX_LATCH_OFFSET_DIST:
		rel_world = rel_world.normalized() * 0.42
	global_position = target_body.global_position + rel_world

	var body_inv := target_body.global_transform.affine_inverse()
	_latch_local_xform = body_inv * global_transform
	if not _latch_local_xform.is_finite():
		_latch_local_xform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.35))

	# Initial bite knockback impulse (biased slightly downhill +Z and upward hop).
	var push_away := (target_body.global_position - _home_position)
	push_away.y = 0.0
	if not push_away.is_finite() or push_away.length_squared() < 0.001:
		push_away = Vector3(0.0, 0.0, 1.0)
	var impulse_dir := (push_away.normalized() * 0.55 + Vector3(0.0, 0.28, 0.78)).normalized()
	var applied_impulse := (impulse_dir * bite_impulse).limit_length(MAX_SAFE_IMPULSE)
	_initial_bite_dv = applied_impulse.length() / maxf(0.5, target_body.mass)
	_apply_safe_impulse(target_body, applied_impulse, MAX_SAFE_IMPULSE)

	return true


func force_detach() -> void:
	_detach_internal(false)


func _detach_internal(apply_knockback: bool) -> void:
	var prev_body := _latched_body
	_latched_body = null

	if apply_knockback and prev_body != null and is_instance_valid(prev_body):
		var pop_dir := Vector3(
			sin(_patrol_phase) * 0.35,
			0.35,
			0.88
		).normalized()
		_apply_safe_impulse(prev_body, pop_dir * (bite_impulse * 0.65), MAX_SAFE_IMPULSE)

	if _coordinator != null and _coordinator.has_method("notify_detached"):
		_coordinator.notify_detached(self)

	_cooldown_timer = bite_cooldown
	_latch_timer = 0.0
	_state = HazardState.DETACHED_COOLDOWN
	_set_hit_area_monitoring(false)


func reset_hazard() -> void:
	_cleanup_ragdoll()
	if _state == HazardState.LATCHED:
		_detach_internal(false)
	elif _coordinator != null and _coordinator.has_method("notify_detached"):
		_coordinator.notify_detached(self)

	_is_dead = false
	_melee_hp = maxi(1, melee_max_hp)
	_knock_timer = 0.0
	_knock_vel = Vector3.ZERO
	_hit_recoil_timer = 0.0
	_latched_body = null
	_chase_target = null
	_state_timer = 0.0
	_latch_timer = 0.0
	_cooldown_timer = 0.0
	visible = true
	global_position = _home_position
	global_basis = _home_basis
	_state = HazardState.IDLE_PATROL
	_set_hit_area_monitoring(true)


func _is_valid_player_body(body: RigidBody3D) -> bool:
	if _coordinator != null and _coordinator.has_method("is_valid_target_body"):
		return bool(_coordinator.is_valid_target_body(body))
	var bname := String(body.name)
	return bname == "Torso" or bname == "GiantThigh" or bname == "BrokenShin" or bname == "GiantFoot"


func _can_coordinator_latch(body: RigidBody3D) -> bool:
	if _coordinator == null or not is_instance_valid(_coordinator):
		return true
	if _coordinator.has_method("can_latch"):
		return bool(_coordinator.can_latch(body))
	return true


func _pick_aggro_target() -> RigidBody3D:
	var candidates: Array[RigidBody3D] = []
	if prefer_third_leg:
		for b in [_giant_foot, _broken_shin, _giant_thigh, _torso]:
			if b != null and is_instance_valid(b):
				candidates.append(b)
	else:
		for b in [_torso, _giant_foot, _broken_shin, _giant_thigh]:
			if b != null and is_instance_valid(b):
				candidates.append(b)

	var best: RigidBody3D = null
	var best_score := INF
	for b in candidates:
		var d := global_position.distance_to(b.global_position)
		if d <= aggro_radius and _can_coordinator_latch(b):
			var penalty := 0.0
			if prefer_third_leg and b == _torso:
				penalty = 2.0
			var score := d + penalty
			if score < best_score:
				best_score = score
				best = b
	return best


func _sample_ground_y(x: float, z: float, fallback_y: float) -> float:
	if _terrain_data != null and _terrain_data.has_method("sample_height_and_normal"):
		var sample: Variant = _terrain_data.sample_height_and_normal(x, z)
		if typeof(sample) == TYPE_DICTIONARY and bool(sample.get("in_bounds", false)):
			var y_val := float(sample.get("y", fallback_y))
			if is_finite(y_val):
				return y_val
	return fallback_y


func _face_direction(dir: Vector3) -> void:
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() > 0.0025:
		var target_yaw := atan2(flat.x, flat.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 0.22)


func _apply_safe_force(rb: RigidBody3D, force: Vector3, max_mag: float) -> void:
	if _coordinator != null and _coordinator.has_method("safe_apply_force"):
		_coordinator.safe_apply_force(rb, force, max_mag)
		return
	if rb == null or not is_instance_valid(rb) or not force.is_finite():
		return
	var clamped := force.limit_length(max_mag)
	if clamped.is_finite() and clamped.length_squared() > 0.000001:
		rb.sleeping = false
		rb.apply_central_force(clamped)


func _apply_safe_impulse(rb: RigidBody3D, impulse: Vector3, max_mag: float) -> void:
	if _coordinator != null and _coordinator.has_method("safe_apply_impulse"):
		_coordinator.safe_apply_impulse(rb, impulse, max_mag)
		return
	if rb == null or not is_instance_valid(rb) or not impulse.is_finite():
		return
	var clamped := impulse.limit_length(max_mag)
	if clamped.is_finite() and clamped.length_squared() > 0.000001:
		rb.sleeping = false
		rb.apply_central_impulse(clamped)


func _apply_safe_torque(rb: RigidBody3D, torque: Vector3, max_mag: float) -> void:
	if _coordinator != null and _coordinator.has_method("safe_apply_torque"):
		_coordinator.safe_apply_torque(rb, torque, max_mag)
		return
	if rb == null or not is_instance_valid(rb) or not torque.is_finite():
		return
	var clamped := torque.limit_length(max_mag)
	if clamped.is_finite() and clamped.length_squared() > 0.000001:
		rb.sleeping = false
		rb.apply_torque(clamped)


func _apply_default_jaw_motion(state: int) -> void:
	if _jaw_upper == null and _jaw_lower == null:
		return
	var chomp := 0.0
	if state == HazardState.LATCHED:
		chomp = absf(sin(_anim_time * 22.0)) * 0.45
	elif state == HazardState.CHASING_LUNGE or state == HazardState.EMERGING:
		chomp = 0.35 + absf(sin(_anim_time * 10.0)) * 0.25
	else:
		chomp = 0.08 + absf(sin(_anim_time * 2.5)) * 0.08

	if _jaw_upper != null and is_instance_valid(_jaw_upper):
		_jaw_upper.rotation.x = -chomp
	if _jaw_lower != null and is_instance_valid(_jaw_lower):
		_jaw_lower.rotation.x = chomp


## Virtual hook overridden by M6/M7/M8 hazard subclasses for procedural animation.
func _on_hazard_animate(_delta: float, _state: int) -> void:
	pass
