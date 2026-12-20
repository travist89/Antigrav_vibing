extends CanvasLayer

## Animated Checkpoint Persona Card Popup.
## Displays the greeted Persona's name, category (Increase / Decrease / Young Mechanic),
## narration quote, active 3rd-leg scale or Young perk, and optional local portrait
## (`res://assets/personas/<id>.jpg` or `.png`).

const PersonaCatalog := preload("res://scenes/personas/persona_catalog.gd")

var _panel: PanelContainer = null
var _header_label: Label = null
var _name_label: Label = null
var _quote_label: Label = null
var _ability_label: Label = null
var _portrait_rect: TextureRect = null
var _emblem_panel: PanelContainer = null
var _emblem_label: Label = null
var _border_style: StyleBoxFlat = null
var _show_timer: float = 0.0
var _tex_cache: Dictionary = {}


func _ready() -> void:
	layer = 18
	_build_ui()
	_panel.visible = false


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "PersonaCardPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = -424.0
	_panel.offset_right = -20.0
	_panel.offset_top = 74.0
	_panel.offset_bottom = 258.0

	_border_style = StyleBoxFlat.new()
	_border_style.bg_color = Color(0.055, 0.065, 0.105, 0.92)
	_border_style.border_color = Color(1.0, 0.82, 0.24, 0.95)
	_border_style.set_border_width_all(2)
	_border_style.set_corner_radius_all(14)
	_border_style.content_margin_left = 16.0
	_border_style.content_margin_right = 18.0
	_border_style.content_margin_top = 14.0
	_border_style.content_margin_bottom = 14.0
	_border_style.shadow_color = Color(1.0, 0.82, 0.24, 0.28)
	_border_style.shadow_size = 12
	_border_style.shadow_offset = Vector2(0.0, 3.0)
	_border_style.anti_aliasing = true
	_panel.add_theme_stylebox_override("panel", _border_style)
	add_child(_panel)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 14)
	_panel.add_child(hbox)

	# Left: Portrait TextureRect OR stylized initials medallion
	_emblem_panel = PanelContainer.new()
	_emblem_panel.custom_minimum_size = Vector2(94.0, 120.0)
	_emblem_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var em_style := StyleBoxFlat.new()
	em_style.bg_color = Color(0.16, 0.15, 0.22, 1.0)
	em_style.border_color = Color(1.0, 1.0, 1.0, 0.24)
	em_style.set_border_width_all(2)
	em_style.set_corner_radius_all(10)
	_emblem_panel.add_theme_stylebox_override("panel", em_style)
	hbox.add_child(_emblem_panel)

	_portrait_rect = TextureRect.new()
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_rect.visible = false
	_emblem_panel.add_child(_portrait_rect)

	_emblem_label = Label.new()
	_emblem_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emblem_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_emblem_label.add_theme_font_size_override("font_size", 32)
	_emblem_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.84))
	_emblem_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	_emblem_label.add_theme_constant_override("shadow_offset_x", 1)
	_emblem_label.add_theme_constant_override("shadow_offset_y", 2)
	_emblem_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emblem_panel.add_child(_emblem_label)

	# Right: Header, Name, Narration, Ability badge
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(vbox)

	_header_label = Label.new()
	_header_label.add_theme_font_size_override("font_size", 12)
	_header_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	_header_label.add_theme_constant_override("shadow_offset_x", 0)
	_header_label.add_theme_constant_override("shadow_offset_y", 1)
	_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_header_label)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 23)
	_name_label.add_theme_color_override("font_color", Color(1.0, 0.99, 0.96, 1.0))
	_name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.80))
	_name_label.add_theme_constant_override("shadow_offset_x", 1)
	_name_label.add_theme_constant_override("shadow_offset_y", 2)
	_name_label.add_theme_constant_override("shadow_outline_size", 3)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_name_label)

	_quote_label = Label.new()
	_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quote_label.add_theme_font_size_override("font_size", 13)
	_quote_label.add_theme_color_override("font_color", Color(0.88, 0.91, 0.97))
	_quote_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_quote_label)

	_ability_label = Label.new()
	_ability_label.add_theme_font_size_override("font_size", 12)
	_ability_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	_ability_label.add_theme_constant_override("shadow_offset_x", 0)
	_ability_label.add_theme_constant_override("shadow_offset_y", 1)
	_ability_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_ability_label)


func show_persona(persona: Dictionary, duration: float = 4.4) -> void:
	if _panel == null:
		return
	var p_name := str(persona.get("name", "Persona"))
	var effect := str(persona.get("effect", PersonaCatalog.EFFECT_INCREASE))
	var quote := str(persona.get("narration", ""))
	var ability := str(persona.get("ability", ""))
	var target_scale := float(persona.get("target_scale", 1.0))

	var badge_col := Color(0.32, 0.96, 0.56)
	var header_txt := "▲ 3RD LEG INCREASED! (%.2fx)" % target_scale
	if effect == PersonaCatalog.EFFECT_DECREASE:
		badge_col = Color(1.0, 0.42, 0.48)
		header_txt = "▼ 3RD LEG DECREASED! (%.2fx)" % target_scale
	elif effect == PersonaCatalog.EFFECT_YOUNG_MECHANIC:
		badge_col = Color(0.38, 0.84, 1.0)
		header_txt = "★ YOUNG MECHANIC UNLOCKED!"

	_border_style.border_color = badge_col
	_border_style.shadow_color = Color(badge_col.r, badge_col.g, badge_col.b, 0.30)
	_header_label.text = header_txt
	_header_label.add_theme_color_override("font_color", badge_col)
	_name_label.text = p_name
	_quote_label.text = "\"%s\"" % quote
	_ability_label.text = "ACTIVE: %s" % ability
	_ability_label.add_theme_color_override("font_color", badge_col.lightened(0.25))

	# Try local portrait image if present; otherwise render crisp initials medallion.
	var em_style := _emblem_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if em_style != null:
		em_style.border_color = Color(badge_col.r, badge_col.g, badge_col.b, 0.55)
	var pid := str(persona.get("id", ""))
	var tex := _load_local_portrait(pid)
	if tex != null:
		_portrait_rect.texture = tex
		_portrait_rect.visible = true
		_emblem_label.visible = false
	else:
		_portrait_rect.visible = false
		_emblem_label.visible = true
		var words := p_name.split(" ", false)
		var initials := ""
		for w in words:
			if initials.length() < 2 and not w.is_empty():
				initials += w.substr(0, 1).to_upper()
		_emblem_label.text = initials if not initials.is_empty() else "?"
		if em_style != null:
			var out_c: Color = persona.get("outfit", Color(0.22, 0.24, 0.34))
			em_style.bg_color = out_c.darkened(0.22)

	_panel.visible = true
	_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_show_timer = maxf(1.5, duration)


func hide_card() -> void:
	_show_timer = 0.0
	if _panel != null:
		_panel.visible = false


func _process(delta: float) -> void:
	if _show_timer <= 0.0 or _panel == null:
		return
	_show_timer -= delta
	if _show_timer <= 0.6:
		_panel.modulate.a = clampf(_show_timer / 0.6, 0.0, 1.0)
	if _show_timer <= 0.0:
		_panel.visible = false


func _load_local_portrait(pid: String) -> Texture2D:
	if pid.is_empty():
		return null
	if _tex_cache.has(pid):
		return _tex_cache[pid] as Texture2D
	for ext in ["jpg", "jpeg", "png", "webp"]:
		var res_p := "res://assets/personas/%s.%s" % [pid, ext]
		if ResourceLoader.exists(res_p):
			var loaded := ResourceLoader.load(res_p)
			if loaded is Texture2D:
				_tex_cache[pid] = loaded
				return loaded as Texture2D
		var abs_p := ProjectSettings.globalize_path(res_p)
		if FileAccess.file_exists(abs_p):
			var img := Image.load_from_file(abs_p)
			if img != null and not img.is_empty():
				var itex := ImageTexture.create_from_image(img)
				_tex_cache[pid] = itex
				return itex
	_tex_cache[pid] = null
	return null
