# PROJECT: ORIGIN — история и состояние

**Проект:** `C:\Games\Origin\origin` · **Godot:** 4.7.2.stable (RU) · **Git:** `C:\Program Files\Git\cmd\git.exe` (в PATH нет)
**Актуальное состояние и следующий шаг:** `docs/STATE.md`. Правила для агента — раздел 6 этого файла.
**Документ:** история этапов + механики + правила кода + проверка. Обновлён 28.12.2026 (этап 7).
**Порядок ведения:** `docs/STATE.md` — живой (этап, F5, переключатели, следующий шаг, очередь) и обновляется каждым этапом; этот файл — история (новые разделы сверху), механики и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q (новое туда не пишется).

## Текущие переключатели (влияют на чтение кода)

| Что | Где | Значение | Как вернуть |
|---|---|---|---|
| Мирный режим | `autoload/game_rules.gd` | `PEACEFUL_TESTING = true` | `false` |
| Хижины не строятся | `modules/village/village.gd` | `@export huts_enabled = false` | `true` + снять `"hidden"` у `house_plot` |
| «Проект дома» скрыт | `data/recipes/recipes_data.gd` | `"hidden": true` | убрать поле |
| Обучение у мастеров | `modules/ui/dialog_panel.gd` | `TRAINING_ENABLED = false` | `true` |
| Все 8 ремёсел сразу | `autoload/profession_db.gd` | `_learn_all_crafts()` в `_ready` | убрать вызов, вернуть `MAX_ACTIVE` |

Последний этап — **7** (настройки, язык, лицензии; 7.1–7.2 сделано, 7.3 не закрыт — см. раздел 1); до него — **6** (погода, небо, звук, см. раздел 1); до него — **5** (печь, костёр, еда, см. раздел 1); до него — **4** (сюжетные эпохи и вступление, см. раздел 1); до него — **3** (сохранение v2 и «Продолжить», см. раздел 1); до него — **8.6** (создание мира, сид и сейв, см. раздел 1); до него — **8.5** (регионы чужих деревень, см. раздел 1); до него — **8.4** (спавн ресурсов по чанкам, см. раздел 1); до него — **8.3** (вода и море, см. раздел 1); до него — **8.2** (чанки рельефа, см. раздел 1); до него — **8.1** (рельеф бесконечного мира, см. раздел 1); до него — **2.5** (запасной ключ `sea`, закрыт проверкой, см. раздел 1); до него — **2.12** (деревни как препятствия для строительства, см. раздел 1); до него — **2.11** (сохранение, загрузка и снос построек, см. раздел 1); до него — **2.10** (валидация установки и красный призрак, см. раздел 1); до него — **2.9** (постройки без фундамента, см. раздел 1); до него — **2.8** (режим строительства и HUD, см. раздел 1); до него — **2.7** (элементы строительства и торцевые сокеты, см. раздел 1).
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