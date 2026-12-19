extends Node3D

## Static, high-definition Egyptian desert atmosphere & scenery:
## - Upgrades WorldEnvironment to a seamless 4K 360° Golden-Hour Egypt PanoramaSkyMaterial
## - Uses runtime Image.load_from_file fallback so the 4K texture ALWAYS loads even if
##   launched directly with `godot --path .` before opening the Godot Editor to import .ctex!
## - Keeps the central view wide open so the photorealistic Giza Pyramids, Cairo skyline,
##   blazing sunset, and golden clouds shine directly behind the climb.
const CACTUS_SCENE := preload("res://scenes/scenery/desert_cactus.tscn")
const SKY_PATH := "res://assets/textures/egypt_sky_360_hd.jpg"

@export_group("HD Egypt Sky & Atmosphere")
@export var sky_energy: float = 1.25
@export var sky_yaw_deg: float = 0.0
@export var sky_pitch_deg: float = -4.0
@export var sun_light_color: Color = Color(1.0, 0.9, 0.74, 1.0)
@export var sun_light_energy: float = 1.45
@export var desert_fog_color: Color = Color(0.94, 0.76, 0.54, 1.0)
@export var fog_begin_dist: float = 140.0
@export var fog_end_dist: float = 480.0


func _ready() -> void:
	call_deferred("_apply_hd_egypt_sky_and_lighting")
	_build_background_cacti()


func _load_hd_sky_texture() -> Texture2D:
	# 1. Try raw file load first when running in editor/local dev so fresh checkouts
	#    launched via `godot --path .` (without running --import) NEVER miss the 4K sky!
	var abs_path := ProjectSettings.globalize_path(SKY_PATH)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img and not img.is_empty():
			return ImageTexture.create_from_image(img)

	# 2. Fallback to Godot's imported resource (for exported builds / .pck archives).
	if ResourceLoader.exists(SKY_PATH):
		var res := ResourceLoader.load(SKY_PATH)
		if res is Texture2D:
			return res as Texture2D

	push_warning("EgyptBackdrop: Failed to load 4K skybox texture at %s" % SKY_PATH)
	return null


func _apply_hd_egypt_sky_and_lighting() -> void:
	var sky_tex := _load_hd_sky_texture()
	if not sky_tex:
		return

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
	sky_mat.panorama = sky_tex
	sky_mat.filter = true
	sky_mat.energy_multiplier = sky_energy

	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_512

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation = Vector3(deg_to_rad(sky_pitch_deg), deg_to_rad(sky_yaw_deg), 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	# Cinematic golden-hour tonemapping & subtle sun bloom.
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.glow_enabled = true
	env.glow_intensity = 0.38
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.1

	# Subtle golden desert depth fog (fog_sky_affect = 0 keeps the 4K sky razor-sharp!).
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = desert_fog_color
	env.fog_light_energy = 1.0
	env.fog_depth_begin = fog_begin_dist
	env.fog_depth_end = fog_end_dist
	env.fog_sky_affect = 0.0

	world_env.environment = env

	# Warm up the sun directional light to match golden hour in Giza/Cairo.
	var sun := root.find_child("DirectionalLight3D", true, false) as DirectionalLight3D
	if sun:
		sun.light_color = sun_light_color
		sun.light_energy = sun_light_energy


func _build_background_cacti() -> void:
	# Fixed deterministic seed so the background desert cacti are always identical.
	var rng := RandomNumberGenerator.new()
	rng.seed = 420691337

	for i in range(30):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x := side * rng.randf_range(16.0, 72.0)
		var z := rng.randf_range(14.0, -165.0)
		var cactus := CACTUS_SCENE.instantiate() as Node3D
		cactus.position = Vector3(x, -2.0, z)
		var sc := rng.randf_range(1.1, 2.5)
		cactus.scale = Vector3(sc, sc, sc)
		cactus.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), rng.randf_range(-5.0, 5.0))
		add_child(cactus)
