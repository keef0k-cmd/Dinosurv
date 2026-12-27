extends Node
## Economy — цены, покупка и продажа (автозагрузка).
##
## Правила простые и меняются эпохой:
##   цена покупки у торговца = цена предмета × множитель эпохи × (1 − скидка «Торговли»);
##   цена продажи торговцу   = цена предмета × курс эпохи (trade_sell_rate).
## Скидку даёт навык «Торговля»: 2% за уровень, но не больше 50%.
## Деньги — предмет "coin" в инвентаре игрока.
## Рынок деревень (0v): спрос/производство меняют цену не больше чем на 25%, поэтому перепродажа
## между деревнями невыгодна: продажа ≤ 0.35 × 0.75 × 1.25 = 0.328 цены, покупка ≥ 0.85 × 1.0 × 0.9 = 0.765.

const CURRENCY_ITEM: StringName = &"coin"
const MAX_DISCOUNT: float = 0.5
## Порог репутации у чужой деревни, с которого открываются средние товары и скидка.
const REP_THRESHOLD_MID: int = 30
## Порог репутации, с которого открываются лучшие товары и вторая ступень скидки.
const REP_THRESHOLD_HIGH: int = 60
## Стартовый запас монет у торговца (если не задан в npcs_data.gd).
const DEFAULT_TRADER_COINS: int = 120

## Репутация по id чужой деревни (0…100).
var _reputation: Dictionary = {}


# ---------------------------------------------------------------- Репутация и чужие деревни

func get_reputation(village_id) -> int:
	return int(_reputation.get(String(village_id), 0))


func get_reputation_data() -> Dictionary:
	return _reputation.duplicate()


func set_reputation_data(data: Dictionary) -> void:
	_reputation.clear()
	for k in data.keys():
		var id: String = String(k)
		var v: int = clampi(int(data[k]), 0, 100)
		if v > 0:
			_reputation[id] = v


func add_reputation(village_id, amount: int) -> int:
	var id: String = String(village_id)
	if id == "" or amount == 0:
		return 0
	var new_value: int = clampi(get_reputation(id) + amount, 0, 100)
	if new_value > 0:
		_reputation[id] = new_value
	else:
		_reputation.erase(id)
	return new_value


func get_village_buy_mult(village_id) -> float:
	var id: String = String(village_id)
	if id == "" or VillagesDB == null or not VillagesDB.has_village(id):
		return 1.0
	var race: String = String(VillagesDB.get_village(id).get("race", ""))
	if RacesDB == null:
		return 1.0
	return RacesDB.get_buy_mult(race)


func get_village_sell_mult(village_id) -> float:
	var id: String = String(village_id)
	if id == "" or VillagesDB == null or not VillagesDB.has_village(id):
		return 0.5
	var race: String = String(VillagesDB.get_village(id).get("race", ""))
	if RacesDB == null:
		return 0.5
	return RacesDB.get_sell_mult(race)


func get_reputation_discount(rep: int) -> float:
	if rep < REP_THRESHOLD_MID:
		return 0.0
	if rep < REP_THRESHOLD_HIGH:
		return 0.15
	return 0.25


## id расы жителей деревни; пустая строка, если деревни нет.
func _get_village_race(village_id) -> String:
	var id: String = String(village_id)
	if id == "" or VillagesDB == null or not VillagesDB.has_village(id):
		return ""
	return String(VillagesDB.get_village(id).get("race", ""))


## Чужая деревня по id (null — своя деревня, деревни нет или не загружена).
func _get_market_village(village_id) -> Node:
	var vid: String = String(village_id)
	if vid == "" or ForeignVillages == null:
		return null
	var raw: Variant = ForeignVillages.get_village(vid)
	if raw is Node3D and is_instance_valid(raw):
		return raw as Node
	return null


## Цена покупки 1 предмета у торговца конкретной чужой деревни (пустой id — свой торговец).
func get_buy_price_in(village_id, item_id: StringName, discount: float = -1.0) -> int:
	var vid: String = String(village_id)
	var base: float = float(get_base_price(item_id))
	var epoch_mult: float = 1.0
	if EpochManager != null:
		epoch_mult = EpochManager.get_trade_buy_multiplier()
	var d: float = get_discount_for_player() if discount < 0.0 else clampf(discount, 0.0, MAX_DISCOUNT)
	var rep_discount: float = 0.0 if vid == "" else get_reputation_discount(get_reputation(vid))
	# Рынок деревни (0v): свой товар (produce) дешевле на 10%, у своих торговцев множитель 1.0.
	var market: float = 1.0
	var fv: Node = _get_market_village(vid)
	if fv != null:
		market = clampf(float(fv.call("get_buy_market_mult", item_id)), 0.5, 1.0)
	return maxi(1, int(round(base * epoch_mult * get_village_buy_mult(vid) * (1.0 - d) * (1.0 - rep_discount) * market)))


## Цена продажи 1 предмета торговцу конкретной чужой деревни (пустой id — свой торговец).
func get_sell_price_in(village_id, item_id: StringName) -> int:
	var vid: String = String(village_id)
	if vid == "":
		return get_sell_price(item_id)
	var base: float = float(get_base_price(item_id))
	var rate: float = 0.5
	if EpochManager != null:
		rate = EpochManager.get_trade_sell_rate()
	return maxi(1, int(floor(base * rate * get_village_sell_mult(vid))))


## Сколько заплатит торговая деревня за count штук: часть по спросу (market_stock) идёт с надбавкой +25%.
func get_sell_total_in(village_id, item_id: StringName, count: int = 1) -> int:
	if count <= 0:
		return 0
	var base_price: int = get_sell_price_in(village_id, item_id)
	var vid: String = String(village_id)
	if vid == "":
		return base_price * count
	var fv: Node = _get_market_village(vid)
	if fv == null:
		return base_price * count
	var mult: float = float(fv.call("get_sell_market_mult", item_id))
	if mult <= 1.0:
		return base_price * count
	var stock: int = int(fv.call("get_market_stock", item_id))
	var bonus: int = mini(count, stock)
	if bonus <= 0:
		return base_price * count
	var rate: float = 0.5
	if EpochManager != null:
		rate = EpochManager.get_trade_sell_rate()
	var raw: float = float(get_base_price(item_id)) * rate * get_village_sell_mult(vid)
	var bonus_price: int = maxi(base_price, int(round(raw * mult)))
	return bonus * bonus_price + (count - bonus) * base_price


# ---------------------------------------------------------------- Цены

## Базовая цена предмета (без поправок).
func get_base_price(item_id: StringName) -> int:
	return ItemDB.get_price(item_id)


## Сколько монет заплатит игрок, чтобы купить 1 предмет у торговца.
## discount — скидка (0…1); если не передана, берётся из навыка игрока.
func get_buy_price(item_id: StringName, discount: float = -1.0) -> int:
	var base: float = float(get_base_price(item_id))
	var epoch_mult: float = 1.0
	if EpochManager != null:
		epoch_mult = EpochManager.get_trade_buy_multiplier()
	var d: float = get_discount_for_player() if discount < 0.0 else clampf(discount, 0.0, MAX_DISCOUNT)
	return maxi(1, int(round(base * epoch_mult * (1.0 - d))))


## Сколько монет торговец заплатит за 1 предмет.
func get_sell_price(item_id: StringName) -> int:
	var base: float = float(get_base_price(item_id))
	var rate: float = 0.5
	if EpochManager != null:
		rate = EpochManager.get_trade_sell_rate()
	return maxi(1, int(floor(base * rate)))


## Общая стоимость набора предметов по цене продажи: {"wood": 5} → монеты.
func get_sell_total(items: Dictionary, village_id := "") -> int:
	var total: int = 0
	for id in items.keys():
		total += get_sell_price_in(village_id, StringName(String(id))) * int(items[id])
	return total


## Скидка игрока от навыка «Торговля» (0…0.5).
func get_discount_for_player() -> float:
	var player: Node = get_tree().get_first_node_in_group("player")
	return get_discount_of(player)


func get_discount_of(actor: Node) -> float:
	if actor == null or not actor.has_method("get_modifier_total"):
		return 0.0
	var d: float = float(actor.get_modifier_total("trade_discount"))
	return clampf(d, 0.0, MAX_DISCOUNT)


# ---------------------------------------------------------------- Действия

## Купить count штук. Возвращает пустую строку при успехе, иначе причину.
func buy(actor, item_id: StringName, count: int = 1, village_id := "") -> String:
	if actor == null or actor.inventory == null:
		return "Некуда положить покупку"
	if count <= 0:
		return "Нечего покупать"
	if not ItemDB.has_item(item_id):
		return "Такого товара нет"
	var price: int = get_buy_price_in(village_id, item_id, get_discount_of(actor)) * count
	if actor.inventory.get_count(CURRENCY_ITEM) < price:
		return "Не хватает монет: нужно %d" % price
	if not actor.inventory.remove_item(CURRENCY_ITEM, price):
		return "Не хватает монет"
	if not actor.inventory.add_item(item_id, count):
		# Не поместилось — возвращаем деньги.
		actor.inventory.add_item(CURRENCY_ITEM, price)
		return "Инвентарь полон"
	if String(village_id) != "":
		var race: String = _get_village_race(village_id)
		if race != "" and RacesDB != null:
			add_reputation(village_id, RacesDB.get_rep_rate(race))
	Events.trade_completed.emit(null, item_id, count, true)
	return ""


## Продать count штук. Возвращает пустую строку при успехе, иначе причину.
func sell(actor, item_id: StringName, count: int = 1, village_id := "") -> String:
	if actor == null or actor.inventory == null:
		return "Нечего продавать"
	if count <= 0:
		return "Нечего продавать"
	if item_id == CURRENCY_ITEM:
		return "Монеты продавать не нужно"
	if actor.inventory.get_count(item_id) < count:
		return "Не хватает: %s" % ItemDB.get_item_name(item_id)
	var price: int = get_sell_total_in(village_id, item_id, count)
	if not actor.inventory.remove_item(item_id, count):
		return "Не хватает товара"
	if not actor.inventory.add_item(CURRENCY_ITEM, price):
		actor.inventory.add_item(item_id, count)
		return "Инвентарь полон"
	if String(village_id) != "":
		var fv: Node = _get_market_village(village_id)
		if fv != null:
			fv.call("consume_market_stock", item_id, count)
		var race: String = _get_village_race(village_id)
		if race != "" and RacesDB != null:
			add_reputation(village_id, RacesDB.get_rep_rate(race))
	Events.trade_completed.emit(null, item_id, count, false)
	return ""


## Продать всё сырьё и еду из инвентаря. Возвращает (монеты, сколько предметов).
func sell_all_junk(actor, village_id := "") -> Array:
	var result: Array = [0, 0]
	if actor == null or actor.inventory == null:
		return result
	var all: Dictionary = actor.inventory.get_all()
	for id in all.keys():
		var item_id: StringName = id
		if item_id == CURRENCY_ITEM:
			continue
		if ItemDB.is_tool(item_id) or ItemDB.is_upgrade(item_id):
			continue
		var count: int = int(all[id])
		if count <= 0:
			continue
		var price: int = get_sell_total_in(village_id, item_id, count)
		if sell(actor, item_id, count, village_id) == "":
			result[0] = int(result[0]) + price
			result[1] = int(result[1]) + count
	return result


func get_currency_name() -> String:
	return ItemDB.get_item_name(CURRENCY_ITEM)
