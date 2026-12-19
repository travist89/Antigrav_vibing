extends CanvasLayer

## Egyptian Afterlife UI overlay for death banners, Osiris ferry dialogue,
## and dark-gold crossfade transitions.
## All visual controls use MOUSE_FILTER_IGNORE so mouse-drag leg controls never block.

const DEFAULT_DEATH_TITLE := "YOU'RE DEAD"
const DEFAULT_DEATH_REASON := "LAUNCHED INTO THE HEAVENS"
const DEFAULT_FERRY_HINT := "WASD / Drag leg to walk the bark • Mind the open sides • [R] Quick Respawn"
const FADE_COLOR_OPAQUE := Color(0.05, 0.035, 0.015, 0.94)
const FADE_COLOR_CLEAR := Color(0.05, 0.035, 0.015, 0.0)

@onready var overlay_root: Control = $OverlayRoot
@onready var fade_rect: ColorRect = %FadeRect
@onready var banner_panel: PanelContainer = %BannerPanel
@onready var death_title_label: Label = %DeathTitleLabel
@onready var death_reason_label: Label = %DeathReasonLabel
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var osiris_dialogue_label: Label = %OsirisDialogueLabel
@onready var ferry_hint_label: Label = %FerryHintLabel

var _fade_tween: Tween = null


func _ready() -> void:
	visible = false
	_enforce_mouse_ignore(self)
	if death_title_label != null:
		death_title_label.text = DEFAULT_DEATH_TITLE
	if ferry_hint_label != null:
		ferry_hint_label.text = DEFAULT_FERRY_HINT
	if fade_rect != null:
		fade_rect.color = FADE_COLOR_CLEAR
		fade_rect.visible = false


func _enforce_mouse_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_enforce_mouse_ignore(child)


func show_death_banner(reason: String) -> void:
	visible = true
	if death_title_label != null:
		death_title_label.text = DEFAULT_DEATH_TITLE
	if death_reason_label != null:
		var trimmed := reason.strip_edges()
		death_reason_label.text = trimmed if not trimmed.is_empty() else DEFAULT_DEATH_REASON
	if banner_panel != null:
		banner_panel.visible = true
		banner_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)


func set_osiris_dialogue(line: String) -> void:
	var trimmed := line.strip_edges()
	if osiris_dialogue_label != null:
		osiris_dialogue_label.text = trimmed
	if dialogue_panel != null:
		dialogue_panel.visible = not trimmed.is_empty()
		dialogue_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if not trimmed.is_empty():
		visible = true


func play_fade_in(duration: float = 0.6) -> void:
	visible = true
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
		_fade_tween = null

	if fade_rect == null:
		return

	if duration <= 0.0 or not is_inside_tree():
		fade_rect.color = FADE_COLOR_CLEAR
		fade_rect.visible = false
		return

	fade_rect.visible = true
	fade_rect.color = FADE_COLOR_OPAQUE
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_QUAD)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(fade_rect, "color", FADE_COLOR_CLEAR, duration)
	_fade_tween.finished.connect(_on_fade_finished)


func _on_fade_finished() -> void:
	if fade_rect != null:
		fade_rect.visible = false
		fade_rect.color = FADE_COLOR_CLEAR


func hide_overlay() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
		_fade_tween = null
	if fade_rect != null:
		fade_rect.color = FADE_COLOR_CLEAR
		fade_rect.visible = false
	visible = false


func get_death_title_text() -> String:
	if death_title_label != null:
		return death_title_label.text
	return ""
