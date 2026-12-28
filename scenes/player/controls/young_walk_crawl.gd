extends RefCounted

## Young Stage Control Scheme (Starter / Tutorial):
## Nimble walk, Sprint, Gecko Crawl, Melee Attack, and Charged Leap!
## - WASD: Walk / Run
## - Hold SHIFT: Sprint (1.42x run speed)
## - Hold RMB: Gecko Crawl (high-traction steep slope climb & crouch pitch)
## - LMB: Melee Attack (swing equipped weapon)
## - Hold & Release SPACE: Charge & launch a committed Jump King-style leap (while moving!)
## - Q / E: Barrel Roll Left / Right

const WALK_SPEED: float = 7.2
const SPRINT_MULT: float = 1.42
const CRAWL_SPEED: float = 5.8
const GROUND_ACCEL: float = 115.0
const CRAWL_ACCEL: float = 155.0
const AIR_ACCEL: float = 42.0
const STOP_ACCEL: float = 95.0
const MIN_LEAP_UP: float = 16.5
const MAX_LEAP_UP: float = 34.0
const MAX_LEAP_FWD: float = 18.5
const CHARGE_TIME_MAX: float = 0.72

const COYOTE_TIME: float = 0.16
const JUMP_COOLDOWN: float = 0.28
const WALL_CLIMB_SPEED: float = 6.2
const WALL_SHIMMY_SPEED: float = 4.8

var _coyote_timer: float = 0.0
var _jump_cooldown: float = 0.0
var _charging_leap: bool = false
var _leap_charge: float = 0.0
var _stride_phase: float = 0.0
var _crawl_blend: float = 0.0
var _facing_yaw: float = 0.0
var _roll_cooldown: float = 0.0
var _roll_timer: float = 0.0
var _on_climb_wall: bool = false
var _climb_wall_normal: Vector3 = Vector3.BACK
var _wall_coyote_timer: float = 0.0


static func get_display_name() -> String:
	return "Young Stage: Charged Leap & Gecko Crawl"


static func get_controls_help() -> String:
	return (
		"WASD: Move  |  SHIFT: Sprint  |  Q / E: Barrel Roll  |  Hold & Release SPACE: Charged Leap!\n"
		+ "LMB: Melee Attack  |  Hold RMB: Gecko Crawl  |  MMB Drag / ALT + Mouse: Camera  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_coyote_timer = 0.0
	_jump_cooldown = 0.0
	_charging_leap = false
	_leap_charge = 0.0
	_stride_phase = 0.0
	_crawl_blend = 0.0
	_on_climb_wall = false
	_climb_wall_normal = Vector3.BACK
	_wall_coyote_timer = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		player.hide_tether()
		player.set_torso_grip(2.0, 4.2)


func deactivate(player: Node3D) -> void:
	_charging_leap = false
	_leap_charge = 0.0
	_on_climb_wall = false
	_wall_coyote_timer = 0.0
	if player != null:
		_reset_anim_pose(player)


func handle_input(_player: Node3D, event: InputEvent) -> void:
	var is_space := false
	if event.is_action("heave_leg"):
		is_space = true
	elif event is InputEventKey and ((event as InputEventKey).keycode == KEY_SPACE or (event as InputEventKey).physical_keycode == KEY_SPACE):
		is_space = true
	if is_space:
		if event.is_pressed() and not event.is_echo():
			_charging_leap = true
		elif not event.is_pressed() and _charging_leap:
			_charging_leap = false
			if _coyote_timer > 0.0 and _jump_cooldown <= 0.0 and _player != null:
				_fire_charged_leap(_player)
			_leap_charge = 0.0
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and _player != null:
			if _player.has_method("has_young_melee_weapon") and bool(_player.has_young_melee_weapon()):
				if _player.has_method("swing_young_melee_weapon"):
					_player.swing_young_melee_weapon()
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and _player != null:
			if ke.keycode == KEY_Q:
				_trigger_young_roll(_player, -1.0)
			elif ke.keycode == KEY_E:
				_trigger_young_roll(_player, 1.0)


func _fire_charged_leap(player: Node3D) -> void:
	var torso: RigidBody3D = player.torso
	if torso == null or not is_instance_valid(torso):
		return
	var ratio := clampf(_leap_charge / CHARGE_TIME_MAX, 0.0, 1.0)
	var move_dir := _get_camera_relative_input(player)
	var mech := str(player.get_meta("young_mechanic", ""))
	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	var leap_mult := (1.28 if (mech == "charged_leap" or mech == "all_rounder") else 1.0) * (1.32 if pwr_id == "spring_ankles" else 1.0)
	var up_imp := lerpf(MIN_LEAP_UP, MAX_LEAP_UP, pow(ratio, 0.85)) * leap_mult
	var fwd_imp := lerpf(3.0, MAX_LEAP_FWD, ratio) * leap_mult
	var leap_vec := Vector3(move_dir.x * fwd_imp, up_imp, move_dir.z * fwd_imp)
	var was_on_wall := _on_climb_wall or _wall_coyote_timer > 0.0
	if was_on_wall:
		# Leap cleanly up & over the cliff lip!
		var lip_dir := Vector3(-_climb_wall_normal.x, 0.0, -_climb_wall_normal.z)
		if lip_dir.length_squared() > 0.001:
			lip_dir = lip_dir.normalized()
		else:
			lip_dir = move_dir if move_dir.length_squared() > 0.01 else Vector3.FORWARD
		var steer := (lip_dir * 0.72 + move_dir * 0.45) if move_dir.length_squared() > 0.01 else lip_dir
		steer = steer.normalized() if steer.length_squared() > 0.01 else lip_dir
		var wall_up := maxf(up_imp, 22.0 * leap_mult)
		var wall_fwd := maxf(fwd_imp, 10.5 * leap_mult)
		leap_vec = Vector3(steer.x * wall_fwd, wall_up, steer.z * wall_fwd)
		torso.linear_velocity = Vector3(torso.linear_velocity.x * 0.25, maxf(0.0, torso.linear_velocity.y * 0.25), torso.linear_velocity.z * 0.25)
		_on_climb_wall = false
		_wall_coyote_timer = 0.0
	torso.apply_central_impulse(leap_vec)
	_coyote_timer = 0.0
	_jump_cooldown = JUMP_COOLDOWN
	var am := player.get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_jump"):
		am.play_jump(was_on_wall or ratio >= 0.45)
	if was_on_wall and player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("CLIFF-LIP LEAP!", 1.35)
	elif ratio >= 0.72 and player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("FULL-CHARGE LEAP!", 1.35)


func _trigger_young_roll(player: Node3D, dir_sign: float) -> void:
	if _roll_cooldown > 0.0:
		return
	var torso: RigidBody3D = player.torso
	if torso == null or not is_instance_valid(torso):
		return
	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
	var cam_right := cam_basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized() if cam_right.length_squared() > 0.01 else Vector3.RIGHT
	var cam_fwd := -cam_basis.z
	cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.01 else Vector3.FORWARD

	torso.apply_central_impulse((cam_right * (dir_sign * 7.8) + Vector3.UP * 3.8) * torso.mass)
	torso.apply_torque_impulse(cam_fwd * (-dir_sign * 15.0 * torso.mass))
	_roll_cooldown = 0.42
	_roll_timer = 0.45
	var am := player.get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_roll"):
		am.play_roll()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	var torso: RigidBody3D = player.torso
	if torso == null or not is_instance_valid(torso):
		return {}

	var grounded: bool = _is_grounded(player, torso)
	var manual_crawl := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var climb_wall := _find_climb_wall(player, torso.global_position) if manual_crawl else null
	_on_climb_wall = climb_wall != null
	if _on_climb_wall:
		if climb_wall.has_method("get_wall_normal"):
			var wn := climb_wall.get_wall_normal() as Vector3
			if wn.length_squared() > 0.001:
				_climb_wall_normal = wn.normalized()
		_wall_coyote_timer = COYOTE_TIME
	else:
		_wall_coyote_timer = maxf(0.0, _wall_coyote_timer - delta)

	if grounded or _on_climb_wall:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var pwr_id := str(player.get_active_age_powerup_id()) if player.has_method("get_active_age_powerup_id") else ""
	_jump_cooldown = maxf(0.0, _jump_cooldown - delta)
	_roll_cooldown = maxf(0.0, _roll_cooldown - delta)
	_roll_timer = maxf(0.0, _roll_timer - delta)
	if _charging_leap and _coyote_timer > 0.0:
		var chg_spd := 1.45 if pwr_id == "rubber_knees" else 1.0
		_leap_charge = minf(CHARGE_TIME_MAX, _leap_charge + delta * chg_spd)
	elif not _charging_leap:
		_leap_charge = maxf(0.0, _leap_charge - delta * 4.0)

	var move_dir := _get_camera_relative_input(player)
	var is_moving := move_dir.length_squared() > 0.01

	# Sprint on SHIFT, Gecko Crawl on RMB (or steep uphill auto-crawl).
	var is_sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT)
	var horiz_speed := Vector2(torso.linear_velocity.x, torso.linear_velocity.z).length()
	var steep_auto_crawl := is_moving and grounded and move_dir.z < -0.35 and horiz_speed < 2.2
	var is_crawling := (manual_crawl or steep_auto_crawl) and (not _charging_leap or _on_climb_wall)

	var charge_ratio := clampf(_leap_charge / CHARGE_TIME_MAX, 0.0, 1.0)
	var target_crawl := 1.0 if is_crawling else (0.45 * charge_ratio if _charging_leap else 0.0)
	_crawl_blend = lerpf(_crawl_blend, target_crawl, clampf(delta * 10.0, 0.0, 1.0))

	if _on_climb_wall:
		var flat_wn := Vector3(_climb_wall_normal.x, 0.0, _climb_wall_normal.z)
		if flat_wn.length_squared() > 0.001:
			var wall_yaw := atan2(flat_wn.x, flat_wn.z)
			_facing_yaw = lerp_angle(_facing_yaw, wall_yaw, clampf(delta * 12.0, 0.0, 1.0))
	elif is_moving:
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		_facing_yaw = lerp_angle(_facing_yaw, target_yaw, clampf(delta * 10.0, 0.0, 1.0))

	# Q / E Roll mechanic for Young character!
	var roll_axis := 0.0
	if Input.is_key_pressed(KEY_Q):
		roll_axis -= 1.0
	if Input.is_key_pressed(KEY_E):
		roll_axis += 1.0
	if absf(roll_axis) > 0.1:
		_roll_timer = maxf(_roll_timer, 0.22)
		var cam_rig: Node3D = player.camera_rig
		var cam_basis: Basis = cam_rig.get_flat_basis() if (cam_rig != null and cam_rig.has_method("get_flat_basis")) else Basis.IDENTITY
		var cam_fwd := -cam_basis.z
		cam_fwd.y = 0.0
		cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.01 else Vector3.FORWARD
		var cam_right := cam_basis.x
		cam_right.y = 0.0
		cam_right = cam_right.normalized() if cam_right.length_squared() > 0.01 else Vector3.RIGHT
		torso.apply_torque(cam_fwd * (-roll_axis * 44.0 * torso.mass))
		torso.apply_central_force(cam_right * (roll_axis * 26.0 * torso.mass))

	# Keep torso upright (or pitched forward into a crawl) smoothly using quaternion error (zero Euler warp!).
	if _roll_timer <= 0.0:
		var desired_pitch := lerpf(0.0, -0.88, _crawl_blend)
		var desired_basis := Basis.from_euler(Vector3(desired_pitch, _facing_yaw, 0.0))
		var cur_q := torso.global_transform.basis.orthonormalized().get_rotation_quaternion()
		var des_q := desired_basis.orthonormalized().get_rotation_quaternion()
		var diff_q := des_q * cur_q.inverse()
		if diff_q.w < 0.0:
			diff_q = -diff_q
		var rot_err := diff_q.get_axis() * diff_q.get_angle()
		if not rot_err.is_finite():
			rot_err = Vector3.ZERO
		var upright_torque := (rot_err * 36.0 - torso.angular_velocity * 7.0) * torso.mass
		if upright_torque.is_finite():
			torso.apply_torque(upright_torque.limit_length(95.0))

	# Movement force: Sheer Vine/Bush Wall Gecko Climb vs normal Walk / Sprint / Crawl!
	var mech := str(player.get_meta("young_mechanic", ""))
	var anim_moving := is_moving
	var anim_speed := horiz_speed
	if _on_climb_wall:
		var grav: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
		# Cancel downward gravity slip & press gently into the climbable wall
		torso.apply_central_force(Vector3.UP * (torso.mass * grav * maxf(0.5, torso.gravity_scale)))
		torso.apply_central_force(-_climb_wall_normal * (torso.mass * 14.0))
		player.set_torso_grip(0.15, 0.25)

		var climb_in := 0.0
		if Input.is_action_pressed("move_forward") or Input.is_key_pressed(KEY_W):
			climb_in += 1.0
		if Input.is_action_pressed("move_back") or Input.is_key_pressed(KEY_S):
			climb_in -= 1.0
		var shimmy_in := 0.0
		if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D):
			shimmy_in += 1.0
		if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A):
			shimmy_in -= 1.0

		var wall_right := _get_wall_right_axis(player, _climb_wall_normal)
		var climb_mult := (1.18 if pwr_id == "gecko_grip" else 1.0)
		var desired_wall_vel := Vector3.UP * (climb_in * WALL_CLIMB_SPEED * climb_mult) + wall_right * (shimmy_in * WALL_SHIMMY_SPEED * climb_mult)
		var vel_err := desired_wall_vel - torso.linear_velocity
		var wall_force := vel_err * (14.5 * torso.mass)
		if wall_force.is_finite():
			torso.apply_central_force(wall_force.limit_length(240.0))

		anim_moving = absf(climb_in) > 0.05 or absf(shimmy_in) > 0.05
		anim_speed = torso.linear_velocity.length()
	elif is_moving:
		var spd_mult := (1.22 if (mech == "sprint_flow" or mech == "all_rounder") else 1.0) * (1.28 if pwr_id == "turbo_sprint" else 1.0)
		if is_sprinting and not is_crawling:
			spd_mult *= SPRINT_MULT
		var crawl_mult := (1.35 if (mech == "gecko_crawl" or mech == "all_rounder") else 1.0) * (1.42 if pwr_id == "gecko_grip" else 1.0) * (1.22 if pwr_id == "turbo_sprint" else 1.0)
		var air_mult := (1.45 if (mech == "wind_rider" or mech == "all_rounder") else 1.0) * (1.55 if pwr_id == "feather_draft" else 1.0)
		var max_spd := (CRAWL_SPEED * crawl_mult) if is_crawling else (WALK_SPEED * spd_mult)
		var accel := (CRAWL_ACCEL * crawl_mult if is_crawling else GROUND_ACCEL) if grounded else (AIR_ACCEL * air_mult)
		player.set_torso_grip(0.32 if is_crawling else 0.22, 0.65 if is_crawling else 0.35)

		var cur_horiz := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		var desired_vel := move_dir * max_spd
		var dv := desired_vel - cur_horiz
		var force := dv * (accel * 0.16) * torso.mass
		# Extra slope-climbing grip push while crawling so the young character scrambles up steep hills.
		if is_crawling and grounded:
			force += move_dir * (torso.mass * 18.0) + Vector3.UP * (torso.mass * 3.8)
		if force.is_finite():
			torso.apply_central_force(force.limit_length(280.0 if is_sprinting else 220.0))
	else:
		player.set_torso_grip(2.6 if _charging_leap else 1.9, 5.5 if _charging_leap else 3.2)
		if grounded:
			var brake := Vector3(-torso.linear_velocity.x, 0.0, -torso.linear_velocity.z) * (STOP_ACCEL * 0.12) * torso.mass
			if brake.is_finite():
				torso.apply_central_force(brake.limit_length(125.0))

	# Animate the Young character's arms & legs walking, sprinting, or scrambling!
	_animate_young_limbs(player, delta, anim_moving, is_crawling or _on_climb_wall, anim_speed)

	var bar_title := "YOUNG READY"
	var bar_ratio := clampf(horiz_speed / (WALK_SPEED * (SPRINT_MULT if is_sprinting else 1.0)), 0.0, 1.0)
	var status_txt := ""
	if _charging_leap:
		bar_title = "CLIFF-LIP LEAP (RELEASE!)" if _on_climb_wall else "CHARGE LEAP (RELEASE!)"
		bar_ratio = charge_ratio
		status_txt = "COILING LEAP %.0f%%" % (charge_ratio * 100.0)
	elif _on_climb_wall:
		bar_title = "VINE WALL CLIMB (W/S/A/D | SPACE: LEAP)"
		bar_ratio = 1.0
		status_txt = "GECKO WALL CLIMB!"
	elif is_crawling:
		bar_title = "GECKO CRAWL"
		bar_ratio = _crawl_blend
		status_txt = "GECKO CRAWL!"
	elif is_sprinting and is_moving:
		bar_title = "SPRINTING"
		status_txt = "SPRINT!"

	return {
		"bar_title": bar_title,
		"bar_ratio": bar_ratio,
		"status_text": status_txt,
		"is_bracing": is_crawling or _charging_leap or _on_climb_wall,
	}


func _animate_young_limbs(player: Node3D, delta: float, is_moving: bool, is_crawling: bool, horiz_speed: float) -> void:
	var torso: Node3D = player.torso
	if torso == null:
		return
	var anim_root := torso.get_node_or_null("VisualSkin/YoungAnimRoot") as Node3D
	if anim_root == null:
		return

	var cadence := (14.5 if is_crawling else 10.5) * clampf(horiz_speed / 4.2, 0.35, 1.45)
	if is_moving:
		_stride_phase += delta * cadence
	else:
		_stride_phase = lerpf(_stride_phase, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	var swing := sin(_stride_phase) * (0.92 if is_crawling else 0.72) if is_moving else 0.0
	var reach_forward := lerpf(0.0, 1.25, _crawl_blend)
	anim_root.position.y = lerpf(anim_root.position.y, lerpf(-0.025, 0.08, _crawl_blend), clampf(delta * 12.0, 0.0, 1.0))

	var l_arm := anim_root.get_node_or_null("LeftArmPivot") as Node3D
	var r_arm := anim_root.get_node_or_null("RightArmPivot") as Node3D
	var l_leg := anim_root.get_node_or_null("LeftLegPivot") as Node3D
	var r_leg := anim_root.get_node_or_null("RightLegPivot") as Node3D

	if l_arm != null:
		l_arm.rotation.x = reach_forward + swing
	if r_arm != null:
		r_arm.rotation.x = reach_forward - swing
	if l_leg != null:
		l_leg.rotation.x = -swing * 1.15
	if r_leg != null:
		r_leg.rotation.x = swing * 1.15


func _reset_anim_pose(player: Node3D) -> void:
	var torso: Node3D = player.torso
	if torso == null:
		return
	var anim_root := torso.get_node_or_null("VisualSkin/YoungAnimRoot") as Node3D
	if anim_root == null:
		return
	anim_root.position.y = -0.025
	for n in ["LeftArmPivot", "RightArmPivot", "LeftLegPivot", "RightLegPivot"]:
		var p := anim_root.get_node_or_null(n) as Node3D
		if p != null:
			p.rotation = Vector3.ZERO


func _get_camera_relative_input(player: Node3D) -> Vector3:
	var raw_x := 0.0
	var raw_z := 0.0
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A):
		raw_x -= 1.0
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D):
		raw_x += 1.0
	if Input.is_action_pressed("move_forward") or Input.is_key_pressed(KEY_W):
		raw_z -= 1.0
	if Input.is_action_pressed("move_back") or Input.is_key_pressed(KEY_S):
		raw_z += 1.0

	if absf(raw_x) < 0.01 and absf(raw_z) < 0.01:
		return Vector3.ZERO

	var cam: Camera3D = player.camera
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	if cam != null and is_instance_valid(cam):
		forward = -cam.global_transform.basis.z
		forward.y = 0.0
		if forward.length_squared() > 0.001:
			forward = forward.normalized()
		else:
			forward = Vector3.FORWARD
		right = cam.global_transform.basis.x
		right.y = 0.0
		if right.length_squared() > 0.001:
			right = right.normalized()
		else:
			right = Vector3.RIGHT

	var dir := right * raw_x + forward * (-raw_z)
	return dir.normalized() if dir.length_squared() > 0.001 else Vector3.ZERO


func _find_climb_wall(player: Node3D, world_pos: Vector3) -> Node3D:
	var tree := player.get_tree()
	if tree == null:
		return null
	for node in tree.get_nodes_in_group("young_climb_walls"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		var wall := node as Node3D
		if not wall.visible:
			continue
		if wall.has_method("is_point_on_climb_wall") and bool(wall.is_point_on_climb_wall(world_pos)):
			return wall
	return null


func _get_wall_right_axis(player: Node3D, wall_normal: Vector3) -> Vector3:
	var cam: Camera3D = player.camera
	if cam != null and is_instance_valid(cam):
		var cam_right := cam.global_transform.basis.x
		cam_right.y = 0.0
		var proj := cam_right - wall_normal * cam_right.dot(wall_normal)
		proj.y = 0.0
		if proj.length_squared() > 0.001:
			return proj.normalized()
	var fallback := Vector3.UP.cross(wall_normal)
	if fallback.length_squared() > 0.001:
		return fallback.normalized()
	return Vector3.RIGHT


func _is_grounded(player: Node3D, torso: RigidBody3D) -> bool:
	var world := player.get_world_3d()
	if world == null:
		return true
	var space := world.direct_space_state
	if space == null:
		return true
	var exclude: Array[RID] = [torso.get_rid()]
	var base := torso.global_position
	var offsets: Array[Vector3] = [
		Vector3.ZERO,
		Vector3(0.20, 0.0, 0.0),
		Vector3(-0.20, 0.0, 0.0),
		Vector3(0.0, 0.0, 0.20),
		Vector3(0.0, 0.0, -0.20),
	]
	for off in offsets:
		var from := base + off
		var to := from + Vector3.DOWN * 1.08
		var query := PhysicsRayQueryParameters3D.create(from, to, 5)
		query.exclude = exclude
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			return true
	return false
