extends RefCounted
## ФАЙЛ СТРОК ИНТЕРФЕЙСА (русский).
## Ключи — строки вида "раздел.имя"; те же ключи обязаны быть в `data/loc/en.gd`.
## Значение — только строка, без форматирования (%s/%d не использовать).
## Читать через Loc.t("ui.pause", "Пауза") из `data/loc/loc.gd`.

const STRINGS := {
	# --- Общие кнопки ---
	"ui.pause": "Пауза",
	"ui.resume": "Продолжить",
	"ui.save": "Сохранить",
	"ui.load": "Загрузить",
	"ui.settings": "Настройки",
	"ui.quit": "Выйти из игры",
	"ui.exit_world": "Выйти из мира",
	"ui.back": "Назад",

	# --- Экран создания мира ---
	"menu.title": "ORIGIN",
	"menu.subtitle": "Создание мира",
	"menu.new_world": "Новый мир",
	"menu.continue": "Продолжить",
	"menu.settings": "Настройки",
	"menu.quit": "Выход",
	"menu.world_name": "Название",
	"menu.world_type": "Тип мира",
	"menu.seed": "Сид",
	"menu.random": "Случайный",

	# --- Меню паузы ---
	"pause.screen": "Экран",
	"pause.audio": "Звук",
	"pause.controls": "Управление",
	"pause.fullscreen": "Полный экран",
	"pause.vsync": "Вертикальная синхронизация",
	"pause.fps_limit": "Лимит FPS",
	"pause.fps_none": "Без лимита",
	"pause.volume_master": "Громкость: общая",
	"pause.volume_music": "Громкость: музыка",
	"pause.volume_sfx": "Громкость: звуки",
	"pause.theme": "Тема интерфейса",
	"pause.fov": "Угол обзора",
	"pause.sensitivity": "Чувствительность мыши",
	"pause.invert_y": "Инверсия обзора по Y",
	"pause.load_last": "Загрузить последнее",
	"pause.slot": "Слот",

	# --- Подсказки управления ---
	"hint.controls": "Управление",
	"hint.interact": "ПКМ — взаимодействие",
	"hint.inventory": "Tab — инвентарь и крафт",
	"hint.build": "B — строительство",
	"hint.attack": "ЛКМ — удар",
	"hint.run": "Shift — бег",
	"hint.pause": "Esc — пауза",
	"hint.save": "F6 — сохранить",
	"hint.load": "F9 — загрузить",

	# --- Вступление и эпохи ---
	"guide.intro_1.title": "Добро пожаловать в ORIGIN",
	"guide.intro_2.title": "Огонь и костёр",
	"guide.intro_3.title": "Колония и торговля",
	"guide.intro_4.title": "Эпохи",
	"guide.new_epoch": "Новая эпоха",

	# --- Погода ---
	"world.clear": "Ясно",
	"world.rain": "Дождь",
	"world.snow": "Снег",
	"world.fog": "Туман",
	"world.wind": "Ветер",

	# --- Ответы ---
	"common.yes": "Да",
	"common.no": "Нет",
	"common.close": "Закрыть",
	"common.cancel": "Отмена",
	"common.ok": "ОК",
}
