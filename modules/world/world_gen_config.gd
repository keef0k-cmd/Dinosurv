class_name WorldGenConfig
extends RefCounted
## Настройки бесконечного мира: сид по умолчанию, высоты, шумы, пороги биомов и чанки.

const DEFAULT_SEED: int = 20260101
const MIN_HEIGHT: float = -8.0
const SEA_LEVEL: float = 0.0
const MAX_HEIGHT: float = 40.0
const FLAT_RADIUS: float = 24.0
const CONTINENT_FREQ: float = 0.0006
const CONTINENT_AMPLITUDE: float = 22.0
const HILLS_FREQ: float = 0.0028
const HILL_HEIGHT: float = 1.5
const MOUNTAIN_FREQ: float = 0.0052
const MOUNTAIN_HEIGHT: float = 22.0
const SAND_HEIGHT: float = 0.6
const SAND_MIN: float = -0.3
const STONE_HEIGHT: float = 12.0
const SNOW_HEIGHT: float = 24.0
const MOIST_FREQ: float = 0.004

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
const SEA_PLANE_SIZE: float = 2000.0
const VILLAGE_REGION: float = 600.0
const REGION_VILLAGES: int = 1
const REGION_VILLAGE_MIN_HEIGHT: float = 2.0
