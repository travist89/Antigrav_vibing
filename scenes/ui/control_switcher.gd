extends CanvasLayer

signal scheme_selected(index: int)

const SCHEME_COUNT: int = 10
const DEFAULT_SCHEME_INDEX: int = 3

const F_KEY_INDICES: Dictionary = {
	KEY_F1: 0,
	KEY_F2: 1,
	KEY_F3: 2,
	KEY_F4: 3,
	KEY_F5: 4,
	KEY_F6: 5,
	KEY_F7: 6,
	KEY_F8: 7,
	KEY_F9: 8,
	KEY_F10: 9,
}

@onready var active_label: Label = %ActiveLabel
@onready var buttons_box: GridContainer = %ButtonsBox

var _buttons: Array[Button] = []
var _active_index: int = DEFAULT_SCHEME_INDEX
var _active_style: StyleBoxFlat
var _inactive_style: StyleBoxFlat
var _hover_style: StyleBoxFlat


func _ready() -> void:
	_build_button_styles()
	_buttons.clear()
	for child: Node in buttons_box.get_children():
		if child is Button:
			var btn: Button = child as Button
			var idx: int = _buttons.size()
			btn.focus_mode = Control.FOCUS_NONE
			btn.pressed.connect(_on_button_pressed.bind(idx))
			_buttons.append(btn)
	if active_label != null:
		active_label.text = "Active: F%d" % (_active_index + 1)
	_refresh_button_highlights()


func _unhandled_input(event: InputEvent) -> void:
	# Never hijack F-keys (F7/F8/F9 cutscenes/title) while the legacy floating switcher is hidden!
	if not visible:
		return
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if not F_KEY_INDICES.has(key_event.keycode):
		return

	var target_index: int = int(F_KEY_INDICES[key_event.keycode])
	if target_index >= 0 and target_index < SCHEME_COUNT:
		get_viewport().set_input_as_handled()
		_select_scheme(target_index)


func set_active_scheme(index: int, display_name: String) -> void:
	_active_index = clampi(index, 0, SCHEME_COUNT - 1)
	if active_label != null:
		if display_name.is_empty():
			active_label.text = "Active: F%d" % (_active_index + 1)
		else:
			active_label.text = "Active: %s" % display_name
	_refresh_button_highlights()


func _on_button_pressed(index: int) -> void:
	_select_scheme(index)


func _select_scheme(index: int) -> void:
	_active_index = clampi(index, 0, SCHEME_COUNT - 1)
	_refresh_button_highlights()
	scheme_selected.emit(_active_index)


func _build_button_styles() -> void:
	_active_style = StyleBoxFlat.new()
	_active_style.bg_color = Color(0.12, 0.84, 0.88, 0.96)
	_active_style.border_color = Color(0.58, 1.0, 0.98, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(4)
	_active_style.content_margin_left = 7.0
	_active_style.content_margin_right = 7.0
	_active_style.content_margin_top = 3.0
	_active_style.content_margin_bottom = 3.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.1, 0.14, 0.18, 0.85)
	_inactive_style.border_color = Color(0.24, 0.4, 0.46, 0.65)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(4)
	_inactive_style.content_margin_left = 7.0
	_inactive_style.content_margin_right = 7.0
	_inactive_style.content_margin_top = 3.0
	_inactive_style.content_margin_bottom = 3.0

	_hover_style = StyleBoxFlat.new()
	_hover_style.bg_color = Color(0.15, 0.3, 0.36, 0.92)
	_hover_style.border_color = Color(0.32, 0.95, 0.94, 0.92)
	_hover_style.set_border_width_all(1)
	_hover_style.set_corner_radius_all(4)
	_hover_style.content_margin_left = 7.0
	_hover_style.content_margin_right = 7.0
	_hover_style.content_margin_top = 3.0
	_hover_style.content_margin_bottom = 3.0


func _refresh_button_highlights() -> void:
	for i: int in range(_buttons.size()):
		var btn: Button = _buttons[i]
		var is_active: bool = (i == _active_index)
		if is_active:
			btn.add_theme_stylebox_override("normal", _active_style)
			btn.add_theme_stylebox_override("hover", _active_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.02, 0.07, 0.09, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.02, 0.07, 0.09, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", _inactive_style)
			btn.add_theme_stylebox_override("hover", _hover_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.86, 0.95, 0.97, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.42, 0.98, 0.96, 1.0))
