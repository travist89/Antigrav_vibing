extends Node3D

## Osiris, God of Death & Ferryman of the Duat.
## Purely visual procedural 3D character (ZERO Layer-1 physics colliders so
## CameraRig/SpringArm3D never clips). Stands at local (0, 0.95, -4.4) on
## AfterlifeBoat facing +Z toward the player, steering a long gilded oar
## dipping into the Duat river while tracking the player and delivering dialogue.

signal dialogue_line_changed(line: String)

@export var dialogue_interval: float = 3.0
@export var dialogue_lines: Array[String] = [
	"YOU HAVE FALLEN FROM THE MOUNTAIN, MORTAL.",
	"I AM OSIRIS, LORD OF THE DUAT. MIND THE EDGES OF MY BARK.",
	"BELOW SWIM THE HUNGRY MUMMY MOUTHS OF THE NILE OF SHADOW.",
	"THE GATES OF REBIRTH AWAIT... UNLESS YOU SLIP.",
]

@export_group("Animation Tuning")
@export var float_amplitude: float = 0.045
@export var float_speed: float = 1.6
@export var row_speed: float = 1.55
@export var head_track_speed: float = 4.5
@export var max_head_yaw_deg: float = 72.0
@export var max_head_pitch_deg: float = 24.0

@onready var visual_root: Node3D = $VisualRoot

var _target_player: Node3D = null
var _target_body: Node3D = null
var _time: float = 0.0
var _last_dialogue_index: int = -1
var _current_line: String = ""
var _built: bool = false

var _body_pivot: Node3D
var _head_pivot: Node3D
var _left_arm_pivot: Node3D
var _right_arm_pivot: Node3D
var _oar_pivot: Node3D
var _aura_light: OmniLight3D


func _ready() -> void:
	_build_osiris_model()


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta

	# 1. Subtle divine floating / breathing motion.
	if is_instance_valid(_body_pivot):
		var breath_y := sin(_time * float_speed) * float_amplitude
		var sway_z := sin(_time * (row_speed * 0.5)) * 0.035
		_body_pivot.position = Vector3(0.0, breath_y, 0.0)
		_body_pivot.rotation = Vector3(sin(_time * row_speed) * 0.04, 0.0, sway_z)

	# 2. Smooth rowing / punting animation with the long gilded steering oar.
	if is_instance_valid(_right_arm_pivot) and is_instance_valid(_oar_pivot):
		var phase := _time * row_speed
		var sweep := sin(phase)
		var dip := cos(phase)
		_right_arm_pivot.rotation = Vector3(
			deg_to_rad(-18.0 + sweep * 14.0),
			deg_to_rad(-12.0 + sweep * 10.0),
			deg_to_rad(-28.0 + dip * 8.0)
		)
		_oar_pivot.rotation = Vector3(
			deg_to_rad(14.0 + sweep * 16.0),
			deg_to_rad(sweep * 10.0),
			deg_to_rad(-34.0 + dip * 10.0)
		)

	# 3. Gentle regal breathing on the Crook & Flail arm.
	if is_instance_valid(_left_arm_pivot):
		_left_arm_pivot.rotation = Vector3(
			deg_to_rad(-8.0 + sin(_time * float_speed + 0.5) * 3.0),
			deg_to_rad(6.0),
			deg_to_rad(12.0)
		)

	# 4. Head tracking toward the player's Torso (local +Z faces the player).
	_update_head_tracking(delta)

	# 5. Subtle emerald-gold divine aura pulse.
	if is_instance_valid(_aura_light):
		_aura_light.light_energy = 1.15 + 0.25 * sin(_time * 2.2)


func set_target_player(player: Node3D) -> void:
	_target_player = player
	_target_body = null
	if is_instance_valid(player):
		var torso_prop: Variant = player.get("torso")
		if torso_prop is Node3D and is_instance_valid(torso_prop):
			_target_body = torso_prop as Node3D
		else:
			var found := player.find_child("Torso", true, false) as Node3D
			_target_body = found if is_instance_valid(found) else player


func step_dialogue(elapsed: float) -> void:
	if dialogue_lines.is_empty():
		return
	var safe_elapsed := maxf(0.0, elapsed) if is_finite(elapsed) else 0.0
	var step := maxf(0.5, dialogue_interval)
	var idx := clampi(int(floorf(safe_elapsed / step)), 0, dialogue_lines.size() - 1)
	if idx != _last_dialogue_index:
		_last_dialogue_index = idx
		_current_line = dialogue_lines[idx]
		dialogue_line_changed.emit(_current_line)


func reset_dialogue() -> void:
	_last_dialogue_index = -1
	_current_line = ""


func get_current_dialogue() -> String:
	return _current_line


func _update_head_tracking(delta: float) -> void:
	if not is_instance_valid(_head_pivot):
		return
	var desired_yaw := 0.0
	var desired_pitch := 0.0

	var target_node := _target_body if is_instance_valid(_target_body) else _target_player
	if is_instance_valid(target_node) and is_instance_valid(_body_pivot):
		var target_world := target_node.global_position + Vector3(0.0, 0.25, 0.0)
		if target_world.is_finite():
			var head_origin_world := _body_pivot.to_global(_head_pivot.position)
			var world_dir := target_world - head_origin_world
			var local_dir := _body_pivot.global_transform.basis.inverse() * world_dir
			if local_dir.is_finite() and local_dir.length_squared() > 0.01:
				var raw_yaw := atan2(local_dir.x, local_dir.z)
				var horiz := Vector2(local_dir.x, local_dir.z).length()
				var raw_pitch := -atan2(local_dir.y, maxf(0.2, horiz))
				var max_y := deg_to_rad(max_head_yaw_deg)
				var max_p := deg_to_rad(max_head_pitch_deg)
				desired_yaw = clampf(raw_yaw, -max_y, max_y)
				desired_pitch = clampf(raw_pitch, -max_p, max_p)

	var t := clampf(head_track_speed * delta, 0.0, 1.0)
	_head_pivot.rotation.y = lerp_angle(_head_pivot.rotation.y, desired_yaw, t)
	_head_pivot.rotation.x = lerp_angle(_head_pivot.rotation.x, desired_pitch, t)


func _build_osiris_model() -> void:
	if _built or not is_instance_valid(visual_root):
		return
	_built = true

	var mats := _create_materials()

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	visual_root.add_child(_body_pivot)

	# Divine emerald-gold glow illuminating Osiris.
	_aura_light = OmniLight3D.new()
	_aura_light.name = "DivineAuraLight"
	_aura_light.position = Vector3(0.0, 2.2, 0.7)
	_aura_light.light_color = Color(0.38, 0.96, 0.68, 1.0)
	_aura_light.light_energy = 1.15
	_aura_light.omni_range = 6.5
	_aura_light.shadow_enabled = false
	_body_pivot.add_child(_aura_light)

	_build_mummiform_body(mats)
	_build_usekh_collar(mats)
	_build_head_and_atef_crown(mats)
	_build_crook_and_flail_arm(mats)
	_build_steering_oar_arm(mats)


func _create_materials() -> Dictionary:
	var green_skin := StandardMaterial3D.new()
	green_skin.albedo_color = Color(0.14, 0.56, 0.30, 1.0)
	green_skin.roughness = 0.46
	green_skin.metallic = 0.08
	green_skin.emission_enabled = true
	green_skin.emission = Color(0.04, 0.18, 0.08, 1.0)
	green_skin.emission_energy_multiplier = 0.35

	var linen := StandardMaterial3D.new()
	linen.albedo_color = Color(0.94, 0.91, 0.82, 1.0)
	linen.roughness = 0.84

	var linen_band := StandardMaterial3D.new()
	linen_band.albedo_color = Color(0.84, 0.79, 0.68, 1.0)
	linen_band.roughness = 0.88

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.96, 0.78, 0.24, 1.0)
	gold.metallic = 0.9
	gold.roughness = 0.24

	var lapis := StandardMaterial3D.new()
	lapis.albedo_color = Color(0.07, 0.17, 0.50, 1.0)
	lapis.metallic = 0.25
	lapis.roughness = 0.34

	var turquoise := StandardMaterial3D.new()
	turquoise.albedo_color = Color(0.14, 0.82, 0.76, 1.0)
	turquoise.roughness = 0.3
	turquoise.emission_enabled = true
	turquoise.emission = Color(0.08, 0.48, 0.46, 1.0)
	turquoise.emission_energy_multiplier = 0.55

	var carnelian := StandardMaterial3D.new()
	carnelian.albedo_color = Color(0.80, 0.18, 0.10, 1.0)
	carnelian.roughness = 0.4

	var kohl := StandardMaterial3D.new()
	kohl.albedo_color = Color(0.03, 0.03, 0.05, 1.0)
	kohl.roughness = 0.25

	var glowing_gold := StandardMaterial3D.new()
	glowing_gold.albedo_color = Color(1.0, 0.9, 0.35, 1.0)
	glowing_gold.emission_enabled = true
	glowing_gold.emission = Color(1.0, 0.82, 0.18, 1.0)
	glowing_gold.emission_energy_multiplier = 4.2
	glowing_gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var plume_white := StandardMaterial3D.new()
	plume_white.albedo_color = Color(0.97, 0.96, 0.92, 1.0)
	plume_white.roughness = 0.68

	return {
		"skin": green_skin,
		"linen": linen,
		"linen_band": linen_band,
		"gold": gold,
		"lapis": lapis,
		"turquoise": turquoise,
		"carnelian": carnelian,
		"kohl": kohl,
		"glow_gold": glowing_gold,
		"plume": plume_white,
	}


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, mesh_name: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if not mesh_name.is_empty():
		mi.name = mesh_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _build_mummiform_body(mats: Dictionary) -> void:
	# Gold & lapis royal foot pedestal resting at y = 0.0.
	var plinth := BoxMesh.new()
	plinth.size = Vector3(0.76, 0.1, 0.56)
	_add_mesh(_body_pivot, plinth, mats["gold"], Vector3(0.0, 0.05, 0.0), Vector3.ZERO, "FeetPlinth")

	# Lower wrapped mummiform legs.
	var legs := CylinderMesh.new()
	legs.top_radius = 0.28
	legs.bottom_radius = 0.21
	legs.height = 1.08
	legs.radial_segments = 14
	_add_mesh(_body_pivot, legs, mats["linen"], Vector3(0.0, 0.64, 0.0), Vector3.ZERO, "LowerShroud")

	# Upper mummiform torso shroud.
	var torso_mesh := CylinderMesh.new()
	torso_mesh.top_radius = 0.38
	torso_mesh.bottom_radius = 0.28
	torso_mesh.height = 0.88
	torso_mesh.radial_segments = 14
	var torso_inst := _add_mesh(_body_pivot, torso_mesh, mats["linen"], Vector3(0.0, 1.56, 0.0), Vector3.ZERO, "TorsoShroud")
	torso_inst.scale = Vector3(1.15, 1.0, 0.82)

	# Horizontal linen bandage wrapping rings.
	var wrap_ring := CylinderMesh.new()
	wrap_ring.top_radius = 0.31
	wrap_ring.bottom_radius = 0.31
	wrap_ring.height = 0.05
	wrap_ring.radial_segments = 14
	for y_wrap in [0.28, 0.52, 0.78, 1.04, 1.32]:
		var sc := lerpf(0.74, 1.02, y_wrap / 1.4)
		var ring_inst := _add_mesh(_body_pivot, wrap_ring, mats["linen_band"], Vector3(0.0, y_wrap, 0.0), Vector3.ZERO, "BandageRing")
		ring_inst.scale = Vector3(sc * 1.1, 1.0, sc * 0.85)

	# Golden royal front sash & belt with lapis/turquoise cartouche inlays.
	var belt := CylinderMesh.new()
	belt.top_radius = 0.33
	belt.bottom_radius = 0.32
	belt.height = 0.14
	belt.radial_segments = 14
	var belt_inst := _add_mesh(_body_pivot, belt, mats["gold"], Vector3(0.0, 1.24, 0.0), Vector3.ZERO, "RoyalBelt")
	belt_inst.scale = Vector3(1.12, 1.0, 0.86)

	var sash := BoxMesh.new()
	sash.size = Vector3(0.22, 1.16, 0.06)
	_add_mesh(_body_pivot, sash, mats["gold"], Vector3(0.0, 0.72, 0.27), Vector3(-4.0, 0.0, 0.0), "GoldenSash")

	var cartouche := BoxMesh.new()
	cartouche.size = Vector3(0.14, 0.18, 0.075)
	for y_c in [0.98, 0.68, 0.38]:
		var c_mat: Material = mats["lapis"] if int(round(y_c * 10.0)) % 2 == 0 else mats["turquoise"]
		_add_mesh(_body_pivot, cartouche, c_mat, Vector3(0.0, y_c, 0.28), Vector3(-4.0, 0.0, 0.0), "CartoucheInlay")

	# Emerald-green divine neck.
	var neck := CylinderMesh.new()
	neck.top_radius = 0.12
	neck.bottom_radius = 0.14
	neck.height = 0.24
	neck.radial_segments = 10
	_add_mesh(_body_pivot, neck, mats["skin"], Vector3(0.0, 2.06, 0.02), Vector3.ZERO, "DivineNeck")


func _build_usekh_collar(mats: Dictionary) -> void:
	# Ornate broad Egyptian Usekh collar (gold, lapis, turquoise concentric rings).
	var collar := Node3D.new()
	collar.name = "UsekhCollar"
	collar.position = Vector3(0.0, 1.94, 0.04)
	_body_pivot.add_child(collar)

	var ring_radii := [0.46, 0.39, 0.32, 0.24]
	var ring_mats: Array[Material] = [mats["gold"], mats["lapis"], mats["turquoise"], mats["gold"]]
	for i in range(ring_radii.size()):
		var ring := CylinderMesh.new()
		ring.top_radius = ring_radii[i]
		ring.bottom_radius = ring_radii[i] + 0.03
		ring.height = 0.045
		ring.radial_segments = 18
		var r_inst := _add_mesh(collar, ring, ring_mats[i], Vector3(0.0, -0.02 * float(i), 0.0), Vector3(12.0, 0.0, 0.0), "CollarRing_%d" % i)
		r_inst.scale = Vector3(1.18, 1.0, 0.88)

	# Shoulder falcon-head gold clasps.
	var clasp := SphereMesh.new()
	clasp.radius = 0.095
	clasp.height = 0.16
	_add_mesh(collar, clasp, mats["gold"], Vector3(-0.44, 0.03, 0.02), Vector3.ZERO, "ShoulderClaspL")
	_add_mesh(collar, clasp, mats["gold"], Vector3(0.44, 0.03, 0.02), Vector3.ZERO, "ShoulderClaspR")


func _build_head_and_atef_crown(mats: Dictionary) -> void:
	_head_pivot = Node3D.new()
	_head_pivot.name = "HeadPivot"
	_head_pivot.position = Vector3(0.0, 2.26, 0.02)
	_body_pivot.add_child(_head_pivot)

	# Emerald-green divine head.
	var cranium := SphereMesh.new()
	cranium.radius = 0.22
	cranium.height = 0.48
	cranium.radial_segments = 14
	cranium.rings = 8
	var head_inst := _add_mesh(_head_pivot, cranium, mats["skin"], Vector3(0.0, 0.08, 0.0), Vector3.ZERO, "DivineHead")
	head_inst.scale = Vector3(0.92, 1.08, 0.98)

	# Sculpted nose bridge.
	var nose := BoxMesh.new()
	nose.size = Vector3(0.055, 0.13, 0.07)
	_add_mesh(_head_pivot, nose, mats["skin"], Vector3(0.0, 0.07, 0.21), Vector3(-10.0, 0.0, 0.0), "NoseBridge")

	# Kohl eyeliner sockets & glowing gold divine eyes facing +Z.
	var kohl_socket := BoxMesh.new()
	kohl_socket.size = Vector3(0.11, 0.055, 0.04)
	var eye_glow := SphereMesh.new()
	eye_glow.radius = 0.032
	eye_glow.height = 0.048
	for sx in [-0.085, 0.085]:
		_add_mesh(_head_pivot, kohl_socket, mats["kohl"], Vector3(sx, 0.12, 0.19), Vector3(0.0, 0.0, -8.0 if sx < 0.0 else 8.0), "KohlSocket")
		_add_mesh(_head_pivot, eye_glow, mats["glow_gold"], Vector3(sx, 0.12, 0.205), Vector3.ZERO, "GlowingEye")

	# Ceremonial curved Osiris false beard (braided lapis & gold).
	var beard_stem := CylinderMesh.new()
	beard_stem.top_radius = 0.048
	beard_stem.bottom_radius = 0.035
	beard_stem.height = 0.34
	beard_stem.radial_segments = 8
	_add_mesh(_head_pivot, beard_stem, mats["lapis"], Vector3(0.0, -0.22, 0.17), Vector3(-16.0, 0.0, 0.0), "FalseBeard")

	var beard_tip := BoxMesh.new()
	beard_tip.size = Vector3(0.075, 0.075, 0.11)
	_add_mesh(_head_pivot, beard_tip, mats["gold"], Vector3(0.0, -0.37, 0.24), Vector3(26.0, 0.0, 0.0), "BeardCurlTip")

	# Golden Nemes/headband brow + Uraeus cobra.
	var brow_band := CylinderMesh.new()
	brow_band.top_radius = 0.225
	brow_band.bottom_radius = 0.225
	brow_band.height = 0.07
	brow_band.radial_segments = 14
	_add_mesh(_head_pivot, brow_band, mats["gold"], Vector3(0.0, 0.22, 0.0), Vector3.ZERO, "CrownBand")

	var uraeus := CapsuleMesh.new()
	uraeus.radius = 0.028
	uraeus.height = 0.16
	_add_mesh(_head_pivot, uraeus, mats["gold"], Vector3(0.0, 0.30, 0.23), Vector3(12.0, 0.0, 0.0), "UraeusCobra")

	# Tall White Atef Crown centerpiece (Hedjet cone).
	var atef_core := CylinderMesh.new()
	atef_core.top_radius = 0.085
	atef_core.bottom_radius = 0.21
	atef_core.height = 0.78
	atef_core.radial_segments = 14
	_add_mesh(_head_pivot, atef_core, mats["linen"], Vector3(0.0, 0.62, -0.02), Vector3(-4.0, 0.0, 0.0), "AtefCrownCore")

	# Crown top bulb & glowing golden solar disc.
	var solar_disc := SphereMesh.new()
	solar_disc.radius = 0.12
	solar_disc.height = 0.24
	var disc_inst := _add_mesh(_head_pivot, solar_disc, mats["glow_gold"], Vector3(0.0, 1.04, -0.04), Vector3.ZERO, "AtefSolarDisc")
	disc_inst.scale = Vector3(1.0, 1.0, 0.55)

	# Twisted horizontal golden Ram Horns at the crown base.
	var horn := CylinderMesh.new()
	horn.top_radius = 0.024
	horn.bottom_radius = 0.048
	horn.height = 0.42
	horn.radial_segments = 8
	_add_mesh(_head_pivot, horn, mats["gold"], Vector3(-0.28, 0.28, 0.02), Vector3(0.0, 0.0, 78.0), "RamHornL")
	_add_mesh(_head_pivot, horn, mats["gold"], Vector3(0.28, 0.28, 0.02), Vector3(0.0, 0.0, -78.0), "RamHornR")

	# Flanking white & gold Ostrich Plumes on both sides of the Atef crown.
	var plume := BoxMesh.new()
	plume.size = Vector3(0.13, 0.76, 0.05)
	var plume_trim := BoxMesh.new()
	plume_trim.size = Vector3(0.04, 0.74, 0.06)
	for side: float in [-1.0, 1.0]:
		var tilt: float = side * -8.0
		_add_mesh(_head_pivot, plume, mats["plume"], Vector3(side * 0.26, 0.66, -0.02), Vector3(0.0, 0.0, tilt), "OstrichPlume")
		_add_mesh(_head_pivot, plume_trim, mats["gold"], Vector3(side * 0.21, 0.66, -0.02), Vector3(0.0, 0.0, tilt), "PlumeGoldSpine")


func _build_crook_and_flail_arm(mats: Dictionary) -> void:
	# Left arm crossed over chest holding the Golden Crook (Heka) & Flail (Nekhakha).
	_left_arm_pivot = Node3D.new()
	_left_arm_pivot.name = "LeftArmPivot"
	_left_arm_pivot.position = Vector3(-0.36, 1.82, 0.14)
	_body_pivot.add_child(_left_arm_pivot)

	var forearm := CapsuleMesh.new()
	forearm.radius = 0.075
	forearm.height = 0.44
	_add_mesh(_left_arm_pivot, forearm, mats["skin"], Vector3(0.16, -0.18, 0.18), Vector3(58.0, 0.0, -52.0), "LeftForearm")

	var fist := SphereMesh.new()
	fist.radius = 0.082
	fist.height = 0.16
	_add_mesh(_left_arm_pivot, fist, mats["skin"], Vector3(0.30, -0.26, 0.28), Vector3.ZERO, "LeftFist")

	# Golden Crook (Heka).
	var crook_shaft := CylinderMesh.new()
	crook_shaft.top_radius = 0.026
	crook_shaft.bottom_radius = 0.026
	crook_shaft.height = 0.84
	_add_mesh(_left_arm_pivot, crook_shaft, mats["gold"], Vector3(0.34, -0.08, 0.30), Vector3(10.0, 0.0, -24.0), "CrookShaft")

	var crook_hook := CylinderMesh.new()
	crook_hook.top_radius = 0.028
	crook_hook.bottom_radius = 0.028
	crook_hook.height = 0.22
	_add_mesh(_left_arm_pivot, crook_hook, mats["lapis"], Vector3(0.50, 0.31, 0.34), Vector3(10.0, 0.0, 62.0), "CrookHookTop")
	_add_mesh(_left_arm_pivot, crook_hook, mats["gold"], Vector3(0.58, 0.22, 0.35), Vector3(10.0, 0.0, 145.0), "CrookHookTip")

	# Golden Flail (Nekhakha) with 3 hanging tassels.
	_add_mesh(_left_arm_pivot, crook_shaft, mats["gold"], Vector3(0.24, -0.12, 0.32), Vector3(14.0, 0.0, 28.0), "FlailHandle")
	var tassel := CylinderMesh.new()
	tassel.top_radius = 0.018
	tassel.bottom_radius = 0.042
	tassel.height = 0.32
	for t_i in range(-1, 2):
		var t_mat: Material = mats["turquoise"] if (t_i == 0) else mats["gold"]
		_add_mesh(_left_arm_pivot, tassel, t_mat, Vector3(0.06 + float(t_i) * 0.055, 0.04, 0.38), Vector3(6.0, 0.0, float(t_i) * 6.0), "FlailTassel_%d" % t_i)


func _build_steering_oar_arm(mats: Dictionary) -> void:
	# Right arm holding a 4.8m gilded steering oar extending off starboard (+X) into the Duat water.
	_right_arm_pivot = Node3D.new()
	_right_arm_pivot.name = "RightArmPivot"
	_right_arm_pivot.position = Vector3(0.38, 1.82, 0.12)
	_body_pivot.add_child(_right_arm_pivot)

	var forearm := CapsuleMesh.new()
	forearm.radius = 0.08
	forearm.height = 0.54
	_add_mesh(_right_arm_pivot, forearm, mats["skin"], Vector3(0.26, -0.14, 0.14), Vector3(36.0, 0.0, 56.0), "RightForearm")

	var hand := SphereMesh.new()
	hand.radius = 0.085
	hand.height = 0.17
	_add_mesh(_right_arm_pivot, hand, mats["skin"], Vector3(0.46, -0.24, 0.22), Vector3.ZERO, "RightHand")

	_oar_pivot = Node3D.new()
	_oar_pivot.name = "SteeringOarPivot"
	_oar_pivot.position = Vector3(0.46, -0.24, 0.22)
	_right_arm_pivot.add_child(_oar_pivot)

	# Long gilded steering oar shaft extending out & down into the Duat water (y < -0.95).
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.045
	shaft.bottom_radius = 0.038
	shaft.height = 4.9
	shaft.radial_segments = 10
	_add_mesh(_oar_pivot, shaft, mats["gold"], Vector3(0.0, -0.95, 0.0), Vector3.ZERO, "OarShaft")

	# Ornate lotus butt finial on the upper grip end.
	var finial := CylinderMesh.new()
	finial.top_radius = 0.11
	finial.bottom_radius = 0.04
	finial.height = 0.24
	_add_mesh(_oar_pivot, finial, mats["turquoise"], Vector3(0.0, 1.54, 0.0), Vector3.ZERO, "OarLotusFinial")

	# Lapis decorative collar bands on the shaft.
	var band := CylinderMesh.new()
	band.top_radius = 0.056
	band.bottom_radius = 0.056
	band.height = 0.12
	for y_b in [0.95, -0.5, -2.0]:
		_add_mesh(_oar_pivot, band, mats["lapis"], Vector3(0.0, y_b, 0.0), Vector3.ZERO, "OarBand")

	# Wide sculpted paddle blade dipping into the Duat river.
	var blade := BoxMesh.new()
	blade.size = Vector3(0.38, 1.25, 0.06)
	_add_mesh(_oar_pivot, blade, mats["lapis"], Vector3(0.0, -3.55, 0.0), Vector3.ZERO, "OarPaddleBlade")

	var blade_trim := BoxMesh.new()
	blade_trim.size = Vector3(0.42, 1.29, 0.035)
	_add_mesh(_oar_pivot, blade_trim, mats["gold"], Vector3(0.0, -3.55, 0.0), Vector3.ZERO, "OarBladeRim")

	var blade_eye := SphereMesh.new()
	blade_eye.radius = 0.09
	blade_eye.height = 0.14
	var eye_inst := _add_mesh(_oar_pivot, blade_eye, mats["glow_gold"], Vector3(0.0, -3.45, 0.032), Vector3.ZERO, "OarEyeEmblem")
	eye_inst.scale = Vector3(1.2, 0.85, 0.4)
