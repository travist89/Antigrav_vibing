extends RefCounted

## 6 High-Poly Jolt-Safe Advanced Obstacles Kit (Godot 4.6.1-stable).
## Follows the exact PlatformNodeBase pattern from moving_platform_kit.gd:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool
##
## Archetypes (themed across all 11 biomes via PlatformThemeFactory + HighPolyMeshKit):
##   1. Wall Piston      - Wall-mounted hydraulic/stone ram with 0.55s amber/red telegraph
##   2. Conveyor Strip   - Industrial/cable track with spinning rollers & scrolling chevrons
##   3. Pinball Bumper   - Elastic themed dome/bell with squash-stretch & horizontal ricochet
##   4. Pulsing Gate     - Twin emitter pylons framing 3 synced energy/flame/rune bars
##   5. Tipping Bridge   - Hinged drawbridge / cracking slab tipping 72 deg then rising back
##   6. Young Climb Wall - Vertical vine-lattice / trellis wall in group "young_climb_walls"

const PlatformKit = preload("res://scenes/levels/moving_platform_kit.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# Shared Base Class (extends PlatformNodeBase) & Theme Visual Helpers
# ==============================================================================

class ObstacleNodeBase extends PlatformKit.PlatformNodeBase:
	static func _basis_from_forward_z(forward_z: Vector3) -> Basis:
		var z_axis := forward_z
		if not z_axis.is_finite() or z_axis.length_squared() < 1e-6:
			z_axis = Vector3.BACK
		else:
			z_axis = z_axis.normalized()
		var up_ref := Vector3.UP
		if absf(z_axis.dot(up_ref)) > 0.96:
			up_ref = Vector3.FORWARD
		var x_axis := up_ref.cross(z_axis).normalized()
		var y_axis := z_axis.cross(x_axis).normalized()
		return Basis(x_axis, y_axis, z_axis)

	static func _make_dynamic_mat(
		col: Color,
		rough: float = 0.35,
		metal: float = 0.20,
		emit_col: Color = Color(0, 0, 0),
		emit_energy: float = 0.0,
		alpha: float = 1.0
	) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(col.r, col.g, col.b, alpha)
		m.roughness = rough
		m.metallic = metal
		if emit_energy > 0.001:
			m.emission_enabled = true
			m.emission = emit_col
			m.emission_energy_multiplier = emit_energy
		if alpha < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m

	static func _theme_gate_beam_color(theme_id: String, pal: Dictionary) -> Color:
		var t := ThemeFactory._norm_theme(theme_id)
		match t:
			"tokyo":
				return Color(1.0, 0.14, 0.72)
			"volcano":
				return Color(1.0, 0.36, 0.06)
			"valhalla":
				return Color(0.56, 0.88, 1.0)
			"olympus":
				return Color(1.0, 0.86, 0.32)
			"snowy":
				return Color(0.45, 0.94, 1.0)
			"great_wall":
				return Color(0.22, 0.94, 0.62)
			"mars":
				return Color(1.0, 0.54, 0.14)
			"san_francisco":
				return Color(1.0, 0.44, 0.14)
			"beanstalk":
				return Color(0.62, 1.0, 0.28)
			"mustard_heaven":
				return Color(1.0, 0.86, 0.18)
			_:
				return pal["glow"]

	static func _theme_bumper_style(theme_id: String) -> String:
		var t := ThemeFactory._norm_theme(theme_id)
		match t:
			"beanstalk", "knoll":
				return "mushroom"
			"san_francisco", "olympus", "great_wall", "valhalla":
				return "bell"
			_:
				return "neon"


# ==============================================================================
# 1. WALL PISTON (Cliff-Mounted Ram with 0.55s Amber/Red Telegraph)
# ==============================================================================

class WallPistonObstacle extends ObstacleNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _push_dir: Vector3 = Vector3.RIGHT
	var _stroke_length: float = 4.0
	var _head_size: Vector3 = Vector3(2.2, 2.2, 0.85)
	var _theme: String = "knoll"

	var _recess_duration: float = 1.35
	var _warn_duration: float = 0.55
	var _punch_duration: float = 0.22
	var _hold_duration: float = 0.55
	var _retract_duration: float = 0.65
	var _phase: float = 0.0
	var _knock_speed: float = 15.5
	var _hit_cooldown_duration: float = 1.0

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _extension: float = 0.0

	var _head_body: AnimatableBody3D = null
	var _shaft_pivot: Node3D = null
	var _warn_mat: StandardMaterial3D = null
	var _head_trim_mat: StandardMaterial3D = null
	var _idle_glow_col: Color = Color(1.0, 0.8, 0.25)

	func setup(
		origin: Vector3,
		push_dir: Vector3,
		stroke_length: float,
		head_size: Vector3,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_push_dir = push_dir.normalized() if (push_dir.is_finite() and push_dir.length_squared() > 1e-6) else Vector3.RIGHT
		_stroke_length = maxf(0.8, stroke_length)
		_head_size = Vector3(
			maxf(0.6, head_size.x),
			maxf(0.6, head_size.y),
			maxf(0.35, head_size.z)
		)
		_theme = ThemeFactory._norm_theme(theme)

		_recess_duration = maxf(0.25, float(cfg.get("recess_duration", 1.35)))
		_warn_duration = maxf(0.25, float(cfg.get("warn_duration", 0.55)))
		_punch_duration = maxf(0.10, float(cfg.get("punch_duration", 0.22)))
		_hold_duration = maxf(0.15, float(cfg.get("hold_duration", 0.55)))
		_retract_duration = maxf(0.20, float(cfg.get("retract_duration", 0.65)))
		_phase = float(cfg.get("phase", 0.0))
		_knock_speed = maxf(5.0, float(cfg.get("knock_speed", 15.5)))
		_hit_cooldown_duration = maxf(0.25, float(cfg.get("hit_cooldown", 1.0)))

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_idle_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var top_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]) * 0.85, float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.65, 0.25)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.30, 0.65)
		var stripe_dark := ThemeFactory._mat(Color(0.12, 0.12, 0.14), 0.45, 0.55)
		var stripe_bright := ThemeFactory._mat(pal["accent"], 0.32, 0.35, 0.45)

		_warn_mat = _make_dynamic_mat(pal["trim"], 0.25, 0.35, pal["glow"], 0.4)
		_head_trim_mat = _make_dynamic_mat(pal["accent"], 0.28, 0.40, pal["glow"], 0.55)

		# 1. Wall-mounted high-poly housing (flush at z = 0, recessed slightly into cliff)
		var housing_size := Vector3(_head_size.x + 0.55, _head_size.y + 0.55, 0.72)

		# Permanent engine-level terrain clearance: sample optional ground_fn across the
		# 3x3 housing footprint + 4 points along the full forward stroke so pistons on
		# sloped ramps never clip into uphill terrain, and seat them on a grounded pedestal.
		var ground_fn_var: Variant = cfg.get("ground_fn", Callable())
		var auto_pedestal := bool(cfg.get("auto_pedestal", true))
		var sampled_min_ground_y := INF
		var has_ground_sample := false
		if ground_fn_var is Callable and (ground_fn_var as Callable).is_valid():
			var ground_fn: Callable = ground_fn_var
			var orient := _basis_from_forward_z(_push_dir)
			var max_ground_y := -INF
			var lat_half := housing_size.x * 0.55
			var depth_half := 0.65
			# 3x3 grid over entire housing footprint
			for ix in [-1.0, 0.0, 1.0]:
				for iz in [-1.0, 0.0, 1.0]:
					var sp := _origin + orient.x * (float(ix) * lat_half) + orient.z * (float(iz) * depth_half)
					var gy := float(ground_fn.call(sp.x, sp.z))
					if is_finite(gy):
						max_ground_y = maxf(max_ground_y, gy)
						sampled_min_ground_y = minf(sampled_min_ground_y, gy)
						has_ground_sample = true
			# 4 sample points along the full _stroke_length forward sweep
			for si in range(1, 5):
				var t := _stroke_length * (float(si) * 0.25)
				var sp := _origin + _push_dir * t
				var gy := float(ground_fn.call(sp.x, sp.z))
				if is_finite(gy):
					max_ground_y = maxf(max_ground_y, gy)
					sampled_min_ground_y = minf(sampled_min_ground_y, gy)
					has_ground_sample = true
			if has_ground_sample:
				_origin.y = maxf(_origin.y, max_ground_y + housing_size.y * 0.5 + 0.28)

		var housing_root := Node3D.new()
		housing_root.name = "PistonHousing"
		add_child(housing_root)

		if has_ground_sample and auto_pedestal:
			var ped_top_world_y := (_origin.y - housing_size.y * 0.5) + 0.08
			var ped_bot_world_y := sampled_min_ground_y - 2.5
			var ped_h := maxf(0.5, ped_top_world_y - ped_bot_world_y)
			var ped_center_local_y := ((ped_top_world_y + ped_bot_world_y) * 0.5) - _origin.y
			ThemeFactory._add_mesh(
				housing_root,
				MeshKit.make_beveled_box(Vector3(housing_size.x * 0.88, ped_h, housing_size.z * 0.96), 0.08),
				under_mat,
				Vector3(0.0, ped_center_local_y, -0.22)
			)
			ThemeFactory._add_mesh(
				housing_root,
				MeshKit.make_beveled_box(Vector3(housing_size.x * 0.96, 0.16, housing_size.z * 1.04), 0.04),
				trim_mat,
				Vector3(0.0, -housing_size.y * 0.5 - 0.04, -0.22)
			)

		ThemeFactory._add_mesh(
			housing_root,
			MeshKit.make_beveled_box(housing_size, 0.12),
			body_mat,
			Vector3(0.0, 0.0, -0.22)
		)
		# Ornate collar flange around piston port
		var collar_r := minf(_head_size.x, _head_size.y) * 0.42
		ThemeFactory._add_mesh(
			housing_root,
			MeshKit.make_torus(collar_r, 0.11, 24, 12),
			trim_mat,
			Vector3(0.0, 0.0, 0.14),
			Vector3(90.0, 0.0, 0.0)
		)
		# Glowing warning beacon ring on housing front
		ThemeFactory._add_mesh(
			housing_root,
			MeshKit.make_torus(collar_r * 1.18, 0.075, 24, 10),
			_warn_mat,
			Vector3(0.0, 0.0, 0.16),
			Vector3(90.0, 0.0, 0.0),
			Vector3.ONE,
			false
		)
		# Corner mounting bolts
		for sx in [-1.0, 1.0]:
			for sy in [-1.0, 1.0]:
				ThemeFactory._add_mesh(
					housing_root,
					ThemeFactory._cyl(0.11, 0.13, 0.16, 10),
					under_mat,
					Vector3(sx * (housing_size.x * 0.40), sy * (housing_size.y * 0.40), 0.14),
					Vector3(90.0, 0.0, 0.0)
				)

		# 2. Striped telescoping ram shaft (scales cleanly along +Z from housing to head)
		_shaft_pivot = Node3D.new()
		_shaft_pivot.name = "PistonShaft"
		add_child(_shaft_pivot)
		var shaft_r := clampf(minf(_head_size.x, _head_size.y) * 0.26, 0.20, 0.65)
		var seg_count := 6
		var seg_len := 1.0 / float(seg_count)
		for i in range(seg_count):
			var smat: Material = stripe_bright if (i % 2 == 0) else stripe_dark
			ThemeFactory._add_mesh(
				_shaft_pivot,
				ThemeFactory._cyl(shaft_r, shaft_r, seg_len, 18),
				smat,
				Vector3(0.0, 0.0, (float(i) + 0.5) * seg_len),
				Vector3(90.0, 0.0, 0.0)
			)

		# 3. Moving beveled striking head (AnimatableBody3D, Jolt-safe)
		_head_body = AnimatableBody3D.new()
		_head_body.name = "PistonHead"
		_head_body.sync_to_physics = false
		_head_body.collision_layer = 1
		_head_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.0
		pmat.bounce = 0.05
		_head_body.physics_material_override = pmat
		add_child(_head_body)

		var col := CollisionShape3D.new()
		col.name = "PistonHeadCollider"
		var box := BoxShape3D.new()
		box.size = _head_size
		col.shape = box
		_head_body.add_child(col)

		# Main beveled ram plate
		ThemeFactory._add_mesh(
			_head_body,
			MeshKit.make_beveled_box(_head_size, minf(0.14, minf(_head_size.x, _head_size.y) * 0.14)),
			top_mat
		)
		# Front impact bumper plate
		var face_size := Vector3(_head_size.x * 0.84, _head_size.y * 0.84, 0.14)
		ThemeFactory._add_mesh(
			_head_body,
			MeshKit.make_beveled_box(face_size, 0.05),
			trim_mat,
			Vector3(0.0, 0.0, _head_size.z * 0.5 + 0.04)
		)
		# Glowing warning frame around striking face
		var rim_r := minf(_head_size.x, _head_size.y) * 0.34
		ThemeFactory._add_mesh(
			_head_body,
			MeshKit.make_torus(rim_r, 0.065, 22, 10),
			_head_trim_mat,
			Vector3(0.0, 0.0, _head_size.z * 0.5 + 0.11),
			Vector3(90.0, 0.0, 0.0),
			Vector3.ONE,
			false
		)
		# Center boss / spike ornament
		var boss_mesh: Mesh = (
			MeshKit.make_ornate_dome(rim_r * 0.65, 0.28, 8, 18)
			if _theme in ["olympus", "valhalla", "great_wall", "san_francisco"]
			else ThemeFactory._cyl(rim_r * 0.38, rim_r * 0.62, 0.24, 14)
		)
		ThemeFactory._add_mesh(
			_head_body,
			boss_mesh,
			under_mat,
			Vector3(0.0, 0.0, _head_size.z * 0.5 + 0.12),
			Vector3(90.0, 0.0, 0.0)
		)

		reset_platform()

	func _apply_extension(ext: float, shudder: Vector3) -> void:
		_extension = ext
		var head_z := _head_size.z * 0.5 + ext
		if is_instance_valid(_head_body):
			_head_body.position = Vector3(shudder.x, shudder.y, head_z + shudder.z)
		if is_instance_valid(_shaft_pivot):
			var shaft_len := maxf(0.05, ext + 0.12)
			_shaft_pivot.scale = Vector3(1.0, 1.0, shaft_len)
			_shaft_pivot.visible = ext > 0.02

	func _set_warning_state(is_warning: bool, is_punching: bool, pulse_t: float) -> void:
		if _warn_mat == null or _head_trim_mat == null:
			return
		if is_warning:
			var flash := 0.5 + 0.5 * sin(pulse_t * 30.0)
			var col := Color(1.0, 0.58, 0.08).lerp(Color(1.0, 0.14, 0.06), flash)
			_warn_mat.albedo_color = col
			_warn_mat.emission = col
			_warn_mat.emission_energy_multiplier = lerpf(1.8, 3.8, flash)
			_head_trim_mat.albedo_color = col
			_head_trim_mat.emission = col
			_head_trim_mat.emission_energy_multiplier = lerpf(1.6, 3.4, flash)
		elif is_punching:
			var hot := Color(1.0, 0.20, 0.06)
			_warn_mat.albedo_color = hot
			_warn_mat.emission = hot
			_warn_mat.emission_energy_multiplier = 3.2
			_head_trim_mat.albedo_color = hot
			_head_trim_mat.emission = hot
			_head_trim_mat.emission_energy_multiplier = 2.8
		else:
			_warn_mat.albedo_color = _idle_glow_col
			_warn_mat.emission = _idle_glow_col
			_warn_mat.emission_energy_multiplier = 0.40
			_head_trim_mat.albedo_color = _idle_glow_col
			_head_trim_mat.emission = _idle_glow_col
			_head_trim_mat.emission_energy_multiplier = 0.55

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		var xform := Transform3D(_basis_from_forward_z(_push_dir), _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform
		_apply_extension(0.0, Vector3.ZERO)
		_set_warning_state(false, false, 0.0)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_head_body):
			return
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var t0 := _recess_duration
		var t1 := t0 + _warn_duration
		var t2 := t1 + _punch_duration
		var t3 := t2 + _hold_duration
		var period := t3 + _retract_duration
		var lt := fposmod(_time + _phase, period)

		var ext := 0.0
		var shudder := Vector3.ZERO
		var is_warn := false
		var is_punch := false

		if lt < t0:
			ext = 0.0
		elif lt < t1:
			is_warn = true
			var u := (lt - t0) / _warn_duration
			var amp := 0.025 + 0.035 * u
			shudder = Vector3(
				sin(_time * 68.0) * amp,
				cos(_time * 54.0) * amp,
				0.04 * u
			)
			ext = 0.0
		elif lt < t2:
			is_punch = true
			var u := (lt - t1) / _punch_duration
			var eased := 1.0 - pow(1.0 - u, 3.0)
			ext = _stroke_length * eased
		elif lt < t3:
			is_punch = (lt - t2) < 0.14
			ext = _stroke_length
		else:
			var u := (lt - t3) / _retract_duration
			var eased := u * u * (3.0 - 2.0 * u)
			ext = _stroke_length * (1.0 - eased)

		_apply_extension(ext, shudder)
		_set_warning_state(is_warn, is_punch, _time)

		if is_punch and _hit_cooldown <= 0.0 and _is_climbing(_player):
			var torso := _get_torso(_player)
			if torso != null and torso.global_position.is_finite():
				var lp := to_local(torso.global_position)
				if (
					absf(lp.x) <= _head_size.x * 0.5 + 0.65
					and absf(lp.y) <= _head_size.y * 0.5 + 0.78
					and lp.z >= -0.35
					and lp.z <= ext + _head_size.z + 0.75
				):
					_hit_cooldown = _hit_cooldown_duration
					var knock_dir := (_push_dir + Vector3(0.0, 0.28, 0.0)).normalized()
					var knock_vel := knock_dir * _knock_speed
					for rb in _get_active_bodies(_player):
						rb.sleeping = false
						if knock_vel.is_finite():
							rb.linear_velocity = rb.linear_velocity * 0.2 + knock_vel
					if _player.has_method("take_hazard_damage"):
						_player.take_hazard_damage("moving_obstacle")
					if _player.has_method("trigger_impact_crunch"):
						_player.trigger_impact_crunch(_head_body.global_position, 0.85)
					var am := get_node_or_null("/root/AudioManager")
					if am != null and am.has_method("play_patrol_bonk"):
						am.play_patrol_bonk()


static func spawn_wall_piston(
	parent: Node3D,
	origin: Vector3,
	push_dir: Vector3,
	stroke_length: float,
	head_size: Vector3,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	var node := WallPistonObstacle.new()
	node.name = str(cfg.get("name", "WallPiston"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, push_dir, stroke_length, head_size, theme, cfg)
	return node


# ==============================================================================
# 2. CONVEYOR STRIP (Spinning Rollers + Glowing Chevrons + PhysicsServer3D Carry)
# ==============================================================================

class ConveyorStripObstacle extends ObstacleNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _deck_size: Vector3 = Vector3(3.4, 0.5, 10.0)
	var _belt_dir: Vector3 = Vector3.FORWARD
	var _belt_speed: float = 4.5
	var _theme: String = "san_francisco"

	var _body: StaticBody3D = null
	var _rollers: Array[Node3D] = []
	var _chevrons: Array[Node3D] = []
	var _roller_radius: float = 0.28
	var _scroll_offset: float = 0.0
	var _belt_span: float = 9.0

	func setup(
		origin: Vector3,
		deck_size: Vector3,
		belt_dir: Vector3,
		belt_speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_deck_size = Vector3(
			maxf(1.2, deck_size.x),
			maxf(0.28, deck_size.y),
			maxf(1.8, deck_size.z)
		)
		var flat_dir := Vector3(belt_dir.x, 0.0, belt_dir.z)
		if not flat_dir.is_finite() or flat_dir.length_squared() < 1e-6:
			flat_dir = Vector3.FORWARD
		_belt_dir = flat_dir.normalized()
		_belt_speed = belt_speed if is_finite(belt_speed) else 4.5
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var rail_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]) * 0.85, maxf(0.35, float(pal["metal"])))
		var bed_mat := ThemeFactory._mat(pal["under"].darkened(0.35), 0.78, 0.15)
		var truss_mat := ThemeFactory._mat(pal["under"].darkened(0.42), 0.62, 0.48)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.60)
		var roller_mat := ThemeFactory._mat(pal["top"], 0.36, 0.55)

		# Resolve strategic treadmill mode: HEADWIND (slow-down, +Z) vs TAILWIND (speed-boost, -Z)
		var raw_mode := str(cfg.get("mode", "")).strip_edges().to_lower()
		var resolved_mode := "neutral"
		if raw_mode in ["headwind", "slow", "slow_down", "slowdown", "resist"]:
			resolved_mode = "headwind"
		elif raw_mode in ["tailwind", "speed", "speed_up", "speedup", "boost"]:
			resolved_mode = "tailwind"
		else:
			var eff_dir := _belt_dir * (1.0 if _belt_speed >= 0.0 else -1.0)
			if eff_dir.z > 0.25:
				resolved_mode = "headwind"
			elif eff_dir.z < -0.25:
				resolved_mode = "tailwind"

		var chev_mat: Material
		var strip_accent_mat: Material
		if resolved_mode == "headwind":
			# Bold glowing amber-red backward chevrons & dark industrial hazard curbs
			chev_mat = _make_dynamic_mat(Color(1.0, 0.28, 0.10), 0.16, 0.10, Color(1.0, 0.20, 0.04), 2.35)
			strip_accent_mat = _make_dynamic_mat(Color(1.0, 0.38, 0.08), 0.22, 0.25, Color(1.0, 0.24, 0.04), 1.45)
			rail_mat = ThemeFactory._mat(Color(0.16, 0.14, 0.16), 0.52, 0.58)
		elif resolved_mode == "tailwind":
			# Bold glowing electric-cyan/emerald forward chevrons & boost launch lip
			chev_mat = _make_dynamic_mat(Color(0.14, 0.98, 0.78), 0.16, 0.10, Color(0.08, 0.96, 0.72), 2.35)
			strip_accent_mat = _make_dynamic_mat(Color(0.16, 1.0, 0.82), 0.20, 0.25, Color(0.10, 0.92, 0.76), 1.65)
		else:
			chev_mat = ThemeFactory._mat(pal["glow"], 0.18, 0.10, 1.65)
			strip_accent_mat = trim_mat

		# Solid StaticBody3D (layer 1, friction = 0.0 so Jolt never fights PhysicsServer3D carry)
		_body = StaticBody3D.new()
		_body.name = "ConveyorDeckBody"
		_body.collision_layer = 1
		_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.0
		pmat.bounce = 0.0
		_body.physics_material_override = pmat
		add_child(_body)

		var col := CollisionShape3D.new()
		col.name = "ConveyorCollider"
		var box := BoxShape3D.new()
		box.size = _deck_size
		col.shape = box
		_body.add_child(col)

		var w := _deck_size.x
		var h := _deck_size.y
		var d := _deck_size.z
		var hx := w * 0.5
		var hy := h * 0.5
		var hz := d * 0.5
		var rail_w := clampf(w * 0.11, 0.18, 0.36)
		var inner_w := maxf(0.6, w - rail_w * 2.0)

		# Central recessed belt bed
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(inner_w, h * 0.84, d - 0.18), 0.05),
			bed_mat,
			Vector3(0.0, -h * 0.04, 0.0)
		)

		# Thick solid underside bridge truss / deck structure (>= 0.78m total depth from top surface)
		var truss_total_depth := maxf(0.78, h + 0.30)
		var under_h := maxf(0.32, truss_total_depth - h * 0.65)
		var under_center_y := hy - truss_total_depth + under_h * 0.5
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(w * 0.90, under_h * 0.62, d - 0.12), 0.05),
			truss_mat,
			Vector3(0.0, under_center_y + under_h * 0.18, 0.0)
		)
		# Longitudinal underside steel I-beam girders + cross-ribs so chasm spans read as solid bridges
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(maxf(0.20, rail_w * 0.85), under_h, d + 0.08), 0.04),
				truss_mat,
				Vector3(sx * (hx - rail_w * 0.65), under_center_y, 0.0)
			)
		var rib_count := maxi(3, int(floor(d / 2.2)) + 1)
		for ri in range(rib_count):
			var u := float(ri) / float(maxi(1, rib_count - 1))
			var rz := lerpf(-hz + 0.35, hz - 0.35, u)
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(w * 0.94, under_h * 0.42, 0.22), 0.03),
				rail_mat,
				Vector3(0.0, under_center_y - under_h * 0.20, rz)
			)

		# Left & Right armored beveled side curbs + mode-colored glowing edge strips
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(rail_w, h * 1.18, d + 0.16), 0.06),
				rail_mat,
				Vector3(sx * (hx - rail_w * 0.5), 0.04, 0.0)
			)
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(rail_w * 0.42, 0.09, d + 0.08), 0.02),
				strip_accent_mat,
				Vector3(sx * (hx - rail_w * 0.5), hy + 0.08, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

		# Optional crisp waist-high industrial/themed side guardrails for narrow chasm bridges
		if bool(cfg.get("add_side_rails", false)):
			var post_h := 0.92
			var post_count := maxi(3, int(floor(d / 2.15)) + 1)
			var post_mesh := MeshKit.make_beveled_box(Vector3(0.11, post_h, 0.11), 0.02)
			var top_bar_mesh := MeshKit.make_beveled_box(Vector3(0.09, 0.09, d + 0.10), 0.02)
			var mid_bar_mesh := MeshKit.make_beveled_box(Vector3(0.06, 0.06, d + 0.06), 0.015)
			var glow_rail_mesh := MeshKit.make_beveled_box(Vector3(0.05, 0.04, d), 0.01)
			for sx_v in [-1.0, 1.0]:
				var sx := float(sx_v)
				var rx_pos := sx * (hx - rail_w * 0.45)
				for pi in range(post_count):
					var u := float(pi) / float(maxi(1, post_count - 1))
					var pz := lerpf(-hz + 0.25, hz - 0.25, u)
					ThemeFactory._add_mesh(
						self,
						post_mesh,
						rail_mat,
						Vector3(rx_pos, hy + post_h * 0.5, pz)
					)
				ThemeFactory._add_mesh(
					self,
					top_bar_mesh,
					trim_mat,
					Vector3(rx_pos, hy + post_h, 0.0)
				)
				ThemeFactory._add_mesh(
					self,
					mid_bar_mesh,
					rail_mat,
					Vector3(rx_pos, hy + post_h * 0.52, 0.0)
				)
				ThemeFactory._add_mesh(
					self,
					glow_rail_mesh,
					strip_accent_mat,
					Vector3(rx_pos - sx * 0.04, hy + post_h + 0.04, 0.0),
					Vector3.ZERO,
					Vector3.ONE,
					false
				)

		# Tailwind speed-boost launch-ramp end lip at the belt exit edge
		if resolved_mode == "tailwind":
			var exit_sign := 1.0 if _belt_speed >= 0.0 else -1.0
			var lip_z := exit_sign * (hz + 0.18)
			var lip_pitch := -16.0 * exit_sign
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(inner_w + 0.08, 0.14, 0.58), 0.03),
				rail_mat,
				Vector3(0.0, hy + 0.02, lip_z),
				Vector3(lip_pitch, 0.0, 0.0)
			)
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(inner_w + 0.04, 0.06, 0.30), 0.015),
				chev_mat,
				Vector3(0.0, hy + 0.09, lip_z + exit_sign * 0.10),
				Vector3(lip_pitch, 0.0, 0.0),
				Vector3.ONE,
				false
			)

		# Spinning end rollers at z = -hz and z = +hz
		_roller_radius = clampf(h * 0.56, 0.18, 0.42)
		_rollers.clear()
		for sz in [-1.0, 1.0]:
			var r_pivot := Node3D.new()
			r_pivot.name = "EndRoller_%s" % ("Front" if sz > 0.0 else "Back")
			r_pivot.position = Vector3(0.0, 0.0, sz * hz)
			add_child(r_pivot)

			ThemeFactory._add_mesh(
				r_pivot,
				ThemeFactory._cyl(_roller_radius, _roller_radius, inner_w + 0.12, 20),
				roller_mat,
				Vector3.ZERO,
				Vector3(0.0, 0.0, 90.0)
			)
			# Ribbed stripes on roller so spin is super readable
			for k in range(4):
				var ang := float(k) * (PI * 0.5)
				ThemeFactory._add_mesh(
					r_pivot,
					MeshKit.make_beveled_box(Vector3(inner_w + 0.06, 0.055, 0.055), 0.015),
					trim_mat,
					Vector3(0.0, sin(ang) * _roller_radius, cos(ang) * _roller_radius)
				)
			_rollers.append(r_pivot)

		# Animated glowing chevron strips sliding along local +Z
		_belt_span = maxf(1.2, d - _roller_radius * 2.0)
		var spacing := clampf(float(cfg.get("chevron_spacing", 1.35)), 0.75, 2.5)
		var count := maxi(3, int(floor(_belt_span / spacing)))
		var arm_len := clampf(inner_w * 0.44, 0.35, 1.35)
		var bar_mesh := MeshKit.make_beveled_box(Vector3(arm_len, 0.055, 0.14), 0.018)
		_chevrons.clear()
		for i in range(count):
			var chev := Node3D.new()
			chev.name = "Chevron_%d" % i
			# Two angled wings forming a crisp '>' pointing toward +Z
			ThemeFactory._add_mesh(
				chev,
				bar_mesh,
				chev_mat,
				Vector3(-arm_len * 0.34, hy + 0.015, -arm_len * 0.16),
				Vector3(0.0, -28.0, 0.0),
				Vector3.ONE,
				false
			)
			ThemeFactory._add_mesh(
				chev,
				bar_mesh,
				chev_mat,
				Vector3(arm_len * 0.34, hy + 0.015, -arm_len * 0.16),
				Vector3(0.0, 28.0, 0.0),
				Vector3.ONE,
				false
			)
			add_child(chev)
			_chevrons.append(chev)

		reset_platform()

	func _update_chevrons() -> void:
		var count := _chevrons.size()
		if count == 0:
			return
		var half_span := _belt_span * 0.5
		var step := _belt_span / float(count)
		for i in range(count):
			var chev := _chevrons[i]
			if not is_instance_valid(chev):
				continue
			var z_pos := -half_span + fposmod(float(i) * step + _scroll_offset, _belt_span)
			chev.position = Vector3(0.0, 0.0, z_pos)
			# Flip chevron orientation if belt_speed is negative
			chev.rotation.y = PI if _belt_speed < 0.0 else 0.0

	func reset_platform() -> void:
		_scroll_offset = 0.0
		var yaw := atan2(_belt_dir.x, _belt_dir.z)
		var xform := Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)), _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform
		for r in _rollers:
			if is_instance_valid(r):
				r.rotation = Vector3.ZERO
		_update_chevrons()

	func is_point_safe(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		var lp := to_local(world_pos) if is_inside_tree() else (world_pos - _origin)
		var half := _deck_size * 0.5
		if absf(lp.x) > half.x + 1.6 or absf(lp.z) > half.z + 1.6:
			return false
		var dy := lp.y - half.y
		return dy >= -3.5 and dy <= 14.0

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return

		# Spin rollers & scroll chevrons
		var spin_step := (_belt_speed / maxf(0.15, _roller_radius)) * delta
		for r in _rollers:
			if is_instance_valid(r):
				r.rotation.x = wrapf(r.rotation.x + spin_step, -PI, PI)
		_scroll_offset = fposmod(_scroll_offset + _belt_speed * delta, _belt_span)
		_update_chevrons()

		# Jolt-safe PhysicsServer3D rider translation (identical pattern to carry_rider)
		if not _is_climbing(_player):
			return
		var torso := _get_torso(_player)
		if torso == null or not torso.global_position.is_finite():
			return

		var lp := to_local(torso.global_position)
		var half := _deck_size * 0.5
		if absf(lp.x) > half.x + 0.72 or absf(lp.z) > half.z + 0.72:
			return
		var dy := lp.y - half.y
		if dy < -0.45 or dy > 2.35:
			return
		if torso.linear_velocity.y > 4.0:
			return

		var belt_vel := _belt_dir * _belt_speed
		if _player.has_method("set_platform_carry"):
			_player.call("set_platform_carry", belt_vel)

		var delta_pos := belt_vel * delta
		if not delta_pos.is_finite() or delta_pos.length_squared() < 1e-10:
			return

		var deck_top_y := global_position.y + half.y
		var bodies := _get_active_bodies(_player)
		for rb in bodies:
			rb.sleeping = false
			var cur_xf := rb.global_transform
			var next_pos := cur_xf.origin + delta_pos
			if rb == torso and next_pos.y < deck_top_y + 0.655:
				next_pos.y = deck_top_y + 0.655
			elif rb != torso and next_pos.y < deck_top_y + 0.28 and cur_xf.origin.y >= deck_top_y - 0.15:
				next_pos.y = deck_top_y + 0.28
			if next_pos.is_finite():
				var next_xf := Transform3D(cur_xf.basis, next_pos)
				PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, next_xf)
				rb.global_transform = next_xf


static func spawn_conveyor_strip(
	parent: Node3D,
	origin: Vector3,
	deck_size: Vector3,
	belt_dir: Vector3,
	belt_speed: float,
	theme: String = "san_francisco",
	cfg: Dictionary = {}
) -> Node3D:
	var node := ConveyorStripObstacle.new()
	node.name = str(cfg.get("name", "ConveyorStrip"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, deck_size, belt_dir, belt_speed, theme, cfg)
	return node


# ==============================================================================
# 3. PINBALL BUMPER (Squash-and-Stretch + Horizontal Ricochet, Tiny 4.0 m/s Hop)
# ==============================================================================

class PinballBumperObstacle extends ObstacleNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 1.35
	var _bounce_speed: float = 16.0
	var _theme: String = "tokyo"
	var _cooldown_duration: float = 0.35
	var _callout: String = "PING!"

	var _cooldown_timer: float = 0.0
	var _squash_timer: float = 0.0
	var _visual_pivot: Node3D = null
	var _ring_mat: StandardMaterial3D = null
	var _base_ring_col: Color = Color(1.0, 0.25, 0.72)

	func setup(
		origin: Vector3,
		radius: float,
		bounce_speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_radius = maxf(0.55, radius)
		_bounce_speed = maxf(5.0, bounce_speed)
		_theme = ThemeFactory._norm_theme(theme)
		_cooldown_duration = maxf(0.18, float(cfg.get("cooldown", 0.35)))
		_callout = str(cfg.get("callout", "PING!"))

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_base_ring_col = pal["glow"]
		var cap_mat := ThemeFactory._mat(pal["top"], 0.26, float(pal["metal"]))
		var base_mat := ThemeFactory._mat(pal["body"], 0.45, maxf(0.25, float(pal["metal"])))
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.24, 0.65)
		var spot_mat := ThemeFactory._mat(pal["accent"], 0.24, 0.15, 0.65)
		_ring_mat = _make_dynamic_mat(pal["glow"], 0.18, 0.15, pal["glow"], 1.35)

		# Solid bumper body
		var body := StaticBody3D.new()
		body.name = "BumperBody"
		body.collision_layer = 1
		body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.15
		pmat.bounce = 0.40
		body.physics_material_override = pmat
		add_child(body)

		var col := CollisionShape3D.new()
		col.name = "BumperCollider"
		var cyl := CylinderShape3D.new()
		cyl.radius = _radius * 0.94
		cyl.height = 1.45
		col.shape = cyl
		col.position = Vector3(0.0, 0.725, 0.0)
		body.add_child(col)

		# Animated squash-and-stretch visual pivot anchored at base
		_visual_pivot = Node3D.new()
		_visual_pivot.name = "BumperVisualPivot"
		add_child(_visual_pivot)

		var style: String = _theme_bumper_style(_theme)

		# Pedestal base
		ThemeFactory._add_mesh(
			_visual_pivot,
			ThemeFactory._cyl(_radius * 0.62, _radius * 0.78, 0.68, 22),
			base_mat,
			Vector3(0.0, 0.34, 0.0)
		)
		# Lower metallic collar
		ThemeFactory._add_mesh(
			_visual_pivot,
			MeshKit.make_torus(_radius * 0.76, 0.09, 24, 10),
			trim_mat,
			Vector3(0.0, 0.10, 0.0)
		)

		if style == "mushroom":
			# Elastic organic mushroom cap + glowing spots
			ThemeFactory._add_mesh(
				_visual_pivot,
				MeshKit.make_ornate_dome(_radius * 1.05, _radius * 0.68, 10, 26),
				cap_mat,
				Vector3(0.0, 0.62, 0.0)
			)
			for i in range(6):
				var ang := float(i) * (TAU / 6.0)
				ThemeFactory._add_mesh(
					_visual_pivot,
					ThemeFactory._sphere(_radius * 0.16, 12, 8),
					spot_mat,
					Vector3(cos(ang) * _radius * 0.62, 0.92, sin(ang) * _radius * 0.62),
					Vector3.ZERO,
					Vector3(1.0, 0.55, 1.0),
					false
				)
		elif style == "bell":
			# Ornate golden/monumental temple bell
			ThemeFactory._add_mesh(
				_visual_pivot,
				MeshKit.make_ornate_dome(_radius * 0.96, _radius * 0.85, 12, 28),
				trim_mat,
				Vector3(0.0, 0.55, 0.0)
			)
			ThemeFactory._add_mesh(
				_visual_pivot,
				ThemeFactory._sphere(_radius * 0.24, 16, 10),
				cap_mat,
				Vector3(0.0, 0.55 + _radius * 0.86, 0.0)
			)
		else:
			# High-energy arcade / sci-fi neon bumper crown
			ThemeFactory._add_mesh(
				_visual_pivot,
				ThemeFactory._cyl(_radius * 0.98, _radius * 0.88, 0.55, 26),
				cap_mat,
				Vector3(0.0, 0.88, 0.0)
			)
			ThemeFactory._add_mesh(
				_visual_pivot,
				MeshKit.make_ornate_dome(_radius * 0.92, _radius * 0.42, 8, 24),
				trim_mat,
				Vector3(0.0, 1.12, 0.0)
			)

		# Bright glowing elastic bumper ring trim around the widest waist
		ThemeFactory._add_mesh(
			_visual_pivot,
			MeshKit.make_torus(_radius * 1.02, clampf(_radius * 0.13, 0.10, 0.22), 28, 12),
			_ring_mat,
			Vector3(0.0, 0.72, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		reset_platform()

	func reset_platform() -> void:
		_cooldown_timer = 0.0
		_squash_timer = 0.0
		if is_inside_tree():
			global_position = _origin
		else:
			position = _origin
		if is_instance_valid(_visual_pivot):
			_visual_pivot.scale = Vector3.ONE
		if _ring_mat != null:
			_ring_mat.albedo_color = _base_ring_col
			_ring_mat.emission = _base_ring_col
			_ring_mat.emission_energy_multiplier = 1.35

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _cooldown_timer > 0.0:
			_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

		if _squash_timer > 0.0:
			_squash_timer = maxf(0.0, _squash_timer - delta)
			var progress := 1.0 - (_squash_timer / 0.36)
			if is_instance_valid(_visual_pivot):
				if progress < 0.25:
					var t := progress / 0.25
					_visual_pivot.scale = Vector3(
						lerpf(1.0, 1.34, t),
						lerpf(1.0, 0.62, t),
						lerpf(1.0, 1.34, t)
					)
				elif progress < 0.62:
					var t := (progress - 0.25) / 0.37
					_visual_pivot.scale = Vector3(
						lerpf(1.34, 0.86, t),
						lerpf(0.62, 1.24, t),
						lerpf(1.34, 0.86, t)
					)
				else:
					var t := (progress - 0.62) / 0.38
					_visual_pivot.scale = Vector3(
						lerpf(0.86, 1.0, t),
						lerpf(1.24, 1.0, t),
						lerpf(0.86, 1.0, t)
					)
			if _ring_mat != null:
				var boost := maxf(0.0, 1.0 - progress * 1.4)
				_ring_mat.emission_energy_multiplier = 1.35 + boost * 3.2
				_ring_mat.albedo_color = _base_ring_col.lerp(Color.WHITE, boost * 0.55)
		elif is_instance_valid(_visual_pivot) and _visual_pivot.scale != Vector3.ONE:
			_visual_pivot.scale = Vector3.ONE
			if _ring_mat != null:
				_ring_mat.albedo_color = _base_ring_col
				_ring_mat.emission_energy_multiplier = 1.35

		if _cooldown_timer > 0.0 or not _is_climbing(_player):
			return
		var torso := _get_torso(_player)
		if torso == null or not torso.global_position.is_finite():
			return

		var tp := torso.global_position
		var delta_xz := Vector2(tp.x - _origin.x, tp.z - _origin.z)
		var dist_xz := delta_xz.length()
		var dy := tp.y - _origin.y
		if dist_xz <= _radius + 0.55 and dy >= -0.4 and dy <= 2.2:
			_cooldown_timer = _cooldown_duration
			_squash_timer = 0.36
			var out_dir := Vector3(delta_xz.x, 0.0, delta_xz.y)
			if out_dir.length_squared() < 1e-4:
				var lv := Vector3(-torso.linear_velocity.x, 0.0, -torso.linear_velocity.z)
				out_dir = lv if lv.length_squared() > 0.04 else Vector3.FORWARD
			out_dir = out_dir.normalized()

			# Horizontal ricochet + tiny 4.0 m/s hop (NEVER a giant sky-launcher)
			var ricochet_vel := out_dir * _bounce_speed + Vector3(0.0, 4.0, 0.0)
			for rb in _get_active_bodies(_player):
				rb.sleeping = false
				if ricochet_vel.is_finite():
					rb.linear_velocity = ricochet_vel
			if _player.has_method("trigger_trick_callout") and not _callout.is_empty():
				_player.trigger_trick_callout(_callout, 1.0)
			if _player.has_method("trigger_impact_crunch"):
				_player.trigger_impact_crunch(_origin + Vector3(0.0, 0.8, 0.0), 0.72)
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_spring_boing"):
				am.play_spring_boing()


static func spawn_pinball_bumper(
	parent: Node3D,
	origin: Vector3,
	radius: float,
	bounce_speed: float,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := PinballBumperObstacle.new()
	node.name = str(cfg.get("name", "PinballBumper"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, radius, bounce_speed, theme, cfg)
	return node


# ==============================================================================
# 4. PULSING GATE (Twin Emitter Pylons + 3 Synced Laser/Flame/Rune Energy Bars)
# ==============================================================================

class PulsingGateObstacle extends ObstacleNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _gate_width: float = 5.0
	var _gate_height: float = 3.4
	var _yaw_deg: float = 0.0
	var _theme: String = "tokyo"

	var _on_duration: float = 1.8
	var _off_duration: float = 2.0
	var _warn_duration: float = 0.5
	var _phase: float = 0.0
	var _knock_speed: float = 14.5
	var _hit_cooldown_duration: float = 1.0

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _gate_on: bool = false

	var _barrier_body: AnimatableBody3D = null
	var _barrier_col: CollisionShape3D = null
	var _beams_root: Node3D = null
	var _beam_core_mat: StandardMaterial3D = null
	var _beam_aura_mat: StandardMaterial3D = null
	var _nozzle_mat: StandardMaterial3D = null
	var _beam_color: Color = Color(1.0, 0.2, 0.65)

	func setup(
		origin: Vector3,
		gate_width: float,
		gate_height: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_gate_width = maxf(1.8, gate_width)
		_gate_height = maxf(1.8, gate_height)
		_yaw_deg = yaw_deg if is_finite(yaw_deg) else 0.0
		_theme = ThemeFactory._norm_theme(theme)

		_on_duration = maxf(0.4, float(cfg.get("on_duration", 1.8)))
		_off_duration = maxf(0.65, float(cfg.get("off_duration", 2.0)))
		_warn_duration = clampf(float(cfg.get("warn_duration", 0.5)), 0.2, _off_duration * 0.65)
		_phase = float(cfg.get("phase", 0.0))
		_knock_speed = maxf(5.0, float(cfg.get("knock_speed", 14.5)))
		_hit_cooldown_duration = maxf(0.25, float(cfg.get("hit_cooldown", 1.0)))

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_beam_color = _theme_gate_beam_color(_theme, pal)
		var pylon_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), maxf(0.25, float(pal["metal"])))
		var base_mat := ThemeFactory._mat(pal["under"], 0.55, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.26, 0.65)

		_beam_core_mat = _make_dynamic_mat(Color.WHITE.lerp(_beam_color, 0.35), 0.15, 0.0, _beam_color, 3.2)
		_beam_aura_mat = _make_dynamic_mat(_beam_color, 0.20, 0.0, _beam_color, 1.8, 0.34)
		_nozzle_mat = _make_dynamic_mat(_beam_color, 0.25, 0.30, _beam_color, 0.35)

		var hx := _gate_width * 0.5
		var bar_heights: Array[float] = [_gate_height * 0.24, _gate_height * 0.54, _gate_height * 0.84]

		# Twin high-poly emitter pylons
		for sx in [-1.0, 1.0]:
			var pylon := StaticBody3D.new()
			pylon.name = "EmitterPylon_%s" % ("R" if sx > 0.0 else "L")
			pylon.position = Vector3(sx * hx, 0.0, 0.0)
			pylon.collision_layer = 1
			pylon.collision_mask = 0
			add_child(pylon)

			var pcol := CollisionShape3D.new()
			var pcyl := CylinderShape3D.new()
			pcyl.radius = 0.42
			pcyl.height = _gate_height + 0.4
			pcol.shape = pcyl
			pcol.position = Vector3(0.0, (_gate_height + 0.4) * 0.5, 0.0)
			pylon.add_child(pcol)

			# Pedestal base
			ThemeFactory._add_mesh(
				pylon,
				MeshKit.make_beveled_box(Vector3(1.08, 0.42, 1.08), 0.09),
				base_mat,
				Vector3(0.0, 0.21, 0.0)
			)
			# Fluted high-poly column shaft
			ThemeFactory._add_mesh(
				pylon,
				MeshKit.make_fluted_column(0.36, _gate_height, 10, 24),
				pylon_mat,
				Vector3(0.0, _gate_height * 0.5 + 0.12, 0.0)
			)
			# Ornate cap & finial
			ThemeFactory._add_mesh(
				pylon,
				MeshKit.make_ornate_dome(0.46, 0.42, 8, 20),
				trim_mat,
				Vector3(0.0, _gate_height + 0.10, 0.0)
			)
			ThemeFactory._add_mesh(
				pylon,
				MeshKit.make_torus(0.42, 0.07, 20, 10),
				trim_mat,
				Vector3(0.0, _gate_height * 0.96, 0.0)
			)
			# 3 inward-facing emitter nozzles
			for by in bar_heights:
				ThemeFactory._add_mesh(
					pylon,
					ThemeFactory._cyl(0.13, 0.18, 0.34, 14),
					_nozzle_mat,
					Vector3(-sx * 0.36, by, 0.0),
					Vector3(0.0, 0.0, 90.0),
					Vector3.ONE,
					false
				)

		# Solid barrier collider (enabled only while ON)
		_barrier_body = AnimatableBody3D.new()
		_barrier_body.name = "GateBarrierBody"
		_barrier_body.sync_to_physics = false
		_barrier_body.collision_layer = 0
		_barrier_body.collision_mask = 0
		add_child(_barrier_body)

		_barrier_col = CollisionShape3D.new()
		_barrier_col.name = "GateBarrierCollider"
		var bbox := BoxShape3D.new()
		bbox.size = Vector3(maxf(0.4, _gate_width - 0.65), _gate_height, 0.32)
		_barrier_col.shape = bbox
		_barrier_col.position = Vector3(0.0, _gate_height * 0.5, 0.0)
		_barrier_col.disabled = true
		_barrier_body.add_child(_barrier_col)

		# 3 glowing energy / flame / Bifrost-rune bars
		_beams_root = Node3D.new()
		_beams_root.name = "GateEnergyBars"
		add_child(_beams_root)
		var span := maxf(0.5, _gate_width - 0.64)
		for by in bar_heights:
			ThemeFactory._add_mesh(
				_beams_root,
				ThemeFactory._cyl(0.095, 0.095, span, 16),
				_beam_core_mat,
				Vector3(0.0, by, 0.0),
				Vector3(0.0, 0.0, 90.0),
				Vector3.ONE,
				false
			)
			ThemeFactory._add_mesh(
				_beams_root,
				ThemeFactory._cyl(0.21, 0.21, span, 16),
				_beam_aura_mat,
				Vector3(0.0, by, 0.0),
				Vector3(0.0, 0.0, 90.0),
				Vector3.ONE,
				false
			)

		reset_platform()

	func _apply_gate_visuals(is_on: bool, is_warn: bool, t: float) -> void:
		_gate_on = is_on
		if is_instance_valid(_barrier_body):
			_barrier_body.collision_layer = 1 if is_on else 0
		if is_instance_valid(_barrier_col):
			_barrier_col.disabled = not is_on

		if is_on:
			if is_instance_valid(_beams_root):
				_beams_root.visible = true
				var shimmer := 1.0 + 0.14 * sin(t * 28.0)
				_beams_root.scale = Vector3(1.0, shimmer, shimmer)
			if _beam_core_mat != null:
				_beam_core_mat.emission_energy_multiplier = 3.4
			if _beam_aura_mat != null:
				_beam_aura_mat.albedo_color.a = 0.36
				_beam_aura_mat.emission_energy_multiplier = 2.0
			if _nozzle_mat != null:
				_nozzle_mat.emission_energy_multiplier = 2.8
		elif is_warn:
			var flicker := sin(t * 42.0) >= -0.15
			if is_instance_valid(_beams_root):
				_beams_root.visible = flicker
				_beams_root.scale = Vector3(1.0, 0.32, 0.32)
			if _beam_core_mat != null:
				_beam_core_mat.emission_energy_multiplier = 2.2
			if _beam_aura_mat != null:
				_beam_aura_mat.albedo_color.a = 0.18
				_beam_aura_mat.emission_energy_multiplier = 1.2
			if _nozzle_mat != null:
				_nozzle_mat.emission_energy_multiplier = 2.5 if flicker else 0.7
		else:
			if is_instance_valid(_beams_root):
				_beams_root.visible = false
				_beams_root.scale = Vector3.ONE
			if _nozzle_mat != null:
				_nozzle_mat.emission_energy_multiplier = 0.25

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		var xform := Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(_yaw_deg), 0.0)), _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform
		_apply_gate_visuals(false, false, 0.0)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var period := _off_duration + _on_duration
		var lt := fposmod(_time + _phase, period)
		var is_on := lt >= _off_duration
		var is_warn := (not is_on) and (lt >= _off_duration - _warn_duration)
		_apply_gate_visuals(is_on, is_warn, _time)

		if is_on and _hit_cooldown <= 0.0 and _is_climbing(_player):
			var torso := _get_torso(_player)
			if torso != null and torso.global_position.is_finite():
				var lp := to_local(torso.global_position)
				if (
					absf(lp.x) <= _gate_width * 0.5 + 0.35
					and lp.y >= -0.25
					and lp.y <= _gate_height + 0.55
					and absf(lp.z) <= 0.78
				):
					_hit_cooldown = _hit_cooldown_duration
					var push_sign := 1.0 if lp.z >= 0.0 else -1.0
					var world_push := (global_transform.basis * Vector3(0.0, 0.0, push_sign)).normalized()
					var knock_dir := (world_push + Vector3(0.0, 0.30, 0.0)).normalized()
					var knock_vel := knock_dir * _knock_speed
					for rb in _get_active_bodies(_player):
						rb.sleeping = false
						if knock_vel.is_finite():
							rb.linear_velocity = rb.linear_velocity * 0.2 + knock_vel
					if _player.has_method("take_hazard_damage"):
						_player.take_hazard_damage("moving_obstacle")
					if _player.has_method("trigger_impact_crunch"):
						_player.trigger_impact_crunch(torso.global_position, 0.82)
					var am := get_node_or_null("/root/AudioManager")
					if am != null and am.has_method("play_patrol_bonk"):
						am.play_patrol_bonk()


static func spawn_pulsing_gate(
	parent: Node3D,
	origin: Vector3,
	gate_width: float,
	gate_height: float,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := PulsingGateObstacle.new()
	node.name = str(cfg.get("name", "PulsingGate"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, gate_width, gate_height, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 5. TIPPING BRIDGE (Hinged Drawbridge / Cracking Slab, Tips 72 deg -> Rises Back)
# ==============================================================================

class TippingBridgeObstacle extends ObstacleNodeBase:
	enum State { IDLE, SHUDDERING, TIPPING, TIPPED_WAIT, RISING }

	var _origin: Vector3 = Vector3.ZERO
	var _deck_size: Vector3 = Vector3(3.6, 0.48, 5.5)
	var _yaw_deg: float = 0.0
	var _theme: String = "snowy"
	var _hinge_sign: float = 1.0

	var _trigger_delay: float = 0.75
	var _tip_duration: float = 0.45
	var _wait_duration: float = 3.2
	var _rise_duration: float = 1.1
	var _tip_angle_deg: float = 72.0

	var _state: int = State.IDLE
	var _timer: float = 0.0
	var _current_angle_rad: float = 0.0

	var _hinge_pivot: Node3D = null
	var _body: AnimatableBody3D = null
	var _warn_strip_mat: StandardMaterial3D = null
	var _idle_strip_col: Color = Color(0.5, 0.9, 1.0)

	func setup(
		origin: Vector3,
		deck_size: Vector3,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_deck_size = Vector3(
			maxf(1.2, deck_size.x),
			maxf(0.25, deck_size.y),
			maxf(1.8, deck_size.z)
		)
		_yaw_deg = yaw_deg if is_finite(yaw_deg) else 0.0
		_theme = ThemeFactory._norm_theme(theme)
		_hinge_sign = -1.0 if float(cfg.get("hinge_side", 1.0)) < 0.0 else 1.0

		_trigger_delay = maxf(0.2, float(cfg.get("trigger_delay", 0.75)))
		_tip_duration = maxf(0.18, float(cfg.get("tip_duration", 0.45)))
		_wait_duration = maxf(0.6, float(cfg.get("wait_duration", 3.2)))
		_rise_duration = maxf(0.35, float(cfg.get("rise_duration", 1.1)))
		_tip_angle_deg = clampf(float(cfg.get("tip_angle_deg", 72.0)), 36.0, 88.0)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_idle_strip_col = pal["glow"]
		var hinge_mat := ThemeFactory._mat(pal["under"], 0.35, 0.72)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.65)
		_warn_strip_mat = _make_dynamic_mat(pal["glow"], 0.22, 0.15, pal["glow"], 0.55)

		var hx := _deck_size.x * 0.5
		var hy := _deck_size.y * 0.5
		var hz := _deck_size.z * 0.5
		var hinge_z := _hinge_sign * hz

		# Fixed hinge brackets & axle pin at the anchored edge
		var bracket_root := Node3D.new()
		bracket_root.name = "HingeBrackets"
		bracket_root.position = Vector3(0.0, 0.0, hinge_z)
		add_child(bracket_root)

		ThemeFactory._add_mesh(
			bracket_root,
			ThemeFactory._cyl(0.14, 0.14, _deck_size.x + 0.52, 18),
			trim_mat,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				bracket_root,
				MeshKit.make_beveled_box(Vector3(0.34, _deck_size.y + 0.28, 0.56), 0.06),
				hinge_mat,
				Vector3(sx * (hx + 0.16), -0.02, 0.0)
			)
			ThemeFactory._add_mesh(
				bracket_root,
				ThemeFactory._sphere(0.16, 12, 8),
				trim_mat,
				Vector3(sx * (hx + 0.34), 0.0, 0.0)
			)

		# Hinge pivot + Jolt-safe AnimatableBody3D deck (sync_to_physics = false)
		_hinge_pivot = Node3D.new()
		_hinge_pivot.name = "TippingHingePivot"
		_hinge_pivot.position = Vector3(0.0, 0.0, hinge_z)
		add_child(_hinge_pivot)

		_body = _make_deck_body(_deck_size, 0.0, 0.02)
		_body.name = "TippingBridgeDeck"
		_body.position = Vector3(0.0, 0.0, -hinge_z)
		_hinge_pivot.add_child(_body)

		var deck_vis := ThemeFactory.make_deck_visual(_theme, _deck_size)
		_body.add_child(deck_vis)

		# Warning seam strips along the free tipping edge
		ThemeFactory._add_mesh(
			_body,
			MeshKit.make_beveled_box(Vector3(_deck_size.x * 0.88, 0.09, 0.16), 0.03),
			_warn_strip_mat,
			Vector3(0.0, hy + 0.02, -hinge_z * 0.92),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		reset_platform()

	func _set_angle(angle_rad: float) -> void:
		_current_angle_rad = angle_rad
		if is_instance_valid(_hinge_pivot):
			_hinge_pivot.rotation = Vector3(angle_rad, 0.0, 0.0)

	func _set_warn_visual(active: bool, pulse_t: float) -> void:
		if _warn_strip_mat == null:
			return
		if active:
			var flash := 0.5 + 0.5 * sin(pulse_t * 28.0)
			var col := Color(1.0, 0.55, 0.10).lerp(Color(1.0, 0.15, 0.08), flash)
			_warn_strip_mat.albedo_color = col
			_warn_strip_mat.emission = col
			_warn_strip_mat.emission_energy_multiplier = lerpf(1.6, 3.6, flash)
		else:
			_warn_strip_mat.albedo_color = _idle_strip_col
			_warn_strip_mat.emission = _idle_strip_col
			_warn_strip_mat.emission_energy_multiplier = 0.55

	func reset_platform() -> void:
		_state = State.IDLE
		_timer = 0.0
		var xform := Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(_yaw_deg), 0.0)), _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform
		_set_angle(0.0)
		_set_warn_visual(false, 0.0)

	func is_point_safe(world_pos: Vector3) -> bool:
		if absf(rad_to_deg(_current_angle_rad)) > 35.0:
			return false
		if not world_pos.is_finite():
			return false
		var lp := to_local(world_pos) if is_inside_tree() else (world_pos - _origin)
		var half := _deck_size * 0.5
		if absf(lp.x) > half.x + 1.6 or absf(lp.z) > half.z + 1.6:
			return false
		var dy := lp.y - half.y
		return dy >= -3.5 and dy <= 14.0

	func _is_player_on_bridge() -> bool:
		if not _is_climbing(_player):
			return false
		var torso := _get_torso(_player)
		if torso == null or not torso.global_position.is_finite():
			return false
		var lp := to_local(torso.global_position)
		var half := _deck_size * 0.5
		var dy := lp.y - half.y
		return (
			absf(lp.x) <= half.x + 0.55
			and absf(lp.z) <= half.z + 0.55
			and dy >= -0.45
			and dy <= 2.15
			and torso.linear_velocity.y <= 3.5
		)

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta) or not is_instance_valid(_hinge_pivot):
			return

		var target_rad := -_hinge_sign * deg_to_rad(_tip_angle_deg)

		match _state:
			State.IDLE:
				if _is_player_on_bridge():
					_state = State.SHUDDERING
					_timer = 0.0
					var am := get_node_or_null("/root/AudioManager")
					if am != null and am.has_method("play_crumble"):
						am.play_crumble(false)

			State.SHUDDERING:
				_timer += delta
				var u := clampf(_timer / _trigger_delay, 0.0, 1.0)
				var shudder_rad := deg_to_rad(1.4 + 1.8 * u) * sin(_timer * 46.0)
				_set_angle(shudder_rad)
				_set_warn_visual(true, _timer)
				if _timer >= _trigger_delay:
					_state = State.TIPPING
					_timer = 0.0
					var am := get_node_or_null("/root/AudioManager")
					if am != null and am.has_method("play_crumble"):
						am.play_crumble(true)

			State.TIPPING:
				_timer += delta
				var u := clampf(_timer / _tip_duration, 0.0, 1.0)
				var eased := u * u
				_set_angle(lerpf(0.0, target_rad, eased))
				_set_warn_visual(true, _timer)
				if u >= 1.0:
					_state = State.TIPPED_WAIT
					_timer = 0.0

			State.TIPPED_WAIT:
				_timer += delta
				_set_angle(target_rad)
				_set_warn_visual(false, 0.0)
				if _timer >= _wait_duration:
					_state = State.RISING
					_timer = 0.0

			State.RISING:
				_timer += delta
				var u := clampf(_timer / _rise_duration, 0.0, 1.0)
				var eased := u * u * (3.0 - 2.0 * u)
				_set_angle(lerpf(target_rad, 0.0, eased))
				if u >= 1.0:
					_state = State.IDLE
					_timer = 0.0
					_set_angle(0.0)


static func spawn_tipping_bridge(
	parent: Node3D,
	origin: Vector3,
	deck_size: Vector3,
	yaw_deg: float = 0.0,
	theme: String = "snowy",
	cfg: Dictionary = {}
) -> Node3D:
	var node := TippingBridgeObstacle.new()
	node.name = str(cfg.get("name", "TippingBridge"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, deck_size, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 6. YOUNG CLIMB WALL (Vertical Vine-Lattice / Cliff-Ivy / Trellis Panel)
# ==============================================================================

class YoungClimbWallObstacle extends ObstacleNodeBase:
	var _origin: Vector3 = Vector3.ZERO
	var _wall_width: float = 4.5
	var _wall_height: float = 8.0
	var _wall_normal: Vector3 = Vector3.BACK
	var _theme: String = "beanstalk"

	func setup(
		origin: Vector3,
		wall_width: float,
		wall_height: float,
		wall_normal: Vector3,
		theme: String,
		_cfg: Dictionary
	) -> void:
		_origin = origin
		_wall_width = maxf(1.5, wall_width)
		_wall_height = maxf(2.0, wall_height)
		_wall_normal = (
			wall_normal.normalized()
			if (wall_normal.is_finite() and wall_normal.length_squared() > 1e-6)
			else Vector3.BACK
		)
		_theme = ThemeFactory._norm_theme(theme)

		if not is_in_group("young_climb_walls"):
			add_to_group("young_climb_walls")

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var frame_mat := ThemeFactory._mat(pal["under"], float(pal["rough"]), float(pal["metal"]))
		var lattice_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]) * 0.85, float(pal["metal"]) * 0.7)
		var grip_mat := ThemeFactory._mat(pal["accent"], 0.34, 0.12, 0.35)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.22, 0.10, 1.05)

		# Recessed backing collider so player clings cleanly against the wall face (z = 0)
		var backing := StaticBody3D.new()
		backing.name = "ClimbWallBacking"
		backing.collision_layer = 1
		backing.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.65
		pmat.bounce = 0.0
		backing.physics_material_override = pmat
		add_child(backing)

		var col := CollisionShape3D.new()
		col.name = "ClimbWallCollider"
		var box := BoxShape3D.new()
		box.size = Vector3(_wall_width, _wall_height, 0.36)
		col.shape = box
		col.position = Vector3(0.0, 0.0, -0.20)
		backing.add_child(col)

		var hw := _wall_width * 0.5
		var hh := _wall_height * 0.5
		var rail_t := 0.22

		# Beveled outer trellis frame (left, right, top, bottom)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(rail_t, _wall_height + rail_t, 0.28), 0.05),
			frame_mat,
			Vector3(-hw, 0.0, -0.06)
		)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(rail_t, _wall_height + rail_t, 0.28), 0.05),
			frame_mat,
			Vector3(hw, 0.0, -0.06)
		)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(_wall_width + rail_t, rail_t, 0.28), 0.05),
			frame_mat,
			Vector3(0.0, hh, -0.06)
		)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(_wall_width + rail_t, rail_t, 0.28), 0.05),
			frame_mat,
			Vector3(0.0, -hh, -0.06)
		)

		# Glowing climbable edge signifiers along the outer vertical rails
		for sx in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				self,
				MeshKit.make_beveled_box(Vector3(0.075, _wall_height * 0.94, 0.075), 0.02),
				glow_mat,
				Vector3(sx * (hw + 0.04), 0.0, 0.08),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

		# Horizontal climbable lattice rungs
		var rung_rows := maxi(3, int(round(_wall_height / 0.85)))
		var rung_mesh := ThemeFactory._cyl(0.065, 0.065, _wall_width - 0.12, 12)
		for r in range(rung_rows):
			var v := (float(r) + 0.5) / float(rung_rows)
			var y := lerpf(-hh + 0.35, hh - 0.35, v)
			ThemeFactory._add_mesh(
				self,
				rung_mesh,
				lattice_mat,
				Vector3(0.0, y, 0.02),
				Vector3(0.0, 0.0, 90.0)
			)

		# Vertical vine / trellis struts
		var strut_cols := maxi(2, int(round(_wall_width / 0.95)))
		var strut_mesh := ThemeFactory._cyl(0.06, 0.06, _wall_height - 0.12, 12)
		for c in range(strut_cols):
			var u := (float(c) + 0.5) / float(strut_cols)
			var x := lerpf(-hw + 0.38, hw - 0.38, u)
			ThemeFactory._add_mesh(
				self,
				strut_mesh,
				lattice_mat,
				Vector3(x, 0.0, -0.01)
			)

		# Sculpted ivy/handhold clusters at lattice intersections
		var is_organic := _theme in ["beanstalk", "knoll", "volcano", "snowy"]
		for r in range(rung_rows):
			var v := (float(r) + 0.5) / float(rung_rows)
			var y := lerpf(-hh + 0.35, hh - 0.35, v)
			for c in range(strut_cols):
				if (r + c) % 2 != 0:
					continue
				var u := (float(c) + 0.5) / float(strut_cols)
				var x := lerpf(-hw + 0.38, hw - 0.38, u)
				if is_organic:
					ThemeFactory._add_mesh(
						self,
						MeshKit.make_sculpted_rock(0.17, (r * 7 + c * 13) % 9 + 1, Vector3(1.25, 0.85, 0.65), 10, 8),
						grip_mat,
						Vector3(x, y, 0.08)
					)
				else:
					ThemeFactory._add_mesh(
						self,
						MeshKit.make_beveled_box(Vector3(0.32, 0.16, 0.16), 0.04),
						grip_mat,
						Vector3(x, y, 0.08)
					)

		reset_platform()

	func _to_wall_local(world_pos: Vector3) -> Vector3:
		if is_inside_tree():
			return to_local(world_pos)
		var xform := Transform3D(_basis_from_forward_z(_wall_normal), _origin)
		return xform.affine_inverse() * world_pos

	func reset_platform() -> void:
		var xform := Transform3D(_basis_from_forward_z(_wall_normal), _origin)
		if is_inside_tree():
			global_transform = xform
		else:
			transform = xform

	func get_wall_normal() -> Vector3:
		return _wall_normal

	func is_point_on_climb_wall(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		var lp := _to_wall_local(world_pos)
		return (
			absf(lp.x) <= _wall_width * 0.5 + 0.55
			and absf(lp.y) <= _wall_height * 0.5 + 0.55
			and lp.z >= -0.45
			and lp.z <= 1.35
		)

	func is_point_safe(world_pos: Vector3) -> bool:
		if not world_pos.is_finite():
			return false
		var lp := _to_wall_local(world_pos)
		return (
			absf(lp.x) <= _wall_width * 0.5 + 1.4
			and absf(lp.y) <= _wall_height * 0.5 + 1.4
			and lp.z >= -0.8
			and lp.z <= 2.4
		)


static func spawn_young_climb_wall(
	parent: Node3D,
	origin: Vector3,
	wall_width: float,
	wall_height: float,
	wall_normal: Vector3,
	theme: String = "beanstalk",
	cfg: Dictionary = {}
) -> Node3D:
	var node := YoungClimbWallObstacle.new()
	node.name = str(cfg.get("name", "YoungClimbWall"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, wall_width, wall_height, wall_normal, theme, cfg)
	return node
