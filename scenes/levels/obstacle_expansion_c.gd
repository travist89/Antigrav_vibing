extends RefCounted

## Obstacle Expansion Kit — Part C (Obstacles #8–#10) for Broken Leg Sisyphus.
## Godot 4.6.1-stable, Forward+, Jolt Physics.
##
## Exposes:
##   8. spawn_breakaway_gate  - Fall Guys "Door Dash" row of real breakaway vs. fake solid doors
##   9. spawn_bounce_chain    - Chained bouncy mushroom / dish / cloud / neon trampoline pads
##  10. spawn_domino_walkway  - End-to-end hinged tilting planks over a central axle rod
##
## Every spawned Node3D extends ObstacleNodeBase (PlatformNodeBase) and implements:
##   - set_player(p: Node3D) -> void
##   - reset_platform() -> void
##   - reset_obstacle() -> void
##   - is_point_safe(world_pos: Vector3) -> bool

const PlatformKit = preload("res://scenes/levels/moving_platform_kit.gd")
const ThemeFactory = preload("res://scenes/levels/platform_theme_factory.gd")
const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const AdvKit = preload("res://scenes/levels/advanced_obstacle_kit.gd")


# ==============================================================================
# Shared Helper Base
# ==============================================================================

class ExpansionCBase extends AdvKit.ObstacleNodeBase:
	func reset_obstacle() -> void:
		reset_platform()

	func _resolve_player() -> Node3D:
		if is_instance_valid(_player):
			return _player
		if is_inside_tree():
			var found := get_tree().get_first_node_in_group("player")
			if found is Node3D and is_instance_valid(found):
				_player = found as Node3D
		return _player


# ==============================================================================
# 8. BREAKAWAY GATE ("Door Dash" — Real Shattering Doors vs. Fake Solid Doors)
# ==============================================================================

class BreakawayGateObstacle extends ExpansionCBase:
	var _origin: Vector3 = Vector3.ZERO
	var _door_count: int = 3
	var _gate_width: float = 10.5
	var _gate_height: float = 3.8
	var _yaw_rad: float = 0.0
	var _theme: String = "tokyo"
	var _seed_val: int = 1
	var _bonk_speed: float = 11.5

	var _slots: Array[Dictionary] = []
	var _shimmer_time: float = 0.0
	var _fake_flash_mat: StandardMaterial3D = null

	func setup(
		origin: Vector3,
		door_count: int,
		gate_width: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_door_count = clampi(door_count, 2, 6)
		_gate_width = maxf(4.0, gate_width)
		_gate_height = clampf(float(cfg.get("gate_height", 3.8)), 2.4, 6.5)
		_yaw_rad = deg_to_rad(yaw_deg)
		_theme = ThemeFactory._norm_theme(theme)
		_seed_val = int(cfg.get("seed", 1))
		_bonk_speed = clampf(float(cfg.get("bonk_speed", 11.5)), 5.0, 22.0)

		_fake_flash_mat = _make_dynamic_mat(
			Color(1.0, 0.18, 0.14),
			0.35,
			0.15,
			Color(1.0, 0.12, 0.08),
			2.6
		)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_build_frame(pal)
		_build_doors(pal, cfg)
		reset_platform()

	func _build_frame(pal: Dictionary) -> void:
		var frame_body := StaticBody3D.new()
		frame_body.name = "GateFrame"
		frame_body.collision_layer = 1
		frame_body.collision_mask = 0
		var pm := PhysicsMaterial.new()
		pm.friction = 0.65
		pm.bounce = 0.15
		frame_body.physics_material_override = pm
		add_child(frame_body)

		var post_w := 0.58
		var post_d := 0.78
		var lintel_h := 0.68
		var half_w := _gate_width * 0.5
		var frame_mat := _make_dynamic_mat(
			(pal["body"] as Color).darkened(0.15),
			float(pal["rough"]),
			float(pal["metal"])
		)
		var trim_mat := _make_dynamic_mat(
			pal["trim"] as Color,
			0.30,
			0.55,
			pal["glow"] as Color,
			0.45
		)

		# Left and right outer pillars
		for side in [-1.0, 1.0]:
			var px: float = side * (half_w + post_w * 0.5)
			var col := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(post_w, _gate_height + lintel_h, post_d)
			col.shape = box
			col.position = Vector3(px, (_gate_height + lintel_h) * 0.5, 0.0)
			frame_body.add_child(col)

			var mi := MeshInstance3D.new()
			mi.mesh = MeshKit.make_beveled_box(Vector3(post_w, _gate_height + lintel_h, post_d), 0.06)
			mi.material_override = frame_mat
			mi.position = Vector3(px, (_gate_height + lintel_h) * 0.5, 0.0)
			frame_body.add_child(mi)

			# Decorative cap on pillar
			var cap := MeshInstance3D.new()
			cap.mesh = MeshKit.make_beveled_box(Vector3(post_w * 1.32, 0.28, post_d * 1.25), 0.04)
			cap.material_override = trim_mat
			cap.position = Vector3(px, _gate_height + lintel_h + 0.14, 0.0)
			frame_body.add_child(cap)

		# Top lintel beam spanning entire gate
		var total_w := _gate_width + post_w * 2.0 + 0.3
		var top_col := CollisionShape3D.new()
		var top_box := BoxShape3D.new()
		top_box.size = Vector3(total_w, lintel_h, post_d * 1.1)
		top_col.shape = top_box
		top_col.position = Vector3(0.0, _gate_height + lintel_h * 0.5, 0.0)
		frame_body.add_child(top_col)

		var top_mi := MeshInstance3D.new()
		top_mi.mesh = MeshKit.make_beveled_box(Vector3(total_w, lintel_h, post_d * 1.12), 0.07)
		top_mi.material_override = frame_mat
		top_mi.position = Vector3(0.0, _gate_height + lintel_h * 0.5, 0.0)
		frame_body.add_child(top_mi)

		# Accent strip along lintel front and back
		for z_sign in [-1.0, 1.0]:
			var strip := MeshInstance3D.new()
			strip.mesh = MeshKit.make_beveled_box(Vector3(_gate_width + 0.3, 0.14, 0.08), 0.02)
			strip.material_override = trim_mat
			strip.position = Vector3(0.0, _gate_height + lintel_h * 0.5, z_sign * (post_d * 0.56 + 0.03))
			frame_body.add_child(strip)

		# Thin intermediate mullions between door slots
		var slot_w := _gate_width / float(_door_count)
		var mullion_w := 0.22
		for i in range(1, _door_count):
			var mx := -half_w + slot_w * float(i)
			var m_col := CollisionShape3D.new()
			var m_box := BoxShape3D.new()
			m_box.size = Vector3(mullion_w, _gate_height, 0.44)
			m_col.shape = m_box
			m_col.position = Vector3(mx, _gate_height * 0.5, 0.0)
			frame_body.add_child(m_col)

			var m_mi := MeshInstance3D.new()
			m_mi.mesh = MeshKit.make_beveled_box(Vector3(mullion_w, _gate_height, 0.46), 0.03)
			m_mi.material_override = frame_mat
			m_mi.position = Vector3(mx, _gate_height * 0.5, 0.0)
			frame_body.add_child(m_mi)

	func _build_doors(pal: Dictionary, cfg: Dictionary) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed_val

		var default_real := 1 if _door_count <= 3 else 2
		var real_count := clampi(int(cfg.get("real_count", default_real)), 1, maxi(1, _door_count - 1))

		var indices: Array[int] = []
		for i in range(_door_count):
			indices.append(i)
		# Fisher-Yates shuffle with deterministic RNG
		for i in range(indices.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp := indices[i]
			indices[i] = indices[j]
			indices[j] = tmp

		var real_set: Dictionary = {}
		for k in range(real_count):
			real_set[indices[k]] = true

		var slot_w := _gate_width / float(_door_count)
		var door_w := maxf(1.2, slot_w - 0.28)
		var door_h := _gate_height - 0.10
		var door_d := 0.34
		var half_w := _gate_width * 0.5

		_slots.clear()
		for i in range(_door_count):
			var is_real := real_set.has(i)
			var cx := -half_w + slot_w * (float(i) + 0.5)
			var cy := door_h * 0.5

			var body := AnimatableBody3D.new()
			body.name = "GateDoor_%d_%s" % [i, "Real" if is_real else "Fake"]
			body.sync_to_physics = false
			body.collision_layer = 1
			body.collision_mask = 0
			var pm := PhysicsMaterial.new()
			pm.friction = 0.55
			pm.bounce = 0.25 if not is_real else 0.05
			body.physics_material_override = pm
			body.position = Vector3(cx, cy, 0.0)
			add_child(body)

			var col := CollisionShape3D.new()
			col.name = "DoorCollider"
			var box := BoxShape3D.new()
			box.size = Vector3(door_w, door_h, door_d)
			col.shape = box
			body.add_child(col)

			var visual := Node3D.new()
			visual.name = "DoorVisual"
			body.add_child(visual)

			var door_color := _populate_themed_door_visual(visual, door_w, door_h, door_d, pal)

			var shimmer_mat: StandardMaterial3D = null
			if is_real:
				shimmer_mat = _add_real_door_tell(visual, door_w, door_h, door_d)

			var meshes: Array[MeshInstance3D] = []
			var orig_mats: Array[Material] = []
			_collect_meshes_recursive(visual, meshes)
			for mi in meshes:
				orig_mats.append(mi.material_override)

			# Pre-build flying debris chunks (hidden until shattered)
			var debris_root := Node3D.new()
			debris_root.name = "DebrisRoot_%d" % i
			debris_root.position = Vector3(cx, cy, 0.0)
			debris_root.visible = false
			add_child(debris_root)

			var debris_items: Array[Dictionary] = []
			if is_real:
				var debris_mat := _make_dynamic_mat(door_color, 0.58, 0.14)
				var chunk_cols := 2
				var chunk_rows := 3
				for cr in range(chunk_rows):
					for cc in range(chunk_cols):
						var chunk_w := (door_w / float(chunk_cols)) * 0.78
						var chunk_h := (door_h / float(chunk_rows)) * 0.78
						var cm := MeshInstance3D.new()
						cm.mesh = MeshKit.make_beveled_box(Vector3(chunk_w, chunk_h, door_d * 0.82), 0.03)
						cm.material_override = debris_mat
						var rest_pos := Vector3(
							(float(cc) - 0.5) * (door_w * 0.44),
							(float(cr) - 1.0) * (door_h * 0.30),
							0.0
						)
						cm.position = rest_pos
						debris_root.add_child(cm)
						debris_items.append({
							"node": cm,
							"rest_pos": rest_pos,
							"vel": Vector3.ZERO,
							"ang_vel": Vector3.ZERO,
						})

			_slots.append({
				"index": i,
				"is_real": is_real,
				"cx": cx,
				"cy": cy,
				"door_w": door_w,
				"door_h": door_h,
				"body": body,
				"col": col,
				"visual": visual,
				"meshes": meshes,
				"orig_mats": orig_mats,
				"shimmer_mat": shimmer_mat,
				"debris_root": debris_root,
				"debris_items": debris_items,
				"broken": false,
				"debris_timer": 0.0,
				"shake_timer": 0.0,
				"flash_active": false,
				"cooldown": 0.0,
			})

	func _populate_themed_door_visual(
		parent: Node3D,
		w: float,
		h: float,
		d: float,
		pal: Dictionary
	) -> Color:
		match _theme:
			"knoll":
				# Rustic barn door with diagonal cross-brace and iron hinges
				var wood_col := Color(0.58, 0.24, 0.14)
				var brace_col := Color(0.42, 0.22, 0.12)
				var iron_col := Color(0.18, 0.19, 0.22)
				var wood_mat := _make_dynamic_mat(wood_col, 0.78, 0.04)
				var brace_mat := _make_dynamic_mat(brace_col, 0.74, 0.06)
				var iron_mat := _make_dynamic_mat(iron_col, 0.42, 0.72)

				var panel := MeshInstance3D.new()
				panel.mesh = MeshKit.make_beveled_box(Vector3(w, h, d * 0.78), 0.03)
				panel.material_override = wood_mat
				parent.add_child(panel)

				# Horizontal top/bottom rails & diagonal cross-brace on both sides
				for z_sign in [-1.0, 1.0]:
					var z_off: float = z_sign * (d * 0.42)
					for y_off in [-h * 0.38, 0.0, h * 0.38]:
						var rail := MeshInstance3D.new()
						rail.mesh = MeshKit.make_beveled_box(Vector3(w * 0.92, 0.18, 0.08), 0.02)
						rail.material_override = brace_mat
						rail.position = Vector3(0.0, y_off, z_off)
						parent.add_child(rail)

					var diag_len := sqrt(w * w * 0.65 + h * h * 0.65)
					var diag := MeshInstance3D.new()
					diag.mesh = MeshKit.make_beveled_box(Vector3(0.16, diag_len * 0.85, 0.07), 0.02)
					diag.material_override = brace_mat
					diag.position = Vector3(0.0, 0.0, z_off)
					diag.rotation.z = atan2(w, h) * 0.75
					parent.add_child(diag)

					# Iron handle/strap
					var strap := MeshInstance3D.new()
					strap.mesh = MeshKit.make_beveled_box(Vector3(0.32, 0.12, 0.10), 0.02)
					strap.material_override = iron_mat
					strap.position = Vector3(w * 0.30, 0.0, z_off + z_sign * 0.03)
					parent.add_child(strap)
				return wood_col

			"great_wall":
				# Crimson palace door with golden studs & jade border
				var crimson_col := Color(0.68, 0.10, 0.10)
				var gold_col := Color(0.96, 0.78, 0.24)
				var jade_col := Color(0.16, 0.72, 0.50)
				var panel_mat := _make_dynamic_mat(crimson_col, 0.44, 0.12)
				var gold_mat := _make_dynamic_mat(gold_col, 0.24, 0.82, gold_col, 0.25)
				var jade_mat := _make_dynamic_mat(jade_col, 0.32, 0.25)

				var panel := MeshInstance3D.new()
				panel.mesh = MeshKit.make_beveled_box(Vector3(w, h, d * 0.82), 0.04)
				panel.material_override = panel_mat
				parent.add_child(panel)

				# Jade top & bottom trim bars
				for y_off in [-h * 0.44, h * 0.44]:
					var bar := MeshInstance3D.new()
					bar.mesh = MeshKit.make_beveled_box(Vector3(w * 0.96, 0.16, d * 0.96), 0.02)
					bar.material_override = jade_mat
					bar.position = Vector3(0.0, y_off, 0.0)
					parent.add_child(bar)

				# Golden palace door studs (3x3 grid on both faces)
				var stud_mesh := SphereMesh.new()
				stud_mesh.radius = 0.09
				stud_mesh.height = 0.14
				stud_mesh.radial_segments = 10
				stud_mesh.rings = 6
				for z_sign in [-1.0, 1.0]:
					var z_off: float = z_sign * (d * 0.43)
					for gx in [-0.28, 0.0, 0.28]:
						for gy in [-0.26, 0.0, 0.26]:
							var stud := MeshInstance3D.new()
							stud.mesh = stud_mesh
							stud.material_override = gold_mat
							stud.position = Vector3(w * gx, h * gy, z_off)
							parent.add_child(stud)
				return crimson_col

			"tokyo":
				# Subway glass door with sleek dark metal frame + translucent neon glass pane
				var frame_col := Color(0.14, 0.16, 0.22)
				var glass_col := Color(0.24, 0.88, 1.0)
				var neon_col := Color(1.0, 0.18, 0.72)
				var frame_mat := _make_dynamic_mat(frame_col, 0.24, 0.82)
				var glass_mat := _make_dynamic_mat(glass_col, 0.10, 0.15, glass_col, 0.45, 0.56)
				var neon_mat := _make_dynamic_mat(neon_col, 0.20, 0.20, neon_col, 1.5)

				# Outer metallic border (top, bottom, left, right)
				var border_t := 0.20
				for y_off in [-h * 0.5 + border_t * 0.5, h * 0.5 - border_t * 0.5]:
					var bar := MeshInstance3D.new()
					bar.mesh = MeshKit.make_beveled_box(Vector3(w, border_t, d), 0.02)
					bar.material_override = frame_mat
					bar.position = Vector3(0.0, y_off, 0.0)
					parent.add_child(bar)
				for x_off in [-w * 0.5 + border_t * 0.5, w * 0.5 - border_t * 0.5]:
					var side_bar := MeshInstance3D.new()
					side_bar.mesh = MeshKit.make_beveled_box(Vector3(border_t, h - border_t * 2.0, d), 0.02)
					side_bar.material_override = frame_mat
					side_bar.position = Vector3(x_off, 0.0, 0.0)
					parent.add_child(side_bar)

				# Translucent glass center pane
				var glass := MeshInstance3D.new()
				glass.mesh = MeshKit.make_beveled_box(Vector3(w - border_t * 1.8, h - border_t * 1.8, d * 0.35), 0.01)
				glass.material_override = glass_mat
				parent.add_child(glass)

				# Neon safety stripe across waist height
				var stripe := MeshInstance3D.new()
				stripe.mesh = MeshKit.make_beveled_box(Vector3(w * 0.92, 0.14, d * 0.58), 0.02)
				stripe.material_override = neon_mat
				stripe.position = Vector3(0.0, -h * 0.08, 0.0)
				parent.add_child(stripe)
				return glass_col

			"valhalla":
				# Valhalla dark oak door with large circular Viking shield mounted on center
				var oak_col := Color(0.32, 0.22, 0.14)
				var shield_col := Color(0.18, 0.42, 0.68)
				var steel_col := Color(0.72, 0.76, 0.82)
				var oak_mat := _make_dynamic_mat(oak_col, 0.72, 0.08)
				var shield_mat := _make_dynamic_mat(shield_col, 0.48, 0.18)
				var steel_mat := _make_dynamic_mat(steel_col, 0.28, 0.84)

				var panel := MeshInstance3D.new()
				panel.mesh = MeshKit.make_beveled_box(Vector3(w, h, d * 0.80), 0.04)
				panel.material_override = oak_mat
				parent.add_child(panel)

				var shield_r := minf(w, h) * 0.36
				for z_sign in [-1.0, 1.0]:
					var z_off: float = z_sign * (d * 0.44)
					var disc := MeshInstance3D.new()
					var cm := CylinderMesh.new()
					cm.top_radius = shield_r
					cm.bottom_radius = shield_r
					cm.height = 0.10
					cm.radial_segments = 20
					disc.mesh = cm
					disc.material_override = shield_mat
					disc.position = Vector3(0.0, 0.05, z_off)
					disc.rotation.x = PI * 0.5
					parent.add_child(disc)

					var rim := MeshInstance3D.new()
					rim.mesh = MeshKit.make_torus(shield_r, 0.06, 20, 10)
					rim.material_override = steel_mat
					rim.position = Vector3(0.0, 0.05, z_off)
					rim.rotation.x = PI * 0.5
					parent.add_child(rim)

					var boss := MeshInstance3D.new()
					var sm := SphereMesh.new()
					sm.radius = shield_r * 0.28
					sm.height = shield_r * 0.40
					sm.radial_segments = 12
					sm.rings = 8
					boss.mesh = sm
					boss.material_override = steel_mat
					boss.position = Vector3(0.0, 0.05, z_off + z_sign * 0.04)
					parent.add_child(boss)
				return oak_col

			_:
				# Default biome-themed paneled gate door
				var base_col: Color = pal["top"]
				var trim_col: Color = pal["trim"]
				var glow_col: Color = pal["glow"]
				var base_mat := _make_dynamic_mat(base_col, float(pal["rough"]), float(pal["metal"]))
				var trim_mat := _make_dynamic_mat(trim_col, 0.34, 0.45, glow_col, 0.35)

				var panel := MeshInstance3D.new()
				panel.mesh = MeshKit.make_beveled_box(Vector3(w, h, d * 0.80), 0.04)
				panel.material_override = base_mat
				parent.add_child(panel)

				var inset := MeshInstance3D.new()
				inset.mesh = MeshKit.make_beveled_box(Vector3(w * 0.72, h * 0.72, d * 0.96), 0.03)
				inset.material_override = trim_mat
				parent.add_child(inset)
				return base_col

	func _add_real_door_tell(parent: Node3D, w: float, h: float, d: float) -> StandardMaterial3D:
		# Clear, readable visual tell at sprint speed:
		# 1) Bold glowing warm-gold/amber jagged crack seams across front & back faces
		# 2) Warm backlit doorframe perimeter leak along top & side jambs
		var crack_border_mat := _make_dynamic_mat(
			Color(0.08, 0.04, 0.02),
			0.92,
			0.0
		)
		var shimmer_mat := _make_dynamic_mat(
			Color(1.0, 0.88, 0.34),
			0.18,
			0.25,
			Color(1.0, 0.76, 0.18),
			1.85
		)
		for z_sign in [-1.0, 1.0]:
			var z_face: float = z_sign * (d * 0.50 + 0.055)
			# Bold jagged glowing crack seams (3 angled segments across the door face)
			var seg_specs := [
				[Vector2(-w * 0.13, h * 0.21), h * 0.30, 0.36],
				[Vector2(w * 0.04, 0.0), h * 0.28, -0.42],
				[Vector2(-w * 0.09, -h * 0.21), h * 0.30, 0.28],
			]
			for spec in seg_specs:
				var p2: Vector2 = spec[0]
				var seg_len: float = spec[1]
				var seg_ang: float = spec[2]

				# Dark fracture backing border so the glowing seam pops on every biome palette
				var border := MeshInstance3D.new()
				var bbm := BoxMesh.new()
				bbm.size = Vector3(0.125, seg_len + 0.05, 0.014)
				border.mesh = bbm
				border.material_override = crack_border_mat
				border.position = Vector3(p2.x, p2.y, z_face - z_sign * 0.008)
				border.rotation.z = seg_ang
				parent.add_child(border)

				# Bright warm-gold/amber emissive crack core
				var crack := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.075, seg_len, 0.020)
				crack.mesh = bm
				crack.material_override = shimmer_mat
				crack.position = Vector3(p2.x, p2.y, z_face)
				crack.rotation.z = seg_ang
				parent.add_child(crack)

		# Warm glowing doorframe perimeter leak (top lintel + left & right jambs)
		var top_leak := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(w + 0.06, 0.095, d + 0.07)
		top_leak.mesh = tbm
		top_leak.material_override = shimmer_mat
		top_leak.position = Vector3(0.0, h * 0.5 - 0.032, 0.0)
		parent.add_child(top_leak)

		for side in [-1.0, 1.0]:
			var side_leak := MeshInstance3D.new()
			var sbm := BoxMesh.new()
			sbm.size = Vector3(0.085, h, d + 0.07)
			side_leak.mesh = sbm
			side_leak.material_override = shimmer_mat
			side_leak.position = Vector3(side * (w * 0.5 - 0.028), 0.0, 0.0)
			parent.add_child(side_leak)

		return shimmer_mat

	static func _collect_meshes_recursive(node: Node, out: Array[MeshInstance3D]) -> void:
		if node is MeshInstance3D:
			out.append(node as MeshInstance3D)
		for child in node.get_children():
			_collect_meshes_recursive(child, out)

	func _set_slot_flash(slot: Dictionary, enabled: bool) -> void:
		if bool(slot["flash_active"]) == enabled:
			return
		slot["flash_active"] = enabled
		var meshes: Array[MeshInstance3D] = slot["meshes"]
		var orig_mats: Array[Material] = slot["orig_mats"]
		for i in range(meshes.size()):
			var mi := meshes[i]
			if is_instance_valid(mi):
				mi.material_override = _fake_flash_mat if enabled else orig_mats[i]

	func reset_platform() -> void:
		_shimmer_time = 0.0
		if is_inside_tree():
			global_position = _origin
		else:
			position = _origin
		rotation = Vector3(0.0, _yaw_rad, 0.0)

		for slot in _slots:
			slot["broken"] = false
			slot["debris_timer"] = 0.0
			slot["shake_timer"] = 0.0
			slot["cooldown"] = 0.0
			_set_slot_flash(slot, false)

			var body: AnimatableBody3D = slot["body"]
			var col: CollisionShape3D = slot["col"]
			var visual: Node3D = slot["visual"]
			var debris_root: Node3D = slot["debris_root"]

			if is_instance_valid(body):
				body.collision_layer = 1
				body.position = Vector3(float(slot["cx"]), float(slot["cy"]), 0.0)
			if is_instance_valid(col):
				col.disabled = false
			if is_instance_valid(visual):
				visual.visible = true
				visual.position = Vector3.ZERO
				visual.rotation = Vector3.ZERO
			if is_instance_valid(debris_root):
				debris_root.visible = false
				var debris_items: Array[Dictionary] = slot["debris_items"]
				for item in debris_items:
					var cm: MeshInstance3D = item["node"]
					if is_instance_valid(cm):
						cm.position = item["rest_pos"] as Vector3
						cm.rotation = Vector3.ZERO
						cm.scale = Vector3.ONE
					item["vel"] = Vector3.ZERO
					item["ang_vel"] = Vector3.ZERO

	func is_point_safe(_world_pos: Vector3) -> bool:
		return false

	func _shatter_real_door(slot: Dictionary, push_sign_z: float) -> void:
		slot["broken"] = true
		slot["debris_timer"] = 1.95
		var body: AnimatableBody3D = slot["body"]
		var col: CollisionShape3D = slot["col"]
		var visual: Node3D = slot["visual"]
		var debris_root: Node3D = slot["debris_root"]

		if is_instance_valid(col):
			col.disabled = true
		if is_instance_valid(body):
			body.collision_layer = 0
		if is_instance_valid(visual):
			visual.visible = false
		if is_instance_valid(debris_root):
			debris_root.visible = true
			var debris_items: Array[Dictionary] = slot["debris_items"]
			for k in range(debris_items.size()):
				var item := debris_items[k]
				var cm: MeshInstance3D = item["node"]
				var rp: Vector3 = item["rest_pos"]
				if is_instance_valid(cm):
					cm.position = rp
					cm.rotation = Vector3.ZERO
					cm.scale = Vector3.ONE
				var spread_x := rp.x * 2.4 + (float((k % 3) - 1) * 1.4)
				var lift_y := 3.6 + float(k % 3) * 1.5
				var burst_z := push_sign_z * (8.5 + float(k % 2) * 3.2)
				item["vel"] = Vector3(spread_x, lift_y, burst_z)
				item["ang_vel"] = Vector3(
					push_sign_z * (4.5 + float(k) * 0.9),
					(float(k % 2) * 2.0 - 1.0) * 5.2,
					(float((k + 1) % 2) * 2.0 - 1.0) * 3.8
				)

		var player := _resolve_player()
		if is_instance_valid(player):
			var world_door := to_global(Vector3(float(slot["cx"]), float(slot["cy"]), 0.0))
			if player.has_method("trigger_impact_crunch"):
				player.trigger_impact_crunch(world_door, 0.78)
			if player.has_method("trigger_trick_callout"):
				player.trigger_trick_callout("DOOR SMASH!", 1.05)
		var am := get_node_or_null("/root/AudioManager")
		if am != null:
			if am.has_method("play_wall_break"):
				am.play_wall_break()
			elif am.has_method("play_impact"):
				am.play_impact()

	func _bonk_fake_door(slot: Dictionary, player: Node3D, away_sign_z: float) -> void:
		slot["cooldown"] = 0.68
		slot["shake_timer"] = 0.40
		_set_slot_flash(slot, true)

		var local_out := Vector3(0.0, 0.0, away_sign_z)
		var world_out := (global_transform.basis * local_out).normalized()
		var bonk_vel := Vector3(world_out.x * _bonk_speed, 3.4, world_out.z * _bonk_speed)
		for rb in _get_active_bodies(player):
			rb.sleeping = false
			if bonk_vel.is_finite():
				rb.linear_velocity = bonk_vel

		var world_door := to_global(Vector3(float(slot["cx"]), float(slot["cy"]), 0.0))
		if player.has_method("trigger_impact_crunch"):
			player.trigger_impact_crunch(world_door, 0.85)
		if player.has_method("trigger_trick_callout"):
			player.trigger_trick_callout("FAKE DOOR!", 1.0)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_spring_boing"):
			am.play_spring_boing()

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		_shimmer_time += delta
		var shimmer_e := 1.55 + 0.60 * (0.5 + 0.5 * sin(_shimmer_time * 4.2))

		# Update timers, shimmer, loose real-door rattle, fake-door shake, and flying debris
		for slot in _slots:
			if float(slot["cooldown"]) > 0.0:
				slot["cooldown"] = maxf(0.0, float(slot["cooldown"]) - delta)

			var smat: StandardMaterial3D = slot["shimmer_mat"]
			if smat != null and not bool(slot["broken"]):
				smat.emission_energy_multiplier = shimmer_e

			var shake_t := float(slot["shake_timer"])
			if shake_t > 0.0:
				shake_t = maxf(0.0, shake_t - delta)
				slot["shake_timer"] = shake_t
				var visual: Node3D = slot["visual"]
				if is_instance_valid(visual):
					if shake_t > 0.0:
						var amp := (shake_t / 0.40) * 0.16
						visual.position = Vector3(
							sin(_shimmer_time * 58.0) * amp,
							cos(_shimmer_time * 47.0) * amp * 0.5,
							sin(_shimmer_time * 66.0) * amp
						)
					else:
						visual.position = Vector3.ZERO
						_set_slot_flash(slot, false)
			elif bool(slot["is_real"]) and not bool(slot["broken"]):
				# Subtle loose rattling micro-wobble on real doors (fake doors stay dead-still)
				var visual: Node3D = slot["visual"]
				if is_instance_valid(visual):
					var t := _shimmer_time + float(slot["index"]) * 1.7
					visual.rotation.z = sin(t * 14.0) * 0.028
					visual.position = Vector3(0.0, 0.0, sin(t * 21.0) * 0.024)

			var deb_t := float(slot["debris_timer"])
			if deb_t > 0.0:
				deb_t = maxf(0.0, deb_t - delta)
				slot["debris_timer"] = deb_t
				var debris_root: Node3D = slot["debris_root"]
				if is_instance_valid(debris_root):
					if deb_t <= 0.0:
						debris_root.visible = false
					else:
						var scale_k := clampf(deb_t / 0.45, 0.05, 1.0)
						var debris_items: Array[Dictionary] = slot["debris_items"]
						for item in debris_items:
							var cm: MeshInstance3D = item["node"]
							if not is_instance_valid(cm):
								continue
							var v: Vector3 = item["vel"]
							v.y -= 19.5 * delta
							item["vel"] = v
							cm.position += v * delta
							cm.rotation += (item["ang_vel"] as Vector3) * delta
							cm.scale = Vector3.ONE * scale_k

		var player := _resolve_player()
		if not _is_climbing(player):
			return
		var bodies := _get_active_bodies(player)
		if bodies.is_empty():
			return

		var inv_xf := global_transform.affine_inverse()
		for slot in _slots:
			if bool(slot["broken"]) or float(slot["cooldown"]) > 0.0:
				continue
			var cx := float(slot["cx"])
			var door_w := float(slot["door_w"])
			var door_h := float(slot["door_h"])
			var hit_local := Vector3.ZERO
			var hit_found := false

			for rb in bodies:
				if not rb.global_position.is_finite():
					continue
				var lp := inv_xf * rb.global_position
				if absf(lp.x - cx) <= door_w * 0.48 and lp.y >= -0.25 and lp.y <= door_h + 0.35 and absf(lp.z) <= 1.05:
					hit_local = lp
					hit_found = true
					break

			if not hit_found:
				continue

			# Determine which Z side the player approached from
			var player_side_z := 1.0 if hit_local.z >= 0.0 else -1.0
			if bool(slot["is_real"]):
				# Debris flies AWAY from the player's side
				_shatter_real_door(slot, -player_side_z)
			else:
				# Fake door bounces player BACK toward the side they came from
				_bonk_fake_door(slot, player, player_side_z)


static func spawn_breakaway_gate(
	parent: Node3D,
	origin: Vector3,
	door_count: int = 3,
	gate_width: float = 10.5,
	yaw_deg: float = 0.0,
	theme: String = "tokyo",
	cfg: Dictionary = {}
) -> Node3D:
	var node := BreakawayGateObstacle.new()
	node.name = str(cfg.get("name", "BreakawayGate"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, door_count, gate_width, yaw_deg, theme, cfg)
	return node


# ==============================================================================
# 9. BOUNCE CHAIN (Trampoline / Mushroom / Satellite Dish / Cloud-Pad Chain)
# ==============================================================================

class BounceChainObstacle extends ExpansionCBase:
	var _positions: Array[Vector3] = []
	var _bounce_up: float = 15.5
	var _forward_boost: float = 6.5
	var _pad_radius: float = 1.85
	var _pad_height: float = 0.56
	var _theme: String = "knoll"
	var _pads: Array[Dictionary] = []
	var _combo_count: int = 0
	var _combo_timer: float = 0.0

	func setup(
		positions: Array[Vector3],
		bounce_up: float,
		forward_boost: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_positions = positions.duplicate()
		_bounce_up = clampf(bounce_up, 6.0, 34.0)
		_forward_boost = clampf(forward_boost, 0.0, 22.0)
		_pad_radius = clampf(float(cfg.get("pad_radius", 1.85)), 0.8, 4.5)
		_pad_height = clampf(float(cfg.get("pad_height", 0.56)), 0.30, 1.4)
		_theme = ThemeFactory._norm_theme(theme)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_pads.clear()

		for i in range(_positions.size()):
			var pos: Vector3 = _positions[i]
			var aim_dir := Vector3.FORWARD
			if i < _positions.size() - 1:
				var delta_xz := Vector3(_positions[i + 1].x - pos.x, 0.0, _positions[i + 1].z - pos.z)
				if delta_xz.length_squared() > 0.01:
					aim_dir = delta_xz.normalized()
			elif _positions.size() >= 2:
				var prev_xz := Vector3(pos.x - _positions[i - 1].x, 0.0, pos.z - _positions[i - 1].z)
				if prev_xz.length_squared() > 0.01:
					aim_dir = prev_xz.normalized()
			elif cfg.has("final_dir") and cfg["final_dir"] is Vector3:
				var fd: Vector3 = cfg["final_dir"]
				fd.y = 0.0
				if fd.length_squared() > 0.01:
					aim_dir = fd.normalized()

			var pad_root := Node3D.new()
			pad_root.name = "BouncePad_%d" % i
			pad_root.position = pos
			add_child(pad_root)

			# Solid base collider
			var body := StaticBody3D.new()
			body.name = "PadBaseBody"
			body.collision_layer = 1
			body.collision_mask = 0
			var pm := PhysicsMaterial.new()
			pm.friction = 0.72
			pm.bounce = 0.35
			body.physics_material_override = pm
			pad_root.add_child(body)

			var col := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = _pad_radius
			cyl.height = _pad_height
			col.shape = cyl
			col.position = Vector3(0.0, _pad_height * 0.5, 0.0)
			body.add_child(col)

			var visual_pivot := Node3D.new()
			visual_pivot.name = "BounceVisualPivot"
			pad_root.add_child(visual_pivot)

			var rim_mat := _build_themed_pad_visual(visual_pivot, pal, aim_dir, i < _positions.size() - 1)

			_pads.append({
				"index": i,
				"pos": pos,
				"aim_dir": aim_dir,
				"is_last": i == _positions.size() - 1,
				"root": pad_root,
				"visual_pivot": visual_pivot,
				"rim_mat": rim_mat,
				"base_rim_col": rim_mat.albedo_color if rim_mat != null else Color.WHITE,
				"cooldown": 0.0,
				"squash": 0.0,
			})

		reset_platform()

	func _build_themed_pad_visual(
		parent: Node3D,
		pal: Dictionary,
		aim_dir: Vector3,
		show_chevron: bool
	) -> StandardMaterial3D:
		var r := _pad_radius
		var h := _pad_height
		var glow_col: Color = pal["glow"]
		var rim_mat := _make_dynamic_mat(glow_col, 0.22, 0.25, glow_col, 1.45)

		match _theme:
			"knoll", "beanstalk":
				# Giant red-spotted mushroom!
				var stalk_mat := _make_dynamic_mat(Color(0.94, 0.89, 0.78), 0.76, 0.02)
				var cap_mat := _make_dynamic_mat(Color(0.86, 0.14, 0.14), 0.42, 0.06)
				var spot_mat := _make_dynamic_mat(Color(0.98, 0.96, 0.88), 0.60, 0.02)
				rim_mat = _make_dynamic_mat(Color(1.0, 0.86, 0.34), 0.25, 0.15, Color(1.0, 0.82, 0.28), 1.35)

				var stalk := MeshInstance3D.new()
				var stalk_m := CylinderMesh.new()
				stalk_m.top_radius = r * 0.42
				stalk_m.bottom_radius = r * 0.56
				stalk_m.height = h * 1.15
				stalk_m.radial_segments = 18
				stalk.mesh = stalk_m
				stalk.material_override = stalk_mat
				stalk.position = Vector3(0.0, h * 0.12, 0.0)
				parent.add_child(stalk)

				var cap := MeshInstance3D.new()
				var cap_m := SphereMesh.new()
				cap_m.radius = r
				cap_m.height = h * 1.45
				cap_m.radial_segments = 24
				cap_m.rings = 12
				cap.mesh = cap_m
				cap.material_override = cap_mat
				cap.position = Vector3(0.0, h * 0.55, 0.0)
				parent.add_child(cap)

				# Raised white spots around mushroom cap
				var spot_m := SphereMesh.new()
				spot_m.radius = r * 0.18
				spot_m.height = r * 0.12
				spot_m.radial_segments = 12
				spot_m.rings = 6
				for s_i in range(6):
					var ang := (TAU * float(s_i)) / 6.0
					var spot := MeshInstance3D.new()
					spot.mesh = spot_m
					spot.material_override = spot_mat
					spot.position = Vector3(cos(ang) * r * 0.56, h * 1.06, sin(ang) * r * 0.56)
					parent.add_child(spot)
				var top_spot := MeshInstance3D.new()
				top_spot.mesh = spot_m
				top_spot.material_override = spot_mat
				top_spot.position = Vector3(0.0, h * 1.24, 0.0)
				parent.add_child(top_spot)

			"mars":
				# Rover satellite dish pad!
				var metal_mat := _make_dynamic_mat(Color(0.76, 0.78, 0.82), 0.28, 0.82)
				var dark_mat := _make_dynamic_mat(Color(0.24, 0.20, 0.20), 0.52, 0.58)
				rim_mat = _make_dynamic_mat(Color(1.0, 0.54, 0.14), 0.20, 0.35, Color(1.0, 0.48, 0.10), 1.65)

				var ped := MeshInstance3D.new()
				var ped_m := CylinderMesh.new()
				ped_m.top_radius = r * 0.36
				ped_m.bottom_radius = r * 0.62
				ped_m.height = h * 0.85
				ped_m.radial_segments = 14
				ped.mesh = ped_m
				ped.material_override = dark_mat
				ped.position = Vector3(0.0, h * 0.30, 0.0)
				parent.add_child(ped)

				var dish := MeshInstance3D.new()
				var dish_m := CylinderMesh.new()
				dish_m.top_radius = r * 1.02
				dish_m.bottom_radius = r * 0.42
				dish_m.height = h * 0.58
				dish_m.radial_segments = 24
				dish.mesh = dish_m
				dish.material_override = metal_mat
				dish.position = Vector3(0.0, h * 0.72, 0.0)
				parent.add_child(dish)

				var beacon := MeshInstance3D.new()
				var bm := SphereMesh.new()
				bm.radius = r * 0.22
				bm.height = r * 0.22
				bm.radial_segments = 14
				bm.rings = 8
				beacon.mesh = bm
				beacon.material_override = rim_mat
				beacon.position = Vector3(0.0, h * 0.98, 0.0)
				parent.add_child(beacon)

			"mustard_heaven":
				# Puffy golden mustard cloud pad!
				var cloud_mat := _make_dynamic_mat(Color(1.0, 0.84, 0.22), 0.72, 0.04, Color(1.0, 0.78, 0.12), 0.28)
				var cream_mat := _make_dynamic_mat(Color(1.0, 0.94, 0.68), 0.68, 0.02, Color(1.0, 0.90, 0.48), 0.22)
				rim_mat = _make_dynamic_mat(Color(1.0, 0.94, 0.42), 0.18, 0.15, Color(1.0, 0.88, 0.22), 1.60)

				var center_puff := MeshInstance3D.new()
				var cp_m := SphereMesh.new()
				cp_m.radius = r * 0.78
				cp_m.height = h * 1.65
				cp_m.radial_segments = 18
				cp_m.rings = 10
				center_puff.mesh = cp_m
				center_puff.material_override = cloud_mat
				center_puff.position = Vector3(0.0, h * 0.56, 0.0)
				parent.add_child(center_puff)

				var lobe_m := SphereMesh.new()
				lobe_m.radius = r * 0.50
				lobe_m.height = h * 1.35
				lobe_m.radial_segments = 14
				lobe_m.rings = 8
				for k in range(6):
					var ang := (TAU * float(k)) / 6.0
					var lobe := MeshInstance3D.new()
					lobe.mesh = lobe_m
					lobe.material_override = cream_mat if (k % 2 == 0) else cloud_mat
					lobe.position = Vector3(cos(ang) * r * 0.56, h * 0.50, sin(ang) * r * 0.56)
					parent.add_child(lobe)

			_:
				# Neon spring pad (default)
				var base_mat := _make_dynamic_mat(pal["body"] as Color, 0.32, 0.68)
				var top_mat := _make_dynamic_mat(pal["top"] as Color, 0.24, 0.42)
				var spring_mat := _make_dynamic_mat(Color(0.84, 0.86, 0.90), 0.22, 0.88)

				var base := MeshInstance3D.new()
				var base_m := CylinderMesh.new()
				base_m.top_radius = r * 0.88
				base_m.bottom_radius = r * 0.96
				base_m.height = h * 0.36
				base_m.radial_segments = 22
				base.mesh = base_m
				base.material_override = base_mat
				base.position = Vector3(0.0, h * 0.18, 0.0)
				parent.add_child(base)

				# Spring coil ring
				var coil := MeshInstance3D.new()
				coil.mesh = MeshKit.make_torus(r * 0.58, 0.10, 22, 10)
				coil.material_override = spring_mat
				coil.position = Vector3(0.0, h * 0.48, 0.0)
				parent.add_child(coil)

				# Bouncy top disc
				var disc := MeshInstance3D.new()
				var disc_m := CylinderMesh.new()
				disc_m.top_radius = r * 0.96
				disc_m.bottom_radius = r * 0.92
				disc_m.height = h * 0.30
				disc_m.radial_segments = 24
				disc.mesh = disc_m
				disc.material_override = top_mat
				disc.position = Vector3(0.0, h * 0.82, 0.0)
				parent.add_child(disc)

		# Glowing bouncy rim around the pad
		var rim := MeshInstance3D.new()
		rim.mesh = MeshKit.make_torus(r * 0.96, 0.11, 26, 12)
		rim.material_override = rim_mat
		rim.position = Vector3(0.0, h * 0.88, 0.0)
		parent.add_child(rim)

		# Optional directional chevron pointing toward the next pad in the chain
		if show_chevron and aim_dir.length_squared() > 0.01:
			var chev_root := Node3D.new()
			chev_root.position = Vector3(0.0, h * 1.12, 0.0)
			chev_root.basis = _basis_from_forward_z(-aim_dir)
			parent.add_child(chev_root)
			for side in [-1.0, 1.0]:
				var bar := MeshInstance3D.new()
				bar.mesh = MeshKit.make_beveled_box(Vector3(r * 0.42, 0.07, 0.14), 0.02)
				bar.material_override = rim_mat
				bar.position = Vector3(side * r * 0.14, 0.0, -r * 0.06)
				bar.rotation.y = side * -0.58
				chev_root.add_child(bar)

		return rim_mat

	func reset_platform() -> void:
		_combo_count = 0
		_combo_timer = 0.0
		for pad in _pads:
			pad["cooldown"] = 0.0
			pad["squash"] = 0.0
			var vp: Node3D = pad["visual_pivot"]
			if is_instance_valid(vp):
				vp.scale = Vector3.ONE
			var rmat: StandardMaterial3D = pad["rim_mat"]
			if rmat != null:
				var bc: Color = pad["base_rim_col"]
				rmat.albedo_color = bc
				rmat.emission = bc
				rmat.emission_energy_multiplier = 1.45

	func is_point_safe(world_pos: Vector3) -> bool:
		for pad in _pads:
			var pos: Vector3 = pad["pos"]
			var dist_xz := Vector2(world_pos.x - pos.x, world_pos.z - pos.z).length()
			if dist_xz <= _pad_radius + 0.45 and absf(world_pos.y - (pos.y + _pad_height)) <= 1.8:
				return true
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		if _combo_timer > 0.0:
			_combo_timer = maxf(0.0, _combo_timer - delta)
			if _combo_timer <= 0.0:
				_combo_count = 0

		# Animate squash-and-stretch and decrement cooldowns
		for pad in _pads:
			if float(pad["cooldown"]) > 0.0:
				pad["cooldown"] = maxf(0.0, float(pad["cooldown"]) - delta)

			var sq := float(pad["squash"])
			var vp: Node3D = pad["visual_pivot"]
			var rmat: StandardMaterial3D = pad["rim_mat"]
			var bc: Color = pad["base_rim_col"]

			if sq > 0.0:
				sq = maxf(0.0, sq - delta)
				pad["squash"] = sq
				var progress := 1.0 - (sq / 0.42)
				if is_instance_valid(vp):
					if progress < 0.24:
						var t := progress / 0.24
						vp.scale = Vector3(lerpf(1.0, 1.36, t), lerpf(1.0, 0.50, t), lerpf(1.0, 1.36, t))
					elif progress < 0.60:
						var t := (progress - 0.24) / 0.36
						vp.scale = Vector3(lerpf(1.36, 0.84, t), lerpf(0.50, 1.34, t), lerpf(1.36, 0.84, t))
					else:
						var t := (progress - 0.60) / 0.40
						vp.scale = Vector3(lerpf(0.84, 1.0, t), lerpf(1.34, 1.0, t), lerpf(0.84, 1.0, t))
				if rmat != null:
					var boost := maxf(0.0, 1.0 - progress * 1.35)
					rmat.emission_energy_multiplier = 1.45 + boost * 3.4
					rmat.albedo_color = bc.lerp(Color.WHITE, boost * 0.55)
			elif is_instance_valid(vp) and vp.scale != Vector3.ONE:
				vp.scale = Vector3.ONE
				if rmat != null:
					rmat.albedo_color = bc
					rmat.emission_energy_multiplier = 1.45

		var player := _resolve_player()
		if not _is_climbing(player):
			return
		var torso := _get_torso(player)
		if torso == null or not torso.global_position.is_finite():
			return

		var tp := torso.global_position
		var foot_y := tp.y - 0.65

		for pad in _pads:
			if float(pad["cooldown"]) > 0.0:
				continue
			var pos: Vector3 = pad["pos"]
			var top_y := pos.y + _pad_height
			var dist_xz := Vector2(tp.x - pos.x, tp.z - pos.z).length()
			if dist_xz <= _pad_radius + 0.25 and absf(foot_y - top_y) <= 1.2:
				pad["cooldown"] = 0.38
				pad["squash"] = 0.42

				var aim_dir: Vector3 = pad["aim_dir"]
				var boost_mag := _forward_boost * (0.85 if bool(pad["is_last"]) else 1.0)
				var launch_vel := Vector3(aim_dir.x * boost_mag, _bounce_up, aim_dir.z * boost_mag)

				for rb in _get_active_bodies(player):
					rb.sleeping = false
					if launch_vel.is_finite():
						rb.linear_velocity = launch_vel

				_combo_count += 1
				_combo_timer = 3.2
				if player.has_method("trigger_impact_crunch"):
					player.trigger_impact_crunch(pos + Vector3(0.0, _pad_height, 0.0), 0.68)
				if player.has_method("trigger_trick_callout") and _combo_count >= 2:
					player.trigger_trick_callout("BOUNCE CHAIN x%d!" % _combo_count, 1.15)
				var am := get_node_or_null("/root/AudioManager")
				if am != null and am.has_method("play_spring_boing"):
					am.play_spring_boing()
				break


static func spawn_bounce_chain(
	parent: Node3D,
	positions: Array[Vector3],
	bounce_up: float = 15.5,
	forward_boost: float = 6.5,
	theme: String = "knoll",
	cfg: Dictionary = {}
) -> Node3D:
	var node := BounceChainObstacle.new()
	node.name = str(cfg.get("name", "BounceChain"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(positions, bounce_up, forward_boost, theme, cfg)
	return node


# ==============================================================================
# 10. DOMINO WALKWAY (End-to-End Hinged Tilting Planks on Central Axle Rod)
# ==============================================================================

class DominoWalkwayObstacle extends ExpansionCBase:
	var _origin: Vector3 = Vector3.ZERO
	var _plank_count: int = 4
	var _plank_length: float = 4.2
	var _plank_width: float = 3.6
	var _plank_thickness: float = 0.36
	var _gap: float = 0.32
	var _yaw_rad: float = 0.0
	var _theme: String = "volcano"

	var _max_tilt_rad: float = deg_to_rad(34.0)
	var _stiffness: float = 6.2
	var _damping: float = 3.2
	var _torque_strength: float = 10.5

	var _planks: Array[Dictionary] = []

	func setup(
		origin: Vector3,
		plank_count: int,
		plank_length: float,
		plank_width: float,
		yaw_deg: float,
		theme: String,
		cfg: Dictionary
	) -> void:
		_origin = origin
		_plank_count = clampi(plank_count, 1, 16)
		_plank_length = clampf(plank_length, 1.5, 10.0)
		_plank_width = clampf(plank_width, 1.6, 8.0)
		_plank_thickness = clampf(float(cfg.get("plank_thickness", 0.36)), 0.20, 0.85)
		_gap = clampf(float(cfg.get("gap", 0.32)), 0.08, 1.4)
		_yaw_rad = deg_to_rad(yaw_deg)
		_theme = ThemeFactory._norm_theme(theme)

		_max_tilt_rad = deg_to_rad(clampf(float(cfg.get("max_tilt_deg", 34.0)), 12.0, 52.0))
		_stiffness = clampf(float(cfg.get("stiffness", 6.2)), 1.5, 22.0)
		_damping = clampf(float(cfg.get("damping", 3.2)), 0.8, 12.0)
		_torque_strength = clampf(float(cfg.get("torque_strength", 10.5)), 3.0, 28.0)

		var pal: Dictionary = ThemeFactory._get_palette(_theme)
		_build_axle_and_planks(pal)
		reset_platform()

	func _build_axle_and_planks(pal: Dictionary) -> void:
		var step := _plank_length + _gap
		var total_len := float(_plank_count) * _plank_length + float(maxi(0, _plank_count - 1)) * _gap
		var axle_y := -_plank_thickness * 0.5 - 0.14

		var axle_mat := _make_dynamic_mat(Color(0.32, 0.34, 0.38), 0.32, 0.82)
		var glow_col: Color = pal["glow"]
		var rail_mat := _make_dynamic_mat(glow_col, 0.24, 0.30, glow_col, 0.95)

		# Central longitudinal axle rod running along -Z
		var axle_mi := MeshInstance3D.new()
		axle_mi.name = "CentralAxleRod"
		var axle_m := CylinderMesh.new()
		axle_m.top_radius = 0.14
		axle_m.bottom_radius = 0.14
		axle_m.height = total_len + 0.8
		axle_m.radial_segments = 16
		axle_mi.mesh = axle_m
		axle_mi.material_override = axle_mat
		axle_mi.position = Vector3(0.0, axle_y, -total_len * 0.5)
		axle_mi.rotation.x = PI * 0.5
		add_child(axle_mi)

		# End axle support brackets
		for z_end in [0.28, -(total_len + 0.28)]:
			var bracket := MeshInstance3D.new()
			bracket.mesh = MeshKit.make_beveled_box(Vector3(0.56, 0.68, 0.32), 0.04)
			bracket.material_override = axle_mat
			bracket.position = Vector3(0.0, axle_y - 0.12, z_end)
			add_child(bracket)

		_planks.clear()
		var deck_size := Vector3(_plank_width, _plank_thickness, _plank_length)
		for i in range(_plank_count):
			var cz := -(_plank_length * 0.5 + float(i) * step)

			var body := AnimatableBody3D.new()
			body.name = "DominoPlank_%d" % i
			body.sync_to_physics = false
			body.collision_layer = 1
			body.collision_mask = 0
			var pm := PhysicsMaterial.new()
			pm.friction = 0.88
			pm.bounce = 0.02
			body.physics_material_override = pm
			body.position = Vector3(0.0, 0.0, cz)
			add_child(body)

			var col := CollisionShape3D.new()
			col.name = "PlankCollider"
			var box := BoxShape3D.new()
			box.size = deck_size
			col.shape = box
			body.add_child(col)

			# Themed sculpted deck visual
			var deck_vis := ThemeFactory.make_deck_visual(_theme, deck_size)
			body.add_child(deck_vis)

			# Center balance line & glowing side rails so tilt reads instantaneously
			var spine := MeshInstance3D.new()
			spine.mesh = MeshKit.make_beveled_box(Vector3(0.18, 0.06, _plank_length * 0.94), 0.01)
			spine.material_override = axle_mat
			spine.position = Vector3(0.0, _plank_thickness * 0.5 + 0.02, 0.0)
			body.add_child(spine)

			for x_side in [-1.0, 1.0]:
				var rail := MeshInstance3D.new()
				rail.mesh = MeshKit.make_beveled_box(Vector3(0.10, 0.10, _plank_length * 0.96), 0.02)
				rail.material_override = rail_mat
				rail.position = Vector3(x_side * (_plank_width * 0.5 - 0.06), _plank_thickness * 0.5 + 0.03, 0.0)
				body.add_child(rail)

			# Underside hinge collar around axle
			var collar := MeshInstance3D.new()
			collar.mesh = MeshKit.make_beveled_box(Vector3(0.44, 0.28, _plank_length * 0.36), 0.03)
			collar.material_override = axle_mat
			collar.position = Vector3(0.0, axle_y + 0.04, 0.0)
			body.add_child(collar)

			_planks.append({
				"index": i,
				"cz": cz,
				"body": body,
				"tilt_rad": 0.0,
				"tilt_vel": 0.0,
			})

	func reset_platform() -> void:
		if is_inside_tree():
			global_position = _origin
		else:
			position = _origin
		rotation = Vector3(0.0, _yaw_rad, 0.0)

		for plank in _planks:
			plank["tilt_rad"] = 0.0
			plank["tilt_vel"] = 0.0
			var body: AnimatableBody3D = plank["body"]
			if is_instance_valid(body):
				body.position = Vector3(0.0, 0.0, float(plank["cz"]))
				body.rotation = Vector3.ZERO

	func is_point_safe(world_pos: Vector3) -> bool:
		if not is_inside_tree():
			return false
		var lp := global_transform.affine_inverse() * world_pos
		for plank in _planks:
			var cz := float(plank["cz"])
			if absf(lp.z - cz) <= _plank_length * 0.5 + 0.25 and absf(lp.x) <= _plank_width * 0.5 + 0.25:
				if absf(lp.y) <= 2.2 and absf(float(plank["tilt_rad"])) < deg_to_rad(24.0):
					return true
		return false

	func _physics_process(delta: float) -> void:
		if delta <= 0.0 or not is_finite(delta):
			return
		var player := _resolve_player()
		var climbing := _is_climbing(player)
		var torso := _get_torso(player) if climbing else null
		var weight_mult := _get_weight_multiplier(player) if climbing else 1.0
		var inv_xf := global_transform.affine_inverse()

		var torso_local := Vector3.ZERO
		var has_torso := torso != null and torso.global_position.is_finite()
		if has_torso:
			torso_local = inv_xf * torso.global_position

		# Also check 3rd-leg limbs so a huge Adult/Old 3rd leg tilts the plank even harder!
		var limb_locals: Array[Vector3] = []
		if has_torso:
			for prop in ["giant_thigh", "broken_shin", "giant_foot"]:
				var c: Variant = player.get(prop)
				if c is RigidBody3D and is_instance_valid(c):
					var rb := c as RigidBody3D
					if rb.visible and not rb.freeze and rb.global_position.is_finite():
						limb_locals.append(inv_xf * rb.global_position)

		var half_l := _plank_length * 0.5
		var half_w := _plank_width * 0.5
		var creak_triggered := false

		for plank in _planks:
			var cz := float(plank["cz"])
			var torque := 0.0

			if has_torso:
				var dz := torso_local.z - cz
				if absf(dz) <= half_l + 0.45 and absf(torso_local.x) <= half_w + 0.65 and torso_local.y >= -0.65 and torso_local.y <= 2.45:
					var eff_x := torso_local.x
					var eff_weight := 1.0
					# Blend in active 3rd-leg lateral leverage
					for lp in limb_locals:
						if absf(lp.z - cz) <= half_l + 0.75 and absf(lp.x) <= half_w + 1.25 and lp.y >= -0.9 and lp.y <= 2.4:
							eff_x += lp.x * 0.45
							eff_weight += 0.45
					var avg_x := eff_x / eff_weight
					var norm_x := clampf(avg_x / maxf(0.4, half_w), -1.35, 1.35)
					# Right-hand rule: weight at +X pushes +X down -> negative rotation.z
					torque = -norm_x * _torque_strength * weight_mult

			var tilt_rad := float(plank["tilt_rad"])
			var tilt_vel := float(plank["tilt_vel"])
			var accel := torque - tilt_rad * _stiffness - tilt_vel * _damping
			tilt_vel += accel * delta
			tilt_rad += tilt_vel * delta

			if tilt_rad > _max_tilt_rad:
				tilt_rad = _max_tilt_rad
				if tilt_vel > 0.0:
					tilt_vel = 0.0
			elif tilt_rad < -_max_tilt_rad:
				tilt_rad = -_max_tilt_rad
				if tilt_vel < 0.0:
					tilt_vel = 0.0

			if absf(torque) > 0.15 and absf(tilt_vel) > 0.25:
				creak_triggered = true

			plank["tilt_rad"] = tilt_rad
			plank["tilt_vel"] = tilt_vel

			var body: AnimatableBody3D = plank["body"]
			if is_instance_valid(body):
				body.position = Vector3(0.0, 0.0, cz)
				body.rotation = Vector3(0.0, 0.0, tilt_rad)

		if creak_triggered:
			var am := get_node_or_null("/root/AudioManager")
			if am != null and am.has_method("play_seesaw_creak"):
				am.play_seesaw_creak()


static func spawn_domino_walkway(
	parent: Node3D,
	origin: Vector3,
	plank_count: int = 4,
	plank_length: float = 4.2,
	plank_width: float = 3.6,
	yaw_deg: float = 0.0,
	theme: String = "volcano",
	cfg: Dictionary = {}
) -> Node3D:
	var node := DominoWalkwayObstacle.new()
	node.name = str(cfg.get("name", "DominoWalkway"))
	if is_instance_valid(parent):
		parent.add_child(node)
	node.setup(origin, plank_count, plank_length, plank_width, yaw_deg, theme, cfg)
	return node
