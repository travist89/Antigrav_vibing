extends RigidBody3D

@export var despawn_y: float = -18.0
@export var max_lifetime: float = 18.0
@export var player_hit_cooldown: float = 0.45

var _age: float = 0.0
var _hit_cooldown: float = 0.0


func _ready() -> void:
	if not is_in_group("rolling_boulders"):
		add_to_group("rolling_boulders")
	contact_monitor = true
	max_contacts_reported = maxi(max_contacts_reported, 4)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	if _age >= max_lifetime or global_position.y < despawn_y:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if _hit_cooldown > 0.0:
		return
	if not (body is CollisionObject3D):
		return
	if ((body as CollisionObject3D).collision_layer & 2) == 0:
		return
	var player := _resolve_player(body)
	if is_instance_valid(player) and player.has_method("take_hazard_damage"):
		_hit_cooldown = player_hit_cooldown
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_boulder_hit"):
			am.play_boulder_hit()
		player.take_hazard_damage("moving_obstacle")


func _resolve_player(body: Node) -> Node3D:
	var cur: Node = body
	while is_instance_valid(cur):
		if cur is Node3D and cur.has_method("take_hazard_damage"):
			return cur as Node3D
		cur = cur.get_parent()
	if is_inside_tree():
		for p in get_tree().get_nodes_in_group("players"):
			if p is Node3D and is_instance_valid(p) and p.has_method("take_hazard_damage"):
				return p as Node3D
	return null
