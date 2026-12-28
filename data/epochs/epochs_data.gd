extends RefCounted
## ФАЙЛ ДАННЫХ ЭПОХ ЦИВИЛИЗАЦИИ.
##
## Игра начинается в каменном веке и идёт к железу. Эпоха открывается,
## когда прокачаны нужные навыки. Каждая эпоха:
##   - повышает сложность крафта (craft_difficulty) — её читает RecipeDB;
##   - добавляет рецепты (у рецепта в recipes_data.gd есть поле era);
##   - меняет то, каких НПС можно встретить (npcs);
##   - меняет курс торговли (trade_buy_mult — множитель цены покупки,
##     trade_sell_rate — доля цены, которую платят за проданный предмет).
##
## requires — навыки, нужные для перехода в эпоху (проверяется по текущей).
## ВАЖНО: id эпох должны совпадать с id в professions_data.gd и с полем era рецептов.

func get_epochs() -> Array:
	return [
		{
			"id": "stone_age",
			"name": "Каменный век",
			"desc": "Пещерные люди, огонь трением, палки и камни. Один против мамонта.",
			"craft_difficulty": 1.0,
			"trade_buy_mult": 1.0,
			"trade_sell_rate": 0.45,
			"requires": {},
			"requires_quest": "",
			"npcs": ["caveman", "caveman_wary", "caveman_hunter"],
			"animals": ["mammoth", "deer", "rabbit", "fox", "goose"],
			"unlocks": "Грубые и каменные инструменты, костёр, рюкзак",
		},
		{
			"id": "tribal",
			"name": "Племя",
			"desc": "Первые ремёсла: шкуры, травы, керамика, ткачество. Люди живут вместе.",
			"craft_difficulty": 1.25,
			"trade_buy_mult": 0.95,
			"trade_sell_rate": 0.55,
			"requires": {"survival": 2, "gathering": 1},
			"requires_quest": "q17_colony",
			"npcs": ["caveman", "caveman_wary", "caveman_hunter", "trader"],
			"animals": ["deer", "rabbit", "boar", "wolf"],
			"unlocks": "Кожевничество, травничество, гончарное дело, торговля",
		},
		{
			"id": "bronze_age",
			"name": "Бронзовый век",
			"desc": "Огонь в горне, сплавы, первые укреплённые поселения и войны за руду.",
			"craft_difficulty": 1.5,
			"trade_buy_mult": 0.9,
			"trade_sell_rate": 0.65,
			"requires": {"survival": 4, "mining": 2, "building": 2},
			"requires_quest": "q5_trade",
			"npcs": ["tribesman", "shaman", "trader", "warrior", "raider"],
			"animals": ["wolf", "boar_angry", "cave_bear"],
			"unlocks": "Бронзовые инструменты, наковальня, стены, оружие",
		},
		{
			"id": "iron_age",
			"name": "Железный век",
			"desc": "Железо, механизмы, инженерное дело. Первые настоящие армии.",
			"craft_difficulty": 1.85,
			"trade_buy_mult": 0.85,
			"trade_sell_rate": 0.75,
			"requires": {"survival": 6, "mining": 4, "research": 2, "building": 4},
			"requires_quest": "q7_iron",
			"npcs": ["warrior", "trader", "elder", "raider", "raider_brute"],
			"animals": ["wolf", "cave_bear"],
			"unlocks": "Железные инструменты, механизмы, водяное колесо",
		},
	]
