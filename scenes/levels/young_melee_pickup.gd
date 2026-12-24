extends Node3D

## Glowing spinning 3D Melee Weapon pickup on a plinth for Young maps.
## Supports 5 distinct Young melee weapons with unique 3D models & per-weapon stats:
##  - "slap_stick"  : Slap Stick (wooden slugger bat)
##  - "oak_mallet"  : Oak Mallet (heavy 1-hit KO hammer)
##  - "toy_katana"  : Toy Katana (fast sleek bamboo blade)
##  - "frying_pan"  : Golden Pan (iconic slapstick 1-hit KO frying pan)
##  - "vine_staff"  : Thorny Vine Staff (long-reach curved leafy branch)

const WEAPONS: Dictionary = {
	"slap_stick": {
		"id": "slap_stick",
		"name": "SLAP STICK",
		"tag": "[LMB] CLASSIC BONK!",
		"damage": 1,
		"knockback": 24.0,
		"reach": 3.6,
		"cooldown": 0.40,
		"swing_duration": 0.28,
		"glow_color": Color(1.0, 0.82, 0.24),
	},
	"oak_mallet": {
		"id": "oak_mallet",
		"name": "OAK MALLET",
		"tag": "[LMB] HEAVY SMASH! (1-HIT)",
		"damage": 2,
		"knockback": 38.0,
		"reach": 3.8,
		"cooldown": 0.65,
		"swing_duration": 0.36,
		"glow_color": Color(0.96, 0.56, 0.20),
	},
	"toy_katana": {
		"id": "toy_katana",
		"name": "TOY KATANA",
		"tag": "[LMB] FAST SLASH!",
		"damage": 1,
		"knockback": 20.0,
		"reach": 4.1,
		"cooldown": 0.24,
		"swing_duration": 0.19,
		"glow_color": Color(0.45, 0.92, 1.0),
	},
	"frying_pan": {
		"id": "frying_pan",
		"name": "GOLDEN PAN",
		"tag": "[LMB] HUGE BONK! (1-HIT)",
		"damage": 2,
		"knockback": 42.0,
		"reach": 3.5,
		"cooldown": 0.54,
		"swing_duration": 0.32,
		"glow_color": Color(1.0, 0.88, 0.22),
	},
	"vine_staff": {
		"id": "vine_staff",
		"name": "THORNY VINE STAFF",
		"tag": "[LMB] LONG REACH!",
		"damage": 1,
		"knockback": 28.0,
		"reach": 4.7,
		"cooldown": 0.36,
		"swing_duration": 0.28,
		"glow_color": Color(0.32, 0.96, 0.44),
	},
}

@export var weapon_id: String = "slap_stick"
@export var weapon_name: String = "SLAP STICK"
@export var pickup_radius: float = 2.4
@export var respawn_delay: float = 10.0

var _player: Node3D = null
var _weapon_pivot: Node3D = null
var _glow_ring: MeshInstance3D = null
var _label: Label3D = null
var _anim_time: float = 0.0
var _respawn_timer: float = 0.0
var _is_available: bool = true


static func get_weapon_spec(raw_weapon_id: String) -> Dictionary:
	var key := raw_weapon_id.strip_edges().to_lower()
	if WEAPONS.has(key):
		return (WEAPONS[key] as Dictionary).duplicate()
	# Match by display name or common alias as a graceful fallback.
	for wid in WEAPONS.keys():
		var spec: Dictionary = WEAPONS[wid]
		if str(spec.get("name", "")).to_lower() == key:
			return spec.duplicate()
	if key.contains("mallet") or key.contains("hammer"):
		return (WEAPONS["oak_mallet"] as Dictionary).duplicate()
	if key.contains("katana") or key.contains("sword") or key.contains("blade"):
		return (WEAPONS["toy_katana"] as Dictionary).duplicate()
	if key.contains("pan") or key.contains("skillet"):
		return (WEAPONS["frying_pan"] as Dictionary).duplicate()
	if key.contains("vine") or key.contains("branch") or key.contains("staff"):
		return (WEAPONS["vine_staff"] as Dictionary).duplicate()
	return (WEAPONS["slap_stick"] as Dictionary).duplicate()


static func spawn_pickup(parent: Node3D, pos: Vector3, p_weapon_id: String = "slap_stick", player: Node3D = null) -> Node3D:
	var script_res := ResourceLoader.load("res://scenes/levels/young_melee_pickup.gd") as GDScript
	var pickup: Node3D = script_res.new()
	var spec := get_weapon_spec(p_weapon_id)
	pickup.name = "YoungMeleePickup_%s" % str(spec["id"])
	if is_instance_valid(parent):
		parent.add_child(pickup)
	pickup.setup(pos, str(spec["id"]))
	if is_instance_valid(player):
		pickup.set_player(player)
	return pickup


static func build_weapon_mesh(p_weapon_id: String) -> Node3D:
	## Builds the distinct 3D weapon mesh oriented with the grip at y = 0.0
	## and the striking business end extending upward along +Y.
	var spec := get_weapon_spec(p_weapon_id)
	var wid := str(spec["id"])
	var root := Node3D.new()
	root.name = "WeaponMesh_%s" % wid

	match wid:
		"oak_mallet":
			_build_oak_mallet(root)
		"toy_katana":
			_build_toy_katana(root)
		"frying_pan":
			_build_frying_pan(root)
		"vine_staff":
			_build_vine_staff(root)
		_:
			_build_slap_stick(root)
	return root


static func _make_mat(col: Color, rough: float = 0.5, metal: float = 0.05, emit_col: Color = Color.BLACK, emit_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit_col
		m.emission_energy_multiplier = emit_energy
	return m


static func _build_slap_stick(root: Node3D) -> void:
	var wood_mat := _make_mat(Color(0.70, 0.45, 0.20), 0.52, 0.05, Color(0.36, 0.20, 0.06), 0.20)
	var grip_mat := _make_mat(Color(0.15, 0.14, 0.18), 0.85, 0.04)
	var gold_mat := _make_mat(Color(0.98, 0.80, 0.24), 0.24, 0.85, Color(1.0, 0.82, 0.22), 0.65)

	# Pommel knob
	var knob_mesh := SphereMesh.new()
	knob_mesh.radius = 0.062
	knob_mesh.height = 0.124
	knob_mesh.radial_segments = 10
	knob_mesh.rings = 6
	var knob_mi := MeshInstance3D.new()
	knob_mi.mesh = knob_mesh
	knob_mi.material_override = gold_mat
	knob_mi.position = Vector3(0.0, -0.12, 0.0)
	root.add_child(knob_mi)

	# Taped handle grip
	var grip_mesh := CylinderMesh.new()
	grip_mesh.top_radius = 0.046
	grip_mesh.bottom_radius = 0.042
	grip_mesh.height = 0.34
	grip_mesh.radial_segments = 12
	var grip_mi := MeshInstance3D.new()
	grip_mi.mesh = grip_mesh
	grip_mi.material_override = grip_mat
	grip_mi.position = Vector3(0.0, 0.08, 0.0)
	root.add_child(grip_mi)

	# Tapered wooden slugger barrel
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.105
	barrel_mesh.bottom_radius = 0.050
	barrel_mesh.height = 0.88
	barrel_mesh.radial_segments = 14
	var barrel_mi := MeshInstance3D.new()
	barrel_mi.mesh = barrel_mesh
	barrel_mi.material_override = wood_mat
	barrel_mi.position = Vector3(0.0, 0.68, 0.0)
	root.add_child(barrel_mi)

	# Rounded barrel cap
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.105
	cap_mesh.height = 0.21
	cap_mesh.radial_segments = 14
	cap_mesh.rings = 8
	var cap_mi := MeshInstance3D.new()
	cap_mi.mesh = cap_mesh
	cap_mi.material_override = wood_mat
	cap_mi.position = Vector3(0.0, 1.12, 0.0)
	root.add_child(cap_mi)

	# Golden sweet-spot band
	var band_mesh := TorusMesh.new()
	band_mesh.inner_radius = 0.088
	band_mesh.outer_radius = 0.120
	band_mesh.rings = 16
	band_mesh.ring_segments = 8
	var band_mi := MeshInstance3D.new()
	band_mi.mesh = band_mesh
	band_mi.material_override = gold_mat
	band_mi.position = Vector3(0.0, 0.92, 0.0)
	root.add_child(band_mi)


static func _build_oak_mallet(root: Node3D) -> void:
	var oak_mat := _make_mat(Color(0.46, 0.28, 0.14), 0.72, 0.04)
	var oak_dark := _make_mat(Color(0.32, 0.18, 0.09), 0.78, 0.04)
	var leather_mat := _make_mat(Color(0.24, 0.12, 0.08), 0.85, 0.02)
	var iron_mat := _make_mat(Color(0.30, 0.32, 0.36), 0.34, 0.82)
	var brass_mat := _make_mat(Color(0.95, 0.74, 0.24), 0.28, 0.78, Color(0.95, 0.68, 0.16), 0.35)

	# Heavy stout wooden shaft
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.058
	shaft.bottom_radius = 0.052
	shaft.height = 1.16
	shaft.radial_segments = 12
	var shaft_mi := MeshInstance3D.new()
	shaft_mi.mesh = shaft
	shaft_mi.material_override = oak_dark
	shaft_mi.position = Vector3(0.0, 0.46, 0.0)
	root.add_child(shaft_mi)

	# Wrapped leather grip
	var grip := CylinderMesh.new()
	grip.top_radius = 0.064
	grip.bottom_radius = 0.062
	grip.height = 0.34
	grip.radial_segments = 12
	var grip_mi := MeshInstance3D.new()
	grip_mi.mesh = grip
	grip_mi.material_override = leather_mat
	grip_mi.position = Vector3(0.0, 0.06, 0.0)
	root.add_child(grip_mi)

	# Chunky horizontal oak mallet drum head
	var head := CylinderMesh.new()
	head.top_radius = 0.23
	head.bottom_radius = 0.23
	head.height = 0.72
	head.radial_segments = 16
	var head_mi := MeshInstance3D.new()
	head_mi.mesh = head
	head_mi.material_override = oak_mat
	head_mi.position = Vector3(0.0, 1.02, 0.0)
	head_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	root.add_child(head_mi)

	# Twin forged iron end-bands + striking faces
	var band := TorusMesh.new()
	band.inner_radius = 0.205
	band.outer_radius = 0.252
	band.rings = 18
	band.ring_segments = 10
	for sx: float in [-0.26, 0.26]:
		var b_mi := MeshInstance3D.new()
		b_mi.mesh = band
		b_mi.material_override = iron_mat
		b_mi.position = Vector3(sx, 1.02, 0.0)
		b_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		root.add_child(b_mi)

	# Brass top cap & pommel
	var cap := CylinderMesh.new()
	cap.top_radius = 0.075
	cap.bottom_radius = 0.075
	cap.height = 0.08
	cap.radial_segments = 12
	var cap_mi := MeshInstance3D.new()
	cap_mi.mesh = cap
	cap_mi.material_override = brass_mat
	cap_mi.position = Vector3(0.0, 1.26, 0.0)
	root.add_child(cap_mi)

	var pommel_mi := MeshInstance3D.new()
	pommel_mi.mesh = cap
	pommel_mi.material_override = brass_mat
	pommel_mi.position = Vector3(0.0, -0.14, 0.0)
	root.add_child(pommel_mi)


static func _build_toy_katana(root: Node3D) -> void:
	var bamboo_mat := _make_mat(Color(0.84, 0.74, 0.44), 0.36, 0.08, Color(0.55, 0.46, 0.22), 0.15)
	var edge_mat := _make_mat(Color(0.95, 0.94, 0.88), 0.20, 0.28, Color(0.65, 0.88, 1.0), 0.28)
	var wrap_mat := _make_mat(Color(0.76, 0.12, 0.16), 0.72, 0.05)
	var gold_mat := _make_mat(Color(1.0, 0.82, 0.20), 0.20, 0.88, Color(1.0, 0.80, 0.18), 0.60)

	# Crimson wrapped tsuka handle
	var handle := CylinderMesh.new()
	handle.top_radius = 0.040
	handle.bottom_radius = 0.038
	handle.height = 0.36
	handle.radial_segments = 10
	var handle_mi := MeshInstance3D.new()
	handle_mi.mesh = handle
	handle_mi.material_override = wrap_mat
	handle_mi.position = Vector3(0.0, 0.04, 0.0)
	root.add_child(handle_mi)

	# Gold pommel cap
	var pommel := CylinderMesh.new()
	pommel.top_radius = 0.046
	pommel.bottom_radius = 0.044
	pommel.height = 0.06
	pommel.radial_segments = 10
	var pommel_mi := MeshInstance3D.new()
	pommel_mi.mesh = pommel
	pommel_mi.material_override = gold_mat
	pommel_mi.position = Vector3(0.0, -0.15, 0.0)
	root.add_child(pommel_mi)

	# Ornate golden disc tsuba guard
	var guard := CylinderMesh.new()
	guard.top_radius = 0.135
	guard.bottom_radius = 0.135
	guard.height = 0.032
	guard.radial_segments = 16
	var guard_mi := MeshInstance3D.new()
	guard_mi.mesh = guard
	guard_mi.material_override = gold_mat
	guard_mi.position = Vector3(0.0, 0.23, 0.0)
	root.add_child(guard_mi)

	# Sleek bamboo/wood blade body + gleaming front edge + pointed tip
	var blade := BoxMesh.new()
	blade.size = Vector3(0.032, 1.04, 0.095)
	var blade_mi := MeshInstance3D.new()
	blade_mi.mesh = blade
	blade_mi.material_override = bamboo_mat
	blade_mi.position = Vector3(0.0, 0.76, 0.0)
	root.add_child(blade_mi)

	var edge := BoxMesh.new()
	edge.size = Vector3(0.014, 1.02, 0.036)
	var edge_mi := MeshInstance3D.new()
	edge_mi.mesh = edge
	edge_mi.material_override = edge_mat
	edge_mi.position = Vector3(0.0, 0.76, -0.052)
	root.add_child(edge_mi)

	var tip := PrismMesh.new()
	tip.size = Vector3(0.030, 0.22, 0.11)
	var tip_mi := MeshInstance3D.new()
	tip_mi.mesh = tip
	tip_mi.material_override = edge_mat
	tip_mi.position = Vector3(0.0, 1.38, -0.01)
	root.add_child(tip_mi)


static func _build_frying_pan(root: Node3D) -> void:
	var gold_mat := _make_mat(Color(1.0, 0.84, 0.20), 0.16, 0.92, Color(1.0, 0.78, 0.14), 0.55)
	var gold_inner := _make_mat(Color(0.92, 0.72, 0.16), 0.24, 0.86, Color(0.95, 0.74, 0.16), 0.30)
	var handle_mat := _make_mat(Color(0.14, 0.14, 0.16), 0.78, 0.15)

	# Heat-proof dark pan handle
	var handle := BoxMesh.new()
	handle.size = Vector3(0.085, 0.56, 0.048)
	var handle_mi := MeshInstance3D.new()
	handle_mi.mesh = handle
	handle_mi.material_override = handle_mat
	handle_mi.position = Vector3(0.0, 0.16, 0.0)
	root.add_child(handle_mi)

	# Golden hanging eyelet at pommel end
	var eyelet := TorusMesh.new()
	eyelet.inner_radius = 0.036
	eyelet.outer_radius = 0.056
	eyelet.rings = 14
	eyelet.ring_segments = 8
	var eyelet_mi := MeshInstance3D.new()
	eyelet_mi.mesh = eyelet
	eyelet_mi.material_override = gold_mat
	eyelet_mi.position = Vector3(0.0, -0.14, 0.0)
	eyelet_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(eyelet_mi)

	# Gleaming golden skillet pan body (oriented like a flat paddle for iconic slapstick bonks!)
	var pan_base := CylinderMesh.new()
	pan_base.top_radius = 0.34
	pan_base.bottom_radius = 0.31
	pan_base.height = 0.085
	pan_base.radial_segments = 20
	var pan_mi := MeshInstance3D.new()
	pan_mi.mesh = pan_base
	pan_mi.material_override = gold_mat
	pan_mi.position = Vector3(0.0, 0.74, 0.0)
	pan_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(pan_mi)

	# Raised golden skillet rim
	var rim := TorusMesh.new()
	rim.inner_radius = 0.295
	rim.outer_radius = 0.355
	rim.rings = 22
	rim.ring_segments = 10
	var rim_mi := MeshInstance3D.new()
	rim_mi.mesh = rim
	rim_mi.material_override = gold_mat
	rim_mi.position = Vector3(0.0, 0.74, -0.042)
	rim_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(rim_mi)

	# Inner golden cooking disc
	var inner := CylinderMesh.new()
	inner.top_radius = 0.28
	inner.bottom_radius = 0.28
	inner.height = 0.024
	inner.radial_segments = 18
	var inner_mi := MeshInstance3D.new()
	inner_mi.mesh = inner
	inner_mi.material_override = gold_inner
	inner_mi.position = Vector3(0.0, 0.74, -0.036)
	inner_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(inner_mi)


static func _build_vine_staff(root: Node3D) -> void:
	var vine_mat := _make_mat(Color(0.18, 0.54, 0.18), 0.64, 0.04, Color(0.12, 0.42, 0.14), 0.22)
	var bark_mat := _make_mat(Color(0.36, 0.24, 0.13), 0.84, 0.02)
	var leaf_mat := _make_mat(Color(0.30, 0.88, 0.32), 0.42, 0.05, Color(0.22, 0.78, 0.28), 0.42)
	var thorn_mat := _make_mat(Color(0.92, 0.18, 0.22), 0.30, 0.10, Color(0.88, 0.14, 0.18), 0.65)

	# Long lower gnarled branch shaft
	var lower := CylinderMesh.new()
	lower.top_radius = 0.052
	lower.bottom_radius = 0.045
	lower.height = 0.92
	lower.radial_segments = 10
	var lower_mi := MeshInstance3D.new()
	lower_mi.mesh = lower
	lower_mi.material_override = bark_mat
	lower_mi.position = Vector3(0.0, 0.32, 0.0)
	root.add_child(lower_mi)

	# Upper curved living-vine segment
	var upper := CylinderMesh.new()
	upper.top_radius = 0.040
	upper.bottom_radius = 0.052
	upper.height = 0.72
	upper.radial_segments = 10
	var upper_mi := MeshInstance3D.new()
	upper_mi.mesh = upper
	upper_mi.material_override = vine_mat
	upper_mi.position = Vector3(0.06, 1.08, 0.0)
	upper_mi.rotation_degrees = Vector3(0.0, 0.0, -14.0)
	root.add_child(upper_mi)

	# Curved leafy crook tip
	var crook := TorusMesh.new()
	crook.inner_radius = 0.09
	crook.outer_radius = 0.145
	crook.rings = 16
	crook.ring_segments = 8
	var crook_mi := MeshInstance3D.new()
	crook_mi.mesh = crook
	crook_mi.material_override = vine_mat
	crook_mi.position = Vector3(0.18, 1.46, 0.0)
	crook_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(crook_mi)

	# Sharp crimson thorns along the upper vine
	var thorn := PrismMesh.new()
	thorn.size = Vector3(0.055, 0.16, 0.055)
	for t_data in [
		[Vector3(-0.06, 0.72, 0.0), Vector3(0.0, 0.0, 68.0)],
		[Vector3(0.09, 0.98, 0.04), Vector3(18.0, 0.0, -64.0)],
		[Vector3(-0.02, 1.24, -0.04), Vector3(-18.0, 0.0, 62.0)],
	]:
		var th_mi := MeshInstance3D.new()
		th_mi.mesh = thorn
		th_mi.material_override = thorn_mat
		th_mi.position = t_data[0]
		th_mi.rotation_degrees = t_data[1]
		root.add_child(th_mi)

	# Glowing emerald leaves sprouting from the crook
	var leaf := SphereMesh.new()
	leaf.radius = 0.12
	leaf.height = 0.24
	leaf.radial_segments = 10
	leaf.rings = 6
	for l_data in [
		[Vector3(0.28, 1.48, 0.06), Vector3(1.5, 0.32, 0.75), Vector3(10.0, 20.0, -28.0)],
		[Vector3(0.02, 1.38, -0.08), Vector3(1.35, 0.30, 0.70), Vector3(-14.0, -24.0, 32.0)],
		[Vector3(0.22, 1.24, -0.05), Vector3(1.25, 0.28, 0.65), Vector3(8.0, -15.0, -35.0)],
	]:
		var lf_mi := MeshInstance3D.new()
		lf_mi.mesh = leaf
		lf_mi.material_override = leaf_mat
		lf_mi.position = l_data[0]
		lf_mi.scale = l_data[1]
		lf_mi.rotation_degrees = l_data[2]
		root.add_child(lf_mi)


func setup(pos: Vector3, custom_weapon_id: String = "slap_stick") -> void:
	global_position = pos
	var spec := get_weapon_spec(custom_weapon_id)
	weapon_id = str(spec["id"])
	weapon_name = str(spec["name"])
	_build_visual(spec)


func set_player(player_node: Node3D) -> void:
	_player = player_node


func reset_toy() -> void:
	_respawn_timer = 0.0
	_set_available(true)


func _build_visual(spec: Dictionary = {}) -> void:
	for child in get_children():
		child.queue_free()

	var resolved := spec if not spec.is_empty() else get_weapon_spec(weapon_id)
	var glow_col: Color = resolved.get("glow_color", Color(1.0, 0.82, 0.24))

	var plinth_mat := _make_mat(Color(0.24, 0.26, 0.30), 0.72, 0.25)
	var glow_mat := _make_mat(glow_col, 0.22, 0.65, glow_col, 1.6)

	# Base stone plinth grounded cleanly at y = 0.0
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.62
	base_mesh.bottom_radius = 0.78
	base_mesh.height = 0.36
	base_mesh.radial_segments = 16
	var base_mi := MeshInstance3D.new()
	base_mi.mesh = base_mesh
	base_mi.material_override = plinth_mat
	base_mi.position = Vector3(0.0, 0.18, 0.0)
	add_child(base_mi)

	# Glowing halo torus around plinth top
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.54
	ring_mesh.outer_radius = 0.68
	ring_mesh.rings = 24
	ring_mesh.ring_segments = 12
	_glow_ring = MeshInstance3D.new()
	_glow_ring.mesh = ring_mesh
	_glow_ring.material_override = glow_mat
	_glow_ring.position = Vector3(0.0, 0.38, 0.0)
	add_child(_glow_ring)

	# Floating spinning 3D weapon display
	_weapon_pivot = Node3D.new()
	_weapon_pivot.name = "WeaponSpinPivot"
	_weapon_pivot.position = Vector3(0.0, 1.15, 0.0)
	add_child(_weapon_pivot)

	var weapon_holder := Node3D.new()
	weapon_holder.rotation_degrees = Vector3(0.0, 0.0, -28.0)
	weapon_holder.position = Vector3(0.0, -0.35, 0.0)
	_weapon_pivot.add_child(weapon_holder)

	var mesh_node := build_weapon_mesh(str(resolved["id"]))
	weapon_holder.add_child(mesh_node)

	# Floating billboard callout label with name + stat tag
	_label = Label3D.new()
	_label.text = "%s\n%s" % [str(resolved["name"]), str(resolved["tag"])]
	_label.position = Vector3(0.0, 2.35, 0.0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 38
	_label.outline_size = 10
	_label.modulate = glow_col.lightened(0.25)
	_label.outline_modulate = Color(0.08, 0.06, 0.04, 1.0)
	_label.pixel_size = 0.008
	add_child(_label)


func _set_available(avail: bool) -> void:
	_is_available = avail
	if is_instance_valid(_weapon_pivot):
		_weapon_pivot.visible = avail
	if is_instance_valid(_label):
		_label.visible = avail


func _resolve_player() -> Node3D:
	if is_instance_valid(_player):
		return _player
	if is_inside_tree():
		var p := get_tree().get_first_node_in_group("players")
		if p is Node3D:
			_player = p as Node3D
			return _player
		var root := get_tree().current_scene
		if root != null:
			var found := root.find_child("BrokenLegPlayer", true, false)
			if found is Node3D:
				_player = found as Node3D
				return _player
	return null


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_anim_time += delta

	if is_instance_valid(_weapon_pivot) and _is_available:
		_weapon_pivot.rotation.y += delta * 2.1
		_weapon_pivot.position.y = 1.15 + sin(_anim_time * 3.2) * 0.14
	if is_instance_valid(_glow_ring):
		var pulse := 1.0 + sin(_anim_time * 4.0) * 0.06
		_glow_ring.scale = Vector3(pulse, 1.0, pulse)

	if not _is_available:
		_respawn_timer = maxf(0.0, _respawn_timer - delta)
		if _respawn_timer <= 0.0:
			_set_available(true)
		return

	var player := _resolve_player()
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("get_age_stage") and int(player.get_age_stage()) != 0:
		return
	if player.has_method("get_player_state") and int(player.get_player_state()) != 0:
		return

	var torso: Variant = player.get("torso")
	var player_pos := player.global_position
	if torso is Node3D and is_instance_valid(torso):
		player_pos = (torso as Node3D).global_position

	if player_pos.distance_to(global_position + Vector3(0.0, 0.8, 0.0)) <= pickup_radius:
		if player.has_method("equip_young_melee_weapon"):
			player.equip_young_melee_weapon(weapon_id)
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_pickup"):
				am.play_pickup("weapon")
			_respawn_timer = respawn_delay
			_set_available(false)
