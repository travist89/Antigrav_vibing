extends Node3D

## In-Engine 3D Portrait Studio Stage for the Title Screen.
## Positioned at the active live map's world vantage point via set_world_vantage().
## Frames the real player model on the right 2/3 of the viewport, facing the camera,
## and auto-cycles Young -> Adult -> Old every 10 seconds with RNG 3rd-leg scale for Adult/Old.

signal preview_state_changed(age_stage: int, model_index: int, leg_scale: float, time_left: float)
signal preview_map_switch_requested()

const PLAYER_SCENE := preload("res://scenes/player/broken_leg_player.tscn")
const PROTOTYPE_MANAGER := preload("res://scenes/player/prototypes/prototype_manager.gd")

const STAGE_WORLD_OFFSET := Vector3(0.0, 0.0, 0.0)
const PORTRAIT_CAM_OFFSET := Vector3(-1.15, 1.55, 4.15)
const PORTRAIT_LOOK_OFFSET := Vector3(-0.78, 1.15, 0.0)
const HIP_LOCAL_POS := Vector3(0.0, 0.82, 0.16)
const LEG_SHOWCASE_YAW := -0.78  # Angles the giant 3rd leg out into clear camera view.
const BASE_FACING_YAW := PI - 0.22  # Faces the character directly toward the left-offset camera.

@export var cycle_interval: float = 10.0
@export var rng_leg_scale_min: float = 0.45
@export var rng_leg_scale_max: float = 1.95

var _rng := RandomNumberGenerator.new()
var _stage_built: bool = false
var _stage_active: bool = false
var _auto_cycle: bool = true

var _model_index: int = 1
var _age_stage: int = 0
var _leg_scale: float = 0.0
var _cycle_timer: float = 10.0
var _last_emitted_second: int = -1
var _anim_time: float = 0.0

var _current_model_name: String = "1. Marble Greek"
var _current_model_tagline: String = ""

var _studio_camera: Camera3D = null
var _preview_pivot: Node3D = null
var _preview_rig: Node3D = null
var _pedestal_ring_mat: StandardMaterial3D = null
var _key_light: SpotLight3D = null
var _rim_light: SpotLight3D = null
var _fill_light: OmniLight3D = null
var _motes: Array[Dictionary] = []

# Baseline local transforms from broken_leg_player.tscn relative to the hip pivot.
var _leg_part_baselines: Dictionary = {}


func _ready() -> void:
	name = "TitleScreenStage"
	position = STAGE_WORLD_OFFSET
	_rng.randomize()
	_build_stage()
	visible = false
	set_process(false)


func activate_stage(model_index: int = 1) -> void:
	if not _stage_built:
		_build_stage()
	_model_index = clampi(model_index, 0, 5)
	_age_stage = 0  # Always begin showcase cycle on Young -> Adult -> Old.
	_auto_cycle = true
	_cycle_timer = cycle_interval
	_last_emitted_second = -1
	_stage_active = true
	visible = true
	set_process(true)

	if _studio_camera != null:
		_studio_camera.current = true

	_apply_preview_appearance(true)
	preview_map_switch_requested.emit()


func set_world_vantage(world_pos: Vector3) -> void:
	position = world_pos
	_update_camera_framing()


func deactivate_stage() -> void:
	_stage_active = false
	visible = false
	set_process(false)
	if _studio_camera != null:
		_studio_camera.current = false


func set_manual_preview(model_index: int, age_stage: int, auto_cycle: bool) -> void:
	if not _stage_built:
		_build_stage()
	var prev_age := _age_stage
	_model_index = clampi(model_index, 0, 5)
	_age_stage = clampi(age_stage, 0, 2)
	_auto_cycle = auto_cycle
	_cycle_timer = cycle_interval
	_last_emitted_second = -1

	var should_roll := (_age_stage != 0) and (prev_age != _age_stage or _leg_scale <= 0.01)
	_apply_preview_appearance(should_roll)


func get_current_model_name() -> String:
	return _current_model_name


func get_current_model_tagline() -> String:
	return _current_model_tagline


func get_current_age_stage() -> int:
	return _age_stage


func get_current_leg_scale() -> float:
	return _leg_scale


func _process(delta: float) -> void:
	if not _stage_active:
		return

	_anim_time += delta

	# Subtle idle breathing & gentle head/body sway so the portrait feels alive.
	if is_instance_valid(_preview_pivot):
		_preview_pivot.rotation.y = BASE_FACING_YAW + sin(_anim_time * 0.85) * 0.065
		_preview_pivot.position.y = sin(_anim_time * 2.05) * 0.022

	if is_instance_valid(_preview_rig):
		var torso := _preview_rig.get_node_or_null("Torso") as Node3D
		if torso != null:
			var head := torso.get_node_or_null("Head") as Node3D
			if head != null:
				head.rotation.y = sin(_anim_time * 1.15) * 0.09
				head.rotation.x = sin(_anim_time * 1.7 + 0.5) * 0.045

	# Gentle drift for ambient golden dust motes.
	for mote in _motes:
		var mesh := mote["node"] as Node3D
		if is_instance_valid(mesh):
			var base_pos: Vector3 = mote["base_pos"]
			var phase: float = mote["phase"]
			var speed: float = mote["speed"]
			mesh.position = base_pos + Vector3(
				sin(_anim_time * speed + phase) * 0.18,
				cos(_anim_time * (speed * 0.75) + phase) * 0.14,
				sin(_anim_time * (speed * 0.6) + phase * 1.3) * 0.12
			)

	# 10-second Young -> Adult -> Old auto-cycle: request clean fade-to-black switch first!
	if _auto_cycle:
		_cycle_timer -= delta
		if _cycle_timer <= 0.0:
			_cycle_timer = cycle_interval
			_last_emitted_second = -1
			preview_map_switch_requested.emit()
		else:
			var sec_left := int(ceil(_cycle_timer))
			if sec_left != _last_emitted_second:
				_last_emitted_second = sec_left
				preview_state_changed.emit(_age_stage, _model_index, _leg_scale, _cycle_timer)


func advance_cycle_age() -> void:
	## Called by TitleScreen ONLY while screen is 100% black so map + age swap with zero visual pop!
	_age_stage = (_age_stage + 1) % 3
	_cycle_timer = cycle_interval
	_last_emitted_second = -1
	_apply_preview_appearance(true)


func _build_stage() -> void:
	if _stage_built:
		return
	_stage_built = true

	_build_gentle_face_fill()
	_build_camera()
	_build_preview_rig()


func _build_gentle_face_fill() -> void:
	# Uses the loaded map's real WorldEnvironment + DirectionalLight3D for authentic lighting,
	# with just a whisper-soft local face fill so night maps (SF, Tokyo) stay readable.
	_fill_light = OmniLight3D.new()
	_fill_light.name = "SubtleFaceFill"
	_fill_light.light_color = Color(1.0, 0.94, 0.86, 1.0)
	_fill_light.light_energy = 0.28
	_fill_light.omni_range = 5.0
	_fill_light.position = Vector3(-0.6, 1.75, 2.2)
	add_child(_fill_light)


func _build_camera() -> void:
	# Offset camera to the LEFT (-X) of the character so the character sits cleanly
	# on the RIGHT 2/3 of the viewport looking at the lens, with the live map & NPCs behind them!
	_studio_camera = Camera3D.new()
	_studio_camera.name = "TitleStudioCamera"
	_studio_camera.fov = 46.0
	_studio_camera.near = 0.1
	_studio_camera.far = 1600.0
	_studio_camera.current = false
	add_child(_studio_camera)
	_update_camera_framing()


func _build_preview_rig() -> void:
	_preview_pivot = Node3D.new()
	_preview_pivot.name = "PreviewCharacterPivot"
	_preview_pivot.position = Vector3.ZERO
	_preview_pivot.rotation.y = BASE_FACING_YAW
	add_child(_preview_pivot)

	var inst := PLAYER_SCENE.instantiate() as Node3D
	if inst == null:
		return

	# Strip gameplay script so zero player physics/input/HUD logic runs in the studio.
	inst.set_script(null)
	inst.name = "PreviewPlayerRig"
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

	# Freeze all RigidBody3D segments cleanly so Jolt physics never moves them.
	for body_name in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
		var rb := inst.get_node_or_null(body_name) as RigidBody3D
		if rb != null:
			rb.freeze = true
			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rb.gravity_scale = 0.0
			rb.collision_layer = 0
			rb.collision_mask = 0
			rb.sleeping = true

	_preview_pivot.add_child(inst)
	_preview_rig = inst

	# Cache baseline transforms for the 3rd leg parts relative to the hip pivot.
	_leg_part_baselines.clear()
	for part_name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		var part := _preview_rig.get_node_or_null(part_name) as Node3D
		if part != null:
			_leg_part_baselines[part_name] = {
				"offset": part.position - HIP_LOCAL_POS,
				"basis": part.basis,
			}


func _apply_preview_appearance(roll_rng_scale: bool) -> void:
	if not is_instance_valid(_preview_rig):
		return

	# Apply real character model via PrototypeManager (supports Young=0, Adult=1, Old=2).
	var info: Dictionary = PROTOTYPE_MANAGER.apply_prototype(_preview_rig, _model_index, _age_stage)
	_current_model_name = str(info.get("name", "Model %d" % _model_index))
	_current_model_tagline = str(info.get("tagline", ""))

	# Roll RNG 3rd-leg scale for Adult (1) and Old (2); hide completely for Young (0).
	if _age_stage == 0:
		_leg_scale = 0.0
		_apply_preview_leg_visibility_and_scale(false, 1.0)
	else:
		if roll_rng_scale or _leg_scale <= 0.01:
			_leg_scale = snappedf(_rng.randf_range(rng_leg_scale_min, rng_leg_scale_max), 0.01)
		_apply_preview_leg_visibility_and_scale(true, _leg_scale)

	# Adjust studio framing slightly for Young (shorter/compact) vs Adult/Old (giant 3rd leg).
	_update_camera_framing()

	preview_state_changed.emit(_age_stage, _model_index, _leg_scale, _cycle_timer)


func _apply_preview_leg_visibility_and_scale(is_visible: bool, leg_scale: float) -> void:
	if not is_instance_valid(_preview_rig):
		return

	var yaw_basis := Basis(Vector3.UP, LEG_SHOWCASE_YAW)
	var clamped_scale := clampf(leg_scale, 0.35, 2.2)

	for part_name in ["GiantThigh", "BrokenShin", "GiantFoot"]:
		var part := _preview_rig.get_node_or_null(part_name) as Node3D
		if part == null:
			continue
		part.visible = is_visible
		if not is_visible:
			continue

		# Reposition each leg segment cleanly from the hip pivot scaled by leg_scale
		# and angled out to the side so the RNG scale is immediately visible!
		if _leg_part_baselines.has(part_name):
			var base_entry: Dictionary = _leg_part_baselines[part_name]
			var base_offset: Vector3 = base_entry["offset"]
			var base_basis: Basis = base_entry["basis"]
			part.position = HIP_LOCAL_POS + (yaw_basis * (base_offset * clamped_scale))
			part.basis = yaw_basis * base_basis

		# Uniformly scale all visual children (default meshes + VisualSkin) cleanly.
		for child in part.get_children():
			if child is Node3D and not (child is CollisionShape3D) and not (child is Joint3D):
				var n3d := child as Node3D
				if not n3d.has_meta("_title_base_scale"):
					n3d.set_meta("_title_base_scale", n3d.scale)
					n3d.set_meta("_title_base_pos", n3d.position)
				var b_scale: Vector3 = n3d.get_meta("_title_base_scale", Vector3.ONE)
				var b_pos: Vector3 = n3d.get_meta("_title_base_pos", Vector3.ZERO)
				n3d.scale = b_scale * clamped_scale
				n3d.position = b_pos * clamped_scale


func _update_camera_framing() -> void:
	if not is_instance_valid(_studio_camera):
		return
	if not is_inside_tree() or not _studio_camera.is_inside_tree():
		return

	# Always anchor the portrait camera to the stage's current world vantage (global_position)
	# so Main Menu and Character Selector share the exact same close-up framing and switching
	# models or age stages never moves the camera away from the character.
	var stage_origin := global_position
	_studio_camera.look_at_from_position(
		stage_origin + PORTRAIT_CAM_OFFSET,
		stage_origin + PORTRAIT_LOOK_OFFSET,
		Vector3.UP
	)
	if _stage_active:
		_studio_camera.current = true
