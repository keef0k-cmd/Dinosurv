class_name LodManager
extends Node

const TICK := 0.35
const RES_SHOW := 60.0
const RES_HIDE := 66.0
const ACTOR_SHOW := 45.0
const ACTOR_HIDE := 50.0
const SCAN_INTERVAL := 1.0
const PLAYER_INTERVAL := 1.0
const _SCAN_GROUPS: Array = [
	["resource_node", RES_SHOW, RES_HIDE],
	["npc", ACTOR_SHOW, ACTOR_HIDE],
	["creature", ACTOR_SHOW, ACTOR_HIDE],
]

var _acc := 0.0
var _scan_t := -1.0
var _player: Node3D = null
var _player_t := -1.0
var _scan: Dictionary = {}
var _refs: Dictionary = {}

func _process(delta: float) -> void:
	_acc += delta
	if _acc < TICK:
		return
	_acc -= TICK
	_refresh()

func _rescan() -> void:
	_scan.clear()
	for g in _SCAN_GROUPS:
		var list: Array = []
		for n in get_tree().get_nodes_in_group(String(g[0])):
			if n == null or not is_instance_valid(n):
				continue
			list.append(n)
		_scan[String(g[0])] = list
	_prune_refs()

func _prune_refs() -> void:
	if _refs.is_empty():
		return
	var dead: Array = []
	for id in _refs:
		var pair: Array = _refs.get(id, []) as Array
		if pair.size() != 3 or pair[0] == null or not is_instance_valid(pair[0]) or (pair[1] != null and not is_instance_valid(pair[1])):
			dead.append(id)
	for id in dead:
		_refs.erase(id)

func _apply_cached(list: Array, pp: Vector3, show_d: float, hide_d: float) -> void:
	var alive: Array = []
	for n in list:
		if n == null or not is_instance_valid(n) or (n as Node).is_queued_for_deletion():
			continue
		alive.append(n)
		_apply(n, pp, show_d, hide_d)
	if alive.size() != list.size():
		list.assign(alive)

func _player_node(now: float) -> Node3D:
	if _player != null and is_instance_valid(_player) and _player.is_inside_tree() and _player_t >= 0.0 and now - _player_t < PLAYER_INTERVAL:
		return _player
	_player_t = now
	_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player

func _refresh() -> void:
	var now: float = Time.get_ticks_msec() * 0.001
	var p: Node3D = _player_node(now)
	if p == null or not is_instance_valid(p) or not p.is_inside_tree():
		return
	var pp: Vector3 = p.global_position
	if _scan_t < 0.0 or now - _scan_t >= SCAN_INTERVAL:
		_scan_t = now
		_rescan()
	for g in _SCAN_GROUPS:
		var list: Array = _scan.get(String(g[0]), []) as Array
		_apply_cached(list, pp, float(g[1]), float(g[2]))

func _apply(node: Node, pp: Vector3, show_d: float, hide_d: float) -> void:
	var n3 := node as Node3D
	if n3 == null or not n3.is_inside_tree():
		return
	var d: float = n3.global_position.distance_to(pp)
	var id: int = node.get_instance_id()
	var pair: Array = _refs.get(id, []) as Array
	if pair.size() != 3 or pair[0] == null or not is_instance_valid(pair[0]) or (pair[1] != null and not is_instance_valid(pair[1])):
		var nv: Node = node.get_node_or_null("Visual")
		var nm: Node = nv.find_child("Model", true, false) if nv != null else null
		pair = [nv, nm, null]
		_refs[id] = pair
	var v: Node = pair[0] as Node
	var m: Node = pair[1] as Node
	var prev: Variant = pair[2]
	var was: bool = (v is Node3D) and (v as Node3D).visible
	var vis_on: bool = d <= show_d or (was and d <= hide_d)
	if v is Node3D:
		(v as Node3D).visible = vis_on
	if m != null:
		if vis_on:
			if prev != true:
				m.set_process(true)
				pair[2] = true
		elif m.has_method("rest_now"):
			m.call("rest_now")
			if prev != false:
				m.set_process(false)
				pair[2] = false
		elif prev != false:
			m.set_process(false)
			pair[2] = false
