extends RefCounted
## ФАЙЛ ДАННЫХ ДЕРЕВА НАВЫКОВ.
## Опыт растёт от действий. Уровень повышается автоматически при достижении порога.
## effect_per_level — бонусы за каждый уровень. Другие системы читают их через
## SkillComponent.get_modifier_total("имя_бонуса").

func get_skills() -> Dictionary:
	return {
		"gathering": {
			"name": "Собирательство",
			"max_level": 20,
			"base_xp": 8.0,
			"xp_growth": 1.35,
			"effect_per_level": {"gather_bonus": 0.02},
		},
		"woodcutting": {
			"name": "Лесозаготовка",
			"max_level": 20,
			"base_xp": 10.0,
			"xp_growth": 1.40,
			"effect_per_level": {"wood_yield_bonus": 0.03, "tool_save_chance": 0.01},
		},
		"mining": {
			"name": "Горное дело",
			"max_level": 20,
			"base_xp": 12.0,
			"xp_growth": 1.40,
			"effect_per_level": {"ore_yield_bonus": 0.03},
		},
		"hunting": {
			"name": "Охота",
			"max_level": 20,
			"base_xp": 14.0,
			"xp_growth": 1.42,
			"effect_per_level": {"loot_bonus": 0.04, "tool_save_chance": 0.005},
		},
		"skinning": {
			"name": "Снятие шкур",
			"max_level": 20,
			"base_xp": 12.0,
			"xp_growth": 1.4,
			"effect_per_level": {"loot_bonus": 0.03},
		},
		"fishing": {
			"name": "Рыбалка",
			"max_level": 20,
			"base_xp": 12.0,
			"xp_growth": 1.4,
			"effect_per_level": {"catch_chance": 0.02},
		},
		"combat": {
			"name": "Бой",
			"max_level": 20,
			"base_xp": 16.0,
			"xp_growth": 1.45,
			"effect_per_level": {"kill_xp_bonus": 0.04},
		},
		"building": {
			"name": "Строительство",
			"max_level": 20,
			"base_xp": 12.0,
			"xp_growth": 1.40,
			"effect_per_level": {"build_speed_bonus": 0.03},
		},
		"survival": {
			"name": "Выживание",
			"max_level": 20,
			"base_xp": 10.0,
			"xp_growth": 1.40,
			"effect_per_level": {"hunger_rate_reduction": 0.02, "craft_xp_bonus": 0.03},
		},
		"research": {
			"name": "Исследование",
			"max_level": 20,
			"base_xp": 15.0,
			"xp_growth": 1.50,
			"effect_per_level": {"research_speed_bonus": 0.03},
		},
		"trade": {
			"name": "Торговля",
			"max_level": 20,
			"base_xp": 15.0,
			"xp_growth": 1.50,
			"effect_per_level": {"trade_discount": 0.02},
		},
		"taming": {
			"name": "Приручение",
			"max_level": 20,
			"base_xp": 25.0,
			"xp_growth": 1.45,
			"effect_per_level": {"tame_chance_plus": 0.01},
		},
		"dino_keeping": {
			"name": "Уход за стадом",
			"max_level": 20,
			"base_xp": 20.0,
			"xp_growth": 1.4,
			"effect_per_level": {"egg_extra_chance": 0.02},
		},
	}
