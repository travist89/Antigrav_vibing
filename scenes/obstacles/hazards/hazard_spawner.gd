extends Node3D

## Spawns and manages all 7 escalating tiers of biting hazards along the hill,
## creating/owning BiteCoordinator and respecting bridge gaps & terrain spine.

const BITE_COORDINATOR_SCRIPT = preload("res://scenes/obstacles/hazards/bite_coordinator.gd")

const TIER_SPECS := [
	{
		"tier": 1,
		"name": "Tiny Crab",
		"scene_path": "res://scenes/obstacles/hazards/tiny_crab_hazard.tscn",
		"min_progress": 0.02,
		"max_progress": 0.22,
		"count": 5,
		"hover_y": 0.04,
	},
	{
		"tier": 2,
		"name": "Shrimp",
		"scene_path": "res://scenes/obstacles/hazards/shrimp_hazard.tscn",
		"min_progress": 0.14,
		"max_progress": 0.36,
		"count": 4,
		"hover_y": 0.06,
	},
	{
		"tier": 3,
		"name": "Little Mouth",
		"scene_path": "res://scenes/obstacles/hazards/little_mouth_hazard.tscn",
		"min_progress": 0.28,
		"max_progress": 0.52,
		"count": 4,
		"hover_y": 0.02,
	},
	{
		"tier": 4,
		"name": "Scary Little Face",
		"scene_path": "res://scenes/obstacles/hazards/scary_face_hazard.tscn",
		"min_progress": 0.44,
		"max_progress": 0.68,
		"count": 4,
		"hover_y": 0.18,
	},
	{
		"tier": 5,
		"name": "Pyramid Ghost",
		"scene_path": "res://scenes/obstacles/hazards/pyramid_ghost_hazard.tscn",
		"min_progress": 0.60,
		"max_progress": 0.82,
		"count": 4,
		"hover_y": 0.72,
	},
	{
		"tier": 6,
		"name": "Mummy Face",
		"scene_path": "res://scenes/obstacles/hazards/mummy_face_hazard.tscn",
		"min_progress": 0.74,
		"max_progress": 0.92,
		"count": 4,
		"hover_y": 0.22,
	},
	{
		"tier": 7,
		"name": "Unwrapped Mummy",
		"scene_path": "res://scenes/obstacles/hazards/unwrapped_mummy_hazard.tscn",
		"min_progress": 0.84,
		"max_progress": 0.98,
		"count": 3,
		"hover_y": 0.08,
	},
]

var _coordinator: Node = null
var _spawned_hazards: Array[Node] = []


func get_coordinator() -> Node:
	return _coordinator


func get_spawned_hazards() -> Array[Node]:
	var valid: Array[Node] = []
	for h in _spawned_hazards:
		if h != null and is_instance_valid(h):
			valid.append(h)
	_spawned_hazards = valid
	return _spawned_hazards.duplicate()


func clear_hazards() -> void:
	for h in _spawned_hazards:
		if h != null and is_instance_valid(h):
			h.queue_free()
	_spawned_hazards.clear()

	if _coordinator != null and is_instance_valid(_coordinator):
		_coordinator.queue_free()
	_coordinator = null


func populate_hazards(
	terrain_data: RefCounted,
	player: Node3D,
	rng: RandomNumberGenerator,
	config: Dictionary = {}
) -> Node:
	clear_hazards()

	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.seed = 4242

	_coordinator = BITE_COORDINATOR_SCRIPT.new()
	_coordinator.name = "BiteCoordinator"
	add_child(_coordinator)

	if terrain_data == null:
		push_warning("HazardSpawner.populate_hazards called with null terrain_data.")
		return _coordinator

	var start_pos: Vector3 = terrain_data.get("start_pos") if terrain_data.get("start_pos") != null else Vector3(0.0, 0.0, -5.0)
	var summit_pos: Vector3 = terrain_data.get("summit_pos") if terrain_data.get("summit_pos") != null else Vector3(0.0, 74.0, -175.0)
	var bridge_gaps: Array = []
	var gaps_var: Variant = terrain_data.get("bridge_gaps")
	if typeof(gaps_var) == TYPE_ARRAY:
		bridge_gaps = gaps_var

	var count_scale := float(config.get("hazard_count_scale", 1.0))

	for spec in TIER_SPECS:
		var scene_path := String(spec["scene_path"])
		if not ResourceLoader.exists(scene_path):
			push_warning("HazardSpawner: hazard scene not found yet: %s" % scene_path)
			continue
		var packed := ResourceLoader.load(scene_path) as PackedScene
		if packed == null:
			push_warning("HazardSpawner: failed to load PackedScene: %s" % scene_path)
			continue

		var min_p := float(spec["min_progress"])
		var max_p := float(spec["max_progress"])
		var target_count := maxi(1, int(round(float(spec["count"]) * count_scale)))
		var hover_y := float(spec["hover_y"])
		var tier_num := int(spec["tier"])

		for i in range(target_count):
			var base_t := (float(i) + 0.5) / float(target_count)
			var jitter := rng.randf_range(-0.08, 0.08) / float(target_count)
			var progress := clampf(lerpf(min_p, max_p, clampf(base_t + jitter, 0.02, 0.98)), min_p, max_p)
			var z_pos := _nudge_out_of_bridge_gaps(lerpf(start_pos.z, summit_pos.z, progress), bridge_gaps, start_pos.z, summit_pos.z)

			var spine := _get_spine(terrain_data, z_pos)
			var center_x := float(spine.get("center_x", 0.0))
			var half_width := maxf(2.0, float(spine.get("half_width", 5.5)))

			# Alternate left/right shoulders so climbable center lanes stay readable.
			var side_sign := -1.0 if ((i + tier_num) % 2 == 0) else 1.0
			var lat_mag := rng.randf_range(0.18, 0.72) * half_width
			var x_pos := center_x + side_sign * lat_mag

			var y_pos := float(spine.get("surface_y", 0.0))
			if terrain_data.has_method("sample_height_and_normal"):
				var sample: Variant = terrain_data.sample_height_and_normal(x_pos, z_pos)
				if typeof(sample) == TYPE_DICTIONARY and bool(sample.get("in_bounds", false)):
					y_pos = float(sample.get("y", y_pos))

			var spawn_pos := Vector3(x_pos, y_pos + hover_y, z_pos)
			var hazard := packed.instantiate()
			if hazard == null:
				continue

			hazard.name = "%s_%d_%d" % [String(spec["name"]).replace(" ", ""), tier_num, i + 1]
			add_child(hazard)
			if hazard is Node3D:
				(hazard as Node3D).global_position = spawn_pos
				(hazard as Node3D).rotation.y = rng.randf_range(-0.6, 0.6)

			if hazard.has_method("configure"):
				hazard.configure(_coordinator, terrain_data, player)
			elif _coordinator.has_method("register_hazard"):
				_coordinator.register_hazard(hazard)

			_spawned_hazards.append(hazard)

	return _coordinator


func _get_spine(terrain_data: RefCounted, z_pos: float) -> Dictionary:
	if terrain_data.has_method("get_path_spine_at_z"):
		var res: Variant = terrain_data.get_path_spine_at_z(z_pos)
		if typeof(res) == TYPE_DICTIONARY:
			return res
	return {"center_x": 0.0, "half_width": 5.5, "surface_y": 0.0, "slope_deg": 24.0}


func _nudge_out_of_bridge_gaps(z_pos: float, bridge_gaps: Array, start_z: float, summit_z: float) -> float:
	var z := z_pos
	for gap_var in bridge_gaps:
		if typeof(gap_var) != TYPE_DICTIONARY:
			continue
		var gap: Dictionary = gap_var
		var z_a := float(gap.get("z_start", 0.0))
		var z_b := float(gap.get("z_end", 0.0))
		var z_low := minf(z_a, z_b) - 1.4
		var z_high := maxf(z_a, z_b) + 1.4
		if z >= z_low and z <= z_high:
			var dist_low := absf(z - z_low)
			var dist_high := absf(z_high - z)
			z = z_low - 0.6 if dist_low <= dist_high else z_high + 0.6
	var min_z := minf(start_z, summit_z) + 1.5
	var max_z := maxf(start_z, summit_z) - 2.0
	return clampf(z, min_z, max_z)
