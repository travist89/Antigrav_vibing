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


func _ready() -> void:
	victory_banner.visible = false
	brace_label.visible = false
	tool_status_label.visible = false
	alert_label.visible = false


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

	alert_label.visible = not alert_text.is_empty()
	alert_label.text = alert_text


func on_summit_reached() -> void:
	victory_banner.visible = true
