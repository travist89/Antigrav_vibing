extends Node3D
class_name BrokenLegPlayer

## Exposed physics tuning parameters for rapid squad playtesting.
@export_group("Stubby Body Controls")
@export var crawl_force: float = 55.0
@export var crawl_max_speed: float = 5.5
@export var air_control_factor: float = 0.25
@export var upright_torque_strength: float = 16.0
@export var normal_torso_friction: float = 0.75
@export var brace_torso_friction: float = 2.6
@export var brace_linear_damp: float = 5.5

@export_group("Giant Broken Leg Physics")
@export var torso_mass: float = 2.4
@export var thigh_mass: float = 4.8
@export var shin_mass: float = 6.2
@export var foot_mass: float = 3.8
@export var heave_up_impulse: float = 42.0
@export var heave_pull_impulse: float = 36.0
@export var heave_cooldown: float = 1.15
@export var leg_swing_force: float = 42.0
@export var drag_tether_assist: float = 22.0

@export_group("Tumble & Respawn")
@export var fall_drop_for_tumble: float = 3.5
@export var respawn_y_threshold: float = -12.0

signal stats_updated(altitude: float, best_altitude: float, tumbles: int, heave_ready_ratio: float, is_bracing: bool)
signal summit_reached()

@onready var torso: RigidBody3D = $Torso
@onready var giant_thigh: RigidBody3D = $GiantThigh
@onready var broken_shin: RigidBody3D = $BrokenShin
@onready var giant_foot: RigidBody3D = $GiantFoot
@onready var camera_rig: Node3D = $CameraRig

var _spawn_transforms: Dictionary = {}
var _torso_mat: PhysicsMaterial
var _heave_timer: float = 0.0
var _best_altitude: float = 0.0
var _peak_since_tumble: float = 0.0
var _tumbles: int = 0
var _won: bool = false
var _start_y: float = 0.0


func _ready() -> void:
	_apply_masses()
	_torso_mat = PhysicsMaterial.new()
	_torso_mat.friction = normal_torso_friction
	_torso_mat.bounce = 0.05
	torso.physics_material_override = _torso_mat

	for body in _all_bodies():
		_spawn_transforms[body] = body.global_transform
	_start_y = torso.global_position.y


func _apply_masses() -> void:
	torso.mass = torso_mass
	giant_thigh.mass = thigh_mass
	broken_shin.mass = shin_mass
	giant_foot.mass = foot_mass


func _all_bodies() -> Array[RigidBody3D]:
	return [torso, giant_thigh, broken_shin, giant_foot]


func _physics_process(delta: float) -> void:
	if _heave_timer > 0.0:
		_heave_timer = maxf(0.0, _heave_timer - delta)

	if Input.is_action_just_pressed("reset_player"):
		respawn()
		return

	var is_bracing := Input.is_action_pressed("brace")
	var grounded := _is_torso_grounded()

	# Update torso grip when bracing so you can anchor yourself before heaving the giant leg.
	_torso_mat.friction = brace_torso_friction if is_bracing else normal_torso_friction
	torso.linear_damp = brace_linear_damp if (is_bracing and grounded) else 0.9

	# Movement relative to camera yaw.
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis: Basis = camera_rig.get_flat_basis() if camera_rig.has_method("get_flat_basis") else Basis.IDENTITY
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	if move_dir.length_squared() > 0.01 and not is_bracing:
		var control := 1.0 if grounded else air_control_factor
		var horiz_vel := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < crawl_max_speed:
			torso.apply_central_force(move_dir * crawl_force * control)
		# Subtle forward crawl hop to feel like a stubby guy scrambling uphill.
		if grounded:
			torso.apply_central_force(Vector3.UP * 8.0)

		# Gently steer stubby torso to face crawl direction while staying mostly upright.
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		var current_yaw := torso.global_rotation.y
		var yaw_err := wrapf(target_yaw - current_yaw, -PI, PI)
		torso.apply_torque(Vector3.UP * yaw_err * 6.0)

	# Keep the stubby torso trying to stay upright (fights flopping onto its face).
	var up_axis := torso.global_transform.basis.y
	var tilt_axis := up_axis.cross(Vector3.UP)
	torso.apply_torque(tilt_axis * upright_torque_strength)

	# Q/E whips the giant broken leg sideways to hook over ledges or un-snag it.
	var swing_input := Input.get_axis("swing_left", "swing_right")
	if absf(swing_input) > 0.01:
		var right_dir := cam_basis.x
		var swing_vec := right_dir * swing_input * leg_swing_force
		broken_shin.apply_central_force(swing_vec)
		giant_foot.apply_central_force(swing_vec * 0.85)
		# Small comedy counter-force on the stubby torso.
		torso.apply_central_force(-swing_vec * 0.25)

	# SPACE heaves/yanks the giant broken leg upward & toward your stubby body!
	if Input.is_action_just_pressed("heave_leg") and _heave_timer <= 0.0:
		_perform_leg_heave(cam_basis, is_bracing)

	# Gentle tension assist when crawling uphill so the leg stretches & drags instead of stalling forever.
	if move_dir.length_squared() > 0.01 and grounded:
		var to_torso := (torso.global_position - broken_shin.global_position)
		if to_torso.length() > 1.8:
			broken_shin.apply_central_force(to_torso.normalized() * drag_tether_assist)

	_track_progress_and_tumbles(is_bracing)


func _perform_leg_heave(cam_basis: Basis, is_bracing: bool) -> void:
	_heave_timer = heave_cooldown
	var forward_dir := -cam_basis.z
	var anchor_boost := 1.25 if is_bracing else 1.0

	var to_torso_shin := (torso.global_position + Vector3.UP * 0.8 - broken_shin.global_position).normalized()
	var to_torso_foot := (torso.global_position + Vector3.UP * 1.0 - giant_foot.global_position).normalized()

	giant_thigh.apply_central_impulse((Vector3.UP * 0.65 + forward_dir * 0.35) * heave_up_impulse * 0.45 * anchor_boost)
	broken_shin.apply_central_impulse((Vector3.UP * heave_up_impulse + to_torso_shin * heave_pull_impulse) * 0.65 * anchor_boost)
	giant_foot.apply_central_impulse((Vector3.UP * heave_up_impulse * 0.85 + to_torso_foot * heave_pull_impulse * 0.75) * 0.55 * anchor_boost)

	# Newton's third law slapstick recoil if you didn't brace!
	if not is_bracing:
		torso.apply_central_impulse(-forward_dir * 6.5 + Vector3.DOWN * 3.0)


func _is_torso_grounded() -> bool:
	var space_state := get_world_3d().direct_space_state
	var origin := torso.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 0.75, 1)
	var hit := space_state.intersect_ray(query)
	return not hit.is_empty()


func _track_progress_and_tumbles(is_bracing: bool) -> void:
	var altitude := maxf(0.0, torso.global_position.y - _start_y)
	if altitude > _best_altitude:
		_best_altitude = altitude
	if altitude > _peak_since_tumble:
		_peak_since_tumble = altitude

	if _peak_since_tumble - altitude >= fall_drop_for_tumble:
		_tumbles += 1
		_peak_since_tumble = altitude

	if torso.global_position.y < respawn_y_threshold:
		_tumbles += 1
		respawn()
		return

	var ready_ratio := 1.0 - (_heave_timer / maxf(heave_cooldown, 0.01))
	stats_updated.emit(altitude, _best_altitude, _tumbles, ready_ratio, is_bracing)


func respawn() -> void:
	for body in _all_bodies():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.global_transform = _spawn_transforms[body]
	_peak_since_tumble = 0.0
	_heave_timer = 0.0


func notify_summit_reached() -> void:
	if not _won:
		_won = true
		summit_reached.emit()


func get_focus_point() -> Vector3:
	# Bias camera between your stubby torso and the giant broken leg.
	return torso.global_position.lerp(broken_shin.global_position, 0.28) + Vector3(0.0, 0.65, 0.0)
