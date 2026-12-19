extends RefCounted

const FOOT_SPEED: float = 7.2
const WHEELBARROW_SPEED: float = 13.5
const GROUND_ACCEL: float = 130.0
const AIR_ACCEL: float = 44.0
const STOP_ACCEL: float = 140.0

const COYOTE_TIME: float = 0.15
const JUMP_BUFFER_TIME: float = 0.12
const JUMP_COOLDOWN: float = 0.24
const JUMP_TORSO_IMPULSE: float = 26.0
const JUMP_THIGH_ASSIST_IMPULSE: float = 16.0
const WHEELBARROW_TURBO_COOLDOWN: float = 1.35

const YEET_CHARGE_DURATION: float = 0.9
const YEET_MIN_POWER: float = 0.28
const YEET_SHIN_MAX_IMPULSE: float = 68.0
const YEET_FOOT_MAX_IMPULSE: float = 54.0
const YEET_THIGH_MAX_IMPULSE: float = 42.0
const YEET_COOLDOWN: float = 0.25

const REEL_MAX_FORCE: float = 265.0
const REEL_MIN_SPEED: float = 6.5
const REEL_MAX_SPEED: float = 14.5
const LEG_ANCHOR_DOWN_FORCE: float = 42.0

const NORMAL_MOVE_FRICTION: float = 0.35
const NORMAL_MOVE_DAMP: float = 0.45
const IDLE_STOP_FRICTION: float = 2.4
const IDLE_STOP_DAMP: float = 5.5
const BRACE_FRICTION: float = 3.2
const BRACE_DAMP: float = 7.0
const AIR_FRICTION: float = 0.25
const AIR_DAMP: float = 0.2

var _is_charging: bool = false
var _charge_time: float = 0.0
var _pending_yeet: bool = false
var _yeet_cooldown: float = 0.0
var _yeet_flash_timer: float = 0.0

var _rmb_held: bool = false
var _reel_active: bool = false
var _alt_held: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _wb_turbo_timer: float = 0.0


static func get_display_name() -> String:
	return "F2: Crisp TPS + Yeet & Grapple Leg"


static func get_controls_help() -> String:
	return (
		"Mouse: Free-look TPS camera (Hold [Alt] for cursor)\n"
		+ "[WASD]: Crisp run & air control  |  [SPACE]: Jump / Turbo\n"
		+ "[LMB] Hold -> Release: Charge & YEET giant leg onto ledges\n"
		+ "[RMB] Hold: Grapple / reel body up to your thrown leg\n"
		+ "[SHIFT]: Brace on steep slopes  |  [F]: Wheelbarrow  |  [R]: Reset"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	if player:
		player.hide_tether()
		var cam_rig: Node3D = player.camera_rig
		if cam_rig and cam_rig.has_method("set_free_look_mode"):
			cam_rig.set_free_look_mode(true)


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player:
		player.hide_tether()
		var cam_rig: Node3D = player.camera_rig
		if cam_rig and cam_rig.has_method("set_free_look_mode"):
			cam_rig.set_free_look_mode(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _reset_state() -> void:
	_is_charging = false
	_charge_time = 0.0
	_pending_yeet = false
	_yeet_cooldown = 0.0
	_yeet_flash_timer = 0.0
	_rmb_held = false
	_reel_active = false
	_alt_held = false
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_jump_cooldown = 0.0
	_wb_turbo_timer = 0.0


func handle_input(player: Node3D, event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.keycode == KEY_ALT:
			var pressed: bool = key_ev.pressed
			if pressed != _alt_held:
				_set_alt_cursor_mode(player, pressed)
			return

	if event.is_action_pressed("heave_leg", false):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event.is_action_pressed("reset_player", false):
		_is_charging = false
		_charge_time = 0.0
		_pending_yeet = false
		_rmb_held = false
		_reel_active = false
		if player:
			player.hide_tether()

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and not _alt_held:
				if _yeet_cooldown <= 0.0:
					_is_charging = true
					_charge_time = 0.0
					_pending_yeet = false
			elif not mb.pressed and _is_charging:
				_pending_yeet = true
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed and not _alt_held:
				_rmb_held = true
			elif not mb.pressed:
				_rmb_held = false


func _set_alt_cursor_mode(player: Node3D, show_cursor: bool) -> void:
	_alt_held = show_cursor
	if show_cursor:
		_rmb_held = false
	if player:
		var cam_rig: Node3D = player.camera_rig
		if cam_rig and cam_rig.has_method("set_free_look_mode"):
			cam_rig.set_free_look_mode(not show_cursor)
	if show_cursor:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func step_physics(player: Node3D, delta: float) -> Dictionary:
	var alt_now: bool = Input.is_key_pressed(KEY_ALT)
	if alt_now != _alt_held:
		_set_alt_cursor_mode(player, alt_now)

	if _yeet_cooldown > 0.0:
		_yeet_cooldown = maxf(0.0, _yeet_cooldown - delta)
	if _yeet_flash_timer > 0.0:
		_yeet_flash_timer = maxf(0.0, _yeet_flash_timer - delta)
	if _jump_cooldown > 0.0:
		_jump_cooldown = maxf(0.0, _jump_cooldown - delta)
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	if _wb_turbo_timer > 0.0:
		_wb_turbo_timer = maxf(0.0, _wb_turbo_timer - delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig
	var cam: Camera3D = player.camera

	var cam_basis: Basis = Basis.IDENTITY
	if cam_rig and cam_rig.has_method("get_flat_basis"):
		cam_basis = cam_rig.get_flat_basis()

	var is_bracing: bool = Input.is_action_pressed("brace")
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if torso_grounded and _jump_cooldown <= 0.0:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	move_dir.y = 0.0
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	# Reconcile mouse hold states in case UI absorbed a release event.
	if _is_charging and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_pending_yeet = true
	var rmb_active: bool = _rmb_held and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not _alt_held
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rmb_held = false

	# 1. Reel / Grapple body up to giant leg (RMB Hold)
	var reel_tension: float = 0.0
	var reel_status: String = ""
	_reel_active = false
	if rmb_active and not wb_active:
		var reel_result: Dictionary = _step_grapple_reel(
			player,
			torso,
			shin,
			foot,
			cam_basis,
			leg_grounded
		)
		_reel_active = bool(reel_result["active"])
		reel_tension = float(reel_result["tension"])
		reel_status = String(reel_result["status"])

	# 2. Crisp TPS body movement & slope bracing
	_step_body_movement(
		player,
		torso,
		shin,
		cam_basis,
		move_dir,
		delta,
		is_bracing,
		torso_grounded,
		wb_active
	)

	if wb_active:
		player.drive_wheelbarrow(move_dir, is_bracing)

	# 3. Snappy SPACE jump (0.15s coyote time) or Wheelbarrow Turbo Surge
	if _jump_buffer_timer > 0.0 and _jump_cooldown <= 0.0:
		if wb_active:
			if _wb_turbo_timer <= 0.0:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_wb_turbo_timer = WHEELBARROW_TURBO_COOLDOWN
				_jump_buffer_timer = 0.0
				_jump_cooldown = 0.3
		elif _coyote_timer > 0.0:
			_perform_jump(torso, thigh, move_dir)
			_jump_buffer_timer = 0.0
			_coyote_timer = 0.0
			_jump_cooldown = JUMP_COOLDOWN

	# 4. Charge & Yeet giant third leg (LMB Hold -> Release)
	var charge_ratio: float = clampf(_charge_time / YEET_CHARGE_DURATION, 0.0, 1.0)
	if _is_charging:
		_charge_time = minf(YEET_CHARGE_DURATION, _charge_time + delta)
		charge_ratio = clampf(_charge_time / YEET_CHARGE_DURATION, 0.0, 1.0)

		var aim_dir: Vector3 = _compute_yeet_direction(cam)
		if _pending_yeet:
			_execute_yeet(torso, thigh, shin, foot, aim_dir, charge_ratio, is_bracing)
			_is_charging = false
			_pending_yeet = false
			_charge_time = 0.0
			_yeet_cooldown = YEET_COOLDOWN
			_yeet_flash_timer = 0.32
			player.hide_tether()
		else:
			var tether_start: Vector3 = shin.global_position
			var tether_len: float = lerpf(1.4, 4.8, charge_ratio)
			var tether_end: Vector3 = tether_start + aim_dir * tether_len
			player.update_tether(tether_start, tether_end, charge_ratio)
	elif _reel_active:
		var target_pos: Vector3 = shin.global_position + Vector3.UP * 0.8
		player.update_tether(torso.global_position, target_pos, clampf(reel_tension, 0.25, 1.0))
	else:
		player.hide_tether()

	return _build_hud_state(
		charge_ratio,
		reel_tension,
		reel_status,
		is_bracing,
		torso_grounded,
		wb_active,
		rmb_active
	)


func _step_body_movement(
	player: Node3D,
	torso: RigidBody3D,
	shin: RigidBody3D,
	cam_basis: Basis,
	move_dir: Vector3,
	delta: float,
	is_bracing: bool,
	torso_grounded: bool,
	wb_active: bool
) -> void:
	var has_move: bool = move_dir.length_squared() > 0.001

	if _reel_active:
		player.set_torso_grip(0.15, 0.35)
	elif is_bracing:
		player.set_torso_grip(BRACE_FRICTION, BRACE_DAMP)
	elif torso_grounded or wb_active:
		if has_move:
			player.set_torso_grip(NORMAL_MOVE_FRICTION, NORMAL_MOVE_DAMP)
		else:
			player.set_torso_grip(IDLE_STOP_FRICTION, IDLE_STOP_DAMP)
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	player.keep_torso_upright(22.0)

	if has_move and not is_bracing:
		player.steer_torso_yaw(move_dir, 9.5)
	elif _is_charging or _reel_active:
		var look_flat: Vector3 = -cam_basis.z
		look_flat.y = 0.0
		if look_flat.length_squared() > 0.001:
			player.steer_torso_yaw(look_flat.normalized(), 8.0)

	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)

	if is_bracing:
		if torso_grounded:
			var brace_brake: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
			torso.apply_central_force(brace_brake * torso.mass)
		return

	if _reel_active:
		if has_move:
			var reel_steer_force: Vector3 = move_dir * (AIR_ACCEL * 0.75 * torso.mass)
			torso.apply_central_force(reel_steer_force)
		return

	var target_speed: float = WHEELBARROW_SPEED if wb_active else FOOT_SPEED
	var max_accel: float = GROUND_ACCEL if (torso_grounded or wb_active) else AIR_ACCEL

	if has_move:
		var desired_vel: Vector3 = move_dir * target_speed
		var vel_error: Vector3 = desired_vel - horiz_vel
		var accel_vec: Vector3 = (vel_error * inv_dt).limit_length(max_accel)
		torso.apply_central_force(accel_vec * torso.mass)

		# Keep the heavy cast dragging along smoothly behind crisp running.
		if torso_grounded and not wb_active and not _is_charging:
			var to_torso: Vector3 = torso.global_position - shin.global_position
			if to_torso.length() > 1.8:
				var tug_dir: Vector3 = (to_torso + Vector3.UP * 0.35).normalized()
				shin.apply_central_force(tug_dir * 26.0)
	elif torso_grounded and not wb_active and _jump_cooldown <= 0.0:
		var stop_accel: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
		torso.apply_central_force(stop_accel * torso.mass)


func _perform_jump(torso: RigidBody3D, thigh: RigidBody3D, move_dir: Vector3) -> void:
	if torso.linear_velocity.y < 0.0:
		torso.linear_velocity.y = 0.0
	if thigh.linear_velocity.y < 0.0:
		thigh.linear_velocity.y = 0.0

	var torso_impulse: Vector3 = Vector3.UP * JUMP_TORSO_IMPULSE + move_dir * 3.5
	torso.apply_central_impulse(torso_impulse)
	thigh.apply_central_impulse(Vector3.UP * JUMP_THIGH_ASSIST_IMPULSE + move_dir * 2.5)


func _compute_yeet_direction(cam: Camera3D) -> Vector3:
	if cam == null:
		return Vector3(0.0, 0.55, -1.0).normalized()
	var aim: Vector3 = -cam.global_basis.z + Vector3.UP * 0.65
	# Ensure downward camera pitch still clears steep 20-deg pyramid ramps cleanly.
	aim.y = maxf(aim.y, 0.48)
	if aim.length_squared() < 0.001:
		return Vector3(0.0, 0.55, -1.0).normalized()
	return aim.normalized()


func _execute_yeet(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	aim_dir: Vector3,
	charge_ratio: float,
	is_bracing: bool
) -> void:
	var power: float = lerpf(YEET_MIN_POWER, 1.0, charge_ratio)

	for leg_body: RigidBody3D in [thigh, shin, foot]:
		if leg_body.linear_velocity.y < 0.0:
			leg_body.linear_velocity.y = 0.0

	thigh.apply_central_impulse(aim_dir * (YEET_THIGH_MAX_IMPULSE * power))
	shin.apply_central_impulse(aim_dir * (YEET_SHIN_MAX_IMPULSE * power))
	foot.apply_central_impulse(aim_dir * (YEET_FOOT_MAX_IMPULSE * power))

	if not is_bracing:
		torso.apply_central_impulse(aim_dir * (4.5 * power))


func _step_grapple_reel(
	player: Node3D,
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_basis: Basis,
	leg_grounded: bool
) -> Dictionary:
	var target_pos: Vector3 = shin.global_position + Vector3.UP * 0.8
	var to_target: Vector3 = target_pos - torso.global_position
	var dist: float = to_target.length()

	var cam_forward_flat: Vector3 = -cam_basis.z
	cam_forward_flat.y = 0.0
	if cam_forward_flat.length_squared() > 0.001:
		cam_forward_flat = cam_forward_flat.normalized()

	var horiz_to_leg: Vector3 = Vector3(to_target.x, 0.0, to_target.z)
	var is_higher: bool = shin.global_position.y > torso.global_position.y + 0.15
	var is_ahead: bool = horiz_to_leg.dot(cam_forward_flat) > 0.2

	if not (is_higher or is_ahead):
		return {
			"active": false,
			"tension": 0.0,
			"status": "LEG BEHIND - YEET [LMB] AHEAD FIRST!"
		}

	if dist < 0.55:
		return {
			"active": true,
			"tension": 0.25,
			"status": "REELING TO GIANT LEG!"
		}

	var dir: Vector3 = to_target / dist
	var proximity_scale: float = clampf((dist - 0.55) / 0.8, 0.25, 1.0)
	var reel_speed: float = clampf(dist * 5.2, REEL_MIN_SPEED, REEL_MAX_SPEED) * proximity_scale
	var desired_vel: Vector3 = dir * reel_speed
	var vel_error: Vector3 = desired_vel - torso.linear_velocity
	var gravity_assist: Vector3 = Vector3.UP * (torso.mass * 15.0)
	var reel_force: Vector3 = (vel_error * torso.mass * 14.0 + gravity_assist).limit_length(REEL_MAX_FORCE)

	torso.apply_central_force(reel_force)

	# Help keep the thrown leg seated on its ledge while grappling up to it.
	if leg_grounded:
		shin.apply_central_force(Vector3.DOWN * LEG_ANCHOR_DOWN_FORCE - shin.linear_velocity * 8.0)
		foot.apply_central_force(Vector3.DOWN * (LEG_ANCHOR_DOWN_FORCE * 0.7) - foot.linear_velocity * 6.0)
	elif player.get_leg_ground_contact() != Vector3.ZERO:
		shin.apply_central_force(Vector3.DOWN * (LEG_ANCHOR_DOWN_FORCE * 0.5))

	var tension: float = clampf(reel_force.length() / REEL_MAX_FORCE, 0.25, 1.0)
	return {
		"active": true,
		"tension": tension,
		"status": "REELING BODY TO LEG!"
	}


func _build_hud_state(
	charge_ratio: float,
	reel_tension: float,
	reel_status: String,
	is_bracing: bool,
	torso_grounded: bool,
	wb_active: bool,
	rmb_active: bool
) -> Dictionary:
	if _is_charging:
		return {
			"bar_title": "YEET CHARGE",
			"bar_ratio": charge_ratio,
			"status_text": "CHARGING YEET %d%% - RELEASE [LMB]!" % int(round(charge_ratio * 100.0)),
			"is_bracing": is_bracing,
		}

	if _reel_active:
		return {
			"bar_title": "LEG GRAPPLE",
			"bar_ratio": reel_tension,
			"status_text": reel_status,
			"is_bracing": is_bracing,
		}

	if rmb_active and not reel_status.is_empty():
		return {
			"bar_title": "LEG GRAPPLE",
			"bar_ratio": 0.0,
			"status_text": reel_status,
			"is_bracing": is_bracing,
		}

	if wb_active:
		var turbo_ratio: float = 1.0 - (_wb_turbo_timer / WHEELBARROW_TURBO_COOLDOWN)
		return {
			"bar_title": "TURBO SURGE",
			"bar_ratio": clampf(turbo_ratio, 0.0, 1.0),
			"status_text": "WHEELBARROW TPS! [SPACE] TURBO SURGE",
			"is_bracing": is_bracing,
		}

	var ready_ratio: float = 1.0 - (_yeet_cooldown / YEET_COOLDOWN)
	var status: String = "HOLD [LMB] YEET LEG  |  HOLD [RMB] GRAPPLE"
	if _yeet_flash_timer > 0.0:
		status = "HEROIC LEG YEET! HOLD [RMB] TO GRAPPLE UP!"
	elif is_bracing:
		status = "BRACED ON SLOPE - HOLD [LMB] TO YEET!"
	elif not torso_grounded and _coyote_timer <= 0.0:
		status = "AIRBORNE - [WASD] STEER  |  [RMB] GRAPPLE"

	return {
		"bar_title": "YEET READY",
		"bar_ratio": clampf(ready_ratio, 0.0, 1.0),
		"status_text": status,
		"is_bracing": is_bracing,
	}
