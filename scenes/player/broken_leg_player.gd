extends Node3D
class_name BrokenLegPlayer

const SCHEME_01 = preload("res://scenes/player/controls/simple_01_getting_over_it.gd")
const SCHEME_02 = preload("res://scenes/player/controls/simple_02_golf_putt.gd")
const SCHEME_03 = preload("res://scenes/player/controls/simple_03_qwop_rhythm.gd")
const SCHEME_04 = preload("res://scenes/player/controls/simple_04_mario_arcade.gd")
const SCHEME_05 = preload("res://scenes/player/controls/simple_05_chained_tug.gd")
const SCHEME_06 = preload("res://scenes/player/controls/simple_06_pogostuck.gd")
const SCHEME_07 = preload("res://scenes/player/controls/simple_07_angry_birds.gd")
const SCHEME_08 = preload("res://scenes/player/controls/simple_08_spiderman_swing.gd")
const SCHEME_09 = preload("res://scenes/player/controls/simple_09_fall_guys_dive.gd")
const SCHEME_10 = preload("res://scenes/player/controls/simple_10_diablo_click.gd")

const SCHEME_CLASSES := [
	SCHEME_01,
	SCHEME_02,
	SCHEME_03,
	SCHEME_04,
	SCHEME_05,
	SCHEME_06,
	SCHEME_07,
	SCHEME_08,
	SCHEME_09,
	SCHEME_10,
]

enum PlayerState {
	CLIMBING = 0,
	SKY_LAUNCH_DEATH = 1,
	AFTERLIFE_FERRY = 2,
	WATER_GRABBED = 3,
}

## Exposed physics tuning parameters for rapid squad playtesting.
@export_group("Body & Third Leg Masses")
@export var torso_mass: float = 2.6
@export var thigh_mass: float = 5.0
@export var shin_mass: float = 6.4
@export var foot_mass: float = 4.0

@export_group("Tumble & Respawn")
@export var fall_drop_for_tumble: float = 3.5
@export var respawn_y_threshold: float = -12.0

@export_group("Sky-Launch Death")
@export var sky_launch_duration: float = 2.1
@export var sky_launch_up_velocity: float = 36.0

signal stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	bar_title: String,
	bar_ratio: float,
	is_bracing: bool,
	status_text: String
)
signal tool_hud_updated(prompt_text: String, powerup_active: bool, alert_text: String)
signal summit_reached()
signal death_sky_launch_started(reason: String)
signal sky_launch_completed()
signal manual_respawn_requested()

@onready var torso: RigidBody3D = $Torso
@onready var giant_thigh: RigidBody3D = $GiantThigh
@onready var broken_shin: RigidBody3D = $BrokenShin
@onready var giant_foot: RigidBody3D = $GiantFoot
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/SpringArm3D/Camera3D
@onready var grab_tether: MeshInstance3D = $GrabTether
@onready var grab_target_marker: MeshInstance3D = $GrabTargetMarker

var _spawn_transforms: Dictionary = {}
var _baseline_damping: Dictionary = {}
var _torso_mat: PhysicsMaterial
var _tether_mat: StandardMaterial3D
var _best_altitude: float = 0.0
var _peak_since_tumble: float = 0.0
var _tumbles: int = 0
var _won: bool = false
var _start_y: float = 0.0

var _player_state: int = PlayerState.CLIMBING
var _sky_launch_timer: float = 0.0
var _sky_launch_completed_emitted: bool = false

# Active Control Scheme instance
var _scheme_index: int = -1
var _active_scheme: Variant = null

# Active Wheelbarrow Power-Up state
var _active_wheelbarrow: Node3D = null
var _alert_text: String = ""
var _alert_timer: float = 0.0


func _ready() -> void:
	_apply_masses()
	_torso_mat = PhysicsMaterial.new()
	_torso_mat.friction = 0.75
	_torso_mat.bounce = 0.05
	torso.physics_material_override = _torso_mat

	_tether_mat = StandardMaterial3D.new()
	_tether_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tether_mat.albedo_color = Color(1.0, 0.86, 0.2, 1.0)
	grab_tether.material_override = _tether_mat
	grab_target_marker.material_override = _tether_mat

	for body in _all_bodies():
		_spawn_transforms[body] = body.global_transform
		_baseline_damping[body] = {
			"linear": body.linear_damp,
			"angular": body.angular_damp,
		}
	_start_y = torso.global_position.y

	if _active_scheme == null:
		set_control_scheme(0)


func _apply_masses() -> void:
	torso.mass = torso_mass
	giant_thigh.mass = thigh_mass
	broken_shin.mass = shin_mass
	giant_foot.mass = foot_mass


func _all_bodies() -> Array[RigidBody3D]:
	return [torso, giant_thigh, broken_shin, giant_foot]


func set_control_scheme(index: int) -> Dictionary:
	var clamped := clampi(index, 0, SCHEME_CLASSES.size() - 1)
	if _active_scheme != null:
		_active_scheme.deactivate(self)
	hide_tether()
	_scheme_index = clamped
	var scheme_script: Variant = SCHEME_CLASSES[clamped]
	_active_scheme = scheme_script.new()
	_active_scheme.activate(self)
	return {
		"name": str(scheme_script.get_display_name()),
		"help": str(scheme_script.get_controls_help()),
	}


func _unhandled_input(event: InputEvent) -> void:
	if _player_state == PlayerState.CLIMBING or _player_state == PlayerState.AFTERLIFE_FERRY:
		if _active_scheme != null:
			_active_scheme.handle_input(self, event)


func _physics_process(delta: float) -> void:
	if _alert_timer > 0.0:
		_alert_timer = maxf(0.0, _alert_timer - delta)
		if _alert_timer <= 0.0:
			_alert_text = ""

	if _active_wheelbarrow != null and not is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow = null

	match _player_state:
		PlayerState.SKY_LAUNCH_DEATH:
			_apply_ragdoll_damping(0.08, 0.15, 0.3)
			_sky_launch_timer -= delta
			if _sky_launch_timer <= 0.0 and not _sky_launch_completed_emitted:
				_sky_launch_completed_emitted = true
				if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
					camera_rig.set_sky_launch_mode(false)
				sky_launch_completed.emit()
			_emit_non_climbing_hud("SKY LAUNCHED!")
			return

		PlayerState.WATER_GRABBED:
			_apply_ragdoll_damping(0.15, 0.3, 0.3)
			_emit_non_climbing_hud("DRAGGED UNDER!")
			return

		PlayerState.AFTERLIFE_FERRY:
			if Input.is_action_just_pressed("reset_player"):
				manual_respawn_requested.emit()
				return
			var ferry_hud: Dictionary = {
				"bar_title": "READY",
				"bar_ratio": 1.0,
				"status_text": "",
				"is_bracing": false,
			}
			if _active_scheme != null:
				var res: Variant = _active_scheme.step_physics(self, delta)
				if typeof(res) == TYPE_DICTIONARY:
					ferry_hud = res
			_emit_ferry_hud(ferry_hud)
			return

		PlayerState.CLIMBING:
			if Input.is_action_just_pressed("reset_player"):
				respawn_to_hill_start()
				return

			var nearby_wb := _find_nearby_wheelbarrow()
			if Input.is_action_just_pressed("interact_tool"):
				if _active_wheelbarrow != null:
					_active_wheelbarrow.undock_player("")
				elif nearby_wb != null:
					dock_into_wheelbarrow(nearby_wb)

			var hud_state: Dictionary = {
				"bar_title": "READY",
				"bar_ratio": 1.0,
				"status_text": "",
				"is_bracing": false,
			}
			if _active_scheme != null:
				var res: Variant = _active_scheme.step_physics(self, delta)
				if typeof(res) == TYPE_DICTIONARY:
					hud_state = res

			var wb_active: bool = is_wheelbarrow_active()
			_track_progress_and_tumbles(hud_state, wb_active, nearby_wb != null)


# --- Helpers exposed to all modular Control Schemes ---

func is_torso_grounded() -> bool:
	var space_state := get_world_3d().direct_space_state
	var origin := torso.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 0.85, 5)
	var hit: Dictionary = space_state.intersect_ray(query)
	return not hit.is_empty()


func is_leg_grounded() -> bool:
	return get_leg_ground_contact() != Vector3.ZERO


func get_leg_ground_contact() -> Vector3:
	var space_state := get_world_3d().direct_space_state
	for part: RigidBody3D in [giant_foot, broken_shin]:
		var origin := part.global_position
		var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 0.95, 5)
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			return hit["position"] as Vector3
	return Vector3.ZERO


func set_torso_grip(friction: float, linear_damp_val: float) -> void:
	if _torso_mat != null:
		_torso_mat.friction = friction
	torso.linear_damp = linear_damp_val


func keep_torso_upright(strength: float) -> void:
	var up_axis := torso.global_transform.basis.y
	var tilt_axis := up_axis.cross(Vector3.UP)
	torso.apply_torque(tilt_axis * strength)


func steer_torso_yaw(dir: Vector3, torque: float) -> void:
	if dir.length_squared() < 0.001:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	var current_yaw := torso.global_rotation.y
	var yaw_err := wrapf(target_yaw - current_yaw, -PI, PI)
	torso.apply_torque(Vector3.UP * yaw_err * torque)


func update_tether(start_pos: Vector3, end_pos: Vector3, tension: float) -> void:
	grab_target_marker.visible = true
	grab_target_marker.global_position = end_pos
	var diff := end_pos - start_pos
	var dist := diff.length()
	if dist < 0.05:
		grab_tether.visible = false
		return

	grab_tether.visible = true
	grab_tether.global_position = start_pos.lerp(end_pos, 0.5)
	var up_dir := diff.normalized()
	var ref_axis := Vector3.RIGHT if absf(up_dir.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x_axis := ref_axis.cross(up_dir).normalized()
	var z_axis := x_axis.cross(up_dir).normalized()
	grab_tether.global_basis = Basis(x_axis, up_dir, z_axis).scaled(Vector3(1.0, dist, 1.0))

	var t := clampf(tension, 0.0, 1.0)
	_tether_mat.albedo_color = Color(1.0, lerpf(0.88, 0.2, t), lerpf(0.22, 0.12, t), 1.0)


func hide_tether() -> void:
	if grab_tether != null:
		grab_tether.visible = false
	if grab_target_marker != null:
		grab_target_marker.visible = false


# --- Wheelbarrow Integration ---

func is_wheelbarrow_active() -> bool:
	return _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow) and bool(_active_wheelbarrow.get("is_docked"))


func drive_wheelbarrow(move_dir: Vector3, is_bracing: bool) -> void:
	if is_wheelbarrow_active():
		_active_wheelbarrow.drive_with_player(move_dir, torso.global_position, is_bracing)


func trigger_wheelbarrow_turbo(move_dir: Vector3, cam_basis: Basis) -> void:
	if is_wheelbarrow_active():
		_active_wheelbarrow.trigger_turbo_surge(move_dir, cam_basis, torso)


func _find_nearby_wheelbarrow() -> Node3D:
	if _active_wheelbarrow != null:
		return null
	for wb in get_tree().get_nodes_in_group("wheelbarrow_tools"):
		if wb.has_method("is_player_in_dock_range"):
			if wb.is_player_in_dock_range(torso.global_position) or wb.is_player_in_dock_range(broken_shin.global_position):
				return wb
	return null


func dock_into_wheelbarrow(wb: Node3D) -> void:
	if _active_wheelbarrow != null or wb == null:
		return
	if wb.dock_player(self):
		hide_tether()
		_active_wheelbarrow = wb
		_alert_text = "WHEELBARROW LOADED! +95% SPEED & [SPACE] TURBO SURGE!"
		_alert_timer = 2.6


func on_wheelbarrow_undocked(wb: Node3D, reason: String) -> void:
	if _active_wheelbarrow == wb:
		_active_wheelbarrow = null
	if not reason.is_empty():
		_alert_text = reason
		_alert_timer = 2.8


func _track_progress_and_tumbles(hud_state: Dictionary, wb_active: bool, near_wb: bool) -> void:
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
		trigger_sky_launch_death("FELL INTO THE ABYSS!")
		return

	var bar_title: String = str(hud_state.get("bar_title", "READY"))
	var bar_ratio: float = clampf(float(hud_state.get("bar_ratio", 1.0)), 0.0, 1.0)
	var is_bracing: bool = bool(hud_state.get("is_bracing", false))
	var status_text: String = str(hud_state.get("status_text", ""))

	stats_updated.emit(altitude, _best_altitude, _tumbles, bar_title, bar_ratio, is_bracing, status_text)

	var prompt := ""
	if wb_active:
		prompt = "WHEELBARROW POWER-UP!  +95% SPEED  |  -78% LEG WEIGHT  |  [SPACE] TURBO  |  [F] EXIT"
	elif near_wb:
		prompt = "PRESS [F] TO LOAD THIRD LEG INTO WHEELBARROW! (+95% SPEED + TURBO)"
	tool_hud_updated.emit(prompt, wb_active, _alert_text)


func _emit_non_climbing_hud(status_text: String) -> void:
	stats_updated.emit(0.0, _best_altitude, _tumbles, "DEAD", 0.0, false, status_text)
	tool_hud_updated.emit("", false, _alert_text)


func _emit_ferry_hud(hud_state: Dictionary) -> void:
	var bar_title: String = str(hud_state.get("bar_title", "READY"))
	var bar_ratio: float = clampf(float(hud_state.get("bar_ratio", 1.0)), 0.0, 1.0)
	var is_bracing: bool = bool(hud_state.get("is_bracing", false))
	var status_text: String = str(hud_state.get("status_text", ""))
	stats_updated.emit(0.0, _best_altitude, _tumbles, bar_title, bar_ratio, is_bracing, status_text)
	tool_hud_updated.emit("DUAT FERRY  |  [R] RETURN TO HILL", false, _alert_text)


func _apply_ragdoll_damping(lin_damp: float, ang_damp: float, torso_friction: float) -> void:
	if _torso_mat != null:
		_torso_mat.friction = torso_friction
	for body in _all_bodies():
		body.linear_damp = lin_damp
		body.angular_damp = ang_damp


func get_player_state() -> int:
	return _player_state


func trigger_sky_launch_death(reason: String) -> void:
	if _player_state != PlayerState.CLIMBING:
		return

	_player_state = PlayerState.SKY_LAUNCH_DEATH
	_sky_launch_timer = maxf(0.1, sky_launch_duration)
	_sky_launch_completed_emitted = false

	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")

	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(true)

	death_sky_launch_started.emit(reason)

	_apply_ragdoll_damping(0.08, 0.15, 0.3)

	var base_vy: float = clampf(sky_launch_up_velocity, 22.0, 48.0)
	var scatter_dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	if scatter_dir.length_squared() < 0.01:
		scatter_dir = Vector2(0.8, 0.6)
	scatter_dir = scatter_dir.normalized() * randf_range(2.2, 4.5)

	for body in _all_bodies():
		body.sleeping = false
		var body_jitter := Vector3(
			randf_range(-1.2, 1.2),
			randf_range(-1.5, 1.5),
			randf_range(-1.2, 1.2)
		)
		var vel := Vector3(scatter_dir.x, base_vy, scatter_dir.y) + body_jitter
		vel.y = clampf(vel.y, 22.0, 48.0)
		if vel.is_finite():
			body.linear_velocity = vel
		var ang := Vector3(
			randf_range(-7.0, 7.0),
			randf_range(-5.0, 5.0),
			randf_range(-8.0, 8.0)
		)
		if ang.is_finite():
			body.angular_velocity = ang


func enter_afterlife_ferry(spawn_xform: Transform3D) -> void:
	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")
	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0

	_player_state = PlayerState.AFTERLIFE_FERRY
	_sky_launch_completed_emitted = true
	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(false)

	if _active_scheme != null:
		_active_scheme.deactivate(self)
		_active_scheme.activate(self)

	_teleport_rig_to(spawn_xform, Vector3.ZERO)


func on_water_grabbed() -> void:
	_player_state = PlayerState.WATER_GRABBED
	hide_tether()
	_apply_ragdoll_damping(0.15, 0.3, 0.3)


func respawn_to_hill_start() -> void:
	_player_state = PlayerState.CLIMBING
	_sky_launch_timer = 0.0
	_sky_launch_completed_emitted = false
	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(false)

	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")
		get_tree().call_group("resettable_tools", "reset_tool")

	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0
	_won = false
	_peak_since_tumble = 0.0

	if _active_scheme != null:
		_active_scheme.deactivate(self)
		_active_scheme.activate(self)

	var start_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	_teleport_rig_to(start_xform, Vector3.ZERO)


func _teleport_rig_to(target_torso_xform: Transform3D, initial_vel: Vector3) -> void:
	var base_torso_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	var safe_target: Transform3D = target_torso_xform if target_torso_xform.is_finite() else base_torso_xform
	var delta_xform: Transform3D = safe_target * base_torso_xform.inverse()
	var safe_vel: Vector3 = initial_vel if initial_vel.is_finite() else Vector3.ZERO

	if _torso_mat != null:
		_torso_mat.friction = 0.75

	for body in _all_bodies():
		var rel_xform: Transform3D = _spawn_transforms.get(body, body.global_transform)
		var new_xform: Transform3D = delta_xform * rel_xform
		if new_xform.is_finite():
			body.global_transform = new_xform
			PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, new_xform)
		body.linear_velocity = safe_vel
		body.angular_velocity = Vector3.ZERO
		body.sleeping = false
		PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, safe_vel)
		PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_SLEEPING, false)
		var damp: Dictionary = _baseline_damping.get(body, {})
		if not damp.is_empty():
			body.linear_damp = float(damp["linear"])
			body.angular_damp = float(damp["angular"])

	if camera_rig != null and camera_rig.has_method("snap_to_target"):
		camera_rig.snap_to_target()


func respawn() -> void:
	respawn_to_hill_start()


func notify_summit_reached() -> void:
	if not _won:
		_won = true
		summit_reached.emit()


func get_focus_point() -> Vector3:
	return torso.global_position.lerp(broken_shin.global_position, 0.25) + Vector3(0.0, 0.65, 0.0)
