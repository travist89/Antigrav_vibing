extends Node3D

## Global WoW-style Camera Rig:
## Right-Click Drag ALWAYS rotates the camera across every control scheme.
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


func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	rotation = Vector3(_pitch, _yaw, 0.0)


func set_orbit_enabled(_enabled: bool) -> void:
	# Global WoW camera rule: Right-Click Drag ALWAYS rotates camera.
	pass


func set_free_look_mode(_enabled: bool) -> void:
	# Keep cursor visible unless actively holding Right-Click to rotate camera.
	if not _orbiting:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func set_yaw(rad: float) -> void:
	_yaw = rad


func add_yaw(delta_rad: float) -> void:
	_yaw = wrapf(_yaw + delta_rad, -PI, PI)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_orbiting = mb.pressed
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _orbiting else Input.MOUSE_MODE_VISIBLE
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			spring_arm.spring_length = maxf(min_zoom, spring_arm.spring_length - 0.7)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			spring_arm.spring_length = minf(max_zoom, spring_arm.spring_length + 0.7)
	elif event is InputEventMouseMotion and _orbiting:
		var mm := event as InputEventMouseMotion
		_yaw -= mm.relative.x * mouse_sensitivity
		_pitch = clampf(
			_pitch - mm.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)


func _physics_process(delta: float) -> void:
	var player := get_parent()
	if player and player.has_method("get_focus_point"):
		var target: Vector3 = player.get_focus_point()
		global_position = global_position.lerp(target, clampf(follow_speed * delta, 0.0, 1.0))
	rotation = Vector3(_pitch, _yaw, 0.0)


func get_flat_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)
