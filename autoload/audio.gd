extends Node
## Audio — звук игры (автозагрузка).
##
## Имя файла = ключ звука. Файлы лежат в assets/audio/sfx (.ogg или .wav),
## вариации — ключ_1.ogg, ключ_2.ogg … ; если файла нет, звук молчит, ошибки нет.
## Петля костра — в подкаталоге assets/audio/sfx/campfire.
##
## Громкость: шины SFX и Music идут внутрь Master, поэтому ползунок «Громкость»
## в ESC-меню действует на всё сразу.
##
## Что играет само (подписки на Events):
##   крафт → craft, постройка → build, добыча ресурса игроком → hit_wood / hit_stone / pickup,
##   костёр зажжён → fire_ignite, сделка → coins, инструмент сломался → tool_break,
##   задание сдано → quest_done.
## Удар по жителю/зверю и шаги игрока зовут Audio.play(...) напрямую.

const SFX_DIR: String = "res://assets/audio/sfx/"
const EXTENSIONS: Array[String] = [".ogg", ".wav"]
const MAX_VARIANTS: int = 16
const POOL_SIZE: int = 12
## Ключ петли костра: файл в подкаталоге assets/audio/sfx/campfire.
const CAMPFIRE_KEY: StringName = &"campfire_loop"
const CAMPFIRE_SUBDIR: String = "campfire/"

## Какой звук у добычи: по ресурсу. Остальное берёт RESOURCE_DEFAULT_SOUND.
const RESOURCE_SOUNDS: Dictionary = {
	&"wood": &"hit_wood",
	&"stone": &"hit_stone",
	&"small_stone": &"hit_stone",
	&"iron_ore": &"hit_stone",
	&"copper_ore": &"hit_stone",
	&"clay": &"hit_stone",
	&"flint": &"hit_stone",
}
const RESOURCE_DEFAULT_SOUND: StringName = &"pickup"

## Последний ключ, который удалось проиграть (для автотеста).
var last_key: StringName = &""

var _cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
static var _subdirs: PackedStringArray = PackedStringArray()
static var _subdirs_ready: bool = false


func _ready() -> void:
	_ensure_bus(&"Music")
	_ensure_bus(&"SFX")
	for i in range(POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "Sfx%d" % i
		player.bus = &"SFX"
		add_child(player)
		_players.append(player)
	Events.recipe_crafted.connect(_on_recipe_crafted)
	Events.building_placed.connect(_on_building_placed)
	Events.resource_gathered.connect(_on_resource_gathered)
	Events.campfire_lit.connect(_on_campfire_lit)
	Events.trade_completed.connect(_on_trade_completed)
	Events.tool_broken.connect(_on_tool_broken)
	Events.quest_completed.connect(_on_quest_completed)


## Чистка при выходе: без неё Godot ругается на ресурсы, оставшиеся в памяти.
func _exit_tree() -> void:
	for player in _players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	_players.clear()
	_cache.clear()


# ---------------------------------------------------------------- Воспроизведение

## Проиграть звук по ключу (случайная вариация). Нет файла — тихо, вернёт false.
func play(key: StringName, volume_db: float = 0.0, pitch_variation: float = 0.06) -> bool:
	var list: Array = _variants(key)
	if list.is_empty():
		return false
	var player: AudioStreamPlayer = _take_player()
	player.stream = list[randi() % list.size()]
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()
	last_key = key
	return true


## Клик интерфейса: его вешает UiTheme на кнопки. Тише остальных эффектов.
func play_click() -> void:
	play(&"ui_click", -9.0, 0.05)


## Есть ли у ключа хотя бы один файл.
func has_sound(key: StringName) -> bool:
	return not _variants(key).is_empty()


## Сколько вариаций нашлось (базовый файл и ключ_1…).
func variant_count(key: StringName) -> int:
	return _variants(key).size()


## Поток по ключу (для AudioStreamPlayer3D костра). looped — зациклить.
## Возвращает null, если файла нет.
func get_stream(key: StringName, looped: bool = false) -> AudioStream:
	var list: Array = _variants(key)
	if list.is_empty():
		return null
	var stream: AudioStream = list[0]
	if not looped:
		return stream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


## Звук добычи под конкретный ресурс.
func resource_sound(resource_id: StringName) -> StringName:
	return RESOURCE_SOUNDS.get(resource_id, RESOURCE_DEFAULT_SOUND)


func _take_player() -> AudioStreamPlayer:
	for i in range(_players.size()):
		var idx: int = (_next_player + i) % _players.size()
		if not _players[idx].playing:
			_next_player = (idx + 1) % _players.size()
			return _players[idx]
	var cur: int = _next_player
	_next_player = (_next_player + 1) % _players.size()
	return _players[cur]


func _variants(key: StringName) -> Array:
	if _cache.has(key):
		return _cache[key]
	var found: Array = []
	var base: AudioStream = _load_key(String(key))
	if base != null:
		found.append(base)
	for i in range(1, MAX_VARIANTS + 1):
		var stream: AudioStream = _load_key("%s_%d" % [String(key), i])
		if stream != null:
			found.append(stream)
	_cache[key] = found
	return found


## Ищет файл в корне sfx, в подкаталоге костра и в подпапках sfx (1 уровень).
func _load_key(base: String) -> AudioStream:
	for ext in EXTENSIONS:
		var path: String = SFX_DIR + base + ext
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path) as AudioStream
			if stream != null:
				return stream
	for ext in EXTENSIONS:
		var path: String = SFX_DIR + CAMPFIRE_SUBDIR + base + ext
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path) as AudioStream
			if stream != null:
				return stream
	var dir: DirAccess = null
	if not _subdirs_ready:
		dir = DirAccess.open(SFX_DIR)
		if dir == null:
			return null
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if dir.current_is_dir() and not entry.begins_with("."):
				_subdirs.append(entry)
			entry = dir.get_next()
		dir.list_dir_end()
		_subdirs_ready = true
	for sub in _subdirs:
		for ext in EXTENSIONS:
			var sub_path: String = SFX_DIR + sub + "/" + base + ext
			if ResourceLoader.exists(sub_path):
				var stream: AudioStream = load(sub_path) as AudioStream
				if stream != null:
					return stream
	return null


# ---------------------------------------------------------------- Шины

func _ensure_bus(bus_name: StringName) -> int:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		return idx
	AudioServer.add_bus()
	idx = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, String(bus_name))
	AudioServer.set_bus_send(idx, &"Master")
	return idx


# ---------------------------------------------------------------- Подписки

func _on_recipe_crafted(_recipe_id: StringName, _count: int) -> void:
	play(&"craft", -2.0)


func _on_building_placed(_building: Node) -> void:
	play(&"build", -2.0, 0.05)


func _on_resource_gathered(resource_id: StringName, _amount: int, source: Node = null) -> void:
	if source != null and not source.is_in_group("player"):
		return
	play(resource_sound(resource_id), -5.0, 0.08)


func _on_campfire_lit(_campfire: Node) -> void:
	play(&"fire_ignite", -3.0)


func _on_trade_completed(_npc: Node, _item_id: StringName, _count: int, _bought: bool) -> void:
	play(&"coins", -4.0, 0.08)


func _on_tool_broken(_item_id: StringName) -> void:
	play(&"tool_break", -2.0)


func _on_quest_completed(_quest_id: String) -> void:
	play(&"quest_done", -2.0)
