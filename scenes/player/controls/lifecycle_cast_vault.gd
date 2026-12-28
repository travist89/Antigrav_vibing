extends RefCounted

## Lifecycle Core Control Scheme: Cast-Vault, Foot-Grab Ledge Hang & Cast-Punt
## Tactile, skill-expressive 3rd-leg physics!
## - WASD: Walk / Run
## - Hold SHIFT: Sprint (1.45x run speed)
## - LMB Drag / Flick: Swing giant 3rd leg to smack biters, punt boulders, or position foot
## - Hold RMB: 3rd-Leg Foot Grab / Anchor (clamp foot to any ledge/wall/object to hang & pull up!)
## - Hold & Release SPACE: Coil & Pole-Vault (while moving!) or Ledge-Slingshot (foot hooked/grabbed above)
## - Q / E: Barrel Roll Left / Right (crushes Biters!)

const WALK_SPEED: float = 8.2
const SPRINT_MULT: float = 1.45
const GROUND_ACCEL: float = 128.0
const AIR_ACCEL: float = 44.0
const IDLE_DAMP_RATE: float = 3.8

const DRAG_STIFFNESS: float = 148.0
const DRAG_DAMPING: float = 16.0
const DRAG_MAX_FORCE: float = 290.0
const DRAG_REACH_BASE: float = 4.6
const FOOT_GRAB_RADIUS: float = 1.35
const GRAB_POINT_CAPTURE_BASE: float = 2.35
const GRAB_REACQUIRE_CD: float = 0.28
const RMB_BUFFER_TIME: float = 0.15

const CHARGE_TIME_MAX: float = 0.78
const VAULT_COOLDOWN: float = 0.34
const COYOTE_TIME: float = 0.16

const PUNT_MIN_SPEED: float = 5.2
const PUNT_COOLDOWN: float = 0.24

var _is_dragging: bool = false
var _drag_target: Vector3 = Vector3.ZERO
var _is_foot_grabbing: bool = false
var _foot_grab_locked: bool = false
var _foot_grab_anchor: Vector3 = Vector3.ZERO
var _highlighted_grab_point: Node3D = null
var _active_grab_point: Node3D = null
var _grabbed_collider: Object = null
var _last_released_grab: Node3D = null
var _grab_reacquire_cd: float = 0.0
var _rmb_buffer_timer: float = 0.0
var _charging_vault: bool = false
var _vault_charge: float = 0.0
var _vault_cooldown: float = 0.0
var _coyote_timer: float = 0.0
var _punt_cooldown: float = 0.0
var _roll_cooldown: float = 0.0
var _roll_timer: float = 0.0
var _roll_hit_cooldown: float = 0.0
var _last_roll_dir: float = 1.0
var _foot_mat: PhysicsMaterial = null
var _was_foot_grounded: bool = false


static func get_display_name() -> String:
	return "Lifecycle: Cast-Vault, Foot-Grab & Punt"


static func get_controls_help() -> String:
	return (
		"WASD: Walk  |  SHIFT: Sprint  |  Q / E: Barrel Roll  |  LMB Drag: Swing 3rd Leg\n"
		+ "Hold RMB: Foot Grab / Ledge Hang  |  Hold & Release SPACE: Pole-Vault / Slingshot\n"
		+ "MMB Drag / ALT + Mouse: Camera  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.85, 1.35)
		if _foot_mat == null:
			_foot_mat = PhysicsMaterial.new()
			_foot_mat.friction = 1.1
			_foot_mat.bounce = 0.08
		if is_instance_valid(player.giant_foot):
			player.giant_foot.physics_material_override = _foot_mat


func deactivate(player: Node3D) -> void:
	_reset_state()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func _reset_state() -> void:
	_clear_grab_visuals()
	_is_dragging = false
	_is_foot_grabbing = false
	_foot_grab_locked = false
	_foot_grab_anchor = Vector3.ZERO
	_highlighted_grab_point = null
	_active_grab_point = null
	_grabbed_collider = null
	_last_released_grab = null
	_grab_reacquire_cd = 0.0
	_rmb_buffer_timer = 0.0
	_charging_vault = false
	_vault_charge = 0.0
	_vault_cooldown = 0.0
	_coyote_timer = 0.0
	_punt_cooldown = 0.0
	_roll_cooldown = 0.0
	_roll_timer = 0.0
	_roll_hit_cooldown = 0.0
	_last_roll_dir = 1.0
	_was_foot_grounded = false


func _clear_grab_visuals() -> void:
	if is_instance_valid(_highlighted_grab_point) and _highlighted_grab_point.has_method("set_highlighted"):
		_highlighted_grab_point.set_highlighted(false)
	if is_instance_valid(_active_grab_point) and _active_grab_point.has_method("set_grabbed"):
		_active_grab_point.set_grabbed(false)


func handle_input(player: Node3D, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging = mb.pressed
			if _is_dragging and player != null:
				_drag_target = _compute_drag_target(player)
			elif player != null:
				player.hide_tether()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_is_foot_grabbing = true
				_rmb_buffer_timer = RMB_BUFFER_TIME
			else:
				if _is_foot_grabbing or _foot_grab_locked:
					_on_rmb_released(player)
				_is_foot_grabbing = false
				_rmb_buffer_timer = 0.0
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.keycode == KEY_SPACE:
			if ke.pressed and not ke.echo:
				_charging_vault = true
			elif not ke.pressed and _charging_vault:
				_charging_vault = false
				if player != null:
					_release_vault(player)
				_vault_charge = 0.0
		elif ke.keycode == KEY_Q and ke.pressed and not ke.echo:
			if player != null:
				_trigger_roll_burst(player, -1.0)
		elif ke.keycode == KEY_E and ke.pressed and not ke.echo:
			if player != null:
				_trigger_roll_burst(player, 1.0)
	elif event.is_action_pressed("reset_player", false):
		_reset_state()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	_vault_cooldown = maxf(0.0, _vault_cooldown - delta)
	_punt_cooldown = maxf(0.0, _punt_cooldown - delta)
	_roll_cooldown = maxf(0.0, _roll_cooldown - delta)
	_roll_timer = maxf(0.0, _roll_timer - delta)
	_roll_hit_cooldown = maxf(0.0, _roll_hit_cooldown - delta)
	_grab_reacquire_cd = maxf(0.0, _grab_reacquire_cd - delta)
	_rmb_buffer_timer = maxf(0.0, _rmb_buffer_timer - delta)
	if _grab_reacquire_cd <= 0.0:
		_last_released_grab = null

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
	var leg_scale: float = float(player.get_third_leg_scale()) if player.has_method("get_third_leg_scale") else 1.0
	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""

	# Sync RMB hold state defensively so releasing outside viewport never sticks.
	var rmb_now := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if _is_foot_grabbing and not rmb_now:
		_on_rmb_released(player)
	_is_foot_grabbing = rmb_now
	if not _is_foot_grabbing and _rmb_buffer_timer <= 0.0 and _foot_grab_locked:
		_release_active_grab()

	# 0a. Magnetic Grab-Point Search & Highlight (sheer hook/bush/piton walls!)
	var best_gp := _update_grab_point_highlight(player, foot, torso, leg_scale)

	# 0b. Hold RMB (or 0.15s buffered RMB): 3rd-Leg Foot Grab / Magnetic Hook Catch
	if _is_foot_grabbing or _rmb_buffer_timer > 0.0:
		if not _foot_grab_locked:
			if best_gp != null and is_instance_valid(best_gp):
				_foot_grab_locked = true
				_active_grab_point = best_gp
				_grabbed_collider = best_gp
				_foot_grab_anchor = _get_grab_point_pos(best_gp)
				_rmb_buffer_timer = 0.0
				if best_gp.has_method("set_grabbed"):
					best_gp.set_grabbed(true)
				var am_hook := player.get_node_or_null("/root/AudioManager")
				if am_hook != null and am_hook.has_method("play_ledge_hook"):
					am_hook.play_ledge_hook()
			elif _is_foot_grabbing:
				var grab_info := _find_foot_grab_point(player, foot, leg_grounded)
				if bool(grab_info.get("found", false)):
					_foot_grab_locked = true
					_active_grab_point = null
					_grabbed_collider = grab_info.get("collider", null)
					_foot_grab_anchor = grab_info["point"] as Vector3
					_rmb_buffer_timer = 0.0
					var am_hook := player.get_node_or_null("/root/AudioManager")
					if am_hook != null and am_hook.has_method("play_ledge_hook"):
						am_hook.play_ledge_hook()
		if _foot_grab_locked:
			var grab_lost := false
			if _active_grab_point != null:
				grab_lost = _is_grab_target_gone(_active_grab_point)
			elif _grabbed_collider != null:
				grab_lost = _is_grab_target_gone(_grabbed_collider)
			if grab_lost:
				_release_active_grab()
		if _foot_grab_locked:
			if is_instance_valid(_active_grab_point):
				_foot_grab_anchor = _get_grab_point_pos(_active_grab_point)
			var grav: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
			var grip_mult := 1.45 if pwr_id == "iron_foot_grip" else 1.0
			var anchor_err := (_foot_grab_anchor - foot.global_position).limit_length(2.4)
			foot.linear_velocity = foot.linear_velocity * 0.14
			foot.angular_velocity = foot.angular_velocity * 0.22
			var lock_force := (anchor_err * 620.0 - foot.linear_velocity * 38.0) * foot.mass * grip_mult
			if lock_force.is_finite():
				foot.apply_central_force(lock_force.limit_length(1800.0 * grip_mult))
			foot.apply_central_force(Vector3.UP * (foot.mass * grav * maxf(0.5, foot.gravity_scale)))
			if _foot_mat != null:
				_foot_mat.friction = 3.5

	if torso_grounded or leg_grounded or _foot_grab_locked:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	# Hard plaster impact crunch when swinging leg slams into terrain!
	if leg_grounded and not _was_foot_grounded:
		var foot_spd := foot.linear_velocity.length()
		if foot_spd > 6.5 and player.has_method("trigger_impact_crunch"):
			player.trigger_impact_crunch(foot.global_position, clampf(foot_spd / 16.0, 0.35, 1.0))
	_was_foot_grounded = leg_grounded

	# 1. Charge vault while holding SPACE
	if _charging_vault:
		_vault_charge = minf(CHARGE_TIME_MAX, _vault_charge + delta)
	else:
		_vault_charge = maxf(0.0, _vault_charge - delta * 4.5)
	var charge_ratio := clampf(_vault_charge / CHARGE_TIME_MAX, 0.0, 1.0)

	# 2. WASD Walk / Run + Hold SHIFT Sprint (1.45x) OR Free Pendulum Swing Pumping when hanging!
	var move_dir := _get_move_dir(cam_basis)
	var is_moving := move_dir.length_squared() > 0.01
	var is_sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT)
	var horiz_speed := Vector2(torso.linear_velocity.x, torso.linear_velocity.z).length()

	if _foot_grab_locked and not torso_grounded:
		# Free pendulum hang with low air damping so body swings naturally under gravity!
		player.set_torso_grip(0.12, 0.25)
		if is_moving:
			var r := torso.global_position - _foot_grab_anchor
			var r_len := r.length()
			var tang := move_dir
			var r_hat := Vector3.DOWN
			if r_len > 0.15:
				r_hat = r / r_len
				var proj := move_dir - r_hat * move_dir.dot(r_hat)
				if proj.length_squared() > 0.001:
					tang = proj.normalized()
			var pump_force := tang * (38.0 * torso.mass)
			# Gentle upward pump assist near swing peaks so arc builds hilariously higher!
			var peak_factor := clampf(1.0 + r_hat.y, 0.15, 1.0)
			if torso.linear_velocity.y > -1.2:
				pump_force += Vector3.UP * (14.0 * torso.mass * peak_factor)
			if pump_force.is_finite():
				torso.apply_central_force(pump_force.limit_length(260.0))
	elif is_moving:
		# Nimble torso drive — smaller leg = nimbler walk, bigger leg = heavier weight to master!
		var scale_speed_mult := lerpf(1.25, 0.82, clampf((leg_scale - 0.4) / 1.4, 0.0, 1.0))
		if pwr_id == "silver_sprint":
			scale_speed_mult *= 1.30
		if is_sprinting:
			scale_speed_mult *= SPRINT_MULT
		var max_spd := WALK_SPEED * scale_speed_mult
		var accel := GROUND_ACCEL if (torso_grounded or leg_grounded or _foot_grab_locked) else AIR_ACCEL
		player.set_torso_grip(0.30, 0.35)
		var cur_h := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		var dv := move_dir * max_spd - cur_h
		var force := dv * (accel * 0.18) * torso.mass
		torso.apply_central_force(force.limit_length(320.0 if is_sprinting else 245.0))
		# Light heel-skim assist while actively walking uphill so the cast doesn't snag like concrete on smooth slopes
		if (torso_grounded or leg_grounded) and not _foot_grab_locked:
			var leg_follow := (torso.global_position - shin.global_position)
			leg_follow.y = 0.0
			if leg_follow.length() > 1.35:
				shin.apply_central_force((leg_follow.normalized() * 38.0 + Vector3.UP * 14.0))
				foot.apply_central_force((leg_follow.normalized() * 28.0 + Vector3.UP * 12.0))
	else:
		# Real slope physics — gentle friction instead of gluing flat to steep hills!
		player.set_torso_grip(1.15, 1.5)
		if torso_grounded:
			var damp := Vector3(-torso.linear_velocity.x, 0.0, -torso.linear_velocity.z) * (IDLE_DAMP_RATE * torso.mass)
			torso.apply_central_force(damp.limit_length(55.0))

	# 3. LMB Drag / Flick: Swing & Plant the Giant 3rd Leg (Hook ledges + Cast-Punt!)
	# Uses Newton's 3rd Law in mid-air (equal & opposite reaction on torso) so you CANNOT fly!
	var is_hooked_above := (leg_grounded and foot.global_position.y > torso.global_position.y + 0.42) or (_foot_grab_locked and foot.global_position.y > torso.global_position.y + 0.20)
	if _is_dragging and not _foot_grab_locked:
		_drag_target = _compute_drag_target(player)
		var reach := DRAG_REACH_BASE * clampf(leg_scale, 0.55, 1.95) * (1.35 if pwr_id == "elastic_tendon" else 1.0)
		var from_torso := _drag_target - torso.global_position
		if from_torso.length() > reach:
			_drag_target = torso.global_position + from_torso.normalized() * reach

		var to_target := _drag_target - foot.global_position
		var drag_force := to_target * DRAG_STIFFNESS - foot.linear_velocity * DRAG_DAMPING
		var max_f := DRAG_MAX_FORCE * clampf(leg_scale, 0.65, 1.45) * (1.45 if pwr_id == "titan_swing" else 1.0)
		if not leg_grounded and not torso_grounded:
			# Mid-air: purely internal torque/swing — zero upward net lift!
			drag_force = drag_force.limit_length(max_f * 0.72)
			foot.apply_central_force(drag_force)
			shin.apply_central_force(drag_force * 0.25)
			torso.apply_central_force(-drag_force * 1.25)
			if _foot_mat != null:
				_foot_mat.friction = 1.05
		elif leg_grounded:
			# Foot planted on terrain: real Getting Over It leverage!
			drag_force = drag_force.limit_length(max_f)
			if _foot_mat != null:
				_foot_mat.friction = 2.6
			foot.apply_central_force(drag_force * 0.85)
			shin.apply_central_force(drag_force * 0.25)
			torso.apply_central_force(-drag_force * 0.55)
		else:
			# Torso grounded, leg swinging in air (ready to plant, hook, or punt!)
			drag_force = drag_force.limit_length(max_f * 0.88)
			# Prevent lifting the whole body off the ground just by pulling the leg straight up
			if drag_force.y > 0.0:
				drag_force.y = minf(drag_force.y, 95.0)
			foot.apply_central_force(drag_force)
			shin.apply_central_force(drag_force * 0.25)
			torso.apply_central_force(-drag_force * 0.85)
			if _foot_mat != null:
				_foot_mat.friction = 1.05

		player.update_tether(foot.global_position, _drag_target, 1.0 if is_hooked_above else 0.55)
		if foot.linear_velocity.length() >= 8.5:
			var am_flick := player.get_node_or_null("/root/AudioManager")
			if am_flick != null and am_flick.has_method("play_melee_swing"):
				am_flick.play_melee_swing(true)
	elif _foot_grab_locked:
		player.update_tether(foot.global_position, _foot_grab_anchor, 1.0)
	else:
		player.hide_tether()
		if _foot_mat != null:
			_foot_mat.friction = 1.15

	# 4. Cast-Punt / Biter Smack check: swinging giant leg kills biters & bats away patrols/boulders!
	if _punt_cooldown <= 0.0 and not _foot_grab_locked:
		var swing_vel := foot.linear_velocity
		var hit_pos := foot.global_position
		if shin.linear_velocity.length() > swing_vel.length():
			swing_vel = shin.linear_velocity
			hit_pos = shin.global_position
		if swing_vel.length() >= PUNT_MIN_SPEED and leg_scale >= 0.45:
			_check_cast_punt(player, hit_pos, foot.global_position, swing_vel, leg_scale)

	# 4b. Continuous Q / E Rolling along the ground!
	var roll_axis := 0.0
	if Input.is_key_pressed(KEY_Q):
		roll_axis -= 1.0
	if Input.is_key_pressed(KEY_E):
		roll_axis += 1.0
	if absf(roll_axis) > 0.1:
		_roll_timer = maxf(_roll_timer, 0.22)
		_last_roll_dir = signf(roll_axis)
		var cam_fwd := -cam_basis.z
		cam_fwd.y = 0.0
		cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.01 else Vector3.FORWARD
		var cam_right := cam_basis.x
		cam_right.y = 0.0
		cam_right = cam_right.normalized() if cam_right.length_squared() > 0.01 else Vector3.RIGHT
		# Spin around forward axis + roll sideways!
		var spin_dir := -roll_axis
		torso.apply_torque(cam_fwd * (spin_dir * 42.0 * torso.mass))
		torso.apply_central_force(cam_right * (roll_axis * 24.0 * torso.mass))
		thigh.apply_central_force(cam_right * (roll_axis * 16.0 * thigh.mass))
		shin.apply_central_force(cam_right * (roll_axis * 12.0 * shin.mass))
		foot.apply_central_force(cam_right * (roll_axis * 10.0 * foot.mass))

	if _roll_timer > 0.0 and _roll_hit_cooldown <= 0.0:
		_check_roll_crush(player, cam_basis)

	# 5. Soft upright helper so torso stays readable without robbing ragdoll tumbles or Q/E rolls
	if _roll_timer <= 0.0 and torso_grounded:
		var up := torso.global_transform.basis.y
		if up.dot(Vector3.UP) > 0.2:
			torso.apply_torque(up.cross(Vector3.UP) * 14.0 - torso.angular_velocity * 1.8)

	# 6. HUD feedback
	var bar_title := "CAST READY (HOLD SPACE TO VAULT)"
	var bar_ratio := clampf(horiz_speed / (WALK_SPEED * (SPRINT_MULT if is_sprinting else 1.0)), 0.0, 1.0)
	var status_txt := ""
	if _charging_vault:
		if is_hooked_above or _foot_grab_locked:
			bar_title = "SLINGSHOT TENSION"
			status_txt = "FOOT GRABBED! RELEASE SPACE TO SLINGSHOT!" if _foot_grab_locked else "HOOKED! RELEASE SPACE TO SLINGSHOT!"
		else:
			bar_title = "POLE-VAULT COIL"
			status_txt = "COILING CAST %.0f%%" % (charge_ratio * 100.0)
		bar_ratio = charge_ratio
	elif _foot_grab_locked:
		bar_title = "PENDULUM HANG! (WASD: SWING)"
		bar_ratio = 1.0
		status_txt = "SWINGING! SPACE OR RELEASE RMB TO CATAPULT!"
	elif is_instance_valid(_highlighted_grab_point):
		bar_title = "HOOK IN RANGE! (HOLD RMB)"
		bar_ratio = 0.85
		status_txt = "HOLD RMB TO CATCH GRAB HOOK!"
	elif _is_foot_grabbing:
		bar_title = "FOOT GRABBED! (HANGING)" if leg_grounded else "FOOT GRAB (TOUCH LEDGE)"
		bar_ratio = 0.5
		status_txt = "SWING FOOT ONTO LEDGE OR HOOK!"
	elif is_hooked_above:
		bar_title = "LEDGE HOOKED! (HOLD SPACE)"
		status_txt = "FOOT HOOKED ABOVE!"
	elif _is_dragging:
		bar_title = "SWINGING 3RD LEG (FLICK TO PUNT!)"
	elif is_sprinting and is_moving:
		bar_title = "SPRINTING (HOLD SPACE TO VAULT)"
		status_txt = "SPRINT!"

	return {
		"bar_title": bar_title,
		"bar_ratio": bar_ratio,
		"status_text": status_txt,
		"is_bracing": _foot_grab_locked or _charging_vault,
	}


func _release_vault(player: Node3D) -> void:
	if _vault_cooldown > 0.0:
		return
	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var move_dir := _get_move_dir(cam_basis)
	if move_dir.length_squared() < 0.01:
		move_dir = -cam_basis.z
		move_dir.y = 0.0
		move_dir = move_dir.normalized() if move_dir.length_squared() > 0.01 else Vector3.FORWARD

	var ratio := clampf(_vault_charge / CHARGE_TIME_MAX, 0.12, 1.0)
	var leg_scale: float = float(player.get_third_leg_scale()) if player.has_method("get_third_leg_scale") else 1.0
	var was_foot_grabbed := _foot_grab_locked
	var had_grab_point := is_instance_valid(_active_grab_point)

	if _coyote_timer <= 0.0 and not was_foot_grabbed:
		return

	var leg_grounded: bool = player.is_leg_grounded() or was_foot_grabbed
	var is_hooked_above := (leg_grounded and foot.global_position.y > torso.global_position.y + 0.42) or (was_foot_grabbed and (had_grab_point or foot.global_position.y > torso.global_position.y + 0.10))

	# Case A: FULL 4-BODY SWING CATAPULT / LEDGE SLINGSHOT (all 4 bodies rocket together!)
	if is_hooked_above or was_foot_grabbed:
		_launch_swing_catapult(player, ratio, false)
		return

	# Case B: CAST POLE-VAULT (committed Jump King arc powered by 3rd-leg size + Age Powerup!)
	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	var size_power := lerpf(0.66, 1.58, clampf((leg_scale - 0.4) / 1.4, 0.0, 1.0))
	if pwr_id == "elastic_tendon":
		size_power *= 1.28
	elif pwr_id == "golden_cane_vault":
		size_power *= 1.42
	var up_vel := lerpf(8.0, 14.2, pow(ratio, 0.82)) * size_power
	var fwd_vel := lerpf(4.8, 11.2, ratio) * size_power * (1.35 if pwr_id == "rocket_vault" else 1.0)
	var vault_vel := Vector3(move_dir.x * fwd_vel, up_vel, move_dir.z * fwd_vel)

	# Apply proportional velocity impulse to EVERY body by its mass so the heavy 3rd leg
	# flies WITH you instead of dragging you backward into chasms!
	torso.apply_central_impulse(vault_vel * torso.mass)
	thigh.apply_central_impulse(vault_vel * thigh.mass * 0.92)
	shin.apply_central_impulse(vault_vel * shin.mass * 0.88)
	foot.apply_central_impulse(vault_vel * foot.mass * 0.85)

	_vault_cooldown = VAULT_COOLDOWN
	_coyote_timer = 0.0
	var am_vault := player.get_node_or_null("/root/AudioManager")
	if am_vault != null and am_vault.has_method("play_jump"):
		am_vault.play_jump(ratio >= 0.45)
	if ratio >= 0.72:
		if player.has_method("trigger_trick_callout"):
			player.trigger_trick_callout("MEGA POLE-VAULT!" if leg_scale >= 1.3 else "CAST POLE-VAULT!", 1.45)
		if player.has_method("trigger_impact_crunch"):
			player.trigger_impact_crunch(foot.global_position, 0.65)


func _trigger_roll_burst(player: Node3D, dir_sign: float) -> void:
	if _roll_cooldown > 0.0:
		return
	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	if not is_instance_valid(torso):
		return
	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var cam_right := cam_basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized() if cam_right.length_squared() > 0.01 else Vector3.RIGHT
	var cam_fwd := -cam_basis.z
	cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.01 else Vector3.FORWARD

	var roll_vel := cam_right * (dir_sign * 7.2) + Vector3.UP * 3.4
	torso.apply_central_impulse(roll_vel * torso.mass)
	torso.apply_torque_impulse(cam_fwd * (-dir_sign * 14.0 * torso.mass))
	if is_instance_valid(thigh):
		thigh.apply_central_impulse(roll_vel * thigh.mass * 0.85)
	if is_instance_valid(shin):
		shin.apply_central_impulse(roll_vel * shin.mass * 0.80)
	if is_instance_valid(foot):
		foot.apply_central_impulse(roll_vel * foot.mass * 0.75)

	_roll_cooldown = 0.45
	_roll_timer = 0.45
	_last_roll_dir = signf(dir_sign) if absf(dir_sign) > 0.01 else 1.0
	var am := player.get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_roll"):
		am.play_roll()


func _check_roll_crush(player: Node3D, cam_basis: Basis) -> void:
	var tree := player.get_tree()
	var torso: RigidBody3D = player.torso
	if tree == null or not is_instance_valid(torso):
		return
	var roll_dir := cam_basis.x * _last_roll_dir
	roll_dir.y = 0.0
	roll_dir = roll_dir.normalized() if roll_dir.length_squared() > 0.01 else Vector3.RIGHT * _last_roll_dir

	var any_hit := false
	var last_hit_pos := torso.global_position
	for m in tree.get_nodes_in_group("themed_monsters"):
		if not (m is Node3D) or not is_instance_valid(m):
			continue
		var mn := m as Node3D
		if not mn.visible:
			continue
		if mn.global_position.distance_to(torso.global_position) > 2.6:
			continue
		if not mn.has_method("take_melee_hit"):
			continue
		var res_var: Variant = mn.take_melee_hit(roll_dir, 1)
		var did_hit := true
		if res_var is Dictionary:
			did_hit = bool((res_var as Dictionary).get("hit", true))
		if did_hit:
			any_hit = true
			last_hit_pos = mn.global_position

	if any_hit:
		_roll_hit_cooldown = 0.25
		var am_crush := player.get_node_or_null("/root/AudioManager")
		if am_crush != null and am_crush.has_method("play_biter_smash"):
			am_crush.play_biter_smash()
		if player.has_method("trigger_impact_crunch"):
			player.trigger_impact_crunch(last_hit_pos, 0.85)
		if player.has_method("trigger_trick_callout"):
			player.trigger_trick_callout("ROLL CRUSH!", 1.5)


func _check_cast_punt(player: Node3D, hit_pos: Vector3, foot_pos: Vector3, swing_vel: Vector3, leg_scale: float) -> void:
	var tree := player.get_tree()
	if tree == null:
		return
	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	var iron_mult := 1.45 if (pwr_id == "iron_plaster" or pwr_id == "titan_swing") else 1.0
	var punt_radius := 1.85 * clampf(leg_scale, 0.85, 1.85) * (1.25 if pwr_id == "iron_plaster" else 1.0)
	var punt_dir := swing_vel.normalized()
	punt_dir.y = maxf(0.45, punt_dir.y + 0.35)
	punt_dir = punt_dir.normalized()
	var punt_power := clampf(swing_vel.length() * 2.8 * maxf(0.8, leg_scale) * iron_mult, 22.0, 75.0)

	# 1. Smack / Kill themed monsters!
	for m in tree.get_nodes_in_group("themed_monsters"):
		if not (m is Node3D) or not is_instance_valid(m):
			continue
		var mn := m as Node3D
		if not mn.visible:
			continue
		var dist := minf(mn.global_position.distance_to(hit_pos), mn.global_position.distance_to(foot_pos))
		if dist <= punt_radius:
			if mn.has_method("receive_cast_punt"):
				var killed: bool = bool(mn.receive_cast_punt(punt_dir * punt_power))
				_punt_cooldown = PUNT_COOLDOWN
				if player.has_method("trigger_trick_callout"):
					player.trigger_trick_callout("BITER SMASHED!" if killed else "THIRD-LEG PUNT!", 1.5)
				if player.has_method("trigger_impact_crunch"):
					player.trigger_impact_crunch(mn.global_position, 0.95)
				var am := player.get_node_or_null("/root/AudioManager")
				if am != null and am.has_method("play_biter_smash"):
					am.play_biter_smash()
				return

	# 2. Punt rolling boulders!
	for b in tree.get_nodes_in_group("rolling_boulders"):
		if b is RigidBody3D and is_instance_valid(b):
			var rb := b as RigidBody3D
			if rb.global_position.distance_to(foot_pos) <= punt_radius + 0.6:
				rb.apply_central_impulse(punt_dir * (punt_power * rb.mass * 0.85))
				_punt_cooldown = PUNT_COOLDOWN
				if player.has_method("trigger_trick_callout"):
					player.trigger_trick_callout("BOULDER HOMERUN!", 1.6)
				if player.has_method("trigger_impact_crunch"):
					player.trigger_impact_crunch(rb.global_position, 0.9)
				var am := player.get_node_or_null("/root/AudioManager")
				if am != null and am.has_method("play_boulder_hit"):
					am.play_boulder_hit()
				return


func _compute_drag_target(player: Node3D) -> Vector3:
	var cam: Camera3D = player.camera
	var torso: RigidBody3D = player.torso
	if cam == null or torso == null:
		return Vector3.ZERO
	var vp := player.get_viewport()
	if vp == null:
		return torso.global_position
	var mouse_pos := vp.get_mouse_position()
	var ray_orig := cam.project_ray_origin(mouse_pos)
	var ray_dir := cam.project_ray_normal(mouse_pos)

	# Intersect with a camera-facing plane passing through the player's torso for crisp 3D aiming.
	var plane_normal := -cam.global_transform.basis.z
	var plane := Plane(plane_normal, torso.global_position)
	var hit: Variant = plane.intersects_ray(ray_orig, ray_dir)
	if hit is Vector3 and (hit as Vector3).is_finite():
		return hit as Vector3
	return torso.global_position + ray_dir * 3.5


func _find_foot_grab_point(player: Node3D, foot: RigidBody3D, leg_grounded: bool) -> Dictionary:
	var world := player.get_world_3d()
	if world != null and world.direct_space_state != null:
		var space := world.direct_space_state
		var exclude: Array[RID] = []
		for body_node in [player.torso, player.giant_thigh, player.broken_shin, player.giant_foot]:
			if body_node is RigidBody3D and is_instance_valid(body_node):
				exclude.append((body_node as RigidBody3D).get_rid())
		var origin := foot.global_position
		var dirs: Array[Vector3] = [
			Vector3.DOWN,
			Vector3.FORWARD,
			Vector3.BACK,
			Vector3.LEFT,
			Vector3.RIGHT,
			Vector3.UP,
			Vector3(0.707, -0.707, 0.0),
			Vector3(-0.707, -0.707, 0.0),
			Vector3(0.0, -0.707, 0.707),
			Vector3(0.0, -0.707, -0.707),
		]
		var best_dist := FOOT_GRAB_RADIUS + 0.01
		var best_point := Vector3.ZERO
		var best_collider: Object = null
		var found := false
		for d in dirs:
			var query := PhysicsRayQueryParameters3D.create(origin, origin + d * FOOT_GRAB_RADIUS, 5)
			query.exclude = exclude
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				var col: Object = hit.get("collider", null)
				if col != null and _is_grab_target_gone(col):
					continue
				var hp: Vector3 = hit["position"] as Vector3
				var dist := origin.distance_to(hp)
				if dist < best_dist:
					best_dist = dist
					var hn: Vector3 = (hit["normal"] as Vector3).normalized()
					best_point = hp + hn * 0.25
					best_collider = col
					found = true
		if found:
			return {"found": true, "point": best_point, "collider": best_collider}
		if leg_grounded:
			var down_query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 2.2, 5)
			down_query.exclude = exclude
			var down_hit := space.intersect_ray(down_query)
			var down_col: Object = down_hit.get("collider", null) if not down_hit.is_empty() else null
			return {"found": true, "point": foot.global_position, "collider": down_col}
	elif leg_grounded:
		return {"found": true, "point": foot.global_position, "collider": null}
	return {"found": false, "point": Vector3.ZERO, "collider": null}


func _is_grab_target_gone(target: Object) -> bool:
	if not is_instance_valid(target):
		return true
	if target is Node:
		var n := target as Node
		if not n.is_inside_tree():
			return true
		if n.get_meta("platform_intangible", false) == true:
			return true
		if n is Node3D and not (n as Node3D).is_visible_in_tree():
			return true
		if n is CollisionObject3D:
			var co := n as CollisionObject3D
			if co.collision_layer == 0:
				return true
			var total_shapes := 0
			var disabled_shapes := 0
			for ch in co.get_children():
				if ch is CollisionShape3D:
					total_shapes += 1
					if (ch as CollisionShape3D).disabled:
						disabled_shapes += 1
			if total_shapes > 0 and disabled_shapes == total_shapes:
				return true
	return false


func _on_rmb_released(player: Node3D) -> void:
	if not _foot_grab_locked:
		_release_active_grab()
		return
	if player == null or not is_instance_valid(player.torso):
		_release_active_grab()
		return
	var torso: RigidBody3D = player.torso
	var torso_grounded: bool = player.is_torso_grounded()
	var horiz_spd := Vector2(torso.linear_velocity.x, torso.linear_velocity.z).length()
	var swinging_up := (not torso_grounded) and (torso.linear_velocity.y > 0.85 or (torso.linear_velocity.y > -0.6 and horiz_spd > 3.2))
	if swinging_up and _vault_cooldown <= 0.0:
		var swing_ratio := clampf(torso.linear_velocity.length() / 11.0, 0.25, 1.0)
		_launch_swing_catapult(player, swing_ratio, true)
	else:
		_release_active_grab()


func _release_active_grab() -> void:
	if is_instance_valid(_active_grab_point):
		if _active_grab_point.has_method("set_grabbed"):
			_active_grab_point.set_grabbed(false)
		_last_released_grab = _active_grab_point
		_grab_reacquire_cd = GRAB_REACQUIRE_CD
	_active_grab_point = null
	_grabbed_collider = null
	_foot_grab_locked = false


func _launch_swing_catapult(player: Node3D, ratio: float, is_rmb_release: bool) -> void:
	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot
	if not is_instance_valid(torso):
		_release_active_grab()
		return

	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var move_dir := _get_move_dir(cam_basis)
	var swing_h := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
	if move_dir.length_squared() < 0.01:
		if swing_h.length_squared() > 1.0:
			move_dir = swing_h.normalized()
		else:
			move_dir = -cam_basis.z
			move_dir.y = 0.0
			move_dir = move_dir.normalized() if move_dir.length_squared() > 0.01 else Vector3.FORWARD

	var leg_scale: float = float(player.get_third_leg_scale()) if player.has_method("get_third_leg_scale") else 1.0
	var pwr_sling := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	var sling_mult := 1.50 if pwr_sling == "wise_hook" else (1.40 if pwr_sling == "iron_foot_grip" else 1.0)

	var clamped_ratio := clampf(ratio, 0.15, 1.0)
	var up_vel := lerpf(10.0, 14.2, clamped_ratio) * clampf(leg_scale, 0.72, 1.45) * sling_mult
	var fwd_vel := lerpf(6.0, 9.8, clamped_ratio) * clampf(leg_scale, 0.75, 1.45)
	# Extra upward bonus (0.0..+3.5) earned strictly from actual live pendulum swing speed!
	var live_swing_speed := torso.linear_velocity.length()
	var swing_up_bonus := clampf((live_swing_speed - 1.5) / 8.5, 0.0, 1.0) * 3.5
	var launch_h := move_dir * fwd_vel + swing_h * 0.42
	if launch_h.length() > 18.0:
		launch_h = launch_h.normalized() * 18.0
	var launch_vel := Vector3(launch_h.x, minf(up_vel + swing_up_bonus, 22.0), launch_h.z)

	var crunch_pos := foot.global_position if is_instance_valid(foot) else torso.global_position
	_release_active_grab()

	# Apply proportional launch velocity to ALL 4 bodies so shin (6.4kg) & foot (4.0kg)
	# rocket together cleanly with torso instead of acting as dead weight!
	for body in [torso, thigh, shin, foot]:
		if body is RigidBody3D and is_instance_valid(body):
			var rb := body as RigidBody3D
			var dv := launch_vel - rb.linear_velocity
			if dv.is_finite():
				rb.apply_central_impulse(dv * rb.mass)

	_vault_cooldown = VAULT_COOLDOWN
	_coyote_timer = 0.0
	var am_sling := player.get_node_or_null("/root/AudioManager")
	if am_sling != null and am_sling.has_method("play_jump"):
		am_sling.play_jump(true)
	if player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("SWING CATAPULT!" if is_rmb_release else "LEDGE SLINGSHOT!", 1.5)
	if player.has_method("trigger_impact_crunch"):
		player.trigger_impact_crunch(crunch_pos, 0.75)


func _get_grab_point_pos(gp: Node3D) -> Vector3:
	if gp.has_method("get_grab_world_pos"):
		return gp.get_grab_world_pos() as Vector3
	return gp.global_position


func _update_grab_point_highlight(player: Node3D, foot: RigidBody3D, torso: RigidBody3D, leg_scale: float) -> Node3D:
	var tree := player.get_tree()
	if tree == null or not is_instance_valid(foot) or not is_instance_valid(torso):
		return null

	var scale_mult := clampf(leg_scale, 0.72, 1.35)
	var foot_pos := foot.global_position
	var torso_pos := torso.global_position
	var best_gp: Node3D = null
	var best_score := INF

	for node in tree.get_nodes_in_group("climbable_grab_points"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		var gp := node as Node3D
		if not gp.visible:
			continue
		if _grab_reacquire_cd > 0.0 and gp == _last_released_grab:
			continue
		var gp_pos := _get_grab_point_pos(gp)
		var base_rad_var: Variant = gp.get("grab_radius")
		var base_rad := float(base_rad_var) if (base_rad_var is float or base_rad_var is int) else GRAB_POINT_CAPTURE_BASE
		var capture_rad := base_rad * scale_mult
		var d_foot := foot_pos.distance_to(gp_pos)
		var d_torso := torso_pos.distance_to(gp_pos)
		var min_d := minf(d_foot, d_torso)
		if min_d <= capture_rad:
			# Slight preference for hooks above torso & closer to foot
			var above_bonus := -0.45 if gp_pos.y > torso_pos.y + 0.25 else 0.0
			var score := min_d + above_bonus
			if score < best_score:
				best_score = score
				best_gp = gp

	if _highlighted_grab_point != best_gp:
		if is_instance_valid(_highlighted_grab_point) and _highlighted_grab_point != _active_grab_point:
			if _highlighted_grab_point.has_method("set_highlighted"):
				_highlighted_grab_point.set_highlighted(false)
		_highlighted_grab_point = best_gp
		if is_instance_valid(_highlighted_grab_point) and _highlighted_grab_point.has_method("set_highlighted"):
			_highlighted_grab_point.set_highlighted(true)

	return best_gp


func _get_move_dir(cam_basis: Basis) -> Vector3:
	var ix := Input.get_axis("move_left", "move_right")
	var iz := Input.get_axis("move_back", "move_forward")
	var d := cam_basis.x * ix - cam_basis.z * iz
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.001 else Vector3.ZERO
