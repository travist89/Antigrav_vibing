extends Node3D

## Ultra-HD 3-Layer Golden-Hour Egypt Skybox & Static Desert Scenery:
## - Layer 1: Seamless 6-face 4K Cubemap (6 x 4096x4096 = 100MP native detail, zero stretch!)
## - Layer 2: Seamless drifting RGBA cloud dome layer with golden Mie rim lighting
## - Layer 3: Procedural HDR sun disc, corona, Henyey-Greenstein Mie glow, horizon haze & heat shimmer
## Loads directly from disk via Image.load_from_file (with ResourceLoader fallback for exports)
## so fresh checkouts launched via `godot --path .` always render at full 4K immediately.
const CACTUS_SCENE := preload("res://scenes/scenery/desert_cactus.tscn")
const OFFPATH_LANDMARKS := preload("res://scenes/scenery/offpath_landmarks.gd")
const LAYERED_SKY_SHADER := preload("res://scenes/scenery/egypt_layered_sky.gdshader")
const GROUND_MIST_SEA_SHADER := preload("res://scenes/scenery/ground_mist_sea.gdshader")
const SKYBOX_DIR := "res://assets/textures/skybox"
const CLOUD_LAYER_PATH := "res://assets/textures/skybox/clouds_4k.png"
const FALLBACK_PANO_PATH := "res://assets/textures/egypt_sky_360_hd.jpg"

const CUBEMAP_FACE_FILES: Array[String] = [
	"px.jpg", # +X (Right - Cairo skyline)
	"nx.jpg", # -X (Left - Western desert plateau)
	"py.jpg", # +Y (Top - Egyptian azure zenith)
	"ny.jpg", # -Y (Bottom - Golden Sahara sand)
	"pz.jpg", # +Z (Back - Endless Sahara dunes)
	"nz.jpg", # -Z (Front - Giza Pyramids & golden sun)
]

@export_group("Ultra-HD Layered Skybox")
@export var sky_energy: float = 1.05
@export var sky_yaw_deg: float = 0.0
@export var sky_pitch_deg: float = -3.0
@export var enable_cloud_layer: bool = true
@export var cloud_opacity: float = 0.52
@export var cloud_drift_speed: float = 0.0032
@export var sun_azimuth_deg: float = -12.0
@export var sun_elevation_deg: float = 11.5
@export var sun_disc_intensity: float = 2.4
@export var mie_intensity: float = 0.16
@export var horizon_haze_strength: float = 0.22
@export var heat_shimmer_strength: float = 0.0004

@export_group("Golden Hour Lighting & Fog")
@export var sun_light_color: Color = Color(1.0, 0.9, 0.74, 1.0)
@export var sun_light_energy: float = 1.45
@export var desert_fog_color: Color = Color(0.94, 0.76, 0.54, 1.0)
@export var fog_begin_dist: float = 140.0
@export var fog_end_dist: float = 480.0


func _ready() -> void:
	call_deferred("_apply_hd_egypt_sky_and_lighting")
	_build_background_cacti()
	_build_offpath_landmarks()
	_build_desert_mist_sea()


func _build_desert_mist_sea() -> void:
	if get_node_or_null("EgyptGroundMistRoot") != null:
		return
	var mist_root := Node3D.new()
	mist_root.name = "EgyptGroundMistRoot"
	add_child(mist_root)

	var mist_col: Color = desert_fog_color
	var lit_col: Color = mist_col.lerp(Color(1.0, 0.96, 0.86), 0.35)
	var shadow_col: Color = mist_col.darkened(0.38)

	# Upper 4-slice parallax volumetric golden desert sand-mist above DesertFloor (y=-2.0) and strictly below StartPad (y=0.0).
	var upper_mesh := PlaneMesh.new()
	upper_mesh.size = Vector2(1200.0, 1200.0)
	upper_mesh.subdivide_width = 56
	upper_mesh.subdivide_depth = 56
	var upper_mat := ShaderMaterial.new()
	upper_mat.shader = GROUND_MIST_SEA_SHADER
	upper_mat.set_shader_parameter("mist_color_lit", lit_col)
	upper_mat.set_shader_parameter("mist_color_shadow", shadow_col)
	upper_mat.set_shader_parameter("mist_opacity", 0.78)
	upper_mat.set_shader_parameter("mist_scale", 0.015)
	upper_mat.set_shader_parameter("mist_speed", 0.018)
	upper_mat.set_shader_parameter("wave_height", 0.28)
	upper_mat.set_shader_parameter("parallax_depth", 5.0)
	upper_mat.set_shader_parameter("proximity_fade_distance", 2.2)
	upper_mat.set_shader_parameter("start_clear_radius", 14.0)
	var upper_sea := MeshInstance3D.new()
	upper_sea.name = "EgyptMistUpperDeck"
	upper_sea.mesh = upper_mesh
	upper_sea.material_override = upper_mat
	upper_sea.position = Vector3(0.0, -0.65, -140.0)
	upper_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(upper_sea)

	# Deeper counter-flowing volumetric golden desert sand-mist layer hugging DesertFloor (y=-1.45).
	var lower_mesh := PlaneMesh.new()
	lower_mesh.size = Vector2(1240.0, 1240.0)
	lower_mesh.subdivide_width = 36
	lower_mesh.subdivide_depth = 36
	var lower_mat := ShaderMaterial.new()
	lower_mat.shader = GROUND_MIST_SEA_SHADER
	lower_mat.set_shader_parameter("mist_color_lit", mist_col)
	lower_mat.set_shader_parameter("mist_color_shadow", shadow_col.darkened(0.24))
	lower_mat.set_shader_parameter("mist_opacity", 0.88)
	lower_mat.set_shader_parameter("mist_scale", 0.010)
	lower_mat.set_shader_parameter("mist_speed", -0.012)
	lower_mat.set_shader_parameter("wave_height", 0.22)
	lower_mat.set_shader_parameter("parallax_depth", 6.5)
	lower_mat.set_shader_parameter("proximity_fade_distance", 1.2)
	lower_mat.set_shader_parameter("start_clear_radius", 10.0)
	var lower_sea := MeshInstance3D.new()
	lower_sea.name = "EgyptMistLowerDeck"
	lower_sea.mesh = lower_mesh
	lower_sea.material_override = lower_mat
	lower_sea.position = Vector3(0.0, -1.45, -140.0)
	lower_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_root.add_child(lower_sea)


static func get_mountain_clearance_x(z: float) -> float:
	return 22.0 + clampf((-z - 5.0) / 160.0, 0.0, 1.0) * 34.0


func _load_image_from_res(res_path: String) -> Image:
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img and not img.is_empty():
			return img
	if ResourceLoader.exists(res_path):
		var res := ResourceLoader.load(res_path)
		if res is Texture2D:
			var img := (res as Texture2D).get_image()
			if img and not img.is_empty():
				return img
	return null


func _load_6x4k_cubemap() -> Cubemap:
	var face_images: Array[Image] = []
	var target_w := 0
	var target_h := 0

	for fname in CUBEMAP_FACE_FILES:
		var img := _load_image_from_res("%s/%s" % [SKYBOX_DIR, fname])
		if not img:
			push_warning("EgyptBackdrop: Missing cubemap face %s/%s" % [SKYBOX_DIR, fname])
			return null
		if img.get_format() != Image.FORMAT_RGB8:
			img.convert(Image.FORMAT_RGB8)
		if target_w == 0:
			target_w = img.get_width()
			target_h = img.get_height()
		elif img.get_width() != target_w or img.get_height() != target_h:
			img.resize(target_w, target_h, Image.INTERPOLATE_LANCZOS)
		img.generate_mipmaps()
		face_images.append(img)

	var cubemap := Cubemap.new()
	var err := cubemap.create_from_images(face_images)
	if err != OK:
		push_warning("EgyptBackdrop: Failed to create 6x4K Cubemap (err=%d)" % err)
		return null
	return cubemap


func _load_cloud_texture() -> Texture2D:
	var img := _load_image_from_res(CLOUD_LAYER_PATH)
	if not img:
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _load_fallback_panorama() -> Texture2D:
	var img := _load_image_from_res(FALLBACK_PANO_PATH)
	if img:
		return ImageTexture.create_from_image(img)
	return null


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

	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_512

	var cubemap := _load_6x4k_cubemap()
	if cubemap and LAYERED_SKY_SHADER:
		var mat := ShaderMaterial.new()
		mat.shader = LAYERED_SKY_SHADER
		mat.set_shader_parameter("base_cubemap", cubemap)
		mat.set_shader_parameter("sky_energy", sky_energy)
		mat.set_shader_parameter("enable_cloud_layer", enable_cloud_layer)
		mat.set_shader_parameter("cloud_opacity", cloud_opacity)
		mat.set_shader_parameter("cloud_drift_speed", cloud_drift_speed)
		mat.set_shader_parameter("sun_azimuth_deg", sun_azimuth_deg)
		mat.set_shader_parameter("sun_elevation_deg", sun_elevation_deg)
		mat.set_shader_parameter("sun_disc_intensity", sun_disc_intensity)
		mat.set_shader_parameter("mie_intensity", mie_intensity)
		mat.set_shader_parameter("horizon_haze_strength", horizon_haze_strength)
		mat.set_shader_parameter("heat_shimmer_strength", heat_shimmer_strength)

		var cloud_tex := _load_cloud_texture()
		if cloud_tex:
			mat.set_shader_parameter("cloud_layer", cloud_tex)
		else:
			mat.set_shader_parameter("enable_cloud_layer", false)

		sky.sky_material = mat
	else:
		# Graceful fallback to single 4K equirectangular panorama if cubemap faces are unavailable.
		var pano_tex := _load_fallback_panorama()
		if not pano_tex:
			return
		var pano_mat := PanoramaSkyMaterial.new()
		pano_mat.panorama = pano_tex
		pano_mat.filter = true
		pano_mat.energy_multiplier = sky_energy
		sky.sky_material = pano_mat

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
	env.glow_intensity = 0.36
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.1

	# Subtle golden desert depth fog (fog_sky_affect = 0 keeps the 6x4K sky razor-sharp!).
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

	for i in range(34):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var z := rng.randf_range(-180.0, 16.0)
		var sc := rng.randf_range(1.1, 2.5)
		var min_x := get_mountain_clearance_x(z) + 1.2 * sc
		var x := side * rng.randf_range(min_x, maxf(min_x + 12.0, 110.0))
		var cactus := CACTUS_SCENE.instantiate() as Node3D
		cactus.position = Vector3(x, -2.0, z)
		cactus.scale = Vector3(sc, sc, sc)
		cactus.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), rng.randf_range(-5.0, 5.0))
		add_child(cactus)


func _build_offpath_landmarks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91337420
	OFFPATH_LANDMARKS.build_landmarks(self, rng)
