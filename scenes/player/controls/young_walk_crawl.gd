extends RefCounted

## Young Stage Control Scheme (Starter / Tutorial):
## Nimble walk-and-crawl movement without the heavy giant third leg.
## - WASD / Arrows: Walk upright up the hill
## - Hold Shift or Hold LMB (or push up steep slopes): Drop into hands-and-knees Crawl
## - Space: Energetic little hop

const WALK_SPEED: float = 6.8
const CRAWL_SPEED: float = 5.4
const GROUND_ACCEL: float = 115.0
const CRAWL_ACCEL: float = 145.0
const AIR_ACCEL: float = 48.0
const STOP_ACCEL: float = 140.0
const HOP_IMPULSE: float = 20.5

const COYOTE_TIME: float = 0.16
const JUMP_BUFFER_TIME: float = 0.12
const JUMP_COOLDOWN: float = 0.22

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _stride_phase: float = 0.0
var _crawl_blend: float = 0.0
var _facing_yaw: float = 0.0


static func get_display_name() -> String:
	return "Young Stage: Walk & Crawl (No 3rd Leg)"


static func get_controls_help() -> String:
	return (
		"WASD: Walk  |  Hold SHIFT or LMB: Crawl up steep slopes  |  SPACE: Hop\n"
		+ "Y: Toggle Young / Middle Age  |  0-5: Switch Character  |  RMB Drag: Camera  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_jump_cooldown = 0.0
	_stride_phase = 0.0
	_crawl_blend = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(2.4, 5.5)


func deactivate(player: Node3D) -> void:
	if player != null:
		_reset_anim_pose(player)


func handle_input(_player: Node3D, event: InputEvent) -> void:
	if event.is_action_pressed("brace"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event is InputEventKey:
		var key_ev := event as InputEventKey
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_jump_buffer_timer = JUMP_BUFFER_TIME


func step_physics(player: Node3D, delta: float) -> Dictionary:
	var torso: RigidBody3D = player.torso
	if torso == null or not is_instance_valid(torso):
		return {}

	var grounded: bool = _is_grounded(player, torso)
	if grounded:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	_jump_cooldown = maxf(0.0, _jump_cooldown - delta)
	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	var move_dir := _get_camera_relative_input(player)
	var is_moving := move_dir.length_squared() > 0.01

	# Crawl when holding Shift or Left Mouse Button (or pressing uphill while slow on a steep slope).
	var manual_crawl := Input.is_key_pressed(KEY_SHIFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var horiz_speed := Vector2(torso.linear_velocity.x, torso.linear_velocity.z).length()
	var steep_auto_crawl := is_moving and grounded and move_dir.z < -0.35 and horiz_speed < 2.2
	var is_crawling := manual_crawl or steep_auto_crawl

	var target_crawl := 1.0 if is_crawling else 0.0
	_crawl_blend = lerpf(_crawl_blend, target_crawl, clampf(delta * 8.5, 0.0, 1.0))

	if is_moving:
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		_facing_yaw = lerp_angle(_facing_yaw, target_yaw, clampf(delta * 10.0, 0.0, 1.0))

	# Keep torso upright (or pitched forward into a crawl) smoothly without spinning out.
	var desired_pitch := lerpf(0.0, -0.82, _crawl_blend)
	var desired_basis := Basis.from_euler(Vector3(desired_pitch, _facing_yaw, 0.0))
	var rot_err := (desired_basis * torso.global_transform.basis.inverse()).get_euler()
	var upright_torque := (rot_err * 32.0 - torso.angular_velocity * 6.5) * torso.mass
	if upright_torque.is_finite():
		torso.apply_torque(upright_torque.limit_length(85.0))

	# Movement force (walk vs high-traction crawl).
	if is_moving:
		var max_spd := CRAWL_SPEED if is_crawling else WALK_SPEED
		var accel := (CRAWL_ACCEL if is_crawling else GROUND_ACCEL) if grounded else AIR_ACCEL
		player.set_torso_grip(0.32 if is_crawling else 0.22, 0.65 if is_crawling else 0.45)

		var cur_horiz := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		var desired_vel := move_dir * max_spd
		var dv := desired_vel - cur_horiz
		var force := dv * (accel * 0.16) * torso.mass
		# Extra slope-climbing grip push while crawling so the young character scrambles up steep hills.
		if is_crawling and grounded:
			force += move_dir * (torso.mass * 18.0) + Vector3.UP * (torso.mass * 3.8)
		if force.is_finite():
			torso.apply_central_force(force.limit_length(220.0))
	else:
		player.set_torso_grip(3.2, 7.0)
		if grounded:
			var brake := Vector3(-torso.linear_velocity.x, 0.0, -torso.linear_velocity.z) * (STOP_ACCEL * 0.12) * torso.mass
			if brake.is_finite():
				torso.apply_central_force(brake.limit_length(140.0))

	# Energetic little hop on Space.
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and _jump_cooldown <= 0.0:
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_jump_cooldown = JUMP_COOLDOWN
		var hop_vec := Vector3(move_dir.x * 2.4, HOP_IMPULSE, move_dir.z * 2.4)
		torso.apply_central_impulse(hop_vec)

	# Animate the Young character's arms & legs walking or scrambling!
	_animate_young_limbs(player, delta, is_moving, is_crawling, horiz_speed)

	return {
		"bar_title": "CRAWLING" if is_crawling else ("WALKING" if is_moving else "YOUNG READY"),
		"bar_ratio": _crawl_blend if is_crawling else clampf(horiz_speed / WALK_SPEED, 0.0, 1.0),
		"status_text": "CRAWLING UP!" if is_crawling else "",
		"is_bracing": is_crawling,
	}


func _animate_young_limbs(player: Node3D, delta: float, is_moving: bool, is_crawling: bool, horiz_speed: float) -> void:
	var torso: Node3D = player.torso
	if torso == null:
		return
	var anim_root := torso.get_node_or_null("VisualSkin/YoungAnimRoot") as Node3D
	if anim_root == null:
		return

	var cadence := (14.5 if is_crawling else 10.5) * clampf(horiz_speed / 4.2, 0.35, 1.45)
	if is_moving:
		_stride_phase += delta * cadence
	else:
		_stride_phase = lerpf(_stride_phase, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	var swing := sin(_stride_phase) * (0.92 if is_crawling else 0.72) if is_moving else 0.0
	var reach_forward := lerpf(0.0, 1.25, _crawl_blend)

	var l_arm := anim_root.get_node_or_null("LeftArmPivot") as Node3D
	var r_arm := anim_root.get_node_or_null("RightArmPivot") as Node3D
	var l_leg := anim_root.get_node_or_null("LeftLegPivot") as Node3D
	var r_leg := anim_root.get_node_or_null("RightLegPivot") as Node3D

	if l_arm != null:
		l_arm.rotation.x = reach_forward + swing
	if r_arm != null:
		r_arm.rotation.x = reach_forward - swing
	if l_leg != null:
		l_leg.rotation.x = -swing * 1.15
	if r_leg != null:
		r_leg.rotation.x = swing * 1.15


func _reset_anim_pose(player: Node3D) -> void:
	var torso: Node3D = player.torso
	if torso == null:
		return
	var anim_root := torso.get_node_or_null("VisualSkin/YoungAnimRoot") as Node3D
	if anim_root == null:
		return
	for n in ["LeftArmPivot", "RightArmPivot", "LeftLegPivot", "RightLegPivot"]:
		var p := anim_root.get_node_or_null(n) as Node3D
		if p != null:
			p.rotation = Vector3.ZERO


func _get_camera_relative_input(player: Node3D) -> Vector3:
	var raw_x := 0.0
	var raw_z := 0.0
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A):
		raw_x -= 1.0
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D):
		raw_x += 1.0
	if Input.is_action_pressed("move_forward") or Input.is_key_pressed(KEY_W):
		raw_z -= 1.0
	if Input.is_action_pressed("move_back") or Input.is_key_pressed(KEY_S):
		raw_z += 1.0

	if absf(raw_x) < 0.01 and absf(raw_z) < 0.01:
		return Vector3.ZERO

	var cam: Camera3D = player.camera
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	if cam != null and is_instance_valid(cam):
		forward = -cam.global_transform.basis.z
		forward.y = 0.0
		if forward.length_squared() > 0.001:
			forward = forward.normalized()
		else:
			forward = Vector3.FORWARD
		right = cam.global_transform.basis.x
		right.y = 0.0
		if right.length_squared() > 0.001:
			right = right.normalized()
		else:
			right = Vector3.RIGHT

	var dir := right * raw_x + forward * (-raw_z)
	return dir.normalized() if dir.length_squared() > 0.001 else Vector3.ZERO


func _is_grounded(player: Node3D, torso: RigidBody3D) -> bool:
	var world := player.get_world_3d()
	if world == null:
		return true
	var space := world.direct_space_state
	if space == null:
		return true
	var from := torso.global_position
	var to := from + Vector3.DOWN * 0.92
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit := space.intersect_ray(query)
	return not hit.is_empty()
