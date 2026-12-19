extends Node3D

## Populates the Duat underworld river with creepy swimming creatures (cursed
## crocodiles, skeletal serpents, chomping piranha-skulls, and reaching mummy
## hands) that visibly patrol the glowing water during the ferry ride.
## When the player falls in, all creatures swarm the player's body parts, yank
## them in opposing directions, and rip the character apart before respawn.

enum CreatureKind {
	CROCODILE,
	SERPENT,
	SKULL_FISH,
	MUMMY_HAND,
}

@export var crocodile_count: int = 6
@export var serpent_count: int = 8
@export var skull_fish_count: int = 10
@export var mummy_hand_count: int = 8

@export var swim_radius_min: float = 4.6
@export var swim_radius_max: float = 15.5
@export var swarm_surge_speed: float = 11.5
@export var rip_delay: float = 1.45
@export var tug_force_magnitude: float = 115.0
@export var rip_outward_force: float = 130.0
@export var max_force_cap: float = 280.0

var _creatures: Array[Dictionary] = []
var _gibs: Array[Dictionary] = []
var _creature_root: Node3D = null
var _gib_root: Node3D = null
var _mats: Dictionary = {}

var _time: float = 0.0
var _frenzy_active: bool = false
var _frenzy_elapsed: float = 0.0
var _ripped_apart: bool = false
var _player: Node3D = null
var _water_center: Vector3 = Vector3.ZERO
var _target_bodies: Array[RigidBody3D] = []


func _ready() -> void:
	_creature_root = get_node_or_null("CreatureContainer") as Node3D
	if _creature_root == null:
		_creature_root = Node3D.new()
		_creature_root.name = "CreatureContainer"
		add_child(_creature_root)

	_gib_root = get_node_or_null("GibContainer") as Node3D
	if _gib_root == null:
		_gib_root = Node3D.new()
		_gib_root.name = "GibContainer"
		add_child(_gib_root)

	_ensure_materials()
	_spawn_all_creatures()


func reset_creatures() -> void:
	_frenzy_active = false
	_frenzy_elapsed = 0.0
	_ripped_apart = false
	_player = null
	_target_bodies.clear()
	_clear_gibs()

	if _creatures.is_empty():
		_spawn_all_creatures()
		return

	for rec in _creatures:
		var root: Node3D = rec.get("root") as Node3D
		if is_instance_valid(root):
			root.visible = true
		rec["orbit_angle"] = float(rec.get("init_angle", 0.0))
		rec["target_idx"] = -1
		rec["gib_idx"] = -1


func trigger_frenzy(player_node: Node3D, water_center: Vector3) -> void:
	_player = player_node
	_water_center = water_center if water_center.is_finite() else global_position
	_target_bodies = _resolve_all_player_bodies(player_node)
	_frenzy_active = true
	_frenzy_elapsed = 0.0
	_ripped_apart = false
	_clear_gibs()

	var body_count := maxi(1, _target_bodies.size())
	for i in range(_creatures.size()):
		var rec := _creatures[i]
		rec["target_idx"] = i % body_count
		rec["gib_idx"] = -1
		var ang := (TAU * float(i) / float(maxi(1, _creatures.size()))) + float(rec.get("phase", 0.0)) * 0.25
		rec["rip_dir"] = Vector3(cos(ang), 0.15, sin(ang)).normalized()
		rec["latch_offset"] = Vector3(cos(ang) * 0.55, sin(float(rec.get("phase", 0.0))) * 0.28, sin(ang) * 0.55)


func get_creature_count() -> int:
	return _creatures.size()


func is_ripped_apart() -> bool:
	return _ripped_apart


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return

	_time += delta

	if _frenzy_active:
		_frenzy_elapsed += delta
		if not _ripped_apart and _frenzy_elapsed >= maxf(0.15, rip_delay):
			_execute_rip_apart()
		_apply_frenzy_forces()
		_update_frenzy_creatures(delta)
		_update_gibs(delta)
	else:
		_update_swimming_creatures(delta)


func _execute_rip_apart() -> void:
	_ripped_apart = true

	var origin := _water_center
	if not _target_bodies.is_empty() and is_instance_valid(_target_bodies[0]):
		var torso_pos := _target_bodies[0].global_position
		if torso_pos.is_finite():
			origin = torso_pos

	if is_instance_valid(_player) and _player.has_method("dismember_in_water"):
		_player.dismember_in_water(_water_center)

	_spawn_rip_apart_gibs(origin)

	# Assign some creatures to chase & drag the detached visual gibs while others tear apart the rigid limbs.
	if not _gibs.is_empty():
		for i in range(_creatures.size()):
			if i % 3 == 0:
				_creatures[i]["gib_idx"] = (i / 3) % _gibs.size()

	# Optional audio cue via SfxManager autoload if present.
	var sfx := get_node_or_null("/root/SfxManager")
	if sfx != null:
		if sfx.has_method("play_tumble"):
			sfx.play_tumble(1.0)
		elif sfx.has_method("play_sfx"):
			sfx.play_sfx("tumble_splat")


func _apply_frenzy_forces() -> void:
	if _target_bodies.is_empty():
		return

	var cap := maxf(20.0, max_force_cap)
	for i in range(_target_bodies.size()):
		var rb := _target_bodies[i]
		if not is_instance_valid(rb):
			continue
		rb.sleeping = false
		if not rb.global_position.is_finite():
			continue

		# Opposing cardinal directions so each body part is yanked violently away from the others.
		var angle := (TAU * float(i) / float(maxi(1, _target_bodies.size()))) + 0.45
		var radial := Vector3(cos(angle), 0.0, sin(angle))
		var thrash := Vector3(
			sin(_frenzy_elapsed * 18.0 + float(i) * 1.9),
			cos(_frenzy_elapsed * 14.0 + float(i) * 1.3) * 0.4,
			cos(_frenzy_elapsed * 16.5 + float(i) * 2.3)
		)

		var force: Vector3
		if not _ripped_apart:
			# Violent horizontal tug-of-war at the surface while floating before the rip!
			force = radial * tug_force_magnitude + Vector3(thrash.x, thrash.y * 0.2, thrash.z) * 65.0
		else:
			# After tearing apart, slowly drag each limb outward and down toward the caustic riverbed!
			var post_t := clampf((_frenzy_elapsed - rip_delay) / 3.6, 0.0, 1.0)
			force = radial * (rip_outward_force * (1.0 - post_t * 0.45)) + Vector3.DOWN * (24.0 + post_t * 68.0) + thrash * 40.0

		if force.is_finite():
			rb.apply_central_force(force.limit_length(cap))

		var torque := Vector3(
			sin(_frenzy_elapsed * 15.0 + float(i) * 2.1),
			cos(_frenzy_elapsed * 12.0 + float(i) * 1.7),
			cos(_frenzy_elapsed * 17.0 + float(i) * 2.9)
		) * 34.0
		if torque.is_finite():
			rb.apply_torque(torque)


func _update_swimming_creatures(delta: float) -> void:
	var water_y := global_position.y
	for rec in _creatures:
		var root: Node3D = rec["root"]
		if not is_instance_valid(root):
			continue

		var kind: int = int(rec["kind"])
		var speed: float = float(rec["orbit_speed"])
		var radius_x: float = float(rec["radius_x"])
		var radius_z: float = float(rec["radius_z"])
		var phase: float = float(rec["phase"])
		var side_bias: float = float(rec["side_bias"])
		var angle: float = float(rec["orbit_angle"]) + speed * delta
		rec["orbit_angle"] = angle

		# Elliptical patrol around the boat, keeping clear of the boat hull (X in [-2.6, 2.6], Z in [-5.8, 5.8]).
		var weave := sin(_time * 1.35 + phase) * 1.35
		var local_x := cos(angle) * radius_x + side_bias * 1.4
		var local_z := sin(angle) * radius_z + weave

		# Gently push outside the boat hull footprint so creatures swim alongside, never clipping through the deck.
		if absf(local_x) < 3.4 and absf(local_z) < 6.4:
			var push_sign := 1.0 if local_x >= 0.0 else -1.0
			local_x = push_sign * 3.55

		var surface_y := water_y - 0.12
		match kind:
			CreatureKind.CROCODILE:
				surface_y = water_y - 0.04 + sin(_time * 2.2 + phase) * 0.14
			CreatureKind.SERPENT:
				surface_y = water_y - 0.10 + sin(_time * 3.4 + phase) * 0.36
			CreatureKind.SKULL_FISH:
				surface_y = water_y + 0.04 + sin(_time * 4.5 + phase) * 0.22
			CreatureKind.MUMMY_HAND:
				# Periodically rises high out of the river clawing at the air, then sinks back.
				var reach_wave := sin(_time * 1.9 + phase)
				surface_y = water_y - 0.35 + maxf(0.0, reach_wave) * 1.05

		var target_pos := Vector3(global_position.x + local_x, surface_y, global_position.z + local_z)
		var prev_pos := root.global_position
		if target_pos.is_finite():
			root.global_position = target_pos

		var move_dir := target_pos - prev_pos
		move_dir.y = 0.0
		if move_dir.length_squared() > 0.0001 and kind != CreatureKind.MUMMY_HAND:
			var yaw := atan2(move_dir.x, move_dir.z)
			root.rotation.y = lerp_angle(root.rotation.y, yaw, clampf(delta * 6.5, 0.0, 1.0))
			root.rotation.x = sin(_time * 3.0 + phase) * 0.09
			root.rotation.z = cos(_time * 2.4 + phase) * 0.08
		elif kind == CreatureKind.MUMMY_HAND:
			# Face inward toward the boat.
			var to_boat := Vector3(global_position.x - target_pos.x, 0.0, global_position.z - target_pos.z)
			if to_boat.length_squared() > 0.01:
				root.rotation.y = atan2(to_boat.x, to_boat.z)
			root.rotation.z = sin(_time * 4.2 + phase) * 0.22
			root.rotation.x = cos(_time * 3.1 + phase) * 0.16

		_animate_creature_parts(rec, false)


func _update_frenzy_creatures(delta: float) -> void:
	for rec in _creatures:
		var root: Node3D = rec["root"]
		if not is_instance_valid(root):
			continue

		var phase: float = float(rec["phase"])
		var target_pos := _water_center
		var gib_idx: int = int(rec.get("gib_idx", -1))
		var target_idx: int = int(rec.get("target_idx", 0))

		if _ripped_apart and gib_idx >= 0 and gib_idx < _gibs.size():
			var gib_node: Node3D = _gibs[gib_idx].get("node") as Node3D
			if is_instance_valid(gib_node) and gib_node.global_position.is_finite():
				target_pos = gib_node.global_position
		elif target_idx >= 0 and target_idx < _target_bodies.size():
			var tb := _target_bodies[target_idx]
			if is_instance_valid(tb) and tb.global_position.is_finite():
				target_pos = tb.global_position

		var offset: Vector3 = rec.get("latch_offset", Vector3.ZERO)
		var desired := target_pos + offset
		if _ripped_apart:
			var post_t := clampf((_frenzy_elapsed - rip_delay) / 3.6, 0.0, 1.0)
			var rip_dir: Vector3 = rec.get("rip_dir", Vector3.RIGHT)
			desired += rip_dir * (post_t * 1.15) + Vector3.DOWN * (post_t * 2.4)

		# Follow sinking body parts down into the textured underwater depths.
		desired.y = clampf(desired.y, _water_center.y - 5.2, _water_center.y + 0.95)

		var cur := root.global_position
		var to_desired := desired - cur
		var dist := to_desired.length()
		var step := swarm_surge_speed * delta
		if dist > 0.05:
			var next_pos := cur + to_desired.normalized() * minf(dist, step)
			# Add frantic thrashing once close.
			if dist < 2.2:
				next_pos += Vector3(
					sin(_frenzy_elapsed * 22.0 + phase),
					cos(_frenzy_elapsed * 25.0 + phase * 1.3),
					sin(_frenzy_elapsed * 19.0 + phase * 0.7)
				) * 0.14
			if next_pos.is_finite():
				root.global_position = next_pos

		var look_dir := target_pos - root.global_position
		if look_dir.length_squared() > 0.002:
			var yaw := atan2(look_dir.x, look_dir.z)
			var horiz := Vector2(look_dir.x, look_dir.z).length()
			var pitch := -atan2(look_dir.y, maxf(0.2, horiz))
			root.rotation = Vector3(
				pitch + sin(_frenzy_elapsed * 16.0 + phase) * 0.2,
				yaw + cos(_frenzy_elapsed * 14.0 + phase) * 0.16,
				sin(_frenzy_elapsed * 19.0 + phase) * 0.35
			)

		_animate_creature_parts(rec, true)


func _animate_creature_parts(rec: Dictionary, frenzy: bool) -> void:
	var phase: float = float(rec["phase"])
	var speed_mult := 2.8 if frenzy else 1.0
	var t := _time * speed_mult

	var jaw: Node3D = rec.get("jaw") as Node3D
	if is_instance_valid(jaw):
		var snap := 0.5 + 0.5 * sin(t * 5.2 + phase)
		jaw.rotation.x = lerpf(0.08, 0.72 if frenzy else 0.42, pow(snap, 1.5))

	var tail_segments: Array = rec.get("segments", [])
	for s_idx in range(tail_segments.size()):
		var seg: Node3D = tail_segments[s_idx] as Node3D
		if is_instance_valid(seg):
			var wave := sin(t * 5.8 + phase - float(s_idx) * 0.85)
			seg.rotation.y = wave * (0.42 if frenzy else 0.28)
			seg.rotation.x = cos(t * 4.4 + phase - float(s_idx) * 0.65) * 0.14

	var fingers: Array = rec.get("fingers", [])
	for f_idx in range(fingers.size()):
		var finger: Node3D = fingers[f_idx] as Node3D
		if is_instance_valid(finger):
			var curl := 0.5 + 0.5 * sin(t * 6.0 + phase + float(f_idx) * 0.55)
			finger.rotation.x = lerpf(0.15, 0.95 if frenzy else 0.55, curl)


func _spawn_rip_apart_gibs(origin: Vector3) -> void:
	_clear_gibs()
	if not is_instance_valid(_gib_root):
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = 666420 + int(_time * 100.0)

	# 1. Detached Head (with big startled eyes!)
	var head_root := Node3D.new()
	head_root.name = "DetachedHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.28
	head_mesh.height = 0.56
	_add_mesh(head_root, head_mesh, _mats["skin"], Vector3.ZERO, Vector3.ZERO, "HeadSphere")
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.065
	eye_mesh.height = 0.13
	_add_mesh(head_root, eye_mesh, _mats["tooth"], Vector3(-0.1, 0.06, 0.22), Vector3.ZERO, "EyeL")
	_add_mesh(head_root, eye_mesh, _mats["tooth"], Vector3(0.1, 0.06, 0.22), Vector3.ZERO, "EyeR")
	_register_gib(head_root, origin + Vector3(0.0, 0.45, 0.0), Vector3(rng.randf_range(-3.2, 3.2), rng.randf_range(5.2, 7.2), rng.randf_range(-3.2, 3.2)), Vector3(9.0, 7.0, 11.0), true)

	# 2. Detached stubby arms & normal stubby legs (4 limb pieces)
	for i in range(4):
		var limb_root := Node3D.new()
		limb_root.name = "DetachedLimb_%d" % i
		var cap := CapsuleMesh.new()
		cap.radius = 0.11 if i < 2 else 0.13
		cap.height = 0.48 if i < 2 else 0.44
		_add_mesh(limb_root, cap, _mats["skin"] if i < 2 else _mats["linen"], Vector3.ZERO, Vector3.ZERO, "LimbMesh")
		var ang := TAU * float(i) / 4.0 + 0.4
		var vel := Vector3(cos(ang) * rng.randf_range(3.0, 5.4), rng.randf_range(4.0, 6.8), sin(ang) * rng.randf_range(3.0, 5.4))
		_register_gib(limb_root, origin + Vector3(cos(ang) * 0.35, 0.25, sin(ang) * 0.35), vel, Vector3(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0)), true)

	# 3. Flying shredded bandage strips, bone chunks, and glowing cursed ichor droplets (18 burst pieces)
	var shred_mesh := BoxMesh.new()
	shred_mesh.size = Vector3(0.14, 0.04, 0.55)
	var drop_mesh := SphereMesh.new()
	drop_mesh.radius = 0.11
	drop_mesh.height = 0.22

	for j in range(18):
		var piece := Node3D.new()
		piece.name = "RipShard_%d" % j
		var is_shred := (j % 2 == 0)
		var mat: Material = _mats["linen"] if is_shred else (_mats["ichor"] if (j % 3 != 0) else _mats["eye_glow"])
		_add_mesh(piece, shred_mesh if is_shred else drop_mesh, mat, Vector3.ZERO, Vector3.ZERO, "ShardMesh")
		var ang2 := rng.randf_range(0.0, TAU)
		var spd := rng.randf_range(2.2, 6.8)
		var vel2 := Vector3(cos(ang2) * spd, rng.randf_range(3.2, 8.2), sin(ang2) * spd)
		_register_gib(piece, origin + Vector3(rng.randf_range(-0.4, 0.4), 0.2, rng.randf_range(-0.4, 0.4)), vel2, Vector3(rng.randf_range(-16.0, 16.0), rng.randf_range(-16.0, 16.0), rng.randf_range(-16.0, 16.0)), false)


func _register_gib(node: Node3D, start_pos: Vector3, velocity: Vector3, spin: Vector3, float_and_sink: bool) -> void:
	_gib_root.add_child(node)
	node.global_position = start_pos
	_gibs.append({
		"node": node,
		"vel": velocity,
		"spin": spin,
		"float_and_sink": float_and_sink,
		"age": 0.0,
	})


func _update_gibs(delta: float) -> void:
	var water_y := _water_center.y
	for g in _gibs:
		var node: Node3D = g["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var age: float = float(g["age"]) + delta
		g["age"] = age
		var vel: Vector3 = g["vel"]
		var spin: Vector3 = g["spin"]

		vel.y -= 11.5 * delta
		var pos := node.global_position + vel * delta
		if pos.y <= water_y + 0.05:
			if bool(g["float_and_sink"]):
				# Bob and swirl visibly underwater before slowly sinking onto the riverbed.
				vel.x *= maxf(0.0, 1.0 - delta * 2.2)
				vel.z *= maxf(0.0, 1.0 - delta * 2.2)
				vel.y = -1.15 if age > 1.2 else 0.15
				pos.y = minf(pos.y, water_y + 0.08)
			else:
				vel *= 0.88
				vel.y = -0.85

		# Keep detached gibs resting on the solid underwater riverbed instead of passing through.
		var bed_floor_y := water_y - 6.35
		if pos.y < bed_floor_y:
			pos.y = bed_floor_y
			vel.y = 0.0
			vel.x *= 0.7
			vel.z *= 0.7
			spin *= 0.85
			g["spin"] = spin

		g["vel"] = vel
		if pos.is_finite():
			node.global_position = pos
		node.rotation += spin * delta


func _clear_gibs() -> void:
	for g in _gibs:
		var node: Node3D = g.get("node") as Node3D
		if is_instance_valid(node):
			node.queue_free()
	_gibs.clear()
	if is_instance_valid(_gib_root):
		for child in _gib_root.get_children():
			child.queue_free()


func _resolve_all_player_bodies(player_node: Node3D) -> Array[RigidBody3D]:
	var bodies: Array[RigidBody3D] = []
	if not is_instance_valid(player_node):
		return bodies
	var prop_names := ["torso", "giant_thigh", "broken_shin", "giant_foot"]
	var node_names := ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]
	for i in range(prop_names.size()):
		var found: Variant = player_node.get(prop_names[i])
		var rb: RigidBody3D = found as RigidBody3D if found is RigidBody3D else null
		if not is_instance_valid(rb):
			rb = player_node.find_child(node_names[i], true, false) as RigidBody3D
		if is_instance_valid(rb) and not bodies.has(rb):
			bodies.append(rb)
	return bodies


func _spawn_all_creatures() -> void:
	for rec in _creatures:
		var root: Node3D = rec.get("root") as Node3D
		if is_instance_valid(root):
			root.queue_free()
	_creatures.clear()

	if not is_instance_valid(_creature_root):
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = 404991

	var specs := [
		{"kind": CreatureKind.CROCODILE, "count": maxi(0, crocodile_count)},
		{"kind": CreatureKind.SERPENT, "count": maxi(0, serpent_count)},
		{"kind": CreatureKind.SKULL_FISH, "count": maxi(0, skull_fish_count)},
		{"kind": CreatureKind.MUMMY_HAND, "count": maxi(0, mummy_hand_count)},
	]

	var global_idx := 0
	for spec in specs:
		var kind: int = int(spec["kind"])
		var count: int = int(spec["count"])
		for i in range(count):
			var rec := _build_creature(kind, global_idx, rng)
			_creatures.append(rec)
			global_idx += 1


func _build_creature(kind: int, idx: int, rng: RandomNumberGenerator) -> Dictionary:
	var root := Node3D.new()
	root.name = "RiverCreature_%d" % idx
	_creature_root.add_child(root)

	var jaw: Node3D = null
	var segments: Array = []
	var fingers: Array = []

	match kind:
		CreatureKind.CROCODILE:
			# Long scaly Duat crocodile with ridged back, glowing eyes, snapping jaws, and wagging tail.
			var body_mesh := BoxMesh.new()
			body_mesh.size = Vector3(0.62, 0.34, 1.55)
			_add_mesh(root, body_mesh, _mats["croc_scale"], Vector3(0.0, 0.0, 0.0), Vector3.ZERO, "Body")
			var snout_mesh := BoxMesh.new()
			snout_mesh.size = Vector3(0.42, 0.16, 0.95)
			_add_mesh(root, snout_mesh, _mats["croc_scale"], Vector3(0.0, 0.08, 1.15), Vector3.ZERO, "UpperSnout")

			jaw = Node3D.new()
			jaw.name = "LowerJaw"
			jaw.position = Vector3(0.0, -0.05, 0.72)
			root.add_child(jaw)
			var lower_snout := BoxMesh.new()
			lower_snout.size = Vector3(0.38, 0.12, 0.88)
			_add_mesh(jaw, lower_snout, _mats["croc_scale"], Vector3(0.0, -0.04, 0.42), Vector3.ZERO, "JawMesh")
			var fang_mesh := CylinderMesh.new()
			fang_mesh.top_radius = 0.005
			fang_mesh.bottom_radius = 0.032
			fang_mesh.height = 0.13
			for f in range(4):
				var fz := 0.25 + float(f) * 0.18
				_add_mesh(jaw, fang_mesh, _mats["tooth"], Vector3(-0.15, 0.06, fz), Vector3.ZERO, "FangL_%d" % f)
				_add_mesh(jaw, fang_mesh, _mats["tooth"], Vector3(0.15, 0.06, fz), Vector3.ZERO, "FangR_%d" % f)

			# Glowing crocodile eyes & dorsal spikes
			var eye_mesh := SphereMesh.new()
			eye_mesh.radius = 0.075
			eye_mesh.height = 0.15
			_add_mesh(root, eye_mesh, _mats["amber_glow"], Vector3(-0.18, 0.21, 0.72), Vector3.ZERO, "EyeL")
			_add_mesh(root, eye_mesh, _mats["amber_glow"], Vector3(0.18, 0.21, 0.72), Vector3.ZERO, "EyeR")

			var spike_mesh := PrismMesh.new()
			spike_mesh.size = Vector3(0.14, 0.18, 0.22)
			for sp in range(5):
				_add_mesh(root, spike_mesh, _mats["bone"], Vector3(0.0, 0.24, 0.48 - float(sp) * 0.26), Vector3.ZERO, "Spike_%d" % sp)

			# Articulated 3-segment tail
			var parent_tail: Node3D = root
			for t_idx in range(3):
				var seg := Node3D.new()
				seg.name = "Tail_%d" % t_idx
				seg.position = Vector3(0.0, 0.0, -0.78 if t_idx == 0 else -0.58)
				parent_tail.add_child(seg)
				var tail_box := BoxMesh.new()
				var w := 0.44 - float(t_idx) * 0.12
				tail_box.size = Vector3(w, 0.24 - float(t_idx) * 0.05, 0.62)
				_add_mesh(seg, tail_box, _mats["croc_scale"], Vector3(0.0, 0.0, -0.28), Vector3.ZERO, "TailMesh")
				segments.append(seg)
				parent_tail = seg

		CreatureKind.SERPENT:
			# Skeletal Duat River Eel / Serpent with glowing eyes and 4 undulating segments.
			var head_box := BoxMesh.new()
			head_box.size = Vector3(0.34, 0.26, 0.56)
			_add_mesh(root, head_box, _mats["bone"], Vector3(0.0, 0.06, 0.12), Vector3.ZERO, "Skull")
			var eye_s := SphereMesh.new()
			eye_s.radius = 0.06
			eye_s.height = 0.12
			_add_mesh(root, eye_s, _mats["eye_glow"], Vector3(-0.12, 0.12, 0.24), Vector3.ZERO, "EyeL")
			_add_mesh(root, eye_s, _mats["eye_glow"], Vector3(0.12, 0.12, 0.24), Vector3.ZERO, "EyeR")

			jaw = Node3D.new()
			jaw.name = "SerpentJaw"
			jaw.position = Vector3(0.0, -0.05, 0.05)
			root.add_child(jaw)
			var j_box := BoxMesh.new()
			j_box.size = Vector3(0.28, 0.09, 0.48)
			_add_mesh(jaw, j_box, _mats["bone"], Vector3(0.0, -0.04, 0.22), Vector3.ZERO, "JawMesh")

			var parent_seg: Node3D = root
			for s_idx in range(4):
				var seg := Node3D.new()
				seg.name = "Spine_%d" % s_idx
				seg.position = Vector3(0.0, 0.0, -0.45)
				parent_seg.add_child(seg)
				var cyl := CapsuleMesh.new()
				cyl.radius = maxf(0.06, 0.15 - float(s_idx) * 0.025)
				cyl.height = 0.54
				_add_mesh(seg, cyl, _mats["eel_dark"] if (s_idx % 2 == 0) else _mats["bone"], Vector3(0.0, 0.0, -0.22), Vector3(90.0, 0.0, 0.0), "SegMesh")
				segments.append(seg)
				parent_seg = seg

		CreatureKind.SKULL_FISH:
			# Chomping cursed bandaged piranha-skull darting at the surface.
			var cranium := SphereMesh.new()
			cranium.radius = 0.28
			cranium.height = 0.52
			_add_mesh(root, cranium, _mats["linen"], Vector3(0.0, 0.1, 0.0), Vector3.ZERO, "Cranium")
			var fin := PrismMesh.new()
			fin.size = Vector3(0.06, 0.34, 0.36)
			_add_mesh(root, fin, _mats["croc_scale"], Vector3(0.0, 0.34, -0.08), Vector3(-18.0, 0.0, 0.0), "DorsalFin")
			var eye_f := SphereMesh.new()
			eye_f.radius = 0.065
			eye_f.height = 0.13
			_add_mesh(root, eye_f, _mats["eye_glow"], Vector3(-0.13, 0.14, 0.2), Vector3.ZERO, "EyeL")
			_add_mesh(root, eye_f, _mats["eye_glow"], Vector3(0.13, 0.14, 0.2), Vector3.ZERO, "EyeR")

			jaw = Node3D.new()
			jaw.name = "FishJaw"
			jaw.position = Vector3(0.0, -0.06, 0.06)
			root.add_child(jaw)
			var jaw_m := BoxMesh.new()
			jaw_m.size = Vector3(0.32, 0.12, 0.34)
			_add_mesh(jaw, jaw_m, _mats["bone"], Vector3(0.0, -0.04, 0.16), Vector3.ZERO, "JawBox")
			var fang := CylinderMesh.new()
			fang.top_radius = 0.004
			fang.bottom_radius = 0.028
			fang.height = 0.11
			for tf in range(3):
				_add_mesh(jaw, fang, _mats["tooth"], Vector3(-0.1 + float(tf) * 0.1, 0.06, 0.28), Vector3.ZERO, "Tooth_%d" % tf)

		CreatureKind.MUMMY_HAND:
			# Bandaged skeletal forearm & 4 clawing fingers reaching out of the river.
			var arm := CylinderMesh.new()
			arm.top_radius = 0.11
			arm.bottom_radius = 0.14
			arm.height = 1.15
			_add_mesh(root, arm, _mats["linen"], Vector3(0.0, 0.2, 0.0), Vector3.ZERO, "Forearm")
			var palm := BoxMesh.new()
			palm.size = Vector3(0.34, 0.28, 0.12)
			_add_mesh(root, palm, _mats["linen"], Vector3(0.0, 0.85, 0.0), Vector3.ZERO, "Palm")

			var finger_mesh := CapsuleMesh.new()
			finger_mesh.radius = 0.036
			finger_mesh.height = 0.36
			for fi in range(4):
				var f_pivot := Node3D.new()
				f_pivot.name = "Finger_%d" % fi
				f_pivot.position = Vector3(-0.12 + float(fi) * 0.08, 0.98, 0.0)
				root.add_child(f_pivot)
				_add_mesh(f_pivot, finger_mesh, _mats["bone"], Vector3(0.0, 0.16, 0.0), Vector3.ZERO, "FingerMesh")
				fingers.append(f_pivot)

	var init_angle := rng.randf_range(0.0, TAU)
	var radius_x := rng.randf_range(swim_radius_min, swim_radius_max)
	var radius_z := rng.randf_range(swim_radius_min + 2.0, swim_radius_max + 4.5)
	var orbit_speed := rng.randf_range(0.32, 0.85) * (1.0 if rng.randf() > 0.5 else -1.0)
	if kind == CreatureKind.SKULL_FISH:
		orbit_speed *= 1.45
	elif kind == CreatureKind.MUMMY_HAND:
		orbit_speed *= 0.45

	var sc := rng.randf_range(0.85, 1.32)
	root.scale = Vector3.ONE * sc

	return {
		"root": root,
		"kind": kind,
		"jaw": jaw,
		"segments": segments,
		"fingers": fingers,
		"init_angle": init_angle,
		"orbit_angle": init_angle,
		"radius_x": radius_x,
		"radius_z": radius_z,
		"orbit_speed": orbit_speed,
		"phase": rng.randf_range(0.0, TAU),
		"side_bias": 1.0 if (idx % 2 == 0) else -1.0,
		"target_idx": -1,
		"gib_idx": -1,
		"rip_dir": Vector3.RIGHT,
		"latch_offset": Vector3.ZERO,
	}


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _ensure_materials() -> void:
	if not _mats.is_empty():
		return

	var croc := StandardMaterial3D.new()
	croc.albedo_color = Color(0.09, 0.24, 0.17, 1.0)
	croc.roughness = 0.55
	croc.metallic = 0.15
	_mats["croc_scale"] = croc

	var eel := StandardMaterial3D.new()
	eel.albedo_color = Color(0.06, 0.11, 0.16, 1.0)
	eel.roughness = 0.32
	eel.metallic = 0.2
	_mats["eel_dark"] = eel

	var bone := StandardMaterial3D.new()
	bone.albedo_color = Color(0.82, 0.77, 0.64, 1.0)
	bone.roughness = 0.65
	_mats["bone"] = bone

	var linen := StandardMaterial3D.new()
	linen.albedo_color = Color(0.68, 0.61, 0.45, 1.0)
	linen.roughness = 0.88
	_mats["linen"] = linen

	var tooth := StandardMaterial3D.new()
	tooth.albedo_color = Color(0.95, 0.92, 0.84, 1.0)
	tooth.roughness = 0.35
	_mats["tooth"] = tooth

	var eye_glow := StandardMaterial3D.new()
	eye_glow.albedo_color = Color(0.25, 1.0, 0.85, 1.0)
	eye_glow.emission_enabled = true
	eye_glow.emission = Color(0.18, 0.98, 0.82, 1.0)
	eye_glow.emission_energy_multiplier = 3.2
	_mats["eye_glow"] = eye_glow

	var amber_glow := StandardMaterial3D.new()
	amber_glow.albedo_color = Color(1.0, 0.68, 0.12, 1.0)
	amber_glow.emission_enabled = true
	amber_glow.emission = Color(1.0, 0.55, 0.08, 1.0)
	amber_glow.emission_energy_multiplier = 3.5
	_mats["amber_glow"] = amber_glow

	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.88, 0.68, 0.54, 1.0)
	skin.roughness = 0.72
	_mats["skin"] = skin

	var ichor := StandardMaterial3D.new()
	ichor.albedo_color = Color(0.88, 0.03, 0.05, 1.0)
	ichor.emission_enabled = true
	ichor.emission = Color(0.75, 0.02, 0.04, 1.0)
	ichor.emission_energy_multiplier = 1.8
	ichor.roughness = 0.2
	_mats["ichor"] = ichor
