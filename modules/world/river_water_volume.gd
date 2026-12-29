extends Node3D
## Объём речной воды: уровень берётся из Terrain.river_water_level по маске русла.
## Входит в группу "water", чтобы персонажи могли плавать в реках.


func _ready() -> void:
	add_to_group("water")


func depth_at(point: Vector3) -> float:
	if Terrain.river_mask_at(point.x, point.z) <= 0.05:
		return 0.0
	return maxf(Terrain.river_water_level(point.x, point.z) - point.y, 0.0)


func is_point_underwater(point: Vector3) -> bool:
	if Terrain.river_mask_at(point.x, point.z) <= 0.05:
		return false
	return point.y < Terrain.river_water_level(point.x, point.z)
