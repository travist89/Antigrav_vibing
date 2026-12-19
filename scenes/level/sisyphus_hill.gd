extends Node3D

## Procedurally generated massive chained Egyptian Pyramid climb.
## Static background (Cairo panorama, horizon pyramids, desert cacti) stays constant
## in EgyptBackdrop to save compute, while the hill & obstacles randomize every run.
signal player_reached_summit()

const WHEELBARROW_SCENE := preload("res://scenes/props/wheelbarrow.tscn")
const FUNNY_SIGN_SCENE := preload("res://scenes/obstacles/funny_sign.tscn")
const SLIP_ZONE_SCENE := preload("res://scenes/obstacles/slip_zone.tscn")
const WOBBLY_BRIDGE_SCENE := preload("res://scenes/obstacles/wobbly_bridge.tscn")
const BOULDER_SPAWNER_SCENE := preload("res://scenes/obstacles/rolling_boulder_spawner.tscn")
const MUMMY_SCENE := preload("res://scenes/obstacles/mummy_npc.tscn")
const SCARAB_SCENE := preload("res://scenes/obstacles/scarab_npc.tscn")
const ANUBIS_SCENE := preload("res://scenes/obstacles/anubis_guardian_npc.tscn")

@export_group("Procedural Pyramid Generation")
## Leave 0 for a brand-new random pyramid every time the game starts.
@export var random_seed: int = 0
@export var pyramid_stages: int = 6
@export var base_ramp_width: float = 11.5
@export var enable_npcs: bool = true
@export var enable_boulders: bool = true
@export var enable_slip_zones: bool = true
@export var enable_wobbly_bridges: bool = true

@onready var procedural_root: Node3D = $ProceduralPyramidRoot

var _rng := RandomNumberGenerator.new()
var _phys_ground: PhysicsMaterial
var _mat_sandstone: StandardMaterial3D
var _mat_sandstone_dark: StandardMaterial3D
var _mat_terrace: StandardMaterial3D
var _mat_gold: StandardMaterial3D
var _mat_chain: StandardMaterial3D
var _mat_flag: StandardMaterial3D
var _mat_boulder: StandardMaterial3D

const EGYPT_SIGNS: Array[String] = [
	"\"BECOMING A MAN MEANS\nCARRYING WHAT YOU NEVER ASKED FOR.\"",
	"\"GROWING UP IS REALIZING\nNOBODY WILL HAUL IT FOR YOU.\"",
	"\"EVERY BOY STUMBLES.\nA MAN DRAGS HIS AWKWARDNESS UPHILL.\"",
	"\"AT EIGHTEEN, THE HILL GETS STEEPER.\nSO DOES EVERYTHING ELSE.\"",
	"\"PUBERTY WAS JUST THE WARMUP.\nKEEP CLIMBING.\"",
	"\"MATURITY IS LEARNING TO CARRY\nYOUR HEAVY BAGGAGE WITH GRACE.\"",
	"\"THE SUMMIT DOESN'T CARE\nHOW AWKWARD THE JOURNEY LOOKED.\"",
	"\"ONE DAY YOU'LL LAUGH AT THIS.\nTODAY IS NOT THAT DAY.\"",
]


func _ready() -> void:
	_init_materials()
	generate_pyramid_course()


func _init_materials() -> void:
	_phys_ground = PhysicsMaterial.new()
	_phys_ground.friction = 0.86

	_mat_sandstone = StandardMaterial3D.new()
	_mat_sandstone.albedo_color = Color(0.84, 0.71, 0.46, 1.0)
	_mat_sandstone.roughness = 0.92

	_mat_sandstone_dark = StandardMaterial3D.new()
	_mat_sandstone_dark.albedo_color = Color(0.71, 0.57, 0.35, 1.0)
	_mat_sandstone_dark.roughness = 0.95

	_mat_terrace = StandardMaterial3D.new()
	_mat_terrace.albedo_color = Color(0.78, 0.65, 0.41, 1.0)
	_mat_terrace.roughness = 0.9

	_mat_gold = StandardMaterial3D.new()
	_mat_gold.albedo_color = Color(0.96, 0.8, 0.22, 1.0)
	_mat_gold.metallic = 0.55
	_mat_gold.roughness = 0.28

	_mat_chain = StandardMaterial3D.new()
	_mat_chain.albedo_color = Color(0.24, 0.23, 0.26, 1.0)
	_mat_chain.metallic = 0.75
	_mat_chain.roughness = 0.42

	_mat_flag = StandardMaterial3D.new()
	_mat_flag.albedo_color = Color(0.92, 0.2, 0.22, 1.0)
	_mat_flag.roughness = 0.6

	_mat_boulder = StandardMaterial3D.new()
	_mat_boulder.albedo_color = Color(0.62, 0.51, 0.34, 1.0)
	_mat_boulder.roughness = 0.94


func generate_pyramid_course() -> void:
	for child in procedural_root.get_children():
		child.queue_free()

	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed

	# Start cursor at the north edge of StartPad (y = 0, z = -5.0).
	var cursor := Vector3(0.0, 0.0, -5.0)
	var sign_index := 0
	var bridge_used_count := 0

	# Spawn opening Egyptian sign on StartPad.
	_spawn_sign(Vector3(4.6, 0.0, -3.2), EGYPT_SIGNS[0], -15.0)
	sign_index = 1

	for stage in range(pyramid_stages):
		var progress := float(stage) / maxf(1.0, float(pyramid_stages - 1))
		var ramp_len := _rng.randf_range(18.0, 24.5)
		var slope_deg := lerpf(15.5, 26.0, progress) + _rng.randf_range(-2.0, 2.0)
		var slope_rad := deg_to_rad(slope_deg)
		var ramp_w := maxf(8.5, base_ramp_width - progress * 2.2 + _rng.randf_range(-0.6, 0.6))

		var ramp_start := cursor
		var dz := -ramp_len * cos(slope_rad)
		var dy := ramp_len * sin(slope_rad)
		var ramp_end := ramp_start + Vector3(0.0, dy, dz)

		# 1. Main climbable sandstone pyramid ramp.
		var ramp_top_mid := (ramp_start + ramp_end) * 0.5
		var ramp_normal := Vector3(0.0, cos(slope_rad), sin(slope_rad))
		var ramp_center := ramp_top_mid - ramp_normal * 1.0
		var ramp_mat := _mat_sandstone if (stage % 2 == 0) else _mat_sandstone_dark
		_add_static_box(
			"PyramidRamp_%d" % stage,
			ramp_center,
			Vector3(ramp_w, 2.0, ramp_len),
			Vector3(slope_rad, 0.0, 0.0),
			ramp_mat
		)

		# 2. Massive decorative stepped pyramid flanks so it looks like a colossal pyramid!
		_add_pyramid_flanks(ramp_top_mid, ramp_w, ramp_len, stage)

		# 3. Heavy iron chains bolting the pyramid tiers together on left & right sides.
		for side in [-1.0, 1.0]:
			var c_a := ramp_start + Vector3(side * (ramp_w * 0.5 + 0.5), 0.7, 0.0)
			var c_b := ramp_end + Vector3(side * (ramp_w * 0.5 + 0.5), 0.7, 0.0)
			_add_iron_chain(c_a, c_b, 9, 0.65)

		# 4. Procedurally populate obstacles on this ramp!
		_populate_ramp_obstacles(stage, progress, ramp_start, ramp_end, ramp_w, slope_rad)

		# 5. Rest terrace at the top of the ramp.
		var terrace_len := _rng.randf_range(7.5, 10.0)
		var terrace_w := ramp_w + 1.5
		var terrace_center := ramp_end + Vector3(0.0, -1.0, -terrace_len * 0.5)
		_add_static_box(
			"PyramidTerrace_%d" % stage,
			terrace_center,
			Vector3(terrace_w, 2.0, terrace_len),
			Vector3.ZERO,
			_mat_terrace
		)

		var terrace_top := ramp_end + Vector3(0.0, 0.0, -terrace_len * 0.5)

		# Funny Egyptian sign on terrace.
		var sign_side := 1.0 if (stage % 2 == 0) else -1.0
		var sign_text := EGYPT_SIGNS[sign_index % EGYPT_SIGNS.size()]
		sign_index += 1
		_spawn_sign(
			terrace_top + Vector3(sign_side * (terrace_w * 0.5 - 1.3), 0.0, 1.2),
			sign_text,
			-sign_side * 16.0
		)

		# Spawn a fresh checkpoint wheelbarrow on mid/upper terraces.
		if stage == 1 or stage == 3:
			var wb := WHEELBARROW_SCENE.instantiate() as Node3D
			wb.position = terrace_top + Vector3(-sign_side * 2.4, 0.15, 0.0)
			procedural_root.add_child(wb)

		# Moving Mummy patrolling left-to-right across select terraces!
		if enable_npcs and (stage == 0 or stage == 2 or stage == 4):
			_spawn_mummy(terrace_top + Vector3(0.0, 0.05, -1.0), terrace_w * 0.36, 1.55 + progress * 0.6)

		cursor = ramp_end + Vector3(0.0, 0.0, -terrace_len)

		# 6. Optional Chained Wobbly Bridge Chasm between stages!
		if enable_wobbly_bridges and bridge_used_count < 2 and stage >= 1 and stage < pyramid_stages - 1:
			if _rng.randf() < 0.55 or (stage == 2 and bridge_used_count == 0):
				bridge_used_count += 1
				var bridge_len := 13.8
				var bridge := WOBBLY_BRIDGE_SCENE.instantiate() as Node3D
				bridge.position = cursor + Vector3(0.0, -0.1, -bridge_len * 0.5)
				procedural_root.add_child(bridge)

				# Iron chains flanking the chasm bridge.
				for side in [-1.0, 1.0]:
					_add_iron_chain(
						cursor + Vector3(side * 2.6, 1.5, 0.0),
						cursor + Vector3(side * 2.6, 1.5, -bridge_len),
						8,
						1.2
					)

				cursor += Vector3(0.0, 0.0, -bridge_len)

				# Landing pad after the wobbly bridge.
				var land_len := 7.0
				_add_static_box(
					"BridgeLanding_%d" % stage,
					cursor + Vector3(0.0, -1.0, -land_len * 0.5),
					Vector3(10.5, 2.0, land_len),
					Vector3.ZERO,
					_mat_terrace
				)
				cursor += Vector3(0.0, 0.0, -land_len)

	# 7. Grand Golden Pharaoh's Summit Capstone!
	_build_summit(cursor)


func _populate_ramp_obstacles(
	stage: int,
	progress: float,
	ramp_start: Vector3,
	ramp_end: Vector3,
	ramp_w: float,
	slope_rad: float
) -> void:
	var ramp_mid := (ramp_start + ramp_end) * 0.5

	# Static sandstone rubble boulders (1–2 per ramp).
	var boulder_count := _rng.randi_range(1, 2)
	for b in range(boulder_count):
		var t := _rng.randf_range(0.22, 0.78)
		var pos := ramp_start.lerp(ramp_end, t)
		var bx := _rng.randf_range(-ramp_w * 0.34, ramp_w * 0.34)
		_add_static_boulder(pos + Vector3(bx, 0.55, 0.0), _rng.randf_range(0.75, 1.05))

	# Slippery sand/oil patch on ~45% of ramps after stage 0.
	if enable_slip_zones and stage >= 1 and _rng.randf() < 0.5:
		var slip := SLIP_ZONE_SCENE.instantiate() as Node3D
		slip.position = ramp_mid + Vector3(0.0, 0.08, 0.0)
		slip.rotation = Vector3(slope_rad, 0.0, 0.0)
		if "slide_force" in slip:
			slip.slide_force = lerpf(24.0, 34.0, progress)
		procedural_root.add_child(slip)

	# Rolling boulder spawner on upper/mid ramps.
	if enable_boulders and stage >= 1 and (_rng.randf() < 0.55 or stage == pyramid_stages - 1):
		var spawner := BOULDER_SPAWNER_SCENE.instantiate() as Node3D
		spawner.position = ramp_end + Vector3(0.0, 1.35, 1.0)
		if "spawn_interval" in spawner:
			spawner.spawn_interval = lerpf(6.2, 3.8, progress)
		if "spawn_width" in spawner:
			spawner.spawn_width = ramp_w * 0.62
		if "max_active_boulders" in spawner:
			spawner.max_active_boulders = 2 if progress < 0.5 else 4
		procedural_root.add_child(spawner)

	if not enable_npcs:
		return

	# Pyramid-themed moving NPCs!
	var npc_roll := _rng.randi_range(0, 2)
	if npc_roll == 0 or stage == 1:
		# Giant Scarab patrolling UP & DOWN along the pyramid ramp!
		var scarab := SCARAB_SCENE.instantiate() as Node3D
		var sx := _rng.randf_range(-ramp_w * 0.25, ramp_w * 0.25)
		scarab.position = ramp_mid + Vector3(sx, 0.15, 0.0)
		scarab.move_axis = Vector3(0.0, sin(slope_rad), -cos(slope_rad))
		scarab.patrol_distance = 5.5
		scarab.move_speed = 1.3 + progress * 0.55
		scarab.phase_offset = _rng.randf_range(0.0, TAU)
		procedural_root.add_child(scarab)
	elif npc_roll == 1:
		# Floating Anubis Guardian bobbing UP & DOWN as a moving blocker!
		var anubis := ANUBIS_SCENE.instantiate() as Node3D
		var ax := _rng.randf_range(-ramp_w * 0.24, ramp_w * 0.24)
		anubis.position = ramp_mid + Vector3(ax, 1.8, 0.0)
		anubis.move_axis = Vector3(0.0, 1.0, 0.0)
		anubis.patrol_distance = 1.9
		anubis.move_speed = 1.9 + progress * 0.5
		anubis.phase_offset = _rng.randf_range(0.0, TAU)
		procedural_root.add_child(anubis)
	else:
		# Shambling Mummy patrolling LEFT & RIGHT across the ramp!
		_spawn_mummy(ramp_mid + Vector3(0.0, 0.1, 0.0), ramp_w * 0.35, 1.6 + progress * 0.55)


func _spawn_mummy(pos: Vector3, patrol_dist: float, speed: float) -> void:
	var mummy := MUMMY_SCENE.instantiate() as Node3D
	mummy.position = pos
	mummy.move_axis = Vector3(1.0, 0.0, 0.0)
	mummy.patrol_distance = patrol_dist
	mummy.move_speed = speed
	mummy.phase_offset = _rng.randf_range(0.0, TAU)
	procedural_root.add_child(mummy)


func _spawn_sign(pos: Vector3, text: String, yaw_deg: float) -> void:
	var sign_node := FUNNY_SIGN_SCENE.instantiate() as Node3D
	sign_node.position = pos
	sign_node.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	if "sign_text" in sign_node:
		sign_node.sign_text = text
	procedural_root.add_child(sign_node)


func _add_static_box(
	node_name: String,
	pos: Vector3,
	box_size: Vector3,
	rot: Vector3,
	mat: StandardMaterial3D
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation = rot
	body.physics_material_override = _phys_ground

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box_size
	bm.material = mat
	mesh_inst.mesh = bm
	body.add_child(mesh_inst)

	procedural_root.add_child(body)
	return body


func _add_static_boulder(pos: Vector3, radius: float) -> void:
	var body := StaticBody3D.new()
	body.position = pos

	var col := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = radius
	col.shape = shape
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 10
	sm.rings = 6
	sm.material = _mat_boulder
	mesh_inst.mesh = sm
	body.add_child(mesh_inst)

	procedural_root.add_child(body)


func _add_pyramid_flanks(ramp_top_mid: Vector3, ramp_w: float, ramp_len: float, stage: int) -> void:
	# Pure visual sandstone stepped shoulders extending down to the desert floor (zero physics cost!).
	var shoulder_h := maxf(4.0, ramp_top_mid.y + 3.0)
	var shoulder_w := 14.0 + float(stage) * 3.5
	for side in [-1.0, 1.0]:
		var flank := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(shoulder_w, shoulder_h, ramp_len * 0.95)
		bm.material = _mat_sandstone_dark if (stage % 2 == 0) else _mat_sandstone
		flank.mesh = bm
		flank.position = Vector3(
			side * (ramp_w * 0.5 + shoulder_w * 0.5 + 1.0),
			shoulder_h * 0.5 - 2.0,
			ramp_top_mid.z
		)
		procedural_root.add_child(flank)


func _add_iron_chain(a: Vector3, b: Vector3, links: int, sag: float) -> void:
	var seg_len := a.distance_to(b) / float(links) * 1.1
	var link_mesh := BoxMesh.new()
	link_mesh.size = Vector3(0.28, 0.28, seg_len)
	link_mesh.material = _mat_chain

	for i in range(links):
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p0 := a.lerp(b, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
		var p1 := a.lerp(b, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
		var seg := MeshInstance3D.new()
		seg.mesh = link_mesh
		seg.position = (p0 + p1) * 0.5
		var dir := (p1 - p0).normalized()
		if dir.length_squared() > 0.001:
			var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
			seg.basis = Basis.looking_at(dir, up_ref)
		procedural_root.add_child(seg)


func _build_summit(cursor: Vector3) -> void:
	var pad_len := 12.0
	var pad_center := cursor + Vector3(0.0, -1.0, -pad_len * 0.5)
	var summit := _add_static_box(
		"SummitPad",
		pad_center,
		Vector3(13.5, 2.0, pad_len),
		Vector3.ZERO,
		_mat_gold
	)

	# Golden Pharaoh's Flagpole + Banner.
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.09
	pm.bottom_radius = 0.09
	pm.height = 5.2
	pm.material = _mat_chain
	pole.mesh = pm
	pole.position = Vector3(0.0, 3.6, -2.5)
	summit.add_child(pole)

	var banner := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 1.1, 0.08)
	bm.material = _mat_flag
	banner.mesh = bm
	banner.position = Vector3(1.15, 1.9, 0.0)
	pole.add_child(banner)

	# Summit Win Trigger Area3D.
	var area := Area3D.new()
	area.name = "SummitArea"
	area.position = Vector3(0.0, 2.5, 0.0)
	area.collision_layer = 0
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(11.5, 4.5, 10.0)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_summit_area_body_entered)
	summit.add_child(area)

	_spawn_sign(
		cursor + Vector3(-4.5, 0.0, -3.5),
		"PHARAOH'S SUMMIT!\n%.0fm PEAK!" % cursor.y,
		15.0
	)


func _on_summit_area_body_entered(body: Node3D) -> void:
	if body.collision_layer & 2:
		player_reached_summit.emit()
