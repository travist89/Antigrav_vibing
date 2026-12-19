extends Node3D

## Spawns physics rolling boulders down the mountain slope at regular intervals.
const BOULDER_SCENE := preload("res://scenes/obstacles/rolling_boulder.tscn")

@export_group("Boulder Spawner Tuning")
@export var spawn_interval: float = 4.2
@export var spawn_width: float = 5.4
@export var initial_push_speed: float = 5.5
@export var push_direction: Vector3 = Vector3(0.0, 0.0, 1.0)
@export var boulder_mass: float = 14.0
@export var max_active_boulders: int = 5
@export var boulder_lifetime: float = 16.0

var _timer: float = 1.5
var _active_boulders: Array[RigidBody3D] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func _physics_process(delta: float) -> void:
	# Clean freed boulders from tracking array.
	for i in range(_active_boulders.size() - 1, -1, -1):
		if not is_instance_valid(_active_boulders[i]):
			_active_boulders.remove_at(i)

	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		if _active_boulders.size() < max_active_boulders:
			_spawn_boulder()


func _spawn_boulder() -> void:
	var boulder := BOULDER_SCENE.instantiate() as RigidBody3D
	if not boulder:
		return
	boulder.mass = boulder_mass
	if "max_lifetime" in boulder:
		boulder.max_lifetime = boulder_lifetime

	var offset_x := _rng.randf_range(-spawn_width * 0.5, spawn_width * 0.5)
	get_parent().add_child(boulder)
	boulder.global_position = global_position + global_transform.basis.x * offset_x

	var world_dir := (global_transform.basis * push_direction).normalized()
	boulder.linear_velocity = world_dir * initial_push_speed
	boulder.angular_velocity = Vector3(_rng.randf_range(2.0, 4.5), _rng.randf_range(-1.5, 1.5), 0.0)
	_active_boulders.append(boulder)
