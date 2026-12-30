class_name Npc
extends Actor
## Житель (НПС) — пещерный человек, соплеменник, торговец, дикарь-налётчик.
##
## Всё, что делает жителя «таким, а не другим», лежит в data/npcs/npcs_data.gd
## (по образцу creatures_data.gd). Здесь — общий «мозг»:
##   - фракция и отношение к игроку (-100…+100);
##   - состояния: отдых у костра, сон в хижине, еда, работа, переноска на склад, диалог, бой, бегство;
##   - ПКМ по жителю — диалог (окно dialog_panel);
##   - житель-работник собирает ресурсы или работает на станции и относит добычу
##     на склад деревни (если деревня есть);
##   - враждебные нападают сами; боится огня — отходит от горящего костра.
##
## У жителя те же компоненты, что у игрока: InventoryComponent, SkillComponent,
## NeedsComponent (их создаёт сцена npc.tscn). Сохранение — через группу saveable.

enum State { IDLE, REST, EAT, WORK, CARRY, DIALOG, FIGHT, FLEE, SLEEP, FIREFIGHT }

const ATTITUDE_MIN: int = -100
const ATTITUDE_MAX: int = 100
## С этого отношения житель племени считается другом (и перестаёт бояться огня).
const ATTITUDE_FRIEND: int = 40
## Ниже этого отношения (или изначально злой) житель нападает.
const ATTITUDE_HOSTILE: int = -50
## Костёр, который житель складывает сам (Ур, когда игрок научил его добывать огонь).
const CAMPFIRE_SCENE: String = "res://modules/building/campfire.tscn"
## Сколько секунд житель складывает костёр, прежде чем зажечь.
const CAMPFIRE_BUILD_DELAY: float = 2.0
## Сколько костёр горит после того, как его разжёг житель (доля от max_fuel).
const CAMPFIRE_BUILT_FUEL_FACTOR: float = 0.75
const NIGHT_GREETING: String = "Поздно уже. Пора спать, а не разговоры разговаривать."
const ROLE_GREET := {
	"child": "Ты большой и сильный! А поиграешь со мной?",
	"guard": "Я на страже. Говори коротко и не мешай смотреть за частокол.",
	"elder": "Садись, гость. Старые люди помнят времена, когда огонь только учились добывать.",
	"head": "Я веду это племя. Говори, зачем пришёл.",
	"craftsman": "Руки без дела сохнут. Что принёс нужного?",
}
const PERIOD_TALK := {
	"morning": "Утро доброе: росы много, зверь ещё сонный.",
	"day": "День в разгаре, а работы всё не убывает.",
	"evening": "Вечер. Скоро к костру, есть и слушать старших.",
}
const ALARM_RADIUS: float = 40.0
const ALARM_HYSTERESIS: float = 8.0
const ALARM_CHECK_TTL: float = 0.5
const FAR_ALARM_CHECK_TTL: float = 1.5
const ALARM_SPEED_MULT: float = 1.7
const ALARM_MAX_TIME: float = 8.0
const GUARD_BEAST_RADIUS: float = 28.0
const FAR_THINK_DISTANCE: float = 45.0
const NEAR_THINK_INTERVAL: float = 0.35
const FAR_THINK_INTERVAL: float = 0.7
const PLAYER_CACHE_TTL: float = 0.5
const RAID_SHARED_CACHE_MS: int = 750
const FIRE_SHARED_CACHE_MS: int = 2000

static var _raid_shared: Array = []
static var _raid_shared_ms: int = -1
static var _lit_fire_shared: Array = []
static var _lit_fire_shared_ms: int = -1
static var _burning_fire_shared: Array = []
static var _burning_fire_shared_ms: int = -1
static var _beast_shared: Array = []
static var _beast_shared_ms: int = -1


static func reset_shared_caches() -> void:
	_raid_shared = []
	_raid_shared_ms = -1
	_lit_fire_shared = []
	_lit_fire_shared_ms = -1
	_burning_fire_shared = []
	_burning_fire_shared_ms = -1
	_beast_shared = []
	_beast_shared_ms = -1

@export_group("Кто это")
## id из npcs_data.gd: caveman, caveman_hunter, tribesman, shaman, trader, warrior,
## elder, caveman_wary, raider, raider_brute.
@export var npc_id: StringName = &"caveman"
## Имя, которое видит игрок. Пусто — берётся из данных по npc_id.
@export var display_name: String = ""
## Фракция. Пусто — из данных: "tribe" (Племя), "strangers" (Чужие), "wild" (Дикари).
@export var faction: String = ""
## Чем занят: пусто — из данных. "gatherer", "hunter", "worker", "guard", "trader", "idle", "none".
@export var job: String = ""
## Отношение к игроку (-100…+100). 999 — взять стартовое из данных.
@export var attitude_override: int = 999
## Явно сделать торговцем (иначе — из данных).
@export var trader: bool = false
## Боится огня (иначе — из данных). По умолчанию да: пещерные люди пугаются костра.
@export var fears_fire: bool = true

## Раса чужого жителя (id из data/races/races_data.gd); пусто — обычный житель.
var race_id: String = ""
## id чужой деревни, из которой житель; пусто — не из чужой деревни.
var village_id: String = ""
var home_id: String = ""
var _home_id_resolved: bool = false
var role: String = ""
var _role_logged: bool = false
static var _roles_data: RefCounted = null

## Где живёт. Если пусто — точка, где житель стоял при старте (или сохранённая).
@export var home_position: Vector3 = Vector3(99999.0, 0.0, 0.0)
## Радиус пятна вокруг дома, которое спавнер ресурсов оставляет свободным от деревьев.
@export var clear_radius: float = 2.6

@export_group("Дом и работа")
## Радиус, в котором житель гуляет и ищет ресурсы, если деревни нет.
@export var home_radius: float = 9.0
## Радиус поиска ресурсов и станций вокруг дома.
@export var work_radius: float = 26.0
## Сколько предметов набрать, прежде чем нести на склад.
@export var carry_threshold: int = 6
## Отдых у костра после работы, секунд (от и до).
@export var rest_min_time: float = 10.0
@export var rest_max_time: float = 20.0

@export_group("Возраст и характер")
## Возраст жителя, лет. 0 — подобрать при появлении (по npc_id и с разбросом).
@export var age: int = 0
## Характеристики 1..10: сила (урон и ноша), сноровка (скорость работы),
## смекалка (как быстро растёт профессия). 0 — подобрать при появлении.
@export var strength: int = 0
@export var dexterity: int = 0
@export var wit: int = 0

@export_group("Торговля")
## Что продаёт (id предметов из items_data.gd). Пусто — берётся из npcs_data.gd.
@export var shop_items: Array[StringName] = []
## Стартовые монеты торговца.
@export var trader_coins: int = 120
## Наценка «своего» торговца поверх общих правил: 1.0 — как у всех, 0.9 — дешевле.
@export var price_multiplier: float = 1.0

@export_group("Бой")
@export var attack_range: float = 1.7
## С какого расстояния враждебный житель замечает игрока и нападает (а не со всего sight).
@export var aggro_radius: float = 7.0
## Куда идти налётчику (заполняет RaidManager при спавне волны).
@export var raid_target_point: Vector3 = Vector3(99999.0, 0.0, 0.0)

signal died(npc: Npc, killer: Node)

# --- Состояние ---
var attitude: int = 0
var state: int = State.IDLE
var damage: float = 6.0
var attack_interval: float = 1.4
var sight_radius: float = 11.0
var loot: Dictionary = {}
var body_scale: float = 1.0

var _alive: bool = true
var _traits_rolled: bool = false
var _pending_killer: Node = null
var _in_needs_damage: bool = false
var _rep_tick_key: String = ""
var _hostile_start: bool = false
var _home: Vector3 = Vector3.ZERO
var _wander_target: Vector3 = Vector3.ZERO
var _patrol_points: Array = []
var _patrol_index: int = 0
var _patrol_timer: float = 0.0
var _patrol_center: Vector3 = Vector3.ZERO
var _state_timer: float = 0.0
var _think_timer: float = 0.0
var _attack_timer: float = 0.0
var _work_timer: float = 0.0
var _work_progress: int = 0
var _agro_timer: float = 0.0
var _group_cache: Dictionary = {}
var _group_cache_t: Dictionary = {}
var _schedule: RefCounted = null
var _last_period: String = ""
var _last_applied_period: String = ""

var _work_node: Node3D = null
var _work_station: Node3D = null
## Профессии, которым жителя научил игрок: id профессии -> навык 1..300.
## Сами жители профессиям не учатся: только передача знания от игрока.
var known_professions: Dictionary = {}
var _sleep_spot: Vector3 = Vector3.ZERO
var _depot_target: Node3D = null
var _dialog_partner: Actor = null
var _fight_target: Actor = null
var _small_talk_index: int = 0
var _dialogs: RefCounted = null
var _epoch_talk_counter: int = 0
var _epoch_talk_index: int = 0
var _greet_counter: int = 0
var _small_talk_day: int = -1
var _small_talk_hour: int = -1
var _quest_marker: Label3D = null
var _quest_marker_timer: float = 0.0
var _defend_target: Node3D = null
var _defend_timer: float = 0.0
## Осада: налётчик-поджигатель. Идёт к хижине, поджигает её (одну за осаду) и дальше бьётся.
var raid_burner: bool = false
var _burn_target: Node3D = null
var _burn_timer: float = 0.0
var _burn_done: bool = false
## Пожар, который тушит житель (узел hut_fire).
var _fire_target: Node3D = null
## Огонь: житель складывает костёр (Ур). -1 — не занят, иначе секунды до поджига.
var _make_campfire_timer: float = -1.0
## Игрок научил жителя добывать огонь (чтобы не предлагать обучение повторно).
var taught_fire: bool = false
var _alarm_active: bool = false
var _in_shelter: bool = false
var _alarm_timer: float = 0.0
var _alarm_spot: Vector3 = Vector3.ZERO
var _alarm_source: Node = null
var _player_ref: Actor = null
var _player_pos_cache: Vector3 = Vector3.ZERO
var _player_cache_timer: float = 0.0
var _player_found: bool = false
var _far_from_player: bool = false
var _think_serial: int = 0
var _fire_serial: int = -1
var _fire_cached: Node3D = null
var _flee_serial: int = -1
var _flee_cached: bool = false


## Группа keep_clear нужна спавнеру ресурсов: он не ставит деревья вплотную к жителям.
func _enter_tree() -> void:
	super._enter_tree()
	add_to_group("keep_clear")


func _ready() -> void:
	add_to_group("npc")
	_load_from_data()
	if home_position.x < 9000.0:
		global_position = Vector3(home_position.x, Terrain.height_at(home_position.x, home_position.z), home_position.z)
	_home = global_position
	_build_visual()
	if needs != null:
		needs.died.connect(_on_needs_died)
		needs.changed.connect(refresh_health_bar)
	add_to_group("npc_" + faction)
	# Чужие деревни живут в своём разделе сохранения — через SaveManager их не пишем.
	if faction.begins_with("foreign_"):
		remove_from_group("saveable")
	_enter_state(State.IDLE)
	_think_timer = randf() * NEAR_THINK_INTERVAL
	_alarm_timer = randf() * ALARM_CHECK_TTL
	_player_cache_timer = randf() * PLAYER_CACHE_TTL


func _load_from_data() -> void:
	if _traits_rolled:
		return
	_traits_rolled = true
	var d: Dictionary = NpcDB.get_npc(npc_id)
	if d.is_empty():
		push_warning("Npc: неизвестный npc_id %s" % String(npc_id))
	if display_name == "":
		display_name = String(d.get("name", String(npc_id)))
	if faction == "":
		faction = String(d.get("faction", "tribe"))
	race_id = NpcDB.get_race(npc_id)
	# Житель чужой деревни: фракция по расе (foreign_marsh и т. п.).
	if race_id != "" and (faction == "strangers" or faction == ""):
		faction = "foreign_" + race_id
	if job == "":
		job = String(d.get("job", "idle"))
	if role == "":
		role = String(d.get("role", ""))
	if not trader:
		trader = bool(d.get("trader", false))
	# Боязнь огня: в данных можно указать fears_fire, иначе остаётся значение из инспектора.
	fears_fire = bool(d.get("fears_fire", fears_fire))
	_hostile_start = bool(d.get("hostile", false))
	var start_attitude: int = int(d.get("attitude", 0))
	attitude = clampi(start_attitude if attitude_override == 999 else attitude_override, ATTITUDE_MIN, ATTITUDE_MAX)
	# Жители не пьют из рек и не мёрзнут как игрок: голод идёт медленно,
	# тепло не тратится, а поев, житель восстанавливает голод.
	if needs != null:
		needs.hunger_drain_per_second = 0.03
		needs.warmth_drain_per_second = 0.0

	_roll_traits()
	damage = float(d.get("damage", 6.0)) * (0.85 + 0.03 * float(strength))
	carry_threshold = maxi(carry_threshold, 4 + strength)
	attack_interval = maxf(0.3, float(d.get("attack_interval", 1.4)))
	sight_radius = float(d.get("sight", 11.0))
	# Дикари замечают игрока ближе, чем прочие жители (было 13–14 м).
	if String(d.get("faction", "")) == "wild":
		sight_radius = minf(sight_radius, 7.5)
	move_speed = float(d.get("speed", 3.2))
	loot = d.get("loot", {})
	body_scale = float(d.get("scale", 1.0))

	body_color = NpcDB.get_color(npc_id)
	skin_color = NpcDB.get_skin(npc_id)

	var hp: float = float(d.get("health", 70.0))
	if needs != null:
		needs.max_health = hp
		needs.start_health = hp
		needs.health = hp
		needs.hunger = 75.0
		needs.warmth = 85.0
	if inventory != null:
		var inv_size: int = int(d.get("inventory_size", 18))
		inventory.capacity = clampi(inv_size if inv_size > 0 else 18, 8, 28)
	if trader:
		_fill_trader_stock()


## Торговец приходит с товаром: по 2–4 штуки каждого товара из своего списка.
func _fill_trader_stock() -> void:
	if inventory == null:
		return
	if inventory.get_total_count() > 0:
		return
	if trader_coins <= 0:
		trader_coins = Economy.DEFAULT_TRADER_COINS if Economy != null else 120
	var limit: int = _stock_limit()
	var total: int = inventory.get_total_count()
	for item_id in get_shop_items():
		var stock: int = _stock_amount(item_id)
		if limit > 0:
			stock = mini(stock, limit - total)
		if stock <= 0:
			continue
		inventory.add_item(item_id, stock)
		total = inventory.get_total_count()


## Добрать запас торговца до нормы (чужие деревни зовут раз в день).
func refill_stock() -> void:
	if inventory == null or not trader:
		return
	if trader_coins <= 0:
		trader_coins = Economy.DEFAULT_TRADER_COINS if Economy != null else 120
	var limit: int = _stock_limit()
	var total: int = inventory.get_total_count()
	for item_id in get_shop_items():
		var add: int = _stock_amount(item_id) - inventory.get_count(item_id)
		if limit > 0:
			add = mini(add, limit - total)
		if add <= 0:
			continue
		inventory.add_item(item_id, add)
		total = inventory.get_total_count()


## Сколько штук этого товара держит торговец: чужие — по 2 и не больше 10 всего.
func _stock_amount(item_id: StringName) -> int:
	if ItemDB.is_tool(item_id) or ItemDB.is_upgrade(item_id):
		return 2 if faction.begins_with("foreign_") else 1
	if ItemDB.get_max_stack(item_id) >= 20:
		return 4
	return 2


## Предел всего товара у торговца: -1 — без предела (свои), 10 — чужие.
func _stock_limit() -> int:
	return 10 if faction.begins_with("foreign_") else -1


func _race_skin_tint() -> Color:
	return RacesDB.get_skin_tint(race_id) if RacesDB != null else Color.WHITE


func _race_clothes_tint() -> Color:
	return RacesDB.get_clothes_tint(race_id) if RacesDB != null else Color.WHITE


func _race_accessory() -> String:
	return RacesDB.get_accessory(race_id) if RacesDB != null else ""


func _build_visual() -> void:
	if not build_custom_visual or visual == null:
		return
	for child in visual.get_children():
		child.queue_free()
	if HumanoidVisual.build_caveman(visual, body_scale, _race_skin_tint(), _race_clothes_tint(), _race_accessory()) == null:
		HumanoidVisual.build(visual, body_color, skin_color, body_scale, SurfaceTextures.get_caveman_skin())
	_build_quest_marker()
	# Полоска здоровья над головой и правая рука для анимации удара.
	setup_combat_fx(1.9 + 0.45 * body_scale)
	_equip_weapon()


## Оружие в правой руке: воин — дубина, налётчик — топор, громила — тяжёлая дубина,
## охотник — копьё, остальные — нож. Живёт вместе с рукой, поэтому машет при ударе.
func _equip_weapon() -> void:
	var hand: Node3D = HumanoidVisual.find_hand(visual)
	if hand == null:
		return
	var weapon_id: StringName = _weapon_for_npc()
	if weapon_id == &"":
		return
	WeaponVisual.build(weapon_id, hand)


func _role_label(role_key: String) -> String:
	if _roles_data == null:
		_roles_data = load("res://data/npcs/npcs_data.gd").new()
	return String(_roles_data.call("get_role", role_key))


func _guard_weapon_for_epoch() -> StringName:
	var era: String = EpochManager.get_current_id() if EpochManager != null else ""
	match era:
		"tribal":
			return &"bone_spear"
		"bronze_age":
			return &"flint_axe"
		"iron_age":
			return &"iron_spear"
	return &"club"


func _craftsman_weapon_for_epoch() -> StringName:
	var era: String = EpochManager.get_current_id() if EpochManager != null else ""
	match era:
		"tribal":
			return &"stone_axe"
		"bronze_age":
			return &"flint_axe"
		"iron_age":
			return &"iron_axe"
	return &"stone_knife"


func _weapon_for_npc() -> StringName:
	match role:
		"child":
			return &""
		"guard":
			return _guard_weapon_for_epoch()
		"craftsman":
			return _craftsman_weapon_for_epoch()
		"head":
			return &"stone_knife"
		"elder":
			return &""
	if faction.begins_with("foreign_"):
		return &"stone_knife"
	match String(npc_id):
		"warrior":
			return &"club"
		"raider":
			return &"stone_axe"
		"raider_brute":
			return &"club"
		"caveman_hunter":
			return &"spear"
		"caveman", "caveman_wary", "tribesman", "shaman", "trader", "elder":
			return &"stone_knife"
	return &""


## Значок над головой: жёлтый «!» — есть новое задание, зелёный «✓» — можно сдать.
func _build_quest_marker() -> void:
	_quest_marker = Label3D.new()
	_quest_marker.name = "QuestMarker"
	_quest_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_quest_marker.font_size = 96
	_quest_marker.pixel_size = 0.006
	_quest_marker.outline_size = 20
	_quest_marker.outline_modulate = Color(0.08, 0.06, 0.04)
	_quest_marker.no_depth_test = false
	_quest_marker.position = Vector3(0.0, 2.15 + 0.2 * body_scale, 0.0)
	_quest_marker.visible = false
	add_child(_quest_marker)
	_update_quest_marker()
	_quest_marker_timer = 0.5


func _update_quest_marker() -> void:
	if _quest_marker == null:
		return
	if QuestManager == null or not _alive or faction != "tribe" or not _is_village_member():
		_quest_marker.visible = false
		return
	if QuestManager.has_turnin_for(self):
		_quest_marker.text = "✓"
		_quest_marker.modulate = Color(0.55, 1.0, 0.55)
		_quest_marker.visible = true
	elif QuestManager.has_available_for(self) and not is_hostile_now():
		_quest_marker.text = "!"
		_quest_marker.modulate = Color(1.0, 0.88, 0.35)
		_quest_marker.visible = true
	else:
		_quest_marker.visible = false


func _enter_state(new_state: int) -> void:
	if new_state != State.SLEEP and state == State.SLEEP:
		_sleep_spot = Vector3.ZERO
	if new_state != State.FIREFIGHT:
		_fire_target = null
	state = new_state
	if new_state != State.WORK:
		_work_node = null
		_work_station = null
		_work_progress = 0


# ---------------------------------------------------------------- Вопросы о жителе

## Радиус свободного места вокруг жителя (для спавнера ресурсов).
func get_clear_radius() -> float:
	return clear_radius


## Перенести дом жителя (при основании колонии деревня переезжает на новое место).
func set_home(point: Vector3, id: String = "") -> void:
	home_position = point
	_home = Vector3(point.x, Terrain.height_at(point.x, point.z), point.z)
	_wander_target = Vector3.ZERO
	if id != "":
		home_id = id
		_home_id_resolved = true


func is_alive() -> bool:
	return _alive


func is_trader() -> bool:
	return trader


## Товары торговца списком id.
func get_shop_items() -> Array[StringName]:
	var result: Array[StringName] = []
	if not shop_items.is_empty():
		for id in shop_items:
			if ItemDB.has_item(id):
				result.append(id)
		return result
	if faction.begins_with("foreign_"):
		var fv: Node3D = _foreign_village()
		if fv != null and fv.has_method("get_shop_items"):
			var raw_list: Variant = fv.call("get_shop_items")
			if raw_list is Array:
				for raw in (raw_list as Array):
					var id: StringName = StringName(String(raw))
					if ItemDB.has_item(id):
						result.append(id)
			return result
	for raw in NpcDB.get_shop(npc_id):
		var id2: StringName = StringName(String(raw))
		if ItemDB.has_item(id2):
			result.append(id2)
	return result


## Цена покупки у этого торговца (с его наценкой и скидкой игрока).
func get_buy_price(item_id: StringName) -> int:
	var base: int = 0
	if Economy != null:
		base = Economy.get_buy_price_in(village_id, item_id)
	else:
		base = ItemDB.get_price(item_id)
	return maxi(1, int(round(float(base) * price_multiplier)))


## Цена продажи этому торговцу.
func get_sell_price(item_id: StringName) -> int:
	if Economy == null:
		return maxi(1, int(floor(float(ItemDB.get_price(item_id)) * 0.5)))
	return Economy.get_sell_price_in(village_id, item_id)


func get_display_name() -> String:
	return display_name


func get_faction_name() -> String:
	if faction.begins_with("foreign_") and RacesDB != null:
		var race_name: String = RacesDB.get_race_name(race_id)
		if race_name != "":
			return race_name
	match faction:
		"tribe":
			return "Племя"
		"strangers":
			return "Чужие"
		"wild":
			return "Дикари"
	return faction


## Нападает ли прямо сейчас. В мирном режиме (GameRules.PEACEFUL_TESTING) — никто не нападает.
func is_hostile_now() -> bool:
	if GameRules != null and GameRules.is_peaceful():
		return false
	if _hostile_start:
		return attitude < 0
	return attitude <= ATTITUDE_HOSTILE


func is_friend() -> bool:
	return attitude >= ATTITUDE_FRIEND


func get_attitude_text() -> String:
	if attitude > 0:
		return "+%d" % attitude
	return str(attitude)


func get_attitude_title() -> String:
	if attitude >= 60:
		return "друг"
	if attitude >= 20:
		return "дружелюбный"
	if attitude >= 0:
		return "нейтральный"
	if attitude > ATTITUDE_HOSTILE:
		return "настороженный"
	return "враждебный"


func get_description() -> String:
	return NpcDB.get_desc(npc_id)


func get_state_name() -> String:
	match state:
		State.REST:
			return "отдыхает у костра"
		State.SLEEP:
			return "спит в хижине"
		State.FIREFIGHT:
			return "тушит пожар"
		State.EAT:
			return "ест"
		State.WORK:
			if _work_station != null:
				return "работает за станком"
			return "собирает ресурсы"
		State.CARRY:
			return "несёт добычу на склад"
		State.DIALOG:
			return "разговаривает с тобой"
		State.FIGHT:
			return "сражается"
		State.FLEE:
			return "убегает от огня"
	return "гуляет"


func get_job_name() -> String:
	match job:
		"gatherer":
			return "сборщик"
		"hunter":
			return "охотник"
		"worker":
			return "работник"
		"guard":
			return "страж"
		"trader":
			return "торговец"
		"none":
			return "налётчик"
	return "житель"


# ---------------------------------------------------------------- Возраст, характер, профессии

## Возраст и характеристики. Заданные в инспекторе/сохранении не трогаем,
## иначе подбираем по npc_id: старейшина старше, воин сильнее, охотник ловчее.
func _roll_traits() -> void:
	var d: Dictionary = NpcDB.get_npc(npc_id)
	var base_age: int = int(d.get("age", 0))
	if age <= 0:
		if base_age > 0:
			age = base_age + randi_range(-2, 2)
		elif String(d.get("faction", "tribe")) == "tribe":
			age = randi_range(18, 45)
		else:
			age = randi_range(22, 40)
	age = clampi(age, 16, 80)
	strength = clampi(strength if strength > 0 else int(d.get("strength", 0)) + randi_range(-1, 1), 1, 10)
	dexterity = clampi(dexterity if dexterity > 0 else int(d.get("dexterity", 0)) + randi_range(-1, 1), 1, 10)
	wit = clampi(wit if wit > 0 else int(d.get("wit", 0)) + randi_range(-1, 1), 1, 10)

func get_age() -> int:
	return age


func get_age_text() -> String:
	if age >= 60:
		return "%d лет (старик)" % age
	if age < 20:
		return "%d лет (юнец)" % age
	return "%d лет" % age


## Строка характеристик для окна диалога.
func get_traits_text() -> String:
	return "Сила %d · Сноровка %d · Смекалка %d" % [strength, dexterity, wit]


## Строка для окна диалога: «Возраст: 34 года · Сила 6 · Сноровка 5 · Смекалка 4».
func get_bio_text() -> String:
	return "Возраст: %s  ·  %s" % [get_age_text(), get_traits_text()]


## Сноровка ускоряет работу за станком (1.0 … 1.5).
func get_work_speed_mult() -> float:
	var base: float = 0.9 + 0.05 * float(dexterity)
	var fv: Node3D = _foreign_village()
	if fv != null and fv.has_method("get_work_mult"):
		return base * float(fv.call("get_work_mult"))
	return base


## Смекалка ускоряет рост профессии, которой научил игрок (1.0 … 1.6).
func get_learning_mult() -> float:
	var base: float = 0.9 + 0.06 * float(wit)
	var fv: Node3D = _foreign_village()
	if fv != null and fv.has_method("get_learning_mult"):
		return base * float(fv.call("get_learning_mult"))
	return base


# ---------------------------------------------------------------- Профессии жителя (учит только игрок)

func knows_profession(profession_id: String) -> bool:
	return known_professions.has(profession_id)


func get_profession_skill(profession_id: String) -> int:
	return int(known_professions.get(profession_id, 0))


## Может ли житель делать рецепты этой профессии с нужным навыком.
func can_make_recipe(recipe: Dictionary) -> bool:
	var prof_id: String = String(recipe.get("profession", ""))
	if prof_id == "":
		return true
	return get_profession_skill(prof_id) >= int(recipe.get("prof_skill", 0))


## Передать жителю профессию (это делает игрок; сами жители не учатся).
## Навык — уровень навыка игрока, но не ниже 1. Возвращает false, если уже знает.
func teach_profession(profession_id: String, skill: int = 1, announce: bool = true) -> bool:
	var id: String = String(profession_id)
	if id == "" or ProfessionDB == null or not ProfessionDB.has_profession_data(id):
		return false
	if not ProfessionDB.is_main_profession(id):
		return false
	if known_professions.has(id):
		return false
	known_professions[id] = clampi(skill, 1, ProfessionDB.MAX_SKILL)
	if announce:
		Events.notice.emit("%s освоил профессию: %s" % [display_name, ProfessionDB.get_profession_name(id)])
	return true


## Прибавка к навыку профессии жителя (растёт, пока он работает).
func add_profession_skill(profession_id: String, amount: float) -> void:
	var id: String = String(profession_id)
	if not known_professions.has(id) or amount <= 0.0:
		return
	var now: int = int(known_professions[id])
	var cap: int = ProfessionDB.MAX_SKILL if ProfessionDB != null else 300
	known_professions[id] = clampi(now + int(round(amount * get_learning_mult())), 1, cap)


## Строка профессий жителя для окна диалога.
func get_professions_text() -> String:
	if known_professions.is_empty():
		return "ничего не умеет — знания передаёт только игрок"
	var names: Array[String] = []
	for id in known_professions.keys():
		var lvl: int = int(known_professions[id])
		var pname: String = id
		if ProfessionDB != null:
			pname = ProfessionDB.get_profession_name(id)
		names.append("%s %d/%d" % [pname, lvl, 300])
	return ", ".join(names)


# ---------------------------------------------------------------- Взаимодействие (ПКМ)

func can_interact() -> bool:
	return _alive and state != State.DIALOG


func get_interaction_prompt(_actor: Node = null) -> String:
	if not _alive:
		return ""
	if is_hostile_now():
		return "ПКМ — пригрозить: %s (%s)" % [display_name, get_attitude_title()]
	return "ПКМ — поговорить: %s (отношение %s)" % [display_name, get_attitude_text()]


func interact(actor: Node) -> void:
	if not _alive or state == State.DIALOG:
		return
	if not (actor is Actor):
		return
	var partner: Actor = actor as Actor
	if is_hostile_now():
		Events.action_failed.emit("%s: «%s»" % [display_name, _line("greet_angry")])
		return
	Events.npc_talked.emit(self, partner)
	_begin_dialog(partner)


# ---------------------------------------------------------------- Добыча огня (учит игрок)

## Складывает ли житель костёр прямо сейчас (или уже складывает).
func is_making_campfire() -> bool:
	return _make_campfire_timer > 0.0


## Знает ли житель, как добыть огонь: его учили или он уже живёт в племени.
func knows_fire() -> bool:
	if taught_fire:
		return true
	if faction == "tribe" and _is_village_member():
		return true
	return false


## Житель берётся сложить костёр сам: через ~2 с рядом с ним встанет горящий костёр
## (Events.campfire_lit → ColonyManager поднимает колонию). Уже занят — false.
func order_make_campfire() -> bool:
	if not _alive or is_making_campfire():
		return false
	taught_fire = true
	_make_campfire_timer = CAMPFIRE_BUILD_DELAY
	if state == State.DIALOG:
		_end_dialog()
	return true


func _build_taught_campfire() -> void:
	if not is_inside_tree() or not _alive:
		return
	if not ResourceLoader.exists(CAMPFIRE_SCENE):
		return
	var packed: PackedScene = load(CAMPFIRE_SCENE) as PackedScene
	if packed == null:
		return
	var fire: Node3D = packed.instantiate() as Node3D
	if fire == null:
		return
	var away: Vector3 = _flat_direction(_home)
	if away == Vector3.ZERO:
		away = Vector3.FORWARD
	var spot: Vector3 = global_position + away * 1.8
	fire.name = "TaughtCampfire"
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	parent.add_child(fire)
	fire.global_position = Vector3(spot.x, Terrain.height_at(spot.x, spot.z), spot.z)
	fire.set_meta("origin_dynamic", true)
	fire.set_meta("origin_scene_path", CAMPFIRE_SCENE)
	if fire.get("max_fuel") != null:
		fire.set("fuel", float(fire.get("max_fuel")) * CAMPFIRE_BUILT_FUEL_FACTOR)
	fire.set("lit", true)
	if fire.has_method("_update_visual"):
		fire.call("_update_visual")
	Events.campfire_lit.emit(fire)


# ---------------------------------------------------------------- Путник → в племя

## Путник (чужак) согласился остаться: становится жителем племени.
func join_tribe() -> void:
	if not _alive:
		return
	remove_from_group("npc_" + faction)
	remove_from_group("wanderer")
	faction = "tribe"
	job = "gatherer"
	fears_fire = false
	attitude = maxi(attitude, 20)
	add_to_group("npc_tribe")
	add_to_group("npc")
	add_to_group("village_resident")
	var village: Node3D = _find_village()
	if village != null and village.has_method("get_center"):
		var c: Variant = village.call("get_center")
		if c is Vector3:
			var to_home: Vector3 = _flat_direction(c as Vector3)
			if to_home == Vector3.ZERO:
				to_home = Vector3.FORWARD
			var new_home: Vector3 = (c as Vector3) - to_home * 3.5
			set_home(new_home)
			global_position = Vector3(new_home.x, global_position.y, new_home.z)
	if state == State.DIALOG:
		_end_dialog()
	_enter_state(State.IDLE)


func _begin_dialog(partner: Actor) -> void:
	_dialog_partner = partner
	_enter_state(State.DIALOG)
	_state_timer = 90.0
	velocity.x = 0.0
	velocity.z = 0.0
	_small_talk_index = 0
	var panel: Node = get_tree().get_first_node_in_group("dialog_panel")
	if panel != null and panel.has_method("open_for"):
		panel.call("open_for", self)
	else:
		Events.notice.emit("%s: «%s»" % [display_name, get_greeting()])
		_end_dialog()


func _is_dialog_open() -> bool:
	var panel: Node = get_tree().get_first_node_in_group("dialog_panel")
	if panel == null or not panel.has_method("is_open_for"):
		return false
	return bool(panel.call("is_open_for", self))


func on_dialog_closed() -> void:
	if state == State.DIALOG:
		_end_dialog()


func _end_dialog() -> void:
	_dialog_partner = null
	if state == State.DIALOG:
		_enter_state(State.IDLE)


## Окно диалога закрылось со стороны игрока (далеко отошёл и т.п.) — тоже завершаем.
func force_end_dialog() -> void:
	_end_dialog()


# ---------------------------------------------------------------- Отношение

func add_attitude(delta: int) -> void:
	if delta == 0:
		return
	var was_hostile: bool = is_hostile_now()
	attitude = clampi(attitude + delta, ATTITUDE_MIN, ATTITUDE_MAX)
	var now_hostile: bool = is_hostile_now()
	if was_hostile and not now_hostile:
		Events.notice.emit("%s больше не злится" % display_name)
	elif not was_hostile and now_hostile:
		Events.action_failed.emit("%s разозлился и нападает!" % display_name)
	_agro_timer = 8.0
	_sync_village_reputation(delta)


func _village_rep_id() -> String:
	if village_id != "":
		return village_id
	return home_id


func _sync_village_reputation(delta: int) -> void:
	if Economy == null:
		return
	var vid: String = _village_rep_id()
	if vid == "":
		return
	var hour: int = WorldClock.get_hour() if WorldClock != null else 0
	var day: int = WorldClock.get_day() if WorldClock != null else 0
	var key: String = "%d:%d" % [day, hour]
	if key == _rep_tick_key:
		return
	_rep_tick_key = key
	Economy.add_reputation(vid, 1 if delta > 0 else -1)


func _effective_attitude() -> int:
	var base: int = attitude
	var vid: String = _village_rep_id()
	if vid != "" and Economy != null:
		var rep: int = Economy.get_reputation(vid)
		if rep >= 30:
			base += 10
		elif rep < 0:
			base -= 10
	return clampi(base, ATTITUDE_MIN, ATTITUDE_MAX)


## Повысить отношение за доброе слово / помощь. Возвращает, на сколько выросло.
func improve_attitude(amount: int = 3) -> int:
	var before: int = attitude
	add_attitude(amount)
	return attitude - before


# ---------------------------------------------------------------- Реплики

func _line(key: String) -> String:
	var d: Dictionary = NpcDB.get_npc(npc_id)
	return String(d.get(key, "..."))


func _get_dialogs() -> RefCounted:
	if _dialogs == null:
		var dlg_script: GDScript = load("res://data/dialogs/dialogs_data.gd")
		if dlg_script == null:
			return null
		_dialogs = dlg_script.new()
	return _dialogs


func get_greeting() -> String:
	var eff: int = _effective_attitude()
	if eff >= ATTITUDE_FRIEND:
		return _line("greet_friend")
	if eff < 0:
		return _line("greet_angry")
	var hour: int = WorldClock.get_hour() if WorldClock != null else 12
	if hour >= 21 or hour < 5:
		return NIGHT_GREETING
	var dlg: RefCounted = null
	if race_id != "" or _village_rep_id() != "":
		dlg = _get_dialogs()
	if dlg != null:
		var vid: String = _village_rep_id()
		var rep: int = Economy.get_reputation(vid) if (vid != "" and Economy != null) else 0
		if rep >= 60:
			var high: Array = dlg.call("get_rep_high_greets")
			if not high.is_empty():
				var high_line: String = String(high[_greet_counter % high.size()])
				_greet_counter += 1
				return high_line
		if race_id != "":
			var rg: Array = dlg.call("get_race_greets", race_id)
			if not rg.is_empty():
				var race_line: String = String(rg[_greet_counter % rg.size()])
				_greet_counter += 1
				return race_line
	if ROLE_GREET.has(role):
		return String(ROLE_GREET[role])
	if eff >= 20 and _line("greet") != "...":
		return _line("greet")
	return _line("greet_neutral")


## Реплика при открытии окна диалога: меняется по часу (утро/день/вечер/ночь), отношение не трогает.
func get_dialog_line() -> String:
	var hour: int = WorldClock.get_hour() if WorldClock != null else 12
	if hour >= 21 or hour < 5:
		return NIGHT_GREETING
	if EpochManager != null:
		var edlg: RefCounted = _get_dialogs()
		if edlg != null:
			var et: Array = edlg.call("get_epoch_talks", EpochManager.get_current_id())
			if not et.is_empty():
				_epoch_talk_counter += 1
				if _epoch_talk_counter % 3 == 0:
					var epoch_line: String = String(et[_epoch_talk_index % et.size()])
					_epoch_talk_index += 1
					return epoch_line
	if hour < 11 and PERIOD_TALK.has("morning"):
		return String(PERIOD_TALK["morning"])
	if hour < 17 and PERIOD_TALK.has("day"):
		return String(PERIOD_TALK["day"])
	if PERIOD_TALK.has("evening"):
		return String(PERIOD_TALK["evening"])
	return get_greeting()


## Подойти и поговорить: возвращает торговую реплику для окна торговли.
func get_trade_line() -> String:
	return _line("trade_line")


## Небольшой разговор в окне диалога. Каждая реплика чуть повышает отношение.
func get_small_talk() -> String:
	var _race_lines: Array[String] = []
	if race_id != "":
		var sdlg: RefCounted = _get_dialogs()
		if sdlg != null:
			var rt: Array = sdlg.call("get_race_talks", race_id)
			for i in rt.size():
				_race_lines.append(String(rt[i]))
	var lines: Array[String] = [
		"Огонь — это жизнь. Без него ночью холодно и страшно.",
		"Я видел в небе странные облака. Боги сердятся или радуются?",
		"Вчера у ручья были следы оленя. Свежие.",
		"Мой дед говорил: камень, который не боится воды, — самый крепкий.",
		"Ты странно говоришь, но руки у тебя умелые.",
		"В племени говорят, что ты знаешь много тайн. Расскажи ещё!",
		"Кто сильнее — мамонт или человек? Человек, если с умом.",
		"Травы помогают от боли. Только не все: красные ягоды лучше не есть.",
		"Если собрать камни в круг и разжечь внутри огонь — станет уютно.",
		"Когда людей больше, работа спорится быстрее.",
	]
	if faction == "wild":
		lines = [
			"Хм. Ты не похож на охотника. Чего тебе?",
			"У нас свои законы. Чужакам тут не рады.",
			"Ты крепкий. Но я крепче.",
			"Уходи с нашей земли, пока я добрый.",
		]
	elif faction == "strangers":
		lines = [
			"Мы живём у дальней пещеры. Огонь у нас редкий гость.",
			"Ты не такой, как мы. Но говоришь понятно.",
			"Покажи, как ты разжигаешь огонь, и я, может быть, поверю тебе.",
			"Не подходи к нашим запасам. Это по-честному.",
			"Странно: ты знаешь слова, которых не знает никто в округе.",
		]
	elif role == "child":
		lines = [
			"А ты видел мамонта? Я видел! Он огромный, как скала!",
			"Мне не разрешают к костру одному. А ты сидел близко?",
			"Когда я вырасту, буду охотником, как отец.",
		]
	elif role == "elder":
		lines = [
			"Старики помнят, как первый раз добыли огонь. Это было чудо.",
			"Слушай не слова, а то, что за ними. Так учили меня.",
			"В мои годы всё было медленнее, зато вернее.",
		]
	elif job == "trader":
		lines = [
			"Хороший товар сам себя не продаст. Нужен глаз.",
			"За монеты отдам всё что угодно. Почти.",
			"У тебя есть шкуры? Возьму по хорошей цене.",
			"Скупой платит дважды, а щедрый — получает скидку.",
		]
	elif job == "hunter":
		lines = [
			"Олень быстрый, но глупый. Волк — умный, но злой.",
			"Охота кормит племя. Земледелие — ещё сытнее, но мы не умеем.",
			"Шкура, мясо, кость — из всего можно сделать что-то нужное.",
		]
	elif job == "worker":
		lines = [
			"Пилорама скрипит, но доски выходят ровные.",
			"В печи жарко, как в грозу. Зато слитки блестят.",
			"Работа за станком — не то, что руками махать. Нужен глаз.",
		]
	elif job == "guard":
		lines = [
			"Я стою на страже, пока другие спят.",
			"Дикари приходят по ночам. Но не сегодня.",
			"Оружие должно быть всегда под рукой.",
		]
	elif job == "idle":
		lines = [
			"Духи предков смотрят на нас с неба.",
			"Раньше мы грелись у костра и не знали, что бывает иначе.",
			"Ты пришёл из мира, где всё по-другому. Расскажи.",
		]
	elif role == "guard":
		lines = [
			"Стой на страже — и племя будет спать спокойно.",
			"Я слышу каждый шорох за частоколом. Привычка.",
			"Копьё надо держать так, чтобы рука не устала.",
		]
	if not _race_lines.is_empty():
		for race_line in _race_lines:
			lines.append(race_line)
	var hour: int = WorldClock.get_hour() if WorldClock != null else 12
	var period: String = "morning"
	if hour >= 21 or hour < 5:
		period = "evening"
	elif hour >= 17:
		period = "evening"
	elif hour >= 11:
		period = "day"
	var line: String = lines[_small_talk_index % lines.size()]
	_small_talk_index += 1
	if _small_talk_index % 3 == 0 and PERIOD_TALK.has(period):
		line = String(PERIOD_TALK[period])
	if WorldClock != null:
		var day: int = WorldClock.get_day()
		if day != _small_talk_day or hour != _small_talk_hour:
			_small_talk_day = day
			_small_talk_hour = hour
			improve_attitude(3)
	return line


# ---------------------------------------------------------------- Бой и смерть

func take_damage(amount: float, from: Node = null) -> void:
	if not _alive or amount <= 0.0:
		return
	_pending_killer = from
	if needs != null:
		_in_needs_damage = true
		needs.damage(amount)
		_in_needs_damage = false
	_pending_killer = null
	if not _alive:
		return
	refresh_health_bar()
	flash_damage()
	_agro_timer = 8.0
	if from is Node3D:
		push_from((from as Node3D).global_position, 2.2)
	# Толчок не должен раскручивать: выравниваем по направлению удара.
	_knockback.y = 0.0
	if from is Actor:
		if _is_raid_raider() or (from as Node).is_in_group("raid_raider") or (from as Node).is_in_group("npc_wild"):
			# Нападение дикаря: житель племени не обижается, а даёт сдачи.
			_fight_target = from as Actor
			_agro_timer = 8.0
			_enter_state(State.FIGHT)
		else:
			_fight_target = from as Actor
			add_attitude(-25 - int(amount))
			if not is_hostile_now():
				# Не враг, но обиделся — коротко отбегает и возвращается к делам.
				_enter_state(State.FLEE)
				_state_timer = 1.2
				_dialog_partner = null
	if needs != null and needs.health <= 0.0:
		_die(from)


func _on_needs_died() -> void:
	var killer: Node = _pending_killer
	_pending_killer = null
	if killer == null and not _in_needs_damage:
		if needs != null:
			needs.revive(maxf(1.0, needs.max_health * 0.3), 30.0)
		return
	_die(killer)


func _die(killer: Node) -> void:
	if not _alive:
		return
	_alive = false
	if killer != null and killer.has_method("add_xp"):
		killer.add_xp(&"combat", float(maxf(1.0, needs.max_health * 0.08)) if needs != null else 4.0)
		if killer.has_method("collect_resource"):
			for item in loot.keys():
				var count: int = int(loot[item])
				if count > 0:
					killer.collect_resource(StringName(String(item)), count)
	Events.npc_died.emit(self, killer)
	died.emit(self, killer)
	Events.notice.emit("%s повержен" % display_name)
	if not is_inside_tree():
		return
	var parent: Node = get_parent()
	if parent != null:
		parent.remove_child(self)
	queue_free()


# ---------------------------------------------------------------- Мозги: такт

func _physics_process(delta: float) -> void:
	if not _alive or not is_inside_tree():
		return
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_state_timer = maxf(0.0, _state_timer - delta)
	_work_timer = maxf(0.0, _work_timer - delta)
	_agro_timer = maxf(0.0, _agro_timer - delta)
	_quest_marker_timer -= delta
	if _quest_marker_timer <= 0.0:
		_quest_marker_timer = 0.5
		_update_quest_marker()
	_player_cache_timer -= delta
	if _player_cache_timer <= 0.0:
		_player_cache_timer = PLAYER_CACHE_TTL
		_refresh_player_cache()
	_alarm_timer -= delta
	if _alarm_timer <= 0.0:
		var alarm_ttl: float = FAR_ALARM_CHECK_TTL if _far_from_player else ALARM_CHECK_TTL
		if _alarm_active or _in_shelter:
			alarm_ttl = ALARM_CHECK_TTL
		_alarm_timer = alarm_ttl
		_alarm_tick()
	if _make_campfire_timer > 0.0:
		_make_campfire_timer -= delta
		if _make_campfire_timer <= 0.0:
			_make_campfire_timer = -1.0
			_build_taught_campfire()
	_think_timer -= delta
	if _think_timer <= 0.0:
		var interval: float = FAR_THINK_INTERVAL if _far_from_player else NEAR_THINK_INTERVAL
		_think_timer = interval
		_think(interval)
	_act(delta)
	apply_knockback(delta)
	apply_gravity(delta)
	move_and_slide()


func _think(dt: float) -> void:
	if not _role_logged:
		_role_logged = true
		print("NPC: %s роль %s" % [name, _role_label(role)])
	# НАЛЁТЧИК: идёт к деревне, бьёт всех своих врагов и игрока.
	_think_serial += 1
	if _is_raid_raider():
		_raid_think()
		return

	# Враждебный житель: гонится и бьёт (только если игрок близко — aggro_radius).
	if is_hostile_now():
		var near_player: Actor = _find_player()
		var near_dist: float = _flat_distance(near_player.global_position) if near_player != null else INF
		if state != State.FIGHT and near_dist > aggro_radius:
			return
		if state == State.DIALOG:
			force_end_dialog_panel()
			_end_dialog()
		if state != State.FIGHT:
			_enter_state(State.FIGHT)
			_fight_target = near_player
		return
	if state == State.FIGHT:
		_fight_target = null
		if _agro_timer <= 0.0:
			if faction == "tribe" and job == "guard" and _nearest_beast_enemy() != null:
				_agro_timer = 1.0
			else:
				_enter_state(State.IDLE)
		return

	# Тревога: рядом хищник — житель укрывается в доме (к стражам не относится).
	if _alarm_active or _in_shelter:
		return

	# Осада: пожар в деревне. Не стражи бросают дела и бегут тушить (если не в бою).
	if faction == "tribe" and job != "guard" and state != State.DIALOG and state != State.FIGHT and state != State.FLEE:
		var fire: Node3D = _cached_burning_fire()
		if fire != null:
			if state != State.FIREFIGHT or _fire_target != fire:
				_start_firefight(fire)
			return
		if state == State.FIREFIGHT:
			_fire_target = null
			_enter_state(State.IDLE)

	# Защита деревни: житель-воин ищет налётчика и вступает в бой.
	var raid_enemy: Actor = _nearest_raid_enemy() if faction == "tribe" else null
	if raid_enemy != null:
		_fight_target = raid_enemy
		if state != State.FIGHT:
			_enter_state(State.FIGHT)
		return

	# Защита деревни: воин и страж ищут налётчика даже издалека.
	if faction == "tribe" and (job == "guard" or state == State.FIGHT):
		var chase: Actor = raid_enemy
		if chase != null:
			_fight_target = chase
			if state != State.FIGHT:
				_enter_state(State.FIGHT)
			return
		if state == State.FIGHT:
			_fight_target = null
			if _agro_timer <= 0.0:
				_enter_state(State.IDLE)
			return
		if job == "guard":
			var beast: Actor = _nearest_beast_enemy()
			if beast != null:
				_fight_target = beast
				if state != State.FIGHT:
					_enter_state(State.FIGHT)
				_agro_timer = maxf(_agro_timer, 1.0)
				return

	if not _home_id_resolved:
		_resolve_home_id()
	_schedule_tick()

	# Ночь: жители племени идут спать в хижины, а кому мест не хватило — жмутся к костру.
	# Не работают (кроме стражи).
	if _should_rest_at_night() and state != State.DIALOG and state != State.FLEE:
		if state == State.SLEEP:
			if _sleep_spot == Vector3.ZERO:
				_refresh_sleep_spot()
			if _sleep_spot == Vector3.ZERO:
				_start_rest()
			return
		if state != State.REST:
			_start_night_rest()
			_state_timer = 30.0
		return

	# Страх огня: заметил горящий костёр рядом — бросает дело и отходит.
	if state != State.FLEE and state != State.DIALOG and _cached_should_flee_fire():
		_start_flee()
		return

	match state:
		State.DIALOG:
			if not _is_dialog_open():
				_end_dialog()
			elif _dialog_partner != null and _flat_distance(_dialog_partner.global_position) > 7.0:
				force_end_dialog_panel()
				_end_dialog()
		State.FLEE:
			if _cached_should_flee_fire():
				_state_timer = maxf(_state_timer, 0.5)
			if _state_timer <= 0.0:
				_enter_state(State.IDLE)
		State.EAT:
			if _state_timer <= 0.0:
				_enter_state(State.IDLE)
		State.REST:
			if _state_timer <= 0.0:
				_enter_state(State.IDLE)
		State.SLEEP:
			# День (ночь прошла) — встаём и идём по делам.
			_enter_state(State.IDLE)
		State.FIREFIGHT:
			if _fire_target == null or not is_instance_valid(_fire_target) or _fire_target.get("burning") != true:
				_fire_target = null
				_enter_state(State.IDLE)
		State.CARRY:
			if _find_depot() == null or _state_timer <= 0.0:
				_enter_state(State.IDLE)
		State.WORK:
			_validate_work()
		State.IDLE:
			_pick_activity()


func _pick_activity() -> void:
	# Путник ждёт решения игрока у костра: не работает и не уходит далеко.
	if is_in_group("wanderer"):
		return
	# 0) Пожар в деревне — тушить.
	if faction == "tribe" and job != "guard":
		var fire: Node3D = _cached_burning_fire()
		if fire != null:
			_start_firefight(fire)
			return
	# 1) Голоден и есть еда — поесть.
	if needs != null and needs.hunger < 28.0 and _has_food():
		_start_eat()
		return
	# 2) Боится огня — отойти.
	if _cached_should_flee_fire():
		_start_flee()
		return
	if role == "child":
		_start_wander()
		return
	# 3) Работа: у станка — работник или тот, кому игрок передал профессию;
	#    собиратели и охотники — собирают руками; остальные отдыхают или гуляют.
	if _has_station_profession() and job != "guard":
		_start_work_station()
		return
	match job:
		"gatherer", "hunter":
			_start_work_gather()
		"worker":
			_start_work_station()
		"trader", "idle":
			_start_rest()
		"guard":
			_start_patrol()
		_:
			if is_hostile_now():
				return
			_start_wander()


func _act(delta: float) -> void:
	if _alarm_active or _in_shelter:
		_act_shelter(delta)
		return
	match state:
		State.IDLE:
			if is_in_group("wanderer"):
				# Путник стоит у огня и смотрит на него, пока игрок не решит его судьбу.
				_stop(delta)
				var near_fire: Node3D = _nearest_lit_campfire(24.0)
				if near_fire != null:
					_face_point(near_fire.global_position, delta)
			else:
				if _patrol_points.is_empty():
					_act_wander(delta)
				else:
					_act_patrol(delta)
		State.REST:
			_act_rest(delta)
		State.SLEEP:
			_act_sleep(delta)
		State.EAT:
			move_horizontal(Vector3.ZERO, delta)
		State.DIALOG:
			if _dialog_partner != null and is_instance_valid(_dialog_partner):
				_face_point(_dialog_partner.global_position, delta)
			move_horizontal(Vector3.ZERO, delta)
		State.FLEE:
			_act_flee(delta)
		State.FIGHT:
			_act_fight(delta)
		State.WORK:
			_act_work(delta)
		State.CARRY:
			_act_carry(delta)
		State.FIREFIGHT:
			_act_firefight(delta)


# ---------------------------------------------------------------- Походка и помощники

func _flat_distance(point: Vector3) -> float:
	var d: Vector3 = point - global_position
	d.y = 0.0
	return d.length()


func _flat_direction(point: Vector3) -> Vector3:
	var d: Vector3 = point - global_position
	d.y = 0.0
	if d.length_squared() < 0.0001:
		return Vector3.ZERO
	return d.normalized()


func _move_to(point: Vector3, delta: float, speed_mult: float = 1.0) -> void:
	var dir: Vector3 = _flat_direction(point)
	if dir == Vector3.ZERO:
		move_horizontal(Vector3.ZERO, delta)
		return
	move_horizontal(dir, delta, speed_mult * get_environment_speed_multiplier())


func _stop(delta: float) -> void:
	move_horizontal(Vector3.ZERO, delta)


func _face_point(point: Vector3, delta: float) -> void:
	var dir: Vector3 = _flat_direction(point)
	if dir != Vector3.ZERO:
		rotate_visual_toward(dir, delta)


func _refresh_player_cache() -> void:
	_player_cache_timer = PLAYER_CACHE_TTL
	var tree: SceneTree = get_tree()
	if _player_ref != null and not is_instance_valid(_player_ref):
		_player_ref = null
	if tree != null and (_player_ref == null or not _player_ref.is_inside_tree()):
		var node: Node = tree.get_first_node_in_group("player")
		_player_ref = node as Actor if node is Actor else null
	_player_found = _player_ref != null
	if not _player_found:
		_far_from_player = true
		return
	_player_pos_cache = _player_ref.global_position
	_far_from_player = _flat_distance(_player_pos_cache) > FAR_THINK_DISTANCE


func _find_player() -> Actor:
	if _player_ref != null and not is_instance_valid(_player_ref):
		_player_ref = null
	if _player_cache_timer <= 0.0 or _player_ref == null:
		_refresh_player_cache()
	return _player_ref


# ---------------------------------------------------------------- Налёты (RaiderManager) и ночь

## Это налётчик из волны RaidManager?
func _is_raid_raider() -> bool:
	return is_in_group("raid_raider")


func _nodes_cached(group: String, ttl: float) -> Array:
	if not is_inside_tree():
		return []
	var t: float = float(_group_cache_t.get(group, 0.0))
	var now: float = float(Time.get_ticks_msec()) * 0.001
	if _group_cache.has(group) and now - t < ttl:
		return _group_cache[group] as Array
	var fresh: Array = []
	for node in get_tree().get_nodes_in_group(group):
		if is_instance_valid(node):
			fresh.append(node)
	_group_cache[group] = fresh
	_group_cache_t[group] = now
	return fresh


## Ближайший живой налётчик в радиусе 45 м.
func _nearest_raid_enemy() -> Actor:
	# Мирный режим: жители не ищут налётчиков и не бросаются в бой.
	if GameRules != null and GameRules.is_peaceful():
		return null
	var raiders: Array = _shared_raid_raiders()
	if raiders.is_empty():
		return null
	var best: Actor = null
	var best_d: float = 45.0
	for node in raiders:
		if not is_instance_valid(node):
			continue
		var actor: Actor = node as Actor
		if actor == null:
			continue
		if actor.has_method("is_alive") and not bool(actor.call("is_alive")):
			continue
		var d: float = _flat_distance((actor as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = actor
	return best


func _shared_raid_raiders() -> Array:
	var now: int = Time.get_ticks_msec()
	if _raid_shared_ms >= 0 and now - _raid_shared_ms < RAID_SHARED_CACHE_MS:
		return _raid_shared
	var tree: SceneTree = get_tree()
	if tree == null:
		return []
	var fresh: Array = []
	for node in tree.get_nodes_in_group("raid_raider"):
		if is_instance_valid(node) and node is Actor:
			fresh.append(node)
	_raid_shared = fresh
	_raid_shared_ms = now
	return _raid_shared


## Ближайший живой враждебный зверь рядом со стражем (не налётчик, не житель).
func _nearest_beast_enemy() -> Actor:
	if not (job == "guard" or role == "guard"):
		return null
	if get_tree() == null:
		return null
	var best: Actor = null
	var best_d: float = GUARD_BEAST_RADIUS
	for node in _shared_beasts():
		if not is_instance_valid(node) or not (node is Actor):
			continue
		if node.is_in_group("raid_raider") or node.is_in_group("npc"):
			continue
		if not node.is_in_group("hostile_creature") and node.get("hostile") != true:
			continue
		if node.has_method("is_alive") and not bool(node.call("is_alive")):
			continue
		var d: float = _flat_distance((node as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = node as Actor
	return best


func _shared_beasts() -> Array:
	var now: int = Time.get_ticks_msec()
	if _beast_shared_ms >= 0 and now - _beast_shared_ms < RAID_SHARED_CACHE_MS:
		return _beast_shared
	if not is_inside_tree():
		return []
	var tree: SceneTree = get_tree()
	var fresh: Array = []
	for group in ["hostile_creature", "creature"]:
		for node in tree.get_nodes_in_group(group):
			if is_instance_valid(node) and node is Actor and not fresh.has(node):
				fresh.append(node)
	_beast_shared = fresh
	_beast_shared_ms = now
	return _beast_shared


func _get_schedule() -> RefCounted:
	if _schedule == null:
		_schedule = load("res://data/npcs/schedule_data.gd").new()
	return _schedule


func _schedule_period() -> String:
	if WorldClock == null:
		return ""
	return String(_get_schedule().get_period(WorldClock.get_hour()))


func _schedule_tick() -> void:
	var period: String = _schedule_period()
	if period == "":
		return
	var schedule: RefCounted = _get_schedule()
	var action: String = String(schedule.get_action(job, period))
	if period != _last_period:
		_last_period = period
		print("NPC: %s период %s (%s)" % [name, period, String(schedule.get_activity_label(action))])
	if period == "night":
		return
	if _last_applied_period == period:
		return
	if state == State.DIALOG or state == State.FIGHT or state == State.FLEE or state == State.FIREFIGHT or state == State.CARRY:
		return
	if _is_raid_raider() or is_hostile_now():
		return
	var applied: bool = true
	match action:
		"WORK":
			if role == "child" or job == "guard":
				if state == State.WORK:
					_enter_state(State.IDLE)
			elif state == State.IDLE or state == State.REST:
				_enter_state(State.WORK)
		"EAT":
			if state != State.EAT:
				applied = _has_food()
				if applied:
					_start_eat()
		"REST":
			if state != State.REST:
				_start_rest()
		"IDLE":
			if state == State.WORK or state == State.EAT or state == State.REST:
				_enter_state(State.IDLE)
	_last_applied_period = period if applied else ""


## Жители племени ночью отдыхают у костра (кроме воинов-стражей и налётчиков).
func _should_rest_at_night() -> bool:
	if WorldClock == null or not WorldClock.is_night():
		return false
	if not _is_village_member():
		return false
	if job == "guard":
		return false
	if _is_raid_raider():
		return false
	return true


## Мозги налётчика: бьёт ближайшего врага (жителя племени или игрока), иначе идёт к деревне.
func _raid_think() -> void:
	# Поджигатель осады: сначала добегает до хижины и поджигает её (одну за осаду).
	if raid_burner and not _burn_done:
		if _burn_target == null or not is_instance_valid(_burn_target):
			_burn_target = _pick_hut_to_burn()
			_burn_timer = 2.2
		if _burn_target != null and is_instance_valid(_burn_target):
			var d_hut: float = _flat_distance(_burn_target.global_position)
			if d_hut > 2.6:
				_face_point(_burn_target.global_position, 0.0)
				_wander_target = _burn_target.global_position
				if state == State.FIGHT:
					_fight_target = null
					_enter_state(State.IDLE)
				return
			# Добежал: поджигатель не отвлекается на драку, пока не подожжёт хижину.
			if state != State.IDLE:
				_fight_target = null
				_enter_state(State.IDLE)
			_stop(0.0)
			_burn_timer -= 0.35
			if _burn_timer <= 0.0:
				_ignite_burn_target()
				_burn_done = true
				_burn_target = null
	var target: Actor = _find_raid_victim()
	if target != null:
		_fight_target = target
		if state != State.FIGHT:
			_enter_state(State.FIGHT)
		_agro_timer = 4.0
		return
	if state == State.FIGHT:
		_fight_target = null
		_enter_state(State.IDLE)
	# Дошёл до деревни — бродит вокруг, ждёт добычу.
	var goal: Vector3 = _raid_goal()
	if _flat_distance(goal) > 2.0:
		_wander_target = goal
		if state != State.IDLE:
			_enter_state(State.IDLE)


func _find_raid_victim() -> Actor:
	# Мирный режим: налётчики (даже от ручного start_raid) никого не ищут и не бьют.
	if GameRules != null and GameRules.is_peaceful():
		return null
	var best: Actor = null
	var best_d: float = 16.0
	var player: Actor = _find_player()
	if player != null and is_instance_valid(player):
		var dp: float = _flat_distance(player.global_position)
		if dp < 13.0:
			best = player
			best_d = dp
	for node in _nodes_cached("npc_tribe", 0.5):
		if not is_instance_valid(node) or not (node is Actor):
			continue
		if node == self:
			continue
		if node.has_method("is_alive") and not bool(node.call("is_alive")):
			continue
		var d: float = _flat_distance((node as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = node as Actor
	return best


func _raid_goal() -> Vector3:
	if raid_burner and not _burn_done and _burn_target != null and is_instance_valid(_burn_target):
		return _burn_target.global_position
	if raid_target_point.x < 9000.0:
		return raid_target_point
	var v: Node3D = _find_village()
	if v != null:
		return v.global_position
	return _home


func _find_village() -> Node3D:
	if faction.begins_with("foreign_"):
		var own: Node3D = _foreign_village()
		if own != null:
			return own
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var node: Node = tree.get_first_node_in_group("village")
	if node is Node3D:
		return node as Node3D
	return null


## Своя чужая деревня (null — житель не из чужой деревни).
func _foreign_village() -> Node3D:
	if village_id == "" or not faction.begins_with("foreign_"):
		return null
	if ForeignVillages != null:
		var v: Variant = ForeignVillages.get_village(village_id)
		if v is Node3D and is_instance_valid(v):
			return v as Node3D
	var parent: Node = get_parent()
	if parent != null:
		var by_name: Node = parent.get_node_or_null(NodePath("ForeignVillage_" + village_id))
		if by_name is Node3D and is_instance_valid(by_name):
			return by_name as Node3D
	return null


func _find_depot() -> Node3D:
	var village: Node3D = _find_village()
	if village != null and village.has_method("get_depot"):
		var depot: Variant = village.call("get_depot")
		if depot is Node3D and is_instance_valid(depot):
			return depot as Node3D
	var node: Node = get_tree().get_first_node_in_group("village_storage")
	if node is Node3D and is_instance_valid(node):
		return node as Node3D
	return null


func _get_depot_storage(depot: Node3D) -> InventoryComponent:
	if depot == null or not is_instance_valid(depot):
		return null
	if not depot.has_method("get_storage"):
		return null
	var storage: Variant = depot.call("get_storage")
	if storage is InventoryComponent:
		return storage as InventoryComponent
	return null


func _nearest_lit_campfire(max_dist: float = 40.0) -> Node3D:
	var best: Node3D = null
	var best_dist: float = max_dist
	for node in _nodes_cached("campfire", 0.5):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if not node.has_method("is_lit") or not bool(node.call("is_lit")):
			continue
		var dist: float = _flat_distance((node as Node3D).global_position)
		if dist < best_dist:
			best_dist = dist
			best = node as Node3D
	return best


# ---------------------------------------------------------------- Осада: поджоги и тушение

## Хижина, которую поджигатель пойдёт жечь (ближайшая целая и не горящая).
func _pick_hut_to_burn() -> Node3D:
	# Мирный режим: поджигатели из ручной осады ничего не жгут.
	if GameRules != null and GameRules.is_peaceful():
		return null
	var village: Node3D = _find_village()
	if village == null or not village.has_method("get_huts"):
		return null
	var huts: Array = village.call("get_huts") as Array
	var best: Node3D = null
	var best_d: float = INF
	for h in huts:
		if not is_instance_valid(h) or not (h is Node3D):
			continue
		if _is_node_burning(h as Node3D):
			continue
		var d: float = _flat_distance((h as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = h as Node3D
	return best


func _is_node_burning(n: Node3D) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	for child in n.get_children():
		if child.is_in_group("hut_fire") and child.get("burning") == true:
			return true
	return false


func _ignite_burn_target() -> void:
	var village: Node3D = _find_village()
	if village != null and village.has_method("ignite_hut") and _burn_target != null and is_instance_valid(_burn_target):
		var ok: Variant = village.call("ignite_hut", _burn_target)
		if ok == true:
			Events.notice.emit("%s поджёг хижину!" % display_name)


## Ближайший горящий пожар в деревне (группа hut_fire), в пределах 45 м от дома.
func _find_burning_fire() -> Node3D:
	if get_tree() == null:
		return null
	var best: Node3D = null
	var best_d: float = 45.0
	for node in _shared_burning_fires():
		if not is_instance_valid(node):
			continue
		var d: float = _flat_distance((node as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = node as Node3D
	return best


func _shared_burning_fires() -> Array:
	var now: int = Time.get_ticks_msec()
	if _burning_fire_shared_ms >= 0 and now - _burning_fire_shared_ms < FIRE_SHARED_CACHE_MS:
		return _burning_fire_shared
	var tree: SceneTree = get_tree()
	if tree == null:
		return []
	var fresh: Array = []
	for node in tree.get_nodes_in_group("hut_fire"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.get("burning") != true:
			continue
		fresh.append(node)
	_burning_fire_shared = fresh
	_burning_fire_shared_ms = now
	return _burning_fire_shared


func _cached_burning_fire() -> Node3D:
	if _fire_serial == _think_serial:
		return _fire_cached
	_fire_cached = _find_burning_fire()
	_fire_serial = _think_serial
	return _fire_cached


func _cached_should_flee_fire() -> bool:
	if _flee_serial == _think_serial:
		return _flee_cached
	_flee_cached = _should_flee_fire()
	_flee_serial = _think_serial
	return _flee_cached


func _start_firefight(fire: Node3D) -> void:
	if fire == null or not is_instance_valid(fire):
		return
	if state == State.SLEEP:
		_sleep_spot = Vector3.ZERO
	if state == State.DIALOG:
		force_end_dialog_panel()
		_dialog_partner = null
	_fire_target = fire
	_enter_state(State.FIREFIGHT)


## Подбежать к огню и заливать его водой (медленнее, чем игрок).
func _act_firefight(delta: float) -> void:
	if _fire_target == null or not is_instance_valid(_fire_target) or _fire_target.get("burning") != true:
		_fire_target = null
		_enter_state(State.IDLE)
		return
	var fp: Vector3 = _fire_target.global_position
	if _flat_distance(fp) > 2.3:
		_move_to(fp, delta, 1.15)
		return
	_stop(delta)
	_face_point(fp, delta)
	if _fire_target.has_method("douse"):
		_fire_target.call("douse", 0.05 * delta, false)


# ---------------------------------------------------------------- Гуляние (IDLE)

func _start_wander() -> void:
	_pick_wander_target()


func _pick_wander_target() -> void:
	var radius: float = home_radius
	var village: Node3D = _find_village()
	if village != null and village.has_method("get_radius"):
		radius = maxf(radius, float(village.call("get_radius")) * 0.7)
	var angle: float = randf() * TAU
	var r: float = randf() * maxf(1.0, radius)
	var tx: float = _home.x + cos(angle) * r
	var tz: float = _home.z + sin(angle) * r
	_wander_target = Vector3(tx, Terrain.height_at(tx, tz), tz)


## Блуждание без дела. Налётчики идут к деревне, а дойдя — кружат вокруг неё.
func _act_wander(delta: float) -> void:
	if _is_raid_raider():
		# Поджигатель осады: идёт к выбранной хижине и стоит у неё, пока не подожжёт.
		if raid_burner and not _burn_done and _burn_target != null and is_instance_valid(_burn_target):
			var hp: Vector3 = _burn_target.global_position
			if _flat_distance(hp) > 2.0:
				_move_to(hp, delta, 0.9)
			else:
				_stop(delta)
				_face_point(hp, delta)
			return
		var goal: Vector3 = _raid_goal()
		if _flat_distance(goal) > 4.0:
			_move_to(goal, delta, 0.8)
			return
		if _wander_target == Vector3.ZERO or _flat_distance(_wander_target) < 0.8:
			var ang: float = randf() * TAU
			var r: float = randf_range(2.0, 9.0)
			_wander_target = goal + Vector3(cos(ang) * r, 0.0, sin(ang) * r)
		_move_to(_wander_target, delta, 0.5)
		return
	if _wander_target == Vector3.ZERO or _flat_distance(_wander_target) < 0.8:
		_pick_wander_target()
		if randf() < 0.35:
			_stop(delta)
			return
	_move_to(_wander_target, delta, 0.45)


# ---------------------------------------------------------------- Патруль стражи (IDLE)

## Маршрут стража: 4 точки вокруг костра деревни. Уже построенный маршрут не сбрасывается.
func _start_patrol() -> void:
	var village: Node3D = _find_village()
	if village == null or not is_instance_valid(village):
		_patrol_points = []
		return
	var center: Vector3 = village.global_position
	if village.has_method("get_center"):
		var c: Variant = village.call("get_center")
		if c is Vector3:
			center = c as Vector3
	if not _patrol_points.is_empty() and _patrol_center.is_equal_approx(center):
		return
	var radius: float = 10.0
	if village.has_method("get_radius"):
		radius = clampf(float(village.call("get_radius")) * 0.7, 7.0, 13.0)
	var base_angle: float = atan2(_home.x - center.x, _home.z - center.z)
	if Vector2(_home.x - center.x, _home.z - center.z).length() < 1.0:
		base_angle = float(absi(hash(get_instance_id())) % 360) * 0.0174533
	_patrol_points = []
	for i in 4:
		var a: float = base_angle + float(i) * TAU / 4.0
		var px: float = center.x + sin(a) * radius
		var pz: float = center.z + cos(a) * radius
		_patrol_points.append(Vector3(px, Terrain.height_at(px, pz), pz))
	_patrol_center = center
	_patrol_index = 0
	_patrol_timer = 0.0


## Обход маршрута по кругу с короткой остановкой на каждой точке.
func _act_patrol(delta: float) -> void:
	if _patrol_points.is_empty():
		_act_wander(delta)
		return
	if _patrol_timer > 0.0:
		_patrol_timer -= delta
		_stop(delta)
		return
	var pt: Vector3 = _patrol_points[_patrol_index % _patrol_points.size()]
	if _flat_distance(pt) < 0.8:
		_patrol_timer = 1.5
		_patrol_index = (_patrol_index + 1) % _patrol_points.size()
		_stop(delta)
		return
	_move_to(pt, delta, 0.5)


# ---------------------------------------------------------------- Отдых у костра (REST)

func _start_rest() -> void:
	_enter_state(State.REST)
	_state_timer = randf_range(rest_min_time, rest_max_time)


func _rest_point() -> Vector3:
	var fire: Node3D = _nearest_lit_campfire()
	if fire != null:
		var away: Vector3 = _flat_direction(fire.global_position)
		if away == Vector3.ZERO:
			away = Vector3.FORWARD
		return fire.global_position + away * 2.6
	return _home


func _act_rest(delta: float) -> void:
	var point: Vector3 = _rest_point()
	if _flat_distance(point) > 0.9:
		_move_to(point, delta, 0.8)
		return
	_stop(delta)
	var fire: Node3D = _nearest_lit_campfire()
	if fire != null:
		_face_point(fire.global_position, delta)


# ---------------------------------------------------------------- Сон в хижине (SLEEP)

## Ночью — в хижину (спальни деревни), а если мест нет — к костру.
func _start_night_rest() -> void:
	_refresh_sleep_spot()
	if _sleep_spot != Vector3.ZERO:
		_enter_state(State.SLEEP)
		_state_timer = 30.0
		return
	_start_rest()


## Пересчитать точку сна: деревня даёт свободное место в хижине или пусто (спать у костра).
func _refresh_sleep_spot() -> void:
	var village: Node3D = _find_village()
	if village == null or not village.has_method("get_sleep_spot"):
		_sleep_spot = Vector3.ZERO
		return
	var spot: Variant = village.call("get_sleep_spot", self)
	if typeof(spot) == TYPE_VECTOR3 and (spot as Vector3) != Vector3.ZERO:
		_sleep_spot = spot as Vector3
	else:
		_sleep_spot = Vector3.ZERO


## Спит ли житель сейчас в хижине (учитывается при подсчёте занятых мест в деревне).
func is_sleeping_here() -> bool:
	return _alive and state == State.SLEEP


## Идёт к своей хижине и ложится спать; утром встаёт сам (см. _think).
func _act_sleep(delta: float) -> void:
	if _sleep_spot == Vector3.ZERO:
		_start_rest()
		return
	if _flat_distance(_sleep_spot) > 0.6:
		_move_to(_sleep_spot, delta, 0.85)
		return
	_stop(delta)
	var fire: Node3D = _nearest_lit_campfire()
	if fire != null:
		_face_point(fire.global_position, delta)


# ---------------------------------------------------------------- Еда (EAT)

func _has_food() -> bool:
	if inventory == null:
		return false
	for slot in inventory.get_slots():
		if ItemDB.is_food(slot["id"]):
			return true
	return false


func _start_eat() -> void:
	if inventory == null or needs == null:
		return
	for slot in inventory.get_slots():
		var id: StringName = slot["id"]
		if not ItemDB.is_food(id):
			continue
		var stats: Dictionary = ItemDB.get_food_stats(id)
		if inventory.remove_item(id, 1):
			needs.eat(
				float(stats.get("hunger", 0.0)),
				0.0,
				float(stats.get("health", 0.0))
			)
			_enter_state(State.EAT)
			_state_timer = 1.5
			return


# ---------------------------------------------------------------- Страх огня (FLEE)

## Живёт ли этот житель в деревне (дом внутри её радиуса).
## Такие жители привыкли к костру племени и не боятся его.
func _is_village_member() -> bool:
	if faction.begins_with("foreign_"):
		var own: Node3D = _foreign_village()
		if own == null:
			return false
		return _home_near_village(own)
	# Дикари и чужаки никогда не считаются своими, даже если стоят рядом с деревней.
	if faction != "tribe":
		return false
	var village: Node3D = _find_village()
	if village == null:
		return false
	return _home_near_village(village)


## Дом жителя внутри радиуса этой деревни (житель привык к её костру).
func _home_near_village(village: Node3D) -> bool:
	if village == null or not is_instance_valid(village):
		return false
	var center: Vector3 = village.global_position
	if village.has_method("get_center"):
		var c: Variant = village.call("get_center")
		if c is Vector3:
			center = c as Vector3
	var radius: float = 12.0
	if village.has_method("get_radius"):
		radius = float(village.call("get_radius"))
	var d: Vector3 = _home - center
	d.y = 0.0
	return d.length() <= radius + 2.0


func _resolve_home_id() -> void:
	_home_id_resolved = true
	if home_id != "":
		return
	if not _is_village_member():
		return
	var village: Node3D = _find_village()
	if village == null:
		return
	if village.has_method("get_village_id"):
		home_id = String(village.call("get_village_id"))
		return
	var prop: Variant = village.get("village_id")
	if typeof(prop) == TYPE_STRING or typeof(prop) == TYPE_STRING_NAME:
		home_id = String(prop)
		return
	if village.has_method("get_village_name"):
		home_id = String(village.call("get_village_name"))


func _should_flee_fire() -> bool:
	if faction == "tribe" and job == "guard":
		return false
	if not fears_fire or is_friend() or _is_village_member():
		return false
	for node in _shared_lit_campfires():
		if not is_instance_valid(node):
			continue
		var radius: float = 6.0
		if node.has_method("get_heat_radius"):
			radius = float(node.call("get_heat_radius")) + 1.5
		if _flat_distance((node as Node3D).global_position) <= radius:
			return true
	return false


func _shared_lit_campfires() -> Array:
	var now: int = Time.get_ticks_msec()
	if _lit_fire_shared_ms >= 0 and now - _lit_fire_shared_ms < FIRE_SHARED_CACHE_MS:
		return _lit_fire_shared
	var tree: SceneTree = get_tree()
	if tree == null:
		return []
	var fresh: Array = []
	for node in tree.get_nodes_in_group("campfire"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if not node.has_method("is_lit") or not bool(node.call("is_lit")):
			continue
		fresh.append(node)
	_lit_fire_shared = fresh
	_lit_fire_shared_ms = now
	return _lit_fire_shared


func _start_flee() -> void:
	_enter_state(State.FLEE)
	_state_timer = 2.5
	_dialog_partner = null


func _act_flee(delta: float) -> void:
	var fire: Node3D = _nearest_lit_campfire(12.0)
	if fire == null:
		_stop(delta)
		return
	var away: Vector3 = _flat_direction(fire.global_position)
	if away == Vector3.ZERO:
		away = Vector3.FORWARD
	move_horizontal(-away, delta, 0.85)


# ---------------------------------------------------------------- Тревога и укрытие

func is_alarmed() -> bool:
	return _alarm_active


func in_shelter() -> bool:
	return _in_shelter


func _can_shelter_from_threat() -> bool:
	if not _alive or _is_raid_raider() or is_hostile_now():
		return false
	if faction != "tribe":
		return false
	if job == "guard" or role == "guard":
		return false
	return true


func raise_alarm(source: Node) -> void:
	if not _can_shelter_from_threat():
		return
	if state == State.DIALOG:
		force_end_dialog_panel()
		_dialog_partner = null
	_alarm_active = true
	_in_shelter = false
	_alarm_source = source
	_alarm_spot = _pick_shelter_spot()
	if state == State.SLEEP or state == State.REST or state == State.EAT or state == State.WORK or state == State.CARRY or state == State.FLEE:
		_enter_state(State.IDLE)


func clear_alarm() -> void:
	_alarm_active = false
	_in_shelter = false
	_alarm_spot = Vector3.ZERO
	_alarm_source = null
	if state == State.SLEEP or state == State.REST or state == State.EAT or state == State.WORK or state == State.CARRY or state == State.FLEE:
		_enter_state(State.IDLE)


func _alarm_tick() -> void:
	if not _can_shelter_from_threat():
		if _alarm_active or _in_shelter:
			clear_alarm()
		return
	var d: float = _nearest_threat_distance()
	if not _alarm_active:
		if d <= ALARM_RADIUS:
			raise_alarm(null)
		return
	if d > ALARM_RADIUS + ALARM_HYSTERESIS:
		clear_alarm()


func _nearest_threat_distance() -> float:
	if get_tree() == null:
		return INF
	var limit: float = ALARM_RADIUS + ALARM_HYSTERESIS
	var limit_sq: float = limit * limit
	var origin: Vector3 = global_position
	var center: Vector3 = origin
	var village: Node3D = _find_village()
	if village != null and is_instance_valid(village):
		center = village.global_position
		if village.has_method("get_center"):
			var c: Variant = village.call("get_center")
			if c is Vector3:
				center = c as Vector3
	var best: float = INF
	for node in _nodes_cached("hostile_creature", ALARM_CHECK_TTL):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.has_method("is_alive") and not bool(node.call("is_alive")):
			continue
		var point: Vector3 = (node as Node3D).global_position
		var d: Vector3 = point - origin
		d.y = 0.0
		var dv: Vector3 = point - center
		dv.y = 0.0
		var d_sq: float = d.length_squared()
		var dv_sq: float = dv.length_squared()
		if d_sq > limit_sq and dv_sq > limit_sq:
			continue
		best = minf(best, minf(sqrt(d_sq), sqrt(dv_sq)))
	for node in _nodes_cached("creature", ALARM_CHECK_TTL):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.is_in_group("hostile_creature"):
			continue
		if node.get("hostile") != true:
			continue
		if node.has_method("is_alive") and not bool(node.call("is_alive")):
			continue
		var point2: Vector3 = (node as Node3D).global_position
		var d2: Vector3 = point2 - origin
		d2.y = 0.0
		var dv2: Vector3 = point2 - center
		dv2.y = 0.0
		var d2_sq: float = d2.length_squared()
		var dv2_sq: float = dv2.length_squared()
		if d2_sq > limit_sq and dv2_sq > limit_sq:
			continue
		best = minf(best, minf(sqrt(d2_sq), sqrt(dv2_sq)))
	return best


func _pick_shelter_spot() -> Vector3:
	var reach: float = maxf(1.0, move_speed) * ALARM_SPEED_MULT * maxf(1.0, ALARM_MAX_TIME - 2.0)
	var ordered: Array = []
	var village: Node3D = _find_village()
	if village != null and is_instance_valid(village):
		if village.has_method("get_sleep_spot"):
			var sp: Variant = village.call("get_sleep_spot", self)
			if typeof(sp) == TYPE_VECTOR3 and (sp as Vector3) != Vector3.ZERO:
				ordered.append(sp as Vector3)
		elif village.has_method("get_huts"):
			var huts: Array = village.call("get_huts") as Array
			for h in huts:
				if is_instance_valid(h) and h is Node3D:
					ordered.append((h as Node3D).global_position)
	var home_ok: bool = home_position.x < 9000.0 and is_finite(home_position.x) and is_finite(home_position.z)
	var base: Vector3 = home_position if home_ok else _home
	if base != Vector3.ZERO:
		ordered.append(base)
	if village != null and is_instance_valid(village):
		var center: Vector3 = village.global_position
		if village.has_method("get_center"):
			var c: Variant = village.call("get_center")
			if c is Vector3:
				center = c as Vector3
		ordered.append(center)
	var best: Vector3 = Vector3.ZERO
	var best_d: float = INF
	for raw in ordered:
		var p: Vector3 = raw as Vector3
		var d: float = _flat_distance(p)
		if d <= reach:
			return p
		if d < best_d:
			best_d = d
			best = p
	return best


func _act_shelter(delta: float) -> void:
	if _alarm_spot == Vector3.ZERO:
		_alarm_spot = _pick_shelter_spot()
	if _alarm_spot == Vector3.ZERO:
		_stop(delta)
		_in_shelter = true
		return
	if _flat_distance(_alarm_spot) > 0.7:
		_in_shelter = false
		_move_to(_alarm_spot, delta, ALARM_SPEED_MULT)
		return
	_stop(delta)
	_in_shelter = true


# ---------------------------------------------------------------- Работа: сбор ресурсов (WORK)

## Добывает то, что берётся руками: палочки, малые камни, лианы, траву.
## Деревья и камни жители без нужды не трогают — это добыча игрока.
func _pick_gather_resource() -> ResourceNode:
	if _work_node != null and is_instance_valid(_work_node) and not _work_node.is_depleted() and _work_node.can_interact():
		return _work_node
	var best: ResourceNode = null
	var best_dist: float = INF
	for node in _nodes_cached("resource_node", 0.5):
		if not is_instance_valid(node) or not (node is ResourceNode):
			continue
		var rn: ResourceNode = node as ResourceNode
		if rn.is_depleted() or not rn.can_interact():
			continue
		if rn.required_tool_class != &"":
			continue
		match job:
			"gatherer":
				if rn.resource_id != &"vine" and rn.resource_id != &"herb" and rn.resource_id != &"small_stone" and rn.resource_id != &"sticks":
					continue
			"hunter":
				if rn.resource_id != &"sticks" and rn.resource_id != &"small_stone":
					continue
		var d: float = _flat_distance(rn.global_position)
		if d > work_radius or d >= best_dist:
			continue
		best_dist = d
		best = rn
	return best


## Идёт к выбранному ресурсу и собирает его. Некуда идти — отдыхает.
func _start_work_gather() -> void:
	var node: ResourceNode = _pick_gather_resource()
	if node == null:
		if inventory != null and inventory.get_total_count() > 0 and _find_depot() != null:
			# Собирать нечего, но в сумке что-то есть — несём на склад.
			_depot_target = _find_depot()
			_enter_state(State.CARRY)
			_state_timer = 45.0
			return
		_start_rest()
		return
	_enter_state(State.WORK)
	_work_node = node
	_work_station = null
	_work_timer = 0.6


func _start_work_station() -> void:
	var station: Node3D = _find_station_target()
	if station == null:
		_start_rest()
		return
	# За станком нужны материалы и право делать вещи этой станции.
	# Нет материалов или нет профессии — житель ждёт у костра (профессии учит только игрок).
	var station_id: String = "workbench"
	if station.has_method("get_station_id"):
		station_id = String(station.call("get_station_id"))
	if _find_station_recipe(station_id).is_empty():
		_start_rest()
		return
	_enter_state(State.WORK)
	_work_station = station
	_work_node = null
	_work_timer = 0.6
	_work_progress = 0


## Есть ли у жителя профессия (переданная игроком), по которой работают за станком.
func _has_station_profession() -> bool:
	for pid in known_professions.keys():
		if ProfessionDB != null and ProfessionDB.is_main_profession(String(pid)):
			return true
	return false


func _find_station_target() -> Node3D:
	var best: Node3D = null
	var best_dist: float = work_radius
	for node in _nodes_cached("station", 1.0):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		# Колодец, факел и прочие постройки без станка пропускаем: за ними не работают.
		var sid: String = ""
		if node.has_method("get_station_id"):
			sid = String(node.call("get_station_id"))
		if sid == "":
			continue
		var d: float = _flat_distance((node as Node3D).global_position)
		if d < best_dist:
			best_dist = d
			best = node as Node3D
	return best


func _validate_work() -> void:
	if role == "child":
		_enter_state(State.IDLE)
		return
	if job == "guard":
		_enter_state(State.IDLE)
		return
	if job == "worker" or _has_station_profession():
		if _work_station == null or not is_instance_valid(_work_station):
			_start_work_station()
	else:
		if _work_node == null or not is_instance_valid(_work_node):
			_start_work_gather()
			return
		if _work_node.is_depleted() or not _work_node.can_interact():
			_work_node = null
			_start_work_gather()


func _act_work(delta: float) -> void:
	if _work_station != null and is_instance_valid(_work_station):
		var sp: Vector3 = _work_station.global_position
		if _flat_distance(sp) > 2.7:
			_move_to(sp, delta)
			return
		_stop(delta)
		_face_point(sp, delta)
		if _work_timer <= 0.0:
			_work_timer = 1.2
			_work_station_pulse()
		return

	if _work_node != null and is_instance_valid(_work_node):
		if not _work_node.is_inside_tree():
			return
		var np: Vector3 = _work_node.global_position
		if _flat_distance(np) > 2.2:
			_move_to(np, delta)
			return
		_stop(delta)
		_face_point(np, delta)
		if _work_timer <= 0.0:
			_work_timer = 1.3
			_work_node.interact(self)
			_check_inventory_after_gain()


## Один «удар» за станком: опыт и постепенно — готовая вещь.
func _work_station_pulse() -> void:
	if skills != null:
		skills.add_xp(&"survival", 1.5)
	_work_progress += 1
	# Сноровка: чем ловчее житель, тем быстрее падает счётчик до готовой вещи.
	var need: int = maxi(2, int(round(6.0 / get_work_speed_mult())))
	if _work_progress >= need:
		_work_progress = 0
		_produce_station_item()
	_check_inventory_after_gain()


func _produce_station_item() -> void:
	if inventory == null or _work_station == null:
		return
	var station_id: String = "workbench"
	if _work_station.has_method("get_station_id"):
		station_id = String(_work_station.call("get_station_id"))
	var recipe: Dictionary = _find_station_recipe(station_id)
	if recipe.is_empty():
		# Материалов нет ни в сумке, ни на складе — идём к костру, пока склад не пополнят.
		_start_rest()
		return
	var inputs: Dictionary = recipe.get("inputs", {})
	if inputs.is_empty():
		return
	# Материалы берутся из сумки жителя, а чего не хватает — со склада деревни.
	# Без материалов станок не работает: житель идёт к костру ждать, пока склад пополнят.
	var storage: InventoryComponent = _get_depot_storage(_find_depot())
	if not _can_pay_inputs(inputs, storage):
		_start_rest()
		return
	for item_id in inputs.keys():
		_take_input(item_id, int(inputs[item_id]), storage)
	var out: Dictionary = recipe.get("output", {})
	var out_item: StringName = out.get("item", &"")
	var out_count: int = int(out.get("count", 1))
	if out_item != &"":
		inventory.add_item(out_item, out_count)
	# Профессия растёт, пока житель за станком (медленнее, чем у игрока; смекалка ускоряет).
	var prof_id: String = String(recipe.get("profession", ""))
	if prof_id != "" and knows_profession(prof_id):
		add_profession_skill(prof_id, 0.5)


## Хватает ли материалов на рецепт: сначала смотрим сумку жителя, потом склад деревни.
func _can_pay_inputs(inputs: Dictionary, storage: InventoryComponent) -> bool:
	for item_id in inputs.keys():
		var need: int = int(inputs[item_id])
		var have: int = inventory.get_count(item_id)
		if storage != null:
			have += storage.get_count(item_id)
		if have < need:
			return false
	return true


## Взять материал на рецепт: сколько есть в сумке — оттуда, остальное — со склада.
func _take_input(item_id: Variant, need: int, storage: InventoryComponent) -> void:
	var from_bag: int = mini(need, inventory.get_count(item_id))
	if from_bag > 0:
		inventory.remove_item(item_id, from_bag)
		need -= from_bag
	if need > 0 and storage != null:
		storage.remove_item(item_id, need)


func _find_station_recipe(station_id: String) -> Dictionary:
	# Что житель может сделать на этой станции:
	#   1) вещь его профессии, на которую хватает материалов, — самую сложную,
	#      что ещё растёт от работы (разрыв навыка не больше 25), иначе просто сложную;
	#   2) общий рецепт эпохи без требований (например, уголь в очаге);
	#   3) любой подходящий рецепт с материалами.
	# Профессиям жителя учит только игрок: чужие рецепты ему недоступны.
	var storage: InventoryComponent = _get_depot_storage(_find_depot())
	var best_growing: Dictionary = {}
	var best_growing_skill: int = -1
	var best_any_prof: Dictionary = {}
	var best_any_skill: int = -1
	var general: Dictionary = {}
	var fallback: Dictionary = {}
	for r in RecipeDB.get_all():
		if String(r.get("station", "hand")) != station_id:
			continue
		if not EpochManager.is_epoch_reached(String(r.get("era", "stone_age"))):
			continue
		if not (r.get("requires_tool", {}) as Dictionary).is_empty():
			continue
		if not can_make_recipe(r):
			continue
		if not _can_pay_inputs(r.get("inputs", {}) as Dictionary, storage):
			continue
		var prof_id: String = String(r.get("profession", ""))
		if prof_id != "" and knows_profession(prof_id):
			var need: int = int(r.get("prof_skill", 0))
			if need > best_any_skill:
				best_any_skill = need
				best_any_prof = r
			if get_profession_skill(prof_id) - need <= 25 and need > best_growing_skill:
				best_growing_skill = need
				best_growing = r
		if general.is_empty() and (r.get("requires_skills", {}) as Dictionary).is_empty() and String(r.get("era", "stone_age")) == "stone_age":
			general = r
		if fallback.is_empty():
			fallback = r
	if not best_growing.is_empty():
		return best_growing
	if not best_any_prof.is_empty():
		return best_any_prof
	if not general.is_empty():
		return general
	return fallback


func _check_inventory_after_gain() -> void:
	if inventory == null:
		return
	if inventory.get_total_count() >= carry_threshold:
		var depot: Node3D = _find_depot()
		if depot != null:
			_depot_target = depot
			_enter_state(State.CARRY)
			_state_timer = 45.0
		else:
			# Склада нет — житель закончил работу и идёт отдыхать.
			_start_rest()


# ---------------------------------------------------------------- Переноска на склад (CARRY)

func _act_carry(delta: float) -> void:
	if _depot_target == null or not is_instance_valid(_depot_target):
		_depot_target = _find_depot()
		if _depot_target == null:
			_enter_state(State.IDLE)
			return
	var p: Vector3 = _depot_target.global_position
	if _flat_distance(p) > 3.0:
		_move_to(p, delta)
		return
	_stop(delta)
	_face_point(p, delta)
	var storage: InventoryComponent = _get_depot_storage(_depot_target)
	var delivered: int = 0
	if storage != null:
		delivered = _deposit_all(storage)
	if delivered > 0:
		Events.notice.emit("%s относит на склад" % display_name)
	_state_timer = 0.0
	_enter_state(State.REST)
	_state_timer = randf_range(rest_min_time, rest_max_time)


## Кладёт на склад сырьё, материалы и еду из сумки (готовые вещи, одежду и оружие оставляет себе).
## Возвращает, сколько сдал.
func _deposit_all(storage: InventoryComponent) -> int:
	if inventory == null or storage == null:
		return 0
	var total: int = 0
	var village: Node3D = _find_village()
	var all: Dictionary = inventory.get_all()
	for id in all.keys():
		var item_id: StringName = id
		if ItemDB.is_tool(item_id):
			continue
		if ItemDB.is_weapon(item_id) or ItemDB.is_equipment(item_id):
			continue
		# Дома не носят на склад: иначе житель утащил бы проект дома или чужой станок.
		if item_id == &"house_plot" or ItemDB.is_placeable(item_id):
			continue
		var count: int = int(all[id])
		if count <= 0:
			continue
		var before: int = storage.get_count(item_id)
		storage.add_item(item_id, count)
		var added: int = storage.get_count(item_id) - before
		if added > 0:
			inventory.remove_item(item_id, added)
			total += added
			Events.village_resource_delivered.emit(village, item_id, added)
	return total


# ---------------------------------------------------------------- Бой (FIGHT)

func _act_fight(delta: float) -> void:
	# Поджигатель осады, пока не поджёг хижину, не дерётся — идёт к ней (см. _raid_think).
	if _is_raid_raider() and raid_burner and not _burn_done:
		_act_wander(delta)
		return
	var target: Actor = _fight_target
	if target != null and (not is_instance_valid(target) or (target.has_method("is_alive") and not bool(target.call("is_alive")))):
		target = null
		_fight_target = null
	if target == null:
		if _is_raid_raider():
			target = _find_raid_victim()
		elif faction == "tribe":
			target = _nearest_raid_enemy()
			if target == null:
				target = _nearest_beast_enemy()
		else:
			target = _find_player()
		_fight_target = target
	if target == null:
		if _is_raid_raider() or is_hostile_now():
			var build: Node3D = _find_build_target()
			if build != null:
				var bflat: Vector3 = build.global_position - global_position
				bflat.y = 0.0
				var bdist: float = bflat.length()
				if bdist <= attack_range:
					if bdist > 0.01:
						rotate_visual_toward(bflat, delta)
					_stop(delta)
					_do_attack(build)
					return
				if bdist > 0.01:
					move_horizontal(bflat.normalized(), delta, 1.0)
				return
		# Драться не с кем: налётчик идёт к деревне, житель возвращается к делам.
		if _is_raid_raider():
			var goal: Vector3 = _raid_goal()
			if _flat_distance(goal) > 2.5:
				_move_to(goal, delta)
				return
		_stop(delta)
		return
	var flat: Vector3 = target.global_position - global_position
	flat.y = 0.0
	var dist: float = flat.length()
	if not _is_raid_raider() and target.is_in_group("player") and dist > sight_radius and _agro_timer <= 0.0:
		_stop(delta)
		return
	# В бою с налётчиками (или у налётчика) не теряем цель из-за малого радиуса обзора.
	if (_is_raid_raider() or target.is_in_group("raid_raider")) and dist > 70.0:
		_fight_target = null
		_stop(delta)
		return
	if dist <= attack_range:
		if dist > 0.01:
			rotate_visual_toward(flat, delta)
		_stop(delta)
		_do_attack(target)
		return
	if dist > 0.01:
		move_horizontal(flat.normalized(), delta, 1.0)


func _find_build_target() -> Node3D:
	var best: Node3D = null
	var best_d: float = attack_range + 0.6
	for node in _nodes_cached("build_piece", 0.5):
		if not is_instance_valid(node):
			continue
		var piece: BuildPiece = node as BuildPiece
		if piece == null or not piece.is_alive():
			continue
		var d: float = _flat_distance(piece.global_position)
		if d <= best_d:
			best_d = d
			best = piece
	return best


func _do_attack(target: Node) -> void:
	if _attack_timer > 0.0 or target == null:
		return
	_attack_timer = attack_interval
	play_attack_anim()
	if target is Actor:
		var actor: Actor = target as Actor
		if actor.needs != null:
			var dealt: float = damage
			if actor.has_method("take_hit"):
				dealt = float(actor.call("take_hit", damage))
			else:
				actor.needs.damage(damage)
			if actor.is_in_group("player"):
				Events.action_failed.emit("%s бьёт вас на %d" % [display_name, int(round(dealt))])
			if actor.has_method("flash_damage"):
				actor.call("flash_damage")
			if actor.has_method("push_from"):
				actor.call("push_from", global_position, 2.0)
		add_xp(&"combat", 1.0)
	elif target.has_method("take_damage"):
		target.call("take_damage", damage, self)


# ---------------------------------------------------------------- Окно диалога закрыли принудительно

func force_end_dialog_panel() -> void:
	var panel: Node = get_tree().get_first_node_in_group("dialog_panel")
	if panel != null and panel.has_method("close_for") and panel.has_method("is_open_for"):
		if bool(panel.call("is_open_for", self)):
			panel.call("close_for", self)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var data: Dictionary = super.get_save_data()
	data["npc_id"] = String(npc_id)
	data["display_name"] = display_name
	data["home_override"] = [home_position.x, home_position.y, home_position.z]
	data["faction"] = faction
	data["race_id"] = race_id
	data["village_id"] = village_id
	data["home_id"] = home_id
	data["role"] = role
	data["job"] = job
	data["period"] = _last_period
	data["trader"] = trader
	data["trader_coins"] = trader_coins
	data["attitude"] = attitude
	data["state"] = state
	data["alive"] = _alive
	data["age"] = age
	data["strength"] = strength
	data["dexterity"] = dexterity
	data["wit"] = wit
	data["professions"] = known_professions.duplicate(true)
	data["raid_burner"] = raid_burner
	data["fears_fire"] = fears_fire
	data["taught_fire"] = taught_fire
	data["wanderer"] = is_in_group("wanderer")
	data["resident"] = is_in_group("village_resident")
	data["home"] = [_home.x, _home.y, _home.z]
	if inventory != null:
		data["inventory"] = inventory.get_save_data()
	if skills != null:
		data["skills"] = skills.get_save_data()
	if needs != null:
		data["needs"] = needs.get_save_data()
	return data


func load_save_data(data: Dictionary) -> void:
	super.load_save_data(data)
	attitude = clampi(int(data.get("attitude", attitude)), ATTITUDE_MIN, ATTITUDE_MAX)
	if data.has("display_name") and String(data["display_name"]) != "":
		display_name = String(data["display_name"])
	if data.has("race_id"):
		race_id = String(data["race_id"])
	if data.has("village_id"):
		village_id = String(data["village_id"])
	home_id = String(data.get("home_id", ""))
	_home_id_resolved = home_id != ""
	role = String(data.get("role", ""))
	if role == "":
		role = String(NpcDB.get_npc(npc_id).get("role", ""))
	_last_period = String(data.get("period", ""))
	_last_applied_period = ""
	if data.has("age"):
		age = clampi(int(data["age"]), 16, 80)
	if data.has("strength"):
		strength = clampi(int(data["strength"]), 1, 10)
	if data.has("dexterity"):
		dexterity = clampi(int(data["dexterity"]), 1, 10)
	if data.has("wit"):
		wit = clampi(int(data["wit"]), 1, 10)
	if data.has("professions") and typeof(data["professions"]) == TYPE_DICTIONARY:
		known_professions.clear()
		for key in (data["professions"] as Dictionary).keys():
			var pid: String = String(key)
			if ProfessionDB == null or ProfessionDB.has_profession_data(pid):
				known_professions[pid] = clampi(int((data["professions"] as Dictionary)[key]), 1, 300)
	if data.has("raid_burner"):
		raid_burner = bool(data["raid_burner"])
	if data.has("faction") and String(data["faction"]) != "":
		var old_faction: String = faction
		faction = String(data["faction"])
		if old_faction != faction:
			remove_from_group("npc_" + old_faction)
			add_to_group("npc_" + faction)
	if data.has("job") and String(data["job"]) != "":
		job = String(data["job"])
	if data.has("fears_fire"):
		fears_fire = bool(data["fears_fire"])
	if data.has("taught_fire"):
		taught_fire = bool(data["taught_fire"])
	if data.has("wanderer"):
		if bool(data["wanderer"]):
			add_to_group("wanderer")
		else:
			remove_from_group("wanderer")
	if data.has("resident"):
		if bool(data["resident"]):
			add_to_group("village_resident")
		else:
			remove_from_group("village_resident")
	if data.has("trader"):
		trader = bool(data["trader"])
	if data.has("trader_coins"):
		trader_coins = int(data["trader_coins"])
	if data.has("home") and typeof(data["home"]) == TYPE_ARRAY:
		var h: Array = data["home"]
		if h.size() >= 3:
			_home = Vector3(float(h[0]), float(h[1]), float(h[2]))
	else:
		_home = global_position
	if data.has("home_override") and typeof(data["home_override"]) == TYPE_ARRAY:
		var ho: Array = data["home_override"]
		if ho.size() >= 3:
			var hp: Vector3 = Vector3(float(ho[0]), float(ho[1]), float(ho[2]))
			if is_finite(hp.x) and is_finite(hp.z):
				home_position = hp
	if data.has("inventory") and inventory != null and typeof(data["inventory"]) == TYPE_DICTIONARY:
		inventory.load_save_data(data["inventory"])
	if data.has("skills") and skills != null and typeof(data["skills"]) == TYPE_DICTIONARY:
		skills.load_save_data(data["skills"])
	if data.has("needs") and needs != null and typeof(data["needs"]) == TYPE_DICTIONARY:
		needs.load_save_data(data["needs"])
	_enter_state(int(data.get("state", State.IDLE)))
	if state == State.FIGHT or state == State.DIALOG or state == State.CARRY or state == State.WORK:
		# После загрузки не начинаем посреди дела — житель спокойно решит сам.
		_enter_state(State.IDLE)
		_state_timer = 0.0
	velocity = Vector3.ZERO
	refresh_health_bar()
