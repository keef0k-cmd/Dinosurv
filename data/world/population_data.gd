extends RefCounted
## ФАЙЛ ДАННЫХ СПАВНА НАСЕЛЕНИЯ (этап 50.2).
##
## Числа — дефолты из открытых вопросов Q63/Q64/Q65/Q68 (приняты):
##   деревень на мир — 4 старых + 2 пещерных = 6 (region_size/villages_per_region
##     повторяют WorldGenConfig.VILLAGE_REGION / REGION_VILLAGES, не менять);
##   НПС на деревню 6–10, активных ≤ 120, всего ≤ 400;
##   рост: 1 житель и 1 дом за 24 ч игрового времени, потолок 10 жителей / 6 домов;
##   дом: спальных мест 2–4 (как village.gd HUT_BEDS_MIN/MAX), склад 24;
##   разрыв между деревнями ≥ 250 м, от центра спавна ≥ 120 м.
## EPOCH_CAPS — потолок населения по id эпох из data/epochs/epochs_data.gd
## (stone_age, tribal, bronze_age, iron_age), растёт до MAX_TOTAL_NPCS.

const MAX_VILLAGES_TOTAL: int = 6
const VILLAGE_REGION_DISTANCE: float = 250.0
const MIN_CENTER_DISTANCE: float = 120.0
const REGION_SIZE: float = 600.0
const VILLAGES_PER_REGION: int = 1
const NPCS_PER_VILLAGE_MIN: int = 6
const NPCS_PER_VILLAGE_MAX: int = 10
const MAX_ACTIVE_NPCS: int = 120
const MAX_TOTAL_NPCS: int = 400
const GROWTH_RESIDENT_HOURS: int = 24
const GROWTH_HUT_HOURS: int = 24
const MAX_RESIDENTS_PER_VILLAGE: int = 10
const MAX_HUTS_PER_VILLAGE: int = 6
const HUT_BEDS_MIN: int = 2
const HUT_BEDS_MAX: int = 4
const DEPOT_CAPACITY: int = 24

const EPOCH_CAPS: Dictionary = {
	"stone_age": 150,
	"tribal": 250,
	"bronze_age": 350,
	"iron_age": 400,
}

func get_cap(epoch_id: String) -> int:
	if EPOCH_CAPS.has(epoch_id):
		return int(EPOCH_CAPS[epoch_id])
	return MAX_TOTAL_NPCS

func get_defaults() -> Dictionary:
	return {
		"max_villages_total": MAX_VILLAGES_TOTAL,
		"village_region_distance": VILLAGE_REGION_DISTANCE,
		"min_center_distance": MIN_CENTER_DISTANCE,
		"region_size": REGION_SIZE,
		"villages_per_region": VILLAGES_PER_REGION,
		"npcs_per_village_min": NPCS_PER_VILLAGE_MIN,
		"npcs_per_village_max": NPCS_PER_VILLAGE_MAX,
		"max_active_npcs": MAX_ACTIVE_NPCS,
		"max_total_npcs": MAX_TOTAL_NPCS,
		"growth_resident_hours": GROWTH_RESIDENT_HOURS,
		"growth_hut_hours": GROWTH_HUT_HOURS,
		"max_residents_per_village": MAX_RESIDENTS_PER_VILLAGE,
		"max_huts_per_village": MAX_HUTS_PER_VILLAGE,
		"hut_beds_min": HUT_BEDS_MIN,
		"hut_beds_max": HUT_BEDS_MAX,
		"depot_capacity": DEPOT_CAPACITY,
		"epoch_caps": EPOCH_CAPS,
	}

func describe() -> String:
	return "деревень %d, НПС %d–%d, активных ≤ %d, всего ≤ %d, разрыв ≥ %d м" % [
		MAX_VILLAGES_TOTAL, NPCS_PER_VILLAGE_MIN, NPCS_PER_VILLAGE_MAX,
		MAX_ACTIVE_NPCS, MAX_TOTAL_NPCS, int(VILLAGE_REGION_DISTANCE),
	]
