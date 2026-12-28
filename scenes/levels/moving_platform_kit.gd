extends RefCounted

## Reusable Jolt Physics 3D Platformer Kit (Godot 4.6.1-stable).
## Implements 10 modular moving platform & dynamic obstacle archetypes:
##   1. Elevator       - Smooth vertical lift with bottom/top ease pauses
##   2. Shuttle        - Smooth lateral/axis shuttle with end pauses
##   3. Orbiter        - Vertical Ferris-wheel or horizontal carousel of level decks
##   4. NPC Carrier    - Patrolling themed NPC carrying a rideable deck with bob & facing flip
##   5. Seesaw         - Weight-reactive hinged plank (Young light, Adult/ED heavy)
##   6. Crumbling Tile - Shudders & flashes urgent red on landing, drops away, reforms cleanly
##   7. Pendulum       - Overhead swinging hazard with horizontal knockback + hazard damage
##   8. Roller         - Spinning horizontal cylinder imparting tangential push
##   9. Phase Block    - Global-time synced rhythm beat blocks (Group A / Group B)
##  10. Spring Pad     - Controllable bounce pad launching torso + active 3rd-leg bodies
##
## Every spawned Node3D implements:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool


static func carry_rider(
	player: Node3D,
	prev_deck_center: Vector3,
	deck_half_size: Vector3,
	delta_pos: Vector3,
	delta_yaw: float = 0.0,
	delta_sec: float = 0.016667
) -> bool:
	return PlatformNodeBase.carry_rider(player, prev_deck_center, deck_half_size, delta_pos, delta_yaw, delta_sec)


# ==============================================================================
# Shared Base Class & Jolt-Safe Rider Carry / Envelope Helpers
# ==============================================================================

class PlatformNodeBase extends Node3D:
	var _player: Node3D = null

	func set_player(p: Node3D) -> void:
		_player = p

	func reset_platform() -> void:
		pass

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	static func _get_torso(player: Node3D) -> RigidBody3D:
		if not is_instance_valid(player):
			return null
		var t: Variant = player.get("torso")
		if t is RigidBody3D and is_instance_valid(t):
			return t as RigidBody3D
		return null

	static func _get_active_bodies(player: Node3D) -> Array[RigidBody3D]:
		var out: Array[RigidBody3D] = []
		if not is_instance_valid(player):
			return out
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze:
					out.append(rb)
		return out

	static func _is_climbing(player: Node3D) -> bool:
		if not is_instance_valid(player):
			return false
		if player.has_method("get_player_state"):
			return int(player.get_player_state()) == 0
		return true

	static func _get_weight_multiplier(player: Node3D) -> float:
		if not is_instance_valid(player):
			return 1.0
		if player.has_method("get_age_stage") and int(player.get_age_stage()) == 0:
			return 1.0
		var leg_scale: float = 1.0
		if player.has_method("get_third_leg_scale"):
			leg_scale = float(player.get_third_leg_scale())
		return maxf(0.35, 1.0 + (leg_scale - 1.0) * 0.85)

	static func carry_rider(
		player: Node3D,
		prev_deck_center: Vector3,
		deck_half_size: Vector3,
		delta_pos: Vector3,
		delta_yaw: float = 0.0,
		delta_sec: float = 0.016667
	) -> bool:
		if not _is_climbing(player):
			return false
		if not delta_pos.is_finite() or not is_finite(delta_yaw):
			return false
		var torso := _get_torso(player)
		if torso == null:
			return false
		var tp := torso.global_position
		if not tp.is_finite() or not prev_deck_center.is_finite():
			return false
		if absf(tp.x - prev_deck_center.x) > deck_half_size.x + 0.72:
			return false
		if absf(tp.z - prev_deck_center.z) > deck_half_size.z + 0.72:
			return false
		var deck_top_y := prev_deck_center.y + deck_half_size.y
		var dy := tp.y - deck_top_y
		if dy < -0.45 or dy > 2.35:
			return false
		if torso.linear_velocity.y > 4.0:
			return false

		var plat_vel := Vector3(delta_pos.x, maxf(0.0, delta_pos.y), delta_pos.z) / maxf(delta_sec, 0.001)
		if player.has_method("set_platform_carry"):
			player.call("set_platform_carry", plat_vel)

		if delta_pos.length_squared() < 1e-10 and absf(delta_yaw) < 1e-6:
			return true

		# NEVER push the player downward into a deck: only apply upward/lateral carry cleanly!
		var carry_delta := Vector3(delta_pos.x, maxf(0.0, delta_pos.y), delta_pos.z)
		var next_deck_top_y := prev_deck_center.y + carry_delta.y + deck_half_size.y
		var carrying_upward := delta_pos.y >= 0.0
		var bodies := _get_active_bodies(player)
		for rb in bodies:
			rb.sleeping = false
			var cur_xf := rb.global_transform
			var rel := cur_xf.origin - prev_deck_center
			if absf(delta_yaw) > 1e-5:
				rel = rel.rotated(Vector3.UP, delta_yaw)
			var next_pos := prev_deck_center + rel + carry_delta
			# Prevent rising elevators/platforms from swallowing torso or lower limbs into the deck!
			if carrying_upward:
				if rb == torso and next_pos.y < next_deck_top_y + 0.655:
					next_pos.y = next_deck_top_y + 0.655
				elif rb != torso and next_pos.y < next_deck_top_y + 0.32 and cur_xf.origin.y >= deck_top_y - 0.15:
					next_pos.y = next_deck_top_y + 0.32
			if next_pos.is_finite():
				var next_xf := Transform3D(cur_xf.basis, next_pos)
				PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, next_xf)
				rb.global_transform = next_xf
		return true

	static func _is_point_on_deck_envelope(
		world_pos: Vector3,
		deck_center: Vector3,
		deck_half_size: Vector3
	) -> bool:
		if not world_pos.is_finite() or not deck_center.is_finite():
			return false
		if absf(world_pos.x - deck_center.x) > deck_half_size.x + 1.6:
			return false
		if absf(world_pos.z - deck_center.z) > deck_half_size.z + 1.6:
			return false
		var deck_top_y := deck_center.y + deck_half_size.y
		var dy := world_pos.y - deck_top_y
		return dy >= -3.5 and dy <= 14.0

	static func _make_deck_body(
		deck_size: Vector3,
		_friction: float = 0.0,
		bounce: float = 0.0
	) -> AnimatableBody3D:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		body.collision_layer = 1
		body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		# Keep deck friction at 0.0 so Jolt never drags/fights our exact 1:1 carry_rider lock;
		# player movement controllers handle all horizontal braking & walking cleanly!
		pmat.friction = 0.0
		pmat.bounce = bounce
		body.physics_material_override = pmat

		var col := CollisionShape3D.new()
		col.name = "DeckCollider"
		var orig_h := maxf(0.15, deck_size.y)
		var thick_h := maxf(0.85, orig_h)
		var box := BoxShape3D.new()
		box.size = Vector3(
			maxf(0.25, deck_size.x),
			thick_h,
			maxf(0.25, deck_size.z)
		)
		col.shape = box
		# Shift thickened collider downward so the rideable top surface stays exact while preventing fast-fall tunneling!
		col.position.y = (orig_h - thick_h) * 0.5
		body.add_child(col)
		return body

	static func _make_fallback_box(deck_size: Vector3, col: Color) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.name = "FallbackDeckVisual"
		var bm := BoxMesh.new()
		bm.size = deck_size
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.roughness = 0.72
		mat.metallic = 0.14
		mi.material_override = mat
		return mi

	static func _eased_ping_pong(t: float, move_duration: float, pause_sec: float) -> float:
		var md := maxf(0.15, move_duration)
		var ps := maxf(0.0, pause_sec)
		var period := 2.0 * (md + ps)
		var lt := fposmod(t, period)
		if lt < ps:
			return 0.0
		if lt < ps + md:
			var u := (lt - ps) / md
			return u * u * (3.0 - 2.0 * u)
		if lt < 2.0 * ps + md:
			return 1.0
		var v := (lt - (2.0 * ps + md)) / md
		return 1.0 - (v * v * (3.0 - 2.0 * v))

	static func _collect_meshes(root: Node) -> Array[MeshInstance3D]:
		var out: Array[MeshInstance3D] = []
		if not is_instance_valid(root):
			return out
		var stack: Array[Node] = [root]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D:
				out.append(cur as MeshInstance3D)
			for ch in cur.get_children():
				stack.append(ch)
		return out


# ==============================================================================
# 1. ELEVATOR (Vertical Lift with Smooth Bottom/Top Ease Pauses)
# ==============================================================================

class ElevatorPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _travel_height: float = 6.0
	var _deck_size: Vector3 = Vector3(4.0, 0.5, 4.0)
	var _move_duration: float = 2.6
	var _pause_sec: float = 0.65
	var _phase: float = 0.0
	var _time: float = 0.0
	var _body: AnimatableBody3D = null

	func setup(
		origin: Vector3,
		travel_height: float,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_travel_height = travel_height
		_deck_size = deck_size
		var speed := maxf(0.35, float(cfg.get("speed", 2.3)))
		_move_duration = float(cfg.get("move_duration", maxf(0.85, absf(travel_height) / speed)))
		_pause_sec = maxf(0.0, float(cfg.get("pause_sec", 0.65)))
		_phase = float(cfg.get("phase", 0.0))
		var friction := float(cfg.get("friction", 0.90))

		_body = _make_deck_body(deck_size, friction, 0.04)
		_body.name = "ElevatorDeck"
		add_child(_body)
		if is_instance_valid(visual):
			_body.add_child(visual)
		else:
			_body.add_child(_make_fallback_box(deck_size, Color(0.54, 0.60, 0.68)))

		reset_platform()

	func reset_platform() -> void:
		_time = 0.0
		if is_instance_valid(_body):
			var frac := _eased_ping_pong(_phase, _move_duration, _pause_sec)
			var p := _origin + Vector3(0.0, _travel_height * frac, 0.0)
			if is_inside_tree():
				_body.global_position = p
			else:
				_body.position = p

	func is_point_safe(world_pos: Vector3) -> bool:
		if not is_instance_valid(_body):
			return false
		var center := _body.global_position if _body.is_inside_tree() else _body.position
		return _is_point_on_deck_envelope(world_pos, center, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		var prev_pos := _body.global_position
		_time += delta
		var frac := _eased_ping_pong(_time + _phase, _move_duration, _pause_sec)
		var next_pos := _origin + Vector3(0.0, _travel_height * frac, 0.0)
		_body.global_position = next_pos
		carry_rider(_player, prev_pos, _deck_size * 0.5, next_pos - prev_pos, 0.0, delta)


static func spawn_elevator(
	parent: Node3D,
	origin: Vector3,
	travel_height: float,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := ElevatorPlatform.new()
	node.name = str(cfg.get("name", "MovingElevator"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, travel_height, deck_size, visual, cfg)
	return node


# ==============================================================================
# 2. SHUTTLE (Smooth Left/Right or Custom-Axis Shuttle with End Pauses)
# ==============================================================================

class ShuttlePlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _axis: Vector3 = Vector3.RIGHT
	var _amplitude: float = 5.0
	var _deck_size: Vector3 = Vector3(4.0, 0.5, 4.0)
	var _move_duration: float = 2.4
	var _pause_sec: float = 0.45
	var _phase: float = 0.0
	var _time: float = 0.0
	var _body: AnimatableBody3D = null

	func setup(
		origin: Vector3,
		amplitude_x: float,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_amplitude = amplitude_x
		_deck_size = deck_size
		var raw_axis: Variant = cfg.get("axis", Vector3.RIGHT)
		if raw_axis is Vector3 and (raw_axis as Vector3).length_squared() > 0.0001:
			_axis = (raw_axis as Vector3).normalized()
		else:
			_axis = Vector3.RIGHT
		var speed := maxf(0.35, float(cfg.get("speed", 2.2)))
		_move_duration = float(cfg.get("move_duration", maxf(0.75, (2.0 * absf(amplitude_x)) / speed)))
		_pause_sec = maxf(0.0, float(cfg.get("pause_sec", 0.45)))
		_phase = float(cfg.get("phase", 0.0))
		var friction := float(cfg.get("friction", 0.90))

		_body = _make_deck_body(deck_size, friction, 0.04)
		_body.name = "ShuttleDeck"
		add_child(_body)
		if is_instance_valid(visual):
			_body.add_child(visual)
		else:
			_body.add_child(_make_fallback_box(deck_size, Color(0.62, 0.54, 0.44)))

		reset_platform()

	func _compute_pos(t: float) -> Vector3:
		var frac := _eased_ping_pong(t, _move_duration, _pause_sec)
		var signed_offset := (frac * 2.0 - 1.0) * _amplitude
		return _origin + _axis * signed_offset

	func reset_platform() -> void:
		_time = 0.0
		if is_instance_valid(_body):
			var p := _compute_pos(_phase)
			if is_inside_tree():
				_body.global_position = p
			else:
				_body.position = p

	func is_point_safe(world_pos: Vector3) -> bool:
		if not is_instance_valid(_body):
			return false
		var center := _body.global_position if _body.is_inside_tree() else _body.position
		return _is_point_on_deck_envelope(world_pos, center, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		var prev_pos := _body.global_position
		_time += delta
		var next_pos := _compute_pos(_time + _phase)
		_body.global_position = next_pos
		carry_rider(_player, prev_pos, _deck_size * 0.5, next_pos - prev_pos, 0.0, delta)


static func spawn_shuttle(
	parent: Node3D,
	origin: Vector3,
	amplitude_x: float,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := ShuttlePlatform.new()
	node.name = str(cfg.get("name", "MovingShuttle"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, amplitude_x, deck_size, visual, cfg)
	return node


# ==============================================================================
# 3. ORBITER (Vertical Ferris Wheel or Horizontal Carousel of Level Decks)
# ==============================================================================

class OrbiterPlatform extends PlatformNodeBase:
	var _center: Vector3 = Vector3.ZERO
	var _orbit_radius: float = 5.0
	var _deck_count: int = 4
	var _deck_size: Vector3 = Vector3(3.6, 0.5, 3.6)
	var _vertical_wheel: bool = true
	var _wheel_plane_yz: bool = false
	var _speed: float = 0.75
	var _phase: float = 0.0
	var _individual_spin_speed: float = 0.0
	var _angle: float = 0.0
	var _decks: Array[AnimatableBody3D] = []

	func setup(
		center: Vector3,
		orbit_radius: float,
		deck_count: int,
		deck_size: Vector3,
		visual_builder: Callable,
		cfg: Dictionary
	) -> void:
		_center = center
		_orbit_radius = maxf(0.8, orbit_radius)
		_deck_count = clampi(deck_count, 2, 6)
		_deck_size = deck_size
		_vertical_wheel = bool(cfg.get("vertical_wheel", true))
		_wheel_plane_yz = bool(cfg.get("wheel_plane_yz", false))
		_speed = float(cfg.get("speed", 0.75))
		_phase = float(cfg.get("phase", 0.0))
		_individual_spin_speed = float(cfg.get("individual_spin_speed", 0.0))
		var friction := float(cfg.get("friction", 0.90))

		for i in range(_deck_count):
			var deck := _make_deck_body(deck_size, friction, 0.04)
			deck.name = "OrbiterDeck_%d" % i
			add_child(deck)
			var vis: Node3D = null
			if visual_builder.is_valid():
				var arg_count := visual_builder.get_argument_count()
				var built: Variant = visual_builder.call() if arg_count == 0 else visual_builder.call(i)
				if built is Node3D and is_instance_valid(built):
					vis = built as Node3D
			if vis != null:
				deck.add_child(vis)
			else:
				deck.add_child(_make_fallback_box(deck_size, Color(0.48, 0.58, 0.72)))
			_decks.append(deck)

		reset_platform()

	func _deck_pos_for(idx: int, base_angle: float) -> Vector3:
		var a := base_angle + (TAU * float(idx) / float(_deck_count))
		if _vertical_wheel:
			if _wheel_plane_yz:
				return _center + Vector3(0.0, sin(a) * _orbit_radius, cos(a) * _orbit_radius)
			return _center + Vector3(cos(a) * _orbit_radius, sin(a) * _orbit_radius, 0.0)
		return _center + Vector3(cos(a) * _orbit_radius, 0.0, sin(a) * _orbit_radius)

	func reset_platform() -> void:
		_angle = _phase
		for i in range(_decks.size()):
			var deck := _decks[i]
			if not is_instance_valid(deck):
				continue
			var p := _deck_pos_for(i, _angle)
			if is_inside_tree():
				deck.global_position = p
			else:
				deck.position = p
			deck.rotation = Vector3.ZERO

	func is_point_safe(world_pos: Vector3) -> bool:
		var half := _deck_size * 0.5
		for deck in _decks:
			if not is_instance_valid(deck):
				continue
			var center := deck.global_position if deck.is_inside_tree() else deck.position
			if _is_point_on_deck_envelope(world_pos, center, half):
				return true
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_angle += _speed * delta
		var delta_yaw := _individual_spin_speed * delta
		var half := _deck_size * 0.5
		for i in range(_decks.size()):
			var deck := _decks[i]
			if not is_instance_valid(deck):
				continue
			var prev_pos := deck.global_position
			var next_pos := _deck_pos_for(i, _angle)
			var next_yaw := (deck.rotation.y + delta_yaw) if absf(delta_yaw) > 1e-6 else 0.0
			deck.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, next_yaw, 0.0)), next_pos)
			carry_rider(_player, prev_pos, half, next_pos - prev_pos, delta_yaw, delta)


static func spawn_orbiter(
	parent: Node3D,
	center: Vector3,
	orbit_radius: float,
	deck_count: int,
	deck_size: Vector3,
	visual_builder: Callable,
	cfg: Dictionary = {}
) -> Node3D:
	var node := OrbiterPlatform.new()
	node.name = str(cfg.get("name", "MovingOrbiter"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(center, orbit_radius, deck_count, deck_size, visual_builder, cfg)
	return node


# ==============================================================================
# 4. NPC CARRIER (Themed Patrolling Carrier with Subtle Bobbing & Facing Flip)
# ==============================================================================

class NpcCarrierPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _axis: Vector3 = Vector3.RIGHT
	var _patrol_span: float = 5.0
	var _deck_size: Vector3 = Vector3(4.0, 0.5, 4.0)
	var _move_duration: float = 2.8
	var _pause_sec: float = 0.35
	var _bob_height: float = 0.18
	var _bob_freq: float = 5.5
	var _phase: float = 0.0
	var _flip_facing: bool = true
	var _time: float = 0.0
	var _facing_yaw: float = 0.0
	var _body: AnimatableBody3D = null
	var _visual_pivot: Node3D = null

	func setup(
		origin: Vector3,
		patrol_span_x: float,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_patrol_span = patrol_span_x
		_deck_size = deck_size
		var raw_axis: Variant = cfg.get("axis", Vector3.RIGHT)
		if raw_axis is Vector3 and (raw_axis as Vector3).length_squared() > 0.0001:
			_axis = (raw_axis as Vector3).normalized()
		else:
			_axis = Vector3.RIGHT
		var speed := maxf(0.35, float(cfg.get("speed", 2.0)))
		_move_duration = float(cfg.get("move_duration", maxf(0.9, (2.0 * absf(patrol_span_x)) / speed)))
		_pause_sec = maxf(0.0, float(cfg.get("pause_sec", 0.35)))
		_bob_height = maxf(0.0, float(cfg.get("bob_height", 0.18)))
		_bob_freq = maxf(0.5, float(cfg.get("bob_freq", 5.5)))
		_phase = float(cfg.get("phase", 0.0))
		_flip_facing = bool(cfg.get("flip_facing", true))
		var friction := float(cfg.get("friction", 0.90))

		_body = _make_deck_body(deck_size, friction, 0.04)
		_body.name = "NpcCarrierDeck"
		add_child(_body)

		_visual_pivot = Node3D.new()
		_visual_pivot.name = "NpcVisualPivot"
		_body.add_child(_visual_pivot)
		if is_instance_valid(visual):
			_visual_pivot.add_child(visual)
		else:
			_visual_pivot.add_child(_make_fallback_box(deck_size, Color(0.68, 0.56, 0.42)))

		reset_platform()

	func _compute_state(t: float) -> Dictionary:
		var md := maxf(0.15, _move_duration)
		var ps := maxf(0.0, _pause_sec)
		var period := 2.0 * (md + ps)
		var lt := fposmod(t, period)
		var frac := _eased_ping_pong(t, md, ps)
		var moving := (lt >= ps and lt < ps + md) or (lt >= 2.0 * ps + md)
		var dir_sign := 1.0 if lt < (ps + md + ps * 0.5) else -1.0
		var bob := absf(sin(t * _bob_freq)) * _bob_height if moving else sin(t * 2.2) * (_bob_height * 0.25)
		var pos := _origin + _axis * ((frac * 2.0 - 1.0) * _patrol_span) + Vector3(0.0, bob, 0.0)
		return {
			"pos": pos,
			"dir_sign": dir_sign,
		}

	func reset_platform() -> void:
		_time = 0.0
		var st := _compute_state(_phase)
		var p: Vector3 = st["pos"]
		_facing_yaw = 0.0 if float(st["dir_sign"]) >= 0.0 else PI
		if is_instance_valid(_body):
			if is_inside_tree():
				_body.global_position = p
			else:
				_body.position = p
		if is_instance_valid(_visual_pivot):
			_visual_pivot.rotation.y = _facing_yaw if _flip_facing else 0.0

	func is_point_safe(world_pos: Vector3) -> bool:
		if not is_instance_valid(_body):
			return false
		var center := _body.global_position if _body.is_inside_tree() else _body.position
		return _is_point_on_deck_envelope(world_pos, center, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		var prev_pos := _body.global_position
		_time += delta
		var st := _compute_state(_time + _phase)
		var next_pos: Vector3 = st["pos"]
		_body.global_position = next_pos

		if _flip_facing and is_instance_valid(_visual_pivot):
			var target_yaw := 0.0 if float(st["dir_sign"]) >= 0.0 else PI
			_facing_yaw = lerp_angle(_facing_yaw, target_yaw, clampf(delta * 9.0, 0.0, 1.0))
			_visual_pivot.rotation.y = _facing_yaw

		carry_rider(_player, prev_pos, _deck_size * 0.5, next_pos - prev_pos, 0.0, delta)


static func spawn_npc_carrier(
	parent: Node3D,
	origin: Vector3,
	patrol_span_x: float,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := NpcCarrierPlatform.new()
	node.name = str(cfg.get("name", "NpcCarrier"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, patrol_span_x, deck_size, visual, cfg)
	return node


# ==============================================================================
# 5. SEESAW (Weight-Reactive Hinged Plank: Young Light, Adult/ED Heavy!)
# ==============================================================================

class SeesawPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _deck_size: Vector3 = Vector3(6.0, 0.45, 3.2)
	var _max_tilt_rad: float = deg_to_rad(24.0)
	var _pivot_around_x: bool = false
	var _stiffness: float = 3.8
	var _damping: float = 3.4
	var _torque_gain: float = 3.2
	var _tilt_rad: float = 0.0
	var _tilt_vel: float = 0.0
	var _body: AnimatableBody3D = null

	func setup(
		origin: Vector3,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_deck_size = deck_size
		_max_tilt_rad = deg_to_rad(clampf(float(cfg.get("max_tilt_deg", 24.0)), 4.0, 45.0))
		var axis_cfg: Variant = cfg.get("tilt_axis", "z")
		if axis_cfg is String:
			_pivot_around_x = (axis_cfg as String).to_lower() == "x"
		elif axis_cfg is Vector3:
			var av := axis_cfg as Vector3
			_pivot_around_x = absf(av.x) > absf(av.z)
		else:
			_pivot_around_x = false
		_stiffness = maxf(0.5, float(cfg.get("stiffness", 3.8)))
		_damping = maxf(0.5, float(cfg.get("damping", 3.4)))
		_torque_gain = maxf(0.5, float(cfg.get("torque_gain", 3.2)))
		var friction := float(cfg.get("friction", 0.92))

		_body = _make_deck_body(deck_size, friction, 0.03)
		_body.name = "SeesawPlank"
		add_child(_body)
		if is_instance_valid(visual):
			_body.add_child(visual)
		else:
			_body.add_child(_make_fallback_box(deck_size, Color(0.62, 0.44, 0.24)))

		reset_platform()

	func reset_platform() -> void:
		_tilt_rad = 0.0
		_tilt_vel = 0.0
		if is_instance_valid(_body):
			if is_inside_tree():
				_body.global_position = _origin
			else:
				_body.position = _origin
			_body.rotation = Vector3.ZERO

	func is_point_safe(world_pos: Vector3) -> bool:
		return _is_point_on_deck_envelope(world_pos, _origin, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		var torque: float = 0.0
		if _is_climbing(_player):
			var torso := _get_torso(_player)
			if torso != null:
				var inv_xf := _body.global_transform.affine_inverse()
				var lp := inv_xf * torso.global_position
				var half := _deck_size * 0.5
				if (
					absf(lp.x) <= half.x + 0.55
					and absf(lp.z) <= half.z + 0.55
					and lp.y >= -0.35
					and lp.y <= 2.35
				):
					var weight_mult := _get_weight_multiplier(_player)
					if _pivot_around_x:
						var lever_z := clampf(lp.z / maxf(0.5, half.z), -1.0, 1.0)
						torque = lever_z * weight_mult * _torque_gain
					else:
						var lever_x := clampf(lp.x / maxf(0.5, half.x), -1.0, 1.0)
						# Right-hand rule around +Z: positive X tilts down via negative Z rotation.
						torque = -lever_x * weight_mult * _torque_gain

		var accel := torque - _tilt_rad * _stiffness - _tilt_vel * _damping
		_tilt_vel += accel * delta
		_tilt_rad += _tilt_vel * delta
		if absf(torque) > 0.1 and absf(_tilt_vel) > 0.22:
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_seesaw_creak"):
				am.play_seesaw_creak()
		if _tilt_rad > _max_tilt_rad:
			_tilt_rad = _max_tilt_rad
			if _tilt_vel > 0.0:
				_tilt_vel = 0.0
		elif _tilt_rad < -_max_tilt_rad:
			_tilt_rad = -_max_tilt_rad
			if _tilt_vel < 0.0:
				_tilt_vel = 0.0

		_body.global_position = _origin
		if _pivot_around_x:
			_body.rotation = Vector3(_tilt_rad, 0.0, 0.0)
		else:
			_body.rotation = Vector3(0.0, 0.0, _tilt_rad)


static func spawn_seesaw(
	parent: Node3D,
	origin: Vector3,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := SeesawPlatform.new()
	node.name = str(cfg.get("name", "WeightSeesaw"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, deck_size, visual, cfg)
	return node


# ==============================================================================
# 6. CRUMBLING TILE (Shudders + Urgent Red Flash -> Drops -> Reforms Cleanly)
# ==============================================================================

class CrumblingTilePlatform extends PlatformNodeBase:
	enum State {
		SOLID = 0,
		SHUDDERING = 1,
		DROPPED = 2,
	}

	var _origin: Vector3 = Vector3.ZERO
	var _deck_size: Vector3 = Vector3(3.4, 0.45, 3.4)
	var _crumble_delay: float = 1.65
	var _reform_delay: float = 3.8
	var _state: int = State.SOLID
	var _timer: float = 0.0
	var _fall_vel: float = 0.0
	var _body: AnimatableBody3D = null
	var _collider_shape: CollisionShape3D = null
	var _visual_pivot: Node3D = null
	var _meshes: Array[MeshInstance3D] = []
	var _orig_mats: Array[Material] = []
	var _warn_mat: StandardMaterial3D = null
	var _showing_warn: bool = false

	func setup(
		origin: Vector3,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_deck_size = deck_size
		_crumble_delay = clampf(float(cfg.get("crumble_delay", 1.65)), 0.5, 4.0)
		_reform_delay = clampf(float(cfg.get("reform_delay", 3.8)), 1.0, 12.0)
		var friction := float(cfg.get("friction", 0.88))

		_warn_mat = StandardMaterial3D.new()
		_warn_mat.albedo_color = Color(1.0, 0.22, 0.14, 1.0)
		_warn_mat.emission_enabled = true
		_warn_mat.emission = Color(1.0, 0.14, 0.08, 1.0)
		_warn_mat.emission_energy_multiplier = 2.1
		_warn_mat.roughness = 0.45

		_body = _make_deck_body(deck_size, friction, 0.04)
		_body.name = "CrumblingTileDeck"
		_collider_shape = _body.get_node_or_null("DeckCollider") as CollisionShape3D
		add_child(_body)

		_visual_pivot = Node3D.new()
		_visual_pivot.name = "CrumbleVisualPivot"
		_body.add_child(_visual_pivot)
		if is_instance_valid(visual):
			_visual_pivot.add_child(visual)
		else:
			_visual_pivot.add_child(_make_fallback_box(deck_size, Color(0.64, 0.56, 0.48)))

		_meshes = _collect_meshes(_visual_pivot)
		_orig_mats.clear()
		for mi in _meshes:
			_orig_mats.append(mi.material_override)

		reset_platform()

	func _set_warning_flash(enabled: bool) -> void:
		if _showing_warn == enabled:
			return
		_showing_warn = enabled
		for i in range(_meshes.size()):
			var mi := _meshes[i]
			if not is_instance_valid(mi):
				continue
			mi.material_override = _warn_mat if enabled else _orig_mats[i]

	func reset_platform() -> void:
		_state = State.SOLID
		_timer = 0.0
		_fall_vel = 0.0
		_set_warning_flash(false)
		if is_instance_valid(_body):
			if is_inside_tree():
				_body.global_position = _origin
			else:
				_body.position = _origin
			_body.collision_layer = 1
			_body.set_meta("platform_intangible", false)
		if is_instance_valid(_collider_shape):
			_collider_shape.disabled = false
		if is_instance_valid(_visual_pivot):
			_visual_pivot.visible = true
			_visual_pivot.position = Vector3.ZERO
			_visual_pivot.rotation = Vector3.ZERO
			_visual_pivot.scale = Vector3.ONE

	func is_point_safe(world_pos: Vector3) -> bool:
		if _state == State.DROPPED:
			return false
		return _is_point_on_deck_envelope(world_pos, _origin, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		match _state:
			State.SOLID:
				if _is_climbing(_player):
					var torso := _get_torso(_player)
					if torso != null:
						var tp := torso.global_position
						var half := _deck_size * 0.5
						var dy := tp.y - (_origin.y + half.y)
						if (
							absf(tp.x - _origin.x) <= half.x + 0.45
							and absf(tp.z - _origin.z) <= half.z + 0.45
							and dy >= -0.25
							and dy <= 2.05
							and torso.linear_velocity.y <= 3.0
						):
							_state = State.SHUDDERING
							_timer = 0.0
							var am_warn := get_node_or_null("/root/AudioManager")
							if am_warn != null and am_warn.has_method("play_crumble"):
								am_warn.play_crumble(false)

			State.SHUDDERING:
				_timer += delta
				var urgency := clampf(_timer / maxf(0.1, _crumble_delay), 0.0, 1.0)
				if is_instance_valid(_visual_pivot):
					var amp := 0.04 + urgency * 0.09
					_visual_pivot.position = Vector3(
						sin(_timer * 58.0) * amp,
						cos(_timer * 47.0) * (amp * 0.4),
						cos(_timer * 63.0) * amp
					)
				var flash_hz := 6.0 + urgency * 12.0
				_set_warning_flash(sin(_timer * flash_hz * PI) >= 0.0)
				if _timer >= _crumble_delay:
					_state = State.DROPPED
					_timer = 0.0
					_fall_vel = 1.5
					_set_warning_flash(true)
					_body.collision_layer = 0
					_body.set_meta("platform_intangible", true)
					if is_instance_valid(_collider_shape):
						_collider_shape.disabled = true
					var am_brk := get_node_or_null("/root/AudioManager")
					if am_brk != null and am_brk.has_method("play_crumble"):
						am_brk.play_crumble(true)

			State.DROPPED:
				_timer += delta
				if is_instance_valid(_visual_pivot) and _visual_pivot.visible:
					_fall_vel += 26.0 * delta
					_visual_pivot.position.y -= _fall_vel * delta
					_visual_pivot.rotation.x += delta * 2.4
					_visual_pivot.rotation.z += delta * 1.9
					if _timer >= 0.75:
						_visual_pivot.visible = false
				if _timer >= _reform_delay:
					reset_platform()


static func spawn_crumbling_tile(
	parent: Node3D,
	origin: Vector3,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := CrumblingTilePlatform.new()
	node.name = str(cfg.get("name", "CrumblingTile"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, deck_size, visual, cfg)
	return node


# ==============================================================================
# 7. PENDULUM (Rhythmic Overhead Swinging Hazard with Knockback + Damage)
# ==============================================================================

class PendulumHazard extends PlatformNodeBase:
	var _pivot_pos: Vector3 = Vector3.ZERO
	var _arm_length: float = 5.5
	var _bob_radius: float = 1.1
	var _max_angle_rad: float = deg_to_rad(52.0)
	var _speed: float = 1.9
	var _phase: float = 0.0
	var _knock_speed: float = 13.5
	var _hit_cooldown_duration: float = 1.0
	var _swing_around_x: bool = false
	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _arm_pivot: Node3D = null
	var _bob_anchor: Node3D = null
	var _prev_bob_pos: Vector3 = Vector3.ZERO

	func setup(
		pivot_pos: Vector3,
		arm_length: float,
		bob_radius: float,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_pivot_pos = pivot_pos
		_arm_length = maxf(1.2, arm_length)
		_bob_radius = maxf(0.35, bob_radius)
		_max_angle_rad = deg_to_rad(clampf(float(cfg.get("max_angle_deg", 52.0)), 10.0, 82.0))
		_speed = float(cfg.get("speed", 1.9))
		_phase = float(cfg.get("phase", 0.0))
		_knock_speed = maxf(4.0, float(cfg.get("knock_speed", 13.5)))
		_hit_cooldown_duration = maxf(0.25, float(cfg.get("hit_cooldown", 1.0)))
		var axis_cfg: Variant = cfg.get("swing_axis", "z")
		if axis_cfg is String:
			_swing_around_x = (axis_cfg as String).to_lower() == "x"
		elif axis_cfg is Vector3:
			var av := axis_cfg as Vector3
			_swing_around_x = absf(av.x) > absf(av.z)
		else:
			_swing_around_x = false

		_arm_pivot = Node3D.new()
		_arm_pivot.name = "PendulumPivot"
		add_child(_arm_pivot)

		_bob_anchor = Node3D.new()
		_bob_anchor.name = "PendulumBobAnchor"
		_bob_anchor.position = Vector3(0.0, -_arm_length, 0.0)
		_arm_pivot.add_child(_bob_anchor)

		var visual_at_pivot := bool(cfg.get("visual_at_pivot", false))
		var build_arm_rod := bool(cfg.get("build_arm_rod", not visual_at_pivot))
		if build_arm_rod:
			var rod := MeshInstance3D.new()
			rod.name = "PendulumArmRod"
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.08
			cyl.bottom_radius = 0.08
			cyl.height = _arm_length
			cyl.radial_segments = 12
			rod.mesh = cyl
			rod.position = Vector3(0.0, -_arm_length * 0.5, 0.0)
			var rmat := StandardMaterial3D.new()
			rmat.albedo_color = Color(0.26, 0.28, 0.32)
			rmat.metallic = 0.72
			rmat.roughness = 0.34
			rod.material_override = rmat
			_arm_pivot.add_child(rod)

		if is_instance_valid(visual):
			if visual_at_pivot:
				_arm_pivot.add_child(visual)
			else:
				_bob_anchor.add_child(visual)
		else:
			var bob_mesh := MeshInstance3D.new()
			bob_mesh.name = "FallbackPendulumBob"
			var sm := SphereMesh.new()
			sm.radius = _bob_radius
			sm.height = _bob_radius * 2.0
			sm.radial_segments = 20
			sm.rings = 12
			bob_mesh.mesh = sm
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color(0.22, 0.22, 0.26)
			bmat.metallic = 0.80
			bmat.roughness = 0.28
			bob_mesh.material_override = bmat
			_bob_anchor.add_child(bob_mesh)

		reset_platform()

	func _apply_swing_angle(angle: float) -> void:
		if not is_instance_valid(_arm_pivot):
			return
		if _swing_around_x:
			_arm_pivot.rotation = Vector3(angle, 0.0, 0.0)
		else:
			_arm_pivot.rotation = Vector3(0.0, 0.0, angle)

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		if is_inside_tree():
			global_position = _pivot_pos
		else:
			position = _pivot_pos
		_apply_swing_angle(sin(_phase) * _max_angle_rad)
		if is_instance_valid(_bob_anchor):
			_prev_bob_pos = _bob_anchor.global_position if _bob_anchor.is_inside_tree() else (_pivot_pos + Vector3(0.0, -_arm_length, 0.0))

	func is_point_safe(_world_pos: Vector3) -> bool:
		# Hazard, never a safe floor!
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_bob_anchor):
			return
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var angle := sin(_time * _speed + _phase) * _max_angle_rad
		_apply_swing_angle(angle)

		var bob_pos := _bob_anchor.global_position
		var bob_vel := (bob_pos - _prev_bob_pos) / delta
		_prev_bob_pos = bob_pos

		if _hit_cooldown <= 0.0 and _is_climbing(_player):
			var torso := _get_torso(_player)
			if torso != null and torso.global_position.distance_to(bob_pos) <= _bob_radius + 0.85:
				_hit_cooldown = _hit_cooldown_duration
				var horiz := Vector3(bob_vel.x, 0.0, bob_vel.z)
				if horiz.length_squared() < 0.25:
					horiz = torso.global_position - bob_pos
					horiz.y = 0.0
				if horiz.length_squared() < 0.01:
					horiz = Vector3.RIGHT
				var knock_dir := (horiz.normalized() + Vector3(0.0, 0.34, 0.0)).normalized()
				var knock_vel := knock_dir * _knock_speed
				for rb in _get_active_bodies(_player):
					rb.sleeping = false
					if knock_vel.is_finite():
						rb.linear_velocity = rb.linear_velocity * 0.25 + knock_vel
				if _player.has_method("take_hazard_damage"):
					_player.take_hazard_damage("moving_obstacle")
				if _player.has_method("trigger_impact_crunch"):
					_player.trigger_impact_crunch(bob_pos, 0.82)
				var am_pend := get_node_or_null("/root/AudioManager")
				if am_pend != null and am_pend.has_method("play_patrol_bonk"):
					am_pend.play_patrol_bonk()


static func spawn_pendulum(
	parent: Node3D,
	pivot_pos: Vector3,
	arm_length: float,
	bob_radius: float,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := PendulumHazard.new()
	node.name = str(cfg.get("name", "SwingingPendulum"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(pivot_pos, arm_length, bob_radius, visual, cfg)
	return node


# ==============================================================================
# 8. ROLLER (Spinning Horizontal Cylinder Imparting Tangential Push)
# ==============================================================================

class RollerPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 1.15
	var _length: float = 6.0
	var _spin_speed: float = 1.8
	var _along_z: bool = true
	var _push_strength: float = 1.0
	var _spin_angle: float = 0.0
	var _audio_cooldown: float = 0.0
	var _body: AnimatableBody3D = null

	func setup(
		origin: Vector3,
		radius: float,
		length: float,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		self.position = _origin
		_radius = maxf(0.35, radius)
		_length = maxf(0.8, length)
		_spin_speed = float(cfg.get("spin_speed", 1.8))
		_along_z = bool(cfg.get("along_z", true))
		_push_strength = float(cfg.get("push_strength", 1.0))
		var friction := float(cfg.get("friction", 0.78))

		_body = AnimatableBody3D.new()
		_body.name = "SpinningRoller"
		_body.sync_to_physics = false
		_body.collision_layer = 1
		_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = friction
		pmat.bounce = 0.04
		_body.physics_material_override = pmat
		add_child(_body)

		var col := CollisionShape3D.new()
		col.name = "RollerCollider"
		var cyl := CylinderShape3D.new()
		cyl.radius = _radius
		cyl.height = _length
		col.shape = cyl
		if _along_z:
			col.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		else:
			col.rotation = Vector3(0.0, 0.0, PI * 0.5)
		_body.add_child(col)

		if is_instance_valid(visual):
			_body.add_child(visual)
		else:
			var mi := MeshInstance3D.new()
			mi.name = "FallbackRollerVisual"
			var cm := CylinderMesh.new()
			cm.top_radius = _radius
			cm.bottom_radius = _radius
			cm.height = _length
			cm.radial_segments = 24
			mi.mesh = cm
			if _along_z:
				mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
			else:
				mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.55, 0.36, 0.22)
			mat.roughness = 0.80
			mi.material_override = mat
			_body.add_child(mi)

		reset_platform()

	func reset_platform() -> void:
		_spin_angle = 0.0
		self.position = _origin
		if is_instance_valid(_body):
			_body.transform = Transform3D.IDENTITY

	func is_point_safe(world_pos: Vector3) -> bool:
		var half := Vector3(_radius, _radius, _length * 0.5) if _along_z else Vector3(_length * 0.5, _radius, _radius)
		return _is_point_on_deck_envelope(world_pos, _origin, half)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		if _audio_cooldown > 0.0:
			_audio_cooldown = maxf(0.0, _audio_cooldown - delta)
		_spin_angle = wrapf(_spin_angle + _spin_speed * delta, -PI, PI)
		if _along_z:
			_body.transform = Transform3D(Basis.from_euler(Vector3(0.0, 0.0, _spin_angle)), Vector3.ZERO)
		else:
			_body.transform = Transform3D(Basis.from_euler(Vector3(_spin_angle, 0.0, 0.0)), Vector3.ZERO)

		if not _is_climbing(_player):
			return
		var torso := _get_torso(_player)
		if torso == null:
			return
		var tp := torso.global_position
		var half_x := (_radius + 0.65) if _along_z else (_length * 0.5 + 0.55)
		var half_z := (_length * 0.5 + 0.55) if _along_z else (_radius + 0.65)
		var dy := tp.y - (_origin.y + _radius)
		if (
			absf(tp.x - _origin.x) <= half_x
			and absf(tp.z - _origin.z) <= half_z
			and dy >= -0.35
			and dy <= 2.2
			and torso.linear_velocity.y <= 3.5
		):
			# Tangential velocity at the top of the spinning cylinder: omega x (0, R, 0).
			var tangent_vel := Vector3.ZERO
			if _along_z:
				tangent_vel = Vector3(-_spin_speed * _radius * _push_strength, 0.0, 0.0)
			else:
				tangent_vel = Vector3(0.0, 0.0, _spin_speed * _radius * _push_strength)
			var nudge_pos := tangent_vel * (delta * 0.55)
			var nudge_vel := tangent_vel * (delta * 2.8)
			for rb in _get_active_bodies(_player):
				rb.sleeping = false
				if nudge_pos.is_finite():
					rb.global_position += nudge_pos
				if nudge_vel.is_finite():
					rb.linear_velocity += nudge_vel
			if _audio_cooldown <= 0.0:
				_audio_cooldown = 0.70
				var am_roll := get_node_or_null("/root/AudioManager")
				if am_roll != null and am_roll.has_method("play_patrol_bonk"):
					am_roll.play_patrol_bonk()


static func spawn_roller(
	parent: Node3D,
	origin: Vector3,
	radius: float,
	length: float,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := RollerPlatform.new()
	node.name = str(cfg.get("name", "SpinningRoller"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, radius, length, visual, cfg)
	return node


# ==============================================================================
# 9. PHASE BLOCK (Global-Synced Rhythm Beat Block: Group A / Group B)
# ==============================================================================

class PhaseBlockPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _deck_size: Vector3 = Vector3(3.6, 0.5, 3.6)
	var _group_idx: int = 0
	var _beat_period: float = 2.6
	var _warn_window: float = 0.55
	var _phase_offset: float = 0.0
	var _is_active: bool = true
	var _body: AnimatableBody3D = null
	var _collider_shape: CollisionShape3D = null
	var _visual_root: Node3D = null
	var _ghost_mesh: MeshInstance3D = null
	var _ghost_mat: StandardMaterial3D = null
	var _meshes: Array[MeshInstance3D] = []
	var _orig_mats: Array[Material] = []
	var _warn_mat: StandardMaterial3D = null
	var _showing_warn: bool = false

	func setup(
		origin: Vector3,
		deck_size: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_deck_size = deck_size
		_group_idx = abs(int(cfg.get("group_idx", 0))) % 2
		_beat_period = maxf(0.8, float(cfg.get("beat_period", 2.6)))
		_warn_window = clampf(float(cfg.get("warn_window", 0.55)), 0.15, _beat_period * 0.45)
		_phase_offset = float(cfg.get("phase_offset", 0.0))
		var friction := float(cfg.get("friction", 0.90))

		var group_col := Color(0.22, 0.78, 1.0) if _group_idx == 0 else Color(1.0, 0.44, 0.18)
		_warn_mat = StandardMaterial3D.new()
		_warn_mat.albedo_color = group_col.lightened(0.25)
		_warn_mat.emission_enabled = true
		_warn_mat.emission = group_col
		_warn_mat.emission_energy_multiplier = 2.4
		_warn_mat.roughness = 0.32

		_body = _make_deck_body(deck_size, friction, 0.04)
		_body.name = "PhaseBlockDeck"
		_collider_shape = _body.get_node_or_null("DeckCollider") as CollisionShape3D
		add_child(_body)

		_visual_root = Node3D.new()
		_visual_root.name = "PhaseVisualRoot"
		_body.add_child(_visual_root)
		if is_instance_valid(visual):
			_visual_root.add_child(visual)
		else:
			_visual_root.add_child(_make_fallback_box(deck_size, group_col))

		_meshes = _collect_meshes(_visual_root)
		_orig_mats.clear()
		for mi in _meshes:
			_orig_mats.append(mi.material_override)

		# Subtle translucent ghost outline shown while inactive so player can anticipate the beat.
		_ghost_mesh = MeshInstance3D.new()
		_ghost_mesh.name = "PhaseGhostOutline"
		var bm := BoxMesh.new()
		bm.size = deck_size * 0.96
		_ghost_mesh.mesh = bm
		_ghost_mat = StandardMaterial3D.new()
		_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ghost_mat.albedo_color = Color(group_col.r, group_col.g, group_col.b, 0.14)
		_ghost_mat.emission_enabled = true
		_ghost_mat.emission = group_col
		_ghost_mat.emission_energy_multiplier = 0.45
		_ghost_mat.roughness = 0.4
		_ghost_mesh.material_override = _ghost_mat
		_body.add_child(_ghost_mesh)

		reset_platform()

	func _set_warning_flash(enabled: bool) -> void:
		if _showing_warn == enabled:
			return
		_showing_warn = enabled
		for i in range(_meshes.size()):
			var mi := _meshes[i]
			if not is_instance_valid(mi):
				continue
			mi.material_override = _warn_mat if enabled else _orig_mats[i]

	func _sync_to_global_beat() -> void:
		var now := (float(Time.get_ticks_msec()) / 1000.0) + _phase_offset
		var cycle_pos := fposmod(now, _beat_period * 2.0)
		var active_group := 0 if cycle_pos < _beat_period else 1
		var should_be_active := active_group == _group_idx
		var time_in_half := fposmod(cycle_pos, _beat_period)
		var time_remaining := _beat_period - time_in_half
		var is_warning := time_remaining <= _warn_window

		_is_active = should_be_active
		if is_instance_valid(_body):
			_body.collision_layer = 1 if _is_active else 0
			_body.set_meta("platform_intangible", not _is_active)
		if is_instance_valid(_collider_shape):
			_collider_shape.disabled = not _is_active

		if is_instance_valid(_visual_root):
			_visual_root.visible = _is_active
			if _is_active:
				if is_warning:
					var pulse := sin(now * 26.0)
					_set_warning_flash(pulse >= 0.0)
					var s := 1.0 + 0.045 * pulse
					_visual_root.scale = Vector3(s, 1.0, s)
				else:
					_set_warning_flash(false)
					_visual_root.scale = Vector3.ONE
			else:
				_set_warning_flash(false)
				_visual_root.scale = Vector3.ONE

		if is_instance_valid(_ghost_mesh):
			_ghost_mesh.visible = not _is_active
			if not _is_active and _ghost_mat != null:
				if is_warning:
					var alpha := 0.22 + 0.24 * absf(sin(now * 22.0))
					_ghost_mat.albedo_color.a = alpha
					_ghost_mat.emission_energy_multiplier = 1.35
				else:
					_ghost_mat.albedo_color.a = 0.12
					_ghost_mat.emission_energy_multiplier = 0.40

	func reset_platform() -> void:
		if is_instance_valid(_body):
			if is_inside_tree():
				_body.global_position = _origin
			else:
				_body.position = _origin
		_sync_to_global_beat()

	func is_point_safe(world_pos: Vector3) -> bool:
		if not _is_active:
			return false
		return _is_point_on_deck_envelope(world_pos, _origin, _deck_size * 0.5)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		_sync_to_global_beat()


static func spawn_phase_block(
	parent: Node3D,
	origin: Vector3,
	deck_size: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := PhaseBlockPlatform.new()
	node.name = str(cfg.get("name", "PhaseBlock"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, deck_size, visual, cfg)
	return node


# ==============================================================================
# 10. SPRING PAD (Intentional Controllable Bounce Pad for Torso + 3rd Leg)
# ==============================================================================

class SpringPadPlatform extends PlatformNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 1.6
	var _pad_height: float = 0.45
	var _launch_vel: Vector3 = Vector3(0.0, 18.0, -6.0)
	var _cooldown_duration: float = 0.55
	var _callout: String = "BOUNCE!"
	var _cooldown_timer: float = 0.0
	var _squash_timer: float = 0.0
	var _body: AnimatableBody3D = null
	var _visual_pivot: Node3D = null

	func setup(
		origin: Vector3,
		radius: float,
		launch_vel: Vector3,
		visual: Node3D,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_radius = maxf(0.45, radius)
		_pad_height = maxf(0.2, float(cfg.get("pad_height", 0.45)))
		_launch_vel = launch_vel if launch_vel.is_finite() else Vector3(0.0, 16.0, 0.0)
		_cooldown_duration = maxf(0.2, float(cfg.get("cooldown", 0.55)))
		_callout = str(cfg.get("callout", "BOUNCE!"))

		_body = AnimatableBody3D.new()
		_body.name = "SpringPadBody"
		_body.sync_to_physics = true
		_body.collision_layer = 1
		_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.75
		pmat.bounce = 0.15
		_body.physics_material_override = pmat
		add_child(_body)

		var col := CollisionShape3D.new()
		col.name = "SpringPadCollider"
		var cyl := CylinderShape3D.new()
		cyl.radius = _radius
		cyl.height = _pad_height
		col.shape = cyl
		_body.add_child(col)

		_visual_pivot = Node3D.new()
		_visual_pivot.name = "SpringVisualPivot"
		_body.add_child(_visual_pivot)
		if is_instance_valid(visual):
			_visual_pivot.add_child(visual)
		else:
			var mi := MeshInstance3D.new()
			mi.name = "FallbackSpringVisual"
			var cm := CylinderMesh.new()
			cm.top_radius = _radius
			cm.bottom_radius = _radius * 1.06
			cm.height = _pad_height
			cm.radial_segments = 24
			mi.mesh = cm
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.95, 0.25, 0.20)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.42, 0.12)
			mat.emission_energy_multiplier = 0.85
			mat.roughness = 0.35
			mi.material_override = mat
			_visual_pivot.add_child(mi)

		reset_platform()

	func reset_platform() -> void:
		_cooldown_timer = 0.0
		_squash_timer = 0.0
		if is_instance_valid(_body):
			if is_inside_tree():
				_body.global_position = _origin
			else:
				_body.position = _origin
		if is_instance_valid(_visual_pivot):
			_visual_pivot.scale = Vector3.ONE

	func is_point_safe(world_pos: Vector3) -> bool:
		return _is_point_on_deck_envelope(world_pos, _origin, Vector3(_radius, _pad_height * 0.5, _radius))

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_body):
			return
		if _cooldown_timer > 0.0:
			_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

		if _squash_timer > 0.0:
			_squash_timer = maxf(0.0, _squash_timer - delta)
			if is_instance_valid(_visual_pivot):
				var progress := 1.0 - (_squash_timer / 0.38)
				if progress < 0.28:
					# Quick squash down
					var t := progress / 0.28
					_visual_pivot.scale = Vector3(
						lerpf(1.0, 1.28, t),
						lerpf(1.0, 0.52, t),
						lerpf(1.0, 1.28, t)
					)
				elif progress < 0.62:
					# Snappy upward pop stretch
					var t := (progress - 0.28) / 0.34
					_visual_pivot.scale = Vector3(
						lerpf(1.28, 0.86, t),
						lerpf(0.52, 1.34, t),
						lerpf(1.28, 0.86, t)
					)
				else:
					# Settle back to rest
					var t := (progress - 0.62) / 0.38
					_visual_pivot.scale = Vector3(
						lerpf(0.86, 1.0, t),
						lerpf(1.34, 1.0, t),
						lerpf(0.86, 1.0, t)
					)
		elif is_instance_valid(_visual_pivot) and _visual_pivot.scale != Vector3.ONE:
			_visual_pivot.scale = Vector3.ONE

		if _cooldown_timer > 0.0 or not _is_climbing(_player):
			return
		var torso := _get_torso(_player)
		if torso == null:
			return
		var tp := torso.global_position
		var dist_xz := Vector2(tp.x - _origin.x, tp.z - _origin.z).length()
		var dy := tp.y - (_origin.y + _pad_height * 0.5)
		if dist_xz <= _radius + 0.35 and dy >= -0.35 and dy <= 1.85:
			_cooldown_timer = _cooldown_duration
			_squash_timer = 0.38
			for rb in _get_active_bodies(_player):
				rb.sleeping = false
				if _launch_vel.is_finite():
					rb.linear_velocity = _launch_vel
			if _player.has_method("trigger_trick_callout") and not _callout.is_empty():
				_player.trigger_trick_callout(_callout, 1.25)
			if _player.has_method("trigger_impact_crunch"):
				_player.trigger_impact_crunch(_origin, 0.65)
			var am_spr := get_node_or_null("/root/AudioManager")
			if am_spr != null and am_spr.has_method("play_spring_boing"):
				am_spr.play_spring_boing()


static func spawn_spring_pad(
	parent: Node3D,
	origin: Vector3,
	radius: float,
	launch_vel: Vector3,
	visual: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var node := SpringPadPlatform.new()
	node.name = str(cfg.get("name", "SpringPad"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, radius, launch_vel, visual, cfg)
	return node
