extends Node3D

signal player_reached_summit()


func _on_summit_area_body_entered(body: Node3D) -> void:
	if body.collision_layer & 2:
		player_reached_summit.emit()
