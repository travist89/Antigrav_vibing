extends RefCounted

## High-Detail Sculpted 3D Character Models for Meme NPCs #1-4 (Godot 4.6.1):
##   1. "jebediah_kerman"  - Chibi KSP EVA astronaut with translucent visor & ecstatic Kerbal inside
##   2. "long_john_silver" - Tim Curry Muppet Treasure Island pirate ("Shhh!" pose + peg-leg + cannonball)
##   3. "tazerface_420"    - Sons of the Forest Creepy-Armor Guitar Man + Bone/Blue-Tape shin + Flashlight
##   4. "hex_head_glitch"  - Floating surreal posterized orange-red head + 3 concentric beveled hex frames
##
## Every model sits cleanly at local y = 0.0 facing +Z (forward) and exposes standard
## child nodes ("AnimRoot", "LeftArm", "RightArm", "Head", "PropNode", "HaloRings")
## so MemeNpcKit can animate limbs, props, and halos cleanly.

const HighPolyMeshKit = preload("res://scenes/levels/high_poly_mesh_kit.gd")
const PropPBRMaterials = preload("res://scenes/levels/prop_pbr_materials.gd")

static var _custom_mesh_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}


static func build_model(npc_id: String) -> Node3D:
	match npc_id:
		"jebediah_kerman":
			return _build_jebediah_kerman()
		"long_john_silver":
			return _build_long_john_silver()
		"tazerface_420":
			return _build_tazerface_420()
		"hex_head_glitch":
			return _build_hex_head_glitch()
		_:
			push_warning("meme_npc_models_a: Unknown npc_id '%s'" % npc_id)
			return _build_jebediah_kerman()


# ==============================================================================
# SHARED MATERIAL & MESH HELPERS
# ==============================================================================

static func _mat(
	albedo: Color,
	roughness: float = 0.55,
	metallic: float = 0.0,
	emission: Color = Color(0, 0, 0, 0),
	emission_energy: float = 0.0,
	alpha: float = 1.0,
	cull_disabled: bool = false,
	clearcoat: float = 0.0
) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f|%.2f|%d|%.2f" % [
		albedo.to_html(true), roughness, metallic,
		emission.to_html(false), emission_energy, alpha,
		int(cull_disabled), clearcoat
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D

	var m := StandardMaterial3D.new()
	m.albedo_color = Color(albedo.r, albedo.g, albedo.b, alpha)
	m.roughness = clampf(roughness, 0.04, 1.0)
	m.metallic = clampf(metallic, 0.0, 1.0)
	if emission_energy > 0.01:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = 2
	if cull_disabled:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if clearcoat > 0.01:
		m.clearcoat_enabled = true
		m.clearcoat = clearcoat
		m.clearcoat_roughness = 0.14
	_mat_cache[key] = m
	return m


static func _add_part(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot_deg: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	part_name: String = ""
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if not part_name.is_empty():
		mi.name = part_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func _sphere(radius: float, radial: int = 22, rings: int = 14) -> SphereMesh:
	var key := "sph|%.4f|%d|%d" % [radius, radial, rings]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as SphereMesh
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = radial
	s.rings = rings
	_custom_mesh_cache[key] = s
	return s


static func _capsule(radius: float, height: float, radial: int = 18, rings: int = 8) -> CapsuleMesh:
	var key := "cap|%.4f|%.4f|%d|%d" % [radius, height, radial, rings]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as CapsuleMesh
	var c := CapsuleMesh.new()
	c.radius = radius
	c.height = maxf(height, radius * 2.0 + 0.005)
	c.radial_segments = radial
	c.rings = rings
	_custom_mesh_cache[key] = c
	return c


static func _cyl(top_r: float, bot_r: float, height: float, radial: int = 18) -> CylinderMesh:
	var key := "cyl|%.4f|%.4f|%.4f|%d" % [top_r, bot_r, height, radial]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as CylinderMesh
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = height
	c.radial_segments = radial
	_custom_mesh_cache[key] = c
	return c


static func _quad_cw(
	st: SurfaceTool,
	a: Vector3, b: Vector3, c: Vector3, d: Vector3,
	uva: Vector2 = Vector2.ZERO, uvb: Vector2 = Vector2(1, 0),
	uvc: Vector2 = Vector2(1, 1), uvd: Vector2 = Vector2(0, 1)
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


## Thick sculpted spherical EVA helmet shell with a wide rounded front visor opening (+Z).
static func _make_open_helmet_shell(
	radius: float = 0.44,
	wall: float = 0.036,
	visor_half_angle: float = 0.92
) -> ArrayMesh:
	var key := "eva_helmet|%.3f|%.3f|%.3f" % [radius, wall, visor_half_angle]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Parameterize around the +Z axis (pole at +Z = front visor center, theta = 0 at +Z, PI at -Z).
	# Shell spans theta from visor_half_angle to PI, with thick inner + outer walls + smooth front rim!
	var theta_segs := 16
	var phi_segs := 28
	var r_out := radius
	var r_in := maxf(0.05, radius - wall)

	var out_grid: Array[Vector3] = []
	var in_grid: Array[Vector3] = []
	out_grid.resize((theta_segs + 1) * (phi_segs + 1))
	in_grid.resize((theta_segs + 1) * (phi_segs + 1))

	for t_i in range(theta_segs + 1):
		var v := float(t_i) / float(theta_segs)
		var theta := lerpf(visor_half_angle, PI, v)
		var sin_t := sin(theta)
		var cos_t := cos(theta)
		for p_i in range(phi_segs + 1):
			var u := float(p_i) / float(phi_segs)
			var phi := u * TAU
			# Slightly ovalize front opening (wider horizontally, tall chin guard at bottom)
			var dx := sin_t * cos(phi)
			var dy := sin_t * sin(phi)
			var dz := cos_t
			# Slight chin tuck & dome stretch
			var dir := Vector3(dx * 1.03, dy * 1.01, dz * 0.98)
			var idx := t_i * (phi_segs + 1) + p_i
			out_grid[idx] = dir * r_out
			in_grid[idx] = dir * r_in

	for t_i in range(theta_segs):
		for p_i in range(phi_segs):
			var i00 := t_i * (phi_segs + 1) + p_i
			var i10 := i00 + 1
			var i01 := (t_i + 1) * (phi_segs + 1) + p_i
			var i11 := i01 + 1
			# Outer surface (normals pointing outward)
			_quad_cw(st, out_grid[i00], out_grid[i10], out_grid[i11], out_grid[i01])
			# Inner surface (normals pointing inward)
			_quad_cw(st, in_grid[i00], in_grid[i01], in_grid[i11], in_grid[i10])

	# Front visor rim ring (at t_i = 0)
	for p_i in range(phi_segs):
		var i0 := p_i
		var i1 := p_i + 1
		_quad_cw(st, out_grid[i0], in_grid[i0], in_grid[i1], out_grid[i1])

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Smooth curved glass visor cap fitting inside the EVA helmet opening (+Z).
static func _make_visor_dome(
	radius: float = 0.425,
	visor_half_angle: float = 0.94
) -> ArrayMesh:
	var key := "eva_visor|%.3f|%.3f" % [radius, visor_half_angle]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var theta_segs := 12
	var phi_segs := 28
	var grid: Array[Vector3] = []
	grid.resize((theta_segs + 1) * (phi_segs + 1))

	for t_i in range(theta_segs + 1):
		var v := float(t_i) / float(theta_segs)
		var theta := lerpf(0.002, visor_half_angle, v)
		var sin_t := sin(theta)
		var cos_t := cos(theta)
		for p_i in range(phi_segs + 1):
			var u := float(p_i) / float(phi_segs)
			var phi := u * TAU
			var dir := Vector3(sin_t * cos(phi) * 1.03, sin_t * sin(phi) * 1.01, cos_t * 0.98)
			grid[t_i * (phi_segs + 1) + p_i] = dir * radius

	for t_i in range(theta_segs):
		for p_i in range(phi_segs):
			var i00 := t_i * (phi_segs + 1) + p_i
			var i10 := i00 + 1
			var i01 := (t_i + 1) * (phi_segs + 1) + p_i
			var i11 := i01 + 1
			_quad_cw(st, grid[i00], grid[i10], grid[i11], grid[i01])

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Crisp 3D beveled hexagonal ring in the XY plane (facing +Z) for Hex-Head Glitch.
static func _make_beveled_hex_frame(
	outer_r: float,
	inner_r: float,
	depth: float = 0.08,
	bevel: float = 0.018
) -> ArrayMesh:
	var key := "hex_frame|%.3f|%.3f|%.3f|%.3f" % [outer_r, inner_r, depth, bevel]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var sides := 6
	var hd := depth * 0.5
	var b := minf(bevel, minf((outer_r - inner_r) * 0.25, hd * 0.45))

	# 8-point cross-section profile around the hexagonal ring (radius r, z)
	# Going CCW in (r, z) so winding around the hex gives crisp outward normals.
	var prof_r: Array[float] = [
		inner_r + b, outer_r - b,
		outer_r, outer_r,
		outer_r - b, inner_r + b,
		inner_r, inner_r
	]
	var prof_z: Array[float] = [
		hd, hd,
		hd - b, -hd + b,
		-hd, -hd,
		-hd + b, hd - b
	]
	var pn := prof_r.size()

	var rings: Array = []
	for s in range(sides):
		# Point-top or flat-top: 0 deg puts vertices at ±X (matches reference image horizontal side points!)
		var ang := float(s) * (TAU / float(sides))
		var ca := cos(ang)
		var sa := sin(ang)
		var pts: Array[Vector3] = []
		for k in range(pn):
			pts.append(Vector3(ca * prof_r[k], sa * prof_r[k], prof_z[k]))
		rings.append(pts)

	for s in range(sides):
		var s_next := (s + 1) % sides
		var r0: Array = rings[s]
		var r1: Array = rings[s_next]
		for k in range(pn):
			var k_next := (k + 1) % pn
			_quad_cw(st, r0[k], r0[k_next], r1[k_next], r1[k])

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Wavy sculpted hair lock / dreadlock / pirate ringlet extending downward (-Y).
static func _make_wavy_lock(
	length: float = 0.42,
	base_r: float = 0.036,
	tip_r: float = 0.014,
	wave_amp: float = 0.032,
	wave_freq: float = 2.6,
	phase: float = 0.0
) -> ArrayMesh:
	var key := "wlock|%.3f|%.3f|%.3f|%.3f|%.2f|%.2f" % [length, base_r, tip_r, wave_amp, wave_freq, phase]
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings := 12
	var segs := 8
	var grid: Array[Vector3] = []
	grid.resize((rings + 1) * (segs + 1))

	for r in range(rings + 1):
		var t := float(r) / float(rings)
		var y := -t * length
		var rr := lerpf(base_r, tip_r, pow(t, 0.85))
		var wx := sin(t * TAU * wave_freq + phase) * wave_amp * (0.35 + 0.65 * t)
		var wz := cos(t * TAU * wave_freq * 0.75 + phase * 1.3) * wave_amp * 0.65 * (0.35 + 0.65 * t)
		for s in range(segs + 1):
			var ang := (float(s) / float(segs)) * TAU
			grid[r * (segs + 1) + s] = Vector3(wx + cos(ang) * rr, y, wz + sin(ang) * rr)

	for r in range(rings):
		for s in range(segs):
			var i00 := r * (segs + 1) + s
			var i10 := i00 + 1
			var i01 := (r + 1) * (segs + 1) + s
			var i11 := i01 + 1
			_quad_cw(st, grid[i00], grid[i01], grid[i11], grid[i10])

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


## Contoured 3D Electric Guitar body (Tele/Strat single-cutaway silhouette in XY, thickness along Z).
static func _make_guitar_body(thickness: float = 0.048) -> ArrayMesh:
	var key := "guitar_body|%.3f" % thickness
	if _custom_mesh_cache.has(key):
		return _custom_mesh_cache[key] as ArrayMesh

	# 16-point contoured electric guitar outline in XY (neck attaches at +X, butt at -X)
	var outline: Array[Vector2] = [
		Vector2(-0.24, 0.00),
		Vector2(-0.22, 0.11),
		Vector2(-0.15, 0.17),
		Vector2(-0.05, 0.175),
		Vector2(0.03, 0.13),
		Vector2(0.10, 0.135),
		Vector2(0.17, 0.16),   # Upper horn
		Vector2(0.20, 0.11),
		Vector2(0.14, 0.055),  # Neck pocket upper
		Vector2(0.14, -0.055), # Neck pocket lower
		Vector2(0.19, -0.105), # Lower cutaway horn
		Vector2(0.14, -0.155),
		Vector2(0.04, -0.13),
		Vector2(-0.06, -0.175),
		Vector2(-0.16, -0.165),
		Vector2(-0.22, -0.105),
	]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n := outline.size()
	var hz := thickness * 0.5
	var bz := hz * 0.72
	var inset := 0.90

	var front_in: Array[Vector3] = []
	var front_out: Array[Vector3] = []
	var back_out: Array[Vector3] = []
	var back_in: Array[Vector3] = []

	for pt in outline:
		front_in.append(Vector3(pt.x * inset, pt.y * inset, hz))
		front_out.append(Vector3(pt.x, pt.y, bz))
		back_out.append(Vector3(pt.x, pt.y, -bz))
		back_in.append(Vector3(pt.x * inset, pt.y * inset, -hz))

	var fc := Vector3(-0.02, 0.0, hz)
	var bc := Vector3(-0.02, 0.0, -hz)

	for i in range(n):
		var j := (i + 1) % n
		# Front flat cap (+Z normal -> CW viewed from +Z: fc -> front_in[i] -> front_in[j])
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(fc)
		st.set_uv(Vector2(0.5 + front_in[i].x, 0.5 + front_in[i].y))
		st.add_vertex(front_in[i])
		st.set_uv(Vector2(0.5 + front_in[j].x, 0.5 + front_in[j].y))
		st.add_vertex(front_in[j])
		# Back flat cap (-Z normal)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(bc)
		st.set_uv(Vector2(0.5 + back_in[j].x, 0.5 + back_in[j].y))
		st.add_vertex(back_in[j])
		st.set_uv(Vector2(0.5 + back_in[i].x, 0.5 + back_in[i].y))
		st.add_vertex(back_in[i])
		# Front bevel, side rim, back bevel
		_quad_cw(st, front_in[i], front_out[i], front_out[j], front_in[j])
		_quad_cw(st, front_out[i], back_out[i], back_out[j], front_out[j])
		_quad_cw(st, back_out[i], back_in[i], back_in[j], back_out[j])

	st.generate_normals()
	var mesh := st.commit()
	_custom_mesh_cache[key] = mesh
	return mesh


# ==============================================================================
# 1. JEBEDIAH KERMAN (Chibi KSP Astronaut, ~1.82m tall, feet at y = 0.0)
# ==============================================================================

static func _build_jebediah_kerman() -> Node3D:
	var root := Node3D.new()
	root.name = "JebediahKerman"

	var anim := Node3D.new()
	anim.name = "AnimRoot"
	root.add_child(anim)

	# Materials
	var mat_suit := _mat(Color(0.93, 0.94, 0.96), 0.34, 0.05, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.25)
	var mat_helmet := _mat(Color(0.96, 0.97, 0.99), 0.14, 0.08, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.75)
	var mat_red := _mat(Color(0.84, 0.11, 0.12), 0.24, 0.12, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.55)
	var mat_blue := _mat(Color(0.11, 0.34, 0.78), 0.42, 0.08)
	var mat_dark_grey := PropPBRMaterials.get_metal_mat(Color(0.26, 0.28, 0.32), 0.45, 0.95)
	var mat_mid_grey := PropPBRMaterials.get_metal_mat(Color(0.56, 0.58, 0.62), 0.55, 0.85)
	var mat_yellow := _mat(Color(0.92, 0.74, 0.14), 0.45, 0.05)
	var mat_visor := _mat(Color(0.05, 0.08, 0.12), 0.06, 0.28, Color(0.02, 0.04, 0.07), 0.15, 0.34, true, 0.9)
	var mat_led := _mat(Color(1.0, 1.0, 0.96), 0.12, 0.0, Color(0.96, 0.98, 1.0), 3.2)
	var mat_kerbal := _mat(Color(0.62, 0.78, 0.27), 0.48, 0.02)
	var mat_hair := _mat(Color(0.32, 0.20, 0.12), 0.78, 0.02)
	var mat_white_eye := _mat(Color(0.98, 0.99, 1.0), 0.12, 0.0, Color(0.95, 0.97, 1.0), 0.12, 1.0, false, 0.7)
	var mat_black := _mat(Color(0.04, 0.04, 0.05), 0.22, 0.05)
	var mat_mouth_in := _mat(Color(0.42, 0.07, 0.09), 0.52, 0.0)
	var mat_tongue := _mat(Color(0.78, 0.24, 0.26), 0.42, 0.0)

	# --- OVERSIZED MOON BOOTS & STUBBY LEGS (y = 0.0 to 0.50) ---
	for side: float in [-1.0, 1.0]:
		var lx := side * 0.155
		# Thick dark grey rubber sole (bottom rests cleanly at y = 0.0)
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.20, 0.055, 0.29), 0.022), mat_dark_grey, Vector3(lx, 0.028, 0.03))
		# Oversized bulbous white boot body & toe cap
		_add_part(anim, _sphere(0.115, 18, 12), mat_suit, Vector3(lx, 0.105, 0.06), Vector3.ZERO, Vector3(0.92, 0.74, 1.24))
		_add_part(anim, _cyl(0.095, 0.108, 0.12, 18), mat_suit, Vector3(lx, 0.12, -0.01))
		# Dark-grey ankle collar + metallic strap buckle
		_add_part(anim, HighPolyMeshKit.make_torus(0.098, 0.022, 20, 10), mat_dark_grey, Vector3(lx, 0.175, 0.0))
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.11, 0.036, 0.05), 0.01), mat_mid_grey, Vector3(lx, 0.155, 0.11))
		# Stubby segmented white spacesuit thigh/leg
		_add_part(anim, _capsule(0.088, 0.30, 16, 8), mat_suit, Vector3(lx, 0.33, 0.0), Vector3(0, 0, side * -5.0))
		# Accordion knee joint ring
		_add_part(anim, HighPolyMeshKit.make_torus(0.086, 0.016, 18, 8), mat_mid_grey, Vector3(lx, 0.31, 0.01))
		# Red hip/thigh harness strap
		_add_part(anim, HighPolyMeshKit.make_torus(0.094, 0.014, 18, 8), mat_red, Vector3(lx * 0.94, 0.45, 0.0), Vector3(14, 0, side * 18))

	# --- CHUNKY EVA SPACESUIT TORSO (y = 0.44 to 0.96) ---
	# Pelvis & puffy white chest core
	_add_part(anim, _sphere(0.22, 20, 14), mat_suit, Vector3(0.0, 0.54, 0.0), Vector3.ZERO, Vector3(1.12, 0.74, 0.96))
	_add_part(anim, _capsule(0.22, 0.48, 22, 10), mat_suit, Vector3(0.0, 0.72, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.92))
	# Horizontal blue chest harness band + red accent trim (signature KSP suit)
	_add_part(anim, HighPolyMeshKit.make_torus(0.228, 0.022, 24, 10), mat_blue, Vector3(0.0, 0.79, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.92))
	_add_part(anim, HighPolyMeshKit.make_torus(0.226, 0.013, 24, 10), mat_red, Vector3(0.0, 0.825, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.92))
	# Vertical front harness straps
	for side: float in [-1.0, 1.0]:
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.042, 0.34, 0.03), 0.008), mat_blue, Vector3(side * 0.11, 0.68, 0.195), Vector3(-6, side * 14, 0))
	# Chest pressure gauge / life-support port (center-chest dark ring + red core)
	_add_part(anim, _cyl(0.046, 0.048, 0.032, 18), mat_mid_grey, Vector3(0.02, 0.65, 0.215), Vector3(90, 0, 0))
	_add_part(anim, _cyl(0.030, 0.030, 0.038, 16), mat_red, Vector3(0.02, 0.65, 0.22), Vector3(90, 0, 0))
	# Left chest mission badge (red/blue rectangle)
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.085, 0.042, 0.02), 0.006), mat_red, Vector3(0.11, 0.84, 0.19), Vector3(-12, 22, 0))
	# Thick metallic grey neck-ring collar
	_add_part(anim, _cyl(0.245, 0.255, 0.075, 24), mat_mid_grey, Vector3(0.0, 0.945, 0.0))
	_add_part(anim, HighPolyMeshKit.make_torus(0.252, 0.024, 24, 10), mat_dark_grey, Vector3(0.0, 0.955, 0.0))

	# --- EVA LIFE-SUPPORT BACKPACK + RCS THRUSTERS ---
	var pack := Node3D.new()
	pack.name = "EVABackpack"
	pack.position = Vector3(0.0, 0.72, -0.25)
	anim.add_child(pack)
	_add_part(pack, HighPolyMeshKit.make_beveled_box(Vector3(0.38, 0.44, 0.20), 0.045), mat_suit, Vector3.ZERO)
	_add_part(pack, HighPolyMeshKit.make_beveled_box(Vector3(0.28, 0.10, 0.215), 0.018), mat_dark_grey, Vector3(0.0, 0.12, -0.01))
	_add_part(pack, HighPolyMeshKit.make_beveled_box(Vector3(0.39, 0.045, 0.14), 0.01), mat_red, Vector3(0.0, -0.04, 0.0))
	# Twin top RCS thruster pods + dark nozzles
	for side: float in [-1.0, 1.0]:
		_add_part(pack, _cyl(0.042, 0.048, 0.18, 14), mat_suit, Vector3(side * 0.22, 0.15, 0.02), Vector3(0, 0, side * 14))
		_add_part(pack, _cyl(0.022, 0.036, 0.06, 12), mat_dark_grey, Vector3(side * 0.24, 0.25, 0.02))
		_add_part(pack, _cyl(0.018, 0.032, 0.06, 12), mat_dark_grey, Vector3(side * 0.14, -0.23, -0.02), Vector3(180, 0, 0))

	# --- STUBBY GLOVED ARMS + EVA HAND-THRUSTER CONTROLLERS ---
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.25, 0.80, 0.02)
	anim.add_child(left_arm)
	_add_part(left_arm, _sphere(0.095, 16, 10), mat_suit, Vector3(0.02, 0.0, 0.0))
	_add_part(left_arm, _capsule(0.072, 0.22, 16, 8), mat_suit, Vector3(0.07, -0.09, 0.07), Vector3(42, 0, -28))
	_add_part(left_arm, HighPolyMeshKit.make_torus(0.070, 0.015, 16, 8), mat_blue, Vector3(0.11, -0.14, 0.14), Vector3(62, 0, -20))
	_add_part(left_arm, _sphere(0.082, 16, 10), mat_suit, Vector3(0.12, -0.15, 0.19), Vector3.ZERO, Vector3(1.05, 0.92, 1.12))
	# Left white EVA hand-thruster controller
	_add_part(left_arm, HighPolyMeshKit.make_beveled_box(Vector3(0.10, 0.075, 0.09), 0.016), mat_suit, Vector3(0.09, -0.20, 0.25), Vector3(12, -16, 0))
	_add_part(left_arm, _cyl(0.016, 0.022, 0.045, 10), mat_dark_grey, Vector3(0.09, -0.20, 0.30), Vector3(90, 0, 0))

	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.25, 0.80, 0.02)
	anim.add_child(right_arm)
	_add_part(right_arm, _sphere(0.095, 16, 10), mat_suit, Vector3(-0.02, 0.0, 0.0))
	# Yellow shoulder mission patch on right shoulder
	_add_part(right_arm, HighPolyMeshKit.make_beveled_box(Vector3(0.022, 0.065, 0.07), 0.006), mat_yellow, Vector3(-0.095, 0.01, 0.01))
	_add_part(right_arm, _capsule(0.072, 0.22, 16, 8), mat_suit, Vector3(-0.07, -0.09, 0.07), Vector3(42, 0, 28))
	_add_part(right_arm, HighPolyMeshKit.make_torus(0.070, 0.015, 16, 8), mat_blue, Vector3(-0.11, -0.14, 0.14), Vector3(62, 0, 20))
	_add_part(right_arm, _sphere(0.082, 16, 10), mat_suit, Vector3(-0.12, -0.15, 0.19), Vector3.ZERO, Vector3(1.05, 0.92, 1.12))
	# Right EVA hand-thruster controller (exposed as PropNode)
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(-0.09, -0.20, 0.25)
	right_arm.add_child(prop_node)
	_add_part(prop_node, HighPolyMeshKit.make_beveled_box(Vector3(0.10, 0.075, 0.09), 0.016), mat_suit, Vector3.ZERO, Vector3(12, 16, 0))
	_add_part(prop_node, _cyl(0.016, 0.022, 0.045, 10), mat_dark_grey, Vector3(0.0, 0.0, 0.05), Vector3(90, 0, 0))

	# --- OVERSIZED EVA HELMET + KERBAL HEAD ("Head") ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.38, 0.02)
	anim.add_child(head)

	# Outer glossy white EVA helmet shell with wide front visor cutout
	_add_part(head, _make_open_helmet_shell(0.455, 0.038, 0.90), mat_helmet, Vector3.ZERO)
	# Crimson-red side ear/temple guards + dark recessed ear-pods
	for side: float in [-1.0, 1.0]:
		_add_part(head, _sphere(0.14, 18, 12), mat_red, Vector3(side * 0.42, -0.02, 0.04), Vector3(0, 0, side * 12), Vector3(0.46, 1.25, 1.05))
		_add_part(head, _cyl(0.075, 0.082, 0.06, 16), mat_dark_grey, Vector3(side * 0.44, -0.01, 0.05), Vector3(0, 0, 90))
		# Twin red brow headlamp pods (top-left & top-right)
		var pod := Node3D.new()
		pod.position = Vector3(side * 0.20, 0.37, 0.14)
		pod.rotation_degrees = Vector3(-18, side * 18, side * -20)
		head.add_child(pod)
		_add_part(pod, HighPolyMeshKit.make_beveled_box(Vector3(0.14, 0.085, 0.14), 0.026), mat_red, Vector3.ZERO)
		_add_part(pod, HighPolyMeshKit.make_beveled_box(Vector3(0.115, 0.058, 0.03), 0.012), mat_dark_grey, Vector3(0.0, 0.0, 0.062))
		# Dual glowing white LED headlamp dots inside each red pod
		_add_part(pod, _sphere(0.022, 12, 8), mat_led, Vector3(-0.028, 0.0, 0.074))
		_add_part(pod, _sphere(0.022, 12, 8), mat_led, Vector3(0.028, 0.0, 0.074))

	# --- JEBEDIAH'S KERBAL HEAD INSIDE THE HELMET ---
	# Tall rounded cylindrical lime-green Kerbal head
	_add_part(head, _capsule(0.205, 0.56, 22, 12), mat_kerbal, Vector3(0.0, -0.02, -0.01), Vector3.ZERO, Vector3(1.0, 1.0, 0.94))
	# Messy chestnut-brown hair tuft on top
	_add_part(head, _sphere(0.21, 18, 12), mat_hair, Vector3(0.0, 0.19, -0.03), Vector3.ZERO, Vector3(1.03, 0.66, 1.02))
	for i in range(6):
		var hx := lerpf(-0.12, 0.12, float(i) / 5.0)
		var hy := 0.25 + 0.025 * sin(float(i) * 1.7)
		_add_part(head, HighPolyMeshKit.make_horn(0.038, 0.11, 0.25, 10), mat_hair, Vector3(hx, hy, 0.04), Vector3(22, hx * 60.0, -hx * 90.0))

	# Huge bulging glossy white eyeballs (slightly asymmetric for classic Jeb charm!)
	_add_part(head, _sphere(0.086, 18, 12), mat_white_eye, Vector3(-0.098, -0.02, 0.175), Vector3.ZERO, Vector3(0.96, 1.06, 0.85))
	_add_part(head, _sphere(0.092, 18, 12), mat_white_eye, Vector3(0.102, -0.012, 0.175), Vector3.ZERO, Vector3(1.0, 1.08, 0.85))
	# Tiny black pupils + glossy catchlights
	_add_part(head, _sphere(0.022, 12, 8), mat_black, Vector3(-0.102, -0.022, 0.246))
	_add_part(head, _sphere(0.022, 12, 8), mat_black, Vector3(0.106, -0.014, 0.250))
	_add_part(head, _sphere(0.008, 8, 6), mat_led, Vector3(-0.094, -0.012, 0.264))
	_add_part(head, _sphere(0.008, 8, 6), mat_led, Vector3(0.114, -0.004, 0.268))

	# Wide ecstatic open-mouth toothy grin
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.24, 0.115, 0.09), 0.032), mat_mouth_in, Vector3(0.0, -0.155, 0.165), Vector3(8, 0, 0))
	# Bright white upper teeth strip
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.205, 0.032, 0.04), 0.008), mat_white_eye, Vector3(0.0, -0.118, 0.202))
	# Happy curved red tongue
	_add_part(head, _sphere(0.068, 14, 10), mat_tongue, Vector3(0.0, -0.188, 0.192), Vector3.ZERO, Vector3(1.35, 0.45, 0.72))

	# Curved semi-transparent dark-tinted glass visor (added last for clean alpha sorting)
	_add_part(head, _make_visor_dome(0.432, 0.92), mat_visor, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, "GlassVisor")

	return root


# ==============================================================================
# 2. LONG JOHN SILVER (Tim Curry Muppet Treasure Island Pirate, ~2.15m tall)
# ==============================================================================

static func _build_long_john_silver() -> Node3D:
	var root := Node3D.new()
	root.name = "LongJohnSilver"

	var anim := Node3D.new()
	anim.name = "AnimRoot"
	root.add_child(anim)

	# Materials
	var mat_skin := _mat(Color(0.84, 0.65, 0.54), 0.56, 0.0)
	var mat_crimson := _mat(Color(0.58, 0.09, 0.11), 0.78, 0.02)
	var mat_crimson_dark := _mat(Color(0.42, 0.06, 0.08), 0.82, 0.02)
	var mat_leather := PropPBRMaterials.get_bark_mat(Color(0.46, 0.30, 0.18), 0.78)
	var mat_boot := _mat(Color(0.22, 0.14, 0.09), 0.46, 0.08)
	var mat_breeches := _mat(Color(0.16, 0.17, 0.22), 0.82, 0.02)
	var mat_peg_wood := PropPBRMaterials.get_bark_mat(Color(0.62, 0.44, 0.26), 0.88)
	var mat_bandana := _mat(Color(0.36, 0.25, 0.19), 0.85, 0.02)
	var mat_hair := _mat(Color(0.10, 0.07, 0.06), 0.65, 0.04)
	var mat_gold := PropPBRMaterials.get_metal_mat(Color(0.95, 0.76, 0.24), 0.90, 0.34)
	var mat_iron := PropPBRMaterials.get_metal_mat(Color(0.16, 0.17, 0.20), 0.82, 0.44)
	var mat_lace := _mat(Color(0.68, 0.54, 0.36), 0.82, 0.0)
	var mat_eye_white := _mat(Color(0.96, 0.95, 0.93), 0.18, 0.0)
	var mat_iris := _mat(Color(0.18, 0.11, 0.07), 0.12, 0.0)
	var mat_lips := _mat(Color(0.66, 0.36, 0.34), 0.48, 0.0)

	# --- LEFT LEG (+X): BREECHES + TALL CUFFED PIRATE BOOT (y = 0.0 to 0.94) ---
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.16, 0.045, 0.30), 0.015), mat_boot, Vector3(0.16, 0.023, 0.04))
	_add_part(anim, _sphere(0.082, 16, 10), mat_boot, Vector3(0.16, 0.082, 0.10), Vector3.ZERO, Vector3(0.95, 0.72, 1.32))
	_add_part(anim, _cyl(0.094, 0.076, 0.46, 18), mat_boot, Vector3(0.16, 0.27, 0.0))
	# Flared folded leather boot cuff + brass buckle
	_add_part(anim, _cyl(0.118, 0.102, 0.13, 18), mat_leather, Vector3(0.16, 0.48, 0.0))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.055, 0.048, 0.025), 0.006), mat_gold, Vector3(0.16, 0.48, 0.11))
	# Dark pirate breeches thigh
	_add_part(anim, _capsule(0.112, 0.44, 16, 8), mat_breeches, Vector3(0.155, 0.72, 0.0))

	# --- RIGHT LEG (-X): CARVED WOODEN PEG-LEG (y = 0.0 to 0.94) ---
	# Iron-shod tip touching y = 0.0
	_add_part(anim, _cyl(0.036, 0.028, 0.075, 14), mat_iron, Vector3(-0.16, 0.038, 0.0))
	# Carved lathe-turned wooden peg shaft + decorative rings
	_add_part(anim, _cyl(0.056, 0.034, 0.48, 16), mat_peg_wood, Vector3(-0.16, 0.31, 0.0))
	_add_part(anim, HighPolyMeshKit.make_torus(0.048, 0.012, 16, 8), mat_peg_wood, Vector3(-0.16, 0.24, 0.0))
	_add_part(anim, HighPolyMeshKit.make_torus(0.056, 0.014, 16, 8), mat_peg_wood, Vector3(-0.16, 0.42, 0.0))
	# Leather knee-cup socket + brass-buckled straps
	_add_part(anim, _cyl(0.105, 0.068, 0.18, 16), mat_leather, Vector3(-0.16, 0.56, 0.0))
	_add_part(anim, HighPolyMeshKit.make_torus(0.098, 0.015, 16, 8), mat_boot, Vector3(-0.16, 0.60, 0.0))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.045, 0.038, 0.022), 0.005), mat_gold, Vector3(-0.16, 0.60, 0.10))
	# Upper right thigh breeches
	_add_part(anim, _capsule(0.112, 0.36, 16, 8), mat_breeches, Vector3(-0.155, 0.76, 0.0))

	# --- TORSO: BILLOWING CRIMSON SHIRT + LEATHER WAISTCOAT + PIRATE SASH ---
	# Pelvis & wide crimson pirate sash
	_add_part(anim, _sphere(0.22, 18, 12), mat_breeches, Vector3(0.0, 0.88, 0.0), Vector3.ZERO, Vector3(1.18, 0.65, 0.88))
	_add_part(anim, _cyl(0.255, 0.268, 0.17, 22), mat_crimson_dark, Vector3(0.0, 0.96, 0.0), Vector3.ZERO, Vector3(1.04, 1.0, 0.84))
	# Trailing sash tails hanging on left hip
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.085, 0.36, 0.03), 0.01), mat_crimson, Vector3(0.25, 0.78, 0.06), Vector3(6, 12, 10))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.065, 0.28, 0.026), 0.008), mat_crimson_dark, Vector3(0.23, 0.80, 0.09), Vector3(10, 20, 14))
	# Heavy leather belt + ornate gold belt buckle
	_add_part(anim, HighPolyMeshKit.make_torus(0.258, 0.028, 24, 10), mat_boot, Vector3(0.0, 0.98, 0.0), Vector3.ZERO, Vector3(1.04, 1.0, 0.85))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.13, 0.105, 0.042), 0.012), mat_gold, Vector3(0.0, 0.98, 0.22))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.075, 0.055, 0.048), 0.006), mat_boot, Vector3(0.0, 0.98, 0.222))

	# Billowing crimson linen pirate shirt torso
	_add_part(anim, _capsule(0.235, 0.64, 22, 10), mat_crimson, Vector3(0.0, 1.28, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.86))
	# Open V-neck skin chest + crisscrossed leather collar laces
	_add_part(anim, _sphere(0.11, 14, 10), mat_skin, Vector3(0.0, 1.50, 0.145), Vector3.ZERO, Vector3(0.75, 1.05, 0.55))
	for i in range(3):
		var ly := 1.44 + float(i) * 0.036
		_add_part(anim, _cyl(0.007, 0.007, 0.10, 8), mat_lace, Vector3(0.0, ly, 0.195), Vector3(0, 0, 72))
		_add_part(anim, _cyl(0.007, 0.007, 0.10, 8), mat_lace, Vector3(0.0, ly, 0.195), Vector3(0, 0, -72))

	# Tailored brown leather waistcoat panels (open at front) + brass buttons
	for side: float in [-1.0, 1.0]:
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.17, 0.54, 0.24), 0.035), mat_leather, Vector3(side * 0.175, 1.28, 0.03), Vector3(0, side * -12, side * -4))
		# Flared waistcoat lapel
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.08, 0.34, 0.05), 0.012), mat_leather, Vector3(side * 0.125, 1.38, 0.17), Vector3(-6, side * -18, side * 10))
		# 4 brass buttons down each side
		for b in range(4):
			_add_part(anim, _sphere(0.016, 10, 8), mat_gold, Vector3(side * 0.105, 1.12 + float(b) * 0.095, 0.20))
	# Waistcoat back panel
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.42, 0.54, 0.12), 0.03), mat_leather, Vector3(0.0, 1.28, -0.14))

	# --- RIGHT ARM (-X): TIM CURRY ICONIC "SHHH!" FINGER TO LIPS ---
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.31, 1.50, 0.02)
	anim.add_child(right_arm)
	# Billowing crimson puffy upper sleeve
	_add_part(right_arm, _sphere(0.135, 16, 10), mat_crimson, Vector3(-0.02, -0.05, 0.04), Vector3.ZERO, Vector3(1.0, 1.18, 1.0))
	_add_part(right_arm, _capsule(0.105, 0.32, 16, 8), mat_crimson, Vector3(0.02, -0.16, 0.14), Vector3(58, 14, -20))
	# Forearm raised inward toward mouth + ruffled crimson wrist cuff
	_add_part(right_arm, _capsule(0.092, 0.30, 16, 8), mat_crimson, Vector3(0.16, -0.03, 0.24), Vector3(-28, 16, -48))
	_add_part(right_arm, HighPolyMeshKit.make_torus(0.068, 0.022, 16, 8), mat_crimson_dark, Vector3(0.24, 0.09, 0.25), Vector3(12, 0, -25))
	# Sculpted fleshy "Shhh!" hand right in front of his lips
	var shh_hand := Node3D.new()
	shh_hand.position = Vector3(0.29, 0.17, 0.25)
	right_arm.add_child(shh_hand)
	_add_part(shh_hand, _sphere(0.056, 14, 10), mat_skin, Vector3.ZERO, Vector3.ZERO, Vector3(0.95, 1.12, 0.82))
	# Curled fingers (middle, ring, pinky) + thumb
	for f in range(3):
		_add_part(shh_hand, _capsule(0.015, 0.055, 10, 6), mat_skin, Vector3(-0.028 + float(f) * 0.022, -0.01, 0.035), Vector3(78, 0, 0))
	_add_part(shh_hand, _capsule(0.017, 0.06, 10, 6), mat_skin, Vector3(0.042, 0.005, 0.02), Vector3(32, 0, 38))
	# Extended vertical "Shhh!" index finger pressed to lips!
	_add_part(shh_hand, _capsule(0.0155, 0.125, 12, 6), mat_skin, Vector3(0.012, 0.095, -0.005), Vector3(-6, 0, -4))

	# --- LEFT ARM (+X): CRADLING BRASS-RINGED CANNONBALL ("PropNode") ---
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.31, 1.50, 0.02)
	anim.add_child(left_arm)
	_add_part(left_arm, _sphere(0.135, 16, 10), mat_crimson, Vector3(0.02, -0.05, 0.02), Vector3.ZERO, Vector3(1.0, 1.18, 1.0))
	_add_part(left_arm, _capsule(0.10, 0.34, 16, 8), mat_crimson, Vector3(0.06, -0.22, 0.06), Vector3(16, 0, 12))
	_add_part(left_arm, _capsule(0.088, 0.28, 16, 8), mat_crimson, Vector3(0.04, -0.34, 0.20), Vector3(72, -18, 6))
	_add_part(left_arm, HighPolyMeshKit.make_torus(0.064, 0.020, 16, 8), mat_crimson_dark, Vector3(0.01, -0.36, 0.30), Vector3(82, 0, 0))
	_add_part(left_arm, _sphere(0.056, 14, 10), mat_skin, Vector3(-0.01, -0.36, 0.34), Vector3.ZERO, Vector3(1.05, 0.9, 1.15))

	# Gleaming black cast-iron brass-ringed cannonball tucked in his left arm
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(-0.02, -0.26, 0.26)
	left_arm.add_child(prop_node)
	_add_part(prop_node, _sphere(0.155, 22, 14), mat_iron, Vector3.ZERO)
	_add_part(prop_node, HighPolyMeshKit.make_torus(0.155, 0.010, 22, 8), mat_iron, Vector3.ZERO)
	_add_part(prop_node, _cyl(0.036, 0.042, 0.035, 14), mat_gold, Vector3(0.0, 0.152, 0.0))
	_add_part(prop_node, HighPolyMeshKit.make_torus(0.042, 0.011, 16, 8), mat_gold, Vector3(0.0, 0.195, 0.0), Vector3(90, 0, 0))

	# --- TIM CURRY HEAD ("Head") ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.62, 0.01)
	anim.add_child(head)

	# Neck & sculpted expressive face
	_add_part(head, _cyl(0.082, 0.095, 0.14, 16), mat_skin, Vector3(0.0, 0.04, 0.0))
	_add_part(head, _sphere(0.168, 22, 14), mat_skin, Vector3(0.0, 0.21, 0.01), Vector3.ZERO, Vector3(0.94, 1.16, 0.98))
	# Sculpted nose, cheekbones, chin, ears + gold pirate hoop earring
	_add_part(head, _capsule(0.028, 0.075, 12, 6), mat_skin, Vector3(0.0, 0.20, 0.172), Vector3(-16, 0, 0))
	for side: float in [-1.0, 1.0]:
		_add_part(head, _sphere(0.044, 12, 8), mat_skin, Vector3(side * 0.158, 0.20, 0.0), Vector3.ZERO, Vector3(0.45, 1.0, 0.72))
	_add_part(head, HighPolyMeshKit.make_torus(0.028, 0.006, 14, 6), mat_gold, Vector3(0.168, 0.155, 0.01), Vector3(0, 90, 0))

	# Mischievous wide theatrical eyes + thick arched black eyebrows (one raised higher!)
	for side: float in [-1.0, 1.0]:
		_add_part(head, _sphere(0.032, 14, 10), mat_eye_white, Vector3(side * 0.062, 0.245, 0.142), Vector3.ZERO, Vector3(1.12, 0.88, 0.72))
		_add_part(head, _sphere(0.017, 12, 8), mat_iris, Vector3(side * 0.060, 0.246, 0.162))
		_add_part(head, _sphere(0.006, 8, 6), mat_eye_white, Vector3(side * 0.066, 0.252, 0.175))
	# Thick dramatically arched black eyebrows (Tim Curry signature!)
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.082, 0.024, 0.026), 0.007), mat_hair, Vector3(-0.064, 0.295, 0.148), Vector3(0, -14, 16))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.084, 0.024, 0.026), 0.007), mat_hair, Vector3(0.066, 0.306, 0.148), Vector3(0, 14, -22))

	# Dark mustache, pursed sly lips, and trimmed dark goatee/beard
	_add_part(head, _capsule(0.020, 0.095, 12, 6), mat_hair, Vector3(-0.034, 0.148, 0.158), Vector3(0, 18, 76))
	_add_part(head, _capsule(0.020, 0.095, 12, 6), mat_hair, Vector3(0.034, 0.148, 0.158), Vector3(0, -18, -76))
	_add_part(head, _sphere(0.032, 12, 8), mat_lips, Vector3(0.0, 0.125, 0.156), Vector3.ZERO, Vector3(1.35, 0.58, 0.65))
	# Goatee & jawline beard framing chin
	_add_part(head, _sphere(0.092, 16, 10), mat_hair, Vector3(0.0, 0.088, 0.102), Vector3.ZERO, Vector3(1.06, 0.85, 0.92))
	for side: float in [-1.0, 1.0]:
		_add_part(head, _capsule(0.036, 0.16, 12, 6), mat_hair, Vector3(side * 0.115, 0.145, 0.065), Vector3(24, side * 22, side * 12))

	# Weathered brown bandana headwrap + folded brow band + trailing tails
	_add_part(head, _sphere(0.178, 22, 14), mat_bandana, Vector3(0.0, 0.275, -0.01), Vector3(-14, 0, 0), Vector3(1.02, 0.86, 1.06))
	_add_part(head, HighPolyMeshKit.make_torus(0.162, 0.034, 22, 10), mat_bandana, Vector3(0.0, 0.305, 0.01), Vector3(-18, 0, 0))
	# Bandana knot + trailing cloth tails behind neck
	_add_part(head, _sphere(0.048, 12, 8), mat_bandana, Vector3(-0.08, 0.26, -0.17))
	_add_part(head, _make_wavy_lock(0.30, 0.034, 0.016, 0.022, 1.6, 0.4), mat_bandana, Vector3(-0.09, 0.25, -0.18), Vector3(14, 0, -16))
	_add_part(head, _make_wavy_lock(0.24, 0.028, 0.012, 0.020, 1.8, 1.9), mat_bandana, Vector3(-0.05, 0.24, -0.19), Vector3(18, 0, -6))

	# Curly dark pirate ringlets framing both sides of face onto shoulders
	for side: float in [-1.0, 1.0]:
		for k in range(3):
			var z_off := 0.04 - float(k) * 0.065
			var lock_len := 0.34 + float(k) * 0.04
			_add_part(
				head,
				_make_wavy_lock(lock_len, 0.030, 0.014, 0.028, 3.2, float(k) * 1.4 + side),
				mat_hair,
				Vector3(side * (0.145 + float(k) * 0.008), 0.25, z_off),
				Vector3(6, 0, side * -8)
			)

	return root


# ==============================================================================
# 3. TAZERFACE 4:20 (Sons of the Forest Creepy-Armor Guitar Man, ~2.12m tall)
# ==============================================================================

static func _build_tazerface_420() -> Node3D:
	var root := Node3D.new()
	root.name = "Tazerface420"

	var anim := Node3D.new()
	anim.name = "AnimRoot"
	root.add_child(anim)

	# Materials
	var mat_creepy := _mat(Color(0.56, 0.35, 0.37), 0.38, 0.04, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.32)
	var mat_creepy_dark := _mat(Color(0.43, 0.25, 0.29), 0.44, 0.04, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.22)
	var mat_blood := _mat(Color(0.44, 0.07, 0.07), 0.30, 0.06, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.5)
	var mat_shirt := _mat(Color(0.92, 0.93, 0.94), 0.72, 0.0)
	var mat_pants := _mat(Color(0.16, 0.16, 0.18), 0.84, 0.02)
	var mat_bone := _mat(Color(0.84, 0.80, 0.70), 0.62, 0.02)
	var mat_blue_tape := _mat(Color(0.10, 0.42, 0.88), 0.32, 0.04)
	var mat_skin := _mat(Color(0.74, 0.58, 0.50), 0.62, 0.0)
	var mat_dark_socket := _mat(Color(0.10, 0.06, 0.06), 0.82, 0.0)
	var mat_teeth := _mat(Color(0.92, 0.89, 0.82), 0.32, 0.0)
	# Guitar & flashlight materials
	var mat_guitar_black := _mat(Color(0.08, 0.08, 0.10), 0.16, 0.18, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.85)
	var mat_guitar_burst := _mat(Color(0.46, 0.22, 0.08), 0.22, 0.10, Color(0, 0, 0, 0), 0.0, 1.0, false, 0.7)
	var mat_maple := PropPBRMaterials.get_siding_mat(Color(0.88, 0.72, 0.48), 0.72)
	var mat_chrome := PropPBRMaterials.get_metal_mat(Color(0.88, 0.90, 0.94), 0.94, 0.24)
	var mat_flash_body := PropPBRMaterials.get_metal_mat(Color(0.13, 0.14, 0.16), 0.62, 0.62)
	var mat_flash_led := _mat(Color(1.0, 0.99, 0.92), 0.10, 0.0, Color(1.0, 0.98, 0.88), 4.0)
	var mat_green_led := _mat(Color(0.18, 0.95, 0.34), 0.20, 0.0, Color(0.18, 0.95, 0.34), 2.5)
	var mat_beam := _mat(Color(0.96, 0.98, 1.0), 0.9, 0.0, Color(0.92, 0.96, 1.0), 0.8, 0.14, true)

	# --- BOOTS & LEGS (y = 0.0 to 0.94) ---
	for side: float in [-1.0, 1.0]:
		var lx := side * 0.165
		_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.165, 0.055, 0.29), 0.018), mat_pants, Vector3(lx, 0.028, 0.035))
		_add_part(anim, _capsule(0.082, 0.22, 14, 6), mat_pants, Vector3(lx, 0.12, 0.0))

	# RIGHT LEG (-X): Wrapped in fleshy mutant-skin Creepy Armor plates
	_add_part(anim, _capsule(0.108, 0.78, 16, 8), mat_creepy, Vector3(-0.165, 0.54, 0.0))
	for i in range(4):
		var oy := 0.26 + float(i) * 0.18
		_add_part(
			anim,
			HighPolyMeshKit.make_sculpted_rock(0.115, i + 3, Vector3(1.05, 1.15, 1.05), 12, 8),
			mat_creepy if (i % 2 == 0) else mat_creepy_dark,
			Vector3(-0.165 + (0.015 if i % 2 == 0 else -0.015), oy, 0.03)
		)

	# LEFT LEG (+X): Dark tactical pants + Bone-Splint Armor tied with BRIGHT BLUE TAPE!
	_add_part(anim, _capsule(0.098, 0.78, 16, 8), mat_pants, Vector3(0.165, 0.54, 0.0))
	# 6 vertical bleached bone splints around shin/thigh
	for b in range(6):
		var ang := (float(b) / 6.0) * TAU + 0.3
		var bx := 0.165 + cos(ang) * 0.105
		var bz := sin(ang) * 0.105
		var by := 0.44 + (0.04 if b % 2 == 0 else -0.03)
		_add_part(anim, _cyl(0.017, 0.019, 0.34, 10), mat_bone, Vector3(bx, by, bz), Vector3(0, 0, cos(ang) * 6.0))
		_add_part(anim, _sphere(0.026, 10, 8), mat_bone, Vector3(bx, by + 0.17, bz))
		_add_part(anim, _sphere(0.025, 10, 8), mat_bone, Vector3(bx, by - 0.17, bz))
	# Two bright electric-blue duct-tape bands binding the bone armor!
	_add_part(anim, _cyl(0.128, 0.128, 0.055, 18), mat_blue_tape, Vector3(0.165, 0.34, 0.0))
	_add_part(anim, _cyl(0.132, 0.130, 0.055, 18), mat_blue_tape, Vector3(0.165, 0.52, 0.0))

	# --- TORSO: CRISP WHITE DRESS SHIRT + LAYERED ORGANIC CREEPY ARMOR ---
	# Inner dark jacket + white shirt hem peeking out at waist
	_add_part(anim, _capsule(0.225, 0.66, 20, 10), mat_pants, Vector3(0.0, 1.26, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.88))
	_add_part(anim, _cyl(0.235, 0.252, 0.11, 20), mat_shirt, Vector3(0.0, 0.94, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.86))
	# Crisp white folded dress-shirt collar + dark tie peeking at throat!
	_add_part(anim, _cyl(0.118, 0.132, 0.09, 18), mat_shirt, Vector3(0.0, 1.56, 0.03))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.065, 0.055, 0.045), 0.008), mat_shirt, Vector3(-0.055, 1.54, 0.125), Vector3(12, -20, 18))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.065, 0.055, 0.045), 0.008), mat_shirt, Vector3(0.055, 1.54, 0.125), Vector3(12, 20, -18))
	_add_part(anim, HighPolyMeshKit.make_beveled_box(Vector3(0.036, 0.12, 0.026), 0.006), mat_pants, Vector3(0.0, 1.49, 0.145))

	# Layered organic fleshy-pink/mauve Creepy Armor slabs draped across chest & shoulders
	_add_part(anim, HighPolyMeshKit.make_sculpted_rock(0.24, 1, Vector3(1.38, 1.15, 0.92), 14, 10), mat_creepy, Vector3(0.0, 1.24, 0.03))
	# Diagonal draped fleshy shawl folds across upper chest (signature silhouette from screenshot!)
	_add_part(anim, _capsule(0.115, 0.56, 16, 8), mat_creepy, Vector3(-0.04, 1.40, 0.14), Vector3(14, 10, 56))
	_add_part(anim, _capsule(0.110, 0.54, 16, 8), mat_creepy_dark, Vector3(0.05, 1.38, 0.12), Vector3(12, -10, -54))
	# Bulky mutant-flesh shoulder pauldrons
	_add_part(anim, HighPolyMeshKit.make_sculpted_rock(0.17, 4, Vector3(1.18, 0.95, 1.05), 12, 8), mat_creepy, Vector3(-0.32, 1.52, 0.0))
	_add_part(anim, HighPolyMeshKit.make_sculpted_rock(0.17, 7, Vector3(1.18, 0.95, 1.05), 12, 8), mat_creepy_dark, Vector3(0.32, 1.52, 0.0))
	# Back fleshy hump
	_add_part(anim, HighPolyMeshKit.make_sculpted_rock(0.22, 5, Vector3(1.22, 1.25, 0.78), 12, 8), mat_creepy_dark, Vector3(0.0, 1.32, -0.14))

	# --- RIGHT ARM (-X): ARMORED STRUMMING ARM ---
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(-0.34, 1.48, 0.02)
	anim.add_child(right_arm)
	_add_part(right_arm, HighPolyMeshKit.make_sculpted_rock(0.12, 2, Vector3(0.88, 1.45, 0.88), 12, 8), mat_creepy, Vector3(-0.05, -0.16, 0.06), Vector3(18, 0, 14))
	_add_part(right_arm, HighPolyMeshKit.make_sculpted_rock(0.105, 6, Vector3(0.85, 1.42, 0.85), 12, 8), mat_creepy_dark, Vector3(0.06, -0.34, 0.22), Vector3(62, -26, -38))
	# Grimy bloody strumming hand near guitar pickups
	_add_part(right_arm, _sphere(0.058, 14, 10), mat_blood, Vector3(0.22, -0.39, 0.34), Vector3.ZERO, Vector3(1.12, 0.85, 1.18))

	# --- LEFT ARM (+X): RAISED HOLDING TACTICAL FLASHLIGHT ---
	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(0.34, 1.48, 0.02)
	anim.add_child(left_arm)
	_add_part(left_arm, HighPolyMeshKit.make_sculpted_rock(0.115, 8, Vector3(0.86, 1.40, 0.86), 12, 8), mat_creepy, Vector3(0.06, -0.06, 0.04), Vector3(24, 0, -48))
	_add_part(left_arm, HighPolyMeshKit.make_sculpted_rock(0.10, 9, Vector3(0.82, 1.38, 0.82), 12, 8), mat_creepy_dark, Vector3(0.12, 0.14, 0.14), Vector3(-24, 0, 18))
	_add_part(left_arm, _sphere(0.054, 14, 10), mat_skin, Vector3(0.06, 0.26, 0.20))

	# Tactical matte-black Flashlight raised in left hand
	var flash := Node3D.new()
	flash.name = "Flashlight"
	flash.position = Vector3(0.05, 0.28, 0.22)
	flash.rotation_degrees = Vector3(-4, 14, 0)
	left_arm.add_child(flash)
	# Ribbed matte-black barrel + flared head bezel + green battery LED
	_add_part(flash, _cyl(0.032, 0.030, 0.28, 16), mat_flash_body, Vector3(0.0, 0.0, 0.0), Vector3(90, 0, 0))
	_add_part(flash, _cyl(0.048, 0.034, 0.075, 16), mat_flash_body, Vector3(0.0, 0.0, 0.16), Vector3(90, 0, 0))
	_add_part(flash, HighPolyMeshKit.make_beveled_box(Vector3(0.012, 0.018, 0.04), 0.003), mat_green_led, Vector3(0.030, 0.012, 0.02))
	# Bright glowing white lens + soft translucent light cone
	_add_part(flash, _cyl(0.040, 0.040, 0.012, 16), mat_flash_led, Vector3(0.0, 0.0, 0.198), Vector3(90, 0, 0))
	_add_part(flash, _cyl(0.24, 0.042, 0.85, 18), mat_beam, Vector3(0.0, 0.0, 0.62), Vector3(90, 0, 0))

	# --- ELECTRIC GUITAR ("PropNode", slung diagonally across chest/hips) ---
	var guitar := Node3D.new()
	guitar.name = "PropNode"
	guitar.position = Vector3(-0.08, 1.08, 0.28)
	guitar.rotation_degrees = Vector3(-10, -14, 18)
	anim.add_child(guitar)
	# Contoured sunburst rim + glossy black cutaway body + pickguard
	_add_part(guitar, _make_guitar_body(0.052), mat_guitar_burst, Vector3.ZERO)
	_add_part(guitar, _make_guitar_body(0.056), mat_guitar_black, Vector3(0.0, 0.0, 0.002), Vector3.ZERO, Vector3(0.88, 0.88, 1.0))
	# Chrome bridge, twin pickups, 2 chrome tone/volume knobs
	_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.052, 0.092, 0.016), 0.004), mat_chrome, Vector3(-0.11, 0.0, 0.030))
	_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.032, 0.086, 0.018), 0.004), mat_chrome, Vector3(-0.03, 0.0, 0.032))
	_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.030, 0.082, 0.018), 0.004), mat_chrome, Vector3(0.06, 0.0, 0.032))
	_add_part(guitar, _cyl(0.014, 0.014, 0.022, 12), mat_chrome, Vector3(-0.07, -0.095, 0.034), Vector3(90, 0, 0))
	_add_part(guitar, _cyl(0.014, 0.014, 0.022, 12), mat_chrome, Vector3(-0.01, -0.105, 0.034), Vector3(90, 0, 0))
	# Long fretted maple neck extending to +X
	_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.58, 0.058, 0.026), 0.006), mat_maple, Vector3(0.41, 0.0, 0.014))
	# Metallic fret wires + thin guitar strings
	for f in range(8):
		var fx := 0.16 + float(f) * 0.068
		_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.005, 0.056, 0.006), 0.002), mat_chrome, Vector3(fx, 0.0, 0.029))
	for s in range(4):
		var sy := lerpf(-0.018, 0.018, float(s) / 3.0)
		_add_part(guitar, _cyl(0.0018, 0.0018, 0.80, 6), mat_chrome, Vector3(0.29, sy, 0.033), Vector3(0, 0, 90))
	# Angled maple headstock + 6 chrome tuning pegs
	_add_part(guitar, HighPolyMeshKit.make_beveled_box(Vector3(0.16, 0.088, 0.024), 0.008), mat_maple, Vector3(0.76, 0.012, 0.008), Vector3(0, 6, 8))
	for p in range(6):
		var px := 0.70 + float(p) * 0.023
		_add_part(guitar, _cyl(0.007, 0.007, 0.036, 8), mat_chrome, Vector3(px, 0.062, 0.010))

	# --- HEAD: BULKY MUTANT-FLESH HOOD WITH RECESSED EYE CUTOUTS & SHOUTING MOUTH ("Head") ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 1.63, 0.02)
	anim.add_child(head)

	# Inner human face (pale skin, recessed dark eye cutouts, shouting open mouth with teeth)
	_add_part(head, _sphere(0.145, 18, 12), mat_skin, Vector3(0.0, 0.20, 0.02), Vector3.ZERO, Vector3(0.92, 1.12, 0.96))
	for side: float in [-1.0, 1.0]:
		_add_part(head, _sphere(0.036, 12, 8), mat_dark_socket, Vector3(side * 0.056, 0.23, 0.132), Vector3.ZERO, Vector3(1.15, 0.82, 0.6))
		_add_part(head, _sphere(0.016, 10, 8), mat_shirt, Vector3(side * 0.056, 0.23, 0.150))
		_add_part(head, _sphere(0.008, 8, 6), mat_dark_socket, Vector3(side * 0.056, 0.23, 0.163))
	# Shouting open mouth with visible upper teeth
	_add_part(head, _sphere(0.040, 12, 8), mat_dark_socket, Vector3(0.0, 0.125, 0.138), Vector3.ZERO, Vector3(1.18, 0.82, 0.6))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.062, 0.018, 0.02), 0.004), mat_teeth, Vector3(0.0, 0.142, 0.154))

	# Grotesque bulky organic mutant-flesh hood wrapping around the head (leaving face cutout)
	_add_part(head, HighPolyMeshKit.make_sculpted_rock(0.185, 2, Vector3(1.12, 1.24, 1.12), 14, 10), mat_creepy, Vector3(0.0, 0.24, -0.05))
	_add_part(head, HighPolyMeshKit.make_sculpted_rock(0.135, 5, Vector3(1.28, 0.82, 1.05), 12, 8), mat_creepy_dark, Vector3(0.0, 0.37, 0.03))
	for side: float in [-1.0, 1.0]:
		_add_part(head, HighPolyMeshKit.make_sculpted_rock(0.115, int(side + 4), Vector3(0.88, 1.32, 1.02), 12, 8), mat_creepy, Vector3(side * 0.145, 0.21, 0.04))
	# Fleshy chin cowl rim underneath shouting mouth
	_add_part(head, HighPolyMeshKit.make_sculpted_rock(0.095, 8, Vector3(1.38, 0.62, 0.92), 12, 8), mat_creepy_dark, Vector3(0.0, 0.065, 0.09))

	return root


# ==============================================================================
# 4. HEX-HEAD GLITCH (Floating Surreal Emblem, centered at y = 1.60m)
# ==============================================================================

static func _build_hex_head_glitch() -> Node3D:
	var root := Node3D.new()
	root.name = "HexHeadGlitch"

	var anim := Node3D.new()
	anim.name = "AnimRoot"
	anim.position = Vector3(0.0, 1.60, 0.0)
	root.add_child(anim)

	# Materials
	var mat_hex_outer := PropPBRMaterials.get_metal_mat(Color(0.16, 0.17, 0.19), 0.55, 0.55)
	var mat_hex_mid := PropPBRMaterials.get_metal_mat(Color(0.32, 0.34, 0.38), 0.65, 0.42)
	var mat_hex_inner := PropPBRMaterials.get_metal_mat(Color(0.56, 0.58, 0.62), 0.78, 0.30)
	var mat_poster_orange := _mat(Color(0.86, 0.30, 0.13), 0.34, 0.06, Color(0.70, 0.18, 0.06), 0.18, 1.0, false, 0.45)
	var mat_poster_shadow := _mat(Color(0.38, 0.10, 0.05), 0.52, 0.04)
	var mat_specular_band := _mat(Color(0.92, 0.94, 0.96), 0.10, 0.48, Color(0.86, 0.90, 0.95), 0.32, 1.0, false, 0.92)
	var mat_dread_black := _mat(Color(0.05, 0.05, 0.06), 0.36, 0.10)
	var mat_dread_silver := _mat(Color(0.76, 0.79, 0.84), 0.18, 0.62, Color(0.65, 0.70, 0.78), 0.22)
	var mat_eye_white := _mat(Color(0.98, 0.98, 1.0), 0.10, 0.0, Color(0.95, 0.96, 1.0), 0.35)
	var mat_black := _mat(Color(0.02, 0.02, 0.03), 0.15, 0.05)

	# --- 3 LAYERED CONCENTRIC BEVELED HEXAGONAL FRAMES ("HaloRings") ---
	var halo_rings := Node3D.new()
	halo_rings.name = "HaloRings"
	halo_rings.position = Vector3(0.0, -0.08, -0.18)
	anim.add_child(halo_rings)

	var ring0 := _add_part(halo_rings, _make_beveled_hex_frame(0.96, 0.74, 0.075, 0.018), mat_hex_outer, Vector3(0.0, 0.0, -0.12), Vector3.ZERO, Vector3.ONE, "Ring0")
	var ring1 := _add_part(halo_rings, _make_beveled_hex_frame(0.73, 0.53, 0.085, 0.018), mat_hex_mid, Vector3(0.0, 0.0, -0.04), Vector3.ZERO, Vector3.ONE, "Ring1")
	var ring2 := _add_part(halo_rings, _make_beveled_hex_frame(0.52, 0.34, 0.095, 0.016), mat_hex_inner, Vector3(0.0, 0.0, 0.04), Vector3.ZERO, Vector3.ONE, "Ring2")
	# Subtle inner glowing backdrop core inside Ring2
	_add_part(ring2, _cyl(0.36, 0.36, 0.035, 6), mat_hex_outer, Vector3(0.0, 0.0, -0.02), Vector3(90, 0, 0))
	# Keep references used cleanly
	ring0.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	ring1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# --- SCULPTED POSTERIZED ORANGE-RED HEAD ("Head") ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.08, 0.06)
	anim.add_child(head)

	# Silver silhouette outline halo hugging the back of the head (iconic sticker/emblem look)
	_add_part(head, _sphere(0.415, 22, 14), mat_specular_band, Vector3(0.0, 0.0, -0.07), Vector3.ZERO, Vector3(0.94, 1.24, 0.52))
	# Main sculpted posterized orange-red head
	_add_part(head, _sphere(0.38, 24, 16), mat_poster_orange, Vector3.ZERO, Vector3.ZERO, Vector3(0.92, 1.20, 0.88))
	# Tapered lower jaw & chin
	_add_part(head, _sphere(0.24, 18, 12), mat_poster_orange, Vector3(0.0, -0.25, 0.04), Vector3.ZERO, Vector3(0.96, 1.05, 0.92))
	# Sculpted prominent nose bridge + nostrils
	_add_part(head, _capsule(0.056, 0.20, 14, 8), mat_poster_orange, Vector3(0.0, -0.02, 0.33), Vector3(-12, 0, 0))
	_add_part(head, _sphere(0.052, 12, 8), mat_poster_shadow, Vector3(0.0, -0.10, 0.345), Vector3.ZERO, Vector3(1.32, 0.65, 0.8))

	# DRAMATIC GLOSSY WHITE/SILVER SPECULAR HIGHLIGHT BANDS (exact posterized look!)
	# Forehead wavy specular chrome band
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.34, 0.052, 0.04), 0.016), mat_specular_band, Vector3(0.0, 0.24, 0.305), Vector3(-16, 0, 4))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.24, 0.036, 0.035), 0.012), mat_specular_band, Vector3(-0.02, 0.17, 0.325), Vector3(-10, 0, -5))
	# Nose ridge & tip glossy specular strip
	_add_part(head, _capsule(0.024, 0.17, 10, 6), mat_specular_band, Vector3(0.0, -0.01, 0.375), Vector3(-12, 0, 0))
	# Cheek & under-eye glossy contour rings
	_add_part(head, HighPolyMeshKit.make_torus(0.105, 0.018, 18, 8), mat_specular_band, Vector3(0.155, 0.03, 0.295), Vector3(8, 26, 0))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.14, 0.038, 0.035), 0.012), mat_specular_band, Vector3(-0.155, -0.04, 0.305), Vector3(6, -24, 14))
	# Upper-lip & chin specular highlights
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.22, 0.026, 0.03), 0.008), mat_specular_band, Vector3(0.0, -0.185, 0.325))
	_add_part(head, _sphere(0.046, 12, 8), mat_specular_band, Vector3(0.0, -0.355, 0.265), Vector3.ZERO, Vector3(1.45, 0.55, 0.65))

	# INTENSE STARING ASYMMETRIC EYES + FURROWED BROWS
	# Deep shadowed eye sockets
	_add_part(head, _sphere(0.095, 14, 10), mat_poster_shadow, Vector3(-0.14, 0.06, 0.275), Vector3.ZERO, Vector3(1.18, 0.78, 0.62))
	_add_part(head, _sphere(0.115, 14, 10), mat_poster_shadow, Vector3(0.145, 0.055, 0.275), Vector3.ZERO, Vector3(1.12, 1.02, 0.62))
	# Right eye (-X): intense narrowed stare
	_add_part(head, _sphere(0.072, 16, 10), mat_eye_white, Vector3(-0.14, 0.062, 0.302), Vector3.ZERO, Vector3(1.12, 0.68, 0.65))
	_add_part(head, _sphere(0.038, 12, 8), mat_black, Vector3(-0.132, 0.064, 0.342))
	_add_part(head, _sphere(0.012, 8, 6), mat_eye_white, Vector3(-0.122, 0.072, 0.372))
	# Left eye (+X): wide bulging staring eye with concentric dark iris ring!
	_add_part(head, _sphere(0.088, 16, 10), mat_eye_white, Vector3(0.145, 0.058, 0.305), Vector3.ZERO, Vector3(1.04, 0.96, 0.72))
	_add_part(head, _sphere(0.046, 14, 8), mat_black, Vector3(0.142, 0.060, 0.358))
	_add_part(head, _sphere(0.016, 8, 6), mat_eye_white, Vector3(0.152, 0.072, 0.396))
	# Furrowed angled dark brows
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.18, 0.038, 0.045), 0.010), mat_dread_black, Vector3(-0.145, 0.135, 0.315), Vector3(0, -18, -22))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.18, 0.038, 0.045), 0.010), mat_dread_black, Vector3(0.150, 0.145, 0.315), Vector3(0, 18, 20))

	# FURROWED GRIMACE MOUTH
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.26, 0.032, 0.04), 0.010), mat_dread_black, Vector3(0.0, -0.225, 0.305), Vector3(8, 0, -2))
	_add_part(head, HighPolyMeshKit.make_beveled_box(Vector3(0.22, 0.022, 0.032), 0.008), mat_specular_band, Vector3(0.0, -0.255, 0.302))

	# WAVY THICK BLACK-AND-SILVER-STREAKED DREADLOCKS FRAMING THE FACE (14 locks!)
	_add_part(head, _sphere(0.395, 20, 12), mat_dread_black, Vector3(0.0, 0.15, -0.04), Vector3.ZERO, Vector3(1.02, 0.96, 0.98))
	for i in range(14):
		var t := float(i) / 13.0
		var ang := lerpf(-0.18 * PI, 1.18 * PI, t) # Arc over top from right side to left side
		var lx := cos(ang) * 0.36
		var ly := sin(ang) * 0.34 + 0.18
		var lz := 0.14 - absf(cos(ang)) * 0.10
		var lock_len := 0.44 + 0.16 * absf(cos(ang))
		var is_silver := (i % 3 == 1)
		var mat_lock := mat_dread_silver if is_silver else mat_dread_black
		_add_part(
			head,
			_make_wavy_lock(lock_len, 0.046 if not is_silver else 0.034, 0.018, 0.038, 2.5, float(i) * 1.1),
			mat_lock,
			Vector3(lx, ly, lz),
			Vector3(8.0 * sin(ang), 0.0, -cos(ang) * 24.0)
		)

	# Floating glitch shard accent exposed as PropNode (plus empty limb pivots for uniform API)
	var prop_node := Node3D.new()
	prop_node.name = "PropNode"
	prop_node.position = Vector3(0.0, -0.58, 0.04)
	anim.add_child(prop_node)
	_add_part(prop_node, _make_beveled_hex_frame(0.22, 0.14, 0.035, 0.008), mat_specular_band, Vector3.ZERO, Vector3(72, 0, 0))

	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	anim.add_child(left_arm)
	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	anim.add_child(right_arm)

	return root
