extends RefCounted

## Lifecycle Core Control Scheme: Cast-Vault, Ledge-Hook, Cast-Punt & Runaway Chariot
## Replaces Spacebar double-jump spam with tactile, skill-expressive 3rd-leg physics!
## - WASD: Move / lean / balance Chariot
## - LMB Drag / Flick: Swing giant 3rd leg to plant, hook ledges, or PUNT monsters & boulders!
## - Hold & Release SPACE: Coil & Pole-Vault (leg below) or Ledge-Slingshot (leg hooked above)!
## - Hold SHIFT: Cast-Anchor (arrest slides) / Cast-Sled (surf slopes)
## - F: Dock/Exit Chariot  |  E: Launch Chariot Battering Ram

const WALK_SPEED: float = 8.2
const CHARIOT_SPEED: float = 15.0
const GROUND_ACCEL: float = 128.0
const AIR_ACCEL: float = 44.0
const IDLE_DAMP_RATE: float = 3.8

const DRAG_STIFFNESS: float = 148.0
const DRAG_DAMPING: float = 16.0
const DRAG_MAX_FORCE: float = 290.0
const DRAG_REACH_BASE: float = 4.6

const CHARGE_TIME_MAX: float = 0.78
const VAULT_COOLDOWN: float = 0.34
const COYOTE_TIME: float = 0.16

const PUNT_MIN_SPEED: float = 5.2
const PUNT_COOLDOWN: float = 0.24

var _is_dragging: bool = false
var _drag_target: Vector3 = Vector3.ZERO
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
	return "Lifecycle: Cast-Vault, Hook & Punt"


static func get_controls_help() -> String:
	return (
		"WASD: Move / Balance Chariot  |  Q / E: Roll Left / Right  |  LMB Drag: Swing 3rd Leg\n"
		+ "Hold & Release SPACE: Pole-Vault / Ledge-Slingshot  |  SHIFT: Cast-Anchor\n"
		+ "F: Chariot  |  E (in Chariot): Battering Ram  |  RMB Drag: Camera  |  R: Respawn"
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
	_is_dragging = false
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


func handle_input(player: Node3D, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging = mb.pressed
			if _is_dragging and player != null:
				_drag_target = _compute_drag_target(player)
			elif player != null:
				player.hide_tether()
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
			if player != null and not player.is_wheelbarrow_active():
				_trigger_roll_burst(player, -1.0)
		elif ke.keycode == KEY_E and ke.pressed and not ke.echo:
			if player != null:
				if player.is_wheelbarrow_active() and player.has_method("launch_chariot_ram"):
					player.launch_chariot_ram()
				elif not player.is_wheelbarrow_active():
					_trigger_roll_burst(player, 1.0)
	elif event.is_action_pressed("reset_player", false):
		_reset_state()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	_vault_cooldown = maxf(0.0, _vault_cooldown - delta)
	_punt_cooldown = maxf(0.0, _punt_cooldown - delta)
	_roll_cooldown = maxf(0.0, _roll_cooldown - delta)
	_roll_timer = maxf(0.0, _roll_timer - delta)
	_roll_hit_cooldown = maxf(0.0, _roll_hit_cooldown - delta)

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
	var chariot_active: bool = player.is_wheelbarrow_active()
	var leg_scale: float = float(player.get_third_leg_scale()) if player.has_method("get_third_leg_scale") else 1.0

	if torso_grounded or leg_grounded or chariot_active:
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

	# 2. WASD movement / Chariot lean-steering
	var move_dir := _get_move_dir(cam_basis)
	var is_moving := move_dir.length_squared() > 0.01
	var is_anchoring := Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_CTRL)
	var horiz_speed := Vector2(torso.linear_velocity.x, torso.linear_velocity.z).length()

	if chariot_active:
		# Chariot mode: rock-solid arcade war-chariot driving (WASD steer/drive, SPACE surge, E ram)!
		player.set_torso_grip(0.15, 0.25)
		var wb: Node3D = player.get_active_wheelbarrow()
		if is_instance_valid(wb) and wb.has_method("apply_rider_control"):
			var steer_x := Input.get_axis("move_left", "move_right")
			var drive_z := Input.get_axis("move_back", "move_forward")
			wb.apply_rider_control(steer_x, drive_z, cam_basis)
	elif is_anchoring:
		# Cast-Anchor / Cast-Sled: slam giant foot down to brake a tumble OR surf steep slopes!
		player.set_torso_grip(0.45, 0.9)
		if _foot_mat != null:
			_foot_mat.friction = 0.14 if horiz_speed > 7.0 else 3.2
		foot.apply_central_force(Vector3.DOWN * (58.0 * clampf(leg_scale, 0.45, 1.8)))
		if torso_grounded and horiz_speed < 7.0:
			var brake := Vector3(-torso.linear_velocity.x, 0.0, -torso.linear_velocity.z) * (16.0 * torso.mass)
			torso.apply_central_force(brake.limit_length(120.0))
	elif is_moving:
		# Nimble torso drive — smaller leg = nimbler walk, bigger leg = heavier weight to master!
		var scale_speed_mult := lerpf(1.25, 0.82, clampf((leg_scale - 0.4) / 1.4, 0.0, 1.0))
		var pwr_walk := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
		if pwr_walk == "silver_sprint":
			scale_speed_mult *= 1.30
		var max_spd := WALK_SPEED * scale_speed_mult
		if _charging_vault:
			max_spd *= 0.45
		var accel := GROUND_ACCEL if (torso_grounded or leg_grounded) else AIR_ACCEL
		player.set_torso_grip(0.30, 0.35)
		var cur_h := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		var dv := move_dir * max_spd - cur_h
		var force := dv * (accel * 0.18) * torso.mass
		torso.apply_central_force(force.limit_length(245.0))
		# Light heel-skim assist while actively walking uphill so the cast doesn't snag like concrete on smooth slopes
		if torso_grounded or leg_grounded:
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
	var is_hooked_above := leg_grounded and foot.global_position.y > torso.global_position.y + 0.42
	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	if _is_dragging and not chariot_active:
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
	else:
		player.hide_tether()
		if _foot_mat != null and not is_anchoring:
			_foot_mat.friction = 1.15

	# 4. Cast-Punt / Biter Smack check: swinging giant leg kills biters & bats away patrols/boulders!
	if _punt_cooldown <= 0.0 and not chariot_active:
		var swing_vel := foot.linear_velocity
		var hit_pos := foot.global_position
		if shin.linear_velocity.length() > swing_vel.length():
			swing_vel = shin.linear_velocity
			hit_pos = shin.global_position
		if swing_vel.length() >= PUNT_MIN_SPEED and leg_scale >= 0.45:
			_check_cast_punt(player, hit_pos, foot.global_position, swing_vel, leg_scale)

	# 4b. Continuous Q / E Rolling along the ground!
	var roll_axis := 0.0
	if not chariot_active:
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
	if not is_anchoring and _roll_timer <= 0.0 and (torso_grounded or chariot_active):
		var up := torso.global_transform.basis.y
		if up.dot(Vector3.UP) > 0.2:
			torso.apply_torque(up.cross(Vector3.UP) * 14.0 - torso.angular_velocity * 1.8)

	# 6. HUD feedback
	var bar_title := "CAST READY (HOLD SPACE TO VAULT)"
	var bar_ratio := clampf(horiz_speed / WALK_SPEED, 0.0, 1.0)
	var status_txt := ""
	if _charging_vault:
		if chariot_active:
			bar_title = "CHARIOT SURGE CHARGE"
			status_txt = "RELEASE SPACE TO SURGE!"
		elif is_hooked_above:
			bar_title = "SLINGSHOT TENSION"
			status_txt = "HOOKED! RELEASE SPACE TO SLINGSHOT!"
		else:
			bar_title = "POLE-VAULT COIL"
			status_txt = "COILING CAST %.0f%%" % (charge_ratio * 100.0)
		bar_ratio = charge_ratio
	elif chariot_active:
		bar_title = "RUNAWAY CHARIOT (A/D BALANCE | E: RAM)"
		bar_ratio = clampf(horiz_speed / CHARIOT_SPEED, 0.0, 1.0)
		status_txt = "CHARIOT SPEED: %.0f m/s" % horiz_speed
	elif is_anchoring:
		bar_title = "CAST-SLED!" if horiz_speed > 7.0 else "CAST-ANCHOR BRAKE"
		status_txt = "CAST-SLED SURFING!" if horiz_speed > 7.0 else "ANCHORED!"
	elif is_hooked_above:
		bar_title = "LEDGE HOOKED! (HOLD SPACE)"
		status_txt = "FOOT HOOKED ABOVE!"
	elif _is_dragging:
		bar_title = "SWINGING 3RD LEG (FLICK TO PUNT!)"

	return {
		"bar_title": bar_title,
		"bar_ratio": bar_ratio,
		"status_text": status_txt,
		"is_bracing": is_anchoring or _charging_vault,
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

	# Case A: Chariot Charged Surge!
	if player.is_wheelbarrow_active():
		var wb: Node3D = player.get_active_wheelbarrow()
		if is_instance_valid(wb) and wb.has_method("trigger_turbo_surge"):
			wb.trigger_turbo_surge(move_dir, ratio)
			_vault_cooldown = 0.55
			if ratio >= 0.65 and player.has_method("trigger_trick_callout"):
				player.trigger_trick_callout("CHARIOT BOOST!", 1.4)
		return

	if _coyote_timer <= 0.0:
		return

	var leg_grounded: bool = player.is_leg_grounded()
	var is_hooked_above := leg_grounded and foot.global_position.y > torso.global_position.y + 0.42

	# Case B: LEDGE SLINGSHOT (foot hooked above torso — slingshot torso up & over the foot!)
	if is_hooked_above:
		var pwr_sling := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
		var to_foot := (foot.global_position + Vector3(0.0, 1.6, 0.0) - torso.global_position)
		var dir := to_foot.normalized()
		var sling_power := lerpf(24.0, 48.0, ratio) * clampf(leg_scale, 0.55, 1.65) * (1.50 if pwr_sling == "wise_hook" else 1.0)
		torso.apply_central_impulse(dir * sling_power + Vector3(0.0, 10.0 * ratio, 0.0))
		thigh.apply_central_impulse(dir * (sling_power * 0.45))
		_vault_cooldown = VAULT_COOLDOWN
		_coyote_timer = 0.0
		if player.has_method("trigger_trick_callout"):
			player.trigger_trick_callout("LEDGE SLINGSHOT!", 1.5)
		if player.has_method("trigger_impact_crunch"):
			player.trigger_impact_crunch(foot.global_position, 0.75)
		return

	# Case C: CAST POLE-VAULT (committed Jump King arc powered by 3rd-leg size + Age Powerup!)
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


func _get_move_dir(cam_basis: Basis) -> Vector3:
	var ix := Input.get_axis("move_left", "move_right")
	var iz := Input.get_axis("move_back", "move_forward")
	var d := cam_basis.x * ix - cam_basis.z * iz
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.001 else Vector3.ZERO
