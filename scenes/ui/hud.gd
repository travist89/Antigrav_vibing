extends CanvasLayer

@onready var altitude_label: Label = %AltitudeLabel
@onready var best_label: Label = %BestLabel
@onready var tumbles_label: Label = %TumblesLabel
@onready var heave_title: Label = %HeaveTitle
@onready var heave_bar: ProgressBar = %HeaveBar
@onready var brace_label: Label = %BraceLabel
@onready var tool_status_label: Label = %ToolStatusLabel
@onready var victory_banner: Label = %VictoryBanner


func _ready() -> void:
	victory_banner.visible = false
	brace_label.visible = false
	tool_status_label.visible = false


func on_player_stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	heave_ready_ratio: float,
	is_bracing: bool,
	grab_label: String,
	drag_tension: float
) -> void:
	altitude_label.text = "Altitude: %.1f m" % altitude
	best_label.text = "Best: %.1f m" % best_altitude
	tumbles_label.text = "Painful Tumbles: %d" % tumbles
	brace_label.visible = is_bracing

	if not grab_label.is_empty():
		heave_title.text = "DRAGGING %s [LMB]" % grab_label
		heave_bar.value = clampf(drag_tension * 100.0, 0.0, 100.0)
	else:
		heave_title.text = "LMB DRAG LEG / TOOL  |  QUICK HEAVE [SPACE]"
		heave_bar.value = clampf(heave_ready_ratio * 100.0, 0.0, 100.0)


func on_wheelbarrow_cradle_changed(is_cradling: bool) -> void:
	tool_status_label.visible = is_cradling


func on_summit_reached() -> void:
	victory_banner.visible = true
