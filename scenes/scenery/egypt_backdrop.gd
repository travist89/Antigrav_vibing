extends Node3D

## Static, high-definition Egyptian desert atmosphere & scenery:
## - Upgrades WorldEnvironment to a seamless 4K 360° Golden-Hour Egypt PanoramaSkyMaterial
## - Adds warm desert depth fog (fog_sky_affect = 0 so the 4K sky stays razor-sharp)
## - Adds framing horizon mega-pyramids linked by iron chains & 3D desert cacti
const CACTUS_SCENE := preload("res://scenes/scenery/desert_cactus.tscn")
const EGYPT_SKY_360 := preload("res://assets/textures/egypt_sky_360_hd.jpg")

@export_group("HD Egypt Sky & Atmosphere")
@export var sky_energy: float = 1.15
@export var sky_yaw_deg: float = 0.0
@export var sun_light_color: Color = Color(1.0, 0.9, 0.74, 1.0)
@export var sun_light_energy: float = 1.45
@export var desert_fog_color: Color = Color(0.94, 0.75, 0.51, 1.0)
@export var fog_begin_dist: float = 110.0
@export var fog_end_dist: float = 360.0


func _ready() -> void:
	call_deferred("_apply_hd_egypt_sky_and_lighting")
	_build_horizon_mega_pyramids()
	_build_background_cacti()


func _apply_hd_egypt_sky_and_lighting() -> void:
	var root := get_tree().current_scene
	if not root:
		root = get_tree().root

	var world_env := root.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if not world_env:
		world_env = WorldEnvironment.new()
		world_env.name = "EgyptWorldEnvironment"
		add_child(world_env)

	var env := world_env.environment
	if env:
		env = env.duplicate() as Environment
	else:
		env = Environment.new()

	var sky_mat := PanoramaSkyMaterial.new()
	sky_mat.panorama = EGYPT_SKY_360
	sky_mat.filter = true
	sky_mat.energy_multiplier = sky_energy

	var sky := Sky.new()
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation = Vector3(0.0, deg_to_rad(sky_yaw_deg), 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	# Cinematic golden-hour tonemapping & subtle sun bloom.
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 1.08

	# Warm Sahara distance fog blends the desert floor & far pyramids smoothly into the
	# golden horizon while keeping the 4K HD sky map 100% crisp (fog_sky_affect = 0).
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = desert_fog_color
	env.fog_light_energy = 1.05
	env.fog_depth_begin = fog_begin_dist
	env.fog_depth_end = fog_end_dist
	env.fog_sky_affect = 0.0

	world_env.environment = env

	# Warm up the sun directional light to match golden hour in Giza/Cairo.
	var sun := root.find_child("DirectionalLight3D", true, false) as DirectionalLight3D
	if sun:
		sun.light_color = sun_light_color
		sun.light_energy = sun_light_energy


func _build_horizon_mega_pyramids() -> void:
	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.84, 0.69, 0.44, 1.0)
	sand_mat.roughness = 0.94

	var dark_sand_mat := StandardMaterial3D.new()
	dark_sand_mat.albedo_color = Color(0.74, 0.59, 0.37, 1.0)
	dark_sand_mat.roughness = 0.96

	var chain_mat := StandardMaterial3D.new()
	chain_mat.albedo_color = Color(0.22, 0.21, 0.23, 1.0)
	chain_mat.metallic = 0.72
	chain_mat.roughness = 0.45

	# Frame the left and right horizon with massive chained pyramids while leaving
	# the central corridor open to showcase the 4K Giza/Cairo sunset sky!
	var pyramid_specs := [
		# [position, base_width, height, tiers, mat]
		[Vector3(-82.0, -2.0, -105.0), 66.0, 54.0, 7, sand_mat],
		[Vector3(86.0, -2.0, -125.0), 78.0, 64.0, 8, dark_sand_mat],
		[Vector3(-128.0, -2.0, -205.0), 104.0, 86.0, 9, dark_sand_mat],
		[Vector3(122.0, -2.0, -225.0), 112.0, 92.0, 9, sand_mat],
	]

	var peaks: Array[Vector3] = []
	for spec in pyramid_specs:
		var base_pos: Vector3 = spec[0]
		var base_w: float = spec[1]
		var total_h: float = spec[2]
		var tiers: int = spec[3]
		var mat: StandardMaterial3D = spec[4]
		var tier_h := total_h / float(tiers)

		for t in range(tiers):
			var frac := 1.0 - (float(t) / float(tiers)) * 0.88
			var w := base_w * frac
			var block := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(w, tier_h * 1.04, w)
			block.mesh = bm
			block.material_override = mat
			block.position = base_pos + Vector3(0.0, tier_h * (float(t) + 0.5), 0.0)
			add_child(block)

		peaks.append(base_pos + Vector3(0.0, total_h * 0.86, 0.0))

	# Giant iron chains linking the massive flanking pyramids toward the horizon.
	_add_static_chain(peaks[0], peaks[2], 14, 7.0, chain_mat)
	_add_static_chain(peaks[1], peaks[3], 14, 7.0, chain_mat)


func _add_static_chain(a: Vector3, b: Vector3, links: int, sag: float, mat: StandardMaterial3D) -> void:
	var link_mesh := BoxMesh.new()
	link_mesh.size = Vector3(1.1, 1.1, 4.2)
	for i in range(links):
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p0 := a.lerp(b, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
		var p1 := a.lerp(b, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
		var mid := (p0 + p1) * 0.5
		var seg := MeshInstance3D.new()
		seg.mesh = link_mesh
		seg.material_override = mat
		seg.position = mid
		var dir := (p1 - p0).normalized()
		if dir.length_squared() > 0.001:
			var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
			seg.basis = Basis.looking_at(dir, up_ref)
		add_child(seg)


func _build_background_cacti() -> void:
	# Fixed deterministic seed so the background desert cacti are always identical.
	var rng := RandomNumberGenerator.new()
	rng.seed = 420691337

	for i in range(34):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x := side * rng.randf_range(16.0, 88.0)
		var z := rng.randf_range(18.0, -210.0)
		var cactus := CACTUS_SCENE.instantiate() as Node3D
		cactus.position = Vector3(x, -2.0, z)
		var sc := rng.randf_range(1.1, 2.8)
		cactus.scale = Vector3(sc, sc, sc)
		cactus.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), rng.randf_range(-5.0, 5.0))
		add_child(cactus)
