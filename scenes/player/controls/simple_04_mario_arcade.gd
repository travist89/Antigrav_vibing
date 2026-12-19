extends RefCounted

## F4: Super Mario 64 (Crisp Arcade + Heavy Leg)
## Ultra-simple classic 3D platformer controls: WASD + SPACE Jump & Double-Jump.
## Zero mouse buttons needed for climbing; global RMB drag rotates the camera.

const RUN_SPEED: float = 8.2
const WHEELBARROW_SPEED: float = 14.5
const GROUND_ACCEL: float = 150.0
const AIR_ACCEL: float = 72.0
const STOP_ACCEL: float = 185.0

const COYOTE_TIME: float = 0.15
const JUMP_BUFFER_TIME: float = 0.12
const JUMP_COOLDOWN: float = 0.18
const WB_TURBO_COOLDOWN: float = 1.25

const JUMP_TORSO_IMPULSE: float = 29.0
const JUMP_THIGH_IMPULSE: float = 19.0
const JUMP_SHIN_IMPULSE: float = 11.0

const DOUBLE_JUMP_TORSO_IMPULSE: float = 31.0
const DOUBLE_JUMP_THIGH_IMPULSE: float = 21.0
const DOUBLE_JUMP_SHIN_IMPULSE: float = 14.0

const LEG_DRAG_START_DIST: float = 1.25
const LEG_DRAG_MAX_FORCE: float = 52.0
const FOOT_SKIM_FORCE: float = 16.0

const MOVE_FRICTION: float = 0.22
const MOVE_DAMP: float = 0.35
const IDLE_FRICTION: float = 3.0
const IDLE_DAMP: float = 7.5
const AIR_FRICTION: float = 0.18
const AIR_DAMP: float = 0.15

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _double_jump_available: bool = true
var _wb_turbo_timer: float = 0.0
var _jump_flash_timer: float = 0.0
var _last_jump_was_double: bool = false


static func get_display_name() -> String:
	return "F4: Mario 64 Arcade (WASD + Jump)"


static func get_controls_help() -> String:
	return (
		"WASD: Crisp Run  |  SPACE: Jump & Double-Jump!\n"
		+ "RMB Drag: Rotate Camera  |  Scroll: Zoom\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)


func deactivate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_jump_cooldown = 0.0
	_double_jump_available = true
	_wb_turbo_timer = 0.0
	_jump_flash_timer = 0.0
	_last_jump_was_double = false


func handle_input(_player: Node3D, event: InputEvent) -> void:
	# Strictly keyboard WASD + SPACE only — never consume or bind mouse buttons.
	if event.is_action_pressed("heave_leg", false):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event.is_action_pressed("reset_player", false):
		_reset_state()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _jump_cooldown > 0.0:
		_jump_cooldown = maxf(0.0, _jump_cooldown - delta)
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	if _wb_turbo_timer > 0.0:
		_wb_turbo_timer = maxf(0.0, _wb_turbo_timer - delta)
	if _jump_flash_timer > 0.0:
		_jump_flash_timer = maxf(0.0, _jump_flash_timer - delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig

	var cam_basis: Basis = Basis.IDENTITY
	if cam_rig != null and cam_rig.has_method("get_flat_basis"):
		cam_basis = cam_rig.get_flat_basis()

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	var can_reset_ground: bool = _jump_cooldown <= 0.0 and (
		torso_grounded
		or wb_active
		or (leg_grounded and absf(torso.linear_velocity.y) < 0.85)
	)
	if can_reset_ground:
		_coyote_timer = COYOTE_TIME
		_double_jump_available = true
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	move_dir.y = 0.0
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	_step_arcade_movement(
		player,
		torso,
		shin,
		foot,
		move_dir,
		delta,
		torso_grounded,
		wb_active
	)

	if wb_active:
		player.drive_wheelbarrow(move_dir, false)

	_step_jump_and_double_jump(
		player,
		torso,
		thigh,
		shin,
		move_dir,
		cam_basis,
		wb_active
	)

	return _build_hud_state(move_dir, torso_grounded, wb_active)


func _step_arcade_movement(
	player: Node3D,
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	delta: float,
	torso_grounded: bool,
	wb_active: bool
) -> void:
	var has_move: bool = move_dir.length_squared() > 0.001

	if torso_grounded or wb_active:
		if has_move:
			player.set_torso_grip(MOVE_FRICTION, MOVE_DAMP)
		else:
			player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	player.keep_torso_upright(24.0)
	if has_move:
		player.steer_torso_yaw(move_dir, 11.0)

	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)

	if has_move:
		var target_speed: float = WHEELBARROW_SPEED if wb_active else RUN_SPEED
		var max_accel: float = GROUND_ACCEL if (torso_grounded or wb_active) else AIR_ACCEL
		var desired_vel: Vector3 = move_dir * target_speed
		var vel_error: Vector3 = desired_vel - horiz_vel
		var accel_vec: Vector3 = (vel_error * inv_dt).limit_length(max_accel)
		torso.apply_central_force(accel_vec * torso.mass)

		if torso_grounded and not wb_active:
			torso.apply_central_force(Vector3.UP * 10.0)

		if not wb_active:
			_apply_uphill_leg_drag_assist(torso, shin, foot, move_dir)
	elif torso_grounded and not wb_active and _jump_cooldown <= 0.0:
		# Crisp instant stopping so steep pyramid steps never feel slippery.
		var stop_accel: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
		torso.apply_central_force(stop_accel * torso.mass)


func _apply_uphill_leg_drag_assist(
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3
) -> void:
	var to_torso: Vector3 = torso.global_position - shin.global_position
	var dist: float = to_torso.length()
	if dist > LEG_DRAG_START_DIST:
		var tug_strength: float = clampf((dist - LEG_DRAG_START_DIST) * 32.0, 0.0, LEG_DRAG_MAX_FORCE)
		var tug_dir: Vector3 = (to_torso + move_dir * 0.25 + Vector3.UP * 0.55).normalized()
		shin.apply_central_force(tug_dir * tug_strength)
		foot.apply_central_force(Vector3.UP * FOOT_SKIM_FORCE + move_dir * 8.0)


func _step_jump_and_double_jump(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	move_dir: Vector3,
	cam_basis: Basis,
	wb_active: bool
) -> void:
	if _jump_buffer_timer <= 0.0 or _jump_cooldown > 0.0:
		return

	if wb_active:
		if _wb_turbo_timer <= 0.0:
			player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
			_wb_turbo_timer = WB_TURBO_COOLDOWN
			_jump_buffer_timer = 0.0
			_jump_cooldown = 0.25
		return

	if _coyote_timer > 0.0:
		_perform_jump(torso, thigh, shin, move_dir, false)
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_jump_cooldown = JUMP_COOLDOWN
		_last_jump_was_double = false
		_jump_flash_timer = 0.35
	elif _double_jump_available:
		_perform_jump(torso, thigh, shin, move_dir, true)
		_double_jump_available = false
		_jump_buffer_timer = 0.0
		_jump_cooldown = JUMP_COOLDOWN
		_last_jump_was_double = true
		_jump_flash_timer = 0.45


func _perform_jump(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	move_dir: Vector3,
	is_double: bool
) -> void:
	for body: RigidBody3D in [torso, thigh, shin]:
		if body.linear_velocity.y < 0.0:
			body.linear_velocity.y = 0.0
		elif is_double:
			body.linear_velocity.y = body.linear_velocity.y * 0.25

	if is_double:
		torso.apply_central_impulse(Vector3.UP * DOUBLE_JUMP_TORSO_IMPULSE + move_dir * 5.5)
		thigh.apply_central_impulse(Vector3.UP * DOUBLE_JUMP_THIGH_IMPULSE + move_dir * 3.5)
		shin.apply_central_impulse(Vector3.UP * DOUBLE_JUMP_SHIN_IMPULSE + move_dir * 2.5)
	else:
		torso.apply_central_impulse(Vector3.UP * JUMP_TORSO_IMPULSE + move_dir * 4.5)
		thigh.apply_central_impulse(Vector3.UP * JUMP_THIGH_IMPULSE + move_dir * 3.0)
		shin.apply_central_impulse(Vector3.UP * JUMP_SHIN_IMPULSE + move_dir * 2.0)


func _build_hud_state(move_dir: Vector3, torso_grounded: bool, wb_active: bool) -> Dictionary:
	if wb_active:
		var turbo_ratio: float = clampf(1.0 - (_wb_turbo_timer / WB_TURBO_COOLDOWN), 0.0, 1.0)
		var wb_status: String = "WHEELBARROW TURBO!" if _wb_turbo_timer > 0.7 else "WHEELBARROW CRUISE"
		return {
			"bar_title": "TURBO",
			"bar_ratio": turbo_ratio,
			"status_text": wb_status,
			"is_bracing": false,
		}

	var status: String = "READY (WASD + SPACE)"
	if _jump_flash_timer > 0.0:
		status = "DOUBLE JUMP!" if _last_jump_was_double else "JUMP!"
	elif not torso_grounded:
		status = "AIRBORNE — DOUBLE JUMP READY" if _double_jump_available else "AIRBORNE"
	elif move_dir.length_squared() > 0.001:
		status = "RUNNING + DRAGGING LEG"

	return {
		"bar_title": "DOUBLE JUMP",
		"bar_ratio": 1.0 if _double_jump_available else 0.0,
		"status_text": status,
		"is_bracing": false,
	}
