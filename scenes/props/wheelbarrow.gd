extends Node3D
class_name WheelbarrowTool

## Exposed physics tuning parameters for squad playtesting.
@export_group("Wheelbarrow Tuning")
@export var tray_mass: float = 5.5
@export var wheel_mass: float = 2.0
@export var upright_stabilizer_torque: float = 18.0
@export var cradle_stabilizer_bonus: float = 10.0
@export var cradle_leg_damp_force: float = 14.0
@export var respawn_y_threshold: float = -15.0

signal cradle_state_changed(is_cradling: bool)

@onready var body: RigidBody3D = $WheelbarrowBody
@onready var wheel: RigidBody3D = $Wheel
@onready var cradle_area: Area3D = $WheelbarrowBody/CradleArea

var _spawn_body_xform: Transform3D
var _spawn_wheel_xform: Transform3D
var _cradled_limbs: Array[RigidBody3D] = []
var is_cradling_leg: bool = false


func _ready() -> void:
	add_to_group("resettable_tools")
	body.add_to_group("grabbable_tool")

	body.mass = tray_mass
	wheel.mass = wheel_mass
	_spawn_body_xform = body.global_transform
	_spawn_wheel_xform = wheel.global_transform

	cradle_area.body_entered.connect(_on_cradle_body_entered)
	cradle_area.body_exited.connect(_on_cradle_body_exited)


func _physics_process(_delta: float) -> void:
	if body.global_position.y < respawn_y_threshold:
		reset_tool()
		return

	# Mild upright stabilizer so the wheelbarrow rolls smoothly when balanced,
	# but still tips over hilariously on boulders or aggressive sideways yanks.
	var up_axis := body.global_transform.basis.y
	if up_axis.dot(Vector3.UP) > 0.35:
		var tilt_axis := up_axis.cross(Vector3.UP)
		var strength := upright_stabilizer_torque + (cradle_stabilizer_bonus if is_cradling_leg else 0.0)
		body.apply_torque(tilt_axis * strength)

	# When the giant third leg is nestled inside the tray, gently match its velocity
	# to the wheelbarrow so rolling uphill feels rewarding instead of bouncing out instantly.
	if is_cradling_leg:
		for limb in _cradled_limbs:
			if is_instance_valid(limb):
				var rel_vel := body.linear_velocity - limb.linear_velocity
				limb.apply_central_force(Vector3(rel_vel.x, minf(rel_vel.y, 0.0), rel_vel.z) * cradle_leg_damp_force)


func _on_cradle_body_entered(entered_body: Node3D) -> void:
	if entered_body is RigidBody3D and entered_body.name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		if not _cradled_limbs.has(entered_body):
			_cradled_limbs.append(entered_body)
			_update_cradle_state()


func _on_cradle_body_exited(exited_body: Node3D) -> void:
	if exited_body is RigidBody3D and _cradled_limbs.has(exited_body):
		_cradled_limbs.erase(exited_body)
		_update_cradle_state()


func _update_cradle_state() -> void:
	var now_cradling := _cradled_limbs.size() > 0
	if now_cradling != is_cradling_leg:
		is_cradling_leg = now_cradling
		cradle_state_changed.emit(is_cradling_leg)


func reset_tool() -> void:
	_cradled_limbs.clear()
	_update_cradle_state()
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.global_transform = _spawn_body_xform
	wheel.linear_velocity = Vector3.ZERO
	wheel.angular_velocity = Vector3.ZERO
	wheel.global_transform = _spawn_wheel_xform
