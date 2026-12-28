extends RefCounted

## High-Detail "Inside the Internet" (Mt. Motherboard) Scenery & Hardware Kit (Godot 4.6.1).
## Dedicated PC Hardware, RGB Gaming Rig, Meme Monitor, Mechanical Keycap, Capacitor/RAM
## Monument, Malware Pit Spike & Distant Cyber Vista Landmarks Kit for Level 12.
##
## Public API Contract:
##   - populate_internet_world(parent, eval_y_fn, path_dist_fn, bounds_min, bounds_max, cfg) -> Node3D
##   - spawn_internet_vista_landmarks(parent, cfg) -> Node3D
##   - spawn_malware_pit_spikes(parent, center, size_xz) -> Node3D
##
## Built on HighPolyMeshKit + PropPBRMaterials + MultiMeshInstance3D batching with
## Jolt-safe orthonormalized colliders, 8.5m deep metallic circuit-plinth foundations,
## strict 404 chasm exclusion, and lightweight batched RGB/fan/data-packet animation.

const HighPolyMeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PropPBRMaterials = preload("res://scenes/levels/prop_pbr_materials.gd")

static var _mat_cache: Dictionary = {}
static var _prim_cache: Dictionary = {}
static var _custom_mesh_cache: Dictionary = {}

const MEME_SCREENS: Array[Dictionary] = [
	{
		"text": ":(\nBSOD: YOUR 3RD LEG\nRAN INTO A PROBLEM\nERR_LEG_TOO_HEAVY",
		"bg": Color(0.03, 0.34, 0.86),
		"emit": Color(0.06, 0.42, 0.98),
		"fg": Color(0.96, 0.98, 1.0),
		"outline": Color(0.02, 0.10, 0.32),
	},
	{
		"text": "ERROR 404\nLEG NOT FOUND\nPLEASE REBOOT KNEE",
		"bg": Color(0.14, 0.03, 0.06),
		"emit": Color(0.86, 0.12, 0.24),
		"fg": Color(1.0, 0.86, 0.88),
		"outline": Color(0.28, 0.02, 0.04),
	},
	{
		"text": "PING: 9999ms\nPACKET LOSS: 99%\nLAG SPIKE INBOUND!",
		"bg": Color(0.04, 0.12, 0.08),
		"emit": Color(0.10, 0.82, 0.36),
		"fg": Color(0.84, 1.0, 0.88),
		"outline": Color(0.02, 0.18, 0.06),
	},
	{
		"text": "DOWNLOAD FREE RAM!\nCLICK NOW FOR\n+64GB LEG MUSCLE!",
		"bg": Color(0.18, 0.06, 0.28),
		"emit": Color(0.76, 0.18, 0.96),
		"fg": Color(1.0, 0.94, 0.44),
		"outline": Color(0.18, 0.02, 0.24),
	},
	{
		"text": "PRO GAMER TIP:\nPRESS ALT+F4\nFOR FREE 1-UP!",
		"bg": Color(0.04, 0.14, 0.24),
		"emit": Color(0.14, 0.78, 0.98),
		"fg": Color(0.95, 1.0, 1.0),
		"outline": Color(0.02, 0.14, 0.22),
	},
	{
		"text": "GG EZ NO RE\nSKILL ISSUE DETECTED\nGIT GUD SISYPHUS",
		"bg": Color(0.10, 0.08, 0.18),
		"emit": Color(0.96, 0.34, 0.14),
		"fg": Color(1.0, 0.92, 0.72),
		"outline": Color(0.24, 0.06, 0.02),
	},
	{
		"text": "WINDOWS UPDATE 99%\nDO NOT TURN OFF\nYOUR 3RD LEG",
		"bg": Color(0.02, 0.24, 0.64),
		"emit": Color(0.08, 0.48, 0.96),
		"fg": Color(0.98, 0.99, 1.0),
		"outline": Color(0.01, 0.08, 0.24),
	},
	{
		"text": "CAPTCHA FAILED:\nSELECT ALL SQUARES\nWITH BROKEN LEGS",
		"bg": Color(0.14, 0.12, 0.04),
		"emit": Color(0.96, 0.72, 0.12),
		"fg": Color(1.0, 0.98, 0.86),
		"outline": Color(0.24, 0.14, 0.02),
	},
]

const RGB_PALETTE: Array[Color] = [
	Color(0.08, 0.94, 1.0),   # Electric Cyan
	Color(1.0, 0.16, 0.76),   # Neon Magenta
	Color(0.24, 1.0, 0.38),   # Razer Acid Green
	Color(0.62, 0.26, 1.0),   # Ultraviolet Purple
	Color(1.0, 0.72, 0.10),   # Gold Amber
	Color(0.18, 0.56, 1.0),   # Cobalt Blue
]


# ==============================================================================
# LIGHTWEIGHT BATCHED ANIMATION CONTROLLERS
# ==============================================================================

class RGBHardwareAnimator extends Node3D:
	## Batched animator for spinning cooling fans, pulsing Wi-Fi arcs, and
	## racing fiber-optic data-packet rings. One controller drives dozens of props.
	var fans: Array[Dictionary] = []
	var pulse_arcs: Array[Dictionary] = []
	var packet_rings: Array[Dictionary] = []
	var _t: float = 0.0

	func add_fan(node: Node3D, axis: Vector3, speed: float) -> void:
		fans.append({
			"node": node,
			"axis": axis.normalized(),
			"speed": speed,
		})

	func add_pulse_arc(node: Node3D, phase: float, base_scale: Vector3, amp: float = 0.06) -> void:
		pulse_arcs.append({
			"node": node,
			"phase": phase,
			"base_scale": base_scale,
			"amp": amp,
		})

	func add_packet_ring(
		node: Node3D,
		p0: Vector3,
		p1: Vector3,
		p2: Vector3,
		speed: float,
		phase: float
	) -> void:
		packet_rings.append({
			"node": node,
			"p0": p0,
			"p1": p1,
			"p2": p2,
			"speed": speed,
			"phase": phase,
		})

	func _process(delta: float) -> void:
		_t += delta
		for f in fans:
			var n: Node3D = f["node"] as Node3D
			if is_instance_valid(n):
				n.rotate_object_local(f["axis"] as Vector3, float(f["speed"]) * delta)

		for pa in pulse_arcs:
			var n: Node3D = pa["node"] as Node3D
			if is_instance_valid(n):
				var wave := 1.0 + sin(_t * 3.4 - float(pa["phase"])) * float(pa["amp"])
				n.scale = (pa["base_scale"] as Vector3) * wave

		for pk in packet_rings:
			var n: Node3D = pk["node"] as Node3D
			if not is_instance_valid(n):
				continue
			var u := fposmod(_t * float(pk["speed"]) + float(pk["phase"]), 1.0)
			var inv := 1.0 - u
			var p0: Vector3 = pk["p0"] as Vector3
			var p1: Vector3 = pk["p1"] as Vector3
			var p2: Vector3 = pk["p2"] as Vector3
			# Quadratic Bezier position & tangent along the fiber-optic highway
			var pos := (inv * inv) * p0 + (2.0 * inv * u) * p1 + (u * u) * p2
			var tang := (2.0 * inv * (p1 - p0) + 2.0 * u * (p2 - p1))
			n.position = pos
			if tang.length_squared() > 0.001:
				var up_dir := tang.normalized()
				var ref_ax := Vector3.UP if absf(up_dir.dot(Vector3.UP)) < 0.94 else Vector3.RIGHT
				var x_ax := up_dir.cross(ref_ax).normalized()
				var z_ax := x_ax.cross(up_dir).normalized()
				n.basis = Basis(x_ax, up_dir, z_ax)


class DataPacketSkyFlock extends Node3D:
	## Circling neon data-packet sprites high above Mt. Motherboard.
	var members: Array[Dictionary] = []
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		for m in members:
			var n: Node3D = m["node"] as Node3D
			if not is_instance_valid(n):
				continue
			var ang := float(m["phase"]) + _t * float(m["speed"]) * float(m["dir"])
			var rad := float(m["radius"])
			var bob := sin(_t * float(m["bob_spd"]) + float(m["phase"]) * 2.0) * float(m["bob_amp"])
			n.position = Vector3(cos(ang) * rad, float(m["base_y"]) + bob, sin(ang) * rad)
			n.rotation.y = -ang + (0.0 if float(m["dir"]) > 0.0 else PI)
			n.rotation.z = sin(_t * 4.5 + float(m["phase"])) * 0.25


# ==============================================================================
# CACHED MATERIALS & PRIMITIVES
# ==============================================================================

static func _mat(
	col: Color,
	rough: float = 0.55,
	metal: float = 0.25,
	emissive: Color = Color(0, 0, 0, 0),
	emissive_energy: float = 0.0,
	alpha: float = 1.0,
	unshaded: bool = false,
	use_vertex_color: bool = false
) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f|%.2f|%d|%d" % [
		col.to_html(true), rough, metal, emissive.to_html(false),
		emissive_energy, alpha, int(unshaded), int(use_vertex_color)
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	m.vertex_color_use_as_albedo = use_vertex_color
	if emissive_energy > 0.01:
		m.emission_enabled = true
		m.emission = emissive
		m.emission_energy_multiplier = emissive_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_cache[key] = m
	return m


static func _cyl_mesh(r_top: float, r_bot: float, h: float, segs: int = 12) -> CylinderMesh:
	var key := "cyl|%.3f|%.3f|%.3f|%d" % [r_top, r_bot, h, segs]
	if _prim_cache.has(key):
		return _prim_cache[key] as CylinderMesh
	var c := CylinderMesh.new()
	c.top_radius = maxf(0.005, r_top)
	c.bottom_radius = maxf(0.005, r_bot)
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	_prim_cache[key] = c
	return c


static func _sphere_mesh(r: float, segs: int = 12, rings: int = 8) -> SphereMesh:
	var key := "sph|%.3f|%d|%d" % [r, segs, rings]
	if _prim_cache.has(key):
		return _prim_cache[key] as SphereMesh
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = segs
	s.rings = rings
	_prim_cache[key] = s
	return s


static func _box_mesh(size: Vector3) -> BoxMesh:
	var key := "box|%.3f|%.3f|%.3f" % [size.x, size.y, size.z]
	if _prim_cache.has(key):
		return _prim_cache[key] as BoxMesh
	var b := BoxMesh.new()
	b.size = size
	_prim_cache[key] = b
	return b


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = false
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadow
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)
	return mi


static func _add_pipe_segment(
	parent: Node3D,
	a: Vector3,
	b: Vector3,
	radius: float,
	mat: Material,
	segs: int = 8
) -> MeshInstance3D:
	var diff := b - a
	var length := diff.length()
	if length < 0.05:
		return null
	var mid := (a + b) * 0.5
	var mi := MeshInstance3D.new()
	mi.mesh = _cyl_mesh(radius, radius, length, segs)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var up_dir := diff / length
	var ref_axis := Vector3.FORWARD if absf(up_dir.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT
	var x_axis := up_dir.cross(ref_axis).normalized()
	var z_axis := x_axis.cross(up_dir).normalized()
	mi.transform = Transform3D(Basis(x_axis, up_dir, z_axis), mid)
	parent.add_child(mi)
	return mi


static func _add_quad(
	st: SurfaceTool,
	a: Vector3, b: Vector3, c: Vector3, d: Vector3,
	uva: Vector2, uvb: Vector2, uvc: Vector2, uvd: Vector2
) -> void:
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvb)
	st.add_vertex(b)
	st.set_uv(uvc)
	st.add_vertex(c)
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvc)
	st.add_vertex(c)
	st.set_uv(uvd)
	st.add_vertex(d)


# ==============================================================================
# BESPOKE CACHED PROCEDURAL HARDWARE MESHES
# ==============================================================================

## Sculpted tapered mechanical keycap with a slightly concave top dish (centered on Y).
static func _make_keycap_mesh(base_w: float, base_d: float, height: float, top_ratio: float = 0.72) -> ArrayMesh:
	var key := "keycap|%.2f|%.2f|%.2f|%.2f" % [base_w, base_d, height, top_ratio]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var bw := base_w * 0.5
	var bd := base_d * 0.5
	var tw := bw * top_ratio
	var td := bd * top_ratio
	var hy := height * 0.5
	var dish_y := hy - height * 0.08

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var b0 := Vector3(-bw, -hy, -bd)
	var b1 := Vector3(bw, -hy, -bd)
	var b2 := Vector3(bw, -hy, bd)
	var b3 := Vector3(-bw, -hy, bd)

	var t0 := Vector3(-tw, hy, -td)
	var t1 := Vector3(tw, hy, -td)
	var t2 := Vector3(tw, hy, td)
	var t3 := Vector3(-tw, hy, td)
	var tc := Vector3(0.0, dish_y, 0.0)

	# 4 tapered side walls
	_add_quad(st, b0, b1, t1, t0, Vector2(0, 0), Vector2(1, 0), Vector2(0.85, 1), Vector2(0.15, 1))
	_add_quad(st, b1, b2, t2, t1, Vector2(0, 0), Vector2(1, 0), Vector2(0.85, 1), Vector2(0.15, 1))
	_add_quad(st, b2, b3, t3, t2, Vector2(0, 0), Vector2(1, 0), Vector2(0.85, 1), Vector2(0.15, 1))
	_add_quad(st, b3, b0, t0, t3, Vector2(0, 0), Vector2(1, 0), Vector2(0.85, 1), Vector2(0.15, 1))

	# Concave top dish (4 triangles meeting at slightly recessed center)
	var top_ring: Array[Vector3] = [t0, t1, t2, t3]
	for i in range(4):
		var j := (i + 1) % 4
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(tc)
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(top_ring[i])
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(top_ring[j])

	# Bottom cap
	_add_quad(st, b3, b2, b1, b0, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh




## Single-mesh 6-blade PC/GPU cooling fan rotor in XY plane (rotates around local Z!).
static func _make_fan_rotor_mesh(radius: float, hub_r: float = 0.28, blade_count: int = 6) -> ArrayMesh:
	var key := "fan|%.2f|%.2f|%d" % [radius, hub_r, blade_count]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hr := radius * hub_r
	var hub_depth := maxf(0.06, radius * 0.14)
	var hub_segs := 10
	# Central hub cylinder along Z
	for i in range(hub_segs):
		var a0 := float(i) * TAU / float(hub_segs)
		var a1 := float(i + 1) * TAU / float(hub_segs)
		var p0f := Vector3(cos(a0) * hr, sin(a0) * hr, hub_depth * 0.5)
		var p1f := Vector3(cos(a1) * hr, sin(a1) * hr, hub_depth * 0.5)
		var p0b := Vector3(cos(a0) * hr, sin(a0) * hr, -hub_depth * 0.5)
		var p1b := Vector3(cos(a1) * hr, sin(a1) * hr, -hub_depth * 0.5)
		_add_quad(st, p0b, p1b, p1f, p0f, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		# Front hub cap
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3(0.0, 0.0, hub_depth * 0.5))
		st.set_uv(Vector2(1.0, 0.5))
		st.add_vertex(p0f)
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(p1f)

	# Swept, pitched cooling blades (both faces so blades read crisply from any angle)
	var b_pitch := radius * 0.12
	for b in range(blade_count):
		var ang := float(b) * TAU / float(blade_count)
		var a_in0 := ang - 0.16
		var a_in1 := ang + 0.16
		var a_out0 := ang - 0.22 + 0.24
		var a_out1 := ang + 0.26 + 0.24
		var r_in := hr * 0.92
		var r_out := radius * 0.96
		var v0 := Vector3(cos(a_in0) * r_in, sin(a_in0) * r_in, -b_pitch * 0.45)
		var v1 := Vector3(cos(a_in1) * r_in, sin(a_in1) * r_in, b_pitch * 0.45)
		var v2 := Vector3(cos(a_out1) * r_out, sin(a_out1) * r_out, b_pitch)
		var v3 := Vector3(cos(a_out0) * r_out, sin(a_out0) * r_out, -b_pitch)
		_add_quad(st, v0, v1, v2, v3, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		_add_quad(st, v3, v2, v1, v0, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh




## Gently curved ultrawide monitor panel (facing +Z, centered at origin).
static func _make_curved_panel_mesh(width: float, height: float, curve_depth: float = 0.55, segs: int = 10) -> ArrayMesh:
	var key := "cpanel|%.2f|%.2f|%.2f|%d" % [width, height, curve_depth, segs]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := width * 0.5
	var hh := height * 0.5

	for i in range(segs):
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var x0 := lerpf(-hw, hw, u0)
		var x1 := lerpf(-hw, hw, u1)
		var t0 := (u0 - 0.5) * 2.0
		var t1 := (u1 - 0.5) * 2.0
		var z0 := t0 * t0 * curve_depth
		var z1 := t1 * t1 * curve_depth
		var a := Vector3(x0, -hh, z0)
		var b := Vector3(x1, -hh, z1)
		var c := Vector3(x1, hh, z1)
		var d := Vector3(x0, hh, z0)
		_add_quad(st, a, b, c, d, Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh




## Faceted jagged crimson malware crystal/virus spike (base at y = -h/2, sharp tip at y = +h/2).
static func _make_malware_spike_mesh(base_r: float = 0.36, height: float = 3.4) -> ArrayMesh:
	var key := "mspike|%.2f|%.2f" % [base_r, height]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hy := height * 0.5
	var sides := 5
	var rings_y: Array[float] = [-hy, -hy * 0.15, hy * 0.42, hy]
	var rings_r: Array[float] = [base_r, base_r * 0.86, base_r * 0.44, 0.014]
	var twist_off: Array[float] = [0.0, 0.22, -0.18, 0.12]

	for r in range(rings_y.size() - 1):
		var y0 := rings_y[r]
		var y1 := rings_y[r + 1]
		var r0 := rings_r[r]
		var r1 := rings_r[r + 1]
		var tw0 := twist_off[r]
		var tw1 := twist_off[r + 1]
		for s in range(sides):
			var sn := (s + 1) % sides
			var a0 := float(s) * TAU / float(sides)
			var a1 := float(sn) * TAU / float(sides)
			var jag0 := 1.0 + (0.22 if (s % 2 == 0) else -0.14)
			var jag1 := 1.0 + (0.22 if (sn % 2 == 0) else -0.14)
			var p00 := Vector3(cos(a0 + tw0) * r0 * jag0, y0, sin(a0 + tw0) * r0 * jag0)
			var p10 := Vector3(cos(a1 + tw0) * r0 * jag1, y0, sin(a1 + tw0) * r0 * jag1)
			var p11 := Vector3(cos(a1 + tw1) * r1 * jag1, y1, sin(a1 + tw1) * r1 * jag1)
			var p01 := Vector3(cos(a0 + tw1) * r1 * jag0, y1, sin(a0 + tw1) * r1 * jag0)
			_add_quad(st, p00, p10, p11, p01, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Helper: append an axis-aligned box with outward-facing normals to a SurfaceTool.
static func _add_box_to_st(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var x0 := center.x - hx
	var x1 := center.x + hx
	var y0 := center.y - hy
	var y1 := center.y + hy
	var z0 := center.z - hz
	var z1 := center.z + hz

	var v000 := Vector3(x0, y0, z0)
	var v100 := Vector3(x1, y0, z0)
	var v101 := Vector3(x1, y0, z1)
	var v001 := Vector3(x0, y0, z1)
	var v010 := Vector3(x0, y1, z0)
	var v110 := Vector3(x1, y1, z0)
	var v111 := Vector3(x1, y1, z1)
	var v011 := Vector3(x0, y1, z1)

	var uv0 := Vector2(0.0, 0.0)
	var uv1 := Vector2(1.0, 0.0)
	var uv2 := Vector2(1.0, 1.0)
	var uv3 := Vector2(0.0, 1.0)

	# +Z, -Z, +X, -X, +Y, -Y (clockwise when viewed from outside)
	_add_quad(st, v101, v001, v011, v111, uv0, uv1, uv2, uv3)
	_add_quad(st, v000, v100, v110, v010, uv0, uv1, uv2, uv3)
	_add_quad(st, v100, v101, v111, v110, uv0, uv1, uv2, uv3)
	_add_quad(st, v001, v000, v010, v011, uv0, uv1, uv2, uv3)
	_add_quad(st, v010, v110, v111, v011, uv0, uv1, uv2, uv3)
	_add_quad(st, v001, v101, v100, v000, uv0, uv1, uv2, uv3)


## 16 discrete gold gull-wing IC pins (4 on each side of a unit 1x1 CPU package).
static func _make_cpu_pins_mesh() -> ArrayMesh:
	var key := "cpu_pins_16"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var offsets: Array[float] = [-0.33, -0.11, 0.11, 0.33]
	for off in offsets:
		# +X and -X sides
		for sx: float in [-1.0, 1.0]:
			_add_box_to_st(st, Vector3(sx * 0.56, 0.14, off), Vector3(0.18, 0.10, 0.09))
			_add_box_to_st(st, Vector3(sx * 0.62, -0.14, off), Vector3(0.08, 0.56, 0.09))
			_add_box_to_st(st, Vector3(sx * 0.66, -0.38, off), Vector3(0.12, 0.08, 0.10))
		# +Z and -Z sides
		for sz: float in [-1.0, 1.0]:
			_add_box_to_st(st, Vector3(off, 0.14, sz * 0.56), Vector3(0.09, 0.10, 0.18))
			_add_box_to_st(st, Vector3(off, -0.14, sz * 0.62), Vector3(0.09, 0.56, 0.08))
			_add_box_to_st(st, Vector3(off, -0.38, sz * 0.66), Vector3(0.10, 0.08, 0.12))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Recessed steel server rack cabinet frame with horizontal shelf dividers (unit 1x1x1, front +Z).
static func _make_server_cabinet_mesh() -> ArrayMesh:
	var key := "srv_cabinet_v2"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Core rear enclosure (recessed from +Z front face)
	_add_box_to_st(st, Vector3(0.0, 0.0, -0.06), Vector3(0.92, 0.96, 0.88))
	# Outer left, right, top, bottom steel cabinet pillars framing the front bay
	_add_box_to_st(st, Vector3(-0.46, 0.0, 0.0), Vector3(0.09, 1.0, 1.0))
	_add_box_to_st(st, Vector3(0.46, 0.0, 0.0), Vector3(0.09, 1.0, 1.0))
	_add_box_to_st(st, Vector3(0.0, 0.47, 0.0), Vector3(1.0, 0.07, 1.02))
	_add_box_to_st(st, Vector3(0.0, -0.47, 0.0), Vector3(1.0, 0.07, 1.02))
	# Horizontal rack shelf dividers across the front bay
	for i in range(7):
		var sy := lerpf(-0.36, 0.36, float(i) / 6.0)
		_add_box_to_st(st, Vector3(0.0, sy, 0.44), Vector3(0.84, 0.022, 0.10))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## 8 horizontal 1U/2U server blade LED strips + discrete indicator lights (unit 1x1, front +Z).
static func _make_server_blades_mesh() -> ArrayMesh:
	var key := "srv_blades_8u"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(8):
		var sy := lerpf(-0.41, 0.41, float(i) / 7.0)
		# Left horizontal blade vent/glow strip
		_add_box_to_st(st, Vector3(-0.14, sy, 0.0), Vector3(0.56, 0.042, 0.10))
		# 3 discrete blinking-style status LED dots on the right side of each blade
		_add_box_to_st(st, Vector3(0.24, sy, 0.02), Vector3(0.06, 0.042, 0.12))
		_add_box_to_st(st, Vector3(0.34, sy, 0.02), Vector3(0.06, 0.042, 0.12))
		if i % 2 == 0:
			_add_box_to_st(st, Vector3(0.43, sy, 0.02), Vector3(0.05, 0.042, 0.12))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Gleaming silver electrolytic capacitor trim: top vent cap + vertical polarity stripe + twin leads.
static func _make_capacitor_trim_mesh() -> ArrayMesh:
	var key := "cap_trim_v2"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Octagonal metallic top vent cap (matches r=0.68, h=2.6 cylinder -> top at y=+1.30)
	var segs := 12
	var r_cap := 0.67
	var y_bot := 1.24
	var y_top := 1.42
	for i in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		var p0b := Vector3(cos(a0) * r_cap, y_bot, sin(a0) * r_cap)
		var p1b := Vector3(cos(a1) * r_cap, y_bot, sin(a1) * r_cap)
		var p0t := Vector3(cos(a0) * r_cap * 0.95, y_top, sin(a0) * r_cap * 0.95)
		var p1t := Vector3(cos(a1) * r_cap * 0.95, y_top, sin(a1) * r_cap * 0.95)
		_add_quad(st, p0b, p1b, p1t, p0t, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		# Top cap fan
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3(0.0, y_top, 0.0))
		st.set_uv(Vector2(1.0, 0.5))
		st.add_vertex(p0t)
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(p1t)
	# Raised metallic vent cross ribs on top cap
	_add_box_to_st(st, Vector3(0.0, y_top + 0.02, 0.0), Vector3(1.02, 0.04, 0.09))
	_add_box_to_st(st, Vector3(0.0, y_top + 0.02, 0.0), Vector3(0.09, 0.04, 1.02))
	# Vertical silver polarity stripe along +Z face
	_add_box_to_st(st, Vector3(0.0, 0.0, 0.67), Vector3(0.24, 2.38, 0.08))
	# Twin silver wire lead pins descending from bottom
	_add_box_to_st(st, Vector3(-0.28, -1.55, 0.0), Vector3(0.11, 0.62, 0.11))
	_add_box_to_st(st, Vector3(0.28, -1.55, 0.0), Vector3(0.11, 0.62, 0.11))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Grounded Tier-2 Desktop Monitor frame: stand base + neck pillar + rear shell + 4-sided bezel.
static func _make_t2_monitor_frame_mesh() -> ArrayMesh:
	var key := "t2_mon_frame"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Stand foot base (extends slightly below y=0 for clean grounding)
	_add_box_to_st(st, Vector3(0.0, -0.04, 0.05), Vector3(1.85, 0.36, 1.15))
	# Neck pillar
	_add_box_to_st(st, Vector3(0.0, 0.72, -0.18), Vector3(0.42, 1.24, 0.34))
	# Monitor rear housing + VESA hump
	_add_box_to_st(st, Vector3(0.0, 2.08, -0.16), Vector3(3.36, 2.12, 0.30))
	_add_box_to_st(st, Vector3(0.0, 2.08, -0.36), Vector3(2.10, 1.35, 0.22))
	# Crisp 4-sided front bezel surrounding recessed screen cavity (facing +Z)
	_add_box_to_st(st, Vector3(0.0, 3.06, 0.05), Vector3(3.42, 0.18, 0.18))   # Top bezel
	_add_box_to_st(st, Vector3(0.0, 1.06, 0.05), Vector3(3.42, 0.28, 0.20))   # Bottom chin
	_add_box_to_st(st, Vector3(-1.62, 2.08, 0.05), Vector3(0.18, 2.12, 0.18)) # Left bezel
	_add_box_to_st(st, Vector3(1.62, 2.08, 0.05), Vector3(0.18, 2.12, 0.18))  # Right bezel

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Grounded Tier-2 Desktop Monitor glowing screen face + power LED dot (matches frame).
static func _make_t2_monitor_screen_mesh() -> ArrayMesh:
	var key := "t2_mon_screen"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Glowing screen panel seated inside the bezel cavity
	_add_box_to_st(st, Vector3(0.0, 2.09, 0.03), Vector3(3.08, 1.82, 0.08))
	# Power LED indicator on bottom-right chin
	_add_box_to_st(st, Vector3(1.26, 1.06, 0.16), Vector3(0.14, 0.08, 0.06))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Tier-2 Cyber Wi-Fi Signal Beacon mast: central antenna + 3 stacked glowing signal rings + emitter tip.
static func _make_signal_beacon_mesh() -> ArrayMesh:
	var key := "t2_signal_beacon"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Central glowing antenna core mast (height 3.8, centered at origin: y = -1.9..+1.9)
	_add_box_to_st(st, Vector3(0.0, -0.10, 0.0), Vector3(0.24, 3.60, 0.24))
	# 3 stacked square emitter rings near the top
	var ring_specs := [
		{"y": 0.45, "r": 0.52, "t": 0.10},
		{"y": 1.00, "r": 0.72, "t": 0.10},
		{"y": 1.52, "r": 0.92, "t": 0.11},
	]
	for rs in ring_specs:
		var ry := float(rs["y"])
		var rr := float(rs["r"])
		var rt := float(rs["t"])
		_add_box_to_st(st, Vector3(0.0, ry, rr), Vector3(rr * 2.0 + rt, rt, rt))
		_add_box_to_st(st, Vector3(0.0, ry, -rr), Vector3(rr * 2.0 + rt, rt, rt))
		_add_box_to_st(st, Vector3(rr, ry, 0.0), Vector3(rt, rt, rr * 2.0 - rt))
		_add_box_to_st(st, Vector3(-rr, ry, 0.0), Vector3(rt, rt, rr * 2.0 - rt))
	# Crowning glowing beacon orb/diamond
	_add_box_to_st(st, Vector3(0.0, 1.92, 0.0), Vector3(0.42, 0.42, 0.42))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Tier-3 Extruded Multi-Fin Aluminum Heatsink (unit 1x1x1: solid base + 6 parallel cooling fins!).
static func _make_heatsink_fin_array_mesh() -> ArrayMesh:
	var key := "t3_heatsink_6fin"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Solid thermal base plate
	_add_box_to_st(st, Vector3(0.0, -0.42, 0.0), Vector3(1.0, 0.16, 1.0))
	# 6 tall parallel extruded cooling fins with crisp air channels between them
	for i in range(6):
		var fx := lerpf(-0.45, 0.45, float(i) / 5.0)
		_add_box_to_st(st, Vector3(fx, 0.06, 0.0), Vector3(0.078, 0.88, 1.0))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Tier-3 Far Server Monolith horizontal illuminated server-floor bands (unit 1x1x1).
static func _make_far_server_bands_mesh() -> ArrayMesh:
	var key := "t3_srv_bands_4"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for by in [-0.18, 0.06, 0.28, 0.46]:
		_add_box_to_st(st, Vector3(0.0, by, 0.0), Vector3(1.04, 0.045, 1.04))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Sleek glowing cyber data-packet arrow/chevron for ambient sky flocks (points +Z).
static func _make_data_packet_arrow_mesh() -> ArrayMesh:
	var key := "data_pkt_arrow"
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Central glowing core fuselage
	_add_box_to_st(st, Vector3(0.0, 0.0, 0.0), Vector3(0.32, 0.24, 1.35))
	# Swept chevron wings + pointed nose
	_add_box_to_st(st, Vector3(0.0, 0.0, 0.48), Vector3(0.68, 0.16, 0.36))
	_add_box_to_st(st, Vector3(0.0, 0.0, 0.14), Vector3(1.18, 0.14, 0.32))
	_add_box_to_st(st, Vector3(0.0, 0.0, -0.45), Vector3(0.54, 0.14, 0.26))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Iconic Classic Mouse Cursor Pointer Arrow extruded 3D mesh (standing upright in XY plane).
static func _make_cursor_arrow_mesh(depth: float, border_expand: float = 0.0) -> ArrayMesh:
	var key := "cursor_arrow|%.2f|%.2f" % [depth, border_expand]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var e := border_expand
	# Iconic 7-vertex cursor polygon decomposed into 3 convex triangles + 1 tail quad
	var a := Vector2(-1.45 - e * 0.7, 6.45 + e * 1.35)      # Sharp tip
	var b := Vector2(-1.45 - e * 0.9, 1.25 - e * 1.15)      # Bottom-left wing
	var c := Vector2(-0.18 - e * 0.25, 2.38 - e * 0.20)     # Inner-left notch
	var d := Vector2(0.70 + e * 0.25, 2.62 - e * 0.20)      # Inner-right notch
	var ew := Vector2(2.35 + e * 1.25, 2.62 - e * 0.65)     # Right wing
	var g := Vector2(0.62 - e * 0.75, 0.38 - e * 0.95)      # Tail bottom-left
	var f := Vector2(1.58 + e * 0.85, 0.78 - e * 0.75)      # Tail bottom-right

	var hz := depth * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Helper to add front (+Z) and back (-Z) triangle with proper winding
	var tris := [
		[a, b, c],
		[a, c, d],
		[a, d, ew],
		[c, g, f],
		[c, f, d],
	]
	for tri in tris:
		var p0: Vector2 = tri[0]
		var p1: Vector2 = tri[1]
		var p2: Vector2 = tri[2]
		# Front face (+Z) — clockwise from +Z: p0 -> p2 -> p1
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(Vector3(p0.x, p0.y, hz))
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(Vector3(p2.x, p2.y, hz))
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(Vector3(p1.x, p1.y, hz))
		# Back face (-Z) — clockwise from -Z: p0 -> p1 -> p2
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(Vector3(p0.x, p0.y, -hz))
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(Vector3(p1.x, p1.y, -hz))
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(Vector3(p2.x, p2.y, -hz))

	# Outer perimeter side walls (CCW loop: a -> b -> c -> g -> f -> d -> ew -> a)
	var perim: Array[Vector2] = [a, b, c, g, f, d, ew]
	for i in range(perim.size()):
		var p0 := perim[i]
		var p1 := perim[(i + 1) % perim.size()]
		var f0 := Vector3(p0.x, p0.y, hz)
		var f1 := Vector3(p1.x, p1.y, hz)
		var b1 := Vector3(p1.x, p1.y, -hz)
		var b0 := Vector3(p0.x, p0.y, -hz)
		_add_quad(st, f0, f1, b1, b0, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


# ==============================================================================
# MULTIMESH & TERRAIN HELPERS
# ==============================================================================

static func _make_multimesh_node(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	mat: Material,
	transforms: Array[Transform3D]
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


static func _make_colored_multimesh_node(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	mat: Material,
	transforms: Array[Transform3D],
	colors: Array[Color]
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	var c_count := colors.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i] if i < c_count else Color.WHITE)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


static func _eval_slope(eval_y_fn: Callable, x: float, z: float, y_center: float) -> float:
	var yx := float(eval_y_fn.call(x + 2.0, z))
	var yz := float(eval_y_fn.call(x, z + 2.0))
	if is_nan(yx) or is_inf(yx) or is_nan(yz) or is_inf(yz):
		return 99.0
	return maxf(absf(yx - y_center), absf(yz - y_center)) * 0.5


static func _is_in_chasm(chasm_checker: Callable, x: float, z: float, margin: float = 5.0) -> bool:
	if not chasm_checker.is_valid():
		return false
	if chasm_checker.get_argument_count() == 2:
		return bool(chasm_checker.call(x, z))
	return bool(chasm_checker.call(x, z, margin))


# ==============================================================================
# TIER-1 HERO HARDWARE MONUMENTS (8.5m PLINTH + JOLT-SAFE SOLID COLLIDER)
# ==============================================================================

static func _add_circuit_plinth(root: Node3D, width: float, depth: float, is_round: bool = false, accent: Color = Color(0.08, 0.94, 1.0)) -> void:
	# 8.5m deep metallic circuit-plinth foundation (y = +0.30 down to y = -8.50 -> height 8.8m)
	const PLINTH_H := 8.8
	const PLINTH_Y := -4.1
	var plinth_mat := PropPBRMaterials.get_metal_mat(Color(0.14, 0.18, 0.22), 0.72, 0.75)
	var pcb_collar := _mat(Color(0.05, 0.22, 0.16), 0.42, 0.32)
	var trace_mat := _mat(accent, 0.18, 0.15, accent, 1.85)

	if is_round:
		var r := maxf(width, depth) * 0.5
		_add_mesh(root, _cyl_mesh(r, r * 1.08, PLINTH_H, 18), plinth_mat, Vector3(0.0, PLINTH_Y, 0.0))
		_add_mesh(root, _cyl_mesh(r * 1.04, r * 1.04, 0.42, 18), pcb_collar, Vector3(0.0, 0.16, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_torus(r * 1.02, 0.07, 22, 8), trace_mat, Vector3(0.0, 0.34, 0.0))
	else:
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(width, PLINTH_H, depth), 0.14), plinth_mat, Vector3(0.0, PLINTH_Y, 0.0))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(width + 0.28, 0.42, depth + 0.28), 0.08), pcb_collar, Vector3(0.0, 0.16, 0.0))
		_add_mesh(root, _box_mesh(Vector3(width + 0.36, 0.10, depth + 0.36)), trace_mat, Vector3(0.0, 0.32, 0.0))


static func _add_box_collider(root: Node3D, size: Vector3, offset: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "HardwareCollider"
	root.add_child(body)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	col.position = offset
	body.add_child(col)


static func _add_cyl_collider(root: Node3D, radius: float, height: float, offset: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "HardwareCollider"
	root.add_child(body)
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	col.shape = cyl
	col.position = offset
	body.add_child(col)


## HERO 1: Matte-Black RGB Gaming PC Tower with tempered glass, 3 spinning RGB cooling fans,
## neon liquid-cooling loop & glowing interior GPU!
static func _build_hero_gaming_pc(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int,
	animator: RGBHardwareAnimator
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroRGBGamingPC_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var c1: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	var c2: Color = RGB_PALETTE[(variant_idx + 2) % RGB_PALETTE.size()]
	var c3: Color = RGB_PALETTE[(variant_idx + 4) % RGB_PALETTE.size()]

	_add_circuit_plinth(root, 4.4, 5.4, false, c1)
	_add_box_collider(root, Vector3(3.6, 8.2, 4.8), Vector3(0.0, 4.2, 0.0))

	var chassis_mat := PropPBRMaterials.get_metal_mat(Color(0.11, 0.12, 0.15), 0.78, 0.62)
	var trim_dark := PropPBRMaterials.get_metal_mat(Color(0.18, 0.20, 0.24), 0.82, 0.52)
	var glass_mat := _mat(Color(0.08, 0.14, 0.22), 0.08, 0.15, c1, 0.18, 0.28)
	var rgb1_mat := _mat(c1, 0.16, 0.10, c1, 2.4)
	var rgb2_mat := _mat(c2, 0.16, 0.10, c2, 2.4)
	var rgb3_mat := _mat(c3, 0.16, 0.10, c3, 2.4)
	var fan_blade_mat := _mat(Color(0.92, 0.96, 1.0), 0.26, 0.12, c1, 0.75)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.96, 0.78, 0.24), 0.90, 0.30)

	# Rubberized metallic case feet
	for fx in [-1.35, 1.35]:
		for fz in [-1.85, 1.85]:
			_add_mesh(root, _cyl_mesh(0.28, 0.34, 0.36, 10), trim_dark, Vector3(fx, 0.42, fz))

	# Hollow-sided beveled steel chassis (backplate, top, bottom, rear, front bezel) so interior is visible!
	# Bottom PSU shroud
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.4, 1.35, 4.6), 0.10), chassis_mat, Vector3(0.0, 1.22, 0.0))
	# Top roof + ventilation mesh
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.4, 0.55, 4.6), 0.10), chassis_mat, Vector3(0.0, 7.85, 0.0))
	_add_mesh(root, _box_mesh(Vector3(2.4, 0.08, 3.2)), trim_dark, Vector3(0.0, 8.14, -0.1))
	# Right solid steel motherboard-tray wall (-X)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.42, 6.2, 4.55), 0.08), chassis_mat, Vector3(-1.48, 4.75, 0.0))
	# Rear I/O panel (-Z)
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.35, 6.2, 0.38), 0.08), chassis_mat, Vector3(0.0, 4.75, -2.10))
	# Front frame pillars (+Z) framing the 3 RGB intake fans
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.45, 6.4, 0.48), 0.06), chassis_mat, Vector3(-1.46, 4.75, 2.06))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.45, 6.4, 0.48), 0.06), chassis_mat, Vector3(1.46, 4.75, 2.06))
	# Vertical RGB front edge accent strips
	_add_mesh(root, _box_mesh(Vector3(0.10, 6.3, 0.10)), rgb1_mat, Vector3(-1.66, 4.75, 2.28))
	_add_mesh(root, _box_mesh(Vector3(0.10, 6.3, 0.10)), rgb2_mat, Vector3(1.66, 4.75, 2.28))

	# 3 Front Glowing RGB Cooling Fans (spinning rotors!)
	var fan_mesh := _make_fan_rotor_mesh(0.86, 0.30, 6)
	var fan_ring_mesh := HighPolyMeshKit.make_torus(0.92, 0.09, 20, 8)
	var fan_mats: Array[Material] = [rgb1_mat, rgb2_mat, rgb3_mat]
	var fan_ys: Array[float] = [2.65, 4.65, 6.65]
	for fi in range(3):
		var fy := fan_ys[fi]
		_add_mesh(root, fan_ring_mesh, fan_mats[fi], Vector3(0.0, fy, 2.18), Vector3(90.0, 0.0, 0.0))
		var rotor := _add_mesh(root, fan_mesh, fan_blade_mat, Vector3(0.0, fy, 2.12))
		if animator != null:
			animator.add_fan(rotor, Vector3.FORWARD, 5.2 + float(fi) * 0.65)

	# Interior Motherboard + Glowing CPU Waterblock + Neon Liquid-Cooling Loop + Giant GPU!
	var mobo_mat := _mat(Color(0.08, 0.12, 0.16), 0.45, 0.45)
	_add_mesh(root, _box_mesh(Vector3(0.16, 4.8, 3.3)), mobo_mat, Vector3(-1.12, 4.75, -0.25))
	# CPU Waterblock with bright RGB halo
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.45, 0.95, 0.95), 0.08), trim_dark, Vector3(-0.82, 5.85, -0.55))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.36, 0.07, 16, 8), rgb1_mat, Vector3(-0.56, 5.85, -0.55), Vector3(0.0, 0.0, 90.0))
	# 4 Glowing DDR5 RAM sticks next to CPU
	for ri in range(4):
		_add_mesh(root, _box_mesh(Vector3(0.28, 1.35, 0.10)), fan_mats[ri % 3], Vector3(-0.88, 5.85, 0.30 + float(ri) * 0.22))
	# Neon Liquid-Cooling Tubes arcing from CPU block to top radiator
	_add_pipe_segment(root, Vector3(-0.62, 6.15, -0.35), Vector3(-0.20, 7.10, 0.35), 0.10, rgb2_mat, 8)
	_add_pipe_segment(root, Vector3(-0.20, 7.10, 0.35), Vector3(-0.35, 7.50, 1.15), 0.10, rgb2_mat, 8)
	_add_pipe_segment(root, Vector3(-0.62, 5.55, -0.35), Vector3(0.05, 6.55, 0.65), 0.10, rgb1_mat, 8)
	_add_pipe_segment(root, Vector3(0.05, 6.55, 0.65), Vector3(-0.15, 7.45, 1.35), 0.10, rgb1_mat, 8)
	# Glowing Horizontal Gaming GPU mounted mid-case!
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.65, 0.62, 3.15), 0.08), trim_dark, Vector3(-0.15, 3.65, -0.25))
	_add_mesh(root, _box_mesh(Vector3(0.12, 0.14, 3.05)), rgb3_mat, Vector3(0.68, 3.72, -0.25))
	_add_mesh(root, _box_mesh(Vector3(1.55, 0.06, 2.95)), gold_mat, Vector3(-0.15, 3.98, -0.25))

	# Translucent Tempered-Glass Left Side Panel (+X)
	_add_mesh(root, _box_mesh(Vector3(0.10, 5.95, 4.15)), glass_mat, Vector3(1.64, 4.75, 0.0))
	# Tempered glass thumbscrews
	for sy in [2.15, 7.35]:
		for sz in [-1.80, 1.80]:
			_add_mesh(root, _cyl_mesh(0.10, 0.10, 0.14, 8), gold_mat, Vector3(1.70, sy, sz), Vector3(0.0, 0.0, 90.0))

	return root


## HERO 2: Giant Retro Beige CRT or Curved Black Ultrawide Gaming Monitor with crisp Label3D Meme Screen!
static func _build_hero_meme_monitor(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	var is_crt := (variant_idx % 2 == 0)
	root.name = ("HeroCRTMonitor_%d" if is_crt else "HeroUltrawideMonitor_%d") % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var meme: Dictionary = MEME_SCREENS[variant_idx % MEME_SCREENS.size()]
	var screen_bg: Color = meme["bg"] as Color
	var screen_emit: Color = meme["emit"] as Color
	var screen_fg: Color = meme["fg"] as Color
	var screen_outline: Color = meme["outline"] as Color
	var screen_text: String = str(meme["text"])

	var screen_mat := _mat(screen_bg, 0.14, 0.04, screen_emit, 2.05)

	if is_crt:
		# Chunky Retro 90s Beige CRT Monitor (larger, higher-contrast screen!)
		_add_circuit_plinth(root, 5.6, 5.0, false, screen_emit)
		_add_box_collider(root, Vector3(5.2, 6.2, 4.6), Vector3(0.0, 3.2, -0.2))

		var beige_mat := _mat(Color(0.86, 0.82, 0.72), 0.58, 0.05)
		var beige_dark := _mat(Color(0.66, 0.62, 0.54), 0.68, 0.06)
		var bezel_inner := _mat(Color(0.08, 0.09, 0.11), 0.52, 0.15)
		var power_led := _mat(Color(0.20, 1.0, 0.35), 0.12, 0.0, Color(0.18, 1.0, 0.30), 3.0)

		# Swivel pedestal base
		_add_mesh(root, _cyl_mesh(1.65, 2.10, 0.58, 16), beige_dark, Vector3(0.0, 0.55, 0.0))
		_add_mesh(root, _cyl_mesh(0.90, 1.12, 0.68, 14), beige_dark, Vector3(0.0, 1.08, 0.0))
		# Thick front CRT bezel housing
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.25, 4.55, 2.05), 0.22), beige_mat, Vector3(0.0, 3.65, 0.55))
		# Deep tapered cathode-ray rear tube box
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.55, 3.15, 2.45), 0.24), beige_dark, Vector3(0.0, 3.65, -1.30))
		# Crisp dark inner bezel surround + glowing CRT glass screen
		_add_mesh(root, _box_mesh(Vector3(4.52, 3.56, 0.14)), bezel_inner, Vector3(0.0, 3.75, 1.54))
		_add_mesh(root, _box_mesh(Vector3(4.24, 3.30, 0.14)), screen_mat, Vector3(0.0, 3.75, 1.62))
		# Chunky power button + bright green LED + vent slots
		_add_mesh(root, _box_mesh(Vector3(0.46, 0.26, 0.18)), beige_dark, Vector3(1.88, 1.72, 1.58))
		_add_mesh(root, _sphere_mesh(0.11, 8, 6), power_led, Vector3(1.36, 1.72, 1.62))

		var lbl := Label3D.new()
		lbl.text = screen_text
		lbl.font_size = 52
		lbl.pixel_size = 0.0088
		lbl.modulate = screen_fg
		lbl.outline_modulate = screen_outline
		lbl.outline_size = 10
		lbl.shaded = false
		lbl.double_sided = false
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.position = Vector3(0.0, 3.75, 1.76)
		root.add_child(lbl)
	else:
		# Sleek Curved Black Ultrawide Gaming Monitor (bigger, sharper contrast!)
		_add_circuit_plinth(root, 7.4, 3.8, false, screen_emit)
		_add_box_collider(root, Vector3(7.2, 5.6, 2.4), Vector3(0.0, 2.9, 0.0))

		var matte_black := PropPBRMaterials.get_metal_mat(Color(0.09, 0.10, 0.13), 0.74, 0.58)
		var rgb_col: Color = RGB_PALETTE[(variant_idx + 1) % RGB_PALETTE.size()]
		var rgb_mat := _mat(rgb_col, 0.16, 0.1, rgb_col, 2.6)
		var power_led := _mat(Color(0.14, 0.96, 1.0), 0.12, 0.0, Color(0.14, 0.96, 1.0), 3.0)

		# Sleek Y-shaped gaming monitor stand
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(3.1, 0.28, 1.65), 0.06), matte_black, Vector3(0.0, 0.48, 0.18))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(0.60, 2.55, 0.48), 0.06), matte_black, Vector3(0.0, 1.72, -0.36), Vector3(-8.0, 0.0, 0.0))
		# Curved backing shell + RGB rear glow bar
		var bezel_mesh := _make_curved_panel_mesh(7.45, 3.55, 0.68, 10)
		var panel_mesh := _make_curved_panel_mesh(6.95, 3.12, 0.62, 10)
		_add_mesh(root, bezel_mesh, matte_black, Vector3(0.0, 3.65, -0.18))
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(6.1, 2.9, 0.38), 0.08), matte_black, Vector3(0.0, 3.65, -0.46))
		_add_mesh(root, _box_mesh(Vector3(4.8, 0.22, 0.14)), rgb_mat, Vector3(0.0, 3.65, -0.68))
		# Glowing curved screen panel + bottom power LED
		_add_mesh(root, panel_mesh, screen_mat, Vector3(0.0, 3.65, -0.05))
		_add_mesh(root, _sphere_mesh(0.09, 8, 6), power_led, Vector3(2.85, 1.98, 0.42))

		var lbl := Label3D.new()
		lbl.text = screen_text
		lbl.font_size = 54
		lbl.pixel_size = 0.0092
		lbl.modulate = screen_fg
		lbl.outline_modulate = screen_outline
		lbl.outline_size = 10
		lbl.shaded = false
		lbl.double_sided = false
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.position = Vector3(0.0, 3.65, 0.28)
		root.add_child(lbl)

	return root


## HERO 3: Giant Sculpted Mechanical RGB Keycap Cluster (WASD / ALT+F4 / ESC+CTRL) with rainbow underglow!
static func _build_hero_keycap_cluster(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroKeycapCluster_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var accent: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 6.2, 4.6, false, accent)
	_add_box_collider(root, Vector3(5.8, 3.2, 4.2), Vector3(0.0, 1.6, 0.0))

	var deck_mat := PropPBRMaterials.get_metal_mat(Color(0.14, 0.15, 0.19), 0.78, 0.54)
	var key_dark := _mat(Color(0.12, 0.13, 0.17), 0.44, 0.12)
	var key_accent := _mat(Color(0.22, 0.14, 0.28), 0.38, 0.16)
	var cap_mesh := _make_keycap_mesh(1.55, 1.55, 1.15, 0.70)

	# Sloped brushed-aluminum mechanical keyboard deck + rainbow RGB underglow ring
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.8, 0.75, 4.2), 0.12), deck_mat, Vector3(0.0, 0.72, 0.0), Vector3(6.0, 0.0, 0.0))
	_add_mesh(root, _box_mesh(Vector3(5.95, 0.16, 4.35)), _mat(accent, 0.14, 0.0, accent, 2.5), Vector3(0.0, 0.42, 0.0))

	# 4 sculpted giant keycaps in inverted-T (WASD) or 2x2 hotkeys
	var key_sets: Array = [
		[
			{"t": "W", "p": Vector3(0.0, 1.68, -0.82), "c": RGB_PALETTE[0]},
			{"t": "A", "p": Vector3(-1.72, 1.52, 0.92), "c": RGB_PALETTE[1]},
			{"t": "S", "p": Vector3(0.0, 1.52, 0.92), "c": RGB_PALETTE[2]},
			{"t": "D", "p": Vector3(1.72, 1.52, 0.92), "c": RGB_PALETTE[4]},
		],
		[
			{"t": "ESC", "p": Vector3(-1.72, 1.68, -0.82), "c": RGB_PALETTE[1]},
			{"t": "F4", "p": Vector3(1.72, 1.68, -0.82), "c": RGB_PALETTE[0]},
			{"t": "ALT", "p": Vector3(-1.72, 1.52, 0.92), "c": RGB_PALETTE[3]},
			{"t": "CTRL", "p": Vector3(1.72, 1.52, 0.92), "c": RGB_PALETTE[2]},
		],
		[
			{"t": "CTRL", "p": Vector3(-1.72, 1.68, -0.82), "c": RGB_PALETTE[0]},
			{"t": "Z", "p": Vector3(0.0, 1.68, -0.82), "c": RGB_PALETTE[2]},
			{"t": "DEL", "p": Vector3(1.72, 1.68, -0.82), "c": RGB_PALETTE[1]},
			{"t": "ENTER", "p": Vector3(0.0, 1.52, 0.92), "c": RGB_PALETTE[4]},
		],
	]
	var chosen: Array = key_sets[variant_idx % key_sets.size()] as Array
	for ki in range(chosen.size()):
		var kd: Dictionary = chosen[ki] as Dictionary
		var kp: Vector3 = kd["p"] as Vector3
		var kc: Color = kd["c"] as Color
		var glow_mat := _mat(kc, 0.15, 0.0, kc, 2.8)
		# RGB switch underglow base beneath keycap
		_add_mesh(root, _box_mesh(Vector3(1.42, 0.24, 1.42)), glow_mat, kp + Vector3(0.0, -0.58, 0.0), Vector3(6.0, 0.0, 0.0))
		# Tapered sculpted keycap
		_add_mesh(root, cap_mesh, key_accent if ki == 0 else key_dark, kp, Vector3(6.0, 0.0, 0.0))
		# Glowing keycap legend on top dish
		var lbl := Label3D.new()
		lbl.text = str(kd["t"])
		lbl.font_size = 76
		lbl.pixel_size = 0.0085
		lbl.modulate = kc.lightened(0.35)
		lbl.outline_modulate = Color(0.02, 0.02, 0.05)
		lbl.outline_size = 10
		lbl.shaded = false
		lbl.double_sided = false
		lbl.position = kp + Vector3(0.0, 0.62, 0.04)
		lbl.rotation_degrees = Vector3(-84.0, 0.0, 0.0)
		root.add_child(lbl)

	return root


## HERO 4: Towering Electrolytic Capacitor & Gold-Pinned DDR5 RGB RAM Stick Skyscraper!
static func _build_hero_capacitor_ram_tower(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	var is_cap := (variant_idx % 2 == 0)
	root.name = ("HeroCapacitorTower_%d" if is_cap else "HeroRAMSkyscraper_%d") % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var rgb_col: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	var rgb_col2: Color = RGB_PALETTE[(variant_idx + 2) % RGB_PALETTE.size()]
	var chrome_mat := PropPBRMaterials.get_metal_mat(Color(0.86, 0.90, 0.94), 0.92, 0.28)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.98, 0.80, 0.22), 0.92, 0.26)

	if is_cap:
		# Towering Electrolytic Capacitor with stamped top vents & polarity stripe!
		_add_circuit_plinth(root, 4.6, 4.6, true, rgb_col)
		_add_cyl_collider(root, 2.05, 9.6, Vector3(0.0, 4.8, 0.0))

		var blue_sleeve := PropPBRMaterials.get_metal_mat(Color(0.08, 0.30, 0.72), 0.72, 0.38)
		var dark_rubber := _mat(Color(0.10, 0.11, 0.13), 0.78, 0.08)
		# Twin thick chrome lead legs entering the PCB plinth
		_add_mesh(root, _cyl_mesh(0.26, 0.26, 1.4, 10), chrome_mat, Vector3(-0.78, 0.85, 0.0))
		_add_mesh(root, _cyl_mesh(0.26, 0.26, 1.4, 10), chrome_mat, Vector3(0.78, 0.85, 0.0))
		# Rubber bottom bung
		_add_mesh(root, _cyl_mesh(1.88, 1.88, 0.55, 20), dark_rubber, Vector3(0.0, 1.55, 0.0))
		# Main metallic cobalt-blue electrolytic cylinder
		_add_mesh(root, _cyl_mesh(1.96, 1.96, 7.4, 24), blue_sleeve, Vector3(0.0, 5.45, 0.0))
		# Silver polarity stripe along +Z face
		_add_mesh(root, _box_mesh(Vector3(0.62, 7.1, 0.18)), chrome_mat, Vector3(0.0, 5.45, 1.92))
		# Crimped neck groove & gleaming stamped aluminum top vent cap
		_add_mesh(root, HighPolyMeshKit.make_torus(1.96, 0.12, 22, 8), chrome_mat, Vector3(0.0, 9.15, 0.0))
		_add_mesh(root, _cyl_mesh(1.86, 1.92, 0.28, 24), chrome_mat, Vector3(0.0, 9.28, 0.0))
		# Stamped K-vent score grooves across the top aluminum cap
		_add_mesh(root, _box_mesh(Vector3(3.1, 0.06, 0.14)), dark_rubber, Vector3(0.0, 9.44, 0.0))
		_add_mesh(root, _box_mesh(Vector3(0.14, 0.06, 3.1)), dark_rubber, Vector3(0.0, 9.44, 0.0))
		# Glowing voltage rating ring
		_add_mesh(root, HighPolyMeshKit.make_torus(2.02, 0.07, 22, 8), _mat(rgb_col, 0.16, 0.0, rgb_col, 2.2), Vector3(0.0, 2.15, 0.0))
	else:
		# Towering Gold-Pinned DDR5 RGB RAM Stick Skyscraper!
		_add_circuit_plinth(root, 5.6, 2.4, false, rgb_col)
		_add_box_collider(root, Vector3(5.0, 11.2, 1.5), Vector3(0.0, 5.6, 0.0))

		var heatspreader_mat := PropPBRMaterials.get_metal_mat(Color(0.12, 0.13, 0.17), 0.84, 0.44)
		var pcb_dark := _mat(Color(0.06, 0.14, 0.10), 0.48, 0.25)
		var rgb_bar_a := _mat(rgb_col, 0.14, 0.0, rgb_col, 2.6)
		var rgb_bar_b := _mat(rgb_col2, 0.14, 0.0, rgb_col2, 2.6)

		# DIMM slot base collar
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.3, 0.85, 1.55), 0.08), pcb_dark, Vector3(0.0, 0.72, 0.0))
		# Gold edge-connector pins array along bottom
		for pi in range(11):
			var px := lerpf(-2.15, 2.15, float(pi) / 10.0)
			if absf(px - 0.25) < 0.24:
				continue  # Authentic DDR5 alignment notch!
			_add_mesh(root, _box_mesh(Vector3(0.24, 0.95, 1.18)), gold_mat, Vector3(px, 1.45, 0.0))
		# Main beveled black anodized aluminum heatspreader tower
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.95, 8.2, 1.15), 0.12), heatspreader_mat, Vector3(0.0, 5.95, 0.0))
		# Angled metallic cooling fins & glowing side chevrons
		for fy in [3.2, 4.8, 6.4, 8.0]:
			_add_mesh(root, _box_mesh(Vector3(4.65, 0.22, 1.32)), chrome_mat, Vector3(0.0, fy, 0.0))
		_add_mesh(root, _box_mesh(Vector3(3.8, 0.22, 1.24)), rgb_bar_b, Vector3(0.0, 5.6, 0.0))
		# Blazing top DDR5 RGB lightbar diffuser crown
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.05, 0.92, 1.24), 0.14), rgb_bar_a, Vector3(0.0, 10.45, 0.0))
		# Crisp "DDR5 9999MHz" label on front face
		var lbl := Label3D.new()
		lbl.text = "DDR5-9999\n64TB RGB"
		lbl.font_size = 54
		lbl.pixel_size = 0.0085
		lbl.modulate = Color(0.95, 0.98, 1.0)
		lbl.outline_modulate = Color(0.02, 0.04, 0.08)
		lbl.outline_size = 8
		lbl.shaded = false
		lbl.double_sided = false
		lbl.position = Vector3(0.0, 7.15, 0.68)
		root.add_child(lbl)

	return root


## HERO 5: Iconic Giant White Pixelated Mouse Cursor Arrow Monument (black outline, angled up!)
static func _build_hero_mouse_cursor(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroMouseCursor_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var accent: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 4.6, 3.8, false, accent)
	_add_box_collider(root, Vector3(4.2, 7.2, 1.5), Vector3(0.0, 3.8, 0.0))

	var outline_mat := _mat(Color(0.04, 0.05, 0.07), 0.35, 0.25)
	var white_mat := _mat(Color(0.98, 0.99, 1.0), 0.18, 0.05, Color(0.86, 0.94, 1.0), 0.55)
	var neon_mat := _mat(accent, 0.15, 0.0, accent, 2.3)

	# Sleek support stanchion clamping the cursor tail to the plinth
	_add_mesh(root, _cyl_mesh(0.24, 0.34, 1.15, 10), outline_mat, Vector3(1.02, 0.85, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_torus(0.42, 0.07, 16, 8), neon_mat, Vector3(1.02, 0.42, 0.0))

	# Outer matte-black iconic cursor outline + raised gleaming white inner cursor arrow
	var outline_mesh := _make_cursor_arrow_mesh(0.56, 0.22)
	var inner_mesh := _make_cursor_arrow_mesh(0.72, 0.0)
	_add_mesh(root, outline_mesh, outline_mat, Vector3(0.0, 0.55, 0.0), Vector3(-8.0, 0.0, 0.0))
	_add_mesh(root, inner_mesh, white_mat, Vector3(0.0, 0.55, 0.0), Vector3(-8.0, 0.0, 0.0))

	return root


## HERO 6: Giant Retro 3.5" Floppy Disk (royal-blue shell, silver shutter, lined SAVE_GAME.EXE label!)
static func _build_hero_floppy_disk(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroFloppyDisk_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var accent: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 5.4, 2.6, false, accent)
	_add_box_collider(root, Vector3(5.0, 5.6, 1.2), Vector3(0.0, 3.0, 0.0))

	var shell_cols: Array[Color] = [
		Color(0.07, 0.24, 0.78),  # Classic Royal Blue
		Color(0.11, 0.12, 0.16),  # Matte Jet Black
		Color(0.05, 0.46, 0.44),  # Retro Teal
	]
	var shell_mat := _mat(shell_cols[variant_idx % shell_cols.size()], 0.42, 0.14)
	var silver_mat := PropPBRMaterials.get_metal_mat(Color(0.88, 0.91, 0.95), 0.92, 0.26)
	var slot_dark := _mat(Color(0.05, 0.06, 0.08), 0.65, 0.20)
	var paper_mat := _mat(Color(0.96, 0.96, 0.93), 0.72, 0.02, Color(0.92, 0.94, 0.98), 0.18)
	var rule_blue := _mat(Color(0.16, 0.44, 0.88), 0.50, 0.05)

	# Main 3.5" square shell built with the unmistakable notched top-right corner!
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.85, 4.10, 0.58), 0.08), shell_mat, Vector3(0.0, 2.48, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.10, 0.82, 0.58), 0.08), shell_mat, Vector3(-0.37, 4.86, 0.0))
	# Angled chamfer fillet closing the top-right corner notch cleanly
	_add_mesh(root, _box_mesh(Vector3(0.92, 0.34, 0.54)), shell_mat, Vector3(1.94, 4.78, 0.0), Vector3(0.0, 0.0, -45.0))

	# Gleaming silver sliding metal shutter near top + dark read-window slot
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(2.65, 1.78, 0.68), 0.06), silver_mat, Vector3(0.22, 4.35, 0.0))
	_add_mesh(root, _box_mesh(Vector3(0.68, 1.24, 0.74)), slot_dark, Vector3(0.76, 4.38, 0.0))

	# Write-protect notch indicator (bottom-left) + HD corner mark (bottom-right)
	_add_mesh(root, _box_mesh(Vector3(0.32, 0.32, 0.64)), slot_dark, Vector3(-2.06, 0.82, 0.0))
	_add_mesh(root, _box_mesh(Vector3(0.32, 0.32, 0.64)), slot_dark, Vector3(2.06, 0.82, 0.0))

	# White lined paper label on lower front face (+Z) with ruled lines
	_add_mesh(root, _box_mesh(Vector3(3.68, 2.22, 0.08)), paper_mat, Vector3(0.0, 1.88, 0.31))
	for li in range(4):
		var ly := 1.15 + float(li) * 0.44
		_add_mesh(root, _box_mesh(Vector3(3.38, 0.05, 0.04)), rule_blue, Vector3(0.0, ly, 0.36))

	var floppy_texts: Array[String] = [
		"SAVE_GAME.EXE\n1.44 MB — LEG_DATA",
		"SISYPHUS_OS v3.1\nBOOT DISK 1 OF 99",
		"FREE_RAM_BACKUP\nDO NOT BEND!",
	]
	var lbl := Label3D.new()
	lbl.text = floppy_texts[variant_idx % floppy_texts.size()]
	lbl.font_size = 44
	lbl.pixel_size = 0.0082
	lbl.modulate = Color(0.06, 0.12, 0.28)
	lbl.outline_modulate = Color(0.96, 0.98, 1.0)
	lbl.outline_size = 4
	lbl.shaded = false
	lbl.double_sided = false
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.position = Vector3(0.0, 1.98, 0.42)
	root.add_child(lbl)

	return root


## HERO 7: Giant RGB Gaming Headset on Metallic Stand (curved padded headband, RGB earcups, boom mic!)
static func _build_hero_gaming_headset(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroGamingHeadset_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var c1: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	var c2: Color = RGB_PALETTE[(variant_idx + 2) % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 4.8, 4.0, true, c1)
	_add_box_collider(root, Vector3(4.8, 6.8, 2.8), Vector3(0.0, 3.6, 0.0))

	var stand_mat := PropPBRMaterials.get_metal_mat(Color(0.20, 0.23, 0.28), 0.86, 0.42)
	var shell_mat := PropPBRMaterials.get_metal_mat(Color(0.10, 0.11, 0.14), 0.72, 0.56)
	var pad_mat := _mat(Color(0.07, 0.07, 0.09), 0.85, 0.05)
	var rgb1_mat := _mat(c1, 0.14, 0.0, c1, 2.6)
	var rgb2_mat := _mat(c2, 0.14, 0.0, c2, 2.6)
	var mic_red := _mat(Color(1.0, 0.12, 0.18), 0.12, 0.0, Color(1.0, 0.08, 0.14), 3.0)

	# Sleek headset stand pedestal & vertical chrome-black pillar
	_add_mesh(root, _cyl_mesh(1.45, 1.72, 0.34, 16), stand_mat, Vector3(0.0, 0.52, 0.0))
	_add_mesh(root, _cyl_mesh(0.22, 0.26, 5.45, 12), stand_mat, Vector3(0.0, 3.35, -0.25))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(1.15, 0.24, 0.92), 0.06), stand_mat, Vector3(0.0, 6.08, -0.05))

	# Curved padded headband arch resting on the stand cradle
	var band_arch := HighPolyMeshKit.make_curved_arch(4.25, 2.25, 0.42, 0.78, 16)
	_add_mesh(root, band_arch, shell_mat, Vector3(0.0, 4.15, 0.0))
	var cushion_arch := HighPolyMeshKit.make_curved_arch(3.92, 2.02, 0.24, 0.66, 14)
	_add_mesh(root, cushion_arch, pad_mat, Vector3(0.0, 4.02, 0.0))

	# Twin oversized RGB gaming earcups (-X and +X)
	for sx: float in [-1.0, 1.0]:
		var ex := sx * 2.12
		# Metallic yoke forks connecting headband to earcup
		_add_mesh(root, _box_mesh(Vector3(0.24, 1.35, 0.28)), stand_mat, Vector3(ex * 0.97, 3.85, 0.0))
		# Outer rounded earcup housing (cylinder oriented along X axis)
		_add_mesh(root, _cyl_mesh(1.15, 1.28, 0.85, 20), shell_mat, Vector3(ex, 2.95, 0.0), Vector3(0.0, 0.0, sx * -90.0))
		# Plush inner memory-foam earpad facing inward
		_add_mesh(root, HighPolyMeshKit.make_torus(0.95, 0.34, 18, 10), pad_mat, Vector3(ex - sx * 0.46, 2.95, 0.0), Vector3(0.0, 0.0, 90.0))
		# Blazing outer concentric RGB LED ring + center emblem glow
		_add_mesh(root, HighPolyMeshKit.make_torus(0.86, 0.11, 20, 8), rgb1_mat, Vector3(ex + sx * 0.44, 2.95, 0.0), Vector3(0.0, 0.0, 90.0))
		_add_mesh(root, _cyl_mesh(0.28, 0.28, 0.12, 12), rgb2_mat, Vector3(ex + sx * 0.46, 2.95, 0.0), Vector3(0.0, 0.0, 90.0))

	# Articulated boom microphone curving from left earcup (-X) forward toward center
	var m0 := Vector3(-2.12, 2.25, 0.55)
	var m1 := Vector3(-1.45, 1.85, 1.65)
	var m2 := Vector3(-0.35, 1.92, 1.92)
	_add_pipe_segment(root, m0, m1, 0.09, shell_mat, 8)
	_add_pipe_segment(root, m1, m2, 0.08, shell_mat, 8)
	# Foam mic pop-filter capsule + glowing red LIVE mute LED tip
	_add_mesh(root, _cyl_mesh(0.20, 0.22, 0.56, 10), pad_mat, m2 + Vector3(0.18, 0.0, 0.02), Vector3(0.0, 0.0, 90.0))
	_add_mesh(root, _sphere_mesh(0.11, 8, 6), mic_red, m2 + Vector3(0.48, 0.0, 0.02))

	return root


## HERO 8: Giant Matte-Black Wi-Fi Gaming Router with LED Status Row & 4 Pulsing Antennas!
static func _build_hero_wifi_router(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int,
	animator: RGBHardwareAnimator
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroWiFiRouter_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var accent: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 6.2, 4.4, false, accent)
	_add_box_collider(root, Vector3(5.8, 6.2, 3.6), Vector3(0.0, 3.2, 0.0))

	var body_mat := PropPBRMaterials.get_metal_mat(Color(0.10, 0.11, 0.14), 0.76, 0.54)
	var trim_mat := PropPBRMaterials.get_metal_mat(Color(0.18, 0.20, 0.25), 0.82, 0.46)
	var cyan_led := _mat(Color(0.08, 0.96, 1.0), 0.12, 0.0, Color(0.08, 0.94, 1.0), 2.8)
	var green_led := _mat(Color(0.20, 1.0, 0.36), 0.12, 0.0, Color(0.18, 1.0, 0.34), 2.8)
	var amber_led := _mat(Color(1.0, 0.72, 0.10), 0.12, 0.0, Color(1.0, 0.68, 0.08), 2.6)
	var red_led := _mat(Color(1.0, 0.14, 0.22), 0.12, 0.0, Color(1.0, 0.10, 0.20), 2.8)

	# Rubber feet + sloped futuristic router body
	for fx in [-2.2, 2.2]:
		for fz in [-1.2, 1.2]:
			_add_mesh(root, _cyl_mesh(0.22, 0.26, 0.26, 8), trim_mat, Vector3(fx, 0.46, fz))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(5.6, 1.25, 3.25), 0.16), body_mat, Vector3(0.0, 1.22, 0.0))
	_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(4.9, 0.55, 2.55), 0.14), trim_mat, Vector3(0.0, 1.98, -0.18))
	# Top cooling vent fins
	for vx in [-1.6, -0.8, 0.0, 0.8, 1.6]:
		_add_mesh(root, _box_mesh(Vector3(0.16, 0.12, 1.95)), body_mat, Vector3(vx, 2.28, -0.18))
	# Glowing RGB front bezel strip
	_add_mesh(root, _box_mesh(Vector3(4.8, 0.12, 0.10)), cyan_led, Vector3(0.0, 1.62, 1.62))

	# Row of 6 glowing front status LEDs (PWR, NET, 2.4G, 5G, LAN, PING)
	var led_mats: Array[Material] = [green_led, green_led, cyan_led, cyan_led, amber_led, red_led]
	for li in range(6):
		var lx := lerpf(-1.95, 1.95, float(li) / 5.0)
		_add_mesh(root, _box_mesh(Vector3(0.32, 0.16, 0.12)), led_mats[li], Vector3(lx, 1.18, 1.64))

	var lbl := Label3D.new()
	lbl.text = "WI-FI 7 ROUTER // 9999ms"
	lbl.font_size = 38
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.86, 0.98, 1.0)
	lbl.outline_modulate = Color(0.02, 0.05, 0.10)
	lbl.outline_size = 6
	lbl.shaded = false
	lbl.double_sided = false
	lbl.position = Vector3(0.0, 0.82, 1.68)
	root.add_child(lbl)

	# 4 Tall Articulated Black Paddle Antennas with Pulsing Cyan Signal Rings!
	var ant_specs := [
		{"pos": Vector3(-2.45, 1.85, -1.35), "rot": Vector3(-8.0, 0.0, 20.0), "h": 4.4},
		{"pos": Vector3(-0.95, 1.95, -1.48), "rot": Vector3(-5.0, 0.0, 5.0), "h": 4.9},
		{"pos": Vector3(0.95, 1.95, -1.48), "rot": Vector3(-5.0, 0.0, -5.0), "h": 4.9},
		{"pos": Vector3(2.45, 1.85, -1.35), "rot": Vector3(-8.0, 0.0, -20.0), "h": 4.4},
	]
	var ring_small := HighPolyMeshKit.make_torus(0.55, 0.07, 16, 8)
	var ring_big := HighPolyMeshKit.make_torus(0.92, 0.07, 18, 8)
	for ai in range(ant_specs.size()):
		var spec: Dictionary = ant_specs[ai]
		var ant_pivot := Node3D.new()
		ant_pivot.position = spec["pos"] as Vector3
		ant_pivot.rotation_degrees = spec["rot"] as Vector3
		root.add_child(ant_pivot)
		var ah := float(spec["h"])
		# Swivel hinge joint + tapered black paddle blade
		_add_mesh(ant_pivot, _cyl_mesh(0.24, 0.24, 0.45, 10), trim_mat, Vector3(0.0, 0.15, 0.0))
		_add_mesh(ant_pivot, HighPolyMeshKit.make_beveled_box(Vector3(0.32, ah, 0.56), 0.06), body_mat, Vector3(0.0, ah * 0.5 + 0.25, 0.0))
		_add_mesh(ant_pivot, _sphere_mesh(0.18, 10, 8), cyan_led, Vector3(0.0, ah + 0.30, 0.0))
		# Twin pulsing cyan Wi-Fi signal rings around the upper antenna tip!
		var r1 := _add_mesh(ant_pivot, ring_small, cyan_led, Vector3(0.0, ah - 0.15, 0.0))
		var r2 := _add_mesh(ant_pivot, ring_big, cyan_led, Vector3(0.0, ah + 0.22, 0.0))
		if animator != null:
			animator.add_pulse_arc(r1, float(ai) * 0.7, Vector3.ONE, 0.12)
			animator.add_pulse_arc(r2, float(ai) * 0.7 + 1.1, Vector3.ONE, 0.14)

	return root


## HERO 9: Giant USB-A Plug Monument (silver head with twin square holes, rubber boot, neon braided cable!)
static func _build_hero_usb_plug(
	parent: Node3D,
	pos: Vector3,
	yaw_deg: float,
	scale_mult: float,
	variant_idx: int
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeroUSBPlug_%d" % variant_idx
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	root.scale = Vector3.ONE * maxf(0.2, scale_mult)
	parent.add_child(root)

	var accent: Color = RGB_PALETTE[variant_idx % RGB_PALETTE.size()]
	_add_circuit_plinth(root, 4.6, 4.8, false, accent)
	_add_box_collider(root, Vector3(3.6, 7.6, 3.6), Vector3(0.0, 4.0, 0.0))

	var silver_mat := PropPBRMaterials.get_metal_mat(Color(0.88, 0.91, 0.95), 0.94, 0.22)
	var rubber_mat := _mat(Color(0.11, 0.12, 0.15), 0.74, 0.12)
	var hole_dark := _mat(Color(0.03, 0.04, 0.06), 0.80, 0.15)
	var usb3_blue := _mat(Color(0.06, 0.42, 0.98), 0.28, 0.10, Color(0.06, 0.38, 0.95), 0.85)
	var cable_mat := _mat(accent, 0.22, 0.15, accent, 2.0)

	# Plug body tilted slightly forward (10 deg) rising cleanly from the PCB
	var plug := Node3D.new()
	plug.position = Vector3(0.0, 1.45, 0.35)
	plug.rotation_degrees = Vector3(10.0, 0.0, 0.0)
	root.add_child(plug)

	# Molded stepped strain-relief rubber boot (bottom)
	for ri in range(4):
		var ry := -0.15 + float(ri) * 0.30
		var rw := 0.95 + float(ri) * 0.24
		var rd := 0.72 + float(ri) * 0.12
		_add_mesh(plug, HighPolyMeshKit.make_beveled_box(Vector3(rw, 0.22, rd), 0.05), rubber_mat, Vector3(0.0, ry, 0.0))

	# Chunky molded dark-rubber USB grip housing
	_add_mesh(plug, HighPolyMeshKit.make_beveled_box(Vector3(2.55, 2.35, 1.28), 0.14), rubber_mat, Vector3(0.0, 2.05, 0.0))
	# Glowing neon collar band around grip
	_add_mesh(plug, _box_mesh(Vector3(2.62, 0.18, 1.34)), cable_mat, Vector3(0.0, 2.95, 0.0))

	# Gleaming silver metallic USB-A plug head crowning the top
	_add_mesh(plug, HighPolyMeshKit.make_beveled_box(Vector3(2.10, 2.45, 0.92), 0.08), silver_mat, Vector3(0.0, 4.42, 0.0))
	# THE TWO UNMISTAKABLE RECTANGULAR USB-A SQUARE HOLES (front +Z and back -Z faces!)
	for hx in [-0.48, 0.48]:
		_add_mesh(plug, _box_mesh(Vector3(0.46, 0.44, 0.98)), hole_dark, Vector3(hx, 4.78, 0.0))
	# Vivid blue USB 3.0 internal contact tongue inside the open top mouth
	_add_mesh(plug, _box_mesh(Vector3(1.82, 0.36, 0.66)), hole_dark, Vector3(0.0, 5.56, 0.0))
	_add_mesh(plug, _box_mesh(Vector3(1.68, 0.42, 0.26)), usb3_blue, Vector3(0.0, 5.58, -0.14))

	var lbl := Label3D.new()
	lbl.text = "USB 3.0\nPLUG-IN"
	lbl.font_size = 50
	lbl.pixel_size = 0.0085
	lbl.modulate = accent.lightened(0.35)
	lbl.outline_modulate = Color(0.02, 0.02, 0.05)
	lbl.outline_size = 8
	lbl.shaded = false
	lbl.double_sided = false
	lbl.position = Vector3(0.0, 2.00, 0.72)
	plug.add_child(lbl)

	# Thick glowing neon braided cable arching out the bottom into a PCB socket on the plinth!
	var c0 := Vector3(0.0, 1.35, 0.25)
	var c1 := Vector3(0.0, 0.92, -0.85)
	var c2 := Vector3(0.0, 1.18, -1.65)
	var c3 := Vector3(0.0, 0.25, -1.92)
	_add_pipe_segment(root, c0, c1, 0.28, cable_mat, 10)
	_add_pipe_segment(root, c1, c2, 0.28, cable_mat, 10)
	_add_pipe_segment(root, c2, c3, 0.28, cable_mat, 10)
	_add_mesh(root, _cyl_mesh(0.46, 0.52, 0.32, 12), silver_mat, Vector3(0.0, 0.38, -1.92))

	return root


# ==============================================================================
# 1. PUBLIC API: POPULATE ENTIRE INTERNET MOUNTAIN WORLD (~2,200+ OBJECTS)
# ==============================================================================

static func populate_internet_world(
	parent: Node3D,
	eval_y_fn: Callable,
	path_dist_fn: Callable,
	bounds_min: Vector2,
	bounds_max: Vector2,
	cfg: Dictionary = {}
) -> Node3D:
	var root := Node3D.new()
	root.name = "InternetMotherboardWorld"
	if parent != null:
		parent.add_child(root)

	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.get("seed", 40412))

	var chasm_checker: Callable = cfg.get("chasm_checker", Callable())
	var has_chasm_checker := chasm_checker.is_valid()
	var min_clearance := maxf(4.8, float(cfg.get("min_clearance", 5.2)))
	var hero_clearance := maxf(min_clearance + 2.4, float(cfg.get("hero_clearance", 7.8)))
	var floor_y := -9999.0
	if cfg.has("mist_y"):
		floor_y = float(cfg["mist_y"]) + 2.5
	elif cfg.has("min_y"):
		floor_y = float(cfg["min_y"])

	# Strictly front-facing focus (z <= 22.0)
	var min_x := minf(bounds_min.x, bounds_max.x)
	var max_x := maxf(bounds_min.x, bounds_max.x)
	var min_z := minf(bounds_min.y, bounds_max.y)
	var raw_max_z := maxf(bounds_min.y, bounds_max.y)
	var front_max_z := float(cfg.get("front_max_z", 22.0))
	var max_z := minf(raw_max_z, front_max_z)
	if max_z <= min_z + 12.0:
		max_z = raw_max_z

	var half_x := (max_x - min_x) * 0.5
	var near_max_d := float(cfg.get("near_max_dist", 56.0))
	var mid_max_d := float(cfg.get("mid_max_dist", 118.0))
	var far_max_d := float(cfg.get("far_max_dist", 235.0))
	var eff_far_min_d := minf(mid_max_d, maxf(near_max_d + 18.0, half_x * 0.66))

	# Target counts (~2,500+ grounded recognizable PC/Internet objects across 3 LOD Tiers!)
	var hero_target := clampi(int(cfg.get("hero_count", 88)), 72, 112)
	var t2_chip_target := clampi(int(cfg.get("mid_chip_count", 320)), 200, 440)
	var t2_pylon_target := clampi(int(cfg.get("mid_pylon_count", 240)), 160, 340)
	var t2_server_target := clampi(int(cfg.get("mid_server_count", 180)), 120, 260)
	var t2_cap_target := clampi(int(cfg.get("mid_capacitor_count", 280)), 180, 380)
	var t2_keycap_target := clampi(int(cfg.get("mid_keycap_count", 220)), 140, 320)
	var t2_monitor_target := clampi(int(cfg.get("mid_monitor_count", 140)), 100, 220)

	var t3_tower_target := clampi(int(cfg.get("far_tower_count", 260)), 160, 360)
	var t3_cap_target := clampi(int(cfg.get("far_capacitor_count", 420)), 280, 560)
	var t3_heatsink_target := clampi(int(cfg.get("far_heatsink_count", 340)), 220, 480)
	var max_hero_slope := float(cfg.get("max_hero_slope", 1.75))

	# ==================================================================
	# TIER 1 — BESPOKE MULTI-PART HERO HARDWARE MONUMENTS (88+, 9 TYPES!)
	# ==================================================================
	var hero_root := Node3D.new()
	hero_root.name = "Tier1_HeroHardware"
	root.add_child(hero_root)

	var hero_animator := RGBHardwareAnimator.new()
	hero_animator.name = "Tier1_RGBAnimator"
	hero_root.add_child(hero_animator)

	var placed_heroes: Array[Vector2] = []
	var z_bands := 10
	var per_band := int(ceil(float(hero_target) / float(z_bands)))

	for band in range(z_bands):
		var za := lerpf(min_z + 12.0, max_z - 6.0, float(band) / float(z_bands))
		var zb := lerpf(min_z + 12.0, max_z - 6.0, float(band + 1) / float(z_bands))
		var made_in_band := 0
		for _try in range(per_band * 36):
			if made_in_band >= per_band or placed_heroes.size() >= hero_target:
				break
			var hx := rng.randf_range(min_x + 10.0, max_x - 10.0)
			var hz := rng.randf_range(za, zb)
			if has_chasm_checker and _is_in_chasm(chasm_checker, hx, hz, 5.0):
				continue
			var pd := float(path_dist_fn.call(hx, hz))
			if pd < hero_clearance or pd > near_max_d:
				continue
			var hy := float(eval_y_fn.call(hx, hz))
			if is_nan(hy) or is_inf(hy) or hy <= floor_y:
				continue
			if _eval_slope(eval_y_fn, hx, hz, hy) > max_hero_slope:
				continue
			var hp := Vector2(hx, hz)
			var too_close := false
			for prev in placed_heroes:
				if prev.distance_squared_to(hp) < 49.0:  # >= 7.0m spacing
					too_close = true
					break
			if too_close:
				continue
			placed_heroes.append(hp)
			var idx := placed_heroes.size() - 1
			var yaw := rad_to_deg(atan2(-hx, 18.0)) + rng.randf_range(-34.0, 34.0)
			var sc := rng.randf_range(0.88, 1.24)
			var hpos := Vector3(hx, hy, hz)
			match idx % 9:
				0:
					_build_hero_gaming_pc(hero_root, hpos, yaw, sc, idx, hero_animator)
				1:
					_build_hero_meme_monitor(hero_root, hpos, yaw, sc, idx)
				2:
					_build_hero_keycap_cluster(hero_root, hpos, yaw, sc, idx)
				3:
					_build_hero_capacitor_ram_tower(hero_root, hpos, yaw, sc, idx)
				4:
					_build_hero_mouse_cursor(hero_root, hpos, yaw, sc, idx)
				5:
					_build_hero_floppy_disk(hero_root, hpos, yaw, sc, idx)
				6:
					_build_hero_gaming_headset(hero_root, hpos, yaw, sc, idx)
				7:
					_build_hero_wifi_router(hero_root, hpos, yaw, sc, idx, hero_animator)
				_:
					_build_hero_usb_plug(hero_root, hpos, yaw, sc, idx)
			made_in_band += 1

	# Fill pass if any band was tight
	var fill_tries := 0
	while placed_heroes.size() < hero_target and fill_tries < hero_target * 32:
		fill_tries += 1
		var hx := rng.randf_range(min_x + 8.0, max_x - 8.0)
		var hz := rng.randf_range(min_z + 10.0, max_z - 5.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, hx, hz, 5.0):
			continue
		var pd := float(path_dist_fn.call(hx, hz))
		if pd < hero_clearance or pd > near_max_d + 18.0:
			continue
		var hy := float(eval_y_fn.call(hx, hz))
		if is_nan(hy) or is_inf(hy) or hy <= floor_y:
			continue
		if _eval_slope(eval_y_fn, hx, hz, hy) > max_hero_slope + 0.35:
			continue
		var hp := Vector2(hx, hz)
		var too_close := false
		for prev in placed_heroes:
			if prev.distance_squared_to(hp) < 42.25:  # >= 6.5m spacing
				too_close = true
				break
		if too_close:
			continue
		placed_heroes.append(hp)
		var idx := placed_heroes.size() - 1
		var yaw := rad_to_deg(atan2(-hx, 18.0)) + rng.randf_range(-40.0, 40.0)
		var sc := rng.randf_range(0.86, 1.20)
		var hpos := Vector3(hx, hy, hz)
		match idx % 9:
			0:
				_build_hero_gaming_pc(hero_root, hpos, yaw, sc, idx, hero_animator)
			1:
				_build_hero_meme_monitor(hero_root, hpos, yaw, sc, idx)
			2:
				_build_hero_keycap_cluster(hero_root, hpos, yaw, sc, idx)
			3:
				_build_hero_capacitor_ram_tower(hero_root, hpos, yaw, sc, idx)
			4:
				_build_hero_mouse_cursor(hero_root, hpos, yaw, sc, idx)
			5:
				_build_hero_floppy_disk(hero_root, hpos, yaw, sc, idx)
			6:
				_build_hero_gaming_headset(hero_root, hpos, yaw, sc, idx)
			7:
				_build_hero_wifi_router(hero_root, hpos, yaw, sc, idx, hero_animator)
			_:
				_build_hero_usb_plug(hero_root, hpos, yaw, sc, idx)

	# ==================================================================
	# TIER 2 — MID-RANGE BATCHED MULTIMESH HARDWARE FORESTS (5.5m..118m)
	# ==================================================================
	var t2_chip_body_xforms: Array[Transform3D] = []
	var t2_chip_lid_xforms: Array[Transform3D] = []
	var t2_chip_pin_xforms: Array[Transform3D] = []
	var t2_pylon_base_xforms: Array[Transform3D] = []
	var t2_pylon_core_xforms: Array[Transform3D] = []
	var t2_pylon_cols: Array[Color] = []
	var t2_srv_plinth_xforms: Array[Transform3D] = []
	var t2_srv_body_xforms: Array[Transform3D] = []
	var t2_srv_led_xforms: Array[Transform3D] = []
	var t2_srv_led_cols: Array[Color] = []
	var t2_cap_body_xforms: Array[Transform3D] = []
	var t2_cap_body_cols: Array[Color] = []
	var t2_cap_trim_xforms: Array[Transform3D] = []
	var t2_keycap_base_xforms: Array[Transform3D] = []
	var t2_keycap_xforms: Array[Transform3D] = []
	var t2_keycap_cols: Array[Color] = []
	var t2_mon_xforms: Array[Transform3D] = []
	var t2_mon_cols: Array[Color] = []

	# 2A. Detailed CPUs: Black Ceramic Package + Raised Silver IHS Lid + 16 Gold Gull-Wing Pins (~320)
	var tries := 0
	while t2_chip_body_xforms.size() < t2_chip_target and tries < t2_chip_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 4.0, max_x - 4.0)
		var z := rng.randf_range(min_z + 4.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < min_clearance + 0.4 or pd > mid_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var yaw := float(rng.randi_range(0, 3)) * (PI * 0.5) + rng.randf_range(-0.12, 0.12)
		var w := rng.randf_range(1.8, 3.8)
		var h := rng.randf_range(0.75, 1.45)
		var d := rng.randf_range(1.8, 3.8)
		var rot_b := Basis.from_euler(Vector3(0.0, yaw, 0.0))
		t2_chip_body_xforms.append(Transform3D(rot_b.scaled(Vector3(w, h, d)), Vector3(x, y + h * 0.5 - 0.12, z)))
		t2_chip_lid_xforms.append(Transform3D(rot_b.scaled(Vector3(w * 0.72, h * 0.34, d * 0.72)), Vector3(x, y + h * 1.05 - 0.10, z)))
		t2_chip_pin_xforms.append(Transform3D(rot_b.scaled(Vector3(w, h, d)), Vector3(x, y + h * 0.42 - 0.10, z)))

	# 2B. Glowing Cyber Wi-Fi Signal Beacons (antenna mast + 3 stacked glowing rings, ~240)
	tries = 0
	while t2_pylon_core_xforms.size() < t2_pylon_target and tries < t2_pylon_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 4.0, max_x - 4.0)
		var z := rng.randf_range(min_z + 4.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < min_clearance + 0.6 or pd > mid_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var r_s := rng.randf_range(0.65, 1.35)
		var h_s := rng.randf_range(1.05, 2.35)
		var rot_b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0))
		t2_pylon_base_xforms.append(Transform3D(rot_b.scaled(Vector3(r_s * 1.55, 1.3, r_s * 1.55)), Vector3(x, y + 0.25, z)))
		# Signal beacon height is 3.8 (half = 1.9)
		t2_pylon_core_xforms.append(Transform3D(rot_b.scaled(Vector3(r_s, h_s, r_s)), Vector3(x, y + 1.9 * h_s - 0.15, z)))
		t2_pylon_cols.append(RGB_PALETTE[rng.randi() % 3] as Color)

	# 2C. Blade-Server Racks with Recessed Cabinet Frame, Horizontal 1U LED Strips & 8.5m Plinths (~180)
	tries = 0
	while t2_srv_body_xforms.size() < t2_server_target and tries < t2_server_target * 20:
		tries += 1
		var x := rng.randf_range(min_x + 6.0, max_x - 6.0)
		var z := rng.randf_range(min_z + 6.0, max_z - 3.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < hero_clearance + 2.5 or pd > mid_max_d + 6.0:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		if _eval_slope(eval_y_fn, x, z, y) > max_hero_slope + 0.45:
			continue
		var yaw := rad_to_deg(atan2(-x, 22.0)) + rng.randf_range(-25.0, 25.0)
		var rot_b := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw), 0.0))
		var bw := rng.randf_range(2.8, 4.6)
		var bd := rng.randf_range(2.5, 4.0)
		var bh := rng.randf_range(6.4, 13.5)
		t2_srv_plinth_xforms.append(Transform3D(rot_b.scaled(Vector3(bw * 1.06, 8.8, bd * 1.06)), Vector3(x, y - 4.1, z)))
		t2_srv_body_xforms.append(Transform3D(rot_b.scaled(Vector3(bw, bh, bd)), Vector3(x, y + bh * 0.5, z)))
		var front_dir := rot_b.z.normalized()
		t2_srv_led_xforms.append(Transform3D(rot_b.scaled(Vector3(bw * 0.82, bh * 0.88, 0.22)), Vector3(x, y + bh * 0.50, z) + front_dir * (bd * 0.42)))
		var srv_led_palette: Array[Color] = [
			Color(0.08, 0.94, 1.0),  # Cyan rack LEDs
			Color(0.20, 1.0, 0.42),  # Emerald rack LEDs
			Color(1.0, 0.72, 0.14),  # Amber rack LEDs
			Color(1.0, 0.20, 0.78),  # Magenta rack LEDs
		]
		t2_srv_led_cols.append(srv_led_palette[rng.randi() % srv_led_palette.size()] as Color)

	# 2D. Electrolytic Capacitors with Silver Vent Cap, Polarity Stripe & Twin Leads (~280)
	var cap_palette: Array[Color] = [
		Color(0.08, 0.34, 0.82),
		Color(0.06, 0.52, 0.44),
		Color(0.16, 0.18, 0.24),
		Color(0.46, 0.14, 0.68),
	]
	tries = 0
	while t2_cap_body_xforms.size() < t2_cap_target and tries < t2_cap_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 4.0, max_x - 4.0)
		var z := rng.randf_range(min_z + 4.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < min_clearance + 0.5 or pd > mid_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var r_s := rng.randf_range(0.68, 1.55)
		var h_s := rng.randf_range(0.88, 2.35)
		var yaw := rad_to_deg(atan2(-x, 20.0)) + rng.randf_range(-45.0, 45.0)
		var rot_b := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw), 0.0))
		# Unit cap cylinder height = 2.6 (half = 1.3)
		var cap_xf := Transform3D(rot_b.scaled(Vector3(r_s, h_s, r_s)), Vector3(x, y + 1.3 * h_s - 0.18, z))
		t2_cap_body_xforms.append(cap_xf)
		t2_cap_body_cols.append(cap_palette[rng.randi() % cap_palette.size()] as Color)
		t2_cap_trim_xforms.append(cap_xf)

	# 2E. Scattered Sculpted RGB Keycaps on Mechanical Switch Bases (~220)
	tries = 0
	while t2_keycap_xforms.size() < t2_keycap_target and tries < t2_keycap_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 4.0, max_x - 4.0)
		var z := rng.randf_range(min_z + 4.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < min_clearance + 0.2 or pd > mid_max_d * 0.88:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var s_uni := rng.randf_range(0.85, 1.85)
		var rot_b := Basis.from_euler(Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.0, TAU), rng.randf_range(-0.08, 0.08)))
		t2_keycap_base_xforms.append(Transform3D(rot_b.scaled(Vector3(1.48 * s_uni, 0.55 * s_uni, 1.48 * s_uni)), Vector3(x, y + 0.12 * s_uni - 0.15, z)))
		t2_keycap_xforms.append(Transform3D(rot_b.scaled(Vector3.ONE * s_uni), Vector3(x, y + 0.68 * s_uni - 0.15, z)))
		t2_keycap_cols.append(RGB_PALETTE[rng.randi() % RGB_PALETTE.size()] as Color)

	# 2F. Grounded Tier-2 Desktop Monitors (stand + dark bezel + glowing cyan/blue/magenta screen, ~140)
	var mon_screen_palette: Array[Color] = [
		Color(0.08, 0.88, 1.0),  # Electric Cyan
		Color(0.08, 0.44, 0.98), # BSOD Blue
		Color(1.0, 0.18, 0.78),  # Neon Magenta
		Color(0.22, 0.98, 0.46), # Terminal Green
	]
	tries = 0
	while t2_mon_xforms.size() < t2_monitor_target and tries < t2_monitor_target * 20:
		tries += 1
		var x := rng.randf_range(min_x + 5.0, max_x - 5.0)
		var z := rng.randf_range(min_z + 5.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		if pd < min_clearance + 1.2 or pd > mid_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		if _eval_slope(eval_y_fn, x, z, y) > max_hero_slope + 0.25:
			continue
		var yaw := rad_to_deg(atan2(-x, 20.0)) + rng.randf_range(-38.0, 38.0)
		var s_uni := rng.randf_range(0.85, 1.48)
		var rot_b := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw), 0.0))
		t2_mon_xforms.append(Transform3D(rot_b.scaled(Vector3.ONE * s_uni), Vector3(x, y - 0.14, z)))
		t2_mon_cols.append(mon_screen_palette[rng.randi() % mon_screen_palette.size()] as Color)

	# Build Tier-2 MultiMeshInstance3D nodes
	var unit_box := _box_mesh(Vector3.ONE)
	var chip_mesh := HighPolyMeshKit.make_beveled_box(Vector3.ONE, 0.10)
	var chip_mat := _mat(Color(0.08, 0.09, 0.12), 0.36, 0.32)
	var silver_ihs_mat := PropPBRMaterials.get_metal_mat(Color(0.84, 0.88, 0.93), 0.92, 0.26)
	var gold_pin_mat := PropPBRMaterials.get_metal_mat(Color(0.98, 0.80, 0.22), 0.92, 0.26)
	var pylon_base_mat := PropPBRMaterials.get_metal_mat(Color(0.14, 0.17, 0.22), 0.78, 0.56)
	var pylon_core_mat := _mat(Color.WHITE, 0.14, 0.08, Color(0.75, 0.92, 1.0), 1.85, 0.96, false, true)
	var srv_plinth_mat := PropPBRMaterials.get_metal_mat(Color(0.12, 0.16, 0.20), 0.72, 0.70)
	var srv_body_mat := PropPBRMaterials.get_metal_mat(Color(0.13, 0.15, 0.20), 0.80, 0.48)
	var srv_led_mat := _mat(Color.WHITE, 0.14, 0.0, Color(0.88, 0.96, 1.0), 2.15, 1.0, false, true)
	var cap_body_mat := _mat(Color.WHITE, 0.34, 0.68, Color(0, 0, 0, 0), 0.0, 1.0, false, true)
	var cap_top_mat := PropPBRMaterials.get_metal_mat(Color(0.88, 0.92, 0.96), 0.94, 0.24)
	var keycap_base_mat := PropPBRMaterials.get_metal_mat(Color(0.12, 0.13, 0.17), 0.74, 0.50)
	var keycap_vc_mat := _mat(Color.WHITE, 0.34, 0.16, Color(0.45, 0.65, 0.95), 0.55, 1.0, false, true)
	var mon_frame_mat := PropPBRMaterials.get_metal_mat(Color(0.11, 0.12, 0.16), 0.76, 0.52)
	var mon_screen_mat := _mat(Color.WHITE, 0.14, 0.05, Color(0.82, 0.94, 1.0), 1.85, 1.0, false, true)

	_make_multimesh_node(root, "MM_T2_MicrochipBodies", chip_mesh, chip_mat, t2_chip_body_xforms)
	_make_multimesh_node(root, "MM_T2_MicrochipLids", chip_mesh, silver_ihs_mat, t2_chip_lid_xforms)
	_make_multimesh_node(root, "MM_T2_MicrochipPins", _make_cpu_pins_mesh(), gold_pin_mat, t2_chip_pin_xforms)
	_make_multimesh_node(root, "MM_T2_DataPylonBases", chip_mesh, pylon_base_mat, t2_pylon_base_xforms)
	_make_colored_multimesh_node(root, "MM_T2_DataPylonCores", _make_signal_beacon_mesh(), pylon_core_mat, t2_pylon_core_xforms, t2_pylon_cols)
	_make_multimesh_node(root, "MM_T2_ServerPlinths", unit_box, srv_plinth_mat, t2_srv_plinth_xforms)
	_make_multimesh_node(root, "MM_T2_ServerBodies", _make_server_cabinet_mesh(), srv_body_mat, t2_srv_body_xforms)
	_make_colored_multimesh_node(root, "MM_T2_ServerBlades", _make_server_blades_mesh(), srv_led_mat, t2_srv_led_xforms, t2_srv_led_cols)
	_make_colored_multimesh_node(root, "MM_T2_MiniCapBodies", _cyl_mesh(0.68, 0.68, 2.6, 12), cap_body_mat, t2_cap_body_xforms, t2_cap_body_cols)
	_make_multimesh_node(root, "MM_T2_MiniCapTrims", _make_capacitor_trim_mesh(), cap_top_mat, t2_cap_trim_xforms)
	_make_multimesh_node(root, "MM_T2_MiniKeycapBases", chip_mesh, keycap_base_mat, t2_keycap_base_xforms)
	_make_colored_multimesh_node(root, "MM_T2_MiniKeycaps", _make_keycap_mesh(1.35, 1.35, 0.95, 0.72), keycap_vc_mat, t2_keycap_xforms, t2_keycap_cols)
	_make_multimesh_node(root, "MM_T2_Monitors", _make_t2_monitor_frame_mesh(), mon_frame_mat, t2_mon_xforms)
	_make_colored_multimesh_node(root, "MM_T2_MonitorScreens", _make_t2_monitor_screen_mesh(), mon_screen_mat, t2_mon_xforms, t2_mon_cols)

	# ==================================================================
	# BATCHED JOLT-SAFE NEAR-CORRIDOR COLLIDERS (ZERO SCALE WARNINGS!)
	# ==================================================================
	var near_col_body := StaticBody3D.new()
	near_col_body.name = "NearInternetColliders"
	root.add_child(near_col_body)

	# Near microchips -> exact BoxShape3D with orthonormalized basis
	for xf in t2_chip_body_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 58.0:
			var sv := xf.basis.get_scale()
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(0.4, absf(sv.x)), maxf(0.4, absf(sv.y)), maxf(0.4, absf(sv.z)))
			var c := CollisionShape3D.new()
			c.shape = box
			c.transform = Transform3D(xf.basis.orthonormalized(), xf.origin)
			near_col_body.add_child(c)

	# Near server racks -> exact BoxShape3D with orthonormalized basis
	for xf in t2_srv_body_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 68.0:
			var sv := xf.basis.get_scale()
			var box := BoxShape3D.new()
			box.size = Vector3(maxf(0.5, absf(sv.x)), maxf(0.5, absf(sv.y)), maxf(0.5, absf(sv.z)))
			var c := CollisionShape3D.new()
			c.shape = box
			c.transform = Transform3D(xf.basis.orthonormalized(), xf.origin)
			near_col_body.add_child(c)

	# Near desktop monitors -> exact BoxShape3D with orthonormalized basis
	for xf in t2_mon_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 58.0:
			var sv := xf.basis.get_scale()
			var s_uni := maxf(0.4, absf(sv.x))
			var box := BoxShape3D.new()
			box.size = Vector3(3.4 * s_uni, 3.1 * s_uni, 0.95 * s_uni)
			var c := CollisionShape3D.new()
			c.shape = box
			var ortho := xf.basis.orthonormalized()
			c.transform = Transform3D(ortho, xf.origin + Vector3(0.0, 1.65 * s_uni, 0.0))
			near_col_body.add_child(c)

	# Near mini capacitors -> shared CylinderShape3D with UNIFORM scale + orthonormalized basis
	var shared_cap_cyl := CylinderShape3D.new()
	shared_cap_cyl.radius = 0.68
	shared_cap_cyl.height = 2.6
	for xf in t2_cap_body_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 56.0:
			var sv := xf.basis.get_scale()
			var s_uni := maxf(0.3, (absf(sv.x) + absf(sv.y) + absf(sv.z)) / 3.0)
			var c := CollisionShape3D.new()
			c.shape = shared_cap_cyl
			c.transform = Transform3D(xf.basis.orthonormalized().scaled(Vector3.ONE * s_uni), xf.origin)
			near_col_body.add_child(c)

	# Near signal beacons -> shared CylinderShape3D with UNIFORM scale + orthonormalized basis
	var shared_pylon_cyl := CylinderShape3D.new()
	shared_pylon_cyl.radius = 0.42
	shared_pylon_cyl.height = 3.8
	for xf in t2_pylon_core_xforms:
		if float(path_dist_fn.call(xf.origin.x, xf.origin.z)) < 54.0:
			var sv := xf.basis.get_scale()
			var s_uni := maxf(0.3, (absf(sv.x) + absf(sv.y) + absf(sv.z)) / 3.0)
			var c := CollisionShape3D.new()
			c.shape = shared_pylon_cyl
			c.transform = Transform3D(xf.basis.orthonormalized().scaled(Vector3.ONE * s_uni), xf.origin)
			near_col_body.add_child(c)

	# ==================================================================
	# TIER 3 — FAR RIDGE SILHOUETTE MULTIMESH HARDWARE (105m..235m)
	# ==================================================================
	var t3_tower_xforms: Array[Transform3D] = []
	var t3_tower_cols: Array[Color] = []
	var t3_band_xforms: Array[Transform3D] = []
	var t3_band_cols: Array[Color] = []
	var t3_cap_xforms: Array[Transform3D] = []
	var t3_cap_cols: Array[Color] = []
	var t3_cap_top_xforms: Array[Transform3D] = []
	var t3_hs_xforms: Array[Transform3D] = []

	var far_body_palette: Array[Color] = [
		Color(0.10, 0.14, 0.22),
		Color(0.08, 0.18, 0.20),
		Color(0.14, 0.12, 0.24),
		Color(0.12, 0.16, 0.18),
	]

	# 3A. Far Server Monolith Towers with 4 Illuminated Floor Bands (extending down to y - 8.5m!)
	tries = 0
	while t3_tower_xforms.size() < t3_tower_target and tries < t3_tower_target * 20:
		tries += 1
		var x := rng.randf_range(min_x + 3.0, max_x - 3.0)
		var z := rng.randf_range(min_z + 3.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		var lo := eff_far_min_d if tries < t3_tower_target * 11 else near_max_d + 16.0
		if pd < maxf(hero_clearance + 6.0, lo) or pd > far_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var bw := rng.randf_range(4.6, 10.2)
		var bd := rng.randf_range(4.6, 10.2)
		var above_h := rng.randf_range(10.0, 28.0)
		var total_h := above_h + 8.5
		var cy := y + (above_h - 8.5) * 0.5
		var rot_b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0))
		t3_tower_xforms.append(Transform3D(rot_b.scaled(Vector3(bw, total_h, bd)), Vector3(x, cy, z)))
		t3_tower_cols.append(far_body_palette[rng.randi() % far_body_palette.size()] as Color)
		t3_band_xforms.append(Transform3D(rot_b.scaled(Vector3(bw, above_h, bd)), Vector3(x, y + above_h * 0.5, z)))
		t3_band_cols.append(RGB_PALETTE[rng.randi() % RGB_PALETTE.size()] as Color)

	# 3B. Far Giant Capacitor Silhouettes with Silver Vent Caps (~420)
	tries = 0
	while t3_cap_xforms.size() < t3_cap_target and tries < t3_cap_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 2.0, max_x - 2.0)
		var z := rng.randf_range(min_z + 2.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		var lo := eff_far_min_d if tries < t3_cap_target * 9 else near_max_d + 12.0
		if pd < maxf(min_clearance, lo) or pd > far_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var s_xz := rng.randf_range(1.2, 2.8)
		var s_y := rng.randf_range(1.2, 3.2)
		var rot_b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0))
		# Far spire height = 6.4 (half = 3.2); embedded -0.8m
		t3_cap_xforms.append(Transform3D(rot_b.scaled(Vector3(s_xz, s_y, s_xz)), Vector3(x, y + 3.2 * s_y - 0.8, z)))
		t3_cap_cols.append(cap_palette[rng.randi() % cap_palette.size()] as Color)
		t3_cap_top_xforms.append(Transform3D(rot_b.scaled(Vector3(s_xz * 0.92, 0.55, s_xz * 0.92)), Vector3(x, y + 6.4 * s_y - 0.72, z)))

	# 3C. Far Extruded 6-Fin Aluminum Heatsink Arrays (~340)
	tries = 0
	while t3_hs_xforms.size() < t3_heatsink_target and tries < t3_heatsink_target * 16:
		tries += 1
		var x := rng.randf_range(min_x + 2.0, max_x - 2.0)
		var z := rng.randf_range(min_z + 2.0, max_z - 2.0)
		if has_chasm_checker and _is_in_chasm(chasm_checker, x, z, 5.0):
			continue
		var pd := float(path_dist_fn.call(x, z))
		var lo := eff_far_min_d if tries < t3_heatsink_target * 9 else near_max_d + 14.0
		if pd < maxf(min_clearance, lo) or pd > far_max_d:
			continue
		var y := float(eval_y_fn.call(x, z))
		if is_nan(y) or is_inf(y) or y <= floor_y:
			continue
		var s_x := rng.randf_range(2.4, 5.4)
		var s_y := rng.randf_range(2.8, 7.2)
		var s_z := rng.randf_range(2.0, 4.4)
		var rot_b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0))
		t3_hs_xforms.append(Transform3D(rot_b.scaled(Vector3(s_x, s_y, s_z)), Vector3(x, y + s_y * 0.5 - 0.8, z)))

	var far_tower_mat := _mat(Color.WHITE, 0.45, 0.55, Color(0.04, 0.12, 0.22), 0.25, 1.0, false, true)
	var far_crown_mat := _mat(Color.WHITE, 0.14, 0.0, Color(0.85, 0.95, 1.0), 2.3, 1.0, false, true)
	var far_hs_mat := PropPBRMaterials.get_metal_mat(Color(0.32, 0.37, 0.46), 0.88, 0.36)

	_make_colored_multimesh_node(root, "MM_T3_FarServerTowers", unit_box, far_tower_mat, t3_tower_xforms, t3_tower_cols)
	_make_colored_multimesh_node(root, "MM_T3_FarServerBands", _make_far_server_bands_mesh(), far_crown_mat, t3_band_xforms, t3_band_cols)
	_make_colored_multimesh_node(root, "MM_T3_FarCapacitors", _cyl_mesh(0.85, 0.95, 6.4, 8), cap_body_mat, t3_cap_xforms, t3_cap_cols)
	_make_multimesh_node(root, "MM_T3_FarCapTops", _cyl_mesh(0.86, 0.86, 1.0, 8), cap_top_mat, t3_cap_top_xforms)
	_make_multimesh_node(root, "MM_T3_FarHeatsinks", _make_heatsink_fin_array_mesh(), far_hs_mat, t3_hs_xforms)

	# ==================================================================
	# AMBIENT CIRCLING NEON DATA-PACKET ARROW FLOCKS ABOVE MT. MOTHERBOARD
	# ==================================================================
	var flock_count := clampi(int(cfg.get("flock_count", 5)), 2, 8)
	var flock_root := Node3D.new()
	flock_root.name = "AmbientDataPacketFlocks"
	root.add_child(flock_root)
	var pkt_mesh := _make_data_packet_arrow_mesh()
	for f_idx in range(flock_count):
		var u := (float(f_idx) + 0.5) / float(flock_count)
		var fx := lerpf(min_x * 0.42, max_x * 0.42, rng.randf())
		var fz := lerpf(min_z + 24.0, max_z - 16.0, u)
		var gy := float(eval_y_fn.call(fx, fz))
		if is_nan(gy) or is_inf(gy):
			gy = maxf(0.0, floor_y)
		var flock := DataPacketSkyFlock.new()
		flock.name = "DataFlock_%d" % f_idx
		flock.position = Vector3(fx, maxf(gy, floor_y) + rng.randf_range(22.0, 40.0), fz)
		flock_root.add_child(flock)
		var col: Color = RGB_PALETTE[f_idx % RGB_PALETTE.size()]
		var p_mat := _mat(col, 0.14, 0.0, col, 2.4)
		var rad := rng.randf_range(16.0, 28.0)
		var dir := 1.0 if (f_idx % 2 == 0) else -1.0
		for pi in range(6):
			var mi := _add_mesh(flock, pkt_mesh, p_mat)
			flock.members.append({
				"node": mi,
				"phase": float(pi) * (TAU / 6.0),
				"radius": rad + rng.randf_range(-2.2, 2.2),
				"speed": rng.randf_range(0.32, 0.52),
				"dir": dir,
				"base_y": rng.randf_range(-2.5, 2.5),
				"bob_amp": rng.randf_range(0.8, 1.8),
				"bob_spd": rng.randf_range(1.4, 2.4),
			})

	return root


# ==============================================================================
# 2. PUBLIC API: ICONIC DISTANT INTERNET HORIZON LANDMARKS
# ==============================================================================

static func spawn_internet_vista_landmarks(
	parent: Node3D,
	cfg: Dictionary = {}
) -> Node3D:
	var root := Node3D.new()
	root.name = "InternetVistaLandmarks"
	if parent != null:
		parent.add_child(root)

	var mist_y := float(cfg.get("mist_y", -34.0))
	var center_z := float(cfg.get("center_z", -220.0))

	var vista_anim := RGBHardwareAnimator.new()
	vista_anim.name = "VistaHardwareAnimator"
	root.add_child(vista_anim)

	var dark_steel := PropPBRMaterials.get_metal_mat(Color(0.10, 0.12, 0.17), 0.80, 0.52)
	var mid_steel := PropPBRMaterials.get_metal_mat(Color(0.22, 0.25, 0.32), 0.84, 0.44)
	var gold_mat := PropPBRMaterials.get_metal_mat(Color(0.98, 0.78, 0.20), 0.92, 0.28)
	var cyan_neon := _mat(Color(0.10, 0.96, 1.0), 0.12, 0.10, Color(0.10, 0.94, 1.0), 3.1)
	var magenta_neon := _mat(Color(1.0, 0.18, 0.78), 0.12, 0.10, Color(1.0, 0.16, 0.76), 3.0)
	var lime_neon := _mat(Color(0.24, 1.0, 0.40), 0.12, 0.10, Color(0.22, 1.0, 0.36), 2.9)
	var cyan_tube := _mat(Color(0.14, 0.96, 1.0), 0.10, 0.05, Color(0.12, 0.92, 1.0), 2.6, 0.78)
	var magenta_tube := _mat(Color(1.0, 0.20, 0.80), 0.10, 0.05, Color(1.0, 0.16, 0.76), 2.6, 0.78)
	var mist_sea_mat := _mat(Color(0.02, 0.10, 0.18), 0.18, 0.35, Color(0.04, 0.36, 0.56), 0.55, 0.88)

	# Glowing Cyan Binary Mist Sea horizon plane
	_add_mesh(root, _box_mesh(Vector3(1850.0, 1.0, 1650.0)), mist_sea_mat, Vector3(0.0, mist_y + 1.4, center_z - 240.0))

	# ------------------------------------------------------------------
	# LANDMARK 1: COLOSSAL WI-FI SIGNAL SPIRE (Central Northern Horizon)
	# ------------------------------------------------------------------
	var wifi_root := Node3D.new()
	wifi_root.name = "Vista_ColossalWiFiSpire"
	wifi_root.position = Vector3(4.0, mist_y + 2.0, center_z - 360.0)
	root.add_child(wifi_root)

	# Stepped armored broadcast pedestal & towering fluted needle
	_add_mesh(wifi_root, _cyl_mesh(22.0, 34.0, 32.0, 8), dark_steel, Vector3(0.0, 16.0, 0.0))
	_add_mesh(wifi_root, HighPolyMeshKit.make_fluted_column(11.5, 165.0, 8, 24), mid_steel, Vector3(0.0, 108.0, 0.0))
	_add_mesh(wifi_root, _cyl_mesh(2.4, 7.5, 58.0, 8), dark_steel, Vector3(0.0, 212.0, 0.0))
	# Glowing vertical cyan uplink rings on the spire shaft
	for ry in [58.0, 106.0, 154.0, 198.0]:
		_add_mesh(wifi_root, HighPolyMeshKit.make_torus(14.5 - ry * 0.035, 1.5, 22, 8), cyan_neon, Vector3(0.0, ry, 0.0))
	# Central glowing Wi-Fi dot emitter orb + "5G UPLINK" neon collar
	_add_mesh(wifi_root, _sphere_mesh(13.0, 16, 12), cyan_neon, Vector3(0.0, 246.0, 0.0))
	var wifi_lbl := Label3D.new()
	wifi_lbl.text = "5G WI-FI UPLINK"
	wifi_lbl.font_size = 132
	wifi_lbl.pixel_size = 0.078
	wifi_lbl.modulate = Color(0.76, 1.0, 1.0)
	wifi_lbl.outline_modulate = Color(0.01, 0.12, 0.22)
	wifi_lbl.outline_size = 14
	wifi_lbl.shaded = false
	wifi_lbl.double_sided = false
	wifi_lbl.position = Vector3(0.0, 182.0, 16.0)
	wifi_root.add_child(wifi_lbl)
	# 4 Huge Glowing Cyan Concentric Signal Arcs pulsing above the summit!
	for ai in range(4):
		var span := 62.0 + float(ai) * 40.0
		var rise := 30.0 + float(ai) * 20.0
		var arc_mesh := HighPolyMeshKit.make_curved_arch(span, rise, 5.2, 5.4, 18)
		var arc_mi := _add_mesh(wifi_root, arc_mesh, cyan_neon, Vector3(0.0, 250.0 + float(ai) * 10.0, 0.0))
		vista_anim.add_pulse_arc(arc_mi, float(ai) * 0.85, Vector3.ONE, 0.06)

	# ------------------------------------------------------------------
	# LANDMARK 2: MASSIVE BLUE SCREEN OF DEATH (BSOD) MEGALITH (West)
	# ------------------------------------------------------------------
	var bsod_root := Node3D.new()
	bsod_root.name = "Vista_BSODMegalith"
	bsod_root.position = Vector3(-235.0, mist_y + 2.0, center_z - 235.0)
	bsod_root.rotation_degrees = Vector3(0.0, 38.0, 0.0)
	root.add_child(bsod_root)

	var bsod_blue := _mat(Color(0.02, 0.42, 0.96), 0.14, 0.04, Color(0.05, 0.48, 1.0), 2.55)
	var qr_white := _mat(Color(0.98, 0.99, 1.0), 0.16, 0.02, Color(0.92, 0.96, 1.0), 1.4)
	# Twin monumental support pylons rising from the Binary Mist Sea
	_add_mesh(bsod_root, HighPolyMeshKit.make_beveled_box(Vector3(14.0, 128.0, 16.0), 1.4), dark_steel, Vector3(-52.0, 64.0, -6.0))
	_add_mesh(bsod_root, HighPolyMeshKit.make_beveled_box(Vector3(14.0, 128.0, 16.0), 1.4), dark_steel, Vector3(52.0, 64.0, -6.0))
	# Colossal billboard chassis & glowing royal-blue BSOD display face
	_add_mesh(bsod_root, HighPolyMeshKit.make_beveled_box(Vector3(156.0, 96.0, 12.0), 2.4), dark_steel, Vector3(0.0, 152.0, 0.0))
	_add_mesh(bsod_root, _box_mesh(Vector3(144.0, 84.0, 2.0)), bsod_blue, Vector3(0.0, 152.0, 6.2))
	# Iconic white BSOD QR-code block detail in bottom-left corner of the blue screen
	_add_mesh(bsod_root, _box_mesh(Vector3(16.0, 16.0, 1.2)), qr_white, Vector3(-52.0, 124.0, 7.6))
	_add_mesh(bsod_root, _box_mesh(Vector3(10.0, 10.0, 1.4)), dark_steel, Vector3(-52.0, 124.0, 7.9))
	_add_mesh(bsod_root, _box_mesh(Vector3(4.5, 4.5, 1.6)), qr_white, Vector3(-52.0, 124.0, 8.1))
	# Glowing red warning beacon bar along top edge
	_add_mesh(bsod_root, _box_mesh(Vector3(148.0, 3.6, 3.6)), magenta_neon, Vector3(0.0, 201.0, 4.5))

	var bsod_sad := Label3D.new()
	bsod_sad.text = ":("
	bsod_sad.font_size = 240
	bsod_sad.pixel_size = 0.115
	bsod_sad.modulate = Color(1.0, 1.0, 1.0)
	bsod_sad.outline_modulate = Color(0.01, 0.12, 0.36)
	bsod_sad.outline_size = 12
	bsod_sad.shaded = false
	bsod_sad.double_sided = false
	bsod_sad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bsod_sad.position = Vector3(-58.0, 174.0, 8.2)
	bsod_root.add_child(bsod_sad)

	var bsod_txt := Label3D.new()
	bsod_txt.text = "FATAL EXCEPTION: 3RD_LEG_OVERFLOW\nYOUR MOUNTAIN RAN INTO A PROBLEM.\nSTOP CODE: SISYPHUS_GRAVITY_FAULT"
	bsod_txt.font_size = 96
	bsod_txt.pixel_size = 0.068
	bsod_txt.modulate = Color(0.96, 0.98, 1.0)
	bsod_txt.outline_modulate = Color(0.01, 0.10, 0.32)
	bsod_txt.outline_size = 10
	bsod_txt.shaded = false
	bsod_txt.double_sided = false
	bsod_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bsod_txt.position = Vector3(0.0, 134.0, 8.2)
	bsod_root.add_child(bsod_txt)

	# ------------------------------------------------------------------
	# LANDMARK 3: TOWERING TRIPLE-FAN RTX-STYLE MEGA-GPU (East Horizon)
	# ------------------------------------------------------------------
	var gpu_root := Node3D.new()
	gpu_root.name = "Vista_MegaRTXGPU"
	gpu_root.position = Vector3(242.0, mist_y + 2.0, center_z - 250.0)
	gpu_root.rotation_degrees = Vector3(0.0, -38.0, 0.0)
	root.add_child(gpu_root)

	# Giant gold PCIe connector pins plunging into the Binary Mist Sea
	for pi in range(9):
		var px := lerpf(-34.0, 34.0, float(pi) / 8.0)
		_add_mesh(gpu_root, _box_mesh(Vector3(4.2, 26.0, 10.0)), gold_mat, Vector3(px, 13.0, 0.0))

	# Monolithic RTX-style gunmetal shroud standing tall (84m wide x 192m tall x 24m deep!)
	_add_mesh(gpu_root, HighPolyMeshKit.make_beveled_box(Vector3(82.0, 192.0, 24.0), 3.6), dark_steel, Vector3(0.0, 118.0, 0.0))
	# Brushed aluminum heatsink fin ribs along both sides
	for fy in range(10):
		var y_rib := 36.0 + float(fy) * 18.0
		_add_mesh(gpu_root, _box_mesh(Vector3(86.0, 4.0, 18.0)), mid_steel, Vector3(0.0, y_rib, -2.0))
	# Glowing GeForce/RTX neon lime & cyan RGB shroud accent rails
	_add_mesh(gpu_root, _box_mesh(Vector3(3.2, 182.0, 26.5)), lime_neon, Vector3(-39.5, 118.0, 0.0))
	_add_mesh(gpu_root, _box_mesh(Vector3(3.2, 182.0, 26.5)), cyan_neon, Vector3(39.5, 118.0, 0.0))

	# 3 Giant Spinning RGB Cooling Fans mounted vertically along the Mega-GPU face!
	var mega_fan_mesh := _make_fan_rotor_mesh(24.0, 0.28, 6)
	var mega_ring_mesh := HighPolyMeshKit.make_torus(25.8, 2.8, 24, 10)
	var mega_blade_mat := _mat(Color(0.92, 0.98, 1.0), 0.20, 0.30, Color(0.22, 0.96, 0.78), 1.15)
	var gpu_fan_mats: Array[Material] = [lime_neon, cyan_neon, magenta_neon]
	var gpu_fan_ys: Array[float] = [62.0, 118.0, 174.0]
	for gfi in range(3):
		var gfy := gpu_fan_ys[gfi]
		_add_mesh(gpu_root, mega_ring_mesh, gpu_fan_mats[gfi], Vector3(0.0, gfy, 13.0), Vector3(90.0, 0.0, 0.0))
		var g_rotor := _add_mesh(gpu_root, mega_fan_mesh, mega_blade_mat, Vector3(0.0, gfy, 13.5))
		vista_anim.add_fan(g_rotor, Vector3.FORWARD, 2.8 + float(gfi) * 0.45)
	# Glowing 16-pin PCIe power header block on east edge of the Mega-GPU
	_add_mesh(gpu_root, HighPolyMeshKit.make_beveled_box(Vector3(10.0, 18.0, 12.0), 1.0), gold_mat, Vector3(44.0, 156.0, 0.0))

	# Glowing "RTX 9090 Ti" side badge crowning the top of the Mega-GPU
	_add_mesh(gpu_root, HighPolyMeshKit.make_beveled_box(Vector3(74.0, 18.0, 6.0), 1.4), dark_steel, Vector3(0.0, 222.0, 6.0))
	var rtx_lbl := Label3D.new()
	rtx_lbl.text = "RTX 9090 Ti"
	rtx_lbl.font_size = 156
	rtx_lbl.pixel_size = 0.072
	rtx_lbl.modulate = Color(0.42, 1.0, 0.54)
	rtx_lbl.outline_modulate = Color(0.02, 0.16, 0.06)
	rtx_lbl.outline_size = 14
	rtx_lbl.shaded = false
	rtx_lbl.double_sided = false
	rtx_lbl.position = Vector3(0.0, 222.0, 10.2)
	gpu_root.add_child(rtx_lbl)

	# ------------------------------------------------------------------
	# LANDMARK 4: SWEEPING FIBER-OPTIC DATA HIGHWAYS + PACKET RINGS
	# ------------------------------------------------------------------
	var highways_root := Node3D.new()
	highways_root.name = "Vista_FiberOpticHighways"
	root.add_child(highways_root)

	var highway_specs: Array[Dictionary] = [
		{
			"p0": Vector3(-310.0, mist_y + 18.0, center_z - 160.0),
			"p1": Vector3(-10.0, mist_y + 245.0, center_z - 330.0),
			"p2": Vector3(310.0, mist_y + 24.0, center_z - 180.0),
			"mat": cyan_tube,
			"pkt_mat": magenta_neon,
			"rad": 3.4,
		},
		{
			"p0": Vector3(-280.0, mist_y + 26.0, center_z - 290.0),
			"p1": Vector3(25.0, mist_y + 210.0, center_z - 420.0),
			"p2": Vector3(295.0, mist_y + 18.0, center_z - 285.0),
			"mat": magenta_tube,
			"pkt_mat": cyan_neon,
			"rad": 2.9,
		},
		{
			"p0": Vector3(-235.0, mist_y + 150.0, center_z - 235.0),
			"p1": Vector3(4.0, mist_y + 278.0, center_z - 355.0),
			"p2": Vector3(242.0, mist_y + 170.0, center_z - 250.0),
			"mat": cyan_tube,
			"pkt_mat": lime_neon,
			"rad": 2.4,
		},
	]

	var pkt_ring_mesh := HighPolyMeshKit.make_torus(6.2, 1.35, 16, 8)
	for hi in range(highway_specs.size()):
		var spec: Dictionary = highway_specs[hi]
		var p0: Vector3 = spec["p0"] as Vector3
		var p1: Vector3 = spec["p1"] as Vector3
		var p2: Vector3 = spec["p2"] as Vector3
		var h_mat: Material = spec["mat"] as Material
		var pkt_mat: Material = spec["pkt_mat"] as Material
		var rad := float(spec["rad"])
		var segs := 18
		var prev_pt := p0
		for si in range(1, segs + 1):
			var u := float(si) / float(segs)
			var inv := 1.0 - u
			var pt := (inv * inv) * p0 + (2.0 * inv * u) * p1 + (u * u) * p2
			_add_pipe_segment(highways_root, prev_pt, pt, rad, h_mat, 8)
			prev_pt = pt
		# 4 glowing data-packet rings racing along each sweeping highway
		for ri in range(4):
			var ring_mi := _add_mesh(highways_root, pkt_ring_mesh, pkt_mat, p0)
			vista_anim.add_packet_ring(ring_mi, p0, p1, p2, 0.08 + float(hi) * 0.025, float(ri) * 0.25)

	# ------------------------------------------------------------------
	# LANDMARK 5: FLOATING SERVER RACK MONOLITHS RISING FROM MIST SEA
	# ------------------------------------------------------------------
	var rng := RandomNumberGenerator.new()
	rng.seed = 40499
	for si in range(14):
		var angle := lerpf(-2.45, -0.68, float(si) / 13.0)
		var dist := rng.randf_range(280.0, 420.0)
		var sx := cos(angle) * dist
		var sz := center_z - 120.0 + sin(angle) * dist * 0.72
		# Keep clear of the 3 main hero vista landmarks
		if absf(sx) < 55.0 and sz < center_z - 310.0:
			continue
		var sh := rng.randf_range(68.0, 148.0)
		var sw := rng.randf_range(16.0, 28.0)
		var sd := rng.randf_range(14.0, 24.0)
		var sy := mist_y + 2.0 + sh * 0.5
		_add_mesh(root, HighPolyMeshKit.make_beveled_box(Vector3(sw, sh, sd), 1.2), dark_steel, Vector3(sx, sy, sz))
		var neon_m: Material = cyan_neon if (si % 3 == 0) else (magenta_neon if (si % 3 == 1) else lime_neon)
		# Horizontal server blade LED bars (5 crisp rack-unit bands)
		for ly in [0.20, 0.36, 0.52, 0.68, 0.84]:
			_add_mesh(root, _box_mesh(Vector3(sw + 1.6, 2.6, sd + 1.6)), neon_m, Vector3(sx, mist_y + 2.0 + sh * ly, sz))

	return root


# ==============================================================================
# 3. PUBLIC API: MALWARE PIT SPIKES (404 CHASM HAZARD FLOOR)
# ==============================================================================

static func spawn_malware_pit_spikes(
	parent: Node3D,
	center: Vector3,
	size_xz: Vector2
) -> Node3D:
	var root := Node3D.new()
	root.name = "MalwarePitSpikes_404"
	root.position = center
	if parent != null:
		parent.add_child(root)

	var rx := maxf(2.4, absf(size_xz.x) * 0.5)
	var rz := maxf(2.4, absf(size_xz.y) * 0.5)
	var area := PI * rx * rz
	var spike_count := clampi(int(round(area * 0.30)), 64, 96)

	var glitch_bed_mat := _mat(Color(0.08, 0.02, 0.04), 0.78, 0.35, Color(0.28, 0.02, 0.06), 0.45)
	var spike_body_mat := _mat(Color(0.24, 0.02, 0.06), 0.28, 0.42, Color(0.68, 0.04, 0.12), 0.95)
	var spike_tip_mat := _mat(Color(1.0, 0.10, 0.22), 0.14, 0.15, Color(1.0, 0.08, 0.18), 2.65)
	var glitch_cube_mat := _mat(Color(1.0, 0.14, 0.32), 0.18, 0.10, Color(1.0, 0.06, 0.24), 2.2)

	# Dark corrupted glitch base descending 3.8m into the chasm floor (zero floating!)
	_add_mesh(root, _cyl_mesh(1.0, 1.14, 3.8, 14), glitch_bed_mat, Vector3(0.0, -1.75, 0.0), Vector3.ZERO, Vector3(rx * 1.05, 1.0, rz * 1.05))
	# Glowing corrupted wireframe rings across the pit bed
	var ring_mesh := HighPolyMeshKit.make_torus(1.0, 0.08, 16, 6)
	for ri in range(2):
		var sc := 0.52 + float(ri) * 0.34
		_add_mesh(root, ring_mesh, glitch_cube_mat, Vector3(0.0, 0.18 + float(ri) * 0.12, 0.0), Vector3(0.0, float(ri) * 28.0, 0.0), Vector3(rx * sc, 1.0, rz * sc))

	var spike_mesh := _make_malware_spike_mesh(0.36, 3.4)
	var tip_mesh := _cyl_mesh(0.012, 0.17, 1.25, 5)
	var shard_mesh := _box_mesh(Vector3(0.36, 0.36, 0.36))

	var rng := RandomNumberGenerator.new()
	rng.seed = hash("malware_pit_404_%.1f_%.1f" % [center.x, center.z])

	var spike_xforms: Array[Transform3D] = []
	var tip_xforms: Array[Transform3D] = []
	var shard_xforms: Array[Transform3D] = []
	spike_xforms.resize(spike_count)
	tip_xforms.resize(spike_count)

	for i in range(spike_count):
		var frac := (float(i) + 0.5) / float(spike_count)
		var r_norm := sqrt(frac) * rng.randf_range(0.76, 0.98)
		var ang := float(i) * 2.3999632 + rng.randf_range(-0.22, 0.22)
		var lx := cos(ang) * rx * r_norm
		var lz := sin(ang) * rz * r_norm

		var center_boost := lerpf(1.42, 0.80, r_norm)
		var sy := rng.randf_range(0.84, 1.28) * center_boost
		var sxz := rng.randf_range(0.75, 1.32)

		var lean_mag := rng.randf_range(0.05, 0.24) * (0.55 + 0.65 * r_norm)
		var lean_ang := ang + rng.randf_range(-0.55, 0.55)
		var rot_b := Basis.from_euler(Vector3(
			sin(lean_ang) * lean_mag,
			rng.randf_range(0.0, TAU),
			-cos(lean_ang) * lean_mag
		))
		var up_axis := rot_b.y.normalized()

		# Firmly embedded -0.65m into the corrupted pit bed
		var base_pos := Vector3(lx, -0.65, lz)
		var spike_h := 3.4 * sy
		spike_xforms[i] = Transform3D(rot_b.scaled(Vector3(sxz, sy, sxz)), base_pos + up_axis * (spike_h * 0.5))

		var tip_h := 1.25 * sy
		tip_xforms[i] = Transform3D(rot_b.scaled(Vector3(sxz * 1.04, sy, sxz * 1.04)), base_pos + up_axis * (spike_h - tip_h * 0.42))

		if i % 3 == 0:
			var sh_rot := Basis.from_euler(Vector3(rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU), rng.randf_range(0.0, TAU)))
			var sh_s := rng.randf_range(0.65, 1.45)
			shard_xforms.append(Transform3D(sh_rot.scaled(Vector3.ONE * sh_s), Vector3(lx, rng.randf_range(1.2, 3.6), lz)))

	_make_multimesh_node(root, "MM_MalwareSpikes", spike_mesh, spike_body_mat, spike_xforms)
	_make_multimesh_node(root, "MM_MalwareSpikeTips", tip_mesh, spike_tip_mat, tip_xforms)
	_make_multimesh_node(root, "MM_MalwareGlitchShards", shard_mesh, glitch_cube_mat, shard_xforms)

	# Glowing red "404 ERROR" floating warning tag hovering above the malware spikes!
	var warn_lbl := Label3D.new()
	warn_lbl.name = "WarningTag_404Error"
	warn_lbl.text = "404 ERROR\nMALWARE PIT"
	warn_lbl.font_size = 72
	warn_lbl.pixel_size = 0.014
	warn_lbl.modulate = Color(1.0, 0.20, 0.26)
	warn_lbl.outline_modulate = Color(0.18, 0.0, 0.03)
	warn_lbl.outline_size = 12
	warn_lbl.shaded = false
	warn_lbl.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	warn_lbl.position = Vector3(0.0, 3.85, 0.0)
	root.add_child(warn_lbl)

	return root
