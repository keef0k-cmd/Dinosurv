# Аудит 86 — общий №1 (optimizer), 31.12.2026

Только чтение кода; правки не применялись. Godot не запускался.

| № | severity | файл:строка | что | почему важно | правка (1 строка) |
|---|---|---|---|---|---|
| 1 | CRITICAL | modules/dinosaurs/dino_manager.gd:507 (вызов :548) | `_biome_density()` делает `load(DINO_DATA_PATH)` + `get_script_constant_map()` на каждый `_density_for`, а тот зовётся в цикле до 200 попыток `_random_meadow:529-551` | 200 загрузок скрипта на один спавн динозавра | Кэшировать таблицу один раз в поле/`static var`, `_density_for` читает из кэша |
| 2 | MAJOR | modules/creatures/creature.gd:314,321-330 | `_update_creature_anim` при незапущенном клипе каждый физкадр зовёт `_apply_state_anim` → до 5×(2 `_anim_name`), каждый `_anim_name` перебирает `get_animation_list()` + `String()`/`get_slice` | у 6 анимированных зверей и 27 динозавров — 100+ строковых проходов в секунду | Строить карту клипов один раз в `_init_anim`, в `_anim_name` брать из кэша; флаг `_anim_missing` |
| 3 | MAJOR | modules/dinosaurs/dino.gd:266-267 | `_find_tamed_foe()` каждый физкадр: 2× `get_nodes_in_group` + `append_array` (новый массив) + `has_method`/`call("is_alive")`/`call("is_hostile_now")` на узел | прирученных может быть много, массив аллоцируется каждый кадр | Общий TTL-кэш 750 мс по образцу `npc._shared_beasts()` (`npc.gd:1657`), проверка `is Actor` вместо `has_method` |
| 4 | MAJOR | modules/dinosaurs/dino.gd:341,389-390 | `_resolve_leader()` перебирает `get_nodes_in_group("dinosaur")` с `String(other.get("species"))` и двумя `has_method/call`; в `_tick_herd:389-390` вызывается каждый физкадр, пока лидера нет | 27×27 проверок в кадр при потере лидера | Не пересканировать в ветке `_is_leader`/невалидного лидера чаще `gather_interval` |
| 5 | MAJOR | modules/dinosaurs/dino.gd:370 | `_predator_near()` — полный перебор группы `"dinosaur"` каждые `gather_interval` (4 с) у каждой особи стада | до 27 полных проходов по 27 узлам за 4 с только для флага `_danger` | Общий TTL-список динозавров + фильтр по `_profile == "predator"` один раз |
| 6 | MAJOR | modules/dinosaurs/dino.gd:532-538 | `_hook_creatures()` каждые 3 с: `get_nodes_in_group("creature")` + `has_signal`/`is_connected` на каждый узел, у каждого падальщика | повторная подписка на всех зверей мира всю жизнь | Подключать только новых (`Node.get_signal_connection_list`/кэш id), пересканировать раз в 10 с |
| 7 | MAJOR | core/scripts/flora_sway.gd:122-136 | `_process` у каждого дерева/куста в кадр: `is_visible_in_tree()`, `distance_to(player)`, 2× `sin`; тик не throttlится, в покое всё равно `_t += delta` и дистанция | до ~1000 скриптов × 60 FPS | Считать дистанцию/цель по аккумулятору 0.1-0.2 с, выходить до `_t += delta` при `_at_rest` |
| 8 | MAJOR | modules/village/village.gd:1128 | `get_nodes_in_group("npc")` без кэша | рядом уже есть `_npc_cached():684` с TTL 1 с | Заменить на `_npc_cached()` |
| 9 | MAJOR | modules/village/village.gd:756 | `_restore_settlers()`: `get_nodes_in_group("npc")` и `String(node.get("display_name"))` на каждый узел | тот же дубль обхода, что и №8 | Использовать `_npc_cached()` |
| 10 | MAJOR | modules/world/underwater_population.gd:462-465 | в `_process` каждый кадр перебор `_waters` с `node.call("depth_at")` и `remove_at` | глубинный вызов на каждый водоём в кадр без нужды | Считать глубину раз в 0.2 с по аккумулятору, при `is_instance_valid` раз в 1 с |
| 11 | MINOR | modules/world/underwater_population.gd:457-458 | `if _waters.is_empty(): _bind_waters()` — при пустой группе `"water"` `get_nodes_in_group` каждый кадр | спам обхода дерева при выключенных реках/сцене без воды | Таймер `_bind_timer` 1.0 с вместо перезапроса каждый кадр |
| 12 | MINOR | modules/village/village.gd:866 | `get_nodes_in_group("wanderer")` без кэша | обход группы при каждой проверке путника | TTL-кэш 1 с рядом с `_npc_cached()` |
| 13 | MINOR | modules/world/lod_manager.gd:61 | `get_first_node_in_group("player")` каждые `TICK` 0.35 с + `_refs` пополняется без ограничения по мёртвым id (чистится только в `_prune_refs` раз в `SCAN_INTERVAL` 1 с) | мелкие, но постоянные аллокации | Кэшировать player раз в 1 с; `_prune_refs` в тот же интервал |
| 14 | MINOR | modules/ui/hud.gd:887-894 | `_refresh_caches` дважды проверяет один и тот же таймер (`_npc_cache_timer > 0` в `_process:852` и в `_refresh_caches:887`) и всё равно тянет группу `"npc"` при `force` | лишняя ветка и обход 8-16 НПС раз в 1 с | Оставить одну проверку `_npc_cache_dirty` + таймер, TTL увеличить до 2 с |
| 15 | MINOR | modules/dinosaurs/dino.gd:193,196,315 | `print()` в игровых ветках приручения/яйца | лог на каждое действие игрока | Убрать или под `OS.is_debug_build()` |
| 16 | MINOR | modules/creatures/creature.gd:336 | `for n in ["Attack_Headbutt", "Attack_Kick", "Attack"]` — новый массив на каждый удар | аллокация на каждый `_play_attack_anim_ext` | Вынести в `const ATTACK_CLIPS: Array` |
| 17 | MINOR | modules/dinosaurs/dino.gd:573 | `_fly_vertical`: `Terrain.height_at` каждый физкадр (птероданон) | лишний сэмпл высоты в кадр | Не трогать: `height_at` — запретная зона (пометка) |
| 18 | MINOR | modules/ui/pause_menu.gd:33-56 | `ACTION_TITLES` дублирует подписи из `help_panel.gd:4-25` и расходится с ними («Удар / применить» vs «Удар / использовать», «Быстрое сохранение» vs «Сохранить», нет `map`/`mount`) | две таблицы правятся раздельно | Один источник: `data/loc/action_titles.gd` или одна таблица в `HelpPanel` |
| 19 | MINOR | modules/save_system/save_manager.gd:218 | `"scene": scene.name` пишется в сейв, нигде не читается (`load_game` ключ не использует) | мёртвый ключ в файле сейва | Убрать ключ (сейв `v3` не ломается) или начать читать при загрузке |
| 20 | MINOR | modules/dinosaurs/dino_manager.gd:30-35 | `BIOME_DENSITY_FALLBACK` полностью дублирует `BIOME_DENSITY` из `data/dinosaurs/dinosaurs_data.gd:8-13` | рассинхрон при правке данных (уже отмечалось в 63 P1-5) | Оставить один источник — данные, fallback через тот же кэш из №1 |

## Дубли и мёртвый код

- `pause_menu.gd:33-56` / `help_panel.gd:4-25` — таблицы действий и подписей расходятся (см. №18).
- `dino_manager.gd:30-35` / `data/dinosaurs/dinosaurs_data.gd:8-13` — `BIOME_DENSITY` продублирован (см. №20).
- `dino_manager.gd:523-552` `_random_meadow` / `autoload/raid_manager.gd` — тот же алгоритм 200 попыток (отмечено в 63 P2-4).
- `dino.gd:528-538` `_hook_creatures` / `creature.gd` — подписка на `died` у всех зверей; при добавлении в группу `"creature"` лечится общим кэшем (№6).
- `save_manager.gd:218` — `"scene"` пишется, не читается (см. №19).
- `modules/npc/npc.gd:406,1008,1676`, `modules/ui/help_panel.gd:92`, `modules/ui/guide_overlay.gd:59,259`, `modules/ui/quest_panel.gd:328,336,439` — `load("res://...")` без кэша, но однократно/лениво — не в топе.

## Нарушения инвариантов

- `func get_name/get_path/get_class/get_parent(` — не найдено (чисто).
- Отступы пробелами в начале строки в `.gd` — не найдено (чисто); комментарии в `.tscn` (`^;`) — не найдено (чисто).
- `StandardMaterial3D.new()` без `make_matte`: `autoload/world_clock.gd:142,181,198`, `autoload/weather.gd:127`, `modules/player/player.gd:1226` — все `SHADING_MODE_UNSHADED`, бликов не дают; формально п. 9 инвариантов — не трогать без нужды.

## Не трогать (запретные зоны)

- `modules/dinosaurs/dino.gd:573` и `modules/creatures/creature.gd:288` — `Terrain.height_at` в игровом цикле; правка только по слову пользователя.
- `modules/world/lod_manager.gd:5-8` — пороги LOD 60/66 и 45/50 и группы `_SCAN_GROUPS:10-14`: не менять.
- `modules/world/sea_reflection.gd:18-20` (`reflection_strength 0.85`), `core/shaders/terrain.gdshader` (`pbr_strength 0.85`), `Environment`/`tonemap_mode = 2`/`reflected_light_source = 2`, `RIVERS_ENABLED`, `epoch_manager.gd:16-19`, `project.godot:43-46`, `@export world_spawner.gd:68-111`, `huts_enabled`, `PEACEFUL_TESTING`, `RaidManager`, `data/villages/villages_data.gd`, порядок автозагрузок, `camera_rig.gd` (кроме `first_person`), жажда, побег мирных зверей, амплитуды покачивания — не предлагаются к правке.

Итог: 20 пунктов в топе (1 CRITICAL, 9 MAJOR, 10 MINOR) + разделы дублей/мёртвого кода; запретных зон, требующих слова пользователя, — 2 (№17 и `lod_manager`).
