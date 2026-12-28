extends "res://scenes/levels/sculpted_level_base.gd"

## Adult Map 2: Level 12 — Inside the Internet (Mt. Motherboard)
## Built on SculptedLevelBase with ONE seamless 380m x 520m continuous PCB
## Motherboard mountain heightfield (`build_full_mountain`) + grounded cyber
## hardware scenery (`InternetSceneryKit.populate_internet_world`) +
## Internet Vista Landmarks (`InternetSceneryKit.spawn_internet_vista_landmarks`)
## + ALL 12 Sculpted Meme Legends (`MemeNpcKit.spawn_meme_npc`)!
##
## Features:
##   - Act 1 (0m -> 24m): Modem Port Start Plaza with Ethernet Arch, Gold-Trace
##     Switchback (Long John Silver, Draxx & Sklounst Duo), 10m Heatsink
##     Swing-Hook Wall with bolted gold-trace crossbars -> CP1 Modem Plaza.
##   - Act 2 (24m -> 52m): 14m Open-Sky RGB GPU-Fan Elevator (zero top bar!),
##     Narrow Railed Buffering/Lag Headwind Treadmill Bridge over carved 38m 404
##     pit + Pop-Up Ad Wall Piston, GPU Rig Plaza (Tazerface 420, Hex Head Glitch,
##     Buff Shrek + ED Pill) -> CP2 GPU Overclock Deck.
##   - Act 3 (52m -> 84m): Carved 40m Buffering Ring Carousel Chasm, Spinning
##     Fiber-Optic Cylinder Roller over its own carved 40m pit, Deep Web Server
##     Alley (Rubber Johnny, Oil Can Maniac, Wololo Monk, Ram Ranch Cowboys +
##     Wank It pickup), 16m Motherboard Pylon Swing-Hook Wall -> CP3 Deep Web
##     Firewall, plus the SOLE rare +1 Life Secret on the High Overclocked CPU
##     Balcony across a 36m drop via a 3-hook aerial pendulum swing!
##   - Act 4 (84m -> 114m): Narrow Railed Download Speed-Boost Treadmill Runway
##     launching across a carved 42m 404 pit, 4-Block Lag-Spike Phase-Block
##     Bridge over a carved chasm -> CP4 Cloud Gateway, final ascent guarded by
##     Jebediah Kerman, Mustard Dog Sage, & Jabba Trump Vance -> Golden Router
##     Summit crowned by a giant glowing Golden Wi-Fi Router Archway!

const MovingPlatformKit := preload("res://scenes/levels/moving_platform_kit.gd")
const PlatformThemeFactory := preload("res://scenes/levels/platform_theme_factory.gd")
const AdvancedObstacleKit := preload("res://scenes/levels/advanced_obstacle_kit.gd")
const ClimbableGrabPoint := preload("res://scenes/levels/climbable_grab_point.gd")
const InternetSceneryKit := preload("res://scenes/levels/internet_scenery_kit.gd")
const MemeNpcKit := preload("res://scenes/levels/meme_npc_kit.gd")
const GroundFoliageKit := preload("res://scenes/levels/ground_foliage_kit.gd")
const OneUpPickup := preload("res://scenes/levels/one_up_pickup.gd")
const WorldAtmosphereKit := preload("res://scenes/levels/world_atmosphere_kit.gd")

const THEME_ID := "internet"
const PLATFORM_THEME_ID := "tokyo"

const PCB_PATH_COLOR := Color(0.06, 0.24, 0.16)
const PCB_GOLD_TRACE_COLOR := Color(0.96, 0.78, 0.22)
const PCB_SHOULDER_COLOR := Color(0.14, 0.34, 0.24)
const PCB_SLOPE_COLOR := Color(0.05, 0.28, 0.17)
const PCB_CLIFF_COLOR := Color(0.16, 0.19, 0.24)
const PCB_STRATA_COLOR := Color(0.24, 0.29, 0.36)

const CYBER_CYAN := Color(0.10, 0.94, 1.0)
const CYBER_MAGENTA := Color(1.0, 0.18, 0.72)
const CYBER_GREEN := Color(0.16, 1.0, 0.56)
const ROUTER_GOLD := Color(0.98, 0.80, 0.24)

const MOUNTAIN_BOUNDS_MIN := Vector2(-190.0, -456.0)
const MOUNTAIN_BOUNDS_MAX := Vector2(190.0, 64.0)
const MIST_BASE_Y := -32.0
const SUMMIT_POS := Vector3(0.0, 114.0, -364.0)

var _mountain: RefCounted = null
var _chasms: Array = []
var _terrain_mat: Material = null
var _heatsink_mat: StandardMaterial3D = null
var _pcb_dark_mat: StandardMaterial3D = null
var _gold_trace_mat: StandardMaterial3D = null
var _cyan_glow_mat: StandardMaterial3D = null
var _magenta_glow_mat: StandardMaterial3D = null
var _green_glow_mat: StandardMaterial3D = null
var _router_antenna_mat: StandardMaterial3D = null
var _router_wifi_arcs: Array[Node3D] = []
var _pulse_time: float = 0.0


static func get_level_info() -> Dictionary:
	return {
		"id": "inside_the_internet",
		"name": "Inside the Internet (Mt. Motherboard)",
		"subtitle": "PCB highways, RGB gaming rigs, 404 chasms & all 12 Meme Legends — 114m to the Golden Router!",
		"mascot_name": "Cyber Sisyphus",
		"length_m": 360,
		"height_m": 114,
	}


func _process(delta: float) -> void:
	_pulse_time += delta
	if _router_antenna_mat != null:
		_router_antenna_mat.emission_energy_multiplier = 3.2 + 1.5 * sin(_pulse_time * 4.5)
	for i in range(_router_wifi_arcs.size()):
		var arc := _router_wifi_arcs[i]
		if is_instance_valid(arc):
			var phase := _pulse_time * 3.4 - float(i) * 0.75
			var s := 1.0 + 0.06 * sin(phase)
			arc.scale = Vector3(s, s, 1.0)


func _build_level() -> void:
	total_length = 360.0
	total_height = 114.0
	ground_friction = 0.90
	fall_below_path_margin = 18.0
	off_path_death_reason = "ERROR 404: BROKEN LEG NOT FOUND! DROPPED INTO THE VOID!"
	set_abyss_floor_y(-28.0)

	_init_shared_materials()

	# 0. ONE seamless 380m x 520m Continuous PCB Motherboard Massif
	_build_continuous_motherboard_mountain()

	# 1. Start Vista Plaza at (0, 0, 0) — 100% clean, facing the Golden Router Summit!
	build_start_plaza(_terrain_cfg({
		"pad_color": Color(0.08, 0.22, 0.16),
		"opening_sign": "WELCOME TO THE INTERNET — MT. MOTHERBOARD!\nSURVIVE ALL 12 MEME LEGENDS TO REACH THE GOLDEN ROUTER!",
	}))
	_build_start_plaza_ethernet_arch()

	# 2. Act 1 — Modem Port & Meme Feed (y: 0 -> 24m) -> Checkpoint 1: Modem Plaza
	_build_act_1_modem_port_and_meme_feed()

	# 3. Act 2 — GPU Heatsink & Gaming Rig District (y: 24 -> 52m) -> Checkpoint 2: GPU Overclock Deck
	_build_act_2_gpu_heatsink_and_rig_district()

	# 4. Act 3 — Deep Web & Dark-Alley Servers (y: 52 -> 84m) -> Checkpoint 3: Deep Web Firewall + Rare +1 Life
	_build_act_3_deep_web_and_server_alley()

	# 5. Act 4 — Overclocked Cloud Summit (y: 84 -> 114m) -> Checkpoint 4 & Golden Router Summit
	_build_act_4_overclocked_cloud_summit()

	# 6. Global Landmark: Giant Glowing Golden Wi-Fi Router Archway crowning Summit Plaza (grounded!)
	_build_golden_router_summit_landmark(SUMMIT_POS)

	# 7. Dense Grounded Internet Hardware World + Malware Pit Spikes + Vista Landmarks
	_build_internet_scenery_and_hazards()


func _init_shared_materials() -> void:
	_terrain_mat = make_terrain_shader_mat({
		"terrain_pattern": 8,
		"pbr_theme": "internet",
		"roughness": 0.48,
		"metallic": 0.24,
		"terrain_detail_scale": 0.65,
		"terrain_bump": 1.0,
		"terrain_accent": PCB_GOLD_TRACE_COLOR,
		"cliff_color": PCB_CLIFF_COLOR,
	})
	_heatsink_mat = make_mat(Color(0.20, 0.23, 0.28), 0.32, 0.84)
	_pcb_dark_mat = make_mat(Color(0.05, 0.22, 0.14), 0.42, 0.18)
	_gold_trace_mat = make_mat(ROUTER_GOLD, 0.24, 0.88, Color(0.95, 0.72, 0.16), 0.55)
	_cyan_glow_mat = make_mat(CYBER_CYAN, 0.16, 0.10, CYBER_CYAN, 3.2)
	_magenta_glow_mat = make_mat(CYBER_MAGENTA, 0.16, 0.10, CYBER_MAGENTA, 3.0)
	_green_glow_mat = make_mat(CYBER_GREEN, 0.18, 0.10, CYBER_GREEN, 2.8)
	_router_antenna_mat = make_mat(CYBER_CYAN, 0.14, 0.10, CYBER_CYAN, 3.6)


func _terrain_cfg(extra: Dictionary = {}) -> Dictionary:
	var cfg := {
		"material": _terrain_mat,
		"path_color": PCB_PATH_COLOR,
		"path_stripe_color": PCB_GOLD_TRACE_COLOR,
		"shoulder_color": PCB_SHOULDER_COLOR,
		"slope_color": PCB_SLOPE_COLOR,
		"cliff_color": PCB_CLIFF_COLOR,
		"strata_color": PCB_STRATA_COLOR,
		"guard_curb_height": 0.34,
		"wing_extent": 48.0,
		"abyss_drop": 40.0,
	}
	for k in extra.keys():
		cfg[k] = extra[k]
	return cfg


func _eval_mountain_y(x: float, z: float) -> float:
	if _mountain != null and _mountain.has_method("eval_y"):
		return float(_mountain.call("eval_y", x, z))
	return sample_surface_y(x, z)


func _spawn_grounded_meme_npc(x: float, z: float, npc_id: String, cfg: Dictionary = {}) -> Node3D:
	var gy := _eval_mountain_y(x, z)
	var npc := MemeNpcKit.spawn_meme_npc(_hazards_root, self, Vector3(x, gy + 0.05, z), npc_id, cfg)
	register_monster(npc)
	return npc


func _build_start_plaza_ethernet_arch() -> void:
	# Clean gold-trace curbs along the outer E/W borders of StartPlazaDeck (x = +/-8.88)
	# and glowing RJ45 port bollards at the south edge — zero overlap with spawn lane or sign!
	for sx in [-8.88, 8.88]:
		add_beveled_box(_props_root, Vector3(sx, 0.12, 0.0), Vector3(0.24, 0.24, 15.6), _gold_trace_mat, Vector3.ZERO, 0.04)
	for sx in [-8.4, 8.4]:
		add_beveled_box(_props_root, Vector3(sx, 0.48, 7.55), Vector3(0.68, 0.96, 0.68), _heatsink_mat, Vector3.ZERO, 0.06)
		add_beveled_box(_props_root, Vector3(sx, 1.00, 7.55), Vector3(0.76, 0.10, 0.76), _cyan_glow_mat, Vector3.ZERO, 0.02)

	# Glowing Ethernet RJ45 Gateway Arch framing the north exit of Start Vista Plaza (z = -7.8)
	var arch := Node3D.new()
	arch.name = "StartEthernetArch"
	arch.position = Vector3(0.0, 0.0, -7.8)
	_props_root.add_child(arch)

	for sx in [-6.8, 6.8]:
		add_beveled_box(arch, Vector3(sx, 4.4, 0.0), Vector3(1.1, 9.2, 1.2), _heatsink_mat, Vector3.ZERO, 0.08)
		add_beveled_box(arch, Vector3(sx, 4.4, 0.62), Vector3(0.22, 8.0, 0.10), _cyan_glow_mat, Vector3.ZERO, 0.02)
	add_beveled_box(arch, Vector3(0.0, 8.9, 0.0), Vector3(15.2, 1.15, 1.35), _heatsink_mat, Vector3.ZERO, 0.08)
	# 8 glowing gold RJ45 contact pins hanging across the underside of the Ethernet arch lintel!
	for i in range(8):
		var px := lerpf(-4.2, 4.2, float(i) / 7.0)
		add_beveled_box(arch, Vector3(px, 8.18, 0.0), Vector3(0.42, 0.42, 0.88), _gold_trace_mat, Vector3.ZERO, 0.03)
	# Green & amber Ethernet link-activity LEDs at the top corners
	add_sphere(arch, Vector3(-5.8, 9.2, 0.74), 0.30, _green_glow_mat)
	add_sphere(arch, Vector3(5.8, 9.2, 0.74), 0.30, _gold_trace_mat)


# ==============================================================================
# CONTINUOUS 380m x 520m PCB MOTHERBOARD MOUNTAIN HEIGHTFIELD
# ==============================================================================

func _build_continuous_motherboard_mountain() -> void:
	var path_chains: Array = [
		# Act 1: Gold-trace PCB switchback climbing east (+X) then north to 10m Heatsink Hook Wall
		{
			"width": 12.2,
			"waypoints": [
				Vector3(0.0, 0.0, -7.0),
				Vector3(12.0, 3.8, -20.0),
				Vector3(28.0, 8.2, -30.0),
				Vector3(27.0, 11.4, -44.0),
				Vector3(18.0, 14.0, -52.0),
			],
		},
		# Act 2A: Approach bus curving west from CP1 Modem Plaza -> GPU-Fan Elevator Waiting Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(18.0, 24.0, -73.0),
				Vector3(6.0, 27.2, -82.0),
				Vector3(-6.0, 30.0, -86.5),
			],
		},
		# Act 2B: Uphill PCIe ramp from GPU Rig Plaza -> CP2 GPU Overclock Deck
		# (Player MUST cross the narrow Buffering/Lag Headwind Treadmill Bridge over the 38m 404 Pit!)
		{
			"width": 11.0,
			"waypoints": [
				Vector3(-11.5, 45.0, -132.0),
				Vector3(-13.5, 48.8, -139.0),
				Vector3(-14.0, 52.0, -145.0),
			],
		},
		# Act 3: Deep Web Dark-Alley Server switchback from Roller Landing -> 16m Motherboard Pylon Base
		{
			"width": 13.0,
			"waypoints": [
				Vector3(-14.0, 56.0, -203.0),
				Vector3(-4.0, 60.0, -210.0),
				Vector3(4.0, 64.0, -216.0),
				Vector3(10.0, 68.0, -222.0),
			],
		},
		# Act 4A: Cloud Uplink bus from CP3 Deep Web Firewall -> Download Speed-Boost Launch Deck
		{
			"width": 12.0,
			"waypoints": [
				Vector3(10.0, 84.0, -247.0),
				Vector3(4.5, 87.5, -256.0),
				Vector3(0.0, 90.0, -264.0),
			],
		},
		# Act 4B: Final RGB Summit Highway from CP4 Cloud Gateway -> Golden Router Summit Plaza
		{
			"width": 13.4,
			"waypoints": [
				Vector3(0.0, 94.5, -323.0),
				Vector3(0.0, 101.0, -334.0),
				Vector3(0.0, 108.0, -345.0),
				Vector3(0.0, 114.0, -354.0),
			],
		},
	]

	var plateaus: Array = [
		# Start Plaza (dead-flat y = 0.0, zero sub-ground Z-fighting!)
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 11.0, "rz": 10.0, "cliff_transition": 0.30},
		# Act 1 Heatsink Hook Catch Terrace (bottom of 10m Hook Wall)
		{"pos": Vector3(18.0, 14.0, -52.0), "rx": 9.5, "rz": 8.0, "cliff_transition": 0.22},
		# Checkpoint 1 — Modem Plaza (top of 10m Hook Wall, y = 24m)
		{"pos": Vector3(18.0, 24.0, -67.0), "rx": 10.5, "rz": 9.2, "cliff_transition": 0.22},
		# Act 2 GPU-Fan Elevator Waiting Deck (bottom of 14m GPU Cliff, y = 30m)
		{"pos": Vector3(-6.0, 30.0, -86.5), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Act 2 GPU-Fan Top Deck (launch ledge for Narrow Buffering/Lag Headwind Bridge, y = 44m)
		{"pos": Vector3(-6.0, 44.0, -99.5), "rx": 9.2, "rz": 6.0, "cliff_transition": 0.22},
		# Act 2 GPU Rig Plaza (landing ledge + arena for Tazerface 420, Hex Head Glitch, Buff Shrek)
		{"pos": Vector3(-10.0, 44.6, -126.5), "rx": 12.5, "rz": 7.2, "cliff_transition": 0.22},
		# Checkpoint 2 — GPU Overclock Deck (y = 52m)
		{"pos": Vector3(-14.0, 52.0, -149.0), "rx": 10.5, "rz": 8.5, "cliff_transition": 0.22},
		# Act 3A Buffering Carousel Landing / Fiber-Optic Roller Staging Deck (y = 54.5m)
		{"pos": Vector3(-14.0, 54.5, -177.0), "rx": 8.5, "rz": 6.0, "cliff_transition": 0.22},
		# Act 3B Deep Web Server Alley Landing Deck (after Fiber-Optic Cylinder Roller, y = 56m)
		{"pos": Vector3(-14.0, 56.0, -201.5), "rx": 9.0, "rz": 6.0, "cliff_transition": 0.22},
		# Act 3 Motherboard Pylon Base Staging Terrace (bottom of 16m Pylon Wall, y = 68m)
		{"pos": Vector3(10.0, 68.0, -224.0), "rx": 9.5, "rz": 7.5, "cliff_transition": 0.22},
		# Checkpoint 3 — Deep Web Firewall (top of 16m Pylon Wall, y = 84m)
		{"pos": Vector3(10.0, 84.0, -240.0), "rx": 10.5, "rz": 9.0, "cliff_transition": 0.22},
		# Act 3 THE SOLE RARE +1 LIFE SECRET — High Overclocked CPU Balcony (east across 36m drop!)
		{"pos": Vector3(36.5, 92.5, -239.0), "rx": 5.6, "rz": 5.4, "cliff_transition": 0.20},
		# Act 4A Download Speed-Boost Launch Deck (y = 90m)
		{"pos": Vector3(0.0, 90.0, -264.0), "rx": 9.0, "rz": 5.5, "cliff_transition": 0.22},
		# Act 4B Download Landing / Lag-Spike Phase-Bridge Staging Deck (y = 90m)
		{"pos": Vector3(0.0, 90.0, -291.5), "rx": 8.5, "rz": 5.2, "cliff_transition": 0.22},
		# Checkpoint 4 — Cloud Gateway (north of Lag-Spike Phase-Bridge, y = 94.5m)
		{"pos": Vector3(0.0, 94.5, -318.5), "rx": 10.5, "rz": 6.5, "cliff_transition": 0.22},
		# Golden Router Summit Plaza (y = 114m)
		{"pos": SUMMIT_POS, "rx": 14.5, "rz": 13.5, "cliff_transition": 0.30},
	]

	# Carved 404 Chasms (every single one receives malware pit spikes + explicit abyss kill box!)
	_chasms = [
		# 1. Act 2: Carved 38m 404 Buffering Pit (under Headwind Treadmill Bridge)
		{"center": Vector3(-6.0, 44.0, -113.0), "rx": 14.5, "rz": 6.6, "depth": 38.0},
		# 2. Act 3: Carved 40m Buffering Ring Carousel Pit
		{"center": Vector3(-14.0, 53.0, -164.5), "rx": 18.0, "rz": 7.2, "depth": 40.0},
		# 3. Act 3: Carved 40m Fiber-Optic Cylinder Roller Pit
		{"center": Vector3(-14.0, 55.0, -189.5), "rx": 15.0, "rz": 6.6, "depth": 40.0},
		# 4. Act 3: Carved 36m Overclocked CPU Balcony Drop Gorge (beneath 3-Hook +1 Life swing!)
		{"center": Vector3(26.0, 84.0, -239.0), "rx": 4.8, "rz": 9.5, "depth": 36.0},
		# 5. Act 4: Carved 42m 404 Download Speed-Boost Pit
		{"center": Vector3(0.0, 90.5, -282.0), "rx": 16.0, "rz": 8.4, "depth": 42.0},
		# 6. Act 4: Carved 42m 404 Lag-Spike Phase-Block Pit
		{"center": Vector3(0.0, 92.0, -305.2), "rx": 17.5, "rz": 7.2, "depth": 42.0},
	]

	_mountain = build_full_mountain(path_chains, plateaus, _chasms, {
		"name": "MtMotherboard_FullMountain",
		"bounds_min": MOUNTAIN_BOUNDS_MIN,
		"bounds_max": MOUNTAIN_BOUNDS_MAX,
		"grid_x": 156,
		"grid_z": 248,
		"mist_base_y": MIST_BASE_Y,
		"seed": 4040,
		"ridge_amp": 22.0,
		"path_blend_width": 15.0,
		"shoulder_width": 1.6,
		"trail_crown": 0.04,
		"material": _terrain_mat,
		"path_color": PCB_PATH_COLOR,
		"shoulder_color": PCB_SHOULDER_COLOR,
		"slope_color": PCB_SLOPE_COLOR,
		"cliff_color": PCB_CLIFF_COLOR,
		"accent_color": PCB_GOLD_TRACE_COLOR,
	})


# ==============================================================================
# ACT 1: MODEM PORT & MEME FEED (y = 0m -> 24m)
# ==============================================================================

func _build_act_1_modem_port_and_meme_feed() -> void:
	# Meme Legends #1 & #2 patrolling the Gold-Trace PCB Switchback!
	_spawn_grounded_meme_npc(17.5, -24.5, "long_john_silver")
	_spawn_grounded_meme_npc(26.5, -39.5, "draxx_sklounst_duo")

	spawn_sign(
		_course_root,
		Vector3(24.6, 14.0, -50.2),
		"10m HEATSINK SWING-HOOK WALL!\nHOLD RMB TO GRAB -> WASD SWING -> SPACE LAUNCH!",
		-28.0
	)

	# 10m Sheer Heatsink Cliff cleanly embedded into the continuous PCB hillside (y = 14m -> 24m)
	build_sheer_cliff(
		Vector3(18.0, 14.0, -57.0),
		Vector3(18.0, 24.0, -59.0),
		14.0,
		9.0,
		_terrain_mat,
		_terrain_cfg({"name": "Act1_HeatsinkHookCliff", "seed": 4041, "lower_terrace_depth": 7.0})
	)

	# Brushed aluminum heatsink fins & vertical cyan trace rails framing the 10m wall
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(18.0 + sx, 19.0, -56.9), Vector3(1.4, 10.6, 1.6), _heatsink_mat)
		add_beveled_box(_props_root, Vector3(18.0 + sx, 19.0, -56.05), Vector3(0.20, 9.6, 0.10), _cyan_glow_mat)

	var intro_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(18.0, 14.0, -56.6),
		Vector3(0.0, 0.0, 1.0),
		10.0,
		PLATFORM_THEME_ID,
		{
			"name_prefix": "Act1HeatsinkHook",
			"first_y": 2.6,
			"step_y": 3.4,
			"zigzag_x": 1.65,
			"outset": 0.48,
			"grab_radius": 2.45,
		}
	)
	for gp in intro_hooks:
		register_grab_point(gp)
		# Bolted gold-trace crossbar aligned to the EXACT Y & Z of every hook!
		add_beveled_box(_props_root, Vector3(18.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(13.8, 0.42, 0.56), _gold_trace_mat)

	# Checkpoint 1 — Modem Plaza (y = 24m)
	add_checkpoint_plaza(1, "1. MODEM PLAZA", Vector3(18.0, 24.0, -67.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 9.0,
		"progress": 0.22,
		"mascot_accent": CYBER_CYAN,
		"mascot_quote": "DIAL-UP HANDSHAKE COMPLETE! YOU CLEARED THE HEATSINK WALL!",
		"cheer_quotes": [
			"DIAL-UP HANDSHAKE COMPLETE! YOU CLEARED THE HEATSINK WALL!",
			"GPU GAMING RIG DISTRICT & THE 14m RGB FAN ELEVATOR AHEAD!",
			"WATCH OUT FOR 404 CHASMS AND POP-UP ADS!",
		],
		"sign_text": "MODEM PLAZA — 24m\n14m RGB GPU-FAN ELEVATOR AHEAD!",
	}))


# ==============================================================================
# ACT 2: GPU HEATSINK & GAMING RIG DISTRICT (y = 24m -> 52m)
# ==============================================================================

func _build_act_2_gpu_heatsink_and_rig_district() -> void:
	# 14m Sheer GPU Heatsink Cliff cleanly embedded into the hillside (y = 30m -> 44m)
	build_sheer_cliff(
		Vector3(-6.0, 30.0, -92.0),
		Vector3(-6.0, 44.0, -93.4),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act2_GpuHeatsinkCliff", "seed": 4042, "lower_terrace_depth": 7.5})
	)

	# Flush upper step-off lip at y = 44.0 (front edge z = -92.0 -> 0.6m clearance from elevator deck)
	add_box(_course_root, Vector3(-6.0, 43.75, -92.8), Vector3(8.2, 0.5, 1.6), _heatsink_mat, Vector3.ZERO, true)

	# Side RGB Guide Rails ONLY — ZERO top bar above the elevator (100% open sky!)
	for sx in [-3.4, 3.4]:
		var rail_glow := _cyan_glow_mat if sx < 0.0 else _magenta_glow_mat
		add_beveled_box(_props_root, Vector3(-6.0 + sx, 37.0, -91.5), Vector3(0.45, 14.4, 0.45), _heatsink_mat)
		add_beveled_box(_props_root, Vector3(-6.0 + sx, 37.0, -91.22), Vector3(0.14, 14.0, 0.10), rail_glow)
		add_beveled_box(_props_root, Vector3(-6.0 + sx, 37.0, -88.9), Vector3(0.18, 14.0, 0.18), _gold_trace_mat)

	# 14m Open-Sky RGB GPU-Fan Vertical Elevator
	var lower_terrace_y := 30.0
	var upper_terrace_y := 44.0
	var lift_size := Vector3(5.6, 0.55, 5.0)
	var lift_vis := PlatformThemeFactory.make_deck_visual(PLATFORM_THEME_ID, lift_size, CYBER_CYAN)
	lift_vis.position.y = lift_size.y * 0.5
	# Glowing RGB GPU-Fan shroud ring underneath the deck
	add_torus(lift_vis, Vector3(0.0, -0.18, 0.0), 2.1, 0.12, _magenta_glow_mat)
	add_torus(lift_vis, Vector3(0.0, -0.22, 0.0), 1.2, 0.09, _cyan_glow_mat)

	var lift_origin_y := lower_terrace_y + lift_size.y * 0.5 + 0.04
	var lift_travel_h := (upper_terrace_y - lower_terrace_y) - lift_size.y
	var gpu_lift := MovingPlatformKit.spawn_elevator(
		_course_root,
		Vector3(-6.0, lift_origin_y, -88.9),
		lift_travel_h,
		lift_size,
		lift_vis,
		{
			"name": "RGB_GPU_FanElevator",
			"speed": 3.2,
			"pause_sec": 1.35,
			"phase": 0.0,
		}
	)
	register_moving_platform(gpu_lift)

	spawn_sign(
		_course_root,
		Vector3(-12.2, 30.0, -87.0),
		"RGB GPU-FAN ELEVATOR!\nRIDE THE OVERCLOCKED COOLER 14m UP!",
		24.0
	)

	# --- NARROW RAILED BUFFERING/LAG HEADWIND TREADMILL BRIDGE OVER CARVED 38m 404 PIT ---
	var headwind_bridge := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(-6.0, 43.92, -113.0),
		Vector3(4.6, 0.55, 14.4),
		Vector3(0.0, 0.0, 1.0),
		4.8,
		PLATFORM_THEME_ID,
		{
			"name": "BufferingLagHeadwindBridge",
			"mode": "slow",
			"add_side_rails": true,
		}
	)
	register_moving_platform(headwind_bridge)

	spawn_sign(
		_course_root,
		Vector3(-1.0, 44.0, -104.2),
		"BUFFERING LAG TREADMILL!\nFIGHT THE PACKET LOSS & DODGE THE POP-UP AD!",
		-22.0
	)
	# Explicit abyss kill volume deep beneath Chasm #1 (38m 404 Buffering Pit)
	add_abyss_kill_box(AABB(Vector3(-22.0, 6.0, -122.0), Vector3(32.0, 18.0, 18.0)))

	# Pop-Up Ad Wall Piston beside the Buffering Bridge (ground_fn + auto_pedestal -> zero clipping!)
	var popup_piston := AdvancedObstacleKit.spawn_wall_piston(
		_hazards_root,
		Vector3(-2.4, 45.55, -113.0),
		Vector3(-1.0, 0.0, 0.0),
		3.4,
		Vector3(2.1, 2.1, 0.85),
		PLATFORM_THEME_ID,
		{
			"name": "PopUpAdWallPiston",
			"phase": 0.0,
			"recess_duration": 1.60,
			"ground_fn": Callable(self, "_eval_mountain_y"),
			"auto_pedestal": true,
		}
	)
	register_moving_platform(popup_piston)

	# Meme Legends #3, #4 & #5 guarding the GPU Rig Plaza!
	_spawn_grounded_meme_npc(-14.2, -124.5, "tazerface_420")
	_spawn_grounded_meme_npc(-5.2, -127.8, "hex_head_glitch")
	_spawn_grounded_meme_npc(-11.5, -130.5, "buff_shrek")

	# Strategic ED Pill on the GPU Rig Plaza for giant-leg brawl power!
	var ed_y := _eval_mountain_y(-17.0, -124.0)
	spawn_ed_pill(Vector3(-17.0, ed_y + 0.18, -124.0), 1.72, 16.0)

	# Checkpoint 2 — GPU Overclock Deck (y = 52m)
	add_checkpoint_plaza(2, "2. GPU OVERCLOCK DECK", Vector3(-14.0, 52.0, -149.0), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 8.5,
		"progress": 0.45,
		"mascot_accent": CYBER_MAGENTA,
		"mascot_quote": "144 FPS ACHIEVED! YOU BRAWLED PAST TAZERFACE, HEX HEAD & BUFF SHREK!",
		"cheer_quotes": [
			"144 FPS ACHIEVED! YOU BRAWLED PAST TAZERFACE, HEX HEAD & BUFF SHREK!",
			"DEEP WEB AHEAD: RIDE THE BUFFERING RING CAROUSEL & FIBER-OPTIC ROLLER!",
			"STAY ON THE TRACE — 404 MALWARE SPIKES BELOW!",
		],
		"sign_text": "GPU OVERCLOCK DECK — 52m\nDEEP WEB BUFFERING CAROUSEL AHEAD!",
	}))


# ==============================================================================
# ACT 3: DEEP WEB & DARK-ALLEY SERVERS (y = 52m -> 84m)
# ==============================================================================

func _build_act_3_deep_web_and_server_alley() -> void:
	# --- CHASM #2: Carved 40m Buffering Ring Carousel Chasm (z = -157.5 -> -171.5) ---
	var carousel_deck_size := Vector3(4.8, 0.55, 4.8)
	var carousel := MovingPlatformKit.spawn_orbiter(
		_course_root,
		Vector3(-14.0, 53.2, -164.5),
		5.4,
		4,
		carousel_deck_size,
		func() -> Node3D:
			var deck := PlatformThemeFactory.make_deck_visual(PLATFORM_THEME_ID, carousel_deck_size, CYBER_CYAN)
			add_torus(deck, Vector3(0.0, 0.10, 0.0), 2.15, 0.09, _cyan_glow_mat)
			return deck,
		{
			"name": "BufferingRingCarousel",
			"vertical_wheel": false,
			"speed": 0.56,
			"phase": 0.0,
		}
	)
	register_moving_platform(carousel)

	# Central glowing Buffering Ring hub grounded deep into the carved 40m malware pit!
	var hub_floor_y := _eval_mountain_y(-14.0, -164.5) - 3.0
	var hub_h := maxf(20.0, 53.2 - hub_floor_y)
	add_fluted_column(_props_root, Vector3(-14.0, hub_floor_y + hub_h * 0.5, -164.5), 1.10, hub_h, _heatsink_mat, 10)
	add_torus(_props_root, Vector3(-14.0, 53.1, -164.5), 1.65, 0.22, _cyan_glow_mat)
	add_torus(_props_root, Vector3(-14.0, 54.4, -164.5), 1.05, 0.14, _magenta_glow_mat)
	add_sphere(_props_root, Vector3(-14.0, 55.2, -164.5), 0.50, _gold_trace_mat)

	# Explicit abyss kill volume deep beneath Chasm #2 (Buffering Ring Carousel Pit)
	add_abyss_kill_box(AABB(Vector3(-34.0, 10.0, -175.0), Vector3(40.0, 20.0, 20.0)))

	# --- CHASM #3: Spinning Fiber-Optic Cylinder Roller over its own carved 40m Pit ---
	var roller_radius := 1.45
	var roller_length := 13.6
	var roller_vis := PlatformThemeFactory.make_roller_visual(PLATFORM_THEME_ID, roller_radius, roller_length, true)
	var fiber_roller := MovingPlatformKit.spawn_roller(
		_hazards_root,
		Vector3(-14.0, 54.1, -189.5),
		roller_radius,
		roller_length,
		roller_vis,
		{
			"name": "FiberOpticCylinderRoller",
			"along_z": true,
			"spin_speed": 1.65,
			"push_strength": 0.95,
		}
	)
	register_moving_platform(fiber_roller)

	# Glowing fiber-optic end bearings mounted on the south & north pit rims
	for rz in [-182.6, -196.4]:
		var by := _eval_mountain_y(-14.0, rz)
		add_beveled_box(_props_root, Vector3(-14.0, by + 0.5, rz), Vector3(3.4, 1.4, 0.7), _heatsink_mat)
		add_torus(_props_root, Vector3(-14.0, 54.1, rz), 1.55, 0.12, _magenta_glow_mat, Vector3(90.0, 0.0, 0.0))

	spawn_sign(
		_course_root,
		Vector3(-8.4, 54.5, -179.0),
		"FIBER-OPTIC CYLINDER ROLLER!\nBALANCE ACROSS THE SPINNING BACKBONE!",
		-26.0
	)
	# Explicit abyss kill volume deep beneath Chasm #3 (Fiber-Optic Roller Pit)
	add_abyss_kill_box(AABB(Vector3(-31.0, 12.0, -199.0), Vector3(34.0, 20.0, 19.0)))

	# --- DEEP WEB DARK-ALLEY SERVERS: Meme Legends #6, #7, #8 & #9 ---
	_spawn_grounded_meme_npc(-11.5, -204.5, "rubber_johnny")
	_spawn_grounded_meme_npc(-3.5, -210.5, "oil_can_maniac")
	_spawn_grounded_meme_npc(3.5, -215.5, "wololo_monk")
	_spawn_grounded_meme_npc(9.0, -220.5, "ram_ranch_cowboys")

	# Strategic Wank It Pickup in the Server Alley for nimble dodging past the Deep Web squad!
	var wank_y := _eval_mountain_y(-6.8, -207.8)
	spawn_wank_it(Vector3(-6.8, wank_y + 0.18, -207.8), 0.48, 14.0)

	spawn_sign(
		_course_root,
		Vector3(16.2, 68.0, -222.2),
		"16m MOTHERBOARD PYLON WALL!\nSWING UP THE GOLD BUS TO THE DEEP WEB FIREWALL!",
		-26.0
	)

	# 16m Sheer Motherboard Pylon Cliff cleanly embedded into the hillside (y = 68m -> 84m)
	build_sheer_cliff(
		Vector3(10.0, 68.0, -230.0),
		Vector3(10.0, 84.0, -232.0),
		15.0,
		9.5,
		_terrain_mat,
		_terrain_cfg({"name": "Act3_MotherboardPylonCliff", "seed": 4043, "lower_terrace_depth": 7.5})
	)

	# Illuminated Motherboard Pylon Ribs flanking the 16m sheer climb
	for sx in [-6.8, 6.8]:
		add_beveled_box(_props_root, Vector3(10.0 + sx, 76.4, -229.4), Vector3(1.5, 17.2, 1.8), _heatsink_mat)
		add_beveled_box(_props_root, Vector3(10.0 + sx, 76.4, -228.46), Vector3(0.24, 16.0, 0.10), _magenta_glow_mat)
	# Top crown gold-trace busbar
	add_beveled_box(_props_root, Vector3(10.0, 83.8, -229.4), Vector3(14.6, 0.65, 0.90), _gold_trace_mat)

	var pylon_hooks := ClimbableGrabPoint.spawn_hook_wall_chain(
		_course_root,
		Vector3(10.0, 68.0, -229.5),
		Vector3(0.0, 0.0, 1.0),
		16.0,
		PLATFORM_THEME_ID,
		{
			"name_prefix": "Act3MotherboardPylonHook",
			"first_y": 2.8,
			"step_y": 3.55,
			"zigzag_x": 1.85,
			"outset": 0.50,
			"grab_radius": 2.35,
		}
	)
	for gp in pylon_hooks:
		register_grab_point(gp)
		# Bolted gold-trace crossbar aligned to the EXACT Y & Z of every pylon hook!
		add_beveled_box(_props_root, Vector3(10.0, gp.position.y + 0.08, gp.position.z - 0.34), Vector3(14.6, 0.56, 0.72), _gold_trace_mat)

	# Checkpoint 3 — Deep Web Firewall (y = 84m)
	add_checkpoint_plaza(3, "3. DEEP WEB FIREWALL", Vector3(10.0, 84.0, -240.0), _terrain_cfg({
		"radius_x": 10.5,
		"radius_z": 9.0,
		"progress": 0.70,
		"mascot_accent": ROUTER_GOLD,
		"mascot_quote": "FIREWALL BREACHED! DARE THE 3-HOOK FIBER-OPTIC SWING EAST FOR +1 LIFE!",
		"cheer_quotes": [
			"FIREWALL BREACHED! DARE THE 3-HOOK FIBER-OPTIC SWING EAST FOR +1 LIFE!",
			"YOU SURVIVED RUBBER JOHNNY, WOLOLO & RAM RANCH!",
			"OVERCLOCKED CLOUD SUMMIT & THE GOLDEN ROUTER ARE RIGHT ABOVE!",
		],
		"sign_text": "DEEP WEB FIREWALL — 84m\nLOOK EAST: 3-HOOK AERIAL SWING TO +1 LIFE CPU BALCONY!",
	}))

	# --- THE SOLE RARE +1 LIFE SECRET ON MT. MOTHERBOARD ---
	# High Overclocked CPU Balcony at (36.5, 92.5, -239.0) east across a carved 36m drop!
	# Requires a genuine 3-Hook Aerial Pendulum Swing on bolted overhead fiber-optic jibs!
	var secret_hook_positions: Array[Vector3] = [
		Vector3(22.2, 87.0, -239.2),
		Vector3(26.0, 89.8, -238.6),
		Vector3(29.8, 92.6, -239.2),
	]
	for i in range(secret_hook_positions.size()):
		var hp: Vector3 = secret_hook_positions[i]
		# Grounded heatsink cantilever mast anchored into the northern hillside behind the drop!
		var mast_x := hp.x
		var mast_z := hp.z - 5.8
		var mast_base_y := _eval_mountain_y(mast_x, mast_z) - 3.0
		var mast_top_y := hp.y + 2.0
		var mast_h := maxf(6.0, mast_top_y - mast_base_y)
		add_beveled_box(_props_root, Vector3(mast_x, mast_base_y + mast_h * 0.5, mast_z), Vector3(0.65, mast_h, 0.65), _heatsink_mat)
		# Bolted horizontal overhead fiber-optic jib extending south over the sheer drop + vertical drop rod
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y - 0.22, (mast_z + hp.z) * 0.5), Vector3(0.42, 0.42, 6.2), _gold_trace_mat)
		add_beveled_box(_props_root, Vector3(mast_x, mast_top_y + 0.04, (mast_z + hp.z) * 0.5), Vector3(0.14, 0.12, 6.0), _cyan_glow_mat)
		add_beveled_box(_props_root, hp + Vector3(0.0, 0.9, 0.0), Vector3(0.18, 1.8, 0.18), _heatsink_mat)
		var gp := ClimbableGrabPoint.spawn_grab_point(
			_course_root,
			hp,
			PLATFORM_THEME_ID,
			{
				"name": "OverclockedSecretHook_%d" % i,
				"normal": Vector3(-1.0, 0.0, 0.0),
				"grab_radius": 2.35,
			}
		)
		register_grab_point(gp)

	# Explicit abyss kill volume deep beneath Chasm #4 (36m Overclocked Drop Gorge)
	add_abyss_kill_box(AABB(Vector3(20.0, 40.0, -250.0), Vector3(12.0, 18.0, 22.0)))

	# Decorative gold-pin CPU heatsink railing crowning the high Overclocked CPU Balcony
	for bz in [-243.2, -234.8]:
		add_beveled_box(_props_root, Vector3(40.8, 93.1, bz), Vector3(0.26, 1.25, 0.26), _gold_trace_mat)
	add_beveled_box(_props_root, Vector3(40.8, 93.65, -239.0), Vector3(0.16, 0.16, 8.6), _cyan_glow_mat)

	var rare_one_up := OneUpPickup.spawn_one_up(
		_props_root,
		Vector3(37.2, 92.5, -239.0),
		_player_node,
		{
			"name": "OneUp_Internet_OverclockedCpuBalcony",
			"claim_reason": "OVERCLOCKED CPU BALCONY +1 LIFE!",
			"accent_color": CYBER_CYAN,
			"beacon_height": 34.0,
		}
	)
	register_one_up(rare_one_up)


# ==============================================================================
# ACT 4: OVERCLOCKED CLOUD SUMMIT (y = 84m -> 114m)
# ==============================================================================

func _build_act_4_overclocked_cloud_summit() -> void:
	# --- NARROW RAILED DOWNLOAD SPEED-BOOST TREADMILL RUNWAY OVER CARVED 42m 404 PIT ---
	# Extends 12.2m over Chasm #5 (z = -269.4 to -281.6) launching across a 4.8m pit jump
	# onto the Relay Landing / Lag-Spike Staging Deck (z = -286.3.. -296.7)!
	var boost_runway := AdvancedObstacleKit.spawn_conveyor_strip(
		_hazards_root,
		Vector3(0.0, 89.85, -275.5),
		Vector3(4.6, 0.55, 12.2),
		Vector3(0.0, 0.0, -1.0),
		8.0,
		PLATFORM_THEME_ID,
		{
			"name": "DownloadSpeedBoostRunway",
			"mode": "boost",
			"add_side_rails": true,
		}
	)
	register_moving_platform(boost_runway)

	spawn_sign(
		_course_root,
		Vector3(5.6, 90.0, -267.8),
		"GIGABIT DOWNLOAD BOOST RUNWAY!\nRIDE THE TAILWIND & LAUNCH ACROSS THE 404 PIT!",
		-24.0
	)
	# Explicit abyss kill volume deep beneath Chasm #5 (42m Download Boost Pit)
	add_abyss_kill_box(AABB(Vector3(-22.0, 44.0, -294.0), Vector3(44.0, 22.0, 24.0)))

	# --- LAG-SPIKE PHASE-BLOCK BRIDGE (4 Glowing Wi-Fi Bars vanishing on beat over Chasm #6) ---
	var block_size := Vector3(5.4, 0.55, 3.6)
	var block_positions: Array[Vector3] = [
		Vector3(0.0, 90.6, -299.2),
		Vector3(0.0, 91.6, -303.2),
		Vector3(0.0, 92.6, -307.2),
		Vector3(0.0, 93.6, -311.2),
	]
	for i in range(block_positions.size()):
		var group_idx := i % 2
		var accent := CYBER_CYAN if group_idx == 0 else CYBER_MAGENTA
		var b_vis := PlatformThemeFactory.make_deck_visual(PLATFORM_THEME_ID, block_size, accent)
		# Wi-Fi signal bar indicator strips on each phase block
		var bar_mat := _cyan_glow_mat if group_idx == 0 else _magenta_glow_mat
		add_beveled_box(b_vis, Vector3(0.0, 0.30, 0.0), Vector3(3.8, 0.08, 0.45), bar_mat, Vector3.ZERO, 0.02)
		var pblock := MovingPlatformKit.spawn_phase_block(
			_course_root,
			block_positions[i],
			block_size,
			b_vis,
			{
				"name": "LagSpikeWifiPhaseBlock_%d" % i,
				"group_idx": group_idx,
				"beat_period": 2.8,
				"warn_window": 0.60,
			}
		)
		register_moving_platform(pblock)

	spawn_sign(
		_course_root,
		Vector3(-5.8, 90.0, -294.2),
		"LAG-SPIKE WI-FI BRIDGE!\nTIME THE 4 VANISHING SIGNAL BARS!",
		24.0
	)
	# Explicit abyss kill volume deep beneath Chasm #6 (42m Lag-Spike Phase-Bridge Pit)
	add_abyss_kill_box(AABB(Vector3(-22.0, 46.0, -316.0), Vector3(44.0, 22.0, 22.0)))

	# Checkpoint 4 — Cloud Gateway (y = 94.5m)
	add_checkpoint_plaza(4, "4. CLOUD GATEWAY", Vector3(0.0, 94.5, -318.5), _terrain_cfg({
		"radius_x": 10.0,
		"radius_z": 6.5,
		"progress": 0.86,
		"mascot_accent": CYBER_GREEN,
		"mascot_quote": "FIVE BARS OF WI-FI! ONLY 3 MEME LEGENDS STAND BEFORE THE GOLDEN ROUTER!",
		"cheer_quotes": [
			"FIVE BARS OF WI-FI! ONLY 3 MEME LEGENDS STAND BEFORE THE GOLDEN ROUTER!",
			"YOU CONQUERED THE DOWNLOAD BOOST AND LAG-SPIKE BRIDGE!",
			"CLIMB PAST JEBEDIAH, MUSTARD DOG & JABBA TRUMP VANCE TO WIN!",
		],
		"sign_text": "CLOUD GATEWAY — 94.5m\nFINAL MEME BOSS GAUNTLET TO THE GOLDEN ROUTER!",
	}))

	# Illuminated RGB fiber-optic pylons lining the final summit highway (grounded via eval_y!)
	for i in range(6):
		var u := float(i) / 5.0
		var rz := lerpf(-324.0, -352.0, u)
		for sx in [-7.2, 7.2]:
			var gy := _eval_mountain_y(sx, rz)
			var orb_mat := _cyan_glow_mat if (i % 2 == 0) else _magenta_glow_mat
			add_beveled_box(_props_root, Vector3(sx, gy + 1.35, rz), Vector3(0.34, 3.2, 0.34), _heatsink_mat)
			add_sphere(_props_root, Vector3(sx, gy + 3.10, rz), 0.24, orb_mat)

	# Final 3 Meme Legends (#10, #11 & #12) guarding the Summit Ascent!
	_spawn_grounded_meme_npc(-3.8, -331.5, "jebediah_kerman")
	_spawn_grounded_meme_npc(3.6, -340.5, "mustard_dog_sage")
	_spawn_grounded_meme_npc(0.0, -349.5, "jabba_trump_vance")

	# Golden Router Summit Plaza (y = 114m)
	build_summit_plaza(SUMMIT_POS, _terrain_cfg({
		"radius_x": 13.5,
		"radius_z": 12.5,
		"summit_accent": ROUTER_GOLD,
		"mascot_accent": CYBER_CYAN,
		"summit_title": "THE GOLDEN ROUTER SUMMIT",
		"summit_sign_text": "TOP OF THE INTERNET — 114m!\nALL 12 MEME LEGENDS DEFEATED — FULL 5-BAR GLORY!",
		"summit_mascot_quote": "PING 0ms! YOU CONQUERED MT. MOTHERBOARD AND CLAIMED THE GOLDEN ROUTER!",
	}))


# ==============================================================================
# GLOBAL LANDMARK: GIANT GLOWING GOLDEN WI-FI ROUTER ARCHWAY (GROUNDED!)
# ==============================================================================

func _build_golden_router_summit_landmark(summit_pos: Vector3) -> void:
	var landmark := Node3D.new()
	landmark.name = "GoldenWifiRouterLandmark"
	landmark.position = summit_pos
	_props_root.add_child(landmark)

	# Twin Monumental Golden Router Arch Pillars (grounded cleanly into _eval_mountain_y!)
	for sx in [-10.8, 10.8]:
		var wx: float = summit_pos.x + float(sx)
		var wz: float = summit_pos.z - 6.5
		var pier_bot_local := _eval_mountain_y(wx, wz) - summit_pos.y - 4.0
		var pier_h := maxf(5.0, 0.4 - pier_bot_local)
		add_beveled_box(landmark, Vector3(sx, pier_bot_local + pier_h * 0.5, -6.5), Vector3(3.6, pier_h, 3.6), _heatsink_mat, Vector3.ZERO, 0.14)

		# Stepped gold-and-heatsink router towers
		add_beveled_box(landmark, Vector3(sx, 9.0, -6.5), Vector3(3.0, 18.0, 3.0), _gold_trace_mat, Vector3.ZERO, 0.16)
		add_beveled_box(landmark, Vector3(sx, 9.0, -4.92), Vector3(0.45, 16.0, 0.14), _cyan_glow_mat, Vector3.ZERO, 0.02)

	# Giant Golden Router Chassis Arch Bridge spanning the twin pillars (y = 18.5m local)
	add_beveled_box(landmark, Vector3(0.0, 18.8, -6.5), Vector3(25.2, 3.4, 4.4), _gold_trace_mat, Vector3.ZERO, 0.22)
	add_beveled_box(landmark, Vector3(0.0, 18.8, -4.22), Vector3(22.4, 1.5, 0.22), _heatsink_mat, Vector3.ZERO, 0.06)

	# Glowing front-panel Router Status LEDs (Power, Internet, 5GHz, 6GHz, Mesh, Turbo)
	for i in range(6):
		var lx := lerpf(-8.0, 8.0, float(i) / 5.0)
		var led_mat := _green_glow_mat if (i % 3 == 0) else (_cyan_glow_mat if (i % 3 == 1) else _magenta_glow_mat)
		add_sphere(landmark, Vector3(lx, 18.8, -4.02), 0.42, led_mat)

	# 4 Towering Pulsing Cyan Wi-Fi Antennas rising skyward from the Golden Router Chassis!
	var antenna_xs: Array[float] = [-10.0, -3.6, 3.6, 10.0]
	var antenna_tilts: Array[float] = [14.0, 5.0, -5.0, -14.0]
	for i in range(antenna_xs.size()):
		var ax := antenna_xs[i]
		var tilt := antenna_tilts[i]
		var ant_pivot := Node3D.new()
		ant_pivot.position = Vector3(ax, 20.5, -6.5)
		ant_pivot.rotation_degrees = Vector3(0.0, 0.0, tilt)
		landmark.add_child(ant_pivot)

		add_cylinder(ant_pivot, Vector3(0.0, 0.8, 0.0), 0.72, 0.90, 1.6, _heatsink_mat)
		add_cylinder(ant_pivot, Vector3(0.0, 9.5, 0.0), 0.36, 0.62, 16.5, _gold_trace_mat)
		add_cylinder(ant_pivot, Vector3(0.0, 11.0, 0.0), 0.42, 0.42, 10.0, _router_antenna_mat)
		add_sphere(ant_pivot, Vector3(0.0, 18.4, 0.0), 0.92, _router_antenna_mat)

	# 3 Concentric Pulsing Cyan Wi-Fi Signal Arcs radiating above the Golden Router!
	_router_wifi_arcs.clear()
	for i in range(3):
		var arc_node := Node3D.new()
		arc_node.position = Vector3(0.0, 26.0 + float(i) * 3.8, -6.5)
		landmark.add_child(arc_node)
		var arc_r := 4.2 + float(i) * 3.2
		add_torus(arc_node, Vector3.ZERO, arc_r, 0.32, _router_antenna_mat, Vector3(90.0, 0.0, 0.0))
		_router_wifi_arcs.append(arc_node)

	# Bright golden-cyan summit beacon light
	var router_light := OmniLight3D.new()
	router_light.light_color = CYBER_CYAN
	router_light.light_energy = 2.4
	router_light.omni_range = 42.0
	router_light.position = Vector3(0.0, 24.0, 2.0)
	landmark.add_child(router_light)


# ==============================================================================
# GROUNDED INTERNET HARDWARE WORLD + MALWARE PIT SPIKES + VISTA LANDMARKS
# ==============================================================================

func _build_internet_scenery_and_hazards() -> void:
	# 1. Far Cyber Server-Range Silhouette Ring framing the distant digital horizon
	var horizon_mat := make_terrain_shader_mat({
		"terrain_pattern": 8,
		"pbr_theme": "internet",
		"roughness": 0.65,
		"metallic": 0.25,
		"terrain_accent": CYBER_CYAN,
	})
	build_mountain_ring(Vector3(0.0, 0.0, -200.0), 560.0, -36.0, 96.0, horizon_mat, 404)

	# 2. Populate the entire 380m x 520m PCB Motherboard hillside with grounded cyber hardware!
	if _mountain != null:
		var pop_cfg: Dictionary = {
			"seed": 4048,
			"front_max_z": 24.0,
			"mist_y": MIST_BASE_Y,
			"min_clearance": 5.0,
			"building_clearance": 8.8,
			"wildlife_clearance": 5.6,
			"max_building_slope": 1.45,
		}
		if _mountain.has_method("is_inside_chasm"):
			pop_cfg["chasm_checker"] = Callable(_mountain, "is_inside_chasm")
		InternetSceneryKit.populate_internet_world(
			_props_root,
			Callable(_mountain, "eval_y"),
			Callable(_mountain, "path_distance_xz"),
			MOUNTAIN_BOUNDS_MIN,
			MOUNTAIN_BOUNDS_MAX,
			pop_cfg
		)

		var foliage_rng := RandomNumberGenerator.new()
		foliage_rng.seed = 4049
		GroundFoliageKit.populate_foreground_ground_cover(_props_root, _mountain, THEME_ID, foliage_rng)

		# 2b. Glowing Malware Pit Spikes lining EVERY carved 404 chasm floor!
		for ch in _chasms:
			var c: Vector3 = ch["center"]
			var rx: float = float(ch["rx"])
			var rz: float = float(ch["rz"])
			var pit_floor_y: float = _eval_mountain_y(c.x, c.z)
			InternetSceneryKit.spawn_malware_pit_spikes(
				_props_root,
				Vector3(c.x, pit_floor_y, c.z),
				Vector2(rx * 1.4, rz * 1.4)
			)

	# 3. Iconic Distant Internet Vista Landmarks (Server Towers, Data Sea, Cloud Monoliths)
	InternetSceneryKit.spawn_internet_vista_landmarks(
		_props_root,
		{
			"mist_y": MIST_BASE_Y,
			"center_z": -200.0,
		}
	)

	# 4. Glowing Fiber-Optic Streetlight Beacons framing Start Plaza & Checkpoints 1-4 (grounded!)
	var beacon_spots: Array[Array] = [
		[-8.2, -6.5, true],
		[8.2, 5.5, false],
		[10.5, -49.5, true],
		[25.5, -64.0, true],
		[11.5, -70.5, false],
		[-12.8, -83.5, false],
		[-1.5, -98.5, true],
		[-21.2, -145.0, true],
		[-6.8, -152.5, false],
		[16.8, -227.5, false],
		[2.8, -237.5, true],
		[17.5, -243.0, false],
		[-8.5, -316.0, true],
		[8.5, -321.0, false],
	]
	for bs in beacon_spots:
		var lx := float(bs[0])
		var lz := float(bs[1])
		var ly := _eval_mountain_y(lx, lz)
		_spawn_fiber_optic_beacon(Vector3(lx, ly - 0.12, lz), bool(bs[2]))


func _spawn_fiber_optic_beacon(pos: Vector3, with_light: bool) -> void:
	var post := Node3D.new()
	post.name = "FiberOpticBeacon"
	post.position = pos
	_props_root.add_child(post)

	add_cylinder(post, Vector3(0.0, 0.35, 0.0), 0.24, 0.34, 0.70, _heatsink_mat)
	add_fluted_column(post, Vector3(0.0, 2.85, 0.0), 0.11, 4.4, _heatsink_mat, 8)
	add_torus(post, Vector3(0.0, 4.95, 0.0), 0.24, 0.05, _gold_trace_mat)
	add_sphere(post, Vector3(0.0, 5.35, 0.0), 0.34, _cyan_glow_mat)
	add_cylinder(post, Vector3(0.0, 5.76, 0.0), 0.04, 0.34, 0.28, _heatsink_mat)

	if with_light:
		var omni := OmniLight3D.new()
		omni.light_color = CYBER_CYAN
		omni.light_energy = 0.85
		omni.omni_range = 12.0
		omni.position = Vector3(0.0, 5.2, 0.0)
		post.add_child(omni)


# ==============================================================================
# ELECTRIC CYBER-BLUE MOTHERBOARD ATMOSPHERE
# ==============================================================================

func apply_level_environment(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	apply_sky_environment(world_env, sun, {
		"sky_energy": 1.02,
		"enable_cloud_layer": true,
		"cloud_opacity": 0.24,
		"cloud_drift_speed": 0.0045,
		"cloud_lit_color": Color(0.76, 0.96, 1.0),
		"cloud_shadow_color": Color(0.14, 0.26, 0.46),
		"cloud_silver_lining": 1.15,
		"sun_azimuth_deg": -28.0,
		"sun_elevation_deg": 40.0,
		"sun_disc_color": Color(0.92, 0.98, 1.0),
		"sun_disc_intensity": 1.75,
		"mie_intensity": 0.16,
		"horizon_haze_color": Color(0.18, 0.46, 0.68),
		"horizon_haze_strength": 0.22,
		"ground_mist_color": Color(0.12, 0.42, 0.58),
		"mist_upper_y": -28.0,
		"mist_lower_y": -38.0,
		"mist_center_z": -200.0,
		"sky_top": Color(0.04, 0.12, 0.30),
		"sky_horizon": Color(0.18, 0.48, 0.72),
		"ground_bottom": Color(0.03, 0.10, 0.18),
		"ground_horizon": Color(0.12, 0.38, 0.56),
		"ambient_sky_contrib": 0.68,
		"ambient_color": Color(0.32, 0.58, 0.76),
		"ambient_energy": 0.58,
		"tonemap_exposure": 1.00,
		"tonemap_white": 6.0,
		"ssao_enabled": true,
		"ssao_intensity": 1.60,
		"ssao_radius": 1.25,
		"fog_enabled": true,
		"fog_color": Color(0.16, 0.40, 0.60),
		"fog_light_energy": 1.00,
		"fog_density": 0.00085,
		"fog_depth_begin": 140.0,
		"fog_depth_end": 900.0,
		"fog_aerial": 0.28,
		"sun_color": Color(0.92, 0.97, 1.0),
		"sun_energy": 1.32,
		"sun_shadow_blur": 1.25,
		"sun_shadow_bias": 0.025,
		"sun_rot_deg": Vector3(-40.0, 28.0, 0.0),
		"glow_enabled": true,
		"glow_intensity": 0.58,
		"glow_strength": 0.85,
		"glow_bloom": 0.18,
		"glow_hdr_threshold": 1.05,
		"adjustment_enabled": true,
		"adjustment_brightness": 1.02,
		"adjustment_contrast": 1.08,
		"adjustment_saturation": 1.16,
	})
	WorldAtmosphereKit.apply_high_fidelity_atmosphere(self, "inside_the_internet", world_env, sun)
