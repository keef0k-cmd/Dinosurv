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
const SELL_RATE_DEFAULT: float = 0.5
const REP_DISCOUNT_MID: float = 0.15
const REP_DISCOUNT_HIGH: float = 0.25
const OWN_BUY_MULT: float = 1.0
const OWN_SELL_MULT: float = 0.5
const MARKET_BUY_MIN: float = 0.5
const MARKET_BUY_MAX: float = 1.0
## Порог репутации у чужой деревни, с которого открываются средние товары и скидка.
const REP_THRESHOLD_MID: int = 30
## Порог репутации, с которого открываются лучшие товары и вторая ступень скидки.
const REP_THRESHOLD_HIGH: int = 60
## Стартовый запас монет у торговца (если не задан в npcs_data.gd).
const DEFAULT_TRADER_COINS: int = 120

## Репутация по id чужой деревни (0…100).
var _reputation: Dictionary = {}
var _race_mult_cache: Dictionary = {}


func _ready() -> void:
	Events.game_loaded.connect(_clear_race_cache)
	Events.colony_stage_changed.connect(_clear_race_cache)


func _clear_race_cache(_a = null, _b = null) -> void:
	_race_mult_cache.clear()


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
	if id == "":
		return OWN_BUY_MULT
	return float(_race_mult(id).get("buy", OWN_BUY_MULT))


func get_village_sell_mult(village_id) -> float:
	var id: String = String(village_id)
	if id == "":
		return OWN_SELL_MULT
	return float(_race_mult(id).get("sell", OWN_SELL_MULT))


func _race_mult(vid: String) -> Dictionary:
	if vid == "":
		return {"buy": OWN_BUY_MULT, "sell": OWN_SELL_MULT}
	var key: String = "%s|%d" % [vid, Terrain.world_seed]
	if _race_mult_cache.has(key):
		return _race_mult_cache[key]
	var race: String = _get_village_race(vid)
	if race == "" or RacesDB == null:
		return {"buy": OWN_BUY_MULT, "sell": OWN_SELL_MULT}
	var entry: Dictionary = {"buy": RacesDB.get_buy_mult(race), "sell": RacesDB.get_sell_mult(race)}
	_race_mult_cache[key] = entry
	return entry


func get_reputation_discount(rep: int) -> float:
	if rep < REP_THRESHOLD_MID:
		return 0.0
	if rep < REP_THRESHOLD_HIGH:
		return REP_DISCOUNT_MID
	return REP_DISCOUNT_HIGH


## id расы жителей деревни; пустая строка, если деревни нет.
func _get_village_race(village_id) -> String:
	var id: String = String(village_id)
	if id == "":
		return ""
	if VillagesDB != null and VillagesDB.has_village(id):
		return String(VillagesDB.get_village(id).get("race", ""))
	var fv: ForeignVillage = _get_market_village(id)
	if fv != null and fv.has_method("get_race_id"):
		return String(fv.call("get_race_id"))
	return ""


## Чужая деревня по id (null — своя деревня, деревни нет или не загружена).
func _get_market_village(village_id) -> ForeignVillage:
	var vid: String = String(village_id)
	if vid == "" or ForeignVillages == null:
		return null
	return ForeignVillages.get_village(vid)


func _has_item(list: Array, item_id: StringName) -> bool:
	var key: String = String(item_id)
	for raw in list:
		if String(raw) == key:
			return true
	return false


func _rep_required(fv: ForeignVillage, item_id: StringName) -> int:
	if fv == null:
		return 0
	if _has_item(fv.trade_sells_60, item_id):
		return REP_THRESHOLD_HIGH
	if _has_item(fv.trade_sells_30, item_id):
		return REP_THRESHOLD_MID
	return 0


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
	var market: float = MARKET_BUY_MAX
	var fv: ForeignVillage = _get_market_village(vid)
	if fv != null:
		market = clampf(fv.get_buy_market_mult(item_id), MARKET_BUY_MIN, MARKET_BUY_MAX)
	return maxi(1, int(round(_apply_buy_price(base, epoch_mult, float(_race_mult(vid).get("buy", OWN_BUY_MULT)), d, rep_discount, market))))


func _apply_buy_price(base: float, epoch_mult: float, race_mult: float, skill_disc: float, rep_disc: float, market_mult: float) -> float:
	return base * epoch_mult * race_mult * (1.0 - skill_disc) * (1.0 - rep_disc) * market_mult


func _apply_sell_price(base: float, rate: float, sell_mult: float) -> float:
	return base * rate * sell_mult


## Цена продажи 1 предмета торговцу конкретной чужой деревни (пустой id — свой торговец).
func get_sell_price_in(village_id, item_id: StringName) -> int:
	var vid: String = String(village_id)
	if vid == "":
		return get_sell_price(item_id)
	var base: float = float(get_base_price(item_id))
	var rate: float = _sell_rate()
	var sell_mult: float = _sell_mult(vid)
	return maxi(1, int(floor(_apply_sell_price(base, rate, sell_mult))))


func _sell_rate() -> float:
	if EpochManager != null:
		return EpochManager.get_trade_sell_rate()
	return SELL_RATE_DEFAULT


func _sell_mult(vid: String) -> float:
	if vid == "":
		return 1.0
	return float(_race_mult(vid).get("sell", OWN_SELL_MULT))


func _sell_total_from(base_price: int, bonus_price: int, stock: int, count: int) -> int:
	var bonus: int = mini(count, stock)
	if bonus <= 0:
		return base_price * count
	return bonus * bonus_price + (count - bonus) * base_price


## Сколько заплатит торговая деревня за count штук: часть по спросу (market_stock) идёт с надбавкой +25%.
func get_sell_total_in(village_id, item_id: StringName, count: int = 1) -> int:
	if count <= 0:
		return 0
	var vid: String = String(village_id)
	var base: float = float(get_base_price(item_id))
	var rate: float = _sell_rate()
	var sell_mult: float = _sell_mult(vid)
	var base_price: int = maxi(1, int(floor(_apply_sell_price(base, rate, sell_mult))))
	if vid == "":
		return base_price * count
	var fv: ForeignVillage = _get_market_village(vid)
	if fv == null:
		return base_price * count
	var mult: float = fv.get_sell_market_mult(item_id)
	if mult <= 1.0:
		return base_price * count
	var stock: int = fv.get_market_stock(item_id)
	if mini(count, stock) <= 0:
		return base_price * count
	var raw: float = _apply_sell_price(base, rate, sell_mult)
	var bonus_price: int = maxi(base_price, int(round(raw * mult)))
	return _sell_total_from(base_price, bonus_price, stock, count)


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
	return maxi(1, int(round(_apply_buy_price(base, epoch_mult, OWN_BUY_MULT, d, 0.0, 1.0))))


## Сколько монет торговец заплатит за 1 предмет.
func get_sell_price(item_id: StringName) -> int:
	var base: float = float(get_base_price(item_id))
	var rate: float = SELL_RATE_DEFAULT
	if EpochManager != null:
		rate = EpochManager.get_trade_sell_rate()
	return maxi(1, int(floor(_apply_sell_price(base, rate, 1.0))))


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
	var fv: ForeignVillage = _get_market_village(village_id)
	if fv != null:
		var need: int = _rep_required(fv, item_id)
		var rep: int = get_reputation(fv.village_id)
		if need > 0 and rep < need:
			return "Мало репутации: нужно %d, сейчас %d" % [need, rep]
		if _has_item(fv.goods, item_id) and fv.get_market_stock(item_id) <= 0:
			return "Дефицит: сток: %d/%d" % [fv.get_market_stock(item_id), ForeignVillage.MARKET_STOCK_CAP]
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


func _max_affordable_count(fv: ForeignVillage, village_id, item_id: StringName, count: int) -> int:
	if fv == null or count <= 0:
		return count
	var coins: int = fv.get_trader_coins()
	if coins <= 0:
		return 0
	var vid: String = String(village_id)
	var base: float = float(get_base_price(item_id))
	var rate: float = _sell_rate()
	var sell_mult: float = _sell_mult(vid)
	var base_price: int = maxi(1, int(floor(_apply_sell_price(base, rate, sell_mult))))
	var mult: float = fv.get_sell_market_mult(item_id)
	var stock: int = fv.get_market_stock(item_id) if mult > 1.0 else 0
	var bonus_price: int = base_price
	if mult > 1.0 and stock > 0:
		bonus_price = maxi(base_price, int(round(_apply_sell_price(base, rate, sell_mult) * mult)))
	if _sell_total_from(base_price, bonus_price, stock, count) <= coins:
		return count
	if _sell_total_from(base_price, bonus_price, stock, 1) > coins:
		return 0
	var lo: int = 1
	var hi: int = count
	while lo < hi:
		var mid: int = (lo + hi + 1) >> 1
		if _sell_total_from(base_price, bonus_price, stock, mid) <= coins:
			lo = mid
		else:
			hi = mid - 1
	return lo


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
	var fv: ForeignVillage = _get_market_village(village_id)
	var sell_count: int = count
	if fv != null:
		sell_count = _max_affordable_count(fv, village_id, item_id, count)
		if sell_count <= 0:
			return "У торговца мало монет: нужно %d, есть %d" % [get_sell_total_in(village_id, item_id, 1), fv.get_trader_coins()]
	var price: int = get_sell_total_in(village_id, item_id, sell_count)
	if not actor.inventory.remove_item(item_id, sell_count):
		return "Не хватает товара"
	if not actor.inventory.add_item(CURRENCY_ITEM, price):
		actor.inventory.add_item(item_id, sell_count)
		return "Инвентарь полон"
	if fv != null:
		if not fv.spend_coins(price):
			actor.inventory.remove_item(CURRENCY_ITEM, price)
			actor.inventory.add_item(item_id, sell_count)
			return "У торговца мало монет"
		fv.consume_market_stock(item_id, sell_count)
	if String(village_id) != "":
		var race: String = _get_village_race(village_id)
		if race != "" and RacesDB != null:
			add_reputation(village_id, RacesDB.get_rep_rate(race))
	Events.trade_completed.emit(null, item_id, sell_count, false)
	return ""


## Продать всё сырьё и еду из инвентаря. Возвращает (монеты, сколько предметов).
func sell_all_junk(actor, village_id := "") -> Array:
	var result: Array = [0, 0]
	if actor == null or actor.inventory == null:
		return result
	var fv: ForeignVillage = _get_market_village(village_id)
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
		var sell_count: int = count
		if fv != null:
			sell_count = _max_affordable_count(fv, village_id, item_id, count)
			if sell_count <= 0:
				continue
		var price: int = get_sell_total_in(village_id, item_id, sell_count)
		if sell(actor, item_id, sell_count, village_id) == "":
			result[0] = int(result[0]) + price
			result[1] = int(result[1]) + sell_count
	return result


func get_currency_name() -> String:
	return ItemDB.get_item_name(CURRENCY_ITEM)
