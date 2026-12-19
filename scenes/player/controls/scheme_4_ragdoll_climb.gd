extends RefCounted

## Scheme 4: Dual-Hand Climb + 3D Depth Drag (Human: Fall Flat Feel)
## LMB grabs the Giant Third Leg or Tools with mouse-wheel 3D depth control.
## RMB plants a physical Climbing Hand Anchor on pyramid stone to haul your torso up.
## Q / E smoothly orbits the camera so mouse hands never fight camera controls.

const CRAWL_FORCE: float = 68.0
const CRAWL_MAX_SPEED: float = 6.4
const WHEELBARROW_FORCE_MULT: float = 1.65
const WHEELBARROW_MAX_SPEED: float = 11.5
const AIR_CONTROL_FACTOR: float = 0.35

const LEG_STIFFNESS: float = 230.0
const LEG_DAMPING: float = 26.0
const LEG_MAX_FORCE: float = 420.0
const LEG_BRACE_MULT: float = 1.2
const LEG_FORGIVING_RADIUS: float = 2.5
const LEG_MAX_REACH: float = 5.4
const DEPTH_MIN: float = -2.0
const DEPTH_MAX: float = 4.5
const DEPTH_SCROLL_STEP: float = 0.45
const DEPTH_LIFT_BIAS: float = 0.28

const CLIMB_MAX_REACH: float = 4.2
const CLIMB_BREAK_DISTANCE: float = 5.8
const CLIMB_STIFFNESS: float = 140.0
const CLIMB_DAMPING: float = 22.0
const CLIMB_MAX_FORCE: float = 190.0

const HOP_COOLDOWN: float = 0.75
const TURBO_COOLDOWN: float = 1.2
const COYOTE_TIME_MAX: float = 0.16
const CAMERA_ORBIT_SPEED: float = 2.1

# Left-hand state (Giant Third Leg / Tool grab)
var _grabbed_body: RigidBody3D = null
var _grab_label: String = ""
var _grab_local_offset: Vector3 = Vector3.ZERO
var _depth_offset: float = 1.2
var _grab_tension: float = 0.0

# Right-hand state (Pyramid climbing anchor)
var _climb_active: bool = false
var _climb_anchor: Vector3 = Vector3.ZERO
var _climb_normal: Vector3 = Vector3.UP
var _climb_tension: float = 0.0

# Locomotion timers
var _hop_cooldown: float = 0.0
var _coyote_timer: float = 0.0


static func get_display_name() -> String:
	return "F4: Dual-Hand Climb + 3D Depth Drag"


static func get_controls_help() -> String:
	return (
		"LMB Hold + Scroll: Grab Leg/Tool & Push/Pull 3D Depth\n"
		+ "RMB Hold: Grab Pyramid Stone & Climb Torso Up\n"
		+ "WASD: Crisp March / Steer  |  SPACE: Hop / Turbo\n"
		+ "Q / E: Smooth Camera Orbit  |  SHIFT: Anchor Brace\n"
		+ "F: Wheelbarrow Dock  |  R: Reset to Base"
	)


func activate(player: Node3D) -> void:
	_release_leg_grab()
	_release_climb_hand()
	_hop_cooldown = 0.0
	_coyote_timer = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null and player.camera_rig != null:
		player.camera_rig.set_orbit_enabled(false)
		player.camera_rig.set_free_look_mode(false)
	if player != null:
		player.hide_tether()


func deactivate(player: Node3D) -> void:
	_release_leg_grab()
	_release_climb_hand()
	if player != null:
		player.set_torso_grip(0.75, 0.9)
		player.hide_tether()


func handle_input(player: Node3D, event: InputEvent) -> void:
	if player == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_try_start_leg_grab(player, mb.position)
			else:
				_release_leg_grab()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_try_start_climb_hand(player, mb.position)
			else:
				_release_climb_hand()
		elif mb.pressed and _grabbed_body != null:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_depth_offset = clampf(_depth_offset + DEPTH_SCROLL_STEP, DEPTH_MIN, DEPTH_MAX)
				var vp_up: Viewport = player.get_viewport()
				if vp_up != null:
					vp_up.set_input_as_handled()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_depth_offset = clampf(_depth_offset - DEPTH_SCROLL_STEP, DEPTH_MIN, DEPTH_MAX)
				var vp_down: Viewport = player.get_viewport()
				if vp_down != null:
					vp_down.set_input_as_handled()


func step_physics(player: Node3D, delta: float) -> Dictionary:
	if _hop_cooldown > 0.0:
		_hop_cooldown = maxf(0.0, _hop_cooldown - delta)

	var cam_rig: Node3D = player.camera_rig
	var cam_basis: Basis = cam_rig.get_flat_basis() if cam_rig != null else Basis.IDENTITY

	# Smooth Q / E camera orbit so LMB and RMB hands never fight camera movement.
	var orbit_axis: float = Input.get_axis("swing_left", "swing_right")
	if absf(orbit_axis) > 0.01 and cam_rig != null:
		cam_rig.add_yaw(-orbit_axis * CAMERA_ORBIT_SPEED * delta)
		cam_basis = cam_rig.get_flat_basis()

	var is_bracing: bool = Input.is_action_pressed("brace")
	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if torso_grounded or leg_grounded:
		_coyote_timer = COYOTE_TIME_MAX
	elif _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	# Anchor brace vs crisp movement grip
	if is_bracing:
		player.set_torso_grip(2.8, 6.0 if torso_grounded else 1.2)
	else:
		player.set_torso_grip(0.75, 0.9)

	# WASD crisp march & steering
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var raw_move: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	var move_dir: Vector3 = raw_move.normalized() if raw_move.length_squared() > 0.001 else Vector3.ZERO

	if move_dir.length_squared() > 0.01 and not is_bracing:
		var force_mult: float = WHEELBARROW_FORCE_MULT if wb_active else 1.0
		var max_speed: float = WHEELBARROW_MAX_SPEED if wb_active else CRAWL_MAX_SPEED
		var control: float = 1.0 if torso_grounded else (0.6 if wb_active else AIR_CONTROL_FACTOR)
		var horiz_vel: Vector3 = Vector3(player.torso.linear_velocity.x, 0.0, player.torso.linear_velocity.z)
		if horiz_vel.length() < max_speed:
			player.torso.apply_central_force(move_dir * CRAWL_FORCE * force_mult * control)
		if torso_grounded:
			player.torso.apply_central_force(Vector3.UP * (11.0 if wb_active else 9.0))
		player.steer_torso_yaw(move_dir, 7.5)

	if wb_active:
		player.drive_wheelbarrow(move_dir, is_bracing)

	# Keep torso upright (slightly softer while actively dangling from RMB climbing hand)
	var upright_strength: float = 11.5 if _climb_active else 17.5
	player.keep_torso_upright(upright_strength)

	# SPACE: Quick hop or Wheelbarrow Turbo Surge
	if Input.is_action_just_pressed("heave_leg") and _hop_cooldown <= 0.0:
		if wb_active:
			_hop_cooldown = TURBO_COOLDOWN
			player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
		elif _coyote_timer > 0.0 or _climb_active:
			_perform_quick_hop(player, move_dir, cam_basis)

	# Left Hand (LMB): Full 3D depth leg & tool grabber
	var lmb_active: bool = false
	if _grabbed_body != null:
		if is_instance_valid(_grabbed_body) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			lmb_active = _apply_leg_depth_drag(player, cam_basis, is_bracing)
		else:
			_release_leg_grab()

	# Right Hand (RMB): Physical pyramid stone climbing anchor
	var rmb_active: bool = false
	if _climb_active:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			rmb_active = _apply_climb_hand(player, is_bracing, not lmb_active)
		else:
			_release_climb_hand()

	if not lmb_active and not rmb_active:
		player.hide_tether()

	return _build_hud_state(lmb_active, rmb_active, is_bracing)


func _try_start_leg_grab(player: Node3D, screen_pos: Vector2) -> void:
	var cam: Camera3D = player.camera
	var world: World3D = player.get_world_3d()
	if cam == null or world == null:
		return

	var ray_origin: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(screen_pos)
	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state

	# Layers 2 (Player) | 4 (Tools) = 6
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * 48.0,
		6
	)
	var hit: Dictionary = space_state.intersect_ray(query)

	var leg_bodies: Array[RigidBody3D] = [
		player.giant_thigh,
		player.broken_shin,
		player.giant_foot
	]

	var chosen_body: RigidBody3D = null
	var chosen_world_point: Vector3 = Vector3.ZERO
	var chosen_label: String = ""

	if not hit.is_empty():
		var collider_obj: Object = hit.get("collider")
		if collider_obj is RigidBody3D:
			var hit_body: RigidBody3D = collider_obj
			var hit_pos: Vector3 = hit.get("position", hit_body.global_position)
			if hit_body in leg_bodies:
				chosen_body = hit_body
				chosen_world_point = hit_pos
				chosen_label = "THIRD LEG"
			elif hit_body.is_in_group("grabbable_tool"):
				chosen_body = hit_body
				chosen_world_point = hit_pos
				chosen_label = "TOOL"

	# Forgiving snap onto the giant third leg near the cursor ray
	if chosen_body == null:
		var best_dist: float = LEG_FORGIVING_RADIUS
		for body: RigidBody3D in leg_bodies:
			if body == null:
				continue
			var to_body: Vector3 = body.global_position - ray_origin
			var proj: float = maxf(0.0, to_body.dot(ray_dir))
			var closest_on_ray: Vector3 = ray_origin + ray_dir * proj
			var dist: float = closest_on_ray.distance_to(body.global_position)
			if dist < best_dist:
				best_dist = dist
				chosen_body = body
				chosen_world_point = body.global_position
				chosen_label = "THIRD LEG"

	if chosen_body != null:
		_grabbed_body = chosen_body
		_grab_label = chosen_label
		_grab_local_offset = chosen_body.to_local(chosen_world_point)
		var cam_forward: Vector3 = (-cam.global_basis.z).normalized()
		var initial_depth: float = (chosen_world_point - player.torso.global_position).dot(cam_forward)
		_depth_offset = clampf(initial_depth, DEPTH_MIN, DEPTH_MAX)
		_grab_tension = 0.0


func _release_leg_grab() -> void:
	_grabbed_body = null
	_grab_label = ""
	_grab_local_offset = Vector3.ZERO
	_grab_tension = 0.0


func _apply_leg_depth_drag(player: Node3D, cam_basis: Basis, is_bracing: bool) -> bool:
	var cam: Camera3D = player.camera
	var vp: Viewport = player.get_viewport()
	if cam == null or vp == null or _grabbed_body == null:
		return false

	var mouse_pos: Vector2 = vp.get_mouse_position()
	var ray_origin: Vector3 = cam.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(mouse_pos)

	var cam_forward: Vector3 = (-cam.global_basis.z).normalized()
	var plane_anchor: Vector3 = player.torso.global_position + cam_forward * _depth_offset
	var drag_plane: Plane = Plane(cam_forward, plane_anchor)
	var plane_hit: Variant = drag_plane.intersects_ray(ray_origin, ray_dir)
	if plane_hit == null:
		return false

	var target_pos: Vector3 = plane_hit
	# Uphill terrace lift bias when pushing depth forward so the leg clears pyramid steps cleanly.
	var forward_push: float = maxf(0.0, _depth_offset - 0.35)
	target_pos += Vector3.UP * (forward_push * DEPTH_LIFT_BIAS)
	var lift_above_torso: float = maxf(0.0, target_pos.y - player.torso.global_position.y)
	target_pos += (-cam_basis.z) * (lift_above_torso * 0.22)

	var torso_to_target: Vector3 = target_pos - player.torso.global_position
	if torso_to_target.length() > LEG_MAX_REACH:
		target_pos = player.torso.global_position + torso_to_target.normalized() * LEG_MAX_REACH

	var grab_world_pos: Vector3 = _grabbed_body.to_global(_grab_local_offset)
	var offset_from_com: Vector3 = grab_world_pos - _grabbed_body.global_position
	var point_vel: Vector3 = _grabbed_body.linear_velocity + _grabbed_body.angular_velocity.cross(offset_from_com)
	var displacement: Vector3 = target_pos - grab_world_pos

	var brace_mult: float = LEG_BRACE_MULT if is_bracing else 1.0
	var raw_force: Vector3 = displacement * (LEG_STIFFNESS * brace_mult) - point_vel * LEG_DAMPING
	var max_f: float = LEG_MAX_FORCE * brace_mult
	var clamped_force: Vector3 = raw_force.limit_length(max_f)

	_grabbed_body.apply_force(clamped_force, offset_from_com)

	# Equal-and-opposite recoil on torso (strongly resisted when anchored with SHIFT or climbing hand)
	var recoil_ratio: float = 0.12 if (is_bracing or _climb_active) else 0.26
	player.torso.apply_central_force(-clamped_force * recoil_ratio)

	_grab_tension = clampf(clamped_force.length() / maxf(max_f, 1.0), 0.0, 1.0)
	player.update_tether(grab_world_pos, target_pos, _grab_tension)
	return true


func _try_start_climb_hand(player: Node3D, screen_pos: Vector2) -> void:
	var cam: Camera3D = player.camera
	var world: World3D = player.get_world_3d()
	if cam == null or world == null:
		return

	var ray_origin: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_dir: Vector3 = cam.project_ray_normal(screen_pos)
	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var torso_pos: Vector3 = player.torso.global_position

	# Primary raycast against World layer 1
	var primary_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * 48.0,
		1
	)
	var hit: Dictionary = space_state.intersect_ray(primary_query)

	if not hit.is_empty():
		var hit_pos: Vector3 = hit.get("position", Vector3.ZERO)
		var hit_norm: Vector3 = hit.get("normal", Vector3.UP)
		if hit_pos.distance_to(torso_pos) <= CLIMB_MAX_REACH:
			_climb_active = true
			_climb_anchor = hit_pos
			_climb_normal = hit_norm
			_climb_tension = 0.0
			return

	# Forgiving ledge snap: probe from torso toward the cursor ray / pyramid surface ahead
	var cam_forward: Vector3 = (-cam.global_basis.z).normalized()
	var probe_dir: Vector3 = ray_dir
	if not hit.is_empty():
		var far_hit: Vector3 = hit.get("position", torso_pos + cam_forward)
		probe_dir = (far_hit - torso_pos).normalized()
	else:
		# Player clicked slightly above a pyramid lip; find closest point on ray to torso and aim slightly down
		var t: float = maxf(0.5, (torso_pos - ray_origin).dot(ray_dir))
		var ray_point: Vector3 = ray_origin + ray_dir * t
		var delta_probe: Vector3 = (ray_point + cam_forward * 1.1 + Vector3.DOWN * 0.45) - torso_pos
		probe_dir = delta_probe.normalized() if delta_probe.length_squared() > 0.001 else cam_forward

	var probe_offsets: Array[Vector3] = [
		Vector3.ZERO,
		Vector3.UP * 0.45,
		Vector3.DOWN * 0.45,
		cam_forward * 0.5 + Vector3.DOWN * 0.35
	]

	var best_pos: Vector3 = Vector3.ZERO
	var best_norm: Vector3 = Vector3.UP
	var best_dist: float = CLIMB_MAX_REACH + 0.05
	var found_snap: bool = false

	for offset: Vector3 in probe_offsets:
		var start_p: Vector3 = torso_pos + Vector3.UP * 0.25
		var target_dir: Vector3 = (probe_dir * 3.2 + offset).normalized()
		var snap_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			start_p,
			start_p + target_dir * CLIMB_MAX_REACH,
			1
		)
		var snap_hit: Dictionary = space_state.intersect_ray(snap_query)
		if not snap_hit.is_empty():
			var s_pos: Vector3 = snap_hit.get("position", Vector3.ZERO)
			var s_dist: float = s_pos.distance_to(torso_pos)
			if s_dist < best_dist:
				best_dist = s_dist
				best_pos = s_pos
				best_norm = snap_hit.get("normal", Vector3.UP)
				found_snap = true

	if found_snap:
		_climb_active = true
		_climb_anchor = best_pos
		_climb_normal = best_norm
		_climb_tension = 0.0


func _release_climb_hand() -> void:
	_climb_active = false
	_climb_anchor = Vector3.ZERO
	_climb_normal = Vector3.UP
	_climb_tension = 0.0


func _apply_climb_hand(player: Node3D, is_bracing: bool, draw_tether: bool) -> bool:
	var torso_pos: Vector3 = player.torso.global_position
	var dist_to_anchor: float = torso_pos.distance_to(_climb_anchor)

	# Grip rips free if a heavy tumble yanks you far out of reach
	if dist_to_anchor > CLIMB_BREAK_DISTANCE:
		_release_climb_hand()
		return false

	# Aim slightly above the planted stone lip so pulling hauls you cleanly onto terraces
	var lip_lift: Vector3 = Vector3.UP * 0.36 + _climb_normal * 0.14
	var pull_target: Vector3 = _climb_anchor + lip_lift
	var displacement: Vector3 = pull_target - torso_pos

	var raw_force: Vector3 = displacement * CLIMB_STIFFNESS - player.torso.linear_velocity * CLIMB_DAMPING
	var max_f: float = CLIMB_MAX_FORCE * (1.1 if is_bracing else 1.0)
	var climb_force: Vector3 = raw_force.limit_length(max_f)
	player.torso.apply_central_force(climb_force)

	var flat_to_anchor: Vector3 = Vector3(_climb_anchor.x - torso_pos.x, 0.0, _climb_anchor.z - torso_pos.z)
	if flat_to_anchor.length_squared() > 0.02:
		player.steer_torso_yaw(flat_to_anchor.normalized(), 5.5)

	_climb_tension = clampf(climb_force.length() / maxf(max_f, 1.0), 0.0, 1.0)
	if draw_tether:
		player.update_tether(torso_pos + Vector3.UP * 0.15, _climb_anchor, _climb_tension)
	return true


func _perform_quick_hop(player: Node3D, move_dir: Vector3, cam_basis: Basis) -> void:
	_hop_cooldown = HOP_COOLDOWN
	var hop_dir: Vector3 = move_dir if move_dir.length_squared() > 0.01 else (-cam_basis.z).normalized()
	player.torso.apply_central_impulse(Vector3.UP * 22.0 + hop_dir * 12.0)
	player.giant_thigh.apply_central_impulse(Vector3.UP * 14.0 + hop_dir * 8.0)
	player.broken_shin.apply_central_impulse(Vector3.UP * 12.0 + hop_dir * 5.0)


func _build_hud_state(lmb_active: bool, rmb_active: bool, is_bracing: bool) -> Dictionary:
	if lmb_active and rmb_active:
		return {
			"bar_title": "DUAL-HAND CLIMB",
			"bar_ratio": maxf(_grab_tension, _climb_tension),
			"status_text": "LMB: %s (%+.1fm) + RMB: STONE GRIP" % [_grab_label, _depth_offset],
			"is_bracing": is_bracing
		}
	if lmb_active:
		return {
			"bar_title": "3D DEPTH DRAG",
			"bar_ratio": _grab_tension,
			"status_text": "LMB: %s  |  Depth: %+.1fm (Scroll)" % [_grab_label, _depth_offset],
			"is_bracing": is_bracing
		}
	if rmb_active:
		return {
			"bar_title": "CLIMB HAND GRIP",
			"bar_ratio": _climb_tension,
			"status_text": "RMB: CLIMBING PYRAMID STONE",
			"is_bracing": is_bracing
		}
	return {
		"bar_title": "HOP READY",
		"bar_ratio": 1.0 - clampf(_hop_cooldown / HOP_COOLDOWN, 0.0, 1.0),
		"status_text": "LMB: Leg (+Scroll Depth) | RMB: Climb Stone",
		"is_bracing": is_bracing
	}
