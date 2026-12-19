extends Node3D

## Physics-tilting wooden plank bridge that wobbles under the giant third leg & wheelbarrow.
@export_group("Wobbly Bridge Tuning")
@export var plank_mass: float = 16.0
@export var restore_torque_strength: float = 90.0
@export var ambient_sway_torque: float = 6.0
@export var sway_frequency: float = 1.4

@onready var _planks: Array[RigidBody3D] = [$Plank1, $Plank2, $Plank3, $Plank4]

var _time: float = 0.0


func _ready() -> void:
	for plank in _planks:
		plank.mass = plank_mass


func _physics_process(delta: float) -> void:
	_time += delta
	for i in range(_planks.size()):
		var plank := _planks[i]
		# Gently restore planks toward horizontal while still tilting dramatically under weight.
		var up_axis := plank.global_transform.basis.y
		var tilt_axis := up_axis.cross(Vector3.UP)
		plank.apply_torque(tilt_axis * restore_torque_strength)

		# Subtle wind sway along bridge roll axis (Z).
		var sway := sin(_time * sway_frequency + float(i) * 0.9) * ambient_sway_torque
		plank.apply_torque(plank.global_transform.basis.z * sway)
