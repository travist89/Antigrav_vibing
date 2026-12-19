extends CanvasLayer

@onready var altitude_label: Label = %AltitudeLabel
@onready var best_label: Label = %BestLabel
@onready var tumbles_label: Label = %TumblesLabel
@onready var heave_bar: ProgressBar = %HeaveBar
@onready var brace_label: Label = %BraceLabel
@onready var victory_banner: Label = %VictoryBanner


func _ready() -> void:
	victory_banner.visible = false
	brace_label.visible = false


func on_player_stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	heave_ready_ratio: float,
	is_bracing: bool
) -> void:
	altitude_label.text = "Altitude: %.1f m" % altitude
	best_label.text = "Best: %.1f m" % best_altitude
	tumbles_label.text = "Painful Tumbles: %d" % tumbles
	heave_bar.value = clampf(heave_ready_ratio * 100.0, 0.0, 100.0)
	brace_label.visible = is_bracing


func on_summit_reached() -> void:
	victory_banner.visible = true
