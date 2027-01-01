class_name Interactable
extends StaticBody3D
## База для всего, с чем можно взаимодействовать.

@export var display_name: String = "Объект"

signal interacted(actor: Node)


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("saveable")


func can_interact() -> bool:
	return true


## actor может быть null — тогда подсказка без контекста.
func get_interaction_prompt(_actor: Node = null) -> String:
	return "ПКМ — взаимодействовать: %s" % display_name


func interact(actor: Node) -> void:
	if not can_interact():
		return
	interacted.emit(actor)
	_on_interact(actor)


func _on_interact(_actor: Node) -> void:
	pass


func interact_release(_actor: Node) -> void:
	pass


func get_save_data() -> Dictionary:
	return {}


func load_save_data(_data: Dictionary) -> void:
	pass
