extends CanvasLayer

signal prototype_selected(index: int)

const PROTOTYPE_COUNT := 6

@onready var tagline_label: Label = %TaglineLabel
@onready var buttons_box: VBoxContainer = %ButtonsBox

var _buttons: Array[Button] = []
var _active_index: int = 0
var _active_style: StyleBoxFlat
var _inactive_style: StyleBoxFlat
var _hover_style: StyleBoxFlat


func _ready() -> void:
	_build_button_styles()
	_buttons.clear()
	for child in buttons_box.get_children():
		if child is Button:
			var btn := child as Button
			var idx := _buttons.size()
			btn.focus_mode = Control.FOCUS_NONE
			btn.pressed.connect(_on_button_pressed.bind(idx))
			_buttons.append(btn)
	_refresh_button_highlights()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var target_index := -1
	match key_event.keycode:
		KEY_0, KEY_KP_0:
			target_index = 0
		KEY_1, KEY_KP_1:
			target_index = 1
		KEY_2, KEY_KP_2:
			target_index = 2
		KEY_3, KEY_KP_3:
			target_index = 3
		KEY_4, KEY_KP_4:
			target_index = 4
		KEY_5, KEY_KP_5:
			target_index = 5
		KEY_TAB:
			target_index = (_active_index + 1) % PROTOTYPE_COUNT

	if target_index >= 0 and target_index < PROTOTYPE_COUNT:
		get_viewport().set_input_as_handled()
		_select_prototype(target_index)


func set_active_prototype(index: int, display_name: String, tagline: String) -> void:
	_active_index = clampi(index, 0, PROTOTYPE_COUNT - 1)
	if tagline_label != null:
		if not display_name.is_empty() and not tagline.is_empty():
			tagline_label.text = "%s\n%s" % [display_name, tagline]
		elif not tagline.is_empty():
			tagline_label.text = tagline
		else:
			tagline_label.text = display_name
	_refresh_button_highlights()


func _on_button_pressed(index: int) -> void:
	_select_prototype(index)


func _select_prototype(index: int) -> void:
	_active_index = clampi(index, 0, PROTOTYPE_COUNT - 1)
	_refresh_button_highlights()
	prototype_selected.emit(_active_index)


func _build_button_styles() -> void:
	_active_style = StyleBoxFlat.new()
	_active_style.bg_color = Color(0.86, 0.66, 0.16, 0.92)
	_active_style.border_color = Color(1.0, 0.9, 0.45, 1.0)
	_active_style.set_border_width_all(2)
	_active_style.set_corner_radius_all(5)
	_active_style.content_margin_left = 10.0
	_active_style.content_margin_right = 10.0
	_active_style.content_margin_top = 4.0
	_active_style.content_margin_bottom = 4.0

	_inactive_style = StyleBoxFlat.new()
	_inactive_style.bg_color = Color(0.14, 0.15, 0.2, 0.82)
	_inactive_style.border_color = Color(0.38, 0.36, 0.42, 0.65)
	_inactive_style.set_border_width_all(1)
	_inactive_style.set_corner_radius_all(5)
	_inactive_style.content_margin_left = 10.0
	_inactive_style.content_margin_right = 10.0
	_inactive_style.content_margin_top = 4.0
	_inactive_style.content_margin_bottom = 4.0

	_hover_style = StyleBoxFlat.new()
	_hover_style.bg_color = Color(0.28, 0.26, 0.34, 0.9)
	_hover_style.border_color = Color(0.95, 0.8, 0.35, 0.9)
	_hover_style.set_border_width_all(1)
	_hover_style.set_corner_radius_all(5)
	_hover_style.content_margin_left = 10.0
	_hover_style.content_margin_right = 10.0
	_hover_style.content_margin_top = 4.0
	_hover_style.content_margin_bottom = 4.0


func _refresh_button_highlights() -> void:
	for i in range(_buttons.size()):
		var btn := _buttons[i]
		var is_active := (i == _active_index)
		if is_active:
			btn.add_theme_stylebox_override("normal", _active_style)
			btn.add_theme_stylebox_override("hover", _active_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.08, 0.06, 0.03, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(0.08, 0.06, 0.03, 1.0))
		else:
			btn.add_theme_stylebox_override("normal", _inactive_style)
			btn.add_theme_stylebox_override("hover", _hover_style)
			btn.add_theme_stylebox_override("pressed", _active_style)
			btn.add_theme_color_override("font_color", Color(0.92, 0.9, 0.86, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.65, 1.0))
