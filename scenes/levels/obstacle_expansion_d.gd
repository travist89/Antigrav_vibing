extends RefCounted

## Obstacle Expansion D — Obstacles #11–#16 (Godot 4.6.1-stable, Forward+, Jolt-Safe).
## Provides 6 high-poly themed dynamic obstacles:
##   11. spawn_stepping_stones    - Takeshi's Castle grid with guaranteed solid path & flipping fake tiles
##   12. spawn_updraft_vortex     - Swirling air-vent tornado with rising wind rings & smooth spiral lift
##   13. spawn_flipper_trap       - Pneumatic mousetrap flipper with 0.42s crimson telegraph & +58° snap
##   14. spawn_tilt_arena         - 360° universal-joint tilting disc reactive to player + 3rd-leg weight
##   15. spawn_laser_beam_sweeper - Rotating emissive laser/flame/lightning beams with spark zap launch
##   16. spawn_overhead_crusher   - Twin-pillar stamping hammer with pulsing warning zone & anti-pin knock
##
## Every spawned obstacle Node3D extends ObstacleNodeBase and supports:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - is_point_safe(world_pos: Vector3) -> bool

const AdvancedKit = preload("res://scenes/levels/advanced_obstacle_kit.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")


# ==============================================================================
# Shared Base Class & Jolt-Safe Player Helpers
# ==============================================================================

class ExpansionObstacleBaseD extends AdvancedKit.ObstacleNodeBase:
	func _resolve_player() -> Node3D:
		if is_instance_valid(_player):
			return _player
		if not is_inside_tree():
			return null
		var tree := get_tree()
		if tree == null:
			return null
		for grp in ["players", "player"]:
			var nodes := tree.get_nodes_in_group(grp)
			for n in nodes:
				if n is Node3D and is_instance_valid(n):
					_player = n as Node3D
					return _player
		return null

	static func _get_player_pos(player: Node3D) -> Vector3:
		var torso := _get_torso(player)
		if torso != null:
			return torso.global_position
		if is_instance_valid(player):
			return player.global_position
		return Vector3(INF, INF, INF)

	static func _apply_player_knockback(
		player: Node3D,
		knock_vel: Vector3,
		impact_pos: Vector3,
		crunch_strength: float = 0.85,
		deal_damage: bool = true,
		tree_node: Node = null
	) -> void:
		if not is_instance_valid(player) or not knock_vel.is_finite():
			return
		var clamped_vel := knock_vel
		if clamped_vel.length() > 36.0:
			clamped_vel = clamped_vel.normalized() * 36.0

		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				rb.sleeping = false
				rb.linear_velocity = rb.linear_velocity * 0.22 + clamped_vel
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			cb.velocity = cb.velocity * 0.22 + clamped_vel
		elif player is RigidBody3D:
			var rb_single := player as RigidBody3D
			rb_single.sleeping = false
			rb_single.linear_velocity = rb_single.linear_velocity * 0.22 + clamped_vel

		if deal_damage and player.has_method("take_hazard_damage"):
			player.call("take_hazard_damage", "moving_obstacle")
		if player.has_method("trigger_impact_crunch"):
			player.call("trigger_impact_crunch", impact_pos, crunch_strength)
		if is_instance_valid(tree_node):
			var am := tree_node.get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_patrol_bonk"):
				am.call("play_patrol_bonk")

	static func _sample_ground_y(ground_fn: Callable, x: float, z: float, fallback_y: float) -> float:
		if ground_fn.is_valid():
			var gy: Variant = ground_fn.call(x, z)
			if (gy is float or gy is int) and is_finite(float(gy)):
				return float(gy)
		return fallback_y


# ==============================================================================
# 11. TAKESHI'S CASTLE STEPPING STONES
# ==============================================================================

class SteppingStonesObstacle extends ExpansionObstacleBaseD:
	var _origin: Vector3 = Vector3.ZERO
	var _rows: int = 5
	var _cols: int = 3
	var _tile_size: float = 2.8
	var _tile_thickness: float = 0.42
	var _gap: float = 0.36
	var _reset_time: float = 2.8
	var _theme: String = "mars"

	var _time: float = 0.0
	var _tiles: Array[Dictionary] = []

	func setup(
		origin: Vector3,
		rows: int,
		cols: int,
		tile_size: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_rows = maxi(2, rows)
		_cols = maxi(2, cols)
		_tile_size = clampf(tile_size, 1.4, 6.0)
		_tile_thickness = clampf(float(cfg.get("tile_thickness", 0.42)), 0.25, 0.90)
		_gap = clampf(float(cfg.get("gap", 0.36)), 0.12, 1.60)
		_reset_time = maxf(0.8, float(cfg.get("reset_time", 2.8)))
		_theme = ThemeFactory._norm_theme(theme)

		position = _origin
		rotation_degrees = Vector3(0.0, yaw_deg, 0.0)

		var seed_val: int = int(cfg.get("seed", 1))
		var solid_grid := _generate_solid_grid(_rows, _cols, seed_val)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.32, 0.55)
		var step: float = _tile_size + _gap

		for r in range(_rows):
			for c in range(_cols):
				var is_solid: bool = bool(solid_grid[r][c])
				var local_x: float = (float(c) - float(_cols - 1) * 0.5) * step
				var local_z: float = -float(r) * step
				var base_pos := Vector3(local_x, -_tile_thickness * 0.5, local_z)

				var body := AnimatableBody3D.new()
				body.name = "Tile_R%d_C%d_%s" % [r, c, "Solid" if is_solid else "Fake"]
				body.sync_to_physics = false
				body.collision_layer = 1
				body.collision_mask = 0
				body.position = base_pos
				var pmat := PhysicsMaterial.new()
				pmat.friction = 0.85
				pmat.bounce = 0.05
				body.physics_material_override = pmat
				add_child(body)

				var col_shape := CollisionShape3D.new()
				var box := BoxShape3D.new()
				box.size = Vector3(_tile_size, _tile_thickness, _tile_size)
				col_shape.shape = box
				body.add_child(col_shape)

				var deck_size := Vector3(_tile_size, _tile_thickness, _tile_size)
				var deck_vis := ThemeFactory.make_deck_visual(_theme, deck_size)
				body.add_child(deck_vis)

				# Corner rivets / trim caps for silhouette readability
				var half_t := _tile_size * 0.5 - 0.14
				for sx in [-1.0, 1.0]:
					for sz in [-1.0, 1.0]:
						ThemeFactory._add_mesh(
							body,
							ThemeFactory._cyl(0.09, 0.11, _tile_thickness + 0.06, 10),
							trim_mat,
							Vector3(sx * half_t, 0.0, sz * half_t)
						)

				var seam_mat: StandardMaterial3D = null
				if not is_solid:
					# Subtle under-lip tell glow that flashes crimson when triggered
					seam_mat = _make_dynamic_mat(
						Color(1.0, 0.55, 0.16),
						0.25,
						0.20,
						Color(1.0, 0.45, 0.12),
						0.45
					)
					ThemeFactory._add_mesh(
						body,
						MeshKit.make_beveled_box(
							Vector3(_tile_size * 0.84, 0.06, _tile_size * 0.84),
							0.02
						),
						seam_mat,
						Vector3(0.0, -_tile_thickness * 0.5 - 0.02, 0.0),
						Vector3.ZERO,
						Vector3.ONE,
						false
					)

				var flip_axis := Vector3(1.0, 0.0, 0.0) if ((r + c) % 2 == 0) else Vector3(0.0, 0.0, 1.0)
				var flip_sign: float = 1.0 if ((r * 3 + c) % 2 == 0) else -1.0

				_tiles.append({
					"row": r,
					"col": c,
					"solid": is_solid,
					"body": body,
					"collider": col_shape,
					"seam_mat": seam_mat,
					"base_pos": base_pos,
					"phase": float(r) * 1.13 + float(c) * 2.07,
					"wobble_freq": 3.4 + float((r + c) % 3) * 0.45,
					"flip_axis": flip_axis,
					"flip_sign": flip_sign,
					"state": 0, # 0 = intact, 1 = flipping/dropped, 2 = resetting
					"timer": 0.0,
					"flip_angle": 0.0,
				})

	static func _generate_solid_grid(rows: int, cols: int, seed_val: int) -> Array:
		var grid: Array = []
		for _r in range(rows):
			var row_arr: Array[bool] = []
			row_arr.resize(cols)
			row_arr.fill(false)
			grid.append(row_arr)

		var rng := RandomNumberGenerator.new()
		rng.seed = seed_val * 7919 + rows * 31 + cols * 17

		var cur_col: int = rng.randi_range(0, cols - 1)
		grid[0][cur_col] = true

		for r in range(1, rows):
			# Step 4-connectedly: optionally shift horizontally on row r-1, then step forward into row r
			var shift: int = rng.randi_range(-1, 1)
			var next_col: int = clampi(cur_col + shift, 0, cols - 1)
			if next_col != cur_col:
				# Guarantee horizontal bridge so path is strictly edge-connected
				grid[r - 1][next_col] = true
			cur_col = next_col
			grid[r][cur_col] = true

		# Ensure at least one fake tile per row (when cols >= 2) and optional extra solid variety when cols >= 4
		for r in range(rows):
			var solid_count := 0
			for c in range(cols):
				if grid[r][c]:
					solid_count += 1
			if solid_count >= cols and cols >= 2:
				# Free one non-essential column if all became solid
				for c in range(cols):
					if c != cur_col:
						grid[r][c] = false
						break
		return grid

	func _physics_process(delta: float) -> void:
		_time += delta
		var player := _resolve_player()
		var player_bodies: Array[RigidBody3D] = []
		var fallback_pos := Vector3(INF, INF, INF)
		if is_instance_valid(player):
			player_bodies = _get_active_bodies(player)
			fallback_pos = _get_player_pos(player)

		var half_xy: float = _tile_size * 0.5 + 0.28
		var target_flip_rad: float = deg_to_rad(85.0)

		for i in range(_tiles.size()):
			var td: Dictionary = _tiles[i]
			if bool(td["solid"]):
				continue

			var body: AnimatableBody3D = td["body"]
			var col: CollisionShape3D = td["collider"]
			var seam_mat: StandardMaterial3D = td["seam_mat"]
			var base_pos: Vector3 = td["base_pos"]
			var state: int = int(td["state"])

			if state == 0:
				# Subtle rhythmic wobble tell on fake tiles
				var w_phase: float = _time * float(td["wobble_freq"]) + float(td["phase"])
				var wobble_x: float = sin(w_phase) * deg_to_rad(2.6)
				var wobble_z: float = cos(w_phase * 0.85) * deg_to_rad(2.1)
				body.transform = Transform3D(
					Basis.from_euler(Vector3(wobble_x, 0.0, wobble_z)).orthonormalized(),
					base_pos + Vector3(0.0, sin(w_phase * 2.0) * 0.015, 0.0)
				)
				if seam_mat != null:
					seam_mat.emission = Color(1.0, 0.52, 0.14)
					seam_mat.emission_energy_multiplier = 0.35 + 0.30 * (0.5 + 0.5 * sin(w_phase * 1.5))

				# Check if player stepped on this fake tile
				var stepped := false
				if not player_bodies.is_empty():
					for rb in player_bodies:
						var lp := to_local(rb.global_position)
						var dx := absf(lp.x - base_pos.x)
						var dz := absf(lp.z - base_pos.z)
						var dy := lp.y - (base_pos.y + _tile_thickness * 0.5)
						if dx <= half_xy and dz <= half_xy and dy >= -0.35 and dy <= 1.45:
							stepped = true
							break
				elif fallback_pos.is_finite():
					var lp := to_local(fallback_pos)
					var dx := absf(lp.x - base_pos.x)
					var dz := absf(lp.z - base_pos.z)
					var dy := lp.y - (base_pos.y + _tile_thickness * 0.5)
					if dx <= half_xy and dz <= half_xy and dy >= -0.35 and dy <= 1.65:
						stepped = true

				if stepped:
					td["state"] = 1
					td["timer"] = 0.0
					col.disabled = true
					if seam_mat != null:
						seam_mat.emission = Color(1.0, 0.12, 0.08)
						seam_mat.emission_energy_multiplier = 3.2
					# Wake player bodies so they drop cleanly through the flipped tile
					for rb in player_bodies:
						rb.sleeping = false
						rb.linear_velocity.y = minf(rb.linear_velocity.y, -1.8)
					var am := get_node_or_null("/root/AudioManager")
					if am != null and am.has_method("play_patrol_bonk"):
						am.call("play_patrol_bonk")

			elif state == 1:
				var t_elapsed: float = float(td["timer"]) + delta
				td["timer"] = t_elapsed
				var flip_frac: float = clampf(t_elapsed / 0.16, 0.0, 1.0)
				var eased: float = 1.0 - pow(1.0 - flip_frac, 3.0)
				var ang: float = eased * target_flip_rad * float(td["flip_sign"])
				td["flip_angle"] = ang
				var axis: Vector3 = td["flip_axis"]
				var drop_y: float = -0.38 * eased
				body.transform = Transform3D(
					Basis(axis, ang).orthonormalized(),
					base_pos + Vector3(0.0, drop_y, 0.0)
				)
				if seam_mat != null:
					seam_mat.emission_energy_multiplier = lerpf(3.2, 0.4, clampf(t_elapsed / _reset_time, 0.0, 1.0))

				if t_elapsed >= _reset_time:
					td["state"] = 2
					td["timer"] = 0.0

			else:
				var r_elapsed: float = float(td["timer"]) + delta
				td["timer"] = r_elapsed
				var r_frac: float = clampf(r_elapsed / 0.42, 0.0, 1.0)
				var smooth: float = r_frac * r_frac * (3.0 - 2.0 * r_frac)
				var ang: float = lerpf(float(td["flip_angle"]), 0.0, smooth)
				var axis: Vector3 = td["flip_axis"]
				var drop_y: float = lerpf(-0.38, 0.0, smooth)
				body.transform = Transform3D(
					Basis(axis, ang).orthonormalized(),
					base_pos + Vector3(0.0, drop_y, 0.0)
				)
				if r_frac >= 1.0:
					td["state"] = 0
					td["timer"] = 0.0
					td["flip_angle"] = 0.0
					col.disabled = false

	func reset_platform() -> void:
		_time = 0.0
		for i in range(_tiles.size()):
			var td: Dictionary = _tiles[i]
			td["state"] = 0
			td["timer"] = 0.0
			td["flip_angle"] = 0.0
			var body: AnimatableBody3D = td["body"]
			var col: CollisionShape3D = td["collider"]
			body.transform = Transform3D(Basis.IDENTITY, td["base_pos"])
			col.disabled = false

	func is_point_safe(world_pos: Vector3) -> bool:
		var lp := to_local(world_pos)
		var half_t := _tile_size * 0.5
		for td in _tiles:
			if not bool(td["solid"]):
				continue
			var bp: Vector3 = td["base_pos"]
			if absf(lp.x - bp.x) <= half_t and absf(lp.z - bp.z) <= half_t:
				if lp.y >= bp.y - 0.5 and lp.y <= bp.y + 3.0:
					return true
		return false


# ==============================================================================
# 12. UPDRAFT TORNADO / AIR-VENT VORTEX
# ==============================================================================

class UpdraftVortexObstacle extends ExpansionObstacleBaseD:
	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 3.8
	var _height: float = 16.0
	var _lift_speed: float = 14.5
	var _swirl_speed: float = 3.4
	var _theme: String = "mars"

	var _time: float = 0.0
	var _fan_rotor: Node3D = null
	var _rings: Array[Dictionary] = []
	var _ribbon_pivot: Node3D = null

	func setup(
		origin: Vector3,
		radius: float,
		height: float,
		lift_speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_radius = clampf(radius, 1.8, 12.0)
		_height = clampf(height, 4.0, 48.0)
		_lift_speed = clampf(lift_speed, 5.0, 32.0)
		_swirl_speed = clampf(float(cfg.get("swirl_speed", 3.4)), 0.0, 10.0)
		_theme = ThemeFactory._norm_theme(theme)

		position = _origin

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.34)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.68)
		var core_col: Color = pal["glow"]
		var wind_col := core_col.lerp(Color(0.84, 0.96, 1.0), 0.58)

		# 1. Grounded swirling base vent (-2.5m embed so never floats)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var base_ground_y := _origin.y
		if ground_fn is Callable and (ground_fn as Callable).is_valid():
			base_ground_y = minf(_origin.y, _sample_ground_y(ground_fn as Callable, _origin.x, _origin.z, _origin.y))
		var embed_bottom_y := (base_ground_y - 2.5) - _origin.y
		var vent_h := maxf(2.6, 0.32 - embed_bottom_y)

		var vent_root := Node3D.new()
		vent_root.name = "VentBase"
		add_child(vent_root)

		ThemeFactory._add_mesh(
			vent_root,
			ThemeFactory._cyl(_radius * 1.05, _radius * 1.15, vent_h, 24),
			under_mat,
			Vector3(0.0, embed_bottom_y + vent_h * 0.5, 0.0)
		)
		ThemeFactory._add_mesh(
			vent_root,
			MeshKit.make_torus(_radius * 1.02, 0.28, 28, 12),
			body_mat,
			Vector3(0.0, 0.26, 0.0)
		)
		ThemeFactory._add_mesh(
			vent_root,
			MeshKit.make_torus(_radius * 0.84, 0.12, 24, 10),
			trim_mat,
			Vector3(0.0, 0.34, 0.0)
		)

		var glow_grate_mat := _make_dynamic_mat(wind_col, 0.20, 0.10, core_col, 1.4, 0.85)
		ThemeFactory._add_mesh(
			vent_root,
			ThemeFactory._cyl(_radius * 0.80, _radius * 0.80, 0.08, 24),
			glow_grate_mat,
			Vector3(0.0, 0.10, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# Spinning turbine blades inside the vent
		_fan_rotor = Node3D.new()
		_fan_rotor.name = "TurbineRotor"
		_fan_rotor.position = Vector3(0.0, 0.18, 0.0)
		add_child(_fan_rotor)
		ThemeFactory._add_mesh(_fan_rotor, ThemeFactory._cyl(0.45, 0.52, 0.24, 14), trim_mat)
		var blade_mesh := MeshKit.make_beveled_box(Vector3(_radius * 0.78, 0.06, 0.34), 0.02)
		for b in range(6):
			var ang := float(b) * (TAU / 6.0)
			var blade_holder := Node3D.new()
			blade_holder.rotation.y = ang
			_fan_rotor.add_child(blade_holder)
			ThemeFactory._add_mesh(
				blade_holder,
				blade_mesh,
				body_mat,
				Vector3(_radius * 0.42, 0.0, 0.0),
				Vector3(20.0, 0.0, 0.0)
			)

		# Orthonormal static collider for the base vent lip
		var base_col_body := StaticBody3D.new()
		base_col_body.name = "VentBaseCollider"
		base_col_body.collision_layer = 1
		base_col_body.collision_mask = 0
		add_child(base_col_body)
		var base_col := CollisionShape3D.new()
		var base_cyl := CylinderShape3D.new()
		base_cyl.radius = _radius * 1.04
		base_cyl.height = 0.44
		base_col.shape = base_cyl
		base_col.position = Vector3(0.0, -0.04, 0.0)
		base_col_body.add_child(base_col)

		# 2. Six animated rising translucent spiral wind rings
		var ring_count := 6
		for i in range(ring_count):
			var r_mat := _make_dynamic_mat(wind_col, 0.18, 0.05, wind_col, 1.25, 0.44)
			var ring_node := Node3D.new()
			ring_node.name = "WindRing_%d" % i
			add_child(ring_node)

			var ring_r := _radius * 0.78
			ThemeFactory._add_mesh(
				ring_node,
				MeshKit.make_torus(ring_r, 0.11, 24, 10),
				r_mat,
				Vector3.ZERO,
				Vector3(8.0, 0.0, 0.0),
				Vector3.ONE,
				false
			)
			# Small trailing spiral wisp arc attached to ring
			ThemeFactory._add_mesh(
				ring_node,
				ThemeFactory._cap(0.14, _radius * 0.55, 10),
				r_mat,
				Vector3(ring_r * 0.92, 0.22, 0.0),
				Vector3(0.0, 0.0, 68.0),
				Vector3.ONE,
				false
			)
			_rings.append({
				"node": ring_node,
				"mat": r_mat,
				"phase": float(i) / float(ring_count),
				"spin_dir": 1.0 if (i % 2 == 0) else -0.85,
			})

		# 3. Spinning helical dust/cloud ribbons around the vortex column
		_ribbon_pivot = Node3D.new()
		_ribbon_pivot.name = "DustRibbons"
		add_child(_ribbon_pivot)
		var ribbon_mat := _make_dynamic_mat(
			Color(0.95, 0.97, 1.0).lerp(pal["accent"], 0.25),
			0.40,
			0.0,
			wind_col,
			0.65,
			0.30
		)
		var ribbon_strands := 4
		var segs_per_strand := 8
		for s in range(ribbon_strands):
			var base_ang := float(s) * (TAU / float(ribbon_strands))
			for k in range(segs_per_strand):
				var frac := (float(k) + 0.5) / float(segs_per_strand)
				var y_pos := frac * _height
				var spiral_ang := base_ang + frac * TAU * 1.4
				var r_cur := lerpf(_radius * 0.48, _radius * 0.96, frac)
				var pos := Vector3(cos(spiral_ang) * r_cur, y_pos, sin(spiral_ang) * r_cur)
				var wisp_len := maxf(0.9, (_height / float(segs_per_strand)) * 0.72)
				ThemeFactory._add_mesh(
					_ribbon_pivot,
					ThemeFactory._cap(0.16 + frac * 0.14, wisp_len, 10),
					ribbon_mat,
					pos,
					Vector3(18.0, -rad_to_deg(spiral_ang), 28.0),
					Vector3.ONE,
					false
				)

	func _physics_process(delta: float) -> void:
		_time += delta

		if _fan_rotor != null:
			_fan_rotor.rotation.y += delta * 7.5
		if _ribbon_pivot != null:
			_ribbon_pivot.rotation.y += delta * 2.2

		# Animate rising wind rings
		var rise_rate := maxf(0.28, _lift_speed / maxf(4.0, _height) * 0.72)
		for rd in _rings:
			var frac := fposmod(float(rd["phase"]) + _time * rise_rate, 1.0)
			var r_node: Node3D = rd["node"]
			var r_mat: StandardMaterial3D = rd["mat"]
			r_node.position = Vector3(0.0, 0.45 + frac * (_height - 0.5), 0.0)
			r_node.rotation.y = _time * 2.8 * float(rd["spin_dir"]) + frac * TAU
			var radial_scale := lerpf(0.62, 1.24, frac)
			r_node.scale = Vector3(radial_scale, 1.0, radial_scale)
			var fade := sin(frac * PI)
			r_mat.albedo_color.a = clampf(0.10 + 0.44 * fade, 0.05, 0.58)
			r_mat.emission_energy_multiplier = 0.6 + 1.15 * fade

		# Apply smooth updraft + gentle spiral to any player inside the cylinder
		var player := _resolve_player()
		if not is_instance_valid(player):
			return

		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				var rel := rb.global_position - global_position
				if rel.y < -0.55 or rel.y > _height + 0.85:
					continue
				var horiz := Vector3(rel.x, 0.0, rel.z)
				var dist := horiz.length()
				if dist > _radius:
					continue

				rb.sleeping = false
				var radial_falloff := clampf(1.0 - (dist / _radius) * 0.35, 0.55, 1.0)
				# Soft taper in the top 15% so player crests cleanly onto upper ledges
				var top_taper := 1.0
				if rel.y > _height * 0.85:
					top_taper = clampf((_height + 0.85 - rel.y) / maxf(1.0, _height * 0.15 + 0.85), 0.25, 1.0)

				var desired_vy := _lift_speed * radial_falloff * top_taper
				var vel := rb.linear_velocity
				var lift_blend := clampf(delta * 6.5, 0.0, 0.45)
				vel.y = lerpf(vel.y, maxf(vel.y, desired_vy), lift_blend)

				# Gentle spiral swirl + mild centering without trapping player
				if dist > 0.25:
					var dir_out := horiz / dist
					var tangent := Vector3(-dir_out.z, 0.0, dir_out.x)
					vel += tangent * (_swirl_speed * delta * 2.2)
					if dist > _radius * 0.68:
						vel -= dir_out * (2.6 * delta)

				if vel.length() > 34.0:
					vel = vel.normalized() * 34.0
				rb.linear_velocity = vel
		elif player is CharacterBody3D:
			var cb := player as CharacterBody3D
			var rel := cb.global_position - global_position
			var horiz := Vector3(rel.x, 0.0, rel.z)
			if rel.y >= -0.55 and rel.y <= _height + 0.85 and horiz.length() <= _radius:
				cb.velocity.y = lerpf(cb.velocity.y, _lift_speed, clampf(delta * 6.5, 0.0, 0.45))

	func reset_platform() -> void:
		_time = 0.0

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


# ==============================================================================
# 13. PNEUMATIC MOUSETRAP FLIPPER
# ==============================================================================

class FlipperTrapObstacle extends ExpansionObstacleBaseD:
	const STATE_ARMED := 0
	const STATE_TELEGRAPH := 1
	const STATE_SNAP := 2
	const STATE_HOLD := 3
	const STATE_RESET := 4
	const STATE_COOLDOWN := 5

	var _origin: Vector3 = Vector3.ZERO
	var _plate_size: Vector2 = Vector2(3.6, 4.2)
	var _plate_thickness: float = 0.34
	var _launch_dir_local: Vector3 = Vector3(0.0, 0.928, -0.371)
	var _launch_speed: float = 18.0
	var _telegraph_sec: float = 0.42
	var _snap_angle_rad: float = deg_to_rad(58.0)
	var _deal_damage: bool = false
	var _theme: String = "volcano"

	var _state: int = STATE_ARMED
	var _timer: float = 0.0
	var _time: float = 0.0
	var _launched_this_cycle: bool = false

	var _plate_body: AnimatableBody3D = null
	var _hinge_local_pos: Vector3 = Vector3.ZERO
	var _plate_offset_from_hinge: Vector3 = Vector3.ZERO
	var _springs: Array[Node3D] = []
	var _coil_mat: StandardMaterial3D = null
	var _flash_mat: StandardMaterial3D = null
	var _base_glow_col: Color = Color(1.0, 0.48, 0.12)

	func setup(
		origin: Vector3,
		plate_size: Vector2,
		launch_dir: Vector3,
		launch_speed: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_plate_size = Vector2(clampf(plate_size.x, 1.6, 8.0), clampf(plate_size.y, 1.6, 9.0))
		_launch_speed = clampf(launch_speed, 6.0, 34.0)
		_telegraph_sec = clampf(float(cfg.get("telegraph_sec", 0.42)), 0.15, 1.5)
		_deal_damage = bool(cfg.get("deal_damage", false))
		_theme = ThemeFactory._norm_theme(theme)

		var yaw_deg: float = float(cfg.get("yaw_deg", 0.0))
		position = _origin
		rotation_degrees = Vector3(0.0, yaw_deg, 0.0)

		var world_dir := launch_dir
		if not world_dir.is_finite() or world_dir.length_squared() < 1e-5:
			world_dir = Vector3(0.0, 1.0, -0.4)
		world_dir = world_dir.normalized()
		# Convert requested world launch_dir into local space so yaw_deg works cleanly
		_launch_dir_local = (Basis.from_euler(Vector3(0.0, deg_to_rad(-yaw_deg), 0.0)) * world_dir).normalized()

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_base_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.62, 0.32)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.28, 0.66)
		var hazard_dark := ThemeFactory._mat(Color(0.11, 0.11, 0.13), 0.50, 0.22)
		var hazard_bright := ThemeFactory._mat(Color(1.0, 0.72, 0.10), 0.35, 0.15)
		_coil_mat = _make_dynamic_mat(_base_glow_col, 0.22, 0.55, _base_glow_col, 1.35)
		_flash_mat = _make_dynamic_mat(pal["accent"], 0.32, 0.25, _base_glow_col, 0.35)

		# 1. Grounded recessed base frame (-2.2m embed so never floats)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var base_ground_y := _origin.y
		if ground_fn is Callable and (ground_fn as Callable).is_valid():
			base_ground_y = minf(_origin.y, _sample_ground_y(ground_fn as Callable, _origin.x, _origin.z, _origin.y))
		var embed_bottom_y := (base_ground_y - 2.2) - _origin.y
		var frame_h := maxf(2.2, -0.04 - embed_bottom_y)

		var base_root := Node3D.new()
		base_root.name = "FlipperBase"
		add_child(base_root)

		ThemeFactory._add_mesh(
			base_root,
			MeshKit.make_beveled_box(
				Vector3(_plate_size.x + 0.52, frame_h, _plate_size.y + 0.52),
				0.09
			),
			under_mat,
			Vector3(0.0, embed_bottom_y + frame_h * 0.5, 0.0)
		)
		# Hinge axle bar along the -Z edge (so flipping +X rotates the +Z end UP and flings toward -Z)
		_hinge_local_pos = Vector3(0.0, 0.12, -_plate_size.y * 0.48)
		_plate_offset_from_hinge = Vector3(0.0, _plate_thickness * 0.5, _plate_size.y * 0.48)
		ThemeFactory._add_mesh(
			base_root,
			ThemeFactory._cyl(0.18, 0.18, _plate_size.x + 0.44, 14),
			trim_mat,
			_hinge_local_pos,
			Vector3(0.0, 0.0, 90.0)
		)

		# 2. Glowing coil springs underneath the plate
		var spring_x := _plate_size.x * 0.32
		var spring_z_front := _plate_size.y * 0.26
		var spring_z_mid := -_plate_size.y * 0.08
		for sx in [-spring_x, spring_x]:
			for sz in [spring_z_mid, spring_z_front]:
				var sp_root := Node3D.new()
				sp_root.name = "CoilSpring"
				sp_root.position = Vector3(sx, 0.0, sz)
				base_root.add_child(sp_root)
				for ring_i in range(4):
					ThemeFactory._add_mesh(
						sp_root,
						MeshKit.make_torus(0.24, 0.055, 16, 8),
						_coil_mat,
						Vector3(0.0, 0.06 + float(ring_i) * 0.09, 0.0)
					)
				_springs.append(sp_root)

		# 3. Hinged beveled hazard-striped floor plate (AnimatableBody3D, Jolt-safe)
		_plate_body = AnimatableBody3D.new()
		_plate_body.name = "FlipperPlate"
		_plate_body.sync_to_physics = false
		_plate_body.collision_layer = 1
		_plate_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.78
		pmat.bounce = 0.12
		_plate_body.physics_material_override = pmat
		add_child(_plate_body)

		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(_plate_size.x, _plate_thickness, _plate_size.y)
		col.shape = box
		_plate_body.add_child(col)

		# Main beveled plate + glowing border trim
		ThemeFactory._add_mesh(
			_plate_body,
			MeshKit.make_beveled_box(Vector3(_plate_size.x, _plate_thickness, _plate_size.y), 0.08),
			body_mat
		)
		ThemeFactory._add_mesh(
			_plate_body,
			MeshKit.make_beveled_box(
				Vector3(_plate_size.x * 0.90, 0.06, _plate_size.y * 0.90),
				0.02
			),
			_flash_mat,
			Vector3(0.0, _plate_thickness * 0.5 + 0.01, 0.0)
		)

		# Bold hazard stripes across the top surface
		var stripe_count := 5
		var stripe_z_step := (_plate_size.y * 0.78) / float(stripe_count)
		for si in range(stripe_count):
			var sz := -_plate_size.y * 0.39 + (float(si) + 0.5) * stripe_z_step
			var s_mat := hazard_bright if (si % 2 == 0) else hazard_dark
			ThemeFactory._add_mesh(
				_plate_body,
				MeshKit.make_beveled_box(Vector3(_plate_size.x * 0.80, 0.05, stripe_z_step * 0.56), 0.015),
				s_mat,
				Vector3(0.0, _plate_thickness * 0.5 + 0.04, sz)
			)

		_set_plate_pose(0.0, 0.0)

	func _set_plate_pose(angle_rad: float, jitter_y: float) -> void:
		# Rotate around +X by -angle_rad so the +Z side of the plate flips UPWARD (+Y)
		var rot_basis := Basis(Vector3.RIGHT, -angle_rad).orthonormalized()
		var center_pos := _hinge_local_pos + rot_basis * _plate_offset_from_hinge + Vector3(0.0, jitter_y, 0.0)
		_plate_body.transform = Transform3D(rot_basis, center_pos)

		# Stretch coil springs under the plate to match current lift
		var stretch_factor := clampf(1.0 + sin(angle_rad) * 4.2, 1.0, 5.0)
		for sp in _springs:
			var dist_from_hinge := clampf((sp.position.z - _hinge_local_pos.z) / maxf(0.5, _plate_size.y), 0.15, 1.0)
			sp.scale = Vector3(1.0, 1.0 + (stretch_factor - 1.0) * dist_from_hinge, 1.0)

	func _is_player_on_plate(player: Node3D) -> bool:
		var hx := _plate_size.x * 0.5 + 0.35
		var hz := _plate_size.y * 0.5 + 0.35
		var bodies := _get_active_bodies(player)
		if not bodies.is_empty():
			for rb in bodies:
				var lp := to_local(rb.global_position)
				if absf(lp.x) <= hx and absf(lp.z) <= hz and lp.y >= -0.35 and lp.y <= 2.3:
					return true
			return false
		var ppos := _get_player_pos(player)
		if ppos.is_finite():
			var lp := to_local(ppos)
			return absf(lp.x) <= hx and absf(lp.z) <= hz and lp.y >= -0.35 and lp.y <= 2.4
		return false

	func _physics_process(delta: float) -> void:
		_time += delta
		var player := _resolve_player()

		match _state:
			STATE_ARMED:
				_set_plate_pose(0.0, 0.0)
				_flash_mat.albedo_color = Color(0.92, 0.45, 0.14)
				_flash_mat.emission = _base_glow_col
				_flash_mat.emission_energy_multiplier = 0.35 + 0.25 * (0.5 + 0.5 * sin(_time * 4.0))
				_coil_mat.emission = _base_glow_col
				_coil_mat.emission_energy_multiplier = 1.25
				if is_instance_valid(player) and _is_player_on_plate(player):
					_state = STATE_TELEGRAPH
					_timer = 0.0
					_launched_this_cycle = false

			STATE_TELEGRAPH:
				_timer += delta
				var frac := clampf(_timer / _telegraph_sec, 0.0, 1.0)
				var jitter := sin(_time * 68.0) * (0.045 + 0.03 * frac)
				var micro_tilt := sin(_time * 54.0) * deg_to_rad(2.2)
				_set_plate_pose(maxf(0.0, micro_tilt), jitter)
				var blink := 0.5 + 0.5 * sin(_time * 42.0)
				var crimson := Color(1.0, 0.08, 0.06)
				_flash_mat.albedo_color = crimson
				_flash_mat.emission = crimson
				_flash_mat.emission_energy_multiplier = 1.8 + 2.4 * blink
				_coil_mat.emission = crimson
				_coil_mat.emission_energy_multiplier = 2.2 + 2.0 * blink
				if _timer >= _telegraph_sec:
					_state = STATE_SNAP
					_timer = 0.0

			STATE_SNAP:
				_timer += delta
				var frac := clampf(_timer / 0.13, 0.0, 1.0)
				var eased := 1.0 - pow(1.0 - frac, 3.0)
				_set_plate_pose(eased * _snap_angle_rad, 0.0)
				_flash_mat.emission = Color(1.0, 0.22, 0.08)
				_flash_mat.emission_energy_multiplier = 3.8

				if not _launched_this_cycle and is_instance_valid(player) and _is_player_on_plate(player):
					_launched_this_cycle = true
					var world_launch_dir := (global_transform.basis * _launch_dir_local).normalized()
					var launch_vel := world_launch_dir * _launch_speed
					_apply_player_knockback(
						player,
						launch_vel,
						global_position + Vector3(0.0, 0.45, 0.0),
						0.90,
						_deal_damage,
						self
					)
				if frac >= 1.0:
					_state = STATE_HOLD
					_timer = 0.0

			STATE_HOLD:
				_timer += delta
				_set_plate_pose(_snap_angle_rad, 0.0)
				_flash_mat.emission_energy_multiplier = lerpf(3.2, 0.9, clampf(_timer / 0.55, 0.0, 1.0))
				if _timer >= 0.55:
					_state = STATE_RESET
					_timer = 0.0

			STATE_RESET:
				_timer += delta
				var frac := clampf(_timer / 0.62, 0.0, 1.0)
				var smooth := frac * frac * (3.0 - 2.0 * frac)
				_set_plate_pose(lerpf(_snap_angle_rad, 0.0, smooth), 0.0)
				_flash_mat.emission = _base_glow_col
				_flash_mat.emission_energy_multiplier = 0.5
				_coil_mat.emission = _base_glow_col
				_coil_mat.emission_energy_multiplier = 1.1
				if frac >= 1.0:
					_state = STATE_COOLDOWN
					_timer = 0.0

			STATE_COOLDOWN:
				_timer += delta
				_set_plate_pose(0.0, 0.0)
				if _timer >= 0.35:
					_state = STATE_ARMED
					_timer = 0.0

	func reset_platform() -> void:
		_state = STATE_ARMED
		_timer = 0.0
		_launched_this_cycle = false
		_set_plate_pose(0.0, 0.0)

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


# ==============================================================================
# 14. 360° UNIVERSAL-JOINT TILT ARENA
# ==============================================================================

class TiltArenaObstacle extends ExpansionObstacleBaseD:
	var _origin: Vector3 = Vector3.ZERO
	var _radius: float = 6.8
	var _thickness: float = 0.58
	var _max_tilt_rad: float = deg_to_rad(26.0)
	var _response_speed: float = 2.6
	var _return_speed: float = 1.9
	var _theme: String = "olympus"

	var _tilt_x: float = 0.0
	var _tilt_z: float = 0.0
	var _vel_x: float = 0.0
	var _vel_z: float = 0.0

	var _disc_body: AnimatableBody3D = null
	var _ring_mat: StandardMaterial3D = null
	var _calm_col: Color = Color(0.35, 0.92, 1.0)

	func setup(
		origin: Vector3,
		radius: float,
		max_tilt_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_radius = clampf(radius, 3.0, 14.0)
		_thickness = clampf(float(cfg.get("thickness", 0.58)), 0.35, 1.10)
		_max_tilt_rad = deg_to_rad(clampf(max_tilt_deg, 8.0, 42.0))
		_response_speed = clampf(float(cfg.get("response_speed", 2.6)), 0.8, 7.0)
		_return_speed = clampf(float(cfg.get("return_speed", 1.9)), 0.5, 5.0)
		_theme = ThemeFactory._norm_theme(theme)

		position = _origin

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_calm_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.58, 0.34)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.25, 0.72)
		var accent_mat := ThemeFactory._mat(pal["accent"], 0.35, 0.30)
		var socket_glow := _make_dynamic_mat(_calm_col, 0.16, 0.25, _calm_col, 1.9)
		_ring_mat = _make_dynamic_mat(_calm_col, 0.20, 0.30, _calm_col, 1.25)

		# 1. Grounded central universal-joint pedestal (-3.0m embed)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var base_ground_y := _origin.y
		if ground_fn is Callable and (ground_fn as Callable).is_valid():
			base_ground_y = minf(_origin.y, _sample_ground_y(ground_fn as Callable, _origin.x, _origin.z, _origin.y))
		var ped_bottom_y := (base_ground_y - 3.0) - _origin.y
		var ped_top_y := -_thickness * 0.5 - 0.52
		var ped_h := maxf(2.4, ped_top_y - ped_bottom_y)

		var ped_root := Node3D.new()
		ped_root.name = "UniversalPedestal"
		add_child(ped_root)

		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_fluted_column(1.18, ped_h, 12, 24),
			under_mat,
			Vector3(0.0, ped_bottom_y + ped_h * 0.5, 0.0)
		)
		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_torus(1.24, 0.16, 24, 10),
			trim_mat,
			Vector3(0.0, ped_top_y, 0.0)
		)
		# Central glowing sphere-joint pivot
		ThemeFactory._add_mesh(
			ped_root,
			ThemeFactory._sphere(0.86, 22, 14),
			socket_glow,
			Vector3(0.0, -_thickness * 0.5 - 0.18, 0.0)
		)
		ThemeFactory._add_mesh(
			ped_root,
			MeshKit.make_torus(0.96, 0.10, 24, 10),
			trim_mat,
			Vector3(0.0, -_thickness * 0.5 - 0.18, 0.0)
		)

		# 2. Giant ornate circular disc (AnimatableBody3D, sync_to_physics = false, orthonormal collider)
		_disc_body = AnimatableBody3D.new()
		_disc_body.name = "TiltArenaDisc"
		_disc_body.sync_to_physics = false
		_disc_body.collision_layer = 1
		_disc_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.72
		pmat.bounce = 0.05
		_disc_body.physics_material_override = pmat
		add_child(_disc_body)

		var col := CollisionShape3D.new()
		var cyl_shape := CylinderShape3D.new()
		cyl_shape.radius = _radius
		cyl_shape.height = _thickness
		col.shape = cyl_shape
		_disc_body.add_child(col)

		# Main circular slab + chamfered underside
		ThemeFactory._add_mesh(
			_disc_body,
			ThemeFactory._cyl(_radius, _radius * 0.94, _thickness, 36),
			body_mat
		)
		# Outer ornate torus rim
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_torus(_radius - 0.08, 0.20, 36, 12),
			trim_mat,
			Vector3(0.0, _thickness * 0.34, 0.0)
		)
		# Mid decorative ring & glowing balance indicator ring
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_torus(_radius * 0.58, 0.09, 28, 10),
			accent_mat,
			Vector3(0.0, _thickness * 0.5 + 0.02, 0.0)
		)
		ThemeFactory._add_mesh(
			_disc_body,
			MeshKit.make_torus(_radius * 0.24, 0.11, 24, 10),
			_ring_mat,
			Vector3(0.0, _thickness * 0.5 + 0.03, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		# 8 radial spokes for clear visual tilt & rotation cues
		var spoke_mesh := MeshKit.make_beveled_box(Vector3(_radius * 0.72, 0.07, 0.26), 0.02)
		for i in range(8):
			var ang := float(i) * (TAU / 8.0)
			ThemeFactory._add_mesh(
				_disc_body,
				spoke_mesh,
				trim_mat,
				Vector3(cos(ang) * _radius * 0.58, _thickness * 0.5 + 0.01, sin(ang) * _radius * 0.58),
				Vector3(0.0, -rad_to_deg(ang), 0.0)
			)

	func _physics_process(delta: float) -> void:
		var target_x: float = 0.0
		var target_z: float = 0.0
		var occupied := false

		var player := _resolve_player()
		if is_instance_valid(player):
			var weight_mult := _get_weight_multiplier(player)
			var bodies := _get_active_bodies(player)
			var sum_x := 0.0
			var sum_z := 0.0
			var total_w := 0.0

			if not bodies.is_empty():
				for idx in range(bodies.size()):
					var rb := bodies[idx]
					var lp := to_local(rb.global_position)
					var horiz_r := Vector2(lp.x, lp.z).length()
					if horiz_r <= _radius + 0.65 and lp.y >= -_radius * 0.65 and lp.y <= _radius * 0.75 + 2.6:
						# Torso = 1.0, 3rd leg pieces amplified by weight_mult
						var w: float = 1.0 if idx == 0 else (0.55 * weight_mult)
						sum_x += lp.x * w
						sum_z += lp.z * w
						total_w += w
			else:
				var ppos := _get_player_pos(player)
				if ppos.is_finite():
					var lp := to_local(ppos)
					if Vector2(lp.x, lp.z).length() <= _radius + 0.65 and lp.y >= -2.5 and lp.y <= 3.5:
						sum_x = lp.x * weight_mult
						sum_z = lp.z * weight_mult
						total_w = weight_mult

			if total_w > 0.001:
				occupied = true
				var avg_x := sum_x / total_w
				var avg_z := sum_z / total_w
				var eff_scale := clampf(0.85 + 0.25 * weight_mult, 0.85, 1.45)
				var norm_x := clampf((avg_x / maxf(1.0, _radius * 0.78)) * eff_scale, -1.0, 1.0)
				var norm_z := clampf((avg_z / maxf(1.0, _radius * 0.78)) * eff_scale, -1.0, 1.0)
				# Right-hand rule: +Z tips down with +rot_x; +X tips down with -rot_z
				var raw_tilt := Vector2(norm_z, -norm_x)
				if raw_tilt.length() > 1.0:
					raw_tilt = raw_tilt.normalized()
				target_x = raw_tilt.x * _max_tilt_rad
				target_z = raw_tilt.y * _max_tilt_rad

		# Smooth spring-damper integration
		var stiffness: float = _response_speed * 5.2 if occupied else _return_speed * 4.2
		var damping: float = 4.6 if occupied else 3.8
		_vel_x += (target_x - _tilt_x) * stiffness * delta
		_vel_z += (target_z - _tilt_z) * stiffness * delta
		var damp_fac := exp(-damping * delta)
		_vel_x *= damp_fac
		_vel_z *= damp_fac
		_tilt_x += _vel_x * delta
		_tilt_z += _vel_z * delta

		# Clamp total 360° tilt magnitude cleanly
		var tilt_vec := Vector2(_tilt_x, _tilt_z)
		if tilt_vec.length() > _max_tilt_rad:
			tilt_vec = tilt_vec.normalized() * _max_tilt_rad
			_tilt_x = tilt_vec.x
			_tilt_z = tilt_vec.y

		_disc_body.transform = Transform3D(
			Basis.from_euler(Vector3(_tilt_x, 0.0, _tilt_z)).orthonormalized(),
			Vector3.ZERO
		)

		# Color-code center balance ring based on tilt intensity
		if _ring_mat != null:
			var frac := clampf(tilt_vec.length() / maxf(0.01, _max_tilt_rad), 0.0, 1.0)
			var col := _calm_col.lerp(Color(1.0, 0.24, 0.08), frac)
			_ring_mat.albedo_color = col
			_ring_mat.emission = col
			_ring_mat.emission_energy_multiplier = 1.1 + 1.8 * frac

	func reset_platform() -> void:
		_tilt_x = 0.0
		_tilt_z = 0.0
		_vel_x = 0.0
		_vel_z = 0.0
		if _disc_body != null:
			_disc_body.transform = Transform3D.IDENTITY

	func is_point_safe(world_pos: Vector3) -> bool:
		var lp := to_local(world_pos)
		var tilt_mag := Vector2(_tilt_x, _tilt_z).length()
		return Vector2(lp.x, lp.z).length() <= _radius * 0.65 and tilt_mag < deg_to_rad(14.0) and lp.y >= -1.0 and lp.y <= 3.0


# ==============================================================================
# 15. SWEEPING LASER / FLAME-JET BEAM
# ==============================================================================

class LaserBeamSweeperObstacle extends ExpansionObstacleBaseD:
	var _origin: Vector3 = Vector3.ZERO
	var _beam_length: float = 10.5
	var _speed_rad: float = 1.45
	var _height_offset: float = 0.72
	var _dual_beams: bool = true
	var _beam_radius: float = 0.22
	var _zap_speed: float = 16.5
	var _hit_cooldown_duration: float = 0.85
	var _phase: float = 0.0
	var _theme: String = "tokyo"

	var _angle: float = 0.0
	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _flash_timer: float = 0.0

	var _emitter_pivot: Node3D = null
	var _core_mat: StandardMaterial3D = null
	var _aura_mat: StandardMaterial3D = null
	var _beam_col: Color = Color(1.0, 0.14, 0.72)

	func setup(
		origin: Vector3,
		beam_length: float,
		speed_rad: float,
		height_offset: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_beam_length = clampf(beam_length, 2.5, 24.0)
		_speed_rad = speed_rad if is_finite(speed_rad) else 1.45
		if bool(cfg.get("reverse", false)):
			_speed_rad = -absf(_speed_rad)
		_height_offset = maxf(0.25, height_offset)
		_dual_beams = bool(cfg.get("dual_beams", true))
		_beam_radius = clampf(float(cfg.get("beam_radius", 0.22)), 0.12, 0.48)
		_zap_speed = clampf(float(cfg.get("zap_speed", 16.5)), 6.0, 30.0)
		_hit_cooldown_duration = maxf(0.30, float(cfg.get("hit_cooldown", 0.85)))
		_phase = float(cfg.get("phase", 0.0))
		_theme = ThemeFactory._norm_theme(theme)

		position = _origin
		_angle = _phase

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_beam_col = _theme_gate_beam_color(_theme, pal)
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.60, 0.34)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.24, 0.72)

		_core_mat = _make_dynamic_mat(Color(1.0, 0.98, 0.96), 0.10, 0.0, _beam_col.lerp(Color.WHITE, 0.55), 4.2)
		_aura_mat = _make_dynamic_mat(_beam_col, 0.15, 0.0, _beam_col, 2.4, 0.42)

		# 1. Grounded emitter turret (-2.5m embed so never floats)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var base_ground_y := _origin.y
		if ground_fn is Callable and (ground_fn as Callable).is_valid():
			base_ground_y = minf(_origin.y, _sample_ground_y(ground_fn as Callable, _origin.x, _origin.z, _origin.y))
		var ped_bottom_y := (base_ground_y - 2.5) - _origin.y
		var ped_top_y := _height_offset + 0.52
		var ped_h := maxf(2.6, ped_top_y - ped_bottom_y)

		var turret_base := Node3D.new()
		turret_base.name = "EmitterTurret"
		add_child(turret_base)

		ThemeFactory._add_mesh(
			turret_base,
			MeshKit.make_fluted_column(0.76, ped_h, 12, 22),
			under_mat,
			Vector3(0.0, ped_bottom_y + ped_h * 0.5, 0.0)
		)
		ThemeFactory._add_mesh(
			turret_base,
			ThemeFactory._cyl(0.88, 1.02, 0.48, 18),
			body_mat,
			Vector3(0.0, 0.20, 0.0)
		)
		ThemeFactory._add_mesh(
			turret_base,
			MeshKit.make_torus(0.88, 0.09, 22, 10),
			trim_mat,
			Vector3(0.0, _height_offset - 0.36, 0.0)
		)
		# Glowing energy core orb atop turret
		ThemeFactory._add_mesh(
			turret_base,
			ThemeFactory._sphere(0.46, 18, 12),
			_core_mat,
			Vector3(0.0, ped_top_y + 0.20, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
		ThemeFactory._add_mesh(
			turret_base,
			MeshKit.make_torus(0.60, 0.06, 20, 8),
			_aura_mat,
			Vector3(0.0, ped_top_y + 0.20, 0.0),
			Vector3(32.0, 0.0, 0.0),
			Vector3.ONE,
			false
		)

		# Orthonormal static collider for turret hub
		var hub_body := StaticBody3D.new()
		hub_body.name = "TurretHubCollider"
		hub_body.collision_layer = 1
		hub_body.collision_mask = 0
		add_child(hub_body)
		var hub_col := CollisionShape3D.new()
		var hub_cyl := CylinderShape3D.new()
		hub_cyl.radius = 0.82
		hub_cyl.height = maxf(1.0, ped_top_y + 0.5)
		hub_col.shape = hub_cyl
		hub_col.position = Vector3(0.0, ped_top_y * 0.5, 0.0)
		hub_body.add_child(hub_col)

		# 2. Rotating emitter head + 1 or 2 bright emissive beams
		_emitter_pivot = Node3D.new()
		_emitter_pivot.name = "LaserPivot"
		_emitter_pivot.position = Vector3(0.0, _height_offset, 0.0)
		add_child(_emitter_pivot)

		var dirs: Array[float] = [1.0, -1.0]
		if not _dual_beams:
			dirs = [1.0]
		var beam_start: float = 0.86
		var eff_len: float = maxf(1.2, _beam_length - beam_start)
		var mid_x: float = beam_start + eff_len * 0.5

		for s in dirs:
			# Nozzle barrel
			ThemeFactory._add_mesh(
				_emitter_pivot,
				ThemeFactory._cyl(0.24, 0.30, 0.42, 14),
				trim_mat,
				Vector3(s * 0.72, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0)
			)
			# Inner hot laser core
			ThemeFactory._add_mesh(
				_emitter_pivot,
				ThemeFactory._cyl(_beam_radius * 0.46, _beam_radius * 0.46, eff_len, 12),
				_core_mat,
				Vector3(s * mid_x, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0),
				Vector3.ONE,
				false
			)
			# Outer glowing plasma/flame aura
			ThemeFactory._add_mesh(
				_emitter_pivot,
				ThemeFactory._cyl(_beam_radius, _beam_radius * 1.15, eff_len, 14),
				_aura_mat,
				Vector3(s * mid_x, 0.0, 0.0),
				Vector3(0.0, 0.0, 90.0),
				Vector3.ONE,
				false
			)
			# Tip flare orb
			ThemeFactory._add_mesh(
				_emitter_pivot,
				ThemeFactory._sphere(_beam_radius * 1.35, 12, 8),
				_core_mat,
				Vector3(s * _beam_length, 0.0, 0.0),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

		_emitter_pivot.rotation.y = _angle

	func _physics_process(delta: float) -> void:
		_time += delta
		_angle += _speed_rad * delta
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
		if _flash_timer > 0.0:
			_flash_timer = maxf(0.0, _flash_timer - delta)

		if _emitter_pivot != null:
			_emitter_pivot.rotation.y = _angle

		# Lively pulsing energy glow
		var pulse := 0.85 + 0.30 * sin(_time * 18.0)
		var flash_boost := 4.5 * (_flash_timer / 0.25) if _flash_timer > 0.0 else 0.0
		if _core_mat != null:
			_core_mat.emission_energy_multiplier = 3.8 * pulse + flash_boost
		if _aura_mat != null:
			_aura_mat.emission_energy_multiplier = 2.2 * pulse + flash_boost * 0.6

		if _hit_cooldown > 0.0:
			return

		var player := _resolve_player()
		if not is_instance_valid(player):
			return

		var beam_y := global_position.y + _height_offset
		var beam_dir := Vector3(cos(_angle), 0.0, -sin(_angle)).normalized()
		var hit_rad := _beam_radius + 0.44
		var bodies := _get_active_bodies(player)
		var test_points: Array[Vector3] = []
		if not bodies.is_empty():
			for rb in bodies:
				test_points.append(rb.global_position)
		else:
			var ppos := _get_player_pos(player)
			if ppos.is_finite():
				test_points.append(ppos)

		for pt in test_points:
			if absf(pt.y - beam_y) > hit_rad + 0.28:
				continue
			var rel := Vector3(pt.x - global_position.x, 0.0, pt.z - global_position.z)
			var proj := rel.dot(beam_dir)
			var on_beam := false
			if _dual_beams:
				on_beam = absf(proj) >= 0.72 and absf(proj) <= _beam_length + 0.25
			else:
				on_beam = proj >= 0.72 and proj <= _beam_length + 0.25
			if not on_beam:
				continue

			var perp := rel - beam_dir * proj
			if perp.length() <= hit_rad:
				_hit_cooldown = _hit_cooldown_duration
				_flash_timer = 0.25
				# Comedic upward + tangential spark launch in sweep direction
				var arm_sign := 1.0 if proj >= 0.0 else -1.0
				var sweep_tan := Vector3.UP.cross(beam_dir * arm_sign).normalized()
				if _speed_rad < 0.0:
					sweep_tan = -sweep_tan
				var out_rad := rel.normalized() if rel.length_squared() > 1e-4 else sweep_tan
				var zap_vel := (sweep_tan * 0.72 + out_rad * 0.35 + Vector3.UP * 0.78).normalized() * _zap_speed
				_apply_player_knockback(player, zap_vel, pt, 0.92, true, self)
				break

	func reset_platform() -> void:
		_angle = _phase
		_time = 0.0
		_hit_cooldown = 0.0
		_flash_timer = 0.0
		if _emitter_pivot != null:
			_emitter_pivot.rotation.y = _angle

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


# ==============================================================================
# 16. OVERHEAD CRUSHING HAMMER / STAMP
# ==============================================================================

class OverheadCrusherObstacle extends ExpansionObstacleBaseD:
	var _origin: Vector3 = Vector3.ZERO
	var _slam_height: float = 6.5
	var _block_size: Vector3 = Vector3(4.2, 2.2, 4.2)
	var _cycle_sec: float = 3.2
	var _phase: float = 0.0
	var _knock_speed: float = 15.5
	var _theme: String = "olympus"

	var _t_raised: float = 0.88
	var _t_shake: float = 0.55
	var _t_slam: float = 0.22
	var _t_hold: float = 0.70
	var _t_rise: float = 0.85

	var _time: float = 0.0
	var _hit_cooldown: float = 0.0
	var _prev_block_pos: Vector3 = Vector3.ZERO

	var _block_body: AnimatableBody3D = null
	var _piston_rod: Node3D = null
	var _warn_mat: StandardMaterial3D = null
	var _stamp_glow_mat: StandardMaterial3D = null
	var _base_glow_col: Color = Color(1.0, 0.82, 0.26)

	func setup(
		origin: Vector3,
		slam_height: float,
		block_size: Vector3,
		cycle_sec: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_slam_height = clampf(slam_height, 2.4, 18.0)
		_block_size = Vector3(
			clampf(block_size.x, 1.8, 10.0),
			clampf(block_size.y, 1.0, 6.0),
			clampf(block_size.z, 1.8, 10.0)
		)
		_cycle_sec = maxf(2.1, cycle_sec)
		_phase = float(cfg.get("phase", 0.0))
		_knock_speed = clampf(float(cfg.get("knock_speed", 15.5)), 8.0, 28.0)
		_theme = ThemeFactory._norm_theme(theme)

		# Timing breakdown: SHAKE (0.55s), FAST SLAM (0.22s), HOLD (0.70s), SMOOTH RISE, RAISED
		_t_shake = 0.55
		_t_slam = 0.22
		_t_hold = 0.70
		var rem: float = maxf(0.65, _cycle_sec - (_t_shake + _t_slam + _t_hold))
		_t_rise = minf(0.85, rem * 0.48)
		_t_raised = maxf(0.30, rem - _t_rise)
		_cycle_sec = _t_raised + _t_shake + _t_slam + _t_hold + _t_rise

		var yaw_deg: float = float(cfg.get("yaw_deg", 0.0))
		position = _origin
		rotation_degrees = Vector3(0.0, yaw_deg, 0.0)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_base_glow_col = pal["glow"]
		var body_mat := ThemeFactory._mat(pal["body"], float(pal["rough"]), float(pal["metal"]))
		var under_mat := ThemeFactory._mat(pal["under"], 0.58, 0.34)
		var trim_mat := ThemeFactory._mat(pal["trim"], 0.24, 0.74)
		var dark_steel := ThemeFactory._mat(Color(0.16, 0.17, 0.20), 0.36, 0.72)

		_warn_mat = _make_dynamic_mat(Color(1.0, 0.12, 0.08), 0.25, 0.0, Color(1.0, 0.10, 0.06), 0.9, 0.38)
		_stamp_glow_mat = _make_dynamic_mat(_base_glow_col, 0.22, 0.40, _base_glow_col, 0.9)

		# 1. Grounded twin-pillar overhead gantry frame (-2.5m embed on both pillars)
		var ground_fn: Variant = cfg.get("ground_fn", Callable())
		var pillar_x := _block_size.x * 0.5 + 1.05
		var top_beam_y := _slam_height + _block_size.y + 0.95
		var frame_root := Node3D.new()
		frame_root.name = "CrusherFrame"
		add_child(frame_root)

		var frame_col_body := StaticBody3D.new()
		frame_col_body.name = "FramePillarColliders"
		frame_col_body.collision_layer = 1
		frame_col_body.collision_mask = 0
		add_child(frame_col_body)

		for sx: float in [-1.0, 1.0]:
			var px: float = sx * pillar_x
			var wp := to_global(Vector3(px, 0.0, 0.0))
			var gy := _origin.y
			if ground_fn is Callable and (ground_fn as Callable).is_valid():
				gy = minf(_origin.y, _sample_ground_y(ground_fn as Callable, wp.x, wp.z, _origin.y))
			var bot_y := (gy - 2.5) - _origin.y
			var ph := maxf(3.0, top_beam_y - bot_y)

			ThemeFactory._add_mesh(
				frame_root,
				MeshKit.make_fluted_column(0.62, ph, 10, 20),
				under_mat,
				Vector3(px, bot_y + ph * 0.5, 0.0)
			)
			ThemeFactory._add_mesh(
				frame_root,
				MeshKit.make_beveled_box(Vector3(1.48, 0.56, 1.48), 0.09),
				trim_mat,
				Vector3(px, 0.24, 0.0)
			)
			ThemeFactory._add_mesh(
				frame_root,
				MeshKit.make_beveled_box(Vector3(1.52, 0.62, 1.52), 0.09),
				trim_mat,
				Vector3(px, top_beam_y - 0.15, 0.0)
			)

			# Orthonormalized pillar collider
			var pcol := CollisionShape3D.new()
			var pcyl := CylinderShape3D.new()
			pcyl.radius = 0.66
			pcyl.height = top_beam_y + 0.4
			pcol.shape = pcyl
			pcol.position = Vector3(px, top_beam_y * 0.5, 0.0)
			frame_col_body.add_child(pcol)

		# Heavy overhead crossbeam
		var span := pillar_x * 2.0 + 1.8
		ThemeFactory._add_mesh(
			frame_root,
			MeshKit.make_beveled_box(Vector3(span, 0.96, 1.56), 0.12),
			body_mat,
			Vector3(0.0, top_beam_y + 0.42, 0.0)
		)
		ThemeFactory._add_mesh(
			frame_root,
			MeshKit.make_beveled_box(Vector3(span + 0.16, 0.22, 1.70), 0.05),
			trim_mat,
			Vector3(0.0, top_beam_y + 0.88, 0.0)
		)

		# Vertical telescoping piston shaft connecting crossbeam to crushing block
		_piston_rod = Node3D.new()
		_piston_rod.name = "PistonShaft"
		_piston_rod.position = Vector3(0.0, top_beam_y, 0.0)
		add_child(_piston_rod)
		ThemeFactory._add_mesh(
			_piston_rod,
			ThemeFactory._cyl(0.46, 0.46, 1.0, 16),
			dark_steel,
			Vector3(0.0, -0.5, 0.0)
		)

		# 2. Pulsing red ground warning square
		ThemeFactory._add_mesh(
			self,
			MeshKit.make_beveled_box(Vector3(_block_size.x + 0.18, 0.05, _block_size.z + 0.18), 0.02),
			_warn_mat,
			Vector3(0.0, 0.035, 0.0),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)

		# 3. Heavy sculpted crushing block (AnimatableBody3D, Jolt-safe orthonormal BoxShape3D)
		_block_body = AnimatableBody3D.new()
		_block_body.name = "CrusherBlock"
		_block_body.sync_to_physics = false
		_block_body.collision_layer = 1
		_block_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.75
		pmat.bounce = 0.10
		_block_body.physics_material_override = pmat
		add_child(_block_body)

		var col := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = _block_size
		col.shape = bshape
		_block_body.add_child(col)

		ThemeFactory._add_mesh(
			_block_body,
			MeshKit.make_beveled_box(_block_size, 0.16),
			body_mat
		)
		# Ornate trim collar around the block
		ThemeFactory._add_mesh(
			_block_body,
			MeshKit.make_beveled_box(
				Vector3(_block_size.x + 0.16, _block_size.y * 0.24, _block_size.z + 0.16),
				0.06
			),
			trim_mat,
			Vector3(0.0, _block_size.y * 0.28, 0.0)
		)
		# Glowing bottom stamp plate
		ThemeFactory._add_mesh(
			_block_body,
			MeshKit.make_beveled_box(
				Vector3(_block_size.x * 0.92, 0.18, _block_size.z * 0.92),
				0.04
			),
			_stamp_glow_mat,
			Vector3(0.0, -_block_size.y * 0.5 - 0.02, 0.0)
		)

		_time = fposmod(_phase, _cycle_sec)
		var init_y := _slam_height + _block_size.y * 0.5
		_block_body.position = Vector3(0.0, init_y, 0.0)
		_prev_block_pos = _block_body.global_position
		_update_piston_rod(init_y)

	func _update_piston_rod(block_center_y: float) -> void:
		if _piston_rod == null:
			return
		var top_y := _slam_height + _block_size.y + 0.95
		var rod_len := maxf(0.25, top_y - (block_center_y + _block_size.y * 0.45))
		_piston_rod.scale = Vector3(1.0, rod_len, 1.0)

	func _physics_process(delta: float) -> void:
		_time = fposmod(_time + delta, _cycle_sec)
		if _hit_cooldown > 0.0:
			_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

		var high_y := _slam_height + _block_size.y * 0.5
		var low_y := _block_size.y * 0.5 + 0.05
		var cur_y := high_y
		var shake_offset := Vector3.ZERO
		var is_slamming := false

		var t := _time
		var c1 := _t_raised
		var c2 := c1 + _t_shake
		var c3 := c2 + _t_slam
		var c4 := c3 + _t_hold

		if t < c1:
			# RAISED
			cur_y = high_y
			var pulse := 0.5 + 0.5 * sin(t * 4.2)
			_warn_mat.albedo_color.a = 0.16 + 0.16 * pulse
			_warn_mat.emission_energy_multiplier = 0.55 + 0.45 * pulse
			_stamp_glow_mat.emission = _base_glow_col
			_stamp_glow_mat.emission_energy_multiplier = 0.75
		elif t < c2:
			# SHAKE TELEGRAPH (0.55s)
			var frac := (t - c1) / _t_shake
			cur_y = high_y - 0.12 * frac
			shake_offset = Vector3(
				sin(t * 74.0) * (0.10 + 0.08 * frac),
				sin(t * 92.0) * 0.05,
				cos(t * 68.0) * (0.08 + 0.06 * frac)
			)
			var blink := 0.5 + 0.5 * sin(t * 40.0)
			_warn_mat.albedo_color.a = 0.46 + 0.36 * blink
			_warn_mat.emission_energy_multiplier = 1.8 + 2.4 * blink
			_stamp_glow_mat.emission = Color(1.0, 0.14, 0.08)
			_stamp_glow_mat.emission_energy_multiplier = 2.0 + 1.8 * blink
		elif t < c3:
			# FAST SLAM DOWN
			var frac := clampf((t - c2) / _t_slam, 0.0, 1.0)
			var eased := frac * frac
			cur_y = lerpf(high_y, low_y, eased)
			is_slamming = true
			_warn_mat.albedo_color.a = 0.80
			_warn_mat.emission_energy_multiplier = 3.8
			_stamp_glow_mat.emission = Color(1.0, 0.20, 0.06)
			_stamp_glow_mat.emission_energy_multiplier = 3.6
		elif t < c4:
			# HOLD (0.7s)
			cur_y = low_y
			var hold_t := t - c3
			if hold_t < 0.10:
				is_slamming = true
			var fade := clampf(1.0 - hold_t / _t_hold, 0.0, 1.0)
			_warn_mat.albedo_color.a = 0.22 + 0.48 * fade
			_warn_mat.emission_energy_multiplier = 0.8 + 2.4 * fade
			_stamp_glow_mat.emission = _base_glow_col.lerp(Color(1.0, 0.20, 0.06), fade)
			_stamp_glow_mat.emission_energy_multiplier = 0.9 + 2.2 * fade
		else:
			# SMOOTH RISE
			var frac := clampf((t - c4) / maxf(0.05, _t_rise), 0.0, 1.0)
			var smooth := frac * frac * (3.0 - 2.0 * frac)
			cur_y = lerpf(low_y, high_y, smooth)
			_warn_mat.albedo_color.a = 0.18
			_warn_mat.emission_energy_multiplier = 0.55
			_stamp_glow_mat.emission = _base_glow_col
			_stamp_glow_mat.emission_energy_multiplier = 0.80

		var prev_world := _prev_block_pos
		_block_body.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, cur_y, 0.0) + shake_offset)
		_update_piston_rod(cur_y)
		var new_world := _block_body.global_position
		_prev_block_pos = new_world

		var player := _resolve_player()
		if not is_instance_valid(player):
			return

		# Carry rider if standing safely ON TOP of the crushing block
		var delta_pos := new_world - prev_world
		if delta_pos.length_squared() > 1e-8:
			carry_rider(player, prev_world, _block_size * 0.5, delta_pos, 0.0, delta)

		# Anti-pinning slam hit: launch player sideways out from under the hammer
		if is_slamming and _hit_cooldown <= 0.0:
			var block_bottom_y := cur_y - _block_size.y * 0.5
			var hx := _block_size.x * 0.5 + 0.36
			var hz := _block_size.z * 0.5 + 0.36
			var bodies := _get_active_bodies(player)
			var hit_lp := Vector3.ZERO
			var did_hit := false

			if not bodies.is_empty():
				for rb in bodies:
					var lp := to_local(rb.global_position)
					if absf(lp.x) <= hx and absf(lp.z) <= hz and lp.y >= -0.45 and lp.y <= block_bottom_y + 0.65:
						hit_lp = lp
						did_hit = true
						break
			else:
				var ppos := _get_player_pos(player)
				if ppos.is_finite():
					var lp := to_local(ppos)
					if absf(lp.x) <= hx and absf(lp.z) <= hz and lp.y >= -0.45 and lp.y <= block_bottom_y + 0.65:
						hit_lp = lp
						did_hit = true

			if did_hit:
				_hit_cooldown = 0.75
				# Eject cleanly along +/-Z (open sides away from the X-axis pillars)
				var eject_z: float = 1.0 if hit_lp.z >= 0.0 else -1.0
				var local_eject := Vector3(clampf(hit_lp.x * 0.25, -0.35, 0.35), 0.52, eject_z).normalized()
				var world_eject := (global_transform.basis * local_eject).normalized() * _knock_speed
				_apply_player_knockback(player, world_eject, to_global(hit_lp), 1.0, true, self)

	func reset_platform() -> void:
		_time = fposmod(_phase, _cycle_sec)
		_hit_cooldown = 0.0

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false


# ==============================================================================
# PUBLIC STATIC SPAWNER API (Obstacles #11–#16)
# ==============================================================================

static func spawn_stepping_stones(
	parent: Node3D,
	origin: Vector3,
	rows: int = 5,
	cols: int = 3,
	tile_size: float = 2.8,
	yaw_deg: float = 0.0,
	theme: String = "mars",
	cfg: Dictionary = {}
) -> Node3D:
	var node := SteppingStonesObstacle.new()
	node.name = "SteppingStones_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, rows, cols, tile_size, yaw_deg, theme, cfg)
	return node


static func spawn_updraft_vortex(
	parent: Node3D,
	origin: Vector3,
	radius: float = 3.8,
	height: float = 16.0,
	lift_speed: float = 14.5,
	theme: String = "mars",
	cfg: Dictionary = {}
) -> Node3D:
	var node := UpdraftVortexObstacle.new()
	node.name = "UpdraftVortex_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, radius, height, lift_speed, theme, cfg)
	return node


static func spawn_flipper_trap(
	parent: Node3D,
	origin: Vector3,
	plate_size: Vector2 = Vector2(3.6, 4.2),
	launch_dir: Vector3 = Vector3(0, 1, -0.4),
	launch_speed: float = 18.0,
	theme: String = "volcano",
	cfg: Dictionary = {}
) -> Node3D:
	var node := FlipperTrapObstacle.new()
	node.name = "FlipperTrap_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, plate_size, launch_dir, launch_speed, theme, cfg)
	return node


static func spawn_tilt_arena(
	parent: Node3D,
	origin: Vector3,
	radius: float = 6.8,
	max_tilt_deg: float = 26.0,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var node := TiltArenaObstacle.new()
	node.name = "TiltArena_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, radius, max_tilt_deg, theme, cfg)
	return node


static func spawn_laser_beam_sweeper(
	parent: Node3D,
	origin: Vector3,
	beam_length: float = 10.5,
	speed_rad: float = 1.45,
	height_offset: float = 0.72,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := LaserBeamSweeperObstacle.new()
	node.name = "LaserBeamSweeper_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, beam_length, speed_rad, height_offset, theme, cfg)
	return node


static func spawn_overhead_crusher(
	parent: Node3D,
	origin: Vector3,
	slam_height: float = 6.5,
	block_size: Vector3 = Vector3(4.2, 2.2, 4.2),
	cycle_sec: float = 3.2,
	theme: String = "olympus",
	cfg: Dictionary = {}
) -> Node3D:
	var node := OverheadCrusherObstacle.new()
	node.name = "OverheadCrusher_%s" % ThemeFactory._norm_theme(theme)
	parent.add_child(node)
	node.setup(origin, slam_height, block_size, cycle_sec, theme, cfg)
	return node
