extends Node3D

## Rare +1 LIFE Pickup on an ornate glowing pedestal with rotating halo rings,
## high-poly spinning golden winged-heart relic, vertical light-beam beacon,
## and floating "+1 LIFE" Label3D.
## Resets ONLY via reset_pickup() on full level restart / new run (never on checkpoint respawn).

signal collected()

@export var pickup_radius: float = 2.6
@export var label_text: String = "+1 LIFE"
@export var accent_color: Color = Color(1.0, 0.84, 0.22)
@export var beacon_height: float = 28.0
@export var claim_reason: String = "RARE +1 LIFE FOUND!"

var _player: Node3D = null
var _pedestal_root: Node3D = null
var _relic_pivot: Node3D = null
var _halo_ring: MeshInstance3D = null
var _inner_halo_ring: MeshInstance3D = null
var _beam_mesh: MeshInstance3D = null
var _pedestal_glow: MeshInstance3D = null
var _omni_light: OmniLight3D = null
var _label: Label3D = null

var _anim_time: float = 0.0
var _claimed: bool = false
var _built: bool = false


static func spawn_one_up(parent: Node3D, pos: Vector3, player: Node3D = null, cfg: Dictionary = {}) -> Node3D:
	var script_res := ResourceLoader.load("res://scenes/levels/one_up_pickup.gd") as GDScript
	var pickup: Node3D = script_res.new()
	pickup.name = str(cfg.get("name", "OneUpPickup"))
	if is_instance_valid(parent):
		parent.add_child(pickup)
	pickup.setup(pos, cfg)
	if is_instance_valid(player):
		pickup.set_player(player)
	return pickup


func _ready() -> void:
	add_to_group("one_up_pickups")
	if not _built:
		_build_visuals()


func setup(pos: Vector3, cfg: Dictionary = {}) -> void:
	if cfg.has("pickup_radius"):
		pickup_radius = maxf(0.8, float(cfg["pickup_radius"]))
	if cfg.has("label_text"):
		label_text = str(cfg["label_text"])
	if cfg.has("accent_color") and cfg["accent_color"] is Color:
		accent_color = cfg["accent_color"] as Color
	if cfg.has("beacon_height"):
		beacon_height = maxf(6.0, float(cfg["beacon_height"]))
	if cfg.has("claim_reason"):
		claim_reason = str(cfg["claim_reason"])

	if is_inside_tree():
		global_position = pos
	else:
		position = pos

	if not _built:
		_build_visuals()
	elif is_instance_valid(_label):
		_label.text = label_text


func set_player(p: Node3D) -> void:
	_player = p


func reset_pickup() -> void:
	_claimed = false
	_set_visual_claimed(false)


func is_claimed() -> bool:
	return _claimed


func _build_visuals() -> void:
	if _built:
		return
	_built = true

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = accent_color
	gold_mat.metallic = 0.92
	gold_mat.roughness = 0.16
	gold_mat.emission_enabled = true
	gold_mat.emission = accent_color
	gold_mat.emission_energy_multiplier = 0.85

	var heart_mat := StandardMaterial3D.new()
	heart_mat.albedo_color = Color(1.0, 0.86, 0.28)
	heart_mat.metallic = 0.88
	heart_mat.roughness = 0.14
	heart_mat.emission_enabled = true
	heart_mat.emission = Color(1.0, 0.72, 0.18)
	heart_mat.emission_energy_multiplier = 1.35

	var wing_mat := StandardMaterial3D.new()
	wing_mat.albedo_color = Color(1.0, 0.97, 0.86)
	wing_mat.metallic = 0.45
	wing_mat.roughness = 0.20
	wing_mat.emission_enabled = true
	wing_mat.emission = Color(1.0, 0.92, 0.62)
	wing_mat.emission_energy_multiplier = 0.95

	var marble_mat := StandardMaterial3D.new()
	marble_mat.albedo_color = Color(0.92, 0.90, 0.84)
	marble_mat.roughness = 0.34
	marble_mat.metallic = 0.12

	var dark_trim_mat := StandardMaterial3D.new()
	dark_trim_mat.albedo_color = Color(0.18, 0.16, 0.22)
	dark_trim_mat.roughness = 0.42
	dark_trim_mat.metallic = 0.48

	var glow_pad_mat := StandardMaterial3D.new()
	glow_pad_mat.albedo_color = accent_color.lightened(0.35)
	glow_pad_mat.emission_enabled = true
	glow_pad_mat.emission = accent_color
	glow_pad_mat.emission_energy_multiplier = 2.4
	glow_pad_mat.roughness = 0.15

	# 1. Ornate Pedestal
	_pedestal_root = Node3D.new()
	_pedestal_root.name = "OrnatePedestal"
	add_child(_pedestal_root)

	var base_step := MeshInstance3D.new()
	var base_cyl := CylinderMesh.new()
	base_cyl.top_radius = 1.18
	base_cyl.bottom_radius = 1.38
	base_cyl.height = 0.26
	base_cyl.radial_segments = 24
	base_step.mesh = base_cyl
	base_step.material_override = dark_trim_mat
	base_step.position = Vector3(0.0, 0.13, 0.0)
	_pedestal_root.add_child(base_step)

	var mid_plinth := MeshInstance3D.new()
	var mid_cyl := CylinderMesh.new()
	mid_cyl.top_radius = 0.82
	mid_cyl.bottom_radius = 1.04
	mid_cyl.height = 0.44
	mid_cyl.radial_segments = 24
	mid_plinth.mesh = mid_cyl
	mid_plinth.material_override = marble_mat
	mid_plinth.position = Vector3(0.0, 0.48, 0.0)
	_pedestal_root.add_child(mid_plinth)

	var top_cap := MeshInstance3D.new()
	var top_cyl := CylinderMesh.new()
	top_cyl.top_radius = 0.96
	top_cyl.bottom_radius = 0.84
	top_cyl.height = 0.16
	top_cyl.radial_segments = 24
	top_cap.mesh = top_cyl
	top_cap.material_override = gold_mat
	top_cap.position = Vector3(0.0, 0.78, 0.0)
	_pedestal_root.add_child(top_cap)

	_pedestal_glow = MeshInstance3D.new()
	var pad_cyl := CylinderMesh.new()
	pad_cyl.top_radius = 0.76
	pad_cyl.bottom_radius = 0.76
	pad_cyl.height = 0.06
	pad_cyl.radial_segments = 24
	_pedestal_glow.mesh = pad_cyl
	_pedestal_glow.material_override = glow_pad_mat
	_pedestal_glow.position = Vector3(0.0, 0.87, 0.0)
	_pedestal_root.add_child(_pedestal_glow)

	# 2. High-Poly Spinning Golden Winged-Heart Relic
	_relic_pivot = Node3D.new()
	_relic_pivot.name = "GoldenHeartRelic"
	_relic_pivot.position = Vector3(0.0, 1.75, 0.0)
	add_child(_relic_pivot)

	# Heart lobes (2 smooth spheres) + sculpted lower taper (cone + inner core)
	for side: float in [-1.0, 1.0]:
		var lobe := MeshInstance3D.new()
		var lobe_sphere := SphereMesh.new()
		lobe_sphere.radius = 0.34
		lobe_sphere.height = 0.68
		lobe_sphere.radial_segments = 24
		lobe_sphere.rings = 16
		lobe.mesh = lobe_sphere
		lobe.material_override = heart_mat
		lobe.position = Vector3(side * 0.22, 0.22, 0.0)
		lobe.scale = Vector3(1.0, 1.05, 0.72)
		_relic_pivot.add_child(lobe)

	var lower_tip := MeshInstance3D.new()
	var tip_cone := CylinderMesh.new()
	tip_cone.top_radius = 0.46
	tip_cone.bottom_radius = 0.03
	tip_cone.height = 0.66
	tip_cone.radial_segments = 24
	lower_tip.mesh = tip_cone
	lower_tip.material_override = heart_mat
	lower_tip.position = Vector3(0.0, -0.14, 0.0)
	lower_tip.scale = Vector3(1.02, 1.0, 0.56)
	_relic_pivot.add_child(lower_tip)

	var heart_gem := MeshInstance3D.new()
	var gem_mesh := SphereMesh.new()
	gem_mesh.radius = 0.16
	gem_mesh.height = 0.32
	gem_mesh.radial_segments = 16
	gem_mesh.rings = 12
	heart_gem.mesh = gem_mesh
	var gem_mat := StandardMaterial3D.new()
	gem_mat.albedo_color = Color(1.0, 0.24, 0.34)
	gem_mat.emission_enabled = true
	gem_mat.emission = Color(1.0, 0.22, 0.32)
	gem_mat.emission_energy_multiplier = 2.0
	gem_mat.roughness = 0.10
	heart_gem.material_override = gem_mat
	heart_gem.position = Vector3(0.0, 0.08, 0.22)
	heart_gem.scale = Vector3(0.85, 1.05, 0.45)
	_relic_pivot.add_child(heart_gem)

	var heart_gem_back := heart_gem.duplicate() as MeshInstance3D
	heart_gem_back.position = Vector3(0.0, 0.08, -0.22)
	_relic_pivot.add_child(heart_gem_back)

	# Stylized Hermes Wings flanking the heart (3 tiered feather blades per side)
	for side: float in [-1.0, 1.0]:
		var wing_root := Node3D.new()
		wing_root.position = Vector3(side * 0.48, 0.14, -0.02)
		wing_root.rotation_degrees = Vector3(0.0, -side * 16.0, side * 12.0)
		_relic_pivot.add_child(wing_root)

		var feather_specs: Array[Array] = [
			[Vector3(side * 0.34, 0.24, 0.0), Vector3(0.68, 0.14, 0.06), side * 26.0],
			[Vector3(side * 0.28, 0.04, 0.0), Vector3(0.56, 0.13, 0.06), side * 10.0],
			[Vector3(side * 0.20, -0.14, 0.0), Vector3(0.42, 0.11, 0.05), -side * 8.0],
		]
		for spec: Array in feather_specs:
			var feather := MeshInstance3D.new()
			var f_mesh := CapsuleMesh.new()
			f_mesh.radius = 0.08
			f_mesh.height = 0.56
			f_mesh.radial_segments = 12
			f_mesh.rings = 6
			feather.mesh = f_mesh
			feather.material_override = wing_mat
			feather.position = spec[0] as Vector3
			feather.scale = spec[1] as Vector3
			feather.rotation_degrees = Vector3(0.0, 0.0, 90.0 + float(spec[2]))
			wing_root.add_child(feather)

	# 3. Rotating Halo Rings
	var halo_mat := StandardMaterial3D.new()
	halo_mat.albedo_color = accent_color.lightened(0.2)
	halo_mat.emission_enabled = true
	halo_mat.emission = accent_color
	halo_mat.emission_energy_multiplier = 2.6
	halo_mat.roughness = 0.12

	_halo_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.92
	torus.outer_radius = 1.04
	torus.rings = 32
	torus.ring_segments = 18
	_halo_ring.mesh = torus
	_halo_ring.material_override = halo_mat
	_halo_ring.position = Vector3(0.0, 1.75, 0.0)
	_halo_ring.rotation_degrees = Vector3(68.0, 0.0, 18.0)
	add_child(_halo_ring)

	_inner_halo_ring = MeshInstance3D.new()
	var inner_torus := TorusMesh.new()
	inner_torus.inner_radius = 0.72
	inner_torus.outer_radius = 0.79
	inner_torus.rings = 28
	inner_torus.ring_segments = 16
	_inner_halo_ring.mesh = inner_torus
	_inner_halo_ring.material_override = halo_mat
	_inner_halo_ring.position = Vector3(0.0, 1.75, 0.0)
	_inner_halo_ring.rotation_degrees = Vector3(-56.0, 30.0, -24.0)
	add_child(_inner_halo_ring)

	# 4. Vertical Light-Beam Beacon (visible from the main path)
	_beam_mesh = MeshInstance3D.new()
	var beam_cyl := CylinderMesh.new()
	beam_cyl.top_radius = 0.14
	beam_cyl.bottom_radius = 0.52
	beam_cyl.height = beacon_height
	beam_cyl.radial_segments = 20
	beam_cyl.cap_top = false
	beam_cyl.cap_bottom = false
	_beam_mesh.mesh = beam_cyl
	_beam_mesh.position = Vector3(0.0, 0.88 + beacon_height * 0.5, 0.0)
	_beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var beam_mat := StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.albedo_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.24)
	_beam_mesh.material_override = beam_mat
	add_child(_beam_mesh)

	_omni_light = OmniLight3D.new()
	_omni_light.light_color = accent_color.lightened(0.2)
	_omni_light.light_energy = 2.4
	_omni_light.omni_range = 10.0
	_omni_light.position = Vector3(0.0, 1.9, 0.0)
	add_child(_omni_light)

	# 5. Floating "+1 LIFE" Label3D
	_label = Label3D.new()
	_label.text = label_text
	_label.position = Vector3(0.0, 3.05, 0.0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 54
	_label.outline_size = 14
	_label.modulate = Color(1.0, 0.95, 0.52, 1.0)
	_label.outline_modulate = Color(0.14, 0.06, 0.02, 1.0)
	_label.pixel_size = 0.0085
	add_child(_label)


func _set_visual_claimed(claimed: bool) -> void:
	var vis := not claimed
	if is_instance_valid(_relic_pivot):
		_relic_pivot.visible = vis
	if is_instance_valid(_halo_ring):
		_halo_ring.visible = vis
	if is_instance_valid(_inner_halo_ring):
		_inner_halo_ring.visible = vis
	if is_instance_valid(_beam_mesh):
		_beam_mesh.visible = vis
	if is_instance_valid(_pedestal_glow):
		_pedestal_glow.visible = vis
	if is_instance_valid(_omni_light):
		_omni_light.visible = vis
	if is_instance_valid(_label):
		_label.visible = vis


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
	if _claimed:
		return

	_anim_time += delta

	if is_instance_valid(_relic_pivot):
		_relic_pivot.rotation.y += delta * 2.2
		_relic_pivot.position.y = 1.78 + sin(_anim_time * 3.1) * 0.18
	if is_instance_valid(_halo_ring):
		_halo_ring.rotation.y += delta * 1.9
		_halo_ring.rotation.z += delta * 0.8
	if is_instance_valid(_inner_halo_ring):
		_inner_halo_ring.rotation.y -= delta * 2.5
		_inner_halo_ring.rotation.x += delta * 1.1
	if is_instance_valid(_beam_mesh):
		var pulse := 1.0 + sin(_anim_time * 3.8) * 0.12
		_beam_mesh.scale = Vector3(pulse, 1.0, pulse)
	if is_instance_valid(_label):
		_label.position.y = 3.05 + sin(_anim_time * 2.6) * 0.10

	var player := _resolve_player()
	if player == null or not is_instance_valid(player):
		return
	if player.has_method("get_player_state") and int(player.get_player_state()) != 0:
		return

	var torso: Variant = player.get("torso")
	if torso == null or not is_instance_valid(torso):
		torso = player.get_node_or_null("Torso")
	var player_pos := player.global_position
	if torso is Node3D and is_instance_valid(torso):
		player_pos = (torso as Node3D).global_position

	if player_pos.distance_to(global_position + Vector3(0.0, 1.1, 0.0)) <= pickup_radius:
		_claim(player)


func _claim(player: Node3D) -> void:
	_claimed = true
	_set_visual_claimed(true)

	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		if am.has_method("play_pickup"):
			am.play_pickup("portal")
		if am.has_method("play_heal"):
			am.play_heal()

	if is_inside_tree():
		get_tree().call_group("game_life_manager", "award_extra_life", claim_reason)

	if is_instance_valid(player) and player.has_method("trigger_trick_callout"):
		player.trigger_trick_callout("+1 LIFE!", 2.6)

	collected.emit()
