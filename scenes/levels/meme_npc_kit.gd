extends RefCounted

## Unified 12-Character Meme NPC Framework (Godot 4.6.1-stable / Jolt-safe).
##
## Public Factory & Metadata API:
##   - spawn_meme_npc(parent, level_ref, pos, npc_id, cfg = {}) -> Node3D
##   - get_all_npc_ids() -> PackedStringArray
##   - get_npc_meta(npc_id) -> Dictionary
##
## Delegates 3D model construction via dynamic `load(...)` to:
##   - meme_npc_models_a.gd: jebediah_kerman, long_john_silver, tazerface_420, hex_head_glitch
##   - meme_npc_models_b.gd: draxx_sklounst_duo, wololo_monk, oil_can_maniac, buff_shrek
##   - meme_npc_models_c.gd: ram_ranch_cowboys, rubber_johnny, mustard_dog_sage, jabba_trump_vance
##
## Full combat & physics parity with AdvancedEnemyBase / themed_level_monster.gd:
##   - Groups: "themed_monsters", "cast_puntable", "young_melee_target", "meme_npcs"
##   - API: set_player(p), reset_monster(), reset_npc(), receive_cast_punt(impulse),
##          receive_young_melee_hit(hit_dir, damage, knockback_force),
##          take_melee_hit(hit_dir, damage, knockback_force)
##   - Jolt-safe ground snapping (2-frame settle), off-path Ring-Out ragdoll,
##     floating 3D nameplate + speech callout Label3D, and 12 bespoke attacks.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

const MODEL_PACK_A := "res://scenes/levels/meme_npc_models_a.gd"
const MODEL_PACK_B := "res://scenes/levels/meme_npc_models_b.gd"
const MODEL_PACK_C := "res://scenes/levels/meme_npc_models_c.gd"


# ==============================================================================
#  PUBLIC STATIC REGISTRY & FACTORY
# ==============================================================================

static func get_all_npc_ids() -> PackedStringArray:
	return MemeUtil.get_all_ids()


static func get_npc_meta(npc_id: String) -> Dictionary:
	return MemeUtil.get_npc_data(npc_id)


static func spawn_meme_npc(
	parent: Node3D,
	level_ref: Node,
	pos: Vector3,
	npc_id: String,
	cfg: Dictionary = {}
) -> Node3D:
	var norm_id := MemeUtil.normalize_id(npc_id)
	var meta := MemeUtil.get_npc_data(norm_id)
	var npc := MemeNpcNode.new()
	var display_name := str(cfg.get("name", meta.get("display_name", norm_id)))
	npc.name = "MemeNpc_" + display_name.replace(" ", "").replace("&", "And").replace(".", "")
	if is_instance_valid(parent):
		parent.add_child(npc)
	npc.setup_meme_npc(level_ref, pos, norm_id, cfg)
	return npc


# ==============================================================================
#  SHARED METADATA, MODEL LOADER & VISUAL HELPERS
# ==============================================================================

class MemeUtil:
	static func get_all_ids() -> PackedStringArray:
		return PackedStringArray([
			"jebediah_kerman",
			"long_john_silver",
			"tazerface_420",
			"hex_head_glitch",
			"draxx_sklounst_duo",
			"wololo_monk",
			"oil_can_maniac",
			"buff_shrek",
			"ram_ranch_cowboys",
			"rubber_johnny",
			"mustard_dog_sage",
			"jabba_trump_vance",
		])

	static func normalize_id(raw_id: String) -> String:
		var k := raw_id.strip_edges().to_lower()
		if k in get_all_ids():
			return k
		return "jebediah_kerman"

	static func get_npc_data(npc_id: String) -> Dictionary:
		var k := normalize_id(npc_id)
		match k:
			"jebediah_kerman":
				return {
					"id": k,
					"display_name": "Jebediah Kerman",
					"model_pack": MODEL_PACK_A,
					"accent": Color(1.0, 0.56, 0.14),
					"callout": "MOAR BOOSTERS!",
					"hp": 2,
					"detect_radius": 15.0,
					"hover_height": 1.25,
					"nameplate_y": 2.45,
					"ragdoll_mass": 3.4,
				}
			"long_john_silver":
				return {
					"id": k,
					"display_name": "Long John Silver",
					"model_pack": MODEL_PACK_A,
					"accent": Color(0.92, 0.72, 0.22),
					"callout": "UP ANCHOR!",
					"hp": 2,
					"detect_radius": 17.5,
					"hover_height": 0.0,
					"nameplate_y": 2.55,
					"ragdoll_mass": 4.4,
				}
			"tazerface_420":
				return {
					"id": k,
					"display_name": "Tazerface 420",
					"model_pack": MODEL_PACK_A,
					"accent": Color(0.84, 0.22, 1.0),
					"callout": "FACE THE RIFF!",
					"hp": 2,
					"detect_radius": 15.5,
					"hover_height": 0.0,
					"nameplate_y": 2.55,
					"ragdoll_mass": 4.0,
				}
			"hex_head_glitch":
				return {
					"id": k,
					"display_name": "Hex-Head Glitch",
					"model_pack": MODEL_PACK_A,
					"accent": Color(0.18, 0.96, 1.0),
					"callout": "0xHEX_BOING!",
					"hp": 2,
					"detect_radius": 15.0,
					"hover_height": 1.05,
					"nameplate_y": 2.55,
					"ragdoll_mass": 3.2,
				}
			"draxx_sklounst_duo":
				return {
					"id": k,
					"display_name": "Draxx Sklounst Duo",
					"model_pack": MODEL_PACK_B,
					"accent": Color(0.96, 0.36, 0.18),
					"callout": "WE GONNA DRAXX THEM SKLOUNST!",
					"hp": 3,
					"detect_radius": 14.5,
					"hover_height": 0.0,
					"nameplate_y": 2.65,
					"ragdoll_mass": 5.2,
				}
			"wololo_monk":
				return {
					"id": k,
					"display_name": "Wololo Monk",
					"model_pack": MODEL_PACK_B,
					"accent": Color(0.28, 0.62, 1.0),
					"callout": "WOLOLO!",
					"hp": 2,
					"detect_radius": 18.0,
					"hover_height": 0.0,
					"nameplate_y": 2.55,
					"ragdoll_mass": 3.6,
				}
			"oil_can_maniac":
				return {
					"id": k,
					"display_name": "Oil Can Maniac",
					"model_pack": MODEL_PACK_B,
					"accent": Color(1.0, 0.42, 0.08),
					"callout": "HEHEHE! SLIP & FRY!",
					"hp": 2,
					"detect_radius": 16.5,
					"hover_height": 0.0,
					"nameplate_y": 2.50,
					"ragdoll_mass": 3.8,
				}
			"buff_shrek":
				return {
					"id": k,
					"display_name": "Buff Shrek",
					"model_pack": MODEL_PACK_B,
					"accent": Color(0.46, 0.86, 0.22),
					"callout": "THIS IS MY SWAMP!",
					"hp": 3,
					"detect_radius": 15.5,
					"hover_height": 0.0,
					"nameplate_y": 2.95,
					"ragdoll_mass": 6.2,
				}
			"ram_ranch_cowboys":
				return {
					"id": k,
					"display_name": "Ram Ranch Cowboys",
					"model_pack": MODEL_PACK_C,
					"accent": Color(1.0, 0.84, 0.20),
					"callout": "18 COWBOYS!",
					"hp": 3,
					"detect_radius": 16.5,
					"hover_height": 0.0,
					"nameplate_y": 2.75,
					"ragdoll_mass": 5.4,
				}
			"rubber_johnny":
				return {
					"id": k,
					"display_name": "Rubber Johnny",
					"model_pack": MODEL_PACK_C,
					"accent": Color(0.82, 0.96, 0.72),
					"callout": "*MANIC RATTLE*",
					"hp": 2,
					"detect_radius": 15.0,
					"hover_height": 0.0,
					"nameplate_y": 2.35,
					"ragdoll_mass": 3.5,
				}
			"mustard_dog_sage":
				return {
					"id": k,
					"display_name": "Mustard Dog Sage",
					"model_pack": MODEL_PACK_C,
					"accent": Color(1.0, 0.86, 0.14),
					"callout": "BLESSED MUSTARD!",
					"hp": 2,
					"detect_radius": 18.0,
					"hover_height": 0.0,
					"nameplate_y": 2.55,
					"ragdoll_mass": 3.8,
				}
			"jabba_trump_vance":
				return {
					"id": k,
					"display_name": "Jabba Trump & Vance",
					"model_pack": MODEL_PACK_C,
					"accent": Color(1.0, 0.74, 0.16),
					"callout": "YUGE TARIFFS!",
					"hp": 4,
					"detect_radius": 15.5,
					"hover_height": 0.0,
					"nameplate_y": 3.45,
					"ragdoll_mass": 9.0,
				}
			_:
				return {
					"id": k,
					"display_name": "Meme Legend",
					"model_pack": MODEL_PACK_A,
					"accent": Color(1.0, 0.75, 0.2),
					"callout": "MEME ATTACK!",
					"hp": 2,
					"detect_radius": 15.0,
					"hover_height": 0.0,
					"nameplate_y": 2.5,
					"ragdoll_mass": 4.0,
				}

	static func make_mat(
		albedo: Color,
		rough: float = 0.52,
		metal: float = 0.12,
		emit_col: Color = Color(0.0, 0.0, 0.0, 1.0),
		emit_energy: float = 0.0,
		alpha: float = 1.0,
		unshaded: bool = false
	) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(albedo.r, albedo.g, albedo.b, alpha)
		m.roughness = rough
		m.metallic = metal
		if emit_energy > 0.001:
			m.emission_enabled = true
			m.emission = emit_col
			m.emission_energy_multiplier = emit_energy
		if unshaded:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if alpha < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m

	static func add_mesh(
		parent: Node3D,
		mesh: Mesh,
		mat: Material,
		pos: Vector3 = Vector3.ZERO,
		rot_deg: Vector3 = Vector3.ZERO,
		scl: Vector3 = Vector3.ONE,
		node_name: String = "Part"
	) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.name = node_name
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = pos
		mi.rotation_degrees = rot_deg
		mi.scale = scl
		parent.add_child(mi)
		return mi

	static func load_or_fallback_model(npc_id: String, meta: Dictionary) -> Node3D:
		var pack_path := str(meta.get("model_pack", MODEL_PACK_A))
		if ResourceLoader.exists(pack_path):
			var script_res: Variant = load(pack_path)
			if script_res != null and script_res.has_method("build_model"):
				var built: Variant = script_res.call("build_model", npc_id)
				if built is Node3D and is_instance_valid(built):
					return built as Node3D
		return _build_fallback_model(npc_id, meta)

	static func _build_fallback_model(npc_id: String, meta: Dictionary) -> Node3D:
		var root := Node3D.new()
		root.name = "FallbackModel_" + npc_id
		var anim := Node3D.new()
		anim.name = "AnimRoot"
		root.add_child(anim)

		var accent: Color = meta.get("accent", Color(1.0, 0.72, 0.20))
		var body_mat := make_mat(accent, 0.48, 0.14)
		var trim_mat := make_mat(accent.lightened(0.32), 0.35, 0.25, accent, 0.35)
		var dark_mat := make_mat(Color(0.14, 0.14, 0.18), 0.55, 0.25)

		var torso_mesh := CapsuleMesh.new()
		torso_mesh.radius = 0.42
		torso_mesh.height = 1.25
		add_mesh(anim, torso_mesh, body_mat, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3.ONE, "Torso")

		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.34
		head_mesh.height = 0.68
		add_mesh(anim, head_mesh, trim_mat, Vector3(0.0, 1.72, 0.0), Vector3.ZERO, Vector3.ONE, "Head")

		for sx in [-1.0, 1.0]:
			var arm := Node3D.new()
			arm.name = "LeftArm" if sx < 0.0 else "RightArm"
			arm.position = Vector3(float(sx) * 0.54, 1.22, 0.0)
			anim.add_child(arm)
			var arm_mesh := CapsuleMesh.new()
			arm_mesh.radius = 0.14
			arm_mesh.height = 0.68
			add_mesh(arm, arm_mesh, dark_mat, Vector3(0.0, -0.22, 0.0))

		var prop := Node3D.new()
		prop.name = "PropNode"
		prop.position = Vector3(0.58, 1.10, 0.25)
		anim.add_child(prop)
		add_mesh(prop, HighPolyMeshKit.make_beveled_box(Vector3(0.22, 0.65, 0.22), 0.04), trim_mat)
		return root


# ==============================================================================
#  HAZARD SUB-NODES (PROJECTILES, SHOCKWAVES, OIL PUDDLES, LASSO, SIDEKICK)
# ==============================================================================

class MemeProjectile extends Node3D:
	## Unified projectile for Long John Silver (cannonball), Wololo Monk (holy orb),
	## and Mustard Dog Sage (bouncy cast-puntable giant hotdog).
	var _owner_npc: Node3D = null
	var _level_ref: Node = null
	var _player: Node3D = null
	var _kind: String = "cannonball"
	var _vel: Vector3 = Vector3.ZERO
	var _gravity: float = 18.0
	var _radius: float = 0.55
	var _bouncy: bool = false
	var _rolling: bool = false
	var _homing: float = 0.0
	var _knockback: float = 26.0
	var _lifetime: float = 4.5
	var _reflected: bool = false
	var _spin_axis: Vector3 = Vector3(1.0, 0.2, 0.3).normalized()
	var _visual: Node3D = null

	func setup(
		owner_npc: Node3D,
		level_ref: Node,
		player_node: Node3D,
		spawn_pos: Vector3,
		init_vel: Vector3,
		kind: String
	) -> void:
		_owner_npc = owner_npc
		_level_ref = level_ref
		_player = player_node
		_kind = kind
		_vel = init_vel
		global_position = spawn_pos

		if not is_in_group("cast_puntable"):
			add_to_group("cast_puntable")

		_visual = Node3D.new()
		_visual.name = "ProjVisual"
		add_child(_visual)

		match _kind:
			"cannonball":
				_gravity = 24.0
				_radius = 0.56
				_rolling = true
				_knockback = 31.0
				_lifetime = 5.2
				var brass_mat := MemeUtil.make_mat(Color(0.22, 0.20, 0.16), 0.32, 0.82)
				var rim_mat := MemeUtil.make_mat(Color(0.88, 0.68, 0.22), 0.28, 0.85)
				var spark_mat := MemeUtil.make_mat(Color(1.0, 0.55, 0.12), 0.2, 0.0, Color(1.0, 0.45, 0.06), 3.0)
				var sph := SphereMesh.new()
				sph.radius = _radius
				sph.height = _radius * 2.0
				MemeUtil.add_mesh(_visual, sph, brass_mat)
				MemeUtil.add_mesh(_visual, HighPolyMeshKit.make_torus(_radius * 0.96, 0.06, 18, 8), rim_mat)
				var fuse := SphereMesh.new()
				fuse.radius = 0.14
				fuse.height = 0.28
				MemeUtil.add_mesh(_visual, fuse, spark_mat, Vector3(0.0, _radius + 0.08, 0.0))
			"holy_orb":
				_gravity = 0.0
				_radius = 0.52
				_homing = 2.6
				_knockback = 18.0
				_lifetime = 4.6
				var core_mat := MemeUtil.make_mat(Color(0.28, 0.68, 1.0), 0.15, 0.1, Color(0.95, 0.22, 0.22), 2.8, 0.92, true)
				var halo_mat := MemeUtil.make_mat(Color(1.0, 0.26, 0.24), 0.2, 0.0, Color(0.25, 0.65, 1.0), 2.4, 0.72, true)
				var sph := SphereMesh.new()
				sph.radius = 0.40
				sph.height = 0.80
				MemeUtil.add_mesh(_visual, sph, core_mat)
				MemeUtil.add_mesh(_visual, HighPolyMeshKit.make_torus(0.56, 0.06, 20, 8), halo_mat)
				MemeUtil.add_mesh(_visual, HighPolyMeshKit.make_torus(0.56, 0.06, 20, 8), halo_mat, Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
			"mustard_hotdog":
				_gravity = 21.0
				_radius = 0.62
				_bouncy = true
				_knockback = 23.0
				_lifetime = 6.0
				var bun_mat := MemeUtil.make_mat(Color(0.86, 0.64, 0.34), 0.72, 0.04)
				var dog_mat := MemeUtil.make_mat(Color(0.76, 0.26, 0.16), 0.42, 0.08)
				var mus_mat := MemeUtil.make_mat(Color(1.0, 0.86, 0.12), 0.25, 0.05, Color(1.0, 0.84, 0.08), 1.25)
				var bun := CapsuleMesh.new()
				bun.radius = 0.30
				bun.height = 1.45
				MemeUtil.add_mesh(_visual, bun, bun_mat, Vector3(0.0, -0.05, 0.0), Vector3(0.0, 0.0, 90.0))
				var dog := CapsuleMesh.new()
				dog.radius = 0.21
				dog.height = 1.65
				MemeUtil.add_mesh(_visual, dog, dog_mat, Vector3(0.0, 0.12, 0.0), Vector3(0.0, 0.0, 90.0))
				for i in range(-2, 3):
					var squig := SphereMesh.new()
					squig.radius = 0.11
					squig.height = 0.18
					MemeUtil.add_mesh(_visual, squig, mus_mat, Vector3(float(i) * 0.24, 0.32, (0.09 if i % 2 == 0 else -0.09)))
			_:
				var sph := SphereMesh.new()
				sph.radius = _radius
				sph.height = _radius * 2.0
				MemeUtil.add_mesh(_visual, sph, MemeUtil.make_mat(Color(1.0, 0.6, 0.15)))

	func receive_cast_punt(impulse: Vector3) -> bool:
		if _reflected:
			return false
		_reflected = true
		_lifetime = maxf(_lifetime, 3.0)
		var launch := impulse.limit_length(28.0)
		if is_instance_valid(_owner_npc):
			var to_owner := _owner_npc.global_position + Vector3(0.0, 1.0, 0.0) - global_position
			if to_owner.length_squared() > 0.25:
				launch = to_owner.normalized() * clampf(impulse.length(), 18.0, 28.0) + Vector3.UP * 4.5
		_vel = launch
		if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
			var tag := "HOTDOG RETURNED!" if _kind == "mustard_hotdog" else "RETURN TO SENDER!"
			_player.trigger_trick_callout(tag, 1.5)
		return true

	func _sample_y(pos: Vector3) -> float:
		if is_instance_valid(_level_ref):
			if _level_ref.has_method("sample_ground_y"):
				var y := float(_level_ref.sample_ground_y(pos))
				if is_finite(y) and y > -500.0:
					return y
			elif _level_ref.has_method("sample_surface_y"):
				var y := float(_level_ref.sample_surface_y(pos.x, pos.z))
				if is_finite(y) and y > -500.0:
					return y
		return -9999.0

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_lifetime -= delta
		if _lifetime <= 0.0:
			queue_free()
			return

		if _homing > 0.0 and not _reflected and is_instance_valid(_player):
			var t_var: Variant = _player.get("torso")
			if t_var is RigidBody3D and is_instance_valid(t_var):
				var to_p := ((t_var as RigidBody3D).global_position + Vector3(0.0, 0.3, 0.0)) - global_position
				if to_p.length_squared() > 0.25:
					var spd := maxf(6.5, _vel.length())
					var desired := to_p.normalized() * spd
					_vel = _vel.lerp(desired, clampf(_homing * delta, 0.0, 1.0))

		_vel.y -= _gravity * delta
		global_position += _vel * delta

		if is_instance_valid(_visual):
			_visual.rotate(_spin_axis, delta * (9.5 if _bouncy else 6.5))

		if _rolling or _bouncy:
			var gy := _sample_y(global_position)
			if gy > -9000.0 and global_position.y <= gy + _radius:
				global_position.y = gy + _radius
				if _bouncy:
					_vel.y = maxf(6.2, absf(_vel.y) * 0.78)
				else:
					_vel.y = maxf(0.0, -_vel.y * 0.25)

		if _reflected:
			if is_instance_valid(_owner_npc) and global_position.distance_to(_owner_npc.global_position + Vector3(0.0, 1.0, 0.0)) <= _radius + 1.25:
				if _owner_npc.has_method("receive_cast_punt"):
					_owner_npc.call("receive_cast_punt", _vel.normalized() * 18.0 + Vector3.UP * 8.0)
				queue_free()
			return

		if not is_instance_valid(_player):
			return
		for prop in ["torso", "broken_shin", "giant_foot", "giant_thigh"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if not rb.visible or rb.freeze:
					continue
				if global_position.distance_to(rb.global_position) <= _radius + 0.62:
					_on_hit_player(rb)
					queue_free()
					return

	func _on_hit_player(target_rb: RigidBody3D) -> void:
		var push_dir := Vector3(_vel.x, 0.0, _vel.z)
		if push_dir.length_squared() < 0.01:
			push_dir = Vector3(0.0, 0.0, 1.0)
		else:
			push_dir = push_dir.normalized()

		var up_boost := 0.44 if _kind != "holy_orb" else 0.30
		var imp := (push_dir + Vector3(0.0, up_boost, 0.0)).normalized() * _knockback
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze and imp.is_finite():
					rb.sleeping = false
					rb.apply_central_impulse(imp * (0.72 if rb != target_rb else 1.0))
					if _kind == "holy_orb":
						rb.angular_velocity += Vector3(randf_range(-5.0, 5.0), 10.5, randf_range(-5.0, 5.0))
		if _kind == "holy_orb" and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("WOLOLO'D! (BLUE -> RED!)", 1.5)
		if _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(target_rb.global_position, 11, 3.6)
		if _player.has_method("take_hazard_damage"):
			_player.take_hazard_damage("moving_obstacle")
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_patrol_bonk"):
			am.play_patrol_bonk()


class ShockwaveRingHazard extends Node3D:
	## Expanding shockwave ring for Tazerface 420 (guitar riff) and Jabba Trump (belly slam).
	var _player: Node3D = null
	var _max_radius: float = 7.5
	var _expand_speed: float = 13.0
	var _radius: float = 0.6
	var _knockback: float = 28.0
	var _up_boost: float = 0.45
	var _hit_done: bool = false
	var _ring_mesh: MeshInstance3D = null
	var _mat: StandardMaterial3D = null

	func setup(
		player_node: Node3D,
		origin: Vector3,
		col: Color,
		max_radius: float,
		expand_speed: float,
		knockback: float,
		up_boost: float = 0.45
	) -> void:
		_player = player_node
		_max_radius = maxf(2.0, max_radius)
		_expand_speed = maxf(4.0, expand_speed)
		_knockback = knockback
		_up_boost = up_boost
		global_position = origin

		_mat = MemeUtil.make_mat(col, 0.15, 0.0, col, 3.2, 0.88, true)
		_ring_mesh = MemeUtil.add_mesh(self, HighPolyMeshKit.make_torus(1.0, 0.14, 28, 10), _mat)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_radius += _expand_speed * delta
		var t := clampf(_radius / _max_radius, 0.0, 1.0)
		if is_instance_valid(_ring_mesh):
			_ring_mesh.scale = Vector3(_radius, 1.0 + (1.0 - t) * 0.8, _radius)
		if _mat != null:
			_mat.albedo_color.a = clampf((1.0 - t) * 0.92, 0.0, 1.0)

		if not _hit_done and is_instance_valid(_player):
			var torso_var: Variant = _player.get("torso")
			if torso_var is RigidBody3D and is_instance_valid(torso_var):
				var rb := torso_var as RigidBody3D
				if rb.visible and not rb.freeze:
					var diff := rb.global_position - global_position
					var hdist := Vector2(diff.x, diff.z).length()
					if absf(hdist - _radius) <= 0.95 and absf(diff.y) <= 1.85:
						_hit_done = true
						var out_dir := Vector3(diff.x, 0.0, diff.z)
						out_dir = out_dir.normalized() if out_dir.length_squared() > 0.01 else Vector3(0.0, 0.0, 1.0)
						var imp := (out_dir + Vector3(0.0, _up_boost, 0.0)).normalized() * _knockback
						for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
							var c: Variant = _player.get(prop)
							if c is RigidBody3D and is_instance_valid(c):
								var prb := c as RigidBody3D
								if prb.visible and not prb.freeze and imp.is_finite():
									prb.sleeping = false
									prb.apply_central_impulse(imp * (0.72 if prb != rb else 1.0))
						if _player.has_method("spawn_red_burst"):
							_player.spawn_red_burst(rb.global_position, 12, 3.8)
						if _player.has_method("take_hazard_damage"):
							_player.take_hazard_damage("moving_obstacle")
						var am := get_node_or_null("/root/AudioManager")
						if am != null and am.has_method("play_patrol_bonk"):
							am.play_patrol_bonk()

		if _radius >= _max_radius:
			queue_free()


class OilPuddleHazard extends Node3D:
	## Flaming oil slick dropped by Oil Can Maniac — triggers hot-foot hop + slick slide!
	var _player: Node3D = null
	var _radius: float = 2.15
	var _lifetime: float = 6.5
	var _hop_cd: float = 0.0
	var _flames: Array[MeshInstance3D] = []
	var _time: float = 0.0

	func setup(player_node: Node3D, pos: Vector3, radius: float = 2.15, duration: float = 6.5) -> void:
		_player = player_node
		_radius = maxf(1.2, radius)
		_lifetime = maxf(2.0, duration)
		global_position = pos + Vector3(0.0, 0.04, 0.0)

		var oil_mat := MemeUtil.make_mat(Color(0.06, 0.05, 0.08), 0.08, 0.85, Color(0.28, 0.08, 0.34), 0.35, 0.94)
		var disc := CylinderMesh.new()
		disc.top_radius = _radius
		disc.bottom_radius = _radius * 1.04
		disc.height = 0.07
		disc.radial_segments = 24
		MemeUtil.add_mesh(self, disc, oil_mat)

		var ring_mat := MemeUtil.make_mat(Color(1.0, 0.42, 0.08), 0.15, 0.0, Color(1.0, 0.32, 0.04), 2.8, 0.85, true)
		MemeUtil.add_mesh(self, HighPolyMeshKit.make_torus(_radius * 0.92, 0.055, 24, 8), ring_mat, Vector3(0.0, 0.06, 0.0))

		var flame_mat := MemeUtil.make_mat(Color(1.0, 0.56, 0.10), 0.2, 0.0, Color(1.0, 0.36, 0.04), 3.0, 0.82, true)
		for i in range(6):
			var ang := float(i) * (TAU / 6.0)
			var r := _radius * (0.45 if i % 2 == 0 else 0.72)
			var cone := CylinderMesh.new()
			cone.top_radius = 0.02
			cone.bottom_radius = 0.22
			cone.height = 0.65
			cone.radial_segments = 8
			var f := MemeUtil.add_mesh(self, cone, flame_mat, Vector3(cos(ang) * r, 0.34, sin(ang) * r))
			_flames.append(f)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_time += delta
		_lifetime -= delta
		if _hop_cd > 0.0:
			_hop_cd = maxf(0.0, _hop_cd - delta)
		if _lifetime <= 0.0:
			queue_free()
			return

		for i in range(_flames.size()):
			var f := _flames[i]
			if is_instance_valid(f):
				var flick := 0.75 + 0.45 * sin(_time * 18.0 + float(i) * 1.7)
				f.scale = Vector3(1.0, flick, 1.0)

		if _hop_cd > 0.0 or not is_instance_valid(_player):
			return
		var torso_var: Variant = _player.get("torso")
		if torso_var is RigidBody3D and is_instance_valid(torso_var):
			var rb := torso_var as RigidBody3D
			if not rb.visible or rb.freeze:
				return
			var diff := rb.global_position - global_position
			var hdist := Vector2(diff.x, diff.z).length()
			if hdist <= _radius + 0.35 and diff.y >= -0.4 and diff.y <= 1.65:
				_hop_cd = 0.72
				var slide_dir := Vector3(rb.linear_velocity.x, 0.0, rb.linear_velocity.z)
				if slide_dir.length_squared() < 0.25:
					slide_dir = Vector3(randf_range(-1.0, 1.0), 0.0, 0.8)
				slide_dir = slide_dir.normalized()
				var hop_imp := Vector3(slide_dir.x * 13.5, 14.5, slide_dir.z * 13.5)
				for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
					var c: Variant = _player.get(prop)
					if c is RigidBody3D and is_instance_valid(c):
						var prb := c as RigidBody3D
						if prb.visible and not prb.freeze and hop_imp.is_finite():
							prb.sleeping = false
							prb.apply_central_impulse(hop_imp * (0.75 if prb != rb else 1.0))
				if _player.has_method("trigger_trick_callout"):
					_player.trigger_trick_callout("HOT FOOT! OIL SLICK!", 1.2)


# ==============================================================================
#  MAIN UNIFIED MEME NPC NODE (ALL 12 ATTACKS + JOLT PHYSICS + NAMEPLATE)
# ==============================================================================

class MemeNpcNode extends Node3D:
	enum NpcState {
		IDLE = 0,
		TELEGRAPH = 1,
		ATTACK = 2,
		RECOVER = 3,
	}

	@export var npc_id: String = "jebediah_kerman"
	@export var display_name: String = "Jebediah Kerman"
	@export var melee_max_hp: int = 2
	@export var detect_radius: float = 15.5
	@export var ragdoll_mass: float = 4.0
	@export var ragdoll_duration: float = 3.8

	var _level_ref: Node = null
	var _player: Node3D = null
	var _home_pos: Vector3 = Vector3.ZERO
	var _meta: Dictionary = {}
	var _accent_color: Color = Color(1.0, 0.72, 0.20)
	var _hover_height: float = 0.0

	var _visual_root: Node3D = null
	var _anim_root: Node3D = null
	var _left_arm: Node3D = null
	var _right_arm: Node3D = null
	var _prop_node: Node3D = null
	var _wheels_node: Node3D = null
	var _halo_rings: Node3D = null

	var _body: StaticBody3D = null
	var _body_layer: int = 1
	var _solid_radius: float = 0.78
	var _settle_frames: int = 2

	var _nameplate: Label3D = null
	var _speech_label: Label3D = null
	var _speech_timer: float = 0.0

	var _state: int = NpcState.IDLE
	var _state_timer: float = 0.0
	var _anim_time: float = 0.0
	var _phase: float = 0.0
	var _is_dead: bool = false
	var _falling_to_death: bool = false
	var _melee_hp: int = 2
	var _hit_recoil_timer: float = 0.0
	var _knock_timer: float = 0.0
	var _knock_vel: Vector3 = Vector3.ZERO
	var _attack_hit_cd: float = 0.0
	var _slam_cd: float = 0.0

	# Attack-specific runtime state
	var _attack_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
	var _attack_origin: Vector3 = Vector3.ZERO
	var _attack_target: Vector3 = Vector3.ZERO
	var _attack_fired: bool = false
	var _attack_sub_timer: float = 0.0
	var _lasso_beam: MeshInstance3D = null
	var _strobe_cone: MeshInstance3D = null
	var _sidekick_node: Node3D = null
	var _sidekick_hit_done: bool = false
	var _active_hazards: Array[Node] = []

	var _ragdoll_body: RigidBody3D = null
	var _ragdoll_timer: float = 0.0
	var _flash_active: bool = false
	var _flash_mat: StandardMaterial3D = null
	var _orig_materials: Dictionary = {}

	func _ready() -> void:
		_register_groups()

	func _exit_tree() -> void:
		_clear_active_hazards()
		_cleanup_ragdoll()

	func _register_groups() -> void:
		for grp in ["themed_monsters", "cast_puntable", "young_melee_target", "meme_npcs"]:
			if not is_in_group(grp):
				add_to_group(grp)

	func setup_meme_npc(level_node: Node, pos: Vector3, id: String, cfg: Dictionary) -> void:
		_level_ref = level_node
		npc_id = MemeUtil.normalize_id(id)
		_meta = MemeUtil.get_npc_data(npc_id)
		display_name = str(cfg.get("name", _meta.get("display_name", npc_id)))
		_accent_color = _meta.get("accent", Color(1.0, 0.72, 0.20))
		melee_max_hp = maxi(1, int(cfg.get("melee_hp", _meta.get("hp", 2))))
		detect_radius = maxf(6.0, float(cfg.get("detect_radius", _meta.get("detect_radius", 15.5))))
		ragdoll_mass = maxf(1.5, float(cfg.get("ragdoll_mass", _meta.get("ragdoll_mass", 4.0))))
		_hover_height = maxf(0.0, float(cfg.get("hover_height", _meta.get("hover_height", 0.0))))

		_home_pos = pos
		_melee_hp = melee_max_hp
		_phase = randf_range(0.0, TAU)
		_settle_frames = 2
		if is_inside_tree():
			global_position = pos
		else:
			position = pos
		_register_groups()

		var model := MemeUtil.load_or_fallback_model(npc_id, _meta)
		_install_visual(model)
		_build_labels()
		_build_attack_attachments()
		reset_monster()

	func _install_visual(visual: Node3D) -> void:
		if is_instance_valid(_visual_root):
			_visual_root.queue_free()
		_visual_root = visual
		add_child(_visual_root)

		_anim_root = _find_part("AnimRoot")
		if _anim_root == null:
			_anim_root = _visual_root
		_left_arm = _find_part("LeftArm")
		_right_arm = _find_part("RightArm")
		_prop_node = _find_part("PropNode")
		_wheels_node = _find_part("Wheels")
		_halo_rings = _find_part("HaloRings")

		_build_collision_body()

	func _find_part(part_name: String) -> Node3D:
		if not is_instance_valid(_visual_root):
			return null
		var found := _visual_root.find_child(part_name, true, false)
		return found as Node3D if found is Node3D else null

	func _build_collision_body() -> void:
		if is_instance_valid(_body):
			_body.queue_free()
		_body = StaticBody3D.new()
		_body.name = "MemeNpcCollider"
		_body.collision_layer = _body_layer
		_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.70
		pmat.bounce = 0.18
		_body.physics_material_override = pmat
		var count := ExactColliderBuilder.populate_exact_colliders(_body, _visual_root, 0.16, 16)
		var aabb := _compute_visual_aabb(_visual_root)
		_solid_radius = clampf(maxf(aabb.size.x, aabb.size.z) * 0.48, 0.48, 2.35)
		if count == 0:
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(aabb.size.x, 0.72), maxf(aabb.size.y, 1.15), maxf(aabb.size.z, 0.72))
			var cs := CollisionShape3D.new()
			cs.shape = box
			cs.position = Vector3(aabb.get_center().x, maxf(aabb.get_center().y, box.size.y * 0.5), aabb.get_center().z)
			_body.add_child(cs)
		add_child(_body)

	func _compute_visual_aabb(root: Node3D) -> AABB:
		var result := AABB()
		var first := true
		if not is_instance_valid(root):
			return result
		var stack: Array[Node] = [root]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			for c in n.get_children():
				stack.append(c)
			if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
				var mi := n as MeshInstance3D
				var rel := _relative_xform(mi, self)
				var box := rel * mi.mesh.get_aabb()
				if first:
					result = box
					first = false
				else:
					result = result.merge(box)
		return result

	func _relative_xform(node: Node3D, ancestor: Node3D) -> Transform3D:
		var xf := Transform3D.IDENTITY
		var cur: Node = node
		while cur != null and cur != ancestor:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		return xf

	func _build_labels() -> void:
		var ny := float(_meta.get("nameplate_y", 2.55))

		_nameplate = Label3D.new()
		_nameplate.name = "Nameplate"
		_nameplate.text = display_name
		_nameplate.font_size = 40
		_nameplate.outline_size = 12
		_nameplate.modulate = _accent_color.lightened(0.25)
		_nameplate.outline_modulate = Color(0.05, 0.05, 0.07, 0.95)
		_nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_nameplate.no_depth_test = false
		_nameplate.pixel_size = 0.0085
		_nameplate.position = Vector3(0.0, ny, 0.0)
		add_child(_nameplate)

		_speech_label = Label3D.new()
		_speech_label.name = "SpeechCallout"
		_speech_label.text = ""
		_speech_label.font_size = 52
		_speech_label.outline_size = 14
		_speech_label.modulate = Color(1.0, 0.98, 0.72)
		_speech_label.outline_modulate = Color(0.08, 0.04, 0.02, 0.98)
		_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_speech_label.pixel_size = 0.0095
		_speech_label.position = Vector3(0.0, ny + 0.56, 0.0)
		_speech_label.visible = false
		add_child(_speech_label)

	func _build_attack_attachments() -> void:
		if npc_id == "tazerface_420":
			var cone := CylinderMesh.new()
			cone.top_radius = 0.10
			cone.bottom_radius = 1.65
			cone.height = 6.5
			cone.radial_segments = 16
			var strobe_mat := MemeUtil.make_mat(Color(1.0, 0.98, 0.65), 0.1, 0.0, Color(1.0, 0.96, 0.55), 3.0, 0.34, true)
			_strobe_cone = MemeUtil.add_mesh(self, cone, strobe_mat, Vector3(0.0, 1.35, 3.45), Vector3(90.0, 0.0, 0.0), Vector3.ONE, "FlashlightStrobe")
			_strobe_cone.visible = false

		if npc_id == "ram_ranch_cowboys":
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.08
			cyl.bottom_radius = 0.08
			cyl.height = 1.0
			cyl.radial_segments = 10
			var lasso_mat := MemeUtil.make_mat(Color(1.0, 0.86, 0.18), 0.15, 0.3, Color(1.0, 0.82, 0.12), 3.0, 0.92, true)
			_lasso_beam = MemeUtil.add_mesh(self, cyl, lasso_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "GoldenLassoBeam")
			_lasso_beam.visible = false

		if npc_id == "jabba_trump_vance":
			var sk := Node3D.new()
			sk.name = "MiniSidekickVance"
			var suit_mat := MemeUtil.make_mat(Color(0.14, 0.20, 0.42), 0.50, 0.15)
			var tie_mat := MemeUtil.make_mat(Color(0.88, 0.14, 0.14), 0.40, 0.10)
			var skin_mat := MemeUtil.make_mat(Color(0.94, 0.78, 0.66), 0.62, 0.04)
			var body_m := CapsuleMesh.new()
			body_m.radius = 0.24
			body_m.height = 0.72
			MemeUtil.add_mesh(sk, body_m, suit_mat, Vector3(0.0, 0.48, 0.0))
			var head_m := SphereMesh.new()
			head_m.radius = 0.22
			head_m.height = 0.44
			MemeUtil.add_mesh(sk, head_m, skin_mat, Vector3(0.0, 0.96, 0.0))
			MemeUtil.add_mesh(sk, HighPolyMeshKit.make_beveled_box(Vector3(0.09, 0.36, 0.06), 0.015), tie_mat, Vector3(0.0, 0.56, 0.22))
			sk.position = Vector3(1.65, 0.0, 0.55)
			add_child(sk)
			_sidekick_node = sk

	func _say(text: String, duration: float = 1.65, col: Color = Color(1.0, 0.96, 0.58)) -> void:
		if not is_instance_valid(_speech_label):
			return
		_speech_label.text = text
		_speech_label.modulate = col
		_speech_label.visible = true
		_speech_timer = maxf(0.4, duration)

	func _clear_active_hazards() -> void:
		for h in _active_hazards:
			if is_instance_valid(h):
				h.queue_free()
		_active_hazards.clear()

	func _track_hazard(h: Node) -> void:
		_active_hazards.append(h)

	# ------------------------------------------------------------------
	# Public Combat / Reset API (Full Parity with AdvancedEnemyBase)
	# ------------------------------------------------------------------

	func set_player(player_node: Node3D) -> void:
		_player = player_node

	func reset_npc() -> void:
		reset_monster()

	func reset_monster() -> void:
		_cleanup_ragdoll()
		_clear_active_hazards()
		_is_dead = false
		_falling_to_death = false
		_melee_hp = melee_max_hp
		_hit_recoil_timer = 0.0
		_knock_timer = 0.0
		_knock_vel = Vector3.ZERO
		_attack_hit_cd = 0.0
		_slam_cd = 0.0
		_state = NpcState.IDLE
		_state_timer = randf_range(0.6, 1.4)
		_attack_fired = false
		_attack_sub_timer = 0.0
		_sidekick_hit_done = false
		_set_flash(false)
		visible = true
		rotation = Vector3.ZERO
		if is_inside_tree():
			global_position = _home_pos + Vector3(0.0, _hover_height, 0.0)
		else:
			position = _home_pos + Vector3(0.0, _hover_height, 0.0)
		_settle_frames = 2
		if is_instance_valid(_visual_root):
			_visual_root.position = Vector3.ZERO
			_visual_root.rotation = Vector3.ZERO
			_visual_root.scale = Vector3.ONE
		if is_instance_valid(_strobe_cone):
			_strobe_cone.visible = false
		if is_instance_valid(_lasso_beam):
			_lasso_beam.visible = false
		if is_instance_valid(_sidekick_node):
			_sidekick_node.position = Vector3(1.65, 0.0, 0.55)
			_sidekick_node.rotation = Vector3.ZERO
		if is_instance_valid(_speech_label):
			_speech_label.visible = false
		if is_instance_valid(_nameplate):
			_nameplate.visible = true
		_set_body_solid(true)

	func take_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		return receive_young_melee_hit(hit_dir, damage, knockback_force)

	func receive_young_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		if _is_dead or is_instance_valid(_ragdoll_body):
			return {"hit": false, "killed": false, "was_latched": false, "enraged": false, "name": display_name}

		var flat_dir := Vector3(hit_dir.x, 0.0, hit_dir.z)
		flat_dir = flat_dir.normalized() if flat_dir.length_squared() >= 0.01 else Vector3(0.0, 0.0, -1.0)
		var kb := maxf(12.0, knockback_force)
		_melee_hp -= maxi(1, damage)
		if _melee_hp <= 0:
			var launch := flat_dir * clampf(kb * 0.72, 10.0, 20.0) + Vector3.UP * 7.4
			receive_cast_punt(launch)
			if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
				_player.spawn_red_burst(global_position + Vector3(0.0, 0.5, 0.0), 16, 4.8)
			return {"hit": true, "killed": true, "was_latched": false, "enraged": false, "name": display_name}

		_hit_recoil_timer = 0.34
		_knock_vel = flat_dir * clampf(kb * 0.52, 7.5, 14.5) + Vector3.UP * 5.8
		_knock_timer = 0.36
		_set_body_solid(false)
		_say("OUCH!", 0.9, Color(1.0, 0.45, 0.35))
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(global_position + Vector3(0.0, 0.5, 0.0), 9, 3.4)
		return {"hit": true, "killed": false, "was_latched": false, "enraged": false, "name": display_name}

	func receive_cast_punt(impulse: Vector3) -> bool:
		if _is_dead or is_instance_valid(_ragdoll_body):
			return false
		_is_dead = true
		_knock_timer = 0.0
		_knock_vel = Vector3.ZERO
		_set_flash(false)
		_set_body_solid(false)
		_on_death_cleanup()
		var launch_vel := impulse.limit_length(24.0)
		launch_vel.y = clampf(launch_vel.y, 4.8, 10.8)
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(global_position + Vector3(0.0, 0.45, 0.0), 12, 4.0)
		_spawn_physics_ragdoll(launch_vel, ragdoll_duration)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_biter_smash"):
			am.play_biter_smash()
		return true

	func _on_death_cleanup() -> void:
		if is_instance_valid(_strobe_cone):
			_strobe_cone.visible = false
		if is_instance_valid(_lasso_beam):
			_lasso_beam.visible = false
		if is_instance_valid(_nameplate):
			_nameplate.visible = false
		if is_instance_valid(_speech_label):
			_speech_label.visible = false

	# ------------------------------------------------------------------
	# Main Physics Tick
	# ------------------------------------------------------------------

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_anim_time += delta

		if _speech_timer > 0.0:
			_speech_timer -= delta
			if _speech_timer <= 0.0 and is_instance_valid(_speech_label):
				_speech_label.visible = false
		if _attack_hit_cd > 0.0:
			_attack_hit_cd = maxf(0.0, _attack_hit_cd - delta)
		if _slam_cd > 0.0:
			_slam_cd = maxf(0.0, _slam_cd - delta)

		# 2-frame Jolt ground settle on spawn/reset
		if _settle_frames > 0:
			_settle_frames -= 1
			var gy := _sample_ground_y(_home_pos.x, _home_pos.z, _home_pos.y)
			_home_pos.y = gy
			global_position = _home_pos + Vector3(0.0, _hover_height, 0.0)
			return

		if _step_ragdoll_and_knockback(delta, _hover_height <= 0.05):
			return

		_check_player_slam_impact()
		_enforce_no_clip()
		_animate_idle_parts(delta)

		var torso := _get_player_torso()
		var player_active := _is_player_climbing() and torso != null and torso.global_position.is_finite()
		var to_player := (torso.global_position - global_position) if player_active else Vector3.ZERO
		var horiz_dist := Vector2(to_player.x, to_player.z).length() if player_active else 999.0

		_step_character_ai(delta, player_active, torso, to_player, horiz_dist)

	# ------------------------------------------------------------------
	# 12 Distinct Character State Machines
	# ------------------------------------------------------------------

	func _step_character_ai(
		delta: float,
		player_active: bool,
		torso: RigidBody3D,
		to_player: Vector3,
		horiz_dist: float
	) -> void:
		match npc_id:
			"jebediah_kerman":
				_ai_jebediah(delta, player_active, torso, to_player, horiz_dist)
			"long_john_silver":
				_ai_long_john_silver(delta, player_active, torso, to_player, horiz_dist)
			"tazerface_420":
				_ai_tazerface(delta, player_active, torso, to_player, horiz_dist)
			"hex_head_glitch":
				_ai_hex_head(delta, player_active, torso, to_player, horiz_dist)
			"draxx_sklounst_duo":
				_ai_draxx_duo(delta, player_active, torso, to_player, horiz_dist)
			"wololo_monk":
				_ai_wololo_monk(delta, player_active, torso, to_player, horiz_dist)
			"oil_can_maniac":
				_ai_oil_can_maniac(delta, player_active, torso, to_player, horiz_dist)
			"buff_shrek":
				_ai_buff_shrek(delta, player_active, torso, to_player, horiz_dist)
			"ram_ranch_cowboys":
				_ai_ram_ranch(delta, player_active, torso, to_player, horiz_dist)
			"rubber_johnny":
				_ai_rubber_johnny(delta, player_active, torso, to_player, horiz_dist)
			"mustard_dog_sage":
				_ai_mustard_sage(delta, player_active, torso, to_player, horiz_dist)
			"jabba_trump_vance":
				_ai_jabba_trump_vance(delta, player_active, torso, to_player, horiz_dist)

	# 1. Jebediah Kerman — EVA jetpack hover -> "MOAR BOOSTERS!" -> corkscrew rocket arc
	func _ai_jebediah(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		match _state:
			NpcState.IDLE:
				var bob := sin(_anim_time * 4.5 + _phase) * 0.28 + sin(_anim_time * 13.0) * 0.05
				var target := _home_pos + Vector3(sin(_anim_time * 1.1 + _phase) * 1.4, _hover_height + bob, 0.0)
				global_position = global_position.lerp(target, clampf(delta * 3.5, 0.0, 1.0))
				if active:
					_face_dir(to_p, delta * 5.0)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.85
						_attack_origin = global_position
						_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						_attack_fired = false
						_say("MOAR BOOSTERS!", 1.5, Color(1.0, 0.65, 0.18))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				_set_flash(fmod(_anim_time * 14.0, 1.0) > 0.45, Color(1.0, 0.48, 0.10))
				global_position.y += sin(_anim_time * 42.0) * 0.04
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.45, clampf(delta * 7.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					_set_flash(false)
					_state = NpcState.ATTACK
					_state_timer = 1.15
					_attack_sub_timer = 0.0
					_attack_origin = global_position
			NpcState.ATTACK:
				_state_timer -= delta
				_attack_sub_timer += delta
				var right := _attack_dir.cross(Vector3.UP).normalized()
				var fwd_speed := 15.5
				var cork_r := 1.05
				var cork_ang := _attack_sub_timer * 11.5
				var offset := right * (cos(cork_ang) * cork_r) + Vector3.UP * (sin(cork_ang) * 0.55)
				var base_p := _attack_origin + _attack_dir * (_attack_sub_timer * fwd_speed)
				var next_p := base_p + offset
				var gy := _sample_ground_y(next_p.x, next_p.z, next_p.y)
				next_p.y = maxf(next_p.y, gy + 0.55)
				global_position = next_p
				if is_instance_valid(_visual_root):
					_visual_root.rotation.z = wrapf(_visual_root.rotation.z + delta * 14.0, -PI, PI)
				if active and _attack_hit_cd <= 0.0 and global_position.distance_to(torso.global_position) <= _solid_radius + 1.05:
					_attack_hit_cd = 1.1
					_attack_fired = true
					var side := right if (right.dot(torso.global_position - global_position) >= 0.0) else -right
					_apply_player_hit(torso, (side + _attack_dir * 0.45).normalized(), 27.5, 0.42, 14)
				if _state_timer <= 0.0:
					if not _attack_fired and is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
						_player.spawn_red_burst(global_position, 10, 3.2)
						_say("*SPUTTER!*", 1.0, Color(1.0, 0.8, 0.35))
					if is_instance_valid(_visual_root):
						_visual_root.rotation = Vector3.ZERO
					_state = NpcState.RECOVER
					_state_timer = 1.65
			NpcState.RECOVER:
				_state_timer -= delta
				global_position = global_position.lerp(_home_pos + Vector3(0.0, _hover_height, 0.0), clampf(delta * 2.8, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.35

	# 2. Long John Silver — "Shhh..." stealth wait -> "UP ANCHOR!" -> heavy brass cannonball
	func _ai_long_john_silver(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if is_instance_valid(_visual_root):
					_visual_root.scale = _visual_root.scale.lerp(Vector3(1.05, 0.84, 1.05), clampf(delta * 5.0, 0.0, 1.0))
				if active:
					_face_dir(to_p, delta * 4.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_say("Shhh...", 0.8, Color(0.85, 0.90, 1.0))
						_state = NpcState.TELEGRAPH
						_state_timer = 0.85
						_attack_fired = false
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 7.0)
				if is_instance_valid(_visual_root):
					_visual_root.scale = _visual_root.scale.lerp(Vector3(1.0, 1.12, 1.0), clampf(delta * 8.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					_say("UP ANCHOR!", 1.5, Color(1.0, 0.82, 0.25))
					_state = NpcState.ATTACK
					_state_timer = 0.65
					if is_instance_valid(get_parent()):
						var dir := Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						var proj := MemeProjectile.new()
						get_parent().add_child(proj)
						proj.setup(self, _level_ref, _player, global_position + dir * 1.15 + Vector3(0.0, 1.1, 0.0), dir * 13.5 + Vector3.UP * 3.2, "cannonball")
						_track_hazard(proj)
			NpcState.ATTACK:
				_state_timer -= delta
				if is_instance_valid(_visual_root):
					_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 6.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 2.1
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 0.9

	# 3. Tazerface 420 — Flashlight strobe aim -> "FACE THE RIFF!" -> guitar power-chord ring
	func _ai_tazerface(delta: float, active: bool, _torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if is_instance_valid(_strobe_cone):
					_strobe_cone.visible = false
				if active:
					_face_dir(to_p, delta * 5.0)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.95
						_say("LIGHTS! GUITAR!", 0.95, Color(0.95, 0.55, 1.0))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 6.0)
				if is_instance_valid(_strobe_cone):
					_strobe_cone.visible = fmod(_anim_time * 18.0, 1.0) > 0.32
				if _state_timer <= 0.0:
					if is_instance_valid(_strobe_cone):
						_strobe_cone.visible = false
					_say("FACE THE RIFF!", 1.5, Color(0.88, 0.25, 1.0))
					_state = NpcState.ATTACK
					_state_timer = 0.75
					if is_instance_valid(get_parent()):
						var ring := ShockwaveRingHazard.new()
						get_parent().add_child(ring)
						ring.setup(_player, global_position + Vector3(0.0, 0.75, 0.0), Color(0.88, 0.22, 1.0), 9.2, 14.5, 29.5, 0.42)
						_track_hazard(ring)
			NpcState.ATTACK:
				_state_timer -= delta
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = sin(_anim_time * 24.0) * 0.22
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.rotation.x = 0.0
					_state = NpcState.RECOVER
					_state_timer = 1.9
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.0

	# 4. Hex-Head Glitch — Floats staring while spinning hex rings -> darts in as pinball bumper
	func _ai_hex_head(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		if is_instance_valid(_halo_rings):
			_halo_rings.rotation.y += delta * (10.5 if _state == NpcState.ATTACK else 3.2)
			_halo_rings.rotation.x = sin(_anim_time * 2.5) * 0.35
		match _state:
			NpcState.IDLE:
				var hover := _home_pos + Vector3(0.0, _hover_height + sin(_anim_time * 2.8 + _phase) * 0.22, 0.0)
				global_position = global_position.lerp(hover, clampf(delta * 3.5, 0.0, 1.0))
				if active:
					_face_dir(to_p, delta * 8.0)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.75
						_attack_target = torso.global_position + Vector3(0.0, 0.4, 0.0)
						_say("0xHEX_BOING!", 1.2, Color(0.18, 0.98, 1.0))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 10.0)
					_attack_target = torso.global_position + Vector3(0.0, 0.35, 0.0)
				if is_instance_valid(_visual_root):
					_visual_root.position = Vector3(randf_range(-0.12, 0.12), randf_range(-0.08, 0.08), randf_range(-0.12, 0.12))
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.position = Vector3.ZERO
					_attack_dir = (_attack_target - global_position).normalized()
					_state = NpcState.ATTACK
					_state_timer = 0.85
			NpcState.ATTACK:
				_state_timer -= delta
				global_position += _attack_dir * 18.0 * delta
				if active and _attack_hit_cd <= 0.0 and global_position.distance_to(torso.global_position) <= _solid_radius + 1.05:
					_attack_hit_cd = 1.05
					_apply_player_hit(torso, Vector3(_attack_dir.x, 0.0, _attack_dir.z), 28.0, 0.92, 14)
					if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
						_player.trigger_trick_callout("HEX PINBALL BOING!", 1.3)
					_state = NpcState.RECOVER
					_state_timer = 1.65
				elif _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 1.55
			NpcState.RECOVER:
				_state_timer -= delta
				global_position = global_position.lerp(_home_pos + Vector3(0.0, _hover_height, 0.0), clampf(delta * 3.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.15

	# 5. Draxx Sklounst Duo — Side-by-side patrol -> synchronized double-shove lunge
	func _ai_draxx_duo(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		match _state:
			NpcState.IDLE:
				var patrol_x := _home_pos.x + sin(_anim_time * 1.45 + _phase) * 2.4
				var next_p := Vector3(patrol_x, global_position.y, _home_pos.z)
				next_p.y = _sample_ground_y(next_p.x, next_p.z, next_p.y)
				global_position = global_position.lerp(next_p, clampf(delta * 4.5, 0.0, 1.0))
				if active:
					_face_dir(to_p, delta * 5.0)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.85
						_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						_say("WE GONNA DRAXX THEM SKLOUNST!", 1.8, Color(1.0, 0.48, 0.22))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				_snap_to_ground(delta)
				if active:
					_face_dir(to_p, delta * 7.0)
					_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else _attack_dir
				if is_instance_valid(_visual_root):
					_visual_root.scale = Vector3(1.12, 0.88, 1.12)
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.scale = Vector3.ONE
					_state = NpcState.ATTACK
					_state_timer = 0.72
			NpcState.ATTACK:
				_state_timer -= delta
				var step_p := global_position + _attack_dir * 13.8 * delta
				if _is_outside_path_or_in_chasm(step_p):
					_begin_fall_to_death(_attack_dir * 9.0 + Vector3.UP * 2.0, "RING OUT! DRAXX DUO FELL!")
					return
				step_p.y = _sample_ground_y(step_p.x, step_p.z, step_p.y)
				global_position = step_p
				if active and _attack_hit_cd <= 0.0 and global_position.distance_to(torso.global_position) <= _solid_radius + 1.35:
					_attack_hit_cd = 1.15
					_apply_player_hit(torso, _attack_dir, 30.5, 0.45, 16)
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 1.6
			NpcState.RECOVER:
				_state_timer -= delta
				var back := _home_pos
				back.y = _sample_ground_y(back.x, back.z, global_position.y)
				global_position = global_position.lerp(back, clampf(delta * 2.6, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.1

	# 6. Wololo Monk — Raises staff + expanding blue->red ring -> slow holy orb
	func _ai_wololo_monk(delta: float, active: bool, _torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if active:
					_face_dir(to_p, delta * 4.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 1.05
						_say("WOLOLO!", 1.65, Color(0.32, 0.72, 1.0))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 6.0)
				if is_instance_valid(_right_arm):
					_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -1.35, clampf(delta * 7.0, 0.0, 1.0))
				var flip := _state_timer < 0.52
				_set_flash(true, Color(0.96, 0.20, 0.22) if flip else Color(0.24, 0.58, 1.0))
				if _state_timer <= 0.0:
					_set_flash(false)
					_state = NpcState.ATTACK
					_state_timer = 0.65
					if is_instance_valid(get_parent()):
						var dir := Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						var orb := MemeProjectile.new()
						get_parent().add_child(orb)
						orb.setup(self, _level_ref, _player, global_position + dir * 0.95 + Vector3(0.0, 1.45, 0.0), dir * 8.2, "holy_orb")
						_track_hazard(orb)
			NpcState.ATTACK:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 2.2
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.0

	# 7. Oil Can Maniac — Cackles and tosses flaming oil puddle onto path ahead
	func _ai_oil_can_maniac(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if active:
					_face_dir(to_p, delta * 5.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.78
						_say("HEHEHE! SLIP & FRY!", 1.4, Color(1.0, 0.46, 0.12))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 7.0)
				if is_instance_valid(_visual_root):
					_visual_root.position.y = absf(sin(_anim_time * 18.0)) * 0.25
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.position.y = 0.0
					_state = NpcState.ATTACK
					_state_timer = 0.65
					if is_instance_valid(get_parent()) and active:
						var drop_pos := torso.global_position + Vector3(0.0, 0.0, -1.2)
						drop_pos.y = _sample_ground_y(drop_pos.x, drop_pos.z, torso.global_position.y)
						var puddle := OilPuddleHazard.new()
						get_parent().add_child(puddle)
						puddle.setup(_player, drop_pos, 2.25, 6.5)
						_track_hazard(puddle)
			NpcState.ATTACK:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 2.6
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.0

	# 8. Buff Shrek — Flexes ("THIS IS MY SWAMP!") -> freight-train charge (baitable off cliffs!)
	func _ai_buff_shrek(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		match _state:
			NpcState.IDLE:
				_snap_to_ground(delta)
				if active:
					_face_dir(to_p, delta * 4.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.95
						_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						_say("THIS IS MY SWAMP!", 1.7, Color(0.55, 1.0, 0.25))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				_snap_to_ground(delta)
				if active:
					_face_dir(to_p, delta * 6.5)
					_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else _attack_dir
				if is_instance_valid(_visual_root):
					var pulse := 1.0 + 0.14 * sin(_anim_time * 22.0)
					_visual_root.scale = Vector3(pulse, 1.0 + 0.08 * sin(_anim_time * 22.0), pulse)
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.scale = Vector3.ONE
					_state = NpcState.ATTACK
					_state_timer = 1.95
			NpcState.ATTACK:
				_state_timer -= delta
				var step_p := global_position + _attack_dir * 16.2 * delta
				if _is_outside_path_or_in_chasm(step_p) or _check_cliff_drop_ahead(step_p, 4.2):
					_begin_fall_to_death(_attack_dir * 13.5 + Vector3.UP * 2.8, "SWAMPED! BUFF SHREK FELL!")
					return
				step_p.y = _sample_ground_y(step_p.x, step_p.z, step_p.y)
				global_position = step_p
				if active and _attack_hit_cd <= 0.0 and global_position.distance_to(torso.global_position) <= _solid_radius + 1.25:
					_attack_hit_cd = 1.15
					_apply_player_hit(torso, _attack_dir, 34.0, 0.52, 16)
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 1.85
			NpcState.RECOVER:
				_state_timer -= delta
				var back := _home_pos
				back.y = _sample_ground_y(back.x, back.z, global_position.y)
				global_position = global_position.lerp(back, clampf(delta * 2.2, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.1

	# 9. Ram Ranch Cowboys — Trio flex ("18 COWBOYS!") -> glowing golden lasso sideways tug
	func _ai_ram_ranch(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if is_instance_valid(_lasso_beam):
					_lasso_beam.visible = false
				if active:
					_face_dir(to_p, delta * 4.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.85
						_say("18 COWBOYS!", 1.6, Color(1.0, 0.88, 0.22))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 6.5)
				if is_instance_valid(_right_arm):
					_right_arm.rotation.z = sin(_anim_time * 24.0) * 0.9
				if _state_timer <= 0.0:
					_state = NpcState.ATTACK
					_state_timer = 0.95
					_attack_sub_timer = 0.0
			NpcState.ATTACK:
				_state_timer -= delta
				_attack_sub_timer += delta
				if active and hdist <= detect_radius + 3.0:
					var start_w := global_position + Vector3(0.0, 1.35, 0.0)
					var end_w := torso.global_position
					_update_lasso_beam(start_w, end_w)
					var side := Vector3(to_p.z, 0.0, -to_p.x)
					side = side.normalized() if side.length_squared() > 0.01 else Vector3.RIGHT
					var tug := (side * 0.85 + (-Vector3(to_p.x, 0.0, to_p.z).normalized()) * 0.35).normalized() * 14.5 * delta
					for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
						var c: Variant = _player.get(prop)
						if c is RigidBody3D and is_instance_valid(c):
							var prb := c as RigidBody3D
							if prb.visible and not prb.freeze and tug.is_finite():
								prb.sleeping = false
								prb.apply_central_impulse(tug)
				else:
					if is_instance_valid(_lasso_beam):
						_lasso_beam.visible = false
				if _state_timer <= 0.0:
					if is_instance_valid(_lasso_beam):
						_lasso_beam.visible = false
					_state = NpcState.RECOVER
					_state_timer = 2.0
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.0

	func _update_lasso_beam(start_w: Vector3, end_w: Vector3) -> void:
		if not is_instance_valid(_lasso_beam):
			return
		var diff := end_w - start_w
		var dist := diff.length()
		if dist < 0.15:
			_lasso_beam.visible = false
			return
		_lasso_beam.visible = true
		var mid := (start_w + end_w) * 0.5
		_lasso_beam.global_position = mid
		var dir := diff / dist
		var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
		var x_ax := up_ref.cross(dir).normalized()
		var z_ax := x_ax.cross(dir).normalized()
		_lasso_beam.global_basis = Basis(x_ax, dir, z_ax)
		_lasso_beam.scale = Vector3(1.0, dist, 1.0)

	# 10. Rubber Johnny — Violent wheelchair twitch (*MANIC RATTLE*) -> wheelie zig-zag turbo dash
	func _ai_rubber_johnny(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		if is_instance_valid(_wheels_node):
			_wheels_node.rotation.x += delta * (18.0 if _state == NpcState.ATTACK else 2.5)
		match _state:
			NpcState.IDLE:
				_snap_to_ground(delta)
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(delta * 6.0, 0.0, 1.0))
					_visual_root.position.x = sin(_anim_time * 36.0) * 0.04
				if active:
					_face_dir(to_p, delta * 6.0)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.72
						_attack_dir = Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						_say("*MANIC RATTLE*", 1.3, Color(0.86, 1.0, 0.65))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				_snap_to_ground(delta)
				if is_instance_valid(_visual_root):
					_visual_root.position = Vector3(randf_range(-0.14, 0.14), randf_range(0.0, 0.10), randf_range(-0.14, 0.14))
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, -0.42, clampf(delta * 8.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.position = Vector3.ZERO
					_state = NpcState.ATTACK
					_state_timer = 1.35
					_attack_sub_timer = 0.0
			NpcState.ATTACK:
				_state_timer -= delta
				_attack_sub_timer += delta
				var right := _attack_dir.cross(Vector3.UP).normalized()
				var zig := signf(sin(_attack_sub_timer * 10.5)) * 0.65
				var move_dir := (_attack_dir + right * zig).normalized()
				_face_dir(move_dir, delta * 12.0)
				var step_p := global_position + move_dir * 16.5 * delta
				if _is_outside_path_or_in_chasm(step_p):
					_begin_fall_to_death(move_dir * 11.0 + Vector3.UP * 3.0, "WHEELIE RING OUT! RUBBER JOHNNY FELL!")
					return
				step_p.y = _sample_ground_y(step_p.x, step_p.z, step_p.y)
				global_position = step_p
				if active and _attack_hit_cd <= 0.0 and global_position.distance_to(torso.global_position) <= _solid_radius + 1.05:
					_attack_hit_cd = 1.0
					_apply_player_hit(torso, move_dir, 26.0, 0.48, 12)
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 1.5
			NpcState.RECOVER:
				_state_timer -= delta
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(delta * 5.0, 0.0, 1.0))
				var back := _home_pos
				back.y = _sample_ground_y(back.x, back.z, global_position.y)
				global_position = global_position.lerp(back, clampf(delta * 2.5, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 0.95

	# 11. Mustard Dog Sage — Giggles ("BLESSED MUSTARD!") -> lobs bouncing puntable giant hotdogs
	func _ai_mustard_sage(delta: float, active: bool, _torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if active:
					_face_dir(to_p, delta * 4.5)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.72
						_say("BLESSED MUSTARD!", 1.5, Color(1.0, 0.90, 0.14))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if active:
					_face_dir(to_p, delta * 6.5)
				if is_instance_valid(_visual_root):
					_visual_root.position.y = absf(sin(_anim_time * 16.0)) * 0.22
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.position.y = 0.0
					_state = NpcState.ATTACK
					_state_timer = 0.60
					if is_instance_valid(get_parent()):
						var dir := Vector3(to_p.x, 0.0, to_p.z).normalized() if hdist > 0.1 else Vector3(0.0, 0.0, 1.0)
						var dog := MemeProjectile.new()
						get_parent().add_child(dog)
						dog.setup(self, _level_ref, _player, global_position + dir * 1.05 + Vector3(0.0, 1.4, 0.0), dir * 11.5 + Vector3.UP * 6.8, "mustard_hotdog")
						_track_hazard(dog)
			NpcState.ATTACK:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 2.0
			NpcState.RECOVER:
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 0.9

	# 12. Jabba Trump & Vance — Colossal roadblock: rhythmic belly-slam shockwave + mini sidekick leg shove
	func _ai_jabba_trump_vance(delta: float, active: bool, torso: RigidBody3D, to_p: Vector3, hdist: float) -> void:
		_snap_to_ground(delta)
		match _state:
			NpcState.IDLE:
				if is_instance_valid(_sidekick_node):
					_sidekick_node.position = _sidekick_node.position.lerp(Vector3(1.65, 0.0, 0.55), clampf(delta * 4.5, 0.0, 1.0))
				if active:
					_face_dir(to_p, delta * 2.8)
					_state_timer -= delta
					if hdist <= detect_radius and _state_timer <= 0.0:
						_state = NpcState.TELEGRAPH
						_state_timer = 0.95
						_sidekick_hit_done = false
						_say("YUGE TARIFFS!", 1.75, Color(1.0, 0.80, 0.18))
			NpcState.TELEGRAPH:
				_state_timer -= delta
				if is_instance_valid(_visual_root):
					_visual_root.position.y = lerpf(_visual_root.position.y, 0.42, clampf(delta * 5.0, 0.0, 1.0))
				if _state_timer <= 0.0:
					if is_instance_valid(_visual_root):
						_visual_root.position.y = 0.0
					_state = NpcState.ATTACK
					_state_timer = 1.25
					if is_instance_valid(get_parent()):
						var ring := ShockwaveRingHazard.new()
						get_parent().add_child(ring)
						ring.setup(_player, global_position + Vector3(0.0, 0.45, 0.0), Color(1.0, 0.78, 0.14), 8.5, 11.5, 31.0, 0.48)
						_track_hazard(ring)
			NpcState.ATTACK:
				_state_timer -= delta
				if is_instance_valid(_sidekick_node) and active:
					var leg_target: RigidBody3D = _get_player_third_leg()
					if leg_target == null:
						leg_target = torso
					var local_target := to_local(leg_target.global_position)
					local_target.y = 0.0
					_sidekick_node.position = _sidekick_node.position.move_toward(local_target, 12.5 * delta)
					if not _sidekick_hit_done and _sidekick_node.global_position.distance_to(leg_target.global_position) <= 1.25:
						_sidekick_hit_done = true
						var shove_dir := (leg_target.global_position - global_position)
						shove_dir.y = 0.0
						shove_dir = shove_dir.normalized() if shove_dir.length_squared() > 0.01 else Vector3(0.0, 0.0, 1.0)
						var imp := (shove_dir + Vector3(0.0, 0.35, 0.0)).normalized() * 26.0
						leg_target.sleeping = false
						leg_target.apply_central_impulse(imp)
						if _player.has_method("spawn_red_burst"):
							_player.spawn_red_burst(leg_target.global_position, 10, 3.2)
						if _player.has_method("trigger_trick_callout"):
							_player.trigger_trick_callout("SIDEKICK LEG SHOVE!", 1.25)
				if _state_timer <= 0.0:
					_state = NpcState.RECOVER
					_state_timer = 1.95
			NpcState.RECOVER:
				_state_timer -= delta
				if is_instance_valid(_sidekick_node):
					_sidekick_node.position = _sidekick_node.position.lerp(Vector3(1.65, 0.0, 0.55), clampf(delta * 4.5, 0.0, 1.0))
				if _state_timer <= 0.0:
					_state = NpcState.IDLE
					_state_timer = 1.15

	# ------------------------------------------------------------------
	# Procedural Animation & Shared Jolt Physics Helpers
	# ------------------------------------------------------------------

	func _animate_idle_parts(delta: float) -> void:
		var sway := sin(_anim_time * 3.4 + _phase)
		if is_instance_valid(_left_arm):
			_left_arm.rotation.x = lerpf(_left_arm.rotation.x, sway * 0.25, clampf(delta * 6.0, 0.0, 1.0))
		if is_instance_valid(_right_arm) and _state == NpcState.IDLE:
			_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -sway * 0.25, clampf(delta * 6.0, 0.0, 1.0))
			_right_arm.rotation.z = lerpf(_right_arm.rotation.z, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		if is_instance_valid(_prop_node):
			_prop_node.rotation.z = sin(_anim_time * 2.8 + _phase) * 0.14

	func _snap_to_ground(delta: float) -> void:
		var gy := _sample_ground_y(global_position.x, global_position.z, global_position.y)
		global_position.y = lerpf(global_position.y, gy, clampf(delta * 12.0, 0.0, 1.0))

	func _check_player_slam_impact() -> void:
		if _slam_cd > 0.0 or not is_instance_valid(_player):
			return
		var leg := _get_player_third_leg()
		if leg == null:
			return
		var spd := leg.linear_velocity.length()
		if spd >= 11.5 and global_position.distance_to(leg.global_position) <= _solid_radius + 0.95:
			_slam_cd = 0.65
			var hit_dir := leg.linear_velocity.normalized()
			receive_young_melee_hit(hit_dir, 1, clampf(spd * 1.65, 16.0, 30.0))

	func _step_ragdoll_and_knockback(delta: float, obey_ground: bool = true) -> bool:
		if is_instance_valid(_ragdoll_body):
			_ragdoll_timer -= delta
			if not _falling_to_death and _is_outside_path_or_in_chasm(_ragdoll_body.global_position):
				_falling_to_death = true
				if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
					_player.trigger_trick_callout("RING OUT! %s FELL!" % display_name.to_upper(), 1.6)
			if _ragdoll_timer <= 0.0:
				_cleanup_ragdoll()
				visible = false
			return true

		if _is_dead:
			return true

		if _knock_timer > 0.0:
			_knock_timer = maxf(0.0, _knock_timer - delta)
			_knock_vel.y -= 28.0 * delta
			var next_pos := global_position + _knock_vel * delta
			if obey_ground and _is_outside_path_or_in_chasm(next_pos):
				global_position = next_pos
				_begin_fall_to_death(_knock_vel, "RING OUT! %s FELL!" % display_name.to_upper())
				return true
			if obey_ground:
				var gy := _sample_ground_y(next_pos.x, next_pos.z, next_pos.y)
				if next_pos.y <= gy:
					next_pos.y = gy + 0.04
					_knock_vel.y = maxf(0.0, -_knock_vel.y * 0.22)
					_knock_vel.x *= 0.72
					_knock_vel.z *= 0.72
			if next_pos.is_finite():
				global_position = next_pos
			if is_instance_valid(_visual_root):
				_visual_root.rotation.x = -0.45 * clampf(_knock_timer / 0.36, 0.0, 1.0)
			if _knock_timer <= 0.0:
				_knock_vel = Vector3.ZERO
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = 0.0
				if obey_ground and _is_outside_path_or_in_chasm(global_position):
					_begin_fall_to_death(Vector3(0.0, -4.0, 0.0), "RING OUT! %s FELL!" % display_name.to_upper())
					return true
				if obey_ground:
					global_position.y = _sample_ground_y(global_position.x, global_position.z, global_position.y) + 0.04
				_set_body_solid(true)
			return true

		if _hit_recoil_timer > 0.0:
			_hit_recoil_timer = maxf(0.0, _hit_recoil_timer - delta)
		return false

	func _begin_fall_to_death(initial_vel: Vector3, callout_text: String) -> void:
		if _falling_to_death or is_instance_valid(_ragdoll_body):
			return
		_falling_to_death = true
		_is_dead = true
		_knock_timer = 0.0
		_set_flash(false)
		_set_body_solid(false)
		_on_death_cleanup()
		var v := initial_vel
		if is_instance_valid(_level_ref) and _level_ref.has_method("sample_spine"):
			var sp: Dictionary = _level_ref.sample_spine(global_position.z)
			var cx := float(sp.get("x", 0.0))
			var hw := float(sp.get("half_width", 5.5))
			if absf(global_position.x - cx) > hw:
				var out_sign := 1.0 if global_position.x >= cx else -1.0
				v.x = out_sign * maxf(absf(v.x), 6.5)
		_spawn_physics_ragdoll(v, ragdoll_duration)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_biter_smash"):
			am.play_biter_smash()
		if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout(callout_text, 1.9)

	func _spawn_physics_ragdoll(launch_vel: Vector3, duration: float) -> void:
		if not is_inside_tree() or get_parent() == null:
			return
		_cleanup_ragdoll()
		var rb := RigidBody3D.new()
		rb.name = "MemeNpcRagdoll_" + npc_id
		rb.mass = ragdoll_mass
		rb.collision_layer = 8
		rb.collision_mask = 1
		rb.continuous_cd = true
		rb.linear_damp = 0.58
		rb.angular_damp = 0.52
		var pmat := PhysicsMaterial.new()
		pmat.bounce = 0.10
		pmat.friction = 0.84
		rb.physics_material_override = pmat

		var rad := clampf(_solid_radius * 0.70, 0.45, 1.15)
		var col := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = rad
		col.shape = sph
		rb.add_child(col)

		get_parent().add_child(rb)
		rb.global_position = global_position + Vector3(0.0, rad + 0.12, 0.0)
		rb.linear_velocity = launch_vel
		rb.angular_velocity = Vector3(randf_range(-9.0, 9.0), randf_range(-11.0, 11.0), randf_range(-9.0, 9.0))

		if is_instance_valid(_visual_root):
			_visual_root.reparent(rb, false)
			_visual_root.position = Vector3(0.0, -rad, 0.0)
			_visual_root.rotation = Vector3.ZERO

		_ragdoll_body = rb
		_ragdoll_timer = maxf(0.8, duration)

	func _cleanup_ragdoll() -> void:
		if is_instance_valid(_ragdoll_body):
			if is_instance_valid(_visual_root) and _visual_root.get_parent() == _ragdoll_body:
				_visual_root.reparent(self, false)
				_visual_root.position = Vector3.ZERO
				_visual_root.rotation = Vector3.ZERO
			_ragdoll_body.queue_free()
		_ragdoll_body = null
		_ragdoll_timer = 0.0

	func _set_body_solid(solid: bool) -> void:
		if is_instance_valid(_body):
			_body.collision_layer = _body_layer if solid else 0

	func _set_flash(active: bool, flash_color: Color = Color(1.0, 0.22, 0.10)) -> void:
		if not is_instance_valid(_visual_root):
			return
		if active:
			if _flash_mat == null:
				_flash_mat = StandardMaterial3D.new()
				_flash_mat.roughness = 0.30
				_flash_mat.emission_enabled = true
				_flash_mat.emission_energy_multiplier = 2.0
			_flash_mat.albedo_color = flash_color
			_flash_mat.emission = flash_color
			if not _flash_active:
				_flash_active = true
				var stack: Array[Node] = [_visual_root]
				while not stack.is_empty():
					var n: Node = stack.pop_back()
					for ch in n.get_children():
						stack.append(ch)
					if n is MeshInstance3D:
						var mi := n as MeshInstance3D
						if not _orig_materials.has(mi):
							_orig_materials[mi] = mi.material_override
						mi.material_override = _flash_mat
		elif _flash_active:
			_flash_active = false
			for key in _orig_materials.keys():
				if key is MeshInstance3D and is_instance_valid(key):
					(key as MeshInstance3D).material_override = _orig_materials[key]
			_orig_materials.clear()

	func _is_outside_path_or_in_chasm(pos: Vector3) -> bool:
		if not is_instance_valid(_level_ref) or not _level_ref.has_method("sample_spine"):
			return false
		var chasms_var: Variant = _level_ref.get("_planned_chasms")
		if chasms_var is Array:
			for ch in chasms_var:
				if ch is Dictionary:
					var z_start := float(ch.get("z_start", 0.0))
					var z_end := float(ch.get("z_end", 0.0))
					if pos.z < z_start - 0.35 and pos.z > z_end + 0.35:
						return true
		var sp: Dictionary = _level_ref.sample_spine(pos.z)
		var cx := float(sp.get("x", 0.0))
		var hw := float(sp.get("half_width", 5.5))
		var margin := float(_level_ref.get("off_path_margin")) if _level_ref.get("off_path_margin") != null else 0.75
		return absf(pos.x - cx) > hw + margin + 0.35

	func _check_cliff_drop_ahead(probe_pos: Vector3, drop_threshold: float = 4.2) -> bool:
		var world := get_world_3d()
		if world == null:
			return false
		var space := world.direct_space_state
		if space == null:
			return false
		var ray_from := probe_pos + Vector3(0.0, 1.35, 0.0)
		var ray_to := probe_pos - Vector3(0.0, drop_threshold + 4.0, 0.0)
		var params := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
		if is_instance_valid(_body):
			params.exclude = [_body.get_rid()]
		var hit: Dictionary = space.intersect_ray(params)
		if hit.is_empty():
			return true
		var hit_pos: Vector3 = hit.get("position", ray_to)
		return (probe_pos.y - hit_pos.y) > drop_threshold

	func _enforce_no_clip() -> void:
		if not is_instance_valid(_player) or not is_instance_valid(_body) or _body.collision_layer == 0:
			return
		var min_sep := _solid_radius + 0.42
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var candidate: Variant = _player.get(prop)
			if candidate is RigidBody3D and is_instance_valid(candidate):
				var rb := candidate as RigidBody3D
				if not rb.visible or rb.freeze:
					continue
				var delta_vec := rb.global_position - global_position
				if delta_vec.y < -0.5 or delta_vec.y > 2.6:
					continue
				var horiz := Vector3(delta_vec.x, 0.0, delta_vec.z)
				var dist := horiz.length()
				if dist < min_sep:
					var push_dir := (horiz / dist) if dist > 0.02 else Vector3(0.0, 0.0, 1.0)
					rb.global_position += push_dir * (min_sep - dist + 0.04)
					var inward := rb.linear_velocity.dot(-push_dir)
					if inward > 0.0:
						rb.linear_velocity += push_dir * (inward + 2.8)

	func _apply_player_hit(
		target_body: RigidBody3D,
		push_dir: Vector3,
		knockback_speed: float,
		upward_boost: float = 0.42,
		burst_count: int = 12
	) -> void:
		var flat := Vector3(push_dir.x, 0.0, push_dir.z)
		flat = flat.normalized() if flat.length_squared() >= 0.001 else Vector3(0.0, 0.0, 1.0)
		var dir := (flat + Vector3(0.0, upward_boost, 0.0)).normalized()
		var imp := dir * clampf(knockback_speed, 10.0, 56.0)
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze and imp.is_finite():
					rb.sleeping = false
					rb.apply_central_impulse(imp * (0.72 if rb != target_body else 1.0))
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(target_body.global_position, burst_count, 3.6)
		if is_instance_valid(_player) and _player.has_method("take_hazard_damage"):
			_player.take_hazard_damage("moving_obstacle")
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_patrol_bonk"):
			am.play_patrol_bonk()

	func _face_dir(dir: Vector3, max_turn_step: float = -1.0) -> void:
		var flat := Vector3(dir.x, 0.0, dir.z)
		if flat.length_squared() < 0.001:
			return
		var target_yaw := atan2(flat.x, flat.z)
		if max_turn_step < 0.0:
			rotation.y = target_yaw
		else:
			var diff := wrapf(target_yaw - rotation.y, -PI, PI)
			rotation.y += clampf(diff, -max_turn_step, max_turn_step)

	func _sample_ground_y(x: float, z: float, fallback_y: float) -> float:
		var safe_fallback := fallback_y if is_finite(fallback_y) else _home_pos.y
		var sampled := safe_fallback
		if is_instance_valid(_level_ref):
			if _level_ref.has_method("sample_ground_y"):
				sampled = float(_level_ref.sample_ground_y(Vector3(x, safe_fallback, z)))
			elif _level_ref.has_method("sample_surface_y"):
				sampled = float(_level_ref.sample_surface_y(x, z))
		if not is_finite(sampled) or sampled < -500.0 or absf(sampled - _home_pos.y) > 12.0:
			return _home_pos.y
		return sampled

	func _is_player_climbing() -> bool:
		if not is_instance_valid(_player):
			return false
		if _player.has_method("get_player_state"):
			return int(_player.get_player_state()) == 0
		return true

	func _get_player_torso() -> RigidBody3D:
		if not is_instance_valid(_player):
			return null
		var t: Variant = _player.get("torso")
		if t is RigidBody3D and is_instance_valid(t):
			return t as RigidBody3D
		return _get_player_third_leg()

	func _get_player_third_leg() -> RigidBody3D:
		if not is_instance_valid(_player):
			return null
		for prop in ["broken_shin", "giant_foot", "giant_thigh"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze:
					return rb
		return null
