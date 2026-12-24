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
	"F4: Mario 64 Arcade ★ Default",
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

const STAGE_NAMES: Array[String] = [
	"Young (No 3rd Leg)",
	"Middle Age (Giant 3rd Leg)",
	"Old (Coming Soon)",
]

const COL_ACCENT: Color = Color(0.56, 0.94, 1.0, 1.0)
const COL_TEXT_BRIGHT: Color = Color(0.95, 0.97, 1.0, 1.0)
const COL_TEXT_NORMAL: Color = Color(0.86, 0.90, 0.95, 1.0)
const COL_TEXT_MUTED: Color = Color(0.62, 0.69, 0.78, 1.0)
const COL_TEXT_ACTIVE: Color = Color(0.04, 0.08, 0.11, 1.0)
const COL_TEXT_DISABLED: Color = Color(0.46, 0.50, 0.57, 0.85)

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
var _active_control: int = 3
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
var _cycle_speed_val_label: Label = null

var _floating_check: CheckButton = null

var _weather_buttons: Array[Button] = []
var _control_buttons: Array[Button] = []
var _stage_buttons: Array[Button] = []
var _model_buttons: Array[Button] = []
var _character_summary_label: Label = null
var _art_buttons: Array[Button] = []
var _art_grid: GridContainer = null
var _art_hint_label: Label = null
var _level_buttons: Array[Button] = []
var _level_grid: GridContainer = null
var _milestone_hbox: HBoxContainer = null
var _milestone_hint_label: Label = null

var _pill_bar_style: StyleBoxFlat
var _drawer_style: StyleBoxFlat
var _card_style: StyleBoxFlat
var _tab_panel_style: StyleBoxFlat
var _tab_selected_style: StyleBoxFlat
var _tab_unselected_style: StyleBoxFlat
var _tab_hover_style: StyleBoxFlat
var _active_style: StyleBoxFlat
var _inactive_style: StyleBoxFlat
var _hover_style: StyleBoxFlat
var _disabled_style: StyleBoxFlat
var _action_style: StyleBoxFlat
var _action_hover_style: StyleBoxFlat


func _ready() -> void:
	layer = 10
	_build_styles()
	_build_ui()
	_drawer_panel.visible = false
	_refresh_highlights()
	_refresh_toggle_btn()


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
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and not ke.ctrl_pressed and not ke.alt_pressed:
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
		var ms: float = 1000.0 / float(maxi(fps, 1))
		if _fps_label != null:
			_fps_label.text = "%d FPS (%.1f ms)" % [fps, ms]
			if fps >= 120:
				_fps_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55, 1.0))
			elif fps >= 60:
				_fps_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.32, 1.0))
			else:
				_fps_label.add_theme_color_override("font_color", Color(1.0, 0.38, 0.34, 1.0))

	if _day_night_enabled and _auto_cycle:
		_time_of_day = fmod(_time_of_day + real_delta * _cycle_speed, 24.0)
		if _tod_slider != null:
			_tod_slider.set_value_no_signal(_time_of_day)
		_apply_time_of_day()

	# Keep weather particle emitter following player so sandstorm/rain surrounds you all the way up.
	if _weather_fx_root != null and _player != null:
		var torso: RigidBody3D = _player.get_node_or_null("Torso") as RigidBody3D
		if torso != null:
			_weather_fx_root.global_position = torso.global_position

	# Storm lightning flash timer (Weather index 3: Desert Storm + Lightning).
	if _weather_index == 3 and _lightning_light != null and is_instance_valid(_lightning_light):
		if _lightning_flash > 0.0:
			_lightning_flash = maxf(0.0, _lightning_flash - real_delta * 4.5)
			_lightning_light.light_energy = _lightning_flash * 14.0
		else:
			_lightning_timer -= real_delta
			if _lightning_timer <= 0.0:
				_lightning_flash = 1.0
				_lightning_timer = randf_range(2.2, 5.5)


func open_drawer() -> void:
	if _is_open:
		return
	_is_open = true
	if _drawer_panel != null:
		_drawer_panel.visible = true
	_refresh_toggle_btn()
	_play_ui("open")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_drawer() -> void:
	if not _is_open:
		return
	_is_open = false
	if _drawer_panel != null:
		_drawer_panel.visible = false
	_refresh_toggle_btn()
	_play_ui("close")


func is_drawer_open() -> bool:
	return _is_open


func _toggle_drawer() -> void:
	if _is_open:
		close_drawer()
	else:
		open_drawer()


func _build_styles() -> void:
	_pill_bar_style = StyleBoxFlat.new()
	_pill_bar_style.bg_color = Color(0.06, 0.08, 0.11, 0.88)
	_pill_bar_style.border_color = Color(0.28, 0.72, 0.84, 0.65)
	_pill_bar_style.set_border_width_all(1)
	_pill_bar_style.set_corner_radius_all(16)
	_pill_bar_style.content_margin_left = 14.0
	_pill_bar_style.content_margin_right = 10.0
	_pill_bar_style.content_margin_top = 4.0
	_pill_bar_style.content_margin_bottom = 4.0

	_drawer_style = StyleBoxFlat.new()
	_drawer_style.bg_color = Color(0.06, 0.07, 0.10, 0.94)
	_drawer_style.border_color = Color(0.28, 0.76, 0.88, 0.82)
	_drawer_style.set_border_width_all(2)
	_drawer_style.set_corner_radius_all(10)
	_drawer_style.content_margin_left = 14.0
	_drawer_style.content_margin_right = 14.0
	_drawer_style.content_margin_top = 12.0
	_drawer_style.content_margin_bottom = 12.0

	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color(0.10, 0.12, 0.17, 0.88)
	_card_style.border_color = Color(0.24, 0.30, 0.40, 0.62)
	_card_style.set_border_width_all(1)
	_card_style.set_corner_radius_all(8)
	_card_style.content_margin_left = 12.0
	_card_style.content_margin_right = 12.0
	_card_style.content_margin_top = 10.0
	_card_style.content_margin_bottom = 10.0

	_tab_panel_style = StyleBoxFlat.new()
	_tab_panel_style.bg_color = Color(0.07, 0.09, 0.13, 0.78)
	_tab_panel_style.border_color = Color(0.22, 0.30, 0.40, 0.58)
	_tab_panel_style.set_border_width_all(1)
	_tab_panel_style.set_corner_radius_all(8)
	_tab_panel_style.content_margin_left = 4.0
	_tab_panel_style.content_margin_right = 4.0
	_tab_panel_style.content_margin_top = 4.0
	_tab_panel_style.content_margin_bottom = 4.0

	_tab_selected_style = StyleBoxFlat.new()
	_tab_selected_style.bg_color = Color(0.14, 0.56, 0.68, 0.96)
	_tab_selected_style.border_color = Color(0.56, 0.95, 1.0, 0.95)
	_tab_selected_style.border_width_left = 1
	_tab_selected_style.border_width_top = 2
	_tab_selected_style.border_width_right = 1
	_tab_selected_style.border_width_bottom = 0
	_tab_selected_style.corner_radius_top_left = 6
	_tab_selected_style.corner_radius_top_right = 6
	_tab_selected_style.content_margin_left = 14.0
	_tab_selected_style.content_margin_right = 14.0
	_tab_selected_style.content_margin_top = 6.0
	_tab_selected_style.content_margin_bottom = 6.0

	_tab_unselected_style = StyleBoxFlat.new()
	_tab_unselected_style.bg_color = Color(0.10, 0.12, 0.17, 0.85)
	_tab_unselected_style.border_color = Color(0.22, 0.26, 0.34, 0.65)
	_tab_unselected_style.border_width_left = 1
	_tab_unselected_style.border_width_top = 1
	_tab_unselected_style.border_width_right = 1
	_tab_unselected_style.border_width_bottom = 0
	_tab_unselected_style.corner_radius_top_left = 6
	_tab_unselected_style.corner_radius_top_right = 6
	_tab_unselected_style.content_margin_left = 14.0
	_tab_unselected_style.content_margin_right = 14.0
	_tab_unselected_style.content_margin_top = 6.0
	_tab_unselected_style.content_margin_bottom = 6.0

	_tab_hover_style = StyleBoxFlat.new()
	_tab_hover_style.bg_color = Color(0.16, 0.22, 0.30, 0.92)
	_tab_hover_style.border_color = Color(0.42, 0.82, 0.92, 0.80)
	_tab_hover_style.border_width_left = 1
	_tab_hover_style.border_width_top = 1
	_tab_hover_style.border_width_right = 1
	_tab_hover_style.border_width_bottom = 0
	_tab_hover_style.corner_radius_top_left = 6
	_tab_hover_style.corner_radius_top_right = 6
	_tab_hover_style.content_margin_left = 14.0
	_tab_hover_style.content_margin_right = 14.0
	_tab_hover_style.content_margin_top = 6.0
	_tab_hover_style.content_margin_bottom = 6.0

	_active_style = StyleBoxFlat.new()
	_active_style.bg_color = Color(0.22, 0.78, 0.88, 0.96)
	_active_style.border_color = Color(0.68, 0.98, 1.0, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(6)
	_active_style.content_margin_left = 10.0
	_active_style.content_margin_right = 10.0
	_active_style.content_margin_top = 6.0
	_active_style.content_margin_bottom = 6.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.13, 0.15, 0.21, 0.90)
	_inactive_style.border_color = Color(0.28, 0.33, 0.42, 0.72)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(6)
	_inactive_style.content_margin_left = 10.0
	_inactive_style.content_margin_right = 10.0
	_inactive_style.content_margin_top = 6.0
	_inactive_style.content_margin_bottom = 6.0

	_hover_style = StyleBoxFlat.new()
	_hover_style.bg_color = Color(0.18, 0.25, 0.34, 0.95)
	_hover_style.border_color = Color(0.46, 0.86, 0.96, 0.88)
	_hover_style.set_border_width_all(1)
	_hover_style.set_corner_radius_all(6)
	_hover_style.content_margin_left = 10.0
	_hover_style.content_margin_right = 10.0
	_hover_style.content_margin_top = 6.0
	_hover_style.content_margin_bottom = 6.0

	_disabled_style = StyleBoxFlat.new()
	_disabled_style.bg_color = Color(0.10, 0.11, 0.15, 0.65)
	_disabled_style.border_color = Color(0.22, 0.24, 0.30, 0.45)
	_disabled_style.set_border_width_all(1)
	_disabled_style.set_corner_radius_all(6)
	_disabled_style.content_margin_left = 10.0
	_disabled_style.content_margin_right = 10.0
	_disabled_style.content_margin_top = 6.0
	_disabled_style.content_margin_bottom = 6.0

	_action_style = StyleBoxFlat.new()
	_action_style.bg_color = Color(0.16, 0.21, 0.30, 0.94)
	_action_style.border_color = Color(0.36, 0.64, 0.80, 0.78)
	_action_style.set_border_width_all(1)
	_action_style.set_corner_radius_all(6)
	_action_style.content_margin_left = 12.0
	_action_style.content_margin_right = 12.0
	_action_style.content_margin_top = 6.0
	_action_style.content_margin_bottom = 6.0

	_action_hover_style = StyleBoxFlat.new()
	_action_hover_style.bg_color = Color(0.22, 0.32, 0.44, 0.98)
	_action_hover_style.border_color = Color(0.58, 0.92, 1.0, 0.95)
	_action_hover_style.set_border_width_all(1)
	_action_hover_style.set_corner_radius_all(6)
	_action_hover_style.content_margin_left = 12.0
	_action_hover_style.content_margin_right = 12.0
	_action_hover_style.content_margin_top = 6.0
	_action_hover_style.content_margin_bottom = 6.0


func _build_ui() -> void:
	# Compact, sleek top-center pill bar
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.5
	top_bar.anchor_right = 0.5
	top_bar.offset_left = -160.0
	top_bar.offset_top = 10.0
	top_bar.offset_right = 160.0
	top_bar.offset_bottom = 44.0
	top_bar.add_theme_stylebox_override("panel", _pill_bar_style)
	add_child(top_bar)

	var pill_hbox := HBoxContainer.new()
	pill_hbox.add_theme_constant_override("separation", 10)
	pill_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(pill_hbox)

	_fps_label = Label.new()
	_fps_label.text = "--- FPS"
	_fps_label.add_theme_font_size_override("font_size", 13)
	_fps_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	pill_hbox.add_child(_fps_label)

	var pill_sep := VSeparator.new()
	pill_hbox.add_child(pill_sep)

	_toggle_btn = Button.new()
	_toggle_btn.text = "Debug [~]"
	_toggle_btn.tooltip_text = "Toggle Debug & Tuning Console (~ or F12)"
	_toggle_btn.focus_mode = Control.FOCUS_NONE
	_toggle_btn.add_theme_font_size_override("font_size", 13)
	_toggle_btn.pressed.connect(_toggle_drawer)
	pill_hbox.add_child(_toggle_btn)

	# Main Collapsible Tabbed Debug & Tuning Console (720x520 centered)
	_drawer_panel = PanelContainer.new()
	_drawer_panel.anchor_left = 0.5
	_drawer_panel.anchor_right = 0.5
	_drawer_panel.offset_left = -360.0
	_drawer_panel.offset_top = 54.0
	_drawer_panel.offset_right = 360.0
	_drawer_panel.offset_bottom = 574.0
	_drawer_panel.add_theme_stylebox_override("panel", _drawer_style)
	add_child(_drawer_panel)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	_drawer_panel.add_child(main_vbox)

	# Clean console header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	main_vbox.add_child(header)

	var title_lbl := Label.new()
	title_lbl.text = "Debug & Tuning Console"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", COL_TEXT_BRIGHT)
	header.add_child(title_lbl)

	var keys_lbl := Label.new()
	keys_lbl.text = "Toggle: [~] / [F12]  •  Pause: [ESC]"
	keys_lbl.add_theme_font_size_override("font_size", 11)
	keys_lbl.add_theme_color_override("font_color", COL_TEXT_MUTED)
	header.add_child(keys_lbl)

	# 6 clean, airy tabs
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_stylebox_override("panel", _tab_panel_style)
	tabs.add_theme_stylebox_override("tab_selected", _tab_selected_style)
	tabs.add_theme_stylebox_override("tab_unselected", _tab_unselected_style)
	tabs.add_theme_stylebox_override("tab_hovered", _tab_hover_style)
	tabs.add_theme_color_override("font_selected_color", COL_TEXT_BRIGHT)
	tabs.add_theme_color_override("font_unselected_color", COL_TEXT_NORMAL)
	tabs.add_theme_color_override("font_hovered_color", COL_TEXT_BRIGHT)
	tabs.add_theme_font_size_override("font_size", 13)
	var tab_bar: TabBar = tabs.get_tab_bar()
	if tab_bar != null:
		tab_bar.focus_mode = Control.FOCUS_NONE
	tabs.tab_changed.connect(func(_tab_idx: int) -> void: _play_ui("switch"))
	main_vbox.add_child(tabs)

	tabs.add_child(_build_levels_tab())
	tabs.add_child(_build_character_tab())
	tabs.add_child(_build_controls_tab())
	tabs.add_child(_build_visuals_tab())
	tabs.add_child(_build_physics_tab())
	tabs.add_child(_build_audio_ui_tab())

	# Compact footer bar
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	main_vbox.add_child(footer)

	_status_label = Label.new()
	_status_label.text = "Tune live! Press [~] or [F12] to close."
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.add_theme_color_override("font_color", COL_TEXT_MUTED)
	footer.add_child(_status_label)

	var close_btn := Button.new()
	close_btn.text = "Close [~]"
	close_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(close_btn)
	close_btn.pressed.connect(_toggle_drawer)
	footer.add_child(close_btn)


func _create_tab_scroll(tab_title: String) -> Dictionary:
	var scroll := ScrollContainer.new()
	scroll.name = tab_title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	scroll.add_child(margin)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	return {"scroll": scroll, "content": content}


func _create_section_card(parent: Control, title: String, subtitle: String = "") -> Dictionary:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _card_style)
	parent.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", COL_ACCENT)
	vbox.add_child(title_lbl)

	var subtitle_lbl: Label = null
	if not subtitle.is_empty():
		subtitle_lbl = Label.new()
		subtitle_lbl.text = subtitle
		subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle_lbl.add_theme_font_size_override("font_size", 11)
		subtitle_lbl.add_theme_color_override("font_color", COL_TEXT_MUTED)
		vbox.add_child(subtitle_lbl)

	return {"card": card, "body": vbox, "subtitle": subtitle_lbl}


# --- Tab 1: Levels ---

func _build_levels_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Levels")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var hills_card: Dictionary = _create_section_card(
		content,
		"11 Sisyphus Hills (0–10)",
		"Select any climb below, or press [PgUp / PgDn] anytime to cycle hills live."
	)
	var hills_body: VBoxContainer = hills_card["body"] as VBoxContainer

	_level_grid = GridContainer.new()
	_level_grid.columns = 2
	_level_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_level_grid.add_theme_constant_override("h_separation", 8)
	_level_grid.add_theme_constant_override("v_separation", 6)
	hills_body.add_child(_level_grid)

	var warp_card: Dictionary = _create_section_card(
		content,
		"Milestone Sightseeing Warp",
		"Select Levels 1–10 above to unlock quick warps to Milestone Mascots (M1–M5, SUMMIT)."
	)
	var warp_body: VBoxContainer = warp_card["body"] as VBoxContainer
	_milestone_hint_label = warp_card["subtitle"] as Label

	_milestone_hbox = HBoxContainer.new()
	_milestone_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_milestone_hbox.add_theme_constant_override("separation", 6)
	warp_body.add_child(_milestone_hbox)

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
		btn.add_theme_font_size_override("font_size", 12)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_play_ui("select")
			_active_level = idx
			level_requested.emit(idx)
			_refresh_highlights()
			_set_status("Switched to %s" % level_labels[idx])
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
			_milestone_hint_label.text = "Egypt Pyramid (Level 0) active — pick Levels 1–10 above for Milestone Mascot warps."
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
		btn.add_theme_font_size_override("font_size", 12)
		_style_action_button(btn)
		btn.pressed.connect(func() -> void:
			_play_ui("click")
			milestone_warp_requested.emit(m_pos, m_title)
			_set_status("Warped to %s!" % m_title)
		)
		_milestone_hbox.add_child(btn)


# --- Tab 2: Character ---

func _build_character_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Character")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var stage_card: Dictionary = _create_section_card(
		content,
		"Life Stage",
		"Switches your character's age stage immediately while keeping your active model."
	)
	var stage_body: VBoxContainer = stage_card["body"] as VBoxContainer

	var stage_row := HBoxContainer.new()
	stage_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_row.add_theme_constant_override("separation", 8)
	stage_body.add_child(stage_row)

	_stage_buttons.clear()

	var young_btn := Button.new()
	young_btn.text = "Young — No 3rd Leg"
	young_btn.tooltip_text = "Starter stage: walk & crawl with no giant third leg"
	young_btn.focus_mode = Control.FOCUS_NONE
	young_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	young_btn.add_theme_font_size_override("font_size", 12)
	young_btn.pressed.connect(func() -> void:
		_play_ui("select")
		_active_age_stage = 0
		age_model_requested.emit(0, _active_model)
		_refresh_highlights()
		_set_status("Life Stage: Young — %s" % YOUNG_MODEL_LABELS[clampi(_active_model, 0, YOUNG_MODEL_LABELS.size() - 1)])
	)
	stage_row.add_child(young_btn)
	_stage_buttons.append(young_btn)

	var middle_btn := Button.new()
	middle_btn.text = "Middle Age — Giant 3rd Leg"
	middle_btn.tooltip_text = "Classic Sisyphus struggle with the absurd third leg"
	middle_btn.focus_mode = Control.FOCUS_NONE
	middle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle_btn.add_theme_font_size_override("font_size", 12)
	middle_btn.pressed.connect(func() -> void:
		_play_ui("select")
		_active_age_stage = 1
		age_model_requested.emit(1, _active_model)
		_refresh_highlights()
		_set_status("Life Stage: Middle Age — %s" % MODEL_LABELS[clampi(_active_model, 0, MODEL_LABELS.size() - 1)])
	)
	stage_row.add_child(middle_btn)
	_stage_buttons.append(middle_btn)

	var old_btn := Button.new()
	old_btn.text = "Old — Coming Soon"
	old_btn.focus_mode = Control.FOCUS_NONE
	old_btn.disabled = true
	old_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	old_btn.add_theme_font_size_override("font_size", 12)
	_style_disabled_button(old_btn)
	stage_row.add_child(old_btn)

	var model_card: Dictionary = _create_section_card(
		content,
		"Character Model (0–5)",
		"Applies using your selected Life Stage above. Keys [0–5] or [Tab] also cycle models."
	)
	var model_body: VBoxContainer = model_card["body"] as VBoxContainer

	var model_grid := GridContainer.new()
	model_grid.columns = 2
	model_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_grid.add_theme_constant_override("h_separation", 8)
	model_grid.add_theme_constant_override("v_separation", 6)
	model_body.add_child(model_grid)

	_model_buttons.clear()
	for i: int in range(MODEL_LABELS.size()):
		var btn := Button.new()
		btn.text = MODEL_LABELS[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_play_ui("select")
			_active_model = idx
			age_model_requested.emit(_active_age_stage, idx)
			_refresh_highlights()
			var active_name: String = YOUNG_MODEL_LABELS[idx] if _active_age_stage == 0 else MODEL_LABELS[idx]
			_set_status("Character applied: %s" % active_name)
		)
		model_grid.add_child(btn)
		_model_buttons.append(btn)

	_character_summary_label = Label.new()
	_character_summary_label.add_theme_font_size_override("font_size", 12)
	_character_summary_label.add_theme_color_override("font_color", COL_ACCENT)
	model_body.add_child(_character_summary_label)

	return scroll


# --- Tab 3: Controls ---

func _build_controls_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Controls")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var scheme_card: Dictionary = _create_section_card(
		content,
		"Control Schemes (F1–F10)",
		"F4: Mario 64 Arcade is the default. All 10 schemes share Right-Click Drag = Camera."
	)
	var scheme_body: VBoxContainer = scheme_card["body"] as VBoxContainer

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	scheme_body.add_child(grid)

	_control_buttons.clear()
	for i: int in range(CONTROL_LABELS.size()):
		var btn := Button.new()
		btn.text = CONTROL_LABELS[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_play_ui("select")
			_active_control = idx
			control_scheme_requested.emit(idx)
			_refresh_highlights()
			_set_status("Control scheme: %s" % CONTROL_LABELS[idx])
		)
		grid.add_child(btn)
		_control_buttons.append(btn)

	var quick_card: Dictionary = _create_section_card(
		content,
		"Quick Actions",
		"Instant recovery or quick uphill jump while testing controls."
	)
	var quick_body: VBoxContainer = quick_card["body"] as VBoxContainer

	var actions_row := HBoxContainer.new()
	actions_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions_row.add_theme_constant_override("separation", 10)
	quick_body.add_child(actions_row)

	var respawn_btn := Button.new()
	respawn_btn.text = "Respawn [R]"
	respawn_btn.focus_mode = Control.FOCUS_NONE
	respawn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_button(respawn_btn)
	respawn_btn.pressed.connect(_on_respawn_pressed)
	actions_row.add_child(respawn_btn)

	var warp_btn := Button.new()
	warp_btn.text = "Warp +15m Uphill"
	warp_btn.focus_mode = Control.FOCUS_NONE
	warp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_button(warp_btn)
	warp_btn.pressed.connect(_on_warp_up_pressed)
	actions_row.add_child(warp_btn)

	return scroll


# --- Tab 4: Visuals ---

func _build_visuals_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Visuals")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var art_card: Dictionary = _create_section_card(
		content,
		"Egypt Art Styles (0–10)",
		"Applies on Level 0 (Egypt Pyramid). Keys [ / ] cycle art directions live."
	)
	var art_body: VBoxContainer = art_card["body"] as VBoxContainer
	_art_hint_label = art_card["subtitle"] as Label

	_art_grid = GridContainer.new()
	_art_grid.columns = 2
	_art_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_art_grid.add_theme_constant_override("h_separation", 8)
	_art_grid.add_theme_constant_override("v_separation", 6)
	art_body.add_child(_art_grid)

	var tod_card: Dictionary = _create_section_card(
		content,
		"Day / Night Cycle",
		"Override sun angle, sky energy, and ambient lighting dynamically."
	)
	var tod_body: VBoxContainer = tod_card["body"] as VBoxContainer

	_tod_enable_check = CheckButton.new()
	_tod_enable_check.text = "Override Sun with Day/Night Cycle"
	_tod_enable_check.button_pressed = false
	_tod_enable_check.focus_mode = Control.FOCUS_NONE
	_tod_enable_check.toggled.connect(func(on: bool) -> void:
		_play_ui("toggle_on" if on else "toggle_off")
		_day_night_enabled = on
		if on:
			_apply_time_of_day()
		_set_status("Day/Night Override: %s" % ("ON" if on else "OFF"))
	)
	tod_body.add_child(_tod_enable_check)

	_tod_val_label = Label.new()
	_tod_val_label.text = "Time of Day: 17:12 (Golden Hour)"
	_tod_val_label.add_theme_font_size_override("font_size", 12)
	_tod_val_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	tod_body.add_child(_tod_val_label)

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
	tod_body.add_child(_tod_slider)

	var cycle_row := HBoxContainer.new()
	cycle_row.add_theme_constant_override("separation", 10)
	tod_body.add_child(cycle_row)

	_auto_cycle_check = CheckButton.new()
	_auto_cycle_check.text = "Auto Cycle"
	_auto_cycle_check.focus_mode = Control.FOCUS_NONE
	_auto_cycle_check.toggled.connect(func(on: bool) -> void:
		_play_ui("toggle_on" if on else "toggle_off")
		_auto_cycle = on
		if on:
			_day_night_enabled = true
			_tod_enable_check.set_pressed_no_signal(true)
	)
	cycle_row.add_child(_auto_cycle_check)

	var spd_lbl := Label.new()
	spd_lbl.text = "Speed:"
	spd_lbl.add_theme_font_size_override("font_size", 12)
	spd_lbl.add_theme_color_override("font_color", COL_TEXT_MUTED)
	cycle_row.add_child(spd_lbl)

	_cycle_speed_slider = HSlider.new()
	_cycle_speed_slider.min_value = 0.1
	_cycle_speed_slider.max_value = 4.0
	_cycle_speed_slider.step = 0.1
	_cycle_speed_slider.value = _cycle_speed
	_cycle_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cycle_speed_slider.focus_mode = Control.FOCUS_NONE
	_cycle_speed_slider.value_changed.connect(func(v: float) -> void:
		_cycle_speed = v
		if _cycle_speed_val_label != null:
			_cycle_speed_val_label.text = "%.1fx" % v
	)
	cycle_row.add_child(_cycle_speed_slider)

	_cycle_speed_val_label = Label.new()
	_cycle_speed_val_label.text = "%.1fx" % _cycle_speed
	_cycle_speed_val_label.add_theme_font_size_override("font_size", 12)
	_cycle_speed_val_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	cycle_row.add_child(_cycle_speed_val_label)

	var weather_card: Dictionary = _create_section_card(
		content,
		"Weather VFX",
		"Live particle & lightning overlays that follow your climb."
	)
	var weather_body: VBoxContainer = weather_card["body"] as VBoxContainer

	var w_grid := GridContainer.new()
	w_grid.columns = 2
	w_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_grid.add_theme_constant_override("h_separation", 8)
	w_grid.add_theme_constant_override("v_separation", 6)
	weather_body.add_child(w_grid)

	_weather_buttons.clear()
	for i: int in range(WEATHER_NAMES.size()):
		var btn := Button.new()
		btn.text = WEATHER_NAMES[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_play_ui("select")
			_set_weather(idx)
		)
		w_grid.add_child(btn)
		_weather_buttons.append(btn)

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
		btn.add_theme_font_size_override("font_size", 12)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_play_ui("select")
			_active_art = idx
			art_style_requested.emit(idx)
			_refresh_highlights()
			if _active_level != 0:
				_set_status("Queued Egypt art style #%d (applies on Level 0)" % idx)
			else:
				_set_status("Egypt art style: %s" % art_names[idx])
		)
		_art_grid.add_child(btn)
		_art_buttons.append(btn)


# --- Tab 5: Physics ---

func _build_physics_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Physics")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var sim_card: Dictionary = _create_section_card(
		content,
		"Simulation & Leg Mass",
		"Tune world gravity, slow-motion speed, and third-leg weight live."
	)
	var sim_body: VBoxContainer = sim_card["body"] as VBoxContainer

	_gravity_val_label = Label.new()
	_gravity_val_label.text = "Gravity: 18.0 m/s² (Default)"
	_gravity_val_label.add_theme_font_size_override("font_size", 12)
	_gravity_val_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	sim_body.add_child(_gravity_val_label)

	_gravity_slider = HSlider.new()
	_gravity_slider.min_value = 4.0
	_gravity_slider.max_value = 36.0
	_gravity_slider.step = 0.5
	_gravity_slider.value = _gravity
	_gravity_slider.focus_mode = Control.FOCUS_NONE
	_gravity_slider.value_changed.connect(_on_gravity_changed)
	sim_body.add_child(_gravity_slider)

	_timescale_val_label = Label.new()
	_timescale_val_label.text = "Time Scale: 1.00x (Normal)"
	_timescale_val_label.add_theme_font_size_override("font_size", 12)
	_timescale_val_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	sim_body.add_child(_timescale_val_label)

	_timescale_slider = HSlider.new()
	_timescale_slider.min_value = 0.25
	_timescale_slider.max_value = 1.75
	_timescale_slider.step = 0.05
	_timescale_slider.value = _time_scale
	_timescale_slider.focus_mode = Control.FOCUS_NONE
	_timescale_slider.value_changed.connect(_on_timescale_changed)
	sim_body.add_child(_timescale_slider)

	_weight_val_label = Label.new()
	_weight_val_label.text = "Third Leg Weight: 1.00x"
	_weight_val_label.add_theme_font_size_override("font_size", 12)
	_weight_val_label.add_theme_color_override("font_color", COL_TEXT_NORMAL)
	sim_body.add_child(_weight_val_label)

	_weight_slider = HSlider.new()
	_weight_slider.min_value = 0.25
	_weight_slider.max_value = 2.5
	_weight_slider.step = 0.05
	_weight_slider.value = _leg_weight_mult
	_weight_slider.focus_mode = Control.FOCUS_NONE
	_weight_slider.value_changed.connect(_on_weight_changed)
	sim_body.add_child(_weight_slider)

	var display_card: Dictionary = _create_section_card(
		content,
		"Display & Reset",
		"Toggle V-Sync or restore all physics and environment knobs to defaults."
	)
	var display_body: VBoxContainer = display_card["body"] as VBoxContainer

	_vsync_check = CheckButton.new()
	_vsync_check.text = "V-Sync Enabled (OFF = Uncapped 240+ FPS)"
	_vsync_check.button_pressed = false
	_vsync_check.focus_mode = Control.FOCUS_NONE
	_vsync_check.toggled.connect(_on_vsync_toggled)
	display_body.add_child(_vsync_check)

	var reset_knobs_btn := Button.new()
	reset_knobs_btn.text = "Reset All Knobs to Defaults"
	reset_knobs_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(reset_knobs_btn)
	reset_knobs_btn.pressed.connect(_reset_knobs)
	display_body.add_child(reset_knobs_btn)

	return scroll


# --- Tab 6: Audio & UI ---

func _build_audio_ui_tab() -> ScrollContainer:
	var tab: Dictionary = _create_tab_scroll("Audio & UI")
	var scroll: ScrollContainer = tab["scroll"] as ScrollContainer
	var content: VBoxContainer = tab["content"] as VBoxContainer

	var audio_card: Dictionary = _create_section_card(
		content,
		"Kenney CC0 Audio Mixer",
		"Multi-bus audio (Master / SFX / Voice / UI) with surface-aware dragging & zero constant wind noise."
	)
	var audio_body: VBoxContainer = audio_card["body"] as VBoxContainer

	var bus_defs: Array = [
		{"bus": "Master", "label": "Master Volume", "default": 0.0},
		{"bus": "SFX", "label": "SFX & Dragging", "default": -1.5},
		{"bus": "Voice", "label": "Announcer & Squad Voice", "default": -2.0},
		{"bus": "UI", "label": "UI & Checkpoints", "default": -4.0},
	]
	for bdef_var in bus_defs:
		var bdef: Dictionary = bdef_var as Dictionary
		var bus_name: String = str(bdef["bus"])
		var init_db: float = float(bdef["default"])
		var lbl := Label.new()
		lbl.text = "%s: %+.0f dB" % [str(bdef["label"]), init_db]
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", COL_TEXT_NORMAL)
		audio_body.add_child(lbl)

		var sl := HSlider.new()
		sl.min_value = -36.0
		sl.max_value = 6.0
		sl.step = 1.0
		sl.value = init_db
		sl.focus_mode = Control.FOCUS_NONE
		var captured_bus: String = bus_name
		var captured_title: String = str(bdef["label"])
		var captured_lbl: Label = lbl
		sl.value_changed.connect(func(db: float) -> void:
			var am: Node = get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("set_bus_volume_db"):
				am.set_bus_volume_db(captured_bus, db)
			captured_lbl.text = "%s: %+.0f dB" % [captured_title, db]
		)
		audio_body.add_child(sl)

	var mute_btn := CheckButton.new()
	mute_btn.text = "Mute All Audio [V]"
	mute_btn.focus_mode = Control.FOCUS_NONE
	mute_btn.toggled.connect(func(on: bool) -> void:
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("is_muted") and am.has_method("toggle_mute"):
			if bool(am.is_muted()) != on:
				am.toggle_mute()
		_set_status("Audio muted" if on else "Audio unmuted")
	)
	audio_body.add_child(mute_btn)

	var test_row := HBoxContainer.new()
	test_row.add_theme_constant_override("separation", 6)
	audio_body.add_child(test_row)

	var test_chk := Button.new()
	test_chk.text = "Test Checkpoint"
	test_chk.focus_mode = Control.FOCUS_NONE
	test_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_button(test_chk)
	test_chk.pressed.connect(func() -> void:
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_checkpoint"):
			am.play_checkpoint(false)
	)
	test_row.add_child(test_chk)

	var test_smash := Button.new()
	test_smash.text = "Test Biter Smash"
	test_smash.focus_mode = Control.FOCUS_NONE
	test_smash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_button(test_smash)
	test_smash.pressed.connect(func() -> void:
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_biter_smash"):
			am.play_biter_smash()
	)
	test_row.add_child(test_smash)

	var test_voice := Button.new()
	test_voice.text = "Reload Voice [Shift+V]"
	test_voice.focus_mode = Control.FOCUS_NONE
	test_voice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_button(test_voice)
	test_voice.pressed.connect(func() -> void:
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("reload_voice_packs"):
			var cnt: int = int(am.reload_voice_packs())
			_set_status("Loaded %d custom squad voice clip(s) from assets/audio/voice/" % cnt)
			if cnt > 0 and am.has_method("play_custom_voice"):
				am.play_custom_voice("grunts", 1.0)
			elif am.has_method("play_summit"):
				am.play_summit()
	)
	test_row.add_child(test_voice)

	var ui_card: Dictionary = _create_section_card(
		content,
		"HUD & Config Export",
		"Toggle legacy side panels or copy your live tuning snapshot to clipboard."
	)
	var ui_body: VBoxContainer = ui_card["body"] as VBoxContainer

	_floating_check = CheckButton.new()
	_floating_check.text = "Show Legacy Side Panels (OFF = Clean Screen)"
	_floating_check.button_pressed = _show_floating_switchers
	_floating_check.focus_mode = Control.FOCUS_NONE
	_floating_check.toggled.connect(func(show_panels: bool) -> void:
		_play_ui("toggle_on" if show_panels else "toggle_off")
		_show_floating_switchers = show_panels
		floating_switchers_toggled.emit(show_panels)
		_set_status("Legacy Side Panels: %s" % ("ON" if show_panels else "OFF"))
	)
	ui_body.add_child(_floating_check)

	var copy_btn := Button.new()
	copy_btn.text = "Copy Config JSON"
	copy_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(copy_btn)
	copy_btn.pressed.connect(_on_copy_config)
	ui_body.add_child(copy_btn)

	return scroll


# --- Live Physics & Environment Appliers ---

func _on_gravity_changed(val: float) -> void:
	_gravity = val
	var tag: String = "Custom"
	if val < 10.0:
		tag = "Moon"
	elif absf(val - 18.0) < 0.6:
		tag = "Default"
	elif val > 24.0:
		tag = "Heavy"
	_gravity_val_label.text = "Gravity: %.1f m/s² (%s)" % [val, tag]
	var vp: Viewport = get_viewport()
	if vp != null and vp.find_world_3d() != null:
		PhysicsServer3D.area_set_param(vp.find_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, val)


func _on_timescale_changed(val: float) -> void:
	_time_scale = val
	var tag: String = "Normal" if absf(val - 1.0) < 0.02 else ("Slow-Mo" if val < 1.0 else "Fast")
	_timescale_val_label.text = "Time Scale: %.2fx (%s)" % [val, tag]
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
	_play_ui("toggle_on" if enabled else "toggle_off")
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	)
	_set_status("V-Sync: %s" % ("ON" if enabled else "OFF (Uncapped)"))


func _on_respawn_pressed() -> void:
	_play_ui("click")
	if _player != null and _player.has_method("respawn"):
		_player.respawn()
		_set_status("Respawned at start pad!")


func _on_warp_up_pressed() -> void:
	_play_ui("click")
	if _player == null:
		return
	var shift: Vector3 = Vector3(0.0, 15.0, -32.0)
	for part_name: String in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
		var body: RigidBody3D = _player.get_node_or_null(part_name) as RigidBody3D
		if body != null:
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			body.global_position += shift
	_set_status("Warped +15m uphill for quick testing!")


func _reset_knobs() -> void:
	_play_ui("click")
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
	var period: String = "Night"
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
	var sun_height: float = sin(deg_to_rad(sun_angle_deg))
	var day_factor: float = clampf((sun_height + 0.15) / 0.85, 0.0, 1.0)
	var sunset_band: float = clampf(1.0 - absf(sun_height) * 3.2, 0.0, 1.0)

	var sun: DirectionalLight3D = _main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		var pitch_deg: float = -clampf(sun_height * 75.0, -75.0, 75.0)
		if sun_height < 0.0:
			pitch_deg = -clampf(absf(sun_height) * 55.0 + 15.0, 15.0, 70.0)
		sun.rotation_degrees = Vector3(pitch_deg, sun_angle_deg * 0.45 - 35.0, 0.0)
		var noon_col: Color = Color(1.0, 0.96, 0.88)
		var gold_col: Color = Color(1.0, 0.56, 0.24)
		var moon_col: Color = Color(0.38, 0.54, 0.88)
		var day_col: Color = noon_col.lerp(gold_col, sunset_band)
		sun.light_color = moon_col.lerp(day_col, day_factor)
		sun.light_energy = lerpf(0.45, 2.2, day_factor)

	var world_env: WorldEnvironment = _main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		var env: Environment = world_env.environment
		env.ambient_light_energy = lerpf(0.28, 1.0, day_factor)
		if env.sky != null and env.sky.sky_material is ShaderMaterial:
			var sm: ShaderMaterial = env.sky.sky_material as ShaderMaterial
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
	_play_ui("confirm")
	var model_idx: int = clampi(_active_model, 0, MODEL_LABELS.size() - 1)
	var stage_idx: int = clampi(_active_age_stage, 0, STAGE_NAMES.size() - 1)
	var model_name: String = YOUNG_MODEL_LABELS[model_idx] if stage_idx == 0 else MODEL_LABELS[model_idx]
	var cfg: Dictionary = {
		"level_index": _active_level,
		"gravity": snappedf(_gravity, 0.1),
		"time_scale": snappedf(_time_scale, 0.05),
		"leg_weight_mult": snappedf(_leg_weight_mult, 0.05),
		"day_night_override": _day_night_enabled,
		"time_of_day": snappedf(_time_of_day, 0.05),
		"weather": WEATHER_NAMES[_weather_index],
		"control_scheme": CONTROL_LABELS[clampi(_active_control, 0, CONTROL_LABELS.size() - 1)],
		"age_stage": STAGE_NAMES[stage_idx],
		"greek_model": model_name,
		"art_style_index": _active_art,
	}
	DisplayServer.clipboard_set(JSON.stringify(cfg, "  "))
	_set_status("Copied tuning config JSON to clipboard — paste in Discord!")


# --- Styling & Highlight Refresh ---

func _refresh_toggle_btn() -> void:
	if _toggle_btn == null:
		return
	if _is_open:
		_toggle_btn.text = "Close [~]"
		_style_selectable_button(_toggle_btn, true)
	else:
		_toggle_btn.text = "Debug [~]"
		_style_action_button(_toggle_btn)


func _refresh_highlights() -> void:
	_apply_btn_list_highlight(_level_buttons, _active_level)
	_apply_btn_list_highlight(_weather_buttons, _weather_index)
	_apply_btn_list_highlight(_control_buttons, _active_control)
	_apply_btn_list_highlight(_stage_buttons, _active_age_stage)
	_apply_btn_list_highlight(_art_buttons, _active_art)

	# Keep Character Model labels and selection synced to the active Life Stage.
	for i: int in range(_model_buttons.size()):
		var btn: Button = _model_buttons[i]
		if _active_age_stage == 0 and i < YOUNG_MODEL_LABELS.size():
			btn.text = YOUNG_MODEL_LABELS[i]
		elif i < MODEL_LABELS.size():
			btn.text = MODEL_LABELS[i]
	_apply_btn_list_highlight(_model_buttons, _active_model)

	if _character_summary_label != null:
		var stage_idx: int = clampi(_active_age_stage, 0, STAGE_NAMES.size() - 1)
		var model_idx: int = clampi(_active_model, 0, MODEL_LABELS.size() - 1)
		var model_text: String = YOUNG_MODEL_LABELS[model_idx] if stage_idx == 0 else MODEL_LABELS[model_idx]
		_character_summary_label.text = "Active: %s  •  %s" % [STAGE_NAMES[stage_idx], model_text]

	if _art_hint_label != null:
		if _active_level == 0:
			_art_hint_label.text = "Applies on Level 0 (Egypt Pyramid). Keys [ / ] cycle art directions live."
		else:
			_art_hint_label.text = "Applies on Level 0 (Egypt Pyramid) — Hills 1–10 use their own bespoke sky."


func _apply_btn_list_highlight(btns: Array[Button], active_idx: int) -> void:
	for i: int in range(btns.size()):
		var btn: Button = btns[i]
		_style_selectable_button(btn, i == active_idx)


func _style_selectable_button(btn: Button, is_active: bool) -> void:
	if is_active:
		btn.add_theme_stylebox_override("normal", _active_style)
		btn.add_theme_stylebox_override("hover", _active_style)
		btn.add_theme_stylebox_override("pressed", _active_style)
		btn.add_theme_color_override("font_color", COL_TEXT_ACTIVE)
		btn.add_theme_color_override("font_hover_color", COL_TEXT_ACTIVE)
		btn.add_theme_color_override("font_pressed_color", COL_TEXT_ACTIVE)
	else:
		btn.add_theme_stylebox_override("normal", _inactive_style)
		btn.add_theme_stylebox_override("hover", _hover_style)
		btn.add_theme_stylebox_override("pressed", _active_style)
		btn.add_theme_color_override("font_color", COL_TEXT_NORMAL)
		btn.add_theme_color_override("font_hover_color", COL_TEXT_BRIGHT)
		btn.add_theme_color_override("font_pressed_color", COL_TEXT_ACTIVE)


func _style_action_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _action_style)
	btn.add_theme_stylebox_override("hover", _action_hover_style)
	btn.add_theme_stylebox_override("pressed", _active_style)
	btn.add_theme_color_override("font_color", COL_TEXT_BRIGHT)
	btn.add_theme_color_override("font_hover_color", COL_TEXT_BRIGHT)
	btn.add_theme_color_override("font_pressed_color", COL_TEXT_ACTIVE)


func _style_disabled_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _disabled_style)
	btn.add_theme_stylebox_override("disabled", _disabled_style)
	btn.add_theme_color_override("font_disabled_color", COL_TEXT_DISABLED)


func _play_ui(kind: String = "click") -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_ui"):
		am.play_ui(kind)


func _set_status(msg: String) -> void:
	if _status_label != null:
		_status_label.text = msg
