extends RefCounted

## F2: Golf It! (Aim & Putt Launch)
## Ultra-simple 1-input scheme: pull back LMB anywhere on screen to aim a glowing
## 3D power arrow uphill, then release to putt both torso and giant third leg
## together in one synchronized arc.

const MAX_PULL_PX: float = 220.0
const MIN_PULL_PX: float = 10.0
const PUTT_COOLDOWN: float = 0.5
const COYOTE_TIME: float = 0.25

const AIM_GRIP_FRICTION: float = 3.5
const AIM_GRIP_DAMP: float = 8.0
const GROUND_GRIP_FRICTION: float = 1.45
const GROUND_GRIP_DAMP: float = 2.2
const AIR_GRIP_FRICTION: float = 0.55
const AIR_GRIP_DAMP: float = 0.25

const TORSO_IMPULSE: float = 36.0
const THIGH_IMPULSE: float = 68.0
const SHIN_IMPULSE: float = 88.0
const FOOT_IMPULSE: float = 56.0
const FOOT_EXTRA_LIFT: float = 4.0

const UPRIGHT_TORQUE: float = 18.0
const WB_DRIVE_FORCE: float = 120.0
const WB_MAX_SPEED: float = 12.0
const WB_TURBO_COOLDOWN: float = 1.0

var _is_aiming: bool = false
var _pull_start_pos: Vector2 = Vector2.ZERO
var _pull_current_pos: Vector2 = Vector2.ZERO
var _power: float = 0.0
var _putt_cd: float = 0.0
var _coyote_timer: float = 0.0
var _air_fizzle_timer: float = 0.0

var _pending_putt: bool = false
var _pending_drag_delta: Vector2 = Vector2.ZERO
var _pending_wb_turbo: bool = false
var _wb_turbo_cd: float = 0.0


static func get_display_name() -> String:
	return "F2: Golf It! (Pull & Putt)"


static func get_controls_help() -> String:
	return (
		"LMB Drag Back & Release: Aim & Launch Uphill\n"
		+ "RMB Drag: Rotate Camera  |  Scroll: Zoom\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		var cam_rig: Node3D = player.camera_rig
		if cam_rig != null:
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
			player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_is_aiming = false
	_pull_start_pos = Vector2.ZERO
	_pull_current_pos = Vector2.ZERO
	_power = 0.0
	_putt_cd = 0.0
	_coyote_timer = 0.0
	_air_fizzle_timer = 0.0
	_pending_putt = false
	_pending_drag_delta = Vector2.ZERO
	_pending_wb_turbo = false
	_wb_turbo_cd = 0.0


func handle_input(player: Node3D, event: InputEvent) -> void:
	if player == null:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_aiming = true
				_pull_start_pos = mb.position
				_pull_current_pos = mb.position
				_power = 0.0
			elif _is_aiming:
				_finish_aim_pull(player, mb.position)

	elif event is InputEventMouseMotion and _is_aiming:
		var motion: InputEventMouseMotion = event
		_pull_current_pos = motion.position

	elif event.is_action_pressed("heave_leg", false):
		if player.is_wheelbarrow_active() and _wb_turbo_cd <= 0.0:
			_pending_wb_turbo = true


func _finish_aim_pull(player: Node3D, release_pos: Vector2) -> void:
	_pull_current_pos = release_pos
	var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
	_is_aiming = false
	if drag_delta.length() >= MIN_PULL_PX and _putt_cd <= 0.0:
		_pending_putt = true
		_pending_drag_delta = drag_delta
	else:
		_power = 0.0
		if player.has_method("hide_tether"):
			player.hide_tether()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _putt_cd > 0.0:
		_putt_cd = maxf(0.0, _putt_cd - delta)
	if _wb_turbo_cd > 0.0:
		_wb_turbo_cd = maxf(0.0, _wb_turbo_cd - delta)
	if _air_fizzle_timer > 0.0:
		_air_fizzle_timer = maxf(0.0, _air_fizzle_timer - delta)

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
	var is_grounded: bool = torso_grounded or leg_grounded

	if is_grounded:
		_coyote_timer = COYOTE_TIME
	elif _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	# 1. Zero-frustration slope grip: stabilize hero & heavy leg while aiming on ground.
	var aiming_braced: bool = _is_aiming and is_grounded
	if aiming_braced:
		player.set_torso_grip(AIM_GRIP_FRICTION, AIM_GRIP_DAMP)
		if leg_grounded:
			var shin_brake: Vector3 = (-broken_shin.linear_velocity * 6.0).limit_length(42.0)
			var foot_brake: Vector3 = (-giant_foot.linear_velocity * 5.0).limit_length(30.0)
			broken_shin.apply_central_force(shin_brake)
			giant_foot.apply_central_force(foot_brake)
	elif wb_active:
		player.set_torso_grip(0.75, 0.9)
	elif is_grounded:
		player.set_torso_grip(GROUND_GRIP_FRICTION, GROUND_GRIP_DAMP)
	else:
		player.set_torso_grip(AIR_GRIP_FRICTION, AIR_GRIP_DAMP)

	player.keep_torso_upright(UPRIGHT_TORQUE)

	# 2. Wheelbarrow driving (WASD) & Turbo (SPACE) when docked.
	var move_dir: Vector3 = Vector3.ZERO
	if wb_active:
		var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
		if raw_move.length_squared() > 0.0001:
			move_dir = raw_move.normalized()
			var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
			if horiz_vel.length() < WB_MAX_SPEED:
				torso.apply_central_force(move_dir * WB_DRIVE_FORCE)
			if torso_grounded:
				torso.apply_central_force(Vector3.UP * 12.0)
			player.steer_torso_yaw(move_dir, 7.0)
		player.drive_wheelbarrow(move_dir, aiming_braced)

		if _pending_wb_turbo:
			_pending_wb_turbo = false
			if _wb_turbo_cd <= 0.0:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_wb_turbo_cd = WB_TURBO_COOLDOWN
	else:
		_pending_wb_turbo = false

	# 3. Active LMB Aiming: update pull power & glowing 3D power arrow.
	if _is_aiming:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var vp_fallback: Viewport = player.get_viewport()
			var release_pos: Vector2 = vp_fallback.get_mouse_position() if vp_fallback != null else _pull_current_pos
			_finish_aim_pull(player, release_pos)
		else:
			var vp: Viewport = player.get_viewport()
			if vp != null:
				_pull_current_pos = vp.get_mouse_position()
			var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
			_power = clampf(drag_delta.length() / MAX_PULL_PX, 0.0, 1.0)
			var aim_dir: Vector3 = _compute_aim_dir(drag_delta, cam_basis, _power)
			var torso_pos: Vector3 = torso.global_position
			player.update_tether(torso_pos, torso_pos + aim_dir * (1.2 + _power * 3.5), _power)
			var flat_aim: Vector3 = Vector3(aim_dir.x, 0.0, aim_dir.z)
			if flat_aim.length_squared() > 0.001:
				player.steer_torso_yaw(flat_aim.normalized(), 9.0)

	# 4. Putt Launch on LMB release.
	if _pending_putt:
		_pending_putt = false
		player.hide_tether()
		var release_power: float = clampf(_pending_drag_delta.length() / MAX_PULL_PX, 0.0, 1.0)
		var launch_dir: Vector3 = _compute_aim_dir(_pending_drag_delta, cam_basis, release_power)
		if is_grounded or _coyote_timer > 0.0 or wb_active:
			_execute_putt_launch(player, torso, giant_thigh, broken_shin, giant_foot, cam_basis, launch_dir, release_power, wb_active)
			_putt_cd = PUTT_COOLDOWN
			_coyote_timer = 0.0
		else:
			_air_fizzle_timer = 0.75
		_power = 0.0

	return _build_hud_state(wb_active, is_grounded, aiming_braced)


func _compute_aim_dir(drag_delta: Vector2, cam_basis: Basis, power: float) -> Vector3:
	var cam_forward: Vector3 = -cam_basis.z
	var cam_right: Vector3 = cam_basis.x
	var horiz_dir: Vector3 = cam_forward
	if drag_delta.length() >= 4.0:
		# Pull down (+Y) -> aim uphill/forward (-Z); pull left (-X) -> aim right (+X).
		var raw_aim: Vector3 = cam_forward * drag_delta.y + cam_right * (-drag_delta.x)
		if raw_aim.length_squared() > 0.0001:
			horiz_dir = raw_aim.normalized()
	var up_lift: float = lerpf(0.76, 1.02, power)
	return (horiz_dir + Vector3.UP * up_lift).normalized()


func _execute_putt_launch(
	player: Node3D,
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	cam_basis: Basis,
	launch_dir: Vector3,
	power: float,
	wb_active: bool
) -> void:
	var launch_scale: float = lerpf(0.32, 1.0, clampf(power, 0.0, 1.0))
	var flat_dir: Vector3 = Vector3(launch_dir.x, 0.0, launch_dir.z)
	if flat_dir.length_squared() > 0.001:
		player.steer_torso_yaw(flat_dir.normalized(), 14.0)

	if wb_active:
		torso.apply_central_impulse(launch_dir * (30.0 * launch_scale))
		if power > 0.55:
			player.trigger_wheelbarrow_turbo(flat_dir.normalized(), cam_basis)
		return

	# Cancel downward sink so putting while sliding downhill still arcs cleanly upward.
	for body: RigidBody3D in [torso, giant_thigh, broken_shin, giant_foot]:
		if body.linear_velocity.y < 0.0:
			var cancel_y: float = minf(-body.linear_velocity.y, 6.0) * body.mass
			body.apply_central_impulse(Vector3.UP * cancel_y)

	# Synchronized mass-proportional putt impulse across hero torso & entire third leg.
	torso.apply_central_impulse(launch_dir * (TORSO_IMPULSE * launch_scale))
	giant_thigh.apply_central_impulse(launch_dir * (THIGH_IMPULSE * launch_scale))
	broken_shin.apply_central_impulse(launch_dir * (SHIN_IMPULSE * launch_scale))
	giant_foot.apply_central_impulse(
		launch_dir * (FOOT_IMPULSE * launch_scale) + Vector3.UP * (FOOT_EXTRA_LIFT * launch_scale)
	)


func _build_hud_state(wb_active: bool, is_grounded: bool, aiming_braced: bool) -> Dictionary:
	if _is_aiming:
		return {
			"bar_title": "PUTT POWER",
			"bar_ratio": _power,
			"status_text": "AIMING PUTT (%d%%) - RELEASE TO LAUNCH" % int(_power * 100.0),
			"is_bracing": aiming_braced,
		}
	if wb_active:
		var wb_ratio: float = clampf(1.0 - (_wb_turbo_cd / WB_TURBO_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "WHEELBARROW TURBO",
			"bar_ratio": wb_ratio,
			"status_text": "WHEELBARROW LOADED (WASD + SPACE)",
			"is_bracing": false,
		}
	if _putt_cd > 0.0:
		var cd_ratio: float = clampf(1.0 - (_putt_cd / PUTT_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "PUTT COOLDOWN",
			"bar_ratio": cd_ratio,
			"status_text": "LAUNCHING!",
			"is_bracing": false,
		}
	if _air_fizzle_timer > 0.0:
		return {
			"bar_title": "GOLF PUTT",
			"bar_ratio": 0.2,
			"status_text": "MID-AIR - LAND TO PUTT",
			"is_bracing": false,
		}
	return {
		"bar_title": "GOLF PUTT",
		"bar_ratio": 1.0 if (is_grounded or _coyote_timer > 0.0) else 0.35,
		"status_text": "PULL LMB BACK TO PUTT UPHILL" if is_grounded else "AIRBORNE",
		"is_bracing": false,
	}
