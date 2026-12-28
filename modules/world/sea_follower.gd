extends MeshInstance3D
## Море: плоскость следует за игроком шагом чанка, всегда на уровне SEA_LEVEL.
## Узел Water (WaterVolume) едет вместе с морем; Water1/Water2 (WaterSource) не двигаются.

func _ready() -> void:
	position.y = WorldGenConfig.SEA_LEVEL
	if mesh is PlaneMesh:
		mesh.size = Vector2(WorldGenConfig.SEA_PLANE_SIZE, WorldGenConfig.SEA_PLANE_SIZE)


func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	var p: Vector3 = Terrain.spawn_center
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and is_instance_valid(player) and player is Node3D:
		p = (player as Node3D).global_position
	var sx: float = floorf(p.x / WorldGenConfig.CHUNK_SIZE) * WorldGenConfig.CHUNK_SIZE
	var sz: float = floorf(p.z / WorldGenConfig.CHUNK_SIZE) * WorldGenConfig.CHUNK_SIZE
	global_position = Vector3(sx, WorldGenConfig.SEA_LEVEL, sz)
	_move_water(sx, sz)


func _move_water(sx: float, sz: float) -> void:
	var water: Node = null
	var parent: Node = get_parent()
	if parent != null:
		water = parent.get_node_or_null("Water")
	if water == null or not (water is Node3D):
		water = null
		for node in get_tree().get_nodes_in_group("water"):
			if node != null and is_instance_valid(node) and node is Node3D and not node.is_in_group("water_source"):
				water = node
				break
	if water == null or not (water is Node3D):
		return
	var wn: Node3D = water as Node3D
	wn.global_position = Vector3(sx, wn.global_position.y, sz)
