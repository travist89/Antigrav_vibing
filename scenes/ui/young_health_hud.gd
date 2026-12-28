extends CanvasLayer

## Universal Health Bar HUD for ALL 3 Ages (Young, Adult, Old).
## Uses a 100 HP pool with age-specific title, damage shake/red flash, heal gold/green flash,
## and shows the Equipped Melee Weapon badge ONLY during Young stage.

const PANEL_BASE_POS := Vector2(18.0, 148.0)
const BASE_BG_COLOR := Color(0.08, 0.09, 0.12, 0.82)
const BASE_BORDER_COLOR := Color(0.95, 0.32, 0.36, 0.85)
const LIVES_BG_COLOR := Color(0.14, 0.10, 0.14, 0.90)
const LIVES_BORDER_COLOR := Color(0.98, 0.78, 0.28, 0.88)

var _panel: PanelContainer = null
var _panel_style: StyleBoxFlat = null
var _title_label: Label = null
var _hp_count_label: Label = null
var _hp_bar: ProgressBar = null
var _hp_bar_fill: StyleBoxFlat = null
var _lives_badge: PanelContainer = null
var _lives_badge_style: StyleBoxFlat = null
var _lives_label: Label = null
var _lives_delta_label: Label = null
var _weapon_label: Label = null

var _age_stage: int = 1
var _current_hp: int = 100
var _max_hp: int = 100
var _lives_count: int = 3
var _shake_timer: float = 0.0
var _flash_timer: float = 0.0
var _heal_flash_timer: float = 0.0
var _lives_gain_timer: float = 0.0
var _lives_loss_timer: float = 0.0


func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_enforce_mouse_ignore(self)
	visible = false


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "YoungHealthPanel"
	_panel.position = PANEL_BASE_POS
	_panel.custom_minimum_size = Vector2(260.0, 0.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_panel_style = StyleBoxFlat.new()
	_panel_style.bg_color = BASE_BG_COLOR
	_panel_style.border_color = BASE_BORDER_COLOR
	_panel_style.set_border_width_all(2)
	_panel_style.set_corner_radius_all(8)
	_panel_style.content_margin_left = 12.0
	_panel_style.content_margin_right = 12.0
	_panel_style.content_margin_top = 8.0
	_panel_style.content_margin_bottom = 8.0
	_panel.add_theme_stylebox_override("panel", _panel_style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	_title_label = Label.new()
	_title_label.text = "ADULT HEALTH"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_font_size_override("font_size", 12)
	_title_label.add_theme_color_override("font_color", Color(0.96, 0.86, 0.72, 1.0))
	top_row.add_child(_title_label)

	_hp_count_label = Label.new()
	_hp_count_label.text = "100 / 100 HP"
	_hp_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hp_count_label.add_theme_font_size_override("font_size", 13)
	_hp_count_label.add_theme_color_override("font_color", Color(0.45, 0.96, 0.56, 1.0))
	top_row.add_child(_hp_count_label)

	_hp_bar = ProgressBar.new()
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = 100.0
	_hp_bar.value = 100.0
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(0.0, 16.0)

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.18, 0.14, 0.16, 0.92)
	bg_style.set_corner_radius_all(4)
	_hp_bar.add_theme_stylebox_override("background", bg_style)

	_hp_bar_fill = StyleBoxFlat.new()
	_hp_bar_fill.bg_color = Color(0.28, 0.88, 0.44, 1.0)
	_hp_bar_fill.set_corner_radius_all(4)
	_hp_bar.add_theme_stylebox_override("fill", _hp_bar_fill)
	vbox.add_child(_hp_bar)

	# High-contrast Lives badge (always visible across Young, Adult, and Old during gameplay)
	_lives_badge = PanelContainer.new()
	_lives_badge.name = "LivesBadge"
	_lives_badge_style = StyleBoxFlat.new()
	_lives_badge_style.bg_color = LIVES_BG_COLOR
	_lives_badge_style.border_color = LIVES_BORDER_COLOR
	_lives_badge_style.set_border_width_all(1)
	_lives_badge_style.set_corner_radius_all(6)
	_lives_badge_style.content_margin_left = 10.0
	_lives_badge_style.content_margin_right = 10.0
	_lives_badge_style.content_margin_top = 3.0
	_lives_badge_style.content_margin_bottom = 3.0
	_lives_badge.add_theme_stylebox_override("panel", _lives_badge_style)
	vbox.add_child(_lives_badge)

	var lives_row := HBoxContainer.new()
	lives_row.add_theme_constant_override("separation", 8)
	_lives_badge.add_child(lives_row)

	var lives_title := Label.new()
	lives_title.text = "LIVES"
	lives_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lives_title.add_theme_font_size_override("font_size", 11)
	lives_title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.66, 0.92))
	lives_row.add_child(lives_title)

	_lives_delta_label = Label.new()
	_lives_delta_label.text = ""
	_lives_delta_label.visible = false
	_lives_delta_label.add_theme_font_size_override("font_size", 12)
	lives_row.add_child(_lives_delta_label)

	_lives_label = Label.new()
	_lives_label.text = "♥ x 3"
	_lives_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lives_label.add_theme_font_size_override("font_size", 15)
	_lives_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.48, 1.0))
	lives_row.add_child(_lives_label)

	_weapon_label = Label.new()
	_weapon_label.text = "UNARMED — Grab a Slap Stick!"
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weapon_label.add_theme_font_size_override("font_size", 11)
	_weapon_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.92))
	_weapon_label.visible = false
	vbox.add_child(_weapon_label)


func _enforce_mouse_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_enforce_mouse_ignore(child)


func _process(delta: float) -> void:
	if _panel == null:
		return
	var p_node := get_parent() as Node3D
	_panel.visible = (p_node == null or p_node.visible)
	if not _panel.visible:
		return
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		var mag := 8.0 * (_shake_timer / 0.38)
		_panel.position = PANEL_BASE_POS + Vector2(
			sin(_shake_timer * 68.0) * mag,
			cos(_shake_timer * 54.0) * mag * 0.6
		)
		if _shake_timer <= 0.0:
			_panel.position = PANEL_BASE_POS

	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		var t := clampf(_flash_timer / 0.45, 0.0, 1.0)
		if _panel_style != null:
			_panel_style.bg_color = BASE_BG_COLOR.lerp(Color(0.62, 0.06, 0.10, 0.94), t)
			_panel_style.border_color = BASE_BORDER_COLOR.lerp(Color(1.0, 0.92, 0.32, 1.0), t)
	elif _heal_flash_timer > 0.0:
		_heal_flash_timer = maxf(0.0, _heal_flash_timer - delta)
		var ht := clampf(_heal_flash_timer / 0.60, 0.0, 1.0)
		if _panel_style != null:
			_panel_style.bg_color = BASE_BG_COLOR.lerp(Color(0.12, 0.48, 0.22, 0.94), ht)
			_panel_style.border_color = BASE_BORDER_COLOR.lerp(Color(1.0, 0.88, 0.28, 1.0), ht)

	if _lives_gain_timer > 0.0:
		_lives_gain_timer = maxf(0.0, _lives_gain_timer - delta)
		var gt := clampf(_lives_gain_timer / 0.75, 0.0, 1.0)
		if _lives_badge_style != null:
			_lives_badge_style.bg_color = LIVES_BG_COLOR.lerp(Color(0.18, 0.56, 0.26, 0.96), gt)
			_lives_badge_style.border_color = LIVES_BORDER_COLOR.lerp(Color(1.0, 0.95, 0.36, 1.0), gt)
		if _lives_gain_timer <= 0.0:
			if _lives_badge_style != null:
				_lives_badge_style.bg_color = LIVES_BG_COLOR
				_lives_badge_style.border_color = LIVES_BORDER_COLOR
			if _lives_delta_label != null:
				_lives_delta_label.visible = false
	elif _lives_loss_timer > 0.0:
		_lives_loss_timer = maxf(0.0, _lives_loss_timer - delta)
		var lt := clampf(_lives_loss_timer / 0.65, 0.0, 1.0)
		if _lives_badge_style != null:
			_lives_badge_style.bg_color = LIVES_BG_COLOR.lerp(Color(0.72, 0.08, 0.14, 0.96), lt)
			_lives_badge_style.border_color = LIVES_BORDER_COLOR.lerp(Color(1.0, 0.24, 0.26, 1.0), lt)
		if _lives_loss_timer <= 0.0:
			if _lives_badge_style != null:
				_lives_badge_style.bg_color = LIVES_BG_COLOR
				_lives_badge_style.border_color = LIVES_BORDER_COLOR
			if _lives_delta_label != null:
				_lives_delta_label.visible = false


func set_young_visible(is_visible: bool) -> void:
	visible = is_visible


func set_age_stage(age_stage: int) -> void:
	_age_stage = clampi(age_stage, 0, 2)
	if _title_label != null:
		match _age_stage:
			0:
				_title_label.text = "YOUNG HEALTH"
			1:
				_title_label.text = "ADULT HEALTH"
			_:
				_title_label.text = "OLD HEALTH"
	if _weapon_label != null:
		_weapon_label.visible = (_age_stage == 0)


func update_health(current_hp: int, max_hp: int, damaged: bool = false, healed: bool = false) -> void:
	_max_hp = maxi(1, max_hp)
	_current_hp = clampi(current_hp, 0, _max_hp)
	if _hp_bar != null:
		_hp_bar.max_value = float(_max_hp)
		_hp_bar.value = float(_current_hp)

	if _hp_count_label != null:
		_hp_count_label.text = "%d / %d HP" % [_current_hp, _max_hp]

	var ratio := float(_current_hp) / float(_max_hp)
	var col := Color(0.28, 0.88, 0.44, 1.0)
	if ratio <= 0.35:
		col = Color(0.98, 0.22, 0.24, 1.0)
	elif ratio <= 0.70:
		col = Color(0.98, 0.72, 0.20, 1.0)

	if _hp_bar_fill != null:
		_hp_bar_fill.bg_color = col
	if _hp_count_label != null:
		_hp_count_label.add_theme_color_override("font_color", col)

	if damaged:
		_heal_flash_timer = 0.0
		_shake_timer = 0.38
		_flash_timer = 0.45
	elif healed:
		_flash_timer = 0.0
		_heal_flash_timer = 0.60


func update_lives(lives: int, delta_change: int = 0) -> void:
	_lives_count = maxi(0, lives)
	if _lives_label != null:
		_lives_label.text = "♥ x %d" % _lives_count
		var col := Color(1.0, 0.42, 0.48, 1.0)
		if _lives_count <= 1:
			col = Color(1.0, 0.20, 0.24, 1.0)
		elif _lives_count >= 5:
			col = Color(1.0, 0.88, 0.34, 1.0)
		_lives_label.add_theme_color_override("font_color", col)

	if delta_change > 0:
		_lives_loss_timer = 0.0
		_lives_gain_timer = 0.75
		if _lives_delta_label != null:
			_lives_delta_label.text = "+%d" % delta_change
			_lives_delta_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.52, 1.0))
			_lives_delta_label.visible = true
	elif delta_change < 0:
		_lives_gain_timer = 0.0
		_lives_loss_timer = 0.65
		_shake_timer = maxf(_shake_timer, 0.42)
		if _lives_delta_label != null:
			_lives_delta_label.text = "%d" % delta_change
			_lives_delta_label.add_theme_color_override("font_color", Color(1.0, 0.32, 0.32, 1.0))
			_lives_delta_label.visible = true


func update_weapon(weapon_name: String) -> void:
	if _weapon_label == null:
		return
	_weapon_label.visible = (_age_stage == 0)
	var trimmed := weapon_name.strip_edges()
	if trimmed.is_empty():
		_weapon_label.text = "UNARMED — Grab a Slap Stick!"
		_weapon_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.92))
	else:
		_weapon_label.text = "EQUIPPED: %s  [LMB] SWING!" % trimmed
		_weapon_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.32, 1.0))
