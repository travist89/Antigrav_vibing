extends RefCounted

## High-Poly Themed Platform, Hazard & NPC Carrier Visual Factory (Godot 4.6.1).
## Builds sculpted, silhouette-distinct platform decks, living NPC carriers,
## readable spinning rollers, themed swinging pendulums, and bouncy spring pads
## for all 11 custom maps using HighPolyMeshKit.

const MeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")

static var _mat_cache: Dictionary = {}


# ------------------------------------------------------------------------------
# Theme Palettes (All 11 Maps)
# ------------------------------------------------------------------------------

static func _norm_theme(theme_id: String) -> String:
	var t := theme_id.strip_edges().to_lower()
	if _get_palette_raw(t).is_empty():
		return "knoll"
	return t


static func _get_palette(theme_id: String, accent_override: Color = Color(0, 0, 0, 0)) -> Dictionary:
	var t := _norm_theme(theme_id)
	var pal: Dictionary = _get_palette_raw(t).duplicate()
	if accent_override.a > 0.01:
		pal["accent"] = accent_override
		pal["glow"] = accent_override
	return pal


static func _get_palette_raw(t: String) -> Dictionary:
	match t:
		"beanstalk":
			return {
				"top": Color(0.18, 0.56, 0.22),
				"body": Color(0.12, 0.40, 0.16),
				"under": Color(0.24, 0.34, 0.14),
				"trim": Color(0.88, 0.72, 0.22),
				"accent": Color(0.98, 0.84, 0.26),
				"glow": Color(0.68, 1.0, 0.36),
				"rough": 0.62,
				"metal": 0.08,
			}
		"knoll":
			return {
				"top": Color(0.56, 0.38, 0.22),
				"body": Color(0.42, 0.27, 0.15),
				"under": Color(0.30, 0.20, 0.12),
				"trim": Color(0.88, 0.74, 0.30),
				"accent": Color(0.95, 0.80, 0.32),
				"glow": Color(1.0, 0.86, 0.38),
				"rough": 0.72,
				"metal": 0.05,
			}
		"san_francisco":
			return {
				"top": Color(0.68, 0.14, 0.16),
				"body": Color(0.26, 0.28, 0.32),
				"under": Color(0.18, 0.20, 0.24),
				"trim": Color(0.90, 0.74, 0.28),
				"accent": Color(0.96, 0.80, 0.32),
				"glow": Color(1.0, 0.84, 0.36),
				"rough": 0.42,
				"metal": 0.55,
			}
		"great_wall":
			return {
				"top": Color(0.64, 0.60, 0.52),
				"body": Color(0.48, 0.44, 0.38),
				"under": Color(0.56, 0.16, 0.14),
				"trim": Color(0.18, 0.74, 0.54),
				"accent": Color(0.22, 0.86, 0.62),
				"glow": Color(0.28, 0.96, 0.68),
				"rough": 0.58,
				"metal": 0.18,
			}
		"snowy":
			return {
				"top": Color(0.84, 0.94, 1.0),
				"body": Color(0.54, 0.78, 0.92),
				"under": Color(0.34, 0.60, 0.80),
				"trim": Color(0.42, 0.92, 1.0),
				"accent": Color(0.52, 0.96, 1.0),
				"glow": Color(0.45, 0.94, 1.0),
				"rough": 0.24,
				"metal": 0.10,
			}
		"tokyo":
			return {
				"top": Color(0.14, 0.15, 0.20),
				"body": Color(0.10, 0.11, 0.16),
				"under": Color(0.06, 0.08, 0.12),
				"trim": Color(1.0, 0.18, 0.72),
				"accent": Color(0.12, 0.94, 1.0),
				"glow": Color(1.0, 0.20, 0.74),
				"rough": 0.22,
				"metal": 0.78,
			}
		"olympus":
			return {
				"top": Color(0.95, 0.93, 0.88),
				"body": Color(0.86, 0.83, 0.76),
				"under": Color(0.76, 0.72, 0.64),
				"trim": Color(0.95, 0.78, 0.28),
				"accent": Color(1.0, 0.86, 0.36),
				"glow": Color(1.0, 0.88, 0.44),
				"rough": 0.34,
				"metal": 0.22,
			}
		"mars":
			return {
				"top": Color(0.72, 0.34, 0.16),
				"body": Color(0.34, 0.32, 0.34),
				"under": Color(0.22, 0.20, 0.22),
				"trim": Color(0.98, 0.56, 0.18),
				"accent": Color(0.24, 0.86, 1.0),
				"glow": Color(1.0, 0.58, 0.18),
				"rough": 0.38,
				"metal": 0.68,
			}
		"volcano":
			return {
				"top": Color(0.16, 0.14, 0.15),
				"body": Color(0.11, 0.10, 0.11),
				"under": Color(0.24, 0.10, 0.06),
				"trim": Color(1.0, 0.36, 0.06),
				"accent": Color(1.0, 0.56, 0.12),
				"glow": Color(1.0, 0.38, 0.05),
				"rough": 0.68,
				"metal": 0.16,
			}
		"valhalla":
			return {
				"top": Color(0.14, 0.12, 0.22),
				"body": Color(0.10, 0.09, 0.18),
				"under": Color(0.18, 0.14, 0.28),
				"trim": Color(0.96, 0.80, 0.30),
				"accent": Color(0.46, 0.86, 1.0),
				"glow": Color(0.76, 0.58, 1.0),
				"rough": 0.28,
				"metal": 0.52,
			}
		"mustard_heaven":
			return {
				"top": Color(0.96, 0.78, 0.20),
				"body": Color(0.98, 0.84, 0.32),
				"under": Color(0.92, 0.72, 0.18),
				"trim": Color(1.0, 0.92, 0.44),
				"accent": Color(1.0, 0.95, 0.60),
				"glow": Color(1.0, 0.90, 0.36),
				"rough": 0.52,
				"metal": 0.12,
			}
		_:
			return {}


# ------------------------------------------------------------------------------
# Material & Mesh Helpers
# ------------------------------------------------------------------------------

static func _mat(
	col: Color,
	rough: float = 0.55,
	metal: float = 0.10,
	emit_energy: float = 0.0,
	alpha: float = 1.0
) -> StandardMaterial3D:
	var key := "%.2f_%.2f_%.2f_%.2f_%.2f_%.2f_%.2f" % [
		col.r, col.g, col.b, rough, metal, emit_energy, alpha
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if emit_energy > 0.001:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_cache[key] = m
	return m


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadows: bool = true
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadows
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)
	return mi


static func _sphere(radius: float, segs: int = 18, rings: int = 12) -> SphereMesh:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = rings
	return sm


static func _cyl(top_r: float, bot_r: float, h: float, segs: int = 18) -> CylinderMesh:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	return cm


static func _cap(radius: float, h: float, segs: int = 14) -> CapsuleMesh:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = maxf(radius * 2.0 + 0.02, h)
	cm.radial_segments = segs
	return cm


## Adds a crisp glowing perimeter trim around a rectangular deck near y = 0.0
## so players can judge landing edges effortlessly in 3D.
static func _add_glow_rim_bars(
	parent: Node3D,
	deck_size: Vector3,
	rim_mat: Material,
	y_offset: float = -0.055,
	thickness: float = 0.09
) -> void:
	var w := deck_size.x
	var d := deck_size.z
	var hx := w * 0.5
	var hz := d * 0.5
	var t := clampf(thickness, 0.05, minf(w, d) * 0.14)
	var bar_x := MeshKit.make_beveled_box(Vector3(w + t * 0.45, t, t), t * 0.25)
	var bar_z := MeshKit.make_beveled_box(Vector3(t, t, d + t * 0.45), t * 0.25)
	_add_mesh(parent, bar_x, rim_mat, Vector3(0.0, y_offset, -hz), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(parent, bar_x, rim_mat, Vector3(0.0, y_offset, hz), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(parent, bar_z, rim_mat, Vector3(-hx, y_offset, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(parent, bar_z, rim_mat, Vector3(hx, y_offset, 0.0), Vector3.ZERO, Vector3.ONE, false)


# ------------------------------------------------------------------------------
# 1. Deck Visual Builder
# ------------------------------------------------------------------------------

static func make_deck_visual(
	theme_id: String,
	deck_size: Vector3,
	accent_override: Color = Color(0, 0, 0, 0)
) -> Node3D:
	var t := _norm_theme(theme_id)
	var pal := _get_palette(t, accent_override)
	var root := Node3D.new()
	root.name = "DeckVisual_" + t

	var sz := Vector3(
		maxf(0.8, deck_size.x),
		maxf(0.28, deck_size.y),
		maxf(0.8, deck_size.z)
	)
	var top_col: Color = pal["top"]
	var body_col: Color = pal["body"]
	var under_col: Color = pal["under"]
	var trim_col: Color = pal["trim"]
	var accent_col: Color = pal["accent"]
	var glow_col: Color = pal["glow"]
	var rough: float = pal["rough"]
	var metal: float = pal["metal"]

	var top_mat := _mat(top_col, rough, metal)
	var body_mat := _mat(body_col, rough + 0.06, metal)
	var under_mat := _mat(under_col, rough + 0.10, metal * 0.8)
	var trim_mat := _mat(trim_col, 0.26, maxf(0.35, metal), 0.35)
	var glow_mat := _mat(glow_col, 0.20, 0.10, 1.45)

	match t:
		"mustard_heaven":
			_build_deck_mustard_heaven(root, sz, top_mat, body_mat, under_mat, glow_mat)
		"beanstalk":
			_build_deck_beanstalk(root, sz, top_mat, body_mat, trim_mat, glow_mat)
		"san_francisco":
			_build_deck_san_francisco(root, sz, top_mat, body_mat, under_mat, trim_mat, glow_mat)
		"tokyo":
			_build_deck_tokyo(root, sz, top_mat, body_mat, trim_mat, glow_mat, accent_col)
		"mars":
			_build_deck_mars(root, sz, top_mat, body_mat, under_mat, trim_mat, glow_mat, accent_col)
		"olympus":
			_build_deck_monumental(root, sz, top_mat, body_mat, trim_mat, glow_mat, true, false)
		"great_wall":
			_build_deck_monumental(root, sz, top_mat, body_mat, trim_mat, glow_mat, false, false)
		"valhalla":
			_build_deck_monumental(root, sz, top_mat, body_mat, trim_mat, glow_mat, true, true)
		"snowy":
			_build_deck_snowy(root, sz, top_mat, body_mat, under_mat, glow_mat)
		"volcano":
			_build_deck_volcano(root, sz, top_mat, body_mat, under_mat, glow_mat)
		_:
			# "knoll" & fallback
			_build_deck_knoll(root, sz, top_mat, body_mat, under_mat, trim_mat, glow_mat)

	return root


static func _build_deck_mustard_heaven(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	glow_mat: Material
) -> void:
	# Crisp honey-mustard walkable top terrace (top at y = 0.0)
	var cap_h := minf(sz.y * 0.42, 0.34)
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.94, cap_h, sz.z * 0.94), cap_h * 0.32)
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Sculpted billowy cluster of golden-mustard cloud puffs underneath (NO food items!)
	var puff_r := clampf(minf(sz.x, sz.z) * 0.28, 0.35, 1.35)
	var cloud_y := -maxf(cap_h * 0.95, sz.y * 0.56)
	var center_puff := MeshKit.make_sculpted_canopy(
		puff_r * 1.15,
		3,
		Vector3(sz.x * 0.44 / puff_r, clampf(sz.y * 0.52 / puff_r, 0.45, 1.1), sz.z * 0.44 / puff_r)
	)
	_add_mesh(root, center_puff, body_mat, Vector3(0.0, cloud_y, 0.0))

	var ring_count := 8
	for i in range(ring_count):
		var ang := float(i) / float(ring_count) * TAU
		var px := cos(ang) * sz.x * 0.34
		var pz := sin(ang) * sz.z * 0.34
		var py := cloud_y + sin(float(i) * 1.9) * minf(0.14, sz.y * 0.14)
		var puff := MeshKit.make_sculpted_canopy(puff_r * (0.78 + float(i % 2) * 0.14), i + 1, Vector3(1.15, 0.72, 1.15))
		_add_mesh(root, puff, under_mat if i % 2 == 0 else body_mat, Vector3(px, py, pz))

	# Radiant golden halo ring framing the top terrace
	var halo_r := maxf(sz.x, sz.z) * 0.51
	var halo := MeshKit.make_torus(halo_r, clampf(minf(sz.x, sz.z) * 0.032, 0.055, 0.13), 36, 12)
	var sx := (sz.x * 0.51) / maxf(0.1, halo_r)
	var sz_scale := (sz.z * 0.51) / maxf(0.1, halo_r)
	_add_mesh(root, halo, glow_mat, Vector3(0.0, -0.05, 0.0), Vector3.ZERO, Vector3(sx, 0.75, sz_scale), false)


static func _build_deck_beanstalk(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	trim_mat: Material,
	glow_mat: Material
) -> void:
	# Main emerald leaf terrace
	var cap_h := sz.y * 0.62
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.30, 0.18))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Sculpted organic underside leaf-bed & central midrib spine
	var under_h := maxf(0.16, sz.y - cap_h)
	var under_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.84, under_h, sz.z * 0.84), under_h * 0.30)
	_add_mesh(root, under_mesh, body_mat, Vector3(0.0, -cap_h - under_h * 0.5, 0.0))

	# Central golden-green leaf spine & diagonal vein ribs on underside
	var rib_r := clampf(minf(sz.x, sz.z) * 0.045, 0.06, 0.16)
	var midrib := _cyl(rib_r * 0.75, rib_r * 1.15, sz.z * 0.96, 12)
	_add_mesh(root, midrib, trim_mat, Vector3(0.0, -sz.y * 0.82, 0.0), Vector3(90.0, 0.0, 0.0))

	var num_ribs := 3
	for i in range(num_ribs):
		var z_pos := lerpf(-sz.z * 0.30, sz.z * 0.30, float(i) / float(max(1, num_ribs - 1)))
		var vein := _cyl(rib_r * 0.55, rib_r * 0.8, sz.x * 0.88, 10)
		_add_mesh(root, vein, body_mat, Vector3(0.0, -sz.y * 0.78, z_pos), Vector3(0.0, 0.0, 90.0))

	# Curled golden vine tendrils at the four corners
	var vine_mesh := MeshKit.make_horn(rib_r * 0.9, clampf(minf(sz.x, sz.z) * 0.22, 0.28, 0.70), 0.55, 10)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			var corner := Vector3(sx_i * sz.x * 0.46, -cap_h * 0.8, sz_i * sz.z * 0.46)
			var yaw := rad_to_deg(atan2(sx_i, sz_i))
			_add_mesh(root, vine_mesh, trim_mat, corner, Vector3(0.0, yaw, 130.0))

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.085)


static func _build_deck_san_francisco(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	trim_mat: Material,
	glow_mat: Material
) -> void:
	# Crimson cable-car roof deck (top at y = 0.0)
	var roof_h := sz.y * 0.48
	var roof_mesh := MeshKit.make_beveled_box(Vector3(sz.x, roof_h, sz.z), minf(roof_h * 0.30, 0.14))
	_add_mesh(root, roof_mesh, top_mat, Vector3(0.0, -roof_h * 0.5, 0.0))

	# Riveted steel I-beam girder frame underneath
	var girder_h := maxf(0.18, sz.y - roof_h)
	var girder_y := -roof_h - girder_h * 0.5
	var web := MeshKit.make_beveled_box(Vector3(sz.x * 0.86, girder_h * 0.85, sz.z * 0.86), 0.04)
	_add_mesh(root, web, body_mat, Vector3(0.0, girder_y, 0.0))

	var flange_h := girder_h * 0.22
	var bot_flange := MeshKit.make_beveled_box(Vector3(sz.x * 0.94, flange_h, sz.z * 0.94), 0.03)
	_add_mesh(root, bot_flange, under_mat, Vector3(0.0, -sz.y + flange_h * 0.5, 0.0))

	# Cross truss arches under the girder
	var arch := MeshKit.make_curved_arch(sz.x * 0.82, girder_h * 0.55, girder_h * 0.22, 0.14, 14)
	_add_mesh(root, arch, under_mat, Vector3(0.0, -sz.y, -sz.z * 0.42))
	_add_mesh(root, arch, under_mat, Vector3(0.0, -sz.y, sz.z * 0.42))

	# Brass corner rivets / rail stanchions (kept strictly flush at/below deck top for 100% open sky!)
	var post := _cyl(0.06, 0.075, roof_h * 0.96, 10)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			_add_mesh(root, post, trim_mat, Vector3(sx_i * sz.x * 0.47, -roof_h * 0.52, sz_i * sz.z * 0.47))

	_add_glow_rim_bars(root, sz, glow_mat, -0.05, 0.085)


static func _build_deck_tokyo(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	trim_mat: Material,
	glow_mat: Material,
	accent_col: Color
) -> void:
	var cyan_glow := _mat(accent_col, 0.18, 0.15, 1.85)
	# Sleek dark-chrome top hover plate
	var cap_h := sz.y * 0.58
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.30, 0.14))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Recessed neon undercarriage
	var sub_h := maxf(0.14, sz.y - cap_h)
	var sub_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.82, sub_h, sz.z * 0.82), 0.05)
	_add_mesh(root, sub_mesh, body_mat, Vector3(0.0, -cap_h - sub_h * 0.5, 0.0))

	# Four glowing hover thruster pods underneath the corners
	var pod_r := clampf(minf(sz.x, sz.z) * 0.13, 0.18, 0.48)
	var pod_h := maxf(0.18, sub_h * 1.15)
	var pod_cyl := _cyl(pod_r, pod_r * 0.72, pod_h, 16)
	var pod_ring := MeshKit.make_torus(pod_r * 0.85, pod_r * 0.18, 20, 10)
	for sx_i: float in [-1.0, 1.0]:
		for sz_i: float in [-1.0, 1.0]:
			var px: float = sx_i * sz.x * 0.33
			var pz: float = sz_i * sz.z * 0.33
			_add_mesh(root, pod_cyl, body_mat, Vector3(px, -sz.y * 0.82, pz))
			_add_mesh(root, pod_ring, cyan_glow, Vector3(px, -sz.y * 1.02, pz), Vector3.ZERO, Vector3.ONE, false)

	# Dual magenta top rim + cyan under-rim
	_add_glow_rim_bars(root, sz, glow_mat, -0.05, 0.085)
	_add_glow_rim_bars(root, Vector3(sz.x * 0.86, sz.y, sz.z * 0.86), cyan_glow, -cap_h - 0.04, 0.06)


static func _build_deck_mars(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	trim_mat: Material,
	glow_mat: Material,
	accent_col: Color
) -> void:
	var ion_glow := _mat(accent_col, 0.16, 0.15, 1.9)
	# Pressurized orange-steel rover deck
	var cap_h := sz.y * 0.52
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.30, 0.16))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Heavy metallic chassis belly
	var sub_h := maxf(0.18, sz.y - cap_h)
	var sub_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.84, sub_h, sz.z * 0.84), 0.06)
	_add_mesh(root, sub_mesh, body_mat, Vector3(0.0, -cap_h - sub_h * 0.5, 0.0))

	# Four armored thruster pods with ion-blue exhaust rings
	var pod_r := clampf(minf(sz.x, sz.z) * 0.14, 0.20, 0.52)
	var bell := _cyl(pod_r * 0.65, pod_r * 1.05, sub_h * 1.15, 16)
	var core := MeshKit.make_torus(pod_r * 0.78, pod_r * 0.16, 18, 10)
	for sx_i: float in [-1.0, 1.0]:
		for sz_i: float in [-1.0, 1.0]:
			var px: float = sx_i * sz.x * 0.34
			var pz: float = sz_i * sz.z * 0.34
			_add_mesh(root, bell, under_mat, Vector3(px, -sz.y * 0.85, pz))
			_add_mesh(root, core, ion_glow, Vector3(px, -sz.y * 1.08, pz), Vector3.ZERO, Vector3.ONE, false)

	# Reinforced corner bumpers
	var bumper := MeshKit.make_beveled_box(Vector3(0.22, cap_h * 0.9, 0.22), 0.05)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			_add_mesh(root, bumper, trim_mat, Vector3(sx_i * sz.x * 0.47, -cap_h * 0.5, sz_i * sz.z * 0.47))

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.085)


static func _build_deck_monumental(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	trim_mat: Material,
	glow_mat: Material,
	is_fluted: bool,
	is_valhalla: bool
) -> void:
	# Stepped monumental temple / imperial / Bifrost plinth
	var cap_h := sz.y * 0.46
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.28, 0.14))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	var mid_h := maxf(0.16, (sz.y - cap_h) * 0.65)
	var mid_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.88, mid_h, sz.z * 0.88), 0.06)
	_add_mesh(root, mid_mesh, body_mat, Vector3(0.0, -cap_h - mid_h * 0.5, 0.0))

	var bot_h := maxf(0.10, sz.y - cap_h - mid_h)
	var bot_mesh := MeshKit.make_beveled_box(Vector3(sz.x * 0.72, bot_h, sz.z * 0.72), 0.05)
	_add_mesh(root, bot_mesh, trim_mat, Vector3(0.0, -cap_h - mid_h - bot_h * 0.5, 0.0))

	# Ornate fluted corner finials / capitals (strictly below y = 0.0 so decks & elevators always have 100% open sky!)
	var fin_r := clampf(minf(sz.x, sz.z) * 0.065, 0.10, 0.24)
	var fin_h := sz.y * 0.88
	var col_mesh: Mesh = (
		MeshKit.make_fluted_column(fin_r, fin_h, 10, 24)
		if is_fluted
		else _cyl(fin_r * 0.85, fin_r * 1.1, fin_h, 14)
	)
	var cap_ring := MeshKit.make_torus(fin_r * 1.05, fin_r * 0.24, 16, 8)
	for sx_i: float in [-1.0, 1.0]:
		for sz_i: float in [-1.0, 1.0]:
			var cx: float = sx_i * sz.x * 0.45
			var cz: float = sz_i * sz.z * 0.45
			_add_mesh(root, col_mesh, trim_mat, Vector3(cx, -fin_h * 0.54, cz))
			_add_mesh(root, cap_ring, glow_mat, Vector3(cx, -fin_r * 0.28, cz), Vector3.ZERO, Vector3.ONE, false)

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.085)

	if is_valhalla:
		# Extra iridescent Bifrost cyan inner rune band
		var bifrost_mat := _mat(Color(0.36, 0.90, 1.0), 0.18, 0.20, 1.75)
		_add_glow_rim_bars(root, Vector3(sz.x * 0.90, sz.y, sz.z * 0.90), bifrost_mat, -cap_h - 0.05, 0.06)


static func _build_deck_snowy(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	glow_mat: Material
) -> void:
	# Snow-crusted glacial ice top slab
	var cap_h := sz.y * 0.46
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.32, 0.16))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Sculpted glacial ice floe crag underneath
	var crag_r := clampf(minf(sz.x, sz.z) * 0.44, 0.45, 2.0)
	var crag := MeshKit.make_sculpted_rock(
		crag_r,
		5,
		Vector3(sz.x * 0.46 / crag_r, maxf(0.35, sz.y * 0.62 / crag_r), sz.z * 0.46 / crag_r),
		16,
		10
	)
	_add_mesh(root, crag, body_mat, Vector3(0.0, -cap_h - sz.y * 0.24, 0.0))

	# Hanging icicle spikes beneath corners
	var icicle := MeshKit.make_horn(clampf(minf(sz.x, sz.z) * 0.06, 0.08, 0.20), sz.y * 0.72, 0.10, 10)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			_add_mesh(
				root,
				icicle,
				under_mat,
				Vector3(sx_i * sz.x * 0.34, -sz.y * 0.55, sz_i * sz.z * 0.34),
				Vector3(180.0, 0.0, 0.0)
			)

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.085)


static func _build_deck_volcano(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	glow_mat: Material
) -> void:
	# Charred obsidian basalt slab
	var cap_h := sz.y * 0.48
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.28, 0.14))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Craggy volcanic raft underside
	var crag_r := clampf(minf(sz.x, sz.z) * 0.42, 0.45, 1.9)
	var crag := MeshKit.make_sculpted_rock(
		crag_r,
		9,
		Vector3(sz.x * 0.46 / crag_r, maxf(0.38, sz.y * 0.65 / crag_r), sz.z * 0.46 / crag_r),
		16,
		10
	)
	_add_mesh(root, crag, body_mat, Vector3(0.0, -cap_h - sz.y * 0.22, 0.0))

	# Glowing magma fissure bars crisscrossing the underside
	var fissure_x := MeshKit.make_beveled_box(Vector3(sz.x * 0.88, 0.08, 0.12), 0.02)
	var fissure_z := MeshKit.make_beveled_box(Vector3(0.12, 0.08, sz.z * 0.88), 0.02)
	_add_mesh(root, fissure_x, glow_mat, Vector3(0.0, -cap_h - 0.03, 0.0), Vector3(0.0, 18.0, 0.0), Vector3.ONE, false)
	_add_mesh(root, fissure_z, glow_mat, Vector3(0.0, -cap_h - 0.03, 0.0), Vector3(0.0, -22.0, 0.0), Vector3.ONE, false)

	# Jagged obsidian spurs at corners
	var spur := MeshKit.make_horn(clampf(minf(sz.x, sz.z) * 0.065, 0.09, 0.22), sz.y * 0.65, 0.24, 8)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			var yaw := rad_to_deg(atan2(sx_i, sz_i))
			_add_mesh(root, spur, under_mat, Vector3(sx_i * sz.x * 0.40, -sz.y * 0.48, sz_i * sz.z * 0.40), Vector3(0.0, yaw, 145.0))

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.09)


static func _build_deck_knoll(
	root: Node3D,
	sz: Vector3,
	top_mat: Material,
	body_mat: Material,
	under_mat: Material,
	trim_mat: Material,
	glow_mat: Material
) -> void:
	# Warm highland timber deck with bevelled plank profile
	var cap_h := sz.y * 0.52
	var top_mesh := MeshKit.make_beveled_box(Vector3(sz.x, cap_h, sz.z), minf(cap_h * 0.30, 0.14))
	_add_mesh(root, top_mesh, top_mat, Vector3(0.0, -cap_h * 0.5, 0.0))

	# Heavy timber cross-beams & curved wooden support arches underneath
	var beam_h := maxf(0.16, sz.y - cap_h)
	var beam := MeshKit.make_beveled_box(Vector3(sz.x * 0.88, beam_h, sz.z * 0.84), 0.05)
	_add_mesh(root, beam, body_mat, Vector3(0.0, -cap_h - beam_h * 0.5, 0.0))

	var arch := MeshKit.make_curved_arch(sz.x * 0.80, beam_h * 0.62, beam_h * 0.24, 0.18, 14)
	_add_mesh(root, arch, under_mat, Vector3(0.0, -sz.y, -sz.z * 0.34))
	_add_mesh(root, arch, under_mat, Vector3(0.0, -sz.y, sz.z * 0.34))

	# Brass corner rivets
	var stud := _sphere(clampf(minf(sz.x, sz.z) * 0.04, 0.07, 0.14), 12, 8)
	for sx_i in [-1.0, 1.0]:
		for sz_i in [-1.0, 1.0]:
			_add_mesh(root, stud, trim_mat, Vector3(sx_i * sz.x * 0.44, -cap_h * 0.5, sz_i * sz.z * 0.44))

	_add_glow_rim_bars(root, sz, glow_mat, -0.055, 0.085)


# ------------------------------------------------------------------------------
# 2. NPC Carrier Visual Builder (All 11 Living Bearers)
# ------------------------------------------------------------------------------

static func make_npc_carrier_visual(theme_id: String, deck_size: Vector3) -> Node3D:
	var t := _norm_theme(theme_id)
	var root := Node3D.new()
	root.name = "NpcCarrierPlatform_" + t

	var sz := Vector3(
		maxf(0.8, deck_size.x),
		maxf(0.28, deck_size.y),
		maxf(0.8, deck_size.z)
	)
	var deck := make_deck_visual(t, sz)
	root.add_child(deck)

	var carrier := Node3D.new()
	carrier.name = "NpcCarrier_" + t
	root.add_child(carrier)

	var s := clampf(minf(sz.x, sz.z) * 0.28, 0.55, 1.35)
	var under_y := -sz.y

	match t:
		"beanstalk":
			_build_npc_bumblebee(carrier, sz, under_y, s)
		"knoll":
			_build_npc_barn_owl(carrier, sz, under_y, s)
		"san_francisco":
			_build_npc_conductor(carrier, sz, under_y, s)
		"great_wall":
			_build_npc_terracotta_bearers(carrier, sz, under_y, s)
		"snowy":
			_build_npc_yeti_porter(carrier, sz, under_y, s)
		"tokyo":
			_build_npc_ramen_drone(carrier, sz, under_y, s)
		"olympus":
			_build_npc_pegasus(carrier, sz, under_y, s)
		"mars":
			_build_npc_mars_drone(carrier, sz, under_y, s)
		"volcano":
			_build_npc_fire_imps(carrier, sz, under_y, s)
		"valhalla":
			_build_npc_valkyrie(carrier, sz, under_y, s)
		"mustard_heaven":
			_build_npc_mustard_cherubs(carrier, sz, under_y, s)
		_:
			_build_npc_barn_owl(carrier, sz, under_y, s)

	return root


## Beanstalk: Giant Bumblebee Carrier buzzing underneath the leaf
static func _build_npc_bumblebee(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var gold := _mat(Color(0.98, 0.78, 0.10), 0.36, 0.08)
	var black := _mat(Color(0.10, 0.09, 0.10), 0.42, 0.12)
	var wing_mat := _mat(Color(0.84, 0.96, 1.0), 0.14, 0.10, 0.25, 0.58)
	var eye_mat := _mat(Color(0.05, 0.05, 0.08), 0.10, 0.35)

	var bee := Node3D.new()
	bee.position = Vector3(0.0, under_y - 0.58 * s, 0.0)
	parent.add_child(bee)

	# Plump thorax & striped abdomen
	_add_mesh(bee, _sphere(0.56 * s, 20, 14), gold, Vector3(0.0, 0.0, -0.35 * s), Vector3.ZERO, Vector3(0.95, 0.88, 1.35))
	for i in range(3):
		var z_off := lerpf(-0.78 * s, 0.05 * s, float(i) / 2.0)
		var ring_r := (0.44 + (1.0 - absf(float(i) - 1.0)) * 0.09) * s
		_add_mesh(bee, MeshKit.make_torus(ring_r, 0.10 * s, 22, 10), black, Vector3(0.0, 0.0, z_off), Vector3(90.0, 0.0, 0.0))

	# Cute head, glossy eyes, antennae, and stinger
	_add_mesh(bee, _sphere(0.38 * s, 18, 12), black, Vector3(0.0, 0.08 * s, 0.68 * s))
	for sx_i in [-1.0, 1.0]:
		_add_mesh(bee, _sphere(0.11 * s, 12, 8), eye_mat, Vector3(sx_i * 0.20 * s, 0.16 * s, 0.96 * s))
		_add_mesh(bee, MeshKit.make_horn(0.04 * s, 0.42 * s, 0.35, 8), black, Vector3(sx_i * 0.14 * s, 0.36 * s, 0.82 * s), Vector3(22.0, sx_i * 20.0, 0.0))
	_add_mesh(bee, MeshKit.make_horn(0.10 * s, 0.36 * s, 0.05, 10), black, Vector3(0.0, -0.02 * s, -1.06 * s), Vector3(-90.0, 0.0, 0.0))

	# 4 iridescent spread wings
	for sx_i in [-1.0, 1.0]:
		_add_mesh(bee, _sphere(0.52 * s, 16, 10), wing_mat, Vector3(sx_i * 0.92 * s, 0.24 * s, 0.08 * s), Vector3(12.0, sx_i * 18.0, -sx_i * 18.0), Vector3(1.45, 0.09, 0.72), false)
		_add_mesh(bee, _sphere(0.38 * s, 14, 10), wing_mat, Vector3(sx_i * 0.74 * s, 0.16 * s, -0.34 * s), Vector3(-10.0, sx_i * 28.0, -sx_i * 12.0), Vector3(1.25, 0.08, 0.62), false)

	# 6 legs reaching up to grip the leaf deck
	for sx_i in [-1.0, 1.0]:
		for z_leg in [-0.30, 0.05, 0.38]:
			_add_mesh(bee, _cap(0.055 * s, 0.62 * s, 8), black, Vector3(sx_i * 0.44 * s, 0.38 * s, z_leg * s), Vector3(0.0, 0.0, -sx_i * 24.0))


## Knoll: Winged Barn-Owl Carrier cradling the highland timber deck
static func _build_npc_barn_owl(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var cream := _mat(Color(0.94, 0.90, 0.80), 0.65, 0.02)
	var tawny := _mat(Color(0.68, 0.46, 0.24), 0.68, 0.02)
	var beak_mat := _mat(Color(0.86, 0.68, 0.22), 0.35, 0.10)
	var eye_mat := _mat(Color(0.98, 0.66, 0.08), 0.12, 0.20, 0.75)

	var owl := Node3D.new()
	owl.position = Vector3(0.0, under_y - 0.64 * s, 0.0)
	parent.add_child(owl)

	# Feathered chest & back
	_add_mesh(owl, _sphere(0.52 * s, 20, 14), cream, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(0.92, 0.95, 1.15))
	_add_mesh(owl, MeshKit.make_sculpted_canopy(0.46 * s, 2, Vector3(0.96, 0.62, 1.25)), tawny, Vector3(0.0, 0.16 * s, -0.14 * s))

	# Head, heart-shaped face disc, bright amber eyes, hooked beak
	_add_mesh(owl, _sphere(0.36 * s, 18, 12), cream, Vector3(0.0, 0.18 * s, 0.58 * s))
	for sx_i in [-1.0, 1.0]:
		_add_mesh(owl, _sphere(0.095 * s, 12, 8), eye_mat, Vector3(sx_i * 0.14 * s, 0.23 * s, 0.88 * s), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(owl, MeshKit.make_horn(0.075 * s, 0.22 * s, 0.45, 10), beak_mat, Vector3(0.0, 0.14 * s, 0.90 * s), Vector3(115.0, 0.0, 0.0))

	# Wide sculpted feathered wings
	for sx_i in [-1.0, 1.0]:
		_add_mesh(owl, MeshKit.make_beveled_box(Vector3(1.25 * s, 0.14 * s, 0.68 * s), 0.05 * s), tawny, Vector3(sx_i * 0.96 * s, 0.14 * s, -0.05 * s), Vector3(6.0, -sx_i * 12.0, sx_i * 10.0))
		_add_mesh(owl, MeshKit.make_beveled_box(Vector3(0.85 * s, 0.10 * s, 0.48 * s), 0.04 * s), cream, Vector3(sx_i * 1.56 * s, 0.22 * s, -0.18 * s), Vector3(4.0, -sx_i * 22.0, sx_i * 16.0))
		# Talons clutching the underside
		_add_mesh(owl, _cap(0.065 * s, 0.48 * s, 8), beak_mat, Vector3(sx_i * 0.28 * s, 0.44 * s, 0.12 * s), Vector3(0.0, 0.0, -sx_i * 14.0))

	# Tail fan
	_add_mesh(owl, MeshKit.make_beveled_box(Vector3(0.62 * s, 0.09 * s, 0.58 * s), 0.03 * s), tawny, Vector3(0.0, -0.06 * s, -0.78 * s), Vector3(-12.0, 0.0, 0.0))


## San Francisco: Cable-Car Conductor Carrier hoisting the crimson/steel deck
static func _build_npc_conductor(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var navy := _mat(Color(0.12, 0.18, 0.34), 0.52, 0.12)
	var brass := _mat(Color(0.92, 0.74, 0.24), 0.24, 0.78)
	var skin := _mat(Color(0.92, 0.74, 0.60), 0.58, 0.02)
	var stache := _mat(Color(0.26, 0.16, 0.10), 0.65, 0.04)

	var cond := Node3D.new()
	cond.position = Vector3(0.0, under_y - 0.88 * s, 0.0)
	parent.add_child(cond)

	# Uniformed torso with brass buttons
	_add_mesh(cond, _cyl(0.32 * s, 0.38 * s, 0.78 * s, 16), navy, Vector3(0.0, 0.0, 0.0))
	for i in range(3):
		_add_mesh(cond, _sphere(0.045 * s, 10, 8), brass, Vector3(0.0, (-0.18 + float(i) * 0.18) * s, 0.35 * s))

	# Head, cheerful mustache, peaked conductor cap with gold badge
	_add_mesh(cond, _sphere(0.28 * s, 16, 12), skin, Vector3(0.0, 0.58 * s, 0.04 * s))
	_add_mesh(cond, _cap(0.045 * s, 0.26 * s, 8), stache, Vector3(0.0, 0.50 * s, 0.30 * s), Vector3(0.0, 0.0, 90.0))
	_add_mesh(cond, _cyl(0.31 * s, 0.27 * s, 0.16 * s, 16), navy, Vector3(0.0, 0.82 * s, 0.04 * s))
	_add_mesh(cond, MeshKit.make_beveled_box(Vector3(0.42 * s, 0.04 * s, 0.28 * s), 0.015 * s), _mat(Color(0.08, 0.08, 0.10), 0.25, 0.30), Vector3(0.0, 0.74 * s, 0.24 * s))
	_add_mesh(cond, _sphere(0.055 * s, 10, 8), brass, Vector3(0.0, 0.82 * s, 0.34 * s))

	# Raised muscular arms gripping brass support handles bolted to the girder
	for sx_i in [-1.0, 1.0]:
		_add_mesh(cond, _cap(0.11 * s, 0.68 * s, 10), navy, Vector3(sx_i * 0.44 * s, 0.48 * s, 0.0), Vector3(0.0, 0.0, -sx_i * 22.0))
		_add_mesh(cond, _sphere(0.11 * s, 10, 8), skin, Vector3(sx_i * 0.56 * s, 0.78 * s, 0.0))
		_add_mesh(cond, _cyl(0.055 * s, 0.055 * s, 0.34 * s, 10), brass, Vector3(sx_i * 0.56 * s, 0.82 * s, 0.0))
		# Boots dangling below
		_add_mesh(cond, _cap(0.12 * s, 0.46 * s, 10), navy, Vector3(sx_i * 0.18 * s, -0.52 * s, 0.0))


## Great Wall: Twin Terracotta Bearers carrying lacquered palanquin poles
static func _build_npc_terracotta_bearers(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var clay := _mat(Color(0.68, 0.46, 0.34), 0.66, 0.06)
	var armor := _mat(Color(0.44, 0.32, 0.26), 0.52, 0.22)
	var crimson := _mat(Color(0.72, 0.14, 0.12), 0.38, 0.18)
	var jade := _mat(Color(0.20, 0.84, 0.58), 0.24, 0.20, 0.55)

	# Twin long crimson palanquin carrying poles running under the deck along Z
	var pole_len := sz.z + 1.35 * s
	var pole := _cyl(0.075 * s, 0.075 * s, pole_len, 12)
	for sx_i in [-1.0, 1.0]:
		_add_mesh(parent, pole, crimson, Vector3(sx_i * sz.x * 0.36, under_y - 0.12 * s, 0.0), Vector3(90.0, 0.0, 0.0))

	# Front & back Terracotta Warriors shouldering the poles
	for sz_i in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(0.0, under_y - 0.78 * s, sz_i * (sz.z * 0.5 + 0.34 * s))
		parent.add_child(w)

		# Armored torso + jade belt clasp
		_add_mesh(w, _cyl(0.28 * s, 0.34 * s, 0.72 * s, 14), armor, Vector3(0.0, 0.0, 0.0))
		_add_mesh(w, MeshKit.make_torus(0.32 * s, 0.055 * s, 18, 8), jade, Vector3(0.0, -0.06 * s, 0.0))
		# Head + warrior topknot
		_add_mesh(w, _sphere(0.23 * s, 14, 10), clay, Vector3(0.0, 0.52 * s, 0.0))
		_add_mesh(w, _cyl(0.07 * s, 0.09 * s, 0.14 * s, 10), armor, Vector3(0.0, 0.76 * s, -0.04 * s))
		# Pauldrons & raised arms gripping the twin palanquin poles
		for sx_i in [-1.0, 1.0]:
			_add_mesh(w, _sphere(0.14 * s, 10, 8), armor, Vector3(sx_i * 0.34 * s, 0.28 * s, 0.0))
			_add_mesh(w, _cap(0.085 * s, 0.54 * s, 8), clay, Vector3(sx_i * (sz.x * 0.36 * 0.78), 0.46 * s, 0.0), Vector3(0.0, 0.0, -sx_i * 22.0))


## Snowy Mountain: Burly Yeti Porter hoisting the glacial ice floe overhead
static func _build_npc_yeti_porter(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var fur := _mat(Color(0.92, 0.96, 1.0), 0.76, 0.02)
	var ice_skin := _mat(Color(0.46, 0.74, 0.90), 0.42, 0.08)
	var horn_mat := _mat(Color(0.68, 0.86, 0.96), 0.26, 0.18)
	var eye_mat := _mat(Color(0.22, 0.95, 1.0), 0.15, 0.10, 1.4)

	var yeti := Node3D.new()
	yeti.position = Vector3(0.0, under_y - 0.95 * s, 0.0)
	parent.add_child(yeti)

	# Shaggy burly torso using sculpted canopy puffs
	_add_mesh(yeti, MeshKit.make_sculpted_canopy(0.58 * s, 4, Vector3(1.18, 1.05, 0.92)), fur, Vector3(0.0, 0.0, 0.0))
	# Head + ice-blue face + glowing cyan eyes + curved yeti horns
	_add_mesh(yeti, MeshKit.make_sculpted_canopy(0.36 * s, 6, Vector3(1.05, 0.95, 0.95)), fur, Vector3(0.0, 0.58 * s, 0.10 * s))
	_add_mesh(yeti, _sphere(0.24 * s, 14, 10), ice_skin, Vector3(0.0, 0.56 * s, 0.32 * s))
	for sx_i in [-1.0, 1.0]:
		_add_mesh(yeti, _sphere(0.055 * s, 10, 8), eye_mat, Vector3(sx_i * 0.10 * s, 0.62 * s, 0.52 * s), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(yeti, MeshKit.make_horn(0.07 * s, 0.34 * s, 0.45, 10), horn_mat, Vector3(sx_i * 0.26 * s, 0.78 * s, 0.08 * s), Vector3(0.0, sx_i * 25.0, -sx_i * 42.0))
		# Huge raised arms & palms holding up the ice slab
		_add_mesh(yeti, _cap(0.18 * s, 0.82 * s, 10), fur, Vector3(sx_i * 0.68 * s, 0.44 * s, 0.0), Vector3(0.0, 0.0, -sx_i * 28.0))
		_add_mesh(yeti, _sphere(0.18 * s, 12, 8), ice_skin, Vector3(sx_i * 0.84 * s, 0.84 * s, 0.0))
		# Sturdy legs
		_add_mesh(yeti, _cap(0.17 * s, 0.52 * s, 10), fur, Vector3(sx_i * 0.28 * s, -0.58 * s, 0.0))


## Tokyo: Ramen Delivery Drone Carrier with 4 glowing rotors & LED visor
static func _build_npc_ramen_drone(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var white_shell := _mat(Color(0.92, 0.94, 0.98), 0.24, 0.35)
	var dark_chrome := _mat(Color(0.12, 0.13, 0.18), 0.22, 0.80)
	var red_lacquer := _mat(Color(0.84, 0.12, 0.18), 0.28, 0.25)
	var neon_cyan := _mat(Color(0.12, 0.96, 1.0), 0.16, 0.10, 1.9)
	var neon_pink := _mat(Color(1.0, 0.18, 0.74), 0.16, 0.10, 1.7)

	var drone := Node3D.new()
	drone.position = Vector3(0.0, under_y - 0.52 * s, 0.0)
	parent.add_child(drone)

	# Sleek central delivery chassis + red-lacquered thermal carrier pod
	_add_mesh(drone, MeshKit.make_beveled_box(Vector3(0.96 * s, 0.44 * s, 0.96 * s), 0.10 * s), white_shell, Vector3(0.0, 0.06 * s, 0.0))
	_add_mesh(drone, MeshKit.make_beveled_box(Vector3(0.76 * s, 0.34 * s, 0.76 * s), 0.07 * s), red_lacquer, Vector3(0.0, -0.26 * s, 0.0))
	# Cute glowing LED visor eyes on front
	for sx_i in [-1.0, 1.0]:
		_add_mesh(drone, _sphere(0.08 * s, 10, 8), neon_cyan, Vector3(sx_i * 0.20 * s, 0.10 * s, 0.49 * s), Vector3.ZERO, Vector3(1.2, 0.7, 0.4), false)

	# 4 angled rotor arms + spinning glowing rotor rings
	var arm_mesh := _cyl(0.055 * s, 0.055 * s, 0.82 * s, 10)
	var rotor_ring := MeshKit.make_torus(0.32 * s, 0.045 * s, 20, 10)
	var rotor_disc := _cyl(0.28 * s, 0.28 * s, 0.03 * s, 16)
	var disc_mat := _mat(Color(0.18, 0.94, 1.0), 0.12, 0.10, 1.1, 0.42)
	for sx_i: float in [-1.0, 1.0]:
		for sz_i: float in [-1.0, 1.0]:
			var yaw: float = rad_to_deg(atan2(sx_i, sz_i))
			_add_mesh(drone, arm_mesh, dark_chrome, Vector3(sx_i * 0.56 * s, 0.16 * s, sz_i * 0.56 * s), Vector3(0.0, yaw, 78.0))
			var rx: float = sx_i * 0.92 * s
			var rz: float = sz_i * 0.92 * s
			_add_mesh(drone, rotor_ring, neon_pink if (sx_i * sz_i > 0.0) else neon_cyan, Vector3(rx, 0.24 * s, rz), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(drone, rotor_disc, disc_mat, Vector3(rx, 0.24 * s, rz), Vector3.ZERO, Vector3.ONE, false)


## Mount Olympus: Winged Pegasus Carrier beneath the marble temple plinth
static func _build_npc_pegasus(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var pearl := _mat(Color(0.97, 0.96, 0.93), 0.30, 0.12)
	var gold := _mat(Color(0.96, 0.78, 0.26), 0.22, 0.80, 0.30)
	var wing_gold := _mat(Color(1.0, 0.92, 0.64), 0.28, 0.30, 0.40)

	var peg := Node3D.new()
	peg.position = Vector3(0.0, under_y - 0.66 * s, 0.0)
	parent.add_child(peg)

	# Muscular horse barrel chest & haunches
	_add_mesh(peg, _cap(0.36 * s, 1.25 * s, 16), pearl, Vector3(0.0, 0.0, -0.05 * s), Vector3(90.0, 0.0, 0.0))
	# Arched neck & noble head with golden bridle/mane
	_add_mesh(peg, _cap(0.18 * s, 0.66 * s, 12), pearl, Vector3(0.0, 0.34 * s, 0.56 * s), Vector3(28.0, 0.0, 0.0))
	_add_mesh(peg, MeshKit.make_beveled_box(Vector3(0.24 * s, 0.24 * s, 0.46 * s), 0.07 * s), pearl, Vector3(0.0, 0.58 * s, 0.82 * s), Vector3(18.0, 0.0, 0.0))
	_add_mesh(peg, MeshKit.make_horn(0.07 * s, 0.48 * s, 0.38, 10), gold, Vector3(0.0, 0.32 * s, 0.46 * s), Vector3(-20.0, 0.0, 0.0))
	# Flowing golden tail
	_add_mesh(peg, MeshKit.make_horn(0.11 * s, 0.68 * s, 0.42, 10), gold, Vector3(0.0, 0.04 * s, -0.68 * s), Vector3(-115.0, 0.0, 0.0))

	# Grand swept celestial wings
	for sx_i in [-1.0, 1.0]:
		_add_mesh(peg, MeshKit.make_beveled_box(Vector3(1.22 * s, 0.12 * s, 0.64 * s), 0.04 * s), pearl, Vector3(sx_i * 0.88 * s, 0.26 * s, 0.02 * s), Vector3(8.0, -sx_i * 14.0, sx_i * 18.0))
		_add_mesh(peg, MeshKit.make_beveled_box(Vector3(0.92 * s, 0.09 * s, 0.44 * s), 0.03 * s), wing_gold, Vector3(sx_i * 1.56 * s, 0.44 * s, -0.14 * s), Vector3(6.0, -sx_i * 26.0, sx_i * 26.0))
		# Tucked legs with golden hooves
		for z_leg in [-0.36, 0.34]:
			_add_mesh(peg, _cap(0.075 * s, 0.48 * s, 8), pearl, Vector3(sx_i * 0.22 * s, -0.34 * s, z_leg * s), Vector3(18.0, 0.0, 0.0))
			_add_mesh(peg, _cyl(0.08 * s, 0.085 * s, 0.10 * s, 10), gold, Vector3(sx_i * 0.22 * s, -0.58 * s, (z_leg + 0.06) * s))


## Mars: Martian Hover-Drone Carrier with ion thruster bells & solar fins
static func _build_npc_mars_drone(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var titanium := _mat(Color(0.36, 0.35, 0.38), 0.32, 0.78)
	var rover_orange := _mat(Color(0.86, 0.38, 0.14), 0.38, 0.45)
	var gold_foil := _mat(Color(0.94, 0.74, 0.20), 0.26, 0.86)
	var ion_blue := _mat(Color(0.22, 0.88, 1.0), 0.14, 0.10, 2.0)

	var pod := Node3D.new()
	pod.position = Vector3(0.0, under_y - 0.54 * s, 0.0)
	parent.add_child(pod)

	# Pressurized spherical core with gold foil collar
	_add_mesh(pod, _sphere(0.46 * s, 20, 14), rover_orange, Vector3(0.0, 0.0, 0.0))
	_add_mesh(pod, MeshKit.make_torus(0.46 * s, 0.08 * s, 24, 10), gold_foil, Vector3(0.0, 0.02 * s, 0.0))
	# Glowing science camera eye on front
	_add_mesh(pod, _cyl(0.16 * s, 0.18 * s, 0.18 * s, 14), titanium, Vector3(0.0, 0.06 * s, 0.42 * s), Vector3(90.0, 0.0, 0.0))
	_add_mesh(pod, _sphere(0.12 * s, 12, 10), ion_blue, Vector3(0.0, 0.06 * s, 0.50 * s), Vector3.ZERO, Vector3.ONE, false)

	# Twin angled solar wing panels
	var solar_mat := _mat(Color(0.10, 0.16, 0.34), 0.18, 0.65)
	for sx_i in [-1.0, 1.0]:
		_add_mesh(pod, MeshKit.make_beveled_box(Vector3(0.88 * s, 0.06 * s, 0.48 * s), 0.02 * s), solar_mat, Vector3(sx_i * 0.88 * s, 0.10 * s, 0.0), Vector3(0.0, 0.0, sx_i * 14.0))

	# Tri-thruster ion bells underneath
	for i in range(3):
		var ang := float(i) * TAU / 3.0
		var tx := cos(ang) * 0.34 * s
		var tz := sin(ang) * 0.34 * s
		_add_mesh(pod, _cyl(0.10 * s, 0.17 * s, 0.32 * s, 14), titanium, Vector3(tx, -0.40 * s, tz))
		_add_mesh(pod, MeshKit.make_torus(0.13 * s, 0.035 * s, 16, 8), ion_blue, Vector3(tx, -0.56 * s, tz), Vector3.ZERO, Vector3.ONE, false)


## Volcano: Twin Fire-Imp Bearers pushing up the basalt raft
static func _build_npc_fire_imps(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var imp_red := _mat(Color(0.76, 0.16, 0.08), 0.50, 0.12)
	var obsidian := _mat(Color(0.12, 0.10, 0.12), 0.42, 0.30)
	var lava_eye := _mat(Color(1.0, 0.72, 0.12), 0.14, 0.10, 2.0)

	for sx_i in [-1.0, 1.0]:
		var imp := Node3D.new()
		imp.position = Vector3(sx_i * maxf(0.45 * s, sz.x * 0.34), under_y - 0.66 * s, 0.0)
		parent.add_child(imp)

		# Hunched imp body + head + molten eyes + obsidian horns
		_add_mesh(imp, _sphere(0.32 * s, 14, 10), imp_red, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(0.95, 1.15, 0.90))
		_add_mesh(imp, _sphere(0.24 * s, 14, 10), imp_red, Vector3(0.0, 0.42 * s, 0.08 * s))
		for ex_i in [-1.0, 1.0]:
			_add_mesh(imp, _sphere(0.055 * s, 10, 8), lava_eye, Vector3(ex_i * 0.10 * s, 0.46 * s, 0.28 * s), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(imp, MeshKit.make_horn(0.05 * s, 0.28 * s, 0.40, 8), obsidian, Vector3(ex_i * 0.16 * s, 0.60 * s, 0.04 * s), Vector3(-12.0, ex_i * 22.0, -ex_i * 28.0))
			# Raised clawed arms bracing the basalt deck
			_add_mesh(imp, _cap(0.075 * s, 0.56 * s, 8), imp_red, Vector3(ex_i * 0.26 * s, 0.40 * s, 0.0), Vector3(0.0, 0.0, -ex_i * 18.0))

		# Leathery bat wings on back
		for wx_i in [-1.0, 1.0]:
			_add_mesh(imp, MeshKit.make_beveled_box(Vector3(0.56 * s, 0.06 * s, 0.36 * s), 0.02 * s), obsidian, Vector3(wx_i * 0.44 * s, 0.16 * s, -0.26 * s), Vector3(26.0, -wx_i * 22.0, wx_i * 22.0))


## Valhalla: Winged Valkyrie Carrier beneath the Bifrost rune-stone
static func _build_npc_valkyrie(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var silver := _mat(Color(0.84, 0.88, 0.95), 0.24, 0.82)
	var gold := _mat(Color(0.98, 0.80, 0.28), 0.22, 0.82, 0.35)
	var bifrost := _mat(Color(0.42, 0.88, 1.0), 0.20, 0.18, 1.35)
	var skin := _mat(Color(0.94, 0.80, 0.70), 0.55, 0.02)

	var valk := Node3D.new()
	valk.position = Vector3(0.0, under_y - 0.82 * s, 0.0)
	parent.add_child(valk)

	# Gleaming silver-gold Valkyrie armor + cape
	_add_mesh(valk, _cyl(0.28 * s, 0.36 * s, 0.82 * s, 16), silver, Vector3(0.0, 0.0, 0.0))
	_add_mesh(valk, MeshKit.make_torus(0.30 * s, 0.055 * s, 20, 8), gold, Vector3(0.0, 0.14 * s, 0.0))
	_add_mesh(valk, MeshKit.make_beveled_box(Vector3(0.68 * s, 0.92 * s, 0.08 * s), 0.03 * s), bifrost, Vector3(0.0, -0.10 * s, -0.34 * s), Vector3(-14.0, 0.0, 0.0), Vector3.ONE, false)

	# Head + winged Valkyrie helm
	_add_mesh(valk, _sphere(0.24 * s, 14, 10), skin, Vector3(0.0, 0.56 * s, 0.04 * s))
	_add_mesh(valk, MeshKit.make_ornate_dome(0.26 * s, 0.22 * s, 8, 16), silver, Vector3(0.0, 0.62 * s, 0.04 * s))
	for sx_i in [-1.0, 1.0]:
		_add_mesh(valk, MeshKit.make_horn(0.06 * s, 0.34 * s, 0.35, 8), gold, Vector3(sx_i * 0.24 * s, 0.68 * s, 0.04 * s), Vector3(0.0, 0.0, -sx_i * 42.0))
		# Majestic outstretched golden-white wings
		_add_mesh(valk, MeshKit.make_beveled_box(Vector3(1.18 * s, 0.10 * s, 0.56 * s), 0.03 * s), gold, Vector3(sx_i * 0.86 * s, 0.34 * s, -0.16 * s), Vector3(10.0, -sx_i * 16.0, sx_i * 20.0))
		_add_mesh(valk, MeshKit.make_beveled_box(Vector3(0.84 * s, 0.08 * s, 0.42 * s), 0.03 * s), silver, Vector3(sx_i * 1.48 * s, 0.52 * s, -0.26 * s), Vector3(8.0, -sx_i * 26.0, sx_i * 28.0))
		# Raised arms lifting the Bifrost rune-stone
		_add_mesh(valk, _cap(0.085 * s, 0.62 * s, 8), silver, Vector3(sx_i * 0.42 * s, 0.50 * s, 0.0), Vector3(0.0, 0.0, -sx_i * 22.0))


## Mustard Heaven: Twin Winged Mustard Cherub Carriers with glowing halos (NO food items!)
static func _build_npc_mustard_cherubs(parent: Node3D, sz: Vector3, under_y: float, s: float) -> void:
	var robe_gold := _mat(Color(0.98, 0.82, 0.26), 0.44, 0.14)
	var wing_cream := _mat(Color(1.0, 0.96, 0.80), 0.46, 0.08, 0.22)
	var skin := _mat(Color(0.98, 0.84, 0.72), 0.55, 0.02)
	var curls := _mat(Color(0.96, 0.74, 0.16), 0.48, 0.12)
	var halo_glow := _mat(Color(1.0, 0.92, 0.36), 0.16, 0.20, 1.85)

	for sx_i in [-1.0, 1.0]:
		var cherub := Node3D.new()
		cherub.position = Vector3(sx_i * (sz.x * 0.48 + 0.26 * s), under_y * 0.5 - 0.18 * s, 0.0)
		parent.add_child(cherub)

		# Draped golden-mustard tunic & plump cherub head
		_add_mesh(cherub, _cyl(0.20 * s, 0.32 * s, 0.62 * s, 14), robe_gold, Vector3(0.0, -0.10 * s, 0.0))
		_add_mesh(cherub, _sphere(0.24 * s, 16, 12), skin, Vector3(0.0, 0.34 * s, 0.0))
		# Fluffy golden curls crown
		_add_mesh(cherub, MeshKit.make_sculpted_canopy(0.24 * s, 5, Vector3(1.08, 0.68, 1.08)), curls, Vector3(0.0, 0.48 * s, -0.02 * s))
		# Floating radiant golden halo above head
		_add_mesh(cherub, MeshKit.make_torus(0.24 * s, 0.042 * s, 22, 10), halo_glow, Vector3(0.0, 0.74 * s, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Feathered cherub wings on outer/back side
		for wx_i in [-1.0, 1.0]:
			_add_mesh(cherub, MeshKit.make_beveled_box(Vector3(0.56 * s, 0.09 * s, 0.34 * s), 0.03 * s), wing_cream, Vector3(wx_i * 0.38 * s, 0.16 * s, -0.22 * s), Vector3(16.0, -wx_i * 22.0, wx_i * 24.0))

		# Arms reaching inward to cradle the golden mustard cloud
		_add_mesh(cherub, _cap(0.07 * s, 0.48 * s, 8), skin, Vector3(-sx_i * 0.28 * s, 0.12 * s, 0.12 * s), Vector3(0.0, 0.0, sx_i * 58.0))
		_add_mesh(cherub, _cap(0.07 * s, 0.48 * s, 8), skin, Vector3(-sx_i * 0.28 * s, 0.12 * s, -0.12 * s), Vector3(0.0, 0.0, sx_i * 58.0))


# ------------------------------------------------------------------------------
# 3. Spinning Roller Visual Builder (100% Rotation-Readable)
# ------------------------------------------------------------------------------

static func make_roller_visual(
	theme_id: String,
	radius: float,
	length: float,
	along_z: bool = true
) -> Node3D:
	var t := _norm_theme(theme_id)
	var pal := _get_palette(t)
	var root := Node3D.new()
	root.name = "RollerVisual_" + t

	var r := maxf(0.25, radius)
	var l := maxf(0.8, length)

	var body_mat := _mat(pal["body"], pal["rough"], pal["metal"])
	var top_mat := _mat(pal["top"], pal["rough"], pal["metal"])
	var trim_mat := _mat(pal["trim"], 0.26, maxf(0.40, pal["metal"]), 0.35)
	var glow_mat := _mat(pal["glow"], 0.20, 0.12, 1.45)

	# Build along local Y, then orient along Z or X
	var barrel := Node3D.new()
	barrel.name = "Barrel"
	if along_z:
		barrel.rotation.x = PI * 0.5
	else:
		barrel.rotation.z = PI * 0.5
	root.add_child(barrel)

	# High-segment core drum
	var core := CylinderMesh.new()
	core.top_radius = r * 0.94
	core.bottom_radius = r * 0.94
	core.height = l
	core.radial_segments = 28
	core.rings = 4
	_add_mesh(barrel, core, body_mat)

	# Longitudinal grip ridges (6 alternating trim & top-color ribs so spin is crystal clear)
	var rib_count := 6
	var rib_thick := clampf(r * 0.16, 0.06, 0.24)
	var rib_mesh := MeshKit.make_beveled_box(Vector3(rib_thick, l * 0.96, rib_thick * 1.15), rib_thick * 0.28)
	for i in range(rib_count):
		var ang := float(i) / float(rib_count) * TAU
		var mat_use: Material = trim_mat if (i % 2 == 0) else top_mat
		var rx := cos(ang) * (r * 0.95)
		var rz := sin(ang) * (r * 0.95)
		_add_mesh(barrel, rib_mesh, mat_use, Vector3(rx, 0.0, rz), Vector3(0.0, -rad_to_deg(ang), 0.0))

	# Helical glowing studs / chevrons along the barrel so both speed & direction pop
	var stud_count := clampi(int(l * 1.6), 4, 14)
	var stud_r := clampf(r * 0.11, 0.06, 0.18)
	var stud_mesh := _sphere(stud_r, 10, 8)
	for i in range(stud_count):
		var frac := float(i) / float(max(1, stud_count - 1))
		var y_pos := lerpf(-l * 0.42, l * 0.42, frac)
		for side: float in [0.0, PI]:
			var ang: float = frac * TAU * 1.25 + side
			_add_mesh(barrel, stud_mesh, glow_mat, Vector3(cos(ang) * r, y_pos, sin(ang) * r), Vector3.ZERO, Vector3.ONE, false)

	# End-cap glowing collar rings + axle hubs
	var end_ring := MeshKit.make_torus(r * 0.96, clampf(r * 0.09, 0.05, 0.16), 28, 10)
	var hub := _cyl(r * 0.36, r * 0.42, 0.18, 16)
	for sy_i in [-1.0, 1.0]:
		_add_mesh(barrel, end_ring, glow_mat, Vector3(0.0, sy_i * (l * 0.48), 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(barrel, hub, trim_mat, Vector3(0.0, sy_i * (l * 0.5 + 0.06), 0.0))

	return root


# ------------------------------------------------------------------------------
# 4. Swinging Pendulum Visual Builder (Pivot at y = 0, Bob at y = -arm_length)
# ------------------------------------------------------------------------------

static func make_pendulum_visual(
	theme_id: String,
	arm_length: float,
	bob_radius: float
) -> Node3D:
	var t := _norm_theme(theme_id)
	var pal := _get_palette(t)
	var root := Node3D.new()
	root.name = "PendulumVisual_" + t

	var arm_l := maxf(1.2, arm_length)
	var br := maxf(0.35, bob_radius)

	var top_mat := _mat(pal["top"], pal["rough"], pal["metal"])
	var body_mat := _mat(pal["body"], pal["rough"], pal["metal"])
	var trim_mat := _mat(pal["trim"], 0.25, maxf(0.45, pal["metal"]), 0.30)
	var glow_mat := _mat(pal["glow"], 0.18, 0.12, 1.65)
	var chain_mat := _mat(Color(0.24, 0.25, 0.28), 0.34, 0.78)

	# Overhead sculpted pivot mount at y = 0.0
	var pivot_r := clampf(br * 0.38, 0.20, 0.55)
	_add_mesh(root, MeshKit.make_beveled_box(Vector3(pivot_r * 2.2, pivot_r * 1.1, pivot_r * 1.6), pivot_r * 0.25), body_mat)
	_add_mesh(root, MeshKit.make_torus(pivot_r * 0.68, pivot_r * 0.16, 20, 10), trim_mat, Vector3(0.0, -pivot_r * 0.45, 0.0), Vector3(90.0, 0.0, 0.0))

	# Chain / rod extending down from y = 0 to y = -arm_length
	var rod_end := maxf(0.4, arm_l - br * 0.85)
	if t in ["tokyo", "mars", "olympus", "valhalla", "mustard_heaven"]:
		# Sleek fluted/energy rod with glowing collar bands
		var rod_r := clampf(br * 0.11, 0.055, 0.16)
		_add_mesh(root, _cyl(rod_r, rod_r, rod_end, 14), trim_mat, Vector3(0.0, -rod_end * 0.5, 0.0))
		var bands := clampi(int(rod_end / 1.4), 2, 7)
		var b_torus := MeshKit.make_torus(rod_r * 1.55, rod_r * 0.45, 16, 8)
		for i in range(1, bands + 1):
			var by := -rod_end * (float(i) / float(bands + 1))
			_add_mesh(root, b_torus, glow_mat, Vector3(0.0, by, 0.0), Vector3.ZERO, Vector3.ONE, false)
	else:
		# Sculpted interlocking chain links
		var link_r := clampf(br * 0.15, 0.08, 0.22)
		var step := link_r * 2.25
		var links := clampi(int(rod_end / step), 3, 24)
		var link_mesh := MeshKit.make_torus(link_r, link_r * 0.28, 16, 8)
		for i in range(links):
			var ly := -lerpf(pivot_r * 0.65, rod_end, float(i) / float(max(1, links - 1)))
			var yaw := 0.0 if (i % 2 == 0) else 90.0
			_add_mesh(root, link_mesh, chain_mat, Vector3(0.0, ly, 0.0), Vector3(90.0, yaw, 0.0))

	# Iconic themed hazard bob at y = -arm_length
	var bob := Node3D.new()
	bob.name = "Bob"
	bob.position = Vector3(0.0, -arm_l, 0.0)
	root.add_child(bob)

	match t:
		"beanstalk":
			# Giant golden-capped Acorn
			_add_mesh(bob, _sphere(br * 0.90, 20, 14), _mat(Color(0.54, 0.34, 0.16), 0.46, 0.08), Vector3(0.0, -br * 0.10, 0.0), Vector3.ZERO, Vector3(0.92, 1.12, 0.92))
			_add_mesh(bob, MeshKit.make_ornate_dome(br * 1.04, br * 0.68, 12, 24), top_mat, Vector3(0.0, br * 0.12, 0.0))
			_add_mesh(bob, MeshKit.make_torus(br * 0.98, br * 0.10, 24, 10), glow_mat, Vector3(0.0, br * 0.14, 0.0), Vector3.ZERO, Vector3.ONE, false)
		"knoll":
			# Banded Highland Timber Ram / Cask
			_add_mesh(bob, _cyl(br * 0.84, br * 0.84, br * 1.65, 20), top_mat, Vector3.ZERO, Vector3(0.0, 0.0, 90.0))
			for sx_i in [-0.45, 0.0, 0.45]:
				_add_mesh(bob, MeshKit.make_torus(br * 0.88, br * 0.09, 22, 10), trim_mat, Vector3(sx_i * br, 0.0, 0.0), Vector3(0.0, 0.0, 90.0))
			_add_mesh(bob, MeshKit.make_torus(br * 0.92, br * 0.07, 22, 8), glow_mat, Vector3.ZERO, Vector3(0.0, 0.0, 90.0), Vector3.ONE, false)
		"san_francisco":
			# Brass Cable-Car Bell
			_add_mesh(bob, MeshKit.make_ornate_dome(br * 1.02, br * 1.32, 10, 26), trim_mat, Vector3(0.0, -br * 0.56, 0.0))
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.10, 26, 10), glow_mat, Vector3(0.0, -br * 0.54, 0.0), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(bob, _sphere(br * 0.28, 12, 10), top_mat, Vector3(0.0, -br * 0.72, 0.0))
		"great_wall":
			# Imperial Bronze Temple Bell with glowing jade ring
			var bronze := _mat(Color(0.56, 0.44, 0.22), 0.34, 0.72)
			_add_mesh(bob, MeshKit.make_ornate_dome(br * 1.02, br * 1.40, 12, 26), bronze, Vector3(0.0, -br * 0.60, 0.0))
			_add_mesh(bob, MeshKit.make_torus(br * 0.98, br * 0.10, 26, 10), glow_mat, Vector3(0.0, -br * 0.52, 0.0), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 0.76, br * 0.08, 22, 8), trim_mat, Vector3(0.0, 0.05 * br, 0.0))
		"snowy":
			# Frosted Icicle Mace
			_add_mesh(bob, MeshKit.make_sculpted_rock(br * 0.86, 3, Vector3.ONE, 16, 10), body_mat)
			var spike := MeshKit.make_horn(br * 0.20, br * 0.82, 0.08, 8)
			for i in range(6):
				var ang := float(i) / 6.0 * TAU
				_add_mesh(bob, spike, top_mat, Vector3(cos(ang) * br * 0.62, 0.0, sin(ang) * br * 0.62), Vector3(0.0, -rad_to_deg(ang), -90.0))
			_add_mesh(bob, MeshKit.make_torus(br * 0.96, br * 0.08, 22, 8), glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
		"tokyo":
			# Neon Cyber-Lantern Hammer
			var cyan_glow := _mat(pal["accent"], 0.16, 0.10, 1.95)
			_add_mesh(bob, MeshKit.make_beveled_box(Vector3(br * 1.5, br * 1.5, br * 1.5), br * 0.28), body_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.10, 26, 10), glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.09, 26, 10), cyan_glow, Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3.ONE, false)
		"olympus":
			# Gilded Sun-Orb Astrolabe
			_add_mesh(bob, _sphere(br * 0.78, 20, 14), top_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 1.02, br * 0.09, 28, 10), trim_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 1.02, br * 0.08, 28, 10), glow_mat, Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 1.02, br * 0.08, 28, 10), trim_mat, Vector3.ZERO, Vector3(0.0, 0.0, 90.0))
		"mars":
			# Pressurized Meteor-Core Wrecking Pod
			var ion_glow := _mat(pal["accent"], 0.16, 0.10, 1.85)
			_add_mesh(bob, _sphere(br * 0.92, 20, 14), body_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 0.96, br * 0.11, 24, 10), top_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 0.98, br * 0.08, 24, 8), ion_glow, Vector3.ZERO, Vector3(90.0, 0.0, 0.0), Vector3.ONE, false)
		"volcano":
			# Flaming Obsidian Wrecking Ball
			_add_mesh(bob, MeshKit.make_sculpted_rock(br * 0.90, 7, Vector3.ONE, 16, 10), body_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 0.94, br * 0.11, 24, 10), glow_mat, Vector3.ZERO, Vector3(35.0, 0.0, 25.0), Vector3.ONE, false)
			var spike := MeshKit.make_horn(br * 0.18, br * 0.72, 0.14, 8)
			for i in range(6):
				var ang := float(i) / 6.0 * TAU
				_add_mesh(bob, spike, top_mat, Vector3(cos(ang) * br * 0.65, 0.0, sin(ang) * br * 0.65), Vector3(0.0, -rad_to_deg(ang), -90.0))
		"valhalla":
			# Cosmic Bifrost Star-Censer
			var bifrost_glow := _mat(pal["accent"], 0.16, 0.10, 1.9)
			_add_mesh(bob, _sphere(br * 0.80, 20, 14), body_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.09, 28, 10), trim_mat, Vector3.ZERO, Vector3(45.0, 0.0, 0.0))
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.09, 28, 10), bifrost_glow, Vector3.ZERO, Vector3(-45.0, 0.0, 45.0), Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 0.98, br * 0.08, 26, 10), glow_mat, Vector3.ZERO, Vector3(0.0, 45.0, 90.0), Vector3.ONE, false)
		"mustard_heaven":
			# Radiant Golden Halo Censer (NO food items!)
			_add_mesh(bob, _sphere(br * 0.76, 20, 14), top_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.10, 28, 10), glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.08, 28, 10), glow_mat, Vector3.ZERO, Vector3(60.0, 0.0, 35.0), Vector3.ONE, false)
			_add_mesh(bob, MeshKit.make_torus(br * 1.04, br * 0.08, 28, 10), trim_mat, Vector3.ZERO, Vector3(-60.0, 0.0, -35.0), Vector3.ONE, false)
		_:
			_add_mesh(bob, _sphere(br * 0.92, 20, 14), body_mat)
			_add_mesh(bob, MeshKit.make_torus(br * 0.96, br * 0.09, 24, 10), glow_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)

	return root


# ------------------------------------------------------------------------------
# 5. Bouncy Spring Pad Visual Builder
# ------------------------------------------------------------------------------

static func make_spring_pad_visual(theme_id: String, radius: float) -> Node3D:
	var t := _norm_theme(theme_id)
	var pal := _get_palette(t)
	var root := Node3D.new()
	root.name = "SpringPadVisual_" + t

	var r := maxf(0.45, radius)
	var top_mat := _mat(pal["top"], pal["rough"], pal["metal"])
	var body_mat := _mat(pal["body"], pal["rough"], pal["metal"])
	var trim_mat := _mat(pal["trim"], 0.24, maxf(0.35, pal["metal"]), 0.35)
	var glow_mat := _mat(pal["glow"], 0.16, 0.10, 1.75)

	match t:
		"beanstalk", "knoll":
			# Spotted Fairy-Shroom Bounce Cap
			var stalk_mat := _mat(Color(0.95, 0.90, 0.76), 0.62, 0.02)
			var cap_col := Color(0.86, 0.18, 0.22) if t == "knoll" else Color(0.18, 0.78, 0.38)
			var cap_mat := _mat(cap_col, 0.36, 0.05)
			var spot_mat := _mat(Color(1.0, 0.96, 0.82), 0.28, 0.02, 0.55)

			_add_mesh(root, MeshKit.make_fluted_column(r * 0.42, r * 0.36, 10, 20), stalk_mat, Vector3(0.0, r * 0.18, 0.0))
			_add_mesh(root, MeshKit.make_ornate_dome(r * 1.02, r * 0.46, 12, 26), cap_mat, Vector3(0.0, r * 0.22, 0.0))
			# Glowing spots on mushroom cap
			var spot_mesh := _sphere(r * 0.13, 10, 8)
			for i in range(6):
				var ang := float(i) / 6.0 * TAU
				_add_mesh(root, spot_mesh, spot_mat, Vector3(cos(ang) * r * 0.56, r * 0.52, sin(ang) * r * 0.56), Vector3.ZERO, Vector3(1.0, 0.55, 1.0), false)
			_add_mesh(root, spot_mesh, spot_mat, Vector3(0.0, r * 0.66, 0.0), Vector3.ZERO, Vector3(1.2, 0.45, 1.2), false)
			# Rising spore glow rim
			_add_mesh(root, MeshKit.make_torus(r * 1.04, r * 0.075, 28, 10), glow_mat, Vector3(0.0, r * 0.26, 0.0), Vector3.ZERO, Vector3.ONE, false)

		"mustard_heaven":
			# Fluffy Glowing Golden Mustard Cloud Cushion (NO food items!)
			var puff_mat := _mat(Color(1.0, 0.86, 0.34), 0.45, 0.08, 0.25)
			_add_mesh(root, MeshKit.make_sculpted_canopy(r * 0.82, 4, Vector3(1.18, 0.50, 1.18)), puff_mat, Vector3(0.0, r * 0.26, 0.0))
			for i in range(6):
				var ang := float(i) / 6.0 * TAU
				var sub := MeshKit.make_sculpted_canopy(r * 0.36, i + 1, Vector3(1.1, 0.68, 1.1))
				_add_mesh(root, sub, top_mat, Vector3(cos(ang) * r * 0.64, r * 0.22, sin(ang) * r * 0.64))
			# Double radiant halo rings
			_add_mesh(root, MeshKit.make_torus(r * 1.02, r * 0.07, 30, 10), glow_mat, Vector3(0.0, r * 0.30, 0.0), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(root, MeshKit.make_torus(r * 0.72, r * 0.055, 24, 8), glow_mat, Vector3(0.0, r * 0.52, 0.0), Vector3.ZERO, Vector3.ONE, false)

		"tokyo", "mars":
			# Glowing Sci-Fi Repulsor / Coiled Springboard
			var accent_glow := _mat(pal["accent"], 0.16, 0.10, 2.0)
			_add_mesh(root, _cyl(r * 0.96, r * 1.06, r * 0.18, 24), body_mat, Vector3(0.0, r * 0.09, 0.0))
			# Stacked glowing repulsor coils
			for i in range(3):
				var frac := float(i) / 2.0
				var coil_r := lerpf(r * 0.78, r * 0.92, frac)
				var cy := lerpf(r * 0.18, r * 0.42, frac)
				_add_mesh(root, MeshKit.make_torus(coil_r, r * 0.065, 26, 10), accent_glow if i == 1 else glow_mat, Vector3(0.0, cy, 0.0), Vector3.ZERO, Vector3.ONE, false)
			# Floating top launch plate
			_add_mesh(root, _cyl(r * 0.88, r * 0.82, r * 0.12, 24), top_mat, Vector3(0.0, r * 0.48, 0.0))
			_add_mesh(root, MeshKit.make_torus(r * 0.52, r * 0.05, 20, 8), accent_glow, Vector3(0.0, r * 0.55, 0.0), Vector3.ZERO, Vector3.ONE, false)

		_:
			# Ornate Coiled Springboard Dais (Olympus, Great Wall, Valhalla, SF, Snowy, Volcano)
			_add_mesh(root, _cyl(r * 0.96, r * 1.04, r * 0.16, 24), body_mat, Vector3(0.0, r * 0.08, 0.0))
			# Metallic spring coils
			for i in range(3):
				var cy := lerpf(r * 0.18, r * 0.36, float(i) / 2.0)
				_add_mesh(root, MeshKit.make_torus(r * 0.68, r * 0.065, 24, 10), trim_mat, Vector3(0.0, cy, 0.0))
			# Cushioned bounce dome top + rising glow rim
			_add_mesh(root, MeshKit.make_ornate_dome(r * 0.94, r * 0.24, 12, 24), top_mat, Vector3(0.0, r * 0.38, 0.0))
			_add_mesh(root, MeshKit.make_torus(r * 1.00, r * 0.075, 28, 10), glow_mat, Vector3(0.0, r * 0.40, 0.0), Vector3.ZERO, Vector3.ONE, false)

	return root
