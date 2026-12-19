extends RefCounted

## F8: Spider-Man (1-Button Web-Zip)
## Ultra-simple 2-input arcade climbing: WASD Run + Hold LMB Anywhere on the
## Pyramid to Web-Zip up! Releasing LMB mid-zip preserves full sling momentum.
## Global WoW camera rule: RMB Drag rotates camera (never bound here).

const MAX_WEB_RANGE: float = 18.0
const MIN_WEB_RANGE: float = 1.2
const WEB_BREAK_RANGE: float = 25.0
const RAYCAST_DIST: float = 64.0

const TORSO_ZIP_GAIN: float = 26.0
const TORSO_MAX_ZIP_FORCE: float = 175.0
const TORSO_GRAVITY_CANCEL: float = 46.8

const SHIN_ZIP_GAIN: float = 32.0
const SHIN_MAX_ZIP_FORCE: float = 285.0
const SHIN_GRAVITY_CANCEL: float = 115.2

const FOOT_ZIP_GAIN: float = 24.0
const FOOT_MAX_ZIP_FORCE: float = 195.0
const FOOT_GRAVITY_CANCEL: float = 72.0

const THIGH_ZIP_GAIN: float = 16.0
const THIGH_MAX_ZIP_FORCE: float = 120.0
const THIGH_GRAVITY_CANCEL: float = 80.0

const ZIP_POP_COOLDOWN: float = 0.22
const SWING_CARVE_SPEED: float = 4.2

const RUN_SPEED: float = 8.4
const WHEELBARROW_SPEED: float = 14.5
const GROUND_ACCEL: float = 155.0
const AIR_ACCEL: float = 64.0
const STOP_ACCEL: float = 185.0

const LEG_DRAG_START_DIST: float = 1.25
const LEG_DRAG_MAX_FORCE: float = 58.0
const FOOT_SKIM_FORCE: float = 18.0

const COYOTE_TIME: float = 0.15
const JUMP_BUFFER_TIME: float = 0.12
const JUMP_COOLDOWN: float = 0.20
const WB_TURBO_COOLDOWN: float = 1.25

const MOVE_FRICTION: float = 0.22
const MOVE_DAMP: float = 0.35
const IDLE_FRICTION: float = 3.0
const IDLE_DAMP: float = 7.5
const AIR_FRICTION: float = 0.18
const AIR_DAMP: float = 0.14

var _web_active: bool = false
var _web_anchor: Vector3 = Vector3.ZERO
var _web_normal: Vector3 = Vector3.UP
var _web_initial_dist: float = 6.0
var _web_tension: float = 0.0
var _zip_pop_cooldown: float = 0.0

var _has_preview: bool = false
var _preview_anchor: Vector3 = Vector3.ZERO

var _sling_momentum_timer: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _wb_turbo_timer: float = 0.0


static func get_display_name() -> String:
	return "F8: Spider-Man Web-Zip (WASD + LMB)"


static func get_controls_help() -> String:
	return (
		"Point & Hold LMB on Pyramid: Zip-Swing Up!\n"
		+ "WASD: Run  |  SPACE: Hop  |  RMB Drag: Camera\n"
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
		player.hide_tether()
		player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)


func deactivate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_web_active = false
	_web_anchor = Vector3.ZERO
	_web_normal = Vector3.UP
	_web_initial_dist = 6.0
	_web_tension = 0.0
	_zip_pop_cooldown = 0.0
	_has_preview = false
	_preview_anchor = Vector3.ZERO
	_sling_momentum_timer = 0.0
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_jump_cooldown = 0.0
	_wb_turbo_timer = 0.0


func handle_input(player: Node3D, event: InputEvent) -> void:
	if player == null:
		return

	# Only bind LMB for Web-Zip and SPACE for Hop/Vault; never bind RMB.
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_try_attach_web(player, mb.position)
			else:
				_release_web(player)
	elif event.is_action_pressed("heave_leg", false):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_jump_buffer_timer = JUMP_BUFFER_TIME
	elif event.is_action_pressed("reset_player", false):
		_reset_state()
		player.hide_tether()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _zip_pop_cooldown > 0.0:
		_zip_pop_cooldown = maxf(0.0, _zip_pop_cooldown - delta)
	if _sling_momentum_timer > 0.0:
		_sling_momentum_timer = maxf(0.0, _sling_momentum_timer - delta)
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

	var cam_basis: Basis = Basis.IDENTITY
	if cam_rig != null and cam_rig.has_method("get_flat_basis"):
		cam_basis = cam_rig.get_flat_basis()

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if _jump_cooldown <= 0.0 and (torso_grounded or wb_active or (leg_grounded and absf(torso.linear_velocity.y) < 1.0)):
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	raw_move.y = 0.0
	var move_dir: Vector3 = raw_move.normalized() if raw_move.length_squared() > 0.001 else Vector3.ZERO

	# Reconcile LMB hold state in case UI absorbed a release event.
	if _web_active and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_release_web(player)

	# 1. Active Web-Zip or Crisp WASD Run.
	if _web_active:
		_step_web_zip(player, torso, thigh, shin, foot, move_dir, wb_active)
	else:
		_step_run_and_air(player, torso, shin, foot, move_dir, delta, torso_grounded, wb_active)
		_update_aim_preview(player, cam_basis)

	if wb_active:
		player.drive_wheelbarrow(move_dir, false)

	# 2. SPACE: Hero Hop, Web-Release Vault Boost, or Wheelbarrow Turbo.
	_step_jump_or_vault(player, torso, thigh, shin, foot, move_dir, cam_basis, wb_active)

	player.keep_torso_upright(19.5 if _web_active else 23.0)

	return _build_hud_state(torso, torso_grounded, wb_active)


func _try_attach_web(player: Node3D, screen_pos: Vector2) -> void:
	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var result: Dictionary = _find_web_anchor(player, screen_pos, cam_basis, true)
	if not bool(result.get("found", false)):
		return

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	var anchor_pos: Vector3 = result.get("pos", Vector3.ZERO)
	var anchor_norm: Vector3 = result.get("normal", Vector3.UP)

	_web_active = true
	_web_anchor = anchor_pos
	_web_normal = anchor_norm
	_web_initial_dist = maxf(torso.global_position.distance_to(anchor_pos), 2.0)
	_web_tension = 0.45
	_sling_momentum_timer = 0.0
	_has_preview = false

	# Punchy initial THWIP takeoff impulse so the zip immediately clears ledges.
	if _zip_pop_cooldown <= 0.0:
		_zip_pop_cooldown = ZIP_POP_COOLDOWN
		var to_anchor: Vector3 = anchor_pos - torso.global_position
		var dir_to_anchor: Vector3 = to_anchor.normalized() if to_anchor.length_squared() > 0.001 else Vector3.UP
		var pop_dir: Vector3 = (dir_to_anchor * 0.72 + Vector3.UP * 0.68).normalized()

		if torso.linear_velocity.dot(pop_dir) < 9.5:
			torso.apply_central_impulse(pop_dir * 11.5)
		if not player.is_wheelbarrow_active():
			if thigh.linear_velocity.dot(pop_dir) < 8.5:
				thigh.apply_central_impulse(pop_dir * 13.0)
			if shin.linear_velocity.dot(pop_dir) < 8.5:
				shin.apply_central_impulse(pop_dir * 19.5)
			if foot.linear_velocity.dot(pop_dir) < 8.5:
				foot.apply_central_impulse(pop_dir * 12.5)


func _release_web(player: Node3D) -> void:
	if not _web_active:
		return
	_web_active = false
	_web_tension = 0.0
	_sling_momentum_timer = 0.85
	if player != null:
		player.hide_tether()
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)


func _step_web_zip(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	wb_active: bool
) -> void:
	var torso_pos: Vector3 = torso.global_position
	var to_anchor: Vector3 = _web_anchor - torso_pos
	var dist: float = to_anchor.length()

	if dist > WEB_BREAK_RANGE:
		_release_web(player)
		return

	# Low air drag during web-zip so speed builds cleanly and transfers on release.
	player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	var dir_to_anchor: Vector3 = to_anchor / maxf(dist, 0.001)
	var desired_vel: Vector3 = Vector3.ZERO

	if dist > 2.4:
		var arc_ratio: float = clampf((dist - 1.8) / maxf(_web_initial_dist, 4.0), 0.0, 1.0)
		var arc_up: float = clampf(0.28 + arc_ratio * 0.34, 0.18, 0.60)
		var zip_dir: Vector3 = (dir_to_anchor + Vector3.UP * arc_up).normalized()
		var zip_speed: float = lerpf(11.5, 16.5, clampf(dist / 12.0, 0.0, 1.0))
		desired_vel = zip_dir * zip_speed + move_dir * SWING_CARVE_SPEED

		var raw_torso_force: Vector3 = (desired_vel - torso.linear_velocity) * TORSO_ZIP_GAIN + Vector3.UP * TORSO_GRAVITY_CANCEL
		var torso_force: Vector3 = raw_torso_force.limit_length(TORSO_MAX_ZIP_FORCE)
		torso.apply_central_force(torso_force)
		_web_tension = clampf(torso_force.length() / TORSO_MAX_ZIP_FORCE, 0.2, 1.0)
	else:
		# Smoothly crest onto the stone lip / perch right above the anchor.
		var perch_target: Vector3 = _web_anchor + Vector3.UP * 0.85 + _web_normal * 0.25
		var perch_disp: Vector3 = perch_target - torso_pos
		desired_vel = (perch_disp * 4.5 + move_dir * 4.8).limit_length(8.5)
		var raw_perch_force: Vector3 = (desired_vel - torso.linear_velocity) * 22.0 + Vector3.UP * TORSO_GRAVITY_CANCEL
		var perch_force: Vector3 = raw_perch_force.limit_length(140.0)
		torso.apply_central_force(perch_force)
		_web_tension = clampf(perch_force.length() / 140.0, 0.15, 0.75)

	# Lift & arc the giant third leg cleanly alongside the torso so it clears steps
	# and carries matched momentum when releasing LMB mid-zip.
	if not wb_active:
		var leg_arc_lift: float = clampf((dist - 1.5) / 10.0, 0.0, 1.0) * 0.35
		var shin_target: Vector3 = (
			_web_anchor + Vector3.UP * 0.45
			if dist <= 2.4
			else torso_pos + Vector3.DOWN * 0.22 + dir_to_anchor * 0.55 + Vector3.UP * leg_arc_lift
		)
		var shin_err: Vector3 = shin_target - shin.global_position
		var shin_desired_vel: Vector3 = desired_vel + shin_err * 5.2
		var shin_force: Vector3 = (
			(shin_desired_vel - shin.linear_velocity) * SHIN_ZIP_GAIN + Vector3.UP * SHIN_GRAVITY_CANCEL
		).limit_length(SHIN_MAX_ZIP_FORCE)
		shin.apply_central_force(shin_force)

		var foot_target: Vector3 = shin_target + dir_to_anchor * 0.48 + Vector3.UP * 0.22
		var foot_err: Vector3 = foot_target - foot.global_position
		var foot_desired_vel: Vector3 = desired_vel + foot_err * 5.5
		var foot_force: Vector3 = (
			(foot_desired_vel - foot.linear_velocity) * FOOT_ZIP_GAIN + Vector3.UP * FOOT_GRAVITY_CANCEL
		).limit_length(FOOT_MAX_ZIP_FORCE)
		foot.apply_central_force(foot_force)

		var thigh_force: Vector3 = (
			(desired_vel - thigh.linear_velocity) * THIGH_ZIP_GAIN + Vector3.UP * THIGH_GRAVITY_CANCEL
		).limit_length(THIGH_MAX_ZIP_FORCE)
		thigh.apply_central_force(thigh_force)

	var flat_to_anchor: Vector3 = Vector3(to_anchor.x, 0.0, to_anchor.z)
	if flat_to_anchor.length_squared() > 0.02:
		player.steer_torso_yaw(flat_to_anchor.normalized(), 9.5)

	player.update_tether(torso_pos + Vector3.UP * 0.18, _web_anchor, _web_tension)


func _step_run_and_air(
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
	var preserve_sling: bool = (_sling_momentum_timer > 0.0) and not torso_grounded and not wb_active

	if preserve_sling:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)
	elif torso_grounded or wb_active:
		if has_move:
			player.set_torso_grip(MOVE_FRICTION, MOVE_DAMP)
		else:
			player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)
	else:
		player.set_torso_grip(AIR_FRICTION, AIR_DAMP)

	if has_move:
		player.steer_torso_yaw(move_dir, 11.0)

	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)

	if has_move:
		var target_speed: float = WHEELBARROW_SPEED if wb_active else RUN_SPEED
		var max_accel: float = GROUND_ACCEL if (torso_grounded or wb_active) else AIR_ACCEL
		var desired_vel: Vector3 = move_dir * target_speed

		# Preserve glorious horizontal speed during a high-speed post-web sling.
		if preserve_sling and horiz_vel.length() > target_speed:
			var vel_dir: Vector3 = horiz_vel.normalized()
			if vel_dir.dot(move_dir) > 0.25:
				desired_vel = move_dir * horiz_vel.length()

		var vel_error: Vector3 = desired_vel - horiz_vel
		var accel_vec: Vector3 = (vel_error * inv_dt).limit_length(max_accel)
		torso.apply_central_force(accel_vec * torso.mass)

		if torso_grounded and not wb_active:
			torso.apply_central_force(Vector3.UP * 11.0)

		if not wb_active:
			_apply_leg_drag_assist(torso, shin, foot, move_dir)
	elif torso_grounded and not wb_active and _jump_cooldown <= 0.0 and not preserve_sling:
		var stop_accel: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
		torso.apply_central_force(stop_accel * torso.mass)

	# Keep the heavy third leg from yanking the torso backward mid-flight right after LMB release.
	if preserve_sling and _sling_momentum_timer > 0.35:
		var to_torso: Vector3 = torso.global_position - shin.global_position
		if to_torso.length() > 1.3:
			var follow_force: Vector3 = (to_torso.normalized() * 38.0 + Vector3.UP * 44.0).limit_length(62.0)
			shin.apply_central_force(follow_force)
			foot.apply_central_force(Vector3.UP * 28.0)


func _apply_leg_drag_assist(
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3
) -> void:
	var to_torso: Vector3 = torso.global_position - shin.global_position
	var dist: float = to_torso.length()
	if dist > LEG_DRAG_START_DIST:
		var tug_strength: float = clampf((dist - LEG_DRAG_START_DIST) * 34.0, 0.0, LEG_DRAG_MAX_FORCE)
		var tug_dir: Vector3 = (to_torso + move_dir * 0.25 + Vector3.UP * 0.58).normalized()
		shin.apply_central_force(tug_dir * tug_strength)
		foot.apply_central_force(Vector3.UP * FOOT_SKIM_FORCE + move_dir * 9.0)


func _step_jump_or_vault(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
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

	# Pressing SPACE mid-zip executes a Spider-Man Web-Release Vault Boost!
	if _web_active:
		var to_anchor: Vector3 = _web_anchor - torso.global_position
		var fwd: Vector3 = Vector3(to_anchor.x, 0.0, to_anchor.z)
		var vault_dir: Vector3 = fwd.normalized() if fwd.length_squared() > 0.01 else (-cam_basis.z).normalized()
		_release_web(player)
		for body: RigidBody3D in [torso, thigh, shin, foot]:
			if body.linear_velocity.y < 0.0:
				body.linear_velocity.y = 0.0
		torso.apply_central_impulse(Vector3.UP * 20.0 + vault_dir * 9.0)
		thigh.apply_central_impulse(Vector3.UP * 14.0 + vault_dir * 6.0)
		shin.apply_central_impulse(Vector3.UP * 16.0 + vault_dir * 7.0)
		foot.apply_central_impulse(Vector3.UP * 11.0 + vault_dir * 5.0)
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_jump_cooldown = JUMP_COOLDOWN
		return

	if _coyote_timer > 0.0:
		for body: RigidBody3D in [torso, thigh, shin, foot]:
			if body.linear_velocity.y < 0.0:
				body.linear_velocity.y = 0.0
		torso.apply_central_impulse(Vector3.UP * 29.0 + move_dir * 5.0)
		thigh.apply_central_impulse(Vector3.UP * 19.0 + move_dir * 3.5)
		shin.apply_central_impulse(Vector3.UP * 13.0 + move_dir * 2.5)
		foot.apply_central_impulse(Vector3.UP * 7.5 + move_dir * 2.0)
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_jump_cooldown = JUMP_COOLDOWN


func _update_aim_preview(player: Node3D, cam_basis: Basis) -> void:
	player.hide_tether()
	var vp: Viewport = player.get_viewport()
	if vp == null:
		_has_preview = false
		return

	var res: Dictionary = _find_web_anchor(player, vp.get_mouse_position(), cam_basis, false)
	_has_preview = bool(res.get("found", false))
	if _has_preview:
		_preview_anchor = res.get("pos", Vector3.ZERO)
		if player.grab_target_marker != null:
			player.grab_target_marker.global_position = _preview_anchor
			player.grab_target_marker.visible = true


func _find_web_anchor(
	player: Node3D,
	screen_pos: Vector2,
	cam_basis: Basis,
	full_scan: bool
) -> Dictionary:
	var cam: Camera3D = player.camera
	var world: World3D = player.get_world_3d()
	if cam == null or world == null:
		return {"found": false}

	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var torso_pos: Vector3 = player.torso.global_position
	var ray_origin: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(screen_pos)

	# 1. Direct cursor raycast against World layer 1 (pyramid stone, ramps, boulders).
	var direct_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * RAYCAST_DIST,
		1
	)
	var direct_hit: Dictionary = space_state.intersect_ray(direct_query)

	var horiz_aim: Vector3 = Vector3(-cam_basis.z.x, 0.0, -cam_basis.z.z)
	if horiz_aim.length_squared() > 0.001:
		horiz_aim = horiz_aim.normalized()
	else:
		horiz_aim = Vector3.FORWARD
	var ray_flat: Vector3 = Vector3(ray_dir.x, 0.0, ray_dir.z)
	if ray_flat.length_squared() > 0.01:
		horiz_aim = (ray_flat.normalized() * 0.72 + horiz_aim * 0.28).normalized()

	if not direct_hit.is_empty():
		var hit_pos: Vector3 = direct_hit.get("position", Vector3.ZERO)
		var hit_norm: Vector3 = direct_hit.get("normal", Vector3.UP)
		var dist: float = hit_pos.distance_to(torso_pos)
		if dist >= MIN_WEB_RANGE and dist <= MAX_WEB_RANGE:
			return {
				"found": true,
				"pos": hit_pos,
				"normal": hit_norm,
				"snapped": false,
			}
		# Clicked pyramid stone farther than 18m: bias uphill snap toward the clicked point.
		var to_far: Vector3 = Vector3(hit_pos.x - torso_pos.x, 0.0, hit_pos.z - torso_pos.z)
		if to_far.length_squared() > 0.01:
			horiz_aim = to_far.normalized()

	# 2. Sky-click or out-of-range fallback: snap to nearest forward uphill surface ahead.
	return _snap_forward_uphill(space_state, torso_pos, horiz_aim, cam_basis.x, full_scan)


func _snap_forward_uphill(
	space_state: PhysicsDirectSpaceState3D,
	torso_pos: Vector3,
	horiz_aim: Vector3,
	right_dir: Vector3,
	full_scan: bool
) -> Dictionary:
	var best_score: float = -99999.0
	var best_pos: Vector3 = Vector3.ZERO
	var best_norm: Vector3 = Vector3.UP
	var found: bool = false

	var probe_origin: Vector3 = torso_pos + Vector3.UP * 0.85
	var yaw_angles: Array[float] = [-10.0, 0.0, 10.0]
	var pitch_angles: Array[float] = [22.0, 8.0]
	var forward_dists: Array[float] = [6.5, 12.0]
	var lateral_offsets: Array[float] = [0.0]
	if full_scan:
		yaw_angles = [-20.0, -10.0, 0.0, 10.0, 20.0]
		pitch_angles = [30.0, 18.0, 8.0, -4.0]
		forward_dists = [5.5, 9.0, 12.5, 16.0]
		lateral_offsets = [0.0, -2.4, 2.4]

	for yaw_deg: float in yaw_angles:
		var yaw_basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw_deg))
		var yawed_dir: Vector3 = (yaw_basis * horiz_aim).normalized()
		var side_raw: Vector3 = yawed_dir.cross(Vector3.UP)
		var side_axis: Vector3 = side_raw.normalized() if side_raw.length_squared() > 0.001 else Vector3.RIGHT
		for pitch_deg: float in pitch_angles:
			var ray_d: Vector3 = (Basis(side_axis, deg_to_rad(pitch_deg)) * yawed_dir).normalized()
			var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
				probe_origin,
				probe_origin + ray_d * MAX_WEB_RANGE,
				1
			)
			var h: Dictionary = space_state.intersect_ray(q)
			if not h.is_empty():
				var cand_pos: Vector3 = h.get("position", Vector3.ZERO)
				var dist: float = cand_pos.distance_to(torso_pos)
				if dist >= 2.0 and dist <= MAX_WEB_RANGE:
					var score: float = _score_uphill_anchor(torso_pos, cand_pos, dist, horiz_aim)
					if score > best_score:
						best_score = score
						best_pos = cand_pos
						best_norm = h.get("normal", Vector3.UP)
						found = true

	# Downward terrace drops ahead so steep slopes / steps above torso are always found.
	for fwd_d: float in forward_dists:
		for lat_d: float in lateral_offsets:
			var top_pt: Vector3 = torso_pos + horiz_aim * fwd_d + right_dir * lat_d + Vector3.UP * 14.0
			var drop_q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
				top_pt,
				top_pt + Vector3.DOWN * 22.0,
				1
			)
			var drop_h: Dictionary = space_state.intersect_ray(drop_q)
			if not drop_h.is_empty():
				var cand_pos: Vector3 = drop_h.get("position", Vector3.ZERO)
				var dist: float = cand_pos.distance_to(torso_pos)
				if dist >= 2.0 and dist <= MAX_WEB_RANGE:
					var score: float = _score_uphill_anchor(torso_pos, cand_pos, dist, horiz_aim)
					if score > best_score:
						best_score = score
						best_pos = cand_pos
						best_norm = drop_h.get("normal", Vector3.UP)
						found = true

	return {
		"found": found,
		"pos": best_pos,
		"normal": best_norm,
		"snapped": true,
	}


func _score_uphill_anchor(
	torso_pos: Vector3,
	cand_pos: Vector3,
	dist: float,
	horiz_aim: Vector3
) -> float:
	var delta_vec: Vector3 = cand_pos - torso_pos
	var height_gain: float = delta_vec.y
	var flat_delta: Vector3 = Vector3(delta_vec.x, 0.0, delta_vec.z)
	var align: float = flat_delta.normalized().dot(horiz_aim) if flat_delta.length_squared() > 0.01 else 0.0

	var score: float = align * 8.0
	if height_gain > 0.2:
		score += 10.0 + minf(height_gain * 2.4, 18.0)
	else:
		score += height_gain * 4.0

	# Favor crisp 6m-14m web swings; avoid tiny 2m grabs when snapping sky.
	if dist >= 5.5 and dist <= 14.5:
		score += 4.5
	elif dist < 3.5:
		score -= 4.0

	return score


func _build_hud_state(torso: RigidBody3D, torso_grounded: bool, wb_active: bool) -> Dictionary:
	if _web_active:
		var speed_ratio: float = clampf(torso.linear_velocity.length() / 15.0, 0.2, 1.0)
		return {
			"bar_title": "WEB ZIP",
			"bar_ratio": maxf(_web_tension, speed_ratio),
			"status_text": "WEB-ZIPPING UP! Release LMB to Sling!",
			"is_bracing": false,
		}

	if wb_active:
		var turbo_ratio: float = clampf(1.0 - (_wb_turbo_timer / WB_TURBO_COOLDOWN), 0.0, 1.0)
		return {
			"bar_title": "TURBO",
			"bar_ratio": turbo_ratio,
			"status_text": "WHEELBARROW + LMB WEB-ZIP READY!",
			"is_bracing": false,
		}

	if not torso_grounded and torso.linear_velocity.length() > 5.0:
		return {
			"bar_title": "SLING",
			"bar_ratio": clampf(torso.linear_velocity.length() / 16.0, 0.0, 1.0),
			"status_text": "GLORIOUS MOMENTUM! Click LMB to Chain Swing!",
			"is_bracing": false,
		}

	return {
		"bar_title": "WEB READY",
		"bar_ratio": 1.0 if _has_preview else 0.4,
		"status_text": "Point & Hold LMB on Pyramid to Web-Zip Up!",
		"is_bracing": false,
	}
