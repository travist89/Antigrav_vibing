extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 5 Hazard — Pyramid Ghost
## Translucent glowing cyan/emerald spectral pharaoh-pyramid apparition with
## striped Nemes headdress, cobra uraeus, hollow glowing eyes, wispy tail,
## and spectral jaws. Swoops in figure-8 arcs and pulls backward!

var _tail_segments: Array[Node3D] = []
var _shroud_ribbons: Array[Node3D] = []
var _arm_l: Node3D = null
var _arm_r: Node3D = null
var _uraeus_node: Node3D = null
var _aura_mat: StandardMaterial3D = null
var _core_mat: StandardMaterial3D = null
var _eye_mat: StandardMaterial3D = null
var _last_patrol_vel: Vector3 = Vector3.ZERO


func _init() -> void:
	hazard_name = "Pyramid Ghost"
	tier = 5
	prefer_third_leg = true
	aggro_radius = 12.0
	move_speed = 4.8
	lunge_speed = 11.5
	bite_impulse = 23.0
	tug_force = 68.0
	latch_duration = 2.1
	bite_cooldown = 2.5
	shake_linear_threshold = 12.5
	shake_angular_threshold = 10.0
	patrol_radius = 2.8


func _ready() -> void:
	super._ready()
	_build_spectral_details()


func _build_spectral_details() -> void:
	if _visual_root == null:
		return

	_aura_mat = StandardMaterial3D.new()
	_aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_aura_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_aura_mat.albedo_color = Color(0.14, 0.94, 0.80, 0.44)
	_aura_mat.emission_enabled = true
	_aura_mat.emission = Color(0.10, 0.88, 0.74, 1.0)
	_aura_mat.emission_energy_multiplier = 1.65
	_aura_mat.rim_enabled = true
	_aura_mat.rim = 0.95
	_aura_mat.rim_tint = 0.7
	_aura_mat.roughness = 0.25

	_core_mat = StandardMaterial3D.new()
	_core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_core_mat.albedo_color = Color(0.24, 0.98, 0.86, 0.68)
	_core_mat.emission_enabled = true
	_core_mat.emission = Color(0.18, 0.95, 0.82, 1.0)
	_core_mat.emission_energy_multiplier = 2.1
	_core_mat.rim_enabled = true
	_core_mat.rim = 1.0
	_core_mat.rim_tint = 0.85
	_core_mat.roughness = 0.18

	var gold_spectral_mat := StandardMaterial3D.new()
	gold_spectral_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gold_spectral_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	gold_spectral_mat.albedo_color = Color(0.95, 0.82, 0.28, 0.76)
	gold_spectral_mat.metallic = 0.65
	gold_spectral_mat.roughness = 0.28
	gold_spectral_mat.emission_enabled = true
	gold_spectral_mat.emission = Color(0.88, 0.72, 0.20, 1.0)
	gold_spectral_mat.emission_energy_multiplier = 1.35

	var dark_void_mat := StandardMaterial3D.new()
	dark_void_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dark_void_mat.albedo_color = Color(0.02, 0.08, 0.10, 0.90)
	dark_void_mat.roughness = 0.9

	_eye_mat = StandardMaterial3D.new()
	_eye_mat.albedo_color = Color(0.75, 1.0, 0.96, 1.0)
	_eye_mat.emission_enabled = true
	_eye_mat.emission = Color(0.45, 1.0, 0.92, 1.0)
	_eye_mat.emission_energy_multiplier = 3.8

	var fang_mat := StandardMaterial3D.new()
	fang_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fang_mat.albedo_color = Color(0.78, 1.0, 0.95, 0.86)
	fang_mat.emission_enabled = true
	fang_mat.emission = Color(0.42, 0.98, 0.88, 1.0)
	fang_mat.emission_energy_multiplier = 2.4

	# Faceted Pyramid Crown sitting atop the spectral pharaoh head
	var crown_holder := _visual_root.get_node_or_null("PyramidCrown") as Node3D
	if crown_holder != null:
		var crown_mesh := MeshInstance3D.new()
		crown_mesh.name = "SpectralPyramidMesh"
		crown_mesh.mesh = _make_pyramid_mesh(0.62, 0.56)
		crown_mesh.material_override = _aura_mat
		crown_holder.add_child(crown_mesh)

		var inner_prism := MeshInstance3D.new()
		inner_prism.name = "InnerPyramidCore"
		inner_prism.mesh = _make_pyramid_mesh(0.38, 0.38)
		inner_prism.position = Vector3(0.0, 0.04, 0.0)
		inner_prism.material_override = gold_spectral_mat
		crown_holder.add_child(inner_prism)

	# Striped Spectral Nemes Headdress Wings + Rear Hood
	var nemes_holder := _visual_root.get_node_or_null("NemesHeaddress") as Node3D
	if nemes_holder != null:
		for side in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			wing.name = "NemesWing_%s" % ("L" if side < 0.0 else "R")
			wing.mesh = _make_nemes_wing_mesh(side)
			wing.material_override = _core_mat
			nemes_holder.add_child(wing)

			# Alternating gold spectral stripes along the Nemes lappet
			for s in range(4):
				var stripe := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = Vector3(0.24 - float(s) * 0.03, 0.042, 0.24 - float(s) * 0.02)
				stripe.mesh = box
				stripe.material_override = gold_spectral_mat
				stripe.position = Vector3(side * (0.34 - float(s) * 0.035), 0.14 - float(s) * 0.14, 0.06 - float(s) * 0.03)
				stripe.rotation = Vector3(0.22, side * 0.28, side * -0.25)
				nemes_holder.add_child(stripe)

	# Cobra Uraeus at forehead crest
	_uraeus_node = _visual_root.get_node_or_null("UraeusCobra") as Node3D
	if _uraeus_node != null:
		var neck := MeshInstance3D.new()
		var neck_cyl := CylinderMesh.new()
		neck_cyl.top_radius = 0.028
		neck_cyl.bottom_radius = 0.04
		neck_cyl.height = 0.18
		neck.mesh = neck_cyl
		neck.material_override = gold_spectral_mat
		neck.position = Vector3(0.0, 0.08, 0.01)
		neck.rotation.x = 0.25
		_uraeus_node.add_child(neck)

		var hood := MeshInstance3D.new()
		var hood_box := BoxMesh.new()
		hood_box.size = Vector3(0.14, 0.13, 0.045)
		hood.mesh = hood_box
		hood.material_override = gold_spectral_mat
		hood.position = Vector3(0.0, 0.17, 0.04)
		_uraeus_node.add_child(hood)

		var head := MeshInstance3D.new()
		var head_sph := SphereMesh.new()
		head_sph.radius = 0.042
		head_sph.height = 0.08
		head.mesh = head_sph
		head.material_override = gold_spectral_mat
		head.position = Vector3(0.0, 0.21, 0.085)
		head.scale = Vector3(0.9, 0.75, 1.35)
		_uraeus_node.add_child(head)

		for eside in [-1.0, 1.0]:
			var seye := MeshInstance3D.new()
			var esph := SphereMesh.new()
			esph.radius = 0.013
			esph.height = 0.026
			seye.mesh = esph
			seye.material_override = _eye_mat
			seye.position = Vector3(eside * 0.024, 0.22, 0.125)
			_uraeus_node.add_child(seye)

	# Upper Spectral Skull Face, Hollow Eye Sockets & Upper Fangs
	if _jaw_upper != null:
		var upper_mask := MeshInstance3D.new()
		var mask_box := BoxMesh.new()
		mask_box.size = Vector3(0.42, 0.28, 0.36)
		upper_mask.mesh = mask_box
		upper_mask.material_override = _core_mat
		upper_mask.position = Vector3(0.0, 0.12, 0.08)
		_jaw_upper.add_child(upper_mask)

		for side in [-1.0, 1.0]:
			var socket := MeshInstance3D.new()
			var sock_sph := SphereMesh.new()
			sock_sph.radius = 0.075
			sock_sph.height = 0.12
			socket.mesh = sock_sph
			socket.material_override = dark_void_mat
			socket.position = Vector3(side * 0.11, 0.15, 0.24)
			socket.scale = Vector3(1.15, 0.9, 0.6)
			_jaw_upper.add_child(socket)

			var eye := MeshInstance3D.new()
			var eye_sph := SphereMesh.new()
			eye_sph.radius = 0.036
			eye_sph.height = 0.06
			eye.mesh = eye_sph
			eye.material_override = _eye_mat
			eye.position = Vector3(side * 0.11, 0.15, 0.275)
			_jaw_upper.add_child(eye)

			# Outer curved spectral canine fangs
			var fang := MeshInstance3D.new()
			fang.mesh = _make_fang_mesh(0.034, 0.14, -1.0)
			fang.material_override = fang_mat
			fang.position = Vector3(side * 0.125, -0.015, 0.23)
			_jaw_upper.add_child(fang)

		# Inner spectral teeth
		for tx in [-0.065, -0.022, 0.022, 0.065]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.022, 0.085, -1.0)
			tooth.material_override = fang_mat
			tooth.position = Vector3(tx, -0.01, 0.245)
			_jaw_upper.add_child(tooth)

	# Lower Spectral Jaw & Lower Fangs
	if _jaw_lower != null:
		var lower_jaw := MeshInstance3D.new()
		var jaw_box := BoxMesh.new()
		jaw_box.size = Vector3(0.32, 0.11, 0.34)
		lower_jaw.mesh = jaw_box
		lower_jaw.material_override = _core_mat
		lower_jaw.position = Vector3(0.0, -0.04, 0.11)
		_jaw_lower.add_child(lower_jaw)

		var beard := MeshInstance3D.new()
		var beard_cyl := CylinderMesh.new()
		beard_cyl.top_radius = 0.045
		beard_cyl.bottom_radius = 0.028
		beard_cyl.height = 0.22
		beard.mesh = beard_cyl
		beard.material_override = gold_spectral_mat
		beard.position = Vector3(0.0, -0.17, 0.22)
		beard.rotation.x = 0.22
		_jaw_lower.add_child(beard)

		for side in [-1.0, 1.0]:
			var fang := MeshInstance3D.new()
			fang.mesh = _make_fang_mesh(0.030, 0.125, 1.0)
			fang.material_override = fang_mat
			fang.position = Vector3(side * 0.11, 0.02, 0.24)
			_jaw_lower.add_child(fang)

		for tx in [-0.055, 0.0, 0.055]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.020, 0.075, 1.0)
			tooth.material_override = fang_mat
			tooth.position = Vector3(tx, 0.015, 0.255)
			_jaw_lower.add_child(tooth)

	# Wispy Tapering Ghostly Tail Segments
	_tail_segments.clear()
	var tail_root := _visual_root.get_node_or_null("TailRoot") as Node3D
	if tail_root != null:
		var seg_radii := [0.28, 0.22, 0.16, 0.10, 0.045]
		var seg_len := 0.28
		var prev_parent: Node3D = tail_root
		for i in range(seg_radii.size()):
			var pivot := Node3D.new()
			pivot.name = "TailSeg_%d" % i
			pivot.position = Vector3(0.0, -0.05 if i == 0 else -0.03, -0.18 if i == 0 else -seg_len * 0.88)
			prev_parent.add_child(pivot)

			var mesh_inst := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = seg_radii[i] * 0.72
			cyl.bottom_radius = seg_radii[i]
			cyl.height = seg_len
			mesh_inst.mesh = cyl
			mesh_inst.material_override = _aura_mat
			mesh_inst.rotation.x = PI * 0.5
			mesh_inst.position = Vector3(0.0, 0.0, -seg_len * 0.45)
			pivot.add_child(mesh_inst)

			_tail_segments.append(pivot)
			prev_parent = pivot

		# Wispy side shroud ribbons trailing behind
		_shroud_ribbons.clear()
		for side in [-1.0, 1.0]:
			var ribbon_pivot := Node3D.new()
			ribbon_pivot.name = "ShroudRibbon_%s" % ("L" if side < 0.0 else "R")
			ribbon_pivot.position = Vector3(side * 0.28, -0.04, -0.08)
			tail_root.add_child(ribbon_pivot)

			var ribbon_mesh := MeshInstance3D.new()
			ribbon_mesh.mesh = _make_tapered_ribbon_mesh(0.18, 0.95)
			ribbon_mesh.material_override = _aura_mat
			ribbon_pivot.add_child(ribbon_mesh)
			_shroud_ribbons.append(ribbon_pivot)

	# Reaching Spectral Claw Arms
	_arm_l = _build_spectral_arm(-1.0)
	_arm_r = _build_spectral_arm(1.0)
	if _arm_l != null:
		_visual_root.add_child(_arm_l)
	if _arm_r != null:
		_visual_root.add_child(_arm_r)


func _build_spectral_arm(side: float) -> Node3D:
	var arm := Node3D.new()
	arm.name = "GhostArm_%s" % ("L" if side < 0.0 else "R")
	arm.position = Vector3(side * 0.34, -0.08, 0.05)

	var forearm := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.045
	cyl.bottom_radius = 0.075
	cyl.height = 0.42
	forearm.mesh = cyl
	forearm.material_override = _aura_mat
	forearm.rotation.x = PI * 0.5
	forearm.position = Vector3(0.0, 0.0, 0.22)
	arm.add_child(forearm)

	for c in range(3):
		var claw := MeshInstance3D.new()
		claw.mesh = _make_fang_mesh(0.018, 0.14, 1.0)
		claw.material_override = _core_mat
		claw.rotation.x = PI * 0.55
		claw.position = Vector3((float(c) - 1.0) * 0.04, -0.01, 0.44)
		arm.add_child(claw)

	return arm


func _step_idle_patrol(delta: float, player_climbing: bool) -> void:
	_set_hit_area_monitoring(true)

	# Figure-8 Lissajous swooping arcs hovering above the slope
	var t := _anim_time * 1.45 + _patrol_phase
	var fig8_x := sin(t) * patrol_radius
	var fig8_z := sin(t * 2.0) * (patrol_radius * 0.55)
	var swoop_y := 0.78 + sin(t * 2.0 + 0.5) * 0.28

	var desired := Vector3(_home_position.x + fig8_x, _home_position.y, _home_position.z + fig8_z)
	desired.y = _sample_ground_y(desired.x, desired.z, _home_position.y) + swoop_y

	var to_desired := desired - global_position
	var step_dist := move_speed * 0.85 * delta
	var prev_pos := global_position
	if to_desired.length() > step_dist and to_desired.length_squared() > 0.0001:
		global_position += to_desired.normalized() * step_dist
	else:
		global_position = desired

	_last_patrol_vel = (global_position - prev_pos) / maxf(0.001, delta)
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

	# Spectral bob & figure-8 banking roll
	var bank_target := 0.0
	var pitch_target := 0.0
	if state == HazardState.IDLE_PATROL:
		bank_target = clampf(-_last_patrol_vel.x * 0.08, -0.45, 0.45)
		pitch_target = 0.08 + sin(_anim_time * 3.1 + _patrol_phase) * 0.08
	elif state == HazardState.EMERGING:
		pitch_target = -0.22
		bank_target = sin(_anim_time * 18.0) * 0.12
	elif state == HazardState.CHASING_LUNGE:
		pitch_target = 0.32
		bank_target = sin(_anim_time * 9.0) * 0.25
	elif state == HazardState.LATCHED:
		# Backward straining pull posture while yanking the leg downhill
		pitch_target = -0.35 + sin(_anim_time * 16.0) * 0.12
		bank_target = sin(_anim_time * 14.0) * 0.32

	_visual_root.rotation.z = lerpf(_visual_root.rotation.z, bank_target, clampf(delta * 8.0, 0.0, 1.0))
	_visual_root.rotation.x = lerpf(_visual_root.rotation.x, pitch_target, clampf(delta * 8.0, 0.0, 1.0))
	_visual_root.position.y = sin(_anim_time * 3.8 + _patrol_phase) * 0.07

	# Traveling wave down the wispy spectral tail
	var wave_speed := 13.0 if (state == HazardState.LATCHED or state == HazardState.CHASING_LUNGE) else 6.2
	var wave_amp := 0.28 if state == HazardState.LATCHED else 0.17
	for i in range(_tail_segments.size()):
		var seg := _tail_segments[i]
		if seg != null and is_instance_valid(seg):
			var phase := _anim_time * wave_speed - float(i) * 0.78 + _patrol_phase
			seg.rotation.y = sin(phase) * wave_amp
			seg.rotation.x = cos(phase * 0.85) * (wave_amp * 0.65)

	for i in range(_shroud_ribbons.size()):
		var rib := _shroud_ribbons[i]
		if rib != null and is_instance_valid(rib):
			var side := -1.0 if i == 0 else 1.0
			rib.rotation.y = side * (0.24 + sin(_anim_time * wave_speed + float(i) * 1.4) * 0.26)
			rib.rotation.x = sin(_anim_time * (wave_speed * 0.8) + float(i)) * 0.20

	# Reaching / clutching spectral claws
	var reach_z := 0.15 if state == HazardState.CHASING_LUNGE else (0.05 if state == HazardState.LATCHED else 0.0)
	if _arm_l != null and is_instance_valid(_arm_l):
		_arm_l.rotation.x = sin(_anim_time * 10.0) * (0.28 if state == HazardState.LATCHED else 0.12)
		_arm_l.rotation.y = 0.22 - reach_z
	if _arm_r != null and is_instance_valid(_arm_r):
		_arm_r.rotation.x = cos(_anim_time * 10.0) * (0.28 if state == HazardState.LATCHED else 0.12)
		_arm_r.rotation.y = -0.22 + reach_z

	if _uraeus_node != null and is_instance_valid(_uraeus_node):
		_uraeus_node.rotation.z = sin(_anim_time * 5.0 + _patrol_phase) * 0.09

	# Spectral eye & aura glow pulse
	if _eye_mat != null:
		var target_energy := 5.2 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 3.4 + sin(_anim_time * 4.5) * 0.6
		_eye_mat.emission_energy_multiplier = target_energy
	if _aura_mat != null:
		_aura_mat.emission_energy_multiplier = 2.2 if state == HazardState.LATCHED else 1.55 + sin(_anim_time * 3.2) * 0.25


func _make_pyramid_mesh(base_width: float, height: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := base_width * 0.5
	var apex := Vector3(0.0, height, 0.0)
	var fl := Vector3(-hw, 0.0, hw)
	var fr := Vector3(hw, 0.0, hw)
	var br := Vector3(hw, 0.0, -hw)
	var bl := Vector3(-hw, 0.0, -hw)

	var faces := [
		[fl, fr, apex],
		[fr, br, apex],
		[br, bl, apex],
		[bl, fl, apex],
		[bl, br, fr],
		[bl, fr, fl],
	]
	for tri in faces:
		var n := ((tri[1] as Vector3) - (tri[0] as Vector3)).cross((tri[2] as Vector3) - (tri[0] as Vector3)).normalized()
		st.set_normal(n)
		st.add_vertex(tri[0])
		st.add_vertex(tri[1])
		st.add_vertex(tri[2])
	return st.commit()


func _make_nemes_wing_mesh(side: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top_in := Vector3(side * 0.20, 0.34, 0.08)
	var top_out := Vector3(side * 0.48, 0.24, -0.02)
	var mid_out := Vector3(side * 0.54, -0.02, -0.06)
	var bot_tip := Vector3(side * 0.30, -0.44, 0.14)
	var bot_in := Vector3(side * 0.16, -0.34, 0.12)

	var tris := [
		[top_in, top_out, mid_out],
		[top_in, mid_out, bot_tip],
		[top_in, bot_tip, bot_in],
	]
	for tri in tris:
		var a: Vector3 = tri[0]
		var b: Vector3 = tri[1]
		var c: Vector3 = tri[2]
		if side < 0.0:
			var tmp := b
			b = c
			c = tmp
		var n := (b - a).cross(c - a).normalized()
		st.set_normal(n)
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)
	return st.commit()


func _make_fang_mesh(radius: float, length: float, dir_y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3(0.0, dir_y * length, 0.025)
	var sides := 5
	for i in range(sides):
		var a0 := float(i) / float(sides) * TAU
		var a1 := float(i + 1) / float(sides) * TAU
		var p0 := Vector3(cos(a0) * radius, 0.0, sin(a0) * radius)
		var p1 := Vector3(cos(a1) * radius, 0.0, sin(a1) * radius)
		var v0 := p0
		var v1 := p1 if dir_y > 0.0 else p0
		var v2 := tip if dir_y > 0.0 else p1
		if dir_y < 0.0:
			v1 = p0
			v2 = p1
			v0 = tip
		var n := (v1 - v0).cross(v2 - v0).normalized()
		st.set_normal(n)
		st.add_vertex(v0)
		st.add_vertex(v1)
		st.add_vertex(v2)
	return st.commit()


func _make_tapered_ribbon_mesh(width: float, length: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 6
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var w0 := width * (1.0 - t0 * 0.85) * 0.5
		var w1 := width * (1.0 - t1 * 0.85) * 0.5
		var z0 := -t0 * length
		var z1 := -t1 * length
		var y0 := sin(t0 * PI) * 0.06
		var y1 := sin(t1 * PI) * 0.06
		var p00 := Vector3(-w0, y0, z0)
		var p01 := Vector3(w0, y0, z0)
		var p10 := Vector3(-w1, y1, z1)
		var p11 := Vector3(w1, y1, z1)
		st.set_normal(Vector3(0.0, 1.0, 0.0))
		st.add_vertex(p00)
		st.add_vertex(p01)
		st.add_vertex(p11)
		st.add_vertex(p00)
		st.add_vertex(p11)
		st.add_vertex(p10)
	return st.commit()
