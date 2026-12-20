extends Node3D

## Global Camera Rig:
## Middle-Click Drag OR Hold ALT + Mouse Move rotates the camera across every control scheme.
## Scroll wheel zooms in/out cleanly; cursor stays visible when not orbiting.
@export var follow_speed: float = 9.0
@export var mouse_sensitivity: float = 0.005
@export var min_pitch_deg: float = -65.0
@export var max_pitch_deg: float = 18.0
@export var min_zoom: float = 4.5
@export var max_zoom: float = 16.0

@onready var spring_arm: SpringArm3D = $SpringArm3D

var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-24.0)
var _orbiting: bool = false
var _mmb_orbiting: bool = false
var _alt_orbiting: bool = false
var _default_follow_speed: float = 9.0
var _sky_launch_mode: bool = false
var _saved_spring_length: float = -1.0


func _ready() -> void:
	top_level = true
	_default_follow_speed = follow_speed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	rotation = Vector3(_pitch, _yaw, 0.0)


func set_sky_launch_mode(enabled: bool) -> void:
	if enabled == _sky_launch_mode:
		follow_speed = 24.0 if enabled else _default_follow_speed
		return
	_sky_launch_mode = enabled
	if enabled:
		follow_speed = 24.0
		if spring_arm != null:
			_saved_spring_length = spring_arm.spring_length
			spring_arm.spring_length = clampf(maxf(spring_arm.spring_length + 2.0, 10.5), min_zoom, max_zoom)
	else:
		follow_speed = _default_follow_speed
		if spring_arm != null and _saved_spring_length > 0.0:
			spring_arm.spring_length = clampf(_saved_spring_length, min_zoom, max_zoom)
		_saved_spring_length = -1.0


func snap_to_target() -> void:
	var target: Vector3 = _compute_desired_pivot()
	if target.is_finite():
		global_position = target
	rotation = Vector3(_pitch, _yaw, 0.0)


func _compute_desired_pivot() -> Vector3:
	var player := get_parent()
	if player != null and player.has_method("get_focus_point"):
		return player.get_focus_point()
	return global_position


func set_orbit_enabled(_enabled: bool) -> void:
	# Global camera rule: Middle-Click Drag or ALT + Mouse Move ALWAYS rotates camera.
	pass


func set_free_look_mode(_enabled: bool) -> void:
	# Keep cursor visible unless actively orbiting with MMB or ALT.
	if not _orbiting:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func set_yaw(rad: float) -> void:
	_yaw = rad


func add_yaw(delta_rad: float) -> void:
	_yaw = wrapf(_yaw + delta_rad, -PI, PI)


func _sync_orbit_mode() -> void:
	var next_orbiting := _mmb_orbiting or _alt_orbiting
	if next_orbiting != _orbiting:
		_orbiting = next_orbiting
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _orbiting else Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_mmb_orbiting = mb.pressed
			_sync_orbit_mode()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			spring_arm.spring_length = maxf(min_zoom, spring_arm.spring_length - 0.7)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			spring_arm.spring_length = minf(max_zoom, spring_arm.spring_length + 0.7)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ALT:
			_alt_orbiting = ke.pressed
			_sync_orbit_mode()
	elif event is InputEventMouseMotion:
		var alt_down := Input.is_key_pressed(KEY_ALT)
		if _alt_orbiting != alt_down:
			_alt_orbiting = alt_down
			_sync_orbit_mode()
		if _orbiting:
			var mm := event as InputEventMouseMotion
			_yaw -= mm.relative.x * mouse_sensitivity
			_pitch = clampf(
				_pitch - mm.relative.y * mouse_sensitivity,
				deg_to_rad(min_pitch_deg),
				deg_to_rad(max_pitch_deg)
			)


func _physics_process(delta: float) -> void:
	if _alt_orbiting and not Input.is_key_pressed(KEY_ALT):
		_alt_orbiting = false
		_sync_orbit_mode()
	if _mmb_orbiting and not Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		_mmb_orbiting = false
		_sync_orbit_mode()
	var target: Vector3 = _compute_desired_pivot()
	if target.is_finite():
		global_position = global_position.lerp(target, clampf(follow_speed * delta, 0.0, 1.0))
	rotation = Vector3(_pitch, _yaw, 0.0)


func get_flat_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)
