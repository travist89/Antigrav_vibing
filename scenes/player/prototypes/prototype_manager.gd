extends RefCounted

const PROTO_1 = preload("res://scenes/player/prototypes/proto_1_marble_greek.gd")
const PROTO_2 = preload("res://scenes/player/prototypes/proto_2_veiny_olympian.gd")
const PROTO_3 = preload("res://scenes/player/prototypes/proto_3_spartan_pisa.gd")
const PROTO_4 = preload("res://scenes/player/prototypes/proto_4_surface_mesh_colossus.gd")
const PROTO_5 = preload("res://scenes/player/prototypes/proto_5_golden_demigod.gd")
const YOUNG_BUILDER = preload("res://scenes/player/prototypes/young_variant_builder.gd")
const OLD_BUILDER = preload("res://scenes/player/prototypes/old_variant_builder.gd")

enum AgeStage {
	YOUNG = 0,
	MIDDLE_AGE = 1,
	OLD = 2,
}

const PROTOS := [null, PROTO_1, PROTO_2, PROTO_3, PROTO_4, PROTO_5]


static func apply_prototype(player: Node3D, index: int, age_stage: int = AgeStage.MIDDLE_AGE) -> Dictionary:
	var clamped := clampi(index, 0, PROTOS.size() - 1)
	if age_stage == AgeStage.YOUNG:
		return YOUNG_BUILDER.apply_young_variant(player, clamped)
	if age_stage == AgeStage.OLD:
		return OLD_BUILDER.apply_old_variant(player, clamped)
	var torso: Node3D = player.get_node_or_null("Torso")
	var thigh: Node3D = player.get_node_or_null("GiantThigh")
	var shin: Node3D = player.get_node_or_null("BrokenShin")
	var foot: Node3D = player.get_node_or_null("GiantFoot")
	if not torso or not thigh or not shin or not foot:
		return {"name": "Error", "tagline": "Missing player body parts"}

	var parts: Array[Node3D] = [torso, thigh, shin, foot]

	# Clean up any previous VisualSkin immediately so there is no overlapping ghost frame.
	for part in parts:
		var old_skin := part.get_node_or_null("VisualSkin")
		if old_skin != null:
			part.remove_child(old_skin)
			old_skin.queue_free()

	if clamped == 0:
		for part in parts:
			_set_default_meshes_visible(part, true)
		return {
			"name": "0. Original Stubby",
			"tagline": "Classic stubby orange-shirt Sisyphus + plaster cast third leg",
		}

	for part in parts:
		_set_default_meshes_visible(part, false)

	var proto_script: Variant = PROTOS[clamped]
	proto_script.apply_to_player(torso, thigh, shin, foot)
	return {
		"name": str(proto_script.get_display_name()),
		"tagline": str(proto_script.get_tagline()),
	}


static func _set_default_meshes_visible(part: Node3D, is_vis: bool) -> void:
	for child in part.get_children():
		if child.name == "VisualSkin":
			continue
		if child is MeshInstance3D:
			child.visible = is_vis
