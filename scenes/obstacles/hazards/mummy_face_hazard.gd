extends "res://scenes/obstacles/hazards/biting_hazard_base.gd"

## Tier 6 Hazard — Mummy Face
## Disembodied cursed mummy head wrapped in criss-crossing aged-linen bandages,
## trailing tattered fluttering strips, glowing green/amber eye slits, and
## wide-hinged jaws bristling with yellowed fangs snapping violently!

var _trailing_strips: Array[Array] = [] # Array of Array[Node3D] segment chains
var _eye_glow_mat: StandardMaterial3D = null
var _jaw_snap_phase: float = 0.0


func _init() -> void:
	hazard_name = "Mummy Face"
	tier = 6
	prefer_third_leg = true
	aggro_radius = 11.5
	move_speed = 4.5
	lunge_speed = 12.0
	bite_impulse = 28.0
	tug_force = 80.0
	latch_duration = 2.2
	bite_cooldown = 2.5
	shake_linear_threshold = 13.0
	shake_angular_threshold = 10.5
	patrol_radius = 2.4


func _ready() -> void:
	super._ready()
	_build_mummy_face_details()


func _build_mummy_face_details() -> void:
	if _visual_root == null:
		return

	var linen_light := StandardMaterial3D.new()
	linen_light.albedo_color = Color(0.84, 0.77, 0.59, 1.0)
	linen_light.roughness = 0.94

	var linen_mid := StandardMaterial3D.new()
	linen_mid.albedo_color = Color(0.69, 0.60, 0.43, 1.0)
	linen_mid.roughness = 0.96

	var linen_stained := StandardMaterial3D.new()
	linen_stained.albedo_color = Color(0.50, 0.42, 0.30, 1.0)
	linen_stained.roughness = 0.97

	var desiccated_flesh := StandardMaterial3D.new()
	desiccated_flesh.albedo_color = Color(0.24, 0.18, 0.13, 1.0)
	desiccated_flesh.roughness = 0.92

	var dark_void := StandardMaterial3D.new()
	dark_void.albedo_color = Color(0.05, 0.03, 0.03, 1.0)
	dark_void.roughness = 0.98

	var fang_yellow := StandardMaterial3D.new()
	fang_yellow.albedo_color = Color(0.88, 0.80, 0.48, 1.0)
	fang_yellow.roughness = 0.45

	_eye_glow_mat = StandardMaterial3D.new()
	_eye_glow_mat.albedo_color = Color(0.65, 1.0, 0.25, 1.0)
	_eye_glow_mat.emission_enabled = true
	_eye_glow_mat.emission = Color(0.58, 0.95, 0.16, 1.0)
	_eye_glow_mat.emission_energy_multiplier = 3.2

	var linen_mats := [linen_light, linen_mid, linen_stained]

	# Layered criss-crossing bandage wraps over the cranium & temples
	var wrap_holder := _visual_root.get_node_or_null("BandageWraps") as Node3D
	if wrap_holder != null:
		var wrap_specs := [
			{"pos": Vector3(0.0, 0.25, 0.02), "rot": Vector3(0.18, 0.15, 0.22), "r_in": 0.28, "r_out": 0.37, "scale": Vector3(1.04, 0.42, 1.10), "mat": 0},
			{"pos": Vector3(0.0, 0.29, -0.02), "rot": Vector3(-0.24, -0.20, -0.28), "r_in": 0.27, "r_out": 0.36, "scale": Vector3(1.06, 0.40, 1.08), "mat": 1},
			{"pos": Vector3(0.0, 0.35, 0.0), "rot": Vector3(0.45, 0.32, 0.12), "r_in": 0.23, "r_out": 0.32, "scale": Vector3(1.02, 0.44, 1.05), "mat": 2},
			{"pos": Vector3(0.0, 0.36, 0.01), "rot": Vector3(-0.42, -0.28, 0.42), "r_in": 0.22, "r_out": 0.31, "scale": Vector3(1.0, 0.42, 1.02), "mat": 0},
			{"pos": Vector3(0.0, 0.14, -0.04), "rot": Vector3(0.08, 0.05, -0.14), "r_in": 0.28, "r_out": 0.38, "scale": Vector3(1.05, 0.36, 1.08), "mat": 1},
			{"pos": Vector3(0.0, 0.21, 0.0), "rot": Vector3(0.0, 0.0, 1.25), "r_in": 0.25, "r_out": 0.34, "scale": Vector3(1.02, 0.34, 1.04), "mat": 2},
			{"pos": Vector3(0.0, 0.21, 0.0), "rot": Vector3(0.0, 0.0, -1.25), "r_in": 0.25, "r_out": 0.34, "scale": Vector3(1.02, 0.34, 1.04), "mat": 0},
		]
		for spec in wrap_specs:
			var band := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = float(spec["r_in"])
			torus.outer_radius = float(spec["r_out"])
			torus.rings = 18
			torus.ring_segments = 8
			band.mesh = torus
			band.material_override = linen_mats[int(spec["mat"])]
			band.position = spec["pos"]
			band.rotation = spec["rot"]
			band.scale = spec["scale"]
			wrap_holder.add_child(band)

		# Crown cross-wrap cap
		var cap := MeshInstance3D.new()
		var cap_sph := SphereMesh.new()
		cap_sph.radius = 0.29
		cap_sph.height = 0.24
		cap.mesh = cap_sph
		cap.material_override = linen_mid
		cap.position = Vector3(0.0, 0.34, -0.02)
		wrap_holder.add_child(cap)

	# Upper Jaw: sunken face, diagonal eye-slit bandages, glowing eye slits, upper fangs
	if _jaw_upper != null:
		var upper_skull := MeshInstance3D.new()
		var u_box := BoxMesh.new()
		u_box.size = Vector3(0.46, 0.24, 0.42)
		upper_skull.mesh = u_box
		upper_skull.material_override = desiccated_flesh
		upper_skull.position = Vector3(0.0, 0.12, 0.06)
		_jaw_upper.add_child(upper_skull)

		# Diagonal snout/cheek bandages framing narrow eye slits
		for side in [-1.0, 1.0]:
			var cheek_wrap := MeshInstance3D.new()
			var cb := BoxMesh.new()
			cb.size = Vector3(0.24, 0.085, 0.34)
			cheek_wrap.mesh = cb
			cheek_wrap.material_override = linen_light if side < 0.0 else linen_mid
			cheek_wrap.position = Vector3(side * 0.14, 0.08, 0.13)
			cheek_wrap.rotation = Vector3(0.08, side * 0.22, side * 0.18)
			_jaw_upper.add_child(cheek_wrap)

			var brow_wrap := MeshInstance3D.new()
			var bb := BoxMesh.new()
			bb.size = Vector3(0.25, 0.08, 0.32)
			brow_wrap.mesh = bb
			brow_wrap.material_override = linen_stained if side < 0.0 else linen_light
			brow_wrap.position = Vector3(side * 0.13, 0.23, 0.15)
			brow_wrap.rotation = Vector3(-0.12, side * 0.18, side * -0.22)
			_jaw_upper.add_child(brow_wrap)

			# Dark eye slit recess
			var slit := MeshInstance3D.new()
			var sb := BoxMesh.new()
			sb.size = Vector3(0.14, 0.065, 0.08)
			slit.mesh = sb
			slit.material_override = dark_void
			slit.position = Vector3(side * 0.13, 0.16, 0.25)
			slit.rotation.z = side * -0.18
			_jaw_upper.add_child(slit)

			# Glowing green/amber eye slit core
			var eye := MeshInstance3D.new()
			var eb := SphereMesh.new()
			eb.radius = 0.045
			eb.height = 0.045
			eye.mesh = eb
			eye.material_override = _eye_glow_mat
			eye.position = Vector3(side * 0.13, 0.16, 0.285)
			eye.scale = Vector3(1.45, 0.52, 0.6)
			eye.rotation.z = side * -0.18
			_jaw_upper.add_child(eye)

			# Large curved yellowed upper canines
			var canine := MeshInstance3D.new()
			canine.mesh = _make_fang_mesh(0.036, 0.15, -1.0)
			canine.material_override = fang_yellow
			canine.position = Vector3(side * 0.145, -0.01, 0.26)
			_jaw_upper.add_child(canine)

		# Upper incisors & side teeth
		for tx in [-0.095, -0.048, 0.0, 0.048, 0.095]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.023, 0.095, -1.0)
			tooth.material_override = fang_yellow
			tooth.position = Vector3(tx, -0.005, 0.275)
			_jaw_upper.add_child(tooth)

		# Side gum teeth
		for side in [-1.0, 1.0]:
			for tz in [0.18, 0.11]:
				var stooth := MeshInstance3D.new()
				stooth.mesh = _make_fang_mesh(0.022, 0.085, -1.0)
				stooth.material_override = fang_yellow
				stooth.position = Vector3(side * 0.17, -0.005, tz)
				_jaw_upper.add_child(stooth)

		# Upper lip bandage rim
		var upper_lip := MeshInstance3D.new()
		var ul_box := BoxMesh.new()
		ul_box.size = Vector3(0.42, 0.06, 0.10)
		upper_lip.mesh = ul_box
		upper_lip.material_override = linen_stained
		upper_lip.position = Vector3(0.0, 0.025, 0.25)
		_jaw_upper.add_child(upper_lip)

	# Lower Jaw: wide-hinged mandible + dark throat + yellowed lower fangs
	if _jaw_lower != null:
		var lower_flesh := MeshInstance3D.new()
		var lf_box := BoxMesh.new()
		lf_box.size = Vector3(0.40, 0.13, 0.40)
		lower_flesh.mesh = lf_box
		lower_flesh.material_override = desiccated_flesh
		lower_flesh.position = Vector3(0.0, -0.06, 0.11)
		_jaw_lower.add_child(lower_flesh)

		var throat := MeshInstance3D.new()
		var th_box := BoxMesh.new()
		th_box.size = Vector3(0.30, 0.06, 0.28)
		throat.mesh = th_box
		throat.material_override = dark_void
		throat.position = Vector3(0.0, -0.01, 0.12)
		_jaw_lower.add_child(throat)

		var chin_wrap := MeshInstance3D.new()
		var cw_box := BoxMesh.new()
		cw_box.size = Vector3(0.43, 0.085, 0.36)
		chin_wrap.mesh = cw_box
		chin_wrap.material_override = linen_mid
		chin_wrap.position = Vector3(0.0, -0.10, 0.13)
		chin_wrap.rotation.z = 0.08
		_jaw_lower.add_child(chin_wrap)

		for side in [-1.0, 1.0]:
			var canine := MeshInstance3D.new()
			canine.mesh = _make_fang_mesh(0.033, 0.14, 1.0)
			canine.material_override = fang_yellow
			canine.position = Vector3(side * 0.135, 0.01, 0.26)
			_jaw_lower.add_child(canine)

			for tz in [0.18, 0.11]:
				var stooth := MeshInstance3D.new()
				stooth.mesh = _make_fang_mesh(0.021, 0.08, 1.0)
				stooth.material_override = fang_yellow
				stooth.position = Vector3(side * 0.16, 0.005, tz)
				_jaw_lower.add_child(stooth)

		for tx in [-0.085, -0.03, 0.03, 0.085]:
			var tooth := MeshInstance3D.new()
			tooth.mesh = _make_fang_mesh(0.021, 0.09, 1.0)
			tooth.material_override = fang_yellow
			tooth.position = Vector3(tx, 0.01, 0.275)
			_jaw_lower.add_child(tooth)

	# Trailing Loose Tattered Bandage Strips Fluttering Behind
	_trailing_strips.clear()
	var strip_holder := _visual_root.get_node_or_null("TrailingStrips") as Node3D
	if strip_holder != null:
		var anchors := [
			Vector3(-0.26, 0.24, -0.22),
			Vector3(0.25, 0.28, -0.20),
			Vector3(-0.18, 0.02, -0.24),
			Vector3(0.20, 0.05, -0.24),
			Vector3(0.0, 0.36, -0.22),
			Vector3(0.02, -0.14, -0.18),
		]
		for s_idx in range(anchors.size()):
			var chain: Array[Node3D] = []
			var parent_node: Node3D = strip_holder
			var mat: StandardMaterial3D = linen_mats[s_idx % linen_mats.size()]
			for seg in range(4):
				var pivot := Node3D.new()
				pivot.name = "BandageStrip_%d_%d" % [s_idx, seg]
				pivot.position = anchors[s_idx] if seg == 0 else Vector3(0.0, 0.0, -0.24)
				parent_node.add_child(pivot)

				var strip := MeshInstance3D.new()
				var s_box := BoxMesh.new()
				var w := 0.11 - float(seg) * 0.018
				s_box.size = Vector3(w, 0.016, 0.26)
				strip.mesh = s_box
				strip.material_override = mat
				strip.position = Vector3(0.0, 0.0, -0.12)
				pivot.add_child(strip)

				chain.append(pivot)
				parent_node = pivot
			_trailing_strips.append(chain)


func _step_idle_patrol(delta: float, player_climbing: bool) -> void:
	_set_hit_area_monitoring(true)
	var t := _anim_time * 1.25 + _patrol_phase
	var patrol_offset := Vector3(
		sin(t) * patrol_radius,
		0.30 + sin(t * 2.3) * 0.12,
		cos(t * 0.85) * (patrol_radius * 0.45)
	)
	var desired := Vector3(_home_position.x + patrol_offset.x, _home_position.y, _home_position.z + patrol_offset.z)
	desired.y = _sample_ground_y(desired.x, desired.z, _home_position.y) + patrol_offset.y

	var to_desired := desired - global_position
	var step_dist := move_speed * 0.72 * delta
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

	# Violent wide-hinged jaw snapping overriding default subtle chomp
	var upper_ang := -0.12
	var lower_ang := 0.15
	if state == HazardState.LATCHED:
		_jaw_snap_phase += delta * 26.0
		var snap := pow(absf(sin(_jaw_snap_phase)), 0.55)
		upper_ang = -0.14 - snap * 0.48
		lower_ang = 0.18 + snap * 0.72
	elif state == HazardState.CHASING_LUNGE or state == HazardState.EMERGING:
		_jaw_snap_phase += delta * 13.0
		var snap := 0.55 + absf(sin(_jaw_snap_phase)) * 0.45
		upper_ang = -0.25 - snap * 0.34
		lower_ang = 0.35 + snap * 0.55
	else:
		_jaw_snap_phase += delta * 3.8
		var snap := absf(sin(_jaw_snap_phase))
		upper_ang = -0.06 - snap * 0.16
		lower_ang = 0.10 + snap * 0.24

	if _jaw_upper != null and is_instance_valid(_jaw_upper):
		_jaw_upper.rotation.x = upper_ang
	if _jaw_lower != null and is_instance_valid(_jaw_lower):
		_jaw_lower.rotation.x = lower_ang

	# Head bob, tilt, and latched gnashing thrash
	if state == HazardState.LATCHED:
		_visual_root.rotation.z = sin(_anim_time * 18.0) * 0.34
		_visual_root.rotation.y = cos(_anim_time * 14.5) * 0.22
		_visual_root.position.y = sin(_anim_time * 22.0) * 0.05
	elif state == HazardState.CHASING_LUNGE:
		_visual_root.rotation.z = sin(_anim_time * 9.0) * 0.18
		_visual_root.rotation.y = 0.0
		_visual_root.position.y = sin(_anim_time * 11.0) * 0.06
	else:
		_visual_root.rotation.z = sin(_anim_time * 2.4 + _patrol_phase) * 0.14
		_visual_root.rotation.y = lerpf(_visual_root.rotation.y, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		_visual_root.position.y = sin(_anim_time * 3.6 + _patrol_phase) * 0.05

	# Fluttering trailing tattered bandage strips
	var flutter_speed := 17.0 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 7.8
	var flutter_amp := 0.34 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 0.18
	for s_idx in range(_trailing_strips.size()):
		var chain: Array = _trailing_strips[s_idx]
		for seg_idx in range(chain.size()):
			var seg_node := chain[seg_idx] as Node3D
			if seg_node != null and is_instance_valid(seg_node):
				var ph := _anim_time * flutter_speed - float(seg_idx) * 0.72 + float(s_idx) * 1.15
				seg_node.rotation.x = sin(ph) * flutter_amp
				seg_node.rotation.y = cos(ph * 0.85) * (flutter_amp * 0.7)

	# Glowing green/amber eye slit flare
	if _eye_glow_mat != null:
		var energy := 4.8 if (state == HazardState.CHASING_LUNGE or state == HazardState.LATCHED) else 2.8 + sin(_anim_time * 5.0) * 0.5
		_eye_glow_mat.emission_energy_multiplier = energy


func _make_fang_mesh(radius: float, length: float, dir_y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3(0.0, dir_y * length, 0.028)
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
