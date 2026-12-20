extends Node3D
class_name WheelbarrowTool

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

## Exposed Runaway Chariot tuning parameters for rapid squad playtesting.
@export_group("Runaway Chariot")
@export var dock_range: float = 3.8
@export var crawl_speed_multiplier: float = 1.95
@export var crawl_force_multiplier: float = 2.25
@export var leg_gravity_relief: float = 0.82
@export var powered_drive_force: float = 175.0
@export var max_drive_speed: float = 15.5
@export var max_reverse_speed: float = 8.0
@export var drive_accel_gain: float = 7.5
@export var lateral_grip: float = 12.0
@export var max_lateral_grip_force: float = 260.0
@export var yaw_turn_speed: float = 2.5
@export var yaw_stiffness: float = 16.0
@export var max_yaw_torque: float = 140.0
@export var hill_hold_brake: float = 6.0
@export var follow_tether_stiffness: float = 14.0
@export var cradle_spring_stiffness: float = 155.0
@export var cradle_spring_damping: float = 18.0
@export var rider_spring_stiffness: float = 165.0
@export var rider_spring_damping: float = 20.0

@export_group("Charged Surge [HOLD SPACE] & Battering Ram [E]")
@export var turbo_forward_impulse: float = 64.0
@export var turbo_up_impulse: float = 18.0
@export var turbo_cooldown: float = 1.15
@export var ram_launch_speed: float = 36.0

@export_group("Anti-Flip Stability & Tuning")
@export var tray_mass: float = 5.5
@export var wheel_mass: float = 1.6
@export var custom_com_y: float = -0.45
@export var docked_angular_damp: float = 4.5
@export var parked_angular_damp: float = 2.6
@export var docked_linear_damp: float = 0.25
@export var parked_linear_damp: float = 0.65
@export var roll_stiffness: float = 230.0
@export var roll_damping: float = 30.0
@export var pitch_stiffness: float = 145.0
@export var pitch_damping: float = 22.0
@export var parked_stabilizer_torque: float = 68.0
@export var max_stabilizer_torque: float = 320.0
@export var max_slope_pitch_deg: float = 32.0
@export var tip_eject_angle_deg: float = 78.0
@export var spill_cooldown_sec: float = 1.25
@export var respawn_y_threshold: float = -15.0

signal cradle_state_changed(is_docked: bool)
signal spilled_out(message: String)

@onready var body: RigidBody3D = $WheelbarrowBody
@onready var wheel: RigidBody3D = $Wheel
@onready var cradle_area: Area3D = $WheelbarrowBody/CradleArea
@onready var dock_beacon: MeshInstance3D = $WheelbarrowBody/DockBeacon
@onready var turbo_glow: MeshInstance3D = $WheelbarrowBody/TurboGlow

var _spawn_body_xform: Transform3D
var _spawn_wheel_xform: Transform3D
var _beacon_mat: StandardMaterial3D
var _turbo_mat: StandardMaterial3D
var _visual_wheels: Array[Node3D] = []

var is_docked: bool = false
var _docked_player: Node3D = null
var _spill_cooldown: float = 0.0
var _turbo_flash_timer: float = 0.0
var _ram_active_timer: float = 0.0
var _surge_stabilize_timer: float = 0.0
var _undock_exception_timer: float = 0.0
var _excepted_bodies: Array[RigidBody3D] = []

var _is_grounded: bool = false
var _smoothed_ground_normal: Vector3 = Vector3.UP
var _gravity: float = 18.0


func _ready() -> void:
	add_to_group("resettable_tools")
	add_to_group("wheelbarrow_tools")
	body.add_to_group("grabbable_tool")

	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
	body.mass = tray_mass
	wheel.mass = wheel_mass

	# Low custom center of mass prevents sideways tip-overs on hills and turns.
	body.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	body.center_of_mass = Vector3(0.0, custom_com_y, 0.0)
	body.angular_damp = parked_angular_damp
	body.linear_damp = parked_linear_damp

	# Low-friction contact material so our script-driven lateral grip & drive handle traction cleanly without snagging.
	var smooth_mat := PhysicsMaterial.new()
	smooth_mat.friction = 0.08
	smooth_mat.bounce = 0.02
	body.physics_material_override = smooth_mat
	wheel.physics_material_override = smooth_mat

	_spawn_body_xform = body.global_transform
	_spawn_wheel_xform = wheel.global_transform

	_build_chariot_visual()

	_beacon_mat = StandardMaterial3D.new()
	_beacon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_beacon_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_beacon_mat.albedo_color = Color(0.25, 0.95, 0.45, 0.72)
	dock_beacon.material_override = _beacon_mat

	_turbo_mat = StandardMaterial3D.new()
	_turbo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_turbo_mat.albedo_color = Color(1.0, 0.55, 0.1, 1.0)
	turbo_glow.material_override = _turbo_mat
	turbo_glow.visible = false

	cradle_area.body_entered.connect(_on_cradle_body_entered)


func _physics_process(delta: float) -> void:
	if _spill_cooldown > 0.0:
		_spill_cooldown = maxf(0.0, _spill_cooldown - delta)

	if _surge_stabilize_timer > 0.0:
		_surge_stabilize_timer = maxf(0.0, _surge_stabilize_timer - delta)

	if _undock_exception_timer > 0.0:
		_undock_exception_timer = maxf(0.0, _undock_exception_timer - delta)
		if _undock_exception_timer <= 0.0 and not is_docked:
			_clear_player_collision_exceptions()

	if _turbo_flash_timer > 0.0:
		_turbo_flash_timer = maxf(0.0, _turbo_flash_timer - delta)
		turbo_glow.visible = _turbo_flash_timer > 0.0

	if _ram_active_timer > 0.0:
		_ram_active_timer = maxf(0.0, _ram_active_timer - delta)
		_step_battering_ram_hits()

	if body.global_position.y < respawn_y_threshold:
		if is_docked:
			undock_player("CHARIOT FELL OFF THE HILL!")
		reset_tool()
		return

	_update_ground_state(delta)

	# Damping profile: crisp & planted while riding or ramming, calm when parked.
	if _ram_active_timer > 0.0:
		body.angular_damp = 5.0
		body.linear_damp = 0.08
	elif is_docked:
		body.angular_damp = docked_angular_damp
		body.linear_damp = docked_linear_damp
	else:
		body.angular_damp = parked_angular_damp
		body.linear_damp = parked_linear_damp

	# Gentle bobbing visual beacon when waiting to be used; solid gold ring when powered up!
	var t := Time.get_ticks_msec() * 0.004
	dock_beacon.position.y = 0.95 + sin(t) * 0.08 if not is_docked else 0.72
	dock_beacon.rotation.y += delta * (3.2 if is_docked else 1.2)
	_beacon_mat.albedo_color = (
		Color(1.0, 0.85, 0.18, 0.9) if is_docked else Color(0.25, 0.95, 0.48, 0.65)
	)

	# Spin visual chariot side wheels with forward ground velocity.
	var chariot_fwd := -body.global_transform.basis.z
	var fwd_speed := body.linear_velocity.dot(chariot_fwd)
	for w_pivot in _visual_wheels:
		if is_instance_valid(w_pivot):
			w_pivot.rotate_x(-fwd_speed / 0.56 * delta)

	# Check extreme wipe-out only on severe flips (cliff tumbles / huge boulder hits).
	var up_axis := body.global_transform.basis.y
	var tilt_deg := rad_to_deg(acos(clampf(up_axis.dot(Vector3.UP), -1.0, 1.0)))

	if is_docked and is_instance_valid(_docked_player):
		if tilt_deg > tip_eject_angle_deg and _surge_stabilize_timer <= 0.0:
			undock_player("CHARIOT WIPED OUT! THIRD LEG CATAPULTED!")
			return
		_apply_docked_cradle_physics()

	# Rock-solid PD roll & pitch stabilizer (strong when riding/ramming, gentle self-righting when parked).
	_apply_roll_pitch_stabilizer()

	# Active lateral grip while grounded so the chariot tracks cleanly where you steer and never slides off cliffs.
	if _is_grounded and _ram_active_timer <= 0.0:
		_apply_lateral_grip(1.0 if is_docked else 0.45)


func _update_ground_state(delta: float) -> void:
	var world := body.get_world_3d()
	if world == null:
		_is_grounded = false
		return
	var space := world.direct_space_state
	if space == null:
		_is_grounded = false
		return

	var ray_from := body.global_position + Vector3.UP * 0.25
	var ray_to := body.global_position + Vector3.DOWN * 1.65
	var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
	query.exclude = [body.get_rid(), wheel.get_rid()]
	var hit := space.intersect_ray(query)

	if not hit.is_empty():
		_is_grounded = true
		var hit_normal: Vector3 = hit.get("normal", Vector3.UP)
		if hit_normal.y > 0.35:
			_smoothed_ground_normal = _smoothed_ground_normal.lerp(
				hit_normal.normalized(),
				clampf(delta * 10.0, 0.0, 1.0)
			).normalized()
	else:
		_is_grounded = false
		_smoothed_ground_normal = _smoothed_ground_normal.lerp(
			Vector3.UP,
			clampf(delta * 4.0, 0.0, 1.0)
		).normalized()


func _apply_roll_pitch_stabilizer() -> void:
	var basis := body.global_transform.basis
	var chariot_right := basis.x
	var chariot_up := basis.y
	var chariot_fwd := -basis.z

	var fwd_flat := Vector3(chariot_fwd.x, 0.0, chariot_fwd.z)
	if fwd_flat.length_squared() < 0.001:
		fwd_flat = Vector3.FORWARD
	else:
		fwd_flat = fwd_flat.normalized()
	var right_flat := fwd_flat.cross(Vector3.UP).normalized()

	# Project ground normal onto the vertical forward plane so roll target is ALWAYS 0 deg
	# while pitch smoothly matches the hill slope (clamped to max_slope_pitch_deg).
	var n := _smoothed_ground_normal if _is_grounded else Vector3.UP
	var target_up := n - right_flat * n.dot(right_flat)
	if target_up.length_squared() < 0.01 or target_up.y < 0.35:
		target_up = Vector3.UP
	else:
		target_up = target_up.normalized()

	var slope_rad := acos(clampf(target_up.dot(Vector3.UP), -1.0, 1.0))
	var max_pitch_rad := deg_to_rad(max_slope_pitch_deg)
	if slope_rad > max_pitch_rad:
		var p_axis := Vector3.UP.cross(target_up)
		if p_axis.length_squared() > 0.001:
			target_up = Vector3.UP.rotated(p_axis.normalized(), max_pitch_rad)

	var tilt_err := chariot_up.cross(target_up)
	if chariot_up.dot(target_up) < 0.0:
		# Inverted: produce full restorative torque to self-right cleanly.
		tilt_err = tilt_err.normalized() if tilt_err.length_squared() > 0.001 else chariot_fwd

	var ang_vel := body.angular_velocity
	var roll_err := tilt_err.dot(chariot_fwd)
	var roll_vel := ang_vel.dot(chariot_fwd)
	var pitch_err := tilt_err.dot(chariot_right)
	var pitch_vel := ang_vel.dot(chariot_right)

	var r_k: float
	var r_d: float
	var p_k: float
	var p_d: float
	if is_docked or _ram_active_timer > 0.0:
		var master_mult := 1.35 if _has_chariot_master() else 1.0
		var surge_mult := 1.4 if _surge_stabilize_timer > 0.0 else 1.0
		r_k = roll_stiffness * master_mult * surge_mult
		r_d = roll_damping * surge_mult
		p_k = pitch_stiffness * master_mult * surge_mult
		p_d = pitch_damping * surge_mult
	else:
		r_k = parked_stabilizer_torque
		r_d = 12.0
		p_k = parked_stabilizer_torque * 0.75
		p_d = 10.0

	var roll_torque := clampf(roll_err * r_k - roll_vel * r_d, -max_stabilizer_torque, max_stabilizer_torque)
	var pitch_torque := clampf(pitch_err * p_k - pitch_vel * p_d, -max_stabilizer_torque, max_stabilizer_torque)
	body.apply_torque(chariot_fwd * roll_torque + chariot_right * pitch_torque)


func _apply_lateral_grip(strength_scale: float) -> void:
	var chariot_right := body.global_transform.basis.x
	chariot_right.y = 0.0
	if chariot_right.length_squared() < 0.001:
		return
	chariot_right = chariot_right.normalized()

	var side_speed := body.linear_velocity.dot(chariot_right)
	var grip_force := -chariot_right * (side_speed * lateral_grip * body.mass * strength_scale)

	# Counteract sideways gravity pull on slanted ledges while riding.
	if is_docked:
		var side_slope := _smoothed_ground_normal.dot(chariot_right)
		grip_force -= chariot_right * (side_slope * _gravity * body.mass * 1.1)

	body.apply_central_force(grip_force.limit_length(max_lateral_grip_force))


func _has_chariot_master() -> bool:
	return (
		is_docked
		and is_instance_valid(_docked_player)
		and _docked_player.has_method("get_active_age_powerup_id")
		and str(_docked_player.get_active_age_powerup_id()) == "chariot_master"
	)


func _get_drive_forward() -> Vector3:
	var chariot_fwd := -body.global_transform.basis.z
	if _is_grounded:
		var slope_fwd := chariot_fwd - _smoothed_ground_normal * chariot_fwd.dot(_smoothed_ground_normal)
		if slope_fwd.length_squared() > 0.01:
			return slope_fwd.normalized()
	var flat_fwd := Vector3(chariot_fwd.x, 0.0, chariot_fwd.z)
	return flat_fwd.normalized() if flat_fwd.length_squared() > 0.01 else Vector3.FORWARD


func _add_player_collision_exceptions(player: Node3D) -> void:
	_clear_player_collision_exceptions()
	var limbs: Array = [player.torso, player.giant_thigh, player.broken_shin, player.giant_foot]
	for limb in limbs:
		if limb is RigidBody3D and is_instance_valid(limb):
			var rb := limb as RigidBody3D
			body.add_collision_exception_with(rb)
			wheel.add_collision_exception_with(rb)
			_excepted_bodies.append(rb)


func _clear_player_collision_exceptions() -> void:
	for rb in _excepted_bodies:
		if is_instance_valid(rb):
			body.remove_collision_exception_with(rb)
			wheel.remove_collision_exception_with(rb)
	_excepted_bodies.clear()


func _on_cradle_body_entered(entered_body: Node3D) -> void:
	# Effortless auto-dock when you drop your giant shin/foot into the wide tray!
	if is_docked or _spill_cooldown > 0.0 or _ram_active_timer > 0.0:
		return
	if entered_body is RigidBody3D and entered_body.name in ["BrokenShin", "GiantFoot"]:
		var player := entered_body.get_parent()
		if player and player.has_method("dock_into_wheelbarrow"):
			player.dock_into_wheelbarrow(self)


func is_player_in_dock_range(player_pos: Vector3) -> bool:
	if is_docked or _spill_cooldown > 0.0:
		return false
	return body.global_position.distance_to(player_pos) <= dock_range


func dock_player(player: Node3D) -> bool:
	if is_docked or _spill_cooldown > 0.0:
		return false
	_docked_player = player
	is_docked = true
	_undock_exception_timer = 0.0
	_surge_stabilize_timer = 0.45

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	# Exclude player limbs from colliding with the chariot walls so Jolt joints never cause jitter or tip-overs.
	_add_player_collision_exceptions(player)

	# Aim chariot along camera forward (or torso forward if no camera rig).
	var forward_flat := -torso.global_transform.basis.z
	if player.get("camera_rig") != null and is_instance_valid(player.camera_rig) and player.camera_rig.has_method("get_flat_basis"):
		var cam_basis: Basis = player.camera_rig.get_flat_basis()
		forward_flat = -cam_basis.z
	forward_flat.y = 0.0
	forward_flat = forward_flat.normalized() if forward_flat.length_squared() > 0.01 else Vector3.FORWARD

	# Raycast down to seat the chariot cleanly on the terrain surface with zero overlap.
	var target_wb_pos := torso.global_position + Vector3(0.0, 0.35, 0.0)
	var ground_n := Vector3.UP
	var world := body.get_world_3d()
	if world != null and world.direct_space_state != null:
		var q := PhysicsRayQueryParameters3D.create(
			torso.global_position + Vector3.UP * 1.5,
			torso.global_position + Vector3.DOWN * 3.5,
			1
		)
		var hit := world.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var hit_pos: Vector3 = hit.get("position", torso.global_position)
			target_wb_pos = Vector3(torso.global_position.x, hit_pos.y + 0.90, torso.global_position.z)
			var hn: Vector3 = hit.get("normal", Vector3.UP)
			if hn.y > 0.35:
				ground_n = hn.normalized()

	var yaw := atan2(-forward_flat.x, -forward_flat.z)
	var upright_basis := Basis(Vector3.UP, yaw)

	body.can_sleep = false
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.global_transform = Transform3D(upright_basis, target_wb_pos)

	wheel.linear_velocity = Vector3.ZERO
	wheel.angular_velocity = Vector3.ZERO
	wheel.global_transform = Transform3D(upright_basis, body.to_global(Vector3(0.0, -0.48, 0.72)))

	# Seat rider & giant third leg cleanly inside the chariot deck.
	torso.linear_velocity = Vector3.ZERO
	torso.angular_velocity = Vector3.ZERO
	torso.global_position = body.to_global(Vector3(0.0, 0.72, -0.35))

	thigh.linear_velocity = Vector3.ZERO
	thigh.angular_velocity = Vector3.ZERO
	thigh.global_position = body.to_global(Vector3(0.0, 0.56, -0.05))

	shin.linear_velocity = Vector3.ZERO
	shin.angular_velocity = Vector3.ZERO
	shin.global_position = body.to_global(Vector3(0.0, 0.44, 0.22))

	foot.linear_velocity = Vector3.ZERO
	foot.angular_velocity = Vector3.ZERO
	foot.global_position = body.to_global(Vector3(0.0, 0.48, 0.62))

	_smoothed_ground_normal = ground_n
	_is_grounded = true

	cradle_state_changed.emit(true)
	return true


func undock_player(reason: String = "") -> void:
	if not is_docked:
		return
	var prev_player := _docked_player
	is_docked = false
	_docked_player = null
	_spill_cooldown = spill_cooldown_sec
	_undock_exception_timer = 0.38
	turbo_glow.visible = false
	body.can_sleep = true

	# Clean voluntary dismount: gentle hop up & clear of the chariot walls with zero physics pop.
	if reason.is_empty() and is_instance_valid(prev_player):
		var right_flat := body.global_transform.basis.x
		right_flat.y = 0.0
		right_flat = right_flat.normalized() if right_flat.length_squared() > 0.01 else Vector3.RIGHT
		var hop_vel := Vector3.UP * 3.8 + right_flat * 2.0
		for limb in [prev_player.torso, prev_player.giant_thigh, prev_player.broken_shin, prev_player.giant_foot]:
			if limb is RigidBody3D and is_instance_valid(limb):
				(limb as RigidBody3D).linear_velocity = body.linear_velocity * 0.35 + hop_vel

	if prev_player and prev_player.has_method("on_wheelbarrow_undocked"):
		prev_player.on_wheelbarrow_undocked(self, reason)

	cradle_state_changed.emit(false)
	if not reason.is_empty():
		spilled_out.emit(reason)


func _apply_docked_cradle_physics() -> void:
	var torso: RigidBody3D = _docked_player.torso
	var thigh: RigidBody3D = _docked_player.giant_thigh
	var shin: RigidBody3D = _docked_player.broken_shin
	var foot: RigidBody3D = _docked_player.giant_foot

	# Anti-gravity support: chariot bears the rider & giant third leg's weight cleanly!
	for limb in [torso, thigh, shin, foot]:
		if is_instance_valid(limb):
			limb.apply_central_force(Vector3.UP * limb.mass * _gravity * leg_gravity_relief)

	# Smoothly keep rider torso & giant broken leg cradled in the moving chariot deck.
	_pull_limb_to_anchor(torso, body.to_global(Vector3(0.0, 0.72, -0.35)), 1.0, rider_spring_stiffness, rider_spring_damping)
	_pull_limb_to_anchor(shin, body.to_global(Vector3(0.0, 0.44, 0.22)), 1.0, cradle_spring_stiffness, cradle_spring_damping)
	_pull_limb_to_anchor(foot, body.to_global(Vector3(0.0, 0.48, 0.62)), 0.9, cradle_spring_stiffness, cradle_spring_damping)


func _pull_limb_to_anchor(
	limb: RigidBody3D,
	anchor_world: Vector3,
	scale_factor: float,
	stiffness: float = -1.0,
	damping: float = -1.0
) -> void:
	if not is_instance_valid(limb):
		return
	var k := stiffness if stiffness > 0.0 else cradle_spring_stiffness
	var d := damping if damping > 0.0 else cradle_spring_damping
	var diff := anchor_world - limb.global_position
	var rel_vel := limb.linear_velocity - body.linear_velocity
	var force := (diff * k - rel_vel * d) * scale_factor
	limb.apply_central_force(force.limit_length(340.0))


func drive_with_player(move_dir: Vector3, _torso_pos: Vector3, is_bracing: bool) -> void:
	if not is_docked:
		return

	if is_bracing:
		body.linear_damp = 5.0
		return

	if move_dir.length_squared() > 0.01:
		var flat_dir := Vector3(move_dir.x, 0.0, move_dir.z).normalized()
		var target_yaw := atan2(-flat_dir.x, -flat_dir.z)
		var yaw_err := wrapf(target_yaw - body.global_rotation.y, -PI, PI)
		var steer_x := clampf(-yaw_err * 1.5, -1.0, 1.0)
		apply_rider_control(steer_x, 1.0, Basis.IDENTITY)
	else:
		apply_rider_control(0.0, 0.0, Basis.IDENTITY)


func apply_rider_control(steer_x: float, drive_z: float, _cam_basis: Basis) -> void:
	## Rock-solid arcade war-chariot control: crisp yaw steering + strong uphill drive + hill-hold!
	if not is_docked:
		return

	var spd_mult := 1.25 if _has_chariot_master() else 1.0
	var drive_fwd := _get_drive_forward()
	var current_fwd_speed := body.linear_velocity.dot(drive_fwd)

	# 1. Strong, smooth uphill forward/reverse drive with slope gravity compensation.
	if absf(drive_z) > 0.05:
		var target_speed := (max_drive_speed * spd_mult) if drive_z > 0.0 else -max_reverse_speed
		target_speed *= absf(drive_z)
		var speed_err := target_speed - current_fwd_speed
		var control_scale := 1.0 if _is_grounded else 0.25
		var drive_force := clampf(
			speed_err * drive_accel_gain * body.mass * control_scale,
			-powered_drive_force * 1.15,
			powered_drive_force * 1.35 * spd_mult
		)
		# Uphill gravity assist so steep slopes climb cleanly without stalling.
		if _is_grounded and drive_z > 0.05:
			var uphill_sin := maxf(0.0, drive_fwd.y)
			drive_force += uphill_sin * _gravity * body.mass * 1.2
		body.apply_central_force(drive_fwd * drive_force)
	elif _is_grounded:
		# Gentle hill-hold / rolling brake when no throttle is held so you don't slide back off ledges.
		var brake_force := -drive_fwd * (current_fwd_speed * hill_hold_brake * body.mass)
		var uphill_sin := maxf(0.0, drive_fwd.y)
		if absf(current_fwd_speed) < 3.0:
			brake_force += drive_fwd * (uphill_sin * _gravity * body.mass * 0.95)
		body.apply_central_force(brake_force.limit_length(powered_drive_force * 0.9))

	# 2. Responsive PD yaw steering (smooth turning on A/D, zero spin-out when released!).
	var target_yaw_rate := -steer_x * yaw_turn_speed
	var current_yaw_rate := body.angular_velocity.dot(Vector3.UP)
	var yaw_torque := clampf(
		(target_yaw_rate - current_yaw_rate) * yaw_stiffness * body.mass,
		-max_yaw_torque,
		max_yaw_torque
	)
	body.apply_torque(Vector3.UP * yaw_torque)


func trigger_turbo_surge(move_dir: Vector3, arg2: Variant = 1.0, arg3: Variant = null) -> void:
	if not is_docked:
		return
	var charge_ratio := 1.0
	var torso: RigidBody3D = _docked_player.torso if is_instance_valid(_docked_player) else null
	if arg2 is float or arg2 is int:
		charge_ratio = clampf(float(arg2), 0.25, 1.0)
	if arg3 is RigidBody3D:
		torso = arg3 as RigidBody3D

	# Surge straight along the chariot's own forward heading (projected on slope when grounded).
	var dir := _get_drive_forward()
	if dir.length_squared() < 0.01:
		dir = move_dir
		dir.y = 0.0
		dir = dir.normalized() if dir.length_squared() > 0.01 else Vector3.FORWARD

	# Cancel any stray lateral drift or roll/pitch spin so turbo surge tracks laser-straight!
	var chariot_right := body.global_transform.basis.x
	chariot_right.y = 0.0
	if chariot_right.length_squared() > 0.01:
		chariot_right = chariot_right.normalized()
		body.linear_velocity -= chariot_right * body.linear_velocity.dot(chariot_right)
	body.angular_velocity = Vector3.ZERO

	var fwd_imp := turbo_forward_impulse * lerpf(0.50, 1.18, charge_ratio)
	var up_imp := turbo_up_impulse * lerpf(0.35, 1.0, charge_ratio)
	var surge := dir * fwd_imp + Vector3.UP * up_imp
	body.apply_central_impulse(surge)

	var delta_v := surge / maxf(body.mass, 0.5)
	if is_instance_valid(torso):
		torso.apply_central_impulse(delta_v * torso.mass * 0.92)
	if is_instance_valid(_docked_player):
		for limb in [_docked_player.giant_thigh, _docked_player.broken_shin, _docked_player.giant_foot]:
			if limb is RigidBody3D and is_instance_valid(limb):
				(limb as RigidBody3D).apply_central_impulse(delta_v * (limb as RigidBody3D).mass * 0.88)

	_surge_stabilize_timer = 0.65
	_turbo_flash_timer = 0.48
	turbo_glow.visible = true


func launch_as_battering_ram(dir: Vector3) -> void:
	var launch_dir := dir
	launch_dir.y = 0.06
	launch_dir = launch_dir.normalized() if launch_dir.length_squared() > 0.01 else Vector3.FORWARD

	# Align chariot straight along launch_dir with zero roll/spin before launching!
	var flat_dir := Vector3(launch_dir.x, 0.0, launch_dir.z).normalized()
	var yaw := atan2(-flat_dir.x, -flat_dir.z)
	body.global_transform = Transform3D(Basis(Vector3.UP, yaw), body.global_position + Vector3.UP * 0.12)
	body.angular_velocity = Vector3.ZERO

	undock_player("")
	body.linear_velocity = launch_dir * ram_launch_speed
	_ram_active_timer = 1.8
	_surge_stabilize_timer = 1.8
	_turbo_flash_timer = 1.2
	turbo_glow.visible = true


func _step_battering_ram_hits() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var pos := body.global_position
	var vel := body.linear_velocity
	if vel.length() < 6.0:
		_ram_active_timer = 0.0
		return
	var dir := vel.normalized()
	dir.y = 0.45
	dir = dir.normalized()

	for m in tree.get_nodes_in_group("themed_monsters"):
		if m is Node3D and is_instance_valid(m):
			if (m as Node3D).global_position.distance_to(pos) <= 2.3 and m.has_method("receive_cast_punt"):
				m.receive_cast_punt(dir * 52.0)

	for b in tree.get_nodes_in_group("rolling_boulders"):
		if b is RigidBody3D and is_instance_valid(b):
			var rb := b as RigidBody3D
			if rb.global_position.distance_to(pos) <= 2.6:
				rb.apply_central_impulse(dir * (48.0 * rb.mass))


func _build_chariot_visual() -> void:
	## Replaces the old boxy wheelbarrow meshes with a sculpted 2-wheeled Golden War Chariot!
	for child in body.get_children():
		if child is MeshInstance3D and child != dock_beacon and child != turbo_glow:
			(child as MeshInstance3D).visible = false
	for child in wheel.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false

	_visual_wheels.clear()
	var root := Node3D.new()
	root.name = "ChariotVisual"
	body.add_child(root)

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.46, 0.24, 0.12)
	wood_mat.roughness = 0.72
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.95, 0.76, 0.24)
	gold_mat.metallic = 0.82
	gold_mat.roughness = 0.26
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.22, 0.23, 0.26)
	iron_mat.metallic = 0.78
	iron_mat.roughness = 0.35

	# Sculpted beveled chariot deck & side walls
	_add_chariot_part(root, HighPolyMeshKit.make_beveled_box(Vector3(1.45, 0.16, 1.75), 0.04), Vector3(0.0, 0.08, 0.0), wood_mat)
	_add_chariot_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.12, 0.78, 1.62), 0.03), Vector3(-0.70, 0.48, -0.05), wood_mat)
	_add_chariot_part(root, HighPolyMeshKit.make_beveled_box(Vector3(0.12, 0.78, 1.62), 0.03), Vector3(0.70, 0.48, -0.05), wood_mat)
	# Curved gilded front shield prow
	_add_chariot_part(root, HighPolyMeshKit.make_curved_arch(1.48, 0.88, 0.14, 0.24, 14), Vector3(0.0, 0.16, -0.84), gold_mat)
	# Twin golden war-ram horns at the front!
	_add_chariot_part(root, HighPolyMeshKit.make_horn(0.10, 0.72, 0.28, 10), Vector3(-0.56, 0.32, -0.92), gold_mat, Vector3(-75.0, 12.0, 0.0))
	_add_chariot_part(root, HighPolyMeshKit.make_horn(0.10, 0.72, 0.28, 10), Vector3(0.56, 0.32, -0.92), gold_mat, Vector3(-75.0, -12.0, 0.0))

	# Twin spoked golden-rimmed side chariot wheels (left & right) mounted on rotating pivots!
	var spoke_mesh := BoxMesh.new()
	spoke_mesh.size = Vector3(0.06, 0.96, 0.06)
	for sx in [-0.88, 0.88]:
		var w_pivot := Node3D.new()
		w_pivot.position = Vector3(sx, -0.06, 0.05)
		root.add_child(w_pivot)
		_visual_wheels.append(w_pivot)

		_add_chariot_part(w_pivot, HighPolyMeshKit.make_torus(0.56, 0.075, 22, 10), Vector3.ZERO, gold_mat, Vector3(0.0, 0.0, 90.0))
		_add_chariot_part(w_pivot, HighPolyMeshKit.make_torus(0.46, 0.035, 18, 8), Vector3.ZERO, iron_mat, Vector3(0.0, 0.0, 90.0))
		var hub := CylinderMesh.new()
		hub.top_radius = 0.12
		hub.bottom_radius = 0.12
		hub.height = 0.22
		hub.radial_segments = 16
		_add_chariot_part(w_pivot, hub, Vector3.ZERO, gold_mat, Vector3(0.0, 0.0, 90.0))
		for deg in [0.0, 45.0, 90.0, 135.0]:
			_add_chariot_part(w_pivot, spoke_mesh, Vector3.ZERO, iron_mat, Vector3(deg, 0.0, 0.0))


func _add_chariot_part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


func reset_tool() -> void:
	if is_docked:
		undock_player("")
	_clear_player_collision_exceptions()
	_undock_exception_timer = 0.0
	_spill_cooldown = 0.0
	_turbo_flash_timer = 0.0
	_ram_active_timer = 0.0
	_surge_stabilize_timer = 0.0
	_smoothed_ground_normal = Vector3.UP
	turbo_glow.visible = false
	body.can_sleep = true
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.global_transform = _spawn_body_xform
	wheel.linear_velocity = Vector3.ZERO
	wheel.angular_velocity = Vector3.ZERO
	wheel.global_transform = _spawn_wheel_xform
