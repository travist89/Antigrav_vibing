extends CanvasLayer

signal scheme_selected(index: int)

const SCHEME_COUNT: int = 4

@onready var active_label: Label = %ActiveLabel
@onready var buttons_box: VBoxContainer = %ButtonsBox

var _buttons: Array[Button] = []
var _active_index: int = 0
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
	_refresh_button_highlights()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var target_index: int = -1
	match key_event.keycode:
		KEY_F1:
			target_index = 0
		KEY_F2:
			target_index = 1
		KEY_F3:
			target_index = 2
		KEY_F4:
			target_index = 3

	if target_index >= 0 and target_index < SCHEME_COUNT:
		get_viewport().set_input_as_handled()
		_select_scheme(target_index)


func set_active_scheme(index: int, display_name: String) -> void:
	_active_index = clampi(index, 0, SCHEME_COUNT - 1)
	if active_label != null:
		if display_name.is_empty():
			active_label.text = "Active: Scheme %d" % (_active_index + 1)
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
	_active_style.bg_color = Color(0.12, 0.78, 0.82, 0.94)
	_active_style.border_color = Color(0.55, 1.0, 0.98, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(5)
	_active_style.content_margin_left = 10.0
	_active_style.content_margin_right = 10.0
	_active_style.content_margin_top = 4.0
	_active_style.content_margin_bottom = 4.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.11, 0.15, 0.19, 0.84)
	_inactive_style.border_color = Color(0.28, 0.42, 0.48, 0.65)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(5)
	_inactive_style.content_margin_left = 10.0
	_inactive_style.content_margin_right = 10.0
	_inactive_style.content_margin_top = 4.0
	_inactive_style.content_margin_bottom = 4.0

	_hover_style = StyleBoxFlat.new()
	_hover_style.bg_color = Color(0.16, 0.28, 0.34, 0.92)
	_hover_style.border_color = Color(0.3, 0.92, 0.9, 0.9)
	_hover_style.set_border_width_all(1)
	_hover_style.set_corner_radius_all(5)
	_hover_style.content_margin_left = 10.0
	_hover_style.content_margin_right = 10.0
	_hover_style.content_margin_top = 4.0
	_hover_style.content_margin_bottom = 4.0


func _refresh_button_highlights() -> void:
	for i: int in range(_buttons.size()):
		var btn: Button = _buttons[i]
		var is_active: bool = (i == _active_index)
		if is_active:
			btn.add_theme_stylebox_override("normal", _active_style)
			btn.add_theme_stylebox_override("hover", _active_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.03, 0.08, 0.1, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.03, 0.08, 0.1, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", _inactive_style)
			btn.add_theme_stylebox_override("hover", _hover_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.86, 0.94, 0.96, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.45, 0.98, 0.96, 1.0))
