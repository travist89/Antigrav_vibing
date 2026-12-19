extends RefCounted

## F6: Pogostuck (Tilt & Charge Bounce)
## Ultra-simple 2-input climbing:
## - WASD tilts your launch direction (defaults uphill) & air-steers mid-flight
## - Hold & Release SPACE to coil and fire a springy pogo bounce off your giant third leg

const CHARGE_DURATION: float = 0.75
const BOUNCE_COOLDOWN: float = 0.32
const COYOTE_TIME_MAX: float = 0.20
const WHEELBARROW_TURBO_COOLDOWN: float = 1.0

const MIN_POWER: float = 0.45
const BASE_LAUNCH_SPEED: float = 13.8
const LEG_PLANT_BONUS: float = 1.08
const MAX_BODY_IMPULSE: float = 125.0
const MAX_DOWNWARD_CANCEL_SPEED: float = 6.0

const AIM_BLEND_SPEED: float = 14.0
const AIR_STEER_ACCEL: float = 8.2
const AIR_MAX_STEER_SPEED: float = 8.8
const UPRIGHT_TORQUE_GROUND: float = 20.0
const UPRIGHT_TORQUE_AIR: float = 15.5

const IDLE_GROUND_FRICTION: float = 1.7
const IDLE_GROUND_DAMP: float = 2.6
const CHARGE_GROUND_FRICTION: float = 3.8
const CHARGE_GROUND_DAMP: float = 8.5
const AIR_FRICTION: float = 0.45
const AIR_DAMP: float = 0.22

const WB_DRIVE_FORCE: float = 115.0
const WB_MAX_SPEED: float = 11.5

var _is_charging: bool = false
var _charge: float = 0.0
var _bounce_cd: float = 0.0
var _wb_turbo_cd: float = 0.0
var _coyote_timer: float = 0.0
var _air_fizzle_timer: float = 0.0

var _pending_release: bool = false
var _pending_charge: float = 0.0
var _pending_wb_turbo: bool = false
var _aim_dir: Vector3 = Vector3(0.0, 0.88, -0.47).normalized()


static func get_display_name() -> String:
	return "F6: Pogostuck (Tilt + SPACE Bounce)"


static func get_controls_help() -> String:
	return (
		"Hold & Release SPACE: Charge Pogo Bounce!\n"
		+ "WASD: Aim Bounce & Air-Steer  |  RMB Drag: Camera\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null and player.camera_rig != null:
		var cam_rig: Node3D = player.camera_rig
		if cam_rig.has_method("set_orbit_enabled"):
			cam_rig.set_orbit_enabled(true)
		if cam_rig.has_method("set_free_look_mode"):
			cam_rig.set_free_look_mode(false)
		if cam_rig.has_method("get_flat_basis"):
			var cam_basis: Basis = cam_rig.get_flat_basis()
			_aim_dir = _compute_target_aim_dir(cam_basis, Vector3.ZERO)
	if player != null and player.has_method("hide_tether"):
		player.hide_tether()


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player != null:
		if player.has_method("hide_tether"):
			player.hide_tether()
		if player.has_method("set_torso_grip"):
			player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_is_charging = false
	_charge = 0.0
	_bounce_cd = 0.0
	_wb_turbo_cd = 0.0
	_coyote_timer = 0.0
	_air_fizzle_timer = 0.0
	_pending_release = false
	_pending_charge = 0.0
	_pending_wb_turbo = false


func handle_input(player: Node3D, event: InputEvent) -> void:
	if player == null:
		return

	# Only bind SPACE (heave_leg); WASD is read in step_physics and RMB stays global camera orbit.
	if event.is_action_pressed("heave_leg") and not event.is_echo():
		if player.is_wheelbarrow_active():
			_pending_wb_turbo = true
		elif not _is_charging:
			_is_charging = true
			_charge = 0.0
	elif event.is_action_released("heave_leg"):
		if _is_charging:
			_pending_release = true
			_pending_charge = _charge
			_is_charging = false
			_charge = 0.0


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _bounce_cd > 0.0:
		_bounce_cd = maxf(0.0, _bounce_cd - delta)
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

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	var move_dir: Vector3 = raw_move.normalized() if raw_move.length_squared() > 0.0001 else Vector3.ZERO

	var wb_active: bool = player.is_wheelbarrow_active()
	if wb_active:
		return _step_wheelbarrow_mode(player, torso, cam_basis, move_dir)

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var grounded_now: bool = torso_grounded or leg_grounded

	if grounded_now:
		_coyote_timer = COYOTE_TIME_MAX
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var can_bounce: bool = grounded_now or _coyote_timer > 0.0

	# Smoothly steer the 3D launch vector with WASD (defaults straight uphill -cam_basis.z).
	var target_aim: Vector3 = _compute_target_aim_dir(cam_basis, move_dir)
	_aim_dir = _aim_dir.lerp(target_aim, clampf(AIM_BLEND_SPEED * delta, 0.0, 1.0)).normalized()

	# Fallback state sync in case focus changed while SPACE was held.
	if _is_charging and not Input.is_action_pressed("heave_leg"):
		_pending_release = true
		_pending_charge = _charge
		_is_charging = false
		_charge = 0.0

	# Keep hero upright like a pogo stick and face toward tilt/steering direction.
	player.keep_torso_upright(UPRIGHT_TORQUE_GROUND if grounded_now else UPRIGHT_TORQUE_AIR)
	var aim_horiz: Vector3 = Vector3(_aim_dir.x, 0.0, _aim_dir.z)
	if aim_horiz.length_squared() > 0.001:
		player.steer_torso_yaw(aim_horiz.normalized(), 7.5 if _is_charging else 5.5)

	# 1. Surface grip & spring compression while charging SPACE.
	if _is_charging:
		_charge = minf(1.0, _charge + delta / CHARGE_DURATION)
		if can_bounce:
			player.set_torso_grip(CHARGE_GROUND_FRICTION, CHARGE_GROUND_DAMP)
			_apply_spring_compression(torso, broken_shin, giant_foot, _charge)
			_show_launch_tether(player, torso, leg_grounded)
		else:
			player.set_torso_grip(AIR_FRICTION, AIR_DAMP)
			player.hide_tether()
	elif grounded_now:
		player.set_torso_grip(IDLE_GROUND_FRICTION, IDLE_GROUND_DAMP)
		player.hide_tether()
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)
		player.hide_tether()

	# 2. Gentle WASD air-steering while mid-air for rewarding step landings.
	if not grounded_now and move_dir.length_squared() > 0.01:
		_apply_air_steering(torso, giant_thigh, broken_shin, giant_foot, move_dir)

	# 3. Release SPACE -> Fire springy Pogostuck bounce!
	if _pending_release:
		_pending_release = false
		player.hide_tether()
		if can_bounce and _bounce_cd <= 0.0:
			_fire_pogo_bounce(torso, giant_thigh, broken_shin, giant_foot, _aim_dir, _pending_charge, leg_grounded)
			_bounce_cd = BOUNCE_COOLDOWN
			_coyote_timer = 0.0
		elif not can_bounce:
			_air_fizzle_timer = 0.65

	return _build_hud_state(torso_grounded, leg_grounded, can_bounce)


func _step_wheelbarrow_mode(player: Node3D, torso: RigidBody3D, cam_basis: Basis, move_dir: Vector3) -> Dictionary:
	_is_charging = false
	_charge = 0.0
	_pending_release = false
	player.hide_tether()
	player.set_torso_grip(0.75, 0.9)
	player.keep_torso_upright(18.0)

	if move_dir.length_squared() > 0.01:
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < WB_MAX_SPEED:
			torso.apply_central_force(move_dir * WB_DRIVE_FORCE)
		if player.is_torso_grounded():
			torso.apply_central_force(Vector3.UP * 11.5)
		player.steer_torso_yaw(move_dir, 7.5)

	player.drive_wheelbarrow(move_dir, false)

	if _pending_wb_turbo:
		_pending_wb_turbo = false
		if _wb_turbo_cd <= 0.0:
			player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
			_wb_turbo_cd = WHEELBARROW_TURBO_COOLDOWN

	return {
		"bar_title": "WHEELBARROW TURBO",
		"bar_ratio": clampf(1.0 - (_wb_turbo_cd / WHEELBARROW_TURBO_COOLDOWN), 0.0, 1.0),
		"status_text": "WHEELBARROW DRIVE  |  [SPACE] TURBO",
		"is_bracing": false,
	}


func _compute_target_aim_dir(cam_basis: Basis, move_dir: Vector3) -> Vector3:
	var cam_fwd: Vector3 = -cam_basis.z
	if move_dir.length_squared() < 0.01:
		# Neutral default: crisp uphill pogo arc straight up the pyramid.
		return (Vector3.UP * 0.88 + cam_fwd * 0.47).normalized()
	# WASD held: noticeably tilt launch vector toward pressed direction.
	return (Vector3.UP * 0.74 + move_dir * 0.67).normalized()


func _apply_spring_compression(
	torso: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	charge: float
) -> void:
	torso.apply_central_force(Vector3.DOWN * (24.0 + 36.0 * charge))
	broken_shin.apply_central_force(Vector3.DOWN * (18.0 + 22.0 * charge))
	giant_foot.apply_central_force(Vector3.DOWN * (12.0 + 16.0 * charge))

	# Damp leg slide while planting on steep 15-25 deg pyramid stone.
	var shin_horiz: Vector3 = Vector3(broken_shin.linear_velocity.x, 0.0, broken_shin.linear_velocity.z)
	broken_shin.apply_central_force((-shin_horiz * 12.0).limit_length(55.0))
	var foot_horiz: Vector3 = Vector3(giant_foot.linear_velocity.x, 0.0, giant_foot.linear_velocity.z)
	giant_foot.apply_central_force((-foot_horiz * 10.0).limit_length(42.0))


func _show_launch_tether(player: Node3D, torso: RigidBody3D, leg_grounded: bool) -> void:
	var start_pos: Vector3 = torso.global_position + Vector3.DOWN * (0.12 * _charge)
	if leg_grounded:
		var leg_contact: Vector3 = player.get_leg_ground_contact()
		if leg_contact != Vector3.ZERO:
			start_pos = start_pos.lerp(leg_contact + Vector3.UP * 0.35, 0.35)
	var tether_len: float = 1.25 + _charge * 2.65
	player.update_tether(start_pos, start_pos + _aim_dir * tether_len, _charge)


func _apply_air_steering(
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	move_dir: Vector3
) -> void:
	var torso_horiz: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	if torso_horiz.dot(move_dir) >= AIR_MAX_STEER_SPEED:
		return

	for body: RigidBody3D in [torso, giant_thigh, broken_shin, giant_foot]:
		var steer_force: Vector3 = move_dir * (AIR_STEER_ACCEL * body.mass)
		body.apply_central_force(steer_force.limit_length(65.0))


func _fire_pogo_bounce(
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	launch_dir: Vector3,
	charge: float,
	leg_grounded: bool
) -> void:
	var power: float = lerpf(MIN_POWER, 1.0, clampf(charge, 0.0, 1.0))
	var plant_bonus: float = LEG_PLANT_BONUS if leg_grounded else 1.0
	var launch_speed: float = BASE_LAUNCH_SPEED * power * plant_bonus

	# Launch both hero torso and giant third leg together with mass-scaled impulses.
	for body: RigidBody3D in [torso, giant_thigh, broken_shin, giant_foot]:
		var cancel_down: float = clampf(-body.linear_velocity.y, 0.0, MAX_DOWNWARD_CANCEL_SPEED) * body.mass
		var extra_tuck: float = 0.0
		if body == broken_shin:
			extra_tuck = 1.15 * body.mass * power
		elif body == giant_foot:
			extra_tuck = 1.45 * body.mass * power

		var impulse: Vector3 = launch_dir * (launch_speed * body.mass) + Vector3.UP * (cancel_down + extra_tuck)
		body.apply_central_impulse(impulse.limit_length(MAX_BODY_IMPULSE))


func _build_hud_state(torso_grounded: bool, leg_grounded: bool, can_bounce: bool) -> Dictionary:
	if _is_charging:
		var pct: int = int(_charge * 100.0)
		var charge_status: String = ("COILING SPRING %d%%" % pct) if can_bounce else ("HOLD FOR LANDING %d%%" % pct)
		return {
			"bar_title": "POGO SPRING",
			"bar_ratio": _charge,
			"status_text": charge_status,
			"is_bracing": can_bounce,
		}

	if _bounce_cd > 0.0:
		return {
			"bar_title": "POGO SPRING",
			"bar_ratio": clampf(1.0 - (_bounce_cd / BOUNCE_COOLDOWN), 0.0, 1.0),
			"status_text": "BOING! WASD AIR-STEER",
			"is_bracing": false,
		}

	if _air_fizzle_timer > 0.0:
		return {
			"bar_title": "POGO SPRING",
			"bar_ratio": 0.2,
			"status_text": "MID-AIR (LAND TO POGO)",
			"is_bracing": false,
		}

	var status: String = "AIRBORNE (WASD STEER)"
	var ratio: float = 0.35
	if leg_grounded:
		status = "LEG PLANTED (HOLD SPACE)"
		ratio = 1.0
	elif torso_grounded:
		status = "GROUNDED (HOLD SPACE)"
		ratio = 1.0
	elif can_bounce:
		status = "COYOTE READY (SPACE)"
		ratio = 0.85

	return {
		"bar_title": "POGO SPRING",
		"bar_ratio": ratio,
		"status_text": status,
		"is_bracing": false,
	}
