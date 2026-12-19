extends RefCounted

## Scheme F9: Fall Guys (Run, Jump & Belly-Flop Dive)
## Ultra-simple 3-input arcade feel:
## - WASD: Bouncy, super-responsive bean run with fast turning & slope stability
## - SPACE: Snappy jump with 0.15s coyote time (or Wheelbarrow Turbo when docked)
## - LMB: Superman Belly-Flop Dive (ground or mid-air) that whips the giant third leg
##   cartwheeling over pyramid ledges and boulders (0.95s cooldown).
## Never binds RMB so global WoW camera orbit/scroll always stays free.

const RUN_SPEED: float = 8.2
const WHEELBARROW_SPEED: float = 14.0
const GROUND_ACCEL: float = 155.0
const AIR_ACCEL: float = 55.0
const DIVE_AIR_ACCEL: float = 28.0
const STOP_ACCEL: float = 145.0

const COYOTE_TIME: float = 0.15
const JUMP_BUFFER_TIME: float = 0.12
const JUMP_COOLDOWN: float = 0.22
const JUMP_TORSO_IMPULSE: float = 27.5
const JUMP_THIGH_IMPULSE: float = 18.0
const JUMP_SHIN_IMPULSE: float = 11.0

const DIVE_COOLDOWN: float = 0.95
const DIVE_ACTIVE_DURATION: float = 0.44
const DIVE_TORSO_FWD_IMPULSE: float = 26.0
const DIVE_TORSO_UP_IMPULSE: float = 16.0
const DIVE_THIGH_FWD_IMPULSE: float = 24.0
const DIVE_THIGH_UP_IMPULSE: float = 22.0
const DIVE_SHIN_FWD_IMPULSE: float = 42.0
const DIVE_SHIN_UP_IMPULSE: float = 36.0
const DIVE_FOOT_FWD_IMPULSE: float = 38.0
const DIVE_FOOT_UP_IMPULSE: float = 34.0

const WB_TURBO_COOLDOWN: float = 1.35

const RUN_FRICTION: float = 0.30
const RUN_DAMP: float = 0.40
const IDLE_FRICTION: float = 2.60
const IDLE_DAMP: float = 6.20
const AIR_FRICTION: float = 0.22
const AIR_DAMP: float = 0.18
const DIVE_SLIDE_FRICTION: float = 0.14
const DIVE_SLIDE_DAMP: float = 0.25

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cooldown: float = 0.0

var _dive_cooldown: float = 0.0
var _dive_active_timer: float = 0.0
var _dive_queued: bool = false
var _dive_dir: Vector3 = Vector3.FORWARD

var _wb_turbo_timer: float = 0.0
var _waddle_phase: float = 0.0


static func get_display_name() -> String:
	return "F9: Fall Guys (WASD + Jump + LMB Dive)"


static func get_controls_help() -> String:
	return (
		"WASD: Run  |  SPACE: Jump  |  LMB: Belly-Flop Dive!\n"
		+ "RMB Drag: Rotate Camera  |  Scroll: Zoom\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		var cam_rig: Node3D = player.camera_rig
		if cam_rig != null:
			if cam_rig.has_method("set_orbit_enabled"):
				cam_rig.set_orbit_enabled(true)
			if cam_rig.has_method("set_free_look_mode"):
				cam_rig.set_free_look_mode(false)


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_jump_cooldown = 0.0
	_dive_cooldown = 0.0
	_dive_active_timer = 0.0
	_dive_queued = false
	_dive_dir = Vector3.FORWARD
	_wb_turbo_timer = 0.0
	_waddle_phase = 0.0


func handle_input(_player: Node3D, event: InputEvent) -> void:
	if event.is_action_pressed("heave_leg", false):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event.is_action_pressed("reset_player", false):
		_reset_state()
	elif event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		# Only bind LMB for Belly-Flop Dive; never touch RMB (global WoW camera orbit).
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_dive_queued = true


func step_physics(player: Node3D, delta: float) -> Dictionary:
	_tick_timers(delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig

	var cam_basis: Basis = Basis.IDENTITY
	if cam_rig != null and cam_rig.has_method("get_flat_basis"):
		cam_basis = cam_rig.get_flat_basis()

	var torso_grounded: bool = player.is_torso_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if torso_grounded and _jump_cooldown <= 0.0:
		_coyote_timer = COYOTE_TIME

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	move_dir.y = 0.0
	var has_move: bool = move_dir.length_squared() > 0.001
	if has_move:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	# 1. Trigger Belly-Flop Dive on LMB (ground or mid-air)
	if _dive_queued:
		_dive_queued = false
		if _dive_cooldown <= 0.0:
			var dive_dir: Vector3 = _resolve_dive_direction(move_dir, has_move, cam_basis)
			_dive_dir = dive_dir
			_dive_cooldown = DIVE_COOLDOWN
			_dive_active_timer = DIVE_ACTIVE_DURATION
			if wb_active:
				_perform_wheelbarrow_dive_pop(torso, thigh, shin, foot, dive_dir)
			else:
				_perform_belly_flop_dive(torso, thigh, shin, foot, dive_dir)

	# 2. Snappy SPACE Jump (0.15s coyote time) or Wheelbarrow Turbo
	if _jump_buffer_timer > 0.0 and _jump_cooldown <= 0.0:
		if wb_active:
			if _wb_turbo_timer <= 0.0:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_wb_turbo_timer = WB_TURBO_COOLDOWN
				_jump_buffer_timer = 0.0
				_jump_cooldown = 0.26
		elif _coyote_timer > 0.0:
			_dive_active_timer = 0.0
			_perform_jump(torso, thigh, shin, move_dir)
			_jump_buffer_timer = 0.0
			_coyote_timer = 0.0
			_jump_cooldown = JUMP_COOLDOWN

	# 3. Locomotion, Pose & Wheelbarrow Drive
	var is_diving: bool = _dive_active_timer > 0.0 and not wb_active
	if is_diving:
		_step_dive_pose_and_steer(player, torso, move_dir, has_move)
	else:
		_step_run_movement(
			player,
			torso,
			shin,
			foot,
			move_dir,
			has_move,
			delta,
			torso_grounded,
			wb_active
		)

	if wb_active:
		player.drive_wheelbarrow(move_dir, false)

	return _build_hud_state(wb_active, is_diving)


func _tick_timers(delta: float) -> void:
	if _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	if _jump_cooldown > 0.0:
		_jump_cooldown = maxf(0.0, _jump_cooldown - delta)
	if _dive_cooldown > 0.0:
		_dive_cooldown = maxf(0.0, _dive_cooldown - delta)
	if _dive_active_timer > 0.0:
		_dive_active_timer = maxf(0.0, _dive_active_timer - delta)
	if _wb_turbo_timer > 0.0:
		_wb_turbo_timer = maxf(0.0, _wb_turbo_timer - delta)


func _resolve_dive_direction(move_dir: Vector3, has_move: bool, cam_basis: Basis) -> Vector3:
	if has_move:
		return move_dir
	var cam_fwd: Vector3 = -cam_basis.z
	cam_fwd.y = 0.0
	if cam_fwd.length_squared() > 0.001:
		return cam_fwd.normalized()
	return Vector3.FORWARD


func _step_run_movement(
	player: Node3D,
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	has_move: bool,
	delta: float,
	torso_grounded: bool,
	wb_active: bool
) -> void:
	if torso_grounded or wb_active:
		if has_move:
			player.set_torso_grip(RUN_FRICTION, RUN_DAMP)
		else:
			player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	player.keep_torso_upright(26.0)
	if has_move:
		player.steer_torso_yaw(move_dir, 14.5)

	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)
	var target_speed: float = WHEELBARROW_SPEED if wb_active else RUN_SPEED
	var max_accel: float = GROUND_ACCEL if (torso_grounded or wb_active) else AIR_ACCEL

	if has_move:
		var desired_vel: Vector3 = move_dir * target_speed
		var vel_error: Vector3 = desired_vel - horiz_vel
		var accel_vec: Vector3 = (vel_error * inv_dt).limit_length(max_accel)
		torso.apply_central_force(accel_vec * torso.mass)

		# Bouncy Fall Guys bean trot + lift assist so the giant cast doesn't snag on stone lips.
		if torso_grounded and not wb_active:
			_waddle_phase += delta * 14.0
			var bounce_lift: float = 14.0 + 7.0 * absf(sin(_waddle_phase))
			torso.apply_central_force(Vector3.UP * bounce_lift)

			var to_torso: Vector3 = torso.global_position - shin.global_position
			if to_torso.length() > 1.75:
				var tug_dir: Vector3 = (to_torso + Vector3.UP * 0.45).normalized()
				shin.apply_central_force(tug_dir * 38.0)
				foot.apply_central_force(tug_dir * 18.0)
	elif torso_grounded and not wb_active and _jump_cooldown <= 0.0:
		var stop_accel: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
		torso.apply_central_force(stop_accel * torso.mass)


func _step_dive_pose_and_steer(
	player: Node3D,
	torso: RigidBody3D,
	move_dir: Vector3,
	has_move: bool
) -> void:
	player.set_torso_grip(DIVE_SLIDE_FRICTION, DIVE_SLIDE_DAMP)

	# Hold a Superman horizontal belly-flop pose while flying/sliding.
	var target_up: Vector3 = (_dive_dir * 0.92 + Vector3.UP * 0.38).normalized()
	var current_up: Vector3 = torso.global_transform.basis.y
	var tilt_axis: Vector3 = current_up.cross(target_up)
	torso.apply_torque(tilt_axis * 24.0)
	player.steer_torso_yaw(_dive_dir, 9.0)

	if has_move:
		torso.apply_central_force(move_dir * (DIVE_AIR_ACCEL * torso.mass))


func _perform_jump(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	move_dir: Vector3
) -> void:
	for body: RigidBody3D in [torso, thigh, shin]:
		if body.linear_velocity.y < 0.0:
			body.linear_velocity.y = 0.0

	torso.apply_central_impulse(Vector3.UP * JUMP_TORSO_IMPULSE + move_dir * 4.5)
	thigh.apply_central_impulse(Vector3.UP * JUMP_THIGH_IMPULSE + move_dir * 3.0)
	shin.apply_central_impulse(Vector3.UP * JUMP_SHIN_IMPULSE + move_dir * 2.0)


func _perform_belly_flop_dive(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	dive_dir: Vector3
) -> void:
	# Cancel downward fall speed so mid-air dives save slips and vault pyramid ledges.
	for body: RigidBody3D in [torso, thigh, shin, foot]:
		if body.linear_velocity.y < 0.0:
			body.linear_velocity.y = 0.0

	var right_axis: Vector3 = dive_dir.cross(Vector3.UP)
	if right_axis.length_squared() > 0.001:
		right_axis = right_axis.normalized()
	else:
		right_axis = Vector3.RIGHT

	# Launch torso into a horizontal Superman belly-flop.
	torso.apply_central_impulse(dive_dir * DIVE_TORSO_FWD_IMPULSE + Vector3.UP * DIVE_TORSO_UP_IMPULSE)
	torso.apply_torque_impulse(-right_axis * 11.0)

	# Whip the heavy Tower-of-Pisa third leg cartwheeling forward over boulders & steps.
	thigh.apply_central_impulse(dive_dir * DIVE_THIGH_FWD_IMPULSE + Vector3.UP * DIVE_THIGH_UP_IMPULSE)
	shin.apply_central_impulse(dive_dir * DIVE_SHIN_FWD_IMPULSE + Vector3.UP * DIVE_SHIN_UP_IMPULSE)
	foot.apply_central_impulse(dive_dir * DIVE_FOOT_FWD_IMPULSE + Vector3.UP * DIVE_FOOT_UP_IMPULSE)

	shin.apply_torque_impulse(-right_axis * 26.0 + dive_dir * 12.0)
	foot.apply_torque_impulse(-right_axis * 18.0 + dive_dir * 10.0)


func _perform_wheelbarrow_dive_pop(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	dive_dir: Vector3
) -> void:
	for body: RigidBody3D in [torso, thigh, shin, foot]:
		if body.linear_velocity.y < 0.0:
			body.linear_velocity.y = 0.0

	var right_axis: Vector3 = dive_dir.cross(Vector3.UP)
	if right_axis.length_squared() > 0.001:
		right_axis = right_axis.normalized()
	else:
		right_axis = Vector3.RIGHT

	torso.apply_central_impulse(dive_dir * 16.0 + Vector3.UP * 14.0)
	shin.apply_central_impulse(dive_dir * 22.0 + Vector3.UP * 18.0)
	foot.apply_central_impulse(dive_dir * 20.0 + Vector3.UP * 16.0)
	shin.apply_torque_impulse(-right_axis * 14.0)


func _build_hud_state(wb_active: bool, is_diving: bool) -> Dictionary:
	var ready_ratio: float = 1.0 - clampf(_dive_cooldown / DIVE_COOLDOWN, 0.0, 1.0)
	var bar_title: String = "DIVE READY"
	var status_text: String = "READY! [WASD] Run  |  [SPACE] Jump  |  [LMB] Dive!"

	if wb_active:
		bar_title = "DIVE READY" if _dive_cooldown <= 0.0 else "DIVE RECHARGE"
		status_text = "WHEELBARROW! [SPACE] Turbo  |  [LMB] Pop-Whip!"
	elif is_diving:
		bar_title = "BELLY-FLOP!"
		status_text = "SUPERMAN DIVE! Giant leg cartwheeling!"
	elif _dive_cooldown > 0.0:
		bar_title = "DIVE RECHARGE"
		status_text = "BOUNCING UP! Dive ready in a beat..."

	return {
		"bar_title": bar_title,
		"bar_ratio": ready_ratio,
		"status_text": status_text,
		"is_bracing": false,
	}
