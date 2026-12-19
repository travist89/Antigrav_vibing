extends Node3D

@onready var player: Node3D = $BrokenLegPlayer
@onready var hill: Node3D = $SisyphusHill
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	player.stats_updated.connect(hud.on_player_stats_updated)
	player.summit_reached.connect(hud.on_summit_reached)
	hill.player_reached_summit.connect(player.notify_summit_reached)

	for tool in get_tree().get_nodes_in_group("resettable_tools"):
		if tool.has_signal("cradle_state_changed"):
			tool.cradle_state_changed.connect(hud.on_wheelbarrow_cradle_changed)
