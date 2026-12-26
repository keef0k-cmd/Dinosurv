# Состояние

Этап: **0t** — охота с луком: `crude_bow` / `hunting_bow` / `arrow`, снаряд-стрела (27.12.2026).
Новые файлы: `modules/projectiles/arrow.gd` (`extends Node3D`, без `class_name`, 66 строк). Поля `shooter: Node3D`,
`direction`, `damage`, `speed 24.0`, `lifetime 1.6`. `_ready()` рисует древко (цилиндр r 0.011 h 0.5) и наконечник
(конус-цилиндр r 0.022→0.0005 h 0.08 в z −0.29), оба матовые (`SurfaceTextures.make_matte`), `visual.basis =
Basis.looking_at(direction)`. `_physics_process`: нет `shooter`/направления → `queue_free()`; `_age > lifetime` →
`queue_free()`; ручной рейкаст `from → from + dir * speed * delta`, `exclude = [shooter.get_rid()]`,
`collide_with_areas = false`; попадание считается только при `_age > 0.08`; у цели есть `take_damage` →
`take_damage(damage, shooter)` + `Audio.play(&"arrow_hit")` + `queue_free()` (иначе стрела летит дальше).

Данные (`data/items/items_data.gd`): `crude_bow` («Грубый лук», `tool`/`weapon_class`/`weapon_kind` `bow`, урон 9.0,
тир 1, прочность 60, цена 18), `hunting_bow` (урон 13.0, тир 2, прочность 110, цена 40), `arrow` (`resource`,
`stack 50`, цена 2). Рецепты (`data/recipes/recipes_data.gd`, обе группы «Оружие», стрела — «Стрелы», `station "hand"`):
`crude_bow` — `sticks 5 / vine 3 / fat 1`, `work_steps 4`, `difficulty 1.0`, xp survival 8 / combat 2;
`hunting_bow` — `sticks 6 / rope 2 / hide 2 / bone 2`, `work_steps 6`, `difficulty 1.4`, xp survival 14 / combat 4;
`arrow` — `output.count 6`, `sticks 2 / small_stone 2 / fat 1`, `work_steps 2`, `difficulty 0.6`, xp survival 3.

Код: `autoload/item_db.gd` — `get_weapon_class()` (нет `weapon_class` → берётся `tool_class`); `core/scripts/weapon_visual.gd` —
`"bow"` в `match kind` и `_build_bow()` (рукоять-цилиндр, 4 бокса дуги, тетива = 6 мешей); `modules/player/player.gd` —
exports `bow_speed 24.0` / `bow_lifetime 1.6` / `bow_interval 0.9`, `ARROW_SCRIPT`, `_bow_cd` (тикает в `_physics_process`,
обнуляется в UI-режиме); в ветке ЛКМ: `ItemDB.get_weapon_class(get_selected_item_id()) == &"bow"` → `_shoot_bow()`, иначе
прежний `_attack()` при `_attack_cooldown <= 0`. `_shoot_bow()`: кулдаун/`inventory` → return; выбран не лук → return;
стрел нет → `Events.action_failed("Нет стрел")` без кулдауна и износа; иначе `_bow_cd = bow_interval`, `remove_item(arrow, 1)`,
`use_tool(&"bow", 1, 1)` (изнашивается лук лучшего тира), урон = урон лука + `strength * 0.4`, ×`kill_xp_bonus`, крит ×1.8;
направление `_camera_rig.get_view_direction()`, старт `get_eye_position() + dir * 0.6`, fallback −Z от игрока; родитель —
`current_scene`; `global_position` ставится ПОСЛЕ `add_child` (до него Godot игнорировал и ругался `!is_inside_tree()`);
в конце `_play_attack_anim()` + `Audio.play(&"bow_shot")`.

Проверка: `--headless --import` и `--quit-after 300` без ошибок (126 предметов, 114 рецептов, 24 задания, 6950 объектов);
временный `_check_tmp` (удалён) 8/8: ItemDB (классы/урон/тиры/прочность/цены/стек/тип), 3 рецепта целиком,
`WeaponVisual.build` для лука 6 мешей, выстрел (HP оленя 40 → 31, стрел 5 → 4, прочность 60 → 59, стрелы в дереве нет),
без стрел (событие «Нет стрел», кулдаун 0, прочность цела), ломающийся лук (последняя единица → слот исчез,
`Events.tool_broken(&"crude_bow")`, стрела потрачена), регресс ближнего боя (`bone_knife`: HP −12, прочность −1, стрелы нет),
пул `Audio` в простое на выходе.
Не проверено в F5: лук в руке и полёт стрелы на глаз, звук `bow_shot`/`arrow_hit` (файлов в `assets/audio/sfx` нет — молча);
из более раннего — вид шалаша, тепло и сон, звук 0r на слух.
Известное: `use_tool(&"bow", …)` изнашивает лук лучшего тира, а не обязательно выбранный (так и задумано в 0t).

**Лицензия (0r):** `campfire/campfire_loop.ogg` — файл пользователя «Meadow Thoughts.ogg» (теги `TITLE=Piranha ARTIST=Jacob 2009`),
источник не подтверждён — временная заглушка, перед публикацией заменить на CC0-запись костра (см. `assets/audio/SOURCES.txt`).
Открытые вопросы: подтвердить `RPG Audio` = Kenney RPG Audio (CC0).

Переключатели: `PEACEFUL_TESTING=true` (`autoload/game_rules.gd`); `huts_enabled=false` (`modules/village/village.gd`); `house_plot` скрыт (`data/recipes/recipes_data.gd`); `TRAINING_ENABLED=false` (`modules/ui/dialog_panel.gd`); все 8 ремёсел сразу (`_learn_all_crafts()` в `autoload/profession_db.gd`).
Счётчики: предметов 126, рецептов 114 видимых (+1 скрытый `house_plot`), заданий 24, навыков 9, профессий 14, зверей 9, видов НПС 10.
Следующий шаг: **0u — расы НПС и чужие деревни** (документ согласован: 4 расы, 3 деревни, замедленное развитие, экономика торговли).
Очередь: 0u — расы НПС + чужие деревни; 0v — торговля между деревнями; 0w — темы UI Night/Mint.
Звук — очередь файлов: `bow_shot`, `arrow_hit`, `eat`, `drink`, `tool_break`, `chop_tree`, `quest_accept`, `quest_done`,
`level_up`, `npc_talk` (ключи уже поддержаны кодом, файлов нет — молчат). Музыка (`assets/audio/music`) — позже.
Отложено до слова пользователя: доработка осады (логика), налёт/осада/звук налёта и осады, возврат переключателей.
Документы: STATE (этот файл) — «сейчас и дальше»; `docs/HISTORY.md` — история и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q.
