extends MeshInstance3D
## Море: плоскость следует за игроком шагом чанка, всегда на уровне SEA_LEVEL.
## Узел Water (WaterVolume) едет вместе с морем; Water1/Water2 (WaterSource) не двигаются.

var _player: Node3D = null
var _water: Node3D = null
var _chunk_x: float = INF
var _chunk_z: float = INF


func _ready() -> void:
	position.y = WorldGenConfig.SEA_LEVEL - 0.02
	if mesh is PlaneMesh:
		mesh.size = Vector2(WorldGenConfig.SEA_PLANE_SIZE, WorldGenConfig.SEA_PLANE_SIZE)
	if get_node_or_null("Reflection") == null:
		var refl: Node = load("res://modules/world/sea_reflection.gd").new()
		refl.name = "Reflection"
		add_child(refl)
	_cache_water()


func _cache_water() -> void:
	var parent: Node = get_parent()
	if parent != null:
		var w: Node = parent.get_node_or_null("Water")
		if w != null and w is Node3D:
			_water = w as Node3D
			return
	for node in get_tree().get_nodes_in_group("water"):
		if node != null and is_instance_valid(node) and node is Node3D and not node.is_in_group("water_source"):
			_water = node as Node3D
			return


func _find_player() -> Node3D:
	if _player != null and is_instance_valid(_player):
		return _player
	_player = null
	var node: Node = get_tree().get_first_node_in_group("player")
	if node is Node3D:
		_player = node as Node3D
	return _player


func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	var p: Vector3 = Terrain.spawn_center
	var player: Node3D = _find_player()
	if player != null:
		p = player.global_position
	var sx: float = floorf(p.x / WorldGenConfig.CHUNK_SIZE) * WorldGenConfig.CHUNK_SIZE
	var sz: float = floorf(p.z / WorldGenConfig.CHUNK_SIZE) * WorldGenConfig.CHUNK_SIZE
	if sx == _chunk_x and sz == _chunk_z:
		return
	_chunk_x = sx
	_chunk_z = sz
	global_position = Vector3(sx, WorldGenConfig.SEA_LEVEL - 0.02, sz)
	_move_water(sx, sz)


func _move_water(sx: float, sz: float) -> void:
	if _water == null or not is_instance_valid(_water):
		_cache_water()
	if _water == null or not is_instance_valid(_water):
		return
	_water.global_position = Vector3(sx, _water.global_position.y, sz)
