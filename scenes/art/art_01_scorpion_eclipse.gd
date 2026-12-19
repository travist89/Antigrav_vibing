extends RefCounted

## Art Style 1: "1. Scorpion King Cursed Eclipse"
## The Mummy Returns ominous golden-blood eclipse, flaming obsidian braziers,
## crimson rune monoliths, and high-detail triplanar sandstone PBR enhancement.


class BrazierFlicker extends Node:
	var lights: Array[OmniLight3D] = []
	var base_energies: Array[float] = []
	var phases: Array[float] = []
	var _elapsed: float = 0.0

	func _process(delta: float) -> void:
		_elapsed += delta
		for i: int in range(lights.size()):
			var light: OmniLight3D = lights[i]
			if not is_instance_valid(light):
				continue
			var phase: float = phases[i]
			var pulse: float = sin(_elapsed * 7.3 + phase) * 0.16 + sin(_elapsed * 13.7 + phase * 1.9) * 0.09
			light.light_energy = maxf(1.8, base_energies[i] * (1.0 + pulse))


static func get_display_name() -> String:
	return "1. Scorpion King Cursed Eclipse"


static func get_vibe() -> String:
	return "Ominous Mummy 2 blood-amber eclipse, flaming obsidian braziers & glowing scorpion runes"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null or fx_root == null:
		return

	_apply_lighting_and_atmosphere(main_scene)
	_apply_cursed_pyramid_pbr(main_scene)
	_spawn_eclipse_orb(fx_root)
	_spawn_flaming_braziers(fx_root)
	_spawn_rune_monoliths(fx_root)
	_spawn_ember_particles(fx_root)


static func _apply_lighting_and_atmosphere(main_scene: Node3D) -> void:
	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_color = Color(1.0, 0.52, 0.24, 1.0)
		sun.light_energy = 1.9
		sun.rotation_degrees = Vector3(-16.0, -24.0, 0.0)
		sun.shadow_enabled = true
		sun.shadow_blur = 0.65
		sun.shadow_bias = 0.04

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		return

	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	# Tonemapping & warm cursed bloom
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.94
	env.tonemap_white = 6.0

	env.glow_enabled = true
	env.glow_intensity = 0.85
	env.glow_strength = 1.05
	env.glow_bloom = 0.28
	env.glow_hdr_threshold = 0.85

	# Crisp SSAO for carved pyramid depth
	env.ssao_enabled = true
	env.ssao_intensity = 2.2
	env.ssao_radius = 1.1

	# Ominous dark bronze-crimson exponential fog
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.45, 0.16, 0.08, 1.0)
	env.fog_light_energy = 0.9
	env.fog_density = 0.0085
	env.fog_sky_affect = 0.58
	env.volumetric_fog_enabled = false

	# Color grading & darkened blood-amber ambient
	env.adjustment_enabled = true
	env.adjustment_brightness = 0.94
	env.adjustment_contrast = 1.18
	env.adjustment_saturation = 1.22

	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.13, 0.07, 1.0)
	env.ambient_light_energy = 0.55
	env.ambient_light_sky_contribution = 0.35

	# Tint layered Egypt sky shader if active without mutating shared resource
	if env.sky != null and env.sky.sky_material is ShaderMaterial:
		var dup_sky: Sky = env.sky.duplicate() as Sky
		var dup_mat: ShaderMaterial = (env.sky.sky_material as ShaderMaterial).duplicate() as ShaderMaterial
		dup_mat.set_shader_parameter("sky_energy", 0.44)
		dup_mat.set_shader_parameter("cloud_lit_color", Color(0.95, 0.36, 0.12))
		dup_mat.set_shader_parameter("cloud_shadow_color", Color(0.14, 0.04, 0.03))
		dup_mat.set_shader_parameter("horizon_haze_color", Color(0.50, 0.17, 0.08))
		dup_mat.set_shader_parameter("horizon_haze_strength", 0.46)
		dup_mat.set_shader_parameter("sun_disc_color", Color(1.0, 0.32, 0.08))
		dup_mat.set_shader_parameter("sun_disc_intensity", 3.0)
		dup_sky.sky_material = dup_mat
		env.sky = dup_sky


static func _apply_cursed_pyramid_pbr(main_scene: Node3D) -> void:
	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill == null:
		return

	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed = 4201
	noise.frequency = 0.045
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.55

	var normal_tex: NoiseTexture2D = NoiseTexture2D.new()
	normal_tex.width = 256
	normal_tex.height = 256
	normal_tex.seamless = true
	normal_tex.as_normal_map = true
	normal_tex.bump_strength = 6.0
	normal_tex.noise = noise

	var mat_stone: StandardMaterial3D = StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.44, 0.29, 0.18, 1.0)
	mat_stone.roughness = 0.88
	mat_stone.metallic = 0.06
	mat_stone.normal_enabled = true
	mat_stone.normal_scale = 1.35
	mat_stone.normal_texture = normal_tex
	mat_stone.uv1_triplanar = true
	mat_stone.uv1_world_triplanar = true
	mat_stone.uv1_scale = Vector3(0.28, 0.28, 0.28)

	var mat_dark_stone: StandardMaterial3D = StandardMaterial3D.new()
	mat_dark_stone.albedo_color = Color(0.32, 0.20, 0.13, 1.0)
	mat_dark_stone.roughness = 0.92
	mat_dark_stone.metallic = 0.08
	mat_dark_stone.normal_enabled = true
	mat_dark_stone.normal_scale = 1.45
	mat_dark_stone.normal_texture = normal_tex
	mat_dark_stone.uv1_triplanar = true
	mat_dark_stone.uv1_world_triplanar = true
	mat_dark_stone.uv1_scale = Vector3(0.25, 0.25, 0.25)

	var mat_cursed_gold: StandardMaterial3D = StandardMaterial3D.new()
	mat_cursed_gold.albedo_color = Color(0.78, 0.52, 0.14, 1.0)
	mat_cursed_gold.metallic = 0.82
	mat_cursed_gold.roughness = 0.28
	mat_cursed_gold.normal_enabled = true
	mat_cursed_gold.normal_scale = 0.65
	mat_cursed_gold.normal_texture = normal_tex
	mat_cursed_gold.uv1_triplanar = true
	mat_cursed_gold.uv1_world_triplanar = true
	mat_cursed_gold.uv1_scale = Vector3(0.35, 0.35, 0.35)

	var start_pad: StaticBody3D = hill.get_node_or_null("StartPad") as StaticBody3D
	if start_pad != null:
		_override_static_body_meshes(start_pad, mat_stone)

	var pyr_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
	if pyr_root == null:
		return

	for child: Node in pyr_root.get_children():
		if child is StaticBody3D:
			var sb: StaticBody3D = child as StaticBody3D
			if sb.name == "SummitPad":
				_override_static_body_meshes(sb, mat_cursed_gold)
			elif sb.name.begins_with("PyramidTerrace") or sb.name.begins_with("BridgeLanding"):
				_override_static_body_meshes(sb, mat_dark_stone)
			else:
				_override_static_body_meshes(sb, mat_stone)
		elif child is MeshInstance3D:
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi.mesh is BoxMesh:
				var bm: BoxMesh = mi.mesh as BoxMesh
				if bm.size.x >= 8.0:
					mi.material_override = mat_dark_stone


static func _override_static_body_meshes(body: StaticBody3D, mat: StandardMaterial3D) -> void:
	for child: Node in body.get_children():
		if child is MeshInstance3D:
			var mi: MeshInstance3D = child as MeshInstance3D
			mi.material_override = mat


static func _spawn_eclipse_orb(fx_root: Node3D) -> void:
	var eclipse_root: Node3D = Node3D.new()
	eclipse_root.name = "DarkSolarEclipseOrb"
	eclipse_root.position = Vector3(0.0, 75.0, -185.0)
	fx_root.add_child(eclipse_root)

	# Pitch-black central eclipsed sun core
	var core_mesh: SphereMesh = SphereMesh.new()
	core_mesh.radius = 18.0
	core_mesh.height = 36.0
	core_mesh.radial_segments = 32
	core_mesh.rings = 16

	var core_mat: StandardMaterial3D = StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.albedo_color = Color(0.01, 0.005, 0.005, 1.0)
	core_mesh.material = core_mat

	var core_inst: MeshInstance3D = MeshInstance3D.new()
	core_inst.mesh = core_mesh
	core_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse_root.add_child(core_inst)

	# Blazing orange-crimson corona ring facing the climb
	var corona_mesh: TorusMesh = TorusMesh.new()
	corona_mesh.inner_radius = 17.6
	corona_mesh.outer_radius = 23.8
	corona_mesh.rings = 48
	corona_mesh.ring_segments = 16

	var corona_mat: StandardMaterial3D = StandardMaterial3D.new()
	corona_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	corona_mat.albedo_color = Color(1.0, 0.42, 0.08, 1.0)
	corona_mat.emission_enabled = true
	corona_mat.emission = Color(1.0, 0.28, 0.04, 1.0)
	corona_mat.emission_energy_multiplier = 5.5
	corona_mesh.material = corona_mat

	var corona_inst: MeshInstance3D = MeshInstance3D.new()
	corona_inst.mesh = corona_mesh
	corona_inst.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	corona_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse_root.add_child(corona_inst)

	# Outer blood-crimson flare halo
	var halo_mesh: TorusMesh = TorusMesh.new()
	halo_mesh.inner_radius = 22.5
	halo_mesh.outer_radius = 29.5
	halo_mesh.rings = 48
	halo_mesh.ring_segments = 12

	var halo_mat: StandardMaterial3D = StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.albedo_color = Color(0.95, 0.16, 0.04, 0.55)
	halo_mat.emission_enabled = true
	halo_mat.emission = Color(0.9, 0.12, 0.02, 1.0)
	halo_mat.emission_energy_multiplier = 2.8
	halo_mesh.material = halo_mat

	var halo_inst: MeshInstance3D = MeshInstance3D.new()
	halo_inst.mesh = halo_mesh
	halo_inst.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	halo_inst.position = Vector3(0.0, 0.0, -1.2)
	halo_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse_root.add_child(halo_inst)


static func _spawn_flaming_braziers(fx_root: Node3D) -> void:
	var obsidian_mat: StandardMaterial3D = StandardMaterial3D.new()
	obsidian_mat.albedo_color = Color(0.08, 0.07, 0.09, 1.0)
	obsidian_mat.metallic = 0.35
	obsidian_mat.roughness = 0.26

	var bronze_mat: StandardMaterial3D = StandardMaterial3D.new()
	bronze_mat.albedo_color = Color(0.56, 0.35, 0.13, 1.0)
	bronze_mat.metallic = 0.78
	bronze_mat.roughness = 0.34

	var ember_mat: StandardMaterial3D = StandardMaterial3D.new()
	ember_mat.albedo_color = Color(1.0, 0.5, 0.12, 1.0)
	ember_mat.emission_enabled = true
	ember_mat.emission = Color(1.0, 0.36, 0.05, 1.0)
	ember_mat.emission_energy_multiplier = 4.8

	var flame_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(1.0, 0.65, 0.15, 0.92)
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(1.0, 0.42, 0.06, 1.0)
	flame_mat.emission_energy_multiplier = 4.2

	var pillar_mesh: CylinderMesh = CylinderMesh.new()
	pillar_mesh.top_radius = 0.62
	pillar_mesh.bottom_radius = 0.98
	pillar_mesh.height = 4.6
	pillar_mesh.radial_segments = 8
	pillar_mesh.material = obsidian_mat

	var bowl_mesh: CylinderMesh = CylinderMesh.new()
	bowl_mesh.top_radius = 1.28
	bowl_mesh.bottom_radius = 0.58
	bowl_mesh.height = 0.95
	bowl_mesh.radial_segments = 10
	bowl_mesh.material = bronze_mat

	var core_mesh: SphereMesh = SphereMesh.new()
	core_mesh.radius = 0.68
	core_mesh.height = 1.15
	core_mesh.radial_segments = 10
	core_mesh.rings = 6
	core_mesh.material = ember_mat

	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.04
	flame_mesh.bottom_radius = 0.58
	flame_mesh.height = 1.85
	flame_mesh.radial_segments = 6
	flame_mesh.material = flame_mat

	var flicker_ctrl: BrazierFlicker = BrazierFlicker.new()
	flicker_ctrl.name = "BrazierFlickerController"
	fx_root.add_child(flicker_ctrl)

	var z_positions: Array[float] = [-4.0, -22.0, -44.0, -68.0]
	var light_index: int = 0

	for z_idx: int in range(z_positions.size()):
		var z_pos: float = z_positions[z_idx]
		var y_base: float = maxf(0.0, (-z_pos) * 0.35)

		for side: float in [-1.0, 1.0]:
			var brazier: Node3D = Node3D.new()
			brazier.name = "ObsidianBrazier_%d_%s" % [z_idx, "L" if side < 0.0 else "R"]
			brazier.position = Vector3(side * 7.8, y_base, z_pos)
			fx_root.add_child(brazier)

			var pillar: MeshInstance3D = MeshInstance3D.new()
			pillar.mesh = pillar_mesh
			pillar.position = Vector3(0.0, 2.3, 0.0)
			brazier.add_child(pillar)

			var bowl: MeshInstance3D = MeshInstance3D.new()
			bowl.mesh = bowl_mesh
			bowl.position = Vector3(0.0, 4.95, 0.0)
			brazier.add_child(bowl)

			var core: MeshInstance3D = MeshInstance3D.new()
			core.mesh = core_mesh
			core.position = Vector3(0.0, 5.45, 0.0)
			core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			brazier.add_child(core)

			var flame_main: MeshInstance3D = MeshInstance3D.new()
			flame_main.mesh = flame_mesh
			flame_main.position = Vector3(0.0, 6.2, 0.0)
			flame_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			brazier.add_child(flame_main)

			var flame_side: MeshInstance3D = MeshInstance3D.new()
			flame_side.mesh = flame_mesh
			flame_side.position = Vector3(side * -0.15, 6.0, 0.12)
			flame_side.rotation_degrees = Vector3(12.0, 25.0, side * -14.0)
			flame_side.scale = Vector3(0.75, 0.8, 0.75)
			flame_side.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			brazier.add_child(flame_side)

			# Only first 2 pairs (4 lights total) get OmniLight3D for 240+ FPS budget
			if z_idx < 2:
				var omni: OmniLight3D = OmniLight3D.new()
				omni.position = Vector3(0.0, 6.3, 0.0)
				omni.light_color = Color(1.0, 0.45, 0.12, 1.0)
				omni.light_energy = 4.6
				omni.omni_range = 17.5
				omni.omni_attenuation = 1.35
				omni.shadow_enabled = false
				brazier.add_child(omni)

				flicker_ctrl.lights.append(omni)
				flicker_ctrl.base_energies.append(4.6)
				flicker_ctrl.phases.append(float(light_index) * 1.7)
				light_index += 1


static func _spawn_rune_monoliths(fx_root: Node3D) -> void:
	var stone_mat: StandardMaterial3D = StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.14, 0.11, 0.12, 1.0)
	stone_mat.roughness = 0.72
	stone_mat.metallic = 0.18

	var rune_mat: StandardMaterial3D = StandardMaterial3D.new()
	rune_mat.albedo_color = Color(1.0, 0.25, 0.06, 1.0)
	rune_mat.emission_enabled = true
	rune_mat.emission = Color(1.0, 0.16, 0.04, 1.0)
	rune_mat.emission_energy_multiplier = 4.6

	var shaft_mesh: BoxMesh = BoxMesh.new()
	shaft_mesh.size = Vector3(1.8, 10.2, 1.8)
	shaft_mesh.material = stone_mat

	var cap_mesh: CylinderMesh = CylinderMesh.new()
	cap_mesh.top_radius = 0.02
	cap_mesh.bottom_radius = 1.28
	cap_mesh.height = 2.2
	cap_mesh.radial_segments = 4
	cap_mesh.material = stone_mat

	var rune_vert_mesh: BoxMesh = BoxMesh.new()
	rune_vert_mesh.size = Vector3(0.16, 7.6, 0.16)
	rune_vert_mesh.material = rune_mat

	var rune_bar_mesh: BoxMesh = BoxMesh.new()
	rune_bar_mesh.size = Vector3(1.1, 0.18, 0.18)
	rune_bar_mesh.material = rune_mat

	var claw_mesh: BoxMesh = BoxMesh.new()
	claw_mesh.size = Vector3(0.28, 1.6, 0.35)
	claw_mesh.material = rune_mat

	for side: float in [-1.0, 1.0]:
		var monolith: Node3D = Node3D.new()
		monolith.name = "CrimsonRuneMonolith_%s" % ("L" if side < 0.0 else "R")
		monolith.position = Vector3(side * 6.5, 0.0, -3.5)
		monolith.rotation_degrees = Vector3(0.0, side * -12.0, side * 3.5)
		fx_root.add_child(monolith)

		var shaft: MeshInstance3D = MeshInstance3D.new()
		shaft.mesh = shaft_mesh
		shaft.position = Vector3(0.0, 5.1, 0.0)
		monolith.add_child(shaft)

		var cap: MeshInstance3D = MeshInstance3D.new()
		cap.mesh = cap_mesh
		cap.position = Vector3(0.0, 11.3, 0.0)
		cap.rotation_degrees = Vector3(0.0, 45.0, 0.0)
		monolith.add_child(cap)

		# Glowing spine rune on the south (+Z) player-facing side and inward face
		var rune_front: MeshInstance3D = MeshInstance3D.new()
		rune_front.mesh = rune_vert_mesh
		rune_front.position = Vector3(0.0, 5.2, 0.88)
		rune_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		monolith.add_child(rune_front)

		var rune_inner: MeshInstance3D = MeshInstance3D.new()
		rune_inner.mesh = rune_vert_mesh
		rune_inner.position = Vector3(-side * 0.88, 5.2, 0.0)
		rune_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		monolith.add_child(rune_inner)

		# Horizontal scorpion-glyph crossbars
		for bar_y: float in [2.6, 4.4, 6.2, 8.0]:
			var bar_front: MeshInstance3D = MeshInstance3D.new()
			bar_front.mesh = rune_bar_mesh
			bar_front.position = Vector3(0.0, bar_y, 0.88)
			bar_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			monolith.add_child(bar_front)

		# Crown pincer glyphs flanking the pyramidion
		for pincer_side: float in [-1.0, 1.0]:
			var claw: MeshInstance3D = MeshInstance3D.new()
			claw.mesh = claw_mesh
			claw.position = Vector3(pincer_side * 0.72, 10.7, 0.0)
			claw.rotation_degrees = Vector3(0.0, 0.0, pincer_side * -24.0)
			claw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			monolith.add_child(claw)


static func _spawn_ember_particles(fx_root: Node3D) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "CursedSandEmbers"
	particles.position = Vector3(0.0, 18.0, -45.0)
	particles.amount = 180
	particles.lifetime = 4.5
	particles.preprocess = 2.0
	particles.visibility_aabb = AABB(Vector3(-32.0, -24.0, -80.0), Vector3(64.0, 72.0, 140.0))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(16.0, 18.0, 55.0)
	proc_mat.direction = Vector3(0.45, 0.55, -0.35)
	proc_mat.spread = 28.0
	proc_mat.initial_velocity_min = 2.5
	proc_mat.initial_velocity_max = 6.2
	proc_mat.gravity = Vector3(0.25, 0.65, 0.0)
	proc_mat.scale_min = 0.14
	proc_mat.scale_max = 0.36
	proc_mat.color = Color(1.0, 0.44, 0.10, 0.92)
	particles.process_material = proc_mat

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.28, 0.28)

	var quad_mat: StandardMaterial3D = StandardMaterial3D.new()
	quad_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quad_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	quad_mat.albedo_color = Color(1.0, 0.52, 0.14, 0.9)
	quad_mat.emission_enabled = true
	quad_mat.emission = Color(1.0, 0.38, 0.08, 1.0)
	quad_mat.emission_energy_multiplier = 3.2
	quad.material = quad_mat

	particles.draw_pass_1 = quad
	fx_root.add_child(particles)
