extends Node3D

## Modular Lighting & Ambiance Rig for Sisyphus levels.
## Manages player-following GPU particle layers, pulsing/flickering accent lights,
## and optional hero rim lights while staying completely decoupled from level geometry
## (so future polygon/texture passes can swap meshes freely).

var _player_node: Node3D = null
var _torso_node: Node3D = null
var _followers: Array[Dictionary] = []
var _pulsing_lights: Array[Dictionary] = []
var _time: float = 0.0


func set_player(player_node: Node3D) -> void:
	_player_node = player_node
	_torso_node = _resolve_torso(player_node)


func _resolve_torso(player_node: Node3D) -> Node3D:
	if player_node == null or not is_instance_valid(player_node):
		return null
	var cand := player_node.get_node_or_null("Torso")
	if cand is Node3D:
		return cand as Node3D
	return player_node


func _process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta

	# Resolve torso lazily if player was attached after _ready.
	if (_torso_node == null or not is_instance_valid(_torso_node)) and _player_node != null and is_instance_valid(_player_node):
		_torso_node = _resolve_torso(_player_node)

	if _torso_node != null and is_instance_valid(_torso_node):
		var target_pos := _torso_node.global_position
		if target_pos.is_finite():
			for f in _followers:
				var node: Node3D = f["node"] as Node3D
				if is_instance_valid(node):
					var offset: Vector3 = f["offset"]
					node.global_position = target_pos + offset

	for pl in _pulsing_lights:
		var light: OmniLight3D = pl["light"] as OmniLight3D
		if not is_instance_valid(light):
			continue
		var base_e: float = float(pl["base_energy"])
		var amp: float = float(pl["amp"])
		var spd: float = float(pl["speed"])
		var ph: float = float(pl["phase"])
		var wave := sin(_time * spd + ph) * 0.65 + sin(_time * (spd * 2.37) + ph * 1.7) * 0.35
		light.light_energy = maxf(0.1, base_e + base_e * amp * wave)


## Adds a player-following GPUParticles3D atmospheric layer (snow, embers, petals, rain, motes, stars).
func add_follow_particles(cfg: Dictionary) -> GPUParticles3D:
	var grad := Gradient.new()
	var c0: Color = cfg.get("color_start", Color(1.0, 0.96, 0.84, 0.0))
	var c1: Color = cfg.get("color_mid", Color(1.0, 0.92, 0.72, 0.85))
	var c2: Color = cfg.get("color_end", Color(1.0, 0.84, 0.55, 0.0))
	grad.set_color(0, c0)
	grad.add_point(0.22, c1)
	grad.add_point(0.75, Color(c1.r, c1.g, c1.b, c1.a * 0.85))
	grad.set_color(grad.get_point_count() - 1, c2)

	var color_ramp := GradientTexture1D.new()
	color_ramp.gradient = grad

	var proc := ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = cfg.get("box_extents", Vector3(26.0, 14.0, 32.0))
	proc.direction = cfg.get("direction", Vector3(0.0, -1.0, 0.15))
	proc.spread = float(cfg.get("spread", 35.0))
	proc.initial_velocity_min = float(cfg.get("velocity_min", 1.2))
	proc.initial_velocity_max = float(cfg.get("velocity_max", 3.2))
	proc.gravity = cfg.get("gravity", Vector3(0.0, -0.4, 0.0))
	proc.scale_min = float(cfg.get("scale_min", 0.65))
	proc.scale_max = float(cfg.get("scale_max", 1.55))
	proc.color_ramp = color_ramp

	var turb_strength := float(cfg.get("turbulence", 0.0))
	if turb_strength > 0.001:
		proc.turbulence_enabled = true
		proc.turbulence_noise_strength = turb_strength
		proc.turbulence_noise_scale = float(cfg.get("turbulence_scale", 3.5))
		proc.turbulence_noise_speed_random = 0.4

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color.WHITE
	if bool(cfg.get("additive", true)):
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var emissive_boost := float(cfg.get("emissive_boost", 1.0))
	if emissive_boost > 1.01:
		mat.albedo_color = Color(emissive_boost, emissive_boost, emissive_boost, 1.0)

	var shape_kind := str(cfg.get("shape", "sphere"))
	var draw_mesh: Mesh = null
	match shape_kind:
		"streak":
			var bm := BoxMesh.new()
			bm.size = cfg.get("mesh_size", Vector3(0.04, 0.95, 0.04))
			bm.material = mat
			draw_mesh = bm
		"flake", "petal", "ash":
			var pm := BoxMesh.new()
			pm.size = cfg.get("mesh_size", Vector3(0.16, 0.04, 0.16))
			pm.material = mat
			draw_mesh = pm
		_:
			var sm := SphereMesh.new()
			var r := float(cfg.get("radius", 0.10))
			sm.radius = r
			sm.height = r * 2.0
			sm.radial_segments = 6
			sm.rings = 3
			sm.material = mat
			draw_mesh = sm

	var p := GPUParticles3D.new()
	p.name = str(cfg.get("name", "AmbianceParticles"))
	p.amount = clampi(int(cfg.get("amount", 180)), 24, 480)
	p.lifetime = float(cfg.get("lifetime", 4.5))
	p.preprocess = minf(2.5, p.lifetime * 0.6)
	p.local_coords = false
	var ext: Vector3 = cfg.get("box_extents", Vector3(26.0, 14.0, 32.0))
	p.visibility_aabb = AABB(-ext * 1.8, ext * 3.6)
	p.process_material = proc
	p.draw_pass_1 = draw_mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var offset: Vector3 = cfg.get("offset", Vector3(0.0, 8.0, -8.0))
	p.position = offset
	add_child(p)

	_followers.append({
		"node": p,
		"offset": offset,
	})
	return p


## Adds a shadowless OmniLight3D with optional flickering/pulsing and optional glowing orb mesh.
func add_accent_light(
	pos: Vector3,
	color: Color,
	energy: float = 5.0,
	light_range: float = 22.0,
	pulse_amp: float = 0.0,
	pulse_speed: float = 2.4,
	phase: float = 0.0,
	orb_radius: float = 0.0,
	orb_emission_energy: float = 3.2
) -> OmniLight3D:
	var omni := OmniLight3D.new()
	omni.position = pos
	omni.light_color = color
	omni.light_energy = energy
	omni.omni_range = light_range
	omni.omni_attenuation = 1.35
	omni.shadow_enabled = false
	add_child(omni)

	if orb_radius > 0.01:
		var sm := SphereMesh.new()
		sm.radius = orb_radius
		sm.height = orb_radius * 2.0
		sm.radial_segments = 10
		sm.rings = 6
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = orb_emission_energy
		mat.roughness = 0.2
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		omni.add_child(mi)

	if pulse_amp > 0.001:
		_pulsing_lights.append({
			"light": omni,
			"base_energy": energy,
			"amp": pulse_amp,
			"speed": pulse_speed,
			"phase": phase,
		})
	return omni


## Adds a soft player-following rim/fill light so the character pops with high contrast on dark maps.
func add_player_rim_light(color: Color, energy: float = 2.6, light_range: float = 16.0, offset: Vector3 = Vector3(2.4, 4.2, 3.2)) -> OmniLight3D:
	var omni := OmniLight3D.new()
	omni.name = "PlayerRimLight"
	omni.light_color = color
	omni.light_energy = energy
	omni.omni_range = light_range
	omni.omni_attenuation = 1.25
	omni.shadow_enabled = false
	omni.position = offset
	add_child(omni)
	_followers.append({
		"node": omni,
		"offset": offset,
	})
	return omni
