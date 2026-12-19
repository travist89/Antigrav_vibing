extends Node

const SFX_DIR := "res://assets/audio/sfx"
const VOICE_ROOT := "res://assets/audio/voice"
const VOICE_CATEGORIES: Array[String] = ["grunts", "tumbles", "wheelbarrow", "summit"]

@export var master_volume_db: float = -2.0
@export var ambience_volume_db: float = -16.0
@export var voice_volume_db: float = 2.0

var _rng := RandomNumberGenerator.new()
var _sfx_streams: Dictionary = {}
var _voice_pools: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _voice_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null

var _muted: bool = false
var _attached_player: Node3D = null
var _last_tumbles: int = 0
var _was_wb_active: bool = false
var _last_alert: String = ""
var _last_torso_vy: float = 0.0
var _thud_cooldown: float = 0.0
var _grunt_cooldown: float = 0.0
var _turbo_cooldown: float = 0.0

var _hud_layer: CanvasLayer = null
var _status_label: Label = null


func _ready() -> void:
	_rng.randomize()
	_setup_audio_players()
	_setup_mini_hud()
	_load_core_sfx()
	reload_voice_packs()
	_start_ambience()


func _setup_audio_players() -> void:
	for i: int in range(6):
		var p := AudioStreamPlayer.new()
		p.name = "SfxChannel_%d" % i
		p.volume_db = master_volume_db
		add_child(p)
		_sfx_players.append(p)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoiceChannel"
	_voice_player.volume_db = voice_volume_db
	add_child(_voice_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbienceChannel"
	_ambience_player.volume_db = ambience_volume_db
	add_child(_ambience_player)


func _setup_mini_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "AudioMiniHUD"
	_hud_layer.layer = 4
	add_child(_hud_layer)

	var panel := PanelContainer.new()
	panel.offset_left = 18.0
	panel.offset_top = 144.0
	panel.offset_right = 290.0
	panel.offset_bottom = 176.0
	_hud_layer.add_child(panel)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 12)
	panel.add_child(_status_label)
	_refresh_status_label()


func _load_core_sfx() -> void:
	var files: Dictionary = {
		"stone_thud": "stone_thud.wav",
		"leg_heave": "leg_heave.wav",
		"wheelbarrow_dock": "wheelbarrow_dock.wav",
		"wheelbarrow_turbo": "wheelbarrow_turbo.wav",
		"wheelbarrow_spill": "wheelbarrow_spill.wav",
		"tumble_splat": "tumble_splat.wav",
		"summit_fanfare": "summit_fanfare.wav",
		"desert_wind_loop": "desert_wind_loop.wav",
	}
	for key: String in files.keys():
		var rel: String = "%s/%s" % [SFX_DIR, str(files[key])]
		var stream: AudioStream = _load_audio_stream_any(rel)
		if stream != null:
			if key == "desert_wind_loop" and stream is AudioStreamWAV:
				var wav := stream as AudioStreamWAV
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
			_sfx_streams[key] = stream


func reload_voice_packs() -> int:
	_voice_pools.clear()
	var total: int = 0
	for category: String in VOICE_CATEGORIES:
		var list: Array[AudioStream] = []
		var res_dir := "%s/%s" % [VOICE_ROOT, category]
		var abs_dir := ProjectSettings.globalize_path(res_dir)
		var dir := DirAccess.open(abs_dir)
		if dir != null:
			dir.list_dir_begin()
			var fname := dir.get_next()
			while not fname.is_empty():
				if not dir.current_is_dir():
					var low := fname.to_lower()
					if low.ends_with(".wav") or low.ends_with(".mp3") or low.ends_with(".ogg"):
						var stream := _load_audio_stream_any("%s/%s" % [res_dir, fname])
						if stream != null:
							list.append(stream)
							total += 1
				fname = dir.get_next()
			dir.list_dir_end()
		_voice_pools[category] = list
	_refresh_status_label()
	return total


func _load_audio_stream_any(res_path: String) -> AudioStream:
	var abs_path := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		if ResourceLoader.exists(res_path):
			return load(res_path) as AudioStream
		return null

	var low := abs_path.to_lower()
	if low.ends_with(".wav"):
		return AudioStreamWAV.load_from_file(abs_path)
	if low.ends_with(".mp3"):
		return AudioStreamMP3.load_from_file(abs_path)
	if low.ends_with(".ogg"):
		return AudioStreamOggVorbis.load_from_file(abs_path)
	return null


func _start_ambience() -> void:
	if _ambience_player == null:
		return
	var stream: Variant = _sfx_streams.get("desert_wind_loop", null)
	if stream is AudioStream:
		_ambience_player.stream = stream as AudioStream
		if not _muted:
			_ambience_player.play()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_V:
			if ke.shift_pressed:
				var count := reload_voice_packs()
				if count > 0:
					_play_any_voice_test()
				else:
					play_sfx("leg_heave", 0.0, 1.0)
				_refresh_status_label("Reloaded %d voice clip(s)!" % count)
			else:
				toggle_mute()
			get_viewport().set_input_as_handled()


func toggle_mute() -> void:
	_muted = not _muted
	var bus_idx := AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, _muted)
	if _ambience_player != null:
		if _muted:
			_ambience_player.stop()
		elif _ambience_player.stream != null and not _ambience_player.playing:
			_ambience_player.play()
	_refresh_status_label()


func _physics_process(delta: float) -> void:
	if _thud_cooldown > 0.0:
		_thud_cooldown = maxf(0.0, _thud_cooldown - delta)
	if _grunt_cooldown > 0.0:
		_grunt_cooldown = maxf(0.0, _grunt_cooldown - delta)
	if _turbo_cooldown > 0.0:
		_turbo_cooldown = maxf(0.0, _turbo_cooldown - delta)

	if _attached_player == null or not is_instance_valid(_attached_player):
		_try_attach_to_player()
		return

	var torso: RigidBody3D = _attached_player.get_node_or_null("Torso") as RigidBody3D
	if torso != null:
		var vy := torso.linear_velocity.y
		var dv := vy - _last_torso_vy
		_last_torso_vy = vy
		# Big sudden upward jump/vault/heave burst triggers effort whoosh + squad grunt!
		if dv > 4.8 and _grunt_cooldown <= 0.0:
			_grunt_cooldown = 0.65
			play_sfx("leg_heave", -2.0, _rng.randf_range(0.9, 1.15))
			play_voice("grunts", 0.85)

	if _was_wb_active and Input.is_action_just_pressed("heave_leg") and _turbo_cooldown <= 0.0:
		_turbo_cooldown = 0.85
		play_sfx("wheelbarrow_turbo", 0.5, _rng.randf_range(0.95, 1.08))
		play_voice("wheelbarrow", 0.65)


func _try_attach_to_player() -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	var player := root.get_node_or_null("BrokenLegPlayer") as Node3D
	if player == null:
		return

	_attached_player = player
	_last_tumbles = 0
	_was_wb_active = false
	_last_alert = ""

	if player.has_signal("stats_updated") and not player.stats_updated.is_connected(_on_player_stats):
		player.stats_updated.connect(_on_player_stats)
	if player.has_signal("tool_hud_updated") and not player.tool_hud_updated.is_connected(_on_tool_hud):
		player.tool_hud_updated.connect(_on_tool_hud)
	if player.has_signal("summit_reached") and not player.summit_reached.is_connected(_on_summit):
		player.summit_reached.connect(_on_summit)

	for limb_name: String in ["BrokenShin", "GiantFoot"]:
		var limb := player.get_node_or_null(limb_name) as RigidBody3D
		if limb != null:
			limb.contact_monitor = true
			limb.max_contacts_reported = 4
			if not limb.body_entered.is_connected(_on_leg_impact.bind(limb)):
				limb.body_entered.connect(_on_leg_impact.bind(limb))


func _on_leg_impact(_other: Node, limb: RigidBody3D) -> void:
	if _thud_cooldown > 0.0 or limb == null:
		return
	var speed := limb.linear_velocity.length()
	if speed < 2.2:
		return
	_thud_cooldown = 0.24
	var vol_offset := lerpf(-12.0, 2.0, clampf((speed - 2.2) / 10.0, 0.0, 1.0))
	play_sfx("stone_thud", vol_offset, _rng.randf_range(0.82, 1.18))
	if speed > 8.5 and _grunt_cooldown <= 0.0:
		_grunt_cooldown = 0.9
		play_voice("grunts", 0.5)


func _on_player_stats(
	_altitude: float,
	_best_altitude: float,
	tumbles: int,
	_bar_title: String,
	_bar_ratio: float,
	_is_bracing: bool,
	_status_text: String
) -> void:
	if tumbles > _last_tumbles:
		_last_tumbles = tumbles
		play_sfx("tumble_splat", 0.0, _rng.randf_range(0.94, 1.06))
		play_voice("tumbles", 1.0)


func _on_tool_hud(_prompt: String, powerup_active: bool, alert_text: String) -> void:
	if powerup_active and not _was_wb_active:
		play_sfx("wheelbarrow_dock", 0.0, 1.0)
		play_voice("wheelbarrow", 0.9)
	_was_wb_active = powerup_active

	if not alert_text.is_empty() and alert_text != _last_alert:
		_last_alert = alert_text
		if alert_text.find("TIPPED") != -1 or alert_text.find("FELL") != -1:
			play_sfx("wheelbarrow_spill", 1.0, 1.0)
			play_voice("tumbles", 0.9)
	elif alert_text.is_empty():
		_last_alert = ""


func _on_summit() -> void:
	play_sfx("summit_fanfare", 1.5, 1.0)
	play_voice("summit", 1.0)


func play_sfx(sfx_name: String, volume_offset_db: float = 0.0, pitch: float = 1.0) -> void:
	if _muted:
		return
	var stream: Variant = _sfx_streams.get(sfx_name, null)
	if not (stream is AudioStream):
		return
	var player := _get_free_sfx_player()
	player.stream = stream as AudioStream
	player.volume_db = master_volume_db + volume_offset_db
	player.pitch_scale = pitch
	player.play()


func play_voice(category: String, chance: float = 1.0) -> void:
	if _muted or _voice_player == null:
		return
	if _rng.randf() > chance:
		return
	var pool_var: Variant = _voice_pools.get(category, [])
	if typeof(pool_var) != TYPE_ARRAY:
		return
	var pool: Array = pool_var as Array
	if pool.is_empty():
		return
	var idx := _rng.randi_range(0, pool.size() - 1)
	var stream: Variant = pool[idx]
	if stream is AudioStream:
		_voice_player.stream = stream as AudioStream
		_voice_player.volume_db = voice_volume_db
		_voice_player.pitch_scale = _rng.randf_range(0.94, 1.07)
		_voice_player.play()


func _play_any_voice_test() -> void:
	for cat: String in VOICE_CATEGORIES:
		var pool_var: Variant = _voice_pools.get(cat, [])
		if typeof(pool_var) == TYPE_ARRAY and not (pool_var as Array).is_empty():
			play_voice(cat, 1.0)
			return


func _get_free_sfx_player() -> AudioStreamPlayer:
	for p: AudioStreamPlayer in _sfx_players:
		if not p.playing:
			return p
	return _sfx_players[0]


func _total_voice_clips() -> int:
	var total := 0
	for cat: String in VOICE_CATEGORIES:
		var pool_var: Variant = _voice_pools.get(cat, [])
		if typeof(pool_var) == TYPE_ARRAY:
			total += (pool_var as Array).size()
	return total


func _refresh_status_label(custom_msg: String = "") -> void:
	if _status_label == null:
		return
	if not custom_msg.is_empty():
		_status_label.text = custom_msg
		return
	var state := "MUTED" if _muted else "ON"
	_status_label.text = "Audio: %s [V] | Voices: %d [Shift+V]" % [state, _total_voice_clips()]
