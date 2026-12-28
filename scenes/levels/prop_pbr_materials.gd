extends RefCounted

## Reusable Triplanar PBR Material Factory for Close-Up & Mid-Tier Props (Godot 4.6.1).
## Loads baked 512x512 seamless Albedo + Sobel Normal + Roughness PNG sets from
## `res://assets/textures/pbr/props/` via Image.load + generate_mipmaps() so fresh clones
## and headless runs work immediately without requiring `.import` files first.
##
## Uses object-space triplanar mapping (`uv1_triplanar = true`) so every procedural mesh
## (ArrayMesh, SphereMesh, CylinderMesh, BoxMesh, MultiMesh) receives distortion-free,
## razor-sharp PBR surface detail automatically.

const PROP_TEX_DIR := "res://assets/textures/pbr/props/"

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}


static func _load_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path] as Texture2D
	var tex: Texture2D = null
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
	if tex == null and ResourceLoader.exists(res_path):
		tex = load(res_path) as Texture2D
	_tex_cache[res_path] = tex
	return tex


static func _build_pbr_mat(
	tex_set: String,
	tint: Color,
	uv_scale: Vector3,
	normal_scale: float,
	roughness_val: float,
	metallic_val: float,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0,
	alpha: float = 1.0,
	use_vertex_color: bool = false
) -> StandardMaterial3D:
	var key := "%s|%s|%.2f_%.2f_%.2f|%.2f|%.2f|%.2f|%s|%.2f|%.2f|%d" % [
		tex_set,
		tint.to_html(true),
		uv_scale.x, uv_scale.y, uv_scale.z,
		normal_scale,
		roughness_val,
		metallic_val,
		emissive.to_html(false),
		emissive_energy,
		alpha,
		int(use_vertex_color),
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D

	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint.r, tint.g, tint.b, alpha)
	m.vertex_color_use_as_albedo = use_vertex_color
	m.roughness = clampf(roughness_val, 0.05, 1.0)
	m.metallic = clampf(metallic_val, 0.0, 1.0)

	var alb := _load_tex(PROP_TEX_DIR + tex_set + "_albedo.png")
	var nrm := _load_tex(PROP_TEX_DIR + tex_set + "_normal.png")
	var rgh := _load_tex(PROP_TEX_DIR + tex_set + "_roughness.png")

	if alb != null:
		m.albedo_texture = alb
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = normal_scale
	if rgh != null:
		m.roughness_texture = rgh
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	# Crisp object-space triplanar mapping so procedural & swaying props stay razor-sharp.
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_triplanar_sharpness = 4.2
	m.uv1_scale = uv_scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	if emissive_energy > 0.01:
		m.emission_enabled = true
		m.emission = emissive
		m.emission_energy_multiplier = emissive_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED

	_mat_cache[key] = m
	return m


## Deep vertical furrowed oak/pine bark with lichen specks.
static func get_bark_mat(
	tint: Color = Color(0.84, 0.74, 0.64),
	roughness_mult: float = 1.0
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"bark_oak",
		tint,
		Vector3(0.62, 0.45, 0.62),
		1.70,
		0.94 * roughness_mult,
		0.02
	)


## Dense overlapping botanical leaf clusters (`variant = "leaves"` or `"blossom"`).
static func get_foliage_mat(
	tint: Color = Color(0.76, 0.96, 0.72),
	variant: String = "leaves",
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0,
	alpha: float = 1.0
) -> StandardMaterial3D:
	var tex_set := "foliage_blossom" if variant == "blossom" else "foliage_leaves"
	return _build_pbr_mat(
		tex_set,
		tint,
		Vector3(0.58, 0.58, 0.58),
		1.55,
		0.84,
		0.02,
		emissive,
		emissive_energy,
		alpha
	)


## Chiseled fractured granite boulder with dark cracks, quartz speckles & moss crevices.
static func get_rock_mat(
	tint: Color = Color(0.88, 0.87, 0.84),
	roughness_mult: float = 1.0,
	metallic: float = 0.04
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"rock_mossy",
		tint,
		Vector3(0.50, 0.50, 0.50),
		1.75,
		0.92 * roughness_mult,
		metallic
	)


## Painted horizontal wood clapboard siding (ideal for Painted Ladies Victorians & cottages).
static func get_siding_mat(
	tint: Color = Color(0.96, 0.94, 0.88),
	roughness_mult: float = 1.0,
	use_vertex_color: bool = false,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"wood_clapboard",
		tint,
		Vector3(0.52, 0.52, 0.52),
		1.45,
		0.76 * roughness_mult,
		0.03,
		emissive,
		emissive_energy,
		1.0,
		use_vertex_color
	)


## Crisp weathered running-bond brick wall with recessed mortar lines.
static func get_brick_mat(
	tint: Color = Color(0.94, 0.88, 0.84),
	roughness_mult: float = 1.0
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"brick_wall",
		tint,
		Vector3(0.56, 0.56, 0.56),
		1.65,
		0.92 * roughness_mult,
		0.02
	)


## Overlapping slate/cedar roof shingles with strong bevel relief.
static func get_shingle_mat(
	tint: Color = Color(0.76, 0.74, 0.78),
	roughness_mult: float = 1.0,
	use_vertex_color: bool = false
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"roof_shingles",
		tint,
		Vector3(0.58, 0.58, 0.58),
		1.65,
		0.84 * roughness_mult,
		0.06,
		Color(0, 0, 0, 0),
		0.0,
		1.0,
		use_vertex_color
	)


## Brushed iron/steel with panel seams, rivets & subtle patina.
static func get_metal_mat(
	tint: Color = Color(0.72, 0.74, 0.78),
	metallic: float = 0.72,
	roughness_mult: float = 0.85
) -> StandardMaterial3D:
	return _build_pbr_mat(
		"metal_brushed",
		tint,
		Vector3(0.72, 0.72, 0.72),
		1.40,
		0.58 * roughness_mult,
		metallic
	)
