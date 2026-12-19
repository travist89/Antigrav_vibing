@tool
extends Node3D

@export_multiline var sign_text: String = "KEEP DRAGGING\nYOUR LEG":
	set(value):
		sign_text = value
		if is_node_ready() and label_3d:
			label_3d.text = sign_text

@export var text_color: Color = Color(0.98, 0.94, 0.82, 1.0):
	set(value):
		text_color = value
		if is_node_ready() and label_3d:
			label_3d.modulate = text_color

@onready var label_3d: Label3D = $Board/Label3D


func _ready() -> void:
	if label_3d:
		label_3d.text = sign_text
		label_3d.modulate = text_color
