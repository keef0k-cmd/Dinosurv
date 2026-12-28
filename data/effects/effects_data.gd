extends RefCounted

const EFFECTS: Dictionary = {
	"herbal_tea": {"duration": 30.0, "speed": 1.0, "hunger_drain": 0.8, "heal_rate": 2.0},
	"cooked_meat": {"duration": 60.0, "speed": 1.0, "hunger_drain": 0.5, "heal_rate": 1.0},
	"jerky": {"duration": 90.0, "speed": 1.05, "hunger_drain": 0.6, "heal_rate": 0.0},
	"healing_salve": {"duration": 20.0, "speed": 1.0, "hunger_drain": 1.0, "heal_rate": 1.5},
	"strong_tonic": {"duration": 45.0, "speed": 1.15, "hunger_drain": 1.0, "heal_rate": 0.0},
}
