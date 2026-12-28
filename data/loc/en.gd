extends RefCounted
## ФАЙЛ СТРОК ИНТЕРФЕЙСА (английский).
## Ключи — строки вида "раздел.имя"; набор ключей совпадает с `data/loc/ru.gd`.
## Значение — только строка, без форматирования (%s/%d не использовать).
## Читать через Loc.t("ui.pause", "Pause") из `data/loc/loc.gd`.

const STRINGS := {
	# --- Общие кнопки ---
	"ui.pause": "Pause",
	"ui.resume": "Resume",
	"ui.save": "Save",
	"ui.load": "Load",
	"ui.settings": "Settings",
	"ui.quit": "Quit Game",
	"ui.exit_world": "Leave World",
	"ui.back": "Back",

	# --- Экран создания мира ---
	"menu.title": "ORIGIN",
	"menu.subtitle": "World Creation",
	"menu.new_world": "New World",
	"menu.continue": "Continue",
	"menu.settings": "Settings",
	"menu.quit": "Exit",
	"menu.world_name": "Name",
	"menu.world_type": "World Type",
	"menu.seed": "Seed",
	"menu.random": "Random",

	# --- Меню паузы ---
	"pause.screen": "Screen",
	"pause.audio": "Audio",
	"pause.controls": "Controls",
	"pause.fullscreen": "Fullscreen",
	"pause.vsync": "Vertical Sync",
	"pause.fps_limit": "FPS Limit",
	"pause.fps_none": "Unlimited",
	"pause.volume_master": "Volume: Master",
	"pause.volume_music": "Volume: Music",
	"pause.volume_sfx": "Volume: SFX",
	"pause.theme": "Interface Theme",
	"pause.fov": "Field of View",
	"pause.sensitivity": "Mouse Sensitivity",
	"pause.invert_y": "Invert Y Look",
	"pause.load_last": "Load Latest",
	"pause.slot": "Slot",

	# --- Подсказки управления ---
	"hint.controls": "Controls",
	"hint.interact": "RMB — interact",
	"hint.inventory": "Tab — inventory and crafting",
	"hint.build": "B — building",
	"hint.attack": "LMB — attack",
	"hint.run": "Shift — run",
	"hint.pause": "Esc — pause",
	"hint.save": "F6 — save",
	"hint.load": "F9 — load",

	# --- Вступление и эпохи ---
	"guide.intro_1.title": "Welcome to ORIGIN",
	"guide.intro_2.title": "Fire and Campfire",
	"guide.intro_3.title": "Colony and Trade",
	"guide.intro_4.title": "Epochs",
	"guide.new_epoch": "New Epoch",

	# --- Погода ---
	"world.clear": "Clear",
	"world.rain": "Rain",
	"world.snow": "Snow",
	"world.fog": "Fog",
	"world.wind": "Wind",

	# --- Ответы ---
	"common.yes": "Yes",
	"common.no": "No",
	"common.close": "Close",
	"common.cancel": "Cancel",
	"common.ok": "OK",
}
