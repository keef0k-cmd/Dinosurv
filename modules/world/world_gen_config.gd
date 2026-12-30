class_name WorldGenConfig
extends RefCounted
## Настройки бесконечного мира: сид по умолчанию, высоты, шумы, пороги биомов и чанки.

const DEFAULT_SEED: int = 20260101
const MIN_HEIGHT: float = -8.0
const SEA_LEVEL: float = 0.0
const MAX_HEIGHT: float = 52.0
const FLAT_RADIUS: float = 24.0
const CONTINENT_FREQ: float = 0.0006
const CONTINENT_AMPLITUDE: float = 22.0
const HILLS_FREQ: float = 0.0028
const HILL_HEIGHT: float = 6.0
const HILLS2_FREQ: float = 0.0012
const HILL2_HEIGHT: float = 3.0
const MOUNTAIN_FREQ: float = 0.0052
const MOUNTAIN_HEIGHT: float = 32.0
const SAND_HEIGHT: float = 1.0
const SAND_MIN: float = 0.05
const STONE_HEIGHT: float = 10.0
const SNOW_HEIGHT: float = 20.0
const MOIST_FREQ: float = 0.004
const RIVER_FREQ: float = 0.0030
const RIVER_WIDTH: float = 0.036
const RIVER_DEPTH: float = 2.4
const RIVER_WATER_DEPTH: float = 1.5
const RIVER_CONT_LO: float = 0.30
const RIVER_CONT_HI: float = 0.52
const RIVER_SPAWN_FROM: float = 32.0
const RIVER_SPAWN_FULL: float = 64.0
const RIVERS_ENABLED: bool = false

const WORLD_TYPES: Dictionary = {
	"standard": "Стандартный",
	"forest": "Лесной",
	"mountain": "Горный",
}

static var world_name: String = "Новый мир"
static var world_type: String = "standard"
static var pending_active: bool = false
static var pending_name: String = "Новый мир"
static var pending_type: String = "standard"
static var pending_seed: int = DEFAULT_SEED
static var pending_spawn: Vector3 = Vector3.ZERO
static var skip_menu_once: bool = false


static func random_seed() -> int:
	return randi() % 1000000000 + 1


const CELL: float = 4.0
const CHUNK_CELLS: int = 16
const CHUNK_SIZE: float = CELL * CHUNK_CELLS
const LOAD_RADIUS: int = 4
const UNLOAD_RADIUS: int = 5
const CHUNKS_PER_FRAME: int = 2
const CHUNK_BUDGET_US: int = 4000
const SEA_PLANE_SIZE: float = 2000.0
const VILLAGE_REGION: float = 600.0
const REGION_VILLAGES: int = 1
const REGION_VILLAGE_MIN_HEIGHT: float = 2.0
const CAVE_INTERIOR_ORIGIN: Vector3 = Vector3(2000.0, 60.0, 2000.0)
const CAVE_BOX_HALF: float = 6.5
const CAVE_MIN_DIST: float = 60.0
const CAVE_MAX_DIST: float = 140.0
const CAVE_RNG_SALT: int = 5813
const CAVE_RING2_MIN: float = 140.0
const CAVE_RING2_MAX: float = 260.0
const CAVE_RING3_MIN: float = 260.0
const CAVE_RING3_MAX: float = 420.0
const CAVE_RING4_MIN: float = 420.0
const CAVE_RING4_MAX: float = 620.0
const CAVE_RING_SAMPLES: int = 32
