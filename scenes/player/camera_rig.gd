extends Node3D

@export var follow_speed: float = 8.0
@export var mouse_sensitivity: float = 0.005
@export var min_pitch_deg: float = -65.0
@export var max_pitch_deg: float = 15.0
@export var min_zoom: float = 4.0
@export var max_zoom: float = 14.0

@onready var spring_arm: SpringArm3D = $SpringArm3D

var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-24.0)
var _orbiting: bool = false


func _ready() -> void:
	top_level = true
	rotation = Vector3(_pitch, _yaw, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_orbiting = event.pressed
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _orbiting else Input.MOUSE_MODE_VISIBLE
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			spring_arm.spring_length = maxf(min_zoom, spring_arm.spring_length - 0.6)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			spring_arm.spring_length = minf(max_zoom, spring_arm.spring_length + 0.6)
	elif event is InputEventMouseMotion and _orbiting:
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch = clampf(
			_pitch - event.relative.y * mouse_sensitivity,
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
