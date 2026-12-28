extends CanvasLayer

## In-Engine 3D Title Screen Overlay (Left 1/3 Menu + Right 2/3 Live Portrait Preview).
## Supports:
##  - START GAME (launches with selected character model)
##  - CHARACTER SELECTOR (6 character models + YOUNG / ADULT / OLD live preview toggles)
##  - SETTINGS (Master Volume, Mouse Sensitivity, Fullscreen, VSync)
##  - EXIT GAME
##  - Subtle Bottom-Right Live Preview Badge (Age, Model Name, RNG 3rd-Leg Scale, Cycle Countdown)

signal start_game_requested(model_index: int)
signal mouse_sensitivity_changed(value: float)
signal preview_map_switch_requested()

const STAGE_SCRIPT := preload("res://scenes/ui/title_screen_stage.gd")

const MODEL_LABELS := [
	"0. Original Stubby",
	"1. Marble Greek",
	"2. Veiny Olympian",
	"3. Spartan of Pisa",
	"4. Surface Colossus",
	"5. Golden Demigod",
]

const AGE_NAMES := ["YOUNG", "ADULT", "OLD"]

var _stage: Node3D = null
var _selected_model_index: int = 1
var _inspect_age_stage: int = 1
var _in_character_selector: bool = false
var _is_open: bool = false

var _mouse_sensitivity: float = 1.0

# UI Views
var _root_control: Control = null
var _scene_fade_rect: ColorRect = null
var _fade_tween: Tween = null
var _initial_map_loaded: bool = false
var _main_menu_box: VBoxContainer = null
var _char_select_box: VBoxContainer = null
var _settings_box: VBoxContainer = null

# Character Selector Controls
var _model_buttons: Array[Button] = []
var _age_buttons: Array[Button] = []
var _char_tagline_label: Label = null

# Settings Controls
var _volume_slider: HSlider = null
var _volume_value_label: Label = null
var _sens_slider: HSlider = null
var _sens_value_label: Label = null
var _fullscreen_check: CheckButton = null
var _vsync_check: CheckButton = null

# Bottom-Right Preview Badge
var _badge_panel: PanelContainer = null
var _badge_age_label: Label = null
var _badge_model_label: Label = null
var _badge_leg_label: Label = null
var _badge_timer_label: Label = null

# Shared Styles
var _primary_normal: StyleBoxFlat = null
var _primary_hover: StyleBoxFlat = null
var _secondary_normal: StyleBoxFlat = null
var _secondary_hover: StyleBoxFlat = null
var _active_chip_style: StyleBoxFlat = null
var _inactive_chip_style: StyleBoxFlat = null


func _ready() -> void:
	name = "TitleScreen"
	layer = 40
	_build_styles()
	_build_ui()
	visible = false


func open_title_screen(stage_parent: Node3D, initial_model_index: int = 1) -> void:
	_selected_model_index = clampi(initial_model_index, 0, MODEL_LABELS.size() - 1)
	_is_open = true
	_initial_map_loaded = false
	visible = true
	if is_instance_valid(_scene_fade_rect):
		_scene_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Ensure the 3D Portrait Studio Stage exists inside stage_parent.
	if not is_instance_valid(_stage) and is_instance_valid(stage_parent):
		_stage = STAGE_SCRIPT.new()
		stage_parent.add_child(_stage)
		if _stage.has_signal("preview_state_changed"):
			_stage.connect("preview_state_changed", _on_stage_preview_changed)
		if _stage.has_signal("preview_map_switch_requested"):
			_stage.connect("preview_map_switch_requested", _on_stage_map_switch_requested)

	_show_main_menu_view()

	if is_instance_valid(_stage) and _stage.has_method("activate_stage"):
		_stage.call("activate_stage", _selected_model_index)


func set_stage_world_vantage(world_pos: Vector3) -> void:
	if is_instance_valid(_stage) and _stage.has_method("set_world_vantage"):
		_stage.call("set_world_vantage", world_pos)


func _on_stage_map_switch_requested() -> void:
	if not _is_open:
		return
	if not _initial_map_loaded:
		_initial_map_loaded = true
		preview_map_switch_requested.emit()
		if is_instance_valid(_scene_fade_rect):
			if _fade_tween != null and _fade_tween.is_valid():
				_fade_tween.kill()
			_fade_tween = create_tween()
			_fade_tween.tween_interval(0.15)
			_fade_tween.tween_property(_scene_fade_rect, "color:a", 0.0, 0.50).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_play_scene_crossfade(true)
	_sync_settings_ui()
	_refresh_character_selector_highlights()


func _play_scene_crossfade(emit_map_switch: bool) -> void:
	if not is_instance_valid(_scene_fade_rect):
		if emit_map_switch:
			if is_instance_valid(_stage) and _stage.has_method("advance_cycle_age"):
				_stage.call("advance_cycle_age")
			preview_map_switch_requested.emit()
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	# Clean 3-stage transition: fade to 100% black -> swap map & age while completely black -> settle -> fade in!
	_fade_tween = create_tween()
	_fade_tween.tween_property(_scene_fade_rect, "color:a", 1.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_fade_tween.tween_interval(0.06)
	if emit_map_switch:
		_fade_tween.tween_callback(func() -> void:
			if _is_open:
				if is_instance_valid(_stage) and _stage.has_method("advance_cycle_age"):
					_stage.call("advance_cycle_age")
				preview_map_switch_requested.emit()
		)
	_fade_tween.tween_interval(0.18)
	_fade_tween.tween_property(_scene_fade_rect, "color:a", 0.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func close_title_screen() -> void:
	_is_open = false
	visible = false
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
		_fade_tween = null
	if is_instance_valid(_scene_fade_rect):
		_scene_fade_rect.color.a = 0.0
	if is_instance_valid(_stage) and _stage.has_method("deactivate_stage"):
		_stage.call("deactivate_stage")


func _build_styles() -> void:
	_primary_normal = StyleBoxFlat.new()
	_primary_normal.bg_color = Color(0.90, 0.68, 0.16, 0.96)
	_primary_normal.border_color = Color(1.0, 0.92, 0.56, 1.0)
	_primary_normal.set_border_width_all(2)
	_primary_normal.set_corner_radius_all(10)
	_primary_normal.content_margin_left = 18.0
	_primary_normal.content_margin_right = 18.0
	_primary_normal.content_margin_top = 13.0
	_primary_normal.content_margin_bottom = 13.0

	_primary_hover = _primary_normal.duplicate()
	_primary_hover.bg_color = Color(1.0, 0.78, 0.24, 1.0)

	_secondary_normal = StyleBoxFlat.new()
	_secondary_normal.bg_color = Color(0.11, 0.13, 0.19, 0.88)
	_secondary_normal.border_color = Color(0.75, 0.62, 0.28, 0.52)
	_secondary_normal.set_border_width_all(1)
	_secondary_normal.set_corner_radius_all(9)
	_secondary_normal.content_margin_left = 16.0
	_secondary_normal.content_margin_right = 16.0
	_secondary_normal.content_margin_top = 11.0
	_secondary_normal.content_margin_bottom = 11.0

	_secondary_hover = _secondary_normal.duplicate()
	_secondary_hover.bg_color = Color(0.18, 0.20, 0.28, 0.95)
	_secondary_hover.border_color = Color(0.98, 0.82, 0.36, 0.92)

	_active_chip_style = StyleBoxFlat.new()
	_active_chip_style.bg_color = Color(0.88, 0.66, 0.16, 0.95)
	_active_chip_style.border_color = Color(1.0, 0.92, 0.55, 1.0)
	_active_chip_style.set_border_width_all(2)
	_active_chip_style.set_corner_radius_all(7)
	_active_chip_style.content_margin_left = 10.0
	_active_chip_style.content_margin_right = 10.0
	_active_chip_style.content_margin_top = 7.0
	_active_chip_style.content_margin_bottom = 7.0

	_inactive_chip_style = StyleBoxFlat.new()
	_inactive_chip_style.bg_color = Color(0.10, 0.12, 0.17, 0.86)
	_inactive_chip_style.border_color = Color(0.42, 0.40, 0.48, 0.55)
	_inactive_chip_style.set_border_width_all(1)
	_inactive_chip_style.set_corner_radius_all(7)
	_inactive_chip_style.content_margin_left = 10.0
	_inactive_chip_style.content_margin_right = 10.0
	_inactive_chip_style.content_margin_top = 7.0
	_inactive_chip_style.content_margin_bottom = 7.0


func _build_ui() -> void:
	_root_control = Control.new()
	_root_control.name = "TitleRoot"
	_root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root_control)

	# Pure black fade veil behind the Left 1/3 menu so map/model loads happen cleanly while 100% black!
	_scene_fade_rect = ColorRect.new()
	_scene_fade_rect.name = "SceneCrossfadeVeil"
	_scene_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_root_control.add_child(_scene_fade_rect)

	# Left 1/3 sleek semi-transparent dark-slate/gold menu panel.
	# Right 2/3 remains completely open to the live 3D studio camera!
	var left_panel := PanelContainer.new()
	left_panel.name = "LeftMenuPanel"
	left_panel.anchor_left = 0.0
	left_panel.anchor_right = 0.34
	left_panel.anchor_top = 0.0
	left_panel.anchor_bottom = 1.0
	left_panel.offset_left = 0.0
	left_panel.offset_right = 0.0
	left_panel.offset_top = 0.0
	left_panel.offset_bottom = 0.0

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.065, 0.10, 0.88)
	panel_style.border_color = Color(0.95, 0.78, 0.28, 0.78)
	panel_style.border_width_right = 2
	panel_style.content_margin_left = 28.0
	panel_style.content_margin_right = 28.0
	panel_style.content_margin_top = 34.0
	panel_style.content_margin_bottom = 26.0
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	panel_style.shadow_size = 18
	left_panel.add_theme_stylebox_override("panel", panel_style)
	_root_control.add_child(left_panel)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 14)
	left_panel.add_child(outer_vbox)

	# Header: Game Title + Golden Subtitle
	var title_label := Label.new()
	title_label.text = "BROKEN LEG\nSISYPHUS"
	title_label.add_theme_font_size_override("font_size", 36)
	title_label.add_theme_color_override("font_color", Color(0.98, 0.96, 0.90, 1.0))
	title_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02, 0.9))
	title_label.add_theme_constant_override("outline_size", 4)
	outer_vbox.add_child(title_label)

	var subtitle_label := Label.new()
	subtitle_label.text = "A Game In Between Your Legs"
	subtitle_label.add_theme_font_size_override("font_size", 16)
	subtitle_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.96))
	outer_vbox.add_child(subtitle_label)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.color = Color(0.95, 0.78, 0.28, 0.45)
	outer_vbox.add_child(divider)

	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0.0, 8.0)
	outer_vbox.add_child(top_spacer)

	# Sub-views inside Left Panel
	_build_main_menu_view(outer_vbox)
	_build_character_selector_view(outer_vbox)
	_build_settings_view(outer_vbox)

	# Footer hint
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_vbox.add_child(bottom_spacer)

	var footer_label := Label.new()
	footer_label.text = "Godot 4.6.1 · Jolt Physics · Live 3D Showcase"
	footer_label.add_theme_font_size_override("font_size", 11)
	footer_label.add_theme_color_override("font_color", Color(0.62, 0.64, 0.70, 0.78))
	outer_vbox.add_child(footer_label)

	# Subtle Bottom-Right Live Preview Badge
	_build_preview_badge()


func _build_main_menu_view(parent: VBoxContainer) -> void:
	_main_menu_box = VBoxContainer.new()
	_main_menu_box.name = "MainMenuView"
	_main_menu_box.add_theme_constant_override("separation", 12)
	parent.add_child(_main_menu_box)

	var start_btn := _make_menu_button("START GAME", true)
	start_btn.pressed.connect(_on_start_game_pressed)
	_main_menu_box.add_child(start_btn)

	var char_btn := _make_menu_button("CHARACTER SELECTOR", false)
	char_btn.pressed.connect(_show_character_selector_view)
	_main_menu_box.add_child(char_btn)

	var settings_btn := _make_menu_button("SETTINGS", false)
	settings_btn.pressed.connect(_show_settings_view)
	_main_menu_box.add_child(settings_btn)

	var exit_btn := _make_menu_button("EXIT GAME", false)
	exit_btn.pressed.connect(_on_exit_game_pressed)
	_main_menu_box.add_child(exit_btn)


func _build_character_selector_view(parent: VBoxContainer) -> void:
	_char_select_box = VBoxContainer.new()
	_char_select_box.name = "CharacterSelectorView"
	_char_select_box.add_theme_constant_override("separation", 9)
	_char_select_box.visible = false
	parent.add_child(_char_select_box)

	var heading := Label.new()
	heading.text = "CHARACTER SELECTOR"
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35, 1.0))
	_char_select_box.add_child(heading)

	var age_hint := Label.new()
	age_hint.text = "Inspect Age Stage (Live 3D Preview):"
	age_hint.add_theme_font_size_override("font_size", 12)
	age_hint.add_theme_color_override("font_color", Color(0.80, 0.82, 0.88, 0.9))
	_char_select_box.add_child(age_hint)

	# YOUNG / ADULT / OLD toggle row
	var age_row := HBoxContainer.new()
	age_row.add_theme_constant_override("separation", 8)
	_char_select_box.add_child(age_row)

	_age_buttons.clear()
	for age_idx in range(AGE_NAMES.size()):
		var btn := Button.new()
		btn.text = AGE_NAMES[age_idx]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(_on_inspect_age_pressed.bind(age_idx))
		age_row.add_child(btn)
		_age_buttons.append(btn)

	var model_hint := Label.new()
	model_hint.text = "Choose Sisyphus Model:"
	model_hint.add_theme_font_size_override("font_size", 12)
	model_hint.add_theme_color_override("font_color", Color(0.80, 0.82, 0.88, 0.9))
	_char_select_box.add_child(model_hint)

	_model_buttons.clear()
	for i in range(MODEL_LABELS.size()):
		var m_btn := Button.new()
		m_btn.text = MODEL_LABELS[i]
		m_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		m_btn.focus_mode = Control.FOCUS_NONE
		m_btn.add_theme_font_size_override("font_size", 14)
		m_btn.pressed.connect(_on_model_selected.bind(i))
		_char_select_box.add_child(m_btn)
		_model_buttons.append(m_btn)

	_char_tagline_label = Label.new()
	_char_tagline_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_char_tagline_label.add_theme_font_size_override("font_size", 12)
	_char_tagline_label.add_theme_color_override("font_color", Color(0.86, 0.84, 0.78, 0.88))
	_char_select_box.add_child(_char_tagline_label)

	var back_btn := _make_menu_button("BACK", false)
	back_btn.pressed.connect(func() -> void:
		_play_ui_sfx("back")
		_show_main_menu_view()
	)
	_char_select_box.add_child(back_btn)


func _build_settings_view(parent: VBoxContainer) -> void:
	_settings_box = VBoxContainer.new()
	_settings_box.name = "SettingsView"
	_settings_box.add_theme_constant_override("separation", 12)
	_settings_box.visible = false
	parent.add_child(_settings_box)

	var heading := Label.new()
	heading.text = "SETTINGS"
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35, 1.0))
	_settings_box.add_child(heading)

	# Master Volume
	var vol_row := HBoxContainer.new()
	_settings_box.add_child(vol_row)
	var vol_lbl := Label.new()
	vol_lbl.text = "Master Volume"
	vol_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vol_lbl.add_theme_font_size_override("font_size", 14)
	vol_row.add_child(vol_lbl)
	_volume_value_label = Label.new()
	_volume_value_label.text = "100%"
	_volume_value_label.add_theme_font_size_override("font_size", 14)
	_volume_value_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.32, 1.0))
	vol_row.add_child(_volume_value_label)

	_volume_slider = HSlider.new()
	_volume_slider.min_value = 0.0
	_volume_slider.max_value = 100.0
	_volume_slider.step = 1.0
	_volume_slider.value = 100.0
	_volume_slider.value_changed.connect(_on_master_volume_changed)
	_settings_box.add_child(_volume_slider)

	# Mouse Sensitivity
	var sens_row := HBoxContainer.new()
	_settings_box.add_child(sens_row)
	var sens_lbl := Label.new()
	sens_lbl.text = "Mouse Sensitivity"
	sens_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sens_lbl.add_theme_font_size_override("font_size", 14)
	sens_row.add_child(sens_lbl)
	_sens_value_label = Label.new()
	_sens_value_label.text = "1.00x"
	_sens_value_label.add_theme_font_size_override("font_size", 14)
	_sens_value_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.32, 1.0))
	sens_row.add_child(_sens_value_label)

	_sens_slider = HSlider.new()
	_sens_slider.min_value = 0.25
	_sens_slider.max_value = 2.5
	_sens_slider.step = 0.05
	_sens_slider.value = _mouse_sensitivity
	_sens_slider.value_changed.connect(_on_mouse_sensitivity_changed)
	_settings_box.add_child(_sens_slider)

	# Fullscreen Toggle
	_fullscreen_check = CheckButton.new()
	_fullscreen_check.text = "Fullscreen"
	_fullscreen_check.focus_mode = Control.FOCUS_NONE
	_fullscreen_check.add_theme_font_size_override("font_size", 14)
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	_settings_box.add_child(_fullscreen_check)

	# VSync Toggle
	_vsync_check = CheckButton.new()
	_vsync_check.text = "VSync"
	_vsync_check.focus_mode = Control.FOCUS_NONE
	_vsync_check.add_theme_font_size_override("font_size", 14)
	_vsync_check.toggled.connect(_on_vsync_toggled)
	_settings_box.add_child(_vsync_check)

	var back_btn := _make_menu_button("BACK", false)
	back_btn.pressed.connect(func() -> void:
		_play_ui_sfx("back")
		_show_main_menu_view()
	)
	_settings_box.add_child(back_btn)


func _build_preview_badge() -> void:
	_badge_panel = PanelContainer.new()
	_badge_panel.name = "PreviewStatusBadge"
	_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge_panel.anchor_left = 1.0
	_badge_panel.anchor_right = 1.0
	_badge_panel.anchor_top = 1.0
	_badge_panel.anchor_bottom = 1.0
	_badge_panel.offset_left = -310.0
	_badge_panel.offset_right = -22.0
	_badge_panel.offset_top = -124.0
	_badge_panel.offset_bottom = -20.0

	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = Color(0.055, 0.065, 0.10, 0.78)
	badge_style.border_color = Color(0.95, 0.78, 0.28, 0.62)
	badge_style.set_border_width_all(1)
	badge_style.set_corner_radius_all(10)
	badge_style.content_margin_left = 14.0
	badge_style.content_margin_right = 14.0
	badge_style.content_margin_top = 10.0
	badge_style.content_margin_bottom = 10.0
	_badge_panel.add_theme_stylebox_override("panel", badge_style)
	_root_control.add_child(_badge_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 3)
	_badge_panel.add_child(vbox)

	_badge_age_label = Label.new()
	_badge_age_label.text = "LIVE PREVIEW · YOUNG"
	_badge_age_label.add_theme_font_size_override("font_size", 12)
	_badge_age_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.30, 0.98))
	vbox.add_child(_badge_age_label)

	_badge_model_label = Label.new()
	_badge_model_label.text = "1. Marble Greek"
	_badge_model_label.add_theme_font_size_override("font_size", 15)
	_badge_model_label.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92, 1.0))
	vbox.add_child(_badge_model_label)

	_badge_leg_label = Label.new()
	_badge_leg_label.text = "3RD LEG: NONE (WALK & CRAWL)"
	_badge_leg_label.add_theme_font_size_override("font_size", 12)
	_badge_leg_label.add_theme_color_override("font_color", Color(0.84, 0.88, 0.96, 0.92))
	vbox.add_child(_badge_leg_label)

	_badge_timer_label = Label.new()
	_badge_timer_label.text = "Next age in 10s"
	_badge_timer_label.add_theme_font_size_override("font_size", 11)
	_badge_timer_label.add_theme_color_override("font_color", Color(0.72, 0.74, 0.80, 0.86))
	vbox.add_child(_badge_timer_label)


func _make_menu_button(label_text: String, is_primary: bool) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 17 if is_primary else 15)
	if is_primary:
		btn.add_theme_stylebox_override("normal", _primary_normal)
		btn.add_theme_stylebox_override("hover", _primary_hover)
		btn.add_theme_stylebox_override("pressed", _primary_normal)
		btn.add_theme_color_override("font_color", Color(0.08, 0.06, 0.02, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(0.05, 0.04, 0.01, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(0.08, 0.06, 0.02, 1.0))
	else:
		btn.add_theme_stylebox_override("normal", _secondary_normal)
		btn.add_theme_stylebox_override("hover", _secondary_hover)
		btn.add_theme_stylebox_override("pressed", _primary_normal)
		btn.add_theme_color_override("font_color", Color(0.94, 0.93, 0.90, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.90, 0.52, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(0.08, 0.06, 0.02, 1.0))
	return btn


func _show_main_menu_view() -> void:
	_in_character_selector = false
	_main_menu_box.visible = true
	_char_select_box.visible = false
	_settings_box.visible = false
	if is_instance_valid(_stage) and _stage.has_method("set_manual_preview"):
		var current_age := 0
		if _stage.has_method("get_current_age_stage"):
			current_age = int(_stage.call("get_current_age_stage"))
		_stage.call("set_manual_preview", _selected_model_index, current_age, true)


func _play_ui_sfx(kind: String) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_ui"):
		am.play_ui(kind)


func _show_character_selector_view() -> void:
	_play_ui_sfx("click")
	_in_character_selector = true
	_main_menu_box.visible = false
	_char_select_box.visible = true
	_settings_box.visible = false
	if is_instance_valid(_stage) and _stage.has_method("get_current_age_stage"):
		_inspect_age_stage = int(_stage.call("get_current_age_stage"))
	if is_instance_valid(_stage) and _stage.has_method("set_manual_preview"):
		_stage.call("set_manual_preview", _selected_model_index, _inspect_age_stage, false)
	_refresh_character_selector_highlights()


func _show_settings_view() -> void:
	_play_ui_sfx("click")
	_in_character_selector = false
	_main_menu_box.visible = false
	_char_select_box.visible = false
	_settings_box.visible = true
	_sync_settings_ui()


func _on_start_game_pressed() -> void:
	_play_ui_sfx("confirm")
	start_game_requested.emit(_selected_model_index)


func _on_exit_game_pressed() -> void:
	_play_ui_sfx("click")
	get_tree().quit()


func _on_model_selected(index: int) -> void:
	_play_ui_sfx("select")
	_selected_model_index = clampi(index, 0, MODEL_LABELS.size() - 1)
	if is_instance_valid(_stage) and _stage.has_method("set_manual_preview"):
		_stage.call("set_manual_preview", _selected_model_index, _inspect_age_stage, false)
	_refresh_character_selector_highlights()


func _on_inspect_age_pressed(age_stage: int) -> void:
	_play_ui_sfx("select")
	_inspect_age_stage = clampi(age_stage, 0, 2)
	if is_instance_valid(_stage) and _stage.has_method("set_manual_preview"):
		_stage.call("set_manual_preview", _selected_model_index, _inspect_age_stage, false)
	_refresh_character_selector_highlights()


func _refresh_character_selector_highlights() -> void:
	for i in range(_model_buttons.size()):
		var btn := _model_buttons[i]
		_apply_chip_style(btn, i == _selected_model_index)
	for i in range(_age_buttons.size()):
		var abtn := _age_buttons[i]
		_apply_chip_style(abtn, i == _inspect_age_stage)
	if _char_tagline_label != null and is_instance_valid(_stage) and _stage.has_method("get_current_model_tagline"):
		_char_tagline_label.text = str(_stage.call("get_current_model_tagline"))


func _apply_chip_style(btn: Button, is_active: bool) -> void:
	if is_active:
		btn.add_theme_stylebox_override("normal", _active_chip_style)
		btn.add_theme_stylebox_override("hover", _active_chip_style)
		btn.add_theme_stylebox_override("pressed", _active_chip_style)
		btn.add_theme_color_override("font_color", Color(0.08, 0.06, 0.02, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(0.08, 0.06, 0.02, 1.0))
	else:
		btn.add_theme_stylebox_override("normal", _inactive_chip_style)
		btn.add_theme_stylebox_override("hover", _secondary_hover)
		btn.add_theme_stylebox_override("pressed", _active_chip_style)
		btn.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.90, 0.54, 1.0))


func _on_stage_preview_changed(age_stage: int, model_index: int, leg_scale: float, time_left: float) -> void:
	if not _is_open:
		return
	var age_name: String = AGE_NAMES[clampi(age_stage, 0, AGE_NAMES.size() - 1)]
	if _badge_age_label != null:
		_badge_age_label.text = "LIVE PREVIEW · %s" % age_name

	var model_name: String = MODEL_LABELS[clampi(model_index, 0, MODEL_LABELS.size() - 1)]
	if is_instance_valid(_stage) and _stage.has_method("get_current_model_name"):
		var stage_name := str(_stage.call("get_current_model_name"))
		if not stage_name.is_empty():
			model_name = stage_name
	if _badge_model_label != null:
		_badge_model_label.text = model_name

	if _badge_leg_label != null:
		if age_stage == 0:
			_badge_leg_label.text = "3RD LEG: NONE (WALK & CRAWL)"
		else:
			_badge_leg_label.text = "3RD LEG: %.2fx (RNG)" % leg_scale

	if _badge_timer_label != null:
		if _in_character_selector:
			_badge_timer_label.text = "Manual Inspection Mode"
		else:
			_badge_timer_label.text = "Next age in %ds" % maxi(1, int(ceil(time_left)))

	if _in_character_selector:
		_refresh_character_selector_highlights()


func _sync_settings_ui() -> void:
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0 and _volume_slider != null:
		var muted := AudioServer.is_bus_mute(master_idx)
		var lin := 0.0 if muted else clampf(db_to_linear(AudioServer.get_bus_volume_db(master_idx)), 0.0, 1.0)
		_volume_slider.set_value_no_signal(round(lin * 100.0))
		if _volume_value_label != null:
			_volume_value_label.text = "%d%%" % int(round(lin * 100.0))

	if _sens_slider != null:
		_sens_slider.set_value_no_signal(_mouse_sensitivity)
	if _sens_value_label != null:
		_sens_value_label.text = "%.2fx" % _mouse_sensitivity

	if _fullscreen_check != null:
		var win_mode := DisplayServer.window_get_mode()
		_fullscreen_check.set_pressed_no_signal(
			win_mode == DisplayServer.WINDOW_MODE_FULLSCREEN
			or win_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		)

	if _vsync_check != null:
		var vsync_mode := DisplayServer.window_get_vsync_mode()
		_vsync_check.set_pressed_no_signal(vsync_mode != DisplayServer.VSYNC_DISABLED)


func _on_master_volume_changed(value: float) -> void:
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		var lin := clampf(value / 100.0, 0.0, 1.0)
		AudioServer.set_bus_mute(master_idx, lin <= 0.001)
		if lin > 0.001:
			AudioServer.set_bus_volume_db(master_idx, linear_to_db(lin))
	if _volume_value_label != null:
		_volume_value_label.text = "%d%%" % int(round(value))


func _on_mouse_sensitivity_changed(value: float) -> void:
	_mouse_sensitivity = clampf(value, 0.25, 2.5)
	if _sens_value_label != null:
		_sens_value_label.text = "%.2fx" % _mouse_sensitivity
	mouse_sensitivity_changed.emit(_mouse_sensitivity)


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	_play_ui_sfx("toggle_on" if toggled_on else "toggle_off")
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _on_vsync_toggled(toggled_on: bool) -> void:
	_play_ui_sfx("toggle_on" if toggled_on else "toggle_off")
	if toggled_on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
