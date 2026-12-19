extends RefCounted

## Simple Scheme 10: Diablo Click-to-Climb (1-Button Mouse Only!)
## Click or hold LMB anywhere on the pyramid to drop a glowing golden waypoint
## beacon; your muscular Greek hero automatically marches, hops over steps,
## and periodically auto-heaves his giant third leg toward your cursor.

const MARCH_SPEED: float = 7.6
const WB_MARCH_SPEED: float = 13.0
const GROUND_ACCEL: float = 135.0
const AIR_ACCEL: float = 48.0
const STOP_ACCEL: float = 140.0

const ARRIVAL_RADIUS: float = 1.1
const ARRIVAL_HEIGHT_TOLERANCE: float = 1.8
const WAYPOINT_RAY_LENGTH: float = 220.0
const PYRAMID_LAYER_MASK: int = 1

const HOP_COOLDOWN_TIME: float = 0.55
const HOP_TORSO_IMPULSE: float = 25.0
const HOP_THIGH_IMPULSE: float = 15.0
const HOP_SHIN_IMPULSE: float = 18.0
const HOP_FOOT_IMPULSE: float = 12.0
const STUCK_SPEED_THRESHOLD: float = 1.3
const STUCK_HOP_TIME: float = 0.38

const AUTO_HEAVE_INTERVAL: float = 1.15
const HEAVE_THIGH_IMPULSE: float = 24.0
const HEAVE_SHIN_IMPULSE: float = 38.0
const HEAVE_FOOT_IMPULSE: float = 30.0
const LEG_TRAILING_DIST: float = 2.1
const LEG_TRAILING_TUG_FORCE: float = 34.0

const WB_TURBO_COOLDOWN_TIME: float = 1.35

var _lmb_held: bool = false
var _has_waypoint: bool = false
var _waypoint: Vector3 = Vector3.ZERO

var _hop_cooldown: float = 0.0
var _hop_flash_timer: float = 0.0
var _stuck_timer: float = 0.0

var _heave_timer: float = 0.0
var _heave_flash_timer: float = 0.0

var _wb_turbo_timer: float = 0.0
var _turbo_queued: bool = false


static func get_display_name() -> String:
	return "F10: Diablo Click-to-Climb (LMB Only)"


static func get_controls_help() -> String:
	return (
		"Click / Hold LMB Anywhere: Hero Auto-Climbs There!\n"
		+ "RMB Drag: Rotate Camera  |  Scroll: Zoom\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player:
		player.hide_tether()
		var cam_rig: Node3D = player.camera_rig
		if cam_rig != null:
			cam_rig.set_orbit_enabled(false)
			cam_rig.set_free_look_mode(false)


func deactivate(player: Node3D) -> void:
	_reset_state()
	if player:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_lmb_held = false
	_has_waypoint = false
	_waypoint = Vector3.ZERO
	_hop_cooldown = 0.0
	_hop_flash_timer = 0.0
	_stuck_timer = 0.0
	_heave_timer = 0.35
	_heave_flash_timer = 0.0
	_wb_turbo_timer = 0.0
	_turbo_queued = false


func handle_input(player: Node3D, event: InputEvent) -> void:
	if event.is_action_pressed("reset_player", false):
		_reset_state()
		if player:
			player.hide_tether()
		return

	if event.is_action_pressed("heave_leg", false):
		_turbo_queued = true
		return
	elif event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_turbo_queued = true
			return

	# Literally 1 mouse button (LMB) only — never bind RMB (global WoW camera).
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_lmb_held = true
				_update_waypoint_from_mouse(player, mb.position)
			else:
				_lmb_held = false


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

	# Keep updating golden waypoint continuously while LMB is held down.
	if _lmb_held:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_lmb_held = false
		else:
			var vp: Viewport = player.get_viewport()
			if vp != null:
				_update_waypoint_from_mouse(player, vp.get_mouse_position())

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	var turbo_requested: bool = _turbo_queued
	_turbo_queued = false

	player.keep_torso_upright(22.0)

	if not _has_waypoint:
		_step_idle(player, torso, cam_basis, torso_grounded, wb_active, turbo_requested, delta)
		player.hide_tether()
		return {
			"bar_title": "TURBO SURGE" if wb_active else "AUTO-HEAVE",
			"bar_ratio": (1.0 - _wb_turbo_timer / WB_TURBO_COOLDOWN_TIME) if wb_active else 1.0,
			"status_text": (
				"WHEELBARROW READY! CLICK [LMB] TO DRIVE | [SPACE] TURBO"
				if wb_active
				else "CLICK OR HOLD [LMB] ANYWHERE ON PYRAMID TO CLIMB!"
			),
			"is_bracing": false,
		}

	var to_wp: Vector3 = _waypoint - torso.global_position
	var flat_to_wp: Vector3 = Vector3(to_wp.x, 0.0, to_wp.z)
	var flat_dist: float = flat_to_wp.length()

	if not _lmb_held and flat_dist < ARRIVAL_RADIUS and absf(to_wp.y) < ARRIVAL_HEIGHT_TOLERANCE:
		_has_waypoint = false
		_stuck_timer = 0.0
		player.hide_tether()
		_step_idle(player, torso, cam_basis, torso_grounded, wb_active, turbo_requested, delta)
		return {
			"bar_title": "TURBO SURGE" if wb_active else "AUTO-HEAVE",
			"bar_ratio": 1.0,
			"status_text": "WAYPOINT REACHED! CLICK [LMB] HIGHER TO CLIMB!",
			"is_bracing": false,
		}

	var move_dir: Vector3 = _resolve_move_dir(flat_to_wp, cam_basis)
	player.steer_torso_yaw(move_dir, 9.5)
	player.set_torso_grip(
		0.35 if (torso_grounded or wb_active) else 0.25,
		0.45 if (torso_grounded or wb_active) else 0.2
	)

	# 1. Auto-March toward golden beacon.
	var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)
	var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	var target_speed: float = WB_MARCH_SPEED if wb_active else MARCH_SPEED
	var max_accel: float = GROUND_ACCEL if (torso_grounded or wb_active) else AIR_ACCEL
	var vel_error: Vector3 = move_dir * target_speed - horiz_vel
	var accel_vec: Vector3 = (vel_error * inv_dt).limit_length(max_accel)
	torso.apply_central_force(accel_vec * torso.mass)

	if torso_grounded and to_wp.y > 0.15:
		torso.apply_central_force(Vector3.UP * 14.0)

	# 2. Wheelbarrow auto-drive + SPACE turbo compatibility.
	if wb_active:
		player.drive_wheelbarrow(move_dir, false)
		if turbo_requested and _wb_turbo_timer <= 0.0:
			player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
			_wb_turbo_timer = WB_TURBO_COOLDOWN_TIME

	# 3. Auto-Hop over pyramid steps or when progress stalls.
	var forward_speed: float = horiz_vel.dot(move_dir)
	if torso_grounded and forward_speed < STUCK_SPEED_THRESHOLD:
		_stuck_timer += delta
	else:
		_stuck_timer = maxf(0.0, _stuck_timer - delta * 2.0)

	var step_ahead: bool = _detect_step_ahead(player, torso.global_position, move_dir)
	var climb_hop_needed: bool = torso_grounded and to_wp.y > 0.9 and flat_dist < 4.5
	if _hop_cooldown <= 0.0 and (step_ahead or _stuck_timer >= STUCK_HOP_TIME or climb_hop_needed):
		if torso_grounded or leg_grounded or wb_active:
			_perform_auto_hop(torso, thigh, shin, foot, move_dir, wb_active)
			_hop_cooldown = HOP_COOLDOWN_TIME
			_hop_flash_timer = 0.4
			_stuck_timer = 0.0

	# 4. Periodic Auto-Heave of giant third leg toward waypoint (when not in wheelbarrow).
	if not wb_active:
		_step_auto_leg_assist(torso, thigh, shin, foot, move_dir, torso_grounded, leg_grounded, delta)

	# 5. Glowing golden waypoint beacon & tether.
	player.update_tether(torso.global_position, _waypoint, 0.35)

	var bar_title: String = "TURBO SURGE" if wb_active else "AUTO-HEAVE"
	var bar_ratio: float = (
		1.0 - (_wb_turbo_timer / WB_TURBO_COOLDOWN_TIME)
		if wb_active
		else clampf(_heave_timer / AUTO_HEAVE_INTERVAL, 0.0, 1.0)
	)

	var status_text: String = "DIABLO CLIMBING (%.1fm) — HOLD [LMB] TO STEER" % flat_dist
	if wb_active:
		status_text = "WHEELBARROW AUTO-DRIVE! [SPACE] TURBO SURGE"
	elif _heave_flash_timer > 0.0:
		status_text = "HEROIC AUTO-HEAVE! MARCHING TO GOLDEN BEACON!"
	elif _hop_flash_timer > 0.0:
		status_text = "AUTO-HOPPING OVER PYRAMID STEP!"

	return {
		"bar_title": bar_title,
		"bar_ratio": clampf(bar_ratio, 0.0, 1.0),
		"status_text": status_text,
		"is_bracing": false,
	}


func _tick_timers(delta: float) -> void:
	if _hop_cooldown > 0.0:
		_hop_cooldown = maxf(0.0, _hop_cooldown - delta)
	if _hop_flash_timer > 0.0:
		_hop_flash_timer = maxf(0.0, _hop_flash_timer - delta)
	if _heave_flash_timer > 0.0:
		_heave_flash_timer = maxf(0.0, _heave_flash_timer - delta)
	if _wb_turbo_timer > 0.0:
		_wb_turbo_timer = maxf(0.0, _wb_turbo_timer - delta)


func _update_waypoint_from_mouse(player: Node3D, mouse_pos: Vector2) -> void:
	if player == null:
		return
	var cam: Camera3D = player.camera
	if cam == null:
		return
	var world: World3D = player.get_world_3d()
	if world == null:
		return

	var ray_origin: Vector3 = cam.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(mouse_pos)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * WAYPOINT_RAY_LENGTH,
		PYRAMID_LAYER_MASK
	)
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var hit_pos: Vector3 = hit["position"] as Vector3
		_waypoint = hit_pos + Vector3.UP * 0.12
		_has_waypoint = true


func _step_idle(
	player: Node3D,
	torso: RigidBody3D,
	cam_basis: Basis,
	torso_grounded: bool,
	wb_active: bool,
	turbo_requested: bool,
	delta: float
) -> void:
	player.set_torso_grip(2.6 if torso_grounded else 0.3, 5.5 if torso_grounded else 0.35)
	if torso_grounded and not wb_active:
		var inv_dt: float = 1.0 / clampf(delta, 0.008, 0.05)
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		var stop_accel: Vector3 = (-horiz_vel * inv_dt).limit_length(STOP_ACCEL)
		torso.apply_central_force(stop_accel * torso.mass)
	if wb_active:
		player.drive_wheelbarrow(Vector3.ZERO, true)
		if turbo_requested and _wb_turbo_timer <= 0.0:
			var forward_flat: Vector3 = -cam_basis.z
			forward_flat.y = 0.0
			if forward_flat.length_squared() > 0.001:
				forward_flat = forward_flat.normalized()
			player.trigger_wheelbarrow_turbo(forward_flat, cam_basis)
			_wb_turbo_timer = WB_TURBO_COOLDOWN_TIME


func _resolve_move_dir(flat_to_wp: Vector3, cam_basis: Basis) -> Vector3:
	if flat_to_wp.length_squared() > 0.0025:
		return flat_to_wp.normalized()
	var fallback: Vector3 = -cam_basis.z
	fallback.y = 0.0
	if fallback.length_squared() > 0.001:
		return fallback.normalized()
	return Vector3.FORWARD


func _detect_step_ahead(player: Node3D, torso_pos: Vector3, move_dir: Vector3) -> bool:
	var world: World3D = player.get_world_3d()
	if world == null:
		return false
	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	for height_offset: float in [-0.2, 0.25]:
		var probe_start: Vector3 = torso_pos + Vector3.UP * height_offset
		var probe_end: Vector3 = probe_start + move_dir * 1.35
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			probe_start,
			probe_end,
			PYRAMID_LAYER_MASK
		)
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			var hit_normal: Vector3 = hit["normal"] as Vector3
			if hit_normal.y < 0.65:
				return true
	return false


func _perform_auto_hop(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	wb_active: bool
) -> void:
	if torso.linear_velocity.y < 0.0:
		torso.linear_velocity.y = 0.0
	if thigh.linear_velocity.y < 0.0:
		thigh.linear_velocity.y = 0.0

	torso.apply_central_impulse(Vector3.UP * HOP_TORSO_IMPULSE + move_dir * 4.5)
	thigh.apply_central_impulse(Vector3.UP * HOP_THIGH_IMPULSE + move_dir * 3.0)

	if not wb_active:
		if shin.linear_velocity.y < 0.0:
			shin.linear_velocity.y = 0.0
		if foot.linear_velocity.y < 0.0:
			foot.linear_velocity.y = 0.0
		shin.apply_central_impulse(Vector3.UP * HOP_SHIN_IMPULSE + move_dir * 4.0)
		foot.apply_central_impulse(Vector3.UP * HOP_FOOT_IMPULSE + move_dir * 3.0)


func _step_auto_leg_assist(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	torso_grounded: bool,
	leg_grounded: bool,
	delta: float
) -> void:
	_heave_timer += delta
	if _heave_timer >= AUTO_HEAVE_INTERVAL:
		_heave_timer = 0.0
		_heave_flash_timer = 0.35
		var heave_dir: Vector3 = (move_dir * 0.85 + Vector3.UP * 0.75).normalized()
		for leg_body: RigidBody3D in [thigh, shin, foot]:
			if leg_body.linear_velocity.y < 0.0:
				leg_body.linear_velocity.y = 0.0
		thigh.apply_central_impulse(heave_dir * HEAVE_THIGH_IMPULSE)
		shin.apply_central_impulse(heave_dir * HEAVE_SHIN_IMPULSE)
		foot.apply_central_impulse(heave_dir * HEAVE_FOOT_IMPULSE)
		return

	# Keep the heavy cast from snagging behind steps while marching.
	var to_torso: Vector3 = torso.global_position - shin.global_position
	if torso_grounded and to_torso.length() > LEG_TRAILING_DIST:
		var tug_dir: Vector3 = (to_torso + Vector3.UP * 0.45).normalized()
		shin.apply_central_force(tug_dir * LEG_TRAILING_TUG_FORCE)
	elif leg_grounded and shin.global_position.y > torso.global_position.y + 0.35:
		var leg_ahead: Vector3 = shin.global_position - torso.global_position
		if leg_ahead.dot(move_dir) > 0.4:
			torso.apply_central_force(leg_ahead.normalized() * 34.0)
