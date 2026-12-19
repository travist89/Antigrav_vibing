extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 2 Biting Hazard: Desert Shrimp
## Translucent coral-pink segmented crustacean with 6 curved tail segments, tail fan,
## long sweeping antennae, glossy bead eyes, paddle legs, and snapping front mandibles.
## Hops with tail-flicking arcs when lunging and thrashes violently when latched.

var _body_pivot: Node3D = null
var _tail_segs: Array[Node3D] = []
var _tail_fan: Node3D = null

var _antenna_l: Node3D = null
var _antenna_tip_l: Node3D = null
var _antenna_r: Node3D = null
var _antenna_tip_r: Node3D = null
var _antennule_l: Node3D = null
var _antennule_r: Node3D = null

var _cheliped_l: Node3D = null
var _cheliped_r: Node3D = null
var _paddles_l: Array[Node3D] = []
var _paddles_r: Array[Node3D] = []

var _shrimp_time: float = 0.0
var _hop_phase_offset: float = 0.0


func _init() -> void:
	hazard_name = "Desert Shrimp"
	tier = 2
	prefer_third_leg = true
	aggro_radius = 9.0
	move_speed = 4.0
	lunge_speed = 9.2
	patrol_radius = 2.8
	bite_impulse = 12.0
	tug_force = 34.0
	latch_duration = 1.6
	bite_cooldown = 2.6
	shake_linear_threshold = 11.0
	shake_angular_threshold = 9.0


func _ready() -> void:
	super._ready()
	_cache_shrimp_nodes()
	_hop_phase_offset = fmod(absf(float(get_instance_id()) * 0.479), TAU)


func _cache_shrimp_nodes() -> void:
	if _visual_root == null:
		return
	_body_pivot = _visual_root.get_node_or_null("BodyPivot") as Node3D
	if _body_pivot == null:
		return

	_antenna_l = _body_pivot.get_node_or_null("AntennaL") as Node3D
	_antenna_tip_l = _antenna_l.get_node_or_null("TipPivot") as Node3D if _antenna_l != null else null
	_antenna_r = _body_pivot.get_node_or_null("AntennaR") as Node3D
	_antenna_tip_r = _antenna_r.get_node_or_null("TipPivot") as Node3D if _antenna_r != null else null
	_antennule_l = _body_pivot.get_node_or_null("AntennuleL") as Node3D
	_antennule_r = _body_pivot.get_node_or_null("AntennuleR") as Node3D

	_cheliped_l = _body_pivot.get_node_or_null("ChelipedL") as Node3D
	_cheliped_r = _body_pivot.get_node_or_null("ChelipedR") as Node3D

	_paddles_l.clear()
	_paddles_r.clear()
	for i in range(1, 5):
		_paddles_l.append(_body_pivot.get_node_or_null("PaddleL%d" % i) as Node3D)
		_paddles_r.append(_body_pivot.get_node_or_null("PaddleR%d" % i) as Node3D)

	_tail_segs.clear()
	var current: Node3D = _body_pivot
	for i in range(1, 7):
		var seg := current.get_node_or_null("TailSeg%d" % i) as Node3D
		_tail_segs.append(seg)
		if seg != null:
			current = seg
		else:
			break

	_tail_fan = current.get_node_or_null("TailFan") as Node3D if current != null else null


func _on_hazard_animate(delta: float, state: int) -> void:
	if _body_pivot == null:
		_cache_shrimp_nodes()
	if _visual_root == null or _body_pivot == null:
		return

	_shrimp_time += delta
	var t := _shrimp_time + _hop_phase_offset

	var tail_curl := -0.22
	var tail_pitch_wave := 0.0
	var tail_yaw_wave := 0.0
	var tail_roll_wave := 0.0
	var tail_wave_freq := 4.0
	var paddle_freq := 9.0
	var paddle_amp := 0.35
	var whisker_amp := 0.18
	var whisker_freq := 4.5

	match state:
		HazardState.IDLE_PATROL:
			var mini_hop := maxf(0.0, sin(t * 2.2))
			var hop_y := pow(mini_hop, 4.0) * 0.10
			_body_pivot.position = Vector3(sin(t * 3.0) * 0.02, 0.25 + hop_y, 0.0)
			_body_pivot.rotation = Vector3(-0.08 + hop_y * 1.2, sin(t * 2.4) * 0.12, sin(t * 5.0) * 0.05)
			tail_curl = -0.22 + hop_y * 1.4
			tail_pitch_wave = 0.05
			tail_yaw_wave = 0.04
			tail_wave_freq = 5.0
			paddle_freq = 12.0
			paddle_amp = 0.40
		HazardState.EMERGING:
			# Coiling spring wind-up before lunging hop!
			var windup := sin(t * 16.0)
			var snap_pop := absf(windup) * 0.16
			_body_pivot.position = Vector3(0.0, 0.24 + snap_pop, 0.0)
			_body_pivot.rotation = Vector3(-0.32 + windup * 0.15, sin(t * 12.0) * 0.16, sin(t * 18.0) * 0.14)
			tail_curl = -0.34 + maxf(0.0, windup) * 0.28
			tail_pitch_wave = 0.16
			tail_yaw_wave = 0.12
			tail_wave_freq = 18.0
			paddle_freq = 24.0
			paddle_amp = 0.55
			whisker_amp = 0.34
			whisker_freq = 14.0
		HazardState.CHASING_LUNGE:
			# Erratic hopping / tail-flicking arcs!
			var cycle := fmod(t * 3.4 + sin(t * 1.7) * 0.12, 1.0)
			var arc_y := sin(cycle * PI)
			var erratic_x := sin(t * 8.5) * 0.07
			var flick_snap := 1.0 if cycle < 0.28 else 0.0
			_body_pivot.position = Vector3(erratic_x, 0.24 + arc_y * 0.42, 0.0)
			_body_pivot.rotation = Vector3(
				lerpf(-0.38, 0.32, cycle) + sin(t * 15.0) * 0.08,
				sin(t * 9.0) * 0.22,
				sin(t * 12.0) * 0.18
			)
			# Tail winds tight before takeoff, then whips straight/up on flick!
			tail_curl = lerpf(-0.36, 0.10, flick_snap) - (1.0 - flick_snap) * (cycle * 0.25)
			tail_pitch_wave = 0.14
			tail_yaw_wave = 0.10
			tail_wave_freq = 16.0
			paddle_freq = 28.0
			paddle_amp = 0.62
			whisker_amp = 0.42
			whisker_freq = 16.0
		HazardState.LATCHED:
			# Frantic tail-flopping thrash while clamped by front mandibles!
			_body_pivot.position = Vector3(sin(t * 22.0) * 0.035, 0.22 + cos(t * 19.0) * 0.025, -0.04)
			_body_pivot.rotation = Vector3(
				-0.25 + sin(t * 18.0) * 0.24,
				sin(t * 14.0) * 0.38,
				sin(t * 23.0) * 0.42
			)
			tail_curl = -0.14
			tail_pitch_wave = 0.34
			tail_yaw_wave = 0.32
			tail_roll_wave = 0.22
			tail_wave_freq = 22.0
			paddle_freq = 36.0
			paddle_amp = 0.70
			whisker_amp = 0.55
			whisker_freq = 22.0
		HazardState.DETACHED_COOLDOWN:
			_body_pivot.position = Vector3(0.0, 0.21, 0.0)
			_body_pivot.rotation = Vector3(0.10, sin(t * 7.0) * 0.14, 0.32 + sin(t * 9.0) * 0.12)
			tail_curl = -0.32
			tail_pitch_wave = 0.08
			tail_yaw_wave = 0.08
			tail_wave_freq = 7.0
			paddle_freq = 10.0
			paddle_amp = 0.25
		HazardState.SLEEPING:
			_body_pivot.position = Vector3(0.0, 0.18, 0.0)
			_body_pivot.rotation = Vector3(0.08, 0.0, 0.24)
			tail_curl = -0.35
			tail_pitch_wave = 0.02
			tail_wave_freq = 1.5
			paddle_freq = 2.0
			paddle_amp = 0.06
			whisker_amp = 0.04
			whisker_freq = 1.5

	# Hierarchical travelling wave down all 6 curved abdomen/tail segments!
	for i in range(_tail_segs.size()):
		var seg := _tail_segs[i]
		if seg == null:
			continue
		var phase := t * tail_wave_freq - float(i) * 0.55
		seg.rotation = Vector3(
			tail_curl + sin(phase) * tail_pitch_wave,
			cos(phase * 0.85) * tail_yaw_wave,
			sin(phase * 1.15) * tail_roll_wave
		)

	if _tail_fan != null:
		var fan_flap := sin(t * tail_wave_freq - 2.8) * (0.38 if state == HazardState.LATCHED else 0.22)
		_tail_fan.rotation = Vector3(fan_flap, cos(t * tail_wave_freq) * (tail_yaw_wave * 1.2), 0.0)

	# Sweeping antennae & sensory antennules.
	if _antenna_l != null:
		_antenna_l.rotation = Vector3(
			0.35 + sin(t * whisker_freq) * whisker_amp,
			-0.45 - cos(t * whisker_freq * 0.8) * whisker_amp,
			-0.18
		)
	if _antenna_tip_l != null:
		_antenna_tip_l.rotation = Vector3(
			0.22 + sin(t * whisker_freq - 0.7) * (whisker_amp * 1.3),
			-0.25,
			0.0
		)
	if _antenna_r != null:
		_antenna_r.rotation = Vector3(
			0.35 + cos(t * whisker_freq) * whisker_amp,
			0.45 + sin(t * whisker_freq * 0.8) * whisker_amp,
			0.18
		)
	if _antenna_tip_r != null:
		_antenna_tip_r.rotation = Vector3(
			0.22 + cos(t * whisker_freq - 0.7) * (whisker_amp * 1.3),
			0.25,
			0.0
		)
	if _antennule_l != null:
		_antennule_l.rotation.x = 0.15 + sin(t * whisker_freq * 1.5) * 0.22
	if _antennule_r != null:
		_antennule_r.rotation.x = 0.15 + cos(t * whisker_freq * 1.5) * 0.22

	# Snapping front chelipeds.
	var snap_l := absf(sin(t * (18.0 if state == HazardState.LATCHED else 8.0))) * 0.35
	var snap_r := absf(cos(t * (18.0 if state == HazardState.LATCHED else 8.0))) * 0.35
	if _cheliped_l != null:
		_cheliped_l.rotation = Vector3(0.25 + snap_l, 0.24 - snap_l * 0.4, 0.10)
	if _cheliped_r != null:
		_cheliped_r.rotation = Vector3(0.25 + snap_r, -0.24 + snap_r * 0.4, -0.10)

	# Fluttering paddle legs (pleopods).
	for i in range(4):
		var phase_p := t * paddle_freq + float(i) * 0.75
		var pl := _paddles_l[i]
		if pl != null:
			pl.rotation.x = 0.25 + sin(phase_p) * paddle_amp
		var pr := _paddles_r[i]
		if pr != null:
			pr.rotation.x = 0.25 + sin(phase_p + 0.5) * paddle_amp
