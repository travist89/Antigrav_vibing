extends Node3D
class_name BrokenLegPlayer

## Exposed physics tuning parameters for rapid squad playtesting.
@export_group("Stubby Body Controls")
@export var crawl_force: float = 58.0
@export var crawl_max_speed: float = 5.8
@export var air_control_factor: float = 0.25
@export var upright_torque_strength: float = 17.0
@export var normal_torso_friction: float = 0.75
@export var brace_torso_friction: float = 2.8
@export var brace_linear_damp: float = 6.0

@export_group("Mouse Click & Drag Third Leg")
@export var mouse_drag_stiffness: float = 185.0
@export var mouse_drag_damping: float = 22.0
@export var mouse_drag_max_force: float = 340.0
@export var drag_brace_multiplier: float = 1.45
@export var max_drag_reach: float = 4.6
@export var forgiving_grab_radius: float = 2.4
@export var drag_uphill_lift_bias: float = 0.45

@export_group("Giant Third Leg Physics")
@export var torso_mass: float = 2.6
@export var thigh_mass: float = 5.0
@export var shin_mass: float = 6.4
@export var foot_mass: float = 4.0
@export var heave_up_impulse: float = 42.0
@export var heave_pull_impulse: float = 36.0
@export var heave_cooldown: float = 1.15
@export var leg_swing_force: float = 42.0
@export var drag_tether_assist: float = 22.0

@export_group("Tumble & Respawn")
@export var fall_drop_for_tumble: float = 3.5
@export var respawn_y_threshold: float = -12.0

signal stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	heave_ready_ratio: float,
	is_bracing: bool,
	grab_label: String,
	drag_tension: float
)
signal tool_hud_updated(prompt_text: String, powerup_active: bool, alert_text: String)
signal summit_reached()

@onready var torso: RigidBody3D = $Torso
@onready var giant_thigh: RigidBody3D = $GiantThigh
@onready var broken_shin: RigidBody3D = $BrokenShin
@onready var giant_foot: RigidBody3D = $GiantFoot
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/SpringArm3D/Camera3D
@onready var grab_tether: MeshInstance3D = $GrabTether
@onready var grab_target_marker: MeshInstance3D = $GrabTargetMarker

var _spawn_transforms: Dictionary = {}
var _torso_mat: PhysicsMaterial
var _tether_mat: StandardMaterial3D
var _heave_timer: float = 0.0
var _best_altitude: float = 0.0
var _peak_since_tumble: float = 0.0
var _tumbles: int = 0
var _won: bool = false
var _start_y: float = 0.0

# Visceral mouse click-and-drag state
var _grabbed_body: RigidBody3D = null
var _grab_label: String = ""
var _grab_local_offset: Vector3 = Vector3.ZERO
var _grab_depth_from_torso: float = 0.0
var _drag_tension: float = 0.0

# Active Wheelbarrow Power-Up state
var _active_wheelbarrow: Node3D = null
var _alert_text: String = ""
var _alert_timer: float = 0.0


func _ready() -> void:
	_apply_masses()
	_torso_mat = PhysicsMaterial.new()
	_torso_mat.friction = normal_torso_friction
	_torso_mat.bounce = 0.05
	torso.physics_material_override = _torso_mat

	_tether_mat = StandardMaterial3D.new()
	_tether_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tether_mat.albedo_color = Color(1.0, 0.86, 0.2, 1.0)
	grab_tether.material_override = _tether_mat
	grab_target_marker.material_override = _tether_mat

	for body in _all_bodies():
		_spawn_transforms[body] = body.global_transform
	_start_y = torso.global_position.y


func _apply_masses() -> void:
	torso.mass = torso_mass
	giant_thigh.mass = thigh_mass
	broken_shin.mass = shin_mass
	giant_foot.mass = foot_mass


func _all_bodies() -> Array[RigidBody3D]:
	return [torso, giant_thigh, broken_shin, giant_foot]


func _leg_bodies() -> Array[RigidBody3D]:
	return [giant_thigh, broken_shin, giant_foot]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_try_start_leg_grab(event.position)
		else:
			_release_leg_grab()


func _try_start_leg_grab(screen_pos: Vector2) -> void:
	if not camera:
		return

	var ray_origin := camera.project_ray_origin(screen_pos)
	var ray_dir := camera.project_ray_normal(screen_pos)
	var space_state := get_world_3d().direct_space_state
	# Layer 2 (Player) + Layer 3 (Tools) = bitmask 6
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_dir * 45.0, 6)
	var hit := space_state.intersect_ray(query)

	var chosen_body: RigidBody3D = null
	var chosen_world_point := Vector3.ZERO
	var chosen_label := ""

	if not hit.is_empty() and hit.collider is RigidBody3D:
		if hit.collider in _leg_bodies():
			chosen_body = hit.collider
			chosen_world_point = hit.position
			chosen_label = "THIRD LEG"
		elif hit.collider.is_in_group("grabbable_tool"):
			chosen_body = hit.collider
			chosen_world_point = hit.position
			chosen_label = "WHEELBARROW / TOOL"
	else:
		# Forgiving grab: snap to the closest segment of the giant third leg to the cursor ray.
		var best_dist := forgiving_grab_radius
		for body in _leg_bodies():
			var to_body := body.global_position - ray_origin
			var proj := maxf(0.0, to_body.dot(ray_dir))
			var closest_on_ray := ray_origin + ray_dir * proj
			var dist := closest_on_ray.distance_to(body.global_position)
			if dist < best_dist:
				best_dist = dist
				chosen_body = body
				chosen_world_point = body.global_position
				chosen_label = "THIRD LEG"

	if chosen_body:
		_grabbed_body = chosen_body
		_grab_label = chosen_label
		_grab_local_offset = chosen_body.to_local(chosen_world_point)
		var cam_forward := -camera.global_basis.z
		_grab_depth_from_torso = (chosen_world_point - torso.global_position).dot(cam_forward)
		grab_tether.visible = true
		grab_target_marker.visible = true


func _release_leg_grab() -> void:
	_grabbed_body = null
	_grab_label = ""
	_drag_tension = 0.0
	grab_tether.visible = false
	grab_target_marker.visible = false


func _physics_process(delta: float) -> void:
	if _heave_timer > 0.0:
		_heave_timer = maxf(0.0, _heave_timer - delta)
	if _alert_timer > 0.0:
		_alert_timer = maxf(0.0, _alert_timer - delta)
		if _alert_timer <= 0.0:
			_alert_text = ""

	if Input.is_action_just_pressed("reset_player"):
		respawn()
		return

	if _active_wheelbarrow != null and not is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow = null

	var nearby_wb := _find_nearby_wheelbarrow()
	if Input.is_action_just_pressed("interact_tool"):
		if _active_wheelbarrow != null:
			_active_wheelbarrow.undock_player("")
		elif nearby_wb != null:
			dock_into_wheelbarrow(nearby_wb)

	var is_bracing := Input.is_action_pressed("brace")
	var grounded := _is_torso_grounded()
	var wb_active: bool = _active_wheelbarrow != null and bool(_active_wheelbarrow.get("is_docked"))

	# Update torso grip when bracing so you can anchor yourself before yanking the giant third leg.
	_torso_mat.friction = brace_torso_friction if is_bracing else normal_torso_friction
	torso.linear_damp = brace_linear_damp if (is_bracing and grounded) else 0.9

	# Movement relative to camera yaw (massively boosted while docked in Wheelbarrow!).
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis: Basis = camera_rig.get_flat_basis() if camera_rig.has_method("get_flat_basis") else Basis.IDENTITY
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	var speed_mult: float = _active_wheelbarrow.crawl_speed_multiplier if wb_active else 1.0
	var force_mult: float = _active_wheelbarrow.crawl_force_multiplier if wb_active else 1.0

	if move_dir.length_squared() > 0.01 and not is_bracing:
		var control := 1.0 if grounded else (0.55 if wb_active else air_control_factor)
		var horiz_vel := Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
		if horiz_vel.length() < crawl_max_speed * speed_mult:
			torso.apply_central_force(move_dir * crawl_force * force_mult * control)
		if grounded:
			torso.apply_central_force(Vector3.UP * (12.0 if wb_active else 8.0))

		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		var current_yaw := torso.global_rotation.y
		var yaw_err := wrapf(target_yaw - current_yaw, -PI, PI)
		torso.apply_torque(Vector3.UP * yaw_err * 6.0)

	# Powered uphill drive when docked in the Wheelbarrow!
	if wb_active:
		_active_wheelbarrow.drive_with_player(move_dir, torso.global_position, is_bracing)

	# Keep the stubby torso trying to stay upright.
	var up_axis := torso.global_transform.basis.y
	var tilt_axis := up_axis.cross(Vector3.UP)
	torso.apply_torque(tilt_axis * upright_torque_strength)

	# Visceral LMB click-and-drag physics spring on the giant third leg or tools.
	if _grabbed_body and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_apply_mouse_drag(cam_basis, is_bracing)
	elif _grabbed_body:
		_release_leg_grab()

	# Q/E whips the giant third leg sideways to hook over ledges or un-snag it.
	var swing_input := Input.get_axis("swing_left", "swing_right")
	if absf(swing_input) > 0.01 and not wb_active:
		var right_dir := cam_basis.x
		var swing_vec := right_dir * swing_input * leg_swing_force
		broken_shin.apply_central_force(swing_vec)
		giant_foot.apply_central_force(swing_vec * 0.85)
		torso.apply_central_force(-swing_vec * 0.25)

	# SPACE: Wheelbarrow TURBO SURGE when docked, or Quick Leg Heave on foot!
	if Input.is_action_just_pressed("heave_leg") and _heave_timer <= 0.0:
		if wb_active:
			_heave_timer = _active_wheelbarrow.turbo_cooldown
			_active_wheelbarrow.trigger_turbo_surge(move_dir, cam_basis, torso)
		else:
			_perform_leg_heave(cam_basis, is_bracing)

	# Gentle tension assist when crawling uphill on foot.
	if not wb_active and move_dir.length_squared() > 0.01 and grounded:
		var to_torso := (torso.global_position - broken_shin.global_position)
		if to_torso.length() > 1.8:
			broken_shin.apply_central_force(to_torso.normalized() * drag_tether_assist)

	_track_progress_and_tumbles(is_bracing, wb_active, nearby_wb != null)


func _apply_mouse_drag(cam_basis: Basis, is_bracing: bool) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)

	var cam_forward := -camera.global_basis.z
	var plane_anchor := torso.global_position + cam_forward * clampf(_grab_depth_from_torso, -2.5, 2.5)
	var drag_plane := Plane(cam_forward, plane_anchor)
	var hit_point: Variant = drag_plane.intersects_ray(ray_origin, ray_dir)
	if hit_point == null:
		return

	var target_pos: Vector3 = hit_point
	var grab_world_pos := _grabbed_body.to_global(_grab_local_offset)

	# Bias slightly uphill along camera-forward as you hoist the leg high, making ledge clears feel awesome.
	var lift_above_torso := maxf(0.0, target_pos.y - torso.global_position.y)
	target_pos += (-cam_basis.z) * lift_above_torso * drag_uphill_lift_bias

	# Keep target within realistic physical reach of your stubby body.
	var torso_to_target := target_pos - torso.global_position
	if torso_to_target.length() > max_drag_reach:
		target_pos = torso.global_position + torso_to_target.normalized() * max_drag_reach

	var offset_from_com := grab_world_pos - _grabbed_body.global_position
	var point_vel := _grabbed_body.linear_velocity + _grabbed_body.angular_velocity.cross(offset_from_com)
	var displacement := target_pos - grab_world_pos

	var brace_mult := drag_brace_multiplier if is_bracing else 1.0
	var raw_force := displacement * (mouse_drag_stiffness * brace_mult) - point_vel * mouse_drag_damping
	var max_f := mouse_drag_max_force * brace_mult
	var clamped_force := raw_force.limit_length(max_f)

	_grabbed_body.apply_force(clamped_force, offset_from_com)

	# Newton's third law recoil on your stubby body — bracing anchors you!
	var recoil_ratio := 0.14 if is_bracing else 0.32
	torso.apply_central_force(-clamped_force * recoil_ratio)

	_drag_tension = clampf(clamped_force.length() / maxf(max_f, 1.0), 0.0, 1.0)
	_update_tether_visual(grab_world_pos, target_pos, _drag_tension)


func _update_tether_visual(start_pos: Vector3, end_pos: Vector3, tension: float) -> void:
	grab_target_marker.global_position = end_pos
	var diff := end_pos - start_pos
	var dist := diff.length()
	if dist < 0.05:
		grab_tether.visible = false
		return

	grab_tether.visible = true
	grab_tether.global_position = start_pos.lerp(end_pos, 0.5)
	var up_dir := diff.normalized()
	var ref_axis := Vector3.RIGHT if absf(up_dir.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x_axis := ref_axis.cross(up_dir).normalized()
	var z_axis := x_axis.cross(up_dir).normalized()
	grab_tether.global_basis = Basis(x_axis, up_dir, z_axis).scaled(Vector3(1.0, dist, 1.0))

	# Shift color from bright gold -> intense orange-red as drag tension climbs.
	_tether_mat.albedo_color = Color(1.0, lerpf(0.88, 0.2, tension), lerpf(0.22, 0.12, tension), 1.0)


func _perform_leg_heave(cam_basis: Basis, is_bracing: bool) -> void:
	_heave_timer = heave_cooldown
	var forward_dir := -cam_basis.z
	var anchor_boost := 1.25 if is_bracing else 1.0

	var to_torso_shin := (torso.global_position + Vector3.UP * 0.8 - broken_shin.global_position).normalized()
	var to_torso_foot := (torso.global_position + Vector3.UP * 1.0 - giant_foot.global_position).normalized()

	giant_thigh.apply_central_impulse((Vector3.UP * 0.65 + forward_dir * 0.35) * heave_up_impulse * 0.45 * anchor_boost)
	broken_shin.apply_central_impulse((Vector3.UP * heave_up_impulse + to_torso_shin * heave_pull_impulse) * 0.65 * anchor_boost)
	giant_foot.apply_central_impulse((Vector3.UP * heave_up_impulse * 0.85 + to_torso_foot * heave_pull_impulse * 0.75) * 0.55 * anchor_boost)

	if not is_bracing:
		torso.apply_central_impulse(-forward_dir * 6.5 + Vector3.DOWN * 3.0)


func _is_torso_grounded() -> bool:
	var space_state := get_world_3d().direct_space_state
	var origin := torso.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 0.78, 5)
	var hit := space_state.intersect_ray(query)
	return not hit.is_empty()


func _find_nearby_wheelbarrow() -> Node3D:
	if _active_wheelbarrow != null:
		return null
	for wb in get_tree().get_nodes_in_group("wheelbarrow_tools"):
		if wb.has_method("is_player_in_dock_range"):
			if wb.is_player_in_dock_range(torso.global_position) or wb.is_player_in_dock_range(broken_shin.global_position):
				return wb
	return null


func dock_into_wheelbarrow(wb: Node3D) -> void:
	if _active_wheelbarrow != null or wb == null:
		return
	if wb.dock_player(self):
		_release_leg_grab()
		_active_wheelbarrow = wb
		_alert_text = "WHEELBARROW LOADED! +95% SPEED & [SPACE] TURBO SURGE!"
		_alert_timer = 2.6


func on_wheelbarrow_undocked(wb: Node3D, reason: String) -> void:
	if _active_wheelbarrow == wb:
		_active_wheelbarrow = null
	if not reason.is_empty():
		_alert_text = reason
		_alert_timer = 2.8


func _track_progress_and_tumbles(is_bracing: bool, wb_active: bool, near_wb: bool) -> void:
	var altitude := maxf(0.0, torso.global_position.y - _start_y)
	if altitude > _best_altitude:
		_best_altitude = altitude
	if altitude > _peak_since_tumble:
		_peak_since_tumble = altitude

	if _peak_since_tumble - altitude >= fall_drop_for_tumble:
		_tumbles += 1
		_peak_since_tumble = altitude

	if torso.global_position.y < respawn_y_threshold:
		_tumbles += 1
		respawn()
		return

	var cd: float = float(_active_wheelbarrow.get("turbo_cooldown")) if wb_active else heave_cooldown
	var ready_ratio := 1.0 - (_heave_timer / maxf(cd, 0.01))
	stats_updated.emit(
		altitude,
		_best_altitude,
		_tumbles,
		ready_ratio,
		is_bracing,
		_grab_label,
		_drag_tension
	)

	var prompt := ""
	if wb_active:
		prompt = "WHEELBARROW POWER-UP!  +95% SPEED  |  -78% LEG WEIGHT  |  [SPACE] TURBO  |  [F] EXIT"
	elif near_wb:
		prompt = "PRESS [F] TO LOAD THIRD LEG INTO WHEELBARROW! (+95% SPEED + TURBO)"
	tool_hud_updated.emit(prompt, wb_active, _alert_text)


func respawn() -> void:
	_release_leg_grab()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0
	for body in _all_bodies():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.global_transform = _spawn_transforms[body]
	get_tree().call_group("resettable_tools", "reset_tool")
	_peak_since_tumble = 0.0
	_heave_timer = 0.0


func notify_summit_reached() -> void:
	if not _won:
		_won = true
		summit_reached.emit()


func get_focus_point() -> Vector3:
	return torso.global_position.lerp(broken_shin.global_position, 0.28) + Vector3(0.0, 0.65, 0.0)
