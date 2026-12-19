extends RefCounted

## F1: Getting Over It (Pure Mouse Lever)
## Ultra-simple 1-input control inspired by Getting Over It with Bennett Foddy:
## moving the mouse directly orbits your giant third leg in a smooth 3D arc around
## your hero. Pushing down against stone with the leg vaults your torso up & uphill!
## Never binds RMB (global WoW camera orbit).

const LEVER_REACH: float = 3.2
const MOUSE_NORM_RATIO: float = 0.35
const MOUSE_SMOOTH_SPEED: float = 20.0
const INWARD_ARC_DEPTH: float = 1.1
const UPHILL_SLOPE_BIAS: float = 0.45

const FOOT_SPRING_K: float = 215.0
const FOOT_DAMPING: float = 22.0
const FOOT_MAX_FORCE: float = 345.0

const SHIN_SPRING_K: float = 175.0
const SHIN_DAMPING: float = 19.0
const SHIN_MAX_FORCE: float = 315.0

const THIGH_HOIST_ASSIST: float = 68.0
const LMB_DRIVE_BOOST: float = 1.32

const VAULT_MIN_DOWN_PUSH: float = 28.0
const VAULT_MAX_FORCE_BASE: float = 165.0
const VAULT_MAX_FORCE_LMB: float = 295.0
const VAULT_MAX_UP_SPEED: float = 7.4

const GRIP_IDLE_FRICTION: float = 2.4
const GRIP_IDLE_DAMP: float = 4.6
const GRIP_VAULT_FRICTION: float = 0.35
const GRIP_VAULT_DAMP: float = 0.45
const GRIP_AIR_FRICTION: float = 0.25
const GRIP_AIR_DAMP: float = 0.25

const WB_CRAWL_FORCE: float = 128.0
const WB_MAX_SPEED: float = 11.2
const WB_TURBO_COOLDOWN: float = 1.35

var _mouse_rel: Vector2 = Vector2(0.0, 0.25)
var _smoothed_rel: Vector2 = Vector2(0.0, 0.25)
var _wb_turbo_cooldown: float = 0.0
var _wb_turbo_queued: bool = false


static func get_display_name() -> String:
	return "F1: Getting Over It (Mouse Lever)"


static func get_controls_help() -> String:
	return (
		"Move Mouse: Swing Giant Leg (Push down to vault!)\n"
		+ "Hold LMB: Extra Power Push  |  RMB Drag: Camera\n"
		+ "F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_mouse_rel = Vector2(0.0, 0.25)
	_smoothed_rel = Vector2(0.0, 0.25)
	_wb_turbo_cooldown = 0.0
	_wb_turbo_queued = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if player == null:
		return
	if player.camera_rig != null:
		var cam_rig: Node3D = player.camera_rig
		if cam_rig.has_method("set_orbit_enabled"):
			cam_rig.set_orbit_enabled(true)
		if cam_rig.has_method("set_free_look_mode"):
			cam_rig.set_free_look_mode(false)
	player.hide_tether()
	player.set_torso_grip(GRIP_IDLE_FRICTION, GRIP_IDLE_DAMP)


func deactivate(player: Node3D) -> void:
	_wb_turbo_queued = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player == null:
		return
	player.hide_tether()
	player.set_torso_grip(0.75, 0.9)


func handle_input(_player: Node3D, event: InputEvent) -> void:
	# Only listen for Space/heave_leg to trigger Wheelbarrow Turbo when docked.
	# Never bind RMB (reserved globally for WoW camera orbit).
	if event.is_action_pressed("heave_leg", false):
		_wb_turbo_queued = true
	elif event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_wb_turbo_queued = true


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _wb_turbo_cooldown > 0.0:
		_wb_turbo_cooldown = maxf(0.0, _wb_turbo_cooldown - delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	var cam_basis: Basis = Basis.IDENTITY
	if player.camera_rig != null and player.camera_rig.has_method("get_flat_basis"):
		cam_basis = player.camera_rig.get_flat_basis()

	var wb_active: bool = player.is_wheelbarrow_active()
	if wb_active:
		return _step_wheelbarrow_mode(player, torso, cam_basis)

	_wb_turbo_queued = false

	# 1. Sample normalized cursor offset inside a unit circle (hold freeze while RMB orbits camera).
	var rmb_held: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if not rmb_held:
		_update_mouse_rel(player)
	_smoothed_rel = _smoothed_rel.lerp(_mouse_rel, clampf(delta * MOUSE_SMOOTH_SPEED, 0.0, 1.0))

	# 2. Map 2D screen circle -> 3D lever target arc around torso.
	var torso_pos: Vector3 = torso.global_position
	var lever_target: Vector3 = _compute_lever_target(torso_pos, cam_basis, _smoothed_rel)

	# 3. Drive BrokenShin & GiantFoot toward lever target with PD spring.
	var lmb_held: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var drive_mult: float = LMB_DRIVE_BOOST if lmb_held else 1.0

	var foot_disp: Vector3 = lever_target - foot.global_position
	var foot_force: Vector3 = (
		foot_disp * (FOOT_SPRING_K * drive_mult)
		- foot.linear_velocity * FOOT_DAMPING
	).limit_length(FOOT_MAX_FORCE * drive_mult)

	var shin_target: Vector3 = torso_pos.lerp(lever_target, 0.58)
	var shin_disp: Vector3 = shin_target - shin.global_position
	var shin_force: Vector3 = (
		shin_disp * (SHIN_SPRING_K * drive_mult)
		- shin.linear_velocity * SHIN_DAMPING
	).limit_length(SHIN_MAX_FORCE * drive_mult)

	foot.apply_central_force(foot_force)
	shin.apply_central_force(shin_force)

	# Light thigh assist when hoisting the heavy leg upward onto a higher pyramid step.
	var up_aim: float = clampf(-_smoothed_rel.y, 0.0, 1.0)
	if up_aim > 0.15:
		var hoist_vec: Vector3 = (Vector3.UP - cam_basis.z * 0.4).normalized()
		thigh.apply_central_force(hoist_vec * (THIGH_HOIST_ASSIST * up_aim * drive_mult))

	# 4. Bennett Foddy Push-Off: grounded leg pushing down/inward vaults torso UP & FORWARD!
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var leg_contact: Vector3 = player.get_leg_ground_contact()

	var vault_result: Dictionary = _apply_foddy_push_off(
		torso,
		foot_force,
		shin_force,
		lever_target,
		leg_contact,
		cam_basis,
		leg_grounded,
		lmb_held
	)
	var is_pushing_off: bool = bool(vault_result["is_pushing_off"])
	var vault_ratio: float = float(vault_result["vault_ratio"])

	# 5. Torso grip & upright posture so the hero perches cleanly on pyramid steps.
	if is_pushing_off:
		player.set_torso_grip(GRIP_VAULT_FRICTION, GRIP_VAULT_DAMP)
	elif torso_grounded:
		player.set_torso_grip(GRIP_IDLE_FRICTION, GRIP_IDLE_DAMP)
	else:
		player.set_torso_grip(GRIP_AIR_FRICTION, GRIP_AIR_DAMP)

	var upright_strength: float = 24.0 if (is_pushing_off or lmb_held) else 19.0
	player.keep_torso_upright(upright_strength)
	player.steer_torso_yaw(-cam_basis.z, 6.0)

	# 6. Crisp 3D tether when LMB is held or actively pushing off stone; subtle target marker otherwise.
	if lmb_held or is_pushing_off:
		var tension: float = clampf(maxf(vault_ratio, 0.45 if lmb_held else 0.25), 0.0, 1.0)
		player.update_tether(foot.global_position, lever_target, tension)
	else:
		player.hide_tether()
		if player.grab_target_marker != null:
			player.grab_target_marker.global_position = lever_target
			player.grab_target_marker.visible = true

	return _build_hud_state(lmb_held, is_pushing_off, leg_grounded, vault_ratio)


func _update_mouse_rel(player: Node3D) -> void:
	var vp: Viewport = player.get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	if vp_size.y <= 1.0:
		return
	var center: Vector2 = vp_size * 0.5
	var norm_scale: float = vp_size.y * MOUSE_NORM_RATIO
	var rel: Vector2 = (vp.get_mouse_position() - center) / norm_scale
	if rel.length() > 1.0:
		rel = rel.normalized()
	_mouse_rel = rel


func _compute_lever_target(torso_pos: Vector3, cam_basis: Basis, rel: Vector2) -> Vector3:
	# Screen +X -> right (cam_basis.x); screen -Y (mouse up) -> UP + uphill (-cam_basis.z * 0.45).
	var right_axis: Vector3 = cam_basis.x
	var up_uphill_axis: Vector3 = Vector3.UP - cam_basis.z * UPHILL_SLOPE_BIAS
	var up_amount: float = -rel.y

	var arc_offset: Vector3 = (right_axis * rel.x + up_uphill_axis * up_amount) * LEVER_REACH
	# Smooth inward arc keeps the leg clear of the torso when cursor is near screen center.
	var center_forward: Vector3 = (-cam_basis.z) * ((1.0 - clampf(rel.length(), 0.0, 1.0)) * INWARD_ARC_DEPTH)
	return torso_pos + arc_offset + center_forward


func _apply_foddy_push_off(
	torso: RigidBody3D,
	foot_force: Vector3,
	shin_force: Vector3,
	lever_target: Vector3,
	leg_contact: Vector3,
	cam_basis: Basis,
	leg_grounded: bool,
	lmb_held: bool
) -> Dictionary:
	var combined_leg_force: Vector3 = foot_force + shin_force * 0.6
	var down_push: float = maxf(0.0, -combined_leg_force.y)
	var target_below_torso: bool = lever_target.y < (torso.global_position.y + 0.30)

	if leg_grounded and target_below_torso and down_push > VAULT_MIN_DOWN_PUSH:
		var leverage: float = 2.0 if lmb_held else 1.0
		var uphill_dir: Vector3 = -cam_basis.z
		var back_push: float = maxf(0.0, combined_leg_force.dot(cam_basis.z))
		var side_reaction: float = clampf(-combined_leg_force.dot(cam_basis.x), -110.0, 110.0)

		var vault_force: Vector3 = (
			Vector3.UP * (down_push * 0.38)
			+ uphill_dir * (down_push * 0.22 + back_push * 0.32)
			+ cam_basis.x * (side_reaction * 0.35)
		)

		if leg_contact != Vector3.ZERO:
			var from_contact: Vector3 = torso.global_position - leg_contact
			if from_contact.length_squared() > 0.04:
				var lever_dir: Vector3 = from_contact.normalized()
				vault_force += Vector3(lever_dir.x, maxf(0.0, lever_dir.y), lever_dir.z) * (down_push * 0.14)

		vault_force *= leverage

		var max_vault: float = VAULT_MAX_FORCE_LMB if lmb_held else VAULT_MAX_FORCE_BASE
		if torso.linear_velocity.y > VAULT_MAX_UP_SPEED:
			vault_force.y *= 0.2
		vault_force = vault_force.limit_length(max_vault)
		torso.apply_central_force(vault_force)

		var ratio: float = clampf(vault_force.length() / VAULT_MAX_FORCE_LMB, 0.25, 1.0)
		return {
			"is_pushing_off": true,
			"vault_ratio": ratio,
		}

	# Gentle Newton reaction while swinging leg in air or repositioning across flat stone.
	var recoil_scale: float = 0.14 if leg_grounded else 0.12
	var recoil: Vector3 = (-foot_force * recoil_scale).limit_length(55.0)
	torso.apply_central_force(recoil)
	return {
		"is_pushing_off": false,
		"vault_ratio": clampf(foot_force.length() / FOOT_MAX_FORCE, 0.0, 0.65),
	}


func _step_wheelbarrow_mode(player: Node3D, torso: RigidBody3D, cam_basis: Basis) -> Dictionary:
	player.hide_tether()
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	move_dir.y = 0.0
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	player.set_torso_grip(0.55, 0.65)
	player.keep_torso_upright(22.0)

	if move_dir.length_squared() > 0.01:
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < WB_MAX_SPEED:
			torso.apply_central_force(move_dir * WB_CRAWL_FORCE)
		if player.is_torso_grounded():
			torso.apply_central_force(Vector3.UP * 11.0)
		player.steer_torso_yaw(move_dir, 7.5)

	player.drive_wheelbarrow(move_dir, false)

	if _wb_turbo_queued:
		_wb_turbo_queued = false
		if _wb_turbo_cooldown <= 0.0:
			player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
			_wb_turbo_cooldown = WB_TURBO_COOLDOWN

	var turbo_ready: float = 1.0 - clampf(_wb_turbo_cooldown / WB_TURBO_COOLDOWN, 0.0, 1.0)
	return {
		"bar_title": "TURBO READY" if _wb_turbo_cooldown <= 0.0 else "TURBO COOLDOWN",
		"bar_ratio": turbo_ready,
		"status_text": "WHEELBARROW DOCKED — WASD Drive | [SPACE] Turbo | [F] Exit",
		"is_bracing": false,
	}


func _build_hud_state(
	lmb_held: bool,
	is_pushing_off: bool,
	leg_grounded: bool,
	vault_ratio: float
) -> Dictionary:
	var bar_title: String = "LEVER SWING"
	var status_text: String = "Move Mouse to swing giant leg — Push DOWN into stone to vault!"

	if is_pushing_off and lmb_held:
		bar_title = "POWER VAULT x2"
		status_text = "POWER VAULTING! Double leverage launch!"
	elif is_pushing_off:
		bar_title = "VAULT PUSH-OFF"
		status_text = "PUSHING OFF STONE — Hold LMB for 2x vault power!"
	elif lmb_held:
		bar_title = "POWER SWING"
		status_text = "LMB POWER SWING — Plant leg & push DOWN to vault!"
	elif leg_grounded:
		bar_title = "LEG GROUNDED"
		status_text = "LEG PLANTED — Pull mouse DOWN to vault up & forward!"

	return {
		"bar_title": bar_title,
		"bar_ratio": clampf(vault_ratio, 0.0, 1.0),
		"status_text": status_text,
		"is_bracing": false,
	}
