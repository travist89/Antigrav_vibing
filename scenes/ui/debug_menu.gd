extends CanvasLayer

signal control_scheme_requested(index: int)
signal prototype_requested(index: int)
signal age_model_requested(age_stage: int, model_index: int)
signal art_style_requested(index: int)
signal floating_switchers_toggled(show_panels: bool)
signal level_requested(index: int)
signal milestone_warp_requested(pos: Vector3, title: String)

const WEATHER_NAMES: Array[String] = [
	"Clear",
	"Sandstorm",
	"Cursed Embers",
	"Desert Storm + Lightning",
	"Underworld Mist",
]

const CONTROL_LABELS: Array[String] = [
	"F1: Getting Over It",
	"F2: Golf It! Putt",
	"F3: QWOP (A/D)",
	"F4: Mario 64 Jump",
	"F5: Chained Reel",
	"F6: Pogostuck",
	"F7: Angry Birds",
	"F8: Spider-Man Zip",
	"F9: Fall Guys Dive",
	"F10: Diablo Click",
]

const YOUNG_MODEL_LABELS: Array[String] = [
	"0: Young Stubby",
	"1: Young Marble Greek",
	"2: Young Olympian",
	"3: Young Spartan",
	"4: Young Colossus",
	"5: Young Golden Demigod",
]

const MODEL_LABELS: Array[String] = [
	"0: Original Stubby",
	"1: Marble Greek + Pisa",
	"2: Veiny Olympian",
	"3: Spartan 300 + Pisa",
	"4: Sculpted Colossus",
	"5: Golden Demigod",
]

const OLD_MODEL_LABELS: Array[String] = [
	"0: Old Stubby (Soon)",
	"1: Old Marble Greek (Soon)",
	"2: Old Olympian (Soon)",
	"3: Old Spartan (Soon)",
	"4: Old Colossus (Soon)",
	"5: Old Golden Demigod (Soon)",
]

var _main_scene: Node3D = null
var _player: Node3D = null
var _weather_fx_root: Node3D = null
var _lightning_light: OmniLight3D = null
var _lightning_timer: float = 0.0
var _lightning_flash: float = 0.0

var _is_open: bool = false
var _fps_accum: float = 0.0
var _gravity: float = 18.0
var _time_scale: float = 1.0
var _leg_weight_mult: float = 1.0
var _day_night_enabled: bool = false
var _time_of_day: float = 17.2
var _auto_cycle: bool = false
var _cycle_speed: float = 0.6
var _weather_index: int = 0
var _active_control: int = 0
var _active_model: int = 1
var _active_age_stage: int = 1
var _active_art: int = 7
var _active_level: int = 0
var _show_floating_switchers: bool = false

var _base_thigh_mass: float = 5.0
var _base_shin_mass: float = 6.4
var _base_foot_mass: float = 4.0

var _fps_label: Label = null
var _toggle_btn: Button = null
var _drawer_panel: PanelContainer = null
var _status_label: Label = null

var _gravity_val_label: Label = null
var _gravity_slider: HSlider = null
var _timescale_val_label: Label = null
var _timescale_slider: HSlider = null
var _weight_val_label: Label = null
var _weight_slider: HSlider = null
var _vsync_check: CheckButton = null

var _tod_enable_check: CheckButton = null
var _tod_val_label: Label = null
var _tod_slider: HSlider = null
var _auto_cycle_check: CheckButton = null
var _cycle_speed_slider: HSlider = null

var _weather_buttons: Array[Button] = []
var _control_buttons: Array[Button] = []
var _young_model_buttons: Array[Button] = []
var _model_buttons: Array[Button] = []
var _art_buttons: Array[Button] = []
var _art_grid: GridContainer = null
var _level_buttons: Array[Button] = []
var _level_grid: GridContainer = null
var _milestone_hbox: HBoxContainer = null
var _milestone_hint_label: Label = null

var _floating_check: CheckButton = null
var _mute_check: CheckButton = null
var _active_style: StyleBoxFlat
var _inactive_style: StyleBoxFlat


func _ready() -> void:
	layer = 10
	_build_styles()
	_build_ui()
	_drawer_panel.visible = false


func bind_scene(main_scene: Node3D, player: Node3D, weather_root: Node3D, art_names: Array[String]) -> void:
	_main_scene = main_scene
	_player = player
	_weather_fx_root = weather_root

	if _player != null:
		var thigh: RigidBody3D = _player.get_node_or_null("GiantThigh") as RigidBody3D
		var shin: RigidBody3D = _player.get_node_or_null("BrokenShin") as RigidBody3D
		var foot: RigidBody3D = _player.get_node_or_null("GiantFoot") as RigidBody3D
		if thigh != null:
			_base_thigh_mass = thigh.mass
		if shin != null:
			_base_shin_mass = shin.mass
		if foot != null:
			_base_foot_mass = foot.mass

	_populate_art_buttons(art_names)
	_refresh_highlights()


func sync_selection(control_idx: int, model_idx: int, art_idx: int, age_stage: int = -1) -> void:
	if control_idx >= 0:
		_active_control = control_idx
	if model_idx >= 0:
		_active_model = model_idx
	if age_stage >= 0:
		_active_age_stage = age_stage
	if art_idx >= 0:
		_active_art = art_idx
	_refresh_highlights()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_QUOTELEFT or ke.keycode == KEY_F12:
				_toggle_drawer()
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	# Always measure unscaled real-time FPS cleanly even during slow-mo.
	var real_delta: float = delta / maxf(Engine.time_scale, 0.05)
	_fps_accum += real_delta
	if _fps_accum >= 0.25:
		_fps_accum = 0.0
		var fps: int = Engine.get_frames_per_second()
		var ms: float = (1000.0 / float(maxi(fps, 1)))
		if _fps_label != null:
			_fps_label.text = "FPS: %d (%.1f ms)" % [fps, ms]
			if fps >= 120:
				_fps_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.5, 1.0))
			elif fps >= 60:
				_fps_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.28, 1.0))
			else:
				_fps_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3, 1.0))

	if _day_night_enabled and _auto_cycle:
		_time_of_day = fmod(_time_of_day + real_delta * _cycle_speed, 24.0)
		if _tod_slider != null:
			_tod_slider.set_value_no_signal(_time_of_day)
		_apply_time_of_day()

	# Keep weather particle emitter following player so sandstorm/rain surrounds you all the way up!
	if _weather_fx_root != null and _player != null:
		var torso: RigidBody3D = _player.get_node_or_null("Torso") as RigidBody3D
		if torso != null:
			_weather_fx_root.global_position = torso.global_position

	# Storm lightning flash timer (Weather index 3: Desert Storm + Lightning)
	if _weather_index == 3 and _lightning_light != null and is_instance_valid(_lightning_light):
		if _lightning_flash > 0.0:
			_lightning_flash = maxf(0.0, _lightning_flash - real_delta * 4.5)
			_lightning_light.light_energy = _lightning_flash * 14.0
		else:
			_lightning_timer -= real_delta
			if _lightning_timer <= 0.0:
				_lightning_flash = 1.0
				_lightning_timer = randf_range(2.2, 5.5)


func _toggle_drawer() -> void:
	_is_open = not _is_open
	_drawer_panel.visible = _is_open
	if _is_open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_styles() -> void:
	_active_style = StyleBoxFlat.new()
	_active_style.bg_color = Color(0.14, 0.62, 0.72, 0.94)
	_active_style.border_color = Color(0.55, 0.96, 1.0, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(4)
	_active_style.content_margin_left = 8.0
	_active_style.content_margin_right = 8.0
	_active_style.content_margin_top = 4.0
	_active_style.content_margin_bottom = 4.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.13, 0.14, 0.19, 0.88)
	_inactive_style.border_color = Color(0.32, 0.34, 0.42, 0.7)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(4)
	_inactive_style.content_margin_left = 8.0
	_inactive_style.content_margin_right = 8.0
	_inactive_style.content_margin_top = 4.0
	_inactive_style.content_margin_bottom = 4.0


func _build_ui() -> void:
	# Compact top-center pill bar (always visible, zero clutter!)
	var top_bar := PanelContainer.new()
	top_bar.anchors_preset = Control.PRESET_TOP_WIDE
	top_bar.anchor_left = 0.5
	top_bar.anchor_right = 0.5
	top_bar.offset_left = -225.0
	top_bar.offset_top = 10.0
	top_bar.offset_right = 225.0
	top_bar.offset_bottom = 46.0
	add_child(top_bar)

	var pill_hbox := HBoxContainer.new()
	pill_hbox.add_theme_constant_override("separation", 12)
	pill_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(pill_hbox)

	_fps_label = Label.new()
	_fps_label.text = "FPS: ---"
	_fps_label.add_theme_font_size_override("font_size", 14)
	pill_hbox.add_child(_fps_label)

	_toggle_btn = Button.new()
	_toggle_btn.text = "Levels & Debug Console [~ / F12]"
	_toggle_btn.focus_mode = Control.FOCUS_NONE
	_toggle_btn.pressed.connect(_toggle_drawer)
	pill_hbox.add_child(_toggle_btn)

	# Main Collapsible Tabbed Debug Console
	_drawer_panel = PanelContainer.new()
	_drawer_panel.anchor_left = 0.5
	_drawer_panel.anchor_right = 0.5
	_drawer_panel.offset_left = -340.0
	_drawer_panel.offset_top = 54.0
	_drawer_panel.offset_right = 340.0
	_drawer_panel.offset_bottom = 490.0
	var panel_bg := StyleBoxFlat.new()
	panel_bg.bg_color = Color(0.08, 0.09, 0.12, 0.93)
	panel_bg.border_color = Color(0.32, 0.78, 0.88, 0.85)
	panel_bg.set_border_width_all(2)
	panel_bg.set_corner_radius_all(8)
	panel_bg.set_content_margin_all(10)
	_drawer_panel.add_theme_stylebox_override("panel", panel_bg)
	add_child(_drawer_panel)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	_drawer_panel.add_child(main_vbox)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(tabs)

	tabs.add_child(_build_levels_tab())
	tabs.add_child(_build_physics_tab())
	tabs.add_child(_build_world_tab())
	tabs.add_child(_build_controls_tab())
	tabs.add_child(_build_models_art_tab())
	tabs.add_child(_build_audio_hud_tab())

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	main_vbox.add_child(footer)

	_status_label = Label.new()
	_status_label.text = "Tune any knob live! Press [~] or [F12] to hide."
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.add_theme_font_size_override("font_size", 12)
	footer.add_child(_status_label)

	var copy_btn := Button.new()
	copy_btn.text = "Copy Config JSON"
	copy_btn.focus_mode = Control.FOCUS_NONE
	copy_btn.pressed.connect(_on_copy_config)
	footer.add_child(copy_btn)

	var close_btn := Button.new()
	close_btn.text = "Close [~]"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(_toggle_drawer)
	footer.add_child(close_btn)


func _build_levels_tab() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "Levels (0-10)"

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)

	var hdr := Label.new()
	hdr.text = "11 Sisyphus Hills [PgUp / PgDn to cycle live] — Pick any climb:"
	hdr.add_theme_font_size_override("font_size", 12)
	box.add_child(hdr)

	_level_grid = GridContainer.new()
	_level_grid.columns = 2
	_level_grid.add_theme_constant_override("h_separation", 6)
	_level_grid.add_theme_constant_override("v_separation", 5)
	box.add_child(_level_grid)

	var sep := HSeparator.new()
	box.add_child(sep)

	_milestone_hint_label = Label.new()
	_milestone_hint_label.text = "Quick Milestone Sightseeing Warp (select Levels 1-10 to jump to any Mascot):"
	_milestone_hint_label.add_theme_font_size_override("font_size", 12)
	box.add_child(_milestone_hint_label)

	_milestone_hbox = HBoxContainer.new()
	_milestone_hbox.add_theme_constant_override("separation", 6)
	box.add_child(_milestone_hbox)

	return scroll


func set_level_catalog(level_labels: Array[String]) -> void:
	if _level_grid == null:
		return
	for child: Node in _level_grid.get_children():
		child.queue_free()
	_level_buttons.clear()

	for i: int in range(level_labels.size()):
		var btn := Button.new()
		btn.text = level_labels[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_active_level = idx
			level_requested.emit(idx)
			_refresh_highlights()
		)
		_level_grid.add_child(btn)
		_level_buttons.append(btn)
	_refresh_highlights()


func sync_level_selection(level_idx: int, milestones: Array[Dictionary]) -> void:
	_active_level = level_idx
	_refresh_highlights()
	if _milestone_hbox == null:
		return
	for child: Node in _milestone_hbox.get_children():
		child.queue_free()

	if milestones.is_empty():
		if _milestone_hint_label != null:
			_milestone_hint_label.text = "Egypt Pyramid active — select Levels 1-10 above for Milestone Mascot warps!"
		return

	if _milestone_hint_label != null:
		_milestone_hint_label.text = "Jump straight to any Milestone Landmark & Mascot:"

	for m: Dictionary in milestones:
		var m_idx: int = int(m.get("index", 1))
		var m_title: String = str(m.get("title", "M%d" % m_idx))
		var m_pos: Vector3 = m.get("pos", Vector3.ZERO)
		var is_summit: bool = float(m.get("progress", 0.0)) >= 0.99
		var btn := Button.new()
		btn.text = "SUMMIT" if is_summit else "M%d" % m_idx
		btn.tooltip_text = m_title
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void:
			milestone_warp_requested.emit(m_pos, m_title)
			_set_status("Warped to %s!" % m_title)
		)
		_milestone_hbox.add_child(btn)


func _build_physics_tab() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Physics & Knobs"
	box.add_theme_constant_override("separation", 10)

	# Gravity
	_gravity_val_label = Label.new()
	_gravity_val_label.text = "Gravity: 18.0 m/s² (Default)"
	box.add_child(_gravity_val_label)
	_gravity_slider = HSlider.new()
	_gravity_slider.min_value = 4.0
	_gravity_slider.max_value = 36.0
	_gravity_slider.step = 0.5
	_gravity_slider.value = _gravity
	_gravity_slider.focus_mode = Control.FOCUS_NONE
	_gravity_slider.value_changed.connect(_on_gravity_changed)
	box.add_child(_gravity_slider)

	# Time Scale
	_timescale_val_label = Label.new()
	_timescale_val_label.text = "Time Scale: 1.00x (Normal)"
	box.add_child(_timescale_val_label)
	_timescale_slider = HSlider.new()
	_timescale_slider.min_value = 0.25
	_timescale_slider.max_value = 1.75
	_timescale_slider.step = 0.05
	_timescale_slider.value = _time_scale
	_timescale_slider.focus_mode = Control.FOCUS_NONE
	_timescale_slider.value_changed.connect(_on_timescale_changed)
	box.add_child(_timescale_slider)

	# Third Leg Weight Multiplier
	_weight_val_label = Label.new()
	_weight_val_label.text = "Third Leg Weight: 1.00x"
	box.add_child(_weight_val_label)
	_weight_slider = HSlider.new()
	_weight_slider.min_value = 0.25
	_weight_slider.max_value = 2.5
	_weight_slider.step = 0.05
	_weight_slider.value = _leg_weight_mult
	_weight_slider.focus_mode = Control.FOCUS_NONE
	_weight_slider.value_changed.connect(_on_weight_changed)
	box.add_child(_weight_slider)

	_vsync_check = CheckButton.new()
	_vsync_check.text = "V-Sync Enabled (OFF = Uncapped 240+ FPS)"
	_vsync_check.button_pressed = false
	_vsync_check.focus_mode = Control.FOCUS_NONE
	_vsync_check.toggled.connect(_on_vsync_toggled)
	box.add_child(_vsync_check)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	box.add_child(actions)

	var respawn_btn := Button.new()
	respawn_btn.text = "Respawn [R]"
	respawn_btn.focus_mode = Control.FOCUS_NONE
	respawn_btn.pressed.connect(_on_respawn_pressed)
	actions.add_child(respawn_btn)

	var warp_btn := Button.new()
	warp_btn.text = "Warp +15m Uphill"
	warp_btn.focus_mode = Control.FOCUS_NONE
	warp_btn.pressed.connect(_on_warp_up_pressed)
	actions.add_child(warp_btn)

	var reset_knobs_btn := Button.new()
	reset_knobs_btn.text = "Reset Knobs"
	reset_knobs_btn.focus_mode = Control.FOCUS_NONE
	reset_knobs_btn.pressed.connect(_reset_knobs)
	actions.add_child(reset_knobs_btn)

	return box


func _build_world_tab() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Day/Night & Weather"
	box.add_theme_constant_override("separation", 8)

	_tod_enable_check = CheckButton.new()
	_tod_enable_check.text = "Override Sun with Day/Night Cycle"
	_tod_enable_check.button_pressed = false
	_tod_enable_check.focus_mode = Control.FOCUS_NONE
	_tod_enable_check.toggled.connect(func(on: bool) -> void:
		_day_night_enabled = on
		if on:
			_apply_time_of_day()
		_set_status("Day/Night Override: %s" % ("ON" if on else "OFF"))
	)
	box.add_child(_tod_enable_check)

	_tod_val_label = Label.new()
	_tod_val_label.text = "Time of Day: 17:12 (Golden Hour)"
	box.add_child(_tod_val_label)

	_tod_slider = HSlider.new()
	_tod_slider.min_value = 0.0
	_tod_slider.max_value = 23.95
	_tod_slider.step = 0.05
	_tod_slider.value = _time_of_day
	_tod_slider.focus_mode = Control.FOCUS_NONE
	_tod_slider.value_changed.connect(func(val: float) -> void:
		_time_of_day = val
		_day_night_enabled = true
		_tod_enable_check.set_pressed_no_signal(true)
		_apply_time_of_day()
	)
	box.add_child(_tod_slider)

	var cycle_row := HBoxContainer.new()
	cycle_row.add_theme_constant_override("separation", 10)
	box.add_child(cycle_row)

	_auto_cycle_check = CheckButton.new()
	_auto_cycle_check.text = "Auto Cycle"
	_auto_cycle_check.focus_mode = Control.FOCUS_NONE
	_auto_cycle_check.toggled.connect(func(on: bool) -> void:
		_auto_cycle = on
		if on:
			_day_night_enabled = true
			_tod_enable_check.set_pressed_no_signal(true)
	)
	cycle_row.add_child(_auto_cycle_check)

	var spd_lbl := Label.new()
	spd_lbl.text = "Speed:"
	cycle_row.add_child(spd_lbl)

	_cycle_speed_slider = HSlider.new()
	_cycle_speed_slider.min_value = 0.1
	_cycle_speed_slider.max_value = 4.0
	_cycle_speed_slider.step = 0.1
	_cycle_speed_slider.value = _cycle_speed
	_cycle_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cycle_speed_slider.focus_mode = Control.FOCUS_NONE
	_cycle_speed_slider.value_changed.connect(func(v: float) -> void: _cycle_speed = v)
	cycle_row.add_child(_cycle_speed_slider)

	var w_header := Label.new()
	w_header.text = "Live Weather VFX Overlay:"
	box.add_child(w_header)

	var w_grid := GridContainer.new()
	w_grid.columns = 2
	w_grid.add_theme_constant_override("h_separation", 6)
	w_grid.add_theme_constant_override("v_separation", 6)
	box.add_child(w_grid)

	_weather_buttons.clear()
	for i: int in range(WEATHER_NAMES.size()):
		var btn := Button.new()
		btn.text = WEATHER_NAMES[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void: _set_weather(idx))
		w_grid.add_child(btn)
		_weather_buttons.append(btn)

	return box


func _build_controls_tab() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Controls (F1-F10)"
	box.add_theme_constant_override("separation", 6)

	var hint := Label.new()
	hint.text = "All 10 simplified schemes share Global WoW Right-Click Drag = Camera:"
	hint.add_theme_font_size_override("font_size", 12)
	box.add_child(hint)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)

	_control_buttons.clear()
	for i: int in range(CONTROL_LABELS.size()):
		var btn := Button.new()
		btn.text = CONTROL_LABELS[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_active_control = idx
			control_scheme_requested.emit(idx)
			_refresh_highlights()
		)
		grid.add_child(btn)
		_control_buttons.append(btn)

	return box


func _build_models_art_tab() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "Models & Art"

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)

	var y_lbl := Label.new()
	y_lbl.text = "Young (Starter — No 3rd Leg, Walk & Crawl):"
	box.add_child(y_lbl)

	var y_grid := GridContainer.new()
	y_grid.columns = 2
	y_grid.add_theme_constant_override("h_separation", 6)
	y_grid.add_theme_constant_override("v_separation", 4)
	box.add_child(y_grid)

	_young_model_buttons.clear()
	for i: int in range(YOUNG_MODEL_LABELS.size()):
		var ybtn := Button.new()
		ybtn.text = YOUNG_MODEL_LABELS[i]
		ybtn.focus_mode = Control.FOCUS_NONE
		ybtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var yidx: int = i
		ybtn.pressed.connect(func() -> void:
			_active_age_stage = 0
			_active_model = yidx
			age_model_requested.emit(0, yidx)
			_refresh_highlights()
		)
		y_grid.add_child(ybtn)
		_young_model_buttons.append(ybtn)

	var m_lbl := Label.new()
	m_lbl.text = "Middle Age (Giant 3rd Leg) [Keys 0-5 / Tab]:"
	box.add_child(m_lbl)

	var m_grid := GridContainer.new()
	m_grid.columns = 2
	m_grid.add_theme_constant_override("h_separation", 6)
	m_grid.add_theme_constant_override("v_separation", 4)
	box.add_child(m_grid)

	_model_buttons.clear()
	for i: int in range(MODEL_LABELS.size()):
		var btn := Button.new()
		btn.text = MODEL_LABELS[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_active_age_stage = 1
			_active_model = idx
			age_model_requested.emit(1, idx)
			_refresh_highlights()
		)
		m_grid.add_child(btn)
		_model_buttons.append(btn)

	var o_lbl := Label.new()
	o_lbl.text = "Old (Coming Soon):"
	box.add_child(o_lbl)

	var o_grid := GridContainer.new()
	o_grid.columns = 2
	o_grid.add_theme_constant_override("h_separation", 6)
	o_grid.add_theme_constant_override("v_separation", 4)
	box.add_child(o_grid)

	for i: int in range(OLD_MODEL_LABELS.size()):
		var obtn := Button.new()
		obtn.text = OLD_MODEL_LABELS[i]
		obtn.focus_mode = Control.FOCUS_NONE
		obtn.disabled = true
		obtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o_grid.add_child(obtn)

	var sep := HSeparator.new()
	box.add_child(sep)

	var a_lbl := Label.new()
	a_lbl.text = "Mummy-2 / Egypt Art Directions [Keys [ / ]]:"
	box.add_child(a_lbl)

	_art_grid = GridContainer.new()
	_art_grid.columns = 2
	_art_grid.add_theme_constant_override("h_separation", 6)
	_art_grid.add_theme_constant_override("v_separation", 4)
	box.add_child(_art_grid)

	return scroll


func _populate_art_buttons(art_names: Array[String]) -> void:
	if _art_grid == null:
		return
	for child: Node in _art_grid.get_children():
		child.queue_free()
	_art_buttons.clear()

	for i: int in range(art_names.size()):
		var btn := Button.new()
		btn.text = art_names[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_active_art = idx
			art_style_requested.emit(idx)
			_refresh_highlights()
		)
		_art_grid.add_child(btn)
		_art_buttons.append(btn)


func _build_audio_hud_tab() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Audio & HUD"
	box.add_theme_constant_override("separation", 10)

	var vol_lbl := Label.new()
	vol_lbl.text = "Master Volume (dB):"
	box.add_child(vol_lbl)

	var master_slider := HSlider.new()
	master_slider.min_value = -30.0
	master_slider.max_value = 6.0
	master_slider.step = 1.0
	master_slider.value = 0.0
	master_slider.focus_mode = Control.FOCUS_NONE
	master_slider.value_changed.connect(func(db: float) -> void:
		var bus_idx := AudioServer.get_bus_index("Master")
		if bus_idx >= 0:
			AudioServer.set_bus_volume_db(bus_idx, db)
	)
	box.add_child(master_slider)

	_mute_check = CheckButton.new()
	_mute_check.text = "Mute All Audio [V]"
	_mute_check.focus_mode = Control.FOCUS_NONE
	_mute_check.toggled.connect(func(_on: bool) -> void:
		var sfx := get_node_or_null("/root/SfxManager")
		if sfx != null and sfx.has_method("toggle_mute"):
			sfx.toggle_mute()
	)
	box.add_child(_mute_check)

	var test_voice_btn := Button.new()
	test_voice_btn.text = "Reload & Test Squad Oof Voice Line [Shift+V]"
	test_voice_btn.focus_mode = Control.FOCUS_NONE
	test_voice_btn.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/SfxManager")
		if sfx != null:
			if sfx.has_method("reload_voice_packs"):
				var cnt: int = int(sfx.reload_voice_packs())
				_set_status("Loaded %d custom voice clips!" % cnt)
			if sfx.has_method("play_voice"):
				sfx.play_voice("grunts", 1.0)
	)
	box.add_child(test_voice_btn)

	_floating_check = CheckButton.new()
	_floating_check.text = "Show Legacy Floating Side Switchers (OFF = Clean Screen)"
	_floating_check.button_pressed = _show_floating_switchers
	_floating_check.focus_mode = Control.FOCUS_NONE
	_floating_check.toggled.connect(func(show_panels: bool) -> void:
		_show_floating_switchers = show_panels
		floating_switchers_toggled.emit(show_panels)
	)
	box.add_child(_floating_check)

	return box


# --- Live Physics & Environment Appliers ---

func _on_gravity_changed(val: float) -> void:
	_gravity = val
	var tag := "Moon" if val < 10.0 else ("Default" if absf(val - 18.0) < 0.6 else ("Heavy" if val > 24.0 else "Custom"))
	_gravity_val_label.text = "Gravity: %.1f m/s² (%s)" % [val, tag]
	var vp := get_viewport()
	if vp != null and vp.find_world_3d() != null:
		PhysicsServer3D.area_set_param(vp.find_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, val)


func _on_timescale_changed(val: float) -> void:
	_time_scale = val
	_timescale_val_label.text = "Time Scale: %.2fx" % val
	Engine.time_scale = val


func _on_weight_changed(val: float) -> void:
	_leg_weight_mult = val
	_weight_val_label.text = "Third Leg Weight: %.2fx" % val
	if _player == null:
		return
	var thigh: RigidBody3D = _player.get_node_or_null("GiantThigh") as RigidBody3D
	var shin: RigidBody3D = _player.get_node_or_null("BrokenShin") as RigidBody3D
	var foot: RigidBody3D = _player.get_node_or_null("GiantFoot") as RigidBody3D
	if thigh != null:
		thigh.mass = _base_thigh_mass * val
	if shin != null:
		shin.mass = _base_shin_mass * val
	if foot != null:
		foot.mass = _base_foot_mass * val


func _on_vsync_toggled(enabled: bool) -> void:
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	)


func _on_respawn_pressed() -> void:
	if _player != null and _player.has_method("respawn"):
		_player.respawn()


func _on_warp_up_pressed() -> void:
	if _player == null:
		return
	var shift := Vector3(0.0, 15.0, -32.0)
	for part_name: String in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
		var body: RigidBody3D = _player.get_node_or_null(part_name) as RigidBody3D
		if body != null:
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			body.global_position += shift
	_set_status("Warped +15m uphill for quick testing!")


func _reset_knobs() -> void:
	_gravity_slider.value = 18.0
	_timescale_slider.value = 1.0
	_weight_slider.value = 1.0
	_day_night_enabled = false
	_auto_cycle = false
	_tod_enable_check.set_pressed_no_signal(false)
	_auto_cycle_check.set_pressed_no_signal(false)
	_set_weather(0)
	art_style_requested.emit(_active_art)
	_set_status("All knobs reset to defaults!")


func _apply_time_of_day() -> void:
	var hrs: int = int(_time_of_day) % 24
	var mins: int = int((_time_of_day - floor(_time_of_day)) * 60.0)
	var period := "Night"
	if _time_of_day >= 5.5 and _time_of_day < 8.5:
		period = "Dawn"
	elif _time_of_day >= 8.5 and _time_of_day < 16.0:
		period = "Day"
	elif _time_of_day >= 16.0 and _time_of_day < 19.5:
		period = "Golden Hour"
	elif _time_of_day >= 19.5 and _time_of_day < 21.5:
		period = "Dusk"
	if _tod_val_label != null:
		_tod_val_label.text = "Time of Day: %02d:%02d (%s)" % [hrs, mins, period]

	if _main_scene == null:
		return

	# Sun angle: 6:00 = horizon rise, 12:00 = zenith, 18:00 = horizon set, 0:00 = nadir
	var sun_angle_deg: float = ((_time_of_day - 6.0) / 24.0) * 360.0
	var sun_height: float = sin(deg_to_rad(sun_angle_deg)) # -1..+1
	var day_factor: float = clampf((sun_height + 0.15) / 0.85, 0.0, 1.0)
	var sunset_band: float = clampf(1.0 - absf(sun_height) * 3.2, 0.0, 1.0)

	var sun: DirectionalLight3D = _main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		var pitch_deg: float = -clampf(sun_height * 75.0, -75.0, 75.0)
		if sun_height < 0.0:
			# Moonlight angle at night
			pitch_deg = -clampf(absf(sun_height) * 55.0 + 15.0, 15.0, 70.0)
		sun.rotation_degrees = Vector3(pitch_deg, sun_angle_deg * 0.45 - 35.0, 0.0)
		var noon_col := Color(1.0, 0.96, 0.88)
		var gold_col := Color(1.0, 0.56, 0.24)
		var moon_col := Color(0.38, 0.54, 0.88)
		var day_col := noon_col.lerp(gold_col, sunset_band)
		sun.light_color = moon_col.lerp(day_col, day_factor)
		sun.light_energy = lerpf(0.45, 2.2, day_factor)

	var world_env: WorldEnvironment = _main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		var env: Environment = world_env.environment
		env.ambient_light_energy = lerpf(0.28, 1.0, day_factor)
		if env.sky != null and env.sky.sky_material is ShaderMaterial:
			var sm := env.sky.sky_material as ShaderMaterial
			sm.set_shader_parameter("sky_energy", lerpf(0.18, 1.15, day_factor))


func _set_weather(index: int) -> void:
	_weather_index = clampi(index, 0, WEATHER_NAMES.size() - 1)
	_lightning_light = null
	if _weather_fx_root != null:
		for child: Node in _weather_fx_root.get_children():
			_weather_fx_root.remove_child(child)
			child.queue_free()

	if _weather_fx_root != null and _weather_index > 0:
		match _weather_index:
			1:
				_spawn_weather_particles(Color(0.88, 0.62, 0.34, 0.65), Vector3(14.0, -1.5, 4.0), Vector3(0.35, 0.08, 0.08), 220, 1.6)
			2:
				_spawn_weather_particles(Color(1.0, 0.38, 0.1, 0.95), Vector3(1.5, 4.2, -1.0), Vector3(0.14, 0.14, 0.14), 190, 2.2)
			3:
				_spawn_weather_particles(Color(0.68, 0.82, 1.0, 0.72), Vector3(-2.0, -24.0, 1.5), Vector3(0.05, 1.1, 0.05), 240, 1.0)
				_lightning_light = OmniLight3D.new()
				_lightning_light.position = Vector3(0.0, 14.0, -8.0)
				_lightning_light.light_color = Color(0.75, 0.86, 1.0)
				_lightning_light.omni_range = 65.0
				_lightning_light.light_energy = 0.0
				_weather_fx_root.add_child(_lightning_light)
				_lightning_timer = 1.2
			4:
				_spawn_weather_particles(Color(0.32, 0.92, 0.68, 0.45), Vector3(0.8, 1.2, 0.6), Vector3(0.45, 0.25, 0.45), 160, 3.0)

	_refresh_highlights()
	_set_status("Weather set to: %s" % WEATHER_NAMES[_weather_index])


func _spawn_weather_particles(color: Color, vel: Vector3, box_size: Vector3, amount: int, lifetime: float) -> void:
	var particles := GPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime * 0.5
	particles.local_coords = false

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(16.0, 10.0, 16.0)
	pmat.direction = vel.normalized()
	pmat.spread = 14.0
	pmat.initial_velocity_min = vel.length() * 0.8
	pmat.initial_velocity_max = vel.length() * 1.25
	pmat.gravity = Vector3.ZERO
	particles.process_material = pmat

	var mesh := BoxMesh.new()
	mesh.size = box_size
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mesh.material = mat
	particles.draw_pass_1 = mesh

	_weather_fx_root.add_child(particles)


func _on_copy_config() -> void:
	var cfg := {
		"gravity": snappedf(_gravity, 0.1),
		"time_scale": snappedf(_time_scale, 0.05),
		"leg_weight_mult": snappedf(_leg_weight_mult, 0.05),
		"day_night_override": _day_night_enabled,
		"time_of_day": snappedf(_time_of_day, 0.05),
		"weather": WEATHER_NAMES[_weather_index],
		"control_scheme": CONTROL_LABELS[clampi(_active_control, 0, CONTROL_LABELS.size() - 1)],
		"greek_model": MODEL_LABELS[clampi(_active_model, 0, MODEL_LABELS.size() - 1)],
		"art_style_index": _active_art,
	}
	DisplayServer.clipboard_set(JSON.stringify(cfg, "  "))
	_set_status("Copied tuning config JSON to clipboard — paste in Discord!")


func _refresh_highlights() -> void:
	_apply_btn_list_highlight(_level_buttons, _active_level)
	_apply_btn_list_highlight(_weather_buttons, _weather_index)
	_apply_btn_list_highlight(_control_buttons, _active_control)
	_apply_btn_list_highlight(_young_model_buttons, _active_model if _active_age_stage == 0 else -1)
	_apply_btn_list_highlight(_model_buttons, _active_model if _active_age_stage == 1 else -1)
	_apply_btn_list_highlight(_art_buttons, _active_art)


func _apply_btn_list_highlight(btns: Array[Button], active_idx: int) -> void:
	for i: int in range(btns.size()):
		var b: Button = btns[i]
		var st: StyleBoxFlat = _active_style if i == active_idx else _inactive_style
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)


func _set_status(msg: String) -> void:
	if _status_label != null:
		_status_label.text = msg
