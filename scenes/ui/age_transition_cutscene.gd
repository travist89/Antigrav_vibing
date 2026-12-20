extends Node3D

## Pokémon-Style Live 3D Age-Transition Evolution Cutscene (Godot 4.6.1).
## Mounts cleanly at (0, 760, 0) with a dramatic dark-blue/gold spotlight dome,
## glowing pedestal ring, the real frozen broken_leg_player.tscn rig styled via
## PrototypeManager.apply_prototype(), a 14-sphere 3D poof cloud + star burst,
## mid-cloud model evolution swap, and a celebratory Pokémon-style victory banner.

signal transition_finished()

const PLAYER_SCENE := preload("res://scenes/player/broken_leg_player.tscn")
const PROTOTYPE_MANAGER := preload("res://scenes/player/prototypes/prototype_manager.gd")

const STAGE_ORIGIN := Vector3(0.0, 760.0, 0.0)
const HIP_LOCAL_POS := Vector3(0.0, 0.82, 0.16)
const BASE_FACING_YAW := PI - 0.18
const LEG_SHOWCASE_YAW := -0.72

const PHASE1_END := 1.80
const POOF_START := 2.08
const SWAP_TIME := 2.40
const PHASE2_END := 3.10
const FADE_OUT_START := 4.65
const TOTAL_DURATION := 5.20

const PUFF_COUNT := 14

var _built: bool = false
var _active: bool = false
var _elapsed: float = 0.0
var _model_index: int = 1
var _from_age: int = 0
var _to_age: int = 1
var _swapped: bool = false
var _sparkle_burst_fired: bool = false
var _reveal_banner_shown: bool = false

# 3D stage nodes
var _stage_root: Node3D = null
var _camera: Camera3D = null
var _dome_mat: ShaderMaterial = null
var _spotlight: SpotLight3D = null
var _rim_light: OmniLight3D = null
var _fill_light: OmniLight3D = null
var _spot_beam_mat: StandardMaterial3D = null
var _pedestal_ring: MeshInstance3D = null
var _pedestal_ring_mat: StandardMaterial3D = null
var _rising_ring: MeshInstance3D = null
var _rising_ring_mat: StandardMaterial3D = null

var _character_pivot: Node3D = null
var _rig: Node3D = null
var _leg_part_baselines: Dictionary = {}

# 14 billowing 3D poof spheres + star/sparkle burst
var _poof_root: Node3D = null
var _poof_spheres: Array[Dictionary] = []
var _sparkle_burst: CPUParticles3D = null
var _ambient_sparkles: CPUParticles3D = null

# UI overlay nodes
var _ui_layer: CanvasLayer = null
var _flash_rect: ColorRect = null
var _fade_rect: ColorRect = null
var _letterbox_top: ColorRect = null
var _letterbox_bot: ColorRect = null
var _dialogue_panel: PanelContainer = null
var _dialogue_label: Label = null
var _banner_panel: PanelContainer = null
var _banner_title: Label = null
var _banner_subtitle: Label = null
var _skip_hint: Label = null


func _ready() -> void:
	name = "AgeTransitionCutscene"
	set_process(false)
	set_process_unhandled_input(false)


## Public API: Plays the ~5.2s Pokémon-style evolution cutscene from `from_age` to `to_age`.
func start_transition(model_index: int, from_age: int, to_age: int) -> void:
	_model_index = clampi(model_index, 0, 5)
	_from_age = clampi(from_age, 0, 2)
	_to_age = clampi(to_age, 0, 2)

	if not _built:
		_build_stage()
		_build_ui()
		_built = true

	global_position = STAGE_ORIGIN
	_stage_root.visible = true
	_ui_layer.visible = true

	_elapsed = 0.0
	_swapped = false
	_sparkle_burst_fired = false
	_reveal_banner_shown = false

	# Reset character transform & apply starting age appearance.
	_character_pivot.position = Vector3.ZERO
	_character_pivot.rotation = Vector3(0.0, BASE_FACING_YAW, 0.0)
	_character_pivot.scale = Vector3.ONE
	_apply_rig_age(_from_age)

	# Reset lighting & dome aura.
	if _dome_mat != null:
		_dome_mat.set_shader_parameter("energy_boost", 0.0)
	if _spotlight != null:
		_spotlight.light_energy = 2.35
	if _rim_light != null:
		_rim_light.light_energy = 1.05
	if _fill_light != null:
		_fill_light.light_energy = 0.62
	if _spot_beam_mat != null:
		_spot_beam_mat.albedo_color = Color(1.0, 0.88, 0.45, 0.065)
	if _pedestal_ring_mat != null:
		_pedestal_ring_mat.emission_energy_multiplier = 1.15

	# Reset rising celebratory ring.
	_rising_ring.visible = false
	_rising_ring.position = Vector3(0.0, 0.08, 0.0)
	_rising_ring.scale = Vector3.ONE
	_rising_ring_mat.albedo_color.a = 0.0

	# Reset 14 poof cloud spheres.
	for puff in _poof_spheres:
		var mesh_inst := puff["node"] as MeshInstance3D
		var mat := puff["mat"] as StandardMaterial3D
		mesh_inst.visible = false
		mesh_inst.position = Vector3.ZERO
		mesh_inst.scale = Vector3(0.01, 0.01, 0.01)
		mat.albedo_color.a = 0.0

	# Reset particles.
	if _sparkle_burst != null:
		_sparkle_burst.emitting = false
		_sparkle_burst.restart()
	if _ambient_sparkles != null:
		_ambient_sparkles.emitting = true

	# Reset UI state.
	_letterbox_top.visible = true
	_letterbox_bot.visible = true
	_dialogue_panel.visible = true
	_dialogue_panel.modulate.a = 1.0
	_dialogue_label.text = "WHAT? YOUR CLIMBER IS AGING UP!"
	_banner_panel.visible = false
	_banner_panel.modulate.a = 0.0
	_skip_hint.visible = true

	_flash_rect.visible = true
	_flash_rect.color = Color(1.0, 0.94, 0.72, 0.0)
	_fade_rect.visible = true
	_fade_rect.color = Color(0.02, 0.03, 0.08, 1.0)

	# Activate cutscene camera and place at starting angle.
	_camera.current = true
	_update_camera(0.0)

	_active = true
	set_process(true)
	set_process_unhandled_input(true)


## Public API: Stops the cutscene cleanly and hides all stage/UI elements.
func stop_transition() -> void:
	_active = false
	set_process(false)
	set_process_unhandled_input(false)
	if _camera != null:
		_camera.current = false
	if _stage_root != null:
		_stage_root.visible = false
	if _ui_layer != null:
		_ui_layer.visible = false
	if _sparkle_burst != null:
		_sparkle_burst.emitting = false
	if _ambient_sparkles != null:
		_ambient_sparkles.emitting = false


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				stop_transition()
				transition_finished.emit()


func _process(delta: float) -> void:
	if not _active:
		return

	var dt := minf(delta, 0.05)
	_elapsed += dt

	# Smooth fade-in (0.0s - 0.28s) and fade-out (4.65s - 5.20s).
	if _elapsed < 0.28:
		var fi := clampf(_elapsed / 0.28, 0.0, 1.0)
		_fade_rect.color = Color(0.02, 0.03, 0.08, 1.0 - fi)
	elif _elapsed >= FADE_OUT_START:
		var fo := clampf((_elapsed - FADE_OUT_START) / (TOTAL_DURATION - FADE_OUT_START), 0.0, 1.0)
		_fade_rect.color = Color(0.02, 0.03, 0.08, fo * fo)
	else:
		_fade_rect.color.a = 0.0

	# Rotate pedestal ring subtly for life.
	if _pedestal_ring != null:
		_pedestal_ring.rotation.y += dt * (0.45 if _elapsed < PHASE1_END else 1.45)

	# Update camera choreography across all phases.
	_update_camera(_elapsed)

	# --- PHASE 1 (0.0s - 1.8s): "Wait... What?" ---
	if _elapsed < PHASE1_END:
		var p1 := clampf(_elapsed / PHASE1_END, 0.0, 1.0)
		var shake_amp := lerpf(0.004, 0.042, p1 * p1)
		_character_pivot.position = Vector3(
			sin(_elapsed * 34.0) * shake_amp,
			absf(sin(_elapsed * 11.0)) * 0.025 * p1,
			cos(_elapsed * 29.0) * shake_amp * 0.65
		)
		var pulse := 1.0 + sin(_elapsed * 10.0) * 0.028 * p1
		_character_pivot.scale = Vector3.ONE * pulse
		_character_pivot.rotation.y = BASE_FACING_YAW + sin(_elapsed * 3.5) * 0.04

		if _pedestal_ring_mat != null:
			_pedestal_ring_mat.emission_energy_multiplier = 1.15 + 0.55 * sin(_elapsed * 6.0) * p1
		if _dome_mat != null:
			_dome_mat.set_shader_parameter("energy_boost", p1 * 0.22)

	# --- PHASE 2 & 3 (1.8s - 3.1s): Evolution Flash + POOF CLOUD + Model Swap at 2.4s ---
	elif _elapsed < PHASE2_END:
		var p2 := clampf((_elapsed - PHASE1_END) / (PHASE2_END - PHASE1_END), 0.0, 1.0)

		# Accelerating Pokémon-style scale & glow pulse leading into the poof cloud!
		var pulse_freq := lerpf(16.0, 42.0, p2)
		var pre_swap_amp := 1.0 - clampf((_elapsed - SWAP_TIME) / 0.45, 0.0, 1.0)
		var pulse_val := sin(_elapsed * pulse_freq)
		var scale_pulse := 1.0 + pulse_val * 0.14 * pre_swap_amp
		_character_pivot.scale = Vector3(scale_pulse, 1.0 + (1.0 - scale_pulse) * 0.55, scale_pulse)
		var jitter := 0.045 * pre_swap_amp
		_character_pivot.position = Vector3(
			sin(_elapsed * 52.0) * jitter,
			0.04 * sin(_elapsed * 22.0) * pre_swap_amp,
			cos(_elapsed * 47.0) * jitter
		)

		# Controlled spotlight & dome energy surge (capped to avoid blowing out).
		var surge := sin(p2 * PI)
		if _spotlight != null:
			_spotlight.light_energy = 2.35 + surge * 1.65
		if _pedestal_ring_mat != null:
			_pedestal_ring_mat.emission_energy_multiplier = 1.5 + surge * 1.9
		if _spot_beam_mat != null:
			_spot_beam_mat.albedo_color.a = 0.065 + surge * 0.11
		if _dome_mat != null:
			_dome_mat.set_shader_parameter("energy_boost", 0.22 + surge * 0.65)

		# Brief golden-white screen flash peaking right at SWAP_TIME (2.4s).
		var dist_to_swap := absf(_elapsed - SWAP_TIME)
		var flash_alpha := clampf(1.0 - (dist_to_swap / 0.28), 0.0, 1.0)
		_flash_rect.color = Color(1.0, 0.95, 0.74, flash_alpha * flash_alpha * 0.78)

		# Fade out Phase 1 dialogue box once poof erupts.
		if _elapsed > POOF_START:
			_dialogue_panel.modulate.a = clampf(1.0 - (_elapsed - POOF_START) / 0.30, 0.0, 1.0)

		# Trigger bursting star/sparkle particles right as the poof erupts.
		if not _sparkle_burst_fired and _elapsed >= POOF_START + 0.08:
			_sparkle_burst_fired = true
			if _sparkle_burst != null:
				_sparkle_burst.restart()
				_sparkle_burst.emitting = true

		# PHASE 3 (2.4s): Swap the real player rig while hidden inside the poof cloud!
		if not _swapped and _elapsed >= SWAP_TIME:
			_swapped = true
			_apply_rig_age(_to_age)

	# --- PHASE 4 (3.1s - 5.2s): Triumphant Reveal! ---
	else:
		# Ensure swap always happened even on a huge delta spike.
		if not _swapped:
			_swapped = true
			_apply_rig_age(_to_age)

		var p4 := clampf((_elapsed - PHASE2_END) / (TOTAL_DURATION - PHASE2_END), 0.0, 1.0)

		# Settle character into heroic triumphant pose with gentle breathing.
		var settle := 1.0 - clampf(p4 * 3.2, 0.0, 1.0)
		var hero_pop := 1.0 + sin(minf(p4 * 3.5, 1.0) * PI) * 0.06
		_character_pivot.scale = Vector3.ONE * hero_pop
		_character_pivot.position = Vector3(0.0, sin(_elapsed * 2.6) * 0.025, 0.0)
		_character_pivot.rotation.y = BASE_FACING_YAW + sin(_elapsed * 1.1) * 0.065

		# Relax lighting to warm heroic showcase.
		if _spotlight != null:
			_spotlight.light_energy = lerpf(3.2, 2.55, 1.0 - settle)
		if _pedestal_ring_mat != null:
			_pedestal_ring_mat.emission_energy_multiplier = 1.65 + 0.35 * sin(_elapsed * 4.0)
		if _spot_beam_mat != null:
			_spot_beam_mat.albedo_color.a = 0.085
		if _dome_mat != null:
			_dome_mat.set_shader_parameter("energy_boost", lerpf(0.65, 0.38, p4))
		_flash_rect.color.a = 0.0
		_dialogue_panel.visible = false

		# Celebratory golden ring rising smoothly around the evolved character!
		_rising_ring.visible = true
		var ring_t := clampf((_elapsed - PHASE2_END) / 1.45, 0.0, 1.0)
		var ring_ease := 1.0 - pow(1.0 - ring_t, 2.0)
		_rising_ring.position.y = lerpf(0.06, 2.95, ring_ease)
		var ring_scale := lerpf(0.92, 1.38, ring_ease)
		_rising_ring.scale = Vector3(ring_scale, 1.0, ring_scale)
		_rising_ring.rotation.y = ring_t * TAU * 0.65
		var ring_alpha := sin(ring_t * PI)
		_rising_ring_mat.albedo_color.a = ring_alpha * 0.92

		# Show Pokémon-style victory banner!
		if not _reveal_banner_shown:
			_reveal_banner_shown = true
			_show_victory_banner(_to_age)
		_banner_panel.modulate.a = clampf((_elapsed - PHASE2_END) / 0.35, 0.0, 1.0)

	# Update the 14 billowing 3D poof cloud spheres across Phase 2 -> early Phase 4 (2.08s - 3.65s).
	_update_poof_cloud(_elapsed)

	if _elapsed >= TOTAL_DURATION:
		stop_transition()
		transition_finished.emit()


func _update_camera(t: float) -> void:
	if not is_instance_valid(_camera) or not is_instance_valid(_stage_root):
		return

	var cam_pos := Vector3.ZERO
	var look_target := Vector3(0.0, 1.05, 0.0)

	if t < PHASE1_END:
		# Phase 1: Slow dramatic zoom-in & orbit around the character.
		var u := clampf(t / PHASE1_END, 0.0, 1.0)
		var ease_u := u * u * (3.0 - 2.0 * u)
		var ang := lerpf(-0.42, 0.24, ease_u)
		var radius := lerpf(5.45, 4.15, ease_u)
		var height := lerpf(1.75, 1.42, ease_u)
		cam_pos = Vector3(sin(ang) * radius, height, cos(ang) * radius)
		look_target = Vector3(0.0, 1.05, 0.0)
	elif t < PHASE2_END:
		# Phase 2: Slight pullback as the poof cloud billows out, with subtle tension shake.
		var u := clampf((t - PHASE1_END) / (PHASE2_END - PHASE1_END), 0.0, 1.0)
		var ease_u := u * u * (3.0 - 2.0 * u)
		var ang := lerpf(0.24, -0.14, ease_u)
		var radius := lerpf(4.15, 5.05, ease_u)
		var height := lerpf(1.42, 1.62, ease_u)
		var shake := sin(u * PI) * 0.055
		cam_pos = Vector3(
			sin(ang) * radius + sin(t * 41.0) * shake,
			height + cos(t * 37.0) * shake * 0.7,
			cos(ang) * radius
		)
		look_target = Vector3(0.0, 1.08, 0.0)
	else:
		# Phase 4: Heroic slow push-in & slight low-angle framing to showcase the evolved form!
		var u := clampf((t - PHASE2_END) / (TOTAL_DURATION - PHASE2_END), 0.0, 1.0)
		var ease_u := 1.0 - pow(1.0 - u, 2.2)
		var ang := lerpf(-0.14, 0.10, ease_u)
		var radius := lerpf(4.95, 3.85, ease_u)
		var height := lerpf(1.48, 1.24, ease_u)
		cam_pos = Vector3(sin(ang) * radius, height, cos(ang) * radius)
		look_target = Vector3(0.0, 1.06, 0.0)

	_camera.position = cam_pos
	_camera.look_at(_stage_root.to_global(look_target), Vector3.UP)


func _update_poof_cloud(t: float) -> void:
	var poof_end := 3.65
	if t < POOF_START or t > poof_end:
		for puff in _poof_spheres:
			(puff["node"] as MeshInstance3D).visible = false
		return

	var pt := clampf((t - POOF_START) / (poof_end - POOF_START), 0.0, 1.0)
	# Fast billow-out (0.0 -> 0.26), hold thick around swap (0.26 -> 0.50), then expand & dissipate (0.50 -> 1.0).
	var expand_curve := 1.0 - pow(1.0 - clampf(pt / 0.45, 0.0, 1.0), 3.0)
	var drift_extra := clampf((pt - 0.45) / 0.55, 0.0, 1.0)

	var alpha := 1.0
	if pt < 0.14:
		alpha = pt / 0.14
	elif pt > 0.52:
		alpha = 1.0 - clampf((pt - 0.52) / 0.48, 0.0, 1.0)
		alpha = alpha * alpha

	for puff in _poof_spheres:
		var mesh_inst := puff["node"] as MeshInstance3D
		var mat := puff["mat"] as StandardMaterial3D
		var dir: Vector3 = puff["dir"]
		var max_dist: float = puff["dist"]
		var base_scale: float = puff["scale"]
		var phase: float = puff["phase"]

		mesh_inst.visible = alpha > 0.01
		if not mesh_inst.visible:
			continue

		var dist := max_dist * (0.28 + 0.72 * expand_curve + 0.65 * drift_extra)
		var billow_pos := dir * dist + Vector3(0.0, drift_extra * 0.55 + sin(t * 5.0 + phase) * 0.08, 0.0)
		mesh_inst.position = billow_pos

		var size_mul := base_scale * lerpf(0.35, 1.28, expand_curve) * lerpf(1.0, 1.35, drift_extra)
		mesh_inst.scale = Vector3.ONE * size_mul
		mesh_inst.rotation = Vector3(t * 0.9 + phase, t * 1.1 - phase, 0.0)
		mat.albedo_color.a = clampf(alpha * 0.96, 0.0, 1.0)


func _show_victory_banner(to_age: int) -> void:
	_banner_panel.visible = true
	if to_age == 1:
		_banner_title.text = "CONGRATULATIONS! YOU EVOLVED INTO AN ADULT!"
		_banner_subtitle.text = "Your Giant 3rd Leg has awakened! Swing, Pole-Vault & Smash!"
	elif to_age == 2:
		_banner_title.text = "CONGRATULATIONS! YOU EVOLVED INTO OLD AGE!"
		_banner_subtitle.text = "Silver hair, compact 3rd leg — pop ED Pills to reclaim your power!"
	else:
		_banner_title.text = "CONGRATULATIONS! YOU EVOLVED!"
		_banner_subtitle.text = "A brand new chapter of the climb begins!"


# ---------------------------------------------------------------------------
# 3D Stage Construction
# ---------------------------------------------------------------------------

func _build_stage() -> void:
	_stage_root = Node3D.new()
	_stage_root.name = "EvolutionStageRoot"
	add_child(_stage_root)

	_camera = Camera3D.new()
	_camera.name = "EvolutionCamera"
	_camera.fov = 46.0
	_camera.near = 0.1
	_camera.far = 220.0
	_camera.current = false
	_stage_root.add_child(_camera)

	_build_evolution_dome()
	_build_lighting_and_pedestal()
	_build_player_rig()
	_build_poof_cloud_and_sparkles()


func _build_evolution_dome() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 65.0
	sphere.height = 130.0
	sphere.radial_segments = 32
	sphere.rings = 18

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;

uniform float energy_boost : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 dir = normalize(NODE_POSITION_WORLD - (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float h = clamp(-dir.y * 0.5 + 0.5, 0.0, 1.0);

	// Dramatic Pokémon-style deep midnight-blue to sapphire backdrop with subtle gold aura
	vec3 deep_navy = vec3(0.025, 0.045, 0.13);
	vec3 mid_indigo = vec3(0.055, 0.10, 0.25);
	vec3 horizon_gold = vec3(0.28, 0.21, 0.09);

	vec3 col = mix(deep_navy, mid_indigo, smoothstep(0.15, 0.65, h));
	float horizon_band = exp(-pow((h - 0.48) * 5.2, 2.0));
	col += horizon_gold * horizon_band * (0.42 + energy_boost * 0.72);

	// Subtle rotating evolution energy rays
	float ang = atan(dir.z, dir.x);
	float rays = pow(sin(ang * 10.0 + TIME * 0.65) * 0.5 + 0.5, 3.0);
	col += vec3(0.32, 0.25, 0.10) * rays * horizon_band * (0.18 + energy_boost * 0.45);

	// Soft golden zenith spotlight halo
	float top_glow = pow(clamp(-dir.y, 0.0, 1.0), 5.0);
	col += vec3(0.26, 0.22, 0.12) * top_glow * (0.25 + energy_boost * 0.45);

	ALBEDO = col;
}
"""
	_dome_mat = ShaderMaterial.new()
	_dome_mat.shader = shader
	_dome_mat.set_shader_parameter("energy_boost", 0.0)

	var dome := MeshInstance3D.new()
	dome.name = "EvolutionSpotlightDome"
	dome.mesh = sphere
	dome.material_override = _dome_mat
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage_root.add_child(dome)


func _build_lighting_and_pedestal() -> void:
	# Controlled overhead golden spotlight (NOT blown out).
	_spotlight = SpotLight3D.new()
	_spotlight.name = "EvolutionSpotlight"
	_spotlight.position = Vector3(0.0, 6.2, 0.8)
	_spotlight.rotation_degrees = Vector3(-82.0, 0.0, 0.0)
	_spotlight.light_color = Color(1.0, 0.93, 0.78, 1.0)
	_spotlight.light_energy = 2.35
	_spotlight.spot_range = 16.0
	_spotlight.spot_angle = 36.0
	_spotlight.spot_attenuation = 1.2
	_spotlight.shadow_enabled = false
	_stage_root.add_child(_spotlight)

	# Cool cobalt-blue rim light to carve the silhouette against the dark dome.
	_rim_light = OmniLight3D.new()
	_rim_light.name = "EvolutionRimLight"
	_rim_light.position = Vector3(-2.8, 2.4, -2.6)
	_rim_light.light_color = Color(0.42, 0.66, 1.0, 1.0)
	_rim_light.light_energy = 1.05
	_rim_light.omni_range = 12.0
	_stage_root.add_child(_rim_light)

	# Gentle warm front fill so character face & clothes remain crisp.
	_fill_light = OmniLight3D.new()
	_fill_light.name = "EvolutionFrontFill"
	_fill_light.position = Vector3(1.6, 1.85, 3.4)
	_fill_light.light_color = Color(1.0, 0.91, 0.74, 1.0)
	_fill_light.light_energy = 0.62
	_fill_light.omni_range = 10.0
	_stage_root.add_child(_fill_light)

	# Subtle volumetric-style spotlight cone.
	var cone_mesh := CylinderMesh.new()
	cone_mesh.top_radius = 0.72
	cone_mesh.bottom_radius = 2.45
	cone_mesh.height = 7.5
	cone_mesh.radial_segments = 24
	_spot_beam_mat = StandardMaterial3D.new()
	_spot_beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spot_beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spot_beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_spot_beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_spot_beam_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_spot_beam_mat.albedo_color = Color(1.0, 0.88, 0.45, 0.065)

	var cone := MeshInstance3D.new()
	cone.name = "SpotlightBeam"
	cone.mesh = cone_mesh
	cone.material_override = _spot_beam_mat
	cone.position = Vector3(0.0, 3.65, 0.0)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage_root.add_child(cone)

	# Dark midnight-slate circular pedestal base.
	var dais_mesh := CylinderMesh.new()
	dais_mesh.top_radius = 2.15
	dais_mesh.bottom_radius = 2.55
	dais_mesh.height = 0.34
	dais_mesh.radial_segments = 36
	var dais_mat := StandardMaterial3D.new()
	dais_mat.albedo_color = Color(0.08, 0.11, 0.20, 1.0)
	dais_mat.roughness = 0.42
	dais_mat.metallic = 0.35

	var dais := MeshInstance3D.new()
	dais.name = "EvolutionPedestal"
	dais.mesh = dais_mesh
	dais.material_override = dais_mat
	dais.position = Vector3(0.0, -0.17, 0.0)
	_stage_root.add_child(dais)

	# Glowing golden pedestal ring.
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 1.98
	ring_mesh.outer_radius = 2.22
	ring_mesh.rings = 32
	ring_mesh.ring_segments = 14
	_pedestal_ring_mat = StandardMaterial3D.new()
	_pedestal_ring_mat.albedo_color = Color(1.0, 0.84, 0.32, 1.0)
	_pedestal_ring_mat.metallic = 0.55
	_pedestal_ring_mat.roughness = 0.25
	_pedestal_ring_mat.emission_enabled = true
	_pedestal_ring_mat.emission = Color(1.0, 0.78, 0.20, 1.0)
	_pedestal_ring_mat.emission_energy_multiplier = 1.15

	_pedestal_ring = MeshInstance3D.new()
	_pedestal_ring.name = "GlowingPedestalRing"
	_pedestal_ring.mesh = ring_mesh
	_pedestal_ring.material_override = _pedestal_ring_mat
	_pedestal_ring.position = Vector3(0.0, 0.02, 0.0)
	_stage_root.add_child(_pedestal_ring)

	# Celebratory rising golden ring for Phase 4 reveal.
	var rise_mesh := TorusMesh.new()
	rise_mesh.inner_radius = 1.48
	rise_mesh.outer_radius = 1.66
	rise_mesh.rings = 32
	rise_mesh.ring_segments = 12
	_rising_ring_mat = StandardMaterial3D.new()
	_rising_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rising_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_rising_ring_mat.albedo_color = Color(1.0, 0.88, 0.38, 0.0)

	_rising_ring = MeshInstance3D.new()
	_rising_ring.name = "CelebratoryRisingRing"
	_rising_ring.mesh = rise_mesh
	_rising_ring.material_override = _rising_ring_mat
	_rising_ring.visible = false
	_rising_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage_root.add_child(_rising_ring)


func _build_player_rig() -> void:
	_character_pivot = Node3D.new()
	_character_pivot.name = "EvolutionCharacterPivot"
	_character_pivot.position = Vector3.ZERO
	_character_pivot.rotation.y = BASE_FACING_YAW
	_stage_root.add_child(_character_pivot)

	var inst := PLAYER_SCENE.instantiate() as Node3D
	if inst == null:
		return

	# Strip gameplay script & disable processing so no physics/HUD logic runs.
	inst.set_script(null)
	inst.name = "EvolutionPlayerRig"
	inst.process_mode = Node.PROCESS_MODE_DISABLED

	# Remove gameplay-only helper nodes (joints, camera rig, grab tether/marker).
	for drop_name in [
		"HipJoint",
		"BrokenKneeJoint",
		"AnkleJoint",
		"CameraRig",
		"GrabTether",
		"GrabTargetMarker",
	]:
		var drop_node := inst.get_node_or_null(drop_name)
		if drop_node != null:
			inst.remove_child(drop_node)
			drop_node.queue_free()

	# Freeze all RigidBody3D segments as kinematic so Jolt physics never moves them.
	for body_name in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
		var rb := inst.get_node_or_null(body_name) as RigidBody3D
		if rb != null:
			rb.freeze = true
			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rb.gravity_scale = 0.0
			rb.collision_layer = 0
			rb.collision_mask = 0
			rb.sleeping = true

	_character_pivot.add_child(inst)
	_rig = inst

	# Cache baseline transforms for 3rd leg segments relative to hip pivot.
	_leg_part_baselines.clear()
	for part_name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		var part := _rig.get_node_or_null(part_name) as Node3D
		if part != null:
			_leg_part_baselines[part_name] = {
				"offset": part.position - HIP_LOCAL_POS,
				"basis": part.basis,
			}


func _apply_rig_age(age_stage: int) -> void:
	if not is_instance_valid(_rig):
		return

	PROTOTYPE_MANAGER.apply_prototype(_rig, _model_index, age_stage)

	var show_leg := (age_stage != 0)
	var leg_scale := 1.0 if age_stage == 1 else (0.72 if age_stage == 2 else 1.0)
	var yaw_basis := Basis(Vector3.UP, LEG_SHOWCASE_YAW)

	for part_name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		var part := _rig.get_node_or_null(part_name) as Node3D
		if part == null:
			continue
		part.visible = show_leg
		if not show_leg:
			continue

		if _leg_part_baselines.has(part_name):
			var base_entry: Dictionary = _leg_part_baselines[part_name]
			var base_offset: Vector3 = base_entry["offset"]
			var base_basis: Basis = base_entry["basis"]
			part.position = HIP_LOCAL_POS + (yaw_basis * (base_offset * leg_scale))
			part.basis = yaw_basis * base_basis

		for child in part.get_children():
			if child is Node3D and not (child is CollisionShape3D) and not (child is Joint3D):
				var n3d := child as Node3D
				if not n3d.has_meta("_evo_base_scale"):
					n3d.set_meta("_evo_base_scale", n3d.scale)
					n3d.set_meta("_evo_base_pos", n3d.position)
				var b_scale: Vector3 = n3d.get_meta("_evo_base_scale", Vector3.ONE)
				var b_pos: Vector3 = n3d.get_meta("_evo_base_pos", Vector3.ZERO)
				n3d.scale = b_scale * leg_scale
				n3d.position = b_pos * leg_scale


func _build_poof_cloud_and_sparkles() -> void:
	_poof_root = Node3D.new()
	_poof_root.name = "EvolutionPoofCloud"
	_poof_root.position = Vector3(0.0, 1.08, 0.0)
	_stage_root.add_child(_poof_root)

	_poof_spheres.clear()
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 0.62
	puff_mesh.height = 1.24
	puff_mesh.radial_segments = 18
	puff_mesh.rings = 12

	# 14 billowing white/gold puff spheres distributed around the character.
	for i in range(PUFF_COUNT):
		var golden_angle := float(i) * 2.3999632
		var y_norm := lerpf(-0.62, 0.78, float(i) / float(PUFF_COUNT - 1))
		var ring_r := sqrt(maxf(0.08, 1.0 - y_norm * y_norm))
		var dir := Vector3(cos(golden_angle) * ring_r, y_norm, sin(golden_angle) * ring_r).normalized()
		# Keep first two puffs right near center to guarantee full silhouette cover at 2.4s.
		var dist := 0.25 if i < 2 else lerpf(0.75, 1.62, float((i * 5) % 7) / 6.0)
		var base_scale := 1.45 if i < 2 else lerpf(0.85, 1.32, float((i * 3) % 5) / 4.0)

		var is_gold_tint := (i % 3 == 0)
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.88
		mat.albedo_color = Color(1.0, 0.92, 0.62, 0.0) if is_gold_tint else Color(0.99, 0.98, 0.95, 0.0)
		mat.emission_enabled = true
		mat.emission = Color(0.98, 0.82, 0.36, 1.0) if is_gold_tint else Color(0.95, 0.92, 0.84, 1.0)
		mat.emission_energy_multiplier = 0.42

		var sphere_inst := MeshInstance3D.new()
		sphere_inst.name = "PoofSphere_%02d" % i
		sphere_inst.mesh = puff_mesh
		sphere_inst.material_override = mat
		sphere_inst.visible = false
		sphere_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_poof_root.add_child(sphere_inst)

		_poof_spheres.append({
			"node": sphere_inst,
			"mat": mat,
			"dir": dir,
			"dist": dist,
			"scale": base_scale,
			"phase": float(i) * 0.95,
		})

	# Bursting star/sparkle particles on evolution pop.
	var star_mesh := PrismMesh.new()
	star_mesh.size = Vector3(0.14, 0.18, 0.14)
	var star_mat := StandardMaterial3D.new()
	star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_mat.albedo_color = Color(1.0, 0.92, 0.42, 1.0)
	star_mesh.material = star_mat

	_sparkle_burst = CPUParticles3D.new()
	_sparkle_burst.name = "EvolutionSparkleBurst"
	_sparkle_burst.position = Vector3(0.0, 1.1, 0.0)
	_sparkle_burst.emitting = false
	_sparkle_burst.one_shot = true
	_sparkle_burst.explosiveness = 0.88
	_sparkle_burst.amount = 72
	_sparkle_burst.lifetime = 1.65
	_sparkle_burst.mesh = star_mesh
	_sparkle_burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_sparkle_burst.emission_sphere_radius = 0.55
	_sparkle_burst.direction = Vector3(0.0, 0.45, 0.0)
	_sparkle_burst.spread = 180.0
	_sparkle_burst.gravity = Vector3(0.0, -1.6, 0.0)
	_sparkle_burst.initial_velocity_min = 2.6
	_sparkle_burst.initial_velocity_max = 6.2
	_sparkle_burst.angular_velocity_min = -180.0
	_sparkle_burst.angular_velocity_max = 180.0
	_sparkle_burst.scale_amount_min = 0.55
	_sparkle_burst.scale_amount_max = 1.45
	_stage_root.add_child(_sparkle_burst)

	# Ambient rising golden sparkles around the pedestal.
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.045
	mote_mesh.height = 0.09
	mote_mesh.radial_segments = 6
	mote_mesh.rings = 4
	var mote_mat := StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.albedo_color = Color(1.0, 0.90, 0.50, 1.0)
	mote_mesh.material = mote_mat

	_ambient_sparkles = CPUParticles3D.new()
	_ambient_sparkles.name = "PedestalSparkles"
	_ambient_sparkles.position = Vector3(0.0, 0.25, 0.0)
	_ambient_sparkles.emitting = false
	_ambient_sparkles.amount = 42
	_ambient_sparkles.lifetime = 2.6
	_ambient_sparkles.preprocess = 1.0
	_ambient_sparkles.mesh = mote_mesh
	_ambient_sparkles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_ambient_sparkles.emission_ring_radius = 2.1
	_ambient_sparkles.emission_ring_inner_radius = 1.2
	_ambient_sparkles.emission_ring_height = 0.2
	_ambient_sparkles.direction = Vector3(0.0, 1.0, 0.0)
	_ambient_sparkles.spread = 14.0
	_ambient_sparkles.gravity = Vector3(0.0, 0.15, 0.0)
	_ambient_sparkles.initial_velocity_min = 0.55
	_ambient_sparkles.initial_velocity_max = 1.35
	_ambient_sparkles.scale_amount_min = 0.5
	_ambient_sparkles.scale_amount_max = 1.25
	_stage_root.add_child(_ambient_sparkles)


# ---------------------------------------------------------------------------
# Pokémon-Style Cutscene UI Overlay
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "EvolutionCutsceneUI"
	_ui_layer.layer = 40
	_ui_layer.visible = false
	add_child(_ui_layer)

	# Cinematic top & bottom letterbox bars.
	_letterbox_top = ColorRect.new()
	_letterbox_top.color = Color(0.02, 0.03, 0.07, 0.92)
	_letterbox_top.anchor_left = 0.0
	_letterbox_top.anchor_right = 1.0
	_letterbox_top.anchor_top = 0.0
	_letterbox_top.anchor_bottom = 0.0
	_letterbox_top.offset_bottom = 52.0
	_letterbox_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_letterbox_top)

	_letterbox_bot = ColorRect.new()
	_letterbox_bot.color = Color(0.02, 0.03, 0.07, 0.92)
	_letterbox_bot.anchor_left = 0.0
	_letterbox_bot.anchor_right = 1.0
	_letterbox_bot.anchor_top = 1.0
	_letterbox_bot.anchor_bottom = 1.0
	_letterbox_bot.offset_top = -52.0
	_letterbox_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_letterbox_bot)

	# Phase 1 Pokémon-style bottom dialogue box.
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.anchor_left = 0.14
	_dialogue_panel.anchor_right = 0.86
	_dialogue_panel.anchor_top = 0.77
	_dialogue_panel.anchor_bottom = 0.90
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dlg_style := StyleBoxFlat.new()
	dlg_style.bg_color = Color(0.05, 0.08, 0.18, 0.92)
	dlg_style.border_color = Color(0.98, 0.82, 0.28, 1.0)
	dlg_style.set_border_width_all(3)
	dlg_style.set_corner_radius_all(12)
	dlg_style.content_margin_left = 26.0
	dlg_style.content_margin_right = 26.0
	dlg_style.content_margin_top = 14.0
	dlg_style.content_margin_bottom = 14.0
	_dialogue_panel.add_theme_stylebox_override("panel", dlg_style)
	_ui_layer.add_child(_dialogue_panel)

	_dialogue_label = Label.new()
	_dialogue_label.text = "WHAT? YOUR CLIMBER IS AGING UP!"
	_dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dialogue_label.add_theme_font_size_override("font_size", 30)
	_dialogue_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78, 1.0))
	_dialogue_label.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.14, 1.0))
	_dialogue_label.add_theme_constant_override("outline_size", 5)
	_dialogue_panel.add_child(_dialogue_label)

	# Phase 4 Big Pokémon-style Victory Banner.
	_banner_panel = PanelContainer.new()
	_banner_panel.anchor_left = 0.08
	_banner_panel.anchor_right = 0.92
	_banner_panel.anchor_top = 0.73
	_banner_panel.anchor_bottom = 0.91
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ban_style := StyleBoxFlat.new()
	ban_style.bg_color = Color(0.06, 0.09, 0.22, 0.94)
	ban_style.border_color = Color(1.0, 0.84, 0.24, 1.0)
	ban_style.set_border_width_all(4)
	ban_style.set_corner_radius_all(14)
	ban_style.content_margin_left = 28.0
	ban_style.content_margin_right = 28.0
	ban_style.content_margin_top = 14.0
	ban_style.content_margin_bottom = 14.0
	_banner_panel.add_theme_stylebox_override("panel", ban_style)
	_ui_layer.add_child(_banner_panel)

	var ban_vbox := VBoxContainer.new()
	ban_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ban_vbox.add_theme_constant_override("separation", 6)
	_banner_panel.add_child(ban_vbox)

	_banner_title = Label.new()
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title.add_theme_font_size_override("font_size", 30)
	_banner_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.28, 1.0))
	_banner_title.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 1.0))
	_banner_title.add_theme_constant_override("outline_size", 6)
	ban_vbox.add_child(_banner_title)

	_banner_subtitle = Label.new()
	_banner_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_subtitle.add_theme_font_size_override("font_size", 20)
	_banner_subtitle.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0, 1.0))
	_banner_subtitle.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.14, 1.0))
	_banner_subtitle.add_theme_constant_override("outline_size", 4)
	ban_vbox.add_child(_banner_subtitle)

	# Skip hint in bottom-right corner.
	_skip_hint = Label.new()
	_skip_hint.text = "[SPACE / ENTER] Skip"
	_skip_hint.anchor_left = 0.72
	_skip_hint.anchor_right = 0.98
	_skip_hint.anchor_top = 0.935
	_skip_hint.anchor_bottom = 0.99
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_skip_hint.add_theme_font_size_override("font_size", 15)
	_skip_hint.add_theme_color_override("font_color", Color(0.85, 0.88, 0.96, 0.72))
	_skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_skip_hint)

	# Fullscreen golden evolution flash overlay.
	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(1.0, 0.94, 0.72, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_flash_rect)

	# Fullscreen fade-in / fade-out overlay.
	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.02, 0.03, 0.08, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade_rect)
