extends RefCounted

## Transforms any of the 6 existing character prototypes (0..5) into their
## unmistakable "Old" variant:
##  - Keeps all 4 body parts (Torso, GiantThigh, BrokenShin, GiantFoot) because
##    Old uses a compact 3rd leg + ED Pills to grow.
##  - Applies the base Adult prototype first so each character keeps its identity.
##  - Attaches placeholder Old-Age visuals onto Torso/VisualSkin and
##    BrokenShin/VisualSkin (creating VisualSkin for index 0 so prototype swaps
##    always clean up cleanly).

const PROTO_1 = preload("res://scenes/player/prototypes/proto_1_marble_greek.gd")
const PROTO_2 = preload("res://scenes/player/prototypes/proto_2_veiny_olympian.gd")
const PROTO_3 = preload("res://scenes/player/prototypes/proto_3_spartan_pisa.gd")
const PROTO_4 = preload("res://scenes/player/prototypes/proto_4_surface_mesh_colossus.gd")
const PROTO_5 = preload("res://scenes/player/prototypes/proto_5_golden_demigod.gd")

const PROTOS := [null, PROTO_1, PROTO_2, PROTO_3, PROTO_4, PROTO_5]

const OLD_THEMES := [
	{
		"head_pos": Vector3(0.0, 0.54, 0.0),
		"face_z": -0.245,
		"shawl_color": Color(0.42, 0.36, 0.28, 1.0),
		"trim_color": Color(0.84, 0.86, 0.90, 1.0),
		"trim_metallic": 0.20,
		"shin_radius": 0.495,
	},
	{
		"head_pos": Vector3(0.0, 0.59, -0.02),
		"face_z": -0.235,
		"shawl_color": Color(0.76, 0.75, 0.72, 1.0),
		"trim_color": Color(0.86, 0.88, 0.92, 1.0),
		"trim_metallic": 0.45,
		"shin_radius": 0.515,
	},
	{
		"head_pos": Vector3(0.0, 0.62, -0.02),
		"face_z": -0.245,
		"shawl_color": Color(0.44, 0.24, 0.26, 1.0),
		"trim_color": Color(0.82, 0.84, 0.88, 1.0),
		"trim_metallic": 0.55,
		"shin_radius": 0.515,
	},
	{
		"head_pos": Vector3(0.0, 0.54, 0.0),
		"face_z": -0.255,
		"shawl_color": Color(0.52, 0.18, 0.18, 1.0),
		"trim_color": Color(0.85, 0.87, 0.90, 1.0),
		"trim_metallic": 0.75,
		"shin_radius": 0.515,
	},
	{
		"head_pos": Vector3(0.0, 0.58, -0.02),
		"face_z": -0.245,
		"shawl_color": Color(0.36, 0.44, 0.46, 1.0),
		"trim_color": Color(0.84, 0.86, 0.90, 1.0),
		"trim_metallic": 0.50,
		"shin_radius": 0.515,
	},
	{
		"head_pos": Vector3(0.0, 0.56, -0.01),
		"face_z": -0.245,
		"shawl_color": Color(0.86, 0.85, 0.82, 1.0),
		"trim_color": Color(0.95, 0.86, 0.56, 1.0),
		"trim_metallic": 0.88,
		"shin_radius": 0.515,
	},
]


static func apply_old_variant(player: Node3D, index: int) -> Dictionary:
	var clamped := clampi(index, 0, PROTOS.size() - 1)
	var torso: Node3D = player.get_node_or_null("Torso")
	var thigh: Node3D = player.get_node_or_null("GiantThigh")
	var shin: Node3D = player.get_node_or_null("BrokenShin")
	var foot: Node3D = player.get_node_or_null("GiantFoot")
	if not torso or not thigh or not shin or not foot:
		return {"name": "Error", "tagline": "Missing player body parts"}

	var parts: Array[Node3D] = [torso, thigh, shin, foot]

	# Clean up any previous VisualSkin immediately so there is no overlapping ghost frame.
	for part in parts:
		var old_skin := part.get_node_or_null("VisualSkin")
		if old_skin != null:
			part.remove_child(old_skin)
			old_skin.queue_free()

	var base_name := "0. Original Stubby"
	if clamped == 0:
		for part in parts:
			_set_default_meshes_visible(part, true)
	else:
		for part in parts:
			_set_default_meshes_visible(part, false)
		var proto_script: Variant = PROTOS[clamped]
		proto_script.apply_to_player(torso, thigh, shin, foot)
		base_name = str(proto_script.get_display_name())

	var theme: Dictionary = OLD_THEMES[clamped]
	var mats := _create_old_materials(theme)

	# Attach Old-Age head/face/shoulder visuals onto Torso/VisualSkin.
	var torso_skin := _get_or_create_visual_skin(torso)
	var old_torso_root := Node3D.new()
	old_torso_root.name = "OldAgeOverlay"
	torso_skin.add_child(old_torso_root)

	var head_root := Node3D.new()
	head_root.name = "OldHeadAttachments"
	head_root.position = theme["head_pos"]
	old_torso_root.add_child(head_root)

	var face_z: float = float(theme["face_z"])
	_build_balding_hair_halo(head_root, mats)
	_build_eyebrows_and_beard(head_root, face_z, mats)
	_build_gold_spectacles(head_root, face_z, mats)
	_build_weathered_shawl_collar(old_torso_root, clamped, mats)

	# Attach weathered golden-amber bandage & antique wood-cane trim onto BrokenShin.
	var shin_skin := _get_or_create_visual_skin(shin)
	var old_shin_root := Node3D.new()
	old_shin_root.name = "OldShinVeteranTrim"
	shin_skin.add_child(old_shin_root)
	_build_veteran_shin_trim(old_shin_root, float(theme["shin_radius"]), mats)

	return {
		"name": "Old " + base_name,
		"tagline": "Weathered legend — compact 3rd leg, pop ED Pills to grow!",
	}


static func _get_or_create_visual_skin(part: Node3D) -> Node3D:
	var existing: Node3D = part.get_node_or_null("VisualSkin")
	if existing != null:
		return existing
	var skin := Node3D.new()
	skin.name = "VisualSkin"
	part.add_child(skin)
	return skin


static func _set_default_meshes_visible(part: Node3D, is_vis: bool) -> void:
	for child in part.get_children():
		if child.name == "VisualSkin":
			continue
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = is_vis


static func _create_old_materials(theme: Dictionary) -> Dictionary:
	var silver_hair := StandardMaterial3D.new()
	silver_hair.albedo_color = Color(0.93, 0.94, 0.96, 1.0)
	silver_hair.roughness = 0.78
	silver_hair.metallic = 0.04

	var silver_shade := StandardMaterial3D.new()
	silver_shade.albedo_color = Color(0.80, 0.82, 0.86, 1.0)
	silver_shade.roughness = 0.84

	var gold_wire := StandardMaterial3D.new()
	gold_wire.albedo_color = Color(0.94, 0.76, 0.28, 1.0)
	gold_wire.metallic = 0.92
	gold_wire.roughness = 0.18

	var lens_glass := StandardMaterial3D.new()
	lens_glass.albedo_color = Color(0.84, 0.94, 1.0, 0.36)
	lens_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lens_glass.roughness = 0.08
	lens_glass.metallic = 0.15

	var shawl := StandardMaterial3D.new()
	shawl.albedo_color = theme["shawl_color"]
	shawl.roughness = 0.88
	shawl.metallic = 0.04

	var trim := StandardMaterial3D.new()
	trim.albedo_color = theme["trim_color"]
	trim.metallic = float(theme["trim_metallic"])
	trim.roughness = 0.36

	var amber_bandage := StandardMaterial3D.new()
	amber_bandage.albedo_color = Color(0.84, 0.62, 0.24, 1.0)
	amber_bandage.roughness = 0.86
	amber_bandage.metallic = 0.06

	var antique_wood := StandardMaterial3D.new()
	antique_wood.albedo_color = Color(0.36, 0.21, 0.10, 1.0)
	antique_wood.roughness = 0.58
	antique_wood.metallic = 0.08

	var antique_brass := StandardMaterial3D.new()
	antique_brass.albedo_color = Color(0.80, 0.60, 0.22, 1.0)
	antique_brass.metallic = 0.85
	antique_brass.roughness = 0.28

	return {
		"hair": silver_hair,
		"hair_shade": silver_shade,
		"gold_wire": gold_wire,
		"lens": lens_glass,
		"shawl": shawl,
		"trim": trim,
		"amber_bandage": amber_bandage,
		"antique_wood": antique_wood,
		"antique_brass": antique_brass,
	}


static func _build_balding_hair_halo(head_root: Node3D, mats: Dictionary) -> void:
	var hair_mat: Material = mats["hair"]
	var shade_mat: Material = mats["hair_shade"]

	# Balding horseshoe halo of fluffy silver-white hair around the sides & back
	var tuft_sphere := SphereMesh.new()
	tuft_sphere.radius = 0.062
	tuft_sphere.height = 0.095
	for i in range(9):
		var t := float(i) / 8.0
		# Wrap from left temple (-110 deg) around the back (+180 deg) to right temple (+110 deg)
		var angle := lerpf(-1.85, 1.85, t)
		var hx := sin(angle) * 0.235
		var hz := cos(angle) * 0.235 + 0.02
		var hy := 0.075 + cos(angle * 2.0) * 0.018
		var mat := hair_mat if (i % 2 == 0) else shade_mat
		_add_mesh(head_root, tuft_sphere, mat, Vector3(hx, hy, hz), Vector3(0.0, 0.0, 0.0), "BaldingHaloTuft_%d" % i)

	# Wispy stray silver-white tufts on top of the balding crown
	var wisp := CapsuleMesh.new()
	wisp.radius = 0.014
	wisp.height = 0.13
	_add_mesh(head_root, wisp, hair_mat, Vector3(-0.04, 0.255, -0.02), Vector3(14.0, 0.0, -32.0), "CrownWispL")
	_add_mesh(head_root, wisp, hair_mat, Vector3(0.02, 0.265, -0.04), Vector3(20.0, 0.0, 24.0), "CrownWispC")
	_add_mesh(head_root, wisp, shade_mat, Vector3(0.07, 0.245, 0.02), Vector3(-12.0, 0.0, -40.0), "CrownWispR")


static func _build_eyebrows_and_beard(head_root: Node3D, face_z: float, mats: Dictionary) -> void:
	var hair_mat: Material = mats["hair"]
	var shade_mat: Material = mats["hair_shade"]

	# Bushy silver-white eyebrows
	var brow := CapsuleMesh.new()
	brow.radius = 0.026
	brow.height = 0.105
	for side in [-1.0, 1.0]:
		_add_mesh(
			head_root,
			brow,
			hair_mat,
			Vector3(side * 0.088, 0.105, face_z - 0.005),
			Vector3(0.0, side * 14.0, side * 78.0),
			"OldBushyBrow"
		)

	# Handlebar white mustache
	var stache := CapsuleMesh.new()
	stache.radius = 0.032
	stache.height = 0.135
	for side in [-1.0, 1.0]:
		_add_mesh(
			head_root,
			stache,
			hair_mat,
			Vector3(side * 0.068, -0.068, face_z - 0.015),
			Vector3(10.0, side * 18.0, side * 66.0),
			"OldMustache"
		)

	# Full sculpted white wizard/elder beard cascading down the chin
	var beard_upper := SphereMesh.new()
	beard_upper.radius = 0.125
	beard_upper.height = 0.22
	_add_mesh(head_root, beard_upper, hair_mat, Vector3(0.0, -0.155, face_z + 0.045), Vector3(14.0, 0.0, 0.0), "OldBeardMain")

	var beard_side := SphereMesh.new()
	beard_side.radius = 0.082
	beard_side.height = 0.16
	for side in [-1.0, 1.0]:
		_add_mesh(
			head_root,
			beard_side,
			shade_mat,
			Vector3(side * 0.095, -0.115, face_z + 0.065),
			Vector3(8.0, side * 18.0, side * -12.0),
			"OldBeardSide"
		)

	var beard_tip := CylinderMesh.new()
	beard_tip.top_radius = 0.095
	beard_tip.bottom_radius = 0.028
	beard_tip.height = 0.20
	_add_mesh(head_root, beard_tip, hair_mat, Vector3(0.0, -0.285, face_z + 0.028), Vector3(-12.0, 0.0, 0.0), "OldBeardTip")


static func _build_gold_spectacles(head_root: Node3D, face_z: float, mats: Dictionary) -> void:
	var gold_mat: Material = mats["gold_wire"]
	var lens_mat: Material = mats["lens"]

	var spec_y := 0.045
	var spec_z := face_z - 0.025

	# Round gold-rimmed wire spectacle frames + translucent lenses
	var rim := TorusMesh.new()
	rim.inner_radius = 0.052
	rim.outer_radius = 0.064
	rim.rings = 16
	rim.ring_segments = 8

	var lens := CylinderMesh.new()
	lens.top_radius = 0.054
	lens.bottom_radius = 0.054
	lens.height = 0.008

	var temple := CylinderMesh.new()
	temple.top_radius = 0.008
	temple.bottom_radius = 0.008
	temple.height = 0.22

	for side in [-1.0, 1.0]:
		_add_mesh(head_root, rim, gold_mat, Vector3(side * 0.088, spec_y, spec_z), Vector3(90.0, 0.0, 0.0), "SpecRim")
		_add_mesh(head_root, lens, lens_mat, Vector3(side * 0.088, spec_y, spec_z), Vector3(90.0, 0.0, 0.0), "SpecLens")
		_add_mesh(
			head_root,
			temple,
			gold_mat,
			Vector3(side * 0.155, spec_y + 0.006, spec_z + 0.105),
			Vector3(90.0, side * 12.0, 0.0),
			"SpecTemple"
		)

	# Nose bridge wire
	var bridge := CylinderMesh.new()
	bridge.top_radius = 0.009
	bridge.bottom_radius = 0.009
	bridge.height = 0.065
	_add_mesh(head_root, bridge, gold_mat, Vector3(0.0, spec_y + 0.01, spec_z), Vector3(0.0, 0.0, 90.0), "SpecBridge")


static func _build_weathered_shawl_collar(torso_root: Node3D, proto_index: int, mats: Dictionary) -> void:
	var shawl_mat: Material = mats["shawl"]
	var trim_mat: Material = mats["trim"]

	# Weathered shawl / cardigan collar hugging the upper chest & shoulders
	var collar := TorusMesh.new()
	collar.inner_radius = 0.21
	collar.outer_radius = 0.34
	collar.rings = 20
	collar.ring_segments = 10
	_add_mesh(torso_root, collar, shawl_mat, Vector3(0.0, 0.30, 0.01), Vector3(12.0, 0.0, 0.0), "WeatheredShawlCollar")

	# Silver/themed shoulder trim epaulette bands
	var trim_ring := TorusMesh.new()
	trim_ring.inner_radius = 0.23
	trim_ring.outer_radius = 0.265
	trim_ring.rings = 18
	trim_ring.ring_segments = 8
	_add_mesh(torso_root, trim_ring, trim_mat, Vector3(0.0, 0.335, 0.0), Vector3(12.0, 0.0, 0.0), "SilverCollarTrim")

	# Front shawl lapels / cardigan drape tabs
	var lapel := BoxMesh.new()
	lapel.size = Vector3(0.11, 0.22, 0.055)
	for side in [-1.0, 1.0]:
		_add_mesh(
			torso_root,
			lapel,
			shawl_mat,
			Vector3(side * 0.145, 0.16, -0.255),
			Vector3(-10.0, side * 16.0, side * -14.0),
			"ShawlLapel"
		)

	# Small antique clasp button at the center throat (subtle model-themed detail)
	var clasp := CylinderMesh.new()
	clasp.top_radius = 0.044 if proto_index >= 3 else 0.036
	clasp.bottom_radius = 0.044 if proto_index >= 3 else 0.036
	clasp.height = 0.025
	_add_mesh(torso_root, clasp, trim_mat, Vector3(0.0, 0.24, -0.28), Vector3(78.0, 0.0, 0.0), "ShawlClasp")


static func _build_veteran_shin_trim(shin_root: Node3D, radius: float, mats: Dictionary) -> void:
	var amber_mat: Material = mats["amber_bandage"]
	var wood_mat: Material = mats["antique_wood"]
	var brass_mat: Material = mats["antique_brass"]

	# Weathered golden-amber bandage wraps around the upper and lower BrokenShin
	var wrap := CylinderMesh.new()
	wrap.top_radius = radius
	wrap.bottom_radius = radius
	wrap.height = 0.16
	_add_mesh(shin_root, wrap, amber_mat, Vector3(0.0, 0.34, 0.0), Vector3(0.0, 0.0, 4.0), "AmberBandageUpper")
	_add_mesh(shin_root, wrap, amber_mat, Vector3(0.0, -0.34, 0.0), Vector3(0.0, 0.0, -4.0), "AmberBandageLower")

	# Antique wood-cane trim ring in the middle of the shin with brass ferrules
	var wood_ring := TorusMesh.new()
	wood_ring.inner_radius = radius - 0.035
	wood_ring.outer_radius = radius + 0.048
	wood_ring.rings = 22
	wood_ring.ring_segments = 10
	_add_mesh(shin_root, wood_ring, wood_mat, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, "AntiqueCaneTrimRing")

	var brass_band := TorusMesh.new()
	brass_band.inner_radius = radius - 0.015
	brass_band.outer_radius = radius + 0.032
	brass_band.rings = 22
	brass_band.ring_segments = 8
	_add_mesh(shin_root, brass_band, brass_mat, Vector3(0.0, 0.085, 0.0), Vector3.ZERO, "CaneBrassFerruleTop")
	_add_mesh(shin_root, brass_band, brass_mat, Vector3(0.0, -0.085, 0.0), Vector3.ZERO, "CaneBrassFerruleBot")

	# Mini strapped antique wooden walking-cane splint along the side of BrokenShin
	var cane_shaft := CylinderMesh.new()
	cane_shaft.top_radius = 0.042
	cane_shaft.bottom_radius = 0.036
	cane_shaft.height = 1.18
	_add_mesh(shin_root, cane_shaft, wood_mat, Vector3(-radius - 0.02, 0.0, 0.0), Vector3.ZERO, "AntiqueCaneSplint")

	var cane_hook := TorusMesh.new()
	cane_hook.inner_radius = 0.055
	cane_hook.outer_radius = 0.095
	cane_hook.rings = 14
	cane_hook.ring_segments = 8
	_add_mesh(shin_root, cane_hook, brass_mat, Vector3(-radius - 0.05, 0.60, 0.0), Vector3(0.0, 90.0, 0.0), "AntiqueCaneHook")


static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi
