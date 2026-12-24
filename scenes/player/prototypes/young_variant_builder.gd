extends RefCounted

## Transforms any of the 6 existing character prototypes (0..5) into their
## unmistakable "Young" variant:
##  - Removes the giant broken third leg completely (visuals hidden, physics disabled)
##  - Scales & softens the torso into compact youthful proportions (hides beards/veins)
##  - Adds character-matched youthful headgear/accents + animated limb pivots for
##    the Young walk-and-crawl controller.

const YOUNG_PROFILES := [
	{
		"name": "0. Young Stubby",
		"tagline": "Starter Kid Sisyphus — oversized orange tee, spiky hair, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.95, 0.78, 0.64, 1.0),
		"tunic": Color(0.96, 0.44, 0.14, 1.0),
		"accent": Color(0.28, 0.18, 0.10, 1.0),
		"metallic": 0.02,
		"roughness": 0.72,
		"prop": "cap_tuft",
	},
	{
		"name": "1. Young Marble Greek",
		"tagline": "Cherubic young white-marble Greek boy with olive-twig circlet, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.96, 0.94, 0.90, 1.0),
		"tunic": Color(0.92, 0.90, 0.85, 1.0),
		"accent": Color(0.45, 0.72, 0.30, 1.0),
		"metallic": 0.06,
		"roughness": 0.30,
		"prop": "olive_circlet",
	},
	{
		"name": "2. Young Olympian",
		"tagline": "Smooth-skinned young athlete with crimson headband, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.90, 0.68, 0.52, 1.0),
		"tunic": Color(0.95, 0.92, 0.86, 1.0),
		"accent": Color(0.84, 0.16, 0.18, 1.0),
		"metallic": 0.05,
		"roughness": 0.55,
		"prop": "headband",
	},
	{
		"name": "3. Young Spartan",
		"tagline": "Little Spartan trainee with oversized tilted bronze helmet & mini cape, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.89, 0.66, 0.50, 1.0),
		"tunic": Color(0.76, 0.14, 0.12, 1.0),
		"accent": Color(0.85, 0.62, 0.24, 1.0),
		"metallic": 0.75,
		"roughness": 0.30,
		"prop": "mini_spartan_helm",
	},
	{
		"name": "4. Young Colossus",
		"tagline": "Compact youthful terracotta apprentice with bright scarf, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.86, 0.60, 0.44, 1.0),
		"tunic": Color(0.24, 0.52, 0.76, 1.0),
		"accent": Color(0.95, 0.78, 0.28, 1.0),
		"metallic": 0.12,
		"roughness": 0.48,
		"prop": "bandana",
	},
	{
		"name": "5. Young Golden Demigod",
		"tagline": "Gleaming little golden cherub demigod with glowing mini halo, no 3rd leg (Walk & Crawl)",
		"skin": Color(0.98, 0.82, 0.34, 1.0),
		"tunic": Color(1.0, 0.96, 0.86, 1.0),
		"accent": Color(1.0, 0.90, 0.40, 1.0),
		"metallic": 0.88,
		"roughness": 0.18,
		"prop": "mini_halo",
	},
]


static func apply_young_variant(player: Node3D, proto_index: int) -> Dictionary:
	var idx := clampi(proto_index, 0, YOUNG_PROFILES.size() - 1)
	var profile: Dictionary = YOUNG_PROFILES[idx]

	var torso: Node3D = player.get_node_or_null("Torso")
	var thigh: Node3D = player.get_node_or_null("GiantThigh")
	var shin: Node3D = player.get_node_or_null("BrokenShin")
	var foot: Node3D = player.get_node_or_null("GiantFoot")
	if torso == null:
		return {"name": str(profile["name"]), "tagline": str(profile["tagline"])}

	# 1. Remove ALL third-leg visuals completely on GiantThigh, BrokenShin, GiantFoot.
	var leg_parts: Array[Node3D] = [thigh, shin, foot]
	for leg_part in leg_parts:
		if leg_part == null:
			continue
		var old_leg_skin: Node = leg_part.get_node_or_null("VisualSkin")
		if old_leg_skin != null:
			leg_part.remove_child(old_leg_skin)
			old_leg_skin.queue_free()
		for child in leg_part.get_children():
			if child is MeshInstance3D:
				(child as MeshInstance3D).visible = false

	# 2. Clear any previous VisualSkin on Torso and hide default adult Torso meshes.
	var old_torso_skin := torso.get_node_or_null("VisualSkin")
	if old_torso_skin != null:
		torso.remove_child(old_torso_skin)
		old_torso_skin.queue_free()
	for child in torso.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false

	# 3. Build the clean, adorable, animated Young character rig inside Torso/VisualSkin.
	var skin_root := Node3D.new()
	skin_root.name = "VisualSkin"
	torso.add_child(skin_root)

	var anim_root := Node3D.new()
	anim_root.name = "YoungAnimRoot"
	# Exact vertical alignment so compact young shoes (-0.625) rest flush with Torso collider bottom (-0.65).
	anim_root.position = Vector3(0.0, -0.025, 0.0)
	skin_root.add_child(anim_root)

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = profile["skin"]
	skin_mat.metallic = float(profile["metallic"]) * 0.65
	skin_mat.roughness = float(profile["roughness"])

	var tunic_mat := StandardMaterial3D.new()
	tunic_mat.albedo_color = profile["tunic"]
	tunic_mat.roughness = 0.78

	var accent_mat := StandardMaterial3D.new()
	accent_mat.albedo_color = profile["accent"]
	accent_mat.metallic = float(profile["metallic"])
	accent_mat.roughness = maxf(0.16, float(profile["roughness"]) * 0.7)
	if idx == 5:
		accent_mat.emission_enabled = true
		accent_mat.emission = Color(1.0, 0.86, 0.30, 1.0)
		accent_mat.emission_energy_multiplier = 1.6

	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color(0.98, 0.98, 0.98, 1.0)
	eye_white.roughness = 0.2

	var pupil_mat := StandardMaterial3D.new()
	pupil_mat.albedo_color = Color(0.08, 0.08, 0.12, 1.0)
	pupil_mat.roughness = 0.15

	var cheek_mat := StandardMaterial3D.new()
	cheek_mat.albedo_color = Color(0.96, 0.56, 0.56, 1.0)
	cheek_mat.roughness = 0.85

	# Compact youthful torso & tunic
	var body_cap := CapsuleMesh.new()
	body_cap.radius = 0.24
	body_cap.height = 0.58
	_add_mesh(anim_root, body_cap, tunic_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, "YoungTorso")

	var belt := CylinderMesh.new()
	belt.top_radius = 0.248
	belt.bottom_radius = 0.252
	belt.height = 0.07
	_add_mesh(anim_root, belt, accent_mat, Vector3(0.0, -0.10, 0.0), Vector3.ZERO, "YoungBelt")

	# Oversized expressive kid head
	var head_pivot := Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0.0, 0.44, 0.0)
	anim_root.add_child(head_pivot)

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.50
	_add_mesh(head_pivot, head_mesh, skin_mat, Vector3.ZERO, Vector3.ZERO, "YoungHead")

	# Big bright eyes + rosy cheeks (facing -Z forward to match player forward direction)
	var ew_mesh := SphereMesh.new()
	ew_mesh.radius = 0.056
	ew_mesh.height = 0.112
	var ep_mesh := SphereMesh.new()
	ep_mesh.radius = 0.030
	ep_mesh.height = 0.060
	var ch_mesh := SphereMesh.new()
	ch_mesh.radius = 0.038
	ch_mesh.height = 0.055
	for side in [-1.0, 1.0]:
		_add_mesh(head_pivot, ew_mesh, eye_white, Vector3(side * 0.088, 0.03, -0.205), Vector3.ZERO, "EyeWhite")
		_add_mesh(head_pivot, ep_mesh, pupil_mat, Vector3(side * 0.088, 0.03, -0.242), Vector3.ZERO, "EyePupil")
		if idx == 0 or idx == 2 or idx == 3 or idx == 4:
			_add_mesh(head_pivot, ch_mesh, cheek_mat, Vector3(side * 0.145, -0.04, -0.185), Vector3.ZERO, "RosyCheek")

	# Character-specific youthful headgear / accessory
	_add_young_head_prop(head_pivot, anim_root, str(profile["prop"]), accent_mat, tunic_mat)

	# Animated Left & Right Arms (for walking swing and hands-and-knees hill crawling!)
	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.075
	arm_mesh.height = 0.36
	var hand_mesh := SphereMesh.new()
	hand_mesh.radius = 0.072
	hand_mesh.height = 0.14
	for side_info in [{"name": "LeftArmPivot", "x": -0.28}, {"name": "RightArmPivot", "x": 0.28}]:
		var arm_pivot := Node3D.new()
		arm_pivot.name = str(side_info["name"])
		arm_pivot.position = Vector3(float(side_info["x"]), 0.18, 0.0)
		anim_root.add_child(arm_pivot)
		_add_mesh(arm_pivot, arm_mesh, skin_mat, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, "ArmMesh")
		_add_mesh(arm_pivot, hand_mesh, skin_mat, Vector3(0.0, -0.32, 0.0), Vector3.ZERO, "HandMesh")

	# Animated Left & Right Normal Legs (NO 3rd leg!)
	var leg_mesh := CapsuleMesh.new()
	leg_mesh.radius = 0.085
	leg_mesh.height = 0.38
	var shoe_mesh := BoxMesh.new()
	shoe_mesh.size = Vector3(0.15, 0.09, 0.24)
	for leg_info in [{"name": "LeftLegPivot", "x": -0.13}, {"name": "RightLegPivot", "x": 0.13}]:
		var leg_pivot := Node3D.new()
		leg_pivot.name = str(leg_info["name"])
		leg_pivot.position = Vector3(float(leg_info["x"]), -0.22, 0.0)
		anim_root.add_child(leg_pivot)
		_add_mesh(leg_pivot, leg_mesh, skin_mat, Vector3(0.0, -0.16, 0.0), Vector3.ZERO, "LegMesh")
		_add_mesh(leg_pivot, shoe_mesh, accent_mat, Vector3(0.0, -0.36, -0.04), Vector3.ZERO, "ShoeMesh")

	return {
		"name": str(profile["name"]),
		"tagline": str(profile["tagline"]),
	}


static func _add_young_head_prop(head_pivot: Node3D, anim_root: Node3D, prop_type: String, accent_mat: Material, tunic_mat: Material) -> void:
	match prop_type:
		"cap_tuft":
			var tuft := CylinderMesh.new()
			tuft.top_radius = 0.008
			tuft.bottom_radius = 0.06
			tuft.height = 0.15
			_add_mesh(head_pivot, tuft, accent_mat, Vector3(0.0, 0.26, -0.02), Vector3(-18, 0, 8), "HairTuft1")
			_add_mesh(head_pivot, tuft, accent_mat, Vector3(-0.07, 0.24, 0.02), Vector3(-10, 0, 28), "HairTuft2")
			_add_mesh(head_pivot, tuft, accent_mat, Vector3(0.07, 0.24, 0.02), Vector3(-10, 0, -24), "HairTuft3")
		"olive_circlet":
			var ring := TorusMesh.new()
			ring.inner_radius = 0.20
			ring.outer_radius = 0.245
			_add_mesh(head_pivot, ring, accent_mat, Vector3(0.0, 0.13, 0.0), Vector3(12, 0, 0), "OliveCirclet")
		"headband":
			var band := CylinderMesh.new()
			band.top_radius = 0.252
			band.bottom_radius = 0.256
			band.height = 0.065
			_add_mesh(head_pivot, band, accent_mat, Vector3(0.0, 0.10, 0.0), Vector3(8, 0, 0), "Headband")
			var tail := BoxMesh.new()
			tail.size = Vector3(0.06, 0.16, 0.02)
			_add_mesh(head_pivot, tail, accent_mat, Vector3(0.05, 0.06, 0.26), Vector3(24, 0, -18), "BandTail")
		"mini_spartan_helm":
			var dome := SphereMesh.new()
			dome.radius = 0.275
			dome.height = 0.34
			_add_mesh(head_pivot, dome, accent_mat, Vector3(0.0, 0.10, 0.01), Vector3(-8, 0, 6), "HelmDome")
			var crest := BoxMesh.new()
			crest.size = Vector3(0.07, 0.16, 0.36)
			_add_mesh(head_pivot, crest, tunic_mat, Vector3(0.0, 0.30, 0.02), Vector3(-6, 0, 6), "HelmCrest")
			var cape := BoxMesh.new()
			cape.size = Vector3(0.36, 0.42, 0.03)
			_add_mesh(anim_root, cape, tunic_mat, Vector3(0.0, 0.02, 0.24), Vector3(16, 0, 0), "MiniCape")
		"bandana":
			var band2 := TorusMesh.new()
			band2.inner_radius = 0.21
			band2.outer_radius = 0.258
			_add_mesh(head_pivot, band2, accent_mat, Vector3(0.0, 0.12, 0.0), Vector3(10, 0, 0), "Bandana")
		"mini_halo":
			var halo := TorusMesh.new()
			halo.inner_radius = 0.16
			halo.outer_radius = 0.205
			_add_mesh(head_pivot, halo, accent_mat, Vector3(0.0, 0.34, 0.0), Vector3(0, 0, 0), "MiniHalo")


static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi
