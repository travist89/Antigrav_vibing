extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 4 — Scary Little Face Hazard
## Floating cursed sandstone/obsidian idol head (~0.55m scale) with sunken glowing
## amber-red eyes, dilated tracking pupils, furrowed brow ridges, carved Egyptian
## cheek/nose markings, and violently chattering jagged-fanged jaws.

var _skull_group: Node3D = null
var _left_brow: Node3D = null
var _right_brow: Node3D = null
var _left_pupil: MeshInstance3D = null
var _right_pupil: MeshInstance3D = null
var _left_eyeball: MeshInstance3D = null
var _right_eyeball: MeshInstance3D = null
var _eye_material: StandardMaterial3D = null
var _bob_phase: float = 0.0
var _base_pupil_l: Vector3 = Vector3.ZERO
var _base_pupil_r: Vector3 = Vector3.ZERO


func _init() -> void:
	hazard_name = "Scary Little Face"
	tier = 4
	prefer_third_leg = true
	aggro_radius = 10.5
	move_speed = 4.2
	lunge_speed = 10.5
	bite_impulse = 19.0
	tug_force = 58.0
	latch_duration = 1.9
	bite_cooldown = 2.5
	patrol_radius = 2.6
	shake_linear_threshold = 12.0
	shake_angular_threshold = 10.0


func _ready() -> void:
	super._ready()
	_skull_group = get_node_or_null("VisualRoot/SkullGroup") as Node3D
	_left_brow = get_node_or_null("VisualRoot/SkullGroup/LeftBrow") as Node3D
	_right_brow = get_node_or_null("VisualRoot/SkullGroup/RightBrow") as Node3D
	_left_pupil = get_node_or_null("VisualRoot/SkullGroup/LeftEye/LeftPupil") as MeshInstance3D
	_right_pupil = get_node_or_null("VisualRoot/SkullGroup/RightEye/RightPupil") as MeshInstance3D
	_left_eyeball = get_node_or_null("VisualRoot/SkullGroup/LeftEye") as MeshInstance3D
	_right_eyeball = get_node_or_null("VisualRoot/SkullGroup/RightEye") as MeshInstance3D

	if _left_pupil != null:
		_base_pupil_l = _left_pupil.position
	if _right_pupil != null:
		_base_pupil_r = _right_pupil.position

	if _left_eyeball != null and _left_eyeball.mesh != null:
		var mat := _left_eyeball.mesh.surface_get_material(0)
		if mat is StandardMaterial3D:
			_eye_material = (mat as StandardMaterial3D).duplicate()
			_left_eyeball.set_surface_override_material(0, _eye_material)
			if _right_eyeball != null:
				_right_eyeball.set_surface_override_material(0, _eye_material)

	_bob_phase = fmod(absf(float(get_instance_id()) * 0.487), TAU)


func _on_hazard_animate(_delta: float, state: int) -> void:
	var t := _anim_time + _bob_phase

	if state == HazardState.SLEEPING:
		return

	# Menacing floating bob, tilt, and aggressive lunge posture.
	if _visual_root != null:
		var bob_y := sin(t * 3.8) * 0.08
		var pitch := 0.0
		var roll := sin(t * 2.3) * 0.07
		var yaw_wiggle := sin(t * 1.9) * 0.06

		if state == HazardState.EMERGING:
			bob_y = 0.06 + absf(sin(t * 20.0)) * 0.09
			pitch = -0.14
			roll = sin(t * 32.0) * 0.20
			yaw_wiggle = cos(t * 26.0) * 0.16
		elif state == HazardState.CHASING_LUNGE:
			bob_y = 0.10 + sin(t * 11.0) * 0.07
			pitch = 0.20 + sin(t * 16.0) * 0.08
			roll = sin(t * 15.0) * 0.14
			yaw_wiggle = cos(t * 13.0) * 0.08
		elif state == HazardState.LATCHED:
			bob_y = sin(t * 28.0) * 0.04
			pitch = 0.12 + sin(t * 25.0) * 0.14
			roll = sin(t * 30.0) * 0.24
			yaw_wiggle = cos(t * 22.0) * 0.18

		_visual_root.position.y = bob_y
		_visual_root.rotation = Vector3(pitch, yaw_wiggle, roll)

	# Violent jaw chattering while bobbing, lunging, and latching.
	var upper_ang := -0.08
	var lower_ang := 0.12
	if state == HazardState.LATCHED:
		var chatter := absf(sin(t * 34.0)) * 0.42 + absf(sin(t * 13.0)) * 0.14
		upper_ang = -0.06 - chatter * 0.72
		lower_ang = 0.08 + chatter
	elif state == HazardState.CHASING_LUNGE:
		var fierce_chatter := 0.20 + absf(sin(t * 26.0)) * 0.38
		upper_ang = -fierce_chatter * 0.70
		lower_ang = fierce_chatter
	elif state == HazardState.EMERGING:
		var snap_open := 0.32 + absf(sin(t * 18.0)) * 0.28
		upper_ang = -snap_open * 0.72
		lower_ang = snap_open
	else:
		# Eerie grinning chatter even on patrol.
		var idle_chatter := 0.07 + absf(sin(t * 9.5)) * 0.11
		upper_ang = -idle_chatter * 0.65
		lower_ang = idle_chatter

	if _jaw_upper != null and is_instance_valid(_jaw_upper):
		_jaw_upper.rotation.x = upper_ang
	if _jaw_lower != null and is_instance_valid(_jaw_lower):
		_jaw_lower.rotation.x = lower_ang

	# Furrowed angry brow ridges tighten during aggro/latch.
	var brow_furrow := 0.24
	if state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED:
		brow_furrow = 0.42 + sin(t * 18.0) * 0.05
	elif state == HazardState.EMERGING:
		brow_furrow = 0.36
	if _left_brow != null and is_instance_valid(_left_brow):
		_left_brow.rotation.z = -brow_furrow
	if _right_brow != null and is_instance_valid(_right_brow):
		_right_brow.rotation.z = brow_furrow

	# Glowing amber/red eye emission pulse.
	if _eye_material != null:
		var aggro_boost := 1.0
		if state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED:
			aggro_boost = 2.4 + absf(sin(t * 16.0)) * 1.1
			_eye_material.emission = Color(1.0, 0.22, 0.06, 1.0)
		elif state == HazardState.EMERGING:
			aggro_boost = 2.0
			_eye_material.emission = Color(1.0, 0.38, 0.08, 1.0)
		else:
			aggro_boost = 1.25 + sin(t * 3.5) * 0.25
			_eye_material.emission = Color(1.0, 0.48, 0.08, 1.0)
		_eye_material.emission_energy_multiplier = aggro_boost

	# Dilated pupils track forward / toward active target with slight frantic twitch.
	var look_offset := Vector3(sin(t * 2.1) * 0.008, cos(t * 1.7) * 0.005, 0.0)
	var track_body: RigidBody3D = _latched_body if _latched_body != null and is_instance_valid(_latched_body) else _chase_target
	if track_body != null and is_instance_valid(track_body) and _visual_root != null:
		var local_target := _visual_root.to_local(track_body.global_position)
		if local_target.length_squared() > 0.001:
			var dir := local_target.normalized()
			look_offset = Vector3(
				clampf(dir.x, -0.55, 0.55) * 0.022,
				clampf(dir.y, -0.45, 0.45) * 0.018,
				0.0
			)

	var dilation := 1.0
	if state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED:
		dilation = 1.32 + sin(t * 22.0) * 0.12
	elif state == HazardState.EMERGING:
		dilation = 1.22

	if _left_pupil != null and is_instance_valid(_left_pupil):
		_left_pupil.position = _base_pupil_l + look_offset
		_left_pupil.scale = Vector3(dilation, dilation, 1.0)
	if _right_pupil != null and is_instance_valid(_right_pupil):
		_right_pupil.position = _base_pupil_r + look_offset
		_right_pupil.scale = Vector3(dilation, dilation, 1.0)
