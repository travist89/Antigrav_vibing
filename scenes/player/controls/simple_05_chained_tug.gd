extends RefCounted

## F5: Chained Together (Walk & Reel)
## Ultra-simple 2-action climbing:
## - WASD: Walk freely uphill until your giant third leg drags/tugs behind you.
## - Hold LMB (anywhere): Anchor torso firmly & engage the golden winch tether
##   to hoist GiantThigh, BrokenShin, and GiantFoot up and forward over ledges.
## - RMB is never bound (global WoW camera rotate + Scroll zoom).

const CRAWL_FORCE: float = 78.0
const CRAWL_MAX_SPEED: float = 6.2
const AIR_CONTROL: float = 0.42
const UPRIGHT_STABILITY: float = 20.0
const ANCHOR_UPRIGHT_STABILITY: float = 24.0

const WALK_FRICTION: float = 0.48
const WALK_DAMP: float = 0.65
const IDLE_FRICTION: float = 1.15
const IDLE_DAMP: float = 1.85
const AIR_FRICTION: float = 0.25
const AIR_DAMP: float = 0.25
const ANCHOR_FRICTION: float = 3.5
const ANCHOR_DAMP: float = 8.0

const GRAVITY_VAL: float = 18.0
const THIGH_STIFFNESS: float = 135.0
const THIGH_DAMPING: float = 22.0
const THIGH_MAX_FORCE: float = 240.0

const SHIN_STIFFNESS: float = 205.0
const SHIN_DAMPING: float = 28.0
const SHIN_MAX_FORCE: float = 340.0

const FOOT_STIFFNESS: float = 165.0
const FOOT_DAMPING: float = 23.0
const FOOT_MAX_FORCE: float = 270.0

const HOP_COOLDOWN: float = 0.65
const WB_TURBO_COOLDOWN: float = 1.35
const COYOTE_TIME: float = 0.14
const HOP_TORSO_IMPULSE: float = 14.5
const HOP_THIGH_IMPULSE: float = 8.0
const HOP_FORWARD_IMPULSE: float = 4.5

var _reel_held: bool = false
var _hop_queued: bool = false
var _hop_cooldown: float = 0.0
var _coyote_timer: float = 0.0


static func get_display_name() -> String:
	return "F5: Chained Together (WASD + LMB Reel)"


static func get_controls_help() -> String:
	return (
		"WASD: Walk Uphill  |  Hold LMB: Anchor & Reel Leg Up\n"
		+ "RMB Drag: Rotate Camera  |  Scroll: Zoom\n"
		+ "SPACE: Hop  |  F: Wheelbarrow  |  R: Respawn"
	)


func activate(player: Node3D) -> void:
	_reel_held = false
	_hop_queued = false
	_hop_cooldown = 0.0
	_coyote_timer = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player != null:
		if player.camera_rig != null:
			player.camera_rig.set_orbit_enabled(false)
			player.camera_rig.set_free_look_mode(false)
		player.hide_tether()
		player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)


func deactivate(player: Node3D) -> void:
	_reel_held = false
	_hop_queued = false
	if player != null:
		player.hide_tether()
		player.set_torso_grip(0.75, 0.9)


func handle_input(_player: Node3D, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_reel_held = mb.pressed
	elif event.is_action_pressed("heave_leg", false):
		_hop_queued = true
	elif event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_SPACE:
			_hop_queued = true


func step_physics(player: Node3D, delta: float) -> Dictionary:
	# Safety sync if LMB was released over HUD UI.
	if _reel_held and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_reel_held = false

	if _hop_cooldown > 0.0:
		_hop_cooldown = maxf(0.0, _hop_cooldown - delta)

	var torso: RigidBody3D = player.torso
	var thigh: RigidBody3D = player.giant_thigh
	var shin: RigidBody3D = player.broken_shin
	var foot: RigidBody3D = player.giant_foot

	var cam_basis: Basis = Basis.IDENTITY
	if player.camera_rig != null:
		cam_basis = player.camera_rig.get_flat_basis()

	var torso_grounded: bool = player.is_torso_grounded()
	var leg_grounded: bool = player.is_leg_grounded()
	var wb_active: bool = player.is_wheelbarrow_active()

	if torso_grounded or leg_grounded:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	# 1. Read WASD relative to WoW camera yaw.
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir: Vector3 = cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	# Determine character facing direction so the reel places the leg behind heels.
	var facing_dir: Vector3 = Vector3(-torso.global_basis.z.x, 0.0, -torso.global_basis.z.z)
	if facing_dir.length_squared() > 0.001:
		facing_dir = facing_dir.normalized()
	else:
		facing_dir = -cam_basis.z

	var bar_title: String = "HOP READY"
	var bar_ratio: float = 1.0 - clampf(_hop_cooldown / HOP_COOLDOWN, 0.0, 1.0)
	var status_text: String = "WASD: Walk Uphill  |  Hold LMB: Reel Giant Leg"
	var is_bracing: bool = false

	# 2. Action A (Hold LMB): Anchor torso & engage golden Winch/Reel Tether.
	if _reel_held:
		is_bracing = true
		player.set_torso_grip(ANCHOR_FRICTION, ANCHOR_DAMP)
		if torso_grounded:
			torso.apply_central_force(Vector3.DOWN * 24.0)
		player.keep_torso_upright(ANCHOR_UPRIGHT_STABILITY)

		var reel_info: Dictionary = _apply_winch_reel(
			player, torso, thigh, shin, foot, facing_dir
		)
		var reel_progress: float = float(reel_info["progress"])
		var leg_tucked: bool = bool(reel_info["tucked"])
		bar_title = "WINCH REEL"
		bar_ratio = reel_progress
		if leg_tucked:
			status_text = "LEG REELED UP! Release LMB & walk uphill!"
		else:
			status_text = "ANCHORED — Hauling Giant Leg over ledge!"
	else:
		# 3. Action B (WASD): Crisp, responsive uphill walking until leg tugs back.
		player.hide_tether()
		var is_moving: bool = move_dir.length_squared() > 0.01

		if not torso_grounded and not wb_active:
			player.set_torso_grip(AIR_FRICTION, AIR_DAMP)
		elif is_moving:
			player.set_torso_grip(WALK_FRICTION, WALK_DAMP)
		else:
			player.set_torso_grip(IDLE_FRICTION, IDLE_DAMP)

		if is_moving:
			var speed_mult: float = 1.9 if wb_active else 1.0
			var force_mult: float = 1.95 if wb_active else 1.0
			var control: float = 1.0 if (torso_grounded or wb_active) else AIR_CONTROL
			var horiz_vel: Vector3 = Vector3(torso.linear_velocity.x, 0.0, torso.linear_velocity.z)
			if horiz_vel.length() < CRAWL_MAX_SPEED * speed_mult:
				torso.apply_central_force(move_dir * CRAWL_FORCE * force_mult * control)
			if torso_grounded:
				torso.apply_central_force(Vector3.UP * (14.0 if wb_active else 11.0))
			player.steer_torso_yaw(move_dir, 7.5)

		player.keep_torso_upright(UPRIGHT_STABILITY)

		# Show chain drag status when the giant leg stretches far or drops below a ledge.
		var leg_offset: Vector3 = shin.global_position - torso.global_position
		var leg_dist: float = leg_offset.length()
		var leg_drop: float = torso.global_position.y - shin.global_position.y
		if wb_active:
			status_text = "WHEELBARROW DOCKED — [SPACE] TURBO SURGE!"
		elif leg_dist > 2.35 or leg_drop > 0.75:
			bar_title = "CHAIN TAUT"
			bar_ratio = clampf(maxf((leg_dist - 1.3) / 2.2, leg_drop / 2.0), 0.15, 1.0)
			status_text = "LEG TUGGING BACK! Hold LMB to Reel it up!"

	if wb_active:
		player.drive_wheelbarrow(move_dir, _reel_held)

	# 4. SPACE: Tiny hop (or Wheelbarrow turbo if docked).
	if _hop_queued:
		_hop_queued = false
		if _hop_cooldown <= 0.0:
			if wb_active:
				player.trigger_wheelbarrow_turbo(move_dir, cam_basis)
				_hop_cooldown = WB_TURBO_COOLDOWN
			elif _coyote_timer > 0.0:
				var hop_dir: Vector3 = move_dir if move_dir.length_squared() > 0.01 else facing_dir
				torso.apply_central_impulse(Vector3.UP * HOP_TORSO_IMPULSE + hop_dir * HOP_FORWARD_IMPULSE)
				thigh.apply_central_impulse(Vector3.UP * HOP_THIGH_IMPULSE + hop_dir * 2.5)
				_hop_cooldown = HOP_COOLDOWN
				_coyote_timer = 0.0

	return {
		"bar_title": bar_title,
		"bar_ratio": clampf(bar_ratio, 0.0, 1.0),
		"status_text": status_text,
		"is_bracing": is_bracing,
	}


func _apply_winch_reel(
	player: Node3D,
	torso: RigidBody3D,
	thigh: RigidBody3D,
	shin: RigidBody3D,
	foot: RigidBody3D,
	facing_dir: Vector3
) -> Dictionary:
	var torso_pos: Vector3 = torso.global_position
	var shin_pos: Vector3 = shin.global_position
	var foot_pos: Vector3 = foot.global_position
	var behind_dir: Vector3 = -facing_dir

	var shin_diff: Vector3 = shin_pos - torso_pos
	var horiz_dist: float = Vector2(shin_diff.x, shin_diff.z).length()
	var drop_below: float = maxf(0.0, torso_pos.y - minf(shin_pos.y, foot_pos.y))

	# Arc high above pyramid step lips when far or snagged below, then settle behind heels.
	var clearance_t: float = clampf(maxf((horiz_dist - 1.35) / 1.8, drop_below / 1.2), 0.0, 1.0)
	var lift_height: float = lerpf(0.18, 0.95, clearance_t)

	var thigh_target: Vector3 = torso_pos + behind_dir * 0.72 + Vector3.UP * (0.12 + clearance_t * 0.42)
	var shin_target: Vector3 = torso_pos + behind_dir * 1.42 + Vector3.UP * lift_height
	var foot_target: Vector3 = torso_pos + behind_dir * 2.05 + Vector3.UP * (lift_height + 0.12)

	# If shin or foot is trapped below torso level, bias upward before hauling forward.
	if shin_pos.y < torso_pos.y - 0.15:
		shin_target = shin_pos.lerp(shin_target, 0.55) + Vector3.UP * 0.85
	if foot_pos.y < torso_pos.y - 0.15:
		foot_target = foot_pos.lerp(foot_target, 0.5) + Vector3.UP * 0.95

	_pull_body_with_winch(thigh, thigh_target, THIGH_STIFFNESS, THIGH_DAMPING, THIGH_MAX_FORCE, 0.85)
	_pull_body_with_winch(shin, shin_target, SHIN_STIFFNESS, SHIN_DAMPING, SHIN_MAX_FORCE, 0.98)
	_pull_body_with_winch(foot, foot_target, FOOT_STIFFNESS, FOOT_DAMPING, FOOT_MAX_FORCE, 0.98)

	# Keep tether in rich glowing gold range (0.0 -> 0.42) so it shines clearly.
	var dist_to_heel: float = shin_pos.distance_to(torso_pos + behind_dir * 1.35)
	var tension: float = clampf((dist_to_heel - 0.4) / 2.6, 0.05, 0.42)
	player.update_tether(torso_pos, shin_pos, tension)

	var progress: float = 1.0 - clampf((dist_to_heel - 0.35) / 2.4, 0.0, 0.88)
	var tucked: bool = dist_to_heel < 0.95 and drop_below < 0.55
	return {
		"progress": progress,
		"tucked": tucked,
	}


func _pull_body_with_winch(
	body: RigidBody3D,
	target_pos: Vector3,
	stiffness: float,
	damping: float,
	max_force: float,
	grav_comp: float
) -> void:
	var disp: Vector3 = target_pos - body.global_position
	var grav_lift: Vector3 = Vector3.UP * (body.mass * GRAVITY_VAL * grav_comp)
	var force: Vector3 = disp * stiffness - body.linear_velocity * damping + grav_lift
	body.apply_central_force(force.limit_length(max_force))
