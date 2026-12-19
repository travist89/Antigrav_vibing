extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 1 Biting Hazard: Tiny Crab
## Scuttling desert-orange crab with 6 jointed legs, eyestalks, hinged snapping pincers,
## chattering mandibles, and 2 tiny non-colliding satellite baby crablings.

var _body_pivot: Node3D = null
var _eyestalk_l: Node3D = null
var _eyestalk_r: Node3D = null

var _pincer_arm_l: Node3D = null
var _pincer_arm_r: Node3D = null
var _pincer_upper_l: Node3D = null
var _pincer_upper_r: Node3D = null

var _legs_left: Array[Node3D] = []
var _knees_left: Array[Node3D] = []
var _legs_right: Array[Node3D] = []
var _knees_right: Array[Node3D] = []

var _baby_crab_1: Node3D = null
var _baby_crab_2: Node3D = null
var _baby_1_base_pos: Vector3 = Vector3(-0.48, 0.0, -0.20)
var _baby_2_base_pos: Vector3 = Vector3(0.50, 0.0, -0.16)

var _crab_time: float = 0.0
var _scuttle_phase: float = 0.0


func _init() -> void:
	hazard_name = "Tiny Crab"
	tier = 1
	prefer_third_leg = true
	aggro_radius = 8.0
	move_speed = 3.6
	lunge_speed = 8.0
	patrol_radius = 2.6
	bite_impulse = 8.0
	tug_force = 24.0
	latch_duration = 1.4
	bite_cooldown = 2.4
	shake_linear_threshold = 10.0
	shake_angular_threshold = 8.5


func _ready() -> void:
	super._ready()
	_cache_crab_nodes()
	_scuttle_phase = fmod(absf(float(get_instance_id()) * 0.613), TAU)


func _cache_crab_nodes() -> void:
	if _visual_root == null:
		return
	_body_pivot = _visual_root.get_node_or_null("BodyPivot") as Node3D
	if _body_pivot != null:
		_eyestalk_l = _body_pivot.get_node_or_null("EyestalkL") as Node3D
		_eyestalk_r = _body_pivot.get_node_or_null("EyestalkR") as Node3D

		_pincer_arm_l = _body_pivot.get_node_or_null("PincerArmL") as Node3D
		_pincer_arm_r = _body_pivot.get_node_or_null("PincerArmR") as Node3D
		if _pincer_arm_l != null:
			_pincer_upper_l = _pincer_arm_l.get_node_or_null("ClawPivot/UpperDactyl") as Node3D
		if _pincer_arm_r != null:
			_pincer_upper_r = _pincer_arm_r.get_node_or_null("ClawPivot/UpperDactyl") as Node3D

		_legs_left.clear()
		_knees_left.clear()
		_legs_right.clear()
		_knees_right.clear()
		for i in range(1, 4):
			var leg_l := _body_pivot.get_node_or_null("LegL%d" % i) as Node3D
			var knee_l := leg_l.get_node_or_null("KneePivot") as Node3D if leg_l != null else null
			_legs_left.append(leg_l)
			_knees_left.append(knee_l)

			var leg_r := _body_pivot.get_node_or_null("LegR%d" % i) as Node3D
			var knee_r := leg_r.get_node_or_null("KneePivot") as Node3D if leg_r != null else null
			_legs_right.append(leg_r)
			_knees_right.append(knee_r)

	_baby_crab_1 = _visual_root.get_node_or_null("BabyCrab1") as Node3D
	if _baby_crab_1 != null:
		_baby_1_base_pos = _baby_crab_1.position
	_baby_crab_2 = _visual_root.get_node_or_null("BabyCrab2") as Node3D
	if _baby_crab_2 != null:
		_baby_2_base_pos = _baby_crab_2.position


func _on_hazard_animate(delta: float, state: int) -> void:
	if _body_pivot == null:
		_cache_crab_nodes()
	if _visual_root == null or _body_pivot == null:
		return

	_crab_time += delta
	var t := _crab_time + _scuttle_phase

	var leg_speed := 7.0
	var leg_amp := 0.28
	var pincer_snap_speed := 5.0
	var pincer_open_max := 0.52
	var body_bob := 0.015
	var body_roll := 0.06

	match state:
		HazardState.IDLE_PATROL:
			leg_speed = 9.0
			leg_amp = 0.30
			pincer_snap_speed = 4.2
			pincer_open_max = 0.42
			body_bob = 0.018
			body_roll = 0.08
			_body_pivot.position = Vector3(
				sin(t * 4.5) * 0.025,
				0.22 + absf(sin(t * 9.0)) * body_bob,
				0.0
			)
			_body_pivot.rotation = Vector3(
				0.03 * sin(t * 3.0),
				sin(t * 2.2) * 0.18,
				sin(t * 9.0) * body_roll
			)
		HazardState.EMERGING:
			leg_speed = 16.0
			leg_amp = 0.40
			pincer_snap_speed = 16.0
			pincer_open_max = 0.78
			var emerge_pop := 0.06 + absf(sin(t * 14.0)) * 0.04
			_body_pivot.position = Vector3(0.0, 0.22 + emerge_pop, 0.0)
			_body_pivot.rotation = Vector3(-0.22, sin(t * 18.0) * 0.12, sin(t * 16.0) * 0.14)
		HazardState.CHASING_LUNGE:
			leg_speed = 22.0
			leg_amp = 0.48
			pincer_snap_speed = 20.0
			pincer_open_max = 0.82
			# Sideways-canted aggressive crab scuttle!
			_body_pivot.position = Vector3(
				sin(t * 14.0) * 0.045,
				0.23 + absf(sin(t * 22.0)) * 0.05,
				0.0
			)
			_body_pivot.rotation = Vector3(
				-0.14 + sin(t * 11.0) * 0.06,
				0.32 * sin(t * 5.0),
				sin(t * 22.0) * 0.18
			)
		HazardState.LATCHED:
			leg_speed = 32.0
			leg_amp = 0.56
			pincer_snap_speed = 28.0
			pincer_open_max = 0.58
			# Clamped onto leg/torso, kicking furiously and sawing side-to-side.
			_body_pivot.position = Vector3(sin(t * 24.0) * 0.03, 0.18, 0.04)
			_body_pivot.rotation = Vector3(
				-0.38 + sin(t * 20.0) * 0.12,
				sin(t * 16.0) * 0.22,
				sin(t * 26.0) * 0.26
			)
		HazardState.DETACHED_COOLDOWN:
			leg_speed = 11.0
			leg_amp = 0.24
			pincer_snap_speed = 3.0
			pincer_open_max = 0.22
			_body_pivot.position = Vector3(0.0, 0.19, 0.0)
			_body_pivot.rotation = Vector3(0.10, sin(t * 6.0) * 0.10, sin(t * 11.0) * 0.08)
		HazardState.SLEEPING:
			leg_speed = 1.8
			leg_amp = 0.05
			pincer_snap_speed = 1.2
			pincer_open_max = 0.12
			_body_pivot.position = Vector3(0.0, 0.16, 0.0)
			_body_pivot.rotation = Vector3(0.05, 0.0, 0.0)

	# Tripod gait across 6 jointed legs: (L1, R2, L3) vs (R1, L2, R3).
	var base_yaw_l := [0.42, 0.0, -0.44]
	var base_yaw_r := [-0.42, 0.0, 0.44]
	for i in range(3):
		var phase_l := t * leg_speed + (0.0 if i != 1 else PI)
		var phase_r := t * leg_speed + (PI if i != 1 else 0.0)

		var leg_l := _legs_left[i]
		if leg_l != null:
			var stride_l := sin(phase_l) * leg_amp
			var lift_l := maxf(0.0, cos(phase_l)) * (leg_amp * 0.85)
			leg_l.rotation.y = base_yaw_l[i] + stride_l
			leg_l.rotation.z = lift_l
		var knee_l := _knees_left[i]
		if knee_l != null:
			knee_l.rotation.z = -0.18 + sin(phase_l) * (leg_amp * 0.65)

		var leg_r := _legs_right[i]
		if leg_r != null:
			var stride_r := sin(phase_r) * leg_amp
			var lift_r := maxf(0.0, cos(phase_r)) * (leg_amp * 0.85)
			leg_r.rotation.y = base_yaw_r[i] - stride_r
			leg_r.rotation.z = -lift_r
		var knee_r := _knees_right[i]
		if knee_r != null:
			knee_r.rotation.z = 0.18 - sin(phase_r) * (leg_amp * 0.65)

	# Hinged snapping pincers (asymmetric snappy clacks!).
	var snap_wave_l := pow(absf(sin(t * pincer_snap_speed)), 2.2)
	var snap_wave_r := pow(absf(sin(t * pincer_snap_speed + 0.85)), 2.2)
	var arm_reach := 0.25 if (state == HazardState.CHASING_LUNGE or state == HazardState.EMERGING) else 0.0
	var arm_raise := -0.35 if state == HazardState.EMERGING else (-0.15 if state == HazardState.LATCHED else 0.0)

	if _pincer_arm_l != null:
		_pincer_arm_l.rotation = Vector3(
			arm_raise + sin(t * pincer_snap_speed) * 0.12,
			0.22 - arm_reach * 0.45 + cos(t * 7.0) * 0.10,
			0.08
		)
	if _pincer_arm_r != null:
		_pincer_arm_r.rotation = Vector3(
			arm_raise + cos(t * pincer_snap_speed) * 0.12,
			-0.22 + arm_reach * 0.45 - cos(t * 7.0) * 0.10,
			-0.08
		)
	if _pincer_upper_l != null:
		_pincer_upper_l.rotation.x = -0.06 - snap_wave_l * pincer_open_max
	if _pincer_upper_r != null:
		_pincer_upper_r.rotation.x = -0.06 - snap_wave_r * pincer_open_max

	# Eyestalks twitching independently.
	if _eyestalk_l != null:
		_eyestalk_l.rotation = Vector3(
			0.12 + sin(t * 5.2) * 0.10,
			sin(t * 3.7) * 0.16,
			0.18 + cos(t * 4.1) * 0.06
		)
	if _eyestalk_r != null:
		_eyestalk_r.rotation = Vector3(
			0.12 + cos(t * 4.8) * 0.10,
			cos(t * 3.3) * 0.16,
			-0.18 - sin(t * 4.5) * 0.06
		)

	# Satellite baby crablings scuttling playfully around the main crab!
	_animate_baby_crab(_baby_crab_1, _baby_1_base_pos, t, 1.0, state)
	_animate_baby_crab(_baby_crab_2, _baby_2_base_pos, t + 1.9, -1.0, state)


func _animate_baby_crab(baby: Node3D, base_pos: Vector3, t: float, dir_sign: float, state: int) -> void:
	if baby == null:
		return
	if state == HazardState.SLEEPING:
		baby.position = base_pos + Vector3(0.0, -0.02, 0.0)
		baby.rotation = Vector3.ZERO
		return

	var speed_mult := 2.2 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 1.0
	var hop := absf(sin(t * 7.5 * speed_mult)) * (0.07 if state == HazardState.LATCHED else 0.035)
	var orbit_r := 0.09 if state != HazardState.LATCHED else 0.05
	baby.position = base_pos + Vector3(
		cos(t * 2.8 * speed_mult) * orbit_r * dir_sign,
		hop,
		sin(t * 3.6 * speed_mult) * orbit_r
	)
	baby.rotation = Vector3(
		sin(t * 9.0 * speed_mult) * 0.12,
		t * 1.4 * dir_sign if state == HazardState.LATCHED else sin(t * 3.1) * 0.55 * dir_sign,
		sin(t * 14.0 * speed_mult) * 0.22
	)
