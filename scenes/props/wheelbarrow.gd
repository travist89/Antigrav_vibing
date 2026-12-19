extends Node3D
class_name WheelbarrowTool

## Exposed power-up tuning parameters for rapid squad playtesting.
@export_group("Wheelbarrow Power-Up")
@export var dock_range: float = 3.8
@export var crawl_speed_multiplier: float = 1.95
@export var crawl_force_multiplier: float = 2.25
@export var leg_gravity_relief: float = 0.78
@export var powered_drive_force: float = 115.0
@export var follow_tether_stiffness: float = 42.0
@export var cradle_spring_stiffness: float = 155.0
@export var cradle_spring_damping: float = 16.0

@export_group("Turbo Surge [SPACE]")
@export var turbo_forward_impulse: float = 54.0
@export var turbo_up_impulse: float = 24.0
@export var turbo_cooldown: float = 1.35

@export_group("Stability & Comedy Spill-Out")
@export var tray_mass: float = 4.2
@export var wheel_mass: float = 1.8
@export var upright_stabilizer_torque: float = 24.0
@export var docked_stabilizer_torque: float = 48.0
@export var tip_eject_angle_deg: float = 65.0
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

var is_docked: bool = false
var _docked_player: Node3D = null
var _spill_cooldown: float = 0.0
var _turbo_flash_timer: float = 0.0
var _gravity: float = 18.0


func _ready() -> void:
	add_to_group("resettable_tools")
	add_to_group("wheelbarrow_tools")
	body.add_to_group("grabbable_tool")

	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
	body.mass = tray_mass
	wheel.mass = wheel_mass
	_spawn_body_xform = body.global_transform
	_spawn_wheel_xform = wheel.global_transform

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

	if _turbo_flash_timer > 0.0:
		_turbo_flash_timer = maxf(0.0, _turbo_flash_timer - delta)
		turbo_glow.visible = _turbo_flash_timer > 0.0

	if body.global_position.y < respawn_y_threshold:
		if is_docked:
			undock_player("WHEELBARROW FELL OFF THE HILL!")
		reset_tool()
		return

	# Gentle bobbing visual beacon when waiting to be used; solid gold ring when powered up!
	var t := Time.get_ticks_msec() * 0.004
	dock_beacon.position.y = 0.95 + sin(t) * 0.08 if not is_docked else 0.72
	dock_beacon.rotation.y += delta * (3.2 if is_docked else 1.2)
	_beacon_mat.albedo_color = (
		Color(1.0, 0.85, 0.18, 0.9) if is_docked else Color(0.25, 0.95, 0.48, 0.65)
	)

	# Upright gyro stabilizer (stronger when docked so slopes feel awesome,
	# while big sideways boulder hits still tip you over for comedy!).
	var up_axis := body.global_transform.basis.y
	var tilt_deg := rad_to_deg(acos(clampf(up_axis.dot(Vector3.UP), -1.0, 1.0)))

	if is_docked and is_instance_valid(_docked_player):
		if tilt_deg > tip_eject_angle_deg:
			undock_player("WHEELBARROW TIPPED! THIRD LEG SPILLED OUT!")
			return
		_apply_docked_cradle_physics()

	if up_axis.dot(Vector3.UP) > 0.25:
		var tilt_axis := up_axis.cross(Vector3.UP)
		var stab := docked_stabilizer_torque if is_docked else upright_stabilizer_torque
		body.apply_torque(tilt_axis * stab)


func _on_cradle_body_entered(entered_body: Node3D) -> void:
	# Effortless auto-dock when you drop your giant shin/foot into the wide tray!
	if is_docked or _spill_cooldown > 0.0:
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

	# Right the wheelbarrow cleanly behind/under the player's leg if it was tipped over!
	var torso: RigidBody3D = player.torso
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	var forward_flat := -torso.global_transform.basis.z
	forward_flat.y = 0.0
	if forward_flat.length_squared() < 0.01:
		forward_flat = Vector3.FORWARD
	else:
		forward_flat = forward_flat.normalized()

	var yaw := atan2(-forward_flat.x, -forward_flat.z)
	var upright_basis := Basis(Vector3.UP, yaw)
	var target_wb_pos := torso.global_position - forward_flat * 1.85 + Vector3(0.0, 0.35, 0.0)

	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.global_transform = Transform3D(upright_basis, target_wb_pos)

	wheel.linear_velocity = Vector3.ZERO
	wheel.angular_velocity = Vector3.ZERO
	wheel.global_transform = Transform3D(upright_basis, body.to_global(Vector3(0.0, -0.48, 0.72)))

	# Snap the giant broken shin & foot comfortably right into the tray!
	shin.linear_velocity = Vector3.ZERO
	shin.angular_velocity = Vector3.ZERO
	shin.global_position = body.to_global(Vector3(0.0, 0.45, 0.0))

	foot.linear_velocity = Vector3.ZERO
	foot.angular_velocity = Vector3.ZERO
	foot.global_position = body.to_global(Vector3(0.0, 0.5, 0.65))

	cradle_state_changed.emit(true)
	return true


func undock_player(reason: String = "") -> void:
	if not is_docked:
		return
	var prev_player := _docked_player
	is_docked = false
	_docked_player = null
	_spill_cooldown = spill_cooldown_sec
	turbo_glow.visible = false

	if prev_player and prev_player.has_method("on_wheelbarrow_undocked"):
		prev_player.on_wheelbarrow_undocked(self, reason)

	cradle_state_changed.emit(false)
	if not reason.is_empty():
		spilled_out.emit(reason)


func _apply_docked_cradle_physics() -> void:
	var thigh: RigidBody3D = _docked_player.giant_thigh
	var shin: RigidBody3D = _docked_player.broken_shin
	var foot: RigidBody3D = _docked_player.giant_foot

	# Anti-gravity wheel support: wheelbarrow bears 78% of the giant third leg's weight!
	for limb in [thigh, shin, foot]:
		limb.apply_central_force(Vector3.UP * limb.mass * _gravity * leg_gravity_relief)

	# Keep broken shin & giant foot snugly cradled inside the moving tray.
	_pull_limb_to_anchor(shin, body.to_global(Vector3(0.0, 0.46, -0.05)), 1.0)
	_pull_limb_to_anchor(foot, body.to_global(Vector3(0.0, 0.5, 0.68)), 0.85)


func _pull_limb_to_anchor(limb: RigidBody3D, anchor_world: Vector3, scale_factor: float) -> void:
	var diff := anchor_world - limb.global_position
	var rel_vel := limb.linear_velocity - body.linear_velocity
	var force := (diff * cradle_spring_stiffness - rel_vel * cradle_spring_damping) * scale_factor
	limb.apply_central_force(force.limit_length(320.0))


func drive_with_player(move_dir: Vector3, torso_pos: Vector3, is_bracing: bool) -> void:
	if not is_docked:
		return

	if is_bracing:
		body.linear_damp = 5.0
		return
	body.linear_damp = 0.45

	# Powered wheelbarrow motor assist! Helps you haul your giant leg straight up steep ramps!
	if move_dir.length_squared() > 0.01:
		var drive_vec := (move_dir + Vector3.UP * 0.22).normalized()
		body.apply_central_force(drive_vec * powered_drive_force)

		# Smoothly align wheelbarrow yaw with your crawl direction so the wheel tracks straight.
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		var yaw_err := wrapf(target_yaw - body.global_rotation.y, -PI, PI)
		body.apply_torque(Vector3.UP * yaw_err * 18.0)

		# Keep wheelbarrow trailing neatly behind your stubby body so you don't outrun it.
		var desired_pos := torso_pos - move_dir * 1.85
		var horiz_err := Vector3(desired_pos.x - body.global_position.x, 0.0, desired_pos.z - body.global_position.z)
		if horiz_err.length() > 0.4:
			body.apply_central_force(horiz_err.limit_length(2.5) * follow_tether_stiffness)


func trigger_turbo_surge(move_dir: Vector3, cam_basis: Basis, torso: RigidBody3D) -> void:
	if not is_docked:
		return
	var dir := move_dir if move_dir.length_squared() > 0.01 else (-cam_basis.z)
	dir.y = 0.0
	dir = dir.normalized()

	var surge := dir * turbo_forward_impulse + Vector3.UP * turbo_up_impulse
	body.apply_central_impulse(surge)
	torso.apply_central_impulse(dir * (turbo_forward_impulse * 0.55) + Vector3.UP * (turbo_up_impulse * 0.5))

	if is_instance_valid(_docked_player):
		_docked_player.broken_shin.apply_central_impulse(surge * 0.65)
		_docked_player.giant_foot.apply_central_impulse(surge * 0.55)

	_turbo_flash_timer = 0.45
	turbo_glow.visible = true


func reset_tool() -> void:
	if is_docked:
		undock_player("")
	_spill_cooldown = 0.0
	_turbo_flash_timer = 0.0
	turbo_glow.visible = false
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.global_transform = _spawn_body_xform
	wheel.linear_velocity = Vector3.ZERO
	wheel.angular_velocity = Vector3.ZERO
	wheel.global_transform = _spawn_wheel_xform
