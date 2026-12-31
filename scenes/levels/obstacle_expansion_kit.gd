extends RefCounted

## Unified Obstacle Expansion Kit Facade (Godot 4.6.1-stable, Forward+, Jolt Physics).
## Re-exports all 32 modular obstacle & world-modifier spawners from:
##   - obstacle_expansion_a.gd (Sweeper Bar, Wrecking Ball, Boulder Chute, Wind Gust, Gravity Scale, Ice Slide)
##   - obstacle_expansion_b.gd (Catapult Pad, Turntable Disc, Zipline Rail)
##   - obstacle_expansion_c.gd (Breakaway Gate, Bounce Chain, Domino Walkway)
##   - obstacle_expansion_d.gd (Stepping Stones, Updraft Vortex, Flipper Trap, Tilt Arena, Laser Beam Sweeper, Overhead Crusher)
##   - obstacle_expansion_e.gd (Boxing Glove Wall, Hamster Wheel, Pop-Up Pillars, Repulsor Pillar, Sway Bridge, Steamroller Ramp)
##   - obstacle_expansion_f.gd (Pendulum Saw, Teeter Launch, Closing Walls, Spiral Carousel, Proximity Geyser, Bumper Slalom, Moving Laser Wall, Tipping Bucket)

const PartA = preload("res://scenes/levels/obstacle_expansion_a.gd")
const PartB = preload("res://scenes/levels/obstacle_expansion_b.gd")
const PartC = preload("res://scenes/levels/obstacle_expansion_c.gd")
const PartE = preload("res://scenes/levels/obstacle_expansion_e.gd")
const PartF = preload("res://scenes/levels/obstacle_expansion_f.gd")

static var _part_d_cache: Script = null


static func _get_part_d() -> Script:
	if _part_d_cache == null:
		_part_d_cache = load("res://scenes/levels/obstacle_expansion_d.gd") as Script
	return _part_d_cache


# ==============================================================================
# Part A — Hazards & Environmental Modifiers
# ==============================================================================

static func spawn_sweeper_bar(
	parent: Node3D,
	origin: Vector3,
	bar_length: float = 9.0,
	speed_rad: float = 1.65,
	height_offset: float = 0.85,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	return PartA.spawn_sweeper_bar(parent, origin, bar_length, speed_rad, height_offset, theme, cfg)


static func spawn_wrecking_ball(
	parent: Node3D,
	pivot_pos: Vector3,
	rope_length: float = 9.5,
	swing_axis: Vector3 = Vector3(1, 0, 0),
	max_angle_deg: float = 48.0,
	speed: float = 1.55,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	return PartA.spawn_wrecking_ball(parent, pivot_pos, rope_length, swing_axis, max_angle_deg, speed, theme, cfg)


static func spawn_boulder_chute(
	parent: Node3D,
	spawn_pos: Vector3,
	roll_dir: Vector3,
	travel_distance: float = 34.0,
	interval: float = 3.2,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	return PartA.spawn_boulder_chute(parent, spawn_pos, roll_dir, travel_distance, interval, theme, cfg)


static func spawn_wind_gust_zone(
	parent: Node3D,
	origin: Vector3,
	zone_size: Vector3,
	wind_dir: Vector3,
	gust_force: float = 16.0,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	return PartA.spawn_wind_gust_zone(parent, origin, zone_size, wind_dir, gust_force, theme, cfg)


static func apply_world_gravity_scale(
	level_root: Node3D,
	gravity_scale: float = 0.50,
	bounds_size: Vector3 = Vector3(460.0, 340.0, 620.0),
	center: Vector3 = Vector3(0.0, 50.0, -210.0)
) -> Area3D:
	return PartA.apply_world_gravity_scale(level_root, gravity_scale, bounds_size, center)


static func spawn_ice_slide_zone(
	parent: Node3D,
	origin: Vector3,
	size: Vector3,
	slope_dir: Vector3 = Vector3(0, 0, -1),
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	return PartA.spawn_ice_slide_zone(parent, origin, size, slope_dir, theme, cfg)


# ==============================================================================
# Part B — Traversal & Rotational Contraptions
# ==============================================================================

static func spawn_catapult_pad(
	parent: Node3D,
	origin: Vector3,
	target_pos: Vector3,
	arc_height: float = 14.0,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	return PartB.spawn_catapult_pad(parent, origin, target_pos, arc_height, theme, cfg)


static func spawn_turntable_disc(
	parent: Node3D,
	origin: Vector3,
	radius: float = 6.2,
	angular_speed_rad: float = 1.15,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	return PartB.spawn_turntable_disc(parent, origin, radius, angular_speed_rad, theme, cfg)


static func spawn_zipline_rail(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	speed: float = 16.0,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	return PartB.spawn_zipline_rail(parent, start_pos, end_pos, speed, theme, cfg)


# ==============================================================================
# Part C — Breakaway Gates, Bounce Chains & Domino Walkways
# ==============================================================================

static func spawn_breakaway_gate(
	parent: Node3D,
	origin: Vector3,
	door_count: int = 3,
	gate_width: float = 10.5,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartC.spawn_breakaway_gate(parent, origin, door_count, gate_width, yaw_deg, theme, cfg)


static func spawn_bounce_chain(
	parent: Node3D,
	positions: Array[Vector3],
	bounce_up: float = 15.5,
	forward_boost: float = 6.5,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	return PartC.spawn_bounce_chain(parent, positions, bounce_up, forward_boost, theme, cfg)


static func spawn_domino_walkway(
	parent: Node3D,
	origin: Vector3,
	plank_count: int = 4,
	plank_length: float = 4.2,
	plank_width: float = 3.6,
	yaw_deg: float = 0.0,
	theme: String = "volcano",
	cfg: Dictionary = {}
) -> Node3D:
	return PartC.spawn_domino_walkway(parent, origin, plank_count, plank_length, plank_width, yaw_deg, theme, cfg)


# ==============================================================================
# Part D — Stepping Stones, Vortex, Flipper, Tilt Arena, Laser Sweeper & Crusher
# ==============================================================================

static func spawn_stepping_stones(
	parent: Node3D,
	origin: Vector3,
	rows: int = 5,
	cols: int = 3,
	tile_size: float = 2.8,
	yaw_deg: float = 0.0,
	theme: String = "mars",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_stepping_stones", parent, origin, rows, cols, tile_size, yaw_deg, theme, cfg) as Node3D


static func spawn_updraft_vortex(
	parent: Node3D,
	origin: Vector3,
	radius: float = 3.8,
	height: float = 16.0,
	lift_speed: float = 14.5,
	theme: String = "mars",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_updraft_vortex", parent, origin, radius, height, lift_speed, theme, cfg) as Node3D


static func spawn_flipper_trap(
	parent: Node3D,
	origin: Vector3,
	plate_size: Vector2 = Vector2(3.6, 4.2),
	launch_dir: Vector3 = Vector3(0, 1, -0.4),
	launch_speed: float = 18.0,
	theme: String = "volcano",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_flipper_trap", parent, origin, plate_size, launch_dir, launch_speed, theme, cfg) as Node3D


static func spawn_tilt_arena(
	parent: Node3D,
	origin: Vector3,
	radius: float = 6.8,
	max_tilt_deg: float = 26.0,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_tilt_arena", parent, origin, radius, max_tilt_deg, theme, cfg) as Node3D


static func spawn_laser_beam_sweeper(
	parent: Node3D,
	origin: Vector3,
	beam_length: float = 10.5,
	speed_rad: float = 1.45,
	height_offset: float = 0.72,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_laser_beam_sweeper", parent, origin, beam_length, speed_rad, height_offset, theme, cfg) as Node3D


static func spawn_overhead_crusher(
	parent: Node3D,
	origin: Vector3,
	slam_height: float = 6.5,
	block_size: Vector3 = Vector3(4.2, 2.2, 4.2),
	cycle_sec: float = 3.2,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var part_d := _get_part_d()
	return part_d.call("spawn_overhead_crusher", parent, origin, slam_height, block_size, cycle_sec, theme, cfg) as Node3D


# ==============================================================================
# Part E — Boxing Gloves, Hamster Wheel, Pop-Up Pillars, Repulsor, Sway Bridge & Steamroller
# ==============================================================================

static func spawn_boxing_glove_wall(
	parent: Node3D,
	origin: Vector3,
	push_dir: Vector3 = Vector3(-1, 0, 0),
	glove_count: int = 3,
	spacing: float = 3.4,
	theme: String = "san_francisco",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_boxing_glove_wall(parent, origin, push_dir, glove_count, spacing, theme, cfg)


static func spawn_hamster_wheel(
	parent: Node3D,
	origin: Vector3,
	radius: float = 4.6,
	length: float = 9.0,
	angular_speed_rad: float = 1.15,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_hamster_wheel(parent, origin, radius, length, angular_speed_rad, yaw_deg, theme, cfg)


static func spawn_pop_up_pillars(
	parent: Node3D,
	origin: Vector3,
	rows: int = 3,
	cols: int = 3,
	spacing: float = 3.2,
	rise_height: float = 2.8,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_pop_up_pillars(parent, origin, rows, cols, spacing, rise_height, theme, cfg)


static func spawn_repulsor_pillar(
	parent: Node3D,
	origin: Vector3,
	pulse_radius: float = 7.5,
	push_force: float = 17.0,
	interval: float = 2.6,
	theme: String = "internet",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_repulsor_pillar(parent, origin, pulse_radius, push_force, interval, theme, cfg)


static func spawn_sway_bridge(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	width: float = 3.8,
	plank_count: int = 8,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_sway_bridge(parent, start_pos, end_pos, width, plank_count, theme, cfg)


static func spawn_steamroller_ramp(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	drum_width: float = 6.2,
	drum_radius: float = 1.15,
	speed: float = 7.5,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	return PartE.spawn_steamroller_ramp(parent, start_pos, end_pos, drum_width, drum_radius, speed, theme, cfg)


# ==============================================================================
# Part F — Pendulum Saw, Teeter Launch, Closing Walls, Spiral Carousel,
#          Proximity Geyser, Bumper Slalom, Moving Laser Wall & Tipping Bucket
# ==============================================================================

static func spawn_pendulum_saw(
	parent: Node3D,
	pivot_pos: Vector3,
	arm_length: float = 7.5,
	swing_axis: Vector3 = Vector3(1, 0, 0),
	max_angle_deg: float = 52.0,
	speed: float = 1.8,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_pendulum_saw(parent, pivot_pos, arm_length, swing_axis, max_angle_deg, speed, theme, cfg)


static func spawn_teeter_launch(
	parent: Node3D,
	origin: Vector3,
	length: float = 9.0,
	width: float = 3.6,
	yaw_deg: float = 0.0,
	launch_up: float = 16.5,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_teeter_launch(parent, origin, length, width, yaw_deg, launch_up, theme, cfg)


static func spawn_closing_walls(
	parent: Node3D,
	origin: Vector3,
	corridor_width: float = 10.0,
	wall_height: float = 4.2,
	wall_length: float = 6.5,
	cycle_sec: float = 3.4,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_closing_walls(parent, origin, corridor_width, wall_height, wall_length, cycle_sec, yaw_deg, theme, cfg)


static func spawn_spiral_carousel(
	parent: Node3D,
	origin: Vector3,
	arm_count: int = 4,
	arm_length: float = 6.5,
	speed_rad: float = 0.95,
	theme: String = "valhalla",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_spiral_carousel(parent, origin, arm_count, arm_length, speed_rad, theme, cfg)


static func spawn_proximity_geyser(
	parent: Node3D,
	origin: Vector3,
	trigger_radius: float = 3.2,
	blast_up: float = 19.5,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_proximity_geyser(parent, origin, trigger_radius, blast_up, theme, cfg)


static func spawn_bumper_slalom(
	parent: Node3D,
	origin: Vector3,
	rows: int = 4,
	corridor_width: float = 9.0,
	row_spacing: float = 4.2,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_bumper_slalom(parent, origin, rows, corridor_width, row_spacing, yaw_deg, theme, cfg)


static func spawn_moving_laser_wall(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	wall_width: float = 10.0,
	wall_height: float = 3.4,
	speed: float = 5.5,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_moving_laser_wall(parent, start_pos, end_pos, wall_width, wall_height, speed, theme, cfg)


static func spawn_tipping_bucket(
	parent: Node3D,
	origin: Vector3,
	push_dir: Vector3 = Vector3(0, 0, 1),
	wave_length: float = 16.0,
	interval: float = 4.5,
	theme: String = "mustard_heaven",
	cfg: Dictionary = {}
) -> Node3D:
	return PartF.spawn_tipping_bucket(parent, origin, push_dir, wave_length, interval, theme, cfg)
