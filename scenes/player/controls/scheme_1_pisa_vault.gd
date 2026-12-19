extends RefCounted

## Scheme 1: Pisa Pole-Vault (Getting Over It Feel)
## Direct cursor aiming drives your giant broken leg; pressing into the pyramid
## stone with LMB pole-vaults your torso up and over ledges, while RMB whips
## the heavy leg high onto the next step.

const MAX_REACH: float = 3.8
const PASSIVE_STIFFNESS: float = 38.0
const PASSIVE_DAMPING: float = 8.0
const PASSIVE_MAX_FORCE: float = 65.0

const VAULT_STIFFNESS: float = 230.0
const VAULT_DAMPING: float = 24.0
const VAULT_MAX_FORCE: float = 380.0
const TORSO_VAULT_MAX_FORCE: float = 250.0

const HOIST_STIFFNESS: float = 175.0
const HOIST_DAMPING: float = 18.0
const HOIST_SHIN_MAX_FORCE: float = 320.0
const HOIST_FOOT_MAX_FORCE: float = 280.0
const HOIST_THIGH_MAX_FORCE: float = 160.0

const CRAWL_FORCE: float = 68.0
const CRAWL_MAX_SPEED: float = 5.8
const AIR_CONTROL: float = 0.35
const CAMERA_YAW_SPEED: float = 1.8

const HOP_COOLDOWN_TIME: float = 0.85
const WB_TURBO_COOLDOWN_TIME: float = 1.65

var _aim_target: Vector3 = Vector3.ZERO
var _has_aim: bool = false
var _hop_cooldown: float = 0.0
var _hop_queued: bool = false


static func get_display_name() -> String:
	return "F1: Pisa Pole-Vault (Getting Over It)"


static func get_controls_help() -> String:
	return (
		"Mouse Aim: Steer giant leg target (3.8m reach)\n"
		+ "Hold LMB: Plant leg & Pole-Vault torso (push down/back!)\n"
		+ "Hold RMB: Hoist & Whip giant leg high over ledges\n"
		+ "WASD: Greek waddle | SHIFT: Anchor/Brace | SPACE: Hero Hop\n"
		+ "Q / E: Rotate camera | F: Wheelbarrow | R: Respawn"
	)


func activate(player: Node3D) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player.camera_rig:
		player.camera_rig.set_orbit_enabled(false)
		player.camera_rig.set_free_look_mode(false)
	_hop_cooldown = 0.0
	_hop_queued = false
	_has_aim = false
	if player.torso:
		_aim_target = player.torso.global_position + Vector3(0.0, -0.5, -1.5)
	player.hide_tether()


func deactivate(player: Node3D) -> void:
	_hop_queued = false
	_has_aim = false
	player.hide_tether()
	player.set_torso_grip(0.75, 0.9)


func handle_input(_player: Node3D, event: InputEvent) -> void:
	if event.is_action_pressed("heave_leg"):
		_hop_queued = true
	elif event is InputEventKey:
		var key_event: InputEventKey = event
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_SPACE:
			_hop_queued = true


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _hop_cooldown > 0.0:
		_hop_cooldown = maxf(0.0, _hop_cooldown - delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	# 1. Q / E smooth camera yaw rotation (keeps RMB free for Whip/Hoist).
	var yaw_input: float = 0.0
	if Input.is_key_pressed(KEY_Q):
		yaw_input += 1.0
	if Input.is_key_pressed(KEY_E):
		yaw_input -= 1.0
	if absf(yaw_input) > 0.01 and player.camera_rig:
		player.camera_rig.add_yaw(yaw_input * CAMERA_YAW_SPEED * delta)

	var cam_basis: Basis = Basis.IDENTITY
	if player.camera_rig:
		cam_basis = player.camera_rig.get_flat_basis()

	# 2. Grounding, bracing, and wheelbarrow status.
	var is_bracing: bool = Input.is_action_pressed("brace") or Input.is_key_pressed(KEY_SHIFT)
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if is_bracing:
		player.set_torso_grip(3.0, 6.5 if torso_grounded else 1.5)
	else:
		player.set_torso_grip(0.75, 0.9)

	# 3. WASD Greek waddle / balance + wheelbarrow drive.
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	var speed_mult: float = 1.9 if wb_active else 1.0
	var force_mult: float = 1.95 if wb_active else 1.0

	if move_dir.length_squared() > 0.01 and not is_bracing:
		var control: float = 1.0 if torso_grounded else (0.58 if wb_active else AIR_CONTROL)
		var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < CRAWL_MAX_SPEED * speed_mult:
			torso.apply_central_force(move_dir * CRAWL_FORCE * force_mult * control)
		if torso_grounded:
			torso.apply_central_force(Vector3.UP * (12.0 if wb_active else 9.0))
		player.steer_torso_yaw(move_dir, 6.5)

	if wb_active:
		player.drive_wheelbarrow(move_dir, is_bracing)

	# 4. SPACE: Quick Hero Hop (or Wheelbarrow Turbo Surge if docked).
	if _hop_queued:
		_hop_queued = false
		if _hop_cooldown <= 0.0:
			if wb_active:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_hop_cooldown = WB_TURBO_COOLDOWN_TIME
			else:
				_perform_hero_hop(torso, thigh, shin, foot, move_dir, cam_basis, torso_grounded or leg_grounded)
				_hop_cooldown = HOP_COOLDOWN_TIME

	# 5. Project cursor onto camera-facing plane centered on torso (3.8m max reach).
	_update_aim_target(player, torso.global_position, cam_basis)

	# 6. Direct Mouse Leg Steering: LMB Pole-Vault / RMB Hoist Whip / Passive Aim.
	var lmb_held: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var rmb_held: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	var bar_title: String = "HOP READY"
	var bar_ratio: float = 1.0 - clampf(_hop_cooldown / HOP_COOLDOWN_TIME, 0.0, 1.0)
	var status_text: String = "AIM CURSOR + LMB VAULT | RMB WHIP"

	if rmb_held and _has_aim:
		var hoist_ratio: float = _apply_hoist_whip(
			player, torso, thigh, shin, foot, cam_basis, torso_grounded
		)
		bar_title = "HOIST WHIP"
		bar_ratio = hoist_ratio
		status_text = "HOISTING & WHIPPING LEG OVER LEDGE!"
	elif lmb_held and _has_aim:
		var vault_result: Dictionary = _apply_pole_vault(
			player, torso, shin, foot, cam_basis, leg_grounded, is_bracing
		)
		var is_vaulting: bool = vault_result["is_vaulting"]
		var load_ratio: float = vault_result["load_ratio"]
		if is_vaulting:
			bar_title = "VAULT LOAD"
			bar_ratio = load_ratio
			status_text = "POLE-VAULTING! Push DOWN & BACK to launch!"
		elif leg_grounded:
			bar_title = "LEG PLANT"
			bar_ratio = load_ratio
			status_text = "LEG PLANTED — Pull cursor DOWN/BACK to vault!"
		else:
			bar_title = "LEG DRIVE"
			bar_ratio = load_ratio
			status_text = "SWINGING GIANT LEG toward cursor!"
	else:
		if not wb_active and _has_aim:
			_apply_passive_aim(shin, foot)
		player.hide_tether()
		if _has_aim and player.grab_target_marker:
			player.grab_target_marker.global_position = _aim_target
			player.grab_target_marker.visible = true
		if is_bracing:
			status_text = "ANCHORED (BRACE) — Ready to plant or whip!"
		elif wb_active:
			status_text = "WHEELBARROW DOCKED — [SPACE] TURBO SURGE!"

	# Keep the muscular Greek torso upright (extra stability when bracing or vaulting).
	var upright_strength: float = 23.0 if (is_bracing or lmb_held) else 17.5
	player.keep_torso_upright(upright_strength)

	return {
		"bar_title": bar_title,
		"bar_ratio": clampf(bar_ratio, 0.0, 1.0),
		"status_text": status_text,
		"is_bracing": is_bracing,
	}


func _update_aim_target(player: Node3D, torso_pos: Vector3, cam_basis: Basis) -> void:
	var cam: Camera3D = player.camera
	if cam == null:
		_has_aim = false
		return

	var viewport: Viewport = player.get_viewport()
	if viewport == null:
		_has_aim = false
		return

	var mouse_pos: Vector2 = viewport.get_mouse_position()
	var ray_origin: Vector3 = cam.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(mouse_pos)

	# Camera-facing plane anchored at torso so screen up/down maps cleanly to lift/plant.
	var plane_normal: Vector3 = -cam.global_basis.z
	if absf(ray_dir.dot(plane_normal)) < 0.05:
		plane_normal = -cam_basis.z
	var aim_plane: Plane = Plane(plane_normal, torso_pos)

	var hit_variant: Variant = aim_plane.intersects_ray(ray_origin, ray_dir)
	if hit_variant == null:
		return

	var hit_pos: Vector3 = hit_variant
	var to_aim: Vector3 = hit_pos - torso_pos
	if to_aim.length() > MAX_REACH:
		_aim_target = torso_pos + to_aim.normalized() * MAX_REACH
	else:
		_aim_target = hit_pos
	_has_aim = true


func _apply_passive_aim(shin: RigidBody3D, foot: RigidBody3D) -> void:
	var disp: Vector3 = _aim_target - foot.global_position
	var raw: Vector3 = disp * PASSIVE_STIFFNESS - foot.linear_velocity * PASSIVE_DAMPING
	var clamped: Vector3 = raw.limit_length(PASSIVE_MAX_FORCE)
	foot.apply_central_force(clamped * 0.65)
	shin.apply_central_force(clamped * 0.35)


func _apply_pole_vault(
	player: Node3D,
	torso: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_basis: Basis,
	leg_grounded: bool,
	is_bracing: bool
) -> Dictionary:
	var foot_pos: Vector3 = foot.global_position
	var foot_disp: Vector3 = _aim_target - foot_pos
	var raw_foot_force: Vector3 = foot_disp * VAULT_STIFFNESS - foot.linear_velocity * VAULT_DAMPING
	var clamped_foot_force: Vector3 = raw_foot_force.limit_length(VAULT_MAX_FORCE)

	# Guide shin along the torso -> aim_target line so the whole Pisa pillar aligns under load.
	var shin_target: Vector3 = torso.global_position.lerp(_aim_target, 0.62)
	var shin_disp: Vector3 = shin_target - shin.global_position
	var raw_shin_force: Vector3 = shin_disp * (VAULT_STIFFNESS * 0.72) - shin.linear_velocity * (VAULT_DAMPING * 0.85)
	var clamped_shin_force: Vector3 = raw_shin_force.limit_length(VAULT_MAX_FORCE * 0.78)

	var is_vaulting: bool = false
	var load_ratio: float = clampf(clamped_foot_force.length() / VAULT_MAX_FORCE, 0.0, 1.0)

	if leg_grounded:
		# Equal-and-opposite pole-vault lift when pushing cursor DOWN/BACK against pyramid stone.
		var down_push: float = maxf(0.0, -clamped_foot_force.y)
		var back_push: float = maxf(0.0, clamped_foot_force.dot(cam_basis.z))
		var cursor_below_torso: float = maxf(0.0, torso.global_position.y - _aim_target.y + 0.15)
		var stone_contact: Vector3 = player.get_leg_ground_contact()
		var push_into_stone: float = down_push + back_push * 0.65

		if push_into_stone > 25.0 and cursor_below_torso > 0.05:
			is_vaulting = true
			# Plant the foot/shin down into the stone for grip, then vault the torso UP & FORWARD!
			foot.apply_central_force(clamped_foot_force * 0.62)
			shin.apply_central_force(clamped_shin_force * 0.55)

			var reaction: Vector3 = -clamped_foot_force
			var uphill_dir: Vector3 = -cam_basis.z
			var vault_force: Vector3 = Vector3(
				reaction.x * 0.52,
				maxf(0.0, reaction.y) * 0.66,
				reaction.z * 0.52
			)
			# Add forward/uphill vault arc when pushing down and back off the planted leg.
			vault_force += uphill_dir * (back_push * 0.28 + down_push * 0.24)

			# Bias slightly toward vaulting away from ground contact if stone contact is valid.
			if stone_contact != Vector3.ZERO:
				var lever_up: Vector3 = (torso.global_position - stone_contact).normalized()
				vault_force += Vector3(lever_up.x, maxf(0.0, lever_up.y), lever_up.z) * (push_into_stone * 0.12)

			# Prevent extreme vertical launch speeds under Jolt Physics.
			if torso.linear_velocity.y > 7.2:
				vault_force.y *= 0.2
			vault_force = vault_force.limit_length(TORSO_VAULT_MAX_FORCE)
			torso.apply_central_force(vault_force)

			load_ratio = clampf(vault_force.length() / TORSO_VAULT_MAX_FORCE, 0.35, 1.0)
			# Shift tether toward fiery red as vault load climbs.
			var fiery_tension: float = clampf(0.55 + load_ratio * 0.45, 0.0, 1.0)
			player.update_tether(foot_pos, _aim_target, fiery_tension)
		else:
			# Grounded leg being repositioned across the stone.
			foot.apply_central_force(clamped_foot_force * 0.72)
			shin.apply_central_force(clamped_shin_force * 0.65)
			var recoil_ratio: float = 0.12 if is_bracing else 0.24
			torso.apply_central_force(-clamped_foot_force * recoil_ratio)
			player.update_tether(foot_pos, _aim_target, load_ratio * 0.65)
	else:
		# Airborne leg: full spring-damper swing toward cursor with bracing-aware recoil.
		foot.apply_central_force(clamped_foot_force * 0.75)
		shin.apply_central_force(clamped_shin_force * 0.72)
		var air_recoil: float = 0.10 if is_bracing else 0.22
		torso.apply_central_force(-clamped_foot_force * air_recoil)
		player.update_tether(foot_pos, _aim_target, load_ratio * 0.6)

	return {
		"is_vaulting": is_vaulting,
		"load_ratio": load_ratio,
	}


func _apply_hoist_whip(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	cam_basis: Basis,
	torso_grounded: bool
) -> float:
	var hoist_dir: Vector3 = (-cam_basis.z + Vector3.UP * 1.1).normalized()
	var elevated_target: Vector3 = _aim_target + hoist_dir * 1.25

	var to_target: Vector3 = elevated_target - torso.global_position
	if to_target.length() > MAX_REACH + 0.5:
		elevated_target = torso.global_position + to_target.normalized() * (MAX_REACH + 0.5)

	var foot_disp: Vector3 = elevated_target - foot.global_position
	var foot_force: Vector3 = (
		foot_disp * HOIST_STIFFNESS
		- foot.linear_velocity * HOIST_DAMPING
		+ hoist_dir * 145.0
	).limit_length(HOIST_FOOT_MAX_FORCE)

	var shin_target: Vector3 = torso.global_position.lerp(elevated_target, 0.65)
	var shin_disp: Vector3 = shin_target - shin.global_position
	var shin_force: Vector3 = (
		shin_disp * HOIST_STIFFNESS
		- shin.linear_velocity * HOIST_DAMPING
		+ hoist_dir * 175.0
	).limit_length(HOIST_SHIN_MAX_FORCE)

	var thigh_force: Vector3 = (hoist_dir * 120.0 - thigh.linear_velocity * 10.0).limit_length(HOIST_THIGH_MAX_FORCE)

	foot.apply_central_force(foot_force)
	shin.apply_central_force(shin_force)
	thigh.apply_central_force(thigh_force)

	# Anchor torso slightly downward when grounded so whipping the heavy leg doesn't flip you back.
	if torso_grounded:
		torso.apply_central_force(Vector3.DOWN * 30.0 - hoist_dir * 18.0)
	else:
		torso.apply_central_force(-hoist_dir * 22.0)

	var ratio: float = clampf(shin_force.length() / HOIST_SHIN_MAX_FORCE, 0.25, 0.9)
	player.update_tether(foot.global_position, elevated_target, ratio * 0.8)
	return ratio


func _perform_hero_hop(
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	move_dir: Vector3,
	cam_basis: Basis,
	can_full_hop: bool
) -> void:
	var hop_horiz: Vector3 = move_dir if move_dir.length_squared() > 0.01 else (-cam_basis.z * 0.45)
	if can_full_hop:
		torso.apply_central_impulse(Vector3.UP * 23.0 + hop_horiz * 10.5)
		thigh.apply_central_impulse(Vector3.UP * 16.0 + hop_horiz * 5.0)
		shin.apply_central_impulse(Vector3.UP * 14.0 + hop_horiz * 4.0)
		foot.apply_central_impulse(Vector3.UP * 10.0)
	else:
		# Small mid-air scramble hop so Space still feels responsive.
		torso.apply_central_impulse(Vector3.UP * 7.5 + hop_horiz * 4.5)
		shin.apply_central_impulse(Vector3.UP * 6.0)
