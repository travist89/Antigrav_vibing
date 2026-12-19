extends RefCounted

## Reusable 6x4K Cubemap + Drifting Cloud Dome + HDR Sun/Mie Skybox Loader.
## Mirrors EgyptBackdrop's exact 3-layer sky architecture (egypt_layered_sky.gdshader)
## so every level and the Duat Underworld get razor-sharp 6x4K photorealistic skies
## with zero .import race conditions on fresh clones.

const LAYERED_SKY_SHADER := preload("res://scenes/scenery/egypt_layered_sky.gdshader")
const DEFAULT_CLOUD_LAYER_PATH := "res://assets/textures/skybox/clouds_4k.png"

const CUBEMAP_FACE_FILES: Array[String] = [
	"px.jpg", # +X (Right)
	"nx.jpg", # -X (Left)
	"py.jpg", # +Y (Top)
	"ny.jpg", # -Y (Bottom)
	"pz.jpg", # +Z (Back)
	"nz.jpg", # -Z (Front)
]

static var _cubemap_cache: Dictionary = {}
static var _cloud_tex_cache: Dictionary = {}


static func load_cubemap(skybox_dir: String) -> Cubemap:
	if skybox_dir.is_empty():
		return null
	if _cubemap_cache.has(skybox_dir):
		var cached: Variant = _cubemap_cache[skybox_dir]
		if cached is Cubemap:
			return cached as Cubemap

	var face_images: Array[Image] = []
	for fname in CUBEMAP_FACE_FILES:
		var res_path := "%s/%s" % [skybox_dir.trim_suffix("/"), fname]
		var abs_path := ProjectSettings.globalize_path(res_path)
		if not FileAccess.file_exists(abs_path):
			return null
		var img := Image.load_from_file(abs_path)
		if img == null or img.is_empty():
			return null
		if img.get_format() != Image.FORMAT_RGB8:
			img.convert(Image.FORMAT_RGB8)
		img.generate_mipmaps()
		face_images.append(img)

	var cubemap := Cubemap.new()
	var err := cubemap.create_from_images(face_images)
	if err != OK:
		push_warning("SkyboxLoader: Failed to build Cubemap from %s (err=%d)" % [skybox_dir, err])
		return null

	_cubemap_cache[skybox_dir] = cubemap
	return cubemap


static func load_cloud_texture(cloud_path: String) -> Texture2D:
	var path := cloud_path if not cloud_path.is_empty() else DEFAULT_CLOUD_LAYER_PATH
	if _cloud_tex_cache.has(path):
		var cached: Variant = _cloud_tex_cache[path]
		if cached is Texture2D:
			return cached as Texture2D

	var abs_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.load_from_file(abs_path)
	if img == null or img.is_empty():
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cloud_tex_cache[path] = tex
	return tex


static func build_layered_sky(skybox_dir: String, cfg: Dictionary = {}) -> Sky:
	var cubemap := load_cubemap(skybox_dir)
	if cubemap == null or LAYERED_SKY_SHADER == null:
		return null

	var mat := ShaderMaterial.new()
	mat.shader = LAYERED_SKY_SHADER
	mat.set_shader_parameter("base_cubemap", cubemap)
	mat.set_shader_parameter("sky_energy", float(cfg.get("sky_energy", 1.05)))

	var enable_clouds := bool(cfg.get("enable_cloud_layer", true))
	var cloud_tex := load_cloud_texture(str(cfg.get("cloud_layer_path", DEFAULT_CLOUD_LAYER_PATH)))
	if enable_clouds and cloud_tex != null:
		mat.set_shader_parameter("cloud_layer", cloud_tex)
		mat.set_shader_parameter("enable_cloud_layer", true)
		mat.set_shader_parameter("cloud_opacity", float(cfg.get("cloud_opacity", 0.52)))
		mat.set_shader_parameter("cloud_uv_scale", float(cfg.get("cloud_uv_scale", 0.42)))
		mat.set_shader_parameter("cloud_dome_curvature", float(cfg.get("cloud_dome_curvature", 0.32)))
		mat.set_shader_parameter("cloud_drift_speed", float(cfg.get("cloud_drift_speed", 0.0035)))
		mat.set_shader_parameter("cloud_lit_color", cfg.get("cloud_lit_color", Color(1.0, 0.92, 0.80)))
		mat.set_shader_parameter("cloud_shadow_color", cfg.get("cloud_shadow_color", Color(0.38, 0.40, 0.48)))
		mat.set_shader_parameter("cloud_silver_lining", float(cfg.get("cloud_silver_lining", 0.85)))
		mat.set_shader_parameter("cloud_horizon_fade_min", float(cfg.get("cloud_horizon_fade_min", 0.05)))
		mat.set_shader_parameter("cloud_horizon_fade_max", float(cfg.get("cloud_horizon_fade_max", 0.26)))
	else:
		mat.set_shader_parameter("enable_cloud_layer", false)

	mat.set_shader_parameter("use_scene_sun_direction", bool(cfg.get("use_scene_sun_direction", false)))
	mat.set_shader_parameter("sun_azimuth_deg", float(cfg.get("sun_azimuth_deg", -14.0)))
	mat.set_shader_parameter("sun_elevation_deg", float(cfg.get("sun_elevation_deg", 16.0)))
	mat.set_shader_parameter("sun_disc_color", cfg.get("sun_disc_color", Color(1.0, 0.90, 0.72)))
	mat.set_shader_parameter("sun_disc_size", float(cfg.get("sun_disc_size", 1.1)))
	mat.set_shader_parameter("sun_disc_intensity", float(cfg.get("sun_disc_intensity", 2.4)))
	mat.set_shader_parameter("mie_g", float(cfg.get("mie_g", 0.82)))
	mat.set_shader_parameter("mie_intensity", float(cfg.get("mie_intensity", 0.16)))
	mat.set_shader_parameter("horizon_haze_color", cfg.get("horizon_haze_color", Color(0.82, 0.76, 0.68)))
	mat.set_shader_parameter("horizon_haze_strength", float(cfg.get("horizon_haze_strength", 0.18)))
	mat.set_shader_parameter("horizon_haze_falloff", float(cfg.get("horizon_haze_falloff", 11.0)))
	mat.set_shader_parameter("heat_shimmer_strength", float(cfg.get("heat_shimmer_strength", 0.0)))
	mat.set_shader_parameter("heat_shimmer_speed", float(cfg.get("heat_shimmer_speed", 2.0)))

	# Ensure cloud_layer is bound even when upper clouds are off so horizon mist wisps can animate.
	if cloud_tex != null:
		mat.set_shader_parameter("cloud_layer", cloud_tex)
	mat.set_shader_parameter("blur_below_horizon", bool(cfg.get("blur_below_horizon", true)))
	mat.set_shader_parameter("ground_blur_lod", float(cfg.get("ground_blur_lod", 7.5)))
	mat.set_shader_parameter("ground_mist_strength", float(cfg.get("ground_mist_strength", 0.98)))
	mat.set_shader_parameter("ground_mist_color", cfg.get("ground_mist_color", cfg.get("fog_color", cfg.get("ground_bottom", Color(0.55, 0.62, 0.70)))))
	mat.set_shader_parameter("ground_mist_speed", float(cfg.get("ground_mist_speed", 0.015)))

	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_512
	sky.sky_material = mat
	return sky
