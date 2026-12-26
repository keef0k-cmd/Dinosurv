# Состояние

Этап: **0s** — шалаш из палочек и лиан в каменном веке (26.12.2026). Укрытие: тепло рядом + ночной сон (без дров).
Новые файлы: `modules/building/shelter.gd` (`class_name Shelter extends Interactable`, группа `shelter`,
`@export heat_radius = 4.0`, `get_heat_radius()`, `can_sleep_here()`, `get_interaction_prompt()`, `_on_interact()` только
для игрока, `_sleep_until_morning()` как у костра: heal, голод −12, жажда −15, тепло = max, `survival` +6 XP,
`Events.player_slept`, notice) и `modules/building/shelter.tscn` (StaticBody3D + скрипт). Визуал кодом в `_build_visual()`:
конёк, 6 наклонных жердей, 2 ската «травы», коньковая трава, подстилка (11 мешей), 2 коллизии-бокса скатов.
Данные: предмет `"shelter"` (`placeable`, «Шалаш», цена 10, `place_scene` → `shelter.tscn`) в `data/items/items_data.gd`;
рецепт `"shelter"` (`stone_age`, группа «Постройки и станции», `station: "hand"`, `sticks 8 / vine 4 / herb 3`,
`xp: survival 10 / building 3`, `work_steps 5`, `difficulty 1.0`) в `data/recipes/recipes_data.gd`.
Тепло: `needs_component.gd` — `_is_near_lit_campfire()` переименована в `_is_near_heat_source()`, к группе `campfire`
(радиус 6.0) добавлен цикл по группе `shelter` (радиус `get_heat_radius()`, по умолчанию 4.0).
Днём ПКМ по шалашу → `Events.action_failed("Ещё рано спать")`; ночью (21:00–5:00) — сон до 7:00.
Проверка: headless ERR 0 байт; `_check_tmp` 56/56 (предмет, рецепт, крафт 8/4/3 → 1 шалаш, сцена и группы, 2 коллизии,
11 мешей, тепло 2 м / 4 м растёт, 4.2 м падает, день 10:00 — «Ещё рано спать» и время не сдвинулось, ночь 22:00 —
`player_slept`, 07:00, health 100, тепло max, голод −12, жажда −15, не-игрок не спит, сохранение в `dynamic_nodes` слота 9,
после удаления шалаша тепло пропадает).
Не проверено в F5: как выглядит шалаш в игре, тепло и сон у настоящего игрока, звук 0r на слух.
Известное: при `get_tree().quit()` сразу после крафта в тесте звук `craft.ogg` из пула `Audio` давал на выходе
`Leaked instance` / `Resource still in use`; `Audio._exit_tree` глушит плееры, в тесте ждём окончания звуков.

**Лицензия (0r):** `campfire/campfire_loop.ogg` — файл пользователя «Meadow Thoughts.ogg» (теги `TITLE=Piranha ARTIST=Jacob 2009`),
источник не подтверждён — временная заглушка, перед публикацией заменить на CC0-запись костра (см. `assets/audio/SOURCES.txt`).
Открытые вопросы: подтвердить `RPG Audio` = Kenney RPG Audio (CC0).

Переключатели: `PEACEFUL_TESTING=true` (`autoload/game_rules.gd`); `huts_enabled=false` (`modules/village/village.gd`); `house_plot` скрыт (`data/recipes/recipes_data.gd`); `TRAINING_ENABLED=false` (`modules/ui/dialog_panel.gd`); все 8 ремёсел сразу (`_learn_all_crafts()` в `autoload/profession_db.gd`).
Счётчики: предметов 123, рецептов 111 видимых (+1 скрытый `house_plot`), заданий 24, навыков 9, профессий 14, зверей 9, видов НПС 10.
Следующий шаг: **0t — охота с луком**.
Звук — очередь файлов: `eat`, `drink`, `tool_break`, `chop_tree`, `quest_accept`, `quest_done`, `level_up`, `npc_talk`
(ключи уже поддержаны кодом, файлов нет — молчат). Музыка (`assets/audio/music`) — позже.
Очередь: 0t — охота с луком; 0u — торговля между деревнями; 0v — темы UI Night/Mint.
Отложено до слова пользователя: доработка осады (логика), налёт/осада/звук налёта и осады, возврат переключателей.
Документы: STATE (этот файл) — «сейчас и дальше»; `docs/HISTORY.md` — история и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q.
