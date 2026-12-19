extends RefCounted

## Art Style 10: Golden Mirage Godrays (Cinematic)
## Epic sunset sunbeams, hyper-detailed triplanar normal-mapped sandstone,
## 6 heroic sphinx-style gate columns, and shimmering gold dust particles.


static func get_display_name() -> String:
	return "10. Golden Mirage Godrays (Cinematic)"


static func get_vibe() -> String:
	return "Epic cinematic sunset sunbeams, hyper-detailed normal-mapped sandstone & shimmering gold dust"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null or fx_root == null:
		return

	_configure_sun_light(main_scene)
	_configure_environment(main_scene)
	_enhance_pyramid_sandstone(main_scene)

	var sandstone_mat: StandardMaterial3D = _create_sandstone_material(
		Color(0.90, 0.75, 0.48, 1.0),
		0.84,
		7.5,
		202610
	)
	var sphinx_dark_mat: StandardMaterial3D = _create_sandstone_material(
		Color(0.76, 0.60, 0.36, 1.0),
		0.88,
		6.5,
		202611
	)
	var gold_trim_mat: StandardMaterial3D = StandardMaterial3D.new()
	gold_trim_mat.albedo_color = Color(1.0, 0.80, 0.28, 1.0)
	gold_trim_mat.metallic = 0.85
	gold_trim_mat.roughness = 0.22

	var ember_mat: StandardMaterial3D = StandardMaterial3D.new()
	ember_mat.albedo_color = Color(1.0, 0.72, 0.22, 1.0)
	ember_mat.emission_enabled = true
	ember_mat.emission = Color(1.0, 0.62, 0.16, 1.0)
	ember_mat.emission_energy_multiplier = 4.2

	_spawn_godray_shafts(fx_root)
	_spawn_sphinx_gate_columns(fx_root, sandstone_mat, sphinx_dark_mat, gold_trim_mat, ember_mat)
	_spawn_gold_dust_particles(fx_root)


static func _configure_sun_light(main_scene: Node3D) -> void:
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun == null:
		return
	sun.light_color = Color(1.0, 0.82, 0.52, 1.0)
	sun.light_energy = 2.4
	sun.rotation_degrees = Vector3(-18.0, 158.0, 0.0)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.shadow_bias = 0.03


static func _configure_environment(main_scene: Node3D) -> void:
	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
	else:
		env = env.duplicate() as Environment

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.06
	env.tonemap_white = 4.5

	env.glow_enabled = true
	env.glow_intensity = 0.58
	env.glow_strength = 0.92
	env.glow_bloom = 0.26
	env.glow_hdr_threshold = 0.95

	env.ssao_enabled = true
	env.ssao_intensity = 2.0
	env.ssao_radius = 1.2

	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color(1.0, 0.80, 0.48, 1.0)
	env.fog_light_energy = 1.15
	env.fog_depth_begin = 38.0
	env.fog_depth_end = 270.0
	env.fog_sky_affect = 0.0

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.008
	env.volumetric_fog_albedo = Color(1.0, 0.84, 0.55, 1.0)
	env.volumetric_fog_emission = Color(0.96, 0.68, 0.28, 1.0)
	env.volumetric_fog_emission_energy = 0.28

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 1.12

	env.ambient_light_color = Color(0.98, 0.78, 0.46, 1.0)
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 0.75

	if env.sky != null and env.sky.sky_material != null:
		if env.sky.sky_material is ShaderMaterial:
			var sky_mat: ShaderMaterial = env.sky.sky_material as ShaderMaterial
			sky_mat.set_shader_parameter("sun_azimuth_deg", -22.0)
			sky_mat.set_shader_parameter("sun_elevation_deg", 14.5)
			sky_mat.set_shader_parameter("sun_disc_intensity", 4.8)
			sky_mat.set_shader_parameter("mie_intensity", 0.46)
			sky_mat.set_shader_parameter("horizon_haze_strength", 0.34)
			sky_mat.set_shader_parameter("sky_energy", 1.12)
		elif env.sky.sky_material is ProceduralSkyMaterial:
			var proc_sky: ProceduralSkyMaterial = env.sky.sky_material as ProceduralSkyMaterial
			proc_sky.sky_top_color = Color(0.28, 0.38, 0.58, 1.0)
			proc_sky.sky_horizon_color = Color(1.0, 0.76, 0.42, 1.0)
			proc_sky.ground_horizon_color = Color(0.92, 0.68, 0.38, 1.0)

	world_env.environment = env


static func _create_sandstone_material(
	tint: Color,
	roughness_val: float,
	bump_strength: float,
	seed_val: int
) -> StandardMaterial3D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = seed_val
	noise.frequency = 0.045
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.1
	noise.fractal_gain = 0.52

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = bump_strength
	normal_tex.noise = noise

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness_val
	mat.metallic = 0.04
	mat.normal_enabled = true
	mat.normal_scale = 1.35
	mat.normal_texture = normal_tex
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.26, 0.26, 0.26)
	mat.uv1_triplanar_sharpness = 2.5
	return mat


static func _enhance_pyramid_sandstone(main_scene: Node3D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var mat_slab: StandardMaterial3D = _create_sandstone_material(
		Color(0.91, 0.76, 0.49, 1.0),
		0.85,
		7.0,
		10101
	)
	var mat_terrace: StandardMaterial3D = _create_sandstone_material(
		Color(0.79, 0.64, 0.39, 1.0),
		0.89,
		6.5,
		10102
	)
	var mat_boulder: StandardMaterial3D = _create_sandstone_material(
		Color(0.68, 0.54, 0.34, 1.0),
		0.92,
		8.0,
		10103
	)

	var start_pad: Node = hill.get_node_or_null("StartPad")
	if start_pad != null:
		_apply_sandstone_recursive(start_pad, mat_slab, mat_terrace, mat_boulder)

	var proc_root: Node = hill.get_node_or_null("ProceduralPyramidRoot")
	if proc_root != null:
		_apply_sandstone_recursive(proc_root, mat_slab, mat_terrace, mat_boulder)


static func _apply_sandstone_recursive(
	node: Node,
	mat_slab: StandardMaterial3D,
	mat_terrace: StandardMaterial3D,
	mat_boulder: StandardMaterial3D
) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var parent_node: Node = mi.get_parent()
		var check_name: String = mi.name if parent_node == null else parent_node.name
		if check_name.begins_with("Boulder"):
			mi.material_override = mat_boulder
		elif (
			check_name.begins_with("PyramidFlank")
			or check_name.begins_with("PyramidTerrace")
			or check_name.begins_with("BridgeLanding")
			or check_name.begins_with("SummitStep")
		):
			mi.material_override = mat_terrace
		elif (
			check_name.begins_with("StartPad")
			or check_name.begins_with("PyramidRamp")
			or check_name.begins_with("SummitPlatform")
		):
			mi.material_override = mat_slab

	for child: Node in node.get_children():
		_apply_sandstone_recursive(child, mat_slab, mat_terrace, mat_boulder)


static func _spawn_godray_shafts(fx_root: Node3D) -> void:
	var shader: Shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, fog_disabled;

uniform vec4 beam_color : source_color = vec4(1.0, 0.80, 0.36, 1.0);
uniform float beam_intensity = 0.24;
uniform float pulse_speed = 0.55;
uniform float phase_offset = 0.0;

void fragment() {
	float horiz = pow(max(sin(UV.x * 3.14159265), 0.0), 1.65);
	float vert = smoothstep(0.0, 0.16, UV.y) * pow(max(1.0 - UV.y, 0.0), 1.35);
	float streak = 0.72 + 0.28 * sin(UV.x * 16.0 + TIME * pulse_speed + phase_offset);
	float view_fade = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.15);
	float alpha = horiz * vert * streak * view_fade * beam_intensity;
	ALBEDO = beam_color.rgb * 1.35;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
"""

	var shaft_specs: Array[Dictionary] = [
		{"pos": Vector3(-5.5, 19.0, -14.0), "size": Vector2(18.0, 56.0), "rot": Vector3(36.0, -24.0, 18.0), "intensity": 0.22, "phase": 0.0},
		{"pos": Vector3(4.5, 22.0, -22.0), "size": Vector2(20.0, 62.0), "rot": Vector3(36.0, 32.0, 16.0), "intensity": 0.20, "phase": 1.1},
		{"pos": Vector3(-2.0, 28.0, -38.0), "size": Vector2(24.0, 68.0), "rot": Vector3(38.0, -22.0, 20.0), "intensity": 0.24, "phase": 2.3},
		{"pos": Vector3(7.0, 33.0, -54.0), "size": Vector2(22.0, 66.0), "rot": Vector3(37.0, 28.0, 17.0), "intensity": 0.21, "phase": 3.4},
		{"pos": Vector3(-6.0, 41.0, -72.0), "size": Vector2(26.0, 72.0), "rot": Vector3(36.0, -26.0, 19.0), "intensity": 0.23, "phase": 4.2},
		{"pos": Vector3(3.0, 49.0, -92.0), "size": Vector2(26.0, 74.0), "rot": Vector3(35.0, 24.0, 16.0), "intensity": 0.21, "phase": 5.1},
		{"pos": Vector3(-1.5, 56.0, -110.0), "size": Vector2(28.0, 78.0), "rot": Vector3(36.0, -20.0, 18.0), "intensity": 0.22, "phase": 6.0},
	]

	for i: int in range(shaft_specs.size()):
		var spec: Dictionary = shaft_specs[i]
		var quad: QuadMesh = QuadMesh.new()
		quad.size = spec["size"] as Vector2

		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("beam_color", Color(1.0, 0.80, 0.36, 1.0))
		mat.set_shader_parameter("beam_intensity", float(spec["intensity"]))
		mat.set_shader_parameter("pulse_speed", 0.55)
		mat.set_shader_parameter("phase_offset", float(spec["phase"]))

		var shaft: MeshInstance3D = MeshInstance3D.new()
		shaft.name = "GodrayShaft_%d" % i
		shaft.mesh = quad
		shaft.material_override = mat
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shaft.position = spec["pos"] as Vector3
		shaft.rotation_degrees = spec["rot"] as Vector3
		fx_root.add_child(shaft)


static func _spawn_sphinx_gate_columns(
	fx_root: Node3D,
	sandstone_mat: StandardMaterial3D,
	sphinx_dark_mat: StandardMaterial3D,
	gold_trim_mat: StandardMaterial3D,
	ember_mat: StandardMaterial3D
) -> void:
	var gate_z: Array[float] = [-7.5, -31.0, -58.0]
	var gate_x: Array[float] = [7.6, 8.2, 8.6]

	for gate_idx: int in range(gate_z.size()):
		var z_pos: float = gate_z[gate_idx]
		var x_abs: float = gate_x[gate_idx]
		var y_base: float = maxf(0.0, (-z_pos) * 0.34)

		for side: float in [-1.0, 1.0]:
			var column_root: Node3D = Node3D.new()
			var side_label: String = "L" if side < 0.0 else "R"
			column_root.name = "SphinxGateColumn_%d_%s" % [gate_idx, side_label]
			column_root.position = Vector3(side * x_abs, y_base, z_pos)
			column_root.rotation_degrees = Vector3(0.0, -side * 90.0, 0.0)
			fx_root.add_child(column_root)

			# Deep plinth pedestal
			_add_mesh_part(
				column_root,
				"PlinthBase",
				_make_box_mesh(Vector3(3.4, 3.2, 3.4), sphinx_dark_mat),
				Vector3(0.0, -0.8, 0.0),
				Vector3.ZERO,
				true
			)
			_add_mesh_part(
				column_root,
				"PlinthStep",
				_make_box_mesh(Vector3(2.7, 0.65, 2.7), sandstone_mat),
				Vector3(0.0, 1.1, 0.0),
				Vector3.ZERO,
				true
			)

			# Monumental fluted sandstone shaft
			var shaft_mesh: CylinderMesh = CylinderMesh.new()
			shaft_mesh.top_radius = 0.80
			shaft_mesh.bottom_radius = 1.08
			shaft_mesh.height = 7.4
			shaft_mesh.radial_segments = 12
			shaft_mesh.material = sandstone_mat
			_add_mesh_part(column_root, "Shaft", shaft_mesh, Vector3(0.0, 5.1, 0.0), Vector3.ZERO, true)

			# Golden collar rings
			var ring_mesh: CylinderMesh = CylinderMesh.new()
			ring_mesh.top_radius = 0.94
			ring_mesh.bottom_radius = 0.98
			ring_mesh.height = 0.24
			ring_mesh.radial_segments = 16
			ring_mesh.material = gold_trim_mat
			_add_mesh_part(column_root, "GoldRingLower", ring_mesh, Vector3(0.0, 2.2, 0.0), Vector3.ZERO, false)
			_add_mesh_part(column_root, "GoldRingUpper", ring_mesh, Vector3(0.0, 8.3, 0.0), Vector3.ZERO, false)

			# Papyrus bell capital & abacus cap
			var cap_mesh: CylinderMesh = CylinderMesh.new()
			cap_mesh.top_radius = 1.48
			cap_mesh.bottom_radius = 0.82
			cap_mesh.height = 1.25
			cap_mesh.radial_segments = 12
			cap_mesh.material = sphinx_dark_mat
			_add_mesh_part(column_root, "Capital", cap_mesh, Vector3(0.0, 9.4, 0.0), Vector3.ZERO, true)

			_add_mesh_part(
				column_root,
				"Abacus",
				_make_box_mesh(Vector3(2.8, 0.55, 2.8), sandstone_mat),
				Vector3(0.0, 10.25, 0.0),
				Vector3.ZERO,
				true
			)

			# Inward-facing Sphinx guardian sculpture on plinth front ledge (+Z local faces ramp)
			_add_mesh_part(
				column_root,
				"SphinxBody",
				_make_box_mesh(Vector3(1.15, 0.85, 1.55), sphinx_dark_mat),
				Vector3(0.0, 1.85, 1.15),
				Vector3.ZERO,
				true
			)
			for paw_x: float in [-0.36, 0.36]:
				_add_mesh_part(
					column_root,
					"SphinxPaw",
					_make_box_mesh(Vector3(0.28, 0.28, 0.92), sandstone_mat),
					Vector3(paw_x, 1.56, 2.10),
					Vector3.ZERO,
					true
				)

			var head_mesh: SphereMesh = SphereMesh.new()
			head_mesh.radius = 0.44
			head_mesh.height = 0.88
			head_mesh.radial_segments = 12
			head_mesh.rings = 8
			head_mesh.material = sandstone_mat
			_add_mesh_part(column_root, "SphinxHead", head_mesh, Vector3(0.0, 2.55, 1.65), Vector3.ZERO, true)

			_add_mesh_part(
				column_root,
				"SphinxNemes",
				_make_box_mesh(Vector3(1.02, 0.78, 0.52), gold_trim_mat),
				Vector3(0.0, 2.50, 1.48),
				Vector3(-12.0, 0.0, 0.0),
				false
			)

			# Golden brazier bowl & sunlit fire atop column
			var bowl_mesh: CylinderMesh = CylinderMesh.new()
			bowl_mesh.top_radius = 0.88
			bowl_mesh.bottom_radius = 0.42
			bowl_mesh.height = 0.55
			bowl_mesh.radial_segments = 12
			bowl_mesh.material = gold_trim_mat
			_add_mesh_part(column_root, "BrazierBowl", bowl_mesh, Vector3(0.0, 10.80, 0.0), Vector3.ZERO, false)

			var flame_mesh: SphereMesh = SphereMesh.new()
			flame_mesh.radius = 0.52
			flame_mesh.height = 1.15
			flame_mesh.radial_segments = 10
			flame_mesh.rings = 6
			flame_mesh.material = ember_mat
			_add_mesh_part(column_root, "BrazierFlame", flame_mesh, Vector3(0.0, 11.35, 0.0), Vector3.ZERO, false)

			var light: OmniLight3D = OmniLight3D.new()
			light.name = "BrazierLight"
			light.position = Vector3(0.0, 11.9, 0.0)
			light.light_color = Color(1.0, 0.74, 0.30, 1.0)
			light.light_energy = 3.2
			light.omni_range = 16.0
			light.omni_attenuation = 1.4
			light.shadow_enabled = false
			column_root.add_child(light)


static func _make_box_mesh(size: Vector3, mat: Material) -> BoxMesh:
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	box.material = mat
	return box


static func _add_mesh_part(
	parent: Node3D,
	part_name: String,
	mesh: Mesh,
	pos: Vector3,
	rot_deg: Vector3,
	cast_shadows: bool
) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = part_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadows
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)


static func _spawn_gold_dust_particles(fx_root: Node3D) -> void:
	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(18.0, 18.0, 56.0)
	proc_mat.direction = Vector3(0.25, 0.65, 0.15)
	proc_mat.spread = 45.0
	proc_mat.initial_velocity_min = 0.35
	proc_mat.initial_velocity_max = 1.15
	proc_mat.gravity = Vector3(0.14, 0.22, 0.06)
	proc_mat.turbulence_enabled = true
	proc_mat.turbulence_noise_strength = 0.55
	proc_mat.turbulence_noise_scale = 2.2
	proc_mat.scale_min = 0.45
	proc_mat.scale_max = 1.25
	proc_mat.color = Color(1.0, 0.88, 0.46, 0.92)

	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.94, 0.68, 1.0))
	grad.set_color(1, Color(1.0, 0.72, 0.20, 0.0))
	var grad_tex: GradientTexture2D = GradientTexture2D.new()
	grad_tex.width = 32
	grad_tex.height = 32
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.5)
	grad_tex.fill_to = Vector2(0.5, 0.0)
	grad_tex.gradient = grad

	var draw_mat: StandardMaterial3D = StandardMaterial3D.new()
	draw_mat.albedo_texture = grad_tex
	draw_mat.albedo_color = Color(1.0, 0.88, 0.42, 1.0)
	draw_mat.vertex_color_use_as_albedo = true
	draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw_mat.no_depth_test = false

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.24, 0.24)
	quad.material = draw_mat

	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "SunlitGoldDust"
	particles.amount = 160
	particles.lifetime = 5.5
	particles.preprocess = 2.0
	particles.position = Vector3(0.0, 16.0, -48.0)
	particles.visibility_aabb = AABB(Vector3(-45.0, -10.0, -150.0), Vector3(90.0, 95.0, 170.0))
	particles.process_material = proc_mat
	particles.draw_pass_1 = quad
	fx_root.add_child(particles)
