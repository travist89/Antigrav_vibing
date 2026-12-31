extends RefCounted

## Obstacle Expansion E (Obstacles #17-#22, Godot 4.6.1-stable, Forward+, Jolt-Safe).
## Provides 6 high-poly themed dynamic comedy-physics obstacles:
##   17. spawn_boxing_glove_wall - Grounded wall housing with staggered spring-loaded boxing gloves
##   18. spawn_hamster_wheel     - Giant hollow 12-sided spinning barrel with 4 interior hurdle ribs
##   19. spawn_pop_up_pillars    - Checkerboard grid of alternating erupting/retracting columns
##   20. spawn_repulsor_pillar   - Arcane/tech pylon firing expanding radial shockwave rings
##   21. spawn_sway_bridge       - Twin-anchor catenary rope bridge with swaying, weight-dipping planks
##   22. spawn_steamroller_ramp  - Wide sculpted drum rolling & spinning back-and-forth along a ramp
##
## Every spawned obstacle Node3D extends ExpansionObstacleBase (ObstacleNodeBase) and supports:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool

const PartA = preload("res://scenes/levels/obstacle_expansion_a.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# 17. SPRING-LOADED BOXING GLOVE WALL
# ==============================================================================

class BoxingGloveWallObstacle extends PartA.ExpansionObstacleBase:
	const TELEGRAPH_DUR: float = 0.45
	const PUNCH_DUR: float = 0.16
	const HOLD_DUR: float = 0.22
	const RETRACT_DUR: float = 0.55

	var _origin: Vector3 = Vector3.ZERO
	var _push_dir: Vector3 = Vector3(-1, 0, 0)
	var _glove_count: int = 3
	var _spacing: float = 3.4
	var _punch_reach: float = 3.8
	var _idle_dur: float = 1.35
	var _wave_stagger: float = 0.42
	var _punch_force: float = 19.5
	var _punch_up: float = 7.2
	var _hit_cooldown_dur: float = 0.75
	var _theme: String = "san_francisco"

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _gloves: Array[Dictionary] = []
	var _wall_half_x: float = 5.0
	var _glove_y_local: float = 1.45

	func setup(
		origin: Vector3,
		push_dir: Vector3,
		glove_count: int,
		spacing: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		var flat_dir := Vector3(push_dir.x, 0.0, push_dir.z)
		if flat_dir.length_squared() < 1e-5:
			flat_dir = Vector3(-1.0, 0.0, 0.0)
		_push_dir = flat_dir.normalized()

		_glove_count = clampi(glove_count, 1, 8)
		_spacing = maxf(2.2, spacing)
		_punch_reach = clampf(float(cfg.get("punch_reach", 3.8)), 1.8, 7.0)
		_idle_dur = maxf(0.45, float(cfg.get("idle_dur", 1.35)))
		_wave_stagger = maxf(0.0, float(cfg.get("wave_stagger", 0.42)))
		_punch_force = maxf(8.0, float(cfg.get("punch_force", 19.5)))
		_punch_up = maxf(2.5, float(cfg.get("punch_up", 7.2)))
		_hit_cooldown_dur = maxf(0.30, float(cfg.get("hit_cooldown", 0.75)))
		_glove_y_local = maxf(0.95, float(cfg.get("glove_height", 1.45)))
		_theme = ThemeFactory._norm_theme(theme)

		global_transform = Transform3D(_orthonormal_basis_from_z(_push_dir), _origin)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var wall_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.28)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.30, 0.62)
		var spring_mat := ThemeFactory._mat(Color(0.76, 0.80, 0.85), 0.26, 0.82)
		var cuff_mat := ThemeFactory._mat(Color(0.96, 0.94, 0.90), 0.45, 0.08)
		var lace_mat := ThemeFactory._mat(pal["accent"], 0.35, 0.15)

		var wall_width := maxf(3.6, float(_glove_count) * _spacing + 1.4)
		_wall_half_x = wall_width * 0.5
		var wall_height := _glove_y_local + 1.75
		var wall_depth := 1.45

		# Grounded static wall housing
		var housing := StaticBody3D.new()
		housing.name = "BoxingWallHousing"
		housing.collision_layer = 1
		housing.collision_mask = 0
		add_child(housing)

		var wall_col := CollisionShape3D.new()
		var wall_box := BoxShape3D.new()
		wall_box.size = Vector3(wall_width, wall_height, wall_depth)
		wall_col.shape = wall_box
		wall_col.position = Vector3(0.0, wall_height * 0.5, -wall_depth * 0.5)
		housing.add_child(wall_col)

		# Main wall body + deep foundation plinth so it never floats on slopes
		ThemeFactory._add_mesh(
			housing,
			MeshKit.make_beveled_box(Vector3(wall_width, wall_height, wall_depth), 0.14),
			wall_mat,
			Vector3(0.0, wall_height * 0.5, -wall_depth * 0.5)
		)
		ThemeFactory._add_mesh(
			housing,
			MeshKit.make_beveled_box(Vector3(wall_width + 0.4, 1.8, wall_depth + 0.4), 0.12),
			under_mat,
			Vector3(0.0, -0.75, -wall_depth * 0.5)
		)
		# Top cornice & side pilasters
		ThemeFactory._add_mesh(
			housing,
			MeshKit.make_beveled_box(Vector3(wall_width + 0.35, 0.28, wall_depth + 0.28), 0.08),
			trim_mat,
			Vector3(0.0, wall_height + 0.10, -wall_depth * 0.5)
		)
		for side in [-1.0, 1.0]:
			ThemeFactory._add_mesh(
				housing,
				MeshKit.make_beveled_box(Vector3(0.42, wall_height + 0.25, wall_depth + 0.18), 0.09),
				trim_mat,
				Vector3(side * (_wall_half_x - 0.12), wall_height * 0.5, -wall_depth * 0.5)
			)

		# Build each staggered boxing glove bay
		var glove_base_col := Color(0.88, 0.12, 0.14)
		if _theme == "tokyo":
			glove_base_col = Color(0.95, 0.14, 0.54)
		elif _theme == "olympus" or _theme == "valhalla":
			glove_base_col = Color(0.92, 0.68, 0.16)
		elif _theme == "internet":
			glove_base_col = Color(0.16, 0.72, 0.98)

		for i in range(_glove_count):
			var lx := (float(i) - float(_glove_count - 1) * 0.5) * _spacing

			# Port bezel ring on wall face
			var port_ring := MeshKit.make_torus(0.76, 0.13, 24, 12)
			ThemeFactory._add_mesh(
				housing,
				port_ring,
				trim_mat,
				Vector3(lx, _glove_y_local, 0.04),
				Vector3(90.0, 0.0, 0.0)
			)

			# Telegraph lamp above each port
			var lamp_mat := _make_dynamic_mat(Color(0.28, 0.30, 0.34), 0.22, 0.15, pal["glow"], 0.2)
			ThemeFactory._add_mesh(
				housing,
				ThemeFactory._sphere(0.20, 14, 10),
				lamp_mat,
				Vector3(lx, _glove_y_local + 1.05, 0.08),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

			# Accordion spring assembly anchored at port face (scales along Z)
			var spring_root := Node3D.new()
			spring_root.name = "AccordionSpring_%d" % i
			spring_root.position = Vector3(lx, _glove_y_local, 0.02)
			add_child(spring_root)

			var coil_count := 7
			for c in range(coil_count):
				var frac := (float(c) + 0.5) / float(coil_count)
				ThemeFactory._add_mesh(
					spring_root,
					MeshKit.make_torus(0.32, 0.055, 16, 8),
					spring_mat,
					Vector3(0.0, 0.0, frac),
					Vector3(90.0, 0.0, 0.0),
					Vector3.ONE,
					false
				)
			# Scissor cross-bars inside coil for unmistakable cartoon spring silhouette
			for s_idx in range(3):
				var z_mid := (float(s_idx) + 0.5) / 3.0
				for diag in [-1.0, 1.0]:
					ThemeFactory._add_mesh(
						spring_root,
						MeshKit.make_beveled_box(Vector3(0.06, 0.42, 0.36), 0.015),
						trim_mat,
						Vector3(diag * 0.10, 0.0, z_mid),
						Vector3(diag * 34.0, 0.0, 0.0),
						Vector3.ONE,
						false
					)

			# Giant glossy cartoon boxing glove (AnimatableBody3D, Jolt-safe)
			var glove_body := AnimatableBody3D.new()
			glove_body.name = "BoxingGlove_%d" % i
			glove_body.sync_to_physics = false
			glove_body.collision_layer = 1
			glove_body.collision_mask = 0
			glove_body.position = Vector3(lx, _glove_y_local, 0.55)
			add_child(glove_body)

			var g_col := CollisionShape3D.new()
			var g_shape := SphereShape3D.new()
			g_shape.radius = 0.72
			g_col.shape = g_shape
			g_col.position = Vector3(0.0, 0.0, 0.32)
			glove_body.add_child(g_col)

			var glove_visual := Node3D.new()
			glove_visual.name = "GloveVisual"
			glove_body.add_child(glove_visual)

			var glove_mat := _make_dynamic_mat(glove_base_col, 0.18, 0.08, Color(1.0, 0.75, 0.20), 0.0)
			# Padded main mitt
			ThemeFactory._add_mesh(
				glove_visual,
				ThemeFactory._sphere(0.68, 22, 16),
				glove_mat,
				Vector3(0.0, 0.02, 0.34),
				Vector3.ZERO,
				Vector3(1.08, 1.02, 1.18)
			)
			# Front knuckle bolster
			ThemeFactory._add_mesh(
				glove_visual,
				ThemeFactory._cap(0.36, 0.92, 14),
				glove_mat,
				Vector3(0.0, 0.12, 0.76),
				Vector3(0.0, 0.0, 90.0)
			)
			# Cartoon side thumb
			ThemeFactory._add_mesh(
				glove_visual,
				ThemeFactory._cap(0.24, 0.62, 12),
				glove_mat,
				Vector3(0.58, -0.14, 0.36),
				Vector3(58.0, 0.0, -24.0)
			)
			# White wrist cuff + gold lace band
			ThemeFactory._add_mesh(
				glove_visual,
				ThemeFactory._cyl(0.46, 0.42, 0.46, 18),
				cuff_mat,
				Vector3(0.0, 0.0, -0.24),
				Vector3(90.0, 0.0, 0.0)
			)
			ThemeFactory._add_mesh(
				glove_visual,
				MeshKit.make_torus(0.45, 0.065, 18, 10),
				lace_mat,
				Vector3(0.0, 0.0, -0.05),
				Vector3(90.0, 0.0, 0.0)
			)

			_gloves.append({
				"body": glove_body,
				"visual": glove_visual,
				"spring": spring_root,
				"glove_mat": glove_mat,
				"lamp_mat": lamp_mat,
				"base_col": glove_base_col,
				"lx": lx,
				"phase_offset": float(i) * _wave_stagger,
				"ext": 0.0,
				"punching": false,
			})

	func _physics_process(delta: float) -> void:
		_time += delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var cycle_dur := _idle_dur + TELEGRAPH_DUR + PUNCH_DUR + HOLD_DUR + RETRACT_DUR
		var player := _resolve_player()
		var p_pos := _get_player_pos(player) if player != null else Vector3(INF, INF, INF)

		for g in _gloves:
			var t := fposmod(_time + float(g["phase_offset"]), cycle_dur)
			var ext: float = 0.0
			var visual_scale := Vector3.ONE
			var jitter := Vector3.ZERO
			var lamp_emit: float = 0.15
			var glove_emit: float = 0.0
			var is_punch_active := false

			if t < _idle_dur:
				ext = 0.0
			elif t < _idle_dur + TELEGRAPH_DUR:
				var u := (t - _idle_dur) / TELEGRAPH_DUR
				var puff := 1.0 + 0.24 * sin(u * PI * 0.85)
				visual_scale = Vector3(puff, puff, 1.0 - 0.14 * u)
				jitter = Vector3(
					sin(_time * 48.0 + float(g["lx"])) * 0.06,
					cos(_time * 54.0) * 0.05,
					-0.12 * u
				)
				var flash := 0.5 + 0.5 * sin(u * TAU * 4.0)
				lamp_emit = 1.6 + 2.4 * flash
				glove_emit = 0.45 + 0.85 * flash
			elif t < _idle_dur + TELEGRAPH_DUR + PUNCH_DUR:
				var u := (t - _idle_dur - TELEGRAPH_DUR) / PUNCH_DUR
				var eased := 1.0 - pow(1.0 - u, 3.0)
				ext = eased * _punch_reach
				visual_scale = Vector3(0.92, 0.92, 1.24)
				lamp_emit = 3.2
				glove_emit = 0.95
				is_punch_active = true
			elif t < _idle_dur + TELEGRAPH_DUR + PUNCH_DUR + HOLD_DUR:
				var u := (t - _idle_dur - TELEGRAPH_DUR - PUNCH_DUR) / HOLD_DUR
				var bounce := 1.0 + 0.07 * sin(u * TAU * 2.0) * (1.0 - u)
				ext = _punch_reach * bounce
				visual_scale = Vector3(1.12, 1.12, 0.88)
				lamp_emit = 1.8 * (1.0 - u)
				glove_emit = 0.4 * (1.0 - u)
				is_punch_active = u < 0.45
			else:
				var u := (t - _idle_dur - TELEGRAPH_DUR - PUNCH_DUR - HOLD_DUR) / RETRACT_DUR
				var eased := 1.0 - (u * u * (3.0 - 2.0 * u))
				ext = eased * _punch_reach

			g["ext"] = ext
			g["punching"] = is_punch_active

			var glove_body := g["body"] as AnimatableBody3D
			var glove_visual := g["visual"] as Node3D
			var spring_root := g["spring"] as Node3D
			var glove_mat := g["glove_mat"] as StandardMaterial3D
			var lamp_mat := g["lamp_mat"] as StandardMaterial3D

			var z_pos := 0.55 + ext + jitter.z
			glove_body.position = Vector3(float(g["lx"]) + jitter.x, _glove_y_local + jitter.y, z_pos)
			glove_visual.scale = visual_scale

			var spring_len := maxf(0.20, z_pos - 0.25)
			spring_root.scale = Vector3(1.0, 1.0, spring_len)

			lamp_mat.emission_enabled = true
			lamp_mat.emission = Color(1.0, 0.78, 0.16) if lamp_emit > 1.0 else Color(0.25, 0.90, 0.45)
			lamp_mat.emission_energy_multiplier = lamp_emit

			if glove_emit > 0.02:
				glove_mat.emission_enabled = true
				glove_mat.emission = Color(1.0, 0.68, 0.18)
				glove_mat.emission_energy_multiplier = glove_emit
			else:
				glove_mat.emission_enabled = false

			# Comedic sideways knockback on active punch contact
			if is_punch_active and _hit_cooldown <= 0.0 and player != null and p_pos.is_finite():
				var glove_world := glove_body.to_global(Vector3(0.0, 0.0, 0.36))
				if p_pos.distance_to(glove_world) < 1.62:
					_hit_cooldown = _hit_cooldown_dur
					var knock := _push_dir * _punch_force + Vector3.UP * _punch_up
					_apply_player_knockback(player, knock, glove_world, 0.95, true, self)

	func reset_platform() -> void:
		_time = 0.0
		_hit_cooldown = 0.0
		for g in _gloves:
			g["ext"] = 0.0
			g["punching"] = false
			var glove_body := g["body"] as AnimatableBody3D
			var glove_visual := g["visual"] as Node3D
			var spring_root := g["spring"] as Node3D
			glove_body.position = Vector3(float(g["lx"]), _glove_y_local, 0.55)
			glove_visual.scale = Vector3.ONE
			spring_root.scale = Vector3(1.0, 1.0, 0.30)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


static func spawn_boxing_glove_wall(
	parent: Node3D,
	origin: Vector3,
	push_dir: Vector3 = Vector3(-1, 0, 0),
	glove_count: int = 3,
	spacing: float = 3.4,
	theme: String = "san_francisco",
	cfg: Dictionary = {}
) -> Node3D:
	var node := BoxingGloveWallObstacle.new()
	node.name = str(cfg.get("name", "BoxingGloveWall"))
	parent.add_child(node)
	node.setup(origin, push_dir, glove_count, spacing, theme, cfg)
	return node


# ==============================================================================
# 18. GIANT ROTATING HAMSTER WHEEL
# ==============================================================================

class HamsterWheelObstacle extends PartA.ExpansionObstacleBase:
	const SIDES: int = 12
	const HURDLE_COUNT: int = 4
	const HURDLE_HEIGHT: float = 0.45

	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 4.6
	var _length: float = 9.0
	var _angular_speed_rad: float = 1.15
	var _yaw_deg: float = 0.0
	var _roll_assist: float = 3.4
	var _theme: String = "tokyo"

	var _angle: float = 0.0
	var _center_y_local: float = 4.4
	var _wheel_body: AnimatableBody3D = null
	var _cradle_rollers: Array[MeshInstance3D] = []

	func setup(
		origin: Vector3,
		radius: float,
		length: float,
		angular_speed_rad: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_radius = clampf(radius, 2.8, 9.0)
		_length = clampf(length, 4.0, 22.0)
		_angular_speed_rad = angular_speed_rad if is_finite(angular_speed_rad) else 1.15
		if bool(cfg.get("reverse", false)):
			_angular_speed_rad = -absf(_angular_speed_rad)
		_yaw_deg = yaw_deg
		_roll_assist = clampf(float(cfg.get("roll_assist", 3.4)), 0.0, 10.0)
		_theme = ThemeFactory._norm_theme(theme)

		global_position = _origin
		rotation_degrees = Vector3(0.0, _yaw_deg, 0.0)

		var wall_thick := 0.36
		var center_at_origin := bool(cfg.get("center_at_origin", false))
		_center_y_local = 0.0 if center_at_origin else (_radius - wall_thick * 0.5)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var wall_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var alt_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.60, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.25, 0.65)
		var glow_mat := ThemeFactory._mat(pal["glow"], 0.18, 0.10, 2.0)
		var hurdle_mat := ThemeFactory._mat(pal["accent"], 0.34, 0.18, 0.55)

		# Grounded support cradle & rollers underneath the barrel
		var cradle := StaticBody3D.new()
		cradle.name = "HamsterWheelCradle"
		cradle.collision_layer = 1
		cradle.collision_mask = 0
		add_child(cradle)

		var cradle_offset_x := _radius * 0.68
		var cradle_y := _center_y_local - _radius * 0.82
		for sx in [-1.0, 1.0]:
			# Side support beam + deep foundation
			ThemeFactory._add_mesh(
				cradle,
				MeshKit.make_beveled_box(Vector3(0.75, 1.8, _length + 0.6), 0.10),
				under_mat,
				Vector3(sx * cradle_offset_x, cradle_y - 0.75, 0.0)
			)
			# Support roller drum
			var roller := ThemeFactory._add_mesh(
				cradle,
				ThemeFactory._cyl(0.42, 0.42, _length * 0.92, 16),
				trim_mat,
				Vector3(sx * (cradle_offset_x - 0.12), cradle_y + 0.18, 0.0),
				Vector3(90.0, 0.0, 0.0)
			)
			_cradle_rollers.append(roller)

		# Rotating 12-sided hollow barrel (AnimatableBody3D, Jolt-safe)
		_wheel_body = AnimatableBody3D.new()
		_wheel_body.name = "HamsterWheelBarrel"
		_wheel_body.sync_to_physics = false
		_wheel_body.collision_layer = 1
		_wheel_body.collision_mask = 0
		_wheel_body.position = Vector3(0.0, _center_y_local, 0.0)
		add_child(_wheel_body)

		var seg_angle := TAU / float(SIDES)
		var chord_width := 2.0 * _radius * tan(seg_angle * 0.5) + 0.12
		for i in range(SIDES):
			var theta := float(i) * seg_angle
			var radial := Vector3(cos(theta), sin(theta), 0.0)
			var panel_pos := radial * (_radius + wall_thick * 0.5)
			var panel_rot := Vector3(0.0, 0.0, rad_to_deg(theta) - 90.0)

			var c_shape := CollisionShape3D.new()
			var b_shape := BoxShape3D.new()
			b_shape.size = Vector3(chord_width, wall_thick, _length)
			c_shape.shape = b_shape
			c_shape.position = panel_pos
			c_shape.rotation_degrees = panel_rot
			_wheel_body.add_child(c_shape)

			var p_mat := alt_mat if (i % 2 == 0) else wall_mat
			ThemeFactory._add_mesh(
				_wheel_body,
				MeshKit.make_beveled_box(Vector3(chord_width * 0.96, wall_thick, _length), 0.06),
				p_mat,
				panel_pos,
				panel_rot
			)
			# Glowing longitudinal strip along every other seam for spin readability
			if i % 2 == 0:
				ThemeFactory._add_mesh(
					_wheel_body,
					MeshKit.make_beveled_box(Vector3(0.16, 0.08, _length * 0.94), 0.02),
					glow_mat,
					radial * (_radius - 0.03),
					panel_rot,
					Vector3.ONE,
					false
				)

		# Glowing mouth rings & central structural band
		for z_ring in [-_length * 0.49, 0.0, _length * 0.49]:
			ThemeFactory._add_mesh(
				_wheel_body,
				MeshKit.make_torus(_radius + wall_thick * 0.6, 0.18, 32, 12),
				glow_mat if absf(z_ring) > 0.1 else trim_mat,
				Vector3(0.0, 0.0, z_ring),
				Vector3(90.0, 0.0, 0.0),
				Vector3.ONE,
				false
			)

		# 4 low interior hurdle ribs (0.45m high) spaced every 90 deg
		for h in range(HURDLE_COUNT):
			var h_theta := float(h) * (TAU / float(HURDLE_COUNT))
			var h_radial := Vector3(cos(h_theta), sin(h_theta), 0.0)
			var h_pos := h_radial * (_radius - HURDLE_HEIGHT * 0.5)
			var h_rot := Vector3(0.0, 0.0, rad_to_deg(h_theta) - 90.0)

			var h_col := CollisionShape3D.new()
			var h_box := BoxShape3D.new()
			h_box.size = Vector3(0.32, HURDLE_HEIGHT, _length * 0.96)
			h_col.shape = h_box
			h_col.position = h_pos
			h_col.rotation_degrees = h_rot
			_wheel_body.add_child(h_col)

			ThemeFactory._add_mesh(
				_wheel_body,
				MeshKit.make_beveled_box(Vector3(0.32, HURDLE_HEIGHT, _length * 0.96), 0.06),
				hurdle_mat,
				h_pos,
				h_rot
			)

	func _physics_process(delta: float) -> void:
		_angle = wrapf(_angle + _angular_speed_rad * delta, -PI, PI)
		if is_instance_valid(_wheel_body):
			_wheel_body.rotation = Vector3(0.0, 0.0, _angle)
		for r_mesh in _cradle_rollers:
			if is_instance_valid(r_mesh):
				r_mesh.rotate_y(-_angular_speed_rad * delta * 4.0)

		# Apply gentle tangential roll push to players inside the spinning barrel
		var player := _resolve_player()
		if player == null or _roll_assist <= 0.001:
			return
		var p_pos := _get_player_pos(player)
		if not p_pos.is_finite():
			return

		var local_p := to_local(p_pos)
		if absf(local_p.z) > _length * 0.5 + 0.35:
			return
		var rel_xy := Vector2(local_p.x, local_p.y - _center_y_local)
		var radial_dist := rel_xy.length()
		if radial_dist > _radius * 0.98 or radial_dist < 0.35:
			return

		# Tangential direction for rotation around +Z: omega x r = (-omega * r.y, omega * r.x, 0)
		var tang_local := Vector3(-_angular_speed_rad * rel_xy.y, _angular_speed_rad * rel_xy.x, 0.0)
		var tang_world := global_transform.basis * tang_local
		var brace_scale := 0.25 if _is_player_grabbing_or_bracing(player) else 1.0
		var push_dv := tang_world * (_roll_assist * 0.28 * brace_scale * delta)
		if push_dv.length() > 1.8:
			push_dv = push_dv.normalized() * 1.8

		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				rb.linear_velocity += push_dv
		elif player is CharacterBody3D:
			(player as CharacterBody3D).velocity += push_dv
		elif player is RigidBody3D:
			var rbs := player as RigidBody3D
			rbs.sleeping = false
			rbs.linear_velocity += push_dv

	func reset_platform() -> void:
		_angle = 0.0
		if is_instance_valid(_wheel_body):
			_wheel_body.rotation = Vector3.ZERO

	func is_point_safe(world_pos: Vector3) -> bool:
		var lp := to_local(world_pos)
		return absf(lp.z) <= _length * 0.55 and Vector2(lp.x, lp.y - _radius).length() <= _radius + 1.2


static func spawn_hamster_wheel(
	parent: Node3D,
	origin: Vector3,
	radius: float = 4.6,
	length: float = 9.0,
	angular_speed_rad: float = 1.15,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := HamsterWheelObstacle.new()
	node.name = str(cfg.get("name", "HamsterWheel"))
	parent.add_child(node)
	node.setup(origin, radius, length, angular_speed_rad, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 19. POP-UP PILLAR GRID (CHECKERBOARD)
# ==============================================================================

class PopUpPillarsObstacle extends PartA.ExpansionObstacleBase:
	const TELEGRAPH_DUR: float = 0.55
	const ERUPT_DUR: float = 0.18
	const HOLD_DUR: float = 0.95
	const RETRACT_DUR: float = 0.55

	var _origin: Vector3 = Vector3.ZERO
	var _rows: int = 3
	var _cols: int = 3
	var _spacing: float = 3.2
	var _rise_height: float = 2.8
	var _idle_dur: float = 1.25
	var _launch_up: float = 15.5
	var _deal_damage: bool = false
	var _pillar_w: float = 2.2
	var _theme: String = "olympus"

	var _time: float = 0.0
	var _launch_cooldown: float = 0.0
	var _pillars: Array[Dictionary] = []

	func setup(
		origin: Vector3,
		rows: int,
		cols: int,
		spacing: float,
		rise_height: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_rows = clampi(rows, 1, 6)
		_cols = clampi(cols, 1, 6)
		_spacing = maxf(2.0, spacing)
		_rise_height = clampf(rise_height, 1.2, 6.5)
		_idle_dur = maxf(0.45, float(cfg.get("idle_dur", 1.25)))
		_launch_up = maxf(8.0, float(cfg.get("launch_up", 15.5)))
		_deal_damage = bool(cfg.get("deal_damage", false))
		_pillar_w = clampf(_spacing * 0.72, 1.4, 3.2)
		_theme = ThemeFactory._norm_theme(theme)

		global_position = _origin
		rotation_degrees = Vector3(0.0, float(cfg.get("yaw_deg", 0.0)), 0.0)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var col_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]), float(pal["metal"]))
		var shaft_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var frame_mat := ThemeFactory._mat(pal["under"], 0.62, 0.25)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.58)
		var use_fluted := (_theme == "olympus" or _theme == "valhalla" or _theme == "great_wall")

		# Grounded recessed grid base frame
		var grid_w := float(_cols) * _spacing + 1.1
		var grid_d := float(_rows) * _spacing + 1.1
		var base_body := StaticBody3D.new()
		base_body.name = "PillarGridFrame"
		base_body.collision_layer = 1
		base_body.collision_mask = 0
		add_child(base_body)

		var base_col := CollisionShape3D.new()
		var base_box := BoxShape3D.new()
		base_box.size = Vector3(grid_w, 0.6, grid_d)
		base_col.shape = base_box
		base_col.position = Vector3(0.0, -0.35, 0.0)
		base_body.add_child(base_col)

		ThemeFactory._add_mesh(
			base_body,
			MeshKit.make_beveled_box(Vector3(grid_w, 1.6, grid_d), 0.14),
			frame_mat,
			Vector3(0.0, -0.85, 0.0)
		)

		var shaft_h := _rise_height + 0.65
		for r in range(_rows):
			for c in range(_cols):
				var lx := (float(c) - float(_cols - 1) * 0.5) * _spacing
				var lz := (float(r) - float(_rows - 1) * 0.5) * _spacing
				var parity := (r + c) % 2

				# Glowing seam bezel flush with ground
				var seam_mat := _make_dynamic_mat(
					Color(0.28, 0.24, 0.18),
					0.30,
					0.25,
					Color(1.0, 0.84, 0.22),
					0.15
				)
				ThemeFactory._add_mesh(
					base_body,
					MeshKit.make_beveled_box(Vector3(_pillar_w + 0.24, 0.08, _pillar_w + 0.24), 0.02),
					seam_mat,
					Vector3(lx, -0.02, lz),
					Vector3.ZERO,
					Vector3.ONE,
					false
				)

				# Moving pillar body (top sits flush at y = 0.0 when retracted)
				var p_body := AnimatableBody3D.new()
				p_body.name = "PopUpPillar_%d_%d" % [r, c]
				p_body.sync_to_physics = false
				p_body.collision_layer = 1
				p_body.collision_mask = 0
				p_body.position = Vector3(lx, 0.0, lz)
				add_child(p_body)

				var p_col := CollisionShape3D.new()
				var p_box := BoxShape3D.new()
				p_box.size = Vector3(_pillar_w, shaft_h, _pillar_w)
				p_col.shape = p_box
				p_col.position = Vector3(0.0, -shaft_h * 0.5, 0.0)
				p_body.add_child(p_col)

				# Cap slab flush at local y = 0.0
				ThemeFactory._add_mesh(
					p_body,
					MeshKit.make_beveled_box(Vector3(_pillar_w, 0.28, _pillar_w), 0.07),
					col_mat,
					Vector3(0.0, -0.14, 0.0)
				)
				# Decorative gold/trim collar beneath cap
				ThemeFactory._add_mesh(
					p_body,
					MeshKit.make_beveled_box(Vector3(_pillar_w * 0.94, 0.14, _pillar_w * 0.94), 0.03),
					trim_mat,
					Vector3(0.0, -0.34, 0.0)
				)
				# Sculpted shaft
				if use_fluted:
					ThemeFactory._add_mesh(
						p_body,
						MeshKit.make_fluted_column(_pillar_w * 0.44, shaft_h - 0.36, 12, 0.04),
						shaft_mat,
						Vector3(0.0, -0.36 - (shaft_h - 0.36) * 0.5, 0.0)
					)
				else:
					ThemeFactory._add_mesh(
						p_body,
						MeshKit.make_beveled_box(Vector3(_pillar_w * 0.86, shaft_h - 0.36, _pillar_w * 0.86), 0.08),
						shaft_mat,
						Vector3(0.0, -0.36 - (shaft_h - 0.36) * 0.5, 0.0)
					)

				_pillars.append({
					"body": p_body,
					"seam_mat": seam_mat,
					"lx": lx,
					"lz": lz,
					"parity": parity,
					"height": 0.0,
				})

	func _physics_process(delta: float) -> void:
		_time += delta
		if _launch_cooldown > 0.0:
			_launch_cooldown = maxf(0.0, _launch_cooldown - delta)

		var cycle_dur := _idle_dur + TELEGRAPH_DUR + ERUPT_DUR + HOLD_DUR + RETRACT_DUR
		var player := _resolve_player()
		var p_local := to_local(_get_player_pos(player)) if player != null else Vector3(INF, INF, INF)

		for p in _pillars:
			var parity: int = int(p["parity"])
			var t := fposmod(_time + float(parity) * (cycle_dur * 0.5), cycle_dur)
			var h: float = 0.0
			var rumble_x: float = 0.0
			var rumble_z: float = 0.0
			var seam_emit: float = 0.12
			var erupting := false

			if t < _idle_dur:
				h = 0.0
			elif t < _idle_dur + TELEGRAPH_DUR:
				var u := (t - _idle_dur) / TELEGRAPH_DUR
				rumble_x = sin(_time * 62.0 + float(p["lx"])) * 0.055 * u
				rumble_z = cos(_time * 58.0 + float(p["lz"])) * 0.055 * u
				h = 0.08 * u
				seam_emit = 1.4 + 2.8 * (0.5 + 0.5 * sin(u * TAU * 4.5))
			elif t < _idle_dur + TELEGRAPH_DUR + ERUPT_DUR:
				var u := (t - _idle_dur - TELEGRAPH_DUR) / ERUPT_DUR
				var eased := 1.0 - pow(1.0 - u, 3.0)
				h = eased * _rise_height
				seam_emit = 3.4
				erupting = true
			elif t < _idle_dur + TELEGRAPH_DUR + ERUPT_DUR + HOLD_DUR:
				var u := (t - _idle_dur - TELEGRAPH_DUR - ERUPT_DUR) / HOLD_DUR
				h = _rise_height
				seam_emit = 1.2 * (1.0 - u)
			else:
				var u := (t - _idle_dur - TELEGRAPH_DUR - ERUPT_DUR - HOLD_DUR) / RETRACT_DUR
				var eased := 1.0 - (u * u * (3.0 - 2.0 * u))
				h = eased * _rise_height
				seam_emit = 0.25 * eased

			p["height"] = h
			var p_body := p["body"] as AnimatableBody3D
			var seam_mat := p["seam_mat"] as StandardMaterial3D
			p_body.position = Vector3(float(p["lx"]) + rumble_x, h, float(p["lz"]) + rumble_z)
			seam_mat.emission_enabled = true
			seam_mat.emission = Color(1.0, 0.84, 0.22)
			seam_mat.emission_energy_multiplier = seam_emit

			# Launch anyone standing on an erupting pillar cleanly upward!
			if erupting and _launch_cooldown <= 0.0 and player != null and p_local.is_finite():
				var half_hit := _pillar_w * 0.5 + 0.42
				if absf(p_local.x - float(p["lx"])) <= half_hit and absf(p_local.z - float(p["lz"])) <= half_hit:
					if p_local.y >= -0.5 and p_local.y <= h + 1.85:
						_launch_cooldown = 0.55
						var scatter := Vector3(p_local.x - float(p["lx"]), 0.0, p_local.z - float(p["lz"]))
						if scatter.length_squared() > 1e-4:
							scatter = (global_transform.basis * scatter.normalized()) * 3.2
						var launch_vel := Vector3(0.0, _launch_up, 0.0) + scatter
						var impact_w := p_body.global_position
						_apply_player_knockback(player, launch_vel, impact_w, 0.65, _deal_damage, self)

	func reset_platform() -> void:
		_time = 0.0
		_launch_cooldown = 0.0
		for p in _pillars:
			p["height"] = 0.0
			var p_body := p["body"] as AnimatableBody3D
			p_body.position = Vector3(float(p["lx"]), 0.0, float(p["lz"]))

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


static func spawn_pop_up_pillars(
	parent: Node3D,
	origin: Vector3,
	rows: int = 3,
	cols: int = 3,
	spacing: float = 3.2,
	rise_height: float = 2.8,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var node := PopUpPillarsObstacle.new()
	node.name = str(cfg.get("name", "PopUpPillars"))
	parent.add_child(node)
	node.setup(origin, rows, cols, spacing, rise_height, theme, cfg)
	return node


# ==============================================================================
# 20. MAGNETIC POLARITY / REPULSOR PILLAR
# ==============================================================================

class RepulsorPillarObstacle extends PartA.ExpansionObstacleBase:
	const CHARGE_DUR: float = 0.55
	const PULSE_DUR: float = 0.50

	var _origin: Vector3 = Vector3.ZERO
	var _pulse_radius: float = 7.5
	var _push_force: float = 17.0
	var _interval: float = 2.6
	var _phase: float = 0.0
	var _theme: String = "internet"

	var _time: float = 0.0
	var _pulse_hit_done: bool = false
	var _rings: Array[MeshInstance3D] = []
	var _core_mat: StandardMaterial3D = null
	var _ring_mat: StandardMaterial3D = null
	var _wave_mesh: MeshInstance3D = null
	var _wave_mat: StandardMaterial3D = null
	var _range_mat: StandardMaterial3D = null
	var _col_a: Color = Color(0.18, 0.94, 1.0)
	var _col_b: Color = Color(1.0, 0.22, 0.84)

	func setup(
		origin: Vector3,
		pulse_radius: float,
		push_force: float,
		interval: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_pulse_radius = clampf(pulse_radius, 3.0, 18.0)
		_push_force = maxf(6.0, push_force)
		_interval = maxf(1.35, interval)
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		global_position = _origin

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.55, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.24, 0.72)

		if _theme == "volcano":
			_col_a = Color(1.0, 0.42, 0.08)
			_col_b = Color(1.0, 0.86, 0.22)
		elif _theme == "olympus":
			_col_a = Color(1.0, 0.86, 0.28)
			_col_b = Color(0.45, 0.92, 1.0)
		else:
			_col_a = Color(0.18, 0.94, 1.0)
			_col_b = Color(1.0, 0.22, 0.84)

		# Grounded static pylon base
		var pylon := StaticBody3D.new()
		pylon.name = "RepulsorPylonBody"
		pylon.collision_layer = 1
		pylon.collision_mask = 0
		add_child(pylon)

		var p_col := CollisionShape3D.new()
		var p_cyl := CylinderShape3D.new()
		p_cyl.radius = 0.85
		p_cyl.height = 3.8
		p_col.shape = p_cyl
		p_col.position = Vector3(0.0, 1.9, 0.0)
		pylon.add_child(p_col)

		# Pedestal + deep foundation skirt
		ThemeFactory._add_mesh(
			pylon,
			MeshKit.make_beveled_box(Vector3(2.2, 0.65, 2.2), 0.14),
			under_mat,
			Vector3(0.0, 0.25, 0.0)
		)
		ThemeFactory._add_mesh(
			pylon,
			MeshKit.make_beveled_box(Vector3(2.5, 1.5, 2.5), 0.12),
			under_mat,
			Vector3(0.0, -0.75, 0.0)
		)
		# Lower pylon shaft & upper crown
		ThemeFactory._add_mesh(
			pylon,
			ThemeFactory._cyl(0.54, 0.78, 1.55, 18),
			body_mat,
			Vector3(0.0, 1.25, 0.0)
		)
		ThemeFactory._add_mesh(
			pylon,
			MeshKit.make_ornate_dome(0.68, 0.72, 16, 8),
			trim_mat,
			Vector3(0.0, 3.25, 0.0)
		)

		# Glowing energy core sphere
		_core_mat = _make_dynamic_mat(_col_a, 0.14, 0.10, _col_a, 1.6)
		ThemeFactory._add_mesh(
			pylon,
			ThemeFactory._sphere(0.62, 20, 14),
			_core_mat,
			Vector3(0.0, 2.45, 0.0),
			Vector3.ZERO,
			Vector3(1.0, 1.22, 1.0),
			false
		)

		# 3 spinning glowing core rings
		_ring_mat = _make_dynamic_mat(_col_b, 0.16, 0.45, _col_b, 1.4)
		var ring_radii := [0.95, 1.18, 1.40]
		for i in range(ring_radii.size()):
			var r_mesh := ThemeFactory._add_mesh(
				self,
				MeshKit.make_torus(float(ring_radii[i]), 0.065, 24, 10),
				_ring_mat,
				Vector3(0.0, 2.45, 0.0),
				Vector3(28.0 * float(i + 1), 0.0, 18.0 * float(i)),
				Vector3.ONE,
				false
			)
			_rings.append(r_mesh)

		# Subtle ground range boundary ring
		_range_mat = _make_dynamic_mat(_col_a, 0.2, 0.0, _col_a, 0.7, 0.26)
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_torus(_pulse_radius, 0.07, 40, 8),
			_range_mat,
			Vector3(0.0, 0.12, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Expanding shockwave ring (unit radius 1.0, scaled out to _pulse_radius)
		_wave_mat = _make_dynamic_mat(_col_a, 0.12, 0.0, _col_a, 3.6, 0.0)
		_wave_mesh = ThemeFactory._add_mesh(
			self,
			MeshKit.make_torus(1.0, 0.16, 36, 10),
			_wave_mat,
			Vector3(0.0, 1.15, 0.0),
			Vector3.ZERO,
			Vector3(0.2, 1.0, 0.2),
			false
		)
		_wave_mesh.visible = false

	func _physics_process(delta: float) -> void:
		_time += delta
		var idle_dur := maxf(0.30, _interval - CHARGE_DUR - PULSE_DUR)
		var t := fposmod(_time + _phase, _interval)

		var spin_mult: float = 1.0
		var core_emit: float = 1.4
		var blend_col := _col_a

		if t < idle_dur:
			_pulse_hit_done = false
			if is_instance_valid(_wave_mesh):
				_wave_mesh.visible = false
			_range_mat.albedo_color.a = 0.22
			_range_mat.emission_energy_multiplier = 0.6
		elif t < idle_dur + CHARGE_DUR:
			_pulse_hit_done = false
			var u := (t - idle_dur) / CHARGE_DUR
			spin_mult = 1.0 + 4.8 * u
			var pulse_sin := 0.5 + 0.5 * sin(u * TAU * 4.0)
			blend_col = _col_a.lerp(_col_b, pulse_sin)
			core_emit = 2.0 + 3.2 * u
			_range_mat.albedo_color.a = 0.28 + 0.44 * u
			_range_mat.emission_energy_multiplier = 1.2 + 2.4 * u
			if is_instance_valid(_wave_mesh):
				_wave_mesh.visible = true
				var pre_r := 0.85 + 0.35 * sin(u * PI)
				_wave_mesh.scale = Vector3(pre_r, 1.2, pre_r)
				_wave_mat.albedo_color = Color(blend_col.r, blend_col.g, blend_col.b, 0.45 * u)
				_wave_mat.emission = blend_col
				_wave_mat.emission_energy_multiplier = 2.8
		else:
			var u := (t - idle_dur - CHARGE_DUR) / PULSE_DUR
			var eased := 1.0 - pow(1.0 - u, 2.2)
			var wave_r := lerpf(0.9, _pulse_radius, eased)
			spin_mult = 5.0 * (1.0 - u) + 1.0
			blend_col = _col_b.lerp(_col_a, u)
			core_emit = 4.2 * (1.0 - u) + 1.2
			_range_mat.albedo_color.a = 0.55 * (1.0 - u) + 0.22
			_range_mat.emission_energy_multiplier = 2.2 * (1.0 - u) + 0.6

			if is_instance_valid(_wave_mesh):
				_wave_mesh.visible = true
				_wave_mesh.scale = Vector3(wave_r, 1.0 + 0.6 * (1.0 - u), wave_r)
				_wave_mat.albedo_color = Color(blend_col.r, blend_col.g, blend_col.b, clampf((1.0 - u) * 0.92, 0.0, 0.92))
				_wave_mat.emission = blend_col
				_wave_mat.emission_energy_multiplier = 4.2 * (1.0 - u) + 0.8

			# Radial shove as shockwave sweeps past any un-grabbed player
			if not _pulse_hit_done:
				var player := _resolve_player()
				if player != null:
					var p_pos := _get_player_pos(player)
					if p_pos.is_finite():
						var diff := p_pos - global_position
						var horiz := Vector3(diff.x, 0.0, diff.z)
						var dist := horiz.length()
						if dist <= _pulse_radius and diff.y >= -1.6 and diff.y <= 4.4 and wave_r >= maxf(1.0, dist - 1.1):
							_pulse_hit_done = true
							var out_dir := horiz.normalized() if dist > 0.05 else Vector3(0.0, 0.0, 1.0)
							var falloff := clampf(1.15 - (dist / _pulse_radius) * 0.45, 0.55, 1.15)
							if _is_player_grabbing_or_bracing(player):
								# Reward grabbing/bracing: tiny non-damaging tremor only
								var brace_push := out_dir * (_push_force * 0.14)
								_apply_player_knockback(player, brace_push, p_pos, 0.20, false, self)
							else:
								var shove := out_dir * (_push_force * falloff) + Vector3.UP * 5.2
								_apply_player_knockback(player, shove, p_pos, 0.85, true, self)

		# Spin the 3 core rings continuously
		for i in range(_rings.size()):
			var r_mesh := _rings[i]
			if is_instance_valid(r_mesh):
				var dir := 1.0 if (i % 2 == 0) else -1.0
				r_mesh.rotate_y(dir * (1.35 + 0.45 * float(i)) * spin_mult * delta)
				r_mesh.rotate_x(0.65 * spin_mult * delta)

		_core_mat.albedo_color = blend_col
		_core_mat.emission = blend_col
		_core_mat.emission_energy_multiplier = core_emit
		_ring_mat.emission = blend_col
		_ring_mat.emission_energy_multiplier = core_emit * 0.85

	func reset_platform() -> void:
		_time = 0.0
		_pulse_hit_done = false
		if is_instance_valid(_wave_mesh):
			_wave_mesh.visible = false

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


static func spawn_repulsor_pillar(
	parent: Node3D,
	origin: Vector3,
	pulse_radius: float = 7.5,
	push_force: float = 17.0,
	interval: float = 2.6,
	theme: String = "internet",
	cfg: Dictionary = {}
) -> Node3D:
	var node := RepulsorPillarObstacle.new()
	node.name = str(cfg.get("name", "RepulsorPillar"))
	parent.add_child(node)
	node.setup(origin, pulse_radius, push_force, interval, theme, cfg)
	return node


# ==============================================================================
# 21. SWINGING ROPE / CHAIN BRIDGE
# ==============================================================================

class SwayBridgeObstacle extends PartA.ExpansionObstacleBase:
	var _start_pos: Vector3 = Vector3.ZERO
	var _end_pos: Vector3 = Vector3(0, 0, -16)
	var _width: float = 3.8
	var _plank_count: int = 8
	var _sway_amp: float = 0.65
	var _sway_speed: float = 1.65
	var _dip_depth: float = 0.44
	var _sag_depth: float = 0.95
	var _theme: String = "knoll"

	var _time: float = 0.0
	var _span_len: float = 16.0
	var _planks: Array[Dictionary] = []

	func setup(
		start_pos: Vector3,
		end_pos: Vector3,
		width: float,
		plank_count: int,
		theme: String,
		cfg: Dictionary
	) -> void:
		_start_pos = start_pos
		_end_pos = end_pos
		_width = clampf(width, 2.0, 8.0)
		_plank_count = clampi(plank_count, 3, 24)
		_sway_amp = clampf(float(cfg.get("sway_amp", 0.65)), 0.15, 2.0)
		_sway_speed = clampf(float(cfg.get("sway_speed", 1.65)), 0.4, 4.0)
		_dip_depth = clampf(float(cfg.get("dip_depth", 0.44)), 0.10, 1.2)
		_theme = ThemeFactory._norm_theme(theme)

		var span_vec := _end_pos - _start_pos
		_span_len = maxf(3.0, span_vec.length())
		_sag_depth = clampf(float(cfg.get("sag_depth", _span_len * 0.06)), 0.25, 2.2)

		var mid_pos := (_start_pos + _end_pos) * 0.5
		var horiz_dir := Vector3(span_vec.x, 0.0, span_vec.z)
		if horiz_dir.length_squared() < 1e-5:
			horiz_dir = Vector3.FORWARD
		global_transform = Transform3D(_orthonormal_basis_from_z(horiz_dir), mid_pos)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var plank_mat := ThemeFactory._mat(pal["top"], float(pal["rough"]), float(pal["metal"]))
		var post_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.65, 0.25)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.30, 0.60)
		var rope_col := Color(0.58, 0.46, 0.28) if _theme == "knoll" or _theme == "beanstalk" else Color(0.45, 0.48, 0.54)
		var rope_mat := ThemeFactory._mat(rope_col, 0.72, 0.25)

		var local_start := to_local(_start_pos)
		var local_end := to_local(_end_pos)
		var half_w := _width * 0.5
		var rail_h := 1.45

		# Twin grounded anchor posts at start_pos and end_pos
		var anchors := StaticBody3D.new()
		anchors.name = "BridgeAnchorPosts"
		anchors.collision_layer = 1
		anchors.collision_mask = 0
		add_child(anchors)

		for end_pt in [local_start, local_end]:
			for side in [-1.0, 1.0]:
				var post_base := Vector3(end_pt.x + side * (half_w + 0.35), end_pt.y, end_pt.z)
				var p_col := CollisionShape3D.new()
				var p_cyl := CylinderShape3D.new()
				p_cyl.radius = 0.28
				p_cyl.height = rail_h + 0.6
				p_col.shape = p_cyl
				p_col.position = post_base + Vector3(0.0, (rail_h + 0.4) * 0.5, 0.0)
				anchors.add_child(p_col)

				# Post shaft + deep ground anchor
				ThemeFactory._add_mesh(
					anchors,
					ThemeFactory._cyl(0.24, 0.30, rail_h + 1.8, 14),
					post_mat,
					post_base + Vector3(0.0, (rail_h - 1.2) * 0.5, 0.0)
				)
				# Cap & cleat ring
				ThemeFactory._add_mesh(
					anchors,
					ThemeFactory._sphere(0.32, 14, 10),
					trim_mat,
					post_base + Vector3(0.0, rail_h + 0.32, 0.0)
				)
				ThemeFactory._add_mesh(
					anchors,
					MeshKit.make_torus(0.30, 0.06, 16, 8),
					under_mat,
					post_base + Vector3(0.0, rail_h - 0.06, 0.0)
				)

		# Static sagging catenary side handrail cables (segmented cylinders between posts)
		var segs := maxi(10, _plank_count * 2)
		for side: float in [-1.0, 1.0]:
			var sx: float = side * (half_w + 0.32)
			for s in range(segs):
				var t0 := float(s) / float(segs)
				var t1 := float(s + 1) / float(segs)
				var p0 := local_start.lerp(local_end, t0) + Vector3(sx, rail_h - 4.0 * _sag_depth * 0.85 * t0 * (1.0 - t0), 0.0)
				var p1 := local_start.lerp(local_end, t1) + Vector3(sx, rail_h - 4.0 * _sag_depth * 0.85 * t1 * (1.0 - t1), 0.0)
				var seg_vec := p1 - p0
				var seg_len := seg_vec.length()
				if seg_len < 0.01:
					continue
				var rope_mi := MeshInstance3D.new()
				rope_mi.mesh = ThemeFactory._cyl(0.065, 0.065, seg_len + 0.04, 10)
				rope_mi.material_override = rope_mat
				rope_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var r_basis := _orthonormal_basis_from_z(seg_vec)
				# Cylinder is Y-aligned; map local Y onto seg_vec (r_basis.z)
				var cyl_basis := Basis(r_basis.x, r_basis.z, -r_basis.y).orthonormalized()
				rope_mi.transform = Transform3D(cyl_basis, (p0 + p1) * 0.5)
				anchors.add_child(rope_mi)

		# Suspended swaying planks (AnimatableBody3D, Jolt-safe)
		var plank_depth := clampf((_span_len / float(_plank_count)) * 0.82, 0.65, 2.4)
		var plank_thick := 0.24
		for i in range(_plank_count):
			var t := (float(i) + 0.5) / float(_plank_count)
			var base_p := local_start.lerp(local_end, t)
			var sag := 4.0 * _sag_depth * t * (1.0 - t)
			var rest_pos := Vector3(base_p.x, base_p.y - sag - plank_thick * 0.5, base_p.z)

			var p_body := AnimatableBody3D.new()
			p_body.name = "BridgePlank_%d" % i
			p_body.sync_to_physics = false
			p_body.collision_layer = 1
			p_body.collision_mask = 0
			p_body.position = rest_pos
			add_child(p_body)

			var c_shape := CollisionShape3D.new()
			var b_shape := BoxShape3D.new()
			b_shape.size = Vector3(_width, plank_thick, plank_depth)
			c_shape.shape = b_shape
			p_body.add_child(c_shape)

			ThemeFactory._add_mesh(
				p_body,
				MeshKit.make_beveled_box(Vector3(_width, plank_thick, plank_depth), 0.05),
				plank_mat
			)
			# Side rope clamps & vertical suspender ropes up to handrail height
			for side in [-1.0, 1.0]:
				ThemeFactory._add_mesh(
					p_body,
					MeshKit.make_beveled_box(Vector3(0.18, plank_thick + 0.08, plank_depth * 0.72), 0.03),
					trim_mat,
					Vector3(side * (half_w - 0.12), 0.0, 0.0)
				)
				var susp_h := maxf(0.8, rail_h + sag * 0.15)
				ThemeFactory._add_mesh(
					p_body,
					ThemeFactory._cyl(0.038, 0.038, susp_h, 8),
					rope_mat,
					Vector3(side * (half_w + 0.14), susp_h * 0.5, 0.0),
					Vector3.ZERO,
					Vector3.ONE,
					false
				)

			_planks.append({
				"body": p_body,
				"rest": rest_pos,
				"t": t,
				"dip": 0.0,
				"plank_depth": plank_depth,
			})

	func _physics_process(delta: float) -> void:
		_time += delta
		var player := _resolve_player()
		var p_local := to_local(_get_player_pos(player)) if player != null else Vector3(INF, INF, INF)

		for pl in _planks:
			var t: float = float(pl["t"])
			var env: float = sin(t * PI) # 0 at anchors, 1 at center span
			var sway_x := sin(_time * _sway_speed + t * 2.2) * _sway_amp * env
			var roll_z := -cos(_time * _sway_speed + t * 2.2) * 0.14 * env

			var rest: Vector3 = pl["rest"]
			var target_dip: float = 0.0
			if player != null and p_local.is_finite():
				if absf(p_local.x - (rest.x + sway_x)) <= _width * 0.5 + 0.65:
					var dz := absf(p_local.z - rest.z)
					var influence_z := float(pl["plank_depth"]) * 1.65
					if dz < influence_z and p_local.y >= rest.y - 1.2 and p_local.y <= rest.y + 2.6:
						var w := 1.0 - (dz / influence_z)
						target_dip = _dip_depth * w * maxf(0.30, env)

			var dip: float = lerpf(float(pl["dip"]), target_dip, clampf(delta * 9.0, 0.0, 1.0))
			pl["dip"] = dip

			var p_body := pl["body"] as AnimatableBody3D
			p_body.position = Vector3(rest.x + sway_x, rest.y - dip, rest.z)
			p_body.rotation = Vector3(0.0, 0.0, roll_z)

	func reset_platform() -> void:
		_time = 0.0
		for pl in _planks:
			pl["dip"] = 0.0
			var p_body := pl["body"] as AnimatableBody3D
			p_body.position = pl["rest"]
			p_body.rotation = Vector3.ZERO

	func is_point_safe(world_pos: Vector3) -> bool:
		var lp := to_local(world_pos)
		return absf(lp.x) <= _width * 0.65 + 1.0 and lp.z >= -1.0 and lp.z <= _span_len + 1.0 and lp.y >= -2.5 and lp.y <= 3.5


static func spawn_sway_bridge(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	width: float = 3.8,
	plank_count: int = 8,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	var node := SwayBridgeObstacle.new()
	node.name = str(cfg.get("name", "SwayBridge"))
	parent.add_child(node)
	node.setup(start_pos, end_pos, width, plank_count, theme, cfg)
	return node


# ==============================================================================
# 22. GIANT ROLLING PIN / STEAMROLLER RAMP
# ==============================================================================

class SteamrollerRampObstacle extends PartA.ExpansionObstacleBase:
	var _start_pos: Vector3 = Vector3.ZERO
	var _end_pos: Vector3 = Vector3(0, 0, -18)
	var _drum_width: float = 6.2
	var _drum_radius: float = 1.15
	var _speed: float = 7.5
	var _knock_speed: float = 18.0
	var _knock_up: float = 8.4
	var _theme: String = "great_wall"

	var _dist: float = 0.0
	var _travel_len: float = 18.0
	var _dir_sign: float = 1.0
	var _pause_timer: float = 0.0
	var _spin_angle: float = 0.0
	var _hit_cooldown: float = 0.0
	var _squish_wobble: float = 0.0

	var _drum_body: AnimatableBody3D = null
	var _drum_spin_node: Node3D = null
	var _local_start: Vector3 = Vector3.ZERO
	var _local_end: Vector3 = Vector3.ZERO
	var _travel_unit_local: Vector3 = Vector3.BACK
	var _travel_unit_world: Vector3 = Vector3.BACK

	func setup(
		start_pos: Vector3,
		end_pos: Vector3,
		drum_width: float,
		drum_radius: float,
		speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_start_pos = start_pos
		_end_pos = end_pos
		_drum_width = clampf(drum_width, 2.6, 14.0)
		_drum_radius = clampf(drum_radius, 0.55, 2.6)
		_speed = maxf(1.5, speed)
		_knock_speed = maxf(8.0, float(cfg.get("knock_speed", 18.0)))
		_knock_up = maxf(3.0, float(cfg.get("knock_up", 8.4)))
		_theme = ThemeFactory._norm_theme(theme)

		var span := _end_pos - _start_pos
		_travel_len = maxf(2.0, span.length())
		_travel_unit_world = (span / _travel_len) if span.length_squared() > 1e-5 else Vector3.FORWARD

		var horiz_dir := Vector3(span.x, 0.0, span.z)
		if horiz_dir.length_squared() < 1e-5:
			horiz_dir = Vector3.FORWARD
		global_transform = Transform3D(_orthonormal_basis_from_z(horiz_dir), (_start_pos + _end_pos) * 0.5)

		_local_start = to_local(_start_pos) + Vector3(0.0, _drum_radius, 0.0)
		_local_end = to_local(_end_pos) + Vector3(0.0, _drum_radius, 0.0)
		var l_span := _local_end - _local_start
		_travel_unit_local = l_span.normalized() if l_span.length_squared() > 1e-5 else Vector3.BACK

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.60, 0.35)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.70)
		var accent_mat := ThemeFactory._mat(pal["accent"], 0.32, 0.45)

		# Grounded endpoint bumper bollards so the patrol track is readable
		var bollards := StaticBody3D.new()
		bollards.name = "SteamrollerBollards"
		bollards.collision_layer = 1
		bollards.collision_mask = 0
		add_child(bollards)

		for pt: Vector3 in [to_local(_start_pos), to_local(_end_pos)]:
			for side: float in [-1.0, 1.0]:
				var bx: float = pt.x + side * (_drum_width * 0.5 + 0.55)
				ThemeFactory._add_mesh(
					bollards,
					ThemeFactory._cyl(0.24, 0.30, 1.6, 12),
					under_mat,
					Vector3(bx, pt.y + 0.25, pt.z)
				)
				ThemeFactory._add_mesh(
					bollards,
					ThemeFactory._sphere(0.26, 12, 10),
					trim_mat,
					Vector3(bx, pt.y + 1.08, pt.z)
				)

		# Rolling horizontal drum (AnimatableBody3D, Jolt-safe)
		_drum_body = AnimatableBody3D.new()
		_drum_body.name = "SteamrollerDrum"
		_drum_body.sync_to_physics = false
		_drum_body.collision_layer = 1
		_drum_body.collision_mask = 0
		_drum_body.position = _local_start
		add_child(_drum_body)

		var d_col := CollisionShape3D.new()
		var d_cyl := CylinderShape3D.new()
		d_cyl.radius = _drum_radius
		d_cyl.height = _drum_width
		d_col.shape = d_cyl
		d_col.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		_drum_body.add_child(d_col)

		_drum_spin_node = Node3D.new()
		_drum_spin_node.name = "DrumSpinVisual"
		_drum_body.add_child(_drum_spin_node)

		# Theme-specific drum styling
		var drum_mat: StandardMaterial3D = body_mat
		var band_mat: StandardMaterial3D = trim_mat
		var stud_mat: StandardMaterial3D = accent_mat
		if _theme == "great_wall":
			drum_mat = ThemeFactory._mat(Color(0.56, 0.52, 0.44), 0.72, 0.10)
			band_mat = ThemeFactory._mat(Color(0.68, 0.48, 0.22), 0.32, 0.68)
			stud_mat = ThemeFactory._mat(Color(0.18, 0.84, 0.58), 0.26, 0.30, 0.55)
		elif _theme == "volcano":
			drum_mat = ThemeFactory._mat(Color(0.12, 0.10, 0.12), 0.28, 0.38)
			band_mat = ThemeFactory._mat(Color(1.0, 0.36, 0.06), 0.22, 0.10, 2.4)
			stud_mat = ThemeFactory._mat(Color(0.24, 0.22, 0.25), 0.40, 0.78)
		else:
			drum_mat = ThemeFactory._mat(Color(0.56, 0.60, 0.66), 0.32, 0.76)
			band_mat = ThemeFactory._mat(pal["accent"], 0.38, 0.25)
			stud_mat = ThemeFactory._mat(Color(0.16, 0.17, 0.20), 0.48, 0.45)

		# Main horizontal cylinder
		ThemeFactory._add_mesh(
			_drum_spin_node,
			ThemeFactory._cyl(_drum_radius, _drum_radius, _drum_width, 28),
			drum_mat,
			Vector3.ZERO,
			Vector3(0.0, 0.0, 90.0)
		)

		# End-cap flanges & axle hubs
		for side: float in [-1.0, 1.0]:
			var ex: float = side * (_drum_width * 0.5 + 0.06)
			ThemeFactory._add_mesh(
				_drum_spin_node,
				ThemeFactory._cyl(_drum_radius * 1.04, _drum_radius * 1.04, 0.16, 24),
				band_mat,
				Vector3(ex, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)
			ThemeFactory._add_mesh(
				_drum_spin_node,
				ThemeFactory._cyl(_drum_radius * 0.30, _drum_radius * 0.36, 0.42, 16),
				under_mat,
				Vector3(side * (_drum_width * 0.5 + 0.22), 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)

		# Circumferential bands + longitudinal tread ribs so the spin is unmistakably readable
		for frac in [-0.28, 0.0, 0.28]:
			ThemeFactory._add_mesh(
				_drum_spin_node,
				MeshKit.make_torus(_drum_radius + 0.02, 0.075, 24, 10),
				band_mat,
				Vector3(frac * _drum_width, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)

		var rib_count := 8
		for i in range(rib_count):
			var a := float(i) * (TAU / float(rib_count))
			var ry := sin(a) * (_drum_radius - 0.02)
			var rz := cos(a) * (_drum_radius - 0.02)
			ThemeFactory._add_mesh(
				_drum_spin_node,
				MeshKit.make_beveled_box(Vector3(_drum_width * 0.92, 0.14, 0.16), 0.03),
				stud_mat,
				Vector3(0.0, ry, rz),
				Vector3(rad_to_deg(-a), 0.0, 0.0)
			)

	func _physics_process(delta: float) -> void:
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
		if _squish_wobble > 0.0:
			_squish_wobble = maxf(0.0, _squish_wobble - delta * 4.5)

		var move_step: float = 0.0
		if _pause_timer > 0.0:
			_pause_timer = maxf(0.0, _pause_timer - delta)
		else:
			# Smooth ease near endpoints for natural heavy turnaround
			var edge_dist := minf(_dist, _travel_len - _dist)
			var edge_slow := clampf(edge_dist / 1.4, 0.35, 1.0)
			move_step = _speed * edge_slow * delta * _dir_sign
			_dist += move_step
			if _dist >= _travel_len:
				_dist = _travel_len
				_dir_sign = -1.0
				_pause_timer = 0.22
			elif _dist <= 0.0:
				_dist = 0.0
				_dir_sign = 1.0
				_pause_timer = 0.22

		# Visually spin around local X in the exact roll direction along +Z / -Z
		var delta_theta := move_step / maxf(0.25, _drum_radius)
		_spin_angle = wrapf(_spin_angle + delta_theta, -PI, PI)

		var t := clampf(_dist / _travel_len, 0.0, 1.0)
		var drum_pos := _local_start.lerp(_local_end, t)
		if is_instance_valid(_drum_body):
			_drum_body.position = drum_pos
		if is_instance_valid(_drum_spin_node):
			_drum_spin_node.rotation = Vector3(_spin_angle, 0.0, 0.0)
			if _squish_wobble > 0.01:
				var w := sin(_squish_wobble * TAU * 2.0) * 0.10 * _squish_wobble
				_drum_spin_node.scale = Vector3(1.0 + w, 1.0 - w, 1.0 - w)
			else:
				_drum_spin_node.scale = Vector3.ONE

		# Comedic squish impulse if player fails to jump over the rolling drum
		if _hit_cooldown <= 0.0:
			var player := _resolve_player()
			if player != null:
				var p_pos := _get_player_pos(player)
				if p_pos.is_finite():
					var p_local := to_local(p_pos)
					var dx := absf(p_local.x - drum_pos.x)
					if dx <= _drum_width * 0.5 + 0.45:
						var dy := p_local.y - drum_pos.y
						var dz := p_local.z - drum_pos.z
						var radial := Vector2(dy, dz).length()
						# Allow clean jump over the top crest without unfair clipping
						if radial <= _drum_radius + 0.72 and dy < _drum_radius + 0.35:
							_hit_cooldown = 0.80
							_squish_wobble = 1.0
							var push_dir := _travel_unit_world * _dir_sign
							# Bias downhill if ramp is sloped
							if absf(_end_pos.y - _start_pos.y) > 0.8:
								var downhill := (_end_pos - _start_pos) if _end_pos.y < _start_pos.y else (_start_pos - _end_pos)
								downhill.y = 0.0
								if downhill.length_squared() > 1e-4:
									push_dir = (push_dir + downhill.normalized() * 0.85).normalized()
							push_dir.y = 0.0
							if push_dir.length_squared() < 1e-4:
								push_dir = Vector3.BACK
							else:
								push_dir = push_dir.normalized()
							var squish_vel := push_dir * _knock_speed + Vector3.UP * _knock_up
							_apply_player_knockback(player, squish_vel, _drum_body.global_position, 1.0, true, self)

	func reset_platform() -> void:
		_dist = 0.0
		_dir_sign = 1.0
		_pause_timer = 0.0
		_spin_angle = 0.0
		_hit_cooldown = 0.0
		_squish_wobble = 0.0
		if is_instance_valid(_drum_body):
			_drum_body.position = _local_start
		if is_instance_valid(_drum_spin_node):
			_drum_spin_node.rotation = Vector3.ZERO
			_drum_spin_node.scale = Vector3.ONE

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


static func spawn_steamroller_ramp(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	drum_width: float = 6.2,
	drum_radius: float = 1.15,
	speed: float = 7.5,
	theme: String = "great_wall",
	cfg: Dictionary = {}
) -> Node3D:
	var node := SteamrollerRampObstacle.new()
	node.name = str(cfg.get("name", "SteamrollerRamp"))
	parent.add_child(node)
	node.setup(start_pos, end_pos, drum_width, drum_radius, speed, theme, cfg)
	return node
