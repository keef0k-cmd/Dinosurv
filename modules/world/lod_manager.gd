class_name LodManager
extends Node

const TICK := 0.35
const RES_SHOW := 60.0
const RES_HIDE := 66.0
const ACTOR_SHOW := 45.0
const ACTOR_HIDE := 50.0

var _acc := 0.0

func _process(delta: float) -> void:
	_acc += delta
	if _acc < TICK:
		return
	_acc -= TICK
	_refresh()

func _refresh() -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if p == null or not is_instance_valid(p) or not p.is_inside_tree():
		return
	var pp: Vector3 = p.global_position
	for n in get_tree().get_nodes_in_group("resource_node"):
		_apply(n, pp, RES_SHOW, RES_HIDE)
	for n in get_tree().get_nodes_in_group("npc"):
		_apply(n, pp, ACTOR_SHOW, ACTOR_HIDE)
	for n in get_tree().get_nodes_in_group("creature"):
		_apply(n, pp, ACTOR_SHOW, ACTOR_HIDE)

func _apply(node: Node, pp: Vector3, show_d: float, hide_d: float) -> void:
	if node == null or not is_instance_valid(node) or not node.is_inside_tree() or node.is_queued_for_deletion():
		return
	var n3 := node as Node3D
	if n3 == null:
		return
	var d: float = n3.global_position.distance_to(pp)
	var v := node.get_node_or_null("Visual")
	var was: bool = (v is Node3D) and (v as Node3D).visible
	var vis_on: bool = d <= show_d or (was and d <= hide_d)
	if v is Node3D:
		(v as Node3D).visible = vis_on
	var m := v.find_child("Model", true, false) if v != null else null
	if m != null:
		m.set_process(vis_on)
