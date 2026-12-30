extends Interactable

var card_id: String = ""
var kind: String = ""
var prompt_name: String = "осмотреть"
var _shown: bool = false


func _ready() -> void:
	super._ready()
	remove_from_group(&"saveable")
	add_to_group(&"cave_lore")


func can_interact() -> bool:
	return true


func get_interaction_prompt(_actor: Node = null) -> String:
	return "ПКМ — %s" % prompt_name


func interact(actor: Node) -> void:
	if not can_interact():
		return
	interacted.emit(actor)
	_on_interact(actor)


func _on_interact(_actor: Node) -> void:
	_shown = false
	if card_id.is_empty():
		return
	var overlay: Node = get_tree().get_first_node_in_group(&"guide_overlay")
	if overlay != null and overlay.has_method("show_lore_card"):
		_shown = bool(overlay.call("show_lore_card", card_id))


func was_shown() -> bool:
	return _shown


func get_card_id() -> String:
	return card_id


func get_lore_kind() -> String:
	return kind


func get_save_data() -> Dictionary:
	return {}


func load_save_data(_data: Dictionary) -> void:
	pass
