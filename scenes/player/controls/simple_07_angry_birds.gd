extends RefCounted

enum State {
	IDLE_AIMING,
	FLINGING,
	AUTO_REELING,
}

const MAX_DRAG_PX: float = 220.0
const MIN_DRAG_PX: float = 14.0

const FLING_GRACE_PERIOD: float = 0.35
const FLING_MAX_DURATION: float = 1.85
const REEL_DURATION: float = 0.90

const NUDGE_FORCE: float = 46.0
const NUDGE_MAX_SPEED: float = 5.0
const AIR_NUDGE_FACTOR: float = 0.42
const WHEELBARROW_FORCE: float = 120.0
const WHEELBARROW_MAX_SPEED: float = 12.8
const WHEELBARROW_TURBO_COOLDOWN: float = 1.0

const UPRIGHT_TORQUE: float = 20.0
const AIM_ANCHOR_FRICTION: float = 4.5
const AIM_ANCHOR_DAMP: float = 10.0
const IDLE_FRICTION: float = 2.1
const IDLE_DAMP: float = 4.2
const MOVE_FRICTION: float = 0.45
const MOVE_DAMP: float = 0.6
const AIR_FRICTION: float = 0.18
const AIR_DAMP: float = 0.3

const REEL_MAX_FORCE: float = 240.0
const REEL_MIN_SPEED: float = 6.5
const REEL_MAX_SPEED: float = 14.5
const LEG_ANCHOR_DOWN_FORCE: float = 52.0

var _state: State = State.IDLE_AIMING
var _is_aiming: bool = false
var _pull_start_pos: Vector2 = Vector2.ZERO
var _pull_current_pos: Vector2 = Vector2.ZERO
var _charge: float = 0.0

var _pending_fling: bool = false
var _pending_drag_delta: Vector2 = Vector2.ZERO
var _last_fling_dir: Vector3 = Vector3.FORWARD

var _fling_timer: float = 0.0
var _reel_timer: float = 0.0
var _wb_turbo_timer: float = 0.0
var _pending_wb_turbo: bool = false


static func get_display_name() -> String:
	return "F7: Angry Birds Flingshot (1-Button)"


static func get_controls_help() -> String:
	return (
		"LMB Pull Back & Release: Fling Leg → Auto-Pulls You Up!\n"
		+ "RMB Drag: Rotate Camera  |  WASD: Nudge\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		if player.camera_rig != null:
			var cam_rig: Node3D = player.camera_rig
			if cam_rig.has_method("set_orbit_enabled"):
				cam_rig.set_orbit_enabled(true)
			if cam_rig.has_method("set_free_look_mode"):
				cam_rig.set_free_look_mode(false)
		if player.has_method("hide_tether"):
			player.hide_tether()


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player != null:
		if player.has_method("hide_tether"):
			player.hide_tether()
		if player.has_method("set_torso_grip"):
			player.set_torso_grip(MOVE_FRICTION, MOVE_DAMP)


func _reset_state() -> void:
	_state = State.IDLE_AIMING
	_is_aiming = false
	_pull_start_pos = Vector2.ZERO
	_pull_current_pos = Vector2.ZERO
	_charge = 0.0
	_pending_fling = false
	_pending_drag_delta = Vector2.ZERO
	_last_fling_dir = Vector3.FORWARD
	_fling_timer = 0.0
	_reel_timer = 0.0
	_wb_turbo_timer = 0.0
	_pending_wb_turbo = false


func handle_input(player: Node3D, event: InputEvent) -> void:
	if player == null:
		return

	if event.is_action_pressed("reset_player", false):
		_reset_state()
		if player.has_method("hide_tether"):
			player.hide_tether()
		return

	if event.is_action_pressed("heave_leg", false):
		if player.is_wheelbarrow_active() and _wb_turbo_timer <= 0.0:
			_pending_wb_turbo = true

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var can_start_aim: bool = (
					_state == State.IDLE_AIMING
					or (_state == State.FLINGING and _fling_timer >= FLING_GRACE_PERIOD)
					or (_state == State.AUTO_REELING and _reel_timer >= 0.40)
				)
				if can_start_aim:
					_state = State.IDLE_AIMING
					_is_aiming = true
					_pull_start_pos = mb.position
					_pull_current_pos = mb.position
					_charge = 0.0
					_pending_fling = false
			elif _is_aiming:
				_pull_current_pos = mb.position
				_finish_aim_pull(player)

	elif event is InputEventMouseMotion and _is_aiming:
		var motion: InputEventMouseMotion = event
		_pull_current_pos = motion.position


func _finish_aim_pull(player: Node3D) -> void:
	var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
	_is_aiming = false
	if drag_delta.length() >= MIN_DRAG_PX:
		_pending_fling = true
		_pending_drag_delta = drag_delta
	else:
		_charge = 0.0
		if player.has_method("hide_tether"):
			player.hide_tether()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _wb_turbo_timer > 0.0:
		_wb_turbo_timer = maxf(0.0, _wb_turbo_timer - delta)

	var torso: RigidBody3D = player.torso
	var giant_thigh: RigidBody3D = player.giant_thigh
	var broken_shin: RigidBody3D = player.broken_shin
	var giant_foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig

	var cam_basis: Basis = Basis.IDENTITY
	if cam_rig != null and cam_rig.has_method("get_flat_basis"):
		cam_basis = cam_rig.get_flat_basis()

	var wb_active: bool = player.is_wheelbarrow_active()
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var is_bracing: bool = Input.is_action_pressed("brace")

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	raw_move.y = 0.0
	var move_dir: Vector3 = raw_move.normalized() if raw_move.length_squared() > 0.0001 else Vector3.ZERO

	if wb_active:
		if _state != State.IDLE_AIMING:
			_state = State.IDLE_AIMING
			_fling_timer = 0.0
			_reel_timer = 0.0
		if _pending_wb_turbo:
			_pending_wb_turbo = false
			if _wb_turbo_timer <= 0.0:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_wb_turbo_timer = WHEELBARROW_TURBO_COOLDOWN
	else:
		_pending_wb_turbo = false

	# Reconcile LMB release if UI swallowed the mouse-up event.
	if _is_aiming and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_finish_aim_pull(player)

	# State machine step
	if _state == State.IDLE_AIMING:
		_step_idle_aiming(
			player,
			torso,
			giant_thigh,
			broken_shin,
			giant_foot,
			cam_basis,
			wb_active,
			torso_grounded,
			leg_grounded,
			is_bracing
		)
	elif _state == State.FLINGING:
		_step_flinging(player, torso, broken_shin, giant_foot, leg_grounded, delta)
	elif _state == State.AUTO_REELING:
		_step_auto_reeling(player, torso, broken_shin, giant_foot, leg_grounded, delta)

	# Gentle WASD repositioning works anytime (except while anchored mid-pull on ground).
	_step_nudge_and_upright(
		player,
		torso,
		move_dir,
		wb_active,
		torso_grounded,
		leg_grounded,
		is_bracing
	)

	if wb_active:
		player.drive_wheelbarrow(move_dir, is_bracing)

	return _build_hud_state(wb_active, is_bracing)


func _step_idle_aiming(
	player: Node3D,
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	cam_basis: Basis,
	wb_active: bool,
	torso_grounded: bool,
	leg_grounded: bool,
	is_bracing: bool
) -> void:
	if _is_aiming:
		var vp: Viewport = player.get_viewport()
		if vp != null:
			_pull_current_pos = vp.get_mouse_position()
		var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
		_charge = clampf(drag_delta.length() / MAX_DRAG_PX, 0.0, 1.0)

		var aim_dir: Vector3 = _compute_fling_dir(drag_delta, cam_basis, _charge)
		var horiz_aim: Vector3 = Vector3(aim_dir.x, 0.0, aim_dir.z)
		if horiz_aim.length_squared() > 0.001:
			player.steer_torso_yaw(horiz_aim.normalized(), 8.5)

		# Anchor torso cleanly while pulling back so you don't slip down ramps.
		if torso_grounded or leg_grounded:
			var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
			torso.apply_central_force((-horiz_vel * 24.0).limit_length(48.0) + Vector3.DOWN * 26.0)

		var tether_start: Vector3 = broken_shin.global_position
		var tether_len: float = lerpf(1.3, 4.9, _charge)
		player.update_tether(tether_start, tether_start + aim_dir * tether_len, _charge)
	elif not _pending_fling:
		_charge = 0.0
		player.hide_tether()

	if _pending_fling:
		_pending_fling = false
		var fire_charge: float = clampf(_pending_drag_delta.length() / MAX_DRAG_PX, 0.0, 1.0)
		var fire_dir: Vector3 = _compute_fling_dir(_pending_drag_delta, cam_basis, fire_charge)
		_charge = 0.0
		player.hide_tether()

		if wb_active:
			var wb_power: float = lerpf(0.45, 1.0, fire_charge)
			torso.apply_central_impulse(fire_dir * (24.0 * wb_power))
			if fire_charge > 0.55 and _wb_turbo_timer <= 0.0:
				player.trigger_wheelbarrow_turbo(fire_dir, cam_basis)
				_wb_turbo_timer = WHEELBARROW_TURBO_COOLDOWN
			return

		_launch_leg(torso, giant_thigh, broken_shin, giant_foot, fire_dir, fire_charge, is_bracing)
		var horiz_fire: Vector3 = Vector3(fire_dir.x, 0.0, fire_dir.z)
		_last_fling_dir = horiz_fire.normalized() if horiz_fire.length_squared() > 0.001 else (-cam_basis.z)
		_fling_timer = 0.0
		_state = State.FLINGING


func _step_flinging(
	player: Node3D,
	torso: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	leg_grounded: bool,
	delta: float
) -> void:
	_fling_timer += delta
	player.hide_tether()

	if _fling_timer >= FLING_GRACE_PERIOD and leg_grounded:
		var shin_delta: Vector3 = broken_shin.global_position - torso.global_position
		var foot_delta: Vector3 = giant_foot.global_position - torso.global_position
		var is_above: bool = (shin_delta.y > 0.05) or (foot_delta.y > 0.05)
		var shin_horiz: Vector3 = Vector3(shin_delta.x, 0.0, shin_delta.z)
		var foot_horiz: Vector3 = Vector3(foot_delta.x, 0.0, foot_delta.z)
		var is_ahead: bool = (
			shin_horiz.dot(_last_fling_dir) > 0.25
			or foot_horiz.dot(_last_fling_dir) > 0.25
		)
		if is_above or is_ahead:
			if torso.linear_velocity.y < 0.0:
				torso.linear_velocity.y *= 0.25
			_reel_timer = 0.0
			_state = State.AUTO_REELING
			return

	if _fling_timer >= FLING_MAX_DURATION:
		_fling_timer = 0.0
		_state = State.IDLE_AIMING


func _step_auto_reeling(
	player: Node3D,
	torso: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	leg_grounded: bool,
	delta: float
) -> void:
	_reel_timer += delta

	var target_pos: Vector3 = broken_shin.global_position + Vector3.UP * 0.9
	var to_target: Vector3 = target_pos - torso.global_position
	var dist: float = to_target.length()

	# Tension near 0.08 renders the bright glowing golden tether material.
	var gold_pulse: float = 0.06 + 0.06 * (0.5 + 0.5 * sin(_reel_timer * 18.0))
	player.update_tether(torso.global_position, target_pos, gold_pulse)

	if dist > 0.08:
		var dir: Vector3 = to_target / dist
		var proximity_scale: float = clampf((dist - 0.15) / 0.75, 0.22, 1.0)
		var reel_speed: float = clampf(dist * 7.2, REEL_MIN_SPEED, REEL_MAX_SPEED) * proximity_scale
		var desired_vel: Vector3 = dir * reel_speed
		var vel_error: Vector3 = desired_vel - torso.linear_velocity
		var gravity_assist: Vector3 = Vector3.UP * (torso.mass * 18.0)
		var reel_force: Vector3 = (vel_error * torso.mass * 14.0 + gravity_assist).limit_length(REEL_MAX_FORCE)
		torso.apply_central_force(reel_force)

		var steer_flat: Vector3 = Vector3(to_target.x, 0.0, to_target.z)
		if steer_flat.length_squared() > 0.01:
			player.steer_torso_yaw(steer_flat.normalized(), 9.0)

	# Keep the giant leg planted firmly on its pyramid ledge while reeling up.
	if leg_grounded:
		broken_shin.apply_central_force(Vector3.DOWN * LEG_ANCHOR_DOWN_FORCE - broken_shin.linear_velocity * 10.0)
		giant_foot.apply_central_force(Vector3.DOWN * (LEG_ANCHOR_DOWN_FORCE * 0.7) - giant_foot.linear_velocity * 8.0)

	if _reel_timer >= REEL_DURATION:
		_reel_timer = 0.0
		_state = State.IDLE_AIMING
		player.hide_tether()


func _step_nudge_and_upright(
	player: Node3D,
	torso: RigidBody3D,
	move_dir: Vector3,
	wb_active: bool,
	torso_grounded: bool,
	leg_grounded: bool,
	is_bracing: bool
) -> void:
	var has_move: bool = move_dir.length_squared() > 0.001
	var aiming_anchored: bool = (_state == State.IDLE_AIMING and _is_aiming and (torso_grounded or leg_grounded))

	if _state == State.AUTO_REELING:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)
	elif aiming_anchored or is_bracing:
		player.set_torso_grip(AIM_ANCHOR_FRICTION, AIM_ANCHOR_DAMP)
	elif torso_grounded or wb_active:
		if has_move:
			player.set_torso_grip(MOVE_FRICTION, MOVE_DAMP)
		else:
			player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	player.keep_torso_upright(UPRIGHT_TORQUE)

	if is_bracing:
		if torso_grounded:
			var brace_horiz: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
			torso.apply_central_force((-brace_horiz * 24.0).limit_length(48.0) + Vector3.DOWN * 26.0)
		return

	if aiming_anchored:
		return

	if has_move:
		var control: float = 1.0 if (torso_grounded or wb_active) else AIR_NUDGE_FACTOR
		var max_spd: float = WHEELBARROW_MAX_SPEED if wb_active else NUDGE_MAX_SPEED
		var push_force: float = WHEELBARROW_FORCE if wb_active else NUDGE_FORCE
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < max_spd:
			torso.apply_central_force(move_dir * push_force * control)
		if torso_grounded:
			torso.apply_central_force(Vector3.UP * (11.0 if wb_active else 6.0))
		player.steer_torso_yaw(move_dir, 7.5)
	elif _state == State.IDLE_AIMING and torso_grounded and not wb_active:
		var idle_horiz: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		torso.apply_central_force((-idle_horiz * 12.0).limit_length(24.0))


func _compute_fling_dir(drag_delta: Vector2, cam_basis: Basis, charge: float) -> Vector3:
	var cam_fwd: Vector3 = -cam_basis.z
	var cam_right: Vector3 = cam_basis.x
	if drag_delta.length() < 6.0:
		return (cam_fwd + Vector3.UP * 0.78).normalized()

	# Pull back/down (+Y) aims forward (-cam_basis.z); pull left (-X) aims right (+cam_basis.x).
	var horiz_aim: Vector3 = cam_fwd * drag_delta.y + cam_right * (-drag_delta.x)
	var horiz_dir: Vector3 = horiz_aim.normalized() if horiz_aim.length_squared() > 0.0001 else cam_fwd
	var up_lift: float = lerpf(0.72, 1.06, charge)
	return (horiz_dir + Vector3.UP * up_lift).normalized()


func _launch_leg(
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	fire_dir: Vector3,
	charge: float,
	is_bracing: bool
) -> void:
	var power: float = lerpf(0.42, 1.0, charge)

	for leg_part: RigidBody3D in [giant_thigh, broken_shin, giant_foot]:
		if leg_part.linear_velocity.y < 0.0:
			leg_part.linear_velocity.y = 0.0

	if torso.linear_velocity.y < 0.0:
		torso.linear_velocity.y = 0.0

	giant_thigh.apply_central_impulse(fire_dir * (44.0 * power))
	broken_shin.apply_central_impulse(fire_dir * (78.0 * power) + Vector3.UP * (8.0 * power))
	giant_foot.apply_central_impulse(fire_dir * (64.0 * power) + Vector3.UP * (12.0 * power))

	var brace_scale: float = 0.55 if is_bracing else 1.0
	var torso_hop_dir: Vector3 = (fire_dir * 0.65 + Vector3.UP * 0.55).normalized()
	torso.apply_central_impulse(torso_hop_dir * (14.0 * power * brace_scale))


func _build_hud_state(wb_active: bool, is_bracing: bool) -> Dictionary:
	if _state == State.AUTO_REELING:
		return {
			"bar_title": "AUTO-REELING",
			"bar_ratio": clampf(1.0 - (_reel_timer / REEL_DURATION), 0.0, 1.0),
			"status_text": "GOLDEN TETHER! REELING BODY TO LEG!",
			"is_bracing": false,
		}

	if _state == State.FLINGING:
		return {
			"bar_title": "LEG SOARING",
			"bar_ratio": clampf(_fling_timer / FLING_GRACE_PERIOD, 0.0, 1.0),
			"status_text": "FLINGING LEG! AUTO-REELS ON LANDING...",
			"is_bracing": false,
		}

	if _is_aiming:
		return {
			"bar_title": "FLINGSHOT CHARGE",
			"bar_ratio": _charge,
			"status_text": "AIMING (%d%%) - RELEASE LMB TO FLING!" % int(round(_charge * 100.0)),
			"is_bracing": true,
		}

	if wb_active:
		var turbo_ratio: float = clampf(1.0 - (_wb_turbo_timer / WHEELBARROW_TURBO_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "WHEELBARROW TURBO",
			"bar_ratio": turbo_ratio,
			"status_text": "WHEELBARROW! WASD MOVE | SPACE TURBO | F EXIT",
			"is_bracing": is_bracing,
		}

	return {
		"bar_title": "FLINGSHOT READY",
		"bar_ratio": 1.0,
		"status_text": "PULL BACK [LMB] & RELEASE TO FLING LEG!",
		"is_bracing": is_bracing,
	}
