@tool
extends Node3D

@export_multiline var sign_text: String = "KEEP DRAGGING\nYOUR LEG":
	set(value):
		sign_text = value
		if is_node_ready() and label_3d:
			label_3d.text = sign_text
			_fit_text_to_board()

@export var text_color: Color = Color(0.98, 0.94, 0.82, 1.0):
	set(value):
		text_color = value
		if is_node_ready() and label_3d:
			label_3d.modulate = text_color

@export var max_font_size: int = 34
@export var min_font_size: int = 16
@export var board_margin: Vector2 = Vector2(0.28, 0.20)

@onready var board: MeshInstance3D = $Board
@onready var label_3d: Label3D = $Board/Label3D


func _ready() -> void:
	if label_3d:
		label_3d.text = sign_text
		label_3d.modulate = text_color
		_fit_text_to_board()


func _fit_text_to_board() -> void:
	if not is_instance_valid(label_3d):
		return

	var board_size := Vector2(2.4, 1.05)
	if is_instance_valid(board) and board.mesh is BoxMesh:
		var bsize: Vector3 = (board.mesh as BoxMesh).size
		board_size = Vector2(bsize.x, bsize.y)

	var max_w := maxf(0.4, board_size.x - board_margin.x)
	var max_h := maxf(0.3, board_size.y - board_margin.y)
	var px := maxf(0.001, label_3d.pixel_size)

	# Keep word-wrap width strictly inside the wooden board's usable width.
	label_3d.width = max_w / px
	label_3d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Shrink font_size until the laid-out Label3D AABB fits comfortably inside the board.
	var chosen_size := maxi(min_font_size, max_font_size)
	while chosen_size > min_font_size:
		label_3d.font_size = chosen_size
		label_3d.outline_size = maxi(3, int(round(float(chosen_size) * 0.18)))
		var aabb := label_3d.get_aabb()
		if aabb.size.x <= max_w + 0.02 and aabb.size.y <= max_h + 0.02:
			break
		chosen_size -= 2

	label_3d.font_size = chosen_size
	label_3d.outline_size = maxi(3, int(round(float(chosen_size) * 0.18)))
