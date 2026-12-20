extends RefCounted

## Manages switching cleanly between Level 0 (Chef's Egypt Pyramid / Scorpion King)
## and Levels 1–10 (10 long-form Sisyphus climbs with unique milestone mascots).

const LEVEL_SCRIPTS: Array = [
	null, # 0 = Built-in SisyphusHill (Egypt Pyramid & Scorpion King)
	preload("res://scenes/levels/level_01_san_francisco.gd"),
	preload("res://scenes/levels/level_02_snowy_mountain.gd"),
	preload("res://scenes/levels/level_03_grassy_knoll.gd"),
	preload("res://scenes/levels/level_04_mount_olympus.gd"),
	preload("res://scenes/levels/level_05_volcano_caldera.gd"),
	preload("res://scenes/levels/level_06_great_wall.gd"),
	preload("res://scenes/levels/level_07_tokyo_escalator.gd"),
	preload("res://scenes/levels/level_08_giant_beanstalk.gd"),
	preload("res://scenes/levels/level_09_mars_olympus_mons.gd"),
	preload("res://scenes/levels/level_10_cosmic_valhalla.gd"),
]

var _active_index: int = 0
var _active_custom_level: Node3D = null


func get_level_count() -> int:
	return LEVEL_SCRIPTS.size()


func get_active_index() -> int:
	return _active_index


func is_custom_level_active() -> bool:
	return _active_index > 0 and is_instance_valid(_active_custom_level)


func get_active_custom_level() -> Node3D:
	return _active_custom_level if is_instance_valid(_active_custom_level) else null


func get_catalog_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = [
		{
			"index": 0,
			"id": "egypt_pyramid",
			"name": "0. Egypt Pyramid (Scorpion King)",
			"subtitle": "Chef's Giza Pyramid climb & Anubis Duat Underworld",
			"mascot_name": "Osiris & Anubis",
			"length_m": 180,
			"height_m": 76,
		}
	]
	for i in range(1, LEVEL_SCRIPTS.size()):
		var scr: Variant = LEVEL_SCRIPTS[i]
		if scr != null and scr.has_method("get_level_info"):
			var info: Dictionary = scr.get_level_info().duplicate()
			info["index"] = i
			entries.append(info)
		else:
			entries.append({
				"index": i,
				"id": "level_%02d" % i,
				"name": "%d. Sisyphus Hill %d" % [i, i],
				"subtitle": "Long uphill climb",
				"mascot_name": "Mascot",
				"length_m": 550,
				"height_m": 180,
			})
	return entries


func get_catalog_labels() -> Array[String]:
	var labels: Array[String] = []
	for e in get_catalog_entries():
		labels.append(str(e.get("name", "Level")))
	return labels


func switch_level(
	main_scene: Node3D,
	index: int,
	on_summit: Callable,
	on_off_path: Callable,
	on_milestone: Callable
) -> Dictionary:
	var clamped := clampi(index, 0, LEVEL_SCRIPTS.size() - 1)
	_active_index = clamped

	# Remove any previously spawned custom level cleanly.
	if is_instance_valid(_active_custom_level):
		if _active_custom_level.get_parent() != null:
			_active_custom_level.get_parent().remove_child(_active_custom_level)
		_active_custom_level.queue_free()
		_active_custom_level = null

	if main_scene != null and main_scene.is_inside_tree():
		main_scene.get_tree().call_group("rolling_boulders", "queue_free")

	var egypt_hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	var art_fx_root: Node3D = main_scene.get_node_or_null("ArtFxRoot") as Node3D
	var player: Node3D = main_scene.get_node_or_null("BrokenLegPlayer") as Node3D
	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D

	if clamped == 0:
		if is_instance_valid(egypt_hill):
			egypt_hill.visible = true
			egypt_hill.process_mode = Node.PROCESS_MODE_INHERIT
			if egypt_hill.has_method("reset_course_state"):
				egypt_hill.reset_course_state()
		if is_instance_valid(art_fx_root):
			art_fx_root.visible = true
		return get_catalog_entries()[0]

	# Disable Egypt hill & Egypt art props while playing Levels 1–10.
	if is_instance_valid(egypt_hill):
		egypt_hill.visible = false
		egypt_hill.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(art_fx_root):
		art_fx_root.visible = false

	var scr: Variant = LEVEL_SCRIPTS[clamped]
	if scr != null:
		var lvl := scr.new() as Node3D
		if lvl != null:
			lvl.name = "ActiveCustomLevel"
			main_scene.add_child(lvl)
			_active_custom_level = lvl

			if lvl.has_method("configure_player") and is_instance_valid(player):
				lvl.configure_player(player)
			if lvl.has_signal("player_reached_summit") and on_summit.is_valid():
				lvl.player_reached_summit.connect(on_summit)
			if lvl.has_signal("player_left_main_path") and on_off_path.is_valid():
				lvl.player_left_main_path.connect(on_off_path)
			if lvl.has_signal("milestone_reached") and on_milestone.is_valid():
				lvl.milestone_reached.connect(on_milestone)
			if lvl.has_signal("persona_checkpoint_triggered") and main_scene.has_method("_on_persona_checkpoint_triggered"):
				lvl.persona_checkpoint_triggered.connect(Callable(main_scene, "_on_persona_checkpoint_triggered"))
			if lvl.has_method("apply_level_environment"):
				lvl.apply_level_environment(world_env, sun)

	var entries := get_catalog_entries()
	return entries[clamped] if clamped < entries.size() else {}


func hide_active_level_for_afterlife(main_scene: Node3D) -> void:
	if is_custom_level_active():
		_active_custom_level.visible = false
		_active_custom_level.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		var egypt_hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
		var art_fx_root: Node3D = main_scene.get_node_or_null("ArtFxRoot") as Node3D
		if is_instance_valid(egypt_hill):
			egypt_hill.visible = false
			egypt_hill.process_mode = Node.PROCESS_MODE_DISABLED
		if is_instance_valid(art_fx_root):
			art_fx_root.visible = false


func restore_active_level_after_afterlife(main_scene: Node3D) -> bool:
	## Returns true if a custom level (1–10) was restored, false if Level 0 (Egypt) should be restored.
	if is_custom_level_active():
		_active_custom_level.visible = true
		_active_custom_level.process_mode = Node.PROCESS_MODE_INHERIT
		if _active_custom_level.has_method("reset_course_state"):
			_active_custom_level.reset_course_state()
		var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
		var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
		if _active_custom_level.has_method("apply_level_environment"):
			_active_custom_level.apply_level_environment(world_env, sun)
		return true
	return false


func get_active_milestones() -> Array[Dictionary]:
	if is_custom_level_active() and _active_custom_level.has_method("get_milestone_positions"):
		return _active_custom_level.get_milestone_positions()
	return []
