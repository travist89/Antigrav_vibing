extends RefCounted

const ART_01 = preload("res://scenes/art/art_01_scorpion_eclipse.gd")
const ART_02 = preload("res://scenes/art/art_02_anubis_curse.gd")
const ART_03 = preload("res://scenes/art/art_03_rtx_obsidian_gold.gd")
const ART_04 = preload("res://scenes/art/art_04_sandstorm_inferno.gd")
const ART_05 = preload("res://scenes/art/art_05_blood_moon.gd")
const ART_06 = preload("res://scenes/art/art_06_pharaoh_tomb.gd")
const ART_07 = preload("res://scenes/art/art_07_scorpion_king_glowup.gd")
const ART_08 = preload("res://scenes/art/art_08_hades_comic_egypt.gd")
const ART_09 = preload("res://scenes/art/art_09_stargate_cyber_pharaoh.gd")
const ART_10 = preload("res://scenes/art/art_10_golden_mirage_godrays.gd")

const ART_STYLES := [
	null,
	ART_01,
	ART_02,
	ART_03,
	ART_04,
	ART_05,
	ART_06,
	ART_07,
	ART_08,
	ART_09,
	ART_10,
]

var _captured_defaults: bool = false
var _default_env: Environment = null
var _default_sky: Sky = null
var _default_sky_mat: Material = null
var _default_sky_energy: Variant = null
var _default_light_xform: Transform3D = Transform3D.IDENTITY
var _default_light_color: Color = Color.WHITE
var _default_light_energy: float = 1.25
var _default_light_shadow_blur: float = 1.0
var _default_light_shadow_bias: float = 0.1


func get_catalog_names() -> Array[String]:
	var names: Array[String] = ["0: Default 6x4K Egypt Sky"]
	for i: int in range(1, ART_STYLES.size()):
		var style_script: Variant = ART_STYLES[i]
		names.append(str(style_script.get_display_name()))
	return names


func capture_defaults(main_scene: Node3D) -> void:
	if _captured_defaults:
		return
	_captured_defaults = true

	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		# Shallow duplicate avoids deep-copying GPU Cubemap textures inside ShaderMaterial.
		_default_env = world_env.environment.duplicate(false) as Environment
		_default_sky = world_env.environment.sky
		if _default_sky != null:
			_default_sky_mat = _default_sky.sky_material
			if _default_sky_mat is ShaderMaterial:
				_default_sky_energy = (_default_sky_mat as ShaderMaterial).get_shader_parameter("sky_energy")

	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		_default_light_xform = sun.transform
		_default_light_color = sun.light_color
		_default_light_energy = sun.light_energy
		_default_light_shadow_blur = sun.shadow_blur
		_default_light_shadow_bias = sun.shadow_bias


func apply_style(main_scene: Node3D, fx_root: Node3D, index: int) -> Dictionary:
	capture_defaults(main_scene)
	var clamped: int = clampi(index, 0, ART_STYLES.size() - 1)

	# Clear previous style VFX/architecture immediately.
	for child: Node in fx_root.get_children():
		fx_root.remove_child(child)
		child.queue_free()

	# Restore clean baseline Environment, DirectionalLight, and Pyramid materials.
	_restore_defaults(main_scene)

	if clamped == 0:
		return {
			"name": "0. Default 6x4K Egypt Sky",
			"vibe": "Chef's pristine 6x4K golden-hour Egypt cubemap skybox & drifting 4K cloud dome",
		}

	var style_script: Variant = ART_STYLES[clamped]
	style_script.apply_art_style(main_scene, fx_root)
	return {
		"name": str(style_script.get_display_name()),
		"vibe": str(style_script.get_vibe()),
	}


func _restore_defaults(main_scene: Node3D) -> void:
	var world_env: WorldEnvironment = main_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and _default_env != null:
		var restored: Environment = _default_env.duplicate(false) as Environment
		if _default_sky != null:
			_default_sky.sky_material = _default_sky_mat
			if _default_sky_mat is ShaderMaterial and _default_sky_energy != null:
				(_default_sky_mat as ShaderMaterial).set_shader_parameter("sky_energy", _default_sky_energy)
			restored.sky = _default_sky
		world_env.environment = restored

	var sun: DirectionalLight3D = main_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.transform = _default_light_xform
		sun.light_color = _default_light_color
		sun.light_energy = _default_light_energy
		sun.shadow_enabled = true
		sun.shadow_blur = _default_light_shadow_blur
		sun.shadow_bias = _default_light_shadow_bias

	var hill: Node3D = main_scene.get_node_or_null("SisyphusHill") as Node3D
	if hill != null:
		_clear_material_overrides(hill)


func _clear_material_overrides(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.material_override != null:
			mi.material_override = null
	for child: Node in node.get_children():
		_clear_material_overrides(child)
