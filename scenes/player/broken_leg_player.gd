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

## Exposed physics tuning parameters for rapid squad playtesting.
@export_group("Body & Third Leg Masses")
@export var torso_mass: float = 2.6
@export var thigh_mass: float = 5.0
@export var shin_mass: float = 6.4
@export var foot_mass: float = 4.0

@export_group("Tumble & Respawn")
@export var fall_drop_for_tumble: float = 3.5
@export var respawn_y_threshold: float = -12.0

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

@onready var torso: RigidBody3D = $Torso
@onready var giant_thigh: RigidBody3D = $GiantThigh
@onready var broken_shin: RigidBody3D = $BrokenShin
@onready var giant_foot: RigidBody3D = $GiantFoot
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/SpringArm3D/Camera3D
@onready var grab_tether: MeshInstance3D = $GrabTether
@onready var grab_target_marker: MeshInstance3D = $GrabTargetMarker

var _spawn_transforms: Dictionary = {}
var _torso_mat: PhysicsMaterial
var _tether_mat: StandardMaterial3D
var _best_altitude: float = 0.0
var _peak_since_tumble: float = 0.0
var _tumbles: int = 0
var _won: bool = false
var _start_y: float = 0.0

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
	if _active_scheme != null:
		_active_scheme.handle_input(self, event)


func _physics_process(delta: float) -> void:
	if _alert_timer > 0.0:
		_alert_timer = maxf(0.0, _alert_timer - delta)
		if _alert_timer <= 0.0:
			_alert_text = ""

	if Input.is_action_just_pressed("reset_player"):
		respawn()
		return

	if _active_wheelbarrow != null and not is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow = null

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
		respawn()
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


func respawn() -> void:
	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0
	for body in _all_bodies():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.global_transform = _spawn_transforms[body]
	get_tree().call_group("resettable_tools", "reset_tool")
	_peak_since_tumble = 0.0
	if _active_scheme != null:
		_active_scheme.deactivate(self)
		_active_scheme.activate(self)


func notify_summit_reached() -> void:
	if not _won:
		_won = true
		summit_reached.emit()


func get_focus_point() -> Vector3:
	return torso.global_position.lerp(broken_shin.global_position, 0.25) + Vector3(0.0, 0.65, 0.0)
