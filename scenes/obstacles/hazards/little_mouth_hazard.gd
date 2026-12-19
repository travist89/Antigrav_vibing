extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 3 — Little Mouth Hazard
## Disembodied fleshy/cursed-sandstone jaws emerging from burrowed sand pockets
## with interlocking bone teeth, lolling tongue, and snapping chomp animation.

var _burrow_ring: Node3D = null
var _tongue_root: Node3D = null
var _throat_core: Node3D = null
var _emerge_progress: float = 0.0
var _snap_phase: float = 0.0


func _init() -> void:
	hazard_name = "Little Mouth"
	tier = 3
	prefer_third_leg = true
	aggro_radius = 9.5
	move_speed = 3.4
	lunge_speed = 9.0
	bite_impulse = 15.0
	tug_force = 46.0
	latch_duration = 1.8
	bite_cooldown = 2.6
	patrol_radius = 2.2
	shake_linear_threshold = 11.5
	shake_angular_threshold = 9.5


func _ready() -> void:
	super._ready()
	_burrow_ring = get_node_or_null("VisualRoot/BurrowRing") as Node3D
	_tongue_root = get_node_or_null("VisualRoot/JawLower/TongueRoot") as Node3D
	_throat_core = get_node_or_null("VisualRoot/ThroatCore") as Node3D
	_snap_phase = fmod(absf(float(get_instance_id()) * 0.613), TAU)


func _on_hazard_animate(delta: float, state: int) -> void:
	var t := _anim_time + _snap_phase

	if state == HazardState.SLEEPING:
		if _burrow_ring != null:
			_burrow_ring.visible = false
		return

	# Smoothly track emergence height (burrowed low while patrolling, bursting up to bite).
	var target_emerge := 0.0
	if state == HazardState.EMERGING:
		target_emerge = 0.85
	elif state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED:
		target_emerge = 1.0
	elif state == HazardState.IDLE_PATROL:
		target_emerge = 0.25
	else:
		target_emerge = 0.1
	_emerge_progress = lerpf(_emerge_progress, target_emerge, clampf(delta * 10.0, 0.0, 1.0))

	if _visual_root != null:
		var root_y := lerpf(-0.10, 0.08, _emerge_progress)
		var roll_wiggle := 0.0
		var pitch_tilt := 0.0
		var squash := 1.0

		if state == HazardState.EMERGING:
			root_y += sin(t * 36.0) * 0.035
			roll_wiggle = sin(t * 28.0) * 0.18
			squash = 1.08 + sin(t * 22.0) * 0.08
		elif state == HazardState.CHASING_LUNGE:
			root_y += absf(sin(t * 14.0)) * 0.07
			pitch_tilt = 0.18 + sin(t * 18.0) * 0.08
			roll_wiggle = sin(t * 12.0) * 0.14
		elif state == HazardState.LATCHED:
			root_y = 0.02 + sin(t * 26.0) * 0.03
			roll_wiggle = sin(t * 24.0) * 0.26
			pitch_tilt = cos(t * 21.0) * 0.16
			squash = 1.0 + sin(t * 34.0) * 0.06
		else:
			root_y += sin(t * 3.4) * 0.025
			roll_wiggle = sin(t * 2.2) * 0.08

		_visual_root.position.y = root_y
		_visual_root.rotation.z = roll_wiggle
		_visual_root.rotation.x = pitch_tilt
		_visual_root.scale = Vector3(squash, 2.0 - squash, squash)

	# Aggressive jaw snapping override (sharper snap-shut curve than default sine).
	var upper_ang := -0.14
	var lower_ang := 0.16
	if state == HazardState.LATCHED:
		var snap := pow(absf(sin(t * 19.0)), 0.45)
		upper_ang = -0.05 - snap * 0.42
		lower_ang = 0.05 + snap * 0.48
	elif state == HazardState.CHASING_LUNGE:
		# Wide open anticipation punctuated by sudden snaps.
		var cycle := fmod(t * 4.2, 1.0)
		var snap_shut := 1.0 - smoothstep(0.72, 0.88, cycle) + smoothstep(0.88, 1.0, cycle)
		var open_amt := lerpf(0.06, 0.62, snap_shut)
		upper_ang = -open_amt * 0.88
		lower_ang = open_amt
	elif state == HazardState.EMERGING:
		var burst := 0.42 + absf(sin(t * 14.0)) * 0.28
		upper_ang = -burst * 0.85
		lower_ang = burst
	else:
		var idle_breathe := 0.08 + absf(sin(t * 2.8)) * 0.10
		upper_ang = -idle_breathe * 0.85
		lower_ang = idle_breathe

	if _jaw_upper != null and is_instance_valid(_jaw_upper):
		_jaw_upper.rotation.x = upper_ang
	if _jaw_lower != null and is_instance_valid(_jaw_lower):
		_jaw_lower.rotation.x = lower_ang

	# Lolling dark-red tongue whip/waggle.
	if _tongue_root != null and is_instance_valid(_tongue_root):
		var tongue_speed := 15.0 if state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED else 4.5
		var tongue_amp := 0.28 if state == HazardState.CHASING_LUNGE else 0.14
		_tongue_root.rotation.x = 0.16 + sin(t * tongue_speed) * tongue_amp
		_tongue_root.rotation.y = cos(t * (tongue_speed * 0.72)) * (tongue_amp * 0.9)
		_tongue_root.rotation.z = sin(t * (tongue_speed * 0.55)) * 0.22

	# Subtle throat pulse.
	if _throat_core != null and is_instance_valid(_throat_core):
		var pulse := 1.0 + sin(t * 6.0) * 0.06
		_throat_core.scale = Vector3(pulse, pulse, 1.0)

	# Sand-burrow dust ring: active on ground, hidden when latched onto a moving limb.
	if _burrow_ring != null and is_instance_valid(_burrow_ring):
		var show_ring := (state != HazardState.LATCHED)
		_burrow_ring.visible = show_ring
		if show_ring:
			var ring_scale := 0.85
			if state == HazardState.EMERGING:
				ring_scale = 1.25 + sin(t * 24.0) * 0.12
				_burrow_ring.rotation.y += delta * 4.5
			elif state == HazardState.CHASING_LUNGE:
				ring_scale = 0.72 + absf(sin(t * 10.0)) * 0.14
				_burrow_ring.rotation.y += delta * 2.2
			else:
				ring_scale = 0.95 + sin(t * 2.4) * 0.05
				_burrow_ring.rotation.y += delta * 0.35
			_burrow_ring.scale = Vector3(ring_scale, 1.0, ring_scale)
