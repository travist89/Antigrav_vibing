extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 7 Hazard — Scary Unwrapped Mummy
## Full ~1.85m lanky desiccated unwrapped mummy: exposed yellowed skull with
## blazing crimson eyes & snapping fangs, visible ribcage & spine, shriveled
## dark-leather torso/pelvis, gaunt clawed arms, tattered linen scraps, and
## shambling/lunging limb animation. Aggressively targets Torso & leg!

var _upper_body_pivot: Node3D = null
var _shoulder_l: Node3D = null
var _shoulder_r: Node3D = null
var _elbow_l: Node3D = null
var _elbow_r: Node3D = null
var _hip_l: Node3D = null
var _hip_r: Node3D = null
var _knee_l: Node3D = null
var _knee_r: Node3D = null
var _dangling_scraps: Array[Node3D] = []
var _crimson_eye_mat: StandardMaterial3D = null
var _jaw_phase: float = 0.0
var _base_jaw_upper_pos: Vector3 = Vector3(0.0, 1.62, 0.08)
var _base_jaw_lower_pos: Vector3 = Vector3(0.0, 1.54, 0.07)


func _init() -> void:
	hazard_name = "Scary Unwrapped Mummy"
	tier = 7
	prefer_third_leg = false
	aggro_radius = 13.5
	move_speed = 5.0
	lunge_speed = 12.8
	bite_impulse = 35.0
	tug_force = 95.0
	latch_duration = 2.4
	bite_cooldown = 2.4
	shake_linear_threshold = 14.0
	shake_angular_threshold = 11.5
	patrol_radius = 2.6


func _ready() -> void:
	super._ready()
	if _jaw_upper != null:
		_base_jaw_upper_pos = _jaw_upper.position
	if _jaw_lower != null:
		_base_jaw_lower_pos = _jaw_lower.position
	_build_unwrapped_mummy_body()


func _build_unwrapped_mummy_body() -> void:
	if _visual_root == null:
		return

	var bone_mat := StandardMaterial3D.new()
	bone_mat.albedo_color = Color(0.82, 0.75, 0.52, 1.0)
	bone_mat.roughness = 0.78

	var old_bone_mat := StandardMaterial3D.new()
	old_bone_mat.albedo_color = Color(0.66, 0.58, 0.39, 1.0)
	old_bone_mat.roughness = 0.85

	var leather_mat := StandardMaterial3D.new()
	leather_mat.albedo_color = Color(0.19, 0.13, 0.10, 1.0)
	leather_mat.roughness = 0.90

	var sinew_mat := StandardMaterial3D.new()
	sinew_mat.albedo_color = Color(0.32, 0.18, 0.14, 1.0)
	sinew_mat.roughness = 0.86

	var scrap_mat := StandardMaterial3D.new()
	scrap_mat.albedo_color = Color(0.68, 0.61, 0.45, 1.0)
	scrap_mat.roughness = 0.96
	scrap_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var dark_void := StandardMaterial3D.new()
	dark_void.albedo_color = Color(0.03, 0.02, 0.02, 1.0)
	dark_void.roughness = 0.98

	_crimson_eye_mat = StandardMaterial3D.new()
	_crimson_eye_mat.albedo_color = Color(1.0, 0.12, 0.08, 1.0)
	_crimson_eye_mat.emission_enabled = true
	_crimson_eye_mat.emission = Color(1.0, 0.06, 0.04, 1.0)
	_crimson_eye_mat.emission_energy_multiplier = 4.2

	# 1. Exposed Yellowed Skull (`JawUpper` & `JawLower`)
	if _jaw_upper != null:
		var cranium := MeshInstance3D.new()
		var cran_sph := SphereMesh.new()
		cran_sph.radius = 0.18
		cran_sph.height = 0.36
		cranium.mesh = cran_sph
		cranium.material_override = bone_mat
		cranium.position = Vector3(0.0, 0.12, -0.02)
		cranium.scale = Vector3(0.92, 1.05, 1.12)
		_jaw_upper.add_child(cranium)

		var maxilla := MeshInstance3D.new()
		var max_box := BoxMesh.new()
		max_box.size = Vector3(0.22, 0.11, 0.22)
		maxilla.mesh = max_box
		maxilla.material_override = bone_mat
		maxilla.position = Vector3(0.0, 0.02, 0.09)
		_jaw_upper.add_child(maxilla)

		# Brow ridge & nasal recess
		var brow := MeshInstance3D.new()
		var brow_box := BoxMesh.new()
		brow_box.size = Vector3(0.28, 0.055, 0.12)
		brow.mesh = brow_box
		brow.material_override = old_bone_mat
		brow.position = Vector3(0.0, 0.15, 0.14)
		_jaw_upper.add_child(brow)

		var nose_hole := MeshInstance3D.new()
		var nose_box := BoxMesh.new()
		nose_box.size = Vector3(0.045, 0.065, 0.05)
		nose_hole.mesh = nose_box
		nose_hole.material_override = dark_void
		nose_hole.position = Vector3(0.0, 0.075, 0.19)
		_jaw_upper.add_child(nose_hole)

		# Clinging rotted bandage strip across crown/temple
		var temple_scrap := MeshInstance3D.new()
		var ts_box := BoxMesh.new()
		ts_box.size = Vector3(0.32, 0.055, 0.26)
		temple_scrap.mesh = ts_box
		temple_scrap.material_override = scrap_mat
		temple_scrap.position = Vector3(0.02, 0.22, -0.02)
		temple_scrap.rotation = Vector3(0.15, 0.12, -0.22)
		_jaw_upper.add_child(temple_scrap)

		for side in [-1.0, 1.0]:
			var cheek := MeshInstance3D.new()
			var ch_box := BoxMesh.new()
			ch_box.size = Vector3(0.075, 0.065, 0.14)
			cheek.mesh = ch_box
			cheek.material_override = old_bone_mat
			cheek.position = Vector3(side * 0.105, 0.065, 0.11)
			_jaw_upper.add_child(cheek)

			var socket := MeshInstance3D.new()
			var sock_sph := SphereMesh.new()
			sock_sph.radius = 0.048
			sock_sph.height = 0.08
			socket.mesh = sock_sph
			socket.material_override = dark_void
			socket.position = Vector3(side * 0.07, 0.115, 0.155)
			_jaw_upper.add_child(socket)

			var eye := MeshInstance3D.new()
			var eye_sph := SphereMesh.new()
			eye_sph.radius = 0.026
			eye_sph.height = 0.05
			eye.mesh = eye_sph
			eye.material_override = _crimson_eye_mat
			eye.position = Vector3(side * 0.07, 0.115, 0.185)
			_jaw_upper.add_child(eye)

			var fang := MeshInstance3D.new()
			fang.mesh = _make_fang_mesh(0.022, 0.095, -1.0)
			fang.material_override = bone_mat
			fang.position = Vector3(side * 0.078, -0.025, 0.18)
			_jaw_upper.add_child(fang)

		for tx in [-0.042, 0.0, 0.042]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.015, 0.065, -1.0)
			tooth.material_override = bone_mat
			tooth.position = Vector3(tx, -0.02, 0.19)
			_jaw_upper.add_child(tooth)

	if _jaw_lower != null:
		var mandible := MeshInstance3D.new()
		var man_box := BoxMesh.new()
		man_box.size = Vector3(0.20, 0.065, 0.21)
		mandible.mesh = man_box
		mandible.material_override = bone_mat
		mandible.position = Vector3(0.0, -0.035, 0.08)
		_jaw_lower.add_child(mandible)

		var throat := MeshInstance3D.new()
		var th_box := BoxMesh.new()
		th_box.size = Vector3(0.14, 0.04, 0.14)
		throat.mesh = th_box
		throat.material_override = dark_void
		throat.position = Vector3(0.0, -0.005, 0.08)
		_jaw_lower.add_child(throat)

		for side in [-1.0, 1.0]:
			var fang := MeshInstance3D.new()
			fang.mesh = _make_fang_mesh(0.020, 0.088, 1.0)
			fang.material_override = bone_mat
			fang.position = Vector3(side * 0.072, -0.005, 0.175)
			_jaw_lower.add_child(fang)

		for tx in [-0.038, 0.0, 0.038]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.014, 0.06, 1.0)
			tooth.material_override = bone_mat
			tooth.position = Vector3(tx, -0.005, 0.185)
			_jaw_lower.add_child(tooth)

	# 2. Upper Body Pivot: Spine Segments, Shriveled Leather Thorax, Ribcage, Pelvis, Arms
	_upper_body_pivot = _visual_root.get_node_or_null("UpperBodyPivot") as Node3D
	if _upper_body_pivot == null:
		_upper_body_pivot = Node3D.new()
		_upper_body_pivot.name = "UpperBodyPivot"
		_visual_root.add_child(_upper_body_pivot)

	# Pelvis & shriveled dark-leather loin wrap (y ~ 0.85)
	var pelvis_core := MeshInstance3D.new()
	var pel_box := BoxMesh.new()
	pel_box.size = Vector3(0.36, 0.16, 0.22)
	pelvis_core.mesh = pel_box
	pelvis_core.material_override = leather_mat
	pelvis_core.position = Vector3(0.0, 0.86, 0.0)
	_upper_body_pivot.add_child(pelvis_core)

	for side in [-1.0, 1.0]:
		var hip_crest := MeshInstance3D.new()
		var hc_box := BoxMesh.new()
		hc_box.size = Vector3(0.11, 0.15, 0.20)
		hip_crest.mesh = hc_box
		hip_crest.material_override = old_bone_mat
		hip_crest.position = Vector3(side * 0.16, 0.88, 0.01)
		hip_crest.rotation.z = side * -0.25
		_upper_body_pivot.add_child(hip_crest)

	# Segmented Spine Column (6 vertebrae from pelvis y=0.92 up to neck y=1.52)
	for v in range(7):
		var y_v := 0.94 + float(v) * 0.095
		var vert := MeshInstance3D.new()
		var v_cyl := CylinderMesh.new()
		v_cyl.top_radius = 0.055
		v_cyl.bottom_radius = 0.062
		v_cyl.height = 0.075
		vert.mesh = v_cyl
		vert.material_override = bone_mat if v % 2 == 0 else old_bone_mat
		vert.position = Vector3(0.0, y_v, -0.05 + float(v) * 0.012)
		_upper_body_pivot.add_child(vert)

		# Dorsal spine knob sticking out the back
		var knob := MeshInstance3D.new()
		var k_box := BoxMesh.new()
		k_box.size = Vector3(0.036, 0.04, 0.07)
		knob.mesh = k_box
		knob.material_override = bone_mat
		knob.position = Vector3(0.0, y_v, -0.10 + float(v) * 0.012)
		_upper_body_pivot.add_child(knob)

	# Shriveled dark-leather sunken torso / abdomen core inside ribcage
	var shriveled_torso := MeshInstance3D.new()
	var st_cyl := CylinderMesh.new()
	st_cyl.top_radius = 0.16
	st_cyl.bottom_radius = 0.11
	st_cyl.height = 0.44
	shriveled_torso.mesh = st_cyl
	shriveled_torso.material_override = leather_mat
	shriveled_torso.position = Vector3(0.0, 1.24, 0.01)
	shriveled_torso.scale = Vector3(1.15, 1.0, 0.78)
	_upper_body_pivot.add_child(shriveled_torso)

	# Sternum & 5 pairs of visible curved ribs
	var sternum := MeshInstance3D.new()
	var stern_box := BoxMesh.new()
	stern_box.size = Vector3(0.06, 0.28, 0.045)
	sternum.mesh = stern_box
	sternum.material_override = old_bone_mat
	sternum.position = Vector3(0.0, 1.32, 0.13)
	_upper_body_pivot.add_child(sternum)

	for r in range(5):
		var ry := 1.41 - float(r) * 0.065
		var rw := 0.21 - float(r) * 0.014
		for side in [-1.0, 1.0]:
			var rib := MeshInstance3D.new()
			var rib_tor := TorusMesh.new()
			rib_tor.inner_radius = rw * 0.72
			rib_tor.outer_radius = rw * 0.90
			rib_tor.rings = 14
			rib_tor.ring_segments = 6
			rib.mesh = rib_tor
			rib.material_override = bone_mat if r < 3 else old_bone_mat
			rib.position = Vector3(side * 0.05, ry, 0.02)
			rib.scale = Vector3(0.95, 0.42, 0.75)
			rib.rotation = Vector3(0.22, side * 0.18, side * -0.15)
			_upper_body_pivot.add_child(rib)

	# Clavicles / Shoulder Ridge
	for side in [-1.0, 1.0]:
		var clav := MeshInstance3D.new()
		var cl_cyl := CylinderMesh.new()
		cl_cyl.top_radius = 0.028
		cl_cyl.bottom_radius = 0.032
		cl_cyl.height = 0.26
		clav.mesh = cl_cyl
		clav.material_override = bone_mat
		clav.position = Vector3(side * 0.15, 1.47, 0.04)
		clav.rotation.z = side * 1.42
		_upper_body_pivot.add_child(clav)

	# Gaunt Reaching Arms with Clawed Hands
	var arm_l_data := _build_clawed_arm(-1.0, bone_mat, sinew_mat)
	_shoulder_l = arm_l_data["shoulder"]
	_elbow_l = arm_l_data["elbow"]
	_upper_body_pivot.add_child(_shoulder_l)

	var arm_r_data := _build_clawed_arm(1.0, bone_mat, sinew_mat)
	_shoulder_r = arm_r_data["shoulder"]
	_elbow_r = arm_r_data["elbow"]
	_upper_body_pivot.add_child(_shoulder_r)

	# Tattered Dangling Linen Scraps hanging from pelvis, ribs, and arms
	_dangling_scraps.clear()
	var scrap_anchors := [
		{"parent": _upper_body_pivot, "pos": Vector3(-0.18, 0.85, 0.08), "len": 0.36, "w": 0.10},
		{"parent": _upper_body_pivot, "pos": Vector3(0.18, 0.85, 0.08), "len": 0.34, "w": 0.09},
		{"parent": _upper_body_pivot, "pos": Vector3(0.0, 0.84, -0.12), "len": 0.42, "w": 0.12},
		{"parent": _upper_body_pivot, "pos": Vector3(-0.22, 1.24, -0.08), "len": 0.32, "w": 0.08},
		{"parent": _upper_body_pivot, "pos": Vector3(0.22, 1.26, -0.08), "len": 0.30, "w": 0.08},
		{"parent": _elbow_l, "pos": Vector3(-0.02, -0.02, 0.08), "len": 0.28, "w": 0.07},
		{"parent": _elbow_r, "pos": Vector3(0.02, -0.02, 0.08), "len": 0.28, "w": 0.07},
	]
	for spec in scrap_anchors:
		var pivot := Node3D.new()
		pivot.position = spec["pos"]
		(spec["parent"] as Node3D).add_child(pivot)

		var scrap := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(float(spec["w"]), float(spec["len"]), 0.015)
		scrap.mesh = sb
		scrap.material_override = scrap_mat
		scrap.position = Vector3(0.0, -float(spec["len"]) * 0.5, 0.0)
		pivot.add_child(scrap)
		_dangling_scraps.append(pivot)

	# 3. Lanky Articulated Legs (Feet grounded at y = 0.0)
	var leg_l_data := _build_lanky_leg(-1.0, bone_mat, sinew_mat)
	_hip_l = leg_l_data["hip"]
	_knee_l = leg_l_data["knee"]
	_visual_root.add_child(_hip_l)

	var leg_r_data := _build_lanky_leg(1.0, bone_mat, sinew_mat)
	_hip_r = leg_r_data["hip"]
	_knee_r = leg_r_data["knee"]
	_visual_root.add_child(_hip_r)


func _build_clawed_arm(side: float, bone_mat: Material, sinew_mat: Material) -> Dictionary:
	var shoulder := Node3D.new()
	shoulder.name = "Shoulder_%s" % ("L" if side < 0.0 else "R")
	shoulder.position = Vector3(side * 0.27, 1.44, 0.02)

	var u_bone := MeshInstance3D.new()
	var ub_cyl := CylinderMesh.new()
	ub_cyl.top_radius = 0.032
	ub_cyl.bottom_radius = 0.028
	ub_cyl.height = 0.36
	u_bone.mesh = ub_cyl
	u_bone.material_override = bone_mat
	u_bone.rotation.x = PI * 0.5
	u_bone.position = Vector3(0.0, -0.06, 0.16)
	shoulder.add_child(u_bone)

	var u_sinew := MeshInstance3D.new()
	var us_cyl := CylinderMesh.new()
	us_cyl.top_radius = 0.042
	us_cyl.bottom_radius = 0.036
	us_cyl.height = 0.20
	u_sinew.mesh = us_cyl
	u_sinew.material_override = sinew_mat
	u_sinew.rotation.x = PI * 0.5
	u_sinew.position = Vector3(0.0, -0.04, 0.12)
	shoulder.add_child(u_sinew)

	var elbow := Node3D.new()
	elbow.name = "Elbow_%s" % ("L" if side < 0.0 else "R")
	elbow.position = Vector3(0.0, -0.08, 0.32)
	shoulder.add_child(elbow)

	var f_bone := MeshInstance3D.new()
	var fb_cyl := CylinderMesh.new()
	fb_cyl.top_radius = 0.026
	fb_cyl.bottom_radius = 0.024
	fb_cyl.height = 0.34
	f_bone.mesh = fb_cyl
	f_bone.material_override = bone_mat
	f_bone.rotation.x = PI * 0.5
	f_bone.position = Vector3(0.0, 0.0, 0.16)
	elbow.add_child(f_bone)

	var palm := MeshInstance3D.new()
	var palm_box := BoxMesh.new()
	palm_box.size = Vector3(0.085, 0.035, 0.095)
	palm.mesh = palm_box
	palm.material_override = sinew_mat
	palm.position = Vector3(0.0, 0.0, 0.35)
	elbow.add_child(palm)

	# 4 long bony claws + thumb
	for c in range(4):
		var claw := MeshInstance3D.new()
		claw.mesh = _make_fang_mesh(0.012, 0.13, 1.0)
		claw.material_override = bone_mat
		claw.rotation.x = PI * 0.58
		claw.position = Vector3((float(c) - 1.5) * 0.022, -0.005, 0.39)
		elbow.add_child(claw)

	var thumb := MeshInstance3D.new()
	thumb.mesh = _make_fang_mesh(0.012, 0.095, 1.0)
	thumb.material_override = bone_mat
	thumb.rotation = Vector3(PI * 0.5, side * -0.5, 0.0)
	thumb.position = Vector3(-side * 0.045, -0.01, 0.36)
	elbow.add_child(thumb)

	return {"shoulder": shoulder, "elbow": elbow}


func _build_lanky_leg(side: float, bone_mat: Material, sinew_mat: Material) -> Dictionary:
	var hip := Node3D.new()
	hip.name = "Hip_%s" % ("L" if side < 0.0 else "R")
	hip.position = Vector3(side * 0.14, 0.82, 0.0)

	var femur := MeshInstance3D.new()
	var fem_cyl := CylinderMesh.new()
	fem_cyl.top_radius = 0.045
	fem_cyl.bottom_radius = 0.036
	fem_cyl.height = 0.42
	femur.mesh = fem_cyl
	femur.material_override = bone_mat
	femur.position = Vector3(0.0, -0.21, 0.0)
	hip.add_child(femur)

	var thigh_sinew := MeshInstance3D.new()
	var ts_cyl := CylinderMesh.new()
	ts_cyl.top_radius = 0.056
	ts_cyl.bottom_radius = 0.042
	ts_cyl.height = 0.24
	thigh_sinew.mesh = ts_cyl
	thigh_sinew.material_override = sinew_mat
	thigh_sinew.position = Vector3(0.0, -0.15, 0.0)
	hip.add_child(thigh_sinew)

	var knee := Node3D.new()
	knee.name = "Knee_%s" % ("L" if side < 0.0 else "R")
	knee.position = Vector3(0.0, -0.41, 0.0)
	hip.add_child(knee)

	var shin := MeshInstance3D.new()
	var sh_cyl := CylinderMesh.new()
	sh_cyl.top_radius = 0.034
	sh_cyl.bottom_radius = 0.028
	sh_cyl.height = 0.40
	shin.mesh = sh_cyl
	shin.material_override = bone_mat
	shin.position = Vector3(0.0, -0.20, 0.0)
	knee.add_child(shin)

	var foot := MeshInstance3D.new()
	var f_box := BoxMesh.new()
	f_box.size = Vector3(0.095, 0.05, 0.22)
	foot.mesh = f_box
	foot.material_override = bone_mat
	foot.position = Vector3(0.0, -0.39, 0.06)
	knee.add_child(foot)

	return {"hip": hip, "knee": knee}


func _step_idle_patrol(delta: float, player_climbing: bool) -> void:
	_set_hit_area_monitoring(true)
	var t := _anim_time * 0.95 + _patrol_phase
	var patrol_offset := Vector3(
		sin(t) * patrol_radius,
		0.0,
		cos(t * 0.72) * (patrol_radius * 0.45)
	)
	var desired := _home_position + patrol_offset
	desired.y = _sample_ground_y(desired.x, desired.z, _home_position.y) + 0.04

	var to_desired := desired - global_position
	var step_dist := move_speed * 0.58 * delta
	if to_desired.length() > step_dist and to_desired.length_squared() > 0.0001:
		global_position += to_desired.normalized() * step_dist
	else:
		global_position = desired

	_face_direction(to_desired)

	if not player_climbing or _cooldown_timer > 0.0:
		return

	var target := _pick_aggro_target()
	if target != null and _can_coordinator_latch(target):
		_chase_target = target
		_state = HazardState.EMERGING
		_state_timer = EMERGE_DURATION


func _on_hazard_animate(delta: float, state: int) -> void:
	if _visual_root == null:
		return

	# When latched, bring the mummy's skull & clawed hands down onto the latched body!
	var target_root_pos := Vector3.ZERO
	var target_root_pitch := 0.0
	if state == HazardState.LATCHED:
		target_root_pos = Vector3(0.0, -1.18, -0.20)
		target_root_pitch = 0.28 + sin(_anim_time * 18.0) * 0.14
	elif state == HazardState.CHASING_LUNGE:
		target_root_pos = Vector3(0.0, absf(sin(_anim_time * 11.0)) * 0.08, 0.0)
		target_root_pitch = 0.22
	elif state == HazardState.EMERGING:
		target_root_pitch = -0.15

	_visual_root.position = _visual_root.position.lerp(target_root_pos, clampf(delta * 10.0, 0.0, 1.0))
	_visual_root.rotation.x = lerpf(_visual_root.rotation.x, target_root_pitch, clampf(delta * 10.0, 0.0, 1.0))

	# Shambling / lunging stride
	var stride_freq := 13.0 if state == HazardState.CHASING_LUNGE else (16.0 if state == HazardState.LATCHED else 5.2)
	var stride_amp := 0.65 if state == HazardState.CHASING_LUNGE else (0.35 if state == HazardState.LATCHED else 0.42)
	var s := sin(_anim_time * stride_freq + _patrol_phase)

	if _hip_l != null and is_instance_valid(_hip_l):
		_hip_l.rotation.x = s * stride_amp
	if _hip_r != null and is_instance_valid(_hip_r):
		_hip_r.rotation.x = -s * stride_amp
	if _knee_l != null and is_instance_valid(_knee_l):
		_knee_l.rotation.x = maxf(0.0, -s) * stride_amp * 0.9
	if _knee_r != null and is_instance_valid(_knee_r):
		_knee_r.rotation.x = maxf(0.0, s) * stride_amp * 0.9

	# Upper body jerky hunch & twist
	if _upper_body_pivot != null and is_instance_valid(_upper_body_pivot):
		if state == HazardState.LATCHED:
			_upper_body_pivot.rotation.y = sin(_anim_time * 16.0) * 0.24
			_upper_body_pivot.rotation.z = cos(_anim_time * 13.0) * 0.16
		else:
			_upper_body_pivot.rotation.y = -s * 0.14
			_upper_body_pivot.rotation.z = sin(_anim_time * 2.6 + _patrol_phase) * 0.08

	# Gaunt reaching & clawing arms
	if _shoulder_l != null and is_instance_valid(_shoulder_l):
		if state == HazardState.LATCHED:
			_shoulder_l.rotation.x = -0.35 + sin(_anim_time * 20.0) * 0.45
			_shoulder_l.rotation.y = 0.35
		elif state == HazardState.CHASING_LUNGE:
			_shoulder_l.rotation.x = -0.25 - s * 0.45
			_shoulder_l.rotation.y = 0.12
		elif state == HazardState.EMERGING:
			_shoulder_l.rotation.x = -0.55
			_shoulder_l.rotation.y = -0.45
		else:
			_shoulder_l.rotation.x = -0.15 + s * 0.22
			_shoulder_l.rotation.y = 0.08

	if _shoulder_r != null and is_instance_valid(_shoulder_r):
		if state == HazardState.LATCHED:
			_shoulder_r.rotation.x = -0.35 + cos(_anim_time * 20.0) * 0.45
			_shoulder_r.rotation.y = -0.35
		elif state == HazardState.CHASING_LUNGE:
			_shoulder_r.rotation.x = -0.25 + s * 0.45
			_shoulder_r.rotation.y = -0.12
		elif state == HazardState.EMERGING:
			_shoulder_r.rotation.x = -0.55
			_shoulder_r.rotation.y = 0.45
		else:
			_shoulder_r.rotation.x = -0.15 - s * 0.22
			_shoulder_r.rotation.y = -0.08

	if _elbow_l != null and is_instance_valid(_elbow_l):
		_elbow_l.rotation.x = -0.35 + absf(sin(_anim_time * 8.0)) * 0.28
	if _elbow_r != null and is_instance_valid(_elbow_r):
		_elbow_r.rotation.x = -0.35 + absf(cos(_anim_time * 8.0)) * 0.28

	# Skull jaw chomping + eerie head twitch
	_jaw_phase += delta * (24.0 if state == HazardState.LATCHED else (11.0 if state == HazardState.CHASING_LUNGE else 3.2))
	var chomp := absf(sin(_jaw_phase)) * (0.52 if state == HazardState.LATCHED else (0.38 if state == HazardState.CHASING_LUNGE else 0.14))
	if _jaw_upper != null and is_instance_valid(_jaw_upper):
		_jaw_upper.position = _base_jaw_upper_pos + Vector3(0.0, 0.0, 0.04 if state == HazardState.LATCHED else 0.0)
		_jaw_upper.rotation.x = -chomp * 0.55
		_jaw_upper.rotation.y = _upper_body_pivot.rotation.y if _upper_body_pivot != null else 0.0
		_jaw_upper.rotation.z = sin(_anim_time * 7.5 + _patrol_phase) * (0.18 if state == HazardState.LATCHED else 0.09)
	if _jaw_lower != null and is_instance_valid(_jaw_lower):
		_jaw_lower.position = _base_jaw_lower_pos + Vector3(0.0, 0.0, 0.04 if state == HazardState.LATCHED else 0.0)
		_jaw_lower.rotation.x = chomp
		_jaw_lower.rotation.y = _upper_body_pivot.rotation.y if _upper_body_pivot != null else 0.0

	# Dangling tattered linen scraps swaying
	var scrap_speed := 15.0 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 4.8
	for i in range(_dangling_scraps.size()):
		var scr := _dangling_scraps[i]
		if scr != null and is_instance_valid(scr):
			scr.rotation.x = 0.12 + sin(_anim_time * scrap_speed + float(i) * 1.1) * 0.24
			scr.rotation.z = cos(_anim_time * (scrap_speed * 0.8) + float(i)) * 0.18

	# Blazing crimson eyes flare
	if _crimson_eye_mat != null:
		_crimson_eye_mat.emission_energy_multiplier = 6.0 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 3.8 + sin(_anim_time * 6.0) * 0.7


func _make_fang_mesh(radius: float, length: float, dir_y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3(0.0, dir_y * length, 0.022)
	var sides := 5
	for i in range(sides):
		var a0 := float(i) / float(sides) * TAU
		var a1 := float(i + 1) / float(sides) * TAU
		var p0 := Vector3(cos(a0) * radius, 0.0, sin(a0) * radius)
		var p1 := Vector3(cos(a1) * radius, 0.0, sin(a1) * radius)
		var v0 := p0
		var v1 := p1
		var v2 := tip
		if dir_y < 0.0:
			v0 = tip
			v1 = p0
			v2 = p1
		var n := (v1 - v0).cross(v2 - v0).normalized()
		st.set_normal(n)
		st.add_vertex(v0)
		st.add_vertex(v1)
		st.add_vertex(v2)
	return st.commit()
