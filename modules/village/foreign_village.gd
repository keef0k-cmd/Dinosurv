class_name ForeignVillage
extends Village
## Чужая деревня вокруг колонии игрока (болотные, горные, лесные, береговые).
##
## Отличия от деревни племени:
##  - не входит в группу "village" и не сохраняется через SaveManager: живёт в
##    ForeignVillages, которое кладёт её состояние в раздел "foreign_villages";
##  - не растёт от эпохи игрока: цель = floor(эпоха игрока × growth_mult), шаг — раз в день;
##  - не шлёт Events.village_grew (иначе колония «дорастает» до деревни от чужой);
##  - депо и костёр только для вида и для жителей: без групп "interactable"/"chest"/
##    "village_storage"/"saveable", чтобы игрок не открывал чужой склад и сейв не рос;
##  - станций нет, кузниц нет; хижины есть всегда (это вид деревни, а не дома игрока).

const NPC_SCENE: String = "res://modules/npc/npc.tscn"
## Места под хижины, которые открывает рост (по одной на эпоху).
const GROWTH_HUT_OFFSETS: Array[Vector3] = [
	Vector3(-8.5, 0.0, 6.5),
	Vector3(8.0, 0.0, -7.0),
	Vector3(-7.0, 0.0, -8.0),
]
## Сколько монет торговец добирает за день (до стартового запаса).
const DAILY_COINS_REFILL: int = 25
## Содержание деревни: монет в день на одного жителя.
const DAILY_UPKEEP_PER_RESIDENT: int = 1
## Рынок деревни (0v): потолок запаса спроса на один товар и надбавки к цене.
const MARKET_STOCK_CAP: int = 6
const MARKET_BUY_MULT: float = 0.9
const MARKET_SELL_MULT: float = 1.25
const MARKET_BUY_MIN: float = 0.5
const MARKET_BUY_MAX: float = 1.0
const MARKET_SELL_MIN: float = 1.0
const MARKET_SELL_MAX: float = 1.25
const MARKET_STEP: float = 0.25
const CAVE_BOX_COLOR: Color = Color(0.32, 0.3, 0.28)
const CAVE_DARK_COLOR: Color = Color(0.24, 0.23, 0.22)
const CAVE_ROOF_COLOR: Color = Color(0.24, 0.23, 0.22)

# --- Что за деревня (задаётся из villages_data.gd до add_child) ---
var village_id: String = ""
var race_id: String = ""
var village_type: String = "camp"
var route_hint: String = ""
var temperament: String = ""
var produce: Array = []
var goods: Array = []
var trade_sells: Array = []
var trade_sells_30: Array = []
var trade_sells_60: Array = []
var growth_mult: float = 0.7
var learning_mult: float = 0.7
var work_mult: float = 0.7
var max_epochs: int = 3
var starting_coins: int = 120
var grow_huts: bool = true
## Кто живёт в деревне: {"npc_id", "name", "job", "offset": Vector3, "trader": bool}.
var resident_plan: Array = []

var _trader: Node3D = null
var _residents: Array = []
var _spawned: bool = false
var _last_fv_respawn_day: int = -1
var _fire_t: float = 0.0
var _village_lights: Array[OmniLight3D] = []
var _npc_packed: PackedScene = null
var _bought_today: Dictionary = {}
## Запас спроса: товар → сколько штук деревня ещё купит с надбавкой (0…MARKET_STOCK_CAP).
var market_stock: Dictionary = {}


## Заполнить деревню из записи data/villages/villages_data.gd. Зовётся до add_child.
func setup(id: String, data: Dictionary) -> void:
	village_id = id
	race_id = String(data.get("race", ""))
	route_hint = String(data.get("route", ""))
	temperament = String(data.get("temperament", ""))
	produce = (data.get("produce", []) as Array).duplicate()
	goods = (data.get("goods", []) as Array).duplicate()
	trade_sells = (data.get("sells", []) as Array).duplicate()
	trade_sells_30 = (data.get("sells_rep30", []) as Array).duplicate()
	trade_sells_60 = (data.get("sells_rep60", []) as Array).duplicate()
	growth_mult = float(data.get("growth_mult", 0.7))
	learning_mult = float(data.get("learning_mult", 0.7))
	work_mult = float(data.get("work_mult", 0.7))
	max_epochs = clampi(int(data.get("epochs", 3)), 0, 9)
	starting_coins = int(data.get("coins", Economy.DEFAULT_TRADER_COINS))
	resident_plan = (data.get("residents", []) as Array).duplicate(true)

	if village_name == "Племя у Большой скалы" or village_name == "":
		village_name = String(data.get("name", id))
	village_radius = float(data.get("radius", 12.0))
	depot_offset = Vector3(4.4, 0.0, 3.2)
	depot_capacity = 24
	hut_scale = 0.85
	hut_beds = 2
	village_type = String(data.get("type", "camp"))
	if village_type == "cave":
		hut_box_color = CAVE_BOX_COLOR
		hut_dark_color = CAVE_DARK_COLOR
		hut_roof_color = CAVE_ROOF_COLOR


func _enter_tree() -> void:
	# Мир вокруг чужой деревни не застраивается лесом, но сейв её не касается.
	add_to_group("keep_clear")
	add_to_group("foreign_village")


func _ready() -> void:
	huts_enabled = grow_huts and hut_offsets.size() > 0
	_build_campfire()
	_build_village_lights()
	_build_depot()
	_build_huts()
	_build_stations()
	_spawn_residents()
	_spawned = true
	set_process(true)


func _process(delta: float) -> void:
	var night: bool = false
	if WorldClock != null:
		night = WorldClock.is_night()
	for light in _village_lights:
		if light != null and is_instance_valid(light):
			light.visible = night
	if _campfire != null and not is_instance_valid(_campfire):
		_campfire = null
	if _campfire == null:
		return
	if _fire_t > 0.0:
		_fire_t -= delta
		return
	_fire_t = 0.5
	_keep_campfire_lit()


# ---------------------------------------------------------------- Постройки

## Костёр для вида и тепла жителям: не interactable, не saveable.
func _build_campfire() -> void:
	var path: String = "res://modules/building/campfire.tscn"
	if not ResourceLoader.exists(path):
		return
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return
	var fire: Node3D = packed.instantiate() as Node3D
	if fire == null:
		return
	fire.name = "VillageCampfire"
	# Свойства — до add_child: _ready() уже рисует огонь по ним.
	fire.set("fuel", 300.0)
	fire.set("lit", true)
	add_child(fire)
	fire.position = Vector3(0.0, Terrain.height_at(global_position.x, global_position.z) - global_position.y, 0.0)
	fire.remove_from_group("saveable")
	fire.remove_from_group("interactable")
	if fire.has_method("_update_visual"):
		fire.call("_update_visual")
	_campfire = fire
	set_process(true)


func _build_village_lights() -> void:
	var spots: Array[Vector3] = [Vector3(3.0, 1.2, 0.0), Vector3(-3.0, 1.2, 2.0)]
	for i in range(spots.size()):
		var light: OmniLight3D = OmniLight3D.new()
		light.name = "VillageLight%d" % i
		light.light_color = Color(1.0, 0.82, 0.6)
		light.light_energy = 1.4
		light.omni_range = 6.0
		light.shadow_enabled = false
		light.position = spots[i]
		light.visible = false
		add_child(light)
		_village_lights.append(light)


## Склад жителей: чужие носят туда добычу, но игрок его не открывает.
func _build_depot() -> void:
	var path: String = "res://modules/building/chest.tscn"
	if not ResourceLoader.exists(path):
		return
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return
	var depot: Node3D = packed.instantiate() as Node3D
	if depot == null:
		return
	depot.name = "VillageDepot"
	depot.set("display_name", "Припасы чужих")
	depot.set("capacity", depot_capacity)
	add_child(depot)
	depot.position = Vector3(depot_offset.x, Terrain.height_at(global_position.x + depot_offset.x, global_position.z + depot_offset.z) - global_position.y, depot_offset.z)
	depot.rotation.y = deg_to_rad(20.0)
	depot.remove_from_group("saveable")
	depot.remove_from_group("interactable")
	depot.remove_from_group("chest")
	depot.remove_from_group("village_storage")
	_depot = depot


## Станций у чужих нет: работают руками и на себя.
func _build_stations() -> void:
	_stations.clear()


# ---------------------------------------------------------------- Жители

func _spawn_residents() -> void:
	var parent: Node = get_parent()
	if parent == null:
		parent = self
	for raw in resident_plan:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		_spawn_resident(parent, raw as Dictionary)


func _spawn_resident(parent: Node, info: Dictionary) -> bool:
	if _npc_packed == null:
		if not ResourceLoader.exists(NPC_SCENE):
			return false
		_npc_packed = load(NPC_SCENE) as PackedScene
	if _npc_packed == null:
		return false
	var npc: Node3D = _npc_packed.instantiate() as Node3D
	if npc == null:
		return false
	var nm: String = String(info.get("name", "Чужак"))
	var node_name: String = "FV_%s_%s" % [village_id, nm]
	if parent.get_node_or_null(NodePath(node_name)) != null:
		npc.free()
		return false
	var off: Vector3 = info.get("offset", Vector3.ZERO)
	var pos: Vector3 = global_position + off
	var is_trader: bool = bool(info.get("trader", false))
	npc.name = node_name
	npc.set("npc_id", StringName(String(info.get("npc_id", "foreign_" + race_id))))
	npc.set("display_name", nm)
	npc.set("faction", "foreign_" + race_id)
	npc.set("village_id", village_id)
	npc.set("job", String(info.get("job", "idle")))
	npc.set("trader", is_trader)
	npc.set("trader_coins", starting_coins if is_trader else 0)
	npc.set("home_position", pos)
	npc.set("home_radius", maxf(6.0, village_radius))
	npc.set("fears_fire", false)
	parent.add_child(npc)
	npc.global_position = Vector3(pos.x, Terrain.height_at(pos.x, pos.z), pos.z)
	npc.add_to_group("foreign_npc")
	npc.add_to_group("fv_" + village_id)
	if is_trader:
		_trader = npc
	_residents.append(npc)
	return true


# ---------------------------------------------------------------- День и рост

## Раз в день: пополнить припасы торговца и, если игрок ушёл по эпохам вперёд, подрасти.
func tick(day: int, player_epoch: int) -> void:
	if not _spawned:
		return
	_bought_today.clear()
	_prune_residents()
	_respawn_resident(day)
	_daily_coins()
	if _trader != null and is_instance_valid(_trader) and _trader.has_method("refill_stock") and int(_trader.get("trader_coins")) > 0:
		_trader.call("refill_stock")
	var target: int = mini(max_epochs, int(floor(float(maxi(0, player_epoch)) * growth_mult)))
	if target > grown_epoch:
		_grow_foreign(target)


## Чужая деревня растёт молча: без Events.village_grew, без станций и кузниц.
func _grow_foreign(target_epoch: int) -> void:
	var old_epoch: int = grown_epoch
	grown_epoch = clampi(target_epoch, 0, max_epochs)
	village_radius = maxf(village_radius, 12.0 + 1.5 * float(grown_epoch))
	if not grow_huts:
		return
	for e in range(old_epoch + 1, grown_epoch + 1):
		var idx: int = e - 1
		if idx >= 0 and idx < GROWTH_HUT_OFFSETS.size():
			_add_hut(GROWTH_HUT_OFFSETS[idx])


func _prune_residents() -> void:
	var keep: Array = []
	for node in _residents:
		if is_instance_valid(node):
			keep.append(node)
	_residents = keep


## Не больше одного жителя в день: вернуть погибшего до штата resident_plan.
func _respawn_resident(day: int) -> void:
	if day == _last_fv_respawn_day:
		return
	if _residents.size() >= resident_plan.size():
		return
	var parent: Node = get_parent()
	if parent == null:
		parent = self
	var taken: Dictionary = {}
	for node in _residents:
		taken[String(node.get("display_name"))] = true
	for raw in resident_plan:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var info: Dictionary = raw as Dictionary
		if taken.has(String(info.get("name", ""))):
			continue
		if _spawn_resident(parent, info):
			_last_fv_respawn_day = day
			return


func _daily_coins() -> void:
	if _trader == null or not is_instance_valid(_trader):
		return
	var coins: int = maxi(0, int(_trader.get("trader_coins")))
	coins = mini(starting_coins, coins + DAILY_COINS_REFILL)
	var upkeep: int = DAILY_UPKEEP_PER_RESIDENT * maxi(1, _residents.size())
	_trader.set("trader_coins", maxi(0, coins - upkeep))


func get_trader_coins() -> int:
	if _trader == null or not is_instance_valid(_trader):
		return 0
	return maxi(0, int(_trader.get("trader_coins")))


func spend_coins(amount: int) -> bool:
	if amount <= 0:
		return true
	if _trader == null or not is_instance_valid(_trader):
		return false
	var coins: int = int(_trader.get("trader_coins"))
	if coins < amount:
		return false
	_trader.set("trader_coins", maxi(0, coins - amount))
	return true


func _keep_campfire_lit() -> void:
	if _campfire == null or not is_instance_valid(_campfire):
		return
	if not _campfire.has_method("is_lit"):
		return
	var max_fuel: float = 300.0
	if _campfire.get("max_fuel") != null:
		max_fuel = float(_campfire.get("max_fuel"))
	var fuel: float = 0.0
	if _campfire.get("fuel") != null:
		fuel = float(_campfire.get("fuel"))
	if fuel < max_fuel * 0.6:
		_campfire.set("fuel", max_fuel)
		_campfire.set("lit", true)
		if _campfire.has_method("_update_visual"):
			_campfire.call("_update_visual")


# ---------------------------------------------------------------- Вопросы о деревне

func get_village_id() -> String:
	return village_id


func get_race_id() -> String:
	return race_id


func get_village_type() -> String:
	return village_type


func get_route_hint() -> String:
	return route_hint


func get_temperament() -> String:
	return temperament


func get_growth_mult() -> float:
	return growth_mult


func get_learning_mult() -> float:
	return learning_mult


func get_work_mult() -> float:
	return work_mult


func get_max_epochs() -> int:
	return max_epochs


func get_trader() -> Node3D:
	if _trader != null and is_instance_valid(_trader):
		return _trader
	return null


func get_residents() -> Array:
	var result: Array = []
	for node in _residents:
		if is_instance_valid(node):
			result.append(node)
	return result


## Что деревня выставляет на продажу сейчас: зависит от репутации игрока.
func get_shop_items() -> Array[StringName]:
	var rep: int = 0
	if Economy != null:
		rep = Economy.get_reputation(village_id)
	var result: Array[StringName] = []
	for raw in trade_sells:
		_append_item(result, raw)
	if rep >= Economy.REP_THRESHOLD_MID:
		for raw in trade_sells_30:
			_append_item(result, raw)
	if rep >= Economy.REP_THRESHOLD_HIGH:
		for raw in trade_sells_60:
			_append_item(result, raw)
	return result


func _append_item(list: Array[StringName], raw: Variant) -> void:
	var id: StringName = StringName(String(raw))
	if ItemDB.has_item(id) and not list.has(id):
		list.append(id)


## Подсказка «что тут дёшево, а что дорого»: {"cheap": [...], "dear": [...]}.
func get_price_hint() -> Dictionary:
	var cheap: Array = []
	var dear: Array = []
	for raw in produce:
		if cheap.size() >= 2:
			break
		var id: StringName = StringName(String(raw))
		if ItemDB.has_item(id):
			cheap.append(id)
	for raw in goods:
		if dear.size() >= 2:
			break
		var id2: StringName = StringName(String(raw))
		if ItemDB.has_item(id2):
			dear.append(id2)
	return {"cheap": cheap, "dear": dear}


# ---------------------------------------------------------------- Рынок и караваны (0v)

func get_market_stock(item_id: StringName) -> int:
	return int(market_stock.get(String(item_id), 0))


## Принять товар по каравану: не больше MARKET_STOCK_CAP на предмет. Возвращает, сколько принято.
func add_market_stock(item_id: StringName, count: int) -> int:
	if count <= 0 or not ItemDB.has_item(item_id):
		return 0
	var key: String = String(item_id)
	var cur: int = int(market_stock.get(key, 0))
	var add: int = mini(count, MARKET_STOCK_CAP - cur)
	if add <= 0:
		return 0
	market_stock[key] = cur + add
	return add


## Игрок продал по спросу: списать до count штук. Возвращает, сколько списано.
func consume_market_stock(item_id: StringName, count: int) -> int:
	if count <= 0:
		return 0
	var key: String = String(item_id)
	var cur: int = int(market_stock.get(key, 0))
	var take: int = mini(count, cur)
	if take <= 0:
		return 0
	if cur - take <= 0:
		market_stock.erase(key)
	else:
		market_stock[key] = cur - take
	return take


## Учесть отданное каравану за сегодня (дневной журнал _bought_today).
func add_exported_today(item_id: StringName, count: int) -> void:
	if count <= 0:
		return
	var key: String = String(item_id)
	_bought_today[key] = int(_bought_today.get(key, 0)) + count


func get_buy_market_mult(item_id: StringName) -> float:
	var base: float = MARKET_BUY_MULT if _has_in_list(produce, item_id) else 1.0
	return clampf(base * _stock_price_coeff(item_id), MARKET_BUY_MIN, MARKET_BUY_MAX)


func get_sell_market_mult(item_id: StringName) -> float:
	if get_market_stock(item_id) > 0 and _has_in_list(goods, item_id):
		return clampf(MARKET_SELL_MULT * _stock_price_coeff(item_id), MARKET_SELL_MIN, MARKET_SELL_MAX)
	return MARKET_SELL_MIN


func _stock_price_coeff(item_id: StringName) -> float:
	var norm: float = float(MARKET_STOCK_CAP) * 0.5
	var t: float = clampf(float(get_market_stock(item_id)) / norm - 1.0, -1.0, 1.0)
	return 1.0 - t * MARKET_STEP


func _has_in_list(list: Array, item_id: StringName) -> bool:
	var key: String = String(item_id)
	for raw in list:
		if String(raw) == key:
			return true
	return false


## Сводка для окна торговли: что производит, чего ждёт (с остатком спроса) и чего ждёт впустую.
func get_market_summary() -> Dictionary:
	var prod: Array = []
	var demand: Array = []
	var waiting: Array = []
	for raw in produce:
		if prod.size() >= 2:
			break
		var id: StringName = StringName(String(raw))
		if ItemDB.has_item(id) and not prod.has(id):
			prod.append(id)
	for raw in goods:
		if demand.size() >= 2 and waiting.size() >= 2:
			break
		var id2: StringName = StringName(String(raw))
		if not ItemDB.has_item(id2):
			continue
		if get_market_stock(id2) > 0:
			if demand.size() < 2 and not demand.has(id2):
				demand.append(id2)
		elif waiting.size() < 2 and not waiting.has(id2):
			waiting.append(id2)
	return {"produce": prod, "demand": demand, "waiting": waiting}


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var coins: int = get_trader_coins()
	return {
		"grown_epoch": grown_epoch,
		"radius": village_radius,
		"coins": coins,
		"bought_today": _bought_today.duplicate(),
		"market_stock": market_stock.duplicate(),
	}


func load_save_data(data: Dictionary) -> void:
	grown_epoch = clampi(int(data.get("grown_epoch", grown_epoch)), 0, max_epochs)
	village_radius = maxf(float(data.get("radius", village_radius)), 12.0)
	var saved_coins: int = maxi(0, int(data.get("coins", starting_coins)))
	if _trader != null and is_instance_valid(_trader):
		_trader.set("trader_coins", saved_coins)
	_bought_today.clear()
	if typeof(data.get("bought_today")) == TYPE_DICTIONARY:
		var raw_bought: Dictionary = data["bought_today"]
		for k in raw_bought.keys():
			var cnt: int = int(raw_bought[k])
			if cnt > 0:
				_bought_today[String(k)] = cnt
	market_stock.clear()
	if typeof(data.get("market_stock")) == TYPE_DICTIONARY:
		var raw_market: Dictionary = data["market_stock"]
		for k2 in raw_market.keys():
			var sid: String = String(k2)
			var amount: int = clampi(int(raw_market[k2]), 0, MARKET_STOCK_CAP)
			if amount > 0 and ItemDB.has_item(StringName(sid)):
				market_stock[sid] = amount
	# Догоняем постройки, если деревня в сохранении была больше.
	var base_huts: int = hut_offsets.size()
	while _huts.size() < base_huts + grown_epoch and _huts.size() < base_huts + GROWTH_HUT_OFFSETS.size():
		var idx: int = _huts.size() - base_huts
		if idx < 0 or idx >= GROWTH_HUT_OFFSETS.size():
			break
		if not _add_hut(GROWTH_HUT_OFFSETS[idx]):
			break
