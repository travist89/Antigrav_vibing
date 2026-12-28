extends RefCounted

## High-Fidelity 1024x1024 Seamless PBR Ground Texture Loader & Cache (Godot 4.6.1).
## Loads baked 1024x1024 seamless PBR texture sets (Albedo, Sobel Normal, Roughness)
## from res://assets/textures/pbr/ground/ with full C++ mipmap generation so they work
## cleanly on first launch and headless runs (even before .import generation).
##
## Pattern mode mapping (backward-compatible with world_terrain_builder.gd):
##   0 = natural earth/grass/rock     (dirt_cobble_path / grass_lush / cliff_granite)
##   1 = urban San Francisco          (brick_lombard / asphalt_city / cliff_granite)
##   2 = alpine snow/ice              (snow_crisp / snow_crisp / cliff_granite)
##   3 = marble/temple flagstones     (marble_temple / grass_lush / cliff_granite)
##   4 = volcanic basalt/lava         (basalt_volcanic / basalt_volcanic / basalt_volcanic)
##   5 = urban/mustard specialty      (asphalt_city / cloud_mustard / cliff_granite)
##   6 = organic giant beanstalk      (dirt_cobble_path / grass_lush / cliff_mossy)
##   7 = cosmic Valhalla starstone    (marble_temple / basalt_volcanic / basalt_volcanic)
##   8 = Inside the Internet (PCB)    (pcb_gold_traces / silicon_carbon / heatsink_fins)

const GROUND_PBR_DIR := "res://assets/textures/pbr/ground"

const PATTERN_MODE_SETS: Dictionary = {
	0: {"trail": "dirt_cobble_path", "slope": "grass_lush", "cliff": "cliff_granite"},
	1: {"trail": "brick_lombard", "slope": "asphalt_city", "cliff": "cliff_granite"},
	2: {"trail": "snow_crisp", "slope": "snow_crisp", "cliff": "cliff_granite"},
	3: {"trail": "marble_temple", "slope": "grass_lush", "cliff": "cliff_granite"},
	4: {"trail": "basalt_volcanic", "slope": "basalt_volcanic", "cliff": "basalt_volcanic"},
	5: {"trail": "asphalt_city", "slope": "cloud_mustard", "cliff": "cliff_granite"},
	6: {"trail": "dirt_cobble_path", "slope": "grass_lush", "cliff": "cliff_mossy"},
	7: {"trail": "marble_temple", "slope": "basalt_volcanic", "cliff": "basalt_volcanic"},
	8: {"trail": "pcb_gold_traces", "slope": "silicon_carbon", "cliff": "heatsink_fins"},
}

const THEME_NAME_SETS: Dictionary = {
	"beanstalk": {"trail": "dirt_cobble_path", "slope": "grass_lush", "cliff": "cliff_mossy"},
	"grassy": {"trail": "dirt_cobble_path", "slope": "grass_lush", "cliff": "cliff_mossy"},
	"san_francisco": {"trail": "brick_lombard", "slope": "asphalt_city", "cliff": "cliff_granite"},
	"sf_asphalt": {"trail": "asphalt_city", "slope": "grass_lush", "cliff": "cliff_granite"},
	"snow": {"trail": "snow_crisp", "slope": "snow_crisp", "cliff": "cliff_granite"},
	"alpine": {"trail": "snow_crisp", "slope": "snow_crisp", "cliff": "cliff_granite"},
	"olympus": {"trail": "marble_temple", "slope": "grass_lush", "cliff": "cliff_granite"},
	"great_wall": {"trail": "marble_temple", "slope": "grass_lush", "cliff": "cliff_granite"},
	"volcano": {"trail": "basalt_volcanic", "slope": "basalt_volcanic", "cliff": "basalt_volcanic"},
	"tokyo": {"trail": "asphalt_city", "slope": "asphalt_city", "cliff": "cliff_granite"},
	"mustard": {"trail": "cloud_mustard", "slope": "cloud_mustard", "cliff": "cliff_granite"},
	"valhalla": {"trail": "marble_temple", "slope": "basalt_volcanic", "cliff": "basalt_volcanic"},
	"mars": {"trail": "dirt_cobble_path", "slope": "basalt_volcanic", "cliff": "cliff_granite"},
	"internet": {"trail": "pcb_gold_traces", "slope": "silicon_carbon", "cliff": "heatsink_fins"},
	"inside_the_internet": {"trail": "pcb_gold_traces", "slope": "silicon_carbon", "cliff": "heatsink_fins"},
	"motherboard": {"trail": "pcb_gold_traces", "slope": "silicon_carbon", "cliff": "heatsink_fins"},
}

static var _cache: Dictionary = {}
static var _tex_cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()
	_tex_cache.clear()


## Returns a cached Dictionary containing 9 seamless mipmapped 1024x1024 textures:
##   trail_albedo, trail_normal, trail_rough
##   slope_albedo, slope_normal, slope_rough
##   cliff_albedo, cliff_normal, cliff_rough
static func get_pbr_pack(pattern_mode: int) -> Dictionary:
	var mode := clampi(pattern_mode, 0, 8)
	if _cache.has(mode):
		return _cache[mode]

	var spec: Dictionary = PATTERN_MODE_SETS.get(mode, PATTERN_MODE_SETS[0])
	var pack := _assemble_pack(
		String(spec["trail"]),
		String(spec["slope"]),
		String(spec["cliff"])
	)
	_cache[mode] = pack
	return pack


## Returns a cached 9-texture PBR pack by named theme (e.g. "beanstalk", "san_francisco").
static func get_theme_pbr_set(theme_name: String) -> Dictionary:
	var key := theme_name.strip_edges().to_lower()
	var cache_key := "theme:" + key
	if _cache.has(cache_key):
		return _cache[cache_key]

	var spec: Dictionary = THEME_NAME_SETS.get(key, PATTERN_MODE_SETS[0])
	var pack := _assemble_pack(
		String(spec["trail"]),
		String(spec["slope"]),
		String(spec["cliff"])
	)
	_cache[cache_key] = pack
	return pack


## Convenience helper to bind a PBR pack onto a ShaderMaterial using level_terrain_detail.gdshader.
static func apply_to_shader_material(
	mat: ShaderMaterial,
	pattern_mode: int = 0,
	theme_name: String = ""
) -> void:
	if mat == null:
		return
	var pack := get_theme_pbr_set(theme_name) if not theme_name.is_empty() else get_pbr_pack(pattern_mode)
	if pack.is_empty():
		return
	mat.set_shader_parameter("use_pbr_maps", true)
	mat.set_shader_parameter("trail_albedo_tex", pack["trail_albedo"])
	mat.set_shader_parameter("trail_normal_tex", pack["trail_normal"])
	mat.set_shader_parameter("trail_rough_tex", pack["trail_rough"])
	mat.set_shader_parameter("slope_albedo_tex", pack["slope_albedo"])
	mat.set_shader_parameter("slope_normal_tex", pack["slope_normal"])
	mat.set_shader_parameter("slope_rough_tex", pack["slope_rough"])
	mat.set_shader_parameter("cliff_albedo_tex", pack["cliff_albedo"])
	mat.set_shader_parameter("cliff_normal_tex", pack["cliff_normal"])
	mat.set_shader_parameter("cliff_rough_tex", pack["cliff_rough"])


static func _assemble_pack(trail_mat: String, slope_mat: String, cliff_mat: String) -> Dictionary:
	var trail := _load_material_set(trail_mat)
	var slope := _load_material_set(slope_mat)
	var cliff := _load_material_set(cliff_mat)
	return {
		"trail_albedo": trail["albedo"],
		"trail_normal": trail["normal"],
		"trail_rough": trail["rough"],
		"slope_albedo": slope["albedo"],
		"slope_normal": slope["normal"],
		"slope_rough": slope["rough"],
		"cliff_albedo": cliff["albedo"],
		"cliff_normal": cliff["normal"],
		"cliff_rough": cliff["rough"],
	}


static func _load_material_set(mat_name: String) -> Dictionary:
	var base_path := "%s/%s" % [GROUND_PBR_DIR, mat_name]
	var albedo := _load_baked_texture(base_path + "_albedo.png", false)
	var normal := _load_baked_texture(base_path + "_normal.png", false)
	var rough := _load_baked_texture(base_path + "_rough.png", true)

	if albedo == null:
		albedo = _make_fallback_texture(Color(0.55, 0.55, 0.55), false)
	if normal == null:
		normal = _make_fallback_texture(Color(0.5, 0.5, 1.0), false)
	if rough == null:
		rough = _make_fallback_texture(Color(0.82, 0.82, 0.82), true)

	return {
		"albedo": albedo,
		"normal": normal,
		"rough": rough,
	}


static func _load_baked_texture(res_path: String, is_roughness: bool) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]

	var tex: Texture2D = null
	# Load directly from PNG file + generate_mipmaps() so textures work immediately
	# on fresh clones and headless verification without requiring pre-generated .import files.
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK and not img.is_empty():
			if is_roughness:
				if img.get_format() != Image.FORMAT_L8:
					img.convert(Image.FORMAT_L8)
			else:
				if img.get_format() != Image.FORMAT_RGB8:
					img.convert(Image.FORMAT_RGB8)
			if not img.has_mipmaps():
				img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)

	# Fallback for exported PCK builds where resources are packed inside res://
	if tex == null and ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is Texture2D:
			tex = loaded as Texture2D

	if tex != null:
		_tex_cache[res_path] = tex
	return tex


static func _make_fallback_texture(fill_color: Color, is_roughness: bool) -> ImageTexture:
	var fmt := Image.FORMAT_L8 if is_roughness else Image.FORMAT_RGB8
	var img := Image.create(4, 4, false, fmt)
	img.fill(fill_color)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
