extends Node

## Coordinates all biting hazards on the hill, enforcing Jolt-safe latch caps,
## finite/clamped forces, and clean group-based death/respawn resets.

@export_group("Latch Caps")
@export var max_leg_latches: int = 2
@export var max_torso_latches: int = 1
@export var max_total_latches: int = 3

@export_group("Jolt Safety Caps")
@export var default_max_force: float = 280.0
@export var default_max_impulse: float = 65.0
@export var default_max_torque: float = 80.0

const THIRD_LEG_BODY_NAMES := ["GiantThigh", "BrokenShin", "GiantFoot"]
const TORSO_BODY_NAME := "Torso"

var _registered_hazards: Array[Node] = []
var _latched_by_hazard: Dictionary = {} # Node -> RigidBody3D


func _ready() -> void:
	if not is_in_group("bite_coordinators"):
		add_to_group("bite_coordinators")


func register_hazard(hazard: Node) -> void:
	if hazard == null or not is_instance_valid(hazard):
		return
	if not _registered_hazards.has(hazard):
		_registered_hazards.append(hazard)


func unregister_hazard(hazard: Node) -> void:
	_latched_by_hazard.erase(hazard)
	_registered_hazards.erase(hazard)


func _prune_stale() -> void:
	var stale_keys: Array[Node] = []
	for h in _latched_by_hazard.keys():
		if h == null or not is_instance_valid(h):
			stale_keys.append(h)
			continue
		var body: Variant = _latched_by_hazard[h]
		if body == null or not is_instance_valid(body):
			stale_keys.append(h)
	for h in stale_keys:
		_latched_by_hazard.erase(h)

	for i in range(_registered_hazards.size() - 1, -1, -1):
		var h := _registered_hazards[i]
		if h == null or not is_instance_valid(h):
			_registered_hazards.remove_at(i)


func _is_leg_body(body: RigidBody3D) -> bool:
	if body == null or not is_instance_valid(body):
		return false
	return THIRD_LEG_BODY_NAMES.has(String(body.name))


func _is_torso_body(body: RigidBody3D) -> bool:
	if body == null or not is_instance_valid(body):
		return false
	return String(body.name) == TORSO_BODY_NAME


func is_valid_target_body(body: RigidBody3D) -> bool:
	return _is_leg_body(body) or _is_torso_body(body)


func get_active_latch_count() -> int:
	_prune_stale()
	return _latched_by_hazard.size()


func get_leg_latch_count() -> int:
	_prune_stale()
	var count := 0
	for body_var in _latched_by_hazard.values():
		var body := body_var as RigidBody3D
		if _is_leg_body(body):
			count += 1
	return count


func get_torso_latch_count() -> int:
	_prune_stale()
	var count := 0
	for body_var in _latched_by_hazard.values():
		var body := body_var as RigidBody3D
		if _is_torso_body(body):
			count += 1
	return count


func can_latch(target_body: RigidBody3D) -> bool:
	_prune_stale()
	if not (target_body is RigidBody3D) or not is_instance_valid(target_body):
		return false
	if _latched_by_hazard.size() >= max_total_latches:
		return false
	if _is_torso_body(target_body):
		return get_torso_latch_count() < max_torso_latches
	if _is_leg_body(target_body):
		return get_leg_latch_count() < max_leg_latches
	return false


func notify_latched(hazard: Node, target_body: RigidBody3D) -> bool:
	_prune_stale()
	if hazard == null or not is_instance_valid(hazard):
		return false
	if not (target_body is RigidBody3D) or not is_instance_valid(target_body):
		return false

	register_hazard(hazard)

	if _latched_by_hazard.get(hazard) == target_body:
		return true

	# If this hazard was already tracked on another body, clear it before re-checking caps.
	if _latched_by_hazard.has(hazard):
		_latched_by_hazard.erase(hazard)

	if not can_latch(target_body):
		return false

	_latched_by_hazard[hazard] = target_body
	return true


func notify_detached(hazard: Node) -> void:
	if hazard != null:
		_latched_by_hazard.erase(hazard)


func release_all_hazards() -> void:
	_prune_stale()
	var snapshot: Array[Node] = _registered_hazards.duplicate()
	for h_key in _latched_by_hazard.keys():
		if h_key != null and is_instance_valid(h_key) and not snapshot.has(h_key):
			snapshot.append(h_key)

	for hazard in snapshot:
		if hazard != null and is_instance_valid(hazard) and hazard.has_method("force_detach"):
			hazard.force_detach()

	_latched_by_hazard.clear()


func reset_all_hazards() -> void:
	release_all_hazards()
	_prune_stale()
	var snapshot: Array[Node] = _registered_hazards.duplicate()
	for hazard in snapshot:
		if hazard != null and is_instance_valid(hazard) and hazard.has_method("reset_hazard"):
			hazard.reset_hazard()


func safe_apply_force(rb: RigidBody3D, force: Vector3, max_mag: float = 280.0) -> void:
	if rb == null or not is_instance_valid(rb) or not rb.is_inside_tree():
		return
	if not force.is_finite():
		return
	var cap := maxf(0.0, minf(max_mag, default_max_force))
	if cap <= 0.0:
		return
	var clamped := force.limit_length(cap)
	if not clamped.is_finite() or clamped.length_squared() <= 0.000001:
		return
	rb.sleeping = false
	rb.apply_central_force(clamped)


func safe_apply_impulse(rb: RigidBody3D, impulse: Vector3, max_mag: float = 65.0) -> void:
	if rb == null or not is_instance_valid(rb) or not rb.is_inside_tree():
		return
	if not impulse.is_finite():
		return
	var cap := maxf(0.0, minf(max_mag, default_max_impulse))
	if cap <= 0.0:
		return
	var clamped := impulse.limit_length(cap)
	if not clamped.is_finite() or clamped.length_squared() <= 0.000001:
		return
	rb.sleeping = false
	rb.apply_central_impulse(clamped)


func safe_apply_torque(rb: RigidBody3D, torque: Vector3, max_mag: float = 80.0) -> void:
	if rb == null or not is_instance_valid(rb) or not rb.is_inside_tree():
		return
	if not torque.is_finite():
		return
	var cap := maxf(0.0, minf(max_mag, default_max_torque))
	if cap <= 0.0:
		return
	var clamped := torque.limit_length(cap)
	if not clamped.is_finite() or clamped.length_squared() <= 0.000001:
		return
	rb.sleeping = false
	rb.apply_torque(clamped)
