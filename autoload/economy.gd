extends Node
## Economy — цены, покупка и продажа (автозагрузка).
##
## Правила простые и меняются эпохой:
##   цена покупки у торговца = цена предмета × множитель эпохи × (1 − скидка «Торговли»);
##   цена продажи торговцу   = цена предмета × курс эпохи (trade_sell_rate).
## Скидку даёт навык «Торговля»: 2% за уровень, но не больше 50%.
## Деньги — предмет "coin" в инвентаре игрока.

const CURRENCY_ITEM: StringName = &"coin"
const MAX_DISCOUNT: float = 0.5
## Стартовый запас монет у торговца (если не задан в npcs_data.gd).
const DEFAULT_TRADER_COINS: int = 120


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
func get_sell_total(items: Dictionary) -> int:
	var total: int = 0
	for id in items.keys():
		total += get_sell_price(StringName(String(id))) * int(items[id])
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
func buy(actor, item_id: StringName, count: int = 1) -> String:
	if actor == null or actor.inventory == null:
		return "Некуда положить покупку"
	if count <= 0:
		return "Нечего покупать"
	if not ItemDB.has_item(item_id):
		return "Такого товара нет"
	var price: int = get_buy_price(item_id, get_discount_of(actor)) * count
	if actor.inventory.get_count(CURRENCY_ITEM) < price:
		return "Не хватает монет: нужно %d" % price
	if not actor.inventory.remove_item(CURRENCY_ITEM, price):
		return "Не хватает монет"
	if not actor.inventory.add_item(item_id, count):
		# Не поместилось — возвращаем деньги.
		actor.inventory.add_item(CURRENCY_ITEM, price)
		return "Инвентарь полон"
	Events.trade_completed.emit(null, item_id, count, true)
	return ""


## Продать count штук. Возвращает пустую строку при успехе, иначе причину.
func sell(actor, item_id: StringName, count: int = 1) -> String:
	if actor == null or actor.inventory == null:
		return "Нечего продавать"
	if count <= 0:
		return "Нечего продавать"
	if item_id == CURRENCY_ITEM:
		return "Монеты продавать не нужно"
	if actor.inventory.get_count(item_id) < count:
		return "Не хватает: %s" % ItemDB.get_item_name(item_id)
	var price: int = get_sell_price(item_id) * count
	if not actor.inventory.remove_item(item_id, count):
		return "Не хватает товара"
	if not actor.inventory.add_item(CURRENCY_ITEM, price):
		actor.inventory.add_item(item_id, count)
		return "Инвентарь полон"
	Events.trade_completed.emit(null, item_id, count, false)
	return ""


## Продать всё сырьё и еду из инвентаря. Возвращает (монеты, сколько предметов).
func sell_all_junk(actor) -> Array:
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
		if sell(actor, item_id, count) == "":
			result[0] = int(result[0]) + get_sell_price(item_id) * count
			result[1] = int(result[1]) + count
	return result


func get_currency_name() -> String:
	return ItemDB.get_item_name(CURRENCY_ITEM)
