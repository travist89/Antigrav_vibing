extends RefCounted

## 4 New Physics-Comedy NPC Archetypes Kit (Godot 4.6.1 / Jolt-safe).
##
## Standalone factory & behavior kit providing 4 slapstick enemy archetypes
## with high-poly procedural visuals tailored to all 11 biomes:
##   1. spawn_charger(...) — Telegraphed straight-line bull-rush, Wile E. Coyote
##      cliff-edge Ring-Out ragdoll, and breakable wall smashing.
##   2. spawn_lobber(...)  — Perched artillery lobbing themed oversized projectiles
##      with shrinking ground target rings and "RETURN TO SENDER!" Cast-Punt reflect.
##   3. spawn_swooper(...) — Overhead circling aerial diver with ground shadow-ring
##      telegraph, U-arc dive, duck/roll dodge, and mid-air smack ragdoll.
##   4. spawn_pusher(...)  — Bulky bridge/pass gatekeeper with oversized boxing/shield
##      arms delivering a comical 19.5 m/s horizontal shove.
##
## Full parity with themed_level_monster.gd:
##   - Groups: "themed_monsters", "cast_puntable", "young_melee_target"
##   - API: set_player(p), reset_monster(), receive_cast_punt(impulse),
##          receive_young_melee_hit(hit_dir, damage, knockback_force),
##          take_melee_hit(hit_dir, damage, knockback_force)
##   - Jolt RigidBody3D ragdoll death (layer 8, mask 1) + Ring-Out abyss detection.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
#  BIOME PALETTE & THEME DATA (ALL 11 BIOMES)
# ==============================================================================

class KitUtil:
	static func get_biome_palette(theme: String) -> Dictionary:
		var key := theme.strip_edges().to_lower()
		match key:
			"beanstalk":
				return {
					"primary": Color(0.24, 0.56, 0.22),
					"secondary": Color(0.42, 0.28, 0.16),
					"accent": Color(0.92, 0.78, 0.22),
					"glow": Color(0.65, 1.0, 0.32),
					"metal": 0.10,
					"rough": 0.68,
					"charger_name": "Beanstalk Bull",
					"lobber_name": "Acorn Pitcher",
					"swooper_name": "Canopy Hawk",
					"pusher_name": "Vine Bouncer",
					"projectile": "acorn",
				}
			"knoll":
				return {
					"primary": Color(0.46, 0.34, 0.22),
					"secondary": Color(0.30, 0.52, 0.24),
					"accent": Color(0.95, 0.82, 0.26),
					"glow": Color(1.0, 0.82, 0.25),
					"metal": 0.08,
					"rough": 0.76,
					"charger_name": "Grassy Ram",
					"lobber_name": "Acorn Lobber",
					"swooper_name": "Knoll Falcon",
					"pusher_name": "Boulder Gatekeeper",
					"projectile": "acorn",
				}
			"san_francisco":
				return {
					"primary": Color(0.78, 0.18, 0.16),
					"secondary": Color(0.34, 0.38, 0.44),
					"accent": Color(0.92, 0.74, 0.26),
					"glow": Color(1.0, 0.65, 0.18),
					"metal": 0.35,
					"rough": 0.52,
					"charger_name": "Trolley Bull",
					"lobber_name": "Brass Bell Ringer",
					"swooper_name": "Pier Seagull",
					"pusher_name": "Bridge Bouncer",
					"projectile": "brass_bell",
				}
			"great_wall":
				return {
					"primary": Color(0.68, 0.24, 0.18),
					"secondary": Color(0.48, 0.45, 0.40),
					"accent": Color(0.88, 0.72, 0.24),
					"glow": Color(1.0, 0.76, 0.24),
					"metal": 0.28,
					"rough": 0.62,
					"charger_name": "Terracotta Ox",
					"lobber_name": "Gong Bell Lobber",
					"swooper_name": "Jade Crane",
					"pusher_name": "Imperial Gatekeeper",
					"projectile": "brass_bell",
				}
			"snowy":
				return {
					"primary": Color(0.84, 0.90, 0.96),
					"secondary": Color(0.32, 0.56, 0.78),
					"accent": Color(0.86, 0.22, 0.22),
					"glow": Color(0.48, 0.88, 1.0),
					"metal": 0.12,
					"rough": 0.58,
					"charger_name": "Yeti Ram",
					"lobber_name": "Snowball Pitcher",
					"swooper_name": "Snowy Owl",
					"pusher_name": "Glacier Bouncer",
					"projectile": "snowball",
				}
			"tokyo":
				return {
					"primary": Color(0.18, 0.20, 0.28),
					"secondary": Color(0.92, 0.20, 0.52),
					"accent": Color(0.14, 0.92, 0.96),
					"glow": Color(0.18, 0.96, 1.0),
					"metal": 0.45,
					"rough": 0.38,
					"charger_name": "Shinkansen Boar",
					"lobber_name": "Ramen Chef",
					"swooper_name": "Neon Drone Crow",
					"pusher_name": "Sumo Gatekeeper",
					"projectile": "ramen_bowl",
				}
			"olympus":
				return {
					"primary": Color(0.92, 0.90, 0.84),
					"secondary": Color(0.24, 0.46, 0.84),
					"accent": Color(0.95, 0.78, 0.24),
					"glow": Color(0.42, 0.84, 1.0),
					"metal": 0.34,
					"rough": 0.44,
					"charger_name": "Minotaur Charger",
					"lobber_name": "Zeus Acolyte",
					"swooper_name": "Golden Eagle",
					"pusher_name": "Titan Shieldbearer",
					"projectile": "lightning_orb",
				}
			"mars":
				return {
					"primary": Color(0.76, 0.30, 0.18),
					"secondary": Color(0.84, 0.82, 0.78),
					"accent": Color(0.96, 0.62, 0.16),
					"glow": Color(1.0, 0.52, 0.18),
					"metal": 0.40,
					"rough": 0.50,
					"charger_name": "Martian Rover-Bull",
					"lobber_name": "Crater Rock Lobber",
					"swooper_name": "Dust-Storm Drone",
					"pusher_name": "Airlock Bouncer",
					"projectile": "magma_rock",
				}
			"volcano":
				return {
					"primary": Color(0.18, 0.16, 0.18),
					"secondary": Color(0.88, 0.26, 0.08),
					"accent": Color(1.0, 0.64, 0.12),
					"glow": Color(1.0, 0.38, 0.08),
					"metal": 0.26,
					"rough": 0.64,
					"charger_name": "Magma Rhino",
					"lobber_name": "Lava Hurler",
					"swooper_name": "Cinder Wyvern",
					"pusher_name": "Obsidian Golem",
					"projectile": "magma_rock",
				}
			"valhalla":
				return {
					"primary": Color(0.24, 0.22, 0.48),
					"secondary": Color(0.16, 0.74, 0.76),
					"accent": Color(0.96, 0.80, 0.28),
					"glow": Color(0.32, 0.96, 0.88),
					"metal": 0.50,
					"rough": 0.36,
					"charger_name": "Bifrost Boar",
					"lobber_name": "Storm Valkyrie",
					"swooper_name": "Cosmic Raven",
					"pusher_name": "Einherjar Shieldwall",
					"projectile": "lightning_orb",
				}
			"mustard_heaven":
				return {
					"primary": Color(0.94, 0.76, 0.14),
					"secondary": Color(0.56, 0.34, 0.16),
					"accent": Color(0.86, 0.18, 0.14),
					"glow": Color(1.0, 0.88, 0.22),
					"metal": 0.14,
					"rough": 0.46,
					"charger_name": "Hotdog Bull",
					"lobber_name": "Mustard Sommelier",
					"swooper_name": "Pretzel Pigeon",
					"pusher_name": "Deli Bouncer",
					"projectile": "mustard_jug",
				}
			_:
				return {
					"primary": Color(0.54, 0.34, 0.24),
					"secondary": Color(0.36, 0.38, 0.42),
					"accent": Color(0.92, 0.70, 0.22),
					"glow": Color(1.0, 0.56, 0.18),
					"metal": 0.18,
					"rough": 0.62,
					"charger_name": "Hill Charger",
					"lobber_name": "Cliff Lobber",
					"swooper_name": "Hill Swooper",
					"pusher_name": "Pass Gatekeeper",
					"projectile": "acorn",
				}


	static func _make_mat(
		albedo: Color,
		roughness: float = 0.62,
		metallic: float = 0.12,
		emission: Color = Color(0.0, 0.0, 0.0, 1.0),
		emission_energy: float = 0.0,
		unshaded: bool = false,
		transparency: int = BaseMaterial3D.TRANSPARENCY_DISABLED
	) -> StandardMaterial3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = albedo
		mat.roughness = roughness
		mat.metallic = metallic
		if emission_energy > 0.0:
			mat.emission_enabled = true
			mat.emission = emission
			mat.emission_energy_multiplier = emission_energy
		if unshaded:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			mat.transparency = transparency
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		return mat


	static func _add_mesh(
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




static func get_biome_palette(theme: String) -> Dictionary:
	return KitUtil.get_biome_palette(theme)


# ==============================================================================
#  PUBLIC STATIC FACTORY FUNCTIONS
# ==============================================================================

static func spawn_charger(
	parent: Node3D,
	level_ref: Node3D,
	home_pos: Vector3,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var enemy := ChargerEnemy.new()
	var pal := get_biome_palette(theme)
	enemy.name = "Charger_" + str(cfg.get("name", pal["charger_name"])).replace(" ", "")
	if is_instance_valid(parent):
		parent.add_child(enemy)
	enemy.setup_charger(level_ref, home_pos, theme, cfg)
	return enemy


static func spawn_lobber(
	parent: Node3D,
	level_ref: Node3D,
	perch_pos: Vector3,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var enemy := LobberEnemy.new()
	var pal := get_biome_palette(theme)
	enemy.name = "Lobber_" + str(cfg.get("name", pal["lobber_name"])).replace(" ", "")
	if is_instance_valid(parent):
		parent.add_child(enemy)
	enemy.setup_lobber(level_ref, perch_pos, theme, cfg)
	return enemy


static func spawn_swooper(
	parent: Node3D,
	level_ref: Node3D,
	hover_center: Vector3,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var enemy := SwooperEnemy.new()
	var pal := get_biome_palette(theme)
	enemy.name = "Swooper_" + str(cfg.get("name", pal["swooper_name"])).replace(" ", "")
	if is_instance_valid(parent):
		parent.add_child(enemy)
	enemy.setup_swooper(level_ref, hover_center, theme, cfg)
	return enemy


static func spawn_pusher(
	parent: Node3D,
	level_ref: Node3D,
	guard_pos: Vector3,
	facing_dir: Vector3,
	theme: String,
	cfg: Dictionary = {}
) -> Node3D:
	var enemy := PusherEnemy.new()
	var pal := get_biome_palette(theme)
	enemy.name = "Pusher_" + str(cfg.get("name", pal["pusher_name"])).replace(" ", "")
	if is_instance_valid(parent):
		parent.add_child(enemy)
	enemy.setup_pusher(level_ref, guard_pos, facing_dir, theme, cfg)
	return enemy


# ==============================================================================
#  SHARED BASE CLASS (JOLT RAGDOLL, RING-OUT, COMBAT PARITY)
# ==============================================================================

class AdvancedEnemyBase extends Node3D:
	@export var monster_name: String = "Hill Archetype"
	@export var melee_max_hp: int = 2
	@export var ragdoll_mass: float = 4.2
	@export var ragdoll_duration: float = 3.8

	var _level_ref: Node3D = null
	var _player: Node3D = null
	var _home_pos: Vector3 = Vector3.ZERO
	var _theme: String = "knoll"
	var _palette: Dictionary = {}
	var _visual_root: Node3D = null
	var _body: StaticBody3D = null
	var _body_layer: int = 1
	var _solid_radius: float = 0.72
	var _use_solid_collider: bool = true
	var _settle_frames: int = 2

	var _anim_time: float = 0.0
	var _phase: float = 0.0
	var _is_dead: bool = false
	var _falling_to_death: bool = false
	var _melee_hp: int = 2
	var _hit_recoil_timer: float = 0.0
	var _knock_timer: float = 0.0
	var _knock_vel: Vector3 = Vector3.ZERO
	var _attack_cooldown: float = 0.0

	var _ragdoll_body: RigidBody3D = null
	var _ragdoll_timer: float = 0.0

	var _flash_active: bool = false
	var _flash_mat: StandardMaterial3D = null
	var _orig_materials: Dictionary = {}

	func _ready() -> void:
		_register_groups()

	func _register_groups() -> void:
		for grp in ["themed_monsters", "cast_puntable", "young_melee_target"]:
			if not is_in_group(grp):
				add_to_group(grp)

	func _init_base(level_node: Node3D, home_pos: Vector3, theme: String, default_name: String, cfg: Dictionary) -> void:
		_level_ref = level_node
		_home_pos = home_pos
		_theme = theme
		_palette = KitUtil.get_biome_palette(theme)
		monster_name = str(cfg.get("name", default_name))
		melee_max_hp = maxi(1, int(cfg.get("melee_hp", 2)))
		_melee_hp = melee_max_hp
		_phase = randf_range(0.0, TAU)
		_settle_frames = 2
		global_position = home_pos
		_register_groups()

	func _install_visual(visual: Node3D, build_collider: bool = true) -> void:
		if is_instance_valid(_visual_root):
			_visual_root.queue_free()
		_visual_root = visual
		_use_solid_collider = build_collider
		if is_instance_valid(_visual_root):
			add_child(_visual_root)
		if build_collider:
			_build_collision_body()
		else:
			_solid_radius = 0.72

	func _build_collision_body() -> void:
		if is_instance_valid(_body):
			_body.queue_free()
		_body = StaticBody3D.new()
		_body.name = "EnemyCollider"
		_body.collision_layer = _body_layer
		_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.72
		pmat.bounce = 0.16
		_body.physics_material_override = pmat
		var count := ExactColliderBuilder.populate_exact_colliders(_body, _visual_root, 0.14, 18)
		var aabb := _compute_visual_aabb(_visual_root)
		_solid_radius = clampf(maxf(aabb.size.x, aabb.size.z) * 0.5, 0.42, 2.2)
		if count == 0:
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(aabb.size.x, 0.65), maxf(aabb.size.y, 0.8), maxf(aabb.size.z, 0.65))
			var cs := CollisionShape3D.new()
			cs.shape = box
			cs.position = Vector3(aabb.get_center().x, maxf(aabb.get_center().y, box.size.y * 0.5), aabb.get_center().z)
			_body.add_child(cs)
		_visual_root.add_child(_body)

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

	func _set_body_solid(solid: bool) -> void:
		if is_instance_valid(_body):
			_body.collision_layer = _body_layer if solid else 0

	func set_player(player_node: Node3D) -> void:
		_player = player_node

	func reset_monster() -> void:
		_cleanup_ragdoll()
		_is_dead = false
		_falling_to_death = false
		_melee_hp = melee_max_hp
		_hit_recoil_timer = 0.0
		_knock_timer = 0.0
		_knock_vel = Vector3.ZERO
		_attack_cooldown = 0.0
		_set_flash(false)
		visible = true
		rotation = Vector3.ZERO
		global_position = _home_pos
		_settle_frames = 2
		if is_instance_valid(_visual_root):
			_visual_root.position = Vector3.ZERO
			_visual_root.rotation = Vector3.ZERO
		_set_body_solid(_use_solid_collider)
		_on_reset_archetype()

	func _on_reset_archetype() -> void:
		pass

	func take_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		return receive_young_melee_hit(hit_dir, damage, knockback_force)

	func receive_young_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		if _is_dead or is_instance_valid(_ragdoll_body):
			return {"hit": false, "killed": false, "was_latched": false, "enraged": false, "name": monster_name}

		var flat_dir := Vector3(hit_dir.x, 0.0, hit_dir.z)
		if flat_dir.length_squared() < 0.01:
			flat_dir = Vector3(0.0, 0.0, -1.0)
		else:
			flat_dir = flat_dir.normalized()

		var kb := maxf(12.0, knockback_force)
		_melee_hp -= maxi(1, damage)
		if _melee_hp <= 0:
			var launch := flat_dir * clampf(kb * 0.72, 10.0, 20.0) + Vector3.UP * 7.2
			receive_cast_punt(launch)
			if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
				_player.spawn_red_burst(global_position + Vector3(0.0, 0.45, 0.0), 16, 4.8)
			return {"hit": true, "killed": true, "was_latched": false, "enraged": false, "name": monster_name}

		_hit_recoil_timer = 0.34
		_knock_vel = flat_dir * clampf(kb * 0.52, 7.5, 14.5) + Vector3.UP * 5.8
		_knock_timer = 0.36
		_set_body_solid(false)
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(global_position + Vector3(0.0, 0.45, 0.0), 9, 3.4)
		return {"hit": true, "killed": false, "was_latched": false, "enraged": false, "name": monster_name}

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
		launch_vel.y = clampf(launch_vel.y, 4.8, 10.5)
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(global_position + Vector3(0.0, 0.4, 0.0), 12, 4.0)
		_spawn_physics_ragdoll(launch_vel, ragdoll_duration)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_biter_smash"):
			am.play_biter_smash()
		return true

	func _on_death_cleanup() -> void:
		pass

	func _step_ragdoll_and_knockback(delta: float, obey_ground: bool = true) -> bool:
		if is_instance_valid(_ragdoll_body):
			_ragdoll_timer -= delta
			if not _falling_to_death and _is_outside_path_or_in_chasm(_ragdoll_body.global_position):
				_falling_to_death = true
				if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
					_player.trigger_trick_callout("RING OUT! %s FELL!" % monster_name.to_upper(), 1.6)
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
				_begin_fall_to_death(_knock_vel, "RING OUT! %s FELL!" % monster_name.to_upper())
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
				_visual_root.rotation.x = -0.48 * clampf(_knock_timer / 0.36, 0.0, 1.0)
			if _knock_timer <= 0.0:
				_knock_vel = Vector3.ZERO
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = 0.0
				if obey_ground and _is_outside_path_or_in_chasm(global_position):
					_begin_fall_to_death(Vector3(0.0, -4.0, 0.0), "RING OUT! %s FELL!" % monster_name.to_upper())
					return true
				if obey_ground:
					global_position.y = _sample_ground_y(global_position.x, global_position.z, global_position.y) + 0.04
				_set_body_solid(_use_solid_collider)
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
		rb.name = "AdvEnemyRagdoll_" + monster_name.replace(" ", "")
		rb.mass = ragdoll_mass
		rb.collision_layer = 8
		rb.collision_mask = 1
		rb.continuous_cd = true
		rb.linear_damp = 0.60
		rb.angular_damp = 0.55
		var pmat := PhysicsMaterial.new()
		pmat.bounce = 0.08
		pmat.friction = 0.85
		rb.physics_material_override = pmat

		var rad := clampf(_solid_radius * 0.72, 0.44, 1.1)
		var col := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = rad
		col.shape = sph
		rb.add_child(col)

		get_parent().add_child(rb)
		rb.global_position = global_position + Vector3(0.0, rad + 0.12, 0.0)
		rb.linear_velocity = launch_vel
		rb.angular_velocity = Vector3(
			randf_range(-9.0, 9.0),
			randf_range(-11.0, 11.0),
			randf_range(-9.0, 9.0)
		)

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

	func _set_flash(active: bool, flash_color: Color = Color(1.0, 0.16, 0.10)) -> void:
		if active == _flash_active:
			return
		_flash_active = active
		if not is_instance_valid(_visual_root):
			return
		if active:
			if _flash_mat == null:
				_flash_mat = StandardMaterial3D.new()
				_flash_mat.roughness = 0.32
				_flash_mat.emission_enabled = true
				_flash_mat.emission_energy_multiplier = 2.1
			_flash_mat.albedo_color = flash_color
			_flash_mat.emission = flash_color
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
		else:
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
		if absf(pos.x - cx) > hw + margin + 0.35:
			return true
		return false

	func _check_cliff_drop_ahead(probe_pos: Vector3, drop_threshold: float = 4.5) -> bool:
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
				if delta_vec.y < -0.5 or delta_vec.y > 2.5:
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
		if flat.length_squared() < 0.001:
			flat = Vector3(0.0, 0.0, 1.0)
		else:
			flat = flat.normalized()
		var dir := (flat + Vector3(0.0, upward_boost, 0.0)).normalized()
		var imp := dir * clampf(knockback_speed, 10.0, 58.0)
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze and imp.is_finite():
					rb.sleeping = false
					rb.apply_central_impulse(imp * (0.70 if rb != target_body else 1.0))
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

	func _find_nearest_player_body() -> RigidBody3D:
		if not is_instance_valid(_player):
			return null
		var best: RigidBody3D = null
		var best_d := INF
		for prop in ["broken_shin", "giant_foot", "giant_thigh", "torso"]:
			var candidate: Variant = _player.get(prop)
			if candidate is RigidBody3D and is_instance_valid(candidate):
				var rb := candidate as RigidBody3D
				if not rb.visible or rb.freeze:
					continue
				var d := global_position.distance_squared_to(rb.global_position)
				if d < best_d:
					best_d = d
					best = rb
		return best

	func _get_player_torso() -> RigidBody3D:
		if not is_instance_valid(_player):
			return null
		var t: Variant = _player.get("torso")
		if t is RigidBody3D and is_instance_valid(t):
			return t as RigidBody3D
		return _find_nearest_player_body()


# ==============================================================================
#  1. CHARGER ARCHETYPE (BULL-RUSH + WILE E. COYOTE RING-OUT + WALL SMASH)
# ==============================================================================

class ChargerEnemy extends AdvancedEnemyBase:
	enum ChargerState {
		IDLE_PACE = 0,
		TELEGRAPH = 1,
		CHARGING = 2,
		RECOVER = 3,
	}

	@export var detect_radius: float = 12.0
	@export var telegraph_duration: float = 0.9
	@export var charge_speed: float = 15.5
	@export var charge_duration: float = 2.4
	@export var pace_radius: float = 2.6
	@export var pace_speed: float = 2.4
	@export var cliff_drop_threshold: float = 4.5
	@export var hit_knockback: float = 28.0

	var _state: int = ChargerState.IDLE_PACE
	var _state_timer: float = 0.0
	var _charge_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
	var _steam_root: Node3D = null
	var _steam_puffs: Array[MeshInstance3D] = []
	var _left_leg: Node3D = null
	var _right_leg: Node3D = null
	var _head_pivot: Node3D = null

	func setup_charger(level_node: Node3D, home_pos: Vector3, theme: String, cfg: Dictionary) -> void:
		var pal := KitUtil.get_biome_palette(theme)
		_init_base(level_node, home_pos, theme, str(pal["charger_name"]), cfg)
		detect_radius = float(cfg.get("detect_radius", 12.0))
		telegraph_duration = float(cfg.get("telegraph_duration", 0.9))
		charge_speed = float(cfg.get("charge_speed", 15.5))
		charge_duration = float(cfg.get("charge_duration", 2.4))
		pace_radius = float(cfg.get("pace_radius", 2.6))
		cliff_drop_threshold = float(cfg.get("cliff_drop_threshold", 4.5))
		hit_knockback = float(cfg.get("hit_knockback", 28.0))
		ragdoll_mass = 5.4

		var vis := _build_charger_visual()
		_install_visual(vis, true)
		global_position.y = _sample_ground_y(home_pos.x, home_pos.z, home_pos.y) + 0.04

	func _build_charger_visual() -> Node3D:
		var root := Node3D.new()
		root.name = "ChargerVisual"

		var primary_mat := KitUtil._make_mat(_palette["primary"], float(_palette["rough"]), float(_palette["metal"]))
		var sec_mat := KitUtil._make_mat(_palette["secondary"], float(_palette["rough"]) + 0.08, float(_palette["metal"]) * 0.7)
		var accent_mat := KitUtil._make_mat(_palette["accent"], 0.34, 0.42)
		var horn_mat := KitUtil._make_mat(Color(0.95, 0.92, 0.84), 0.35, 0.15)
		var eye_mat := KitUtil._make_mat(Color(1.0, 0.22, 0.12), 0.15, 0.0, Color(1.0, 0.18, 0.08), 2.4)
		var hoof_mat := KitUtil._make_mat(Color(0.14, 0.12, 0.12), 0.55, 0.20)

		# Heavy hunched bull/boar torso (sculpted beveled chest + rump)
		var chest_mesh := HighPolyMeshKit.make_beveled_box(Vector3(1.26, 0.96, 1.38), 0.22)
		KitUtil._add_mesh(root, chest_mesh, primary_mat, Vector3(0.0, 0.98, 0.12), Vector3(6.0, 0.0, 0.0), Vector3.ONE, "Chest")

		var rump_mesh := SphereMesh.new()
		rump_mesh.radius = 0.54
		rump_mesh.height = 1.02
		rump_mesh.radial_segments = 18
		rump_mesh.rings = 10
		KitUtil._add_mesh(root, rump_mesh, sec_mat, Vector3(0.0, 0.90, -0.52), Vector3.ZERO, Vector3(1.05, 0.92, 1.15), "Rump")

		# Shoulder armor ridge / biome crest
		var ridge_mesh := HighPolyMeshKit.make_beveled_box(Vector3(1.38, 0.34, 0.68), 0.09)
		KitUtil._add_mesh(root, ridge_mesh, accent_mat, Vector3(0.0, 1.38, 0.32), Vector3(-10.0, 0.0, 0.0), Vector3.ONE, "ShoulderCrest")

		# Lowered armored head + huge curved horns
		_head_pivot = Node3D.new()
		_head_pivot.name = "HeadPivot"
		_head_pivot.position = Vector3(0.0, 1.02, 0.84)
		root.add_child(_head_pivot)

		var head_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.78, 0.68, 0.74), 0.14)
		KitUtil._add_mesh(_head_pivot, head_mesh, primary_mat, Vector3(0.0, -0.06, 0.22), Vector3(14.0, 0.0, 0.0), Vector3.ONE, "Head")

		var snout_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.56, 0.36, 0.34), 0.08)
		KitUtil._add_mesh(_head_pivot, snout_mesh, sec_mat, Vector3(0.0, -0.22, 0.58), Vector3.ZERO, Vector3.ONE, "Snout")

		var nose_ring := HighPolyMeshKit.make_torus(0.14, 0.032, 18, 10)
		KitUtil._add_mesh(_head_pivot, nose_ring, accent_mat, Vector3(0.0, -0.34, 0.72), Vector3(72.0, 0.0, 0.0), Vector3.ONE, "NoseRing")

		var horn_mesh := HighPolyMeshKit.make_horn(0.11, 0.78, 0.42, 12)
		KitUtil._add_mesh(_head_pivot, horn_mesh, horn_mat, Vector3(-0.34, 0.18, 0.24), Vector3(42.0, -28.0, 56.0), Vector3.ONE, "HornL")
		KitUtil._add_mesh(_head_pivot, horn_mesh, horn_mat, Vector3(0.34, 0.18, 0.24), Vector3(42.0, 28.0, -56.0), Vector3(-1.0, 1.0, 1.0), "HornR")

		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.09
		eye_mesh.height = 0.18
		KitUtil._add_mesh(_head_pivot, eye_mesh, eye_mat, Vector3(-0.24, 0.06, 0.54), Vector3.ZERO, Vector3.ONE, "EyeL")
		KitUtil._add_mesh(_head_pivot, eye_mesh, eye_mat, Vector3(0.24, 0.06, 0.54), Vector3.ZERO, Vector3.ONE, "EyeR")

		# 4 sturdy stamping legs (front pair articulated for telegraph foot-stamping)
		var leg_mesh := HighPolyMeshKit.make_fluted_column(0.16, 0.68, 6, 12)
		var hoof_mesh := CylinderMesh.new()
		hoof_mesh.top_radius = 0.17
		hoof_mesh.bottom_radius = 0.20
		hoof_mesh.height = 0.16
		hoof_mesh.radial_segments = 12

		_left_leg = Node3D.new()
		_left_leg.position = Vector3(-0.44, 0.68, 0.46)
		root.add_child(_left_leg)
		KitUtil._add_mesh(_left_leg, leg_mesh, sec_mat, Vector3(0.0, -0.34, 0.0), Vector3.ZERO, Vector3.ONE, "FrontLegL")
		KitUtil._add_mesh(_left_leg, hoof_mesh, hoof_mat, Vector3(0.0, -0.62, 0.0), Vector3.ZERO, Vector3.ONE, "HoofFL")

		_right_leg = Node3D.new()
		_right_leg.position = Vector3(0.44, 0.68, 0.46)
		root.add_child(_right_leg)
		KitUtil._add_mesh(_right_leg, leg_mesh, sec_mat, Vector3(0.0, -0.34, 0.0), Vector3.ZERO, Vector3.ONE, "FrontLegR")
		KitUtil._add_mesh(_right_leg, hoof_mesh, hoof_mat, Vector3(0.0, -0.62, 0.0), Vector3.ZERO, Vector3.ONE, "HoofFR")

		KitUtil._add_mesh(root, leg_mesh, sec_mat, Vector3(-0.42, 0.34, -0.52), Vector3.ZERO, Vector3.ONE, "BackLegL")
		KitUtil._add_mesh(root, leg_mesh, sec_mat, Vector3(0.42, 0.34, -0.52), Vector3.ZERO, Vector3.ONE, "BackLegR")

		# Bright steam / dust telegraph puffs near nostrils
		_steam_root = Node3D.new()
		_steam_root.name = "SteamPuffs"
		_steam_root.position = Vector3(0.0, 0.82, 1.48)
		_steam_root.visible = false
		root.add_child(_steam_root)
		var puff_mesh := SphereMesh.new()
		puff_mesh.radius = 0.18
		puff_mesh.height = 0.36
		puff_mesh.radial_segments = 12
		puff_mesh.rings = 8
		var steam_mat := KitUtil._make_mat(
			Color(1.0, 0.96, 0.90, 0.85),
			0.4,
			0.0,
			Color(1.0, 0.68, 0.36),
			1.4,
			false,
			BaseMaterial3D.TRANSPARENCY_ALPHA
		)
		_steam_puffs.clear()
		for i in range(6):
			var side := -1.0 if (i % 2 == 0) else 1.0
			var puff := KitUtil._add_mesh(
				_steam_root,
				puff_mesh,
				steam_mat,
				Vector3(side * 0.24, 0.0, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				"SteamPuff_%d" % i
			)
			_steam_puffs.append(puff)

		return root

	func _on_reset_archetype() -> void:
		_state = ChargerState.IDLE_PACE
		_state_timer = 0.0
		_charge_dir = Vector3(0.0, 0.0, 1.0)
		if is_instance_valid(_steam_root):
			_steam_root.visible = false

	func _on_death_cleanup() -> void:
		if is_instance_valid(_steam_root):
			_steam_root.visible = false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _settle_frames > 0:
			_settle_frames -= 1
			return
		_anim_time += delta
		if _attack_cooldown > 0.0:
			_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

		if _step_ragdoll_and_knockback(delta, true):
			return

		if not _is_player_climbing():
			_step_idle_pace(delta)
			return

		var target_body := _find_nearest_player_body()
		if target_body == null:
			_step_idle_pace(delta)
			return

		var dist_sq := global_position.distance_squared_to(target_body.global_position)
		if _state == ChargerState.IDLE_PACE and dist_sq > 1800.0:
			return

		match _state:
			ChargerState.IDLE_PACE:
				_step_idle_pace(delta)
				if _attack_cooldown <= 0.0 and dist_sq <= detect_radius * detect_radius:
					_enter_telegraph(target_body)
			ChargerState.TELEGRAPH:
				_step_telegraph(delta, target_body)
			ChargerState.CHARGING:
				_step_charging(delta, target_body)
			ChargerState.RECOVER:
				_step_recover(delta)

		if not _is_dead and _state != ChargerState.CHARGING and _is_outside_path_or_in_chasm(global_position):
			_begin_fall_to_death(Vector3(0.0, -3.5, 0.0), "CHARGER RING-OUT!")
			return

		if not _is_dead:
			_enforce_no_clip()

	func _step_idle_pace(delta: float) -> void:
		_set_flash(false)
		if is_instance_valid(_steam_root):
			_steam_root.visible = false
		var target_x := _home_pos.x + sin(_anim_time * 0.9 + _phase) * pace_radius
		var target_z := _home_pos.z + cos(_anim_time * 0.65 + _phase) * (pace_radius * 0.35)
		if is_instance_valid(_level_ref) and _level_ref.has_method("sample_spine"):
			var sp: Dictionary = _level_ref.sample_spine(target_z)
			var cx := float(sp.get("x", 0.0))
			var hw := maxf(1.5, float(sp.get("half_width", 5.5)) - 0.9)
			target_x = clampf(target_x, cx - hw, cx + hw)
		var dest := Vector3(target_x, _sample_ground_y(target_x, target_z, _home_pos.y) + 0.04, target_z)
		var diff := dest - global_position
		var step := pace_speed * delta
		if diff.length() > step and diff.length_squared() > 0.001:
			var np := global_position + diff.normalized() * step
			np.y = _sample_ground_y(np.x, np.z, np.y) + 0.04
			if np.is_finite():
				global_position = np
			_face_dir(diff, 4.5 * delta)
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(8.0 * delta, 0.0, 1.0))
			_visual_root.position.y = absf(sin(_anim_time * 5.0 + _phase)) * 0.08
		if is_instance_valid(_left_leg) and is_instance_valid(_right_leg):
			_left_leg.rotation.x = sin(_anim_time * 6.0) * 0.22
			_right_leg.rotation.x = -sin(_anim_time * 6.0) * 0.22

	func _enter_telegraph(target_body: RigidBody3D) -> void:
		_state = ChargerState.TELEGRAPH
		_state_timer = telegraph_duration
		var to_p := target_body.global_position - global_position
		to_p.y = 0.0
		_charge_dir = to_p.normalized() if to_p.length_squared() > 0.01 else Vector3(0.0, 0.0, 1.0)
		_face_dir(_charge_dir)
		if is_instance_valid(_steam_root):
			_steam_root.visible = true

	func _step_telegraph(delta: float, target_body: RigidBody3D) -> void:
		_state_timer -= delta
		var progress := clampf(1.0 - (_state_timer / maxf(0.05, telegraph_duration)), 0.0, 1.0)
		# Track player gently during first 65% of telegraph, then LOCK direction!
		if progress < 0.65:
			var to_p := target_body.global_position - global_position
			to_p.y = 0.0
			if to_p.length_squared() > 0.04:
				_charge_dir = _charge_dir.lerp(to_p.normalized(), clampf(6.0 * delta, 0.0, 1.0)).normalized()
				_face_dir(_charge_dir)

		# Angry red glow flash + lean forward + frantic hoof stamping
		_set_flash(sin(_anim_time * 26.0) > -0.25, Color(1.0, 0.16, 0.08))
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = lerpf(0.0, 0.30, progress)
			_visual_root.position.y = absf(sin(_anim_time * 22.0)) * 0.14
		if is_instance_valid(_left_leg) and is_instance_valid(_right_leg):
			_left_leg.rotation.x = sin(_anim_time * 28.0) * 0.65
			_right_leg.rotation.x = -sin(_anim_time * 28.0) * 0.65

		# Animate bright steam/dust puffs shooting out from nostrils
		if is_instance_valid(_steam_root):
			_steam_root.visible = true
			for i in range(_steam_puffs.size()):
				var puff := _steam_puffs[i]
				if not is_instance_valid(puff):
					continue
				var side := -1.0 if (i % 2 == 0) else 1.0
				var cycle := fmod(_anim_time * 3.8 + float(i) * 0.27, 1.0)
				puff.position = Vector3(
					side * (0.24 + cycle * 0.72),
					cycle * 0.58,
					cycle * 0.38
				)
				var s := lerpf(0.55, 1.85, cycle) * (1.0 - cycle * 0.35)
				puff.scale = Vector3.ONE * s

		if _state_timer <= 0.0:
			_state = ChargerState.CHARGING
			_state_timer = charge_duration
			_set_flash(true, Color(1.0, 0.14, 0.06))
			if is_instance_valid(_steam_root):
				_steam_root.visible = false

	func _step_charging(delta: float, target_body: RigidBody3D) -> void:
		_state_timer -= delta
		# Locked straight rocket charge (cannot turn sharply!)
		var next_pos := global_position + _charge_dir * (charge_speed * delta)

		# Wile E. Coyote cliff-edge Ring-Out check via downward raycast (> 4.5m drop!)
		var probe := next_pos + _charge_dir * 0.65
		if _check_cliff_drop_ahead(probe, cliff_drop_threshold) or _is_outside_path_or_in_chasm(next_pos):
			global_position = next_pos
			var tumble_vel := _charge_dir * (charge_speed * 0.82) + Vector3(0.0, 2.2, 0.0)
			_begin_fall_to_death(tumble_vel, "CHARGER RING-OUT!")
			return

		next_pos.y = _sample_ground_y(next_pos.x, next_pos.z, next_pos.y) + 0.04
		if next_pos.is_finite():
			global_position = next_pos
		_face_dir(_charge_dir)

		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = 0.24
			_visual_root.position.y = absf(sin(_anim_time * 24.0)) * 0.16
		if is_instance_valid(_left_leg) and is_instance_valid(_right_leg):
			_left_leg.rotation.x = sin(_anim_time * 24.0) * 0.82
			_right_leg.rotation.x = -sin(_anim_time * 24.0) * 0.82

		# Check nearby breakable walls ("breakable_walls" group) and shatter them on slam!
		if _check_and_shatter_breakable_walls():
			_state = ChargerState.RECOVER
			_state_timer = 1.15
			_attack_cooldown = 1.8
			_set_flash(false)
			return

		# Check player collision during charge!
		if _attack_cooldown <= 0.0:
			var dist := global_position.distance_to(target_body.global_position)
			if dist <= maxf(1.55, _solid_radius + 0.85):
				_attack_cooldown = 1.65
				var hit_dir := (_charge_dir * 0.8 + (target_body.global_position - global_position).normalized() * 0.2)
				_apply_player_hit(target_body, hit_dir, hit_knockback, 0.52, 16)
				if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
					_player.trigger_trick_callout("GORED BY %s!" % monster_name.to_upper(), 1.5)
				_state = ChargerState.RECOVER
				_state_timer = 1.1
				_set_flash(false)
				return

		if _state_timer <= 0.0:
			_state = ChargerState.RECOVER
			_state_timer = 1.25
			_attack_cooldown = 1.4
			_set_flash(false)

	func _check_and_shatter_breakable_walls() -> bool:
		var tree := get_tree()
		if tree == null:
			return false
		var walls := tree.get_nodes_in_group("breakable_walls")
		for w in walls:
			if not (w is Node3D) or not is_instance_valid(w):
				continue
			var wn := w as Node3D
			var already_broken: Variant = wn.get("_is_shattered")
			if already_broken is bool and already_broken:
				continue
			if global_position.distance_to(wn.global_position) <= 2.65:
				if wn.has_method("shatter"):
					wn.call("shatter", global_position, _charge_dir)
				elif wn.has_method("_shatter"):
					wn.call("_shatter", global_position, _charge_dir)
				if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
					_player.trigger_trick_callout("CHARGER WALL SMASH!", 1.8)
				return true
		return false

	func _step_recover(delta: float) -> void:
		_state_timer -= delta
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = lerpf(_visual_root.rotation.x, -0.10, clampf(6.0 * delta, 0.0, 1.0))
			_visual_root.position.y = absf(sin(_anim_time * 4.0)) * 0.04
		if _state_timer <= 0.0:
			_state = ChargerState.IDLE_PACE


# ==============================================================================
#  2. LOBBER ARCHETYPE + BALLISTIC PROJECTILE ("RETURN TO SENDER!")
# ==============================================================================

class LobberProjectile extends Node3D:
	const GRAVITY := 18.0

	var _owner_lobber: Node3D = null
	var _player: Node3D = null
	var _level_ref: Node3D = null
	var _vel: Vector3 = Vector3.ZERO
	var _target_pos: Vector3 = Vector3.ZERO
	var _flight_time: float = 1.4
	var _elapsed: float = 0.0
	var _is_reflected: bool = false
	var _is_done: bool = false
	var _hit_radius: float = 1.05
	var _ring_node: MeshInstance3D = null
	var _visual: Node3D = null
	var _spin_axis: Vector3 = Vector3(1.0, 0.6, 0.3).normalized()

	func _ready() -> void:
		for grp in ["cast_puntable", "themed_monsters", "young_melee_target"]:
			if not is_in_group(grp):
				add_to_group(grp)

	func setup_projectile(
		owner_lobber: Node3D,
		player: Node3D,
		level_ref: Node3D,
		start_pos: Vector3,
		target_pos: Vector3,
		proj_type: String,
		pal: Dictionary
	) -> void:
		_owner_lobber = owner_lobber
		_player = player
		_level_ref = level_ref
		_target_pos = target_pos
		global_position = start_pos

		var horiz := Vector2(target_pos.x - start_pos.x, target_pos.z - start_pos.z).length()
		_flight_time = clampf(horiz / 11.0, 0.95, 2.25)
		var vx := (target_pos.x - start_pos.x) / _flight_time
		var vz := (target_pos.z - start_pos.z) / _flight_time
		var vy := (target_pos.y - start_pos.y + 0.5 * GRAVITY * _flight_time * _flight_time) / _flight_time
		_vel = Vector3(vx, vy, vz)

		_visual = _build_projectile_visual(proj_type, pal)
		add_child(_visual)
		_spawn_target_ring(pal)

	func _build_projectile_visual(proj_type: String, pal: Dictionary) -> Node3D:
		var v := Node3D.new()
		v.name = "ProjectileMesh"
		var accent_col: Color = pal.get("accent", Color(0.95, 0.78, 0.22))
		var glow_col: Color = pal.get("glow", Color(1.0, 0.6, 0.2))

		match proj_type:
			"brass_bell":
				var brass := KitUtil._make_mat(Color(0.94, 0.76, 0.24), 0.26, 0.78)
				var dark_brass := KitUtil._make_mat(Color(0.54, 0.40, 0.12), 0.35, 0.72)
				var bell := CylinderMesh.new()
				bell.top_radius = 0.22
				bell.bottom_radius = 0.48
				bell.height = 0.68
				bell.radial_segments = 18
				KitUtil._add_mesh(v, bell, brass, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "BellBody")
				var rim := HighPolyMeshKit.make_torus(0.46, 0.07, 20, 10)
				KitUtil._add_mesh(v, rim, brass, Vector3(0.0, -0.32, 0.0), Vector3.ZERO, Vector3.ONE, "BellRim")
				var clapper := SphereMesh.new()
				clapper.radius = 0.14
				clapper.height = 0.28
				KitUtil._add_mesh(v, clapper, dark_brass, Vector3(0.0, -0.38, 0.0), Vector3.ZERO, Vector3.ONE, "Clapper")
			"snowball":
				var snow := KitUtil._make_mat(Color(0.94, 0.97, 1.0), 0.58, 0.04, Color(0.45, 0.75, 1.0), 0.25)
				var rock := HighPolyMeshKit.make_sculpted_rock(0.52, 7, Vector3(1.0, 0.96, 1.02), 18, 12)
				KitUtil._add_mesh(v, rock, snow, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Snowball")
			"ramen_bowl":
				var bowl_mat := KitUtil._make_mat(Color(0.84, 0.14, 0.14), 0.28, 0.18)
				var broth_mat := KitUtil._make_mat(Color(0.96, 0.84, 0.56), 0.22, 0.05)
				var noodle_mat := KitUtil._make_mat(Color(0.98, 0.90, 0.42), 0.45, 0.0)
				var bowl := CylinderMesh.new()
				bowl.top_radius = 0.54
				bowl.bottom_radius = 0.30
				bowl.height = 0.42
				bowl.radial_segments = 20
				KitUtil._add_mesh(v, bowl, bowl_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Bowl")
				var broth := CylinderMesh.new()
				broth.top_radius = 0.48
				broth.bottom_radius = 0.48
				broth.height = 0.06
				KitUtil._add_mesh(v, broth, broth_mat, Vector3(0.0, 0.19, 0.0), Vector3.ZERO, Vector3.ONE, "Broth")
				var noodles := HighPolyMeshKit.make_torus(0.26, 0.09, 18, 10)
				KitUtil._add_mesh(v, noodles, noodle_mat, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, "Noodles")
				var stick := CylinderMesh.new()
				stick.top_radius = 0.025
				stick.bottom_radius = 0.035
				stick.height = 0.95
				var wood := KitUtil._make_mat(Color(0.68, 0.46, 0.24), 0.65, 0.0)
				KitUtil._add_mesh(v, stick, wood, Vector3(0.18, 0.38, 0.0), Vector3(0.0, 0.0, -38.0), Vector3.ONE, "Chopstick1")
				KitUtil._add_mesh(v, stick, wood, Vector3(0.26, 0.36, 0.08), Vector3(8.0, 0.0, -32.0), Vector3.ONE, "Chopstick2")
			"lightning_orb":
				var core_mat := KitUtil._make_mat(Color(0.86, 0.98, 1.0), 0.15, 0.1, glow_col, 3.2)
				var ring_mat := KitUtil._make_mat(accent_col, 0.22, 0.55, accent_col, 1.8)
				var core := SphereMesh.new()
				core.radius = 0.38
				core.height = 0.76
				KitUtil._add_mesh(v, core, core_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "Core")
				var r1 := HighPolyMeshKit.make_torus(0.52, 0.055, 22, 10)
				KitUtil._add_mesh(v, r1, ring_mat, Vector3.ZERO, Vector3(45.0, 0.0, 20.0), Vector3.ONE, "ArcRing1")
				KitUtil._add_mesh(v, r1, ring_mat, Vector3.ZERO, Vector3(-45.0, 35.0, 0.0), Vector3.ONE, "ArcRing2")
			"magma_rock":
				var lava := KitUtil._make_mat(Color(0.24, 0.14, 0.12), 0.74, 0.12, Color(1.0, 0.36, 0.06), 1.4)
				var crag := HighPolyMeshKit.make_sculpted_rock(0.52, 19, Vector3(1.1, 0.92, 1.05), 18, 12)
				KitUtil._add_mesh(v, crag, lava, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "MagmaRock")
			"mustard_jug":
				var jug_mat := KitUtil._make_mat(Color(0.96, 0.78, 0.12), 0.34, 0.08)
				var cap_mat := KitUtil._make_mat(Color(0.88, 0.18, 0.14), 0.32, 0.08)
				var body := CylinderMesh.new()
				body.top_radius = 0.32
				body.bottom_radius = 0.36
				body.height = 0.72
				body.radial_segments = 18
				KitUtil._add_mesh(v, body, jug_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "JugBody")
				var nozzle := CylinderMesh.new()
				nozzle.top_radius = 0.04
				nozzle.bottom_radius = 0.18
				nozzle.height = 0.32
				KitUtil._add_mesh(v, nozzle, jug_mat, Vector3(0.0, 0.50, 0.0), Vector3.ZERO, Vector3.ONE, "Nozzle")
				var band := CylinderMesh.new()
				band.top_radius = 0.365
				band.bottom_radius = 0.365
				band.height = 0.20
				KitUtil._add_mesh(v, band, cap_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "LabelBand")
			_:
				# Giant Acorn (beanstalk / knoll / default)
				var nut_mat := KitUtil._make_mat(Color(0.56, 0.34, 0.16), 0.44, 0.08)
				var cap_mat := KitUtil._make_mat(Color(0.32, 0.20, 0.10), 0.78, 0.05)
				var nut := SphereMesh.new()
				nut.radius = 0.42
				nut.height = 0.96
				nut.radial_segments = 18
				nut.rings = 12
				KitUtil._add_mesh(v, nut, nut_mat, Vector3(0.0, -0.06, 0.0), Vector3.ZERO, Vector3.ONE, "AcornNut")
				var cap := HighPolyMeshKit.make_ornate_dome(0.48, 0.36, 12, 18)
				KitUtil._add_mesh(v, cap, cap_mat, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, Vector3.ONE, "AcornCap")
				var stem := CylinderMesh.new()
				stem.top_radius = 0.05
				stem.bottom_radius = 0.07
				stem.height = 0.24
				KitUtil._add_mesh(v, stem, cap_mat, Vector3(0.0, 0.58, 0.0), Vector3(12.0, 0.0, 0.0), Vector3.ONE, "Stem")

		return v

	func _spawn_target_ring(pal: Dictionary) -> void:
		if get_parent() == null:
			return
		var ring := MeshInstance3D.new()
		ring.name = "LobberTargetRing"
		ring.mesh = HighPolyMeshKit.make_torus(1.45, 0.11, 28, 12)
		var ring_col: Color = pal.get("glow", Color(1.0, 0.26, 0.12))
		ring.material_override = KitUtil._make_mat(
			Color(1.0, 0.26, 0.12, 0.88),
			0.2,
			0.0,
			ring_col.lerp(Color(1.0, 0.20, 0.08), 0.65),
			2.6,
			true,
			BaseMaterial3D.TRANSPARENCY_ALPHA
		)
		get_parent().add_child(ring)
		ring.global_position = _target_pos + Vector3(0.0, 0.10, 0.0)
		_ring_node = ring

	func receive_cast_punt(_impulse: Vector3) -> bool:
		return _reflect_to_sender()

	func take_melee_hit(_hit_dir: Vector3, _damage: int = 1, _knockback_force: float = 24.0) -> Dictionary:
		var ok := _reflect_to_sender()
		return {"hit": ok, "killed": ok, "was_latched": false, "enraged": false, "name": "Projectile"}

	func receive_young_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		return take_melee_hit(hit_dir, damage, knockback_force)

	func _reflect_to_sender() -> bool:
		if _is_done or _is_reflected:
			return false
		_is_reflected = true
		_cleanup_ring()
		if is_instance_valid(_owner_lobber):
			var to_owner := (_owner_lobber.global_position + Vector3(0.0, 1.0, 0.0)) - global_position
			var dir := to_owner.normalized() if to_owner.length_squared() > 0.01 else Vector3(0.0, 0.2, -1.0)
			_vel = dir * 26.0
		else:
			_vel = -_vel * 1.4
		if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("RETURN TO SENDER!", 2.0)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_biter_smash"):
			am.play_biter_smash()
		return true

	func _physics_process(delta: float) -> void:
		if _is_done or delta <= 0.0 or not is_finite(delta):
			return
		_elapsed += delta

		if is_instance_valid(_visual):
			_visual.rotate(_spin_axis, delta * (12.0 if _is_reflected else 5.5))

		if _is_reflected:
			if is_instance_valid(_owner_lobber):
				var target := _owner_lobber.global_position + Vector3(0.0, 1.0, 0.0)
				var to_owner := target - global_position
				if to_owner.length() <= 1.65:
					if _owner_lobber.has_method("receive_cast_punt"):
						var blast_dir := to_owner.normalized() if to_owner.length_squared() > 0.01 else Vector3(0.0, 0.5, -1.0)
						_owner_lobber.call("receive_cast_punt", blast_dir * 24.0 + Vector3.UP * 8.0)
					_finish()
					return
				_vel = to_owner.normalized() * 26.0
			global_position += _vel * delta
			if _elapsed > 5.0:
				_finish()
			return

		# Ballistic parabola under g = 18.0
		_vel.y -= GRAVITY * delta
		global_position += _vel * delta

		# Shrink ground target ring smoothly as impact approaches
		var frac := clampf(_elapsed / maxf(0.1, _flight_time), 0.0, 1.0)
		if is_instance_valid(_ring_node):
			var s := lerpf(1.35, 0.22, frac)
			_ring_node.scale = Vector3(s, 1.0, s)

		# Check direct hit on player
		if is_instance_valid(_player):
			for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
				var c: Variant = _player.get(prop)
				if c is RigidBody3D and is_instance_valid(c):
					var rb := c as RigidBody3D
					if not rb.visible or rb.freeze:
						continue
					if global_position.distance_to(rb.global_position) <= _hit_radius:
						var flat := Vector3(_vel.x, 0.0, _vel.z)
						if flat.length_squared() < 0.01:
							flat = Vector3(0.0, 0.0, 1.0)
						var imp := (flat.normalized() + Vector3(0.0, 0.55, 0.0)).normalized() * 22.0
						for p2 in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
							var c2: Variant = _player.get(p2)
							if c2 is RigidBody3D and is_instance_valid(c2):
								var rb2 := c2 as RigidBody3D
								if rb2.visible and not rb2.freeze:
									rb2.sleeping = false
									rb2.apply_central_impulse(imp * (0.7 if rb2 != rb else 1.0))
						if _player.has_method("spawn_red_burst"):
							_player.spawn_red_burst(rb.global_position, 12, 3.6)
						if _player.has_method("take_hazard_damage"):
							_player.take_hazard_damage("moving_obstacle")
						var am := get_node_or_null("/root/AudioManager")
						if am != null and am.has_method("play_patrol_bonk"):
							am.play_patrol_bonk()
						_finish()
						return

		# Ground impact check
		var ground_y := _target_pos.y
		if is_instance_valid(_level_ref) and _level_ref.has_method("sample_surface_y"):
			ground_y = float(_level_ref.sample_surface_y(global_position.x, global_position.z))
		if global_position.y <= ground_y + 0.25 or _elapsed >= _flight_time + 1.2:
			_finish()

	func _cleanup_ring() -> void:
		if is_instance_valid(_ring_node):
			_ring_node.queue_free()
		_ring_node = null

	func _finish() -> void:
		if _is_done:
			return
		_is_done = true
		_cleanup_ring()
		queue_free()

	func _exit_tree() -> void:
		_cleanup_ring()


class LobberEnemy extends AdvancedEnemyBase:
	@export var detect_radius: float = 24.0
	@export var throw_interval: float = 3.2
	@export var windup_duration: float = 0.55

	var _throw_timer: float = 1.6
	var _windup_timer: float = 0.0
	var _throw_arm: Node3D = null
	var _held_preview: Node3D = null
	var _active_projectiles: Array[Node3D] = []
	var _projectile_type: String = "acorn"

	func setup_lobber(level_node: Node3D, perch_pos: Vector3, theme: String, cfg: Dictionary) -> void:
		var pal := KitUtil.get_biome_palette(theme)
		_init_base(level_node, perch_pos, theme, str(pal["lobber_name"]), cfg)
		detect_radius = float(cfg.get("detect_radius", 24.0))
		throw_interval = float(cfg.get("throw_interval", 3.2))
		windup_duration = float(cfg.get("windup_duration", 0.55))
		_projectile_type = str(cfg.get("projectile", pal["projectile"]))
		_throw_timer = randf_range(0.9, throw_interval * 0.75)
		ragdoll_mass = 3.6

		var vis := _build_lobber_visual()
		_install_visual(vis, true)
		global_position = perch_pos

	func _build_lobber_visual() -> Node3D:
		var root := Node3D.new()
		root.name = "LobberVisual"

		var primary_mat := KitUtil._make_mat(_palette["primary"], float(_palette["rough"]), float(_palette["metal"]))
		var sec_mat := KitUtil._make_mat(_palette["secondary"], float(_palette["rough"]) + 0.08, float(_palette["metal"]) * 0.6)
		var accent_mat := KitUtil._make_mat(_palette["accent"], 0.32, 0.45)
		var eye_mat := KitUtil._make_mat(Color(1.0, 0.92, 0.24), 0.15, 0.0, Color(1.0, 0.80, 0.18), 2.0)

		# Perched pedestal base + sturdy legs
		var ped_mesh := HighPolyMeshKit.make_fluted_column(0.56, 0.34, 8, 16)
		KitUtil._add_mesh(root, ped_mesh, sec_mat, Vector3(0.0, 0.17, 0.0), Vector3.ZERO, Vector3.ONE, "Pedestal")

		var torso_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.86, 1.05, 0.76), 0.16)
		KitUtil._add_mesh(root, torso_mesh, primary_mat, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3.ONE, "Torso")

		var belt_mesh := HighPolyMeshKit.make_torus(0.46, 0.08, 20, 10)
		KitUtil._add_mesh(root, belt_mesh, accent_mat, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3.ONE, "Belt")

		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.36
		head_mesh.height = 0.72
		head_mesh.radial_segments = 18
		head_mesh.rings = 10
		KitUtil._add_mesh(root, head_mesh, primary_mat, Vector3(0.0, 1.66, 0.06), Vector3.ZERO, Vector3.ONE, "Head")

		var hat_mesh := HighPolyMeshKit.make_ornate_dome(0.42, 0.36, 10, 16)
		KitUtil._add_mesh(root, hat_mesh, accent_mat, Vector3(0.0, 1.88, 0.04), Vector3.ZERO, Vector3.ONE, "Hat")

		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.08
		eye_mesh.height = 0.16
		KitUtil._add_mesh(root, eye_mesh, eye_mat, Vector3(-0.14, 1.70, 0.36), Vector3.ZERO, Vector3.ONE, "EyeL")
		KitUtil._add_mesh(root, eye_mesh, eye_mat, Vector3(0.14, 1.70, 0.36), Vector3.ZERO, Vector3.ONE, "EyeR")

		# Oversized throwing arm pivot
		_throw_arm = Node3D.new()
		_throw_arm.name = "ThrowArm"
		_throw_arm.position = Vector3(0.56, 1.32, 0.04)
		root.add_child(_throw_arm)

		var arm_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.28, 0.94, 0.28), 0.07)
		KitUtil._add_mesh(_throw_arm, arm_mesh, sec_mat, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3.ONE, "ArmShaft")

		var glove_mesh := SphereMesh.new()
		glove_mesh.radius = 0.22
		glove_mesh.height = 0.44
		KitUtil._add_mesh(_throw_arm, glove_mesh, accent_mat, Vector3(0.0, 0.88, 0.0), Vector3.ZERO, Vector3.ONE, "Hand")

		# Visible preview orb held overhead during windup
		_held_preview = Node3D.new()
		_held_preview.name = "HeldPreview"
		_held_preview.position = Vector3(0.0, 1.18, 0.0)
		_held_preview.visible = false
		_throw_arm.add_child(_held_preview)
		var prev_mesh := SphereMesh.new()
		prev_mesh.radius = 0.32
		prev_mesh.height = 0.64
		var prev_mat := KitUtil._make_mat(_palette["accent"], 0.3, 0.2, _palette["glow"], 1.4)
		KitUtil._add_mesh(_held_preview, prev_mesh, prev_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "PreviewBall")

		# Off-hand balancing arm
		KitUtil._add_mesh(root, arm_mesh, sec_mat, Vector3(-0.56, 0.96, 0.14), Vector3(24.0, 0.0, 18.0), Vector3(0.9, 0.85, 0.9), "OffArm")

		return root

	func _on_reset_archetype() -> void:
		_throw_timer = 1.4
		_windup_timer = 0.0
		_clear_projectiles()
		if is_instance_valid(_held_preview):
			_held_preview.visible = false

	func _on_death_cleanup() -> void:
		if is_instance_valid(_held_preview):
			_held_preview.visible = false

	func _clear_projectiles() -> void:
		for p in _active_projectiles:
			if is_instance_valid(p):
				p.queue_free()
		_active_projectiles.clear()

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _settle_frames > 0:
			_settle_frames -= 1
			return
		_anim_time += delta

		if _step_ragdoll_and_knockback(delta, false):
			return

		if not _is_player_climbing():
			return

		var target_body := _get_player_torso()
		if target_body == null:
			return

		var dist := global_position.distance_to(target_body.global_position)
		if dist > detect_radius:
			if is_instance_valid(_held_preview):
				_held_preview.visible = false
			return

		# Aim toward player
		var to_p := target_body.global_position - global_position
		_face_dir(to_p, 4.0 * delta)

		if _windup_timer > 0.0:
			_windup_timer -= delta
			var frac := clampf(1.0 - (_windup_timer / maxf(0.05, windup_duration)), 0.0, 1.0)
			if is_instance_valid(_throw_arm):
				_throw_arm.rotation.x = lerpf(-0.95, 0.35, frac)
			if is_instance_valid(_held_preview):
				_held_preview.visible = true
				_held_preview.scale = Vector3.ONE * lerpf(0.6, 1.15, frac)
			if _windup_timer <= 0.0:
				_launch_projectile(target_body)
				_throw_timer = throw_interval
				if is_instance_valid(_held_preview):
					_held_preview.visible = false
		else:
			_throw_timer -= delta
			if is_instance_valid(_throw_arm):
				_throw_arm.rotation.x = lerpf(_throw_arm.rotation.x, sin(_anim_time * 3.0) * 0.16, clampf(6.0 * delta, 0.0, 1.0))
			if _throw_timer <= 0.0:
				_windup_timer = windup_duration

		if is_instance_valid(_visual_root):
			_visual_root.position.y = sin(_anim_time * 3.6 + _phase) * 0.05

	func _launch_projectile(target_body: RigidBody3D) -> void:
		if not is_inside_tree() or get_parent() == null:
			return
		var proj := LobberProjectile.new()
		proj.name = "LobberProj_" + _projectile_type
		get_parent().add_child(proj)

		var start_pos := global_position + Vector3(0.0, 2.25, 0.0)
		var lead := target_body.linear_velocity * 0.25
		lead.y = 0.0
		var landing := target_body.global_position + lead.limit_length(2.4)
		landing.y = _sample_ground_y(landing.x, landing.z, target_body.global_position.y)

		proj.setup_projectile(self, _player, _level_ref, start_pos, landing, _projectile_type, _palette)
		_active_projectiles.append(proj)


# ==============================================================================
#  3. SWOOPER ARCHETYPE (OVERHEAD CIRCLE + SHADOW TELEGRAPH + U-ARC DIVE)
# ==============================================================================

class SwooperEnemy extends AdvancedEnemyBase:
	enum SwoopState {
		CIRCLING = 0,
		TELEGRAPH = 1,
		DIVING = 2,
	}

	@export var hover_height: float = 6.5
	@export var orbit_radius: float = 4.6
	@export var orbit_speed: float = 1.25
	@export var detect_xz_radius: float = 10.5
	@export var telegraph_duration: float = 0.65
	@export var dive_duration: float = 1.35
	@export var dive_cooldown: float = 2.8

	var _hover_center: Vector3 = Vector3.ZERO
	var _state: int = SwoopState.CIRCLING
	var _state_timer: float = 0.0
	var _orbit_angle: float = 0.0
	var _dive_start: Vector3 = Vector3.ZERO
	var _dive_low: Vector3 = Vector3.ZERO
	var _dive_end: Vector3 = Vector3.ZERO
	var _dive_hit_done: bool = false

	var _left_wing: Node3D = null
	var _right_wing: Node3D = null
	var _shadow_ring: Node3D = null

	func setup_swooper(level_node: Node3D, hover_center: Vector3, theme: String, cfg: Dictionary) -> void:
		var pal := KitUtil.get_biome_palette(theme)
		_hover_center = hover_center
		hover_height = float(cfg.get("hover_height", 6.5))
		orbit_radius = float(cfg.get("orbit_radius", 4.6))
		orbit_speed = float(cfg.get("orbit_speed", 1.25))
		detect_xz_radius = float(cfg.get("detect_xz_radius", 10.5))
		telegraph_duration = float(cfg.get("telegraph_duration", 0.65))
		dive_duration = float(cfg.get("dive_duration", 1.35))
		dive_cooldown = float(cfg.get("dive_cooldown", 2.8))

		var start_pos := Vector3(hover_center.x + orbit_radius, hover_center.y + hover_height, hover_center.z)
		_init_base(level_node, start_pos, theme, str(pal["swooper_name"]), cfg)
		ragdoll_mass = 2.8
		_orbit_angle = randf_range(0.0, TAU)

		var vis := _build_swooper_visual()
		_install_visual(vis, false)
		_build_shadow_telegraph()

	func _build_swooper_visual() -> Node3D:
		var root := Node3D.new()
		root.name = "SwooperVisual"

		var primary_mat := KitUtil._make_mat(_palette["primary"], float(_palette["rough"]), float(_palette["metal"]))
		var sec_mat := KitUtil._make_mat(_palette["secondary"], float(_palette["rough"]) + 0.06, float(_palette["metal"]) * 0.8)
		var accent_mat := KitUtil._make_mat(_palette["accent"], 0.30, 0.35)
		var eye_mat := KitUtil._make_mat(Color(1.0, 0.85, 0.14), 0.15, 0.0, Color(1.0, 0.72, 0.12), 2.2)

		# Streamlined avian / aerial drone body
		var body_mesh := SphereMesh.new()
		body_mesh.radius = 0.42
		body_mesh.height = 1.24
		body_mesh.radial_segments = 18
		body_mesh.rings = 10
		KitUtil._add_mesh(root, body_mesh, primary_mat, Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3(0.95, 1.05, 0.82), "Body")

		# Head + sharp beak + crest
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.28
		head_mesh.height = 0.56
		KitUtil._add_mesh(root, head_mesh, sec_mat, Vector3(0.0, 0.14, 0.62), Vector3.ZERO, Vector3.ONE, "Head")

		var beak_mesh := CylinderMesh.new()
		beak_mesh.top_radius = 0.02
		beak_mesh.bottom_radius = 0.13
		beak_mesh.height = 0.38
		beak_mesh.radial_segments = 12
		KitUtil._add_mesh(root, beak_mesh, accent_mat, Vector3(0.0, 0.08, 0.94), Vector3(96.0, 0.0, 0.0), Vector3.ONE, "Beak")

		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.065
		eye_mesh.height = 0.13
		KitUtil._add_mesh(root, eye_mesh, eye_mat, Vector3(-0.16, 0.20, 0.76), Vector3.ZERO, Vector3.ONE, "EyeL")
		KitUtil._add_mesh(root, eye_mesh, eye_mat, Vector3(0.16, 0.20, 0.76), Vector3.ZERO, Vector3.ONE, "EyeR")

		# Tail feathers fan
		var tail_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.76, 0.08, 0.56), 0.03)
		KitUtil._add_mesh(root, tail_mesh, sec_mat, Vector3(0.0, 0.06, -0.78), Vector3(8.0, 0.0, 0.0), Vector3.ONE, "TailFan")

		# Articulated flapping wings
		var wing_inner := HighPolyMeshKit.make_beveled_box(Vector3(1.15, 0.10, 0.56), 0.03)
		var wing_tip := HighPolyMeshKit.make_beveled_box(Vector3(0.76, 0.07, 0.38), 0.025)

		_left_wing = Node3D.new()
		_left_wing.name = "LeftWing"
		_left_wing.position = Vector3(-0.34, 0.12, 0.04)
		root.add_child(_left_wing)
		KitUtil._add_mesh(_left_wing, wing_inner, primary_mat, Vector3(-0.56, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, "WingInnerL")
		KitUtil._add_mesh(_left_wing, wing_tip, accent_mat, Vector3(-1.38, 0.02, -0.08), Vector3(0.0, 12.0, 0.0), Vector3.ONE, "WingTipL")

		_right_wing = Node3D.new()
		_right_wing.name = "RightWing"
		_right_wing.position = Vector3(0.34, 0.12, 0.04)
		root.add_child(_right_wing)
		KitUtil._add_mesh(_right_wing, wing_inner, primary_mat, Vector3(0.56, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, "WingInnerR")
		KitUtil._add_mesh(_right_wing, wing_tip, accent_mat, Vector3(1.38, 0.02, -0.08), Vector3(0.0, -12.0, 0.0), Vector3.ONE, "WingTipR")

		# Talons hanging underneath
		var talon := HighPolyMeshKit.make_horn(0.045, 0.32, 0.14, 8)
		KitUtil._add_mesh(root, talon, accent_mat, Vector3(-0.16, -0.34, 0.08), Vector3(170.0, 0.0, 0.0), Vector3.ONE, "TalonL")
		KitUtil._add_mesh(root, talon, accent_mat, Vector3(0.16, -0.34, 0.08), Vector3(170.0, 0.0, 0.0), Vector3.ONE, "TalonR")

		return root

	func _build_shadow_telegraph() -> void:
		if get_parent() == null:
			return
		var sroot := Node3D.new()
		sroot.name = "SwooperShadowTelegraph"
		sroot.visible = false
		get_parent().add_child(sroot)

		var disc := CylinderMesh.new()
		disc.top_radius = 1.35
		disc.bottom_radius = 1.35
		disc.height = 0.04
		disc.radial_segments = 24
		var shadow_mat := KitUtil._make_mat(
			Color(0.04, 0.04, 0.08, 0.55),
			0.9,
			0.0,
			Color(0.0, 0.0, 0.0),
			0.0,
			true,
			BaseMaterial3D.TRANSPARENCY_ALPHA
		)
		KitUtil._add_mesh(sroot, disc, shadow_mat, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, Vector3.ONE, "ShadowDisc")

		var ring := HighPolyMeshKit.make_torus(1.48, 0.10, 28, 12)
		var ring_mat := KitUtil._make_mat(
			Color(1.0, 0.30, 0.12, 0.90),
			0.2,
			0.0,
			Color(1.0, 0.32, 0.10),
			2.4,
			true,
			BaseMaterial3D.TRANSPARENCY_ALPHA
		)
		KitUtil._add_mesh(sroot, ring, ring_mat, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, Vector3.ONE, "WarningRing")
		_shadow_ring = sroot

	func _on_reset_archetype() -> void:
		_state = SwoopState.CIRCLING
		_state_timer = 0.0
		_dive_hit_done = false
		if is_instance_valid(_shadow_ring):
			_shadow_ring.visible = false

	func _on_death_cleanup() -> void:
		if is_instance_valid(_shadow_ring):
			_shadow_ring.visible = false

	func _exit_tree() -> void:
		if is_instance_valid(_shadow_ring):
			_shadow_ring.queue_free()
		_shadow_ring = null

	func receive_young_melee_hit(hit_dir: Vector3, damage: int = 1, knockback_force: float = 24.0) -> Dictionary:
		# Mid-swoop smack knocks the Swooper straight out of the sky in 1 satisfying hit!
		if _state == SwoopState.DIVING and not _is_dead:
			_melee_hp = 1
		return super.receive_young_melee_hit(hit_dir, damage, knockback_force)

	func _is_player_ducking_or_rolling(torso: RigidBody3D, ground_y: float) -> bool:
		if not is_instance_valid(_player) or not is_instance_valid(torso):
			return false
		# Duck/crawl (RMB) lowers torso close to ground; Roll (Q/E) sets roll timer
		var roll_t: Variant = _player.get("_roll_timer")
		if roll_t is float and roll_t > 0.0:
			return true
		var crouching: Variant = _player.get("_is_crouching")
		if crouching is bool and crouching:
			return true
		if (torso.global_position.y - ground_y) < 0.72:
			return true
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _settle_frames > 0:
			_settle_frames -= 1
			return
		_anim_time += delta
		if _attack_cooldown > 0.0:
			_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

		if _step_ragdoll_and_knockback(delta, false):
			return

		# Wing flapping animation
		var flap_spd := 14.0 if _state == SwoopState.TELEGRAPH else (4.5 if _state == SwoopState.DIVING else 7.5)
		var flap_amp := 0.58 if _state == SwoopState.TELEGRAPH else (0.18 if _state == SwoopState.DIVING else 0.44)
		var flap := sin(_anim_time * flap_spd + _phase) * flap_amp
		if is_instance_valid(_left_wing) and is_instance_valid(_right_wing):
			_left_wing.rotation.z = flap
			_right_wing.rotation.z = -flap

		var target_body := _get_player_torso() if _is_player_climbing() else null

		match _state:
			SwoopState.CIRCLING:
				_step_circling(delta, target_body)
			SwoopState.TELEGRAPH:
				_step_telegraph(delta)
			SwoopState.DIVING:
				_step_diving(delta, target_body)

	func _step_circling(delta: float, target_body: RigidBody3D) -> void:
		if is_instance_valid(_shadow_ring):
			_shadow_ring.visible = false
		_orbit_angle += orbit_speed * delta
		var target_pos := Vector3(
			_hover_center.x + cos(_orbit_angle) * orbit_radius,
			_hover_center.y + hover_height + sin(_anim_time * 2.2 + _phase) * 0.35,
			_hover_center.z + sin(_orbit_angle) * orbit_radius
		)
		var prev := global_position
		global_position = global_position.lerp(target_pos, clampf(4.5 * delta, 0.0, 1.0))
		var move_dir := global_position - prev
		if move_dir.length_squared() > 0.0001:
			_face_dir(move_dir, 6.0 * delta)
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.0, clampf(6.0 * delta, 0.0, 1.0))

		if target_body != null and _attack_cooldown <= 0.0:
			var dx := target_body.global_position.x - _hover_center.x
			var dz := target_body.global_position.z - _hover_center.z
			if (dx * dx + dz * dz) <= detect_xz_radius * detect_xz_radius:
				_begin_telegraph(target_body)

	func _begin_telegraph(target_body: RigidBody3D) -> void:
		_state = SwoopState.TELEGRAPH
		_state_timer = telegraph_duration
		_dive_hit_done = false
		_dive_start = global_position
		var p_pos := target_body.global_position
		var gy := _sample_ground_y(p_pos.x, p_pos.z, p_pos.y)
		# Low point of U-arc sits at 1.15m above ground so ducking/rolling Young clears cleanly!
		_dive_low = Vector3(p_pos.x, gy + 1.15, p_pos.z)
		var horiz_dir := Vector3(_dive_low.x - _dive_start.x, 0.0, _dive_low.z - _dive_start.z)
		if horiz_dir.length_squared() < 0.04:
			horiz_dir = Vector3(0.0, 0.0, 1.0)
		else:
			horiz_dir = horiz_dir.normalized()
		_dive_end = _dive_low + horiz_dir * maxf(5.5, _dive_start.distance_to(_dive_low) * 0.75)
		_dive_end.y = _hover_center.y + hover_height
		_face_dir(horiz_dir)

		if is_instance_valid(_shadow_ring):
			_shadow_ring.visible = true
			_shadow_ring.global_position = Vector3(_dive_low.x, gy + 0.04, _dive_low.z)

	func _step_telegraph(delta: float) -> void:
		_state_timer -= delta
		var frac := clampf(1.0 - (_state_timer / maxf(0.05, telegraph_duration)), 0.0, 1.0)
		if is_instance_valid(_visual_root):
			_visual_root.rotation.x = lerpf(0.0, 0.42, frac)
		if is_instance_valid(_shadow_ring):
			var s := lerpf(1.35, 0.75, frac)
			_shadow_ring.scale = Vector3(s, 1.0, s)
		if _state_timer <= 0.0:
			_state = SwoopState.DIVING
			_state_timer = dive_duration

	func _step_diving(delta: float, target_body: RigidBody3D) -> void:
		_state_timer -= delta
		var u := clampf(1.0 - (_state_timer / maxf(0.05, dive_duration)), 0.0, 1.0)
		# Smooth quadratic Bezier U-arc: dips cleanly to _dive_low at u = 0.5 and loops back up!
		var control := _dive_low * 2.0 - (_dive_start + _dive_end) * 0.5
		var one_m := 1.0 - u
		var next_pos := (one_m * one_m) * _dive_start + (2.0 * one_m * u) * control + (u * u) * _dive_end
		var tangent := (next_pos - global_position)
		if next_pos.is_finite():
			global_position = next_pos
		if tangent.length_squared() > 0.0001:
			_face_dir(tangent)
			if is_instance_valid(_visual_root):
				var pitch := clampf(-tangent.normalized().y * 0.95, -0.65, 0.65)
				_visual_root.rotation.x = pitch

		if is_instance_valid(_shadow_ring) and u > 0.62:
			_shadow_ring.visible = false

		# Check player hit near bottom of the U-arc (respects Young duck/crawl/roll dodge!)
		if not _dive_hit_done and target_body != null and u >= 0.28 and u <= 0.72:
			var gy := _sample_ground_y(target_body.global_position.x, target_body.global_position.z, target_body.global_position.y)
			if not _is_player_ducking_or_rolling(target_body, gy):
				var dist_xz := Vector2(global_position.x - target_body.global_position.x, global_position.z - target_body.global_position.z).length()
				var dist_y := absf(global_position.y - target_body.global_position.y)
				if dist_xz <= 1.35 and dist_y <= 1.15:
					_dive_hit_done = true
					var push_dir := Vector3(tangent.x, 0.0, tangent.z)
					if push_dir.length_squared() < 0.01:
						push_dir = target_body.global_position - global_position
					_apply_player_hit(target_body, push_dir, 22.0, 0.48, 12)
					if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
						_player.trigger_trick_callout("SWOOPED!", 1.4)

		if _state_timer <= 0.0:
			_state = SwoopState.CIRCLING
			_attack_cooldown = dive_cooldown
			if is_instance_valid(_shadow_ring):
				_shadow_ring.visible = false


# ==============================================================================
#  4. PUSHER ARCHETYPE (BULKY GATEKEEPER WITH GIANT 19.5 M/S SHOVE)
# ==============================================================================

class PusherEnemy extends AdvancedEnemyBase:
	enum PusherState {
		GUARD = 0,
		WINDUP = 1,
		SHOVE = 2,
		RECOVER = 3,
	}

	@export var detect_radius: float = 11.0
	@export var shove_range: float = 2.6
	@export var windup_duration: float = 0.28
	@export var shove_speed: float = 19.5
	@export var turn_speed: float = 1.65
	@export var shove_cooldown: float = 1.75

	var _state: int = PusherState.GUARD
	var _state_timer: float = 0.0
	var _guard_facing: Vector3 = Vector3(0.0, 0.0, 1.0)
	var _left_arm: Node3D = null
	var _right_arm: Node3D = null

	func setup_pusher(level_node: Node3D, guard_pos: Vector3, facing_dir: Vector3, theme: String, cfg: Dictionary) -> void:
		var pal := KitUtil.get_biome_palette(theme)
		_init_base(level_node, guard_pos, theme, str(pal["pusher_name"]), cfg)
		detect_radius = float(cfg.get("detect_radius", 11.0))
		shove_range = float(cfg.get("shove_range", 2.6))
		windup_duration = float(cfg.get("windup_duration", 0.28))
		shove_speed = float(cfg.get("shove_speed", 19.5))
		turn_speed = float(cfg.get("turn_speed", 1.65))
		shove_cooldown = float(cfg.get("shove_cooldown", 1.75))
		ragdoll_mass = 6.2

		var f := Vector3(facing_dir.x, 0.0, facing_dir.z)
		_guard_facing = f.normalized() if f.length_squared() > 0.001 else Vector3(0.0, 0.0, 1.0)

		var vis := _build_pusher_visual()
		_install_visual(vis, true)
		global_position.y = _sample_ground_y(guard_pos.x, guard_pos.z, guard_pos.y) + 0.04
		_face_dir(_guard_facing)

	func _build_pusher_visual() -> Node3D:
		var root := Node3D.new()
		root.name = "PusherVisual"

		var primary_mat := KitUtil._make_mat(_palette["primary"], float(_palette["rough"]), float(_palette["metal"]))
		var sec_mat := KitUtil._make_mat(_palette["secondary"], float(_palette["rough"]) + 0.06, float(_palette["metal"]) * 0.8)
		var accent_mat := KitUtil._make_mat(_palette["accent"], 0.28, 0.52)
		var glove_mat := KitUtil._make_mat(Color(0.86, 0.16, 0.14), 0.34, 0.18)
		var visor_mat := KitUtil._make_mat(_palette["glow"], 0.18, 0.2, _palette["glow"], 2.0)

		# Wide-stance armored legs
		var leg_mesh := HighPolyMeshKit.make_fluted_column(0.24, 0.78, 8, 14)
		KitUtil._add_mesh(root, leg_mesh, sec_mat, Vector3(-0.42, 0.39, 0.0), Vector3.ZERO, Vector3.ONE, "LegL")
		KitUtil._add_mesh(root, leg_mesh, sec_mat, Vector3(0.42, 0.39, 0.0), Vector3.ZERO, Vector3.ONE, "LegR")

		# Bulky broad-shouldered torso
		var torso_mesh := HighPolyMeshKit.make_beveled_box(Vector3(1.48, 1.24, 0.96), 0.18)
		KitUtil._add_mesh(root, torso_mesh, primary_mat, Vector3(0.0, 1.32, 0.0), Vector3.ZERO, Vector3.ONE, "Torso")

		var pauldron := SphereMesh.new()
		pauldron.radius = 0.36
		pauldron.height = 0.68
		KitUtil._add_mesh(root, pauldron, accent_mat, Vector3(-0.84, 1.78, 0.0), Vector3.ZERO, Vector3.ONE, "PauldronL")
		KitUtil._add_mesh(root, pauldron, accent_mat, Vector3(0.84, 1.78, 0.0), Vector3.ZERO, Vector3.ONE, "PauldronR")

		# Helmeted head + glowing visor slit
		var head_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.64, 0.60, 0.62), 0.14)
		KitUtil._add_mesh(root, head_mesh, sec_mat, Vector3(0.0, 2.18, 0.04), Vector3.ZERO, Vector3.ONE, "Helmet")

		var visor_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.48, 0.14, 0.12), 0.03)
		KitUtil._add_mesh(root, visor_mesh, visor_mat, Vector3(0.0, 2.20, 0.34), Vector3.ZERO, Vector3.ONE, "Visor")

		# Oversized boxing / tower-shield arms
		var forearm_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.36, 0.36, 0.74), 0.08)
		var shield_glove := HighPolyMeshKit.make_beveled_box(Vector3(0.62, 0.88, 0.34), 0.12)
		var knuckle := SphereMesh.new()
		knuckle.radius = 0.34
		knuckle.height = 0.68

		_left_arm = Node3D.new()
		_left_arm.name = "LeftShoveArm"
		_left_arm.position = Vector3(-0.92, 1.38, 0.18)
		root.add_child(_left_arm)
		KitUtil._add_mesh(_left_arm, forearm_mesh, sec_mat, Vector3(0.0, 0.0, 0.34), Vector3.ZERO, Vector3.ONE, "ForearmL")
		KitUtil._add_mesh(_left_arm, shield_glove, accent_mat, Vector3(0.04, 0.0, 0.78), Vector3.ZERO, Vector3.ONE, "ShieldL")
		KitUtil._add_mesh(_left_arm, knuckle, glove_mat, Vector3(0.04, 0.0, 0.94), Vector3.ZERO, Vector3(0.95, 1.05, 0.72), "GloveL")

		_right_arm = Node3D.new()
		_right_arm.name = "RightShoveArm"
		_right_arm.position = Vector3(0.92, 1.38, 0.18)
		root.add_child(_right_arm)
		KitUtil._add_mesh(_right_arm, forearm_mesh, sec_mat, Vector3(0.0, 0.0, 0.34), Vector3.ZERO, Vector3.ONE, "ForearmR")
		KitUtil._add_mesh(_right_arm, shield_glove, accent_mat, Vector3(-0.04, 0.0, 0.78), Vector3.ZERO, Vector3.ONE, "ShieldR")
		KitUtil._add_mesh(_right_arm, knuckle, glove_mat, Vector3(-0.04, 0.0, 0.94), Vector3.ZERO, Vector3(0.95, 1.05, 0.72), "GloveR")

		return root

	func _on_reset_archetype() -> void:
		_state = PusherState.GUARD
		_state_timer = 0.0
		_face_dir(_guard_facing)
		_set_arms_extension(0.0)

	func _set_arms_extension(z_off: float) -> void:
		if is_instance_valid(_left_arm):
			_left_arm.position.z = 0.18 + z_off
		if is_instance_valid(_right_arm):
			_right_arm.position.z = 0.18 + z_off

	func _get_forward_dir() -> Vector3:
		return Vector3(sin(rotation.y), 0.0, cos(rotation.y)).normalized()

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _settle_frames > 0:
			_settle_frames -= 1
			return
		_anim_time += delta
		if _attack_cooldown > 0.0:
			_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

		if _step_ragdoll_and_knockback(delta, true):
			return

		if _is_outside_path_or_in_chasm(global_position):
			_begin_fall_to_death(Vector3(0.0, -3.5, 0.0), "RING OUT! %s FELL!" % monster_name.to_upper())
			return

		_enforce_no_clip()

		if not _is_player_climbing():
			_set_arms_extension(sin(_anim_time * 2.5) * 0.06)
			return

		var target_body := _find_nearest_player_body()
		if target_body == null:
			return

		var to_p := target_body.global_position - global_position
		var flat_to := Vector3(to_p.x, 0.0, to_p.z)
		var dist := flat_to.length()

		match _state:
			PusherState.GUARD:
				_set_flash(false)
				_set_arms_extension(sin(_anim_time * 3.0 + _phase) * 0.08)
				if dist <= detect_radius and dist > 0.05:
					# Pivots slowly toward player so agile players can flank/roll behind it!
					_face_dir(flat_to, turn_speed * delta)
					var dot_fwd := _get_forward_dir().dot(flat_to / dist)
					if _attack_cooldown <= 0.0 and dist <= shove_range and dot_fwd >= 0.45:
						_state = PusherState.WINDUP
						_state_timer = windup_duration
						_set_flash(true, Color(1.0, 0.45, 0.10))
			PusherState.WINDUP:
				_state_timer -= delta
				var frac := clampf(1.0 - (_state_timer / maxf(0.04, windup_duration)), 0.0, 1.0)
				_set_arms_extension(lerpf(0.0, -0.48, frac))
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = lerpf(0.0, -0.18, frac)
				if _state_timer <= 0.0:
					_deliver_shove(target_body)
					_state = PusherState.SHOVE
					_state_timer = 0.24
					_set_flash(false)
			PusherState.SHOVE:
				_state_timer -= delta
				_set_arms_extension(0.95)
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = 0.22
				if _state_timer <= 0.0:
					_state = PusherState.RECOVER
					_state_timer = 0.45
					_attack_cooldown = shove_cooldown
			PusherState.RECOVER:
				_state_timer -= delta
				var r_frac := clampf(_state_timer / 0.45, 0.0, 1.0)
				_set_arms_extension(lerpf(0.0, 0.95, r_frac))
				if is_instance_valid(_visual_root):
					_visual_root.rotation.x = lerpf(0.0, 0.22, r_frac)
				if _state_timer <= 0.0:
					_state = PusherState.GUARD

	func _deliver_shove(target_body: RigidBody3D) -> void:
		if not is_instance_valid(target_body):
			return
		var to_p := target_body.global_position - global_position
		var flat := Vector3(to_p.x, 0.0, to_p.z)
		var dist := flat.length()
		if dist > shove_range + 0.65:
			return
		var fwd := _get_forward_dir()
		var dir := (flat / dist) if dist > 0.01 else fwd
		if fwd.dot(dir) < 0.22:
			return
		# Comical giant horizontal shove at 19.5 m/s!
		var shove_dir := (fwd * 0.78 + dir * 0.22).normalized()
		for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
			var c: Variant = _player.get(prop)
			if c is RigidBody3D and is_instance_valid(c):
				var rb := c as RigidBody3D
				if rb.visible and not rb.freeze:
					rb.sleeping = false
					var shove_v := shove_dir * shove_speed + Vector3(0.0, 4.6, 0.0)
					rb.linear_velocity = shove_v
		if is_instance_valid(_player) and _player.has_method("spawn_red_burst"):
			_player.spawn_red_burst(target_body.global_position, 14, 3.8)
		if is_instance_valid(_player) and _player.has_method("take_hazard_damage"):
			_player.take_hazard_damage("moving_obstacle")
		if is_instance_valid(_player) and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("BOUNCED BY %s!" % monster_name.to_upper(), 1.5)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_patrol_bonk"):
			am.play_patrol_bonk()
