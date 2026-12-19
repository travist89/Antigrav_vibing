extends RigidBody3D

@export var despawn_y: float = -18.0
@export var max_lifetime: float = 18.0

var _age: float = 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= max_lifetime or global_position.y < despawn_y:
		queue_free()
