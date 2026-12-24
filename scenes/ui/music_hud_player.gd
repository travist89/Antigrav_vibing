extends CanvasLayer

## Sleek, compact in-game HUD Media Player for Broken Leg Sisyphus.
## Anchored in the bottom-right corner so it never overlaps existing HUD widgets.
## All interactive controls use FOCUS_NONE so WASD / SPACE never trigger buttons.

const CARD_BG_COLOR := Color(0.07, 0.08, 0.11, 0.84)
const CARD_BORDER_COLOR := Color(0.92, 0.76, 0.36, 0.72)
const BTN_BG_NORMAL := Color(0.15, 0.17, 0.23, 0.92)
const BTN_BG_HOVER := Color(0.24, 0.27, 0.36, 0.96)
const BTN_BG_PRESSED := Color(0.34, 0.29, 0.16, 0.98)

var _panel: PanelContainer = null
var _title_label: Label = null
var _counter_label: Label = null
var _prev_btn: Button = null
var _play_pause_btn: Button = null
var _next_btn: Button = null
var _vol_slider: HSlider = null
var _updating_slider: bool = false


func _ready() -> void:
	layer = 8
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_connect_audio_manager()


func _get_audio_manager() -> Node:
	var parent_node := get_parent()
	if parent_node != null and parent_node.has_method("music_toggle_pause"):
		return parent_node
	return get_node_or_null("/root/AudioManager")


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "MusicPlayerCard"
	_panel.anchor_left = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -286.0
	_panel.offset_top = -90.0
	_panel.offset_right = -14.0
	_panel.offset_bottom = -14.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.custom_minimum_size = Vector2(272.0, 74.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var card_style := StyleBoxFlat.new()
	card_style.bg_color = CARD_BG_COLOR
	card_style.border_color = CARD_BORDER_COLOR
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(12)
	card_style.content_margin_left = 12.0
	card_style.content_margin_right = 12.0
	card_style.content_margin_top = 8.0
	card_style.content_margin_bottom = 8.0
	card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	card_style.shadow_size = 6
	_panel.add_theme_stylebox_override("panel", card_style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.add_child(vbox)

	# --- Top Row: Track Title + Counter ---
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(top_row)

	_title_label = Label.new()
	_title_label.text = "♪ Loading Soundtrack..."
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_label.add_theme_font_size_override("font_size", 12)
	_title_label.add_theme_color_override("font_color", Color(0.97, 0.92, 0.78, 1.0))
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(_title_label)

	_counter_label = Label.new()
	_counter_label.text = "1/6"
	_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_counter_label.add_theme_font_size_override("font_size", 11)
	_counter_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.84, 0.90))
	_counter_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(_counter_label)

	# --- Bottom Row: Prev / Play-Pause / Next + Vol Slider ---
	var controls_row := HBoxContainer.new()
	controls_row.add_theme_constant_override("separation", 6)
	controls_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	controls_row.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(controls_row)

	_prev_btn = _make_compact_button("◀", "Previous Track", Vector2(30.0, 26.0))
	_prev_btn.pressed.connect(_on_prev_pressed)
	controls_row.add_child(_prev_btn)

	_play_pause_btn = _make_compact_button("⏸", "Pause / Play Music", Vector2(34.0, 26.0))
	_play_pause_btn.pressed.connect(_on_play_pause_pressed)
	controls_row.add_child(_play_pause_btn)

	_next_btn = _make_compact_button("▶▶", "Next Track", Vector2(34.0, 26.0))
	_next_btn.pressed.connect(_on_next_pressed)
	controls_row.add_child(_next_btn)

	var vol_label := Label.new()
	vol_label.text = "Vol"
	vol_label.add_theme_font_size_override("font_size", 11)
	vol_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.86, 0.92))
	vol_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_row.add_child(vol_label)

	_vol_slider = HSlider.new()
	_vol_slider.min_value = 0.0
	_vol_slider.max_value = 100.0
	_vol_slider.step = 1.0
	_vol_slider.value = 72.0
	_vol_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vol_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vol_slider.custom_minimum_size = Vector2(72.0, 20.0)
	_vol_slider.focus_mode = Control.FOCUS_NONE
	_vol_slider.tooltip_text = "Music Volume"
	_vol_slider.value_changed.connect(_on_volume_changed)
	controls_row.add_child(_vol_slider)


func _make_compact_button(label_text: String, tip: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.tooltip_text = tip
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.62, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.88, 0.42, 1.0))

	var sb_normal := StyleBoxFlat.new()
	sb_normal.bg_color = BTN_BG_NORMAL
	sb_normal.set_corner_radius_all(6)
	sb_normal.content_margin_left = 4.0
	sb_normal.content_margin_right = 4.0
	sb_normal.content_margin_top = 2.0
	sb_normal.content_margin_bottom = 2.0

	var sb_hover := sb_normal.duplicate() as StyleBoxFlat
	sb_hover.bg_color = BTN_BG_HOVER

	var sb_pressed := sb_normal.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = BTN_BG_PRESSED

	btn.add_theme_stylebox_override("normal", sb_normal)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return btn


func _connect_audio_manager() -> void:
	var am := _get_audio_manager()
	if am == null:
		return
	if am.has_signal("music_state_changed") and not am.is_connected("music_state_changed", _on_music_state_changed):
		am.connect("music_state_changed", _on_music_state_changed)

	if am.has_method("get_music_volume_linear"):
		var vol_lin := float(am.call("get_music_volume_linear"))
		_updating_slider = true
		_vol_slider.value = roundf(clampf(vol_lin, 0.0, 1.0) * 100.0)
		_updating_slider = false

	if am.has_method("get_music_state"):
		var state: Dictionary = am.call("get_music_state")
		_on_music_state_changed(
			str(state.get("title", "Soundtrack")),
			str(state.get("composer", "")),
			bool(state.get("is_paused", false)),
			int(state.get("track_idx", 0)),
			int(state.get("track_count", 6))
		)


func _on_music_state_changed(title: String, composer: String, is_paused: bool, track_idx: int, track_count: int) -> void:
	if _title_label != null:
		var clean_title := title.strip_edges()
		if clean_title.is_empty():
			clean_title = "Soundtrack"
		_title_label.text = "♪ %s" % clean_title
		if not composer.strip_edges().is_empty():
			_title_label.tooltip_text = "%s — %s (CC0)" % [clean_title, composer.strip_edges()]
		else:
			_title_label.tooltip_text = clean_title

	if _counter_label != null:
		var shown_idx := clampi(track_idx + 1, 1, maxi(1, track_count))
		_counter_label.text = "%d/%d" % [shown_idx, maxi(1, track_count)]

	if _play_pause_btn != null:
		_play_pause_btn.text = "▶" if is_paused else "⏸"


func _on_prev_pressed() -> void:
	var am := _get_audio_manager()
	if am != null:
		if am.has_method("play_ui"):
			am.call("play_ui", "click")
		if am.has_method("music_prev_track"):
			am.call("music_prev_track")


func _on_play_pause_pressed() -> void:
	var am := _get_audio_manager()
	if am != null:
		if am.has_method("play_ui"):
			am.call("play_ui", "click")
		if am.has_method("music_toggle_pause"):
			am.call("music_toggle_pause")


func _on_next_pressed() -> void:
	var am := _get_audio_manager()
	if am != null:
		if am.has_method("play_ui"):
			am.call("play_ui", "click")
		if am.has_method("music_next_track"):
			am.call("music_next_track")


func _on_volume_changed(val: float) -> void:
	if _updating_slider:
		return
	var am := _get_audio_manager()
	if am != null and am.has_method("set_music_volume_linear"):
		am.call("set_music_volume_linear", clampf(val / 100.0, 0.0, 1.0))
