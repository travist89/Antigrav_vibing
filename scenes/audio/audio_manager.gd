extends Node

## Multi-bus CC0 Kenney AudioManager + Surface-Aware Dragging & Orchestral Music Engine for Broken Leg Sisyphus.
## Buses: Master, SFX, Voice, UI, Music (see default_bus_layout.tres).
## Zero constant white-noise/wind loops — dragging sounds only fire when physically moving on ground!

signal music_state_changed(title: String, composer: String, is_paused: bool, track_idx: int, track_count: int)

const AUDIO_ROOT := "res://assets/audio"
const VOICE_ROOT := "res://assets/audio/voice"
const MUSIC_ROOT := "res://assets/audio/music"
const MUSIC_HUD_SCRIPT := preload("res://scenes/ui/music_hud_player.gd")

const MUSIC_MIN_DB := -36.0
const MUSIC_MAX_DB := 2.0
const MUSIC_DEFAULT_BUS_DB := -8.0

const MUSIC_PLAYLIST: Array[Dictionary] = [
	{
		"id": "once_upon_a_time",
		"context": "title",
		"title": "Once Upon a Time",
		"composer": "TAD",
		"file": "01_title_once_upon_a_time.mp3",
	},
	{
		"id": "town_theme_rpg",
		"context": "act_1",
		"title": "Town Theme RPG",
		"composer": "cynicmusic",
		"file": "02_act1_at_home.mp3",
	},
	{
		"id": "fantasy_orchestral",
		"context": "act_2",
		"title": "Fantasy Orchestral Theme",
		"composer": "Joth",
		"file": "03_act2_fantasy_orchestral.mp3",
	},
	{
		"id": "hope_battle",
		"context": "act_3",
		"title": "Hope (Orchestral Battle)",
		"composer": "MintoDog",
		"file": "04_act3_hope_battle.ogg",
	},
	{
		"id": "great_labyrinth",
		"context": "duat",
		"title": "Great Labyrinth",
		"composer": "MintoDog",
		"file": "05_duat_great_labyrinth.ogg",
	},
	{
		"id": "fantasy_choir",
		"context": "mustard_heaven",
		"title": "Fantasy Choir I",
		"composer": "cesisco",
		"file": "06_finale_fantasy_choir.mp3",
	},
]

const SFX_POOL_SIZE := 12
const UI_POOL_SIZE := 4
const VOICE_POOL_SIZE := 2

var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _voice_pool: Array[AudioStreamPlayer] = []

var _music_a: AudioStreamPlayer = null
var _music_b: AudioStreamPlayer = null
var _music_active_is_a: bool = true
var _music_tween: Tween = null
var _music_streams: Dictionary = {} # index -> AudioStream
var _music_current_idx: int = 0
var _music_user_paused: bool = false
var _music_hud: CanvasLayer = null

var _banks: Dictionary = {}        # category -> Array[AudioStream]
var _custom_voice: Dictionary = {} # voice_cat -> Array[AudioStream]
var _cooldowns: Dictionary = {}    # key -> float (seconds remaining)
var _rng := RandomNumberGenerator.new()

var _muted: bool = false
var _surface: String = "grass"     # stone, grass, snow, wood, metal
var _age_stage: int = 0            # 0 = YOUNG (squeaker), 1 = ADULT (guttural), 2 = OLD (raspy)
var _drag_step_timer: float = 0.0
var _scrape_step_timer: float = 0.0
var _vocal_move_timer: float = 1.0
var _prev_torso_vy: float = 0.0
var _prev_foot_vy: float = 0.0
var _tracked_player: Node3D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_ensure_buses()
	_build_pools()
	_build_music_players()
	_load_curated_banks()
	reload_voice_packs()
	_spawn_music_hud()
	play_music_track(0, 1.2)


func _ensure_buses() -> void:
	for bus_name: String in ["SFX", "Voice", "UI", "Music"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
			if bus_name == "Music":
				AudioServer.set_bus_volume_db(idx, MUSIC_DEFAULT_BUS_DB)


func _build_music_players() -> void:
	_music_a = AudioStreamPlayer.new()
	_music_a.name = "MusicPlayerA"
	_music_a.bus = "Music"
	_music_a.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.name = "MusicPlayerB"
	_music_b.bus = "Music"
	_music_b.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_b)


func _spawn_music_hud() -> void:
	if _music_hud != null and is_instance_valid(_music_hud):
		return
	var hud_node := MUSIC_HUD_SCRIPT.new() as CanvasLayer
	if hud_node != null:
		hud_node.name = "MusicHudPlayer"
		hud_node.layer = 8
		hud_node.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(hud_node)
		_music_hud = hud_node


func _build_pools() -> void:
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)

	for i in range(UI_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "UiPlayer_%d" % i
		p.bus = "UI"
		add_child(p)
		_ui_pool.append(p)

	for i in range(VOICE_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "VoicePlayer_%d" % i
		p.bus = "Voice"
		add_child(p)
		_voice_pool.append(p)


func _load_curated_banks() -> void:
	var bank_defs := {
		"drag_stone_step": ["drag/stone_step_01.ogg", "drag/stone_step_02.ogg", "drag/stone_step_03.ogg", "drag/stone_step_04.ogg"],
		"drag_stone_scrape": ["drag/stone_scrape_01.ogg", "drag/stone_scrape_02.ogg"],
		"drag_stone_hook": ["drag/stone_hook_01.ogg", "drag/stone_hook_02.ogg"],
		"drag_grass_step": ["drag/grass_step_01.ogg", "drag/grass_step_02.ogg", "drag/grass_step_03.ogg", "drag/grass_step_04.ogg"],
		"drag_grass_brush": ["drag/grass_brush_01.ogg", "drag/grass_brush_02.ogg"],
		"drag_snow_step": ["drag/snow_step_01.ogg", "drag/snow_step_02.ogg", "drag/snow_step_03.ogg", "drag/snow_step_04.ogg"],
		"drag_wood_step": ["drag/wood_step_01.ogg", "drag/wood_step_02.ogg", "drag/wood_step_03.ogg"],
		"drag_wood_creak": ["drag/wood_creak_01.ogg", "drag/wood_creak_02.ogg"],
		"drag_metal_step": ["drag/metal_step_01.ogg", "drag/metal_step_02.ogg", "drag/metal_step_03.ogg"],

		"thud_heavy": ["sfx/thud_heavy_01.ogg", "sfx/thud_heavy_02.ogg", "sfx/thud_heavy_03.ogg", "sfx/thud_leather.ogg"],
		"jump": ["sfx/jump_01.ogg", "sfx/jump_02.ogg", "sfx/jump_03.ogg"],
		"whoosh_swing": ["sfx/whoosh_swing.ogg"],
		"melee_swing": ["sfx/melee_swing_01.ogg", "sfx/melee_swing_02.ogg", "sfx/melee_swing_03.ogg", "sfx/melee_swing_04.ogg", "sfx/whoosh_swing.ogg"],
		"melee_hit_wood": ["sfx/melee_hit_wood_01.ogg", "sfx/melee_hit_wood_02.ogg", "sfx/melee_hit_wood_03.ogg", "sfx/bonk_wood_01.ogg"],
		"melee_hit_pan": ["sfx/melee_hit_pan_01.ogg", "sfx/melee_hit_pan_02.ogg", "sfx/melee_hit_pan_03.ogg"],
		"melee_hit_heavy": ["sfx/melee_hit_heavy_01.ogg", "sfx/melee_hit_heavy_02.ogg"],
		"hurt": ["sfx/hurt_01.ogg", "sfx/hurt_02.ogg", "sfx/hurt_03.ogg"],
		"crumble_warn": ["sfx/crumble_01.ogg", "sfx/crumble_02.ogg"],
		"crumble_break": ["sfx/crumble_break_01.ogg", "sfx/crumble_break_02.ogg"],
		"creak": ["sfx/creak_01.ogg", "sfx/creak_02.ogg", "sfx/creak_03.ogg"],
		"boat_wheel_grab": ["sfx/boat_wheel_grab.ogg"],
		"boat_wheel_creak": ["sfx/boat_wheel_creak.ogg"],
		"water_splash": ["sfx/water_splash_01.ogg", "sfx/water_splash_02.ogg"],
		"whoosh_roll": ["sfx/whoosh_roll.ogg"],
		"biter_latch": ["sfx/biter_latch_01.ogg", "sfx/biter_latch_02.ogg"],
		"biter_smash": ["sfx/biter_smash_01.ogg", "sfx/biter_smash_02.ogg"],
		"splat": ["sfx/splat_01.ogg", "sfx/splat_02.ogg"],
		"bonk": ["sfx/bonk_bell_01.ogg", "sfx/bonk_bell_02.ogg", "sfx/bonk_wood_01.ogg"],
		"wall_shatter": ["sfx/wall_shatter_01.ogg", "sfx/wall_shatter_02.ogg"],
		"geyser_blast": ["sfx/geyser_blast_01.ogg", "sfx/geyser_blast_02.ogg"],
		"sweeper_yeet": ["sfx/sweeper_yeet_01.ogg", "sfx/sweeper_yeet_02.ogg"],
		"slip": ["sfx/slip_slide.ogg"],
		"spring": ["sfx/spring_boing.ogg"],
		"death_pop": ["sfx/death_pop.ogg"],
		"water_rip": ["sfx/water_rip.ogg"],
		"pickup_weapon": ["sfx/pickup_weapon.ogg"],
		"portal_warp": ["sfx/portal_warp.ogg"],

		"pickup_ed_pill": ["jingles/pickup_ed_pill.ogg"],
		"pickup_wank_it": ["jingles/pickup_wank_it.ogg"],
		"portal_powerup": ["jingles/portal_powerup.ogg"],
		"checkpoint": ["jingles/checkpoint_01.ogg", "jingles/checkpoint_02.ogg", "jingles/checkpoint_03.ogg"],
		"persona_card": ["jingles/persona_card.ogg"],
		"summit": ["jingles/summit_01.ogg", "jingles/summit_02.ogg"],
		"heal": ["jingles/heal_chime_01.ogg", "jingles/heal_chime_02.ogg"],
		"cutscene_cue": ["jingles/cutscene_cue_01.ogg", "jingles/cutscene_cue_02.ogg"],

		"vo_start": ["voiceover/begin.ogg", "voiceover/ready.ogg", "voiceover/prepare.ogg"],
		"vo_combo": ["voiceover/combo.ogg"],
		"vo_death": ["voiceover/game_over.ogg", "voiceover/you_lose.ogg", "voiceover/loser.ogg"],
		"vo_win": ["voiceover/you_win.ogg", "voiceover/winner.ogg", "voiceover/flawless.ogg"],

		"ui_click": ["ui/click_01.ogg", "ui/click_02.ogg"],
		"ui_open": ["ui/menu_open.ogg"],
		"ui_close": ["ui/menu_close.ogg"],
		"ui_select": ["ui/select.ogg"],
		"ui_switch": ["ui/switch.ogg"],
		"ui_toggle_on": ["ui/toggle_on.ogg"],
		"ui_toggle_off": ["ui/toggle_off.ogg"],
		"ui_confirm": ["ui/confirm.ogg"],
		"ui_hover": ["ui/hover_01.ogg", "ui/hover_02.ogg"],
		"ui_back": ["ui/back.ogg"],

		"young_squeak": [
			"voice_age/young/squeak_01.wav", "voice_age/young/squeak_02.wav",
			"voice_age/young/squeak_03.wav", "voice_age/young/squeak_04.wav", "voice_age/young/squeak_05.wav"
		],
		"young_effort": [
			"voice_age/young/effort_01.wav", "voice_age/young/effort_02.wav", "voice_age/young/effort_03.wav"
		],
		"young_hurt": [
			"voice_age/young/hurt_01.wav", "voice_age/young/hurt_02.wav"
		],
		"adult_grunt": [
			"voice_age/adult/grunt_01.wav", "voice_age/adult/grunt_02.wav",
			"voice_age/adult/grunt_03.wav", "voice_age/adult/grunt_04.wav"
		],
		"adult_leg_heave": [
			"voice_age/adult/leg_heave_01.wav", "voice_age/adult/leg_heave_02.wav",
			"voice_age/adult/leg_heave_03.wav", "voice_age/adult/leg_heave_04.wav"
		],
		"adult_hurt": [
			"voice_age/adult/hurt_01.wav", "voice_age/adult/hurt_02.wav"
		],
		"old_grunt": [
			"voice_age/old/grunt_01.wav", "voice_age/old/grunt_02.wav", "voice_age/old/grunt_03.wav"
		],
	}

	for key: String in bank_defs.keys():
		var streams: Array[AudioStream] = []
		var rel_list: Array = bank_defs[key]
		for rel_var in rel_list:
			var stream := _load_stream("%s/%s" % [AUDIO_ROOT, str(rel_var)])
			if stream != null:
				streams.append(stream)
		_banks[key] = streams


func reload_voice_packs() -> int:
	_custom_voice.clear()
	var total := 0
	for cat: String in ["grunts", "tumbles", "pain", "summit"]:
		var list: Array[AudioStream] = []
		var dir_res := "%s/%s" % [VOICE_ROOT, cat]
		var abs_dir := ProjectSettings.globalize_path(dir_res)
		var dir := DirAccess.open(abs_dir)
		if dir != null:
			dir.list_dir_begin()
			var fn := dir.get_next()
			while not fn.is_empty():
				if not dir.current_is_dir():
					var low := fn.to_lower()
					if low.ends_with(".ogg") or low.ends_with(".wav") or low.ends_with(".mp3"):
						var st := _load_stream("%s/%s" % [dir_res, fn])
						if st != null:
							list.append(st)
							total += 1
				fn = dir.get_next()
			dir.list_dir_end()
		_custom_voice[cat] = list
	return total


func _load_stream(res_path: String) -> AudioStream:
	if ResourceLoader.exists(res_path):
		var loaded := load(res_path) as AudioStream
		if loaded != null:
			return loaded
	var abs_path := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var low := abs_path.to_lower()
	if low.ends_with(".ogg"):
		return AudioStreamOggVorbis.load_from_file(abs_path)
	if low.ends_with(".wav"):
		return AudioStreamWAV.load_from_file(abs_path)
	if low.ends_with(".mp3"):
		return AudioStreamMP3.load_from_file(abs_path)
	return null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_V:
			if ke.shift_pressed:
				var cnt := reload_voice_packs()
				play_ui("confirm")
				if cnt > 0:
					play_custom_voice("grunts", 1.0)
				else:
					play_checkpoint(false)
			else:
				toggle_mute()
			get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return

	# Tick cooldowns
	for k: String in _cooldowns.keys():
		var rem := float(_cooldowns[k]) - delta
		if rem <= 0.0:
			_cooldowns.erase(k)
		else:
			_cooldowns[k] = rem

	_step_player_surface_audio(delta)


func _step_player_surface_audio(delta: float) -> void:
	if _tracked_player == null or not is_instance_valid(_tracked_player):
		var tree := get_tree()
		if tree != null and tree.current_scene != null:
			_tracked_player = tree.current_scene.get_node_or_null("BrokenLegPlayer") as Node3D
		if _tracked_player == null or not is_instance_valid(_tracked_player):
			return

	# Pause dragging sounds while in Title Screen or death states
	if _tracked_player.has_method("get_player_state"):
		var st := int(_tracked_player.get_player_state())
		if st != 0 and st != 3: # 0 = CLIMBING, 3 = AFTERLIFE_FERRY
			_prev_torso_vy = 0.0
			_prev_foot_vy = 0.0
			return

	var torso := _tracked_player.get_node_or_null("Torso") as RigidBody3D
	if not is_instance_valid(torso) or not torso.visible:
		return

	var t_vel := torso.linear_velocity
	if not t_vel.is_finite():
		return

	# 1. Heavy landing / impact thud detection on Torso & GiantFoot
	if _prev_torso_vy < -6.2 and t_vel.y > -1.8:
		var impact_strength := clampf((absf(_prev_torso_vy) - 5.5) / 14.0, 0.25, 1.0)
		play_bank("thud_heavy", lerpf(-10.0, -2.0, impact_strength), _rng.randf_range(0.86, 1.06), 0.16)
	_prev_torso_vy = t_vel.y

	var foot := _tracked_player.get_node_or_null("GiantFoot") as RigidBody3D
	var foot_horiz_spd := 0.0
	if is_instance_valid(foot) and foot.visible and foot.linear_velocity.is_finite():
		var f_vel := foot.linear_velocity
		foot_horiz_spd = Vector2(f_vel.x, f_vel.z).length()
		if _prev_foot_vy < -6.8 and f_vel.y > -1.8:
			var f_str := clampf((absf(_prev_foot_vy) - 6.0) / 14.0, 0.2, 1.0)
			play_bank("thud_heavy", lerpf(-11.0, -3.5, f_str), _rng.randf_range(0.76, 0.94), 0.18)
		_prev_foot_vy = f_vel.y

	# 2. Rhythmic surface-aware footsteps & 3rd-leg dragging (ONLY when grounded & moving!)
	var horiz_spd := Vector2(t_vel.x, t_vel.z).length()
	var grounded_ish := absf(t_vel.y) < 3.6
	if grounded_ish and horiz_spd > 0.85:
		_drag_step_timer -= delta
		if _drag_step_timer <= 0.0:
			var cadence := clampf(0.42 - horiz_spd * 0.024, 0.16, 0.40)
			_drag_step_timer = cadence
			var vol := lerpf(-16.0, -7.5, clampf(horiz_spd / 9.5, 0.0, 1.0))
			play_bank(_surface_step_bank(), vol, _rng.randf_range(0.88, 1.14), 0.12)
	else:
		_drag_step_timer = minf(_drag_step_timer, 0.08)

	# 3. Secondary 3rd-leg scrape / grass brush / wood creak when hauling the giant leg!
	if grounded_ish and foot_horiz_spd > 1.35:
		_scrape_step_timer -= delta
		if _scrape_step_timer <= 0.0:
			_scrape_step_timer = clampf(0.58 - foot_horiz_spd * 0.025, 0.26, 0.56)
			var scrape_bank := _surface_scrape_bank()
			if not scrape_bank.is_empty():
				var vol2 := lerpf(-18.0, -10.5, clampf(foot_horiz_spd / 10.0, 0.0, 1.0))
				play_bank(scrape_bank, vol2, _rng.randf_range(0.82, 1.10), 0.22)
	else:
		_scrape_step_timer = minf(_scrape_step_timer, 0.12)

	# 4. Expressive age-stage movement vocals:
	#    Young = high-pitched chipmunk squeaks when scampering;
	#    Adult/Old = deep guttural grunts & oofs when hauling the giant 3rd leg!
	_vocal_move_timer = maxf(0.0, _vocal_move_timer - delta)
	if _vocal_move_timer <= 0.0 and grounded_ish:
		if _age_stage == 0 and horiz_spd > 4.2:
			play_age_vocal("move", 0.65)
			_vocal_move_timer = _rng.randf_range(2.2, 3.8)
		elif _age_stage >= 1 and (foot_horiz_spd > 1.85 or horiz_spd > 2.4):
			play_age_vocal("leg_heave", 0.78)
			_vocal_move_timer = _rng.randf_range(1.45, 2.55)


func _surface_step_bank() -> String:
	match _surface:
		"stone": return "drag_stone_step"
		"snow": return "drag_snow_step"
		"wood": return "drag_wood_step"
		"metal": return "drag_metal_step"
		_: return "drag_grass_step"


func _surface_scrape_bank() -> String:
	match _surface:
		"stone": return "drag_stone_scrape"
		"wood": return "drag_wood_creak"
		"grass": return "drag_grass_brush"
		_: return ""


# --- Public High-Level Audio API ---

func set_surface_for_level(level_id: String) -> void:
	var low := level_id.to_lower()
	if low.contains("snow") or low.contains("frost") or low.contains("alps"):
		_surface = "snow"
	elif low.contains("tokyo") or low.contains("escalator") or low.contains("valhalla"):
		_surface = "metal"
	elif low.contains("duat") or low.contains("boat") or low.contains("afterlife"):
		_surface = "wood"
	elif low.contains("grass") or low.contains("beanstalk") or low.contains("mars") or low.contains("mustard"):
		_surface = "grass"
	else:
		_surface = "stone" # Egypt, San Francisco, Great Wall, Olympus, Volcano


func set_surface(surface_name: String) -> void:
	_surface = surface_name


func set_age_stage(stage: int) -> void:
	_age_stage = clampi(stage, 0, 2)


func play_age_vocal(kind: String = "effort", chance: float = 1.0) -> void:
	if _rng.randf() > chance:
		return
	if _age_stage == 0:
		# Young boy: high-pitched squeaker / chipmunk yelps & tiny grunts
		match kind:
			"hurt":
				play_bank("young_hurt", -3.0, _rng.randf_range(0.96, 1.18), 0.28, "voice")
			"move":
				play_bank("young_squeak", -6.0, _rng.randf_range(0.98, 1.22), 0.45, "voice")
			_:
				play_bank("young_effort", -4.5, _rng.randf_range(0.96, 1.20), 0.28, "voice")
	elif _age_stage == 2:
		# Old man: extra-deep raspy gravelly grunts
		match kind:
			"hurt":
				play_bank("adult_hurt", -2.5, _rng.randf_range(0.76, 0.88), 0.30, "voice")
			_:
				var bank := "old_grunt" if _rng.randf() < 0.72 else "adult_leg_heave"
				play_bank(bank, -2.5, _rng.randf_range(0.80, 0.94), 0.36, "voice")
	else:
		# Adult man: deep guttural chesty grunts & oofs (especially when moving the giant leg!)
		match kind:
			"hurt":
				play_bank("adult_hurt", -2.0, _rng.randf_range(0.86, 1.02), 0.28, "voice")
			"leg_heave":
				var bank := "adult_leg_heave" if _rng.randf() < 0.72 else "adult_grunt"
				play_bank(bank, -2.5, _rng.randf_range(0.84, 1.02), 0.36, "voice")
			_:
				play_bank("adult_grunt", -2.8, _rng.randf_range(0.86, 1.04), 0.30, "voice")


func toggle_mute() -> void:
	_muted = not _muted
	var bus_idx := AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, _muted)


func is_muted() -> bool:
	var bus_idx := AudioServer.get_bus_index("Master")
	return bus_idx >= 0 and AudioServer.is_bus_mute(bus_idx)


func set_bus_volume_db(bus_name: String, db: float) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, clampf(db, -36.0, 6.0))


func play_bank(bank_key: String, volume_db: float = -4.0, pitch: float = 1.0, cooldown: float = 0.05, bus_kind: String = "sfx") -> void:
	if cooldown > 0.0 and _cooldowns.has(bank_key):
		return
	var list: Array = _banks.get(bank_key, [])
	if list.is_empty():
		return
	var stream := list[_rng.randi() % list.size()] as AudioStream
	if stream == null:
		return
	if cooldown > 0.0:
		_cooldowns[bank_key] = cooldown

	var pool: Array[AudioStreamPlayer] = _sfx_pool
	if bus_kind == "ui":
		pool = _ui_pool
	elif bus_kind == "voice":
		pool = _voice_pool

	var player := _pick_player(pool)
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch, 0.5, 2.0)
	player.play()


func play_custom_voice(category: String, chance: float = 1.0) -> bool:
	if _rng.randf() > chance:
		return false
	var list: Array = _custom_voice.get(category, [])
	if list.is_empty():
		return false
	var stream := list[_rng.randi() % list.size()] as AudioStream
	if stream == null:
		return false
	var player := _pick_player(_voice_pool)
	player.stream = stream
	player.volume_db = -1.0
	player.pitch_scale = _rng.randf_range(0.94, 1.07)
	player.play()
	return true


func play_jump(is_charged: bool = false) -> void:
	var j_pitch := _rng.randf_range(1.22, 1.42) if _age_stage == 0 else (_rng.randf_range(0.76, 0.92) if is_charged else _rng.randf_range(0.88, 1.04))
	play_bank("jump", -5.5 if is_charged else -8.0, j_pitch, 0.14)
	play_bank("whoosh_swing", -7.0, _rng.randf_range(0.9, 1.1), 0.14)
	if not play_custom_voice("grunts", 0.55):
		play_age_vocal("leg_heave" if (is_charged and _age_stage >= 1) else "effort", 0.85)


func play_roll() -> void:
	play_bank("whoosh_roll", -5.0, _rng.randf_range(1.12, 1.28) if _age_stage == 0 else _rng.randf_range(0.88, 1.05), 0.18)
	play_age_vocal("effort", 0.72)


func play_ledge_hook() -> void:
	play_bank("drag_stone_hook", -5.5, _rng.randf_range(0.88, 1.10), 0.22)
	play_age_vocal("leg_heave", 0.65)


func play_biter_latch() -> void:
	play_bank("biter_latch", -3.0, _rng.randf_range(0.9, 1.15), 0.15)
	play_bank("splat", -6.0, _rng.randf_range(0.95, 1.2), 0.15)
	if not play_custom_voice("pain", 0.75):
		play_age_vocal("hurt", 0.92)


func play_biter_smash() -> void:
	play_bank("biter_smash", -1.5, _rng.randf_range(0.88, 1.08), 0.10)
	play_bank("splat", -4.5, _rng.randf_range(0.85, 1.1), 0.10)
	if _rng.randf() < 0.28:
		play_bank("vo_combo", -5.5, 1.0, 2.5, "voice")


func play_patrol_bonk() -> void:
	play_bank("bonk", -3.0, _rng.randf_range(0.85, 1.18), 0.16)


func play_boulder_hit() -> void:
	play_bank("thud_heavy", -1.0, _rng.randf_range(0.75, 0.92), 0.18)
	play_bank("bonk", -4.5, _rng.randf_range(0.72, 0.88), 0.18)


func play_wall_shatter() -> void:
	play_bank("wall_shatter", -1.5, _rng.randf_range(0.88, 1.08), 0.15)


func play_geyser_blast() -> void:
	play_bank("geyser_blast", -3.0, _rng.randf_range(0.92, 1.12), 0.25)


func play_sweeper_yeet() -> void:
	play_bank("sweeper_yeet", -2.0, _rng.randf_range(0.88, 1.12), 0.20)


func play_slip() -> void:
	play_bank("slip", -5.5, _rng.randf_range(0.92, 1.12), 0.55)


func play_spring_boing() -> void:
	play_bank("spring", -3.5, _rng.randf_range(0.95, 1.12), 0.18)


func play_melee_swing(subtle: bool = false) -> void:
	var vol := -9.5 if subtle else -3.5
	var cd := 0.32 if subtle else 0.14
	play_bank("melee_swing", vol, _rng.randf_range(0.92, 1.16), cd)
	play_age_vocal("leg_heave" if subtle else "effort", 0.70)


func play_melee_hit(weapon_id: String = "slap_stick", is_kill: bool = false) -> void:
	var wid := weapon_id.to_lower()
	if wid.contains("pan"):
		play_bank("melee_hit_pan", -1.5, _rng.randf_range(0.92, 1.12), 0.10)
	elif wid.contains("mallet") or wid.contains("hammer"):
		play_bank("melee_hit_heavy", -1.0, _rng.randf_range(0.84, 1.02), 0.10)
	else:
		play_bank("melee_hit_wood", -1.5, _rng.randf_range(0.90, 1.14), 0.10)
	if is_kill:
		play_bank("biter_smash", -2.5, _rng.randf_range(0.92, 1.08), 0.12)
		if _rng.randf() < 0.25:
			play_bank("vo_combo", -5.5, 1.0, 2.5, "voice")


func play_hurt() -> void:
	play_bank("hurt", -2.5, _rng.randf_range(0.88, 1.08), 0.22)
	if not play_custom_voice("pain", 0.65):
		play_age_vocal("hurt", 0.90)


func play_heal() -> void:
	play_bank("heal", -5.5, _rng.randf_range(0.97, 1.05), 0.35, "ui")


func play_crumble(is_break: bool = false) -> void:
	if is_break:
		play_bank("crumble_break", -3.0, _rng.randf_range(0.86, 1.08), 0.22)
	else:
		play_bank("crumble_warn", -6.0, _rng.randf_range(0.90, 1.12), 0.35)


func play_seesaw_creak() -> void:
	play_bank("creak", -9.0, _rng.randf_range(0.82, 1.12), 0.85)


func play_boat_wheel(grabbed: bool = true) -> void:
	play_bank("boat_wheel_grab", -4.5, 1.06 if grabbed else 0.88, 0.20)
	play_bank("boat_wheel_creak", -7.5, _rng.randf_range(0.90, 1.08), 0.25)


func play_water_splash() -> void:
	play_bank("water_splash", -2.0, _rng.randf_range(0.88, 1.08), 0.35)
	play_bank("water_rip", -3.5, _rng.randf_range(0.92, 1.06), 0.35)


func play_cutscene_cue() -> void:
	play_bank("cutscene_cue", -4.5, 1.0, 0.80, "ui")


func play_pickup(kind: String) -> void:
	match kind:
		"ed_pill":
			play_bank("pickup_ed_pill", -3.0, 1.0, 0.15)
		"wank_it":
			play_bank("pickup_wank_it", -3.0, 1.0, 0.15)
		"weapon":
			play_bank("pickup_weapon", -3.0, _rng.randf_range(0.95, 1.1), 0.15)
		"portal":
			play_bank("portal_warp", -2.5, 1.0, 0.25)
			play_bank("portal_powerup", -3.5, 1.0, 0.25)
		_:
			play_bank("ui_confirm", -4.0, 1.0, 0.12)


func play_checkpoint(is_summit: bool = false) -> void:
	if is_summit:
		play_summit()
		return
	play_bank("checkpoint", -3.5, _rng.randf_range(0.96, 1.05), 0.4, "ui")
	play_bank("persona_card", -4.5, 1.0, 0.4, "ui")


func play_summit() -> void:
	play_bank("summit", -2.0, 1.0, 1.5, "ui")
	if not play_custom_voice("summit", 1.0):
		play_bank("vo_win", -3.5, 1.0, 2.0, "voice")


func play_death(is_water: bool = false) -> void:
	if is_water:
		play_bank("water_rip", -2.0, _rng.randf_range(0.88, 1.05), 0.4)
		play_bank("splat", -3.0, 0.85, 0.4)
	else:
		play_bank("death_pop", -2.0, _rng.randf_range(0.9, 1.08), 0.4)
		play_bank("splat", -3.5, _rng.randf_range(0.85, 1.1), 0.4)
	if not play_custom_voice("tumbles", 0.85):
		if _rng.randf() < 0.45:
			play_bank("vo_death", -4.5, 1.0, 2.0, "voice")


func play_level_start() -> void:
	play_bank("ui_switch", -5.0, 1.0, 0.2, "ui")
	if _rng.randf() < 0.6:
		play_bank("vo_start", -5.5, 1.0, 1.5, "voice")


func play_ui(kind: String = "click") -> void:
	var key := "ui_%s" % kind
	if not _banks.has(key):
		key = "ui_click"
	play_bank(key, -6.0, _rng.randf_range(0.96, 1.04), 0.04, "ui")


func _pick_player(pool: Array[AudioStreamPlayer]) -> AudioStreamPlayer:
	for p: AudioStreamPlayer in pool:
		if not p.playing:
			return p
	return pool[0]


# --- Crossfading Orchestral Music Engine ---

func _get_music_stream(index: int) -> AudioStream:
	if index < 0 or index >= MUSIC_PLAYLIST.size():
		return null
	if _music_streams.has(index):
		return _music_streams[index] as AudioStream
	var entry: Dictionary = MUSIC_PLAYLIST[index]
	var filename := str(entry.get("file", ""))
	if filename.is_empty():
		return null
	var res_path := "%s/%s" % [MUSIC_ROOT, filename]
	var stream := _load_stream(res_path)
	if stream != null:
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		elif stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		_music_streams[index] = stream
	return stream


func _get_active_music_player() -> AudioStreamPlayer:
	return _music_a if _music_active_is_a else _music_b


func _get_inactive_music_player() -> AudioStreamPlayer:
	return _music_b if _music_active_is_a else _music_a


func _emit_music_state() -> void:
	var st := get_music_state()
	music_state_changed.emit(
		str(st["title"]),
		str(st["composer"]),
		bool(st["is_paused"]),
		int(st["track_idx"]),
		int(st["track_count"])
	)


func play_music_track(index: int, crossfade: float = 1.0) -> void:
	var count := MUSIC_PLAYLIST.size()
	if count <= 0:
		return
	var wrapped_idx := posmod(index, count)
	_music_current_idx = wrapped_idx
	_music_user_paused = false

	var stream := _get_music_stream(wrapped_idx)
	if stream == null or _music_a == null or _music_b == null:
		_emit_music_state()
		return

	var old_player := _get_active_music_player()
	if old_player.playing and old_player.stream == stream and not old_player.stream_paused:
		_emit_music_state()
		return

	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
		_music_tween = null

	var new_player := _get_inactive_music_player()
	new_player.stop()
	new_player.stream = stream
	new_player.stream_paused = false

	var fade_dur := maxf(0.0, crossfade)
	if fade_dur <= 0.02:
		old_player.stop()
		new_player.volume_db = 0.0
		new_player.play()
		_music_active_is_a = not _music_active_is_a
		_emit_music_state()
		return

	new_player.volume_db = -36.0
	new_player.play()
	_music_active_is_a = not _music_active_is_a

	_music_tween = create_tween()
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.set_parallel(true)
	_music_tween.tween_property(new_player, "volume_db", 0.0, fade_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if old_player.playing:
		_music_tween.tween_property(old_player, "volume_db", -36.0, fade_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_music_tween.chain().tween_callback(old_player.stop)

	_emit_music_state()


func play_music_for_context(context: String) -> void:
	var ctx := context.strip_edges().to_lower()
	var target_idx := -1
	for i in range(MUSIC_PLAYLIST.size()):
		if str(MUSIC_PLAYLIST[i].get("context", "")).to_lower() == ctx:
			target_idx = i
			break
	if target_idx < 0:
		return

	if _music_user_paused:
		if _music_current_idx != target_idx:
			_music_current_idx = target_idx
			if _music_a != null:
				_music_a.stop()
			if _music_b != null:
				_music_b.stop()
			_emit_music_state()
		return

	var active := _get_active_music_player()
	if _music_current_idx == target_idx and active != null and active.playing and not active.stream_paused:
		return

	play_music_track(target_idx, 1.2)


func music_next_track() -> void:
	if MUSIC_PLAYLIST.is_empty():
		return
	play_music_track(_music_current_idx + 1, 0.8)


func music_prev_track() -> void:
	if MUSIC_PLAYLIST.is_empty():
		return
	play_music_track(_music_current_idx - 1, 0.8)


func music_toggle_pause() -> void:
	if _music_a == null or _music_b == null:
		return

	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
		_music_tween = null

	var active := _get_active_music_player()
	var inactive := _get_inactive_music_player()
	inactive.stop()

	if not _music_user_paused:
		_music_user_paused = true
		if active.playing:
			active.stream_paused = true
		_emit_music_state()
	else:
		_music_user_paused = false
		var target_stream := _get_music_stream(_music_current_idx)
		if active.stream == target_stream and active.stream_paused:
			active.volume_db = 0.0
			active.stream_paused = false
			_emit_music_state()
		else:
			play_music_track(_music_current_idx, 0.8)


func set_music_volume_linear(val: float) -> void:
	var bus_idx := AudioServer.get_bus_index("Music")
	if bus_idx < 0:
		return
	var clamped := clampf(val, 0.0, 1.0)
	if clamped <= 0.001:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		AudioServer.set_bus_volume_db(bus_idx, lerpf(MUSIC_MIN_DB, MUSIC_MAX_DB, clamped))


func get_music_volume_linear() -> float:
	var bus_idx := AudioServer.get_bus_index("Music")
	if bus_idx < 0 or AudioServer.is_bus_mute(bus_idx):
		return 0.0
	var db := AudioServer.get_bus_volume_db(bus_idx)
	return clampf(inverse_lerp(MUSIC_MIN_DB, MUSIC_MAX_DB, db), 0.0, 1.0)


func get_music_state() -> Dictionary:
	var count := MUSIC_PLAYLIST.size()
	if count <= 0:
		return {
			"id": "",
			"context": "",
			"title": "No Music",
			"composer": "",
			"is_paused": _music_user_paused,
			"track_idx": 0,
			"track_count": 0,
		}
	var idx := clampi(_music_current_idx, 0, count - 1)
	var entry: Dictionary = MUSIC_PLAYLIST[idx]
	return {
		"id": str(entry.get("id", "")),
		"context": str(entry.get("context", "")),
		"title": str(entry.get("title", "Soundtrack")),
		"composer": str(entry.get("composer", "")),
		"is_paused": _music_user_paused,
		"track_idx": idx,
		"track_count": count,
	}
