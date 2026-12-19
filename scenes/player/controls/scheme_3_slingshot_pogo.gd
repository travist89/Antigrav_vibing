extends RefCounted

const SLINGSHOT_MAX_DRAG_PX: float = 240.0
const SLINGSHOT_MIN_DRAG_PX: float = 14.0
const SLINGSHOT_COOLDOWN: float = 0.65

const POGO_CHARGE_DURATION: float = 0.85
const POGO_COOLDOWN: float = 0.55
const WHEELBARROW_TURBO_COOLDOWN: float = 1.0

const CRAWL_FORCE: float = 65.0
const CRAWL_MAX_SPEED: float = 6.2
const AIR_CONTROL_FACTOR: float = 0.30
const UPRIGHT_TORQUE: float = 17.5
const LEG_WHIP_FORCE: float = 54.0

const NORMAL_FRICTION: float = 0.75
const NORMAL_DAMP: float = 0.9
const CLAW_FRICTION: float = 4.0
const CLAW_DAMP: float = 10.0

var _is_aiming: bool = false
var _pull_start_pos: Vector2 = Vector2.ZERO
var _pull_current_pos: Vector2 = Vector2.ZERO
var _slingshot_charge: float = 0.0
var _slingshot_cd: float = 0.0

var _pending_slingshot_fire: bool = false
var _pending_pull_delta: Vector2 = Vector2.ZERO

var _pogo_charging: bool = false
var _pogo_charge: float = 0.0
var _pogo_cd: float = 0.0
var _pending_pogo_fire: bool = false
var _pending_pogo_charge: float = 0.0
var _air_fizzle_timer: float = 0.0


static func get_display_name() -> String:
	return "F3: Slingshot + Pogo Cannon"


static func get_controls_help() -> String:
	return (
		"WASD: Crawl & Steer  |  RMB Drag: Orbit Camera\n"
		+ "LMB Pull Back & Release: Slingshot Leg + Torso Surge\n"
		+ "SPACE (Hold -> Release): Charge & Fire Pogo Cannon\n"
		+ "SHIFT (Hold): Cliff Claw-Grip (Stick to 25° Pyramid Walls)\n"
		+ "Q / E: Whip Leg Sideways to Aim Pogo Base  |  F: Wheelbarrow"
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
	if player != null and player.has_method("hide_tether"):
		player.hide_tether()


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player != null:
		if player.has_method("hide_tether"):
			player.hide_tether()
		if player.has_method("set_torso_grip"):
			player.set_torso_grip(NORMAL_FRICTION, NORMAL_DAMP)


func _reset_state() -> void:
	_is_aiming = false
	_pull_start_pos = Vector2.ZERO
	_pull_current_pos = Vector2.ZERO
	_slingshot_charge = 0.0
	_slingshot_cd = 0.0
	_pending_slingshot_fire = false
	_pending_pull_delta = Vector2.ZERO
	_pogo_charging = false
	_pogo_charge = 0.0
	_pogo_cd = 0.0
	_pending_pogo_fire = false
	_pending_pogo_charge = 0.0
	_air_fizzle_timer = 0.0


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
				_slingshot_charge = 0.0
			elif _is_aiming:
				_pull_current_pos = mb.position
				var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
				_is_aiming = false
				if drag_delta.length() >= SLINGSHOT_MIN_DRAG_PX and _slingshot_cd <= 0.0:
					_pending_slingshot_fire = true
					_pending_pull_delta = drag_delta
				else:
					_slingshot_charge = 0.0
					if player.has_method("hide_tether"):
						player.hide_tether()

	elif event is InputEventMouseMotion and _is_aiming:
		var motion: InputEventMouseMotion = event
		_pull_current_pos = motion.position

	if event.is_action_pressed("heave_leg"):
		if _pogo_cd <= 0.0:
			_pogo_charging = true
			_pogo_charge = 0.0
	elif event.is_action_released("heave_leg"):
		if _pogo_charging:
			_pending_pogo_fire = true
			_pending_pogo_charge = _pogo_charge
			_pogo_charging = false
			_pogo_charge = 0.0


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _slingshot_cd > 0.0:
		_slingshot_cd = maxf(0.0, _slingshot_cd - delta)
	if _pogo_cd > 0.0:
		_pogo_cd = maxf(0.0, _pogo_cd - delta)
	if _air_fizzle_timer > 0.0:
		_air_fizzle_timer = maxf(0.0, _air_fizzle_timer - delta)

	var torso: RigidBody3D = player.torso
	var giant_thigh: RigidBody3D = player.giant_thigh
	var broken_shin: RigidBody3D = player.broken_shin
	var giant_foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig

	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var wb_active: bool = player.is_wheelbarrow_active()
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var is_bracing: bool = Input.is_action_pressed("brace")

	# 1. Pyramid Wall Claw-Grip (SHIFT) vs Pogo Anchor vs Normal Grip.
	if is_bracing:
		player.set_torso_grip(CLAW_FRICTION, CLAW_DAMP)
		if torso_grounded or leg_grounded:
			var cam_fwd: Vector3 = -cam_basis.z
			torso.apply_central_force(Vector3.DOWN * 38.0 + cam_fwd * 10.0)
			if leg_grounded and not _pending_slingshot_fire:
				var leg_damp_force: Vector3 = (-broken_shin.linear_velocity * 6.0).limit_length(45.0)
				broken_shin.apply_central_force(leg_damp_force)
	elif _pogo_charging and (torso_grounded or leg_grounded):
		player.set_torso_grip(2.1, 4.2)
	else:
		player.set_torso_grip(NORMAL_FRICTION, NORMAL_DAMP)

	# 2. WASD Crawl & Reposition.
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	var move_dir: Vector3 = raw_move.normalized() if raw_move.length_squared() > 0.0001 else Vector3.ZERO

	if move_dir.length_squared() > 0.01 and not is_bracing:
		var control: float = 1.0 if torso_grounded else (0.55 if wb_active else AIR_CONTROL_FACTOR)
		var speed_mult: float = 1.95 if wb_active else 1.0
		var force_mult: float = 1.85 if wb_active else 1.0
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < CRAWL_MAX_SPEED * speed_mult:
			torso.apply_central_force(move_dir * CRAWL_FORCE * force_mult * control)
		if torso_grounded:
			torso.apply_central_force(Vector3.UP * (12.0 if wb_active else 8.5))
		player.steer_torso_yaw(move_dir, 6.5)

	if wb_active:
		player.drive_wheelbarrow(move_dir, is_bracing)

	player.keep_torso_upright(UPRIGHT_TORQUE)

	# 3. Q / E Whip Third Leg Sideways to Aim Pogo Base.
	var swing_input: float = Input.get_axis("swing_left", "swing_right")
	if absf(swing_input) > 0.01 and not wb_active:
		var right_dir: Vector3 = cam_basis.x
		var whip_force: Vector3 = right_dir * swing_input * LEG_WHIP_FORCE
		broken_shin.apply_central_force(whip_force + Vector3.UP * 8.0)
		giant_foot.apply_central_force(whip_force * 0.90 + Vector3.UP * 6.0)
		broken_shin.apply_torque(Vector3.UP * (-swing_input * 18.0))
		torso.apply_central_force(-whip_force * 0.20)

	# 4. Mouse Slingshot Aiming & Release Launch.
	if _is_aiming:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var fallback_delta: Vector2 = _pull_current_pos - _pull_start_pos
			_is_aiming = false
			if fallback_delta.length() >= SLINGSHOT_MIN_DRAG_PX and _slingshot_cd <= 0.0:
				_pending_slingshot_fire = true
				_pending_pull_delta = fallback_delta
			else:
				_slingshot_charge = 0.0
				player.hide_tether()
		else:
			var vp: Viewport = player.get_viewport()
			if vp != null:
				_pull_current_pos = vp.get_mouse_position()
			var drag_delta: Vector2 = _pull_current_pos - _pull_start_pos
			_slingshot_charge = clampf(drag_delta.length() / SLINGSHOT_MAX_DRAG_PX, 0.0, 1.0)
			var launch_dir: Vector3 = _compute_slingshot_dir(drag_delta, cam_basis, _slingshot_charge)
			var torso_pos: Vector3 = torso.global_position
			player.update_tether(torso_pos, torso_pos + launch_dir * (1.2 + _slingshot_charge * 3.0), _slingshot_charge)

	if _pending_slingshot_fire:
		_pending_slingshot_fire = false
		var fire_charge: float = clampf(_pending_pull_delta.length() / SLINGSHOT_MAX_DRAG_PX, 0.0, 1.0)
		var fire_dir: Vector3 = _compute_slingshot_dir(_pending_pull_delta, cam_basis, fire_charge)
		_fire_slingshot(player, torso, giant_thigh, broken_shin, giant_foot, cam_basis, fire_dir, fire_charge, wb_active, is_bracing)
		_slingshot_charge = 0.0
		_slingshot_cd = SLINGSHOT_COOLDOWN
		player.hide_tether()

	# 5. Spring-Cannon Pogo Charge & Release.
	if _pogo_charging:
		if not Input.is_action_pressed("heave_leg"):
			_pending_pogo_fire = true
			_pending_pogo_charge = _pogo_charge
			_pogo_charging = false
			_pogo_charge = 0.0
		else:
			_pogo_charge = minf(1.0, _pogo_charge + delta / POGO_CHARGE_DURATION)
			# Visceral spring squat anticipation on Torso & Third Leg.
			torso.apply_central_force(Vector3.DOWN * (22.0 + 28.0 * _pogo_charge))
			if not wb_active:
				broken_shin.apply_central_force(Vector3.DOWN * (16.0 * _pogo_charge))
			if not _is_aiming:
				var pogo_preview_dir: Vector3 = _compute_pogo_dir(cam_basis, move_dir)
				var base_pos: Vector3 = player.get_leg_ground_contact() if leg_grounded else torso.global_position
				if base_pos == Vector3.ZERO:
					base_pos = torso.global_position
				player.update_tether(base_pos, base_pos + pogo_preview_dir * (1.0 + _pogo_charge * 2.4), _pogo_charge)

	if _pending_pogo_fire:
		_pending_pogo_fire = false
		if not _is_aiming:
			player.hide_tether()
		if wb_active:
			if _pogo_cd <= 0.0:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_pogo_cd = WHEELBARROW_TURBO_COOLDOWN
		elif leg_grounded or torso_grounded:
			_fire_pogo_cannon(torso, giant_thigh, broken_shin, giant_foot, cam_basis, move_dir, _pending_pogo_charge, leg_grounded)
			_pogo_cd = POGO_COOLDOWN
		else:
			_air_fizzle_timer = 0.9

	return _build_hud_state(wb_active, torso_grounded, leg_grounded, is_bracing)


func _compute_slingshot_dir(drag_delta: Vector2, cam_basis: Basis, charge: float) -> Vector3:
	var cam_forward: Vector3 = -cam_basis.z
	var cam_right: Vector3 = cam_basis.x
	if drag_delta.length() < 6.0:
		return (cam_forward + Vector3.UP * 0.62).normalized()

	# Pull down on screen (+Y) -> aim forward (-cam_basis.z); pull left (-X) -> aim right (+cam_basis.x).
	var horiz_aim: Vector3 = cam_forward * drag_delta.y + cam_right * (-drag_delta.x)
	var horiz_dir: Vector3 = horiz_aim.normalized() if horiz_aim.length_squared() > 0.0001 else cam_forward
	var up_lift: float = 0.58 + 0.34 * charge
	return (horiz_dir + Vector3.UP * up_lift).normalized()


func _compute_pogo_dir(cam_basis: Basis, move_dir: Vector3) -> Vector3:
	var cam_forward: Vector3 = -cam_basis.z
	var aim_horiz: Vector3 = cam_forward
	if move_dir.length_squared() > 0.01:
		aim_horiz = (cam_forward * 0.72 + move_dir * 0.28).normalized()
	return (Vector3.UP * 0.84 + aim_horiz * 0.56).normalized()


func _fire_slingshot(
	player: Node3D,
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	cam_basis: Basis,
	fire_dir: Vector3,
	charge: float,
	wb_active: bool,
	is_bracing: bool
) -> void:
	var power: float = lerpf(0.35, 1.0, charge)
	if wb_active:
		var wb_surge: Vector3 = (fire_dir * 0.8 + (-cam_basis.z) * 0.2).normalized() * (26.0 * power)
		torso.apply_central_impulse(wb_surge)
		if charge > 0.55:
			player.trigger_wheelbarrow_turbo(fire_dir, cam_basis)
		return

	# Launch Giant Third Leg (BrokenShin + GiantFoot + Thigh assist) safely for Jolt Physics.
	broken_shin.apply_central_impulse(fire_dir * (76.0 * power))
	giant_foot.apply_central_impulse(fire_dir * (60.0 * power) + Vector3.UP * (9.0 * power))
	giant_thigh.apply_central_impulse(fire_dir * (26.0 * power))

	# Synchronized uphill surge to Torso (tempered slightly if claw-gripping a wall).
	var brace_scale: float = 0.72 if is_bracing else 1.0
	var torso_surge_dir: Vector3 = (fire_dir * 0.78 + (-cam_basis.z) * 0.22 + Vector3.UP * 0.16).normalized()
	torso.apply_central_impulse(torso_surge_dir * (23.0 * power * brace_scale))


func _fire_pogo_cannon(
	torso: RigidBody3D,
	giant_thigh: RigidBody3D,
	broken_shin: RigidBody3D,
	giant_foot: RigidBody3D,
	cam_basis: Basis,
	move_dir: Vector3,
	charge: float,
	leg_grounded: bool
) -> void:
	var power: float = lerpf(0.40, 1.0, clampf(charge, 0.0, 1.0))
	var leg_plant_bonus: float = 1.12 if leg_grounded else 1.0
	var pogo_dir: Vector3 = _compute_pogo_dir(cam_basis, move_dir)

	# Proportional mass-scaled pogo impulse across all 4 rigid bodies for clean vaulting.
	torso.apply_central_impulse(pogo_dir * (30.0 * power * leg_plant_bonus))
	giant_thigh.apply_central_impulse(pogo_dir * (52.0 * power * leg_plant_bonus))
	broken_shin.apply_central_impulse(pogo_dir * (70.0 * power * leg_plant_bonus))
	giant_foot.apply_central_impulse(pogo_dir * (48.0 * power * leg_plant_bonus))


func _build_hud_state(wb_active: bool, torso_grounded: bool, leg_grounded: bool, is_bracing: bool) -> Dictionary:
	if _is_aiming:
		return {
			"bar_title": "SLINGSHOT PULL",
			"bar_ratio": _slingshot_charge,
			"status_text": "AIMING SLINGSHOT (%d%%)" % int(_slingshot_charge * 100.0),
			"is_bracing": is_bracing,
		}
	if _pogo_charging:
		return {
			"bar_title": "POGO CANNON",
			"bar_ratio": _pogo_charge,
			"status_text": "COILING POGO SPRING (%d%%)" % int(_pogo_charge * 100.0),
			"is_bracing": is_bracing,
		}
	if wb_active:
		var wb_ratio: float = clampf(1.0 - (_pogo_cd / WHEELBARROW_TURBO_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "WHEELBARROW TURBO",
			"bar_ratio": wb_ratio,
			"status_text": "CLAW-GRIP LOCKED" if is_bracing else "WHEELBARROW LOADED",
			"is_bracing": is_bracing,
		}
	if _slingshot_cd > 0.0:
		var cd_ratio: float = clampf(1.0 - (_slingshot_cd / SLINGSHOT_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "SLINGSHOT RELOAD",
			"bar_ratio": cd_ratio,
			"status_text": "CLAW-GRIP LOCKED" if is_bracing else "LAUNCHING!",
			"is_bracing": is_bracing,
		}
	if _air_fizzle_timer > 0.0:
		return {
			"bar_title": "POGO + SLINGSHOT",
			"bar_ratio": 0.25,
			"status_text": "MID-AIR (LAND TO POGO)",
			"is_bracing": is_bracing,
		}

	var status: String = "AIRBORNE"
	if is_bracing:
		status = "CLAW-GRIP LOCKED"
	elif leg_grounded:
		status = "LEG PLANTED (POGO READY)"
	elif torso_grounded:
		status = "TORSO GROUNDED (POGO READY)"

	return {
		"bar_title": "POGO + SLINGSHOT",
		"bar_ratio": 1.0 if (torso_grounded or leg_grounded) else 0.35,
		"status_text": status,
		"is_bracing": is_bracing,
	}
