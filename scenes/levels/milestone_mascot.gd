extends Node3D

## Animated 3D milestone mascot that greets Sisyphus at each major landmark
## along a level's hill with floating motivational words and a celebration hop.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")
const HighPolyMeshKit := preload("res://scenes/levels/high_poly_mesh_kit.gd")

signal mascot_greeted(milestone_index: int, milestone_title: String, mascot_name: String, message: String)
signal persona_activated(persona: Dictionary)

@export var mascot_name: String = "Hill Mascot"
@export var milestone_index: int = 1
@export var milestone_title: String = "Milestone"
@export var greeting_quote: String = "KEEP PUSHING, CHAMP!"
@export var cheer_quotes: Array[String] = []
@export var trigger_radius: float = 13.5
@export var bubble_height: float = 2.85
@export var accent_color: Color = Color(1.0, 0.84, 0.28, 1.0)

var _visual_root: Node3D = null
var _speech_label: Label3D = null
var _pedestal_ring: MeshInstance3D = null
var _player: Node3D = null
var _time: float = 0.0
var _phase: float = 0.0
var _greeted_once: bool = false
var _persona_applied_once: bool = false
var _cheer_timer: float = 0.0
var _retrigger_cooldown: float = 0.0
var _quote_cursor: int = 0
var _base_visual_y: float = 0.0
var _persona_data: Dictionary = {}


func setup(
	p_mascot_name: String,
	p_milestone_index: int,
	p_milestone_title: String,
	p_greeting_quote: String,
	p_cheer_quotes: Array[String],
	p_visual_root: Node3D,
	p_accent_color: Color = Color(1.0, 0.84, 0.28, 1.0),
	p_bubble_height: float = 2.85
) -> void:
	mascot_name = p_mascot_name
	milestone_index = p_milestone_index
	milestone_title = p_milestone_title
	greeting_quote = p_greeting_quote
	cheer_quotes = p_cheer_quotes.duplicate()
	accent_color = p_accent_color
	bubble_height = p_bubble_height
	_phase = float(p_milestone_index) * 1.37

	if _visual_root != null and is_instance_valid(_visual_root):
		_visual_root.queue_free()

	_visual_root = p_visual_root if p_visual_root != null else Node3D.new()
	_visual_root.name = "MascotVisual"
	add_child(_visual_root)
	_base_visual_y = _visual_root.position.y

	_build_pedestal_and_bubble()


func set_persona_data(persona: Dictionary) -> void:
	_persona_data = persona.duplicate(true)


func configure_player(player_node: Node3D) -> void:
	_player = player_node


func reset_mascot() -> void:
	_greeted_once = false
	_persona_applied_once = false
	_cheer_timer = 0.0
	_retrigger_cooldown = 0.0
	_quote_cursor = 0
	if is_instance_valid(_speech_label):
		_speech_label.text = _format_bubble_text(greeting_quote)


func _build_pedestal_and_bubble() -> void:
	# Upgrade any boxy/low-segment primitives inside the mascot visual itself + tag pbr_role.
	_upgrade_mascot_visual(_visual_root)

	# Sculpted classical fluted pedestal with beveled plinth & ornate glowing torus trim rings.
	var old_ped := get_node_or_null("MascotPedestalRoot")
	if old_ped != null:
		old_ped.queue_free()

	var ped_root := Node3D.new()
	ped_root.name = "MascotPedestalRoot"
	add_child(ped_root)

	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = accent_color.lerp(Color(0.76, 0.74, 0.70, 1.0), 0.72)
	stone_mat.roughness = 0.62
	stone_mat.metallic = 0.08

	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = accent_color.darkened(0.10)
	ring_mat.emission_enabled = true
	ring_mat.emission = accent_color
	ring_mat.emission_energy_multiplier = 0.78
	ring_mat.roughness = 0.28
	ring_mat.metallic = 0.55

	# 1. Beveled stone plinth base
	var plinth_mi := MeshInstance3D.new()
	plinth_mi.name = "PedestalPlinth"
	plinth_mi.mesh = HighPolyMeshKit.make_beveled_box(Vector3(2.85, 0.16, 2.85), 0.05)
	plinth_mi.material_override = stone_mat
	plinth_mi.position = Vector3(0.0, 0.08, 0.0)
	plinth_mi.set_meta("pbr_role", "stone")
	ped_root.add_child(plinth_mi)

	# 2. Lower ornate glowing torus trim ring
	var lower_ring := MeshInstance3D.new()
	lower_ring.name = "PedestalLowerTrim"
	lower_ring.mesh = HighPolyMeshKit.make_torus(1.32, 0.075, 32, 14)
	lower_ring.material_override = ring_mat
	lower_ring.position = Vector3(0.0, 0.17, 0.0)
	lower_ring.set_meta("pbr_role", "metal")
	ped_root.add_child(lower_ring)

	# 3. Sculpted fluted column drum shaft
	var shaft_mi := MeshInstance3D.new()
	shaft_mi.name = "PedestalFlutedShaft"
	shaft_mi.mesh = HighPolyMeshKit.make_fluted_column(1.16, 0.26, 16, 36)
	shaft_mi.material_override = stone_mat
	shaft_mi.position = Vector3(0.0, 0.28, 0.0)
	shaft_mi.set_meta("pbr_role", "stone")
	ped_root.add_child(shaft_mi)

	# 4. Upper ornate glowing torus crown ring
	_pedestal_ring = MeshInstance3D.new()
	_pedestal_ring.name = "MascotPedestal"
	_pedestal_ring.mesh = HighPolyMeshKit.make_torus(1.24, 0.068, 32, 14)
	_pedestal_ring.material_override = ring_mat
	_pedestal_ring.position = Vector3(0.0, 0.40, 0.0)
	_pedestal_ring.set_meta("pbr_role", "metal")
	ped_root.add_child(_pedestal_ring)

	# 5. Smooth top cap disc for mascot footing
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 1.22
	cap_mesh.bottom_radius = 1.26
	cap_mesh.height = 0.06
	cap_mesh.radial_segments = 32
	var cap_mi := MeshInstance3D.new()
	cap_mi.name = "PedestalCap"
	cap_mi.mesh = cap_mesh
	cap_mi.material_override = stone_mat
	cap_mi.position = Vector3(0.0, 0.42, 0.0)
	cap_mi.set_meta("pbr_role", "stone")
	ped_root.add_child(cap_mi)

	var pedestal_top_y := 0.45

	# Exact 1:1 per-mesh tight NPC collision matching the mascot's 3D body & pedestal!
	if get_node_or_null("MascotCollider") == null:
		var npc_body := StaticBody3D.new()
		npc_body.name = "MascotCollider"
		npc_body.collision_layer = 1
		npc_body.collision_mask = 0
		var pmat := PhysicsMaterial.new()
		pmat.friction = 0.75
		pmat.bounce = 0.12
		npc_body.physics_material_override = pmat
		var added := ExactColliderBuilder.populate_exact_colliders(npc_body, _visual_root, 0.14, 18)
		# Pedestal cylinder collider matching the sculpted pedestal height
		var ped_shape := CollisionShape3D.new()
		var ped_cyl := CylinderShape3D.new()
		ped_cyl.radius = 1.42
		ped_cyl.height = pedestal_top_y
		ped_shape.shape = ped_cyl
		ped_shape.position = Vector3(0.0, pedestal_top_y * 0.5, 0.0)
		npc_body.add_child(ped_shape)
		if added == 0:
			var cap_shape := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.65
			cap.height = 2.0
			cap_shape.shape = cap
			cap_shape.position = Vector3(0.0, 1.0 + pedestal_top_y, 0.0)
			npc_body.add_child(cap_shape)
		add_child(npc_body)

	if is_instance_valid(_visual_root):
		_visual_root.position.y = _base_visual_y + pedestal_top_y
		_base_visual_y = _visual_root.position.y

	# Crisp floating billboard speech bubble above the mascot.
	_speech_label = Label3D.new()
	_speech_label.name = "MascotSpeechBubble"
	_speech_label.position = Vector3(0.0, bubble_height + 0.45, 0.0)
	_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_speech_label.no_depth_test = false
	_speech_label.pixel_size = 0.0085
	_speech_label.font_size = 36
	_speech_label.outline_size = 12
	_speech_label.line_spacing = 4.0
	_speech_label.modulate = Color(1.0, 0.98, 0.90, 1.0)
	_speech_label.outline_modulate = Color(0.08, 0.08, 0.12, 0.95)
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.width = 480.0
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_speech_label.text = _format_bubble_text(greeting_quote)
	add_child(_speech_label)


func _upgrade_mascot_visual(root: Node3D) -> void:
	if not is_instance_valid(root):
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D):
			continue
		var mi := cur as MeshInstance3D
		if mi.mesh == null:
			continue
		var mat := mi.material_override as StandardMaterial3D
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0) as StandardMaterial3D
		var role := "metal" if (mat != null and mat.metallic >= 0.42) else "organic"
		if not mi.has_meta("pbr_role"):
			mi.set_meta("pbr_role", role)

		var mesh := mi.mesh
		if mesh is BoxMesh:
			var bm := mesh as BoxMesh
			var min_ax := minf(bm.size.x, minf(bm.size.y, bm.size.z))
			mi.mesh = HighPolyMeshKit.make_beveled_box(bm.size, clampf(min_ax * 0.28, 0.015, 0.12))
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


func _format_bubble_text(quote: String) -> String:
	return "%s\n\"%s\"" % [mascot_name.to_upper(), quote]


func _process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta
	if _retrigger_cooldown > 0.0:
		_retrigger_cooldown = maxf(0.0, _retrigger_cooldown - delta)

	var player_pos := _get_player_pos()
	var player_climbing := (
		_player != null
		and is_instance_valid(_player)
		and _player.visible
		and _player.process_mode != Node.PROCESS_MODE_DISABLED
		and (not _player.has_method("get_player_state") or int(_player.get_player_state()) == 0)
	)
	var has_player := is_visible_in_tree() and player_pos.is_finite() and player_climbing

	if has_player:
		var dx := player_pos.x - global_position.x
		var dz := player_pos.z - global_position.z
		var dist_xz := sqrt(dx * dx + dz * dz)
		var dist_y := absf(player_pos.y - global_position.y)
		if not _persona_applied_once and not _persona_data.is_empty() and dist_xz <= 4.4 and dist_y <= 2.6:
			_apply_persona_effect(true)

		var dist_sq := global_position.distance_squared_to(player_pos)
		if dist_sq <= trigger_radius * trigger_radius:
			if not _greeted_once or _retrigger_cooldown <= 0.0:
				_trigger_greeting()

	# Animate mascot idle bounce + excited cheer jump!
	if is_instance_valid(_visual_root):
		var bob := sin(_time * 3.1 + _phase) * 0.08
		var cheer_hop := 0.0
		var sway_z := sin(_time * 2.3 + _phase) * 0.06
		if _cheer_timer > 0.0:
			_cheer_timer = maxf(0.0, _cheer_timer - delta)
			var t := 1.0 - (_cheer_timer / 2.2)
			cheer_hop = absf(sin(t * PI * 4.0)) * 0.72 * (1.0 - t * 0.45)
			sway_z = sin(t * TAU * 4.0) * 0.18
			_visual_root.scale = Vector3.ONE * (1.0 + sin(t * PI * 4.0) * 0.10)
		else:
			_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 6.0, 0.0, 1.0))

		_visual_root.position.y = _base_visual_y + bob + cheer_hop
		_visual_root.rotation.z = sway_z

		var wave_arm := _visual_root.get_node_or_null("WaveArmPivot") as Node3D
		if wave_arm != null:
			var wave_spd := 10.5 if _cheer_timer > 0.0 else 4.2
			var wave_amp := 24.0 if _cheer_timer > 0.0 else 12.0
			wave_arm.rotation_degrees.z = -135.0 + sin(_time * wave_spd + _phase) * wave_amp

		# Gently turn toward the player when within 28m so the mascot looks at you!
		if has_player and global_position.distance_squared_to(player_pos) < 784.0:
			var to_player := player_pos - global_position
			to_player.y = 0.0
			if to_player.length_squared() > 0.04:
				var desired_yaw := atan2(to_player.x, to_player.z)
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, desired_yaw, clampf(delta * 4.5, 0.0, 1.0))

	if is_instance_valid(_speech_label):
		_speech_label.position.y = bubble_height + 0.45 + sin(_time * 2.4 + _phase) * 0.09
		if _cheer_timer > 0.0:
			_speech_label.modulate = Color(1.0, 0.98, 0.90, 1.0).lerp(accent_color.lightened(0.35), 0.55)
		else:
			_speech_label.modulate = Color(1.0, 0.98, 0.90, 1.0)


func _trigger_greeting() -> void:
	var quote := greeting_quote
	if _greeted_once and not cheer_quotes.is_empty():
		quote = cheer_quotes[_quote_cursor % cheer_quotes.size()]
		_quote_cursor += 1

	var first_visit := not _greeted_once
	_greeted_once = true
	_cheer_timer = 2.2
	_retrigger_cooldown = 16.0

	if is_instance_valid(_speech_label):
		_speech_label.text = _format_bubble_text(quote)

	if first_visit:
		mascot_greeted.emit(milestone_index, milestone_title, mascot_name, quote)
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_checkpoint"):
			am.play_checkpoint(milestone_index >= 6)


func _apply_persona_effect(emit_signal: bool = true) -> void:
	if _persona_applied_once or _persona_data.is_empty() or _player == null or not is_instance_valid(_player):
		return
	_persona_applied_once = true
	var effect := str(_persona_data.get("effect", ""))
	if effect == "young_mechanic":
		var mech := str(_persona_data.get("mechanic", ""))
		_player.set_meta("young_mechanic", mech)
		if emit_signal and _player.has_method("trigger_trick_callout"):
			_player.trigger_trick_callout("%s: %s" % [str(_persona_data.get("name", "Persona")), str(_persona_data.get("ability", ""))], 2.2)
	elif effect == "increase" or effect == "decrease":
		var target_scale := float(_persona_data.get("target_scale", 1.0))
		var p_name := str(_persona_data.get("name", "Persona"))
		if _player.has_method("set_third_leg_scale"):
			_player.set_third_leg_scale(target_scale, "checkpoint:%s" % p_name)
		if emit_signal and _player.has_method("trigger_trick_callout"):
			var arrow := "▲ BIGGER" if effect == "increase" else "▼ SMALLER"
			_player.trigger_trick_callout("%s — 3RD LEG %s (%.2fx)!" % [p_name, arrow, target_scale], 2.2)
	if emit_signal:
		persona_activated.emit(_persona_data)


func _get_player_pos() -> Vector3:
	if _player == null or not is_instance_valid(_player):
		return Vector3.INF
	var torso := _player.get_node_or_null("Torso") as Node3D
	if is_instance_valid(torso):
		return torso.global_position
	return _player.global_position
