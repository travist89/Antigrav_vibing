extends CanvasLayer

## Dedicated ESC Pause Menu overlay for Broken Leg Sisyphus.
## Runs with PROCESS_MODE_ALWAYS so it remains interactive while SceneTree is paused.

signal pause_opened
signal resume_requested
signal restart_requested
signal open_debug_requested
signal title_screen_requested

const COL_BG_DIM: Color = Color(0.03, 0.04, 0.07, 0.62)
const COL_ACCENT: Color = Color(0.56, 0.94, 1.0, 1.0)
const COL_GOLD: Color = Color(1.0, 0.84, 0.34, 1.0)
const COL_TEXT_BRIGHT: Color = Color(0.96, 0.98, 1.0, 1.0)
const COL_TEXT_NORMAL: Color = Color(0.86, 0.90, 0.95, 1.0)
const COL_TEXT_MUTED: Color = Color(0.64, 0.70, 0.80, 1.0)
const COL_TEXT_DARK: Color = Color(0.05, 0.08, 0.11, 1.0)

const CONTROLS_REFERENCE: Array[Array] = [
	["WASD", "Move / Crawl"],
	["SPACE", "Vault / Leap"],
	["SHIFT", "Sprint"],
	["Q / E", "Roll"],
	["LMB", "Swing / Flick 3rd Leg"],
	["RMB", "Grab / Crawl"],
	["MMB / ALT", "Orbit Camera"],
	["~ (Tilde)", "Debug & Tuning Console"],
	["PgUp / PgDn", "Switch Levels"],
]

const AUDIO_BUS_DEFS: Array[Dictionary] = [
	{"bus": "Master", "label": "Master"},
	{"bus": "Music", "label": "Music"},
	{"bus": "SFX", "label": "SFX"},
	{"bus": "Voice", "label": "Voice"},
]

var can_pause_callback: Callable = Callable()

var _is_open: bool = false
var _current_level_name: String = "Sisyphus Hill"

var _backdrop: ColorRect = null
var _subtitle_label: Label = null
var _controls_btn: Button = null
var _controls_panel: PanelContainer = null
var _audio_btn: Button = null
var _audio_panel: PanelContainer = null
var _mute_check: CheckButton = null
var _bus_sliders: Dictionary = {} # bus_name -> {"slider": HSlider, "label": Label}

var _card_style: StyleBoxFlat = null
var _subpanel_style: StyleBoxFlat = null
var _primary_normal: StyleBoxFlat = null
var _primary_hover: StyleBoxFlat = null
var _btn_normal: StyleBoxFlat = null
var _btn_hover: StyleBoxFlat = null
var _btn_active: StyleBoxFlat = null
var _danger_normal: StyleBoxFlat = null
var _danger_hover: StyleBoxFlat = null


func _ready() -> void:
	name = "PauseMenu"
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_styles()
	_build_ui()
	visible = false


func set_can_pause_callback(cb: Callable) -> void:
	can_pause_callback = cb


func set_level_name(level_name: String) -> void:
	var trimmed: String = level_name.strip_edges()
	_current_level_name = trimmed if not trimmed.is_empty() else "Sisyphus Hill"
	if _subtitle_label != null:
		_subtitle_label.text = _current_level_name


func is_pause_open() -> bool:
	return _is_open


func open_pause_menu() -> void:
	if _is_open:
		return
	if not _can_open_pause():
		return
	_is_open = true
	visible = true
	_collapse_subpanels()
	_sync_audio_controls()
	if _subtitle_label != null:
		_subtitle_label.text = _current_level_name
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_play_ui("open")
	pause_opened.emit()


func close_pause_menu(play_sfx: bool = true, emit_resume: bool = true) -> void:
	if not _is_open:
		return
	_is_open = false
	visible = false
	_collapse_subpanels()
	get_tree().paused = false
	if play_sfx:
		_play_ui("close")
	if emit_resume:
		resume_requested.emit()


func _can_open_pause() -> bool:
	if can_pause_callback.is_valid():
		return bool(can_pause_callback.call())
	var parent_node: Node = get_parent()
	if parent_node != null and parent_node.has_method("can_open_pause_menu"):
		return bool(parent_node.call("can_open_pause_menu"))
	return true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and not ke.ctrl_pressed and not ke.alt_pressed:
			if ke.keycode == KEY_ESCAPE:
				if _is_open:
					close_pause_menu(true, true)
					get_viewport().set_input_as_handled()
				elif _can_open_pause():
					open_pause_menu()
					get_viewport().set_input_as_handled()
			elif _is_open and ke.keycode == KEY_R:
				_on_restart_pressed()
				get_viewport().set_input_as_handled()


func _build_styles() -> void:
	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color(0.06, 0.08, 0.12, 0.94)
	_card_style.border_color = Color(0.32, 0.78, 0.90, 0.78)
	_card_style.set_border_width_all(2)
	_card_style.set_corner_radius_all(14)
	_card_style.content_margin_left = 24.0
	_card_style.content_margin_right = 24.0
	_card_style.content_margin_top = 22.0
	_card_style.content_margin_bottom = 22.0
	_card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	_card_style.shadow_size = 24

	_subpanel_style = StyleBoxFlat.new()
	_subpanel_style.bg_color = Color(0.09, 0.11, 0.16, 0.92)
	_subpanel_style.border_color = Color(0.28, 0.42, 0.54, 0.65)
	_subpanel_style.set_border_width_all(1)
	_subpanel_style.set_corner_radius_all(9)
	_subpanel_style.content_margin_left = 14.0
	_subpanel_style.content_margin_right = 14.0
	_subpanel_style.content_margin_top = 10.0
	_subpanel_style.content_margin_bottom = 10.0

	_primary_normal = StyleBoxFlat.new()
	_primary_normal.bg_color = Color(0.22, 0.78, 0.88, 0.96)
	_primary_normal.border_color = Color(0.68, 0.98, 1.0, 1.0)
	_primary_normal.set_border_width_all(2)
	_primary_normal.set_corner_radius_all(8)
	_primary_normal.content_margin_left = 14.0
	_primary_normal.content_margin_right = 14.0
	_primary_normal.content_margin_top = 10.0
	_primary_normal.content_margin_bottom = 10.0

	_primary_hover = _primary_normal.duplicate() as StyleBoxFlat
	_primary_hover.bg_color = Color(0.32, 0.88, 0.98, 1.0)

	_btn_normal = StyleBoxFlat.new()
	_btn_normal.bg_color = Color(0.13, 0.16, 0.23, 0.92)
	_btn_normal.border_color = Color(0.30, 0.38, 0.50, 0.72)
	_btn_normal.set_border_width_all(1)
	_btn_normal.set_corner_radius_all(8)
	_btn_normal.content_margin_left = 14.0
	_btn_normal.content_margin_right = 14.0
	_btn_normal.content_margin_top = 9.0
	_btn_normal.content_margin_bottom = 9.0

	_btn_hover = _btn_normal.duplicate() as StyleBoxFlat
	_btn_hover.bg_color = Color(0.19, 0.26, 0.36, 0.96)
	_btn_hover.border_color = Color(0.52, 0.88, 0.98, 0.92)

	_btn_active = _btn_normal.duplicate() as StyleBoxFlat
	_btn_active.bg_color = Color(0.16, 0.34, 0.44, 0.96)
	_btn_active.border_color = Color(0.56, 0.94, 1.0, 0.96)

	_danger_normal = StyleBoxFlat.new()
	_danger_normal.bg_color = Color(0.24, 0.10, 0.12, 0.90)
	_danger_normal.border_color = Color(0.72, 0.28, 0.32, 0.72)
	_danger_normal.set_border_width_all(1)
	_danger_normal.set_corner_radius_all(8)
	_danger_normal.content_margin_left = 14.0
	_danger_normal.content_margin_right = 14.0
	_danger_normal.content_margin_top = 9.0
	_danger_normal.content_margin_bottom = 9.0

	_danger_hover = _danger_normal.duplicate() as StyleBoxFlat
	_danger_hover.bg_color = Color(0.38, 0.14, 0.16, 0.98)
	_danger_hover.border_color = Color(0.98, 0.44, 0.46, 0.95)


func _build_ui() -> void:
	# Full-screen dimmed backdrop that blocks game clicks while paused
	_backdrop = ColorRect.new()
	_backdrop.name = "PauseBackdrop"
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = COL_BG_DIM
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.add_child(center)

	var card := PanelContainer.new()
	card.name = "PauseCard"
	card.custom_minimum_size = Vector2(420.0, 0.0)
	card.add_theme_stylebox_override("panel", _card_style)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	card.add_child(vbox)

	# Title + Level Subtitle
	var title_lbl := Label.new()
	title_lbl.text = "PAUSED"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 30)
	title_lbl.add_theme_color_override("font_color", COL_TEXT_BRIGHT)
	vbox.add_child(title_lbl)

	_subtitle_label = Label.new()
	_subtitle_label.text = _current_level_name
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", 13)
	_subtitle_label.add_theme_color_override("font_color", COL_GOLD)
	vbox.add_child(_subtitle_label)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.32, 0.76, 0.88, 0.35)
	vbox.add_child(divider)

	# 1. Resume [ESC]
	var resume_btn: Button = _make_button("Resume [ESC]", "primary")
	resume_btn.pressed.connect(_on_resume_pressed)
	vbox.add_child(resume_btn)

	# 2. Restart Level / Respawn [R]
	var restart_btn: Button = _make_button("Restart Level / Respawn [R]", "normal")
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)

	# 3. Controls (inline collapsible quick-reference)
	_controls_btn = _make_button("Controls", "normal")
	_controls_btn.pressed.connect(_on_toggle_controls)
	vbox.add_child(_controls_btn)

	_controls_panel = _build_controls_subpanel()
	_controls_panel.visible = false
	vbox.add_child(_controls_panel)

	# 4. Audio Volumes (inline collapsible mixer)
	_audio_btn = _make_button("Audio Volumes", "normal")
	_audio_btn.pressed.connect(_on_toggle_audio)
	vbox.add_child(_audio_btn)

	_audio_panel = _build_audio_subpanel()
	_audio_panel.visible = false
	vbox.add_child(_audio_panel)

	# 5. Debug Console [~]
	var debug_btn: Button = _make_button("Debug Console [~]", "normal")
	debug_btn.pressed.connect(_on_open_debug_pressed)
	vbox.add_child(debug_btn)

	# 6. Title Screen
	var title_btn: Button = _make_button("Title Screen", "normal")
	title_btn.pressed.connect(_on_title_screen_pressed)
	vbox.add_child(title_btn)

	# 7. Quit Game
	var quit_btn: Button = _make_button("Quit Game", "danger")
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)


func _build_controls_subpanel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _subpanel_style)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 4)
	panel.add_child(grid)

	for pair: Array in CONTROLS_REFERENCE:
		var key_lbl := Label.new()
		key_lbl.text = str(pair[0])
		key_lbl.add_theme_font_size_override("font_size", 12)
		key_lbl.add_theme_color_override("font_color", COL_ACCENT)
		grid.add_child(key_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(pair[1])
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", COL_TEXT_NORMAL)
		grid.add_child(desc_lbl)

	return panel


func _build_audio_subpanel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _subpanel_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	_bus_sliders.clear()
	for bdef: Dictionary in AUDIO_BUS_DEFS:
		var bus_name: String = str(bdef["bus"])
		var label_title: String = str(bdef["label"])

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		vbox.add_child(row)

		var name_lbl := Label.new()
		name_lbl.text = label_title
		name_lbl.custom_minimum_size = Vector2(56.0, 0.0)
		name_lbl.add_theme_font_size_override("font_size", 12)
		name_lbl.add_theme_color_override("font_color", COL_TEXT_NORMAL)
		row.add_child(name_lbl)

		var slider := HSlider.new()
		slider.min_value = -36.0
		slider.max_value = 6.0
		slider.step = 1.0
		slider.value = 0.0
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.focus_mode = Control.FOCUS_NONE
		row.add_child(slider)

		var val_lbl := Label.new()
		val_lbl.text = "+0 dB"
		val_lbl.custom_minimum_size = Vector2(52.0, 0.0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.add_theme_font_size_override("font_size", 12)
		val_lbl.add_theme_color_override("font_color", COL_ACCENT)
		row.add_child(val_lbl)

		var captured_bus: String = bus_name
		var captured_val_lbl: Label = val_lbl
		slider.value_changed.connect(func(db: float) -> void:
			_apply_bus_volume_db(captured_bus, db)
			captured_val_lbl.text = "%+.0f dB" % db
		)
		_bus_sliders[bus_name] = {
			"slider": slider,
			"label": val_lbl,
		}

	_mute_check = CheckButton.new()
	_mute_check.text = "Mute All Audio [V]"
	_mute_check.focus_mode = Control.FOCUS_NONE
	_mute_check.add_theme_font_size_override("font_size", 12)
	_mute_check.toggled.connect(_on_mute_toggled)
	vbox.add_child(_mute_check)

	return panel


func _make_button(label_text: String, style_kind: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 15 if style_kind == "primary" else 14)
	_apply_button_style(btn, style_kind)
	return btn


func _apply_button_style(btn: Button, style_kind: String) -> void:
	match style_kind:
		"primary":
			btn.add_theme_stylebox_override("normal", _primary_normal)
			btn.add_theme_stylebox_override("hover", _primary_hover)
			btn.add_theme_stylebox_override("pressed", _primary_normal)
			btn.add_theme_color_override("font_color", COL_TEXT_DARK)
			btn.add_theme_color_override("font_hover_color", COL_TEXT_DARK)
			btn.add_theme_color_override("font_pressed_color", COL_TEXT_DARK)
		"active":
			btn.add_theme_stylebox_override("normal", _btn_active)
			btn.add_theme_stylebox_override("hover", _btn_hover)
			btn.add_theme_stylebox_override("pressed", _btn_active)
			btn.add_theme_color_override("font_color", COL_ACCENT)
			btn.add_theme_color_override("font_hover_color", COL_TEXT_BRIGHT)
			btn.add_theme_color_override("font_pressed_color", COL_ACCENT)
		"danger":
			btn.add_theme_stylebox_override("normal", _danger_normal)
			btn.add_theme_stylebox_override("hover", _danger_hover)
			btn.add_theme_stylebox_override("pressed", _danger_normal)
			btn.add_theme_color_override("font_color", Color(1.0, 0.84, 0.84, 1.0))
			btn.add_theme_color_override("font_hover_color", COL_TEXT_BRIGHT)
			btn.add_theme_color_override("font_pressed_color", COL_TEXT_BRIGHT)
		_:
			btn.add_theme_stylebox_override("normal", _btn_normal)
			btn.add_theme_stylebox_override("hover", _btn_hover)
			btn.add_theme_stylebox_override("pressed", _btn_active)
			btn.add_theme_color_override("font_color", COL_TEXT_BRIGHT)
			btn.add_theme_color_override("font_hover_color", COL_TEXT_BRIGHT)
			btn.add_theme_color_override("font_pressed_color", COL_ACCENT)


func _collapse_subpanels() -> void:
	if _controls_panel != null:
		_controls_panel.visible = false
	if _audio_panel != null:
		_audio_panel.visible = false
	if _controls_btn != null:
		_apply_button_style(_controls_btn, "normal")
	if _audio_btn != null:
		_apply_button_style(_audio_btn, "normal")


func _sync_audio_controls() -> void:
	for bus_name: String in _bus_sliders.keys():
		var entry: Dictionary = _bus_sliders[bus_name] as Dictionary
		var slider: HSlider = entry["slider"] as HSlider
		var val_lbl: Label = entry["label"] as Label
		var bus_idx: int = AudioServer.get_bus_index(bus_name)
		if bus_idx >= 0:
			var db: float = clampf(AudioServer.get_bus_volume_db(bus_idx), -36.0, 6.0)
			slider.editable = true
			slider.set_value_no_signal(db)
			val_lbl.text = "%+.0f dB" % db
		else:
			slider.editable = false
			slider.set_value_no_signal(0.0)
			val_lbl.text = "N/A"

	if _mute_check != null:
		var master_idx: int = AudioServer.get_bus_index("Master")
		var is_muted: bool = master_idx >= 0 and AudioServer.is_bus_mute(master_idx)
		_mute_check.set_pressed_no_signal(is_muted)


func _apply_bus_volume_db(bus_name: String, db: float) -> void:
	var clamped: float = clampf(db, -36.0, 6.0)
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("set_bus_volume_db"):
		am.set_bus_volume_db(bus_name, clamped)
	else:
		var bus_idx: int = AudioServer.get_bus_index(bus_name)
		if bus_idx >= 0:
			AudioServer.set_bus_volume_db(bus_idx, clamped)


func _on_mute_toggled(on: bool) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("is_muted") and am.has_method("toggle_mute"):
		if bool(am.is_muted()) != on:
			am.toggle_mute()
	else:
		var master_idx: int = AudioServer.get_bus_index("Master")
		if master_idx >= 0:
			AudioServer.set_bus_mute(master_idx, on)
	if not on:
		_play_ui("toggle_off")


func _on_resume_pressed() -> void:
	close_pause_menu(true, true)


func _on_restart_pressed() -> void:
	_play_ui("confirm")
	close_pause_menu(false, false)
	restart_requested.emit()


func _on_toggle_controls() -> void:
	if _controls_panel == null:
		return
	var show_now: bool = not _controls_panel.visible
	_play_ui("toggle_on" if show_now else "toggle_off")
	_controls_panel.visible = show_now
	if _controls_btn != null:
		_apply_button_style(_controls_btn, "active" if show_now else "normal")
	if show_now and _audio_panel != null and _audio_panel.visible:
		_audio_panel.visible = false
		if _audio_btn != null:
			_apply_button_style(_audio_btn, "normal")


func _on_toggle_audio() -> void:
	if _audio_panel == null:
		return
	var show_now: bool = not _audio_panel.visible
	_play_ui("toggle_on" if show_now else "toggle_off")
	if show_now:
		_sync_audio_controls()
	_audio_panel.visible = show_now
	if _audio_btn != null:
		_apply_button_style(_audio_btn, "active" if show_now else "normal")
	if show_now and _controls_panel != null and _controls_panel.visible:
		_controls_panel.visible = false
		if _controls_btn != null:
			_apply_button_style(_controls_btn, "normal")


func _on_open_debug_pressed() -> void:
	_play_ui("click")
	close_pause_menu(false, false)
	open_debug_requested.emit()


func _on_title_screen_pressed() -> void:
	_play_ui("back")
	close_pause_menu(false, false)
	title_screen_requested.emit()


func _on_quit_pressed() -> void:
	_play_ui("click")
	get_tree().paused = false
	get_tree().quit()


func _play_ui(kind: String = "click") -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_ui"):
		am.play_ui(kind)
