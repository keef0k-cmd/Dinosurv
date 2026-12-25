extends RefCounted
## ФАЙЛ ДАННЫХ ЭПОХ ЦИВИЛИЗАЦИИ.
##
## Игра начинается в каменном веке и идёт к железу. Эпоха открывается,
## когда прокачаны нужные навыки. Каждая эпоха:
##   - повышает сложность крафта (craft_difficulty),
##   - добавляет рецепты (у рецепта в recipes_data.gd есть поле era),
##   - меняет то, каких НПС можно встретить (npcs).
##
## requires — навыки, нужные для перехода в эпоху (проверяется по текущей).

func get_epochs() -> Array:
	return [
		{
			"id": "stone_age",
			"name": "Каменный век",
			"desc": "Пещерные люди, огонь трением, палки и камни. Один против мамонта.",
			"craft_difficulty": 1.0,
			"requires": {},
			"npcs": ["caveman", "caveman_wary", "caveman_hunter"],
			"animals": ["mammoth", "deer", "rabbit"],
			"unlocks": "Грубые и каменные инструменты, костёр, рюкзак",
		},
		{
			"id": "tribal",
			"name": "Племя",
			"desc": "Первые ремёсла: шкуры, травы, керамика, ткачество. Люди живут вместе.",
			"craft_difficulty": 1.25,
			"requires": {"crafting": 2, "survival": 1},
			"npcs": ["caveman", "tribesman", "shaman", "trader"],
			"animals": ["deer", "rabbit", "boar", "wolf"],
			"unlocks": "Кожевничество, травничество, гончарное дело, торговля",
		},
		{
			"id": "bronze_age",
			"name": "Бронзовый век",
			"desc": "Огонь в горне, сплавы, первые укреплённые поселения и войны за руду.",
			"craft_difficulty": 1.5,
			"requires": {"crafting": 4, "mining": 2, "building": 2},
			"npcs": ["tribesman", "shaman", "trader", "warrior"],
			"animals": ["wolf", "boar_angry", "cave_bear"],
			"unlocks": "Бронзовые инструменты, наковальня, стены, оружие",
		},
		{
			"id": "iron_age",
			"name": "Железный век",
			"desc": "Железо, механизмы, инженерное дело. Первые настоящие армии.",
			"craft_difficulty": 1.85,
			"requires": {"crafting": 6, "mining": 4, "research": 2, "building": 4},
			"npcs": ["warrior", "trader", "elder"],
			"animals": ["wolf", "cave_bear"],
			"unlocks": "Железные инструменты, механизмы, водяное колесо",
		},
	]
