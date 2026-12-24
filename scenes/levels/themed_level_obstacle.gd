extends Node3D

## Reusable Jolt-safe dynamic themed obstacle for Levels 1–10.
## Archetypes:
##  - SWEEPER_BAR: oscillating/rotating barrier beam across the path (knocks player sideways)
##  - MOVING_CROSSER: themed vehicle/prop gliding back and forth across the path (cable car, snowplow, etc.)
##  - GEYSER_BOUNCE: periodic upward launch burst (lava geyser, steam vent, giant leaf bounce, Bifrost pulse)
##  - WIND_CONVEYOR: directional push zone (blizzard gust, escalator conveyor belt, Martian dust devil)

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

enum ObstacleKind {
	SWEEPER_BAR = 0,
	MOVING_CROSSER = 1,
	GEYSER_BOUNCE = 2,
	WIND_CONVEYOR = 3,
}

@export var kind: int = ObstacleKind.MOVING_CROSSER
@export var speed: float = 2.4
@export var travel_span: float = 5.0
@export var knock_impulse: float = 16.0
@export var zone_radius: float = 2.6
@export var push_direction: Vector3 = Vector3(1.0, 0.0, 0.4)
@export var push_force: float = 52.0
@export var burst_interval: float = 3.2
@export var is_vortex: bool = false

var _player: Node3D = null
var _home_pos: Vector3 = Vector3.ZERO
var _visual_root: Node3D = null
var _body: StaticBody3D = null
var _solid_half_extents: Vector3 = Vector3(0.8, 0.8, 0.8)
var _solid_center_local: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _phase: float = 0.0
var _hit_cooldown: float = 0.0
var _is_punishing_whirlwind: bool = false


func setup(visual: Node3D, home_pos: Vector3, cfg: Dictionary = {}) -> void:
	_home_pos = home_pos
	global_position = home_pos
	_phase = randf_range(0.0, TAU)

	kind = int(cfg.get("kind", ObstacleKind.MOVING_CROSSER))
	speed = float(cfg.get("speed", 2.4))
	travel_span = float(cfg.get("travel_span", 5.0))
	knock_impulse = float(cfg.get("knock_impulse", 16.0))
	zone_radius = float(cfg.get("zone_radius", 2.6))
	push_direction = (cfg.get("push_direction", Vector3(1.0, 0.0, 0.4)) as Vector3).normalized()
	push_force = float(cfg.get("push_force", 52.0))
	burst_interval = float(cfg.get("burst_interval", 3.2))
	is_vortex = bool(cfg.get("is_vortex", false))

	if is_instance_valid(_visual_root):
		_visual_root.queue_free()
	_visual_root = visual
	if is_instance_valid(_visual_root):
		add_child(_visual_root)
		_upgrade_obstacle_visual(_visual_root)
	_is_punishing_whirlwind = _detect_punishing_whirlwind(_visual_root)
	_build_collision_body()


func _detect_punishing_whirlwind(visual: Node3D) -> bool:
	if kind != ObstacleKind.WIND_CONVEYOR:
		return false
	if is_vortex or push_direction.z >= -0.45:
		return true
	if is_instance_valid(visual):
		var v_name := visual.name.to_lower()
		for kw in ["twister", "whirlwind", "tornado", "vortex", "devil", "funnel"]:
			if v_name.contains(kw):
				return true
	return false


func _build_collision_body() -> void:
	## Hard, exact 1:1 per-mesh compound StaticBody3D collider matching the obstacle's
	## actual 3D structure so the player NEVER clips inside solid moving obstacles.
	## WIND_CONVEYOR: pass-through vortex/belt zone (punishing launch/shove forces).
	if kind == ObstacleKind.WIND_CONVEYOR or not is_instance_valid(_visual_root):
		return
	if is_instance_valid(_body):
		_body.queue_free()

	_body = StaticBody3D.new()
	_body.name = "ObstacleCollider"
	_body.collision_layer = 1
	_body.collision_mask = 0
	var pmat := PhysicsMaterial.new()
	pmat.friction = 0.72
	pmat.bounce = 0.22
	_body.physics_material_override = pmat

	var aabb := _compute_visual_aabb(_visual_root)
	_solid_half_extents = Vector3(
		clampf(aabb.size.x * 0.5, 0.3, 6.0),
		clampf(aabb.size.y * 0.5, 0.3, 3.5),
		clampf(aabb.size.z * 0.5, 0.3, 6.0)
	)
	_solid_center_local = aabb.get_center()

	if kind == ObstacleKind.GEYSER_BOUNCE:
		# Solid crater/base only (erupting plume launches the player skyward).
		var base_h := clampf(aabb.size.y * 0.22, 0.25, 0.65)
		var base_r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.42, 0.45, 1.35)
		var cyl := CylinderShape3D.new()
		cyl.radius = base_r
		cyl.height = base_h
		var cs := CollisionShape3D.new()
		cs.shape = cyl
		cs.position = Vector3(0.0, base_h * 0.5, 0.0)
		_body.add_child(cs)
		add_child(_body)
	else:
		var count := ExactColliderBuilder.populate_exact_colliders(_body, _visual_root, 0.14, 20)
		if count == 0 and aabb.size.length() > 0.05:
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(aabb.size.x, 0.4), maxf(aabb.size.y, 0.4), maxf(aabb.size.z, 0.4))
			var cs2 := CollisionShape3D.new()
			cs2.shape = box
			cs2.position = aabb.get_center()
			_body.add_child(cs2)
		_visual_root.add_child(_body)


func _compute_visual_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var xf := Transform3D.IDENTITY
			var cur: Node = mi
			while cur != null and cur != root:
				if cur is Node3D:
					xf = (cur as Node3D).transform * xf
				cur = cur.get_parent()
			var box := xf * mi.mesh.get_aabb()
			if first:
				result = box
				first = false
			else:
				result = result.merge(box)
	return result


func set_player(player_node: Node3D) -> void:
	_player = player_node


func reset_obstacle() -> void:
	_time = 0.0
	_hit_cooldown = 0.0
	global_position = _home_pos
	if is_instance_valid(_visual_root):
		_visual_root.position = Vector3.ZERO
		_visual_root.rotation = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	# Distance culling for smooth frame rate with dense obstacle counts on 550m+ climbs.
	var t_cull := _get_player_torso()
	if t_cull != null and global_position.distance_squared_to(t_cull.global_position) > 3600.0:
		return
	_time += delta
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

	match kind:
		ObstacleKind.SWEEPER_BAR:
			if is_instance_valid(_visual_root):
				_visual_root.rotation.y = sin(_time * speed + _phase) * 1.15
			_enforce_obstacle_no_clip()
			_check_knock_player(Vector3(cos(_time * speed + _phase), 0.48, 0.32).normalized())

		ObstacleKind.MOVING_CROSSER:
			var offset_x := sin(_time * speed + _phase) * travel_span
			if is_instance_valid(_visual_root):
				_visual_root.position.x = offset_x
			var vel_sign := 1.0 if cos(_time * speed + _phase) >= 0.0 else -1.0
			_enforce_obstacle_no_clip()
			_check_knock_player(Vector3(vel_sign, 0.50, 0.28).normalized(), _home_pos + Vector3(offset_x, 0.0, 0.0))

		ObstacleKind.GEYSER_BOUNCE:
			var cycle := fmod(_time + _phase, maxf(1.2, burst_interval))
			var erupting := cycle < 1.15
			if is_instance_valid(_visual_root):
				var sy := 1.0 + (2.15 if erupting else 0.08 * sin(_time * 6.0))
				_visual_root.scale = Vector3(1.0, lerpf(_visual_root.scale.y, sy, clampf(delta * 10.0, 0.0, 1.0)), 1.0)
			if erupting:
				_launch_player_geyser()

		ObstacleKind.WIND_CONVEYOR:
			if is_instance_valid(_visual_root):
				_visual_root.rotation.y += delta * speed * 2.2
			_apply_punishing_wind_vortex()


func _enforce_obstacle_no_clip() -> void:
	## Hard anti-penetration push-out in obstacle local space so moving crossers &
	## sweeper bars NEVER allow the player's RigidBody3Ds to clip inside them.
	if not is_instance_valid(_visual_root) or not is_instance_valid(_player):
		return
	var inv_xf := _visual_root.global_transform.affine_inverse()
	var pad := Vector3(0.36, 0.25, 0.36)
	var half := _solid_half_extents + pad
	for rb in _get_all_player_bodies():
		var lp := inv_xf * rb.global_position - _solid_center_local
		if absf(lp.x) < half.x and absf(lp.y) < half.y and absf(lp.z) < half.z:
			var dx := half.x - absf(lp.x)
			var dy := half.y - absf(lp.y)
			var dz := half.z - absf(lp.z)
			var push_local := Vector3.ZERO
			if dx <= dy and dx <= dz:
				push_local.x = (dx + 0.05) * (1.0 if lp.x >= 0.0 else -1.0)
			elif dz <= dx and dz <= dy:
				push_local.z = (dz + 0.05) * (1.0 if lp.z >= 0.0 else -1.0)
			else:
				push_local.y = (dy + 0.05) * (1.0 if lp.y >= 0.0 else -1.0)
			var push_world := _visual_root.global_transform.basis * push_local
			if push_world.is_finite():
				rb.global_position += push_world
				var n := push_world.normalized()
				var inward := rb.linear_velocity.dot(-n)
				if inward > 0.0:
					rb.linear_velocity += n * (inward + 3.5)


func _launch_player_geyser() -> void:
	## Punishing Geyser / Water Fountain blast! Sends torso + all 3rd-leg rigid bodies
	## soaring sky-high with chaotic sideways/downhill scatter (no HP damage).
	if _hit_cooldown > 0.0 or not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	var dist_xz := Vector2(torso.global_position.x - _home_pos.x, torso.global_position.z - _home_pos.z).length()
	var dy := torso.global_position.y - _home_pos.y
	if dist_xz <= maxf(zone_radius, 2.8) and dy >= -1.2 and dy <= 6.5:
		_hit_cooldown = 0.85
		var vy := clampf(26.0 + knock_impulse * 0.35, 28.0, 38.0)
		var vx := randf_range(-11.0, 11.0)
		var vz := randf_range(5.0, 11.5)
		var launch_vel := Vector3(vx, vy, vz)
		for rb in _get_all_player_bodies():
			if launch_vel.is_finite():
				rb.sleeping = false
				rb.linear_velocity = launch_vel
		var spin_sign := 1.0 if vx >= 0.0 else -1.0
		var spin := Vector3(spin_sign * 14.0, 10.5, -spin_sign * 13.0)
		if spin.is_finite():
			torso.apply_torque_impulse(spin)
		if _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("GEYSER LAUNCHED!", 1.7)
		if _player.has_method("trigger_impact_crunch"):
			_player.trigger_impact_crunch(_home_pos, 0.9)


func _check_knock_player(dir: Vector3, center: Vector3 = _home_pos) -> void:
	if _hit_cooldown > 0.0 or not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	if torso.global_position.distance_to(center) <= zone_radius:
		_hit_cooldown = 0.75
		# Big Yeetus! If player approaches a sweeper from downhill, timing the swing launches them UPHILL!
		var launch_dir := dir.normalized()
		var yeetus_boost := kind == ObstacleKind.SWEEPER_BAR and torso.global_position.z > center.z + 0.15
		if yeetus_boost:
			launch_dir = Vector3(launch_dir.x * 0.35, 0.68, -0.75).normalized()
		var base_imp := launch_dir * clampf(knock_impulse * (1.75 if yeetus_boost else 1.40), 14.0, 52.0)
		for rb in _get_all_player_bodies():
			var mass_scale := clampf(rb.mass / 3.8, 0.7, 1.35)
			var imp := base_imp * mass_scale
			if imp.is_finite():
				rb.sleeping = false
				rb.apply_central_impulse(imp)
		if yeetus_boost and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("BIG YEETUS VAULT!", 1.65)
			if _player.has_method("trigger_impact_crunch"):
				_player.trigger_impact_crunch(center, 0.8)
		var am := get_node_or_null("/root/AudioManager")
		if am != null:
			if kind == ObstacleKind.GEYSER_BOUNCE and am.has_method("play_geyser_blast"):
				am.play_geyser_blast()
			elif kind == ObstacleKind.SWEEPER_BAR and am.has_method("play_sweeper_yeet"):
				am.play_sweeper_yeet()
			elif am.has_method("play_patrol_bonk"):
				am.play_patrol_bonk()
		if kind != ObstacleKind.GEYSER_BOUNCE and kind != ObstacleKind.WIND_CONVEYOR:
			if _player.has_method("take_hazard_damage"):
				_player.take_hazard_damage("moving_obstacle")


func _apply_punishing_wind_vortex() -> void:
	## Punishing Whirlwind / Vortex Launcher OR High-Impact Uphill Tailwind Boost!
	## Never weak or useless: whirlwinds/crosswinds/vortices grab and blast torso + 3rd leg
	## sky-high (vy = 24..34 m/s) with chaotic spin/scatter; explicit uphill tailwinds deliver
	## an unmistakable high-speed uphill surge.
	if not _is_player_climbing():
		return
	var torso := _get_player_torso()
	if torso == null:
		return
	var to_p := torso.global_position - _home_pos
	var dist_xz := Vector2(to_p.x, to_p.z).length()
	var effective_r := maxf(zone_radius * 1.45, 3.6) if _is_punishing_whirlwind else maxf(zone_radius * 1.65, 4.2)
	if dist_xz > effective_r or to_p.y < -1.8 or to_p.y > 12.0:
		return

	var pwr_id := str(_player.get_active_age_powerup_id()) if (is_instance_valid(_player) and _player.has_method("get_active_age_powerup_id")) else ""
	var bodies := _get_all_player_bodies()
	if bodies.is_empty():
		return

	if _is_punishing_whirlwind:
		var resist := 0.78 if pwr_id == "anchor_boots" else (0.82 if pwr_id == "stubborn_bones" else (0.86 if pwr_id == "iron_plaster" else 1.0))
		if _hit_cooldown <= 0.0:
			_hit_cooldown = 0.90
			var vy := clampf(24.0 + push_force * 0.14 + knock_impulse * 0.18, 24.0, 34.0) * resist
			var side_sign := (1.0 if push_direction.x >= 0.0 else -1.0) if absf(push_direction.x) > 0.25 else (1.0 if randf() >= 0.5 else -1.0)
			var vx := (side_sign * randf_range(9.5, 16.5) + randf_range(-3.0, 3.0)) * resist
			var vz_base := randf_range(5.0, 11.5) if push_direction.z >= -0.1 else randf_range(-3.0, 7.5)
			var vz := vz_base * resist
			var base_vel := Vector3(vx, vy, vz)
			for rb in bodies:
				var jitter := Vector3(randf_range(-2.2, 2.2), randf_range(-1.2, 2.0), randf_range(-1.8, 1.8))
				var launch_vel := base_vel + jitter
				if launch_vel.is_finite():
					rb.sleeping = false
					rb.linear_velocity = launch_vel
				var spin := Vector3(side_sign * 15.0, 22.0, -side_sign * 14.0) * resist
				if spin.is_finite():
					rb.apply_torque_impulse(spin)
			if _player.has_method("trigger_trick_callout"):
				_player.trigger_trick_callout("WHIRLWIND YEET!", 1.7)
			if _player.has_method("trigger_impact_crunch"):
				_player.trigger_impact_crunch(_home_pos, 0.9)
		else:
			# Continuous violent funnel swirl & updraft while still inside the vortex!
			var swirl_dir := Vector3(-to_p.z, 0.0, to_p.x)
			swirl_dir = swirl_dir.normalized() if swirl_dir.length_squared() > 0.01 else Vector3.RIGHT
			for rb in bodies:
				rb.sleeping = false
				var mass_scale := clampf(rb.mass / 3.8, 0.75, 1.55)
				var funnel_f := (Vector3.UP * 145.0 + swirl_dir * 120.0 + push_direction * 95.0) * mass_scale * resist
				if funnel_f.is_finite():
					rb.apply_central_force(funnel_f.limit_length(360.0))
				var tq := Vector3(sin(_time * 11.0) * 18.0, 32.0, cos(_time * 11.0) * 18.0) * resist
				if tq.is_finite():
					rb.apply_torque(tq)
	else:
		# Explicit uphill tailwind: unmistakable, thrilling uphill speed surge!
		var tailwind_mult := 1.45 if pwr_id == "feather_draft" else 1.0
		var boost_dir := Vector3(push_direction.x * 0.4, maxf(push_direction.y, 0.22), minf(push_direction.z, -0.85)).normalized()
		if _hit_cooldown <= 0.0:
			_hit_cooldown = 0.70
			var surge_speed := clampf(13.5 + push_force * 0.08, 14.0, 21.0) * tailwind_mult
			for rb in bodies:
				rb.sleeping = false
				var cur_v := rb.linear_velocity
				var target_v := Vector3(
					lerpf(cur_v.x, boost_dir.x * surge_speed, 0.45),
					maxf(cur_v.y, 4.8 * tailwind_mult),
					minf(cur_v.z, boost_dir.z * surge_speed)
				)
				if target_v.is_finite():
					rb.linear_velocity = target_v
			if _player.has_method("trigger_trick_callout"):
				_player.trigger_trick_callout("TAILWIND SURGE!", 1.35)
		for rb in bodies:
			rb.sleeping = false
			var mass_scale := clampf(rb.mass / 3.8, 0.75, 1.55)
			var boost_f := boost_dir * clampf(push_force * 3.4, 175.0, 340.0) * mass_scale * tailwind_mult
			if boost_f.is_finite():
				rb.apply_central_force(boost_f.limit_length(420.0))


func _get_all_player_bodies() -> Array[RigidBody3D]:
	var out: Array[RigidBody3D] = []
	if not is_instance_valid(_player):
		return out
	for prop in ["torso", "giant_thigh", "broken_shin", "giant_foot"]:
		var c: Variant = _player.get(prop)
		if c is RigidBody3D and is_instance_valid(c):
			var rb := c as RigidBody3D
			if rb.visible and not rb.freeze:
				out.append(rb)
	return out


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
	return null


# --- High-Poly Model & Silhouette Sculpting Pass (All 4 Obstacle Types) ---

func _upgrade_obstacle_visual(root: Node3D) -> void:
	if not is_instance_valid(root):
		return

	var meshes: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			meshes.append(cur as MeshInstance3D)

	var primary_mat: StandardMaterial3D = null
	var accent_mat: StandardMaterial3D = null
	var glow_mat: StandardMaterial3D = null

	for mi in meshes:
		var mat := mi.material_override as StandardMaterial3D
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0) as StandardMaterial3D
		if mat != null:
			if mat.emission_enabled and glow_mat == null:
				glow_mat = mat
			elif mat.metallic >= 0.40 and accent_mat == null:
				accent_mat = mat
			elif primary_mat == null:
				primary_mat = mat

		var role := _infer_obstacle_mesh_role(mat)
		if not mi.has_meta("pbr_role"):
			mi.set_meta("pbr_role", role)

		var mesh := mi.mesh
		if mesh is BoxMesh:
			var bm := mesh as BoxMesh
			var min_ax := minf(bm.size.x, minf(bm.size.y, bm.size.z))
			mi.mesh = HighPolyMeshKit.make_beveled_box(bm.size, clampf(min_ax * 0.24, 0.02, 0.16))
		elif mesh is SphereMesh:
			var sm := mesh as SphereMesh
			sm.radial_segments = maxi(sm.radial_segments, 24)
			sm.rings = maxi(sm.rings, 14)
		elif mesh is CapsuleMesh:
			var cm := mesh as CapsuleMesh
			cm.radial_segments = maxi(cm.radial_segments, 20)
			cm.rings = maxi(cm.rings, 10)
		elif mesh is CylinderMesh:
			var cym := mesh as CylinderMesh
			cym.radial_segments = maxi(cym.radial_segments, 22)
			cym.rings = maxi(cym.rings, 4)
		elif mesh is TorusMesh:
			var tm := mesh as TorusMesh
			tm.rings = maxi(tm.rings, 28)
			tm.ring_segments = maxi(tm.ring_segments, 14)

	_add_obstacle_sculpted_details(root, primary_mat, accent_mat, glow_mat)


func _infer_obstacle_mesh_role(mat: StandardMaterial3D) -> String:
	if kind == ObstacleKind.WIND_CONVEYOR:
		return "vortex"
	if mat != null:
		if mat.metallic >= 0.42:
			return "metal"
		if mat.roughness >= 0.78 and mat.albedo_color.r > mat.albedo_color.b * 1.25 and mat.albedo_color.g > mat.albedo_color.b * 1.1:
			return "wood"
		if kind == ObstacleKind.GEYSER_BOUNCE and not mat.emission_enabled:
			return "rock"
	return "metal" if kind == ObstacleKind.SWEEPER_BAR else "stone"


func _add_obstacle_sculpted_details(
	root: Node3D,
	primary_mat: StandardMaterial3D,
	accent_mat: StandardMaterial3D,
	glow_mat: StandardMaterial3D
) -> void:
	if root.get_node_or_null("SculptedObstacleDetail") != null:
		return
	var aabb := _compute_visual_aabb(root)
	if aabb.size.length() < 0.2:
		return

	var det := Node3D.new()
	det.name = "SculptedObstacleDetail"
	root.add_child(det)

	var base_col := primary_mat.albedo_color if primary_mat != null else Color(0.36, 0.36, 0.40)
	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_color = accent_mat.albedo_color if accent_mat != null else Color(0.55, 0.50, 0.42)
	metal_mat.metallic = 0.78
	metal_mat.roughness = 0.26

	var dark_iron := StandardMaterial3D.new()
	dark_iron.albedo_color = base_col.darkened(0.38)
	dark_iron.metallic = 0.72
	dark_iron.roughness = 0.34

	var energy_col := glow_mat.emission if (glow_mat != null and glow_mat.emission_enabled) else Color(1.0, 0.62, 0.18)
	var nozzle_glow := StandardMaterial3D.new()
	nozzle_glow.albedo_color = energy_col.lightened(0.15)
	nozzle_glow.emission_enabled = true
	nozzle_glow.emission = energy_col
	nozzle_glow.emission_energy_multiplier = 1.65
	nozzle_glow.roughness = 0.22
	nozzle_glow.metallic = 0.35

	match kind:
		ObstacleKind.SWEEPER_BAR:
			_sculpt_sweeper_details(det, aabb, metal_mat, dark_iron, nozzle_glow)
		ObstacleKind.MOVING_CROSSER:
			_sculpt_crosser_details(det, aabb, primary_mat, metal_mat, dark_iron)
		ObstacleKind.GEYSER_BOUNCE:
			_sculpt_geyser_details(det, aabb, base_col, metal_mat, nozzle_glow)
		ObstacleKind.WIND_CONVEYOR:
			_sculpt_wind_vortex_details(det, aabb, energy_col)


func _sculpt_sweeper_details(
	det: Node3D,
	aabb: AABB,
	metal_mat: StandardMaterial3D,
	dark_iron: StandardMaterial3D,
	glow_mat: StandardMaterial3D
) -> void:
	## Ornate fluted central hub + twin torus collars + ornate dome cap + spiked/bladed curved sweeps.
	var c := aabb.get_center()
	var top_y := aabb.position.y + aabb.size.y
	var hub_h := clampf(aabb.size.y * 0.92, 0.65, 2.2)
	var hub_r := clampf(minf(aabb.size.x, aabb.size.z) * 0.36, 0.24, 0.55)

	# Fluted central pivot column
	var hub_mi := MeshInstance3D.new()
	hub_mi.mesh = HighPolyMeshKit.make_fluted_column(hub_r, hub_h, 12, 28)
	hub_mi.material_override = dark_iron
	hub_mi.position = Vector3(0.0, aabb.position.y + hub_h * 0.5, 0.0)
	hub_mi.set_meta("pbr_role", "metal")
	det.add_child(hub_mi)

	# Upper & lower ornate torus hub collars
	var hub_ring := HighPolyMeshKit.make_torus(hub_r * 1.18, clampf(hub_r * 0.22, 0.05, 0.12), 28, 14)
	for ry: float in [aabb.position.y + 0.14, aabb.position.y + hub_h - 0.10]:
		var r_mi := MeshInstance3D.new()
		r_mi.mesh = hub_ring
		r_mi.material_override = metal_mat
		r_mi.position = Vector3(0.0, ry, 0.0)
		r_mi.set_meta("pbr_role", "metal")
		det.add_child(r_mi)

	# Ribbed ornate dome finial crowning the hub
	var dome_mi := MeshInstance3D.new()
	dome_mi.mesh = HighPolyMeshKit.make_ornate_dome(hub_r * 1.05, hub_r * 0.85, 10, 24)
	dome_mi.material_override = glow_mat
	dome_mi.position = Vector3(0.0, aabb.position.y + hub_h - 0.02, 0.0)
	dome_mi.set_meta("pbr_role", "metal")
	det.add_child(dome_mi)

	# Spiked / bladed curved sweeps along the beam's longest horizontal axis
	var along_x := aabb.size.x >= aabb.size.z
	var span := aabb.size.x if along_x else aabb.size.z
	var beam_y := lerpf(c.y, top_y, 0.10)
	var half_span := maxf(0.8, span * 0.45)
	var spike_mesh := HighPolyMeshKit.make_horn(0.075, clampf(span * 0.11, 0.28, 0.56), 0.42, 12)
	var collar_mesh := HighPolyMeshKit.make_torus(0.24, 0.055, 22, 12)

	for s_i in range(4):
		var frac := lerpf(-0.82, 0.82, float(s_i) / 3.0)
		if absf(frac) < 0.18:
			continue
		var dist_pos := frac * half_span
		for side: float in [-1.0, 1.0]:
			var sp_mi := MeshInstance3D.new()
			sp_mi.mesh = spike_mesh
			sp_mi.material_override = metal_mat
			if along_x:
				sp_mi.position = Vector3(dist_pos, beam_y, side * 0.18)
				sp_mi.rotation = Vector3(side * PI * 0.48, 0.0, 0.0)
			else:
				sp_mi.position = Vector3(side * 0.18, beam_y, dist_pos)
				sp_mi.rotation = Vector3(0.0, 0.0, -side * PI * 0.48)
			sp_mi.set_meta("pbr_role", "metal")
			det.add_child(sp_mi)

	# End-cap torus braces near beam tips
	for end_sign: float in [-1.0, 1.0]:
		var end_mi := MeshInstance3D.new()
		end_mi.mesh = collar_mesh
		end_mi.material_override = glow_mat
		if along_x:
			end_mi.position = Vector3(end_sign * half_span * 0.88, beam_y, 0.0)
			end_mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
		else:
			end_mi.position = Vector3(0.0, beam_y, end_sign * half_span * 0.88)
			end_mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		end_mi.set_meta("pbr_role", "metal")
		det.add_child(end_mi)


func _sculpt_crosser_details(
	det: Node3D,
	aabb: AABB,
	primary_mat: StandardMaterial3D,
	metal_mat: StandardMaterial3D,
	dark_iron: StandardMaterial3D
) -> void:
	## Rounded/detailed crosser: roof dome/eave crown, spoked wheel toruses & beveled bumper bars!
	var w := clampf(aabb.size.x, 0.8, 5.5)
	var h := clampf(aabb.size.y, 0.6, 3.8)
	var d := clampf(aabb.size.z, 0.8, 4.2)
	var c := aabb.get_center()
	var top_y := aabb.position.y + aabb.size.y
	var bot_y := aabb.position.y

	# Sweeping curved roof eave or ornate dome crowning the crosser
	var roof_mi := MeshInstance3D.new()
	if w > d * 1.25:
		roof_mi.mesh = HighPolyMeshKit.make_curved_roof_eave(w * 0.96, d * 0.98, clampf(h * 0.26, 0.28, 0.65), 0.22)
		roof_mi.position = Vector3(c.x, top_y - 0.05, c.z)
	else:
		roof_mi.mesh = HighPolyMeshKit.make_ornate_dome(minf(w, d) * 0.44, clampf(h * 0.28, 0.28, 0.62), 12, 26)
		roof_mi.position = Vector3(c.x, top_y - 0.04, c.z)
	roof_mi.material_override = primary_mat if primary_mat != null else metal_mat
	roof_mi.set_meta("pbr_role", "metal")
	det.add_child(roof_mi)

	# 4 spoked wheel toruses + hub caps along the lower hull
	var wheel_r := clampf(h * 0.22, 0.20, 0.46)
	var wheel_torus := HighPolyMeshKit.make_torus(wheel_r, wheel_r * 0.26, 24, 12)
	var hub_cyl := CylinderMesh.new()
	hub_cyl.top_radius = wheel_r * 0.36
	hub_cyl.bottom_radius = wheel_r * 0.36
	hub_cyl.height = 0.16
	hub_cyl.radial_segments = 18

	for sz: float in [-1.0, 1.0]:
		for sx: float in [-0.34, 0.34]:
			var wx := c.x + sx * w
			var wz := c.z + sz * (d * 0.48)
			var wy := bot_y + wheel_r * 0.95

			var w_mi := MeshInstance3D.new()
			w_mi.mesh = wheel_torus
			w_mi.material_override = dark_iron
			w_mi.position = Vector3(wx, wy, wz)
			w_mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
			w_mi.set_meta("pbr_role", "metal")
			det.add_child(w_mi)

			var hc_mi := MeshInstance3D.new()
			hc_mi.mesh = hub_cyl
			hc_mi.material_override = metal_mat
			hc_mi.position = Vector3(wx, wy, wz)
			hc_mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
			hc_mi.set_meta("pbr_role", "metal")
			det.add_child(hc_mi)

	# Beveled front/rear bumper bars + curved ramming horns on leading X faces
	var bumper_mesh := HighPolyMeshKit.make_beveled_box(Vector3(0.22, clampf(h * 0.18, 0.16, 0.34), d * 0.92), 0.04)
	var horn_mesh := HighPolyMeshKit.make_horn(0.065, clampf(w * 0.18, 0.24, 0.48), 0.32, 10)
	for side_x: float in [-1.0, 1.0]:
		var b_mi := MeshInstance3D.new()
		b_mi.mesh = bumper_mesh
		b_mi.material_override = metal_mat
		b_mi.position = Vector3(c.x + side_x * (w * 0.50), bot_y + h * 0.26, c.z)
		b_mi.set_meta("pbr_role", "metal")
		det.add_child(b_mi)

		for side_z: float in [-0.32, 0.32]:
			var h_mi := MeshInstance3D.new()
			h_mi.mesh = horn_mesh
			h_mi.material_override = metal_mat
			h_mi.position = Vector3(c.x + side_x * (w * 0.52), bot_y + h * 0.32, c.z + side_z * d)
			h_mi.rotation = Vector3(0.0, 0.0, -side_x * PI * 0.45)
			h_mi.set_meta("pbr_role", "metal")
			det.add_child(h_mi)


func _sculpt_geyser_details(
	det: Node3D,
	aabb: AABB,
	base_col: Color,
	metal_mat: StandardMaterial3D,
	nozzle_glow: StandardMaterial3D
) -> void:
	## Sculpted rock crater rim + glowing brass/iron nozzle rings around the vent throat!
	var rim_r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.46, 0.65, 1.55)
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = base_col.darkened(0.22)
	rock_mat.roughness = 0.88
	rock_mat.metallic = 0.06

	# 6 organically displaced sculpted rock crags forming the crater rim
	for i in range(6):
		var ang := float(i) * (TAU / 6.0) + 0.25
		var rock_mi := MeshInstance3D.new()
		rock_mi.mesh = HighPolyMeshKit.make_sculpted_rock(
			clampf(rim_r * 0.36, 0.24, 0.52),
			i * 3 + 7,
			Vector3(1.18, 0.68, 1.05)
		)
		rock_mi.material_override = rock_mat
		rock_mi.position = Vector3(cos(ang) * rim_r, 0.14, sin(ang) * rim_r)
		rock_mi.rotation.y = ang
		rock_mi.set_meta("pbr_role", "rock")
		det.add_child(rock_mi)

	# Stacked brass/iron torus nozzle collars + inner glowing throat ring
	var outer_nozzle := HighPolyMeshKit.make_torus(rim_r * 0.72, clampf(rim_r * 0.11, 0.07, 0.16), 28, 14)
	var outer_mi := MeshInstance3D.new()
	outer_mi.mesh = outer_nozzle
	outer_mi.material_override = metal_mat
	outer_mi.position = Vector3(0.0, 0.22, 0.0)
	outer_mi.set_meta("pbr_role", "metal")
	det.add_child(outer_mi)

	var inner_nozzle := HighPolyMeshKit.make_torus(rim_r * 0.52, clampf(rim_r * 0.08, 0.05, 0.12), 28, 14)
	var inner_mi := MeshInstance3D.new()
	inner_mi.mesh = inner_nozzle
	inner_mi.material_override = nozzle_glow
	inner_mi.position = Vector3(0.0, 0.30, 0.0)
	inner_mi.set_meta("pbr_role", "metal")
	det.add_child(inner_mi)

	# 4 curved pressure vent fins around the nozzle
	var fin_mesh := HighPolyMeshKit.make_horn(0.065, clampf(rim_r * 0.38, 0.24, 0.45), 0.36, 10)
	for i in range(4):
		var ang := float(i) * (TAU / 4.0)
		var f_mi := MeshInstance3D.new()
		f_mi.mesh = fin_mesh
		f_mi.material_override = metal_mat
		f_mi.position = Vector3(cos(ang) * rim_r * 0.72, 0.20, sin(ang) * rim_r * 0.72)
		f_mi.rotation = Vector3(0.28 * sin(ang), -ang, -0.28 * cos(ang))
		f_mi.set_meta("pbr_role", "metal")
		det.add_child(f_mi)


func _sculpt_wind_vortex_details(det: Node3D, aabb: AABB, energy_col: Color) -> void:
	## Multi-tiered swirling vortex torus rings + sculpted funnel shells & wind ribbons!
	var base_r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.42, 0.85, 2.2)
	var total_h := clampf(aabb.size.y, 2.8, 7.5)

	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(energy_col.r, energy_col.g, energy_col.b, 0.52)
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.emission_enabled = true
	ring_mat.emission = energy_col.lightened(0.25)
	ring_mat.emission_energy_multiplier = 1.35
	ring_mat.roughness = 0.25
	ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var shell_mat := StandardMaterial3D.new()
	shell_mat.albedo_color = Color(energy_col.r, energy_col.g, energy_col.b, 0.26)
	shell_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shell_mat.emission_enabled = true
	shell_mat.emission = energy_col
	shell_mat.emission_energy_multiplier = 0.85
	shell_mat.roughness = 0.30
	shell_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# 5 ascending, widening tilted vortex torus rings
	for i in range(5):
		var frac := float(i) / 4.0
		var r := lerpf(base_r * 0.55, base_r * 1.48, frac)
		var tube := lerpf(0.07, 0.14, frac)
		var ring_mi := MeshInstance3D.new()
		ring_mi.mesh = HighPolyMeshKit.make_torus(r, tube, 28, 12)
		ring_mi.material_override = ring_mat
		ring_mi.position = Vector3(0.0, lerpf(0.35, total_h * 0.92, frac), 0.0)
		var tilt := 0.16 * (1.0 if i % 2 == 0 else -1.0)
		ring_mi.rotation = Vector3(tilt, float(i) * 0.7, -tilt * 0.75)
		ring_mi.set_meta("pbr_role", "vortex")
		det.add_child(ring_mi)

	# 2 sculpted scalloped funnel shells (inverted widening cones) for layered atmospheric depth
	for tier in range(2):
		var t_bot := lerpf(0.35, total_h * 0.45, float(tier))
		var t_h := total_h * 0.48
		var r_lo := lerpf(base_r * 0.45, base_r * 0.95, float(tier))
		var r_hi := lerpf(base_r * 1.05, base_r * 1.55, float(tier))
		var funnel_mi := MeshInstance3D.new()
		# make_scalloped_pine_tier has top_r at +y and bot_r at -y, so top_r > bot_r creates a true widening funnel!
		funnel_mi.mesh = HighPolyMeshKit.make_scalloped_pine_tier(r_hi, r_lo, t_h, 7 + tier * 2, 28)
		funnel_mi.material_override = shell_mat
		funnel_mi.position = Vector3(0.0, t_bot + t_h * 0.5, 0.0)
		funnel_mi.set_meta("pbr_role", "vortex")
		det.add_child(funnel_mi)

	# 4 curved sweeping wind-ribbon tendrils spiraling up the funnel
	var ribbon_mesh := HighPolyMeshKit.make_horn(0.11, total_h * 0.48, 0.55, 12)
	for i in range(4):
		var ang := float(i) * (TAU / 4.0)
		var rib_mi := MeshInstance3D.new()
		rib_mi.mesh = ribbon_mesh
		rib_mi.material_override = ring_mat
		rib_mi.position = Vector3(cos(ang) * base_r * 0.75, total_h * 0.22 + float(i) * 0.35, sin(ang) * base_r * 0.75)
		rib_mi.rotation = Vector3(0.25, ang + PI * 0.5, -0.32)
		rib_mi.set_meta("pbr_role", "vortex")
		det.add_child(rib_mi)
