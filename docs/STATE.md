# Состояние

Этап: **0x** — иконки крафтов, компактные окна по вьюпорту, папки звуков и иконок (27.12.2026).

Новые файлы: `assets/audio/sfx/weapons/`, `player/`, `quests/`, `npc/` — по `README.txt` с ожидаемыми именами (`bow_shot`, `arrow_hit`; `eat`, `drink`, `tool_break`, `chop_tree`, `level_up`; `quest_accept`, `quest_done`; `npc_talk`); `assets/ui/icons/README.txt` (PNG 64×64 `<id предмета>.png`). Код: `autoload/audio.gd` — `_load_key` ищет в корне sfx, `campfire/` и подпапках первого уровня (`static var _subdirs`, `_subdirs_ready`, DirAccess один раз), ключи weapons/player/quests/npc звучат автоматически при появлении файлов. `modules/ui/ui_theme.gd` — `ICON_DIR = "res://assets/ui/icons/"`, `ICON_SIZE = 64`, `static var _icons`, `item_icon(item_id)` (PNG, иначе заглушка 64×64 по типу предмета: `_icon_color`/`_icon_type`/`_make_stub_icon` через fill_rect), `item_tooltip(item_id, extra)` (имя + описание + extra). `modules/crafting/crafting_menu.gd`, `modules/ui/inventory_panel.gd` (`_build_recipe_row`) — строка рецепта: иконка результата 48×48 (подсказка «Результат ×N»), иконки ингредиентов 32×32 с «×N» (подсказка «Нужно: N»), кнопка «Создать» 92×34 (84×32) с причиной блокировки в подсказке, при `reason != ""` причина текстом под кнопкой (font 12, `Color(0.62,0.20,0.14)`); прежних текстовых названия/статуса нет, `_format_inputs`/`_form_inputs` удалены. `modules/ui/skills_panel.gd` (`_build_learned_card`) — иконка результата 26×26 (`modulate` `RecipeDB.get_prof_color`) + иконки ингредиентов 18×18 с подсказками + подпись Label (имя · станция · навык N, font 12). Окна: `dialog_panel.gd`, `pause_menu.gd` — вертикальный ScrollContainer между margin и vbox (`_scroll`, SCROLL_MODE_DISABLED, SIZE_EXPAND_FILL); у всех 6 окон (dialog, pause, trade, storage, quest, skills) `_apply_viewport_fit` + сигнал `size_changed`: ширина/высота = min(base, viewport - 48) с нижней границей `maxf(..., 240)`, скроллы trade/storage/quest поджимаются от вьюпорта.

Проверка: `--import` 0 ошибок; `--headless --quit-after 300` 0 ERROR/WARNING, счётчики прежние (6950 объектов, 126 предметов, 114 рецептов, 24 задания, 14 профессий, 9 навыков, 9 зверей, 14 видов НПС, 4 расы, 4 деревни). `_check_tmp` не создавался (правки UI/ассеты).
Не проверено в F5: вид иконок-заглушек, подсказки при наведении, подписи рецептов, окно жителя с прокруткой, ресайз окна; из более раннего — 0w (темы Cozy/Mint/Night), 0v (чужие деревни, окно торговли), лук/стрела 0t, вид шалаша, тепло и сон, звук 0r.

**Лицензия (0r):** `campfire/campfire_loop.ogg` — файл пользователя «Meadow Thoughts.ogg» (теги `TITLE=Piranha ARTIST=Jacob 2009`),
источник не подтверждён — временная заглушка, перед публикацией заменить на CC0-запись костра (см. `assets/audio/SOURCES.txt`).
Открытые вопросы: подтвердить `RPG Audio` = Kenney RPG Audio (CC0).

Переключатели: `PEACEFUL_TESTING=true` (`autoload/game_rules.gd`); `huts_enabled=false` (`modules/village/village.gd`); `house_plot` скрыт (`data/recipes/recipes_data.gd`); `TRAINING_ENABLED=false` (`modules/ui/dialog_panel.gd`); все 8 ремёсел сразу (`_learn_all_crafts()` в `autoload/profession_db.gd`).
Счётчики: предметов 126, рецептов 114 видимых (+1 скрытый `house_plot`), заданий 24, навыков 9, профессий 14, зверей 9, видов НПС 14, чужих деревень 4.
Следующий шаг: не назначен.
Очередь: —.
Звук — очередь файлов (папки `assets/audio/sfx/weapons/`, `player/`, `quests/`, `npc/`, README с именами): `bow_shot`, `arrow_hit`, `tool_break`, `quest_done`, `eat`, `drink`, `chop_tree`, `quest_accept`, `level_up`, `npc_talk` (ключи уже поддержаны кодом, файлов нет — молчат). Иконки: `assets/ui/icons/` — PNG 64×64 `<id предмета>.png` (пока заглушки). Музыка (`assets/audio/music`) — позже.
Отложено до слова пользователя: доработка осады (логика), налёт/осада/звук налёта и осады, возврат переключателей.
Документы: STATE (этот файл) — «сейчас и дальше»; `docs/HISTORY.md` — история и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q.
