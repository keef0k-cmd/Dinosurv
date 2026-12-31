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
const MUSIC_DIR: String = "res://assets/audio/music/"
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

const MUSIC_FADE_TIME: float = 2.0
const MUSIC_DB: float = -14.0
const AMBIENT_KEYS: Array[String] = ["amb_wind", "amb_birds", "amb_night", "amb_rain"]
const AMBIENT_DB: float = -18.0
const AMBIENT_FADE_SPEED: float = 40.0

var _music_a: AudioStreamPlayer = null
var _music_b: AudioStreamPlayer = null
var _music_active: AudioStreamPlayer = null
var _music_key: String = ""
var _amb: Dictionary = {}
var _amb_active: String = ""
var _atm_amb: StringName = &""
var _atm_mus: StringName = &""
var _atm_t: float = 0.0
var _fades: Dictionary = {}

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
	_setup_music()
	_setup_ambient()
	refresh_atmosphere()
	Events.recipe_crafted.connect(_on_recipe_crafted)
	Events.building_placed.connect(_on_building_placed)
	Events.resource_gathered.connect(_on_resource_gathered)
	Events.campfire_lit.connect(_on_campfire_lit)
	Events.trade_completed.connect(_on_trade_completed)
	Events.tool_broken.connect(_on_tool_broken)
	Events.quest_completed.connect(_on_quest_completed)
	Events.quest_accepted.connect(_on_quest_accepted)
	Events.skill_level_changed.connect(_on_skill_level_changed)
	Events.npc_talked.connect(_on_npc_talked)
	Events.night_began.connect(_on_phase_changed)
	Events.day_began.connect(_on_phase_changed)


func release_all() -> void:
	_cache.clear()


func _exit_tree() -> void:
	release_all()
	for player in _players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	_players.clear()
	for mp in [_music_a, _music_b]:
		if mp != null and is_instance_valid(mp):
			mp.stop()
			mp.stream = null
	for k in _amb.keys():
		var ap: AudioStreamPlayer = _amb[k]
		if ap != null and is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_amb.clear()
	_fades.clear()
	_music_a = null
	_music_b = null
	_music_active = null
	OS.delay_msec(100)


# ---------------------------------------------------------------- Воспроизведение

## Проиграть звук по ключу (случайная вариация). Нет файла — тихо, вернёт false.
func play(key: StringName, volume_db: float = 0.0, pitch_variation: float = 0.06) -> bool:
	var list: Array = _variants(key)
	if list.is_empty():
		return false
	var player: AudioStreamPlayer = _take_player()
	if player == null:
		return false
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
		var w: AudioStreamWAV = stream as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if w.loop_end <= 0 and w.format == AudioStreamWAV.FORMAT_16_BITS:
			var bytes_per_frame: int = 4 if w.stereo else 2
			w.loop_end = maxi(1, w.data.size() / bytes_per_frame)
	return stream


## Звук добычи под конкретный ресурс.
func resource_sound(resource_id: StringName) -> StringName:
	return RESOURCE_SOUNDS.get(resource_id, RESOURCE_DEFAULT_SOUND)


func _take_player() -> AudioStreamPlayer:
	if _players.is_empty():
		return null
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
	for ext in EXTENSIONS:
		var mpath: String = MUSIC_DIR + base + ext
		if ResourceLoader.exists(mpath):
			var mstream: AudioStream = load(mpath) as AudioStream
			if mstream != null:
				return mstream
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


# ---------------------------------------------------------------- Музыка и эмбиент

func _setup_music() -> void:
	_music_a = AudioStreamPlayer.new()
	_music_a.name = "MusicA"
	_music_a.bus = &"Music"
	_music_a.volume_db = -80.0
	add_child(_music_a)
	_music_b = AudioStreamPlayer.new()
	_music_b.name = "MusicB"
	_music_b.bus = &"Music"
	_music_b.volume_db = -80.0
	add_child(_music_b)


func _setup_ambient() -> void:
	for k in AMBIENT_KEYS:
		var st: AudioStream = get_stream(StringName(k), true)
		if st == null:
			continue
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.name = "Amb_%s" % k
		p.bus = &"SFX"
		p.volume_db = -80.0
		p.stream = st
		add_child(p)
		_amb[k] = p


func _fade_out_player(p: AudioStreamPlayer, fade_time: float) -> void:
	if p == null or not is_instance_valid(p):
		return
	var ft: float = maxf(fade_time, 0.05)
	_fades[p] = {"target": -80.0, "speed": 72.0 / ft}


## Включить музыку по ключу с кроссфейдом. Нет файла — тишина, вернёт false.
func play_music(key: StringName, fade_time: float = MUSIC_FADE_TIME) -> bool:
	var k: String = str(key)
	if _music_key == k and _music_active != null and is_instance_valid(_music_active) and _music_active.playing:
		return true
	var ft: float = maxf(fade_time, 0.05)
	var st: AudioStream = get_stream(key, true)
	if st == null:
		_music_key = k
		_fade_out_player(_music_active, ft)
		_music_active = null
		return false
	var p: AudioStreamPlayer = _music_b if _music_active == _music_a else _music_a
	if _music_active != null and is_instance_valid(_music_active) and _music_active != p:
		_fade_out_player(_music_active, ft)
	p.stream = st
	p.volume_db = -80.0
	p.play()
	_fades[p] = {"target": MUSIC_DB, "speed": 72.0 / ft}
	_music_active = p
	_music_key = k
	return true


## Плавно выключить музыку.
func stop_music(fade_time: float = MUSIC_FADE_TIME) -> void:
	_fade_out_player(_music_active, fade_time)
	_music_active = null
	_music_key = ""


## Эмбиент-петля по ключу (amb_wind/amb_birds/amb_night/amb_rain). Нет файла — тишина, false.
func set_ambient(key: StringName, volume_db: float = AMBIENT_DB) -> bool:
	var k: String = str(key)
	if _amb_active == k and _amb.has(k):
		return true
	for old in _amb.keys():
		if old == k:
			continue
		var op: AudioStreamPlayer = _amb[old]
		if op != null and is_instance_valid(op):
			_fades[op] = {"target": -80.0, "speed": AMBIENT_FADE_SPEED}
	if _amb.has(k):
		var p: AudioStreamPlayer = _amb[k]
		if not _fades.has(p):
			p.volume_db = -80.0
		p.play()
		_fades[p] = {"target": volume_db, "speed": AMBIENT_FADE_SPEED}
		_amb_active = k
		return true
	_amb_active = ""
	return false


## Плавно выключить весь эмбиент.
func stop_ambient() -> void:
	for k in _amb.keys():
		var p: AudioStreamPlayer = _amb[k]
		if p != null and is_instance_valid(p):
			_fades[p] = {"target": -80.0, "speed": AMBIENT_FADE_SPEED}
	_amb_active = ""


func has_ambient(key: StringName) -> bool:
	return _amb.has(str(key))


func refresh_atmosphere() -> void:
	var clock: Node = get_node_or_null("/root/WorldClock")
	var weather: Node = get_node_or_null("/root/Weather")
	var night: bool = clock != null and clock.is_night()
	var weather_now: String = "" if weather == null else str(weather.get("current"))
	var raining: bool = weather_now == "rain"
	var windy: bool = weather_now == "wind" or weather_now == "snow" or weather_now == "fog"
	var amb_key: StringName = &""
	if raining and has_ambient(&"amb_rain"):
		amb_key = &"amb_rain"
	elif windy and has_ambient(&"amb_wind"):
		amb_key = &"amb_wind"
	elif night and has_ambient(&"amb_night"):
		amb_key = &"amb_night"
	elif has_ambient(&"amb_birds"):
		amb_key = &"amb_birds"
	elif has_ambient(&"amb_wind"):
		amb_key = &"amb_wind"
	if amb_key != _atm_amb:
		_atm_amb = amb_key
		if amb_key == &"":
			stop_ambient()
		else:
			set_ambient(amb_key)
	var mus_key: StringName = &"music_night" if night else &"music_day"
	if mus_key != _atm_mus:
		_atm_mus = mus_key
		if get_stream(mus_key, true) != null:
			play_music(mus_key)
		else:
			stop_music()


func _on_phase_changed(_day: int) -> void:
	refresh_atmosphere()


func get_active_music_key() -> String:
	return _music_key


func get_active_ambient_key() -> String:
	return _amb_active


func _process(delta: float) -> void:
	_atm_t += delta
	if _atm_t >= 1.0:
		_atm_t = 0.0
		refresh_atmosphere()
	if _fades.is_empty():
		return
	for p in _fades.keys():
		if not is_instance_valid(p):
			_fades.erase(p)
			continue
		var f: Dictionary = _fades[p]
		var tgt: float = float(f.get("target", -80.0))
		var spd: float = float(f.get("speed", 40.0))
		var player: AudioStreamPlayer = p
		player.volume_db = move_toward(player.volume_db, tgt, spd * delta)
		if is_equal_approx(player.volume_db, tgt):
			_fades.erase(p)
			if tgt <= -79.0:
				player.stop()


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


func _on_quest_accepted(_quest_id: String) -> void:
	play(&"quest_accept", -2.0)


func _on_skill_level_changed(_skill_id: StringName, _level: int) -> void:
	play(&"level_up", -2.0)


func _on_npc_talked(_npc: Node, _player: Node) -> void:
	play(&"npc_talk", -6.0, 0.08)
