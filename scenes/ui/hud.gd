extends CanvasLayer

@onready var altitude_label: Label = %AltitudeLabel
@onready var best_label: Label = %BestLabel
@onready var tumbles_label: Label = %TumblesLabel
@onready var heave_title: Label = %HeaveTitle
@onready var heave_bar: ProgressBar = %HeaveBar
@onready var brace_label: Label = %BraceLabel
@onready var tool_status_label: Label = %ToolStatusLabel
@onready var alert_label: Label = %AlertLabel
@onready var controls_label: Label = %ControlsLabel
@onready var victory_banner: Label = %VictoryBanner

var _tool_alert_text: String = ""
var _transient_alert_text: String = ""
var _transient_alert_timer: float = 0.0


func _ready() -> void:
	_enforce_mouse_ignore(self)
	victory_banner.visible = false
	brace_label.visible = false
	tool_status_label.visible = false
	alert_label.visible = false


func _process(delta: float) -> void:
	if _transient_alert_timer > 0.0:
		_transient_alert_timer = maxf(0.0, _transient_alert_timer - delta)
		if _transient_alert_timer <= 0.0:
			_transient_alert_text = ""
			_refresh_alert_label()


func _enforce_mouse_ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_enforce_mouse_ignore(child)


func on_player_stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	bar_title: String,
	bar_ratio: float,
	is_bracing: bool,
	status_text: String
) -> void:
	altitude_label.text = "Altitude: %.1f m" % altitude
	best_label.text = "Best: %.1f m" % best_altitude
	tumbles_label.text = "Painful Tumbles: %d" % tumbles

	if not status_text.is_empty():
		brace_label.visible = true
		brace_label.text = status_text
	elif is_bracing:
		brace_label.visible = true
		brace_label.text = "BRACING / ANCHORED"
	else:
		brace_label.visible = false

	heave_title.text = bar_title
	heave_bar.value = clampf(bar_ratio * 100.0, 0.0, 100.0)


func set_controls_help(scheme_name: String, help_text: String) -> void:
	if controls_label != null:
		controls_label.text = "[%s]\n%s" % [scheme_name, help_text]


func on_tool_hud_updated(prompt_text: String, powerup_active: bool, alert_text: String) -> void:
	tool_status_label.visible = not prompt_text.is_empty()
	tool_status_label.text = prompt_text
	if powerup_active:
		tool_status_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.5, 1.0))
	else:
		tool_status_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.25, 1.0))

	_tool_alert_text = alert_text
	_refresh_alert_label()


func show_transient_alert(text: String, duration: float = 4.0) -> void:
	var trimmed := text.strip_edges()
	if trimmed.is_empty():
		_transient_alert_text = ""
		_transient_alert_timer = 0.0
	else:
		_transient_alert_text = trimmed
		_transient_alert_timer = maxf(0.5, duration)
	_refresh_alert_label()


func clear_transient_alerts() -> void:
	_transient_alert_text = ""
	_transient_alert_timer = 0.0
	_tool_alert_text = ""
	if alert_label != null:
		alert_label.text = ""
		alert_label.visible = false
	if victory_banner != null:
		victory_banner.visible = false


func _refresh_alert_label() -> void:
	if alert_label == null:
		return
	var msg: String = _transient_alert_text if not _transient_alert_text.is_empty() else _tool_alert_text
	alert_label.visible = not msg.is_empty()
	alert_label.text = msg


func on_summit_reached() -> void:
	victory_banner.visible = true
