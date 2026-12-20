extends Node3D

## Mustard Heaven Finale — In-Engine 3D Cutscene + Credits Sequence (Godot 4.6.1).
## Mounts a floating golden-mustard cloud sanctuary high in the sky at (0, 620, 0)
## featuring Mustard Jesus, the Old-stage player, a glowing Mustard Portal Archway,
## 5 cinematic camera shots with life & mustard quotes, interactive [ENTER] portal
## entry, and a staged credits sequence that fades smoothly to black.

signal cutscene_finished()

const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

const STAGE_ORIGIN := Vector3(0.0, 620.0, 0.0)
const FADE_IN_DURATION := 2.2
const QUOTE_DURATION := 4.5
const PORTAL_WALK_DURATION := 3.4
const PORTAL_TO_CREDITS_DARKEN := 1.4
const CREDITS_DURATION := 11.0
const FINAL_FADE_DURATION := 1.5

const QUOTES: Array[String] = [
	"Welcome, weary climber. You dragged your burden from youth, through glory, into silver age.",
	"Life is much like mustard — sharp at first, messy on the climb, yet golden when you finally savor it.",
	"Whether your burden was heavy or small, you never stopped climbing the hill.",
	"Every tumble, every leap, every pill and squeeze... it all led you to these golden clouds.",
	"It is time, my child. Step through the Mustard Portal and rest in eternal Dijon.",
]

enum Phase {
	IDLE,
	FADE_IN,
	QUOTES_PLAYING,
	AWAIT_ENTER,
	PORTAL_ENTRY,
	CREDITS_DARKEN,
	CREDITS,
	FINAL_FADE,
}

var _phase: int = Phase.IDLE
var _active: bool = false
var _built: bool = false
var _model_index: int = 0

var _elapsed: float = 0.0
var _phase_time: float = 0.0
var _quote_index: int = 0
var _quote_time: float = 0.0

# 3D Scene Nodes
var _stage_root: Node3D = null
var _camera: Camera3D = null
var _jesus_root: Node3D = null
var _jesus_torso: Node3D = null
var _jesus_head: Node3D = null
var _jesus_left_arm: Node3D = null
var _jesus_right_arm: Node3D = null
var _jesus_halo: MeshInstance3D = null
var _player_root: Node3D = null
var _player_body: Node3D = null
var _portal_root: Node3D = null
var _portal_plane: MeshInstance3D = null
var _portal_shader_mat: ShaderMaterial = null
var _portal_light: OmniLight3D = null
var _motes_particles: CPUParticles3D = null
var _portal_particles: CPUParticles3D = null
var _drifting_clouds: Array[Dictionary] = []
var _sunbeams: Array[MeshInstance3D] = []

# UI Overlay Nodes
var _ui_layer: CanvasLayer = null
var _letterbox_top: ColorRect = null
var _letterbox_bot: ColorRect = null
var _subtitle_panel: PanelContainer = null
var _speaker_label: Label = null
var _quote_label: Label = null
var _advance_hint_label: Label = null
var _enter_prompt_panel: PanelContainer = null
var _enter_prompt_label: Label = null
var _credits_backdrop: ColorRect = null
var _credits_clip: Control = null
var _credits_scroll_box: VBoxContainer = null
var _credits_skip_label: Label = null
var _fade_rect: ColorRect = null


func _ready() -> void:
	set_process(false)
	set_process_unhandled_input(false)


## Public API: Mounts/activates the cutscene stage at (0, 620, 0), activates the
## cinematic camera, starts from full golden-mustard fade, and fades in.
func start_cutscene(model_index: int = 0) -> void:
	_model_index = clampi(model_index, 0, 5)
	if not _built:
		_build_scene()
		_build_ui()
		_built = true
	else:
		_rebuild_player_figure(_model_index)

	global_position = STAGE_ORIGIN
	_stage_root.visible = true
	_ui_layer.visible = true

	# Reset character & portal transforms
	_jesus_root.position = Vector3(0.0, 0.0, -3.2)
	_jesus_root.rotation = Vector3.ZERO
	_player_root.position = Vector3(0.0, 0.0, 4.2)
	_player_root.rotation = Vector3(0.0, PI, 0.0)
	_player_root.scale = Vector3.ONE
	if _portal_light != null:
		_portal_light.light_energy = 5.0
	if _portal_shader_mat != null:
		_portal_shader_mat.set_shader_parameter("flare", 0.0)

	if _motes_particles != null:
		_motes_particles.emitting = true
	if _portal_particles != null:
		_portal_particles.emitting = true

	# Reset UI visibility
	_letterbox_top.visible = true
	_letterbox_bot.visible = true
	_subtitle_panel.visible = false
	_subtitle_panel.modulate.a = 0.0
	_enter_prompt_panel.visible = false
	_enter_prompt_panel.modulate.a = 0.0
	_credits_backdrop.visible = false
	_credits_backdrop.modulate.a = 0.0
	_credits_clip.visible = false
	_credits_skip_label.visible = false

	# Start from full mustard fade
	_fade_rect.visible = true
	_fade_rect.color = Color(0.94, 0.75, 0.16, 1.0)

	# Activate cinematic camera
	_camera.current = true
	_elapsed = 0.0
	_phase_time = 0.0
	_quote_index = 0
	_quote_time = 0.0
	_phase = Phase.FADE_IN
	_active = true

	_update_camera_for_shot(0, 0.0)
	set_process(true)
	set_process_unhandled_input(true)


## Public API: Deactivates camera and hides UI/stage cleanly.
func stop_cutscene() -> void:
	_active = false
	_phase = Phase.IDLE
	set_process(false)
	set_process_unhandled_input(false)
	if _camera != null:
		_camera.current = false
	if _stage_root != null:
		_stage_root.visible = false
	if _ui_layer != null:
		_ui_layer.visible = false
	if _motes_particles != null:
		_motes_particles.emitting = false
	if _portal_particles != null:
		_portal_particles.emitting = false


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var key_ev := event as InputEventKey
		if _phase == Phase.QUOTES_PLAYING:
			if key_ev.keycode == KEY_SPACE:
				_advance_quote()
				get_viewport().set_input_as_handled()
		elif _phase == Phase.AWAIT_ENTER:
			if key_ev.keycode == KEY_ENTER or key_ev.keycode == KEY_KP_ENTER:
				_begin_portal_entry()
				get_viewport().set_input_as_handled()
		elif _phase == Phase.CREDITS:
			if key_ev.keycode == KEY_ESCAPE or key_ev.keycode == KEY_SPACE:
				_begin_final_fade()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and _phase == Phase.QUOTES_PLAYING:
			_advance_quote()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not _active:
		return

	var dt := minf(delta, 0.05)
	_elapsed += dt
	_phase_time += dt

	_animate_sanctuary(dt)

	match _phase:
		Phase.FADE_IN:
			var t := clampf(_phase_time / FADE_IN_DURATION, 0.0, 1.0)
			var ease_t := 1.0 - pow(1.0 - t, 2.4)
			_fade_rect.color = Color(0.94, 0.75, 0.16, 1.0 - ease_t)
			_update_camera_for_shot(0, t * 0.25)
			if t >= 1.0:
				_fade_rect.color.a = 0.0
				_phase = Phase.QUOTES_PLAYING
				_phase_time = 0.0
				_quote_index = 0
				_quote_time = 0.0
				_show_quote(0)

		Phase.QUOTES_PLAYING:
			_quote_time += dt
			var q_t := clampf(_quote_time / QUOTE_DURATION, 0.0, 1.0)
			var shot_t := (0.25 + q_t * 0.75) if _quote_index == 0 else q_t
			_update_camera_for_shot(_quote_index, shot_t)

			# Smooth subtitle fade in/out
			var sub_alpha := 1.0
			if _quote_time < 0.45:
				sub_alpha = _quote_time / 0.45
			elif _quote_time > QUOTE_DURATION - 0.35 and _quote_index < QUOTES.size() - 1:
				sub_alpha = clampf((QUOTE_DURATION - _quote_time) / 0.35, 0.0, 1.0)
			_subtitle_panel.modulate.a = sub_alpha

			if _quote_time >= QUOTE_DURATION:
				_advance_quote()

		Phase.AWAIT_ENTER:
			# Gentle hover on Shot 5 framing the Mustard Portal Archway
			var hover := 0.85 + 0.15 * sin(_phase_time * 0.65)
			_update_camera_for_shot(4, hover)
			_subtitle_panel.modulate.a = 1.0

			# Pulsing golden glow on the [ENTER] prompt
			var pulse := 0.72 + 0.28 * sin(_phase_time * 3.8)
			_enter_prompt_panel.modulate.a = clampf(_phase_time / 0.6, 0.0, 1.0)
			_enter_prompt_label.modulate = Color(1.0, 0.92 + 0.08 * pulse, 0.55 + 0.35 * pulse, 1.0)
			if _portal_light != null:
				_portal_light.light_energy = 5.5 + 1.8 * sin(_phase_time * 2.6)

		Phase.PORTAL_ENTRY:
			var t := clampf(_phase_time / PORTAL_WALK_DURATION, 0.0, 1.0)
			var smooth_t := t * t * (3.0 - 2.0 * t)

			# Player glides & steps forward from z = 4.2 into the Mustard Portal at z = -9.5
			var pz := lerpf(4.2, -9.6, smooth_t)
			var step_bob := absf(sin(t * PI * 9.0)) * 0.12 * (1.0 - t * 0.6)
			var ascend_y := pow(t, 2.2) * 1.15
			_player_root.position = Vector3(0.0, step_bob + ascend_y, pz)
			_player_root.rotation.z = sin(t * PI * 9.0) * 0.045 * (1.0 - t * 0.5)

			# Mustard Jesus gracefully steps slightly aside in blessing as the climber passes
			var aside_t := clampf(t * 2.4, 0.0, 1.0)
			var aside_ease := aside_t * aside_t * (3.0 - 2.0 * aside_t)
			_jesus_root.position.x = lerpf(0.0, -2.1, aside_ease)
			_jesus_root.rotation.y = lerpf(0.0, 0.42, aside_ease)

			# Camera tracks behind & rises slightly with the player into the blinding light
			var cam_pos := Vector3(
				lerpf(0.4, 0.0, smooth_t),
				lerpf(2.5, 3.1, smooth_t),
				lerpf(7.8, -4.8, smooth_t)
			)
			var look_target := Vector3(0.0, lerpf(1.9, 3.1, smooth_t), -9.5)
			_camera.position = cam_pos
			_camera.look_at(_stage_root.to_global(look_target), Vector3.UP)

			# Portal flares brilliantly as player enters
			var flare := pow(clampf((t - 0.35) / 0.65, 0.0, 1.0), 1.8)
			if _portal_light != null:
				_portal_light.light_energy = lerpf(6.0, 28.0, flare)
			if _portal_shader_mat != null:
				_portal_shader_mat.set_shader_parameter("flare", flare)

			# Radiant golden-mustard screen flash
			var flash_alpha := clampf((t - 0.52) / 0.48, 0.0, 1.0)
			_fade_rect.color = Color(0.99, 0.85, 0.32, flash_alpha * flash_alpha)

			if t >= 1.0:
				_phase = Phase.CREDITS_DARKEN
				_phase_time = 0.0
				_letterbox_top.visible = false
				_letterbox_bot.visible = false

		Phase.CREDITS_DARKEN:
			var t := clampf(_phase_time / PORTAL_TO_CREDITS_DARKEN, 0.0, 1.0)
			var ease_t := t * t * (3.0 - 2.0 * t)
			# Transition smoothly from radiant mustard to deep dark backdrop for Credits
			var col := Color(0.99, 0.85, 0.32, 1.0).lerp(Color(0.03, 0.024, 0.014, 1.0), ease_t)
			_fade_rect.color = col
			if t >= 1.0:
				_begin_credits()

		Phase.CREDITS:
			var t := clampf(_phase_time / CREDITS_DURATION, 0.0, 1.0)
			var vp_h := maxf(480.0, get_viewport().get_visible_rect().size.y)
			var content_h := maxf(680.0, _credits_scroll_box.size.y)
			var start_y := vp_h + 40.0
			var end_y := -content_h - 40.0
			_credits_scroll_box.position.y = lerpf(start_y, end_y, t)

			# Fade out mustard-dark overlay at very start of credits
			if _phase_time < 0.6:
				_fade_rect.color.a = 1.0 - (_phase_time / 0.6)
			else:
				_fade_rect.color.a = 0.0

			if t >= 1.0:
				_begin_final_fade()

		Phase.FINAL_FADE:
			var t := clampf(_phase_time / FINAL_FADE_DURATION, 0.0, 1.0)
			_fade_rect.color = Color(0.0, 0.0, 0.0, t)
			if t >= 1.0:
				stop_cutscene()
				cutscene_finished.emit()


func _show_quote(index: int) -> void:
	_quote_index = clampi(index, 0, QUOTES.size() - 1)
	_quote_time = 0.0
	_subtitle_panel.visible = true
	_subtitle_panel.modulate.a = 0.0
	_speaker_label.text = "MUSTARD JESUS"
	_quote_label.text = "\"%s\"" % QUOTES[_quote_index]
	_advance_hint_label.visible = true


func _advance_quote() -> void:
	if _quote_index < QUOTES.size() - 1:
		_show_quote(_quote_index + 1)
	else:
		_phase = Phase.AWAIT_ENTER
		_phase_time = 0.0
		_advance_hint_label.visible = false
		_enter_prompt_panel.visible = true
		_enter_prompt_panel.modulate.a = 0.0


func _begin_portal_entry() -> void:
	_phase = Phase.PORTAL_ENTRY
	_phase_time = 0.0
	_subtitle_panel.visible = false
	_enter_prompt_panel.visible = false
	_fade_rect.visible = true
	_fade_rect.color = Color(0.99, 0.85, 0.32, 0.0)


func _begin_credits() -> void:
	_phase = Phase.CREDITS
	_phase_time = 0.0
	_credits_backdrop.visible = true
	_credits_backdrop.modulate.a = 1.0
	_credits_clip.visible = true
	_credits_skip_label.visible = true
	var vp_h := maxf(480.0, get_viewport().get_visible_rect().size.y)
	_credits_scroll_box.position.y = vp_h + 40.0


func _begin_final_fade() -> void:
	if _phase == Phase.FINAL_FADE:
		return
	_phase = Phase.FINAL_FADE
	_phase_time = 0.0
	_credits_skip_label.visible = false
	_fade_rect.visible = true
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)


## Smooth interpolated 5-shot cinematic camera rig.
func _update_camera_for_shot(shot_index: int, t: float) -> void:
	var u := clampf(t, 0.0, 1.0)
	var ease_u := u * u * (3.0 - 2.0 * u)
	var cam_pos := Vector3.ZERO
	var look_at_local := Vector3.ZERO

	match shot_index:
		0:
			# Shot 1 (Establishing): Sweeping wide glide across the mustard clouds
			cam_pos = Vector3(12.2, 5.9, 13.6).lerp(Vector3(6.8, 3.5, 9.4), ease_u)
			look_at_local = Vector3(0.0, 1.9, -2.0).lerp(Vector3(0.0, 1.75, -2.6), ease_u)
		1:
			# Shot 2 (Mustard Jesus Close-Up): Warm heroic close-up of robes, beard & halo
			cam_pos = Vector3(1.35, 2.22, -0.15).lerp(Vector3(-0.95, 2.30, -0.45), ease_u)
			look_at_local = Vector3(0.0, 1.88, -3.2)
		2:
			# Shot 3 (Over-the-Shoulder): Looking past the Old-stage player toward Jesus & portal
			cam_pos = Vector3(2.35, 2.15, 6.85).lerp(Vector3(1.55, 2.02, 5.55), ease_u)
			look_at_local = Vector3(-0.15, 1.85, -4.6)
		3:
			# Shot 4 (Dramatic Orbit): Slow celestial orbit around both figures in golden light
			var ang := lerpf(-0.55, 0.65, ease_u)
			var orbit_r := 9.2
			var center := Vector3(0.0, 1.55, 0.5)
			cam_pos = center + Vector3(sin(ang) * orbit_r, 2.0 + 0.35 * sin(u * PI), cos(ang) * orbit_r)
			look_at_local = Vector3(0.0, 1.65, -0.4)
		_:
			# Shot 5 (The Portal Call): Framing the glowing Mustard Portal Archway behind Jesus
			cam_pos = Vector3(0.0, 2.35, 8.6).lerp(Vector3(0.0, 2.65, 6.9), ease_u)
			look_at_local = Vector3(0.0, 3.25, -9.2)

	_camera.position = cam_pos
	_camera.look_at(_stage_root.to_global(look_at_local), Vector3.UP)


func _animate_sanctuary(dt: float) -> void:
	# Gentle breathing & welcoming gesture for Mustard Jesus
	if _jesus_torso != null:
		_jesus_torso.position.y = 1.05 + sin(_elapsed * 1.6) * 0.025
	if _jesus_head != null:
		var speak_nod := sin(_elapsed * 2.8) * 0.04 if _phase == Phase.QUOTES_PLAYING else 0.0
		_jesus_head.rotation.x = 0.03 + speak_nod
		_jesus_head.rotation.y = sin(_elapsed * 0.7) * 0.06
	if _jesus_left_arm != null and _jesus_right_arm != null:
		var bless_lift := 0.38 if _phase == Phase.PORTAL_ENTRY else 0.0
		var sway := sin(_elapsed * 1.35) * 0.08
		_jesus_left_arm.rotation.z = 0.52 + sway + bless_lift
		_jesus_left_arm.rotation.x = -0.34 - bless_lift * 0.4
		_jesus_right_arm.rotation.z = -0.52 - sway - bless_lift
		_jesus_right_arm.rotation.x = -0.34 - bless_lift * 0.4
	if _jesus_halo != null:
		_jesus_halo.rotation.z += dt * 0.35
		var halo_pulse := 1.0 + 0.04 * sin(_elapsed * 2.4)
		_jesus_halo.scale = Vector3(halo_pulse, halo_pulse, 1.0)

	# Player subtle idle breathing on the mustard cloud
	if _player_body != null and _phase != Phase.PORTAL_ENTRY:
		_player_body.position.y = sin(_elapsed * 1.9 + 0.7) * 0.02

	# Drifting distant mustard clouds
	for entry in _drifting_clouds:
		var node: Node3D = entry["node"]
		var base_pos: Vector3 = entry["base"]
		var speed: float = entry["speed"]
		var phase_off: float = entry["phase"]
		node.position = base_pos + Vector3(
			sin(_elapsed * speed + phase_off) * 2.4,
			cos(_elapsed * speed * 1.3 + phase_off) * 0.65,
			0.0
		)

	# Subtle golden sunbeam shimmer
	for i in range(_sunbeams.size()):
		var beam := _sunbeams[i]
		var mat := beam.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color.a = 0.09 + 0.04 * sin(_elapsed * 1.1 + float(i) * 1.3)


# ---------------------------------------------------------------------------
# 3D Scene Construction (100% In-Engine Procedural + HighPolyMeshKit)
# ---------------------------------------------------------------------------

func _build_scene() -> void:
	_stage_root = Node3D.new()
	_stage_root.name = "MustardHeavenStage"
	add_child(_stage_root)

	_camera = Camera3D.new()
	_camera.name = "CutsceneCamera"
	_camera.fov = 50.0
	_camera.near = 0.1
	_camera.far = 420.0
	_stage_root.add_child(_camera)

	_build_sky_dome()
	_build_lighting()
	_build_cloud_sanctuary()
	_build_sunbeams_and_motes()
	_build_mustard_portal()
	_build_mustard_jesus()
	_rebuild_player_figure(_model_index)


func _build_sky_dome() -> void:
	var sky_mesh := SphereMesh.new()
	sky_mesh.radius = 210.0
	sky_mesh.height = 420.0
	sky_mesh.radial_segments = 32
	sky_mesh.rings = 20

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;

void fragment() {
	vec3 dir = normalize(NODE_POSITION_WORLD - (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float h = clamp(-dir.y * 0.5 + 0.5, 0.0, 1.0);
	vec3 lower_cloud = vec3(0.86, 0.64, 0.16);
	vec3 horizon_gold = vec3(0.98, 0.84, 0.36);
	vec3 zenith_cream = vec3(1.0, 0.96, 0.78);
	vec3 col = mix(lower_cloud, horizon_gold, smoothstep(0.18, 0.52, h));
	col = mix(col, zenith_cream, smoothstep(0.50, 0.95, h));

	// Radiant heavenly sun glow behind the portal (-Z, slightly above horizon)
	vec3 sun_dir = normalize(vec3(0.0, 0.28, -1.0));
	float sun_dot = max(dot(-dir, sun_dir), 0.0);
	col += vec3(1.0, 0.94, 0.65) * pow(sun_dot, 12.0) * 0.65;
	col += vec3(1.0, 0.98, 0.88) * pow(sun_dot, 64.0) * 0.75;

	// Subtle drifting heavenly cloud bands
	float wisp = sin(dir.x * 7.0 + TIME * 0.08) * cos(dir.z * 6.0 - TIME * 0.06);
	col += vec3(0.06, 0.04, 0.01) * wisp * smoothstep(0.3, 0.7, h);

	ALBEDO = col;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader

	var dome := MeshInstance3D.new()
	dome.name = "HeavenlySkyDome"
	dome.mesh = sky_mesh
	dome.material_override = mat
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage_root.add_child(dome)


func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "HeavenlySun"
	sun.light_color = Color(1.0, 0.93, 0.72)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-34.0, 22.0, 0.0)
	_stage_root.add_child(sun)

	var rim_fill := OmniLight3D.new()
	rim_fill.name = "CloudBounceLight"
	rim_fill.position = Vector3(0.0, 4.5, 6.5)
	rim_fill.light_color = Color(1.0, 0.88, 0.52)
	rim_fill.light_energy = 2.4
	rim_fill.omni_range = 28.0
	_stage_root.add_child(rim_fill)

	var warm_side := OmniLight3D.new()
	warm_side.name = "MustardKeyLight"
	warm_side.position = Vector3(5.5, 5.2, -1.5)
	warm_side.light_color = Color(1.0, 0.86, 0.44)
	warm_side.light_energy = 2.1
	warm_side.omni_range = 26.0
	_stage_root.add_child(warm_side)


func _build_cloud_sanctuary() -> void:
	var cloud_root := Node3D.new()
	cloud_root.name = "MustardCloudSanctuary"
	_stage_root.add_child(cloud_root)

	var mat_cream := _make_mat(Color(0.99, 0.91, 0.58), 0.86, 0.0, Color(0.22, 0.16, 0.04), 0.35)
	var mat_mustard := _make_mat(Color(0.94, 0.78, 0.26), 0.88, 0.0, Color(0.18, 0.12, 0.02), 0.30)
	var mat_dijon := _make_mat(Color(0.87, 0.67, 0.16), 0.90, 0.0, Color(0.14, 0.09, 0.01), 0.24)
	var mats: Array[StandardMaterial3D] = [mat_cream, mat_mustard, mat_dijon]

	# Main sanctuary walking deck (gentle wide cloud terrace at y <= 0)
	var deck_mesh := CylinderMesh.new()
	deck_mesh.top_radius = 12.8
	deck_mesh.bottom_radius = 14.2
	deck_mesh.height = 1.6
	deck_mesh.radial_segments = 36
	var deck := MeshInstance3D.new()
	deck.mesh = deck_mesh
	deck.position = Vector3(0.0, -0.82, -1.8)
	deck.material_override = mat_cream
	cloud_root.add_child(deck)

	# Billowy HighPolyMeshKit cloud lobes rimming the main sanctuary platform
	var rim_count := 16
	for i in range(rim_count):
		var ang := (float(i) / float(rim_count)) * TAU
		var r := 11.2 + sin(float(i) * 2.3) * 1.8
		var lobe_r := 3.4 + (float(i % 3) * 0.75)
		var lobe := MeshInstance3D.new()
		lobe.mesh = HighPolyMeshKit.make_sculpted_canopy(lobe_r, i + 1, Vector3(1.35, 0.62, 1.35))
		lobe.position = Vector3(cos(ang) * r, -1.35 - (float(i % 2) * 0.35), -1.8 + sin(ang) * r * 1.15)
		lobe.material_override = mats[i % mats.size()]
		cloud_root.add_child(lobe)

	# Under-cloud billowy base puffs
	for i in range(7):
		var ang := (float(i) / 7.0) * TAU
		var puff := MeshInstance3D.new()
		puff.mesh = HighPolyMeshKit.make_sculpted_canopy(4.8, i + 4, Vector3(1.4, 0.72, 1.4))
		puff.position = Vector3(cos(ang) * 5.2, -3.1, -1.8 + sin(ang) * 5.8)
		puff.material_override = mat_dijon
		cloud_root.add_child(puff)

	# Golden-mustard carpet path leading from player toward Mustard Jesus & the Portal
	var path_mesh := HighPolyMeshKit.make_beveled_box(Vector3(3.4, 0.14, 15.0), 0.05)
	var path_mat := _make_mat(Color(0.95, 0.76, 0.18), 0.42, 0.22, Color(0.42, 0.30, 0.04), 0.45)
	var path_inst := MeshInstance3D.new()
	path_inst.mesh = path_mesh
	path_inst.position = Vector3(0.0, -0.05, -2.0)
	path_inst.material_override = path_mat
	cloud_root.add_child(path_inst)

	# Distant drifting mustard cloud banks surrounding the sanctuary
	_drifting_clouds.clear()
	for i in range(16):
		var ang := (float(i) / 16.0) * TAU + 0.22
		var dist := 28.0 + float(i % 4) * 11.5
		var cy := -8.5 + float((i * 5) % 9) * 2.6
		var cluster := Node3D.new()
		var base_pos := Vector3(cos(ang) * dist, cy, -2.0 + sin(ang) * dist)
		cluster.position = base_pos
		cloud_root.add_child(cluster)

		for p in range(3):
			var puff := MeshInstance3D.new()
			var pr := 3.6 + float((i + p) % 3) * 1.4
			puff.mesh = HighPolyMeshKit.make_sculpted_canopy(pr, i + p, Vector3(1.5, 0.65, 1.25))
			puff.position = Vector3(float(p - 1) * pr * 0.85, float(p % 2) * 0.6, float(p - 1) * 0.7)
			puff.material_override = mats[(i + p) % mats.size()]
			cluster.add_child(puff)

		_drifting_clouds.append({
			"node": cluster,
			"base": base_pos,
			"speed": 0.16 + float(i % 4) * 0.05,
			"phase": float(i) * 1.17,
		})


func _build_sunbeams_and_motes() -> void:
	_sunbeams.clear()
	var beam_coords: Array[Vector3] = [
		Vector3(-9.5, 14.0, -6.0),
		Vector3(9.5, 14.0, -6.0),
		Vector3(-12.5, 13.0, 4.0),
		Vector3(12.5, 13.0, 4.0),
		Vector3(-5.0, 15.5, -13.0),
		Vector3(5.0, 15.5, -13.0),
		Vector3(0.0, 16.0, -9.5),
		Vector3(0.0, 15.0, 1.5),
	]
	for i in range(beam_coords.size()):
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.85
		cyl.bottom_radius = 2.6
		cyl.height = 30.0
		cyl.radial_segments = 16
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.albedo_color = Color(1.0, 0.88, 0.42, 0.10)

		var beam := MeshInstance3D.new()
		beam.mesh = cyl
		beam.material_override = mat
		beam.position = beam_coords[i]
		beam.rotation_degrees = Vector3(8.0, 0.0, -10.0 if i % 2 == 0 else 10.0)
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_stage_root.add_child(beam)
		_sunbeams.append(beam)

	# Shimmering floating golden motes
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.075
	mote_mesh.height = 0.15
	mote_mesh.radial_segments = 8
	mote_mesh.rings = 4
	var mote_mat := StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.albedo_color = Color(1.0, 0.92, 0.48)
	mote_mesh.material = mote_mat

	_motes_particles = CPUParticles3D.new()
	_motes_particles.name = "GoldenMotes"
	_motes_particles.position = Vector3(0.0, 2.2, -1.5)
	_motes_particles.amount = 85
	_motes_particles.lifetime = 5.5
	_motes_particles.preprocess = 2.5
	_motes_particles.mesh = mote_mesh
	_motes_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_motes_particles.emission_box_extents = Vector3(13.0, 4.0, 14.0)
	_motes_particles.direction = Vector3(0.0, 1.0, 0.0)
	_motes_particles.spread = 28.0
	_motes_particles.gravity = Vector3(0.0, 0.08, 0.0)
	_motes_particles.initial_velocity_min = 0.25
	_motes_particles.initial_velocity_max = 0.75
	_motes_particles.scale_amount_min = 0.5
	_motes_particles.scale_amount_max = 1.45
	_stage_root.add_child(_motes_particles)


func _build_mustard_portal() -> void:
	_portal_root = Node3D.new()
	_portal_root.name = "MustardPortalArchway"
	_portal_root.position = Vector3(0.0, 0.0, -9.2)
	_stage_root.add_child(_portal_root)

	var gold_mat := _make_mat(Color(0.92, 0.72, 0.16), 0.28, 0.72, Color(0.45, 0.32, 0.04), 0.45)
	var trim_mat := _make_mat(Color(1.0, 0.88, 0.36), 0.20, 0.82, Color(0.65, 0.48, 0.08), 0.65)
	var stone_mat := _make_mat(Color(0.95, 0.85, 0.52), 0.55, 0.18, Color(0.20, 0.14, 0.02), 0.20)

	# Wide stepped golden sanctuary threshold
	var step1 := MeshInstance3D.new()
	step1.mesh = HighPolyMeshKit.make_beveled_box(Vector3(11.6, 0.42, 3.6), 0.10)
	step1.position = Vector3(0.0, 0.15, 0.0)
	step1.material_override = stone_mat
	_portal_root.add_child(step1)

	# Fluted columns on left and right
	for side in [-1.0, 1.0]:
		var ped := MeshInstance3D.new()
		ped.mesh = HighPolyMeshKit.make_beveled_box(Vector3(1.85, 0.95, 1.85), 0.12)
		ped.position = Vector3(side * 4.15, 0.72, 0.0)
		ped.material_override = gold_mat
		_portal_root.add_child(ped)

		var col := MeshInstance3D.new()
		col.mesh = HighPolyMeshKit.make_fluted_column(0.66, 5.4, 14, 32)
		col.position = Vector3(side * 4.15, 3.85, 0.0)
		col.material_override = stone_mat
		_portal_root.add_child(col)

		var cap := MeshInstance3D.new()
		cap.mesh = HighPolyMeshKit.make_beveled_box(Vector3(1.75, 0.55, 1.75), 0.10)
		cap.position = Vector3(side * 4.15, 6.72, 0.0)
		cap.material_override = trim_mat
		_portal_root.add_child(cap)

	# Monumental curved archway
	var main_arch := MeshInstance3D.new()
	main_arch.mesh = HighPolyMeshKit.make_curved_arch(8.3, 4.5, 1.15, 1.65, 24)
	main_arch.position = Vector3(0.0, 6.65, 0.0)
	main_arch.material_override = gold_mat
	_portal_root.add_child(main_arch)

	var inner_arch := MeshInstance3D.new()
	inner_arch.mesh = HighPolyMeshKit.make_curved_arch(7.25, 3.9, 0.36, 1.85, 24)
	inner_arch.position = Vector3(0.0, 6.65, 0.0)
	inner_arch.material_override = trim_mat
	_portal_root.add_child(inner_arch)

	# Ornate sunburst keystone crown at apex of the archway
	var crown_ring := MeshInstance3D.new()
	crown_ring.mesh = HighPolyMeshKit.make_torus(0.92, 0.16, 24, 12)
	crown_ring.position = Vector3(0.0, 11.45, 0.15)
	crown_ring.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	crown_ring.material_override = trim_mat
	_portal_root.add_child(crown_ring)

	# Swirling radiant golden-white mustard portal plane
	var portal_quad := QuadMesh.new()
	portal_quad.size = Vector2(7.8, 10.6)
	var portal_shader := Shader.new()
	portal_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;

uniform float flare : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	// Archway mask: rectangular lower half, semicircular top
	float arch_dist = 0.0;
	if (uv.y > 0.18) {
		vec2 c = vec2(uv.x, (uv.y - 0.18) / 0.82);
		arch_dist = length(c);
	} else {
		arch_dist = abs(uv.x);
	}
	float mask = 1.0 - smoothstep(0.86, 1.0, arch_dist);

	vec2 centered = vec2(uv.x, uv.y * 1.15);
	float r = length(centered);
	float ang = atan(centered.y, centered.x);
	float swirl = sin(ang * 5.0 - TIME * 2.4 + r * 7.5) * 0.5 + 0.5;
	float rings = sin(r * 11.0 - TIME * 3.1) * 0.5 + 0.5;

	vec3 dijon = vec3(0.92, 0.68, 0.12);
	vec3 honey = vec3(1.0, 0.88, 0.40);
	vec3 core_white = vec3(1.0, 0.99, 0.90);

	vec3 col = mix(dijon, honey, swirl * 0.65 + rings * 0.35);
	float center_glow = exp(-r * 2.2);
	col = mix(col, core_white, clamp(center_glow + flare * 0.85, 0.0, 1.0));
	col *= (1.25 + flare * 1.4);

	ALBEDO = col;
	ALPHA = mask * clamp(0.92 + flare * 0.08, 0.0, 1.0);
}
"""
	_portal_shader_mat = ShaderMaterial.new()
	_portal_shader_mat.shader = portal_shader
	_portal_shader_mat.set_shader_parameter("flare", 0.0)

	_portal_plane = MeshInstance3D.new()
	_portal_plane.name = "PortalVortexPlane"
	_portal_plane.mesh = portal_quad
	_portal_plane.material_override = _portal_shader_mat
	_portal_plane.position = Vector3(0.0, 5.45, 0.0)
	_portal_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_portal_root.add_child(_portal_plane)

	# Warm pulsing OmniLight3D inside the portal
	_portal_light = OmniLight3D.new()
	_portal_light.name = "PortalGlowLight"
	_portal_light.position = Vector3(0.0, 4.6, 1.6)
	_portal_light.light_color = Color(1.0, 0.86, 0.36)
	_portal_light.light_energy = 5.0
	_portal_light.omni_range = 34.0
	_portal_root.add_child(_portal_light)

	# Portal golden spark stream
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.09
	spark_mesh.height = 0.18
	spark_mesh.radial_segments = 8
	spark_mesh.rings = 4
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.albedo_color = Color(1.0, 0.96, 0.68)
	spark_mesh.material = spark_mat

	_portal_particles = CPUParticles3D.new()
	_portal_particles.name = "PortalSparks"
	_portal_particles.position = Vector3(0.0, 4.8, 0.4)
	_portal_particles.amount = 55
	_portal_particles.lifetime = 3.2
	_portal_particles.preprocess = 1.5
	_portal_particles.mesh = spark_mesh
	_portal_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_portal_particles.emission_ring_radius = 3.6
	_portal_particles.emission_ring_inner_radius = 2.6
	_portal_particles.emission_ring_height = 0.6
	_portal_particles.emission_ring_axis = Vector3(0.0, 0.0, 1.0)
	_portal_particles.direction = Vector3(0.0, 0.25, 1.0)
	_portal_particles.spread = 35.0
	_portal_particles.gravity = Vector3(0.0, 0.22, 0.0)
	_portal_particles.initial_velocity_min = 0.45
	_portal_particles.initial_velocity_max = 1.15
	_portal_particles.scale_amount_min = 0.4
	_portal_particles.scale_amount_max = 1.25
	_portal_root.add_child(_portal_particles)


func _build_mustard_jesus() -> void:
	_jesus_root = Node3D.new()
	_jesus_root.name = "MustardJesus"
	_jesus_root.position = Vector3(0.0, 0.0, -3.2)
	_stage_root.add_child(_jesus_root)

	var robe_mat := _make_mat(Color(0.90, 0.71, 0.14), 0.66, 0.04, Color(0.16, 0.11, 0.02), 0.18)
	var robe_light_mat := _make_mat(Color(0.96, 0.82, 0.28), 0.58, 0.06, Color(0.20, 0.14, 0.03), 0.22)
	var sash_mat := _make_mat(Color(0.72, 0.48, 0.06), 0.46, 0.18, Color(0.22, 0.13, 0.01), 0.28)
	var trim_gold_mat := _make_mat(Color(1.0, 0.88, 0.36), 0.25, 0.78, Color(0.55, 0.42, 0.06), 0.55)
	var skin_mat := _make_mat(Color(0.87, 0.69, 0.54), 0.58, 0.02)
	var hair_mat := _make_mat(Color(0.26, 0.15, 0.08), 0.52, 0.05)
	var beard_mat := _make_mat(Color(0.24, 0.14, 0.07), 0.58, 0.04)
	var sandal_mat := _make_mat(Color(0.36, 0.22, 0.11), 0.70, 0.02)
	var eye_mat := _make_mat(Color(0.14, 0.09, 0.05), 0.16, 0.08)

	# Sandals peeking beneath the robe
	for side in [-1.0, 1.0]:
		var foot := _add_mesh(_jesus_root, CapsuleMesh.new(), sandal_mat, Vector3(side * 0.18, 0.07, 0.08))
		foot.scale = Vector3(0.24, 0.16, 0.38)
		foot.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	# Flowing mustard robe lower skirt (sculpted fluted drape)
	var skirt := CylinderMesh.new()
	skirt.top_radius = 0.28
	skirt.bottom_radius = 0.56
	skirt.height = 1.25
	skirt.radial_segments = 24
	_add_mesh(_jesus_root, skirt, robe_mat, Vector3(0.0, 0.64, 0.0))

	# Golden embroidered bottom hem ring
	var hem := _add_mesh(_jesus_root, HighPolyMeshKit.make_torus(0.54, 0.035, 24, 10), trim_gold_mat, Vector3(0.0, 0.08, 0.0))
	hem.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	# Animated upper body pivot
	_jesus_torso = Node3D.new()
	_jesus_torso.name = "TorsoPivot"
	_jesus_torso.position = Vector3(0.0, 1.05, 0.0)
	_jesus_root.add_child(_jesus_torso)

	# Upper mustard tunic
	var upper_robe := CylinderMesh.new()
	upper_robe.top_radius = 0.26
	upper_robe.bottom_radius = 0.30
	upper_robe.height = 0.72
	upper_robe.radial_segments = 22
	_add_mesh(_jesus_torso, upper_robe, robe_light_mat, Vector3(0.0, 0.36, 0.0))

	# Shoulders mantle
	var shoulders := SphereMesh.new()
	shoulders.radius = 0.34
	shoulders.height = 0.34
	var sh_inst := _add_mesh(_jesus_torso, shoulders, robe_mat, Vector3(0.0, 0.64, 0.0))
	sh_inst.scale = Vector3(1.18, 0.62, 0.74)

	# Diagonal deep-mustard sash across chest & draped down the hip
	var sash_chest := CapsuleMesh.new()
	sash_chest.radius = 0.085
	sash_chest.height = 0.78
	var sash_inst := _add_mesh(_jesus_torso, sash_chest, sash_mat, Vector3(0.0, 0.38, 0.14))
	sash_inst.rotation_degrees = Vector3(0.0, 0.0, 34.0)
	sash_inst.scale = Vector3(1.15, 1.0, 0.48)

	var sash_waist := _add_mesh(_jesus_torso, HighPolyMeshKit.make_torus(0.30, 0.048, 22, 10), sash_mat, Vector3(0.0, 0.06, 0.0))
	sash_waist.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	var sash_tail := CapsuleMesh.new()
	sash_tail.radius = 0.075
	sash_tail.height = 0.74
	var tail_inst := _add_mesh(_jesus_torso, sash_tail, sash_mat, Vector3(-0.24, -0.32, 0.20))
	tail_inst.rotation_degrees = Vector3(6.0, 0.0, -8.0)
	tail_inst.scale = Vector3(1.0, 1.0, 0.42)

	# Welcoming arms with draped mustard sleeves
	_jesus_left_arm = _build_jesus_arm(1.0, robe_mat, skin_mat)
	_jesus_left_arm.position = Vector3(0.36, 0.62, 0.0)
	_jesus_torso.add_child(_jesus_left_arm)

	_jesus_right_arm = _build_jesus_arm(-1.0, robe_mat, skin_mat)
	_jesus_right_arm.position = Vector3(-0.36, 0.62, 0.0)
	_jesus_torso.add_child(_jesus_right_arm)

	# Neck & Head Pivot
	var neck := CylinderMesh.new()
	neck.top_radius = 0.095
	neck.bottom_radius = 0.115
	neck.height = 0.18
	_add_mesh(_jesus_torso, neck, skin_mat, Vector3(0.0, 0.78, 0.0))

	_jesus_head = Node3D.new()
	_jesus_head.name = "HeadPivot"
	_jesus_head.position = Vector3(0.0, 0.96, 0.0)
	_jesus_torso.add_child(_jesus_head)

	# Sculpted warm head
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.21
	head_mesh.height = 0.46
	head_mesh.radial_segments = 24
	head_mesh.rings = 16
	var head_inst := _add_mesh(_jesus_head, head_mesh, skin_mat, Vector3(0.0, 0.04, 0.0))
	head_inst.scale = Vector3(0.92, 1.05, 0.96)

	# Nose & gentle eyes
	var nose := CapsuleMesh.new()
	nose.radius = 0.028
	nose.height = 0.08
	var nose_inst := _add_mesh(_jesus_head, nose, skin_mat, Vector3(0.0, 0.03, 0.20))
	nose_inst.rotation_degrees = Vector3(18.0, 0.0, 0.0)

	for side in [-1.0, 1.0]:
		var eye := SphereMesh.new()
		eye.radius = 0.022
		eye.height = 0.044
		_add_mesh(_jesus_head, eye, eye_mat, Vector3(side * 0.072, 0.075, 0.178))

		var brow := CapsuleMesh.new()
		brow.radius = 0.014
		brow.height = 0.068
		var brow_inst := _add_mesh(_jesus_head, brow, hair_mat, Vector3(side * 0.072, 0.115, 0.175))
		brow_inst.rotation_degrees = Vector3(0.0, 0.0, 90.0 + side * 8.0)

	# Full brown beard & mustache
	var beard_chin := SphereMesh.new()
	beard_chin.radius = 0.155
	beard_chin.height = 0.34
	var beard_inst := _add_mesh(_jesus_head, beard_chin, beard_mat, Vector3(0.0, -0.10, 0.095))
	beard_inst.scale = Vector3(1.06, 1.15, 0.85)

	for side in [-1.0, 1.0]:
		var jaw_beard := CapsuleMesh.new()
		jaw_beard.radius = 0.075
		jaw_beard.height = 0.24
		var jb := _add_mesh(_jesus_head, jaw_beard, beard_mat, Vector3(side * 0.125, -0.04, 0.065))
		jb.rotation_degrees = Vector3(14.0, 0.0, side * 14.0)

		var stache := CapsuleMesh.new()
		stache.radius = 0.028
		stache.height = 0.11
		var st_inst := _add_mesh(_jesus_head, stache, beard_mat, Vector3(side * 0.045, -0.02, 0.195))
		st_inst.rotation_degrees = Vector3(0.0, 0.0, 74.0 * side)

	# Shoulder-length brown hair (crown cap + flowing side locks + wavy back tresses)
	var crown_hair := SphereMesh.new()
	crown_hair.radius = 0.228
	crown_hair.height = 0.42
	var ch_inst := _add_mesh(_jesus_head, crown_hair, hair_mat, Vector3(0.0, 0.09, -0.025))
	ch_inst.scale = Vector3(1.02, 0.94, 1.04)

	for side in [-1.0, 1.0]:
		var side_lock := CapsuleMesh.new()
		side_lock.radius = 0.092
		side_lock.height = 0.56
		var sl := _add_mesh(_jesus_head, side_lock, hair_mat, Vector3(side * 0.185, -0.13, -0.02))
		sl.rotation_degrees = Vector3(8.0, 0.0, side * -12.0)

		var shoulder_wave := CapsuleMesh.new()
		shoulder_wave.radius = 0.082
		shoulder_wave.height = 0.34
		var sw := _add_mesh(_jesus_head, shoulder_wave, hair_mat, Vector3(side * 0.215, -0.26, 0.04))
		sw.rotation_degrees = Vector3(-16.0, 0.0, side * -18.0)

	var back_hair := CapsuleMesh.new()
	back_hair.radius = 0.19
	back_hair.height = 0.58
	var bh := _add_mesh(_jesus_head, back_hair, hair_mat, Vector3(0.0, -0.14, -0.14))
	bh.scale = Vector3(1.12, 1.0, 0.62)

	# Radiant glowing golden halo behind Mustard Jesus's head
	var halo_mat := _make_mat(Color(1.0, 0.92, 0.42), 0.12, 0.85, Color(1.0, 0.85, 0.24), 3.4)
	_jesus_halo = _add_mesh(_jesus_head, HighPolyMeshKit.make_torus(0.52, 0.048, 32, 14), halo_mat, Vector3(0.0, 0.10, -0.22))
	_jesus_halo.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	# Soft radiant disc inside halo
	var halo_disc_mesh := CylinderMesh.new()
	halo_disc_mesh.top_radius = 0.48
	halo_disc_mesh.bottom_radius = 0.48
	halo_disc_mesh.height = 0.02
	var halo_disc_mat := StandardMaterial3D.new()
	halo_disc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_disc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_disc_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_disc_mat.albedo_color = Color(1.0, 0.90, 0.38, 0.26)
	var halo_disc := _add_mesh(_jesus_halo, halo_disc_mesh, halo_disc_mat, Vector3.ZERO)
	halo_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var halo_light := OmniLight3D.new()
	halo_light.position = Vector3(0.0, 0.12, -0.15)
	halo_light.light_color = Color(1.0, 0.88, 0.38)
	halo_light.light_energy = 2.6
	halo_light.omni_range = 7.5
	_jesus_head.add_child(halo_light)


func _build_jesus_arm(side: float, robe_mat: StandardMaterial3D, skin_mat: StandardMaterial3D) -> Node3D:
	var arm_root := Node3D.new()

	var sleeve := CylinderMesh.new()
	sleeve.top_radius = 0.11
	sleeve.bottom_radius = 0.16
	sleeve.height = 0.56
	_add_mesh(arm_root, sleeve, robe_mat, Vector3(side * 0.04, -0.26, 0.0))

	var forearm := CapsuleMesh.new()
	forearm.radius = 0.068
	forearm.height = 0.32
	_add_mesh(arm_root, forearm, skin_mat, Vector3(side * 0.05, -0.58, 0.04))

	var hand := SphereMesh.new()
	hand.radius = 0.075
	hand.height = 0.14
	var h_inst := _add_mesh(arm_root, hand, skin_mat, Vector3(side * 0.05, -0.76, 0.07))
	h_inst.scale = Vector3(0.88, 1.15, 0.65)

	return arm_root


func _rebuild_player_figure(model_index: int) -> void:
	if _player_root != null and is_instance_valid(_player_root):
		_stage_root.remove_child(_player_root)
		_player_root.queue_free()

	_player_root = Node3D.new()
	_player_root.name = "OldStagePlayerOnCloud"
	_player_root.position = Vector3(0.0, 0.0, 4.2)
	_player_root.rotation = Vector3(0.0, PI, 0.0)
	_stage_root.add_child(_player_root)

	_player_body = Node3D.new()
	_player_body.name = "PlayerBody"
	_player_root.add_child(_player_body)

	# Palette adapts subtly to the player's chosen model_index while staying clearly Old-stage
	var shirt_colors: Array[Color] = [
		Color(0.92, 0.44, 0.14), # 0: Classic Stubby Orange
		Color(0.88, 0.87, 0.84), # 1: Marble Greek
		Color(0.76, 0.56, 0.42), # 2: Veiny Olympian
		Color(0.68, 0.14, 0.16), # 3: Spartan Crimson
		Color(0.38, 0.44, 0.54), # 4: Colossus Slate
		Color(0.96, 0.78, 0.22), # 5: Golden Demigod
	]
	var shorts_colors: Array[Color] = [
		Color(0.18, 0.34, 0.68),
		Color(0.76, 0.74, 0.70),
		Color(0.28, 0.22, 0.18),
		Color(0.66, 0.50, 0.20),
		Color(0.24, 0.28, 0.34),
		Color(0.94, 0.92, 0.84),
	]
	var idx := clampi(model_index, 0, shirt_colors.size() - 1)

	var shirt_mat := _make_mat(shirt_colors[idx], 0.64, 0.05)
	var shorts_mat := _make_mat(shorts_colors[idx], 0.70, 0.04)
	var skin_mat := _make_mat(Color(0.90, 0.74, 0.62), 0.60, 0.02)
	var silver_hair_mat := _make_mat(Color(0.86, 0.88, 0.92), 0.52, 0.06)
	var cast_mat := _make_mat(Color(0.95, 0.94, 0.90), 0.82, 0.02)
	var mustard_stain_mat := _make_mat(Color(0.90, 0.72, 0.16), 0.60, 0.04)
	var shoe_mat := _make_mat(Color(0.24, 0.18, 0.14), 0.66, 0.04)

	# Two stubby normal legs
	for side in [-1.0, 1.0]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.11
		leg.height = 0.48
		_add_mesh(_player_body, leg, shorts_mat, Vector3(side * 0.20, 0.32, 0.0))

		var shoe := CapsuleMesh.new()
		shoe.radius = 0.095
		shoe.height = 0.22
		var sh := _add_mesh(_player_body, shoe, shoe_mat, Vector3(side * 0.20, 0.08, 0.08))
		sh.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	# Iconic absurdly large plaster-cast third leg resting forward/between legs
	var third_thigh := CapsuleMesh.new()
	third_thigh.radius = 0.22
	third_thigh.height = 0.95
	var tt := _add_mesh(_player_body, third_thigh, cast_mat, Vector3(0.0, 0.42, 0.42))
	tt.rotation_degrees = Vector3(62.0, 0.0, 0.0)

	var third_shin := CapsuleMesh.new()
	third_shin.radius = 0.24
	third_shin.height = 1.05
	var ts := _add_mesh(_player_body, third_shin, cast_mat, Vector3(0.0, 0.26, 1.05))
	ts.rotation_degrees = Vector3(84.0, 0.0, 0.0)

	# Golden mustard ribbon / badge of honor around the giant cast
	var cast_band := _add_mesh(_player_body, HighPolyMeshKit.make_torus(0.245, 0.04, 18, 10), mustard_stain_mat, Vector3(0.0, 0.28, 0.95))
	cast_band.rotation_degrees = Vector3(0.0, 0.0, 0.0)

	var third_foot := HighPolyMeshKit.make_beveled_box(Vector3(0.46, 0.32, 0.56), 0.08)
	_add_mesh(_player_body, third_foot, cast_mat, Vector3(0.0, 0.22, 1.56))

	# Stubby, slightly hunched Old-stage torso
	var torso := CapsuleMesh.new()
	torso.radius = 0.31
	torso.height = 0.72
	var t_inst := _add_mesh(_player_body, torso, shirt_mat, Vector3(0.0, 0.88, 0.04))
	t_inst.rotation_degrees = Vector3(8.0, 0.0, 0.0)
	t_inst.scale = Vector3(1.08, 1.0, 0.92)

	# Stubby arms resting slightly out in awe
	for side in [-1.0, 1.0]:
		var arm := CapsuleMesh.new()
		arm.radius = 0.095
		arm.height = 0.50
		var a_inst := _add_mesh(_player_body, arm, skin_mat, Vector3(side * 0.38, 0.86, 0.06))
		a_inst.rotation_degrees = Vector3(-12.0, 0.0, side * 18.0)

	# Old-stage Head (silver hair ring + silver mustache, tilted slightly upward toward Mustard Jesus)
	var head_pivot := Node3D.new()
	head_pivot.position = Vector3(0.0, 1.38, 0.10)
	head_pivot.rotation_degrees = Vector3(-10.0, 0.0, 0.0)
	_player_body.add_child(head_pivot)

	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	_add_mesh(head_pivot, head, skin_mat, Vector3.ZERO)

	# Silver-white elderly hair tufts on sides & back (classic silver-age crown)
	var back_tuft := _add_mesh(head_pivot, HighPolyMeshKit.make_torus(0.20, 0.065, 20, 10), silver_hair_mat, Vector3(0.0, 0.05, -0.02))
	back_tuft.rotation_degrees = Vector3(82.0, 0.0, 0.0)

	# Distinguished silver-white mustache & brows
	var stache := CapsuleMesh.new()
	stache.radius = 0.036
	stache.height = 0.18
	var st_inst := _add_mesh(head_pivot, stache, silver_hair_mat, Vector3(0.0, -0.04, 0.21))
	st_inst.rotation_degrees = Vector3(0.0, 0.0, 90.0)


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	parent.add_child(inst)
	return inst


func _make_mat(
	col: Color,
	rough: float = 0.55,
	metal: float = 0.0,
	emissive: Color = Color.BLACK,
	emissive_energy: float = 0.0
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metal
	if emissive_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emissive
		mat.emission_energy_multiplier = emissive_energy
	return mat


# ---------------------------------------------------------------------------
# Cinematic UI & Credits Overlay Construction
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "MustardCutsceneUI"
	_ui_layer.layer = 60
	_ui_layer.visible = false
	add_child(_ui_layer)

	# Cinematic letterbox bars
	_letterbox_top = ColorRect.new()
	_letterbox_top.color = Color(0.02, 0.015, 0.01, 0.92)
	_letterbox_top.anchor_left = 0.0
	_letterbox_top.anchor_right = 1.0
	_letterbox_top.anchor_top = 0.0
	_letterbox_top.anchor_bottom = 0.0
	_letterbox_top.offset_bottom = 52.0
	_letterbox_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_letterbox_top)

	_letterbox_bot = ColorRect.new()
	_letterbox_bot.color = Color(0.02, 0.015, 0.01, 0.92)
	_letterbox_bot.anchor_left = 0.0
	_letterbox_bot.anchor_right = 1.0
	_letterbox_bot.anchor_top = 1.0
	_letterbox_bot.anchor_bottom = 1.0
	_letterbox_bot.offset_top = -52.0
	_letterbox_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_letterbox_bot)

	# Subtitle bar
	_subtitle_panel = PanelContainer.new()
	_subtitle_panel.anchor_left = 0.14
	_subtitle_panel.anchor_right = 0.86
	_subtitle_panel.anchor_top = 1.0
	_subtitle_panel.anchor_bottom = 1.0
	_subtitle_panel.offset_top = -172.0
	_subtitle_panel.offset_bottom = -64.0
	_subtitle_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sub_style := StyleBoxFlat.new()
	sub_style.bg_color = Color(0.07, 0.05, 0.02, 0.82)
	sub_style.border_color = Color(0.95, 0.78, 0.22, 0.85)
	sub_style.set_border_width_all(2)
	sub_style.set_corner_radius_all(10)
	sub_style.content_margin_left = 26
	sub_style.content_margin_right = 26
	sub_style.content_margin_top = 14
	sub_style.content_margin_bottom = 14
	_subtitle_panel.add_theme_stylebox_override("panel", sub_style)
	_ui_layer.add_child(_subtitle_panel)

	var sub_vbox := VBoxContainer.new()
	sub_vbox.add_theme_constant_override("separation", 6)
	_subtitle_panel.add_child(sub_vbox)

	_speaker_label = Label.new()
	_speaker_label.text = "MUSTARD JESUS"
	_speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker_label.add_theme_font_size_override("font_size", 16)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.26))
	sub_vbox.add_child(_speaker_label)

	_quote_label = Label.new()
	_quote_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quote_label.add_theme_font_size_override("font_size", 22)
	_quote_label.add_theme_color_override("font_color", Color(0.99, 0.97, 0.90))
	sub_vbox.add_child(_quote_label)

	_advance_hint_label = Label.new()
	_advance_hint_label.text = "[SPACE / CLICK] Next"
	_advance_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_advance_hint_label.add_theme_font_size_override("font_size", 12)
	_advance_hint_label.add_theme_color_override("font_color", Color(0.88, 0.78, 0.48, 0.72))
	sub_vbox.add_child(_advance_hint_label)

	# Glowing [ENTER] Portal Prompt
	_enter_prompt_panel = PanelContainer.new()
	_enter_prompt_panel.anchor_left = 0.20
	_enter_prompt_panel.anchor_right = 0.80
	_enter_prompt_panel.anchor_top = 0.0
	_enter_prompt_panel.anchor_bottom = 0.0
	_enter_prompt_panel.offset_top = 74.0
	_enter_prompt_panel.offset_bottom = 138.0
	_enter_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var prompt_style := StyleBoxFlat.new()
	prompt_style.bg_color = Color(0.12, 0.08, 0.01, 0.88)
	prompt_style.border_color = Color(1.0, 0.86, 0.28, 0.96)
	prompt_style.set_border_width_all(3)
	prompt_style.set_corner_radius_all(12)
	prompt_style.content_margin_left = 22
	prompt_style.content_margin_right = 22
	prompt_style.content_margin_top = 12
	prompt_style.content_margin_bottom = 12
	_enter_prompt_panel.add_theme_stylebox_override("panel", prompt_style)
	_ui_layer.add_child(_enter_prompt_panel)

	_enter_prompt_label = Label.new()
	_enter_prompt_label.text = "IT IS TIME — PRESS [ENTER] TO ENTER THE MUSTARD PORTAL"
	_enter_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enter_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_enter_prompt_label.add_theme_font_size_override("font_size", 22)
	_enter_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.46))
	_enter_prompt_panel.add_child(_enter_prompt_label)

	# Credits Sequence Overlay
	_credits_backdrop = ColorRect.new()
	_credits_backdrop.color = Color(0.03, 0.024, 0.014, 1.0)
	_credits_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_backdrop.visible = false
	_ui_layer.add_child(_credits_backdrop)

	_credits_clip = Control.new()
	_credits_clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_clip.clip_contents = true
	_credits_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_clip.visible = false
	_ui_layer.add_child(_credits_clip)

	_credits_scroll_box = VBoxContainer.new()
	_credits_scroll_box.anchor_left = 0.0
	_credits_scroll_box.anchor_right = 1.0
	_credits_scroll_box.anchor_top = 0.0
	_credits_scroll_box.anchor_bottom = 0.0
	_credits_scroll_box.add_theme_constant_override("separation", 18)
	_credits_clip.add_child(_credits_scroll_box)

	_add_credit_line("BROKEN LEG SISYPHUS", 44, Color(1.0, 0.84, 0.24))
	_add_credit_spacer(36)
	_add_credit_line("Created by", 20, Color(0.84, 0.78, 0.62))
	_add_credit_line("Traversty", 34, Color(0.99, 0.96, 0.88))
	_add_credit_line("Chef's Salad", 34, Color(0.99, 0.96, 0.88))
	_add_credit_spacer(46)
	_add_credit_line("Game Dedicated to", 20, Color(0.84, 0.78, 0.62))
	_add_credit_line("The Mustard Men", 38, Color(1.0, 0.82, 0.22))
	_add_credit_spacer(64)
	_add_credit_line("Thank you for climbing.", 26, Color(0.96, 0.92, 0.78))

	_credits_skip_label = Label.new()
	_credits_skip_label.text = "[ESC / SPACE] Skip Credits"
	_credits_skip_label.anchor_left = 1.0
	_credits_skip_label.anchor_right = 1.0
	_credits_skip_label.anchor_top = 1.0
	_credits_skip_label.anchor_bottom = 1.0
	_credits_skip_label.offset_left = -240.0
	_credits_skip_label.offset_top = -42.0
	_credits_skip_label.offset_right = -20.0
	_credits_skip_label.offset_bottom = -14.0
	_credits_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_credits_skip_label.add_theme_font_size_override("font_size", 14)
	_credits_skip_label.add_theme_color_override("font_color", Color(0.85, 0.78, 0.56, 0.55))
	_credits_skip_label.visible = false
	_ui_layer.add_child(_credits_skip_label)

	# Fullscreen Fade Overlay (mustard flash & smooth fade to black)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.94, 0.75, 0.16, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade_rect)


func _add_credit_line(text: String, font_size: int, color: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	_credits_scroll_box.add_child(lbl)


func _add_credit_spacer(px: float) -> void:
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0.0, px)
	_credits_scroll_box.add_child(sp)
