extends Node3D

## Animated 3D milestone mascot that greets Sisyphus at each major landmark
## along a level's hill with floating motivational words and a celebration hop.

const ExactColliderBuilder := preload("res://scenes/levels/exact_collider_builder.gd")

signal mascot_greeted(milestone_index: int, milestone_title: String, mascot_name: String, message: String)

@export var mascot_name: String = "Hill Mascot"
@export var milestone_index: int = 1
@export var milestone_title: String = "Milestone"
@export var greeting_quote: String = "KEEP PUSHING, CHAMP!"
@export var cheer_quotes: Array[String] = []
@export var trigger_radius: float = 11.0
@export var bubble_height: float = 2.85
@export var accent_color: Color = Color(1.0, 0.84, 0.28, 1.0)

var _visual_root: Node3D = null
var _speech_label: Label3D = null
var _pedestal_ring: MeshInstance3D = null
var _player: Node3D = null
var _time: float = 0.0
var _phase: float = 0.0
var _greeted_once: bool = false
var _cheer_timer: float = 0.0
var _retrigger_cooldown: float = 0.0
var _quote_cursor: int = 0
var _base_visual_y: float = 0.0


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


func configure_player(player_node: Node3D) -> void:
	_player = player_node


func reset_mascot() -> void:
	_greeted_once = false
	_cheer_timer = 0.0
	_retrigger_cooldown = 0.0
	_quote_cursor = 0
	if is_instance_valid(_speech_label):
		_speech_label.text = _format_bubble_text(greeting_quote)


func _build_pedestal_and_bubble() -> void:
	# Glowing welcome ring under the mascot so milestones pop from far downhill.
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 1.25
	ring_mesh.bottom_radius = 1.42
	ring_mesh.height = 0.14
	ring_mesh.radial_segments = 20

	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = accent_color.darkened(0.15)
	ring_mat.emission_enabled = true
	ring_mat.emission = accent_color
	ring_mat.emission_energy_multiplier = 0.65
	ring_mat.roughness = 0.35
	ring_mat.metallic = 0.25

	_pedestal_ring = MeshInstance3D.new()
	_pedestal_ring.name = "MascotPedestal"
	_pedestal_ring.mesh = ring_mesh
	_pedestal_ring.material_override = ring_mat
	_pedestal_ring.position = Vector3(0.0, 0.07, 0.0)
	add_child(_pedestal_ring)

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
		# Pedestal cylinder collider
		var ped_shape := CollisionShape3D.new()
		var ped_cyl := CylinderShape3D.new()
		ped_cyl.radius = 1.32
		ped_cyl.height = 0.16
		ped_shape.shape = ped_cyl
		ped_shape.position = Vector3(0.0, 0.08, 0.0)
		npc_body.add_child(ped_shape)
		if added == 0:
			var cap_shape := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.65
			cap.height = 2.0
			cap_shape.shape = cap
			cap_shape.position = Vector3(0.0, 1.0, 0.0)
			npc_body.add_child(cap_shape)
		add_child(npc_body)

	if is_instance_valid(_visual_root):
		_visual_root.position.y = _base_visual_y + 0.14
		_base_visual_y = _visual_root.position.y

	# Crisp floating billboard speech bubble above the mascot.
	_speech_label = Label3D.new()
	_speech_label.name = "MascotSpeechBubble"
	_speech_label.position = Vector3(0.0, bubble_height, 0.0)
	_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_speech_label.no_depth_test = false
	_speech_label.pixel_size = 0.0085
	_speech_label.font_size = 34
	_speech_label.outline_size = 10
	_speech_label.modulate = Color(1.0, 0.98, 0.90, 1.0)
	_speech_label.outline_modulate = Color(0.08, 0.08, 0.12, 0.95)
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.width = 480.0
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_speech_label.text = _format_bubble_text(greeting_quote)
	add_child(_speech_label)


func _format_bubble_text(quote: String) -> String:
	return "[%s]\n\"%s\"" % [mascot_name.to_upper(), quote]


func _process(delta: float) -> void:
	if delta <= 0.0 or not is_finite(delta):
		return
	_time += delta
	if _retrigger_cooldown > 0.0:
		_retrigger_cooldown = maxf(0.0, _retrigger_cooldown - delta)

	var player_pos := _get_player_pos()
	var has_player := player_pos.is_finite() and _player != null and is_instance_valid(_player)

	if has_player:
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

		# Gently turn toward the player when within 28m so the mascot looks at you!
		if has_player and global_position.distance_squared_to(player_pos) < 784.0:
			var to_player := player_pos - global_position
			to_player.y = 0.0
			if to_player.length_squared() > 0.04:
				var desired_yaw := atan2(to_player.x, to_player.z)
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, desired_yaw, clampf(delta * 4.5, 0.0, 1.0))

	if is_instance_valid(_speech_label):
		_speech_label.position.y = bubble_height + sin(_time * 2.4 + _phase) * 0.09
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
		var sfx := get_node_or_null("/root/SfxManager")
		if sfx != null:
			if sfx.has_method("play_sfx"):
				sfx.play_sfx("summit_fanfare" if milestone_index >= 6 else "wheelbarrow_dock")
			elif sfx.has_method("play_voice"):
				sfx.play_voice("grunts", 0.75)


func _get_player_pos() -> Vector3:
	if _player == null or not is_instance_valid(_player):
		return Vector3.INF
	var torso := _player.get_node_or_null("Torso") as Node3D
	if is_instance_valid(torso):
		return torso.global_position
	return _player.global_position
