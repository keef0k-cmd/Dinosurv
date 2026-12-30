extends RefCounted

const EGG_ITEM_ID: String = "egg"
const TAMED_EGG_ITEM_ID: String = "dino_egg"
const TAMED_EGG_INTERVAL_DAYS: int = 1
const RESPAWN_SECONDS: float = 300.0
const NEST_HERBIVORE: String = "herbivore"
const NEST_PREDATOR: String = "predator"
const NEST_SCAVENGER: String = "scavenger"
const NEST_FLYER: String = "flyer"

func get_nests() -> Dictionary:
	return {
		"herbivore": {
			"egg_item_id": EGG_ITEM_ID,
			"nest_chance": 0.45,
			"eggs_per_nest": [2, 4],
			"guard_male": false,
			"guard_count": 0,
			"respawn_seconds": RESPAWN_SECONDS,
		},
		"predator": {
			"egg_item_id": EGG_ITEM_ID,
			"nest_chance": 0.3,
			"eggs_per_nest": [1, 3],
			"guard_male": true,
			"guard_count": 1,
			"respawn_seconds": RESPAWN_SECONDS,
		},
		"scavenger": {
			"egg_item_id": EGG_ITEM_ID,
			"nest_chance": 0.3,
			"eggs_per_nest": [2, 3],
			"guard_male": false,
			"guard_count": 0,
			"respawn_seconds": RESPAWN_SECONDS,
		},
		"flyer": {
			"egg_item_id": EGG_ITEM_ID,
			"nest_chance": 0.4,
			"eggs_per_nest": [1, 2],
			"guard_male": false,
			"guard_count": 0,
			"respawn_seconds": RESPAWN_SECONDS,
		},
	}

func get_nest(type_id: String) -> Dictionary:
	return get_nests().get(type_id, {})
