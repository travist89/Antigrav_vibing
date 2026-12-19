extends Node3D

const PrototypeManager = preload("res://scenes/player/prototypes/prototype_manager.gd")
const ArtManagerScript = preload("res://scenes/art/art_manager.gd")

@onready var player: Node3D = $BrokenLegPlayer
@onready var hill: Node3D = $SisyphusHill
@onready var hud: CanvasLayer = $HUD
@onready var switcher: CanvasLayer = $PrototypeSwitcher
@onready var control_switcher: CanvasLayer = $ControlSwitcher
@onready var art_switcher: CanvasLayer = $ArtSwitcher
@onready var art_fx_root: Node3D = $ArtFxRoot
@onready var weather_fx_root: Node3D = $WeatherFxRoot
@onready var debug_menu: CanvasLayer = $MasterDebugMenu

var _art_manager: Variant = null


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

	_art_manager = ArtManagerScript.new()
	var art_names: Array[String] = _art_manager.get_catalog_names()
	if art_switcher != null:
		if art_switcher.has_method("set_art_style_catalog"):
			art_switcher.set_art_style_catalog(art_names)
		art_switcher.art_style_selected.connect(_on_art_style_selected)
		call_deferred("_init_default_art_style")

	if debug_menu != null:
		debug_menu.bind_scene(self, player, weather_fx_root, art_names)
		debug_menu.control_scheme_requested.connect(_on_control_scheme_selected)
		debug_menu.prototype_requested.connect(_on_prototype_selected)
		debug_menu.art_style_requested.connect(_on_art_style_selected)
		debug_menu.floating_switchers_toggled.connect(_set_floating_switchers_visible)
		# Keep screen clean by default — all options live inside MasterDebugMenu [~ / F12]
		# while hotkeys (0-5, F1-F10, [ / ]) remain active!
		_set_floating_switchers_visible(false)


func _init_default_art_style() -> void:
	_art_manager.capture_defaults(self)
	_on_art_style_selected(7)


func _set_floating_switchers_visible(show_panels: bool) -> void:
	if switcher != null:
		switcher.visible = show_panels
	if control_switcher != null:
		control_switcher.visible = show_panels
	if art_switcher != null:
		art_switcher.visible = show_panels


func _on_prototype_selected(index: int) -> void:
	var info: Dictionary = PrototypeManager.apply_prototype(player, index)
	if switcher != null:
		switcher.set_active_prototype(index, str(info.get("name", "")), str(info.get("tagline", "")))
	if debug_menu != null:
		debug_menu.sync_selection(-1, index, -1)


func _on_control_scheme_selected(index: int) -> void:
	var info: Dictionary = player.set_control_scheme(index)
	var display_name: String = str(info.get("name", ""))
	var help_text: String = str(info.get("help", ""))
	if control_switcher != null:
		control_switcher.set_active_scheme(index, display_name)
	if hud != null:
		hud.set_controls_help(display_name, help_text)
	if debug_menu != null:
		debug_menu.sync_selection(index, -1, -1)


func _on_art_style_selected(index: int) -> void:
	if _art_manager == null or art_fx_root == null:
		return
	var info: Dictionary = _art_manager.apply_style(self, art_fx_root, index)
	if art_switcher != null:
		art_switcher.set_active_art_style(index, str(info.get("name", "")), str(info.get("vibe", "")))
	if debug_menu != null:
		debug_menu.sync_selection(-1, -1, index)
