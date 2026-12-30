extends RefCounted

const RELATIONS: Dictionary = {
	"marsh": {
		"marsh": 100,
		"mountain": -50,
		"forest": 25,
		"coast": -20,
	},
	"mountain": {
		"marsh": -50,
		"mountain": 100,
		"forest": 15,
		"coast": -30,
	},
	"forest": {
		"marsh": 25,
		"mountain": 15,
		"forest": 100,
		"coast": 40,
	},
	"coast": {
		"marsh": -20,
		"mountain": -30,
		"forest": 40,
		"coast": 100,
	},
}

const NEUTRAL_VALUE: int = 0
const RELATION_PRICE_MIN: float = 0.85
const RELATION_PRICE_MAX: float = 1.15

func get_relation(race_a: String, race_b: String) -> int:
	if not RELATIONS.has(race_a) or not RELATIONS[race_a].has(race_b):
		return NEUTRAL_VALUE
	return int(RELATIONS[race_a][race_b])

func get_price_mult(race_a: String, race_b: String) -> float:
	if race_a == race_b:
		return 1.0
	if not RELATIONS.has(race_a) or not RELATIONS.has(race_b):
		return 1.0
	var value: float = float(get_relation(race_a, race_b))
	var t: float = clampf((value + 100.0) / 200.0, 0.0, 1.0)
	return lerpf(RELATION_PRICE_MIN, RELATION_PRICE_MAX, t)

func get_all_pairs() -> Array:
	var pairs: Array = []
	for race_a in RELATIONS:
		for race_b in RELATIONS[race_a]:
			pairs.append({
				"a": race_a,
				"b": race_b,
				"relation": int(RELATIONS[race_a][race_b]),
			})
	return pairs

func describe() -> String:
	return "расы %d, пар %d, множитель %.2f..%.2f" % [RELATIONS.size(), get_all_pairs().size(), RELATION_PRICE_MIN, RELATION_PRICE_MAX]
