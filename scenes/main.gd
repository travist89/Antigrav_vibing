extends Node3D

@onready var player: Node3D = $BrokenLegPlayer
@onready var hill: Node3D = $SisyphusHill
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	player.stats_updated.connect(hud.on_player_stats_updated)
	player.tool_hud_updated.connect(hud.on_tool_hud_updated)
	player.summit_reached.connect(hud.on_summit_reached)
	hill.player_reached_summit.connect(player.notify_summit_reached)
