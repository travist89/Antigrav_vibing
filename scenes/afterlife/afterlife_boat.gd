extends AnimatableBody3D

## Stationary-XZ Egyptian Papyrus Funerary Bark for the Duat Afterlife Crossing.
## Stays anchored in XZ so all 10 control schemes (F1..F10) operate natively on deck,
## performing only gentle vertical bobbing (±0.08m) and roll/pitch (±1.5 deg).
## Only DeckFloorCollider and low 0.22m GunwaleCurbs use Layer-1 collision shapes;
## all canopy pillars, roof, lotus prow/stern, and lanterns are visual-only so
## CameraRig/SpringArm3D (collision_mask = 1) never clips.

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

@export_group("Deck Dimensions")
@export var deck_width: float = 6.6
@export var deck_length: float = 13.5
@export var deck_top_y: float = 0.95
@export var player_spawn_local: Vector3 = Vector3(0.0, 2.07, 1.0)
@export var osiris_mount_local: Vector3 = Vector3(0.0, 0.95, -4.4)

@export_group("Gentle Water Motion (Stationary XZ)")
@export_range(0.0, 0.15, 0.01) var bob_amplitude: float = 0.08
@export var bob_frequency: float = 1.15
@export_range(0.0, 1.5, 0.05) var pitch_amplitude_deg: float = 1.15
@export var pitch_frequency: float = 0.85
@export_range(0.0, 1.5, 0.05) var roll_amplitude_deg: float = 1.35
@export var roll_frequency: float = 1.05

@onready var visual_root: Node3D = $VisualRoot

var _base_position: Vector3 = Vector3.ZERO
var _sail_yaw: float = 0.0
var _sail_bank: float = 0.0
var _helm_wheel_pivot: Node3D = null
var _helm_prompt: Label3D = null
var _time: float = 0.0
var _prev_bob_y: float = 0.0
var _deck_velocity: Vector3 = Vector3.ZERO
var _visuals_built: bool = false
var _flame_meshes: Array[MeshInstance3D] = []
var _flame_lights: Array[OmniLight3D] = []


func _ready() -> void:
	sync_to_physics = true
	collision_layer = 1
	collision_mask = 0
	_base_position = position
	_prev_bob_y = 0.0
	_build_boat_visuals()
	_build_steering_helm()


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta

	var bob_y := sin(_time * bob_frequency) * clampf(bob_amplitude, 0.0, 0.12)
	var pitch_deg := sin(_time * pitch_frequency + 0.6) * clampf(pitch_amplitude_deg, 0.0, 1.5)
	var roll_deg := sin(_time * roll_frequency) * clampf(roll_amplitude_deg, 0.0, 1.5)

	# CRITICAL Stationary-XZ contract: X and Z remain strictly locked to _base_position.
	# Assign transform atomically so AnimatableBody3D (sync_to_physics = true) does not
	# overwrite position when rotation is applied on a separate property write.
	var next_pos := Vector3(_base_position.x, _base_position.y + bob_y, _base_position.z)
	var next_rot := Vector3(deg_to_rad(pitch_deg), _sail_yaw, deg_to_rad(roll_deg) + _sail_bank)
	if next_pos.is_finite() and next_rot.is_finite():
		transform = Transform3D(Basis.from_euler(next_rot), next_pos)

	var vy := (bob_y - _prev_bob_y) / delta
	_prev_bob_y = bob_y
	_deck_velocity = Vector3(0.0, vy if is_finite(vy) else 0.0, 0.0)

	# Subtle lantern flame flicker.
	for i in range(_flame_meshes.size()):
		var flame := _flame_meshes[i]
		if is_instance_valid(flame):
			var flicker := 1.0 + 0.14 * sin(_time * 7.5 + float(i) * 1.9) + 0.06 * cos(_time * 13.0 + float(i))
			flame.scale = Vector3(1.0, flicker, 1.0)
	for i in range(_flame_lights.size()):
		var light := _flame_lights[i]
		if is_instance_valid(light):
			light.light_energy = 1.65 + 0.28 * sin(_time * 6.8 + float(i) * 2.1)


func get_player_spawn_transform() -> Transform3D:
	var world_pos := to_global(player_spawn_local)
	var yaw_basis := Basis(Vector3.UP, global_rotation.y)
	return Transform3D(yaw_basis, world_pos)


func get_osiris_mount_transform() -> Transform3D:
	var world_pos := to_global(osiris_mount_local)
	var yaw_basis := Basis(Vector3.UP, global_rotation.y)
	return Transform3D(yaw_basis, world_pos)


func get_helm_world_position() -> Vector3:
	return to_global(Vector3(0.0, deck_top_y + 0.9, -1.9))


func get_helm_stand_world_position() -> Vector3:
	return to_global(Vector3(0.0, deck_top_y + 1.05, -0.75))


func set_sailing_pose(pos_xz: Vector2, yaw: float, bank: float, wheel_spin: float, steering_active: bool) -> void:
	_base_position.x = pos_xz.x
	_base_position.z = pos_xz.y
	_sail_yaw = yaw
	_sail_bank = bank
	if is_instance_valid(_helm_wheel_pivot):
		_helm_wheel_pivot.rotation.z = wheel_spin
	if is_instance_valid(_helm_prompt):
		_helm_prompt.visible = not steering_active


func reset_sailing_pose() -> void:
	_base_position = Vector3.ZERO
	_sail_yaw = 0.0
	_sail_bank = 0.0
	_deck_velocity = Vector3.ZERO
	# CRITICAL Jolt AnimatableBody3D teleport: disable sync_to_physics for the snap so
	# Jolt moves the deck collider to (0,0,0) IMMEDIATELY on the same frame with zero
	# phantom sweep velocity (otherwise Death #2 spawns over empty water!).
	var was_sync := sync_to_physics
	sync_to_physics = false
	transform = Transform3D(Basis.IDENTITY, Vector3.ZERO)
	force_update_transform()
	var rid := get_rid()
	if rid.is_valid():
		PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)
		PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	sync_to_physics = was_sync
	if is_instance_valid(_helm_wheel_pivot):
		_helm_wheel_pivot.rotation.z = 0.0
	if is_instance_valid(_helm_prompt):
		_helm_prompt.visible = true


func _build_steering_helm() -> void:
	if not is_instance_valid(visual_root):
		return
	var helm_root := Node3D.new()
	helm_root.name = "SteeringHelm"
	helm_root.position = Vector3(0.0, deck_top_y, -1.95)
	visual_root.add_child(helm_root)

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.42, 0.24, 0.12)
	wood_mat.roughness = 0.65
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.96, 0.78, 0.24)
	gold_mat.metallic = 0.80
	gold_mat.roughness = 0.25
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(0.95, 0.75, 0.20)
	gold_mat.emission_energy_multiplier = 0.55

	# Sculpted pedestal post
	var post_mi := MeshInstance3D.new()
	post_mi.mesh = HighPolyMeshKit.make_fluted_column(0.14, 1.05, 10)
	post_mi.material_override = wood_mat
	post_mi.position = Vector3(0.0, 0.52, 0.0)
	helm_root.add_child(post_mi)

	# Rotating ship's wheel (torus rim + 8 spokes + golden hub)
	_helm_wheel_pivot = Node3D.new()
	_helm_wheel_pivot.position = Vector3(0.0, 1.06, 0.18)
	_helm_wheel_pivot.rotation_degrees = Vector3(-16.0, 0.0, 0.0)
	helm_root.add_child(_helm_wheel_pivot)

	var rim := MeshInstance3D.new()
	rim.mesh = HighPolyMeshKit.make_torus(0.56, 0.055, 24, 10)
	rim.material_override = gold_mat
	rim.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_helm_wheel_pivot.add_child(rim)

	var hub := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.12
	hm.bottom_radius = 0.12
	hm.height = 0.18
	hm.radial_segments = 16
	hub.mesh = hm
	hub.material_override = gold_mat
	hub.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_helm_wheel_pivot.add_child(hub)

	var spoke_mesh := CylinderMesh.new()
	spoke_mesh.top_radius = 0.026
	spoke_mesh.bottom_radius = 0.032
	spoke_mesh.height = 1.42
	spoke_mesh.radial_segments = 8
	for i in range(4):
		var sp := MeshInstance3D.new()
		sp.mesh = spoke_mesh
		sp.material_override = wood_mat
		sp.rotation_degrees = Vector3(0.0, 0.0, float(i) * 45.0)
		_helm_wheel_pivot.add_child(sp)

	# Clean minimal floating prompt above the wheel
	_helm_prompt = Label3D.new()
	_helm_prompt.position = Vector3(0.0, 1.92, 0.0)
	_helm_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_helm_prompt.pixel_size = 0.008
	_helm_prompt.font_size = 34
	_helm_prompt.outline_size = 10
	_helm_prompt.modulate = Color(1.0, 0.92, 0.45)
	_helm_prompt.outline_modulate = Color(0.05, 0.05, 0.08, 0.95)
	_helm_prompt.text = "[F] STEER WHEEL"
	helm_root.add_child(_helm_prompt)


func get_deck_velocity() -> Vector3:
	return Vector3(0.0, _deck_velocity.y, 0.0)


func is_point_over_deck(world_pos: Vector3) -> bool:
	if not world_pos.is_finite():
		return false
	var local_pos := to_local(world_pos)
	var half_w := deck_width * 0.5
	var half_l := deck_length * 0.5
	return (
		absf(local_pos.x) <= half_w
		and absf(local_pos.z) <= half_l
		and local_pos.y >= -0.25
	)


func _build_boat_visuals() -> void:
	if _visuals_built or not is_instance_valid(visual_root):
		return
	_visuals_built = true

	var mats := _create_materials()

	_build_cedar_deck(mats)
	_build_papyrus_hull(mats)
	_build_lotus_prow_and_stern(mats)
	_build_hull_trim_emblems(mats)
	_build_gunwale_visual_curbs(mats)
	_build_canopy_baldachin(mats)
	_build_lantern_braziers(mats)


func _create_materials() -> Dictionary:
	var cedar := StandardMaterial3D.new()
	cedar.albedo_color = Color(0.42, 0.24, 0.12, 1.0)
	cedar.roughness = 0.78
	cedar.metallic = 0.04

	var dark_cedar := StandardMaterial3D.new()
	dark_cedar.albedo_color = Color(0.24, 0.13, 0.07, 1.0)
	dark_cedar.roughness = 0.85

	var ebony_hull := StandardMaterial3D.new()
	ebony_hull.albedo_color = Color(0.11, 0.09, 0.08, 1.0)
	ebony_hull.roughness = 0.62
	ebony_hull.metallic = 0.08

	var papyrus := StandardMaterial3D.new()
	papyrus.albedo_color = Color(0.68, 0.56, 0.26, 1.0)
	papyrus.roughness = 0.72
	papyrus.metallic = 0.12

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.76, 0.24, 1.0)
	gold.metallic = 0.88
	gold.roughness = 0.26

	var lapis := StandardMaterial3D.new()
	lapis.albedo_color = Color(0.08, 0.18, 0.48, 1.0)
	lapis.roughness = 0.35
	lapis.metallic = 0.22

	var turquoise := StandardMaterial3D.new()
	turquoise.albedo_color = Color(0.14, 0.78, 0.74, 1.0)
	turquoise.roughness = 0.3
	turquoise.metallic = 0.18
	turquoise.emission_enabled = true
	turquoise.emission = Color(0.08, 0.52, 0.5, 1.0)
	turquoise.emission_energy_multiplier = 0.65

	var carnelian := StandardMaterial3D.new()
	carnelian.albedo_color = Color(0.76, 0.18, 0.1, 1.0)
	carnelian.roughness = 0.45

	var ivory := StandardMaterial3D.new()
	ivory.albedo_color = Color(0.96, 0.94, 0.86, 1.0)
	ivory.roughness = 0.5

	var obsidian := StandardMaterial3D.new()
	obsidian.albedo_color = Color(0.04, 0.04, 0.06, 1.0)
	obsidian.roughness = 0.2
	obsidian.metallic = 0.25

	var cyan_rune := StandardMaterial3D.new()
	cyan_rune.albedo_color = Color(0.28, 0.92, 1.0, 1.0)
	cyan_rune.emission_enabled = true
	cyan_rune.emission = Color(0.22, 0.88, 1.0, 1.0)
	cyan_rune.emission_energy_multiplier = 2.4
	cyan_rune.roughness = 0.2

	var flame_core := StandardMaterial3D.new()
	flame_core.albedo_color = Color(0.55, 0.96, 1.0, 1.0)
	flame_core.emission_enabled = true
	flame_core.emission = Color(0.45, 0.92, 1.0, 1.0)
	flame_core.emission_energy_multiplier = 3.8
	flame_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var flame_gold := StandardMaterial3D.new()
	flame_gold.albedo_color = Color(1.0, 0.85, 0.35, 1.0)
	flame_gold.emission_enabled = true
	flame_gold.emission = Color(1.0, 0.78, 0.22, 1.0)
	flame_gold.emission_energy_multiplier = 3.2
	flame_gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	return {
		"cedar": cedar,
		"dark_cedar": dark_cedar,
		"ebony": ebony_hull,
		"papyrus": papyrus,
		"gold": gold,
		"lapis": lapis,
		"turquoise": turquoise,
		"carnelian": carnelian,
		"ivory": ivory,
		"obsidian": obsidian,
		"cyan_rune": cyan_rune,
		"flame_core": flame_core,
		"flame_gold": flame_gold,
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


func _build_cedar_deck(mats: Dictionary) -> void:
	var deck_group := Node3D.new()
	deck_group.name = "CedarDeck"
	visual_root.add_child(deck_group)

	# Dark under-deck sub-beam slab (top sits slightly below planks at y = 0.91).
	var sub_box := BoxMesh.new()
	sub_box.size = Vector3(deck_width - 0.16, 0.32, deck_length - 0.16)
	_add_mesh(deck_group, sub_box, mats["dark_cedar"], Vector3(0.0, 0.75, 0.0), Vector3.ZERO, "DeckSubSlab")

	# Longitudinal cedar planks with thin dark seam gaps; top surface strictly at y = 0.95.
	var plank_count := 13
	var inner_width := deck_width - 0.36
	var plank_w := (inner_width / float(plank_count)) - 0.03
	var plank_mesh := BoxMesh.new()
	plank_mesh.size = Vector3(plank_w, 0.06, deck_length - 0.24)
	for i in range(plank_count):
		var px := -inner_width * 0.5 + (float(i) + 0.5) * (inner_width / float(plank_count))
		var tone: Material = mats["cedar"] if (i % 2 == 0) else mats["dark_cedar"]
		_add_mesh(deck_group, plank_mesh, tone, Vector3(px, 0.92, 0.0), Vector3.ZERO, "DeckPlank_%d" % i)

	# Transverse deck ribs / inlay beams flush at y = 0.951.
	var rib_mesh := BoxMesh.new()
	rib_mesh.size = Vector3(deck_width - 0.32, 0.015, 0.14)
	for z_off in [-5.4, -2.55, 0.0, 2.55, 5.4]:
		_add_mesh(deck_group, rib_mesh, mats["gold"], Vector3(0.0, 0.946, z_off), Vector3.ZERO, "DeckGoldInlay")

	# Glowing cyan boarding threshold strips along the 5.1m open side gaps (Z: -2.55 .. +2.55).
	var threshold_mesh := BoxMesh.new()
	threshold_mesh.size = Vector3(0.08, 0.016, 4.95)
	_add_mesh(deck_group, threshold_mesh, mats["cyan_rune"], Vector3(-3.23, 0.946, 0.0), Vector3.ZERO, "LeftBoardingGlow")
	_add_mesh(deck_group, threshold_mesh, mats["cyan_rune"], Vector3(3.23, 0.946, 0.0), Vector3.ZERO, "RightBoardingGlow")


func _build_papyrus_hull(mats: Dictionary) -> void:
	var hull_group := Node3D.new()
	hull_group.name = "PapyrusHull"
	visual_root.add_child(hull_group)

	# Sculpted lofted hull ArrayMesh curving gracefully from stern (+Z) to prow (-Z).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var z_stations := [-8.6, -7.4, -6.5, -4.5, -2.0, 0.0, 2.0, 4.5, 6.5, 7.4, 8.4]
	var half_widths := [0.28, 1.35, 2.75, 3.36, 3.45, 3.48, 3.45, 3.36, 2.75, 1.35, 0.28]
	var keel_ys := [1.15, 0.15, -0.32, -0.45, -0.48, -0.48, -0.48, -0.45, -0.32, 0.15, 1.1]
	var gunwale_ys := [1.55, 1.12, 0.95, 0.93, 0.93, 0.93, 0.93, 0.93, 0.95, 1.1, 1.48]

	# Cross-section profile points (left gunwale -> left chine -> keel -> right chine -> right gunwale).
	var rings: Array[PackedVector3Array] = []
	for i in range(z_stations.size()):
		var z := float(z_stations[i])
		var hw := float(half_widths[i])
		var ky := float(keel_ys[i])
		var gy := float(gunwale_ys[i])
		var mid_y := lerpf(ky, gy, 0.42)
		var ring := PackedVector3Array([
			Vector3(-hw, gy, z),
			Vector3(-hw * 0.78, mid_y, z),
			Vector3(0.0, ky, z),
			Vector3(hw * 0.78, mid_y, z),
			Vector3(hw, gy, z),
		])
		rings.append(ring)

	for i in range(rings.size() - 1):
		var r0 := rings[i]
		var r1 := rings[i + 1]
		for j in range(r0.size() - 1):
			var a := r0[j]
			var b := r0[j + 1]
			var c := r1[j + 1]
			var d := r1[j]
			# Outer hull face (outward-facing winding).
			st.set_uv(Vector2(float(j) / 4.0, float(i) / 10.0))
			st.add_vertex(a)
			st.set_uv(Vector2(float(j) / 4.0, float(i + 1) / 10.0))
			st.add_vertex(d)
			st.set_uv(Vector2(float(j + 1) / 4.0, float(i + 1) / 10.0))
			st.add_vertex(c)

			st.set_uv(Vector2(float(j) / 4.0, float(i) / 10.0))
			st.add_vertex(a)
			st.set_uv(Vector2(float(j + 1) / 4.0, float(i + 1) / 10.0))
			st.add_vertex(c)
			st.set_uv(Vector2(float(j + 1) / 4.0, float(i) / 10.0))
			st.add_vertex(b)

	st.generate_normals()
	var hull_mesh := st.commit()
	_add_mesh(hull_group, hull_mesh, mats["ebony"], Vector3.ZERO, Vector3.ZERO, "HullOuterShell")

	# Golden & lapis horizontal hull rubbing strakes along both flanks.
	var gold_strake := BoxMesh.new()
	gold_strake.size = Vector3(0.14, 0.14, 13.0)
	_add_mesh(hull_group, gold_strake, mats["gold"], Vector3(-3.44, 0.84, 0.0), Vector3.ZERO, "LeftGoldStrake")
	_add_mesh(hull_group, gold_strake, mats["gold"], Vector3(3.44, 0.84, 0.0), Vector3.ZERO, "RightGoldStrake")

	var lapis_strake := BoxMesh.new()
	lapis_strake.size = Vector3(0.12, 0.16, 12.6)
	_add_mesh(hull_group, lapis_strake, mats["lapis"], Vector3(-3.41, 0.68, 0.0), Vector3.ZERO, "LeftLapisStrake")
	_add_mesh(hull_group, lapis_strake, mats["lapis"], Vector3(3.41, 0.68, 0.0), Vector3.ZERO, "RightLapisStrake")

	# Papyrus reed-binding vertical gold bands wrapping the mid-hull ribs.
	var band_mesh := BoxMesh.new()
	band_mesh.size = Vector3(0.16, 0.56, 0.14)
	for z_rib in [-5.8, -4.4, -3.0, -1.5, 0.0, 1.5, 3.0, 4.4, 5.8]:
		_add_mesh(hull_group, band_mesh, mats["papyrus"], Vector3(-3.39, 0.62, z_rib), Vector3(0, 0, -12.0), "LeftReedBand")
		_add_mesh(hull_group, band_mesh, mats["papyrus"], Vector3(3.39, 0.62, z_rib), Vector3(0, 0, 12.0), "RightReedBand")


func _build_lotus_prow_and_stern(mats: Dictionary) -> void:
	var ends_group := Node3D.new()
	ends_group.name = "LotusEnds"
	visual_root.add_child(ends_group)

	# Sweeping curved papyrus-lotus prow (-Z) and stern (+Z).
	_build_curved_lotus_stem(ends_group, mats, -1.0, "ProwLotus")
	_build_curved_lotus_stem(ends_group, mats, 1.0, "SternLotus")


func _build_curved_lotus_stem(parent: Node3D, mats: Dictionary, z_sign: float, prefix: String) -> void:
	var stem_group := Node3D.new()
	stem_group.name = prefix
	parent.add_child(stem_group)

	# Build a sweeping lofted papyrus stem tube curving upward and curling slightly inward at the tip.
	var pts: Array[Vector3] = []
	var radii: Array[float] = []
	var steps := 14
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var z := z_sign * (6.8 + 4.35 * sin(t * PI * 0.54) - 0.55 * pow(maxf(0.0, t - 0.68) / 0.32, 2.0))
		var y := 0.92 + 3.45 * pow(t, 1.55)
		pts.append(Vector3(0.0, y, z))
		radii.append(lerpf(0.68, 0.22, t))

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 10
	var ring_verts: Array[PackedVector3Array] = []
	for i in range(pts.size()):
		var p := pts[i]
		var r := radii[i]
		var tangent: Vector3
		if i < pts.size() - 1:
			tangent = (pts[i + 1] - p).normalized()
		else:
			tangent = (p - pts[i - 1]).normalized()
		var side_vec := Vector3.RIGHT
		var up_vec := side_vec.cross(tangent).normalized()
		var ring := PackedVector3Array()
		for s in range(sides + 1):
			var ang := (float(s) / float(sides)) * TAU
			var radial := (side_vec * cos(ang) * 1.15 + up_vec * sin(ang) * 0.85) * r
			ring.append(p + radial)
		ring_verts.append(ring)

	for i in range(ring_verts.size() - 1):
		var r0 := ring_verts[i]
		var r1 := ring_verts[i + 1]
		for s in range(sides):
			var a := r0[s]
			var b := r0[s + 1]
			var c := r1[s + 1]
			var d := r1[s]
			st.add_vertex(a)
			st.add_vertex(b)
			st.add_vertex(c)
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(d)

	st.generate_normals()
	_add_mesh(stem_group, st.commit(), mats["gold"], Vector3.ZERO, Vector3.ZERO, "%sStem" % prefix)

	# Papyrus lashing rings along the rising stem.
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 0.44
	ring_mesh.bottom_radius = 0.44
	ring_mesh.height = 0.14
	ring_mesh.radial_segments = 10
	for idx in [3, 6, 9, 12]:
		var p := pts[idx]
		var tangent := (pts[min(idx + 1, pts.size() - 1)] - pts[max(idx - 1, 0)]).normalized()
		var pitch_deg := rad_to_deg(atan2(tangent.z, tangent.y))
		var sc := lerpf(1.25, 0.58, float(idx) / float(steps))
		var r_inst := _add_mesh(stem_group, ring_mesh, mats["lapis"], p, Vector3(pitch_deg, 0.0, 0.0), "%sBand_%d" % [prefix, idx])
		r_inst.scale = Vector3(sc, 1.0, sc)

	# Ornate Golden Lotus Blossom crowning the tip.
	var tip := pts[pts.size() - 1]
	var blossom := Node3D.new()
	blossom.name = "%sBlossom" % prefix
	blossom.position = tip
	blossom.rotation_degrees = Vector3(z_sign * 34.0, 0.0, 0.0)
	stem_group.add_child(blossom)

	var calyx_mesh := CylinderMesh.new()
	calyx_mesh.top_radius = 0.58
	calyx_mesh.bottom_radius = 0.24
	calyx_mesh.height = 0.55
	calyx_mesh.radial_segments = 10
	_add_mesh(blossom, calyx_mesh, mats["gold"], Vector3(0.0, 0.22, 0.0), Vector3.ZERO, "LotusCalyx")

	var petal_mesh := BoxMesh.new()
	petal_mesh.size = Vector3(0.22, 0.62, 0.08)
	for p_i in range(8):
		var ang := float(p_i) * TAU / 8.0
		var petal_pivot := Node3D.new()
		petal_pivot.rotation.y = ang
		blossom.add_child(petal_pivot)
		var petal_mat: Material = mats["turquoise"] if (p_i % 2 == 0) else mats["gold"]
		_add_mesh(petal_pivot, petal_mesh, petal_mat, Vector3(0.0, 0.45, 0.36), Vector3(36.0, 0.0, 0.0), "Petal_%d" % p_i)

	var core_sphere := SphereMesh.new()
	core_sphere.radius = 0.22
	core_sphere.height = 0.44
	_add_mesh(blossom, core_sphere, mats["cyan_rune"], Vector3(0.0, 0.52, 0.0), Vector3.ZERO, "LotusSunJewel")


func _build_hull_trim_emblems(mats: Dictionary) -> void:
	var emblem_group := Node3D.new()
	emblem_group.name = "HullEmblems"
	visual_root.add_child(emblem_group)

	# Eye of Horus (Wedjat) plaques near the prow flanks, plus Winged Scarabs mid-hull.
	for side in [-1.0, 1.0]:
		var eye_root := Node3D.new()
		eye_root.name = "EyeOfHorus_%s" % ("L" if side < 0.0 else "R")
		eye_root.position = Vector3(side * 3.44, 0.54, -3.9)
		eye_root.rotation_degrees = Vector3(0.0, 90.0 if side > 0.0 else -90.0, 0.0)
		emblem_group.add_child(eye_root)

		var plaque := BoxMesh.new()
		plaque.size = Vector3(1.4, 0.72, 0.08)
		_add_mesh(eye_root, plaque, mats["gold"], Vector3.ZERO, Vector3.ZERO, "Frame")

		var backing := BoxMesh.new()
		backing.size = Vector3(1.26, 0.58, 0.09)
		_add_mesh(eye_root, backing, mats["lapis"], Vector3(0.0, 0.0, 0.01), Vector3.ZERO, "LapisBacking")

		var sclera := BoxMesh.new()
		sclera.size = Vector3(0.68, 0.24, 0.11)
		_add_mesh(eye_root, sclera, mats["ivory"], Vector3(0.0, 0.04, 0.02), Vector3.ZERO, "Sclera")

		var pupil := CylinderMesh.new()
		pupil.top_radius = 0.11
		pupil.bottom_radius = 0.11
		pupil.height = 0.13
		_add_mesh(eye_root, pupil, mats["obsidian"], Vector3(0.0, 0.04, 0.025), Vector3(90.0, 0.0, 0.0), "Pupil")

		var brow := BoxMesh.new()
		brow.size = Vector3(0.84, 0.07, 0.12)
		_add_mesh(eye_root, brow, mats["gold"], Vector3(0.0, 0.21, 0.02), Vector3(0.0, 0.0, -4.0), "Brow")

		var tear_drop := BoxMesh.new()
		tear_drop.size = Vector3(0.08, 0.22, 0.12)
		_add_mesh(eye_root, tear_drop, mats["gold"], Vector3(-0.08, -0.14, 0.02), Vector3(0.0, 0.0, 12.0), "TearDrop")

		var spiral := BoxMesh.new()
		spiral.size = Vector3(0.28, 0.07, 0.12)
		_add_mesh(eye_root, spiral, mats["gold"], Vector3(0.22, -0.16, 0.02), Vector3(0.0, 0.0, -24.0), "SpiralTail")

		# Winged Golden Scarab (Khepri) plaque near the stern flank.
		var scarab_root := Node3D.new()
		scarab_root.name = "WingedScarab_%s" % ("L" if side < 0.0 else "R")
		scarab_root.position = Vector3(side * 3.44, 0.54, 3.9)
		scarab_root.rotation_degrees = Vector3(0.0, 90.0 if side > 0.0 else -90.0, 0.0)
		emblem_group.add_child(scarab_root)

		_add_mesh(scarab_root, plaque, mats["gold"], Vector3.ZERO, Vector3.ZERO, "ScarabFrame")
		_add_mesh(scarab_root, backing, mats["carnelian"], Vector3(0.0, 0.0, 0.01), Vector3.ZERO, "CarnelianBacking")

		var beetle := SphereMesh.new()
		beetle.radius = 0.18
		beetle.height = 0.36
		var b_inst := _add_mesh(scarab_root, beetle, mats["turquoise"], Vector3(0.0, -0.04, 0.05), Vector3.ZERO, "ScarabBody")
		b_inst.scale = Vector3(0.95, 1.15, 0.45)

		var sun_disc := CylinderMesh.new()
		sun_disc.top_radius = 0.11
		sun_disc.bottom_radius = 0.11
		sun_disc.height = 0.08
		_add_mesh(scarab_root, sun_disc, mats["gold"], Vector3(0.0, 0.18, 0.04), Vector3(90.0, 0.0, 0.0), "SunDisc")

		var wing_mesh := BoxMesh.new()
		wing_mesh.size = Vector3(0.46, 0.18, 0.06)
		_add_mesh(scarab_root, wing_mesh, mats["gold"], Vector3(-0.34, 0.02, 0.03), Vector3(0.0, 0.0, 12.0), "WingL")
		_add_mesh(scarab_root, wing_mesh, mats["gold"], Vector3(0.34, 0.02, 0.03), Vector3(0.0, 0.0, -12.0), "WingR")


func _build_gunwale_visual_curbs(mats: Dictionary) -> void:
	var curb_group := Node3D.new()
	curb_group.name = "GunwaleCurbVisuals"
	visual_root.add_child(curb_group)

	# Visual rails matching the exact 0.22m-high Layer-1 collision curbs (leaving 5.1m side gaps open).
	var side_curb_mesh := BoxMesh.new()
	side_curb_mesh.size = Vector3(0.18, 0.22, 4.2)
	var side_cap_mesh := BoxMesh.new()
	side_cap_mesh.size = Vector3(0.22, 0.05, 4.24)

	for sx in [-3.21, 3.21]:
		for sz in [-4.65, 4.65]:
			_add_mesh(curb_group, side_curb_mesh, mats["dark_cedar"], Vector3(sx, 1.06, sz), Vector3.ZERO, "SideCurbRail")
			_add_mesh(curb_group, side_cap_mesh, mats["gold"], Vector3(sx, 1.16, sz), Vector3.ZERO, "SideCurbGoldCap")

	# End curbs at bow & stern.
	var end_curb_mesh := BoxMesh.new()
	end_curb_mesh.size = Vector3(6.6, 0.22, 0.18)
	var end_cap_mesh := BoxMesh.new()
	end_cap_mesh.size = Vector3(6.64, 0.05, 0.22)
	for sz in [-6.66, 6.66]:
		_add_mesh(curb_group, end_curb_mesh, mats["dark_cedar"], Vector3(0.0, 1.06, sz), Vector3.ZERO, "EndCurbRail")
		_add_mesh(curb_group, end_cap_mesh, mats["gold"], Vector3(0.0, 1.16, sz), Vector3.ZERO, "EndCurbGoldCap")

	# Decorative boarding-gap corner bollards at Z = ±2.55 (0.28m tall, visual-only).
	var bollard_mesh := CylinderMesh.new()
	bollard_mesh.top_radius = 0.11
	bollard_mesh.bottom_radius = 0.14
	bollard_mesh.height = 0.34
	bollard_mesh.radial_segments = 8
	for sx in [-3.21, 3.21]:
		for sz in [-2.55, 2.55]:
			_add_mesh(curb_group, bollard_mesh, mats["gold"], Vector3(sx, 1.12, sz), Vector3.ZERO, "GapBollard")


func _build_canopy_baldachin(mats: Dictionary) -> void:
	# Ornate gilded Egyptian baldachin sanctuary framing Osiris at the forward deck.
	# ZERO Layer-1 colliders so CameraRig/SpringArm3D never clips!
	var canopy := Node3D.new()
	canopy.name = "BaldachinCanopy"
	visual_root.add_child(canopy)

	var col_positions := [
		Vector3(-2.75, 0.95, -5.65),
		Vector3(2.75, 0.95, -5.65),
		Vector3(-2.75, 0.95, -2.75),
		Vector3(2.75, 0.95, -2.75),
	]

	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.2
	base_mesh.bottom_radius = 0.25
	base_mesh.height = 0.22
	base_mesh.radial_segments = 12

	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.13
	shaft_mesh.bottom_radius = 0.16
	shaft_mesh.height = 2.9
	shaft_mesh.radial_segments = 12

	var band_mesh := CylinderMesh.new()
	band_mesh.top_radius = 0.165
	band_mesh.bottom_radius = 0.165
	band_mesh.height = 0.14
	band_mesh.radial_segments = 12

	var capital_mesh := CylinderMesh.new()
	capital_mesh.top_radius = 0.31
	capital_mesh.bottom_radius = 0.14
	capital_mesh.height = 0.44
	capital_mesh.radial_segments = 12

	for i in range(col_positions.size()):
		var p: Vector3 = col_positions[i]
		var col := Node3D.new()
		col.name = "CanopyPillar_%d" % i
		col.position = p
		canopy.add_child(col)

		_add_mesh(col, base_mesh, mats["gold"], Vector3(0.0, 0.11, 0.0), Vector3.ZERO, "Base")
		_add_mesh(col, shaft_mesh, mats["papyrus"], Vector3(0.0, 1.65, 0.0), Vector3.ZERO, "Shaft")
		_add_mesh(col, band_mesh, mats["lapis"], Vector3(0.0, 0.9, 0.0), Vector3.ZERO, "BandLow")
		_add_mesh(col, band_mesh, mats["carnelian"], Vector3(0.0, 1.7, 0.0), Vector3.ZERO, "BandMid")
		_add_mesh(col, band_mesh, mats["gold"], Vector3(0.0, 2.55, 0.0), Vector3.ZERO, "BandHigh")
		_add_mesh(col, capital_mesh, mats["gold"], Vector3(0.0, 3.28, 0.0), Vector3.ZERO, "LotusCapital")

	# Longitudinal roof beams & curved cavetto cornice canopy roof (y ~ 4.45 .. 4.9).
	var side_beam := BoxMesh.new()
	side_beam.size = Vector3(0.28, 0.24, 3.45)
	_add_mesh(canopy, side_beam, mats["gold"], Vector3(-2.75, 4.55, -4.2), Vector3.ZERO, "RoofBeamL")
	_add_mesh(canopy, side_beam, mats["gold"], Vector3(2.75, 4.55, -4.2), Vector3.ZERO, "RoofBeamR")

	var cross_beam := BoxMesh.new()
	cross_beam.size = Vector3(5.9, 0.24, 0.3)
	_add_mesh(canopy, cross_beam, mats["gold"], Vector3(0.0, 4.55, -5.65), Vector3.ZERO, "RoofBeamFront")
	_add_mesh(canopy, cross_beam, mats["gold"], Vector3(0.0, 4.55, -2.75), Vector3.ZERO, "RoofBeamRear")

	# Arched baldachin roof vault (lapis underside + gold upper ridge).
	var vault_slabs := 7
	var slab_mesh := BoxMesh.new()
	slab_mesh.size = Vector3(0.95, 0.14, 3.35)
	for s in range(vault_slabs):
		var t := (float(s) / float(vault_slabs - 1)) * 2.0 - 1.0 # -1 .. +1
		var sx := t * 2.45
		var sy := 4.72 + (1.0 - t * t) * 0.42
		var roll := -t * 18.0
		var mat: Material = mats["lapis"] if (s % 2 == 0) else mats["gold"]
		_add_mesh(canopy, slab_mesh, mat, Vector3(sx, sy, -4.2), Vector3(0.0, 0.0, roll), "VaultSlab_%d" % s)

	# Winged Solar Disc (Behdety) emblem mounted on the rear cornice facing the player (+Z).
	var frieze := Node3D.new()
	frieze.name = "WingedSolarFrieze"
	frieze.position = Vector3(0.0, 4.65, -2.56)
	canopy.add_child(frieze)

	var disc := CylinderMesh.new()
	disc.top_radius = 0.28
	disc.bottom_radius = 0.28
	disc.height = 0.12
	_add_mesh(frieze, disc, mats["flame_gold"], Vector3.ZERO, Vector3(90.0, 0.0, 0.0), "SolarDisc")

	var wing := BoxMesh.new()
	wing.size = Vector3(1.45, 0.24, 0.08)
	_add_mesh(frieze, wing, mats["gold"], Vector3(-0.98, 0.04, -0.02), Vector3(0.0, 0.0, 6.0), "SunWingL")
	_add_mesh(frieze, wing, mats["gold"], Vector3(0.98, 0.04, -0.02), Vector3(0.0, 0.0, -6.0), "SunWingR")

	# Row of golden Uraeus cobra finials along the cornice edge facing the player.
	var uraeus_mesh := CapsuleMesh.new()
	uraeus_mesh.radius = 0.055
	uraeus_mesh.height = 0.28
	for u in range(-4, 5):
		if u == 0:
			continue
		_add_mesh(frieze, uraeus_mesh, mats["gold"], Vector3(float(u) * 0.58, 0.24, 0.04), Vector3.ZERO, "Uraeus_%d" % u)


func _build_lantern_braziers(mats: Dictionary) -> void:
	var lanterns := Node3D.new()
	lanterns.name = "LanternBraziers"
	visual_root.add_child(lanterns)

	var brazier_positions := [
		Vector3(-3.12, 1.18, -2.65),
		Vector3(3.12, 1.18, -2.65),
		Vector3(-3.12, 1.18, 2.65),
		Vector3(3.12, 1.18, 2.65),
		Vector3(0.0, 1.18, -6.45),
		Vector3(0.0, 1.18, 6.45),
	]

	var stand_mesh := CylinderMesh.new()
	stand_mesh.top_radius = 0.14
	stand_mesh.bottom_radius = 0.22
	stand_mesh.height = 0.45
	stand_mesh.radial_segments = 8

	var bowl_mesh := CylinderMesh.new()
	bowl_mesh.top_radius = 0.26
	bowl_mesh.bottom_radius = 0.12
	bowl_mesh.height = 0.18
	bowl_mesh.radial_segments = 10

	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.14
	flame_mesh.height = 0.34
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 4

	for i in range(brazier_positions.size()):
		var pos: Vector3 = brazier_positions[i]
		var brazier := Node3D.new()
		brazier.name = "Brazier_%d" % i
		brazier.position = pos
		lanterns.add_child(brazier)

		_add_mesh(brazier, stand_mesh, mats["gold"], Vector3(0.0, 0.22, 0.0), Vector3.ZERO, "Pedestal")
		_add_mesh(brazier, bowl_mesh, mats["lapis"], Vector3(0.0, 0.48, 0.0), Vector3.ZERO, "Bowl")

		var is_cyan := (i % 2 == 0)
		var f_mat: Material = mats["flame_core"] if is_cyan else mats["flame_gold"]
		var f_inst := _add_mesh(brazier, flame_mesh, f_mat, Vector3(0.0, 0.66, 0.0), Vector3.ZERO, "Flame")
		_flame_meshes.append(f_inst)

		# Shadow-free OmniLight3D on the 4 corner deck braziers for atmospheric lighting + high FPS.
		if i < 4:
			var light := OmniLight3D.new()
			light.name = "BrazierLight"
			light.position = Vector3(0.0, 0.88, 0.0)
			light.light_color = Color(0.32, 0.92, 1.0, 1.0) if is_cyan else Color(1.0, 0.8, 0.36, 1.0)
			light.light_energy = 1.65
			light.omni_range = 8.5
			light.omni_attenuation = 1.3
			light.shadow_enabled = false
			brazier.add_child(light)
			_flame_lights.append(light)
