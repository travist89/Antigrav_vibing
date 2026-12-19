extends Node3D

## Static, deterministic Egyptian desert scenery (Cairo horizon backdrop, massive
## chained horizon pyramids, and background cacti). Always identical every run to save compute.
const CACTUS_SCENE := preload("res://scenes/scenery/desert_cactus.tscn")
const CAIRO_TEX := preload("res://assets/textures/egypt_cairo_backdrop.jpg")

@export var horizon_chain_count: int = 3


func _ready() -> void:
	_build_cairo_backdrop()
	_build_horizon_mega_pyramids()
	_build_background_cacti()


func _build_cairo_backdrop() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = CAIRO_TEX
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# Main panoramic Cairo / Giza horizon image straight ahead behind the climb.
	var main_panel := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(560.0, 260.0)
	main_panel.mesh = quad
	main_panel.material_override = mat
	main_panel.position = Vector3(0.0, 95.0, -340.0)
	add_child(main_panel)

	# Angled left & right horizon wings so orbiting the camera stays immersed in Egypt.
	for side in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wquad := QuadMesh.new()
		wquad.size = Vector2(460.0, 250.0)
		wing.mesh = wquad
		wing.material_override = mat
		wing.position = Vector3(side * 290.0, 90.0, -175.0)
		wing.rotation_degrees = Vector3(0.0, -side * 58.0, 0.0)
		add_child(wing)


func _build_horizon_mega_pyramids() -> void:
	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.82, 0.68, 0.44, 1.0)
	sand_mat.roughness = 0.94

	var dark_sand_mat := StandardMaterial3D.new()
	dark_sand_mat.albedo_color = Color(0.73, 0.58, 0.36, 1.0)
	dark_sand_mat.roughness = 0.96

	var chain_mat := StandardMaterial3D.new()
	chain_mat.albedo_color = Color(0.22, 0.21, 0.23, 1.0)
	chain_mat.metallic = 0.72
	chain_mat.roughness = 0.45

	# Massive background stepped pyramids stretching all the way to the horizon!
	var pyramid_specs := [
		# [position, base_width, height, tiers, mat]
		[Vector3(-75.0, -2.0, -110.0), 68.0, 56.0, 7, sand_mat],
		[Vector3(82.0, -2.0, -135.0), 82.0, 68.0, 8, dark_sand_mat],
		[Vector3(-115.0, -2.0, -210.0), 110.0, 92.0, 9, dark_sand_mat],
		[Vector3(98.0, -2.0, -240.0), 125.0, 104.0, 9, sand_mat],
		[Vector3(0.0, -2.0, -265.0), 145.0, 118.0, 10, sand_mat],
	]

	var peaks: Array[Vector3] = []
	for spec in pyramid_specs:
		var base_pos: Vector3 = spec[0]
		var base_w: float = spec[1]
		var total_h: float = spec[2]
		var tiers: int = spec[3]
		var mat: StandardMaterial3D = spec[4]
		var tier_h := total_h / float(tiers)

		for t in range(tiers):
			var frac := 1.0 - (float(t) / float(tiers)) * 0.88
			var w := base_w * frac
			var block := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(w, tier_h * 1.04, w)
			block.mesh = bm
			block.material_override = mat
			block.position = base_pos + Vector3(0.0, tier_h * (float(t) + 0.5), 0.0)
			add_child(block)

		peaks.append(base_pos + Vector3(0.0, total_h * 0.86, 0.0))

	# Giant iron chains linking the massive horizon pyramids together!
	var chain_pairs := [
		[peaks[0], peaks[4]],
		[peaks[1], peaks[4]],
		[peaks[0], peaks[2]],
		[peaks[1], peaks[3]],
	]
	for pair in chain_pairs:
		_add_static_chain(pair[0], pair[1], 14, 7.0, chain_mat)


func _add_static_chain(a: Vector3, b: Vector3, links: int, sag: float, mat: StandardMaterial3D) -> void:
	var link_mesh := BoxMesh.new()
	link_mesh.size = Vector3(1.1, 1.1, 4.2)
	for i in range(links):
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p0 := a.lerp(b, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
		var p1 := a.lerp(b, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
		var mid := (p0 + p1) * 0.5
		var seg := MeshInstance3D.new()
		seg.mesh = link_mesh
		seg.material_override = mat
		seg.position = mid
		var dir := (p1 - p0).normalized()
		if dir.length_squared() > 0.001:
			var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
			seg.basis = Basis.looking_at(dir, up_ref)
		add_child(seg)


func _build_background_cacti() -> void:
	# Fixed deterministic seed so the background desert cacti are always identical.
	var rng := RandomNumberGenerator.new()
	rng.seed = 420691337

	for i in range(34):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x := side * rng.randf_range(16.0, 88.0)
		var z := rng.randf_range(18.0, -220.0)
		var cactus := CACTUS_SCENE.instantiate() as Node3D
		cactus.position = Vector3(x, -2.0, z)
		var sc := rng.randf_range(1.1, 2.8)
		cactus.scale = Vector3(sc, sc, sc)
		cactus.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), rng.randf_range(-5.0, 5.0))
		add_child(cactus)
