extends Node3D

const PrototypeManager = preload("res://scenes/player/prototypes/prototype_manager.gd")
const ArtManagerScript = preload("res://scenes/art/art_manager.gd")
const LevelManagerScript = preload("res://scenes/levels/level_manager.gd")
const SkyboxLoader = preload("res://scenes/scenery/skybox_loader.gd")
const PersonaCardPopupScript = preload("res://scenes/ui/persona_card_popup.gd")
const TitleScreenScript = preload("res://scenes/ui/title_screen.gd")
const PauseMenuScript = preload("res://scenes/ui/pause_menu.gd")
const MustardCutsceneScript = preload("res://scenes/finale/mustard_heaven_cutscene.gd")
const AgeTransitionCutsceneScript = preload("res://scenes/ui/age_transition_cutscene.gd")
const DEFAULT_CONTROL_SCHEME_INDEX: int = 3
const STARTING_LIVES: int = 3
const MAX_LIVES: int = 9

@onready var player: Node3D = $BrokenLegPlayer
@onready var hill: Node3D = $SisyphusHill
@onready var hud: CanvasLayer = $HUD
@onready var switcher: CanvasLayer = $PrototypeSwitcher
@onready var control_switcher: CanvasLayer = $ControlSwitcher
@onready var art_switcher: CanvasLayer = $ArtSwitcher
@onready var art_fx_root: Node3D = $ArtFxRoot
@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var directional_light: DirectionalLight3D = $DirectionalLight3D
@onready var afterlife_crossing: Node3D = $AfterlifeCrossing
@onready var afterlife_overlay: CanvasLayer = $AfterlifeOverlay
@onready var weather_fx_root: Node3D = $WeatherFxRoot
@onready var debug_menu: CanvasLayer = $MasterDebugMenu

var _art_manager: Variant = null
var _level_manager: Variant = null
var _active_art_index: int = 7
var _active_prototype_index: int = 1
var _active_age_stage: int = PrototypeManager.AgeStage.YOUNG
var _active_level_index: int = 0
var _art_defaults_captured: bool = false
var _in_respawn: bool = false
var _advancing_level: bool = false
var _duat_env: Environment = null
var _duat_saved_dir_light: Dictionary = {}
var _persona_card: CanvasLayer = null
var _title_screen: CanvasLayer = null
var _pause_menu: CanvasLayer = null
var _mustard_cutscene: Node3D = null
var _age_cutscene: Node3D = null
var _in_title_screen: bool = false
var _in_cutscene: bool = false
var _in_age_cutscene: bool = false
var _pending_age_level_index: int = -1
var _age_cutscene_return_to_title: bool = false
var _last_title_preview_map: int = -1
var _has_last_checkpoint: bool = false
var _last_checkpoint_pos: Vector3 = Vector3.ZERO
var _last_checkpoint_title: String = ""
var _lives: int = STARTING_LIVES


func _ready() -> void:
	add_to_group("game_life_manager")
	_persona_card = PersonaCardPopupScript.new()
	_persona_card.name = "PersonaCardPopup"
	add_child(_persona_card)

	_mustard_cutscene = MustardCutsceneScript.new()
	_mustard_cutscene.name = "MustardHeavenCutscene"
	add_child(_mustard_cutscene)
	if _mustard_cutscene.has_signal("cutscene_finished"):
		_mustard_cutscene.cutscene_finished.connect(_on_mustard_cutscene_finished)

	_age_cutscene = AgeTransitionCutsceneScript.new()
	_age_cutscene.name = "AgeTransitionCutscene"
	add_child(_age_cutscene)
	if _age_cutscene.has_signal("transition_finished"):
		_age_cutscene.transition_finished.connect(_on_age_transition_finished)

	_title_screen = TitleScreenScript.new()
	_title_screen.name = "TitleScreen"
	add_child(_title_screen)
	if _title_screen.has_signal("start_game_requested"):
		_title_screen.start_game_requested.connect(_on_title_start_game)
	if _title_screen.has_signal("mouse_sensitivity_changed"):
		_title_screen.mouse_sensitivity_changed.connect(_on_mouse_sensitivity_changed)
	if _title_screen.has_signal("preview_map_switch_requested"):
		_title_screen.preview_map_switch_requested.connect(_on_title_preview_map_switch)

	_pause_menu = PauseMenuScript.new()
	_pause_menu.name = "PauseMenu"
	add_child(_pause_menu)
	if _pause_menu.has_method("set_can_pause_callback"):
		_pause_menu.set_can_pause_callback(can_open_pause_menu)
	if _pause_menu.has_signal("pause_opened"):
		_pause_menu.pause_opened.connect(_on_pause_menu_opened)
	if _pause_menu.has_signal("resume_requested"):
		_pause_menu.resume_requested.connect(_on_pause_resume_requested)
	if _pause_menu.has_signal("restart_requested"):
		_pause_menu.restart_requested.connect(_on_pause_restart_requested)
	if _pause_menu.has_signal("open_debug_requested"):
		_pause_menu.open_debug_requested.connect(_on_pause_open_debug_requested)
	if _pause_menu.has_signal("title_screen_requested"):
		_pause_menu.title_screen_requested.connect(_on_pause_title_screen_requested)

	if player != null and hud != null:
		player.stats_updated.connect(hud.on_player_stats_updated)
		player.tool_hud_updated.connect(hud.on_tool_hud_updated)
		player.summit_reached.connect(hud.on_summit_reached)

	if hill != null:
		if hill.has_signal("player_reached_summit") and player != null:
			hill.player_reached_summit.connect(_on_custom_level_summit)
		if hill.has_method("configure_player"):
			hill.configure_player(player)
		if hill.has_signal("player_left_main_path"):
			hill.player_left_main_path.connect(_on_player_left_main_path)

	if player != null:
		if player.has_signal("death_sky_launch_started"):
			player.death_sky_launch_started.connect(_on_death_sky_launch_started)
		if player.has_signal("sky_launch_completed"):
			player.sky_launch_completed.connect(_on_sky_launch_completed)
		if player.has_signal("manual_respawn_requested"):
			player.manual_respawn_requested.connect(_respawn_from_afterlife)

	if afterlife_crossing != null:
		afterlife_crossing.visible = false
		afterlife_crossing.process_mode = Node.PROCESS_MODE_DISABLED
		if afterlife_crossing.has_signal("osiris_dialogue_changed"):
			afterlife_crossing.osiris_dialogue_changed.connect(_on_osiris_dialogue_changed)
		if afterlife_crossing.has_signal("player_fell_in_water"):
			afterlife_crossing.player_fell_in_water.connect(_on_afterlife_water_fell)
		if afterlife_crossing.has_signal("crossing_completed"):
			afterlife_crossing.crossing_completed.connect(_on_afterlife_crossing_completed)
		if afterlife_crossing.has_signal("portal_whiteout_progress"):
			afterlife_crossing.portal_whiteout_progress.connect(_on_portal_whiteout_progress)
		if afterlife_crossing.has_signal("age_powerup_selected"):
			afterlife_crossing.age_powerup_selected.connect(_on_age_powerup_selected)
		if afterlife_crossing.has_signal("water_grab_completed"):
			afterlife_crossing.water_grab_completed.connect(_respawn_from_afterlife)

	if afterlife_overlay != null and afterlife_overlay.has_method("hide_overlay"):
		afterlife_overlay.hide_overlay()

	if switcher != null:
		switcher.prototype_selected.connect(_on_prototype_selected)
		_on_prototype_selected(1)

	if control_switcher != null:
		control_switcher.scheme_selected.connect(_on_control_scheme_selected)
	if player != null:
		_on_control_scheme_selected(DEFAULT_CONTROL_SCHEME_INDEX)

	_art_manager = ArtManagerScript.new()
	var art_names: Array[String] = _art_manager.get_catalog_names()
	_level_manager = LevelManagerScript.new()
	var level_labels: Array[String] = _level_manager.get_catalog_labels()
	if art_switcher != null:
		if art_switcher.has_method("set_art_style_catalog"):
			art_switcher.set_art_style_catalog(art_names)
		art_switcher.art_style_selected.connect(_on_art_style_selected)
		call_deferred("_init_default_art_style")

	if debug_menu != null:
		debug_menu.bind_scene(self, player, weather_fx_root, art_names)
		debug_menu.sync_selection(DEFAULT_CONTROL_SCHEME_INDEX, _active_prototype_index, _active_art_index, _active_age_stage)
		if debug_menu.has_method("set_level_catalog"):
			debug_menu.set_level_catalog(level_labels)
		if debug_menu.has_signal("level_requested"):
			debug_menu.level_requested.connect(_on_level_selected)
		if debug_menu.has_signal("milestone_warp_requested"):
			debug_menu.milestone_warp_requested.connect(_on_milestone_warp_requested)
		debug_menu.control_scheme_requested.connect(_on_control_scheme_selected)
		debug_menu.prototype_requested.connect(_on_prototype_selected)
		if debug_menu.has_signal("age_model_requested"):
			debug_menu.age_model_requested.connect(_on_age_model_selected)
		debug_menu.art_style_requested.connect(_on_art_style_selected)
		debug_menu.floating_switchers_toggled.connect(_set_floating_switchers_visible)
		# Keep screen clean by default — all options live inside MasterDebugMenu [~ / F12]
		# while hotkeys (0-5, F1-F10, [ / ], PgUp/PgDn) remain active!
		_set_floating_switchers_visible(false)

	call_deferred("_sync_lives_hud", 0)


func get_lives() -> int:
	return _lives


func award_extra_life(reason: String = "+1 LIFE!") -> void:
	var prev_lives := _lives
	_lives = mini(MAX_LIVES, _lives + 1)
	var gained := _lives - prev_lives
	_sync_lives_hud(1 if gained > 0 else 0)
	var trimmed := reason.strip_edges()
	var base_msg := trimmed if not trimmed.is_empty() else "+1 LIFE!"
	var full_msg := (
		"%s (%d %s)" % [base_msg, _lives, "LIFE" if _lives == 1 else "LIVES"]
		if gained > 0
		else "%s (MAX %d LIVES!)" % [base_msg, MAX_LIVES]
	)
	if hud != null and hud.has_method("show_transient_alert"):
		hud.show_transient_alert(full_msg, 3.6)


func _sync_lives_hud(delta_change: int = 0) -> void:
	if player == null or not is_instance_valid(player):
		return
	var health_hud: Variant = player.get("_young_health_hud")
	if health_hud == null or not is_instance_valid(health_hud):
		health_hud = player.get_node_or_null("YoungHealthHud")
	if is_instance_valid(health_hud) and health_hud.has_method("update_lives"):
		health_hud.update_lives(_lives, delta_change)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_F7 and not _in_cutscene and not _in_age_cutscene:
				var from_age: int = PrototypeManager.AgeStage.YOUNG if _active_age_stage == PrototypeManager.AgeStage.YOUNG else PrototypeManager.AgeStage.MIDDLE_AGE
				var to_age: int = PrototypeManager.AgeStage.MIDDLE_AGE if _active_age_stage == PrototypeManager.AgeStage.YOUNG else PrototypeManager.AgeStage.OLD
				_start_age_transition_cutscene(from_age, to_age, -1)
				get_viewport().set_input_as_handled()
				return
			elif ke.keycode == KEY_F8 and not _in_cutscene and not _in_age_cutscene:
				if _in_title_screen and is_instance_valid(_title_screen) and _title_screen.has_method("close_title_screen"):
					_in_title_screen = false
					_title_screen.close_title_screen()
				_on_mustard_mary_ascent_completed()
				get_viewport().set_input_as_handled()
				return
			elif ke.keycode == KEY_F9 and not _in_title_screen and not _in_age_cutscene:
				_open_title_screen()
				get_viewport().set_input_as_handled()
				return
			if not _in_title_screen and not _in_cutscene and not _in_age_cutscene and _level_manager != null:
				var count: int = int(_level_manager.get_level_count())
				if ke.keycode == KEY_PAGEDOWN:
					_on_level_selected((_active_level_index + 1) % count)
					get_viewport().set_input_as_handled()
				elif ke.keycode == KEY_PAGEUP:
					_on_level_selected((_active_level_index - 1 + count) % count)
					get_viewport().set_input_as_handled()


func _init_default_art_style() -> void:
	if _art_manager == null:
		return
	if not _art_defaults_captured:
		_art_manager.capture_defaults(self)
		_art_defaults_captured = true
	_update_art_switcher_ui(_active_art_index)
	# Launch directly into the In-Engine 3D Title Screen!
	_open_title_screen()


func _set_floating_switchers_visible(show_panels: bool) -> void:
	if switcher != null:
		switcher.visible = show_panels
	if control_switcher != null:
		control_switcher.visible = show_panels
	if art_switcher != null:
		art_switcher.visible = show_panels


func _on_age_model_selected(age_stage: int, model_index: int) -> void:
	var stage_changed := (age_stage != _active_age_stage)
	_active_age_stage = age_stage
	_active_prototype_index = model_index
	var am_age := get_node_or_null("/root/AudioManager")
	if am_age != null and am_age.has_method("set_age_stage"):
		am_age.set_age_stage(_active_age_stage)
	if player != null and player.has_method("set_age_stage"):
		var ctrl_info: Dictionary = player.set_age_stage(_active_age_stage)
		if hud != null:
			hud.set_controls_help(str(ctrl_info.get("name", "")), str(ctrl_info.get("help", "")))
	_on_prototype_selected(_active_prototype_index)
	if stage_changed and hud != null and hud.has_method("show_transient_alert"):
		var label := "MIDDLE AGE STAGE (GIANT 3RD LEG)"
		if _active_age_stage == PrototypeManager.AgeStage.YOUNG:
			label = "YOUNG STAGE (NO 3RD LEG — LEAP, CRAWL & ROLL)"
		elif _active_age_stage == PrototypeManager.AgeStage.OLD:
			label = "OLD AGE STAGE (COMPACT 3RD LEG — POP ED PILLS!)"
		hud.show_transient_alert(label)


func _on_prototype_selected(index: int) -> void:
	_active_prototype_index = index
	var info: Dictionary = PrototypeManager.apply_prototype(player, index, _active_age_stage)
	if switcher != null:
		switcher.set_active_prototype(index, str(info.get("name", "")), str(info.get("tagline", "")))
	if debug_menu != null:
		debug_menu.sync_selection(-1, index, -1, _active_age_stage)


func _on_control_scheme_selected(index: int) -> void:
	var info: Dictionary = player.set_control_scheme(index)
	var display_name: String = str(info.get("name", ""))
	var help_text: String = str(info.get("help", ""))
	if control_switcher != null:
		control_switcher.set_active_scheme(index, display_name)
	if hud != null:
		hud.set_controls_help(display_name, help_text)
	if debug_menu != null:
		debug_menu.sync_selection(index, -1, -1)


func _on_art_style_selected(index: int) -> void:
	if _art_manager == null or art_fx_root == null:
		return
	var max_idx: int = maxi(0, _art_manager.ART_STYLES.size() - 1)
	_active_art_index = clampi(index, 0, max_idx)

	# Preserve Duat underworld WorldEnvironment while outside CLIMBING state,
	# and preserve bespoke sky environments on Levels 1–10.
	if not _is_player_climbing() or (_level_manager != null and _level_manager.is_custom_level_active()):
		_update_art_switcher_ui(_active_art_index)
		return

	if not _art_defaults_captured:
		_art_manager.capture_defaults(self)
		_art_defaults_captured = true

	var info: Dictionary = _art_manager.apply_style(self, art_fx_root, _active_art_index)
	if art_switcher != null:
		art_switcher.set_active_art_style(_active_art_index, str(info.get("name", "")), str(info.get("vibe", "")))
	if debug_menu != null:
		debug_menu.sync_selection(-1, -1, _active_art_index)


func _is_player_climbing() -> bool:
	if player == null or not player.has_method("get_player_state"):
		return true
	return int(player.get_player_state()) == 0


func _update_art_switcher_ui(index: int) -> void:
	if art_switcher == null or _art_manager == null:
		return
	var clamped: int = clampi(index, 0, _art_manager.ART_STYLES.size() - 1)
	if clamped == 0:
		art_switcher.set_active_art_style(
			0,
			"0. Default 6x4K Egypt Sky",
			"Chef's pristine 6x4K golden-hour Egypt cubemap skybox & drifting 4K cloud dome"
		)
		return
	var style_script: Variant = _art_manager.ART_STYLES[clamped]
	if style_script != null:
		art_switcher.set_active_art_style(
			clamped,
			str(style_script.get_display_name()),
			str(style_script.get_vibe())
		)


func _on_player_left_main_path(reason: String) -> void:
	if player != null and player.has_method("trigger_sky_launch_death"):
		player.trigger_sky_launch_death(reason)


func _on_death_sky_launch_started(reason: String) -> void:
	var trimmed := reason.strip_edges()
	var alert_msg := trimmed if not trimmed.is_empty() else "OFF THE PATH! LAUNCHED TO THE DUAT!"
	if hud != null:
		if hud.has_method("clear_transient_alerts"):
			hud.clear_transient_alerts()
		if hud.has_method("show_transient_alert"):
			hud.show_transient_alert(alert_msg)
	if afterlife_overlay != null and afterlife_overlay.has_method("show_death_banner"):
		afterlife_overlay.show_death_banner(reason)


func _on_sky_launch_completed() -> void:
	_lives = maxi(0, _lives - 1)
	_sync_lives_hud(-1)

	# If lives remain (> 0), skip the Death River and respawn cleanly at checkpoint or Start Plaza!
	if _lives > 0:
		if afterlife_overlay != null and afterlife_overlay.has_method("hide_overlay"):
			afterlife_overlay.hide_overlay()

		if _level_manager != null and _level_manager.is_custom_level_active():
			var active_lvl: Node3D = _level_manager.get_active_custom_level()
			if is_instance_valid(active_lvl):
				if _has_last_checkpoint and active_lvl.has_method("reset_course_state_preserve_checkpoints"):
					active_lvl.reset_course_state_preserve_checkpoints()
				elif active_lvl.has_method("reset_course_state"):
					active_lvl.reset_course_state()
		elif hill != null and hill.has_method("reset_course_state"):
			hill.reset_course_state()

		if _has_last_checkpoint and _last_checkpoint_pos.is_finite() and player != null and player.has_method("respawn_to_position"):
			var target_origin := _last_checkpoint_pos + Vector3(0.0, 1.35, 3.0)
			player.respawn_to_position(target_origin)
		elif player != null and player.has_method("respawn_to_hill_start"):
			player.respawn_to_hill_start()

		if hud != null:
			if hud.has_method("clear_transient_alerts"):
				hud.clear_transient_alerts()
			if hud.has_method("show_transient_alert"):
				hud.show_transient_alert(
					"LIFE LOST! %d %s REMAINING" % [_lives, "LIFE" if _lives == 1 else "LIVES"],
					3.4
				)
		return

	# 0 Lives left — send the player to the Death River (Duat Underworld)!
	# Ensure hill default art environment is snapshotted before applying Duat lighting.
	if not _art_defaults_captured and _art_manager != null:
		_art_manager.capture_defaults(self)
		_art_defaults_captured = true

	if _level_manager != null:
		_level_manager.hide_active_level_for_afterlife(self)
	else:
		if hill != null:
			hill.visible = false
			hill.process_mode = Node.PROCESS_MODE_DISABLED

		if art_fx_root != null:
			art_fx_root.visible = false

	_apply_duat_environment()

	if afterlife_crossing != null:
		afterlife_crossing.visible = true
		afterlife_crossing.process_mode = Node.PROCESS_MODE_INHERIT
		if afterlife_crossing.has_method("start_crossing"):
			afterlife_crossing.start_crossing(player)

	if afterlife_overlay != null and afterlife_overlay.has_method("play_fade_in"):
		afterlife_overlay.play_fade_in(0.5)

	var am_duat := get_node_or_null("/root/AudioManager")
	if am_duat != null and am_duat.has_method("play_music_for_context"):
		am_duat.play_music_for_context("duat")


func _on_osiris_dialogue_changed(line: String) -> void:
	if afterlife_overlay != null and afterlife_overlay.has_method("set_osiris_dialogue"):
		afterlife_overlay.set_osiris_dialogue(line)


func _on_afterlife_water_fell(_player_pos: Vector3) -> void:
	var msg := "SWARMED & RIPPED APART BY RIVER CREATURES!"
	if afterlife_overlay != null:
		if afterlife_overlay.has_method("set_whiteout_alpha"):
			afterlife_overlay.set_whiteout_alpha(0.0)
		if afterlife_overlay.has_method("show_death_banner"):
			afterlife_overlay.show_death_banner(msg)
	if hud != null and hud.has_method("show_transient_alert"):
		hud.show_transient_alert(msg)


func _on_portal_whiteout_progress(ratio: float) -> void:
	if afterlife_overlay != null and afterlife_overlay.has_method("set_whiteout_alpha"):
		afterlife_overlay.set_whiteout_alpha(ratio)


func _on_afterlife_crossing_completed() -> void:
	_respawn_from_afterlife(true)


func _respawn_from_afterlife(fade_from_whiteout: bool = false) -> void:
	if _in_respawn:
		return
	var state: int = int(player.get_player_state()) if (player != null and player.has_method("get_player_state")) else 0
	var crossing_visible: bool = afterlife_crossing != null and afterlife_crossing.visible
	if state == 0 and not crossing_visible:
		return

	_in_respawn = true

	# 1. Hide AfterlifeOverlay (or hold blinding whiteout for smooth fade-out) & reset/disable AfterlifeCrossing.
	if afterlife_overlay != null:
		if fade_from_whiteout and afterlife_overlay.has_method("set_whiteout_alpha"):
			afterlife_overlay.set_whiteout_alpha(1.0)
		elif afterlife_overlay.has_method("hide_overlay"):
			afterlife_overlay.hide_overlay()
	if afterlife_crossing != null:
		if afterlife_crossing.has_method("reset_crossing"):
			afterlife_crossing.reset_crossing()
		afterlife_crossing.visible = false
		afterlife_crossing.process_mode = Node.PROCESS_MODE_DISABLED

	# 1b. Restore pre-Duat DirectionalLight3D baseline before level/art restoration.
	if directional_light != null and not _duat_saved_dir_light.is_empty():
		directional_light.light_color = _duat_saved_dir_light.get("color", Color.WHITE)
		directional_light.light_energy = float(_duat_saved_dir_light.get("energy", 1.0))
		directional_light.shadow_enabled = bool(_duat_saved_dir_light.get("shadow_enabled", true))
		directional_light.rotation_degrees = _duat_saved_dir_light.get("rotation_degrees", Vector3(-45.0, 28.0, 0.0))
		_duat_saved_dir_light.clear()

	# 2. Returning from Death River: restore full lives (3), clear checkpoint, reset 1-UP pickups,
	#    and re-enable + reset the active level at the START of the level they left off on!
	_lives = STARTING_LIVES
	_has_last_checkpoint = false
	_last_checkpoint_pos = Vector3.ZERO
	_last_checkpoint_title = ""
	if is_inside_tree():
		get_tree().call_group("one_up_pickups", "reset_pickup")

	var restored_custom := false
	if _level_manager != null:
		restored_custom = bool(_level_manager.restore_active_level_after_afterlife(self))

	if not restored_custom:
		if hill != null:
			hill.visible = true
			hill.process_mode = Node.PROCESS_MODE_INHERIT
		if art_fx_root != null:
			art_fx_root.visible = true

		# 3. Reset hill course state (rolling boulders, wheelbarrows, biting hazards, path monitor).
		if hill != null and hill.has_method("reset_course_state"):
			hill.reset_course_state()

	# 4. Respawn player cleanly back to StartPad of the level they left off on (with their new Boon!).
	if player != null and player.has_method("respawn_to_hill_start"):
		player.respawn_to_hill_start()

	_sync_lives_hud(STARTING_LIVES)

	# 5. Restore active [M] art style on Level 0 (Egypt) & clear transient HUD alerts.
	if not restored_custom and _art_defaults_captured and _art_manager != null and art_fx_root != null:
		var info: Dictionary = _art_manager.apply_style(self, art_fx_root, _active_art_index)
		if art_switcher != null:
			art_switcher.set_active_art_style(_active_art_index, str(info.get("name", "")), str(info.get("vibe", "")))

	if hud != null and hud.has_method("clear_transient_alerts"):
		hud.clear_transient_alerts()
	if hud != null and hud.has_method("show_transient_alert"):
		hud.show_transient_alert("REBORN FROM THE DUAT! %d LIVES RESTORED!" % _lives, 4.0)

	if fade_from_whiteout and afterlife_overlay != null and afterlife_overlay.has_method("play_whiteout_fade_out"):
		afterlife_overlay.play_whiteout_fade_out(1.1)

	if _level_manager != null and _level_manager.has_method("get_catalog_entries"):
		var entries: Array = _level_manager.get_catalog_entries()
		if _active_level_index >= 0 and _active_level_index < entries.size():
			var cur_info: Dictionary = entries[_active_level_index] as Dictionary
			var am_res := get_node_or_null("/root/AudioManager")
			if am_res != null:
				if am_res.has_method("set_surface_for_level"):
					am_res.set_surface_for_level(str(cur_info.get("id", "stone")))
				if am_res.has_method("play_music_for_context"):
					am_res.play_music_for_context(_resolve_level_music_context(cur_info))

	_in_respawn = false


func _apply_duat_environment() -> void:
	if _duat_env == null:
		var sky := SkyboxLoader.build_layered_sky("res://assets/textures/skyboxes/duat_underworld", {
			"sky_energy": 0.42,
			"enable_cloud_layer": true,
			"cloud_opacity": 0.32,
			"cloud_uv_scale": 0.38,
			"cloud_dome_curvature": 0.30,
			"cloud_drift_speed": 0.0045,
			"cloud_lit_color": Color(0.08, 0.18, 0.20),
			"cloud_shadow_color": Color(0.008, 0.018, 0.03),
			"cloud_silver_lining": 0.24,
			"cloud_horizon_fade_min": 0.06,
			"cloud_horizon_fade_max": 0.28,
			"sun_disc_color": Color(0.42, 0.65, 0.62),
			"sun_disc_size": 0.55,
			"sun_disc_intensity": 0.28,
			"mie_g": 0.78,
			"mie_intensity": 0.05,
			"horizon_haze_color": Color(0.015, 0.06, 0.08),
			"horizon_haze_strength": 0.14,
			"horizon_haze_falloff": 10.0,
			"ground_mist_color": Color(0.02, 0.08, 0.09),
		})
		if sky == null:
			var sky_mat := ProceduralSkyMaterial.new()
			sky_mat.sky_top_color = Color(0.006, 0.010, 0.024, 1.0)
			sky_mat.sky_horizon_color = Color(0.018, 0.06, 0.075, 1.0)
			sky_mat.ground_bottom_color = Color(0.004, 0.010, 0.014, 1.0)
			sky_mat.ground_horizon_color = Color(0.014, 0.05, 0.065, 1.0)
			sky_mat.sun_angle_max = 10.0
			sky = Sky.new()
			sky.sky_material = sky_mat

		var env := Environment.new()
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.04, 0.10, 0.12, 1.0)
		env.ambient_light_energy = 0.14
		env.tonemap_mode = Environment.TONE_MAPPER_ACES
		env.tonemap_exposure = 0.78
		env.tonemap_white = 6.2
		env.ssao_enabled = true
		env.ssao_intensity = 2.4
		env.ssao_radius = 1.4
		env.fog_enabled = true
		env.fog_light_color = Color(0.015, 0.055, 0.07, 1.0)
		env.fog_light_energy = 0.55
		env.fog_density = 0.012
		env.fog_sky_affect = 0.0
		env.fog_aerial_perspective = 0.18
		env.glow_enabled = true
		env.glow_intensity = 0.42
		env.glow_strength = 0.78
		env.glow_bloom = 0.12
		env.glow_hdr_threshold = 1.08
		env.adjustment_enabled = true
		env.adjustment_brightness = 0.92
		env.adjustment_contrast = 1.24
		env.adjustment_saturation = 1.18
		_duat_env = env

	if world_environment != null:
		world_environment.environment = _duat_env

	if directional_light != null:
		if _duat_saved_dir_light.is_empty():
			_duat_saved_dir_light = {
				"color": directional_light.light_color,
				"energy": directional_light.light_energy,
				"shadow_enabled": directional_light.shadow_enabled,
				"rotation_degrees": directional_light.rotation_degrees,
			}
		directional_light.light_color = Color(0.45, 0.72, 0.78, 1.0)
		directional_light.light_energy = 0.34
		directional_light.shadow_enabled = true
		directional_light.shadow_blur = 1.4
		directional_light.rotation_degrees = Vector3(-34.0, 148.0, 0.0)


func _on_level_selected(index: int) -> void:
	if _level_manager == null:
		return
	if _in_title_screen:
		_in_title_screen = false
		if is_instance_valid(_title_screen) and _title_screen.has_method("close_title_screen"):
			_title_screen.close_title_screen()
		if hud != null:
			hud.visible = true
		if player != null:
			player.visible = true
			player.process_mode = Node.PROCESS_MODE_INHERIT
			var cam_rig := player.get_node_or_null("CameraRig")
			if is_instance_valid(cam_rig):
				var cam := cam_rig.find_child("Camera3D", true, false) as Camera3D
				if is_instance_valid(cam):
					cam.current = true
	if _in_cutscene:
		_in_cutscene = false
		if is_instance_valid(_mustard_cutscene) and _mustard_cutscene.has_method("stop_cutscene"):
			_mustard_cutscene.stop_cutscene()
		if hud != null:
			hud.visible = true
		if player != null:
			player.visible = true
			player.process_mode = Node.PROCESS_MODE_INHERIT
	if _in_age_cutscene:
		_in_age_cutscene = false
		_pending_age_level_index = -1
		_age_cutscene_return_to_title = false
		if is_instance_valid(_age_cutscene) and _age_cutscene.has_method("stop_transition"):
			_age_cutscene.stop_transition()
		if hud != null:
			hud.visible = true
		if player != null:
			player.visible = true
			player.process_mode = Node.PROCESS_MODE_INHERIT
			var cam_rig := player.get_node_or_null("CameraRig")
			if is_instance_valid(cam_rig):
				var cam := cam_rig.find_child("Camera3D", true, false) as Camera3D
				if is_instance_valid(cam):
					cam.current = true
	if not _art_defaults_captured and _art_manager != null:
		_art_manager.capture_defaults(self)
		_art_defaults_captured = true

	# Ensure afterlife overlay/crossing are hidden cleanly if switching mid-afterlife.
	if afterlife_overlay != null and afterlife_overlay.has_method("hide_overlay"):
		afterlife_overlay.hide_overlay()
	if afterlife_crossing != null:
		if afterlife_crossing.has_method("reset_crossing"):
			afterlife_crossing.reset_crossing()
		afterlife_crossing.visible = false
		afterlife_crossing.process_mode = Node.PROCESS_MODE_DISABLED

	var info: Dictionary = _level_manager.switch_level(
		self,
		index,
		_on_custom_level_summit,
		_on_player_left_main_path,
		_on_milestone_reached
	)
	_active_level_index = int(_level_manager.get_active_index())
	_advancing_level = false
	_has_last_checkpoint = false
	_last_checkpoint_pos = Vector3.ZERO
	_last_checkpoint_title = ""

	# ALWAYS auto-sync the player's Lifecycle Age Stage & default leg scale to match the selected level!
	if info.has("age_stage"):
		var target_age := int(info["age_stage"])
		_on_age_model_selected(target_age, _active_prototype_index)
		if player != null and player.has_method("set_third_leg_scale"):
			var default_scale := 1.0 if target_age == PrototypeManager.AgeStage.MIDDLE_AGE else (0.72 if target_age == PrototypeManager.AgeStage.OLD else 1.0)
			player.set_third_leg_scale(default_scale, "level_start")

	if _active_level_index == LevelManagerScript.EGYPT_LEVEL_INDEX and _art_manager != null and art_fx_root != null:
		var art_info: Dictionary = _art_manager.apply_style(self, art_fx_root, _active_art_index)
		if art_switcher != null:
			art_switcher.set_active_art_style(_active_art_index, str(art_info.get("name", "")), str(art_info.get("vibe", "")))

	if player != null and player.has_method("respawn_to_hill_start"):
		player.respawn_to_hill_start()
	_sync_lives_hud(0)

	if hud != null:
		if hud.has_method("clear_transient_alerts"):
			hud.clear_transient_alerts()
		if hud.has_method("show_transient_alert"):
			var title := str(info.get("name", "Level"))
			var m_name := str(info.get("mascot_name", ""))
			var len_m := int(info.get("length_m", 0))
			hud.show_transient_alert("%s  (%dm | Mascot: %s)" % [title, len_m, m_name], 5.5)
	if _persona_card != null and _persona_card.has_method("hide_card"):
		_persona_card.hide_card()

	if debug_menu != null:
		if debug_menu.has_method("sync_level_selection"):
			debug_menu.sync_level_selection(_active_level_index, _level_manager.get_active_milestones())

	if is_instance_valid(_pause_menu) and _pause_menu.has_method("set_level_name"):
		_pause_menu.set_level_name(str(info.get("name", "Sisyphus Hill")))

	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		if am.has_method("set_surface_for_level"):
			am.set_surface_for_level(str(info.get("id", "stone")))
		if am.has_method("play_music_for_context"):
			am.play_music_for_context(_resolve_level_music_context(info))
		if am.has_method("play_level_start"):
			am.play_level_start()


func _resolve_level_music_context(info: Dictionary) -> String:
	var lvl_id := str(info.get("id", "")).to_lower()
	if lvl_id.contains("mustard"):
		return "mustard_heaven"
	if info.has("age_stage"):
		var st := int(info["age_stage"])
		if st == PrototypeManager.AgeStage.YOUNG:
			return "act_1"
		if st == PrototypeManager.AgeStage.OLD:
			return "act_3"
	return "act_2"


func _on_custom_level_summit() -> void:
	if _advancing_level:
		return
	_advancing_level = true
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_summit"):
		am.play_summit()
	if player != null and player.has_method("notify_summit_reached"):
		player.notify_summit_reached()
	award_extra_life("+1 LIFE — LEVEL CLEARED!")
	if _level_manager == null:
		return
	var next_idx := _active_level_index + 1
	var total := int(_level_manager.get_level_count())
	if next_idx < total:
		var entries: Array = _level_manager.get_catalog_entries()
		var next_name := str(entries[next_idx].get("name", "Next Level")) if next_idx < entries.size() else "Next Level"
		if hud != null and hud.has_method("show_transient_alert"):
			hud.show_transient_alert("SUMMIT CONQUERED! +1 LIFE (%d %s)\nADVANCING TO %s..." % [_lives, "LIFE" if _lives == 1 else "LIVES", next_name], 3.2)
		var timer := get_tree().create_timer(3.2)
		timer.timeout.connect(func() -> void:
			if _advancing_level and is_inside_tree():
				var stages: Array[int] = LevelManagerScript.LEVEL_AGE_STAGES
				var has_age_up: bool = (
					_active_level_index >= 0
					and _active_level_index < stages.size()
					and next_idx >= 0
					and next_idx < stages.size()
					and stages[next_idx] > stages[_active_level_index]
				)
				if has_age_up:
					_start_age_transition_cutscene(stages[_active_level_index], stages[next_idx], next_idx)
				else:
					_on_level_selected(next_idx)
		)
	else:
		if hud != null and hud.has_method("show_transient_alert"):
			hud.show_transient_alert("ALL %d LEVELS CONQUERED!\nYOU HAVE ASCENDED TO MUSTARD HEAVEN!" % LevelManagerScript.LEVEL_SCRIPTS.size(), 7.0)


func _on_milestone_reached(milestone_idx: int, title: String, mascot_name: String, message: String) -> void:
	if _level_manager != null and _level_manager.has_method("get_active_milestones"):
		var milestones: Array = _level_manager.get_active_milestones()
		for m: Dictionary in milestones:
			if int(m.get("index", -1)) == milestone_idx:
				var m_pos: Variant = m.get("pos", null)
				if m_pos is Vector3 and (m_pos as Vector3).is_finite():
					_last_checkpoint_pos = m_pos as Vector3
					_last_checkpoint_title = title
					_has_last_checkpoint = true
				break
	if hud != null and hud.has_method("show_transient_alert"):
		hud.show_transient_alert("MILESTONE %d: %s\n%s: \"%s\"" % [milestone_idx, title, mascot_name, message], 6.0)


func _on_milestone_warp_requested(pos: Vector3, title: String) -> void:
	if player == null or not pos.is_finite():
		return
	var target_origin := pos + Vector3(0.0, 1.35, 3.5)
	if player.has_method("respawn_to_position"):
		player.respawn_to_position(target_origin)
	elif player.has_method("respawn_to_hill_start"):
		player.respawn_to_hill_start()
	if hud != null and hud.has_method("show_transient_alert"):
		hud.show_transient_alert("WARPED TO %s!" % title, 3.0)


func _on_persona_checkpoint_triggered(persona: Dictionary) -> void:
	# 3rd-leg scale is applied once inside milestone_mascot.gd; here we only display the persona card.
	if _persona_card != null and _persona_card.has_method("show_persona"):
		_persona_card.show_persona(persona, 4.4)


func _on_age_powerup_selected(powerup: Dictionary) -> void:
	if player != null and player.has_method("set_active_age_powerup"):
		player.set_active_age_powerup(powerup)


func can_open_pause_menu() -> bool:
	return not _in_title_screen


func _on_pause_menu_opened() -> void:
	if debug_menu != null and debug_menu.has_method("close_drawer"):
		debug_menu.close_drawer()


func _on_pause_resume_requested() -> void:
	get_tree().paused = false


func _on_pause_restart_requested() -> void:
	get_tree().paused = false
	var state: int = int(player.get_player_state()) if (player != null and player.has_method("get_player_state")) else 0
	var crossing_visible: bool = afterlife_crossing != null and afterlife_crossing.visible
	if state != 0 or crossing_visible:
		_respawn_from_afterlife(false)
		return
	if player != null and player.has_method("respawn"):
		player.respawn()
	elif player != null and player.has_method("respawn_to_hill_start"):
		player.respawn_to_hill_start()


func _on_pause_open_debug_requested() -> void:
	get_tree().paused = false
	if debug_menu != null and debug_menu.has_method("open_drawer"):
		debug_menu.open_drawer()


func _on_pause_title_screen_requested() -> void:
	get_tree().paused = false
	if debug_menu != null and debug_menu.has_method("close_drawer"):
		debug_menu.close_drawer()
	_open_title_screen()


func _open_title_screen() -> void:
	get_tree().paused = false
	if is_instance_valid(_pause_menu) and _pause_menu.has_method("close_pause_menu"):
		_pause_menu.close_pause_menu(false, false)
	if debug_menu != null and debug_menu.has_method("close_drawer"):
		debug_menu.close_drawer()
	_in_title_screen = true
	_in_cutscene = false
	_in_age_cutscene = false
	_pending_age_level_index = -1
	_age_cutscene_return_to_title = false
	_has_last_checkpoint = false
	_last_checkpoint_pos = Vector3.ZERO
	_last_checkpoint_title = ""
	if is_instance_valid(_mustard_cutscene) and _mustard_cutscene.has_method("stop_cutscene"):
		_mustard_cutscene.stop_cutscene()
	if is_instance_valid(_age_cutscene) and _age_cutscene.has_method("stop_transition"):
		_age_cutscene.stop_transition()
	if _level_manager != null and _level_manager.has_method("hide_active_level_for_afterlife"):
		_level_manager.hide_active_level_for_afterlife(self)
	if hud != null:
		hud.visible = false
	if _persona_card != null and _persona_card.has_method("hide_card"):
		_persona_card.hide_card()
	if player != null:
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(_title_screen) and _title_screen.has_method("open_title_screen"):
		_title_screen.open_title_screen(self, _active_prototype_index)
	var am_title := get_node_or_null("/root/AudioManager")
	if am_title != null and am_title.has_method("play_music_for_context"):
		am_title.play_music_for_context("title")


func _on_title_preview_map_switch() -> void:
	if not _in_title_screen or _level_manager == null:
		return
	var count: int = int(_level_manager.get_level_count())
	if count <= 0:
		return
	var pick := randi() % count
	if count > 1 and pick == _last_title_preview_map:
		pick = (pick + 1 + (randi() % (count - 1))) % count
	_last_title_preview_map = pick

	_level_manager.switch_level(
		self,
		pick,
		_on_custom_level_summit,
		_on_player_left_main_path,
		_on_milestone_reached
	)
	if pick == LevelManagerScript.EGYPT_LEVEL_INDEX and _art_manager != null and art_fx_root != null:
		_art_manager.apply_style(self, art_fx_root, _active_art_index)

	# Position the live Title Screen character right on the loaded map overlooking moving NPCs & obstacles!
	var vantage := Vector3(0.0, 0.02, 1.5)
	var custom_lvl: Node3D = _level_manager.get_active_custom_level()
	if is_instance_valid(custom_lvl) and custom_lvl.has_method("sample_spine"):
		var z_spot := -38.0
		var sp: Dictionary = custom_lvl.sample_spine(z_spot)
		var cx := float(sp.get("x", 0.0))
		var cy := float(custom_lvl.sample_surface_y(cx, z_spot)) if custom_lvl.has_method("sample_surface_y") else float(sp.get("y", 0.0))
		vantage = Vector3(cx, cy + 0.02, z_spot)
	if is_instance_valid(_title_screen) and _title_screen.has_method("set_stage_world_vantage"):
		_title_screen.set_stage_world_vantage(vantage)


func _on_title_start_game(model_index: int) -> void:
	_in_title_screen = false
	_active_prototype_index = model_index
	_lives = STARTING_LIVES
	_sync_lives_hud(0)
	if is_instance_valid(_title_screen) and _title_screen.has_method("close_title_screen"):
		_title_screen.close_title_screen()
	if hud != null:
		hud.visible = true
	if player != null:
		player.visible = true
		player.process_mode = Node.PROCESS_MODE_INHERIT
		var cam_rig := player.get_node_or_null("CameraRig")
		if is_instance_valid(cam_rig):
			var cam := cam_rig.find_child("Camera3D", true, false) as Camera3D
			if is_instance_valid(cam):
				cam.current = true
	# Always start campaign on Level 1 ([YOUNG] Giant Beanstalk)!
	_on_level_selected(0)


func _on_mustard_mary_ascent_completed() -> void:
	if _in_cutscene:
		return
	_in_cutscene = true
	if _level_manager != null and _level_manager.has_method("hide_active_level_for_afterlife"):
		_level_manager.hide_active_level_for_afterlife(self)
	if hud != null:
		hud.visible = false
	if _persona_card != null and _persona_card.has_method("hide_card"):
		_persona_card.hide_card()
	if player != null:
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(_mustard_cutscene) and _mustard_cutscene.has_method("start_cutscene"):
		_mustard_cutscene.start_cutscene(_active_prototype_index)


func _on_mustard_cutscene_finished() -> void:
	_in_cutscene = false
	_open_title_screen()


func _start_age_transition_cutscene(from_age: int, to_age: int, next_level_index: int = -1) -> void:
	if _in_age_cutscene or _in_cutscene:
		return
	_age_cutscene_return_to_title = _in_title_screen and next_level_index < 0
	if _in_title_screen:
		_in_title_screen = false
		if is_instance_valid(_title_screen) and _title_screen.has_method("close_title_screen"):
			_title_screen.close_title_screen()
	_in_age_cutscene = true
	_pending_age_level_index = next_level_index
	if _level_manager != null and _level_manager.has_method("hide_active_level_for_afterlife"):
		_level_manager.hide_active_level_for_afterlife(self)
	if hud != null:
		hud.visible = false
	if _persona_card != null and _persona_card.has_method("hide_card"):
		_persona_card.hide_card()
	if player != null:
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(_age_cutscene) and _age_cutscene.has_method("start_transition"):
		_age_cutscene.start_transition(_active_prototype_index, from_age, to_age)


func _on_age_transition_finished() -> void:
	_in_age_cutscene = false
	var target_level := _pending_age_level_index
	_pending_age_level_index = -1
	var return_to_title := _age_cutscene_return_to_title
	_age_cutscene_return_to_title = false

	if return_to_title:
		_open_title_screen()
		return

	if hud != null:
		hud.visible = true
	if player != null:
		player.visible = true
		player.process_mode = Node.PROCESS_MODE_INHERIT
		var cam_rig := player.get_node_or_null("CameraRig")
		if is_instance_valid(cam_rig):
			var cam := cam_rig.find_child("Camera3D", true, false) as Camera3D
			if is_instance_valid(cam):
				cam.current = true

	if target_level >= 0:
		_on_level_selected(target_level)
	else:
		# Restoring active level after F7 preview.
		var restored_custom := false
		if _level_manager != null:
			restored_custom = bool(_level_manager.restore_active_level_after_afterlife(self))
		if not restored_custom:
			if hill != null:
				hill.visible = true
				hill.process_mode = Node.PROCESS_MODE_INHERIT
			if art_fx_root != null:
				art_fx_root.visible = true


func _on_mouse_sensitivity_changed(value: float) -> void:
	if player != null:
		var cam_rig := player.get_node_or_null("CameraRig")
		if is_instance_valid(cam_rig) and "mouse_sensitivity" in cam_rig:
			cam_rig.set("mouse_sensitivity", value * 0.004)
