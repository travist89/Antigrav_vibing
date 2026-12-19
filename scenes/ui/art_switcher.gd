extends CanvasLayer

signal art_style_selected(index: int)

const ART_STYLE_COUNT: int = 11
const FPS_UPDATE_INTERVAL: float = 0.25

@onready var fps_label: Label = %FpsLabel
@onready var active_style_label: Label = %ActiveStyleLabel
@onready var toggle_button: Button = %ToggleButton
@onready var drawer_panel: PanelContainer = %DrawerPanel
@onready var buttons_grid: GridContainer = %ButtonsGrid
@onready var vibe_label: Label = %VibeLabel

var _buttons: Array[Button] = []
var _active_index: int = 0
var _drawer_open: bool = false
var _fps_timer: float = 0.0

var _active_style: StyleBoxFlat
var _inactive_style: StyleBoxFlat
var _hover_style: StyleBoxFlat
var _toggle_closed_style: StyleBoxFlat
var _toggle_open_style: StyleBoxFlat


func _ready() -> void:
	_build_button_styles()
	_buttons.clear()
	for child: Node in buttons_grid.get_children():
		if child is Button:
			var btn: Button = child as Button
			var idx: int = _buttons.size()
			btn.focus_mode = Control.FOCUS_NONE
			btn.pressed.connect(_on_style_button_pressed.bind(idx))
			_buttons.append(btn)

	if toggle_button != null:
		toggle_button.focus_mode = Control.FOCUS_NONE
		toggle_button.pressed.connect(_on_toggle_pressed)

	if drawer_panel != null:
		drawer_panel.visible = false
	_drawer_open = false

	_refresh_toggle_style()
	_refresh_button_highlights()
	_update_fps_display()


func _process(delta: float) -> void:
	_fps_timer += delta
	if _fps_timer >= FPS_UPDATE_INTERVAL:
		_fps_timer = 0.0
		_update_fps_display()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.ctrl_pressed or key_event.alt_pressed:
		return

	match key_event.keycode:
		KEY_M:
			get_viewport().set_input_as_handled()
			_toggle_drawer()
		KEY_BRACKETLEFT:
			get_viewport().set_input_as_handled()
			var prev_idx: int = (_active_index - 1 + ART_STYLE_COUNT) % ART_STYLE_COUNT
			_select_art_style(prev_idx)
		KEY_BRACKETRIGHT:
			get_viewport().set_input_as_handled()
			var next_idx: int = (_active_index + 1) % ART_STYLE_COUNT
			_select_art_style(next_idx)


func set_active_art_style(index: int, display_name: String, vibe: String) -> void:
	_active_index = clampi(index, 0, ART_STYLE_COUNT - 1)

	if not display_name.is_empty() and _active_index < _buttons.size():
		_buttons[_active_index].text = display_name

	if active_style_label != null:
		if not display_name.is_empty():
			active_style_label.text = display_name
		elif _active_index < _buttons.size():
			active_style_label.text = _buttons[_active_index].text

	if vibe_label != null:
		if not vibe.is_empty():
			vibe_label.text = vibe
		else:
			vibe_label.text = "Classic golden-hour Giza sky & sunlit desert sandstone."

	_refresh_button_highlights()


func set_art_style_catalog(names: Array[String]) -> void:
	var count: int = mini(names.size(), _buttons.size())
	for i: int in range(count):
		var label_text: String = names[i]
		if not label_text.is_empty():
			_buttons[i].text = label_text
	if active_style_label != null and _active_index < _buttons.size():
		active_style_label.text = _buttons[_active_index].text


func _update_fps_display() -> void:
	if fps_label == null:
		return
	var fps: float = Engine.get_frames_per_second()
	var fps_int: int = int(roundf(fps))
	var frame_ms: float = 1000.0 / fps if fps > 0.0 else 0.0
	fps_label.text = "FPS: %d (%.1f ms)" % [fps_int, frame_ms]

	var fps_color: Color
	if fps_int >= 120:
		fps_color = Color(0.32, 1.0, 0.48, 1.0)
	elif fps_int >= 60:
		fps_color = Color(1.0, 0.84, 0.25, 1.0)
	else:
		fps_color = Color(1.0, 0.34, 0.28, 1.0)
	fps_label.add_theme_color_override("font_color", fps_color)


func _on_toggle_pressed() -> void:
	_toggle_drawer()


func _toggle_drawer() -> void:
	_drawer_open = not _drawer_open
	if drawer_panel != null:
		drawer_panel.visible = _drawer_open
	_refresh_toggle_style()


func _on_style_button_pressed(index: int) -> void:
	_select_art_style(index)


func _select_art_style(index: int) -> void:
	_active_index = clampi(index, 0, ART_STYLE_COUNT - 1)
	if active_style_label != null and _active_index < _buttons.size():
		active_style_label.text = _buttons[_active_index].text
	_refresh_button_highlights()
	art_style_selected.emit(_active_index)


func _build_button_styles() -> void:
	_active_style = StyleBoxFlat.new()
	_active_style.bg_color = Color(0.90, 0.68, 0.18, 0.95)
	_active_style.border_color = Color(1.0, 0.92, 0.52, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(5)
	_active_style.content_margin_left = 8.0
	_active_style.content_margin_right = 8.0
	_active_style.content_margin_top = 4.0
	_active_style.content_margin_bottom = 4.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.12, 0.13, 0.18, 0.86)
	_inactive_style.border_color = Color(0.36, 0.34, 0.42, 0.65)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(5)
	_inactive_style.content_margin_left = 8.0
	_inactive_style.content_margin_right = 8.0
	_inactive_style.content_margin_top = 4.0
	_inactive_style.content_margin_bottom = 4.0

	_hover_style = StyleBoxFlat.new()
	_hover_style.bg_color = Color(0.24, 0.22, 0.30, 0.92)
	_hover_style.border_color = Color(0.96, 0.80, 0.34, 0.92)
	_hover_style.set_border_width_all(1)
	_hover_style.set_corner_radius_all(5)
	_hover_style.content_margin_left = 8.0
	_hover_style.content_margin_right = 8.0
	_hover_style.content_margin_top = 4.0
	_hover_style.content_margin_bottom = 4.0

	_toggle_closed_style = StyleBoxFlat.new()
	_toggle_closed_style.bg_color = Color(0.18, 0.16, 0.22, 0.92)
	_toggle_closed_style.border_color = Color(0.90, 0.72, 0.28, 0.85)
	_toggle_closed_style.set_border_width_all(1)
	_toggle_closed_style.set_corner_radius_all(10)
	_toggle_closed_style.content_margin_left = 10.0
	_toggle_closed_style.content_margin_right = 10.0
	_toggle_closed_style.content_margin_top = 3.0
	_toggle_closed_style.content_margin_bottom = 3.0

	_toggle_open_style = StyleBoxFlat.new()
	_toggle_open_style.bg_color = Color(0.90, 0.68, 0.18, 0.96)
	_toggle_open_style.border_color = Color(1.0, 0.92, 0.52, 1.0)
	_toggle_open_style.set_border_width_all(1)
	_toggle_open_style.set_corner_radius_all(10)
	_toggle_open_style.content_margin_left = 10.0
	_toggle_open_style.content_margin_right = 10.0
	_toggle_open_style.content_margin_top = 3.0
	_toggle_open_style.content_margin_bottom = 3.0


func _refresh_toggle_style() -> void:
	if toggle_button == null:
		return
	if _drawer_open:
		toggle_button.add_theme_stylebox_override("normal", _toggle_open_style)
		toggle_button.add_theme_stylebox_override("hover", _toggle_open_style)
		toggle_button.add_theme_stylebox_override("pressed", _toggle_open_style)
		toggle_button.add_theme_color_override("font_color", Color(0.06, 0.05, 0.02, 1.0))
		toggle_button.add_theme_color_override("font_hover_color", Color(0.06, 0.05, 0.02, 1.0))
	else:
		toggle_button.add_theme_stylebox_override("normal", _toggle_closed_style)
		toggle_button.add_theme_stylebox_override("hover", _hover_style)
		toggle_button.add_theme_stylebox_override("pressed", _toggle_open_style)
		toggle_button.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45, 1.0))
		toggle_button.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.70, 1.0))


func _refresh_button_highlights() -> void:
	for i: int in range(_buttons.size()):
		var btn: Button = _buttons[i]
		var is_active: bool = (i == _active_index)
		if is_active:
			btn.add_theme_stylebox_override("normal", _active_style)
			btn.add_theme_stylebox_override("hover", _active_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.07, 0.05, 0.02, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.07, 0.05, 0.02, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", _inactive_style)
			btn.add_theme_stylebox_override("hover", _hover_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.65, 1.0))
