extends Node3D

## Monitors the player's Torso position against HillTerrainData while CLIMBING.
## Emits off_path_detected immediately on cliff/off-bounds falls, or after a brief
## lateral grace buffer if pushed outside the sacred path near ground level.

signal off_path_detected(reason: String, world_pos: Vector3)

const PLAYER_STATE_CLIMBING := 0

@export var drop_grace: float = 2.6
@export var off_pad_floor_y: float = -1.2
@export var lateral_grace_duration: float = 0.15

var _terrain_data: RefCounted = null
var _player_node: Node3D = null
var _torso_node: Node3D = null
var _off_path_timer: float = 0.0
var _emitted_this_climb: bool = false


func configure(terrain_data: RefCounted, player_node: Node3D) -> void:
	_terrain_data = terrain_data
	_player_node = player_node
	_torso_node = _resolve_torso_node(player_node)
	reset_monitor()


func reset_monitor() -> void:
	_off_path_timer = 0.0
	_emitted_this_climb = false


func _resolve_torso_node(player_node: Node3D) -> Node3D:
	if player_node == null or not is_instance_valid(player_node):
		return null
	var candidate: Node = player_node.get_node_or_null("Torso")
	if candidate is Node3D:
		return candidate as Node3D
	var prop_val: Variant = player_node.get("torso")
	if prop_val is Node3D:
		return prop_val as Node3D
	return null


func _physics_process(delta: float) -> void:
	if _terrain_data == null or _player_node == null or not is_instance_valid(_player_node):
		return

	if not _player_node.has_method("get_player_state"):
		return

	var player_state: int = int(_player_node.get_player_state())
	if player_state != PLAYER_STATE_CLIMBING:
		_off_path_timer = 0.0
		_emitted_this_climb = false
		return

	if _emitted_this_climb:
		return

	if _torso_node == null or not is_instance_valid(_torso_node):
		_torso_node = _resolve_torso_node(_player_node)
		if _torso_node == null:
			return

	var torso_pos: Vector3 = _torso_node.global_position
	if not torso_pos.is_finite():
		return

	var on_main_path: bool = bool(_terrain_data.is_on_main_path(torso_pos))
	var sample: Dictionary = _terrain_data.sample_height_and_normal(torso_pos.x, torso_pos.z)
	var in_bounds: bool = bool(sample.get("in_bounds", false))
	var surface_y: float = float(sample.get("y", 0.0))

	if on_main_path:
		_off_path_timer = 0.0
		return

	var torso_grounded: bool = bool(_player_node.is_torso_grounded()) if _player_node.has_method("is_torso_grounded") else false
	var touching_outside_ground: bool = torso_grounded or (in_bounds and torso_pos.y <= surface_y + 1.05)

	# Deep abyss fall below the start-pad plane or far below the cliffside.
	if torso_pos.y < minf(off_pad_floor_y, -6.0):
		_emit_off_path("PLUNGED INTO THE ABYSS!", torso_pos)
		return

	if in_bounds and torso_pos.y < (surface_y - maxf(drop_grace, 8.5)):
		_emit_off_path("PLUNGED OFF THE CLIFFSIDE!", torso_pos)
		return

	# Out of terrain bounds: only trigger if grounded or fallen deep (no mid-air/high-altitude barriers).
	if not in_bounds:
		if torso_grounded or torso_pos.y < -6.0:
			_emit_off_path("FELL OFF THE SACRED PATH!", torso_pos)
		else:
			_off_path_timer = 0.0
		return

	# Airborne above the terrain outside the path: allowed! Only die on landing/walking outside.
	if not touching_outside_ground:
		_off_path_timer = 0.0
		return

	# Laterally outside the sacred path while touching ground: apply brief grace buffer.
	_off_path_timer += delta
	if _off_path_timer >= lateral_grace_duration:
		_emit_off_path("FELL OFF THE SACRED PATH!", torso_pos)


func _emit_off_path(reason: String, world_pos: Vector3) -> void:
	if _emitted_this_climb:
		return
	_emitted_this_climb = true
	_off_path_timer = 0.0
	off_path_detected.emit(reason, world_pos)
