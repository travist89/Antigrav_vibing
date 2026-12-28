extends RefCounted

## Official 13-Level Lifecycle Campaign Order:
## Act I (YOUNG):  0 Giant Beanstalk, 1 Grassy Knoll
## Act II (ADULT): 2 San Francisco, 3 Inside the Internet, 4 Great Wall, 5 Snowy Mountain, 6 Tokyo Escalator, 7 Egypt Pyramid
## Act III (OLD):  8 Mount Olympus, 9 Mars Olympus Mons, 10 Volcano Caldera, 11 Cosmic Valhalla, 12 Mustard Heaven

const LEVEL_SCRIPTS: Array = [
	preload("res://scenes/levels/level_08_giant_beanstalk.gd"),
	preload("res://scenes/levels/level_03_grassy_knoll.gd"),
	preload("res://scenes/levels/level_01_san_francisco.gd"),
	preload("res://scenes/levels/level_12_inside_the_internet.gd"),
	preload("res://scenes/levels/level_06_great_wall.gd"),
	preload("res://scenes/levels/level_02_snowy_mountain.gd"),
	preload("res://scenes/levels/level_07_tokyo_escalator.gd"),
	null, # 7 = Built-in SisyphusHill (Egypt Pyramid & Scorpion King — Adult Climax!)
	preload("res://scenes/levels/level_04_mount_olympus.gd"),
	preload("res://scenes/levels/level_09_mars_olympus_mons.gd"),
	preload("res://scenes/levels/level_05_volcano_caldera.gd"),
	preload("res://scenes/levels/level_10_cosmic_valhalla.gd"),
	preload("res://scenes/levels/level_11_mustard_heaven.gd"),
]

const LEVEL_AGE_STAGES: Array[int] = [
	0, 0,                # YOUNG (Beanstalk, Grassy Knoll)
	1, 1, 1, 1, 1, 1,    # ADULT (SF, Inside the Internet, Great Wall, Snowy, Tokyo, Egypt)
	2, 2, 2, 2, 2,       # OLD   (Olympus, Mars, Volcano, Valhalla, Mustard Heaven)
]

const EGYPT_LEVEL_INDEX: int = 7

var _active_index: int = EGYPT_LEVEL_INDEX
var _active_custom_level: Node3D = null


func get_level_count() -> int:
	return LEVEL_SCRIPTS.size()


func get_active_index() -> int:
	return _active_index


func is_custom_level_active() -> bool:
	return _active_index != EGYPT_LEVEL_INDEX and is_instance_valid(_active_custom_level)


func get_active_custom_level() -> Node3D:
	return _active_custom_level if is_instance_valid(_active_custom_level) else null


func get_catalog_entries() -> Array[Dictionary]:
	var age_tags := ["[YOUNG]", "[ADULT]", "[OLD]"]
	var entries: Array[Dictionary] = []
	for i in range(LEVEL_SCRIPTS.size()):
		var age := LEVEL_AGE_STAGES[i]
		var tag: String = age_tags[clampi(age, 0, 2)]
		var scr: Variant = LEVEL_SCRIPTS[i]
		if scr == null:
			entries.append({
				"index": i,
				"age_stage": age,
				"id": "egypt_pyramid",
				"name": "%d. %s Egypt Pyramid (Scorpion King)" % [i + 1, tag],
				"subtitle": "Adult Climax: Giza Pyramid climb & Anubis Duat Underworld",
				"mascot_name": "Osiris & Anubis",
				"length_m": 180,
				"height_m": 76,
			})
		elif scr.has_method("get_level_info"):
			var info: Dictionary = scr.get_level_info().duplicate()
			info["index"] = i
			info["age_stage"] = age
			var raw_name := str(info.get("name", "Level %d" % (i + 1)))
			# Strip old leading number prefix if present for clean lifecycle numbering.
			var dot_idx := raw_name.find(". ")
			if dot_idx >= 0 and dot_idx <= 2:
				raw_name = raw_name.substr(dot_idx + 2)
			info["name"] = "%d. %s %s" % [i + 1, tag, raw_name]
			entries.append(info)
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

	if clamped == EGYPT_LEVEL_INDEX:
		if is_instance_valid(egypt_hill):
			egypt_hill.visible = true
			egypt_hill.process_mode = Node.PROCESS_MODE_INHERIT
			if egypt_hill.has_method("reset_course_state"):
				egypt_hill.reset_course_state()
		if is_instance_valid(art_fx_root):
			art_fx_root.visible = true
		return get_catalog_entries()[EGYPT_LEVEL_INDEX]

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
			if lvl.has_signal("mustard_mary_ascent_completed") and main_scene.has_method("_on_mustard_mary_ascent_completed"):
				lvl.mustard_mary_ascent_completed.connect(Callable(main_scene, "_on_mustard_mary_ascent_completed"))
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
