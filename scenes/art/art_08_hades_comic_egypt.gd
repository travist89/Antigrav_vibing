extends RefCounted

## Art Style 8: Hades Comic-Horror Egypt (300+ FPS)
## Bold Supergiant Hades / Darkest Dungeon graphic-novel look with a custom
## 3-band cel-shaded terracotta shader, mythic-gold Ankh totem pillars, and
## ultra-lightweight crimson-gold spark squares.

const HADES_CEL_SHADER_CODE: String = """
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec3 base_color : source_color = vec3(0.78, 0.28, 0.19);
uniform vec3 band_mid_color : source_color = vec3(0.52, 0.14, 0.21);
uniform vec3 shadow_ink_color : source_color = vec3(0.11, 0.06, 0.19);
uniform vec3 rim_color : source_color = vec3(1.0, 0.74, 0.22);
uniform float rim_strength : hint_range(0.0, 4.0) = 1.65;
uniform float ink_outline_width : hint_range(0.0, 0.5) = 0.14;
uniform float block_scale : hint_range(0.05, 2.0) = 0.34;
uniform float emission_boost : hint_range(0.0, 2.0) = 0.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// Procedural world-space carved stone seams (zero texture lookups for 300+ FPS).
	vec3 wp = v_world_pos * block_scale;
	vec3 an = abs(v_world_normal);
	vec2 uv_proj = wp.xz;
	if (an.x > an.y && an.x > an.z) {
		uv_proj = wp.zy;
	} else if (an.z > an.y) {
		uv_proj = wp.xy;
	}
	float row = floor(uv_proj.y);
	uv_proj.x += mod(row, 2.0) * 0.5;
	vec2 cell = fract(uv_proj);
	float mortar_x = smoothstep(0.0, 0.035, cell.x) * smoothstep(1.0, 0.965, cell.x);
	float mortar_y = smoothstep(0.0, 0.045, cell.y) * smoothstep(1.0, 0.955, cell.y);
	float mortar = mortar_x * mortar_y;

	vec2 tile_id = floor(uv_proj);
	float tile_hash = fract(sin(dot(tile_id, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 varied_base = base_color * mix(0.88, 1.10, tile_hash);

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float ink_edge = smoothstep(ink_outline_width * 0.45, ink_outline_width, ndotv);
	vec3 inked_albedo = mix(shadow_ink_color * 0.65, varied_base, mortar * ink_edge);

	ALBEDO = inked_albedo;
	ROUGHNESS = 0.88;
	METALLIC = 0.05;
	SPECULAR = 0.15;

	float fresnel = pow(1.0 - ndotv, 3.6);
	EMISSION = rim_color * fresnel * 0.18 + base_color * emission_boost;
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float lit = ndotl * ATTENUATION;

	// Quantized 3-band graphic-novel cel shading.
	float band_mid = smoothstep(0.06, 0.12, lit);
	float band_high = smoothstep(0.48, 0.54, lit);

	vec3 lit_tint = mix(band_mid_color, vec3(1.08, 0.92, 0.78), band_high);
	if (LIGHT_IS_DIRECTIONAL) {
		vec3 dir_diffuse = mix(shadow_ink_color * 0.95, LIGHT_COLOR * lit_tint * 0.78, band_mid);
		DIFFUSE_LIGHT += ALBEDO * dir_diffuse;
	} else {
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * lit_tint * ATTENUATION * band_mid * 0.65;
	}

	// Crisp mythic-gold / crimson cel rim highlight on lit silhouettes.
	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim_mask = smoothstep(0.52, 0.64, 1.0 - ndotv) * smoothstep(0.02, 0.18, ndotl) * ATTENUATION;
	SPECULAR_LIGHT += rim_color * LIGHT_COLOR * rim_mask * rim_strength;
}
"""


static func get_display_name() -> String:
	return "8. Hades Comic-Horror Egypt (300+ FPS)"


static func get_vibe() -> String:
	return "Bold Hades-style terracotta, deep ink shadows, mythic gold rim-lighting & blazing 300+ FPS"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null:
		return

	_apply_lighting_and_environment(main_scene)

	var cel_materials: Dictionary = _build_cel_materials()
	_apply_pyramid_cel_materials(main_scene, cel_materials)

	if fx_root != null:
		_spawn_ankh_totem_pillars(fx_root, cel_materials)
		_spawn_crimson_gold_sparks(fx_root)


static func _apply_lighting_and_environment(main_scene: Node3D) -> void:
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_color = Color(1.0, 0.72, 0.36, 1.0)
		sun.light_energy = 2.2
		sun.rotation_degrees = Vector3(-36.0, -34.0, 0.0)
		sun.shadow_enabled = true
		sun.shadow_blur = 0.35
		sun.shadow_bias = 0.03

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	# ACES Filmic tonemapping & ultra-fast rendering settings (no volumetric fog / SDFGI / SSIL).
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.tonemap_white = 4.5

	env.volumetric_fog_enabled = false
	env.sdfgi_enabled = false
	env.ssil_enabled = false

	# Lightweight crisp SSAO for bold ink crevice grounding.
	env.ssao_enabled = true
	env.ssao_intensity = 1.35
	env.ssao_radius = 1.1

	# Rich deep ink-indigo exponential distance fog.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.0065
	env.fog_light_color = Color(0.11, 0.08, 0.24, 1.0)
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.55

	# Graphic-novel color punch.
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.32
	env.adjustment_saturation = 1.42

	# Crisp glowing mythic-gold bloom.
	env.glow_enabled = true
	env.glow_intensity = 0.85
	env.glow_strength = 1.05
	env.glow_bloom = 0.22
	env.glow_hdr_threshold = 0.85

	# Stylized deep plum-indigo ambient shadows.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.14, 0.08, 0.24, 1.0)
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 0.25


static func _build_cel_materials() -> Dictionary:
	var cel_shader: Shader = Shader.new()
	cel_shader.code = HADES_CEL_SHADER_CODE

	var mat_terracotta: ShaderMaterial = _make_cel_material(
		cel_shader,
		Color(0.78, 0.28, 0.19, 1.0),
		Color(0.54, 0.15, 0.21, 1.0),
		Color(0.11, 0.06, 0.19, 1.0),
		Color(1.0, 0.74, 0.22, 1.0),
		1.65,
		0.14,
		0.34,
		0.0
	)

	var mat_dark_terracotta: ShaderMaterial = _make_cel_material(
		cel_shader,
		Color(0.56, 0.18, 0.18, 1.0),
		Color(0.36, 0.10, 0.19, 1.0),
		Color(0.08, 0.04, 0.15, 1.0),
		Color(1.0, 0.42, 0.20, 1.0),
		1.80,
		0.15,
		0.38,
		0.0
	)

	var mat_ink_slate: ShaderMaterial = _make_cel_material(
		cel_shader,
		Color(0.24, 0.16, 0.30, 1.0),
		Color(0.15, 0.09, 0.24, 1.0),
		Color(0.06, 0.03, 0.12, 1.0),
		Color(1.0, 0.68, 0.20, 1.0),
		1.90,
		0.16,
		0.42,
		0.0
	)

	var mat_mythic_gold: ShaderMaterial = _make_cel_material(
		cel_shader,
		Color(1.0, 0.76, 0.18, 1.0),
		Color(0.78, 0.42, 0.10, 1.0),
		Color(0.22, 0.08, 0.16, 1.0),
		Color(1.4, 1.05, 0.45, 1.0),
		2.20,
		0.12,
		0.50,
		0.22
	)

	var mat_crimson_banner: ShaderMaterial = _make_cel_material(
		cel_shader,
		Color(0.88, 0.12, 0.18, 1.0),
		Color(0.52, 0.06, 0.16, 1.0),
		Color(0.12, 0.03, 0.12, 1.0),
		Color(1.0, 0.78, 0.25, 1.0),
		2.00,
		0.14,
		0.60,
		0.08
	)

	var mats: Dictionary = {
		"terracotta": mat_terracotta,
		"dark_terracotta": mat_dark_terracotta,
		"ink_slate": mat_ink_slate,
		"mythic_gold": mat_mythic_gold,
		"crimson_banner": mat_crimson_banner,
	}
	return mats


static func _make_cel_material(
	shader_res: Shader,
	base_col: Color,
	mid_col: Color,
	shadow_col: Color,
	rim_col: Color,
	rim_str: float,
	outline_w: float,
	blk_scale: float,
	em_boost: float
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader_res
	mat.set_shader_parameter("base_color", base_col)
	mat.set_shader_parameter("band_mid_color", mid_col)
	mat.set_shader_parameter("shadow_ink_color", shadow_col)
	mat.set_shader_parameter("rim_color", rim_col)
	mat.set_shader_parameter("rim_strength", rim_str)
	mat.set_shader_parameter("ink_outline_width", outline_w)
	mat.set_shader_parameter("block_scale", blk_scale)
	mat.set_shader_parameter("emission_boost", em_boost)
	return mat


static func _apply_pyramid_cel_materials(main_scene: Node3D, cel_materials: Dictionary) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var start_pad: Node = hill.get_node_or_null("StartPad")
	if start_pad != null:
		_apply_cel_recursive(start_pad, start_pad, cel_materials)

	var pyramid_root: Node = hill.get_node_or_null("ProceduralPyramidRoot")
	if pyramid_root != null:
		_apply_cel_recursive(pyramid_root, pyramid_root, cel_materials)


static func _apply_cel_recursive(node: Node, root_boundary: Node, cel_materials: Dictionary) -> void:
	# Skip instantiated obstacle/NPC/sign sub-scenes so signs & characters keep their readability.
	if node != root_boundary and not node.scene_file_path.is_empty():
		return

	if node is MeshInstance3D:
		var mesh_inst: MeshInstance3D = node as MeshInstance3D
		if mesh_inst.mesh != null:
			mesh_inst.material_override = _pick_cel_material_for_mesh(mesh_inst, cel_materials)

	for child: Node in node.get_children():
		_apply_cel_recursive(child, root_boundary, cel_materials)


static func _pick_cel_material_for_mesh(mesh_inst: MeshInstance3D, cel_materials: Dictionary) -> ShaderMaterial:
	var parent_node: Node = mesh_inst.get_parent()
	var parent_name: String = parent_node.name if parent_node != null else ""

	if parent_name == "SummitPad":
		return cel_materials["mythic_gold"] as ShaderMaterial
	if parent_name.begins_with("PyramidTerrace") or parent_name.begins_with("BridgeLanding"):
		return cel_materials["ink_slate"] as ShaderMaterial

	var orig_mat: Material = null
	if mesh_inst.mesh.get_surface_count() > 0:
		orig_mat = mesh_inst.mesh.surface_get_material(0)
	if orig_mat is StandardMaterial3D:
		var std: StandardMaterial3D = orig_mat as StandardMaterial3D
		if std.metallic > 0.65:
			return cel_materials["ink_slate"] as ShaderMaterial
		if std.albedo_color.r > 0.88 and std.albedo_color.g > 0.72 and std.albedo_color.b < 0.32:
			return cel_materials["mythic_gold"] as ShaderMaterial
		if std.albedo_color.r > 0.85 and std.albedo_color.g < 0.30:
			return cel_materials["crimson_banner"] as ShaderMaterial
		if std.albedo_color.r < 0.74:
			return cel_materials["dark_terracotta"] as ShaderMaterial

	return cel_materials["terracotta"] as ShaderMaterial


static func _spawn_ankh_totem_pillars(fx_root: Node3D, cel_materials: Dictionary) -> void:
	var mat_terracotta: ShaderMaterial = cel_materials["terracotta"] as ShaderMaterial
	var mat_ink_slate: ShaderMaterial = cel_materials["ink_slate"] as ShaderMaterial

	var mat_ankh_gold: StandardMaterial3D = StandardMaterial3D.new()
	mat_ankh_gold.albedo_color = Color(1.0, 0.82, 0.22, 1.0)
	mat_ankh_gold.metallic = 0.72
	mat_ankh_gold.roughness = 0.20
	mat_ankh_gold.emission_enabled = true
	mat_ankh_gold.emission = Color(1.0, 0.72, 0.14, 1.0)
	mat_ankh_gold.emission_energy_multiplier = 2.6

	# Shared low-poly meshes for all 8 Ankh totem pillars.
	var plinth_mesh: BoxMesh = BoxMesh.new()
	plinth_mesh.size = Vector3(2.3, 6.0, 2.3)

	var shaft_mesh: BoxMesh = BoxMesh.new()
	shaft_mesh.size = Vector3(1.45, 6.4, 1.45)

	var cap_mesh: BoxMesh = BoxMesh.new()
	cap_mesh.size = Vector3(1.95, 0.55, 1.95)

	var trim_mesh: BoxMesh = BoxMesh.new()
	trim_mesh.size = Vector3(1.62, 0.22, 1.62)

	var ankh_stem_mesh: BoxMesh = BoxMesh.new()
	ankh_stem_mesh.size = Vector3(0.36, 1.85, 0.36)

	var ankh_bar_mesh: BoxMesh = BoxMesh.new()
	ankh_bar_mesh.size = Vector3(2.15, 0.34, 0.34)

	var ankh_loop_mesh: TorusMesh = TorusMesh.new()
	ankh_loop_mesh.inner_radius = 0.44
	ankh_loop_mesh.outer_radius = 0.76
	ankh_loop_mesh.rings = 14
	ankh_loop_mesh.ring_segments = 6

	var z_stations: Array[float] = [-6.0, -28.0, -52.0, -78.0]
	var light_count: int = 0

	for station_idx: int in range(z_stations.size()):
		var z_pos: float = z_stations[station_idx]
		var y_base: float = maxf(0.0, (-z_pos - 4.0) * 0.34)

		for side: float in [-1.0, 1.0]:
			var totem: Node3D = Node3D.new()
			totem.name = "AnkhTotem_%d_%s" % [station_idx, "L" if side < 0.0 else "R"]
			totem.position = Vector3(side * 8.0, y_base, z_pos)
			totem.rotation_degrees = Vector3(0.0, -side * 12.0, side * 3.0)
			fx_root.add_child(totem)

			# Grounded dark ink-slate plinth extending down into the pyramid flank.
			var plinth: MeshInstance3D = MeshInstance3D.new()
			plinth.mesh = plinth_mesh
			plinth.material_override = mat_ink_slate
			plinth.position = Vector3(0.0, -1.6, 0.0)
			totem.add_child(plinth)

			# Bold terracotta obelisk shaft.
			var shaft: MeshInstance3D = MeshInstance3D.new()
			shaft.mesh = shaft_mesh
			shaft.material_override = mat_terracotta
			shaft.position = Vector3(0.0, 4.4, 0.0)
			totem.add_child(shaft)

			# Ink-slate crown capital & glowing gold collar.
			var cap: MeshInstance3D = MeshInstance3D.new()
			cap.mesh = cap_mesh
			cap.material_override = mat_ink_slate
			cap.position = Vector3(0.0, 7.75, 0.0)
			totem.add_child(cap)

			var trim: MeshInstance3D = MeshInstance3D.new()
			trim.mesh = trim_mesh
			trim.material_override = mat_ankh_gold
			trim.position = Vector3(0.0, 7.28, 0.0)
			totem.add_child(trim)

			# Emissive Mythic-Gold Ankh Crest perched atop the pillar.
			var ankh_root: Node3D = Node3D.new()
			ankh_root.position = Vector3(0.0, 8.95, 0.0)
			totem.add_child(ankh_root)

			var stem: MeshInstance3D = MeshInstance3D.new()
			stem.mesh = ankh_stem_mesh
			stem.material_override = mat_ankh_gold
			stem.position = Vector3(0.0, 0.0, 0.0)
			ankh_root.add_child(stem)

			var bar: MeshInstance3D = MeshInstance3D.new()
			bar.mesh = ankh_bar_mesh
			bar.material_override = mat_ankh_gold
			bar.position = Vector3(0.0, 0.42, 0.0)
			ankh_root.add_child(bar)

			var loop: MeshInstance3D = MeshInstance3D.new()
			loop.mesh = ankh_loop_mesh
			loop.material_override = mat_ankh_gold
			loop.position = Vector3(0.0, 1.32, 0.0)
			loop.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			loop.scale = Vector3(0.85, 0.75, 1.25)
			ankh_root.add_child(loop)

			# Add 4 lightweight non-shadow OmniLights on the first 2 pairs (well within <= 8 limit).
			if light_count < 4:
				var glow_light: OmniLight3D = OmniLight3D.new()
				glow_light.light_color = Color(1.0, 0.72, 0.22, 1.0)
				glow_light.light_energy = 2.6
				glow_light.omni_range = 16.0
				glow_light.omni_attenuation = 1.4
				glow_light.shadow_enabled = false
				glow_light.position = Vector3(0.0, 9.8, 0.0)
				totem.add_child(glow_light)
				light_count += 1


static func _spawn_crimson_gold_sparks(fx_root: Node3D) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "HadesCrimsonGoldSparks"
	particles.position = Vector3(0.0, 16.0, -45.0)
	particles.amount = 120
	particles.lifetime = 3.2
	particles.preprocess = 1.5
	particles.randomness = 0.35
	particles.visibility_aabb = AABB(Vector3(-30.0, -24.0, -75.0), Vector3(60.0, 80.0, 140.0))

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(14.0, 22.0, 55.0)
	proc_mat.direction = Vector3(0.15, 1.0, -0.25)
	proc_mat.spread = 28.0
	proc_mat.initial_velocity_min = 1.8
	proc_mat.initial_velocity_max = 4.6
	proc_mat.gravity = Vector3(0.0, 0.85, 0.0)
	proc_mat.angle_min = -45.0
	proc_mat.angle_max = 45.0
	proc_mat.scale_min = 0.16
	proc_mat.scale_max = 0.36

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.28, 1.0),
		Color(0.95, 0.18, 0.14, 0.95),
		Color(0.45, 0.05, 0.18, 0.0),
	])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad
	proc_mat.color_ramp = ramp
	particles.process_material = proc_mat

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.45, 0.45)

	var quad_mat: StandardMaterial3D = StandardMaterial3D.new()
	quad_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quad_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad_mat.particles_anim_h_frames = 1
	quad_mat.particles_anim_v_frames = 1
	quad_mat.particles_anim_loop = false
	quad_mat.vertex_color_use_as_albedo = true
	quad_mat.albedo_color = Color(1.35, 1.15, 1.0, 1.0)
	quad_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = quad_mat

	particles.draw_pass_1 = quad
	fx_root.add_child(particles)
