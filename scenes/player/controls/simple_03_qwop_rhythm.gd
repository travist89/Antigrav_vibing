extends RefCounted

## F3: QWOP Simplified (2-Key Rhythm)
## Ultra-simple 2-button climbing: alternate A (Step Body) and D (Heave Giant Leg)
## to build a Rhythm Streak (up to 1.5x climb power) and march up the pyramid.
## Never binds RMB so global WoW-style RMB camera rotation always works.

const MAX_STREAK: int = 6
const MAX_RHYTHM_POWER_BONUS: float = 0.5
const RHYTHM_TIMEOUT: float = 2.2
const STUMBLE_FLASH_TIME: float = 0.65
const COYOTE_TIME_MAX: float = 0.18

const STEP_TAP_COOLDOWN: float = 0.12
const STEP_BURST_DURATION: float = 0.28
const STEP_HOLD_MAX_DURATION: float = 0.45
const STEP_LUNGE_FWD_IMPULSE: float = 11.0
const STEP_LUNGE_UP_IMPULSE: float = 6.8
const STEP_THIGH_ASSIST_IMPULSE: float = 6.0
const STEP_DRIVE_FORCE: float = 86.0
const STEP_AIR_DRIVE_FORCE: float = 24.0
const STEP_MAX_HORIZ_SPEED: float = 6.4

const HEAVE_TAP_COOLDOWN: float = 0.12
const HEAVE_BURST_DURATION: float = 0.34
const HEAVE_HOLD_MAX_DURATION: float = 0.55
const HEAVE_SHIN_FWD_IMPULSE: float = 23.0
const HEAVE_SHIN_UP_IMPULSE: float = 27.0
const HEAVE_FOOT_FWD_IMPULSE: float = 19.0
const HEAVE_FOOT_UP_IMPULSE: float = 24.0
const HEAVE_THIGH_IMPULSE: float = 14.0

const HEAVE_SHIN_STIFFNESS: float = 165.0
const HEAVE_SHIN_DAMPING: float = 18.0
const HEAVE_SHIN_MAX_FORCE: float = 310.0
const HEAVE_FOOT_STIFFNESS: float = 145.0
const HEAVE_FOOT_DAMPING: float = 16.0
const HEAVE_FOOT_MAX_FORCE: float = 240.0
const HEAVE_THIGH_MAX_FORCE: float = 135.0

const GENTLE_TURN_SPEED: float = 0.85
const WB_TURBO_COOLDOWN: float = 1.25

var _last_key: String = "NONE"
var _rhythm_streak: int = 0
var _rhythm_timer: float = 0.0
var _stumble_flash_timer: float = 0.0
var _coyote_timer: float = 0.0

var _step_queued: bool = false
var _step_cooldown: float = 0.0
var _step_burst_timer: float = 0.0
var _step_hold_timer: float = 0.0

var _heave_queued: bool = false
var _heave_cooldown: float = 0.0
var _heave_burst_timer: float = 0.0
var _heave_hold_timer: float = 0.0

var _turbo_queued: bool = false
var _turbo_cooldown: float = 0.0


static func get_display_name() -> String:
	return "F3: QWOP 2-Key Rhythm (A / D)"


static func get_controls_help() -> String:
	return (
		"Alternate A (Step Body) + D (Heave Giant Leg)!\n"
		+ "Keep the A-D Rhythm for Speed Bonus!\n"
		+ "RMB Drag: Camera  |  F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		if player.camera_rig != null:
			player.camera_rig.set_orbit_enabled(true)
			player.camera_rig.set_free_look_mode(false)
		player.hide_tether()
		player.set_torso_grip(2.6, 5.2)


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_last_key = "NONE"
	_rhythm_streak = 0
	_rhythm_timer = 0.0
	_stumble_flash_timer = 0.0
	_coyote_timer = 0.0
	_step_queued = false
	_step_cooldown = 0.0
	_step_burst_timer = 0.0
	_step_hold_timer = 0.0
	_heave_queued = false
	_heave_cooldown = 0.0
	_heave_burst_timer = 0.0
	_heave_hold_timer = 0.0
	_turbo_queued = false
	_turbo_cooldown = 0.0


func handle_input(_player: Node3D, event: InputEvent) -> void:
	if event.is_action_pressed("move_left", false):
		_step_queued = true
	elif event.is_action_pressed("move_right", false):
		_heave_queued = true
	elif event.is_action_pressed("heave_leg", false):
		_turbo_queued = true


func step_physics(player: Node3D, delta: float) -> Dictionary:
	_tick_timers(delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig

	var cam_basis: Basis = cam_rig.get_flat_basis() if cam_rig != null else Basis.IDENTITY

	# Optional gentle W / S slight turn left / right (or Q / E yaw).
	var turn_input: float = 0.0
	if Input.is_action_pressed("move_forward"):
		turn_input += 1.0
	if Input.is_action_pressed("move_back"):
		turn_input -= 1.0
	if Input.is_action_pressed("swing_left"):
		turn_input += 1.2
	if Input.is_action_pressed("swing_right"):
		turn_input -= 1.2

	var wb_active: bool = player.is_wheelbarrow_active()
	if not wb_active and absf(turn_input) > 0.01 and cam_rig != null:
		cam_rig.add_yaw(turn_input * GENTLE_TURN_SPEED * delta)
		cam_basis = cam_rig.get_flat_basis()

	var cam_fwd: Vector3 = -cam_basis.z
	cam_fwd.y = 0.0
	if cam_fwd.length_squared() > 0.001:
		cam_fwd = cam_fwd.normalized()
	else:
		cam_fwd = Vector3.FORWARD

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	if torso_grounded or leg_grounded:
		_coyote_timer = COYOTE_TIME_MAX

	# Process queued A (Step Body) and D (Heave Leg) rhythm taps.
	var a_held: bool = Input.is_action_pressed("move_left")
	var d_held: bool = Input.is_action_pressed("move_right")

	if _step_queued:
		_step_queued = false
		if _step_cooldown <= 0.0:
			_register_rhythm_tap("A")
			_step_cooldown = STEP_TAP_COOLDOWN
			_step_burst_timer = STEP_BURST_DURATION
			_step_hold_timer = 0.0
			_heave_burst_timer = 0.0
			_perform_step_impulse(torso, thigh, shin, foot, cam_fwd, torso_grounded, leg_grounded, wb_active)

	if _heave_queued:
		_heave_queued = false
		if _heave_cooldown <= 0.0:
			_register_rhythm_tap("D")
			_heave_cooldown = HEAVE_TAP_COOLDOWN
			_heave_burst_timer = HEAVE_BURST_DURATION
			_heave_hold_timer = 0.0
			_step_burst_timer = 0.0
			_perform_heave_impulse(torso, thigh, shin, foot, cam_basis, cam_fwd, torso_grounded, leg_grounded, wb_active)

	if a_held:
		_step_hold_timer += delta
	else:
		_step_hold_timer = 0.0

	if d_held:
		_heave_hold_timer += delta
	else:
		_heave_hold_timer = 0.0

	var streak_ratio: float = clampf(float(_rhythm_streak) / float(MAX_STREAK), 0.0, 1.0)
	var power_mult: float = 1.0 + MAX_RHYTHM_POWER_BONUS * streak_ratio

	var step_active: bool = _step_burst_timer > 0.0 or (a_held and _step_hold_timer <= STEP_HOLD_MAX_DURATION and not d_held)
	var heave_active: bool = _heave_burst_timer > 0.0 or (d_held and _heave_hold_timer <= HEAVE_HOLD_MAX_DURATION and not step_active)

	# Wheelbarrow drive + SPACE turbo if docked.
	if wb_active:
		var wb_move: Vector3 = Vector3.ZERO
		if step_active or heave_active:
			wb_move = cam_fwd
		elif Input.is_action_pressed("move_forward"):
			wb_move = cam_fwd
		elif Input.is_action_pressed("move_back"):
			wb_move = -cam_fwd
		player.drive_wheelbarrow(wb_move, false)

		if _turbo_queued:
			_turbo_queued = false
			if _turbo_cooldown <= 0.0:
				var turbo_dir: Vector3 = wb_move if wb_move.length_squared() > 0.01 else cam_fwd
				player.trigger_wheelbarrow_turbo(turbo_dir, cam_basis)
				_turbo_cooldown = WB_TURBO_COOLDOWN
	else:
		_turbo_queued = false

	# Apply active stroke physics and firm torso planting.
	var is_bracing: bool = false

	if step_active:
		player.set_torso_grip(0.55, 0.55)
		_apply_step_drive(player, torso, thigh, shin, cam_fwd, power_mult, torso_grounded, leg_grounded, wb_active)
		player.hide_tether()
	elif heave_active and not wb_active:
		# Plant torso firmly while hoisting the heavy third leg up onto the step!
		is_bracing = torso_grounded
		player.set_torso_grip(3.5, 7.2 if torso_grounded else 1.2)
		if torso_grounded:
			torso.apply_central_force(Vector3.DOWN * 26.0 + cam_fwd * 10.0)
		_apply_heave_hoist(player, torso, thigh, shin, foot, cam_basis, cam_fwd, power_mult, torso_grounded, leg_grounded, streak_ratio)
	else:
		# Plant torso firmly after stepping so you hold ground on steep 15-25 deg ramps.
		is_bracing = torso_grounded
		player.set_torso_grip(3.2, 6.6 if torso_grounded else 1.0)
		if torso_grounded:
			torso.apply_central_force(Vector3.DOWN * 16.0)
		player.hide_tether()

	# Keep muscular Greek torso upright and facing climb direction.
	var upright_strength: float = 16.5 if step_active else (22.0 if torso_grounded else 13.0)
	player.keep_torso_upright(upright_strength)
	if step_active or heave_active:
		player.steer_torso_yaw(cam_fwd, 9.0)

	return _build_hud_state(streak_ratio, power_mult, step_active, heave_active, is_bracing, wb_active)


func _tick_timers(delta: float) -> void:
	if _step_cooldown > 0.0:
		_step_cooldown = maxf(0.0, _step_cooldown - delta)
	if _step_burst_timer > 0.0:
		_step_burst_timer = maxf(0.0, _step_burst_timer - delta)
	if _heave_cooldown > 0.0:
		_heave_cooldown = maxf(0.0, _heave_cooldown - delta)
	if _heave_burst_timer > 0.0:
		_heave_burst_timer = maxf(0.0, _heave_burst_timer - delta)
	if _turbo_cooldown > 0.0:
		_turbo_cooldown = maxf(0.0, _turbo_cooldown - delta)
	if _stumble_flash_timer > 0.0:
		_stumble_flash_timer = maxf(0.0, _stumble_flash_timer - delta)
	if _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _rhythm_timer > 0.0:
		_rhythm_timer = maxf(0.0, _rhythm_timer - delta)
		if _rhythm_timer <= 0.0:
			_rhythm_streak = 0
			_last_key = "NONE"


func _register_rhythm_tap(key_tag: String) -> void:
	if _last_key == "NONE":
		_rhythm_streak = 1
	elif _last_key != key_tag and _rhythm_timer > 0.0:
		_rhythm_streak = mini(_rhythm_streak + 1, MAX_STREAK)
	elif _last_key == key_tag:
		# Repeating the same key breaks the groove without locking movement.
		_rhythm_streak = maxi(0, _rhythm_streak - 2)
		_stumble_flash_timer = STUMBLE_FLASH_TIME
	else:
		_rhythm_streak = 1

	_last_key = key_tag
	_rhythm_timer = RHYTHM_TIMEOUT


func _perform_step_impulse(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_fwd: Vector3,
	torso_grounded: bool,
	leg_grounded: bool,
	wb_active: bool
) -> void:
	var streak_ratio: float = clampf(float(_rhythm_streak) / float(MAX_STREAK), 0.0, 1.0)
	var power_mult: float = 1.0 + MAX_RHYTHM_POWER_BONUS * streak_ratio
	var can_push: bool = torso_grounded or leg_grounded or _coyote_timer > 0.0 or wb_active
	var air_scale: float = 1.0 if can_push else 0.25

	var lunge: Vector3 = (cam_fwd * STEP_LUNGE_FWD_IMPULSE + Vector3.UP * STEP_LUNGE_UP_IMPULSE) * power_mult * air_scale
	torso.apply_central_impulse(lunge)

	if wb_active:
		shin.apply_central_impulse(cam_fwd * 10.0 * power_mult)
	else:
		thigh.apply_central_impulse((cam_fwd * STEP_THIGH_ASSIST_IMPULSE + Vector3.UP * 2.5) * power_mult * air_scale)
		# Briefly seat the trailing leg if grounded so torso pushes cleanly ahead of it.
		if leg_grounded:
			shin.apply_central_impulse(Vector3.DOWN * 5.0)
			foot.apply_central_impulse(Vector3.DOWN * 4.0)


func _perform_heave_impulse(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_basis: Basis,
	cam_fwd: Vector3,
	torso_grounded: bool,
	leg_grounded: bool,
	wb_active: bool
) -> void:
	var streak_ratio: float = clampf(float(_rhythm_streak) / float(MAX_STREAK), 0.0, 1.0)
	var power_mult: float = 1.0 + MAX_RHYTHM_POWER_BONUS * streak_ratio

	if wb_active:
		torso.apply_central_impulse((cam_fwd * 8.5 + Vector3.UP * 4.5) * power_mult)
		shin.apply_central_impulse(cam_fwd * 12.0 * power_mult)
		return

	var has_support: bool = torso_grounded or leg_grounded or _coyote_timer > 0.0
	var scale_factor: float = 1.0 if has_support else 0.35
	var side_dir: Vector3 = cam_basis.x

	# Swing the Pisa third leg slightly outward & high forward to clear pyramid steps!
	var shin_imp: Vector3 = (
		cam_fwd * HEAVE_SHIN_FWD_IMPULSE
		+ Vector3.UP * HEAVE_SHIN_UP_IMPULSE
		+ side_dir * 4.5
	) * power_mult * scale_factor
	var foot_imp: Vector3 = (
		cam_fwd * HEAVE_FOOT_FWD_IMPULSE
		+ Vector3.UP * HEAVE_FOOT_UP_IMPULSE
		+ side_dir * 3.5
	) * power_mult * scale_factor
	var thigh_imp: Vector3 = (
		cam_fwd * HEAVE_THIGH_IMPULSE
		+ Vector3.UP * (HEAVE_THIGH_IMPULSE * 0.9)
	) * power_mult * scale_factor

	shin.apply_central_impulse(shin_imp)
	foot.apply_central_impulse(foot_imp)
	thigh.apply_central_impulse(thigh_imp)
	shin.apply_torque_impulse(Vector3.UP * 4.5 * scale_factor)

	# Counter-brace torso down & forward so the heavy leg doesn't yank you backward.
	if torso_grounded:
		torso.apply_central_impulse(Vector3.DOWN * 6.5 + cam_fwd * 3.5)


func _apply_step_drive(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	cam_fwd: Vector3,
	power_mult: float,
	torso_grounded: bool,
	leg_grounded: bool,
	wb_active: bool
) -> void:
	var has_support: bool = torso_grounded or leg_grounded or _coyote_timer > 0.0 or wb_active
	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var max_speed: float = STEP_MAX_HORIZ_SPEED * power_mult * (1.45 if wb_active else 1.0)

	if horiz_vel.length() < max_speed:
		var drive_mag: float = (STEP_DRIVE_FORCE if has_support else STEP_AIR_DRIVE_FORCE) * power_mult
		var drive_dir: Vector3 = (cam_fwd * 0.9 + Vector3.UP * 0.42).normalized()
		torso.apply_central_force(drive_dir * drive_mag)

	if torso_grounded and not wb_active:
		torso.apply_central_force(Vector3.UP * 11.0 * power_mult)

	if not wb_active and has_support:
		thigh.apply_central_force(cam_fwd * 28.0 * power_mult)
		if leg_grounded:
			shin.apply_central_force(Vector3.DOWN * 18.0)

	player.steer_torso_yaw(cam_fwd, 9.5)


func _apply_heave_hoist(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_basis: Basis,
	cam_fwd: Vector3,
	power_mult: float,
	torso_grounded: bool,
	leg_grounded: bool,
	streak_ratio: float
) -> void:
	var has_support: bool = torso_grounded or leg_grounded or _coyote_timer > 0.0
	var scale_factor: float = 1.0 if has_support else 0.35
	var torso_pos: Vector3 = torso.global_position
	var side_offset: Vector3 = cam_basis.x * 0.42

	var shin_target: Vector3 = torso_pos + cam_fwd * 1.05 + Vector3.UP * 0.25 + side_offset
	var foot_target: Vector3 = torso_pos + cam_fwd * 1.50 + Vector3.UP * 0.38 + side_offset * 1.15
	var thigh_target: Vector3 = torso_pos + cam_fwd * 0.45 + Vector3.UP * 0.05 + side_offset * 0.5

	var shin_force: Vector3 = (
		(shin_target - shin.global_position) * HEAVE_SHIN_STIFFNESS
		- shin.linear_velocity * HEAVE_SHIN_DAMPING
	).limit_length(HEAVE_SHIN_MAX_FORCE * power_mult) * scale_factor

	var foot_force: Vector3 = (
		(foot_target - foot.global_position) * HEAVE_FOOT_STIFFNESS
		- foot.linear_velocity * HEAVE_FOOT_DAMPING
	).limit_length(HEAVE_FOOT_MAX_FORCE * power_mult) * scale_factor

	var thigh_force: Vector3 = (
		(thigh_target - thigh.global_position) * 95.0
		- thigh.linear_velocity * 12.0
	).limit_length(HEAVE_THIGH_MAX_FORCE * power_mult) * scale_factor

	shin.apply_central_force(shin_force)
	foot.apply_central_force(foot_force)
	thigh.apply_central_force(thigh_force)

	player.update_tether(torso_pos, shin.global_position, clampf(0.35 + streak_ratio * 0.65, 0.0, 1.0))


func _build_hud_state(
	streak_ratio: float,
	power_mult: float,
	step_active: bool,
	heave_active: bool,
	is_bracing: bool,
	wb_active: bool
) -> Dictionary:
	var bar_title: String = "RHYTHM READY (A <-> D)"
	if _rhythm_streak >= MAX_STREAK:
		bar_title = "MAX RHYTHM! (%.2fx)" % power_mult
	elif _rhythm_streak > 0:
		bar_title = "RHYTHM x%d (%.2fx)" % [_rhythm_streak, power_mult]

	var status_text: String = ""
	if wb_active:
		status_text = "WHEELBARROW! Alternate A/D or W + [SPACE] TURBO!"
	elif _stumble_flash_timer > 0.0:
		status_text = "STUMBLED! Alternate A and D!"
	elif step_active:
		status_text = "STEPPING BODY!  -->  Next: [D] HEAVE LEG"
	elif heave_active:
		status_text = "HEAVING GIANT LEG!  -->  Next: [A] STEP BODY"
	elif _last_key == "A":
		status_text = "TORSO PLANTED!  Tap [D] to HEAVE GIANT LEG"
	elif _last_key == "D":
		status_text = "LEG READY!  Tap [A] to STEP BODY"
	else:
		status_text = "Tap [A] to STEP BODY, then [D] to HEAVE LEG!"

	return {
		"bar_title": bar_title,
		"bar_ratio": streak_ratio,
		"status_text": status_text,
		"is_bracing": is_bracing,
	}
