extends AnimatableBody3D

## Moving pyramid-themed NPC obstacle (patrols left-right, up-down, or along slopes).
## Supports themed_monsters parity: cast punt & melee hit -> real Jolt RigidBody3D ragdoll,
## 7.5s ENRAGED AGGRO MODE (flashes red, chases at 1.65x speed, slams), and permanent cliff ring-out.
@export_group("Patrol Movement")
@export var move_axis: Vector3 = Vector3(1.0, 0.0, 0.0)
@export var patrol_distance: float = 3.6
@export var move_speed: float = 1.7
@export var phase_offset: float = 0.0
@export var bob_amplitude: float = 0.14
@export var bob_frequency: float = 5.5
@export var face_movement_direction: bool = true

@export_group("Knockback")
@export var knockback_impulse: float = 28.0
@export var upward_bump_impulse: float = 11.0
@export var hit_cooldown: float = 0.65

@export_group("Combat & Aggro")
@export var aggro_duration: float = 7.5
@export var enraged_speed_multiplier: float = 1.65
@export var ragdoll_duration: float = 2.5
@export var cliff_ringout_x: float = 16.0
@export var cliff_ringout_drop_y: float = 6.0

@onready var hit_area: Area3D = $HitArea
@onready var visual_root: Node3D = $VisualRoot

var _origin_pos: Vector3
var _initial_origin_pos: Vector3
var _home_pos: Vector3
var _time: float = 0.0
var _cooldowns: Dictionary = {}
var _player: Node3D = null

var _is_dead: bool = false
var _aggro_timer: float = 0.0
var _was_enraged: bool = false
var _slam_cooldown: float = 0.0
var _ragdoll_body: RigidBody3D = null
var _ragdoll_timer: float = 0.0
var _orig_collision_layer: int = 1
var _orig_collision_mask: int = 6

var _enraged_mat: StandardMaterial3D = null
var _orig_materials: Dictionary = {}
var _enraged_flash_active: bool = false


func _ready() -> void:
	if not is_in_group("themed_monsters"):
		add_to_group("themed_monsters")
	_origin_pos = position
	_initial_origin_pos = position
	_home_pos = global_position
	_orig_collision_layer = collision_layer
	_orig_collision_mask = collision_mask
	_time = phase_offset
	if hit_area:
		hit_area.body_entered.connect(_on_hit_area_body_entered)


func reset_monster() -> void:
	_cleanup_ragdoll()
	_is_dead = false
	_aggro_timer = 0.0
	_was_enraged = false
	_slam_cooldown = 0.0
	_cooldowns.clear()
	_set_enraged_flash(false)
	_origin_pos = _initial_origin_pos
	position = _initial_origin_pos
	_home_pos = global_position
	visible = true
	collision_layer = _orig_collision_layer
	collision_mask = _orig_collision_mask
	if hit_area:
		hit_area.monitoring = true


func receive_cast_punt(impulse: Vector3) -> bool:
	if _is_dead or is_instance_valid(_ragdoll_body):
		return false
	var player := _resolve_player()
	var launch_vel := impulse.limit_length(20.0)
	launch_vel.y = clampf(launch_vel.y, 4.5, 9.5)
	if is_instance_valid(player) and player.has_method("spawn_red_burst"):
		player.spawn_red_burst(global_position + Vector3(0.0, 0.5, 0.0), 10, 3.8)
	_aggro_timer = aggro_duration
	_was_enraged = true
	_spawn_physics_ragdoll(launch_vel, ragdoll_duration)
	if is_instance_valid(player) and player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("PATROL ENRAGED!", 2.2)
	return false


func take_melee_hit(hit_dir: Vector3, _damage: int = 1, knockback_force: float = 18.0) -> Dictionary:
	if _is_dead or is_instance_valid(_ragdoll_body):
		return {"hit": false, "killed": false, "was_latched": false, "enraged": false, "name": name}
	var flat_dir := Vector3(hit_dir.x, 0.0, hit_dir.z)
	if flat_dir.length_squared() < 0.01:
		flat_dir = Vector3(0.0, 0.0, -1.0)
	else:
		flat_dir = flat_dir.normalized()
	var kb := clampf(knockback_force, 10.0, 20.0)
	var launch := (flat_dir * kb + Vector3.UP * 6.5).limit_length(20.0)
	receive_cast_punt(launch)
	return {"hit": true, "killed": false, "was_latched": false, "enraged": true, "name": name}


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta
	if _slam_cooldown > 0.0:
		_slam_cooldown = maxf(0.0, _slam_cooldown - delta)

	# Tick per-body hit cooldowns.
	var expired: Array = []
	for key in _cooldowns.keys():
		_cooldowns[key] -= delta
		if _cooldowns[key] <= 0.0:
			expired.append(key)
	for key in expired:
		_cooldowns.erase(key)

	if is_instance_valid(_ragdoll_body):
		_ragdoll_timer -= delta
		if not _is_dead and _is_cliff_ringout(_ragdoll_body.global_position):
			_trigger_permanent_ringout()
		if not _is_dead and _aggro_timer > 0.0:
			_set_enraged_flash(sin(_time * 18.0) > 0.0)
		else:
			_set_enraged_flash(false)
		if _ragdoll_timer <= 0.0:
			var landed_pos := _ragdoll_body.global_position
			if not _is_dead and _is_cliff_ringout(landed_pos):
				_trigger_permanent_ringout()
			_cleanup_ragdoll()
			if _is_dead:
				visible = false
				collision_layer = 0
				if hit_area:
					hit_area.monitoring = false
			else:
				var ground_y := _sample_ground_y(landed_pos)
				global_position = Vector3(landed_pos.x, ground_y, landed_pos.z)
				_origin_pos = position
				collision_layer = _orig_collision_layer
				collision_mask = _orig_collision_mask
				if hit_area:
					hit_area.monitoring = true
				_aggro_timer = maxf(_aggro_timer, aggro_duration)
		return

	if _is_dead:
		return

	if _aggro_timer > 0.0:
		_aggro_timer = maxf(0.0, _aggro_timer - delta)
		_set_enraged_flash(_aggro_timer > 0.0 and sin(_time * 18.0) > 0.0)
		_step_enraged_chase(delta)
		if _aggro_timer <= 0.0:
			_set_enraged_flash(false)
			_origin_pos = position
			_was_enraged = false
		return
	elif _enraged_flash_active:
		_set_enraged_flash(false)

	var axis := move_axis.normalized() if move_axis.length_squared() > 0.001 else Vector3.RIGHT
	var offset := sin(_time * move_speed) * patrol_distance
	var bob := absf(sin(_time * bob_frequency)) * bob_amplitude
	position = _origin_pos + axis * offset + Vector3.UP * bob

	if face_movement_direction and visual_root:
		var vel_sign := cos(_time * move_speed)
		var dir := axis * (1.0 if vel_sign >= 0.0 else -1.0)
		var flat_dir := Vector3(dir.x, 0.0, dir.z)
		if flat_dir.length_squared() > 0.01:
			visual_root.rotation.y = atan2(flat_dir.x, flat_dir.z)


func _step_enraged_chase(delta: float) -> void:
	var player := _resolve_player()
	var target_body := _find_nearest_player_body(player)
	if not is_instance_valid(target_body):
		return
	var to_t := target_body.global_position - global_position
	var flat_to := Vector3(to_t.x, 0.0, to_t.z)
	if flat_to.length_squared() > 0.04:
		var chase_dir := flat_to.normalized()
		var chase_speed := maxf(move_speed, 2.2) * enraged_speed_multiplier
		var next_pos := global_position + chase_dir * (chase_speed * delta)
		next_pos.y = _sample_ground_y(next_pos)
		if _is_cliff_ringout(next_pos):
			_trigger_permanent_ringout()
			_spawn_physics_ragdoll((chase_dir * 6.5 + Vector3.DOWN * 3.0).limit_length(20.0), ragdoll_duration)
			return
		if next_pos.is_finite():
			global_position = next_pos
		if visual_root:
			visual_root.rotation.y = atan2(chase_dir.x, chase_dir.z)
			visual_root.position.y = absf(sin(_time * 10.0)) * maxf(bob_amplitude, 0.12)

	if _slam_cooldown <= 0.0 and global_position.distance_to(target_body.global_position) <= 1.65:
		_slam_cooldown = 1.25
		_slam_player(player, target_body, true)


func _on_hit_area_body_entered(body: Node3D) -> void:
	if _is_dead or is_instance_valid(_ragdoll_body):
		return
	if not (body is RigidBody3D):
		return
	var rb := body as RigidBody3D
	var id := rb.get_instance_id()
	if _cooldowns.has(id):
		return
	_cooldowns[id] = hit_cooldown

	var player := _resolve_player(rb)
	var is_enraged := _aggro_timer > 0.0
	var is_player_limb := ((rb.collision_layer & 2) != 0) or (is_instance_valid(player) and rb.get_parent() == player)

	if is_player_limb and is_instance_valid(player):
		_slam_player(player, rb, is_enraged)
	else:
		var away := rb.global_position - global_position
		away.y = 0.0
		if away.length_squared() < 0.01:
			away = Vector3(0.0, 0.0, 1.0)
		away = away.normalized()
		# Bias slightly downhill (+Z) for classic Sisyphus slapstick!
		var push_dir := (away + Vector3(0.0, 0.0, 0.45)).normalized()
		rb.apply_central_impulse(push_dir * knockback_impulse + Vector3.UP * upward_bump_impulse)


func _slam_player(player: Node3D, hit_rb: RigidBody3D, is_enraged: bool) -> void:
	var away := hit_rb.global_position - global_position
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(0.0, 0.0, 1.0)
	away = away.normalized()
	var push_dir := (away + Vector3(0.0, 0.0, 0.45)).normalized()
	var mult := 1.35 if is_enraged else 1.0
	var imp := push_dir * (knockback_impulse * mult) + Vector3.UP * (upward_bump_impulse * mult)
	if imp.is_finite():
		hit_rb.sleeping = false
		hit_rb.apply_central_impulse(imp)

	if is_instance_valid(player):
		if player.has_method("spawn_red_burst"):
			player.spawn_red_burst(hit_rb.global_position, 14 if is_enraged else 10, 3.8 if is_enraged else 3.2)
		if player.has_method("take_hazard_damage"):
			player.take_hazard_damage("moving_obstacle")
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_patrol_bonk"):
			am.play_patrol_bonk()
		if is_enraged and player.has_method("trigger_trick_callout"):
			player.trigger_trick_callout("PATROL ENRAGED!", 1.8)


func _spawn_physics_ragdoll(launch_vel: Vector3, duration: float) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	_cleanup_ragdoll()
	collision_layer = 0
	if hit_area:
		hit_area.monitoring = false

	var rb := RigidBody3D.new()
	rb.name = "PatrolRagdoll_" + name
	rb.mass = 6.0
	rb.collision_layer = 8
	rb.collision_mask = 1
	rb.continuous_cd = true
	rb.linear_damp = 0.60
	rb.angular_damp = 0.55

	var pmat := PhysicsMaterial.new()
	pmat.bounce = 0.08
	pmat.friction = 0.85
	rb.physics_material_override = pmat

	var rad := _estimate_ragdoll_radius()
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = rad
	col.shape = sph
	rb.add_child(col)

	get_parent().add_child(rb)
	rb.global_position = global_position + Vector3(0.0, rad + 0.14, 0.0)
	rb.linear_velocity = launch_vel.limit_length(20.0)
	rb.angular_velocity = Vector3(
		randf_range(-9.0, 9.0),
		randf_range(-11.0, 11.0),
		randf_range(-9.0, 9.0)
	)

	if is_instance_valid(visual_root):
		visual_root.reparent(rb, false)
		visual_root.position = Vector3(0.0, -rad, 0.0)
		visual_root.rotation = Vector3.ZERO

	_ragdoll_body = rb
	_ragdoll_timer = maxf(0.8, duration)


func _cleanup_ragdoll() -> void:
	if is_instance_valid(_ragdoll_body):
		if is_instance_valid(visual_root) and visual_root.get_parent() == _ragdoll_body:
			visual_root.reparent(self, false)
			visual_root.position = Vector3.ZERO
			visual_root.rotation = Vector3.ZERO
		_ragdoll_body.queue_free()
	_ragdoll_body = null
	_ragdoll_timer = 0.0


func _estimate_ragdoll_radius() -> float:
	if not is_instance_valid(visual_root):
		return 0.68
	var max_extent := 0.0
	var stack: Array[Node] = [visual_root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var aabb := (n as MeshInstance3D).mesh.get_aabb()
			max_extent = maxf(max_extent, maxf(aabb.size.x, aabb.size.z) * 0.5)
	if max_extent <= 0.05:
		return 0.68
	return clampf(max_extent * 0.78, 0.45, 1.05)


func _is_cliff_ringout(pos: Vector3) -> bool:
	return absf(pos.x) > cliff_ringout_x or pos.y < _home_pos.y - cliff_ringout_drop_y


func _trigger_permanent_ringout() -> void:
	if _is_dead:
		return
	_is_dead = true
	_aggro_timer = 0.0
	_set_enraged_flash(false)
	var player := _resolve_player()
	if is_instance_valid(player) and player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("RING OUT!", 1.8)


func _sample_ground_y(pos: Vector3) -> float:
	if not is_inside_tree():
		return pos.y
	var space := get_world_3d().direct_space_state
	if space == null:
		return pos.y
	var query := PhysicsRayQueryParameters3D.create(
		Vector3(pos.x, pos.y + 2.2, pos.z),
		Vector3(pos.x, pos.y - 6.0, pos.z),
		1
	)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		return float((hit["position"] as Vector3).y)
	return pos.y


func _resolve_player(body: Node = null) -> Node3D:
	var cur: Node = body
	while is_instance_valid(cur):
		if cur is Node3D and cur.has_method("take_hazard_damage"):
			_player = cur as Node3D
			return _player
		cur = cur.get_parent()
	if is_instance_valid(_player):
		return _player
	if is_inside_tree():
		var players := get_tree().get_nodes_in_group("players")
		for p in players:
			if p is Node3D and is_instance_valid(p):
				_player = p as Node3D
				return _player
	return null


func _find_nearest_player_body(player: Node3D) -> RigidBody3D:
	if not is_instance_valid(player):
		return null
	var best: RigidBody3D = null
	var best_d := INF
	for prop in ["torso", "broken_shin", "giant_foot", "giant_thigh"]:
		var candidate: Variant = player.get(prop)
		if candidate is RigidBody3D and is_instance_valid(candidate):
			var rb := candidate as RigidBody3D
			if not rb.visible or rb.freeze:
				continue
			var d := global_position.distance_squared_to(rb.global_position)
			if d < best_d:
				best_d = d
				best = rb
	return best


func _set_enraged_flash(active: bool) -> void:
	if active == _enraged_flash_active:
		return
	_enraged_flash_active = active
	if not is_instance_valid(visual_root):
		return
	if active:
		if _enraged_mat == null:
			_enraged_mat = StandardMaterial3D.new()
			_enraged_mat.albedo_color = Color(1.0, 0.14, 0.10)
			_enraged_mat.roughness = 0.35
			_enraged_mat.emission_enabled = true
			_enraged_mat.emission = Color(1.0, 0.10, 0.06)
			_enraged_mat.emission_energy_multiplier = 2.0
		var stack: Array[Node] = [visual_root]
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
