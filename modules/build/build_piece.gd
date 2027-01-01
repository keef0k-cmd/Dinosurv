class_name BuildPiece
extends StaticBody3D
## Поставленный элемент строительства: геометрия из данных, коллизия, сокеты, id/клетка/поворот.

const BuildData := preload("res://data/build/build_data.gd")
const BuildGridScript := preload("res://modules/build/build_grid.gd")
const REPAIR_STEP: float = 0.25
const MODEL_DIR: String = "res://assets/models/buildings/"
const MODEL_SETS: Dictionary = {
	&"storehouse": [
		{"file": "wood-floor", "pos": Vector3(-0.5, 0.0, -0.5), "rot": 0.0},
		{"file": "wood-floor", "pos": Vector3(0.5, 0.0, -0.5), "rot": 0.0},
		{"file": "wood-floor", "pos": Vector3(-0.5, 0.0, 0.5), "rot": 0.0},
		{"file": "wood-floor", "pos": Vector3(0.5, 0.0, 0.5), "rot": 0.0},
		{"file": "structure-wall", "pos": Vector3(-0.5, 0.125, -1.0), "rot": 0.0},
		{"file": "wall-pane-wood", "pos": Vector3(-0.5, 0.125, -1.0), "rot": 0.0},
		{"file": "structure-wall", "pos": Vector3(0.5, 0.125, -1.0), "rot": 0.0},
		{"file": "wall-pane-wood-door", "pos": Vector3(0.5, 0.125, -1.0), "rot": 0.0},
		{"file": "structure-wall", "pos": Vector3(-0.5, 0.125, 1.0), "rot": 0.0},
		{"file": "wall-pane-wood", "pos": Vector3(-0.5, 0.125, 1.0), "rot": 0.0},
		{"file": "structure-wall", "pos": Vector3(0.5, 0.125, 1.0), "rot": 0.0},
		{"file": "wall-pane-wood", "pos": Vector3(0.5, 0.125, 1.0), "rot": 0.0},
		{"file": "structure-wall", "pos": Vector3(-1.0, 0.125, -0.5), "rot": PI * 0.5},
		{"file": "wall-pane-wood", "pos": Vector3(-1.0, 0.125, -0.5), "rot": PI * 0.5},
		{"file": "structure-wall", "pos": Vector3(-1.0, 0.125, 0.5), "rot": PI * 0.5},
		{"file": "wall-pane-wood", "pos": Vector3(-1.0, 0.125, 0.5), "rot": PI * 0.5},
		{"file": "structure-wall", "pos": Vector3(1.0, 0.125, -0.5), "rot": PI * 0.5},
		{"file": "wall-pane-wood", "pos": Vector3(1.0, 0.125, -0.5), "rot": PI * 0.5},
		{"file": "structure-wall", "pos": Vector3(1.0, 0.125, 0.5), "rot": PI * 0.5},
		{"file": "wall-pane-wood", "pos": Vector3(1.0, 0.125, 0.5), "rot": PI * 0.5},
		{"file": "roof", "pos": Vector3(-0.5, 1.125, -0.5), "rot": 0.0},
		{"file": "roof", "pos": Vector3(0.5, 1.125, -0.5), "rot": 0.0},
		{"file": "roof", "pos": Vector3(-0.5, 1.125, 0.5), "rot": 0.0},
		{"file": "roof", "pos": Vector3(0.5, 1.125, 0.5), "rot": 0.0},
	],
	&"forge": [
		{"file": "floor", "pos": Vector3(-0.5, 0.0, -0.5), "rot": 0.0},
		{"file": "floor", "pos": Vector3(0.5, 0.0, -0.5), "rot": 0.0},
		{"file": "floor", "pos": Vector3(-0.5, 0.0, 0.5), "rot": 0.0},
		{"file": "floor", "pos": Vector3(0.5, 0.0, 0.5), "rot": 0.0},
		{"file": "wall", "pos": Vector3(-0.5, 0.0, -1.0), "rot": 0.0},
		{"file": "wall", "pos": Vector3(0.5, 0.0, -1.0), "rot": 0.0},
		{"file": "wall", "pos": Vector3(-0.5, 0.0, 1.0), "rot": 0.0},
		{"file": "wall", "pos": Vector3(0.5, 0.0, 1.0), "rot": 0.0},
		{"file": "wall", "pos": Vector3(-1.0, 0.0, -0.5), "rot": PI * 0.5},
		{"file": "wall", "pos": Vector3(-1.0, 0.0, 0.5), "rot": PI * 0.5},
		{"file": "wall", "pos": Vector3(1.0, 0.0, -0.5), "rot": PI * 0.5},
		{"file": "wall", "pos": Vector3(1.0, 0.0, 0.5), "rot": PI * 0.5},
		{"file": "roof-side", "pos": Vector3(-0.5, 1.0, -1.0), "rot": 0.0},
		{"file": "roof-side", "pos": Vector3(0.5, 1.0, -1.0), "rot": 0.0},
		{"file": "roof-side", "pos": Vector3(-0.5, 1.0, 1.0), "rot": 0.0},
		{"file": "roof-side", "pos": Vector3(0.5, 1.0, 1.0), "rot": 0.0},
		{"file": "barrels", "pos": Vector3(0.6, 0.05, 0.55), "rot": 0.0},
		{"file": "detail-crate", "pos": Vector3(-0.55, 0.05, 0.5), "rot": 0.0},
		{"file": "detail-barrel", "pos": Vector3(-0.6, 0.05, -0.2), "rot": 0.0},
		{"file": "column-wood", "pos": Vector3(0.75, 0.05, -0.75), "rot": 0.0},
	],
	&"tower": [
		{"file": "tower-base", "pos": Vector3(0.0, 0.0, 0.0), "rot": 0.0},
		{"file": "tower", "pos": Vector3(0.0, 1.0, 0.0), "rot": 0.0},
		{"file": "tower", "pos": Vector3(0.0, 2.0, 0.0), "rot": 0.0},
		{"file": "tower", "pos": Vector3(0.0, 3.0, 0.0), "rot": 0.0},
		{"file": "tower-top", "pos": Vector3(0.0, 4.0, 0.0), "rot": 0.0},
		{"file": "tower-edge", "pos": Vector3(0.0, 4.3, 0.0), "rot": 0.0},
	],
}

var edge_pos: Vector3 = Vector3.INF
var piece_id: StringName = &""
var cell: Vector2i = Vector2i.ZERO
var rot_steps: int = 0
var hp: float = 0.0
var max_hp: float = 0.0
var sockets: Array[Dictionary] = []

var is_open: bool = false

var _visual: Node3D = null
var _base_size: Vector3 = Vector3.ONE
var _conn: Dictionary = {}
var _mat: StandardMaterial3D = null
var _base_color: Color = Color.WHITE
var _door_pivot: Node3D = null
var _door_shape: CollisionShape3D = null
var _door_tween: Tween = null
var _cost_cache: Dictionary = {}
var _cost_hp: float = -1.0


func setup(id: StringName, cell_pos: Vector2i, steps: int) -> void:
	piece_id = id
	cell = cell_pos
	rot_steps = posmod(steps, 4)


func _ready() -> void:
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(piece_id)
	_base_size = element.get("size", Vector3.ONE)
	hp = float(element.get("hp", 0.0))
	max_hp = hp
	var footprint: Vector2i = element.get("footprint", Vector2i.ONE)
	var socket_kind: String = String(element.get("socket", ""))
	if String(element.get("attach", "")) == "edge" and edge_pos.is_finite():
		sockets = BuildGridScript.edge_sockets_of(footprint, rot_steps, edge_pos)
	else:
		sockets = BuildGridScript.sockets_of(footprint, cell, rot_steps, socket_kind)
	var color: Color = element.get("color", Color(0.6, 0.5, 0.4, 1.0))
	_base_color = color
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = color
	SurfaceTextures.make_matte(_mat)
	if piece_id in [&"plank_wall", &"plank_door_wall", &"door", &"ceiling", &"stairs", &"roof"]:
		SurfaceTextures.apply_to_material(_mat, "plank", 2.0, 1.5, 0.8, color)

	_visual = Node3D.new()
	_visual.name = "Visual"
	_visual.rotation.y = float(rot_steps) * PI * 0.5
	add_child(_visual)

	var parts: Array = []
	match piece_id:
		&"door_wall", &"plank_door_wall", &"brick_door_wall":
			parts = _wall_parts()
		&"stairs":
			parts = _stair_parts()
	_build_visual(piece_id, _mat, parts)
	_build_collision(piece_id, parts)
	_apply_damage_visual()


func take_damage(amount: float, _source: Node = null) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_apply_damage_visual()
	if hp <= 0.0:
		_break()


func is_alive() -> bool:
	return hp > 0.0


func get_hp() -> float:
	return hp


func set_hp(value: float) -> void:
	hp = clampf(value, 0.0, max_hp) if max_hp > 0.0 else maxf(0.0, value)
	_apply_damage_visual()


func can_interact() -> bool:
	return is_alive() and (piece_id == &"door" or hp < max_hp - 0.01)


func get_interaction_prompt(_actor: Node = null) -> String:
	var damaged: bool = hp < max_hp - 0.01
	var repair_suffix: String = ""
	if damaged:
		repair_suffix = " · Shift+ПКМ — починить (%s)" % _repair_cost_text(_repair_cost())
	if piece_id == &"door":
		return "ПКМ — %s дверь%s" % ["закрыть" if is_open else "открыть", repair_suffix]
	if damaged:
		return "ПКМ — починить (%s)" % _repair_cost_text(_repair_cost())
	return ""


func interact(actor: Node = null) -> void:
	if not can_interact():
		return
	if piece_id == &"door" and not Input.is_key_pressed(KEY_SHIFT):
		if actor != null and not Input.is_action_just_pressed("interact"):
			return
		_toggle_door()
		return
	_try_repair(actor)


func _repair_cost() -> Dictionary:
	if is_equal_approx(hp, _cost_hp):
		return _cost_cache
	var need: Dictionary = {}
	_cost_hp = hp
	_cost_cache = need
	if max_hp <= 0.0:
		return need
	var heal: float = minf(max_hp * REPAIR_STEP, max_hp - hp)
	if heal <= 0.0:
		return need
	var frac: float = heal / max_hp
	var element: Dictionary = BuildData.get_element(piece_id)
	var cost: Dictionary = element.get("cost", {})
	for raw_id in cost:
		var count: int = int(ceil(float(cost[raw_id]) * frac))
		if count > 0:
			need[raw_id] = count
	_cost_cache = need
	return need


func _repair_cost_text(need: Dictionary) -> String:
	if need.is_empty():
		return ""
	return BuildData.cost_text({"cost": need})


func _inventory(actor: Node) -> Node:
	var inv: Node = null
	if actor != null and is_instance_valid(actor):
		inv = actor.get("inventory") as Node
	if inv == null and is_inside_tree():
		var player: Node = get_tree().get_first_node_in_group("player")
		if player != null and is_instance_valid(player):
			inv = player.get("inventory") as Node
	if inv != null and is_instance_valid(inv) and inv.has_method("has_item"):
		return inv
	return null


func _try_repair(actor: Node) -> void:
	var inv: Node = _inventory(actor)
	if inv == null:
		Events.action_failed.emit("Нужен инвентарь для ремонта")
		return
	if max_hp - hp <= 0.01:
		Events.action_failed.emit("Постройка цела")
		return
	var need: Dictionary = _repair_cost()
	if need.is_empty():
		return
	for raw_id in need:
		if not bool(inv.call("has_item", StringName(String(raw_id)), int(need[raw_id]))):
			Events.action_failed.emit("Нужны материалы для ремонта: " + _repair_cost_text(need))
			return
	var spent: Array = []
	for raw_id in need:
		var item_id: StringName = StringName(String(raw_id))
		var count: int = int(need[raw_id])
		if not bool(inv.call("remove_item", item_id, count)):
			for done in spent:
				inv.call("add_item", done["id"], done["n"])
			Events.action_failed.emit("Нужны материалы для ремонта: " + _repair_cost_text(need))
			return
		spent.append({"id": item_id, "n": count})
	set_hp(minf(max_hp, hp + max_hp * REPAIR_STEP))


func set_door_open(open: bool, instant: bool = false) -> void:
	if piece_id != &"door":
		return
	is_open = open
	var target: float = deg_to_rad(-95.0) if open else 0.0
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = null
	if _door_pivot != null and is_instance_valid(_door_pivot):
		if instant:
			_door_pivot.rotation.y = target
		else:
			_door_tween = create_tween()
			_door_tween.tween_property(_door_pivot, "rotation:y", target, 0.25)
	if _door_shape != null and is_instance_valid(_door_shape):
		if instant:
			_door_shape.disabled = open
		else:
			_door_shape.set_deferred("disabled", open)


func get_extra_state() -> Dictionary:
	if piece_id != &"door":
		return {}
	return {"open": is_open}


func apply_extra_state(d: Dictionary) -> void:
	if piece_id == &"door":
		set_door_open(bool(d.get("open", false)), true)


func _toggle_door() -> void:
	Audio.play(&"door_close" if is_open else &"door_open", -6.0, 0.05)
	set_door_open(not is_open)


func _apply_damage_visual() -> void:
	if _mat == null:
		return
	var ratio: float = clampf(hp / max_hp, 0.0, 1.0) if max_hp > 0.0 else 1.0
	var k: float = 0.64 + 0.36 * ratio
	_mat.albedo_color = Color(_base_color.r * k, _base_color.g * k, _base_color.b * k, _base_color.a)


func _break() -> void:
	var manager: Node = get_tree().get_first_node_in_group("build_manager") if is_inside_tree() else null
	if manager != null and is_instance_valid(manager) and manager.has_method("destroy_piece"):
		manager.call("destroy_piece", self)
		return
	Events.building_removed.emit(self)
	queue_free()


func _stair_parts() -> Array:
	var parts: Array = []
	var step_base: float = _base_size.y * 0.5
	for i in 5:
		var step_y: float = -1.25 + 0.25 + 0.5 * float(i) + step_base
		var step_z: float = -2.0 + 0.4 + 0.8 * float(i)
		parts.append({"size": Vector3(2.0, 0.5, 0.8), "pos": Vector3(0.0, step_y, step_z)})
	return parts


func _wall_parts() -> Array:
	var post_y: float = _base_size.y * 0.5
	var post: Vector3 = Vector3(0.4, 2.5, 0.3)
	return [
		{"size": post, "pos": Vector3(1.8, post_y, 0.0)},
		{"size": post, "pos": Vector3(-1.8, post_y, 0.0)},
		{"size": Vector3(4.0, 0.4, 0.3), "pos": Vector3(0.0, 1.05 + post_y, 0.0)},
	]


func _build_visual(id: StringName, mat: StandardMaterial3D, parts: Array = []) -> void:
	if _build_model_visual(id):
		return
	match id:
		&"foundation":
			var base_y: float = _base_size.y * 0.5
			_add_part(mat, _base_size, Vector3(0.0, base_y, 0.0))
			var rim_len: float = 4.0
			var rim_h: float = 0.15
			var rim_t: float = 0.15
			var off: float = rim_len * 0.5 - rim_t * 0.5
			_add_part(mat, Vector3(rim_len, rim_h, rim_t), Vector3(0.0, 0.2 + base_y, off))
			_add_part(mat, Vector3(rim_len, rim_h, rim_t), Vector3(0.0, 0.2 + base_y, -off))
			_add_part(mat, Vector3(rim_t, rim_h, rim_len), Vector3(off, 0.2 + base_y, 0.0))
			_add_part(mat, Vector3(rim_t, rim_h, rim_len), Vector3(-off, 0.2 + base_y, 0.0))
		&"door_wall", &"plank_door_wall", &"brick_door_wall":
			for p in parts:
				_add_part(mat, p["size"], p["pos"])
		&"door":
			_add_part(mat, Vector3(0.08, 2.2, 0.15), Vector3(0.46, 1.1, 0.0))
			_add_part(mat, Vector3(0.08, 2.2, 0.15), Vector3(-0.46, 1.1, 0.0))
			_add_part(mat, Vector3(1.0, 0.08, 0.15), Vector3(0.0, 2.24, 0.0))
			_door_pivot = Node3D.new()
			_door_pivot.name = "DoorPivot"
			_door_pivot.position = Vector3(-0.46, 0.0, 0.0)
			_visual.add_child(_door_pivot)
			_add_part_to(_door_pivot, mat, Vector3(0.92, 2.05, 0.08), Vector3(0.46, 1.025, 0.0))
			for i in 3:
				var plank_y: float = 0.45 + float(i) * 0.575
				_add_part_to(_door_pivot, mat, Vector3(0.86, 0.12, 0.1), Vector3(0.46, plank_y, 0.06))
			_add_part_to(_door_pivot, mat, Vector3(0.06, 0.24, 0.08), Vector3(0.84, 1.0, 0.07))
		&"stairs":
			for p in parts:
				_add_part(mat, p["size"], p["pos"])
		&"roof":
			var slope_half: float = (0.2 * cos(PI / 6.0) + 2.2 * sin(PI / 6.0)) * 0.5
			var slope: Vector3 = Vector3(4.0, 0.2, 2.2)
			_add_part(mat, slope, Vector3(0.0, slope_half, -0.9), Vector3(-PI / 6.0, 0.0, 0.0))
			_add_part(mat, slope, Vector3(0.0, slope_half, 0.9), Vector3(PI / 6.0, 0.0, 0.0))
		_:
			_add_part(mat, _base_size, Vector3(0.0, _base_size.y * 0.5, 0.0))


func _build_model_visual(piece_id: StringName) -> bool:
	if not MODEL_SETS.has(piece_id):
		return false
	var parts: Array = MODEL_SETS[piece_id]
	var holder: Node3D = Node3D.new()
	holder.name = "Model"
	for raw in parts:
		var part: Dictionary = raw
		var path: String = MODEL_DIR + String(part.get("file", "")) + ".glb"
		if not ResourceLoader.exists(path):
			holder.free()
			return false
		var packed: PackedScene = load(path) as PackedScene
		if packed == null:
			holder.free()
			return false
		var node: Node = packed.instantiate()
		if not (node is Node3D):
			node.free()
			holder.free()
			return false
		var piece: Node3D = node as Node3D
		var pos: Vector3 = part.get("pos", Vector3.ZERO)
		piece.position = pos
		piece.rotation.y = float(part.get("rot", 0.0))
		for child in piece.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			for i in range(mi.mesh.get_surface_count()):
				var src: Material = mi.get_active_material(i)
				if src is StandardMaterial3D:
					var mat: StandardMaterial3D = src.duplicate() as StandardMaterial3D
					SurfaceTextures.make_matte(mat)
					mi.set_surface_override_material(i, mat)
		holder.add_child(piece)
	var bounds: Array = _model_bounds(holder, Transform3D.IDENTITY, AABB(), false)
	if not bool(bounds[1]):
		holder.free()
		return false
	var box: AABB = bounds[0]
	if box.size.x <= 0.0 or box.size.y <= 0.0 or box.size.z <= 0.0:
		holder.free()
		return false
	var center: Vector3 = box.position + box.size * 0.5
	var k: Vector3 = Vector3(_base_size.x / box.size.x, _base_size.y / box.size.y, _base_size.z / box.size.z)
	holder.scale = k
	holder.position = Vector3(-center.x * k.x, -box.position.y * k.y, -center.z * k.z)
	_visual.add_child(holder)
	return true


func _model_bounds(node: Node, xf: Transform3D, acc: AABB, has_box: bool) -> Array:
	var out_aabb: AABB = acc
	var out_has: bool = has_box
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var box: AABB = xf * mi.get_aabb()
			out_aabb = out_aabb.merge(box) if out_has else box
			out_has = true
	for child in node.get_children():
		var r: Array = _model_bounds(child, xf, out_aabb, out_has)
		out_aabb = r[0]
		out_has = r[1]
	return [out_aabb, out_has]


func _build_collision(id: StringName, parts: Array = []) -> void:
	match id:
		&"door_wall", &"plank_door_wall", &"brick_door_wall":
			pass
		&"stairs":
			pass
		&"door":
			parts.append({"size": Vector3(0.08, 2.2, 0.2), "pos": Vector3(0.46, 1.1, 0.0)})
			parts.append({"size": Vector3(0.08, 2.2, 0.2), "pos": Vector3(-0.46, 1.1, 0.0)})
			_door_shape = CollisionShape3D.new()
			_door_shape.name = "DoorShape"
			var leaf: BoxShape3D = BoxShape3D.new()
			leaf.size = Vector3(0.92, 2.05, 0.16)
			_door_shape.shape = leaf
			_door_shape.position = _rotate_local(Vector3(0.0, 1.025, 0.0), rot_steps)
			_door_shape.rotation.y = float(rot_steps) * PI * 0.5
			add_child(_door_shape)
		_:
			parts.append({"size": _base_size, "pos": Vector3(0.0, _base_size.y * 0.5, 0.0)})
	var index: int = 0
	for part in parts:
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.name = "Collision" if index == 0 else "Collision%d" % (index + 1)
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = part["size"]
		shape.shape = box_shape
		shape.position = _rotate_local(part["pos"], rot_steps)
		shape.rotation.y = float(rot_steps) * PI * 0.5
		add_child(shape)
		index += 1


func _add_part(mat: StandardMaterial3D, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	_add_part_to(_visual, mat, size, pos, rot)


func _add_part_to(parent: Node3D, mat: StandardMaterial3D, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var part: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	part.mesh = box
	part.material_override = mat
	part.position = pos
	part.rotation = rot
	parent.add_child(part)


func _rotate_local(pos: Vector3, steps: int) -> Vector3:
	var r: Vector3 = pos
	match posmod(steps, 4):
		1:
			r = Vector3(pos.z, pos.y, -pos.x)
		2:
			r = Vector3(-pos.x, pos.y, -pos.z)
		3:
			r = Vector3(-pos.z, pos.y, pos.x)
	return r


func set_socket_connected(socket_name: StringName, connected: bool) -> void:
	_conn[socket_name] = connected
	if _visual == null:
		return
	var axis: Vector2i = BuildGridScript.socket_dir(socket_name, 0)
	var sx: float = 1.0
	var sz: float = 1.0
	if axis.x != 0 and _axis_connected(Vector2i(1, 0)):
		sx = (_base_size.x + 0.1) / _base_size.x
	if axis.y != 0 and _axis_connected(Vector2i(0, 1)):
		sz = (_base_size.z + 0.1) / _base_size.z
	if axis == Vector2i.ZERO:
		if _axis_connected(Vector2i(1, 0)):
			sx = (_base_size.x + 0.1) / _base_size.x
		if _axis_connected(Vector2i(0, 1)):
			sz = (_base_size.z + 0.1) / _base_size.z
	_visual.scale = Vector3(sx, 1.0, sz)


func _axis_connected(axis: Vector2i) -> bool:
	for key in _conn.keys():
		if not bool(_conn[key]):
			continue
		var dir: Vector2i = BuildGridScript.socket_dir(key, 0)
		if dir.x != 0 and axis.x != 0:
			return true
		if dir.y != 0 and axis.y != 0:
			return true
	return false
