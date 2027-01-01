# PROJECT: ORIGIN — история и состояние

**Проект:** `C:\Games\Origin\origin` · **Godot:** 4.7.2.stable (RU) · **Git:** `C:\Program Files\Git\cmd\git.exe` (в PATH нет)
**Актуальное состояние и следующий шаг:** `docs/STATE.md`. Правила для агента — раздел 6 этого файла.
**Документ:** история этапов + механики + правила кода + проверка. Обновлён 31.12.2026 (этап 93).
**Порядок ведения:** `docs/STATE.md` — живой (этап, F5, переключатели, следующий шаг, очередь) и обновляется каждым этапом; этот файл — история (новые разделы сверху), механики и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q (новое туда не пишется).

## Текущие переключатели (влияют на чтение кода)

| Что | Где | Значение | Как вернуть |
|---|---|---|---|
| Мирный режим | `autoload/game_rules.gd` | `PEACEFUL_TESTING = true` | `false` |
| Хижины не строятся | `modules/village/village.gd` | `@export huts_enabled = false` | `true` + снять `"hidden"` у `house_plot` |
| «Проект дома» скрыт | `data/recipes/recipes_data.gd` | `"hidden": true` | убрать поле |
| Обучение у мастеров | `modules/ui/dialog_panel.gd` | `TRAINING_ENABLED = false` | `true` |
| Все 8 ремёсел сразу | `autoload/profession_db.gd` | `_learn_all_crafts()` в `_ready` | убрать вызов, вернуть `MAX_ACTIVE` |
| Чужие деревни выключены (30.12.2026) | `autoload/game_rules.gd` | `VILLAGES_ENABLED = false` | `true` (вернуть по слову; данные 6 деревень сохранены) |

Последний этап — **93** (закрыт 31.12.2026, аудит optimizer №2 + профессия `skinning` + динозавры, не проверено F5; см. раздел 1); до него — **90** (закрыт 31.12.2026, стресс-тесты; исправлен `autoload/colony_manager.gd`, не проверено F5; см. раздел 1); до него — **89** (закрыт 31.12.2026, замеры p99/avg/память, код не менялся, не проверено F5; см. раздел 1); до него — **88** (закрыт 31.12.2026, бюджеты спавна/чанков, не проверено F5; см. раздел 1); до него — **87** (закрыт 31.12.2026, LOD и пулы, не проверено F5; см. раздел 1); до него — **86** (закрыт 31.12.2026, общий аудит optimizer №1, не проверено F5; см. раздел 1); до него — **85** (закрыт 31.12.2026, меню/пауза, не проверено F5; см. раздел 1); до него — **84** (закрыт 31.12.2026, сохранение/загрузка, не проверено F5; см. раздел 1); до него — **83** (закрыт 30.12.2026, настройки игры, не проверено F5; см. раздел 1); до него — **82** (закрыт 30.12.2026, карта и навигация, не проверено F5; см. раздел 1); до него — **81** (закрыт 30.12.2026, HUD/инвентарь, не проверено F5; см. раздел 1); до него — **80** (закрыт 30.12.2026, обучение: `data/guide/guide_data.gd`, одноразовые подсказки, «С чего начать» в F1, не проверено F5; см. раздел 1); до него — **79** (закрыт 30.12.2026, лор мира: описания и вкладка «Лор», не проверено F5; см. раздел 1); до него — **78** (закрыт 30.12.2026, эпохи и прогрессия: аудит, код не менялся, не проверено F5; см. раздел 1); до него — **77** (закрыт 30.12.2026, приручение и спутники, не проверено F5; см. раздел 1); до него — **76** (закрыт 30.12.2026, квесты мира: достижимость 33 квестов, не проверено F5; см. раздел 1); до него — **75** (закрыт 30.12.2026, диалоги и реплики, не проверено F5; см. раздел 1); до него — **74** (закрыт 30.12.2026, концовки: 3 ветки финала, не проверено F5; см. раздел 1); до него — **73** (закрыт 30.12.2026, основной сюжет: 9 глав, не проверено F5; см. раздел 1); до него — **72** (закрыт 30.12.2026, музыка/эмбиент/микшер, не проверено F5; см. раздел 1); до него — **71** (закрыт 30.12.2026, звуки событий и интерфейса, не проверено F5; см. раздел 1); до него — **70** (закрыт 30.12.2026, звуки динозавров и реплик НПС, не проверено F5; см. раздел 1); до него — **69** (закрыт 30.12.2026, сверка шейдеров, не проверено F5; см. раздел 1); до него — **68** (закрыт 30.12.2026, иконки новых предметов, не проверено F5; см. раздел 1); до него — **67** (закрыт 30.12.2026, текстуры и материалы, не проверено F5; см. раздел 1); до него — **66** (закрыт 30.12.2026, модели станций и светильников, не проверено F5; см. раздел 1); до него — **65** (закрыт 30.12.2026, модели пещерных людей и НПС, не проверено F5; см. раздел 1); до него — **64** (закрыт 30.12.2026, модели динозавров, не проверено F5; см. раздел 1); до него — **63** (закрыт 30.12.2026, аудит и замеры, не проверено F5; см. раздел 1); до него — **62** (закрыт 30.12.2026, не проверено F5; см. раздел 1); до него — **61** (закрыт 30.12.2026, не проверено F5; см. раздел 1); до него — **60** (закрыт 30.12.2026, не проверено F5; см. раздел 1); до него — **59** (закрыт 30.12.2026, не проверено F5; см. раздел 1); до него — **58** (закрыт 30.12.2026, не проверено F5; см. раздел 1); до него — **56** (закрыт 30.12.2026, документы; см. раздел 1); до него — **55** (закрыт 30.12.2026, см. раздел 1); до него — **52 и 42.6** (закрыты 30.12.2026, см. раздел 1); до них — **40–51** (30.12.2026, см. `docs/STATE.md`); до них — **7** (настройки, язык, лицензии; 7.1–7.2 сделано, 7.3 не закрыт — см. раздел 1); до него — **6** (погода, небо, звук, см. раздел 1); до него — **5** (печь, костёр, еда, см. раздел 1); до него — **4** (сюжетные эпохи и вступление, см. раздел 1); до него — **3** (сохранение v2 и «Продолжить», см. раздел 1); до него — **8.6** (создание мира, сид и сейв, см. раздел 1); до него — **8.5** (регионы чужих деревень, см. раздел 1); до него — **8.4** (спавн ресурсов по чанкам, см. раздел 1); до него — **8.3** (вода и море, см. раздел 1); до него — **8.2** (чанки рельефа, см. раздел 1); до него — **8.1** (рельеф бесконечного мира, см. раздел 1); до него — **2.5** (запасной ключ `sea`, закрыт проверкой, см. раздел 1); до него — **2.12** (деревни как препятствия для строительства, см. раздел 1); до него — **2.11** (сохранение, загрузка и снос построек, см. раздел 1); до него — **2.10** (валидация установки и красный призрак, см. раздел 1); до него — **2.9** (постройки без фундамента, см. раздел 1); до него — **2.8** (режим строительства и HUD, см. раздел 1); до него — **2.7** (элементы строительства и торцевые сокеты, см. раздел 1).
До них — **2.6** (каркас строительства, см. раздел 1); до него — **2.4** (ровные площадки, см. раздел 1).
До них — **2.3** (биомы рельефа по высоте и влажности: `Terrain.biome_at`/`moisture_at`,
константы `SAND_HEIGHT`/`STONE_HEIGHT`/`SNOW_HEIGHT`/`MOIST_FOREST`/`MOIST_DIRT`, `BIOME_ORDER`, 6 под-мешей `TerrainMesh`
через `biome_tools`, материалы `_biome_material` без бликов, `ground_surface._already_textured` не трогает `TerrainMesh`).
`_check_tmp` 3/3 (удалён); сетка 2 м: sand 51.6%, stone 26 676, snow 12 383, forest 11 752, dirt 10 569, grass 10 328;
`--import` 0/0, `--quit-after 300` 0 ERROR/WARNING, объектов **2203** (992–1017 мс), счётчики прежние. В F5 не проверялось.
До него — **2.2** (ландшафт: привязка объектов к высотам `Terrain.height_at`).
`world_spawner.gd` — `_ground_point` (y = `height_at`, `h <= 0.05` → `Vector3.ZERO` кроме r ≤ 24), `_random_point` до 64 попыток,
циклы с `max_attempts`; высота в `player.gd` (старт, призрак `height_at + 0.06`, установка, `load_save_data`),
`npc.gd`, `creature.gd`, `colony_manager.gd`, `foreign_villages.gd`, `village.gd` (`refresh_ground_heights`,
`can_build_house_at` 5.5/3.5/4.0 в XZ, дедуп по XZ), `foreign_village.gd`, `camera_rig.gd` (`_ground_hit` среди рельефа).
`_check_tmp` 8/8 (удалён). `--import` 0/0, `--quit-after 300` 0 ERROR/WARNING; объектов **2203** (радиус 385 м,
генерация 417–757 мс; прежние 6950 включали узлы неудачных попыток), счётчики прежние. В F5 не проверялось.
До него — **2.1** (рельеф: новый `modules/world/terrain.gd` — `class_name Terrain`, `height_at`, `ArrayMesh` + `HeightMapShape3D`;
`main.tscn` — убраны `Ground`/`Beach`, добавлен `Terrain`; `ground_surface.gd` — `ground_mesh_path = "Terrain/TerrainMesh"`,
`beach_mesh_path = ""`). `_check_tmp` 16/16 (удалён). `--import` 0/0, `--quit-after 300` 0 ERROR/WARNING, счётчики прежние.
«`GroundSurface: текстура grass подключена`» в логе. В F5 не проверялось. Объекты тогда были на y=0.
До него — **1** (FPS-счётчик в HUD: `modules/ui/hud.gd` — `_fps_label`, `_build_fps_label()`,
`_update_fps_ui()` раз в 0.25 с, Label справа сверху, `apply_theme` его не перекрашивает). `_check_tmp` не создавался.
`--import` 0/0, `--quit-after 300` 0 ERROR/WARNING, счётчики прежние. В F5 не проверялось.
До него — **0x** (иконки крафтов, компактные окна по вьюпорту, папки звуков/иконок:
`UiTheme.item_icon`/`item_tooltip`, строка рецепта с иконками и «×N», `_apply_viewport_fit` + `size_changed`
у 6 окон, `_load_key` ищет в подпапках sfx). `_check_tmp` не создавался. В F5 не проверялось.
До него — **0w** (темы UI Night/Mint: `THEMES ["cozy","mint","night"]`, палитры и `tint_override` в `UiTheme`,
переключатель «Тема интерфейса» в меню паузы, сохранение `ui/theme` в `user://settings.cfg`). `_check_tmp` 20/20 (удалён).
В F5 не проверялось. До него — **0v** (торговля между деревнями: рынок `market_stock` и множители −10%/+25%, `get_sell_total_in`
с бонусом за спрос, `run_trade_routes` раз в 3 дня, пометки в окне торговли). `_check_tmp` 119/119 (рынок, бонус и анти-арбитраж,
`run_trade_routes`, сейв, `TradePanel`). В F5 не проверялось. До него — **0u** (расы НПС и чужие деревни: 4 расы, 4 деревни,
репутация и цены по деревне, перекраска FBX): `_check_tmp` 586/586.
До него — **0t** (охота с луком: `crude_bow`, `hunting_bow`, `arrow`, снаряд-стрела): `_check_tmp` 8/8.
До него — **0s** (шалаш: рецепт каменного века, тепло и сон): `_check_tmp` 56/56.
До него — **0r** (звук): `_check_tmp` 38/38 (ключи, вариации, тишина без файла, шины, петля костра с радиусом).
До него — **0q** (текстуры на блоках): `_check_tmp` блоков wall 11/11, fence 7/7, door 8/8, stairs 11/11,
trough 6/7 (вода без текстуры), trap 1/11 (основание).
Текущие счётчики: предметов 126, рецептов 114 видимых (+1 скрытый `house_plot`), заданий 24,
навыков 9, профессий 14, зверей 9, видов НПС 14, чужих деревень 4, объектов мира 2203.

---

# 1. История этапов (новые сверху)

## Этап 121 — сборка Origin.exe (01.01.2027, в рабочем дереве)

- `build/Origin.exe` пересобран: 231 509 016 байт (220,8 МБ), 01.01.2027 21:54; пресет `Windows Desktop`, `embed_pck=true`, `x86_64`, `encrypt_pck=false`; путь `build/Origin.exe` передан в командной строке (`export_path` в `export_presets.cfg` не менялся, файл в коммиты не попадает, `build/` в `.gitignore`).
- Проверка билда: `Origin.exe --headless --quit-after 300` — EXIT=0, 0 ERROR / 0 WARNING (ItemDB 154, RecipeDB 132, VillagesDB 6, QuestManager 39, DinoManager 27/6, WorldSpawner 12 чанков / 415 объектов); `--quit-after 1200` — EXIT=0, 0/0, дошёл до 121 чанка / 2877 объектов, превышений бюджета 4.
- Не делалось: чек-лист релиза (Q87 — название/версия для README), тег (Q99). Не проверено на F5: запуск exe в оконном режиме. Не закоммичено, HEAD `d3a11cd`.

## Графика: дальний лес по породам и без «сдувания» (01.01.2027, в рабочем дереве)

- `modules/world/forest_far.gd` — дальний лес больше не одноцветный: `CROWN_COLORS` по префиксу породы (pine 0.16/0.30/0.14, birch 0.30/0.44/0.20, normal 0.27/0.41/0.18, maple 0.33/0.39/0.16, palm 0.42/0.50/0.20 желтовато-зелёный, dead 0.34/0.30/0.24 буро-серый), реализовано одним мешем и одним материалом через `MultiMesh.use_colors` + `vertex_color_use_as_albedo` (белый цвет вершин в `SurfaceTool`, `make_matte`); высота дальней кроны — `FloraModels.height × visual.scale.y` дерева (масштаб 0.85–1.35), у срубленного (`scale < 0.5`) коэффициент 1.0; выбор префикса — `_crown_prefix(key)` через `key.get_slice("_", 0)` без аллокаций; кэши `_height_cache`/`_prefix_cache` ограничены 256. Пороги `lod_manager` (60/66, 45/50), бюджеты `world_spawner`, `h * 0.42`, `VIS_BEGIN/END 68/180` не тронуты. `_check_tmp` 20/20 (6 префиксов + default, 6 разных цветов, `ARRAY_COLOR[0] == Color.WHITE`, `_instance_scale` 0.35→1.0).
- `core/shaders/flora_wind.gdshader` — убран визуальный дефект «деревья сдуваются в точку»: добавлен `uniform float fade_collapse = 0.0` (:19), схлопывание вершины к центру умножено на него (:41). По умолчанию геометрия не сжимается, на дистанции работает только мягкая альфа-отсечка (`alpha_scissor * (1 - v_fade)`). Код `fade_collapse` не передаёт — дефолт 0; скрытие на дистанции по-прежнему делают `lod_manager` и `forest_far`.
- Ревью `forest_far`: блокеров нет; замечания (белый цвет вершин, дешёвый префикс, крона срубленного, лимит кэшей) исправлены.
- Проверено после обеих правок: `--import` 0 ERROR / 0 WARNING / SHADER 0; `--quit-after 300` 0/0; `regress_world` 17/17 (`chunks=132 objects=2880 dinos=27 nests=6 epo saves=10/10 orphans=0`); `regress_data` 77/77 (`REG91: scenes=57`); `regress_chain` 11/11.
- Не проверено на F5: цвет дальнего леса по породам, отсутствие сжатия деревьев на 60–75 м, общая «читаемость» кадра; headless шейдеры не компилирует. Не закоммичено, HEAD `d3a11cd`.

## Этап 120 — автосейв при паузе и стресс сейвов (01.01.2027, в рабочем дереве, не закоммичено, F5 за пользователем)

- Правка одна: `modules/save_system/save_manager.gd:55` (в `_ready()`) — добавлено `process_mode = Node.PROCESS_MODE_ALWAYS`; теперь таймер автосейва (`_autosave_elapsed += delta` в `_process`, `AUTOSAVE_INTERVAL 300.0`) идёт и при `get_tree().paused`. Гейты не тронуты: при открытом меню паузы сохранение пропускается, но время копится — после снятия паузы автосейв срабатывает сразу. Спама нет: `_autosave_elapsed` сбрасывается в `_process` и в `save_game`. Формат сейва не менялся: `SAVE_VERSION 3`, `JSON.stringify(payload, "\t")`, слоты 3, бэкап и миграции на месте.
- Автосейв при выходе из мира уже был: `modules/ui/pause_menu.gd:979` — `SaveManager.autosave_now()` в `_on_exit_world_pressed`, до `reset_for_new_world()` (`:992`) и `reload_current_scene()` (`:1008`). В этом этапе там ничего не менялось.
- Стресс-прогон (временный `_check_tmp`, прогнан и удалён вместе с `.uid`): 20 циклов `save_game(3)` → `load_game(3)` — `saves=20/20`, `world=20/20`, размер файла 20 576 байт, `avg_ms=25.6`, `max_ms=30`; при паузе `_autosave_elapsed 7.600 → 7.622` (растёт, значит `_process` жив под `paused`); после загрузки `chunks=132 dinos=27 nests=6`, `orphans=0`; итог `RESULT: 30/30 PASS`.
- Проверено (все EXIT=0): `--import` без ошибок, `--quit-after 300` 0 ERROR / 0 WARNING; `regress_data` `RESULT: 77/77 PASS` + `REG91: scenes=57`; `regress_chain` `RESULT: 11/11 PASS` (`CHAIN: asserts=11`); `regress_world` `RESULT: 17/17 PASS` + `chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`. Счётчики контента не менялись.
- Не проверено на F5: срабатывание автосейва после долгой паузы в реальной игре (ожидание 300 с), сохранение/загрузка из меню паузы, выход из мира с автосейвом. Не закоммичено, HEAD остаётся `7497716`. Следующий — 121 (`Origin.exe`).

## Этап 138 — модели деревьев Kenney Nature Kit (01.01.2027, в рабочем дереве, не закоммичено, F5 за пользователем)

- Заменено: в `data/world/flora_models.gd` 25 записей деревьев переведены на модели Kenney Nature Kit — изменены только `file`, `node`, `height`, ключи/`category`/`biomes`/`card` не тронуты. Набор: `pine_tree_1..5` → `tree_pineDefaultA`/`pineTallA`/`pineRoundA`/`pineSmallA` (3.0–6.8 м), `normal_tree_1..5` → `tree_default`/`detailed`/`thin`/`tall` (4.5–7.2), `birch_tree_1..5` → `tree_thin`/`small`/`default`/`tall`/`detailed` (4.0–6.4), `maple_tree_1..5` → `tree_oak`/`fat`/`detailed`/`oak`/`small` (3.8–5.8), `palm_tree_1..5` → `tree_palm`/`palmTall`/`palmShort` (4.2–6.0).
- Модели: `assets/models/flora/kenney_trees/` — 14 `.glb` (+`.import`), имя файла = имя меш-узла (важно: `core/scripts/flora_visual.gd:194-196` ищет `MeshInstance3D` по точному имени, при расхождении дерево не появляется). Натуральные габариты 0.97–1.71 м по Y, масштаб считается кодом как `height / AABB.y` (коэффициенты 2.5–4.3, без искажений). `forest_far.gd` строит крону-конус радиусом `h * 0.42` из того же `height` — выбросов нет (высоты 3.0–7.2).
- Не менялись: `dead_tree_1..10` остаются на старых `.fbx` (`dead_trees/`, `more_dead_trees/`) — сухостоя в наборе Kenney нет (их высоты прежние 2.6–7.13). Ссылок на заменённые `.fbx` (birch/normal/maple/pine/palm) вне `flora_models.gd` нет — код (`forest_far.gd`, `world_spawner.gd`, `ground_decor.gd`, `resource_node.gd`) работает через `FloraModels.by_category/for_biome/get_model/has` и префиксы ключей, имена файлов не хардкодит.
- Чистка и лицензии: `tree_palmDetailedTall.glb` не используется (листва — отдельные узлы `leafs`, `_find_mesh` вернул бы только ствол), вместе с тремя пнями (`stump_old`, `stump_oldTall`, `stump_round`) удалён — в папке 14 `.glb`. `assets/models/flora/kenney_trees/SOURCES.txt` (Kenney Nature Kit, `https://kenney.nl/assets/nature-kit`, CC0 1.0, список 14 файлов), +2 строки в `assets/models/flora/SOURCES.txt`, строка про Kenney Nature Kit в `CREDITS.md` (раздел CC0 1.0).
- Проверено (все EXIT=0, 0 ERROR / 0 WARNING): `--import` (кэш после удаления 4 `.glb` чистый), `--quit-after 300`; `regress_data` `RESULT: 77/77 PASS` + `REG91: scenes=57` + `counters_ok=true` + `skinning_ok=true (9/9)`; `regress_chain` `RESULT: 11/11 PASS` (`CHAIN: asserts=11`); `regress_world` `RESULT: 17/17 PASS` + `REG91W: chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`. Упоминаний `flora`/`_find_mesh`/`Failed to load` в логах нет. Ревью: блокеров 0; подтверждено, что в 25 записях изменены только три поля, `node` = имя меш-узла, высоты правдоподобны. Счётчики не менялись (154 предмета / 132 рецепта / 57 сцен).
- Не проверено на F5: вид новых деревьев в игре (форма, густота леса, пальмы на песке), стык ближних деревьев и дальнего леса (`forest_far`), нет ли «висящих» стволов без листвы. Не закоммичено, HEAD остаётся `7497716`. Следующий — 120 (сейвы/автосейв), затем 121 (`Origin.exe`).

## Этапы 141–144 — вьюмодель, 5 удочек, рыбалка, креатив F3 (01.01.2027, в рабочем дереве, не закоммичено, F5 за пользователем)

- 141 (анимации инструментов во вьюмодели): новый `core/scripts/viewmodel_anim.gd` (`class_name ViewmodelAnim`, `extends RefCounted`, только статические `swing(model, kind)`, `cast_rod(model, on_release)`, `hook(model)`, `reel(model)`, `stop(model)`); свой замах на класс: `axe` (rot z −40→+35, y −25→+10), `pickaxe` (rot x −55→+30), `knife` (тычок pos z −0.10), `spear` (pos z −0.18, rot x +10), `club` (rot y +35→−30), `bow` (rot x −10, pos z +0.06), прочие — прежний свинг; база в метаданных `vm_base_pos`/`vm_base_rot`, активный tween — `vm_tween`, `stop()` убивает tween и возвращает базу. `modules/player/player.gd`: `_play_attack_anim` (`:541-546`) → `ViewmodelAnim.swing`; публичный `play_view_anim(kind: StringName)` (`:549-564`) — `rod_cast`/`rod_hook`/`rod_reel`/`rod_stop`, иначе `swing`; `_viewmodel_root()` (`:567-573`), `_held_kind()` (`:576-579`); вызов в ветке взаимодействия ПКМ (`:220-221`), только если в руках инструмент/оружие с моделью. Базовые числа `_build_viewmodel` (позиция `(0.36,-0.34,-0.62)`, поворот `(8,-18,-10)`) не менялись.
- 141б (5 уровней удочек): `core/scripts/weapon_visual.gd` — ключи `rod_2..rod_5` → `FishingRod_Lvl2..5.fbx` (длины 1.5/1.6/1.7/1.8), `rod` не тронут, в `_try_build_model` для `kind == "rod"` ключ по суффиксу id; `data/items/items_data.gd` — `fishing_rod_2` «Удочка рыбака» (tier 2, прочность 100, цена 34), `fishing_rod_3` «Крепкая удочка» (3, 150, 80), `fishing_rod_4` «Железная удочка» (4, 220, 180), `fishing_rod_5` «Мастерская удочка» (5, 300, 400); `data/recipes/recipes_data.gd` — 4 рецепта (workbench/stone_age, workbench/tribal, anvil/bronze_age, anvil/iron_age).
- 142 (механика рыбалки): `modules/world/fishing_spot.gd` — стейт-машина `STATE_IDLE..STATE_COOLDOWN`: зажать ПКМ (заряд 1.2 с, полоса в HUD) → отпустить = бросок (`_cast_dist = lerpf(6, 18, _charge)`, `use_tool(&"rod", 1, 1)` — прочность −1, `rod_cast`, notice «Заброшено на %d м») → CAST 2.2 с → WAIT 1–3 с → BITE (окно 0.6 с, «Клюёт! Жми ПКМ», подсечка ПКМ в радиусе 3 м) → улов или сход (кулдаун 2 с; при успехе `COOLDOWN 5.0`); отмена при уходе >6 м и при отпускании ПКМ; шесть разных промптов; заряд даёт `dist_bonus = roundi(_charge * 10.0)` к весу редкой рыбы; при `_charge == 0`, tier 1 и без наживки шансы прежние. `autoload/events.gd` — сигналы `fishing_state(state: int, charge: float)`, `fishing_bite()`, `fishing_caught(item_id: StringName, weight: float, legendary: bool)`. `core/scripts/interactable.gd` — `interact_release(actor)` (пустой по умолчанию), `player.gd` вызывает по `Input.is_action_just_released("interact")`. `modules/ui/hud.gd` — `FishingBar` (`ProgressBar` 180×14 над подсказкой, anchors 0.5, offsets −90..+90, `step 0.01`, стиль `UiTheme.style("Bar_Health_0", 8)`), 1 CHARGE → заполняется, 3 WAIT → пустая, 4/0/5 → скрыта; `_on_fishing_bite` → `_show_message("Клюёт!", Color(1.0, 0.9, 0.85))`.
- 143 (наживка, виды, вес): `items_data.gd` — `fish_catfish` «Сом» (price 6, food 20/0/3), `fish_anglerfish` «Удильщик» (9, 22/0/4), `fish_tuna` «Тунец» (11, 26/0/5), `bait_worm` «Червь» (stack 100, price 2), `bait_lure_1` «Простая блесна» (8), `bait_lure_2` «Костяная блесна» (18), `bait_lure_3` «Железная блесна» (40); `villages_data.gd` — наживка в `produce`: `bait_worm`/`bait_lure_1` — все 6, `bait_lure_2` — `mountain_mine`/`forest_camp`/`coast_camp`, `bait_lure_3` — только `coast_camp`. `fishing_spot.gd`: `BAITS` (приоритет `bait_lure_3` → `bait_lure_2` → `bait_lure_1` → `bait_worm`), бонусы шанс/редкая 0.12/9, 0.09/5, 0.06/2, 0.04/0, 1 шт. за заброс (`remove_item`), без наживки ловля работает; `SPECIES` — 6 видов вес день/ночь (perch 50/35, carp 28/18, pike 14/15, catfish 6/20, tuna 2/3, anglerfish 0/9 — только ночью), диапазоны веса (perch 0.2–1.2, carp 0.5–3.0, pike 0.8–5.0, catfish 1.0–6.0, anglerfish 0.5–3.5, tuna 2.0–12.0), notice «Поймано: %s %.1f кг» (+ « ×N»), легендарная особь `LEGENDARY_CHANCE 0.02` → вес ×1.6, XP ×2, notice «Легендарная особь! …», при полном инвентаре — «Инвентарь полон» без XP; `_spawn_catch` — узел `Catch` (`ItemVisual.build(species_id, holder, 0.35)`), `global_position + (0, 0.8, 0)`, подъём 0.5 м за 0.4 с и спуск 0.4 с, tween от `holder`, `queue_free` (рыба видна ~0.8 с, orphans=0); `core/scripts/item_visual.gd` (`class_name ItemVisual`) `ITEM_MODELS` на 6 рыб (`fish_perch`→RedSnapper.fbx 0.35, `fish_carp`→Koi.fbx 0.45, `fish_pike`→Swordfish.fbx 0.6, `fish_catfish`→ArmoredCatfish.fbx 0.5, `fish_anglerfish`→Anglerfish.fbx 0.4, `fish_tuna`→Tuna.fbx 0.7), используется в `modules/items/dropped_item.gd` и при вылове; иконки `catfish/anglerfish/tuna/worm/lure_1..3` (7Soul1, CC0, 64×64), `README.txt` дополнен.
- 144 (креатив на F3): `autoload/game_rules.gd` — `var creative_build: bool = false`, `set_creative(value)`, `is_creative()`, `PEACEFUL_TESTING` не тронут; `core/scripts/game_input.gd` — экшен `creative` ← `KEY_F3`; `hud.gd` (`_unhandled_input`, ~`:1019-1024`) — F3 переключает, notice «Креатив: вкл/выкл», работает и при открытом инвентаре; `modules/ui/inventory_panel.gd` — СКМ по слоту даёт целый стак (`add_item(id, get_max_stack(id))`) только в креативе, «наведение + 1–9» — `swap_slots` с ячейкой хотбара; `slot_drag_button.gd` — СКМ только в креативе; `pause_menu.gd` — `"creative": "Креатив (вкл/выкл)"` в `ACTION_TITLES`; выброс Q/Ctrl+Q уже был, выдача всех 154 предметов через `ItemDB.get_all_ids()`.
- Проверено: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0 (ItemDB 154, RecipeDB 132, Quest 39, динозавров 27, гнёзд 6, чанков 58, объектов 1597/3200, превышений бюджета 7 — игровые сводки); `regress_data` `RESULT: 77/77 PASS` + `REG91: scenes=57` (`counters_ok=true`, `skinning_ok=true (9/9)`); `regress_chain` `RESULT: 11/11 PASS` (`CHAIN: asserts=11`); `regress_world` `RESULT: 17/17 PASS`, `REG91W: chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`; счётчики в тестах обновлены (`tests/regress_data.gd:28` — 154, `tests/regress_chain.gd:51` — 154/132/17); `_check_tmp` (удалены): 141 — `VM_CHECK: fails=0`, 142 — 24/24, 143 — 23/23, ревью-правки — 16/16. Ревью: блокеров 0, исправлено 3 major + 2 minor/nit в `fishing_spot.gd` (отмена CHARGE при отпущенной ПКМ, `total_weight` с `rare_bonus`, `global_position` для `Catch`, проверка `add_item`, tween от `holder`, `CHARGE_RANGE`) и 2 nit в `player.gd`/`interactable.gd`.
- Не проверено на F5: вид удочек в руках и на земле, ощущение окна 0.6 с, полёт заброса (визуала поплавка/лески нет — только notice с дистанцией), всплывающая 3D-рыба, тексты с весом, эффект наживки, креатив F3/СКМ/swap, свинги по классам инструментов. Не запушено, HEAD остаётся `75c0d91`. Следующий — 138 (новые модели деревьев из Kenney Nature Kit), затем 120/121.

## Этапы 117–119 и отчёт аудита 135 (01.01.2027, F5 за пользователем)

- `a44bd0e` (117, добыча и лут по биому и tier инструмента): `modules/resources/resource_node.gd` — `const BIOME_YIELD` (forest 1.25, grass 1.15, dirt 1.1, stone 1.1, river 1.0, water 1.0, sand 0.9, snow 0.9), `_skill_bonus_units` умножает бонус на биом (база 1 не масштабируется, дробный остаток шансом), `_biome_yield_mult()`, `_tool_tier_bonus(actor)` (+1 за tier выше требуемого, +2 за два и более, максимум 2, через `actor.has_tool`); `modules/creatures/creature.gd` — `const BIOME_LOOT` (forest 1.2, grass 1.1, dirt 1.05, stone/river/water 1.0, sand/snow 0.85), `_loot_count(raw, loot_bonus, biome_mult)` (целая часть сразу, дробный остаток шансом, при `raw >= 1.0` возврат не меньше 1 — шкура на снегу не сгорает, XP скиннинга выдаётся).
- `54dea4c` (отчёт аудита 135): `docs/audit/135-optimizer.md` (44 строки) — Major: синхронная сборка `MultiMesh` в `forest_far.gd` внутри сигнала `chunk_spawned`, кадровые вызовы в `weather.gd`, `get_nodes_in_group` в `dino_manager.gd` каждый кадр, нечищенные `_height_cache`/`_prefix_cache`; Minor: `lod_manager.gd` аллокации, 54× `StandardMaterial3D.new()`; шейдеры и блок «дубли/мёртвый код» не проверены. Правки по нему НЕ начаты.
- `cc57906` (118, старейшина в железном веке и `unlocks` в баннере эпохи): `modules/village/village.gd` — `const ELDER_NODE = "Resident_Старейшина"`, `_ensure_elder()` (условие `EpochManager.get_epoch_npcs().has("elder")`, вызовы из `_grow_to` и `_ensure_grown_content`), `_has_elder()` сверяет `npc_id == "elder"` (не `role` — роль `elder` есть и у шамана); `modules/ui/guide_overlay.gd` — вторая строка баннера `Открыто: %s` из `EpochManager.get_epoch_unlocks()`.
- `2b70dcc` (119, повторяемые заказы деревень и капитальные постройки): `autoload/quest_manager.gd` — `can_accept`/`get_lock_reason`/`complete_quest` учитывают `bool(q.get("repeatable", false))` (повторяемый заказ не блокируется по `_completed` и не попадает в `_completed`, блокировка по `_active` осталась); `data/quests/quests_data.gd` — 6 заказов `q_order_wood/stone/meat/hide/herb/ore` (Ур, Крак, Тарг, Седой, Мастер, Гром; цель `collect` + `consume`, coin 80–120, xp 40–60, `era: stone_age`, `requires_quests: []`), квестов 33 → 39; `data/build/build_data.gd` — 3 наземные постройки `storehouse` 800 / `forge` 1200 / `tower` 2000 монет (`coin` — обычный item id), `footprint 2×2`, `socket: "ground"`, `requires: ""`, `hotkey: 0`, построек 17 → 20; `tests/regress_data.gd:36,38` — 39 и 20.
- Проверено для 117/118/119: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; `regress_data` 77/77 PASS + `REG91: scenes=57`; `regress_chain` 11/11 PASS + `CHAIN: asserts=11`; `regress_world` 17/17 PASS + `REG91W: chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`. Коммиты запушены в `https://github.com/keef0k-cmd/Dinosurv.git`, `main` = `2b70dcc`, локальный bare `C:\Games\Origin\ORIGIN-origin.git` догнал.
- Не проверено (F5): шкура/мясо на снегу с ножом, бонус за tier инструмента, старейшина в железном веке и баннер с `Открыто:`, заказы у НПС и постройки `storehouse`/`forge`/`tower` (рисуются дефолтным боксом по `size` — своих сцен нет); headless не компилирует шейдеры. Долги: кулдаун заказов на игровой день (отдельным заданием), вид трёх построек (CC0-модели), правки по аудиту 135 не начаты. Следующий — 120 (сейвы/автосейв, стресс-тест, `docs/PLAN.md:777-780`).

## Этапы 131–135 — раздражители, графика, свет, небо, дальний лес (01.01.2027, F5 за пользователем)

- `259add9` (131, раздражители): `ground_decor.gd` — LOD 45/70 м + гистерезис 39/63, `LOD_INTERVAL 0.2`, мета `lod_tier`; `flora_wind.gdshader` — без `alpha_to_coverage`, `fwidth` только при `d < 25`, `fade_start 58 / fade_end 80`; `motion_blur.gd` 0.004/0.15/0.17; `world_gen_config.gd` `LOAD_RADIUS 5` / `UNLOAD_RADIUS 6`; `world_spawner.gd:42` `MAX_OBJECTS 3200`; `camera_rig.tscn` far 420; границы `regress_world.gd`.
- `dbd0c6d` (132, окно и TAA): окно 1920×1080, анизотропия 4, `use_taa=true`; `pause_menu.gd` — `PRESET_TAA`, `PRESET_RENDER_SCALES [0.75, 1.0, 1.5]`, `RENDER_SCALE_MAX 2.0`, билинейный `scaling_3d_mode`, чекбокс TAA, ключ `taa` в `settings.cfg`.
- `c1515da` (133, картинка и тени): `main.tscn` contrast 1.03 / saturation 1.04, `shadow_normal_bias 3.0`, `directional_shadow_max_distance 300.0`; `pause_menu.gd:28` `SHADOW_DISTANCES [0.0, 200.0, 300.0]`.
- `7c426bd` (134, рельеф и небо): `core/shaders/terrain.gdshader` — макро-вариация (второй сэмпл albedo и normal ×0.13, hash-шум ±4% по `world_pos.xz`, суммарно +2 сэмпла); новый `core/shaders/sky_clouds.gdshader` (процедурные облака, 3 октавы, палитра 1:1 с `ProceduralSkyMaterial`, мягкое солнце); `main.tscn` — `Sky` через `ShaderMaterial`; `autoload/world_clock.gd` переведён на `ShaderMaterial` + `set_shader_parameter` (4 цвета неба по времени суток); `modules/world/terrain.gd:525-526` `uv_scale 51.0` / `normal_strength 1.15`.
- `053ee79` (135, дальний лес): новый `modules/world/forest_far.gd` — один `MultiMeshInstance3D` на чанк с конусными кронами, `visibility_range 68/180`, margin 6/12, `VISIBILITY_RANGE_FADE_SELF`, `make_matte`, `cast_shadow` off; `modules/world/world_spawner.gd` — сигналы `chunk_spawned`/`chunk_despawned`, 4 `.emit`, узел `ForestFar` в `_ready`.
- Нормы прогонов: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; `regress_data` 77/77 PASS, `REG91: scenes=57`; `regress_chain` 11/11 PASS, `CHAIN: asserts=11`; `regress_world` 17/17 PASS, `chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`.
- Не проверено (F5 за пользователем): `visibility_range_fade_mode = SELF` в живом рендере (headless видимость не считает); небо и свет `world_clock` (тестов нет); `camera_rig.gd:80` ставит `camera.far = 1400.0` в `_ready`, перебивая `far = 420` из `camera_rig.tscn`; у деревьев `flora_key` пустой (лес спавнится с `flora_prefix = ""`) — дальний ярус работает по фолбэку. Следующий — 121 (пересборка `Origin.exe`).

## Этап 98 — полное прохождение (данные и концовки) (31.12.2026, F5-прохождение за пользователем)

- План: `docs/PLAN.md:666` (волна H); проверка — 3 концовки достижимы; готово — отчёт.
- Headless-проверка достижимости концовок временным тестом `_check_ending_tmp.gd/.tscn` (прогнан, удалён вместе с `.uid`), код проекта не менялся.
- Данные концовок: все 3 id `ENDINGS` (`data/endings/endings_data.gd`: `return_home`, `stay_past`, `reconcile_tribes`) совпадают с `choices` квеста `q33_final_choice` (`data/quests/quests_data.gd:888`) — `END98: endings_match_choices=true (3/3)`; цепочка `requires_quests` q33 → q32_make_peace → q31_survive_night → q30_bone_trophy → q29_get_egg → q28_find_nest → q27_giant_track: все звенья существуют, цикла нет — `END98: chain_ok=true (len=7)`; основная — `END98: main_ending=reconcile_tribes` (`get_main_ending_id()`).
- Выбор концовки: для каждого id `QuestManager.choose_ending` → true, повторный/чужой → false, `Events.ending_reached` пришёл с этим id, `ending_screen.tscn` инстанцирован и `is_open()==true`, невалидный id отклонён, `reset_for_new_world()` чистит `has_ending()` — `END98: choose_ending_ok=true (3/3)`; проверки `_is_valid_ending` (`quest_manager.gd:359`) и `choose_ending` (`:372`).
- Эпохи: 4 (`stone_age`, `tribal`, `bronze_age`, `iron_age`) — `END98: epochs=4`, `END98: force_epochs_ok=true (4/4, back=true)` (возврат в `stone_age`). Итог теста: `END98: checks_ok=13 checks_fail=0`, `RESULT: PASS`, вывод без ERROR/WARNING (EXIT-код 1 — headless-сессия не закрылась сама, процесс снят вручную).
- Не проверено: живое прохождение цепочки q27→q33 в игре (F5: старт → пещера → эпохи → деревни → динозавры → финал) — за пользователем; пещера по фактам не требует квестов/эпох (`cave_manager.gd:433,497`); 10-й эпохи/перехода в финал нет — финал запускается выбором в диалоге с Седым (`dialog_panel.gd:865,884`); тестов концовок в `tests/` не было (только `regress_data` 78/78 и `regress_world` 17/17). Следующий — 99 (`docs/PLAN.md:667`).

## Этап 97 — релиз-кандидат (сборка) (31.12.2026, F5-запуск за пользователем)

- План: `docs/PLAN.md:665` (волна H); проверка — exe запускается и играется; готово — сборка есть (Q86, Q99).
- Шаблоны экспорта: установлена только версия `4.7.2.stable` в `C:\Users\MSI\AppData\Roaming\Godot\export_templates\`, есть `windows_release_x86_64.exe` и `windows_debug_x86_64.exe`.
- Пресет `Windows Desktop`: `export_filter="all_resources"`, `embed_pck=true`, `x86_64`, `custom_template` пустые; `export_presets.cfg` не коммитится (изменён до нас: `export_path="../../Тесты/диме.exe"`); `build/` уже в `.gitignore` (`/build/`), tracked-файлов не добавлено, `git status --porcelain -- build` пусто.
- Сборка: `& $exe --headless --path C:\Games\Origin\origin --export-release "Windows Desktop" C:\Games\Origin\origin\build\Origin.exe` → EXITCODE=0; первая попытка упала «Указанный путь экспорта не существует» (каталога `build` не было — создан, сборка повторена); результат — `build/Origin.exe`, 215,09 МБ.
- Прогон: `build\Origin.exe --headless --quit-after 300` → EXITCODE=0, вывод в консоль идёт, 0 ERROR; `Get-Process Godot*,Origin*` после — пусто. Проект после экспорта импортируется: `--headless --quit-after 300` на проекте → 0 ERROR / 0 WARNING, EXIT 0.
- Не проверено F5: запуск собранного exe в окне с игрой («exe запускается и играется») — за пользователем; Q86 (экспорт только Windows x64), Q99 (коммит/тег локально, push — по слову). Следующий — 98 (`docs/PLAN.md:666`).

## Этап 96 — стабилизация (код-часть) (31.12.2026, F5-баг-фикс за пользователем)

- План: `docs/PLAN.md:664` (волна H); проверка — 0/0, список пуст; готово — блокеров нет.
- Код: `core/scripts/humanoid_visual.gd` — кэш материалов аксессуаров рас `static var _accessory_cache: Dictionary = {}` по ключу `Color`; `_material(color)` отдаёт из кэша, `_new_material(color)` создаёт (тот же `make_matte`); `build()` переведён на `_new_material()` (не кэш), т.к. `Actor.flash_damage()` мутирует `albedo_color`; закрыт долг этапа 65 (ревью: «материалы аксессуаров без кэша»), дифф +18/−4.
- Счётчики 42.5 подтверждены (`--quit-after 1200`): `WorldSpawner: объектов в загруженных чанках: 2250, чанков: 81` (сводка 2250/2600: нпс 0, деревень 0, декор 2250; превышений бюджета 6, одиночных 7); `RaidManager: зверей эпохи 10/10, без места 0`; налёты каждые 2 дн., первый в день 3; мирный режим — налёты и осады по расписанию выключены; `ColonyManager: НПС активно 0/120, всего 0/150`; `DinoManager: динозавров 27, без места 0`; `DinoManager: гнёзд 12`; население — деревень 6, НПС 6–10, активных ≤ 120, всего ≤ 400, разрыв ≥ 250 м.
- Проверено фактами (не требует правок): NIT третьей волны закрыт ранее (`audio.gd:91` — уже `release_all()`; `_build_arrays` копирует COLOR/TANGENT при `seq_ok`; `sea_follower.gd` fallback по `water_source`); `tree_pine.tscn:1` имеет `uid="uid://b1p1ne7ree0k"` и ссылок на него нет; модели травы/скотоводство/чужой рост деревень — по слову пользователя (Q90/Q65).
- Открыто (помечено): отсев травы под кронами (`ground_decor.gd:163`), `river_water_level` без маски (`terrain.gd:314`, `river_water_volume.gd:13,19`).
- Прогоны: `--import` 0/0 EXIT 0; `--quit-after 300` 0/0 EXIT 0; `--quit-after 1200` 0/0 EXIT 0; `regress_data` 78/78 PASS; `regress_world` 17/17 PASS.
- Вне этапа 96 закрыты коммиты `3263974` (динозавры: цвета по видам, модели ×0.7) и `4512654` (звук 94). Не проверено F5: F5-баг-фикс за пользователем; вид динозавров (тинт/размер/HP-бар), снятие шкур, звук; следующий — 97 (`docs/PLAN.md:665`).

## Этап 94 — финальная доводка звука/музыки/громкости (31.12.2026, не проверено F5)

- План: `docs/PLAN.md:662` (волна H); проверка — F5; готово — −14/−18 дБ оставить, блики по 9-п.
- Звук: `autoload/audio.gd` (`refresh_atmosphere`, ~:355-368) — новый приоритет эмбиента: `rain` → `amb_rain`; `wind`/`snow`/`fog` → `amb_wind`; иначе `night` → `amb_night`; иначе `amb_birds`; резерв `amb_wind`; значения `Weather.current`: `clear`, `rain`, `snow`, `fog`, `wind` (`data/weather/weather_data.gd:3`). Так закрыт MINOR «`amb_wind` недостижим». `AMBIENT_KEYS`/громкости (`MUSIC_DB -14.0`, `AMBIENT_DB -18.0`) не менялись (решение пользователя — оставить).
- Громкость: `modules/ui/pause_menu.gd` (`_apply_volume`, ~:670-675) — порог 0.5% убран: `_volume <= 0.0` → mute + `_set_bus_volume("Master", 0.0)` (−80 дБ), иначе unmute + `_set_bus_volume("Master", _volume)`; гейн теперь всегда синхронизирован (закрыт NIT «Master мьютится при ≤0.5%, Music/SFX −80 дБ»).
- Крик зверя: `modules/creatures/creature.gd:126` — `_sound_player.max_polyphony = 2` до `add_child`, новый крик больше не обрывает предыдущий.
- Ревью: `VERDICT: ЧИСТО` (3 файла, табы, без комментариев, застревания `amb_wind` после загрузки нет).
- Проверено: `--import` 0/0 EXIT 0; `--quit-after 300` 0/0 EXIT 0; `--quit-after 1200` 0/0 EXIT 0 (`WorldSpawner: объектов в загруженных чанках: 2250, чанков: 81`, `RaidManager: зверей эпохи 10/10, без места 0`); `regress_data` 78/78 PASS; `regress_world` 17/17 PASS.
- Не проверено F5: оценка громкости/слышимости (ветер при snow/fog/wind, размьют Master, наложение двух криков) — за пользователем; следующий — 96 (`docs/PLAN.md:664`), затем 97.

## Этап 95 — документы и лицензии (31.12.2026, F5 не требуется — документы)

- План: `docs/PLAN.md:663` (волна H); проверка — лимиты строк (`STATE.md` ≤ 50, `INDEX.md` ≤ 40, `invariants.md` ≤ 20); готово — документы полные.
- Новое: `README.md` в корне (62 строки) — название «ORIGIN 1.0», Godot 4.7.2, запуск, тесты, проверки, структура папок, где документация, лицензии, локальный коммит; `CREDITS.md` в корне (52 строки) — Godot Engine MIT, группы CC0 / CC-BY 3.0 / CC-BY-SA 3.0, раздел «автор/лицензия не установлены».
- `docs/INDEX.md` (38 строк, лимит ≤ 40): добавлена строка про лицензии — `README.md`, `CREDITS.md`, `assets/**/SOURCES.txt`, `docs/SOURCES_audio.md`; строки объединены.
- `assets/models/SOURCES.txt`: добавлен `pteranodon` — решение 31.12.2026 (Q102): CC-BY 3.0 Hoai Nguyen, https://poly.pizza/m/1tuiNTr4-MX, модель ещё не установлена; у `knife.glb`/`mammoth.glb`/`stone_axe` — «автор/лицензия не установлены», у `caveman` — «лицензия не установлена».
- `assets/models/dinosaurs/SOURCES.txt:12`: пометка у `pteranodon` обновлена (CC-BY 3.0 Hoai Nguyen, модель ещё не установлена; CC0-птерозавра нет); `assets/textures/SOURCES.txt:23`: `caveman_albedo.png` — пользователь (Sketchfab), лицензия не установлена.
- Ревью: по содержанию ЧИСТО (все пути/команды README, авторы и лицензии CREDITS сверены с SOURCES), одно MINOR — оговорка в `CREDITS.md`, что автор `caveman` MadGamesmith указан по комментарию в коде `core/scripts/humanoid_visual.gd`, исправлено.
- `git status`: затронуты только `README.md`, `CREDITS.md`, `docs/INDEX.md` и 3 `SOURCES.txt`; код и сцены не тронуты. Код Godot не менялся — прогоны не требовались. Лимиты: `STATE.md` ≤ 50, `INDEX.md` 38 (≤ 40), `invariants.md` 18 (≤ 20).
- Не проверено F5: не требуется (документы); следующий — 94 (`docs/PLAN.md:662`), затем 96 (`docs/PLAN.md:664`).

## Этап 92 — утечки и выходы (31.12.2026, не проверено F5)

- План: `docs/PLAN.md:657` (волна G); проверка — orphan 0 и `--quit-after 1200` 0/0.
- Правки: `modules/ui/pause_menu.gd` (+4 строки), `modules/ui/main_menu.gd` (+4 строки) — `if Audio != null: Audio.release_all()` перед `reload_current_scene()` и `get_tree().quit()`; автозагрузка `Audio` (`project.godot:38`), `release_all()` (`autoload/audio.gd:91`) = `_cache.clear()`, идемпотентна.
- Аудит: `autoload/epoch_manager.gd` не правился — `_load_epochs()` начинается с `_epochs.clear()` (`:32`), в `load_save_data` (`:274`) накопления нет; `tests/regress_world.tscn` уже проверяет `orphans=0` после 10 циклов save/load.
- Временный тест выхода из мира (`tests/_check_quit_tmp.*`, удалён): `QUIT92: world_ready=true waited=370`, `QUIT92: after_reload waited=285 chunks=81 orphans=0`, `RESULT: PASS`, EXIT 0, 0 ERROR/0 WARNING.
- Проверки: `--import` 0/0 EXIT 0; `--quit-after 300` 0/0 EXIT 0; `--quit-after 1200` 0/0 EXIT 0 (`WorldSpawner: объектов в загруженных чанках: 2250, чанков: 81`); `tests/regress_data.tscn` `RESULT: 78/78 PASS`; ревью `VERDICT: ЧИСТО`.
- Урок: `reload_current_scene()` возвращает false при отложенной перезагрузке; мир после reload спавнится ~285 кадров.
- Не проверено F5: визуальных изменений нет; следующий — 94 (`docs/PLAN.md:661`).

## Этап 91 — регресс-набор, полосы прокрутки UI, размытие в движении (31.12.2026, не проверено F5)
- Что было: волна G, план `docs/PLAN.md:656` — постоянные `tests/` (из `_check_*`), прогон всех сцен и счётчиков; `tester`; проверка: 0 FAIL; готово: регресс одной командой.
- Сделано: `tests/regress_data.tscn` + `tests/regress_data.gd` (103 строки) — проверка счётчиков БД (ItemDB 143, RecipeDB 125, ProfessionDB 17, SkillDB 11, CreatureDB 9, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, EpochManager 4, BuildData 17), профессии `skinning`/ножа/рецепта, `load()` всех 58 `.tscn`; `tests/regress_world.tscn` + `tests/regress_world.gd` (~200 строк) — загрузка `main.tscn`, готовность мира (81 чанк, пустые `_spawn_queue`/`_spawn_job`/`_spawn_active`), объекты 2246–2250, динозавры 27, гнёзда 12 (группа `dino_nest`), звери эпохи 10 (группа `epoch_animal`, `apply_epoch_animals()` не вызывается), игрок, 10 циклов `save_game(3)`→`load_game(3)` с повторным ожиданием мира, `orphans=0` (`Performance.OBJECT_ORPHAN_NODE_COUNT`); слот 3 бэкапится и восстанавливается (если был до теста), иначе удаляется, слот 1 не трогается.
- Запуск: `--headless --path C:\Games\Origin\origin res://tests/regress_data.tscn` и `--headless --path C:\Games\Origin\origin res://tests/regress_world.tscn`.
- Строки лога: `REG91: counters_ok=true`, `REG91: skinning_ok=true (9/9)`, `REG91: scenes=58`, `RESULT: 78/78 PASS` (EXIT 0, 0 ERROR / 0 WARNING); `REG91W: world_ready=true waited=371`, `REG91W: chunks=81 objects=2250 dinos=27 nests=12 epoch=10 saves=10/10 orphans=0`, `RESULT: 17/17 PASS` (EXIT 0, 0 ERROR / 0 WARNING).
- Проверки этапа: `--import` 0/0, `--quit-after 300` 0/0, `--quit-after 1200` 0/0 (`WorldSpawner: объектов в загруженных чанках: 2250, чанков: 81`, `RaidManager: зверей эпохи 10/10, без места 0`, `DinoManager: гнёзд 12`, `ColonyManager: НПС активно 0/120, всего 0/150`; превышений бюджета 9, одиночных 7); счётчики БД эталона не изменились. По ответу пользователя 31.12.2026 рецепт `skinning_knife` упрощён (`prof_skill` 1, `bone` 1) — `data/recipes/recipes_data.gd`.
- Сверх этапа (по слову пользователя 31.12.2026): полосы прокрутки UI — `vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS` в 15 `ScrollContainer` (help, pause, inventory ×3, skills, quest ×2, trade ×2, storage ×2, dialog, ending, world_map, crafting); `modules/ui/ui_theme.gd` — полосы шире и контрастнее (`scroll` alpha 0.80, `content_margin` px(9), яркие grabber'ы, HScrollBar через `duplicate()`); `modules/ui/quest_panel.gd` `right_scroll` получил `custom_minimum_size` 360×430 (по образцу `_left_scroll`). Размытие в движении — `core/shaders/motion_blur.gdshader` (20 строк), `core/scripts/motion_blur.gd` (CanvasLayer, layer 0 — под HUD, `ColorRect` + `ShaderMaterial`), узел `MotionBlur` в `main.tscn`; сила = `excess*0.45 + turn_norm*0.5` (на ходьбе 0, растёт на спринте/повороте камеры), направление смаза 0.012 UV; выключатель — чекбокс «Размытие в движении» в «Графике» паузы (`pause_menu.gd`), ключ `video/motion_blur` в `user://settings.cfg` (default true), опрос по mtime раз в ~0.25 с.
- Заметка: волна G — 86–91 закрыты, следующий — 92 (Утечки/выходы, `docs/PLAN.md:657`), затем 94+.
- F5: не проверено — 91 (тесты headless, вид не требуется); полосы прокрутки во всех окнах; размытие в движении (на ходьбе нет, на спринте/повороте есть, тумблер в паузе).

## Этап 93 — Аудит optimizer №2, профессия «Снятие шкур», динозавры (31.12.2026, не проверено F5)
- Что было: волна H, план `docs/PLAN.md:661` — общий аудит `optimizer` №2 (отчёт `docs/audit/93-optimizer.md`, 13 пунктов) + финальные правки `coder-hard`; проверка `--import`, 300 и 1200 0/0; готово — 0 ERROR/WARNING, счётчики в `docs/STATE.md`. Дополнительно в этап вошли профессия «Снятие шкур» (`skinning`) и уменьшение динозавров с исправлением чёрного T-Rex.
- Правки (13 пунктов, 10 файлов): `autoload/colony_manager.gd` (п.1 схема Variant → `is_instance_valid` → каст сведена к одному месту; п.2 TTL 2 с/флаг изменений в `apply_npc_limits`, `_prune_sleeping` в быстром пути); `modules/world/lod_manager.gd` (п.3 `_refs` помнит последнее состояние, `set_process(true)` только при смене; пороги 60/66 и 45/50 и `_SCAN_GROUPS` не тронуты); `modules/world/terrain.gd` (п.4 ранний выход при пустом `_pending`, статистика постройки, лог `Terrain:` только при `built > 1 and spent_us > 150000`); `modules/caves/cave_manager.gd` (п.5 `_build` разнесён на фазы: `_run_build_steps`, сброс `_build_started`/`_build_step` на всех выходах, `seq` проверяется в начале цикла); `core/scripts/flora_sway.gd` (п.6/п.7 pivot по ключу меша/трансформа без `str()`, один расчёт за кадр, объединённая проверка дистанции; амплитуды и `max_dist 35` не тронуты); `modules/world/underwater_population.gd` (п.8 типизированный вызов/кэш `Callable` по `depth_at`, `_add_school` — отдельный `pool_rng` с тем же seed); `modules/dinosaurs/dino.gd` (п.9 `CREATURE_CACHE_MS = 2500` на общий кэш группы, `is_connected("died", cb)`, чистка `_hooked_ids`); `modules/world/world_spawner.gd` (п.10 ключ чанка `Vector2i` вместо строки `"%d:%d"`, `_chunk_key` удалена); `modules/village/village.gd` (п.12 `WANDERER_SCENE` в константы, мёртвая ветка убрана, мета литералом пути); `autoload/foreign_villages.gd` (п.13 кэш `get_by_group` на кадр через `_group_cache_frame`, `get_all` → `.duplicate()`).
- Откат п.11: `modules/ui/hud.gd` — `_npc_cache_dirty` и `_on_*_cache` убраны, оставлен один механизм `_npc_cache_timer`/`NPC_CACHE_TTL`; причина: `Events.npc_spawned` нигде не эмитится, флаг не инвалидировался.
- Профессия «Снятие шкур» (`skinning`): `data/professions/professions_data.gd:82` (gathering, доступна сразу, `trainer: ""`, icon 🔪, title «Скорняк»); навык `skinning` в `data/skills/skills_data.gd:37` (loot_bonus 0.03/ур., max_level 20, base_xp 12.0, xp_growth 1.4); предмет `skinning_knife` «Нож скорняка» `data/items/items_data.gd:256` (`tool_class: "knife"`, tier 2, damage 8.0, durability 80, price 24), `items_data.gd:243` `stone_knife` получил `"tool_class": "knife"`; рецепт `skinning_knife` `data/recipes/recipes_data.gd:938` (profession leatherworking, prof_skill 2, station tanning_rack, inputs bone 2 / leather 1 / rope 1, xp survival 8.0); `modules/ui/skills_panel.gd:12,18` — `skinning` в ветке «Добыча» и в `PROF_ICONS` (`skinning_knife`); `modules/creatures/creature.gd:265-283` (`_grant_rewards`) — шкуры (`hide`/`dino_hide`/`dried_hide`) только при `has_tool(&"knife", 1)` (у killer без `has_tool` — как раньше, нож считаем есть), без ножа одно `Events.notice` «Нужен нож, чтобы снять шкуру», количество шкур × `1.0 + 0.03 * уровень skinning`; мясо/кости/опыт/`creature_killed` не изменены. Иконка PNG `skinning_knife` не добавлена (в `assets/ui/icons/` нет — `UiTheme.item_icon` показывает заглушку по типу).
- Динозавры: `core/scripts/beast_visual.gd:42-49` новые высоты — triceratops 4.6, stegosaurus 5.4, brachiosaurus 6.0, parasaurolophus 3.0, raptor 2.0, tyrannosaurus 7.0, compsognathus 0.45, pteranodon 1.2; исправлен чёрный T-Rex — для `is_dino` tint = `Color.WHITE` (вместо `albedo_color` fbx) и `vertex_color_use_as_albedo = false`; ветки не-динозавров не изменены.
- Проверено: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; `--quit-after 1200` 0 ERROR / 0 WARNING — все счётчики совпали: ItemDB 143, RecipeDB 125, ProfessionDB 17, SkillDB 11, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, RaidManager 10/10, WorldSpawner 2250 / 81, `ColonyManager: НПС активно 0/120, всего 0/150`; превышений бюджета 7, одиночных 6.
- Заметка: волна G (86–90) закрыта, 93 закрыт (волна H), следующий — 91 (Регресс-набор, `docs/PLAN.md:656`), далее 92 и 94+. F5: снятие шкур без ножа/с ножом и рост от навыка `skinning`, вид уменьшенных динозавров и цвет T-Rex, обновление счётчика НПС в HUD по таймеру после `join_tribe()` — не проверено.

## Этап 90 — стресс-тесты (31.12.2026)
- Что было: волна G, план `docs/PLAN.md:655` — 60 дней (деревни), 800 НПС, динозавры, 10 циклов сейва; `tester`; проверка: без ошибок/утечек; готово — отчёт `tester`.
- Методика: headless (полный `main.tscn`), временный `_check_stress90_tmp.tscn` (удалён вместе с `.gd`/`.uid`, в коммит не идёт), 0 ERROR / 0 WARNING. Ожидание готовности мира (`world_ready=true waited=374`): 81 чанк и пустые `_spawn_queue`/`_spawn_job`/`_spawn_active` в `world_spawner.gd`. Фазы: `days` — 60 дней ускорением `WorldClock.day_length_seconds = 0.5` (значение возвращено); `npc800` — 800 НПС в отдельном контейнере в обход лимитов (120 активных / 400 всего, не в группы); `dinos` — спавн через `DinoManager.apply_spawn()`; `save` — 10 циклов `save_game(3)`→`load_game(3)` (слот 3, `user://saves/slot_3.json`, 66054 байта).
- Строки лога:
```
STRESS90 world_ready=true waited=374
STRESS90 phase=days days=60 frames=8432 avg_ms=7.08 max_ms=138.97 mem_mb=448.0 objects=26646 nodes=16345 orphans=0
STRESS90 phase=npc800 npcs=800 frames=300 avg_ms=28.01 max_ms=2796.99 mem_mb=468.4 objects=29301 nodes=18446 orphans=0
STRESS90 phase=dinos frames=120 avg_ms=7.08 max_ms=17.95 mem_mb=455.6 objects=27186 nodes=16765 orphans=0
STRESS90 dinos_respawn ok=1
STRESS90 phase=save cycles=10 save_len=66054 frames=300 avg_ms=16.59 max_ms=354.98 mem_mb=407.0 objects=10021 nodes=4604 orphans=0
STRESS90 done
```
- Найден и исправлен баг: `autoload/colony_manager.gd` — `SCRIPT ERROR: Trying to cast a freed object` в `_wake_npcs` (:777): каст `parent` из `_sleeping_npcs` выполнялся до проверки `is_instance_valid`; после `load_game` `save_manager.gd:418-428` сносит `saveable`-узлы, ссылка `parent` мертва (спящий НПС при этом жив под менеджером, :763). Исправлено: касты из `_sleeping_npcs`/`_dormant_npcs` переведены на схему Variant → `is_instance_valid` → каст (строки ~111-112, 122-123, 547-548, 637-638, 716-722, 731-732, 783-790, 921-922), в `_prune_sleeping` добавлена чистка `"parent"`. Ревью «можно коммитить» (MINOR: схема продублирована 8 раз; кап `_prune_sleeping` теперь считается по живым записям).
- Вывод: 60 дней (8432 кадра) — avg 7.08 мс, память 448.0 МБ; 800 НПС (вне лимитов игры) — avg 28.01 мс, max 2796.99 мс (кадр спавна 800 инстансов), память 468.4 МБ; динозавры — avg 7.08 мс, max 17.95 мс, respawn ok; 10 циклов сейва — avg 16.59 мс, max 354.98 мс, память 407.0 МБ; orphans 0 на всех фазах.
- Проверено после правки: `--import` 0/0; `--quit-after 300` 0/0; `--quit-after 1200` 0/0 (`WorldSpawner: объектов в загруженных чанках: 2246, чанков: 81`; сводка: превышений бюджета 6, одиночных 6, `prepare 159889 us, place 1046145 us`; `ColonyManager: НПС активно 0/120, всего 0/150`).
- Заметка: волна G — 86–90 закрыты, следующий — 91 (Регресс-набор, `docs/PLAN.md:656`).
- F5: не проверено (сломанных ссылок `parent` после `load_game`, вид не требуется).

## Этап 89 — замеры p99/avg/память (1280×720) (31.12.2026)
- Что было: волна G, план `docs/PLAN.md:654` — старт, деревня, много объектов, пещера; проверка p99 < 16.6 мс, таблица — `docs/HISTORY.md`, раздел 89; `tester`.
- Методика: headless, окно 1280×720, полный `main.tscn` (81 чанк, ~26,6 тыс. объектов); как в `PERF50` — `ColonyManager.set_process(false)`, прогрев 120 кадров, окно 1200 кадров на сценарий, ДВА прогона подряд (в таблице «прогон 1 / прогон 2»). Перед стартом пробы ждём полную готовность мира: 81 чанк и пустые `_spawn_queue`/`_spawn_job`/`_spawn_active` в `world_spawner.gd`. Временные `_check_perf89_tmp.tscn/.gd`, `_check_perf89_probe_tmp.gd`, `_check_perf89_bare_tmp.tscn/.gd` (и `.uid`) удалены, в коммит не идут. Код не менялся.
- Таблица (мс, если не указано):

| Сценарий | avg | p95 | p99 | p99c | max | stalls | mem МБ | objects | nodes |
|---|---|---|---|---|---|---|---|---|---|
| `start` | 7.36 / 7.39 | 11.44 / 11.28 | 20.96 / 21.85 | 18.29 / 17.07 | 169.77 / 131.85 | 5 / 7 | 444.3 | 26625 / 26629 | 16345 |
| `many_objects` (+600 боксов, r=20) | 6.90 / 6.95 | 10.97 / 11.07 | 16.12 / 15.87 | — | 24.16 / 31.64 | 0 | 446.5 | 27260 / 27254 | 16945 |
| `village` (деревня включена) | 6.92 / 6.93 | 10.97 / 11.13 | 17.07 / 15.92 | — | 20.47 / 23.84 | 0 | 444.8 / 444.9 | 26649 / 26647 | 16345 |
| `cave` (`CaveManager.enter_cave()`, замер после повторной готовности мира) | 6.92 / 6.94 | 9.26 / 9.21 | 15.83 / 14.63 | — | 19.49 / 20.45 | 0 | 450.4 | 28640 | 17914 |

- Отдельно bare-замер (пустая сцена без мира, 2000 кадров, тот же движок headless): avg 7.24, p99 9.32, 13 залипаний 80–90 мс — те же залипания есть и БЕЗ мира.
- Вывод: avg 6.9–7.4 мс стабильно; p95 ≤ 11.5 мс во всех сценариях; p99 ≤ 16.6 мс в `many_objects` (15.87–16.12) и `cave` (14.63–15.83); в `village` одно окно 15.92, второе 17.07 (цель в одном из двух прогонов не выполнена); в `start` p99 21–22 мс из-за 5–7 внешних залипаний > 50 мс (они же на пустой сцене; p99 без залипаний `p99c` 17.1–18.3); память 443–450 МБ, орфанов 0.
- Находки (причины прошлых выбросов замера): проба стартовала до полного спавна мира — ждать 81 чанк и пустые `_spawn_queue`/`_spawn_job`/`_spawn_active` в `world_spawner.gd`; `ColonyManager._process` (`_spawn_friend` :247-306) даёт одиночный спайк; после `enter_cave()` телепорт в `CAVE_INTERIOR_ORIGIN` перестраивает 81 чанк и заново спавнит объекты — ждать готовности мира снова.
- Заметка: волна G — 86–90 закрыты, следующий — 91 (Регресс-набор, `docs/PLAN.md:656`).
- F5: F5 не требуется (замеры только headless) — не проверено.

## Этап 88 — бюджеты спавна/чанков (31.12.2026)
- Что было: волна G, план `docs/PLAN.md:653` — `world_spawner.gd:33` (`SPAWN_BUDGET_US 9000`/`CHUNK_BUDGET_US 4000`), объекты ≤ ~2600, время спавна; `coder-hard`; проверка `--quit-after 1200` 0/0; готово — бюджет держится.
- Сделано (1 файл): `modules/world/world_spawner.gd` — `_process` (:203-257) порционный: кадр = `prepare` одного чанка (:218-229) ИЛИ порция `place` (:230-237), не оба; `_spawn_place(job, budget_us = -1, max_count = -1)` (:491-532) — порция по пессимистичной оценке `unit_us = maxi(1, _place_unit_us) * 2`, `count = clampi(budget / unit_us, 1, PLACE_MAX_COUNT)`, проверка бюджета до создания объекта (:506-508) и страховочная после (:532); остаток переносится на следующий кадр через `_spawn_job` (поле :160, `job["index"]`/`next_id`), состав мира и порядок спавна прежние; `_spawn_place_all` (:535-536) — полный проход для `spawn_chunk`; EMA стоимости объекта `_track_place_unit` (:544-548), `_budget_guard_us` (:539-541), `PLACE_MAX_COUNT := 24` (:43, после `MAX_OBJECTS`); счётчики `_budget_over` (:176) и `_budget_over_single` (:178, одиночный объект дороже бюджета — дробить нельзя), сбросы :343, печать `_log_summary` :293-300.
- Не трогали: `SPAWN_BUDGET_US := 9000`, `MAX_OBJECTS := 2600`, `@export` :103-151, `CHUNK_BUDGET_US`, `CHUNKS_PER_FRAME`, `LOAD_RADIUS`/`UNLOAD_RADIUS`; запретные зоны (`Terrain.height_at`, пороги LOD, `RIVERS_ENABLED`, `Environment`/`tonemap_mode`, `RaidManager`, `PEACEFUL_TESTING`, `huts_enabled`, `epoch_manager.gd:16-19`, `project.godot:43-46`) не тронуты.
- Проверено: `--import` 0/0; `--quit-after 300` 0/0 (счётчики эталонные); `--quit-after 1200` 0/0 — объекты 2246 / 81 чанк, `prepare 148636 us, place 1102667 us, превышений бюджета 4, одиночных 7` (было 87 превышений до правок).
- Заметка: ревью «можно коммитить», 1 MINOR (порядок констант) — исправлен, контрольный прогон 0/0. Волна G: 86–88 закрыты, следующий — 89 (Замеры p99/avg/память, `docs/PLAN.md:654`).
- F5: визуально, что мир появляется без «дыр» и в том же составе; p99 — этап 89 — не проверено.

## Этап 87 — LOD и пулы (31.12.2026)
- Что было: волна G, план `docs/PLAN.md:652` — `lod_manager.gd:4-8` (60/66, 45/50); пулы дропа/частиц; `coder-hard`; проверка p99 не растёт; готово — пороги/пулы работают.
- Сделано (5 файлов): `modules/items/dropped_item.gd` — пул дропа: `POOL_LIMIT`, `static var _pool`, `acquire()`/`reactivate()`/`release()`, `_refresh_visual()`, `_released`-гард; в пуле `remove_from_group("items")` (:53), `set_process(false)`, `visible=false`; при взятии — `add_to_group("items")`, сброс `life_time`/`_age`, обновление иконки/количества; очистка в `_exit_tree()`; `modules/projectiles/arrow.gd` — пул стрел (`POOL_LIMIT 24`), `reactivate()`/`release()` с `set_physics_process(false)`/`visible=false`, попадание и истечение через `release()`; `modules/player/player.gd` — `DROPPED_ITEM_SCRIPT` (:16), `_spawn_dropped_item` (:272-283) и `_shoot_bow` (:440-452) берут из пула; `modules/creatures/creature.gd` — LOD-throttle: `FAR_DISTANCE 45` (:35), `FAR_PLAYER_TTL 1.0` (:36), `FAR_ANIM_INTERVAL 0.5` (:37), `_player_ref`/`_far_player_timer`, `_update_far_player_state` (:313-320), `_physics_process` (:277-310) — физика один раз, throttle анимации вдали/в покое (без `_anim.pause()`); `modules/dinosaurs/dino.gd` — то же: `_physics_process` (:130-173), `_update_far_player_state`, `throttle = _far_from_player and not _anim_busy()`, `_dino_anim(delta, throttle)` (:176-184).
- Не трогали: пороги LOD 60/66 и 45/50, `_SCAN_GROUPS` (`lod_manager.gd:4-14`), `Terrain.height_at`, `Environment`/`tonemap_mode`, `RIVERS_ENABLED`, `RaidManager`, `PEACEFUL_TESTING`, `huts_enabled`, `epoch_manager.gd:16-19`, `project.godot:43-46`. Частиц на событие в проекте нет (только погода `autoload/weather.gd`, создаётся один раз) — пул частиц не требовался.
- Проверено: `--import` 0/0; `--quit-after 300` 0/0 (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81, RaidManager 10/10); `--quit-after 1200` 0/0 (orphan/ObjectDB/leaked — 0).
- Заметка: ревью «можно коммитить», 1 MINOR (`creature.gd:337` `_anim.pause()` дёргал анимацию) — исправлен, контрольный прогон 0/0. «Превышений бюджета 87» в логе WorldSpawner — не ошибка. Волна G: 86–87 закрыты, следующий — 88 (Бюджеты спавна/чанков, `docs/PLAN.md:653`).
- F5: подбор дропа после пула, 3+ выстрела, смена сцены, поведение зверей/динозавров вдали — не проверено.

## Этап 86 — общий аудит `optimizer` №1 (31.12.2026)
- Что было: общий аудит №1 (волна G) — горячие пути, память, кэш, дубли; отчёт `docs/audit/86-optimizer.md` (40 строк, 20 пунктов: 1 CRITICAL, 9 MAJOR, 10 MINOR + разделы «Дубли и мёртвый код», «Нарушения инвариантов», «Не трогать (запретные зоны)»); топ-20 закрыт.
- Сделано (10 файлов): `modules/dinosaurs/dino_manager.gd` — `static var _data_consts` + `_dino_consts()`, дубль `BIOME_DENSITY_FALLBACK` удалён; `modules/creatures/creature.gd` — `_anim_clips`/`_anim_missing`/`_anim_ready`/`const ATTACK_CLIPS`; `modules/dinosaurs/dino.gd` — TTL-кэши 750 мс (кандидаты-цели, список динозавров), `_leader_scan_timer`, `_hook_creatures` 10 с + `_hooked_ids` с `is_instance_id_valid` (:589-591), print() удалены; `core/scripts/flora_sway.gd` — `SCAN_SEC := 0.15`, `_target`/`_scan_t`, `rest_now()` (амплитуды/частота/фаза не тронуты); `modules/village/village.gd` — `_npcs_list()`/`_restore_settlers()` через `_npc_cached()`, `_wanderer_cache`/`_has_wanderer()` TTL 1 с, `_npc_cache_ms = -1000` в `_add_resident()` (:420); `modules/world/underwater_population.gd` — `_bind_timer`/`_depth_timer`/`_valid_timer`/`_water_depth` (1 с / 0.2 с / 1 с); `modules/ui/hud.gd` — `NPC_CACHE_TTL = 2.0`, одна проверка таймера, `_npc_cache_timer = NPC_CACHE_TTL` после пересчёта (:908); `modules/world/lod_manager.gd` — `PLAYER_INTERVAL := 1.0`, `_player`/`_player_t`/`_player_node(now)` (пороги 60/66 и 45/50 и `_SCAN_GROUPS` не тронуты); `modules/ui/pause_menu.gd` — `ACTION_TITLES` синхронизирован с `help_panel.gd:4-25`, убраны `map`/`mount`; `modules/save_system/save_manager.gd` — удалена строка `"scene": scene.name` (мёртвый ключ, не читался).
- Не трогали: `Terrain.height_at` (`dino.gd:573`, `creature.gd:288`), пороги/группы LOD, `Environment`/`tonemap_mode`/`reflected_light_source`, `RIVERS_ENABLED`, `epoch_manager.gd:16-19`, `project.godot:43-46`.
- Проверено: `--import` 0/0; `--quit-after 300` 0/0 (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81, RaidManager 10/10); `--quit-after 1200` 0/0 (WorldSpawner 2250 / 81, DinoManager 27 / 12, RaidManager 10/10).
- Заметка: ревью нашло 1 CRITICAL (`hud.gd` — таймер сбрасывался на каждом пропуске, пересчёт HUD не шёл), 1 MAJOR (`dino.gd` — `instance_from_id` на освобождённый объект дал бы ERROR), 1 MINOR (`village.gd` — кэш NPC не инвалидировался при добавлении жителя) — все три исправлены, повторное ревью «можно коммитить». В логе WorldSpawner «превышений бюджета» — не ошибка (бюджет кадра спавна, place 1.14–1.16 с суммарно). Волна G: 86 закрыт, следующий — 87 (LOD и пулы, `docs/PLAN.md:652`).
- F5: поведение HUD/кэшей/динозавров в живой игре — не проверено.

## Этап 85 — меню и пауза (31.12.2026)
- Что было: меню «Новая игра/Продолжить/Загрузить/Настройки/Выход» (Q87) и панель паузы; правка кода в 1 файле — `modules/ui/main_menu.gd`.
- Сделано: поле `var _settings_panel: PauseMenu = null` (:15, `PauseMenu` из `pause_menu.gd:1`, extends CanvasLayer); кнопка «Настройки» перед «Выход» (:175-180, 148×42, `UiTheme.fs(16)`, `pressed.connect(_on_settings_pressed)`); новая `_on_settings_pressed()` (:358-368) — ленивая загрузка `res://modules/ui/pause_menu.tscn`, `instantiate() as PauseMenu`, `add_child`, затем `layer = 50`, затем `_set_open(true)` (перекрывает `layer = 30` из `PauseMenu._ready` и `layer = 40` меню; повторное нажатие второй экземпляр не создаёт); `_hide_menu()` (:371-379) сначала освобождает панель: `_set_open(false)`, `queue_free()`, `_settings_panel = null`, затем `visible = false` + `rig.release_ui(self)` — иначе в мире оставался второй узел группы `"pause_menu"` и перехватывал Esc (MAJOR ревью, исправлено). `_build_ui`, `_start_new_game`, `_on_load_slot_pressed`, `_load_slot`, `_refresh_slot_buttons`, `_on_quit_pressed` не менялись.
- Не трогали: `pause_menu.gd` (кнопки «Продолжить/Сохранить/Выйти из мира/Выйти из игры»; выход в меню — через `reload_current_scene`), `main.tscn`, `project.godot`.
- Проверено: временный `_check_menu_tmp.gd/.tscn` (удалён) — `MENU85: buttons_ok=true slots=3 settings_ok=true layer=50 close_ok=true empty_slot=true skip_ok=true RESULT: PASS` (кнопки «Начать игру»/«Настройки»/«Выход», 3 слота = `SLOT_COUNT`, настройки слоем 50, закрытие, пустой слот → статус «пусто», `skip_menu_once`) и `MENU85B: open_ok=true freed_ok=true group_empty=true RESULT: PASS` (после `_hide_menu` панель освобождена, группа `"pause_menu"` пуста).
- Прогоны: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики: ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81, RaidManager 10/10.
- Заметка: ревью — 1 MAJOR (второй узел группы — исправлено в `_hide_menu`) + MINOR (открывается всё Esc-меню целиком, а не только настройки — так и задумано, панель одна), вердикт «можно коммитить». Волна F (80–85) закрыта; следующий — 86 (аудит `optimizer` общий №1, волна G, `docs/PLAN.md:648`).
- F5: вид кнопки «Настройки» в главном меню, открытие панели поверх меню, Esc-закрытие — не проверено.

## Этап 84 — сохранение/загрузка и миграции (31.12.2026)
- Что было: проверить сохранение всех новых полей (пещеры, динозавры, деревни/репутация, квесты/концовка, эпоха, карта) и миграцию старых сейвов. Код не менялся.
- Проверено: `SAVE_VERSION = 3` (`save_manager.gd:18`); все ключи `save_game` читаются в `load_game` (кроме `scene` и `saved_at/unix` — только UI); `_migrate` :649-667 + `_migrate_foreign_v3` :670-706 идемпотентны, сейв `version = 2` без `foreign_villages` и сейв без `version` грузятся; инвентарь/скиллы/нужды/эффекты — симметрично (`inventory_component.gd:314/326`).
- Тест: временный `_check_save_tmp` — `SAVE84: cycles=10 ok=10 fields_ok=true map_ok=true v2_ok=true v2_fields=true RESULT: PASS`; `--import` 0/0, `--quit-after 300` 0/0 (ItemDB 142, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81).
- Заметка: ревью без диффа — вердикт «этап можно закрывать»; рекомендация на будущее — при отсутствии `version`/`player`/`world`/`static_nodes` считать файл повреждённым (не делалось, чтобы старые сейвы грузились).
- F5: загрузка реальных сейвов после 73–83 — не проверено.

## Этап 83 — настройки игры (30.12.2026)

**Что было.** Правка кода в 1 файле — `modules/ui/pause_menu.gd` (+~170 строк), `project.godot` (строки 43–46 не тронуты) и `main.tscn` не менялись. Секции в `_build_ui` (~:250-293): «Графика» (OptionButton «Качество теней» Выкл/Среднее/Высокое, OptionButton «Сглаживание (MSAA)» Выкл/2x/4x), «Язык» (OptionButton Русский/English), «Управление» (read-only список клавиш всех действий `InputMap`, 22 подписи `ACTION_TITLES` = `game_input.gd:6-28`; перед циклом добавлен `GameInput.ensure_defaults()` :284 — список полный даже вне `main.tscn`). Поля/константы :27–56, :91–93 (`LANG_IDS`, `LANG_NAMES`, `SHADOW_NAMES`, `MSAA_NAMES`, `_shadow_quality`, `_msaa_level`, `_lang`); хелперы `_add_option_row`/`_action_title`/`_action_keys_text` :434-466; обработчики :594-618. Новая `_apply_graphics()` :690-707: гард headless, `current_scene.find_child("Sun", true, false)` (как `world_clock.gd:93`) → `shadow_enabled`, `directional_shadow_max_distance` (420/260); `get_viewport().msaa_3d` (MSAA_DISABLED/2X/4X); вызов в `_ready` :105 после `_apply_display`. Ключи cfg: `video/shadow_quality`, `video/msaa`, `ui/lang` — чтение с дефолтами и clamp (`_load_settings` :738-745), запись (`_save_settings` :750-766, добавлен `cfg.load(SETTINGS_PATH)` перед `set_value`, чтобы не затирать раздел `guide/*`); старые ключи (`controls/*`, `video/fov|fullscreen|vsync|fps_limit`, `audio/*`, `ui/theme`) сохранены. Язык: `load("res://data/loc/loc.gd").set_language(_lang)` (`Loc` — не автозагрузка, статические методы); подписи панели не перерисовываются (`t()` не подключён — Q30/Q88), переключатель меняет только язык в `loc.gd`/cfg. `_apply_volume`/`_apply_audio_buses`/`_apply_display`/`_apply_to_rig` не менялись (звук проверен — работает, Q85 «оставить как есть»); LOD-пороги, `sea_reflection.gd`, `world_gen_config.gd` не затронуты.

**Проверено.** Временный тест `_check_settings_tmp` (удалён вместе с логами): `SET83: sections=["Графика","Язык","Управление"] options=5 cfg_keys=true lang_ok=true graphics_ok=true RESULT: PASS`; `user://settings.cfg` восстановлен (`lang=ru`, `shadow_quality=2`, `msaa=2`, `theme=mint`). `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81, RaidManager 10/10). Ревью: 1 MAJOR (`GameInput.ensure_defaults()` перед списком) + MINOR (`_save_settings` затирал `guide/*`) — оба исправлены; остались MINOR: `ev.as_text()` вместо `HelpPanel.key_text()` для подписей мыши, `LANG_IDS`/`ACTION_TITLES` дублируют `loc.gd:10`/`help_panel.gd`, переключатель языка не перерисовывает подписи (Q30); вердикт «можно коммитить».

**Заметка.** **Волна F: 83 закрыт (30.12.2026, не проверено F5), следующий 84** (сейвы и миграции, `docs/PLAN.md:646`).

**F5.** Не проверено: 83 (вид новых секций «Графика»/«Язык»/«Управление» в панели паузы; применение теней/MSAA на реальном экране).

## Этап 82 — карта и навигация (30.12.2026)

**Что было.** Правка кода в 1 файле — `modules/ui/world_map.gd`: новая `func _refresh_map_objects()` (:527-530) = `_refresh_markers()` + `_refresh_caves()` + `_refresh_dinos()`; `_refresh_map()` (:410-411) теперь `_refresh_map_objects()` + `_refresh_villages()`; `_on_viewport_size_changed` (:533-536) при `_open` вызывает `_refresh_map_objects()` + `_refresh_villages()` (без дублей при resize); прямые вызовы `_refresh_markers()` заменены на `_refresh_map_objects()` в `_refresh_selection` (:755), `_on_delete_pressed` (:822) и `add_waypoint` (:835) — маркеры пещеры и динозавров больше не исчезают при работе с метками. `_refresh_caves()` (~:659): гарды `_map_view`/`CaveManager`, `CaveManager.is_built()`, `CaveManager.get_entrance_pos()`, `_world_to_map`, `_in_map`, маркер 10 px синий `Color(0.35,0.65,0.95)` + `Label` «Пещера» в стиле деревень (`UiTheme.fs(12)`, белый, обводка 0.9/4, `MOUSE_FILTER_IGNORE`), meta `"marker"`. `_refresh_dinos()` (~:685): `get_tree().get_nodes_in_group("dinosaur")`, `Node3D.global_position`, `_in_map`, маркер 6 px оранжевый `Color(0.85,0.45,0.15)`, meta `"marker"`. Туман, waypoints, сейв карты и раскладка не менялись.

**Проверено.** Временный тест `_check_map_tmp` (удалён вместе с логами): `MAP82: built=true cave=true dino_nodes=1 dino_markers=1 markers=3 RESULT: PASS`. `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81, RaidManager 10/10). Ревью: 2 MAJOR исправлены (маркеры пещеры/динозавров исчезали при работе с метками; дубли при resize) через `_refresh_map_objects()`; MINOR — «Пещера» литералом (как прочие подписи карты), `_refresh_caves`/`_refresh_dinos` вызывать только через `_refresh_map_objects`; вердикт «можно коммитить».

**Заметка.** **Волна F: 82 закрыт (30.12.2026, не проверено F5), следующий 83** (настройки игры, `docs/PLAN.md:645`).

**F5.** Не проверено: 82 (вид карты с новыми маркерами на реальном экране; обновление маркеров при открытии карты и resize — `_process` у карты нет).

## Этап 81 — HUD/инвентарь (30.12.2026)

**Что было.** Временный тест `_check_ui_tmp` по спецификации 41.9 (`docs/PLAN.md:412`): 13 панелей × 2 разрешения (1280×720, 1920×1080) — fit, `panel.size <= vp`, видимые Control внутри rect, `font_size >= 12`, скроллы ≤ `vp.y−200`, попарные пересечения HUD/хотбар. Правка кода (1 файл, 2 строки): `modules/ui/hotbar.gd` — долг 40.1 (MINOR), гард `if not is_instance_valid(_player) or _player.inventory == null: return` в `_drop_on_slot` (:318-322) и `_update_selected_label` (:276-283). Тултипы по коду: `inventory_panel.gd:259/561/737/758/778` (`item_tooltip`, stats, причина), у хотбара тултипов нет. Раскладка 41 не менялась.

**Проверено.** `UI: panels=13 fit_ok=13 font_min=12 RESULT: PASS` на обоих разрешениях (13×2 = `fit_ok=26`), пересечений 0; `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81). Временные файлы и логи удалены. Ревью: «можно коммитить», 2 MINOR (не блокируют: `_drop_on_slot` не зовёт `_find_player()` при невалидном `_player`; в fallback-ветке `_update_selected_label` нет подсказки `• 1–9 — выбор слота`).

**Заметка.** Долг 40.1 закрыт; долги 41.4/41.7/41.9–41.11 остаются; тест 41.9 фактически выполнен этапом 81. **Волна F: 81 закрыт (30.12.2026, не проверено F5), следующий 82** (карта и навигация, `docs/PLAN.md:644`).

**F5.** Не проверено: 81 (внешний вид HUD/хотбара/лога после 40–41).

## Этап 80 — обучение (30.12.2026)

**Что было.** 3 файла (1 новый data + 2 скрипта), данные мира не менялись. `data/guide/guide_data.gd` (новый, 31 строка, `extends RefCounted`, без `class_name`): `const INTRO_CARDS: Array[Dictionary]` — 4 карточки `title`/`body`, перенесены дословно из `guide_overlay.gd`; `const HINTS: Dictionary` — 10 ключей (`hint_item`, `hint_craft`, `hint_build`, `hint_fire`, `hint_help`, `hint_needs`, `hint_sleep`, `hint_talk`, `hint_colony`, `hint_trade`), значения `{title, body, seconds: 5.0}`; `get_intro_cards()`, `get_hint(key)`, `get_hints()`. `modules/ui/guide_overlay.gd`: `const INTRO_CARDS` и литеральные тексты 4 подсказок удалены, поле `_guide_data` (:40) и инициализация в `_enter_tree` (:59), вступление берёт `_guide_data.get_intro_cards()` (:187, :205); 11 KEY-констант (:5-15, +`KEY_HELP`/`KEY_NEEDS`/`KEY_SLEEP`/`KEY_TALK`/`KEY_COLONY`/`KEY_TRADE`); хелпер `_show_hint_key(key)` (:244-250 — `get_hint`, пустой → return); `_finish_intro` (:212-217) ставит `_intro_shown = true` и `call_deferred("_show_hint_key", KEY_HELP)` — памятка F1 показывается один раз после вступления; подключено 13 сигналов `Events` (было 8, +5: `needs_changed`, `player_slept`, `npc_talked`, `colony_founded`, `trade_completed`) и 13 disconnect в `_exit_tree`; новые хендлеры (:340-373) с сигнатурами как в `events.gd`; 4 старых хендлера (`item_added`/`recipe_crafted`/`building_placed`/`campfire_lit`) теперь через `_show_hint_key(KEY_*)`; `is_lore_found`, `show_lore_*`, `_on_epoch_changed`, `_unhandled_input`, публичные геттеры не изменены. `modules/ui/help_panel.gd`: `static func multiline()` (:83-107) после 20 строк управления добавляет пустую строку, заголовок «С чего начать» и 10 строк `title — body` из `guide_data.gd`; `single_line()` (для `pause_menu.gd:217`) не тронут.

**Проверено.** Тест (временный, удалён): `GUIDE80: cards=4 hints=10 fields=true empty=true intro=true first=Добро пожаловать в ORIGIN hint_help=true needs=Голод и жажда repeat=Сон sleep=Сон ml_ok=true lines=32 RESULT: PASS`. `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81). Ревью: 3 MINOR (`guide_data.gd:27` лишний `String(key)`, `:23` `-> Array` вместо `-> Array[Dictionary]`, дубль текста `body` карточки 2 и `hint_fire`) — не блокируют, «можно коммитить».

**Заметка.** Q15 (`docs/QUESTIONS.md:25`, карточки вступления — нужны/нет) закрыт по умолчанию: карточки оставлены и переведены в данные. **Волна F: 80 закрыт (30.12.2026, не проверено F5), следующий 81** (HUD/инвентарь после 40–41, `docs/PLAN.md:643`).

**F5.** Не проверено: 80 (показ одноразовых подсказок в игре — голод/жажда, сон, жители, колония, торговля; памятка F1 после вступления и состав F1 с блоком «С чего начать»).

## Этап 79 — лор мира (30.12.2026)

**Что было.** 7 файлов кода, данные не менялись. Геттеры описаний: `autoload/item_db.gd:36` `get_desc(item_id) -> String` (из `get_item().get("desc", "")`), по тому же образцу `autoload/villages_db.gd:37`, `autoload/creature_db.gd:36`, `autoload/races_db.gd:37`; `modules/dinosaurs/dino_manager.gd:452` `get_species_desc(species) -> String` (через `_load_dino_data()`/`get_dinosaurs()`, неизвестный вид → `""`). `modules/ui/guide_overlay.gd`: `static func is_lore_found(card_id: String) -> bool` (:21-31 — читает `user://settings.cfg`, секция `guide`, проверяет quest-ключи `LORE_QUESTS` и `"lore_" + card_id`), `show_lore_card` (:294) теперь ставит `_cfg_set_bool("lore_" + String(card_id), true)` — карточка, показанная из пещеры, тоже считается найденной. `modules/ui/quest_panel.gd` — вкладка журнала «Лор»: `enum Filter { ACTIVE, AVAILABLE, DONE, LORE }` (:13), `FILTER_NAMES` +«Лор» (:15), ветка LORE в `_quests_for_filter` (:300-309, id карточек из `lore_data.gd`), `_get_lore_data()`/`_is_lore_found()` (:326-339), строка списка в `_build_list_row` (:387-403: `✓ ` найдено / `• ` не найдено + `title`, пустой текст при отсутствии), детали в `_refresh_details` (:447 guard, :465-487: `title`, «Найдено»/«Ещё не найдено», `body`, цели/награды/статус/кнопка «Взять» скрыты, при возврате на обычные квесты видимость восстанавливается), поле `_objectives_title` (:25). Уже было: `desc` у всех 142 предметов, 9 зверей, 8 динозавров, 6 деревень, 6 рас, 16 профессий; 4 лор-карточки (`data/lore/lore_data.gd`, поля `id`/`title`/`body`); 9 глав (`chapters_data.gd`); тултип `ui_theme.item_tooltip` брал `desc`.

**Проверено.** Тесты (временные, удалены): `LORE79: cards=true fields=true ids=true desc_api=true dino_desc=true found_before=false tab=true rows=4 quests_rows=1 RESULT: PASS` (вкладка «Лор» = 4 строки, возврат на «Активные» работает, `get_desc`/`get_species_desc` непустые); `LORE79B: before=false after=true tab=true RESULT: PASS` (после `show_lore_card("lore_1")` `is_lore_found` → true). `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81). Ревью: 2 MINOR (отметка из пещеры — исправлено; кэш `ConfigFile` — не блокер), «можно коммитить».

**Заметка.** **Волна E (73–79) закрыта (30.12.2026, не проверено F5); следующий 80** (обучение, волна F, `docs/PLAN.md:642`). Геттеры `get_desc`/`get_species_desc` пока нигде не выводятся, кроме тултипа предмета (`get_item().get("desc")`).

**F5.** Не проверено: 79 (вкладка «Лор» в журнале, отметки ✓/•, `get_desc`/`get_species_desc` в UI).

## Этап 78 — эпохи и прогрессия (30.12.2026)

**Что было.** Код не менялся — этап оказался проверочным: всё уже было реализовано. `data/epochs/epochs_data.gd:17-68` — 4 эпохи (`stone_age`, `tribal`, `bronze_age`, `iron_age`). `autoload/epoch_manager.gd`: `force_epoch` (:251, переключает и эмитит `Events.epoch_changed` ровно один раз; неизвестный id → `false`), `refresh_from_skills` (:218, не понижает ниже `_saved_floor`), `get_save_data` (:268, `{"index":2,"id":"bronze_age"}`) / `load_save_data` (:274, `data.is_empty() → return`), `reset` (:285), `get_missing_for_next` (:346), множители (:134/:146/:151) в пределах clamp; `:16-19` не трогали. `modules/save_system/save_manager.gd`: guard `payload.get("epoch", null)` + `is Dictionary` (:531-533) — старый сейв без `epoch` грузится (`{}` → `stone_age`), `SAVE_VERSION = 3` (:18), `_migrate` (:659-666). `modules/dinosaurs/dino_manager.gd:134` — выбор вида по `biomes`, логики эпох нет: 8 видов, у всех непустые `biomes`, `"era": "all"`. Слушатели `epoch_changed`: `modules/ui/event_log.gd:213`, `modules/ui/guide_overlay.gd:315`. Наград за смену эпохи (XP/предметы) нет — только уведомления (Q100: «как сейчас»).

**Проверено.** Временный тест `_check_78_tmp` (удалён): `EPOCH78: count=true ids=["stone_age","tribal","bronze_age","iron_age"] has=true start=true force=true bad=true save=true load=true old=true mult=true miss=true biomes=true species=8 sig=4 quests=["q17_colony","q5_trade","q7_iron"] RESULT: PASS`; `EPOCH78M: stone_age:1.00/1.00/0.45 · tribal:1.25/0.95/0.55 · bronze_age:1.50/0.90/0.65 · iron_age:1.85/0.85/0.75` (craft_difficulty / trade_buy_mult / trade_sell_rate); `EPOCH78Q: quests=["q17_colony","q5_trade","q7_iron"] ok=true` (`requires_quest` существуют в квестах). `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81).

**Заметка.** **Волна E: 73–78 закрыты, следующий 79** (лор мира, `docs/PLAN.md:638`).

**F5.** Не проверено: 78 (переключение эпох в игре, уведомления, миграция старого сейва из файла — проверено только `load_save_data({})` и `payload`-guard по коду).

## Этап 77 — приручение и спутники (30.12.2026)

**Что было.** Шесть файлов + docs. `data/build/build_data.gd`: новый элемент `&"pen"` («Загон», footprint 2×2, 4.0×1.2×4.0, hp 200, hotkey 0, cost `{"wood": 12, "sticks": 6}`), в `ID_ORDER`; всего 17 элементов стройки. `modules/ui/skills_panel.gd:18`: в `PROF_ICONS` добавлено `"dino_keeping": "dino_egg"` (профессии `taming`/`dino_keeping`/`fishing` уже были в `data/professions/professions_data.gd`). `modules/dinosaurs/dino.gd`: поле `ridden: bool`, константа `TAME_FOE_RADIUS = 11.0`; `_tick_tamed` при `ridden` не следует за хозяином (яйца продолжают тикать через `_tick_tamed_egg`); иначе бой спутника: `_find_tamed_foe` (группы `hostile_creature`/`npc`, враждебность: NPC `is_hostile_now()`, Creature `_is_hostile_now()`, иначе `hostile == true`; исключает `tame_owner` и приручённых, только живые), прицеливание `_face`, укус `_bite_foe` (урон `foe.take_damage(damage, self)`, fallback `needs.damage`, кулдаун `Creature._attack_timer = attack_interval`), не через `_attack(player)`; при приручении (`tame_with_meat`) — `remove_from_group("hostile_creature")`, `add_to_group("friendly_creature")`. `modules/dinosaurs/dino_manager.gd`: `get_save_data()` пишет `"tamed"` в запись динозавра, `_restore_records` при `rec.get("tamed", false)` ставит `tamed`, `tame_owner` (первый узел группы `"player"` или null), `hostile = false`, `_home`, возвращает группы; старые сейвы без ключа грузятся. `core/scripts/game_input.gd`: action `mount` → `KEY_G`. `modules/player/player.gd`: `_mounted_dino` (:47), `_prev_first_person` (:48), `_set_camera_first_person` (:1077-1082, через `_camera_rig`), `_nearest_tamed_dinosaur` (:1096-1121, группа `"dinosaur"`, `tamed`, жив, XZ ≤ 3.5, отсев `_profile == "flyer"` и `abs(dy) > 2.5`), `_try_mount_or_dismount` (:1124-1144: посадка `ridden = true`, `first_person = false`, notice «Верхом»; спешивание `ridden = false`, смещение `(1.5, 0.1, 0)`, возврат прежнего режима камеры, notice «Спешились»; нет цели — `action_failed`), ввод в `_unhandled_input` (action `mount`), флаг `riding` в `_physics_process` (:144-178): движение динозавра `move_horizontal(_smoothed_input, delta, 1.0)`, игрок над ним `+ (0, 1.2, 0)`, `velocity = ZERO`, собственное движение/прыжок/гравитация игрока не выполняются; хвост `_physics_process` (в т.ч. `ui_mode`, `_update_target`) выполняется всегда; авто-спешивание при невалидном/мёртвом динозавре. `camera_rig.gd`, `PEACEFUL_TESTING`, `RaidManager`/осада не менялись.

**Проверено.** Тесты (временные, удалены): `TAME77: save=true restore=true group=true combat=true RESULT: PASS`; `RIDE77: action=true mount=true cam=true moved=true unmount=true RESULT: PASS`; `RANCH77: pen=true count=17 egg=true prof_icon=true RESULT: PASS`. `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0/0; счётчики штатные (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81). Ревью: замечания 2-го захода закрыты (2 CRITICAL + 4 MAJOR).

**Заметка.** В мирном режиме (`PEACEFUL_TESTING = true`) `is_hostile_now()` у NPC/существ всегда false → бой спутника в мирном режиме не запускается (проверяется только при выключенном флаге; в тесте бой проверен через `FakeFoe` с `is_hostile_now() -> true`). **Волна E: 73–77 закрыты, следующий 78** (эпохи и прогрессия, `docs/PLAN.md:637`).

**F5.** Не проверено: 77 (езда верхом, бой спутника, загон, яйца, камера).

## Этап 76 — квесты мира: достижимость 33 квестов (30.12.2026)

**Что было.** Код не менялся — аудит достижимости и тест. `data/quests/quests_data.gd`: 33 квеста, `requires_quests` без битых ссылок; все `giver` (Ур, Крак, Мастер, Тарг, Седой, Гром) — 6 жителей `main.tscn:129-154`; все 15 типов целей (collect, craft, talk, reach, kill, kill_night, trade, build, place, raid_defend, siege_defend, firefight, sleep, colony_fire, teach_fire) обрабатываются в `match` `autoload/quest_manager.gd:194-231`, мёртвых типов нет; kill-цели (deer, mammoth, wolf, raider, raptor) есть в данных; динозавр `raptor` эмитит `Events.creature_killed(&"raptor", killer)` через `modules/creatures/creature.gd:247` (динозавр наследует `Creature`). 4 квеста заблокированы мирным режимом `PEACEFUL_TESTING = true` (`autoload/game_rules.gd:13`, `GameRules.is_quest_blocked(id)` → `quest_manager.gd:477`): `q10_raid`, `q13_night_hunt`, `q14_mammoth`, `q24_siege` — инвариант, не баг. Тематики на месте: деревни q3/q4/q8/q10/q24, охота q6/q13/q14/q20, рыбалка q25/q26, динозавры q27–q33.

**Проверено.** Тест (временный `_check_quests76_tmp`, удалён) — программное прохождение через события `Events.*` с фейковым игроком: `QUESTS76: total=33 passed=29 blocked_peaceful=4 failed=0 RESULT: PASS`; `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0 ERROR / 0 WARNING; счётчики штатные (QuestManager 33, ItemDB 142).

**Заметка.** **Волна E: 73–76 закрыты, следующий 77** (приручение и спутники, `docs/PLAN.md:633`).

**F5.** Не проверено: 76 (прохождение квестов вручную).

## Этап 75 — диалоги и реплики (30.12.2026)

**Что было.** Новый `data/dialogs/dialogs_data.gd` (126 строк, `extends RefCounted`, без `class_name`, instance-методы): `const RACE_GREETS` (6 рас × 3), `RACE_TALKS` (6 × 4), `EPOCH_TALKS` (4 эпохи × 3), `REP_HIGH_GREETS` (2), методы `get_race_greets`, `get_race_talks`, `get_epoch_talks`, `get_rep_high_greets`. `modules/npc/npc.gd`: новые поля `_dialogs: RefCounted`, `_epoch_talk_counter: int`, `_greet_counter: int` (:190-192); `_get_dialogs()` (:1005, ленивая загрузка с null-guard на `load`); `get_greeting()` — порядок веток: friend → angry → ночь → высокая репутация (rep ≥ 60, `_village_rep_id` + `Economy.get_reputation`) → расовое приветствие (`race_id`) → `ROLE_GREET` → `greet`/`greet_neutral` (:1025-1036 блок rep/race, :1037 `ROLE_GREET`); `get_dialog_line()` — реплика по текущей эпохе (`EpochManager.get_current_id()`) каждый 3-й вызов (:1049-1055), иначе прежняя логика по часу; `get_small_talk()` — расовые реплики добавляются в пул `lines` через типизированный `Array[String]` + `append` (:1072-1078 и :1154-1156), индекс и каждый 3-й `PERIOD_TALK` не менялись. Причина порядка: у всех 6 `foreign_*` НПС `role = "head"`, и `ROLE_GREET["head"]` перекрывала расику — блок rep/race поднят выше `ROLE_GREET` (решение по умолчанию). «Спросить о деревне» (51.5) уже был реализован ранее: `modules/ui/dialog_panel.gd:273` кнопка, `:415` `_village_line` («Деревня: … Жителей: … Стража: … Репутация: …»), код не менялся.

**Проверено.** Тест `_check_dialog75_tmp` (временный, удалён): `DIALOG75: data=true race=true role_head=true race_greet=true epoch_talk=true race_talk=true RESULT: PASS`; `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0 ERROR / 0 WARNING; счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81).

**Заметка.** **Волна E: 73–75 закрыты, следующий 76** (квесты мира, `docs/PLAN.md:632`).

**F5.** Не проверено: 75 (новые реплики в диалоге).

## Этап 74 — концовки: 3 ветки финала (30.12.2026)

**Что было.** Новый `data/endings/endings_data.gd` (`extends RefCounted`, без `class_name`, instance-методы): `const ENDINGS` — 3 концовки `return_home`, `stay_past`, `reconcile_tribes` (`main=true` только у последней), поля `id/title/subtitle/body/main`; методы `get_endings()`, `get_ending(id)`, `get_main_ending_id()`, `has_ending(id)`; id совпадают с `choices` квеста `q33_final_choice`. `autoload/events.gd:119` — `signal ending_reached(ending_id: String)`. `autoload/quest_manager.gd`: `:43` `var _ending: String = ""`; `:359-369` `_is_valid_ending(ending_id) -> bool` (id из `choices` квеста `q33_final_choice`); `:372-379` `choose_ending(ending_id) -> bool` (уже выбран → false, невалидный → false, иначе set + `Events.ending_reached.emit`); `:382-387` `get_ending()` / `has_ending()`; `:1077` ключ `"ending"` в `get_save_data()`; `:1110-1111` чтение с валидацией в `load_save_data()`; `:1122` `_ending = ""` в `reset_for_new_world()`. Награды/прогресс/`complete_quest` не менялись; старые сейвы без `"ending"` → `""`. `modules/ui/dialog_panel.gd`: `const ENDING_QUEST_ID = "q33_final_choice"`, поле `_endings`; в `_refresh_quests` после списка квестов при сданном `q33_final_choice` и `not QuestManager.has_ending()` — блок 3 кнопок `★ name` с обработчиком `_on_ending_choice_pressed.bind(id)`; `_on_ending_choice_pressed` → `choose_ending(id)` → `Events.notice.emit("Выбран финал: …")` → `_refresh(false)`; хелперы `_ending_title`, `_get_endings` (ленивая загрузка `res://data/endings/endings_data.gd`, null-guard). Новые `modules/ui/ending_screen.gd` (без `class_name`, `extends CanvasLayer`; `layer=40`, группа `"ending_screen"`, `visible=false`, `_build_ui()` по образцу `help_panel.gd`: dim 0.55 → Center → Panel min 720 → VBox: заголовок fs(28), подзаголовок, Scroll 620×420 с текстом эпилога fs(16), кнопка «Продолжить», footer «Esc — закрыть»; подписка на `Events.ending_reached`; `_on_ending_reached` берёт `title/subtitle/body` из `endings_data`, фолбэк `{"title": ending_id}`; `Audio.play(&"level_up", -6.0)`; Esc закрывает) и тонкая сцена `modules/ui/ending_screen.tscn` (6 строк, как `help_panel.tscn`). `main.tscn`: `[ext_resource type="PackedScene" path="res://modules/ui/ending_screen.tscn" id="33_ending"]` (:33) и `[node name="EndingScreen" parent="." instance=ExtResource("33_ending")]` (:360-361).

**Проверено.** Тесты (временные, удалены): `END74: api=3/3 bad=false dup=false save=true emit=true RESULT: PASS`; `CHOICE74: choices=3 load=true choose=true once=true has=true get=true endings=true RESULT: PASS`; `ENDSCREEN74: hidden=true shown=true title_ok=true body_ok=true RESULT: PASS`; `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0 ERROR / 0 WARNING; счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2250 / 81).

**Заметка.** `choices` квеста `q33_final_choice` теперь читаются (валидация финала). **Волна E: 73–74 закрыты, следующий 75** (диалоги и реплики, `docs/PLAN.md:631`).

**F5.** Не проверено: 74 (показ экрана финала и кнопок выбора в диалоге).

## Этап 73 — основной сюжет: 9 глав (30.12.2026)

**Что было.** Новый `data/lore/chapters_data.gd` (`extends RefCounted`, без `class_name`, instance-методы): `const CHAPTERS` — 9 глав (`ch1..ch9`, поля `number` 1..9, `id`, `title`, `summary`, `quests`), методы `get_chapters()`, `get_chapter(id)`, `get_chapter_for_quest(quest_id)`. Главы: ch1 «Пробуждение» (9 квестов: `q15_first_friend`, `q18_flint`, `q19_tools`, `q20_hunter`, `q22_tea`, `q23_vest`, `q1_fire`, `q2_crafts`, `q16_first_fire`), ch2 «Огонь и племя» (7: `q3_village`, `q21_lamp`, `q25_first_fish`, `q26_fish_supply`, `q17_colony`, `q11_night_fire`, `q12_sleep`), ch3 «Племя и соседи» (5: `q4_supplies`, `q5_trade`, `q6_hunt`, `q10_raid`, `q8_defence`), ch4 «Ночной мир» (3: `q13_night_hunt`, `q14_mammoth`, `q24_siege`), ch5 «Железо и цивилизация» (2: `q7_iron`, `q9_civilization`), ch6 «След гиганта» (4: `q27_giant_track`, `q28_find_nest`, `q29_get_egg`, `q30_bone_trophy`), ch7 «Хозяева ночи» (`q31_survive_night`), ch8 «Примирение» (`q32_make_peace`), ch9 «Последний выбор» (`q33_final_choice`). Все 33 квеста разложены ровно по одной главе; `requires_quests` не требуют квестов из поздних глав (проверено ревью); `data/quests/quests_data.gd` не менялся (26 старых квестов не тронуты). `modules/ui/quest_panel.gd`: поле `_chapters: RefCounted` (:35), ленивая `_get_chapters()` (:390-393, `load` `res://data/lore/chapters_data.gd`, как в `guide_overlay.gd:217-220`), в `_refresh_details()` к тексту «Выдаёт: … · Эпоха: …» дописывается «  ·  Глава N: Название» только при непустом `get_chapter_for_quest(_selected)` (:421-423); null-guard на `load` (по MINOR ревью).

**Проверено.** Тест `_check_chapters73_tmp` (удалён): `CH73: chapters=9 quests=33 all_exist=true ch9=true missing_ok=true panel_ok=true RESULT: PASS`; `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0 ERROR / 0 WARNING; счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81). Ревью: можно коммитить; MINOR — null-guard на `load` (исправлен); NIT — `get_chapters()` без `duplicate()` (общий стиль проекта).

**Заметка.** `q33_final_choice` несёт `choices` (`return_home`/`stay_past`/`reconcile_tribes`), но никто их не читает — это этап 74 (концовки, `data/endings/`). **Волна E (73–79) начата, следующий 74** (концовки 3 ветки, `docs/PLAN.md:630`).

**F5.** Не проверено: 73 (вид главы в журнале квестов).

## Этап 72 — музыка, эмбиент и микшер (30.12.2026)

**Что было.** Код не менялся — только проверка и тест. `autoload/audio.gd:42` `MUSIC_DB -14.0`, `:44` `AMBIENT_DB -18.0`, `:43` `AMBIENT_KEYS = amb_wind/amb_birds/amb_night/amb_rain`; `:66-67` `_ready` → `_ensure_bus("Music")`, `_ensure_bus("SFX")` (`:416`, send → Master); `:74-76` `_setup_music`/`_setup_ambient`/`refresh_atmosphere`; `:161` `get_stream(key, looped=true)` ставит `AudioStreamOggVorbis.loop = true` (музыка и эмбиент зациклены в рантайме, в `.import` `loop=false`); `:285` `play_music` (кроссфейд MusicA/MusicB), `:309` `stop_music`, `:316` `set_ambient`, `:351/:371` `refresh_atmosphere` (дождь→`amb_rain`, ночь→`amb_night`, иначе `amb_birds`/`amb_wind`; музыка `music_night`/`music_day`), раз в 1 с в `_process` и по `night_began`/`day_began`. Микшер — `modules/ui/pause_menu.gd:139/144/149` ползунки «Громкость» (Master), «Музыка» (`_music`), «Эффекты» (`_sfx`); `:519-527` `_apply_volume` (Master), `:530-540` `_apply_audio_buses` (шины Music/SFX), `:571-573/:590-592` сохранение в ConfigFile `audio/{volume,music,sfx}`. Файлы: `assets/audio/music/music_day.ogg`, `music_night.ogg` + README; `assets/audio/sfx/amb_wind.wav`, `amb_birds.ogg`, `amb_night.wav`, `amb_rain.ogg`.

**Проверено.** Тест `_check_audio72_tmp` (удалён): `AUDIO72: buses=3/3 send=true music=2/2 loop=true amb=4/4 db=true slider=true call=true RESULT: PASS` (ползунки проверены через реальный `PauseMenu`: 40→Music, 30→SFX, 70→Master, значения восстановлены); `--quit-after 300` 0 ERROR / 0 WARNING / 0 SHADER, счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81). Ревью: CRITICAL/MAJOR нет — можно закрывать; MINOR — `amb_wind` недостижим (после `amb_birds`), NIT — Master мьютится при ≤0.5%, а Music/SFX −80 дБ. Q84 (2 трека + эмбиент, без боя/пещеры) и Q85 (ползунки оставить) — внесены.

**Заметка.** Код уже покрывал всё (шины, зацикливание, кроссфейд, ползунки), правок не было. **Волна D (70–72) закрыта, следующий 73** (основной сюжет, `docs/PLAN.md:629`).

**F5.** Не проверено: 72 (громкость и слышимость музыки/эмбиента регуляторами).

## Этап 71 — звуки событий и интерфейса (30.12.2026)

**Что было.** Код не менялся — только проверка покрытия ключей и тест. Подписки `autoload/audio.gd:77-88` (12 Events) → ключи `:429-467`: `recipe_crafted`→`craft`, `building_placed`→`build`, `resource_gathered`→`resource_sound(id)` (`wood`→`hit_wood`, `stone`/`small_stone`/`*_ore`/`clay`/`flint`→`hit_stone`, иначе `pickup`), `campfire_lit`→`fire_ignite`, `trade_completed`→`coins`, `tool_broken`→`tool_break`, `quest_completed`→`quest_done`, `quest_accepted`→`quest_accept`, `skill_level_changed`→`level_up`, `npc_talked`→`npc_talk` (5 вариантов `npc_talk`+`_1..4`); `night_began`/`day_began`→`refresh_atmosphere()` без звука (в этап 71 не входят). Клик/наведение UI — глобально через `modules/ui/ui_theme.gd:372` (`ui_click`, `ui_rollover`); двери/удары/добыча/питьё/стрелы — прямыми `Audio.play` (`player.gd`, `resource_node.gd`, `block.gd`, `build_piece.gd`, `mechanism.gd`, `water_source.gd`, `arrow.gd`). Файлы есть для всех ключей (`assets/audio/sfx/`): `craft`, `build`, `coins_1/2`, `fire_ignite`, `quests/quest_done`+`quest_accept`, `player/level_up`+`tool_break`+`eat`+`chop_tree`+`drink`, `npc/npc_talk`+`_1..4`, `ui_click_1..5`, `ui_rollover_1..3`, `hit_wood`, `hit_stone`, `hit_flesh*`, `door_open_1..2`, `door_close_1..4`, `weapons/arrow_hit`+`bow_shot`, `campfire/campfire_loop`, `pickup_1/2`.

**Проверено.** Тест `_check_audio71_tmp` (удалён): `AUDIO71: keys=22/22 subs=10/10 npc_variants=5 bad=[] RESULT: PASS`; `--quit-after 300` 0 ERROR / 0 WARNING / 0 SHADER, счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81).

**Заметка.** Код уже покрывал все ключи, правок не было. Волна D: 70–71 закрыты, следующий 72 (музыка/эмбиент/микшер).

**F5.** Не проверено: 71 (слышимость звуков событий/интерфейса).

## Этап 70 — звуки динозавров и реплик НПС (30.12.2026)

**Что было.** Код не менялся: `modules/creatures/creature.gd:415` `_sound_key` = species, `autoload/audio.gd` уже ищет ключ и варианты. Скачаны 8 CC0 OGG (OGA, автор rubberduck) в `assets/audio/sfx/`: `tyrannosaurus.ogg`, `triceratops.ogg`, `stegosaurus.ogg`, `brachiosaurus.ogg`, `parasaurolophus.ogg`, `raptor.ogg`, `compsognathus.ogg`, `pteranodon.ogg` — 8/8 видов динозавров озвучены (в плане «7 видов» — факт 8/8). Реплики НПС: 4 новых OGG в `assets/audio/sfx/npc/` — `npc_talk_1..4.ogg` (вместе с `npc_talk.ogg` = 5 вариантов, `Audio.variant_count` = 5, `MAX_VARIANTS` 16). 12 `.import` (oggvorbis, loop=false) созданы `--import`; `assets/audio/SOURCES.txt` дописан блок «Этап 70 — динозавры и реплики НПС» (CC0 1.0, OGA `80-cc0-creature-sfx` / `80-cc0-creature-sfx-2`); `assets/audio/sfx/README.txt` — `npc_talk_1..4` в «ГОТОВО».

**Проверено.** Тест `_check_audio_tmp` (удалён): `AUDIO70: dino=8/8 npc_variants=5/5 streams=true bad=[] autoload=true play=true RESULT: PASS`; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246–2250 / 81).

**Заметка (ревью).** Можно коммитить; MINOR — опечатка `creture` в URL `SOURCES.txt` (исправлена), `npc_talk` в «ЖДЁТ ФАЙЛОВ» README (исправлено). Волна D начата, следующий 71 (звуки событий/интерфейса).

**F5.** Не проверено: 70 (слышимость звуков динозавров и реплик НПС).

## Этап 69 — сверка шейдеров (30.12.2026)

**Что было.** Правок кода не было — только сверка шейдеров и прогоны. Подтверждено: `core/shaders/sea.gdshader:2` — `specular_schlick_ggx` (дефолты 1.0/0.0/0.0), море — `modules/world/sea_reflection.gd:37-38` `reflection_strength 0.85`, `water_specular 0.12` (`main.tscn:28`, `Mat_sea`); река — `modules/world/terrain.gd:541-543` `water_roughness 0.12`, `water_specular 0.55`, `reflection_strength 0.0`; `core/shaders/terrain.gdshader:29` `pbr_strength 0.85` = `terrain.gd:511`; `core/shaders/flora_wind.gdshader:43/45` ROUGHNESS 1.0 / SPECULAR 0.0 (amp 0.015, freq 1.1, height 5.0); `core/shaders/caveman_anim.gdshader:89/91` ROUGHNESS 1.0 / SPECULAR 0.0; ночь (`autoload/world_clock.gd:388-396`) и пещера (`modules/caves/cave_manager.gd`) — без шейдеров (Environment/OmniLight). Расхождений нет, инвариант 9 (блики только по исключению) соблюдён.

**Проверено.** `--import` 0 ERROR / 0 WARNING / 0 SHADER; `--quit-after 300` 0 ERROR / 0 WARNING, 0 строк SHADER; счётчики без изменений (WorldSpawner 2250/81).

**Заметка.** Волна C закрыта (64–69), следующий 70 (звуки динозавров и пещерных жителей).

**F5.** Не проверено: 69 (сверка шейдеров — код не менялся).

## Этап 68 — иконки новых предметов (30.12.2026)

**Что было.** В `assets/ui/icons/` 9 новых PNG 64×64 RGBA (процедурные, PowerShell System.Drawing, палитра по `_icon_color`): `leaf`, `fiber`, `dino_hide`, `dino_bone`, `dino_egg`, `dino_tooth`, `dino_feather`, `seaweed`, `shell` + 9 `.import` (как у существующих: mode 0, mipmaps off, detect_3d 1); CC0 на OGA не найдены, CC-BY не брали; `assets/ui/icons/README.txt` — +1 строка. `modules/ui/ui_theme.gd` не менялся. Итого 142 PNG (было 133, 9 заглушек закрыты), покрытие 100% (Q81).

**Проверено.** Тест `_check_icons_tmp` (удалён, `_check_icons_tmp.gd.uid` удалён): `ICONS68: items=142 png=142 stubs=0 new=9/9 size64=true bad_icon=0 RESULT: PASS`; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики без изменений.

**Заметка (ревью).** Можно коммитить; `_check_icons_tmp.gd.uid` удалён.

**F5.** Не проверено: 68 (вид иконок в UI).

## Этап 67 — текстуры и материалы (30.12.2026)

**Что было.** Скачаны 3 CC0-набора Poly Haven (1K JPG) в `assets/textures/`: `cave_*` ← `rock_face_04`, `plank_*` ← `wood_planks`, `hide_*` ← `brown_leather` (albedo/normal/rough/ao, 12 файлов); `assets/textures/SOURCES.txt` создан (новые ключи с id; существующие grass/sand/dirt/stone/bark/snow — Poly Haven, leaves/needles — ambientCG, decor_grass — OGA, caveman — пользователь). `.import` (14 файлов): `mipmaps/generate=true`, `compress/high_quality=true`, у 4 нормалей `compress/normal_map=1` (`caveman_albedo.png`, `dirt_normal.jpg`, `cave_normal`, `plank_normal`, `hide_normal`); дополнительно `decor_grass_01..03.png.import` → `high_quality=true`. Код: `modules/caves/cave_manager.gd:185-193` `_make_stone_mat` — после `make_matte` `SurfaceTextures.apply_to_material(mat, "cave", 2.0, 2.0, 0.8, color.lightened(0.35))`, откат `make_matte`; `modules/build/build_piece.gd:54-55` — для `plank_wall`/`plank_door_wall`/`door`/`ceiling`/`stairs`/`roof` → `apply_to_material(_mat, "plank", 2.0, 1.5, 0.8, color)` (каменные `foundation`/`wall`/`brick_*` — без текстуры); `core/scripts/beast_visual.gd:170,181` — для `is_dino` в обеих ветках после `_copy_matte` → `apply_to_material(..., "hide", 1.5, 1.5, 0.7, albedo_color)`; `core/scripts/surface_textures.gd` не менялся, `MATTE_KEYS` не тронут — ключи `cave`/`plank`/`hide` идут matte-путём (без бликов), `pbr_strength 0.85` в `terrain.gdshader` не тронут.

**Проверено.** Тест `_check_tex_tmp` (удалён): `TEX67: keys=3/3 albedo=3/3 normal=3/3 matte=3/3 apply=true plank_piece=true stone_plain=true RESULT: PASS`; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики без изменений (WorldSpawner 2246–2250 / 81 — диапазон, 2246/2250 зависят от тайминга `keep_clear`).

**Заметка (ревью).** Блокеров нет; MINOR — `plank` не на всех деревянных деталях (`wall`/`pillar`/`workbench`/`bed` без текстуры — намеренно только «досочные»), `body_color` динозаврам не применялся и раньше (не регрессия), формат `SOURCES.txt`.

**F5.** Не проверено: 67 (вид пещеры/досок/динозавров, тинт текстуры пещеры, читаемость планок).

## Этап 66 — модели станций и светильников (30.12.2026)

**Что было.** 10 CC0-моделей poly.pizza скачаны в `assets/models/props/`: `workbench.glb` (Workbench, Kenney), `jewel_bench.glb` (Workbench Anvil, Kenney), `snare.glb` (Bear Trap, Quaternius), `chicken_coop.glb` (ChickenCoop, Quaternius), `smelter.glb` (Blacksmith, Quaternius), `torch.glb` (Torch, Quaternius), `kitchen.glb` (Cauldron, Quaternius), `alchemy_table.glb` (Magic cauldron, Armory_3D), `stone_lamp.glb` (Street Light, Quaternius), `tanning_rack.glb` (Towel Rack, Quaternius); `assets/models/SOURCES.txt` дописан (авторы/URL/CC0 1.0). `modules/building/station_prop.gd` — `MODEL_FILES` (7 станций, без `loom`), `_add_model(visual, kind, target_height, by_width := false)` (load PackedScene, null-guard и `raw.free()` при не-Node3D, `instantiate`, `make_matte` на MeshInstance3D, масштаб по AABB или по ширине при `by_width` (`k = target_height / maxf(maxf(box.size.x, box.size.z), 0.001)`), низ в 0, holder `Node3D` «Model» с `set_meta("model_source", file)`, мешам мета `model_mesh` — `surface_textures.gd` `_auto_one` их пропускает, поле `_model_height`), хелперы `_add_fire_cone`/`_model_bounds`/`_add_snare_area` и флажок `Vector3(0, _model_height + 0.03, 0.28)` с метой `model_mesh`, откат на примитивы, `_add_collision_box` сохранены; `workbench.gd` `_collect_mats` рекурсивный (корень + `find_children`, `material_override`/`surface_override_material`); `torch.gd` `_make_material` без параметра `roughness`; высота пламени `torch.gd`/`stone_lamp.gd` от `_model_height` (`top_y = 1.62 if _model_height <= 0.0 else _model_height + 0.12`, `flame_y = 0.42 if _model_height <= 0.0 else _model_height + 0.08`). `workbench.gd:146` — `workbench.glb` (коллизия 2.2×1.9×1.3 сохранена); `torch.gd:119` — `torch.glb`; `stone_lamp.gd:150` — `stone_lamp.glb` (`_flame`/`OmniLight3D`/`CylinderShape3D` на месте). Целевые высоты (низ в 0): tanning 1.1, kitchen 1.0, alchemy 1.1, jewel 0.95, smelter 1.4, coop 1.25, workbench 0.95, torch 1.1, stone_lamp 1.2; `snare` — по ширине (`by_width`, 1.0): 0.84×1.0×0.19 при коллизии 1.0×0.1×0.5. `loom` — CC0-модель не найдена (поиск loom/spinning wheel/weaving), остаётся на примитивах (запасной вариант плана). `weapon_visual.gd` (уже на `.glb`, кроме `crude_axe` → `axe_low.fbx`), `dropped_item.gd` (билборд-иконка, план 40.5), `resource_node.gd` (`stone`/`iron_ore` на `rocks.fbx`) и `build_piece.gd` (примитивы) не менялись — дроп и руда в этапе не менялись.

**Проверено.** Тест `_check_models66_tmp` (удалён): `MODELS66: stations=8/8 all_built=11/11 models=10/10 fallback_loom=true collision=11/11 auto_skip=true snare_ok=true RESULT: PASS`, `SNARE66: x=0.844 z=1.000 y=0.190`; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, RacesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246/81; временные удалены.

**Заметка (ревью).** Ревью в работе.

**F5.** Не проверено: 66. Волна C: 64–66 закрыты, следующий 67 (текстуры и материалы).

## Этап 65 — модели пещерных людей и НПС (30.12.2026)

**Что было.** `data/races/races_data.gd` — у 6 рас добавлено поле `"accessory"` (`marsh` → `reeds`, `mountain` → `horns`, `forest` → `leaves`, `coast` → `shells`, `cave` → `bones`, `deep_cave` → `skull`; строки :21,32,43,54,65,76) и строка о поле в шапке-описании расы. `autoload/races_db.gd` — `get_accessory(race_id) -> String` рядом с `get_clothes_tint` (дефолт `""`). `core/scripts/humanoid_visual.gd` — `build_caveman(parent, scale_factor, skin_tint, clothes_tint, accessory := "")` (5-й параметр с дефолтом), `_build_accessory(root, accessory)` вызывается до `parent.add_child(root)` в обеих ветках (скрипт и fallback), holder `"Accessory_" + accessory` + `set_meta("accessory", accessory)`, allow-list 6 имён (иное/пустое — без узла), процедурные меши через `_material`/`_add_box`/`_add_sphere` (reeds 4 меша, horns 4, leaves 3, shells 3, bones 6, skull 3), аксессуар в локальных координатах root. `modules/npc/npc.gd` — `_race_accessory()` → `RacesDB.get_accessory(race_id)`, вызов `build_caveman(..., _race_accessory())` (свои НПС с `race_id == ""` получают пустой аксессуар, поведение не изменилось).

**Проверено.** Тест `_check_npc_models_tmp`: `RACEMODELS: races=6/6 accessories=6/6 unique=6/6 empty_ok=true RESULT: PASS` (мешей: marsh 4, mountain 4, forest 3, coast 3, cave 6, deep_cave 3; `meta ok`; пустой `""` — узла аксессуара нет), 0 ERROR/0 WARNING; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, RacesDB 6, VillagesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246/81; временные удалены.

**Заметка (ревью).** «Можно коммитить»; MINOR — шапка `races_data.gd` без `accessory` (исправлено в этом же этапе). Материалы аксессуаров без кэша — не критично; аксессуар статичен (не анимируется с головой) — оставить; посторонние файлы в коммит не добавлять.

**F5.** Не проверено: 65.

## Этап 64 — модели динозавров (30.12.2026)

**Что было.** `core/scripts/beast_visual.gd`: `MODEL_FILES` — `brachiosaurus` → `apatosaurus.fbx` (:25), `compsognathus` → `raptor.fbx` (:29); `MODEL_ANIM` для `brachiosaurus` (`Apatosaurus_*`) и `compsognathus` (`Velociraptor_*`) (:60-61); масштабирование динозавров приведено к `MODEL_HEIGHTS` (`inst.scale` по факту AABB, все 7 видов с файлом), `MODEL_HEIGHTS["brachiosaurus"]` = 11.01 (AABB apatosaurus 11.011), `compsognathus` 6.075 → 0.7. `assets/models/dinosaurs/SOURCES.txt` — `apatosaurus.fbx` привязан к `brachiosaurus`, `raptor.fbx` переиспользован для `compsognathus` (масштаб до `MODEL_HEIGHTS`); без файла остался только `pteranodon`. `pteranodon`: CC0-птерозавра нет (poly.pizza: Pterablocktyls — CC-BY 3.0, не берём; CC0 Dragon/Birb Quaternius — не птерозавры; OGA Low Spec Pterosaur — только `.blend`), оставлен на процедурной заглушке; нужна модель от пользователя — Q102 в `docs/QUESTIONS.md`. `data/dinosaurs/dinosaurs_data.gd:65` — `"height"` у `brachiosaurus` 6.0 → 11.01 (MINOR ревью, исправлено 30.12.2026).

**Проверено.** Тест `_check_dino_models_tmp`: `DINOMODELS: files=7/8 built=8/8 fallback=1 scaled=7 RESULT: PASS` (высоты: triceratops 8.900, stegosaurus 10.500, brachiosaurus 11.010, parasaurolophus 5.760, raptor 6.080, tyrannosaurus 14.680, compsognathus 0.700, pteranodon fallback 1.80), 0 ERROR/0 WARNING; `material is null` — артефакт dummy-рендера теста, в `--quit-after 300`/`--import` его нет; `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; счётчики ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246/81; временные удалены.

**Заметка (ревью).** «Можно коммитить»; MINOR — `data/dinosaurs/dinosaurs_data.gd:65` height `brachiosaurus` 6.0 → 11.01.

**F5.** Не проверено: 64.

## Этап 63 — биомы и плотность (30.12.2026)

**Что было.** Этап закрыт аудитом и замерами, код не менялся. Аудит `docs/audit/63-optimizer.md` (48 строк): таблица 8 биомов (water/river/sand/snow/stone/forest/dirt/grass) — звери, динозавры, деревья, трава/цветы, прочее. Пустые биомы: `water` (спавн запрещён), `river` (недостижим — `RIVERS_ENABLED=false`, `world_gen_config.gd:31`), `snow` (ни зверей, ни динозавров; только dead_tree и трава 0.15 недостижима: `MAX_HEIGHT 11 < SNOW_HEIGHT 20`); у `sand` нет зверей (3 динозавра + пальмы). Реки выключены (мёртвые записи в `ground_decor.gd:12,18`, `world_map.gd:27`, `terrain.gd:37,61`, `terrain_chunk.gd`); деревни выключены (`VILLAGES_ENABLED=false`), хижины чужих не строятся (`hut_offsets` пуст, Q101); `WORLD_TYPES`/`world_type` — мёртвая настройка (не влияет на генерацию). Замечания: P0 — 1 (`dino_manager.gd:500-506,542`: `load()`+`get_script_constant_map()` на каждую попытку в цикле 200); P1 — 5 (`world_spawner.gd:990-1000` 25 `biome_at` на чанк; `ground_decor.gd:188-202` до ~4000 сэмплов/чанк; `terrain_chunk.gd:226-240` повторный `height_at` 256 клеток; дубль `GRASS_BIOME_DENSITY`/`FLOWER_BIOME_DENSITY` в `ground_decor.gd:5-19` и `world_spawner.gd:43-56`; дубль `BIOME_DENSITY_FALLBACK` в `dino_manager.gd:30-35`); P2 — 5 (`terrain.gd:375-376`, `ground_decor.gd:11,12,18`, `world_spawner.gd:771`, дубль `_random_meadow` `raid_manager.gd:618-655`/`dino_manager.gd:517-571`, трава двумя системами `world_spawner.gd:452`/`ground_decor.gd:178`). Не применять без решения.

**Проверено.** `--quit-after 1200` 0 ERROR/0 WARNING (18.6 с), счётчики как выше (WorldSpawner 2246/81, DinoManager 27/гнёзд 12).

**Заметка.** Волна B (58–63) закрыта. Правки по замечаниям — только по слову пользователя.

**F5.** Не проверено: 63.

## Этап 62 — ночь и свет (30.12.2026)

**Что было.** `autoload/world_clock.gd:381` — ночной «лунный» свет `_sun_base_energy * (0.12 + 0.88 * day_factor)` (было 0.06/0.94); `:398-406` — в `_apply_lighting` при `CaveManager.is_inside()` (`get_node_or_null("/root/CaveManager")`): `_sun.light_energy = 0.0`, `_env.ambient_light_energy *= 0.12`; вне пещеры штатно. `modules/caves/cave_manager.gd:310-324` — 3 `OmniLight3D` `CaveLight1..3` в `_build_interior` через `_add_omni_light` (`Color(1.0,0.72,0.45)`, energy 1.2/0.9/0.8, range 5.5/5.0/4.5, y=2.1, shadow off, дети `Interior`). `autoload/weather.gd:60-68` — `_update_cave_hide()`: `_rain/_snow.visible = not is_inside`. Значения: ночь amb 0.200 sun 0.150; день 0.420 / 1.250; пещера amb 0.050 sun 0.000 lights=3; возврат 0.420.

**Проверено.** `NIGHT: night=(true amb=0.200 sun=0.150) day=(amb=0.420 sun=1.250) cave=(amb=0.050 sun=0.000 lights=3) rest=0.420 ... torch=true lamp=true RESULT: PASS`; временные удалены; `--import` 0/0; `--quit-after 300` 0/0; `--quit-after 1200` 0/0 (18.6 с); счётчики ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, DinoManager 27/12, WorldSpawner 2246/81; автозагрузок 22.

**Заметка (ревью).** «Можно коммитить»; MINOR: задержка до 0.1 с на вход/выход из пещеры (тик 10 Гц); `_host != null` guard в погоде.

**F5.** Не проверено: 62.

## Этап 61 — погода (30.12.2026)

**Что было.** Код этапа уже был в проекте (этап 6 / 35) — этап закрыт проверкой тестом, код не менялся. `autoload/weather.gd` + `data/weather/weather_data.gd`: типы `clear/rain/snow/fog/wind`, таймер смены 35–90 с, `set_weather`, `get_text`/`get_full_text`, `reset_for_new_world`; частицы `GPUParticles3D` у камеры (дождь 260 / снег 220, в headless не создаются); туман `_apply_env` (fog 0.25/0.3, rain 0.6/0.7); намокание этапа 35 (`wetness` 20/75 с → `Terrain.set_wetness`); `audio.gd:351 refresh_atmosphere` → `amb_rain`; `_find_env` ищет `WorldEnvironment` по имени (`main.tscn:90`); HUD — `Weather.get_text()`; `Weather.reset_for_new_world()` в `main_menu.gd:251`/`pause_menu.gd:689`.

**Проверено.** `WEATHER: rain=true text=true clear=true wet=true wet_grow=true dry=true fog=true rain_fog=true types=true amb=true amb_clear=true reset=true RESULT: PASS`; `--import` 0/0; `--quit-after 300` 0/0; счётчики без изменений (ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2246/81; автозагрузок 22).

**Заметка.** Сейв погоды (`docs/PLAN.md:117`) не делали (не в объёме 61).

**F5.** Не проверено: 61.

## Этап 60 — пещерные деревни (тип cave) (30.12.2026)

**Данные.** `data/villages/villages_data.gd:128,154` — `"type": "cave"` у `cave_shelter` и `deep_cave_grotto` (старые 4 не менялись).

**Код.** `modules/village/foreign_village.gd:34-36,41,94-98,353-355` — поле `village_type` (дефолт `"camp"`), в `setup` чтение `data.get("type","camp")` и каменные цвета для `cave`, `get_village_type()`; `modules/village/village.gd:118-120,1657-1659` — поля `hut_box_color`/`hut_dark_color`/`hut_roof_color` с прежними цветами по умолчанию, `_build_hut_mesh` берёт их (старые деревни без изменений); `huts_enabled` и `VILLAGES_ENABLED` не трогались, `class_name` не добавлен.

**Заметка (ревью).** Код чист, но `ForeignVillage.hut_offsets` никто не заполняет → в реальном спавне `huts_enabled = grow_huts and hut_offsets.size() > 0` = false → хижин у чужих деревень нет, каменные цвета `cave` не проявляются. Заполнять `hut_offsets` в `setup` значило бы включить хижины всем чужим деревням — не делали без слова пользователя; вопрос Q101 в `docs/QUESTIONS.md`. `VILLAGES_ENABLED = false`, сейчас чужие деревни не спавнятся вообще.

**Проверено.** `CAVEVILL: cave_shelter=true deep_cave_grotto=true race_ok=true type_ok=true huts=2/2 residents_ok=true fv_group=2 RESULT: PASS` (в тесте `hut_offsets` задавались вручную до `add_child`); `--import` 0/0; `--quit-after 300` 0/0; счётчики без изменений.

**F5.** Не проверено: 60.

## Этап 59 — раскопки и наскальная живопись (30.12.2026)

**Объекты.** Новый `modules/caves/cave_lore_object.gd` (`extends Interactable`, без `class_name`): `card_id`, `kind` (`rock_art`/`dig_site`), `prompt_name`, группа `cave_lore`; из `saveable` убран (состояние не сейвится — интерьер пересоздаётся); `interact()` → `guide_overlay.show_lore_card(card_id)`; `was_shown()`, `get_card_id()`. `modules/caves/cave_manager.gd:306-312` — 4 объекта в интерьере пещеры: `DigSite` (`lore_1` «Раскопки в пещере», пол), `RockArt` (`lore_2` «Стена с живописью», западная стена), `TouchWall` (`lore_3` «Прикосновение», восточная стена), `Awakening` (`lore_4` «Пробуждение в прошлом», южная стена); материалы через `_make_stone_mat` → `SurfaceTextures.make_matte`; поля до `add_child()`.

**Карточки.** `modules/ui/guide_overlay.gd:258` — новый публичный `show_lore_card(card_id) -> bool`: без CFG/гейтов (повторный осмотр разрешён), проверка `is_inside_tree()` и наличия карточки до действий, при `_intro_active` → `_finish_intro()`, `_lore_pending` не обнуляется, заменяет текущую карточку, таймаут 12 с. `data/lore/lore_data.gd` не менялся (4 карточки `lore_1..lore_4` уже были); `quest_manager.gd` не трогали; 26 старых квестов не изменены.

**Проверено.** `LORE: cards=4 shown=4 titles_ok=true bad=false pending_ok=true RESULT: PASS`; `--import` 0/0; `--quit-after 300` 0/0; счётчики без изменений: ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81; автозагрузок 22.

**F5.** Не проверено: 59.

## Этап 58 — пещеры (30.12.2026)

**Менеджер.** Новый `modules/caves/cave_manager.gd` — автозагрузка `CaveManager` (без `class_name`, `project.godot:42`, в конце `[autoload]` после `VillageTrails`). Детерминированный вход в скалах: сид `world_seed` + `WorldGenConfig.CAVE_RNG_SALT 5813`, кольца 60–140 / 140–260 / 260–420 / 420–620 м, условие `biome_at == "stone"` и `height_at >= STONE_HEIGHT`, ≤128 сэмплов, fallback — максимум. Вход: арка/валун + `EnterArea` (Sphere 1.6). Интерьер на `CAVE_INTERIOR_ORIGIN` (2000, 60, 2000 — выше `MAX_HEIGHT`, т.к. ниже 0 `WaterVolume` считает водой): пол, 4 стены, потолок, камни, сталактиты; `ExitArea`. Кулдаун входа 600 мс (`ENTER_COOLDOWN_MS`). Методы: `enter_cave()`, `exit_cave()`, `is_inside_cave(pos)`, `is_inside()`, `is_built()`, `get_entrance_pos()`, `get_save_data()`, `load_save_data()` (защита типов), `reset_for_new_world()`; перестройка при смене сцены; группа `CAVE_GROUP`; `_clear_root` через `remove_child` + `queue_free`.

**Конфиг и связки.** `modules/world/world_gen_config.gd` — `CAVE_INTERIOR_ORIGIN`, `CAVE_BOX_HALF 6.5`, `CAVE_MIN_DIST 60`, `CAVE_MAX_DIST 140`, кольца `CAVE_RING2..4_MIN/MAX`, `CAVE_RING_SAMPLES 32`, `CAVE_RNG_SALT 5813`. `modules/save_system/save_manager.gd` — `payload["caves"]` (`:242-243`), загрузка `:514-517` (как `DinoManager`). `modules/build/build_validator.gd:64` — `CaveManager.is_inside() or is_inside_cave(aim_point)` → `_fail("В пещере")`. `modules/ui/main_menu.gd:260-261`, `pause_menu.gd:698-699` — `CaveManager.reset_for_new_world()`.

**Заметка.** Вход у этого сида на ~170 м от центра (первый `stone`); вне `LOAD_RADIUS` 256 м не критично — высота аналитическая, арка на месте, чанки подгрузятся при подходе.

**Проверено.** `CAVE: built=true enter=true exit=true bad=true reset=true rebuilt=true RESULT: PASS`; `--import` 0/0; `--quit-after 300` 0/0; счётчики без изменений: ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, CreatureDB 9, DinoManager 27 / гнёзд 12, WorldSpawner 2246 / 81; автозагрузок 21 → 22.

**F5.** Не проверено: 58.

## Этап 56 — лицензии и авторы (30.12.2026)

**Модели.** `assets/models/SOURCES.txt`: axe `https://poly.pizza/m/W0UYZPYSXf`, bow `m/QnpqjLSKFU` — Quaternius CC0 1.0; club `m/bnNROJXnfsP` — Poly by Google CC-BY 3.0; bear `m/0PXWfxfb0Hu`, boar `m/3eoOcw_d00X` (Collared peccary, SHA256 совпал) — Poly by Google CC-BY 3.0; deer `m/tQdzbZ1Cmw` (Stag), fox `m/Bc97C66HKi` — Quaternius CC0 1.0; `knife.glb` — «источник не установлен (файл из проекта), obj2gltf»; `mammoth.glb` — «poly.pizza совпадения не дал, файл из проекта (Khronos glTF), автор не установлен». Добавлены строки: `caveman/Caveman.fbx` — Sketchfab «Mad Caveman», автор MadGamesmith, URL не найден; `stone_axe/source/axe_low.fbx` — экспорт Blender 2.92, 11 мешей, автор не установлен.

**Флора и динозавры.** `assets/models/flora/SOURCES.txt`: MegaKit → Quaternius, https://opengameart.org/content/stylized-nature-megakit, CC0 1.0; добавлен `grass/Free Pack - Stylized Grass.fbx` — PolyOne Studio (метаданные FBX). `assets/models/dinosaurs/SOURCES.txt`: «лицензия заявлена пользователем»; `apatosaurus.fbx` — «не привязан к виду, не используется».

**Звук.** `assets/audio/SOURCES.txt`: `amb_rain.ogg` → Kresiek The Furry (OGA), CC0 1.0; goose `goose_1/2.ogg` → «CC-BY-SA 3.0 (Secretlondon), атрибуция обязательна (атрибуция в файле указана)», пометка «требует замены» убрана; Kenney RPG Audio / jingles / Interface Sounds — CC0 по `License.txt` (этап 55).

**Итог.** «уточнить»/«неизвестн» в `assets/**/SOURCES.txt` — 0; 7.3 закрыта документами.

**Проверено.** `--import` 0 ERROR/0 WARNING; `--quit-after 300` 0/0; ItemDB 142, WorldSpawner 2246/81; diff: 4 файла, +20/−15.

**F5.** Не требуется (документы).

## Этап 55 — звук-очередь (30.12.2026)

**Звуки.** 10 ключей получили CC0-файлы в `assets/audio/sfx/{weapons,player,quests,npc}/`: `bow_shot.wav` (artisticdude, swishes), `arrow_hit.ogg` (rubberduck, bfh1_wood_hit_03), `tool_break.ogg` (rubberduck, bfh1_wood_breaking_01), `chop_tree.ogg` (rubberduck, wood_hit_02), `eat.ogg` (AntumDeluge, apple_bite), `drink.wav` (OwlishMedia, Drink_02), `level_up.ogg` (Kenney jingles_SAX07), `quest_done.ogg` (Kenney jingles_STEEL00), `quest_accept.ogg` (Kenney confirmation_001), `npc_talk.ogg` (HappiiGamer, hey_there). `assets/audio/sfx/campfire/campfire_loop.ogg` заменён на CC0 (AntumDeluge, fire-crackling, fire-1.ogg, 3,55 с) — прежний файл пользователя «Meadow Thoughts.ogg» убран.

**Вызовы.** `autoload/audio.gd` (+15: connect `quest_accepted`, `skill_level_changed`, `npc_talked` → `quest_accept`/`level_up`/`npc_talk`); `modules/player/player.gd` (`eat` после `needs.eat`); `modules/world/water_source.gd`, `modules/building/block.gd`, `modules/building/mechanism.gd` (`drink` при питье); `modules/resources/resource_node.gd` (`chop_tree` при `resource_id == &"wood"`, не заменяя `hit_wood`). `quest_done`/`tool_break`/`bow_shot`/`arrow_hit` уже вызывались.

**Лицензии.** `assets/audio/SOURCES.txt` — 11 записей «30.12.2026 — этап 55», campfire → CC0, раздел «ЧЕГО ПОКА НЕТ» → только `raid_horn`, `siege_alarm`, `hut_fire_loop`; Kenney CC0 подтверждён (`License.txt`).

**Проверено.** Тест `_check_audio_tmp`: `AUDIO: keys=10/10 campfire=true RESULT: PASS`; `--import` 0 ERROR/WARNING; `--quit-after 300` 0/0; счётчики прежние (ItemDB 142, WorldSpawner 2246–2250 / 81), `MUSIC_DB -14.0`/`AMBIENT_DB -18.0` не тронуты.

**F5.** Не проверено: 55 (звуки).

## Этап 53 — флора по биомам, кислород, профессии, подводный мир, собиралки (30.12.2026)

**F1 (трава по биомам).** `modules/world/ground_decor.gd` — `GRASS_BIOME_DENSITY`/`FLOWER_BIOME_DENSITY` (биом `"river"` 0.7/0.5), `_chunk_biome` 2×2, `_biome_keys_for` + кэш, отсев воды до `MIN_HEIGHT`. `modules/world/terrain.gd` — `GRASS_BIOME_COLORS`, `grass_color(biome, moisture)` (forest wet = `MOIST_FOREST * 0.5`), применено в фолбэке `biome_material`.
**D53.** `GRASS_PER_CHUNK 96 → 256`, `FLOWER_PER_CHUNK 14 → 40`; `D53 PASS` (forest 256, sand 64, вода 0 узлов). Не сделано: отсев травы под кронами деревьев (`WorldSpawner` спавнит позже `chunk_loaded`).
**W1 (кислород и звери не в воде).** `core/components/needs_component.gd` — кислород 100, убыль 3.3333/с при глубине ≥ 1.3 м, реген 20/с, урона при 0 нет, `start_oxygen`/`max_oxygen`, сброс в `revive`/`respawn`/`load_save_data`; `modules/ui/hud.gd` — строка «Кислород» без иконки. `modules/creatures/creature.gd` — `_dry_height` (порог `h <= SEA_LEVEL`), вода через `Actor._waters()` (кэш 500 мс), исключение `FLAT_RADIUS`, `_is_wet_point`, `_relocate_to_dry`, троттлинг выбора цели `_wander_retry_ms` 600 мс, `_pick_wander_target() -> bool` не обнуляет цель; `autoload/raid_manager.gd` `_random_meadow` — отсев воды/рек, песок снова допустим. Тесты `W53 PASS`, `W53B PASS`.
**P53 (профессии).** `modules/ui/skills_panel.gd` — все 16 профессий по группам (Добыча/Ремёсла/Умения), хелпер `_prof_skill`, PNG-иконки из `assets/ui/icons/` (`fishing_rod`, `fish_perch`, `fish_pike`, `fish_carp`, `cooked_fish`), иначе эмодзи `ProfessionDB.get_icon` (`dino_keeping` 🦖). Систему основной профессии не делали (решение пользователя). `P53 PASS`.
**UW53 (подводный мир).** `modules/world/underwater_population.gd` — CC0-модели из `assets/models/underwater/` (11 GLB, poly.pizza, `SOURCES.txt`) вместо примитивов: kelp `seaweed_1/2` (2.0 м), coral `coral_1/2` (0.8 м), shell `shell_1/starfish_1/urchin_1` (0.4 м), fish `fish_1..4` (0.35 м); материалы `make_matte`, кэш мешей/вариантов, фолбэк на примитив, MultiMesh с `custom_aabb`, меты `uw_kind`/`uw_chunk`, имена `UW_<kind>_x_y`, стаи `FishSchool` (анимация GLB не используется). Лимиты прежние: 14 келп / 16 коралл / 14 ракушек, 3 стаи × 12 рыб. `UW53 PASS`.
**UWS (собираемые водоросли/ракушки).** `underwater_population.gd` — спавн `ResourceNode` (`gatherable.tscn`) на дне: `seaweed` (amount 3) до 2/чанк, `shell` (amount 2) до 2/чанк, порог `GATHER_CHANCE`, отдельный rng (сид 23), дочерний `Visual` с мешем модели, меты `uw_chunk`/`origin_chunk`/`uw_kind`, удаление в `_on_chunk_unloaded`. Тест: 60+60 узлов на 81 чанк (36 глубоких), сбор без инструмента (−1 и предмет), выгрузка чанка удаляет. `UWS PASS`.
**Предметы и иконки.** `data/items/items_data.gd` — `seaweed` («Водоросли», resource, stack 20, price 2), `shell` («Ракушка», resource, stack 20, price 2); ItemDB 142. 5 PNG 64×64 (чёрные глифы из пака пользователя `Desktop\игра`): `fishing_rod`, `fish_perch`, `fish_pike`, `fish_carp`, `cooked_fish`.
**Проверено.** `--import` 0 ERROR/WARNING; `--quit-after 300` 0 ERROR/0 WARNING; тесты `D53`, `W53`, `W53B`, `P53`, `UW53`, `UWS` — PASS. Счётчики: ItemDB 142, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, Quest 33, CreatureDB 9, DinoManager 27 / гнёзд 12, автозагрузок 21, WorldSpawner 2246–2247 / 81.
**Ревью 53.** MAJOR/MINOR/NIT закрыты (троттлинг и кэш воды зверей, `_prof_skill`, кислород в `revive`, `"river"` в плотности, цвет forest). Коммит ещё не сделан.
**F5.** Не проверено: 53 (подводный мир, кислород, профессии, трава 256/40, собиралки на дне).

## Этапы 52 и 42.6, динозавры и флаг деревень (30.12.2026)

**52 закрыт (30.12.2026).** Аудит `optimizer` партии A/B/C (16 пунктов, `docs/audit/52-optimizer.md`) внесён: `underwater_population.gd`, `terrain.gd`, `world_spawner.gd`, `npc.gd` (`_nodes_cached`, `_shared_beasts`, `reset_shared_caches`), `village.gd` (`_npc_cached`), `world_clock.gd` (свет раз в 0.1 с), `quest_manager.gd` (кэш деревни + сброс), `actor.gd` (`_waters`/`_water_depth`), `build_validator.gd` (`_group_lazy`, `FOUNDATION_OFFSETS`), `build_piece.gd` (`parts` один раз); 4 NIT: `audio.gd` (`_take_player` null, `play()` при null, `release_all()` в `_exit_tree`), `beast_visual._build_arrays` (COLOR/TANGENT), `sea_follower.gd` (только `water_source`).
**Проверено:** `NIT52`, `AUD52`, `MIN52`, `REV52`, `M3`, `DINO52`, `F426`, `F426B` — PASS; `--import` 0/0; `--quit-after 300` и `1200` 0/0 (ItemDB 140, RecipeDB 124, ProfessionDB 16, NpcDB 16, VillagesDB 6, QuestManager 33, DinoManager 27 / гнёзд 12, WorldSpawner 2248 / 81). Ревью 2 раунда, блокеров нет, MAJOR (2) и MINOR закрыты; коммит ещё не сделан.
**42.6 закрыт (30.12.2026, не проверено F5).** Кусты переведены с `FloraSway` (поворот узла) на вершинный ветер `flora_wind.gdshader` (`wind = tree or bush`, `flora_visual` `card`/`alpha_scissor 0.45`/`use_vcolor`); животные — сглаженная `_anim_v`/`_anim_blend` в `creature.gd`, без сброса `_walk_phase`, плавный Idle.
**Динозавры.** В `assets/models/dinosaurs/` — 6 FBX пользователя (`triceratops`, `stegosaurus`, `parasaurolophus`, `raptor`, `tyrannosaurus`, `apatosaurus` без привязки); 5 видов на моделях (масштаб как в файле, клипы FBX `Idle/Walk/Run/Attack/Death`), `brachiosaurus`/`compsognathus`/`pteranodon` — заглушки; `height` в `dinosaurs_data.gd` = 8.9/10.5/5.76/6.08/14.68; `SOURCES.txt` — модели пользователя, «лицензия есть».
**Деревни.** `VILLAGES_ENABLED = false` в `autoload/game_rules.gd` (временно, данные 6 деревень сохранены), проверка в `foreign_villages.gd` (`spawn_all`/`_ensure_region`), `_saved_villages` защищает сейв; вернуть по команде пользователя (убрать флаг).
**F5.** Не проверено: 42.6, 52, модели/FBX динозавров, флаг деревень.

## Этап 33 — леса, флора и фауна по биомам (29.12.2026)

**Решено.** (33) Леса по биомам: в `data/creatures/creatures_data.gd` у всех 9 видов новое поле `"biomes"` — deer `forest`/`grass`, boar `forest`/`dirt`, mammoth `grass`, fox `forest`/`dirt`, goose `grass`, rabbit `grass`/`dirt`, wolf `forest`/`stone`, boar_angry `forest`, cave_bear `stone`. Новое хвойное дерево `modules/resources/tree_pine.tscn` (StaticBody3D, `resource_node.gd`, `wood`/5/120 с, топор tier 1, xp 2.0, «Дерево», ствол 0.14/0.22 h 2.4, 3 конуса-кроны #2E6B3E/#35784A/#3F8654, `make_matte`, без комментариев; uid Godot не добавил). `modules/world/world_spawner.gd`: `TREE_PINE_SCENE`; новые `@export` `undergrowth_count = 900`, `undergrowth_spacing = 1.5` (с `##`, в конце блока экспортов, существующие счётчики не тронуты); `_chunk_has_forest(coord)` — выборка 5×5 (шаг `CHUNK_SIZE/4`), `_collect_forests` выходит до `_forest_center`, если в чанке нет `forest`; `_forest_center` — `biome_at_height(pos.x, pos.z, pos.y) == "forest"`, 48 попыток; `_collect_forests` — биом дерева `biome_at_height` до `is_free`/`tree_grid.add`/`planted += 1`, пропуск если не `forest`/`grass`, в `forest` 60% `tree_pine` (prefix `"Pine"`) при `ResourceLoader.exists`; одиночные деревья — `_collect_group(..., ["forest", "grass"])`; `_collect_group` — параметр `biomes: Array = []`, проверка биома до `is_free`; подлесок: 2 вызова `_collect_group` (потоки 10/11) — `UnderVine` (`vine`) и `UnderHerb` (`herb`) в биоме `["forest"]`, count `int(undergrowth_count * 0.5)`. `autoload/raid_manager.gd`: `apply_epoch_animals` берёт `biomes` из `CreatureDB.get_creature(species)` (fallback `["grass", "forest"]`), при `Vector3.ZERO` — print «RaidManager: нет места для спавна %s (биомы %s)» и пропуск; `_random_meadow(rng, biomes: Array = [])` — кольцо 24..330, 60 попыток, один расчёт `river_mask_at` → `height_with_mask` → `biome_at_moisture(..., moisture_at)`, отсев `water`/`river`/`sand`, фильтр биомов, `h > 0.05`, `river_mask_at <= 0.1`, возврат `Vector3(x, h, z)` или `Vector3.ZERO`; `_spawn_animal` возвращает `null` при `Vector3.ZERO`; осада, `_sync_scene_creatures` и 9 статичных зверей не тронуты. Цифры (undergrowth 900, 60% хвойных) — рабочие, уточняются пользователем (PLAN :588: плотность лесов/камней/травы). Известное изменение: `point_id` объектов чанка после чащи сдвинулись (пропущенные деревья больше не расходуют слот) — старые `_overrides` сейвов могут примениться к другим объектам чанка; принято как известное. Открыто: F5 (вид хвойных, подлеска, зверей в биомах) — за пользователем; коммит/push — только по слову пользователя.

**Код.**
- `data/creatures/creatures_data.gd` — поле `"biomes"` у 9 видов; новый `modules/resources/tree_pine.tscn`.
- `modules/world/world_spawner.gd` — `TREE_PINE_SCENE`, `undergrowth_count`, `undergrowth_spacing`, `_chunk_has_forest`, `_forest_center`, `_collect_forests`, `_collect_group` (`biomes`), подлесок `UnderVine`/`UnderHerb`.
- `autoload/raid_manager.gd` — `apply_epoch_animals` (`biomes` из `CreatureDB`, пропуск при `Vector3.ZERO`), `_random_meadow` (`biomes`, `river_mask_at`/`height_with_mask`/`biome_at_moisture`), `_spawn_animal` (`null` при `Vector3.ZERO`).

**Проверено.** `--import` EXIT 0 (0 ERROR/0 WARNING); `--quit-after 300` EXIT 0 (0 ERROR/0 WARNING), «WorldSpawner: объектов в загруженных чанках: 800, чанков: 81» один раз, ItemDB 133, RecipeDB 119, ProfessionDB 15, SkillDB 10, QuestManager 26, CreatureDB 9. `_check_tmp` 19/19 PASS (`orphan=0`): Pine=43, деревьев Tree+Pine 258, UnderVine=97, UnderHerb=97, 9 видов с валидными `biomes`, `_random_meadow(..., ["forest"])` 20/20 — биом forest, на `height_at`, не река; `tree_pine.tscn` грузится (`wood`/5); временные файлы удалены.

**Ревью.** MAJOR/MINOR исправлены, повторно чисто.

**F5.** Не проверено: вид хвойных, подлеска, зверей в биомах.

**Известное.** `point_id` объектов чанка после чащи сдвинулись (пропущенные деревья больше не расходуют слот) — старые `_overrides` сейвов могут примениться к другим объектам чанка; принято как известное. Цифры (undergrowth 900, 60% хвойных) — рабочие, уточняются пользователем (PLAN :588).

## Этап 32 — рельеф: горы, реки, биом «река» (29.12.2026)

**Решено.** (32) `modules/world/world_gen_config.gd`: `MAX_HEIGHT 40→46`, `MOUNTAIN_HEIGHT 22→26`, `STONE_HEIGHT 12→10`, `SNOW_HEIGHT 24→20`; новые `RIVER_FREQ 0.0030`, `RIVER_WIDTH 0.018`, `RIVER_DEPTH 1.6`, `RIVER_WATER_DEPTH 0.45`, `RIVER_CONT_LO 0.30`, `RIVER_CONT_HI 0.52`, `RIVER_SPAWN_FROM 32.0`, `RIVER_SPAWN_FULL 64.0`. `modules/world/terrain.gd`: прежняя формула высоты вынесена в `base_height_at`; новый шум `_river` (seed+505, freq `RIVER_FREQ`, 2 октавы); `river_mask_at(x,z)` (вдоль нуля шума `_river`, ширина `RIVER_WIDTH`, затухание по континентальности 0.30–0.52 и по радиусу от старта 32–64 м, 0 в `FLAT_RADIUS`); `height_at = base_height_at - RIVER_DEPTH * river_mask_at`; `height_with_mask(x,z,mask)`; `river_water_level(x,z) = base_height_at + (RIVER_WATER_DEPTH - RIVER_DEPTH)*mask`; `biome_at_height` → обёртка `biome_at_moisture(x,z,h,m)`; новая ветка биома `"river"` (вода → река → песок → снег → камень → влажность); `BIOME_ORDER` += `"river"`; `is_flat` → false при `river_mask_at > 0.1`; `biome_material("river")` = текстура dirt; `river_material()` — кэш `ShaderMaterial` на `core/shaders/sea.gdshader` (речные цвета/волны/альфа, `reflection_strength 0.0`); `set_world` сбрасывает `_river`/`_river_material`. `modules/world/terrain_chunk.gd`: `_vertex_weights` добавляет вес русла (`rm > 0.15` → dirt ≥ rm, grass/forest/sand × (1−0.6·rm), сумма нормализована); биом/маска по несдвинутым координатам, `_edge_offset` только для влажности; `_build_river_water` — узел `MeshInstance3D "River"` (ArrayMesh, один surface, UV 1/8 м, нормали UP, материал `Terrain.river_material()`, `cast_shadow OFF`, слой 1), только клетки с макс. mask > 0.2 и уровнем > `SEA_LEVEL+0.03`, ленивое создание SurfaceTool, кэш уровней; `height_with_mask` и в `_dry` спавне. `modules/world/world_spawner.gd`: `_is_dry` и `_ground_point` — `river_mask_at > 0.1` → сухо=false / ZERO, один шум через `height_with_mask`. `modules/world/ground_decor.gd`: трава не ставится при `river_mask_at > 0.1`. `modules/build/build_validator.gd`: отказ `"Русло реки"` — ground-деталь по `aim_point`, остальные по всем клеткам футпринта. Цифры (число рек, высота гор/снега) — рабочие, по `docs/PLAN.md` :580/:588, уточняются пользователем; `height_at`/`WorldGenConfig` изменены в рамках этапа 32 (по PLAN :580, п.1). Открыто: F5 (вид рек: вода русла, врезка, границы биомов) — за пользователем; коммит/push — только по слову пользователя.

**Код.**
- `modules/world/world_gen_config.gd` — `MAX_HEIGHT 46`, `MOUNTAIN_HEIGHT 26`, `STONE_HEIGHT 10`, `SNOW_HEIGHT 20`, `RIVER_FREQ`/`RIVER_WIDTH`/`RIVER_DEPTH`/`RIVER_WATER_DEPTH`/`RIVER_CONT_LO`/`RIVER_CONT_HI`/`RIVER_SPAWN_FROM`/`RIVER_SPAWN_FULL`.
- `modules/world/terrain.gd` — `base_height_at`, `_river`, `river_mask_at`, `height_at`, `height_with_mask`, `river_water_level`, `biome_at_moisture`, `BIOME_ORDER`, `is_flat`, `biome_material`, `river_material`, `set_world`.
- `modules/world/terrain_chunk.gd` — `_vertex_weights`, `_build_river_water`, узел `River`, `height_with_mask`.
- `modules/world/world_spawner.gd` — `_is_dry`, `_ground_point`; `modules/world/ground_decor.gd` — трава; `modules/build/build_validator.gd` — `"Русло реки"`.

**Проверено.** `--import` EXIT 0 (0 ERROR/0 WARNING); `--quit-after 300` EXIT 0 (0 ERROR/0 WARNING), «WorldSpawner: объектов в загруженных чанках: 748, чанков: 81», ItemDB 133, RecipeDB 119, ProfessionDB 15, SkillDB 10, QuestManager 26. `_check_tmp` 18/18 PASS (81 чанк, river-чанков 24, max_h 31.704, min_h −9.6, биомы в выборке: water 468, grass 137, dirt 121, forest 113, sand 61, stone 47, snow 7, river 7; формула реки, плоский старт, `is_flat`), `orphan=0`; временные файлы удалены. Ревью: MAJOR/MINOR исправлены. В F5 не проверялось: вид рек (вода русла, врезка, границы биомов).

## Этап 31 — профессия «Рыбалка»; иконки слотов; старт без монет (29.12.2026)

**Решено.** (31) Профессия «Рыбалка» (15-я): новый `modules/world/fishing_spot.gd` (`class_name FishingSpot extends Interactable`, заброс `CAST_TIME 2.2`, `COOLDOWN 5.0`, `BASE_CHANCE 0.45`, ночной бонус 0.08, виды `fish_perch`/`fish_carp`/`fish_pike` по весам, XP навыка `fishing` 3.5) и `modules/world/fishing_manager.gd` (места у берега: глубина 0.6–1.8, сосед выше 0.0 по 8 направлениям на 1–2 клетки, до 2 на чанк, детерминированный сид, мета `origin_chunk`, пересборка при смене `world_seed`); узел `Fishing` в `main.tscn` (`ext_resource 37_fishing`, после `GroundDecor`). Данные: предметы `fishing_rod` (tool, `tool_class rod`), `fish_perch`, `fish_pike`, `fish_carp`, `cooked_fish`; рецепты `fishing_rod`, `cook_perch`, `cook_pike`, `cook_carp`; профессия `fishing` (15-я, gathering, «Рыбалка»/«Рыбак»); навык `fishing` (`catch_chance` 0.02/ур.); задания `q25_first_fish`, `q26_fish_supply`; `skills_panel.gd` (`PROF_ICONS` fishing → fishing_rod, ветка «Добыча»). Иконки слотов: вкладка «Инвентарь» (`modules/ui/inventory_panel.gd`, `_build_slot_button`) и хотбар (`modules/ui/hotbar.gd`, `_build_slot`) — иконки предметов (`UiTheme.item_icon`, 52×52 инвентарь / 48×48 хотбар, `TEXTURE_FILTER_NEAREST`), номер слота, бейдж `×N` (при count > 1), прочность `N/M` у инструментов, название в тултипе; пустой слот «—» disabled. Удалены стартовые 25 монет: в `modules/player/player.gd` убраны `starting_coins`, `_give_starting_coins`, вызов из `_ready`. Открыто: F5 (вид иконок слотов, мест ловли, порогов) — за пользователем; коммит/push — только по слову пользователя.

**Код.**
- Новые `modules/world/fishing_spot.gd` (`FishingSpot`), `modules/world/fishing_manager.gd`; `main.tscn` — `ext_resource 37_fishing`, узел `Fishing` после `GroundDecor`.
- `data/items/items_data.gd` — `fishing_rod`, `fish_perch`, `fish_pike`, `fish_carp`, `cooked_fish`; `data/recipes/recipes_data.gd` — `fishing_rod`, `cook_perch`, `cook_pike`, `cook_carp`; `data/professions/professions_data.gd` — `fishing` («Рыбалка»/«Рыбак», gathering); `data/skills/skills_data.gd` — `fishing` (`catch_chance` 0.02/ур.); `data/quests/quests_data.gd` — `q25_first_fish`, `q26_fish_supply`; `modules/ui/skills_panel.gd` — `PROF_ICONS` fishing → fishing_rod, ветка «Добыча».
- `modules/ui/inventory_panel.gd` (`_build_slot_button`), `modules/ui/hotbar.gd` (`_build_slot`) — иконки (`UiTheme.item_icon`, 52×52 / 48×48, `TEXTURE_FILTER_NEAREST`), номер слота, бейдж `×N`, прочность `N/M`, название в тултипе; пустой слот «—» disabled.
- `modules/player/player.gd` — убраны `starting_coins`, `_give_starting_coins` и вызов из `_ready`.

**Проверено.** `_check_tmp` (удалены): инвентарь 13/13, хотбар 11/11, рыбалка 19/19 PASS, `orphan=0`. `--import` EXIT 0 (0/0); `--quit-after 300` EXIT 0 (0/0, `761, 81` один раз); счётчики: предметов 133, рецептов 119, профессий 15, навыков 10, заданий 26; объектов 761 / чанков 81. В F5 не проверялось: вид иконок слотов, мест ловли, порогов.

**Ревью.** Без MAJOR/MINOR.

## Доработка 29.12.2026 — CC0-текстуры и цветные иконки (этап 37)

**Решено.** Доработка этапа 37 («CC0-текстуры»), выполненная до его формального закрытия. Текстуры: в `assets/textures/` заменены/добавлены 12 CC0 JPG 1K с Poly Haven — `grass_albedo.jpg`/`grass_normal.jpg` (leafy_grass), `sand` (coast_sand_01), `dirt` (brown_mud_03, normal новый), `stone` (mossy_rock), `bark` (bark_brown_01), `snow` (snow_02). Иконки: в `assets/ui/icons/` заменены все 128 PNG (64×64, nearest-neighbor из 32/34 px исходников) на цветные CC0 с OpenGameArt — «496 pixel art icons for medieval/fantasy RPG» (496 PNG 34×34), «CC0 Food Icons» (139 PNG 32×32), «RPG UI Icons» (108 PNG 16/32), «Idylwilds Inventory» (51 PNG 32×32); карта id→файл подобрана на все 128 предметов (включая ранее отсутствовавший `brick.png`); `assets/ui/icons/README.txt` обновлён (CC0-источники, 64×64, nearest, заглушка `UiTheme.item_icon`). Убрана тонировка иконок предметов: удалены блоки `out_icon.modulate = RecipeDB.get_prof_color(...)` — причина: `get_prof_color` без основной профессии возвращает тёмно-коричневый `#3B2A1E` (иконки выглядели одноцветными); цвет профессии остался на подписи `caption` в `skills_panel.gd`. Открыто: F5 (вид иконок и поверхностей) — за пользователем; коммит/push — только по слову пользователя.

**Код.**
- `assets/textures/` — 12 CC0 JPG 1K Poly Haven (см. выше), `.import`/ctex 12/12; `assets/ui/icons/` — 128 PNG 64×64, `brick.png` добавлен, `README.txt` обновлён.
- `modules/crafting/crafting_menu.gd`, `modules/ui/inventory_panel.gd`, `modules/ui/skills_panel.gd` — удалены блоки `out_icon.modulate = RecipeDB.get_prof_color(...)`; в `skills_panel.gd` цвет профессии остался на `caption`.

**Проверено.** `_check_tmp` 6/6 (удалён): `SurfaceTextures.get_albedo`/`get_normal`/`has_surface` = true, размер 1024×1024, `.import`/ctex 12/12. `_check_tmp` 12/12 (удалён): `UiTheme.item_icon("wood"/"brick"/"iron_sword"/"berry")` не null, `get_size() == Vector2(64,64)`, не заглушки. `--import` EXIT 0 (0/0), `--quit-after 300` EXIT 0 (0/0, `761/81` один раз, 128/115); `Get-Process Godot*` пусто, saves пуст. В F5 не проверялось: вид иконок предметов и поверхностей.

## Этапы 29–30 — отражения моря; подводный мир (29.12.2026)

**Решено.** (29) SSR на море не работает: шейдер прозрачный (`blend_mix`, `ALPHA < 1`, `depth_draw_never`) — SSR только opaque (MAJOR ревью), поэтому `ssr_*` из `Environment` убраны; оставлено `reflected_light_source = 2` (исключение 9-п) + fresnel в `core/shaders/sea.gdshader:55–58` (`fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0)`, `SPECULAR = mix(water_specular, 1.0, fresnel)`, `ROUGHNESS = mix(water_roughness, 0.03, fresnel)`, `METALLIC = 0.0`). (30) Дно не менять (`Terrain.height_at`/`terrain_chunk.gd` не тронуты; дно-песок уже в 28); новый `modules/world/underwater_population.gd` (Node3D, без `class_name`, без автозагрузки) + узел `Underwater` в `World`; генерация по чанкам (`chunk_loaded`/`chunk_unloaded`, сид `hash([coord.x, coord.y, Terrain.world_seed, 17])`, клетки `WorldGenConfig.CELL` 4 м, `depth = SEA_LEVEL - Terrain.height_at(x,z)`, порог `MIN_DEPTH 2.0`), лимиты `MAX_KELP 14`/`MAX_CORAL 16`/`MAX_SHELL 14` (`MultiMesh` на чанк, `material_override`, `SurfaceTextures.make_matte`, `vertex_color_use_as_albedo` для кораллов 4 цветов); 3 стаи рыб (`FishSchool`, `MultiMesh` `FISH_PER_SCHOOL 12`, `base_y ± sin*0.35`, `MAX_SCHOOLS 3`); фильтр погружения — `CanvasLayer(-10)` + `ColorRect` (`FILTER_ALPHA 0.38`, `clampf(depth/5.0, 0, 1)`, `move_toward`, `WaterVolume.depth_at`), `Environment` не тронут; `_enter_tree` → `_bind_terrain` → `_reset_world` (сброс чанков/стай при смене `Terrain.world_seed`, guard от двойного connect). В группы `resource_node`/`npc`/`creature` не добавляется. Открыто: F5 (вид водорослей/кораллов/рыб/фильтра) — за пользователем.

**Код.**
- `main.tscn:46` — `Environment`: `ssr_*` убраны, `reflected_light_source = 2` оставлен; `core/shaders/sea.gdshader:55–58` — fresnel (см. выше).
- `modules/world/underwater_population.gd` — новый (`_enter_tree`, `_bind_terrain`, `_reset_world`, чанки/стаи, фильтр); `main.tscn:29` — `ext_resource id="35_underwater"`, `main.tscn:287–288` — узел `Underwater` (`parent="World"`, после `LodManager`).

**Проверено.** 29: `--import` 0/0, `--quit-after 300` 0/0. 30: `_check_tmp` 7/7 PASS — `children=108`, `mmi_count=104 total_instances=1299 schools=3`, `min_h=-8.00 max_h=2.75 inland_chunks=0 mmi_chunks=35 deep_chunks=37 bad_limit=0`, фильтр на суше `visible=false`, под водой (-192,-192) h=-6.21 `submerged=0.800 alpha=0.304`, выгрузка чанка 81→80/108→105 `valid_nodes_after=0`, `orphan=0`, `groups_ok=true`; замечание: `MultiMesh.get_instance_transform()` в headless отдаёт нули (dummy renderer) — проверка по мете `uw_chunk`; `--import` 0/0, `--quit-after 300` 0/0, `761/81` один раз, 128/115. В F5 не проверялось: вид водорослей, кораллов, рыб и фильтра погружения.

**Ревью.** 29: MAJOR (SSR) исправлен; NIT `METALLIC` — не трогали. 30: MAJOR нет; MINOR исправлены (`_enter_tree`, сброс по сиду, `base_y`). F5 за пользователем.

## Этапы 27–28 — чистка жажды; море одним слоем с шейдером (28–29.12.2026)

**Решено.** (27) Жажда убрана у всех: `needs_component.gd` держит `thirst = max_thirst`, урон и смерть — только от `warmth <= 0` (голод и жажда не убивают); водопои `Water1`/`Water2` удалены из `main.tscn`, строка «Жажда» — из HUD; поле `thirst` в сейве пишется, но не читается (старые сейвы грузятся); NIT 26 закрыты. (28) Море — один слой `Sea` с новым `core/shaders/sea.gdshader` (заменяет 16, расширяет 22): цвет и прозрачность по глубине, пена у берега и на гребнях, нормаль волн в шейдере; дно — песок (`biome_material` для `"water"` на `sand`); `Sea` опущен на `SEA_LEVEL - 0.02` (без z-fight с площадкой). Исключение 9-п (`SPECULAR 0.65`/`ROUGHNESS 0.08`) — только для `Sea`. Открыто: NIT по шейдеру (`VERTEX.z` у кромки) — на F5; `thirst_gain` в `eat(...)` — мёртвый параметр для совместимости.

**Код.**
- `core/components/needs_component.gd` — `thirst = max_thirst` в `_ready`/`_simulate`/`respawn`/`load_save_data`; `empty_count` только по `warmth <= 0.0`; реген при `warmth >= regen_minimum_need`; `eat(hunger_gain, thirst_gain = 0.0, health_gain = 0.0)` жажду не трогает; `drink()` оставлен для совместимости (clamp); `get_save_data` пишет `thirst`, `load_save_data` игнорирует; поля `start_thirst`/`thirst_drain_per_second`/`max_thirst`/`thirst` оставлены; `damage()` без «голода».
- `modules/ui/hud.gd` — строка «Жажда» убрана из панели и обновления (осталось Здоровье/Голод/Тепло); `main.tscn` — удалены `ext_resource water_source.tscn` и узлы `Water1`/`Water2` (`modules/world/water_source.gd/.tscn` на диске без использования); `bed.gd:127`/`shelter.gd:145` — убраны `n.thirst -= 15` (осталось `hunger -= 12`, `warmth = max_warmth`); `modules/npc/npc.gd` — `thirst`/`thirst_drain` убраны (0 совпадений), `_start_eat` → `needs.eat(hunger, 0.0, health)`; `modules/ui/main_menu.gd` — `const DEFAULT_SLOT: int = 1`; `player.gd:911`/`dialog_panel.gd:359` по-прежнему передают `thirst` в `eat(...)` (параметр игнорируется).
- NIT 26 закрыты: `skills_panel.gd:151` список групп (`quest_panel, dialog_panel, trade_panel, main_menu, pause_menu, help_panel`; все — `CanvasLayer`), `build_manager.gd:397–408` (`get_total_count` + `is Dictionary`), `main_menu.gd:286` (`_refresh_slot_buttons()` в пустом слоте).
- Новый `core/shaders/sea.gdshader` (58 строк, без комментариев) — `shader_type spatial; render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx;`, `depth_texture : hint_depth_texture`, uniforms `shallow_color`/`deep_color`/`foam_color`/`wave_scale 0.045`/`wave_speed 0.7`/`wave_height 0.35`/`alpha_shallow 0.45`/`alpha_deep 0.88`/`foam_depth 0.5`/`water_roughness 0.08`/`water_specular 0.65`; `vertex` → `world_pos`; `fragment` — нормаль волн конечными разностями (`VIEW_MATRIX`), глубина по `depth_texture`/`INV_PROJECTION_MATRIX` (`-vpos.z + VERTEX.z`), цвет/альфа по глубине (`smoothstep 0..6`), пена у берега и по гребням, `ROUGHNESS 0.08`, `SPECULAR 0.65`, `METALLIC 0.0`.
- `main.tscn:28` — `ext_resource type="Shader" path="res://core/shaders/sea.gdshader" id="34_sea_shader"` (id 1..34 без повторов/дублей путей); `:54–55` — `[sub_resource type="ShaderMaterial" id="Mat_sea"]` + `shader = ExtResource("34_sea_shader")` (старые параметры `StandardMaterial3D` убраны); `Mesh_sea`/`Sea`/`Water`/`Environment` не тронуты (`Sea` `cast_shadow = 0`); `modules/world/sea_follower.gd:6,20` — `position.y`/`global_position.y` = `WorldGenConfig.SEA_LEVEL - 0.02` (зазор от площадки, без z-fight).
- `modules/world/terrain.gd:306–334` `biome_material` — для `"water"` `base_key = "sand"` (дно — песок с текстурой), `tint = Color(0.55, 0.55, 0.55, 1.0)`, `tile = 102.0 if (biome == "sand" or biome == "water") else 107.0`, мёртвая ветка `elif biome == "water"` в `not has_surface` удалена; остальные биомы не менялись (`terrain_material_not_shader=true`).

**Проверено.** 27, `_check_tmp` (удалён): `Water1/Water2=false`, в HUD нет «Жажда» (129 Label, «Голод»/«Тепло» есть), `thirst` 10→100 (`max`), при `hunger=0` `hp 100→100` (урона нет), холод `hp 100→96` (урон остался), старый сейв `{"hunger":50,"thirst":0,"warmth":80}` → `thirst=100`, `eat`/`drink` ок, `orphan=0`. 28, `_check_tmp` (удалён): `sea_y=-0.01999999955` (`expected=-0.02 ok=true`), `is_shader_mat=true shader=res://core/shaders/sea.gdshader`, `strict_below=true`, `water_nodes=1 draw_surface_true=0`, `Water1=false Water2=false`, `water_source count=1 in_main=0` (колодец/корыто), дно `is_std=true water_albedo_tex=true water_color=(0.3,0.34,0.3,1.0)` (до правки tint), `terrain_material_not_shader=true`, `biome_at_height`: 0.5 sand, −0.5 water, 0.0 water, 30 snow, 15 stone; `Environment`: `reflected_light_source=1 tonemap_mode=0 glow_enabled=false`; `orphan=0`. Прогоны: `--import` EXIT 0 (0/0), `--quit-after 300` EXIT 0 (0/0), «761/81» один раз, 128/115. В F5 не проверялось: вид воды/дна (шейдер, пена, глубина, песчаное дно).

**Ревью.** 27: MAJOR нет; MINOR — реген при нулевом голоде (оставлено, голод не убивает), мёртвый параметр `thirst_gain` (для совместимости), запись `thirst` в сейв (совместимость). 28: MAJOR нет; MINOR по `terrain.gd` (tile/tint/мёртвая ветка) исправлены; NIT по шейдеру (`VERTEX.z` у кромки) — на F5; открытые NIT 26 закрыты (`skills_panel.gd:151`, `build_manager.gd:397–408`, `main_menu.gd:286`).

## Этап 15 — LOD NPC/существ/ресурсов (28.12.2026)

**Решено.** Закрыт этап 15: LOD только визуала, не физика. Новый автозагрузочный узел-менеджер `LodManager` (`modules/world/lod_manager.gd`, `class_name LodManager extends Node`) раз в `TICK = 0.35` с перебирает группы `"resource_node"`, `"npc"` и `"creature"` и относительно игрока (группа `"player"`) включает/выключает `Visual.visible` с гистерезисом: ресурсы — показ `RES_SHOW = 60.0`, скрытие `RES_HIDE = 66.0`; NPC и существа — `ACTOR_SHOW = 45.0`, `ACTOR_HIDE = 50.0`. Вдали у `Model` вызывается `set_process(false)` — замораживается анимация кавмена (`caveman_model._process`); у существ и ресурсов `Model` без процесса — no-op. `HealthBar`/`QuestMarker` LOD не трогает: их обновляют владельцы (`npc._update_quest_marker` раз в 0.5 с, `health_bar_3d.set_value`), а попытка управлять ими из LOD давала мигание и была убрана. Автозагрузки и их порядок не менялись (20). Альтернативы: LOD с отключением физики/`set_physics_process` — отклонено (нужна физика для взаимодействий и спавна в тесте); управление `HealthBar`/`QuestMarker` из LOD — отклонено (конфликт с владельцами, мигание). Открыто осознанно: `Model.set_process(false)` останавливает анимацию кавмена вдали — атака не проигрывается до возврата, на 45+ м безвредно; `ext_resource` без `uid=` (как у соседних). Закрыт цикл этапов 11–15.

**Код.**
- Новый `modules/world/lod_manager.gd` (45 строк): `class_name LodManager extends Node`; константы `TICK 0.35`, `RES_SHOW 60.0`/`RES_HIDE 66.0`, `ACTOR_SHOW 45.0`/`ACTOR_HIDE 50.0`; `_process` копит время (`_acc -= TICK`), раз в тик `_refresh()`; `_refresh()` — `player` из группы `"player"` (`as Node3D`, return если null/невалиден/не в дереве), `pp = p.global_position`, перебор `get_nodes_in_group("resource_node")` → `_apply(n, pp, RES_SHOW, RES_HIDE)`, `"npc"` и `"creature"` → `_apply(n, pp, ACTOR_SHOW, ACTOR_HIDE)`; `_apply(node, pp, show_d, hide_d)` — фильтры `is_instance_valid`/`is_inside_tree`/`is_queued_for_deletion`, `d = global_position.distance_to(pp)`, `v = node.get_node_or_null("Visual")`, `was = v is Node3D and v.visible`, `vis_on = d <= show_d or (was and d <= hide_d)` (гистерезис), `v.visible = vis_on`, `m = v.find_child("Model", true, false)` → `m.set_process(vis_on)`.
- `main.tscn:28` — `ext_resource ... lod_manager.gd id="33_lod"`; `main.tscn:293–294` — узел `LodManager` (`type="Node"`, `parent="World"`), после `Creatures`.
- `modules/world/lod_manager.gd.uid` — создан при `--import`.

**Проверено.** `_check_tmp.tscn` (EXIT 0, 0 ERROR/0 WARNING): `lod_found` (узел в сцене, `is_processing`, игрок); `res`: 5 м → `Visual.visible=true`, 80 м → false, 5 м → true, 63 м после far → false (`hyst_off`), после near → 63 м → true (`hyst_on`); `npc` (спавн в тесте — `ColonyManager` держит жителей спящими): 10 м → Visual true / `Model.is_processing=true`; 60 м → false/false, `is_physics_processing=true`, `HealthBar` не трогается; 10 м → обратно; `creature`: то же, `hb_untouched=true`; `respawn_guard` (`queue_free` + `_refresh`) без ошибок; `no_player` (`remove_from_group("player")` → `_refresh`, затем вернуть) без ошибок, `restored=true`; `orphan=0`. Финальные прогоны: `--import` EXIT 0 (0 ERROR/0 WARNING); `--quit-after 300` EXIT 0 (0/0), «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз; ItemDB 128, RecipeDB 115; `Get-Process Godot*` пусто; `user://saves` пуст; `_check_tmp.*` удалены (`git status -- _check_tmp* _c_*` пусто). В F5 не проверялось: LOD/вид анимаций вдали (ресурсы 60/66 м, NPC/существа 45/50 м, заморозка анимации кавмена, `HealthBar`/`QuestMarker`).

**Ревью.** MAJOR — безусловное включение `HealthBar`/`QuestMarker` LOD (мигание с владельцами) — исправлен: billboard-блок и константы `BILLBOARD_*` удалены, LOD только `Visual.visible` + `Model.set_process`; повторное ревью после уборки: MAJOR нет (`BILLBOARD`/`with_billboards`/`HealthBar`/`QuestMarker` в файле отсутствуют). MINOR — `Model.set_process(false)` останавливает анимацию кавмена вдали (атака не проигрывается до возврата) — принято как осознанное (на 45+ м безвредно). NIT — `_acc -= TICK`, `show` → `vis_on` — исправлены; `ext_resource` без `uid=` (как у соседних) — оставлено. Открытые NIT из прошлых этапов: `main_menu._load_slot` ветка `not has_save` без refresh; старые сейвы без `origin_item_id` для ground-построек; выбор сундука только по ближайшему кандидату (`build_manager.gd:396–401`); `get_all()` → `get_total_count()` (`:399`) и `as Dictionary` → проверка `is Dictionary`; `skills_panel.gd:152` список групп уже, чем у `quest_panel`; `Input.is_key_pressed(KEY_SHIFT)` в `pressed`; разные клавиши ремонта `BuildPiece` (Shift+ПКМ) vs предметы/ground (R).

## Этап 14 — памятка клавиш из InputMap + единый формат отказов (28.12.2026)

**Решено.** Закрыт этап 14 из двух частей. (14A) Памятка клавиш строится из `InputMap`, а не из рукописного текста `HELP_TEXT` в меню паузы: новый `HelpPanel` (`CanvasLayer`, `layer = 35`) читает привязки через `key_text(action)` и показывает либо многострочное окно по F1, либо одну строку в меню паузы (`single_line()`). Открытие по F1 (действие `help` = `KEY_F1`), закрытие по F1/Esc; если открыто другое меню — F1 не открывает памятку и не помечает событие handled. (14B) Единый формат отказов: `Events.clean_message(text)` снимает пробелы, пустое → `""`, хвостовые `.` (но не `…`), первую букву делает заглавной; `hud.gd _show_message` чистит текст и не показывает пустое. Добавлялись `Events.fail`/`notify`, но удалены как мёртвый код (хватает `action_failed`/`notice` через HUD). Альтернативы: оставить `HELP_TEXT` строкой — отклонено (расходится с `InputMap`); отдельные `fail`/`notify` — отклонено (не нужны). Открытые NIT: `skills_panel.gd:152` список групп уже, чем у `quest_panel` (не этап 14); `Input.is_key_pressed(KEY_SHIFT)` в `pressed` (ещё с этапа 13).

**Код.**
- Новый `modules/ui/help_panel.gd` (`class_name HelpPanel extends CanvasLayer`, 185+ строк) и `modules/ui/help_panel.tscn` (6 строк) — `layer = 35`, группа `"help_panel"`, `ACTION_LABELS` (19 действий), `OTHER_GROUPS` (8 групп), `static func key_text(action)` (InputMap → `Tab`, `ЛКМ`/`ПКМ`/`СКМ`, `F1`, `Space`, `W / Up`; склейка `" / "`, fallback `"—"`), `multiline()` (19 строк через `\n`), `single_line()` (через `" · "` + `ESC — пауза`), `_unhandled_input` (F1 toggle, Esc закрыть; при открытом другом меню F1 не открывает и не помечает handled), `_set_open` (`hold_ui`/`release_ui`), UI строится кодом, `UiTheme.apply_window(_root)`.
- `core/scripts/game_input.gd:25,50` — действие `help` = `KEY_F1`.
- `main.tscn:27,319` — `ext_resource help_panel.tscn id="32_help"`, узел `HelpPanel`.
- `modules/ui/pause_menu.gd` — `HELP_TEXT` удалён, `_help_label.text = HelpPanel.single_line()` (`:217`), в `OTHER_GROUPS` (`:14`) добавлен `"help_panel"`.
- `modules/ui/skills_panel.gd:152`, `modules/ui/quest_panel.gd:260,286`, `modules/ui/inventory_panel.gd:398` — `"help_panel"` в списки закрытых меню (`_is_other_menu_open`).
- `autoload/events.gd:121–128` — `static func clean_message(text)` (strip_edges, пустое → `""`, снимает хвостовые `.` (не `…`), первая буква в upper); `hud.gd:587` `_show_message` чистит текст через `Events.clean_message`, пустое сообщение не показывается (цвета 2.6 с не тронуты).

**Проверено.** `_check_tmp.tscn` (EXIT 0, 0 ERROR/0 WARNING): `InputMap` `help`=F1; `key_text`: inventory=Tab, attack=ЛКМ, interact=ПКМ, sprint=Shift, help=F1, jump=Space, move_up=`W / Up`, quick_save=F6, ни одного «—»; `multiline` 19 строк, `— —` нет; `single_line` 351 символ, `ESC — пауза` есть; `_set_open(true)` → `visible`, `_lines_label.text == multiline()`, `ui_mode=true`, закрытие → `ui_mode=false`; `_unhandled_input`: F1 open/close, `ui_cancel` закрывает, при открытом сундуке F1 заблокирован; пауза: Label = `single_line()`, содержит «ПКМ»/«Tab»; `clean_message`: `"  нет места.  "` → `"Нет места"`, `""` → `""`, `"уже"` → `"Уже"`; HUD: `action_failed("  Нет места. ")` → текст `"Нет места"`, пустое игнорируется, `notice("Вы напились воды.")` → `"Вы напились воды"`; регресс: `InventoryPanel` open/close; `orphan=0`. Финальные прогоны: `--import` EXIT 0 (0 ERROR/0 WARNING, зарегистрирован `HelpPanel`); `--quit-after 300` EXIT 0 (0/0), «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз; ItemDB 128, RecipeDB 115; `Get-Process Godot*` пусто; `user://saves` пуст; `_check_tmp.*` удалены; `help_panel.gd.uid` создан (untracked). В F5 не проверялось: памятка по F1 (вид окна, ESC, закрытие при других меню), строка подсказки в меню паузы.

**Ревью.** MAJOR (`help_panel.key_text` фильтр `kev.pressed` отбрасывал InputMap-события с `pressed=false`) исправлен — фильтр убран; добавлен `help_panel` в списки меню `pause_menu`/`skills_panel`/`quest_panel`; `Events.fail`/`notify` удалены как мёртвый код. После фиксов: MAJOR нет, MINOR нет. Открытые NIT: `skills_panel.gd:152` список групп уже, чем у `quest_panel` (не этап 14); `Input.is_key_pressed(KEY_SHIFT)` в `pressed` (ещё с этапа 13).

## Этап 13 — инвентарь/сундук: сортировка, сплит стека, Shift+ЛКМ, тултипы (28.12.2026)

**Решено.** Закрыт этап 13: инвентарь игрока и сундук получили сортировку, ручное деление стека (Shift+ЛКМ — половина в свободный слот или в другой контейнер) и тултипы предметов. Слияние, разбивка по `max_stack` и порядок — в `InventoryComponent.sort_slots()` (одна логика для обеих панелей): слоты с пустым `data` сливаются по `id`, слоты с непустым `data` (инструменты с durability) не сливаются, порядок — `[ItemDB.get_type(id), name, id]`. `split_stack(index)` кладёт в новый слот половину стека (`int(count/2)` в новый, остаток в исходный: `count 9` → 5 + 4), `data.duplicate(true)`. Перенос половины в другой инвентарь — `split_transfer_to(target, index)` по фактически добавленному. В обеих панелях кнопка «Сортировать», тултип непустого слота через `UiTheme.item_tooltip(String(id), ItemDB.get_stats_text(String(id)))`, Shift+ЛКМ в обработчиках слотов; на пустом/одиночном стеке Shift+ЛКМ работает как обычное действие (полный перенос / `use_inventory_slot`), отказы — через `Events.action_failed`. Открыто осознанно: проверка Shift через `Input.is_key_pressed(KEY_SHIFT)` в `pressed` (NIT).

**Код.**
- `modules/inventory/inventory_component.gd` (+~80 строк): `sort_slots()` (`:271`) — слияние слотов с пустым `data` по `id`, разбивка по `ItemDB.get_max_stack`, `sort_custom` по ключу `[ItemDB.get_type(id), name, id]`, слоты с непустым `data` не сливаются, `_emit_changed()`; `split_stack(index) -> bool` (`:301`) — половина стека в новый слот (`data.duplicate(true)`), проверка capacity, `count <= 1`/пустой/полный → `false`; `split_transfer_to(target, index) -> bool` (`:317`) — перенос половины стека в другой инвентарь по фактически добавленному, guard `has_method("add_item")` и `has_method("get_count")`, `remove_at` при 0.
- `modules/ui/storage_panel.gd` — кнопка «Сортировать» в header (после «Взять всё»), `_on_sort_pressed()` → `chest_inv.sort_slots()` + `_request_refresh`; тултип непустого слота `UiTheme.item_tooltip(String(id), ItemDB.get_stats_text(String(id)))`; Shift+ЛКМ в `_on_chest_slot_pressed`/`_on_player_slot_pressed` — `split_transfer_to`, при пустом/`count <= 1` — обычный полный перенос, отказы `Events.action_failed`: «Инвентарь полон»/«В сундуке нет места».
- `modules/ui/inventory_panel.gd` — `HBox` с кнопкой «Сортировать» над сеткой во вкладке INVENTORY, `_on_sort_pressed()` → `_player.inventory.sort_slots()` + `_refresh`; тултип слота через `UiTheme.item_tooltip`; Shift+ЛКМ в `_on_slot_pressed` — `split_stack`, при `count <= 1`/пустом — `use_inventory_slot`; отказ «Инвентарь полон»; `_refresh()` в конце.

**Проверено.** `_check_tmp` (EXIT 0, 0 ERROR/0 WARNING): sort — суммы 9/3 до/после совпали, порядок `[wood, small_stone]`, стеки ≤ `max_stack`, 3 слота → 2; слот с `data {"quality": 1}` не слит (count 2, data сохранён), total wood 6; `split_stack` 9 → 5+4 (total 9), capacity 1 → `false` (9 не изменено), count 1 → `false`, пустой индекс → `false`; `split_transfer_to`: сундук — игрок 5, сундук 4, total 9; полный сундук (18 слотов) → `false`, у игрока 9; `null` → `false`; кнопка «Сортировать» в `StoragePanel` — порядок сундука `[wood, small_stone]`, tooltip содержит имя; `InventoryPanel` — UI-порядок совпал с прямым `sort_slots()` `["wood", "small_stone"]`, tooltip содержит имя, HERO-вкладка открывается; регресс: `use_inventory_slot(cooked_meat)` 2 → 1, `transfer_slot_to` сундук→игрок ok (wood 2, сундук пуст); `orphan=0`. Финальные прогоны: `--import` EXIT 0 (0 ERROR/0 WARNING), `--quit-after 300` EXIT 0 (0/0), «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз; ItemDB 128, RecipeDB 115; `Get-Process Godot*` пусто; `user://saves` пуст; `_check_tmp.*` удалены (`git status -- _check_tmp* _c_*` пусто). В F5 не проверялось: сортировка и тултипы в панелях, Shift+ЛКМ в сундуке/инвентаре (включая одиночный стек и полный контейнер).

**Ревью.** MAJOR нет; 2 MINOR закрыты в этом же заходе (guard `has_method("get_count")` в `split_transfer_to`; Shift+ЛКМ на одиночном/пустом стеке — без ложного «Инвентарь полон»). Открытый NIT: `Input.is_key_pressed(KEY_SHIFT)` в `pressed` — срабатывает на отпускание ЛКМ, ок, если Shift держат до конца клика.

## Этап 12 — hp и ремонт построек-предметов по R (28.12.2026)

**Решено.** Закрыт этап 12: постройки-предметы (`torch`, `chest`, `stone_lamp`, `drying_rack`) получили hp/ремонт как `BuildPiece` (10.3/10.5), но по своей клавише R, а не Shift+ПКМ (ПКМ у сундука — открытие, у лампы/грядки — взаимодействие). Общая логика ремонта вынесена в `core/scripts/repair_helper.gd` (`RepairHelper` без `class_name`, подключается `preload`): шаг 25 % `max_hp`, стоимость шага — доля от `cost` постройки, откат списанного при нехватке, единые тексты отказов через `Events.action_failed`. `campfire`/`shelter` (ground-сцены) получили `repair()` и подсказку `hint` без изменения `_on_interact`/`_break`. Клавиша R добавлена в `InputMap` (`&"repair"`) и обрабатывается в `player.gd` отдельно от режима стройки. В группу `build_piece` предметы не добавлялись (иначе налёты считали бы их целями осады). Альтернативы: ремонт предметов ПКМ/Shift+ПКМ — отклонено (конфликт с открытием сундука и единой клавишей взаимодействия); свой класс `class_name` для хелпера — отклонено (`preload` без импорта типа). Открыто осознанно: разные клавиши ремонта (`BuildPiece` — Shift+ПКМ, предметы и ground-сцены — R) — к этапу 14; `destroy_piece` для предметов не эмитит `building_removed` (существующая схема campfire/shelter).

**Код.**
- Новый `core/scripts/repair_helper.gd` (без `class_name`, `extend RefCounted`, `const BuildData := preload("res://data/build/build_data.gd")`) — `REPAIR_STEP = 0.25`; `step_cost(cost, hp, max_hp)` (`heal = minf(max_hp*REPAIR_STEP, max_hp-hp)`, `ceil(cost*heal/max_hp)` только > 0); `cost_text(need)`; `inventory_of(actor)` (`actor.get("inventory")`, фолбэк на игрока группы, `has_method("has_item")`); `try_repair(actor, cost, hp, max_hp) -> float` — `-1.0` отказ, эмиты `Events.action_failed`: «Нет рецепта для ремонта», «Постройка цела», «Нужен инвентарь для ремонта», «Нужны материалы для ремонта: …», откат списанного через `add_item`; `minf(max_hp, hp + max_hp*REPAIR_STEP)`; `hint(hp, max_hp, cost)` → « · R — починить (…)».
- `data/build/build_data.gd` — `ITEM_HP` (torch 30, chest/stone_lamp/drying_rack 60), `get_item_hp(item_id)`.
- `modules/building/torch.gd`, `chest.gd`, `stone_lamp.gd`, `drying_rack.gd` — `hp`/`max_hp` из `get_item_hp`, `take_damage`/`is_alive`/`get_hp`/`set_hp`/`_break`/`repair`, `"hp"` в `get_save_data`/`load_save_data`, `can_interact` (torch — `is_alive() and hp < max_hp - 0.01`, остальные — `is_alive()`), подсказка «R — починить» через `hint`; в группу `build_piece` НЕ добавлены; `torch.gd:83–84` — эмит `interact_target_changed` только при `can_interact()`.
- `modules/building/campfire.gd`, `shelter.gd` — `repair()` (cost из `BuildData.get_element(&"campfire"/&"shalash")["cost"]`) + `hint` в промпт; `_on_interact`/`_break` не тронуты.
- `core/scripts/game_input.gd` — `_ensure(&"repair")`, `_add_key(&"repair", KEY_R)` (идемпотентно).
- `modules/player/player.gd` — `:474–475` ветка `if event.is_action_pressed(&"repair") and not _build_mode and not _placing:` в `_unhandled_input`; `_try_repair_target()` (`:537`) — проверки `_build_mode`/`_placing`/`_camera_rig.is_ui_mode()`, `is_instance_valid(current_target)`, `has_method("repair")`.

**Проверено.** `_check_tmp` (EXIT 0, 0 ERROR/0 WARNING): hp max 30/60/60/60/80/120, `take_damage(50%)` → половина; `step_cost({sticks 2, vine 2}, 15, 30) = {sticks 1, vine 1}`; torch 15 → 22.5 (sticks 0, vine 0); повтор без материалов → 22.5 + «Нужны материалы для ремонта: Палочки 1, Лиана 1»; целый → 30 + «Постройка цела», sticks 2 не списаны; частичная нехватка → 15, sticks 1; `InputMap.has_action(&"repair") = true`, `_try_repair_target()` → 22.5; save/load: chest 24, torch 12 (меты `origin_dynamic`/`origin_scene_path`/`origin_item_id`), campfire 50 → save → 80 → load → 50; непустой сундук по X → false + «В сундуке есть предметы», пустой → true + chest 1; `BuildPiece` wall 300 → 150 → ремонт (wood 2, stone 1) → 225 → `remove_piece` true, возврат wood 3; NPC-костёр → false + «Нечего сносить»; `orphan=0`. Финальные прогоны после фиксов: `--import` EXIT 0 (0 ERROR/0 WARNING), `_check_tmp.tscn` EXIT 0 (0/0); `--quit-after 300` — строка «761/81, 128/115» — TODO (обновляется tester'ом, подтвердить отдельно). В F5 не проверялось: урон и ремонт факела/сундука/лампы/грядки по R, подсказка «R — починить», ремонт костра/шалаша, сейв hp предметов.

**Ревью.** MAJOR нет; 3 MINOR закрыты в этом же заходе (`repair_helper.gd:55` — эмит `action_failed` «Постройка цела» при пустом `need`; `player.gd:474` — не глотать R в режиме стройки; `torch.gd:83–84` — эмит `interact_target_changed` только при `can_interact()`). Открытые NIT: разные клавиши ремонта (`BuildPiece` — Shift+ПКМ, предметы — R) — к этапу 14; `destroy_piece` для предметов не эмитит `building_removed` — существующая схема `campfire`/`shelter`.

## Низ построек на земле, коллизия ступеней, снос предметных построек по X (28.12.2026)

**Решено.** Три правки по стройке. (1) Вертикаль: корень `BuildPiece` — точка земли, поэтому ветви `_build_visual`/`_build_collision` (foundation, `door_wall`/`plank_door_wall`/`brick_door_wall`, stairs, roof, `_`-ветка `wall`/`plank_wall`/`brick_wall`/`pillar`/`ceiling`) подняты так, что низ геометрии = 0; `door` не тронут; у `roof` убрана `roof_base`, скаты на `slope_half = (0.2*cos(PI/6) + 2.2*sin(PI/6))/2` = 0.6366 (фактическая высота 1.273), в данных `size.y` 0.8 → 1.28. Призрак получил дочерний `GhostBox` со смещением `size.y * 0.5`. (2) Коллизия ступеней: 5 боксов 1:1 с визуалом (раньше коллизии не было вовсе). (3) Снос предметных построек: X по динамическому узлу снимает его с возвратом предмета и эмитом `Events.building_removed` (раньше X искал только клетки `_pieces_by_cell`, у `block.gd`/`torch.gd`/`stone_lamp.gd`/`drying_rack.gd` сноса не было). Альтернативы: подъём корня вместо подъёма геометрии — отклонено (сокеты/сейв на позиции земли); снос через `take_damage` у предметных построек — отклонено (лишние HP-поля), выбран точечный `remove_dynamic_near`. Открыто осознанно: `door_wall*` теперь с проёмом и проходимой коллизией (это дверной проём).

**Код.**
- `modules/build/build_piece.gd` — `_build_visual`/`_build_collision`: `foundation` :228–237, `door_wall`/`plank_door_wall`/`brick_door_wall` :239–243 (стойки+перекладина), `stairs` :258–262, `roof` :264–267, `_`-ветка (`wall`/`plank_wall`/`brick_wall`/`pillar`/`ceiling`) :270 подняты до низа 0; `roof` без `roof_base`, `slope_half` = 0.6366; ветка `&"stairs"` в `_build_collision` :280–285 — 5 боксов `2.0×0.5×0.8`, `y = -1.25 + 0.25 + 0.5*i + _base_size.y*0.5`, `z = -1.6 + 0.8*i`; `door` не тронут.
- `modules/build/build_ghost.gd` (:8, :14–17, :36–40) — дочерний `MeshInstance3D "GhostBox"`, меш ставится ему с `position.y = size.y * 0.5` (призрак 0…`size.y`), материал/прозрачность прежние.
- `data/build/build_data.gd:19` — `roof` `size.y` 0.8 → 1.28 (x/z и прочие поля не тронуты).
- `modules/build/build_manager.gd` — `:14` `ITEM_META = "origin_item_id"`; `:349–407` `remove_dynamic_near(point, radius := 2.0) -> bool` (перебор `saveable`, фильтры `DYNAMIC_META`, не `BUILD_MANAGED_META`, наличие `SCENE_META`, не `is_queued_for_deletion()`, `absf(dy) <= 2.5`, XZ ≤ radius; ground-сцены `GROUND_SCENES` без `ITEM_META` не снимаются — MAJOR: костёр NPC; id из `ITEM_META`, fallback — перебор `ItemDB.get_all_ids()`/`get_place_scene` только для не-ground; нет игрока/инвентаря → `Events.action_failed.emit("Нужен инвентарь для сноса")`; `add_item == false` → «В инвентаре нет места для сноса» (узел остаётся); `Events.building_removed.emit` → `queue_free`); `:409–413` `_is_ground_scene(scene_path)`.
- `modules/player/player.gd:1050` — мета `origin_item_id` при постановке; `:489–492` — `elif _build_manager.remove_dynamic_near(dem_aim)` после неудачного `remove_piece` (`set_input_as_handled`/`return` в обеих ветвях).
- `modules/save_system/save_manager.gd` — `:25` константа, `:276` поле `"item_id"` в payload динамического узла, `:416–418` восстановление меты (пустая строка → не ставится, старые сейвы грузятся).

**Проверено.** Вертикаль `_check_tmp`: `foundation 0…0.475` (бортик), `wall`/`plank_wall`/`brick_wall`/`pillar`/`stairs`/`door_wall* 0…2.5`, `ceiling 0…0.3`, `door 0…2.28` (не тронута), `roof 0…1.273`; низ всех коллизий ≥ 0; призрак `wall 0…2.5`, `door 0…2.2`, `foundation 0…0.4`, `roof 0…1.28`; сейв wall/door (`cell/rot/hp/is_open`) цел; сокеты у всех `y = 0.0` (стыковка не изменилась). Ступени: 5 коллизий, `y = 0.25/0.75/1.25/1.75/2.25`, диапазоны `0…0.5 … 2.0…2.5`; `roof` коллизия `(4.0, 1.28, 4.0)` 0…1.28; `door` 3 коллизии (лист 0…2.05, стойки 0…2.2) не тронуты; `orphan=0`. Снос: факел игрока `ok=true, torch +1, removed=1`; NPC-костёр `ok=false, alive=true, removed=0, inv_same=true`; после `save_game` payload `item_ids=["torch"]`, после `load_game` мета `origin_item_id="torch"`, снос `torch +1`; вертикаль `+6 м → false`, `+2 м → true`; без игрока `false` + 1 `action_failed`; полный инвентарь (9/9) → `false`, узел жив, `action_failed=1` «В инвентаре нет места для сноса»; регресс `BuildPiece` wall: `remove_dynamic_near` false, `remove_piece` true, `_pieces 1→0`, `wood +4/stone +1`; `orphan=0`. Прогоны: `--import` 0/0; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128 / RecipeDB 115; временных файлов нет, процессов нет. В F5 не проверялось: реальный подъём игрока по ступеням, коллизия при `rot_steps != 0`, вид призрака и построек по земле, снос по X у игрока.

**Ревью.** Вертикаль/призрак: MAJOR нет; MINOR (`roof size.y`, отсутствие коллизии ступеней) закрыты, NIT `roof_base` закрыт; открытые NIT: бортик фундамента 0.475 при `size.y 0.4`, верх накладки двери 2.28 при `size.y 2.2`, `door_wall*` теперь с проёмом и проходимой коллизией (осознанно — дверной проём). Снос: MAJOR (NPC-костёр) закрыт, MINOR (`is_queued_for_deletion`, вертикаль, `action_failed`) закрыты, NIT — литералы мет → константы (сделано); дублей `place_scene` в `ItemDB` нет (сравнение перебором однозначно).

## Стартовая площадка: травяной биом; откат квестов при сносе (28.12.2026)

**Решено.** Стартовая площадка красилась водным материалом: `Terrain.height_at` внутри `FLAT_RADIUS` возвращает ровно `SEA_LEVEL` (0.0), `biome_at_height` при `h <= SEA_LEVEL` даёт `water`, а текстуры воды нет — сплошной тинт 0.16/0.36/0.52 (спавнер ресурсов круг уже считал сушей, `world_spawner.gd:272–279 _is_dry`). Решение: в круге `FLAT_RADIUS` биом меша — `grass` без учёта высоты, в кольце до `2*FLAT_RADIUS` при `h <= SAND_MIN` (0.05) — тоже `grass`; прежние ветви 10.11 не тронуты. Второе: снос постройки откатывает прогресс активных `build`/`place`-квестов (`Events.building_removed` → `_dec`), побочно заработал прогресс `build` по `wall`/`trap`/`drying_rack` (у `BuildPiece` нет меты `origin_scene_path`, раньше прогресс не рос). В работе и в записи не считается сделанным: выравнивание вертикали построек и призрака («низ на земле» 0…`size.y`) и снос построек-предметов (`block.gd`/`torch.gd`/`stone_lamp.gd`/`drying_rack.gd`) — они не эмитят `building_removed` и не имеют сноса.

**Код.**
- `modules/world/terrain_chunk.gd` `_build_mesh` (:86–95) — `dx = cx - Terrain.spawn_center.x`, `dz = cz - Terrain.spawn_center.z`, `flat2 = Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS`, `d2 = dx*dx + dz*dz`; `d2 <= flat2` → `"grass"`; `d2 <= flat2 * 4.0 and h_real <= Terrain.SAND_MIN` (0.05) → `"grass"`; иначе прежние ветви (`h_real <= SAND_HEIGHT or >= STONE_HEIGHT` → `biome_at_height` без `_edge_offset`, иначе со сдвигом); `var biome` без мёртвой инициализации; ссылка на `Terrain.FLAT_RADIUS` (24.0), не литерал.
- `autoload/quest_manager.gd` — `:43` подписка `Events.building_removed.connect(_on_building_removed)`; `_dec(quest_id, index, amount=1)` (`maxi(0, before - amount)`, эмит `Events.quest_progress` только при изменении); `_building_item_id(building)` — мета `origin_scene_path` → `_scene_to_item`, иначе `piece_id` (у `BuildPiece`); `_on_building_placed` переведён на хелпер; новый `_on_building_removed` — по активным целям `build`/`place` с совпавшим item (`at_night` для `place` через `_is_night_now()`) вызывает `_dec`; пустой id отсекается (`if item_id == "": return`); guard усилен до `raw != null and String(raw) != ""`.
- `modules/build/build_manager.gd:234` — из entry сейва убрано мёртвое `"level": 1` (при `restore` не читалось; старые сейвы с `"level"` грузятся, чтение через `entry.get`).

**Проверено.** Площадка `_check_tmp`: круг r ≤ 24 — `water_in_flat=0`, `grass_in_flat=140`; кольцо 24 < d ≤ 48 — `water_ring_low=0` (было > 0), при `h > SAND_MIN` `ring_high=144`, `ring_high_diff=0`; вне `2*FLAT_RADIUS` `diff_outside_2r=0`, `edges_vertices=6655` (было 6643), `water_on_land=0`; чанк (0,0) `verts=1024`, шов Δh 0, материал water в круге 0 квадов / grass 28, `build()` ×5 avg 2.18 мс, `orphan=0`. Откат квестов `_check_tmp`: `restore([{"id":"wall",…}])` → `_building_item_id == "wall"`; `building_placed` → `(0,4)→(1,4)`; `remove_piece` → `(0,4)`, эмит `quest_progress` 1 раз, повторный снос `false`; `_inc`×3 → `(3,4)`, `_dec`×5 → `(0,4)` (не отрицательный); `get_save_data()` keys `[id,cell,rot,hp]`, `has_level=false`, `hp=210.0`; `restore` со старым entry с `"level": 1` → `pieces=1`, `hp=210.0`; `orphan=0`, 0 ERROR/WARNING. Прогоны: `--import` 0/0; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128 / RecipeDB 115. В F5 не проверялось (цвет травы; плоскость `Sea` стоит на y = 0 и совпадает с площадкой — возможен z-fighting, `main.tscn`/`sea_follower.gd` без слова пользователя не трогали).

**Ревью.** Площадка: MAJOR нет; MINOR (кольцо воды) и NIT (ссылка `Terrain.FLAT_RADIUS`, мёртвая инициализация) закрыты этой же правкой. Откат квестов: MAJOR нет; открытый MINOR — постройки, поставленные предметом (`block.gd` — стены/дверь/забор/лестница/ловушка, `torch.gd`, `stone_lamp.gd`, `drying_rack.gd`), не эмитят `building_removed` и не имеют сноса (`take_damage`/`_break`/`queue_free` отсутствуют, X-снос в `player.gd:485–492` ищет только клетки `_pieces_by_cell`) — следующий шаг. NIT: цель `build item:"wall"` не считает `plank_wall`/`brick_wall`; нечисловой `hp` в `restore` пропускает всю запись; `_dec` не проверяет `_completed` сам (безопасно — вызывается только по `_active`).

## Ремонт построек по ПКМ в `BuildPiece`; 10.8 закрыт (28.12.2026)

**Решено.** По слову пользователя сделать ремонт построек вместо долга: ПКМ у повреждённой постройки чинит шагами по 25 % `max_hp` за материалы (Древесина 2, Камень 1 на полный ремонт). У двери тоггл остаётся на ПКМ, ремонт — на Shift+ПКМ, антирепет тоггла по `Input.is_action_just_pressed("interact")` (программный путь `actor == null` без проверки). Ремонт по удержанию ПКМ — осознанно (шаги по 25 %, до 4). Ground-сцены (`campfire`/`workbench`/`bed`/`shelter`) ремонта не получили — ПКМ у них занят готовкой/верстаком/сном. Отдельно закрыт 10.8 (`docs/PLAN.md:432–437`): раздел 10 в PLAN/INDEX/STATE согласован, 10.6/10.7 добавят записи по факту. 10.6 — только по слову пользователя, 10.7 — ждёт файлов (9.9/7.3, Q28).

**Код.**
- `modules/build/build_piece.gd` (+~70) — `const REPAIR_STEP: float = 0.25`; `can_interact()` = `is_alive() and (piece_id == &"door" or hp < max_hp - 0.01)`; `get_interaction_prompt()` — дверь: «ПКМ — открыть/закрыть дверь» (+ « · Shift+ПКМ — починить (Древесина 2, Камень 1)» при повреждении), не-дверь повреждён: «ПКМ — починить (…)», иначе `""`; `interact(actor)` — дверь без Shift: антирепет `actor != null and not Input.is_action_just_pressed("interact")` → return, затем тоггл, иначе `_try_repair(actor)`; `_repair_cost()` — `heal = minf(max_hp*0.25, max_hp-hp)`, `need = ceil(cost*heal/max_hp)` только > 0; `_repair_cost_text` через `BuildData.cost_text({"cost": need})`; `_inventory(actor)` — `actor.get("inventory")` → fallback на игрока из группы, проверка `has_method("has_item")`; `_try_repair` — нет инвентаря → `Events.action_failed.emit("Нужен инвентарь для ремонта")`; цела → «Постройка цела»; нехватка → «Нужны материалы для ремонта: …»; списание по одному с откатом `add_item` при отказе `remove_item`; `set_hp(minf(max_hp, hp + max_hp*0.25))`.
- `docs/PLAN.md:433` — 10.8 статус «сделано частично» → СДЕЛАНО; `docs/INDEX.md:5–6` — записи раздела 10 в HISTORY и статусы 10.5/10.8; `docs/STATE.md` — ремонт, 10.8, следующий шаг.

**Проверено.** `_check_tmp`: стена 300→100 + инвентарь (wood 50/stone 50) → `interact(dummy)` hp 175, wood 48, stone 49; до полного `steps=2`, hp 300, `can=false`, `_repair_cost()=={}`; пустой инвентарь → `action_failed` «Нужны материалы для ремонта: …», hp без изменений; без инвентаря → «Нужен инвентарь для ремонта»; дверь программно `interact(null)` → `false→true→false`; дверь `interact(dummy)` без нажатия → `is_open` не меняется; `_try_repair` двери 100→137.5, до 150; полная дверь `can=true`, промпт только «открыть дверь»; мёртвая (`hp<=0`) `can_interact=false`; `orphan=0`. Прогоны: `--import` 0/0; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128 / RecipeDB 115; временных нет; `Get-Process Godot*` пусто. В F5 не проверялось.

**Ревью.** MAJOR/MINOR нет; оба MINOR закрыты в этом же заходе (антирепет тоггла, сообщение при null-инвентаре). NIT: переплата на хвосте < 25 % (`ceil`), длинная строка промпта у двери (~600 px при 800 px лейбла), rollback-гонка нереалистична, `_inventory` примет любой `Node` с `inventory`+`has_item`. Долг `guide_overlay.gd:197` («разбор и ремонт — во взаимодействии») теперь правдив для `BuildPiece`; у ground-сцен ремонта нет.

## 10.5 — дверь `door` в `BuildPiece`: створка, ПКМ-открытие, сейв `"open"`; NIT 10.11 (28.12.2026)

**Решено.** Закрыть 10.5 (`docs/PLAN.md:408–415`, Q9/Q17, по слову пользователя): дверь — часть `BuildPiece` с веткой `&"door"`, открытие по ПКМ через duck-typing API `player.gd` (`can_interact`/`get_interaction_prompt`/`interact`), состояние `"open"` в сейве через `get_extra_state()`/`apply_extra_state()`. Ремонт построек не реализован (подсказка `guide_overlay.gd:197` обещает разбор и ремонт — кандидат в долг STATE). Попутно закрыт NIT 10.11: `_edge_offset` не считается для воды/камня/снега (где влажность не нужна). 10.6 (возврат переключателей) — только по слову пользователя (не включать без прямого слова), 10.7 — ждёт файлов (9.9/7.3, Q28), 10.8 — закрыть после 10.5/10.7.

**Код.**
- `modules/build/build_piece.gd` (+~100) — поля `is_open`, `_door_pivot`, `_door_shape`, `_door_tween`; ветка `&"door"` в `_build_visual`: стойки 0.08×2.2×0.15 на (±0.46,1.1,0) (низ на земле), перекладина 1.0×0.08×0.15 на y=2.24, `DoorPivot` в (-0.46,0,0), полотно 0.92×2.05×0.08 (центр +0.46,1.025), 3 планки, ручка; ветка `&"door"` в `_build_collision`: 2 стойки 0.08×2.2×0.2 + `_door_shape` `DoorShape` `BoxShape3D (0.92,2.05,0.16)` в (0,1.025,0), `_base_size`-бокса у двери нет; `_add_part` → `_add_part`/`_add_part_to(parent, …)`; API duck-typing под `player.gd`: `can_interact()` (`door` и `is_alive()`), `get_interaction_prompt()` («ПКМ — открыть/закрыть дверь»), `interact()` → `_toggle_door()` (`Audio.play(&"door_close" if is_open else &"door_open", -6.0, 0.05)`, Tween −95°/0° за 0.25 с, старый твин `kill()`, `_door_shape.set_deferred("disabled", is_open)`), `set_door_open(open, instant)` (guard `piece_id != &"door"` первым), `get_extra_state()` → `{"open": is_open}` только для door, `apply_extra_state(d)` (читает `d.get("open", false)`, мгновенно, без звука/твина).
- `modules/build/build_manager.gd` — `:238` в entry BuildPiece подмешиваются ключи `get_extra_state()`; `:325` — `apply_extra_state(entry)` после `set_hp` в `restore` (старые сейвы без `"open"` → закрыта; у не-двери формат прежний).
- `modules/world/terrain_chunk.gd` (:86–92, NIT 10.11) — `h_real` считается первым, при `h_real <= WorldGenConfig.SAND_HEIGHT or h_real >= WorldGenConfig.STONE_HEIGHT` биом берётся без `_edge_offset` (`Terrain.biome_at_height(cx, cz, h_real)`), иначе со сдвигом; биом ни в одной клетке не изменился.

**Проверено.** `_check_tmp`: дверь — `wall_open=false` (guard), `door_open=true`, `door_disabled=true`; двойной `interact` без ожидания → `is_open=false`, `pivot_rot=0`, `tween_valid=false`, 0 ERROR; проходимость ранее: закрыта — `DoorShape` ловит бокс 0.5×1.6×0.5 в проёме (rot 0 и 1), открыта — 0 пересечений; сейв `door_entry={… hp:140.0, open:true}`, у `wall` ключа нет; `restore` → `is_open=true, disabled=true, pivot_rot=-1.6581`; `apply_extra_state({})` → закрыта. Чанк: verts 1024, шов Δh 0, `build()` ×5 avg 2.05 мс, `orphan=0`; `edges_vertices` 6629 == old 6629, вода только при h ≤ 0.05 (`water_on_land=0` по 20×20 чанкам, `water_total=19307`). Прогоны: `--import` 0/0; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128 / RecipeDB 115; временных нет; `Get-Process Godot*` пусто. В F5 не проверялось.

**Ревью.** MAJOR/MINOR нет; NIT закрыты в этом же заходе (guard `is_open`, `kill` твина, пропуск `_edge_offset` вне влажности). За пользователем: F5 (вид створки/проёма, дверь вровень с `door_wall` по земле; у `wall` бокс по-прежнему с центром в y=0).

## 10.11 — сглаживание границ биомов (28.12.2026)

**Решено.** Закрыть 10.11 (`docs/PLAN.md:446–451`): границы песок/трава и песок/вода шли ступенями по клеткам 4 м. Сглаживать только визуал без смены логики: биом клетки меша брать по точке, сдвинутой 2D-шумом (для влажности), а высотные пороги (вода/песок/камень/снег) — по реальной высоте клетки. `biome_at` (спавн) и `height_at` (коллизия) не менять. 10.5/10.6 — по слову пользователя, 10.7 — ждёт файлов, 10.8 — документы после.

**Код.**
- `modules/world/terrain_chunk.gd` (+35/−1) — `EDGE_WARP = 12.0`, `EDGE_FREQ = 0.06`, статики `_edge_noise`/`_edge_seed`, `_ensure_edge_noise()` (seed `Terrain.world_seed + 909`, SIMPLEX_SMOOTH, FBM 2 окт., gain 0.4), `_edge_offset(x,z)` (два сэмпла `(x,z)` и `(x+137.3, z+71.7)` × `EDGE_WARP`); в `_build_mesh`: `h_real = Terrain.height_at(cx, cz)` и `Terrain.biome_at_height(cx + off.x, cz + off.y, h_real)` — сдвиг только для `moisture_at`. Не тронуты `_build_chunk` (padded/`HeightMapShape3D`/`col.scale`), `_add_vertex` (нормали/UV/высота), `terrain.gd`, `world_gen_config.gd`, `surface_textures.gd`, материалы (`make_matte`), `height_at`/`biome_at`/пороги; `biome_at` остался без вызовов (публичный API).

**Проверено.** `_check_tmp` (144 чанка): `edges` смен биома 2672 → 3567 (+33 %), доля `aligned` 37.7 % → 34.2 %; вода на клетках с `h > SAND_MIN` (0.05): было 1743 (max h 0.952) → стало 0 (max 0.050); вершины 1024, поверхностей 1..5, материалы `specular_mode=2`/`roughness=1.0`/`metallic_specular=0.0`; коллизия `17×17`, `scale=(4,1,4)`, Δh ≤ 2e-7; шов чанков (0,0)/(1,0) Δh = 0; детерминизм 5/5; `build()` ×5 avg 1.98 мс (бюджет 4000 мкс). Прогоны: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128, RecipeDB 115; временных нет; `Get-Process Godot*` пусто. В F5 не проверялось.

**Ревью.** 2 прохода, MAJOR/MINOR нет. NIT: `_edge_offset` считается и для воды/камня/снега, где влажность не нужна; `terrain.gd:239–240` `biome_at` без вызовов; `terrain.gd:245` — у `spawn_center` `height_at == SEA_LEVEL (0.0)` → биом `water`, стартовая площадка может быть покрашена водным материалом (было и до 10.11, нужен F5); осознанно: визуальный биом у границы расходится со спавном ресурсов (`biome_at` без сдвига) на ширину сдвига влажности.

## 10.10 — HUD: контраст потребностей, перенос статуса; спавн Ура через 3 минуты (28.12.2026)

**Решено.** Закрыть 10.10 (`docs/PLAN.md:439–445`): подписи потребностей были тёмными на тёмной панели, строка статуса обрезалась правым краем. Причина тёмных подписей: `apply_theme()` не вызывался на старте HUD (только через `UiTheme.reapply_all` при загрузке сейва/смене темы), а `_add_need_row` жёстко ставил `Color(UiTheme.FONT)` = `#3B2A1E` (luma 0.179) на панели night (реальная luma ~0.065). Решение: `apply_theme()` в `_ready` + контрастный цвет по luma панели; строке статуса — `autowrap_mode` и ширина от вьюпорта. Отдельно по слову пользователя — первый NPC «Ур» спавнится не сразу, а через 3 минуты (маркера на экране нет, сразу он терялся). Альтернативы: маркер/подсказка на Уре — отложено; таймер спавна вместо мгновенного появления — принято. 10.11/10.5/10.6 — по слову пользователя, 10.7 — ждёт файлов, 10.8 — после.

**Код.**
- `modules/ui/hud.gd` — `apply_theme()` в `_ready` после `_build_build_panel()`; новый хелпер `_need_label_color(pal)` (luma 0.299/0.587/0.114; при |Δluma| < 0.5 — явный контрастный цвет `0.96,0.95,0.92` на тёмной / `0.23,0.16,0.12` на светлой); `_build_village_panel`: ширина `clampf(viewport.x * 0.45, 240, 560)`, offsets `-580…-20`, `offset_bottom 110.0`, `autowrap_mode = TextServer.AUTOWRAP_WORD_SMART`; `_effects_label` top 114…138, `_fps_label` top 142…166. Тексты `colony_manager.get_status_text`, шкалы, хотбар, тема/палитры не тронуты.
- `autoload/colony_manager.gd` — `@export friend_spawn_delay: float = 180.0`, поля `_friend_spawn_elapsed`/`_friend_spawned`; `_spawn_friend()` убран из `_begin_new_game`; в `_process` при `Stage.ALONE`, `_world_prepared`, `_friend == null`, `not _friend_spawned` копится `elapsed`, по `>= friend_spawn_delay` → `_spawn_friend()` + `action_failed` («Найдите в чаще живого человека…» — теперь в момент появления); после гибели Ура повторного спавна нет; сброс флагов в `_begin_new_game`, `reset_for_new_world`, `_apply_save_data`; хелпер `_is_adoptable_friend(node)` (:326–337) — только валидный, не в очереди на удаление, живой `Npc` с `faction == "tribe"`, не `raid_raider`/`foreign_npc`/мета `origin_raid`; ветка `colony_friend` перебирает все узлы группы, fallback по группе `npc` — `parent != scene → continue` + фильтр; `_friend_spawned` ставится только для принятого «своего». Радиусы 34–52 м, `is_flat(8.0)`, `< 320 м`, `find_flat_spot` не менялись.

**Проверено.** 10.10 `_check_tmp`: контраст font/tint — cozy 0.596, mint 0.732, night 0.851 (все ok, modulate 1); статус `wrap=3 WORD_SMART`, `size_x=560 ≤ 576`, `lines=2` при 110 символах; `orphan=0`. Ур: сразу после старта `delay=180.0, colony_friend=0, _friend=null, _friend_spawned=false`; при `delay=0.8` Ур появляется (dist 47.5, `flat=true`); налётчик (`raid_raider`, `origin_raid`) и чужак (`foreign_npc`) не перехватывают `_friend` (`friend_null=true, spawned=false` до таймера, затем Ур 51.2 / 37.1 м); мёртвый `tribe`-Npc в группе игнорируется; после `_on_npc_died` — `group=0, spawned=true` (повторно нет); `reset_for_new_world` — флаги 0/false; `orphan=0`. Финальный прогон (10.9 + 10.10 + таймер): `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128, RecipeDB 115; временных нет. В F5 не проверялось.

**Ревью.** MAJOR/MINOR нет (NIT: ширина статуса считается один раз в `_ready` — при ресайзе окна не пересчитывается, для 1280×720 ок; высота 96–110 px может не вместить очень длинный статус колонии; в `_need_label_color` fallback не достигается ни в одной теме — безвреден).

## 10.9 — небо: звёзды и луна в мировых осях (28.12.2026)

**Решено.** Закрыть 10.9 (`docs/PLAN.md:432–438`, приоритет 1, баг пользователя): звёзды и луна «прилипали» к экрану, т.к. `SkyBodies` был ребёнком камеры и жил в её осях. Решение — оставить контейнер ребёнком камеры, но с `top_level = true`: каждый кадр `global_position = _camera.global_position`, `global_rotation = Vector3.ZERO` (следует за камерой, оси мировые); звёзды вращать вокруг мировой вертикали (`rotation.y` по часу дня) вместо `rotation.z`. Также в `docs/PLAN.md:432–453` внесены 10.9–10.11 и новый «Порядок» (по скрину пользователя: тёмные подписи потребностей, обрезанная строка статуса, зубцы границ биомов). Альтернативы: не менять `SkyBodies`/родителя — отброшено (ломает подписку на камеру). 10.10 — HUD, 10.11/10.5/10.6 — по слову пользователя, 10.7 — ждёт файлов.

**Код.**
- `autoload/world_clock.gd` — `_bind_camera` (:121–123): после `_camera.add_child(_sky_bodies)` — `_sky_bodies.top_level = true`, `global_position = _camera.global_position`, `global_rotation = Vector3.ZERO`; `_apply_sky_bodies` (:214–216): каждый кадр при валидной `_camera` — те же `global_position`/`global_rotation` (при `null` не падает); звёзды (:220): `_stars.rotation = Vector3(0.0, deg_to_rad(h * 1.5 + float(_day) * 0.6), 0.0)` вместо `rotation.z`. Формула луны, `_moon_shade.position`, `billboard_mode`, `no_depth_test`, пороги `night_k`, `_apply_lighting`, `reset_for_new_world` не менялись.

**Проверено.** `_check_tmp`: `top_level=true`, `global_rotation=(0,0,0)`, `dpos=0.0000`; поворот камеры на 90° — `star_moved=0.0000`; мировая позиция звезды меняется только с `rot_y` по часу; h12 — `stars_vis=false, moon_vis=false`, h23 — `true/true`; `moon_dist=190.0`; 5 циклов `reset_for_new_world`+`_bind_camera` — `ok=true`, `orphan=0`. Финальный прогон: `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз, ItemDB 128, RecipeDB 115; временных нет. В F5 не проверялось.

**Ревью.** MAJOR/MINOR нет (NIT: синхронизация `_sky_bodies` только в `_apply_sky_bodies` — при `running=false` камера не двигается; `_bind_camera` без `is_instance_valid` при повторном вызове; `position = ZERO` до `top_level` избыточно).

## 10.1–10.4 — панель стройки, пик кадра, HP ground-сцен, поле material (28.12.2026)

**Решено.** Закрыть 10.1–10.4 раздела 10 (`docs/PLAN.md:372–432`): панель стройки со списком 16 элементов (у 7 из 16 `hotkey: 0` — цифрами не выбрать), убрать пик кадра ~100 мс на старте мира, дать HP ground-сценам (костёр/верстак/кровать) по образцу `shelter.gd`, удалить мёртвое поле `material` из `build_data.gd`. Альтернативы: 10.2 — не менять `_load_some`/бюджеты, а заранее создать материалы биомов в `_ready` (`_prewarm_materials()`), т.к. пик — создание материалов в первом кадре; 10.4 — удалить поле (чтений в коде нет). 10.5 (дверь) и 10.6 (переключатели) — только по слову пользователя, 10.7 — ждёт файлов (7.3/Q28).

**Код.**
- `modules/ui/hud.gd` — панель стройки: `VBoxContainer` из 16 `Label` (`BuildData.get_ids()`), `font_size 14`, `outline_size 4`; `_update_build_list` (вызов из `_update_build_ui`, раз в 0.2 с): префикс `"N. "` при `hotkey > 0`, иначе отступ `"   "`, `title` + `cost_text`; активная — `"▶ "` + `UiTheme.palette()["font"]`, неактивные обычные; нехватка материалов (`_player.inventory.has_item`, null-защита) — приглушённый `lack_color`; `visible = false` вне режима стройки; подсказка/«⛔ reason» (`_apply_build_label`) сохранены.
- `modules/world/terrain.gd:86–93` — `_ready` → `_prewarm_materials()` (материалы всех `BIOME_ORDER` через `biome_material()` заранее). `height_at`/`_load_some`/`CHUNKS_PER_FRAME`/`CHUNK_BUDGET_US`/`world_gen_config.gd`/`world_spawner.gd` не тронуты.
- `modules/building/campfire.gd`, `workbench.gd`, `bed.gd`, `shelter.gd`, `modules/build/build_manager.gd` — по образцу `shelter.gd`: `hp`/`max_hp` из `BuildData` (campfire 80, workbench 100, bed 60, shalash 120), `add_to_group("build_piece")`, `take_damage`/`is_alive`/`get_hp`/`set_hp`/`_collect_mats`/`_apply_damage_visual`/`_break`; `get_save_data`/`load_save_data` с `"hp"` у всех четырёх (только `float`/`int` → `set_hp`; прежние поля `fuel/lit/cook`, `station` сохранены); `_collect_mats` у костра пропускает `_flame`; `build_manager.gd`: `get_save_data` пишет `maxf(0.1, snappedf(hp, 0.1))` при `hp > 0`, `restore` пропускает нечисловой/`<= 0` `hp` (`continue`), `saved_hp` применяется только при `> 0`.
- `data/build/build_data.gd` — удалено поле `"material"` (16 вхождений у 16 элементов + упоминание в строке формата `:3`); `title/footprint/size/socket/requires/hp/hotkey/color/cost/ID_ORDER/REFUND/cost_text/refund_of` не тронуты.

**Проверено.** 10.1 `_check_tmp`: 16 строк, подсветка/нехватка/скрытие — OK. 10.2 замер (42 кадра): до `avg 13.55 / p95 17.67 / p99 35.81 / max 57.33` мс (пик — кадр 0; создание материалов `grass 24.8 / dirt 24.8 / sand 28.1 / snow 50.1` мс, ~128 мс), после (3 прогона) `avg 7.75–7.92 / p95 11.13–11.45 / p99 11.85–12.20 / max 28.53–32.05` мс (пик — кадр 0, не `terrain.gd`), цель `max < 50` / `p99 < 16.6` мс достигнута. 10.3 `_check_tmp` `ALL OK`: hp 80/100/60, группа `build_piece`, `take_damage(20)` → 60/80/40 + потемнение `albedo_color`, `set_hp(0)` → `is_alive()` false, `_break` без менеджера → `Events.building_removed` + `queue_free`, `try_place` костра hp 80 → урон → 60 → `restore` 60, мирный `caveman` не бьёт, налётчик (`raider`, `raid_raider`, +2 м) `_find_build_target`/`_do_attack` снижает hp; сейв/загрузка hp 60/80/40/100; `hp 0.03 → 0.1`; `"abc"` в `restore` пропускается; `shalash` сейв/загрузка 100, `{}`/`"abc"` не падают. 10.4: grep `material` в `build_data.gd` = 0, чтений `material` в коде не было. Финальный прогон: `--import` EXIT 0, 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз; ItemDB 128, RecipeDB 115; временных нет; `Get-Process Godot*` пусто. В F5 не проверялось.

**Ревью.** 10.1: MAJOR/MINOR нет (NIT — общий таймер 0.2 с: панель скрывается при выходе с задержкой ≤0.2 с). 10.2: MAJOR/MINOR нет. 10.3: 2 прохода, MAJOR/MINOR нет (NIT: `shelter` выровнен; `0.1` минимум hp — осознанно; недостижимый `continue` при `<= 0`; чужие правки Q23 в `campfire.gd` — норма). 10.4: без замечаний.

## 9.6/9.7 — цены стройки, HP построек, новые стены, кирпич (28.12.2026)

**Решено.** Ответы пользователя Q34 «не дешёво и не дорого» — агенту назначить средние цены; Q35 «ломается врагами, HP от материала: шалаш слабый, дом из деревянных досок крепче, из кирпича ещё крепче»; Q37 «как лучше по логике» — порядок 9.7 (цены) → 9.6 (HP). Сделано: цены 12 элементов заменены заглушками на средние, поле `material` у всех элементов, 4 новых элемента стен из досок и кирпича, предмет и рецепт `brick`; HP построек и урон по ним врагами/налётчиками. Альтернативы: цены подобраны по доступности (старт `stone_age`; `plank` — рецепт `planks` в пилораме с эпохи `tribal`; `nails` — `bronze_age`), ранние элементы из `wood`/`stone`/`sticks`, крепкие — с `plank`/`brick`; `hp` существующих элементов оставлены как были (9.6: shalash 120, campfire 80, workbench 100, bed 60, foundation 500, pillar 250, wall 300, door_wall 300, door 150, ceiling 300, stairs 250, roof 200), новые: plank_wall/plank_door_wall 450, brick_wall/brick_door_wall 700; `REFUND = 0.5` оставлен; осада/`RaidManager` и `creature.gd` не переработаны, `PEACEFUL_TESTING` не тронут.

**Код.**
- `data/build/build_data.gd` — цены (9.7): `foundation` `{wood 10, stone 4}`; `wall`/`door_wall` `{wood 8, stone 2}`; `door` `{wood 4, sticks 2}`; `ceiling` `{plank 3, wood 4}`; `pillar` `{wood 4, stone 1}`; `stairs` `{plank 3, wood 2}`; `roof` `{plank 2, wood 4, sticks 4}`; `shalash` `{wood 8, sticks 6, rope 1}`; `campfire` `{wood 6, small_stone 6}`; `workbench` `{wood 8, stone 5, plank 2}`; `bed` `{wood 8, plank 2, sticks 4, cloth 2}`; комментарий `:5` «Цены подобраны по ценности материалов (9.7)», в описании формата добавлено `material`; `material`: foundation/pillar/campfire — `stone`, wall/door_wall/door/ceiling/stairs/roof/workbench — `wood`, shalash — `thatch`, bed — `plank`; новые после `door` и в `ID_ORDER` после `&"door"`: `plank_wall` («Стена из досок»), `plank_door_wall` («Стена с проёмом из досок»), `brick_wall` («Кирпичная стена»), `brick_door_wall` («Кирпичная стена с проёмом»): footprint `Vector2i(2, 1)`, size `Vector3(4.0, 2.5, 0.3)`, socket `"edge"`, requires `"foundation"`, hotkey 0, material `plank`/`brick`, hp 450/450/700/700, color `Color(0.74, 0.6, 0.4, 1.0)` / `Color(0.62, 0.3, 0.24, 1.0)`, cost `{"plank": 4, "wood": 2}` / `{"brick": 4, "stone": 1}`.
- `data/items/items_data.gd` — предмет `"brick"` «Кирпич» (`resource`, stack 50, price 5, desc «Обожжённый кирпич. Крепкий строительный материал.») после `plank`.
- `data/recipes/recipes_data.gd` — рецепт `brick` после `planks`: era `tribal`, group «Материалы», profession `carpentry`, prof_skill 0, output `{"item": "brick", "count": 1}`, inputs `{"stone": 2}`, station `furnace`, requires_skills/tool `{}`, xp `{"building": 8.0}`, work_steps 3, difficulty 0.9.
- `modules/build/build_piece.gd` — поля `max_hp`, `_mat`, `_base_color`; `take_damage(amount, _source = null)`, `is_alive()`, `get_hp()`, `set_hp(value)` (clamp `0..max_hp`), `_apply_damage_visual()` (затемнение `albedo_color` множителем `0.64 + 0.36 * hp/max_hp`, `SurfaceTextures.make_matte` не тронут), `_break()` → `build_manager.destroy_piece(self)` или `Events.building_removed.emit(self)` + `queue_free()`; ветка `door_wall` в `_build_visual`/`_build_collision` распространена на `plank_door_wall`/`brick_door_wall` (3 коллизии), `plank_wall`/`brick_wall` — один бокс.
- `modules/build/build_manager.gd` — `get_save_data` пишет `hp` для `BuildPiece` и ground-сцен с `get_hp()`; `restore` пропускает запись с `hp <= 0`, применяет `set_hp` после `add_child`; `remove_piece(cell)` → `_detach_node(node, true)`; `destroy_piece(node)` без возврата; `_detach_node` кэширует `hp`/`max_hp` до `queue_free`, возврат `floor(refund_of * hp/max_hp)` для узлов с `max_hp > 0`, полный `refund_of` для ground-сцен без HP, `Events.building_removed` один раз.
- `modules/building/shelter.gd` — `BuildData` preload, `hp`/`max_hp` из `BuildData.get_element(&"shalash")` (120), группа `build_piece`, `take_damage/is_alive/get_hp/set_hp/_collect_mats/_apply_damage_visual/_break`.
- `modules/npc/npc.gd` — `_act_fight`: при `target == null` и `_is_raid_raider()` или `is_hostile_now()` ищет `_find_build_target()` (группа `build_piece`, `is_instance_valid`, `is_alive()` если есть, `has_method("take_damage")`, ближайшая в `attack_range + 0.6`, без `is_peaceful`) и бьёт/идёт к ней; `_do_attack(target)`: `if target is Actor:` прежняя ветка (+`add_xp`), `elif target.has_method("take_damage"): take_damage(damage, self)`; мирные жители/стражи постройки не бьют.
- `creature.gd`, осада и `RaidManager` не тронуты.

**Проверено.** Временный `_check_tmp` (удалён): hp стен 300/450/700; `take_damage(100)` → 200, `is_alive=true`, `r=0.546`; `get_save_data` → `hp=200`, `restore` → 200; `remove_piece` hp 150/300 → возврат `wood +2, stone 0`; `take_damage(300)` → `building_removed=1`, узел удалён, возврата нет; `shalash` 120 → 100 после 20, в группе `build_piece`; `restore` с `hp:0` → запись пропущена; `set_hp(-5)` → 0; мирный NPC стену не бьёт (300→300), налётчик бьёт (300→290.2→280.4); fallback `_break` → событие эмитнуто; orphan=0. `--import` EXIT 0, 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз; `ItemDB: загружено предметов: 128` (было 127), `RecipeDB: загружено рецептов: 115` (было 114); временных файлов нет, `Get-Process Godot*` пусто. В F5 не проверялось.

**Ревью.** 9.6/9.7: 2 прохода — MAJOR 1 (`npc.gd` — постройки били все NPC в FIGHT) закрыт, MINOR 4 и NIT закрыты; повторное ревью — MAJOR/MINOR нет (NIT: налётчик может отвлечься на одиночный забор; `hp` строкой в сейве; перебор `build_piece` в FIGHT).

## Q23/Q27 и 9.10 — костёр, фазы луны, рельеф/берег (28.12.2026)

**Решено.** Ответы пользователя: Q23 «костёр открывает окно готовки всегда», Q27 «нужны фазы», Q34/Q35/Q37 — решены (цены средние, HP от материала и урон врагами, порядок 9.7 → 9.6), Q38 «оставь» (5 заглушек и «иконоки» без изменений), Q28 «со звуком позже». Внесено по Q23: ПКМ у костра всегда открывает готовку, Shift+ПКМ — дрова/разжечь (для игрока; NPC/жители — прежняя ветка), подсказка обновлена. По Q27: фазы луны 8 дней + смещение звёзд по суткам. Внесено 9.10 (новый пункт `docs/PLAN.md:363`): холмы и низины по всему миру, песок только выше уровня воды. Альтернативы: `HILL_HEIGHT` 1.5 → 6.0 + второй слой крупных холмов (`HILLS2_FREQ`/`HILL2_HEIGHT`), `SAND_MIN` −0.3 → 0.05 и `SAND_HEIGHT` 0.6 → 1.0, `h <= SEA_LEVEL` → `"water"`; `SEA_LEVEL`, `FLAT_RADIUS`, `MIN/MAX_HEIGHT`, clamp, `Water1/Water2`, `Mat_sea`, спавн ресурсов не тронуты.

**Код.**
- `modules/building/campfire.gd:109–129` — `get_interaction_prompt` «ПКМ — готовка; Shift+ПКМ — подкинуть дров / разжечь: Костёр (дров в инвентаре: %d)» / «(нужна древесина)»; `_on_interact` — игрок без Shift всегда `open_at_station(COOK_STATION, global_position, self)` и `return` (без условий `lit`/`fuel`), с `Input.is_key_pressed(KEY_SHIFT)` и для не-игрока — прежняя ветка дров/разжигания.
- `autoload/world_clock.gd:49–51` `_moon_shade: MeshInstance3D`, `const MOON_PHASE_DAYS = 8.0`; `:183–198` `_build_moon` — дочерний `MoonShade` (`SphereMesh` r=7.05/h=14.1, unshaded, тёмный `Color(0.02,0.03,0.06)`, `render_priority = 1`, `cast_shadow` выкл.); `:225–231` `_apply_sky_bodies` — фаза `fposmod(_day, 8)/8`, `angle = phase * TAU`, сдвиг по локальной X луны `cos(angle) * 7.0 * 2.6`, звёзды `rotation.z = deg_to_rad(h * 1.5 + float(_day) * 0.6)`; `:431–436` `reset_for_new_world` обнуляет `_moon_shade`.
- `modules/world/world_gen_config.gd` — `HILL_HEIGHT 1.5 → 6.0`, новые `HILLS2_FREQ = 0.0012`/`HILL2_HEIGHT = 3.0`, `SAND_HEIGHT 0.6 → 1.0`, `SAND_MIN −0.3 → 0.05`.
- `modules/world/terrain.gd` — `_hills2` (`seed + 404`, сброс в `set_world`), в `height_at` `+ _hills2 * HILL2_HEIGHT` (континент/горы/маска/clamp не тронуты), `biome_at_height` первая проверка `h <= SEA_LEVEL → "water"`.

**Проверено.** `_check_tmp` (удалён): Q23 — меню открылось (`station=campfire`), NPC в меню не попадает; Q27 — `shade_x` по дням 1..8 плавно (12.87 → 0 → −12.87 → −18.20 → −12.87 → 0 → 12.87 → 18.20), `stars_rotz` растёт, сброс ок, orphan=0; 9.10 — сетка 4 м, ±600 м: min −8.000, max 30.508, ниже 0 — 49.6%, биомы grass 15.0 / forest 14.9 / dirt 12.0 / sand 1.6 / stone 6.2 / snow 0.6 / water 49.8%, `sand_below_water = 0`, `hilly (|hills| ≥ 2 м) = 18.5%`, `hills_abs_max = 5.06 м`, окно 200 м amp avg 8.80 / max 24.76 м, `near_spawn_bad = 0`; `is_flat(0,0,8)=true`, `find_flat_spot(0,0,12,1,12)=(0,0,0)`. `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 761, чанков: 81» один раз (было 758 — рельеф изменил спавн); временных файлов нет. В F5 не проверялось.

**Ревью.** Q23/Q27/9.10: MAJOR/MINOR нет (NIT — защитная ветка `terrain.gd:240`).

## 9.8 — долг ревью (28.12.2026)

**Решено.** Свести отложенные MINOR/NIT из HISTORY по 2.8/2.10/2.11/5/6 и закрыть оставшийся код-пункт. Закрыт последний код-пункт: `autoload/weather.gd:102` — `-8.0 if billboard == false else -1.5` → `-1.5 if billboard else -8.0` (поведение то же, инвариант 6). Остальное в HISTORY уже закрыто: 2.8 — 8/8 (`socket_name`, `MAX_CONNECT_DY`, кэш HUD `_apply_build_label`, `center` без боковых сокетов, `physical_keycode`, `_links.size() >> 1`, скрытие панели при пустом элементе); 5 — таблицы в `data/**` (`smelting_data.gd`/`cooking_data.gd`/`effects_data.gd`, Q24), ночная готовка Q22; 6 — `TYPES`/`NAMES` → `data/weather/weather_data.gd` (Q26); 2.11 — фиксы внесены (строка 260 HISTORY). Списков 2.10 («Ревью идёт», итог не записан) и «MINOR 8/9» этапа 5 в HISTORY нет — нет деталей. Открыты только вопросы пользователю (не код): Q23 (порядок веток костра при `fuel ≥ 25%` — готовка первой, `campfire.gd:125`), Q27 (фазы/смещение звёзд и луны), Q34 (цены), Q35 (HP), Q37 (порядок), Q38 (лицензия «иконоки»).

**Код.**
- `autoload/weather.gd:102` — тернарник `-1.5 if billboard else -8.0` (инвариант 6); прочие файлы не менялись.

**Проверено.** `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 758, чанков: 81» ровно один раз. Список долга ревью по коду пуст; в F5 не проверялось.

## 9.5 — утечки/автозагрузки: замер и сбросы (28.12.2026)

**Решено.** Проверить утечки нод/объектов и сбросы состояния автозагрузок при циклах save/load и смене мира. Замер (`_check_tmp`, 300 кадров, headless): база `MEMORY_STATIC` 176.30 МБ / obj 14639 / nodes 7226 / orphan 0; 3 цикла `save_game`→`load_game`: 194.95 / 194.91 / 194.91 МБ, obj 15689→15672→15672, nodes 7791→7777→7777, orphan 0; 5 смен мира (`reset_for_new_world` + `reload_current_scene`): obj 12565→12567→12566→12567→12566, nodes 6073, orphan 0; после `free` сцены: obj 1934 / nodes 148 / orphan 0. Вывод: сирот 0, монотонного роста нод нет, утечек не найдено. `project.godot` — 20 автозагрузок (в `docs/PLAN.md:329` указано «21» — расхождение; план не правился). Профилактические правки: `weather.gd` — новый `reset_for_new_world()` (:182+: снимает `_rain`/`_snow`, обнуляет `_host`/`_env`/`_fog_base_ready`/`_applied_wind`/`current`/`wind`/`_timer`), `const FOG_BASE_END = 850.0`/`FOG_BASE_BEGIN = 260.0` + возврат к ним в сбросе; вызовы из `main_menu.gd:190–193` и `pause_menu.gd:684–687` вместе с `SaveManager.reset_for_new_world()`; `save_manager.gd:46–52` — `reset_for_new_world()` (чистит `_last_colony_data`/`_last_foreign_data`/`_autosave_elapsed = 0.0`, `_current_slot = DEFAULT_SLOT`); `world_spawner.gd:201–213` `_exit_tree` — `_clear_zones = []`, `_announced = false`, `_seed_seen = 0`, `_suppress_capture = false`.

**Код.**
- `autoload/weather.gd` — `reset_for_new_world()` (:182+), `FOG_BASE_END = 850.0`/`FOG_BASE_BEGIN = 260.0`.
- `modules/save_system/save_manager.gd` — `reset_for_new_world()` (:46–52).
- `modules/ui/main_menu.gd:190–193`, `modules/ui/pause_menu.gd:684–687` — вызовы `Weather.reset_for_new_world()` и `SaveManager.reset_for_new_world()`.
- `modules/world/world_spawner.gd:201–213` — сброс полей в `_exit_tree`.

**Проверено.** `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 758, чанков: 81» ровно один раз. Временный `_check_tmp` (удалён) — замер выше. В F5 не проверялось.

**Ревью.** 2 прохода: MAJOR 1 (`pause_menu` сбросы) + MINOR 2 (`FOG_BASE_*`) + MINOR 3 (`_current_slot`) + NIT 5 исправлены; подтверждено «MAJOR/MINOR/NIT: нет».

## 9.4 — HUD/оверлеи без покадрового `_process` (28.12.2026)

**Решено.** Убрать покадровый `_process` у HUD и оверлеев и перевести их на единый тик/таймеры, не меняя поведение. HUD: `_update_needs_ui()` и `_update_build_ui()` перенесены в общий тик `_ui_refresh_timer` (период 0.25 → 0.2 с, вместе с village/effects/quest/siege/fps `_update_*`); таймер сообщения `_message_time` оставлен покадровым. `guide_overlay.gd`: `set_process(false)` и удалён `_process`; интро — `_try_show_intro_if_ready()` на deferred кадре после `_ready`, на `Events.player_respawned` и `Events.game_loaded`; подсказки и баннер эпохи — через `SceneTreeTimer` + метод `_on_hint_timeout(token)` (привязка через `bind`), с проверками `is_inside_tree()`/`_hint_token`/`_hint_mode`; при видимом меню таймер продлевается (0.2 с), подсказка под меню не истекает; все 7 подписок в `_enter_tree`, парный `disconnect` в `_exit_tree`; после `await get_tree().process_frame` — `if not is_inside_tree(): return`. `crosshair.gd`: `_process` удалён, дочерний `Timer` 0.2 с с `autostart` (поля заданы до `add_child`) вызывает `_refresh_visibility()`; `CameraRig` не менялся. Альтернативы (остатки NIT) приняты как есть: перезапуск таймера 0.2 с под меню, задержка `_update_build_ui` до 200 мс, `crosshair` до 0.2 с поверх меню.

**Код.**
- `modules/ui/hud.gd` — единый тик `_ui_refresh_timer` 0.2 с (`_update_needs_ui`/`_update_build_ui` в нём), `_message_time` покадрово.
- `modules/ui/guide_overlay.gd` — `set_process(false)`, `_process` удалён, `_try_show_intro_if_ready()`, `_on_hint_timeout(token)` через `SceneTreeTimer`/`bind`, продление таймера под меню 0.2 с, 7 подписок в `_enter_tree` / `disconnect` в `_exit_tree`, `is_inside_tree()`-проверки.
- `modules/ui/crosshair.gd` — `_process` удалён, дочерний `Timer` 0.2 с (`autostart`, поля до `add_child`) → `_refresh_visibility()`; `CameraRig` не тронут.

**Проверено.** `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 758, чанков: 81» ровно один раз. Временный `_check_tmp` (удалён): `guide_overlay`/`crosshair` `is_processing() == false`, крестик гаснет при `ui_mode`. Временные файлы удалены. В F5 не проверялось (только headless).

**Ревью.** MAJOR нет; 2 MINOR + 2 NIT по `guide_overlay` исправлены и подтверждены; NIT-остатки (перезапуск таймера 0.2 с под меню, `_update_build_ui` с задержкой до 200 мс, `crosshair` до 0.2 с поверх меню) приняты. Заметка к 9.5: в `project.godot` 20 автозагрузок, в `docs/PLAN.md:329` указано «21».

## 9.1–9.3 — производительность: измеритель, бюджеты чанков/спавна, `_process` ресурсов (28.12.2026)

**Решено.** 9.1 — измеритель (headless, 300 кадров при движении игрока, 81 чанк; save/load цикл отложен в 9.5): кадр мс avg 8.35 / p95 8.03 / p99 69.36 / max 162.47 (пики при стриминге чанков), сборка `TerrainChunk.build(coord)` ×5 max 4.08 / avg 3.88 (норматив ≤ 8 мс выполнен), `MEMORY_STATIC` 191.50 МБ, `OBJECT_COUNT` 16554, `OBJECT_NODE_COUNT` 8335, сирот 0; нод с `_process` 1116 (`resource_node.gd` 1044, `ore_node.gd` 32, прочих 40), `StaticBody3D` 1082. 9.2 — бюджеты: сборка чанков `CHUNK_BUDGET_US: int = 4000` (минимум 1 чанк/кадр), спавн объектов из очереди с `SPAWN_BUDGET_US: int = 6000`; `_on_chunk_loaded` только ставит чанк в очередь, готовность печатается на кадр после пустой очереди. 9.3 — `resource_node.gd` держит `_process` только на отсчёт респавна (`set_process(_depleted and respawn_time > 0.0)` в `_ready`/`load_save_data`, `set_process(respawn_time > 0.0)` в `_deplete`, `set_process(false)` в `_respawn`); `ore_node.gd` наследует. Замер после 9.2/9.3: avg 7.45 / p95 9.33 / p99 14.13 (цель p99 < 16.6 мс выполнена, было 63.7 / 69.36) / max ~100 (единичный кадр сборки чанка на старте); нод с `_process` 1116 → 16–40 (`resource_node` 0/879, `ore_node` 0/28 в мире). Иконки: 127 PNG 64×64 в `assets/ui/icons/<id>.png` — набор «иконоки» 64px black + 11 из `eat` (TTRPG LEGACY [FOODS], Ddant1100; атрибуция `Ddant1100` / `https://ddant1100.itch.io` обязательна — вписать в `assets/audio/SOURCES.txt` вручную, агентам `assets/**` закрыт) + 5 своих (rope/wall/fence/stairs/trough); `--import` 0/0, 127 `.png.import`; лицензии — Q38.

**Код.**
- `modules/world/world_gen_config.gd` — `CHUNK_BUDGET_US: int = 4000`; `modules/world/terrain.gd` — `_load_some()` с бюджетом (минимум 1 чанк/кадр).
- `modules/world/world_spawner.gd` — очередь `_spawn_queue`/`_spawn_active`/`_spawn_job`, `SPAWN_BUDGET_US: int = 6000`, `_process` с бюджетом, `spawn_chunk` расщеплён на `_spawn_prepare`/`_spawn_place`/`_spawn_place_all` (сигнатура и результат `spawn_chunk` прежние), `_spawn_cancel` в `despawn_chunk`/`_respawn_loaded`/`_exit_tree`, `_announce_pending`/`_announce_loaded`.
- `modules/resources/resource_node.gd` — `_process` только на отсчёт респавна (`set_process` в `_ready`/`_deplete`/`_respawn`/`load_save_data`); `modules/resources/ore_node.gd` наследует.

**Проверено.** `--import` 0 ERROR / 0 WARNING; `--quit-after 300` EXIT 0, 0/0, «WorldSpawner: объектов в загруженных чанках: 758, чанков: 81» ровно один раз. Временные `_check_tmp.*` и `_c_*.txt` удалены. Ревью: MAJOR нет, MINOR `_exit_tree` исправлен. В F5 не проверялось (только headless).

## 7 — настройки, язык, лицензии (28.12.2026)

**Решено.** Настройки вынесены в само меню паузы (ESC) двумя секциями: «Экран» — `CheckButton` «Полный экран», `CheckButton` «Вертикальная синхронизация», `OptionButton` «Лимит FPS» по `FPS_LIMITS` (`30/60/90/120/144/Без лимита`, 0 = без лимита), и «Звук» — слайдеры Master/Music/SFX 0–100. Применение: `_apply_display` (в headless выходит до `DisplayServer.*`; `Engine.max_fps`), `_apply_audio_buses`/`_set_bus_volume` (`linear_to_db`, 0% → −80 дБ, `get_bus_index < 0` безопасно). Памятка управления — `HELP_TEXT` (ПКМ, Tab, B, ЛКМ, Shift, ESC, F6, F9; F5 в игре нет). В `user://settings.cfg` добавлены `[video] fullscreen/vsync/fps_limit` и `[audio] music/sfx`; старые ключи (`controls/*`, `video/fov`, `audio/volume`, `ui/theme`, `[guide]`) не переименованы. `_fps_limit` из cfg валидируется по `FPS_LIMITS` (иначе 0). Язык — новые словари `data/loc/ru.gd` и `data/loc/en.gd` (по 58 ключей, наборы совпадают: `ui.*`, `menu.*`, `pause.*`, `hint.*`, `guide.*`, `world.*`, `common.*`; `hint.restart` удалён — F5 в игре нет) и `data/loc/loc.gd` (без `class_name`): `LANGS ["ru","en"]`, `set_language` с валидацией (не `ru`/`en` → `ru`), `get_language`, `t(id, fallback)` — текущий язык → RU-фолбэк → `fallback` → сам ключ, кэш `_tables` через `get_script_constant_map()`, `clear_cache`. Подстановка `t()` в существующий UI сознательно НЕ выполнена — литералы остаются, чтобы не ломать текст (в вопросах). **7.3 (лицензии) не закрыт:** `assets/audio/SOURCES.txt` требует раздела «Состояние на 28.12.2026» (Kenney CC0 подтверждён; `campfire_loop.ogg` не подтверждён; `music/` пуст; `sfx/npc|player|quests|weapons` — заглушки; источники `assets/ui/cozy/`, `assets/models/*.fbx`, `assets/textures/*` не зафиксированы), но агенты не имеют прав записи в `assets/**` — правка за пользователем вручную. Ревью 2 прохода: MAJOR (`_check_tmp` в корне — удалён); MINOR (`_fps_limit` без валидации — исправлен, `hint.restart` — удалён).

**Код.**
- `modules/ui/pause_menu.gd` — `FPS_LIMITS` :26 (`[30, 60, 90, 120, 144, 0]`), `HELP_TEXT` :27, поля `_music_slider`/`_music_value`/`_sfx_slider`/`_sfx_value`/`_fullscreen_check`/`_vsync_check`/`_fps_option`/`_help_label` :44–51, значения `_music`/`_sfx`/`_fullscreen`/`_vsync`/`_fps_limit` :57–61, `_add_check_row` :336, секции «Экран» (CheckButton «Полный экран», CheckButton «Вертикальная синхронизация», OptionButton «Лимит FPS») и «Звук» (слайдеры Master/Music/SFX), памятка `HELP_TEXT` :217–223, `_on_fullscreen_toggled` :462/`_on_vsync_toggled` :468/`_on_fps_selected` :474/`_on_music_changed` :448/`_on_sfx_changed` :455, `_apply_display` (выход при `DisplayServer.get_name() == "headless"` :545, `Engine.max_fps` :549), `_apply_audio_buses` :532–533, `_set_bus_volume` :537–540 (`get_bus_index < 0`, 0 → −80 дБ), запись/чтение cfg :573–593 (`[video] fullscreen/vsync/fps_limit`, `[audio] music/sfx`; `_fps_limit` — `if not FPS_LIMITS.has(_fps_limit): _fps_limit = 0` :578–579).
- Новые `data/loc/ru.gd` и `data/loc/en.gd` — `const STRINGS` по 58 ключей (`ui.*`, `menu.*`, `pause.*`, `hint.*`, `guide.*`, `world.*`, `common.*`); `hint.restart` удалён. Новый `data/loc/loc.gd` (без `class_name`) — `RU_PATH`/`EN_PATH`/`LANGS` :8–10, `static var _lang` :12, `static var _tables` :13, `_table(lang)` через `script.get_script_constant_map()` :16–26, `set_language` :30 (`LANGS.has(lang)`), `get_language` :34, `t(id, fallback)` :38 (текущий язык → RU-фолбэк → `fallback` → ключ), `clear_cache` :49.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (`758/81` один раз, 0 SCRIPT/PARSE/Permission). Временный `_check_tmp` (удалён, 31/31 PASS): loc ru/en/фолбэк/валидация, 58=58 ключей; save/load новых 5 ключей настроек, старые ключи целы, шины Music/SFX, `_apply_display` без ошибок в headless, памятка непустая. Round-trip `settings.cfg` восстановлен. Корень чист от временных файлов (`_check_tmp.*`/`.uid` удалены), зависший Godot снят. В F5 не проверялось: вид секций «Экран»/«Звук» и памятки в ESC, переэкспорт `C:\Games\Origin\Тесты\Origin.exe`.

### Доработки по ответам пользователя (28.12.2026)

**Решено.** Сон убран с костра: ПКМ у костра — только готовка (при `lit` и `fuel ≥ 25%`), иначе дрова/разжечь; спать — в шалаше или новой кровати. Кровать: новый узел `modules/building/bed.gd` + `bed.tscn` (Interactable, группа `"bed"`, `display_name "Кровать"`, `can_sleep_here()` = `WorldClock.is_night()`, сон как у шалаша, notice «Вы поспали в кровати», `Visual` BoxMesh 1.0×0.5×2.0 цвет (0.5,0.4,0.3) `make_matte`, коллизия Box 3D); в `build_data.gd` элемент `&"bed"` (1×2, ground, hp 60, cost wood 10/sticks 6/cloth 3, hotkey 0 — выбор колесом), в `items_data.gd` предмет `"bed"` (placeable, stack 1, price 10, `place_scene res://modules/building/bed.tscn`), в `build_manager.gd` `GROUND_SCENES` += `&"bed": &"bed"`. Тексты: `q12_sleep` → «Отдохнуть в укрытии» (сон в шалаше или кровати); `guide_overlay.gd` :13/:166 — «ПКМ у костра — готовить еду и подкинуть дров. Спать — в шалаше или кровати ночью.». Таблицы перенесены в `data/**` (инвариант 4): `data/weather/weather_data.gd` (`TYPES`/`NAMES` ← `autoload/weather.gd`), `data/crafting/smelting_data.gd` (`SMELT_TIME_DEFAULT`/`SMELT_TIMES` ← `modules/building/smelting.gd`), `data/crafting/cooking_data.gd` (`COOK_TIME`/`COOK_STATION`/`COOK_EXTRA` ← `campfire.gd` и `recipe_db.CAMPFIRE_EXTRA`), `data/effects/effects_data.gd` (`EFFECTS` ← `core/components/status_effects_component.gd`); имена констант в коде сохранены, подключение через `preload`. HUD эффектов: `modules/ui/hud.gd` — `_effects_label` (правый верх под FPS, стиль `_village_label`, тинт в `apply_theme`), `_build_effects_label()`, `_update_effects_ui()` в `_process` по таймеру 0.25 с: «Эффекты: Жареное мясо 60с», пусто при отсутствии эффектов; имена через `ItemDB.get_item_name`. Предметов стало 127 (было 126).

**Код.**
- `modules/building/campfire.gd` — удалены `can_sleep_here()`/`_sleep_until_morning()`, ветка сна в `_on_interact`/`get_interaction_prompt`; ПКМ — готовка → дрова/разжечь.
- Новый `modules/building/bed.gd` + `bed.tscn` — `extends Interactable`, группа `"bed"`, `display_name "Кровать"`, `can_sleep_here()`, сон с notice, `Visual` `make_matte`, коллизия.
- `data/build/build_data.gd` — элемент `&"bed"`; `data/items/items_data.gd` — предмет `"bed"`; `modules/build/build_manager.gd` — `GROUND_SCENES` += `&"bed"`; `data/quests/quests_data.gd` — `q12_sleep`; `modules/ui/guide_overlay.gd` :13/:166 — подсказка.
- Новые `data/weather/weather_data.gd`, `data/crafting/smelting_data.gd`, `data/crafting/cooking_data.gd`, `data/effects/effects_data.gd`; `autoload/weather.gd`, `modules/building/smelting.gd`, `campfire.gd`, `core/components/status_effects_component.gd` — `preload` данных.
- `modules/ui/hud.gd` — `_effects_label`, `_build_effects_label()`, `_update_effects_ui()` (0.25 с).

**Проверено.** `--import` 0/0, `--quit-after 300` 0/0 (`758/81` один раз, предметов 127). Временный `_check_tmp` (удалён, 25/25 PASS): таблицы data совпадают, кровать днём `false` / ночью `true`, костёр без сна, `ItemDB.get_place_scene("bed")` = `bed.tscn`, HUD эффекты «Эффекты: Жареное мясо 60с» → пусто. Ревью с фиксами: MAJOR (desc/тексты квеста/подсказки) исправлены. Временные удалены.

**F5-остаток.** Вид кровати в стройке и сон в ней, строка эффектов в HUD, подсказка у костра без сна.

## 6 — погода, небо, звук (28.12.2026)

**Решено.** Погода — новая автозагрузка `Weather` (Node, без `class_name`): 5 типов `clear`/`rain`/`snow`/`fog`/`wind`, смена по таймеру 35–90 с, `set_weather` принимает только `TYPES`; дождь и снег — `GPUParticles3D` (260 частиц, life 1.1, size 0.03 и 220, life 5.0, size 0.07; box-emission 22×1×22, billboard, unshaded, без теней, `local_coords = false`), создаются только вне headless; туман — правка `Environment.fog_depth_begin/end` от базы (туман ×0.25/×0.3, дождь ×0.6/×0.7, clear — база), для этого в `main.tscn` у `Environment_main` включён `fog_mode = 1` (иначе `fog_depth_*` не действуют: по умолчанию экспоненциальный туман, плотность которого пишет `WorldClock`). Погода видна в строке мира HUD после времени. Небо — поверх существующего `WorldClock`: контейнер `SkyBodies` ребёнком камеры, 160 звёзд `MultiMesh` (верхняя полусфера, seed 12345, `QuadMesh` 0.9, billboard `billboard_keep_scale`, `CULL_DISABLED`, без теней и ambient) и луна `SphereMesh` r=7/h=14 (unshaded + emission 0.9); ночной коэффициент `clampf(1.0 - day_factor*2.0, 0, 1)`, звёзды при `> 0.15`, луна при `> 0.1`, поворот звёзд `deg_to_rad(h*1.5)`, луна по азимуту солнца +π и высоте ночи, акцент рассвета `sky_horizon_color.lerp(Color(0.95,0.62,0.42), dusk*0.25)`; `reset_for_new_world` освобождает контейнер синхронно. Запрещённые `reflected_light_source = 2`/`tonemap_mode = 2` не появились. Музыка и эмбиент — в `autoload/audio.gd`: два плеера `MusicA`/`MusicB` на шине `Music` с кроссфейдом 2 с (старый к −80 дБ, новый от −80 дБ к −8 дБ), `stop_music`; эмбиент-ключи `amb_wind`/`amb_birds`/`amb_night`/`amb_rain` (−14 дБ) с фейдами по `_process`. Файлов музыки и `amb_*` в проекте нет — вызовы возвращают `false` и молчат. Альтернативы (данные в `data/**`, цикл фаз неба, наполнение звука, иконка погоды) вынесены в открытые вопросы.

**Код.**
- Новый `autoload/weather.gd` (Node, без `class_name`) — `TYPES ["clear","rain","snow","fog","wind"]`, `NAMES` (Ясно/Дождь/Снег/Туман/Ветер), `current`/`wind`, `_timer` 35–90 с, `_process` → `_attach()` по `get_viewport().get_camera_3d()` и `_rebind_camera` (`reparent` частиц при смене камеры), `_roll()` по таймеру, `_apply_state`/`_apply_wind`/`_apply_env`, `_make_particles`/`_build_particles` (дождь/снег, только при `DisplayServer.get_name() != "headless"`), база тумана снимается один раз (`_fog_base_ready`, сброс при смене `_env`), `set_weather` (только `TYPES`), `get_text`/`get_full_text`, `randomize()` в `_ready`.
- `main.tscn` — `Environment_main`: `fog_mode = 1` (FOG_MODE_DEPTH). `project.godot` — `[autoload]`: `Weather="*res://autoload/weather.gd"` после `Audio`. `modules/ui/hud.gd` — в строку мира после `WorldClock.get_full_text()` добавлено `"  ·  %s" % Weather.get_text()`.
- `autoload/world_clock.gd` — поля `_camera`/`_sky_bodies`/`_stars`/`_moon`, `const MOON_DISTANCE 190.0`/`STARS_COUNT 160`, `_bind_camera()` в `_bind_scene` (null-safe в headless, не дублирует при валидном `_sky_bodies`), `_build_stars()` (`MultiMesh` 160 экземпляров), `_build_moon()`, `_apply_sky_bodies(day_factor, dusk, h)` в конце `_apply_lighting`, `reset_for_new_world` (`remove_child` + `free()`, обнуление полей, снятие `sky_camera`).
- `autoload/audio.gd` — `_music_a`/`_music_b`/`_music_active`/`_music_key`/`_amb`/`_amb_active`/`_fades`, `MUSIC_FADE_TIME 2.0`, `MUSIC_DB -8.0`, `AMBIENT_KEYS`, `AMBIENT_DB -14.0`, `_setup_music`/`_setup_ambient` (плеер эмбиента только при `get_stream(k, true) != null`), `play_music(key, fade_time) -> bool`, `stop_music`, `set_ambient(key, volume_db) -> bool`, `stop_ambient`, `has_ambient`, `get_active_ambient_key`, `_process` (`move_toward` по `_fades`, `stop()` при −80), `_exit_tree`.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (`758/81` один раз). Временный `_check_tmp` (удалён, 30/30 PASS): 6.1 — `TYPES`, `set_weather` rain/fog/clear, `get_text`, `fog_mode == 1`, `fog_depth_end` 255.0/850.0, отказ `bogus`/`"Дождь"`, смена по `_timer`, 0 `GPUParticles3D` в headless; 6.2 — `SkyBodies`/звёзды/луна созданы, h=12 скрыты, h=23 видны, снова днём скрыты, `reflected_light_source = 1`, `tonemap_mode = 0`, `reset_for_new_world` освобождает; 6.3 — `play_music`/`set_ambient` → `false`, `has_ambient` false, `get_active_ambient_key` "", `ui_click_1` играет, `_fades` словарь, `stop_*`/`_process` без ошибок. Ревью 2 прохода: MAJOR (`fog_mode` в `main.tscn`, база тумана, `set_weather`/`NAMES`, billboard дождя, перепривязка камеры, синхронный `reset_for_new_world`) исправлены; MINOR (`TYPES`/`NAMES` в коде вместо `data/**`, повторяемость звёзд/луны по суткам, `if not billboard else`) отложены в вопросы. В F5 не проверялось: вид дождя/снега/тумана, вид звёзд/луны/рассвета (движение по суткам), отсутствие музыки/эмбиента (нет файлов).

## 5 — печь, костёр, еда (28.12.2026)

**Решено.** Плавка и готовка идут по времени и очереди, а не мгновенно. Печь (`furnace`) и `smelter` получили общую механику `Smelting` (RefCounted, без `class_name`): топливо в секундах (`fuel`/`fuel_max 300.0`, `wood` = `FUEL_PER_WOOD 60.0` с), очередь рецептов с длительностью (`SMELT_TIME_DEFAULT 6.0`, `SMELT_TIMES {"iron_ingot": 8.0}`), остаток времени переносится между предметами, топливо тратится по шагам; сейв `"smelt": {fuel, queue, time}` с валидацией и клампом. У `smelter` (`station_prop.gd`) та же механика через `_smelt`. Костёр (`campfire`) готовит `cooked_meat`, `jerky` и `herbal_tea` (`COOK_TIME 6.0`, 1 `wood` на блюдо) только при `lit`; `RecipeDB.STATION_ALIASES` сводит `smelter` → `furnace` и `campfire` → `kitchen`, `CAMPFIRE_EXTRA` добавляет `herbal_tea` на костёр; сейв `"cook": {queue, time}`. `crafting_menu.open_at_station(station_id, station_pos, station_node)` для печи/костра вместо мини-игры ставит рецепт в очередь (уведомление «Поставлено в печь/на костёр: …», меню закрывается), мини-игра прочих станций не тронута; ПКМ по костру при `lit` и `fuel ≥ 25%` открывает готовку. Эффекты еды и лекарств — новый `StatusEffectsComponent` на игроке: `herbal_tea` 30 с (лечение 2 HP/с), `cooked_meat` 60 с (голод ×0.5, лечение 1 HP/с), `jerky` 90 с (скорость ×1.05, голод ×0.6), `healing_salve` 20 с (лечение 1.5 HP/с), `strong_tonic` 45 с (скорость ×1.15); скорость — максимум множителей, голод — минимум, лечение тиками по 1 HP; сейв через `COMPONENT_NAMES` (`"effects"`). Альтернативы (ночная готовка, данные в `data/**`, HUD эффектов) вынесены в открытые вопросы.

**Код.**
- Новый `modules/building/smelting.gd` (RefCounted, без `class_name`) — `FUEL_PER_WOOD = 60.0`, `SMELT_TIME_DEFAULT = 6.0`, `SMELT_TIMES = {"iron_ingot": 8.0}`, `fuel`/`fuel_max = 300.0`/`queue`/`current_time`, `add_fuel_seconds`, `duration_for` (min 0.01), `enqueue`, `tick(delta)` (цикл с переносом остатка и расходом топлива по шагам), `is_busy`, `get_progress`, `get_save_data {fuel, queue, time}`, `load_save_data` (валидация типов, фильтр рецептов через `RecipeDB`, кламп `current_time`).
- `modules/building/furnace.gd` — `preload Smelting`, `_smelt`, `_process` → `tick` → `_deliver`, `enqueue_smelt(recipe_id, inventory, skills) -> String` (рецепт/станция `furnace`/`get_block_reason`; при пустом баке топливо-проверка до списания входов; `wood` 1 на топливо дозаливкой до суммы длительностей очереди + 1 с, не выше `fuel_max`; возврат входов при нехватке дерева; списание `inputs`; `Events.notice`), `_deliver` (выдача `output` игроку из группы `"player"`, `Events.recipe_crafted`; без игрока/инвентаря — возврат рецепта в очередь), `get_save_data`/`load_save_data` с `"smelt"` (совместимо со старым `{station}`), `_on_interact` → `open_at_station(station_id, global_position, self)`.
- `modules/building/station_prop.gd` (`smelter`) — `_smelt` создаётся в `_ready` при `smelter`, `_process` → `_deliver_smelt`, `enqueue_smelt`/`_deliver_smelt`, `"smelt"` в `get_save_data` (ленивое создание в `load_save_data`).
- `modules/crafting/crafting_menu.gd` — `_station_node` :27, `open_at_station(station_id, station_pos = null, station_node = null)` :70–76, сброс в `_set_open(false)` :330, перехват в `_start_work`: для станции `furnace` с валидным `_station_node` (`is_instance_valid`) — `enqueue_smelt`, `Events.notice` «Поставлено в печь: …», закрытие меню; причина отказа — в `_feedback`; у костра — `enqueue_cook`, «Поставлено на костёр: …».
- `autoload/recipe_db.gd` — `STATION_ALIASES = {"smelter": "furnace", "campfire": "kitchen"}` :165, `CAMPFIRE_EXTRA = [&"herbal_tea"]` :167, `get_at_station` для `campfire` добавляет `herbal_tea` без дублей (сверка `seen` по строкам), `get_station_tabs`, `get_block_reason` пропускает `CAMPFIRE_EXTRA` для `kitchen`, `get_station_name` не тронут («Костёр»).
- `modules/building/campfire.gd` — `COOK_TIME = 6.0`/`COOK_STATION = "campfire"`/`COOK_EXTRA = [&"herbal_tea"]`, `_cook_queue`/`_cook_time`, `_tick_cook` (только при `lit`, цикл с переносом остатка, `maxf(COOK_TIME, 0.01)`), `enqueue_cook` (станция `kitchen` или `COOK_EXTRA`; проверка `lit`; `get_block_reason`; 1 `wood` на блюдо; списание `inputs`; `Events.notice`), `_deliver_cook` (выдача, `Events.recipe_crafted`, `Events.notice`), `_on_interact` (сон как было → игроку при `lit` и `fuel >= max_fuel * 0.25` — `open_at_station("campfire", global_position, self)` → иначе прежние дрова/разжечь), `get_interaction_prompt` с текстом готовки, `get_save_data`/`load_save_data` `"cook": {queue, time}` (фильтр рецептов и кламп, совместимо со старым `{fuel, lit}`), `_exit_tree` `_sound.queue_free()`.
- Новый `core/components/status_effects_component.gd` (Node, без `class_name`) — `EFFECTS` (`herbal_tea` 30 с, лечение 2 HP/с; `cooked_meat` 60 с, голод ×0.5, лечение 1 HP/с; `jerky` 90 с, скорость ×1.05, голод ×0.6; `healing_salve` 20 с, лечение 1.5 HP/с; `strong_tonic` 45 с, скорость ×1.15), `apply(id) -> bool`, `tick(delta, needs)` (начисление лечения по 1 HP), `has_effect`, `get_remaining`, `get_active_ids`, `get_speed_multiplier` (max), `get_hunger_drain_multiplier` (min), `clear`, `get_save_data`/`load_save_data`.
- `modules/player/player.gd` — preload :19, `var effects` :24, создание в `_ready` :57–59, `effects.tick(delta, needs)` в `_physics_process` :115–116, `speed_mult` × `get_speed_multiplier()` :138–139, `_apply_item_effect` в heal- и food-ветках `eat_item` :882/:898/:902–906 (`Events.notice`). `core/components/needs_component.gd` :72–74 — убывание голода × `effects.get_hunger_drain_multiplier()`. `modules/save_system/save_manager.gd:25` — `"effects"` в `COMPONENT_NAMES` (сохраняется/грузится общим циклом). `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (`758/81` один раз). Временный `_check_tmp` (удалён, 47/47 PASS): 5.1 — длительность 8 с, tick/save-load, печь: wood −2, ore −2, fuel 60, слиток через 8.5 с, сейв `smelt` load 52.0, smelter; дозаливка при fuel=5; отказ без дерева без списания входов; 5.2 — `cooked_meat`/`jerky`/`herbal_tea`: wood −1, 6 с, выдача, алиас, «не горит», сейв `cook`; 5.3 — скорость 1.15/1.05 max, `herbal_tea` 30→40 HP за 5 с и снятие, голод `_simulate` 3.5 → 1.75, `eat_item` ставит эффект, сейв/загрузка. Первый прогон 45/47 (тест не имел руды для `smelter` — поправлен тест). Ревью 2 прохода: MAJOR (`tick` с остатком, валидация загрузки, `is_instance_valid`, дозаливка по сумме длительностей, фильтр сейва костра) исправлены; MINOR 8/9 (данные в коде, порядок веток костра, ночная готовка) отложены в вопросы. В F5 не проверялось: вид частиц/меню готовки у костра, ночная готовка, подкидка дров при `fuel ≥ 25%`, эффекты в HUD не показываются.

## 4 — сюжетные эпохи и вступление (28.12.2026)

**Решено.** Переход эпохи требует выполненного задания: `requires_quest` у всех 4 эпох (`stone_age ""` без требования, `tribal "q17_colony"`, `bronze_age "q5_trade"`, `iron_age "q7_iron"`); `EpochManager` проверяет его через `get_node_or_null("/root/QuestManager")` (null-safe), так что дерево эпох не падает без менеджера заданий, и пересчитывает эпоху на `Events.quest_completed`. Подсказки дополнены: `get_requirements_text` дописывает «Задание: …», `get_missing_for_next` возвращает `{"skill": "quest", "name", "need": 1, "have": 0}`. Старый сейв без `"epoch"` с `requires_quest` не понижает эпоху — `_saved_floor` фиксируется до первого пересчёта. Вступление и подсказки — один оверлей `GuideOverlay` (CanvasLayer 45, группа `guide_overlay`): 4 карточки интро один раз на профиль (`intro_seen` в `[guide]` `user://settings.cfg`, ждёт скрытия `main_menu`/паузы и появления `player`), одноразовые подсказки на `item_added`/`recipe_crafted`/`building_placed`/`campfire_lit` (`hint_item`/`hint_craft`/`hint_build`/`hint_fire`, ранний выход без записи флага) и карточка «Новая эпоха: <имя>» на `epoch_changed`. Ревью этапа 4 — MINOR/NIT (понижение эпохи старым сейвом, пауза вне `_is_menu_visible()`, `item_added` до `_ready`, молчаливые ошибки cfg, таймеры под паузой, карточка поверх паузы, подсказка до интро) — исправлены.

**Код.**
- `data/epochs/epochs_data.gd` — `requires_quest` у 4 эпох (`stone_age ""`, `tribal "q17_colony"`, `bronze_age "q5_trade"`, `iron_age "q7_iron"`).
- `autoload/epoch_manager.gd` — `_requirements_met` :189-192 через `_quest_done(epoch)`, хелперы `_quest_label`/`_quest_done` :195-214 (`get_node_or_null("/root/QuestManager")`, null-safe), подписка `Events.quest_completed` :27 и `_on_quest_completed` :296-298, `get_requirements_text` :310-329 («Задание: …» или `"; Задание: …"`), `get_missing_for_next` :363-371 (`skill: "quest"`, `need: 1`, `have: 0`), `_on_game_loaded` :300-308 фиксирует `_saved_floor` до пересчёта при старом сейве без `"epoch"`.
- Новый `modules/ui/guide_overlay.gd` (CanvasLayer 45, группа `guide_overlay`, без `class_name`) — интро 4 карточки (ждёт скрытия `main_menu`/паузы + `player`, флаг `intro_seen` в `[guide]` `user://settings.cfg`), `ui_accept`/`ui_cancel` с `set_input_as_handled()`, подписки `Events` в `_enter_tree`, одноразовые подсказки на `item_added`/`recipe_crafted`/`building_placed`/`campfire_lit` (ранний выход при `_intro_active or not _intro_shown or _is_menu_visible()`), карточка «Новая эпоха: <имя>» на `epoch_changed` (без флага), `_process` не тикает под меню/паузой, ConfigFile только `load`+`set_value`+`save` + `push_warning` при ошибках, `UiTheme.apply_window(_root)`; тексты под фактическое управление (ПКМ, Tab, B).
- `main.tscn` — `ext_resource id="31_guide"` (:26), узел `GuideOverlay` после `MainMenu` (:320-321).

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (лог «объектов в загруженных чанках: 758, чанков: 81» один раз, счётчики 126/114/24/14/9/9/14/4/4, текущая `stone_age`). Временный `_check_tmp` (удалён, 21/21 PASS): интро показ/пропуск/повтор, 4 подсказки по одному разу, «Новая эпоха: Племя»/«Эпоха 2», `compute_index` 0 без `q17_colony` / 1 с ним, `missing` `skill:"quest"`, «Задание: …» для `bronze_age`; ре-тест 8/9 (FAIL `enter_tree_menu` — стартовые монеты в `Player._ready` до скрытия меню, исправлено ранним выходом `_show_hint`), после фикса `--import`/`--quit-after 300` 0/0. Достижимость проверена по данным: `q17_colony`/`q5_trade` — в `stone_age`, `q7_iron`/`iron_ingot` — в `bronze_age`, печь — с `tribal`, наковальня — с `bronze_age`. В F5 не проверялось: вид карточек интро/подсказок/баннера эпохи, Esc в интро, реальные подсказки при игре, порядок текстов.

## 3 — сохранение v2 и «Продолжить» (28.12.2026)

**Решено.** Эпоха переживает save → load: `EpochManager.get_save_data()` пишет `{index, id}`, `load_save_data(data)` клампит по `_epochs`, не эмитит `epoch_changed`, ставит `_saved_floor = _current_index`; `_on_game_loaded` при загрузке не пересчитывает эпоху по навыкам, `refresh_from_skills` не понижает её ниже `_saved_floor` (снимается при росте), `force_epoch` и `reset()` сбрасывают floor. Сейв — `SAVE_VERSION = 2`: в payload `"epoch"` и `"ui": {"theme": UiTheme.current}` (при непустой теме); при загрузке `EpochManager.load_save_data` до `game_loaded`, тема `UiTheme.set_theme` + запись в `user://settings.cfg` + `reapply_all(get_tree().root)`; v1 без `"epoch"`/`"ui"` грузится безопасно. Печи/костры уже сохранялись как `dynamic_nodes` через `origin_dynamic` (`campfire.gd` :237/:241, `furnace.gd` :175/:179); `stock`/маршруты чужих — `foreign_village.gd:443` (`grown_epoch`, `radius`, `coins`, `bought_today`, `market_stock`), маршруты считаются на лету (`foreign_villages.gd:238`), `regions` в сейве. 3 слота (`SLOT_COUNT = 3`), автосейв каждые 300 с (только при живом мире), при сне и при выходе по ESC, F6/F9 — в `_current_slot`; в паузе — блок «Загрузка»: «Загрузить последнее» + 3 кнопки слотов по `get_slot_info`. Ревью этапа 3: MINOR/NIT исправлены (floor эпохи, `_autosave_elapsed`, `_current_slot`, тема в `settings.cfg` и синхронизация `OptionButton`, `valid` по версии, пустая тема, две «Продолжить», мёртвый `_saved_index`).

**Код.**
- `autoload/epoch_manager.gd` — `get_save_data()` `{index, id}` (:~240), `load_save_data(data)` (clamp по `_epochs`, без эмита `epoch_changed`, `_saved_floor = _current_index`), `reset()` сбрасывает `_saved_floor`, `_on_game_loaded` без пересчёта по навыкам, `refresh_from_skills` не ниже `_saved_floor` (снимается при росте), `force_epoch` сбрасывает floor.
- `modules/save_system/save_manager.gd` — `SAVE_VERSION = 2` (:18), `"epoch"` и `"ui": {"theme": UiTheme.current}` в payload, при загрузке `EpochManager.load_save_data` до `game_loaded` + `UiTheme.set_theme`/`user://settings.cfg`/`reapply_all(get_tree().root)`; `SLOT_COUNT = 3`, `AUTOSAVE_INTERVAL = 300.0`, `_current_slot` (после успешной записи), `get_current_slot()`, `_autosave_elapsed`, `_process` → `_try_autosave()` (player, terrain, главное меню скрыто), `Events.player_slept` → `_on_player_slept`, `autosave_now()` перед выходом по ESC (`pause_menu._on_exit_world_pressed`/`_on_quit_pressed`), F6/F9 в `_current_slot`, `get_slot_info.valid` по `version <= SAVE_VERSION`.
- `modules/ui/pause_menu.gd:187-210` — блок «Загрузка»: `_continue_slot_btn` «Загрузить последнее» (шрифт 16) + 3 кнопки `«Загрузить: слот N — saved_at»`/`«Слот N — пусто»` (disabled), `_refresh_slot_buttons()` при открытии и после сохранения, `_on_load_slot_pressed(s)` (меню закрывается при успехе), `_best_slot()` — самый свежий `unix`, `_theme_option`/`_sync_theme_option()`, подсказка про текущий слот. `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (лог «объектов в загруженных чанках: 758, чанков: 81» один раз). Временный `_check_tmp` (удалён, 15/15 PASS): `save_version` 2/3 слота, `epoch_save` `{"id":"bronze_age","index":2}`/ui.theme, `epoch_load` idx=2 skills_epoch=0, `theme_load` cozy→mint, `slots` 1/2/3 valid, `autosave` has2, `cycles_10` 10/10 seed=20260101, `v1_safe` seed=20260101, `pause_buttons` 3 кнопки + «Продолжить»; ре-тест 14/14 (`saved_floor` hold idx=2, `theme.cfg=mint`, `slot_info.valid`/`bad_version`/`refuse`, `current_slot` save2, `pause.theme_option`, «Загрузить последнее», `autosave.reset` elapsed=0). В F5 не проверялось: вид блока «Загрузка» в паузе, клики по слотам, реальный автосейв по таймеру 5 минут, тема после перезапуска.

## 8.6 — создание мира, сид и сейв (28.12.2026)

**Решено.** Мир создаётся на экране меню: имя, тип (`WORLD_TYPES`: Стандартный / Лесной / Горный), сид (пустой или ≤ 0 → `WorldGenConfig.random_seed()`) и центр спавна. Перед генерацией `Terrain._enter_tree` применяет отложенные параметры (`pending_*`): `set_world(seed, spawn)`, перенос имени/типа, `pending_active = false` (до `_ready`). Сейв хранит `payload["world"] = {name, type, seed, spawn: [x, z]}`; старый сейв без `"world"` грузится значениями по умолчанию (`DEFAULT_SEED`, `Vector3.ZERO`, «Новый мир», `standard`), `world_type` валидируется по `WORLD_TYPES`. Закрыты 3 MAJOR ревью 8.6 (`set_world` без пересоздания мира, мёртвые `pending_*`, скрытие меню при неудачной загрузке) и MINOR/NIT.

**Код.**
- `modules/world/world_gen_config.gd:22-39` — `const WORLD_TYPES`, `static var world_name = "Новый мир"`, `world_type = "standard"`, `pending_active`, `pending_name/type/seed/spawn`, `skip_menu_once`, `static func random_seed() -> int: return randi() % 1000000000 + 1`.
- `modules/world/terrain.gd:70-78` — `_enter_tree`: `add_to_group("terrain")` до ветки; при `pending_active`: сид ≤ 0 → `WorldGenConfig.random_seed()`, перенос имени/типа, `set_world(seed, spawn)`, `pending_active = false` (до `_ready`/генерации).
- `modules/save_system/save_manager.gd:146-151`, `:284-302` — `save_game`: `payload["world"] = {name, type, seed, spawn: [x, z]}`; `load_game` до удаления dynamic-объектов: `payload["world"]` (нет → `DEFAULT_SEED`/`Vector3.ZERO`/«Новый мир»/`"standard"`), валидация `world_type` по `WORLD_TYPES`, `Terrain.set_world` при отличии; формат прочих ключей не менялся.
- Новый `modules/ui/main_menu.gd` (~210 строк, CanvasLayer 40, группа `"main_menu"`): Control full-rect + dim 0.6 + CenterContainer + PanelContainer 520 + VBox; «ORIGIN», «Создание мира», «Название» (LineEdit «Новый мир»), «Тип мира» (OptionButton из `WORLD_TYPES`), «Сид» (LineEdit + «Случайный»), «Начать игру», «Продолжить» (только при `SaveManager.has_save(DEFAULT_SLOT)`), «Выход»; `rig.hold_ui/release_ui`; `_ready` при `skip_menu_once` скрывает меню без построения; `_on_start_pressed`: `pending_*` + сбросы ColonyManager/WorldClock/ForeignVillages/QuestManager/RaidManager/ProfessionDB/EpochManager + `_hide_menu()` + `reload_current_scene()`; `_on_continue_pressed`: `_hide_menu()` только при `load_game(DEFAULT_SLOT) == true`.
- `main.tscn` — `ext_resource` `"30_main_menu"`, узел `MainMenu` (CanvasLayer) после `PauseMenu`; `modules/ui/pause_menu.gd:14` — `"main_menu"` в `OTHER_GROUPS` (Esc не открывает паузу поверх меню). `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (лог «объектов в загруженных чанках: 758, чанков: 81» один раз). Временный `_check_tmp` (удалён, 6/6 PASS): `menu_visible`, `menu_types` (3 типа: Стандартный/Лесной/Горный), `start_random` (seed=416528488, name=Случайный-мир, type=forest, новая сцена, меню скрыто, chunks=81), `save_world` (`has_world=true`, `{name, seed, spawn:[0,0], type:"forest"}`), `continue_restored` (seed/height/name/type совпали), `old_save` (без `"world"` → seed=20260101, «Новый мир», standard). В F5 не проверялось: вид и ввод экрана меню, выбор типа мышью, «Продолжить»/«Выход» руками, старт мира после `reload_current_scene` (игрок/камера/рельеф), переэкспорт `C:\Games\Origin\Тесты\Origin.exe`.

## 8.5 — регионы чужих деревень (28.12.2026)

**Решено.** Чужие деревни спавнятся по регионам мира 600×600 м детерминированно от `Terrain.world_seed`: регион по координате игрока `Vector2i(floori(x/600), floori(z/600))`, одна деревня на регион, сид региона `hash([region.x, region.y, Terrain.world_seed, 5851])` → RNG → шаблон из `VillagesDB.get_all_ids()`. Кандидат — в квадрате региона с отступом 15%, до 40 попыток, `height_at > 2.0` до и после `find_flat_spot(cx, cz, 12.0, 1.0, 12.0)` + `is_finite()`, `_too_close` 25 м; id `region_<x>_<y>_<slot>`, имя `ForeignVillage_<id>`; вокруг удаляются `resource_node` с метой `origin_generated` в радиусе `get_clear_radius()`. В сейве — список регионов `"regions": [[x, y]…]`, старый сейв без `regions` грузится. Закрыты фиксы ревью 8.4 (B1–B8) и утечка `ObjectDB` при выходе. Ревью 8.5: MINOR/NIT исправлены; принято как ограничение — `npc.gd:1750` ищет `resource_node` только в загруженных чанках.

**Код.**
- `modules/world/world_gen_config.gd:29-31` — `VILLAGE_REGION = 600.0`, `REGION_VILLAGES = 1`, `REGION_VILLAGE_MIN_HEIGHT = 2.0`.
- `autoload/foreign_villages.gd` — `const REGION_ID_PREFIX := "region_"`, `_regions: Dictionary`, `set_process(true)` + `_process` (игрок из группы `"player"` → `_ensure_region(_region_coord(pos))`, до `_spawned` молчит), `spawn_all(center)` в конце — `_ensure_region(_region_coord(center))`, `_region_coord`, `_region_seed`, `_ensure_region` (`VillagesDB.get_village(id)`, `duplicate(true)` + `offset = Vector3.ZERO`, `_villages[id]` до `add_child`, `_clear_resources_around(pos, get_clear_radius())`, `_regions[region] = true` после успеха), `get_save_data` + `"regions"`, `load_save_data` восстанавливает `region_*` через `_ensure_region(region)` + `load_save_data` (`is Dictionary`), `_on_game_loaded` без повторного `load_save_data`, `reset_for_new_world` — `_villages.clear()` + `_regions.clear()` + `_spawned = false`.
- Фиксы ревью 8.4: `modules/world/world_spawner.gd` — B1 `STARTER_POINT_BASE + group_idx * 1000 + placed_count` (:454/:485); B2/B4/B5 `load_save_data` :666-680 (`saved_seed != _seed_value()` → `Terrain.set_world`, `_overrides = {}` до, `_overrides = new_overrides.duplicate(true)` после, `_respawn_loaded()` под `_suppress_capture = true` всегда); B3 `_clear_zones = _collect_clear_zones()` в `spawn_chunk` :236 + `autoload/colony_manager.gd:407-409` `add_to_group("keep_clear")` поднят выше `_clear_generated_around`; B6 `iz = floori(float(cell)/float(DRY_CELLS))` :583; B7 клип деревьев чащи по границам чанка с `CHUNK_MARGIN` :370-372; B8 `_announced`/`_announce_loaded()` print один раз :133-156.
- Утечка при выходе: `modules/building/campfire.gd` `_exit_tree` — `stop()`, `stream = null`, `free()`, `_sound = null`; `autoload/audio.gd` `_exit_tree` — `OS.delay_msec(100)` после очистки `_cache` (без этого `--quit-after 300` давал `4 ObjectDB leaked` + `2 resources still in use`). `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 в 6 подряд прогонах (лог «объектов в загруженных чанках: 758, чанков: 81» один раз). Временный `_check_tmp` (удалён, 15/15 PASS): `chunks` 81/81, `start_villages` n=5, `region_diff` n=3 (`region_0_0_0` h=4.85, `region_1_0_0` h=7.80, `region_-3_1_0` h=4.01), `region_same` 7/7 matched 3/3, `no_dup` 7/7/7, `save_shape` regions=4 villages=7, `density` nodes=925, `determinism` 36/36, `seed_changes` 36/36, `chunk_time` max=23.3 мс, `override` ok, `id_unique` n=4, `seed_overrides` ok, `respawn_state` ok, `sea_follow` d=0.0; ре-тест 6/6 (`start_villages`/`region_diff`/`region_same`/`no_dup`/`save_shape`/`region_name`). В F5 не проверялось: вид региональных деревень, удаление ресурсов вокруг них, стабильность при переходе границы региона.

## 8.4 — спавн ресурсов по чанкам (28.12.2026)

**Решено.** Ресурсы и леса спавнятся детерминированно на чанк вокруг игрока и выгружаются вместе с чанками рельефа (`Terrain.chunk_loaded`/`chunk_unloaded`), без хранения всех узлов мира. Генерация на чанк — хеш-RNG `hash([coord.x, coord.y, seed, stream])` по подпотокам (леса / группы / старт); `island_radius`/`inner_clear_radius`/`starter_cluster` действуют только для чанка старта, стартовый кластер кольцом как раньше (`seed+7`, `point_id` с базой 100000). Срубленное/собранное переживает выгрузку: `_overrides` `{chunk: {point_id: state}}` хранит только недефолтное состояние; сейв — `{"seed", "overrides"}`, `load_save_data` понимает старый `{"seed": …}` и смену сида. `@export`-счётчики плотности не менялись.

**Код.**
- `modules/world/world_spawner.gd` — переписан на чанки: `spawn_chunk(coord, parent)`/`despawn_chunk(coord)`, `_loaded_chunks`, `_overrides`, `_dry_cells` (16×16, `_is_dry`), `_per_chunk(count, rng, dry)` по доле сухих клеток, `spawn_chunk` при `dry == 0` без групп (водяной чанк 0.7 мс), `_chunk_point` по маске сухих клеток (отступ 0.5 м, ≤10 попыток), `_forest_center`/деревья в чанке, `max_attempts = need*20+10`, `_collect_starter` с XY-отсевом, `_exit_tree` чистит словари; меты `origin_point_id`/`origin_chunk`/`origin_generated`; `get_save_data`/`load_save_data`; подписка на `Terrain` `chunk_loaded`/`chunk_unloaded`; print «объектов в загруженных чанках: N, чанков: M».
- `modules/world/terrain.gd` — `signal chunk_loaded(coord)`, `signal chunk_unloaded(coord)`, эмит в `_load_some`/`_unload_far`/`clear_chunks`, `loaded_coords()`.
- `modules/save_system/save_manager.gd` — пропуск меты `origin_chunk` в `save_game` (`dynamic_nodes`/`static_nodes`) и `to_remove` (`load_game`), рядом с `origin_build_managed`.
- `modules/world/sea_follower.gd` (фикс ревью 8.3) — `PlaneMesh.size` из `WorldGenConfig.SEA_PLANE_SIZE`; `_move_water` двигает `Water` вместе с `Sea` (`Water1`/`Water2` не тронуты). `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0 (лог «объектов в загруженных чанках: 758, чанков: 81»). Временный `_check_tmp` (удалён, 12/12 PASS): `chunks` terrain=81/spawner=81 (39 кадров), `density` nodes=907 dry_share=0.55 rate_dry=0.00495 vs expected=0.00468 (ratio 1.06), breakdown Tree 433/Rock 95/Sticks 76/SmallStone 81/Flint 43/Vine 66/Herb 62/IronRock 28 + старт 5/6/3/5/4, `start_chunk` near_22=27/far_nodes=65, `determinism_reload` 99/99, `seed_changes` 116/116, `chunk_time` max=41.18 мс [0.8 0.7 27.8 28.2 41.2], `override` pid=0 amount=1 restored=true old_fmt=ok, `dynamic_nodes` has_resources=false, `sea_follow`/`water_follow` (0,-64), `obstacle_reborn`, `restore_pos`, `save_cycles`. Ревью идёт. В F5 не проверялось: вид лесов/ресурсов по чанкам, плавание вдали от центра, производительность.

## 8.3 — вода и море (28.12.2026)

**Решено.** Море — один `PlaneMesh` 2000×2000 м (`Sea` на `y = 0`) с материалом `Mat_sea` (как в 2.5, матовый), `cast_shadow = 0`; скрипт `22_sea` двигает `Sea` за игроком шагом чанка (64 м), чтобы вода была бесконечной визуально. `position.xz` квантуется `floor(p / CHUNK_SIZE) * CHUNK_SIZE`, y жёстко `SEA_LEVEL`. `Water1`/`Water2` (`WaterSource`, группа `"water_source"`) — стационарные источники питья, не плоскости моря — не тронуты; `Water` (`WaterVolume`, группа `"water"`) не тронут, плавание по-прежнему по `height_at < 0`. План ошибался в «выгрузить или двигать Water1/Water2» — оставлены как есть.

**Код.**
- `main.tscn` — `Mesh_sea` `PlaneMesh size = (2000, 2000)` с `Mat_sea`, `Sea` `y = 0`, `cast_shadow = 0`, скрипт `22_sea`; `Water1`/`Water2`/`Water` не изменены.
- Новый `modules/world/sea_follower.gd` (без `class_name`) — `_ready` ставит `position.y = SEA_LEVEL`; `_process` берёт позицию узла группы `"player"` (фолбэк — `Terrain.spawn_center`) и ставит `global_position = Vector3(floor(p.x / CHUNK_SIZE) * CHUNK_SIZE, SEA_LEVEL, floor(p.z / CHUNK_SIZE) * CHUNK_SIZE)`.
- `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён, 14/14 PASS): 8.3 — `sea_y` (`y=0.000`, `mesh=true`, `size=(2000,2000)`), `sea_follow` ((1000,-700) → (960,-704), следующий шаг x=1088), `sea_far` ((5000,-5000) → (4992,-5056)), `water_sources` (`under=true`); проверки 2.12 не сломаны (`obstacle_reborn`, `restore_pos`, `save_cycles`). Ревью идёт. В F5 не проверялось: берег и море, стык с `Sea` и нормали на границах чанков, вид рельефа/биомов.

## 8.2 — чанки рельефа (28.12.2026)

**Решено.** Рельеф — сетка чанков вокруг игрока (64 м, 16 ячеек по `CELL = 4.0`, 17×17 вершин): `Terrain` стал менеджером чанков вместо одного меша на весь мир, `GRID_STEPS`/`TerrainMesh`/`TerrainShape`/`_build_mesh` убраны. Каждый чанк — `StaticBody3D` с под-мешами по биомам (материалы кэшируются в `Terrain.biome_material`) и `HeightMapShape3D` 17×17 со `scale = (CELL, 1, CELL)`. Сетка world-aligned (вершина `i` — `(c.x*N + i)*CELL`), высоты берутся из padded-сетки N+3, нормали — центральными разностями по соседям, шов 0. Загрузка/выгрузка по расстоянию до игрока: `LOAD_RADIUS = 4` (81 чанк), `UNLOAD_RADIUS = 5`, `CHUNKS_PER_FRAME = 2`; центр — по группе `"player"`, фолбэк — `spawn_center`; чанк под игроком не выгружается; `set_world` сбрасывает чанки.

**Код.**
- Новый `modules/world/terrain_chunk.gd` (`class_name TerrainChunk extends StaticBody3D`, `build(coord)`, `_build_chunk` с padded-сеткой N+3, `HeightMapShape3D` 17×17 `scale=(CELL,1,CELL)`, `_build_mesh` — под-меши по биомам, `_add_vertex` — нормали по центральным разностям с соседями, `UV_SPAN = CHUNK_SIZE * 12.0`, имя `Chunk_m1_m2`).
- `modules/world/terrain.gd` — менеджер чанков (`_process` по группе `"player"`/fallback `spawn_center`, `_center_coord = 1<<30`, `_rebuild_pending`/`_load_some`/`_unload_far`/`clear_chunks`/`chunk_count`, `_reset_chunks` на `set_world`, `biome_material` — static-кэш материалов); `GRID_STEPS`/`TerrainMesh`/`TerrainShape`/`_build_mesh` убраны.
- `modules/world/ground_surface.gd` — `ground_mesh_path = ""` (узел `Terrain` больше не меш); `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён): `chunks=81`, `mesh` (`surfaces=3`, `tris=512`, `verts=1024`, `idx_ok`, `normals_ok`, `uv_ok`), `collision` (`17×17`, `scale=(4,1,4)`, `err=0.0000`), `seam` (`diff=0.000000`), `build_ms` (`avg=4300 us`), `unload` (`clear=0`, `reloaded=81`). В F5 не проверялось: стык с `Sea` и нормали на границах чанков, вид рельефа и биомов.

## 8.1 — рельеф бесконечного мира (28.12.2026)

**Решено.** Мир больше не ограничен диском: `RADIUS`, `EDGE_HEIGHT`, краевой профиль и `GRID_STEPS`-диск убраны; `height_at(x, z)` — чистая функция мировых координат (континентальный шум + FBM-холмы + ridged-горы по маске континентального шума), ограниченная `MIN_HEIGHT = -8.0`…`MAX_HEIGHT = 40.0`, уровень моря `SEA_LEVEL = 0.0`. У `spawn_center` — выровненная площадка `height_at = 0` в радиусе `FLAT_RADIUS = 24.0` с плавным переходом до `2*FLAT_RADIUS`; из `biome_at` круг у спавна убран. Сид и центр спавна — `Terrain.world_seed` (по умолчанию `DEFAULT_SEED = 20260101`) и `spawn_center`, `set_world(seed, spawn)` пересоздаёт шумы (`_ensure_noise` с `_noise_seed`) и сбрасывает чанки. Пороги биомов: water `< SAND_MIN = -0.3`, sand `SAND_MIN..SAND_HEIGHT = 0.6`, stone `12.0`, snow `24.0`, forest/dirt/grass — по влажности. `modules/build/build_validator.gd` — `Terrain.SEA_LEVEL` вместо `EDGE_HEIGHT`.

**Код.**
- Новый `modules/world/world_gen_config.gd` (`class_name WorldGenConfig`, static const: `DEFAULT_SEED = 20260101`, `MIN_HEIGHT = -8.0`, `SEA_LEVEL = 0.0`, `MAX_HEIGHT = 40.0`, `SAND_MIN = -0.3`, `FLAT_RADIUS = 24.0`, `SAND_HEIGHT = 0.6`, `STONE_HEIGHT = 12.0`, `SNOW_HEIGHT = 24.0`, `CONTINENT_*`, `HILLS_FREQ`, `HILL_HEIGHT`, `MOUNTAIN_*`, `MOIST_FREQ`, `CELL = 4.0`, `CHUNK_CELLS = 16`, `CHUNK_SIZE = 64.0`, `LOAD_RADIUS = 4`, `UNLOAD_RADIUS = 5`, `CHUNKS_PER_FRAME = 2`, `SEA_PLANE_SIZE = 2000.0`).
- `modules/world/terrain.gd` — алиасы на `WorldGenConfig`, `world_seed`/`spawn_center`, `set_world(seed, spawn)`, `_ensure_noise` с `_noise_seed`, `height_at` (континент + FBM-холмы + ridged-горы по маске, clamp `MIN..MAX`, плоскость 0 у `spawn_center` до `FLAT_RADIUS`, плавно до `2*FLAT_RADIUS`), `biome_at_height` (water `< SAND_MIN`, sand `SAND_MIN..SAND_HEIGHT`, stone/snow, влажность), `is_flat` (`h < SEA_LEVEL`), `find_flat_spot` без `< RADIUS`; `RADIUS`/`EDGE_HEIGHT`/краевой профиль убраны.
- `modules/build/build_validator.gd` — `Terrain.SEA_LEVEL` вместо `EDGE_HEIGHT`. `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён): `spawn_zero` (`h=0`), детерминизм, сид 777 отличается 8/8, `min=-8.00`/`max=31.40`, `below_water=1814`, `above_snow=10`, доли биомов: water 44.9% / sand 4.3% / grass 16.1% / forest 15.6% / dirt 15.4% / stone 3.4% / snow 0.2%. В F5 не проверялось: вид рельефа и биомов.

## 2.5 — запасной ключ `sea` (28.12.2026)

**Решено.** Закрыто проверкой, правок не потребовалось. `SurfaceTextures.apply_to_material(mat, key)` при отсутствии текстуры (`albedo == null`) уже возвращает `key == "sea"` (`core/scripts/surface_textures.gd:113`) — запасной ключ. `Mat_sea` в `main.tscn:48-53` уже матовый (`specular_mode = 2`, `metallic_specular = 0.0`, `roughness = 1.0`, `cull_mode = 2`, `albedo_color = (0.16,0.42,0.62,0.82)`); `Sea` (`main.tscn:81`, `CylinderMesh` r=900, y=−8.4), `Water` (`main.tscn:86`, `Area3D` с `modules/world/water_volume.gd`, группа `"water"`, `water_level = 0.0`). Остальные ключи и материалы не трогались.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (3/3 PASS): `sea_fallback` (`apply_to_material(mat, "sea")` без текстуры → `true`, `"wood"` → `false`), `matte` (`spec=2`, `mspec=0.00`, `rough=1.00`), `water_group` (`under=true`, `above=false`). Файлы не менялись (2.5 — закрытие проверкой). В F5 не проверялось.

## 2.12 — деревни как препятствия для строительства (28.12.2026)

**Решено.** Хижины и станции деревень (своих и чужих) регистрируются как препятствия XZ для строительства: `BuildValidator.register_obstacle(node, center, radius)` кладёт запись в статический `_obstacles` (дедуп по XZ ±0.1, невалидные узлы пропускаются), `_is_in_obstacle` — XZ-дистанция < radius + extra. Радиусы: хижина — `2.0 * hut_scale + 0.5`, станция — `2.0`. В `validate` препятствие проверяется и в ground-ветке, и в сеточной (центр + клетки), причина — «Рядом деревня». Расстановка, имена, `hut_offsets`, `can_build_house_at` и рост деревень не менялись; `foreign_village.gd` не правился — наследуемые `_add_hut`/`_build_huts` покрывают чужие деревни (`_grow_foreign`, `load_save_data`). `GROUND_BUILD_IDS` убран → `BuildManager.GROUND_SCENES.has(piece_id)`.

**Код.**
- `modules/build/build_validator.gd` — `static var _obstacles: Array[Dictionary]`, `register_obstacle` (:19–39), `clear_obstacles()`, `obstacle_count()`, `_is_in_obstacle` (:154), проверки в `validate` :74 (ground) и :95/:98 (сетка), причина «Рядом деревня»; `GROUND_SCENES.has(piece_id)` (:62).
- `modules/village/village.gd` — `_register_hut_obstacle`/`_register_station_obstacle` (:270–279), вызовы в `_add_hut` (:265), `_add_station` (:300), `_build_huts` (:923), `_build_stations` (:987).
- `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён, 10/10 PASS): register (obstacles 4→7 — 3 хижины чужой деревни), dedup_build (7/7), blocked (причина «Рядом деревня» при деревне вне `keep_clear`), clear_obstacles → 0, blocked_cleared (valid=true), rebuild (obstacles=3, huts=3), place_far (32 м — валидно), preview_inf (valid=false, ghost_ok), restore_dup (saved=2 — дубль пропущен), counters (keep_clear 9/9, huts 0/0). Ревью идёт. В F5 не проверялось: блокировка в игре у хижин.

## 2.11 — сохранение, загрузка и снос построек (28.12.2026)

**Решено.** Постройки переживают save → load: `player.get_save_data` пишет `data["builds"]`, `load_save_data` берёт `builds` (нет ключа → `[]`) и после выхода из режима строительства вызывает `BuildManager.restore(builds)`; сейв не валидирует и не списывает ресурсы. Формат payload не менялся, ключ `builds` новый; узлы построек помечаются метой `origin_build_managed` и `save_manager` не дублирует их в `dynamic_nodes` (`save_game`) и не удаляет (`load_game`). Снос — клавиша `X` в режиме строительства (решение по умолчанию, Q20), возврат 50% стоимости (`REFUND = 0.5`, Q21). Ground-постройки после загрузки ставятся в центр клетки `cell_center` с y по `height_at`. Порог связки сокетов по Y — `MAX_CONNECT_DY = 1.0`. `build_data.gd`: `const REFUND: float = 0.5` (:23), `static func refund_of(element: Dictionary) -> Dictionary` (:45–52) — `{item_id: int(floor(count*REFUND))}` только > 0. `autoload/events.gd`: `signal building_removed(building: Node)`.

**Код.**
- `data/build/build_data.gd` — `REFUND`, `refund_of`. `autoload/events.gd` — `building_removed`. `modules/build/build_grid.gd` — `MAX_CONNECT_DY = 1.0` (порог Y один для связки и валидатора).
- `modules/build/build_manager.gd` — `get_save_data()` (`{id, cell, level=1, rot}` по `_pieces`, ground id из меты `origin_build_id`), `restore(builds)` (`clear_builds`, без валидации и списания; ground-сцены в `cell_center` с y по `height_at`, меты `origin_dynamic`/`origin_scene_path`/`origin_build_managed`/`origin_build_id`; сеточные `BuildPiece.setup`; затем `_register_sockets` → `_connect_sockets`), `remove_piece(cell) -> bool` (снос: `Events.building_removed`, чистка `_occupied`/`_pieces`/`_pieces_by_cell`/`_links`/`_piece_sockets`, возврат `refund_of` через `_refund_paid` с `push_warning` при отказе `add_item`, `queue_free`), `has_build_at(cell)`, `_parse_cell`, `_pieces_by_cell` ведётся и для ground, `rotate_preview` сбрасывает `_last_reason`/`_last_valid`, `socket_links_count() = _links.size() >> 1`, `_connect_sockets` через `MAX_CONNECT_DY`; удалены неиспользуемые `PLACE_DISTANCE`/`GROUND_FLAT_RADIUS` и мёртвая ветка.
- `modules/build/build_validator.gd` — `GROUND_BUILD_IDS` (`shalash`/`campfire`/`workbench`): ground-ветка только для них, `pillar`/`foundation` идут сеточной; `_has_edge_support` проверяет Y (`MAX_CONNECT_DY`) и встречный сокет (`_neighbor_has_counter_socket`: `target = sock_pos + dir*GRID`, `dir == -dir`), исправлено сравнение встречного сокета с `sock_pos` вместо `target`.
- `modules/player/player.gd` — клавиша `X` — `remove_piece(BuildGrid.cell_of(aim))`; `get_save_data` → `data["builds"]`; `load_save_data` → `builds` → `_build_manager.restore(builds)` после `_exit_build_mode()`. `modules/save_system/save_manager.gd` — пропуск узлов с метой `origin_build_managed` в `dynamic_nodes` и `to_remove`. `modules/ui/hud.gd` — подсказка «X — снести».
- `_check_tmp.*` удалены после проверки.

**Проверено.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён, 9/9 PASS): setup, save_load (entries=8/8, links=1, 10 циклов save→load идентичны), managed (campfire не дублируется в `dynamic_nodes`), old_save (без ключа — без ошибок), demolish, demolish_links (links 1 → 0), demolish_campfire (camp 2→1, wood +4), inventory_restore (по `refund_of`), demolish_key (X снимает постройку). Ревью идёт. В F5 не проверялось: снос по X (клавиша в игре), загрузка после рестарта.

**Фиксы по ревью 2.11.** `build_manager.gd` — `update_preview` INF-guard (:101–106: не-конечный aim → `_preview_valid=false`, `_last_valid=false`, `_ghost.hide_ghost()`, return); `_parse_cell` → Variant/null + ветка `Vector2` (:376–395); `restore` пропускает null/дубли/занятые клетки (:248–271); `remove_piece` снимает растяжку соседа (`set_socket_connected(парный, false)` до erase `_links`, :341–357) и `push_warning` при отсутствии меты (:320); `clear_builds` сбрасывает `_preview_valid` (:406); `player.gd:1101,1127–1128` — `is_instance_valid(_build_manager)` + `_find_build_manager()`; единый `GROUND_SCENES` вместо `GROUND_BUILD_IDS`.

## 2.10 — валидация установки и красный призрак (28.12.2026)

**Решено.** Проверка постановки вынесена в `BuildValidator.validate(...) -> {"ok","reason"}`: цель, дистанция ≤8 м, высота `|aim.y − height_at| ≤ 3`, наличие элемента, занятость клеток, вода (`height_at <= EDGE_HEIGHT` или `is_point_underwater` узла группы `"water"`), склон (`flat_delta > 1.0` / `is_flat`), ресурсы (`resource_node`, радиус `1.0*max(scale)+0.6` сетка / `1.2*max(scale)` ground), деревни (`keep_clear`/`get_clear_radius()`), фундамент (`requires == "foundation"`), сосед или опора (edge-сокеты: edge-сосед или `pillar` в клетке `sock.cell + dir`; по умолчанию хватает одного торца), материалы (`has_item`). При отказе `try_place` возвращает false, cost не списывается, эмитится `Events.action_failed(reason)`, HUD показывает `⛔ <last_reason()>`; призрак зелёный/красный, после постановки скрыт. Сокеты: `center`-элемент только `center`, edge — по длинной оси (±X `left/right`, ±Z `front/back` у `stairs`), `set_socket_connected` растягивает по `socket_dir`, связи с разницей Y > 0.6 пропускаются, `socket_links_count() = _links.size()/2`, `var name` → `socket_name`.

**Код.**
- Новый `modules/build/build_validator.gd` (`class_name BuildValidator extends RefCounted`, `static validate(piece_id, cell, rot_steps, aim_point, occupied, pieces_by_cell, player_pos, has_item)`; причины: «Нет цели», «Слишком далеко», «Слишком высоко», «Нет элемента», «Занято», «Вода», «Слишком крутой склон», «Здесь дерево/камень», «Рядом деревня», «Нужен фундамент», «Нужен сосед или опора», «Не хватает материалов»; ground-ветка для `socket == "ground"` кроме foundation, сеточная — клетки `cells_for`, центр блока).
- `modules/build/build_manager.gd` — `_check_valid` → `BuildValidator.validate`, `_pieces_by_cell` (чистится в `clear_builds`), `_last_reason`/`last_reason()`, `last_valid()`, `try_place` → `Events.action_failed`, `_ghost.hide_ghost()` после постановки, `socket_links_count()`, `socket_name`, Y-проверка в `_connect_sockets`.
- `modules/build/build_grid.gd` — `sockets_of` (`center` / edge по длинной оси), `socket_dir` (база ±X/±Z + поворот). `modules/build/build_piece.gd` — `set_socket_connected` по `socket_dir(name, 0)`.
- `modules/ui/hud.gd` — панель скрыта при пустом элементе, `⛔ <last_reason()>`, цвета из `UiTheme.palette()`, кэш текста/цвета/visible, `_build_label` в `apply_theme()`. `modules/player/player.gd:473–475` — `physical_keycode` приоритетом, при 0 → `keycode`.
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0/0; `--quit-after 300` 0/0. Временный `_check_tmp` (удалён, 10/10 PASS): already_occupied («Занято»), materials («Не хватает материалов»), water («Вода»), requires («Нужен фундамент» → фундамент → «Нужен сосед или опора» → pillar → валидно), resource («Здесь дерево/камень»), ghost_color (зелёный (0.25,0.9,0.3,0.55) / красный (0.9,0.2,0.2,0.55)), bridge (2 стены links=1), links (stairs по Z links=1), clear_builds (links=0). Ревью идёт. В F5 не проверялось: красный призрак и причины отказа в игре.

## 2.9 — постройки без фундамента (28.12.2026)

**Решено.** Шалаш, костёр и верстак ставятся прямо на рельеф, без сетки и фундамента: позиция — `Vector3(aim.x, Terrain.height_at(aim.x, aim.z), aim.z)`, призрак и постановка не снапаются к сетке, но ячейка занятости — `BuildGrid.cell_of(aim)`. Условия постановки: ячейка не занята, `y > Terrain.EDGE_HEIGHT`, `Terrain.is_flat(x, z, 1.0)`, дистанция ≤ 8 м, цена в инвентаре. Вместо `BuildPiece` создаётся сцена по `ItemDB.get_place_scene` (`shalash` → `shelter`, `campfire` → `campfire`, `workbench` → `workbench`): метаданные `origin_dynamic`/`origin_scene_path` до `add_child`, `global_position = _preview_pos`, `rotation.y = rot * PI/2`; сокеты не регистрируются. Списание cost атомарное, при null-сцене/узле — возврат. `clear_builds` чистит и сцены, и `BuildPiece`. Логика `shelter`/`campfire`/`workbench` не менялась.

**Код.**
- `modules/build/build_manager.gd` — `GROUND_SCENES` (:10), `GROUND_FLAT_RADIUS = 1.0` (:11), `_is_ground_piece` (:192), `update_preview` (:87), `_check_valid` (:196), `try_place` (:109), `clear_builds` (:176).
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0/0; `--quit-after 300` 0 ERROR/WARNING (объектов 2203, генерация 405 мс). Временный `_check_tmp` (удалён, 4/4 PASS): placeables (shalash → `shelter`, campfire → `campfire`, workbench → `station`, по 1 узлу, `origin_dynamic` + `origin_scene_path`), campfire_logic (campfire `can_sleep_here`, нет `get_station_id`; workbench `get_station_id() == "workbench"`; shalash `can_sleep_here()`), occupied (повтор → `is_preview_valid() = false`, `try_place() = false`), flat. В F5 не проверялось: вид и логика построек в игре.

## 2.8 — режим строительства и HUD (28.12.2026)

**Решено.** В режиме строительства HUD показывает элемент и цену: `Label` по центру внизу над хотбаром (скрыт вне режима) с текстом «Строительство: <title> — <cost_text>» и подсказкой «ЛКМ — повернуть · ПКМ — поставить · колесо — элемент · 1–9 — выбор · Esc — выход»; цвет обычный или `Color(1.0, 0.55, 0.45)` по `BuildManager.is_preview_valid()`. Клавиши 1–9 в режиме выбирают элемент по `hotkey` (0 не выбирается), хотбар цифры игнорирует, Esc снимает режим раньше паузы; ПКМ/ЛКМ в режиме не стреляют, не бьют, еда отключена.

**Код.**
- `modules/ui/hud.gd` — `_build_build_panel()` (:51), `_update_build_ui()` (:71) в `_process`, `BuildData` через `preload`.
- `modules/player/player.gd` — `_unhandled_input` (:470–478): в `_build_mode` клавиши 1–9 через `_build_id_by_hotkey` (:596), `set_input_as_handled()`; `ui_cancel` снимает режим раньше паузы.
- `modules/ui/hotbar.gd` — `_unhandled_input` (:242): выход, если `player.is_build_mode()`.
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0/0; `--quit-after 300` 0 ERROR/WARNING (объектов 2203, генерация 406 мс). Временный `_check_tmp` (удалён, 7/7 PASS): mode, keys (3→door_wall, 1→foundation, 2→wall), rotate, hotbar (цифры не меняют слот), esc (режим снят, пауза не открылась), sockets2 (L(-2,-1) R(0,-1) F(-1,-2) B(-1,0), 2 стены links=2, +foundation links=2, clear → 0), stairs (1,2). Ревью 2.7-фикс + 2.8: MAJOR нет; MINOR/NIT отложены в пакет: `set_socket_connected` для stairs (ось по `socket_dir`), `var name` → `socket_name`, Y в `_connect_sockets` (≤0.6), кэш текста HUD, цвета `_build_label` в `apply_theme`, `socket == "center"` без боковых сокетов, порядок `keycode`/`physical_keycode` как в hotbar, `socket_links_count() / 2`, скрытие панели при пустом элементе. В F5 не проверялось: призрак зелёный/красный, ввод 1–9/ЛКМ/ПКМ/Esc, панель HUD, вид стены/крыши/лестницы.

## 2.7 — элементы строительства и торцевые сокеты (28.12.2026)

**Решено.** Клетки элемента центрируются симметрично (`cells_for(footprint, cell, rot_steps)`), торцевые сокеты — по концам длинной оси (≥4 клеток → left/right/front/back + center, 1×1 → center), позиция сокета — середина ребра торца (для 2×2 не угол). Соседи связываются автоматически: только для `socket == "edge"` (foundation/ceiling/roof не связываются), по мировым `pos`: `A.pos + dir*GRID ≈ B.pos` (<0.6) и `B.dir == -A.dir`; `set_socket_connected` растягивает `Visual` по локальной оси на `(size+0.1)/size`. Геометрия составная по `piece_id`: foundation — плита + 4 бортика, door_wall — 2 столба + перекладина (3 бокса коллизии), stairs — 5 ступеней, roof — 2 ската, прочие — fallback-бокс. `stairs` footprint исправлен на `Vector2i(1,2)` (геометрия вдоль Z).

**Код.**
- `modules/build/build_grid.gd` — `cells_for(footprint, cell, rot_steps)` (`ex`/`ey` по чётности поворота, `start = -(ex/2)`), `cells_of` удалён; `sockets_of` (:43), `_make_socket` (:65), `socket_dir` (:71), `_extreme_cells` (:98).
- `modules/build/build_piece.gd` — `hp`, `sockets`, композитная геометрия, один `StandardMaterial3D` на элемент + `make_matte`, `Visual.rotation.y` и `CollisionShape3D.rotation.y` = `rot_steps*PI/2`, `set_socket_connected(name, connected)`; `origin_dynamic` не ставится (сейв — 2.11).
- `modules/build/build_manager.gd` — `_links`/`_piece_sockets`, `_is_edge_piece` (:207), `_register_sockets` (:191), `_connect_sockets` (:212), `socket_links_count()`, `clear_builds()`, `try_place` — атомарное списание с откатом, `enter_build_mode` скрывает призрак до `update_preview`, `suspend_preview()`, `rotate_preview` → `_ghost.set_preview(false)`, `is_preview_valid()`, `preview_rot()`; `_cells_for` удалён (делегирует `BuildGrid.cells_for`).
- `data/build/build_data.gd:14` — `stairs` footprint `Vector2i(2,1)` → `Vector2i(1,2)`.
- `modules/player/player.gd` — `load_save_data` → `_exit_build_mode()`; при `ui_mode` в режиме — `suspend_preview()` вместо `update_preview`.
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0/0; `--quit-after 300` 0 ERROR/WARNING (объектов 2203, генерация 414 мс). Временный `_check_tmp` (удалён, 4/4 PASS): elements, grid_rot (foundation центр (5,7) при rot 0..3, wall (5,8)/(6,7)), sockets (rot0/rot1 links=2, scale=1.025, clear_builds → 0), layout (door_wall 3, stairs 5, roof 2, rot PI/2). Ревью 2.7: MAJOR исправлены (позиция торца — середина ребра, связь только edge, stairs footprint), MINOR/NIT (часть — в 2.10/2.11).

## 2.6 — каркас строительства (28.12.2026)

**Решено.** Появился режим строительства: элементы описаны данными (`build_data.gd`, 11 элементов, цены — заглушки), позиция выравнивается по сетке 2 м (`BuildGrid`), призрак одного меша показывает валидность (`BuildGhost`, `make_matte`, unshaded/alpha, без тени), готовый элемент — `BuildPiece` (`StaticBody3D`: `Visual` + `BoxMesh` + коллизия, поворот по `rot_steps`). Узел `BuildManager` в `main.tscn` ведёт активный элемент, поворот, занятые клетки и список построек. Ввод в `player.gd`: `B` — вход/выход из режима (Esc выходит раньше паузы), ЛКМ — повернуть, ПКМ — поставить, колесо — выбрать элемент; в режиме атака/взаимодействие/еда заблокированы. Старый призрак дома (`_placing`) сохранён; меню паузы в режиме строительства не открывается.

**Код.**
- Новые: `data/build/build_data.gd` (`const ELEMENTS` — foundation, wall, door_wall, door, ceiling, pillar, stairs, roof, shalash, campfire, workbench; `ID_ORDER`; static `get_element`/`has_element`/`get_ids`/`cost_text`), `modules/build/build_grid.gd` (`class_name BuildGrid`, `GRID=2.0`, `snap`/`cell_of`/`cell_center`/`cells_of`/`rotate_cell`), `modules/build/build_ghost.gd` (`class_name BuildGhost`, `show_piece`/`set_preview`/`hide_ghost`/`rotate_to`, `cast_shadow=OFF`), `modules/build/build_piece.gd` (`class_name BuildPiece extends StaticBody3D`, `build_piece`), `modules/build/build_manager.gd` (`class_name BuildManager`, группа `build_manager`, `_active_id`/`_rot_steps`/`_occupied`/`_pieces`, `is_build_mode`/`enter_build_mode`/`exit_build_mode`/`active_id`/`rotate_preview`/`update_preview`/`try_place`/`_check_valid`/`_cells_for`/`_center_of_cells`).
- `main.tscn` — ext_resource `id="21_build"` (`uid://cdjyi50mqwa0c`) + узел `BuildManager` (`Node3D`) перед `Player`. `modules/player/player.gd` — `const BuildData`, `_build_mode`/`_build_manager`, `_find_build_manager`, `is_build_mode()`, `_enter_build_mode`/`_exit_build_mode`/`_cycle_build_piece`; `_unhandled_input` (`B` — приоритет `_placing` → режим, иначе вход при не-UI; в режиме Esc, ЛКМ, ПКМ, колесо), `_physics_process` (`update_preview(get_aim_point())`), `_on_died` → `_exit_build_mode()`. `modules/ui/pause_menu.gd:266` — не открывается при `_placing` или `player.is_build_mode()`.
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0/0; `--quit-after 300` 0 ERROR/WARNING (объектов 2203, генерация 408 мс). Временный `_check_tmp` (удалён, 6/6 PASS): manager, `BuildGrid.snap(4,0,6)` / cell (2,3), призрак поворот 0→1.57, установка foundation, wall при `rot=1` (`col_rot=1.571`, `cells=6`), `build_data` ids=11. Ревью: 3 MAJOR (поворот клеток вокруг угла вместо центра, коллизия не поворачивалась, смена элемента не сбрасывала валидность) и MINOR/NIT — исправлено. В F5 не проверялось: призрак зелёный/красный, ввод ПКМ/ЛКМ/колесо, визуал стены/крыши; HP/снос/сейв построек — этапы 2.10–2.12.

## 2.4 — ровные площадки и рельеф под застройку (28.12.2026)

**Решено.** Деревни и поселенцы ставятся на ровные места рельефа: в `Terrain` появились `flat_delta`/`is_flat`/`find_flat_spot` (при неудаче — `INF`). Своя деревня спавнит друзей только на площадках `is_flat(..., 8.0)` с фолбэком `find_flat_spot`, поднятие колонии ищет ровное место у костра; чужие деревни ищут ровное место у ±65 и разводятся по `global_position` (при конфликте сдвиг +25 по X). Фильтр биомов у ресурсов (`BIOME_RULES`, `_biome_ok`) добавлялся и полностью откатан по слову пользователя — ресурсы спавнятся случайно по всей карте; биомы в `terrain.gd` остались (материалы + ровные площадки деревень).

**Код.**
- `modules/world/terrain.gd` — `flat_delta(x, z, radius)`, `is_flat(x, z, radius, max_delta := 1.0)` (:156), `find_flat_spot(x, z, radius, max_delta := 1.0, search_radius := 40.0)` (:165) → `Vector3` (`INF` при неудаче).
- `autoload/colony_manager.gd` — `_spawn_friend`: фильтр `is_flat(px, pz, 8.0)` + фолбэк `find_flat_spot`; `_raise_colony`: `find_flat_spot(fire_pos, 12.0, 1.0, 12.0)`.
- `autoload/foreign_villages.gd` — `_spawn_village` ищет ровное у ±65 (`find_flat_spot(base, radius, 1.0, 40.0)`), `_too_close` по `global_position` (группа `"foreign_village"`), при конфликте сдвиг +25 по X. `_check_tmp.*` удалены после проверки.

**Проверка.** Временный `_check_tmp` (удалён, 5/5 PASS): 6 поверхностей, `biome_at == biome_at_height` (0 расхождений из 200), своя деревня (13,0,13) `flat_delta=0.0316`, 4 чужие 0.1027–0.4232, объектов 2203, генерация 678–1142 мс; `--import` OK, `--quit-after 300` 0 ERROR/WARNING. Ревью: MAJOR (двойной сэмплинг шума) и MINOR — исправлено. В F5 не проверялось: вид деревень на рельефе.

## 2.3 — биомы рельефа по высоте и влажности (28.12.2026)

**Решено.** Рельеф раскрашен шестью биомами: `sand` у воды, `grass`/`dirt` в низинах, `forest` по влажности, `stone` на высотах, `snow` на вершинах. Биом в точке доступен из кода через `Terrain.biome_at(x, z)` (для 2.4), влажность — `Terrain.moisture_at(x, z)`. Вместо одного `surface` меш `TerrainMesh` делится на 6 под-мешей в одном `ArrayMesh`, каждый со своим материалом без бликов. `Sea` и `beach_mesh_path` не тронуты; новых файлов нет, новых `class_name` нет.

**Код.**
- `modules/world/terrain.gd` — константы `SAND_HEIGHT = 0.6`, `STONE_HEIGHT = 12.0`, `SNOW_HEIGHT = 24.0`, `MOIST_FOREST = 0.12`, `MOIST_DIRT = -0.12`, `MOIST_FREQ`, `MOIST_SEED`, `BIOME_ORDER` (grass, forest, dirt, sand, stone, snow); static `_moisture: FastNoiseLite` (FBM, octaves 3, gain 0.5) в `_ensure_noise`; `moisture_at(x, z)`; `biome_at(x, z) -> String` (r ≤ `FLAT_RADIUS` → grass; h ≤ `SAND_HEIGHT` → sand; h ≥ `SNOW_HEIGHT` → snow; h ≥ `STONE_HEIGHT` → stone; влажность > `MOIST_FOREST` → forest; < `MOIST_DIRT` → dirt; иначе grass); `_build_mesh` делит ячейки по биомам (словарь `biome_tools`, `_add_cell_vertex`, `generate_tangents()`, `commit_to_arrays` + `add_surface_from_arrays` + `surface_set_material`, поверхности в порядке `BIOME_ORDER`); `_biome_material` вместо `_build_material` (tint 1,1,1 при текстуре; forest 0.72/0.86/0.66 с текстурой grass; без текстуры — цвет-заглушка биома; `normal_strength = 0.8`; tile 102 для sand / 107 остальные; `SurfaceTextures.apply_to_material` + `make_matte`).
- `modules/world/ground_surface.gd` — `_already_textured(mesh)` не перезаписывает поверхности `Terrain/TerrainMesh` (лог «GroundSurface: у меша свои материалы, пропуск», `applied` не растёт), шапка обновлена; `Sea` и пустой `beach_mesh_path` не тронуты.
- `_check_tmp.*` удалены после проверки.

**Проверка.** `--import` 0 ERROR / 0 WARNING; `--quit-after 300` 0 ERROR/WARNING, счётчики 126 предметов / 114 рецептов / 24 задания / 14 профессий / 9 навыков / 9 существ / 14 жителей / 4 расы / 4 деревни / 4 эпохи (текущая `stone_age`), `GroundSurface: у меша свои материалы, пропуск`, `WorldSpawner: объектов: 2203 (радиус 385 м), генерация 992–1017 мс`. Временный `_check_tmp` (удалён, 3/3 PASS): `center_biome` (`biome_at(0,0) == "grass"`), `biomes_all` (все 6 биомов встречаются), `surfaces` (6 поверхностей: `albedo_texture != null`, `specular_mode = 2`, `roughness = 1.0`, `metallic_specular = 0.0`). Распределение по сетке 2 м (148 225 точек): sand 76 517 (51.6%), stone 26 676, snow 12 383, forest 11 752, dirt 10 569, grass 10 328; песок включает дно под водой и прибрежное кольцо (`h ≤ SAND_HEIGHT = 0.6`), центр r ≤ 24 — всегда grass. Ревью: MAJOR (заглушечный tint перемножался с цветной текстурой) и MINOR (нет `generate_tangents()` при включённых картах нормалей, правило центра перекрывало песок, ложный лог `ground_surface`, устаревшая шапка) — исправлено. В F5 не проверялось: вид биомов, состав на глаз, стык с `Sea`, нормали на границах под-мешей.

## 2.2 — ландшафт: объекты на высотах `Terrain.height_at` (28.12.2026)

**Решено.** Все объекты мира, деревни, НПС, звери, игрок и прицел больше не живут на `y = 0`, а берут высоту из `Terrain.height_at(x, z)`. Спавнер ставит объекты только на суше (кроме плоского центра r ≤ 24), число объектов 2203 — это полная сумма счётчиков спавнера (прежние 6950 включали узлы неудачных попыток, создававшиеся до проверок). Имущество, рецепты, баланс и осада не менялись, новых файлов нет.

**Код.**
- `modules/world/world_spawner.gd` — `_ground_point` (y = `Terrain.height_at`, при `h <= 0.05` возвращает `Vector3.ZERO`, кроме r ≤ `Terrain.FLAT_RADIUS`), `_random_point` до 64 попыток, циклы `_spawn_forests`/`_spawn_starter_group`/`_spawn_group` на `while spawned < count and attempts < max_attempts`, бюджеты прежние. Счётчик `объектов:` — `get_child_count()` = 2203.
- `modules/player/player.gd` — `_spawn_position` (:47), призрак высоты + 0.06 (:869), вызов `can_build_house_at` (:879), установка объекта (:918), `_place_house_project` (:942), `load_save_data` (:1001–1004) поднимает `global_position` и `_spawn_position` при y ниже `height_at − 0.5`.
- `modules/npc/npc.gd` (:155/387/729/1535), `modules/creatures/creature.gd` (:246) — `height_at`.
- `autoload/colony_manager.gd` (:228/372/411/478; после `village.global_position = center` (:390) — `village.call("refresh_ground_heights")`), `autoload/foreign_villages.gd` (:69).
- `modules/village/village.gd` — `_add_hut`/`_add_station`/`_add_resident`/`_build_campfire`/`_build_depot`/`_build_huts`/`_build_stations`/`spawn_wanderer` берут локальную `y = height_at(мировая) − global_position.y`; новый `refresh_ground_heights()` (:975–987); `can_build_house_at` (:551–574) — пороги 5.5/3.5/4.0 в XZ; дедуп хижин/станций по XZ. `modules/village/foreign_village.gd` (:120/143/198).
- `core/scripts/camera_rig.gd` — новый `_ground_hit` (:378+, шаг 0.25 м, 4 уточняющих деления, ранние выходы: `dir.y >= -0.01` → INF, `origin` ниже рельефа → INF), `get_aim_point` (:327), `_aim_from_screen` (:362), `_update_aim_marker` (:463, `maxf(0.03, height + 0.03)`); прежний путь по плоскости оставлен запасным.
- `_check_tmp.*` удалены после проверки. `core/scripts/surface_textures.gd` — запасной ключ `sea` (`apply_to_material` возвращает `true` без текстуры) в рабочем дереве с этапа 2.5.

**Проверка.** `--import` 0 ERROR / 0 WARNING. `--quit-after 300` 0 ERROR/WARNING, счётчики 126 предметов / 114 рецептов / 24 задания / 14 профессий / 9 навыков / 9 существ / 14 жителей / 4 расы / 4 деревни / 4 эпохи (текущая `stone_age`), `GroundSurface: текстура grass подключена`, `WorldSpawner: объектов: 2203 (радиус 385 м), генерация 757 мс` (в разных прогонах 417–757 мс). Временный `_check_tmp` (8/8 PASS, удалён): `resources_children = 2203`, `resources_off_ground = 0 из 2203` (допуск 0.35 от `Terrain.height_at`), `resources_under_water = 0` (h < −0.1), `center_points = 31, 0 вне допуска` (r ≤ 24), `player_on_ground = 0.00`, `villages_on_ground = ok 1 из 1`, `npcs_on_ground = ok 8 из 8`, `aim_point = (0.698522, 0.0, -6.058886)` (на рельефе), `spawn_time = 2237`. Профиль рельефа (отдельный замер): суша 56.6% (h > 0.05), вода 43.4%, min −1.5, max 34.4, среднее 6.25, внешний край 24%. Ревью: замечания учтены — `village.refresh_ground_heights` после переноса деревни, ранние выходы в `_ground_hit`, XZ-дистанции в `village.can_build_house_at`, подъём `_spawn_position`/`global_position` в `load_save_data`. В F5 не проверялось: вид рельефа, стык с `Sea`, тени и нормали, вид из центра.

## 2.1 — рельеф: модуль Terrain (27.12.2026)

**Решено.** Плоские `Ground` (цилиндр) и `Beach` (кольцо) заменены настоящим рельефом: `FastNoiseLite` с постоянным сидом даёт горы до 34 м в дальней части острова и мягкие низины, центр ровный, за радиусом 385 м высота уходит под воду (−1.5 м). Меш — один `ArrayMesh` (surface `grass`), коллизия — `HeightMapShape3D` того же поля высот, высота доступна из кода через статическую `Terrain.height_at(x, z)`. `Sea`, `Water`, `GroundSurface`, деревня, ресурсы и звери не тронуты; объекты пока по-прежнему на y=0 — их перевод на высоту это этап 2.2.

**Новые файлы.**
- `modules/world/terrain.gd` — `class_name Terrain extends StaticBody3D`: `SEED=20260101`, `RADIUS=385`, `CELL=4.0`, `GRID_STEPS=97` (N=195, 38 025 вершин), `FLAT_RADIUS=24`, `EDGE_HEIGHT=-1.5`, `MOUNTAIN_HEIGHT=34`, `MAX_HEIGHT=35`; `static func height_at(x, z)` с ленивым static-кэшем `FastNoiseLite`, ровным центром, smoothstep и горами только в дальней части, спадом к −1.5 за `RADIUS`; `_ready()` строит `TerrainMesh` (`ArrayMesh` через `SurfaceTool`, один surface `grass`, материал `SurfaceTextures.make_matte`, аналитические нормали) и `TerrainShape` (`HeightMapShape3D`, `map_width/map_depth = N`, `map_data`, `scale = (CELL, 1, CELL)`).
- `main.tscn` — удалены `Ground/GroundMesh/GroundShape`, `Beach/BeachMesh/BeachShape` и их sub_resource (`Mat_grass`, `Mesh_island`, `Shape_island`, `Mat_sand`, `Mesh_beach`, `Shape_beach`); добавлен узел `Terrain` (StaticBody3D, parent `World`) + ext_resource `20_terrain` (`uid="uid://cc4tik56023g5"`). `modules/world/ground_surface.gd` — `ground_mesh_path = "Terrain/TerrainMesh"`, `beach_mesh_path = ""` (в `_apply_mesh` ранний `return false` на пустой путь); `sea_path` и экспорты без изменений. `world_spawner.gd`, `player.gd`, `colony_manager.gd`, `npc.gd`, `village.gd`, `foreign_village*.gd`, `camera_rig.gd`, `creature.gd`, `raid_manager.gd`, `quest_manager.gd` не менялись.

**Проверка.** `--headless --import` 0/0; `--headless --quit-after 300` 0 ERROR/WARNING, счётчики прежние (6950 объектов, радиус 385 м, генерация 1125 мс; 126 предметов, 114 рецептов, 24 задания, 14 профессий, 9 навыков, 9 зверей, 14 НПС, 4 расы, 4 деревни, 4 эпохи), в логе `GroundSurface: текстура grass подключена`. Временный `_check_tmp` (удалён) 16/16: ArrayMesh ≥1 surface, материал матовый (`specular_mode == SPECULAR_DISABLED`, roughness ≥ 0.999, metallic_specular ≤ 0.001), `HeightMapShape3D` N×N нечётное, `map_data` заполнен, `height_at` детерминирована, центр |h| ≤ 0.1, min −1.500, max 34.133, за `RADIUS` → `EDGE_HEIGHT`, 1000 вызовов 1 мс, коллизия == `height_at` (0.0000), меш == `height_at` (0.0000), треугольники лицом вверх (min cross.y 16.0). Ревью: `terrain.gd` чисто, замечания (uid ext_resource, `float(i)/100.0`, доп. проверки) исправлены. В F5 не проверялось: вид рельефа (горы/низины/берег), стык с `Sea`, тени и нормали, вид из центра.

## 1 — FPS-счётчик в HUD (27.12.2026)

**Решено.** В правом верхнем углу HUD показывается счётчик FPS, обновляется 4 раза в секунду; смена темы интерфейса его не перекрашивает. Новых файлов нет, менялся один файл.

- `modules/ui/hud.gd` — `_fps_label`, `_build_fps_label()`, `_update_fps_ui()` раз в 0.25 с; `Label` справа сверху, `font_color Color(0.0,0.0,0.0)`, `outline_size 4`, `font_outline_color Color(0.9,0.93,0.88)`; `apply_theme` его не перекрашивает.

**Проверка.** `--headless --import` 0/0; `--headless --quit-after 300` 0 ERROR/WARNING, счётчики прежние (6950 объектов, 126 предметов, 114 рецептов, 24 задания, 14 профессий, 9 навыков, 9 зверей, 14 НПС, 4 расы, 4 деревни). `_check_tmp` не создавался (правка UI). В F5 не проверялось: вид и позиция счётчика, обновление.

## 0x — иконки крафтов, компактные окна, папки звуков и иконок (27.12.2026)

**Решено.** Строки рецептов в крафте и навыках стали компактными: иконка результата, иконки ингредиентов с количеством и подсказками, кнопка «Создать» с причиной блокировки. Окна больше не выходят за экран: размер ограничен вьюпортом (viewport − 48, не ниже 240), у диалога и паузы — вертикальная прокрутка. Под звуки и иконки заведены папки с README ожидаемых имён.

**Новые файлы.**
- `assets/audio/sfx/weapons/README.txt` — `bow_shot`, `arrow_hit`.
- `assets/audio/sfx/player/README.txt` — `eat`, `drink`, `tool_break`, `chop_tree`, `level_up`.
- `assets/audio/sfx/quests/README.txt` — `quest_accept`, `quest_done`; `assets/audio/sfx/npc/README.txt` — `npc_talk`.
- `assets/ui/icons/README.txt` — PNG 64×64 `<id предмета>.png`.

**Код.**
- `autoload/audio.gd` — `_load_key` ищет в корне sfx, `campfire/` и подпапках первого уровня (`static var _subdirs`, `_subdirs_ready`, DirAccess один раз); ключи weapons/player/quests/npc звучат автоматически при появлении файлов.
- `modules/ui/ui_theme.gd` — `ICON_DIR = "res://assets/ui/icons/"`, `ICON_SIZE = 64`, `static var _icons`, `item_icon(item_id)` (PNG если есть, иначе заглушка 64×64 по типу предмета: `_icon_color`/`_icon_type`/`_make_stub_icon` через fill_rect), `item_tooltip(item_id, extra)` (имя + описание + extra).
- `modules/crafting/crafting_menu.gd`, `modules/ui/inventory_panel.gd` (`_build_recipe_row`) — иконка результата 48×48 с подсказкой «Результат ×N», иконки ингредиентов 32×32 с «×N» и подсказкой «Нужно: N», кнопка «Создать» 92×34 (84×32) с причиной блокировки в подсказке, при `reason != ""` причина текстом под кнопкой (font 12, `Color(0.62,0.20,0.14)`); текстовых названия/статуса больше нет, `_format_inputs`/`_form_inputs` удалены.
- `modules/ui/skills_panel.gd` (`_build_learned_card`) — иконка результата 26×26 (`modulate` `RecipeDB.get_prof_color`), иконки ингредиентов 18×18 с подсказками, подпись Label (имя · станция · навык N, font 12).
- Окна: `modules/ui/dialog_panel.gd`, `modules/ui/pause_menu.gd` — вертикальный ScrollContainer между margin и vbox (`_scroll`, SCROLL_MODE_DISABLED, SIZE_EXPAND_FILL); у всех 6 окон (dialog, pause, trade, storage, quest, skills) `_apply_viewport_fit` + сигнал `size_changed`: ширина/высота = min(base, viewport − 48) с нижней границей `maxf(..., 240)`, скроллы trade/storage/quest поджимаются от вьюпорта.

**Проверка.** `--headless --import` 0 ошибок; `--headless --quit-after 300` чисто (0 ERROR/WARNING, счётчики прежние: 6950 объектов, 126 предметов, 114 рецептов, 24 задания, 14 профессий, 9 навыков, 9 зверей, 14 видов НПС, 4 расы, 4 деревни). `_check_tmp` не создавался (правки UI/ассеты). В F5 не проверялось: вид иконок-заглушек, подсказки при наведении, подписи рецептов, окно жителя с прокруткой, ресайз окна.

## 0w — темы UI Night/Mint (27.12.2026)

**Решено.** У интерфейса три темы — Cozy (прежняя), Mint (светлая зелёная) и Night (тёмная сине-серая). Выбор — в меню паузы («Тема интерфейса»), сохраняется в `user://settings.cfg` (`[ui] theme = cozy|mint|night`) и применяется при следующем запуске. Наборов PNG для Mint/Night нет — цвета накладываются поверх текстур `assets/ui/cozy/`. Новых файлов нет, менялись 4 файла.

- `modules/ui/ui_theme.gd` — `THEMES = ["cozy","mint","night"]`, `SETTINGS_PATH`/`SETTINGS_SECTION`/`SETTINGS_KEY`, `static var current`, `theme_version`, кэш палитры (`_pal`, `_pal_name`); `set_theme` (неизвестное имя → `cozy`), `ensure_theme` (читает ключ из `settings.cfg`), `_palette`/`palette` (`tint`, `font`, `font_soft`, `font_accent`, `font_disabled`, `scroll`, `slot_tint`, `dark_fix`; у `cozy` — прежние константы), `style(..., tint_override)` ставит `modulate_color` в `tint_override`, `slot_style`/`slot_selected_style` через `style` с `slot_tint`, `get_theme` из палитры, `_fix_label_colors` хранит исходный цвет в meta `ui_base_mod` и правит подписи по `dark_fix`, `reapply_all` вызывает `apply_theme()` у узлов.
- `modules/ui/pause_menu.gd` — `SETTINGS_PATH = UiTheme.SETTINGS_PATH`, строка «Тема интерфейса» (`HBox` + `Label` + `OptionButton` по `UiTheme.THEMES`), `_on_theme_selected` → `set_theme` + `reapply_all(get_tree().root)` + `_save_settings`; `_load_settings`/`_save_settings` ключ `ui/theme`.
- `modules/ui/hotbar.gd` — `apply_theme`, `key` в `_slots_ui`. `modules/ui/hud.gd` — `apply_theme`, `_needs_bg`.

**Проверка.** `--headless --import` 0 ошибок; `--headless --quit-after 300` чисто (0 ERROR/WARNING, 6950 объектов, 126 предметов, 114 рецептов, 24 задания, 14 профессий, 9 зверей, 14 видов НПС, 4 расы, 4 чужие деревни — счётчики без изменений). Временный `_check_tmp` (удалён) 20/20. В F5 не проверялось: вид тем Cozy/Mint/Night в ESC-меню, переключение темы на открытых окнах (инвентарь, крафт, торговля, диалог, склад, задания, навыки, HUD, хотбар), сохранение и чтение `ui/theme` после перезапуска, обновление вкладок окон при следующем открытии.

## 0v — торговля между деревнями (27.12.2026)

**Решено.** Деревни сами торгуют друг с другом: у каждой есть небольшой запас того, что ей нужно (спрос), и она берёт это дороже; своё производство продаёт дешевле. Игрок видит спрос и получает бонус за поставку. Торговцы, их монеты и инвентарь, налёт, осада, предметы, рецепты и HUD не менялись; новых файлов нет.

- `modules/village/foreign_village.gd` — `MARKET_STOCK_CAP = 6`, `MARKET_BUY_MULT = 0.9`, `MARKET_SELL_MULT = 1.25`, `market_stock` 0…6, `add_market_stock`/`consume_market_stock`/`get_market_stock`, `get_buy_market_mult`/`get_sell_market_mult`, `get_market_summary` (`produce`/`demand`/`waiting`), сейв с clamp 0…6.
- `autoload/economy.gd` — `get_buy_price_in` учитывает −10% для `produce`; новый `get_sell_total_in` с бонусом за спрос: `bonus = min(count, market_stock)`, `bonus_price = maxi(base_price, int(round(price * trade_sell_rate * village_sell_mult * 1.25)))`, итог `bonus * bonus_price + (count - bonus) * base_price`; `sell` списывает спрос, `sell_all_junk` считает цену до `sell`; `get_sell_total` не менялся.
- `autoload/foreign_villages.gd` — `run_trade_routes`: раз в 3 дня (`TRADE_INTERVAL_DAYS`), не больше 2 маршрутов (`TRADE_MAX_ROUTES`), партия 2 (`TRADE_BATCH`) с потолком 6, ротация по `cycle = day/3 - 1`, 30 пар source `produce` → dest `goods`, у деревни ≤ 1 исходящего и 1 входящего; `Events.notice` «<Откуда> → <Куда>: <Товар>, N шт.» только по принятым поставкам; `trade_completed` не эмитится; `last_trade_day` и `_trade_pairs` в сейве/сбросе.
- `modules/ui/trade_panel.gd` — перенос строк `_shop_info`, строки «Деревня производит: …» и «Ждут поставок: …», пометка «Дёшево здесь», цена по `get_sell_total_in` и суффикс «  (высокий спрос)».

**Проверка.** `--headless --quit-after 300` чисто (0 ERROR/WARNING, 6950 объектов, счётчики без изменений). Временный `_check_tmp` (удалён) 119/119: рынок, множители, `get_sell_total_in` (0 нарушений анти-арбитража перебором эпох × репутации × скидки навыка), `sell`/`sell_all_junk`, `run_trade_routes`, сейв, `TradePanel`. В F5 не проверялось.

## 0u. Расы НПС и чужие деревни (27.12.2026)

**Решено.** Чужие деревни — 4 вокруг колонии, по расе на деревню; развиваются медленнее (множители 0.7), у своей расы свои цены, репутация и ступени товаров (0 / 30 / 60). Налёт, осада, `raider`/`raider_brute`, фракция `wild`, деревня игрока, `colony_manager`, `raid_manager`, предметы, рецепты, эпохи и HUD не менялись.

**Новые файлы.**
- `data/races/races_data.gd` — 4 расы: `marsh` «Болотные» (кожа `B7C9A0`, одежда `8FA0A8`, «осторожный»), `mountain` «Горные» (`D9A98A`/`8C7A6B`, «суровый»), `forest` «Лесные» (`CFAE86`/`7F9A62`, «мирный»), `coast` «Береговые» (`E3B48F`/`7FA3BF`, «общительный»); у всех `buy_mult 1.3`, `sell_mult 0.35`, `rep_rate 5`, `desc`.
- `data/villages/villages_data.gd` — 4 деревни (`radius 12.0`, `epochs 3`, `growth/work/learning_mult 0.7`, по 4 жителя: торговец + gatherer/hunter/idle; `sells`, `sells_rep30`, `sells_rep60`, `produce`, `goods`, `route`, `desc`): `marsh_huts` (-65, 0, 0) `marsh`, монет 110; `mountain_mine` (65, 0, 0) `mountain`, 90; `forest_camp` (0, 0, -65) `forest`, 120; `coast_camp` (0, 0, 65) `coast`, 100. Товары: marsh `meat, egg, berry, rope` / 30 `dried_meat, herb` / 60 `herbal_tea, healing_salve`; mountain `stone, charcoal, iron_ore` / `stone_axe` / `iron_ingot, nails`; forest `sticks, wood, plank, rope` / `hide, cloth` / `hunting_bow, leather`; coast `flint, fat, torch` / `stone_pickaxe` / `flint_hatchet, arrow`. Имена жителей: Ил/Тина/Осока/Ряска, Кремень/Гранит/Утёс/Кряж, Лоза/Кедр/Белка/Ясень, Камыш/Ракуш/Чайка/Солёный.
- `autoload/races_db.gd` — `get_race_name`, `get_buy_mult`, `get_sell_mult`, `get_rep_rate`, `get_skin_tint`, `get_clothes_tint`, `get_temperament`, `has_race`; неизвестный id → имя = id, множители 1.0/0.5, темперамент пуст.
- `autoload/villages_db.gd` — `get_village_name`, `get_price_hint` (`cheap`/`dear`, до 2), геттеры данных; неизвестный id → пусто.
- `modules/village/foreign_village.gd` (`extends Village`) — чужая деревня: `setup(data)`, `_ready` (костёр, склад `VillageDepot` на 24 слота, хижины 0.85 / 2 места, станции, жители), `tick(day, epoch)` (рост `floor(epoch * growth_mult)` до `max_epochs`, монеты, `_keep_campfire_lit`), `get_shop_items`/`get_price_hint`, `get_save_data`/`load_save_data`; `_ready`/`_enter_tree` без `super`, поэтому групп `saveable`/`village` и подписок `Village` у неё нет.
- `autoload/foreign_villages.gd` — `spawn_all`, `tick_all(day)` (по `day_started`), `get_village`/`get_all`/`get_by_group`/`get_nearest`/`is_spawned`, сейв/загрузка (по `game_loaded`), `reset_for_new_world`, реакция на `colony_stage_changed`.

**Перекраска.** `core/shaders/caveman_anim.gdshader` (uniform `tint_mask`, `use_tint`, `skin_tint`, `clothes_tint`), маска `assets/models/caveman/CavemanTintMask.png`, `core/scripts/caveman_model.gd::setup(model, texture, skin, clothes, tint_mask)`, `core/scripts/humanoid_visual.gd::build_caveman(parent, scale, skin, clothes)`; `Npc._build_visual` → `build_caveman(...)`, иначе fallback `HumanoidVisual.build(...)`. `build(...)` не менялся.

**Код.** `autoload/economy.gd` — репутация 0…100 по id деревни (`set_reputation_data`, `get_reputation`, `get_reputation_discount`: 0% до 30, 15% с 30, 25% с 60), `get_buy_mult`/`get_sell_mult` по расе, `get_buy_price_in`/`get_sell_price_in`/`get_sell_total`, `get_discount_of`, `buy`/`sell`/`sell_all_junk` (продажа в деревню тоже даёт репутацию; `sell_all_junk` не трогает `coin`, инструменты и апгрейды), все сделки эмитят `Events.trade_completed(npc, item_id, count, bought)`. `data/npcs/npcs_data.gd` — 4 базы `foreign_*` (видов НПС 14): faction `strangers`, `race_id`, `price_multiplier 1.0`, `inventory_size 28`. `modules/npc/npc.gd` — `race_id`, `village_id`, `trader`/`trader_coins`, `_fill_trader_stock`/`refill_stock` (лимит 10, для чужих стек ≥ 20 → 4, иначе 2), `get_shop_items`/`get_buy_price`/`get_sell_price` по своей деревне, `_foreign_village`, `_home_near_village`, `_roll_traits`, `get_work_speed_mult`/`get_learning_mult`, `get_faction_name` по расе, сейв/загрузка полей расы и деревни. `modules/save_system/save_manager.gd` — `_last_foreign_data`/`get_last_foreign_data`. `modules/ui/trade_panel.gd` — строка «Репутация у деревни: N». `modules/ui/pause_menu.gd`, `project.godot` — 3 автозагрузки (`RacesDB`, `VillagesDB`, `ForeignVillages`).

**Исправлено при проверке (3 бага).** `ForeignVillage.load_save_data` — досоздаёт хижины от `base_huts` до `base_huts + grown_epoch` (с проверкой `_add_hut`); `ForeignVillages._spawn_village` — `position` и запись в `_villages` до `add_child`; `ForeignVillages.reset_for_new_world` — сначала `queue_free()` деревень, затем проход по группе `foreign_npc` с `is_instance_valid`/`is_queued_for_deletion`, сброс `_last_day = 0`, `_spawned = false`, репутации.

**Проверка.** `--headless --import` и `--quit-after 300` без ошибок (14 жителей, 4 расы, 4 деревни, 126 предметов, 114 рецептов, 24 задания, 6950 объектов). Временный `_check_tmp` (удалён) 586/586: SaveManager пуст; RacesDB (4 расы + `zzz`); VillagesDB (4 деревни, подсказки, `zzz`); Economy (множители, скидки 0/15/25%, формулы, `get_sell_total`); `spawn_all` (4 деревни, позиции, группы, `get_nearest`, `get_by_group` = 4 жителя, повторный вызов не плодит); внутренности `marsh_huts` (геттеры, костёр горит без групп `saveable`/`interactable`, склад 24, 3 хижины / 6 мест, станций нет); 16 жителей (имена `FV_<id>_<имя>`, раса, фракция, `home_position` из данных, торговцы с монетами); товары и сток торговца (ступени 0/30/60, без дублей, `refill_stock`); цены торговца; `Economy.buy/sell/sell_all_junk` (тексты отказов, монеты, репутация 5 → 10, событие `trade_completed`); `tick` (рост до 3 эпох, радиус 16.5, монеты 35, потолок; `tick_all` по `_last_day`); сохранение деревни (клампы, `bought_today`); `ForeignVillages` (сейв/`game_loaded`/`reset_for_new_world` → 0 деревень и 0 жителей, повторный `spawn_all` → 4/16); `TradePanel` (заголовок, строка репутации, сетки, `close_panel`); сохранение жителя (клампы, восстановление); `build_caveman` (узел «Model» с оттенками и без). Повторный `--quit-after 300` после удаления `_check_tmp` — чисто. В F5 не проверялось (вид чужих деревень, перекрашенные НПС, позиции жителей у своей деревни, окно торговли с чужим торговцем).

## 0t. Охота с луком: два лука, стрелы и снаряд (27.12.2026)

**Решено.** Дальний бой — отдельная ветка ЛКМ: выбран лук → выстрел, иначе прежний ближний удар. Стрела — настоящий
снаряд с полётом и рейкастом, а не мгновенный удар. Ближний бой, налёт, осада, `raider`/`raider_brute` и фракция `wild`
не трогались.

**Новый файл `modules/projectiles/arrow.gd`** (`extends Node3D`, без `class_name`, чтобы не плодить реестр имён и
не требовать `--import`). Поля `shooter: Node3D`, `direction`, `damage`, `speed` 24.0, `lifetime` 1.6, `_age`.
`_ready()` строит визуал кодом: древко (`CylinderMesh` r 0.011 h 0.5) и наконечник (цилиндр r 0.022 → 0.0005 h 0.08
в z −0.29), оба через `SurfaceTextures.make_matte`, ориентация `visual.basis = Basis.looking_at(direction, Vector3.UP)`.
`_physics_process(delta)`: нет `shooter`/направления → `queue_free()`; `_age > lifetime` → `queue_free()`; затем ручной
рейкаст `PhysicsRayQueryParameters3D.create(from, from + dir * speed * delta)`, `exclude = [shooter.get_rid()]`,
`collide_with_areas = false`, `collide_with_bodies = true`. Попадание засчитывается только при `_age > 0.08` (чтобы
стрела не била в стрелка на первом кадре); у коллайдера есть `take_damage` → `take_damage(damage, shooter)` +
`Audio.play(&"arrow_hit", -6.0, 0.1)` + `queue_free()`, иначе стрела летит дальше (в землю — по `lifetime`).

**Данные — `data/items/items_data.gd`:** `crude_bow` («Грубый лук», `type` `tool`, `tool_class`/`weapon_class`/
`weapon_kind` `bow`, `damage` 9.0, `tier` 1, прочность 60, `stack` 1, цена 18), `hunting_bow` (13.0, тир 2, прочность 110,
цена 40), `arrow` (`type` `resource`, `stack` 50, цена 2). Комментарий-легенда `weapon_class` дополнен `"bow"`.

**Рецепты — `data/recipes/recipes_data.gd`** (все `station "hand"`, после блока копий): `crude_bow` (группа «Оружие»,
`sticks 5 / vine 3 / fat 1`, `xp` survival 8 / combat 2, `work_steps` 4, `difficulty` 1.0); `hunting_bow` («Оружие»,
`sticks 6 / rope 2 / hide 2 / bone 2`, survival 14 / combat 4, `work_steps` 6, `difficulty` 1.4); `arrow` (группа «Стрелы»,
`output.count 6`, `sticks 2 / small_stone 2 / fat 1`, survival 3, `work_steps` 2, `difficulty` 0.6).

**`autoload/item_db.gd`:** `get_weapon_class()` — если `weapon_class` нет, берётся `tool_class` (у топора, кирки и лука
они совпадают); `is_weapon()` уже опирался на него.

**`core/scripts/weapon_visual.gd`:** ветка `"bow"` в `match kind` → `_build_bow(root)`: рукоять-цилиндр (`#5c3d22`),
4 коротких бокса дуги (стороны ±, поворот ±18° по Z, `#7a5230`), тетива (`#d8cfb8`), всего 6 мешей, все матовые.

**`modules/player/player.gd`:** exports `bow_speed` 24.0, `bow_lifetime` 1.6, `bow_interval` 0.9; `const ARROW_SCRIPT`;
`var _bow_cd` (тикает в `_physics_process`, обнуляется в UI-режиме рядом с `_interact_cooldown`). Ветка ЛКМ:
`ItemDB.get_weapon_class(get_selected_item_id()) == &"bow"` → `_shoot_bow()`, иначе при `_attack_cooldown <= 0.0` — прежний
`_attack()`. `_shoot_bow()`: `_bow_cd > 0` или нет `inventory` → return; выбран не лук → return; `arrow` меньше 1 →
`Events.action_failed.emit("Нет стрел")` без кулдауна и без износа; иначе `_bow_cd = bow_interval`, `remove_item(&"arrow", 1)`,
`use_tool(&"bow", 1, 1)`, урон = урон лука + `get_total_stat("strength") * 0.4`, ×`1 + kill_xp_bonus`, крит ×1.8 по
`get_crit_chance()`; направление — `_camera_rig.get_view_direction()`, старт — `get_eye_position() + dir * 0.6`, без камеры
fallback −Z от игрока; снаряд кладётся в `get_tree().current_scene` (fallback — родитель игрока), `global_position`
присваивается **после** `add_child` (до этого Godot игнорировал присваивание и писал `!is_inside_tree()`); в конце
`_play_attack_anim()` и `Audio.play(&"bow_shot", -6.0, 0.08)`.

**Звук.** Ключи `bow_shot` и `arrow_hit` в коде есть, файлов в `assets/audio/sfx` нет — тишина (`Audio.play` вернёт false),
добавятся файлами без правки кода.

**Проверка.** `--headless --import` и `--quit-after 300` без ошибок (4 эпохи, 126 предметов, 9 навыков, 114 рецептов,
14 профессий, 9 существ, 10 жителей, 24 задания, 6950 объектов). Временный `_check_tmp` (удалён) 8/8: ItemDB (класс лука,
`is_tool`, `tool_class`, урон 9.0/13.0, тиры 1/2, прочность 60/110, цены 18/40/2, `stack` стрелы 50, тип `resource`);
3 рецепта целиком (`output.item`/`count`, `inputs`, `station`, `work_steps`, `difficulty`); `WeaponVisual.build` для
`crude_bow` → 6 `MeshInstance3D`; выстрел (олень 40 → 31.0, стрел 5 → 4, прочность 60 → 59, узлов стрелы в дереве нет);
нет стрел (ровно одно событие «Нет стрел», кулдаун 0, прочность цела, снаряда нет); ломающийся лук (прочность 59 → 1,
выстрел убирает слот, `Events.tool_broken(&"crude_bow")`, стрела потрачена); регресс ближнего боя (`bone_knife`:
HP 40 → 28, прочность −1, `_attack_cooldown` 0.5, стрелы не появилось); пул `Audio` на выходе свободен (без `Leaked`).
Повторный `--quit-after 300` после удаления `_check_tmp` — также чисто. В F5 не проверялось.

## 0s. Шалаш: рецепт каменного века, укрытие (тепло + сон) (26.12.2026)

**Решено с пользователем.** Шалаш — укрытие: тепло рядом (warmth растёт) и ночной сон (ПКМ, дрова не нужны).
Рецепт виден игроку в каменном веке; `player.gd`, `block.gd`, `village.gd` (`huts_enabled=false`), `house_plot`
не трогались — путь обычного `placeable` работает без правок.

**Файлы.** Новые `modules/building/shelter.gd` (`class_name Shelter extends Interactable`) и `modules/building/shelter.tscn`
(`[gd_scene format=3 uid="uid://bs3x7k2m9vq4n"]`, `StaticBody3D "Shelter"` + скрипт); `core/components/needs_component.gd`;
`data/items/items_data.gd`; `data/recipes/recipes_data.gd`.

**`Shelter`.** `@export var heat_radius: float = 4.0`, `get_heat_radius()`. `_ready()`: `display_name = "Шалаш"` (если пуст
или «Объект»), `super._ready()`, группа `shelter`, `_build_visual()`. Своего состояния нет — `get_save_data()` не
переопределяется (как у блоков, `{}`), звука нет. `can_sleep_here()` — только при `WorldClock.is_night()` (21:00–5:00).
`get_interaction_prompt()`: ночью «ПКМ — спать до утра в шалаше (%s)», днём «Шалаш. Спать в нём можно ночью».
`_on_interact(actor)`: только участник группы `player`; днём — `Events.action_failed.emit("Ещё рано спать")`;
ночью `_sleep_until_morning(actor)` (как у `campfire.gd`): `WorldClock.sleep_until_morning()`, heal до max,
голод −12, жажда −15, тепло = max, `add_xp(&"survival", 6.0)`, `Events.player_slept.emit(hours)`,
notice «Вы поспали в шалаше %d ч. Здоровье восстановлено.».

**Визуал (`_build_visual()`, кодом, без бликов — `SurfaceTextures.make_matte`).** Конёк (цилиндр r 0.07 h 2.8,
`rotation_degrees (0,0,90)`, y 2.0, `#7A4B22`); 6 наклонных жердей (x ∈ [-1.05, 0, 1.05], side ±1: низ `(x, 0, 1.15*side)`
→ верх `(x*0.85, 2.0, 0)`, r 0.055, `#8B5A2B` / `#7A4B22`); два ската «травы» (`Vector3(2.7, 0.08, 2.31)`,
`slope = atan2(2.0, 1.15)`, центр `(0, 1.025, ±0.618)`, `rotation.x = ±slope`, `#5E6B3A`); коньковая трава
`(0, 2.07, 0)` `(2.8, 0.1, 0.36)` `#6B6F3A`; подстилка `(0, 0.03, 0)` `(2.1, 0.06, 1.1)` `#8A7A3D`. Итого 11 мешей в `Visual`.
Коллизии: два `CollisionShape3D` c `BoxShape3D (2.7, 0.12, 2.31)` в `(0, 1.0, ±0.618)` с `rotation.x = ±slope`.

**Данные.** Предмет `"shelter"`: `name` «Шалаш», `type` `placeable`, `stack` 1, `price` 10, `place_scene`
`res://modules/building/shelter.tscn`, описание с подсказкой (B — поставить, ПКМ — поспать ночью). Рецепт `"shelter"`:
`name` «Шалаш», `era` `stone_age`, `group` «Постройки и станции», `output` `shelter` ×1, `inputs` `sticks 8, vine 4, herb 3`,
`station` `hand`, `requires_skills`/`requires_tool` пустые, `xp` `survival 10.0, building 3.0`, `work_steps` 5, `difficulty` 1.0;
вставлен после `campfire`, перед секцией «КАМЕННЫЙ ВЕК».

**Тепло (`needs_component.gd`).** `_is_near_lit_campfire()` переименована в `_is_near_heat_source()`; `self_pos`
вычисляется один раз; к циклу по группе `campfire` (`is_lit`, радиус `get_heat_radius()` или 6.0) добавлен цикл по группе
`shelter` (без `is_lit`, радиус `get_heat_radius()` или 4.0, переменная `shelter_radius`).

**Проверка.** `--headless --import` ERR 0; `--headless --quit-after 300` ERR 0 байт (4 эпохи, 123 предмета, 9 навыков,
111 рецептов, 14 профессий, 9 существ, 10 жителей, 24 задания). Временный `_check_tmp` (удалён) 56/56: предмет и сцена,
рецепт и крафт (без ресурсов — «Не хватает», с 8/4/3 — `can_craft`/`craft` → 1 шалаш, ресурсы списаны), группы
`interactable`/`saveable`/`shelter`, `heat_radius 4.0`, пустой `get_save_data`, 2 коллизии, 11 мешей; тепло: 2 м растёт,
4 м растёт, 4.2 м падает, `_is_near_heat_source` true внутри / false снаружи; день 10:00 — спать нельзя, промпт дневной,
ПКМ → «Ещё рано спать», время не сдвинулось; ночь 22:00 — `can_sleep_here`, промпт, `interact` → `player_slept` > 0,
07:00, health 100, тепло max, голод −12, жажда −15; не-игрок не спит; `SaveManager.save_game(9)` → шалаш в `dynamic_nodes`
с позицией (600, 600) и `data`-словарём, слот удалён; после `queue_free` шалаша источник пропал и warmth падает.
Повторный `--quit-after 300` после удаления `_check_tmp`: ERR 0 байт. В F5 не проверялось.

## 0r. Звук: автозагрузка Audio, шины, костёр с радиусом (26.12.2026)

**Файлы.** 47 `.ogg` в `assets/audio/sfx/` (+ `.import`, коммитятся вместе): удары и шаги из Kenney
Impact Sounds, UI-клики `ui_click_1..5` / `ui_open` / `ui_close` / `ui_rollover_1..3` из Kenney UI Audio,
`hit_flesh_1..2`, `door_open_1..2`, `door_close_1..4`, `craft`, `fire_ignite`, `pickup_1..2`, `coins_1..2`,
`tool_equip_1..2`, `footstep_grass_4..13` из Kenney RPG Audio. Петля костра — `sfx/campfire/campfire_loop.ogg`
(файл пользователя, лицензия не подтверждена, см. `assets/audio/SOURCES.txt`). Списки ключей и источники:
`assets/audio/README.txt`, `sfx/README.txt`, `SOURCES.txt`.

**`autoload/audio.gd` (новый, `Audio` после `SaveManager`).** Шины `SFX` и `Music` создаются в `_ready()`,
если их нет, и уходят в `Master` (ползунок громкости в ESC-меню действует на всё). Пул из 12
`AudioStreamPlayer` в шине `SFX`. `play(ключ, volume_db, pitch_variation)` ищет `res://assets/audio/sfx/<ключ>.ogg/.wav`,
затем вариации `<ключ>_1…16`, случайную из них ставит на свободный плеер; нет файла — тихо `false`.
`has_sound`, `variant_count`, `get_stream(ключ, looped)`, `resource_sound(resource_id)`, `play_click()`.
`_exit_tree()` останавливает плееры и отпускает потоки (без него Godot ругался на утечку на выходе).

**Подписки (`Events`).** `recipe_crafted` → `craft`; `building_placed` → `build`; `resource_gathered` → по ресурсу
(`wood` → `hit_wood`, камень/руда → `hit_stone`, прочее → `pickup`), играет только если собрал игрок;
`campfire_lit` → `fire_ignite`; `trade_completed` → `coins`; `tool_broken` → `tool_break`; `quest_completed` → `quest_done`.
У сигнала `resource_gathered` появился третий параметр `source: Node` — эмитят `resource_node.gd` (`actor`)
и `actor.gd::collect_resource` (`self`, лут с убийства).

**Прямые вызовы.** `player.gd::_attack` → `hit_flesh` после `take_damage`; шаги в `_physics_process` →
`_update_footsteps(delta, ui_mode, in_water)` (интервал 0.32–0.75 с по скорости, `footstep_grass_N` / `footstep_wood_N`;
поверхность — луч вниз, `PlaceableBlock` под ногами = дерево; в воде и в UI-режиме шагов нет, стоя — тоже).
`block.gd::_toggle_door` → `door_open` / `door_close`. `UiTheme._dress` вешает на каждую кнопку `_hook_click`
(метка `audio_click` в meta, повторная покраска не дублирует): `pressed` → `ui_click`, `mouse_entered` → `ui_rollover`.

**Костёр.** `campfire.gd`: `@export var sound_radius = 18.0`, `AudioStreamPlayer3D` «Sound» в `_build_visual()`
(`stream = Audio.get_stream(Audio.CAMPFIRE_KEY, true)`, `unit_size = 4`, `max_distance = sound_radius`,
`ATTENUATION_INVERSE_DISTANCE`). `_update_sound()` из `_update_visual()`: при `lit` играет, при погасании — стоп;
радиус обновляется на лету. Деревенский костёр (`village.gd::_build_campfire`, `lit = true` без сигнала) звучит
сам, потому что `_ready()` зовёт `_update_visual()`. `_exit_tree()` глушит петлю.

**Проверка.** headless ERR 0 байт (122 предмета, 110 рецептов, 24 задания, 6950 объектов);
временный `_check_tmp` (удалён) 38/38: 18 ключей найдены, вариации `ui_click` 5 / `hit_flesh` 3 / `door_close` 4 /
`footstep_grass` 13 / `footstep_wood` 3, отсутствующий ключ молчит и `get_stream` = null, шины `SFX`/`Music` есть
и идут в `Master`, `play("hit_wood")` играет, петля костра: `loop = true`, при `lit` `playing`, после погасания — нет,
`max_distance = 18`. В F5 (на слух) не проверялось.

## Звук 0r — подготовка: папки и список файлов (26.12.2026)

- Решено: звуки берём из свободных библиотек (Kenney, OpenGameArt, Freesound CC0, Pixabay, sfxr.me),
  не синтезируем в коде. Налёт/осада и их звук — отложены до слова пользователя.
- Созданы `assets/audio/README.txt` (где качать и как называть), `assets/audio/sfx/README.txt`
  (список ключей эффектов), `assets/audio/music/README.txt`, `assets/audio/SOURCES.txt` (источники).
- Имя файла = ключ звука (`.ogg` или `.wav`), код подхватит файлы по имени; кода звука пока нет.
- Следующее: пользователь кладёт файлы → `--import` → автозагрузка Audio + шины SFX/Music → раздел 0r.

## 0q. Текстуры на блоках

- `modules/building/block.gd`: в конце `_ready()` (после групп `water_source`/`trap`) —
  `SurfaceTextures.apply_auto(self, 1.4, 0.6)`, как у станций (`station_prop.gd`, `workbench.gd` и др.).
  Автоподбор: коричнево-деревянные части (hue 14–45°) → `bark`, серые (насыщенность < 0.16) → `stone`,
  цвет примитива остаётся оттенком, материалы матовые (`make_matte`).
- Не трогаются: тёмная внутренняя накладка бака (`#2A2A2A`, без текстуры; вода — отдельный
  прозрачный `Water` с `material_override`, `albedo_texture` нет), красный флажок ловушки (`#B23A2E`,
  hue вне диапазона), шипы ловушки (у меша нет материала).
- Призрак размещения в `player.gd` — отдельный `MeshInstance3D` с `material_override`, его не касается.
- Проверка: headless (ERR 0 байт, вывод прежний: 122 предмета, 110 рецептов, 24 задания, 6950 объектов);
  временный `_check_tmp` (удалён): wall 11/11 мешей с текстурой, fence 7/7, door 8/8, stairs 11/11,
  trough 6/7 (вода без текстуры), trap 1/11 (только основание из `bark`).
- В игре (F5) не проверялось.

## 0p. Ур учит огонь + редкие путники

**`modules/npc/npc.gd`:** `CAMPFIRE_SCENE`, `CAMPFIRE_BUILD_DELAY = 2.0`, `CAMPFIRE_BUILT_FUEL_FACTOR = 0.75`;
поля `_make_campfire_timer = -1.0`, `taught_fire`; методы `is_making_campfire()`, `knows_fire()`
(учили, либо уже в племени и живёт в деревне), `order_make_campfire()` (ставит флаг, таймер 2 с, закрывает диалог),
`_build_taught_campfire()` — из `_physics_process`: ставит `campfire.tscn` в 1.8 м от жителя в сторону от дома,
`origin_dynamic` + `origin_scene_path`, `fuel = max_fuel * 0.75`, `lit = true`, `_update_visual()`,
`Events.campfire_lit.emit(fire)`. В сейве НПС: `taught_fire`, `fears_fire`, `wanderer`, `resident`; при загрузке
восстанавливаются фракция, занятие и группы (`npc_<фракция>`, `wanderer`, `village_resident`).

**`modules/ui/dialog_panel.gd`** — блок «Огонь и путники» (`_special_title`, `_special_box`, `_special_hint`, `_refresh_special()`):
- Ур на этапе `FRIEND` и без огня → кнопка «Научить добывать огонь (4 палочек + 2 древесины)»; выключена без ресурсов;
  по нажатию списывает `FIRE_STICKS`/`FIRE_WOOD` (4 палочки, 2 древесины), зовёт `order_make_campfire()`,
  `Events.fire_taught.emit(npc)`, закрывает окно;
- путник (`wanderer`) → «Принять в племя» (`npc.join_tribe()`) и «Отпустить» (`queue_free()`).

**События и задания:** `events.gd` — `signal fire_taught(npc: Node)`; `quests_data.gd` — у `q16_first_fire`
два условия `teach_fire` и `colony_fire`; `quest_manager.gd` — подписка на `fire_taught`, тип `teach_fire`
в `_normalize`/`_default_objective_text`, `_on_fire_taught` → `_advance_matching("teach_fire", "", "")`.
Подсказка `colony_manager.gd` (`Stage.FRIEND`) обновлена под обучение огню.

**`npc.join_tribe()`:** снимает `npc_<старая>` и `wanderer`, `faction = "tribe"`, `job = "gatherer"`,
`fears_fire = false`, отношение не ниже 20, группы `npc_tribe`/`npc`/`village_resident`, дом в 3.5 м от костра.
Пока путник в группе `wanderer` — `_pick_activity()` ничего не начинает, в `IDLE` стоит у огня и смотрит на него.

**`village.gd`:** `wanderer_every_days = 2`, `wanderer_chance = 0.6`, `wanderer_names`;
`_process_wanderer()` (только при горящем костре, не ночью, раз в N дней, с шансом, не больше одного),
`_has_wanderer()`, `spawn_wanderer()` (`caveman_wary`, `strangers`, `fears_fire`, `job = idle`, имя без повторов,
8.6 м от центра, группа `wanderer`, `origin_dynamic` + `origin_scene_path`, уведомление), `_pick_wanderer_name()`;
счётчики `wanderer_day`/`wanderer_index` в сейве деревни.

**Проверка:** headless чист; `_check_tmp` 74/74 (кнопка обучения, списание ресурсов, костёр `TaughtCampfire`
0.75 топлива, сигнал `campfire_lit`, колония и q16, сейв НПС, путник, «Принять в племя», «Отпустить», второй путник).
В игре (F5) не проверялось.

## 0o. Группы рецептов

- Поле `"group"` у всех 111 блоков (110 видимых). 22 группы: общие — «Материалы», «Сушка припасов»,
  «Инструменты», «Оружие», «Быт и огонь», «Постройки и станции», «Ловушки»;
  кулинария — «Основные блюда», «Мука и выпечка»; кожевничество — «Материалы», «Одежда и броня», «Сумки»,
  «Костяная броня»; портняжное — «Материалы», «Одежда»; плотницкое — «Материалы», «Постройки», «Снаряжение»;
  инженерное — «Освещение», «Постройки и механизмы», «Ловушки»; кузнечное — «Материалы», «Оружие и инструменты»,
  «Броня и щиты», «Постройки», «Ловушки»; алхимия — «Травы и краски», «Снадобья»;
  ювелирное — «Материалы», «Украшения».
- `autoload/recipe_db.gd`: чтение `r["group"]`; `get_group(recipe_id)`; `get_grouped(recipes)` →
  `[{"group": ..., "recipes": [...]}]`, порядок групп по первому рецепту, без группы → «Прочее», пустой список → `[]`.
- Подзаголовки: `_build_group_header` (Label 18/17, цвет `0.45, 0.30, 0.12`) в `crafting_menu.gd::_refresh`
  и `inventory_panel.gd::_refresh_craft`; `skills_panel.gd::_build_learned_card` — внутри ранга подзаголовок
  с отступом (13, цвет `0.42, 0.34, 0.26`).
- Тест 15/15.

## 0n. Мирный режим PEACEFUL_TESTING

- Новый автозагрузчик `autoload/game_rules.gd` (в `project.godot` сразу после `Events`):
  `const PEACEFUL_TESTING: bool = true`, `is_peaceful()`, `is_quest_blocked(id)`,
  список `PEACEFUL_BLOCKED_QUESTS`: `q10_raid`, `q13_night_hunt`, `q14_mammoth`, `q24_siege`.
- `npc.gd`: `is_hostile_now()` → false, `_find_raid_victim()` → null, `_nearest_raid_enemy()` → null,
  `_pick_hut_to_burn()` → null. `creature.gd`: `_is_hostile_now()` → false.
- `raid_manager.gd`: `_check_schedule()` и `_check_siege_schedule()` выходят сразу (ручные
  `start_raid()`/`start_siege()` работают). Лог: `RaidManager: мирный режим — налёты и осады по расписанию выключены`.
- `quest_manager.gd`: `_is_peaceful_blocked(id)` — нельзя взять, сдать, прогресс не растёт;
  `get_lock_reason` → «Недоступно в мирном режиме».
- Тест 34/34.

## 0m. Домики временно убраны

- `village.gd`: `@export var huts_enabled: bool = false`; при false `_build_huts`/`_add_hut` ничего не создают,
  `_apply_growth_plan` без хижин (станции и жители роста остались), `get_total_beds() = 0`,
  `can_accept_settler()` и `can_build_house_at()` → false, `ignite_hut`/`build_house_at` → false,
  `_restore_settlers` не возвращает поселенцев; старые сейвы с `huts` грузятся, но хижины не достраиваются.
- `house_plot`: `"hidden": true`; `recipe_db.gd::_load_recipes` пропускает скрытые (не в `get_all`, окнах, крафте) → 110 рецептов.
- `player.gd`: `_huts_available()`, `_place_house_project` пишет «Дома пока недоступны», призрак не зелёный.
- `hud.gd`: строка деревни без «жилищ/мест».
- Тест 13/13.

## 0l. Мастерская рано, все 8 ремёсел сразу

- Рецепт `workshop`: `era "tribal"`, `profession "carpentry"`, `prof_skill 40`, входы `plank 6 / wood 4 / rope 3`,
  станция `workbench`, `requires_skills {"building": 2}`, `xp {"building": 22.0}`, `work_steps 7`, `difficulty 1.2`.
- `profession_db.gd`: `MAX_ACTIVE` убран, `_learn_all_crafts()` в `_ready`, в `load_save_data` (старые сейвы)
  и в `reset()`; `get_free_slots()` → 0; `get_learn_reason` для ремесла — «Уже изучено».
  Лог: `ProfessionDB: загружено профессий: 14 (все ремёсла изучены с начала игры)`.
- `recipe_db.get_station_tabs`: `locked` всегда false, без пометки «(не изучено)».
- `dialog_panel.gd`: блок «Профессии» выключен (`TRAINING_ENABLED = false`); «Передать знание» остался.
- `skills_panel.gd`: «Все ремёсла изучены (8 из 8)». Тест 12/12.

## 0k. ESC-меню, новый мир, чистый HUD

- `player.gd::_fill_viewmodel` больше не рисует кубик-кулак — только оружие.
- `hud.gd`/`hud.tscn`: убраны `CounterLabel`, строка подсказок управления, «Эпоха: …» и прогресс эпохи,
  связь с `inventory_changed`. Осталось: строка деревни/колонии/времени (справа, `offset_top = 14`),
  подсказка задания (слева, `offset_top = 60`), тревога осады, панель нужд, подсказка взаимодействия, сообщения.
- `modules/ui/pause_menu.gd/.tscn` (`class_name PauseMenu`, узел в `main.tscn`, `CanvasLayer` layer 30,
  группа `pause_menu`): открывается по `ui_cancel`, если камера не в UI, нет открытых окон
  (`crafting_menu`, `skills_panel`, `quest_panel`, `dialog_panel`, `trade_panel`, `storage_panel`)
  и игрок не ставит постройку (`player._placing`); `rig.hold_ui(self)` / `release_ui`.
  Остальные окна учитывают группу `pause_menu`; инвентарь дополнительно проверяет `rig.is_ui_mode()`.
- Настройки (живые, `user://settings.cfg`, применяются в `call_deferred("_apply_to_rig")`):
  чувствительность (`CameraRig.mouse_sensitivity`, 0.0006…0.006, шаг 0.0002, «×1.0» от 0.0022),
  FOV 55…100, громкость (шина Master, 0 — mute, иначе `linear_to_db(volume/100)`), инверсия Y.
- Кнопки: «Продолжить», «Сохранить» (`SaveManager.save_game(1)`), «Выйти из мира»
  (сброс автозагрузок → `reload_current_scene()`; слот 1 не трогается), «Выйти из игры».
- `reset_for_new_world()`: `world_clock.gd` (день 1, `start_hour`, `_sun/_env/_sky_mat = null`, `_binding = false`,
  `_apply_lighting` сам перепривязывается через `_bind_scene`), `raid_manager.gd` (снимает налётчиков, счётчики,
  `_next_raid_day`/`_next_siege_day`), `quest_manager.gd` (очистка `_active/_completed/_progress`),
  `colony_manager.gd` (убирает `_dormant_npcs`, `_stage = ALONE`, запоминает `_old_scene`;
  `_begin_new_game` ждёт сцену с `World`, отличную от `_old_scene`), `ProfessionDB.reset()`, `EpochManager.reset()`.
  `Events.game_loaded` при новом мире не эмитится.
- Тест 32/32. F5 не проверялось.

## 0j. Модель грубого топора игроку

- `assets/models/stone_axe/source/axe_low.fbx` (11 мешей: `flint_low`, `wood_low`, `rope1_low`…`rope9_low`),
  текстуры `assets/models/stone_axe/textures/axe_low_Material.001_*.png` (4096; используются только BaseColor и Normal,
  в `.import`: `mipmaps/generate=true`, `compress/high_quality=true`, `process/size_limit=1024`, `compress/normal_map=1`).
- Ориентация: рукоять по Y, голова сверху, лезвие в −Z → в игре поворот на 180° вокруг Y, масштаб 0.27,
  хват на `0.81 × 0.27` ниже центра.
- `core/scripts/weapon_visual.gd`: `CRUDE_AXE_MODEL_PATH`, `CRUDE_AXE_ALBEDO_PATH`, `CRUDE_AXE_NORMAL_PATH`,
  `CRUDE_AXE_MODEL_SCALE = 0.27`, `CRUDE_AXE_HOLD_Y = 0.81`; `build(item_id, parent, scale_factor = 1.0, for_player = false)`
  → `_build_crude_axe_model()` (один `StandardMaterial3D` на все меши, `make_matte`); нет файла → примитив.
- `player.gd::_fill_viewmodel` → `WeaponVisual.build(item_id, _viewmodel, 0.9, true)`; `npc.gd::_equip_weapon` — без флага.
- AABB в руке: y −0.08…0.52, z −0.12…0.20. Предупреждения импорта FBX о встроенной текстуре не критичны.

## 0i. Осада деревни и дома по проекту

> Сейчас выключено переключателями (см. таблицу выше): дома и хижины — `huts_enabled = false` и скрытый `house_plot` (0m),
> осада по расписанию — `PEACEFUL_TESTING = true` (0n). Код остался, раздел описывает этап 0i.

- `raid_manager.gd`: `siege_interval_days = 5`, `first_siege_day = 4`, `siege_hour = 14`, `siege_timeout = 300`,
  `siege_extra_burners = 2`; запускается только при `ColonyManager.is_colony_founded()`.
  API: `start_siege(force_waves)`, `is_siege_active()`, `get_siege_index()`, `get_next_siege_day()`, `stop_raid()`.
  Волна `5 + эпоха` налётчиков (3…12), из них 3+ поджигателей (`raid_burner = true`, «Дикарь-налётчик-поджигатель»),
  с бронзы/племени в волне есть громила.
- `npc.gd`: `_raid_think`/`_act_wander` — пока не поджёг (`_burn_done`), идёт к ближайшей целой хижине
  (`_pick_hut_to_burn`), стоит 2 с (`_burn_timer`), зовёт `village.ignite_hut(hut)`.
- `modules/village/hut_fire.gd`: `Interactable`, группа `hut_fire`, слой коллизии 2, в сейв НЕ пишется;
  горит `village.hut_burn_time = 45` с; подсказка «ПКМ — тушить пожар: осталось N%»;
  игрок `douse(0.34)` (3 нажатия), житель `douse(0.05 * dt)`; пламя жжёт 5/с жителей, 3/с игрока.
- `npc.gd`: `State.FIREFIGHT` (в конце enum), `_find_burning_fire()`, `_start_firefight()`, `_act_firefight()`;
  в `_think`/`_pick_activity` пожар проверяется раньше сна и еды (кроме стражей и бойцов). В диалоге — «тушит пожар».
- Сгорела (`burn_left <= 0`) → деревня убирает хижину (`get_burned_total()`, `get_rebuilt_total()`),
  очередь `_burned`, `village.rebuild_delay = 40` с → `_add_hut` на том же месте + сообщение.
- `village.gd` в группе `saveable`: `huts`, `burned`, `houses_built`, `settlers`, счётчики → `World/Village` в `static_nodes`.
  `_on_game_loaded` → `_ensure_grown_content()` + `_restore_settlers()`; `_grow_to` и загрузка идут через `_apply_growth_plan(e)`.
- `house_plot`: `type: "placeable"` (без сцены). `player.gd::_try_place` → `_place_house_project()` →
  `village.build_house_at(pos)`; `can_build_house_at`: 3…26 м от костра, ≥ 5.5 м от хижин, 3.5 м от станций,
  4 м от склада; призрак зелёный только где можно. Дом = +2 спальных места (`get_houses_built()`), `Events.house_built`.
- Поселенец: `_process_house_and_rebuild` → `can_accept_settler()` → `_try_settler_join()`:
  вид из `settler_kinds` (сборщик/охотник/работник), имя из `settler_names` (Ветер, Огонёк, Скала, Тень, Ласка,
  Корень, Уголёк, Быстрый, Сова, Бобр; без повторов), возраст/характеристики/профессии — как у всех.
  Жители не относят `house_plot` и постройки на склад (`_deposit_all`).
- `hud.gd`: `_build_siege_panel`/`_update_siege_ui` — красная строка по центру сверху
  «ОСАДА! Горит хижин: N — туши пожар (ПКМ по огню)!» (или «…бей их!»); в строке деревни «· ПОДЖОГ: N».
- `q24_siege` «Осада» (Гром, после `q10_raid`): условия `firefight` (`Events.hut_extinguished(hut, by_player=true)`)
  и `siege_defend` (`Events.siege_ended(..., repelled=true)` + игрок рядом с деревней).
  Награда: 60 монет, 4 доски, бой +30, строительство +20, отношение +20. Заданий 24.
  Отладка: `QuestManager.debug_mark_completed(id)`.
- Новые события: `siege_started`, `hut_caught_fire`, `hut_extinguished`, `hut_burned`, `siege_ended`, `house_built`.
  В сейв налётов добавлены `siege_index`, `next_siege_day`.
- Тест 109 проверок.

## 0h. Возраст, имя, характер жителей; профессии — только от игрока

- Имя = `display_name` в `npc.gd` (стартовые в `main.tscn`: Ур, Крак, Мастер, Тарг, Седой, Гром, Хмурый, Зубр;
  из роста деревни: Кулак, Рыжий, Щит, Кремень, Кузнец; налётчики — «Дикарь-налётчик»/«Дикарь-громила»).
- `data/npcs/npcs_data.gd`: у всех 10 видов `age`, `strength`, `dexterity`, `wit`.
  `npc.gd`: `@export age/strength/dexterity/wit`, `_roll_traits()` при появлении (возраст ±2, 16..80;
  характеристики ±1, 1..10); в сейве `age/strength/dexterity/wit/professions`.
- Эффекты: сила → урон `×(0.85 + 0.03 × сила)` и ноша `≥ 4 + сила`; сноровка → `get_work_speed_mult() = 0.9 + 0.05 × сноровка`;
  смекалка → `get_learning_mult() = 0.9 + 0.06 × смекалка`.
  В диалоге: `get_bio_text()`, `get_age_text()`, `get_traits_text()`, `get_professions_text()`.
- `known_professions: Dictionary` (id → 1..300); новый житель пуст, сам не учится.
  `teach_profession(prof_id, skill)` — только основные ремёсла (`ProfessionDB.is_main_profession`),
  повторно нельзя, отношение +5. В диалоге жителя племени — блок «Передать знание» по `ProfessionDB.get_learned_ids()`.
- Житель с профессией идёт к станку: `_has_station_profession()`, `_pick_activity()`, `_validate_work()`,
  `_act_work()`, навык растёт `add_profession_skill(prof_id, 0.5)`.
  `_find_station_recipe(station_id)`: 1) рецепт его профессии с материалами, самый сложный из растущих
  (разрыв навыка ≤ 25), иначе просто самый сложный; 2) общий рецепт каменного века без требований (уголь в очаге);
  3) любой подходящий с материалами. Чужие рецепты закрыты (`can_make_recipe`) → житель отдыхает у костра.
- Тест 38/38.

## 0g. Наполнение построек — хижины, склад, станки

- Хижины-спальни: `hut_beds = 2`, `get_total_beds()`, `get_free_beds()`, `get_occupied_beds()`, `get_sleepers(hut)`,
  `assign_bed_for(npc)`, `release_bed(npc)`, `get_sleep_spot(npc)`, `get_beds_text()`; место считается по спящим;
  точка сна у входа (двое — по разные стороны), вход смотрит на костёр.
- `npc.gd`: `State.SLEEP` (в конце enum), `_start_night_rest()`, `_refresh_sleep_spot()`, `_act_sleep()`,
  `is_sleeping_here()`, `_should_rest_at_night()` (страж не спит). Не хватило мест — ночуют у костра (`REST`).
  В диалоге — «спит в хижине».
- Станок из материалов: `_produce_station_item` берёт ингредиенты из сумки, остаток со склада
  (`_can_pay_inputs`, `_take_input`); нет материалов — идёт отдыхать. `_find_station_recipe` учитывает
  эпоху, отсутствие инструмента и наличие материалов (сумка + склад); `_find_station_target` пропускает постройки без станка.
- `_deposit_all`: сырьё и еда на склад, готовые оружие/экипировка/инструменты остаются у жителя.
- HUD: «… · жителей племени: N · жилищ: N (мест: N) · на складе: N · время». Тест 40/40.

## 0f. Навык «Ремесло» убран, остались профессии

- `data/skills/skills_data.gd` — 9 навыков (собирательство, лесозаготовка, горное дело, охота, бой, строительство,
  выживание, исследование, торговля). 64 рецепта и 2 задания очищены от `crafting`.
- Опыт за крафт: общие рецепты, еда, шкуры, одежда → `survival`; постройки/станции → `building`;
  кузнечное → `mining`; ювелирное → `research`. `craft_xp_bonus` даёт «Выживание» (+3 % за уровень).
- Качество мини-игры крафта и станции зависит от «Выживания». Эпохи: Племя — выживание 2, собирательство 1;
  Бронза — выживание 4, горное 2, строительство 2; Железо — выживание 6, горное 4, исследование 2, строительство 4.
  `q7_iron` и `q9_civilization` требуют выживание.
- В окне навыков ветка «Ремесло» → «Строительство» (`building`), вкладка «Ремёсла» → «Профессии».
  Старый сейв с `crafting` грузится (лишний навык пропускается в `SkillComponent.load_save_data`). Тест 29/29.

## 0e. Плавные механики + подробный каменный век

- Плавность: `actor.gd` (ускорение 26, торможение 20, coyote/jump buffer, плавное плавание, `_fall_speed`/`_land_dip`),
  `player.gd` (сглаживание ввода, разгон бега, переменная высота прыжка), `camera_rig.gd` (сглаживание мыши,
  покачивание шага, приседание при приземлении, FOV на бегу), `crafting_menu.gd` (плавная мини-игра),
  `npc.gd`/`creature.gd` (вызов `update_movement_feel`).
- Новое: предметы `flint`, `flint_knapped`, `fat`, `dried_hide`, `dried_meat`, `dried_berries`, `dried_herb_early`,
  `herbal_tea`, `drying_rack`, `stone_lamp`, `leather_scraper`, `flint_axe`, `flint_pickaxe`, `flint_hatchet`,
  `stone_tip_spear`, `bone_knife`, `bone_club`, `hide_vest`; звери `fox`, `goose`;
  постройки `modules/building/drying_rack.*` (ПКМ — сушка шкуры/мяса/ягод/травы, только днём) и
  `stone_lamp.*` (ПКМ — зажечь с жиром, горит 900 с); кремень на карте (110) и в стартовом наборе (3);
  подсказки при первой добыче ресурса; задания `q18_flint`, `q19_tools`, `q20_hunter`, `q21_lamp`, `q22_tea`, `q23_vest`.
- Доводка: сушилка — полноценная станция; выдёлка кожи через `dried_hide`, скребок нужен для сушки шкур,
  копьё требует кремнёвую пластину, отвар — сушёную траву; стена доступна в каменном веке (эпоха `tribal` снята);
  волки/кабан/медведь из сцены спят в каменном веке (`RaidManager._sync_scene_creatures`); первый налёт — день 3;
  подсказки HUD для ALONE/FRIEND/COLONY. Тесты 65 + 48 проверок.

## 0. Крафт профессий отдельно от обычных (как в WoW 3.3.5)

**Главное правило:** обычные крафты и крафты профессий в одном списке не лежат.

- Вкладки: `RecipeDB.get_station_tabs(station_id, learned_ids)` → `[{"id": "", "title": "Обычные", "locked": false}, …]`;
  для рук — `get_hand_tabs(learned_ids)` (= `get_station_tabs("hand", …)`). На станции — только ремёсла, у которых
  там есть рецепты; невыученное — «… (не изучено)». В «Обычных» — только рецепты без `profession`.
- `get_at_station(station_id, profession_id)` (профессия `""` — обычные; сортировка по `prof_skill`), `get_by_profession(id)`.
- При открытии станции выбирается вкладка изученного ремёсла, иначе «Обычные», иначе первая;
  забыли профессию при открытом меню → переключение на доступную (`_is_group_available`).
- «Обычные» в руках — 25 рецептов: верёвка, инструменты, костёр, сундук, пилорама, верстак, печь,
  станции ремёсел (кожевенная рама, походный очаг, стол травника, ткацкий станок, ювелирный верстак,
  наковальня, плавильня), оружие каменного века, рюкзак, стена, ловушка, палочки из доски.
- Данные: `hide_armor` → станция `tanning_rack`, `well` → `workshop`; рецепты `charcoal` и `cooked_meat`
  перенесены с `campfire` на `kitchen` (костёр меню станции не открывает); `backpack`, `wall`, `trap` — обычные.
  Добавлены станции: `tanning_rack` (дерево 4, шкура 2, верёвка 2), `kitchen` (камень 5, дерево 2, верёвка 1),
  `alchemy_table` (дерево 3, малый камень 4, трава 2), `loom` (доска 3, верёвка 3, палочки 4),
  `jewel_bench` (доска 3, малый камень 4, верёвка 1), `anvil` (слиток 2, малый камень 4, верёвка 1, бронза),
  `smelter` (камень 10, малый камень 6, верёвка 2, бронза).
- `STATION_ALIASES = {"smelter": "furnace"}`, `normalize_station()` применяется в `get_at_station`,
  `get_station_tabs`, `get_block_reason`.
- Планировка: кожевничество — кожевенная рама (костяная броня и шлем — верстак); кулинария — походный очаг;
  портняжное — ткацкий станок; плотницкое — пилорама/верстак/мастерская; кузнечное — печь (слитки, инструменты,
  меч, копьё), наковальня (гвозди, пластины, броня, молот), верстак/мастерская (двери, капкан, доспех, щит);
  инженерное — руки (ловушка), верстак (факел, маяк, бак), мастерская (силок, колодец, водяное колесо);
  алхимия — стол травника; ювелирное — ювелирный верстак.
- Цвета: `get_prof_color_key(id, skills)` → `orange` (растёт всегда), `yellow` (разрыв 1–25, ×0.75),
  `green` (26–50, ×0.5), `gray` (51+, навык не растёт), `""` — без профессии/не изучено;
  `get_prof_color(id, skills)` — тёмные оттенки под кремовый UI; `get_prof_gain`: серый → 0.
  В строке рецепта профессии — цветной заголовок и «· навык N», без «изучено/не изучено».
- `get_profession_bands(id, station_id="")` → `[{"rank": {"name": "Ученик", "min": 1, "max": 75}, "recipes": [...]}, …]`
  (только непустые).
- `skills_panel.gd`: вкладка «Профессии» — в карточке рецепты по рангам (номер, название, результат, станция),
  окрашены цветом WoW; обновление по `profession_learned/forgotten/skill_changed`.
- Правки прошлого этапа: `skills_panel.gd` — `var rank` → `var band_rank`; `crafting_menu.gd` — `_tab_bar`,
  `_active_group`, `_group_buttons`, `_rebuild_tabs`, `_refresh_tabs`, `_on_group_pressed`, `_default_group`,
  `_is_group_available`, подписка на `ProfessionDB.changed`; `inventory_panel.gd` — `_craft_tabs_bar`,
  `_craft_tab_entries`, `_craft_group`, `_rebuild_craft_tabs`, `_on_craft_tab_pressed`.
- Правило данных: рецепт с `profession` ставить на станцию ремесла, не «hand» (исключение — обычные рецепты вроде `trap`).
- Тест 93/93. Замечено и не тронуто: `hide_armor`/`skin_armor` называются «Шкура на плечи»; охотничьи
  и кузнечные рецепты в мастерской и верстаке сосуществуют по профессиям.

## 0a. Профессии (как в WoW), экипировка, колония с нуля

**Колония — новое начало игры (`ColonyManager`):** игрок ОДИН в лесу; деревня `World/Village` скрыта и выключена,
8 жителей «дремлют» в автозагрузке (невидимы, вне дерева, без групп). В 34–52 м в чаще появляется **Ур**
(`ColonyFriend`, группа `colony_friend`, `npc_id = &"caveman"`, отношение 30, боится огня).

Этапы `ColonyManager.Stage`: `ALONE` «Один в лесу» → `FRIEND` «Дружба» (отношение 40; тогда же `colony_founded`) →
`COLONY` «Первый огонь» (костёр в 11 м от Ура; деревня переезжает на место костра, деревья в 17 м убираются,
жители возвращаются, Ур — житель деревни) → `VILLAGE` «Поселение» (после `village_grew`).
HUD: пока колония не основана — «Один в лесу · …», потом «Колония · жителей племени …».
Сигналы: `colony_founded(founder_name)`, `colony_stage_changed(stage, title)`, `colony_campfire_lit()`,
`campfire_lit(campfire)`. Задания `q15_first_friend`, `q16_first_fire`, `q17_colony`.
Сейв: `professions` и `colony`; старые сейвы без `colony` восстанавливают классический мир.

**Профессии:** `data/professions/professions_data.gd` — 14: добывающие (`gathering`, `woodcutting`, `mining`,
`hunting`, `survival`, `taming` — слот не занимают, навык из `SkillComponent`) и 8 основных ремёсел.
`profession_db.gd`: `learn/get_learn_reason/forget/add_skill/get_skill/get_rank_name`,
`professions_for_trainer(npc_id, display_name)`, сейв `get_save_data/load_save_data`; навык 1…300,
ранги Ученик 1–75, Подмастерье 76–150, Умелец 151–225, Мастер 226–300; старые методы-заглушки сохранены.
Рецепты: поля `profession`, `prof_skill`, `prof_xp`; `get_block_reason` → «Нужна профессия: … (найдите мастера)»
/ «Нужен навык: … N (есть M)». Мастера: Ур — кулинария; Крак — кожевничество; Седой — портняжное/инженерное/алхимия;
Мастер — кузнечное/плотницкое; Тарг — ювелирное.

**Экипировка и «Герой»:** в `items_data.gd` поля `equip_slot`, `slot_name`, `tier`, `quality`, `stats`;
`item_db.gd`: `is_equipment`, `get_equip_slot`, `get_slot_name`, `get_stats`, `get_quality`, `stat_display_name`,
`format_stat`, `get_stats_text`. `player.gd`: `EQUIP_SLOTS`/`SLOT_TITLES` (голова, плечи, спина, грудь, кисти, ноги,
ступни, шея, 2 кольца, амулет, левая рука), `equipment`, `equip_item` (кольца сами в `finger1`/`finger2`),
`unequip_slot`, `get_equipped_in`, `get_hero_rows`, `get_total_stat`, `get_stat_lines`, `get_total_armor`,
`get_flat_armor_percent`, `get_armor_reduction` (доля + очки × 0.6 %, предел 60 %), `get_crit_chance`
(ловкость 0.3 % + `crit`), `refresh_stats` (выносливость +2 к макс. HP за очко), сила +0.4 к урону, крит ×1.8.
`inventory_panel.gd` — вкладки «Инвентарь», «Герой» (12 ячеек, клик — снять), «Крафт».
Постройки: `modules/building/mechanism.gd` (`Mechanism`: колодец, водяное колесо — ускоряет станции в 12 м,
наковальня, мастерская, врата, факел), `station_prop.gd` (`StationProp`: станции, курятник, силок).
Тест 81/81.

## 0b. Модель, анимация, интерфейс, баланс, броня

- **Кавмен:** `assets/models/caveman/Caveman.fbx` + `CavemanTexture_01.png` (Sketchfab «Mad Caveman»),
  `HumanoidVisual.build_caveman()` (нет файла → старый человечек).
- **Анимация без костей:** `core/shaders/caveman_anim.gdshader` + `core/scripts/caveman_model.gd` на узле «Model»:
  ноги шагают в противофазе, руки качаются, голова осматривается/смотрит вперёд; `play_attack()` — замах дубиной
  (левая рука), `play_flash()` — красная вспышка через шейдер; вызываются из `Actor.play_attack_anim()`/`flash_damage()`.
- **Баланс боя:** толчок 2.2 (игрок/жители), 2.0 (атака жителя), 2.5 (зверь), 2.0 (урон зверя игроку).
  Мирные звери пугаются с 0.3×sight, бегут скоростью 0.95, испуг 2 с. Обиженный житель бежит 1.2 с со скоростью 0.85.
  Дикари замечают с 7.5 м; звери — `aggro_radius = 8`, бросают погоню дальше 1.8×радиуса.
- **UI — Cozy Pixel UI (Cream, x2):** Munchkin Gaming (itch.io), 17 текстур в `assets/ui/cozy/*.png`.
  `modules/ui/ui_theme.gd` (`class_name UiTheme`): кнопки Normal/Hover/Pressed/Disabled, `AccentButton`, кремовые
  `Panel`/`Panel_Inset`, `Slot`/`Slot_Selected`, `Bar_Health_0/4`, `Tooltip`, прокрутка; nine-patch край 16 px,
  текст `#3B2A1E`. Вызовы: `UiTheme.apply_window(_root[, вкладки, активная])` в `_build_ui`,
  `UiTheme.refresh(_root)` в конце `_refresh()`/`_rebuild()`, `UiTheme.refresh_tabs(...)` при смене вкладки,
  `hotbar.gd` — `slot_style()`/`slot_selected_style()`; `hud.gd` — `Bar_Health_0` + цветной fill,
  подложка `Panel_Inset`. `UiTheme._fix_label_colors` затемняет оставшиеся светлые подписи.
  Есть ещё наборы `Mint` и `Night` — переключение = заменить файлы и цвета в `ui_theme.gd`.
- **Броня:** `hide_armor` −10 %, `bone_armor` −20 %, `iron_armor` −32 %; `player.gd`: `equipped_armor`,
  `get_armor_reduction()`, `take_hit(amount)` (урон уменьшается на процент брони), клик по броне в инвентаре —
  надеть/снять; `_do_attack`/`_attack` зовут `take_hit`; в слоте «НАДЕТА» / «надеть (−N%)», в шапке «Броня: −N%».
- Тесты: анимация (6 жителей, `play_attack`, `walk_amount=1`, `flash=0.55`), UI (31 акцентная кнопка, хотбар 9),
  броня (урон 20 → 18; железо → 0.32).

## 0c. Континент, день и ночь, налёты, рост деревни, звери по эпохам

- **Мир:** `WorldSpawner`: `island_radius = 385`, `inner_clear_radius = 6`; леса `forest_count = 50`,
  `trees_per_forest = 12`, `forest_radius = 20`, `forest_tree_spacing = 2.3`, плюс `tree_count = 450` одиночных;
  камни 240, палочки 200, малые камни 200, лианы 170, руда 60, трава 150 — **6837 объектов**, ~1.1–1.3 с (сетка `_Grid`).
  Масштаб только равномерный `(s, s, s)` — Jolt не принимает сплюснутые тела.
  `main.tscn`: земля 390/389, пляж 405/404, море 900 (сегменты 128/128/96).
  `camera_rig.gd`: `far = 1400`, прицел 600 м, тень солнца 420 м, туман `0.0008` / 260 / 850.
  `water_volume.gd`: радиус 900, глубина 16. `ground_surface.gd`: тайлы 107 / 102 / 117.
- **День и ночь (`WorldClock`):** `day_length_seconds = 1200`, старт 08:00, день 1; `time_of_day` 0…1
  (0.25 — 6:00, 0.5 — полдень, 0.75 — 18:00), ночь 21:00–5:00; сам крутит солнце, небо `ProceduralSkyMaterial`,
  туман и ambient. API: `is_night()`, `is_day()`, `is_dawn_or_dusk()`, `get_hour()`, `get_time_text()`,
  `get_full_text()` («День 3 · 21:40 · ночь»), `get_day()`, `set_hour(h)`, `sleep_until_morning()`.
  События: `night_began`, `day_began`, `day_started`, `day_ended`, `player_slept(hours)`.
  HUD: «· День 1 · 08:30 · день». **Сон у костра:** ночью при топливе ≥ 25 % ПКМ — до 07:00, здоровье/силы
  восстанавливаются, сытость −12, жажда −15, +6 выживания; днём нельзя. Сейв: `"world_clock"` (`day`, `time_of_day`).
- **Налёты (`RaidManager`):** `raid_interval_days = 2`, первый в день 2 в 22:00; волны 1 (камень) → 2 (племя/бронза)
  → 3 (железо); размер 3 + эпоха + волна (макс. 9); со 2-й волны громила. Налётчики `raider`/`raider_brute`,
  группа `raid_raider`, выходят в 36 м; бьют игрока и жителей племени (`_find_raid_victim`).
  Жители дают сдачи; воины (`job == "guard"`) ищут налётчика до 45 м (`_nearest_raid_enemy`).
  Награда: +5 монет за налётчика, за отбитый налёт 10 + 3×убитых. Конец: все волны уничтожены или 240 с.
  События `raid_started(index, size)`, `raid_wave_started(wave, size)`, `raid_ended(index, repelled, killed, lost)`.
  Отладка: `start_raid(force_waves)`, `stop_raid()`, `is_raid_active()`, `get_raiders_alive()`, `get_raid_summary()`.
  Сейв: `"raids"` (`raid_index`, `next_raid_day`); активный налёт при загрузке сбрасывается.
- **Рост деревни:** `grow_with_epochs = true`, догоняет эпоху в `_on_game_loaded`. Племя (1): +2 жилища, печь,
  «Кулак» (работник) и «Рыжий». Бронза (2): +1 жилище, верстак, «Щит» (страж). Железо (3): +2 жилища, вторая печь,
  «Кремень» (шаман) и «Кузнец» (работник). Радиус `15 + эпоха × 1.5`. Новые жители в группе `village_resident`,
  дублей нет (проверка по имени). `Events.village_grew(epoch_id, summary)`. Сейв: `grown_epoch`.
- **Звери по эпохам:** `RaidManager.apply_epoch_animals()` пересоздаёт группу `epoch_animal` по `animals` из
  `epochs_data.gd`: камень — мамонт, олень, кролик; племя — олень, кролик, кабан, волк; бронза — волк, злой кабан,
  пещерный медведь; железо — волк, пещерный медведь. Количество `10 + эпоха × 4`, до 330 м, точки из зерна эпохи.
- **Ночь:** жители племени (кроме `guard`) отдыхают у костра (`State.REST`); налётчики и воины бодрствуют.
- **Новые задания (9 → 14):** `q10_raid` (отбить налёт + 3 налётчика), `q11_night_fire`, `q12_sleep`,
  `q13_night_hunt`, `q14_mammoth`. Новые типы условий: `kill_night`, `place` (с `at_night`), `raid_defend`, `sleep`.
- Тест 42/42.

## 0d. Задания и бой (ядро)

- **Задания (J):** `data/quests/quests_data.gd`, цепочка «я из 2026 года»: `q1_fire` → `q2_crafts` → `q3_village` →
  `q4_supplies` → `q5_trade` (Тарг) / `q6_hunt` (Крак) → `q7_iron` (Мастер) → `q8_defence` (Гром) → `q9_civilization`.
  `QuestManager` — после `NpcDB`, до `Economy`. Условия: `collect`, `craft`, `talk`, `reach`, `kill`, `trade`, `build`
  (`origin_scene_path`). Награды: предметы, монеты (`items.coin`), опыт навыков, отношение. Сейв: раздел `"quests"`.
  Журнал `modules/ui/quest_panel.gd/.tscn` (`QuestPanel`, группа `quest_panel`), вкладки «Активные / Доступные / Выполненные».
  В диалоге — кнопки «! Взять: …» / «✓ Сдать: …»; над головой `Label3D` «QuestMarker» (`!` жёлтый, `✓` зелёный).
  HUD — строка подсказки слева (4 раза в с.). События: `quest_accepted`, `quest_completed`, `quest_progress`.
- **Бой:** `core/scripts/health_bar_3d.gd` (`HealthBar3D`) — полоска + «7/10», цвет зелёный → жёлтый → красный,
  создаётся в `Actor.setup_combat_fx()`. `Actor`: `flash_damage()` (0.16 с), `push_from(origin, strength)` +
  `apply_knockback(delta)` (~0.25 с), `play_attack_anim()`. `HumanoidVisual`: правая рука на `ArmRightPivot`
  с точкой `HandRight`.
- **Оружие:** `core/scripts/weapon_visual.gd` (`WeaponVisual`) — примитивы `club`, `spear`, `knife`, `axe`, `pickaxe`
  (`weapon_kind` в `items_data.gd`); `crude_axe` у игрока — модель `axe_low.fbx` (раздел 0j), у NPC — примитив.
  У жителей: воин — дубина, налётчик — каменный топор, громила — дубина, охотник — копьё, остальные — каменный нож.
  У игрока в камере (`ViewModel`) — выбранный слот хотбара, при ударе взмах; урон по `ItemDB.get_weapon_damage`,
  без оружия 12; удар тратит 1 прочности.
- Предметы (34 → 40): `club` (14), `spear` (18), `stone_knife` (10), `bone_spear` (24, `tribal`),
  `iron_sword` (36, железо), `iron_spear` (42, железо) + рецепты к ним.
- Исправлено: при смерти жителя убийца доходит до `_die` (`_pending_killer` в `npc.gd`), задание засчитывается.
- Тест 122/122.

---

# 2. Сюжет, жанр, стиль

Человек из 2026 года попал в прошлое, к пещерным людям; он знает огонь, колесо, металл, механизмы.
Ось развития — эпохи: каменный век → племя → бронза → железо; ремёсла, рецепты, НПС и звери привязаны к эпохе.
Тон: хардкорное выживание без чернухи, дёшево и красиво — low-poly, плоские цвета.
Текста/сюжетных сцен в игре пока нет — это следующий крупный блок.

**Технически:** 3D-выживание с крафтом, строительством и поселением NPC; вид от первого лица (как в Minecraft),
прицел по центру; low-poly 50–500 треугольников; один направленный свет с тенями; `ProceduralSky`;
без SSAO/SSIL/SDFGI/объёмного тумана; окно 1280×720, Forward+, MSAA 2x; все модели строятся кодом из примитивов.
`main.tscn`: `ambient_light_source = 2` (COLOR), `ambient_light_color = Color(0.8, 0.85, 0.8)`,
`ambient_light_energy = 0.4`, `tonemap_mode = 0` (LINEAR), у травы/песка `roughness = 1.0`, `metallic_specular = 0.0`.
**Не возвращать `ambient_light_source = 3` (SKY) и `tonemap_mode = 2` (FILMIC)** — земля становится бледной.

**Текстуры:** `res://assets/textures/` — `grass_`, `sand_`, `stone_`, `bark_`, `dirt_`, `snow_`
(`_albedo.jpg` + `_normal.jpg`); модуль `core/scripts/surface_textures.gd` (`SurfaceTextures`),
узел `World/GroundSurface` (`modules/world/ground_surface.gd`), `ResourceNode` — кора и камень.
В `.import` обязательно `mipmaps/generate=true`, `compress/high_quality=true`, у нормалей `compress/normal_map=1`.
**Бликов нет:** `SurfaceTextures.make_matte(mat)` (`metallic = 0`, `roughness = 1`, `metallic_specular = 0`,
`specular_mode = disabled`) вызывается во всех `_make_material/_mat`. В `main.tscn` `specular_mode = 2`,
`reflected_light_source = 1` (disabled). У `WaterVolume` `draw_surface = false` (диск поверхности не рисуется).

---

# 3. Управление

| Клавиша | Действие |
|---|---|
| WASD / стрелки | движение относительно камеры |
| Мышь | обзор (без нажатий) |
| Shift | бег (×1.7) |
| Пробел | прыжок; в воде — плыть вверх |
| ЛКМ | удар (рейкаст по перекрестию, 5.5 м) |
| ПКМ | сбор, рубка, вода, костёр, станции, сундук, **НПС — диалог**, дверь, бак, ловушка (можно держать) |
| F | съесть |
| B | режим установки (ЛКМ поставить, Esc отмена) |
| Tab | инвентарь: вкладки «Инвентарь», «Герой», «Крафт» |
| H | дерево навыков и профессии |
| 1–9 | слот хотбара |
| F6 / F9 | быстрое сохранение / загрузка (слот 1) |
| Esc | закрыть окно / отменить установку; иначе меню (настройки, «Сохранить», «Выйти из мира», «Выйти из игры») |

Действия ввода создаются кодом в `GameInput.ensure_defaults()` — Input Map вручную не настраивать.

---

# 4. Структура проекта

**Автозагрузки (порядок и регистр критичны):** `Events`, `ColonyManager`, `EpochManager`, `WorldClock`,
`ItemDB`, `SkillDB`, `RecipeDB`, `ProfessionDB`, `CreatureDB`, `NpcDB`, `QuestManager`, `RaidManager`,
`Economy`, `SaveManager`. `ColonyManager` — сразу после `Events`: ждёт главную сцену по кадрам и начинает игру с нуля.
`GameRules` регистрируется в `project.godot` сразу после `Events`.

**Группы узлов:** `saveable`, `interactable`, `resource_node`, `player`, `camera_rig`, `crafting_menu`, `hotbar`,
`station`, `campfire`, `water_source`, `water`, `chest`, `storage_panel`, `skills_panel`, `crosshair`, `torch`,
`creature`, `hostile_creature`, `friendly_creature`, `npc`, `npc_tribe`, `npc_strangers`, `npc_wild`, `village`,
`village_storage`, `keep_clear`, `dialog_panel`, `trade_panel`, `trap`, `quest_panel`, `raid_raider`,
`epoch_animal`, `village_resident`, `hut_fire`, `wanderer`, `colony_friend`, `pause_menu`.

---

# 5. Механики (сводка)

- **Мир:** круглый континент 385 м, пляж 405, море 900; трава y = 0, пляж −0.06, море −8.4 (верх −0.4);
  пляж — отдельный `StaticBody3D`; `WaterVolume` (Area3D, группа `water`, поверхность y = 0).
  Спавнер: 50 чащ × 12 деревьев + 450 одиночных, камень 240, руда 60, палочки 200, малые камни 200,
  лианы 170, трава 150 — 6837 объектов, зерно `world_seed = 20260101`; зоны `keep_clear` не засаживаются
  (`get_clear_radius()`). **Стартовый набор** у стоянки: `starter_cluster = true`, кольцо 7–22 м, палочки 5,
  малые камни 6, лианы 5, трава 4, отдельное зерно `world_seed + 7` (совместимость сейвов), имена `SticksStart1` и т. п.
  Мелкие ресурсы — одна сцена `gatherable.tscn`, тип задаёт `resource_id` (`sticks`, `small_stone`, `vine`, `herb`);
  **`resource_id` задавать ДО `add_child`**. 9 базовых зверей + звери эпох (группа `epoch_animal`, до 22),
  два водопоя (`Water1`, `Water2`).
- **Эпохи (`EpochManager`):** текущая — самая старшая, все требования которой выполнены по навыкам;
  слушает `Events.skill_level_changed`; шлёт `Events.epoch_changed(epoch_id, epoch_index, epoch_name)`.
  API: `get_current_id/name()`, `get_next_epoch()`, `get_craft_difficulty()`, `is_epoch_reached(era_id)`,
  `get_trade_buy_multiplier()`, `get_trade_sell_rate()`, `get_progress_text(skills)`, `force_epoch(id)`.
  `RecipeDB.get_work_difficulty(id)` = базовая × `craft_difficulty` эпохи (скорость ползунка мини-игры).
- **Навыки и опыт:** `gathering`/`woodcutting`/`mining`/`hunting` — добыча; `combat` — удары и убийства;
  `building` — установка объектов (B); `survival` — еда, костёр, вода, крафт, работа жителей за станком;
  `research` — каждый скрафченный предмет; `trade` — сделки у торговца.
- **Игрок:** модель из `humanoid_visual.gd`, вид от первого лица; прыжок, бег, удар, взаимодействие;
  смерть — −25 % ресурсных стаков и возврат на стоянку; стартовые 25 монет (`starting_coins`).
- **НПС (`npc.gd`):** база `Actor` + `InventoryComponent`, `SkillComponent`, `NeedsComponent`; данные из
  `npcs_data.gd` (10 видов). Виды: `caveman`, `caveman_hunter`, `tribesman`, `shaman`, `trader`, `warrior`,
  `elder`, `caveman_wary`, `raider`, `raider_brute`. Поля сцены: `npc_id`, `display_name`, `faction`, `job`,
  `attitude_override`, `trader`, `fears_fire`, `home_position`, `home_radius`, `work_radius`, `carry_threshold`,
  `shop_items`, `trader_coins`, `price_multiplier`. Фракции `tribe`/`strangers`/`wild`; отношение −100…+100,
  друг с +40, враждебен при `hostile` + отношение < 0 или ≤ −50; удар −25 и ещё −урон.
  Состояния: `IDLE`, `REST`, `EAT`, `WORK`, `CARRY`, `DIALOG`, `FIGHT`, `FLEE`, `SLEEP`, `FIREFIGHT`.
  ПКМ — диалог (имя, фракция, занятие, состояние, шкала отношения, описание, реплика; кнопки «Поговорить» +3,
  «Подарить еду» +8, «Торговать», «До свидания»). Страх огня: жители деревни племени не боятся, пришлые убегают.
  Работа: `gatherer` собирает палочки/малые камни/лианы/траву, `hunter` — палочки и камни, `worker` у станции,
  набрав `carry_threshold` — несёт на склад; `trader`/`idle` отдыхают у костра, `guard` гуляет.
  Бой: `sight_radius`, `damage`, `attack_interval`, лут и опыт за убийство. Сейв через группу `saveable`.
- **Деревня (`village.gd`):** `World/Village` в (13, 0, 13); костёр в центре (сам поддерживает огонь),
  склад 36 слотов (группа `village_storage`), жилища, станции верстак и пилорама; радиус 13 (спавнер не сажает ресурсы).
  API: `get_depot()`, `get_campfire()`, `get_huts()`, `get_stations()`, `get_station_ids()`, `get_storage_total()`,
  `get_village_name()`, `get_center()`, `get_radius()`. Живут: Ур, Крак, Мастер, Тарг-торговец, Седой-шаман, Гром-воин;
  снаружи Хмурый (чужак) и Зубр (налётчик).
- **Экономика (`economy.gd`):** у каждого предмета `price`, деньги — предмет `coin`.
  `get_buy_price(item, discount)` = цена × `trade_buy_mult` × (1 − скидка); `get_sell_price(item)` = цена ×
  `trade_sell_rate` (камень 0.45 … железо 0.75). Скидка от «Торговли»: 2 % за уровень, максимум 50 %.
  `buy(actor, item, count)`, `sell(...)`, `sell_all_junk(actor)` → `""` при успехе или причина.
  Торговец при старте получает товар (`shop`: верёвка, мясо, ягоды, шкура, каменные топор/кирка, факел, рюкзак)
  и 120 монет; цена — `npc.get_buy_price(item)`. Окно `trade_panel.gd` открывается из диалога.
- **Крафт и блоки:** поле `era` у рецепта (`is_era_open`, `get_era`, `get_era_name`), эпоха показывается в списках,
  если не каменный век. Блоки — один скрипт `modules/building/block.gd` (`PlaceableBlock`), тип в `block_kind`:
  `wall` (коллизия 2.4×2.2), `fence` (1.2 м), `door` (ПКМ, полотно поворачивается, коллизия отключается),
  `stairs` (5 ступеней до 2.2 м + скрытый наклонный пандус `BoxShape3D`, низ со стороны −Z), `trough`
  (ПКМ +45 жажды, тратит 40 из 100, самонаполнение 0.35/с, группа `water_source`), `trap` (Area3D, 18 урона
  раз в 2 с всем, ПКМ — взвести/снять). Рецепты `tribal`: fence, wall, door, stairs, trough, trap;
  `iron_age`: iron_door, iron_trap. Блоки сохраняются (сцена + `origin_dynamic`).
  В `block.gd::_ready()` в конце — `SurfaceTextures.apply_auto(self, 1.4, 0.6)` (раздел 0q): дерево → `bark`,
  серое → `stone`, цвет примитива остаётся оттенком; вода бака, флажок и шипы ловушки не трогаются.
- **Сохранение:** F6/F9, JSON в `user://saves/slot_1.json`; пишутся компоненты игрока, статические объекты
  по пути, поставленные по метке `origin_dynamic`, все `saveable` (в т. ч. НПС и деревня).

---

# 6. Правила кода и грабли

1. **Комментарии в `.tscn` не писать вообще** (внутри `[sub_resource]` — `Parse Error: Invalid parameter`).
2. Не называть функции `get_name`, `get_path`, `get_class`, `get_parent`.
3. Поворачивать только `Visual`, не `Actor`.
4. Данные — в GDScript-словарях (`data/*/*.gd`), не в `.tres`; новый контент — строками, без правки кода.
5. Сцены тонкие: корневой узел + скрипт, геометрия в `_ready()`.
6. После правок `.gd`/`.tscn` — прогон `--headless` на ошибки парсинга.
7. **Новый `class_name`** → сначала `--import`, иначе `Parse Error: Could not find type "…"`.
8. Тернарный оператор только `a if cond else b`.
9. Поля, нужные в `_ready()`, задавать **ДО `add_child()`**.
10. В `main.tscn` не дублировать `ext_resource` с одним путём под разными id.
11. Блики запрещены: новые материалы через `SurfaceTextures.make_matte(mat)`; в `.tscn` —
    `specular_mode = 2`, `metallic_specular = 0.0`, `roughness = 1.0`; не возвращать
    `reflected_light_source = 2` и `tonemap_mode = 2`.
12. Тесты по UI: звать публичные методы (`_set_open(true)`, `set_tab_hero()`); `_on_...` напрямую —
    только если иначе никак (как `panel._on_buy_pressed(&"rope")`).
13. **Скриншоты не делать** — проверять headless-логом и автотестами; `_check_tmp.*` удалять, включая `.uid`.
14. Работающее не переписывать без нужды.
15. **Ритуал закрытия этапа** (0r, 0s, … — по одной задаче на этап): код → headless (ERR 0 байт) →
    временный `_check_tmp` (N/N, затем удалить вместе с `.uid`) → `docs/STATE.md` (этап, что не проверено в F5,
    переключатели, следующий шаг, очередь) → новый раздел сверху в этом файле → коммит одним сообщением.
    `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` не трогать — они заморожены на 0q.

**Известные узкие места:** `get_nodes_in_group(...)` в `_process` дорого, но терпимо; collision layers не настроены
(всё на слое 1, кроме Area3D ловушки: layer 0, mask 1); `SkillsPanel` (H) не знает про `dialog_panel`;
`TradePanel` — правая колонка по одному слоту в строке, продать больше 1 стака за клик нельзя.

---

# 7. Как проверять

```powershell
$exe = (Get-ChildItem 'C:\Users\MSI\Desktop' -Recurse -Depth 2 -Filter 'Godot_v4.7.2-stable_win64_console.exe' | Select-Object -First 1).FullName
# импорт (после новых class_name)
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin --import"
# прогон мира
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin --quit-after 300 > log.txt 2>&1"
# временный автотест
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin res://_check_tmp.tscn"

res://
├── project.godot, main.tscn, icon.svg
├── autoload/ events.gd, colonymanager.gd, gamerules.gd, epochmanager.gd, worldclock.gd,
│ itemdb.gd, skilldb.gd, recipedb.gd, professiondb.gd, creaturedb.gd, npcdb.gd,
│ questmanager.gd, raidmanager.gd, economy.gd
├── core/
│ ├── scenes/ camera_rig.tscn
│ ├── scripts/ actor.gd, interactable.gd, camerarig.gd, gameinput.gd, humanoid_visual.gd,
│ │ beastvisual.gd, surfacetextures.gd, healthbar3d.gd, weapon_visual.gd,
│ │ caveman_model.gd
│ ├── components/ needscomponent.gd, skillcomponent.gd
│ └── shaders/ caveman_anim.gdshader
├── data/ items/itemsdata.gd (126), recipes/recipesdata.gd (114 видимых), skills/skills_data.gd (9),
│ professions/professionsdata.gd (14), creatures/creaturesdata.gd (9),
│ npcs/npcsdata.gd (10), quests/questsdata.gd (24), epochs/epochs_data.gd (4)
├── modules/
│ ├── player/ player.gd/.tscn
│ ├── projectiles/ arrow.gd
│ ├── world/ watersource, watervolume, worldspawner, groundsurface
│ ├── resources/ resourcenode.gd, orenode.gd, tree/rock/iron_rock/gatherable.tscn
│ ├── creatures/ creature.gd/.tscn
│ ├── npc/ npc.gd/.tscn
│ ├── village/ village.gd/.tscn, hut_fire.gd
│ ├── inventory/ inventory_component.gd
│ ├── crafting/ crafting_menu.gd/.tscn (станции)
│ ├── building/ campfire, shelter, sawmill, workbench, furnace, torch, chest, dryingrack, stonelamp,
│ │ mechanism.gd, station_prop.gd, block.gd + wall/fence/door/stairs/trough/trap.tscn
│ ├── ui/ hud, hotbar, inventorypanel, storagepanel, crosshair, skills_panel,
│ │ dialogpanel, tradepanel, questpanel, pausemenu, ui_theme.gd
│ └── savesystem/ savemanager.gd
└── assets/ audio/ (sfx/, music/, README и SOURCES; файлов пока нет), textures/ (6 пар albedo/normal), models/caveman/, models/stone_axe/, ui/cozy/ (17)