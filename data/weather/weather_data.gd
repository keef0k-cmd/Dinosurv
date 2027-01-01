extends RefCounted

const TYPES: Array[String] = ["clear", "clear", "rain", "snow", "fog", "wind"]

const NAMES: Dictionary = {
	"clear": "Ясно",
	"rain": "Дождь",
	"snow": "Снег",
	"fog": "Туман",
	"wind": "Ветер",
}

const BIOME_WEIGHTS: Dictionary = {
	"water": {"clear": 3, "wind": 3, "fog": 2, "rain": 1},
	"sand": {"clear": 4, "wind": 2, "rain": 1},
	"snow": {"clear": 1, "snow": 5, "wind": 1, "fog": 1},
	"stone": {"clear": 2, "wind": 3, "fog": 2, "rain": 1},
	"forest": {"clear": 1, "fog": 2, "rain": 2, "wind": 1},
	"grass": {"clear": 3, "rain": 2, "wind": 2, "fog": 1},
	"dirt": {"clear": 3, "wind": 2, "rain": 1},
	"river": {"clear": 1, "fog": 2, "rain": 2},
}
