extends Area3D

## Slippery mud/ice hazard zone that pushes RigidBody3D limbs & wheelbarrows downhill.
@export_group("Slip Zone Tuning")
@export var slide_force: float = 28.0
@export var slide_direction: Vector3 = Vector3(0.0, 0.0, 1.0)
@export var side_wobble_force: float = 10.0
@export var wobble_frequency: float = 3.5

var _bodies_inside: Array[RigidBody3D] = []
var _time: float = 0.0


func _ready() -> void:
	visible = false
	monitoring = false
	monitorable = false
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if _bodies_inside.is_empty():
		return

	_time += delta
	var world_slide_dir := (global_transform.basis * slide_direction).normalized()
	var side_dir := global_transform.basis.x.normalized()

	for i in range(_bodies_inside.size() - 1, -1, -1):
		var body := _bodies_inside[i]
		if not is_instance_valid(body):
			_bodies_inside.remove_at(i)
			continue
		var wobble := sin(_time * wobble_frequency + float(i) * 1.7) * side_wobble_force
		body.apply_central_force(world_slide_dir * slide_force + side_dir * wobble)


func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D and not _bodies_inside.has(body):
		_bodies_inside.append(body)
		if (body.collision_layer & 2) != 0:
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_slip"):
				am.play_slip()


func _on_body_exited(body: Node3D) -> void:
	if body is RigidBody3D and _bodies_inside.has(body):
		_bodies_inside.erase(body)
