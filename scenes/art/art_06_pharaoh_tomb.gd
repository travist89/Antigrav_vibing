extends RefCounted

## Art Style 6: Torchlit Pharaoh Abyssal Tomb
## Pitch-dark ancient tomb shadows carved by warm amber torchlight pools & sandstone archways.

const ARCH_Z_POSITIONS: Array[float] = [-6.0, -28.0, -54.0, -82.0]


static func get_display_name() -> String:
	return "6. Torchlit Pharaoh Abyssal Tomb"


static func get_vibe() -> String:
	return "Pitch-dark ancient tomb shadows carved by warm amber torchlight pools & sandstone archways"


static func apply_art_style(main_scene: Node3D, fx_root: Node3D) -> void:
	if main_scene == null or fx_root == null:
		return

	_configure_lighting_and_environment(main_scene)

	var normal_tex: NoiseTexture2D = _create_tomb_stone_normal_texture()
	var mat_slab: StandardMaterial3D = _create_tomb_stone_material(
		Color(0.56, 0.47, 0.34, 1.0),
		0.42,
		1.15,
		normal_tex
	)
	var mat_flank: StandardMaterial3D = _create_tomb_stone_material(
		Color(0.41, 0.34, 0.25, 1.0),
		0.48,
		1.35,
		normal_tex
	)
	var mat_arch: StandardMaterial3D = _create_tomb_stone_material(
		Color(0.52, 0.42, 0.29, 1.0),
		0.46,
		1.25,
		normal_tex
	)
	var mat_arch_trim: StandardMaterial3D = _create_tomb_stone_material(
		Color(0.24, 0.19, 0.15, 1.0),
		0.55,
		1.1,
		normal_tex
	)
	var mat_gold: StandardMaterial3D = StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.95, 0.72, 0.22, 1.0)
	mat_gold.metallic = 0.85
	mat_gold.roughness = 0.26
	mat_gold.emission_enabled = true
	mat_gold.emission = Color(0.45, 0.25, 0.04, 1.0)
	mat_gold.emission_energy_multiplier = 0.65

	var mat_iron: StandardMaterial3D = StandardMaterial3D.new()
	mat_iron.albedo_color = Color(0.14, 0.12, 0.12, 1.0)
	mat_iron.metallic = 0.8
	mat_iron.roughness = 0.45

	var mat_flame_outer: StandardMaterial3D = StandardMaterial3D.new()
	mat_flame_outer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_outer.albedo_color = Color(1.0, 0.62, 0.18, 1.0)
	mat_flame_outer.emission_enabled = true
	mat_flame_outer.emission = Color(1.0, 0.5, 0.1, 1.0)
	mat_flame_outer.emission_energy_multiplier = 4.6

	var mat_flame_core: StandardMaterial3D = StandardMaterial3D.new()
	mat_flame_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame_core.albedo_color = Color(1.0, 0.94, 0.72, 1.0)
	mat_flame_core.emission_enabled = true
	mat_flame_core.emission = Color(1.0, 0.88, 0.55, 1.0)
	mat_flame_core.emission_energy_multiplier = 6.2

	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill != null:
		_apply_tomb_stone_materials(hill, mat_slab, mat_flank)

	var torch_lights: Array[OmniLight3D] = []
	var flame_cones: Array[MeshInstance3D] = []

	_build_temple_archways_and_torches(
		hill,
		fx_root,
		mat_arch,
		mat_arch_trim,
		mat_gold,
		mat_iron,
		mat_flame_outer,
		mat_flame_core,
		torch_lights,
		flame_cones
	)

	_attach_torch_flicker_driver(fx_root, torch_lights, flame_cones)
	_spawn_tomb_dust_motes(fx_root)


static func _configure_lighting_and_environment(main_scene: Node3D) -> void:
	var dir_light: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light != null:
		dir_light.light_color = Color(0.35, 0.42, 0.65, 1.0)
		dir_light.light_energy = 0.55
		dir_light.rotation_degrees = Vector3(-34.0, 152.0, 0.0)
		dir_light.shadow_enabled = true
		dir_light.shadow_blur = 1.6
		dir_light.shadow_bias = 0.04

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		var env: Environment = world_env.environment
		env.tonemap_mode = Environment.TONE_MAPPER_ACES
		env.tonemap_exposure = 1.08
		env.tonemap_white = 4.5

		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		env.fog_density = 0.016
		env.fog_light_color = Color(0.07, 0.05, 0.04, 1.0)
		env.fog_light_energy = 0.75
		env.fog_sky_affect = 0.85
		env.volumetric_fog_enabled = false

		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_color = Color(0.08, 0.06, 0.05, 1.0)
		env.ambient_light_energy = 0.35
		env.ambient_light_sky_contribution = 0.15

		env.glow_enabled = true
		env.glow_intensity = 0.95
		env.glow_strength = 1.05
		env.glow_bloom = 0.3
		env.glow_hdr_threshold = 0.85

		env.ssao_enabled = true
		env.ssao_intensity = 2.4
		env.ssao_radius = 1.35

		env.adjustment_enabled = true
		env.adjustment_brightness = 0.97
		env.adjustment_contrast = 1.24
		env.adjustment_saturation = 1.12

		env.sdfgi_enabled = false
		env.ssil_enabled = false


static func _create_tomb_stone_normal_texture() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = 406
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.045
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.55

	var tex: NoiseTexture2D = NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.as_normal_map = true
	tex.bump_strength = 6.5
	tex.noise = noise
	return tex


static func _create_tomb_stone_material(
	albedo: Color,
	roughness_val: float,
	normal_strength: float,
	normal_tex: NoiseTexture2D
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = roughness_val
	mat.metallic = 0.04
	mat.normal_enabled = true
	mat.normal_scale = normal_strength
	mat.normal_texture = normal_tex
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.24, 0.24, 0.24)
	return mat


static func _apply_tomb_stone_materials(
	hill: Node3D,
	mat_slab: StandardMaterial3D,
	mat_flank: StandardMaterial3D
) -> void:
	var start_pad_mesh: MeshInstance3D = hill.get_node_or_null("StartPad/MeshInstance3D") as MeshInstance3D
	if start_pad_mesh != null:
		start_pad_mesh.material_override = mat_slab

	var procedural_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
	if procedural_root == null:
		return

	for child: Node in procedural_root.get_children():
		if child is MeshInstance3D:
			var flank_mesh: MeshInstance3D = child as MeshInstance3D
			flank_mesh.material_override = mat_flank
		elif child is StaticBody3D:
			var body: StaticBody3D = child as StaticBody3D
			var body_name: String = body.name
			var is_slab: bool = body_name.begins_with("PyramidRamp_") or body_name.begins_with("PyramidTerrace_")
			var is_boulder: bool = false
			for sub: Node in body.get_children():
				if sub is MeshInstance3D:
					var mesh_inst: MeshInstance3D = sub as MeshInstance3D
					if mesh_inst.mesh is SphereMesh:
						is_boulder = true
					if is_slab:
						mesh_inst.material_override = mat_slab
					elif is_boulder:
						mesh_inst.material_override = mat_flank


static func _sample_ramp_profile(hill: Node3D, target_z: float) -> Vector2:
	# Returns Vector2(surface_y, ramp_width) at target_z.
	if target_z >= -5.0:
		return Vector2(0.0, 12.0)

	if hill != null:
		var procedural_root: Node3D = hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
		if procedural_root != null:
			var best_y: float = -9999.0
			var best_w: float = 11.5
			var found: bool = false
			for child: Node in procedural_root.get_children():
				if not (child is StaticBody3D):
					continue
				var body: StaticBody3D = child as StaticBody3D
				var bname: String = body.name
				if not (bname.begins_with("PyramidRamp_") or bname.begins_with("PyramidTerrace_")):
					continue
				var box_mesh_inst: MeshInstance3D = null
				for sub: Node in body.get_children():
					if sub is MeshInstance3D:
						box_mesh_inst = sub as MeshInstance3D
						break
				if box_mesh_inst == null or not (box_mesh_inst.mesh is BoxMesh):
					continue
				var box: BoxMesh = box_mesh_inst.mesh as BoxMesh
				var t: Transform3D = body.transform
				var p0: Vector3 = t.origin + t.basis.y * (box.size.y * 0.5)
				var half_z: float = absf(t.basis.z.z) * (box.size.z * 0.5) + 0.6
				if target_z >= p0.z - half_z and target_z <= p0.z + half_z:
					var n: Vector3 = t.basis.y
					var denom: float = n.y if absf(n.y) > 0.001 else 1.0
					var surf_y: float = p0.y - ((target_z - p0.z) * n.z) / denom
					if not found or surf_y > best_y:
						best_y = surf_y
						best_w = box.size.x
						found = true
			if found:
				return Vector2(best_y, best_w)

	var fallback_y: float = maxf(0.0, (-target_z - 5.0) * 0.36)
	return Vector2(fallback_y, 11.0)


static func _build_temple_archways_and_torches(
	hill: Node3D,
	fx_root: Node3D,
	mat_arch: StandardMaterial3D,
	mat_trim: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_iron: StandardMaterial3D,
	mat_flame_outer: StandardMaterial3D,
	mat_flame_core: StandardMaterial3D,
	torch_lights: Array[OmniLight3D],
	flame_cones: Array[MeshInstance3D]
) -> void:
	for i: int in range(ARCH_Z_POSITIONS.size()):
		var arch_z: float = ARCH_Z_POSITIONS[i]
		var profile: Vector2 = _sample_ramp_profile(hill, arch_z)
		var ramp_y: float = profile.x
		var ramp_w: float = profile.y

		var arch_node: Node3D = Node3D.new()
		arch_node.name = "PharaohArchway_%d" % i
		arch_node.position = Vector3(0.0, ramp_y, arch_z)
		fx_root.add_child(arch_node)

		# Clear >= 8.8m overhead (even hanging brazier >= 7.5m) and keep pillars >= 1.9m outside ramp edges.
		var clearance_h: float = 8.8
		var pillar_x: float = maxf(ramp_w * 0.5 + 1.9, 7.6)
		var pillar_w: float = 2.4
		var pillar_d: float = 2.6
		var plinth_depth_below: float = 7.0
		var pillar_total_h: float = clearance_h + plinth_depth_below
		var pillar_center_y: float = (clearance_h - plinth_depth_below) * 0.5

		for side: float in [-1.0, 1.0]:
			var sx: float = side * pillar_x
			# Main sandstone pylon column.
			_add_box_mesh(
				arch_node,
				Vector3(sx, pillar_center_y, 0.0),
				Vector3(pillar_w, pillar_total_h, pillar_d),
				Vector3.ZERO,
				mat_arch
			)
			# Stepped sandstone plinth base.
			_add_box_mesh(
				arch_node,
				Vector3(sx, -1.8, 0.0),
				Vector3(pillar_w + 0.8, 4.2, pillar_d + 0.8),
				Vector3.ZERO,
				mat_trim
			)
			# Carved collar bands along pillar shaft.
			for band_y: float in [2.2, 5.2, 7.6]:
				_add_box_mesh(
					arch_node,
					Vector3(sx, band_y, 0.0),
					Vector3(pillar_w + 0.35, 0.38, pillar_d + 0.35),
					Vector3.ZERO,
					mat_trim
				)
			# Lotus capital block beneath lintel.
			_add_box_mesh(
				arch_node,
				Vector3(sx, clearance_h - 0.15, 0.0),
				Vector3(pillar_w + 0.9, 1.1, pillar_d + 0.7),
				Vector3.ZERO,
				mat_arch
			)

			# Mount decorative torch sconce on inner pillar face (+Z side facing climber).
			var sconce_x: float = sx - side * (pillar_w * 0.5 + 0.32)
			var sconce_pos: Vector3 = Vector3(sconce_x, 3.5, 0.85)
			var cast_shadow: bool = i <= 1
			if i < 3:
				_add_wall_torch(
					arch_node,
					sconce_pos,
					side,
					true,
					cast_shadow,
					mat_iron,
					mat_gold,
					mat_flame_outer,
					mat_flame_core,
					torch_lights,
					flame_cones
				)
			else:
				# Archway 3 keeps visual twin pillar torches without exceeding 7 OmniLight3Ds.
				_add_wall_torch(
					arch_node,
					sconce_pos,
					side,
					false,
					false,
					mat_iron,
					mat_gold,
					mat_flame_outer,
					mat_flame_core,
					torch_lights,
					flame_cones
				)

		# Massive temple lintel spanning across the ramp.
		var lintel_span: float = pillar_x * 2.0 + pillar_w + 1.8
		var lintel_h: float = 1.75
		var lintel_y: float = clearance_h + lintel_h * 0.5 + 0.15
		_add_box_mesh(
			arch_node,
			Vector3(0.0, lintel_y, 0.0),
			Vector3(lintel_span, lintel_h, pillar_d + 0.4),
			Vector3.ZERO,
			mat_arch
		)
		# Overhanging Egyptian cavetto cornice cap.
		_add_box_mesh(
			arch_node,
			Vector3(0.0, lintel_y + lintel_h * 0.5 + 0.45, 0.0),
			Vector3(lintel_span + 1.4, 0.9, pillar_d + 1.2),
			Vector3.ZERO,
			mat_trim
		)
		# Recessed golden/dark frieze band on front & back faces.
		_add_box_mesh(
			arch_node,
			Vector3(0.0, lintel_y, 0.0),
			Vector3(lintel_span - 1.4, 0.42, pillar_d + 0.52),
			Vector3.ZERO,
			mat_trim
		)

		# Winged-Sun Lintel Emblem facing down-ramp (+Z) so it is visible from spawn!
		_build_winged_sun_emblem(
			arch_node,
			Vector3(0.0, lintel_y + 0.08, (pillar_d + 0.55) * 0.5 + 0.25),
			mat_gold,
			mat_trim
		)

		# 7th OmniLight3D: hanging iron-chain brazier under Archway 3's keystone!
		if i == 3:
			_add_hanging_brazier(
				arch_node,
				Vector3(0.0, clearance_h - 1.05, 0.35),
				1.3,
				mat_iron,
				mat_gold,
				mat_flame_outer,
				mat_flame_core,
				torch_lights,
				flame_cones
			)


static func _build_winged_sun_emblem(
	parent: Node3D,
	center_pos: Vector3,
	mat_gold: StandardMaterial3D,
	mat_obsidian: StandardMaterial3D
) -> void:
	var emblem: Node3D = Node3D.new()
	emblem.position = center_pos
	parent.add_child(emblem)

	# Central golden solar disk.
	var sun_disk: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.72
	sphere.height = 1.44
	sphere.radial_segments = 16
	sphere.rings = 8
	sphere.material = mat_gold
	sun_disk.mesh = sphere
	sun_disk.scale = Vector3(1.0, 1.0, 0.35)
	emblem.add_child(sun_disk)

	# Twin flanking cobra/uraeus horns framing the solar disk.
	for side: float in [-1.0, 1.0]:
		_add_box_mesh(
			emblem,
			Vector3(side * 0.78, 0.15, 0.05),
			Vector3(0.24, 0.88, 0.24),
			Vector3(0.0, 0.0, deg_to_rad(side * -18.0)),
			mat_gold
		)

		# Swept 3-tier sculpted golden wings on left and right.
		for tier: int in range(3):
			var tf: float = float(tier)
			var wing_len: float = 3.8 - tf * 0.72
			var wing_h: float = 0.32 - tf * 0.04
			var wing_x: float = side * (1.2 + wing_len * 0.5)
			var wing_y: float = 0.28 - tf * 0.34
			var wing_angle: float = side * deg_to_rad(8.0 - tf * 7.0)
			var wing_mat: StandardMaterial3D = mat_gold if tier != 1 else mat_obsidian
			_add_box_mesh(
				emblem,
				Vector3(wing_x, wing_y, -0.02 * tf),
				Vector3(wing_len, wing_h, 0.2),
				Vector3(0.0, 0.0, wing_angle),
				wing_mat
			)


static func _add_wall_torch(
	parent: Node3D,
	pos: Vector3,
	side: float,
	with_light: bool,
	cast_shadow: bool,
	mat_iron: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_flame_outer: StandardMaterial3D,
	mat_flame_core: StandardMaterial3D,
	torch_lights: Array[OmniLight3D],
	flame_cones: Array[MeshInstance3D]
) -> void:
	var sconce: Node3D = Node3D.new()
	sconce.position = pos
	parent.add_child(sconce)

	# Iron wall bracket arm angled inward toward the ramp.
	_add_box_mesh(
		sconce,
		Vector3(side * 0.22, -0.32, 0.0),
		Vector3(0.55, 0.14, 0.14),
		Vector3(0.0, 0.0, deg_to_rad(side * 22.0)),
		mat_iron
	)
	_add_box_mesh(
		sconce,
		Vector3(side * 0.44, -0.25, 0.0),
		Vector3(0.16, 0.72, 0.34),
		Vector3.ZERO,
		mat_iron
	)

	# Flared bronze/iron brazier cup.
	var cup: MeshInstance3D = MeshInstance3D.new()
	var cup_mesh: CylinderMesh = CylinderMesh.new()
	cup_mesh.top_radius = 0.34
	cup_mesh.bottom_radius = 0.14
	cup_mesh.height = 0.42
	cup_mesh.radial_segments = 10
	cup_mesh.material = mat_gold
	cup.mesh = cup_mesh
	cup.position = Vector3(0.0, -0.05, 0.0)
	sconce.add_child(cup)

	# Outer amber flame cone.
	var flame_outer: MeshInstance3D = MeshInstance3D.new()
	var outer_mesh: CylinderMesh = CylinderMesh.new()
	outer_mesh.top_radius = 0.02
	outer_mesh.bottom_radius = 0.25
	outer_mesh.height = 0.78
	outer_mesh.radial_segments = 8
	outer_mesh.material = mat_flame_outer
	flame_outer.mesh = outer_mesh
	flame_outer.position = Vector3(0.0, 0.48, 0.0)
	flame_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sconce.add_child(flame_outer)
	flame_cones.append(flame_outer)

	# White-hot inner flame core.
	var flame_core: MeshInstance3D = MeshInstance3D.new()
	var core_mesh: CylinderMesh = CylinderMesh.new()
	core_mesh.top_radius = 0.01
	core_mesh.bottom_radius = 0.12
	core_mesh.height = 0.46
	core_mesh.radial_segments = 8
	core_mesh.material = mat_flame_core
	flame_core.mesh = core_mesh
	flame_core.position = Vector3(0.0, 0.32, 0.0)
	flame_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sconce.add_child(flame_core)

	if with_light:
		var light: OmniLight3D = OmniLight3D.new()
		light.position = Vector3(-side * 0.2, 0.62, 0.2)
		light.light_color = Color(1.0, 0.54, 0.16, 1.0)
		light.light_energy = 9.5
		light.omni_range = 24.0
		light.omni_attenuation = 1.3
		light.shadow_enabled = cast_shadow
		light.shadow_bias = 0.08
		light.shadow_blur = 1.4
		sconce.add_child(light)
		torch_lights.append(light)


static func _add_hanging_brazier(
	parent: Node3D,
	pos: Vector3,
	chain_len: float,
	mat_iron: StandardMaterial3D,
	mat_gold: StandardMaterial3D,
	mat_flame_outer: StandardMaterial3D,
	mat_flame_core: StandardMaterial3D,
	torch_lights: Array[OmniLight3D],
	flame_cones: Array[MeshInstance3D]
) -> void:
	var brazier: Node3D = Node3D.new()
	brazier.position = pos
	parent.add_child(brazier)

	# Iron chain rod to lintel soffit.
	_add_box_mesh(
		brazier,
		Vector3(0.0, chain_len * 0.5, 0.0),
		Vector3(0.12, chain_len, 0.12),
		Vector3.ZERO,
		mat_iron
	)

	var bowl: MeshInstance3D = MeshInstance3D.new()
	var bowl_mesh: CylinderMesh = CylinderMesh.new()
	bowl_mesh.top_radius = 0.55
	bowl_mesh.bottom_radius = 0.22
	bowl_mesh.height = 0.45
	bowl_mesh.radial_segments = 12
	bowl_mesh.material = mat_gold
	bowl.mesh = bowl_mesh
	brazier.add_child(bowl)

	var flame_outer: MeshInstance3D = MeshInstance3D.new()
	var outer_mesh: CylinderMesh = CylinderMesh.new()
	outer_mesh.top_radius = 0.03
	outer_mesh.bottom_radius = 0.34
	outer_mesh.height = 0.92
	outer_mesh.radial_segments = 8
	outer_mesh.material = mat_flame_outer
	flame_outer.mesh = outer_mesh
	flame_outer.position = Vector3(0.0, 0.56, 0.0)
	flame_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	brazier.add_child(flame_outer)
	flame_cones.append(flame_outer)

	var flame_core: MeshInstance3D = MeshInstance3D.new()
	var core_mesh: CylinderMesh = CylinderMesh.new()
	core_mesh.top_radius = 0.02
	core_mesh.bottom_radius = 0.16
	core_mesh.height = 0.54
	core_mesh.radial_segments = 8
	core_mesh.material = mat_flame_core
	flame_core.mesh = core_mesh
	flame_core.position = Vector3(0.0, 0.36, 0.0)
	flame_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	brazier.add_child(flame_core)

	var light: OmniLight3D = OmniLight3D.new()
	light.position = Vector3(0.0, 0.65, 0.0)
	light.light_color = Color(1.0, 0.54, 0.16, 1.0)
	light.light_energy = 11.0
	light.omni_range = 26.0
	light.omni_attenuation = 1.25
	light.shadow_enabled = false
	brazier.add_child(light)
	torch_lights.append(light)


static func _attach_torch_flicker_driver(
	fx_root: Node3D,
	torch_lights: Array[OmniLight3D],
	flame_cones: Array[MeshInstance3D]
) -> void:
	var flicker_script: GDScript = GDScript.new()
	flicker_script.source_code = """extends Node

var lights: Array[OmniLight3D] = []
var flames: Array[MeshInstance3D] = []
var base_energies: Array[float] = []
var base_positions: Array[Vector3] = []
var _time: float = 0.0


func _ready() -> void:
	for light: OmniLight3D in lights:
		base_energies.append(light.light_energy)
		base_positions.append(light.position)


func _process(delta: float) -> void:
	_time += delta
	for i: int in range(lights.size()):
		if i >= base_energies.size():
			continue
		var light: OmniLight3D = lights[i]
		if not is_instance_valid(light):
			continue
		var phase: float = float(i) * 1.73
		var wave_a: float = sin(_time * 8.4 + phase)
		var wave_b: float = sin(_time * 15.7 + phase * 2.1)
		var wave_c: float = sin(_time * 3.1 + phase * 0.6)
		var flicker: float = 1.0 + wave_a * 0.12 + wave_b * 0.07 + wave_c * 0.05
		light.light_energy = base_energies[i] * flicker
		var sway: Vector3 = Vector3(wave_b * 0.04, wave_a * 0.05, wave_c * 0.03)
		light.position = base_positions[i] + sway

	for j: int in range(flames.size()):
		var cone: MeshInstance3D = flames[j]
		if not is_instance_valid(cone):
			continue
		var fphase: float = float(j) * 2.11
		var pulse: float = 1.0 + sin(_time * 12.2 + fphase) * 0.14 + sin(_time * 21.5 + fphase) * 0.07
		cone.scale = Vector3(0.95 + pulse * 0.06, pulse, 0.95 + pulse * 0.06)
"""
	var err: Error = flicker_script.reload()
	if err != OK:
		return

	var driver: Node = Node.new()
	driver.name = "TorchFlickerDriver"
	driver.set_script(flicker_script)
	driver.set("lights", torch_lights)
	driver.set("flames", flame_cones)
	fx_root.add_child(driver)


static func _spawn_tomb_dust_motes(fx_root: Node3D) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "TombGoldenDustMotes"
	particles.position = Vector3(0.0, 14.0, -36.0)
	particles.amount = 150
	particles.lifetime = 7.0
	particles.preprocess = 2.0
	particles.visibility_aabb = AABB(Vector3(-18.0, -20.0, -56.0), Vector3(36.0, 48.0, 112.0))

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(11.0, 15.0, 42.0)
	proc_mat.direction = Vector3(0.15, 1.0, -0.1)
	proc_mat.spread = 65.0
	proc_mat.gravity = Vector3(0.0, 0.14, 0.0)
	proc_mat.initial_velocity_min = 0.15
	proc_mat.initial_velocity_max = 0.45
	proc_mat.scale_min = 0.6
	proc_mat.scale_max = 1.5
	proc_mat.turbulence_enabled = true
	proc_mat.turbulence_noise_strength = 0.65
	proc_mat.turbulence_noise_scale = 2.5

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.75, 0.32, 0.0),
		Color(1.0, 0.8, 0.38, 0.85),
		Color(1.0, 0.72, 0.3, 0.75),
		Color(1.0, 0.65, 0.22, 0.0),
	])
	var grad_tex: GradientTexture1D = GradientTexture1D.new()
	grad_tex.gradient = grad
	proc_mat.color_ramp = grad_tex

	particles.process_material = proc_mat

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.1, 0.1)
	var mote_mat: StandardMaterial3D = StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mote_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mote_mat.vertex_color_use_as_albedo = true
	mote_mat.albedo_color = Color(1.25, 0.92, 0.42, 0.9)
	quad.material = mote_mat

	particles.draw_pass_1 = quad
	fx_root.add_child(particles)


static func _add_box_mesh(
	parent: Node3D,
	pos: Vector3,
	box_size: Vector3,
	rot_rad: Vector3,
	mat: Material
) -> MeshInstance3D:
	var inst: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = box_size
	bm.material = mat
	inst.mesh = bm
	inst.position = pos
	inst.rotation = rot_rad
	parent.add_child(inst)
	return inst
