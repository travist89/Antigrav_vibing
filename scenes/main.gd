extends Node3D

const PrototypeManager = preload("res://scenes/player/prototypes/prototype_manager.gd")

@onready var player: Node3D = $BrokenLegPlayer
@onready var hill: Node3D = $SisyphusHill
@onready var hud: CanvasLayer = $HUD
@onready var switcher: CanvasLayer = $PrototypeSwitcher
@onready var control_switcher: CanvasLayer = $ControlSwitcher


func _ready() -> void:
	player.stats_updated.connect(hud.on_player_stats_updated)
	player.tool_hud_updated.connect(hud.on_tool_hud_updated)
	player.summit_reached.connect(hud.on_summit_reached)
	hill.player_reached_summit.connect(player.notify_summit_reached)

	if switcher != null:
		switcher.prototype_selected.connect(_on_prototype_selected)
		_on_prototype_selected(1)

	if control_switcher != null:
		control_switcher.scheme_selected.connect(_on_control_scheme_selected)
		_on_control_scheme_selected(0)


func _on_prototype_selected(index: int) -> void:
	var info: Dictionary = PrototypeManager.apply_prototype(player, index)
	if switcher != null:
		switcher.set_active_prototype(index, str(info.get("name", "")), str(info.get("tagline", "")))


func _on_control_scheme_selected(index: int) -> void:
	var info: Dictionary = player.set_control_scheme(index)
	var display_name: String = str(info.get("name", ""))
	var help_text: String = str(info.get("help", ""))
	if control_switcher != null:
		control_switcher.set_active_scheme(index, display_name)
	if hud != null:
		hud.set_controls_help(display_name, help_text)
