extends AnimatableBody3D

## Moving pyramid-themed NPC obstacle (patrols left-right, up-down, or along slopes).
@export_group("Patrol Movement")
@export var move_axis: Vector3 = Vector3(1.0, 0.0, 0.0)
@export var patrol_distance: float = 3.6
@export var move_speed: float = 1.7
@export var phase_offset: float = 0.0
@export var bob_amplitude: float = 0.14
@export var bob_frequency: float = 5.5
@export var face_movement_direction: bool = true

@export_group("Knockback")
@export var knockback_impulse: float = 28.0
@export var upward_bump_impulse: float = 11.0
@export var hit_cooldown: float = 0.65

@onready var hit_area: Area3D = $HitArea
@onready var visual_root: Node3D = $VisualRoot

var _origin_pos: Vector3
var _time: float = 0.0
var _cooldowns: Dictionary = {}


func _ready() -> void:
	_origin_pos = position
	_time = phase_offset
	if hit_area:
		hit_area.body_entered.connect(_on_hit_area_body_entered)


func _physics_process(delta: float) -> void:
	_time += delta

	# Tick per-body hit cooldowns.
	var expired: Array = []
	for key in _cooldowns.keys():
		_cooldowns[key] -= delta
		if _cooldowns[key] <= 0.0:
			expired.append(key)
	for key in expired:
		_cooldowns.erase(key)

	var axis := move_axis.normalized() if move_axis.length_squared() > 0.001 else Vector3.RIGHT
	var offset := sin(_time * move_speed) * patrol_distance
	var bob := absf(sin(_time * bob_frequency)) * bob_amplitude
	position = _origin_pos + axis * offset + Vector3.UP * bob

	if face_movement_direction and visual_root:
		var vel_sign := cos(_time * move_speed)
		var dir := axis * (1.0 if vel_sign >= 0.0 else -1.0)
		var flat_dir := Vector3(dir.x, 0.0, dir.z)
		if flat_dir.length_squared() > 0.01:
			visual_root.rotation.y = atan2(flat_dir.x, flat_dir.z)


func _on_hit_area_body_entered(body: Node3D) -> void:
	if not (body is RigidBody3D):
		return
	var rb := body as RigidBody3D
	var id := rb.get_instance_id()
	if _cooldowns.has(id):
		return
	_cooldowns[id] = hit_cooldown

	var away := rb.global_position - global_position
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(0.0, 0.0, 1.0)
	away = away.normalized()
	# Bias slightly downhill (+Z) for classic Sisyphus slapstick!
	var push_dir := (away + Vector3(0.0, 0.0, 0.45)).normalized()
	rb.apply_central_impulse(push_dir * knockback_impulse + Vector3.UP * upward_bump_impulse)
