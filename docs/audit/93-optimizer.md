# Аудит кода №2 (этап 93)

Дата: 31.12.2026 · HEAD `1cfd0be` · этап 93 (`docs/PLAN.md:661`) · только чтение кода, Godot не запускался.
Опора: `docs/STATE.md` (эталон: 2246–2250 объектов / 81 чанк, лимиты 120/400 НПС, автозагрузок 22), замеры этапа 89 (headless, 1200 кадров, `ColonyManager.set_process(false)`): avg 6.9–7.4 мс, p95 ≤ 11.5 мс, p99 15.9–17.1 без внешних залипаний (`start` 20.96–21.85 с залипаниями, они же на пустой сцене), память 443–450 МБ, objects ~26600, nodes ~16345, orphans 0.
Прошлый отчёт: `docs/audit/86-optimizer.md` (20 пунктов). Закрыто после 86: `dino_manager._biome_density`, `creature._anim_name`/ATTACK_CLIPS, `dino` TTL-кэши `_foe_cache`/`_dino_cache` (750 мс), `village._npc_cached`, `wanderer`-кэш (1000 мс), `underwater_population` таймеры 0.2/1.0/1.0, `lod_manager._player_node` TTL 1 с, `hud` `NPC_CACHE_TTL 2.0`, `resource_node._make_material` через static `_color_materials`.

## Правки

1. [P1] `autoload/colony_manager.gd:111-112, 122-123, 547-548, 637-638, 716-722, 731-732, 783-790, 921-922` — схема «`Variant` → `is_instance_valid` → каст» продублирована 8 раз, следом идёт повторная `is_instance_valid` того же объекта (мёртвая проверка) — вынести `static func _alive_node(raw: Variant) -> Node` и перевести все 8 мест; в `_prune_sleeping` оставить одну проверку — код −30 строк, риск низкий.
2. [P1] `autoload/colony_manager.gd:322-346` — `_process` каждые 1.0 с (`LIMIT_TICK`) зовёт `apply_npc_limits()` → `_sync_npcs()` (полный `get_nodes_in_group("npc")` + пересборка массива) — ввести TTL 2 с + флаг `_npcs_dirty` (ставить в `_register_npc`/`_put_npc_to_sleep`/`_wake_npcs`/`_on_game_loaded`) — 0.05–0.3 мс/с, риск средний (лимиты НПС проверить тестом «НПС активно x/120»).
3. [P2] `modules/world/lod_manager.gd:53-81, 83-112` — `_apply_cached` уже фильтрует `null`/`is_instance_valid`/`is_queued_for_deletion`, а `_apply` повторяет те же проверки и безусловно зовёт `m.set_process(true)` на каждом `TICK 0.35` — убрать дубль проверок из `_apply`, хранить в `_refs` последнее состояние и вызывать `set_process(true)` только при смене; пороги 60/66 и 45/50 и `_SCAN_GROUPS` (:5-14) не менять — 0.05–0.15 мс в тике LOD, риск низкий.
4. [P2] `modules/world/terrain.gd:148-165, 182-195` — `_load_some()` строит `TerrainChunk.build(coord)` синхронно и на смене центра/телепорте 81 чанк строится подряд; `build` и `CHUNKS_PER_FRAME`/`CHUNK_BUDGET_US`/`LOAD_RADIUS`/`UNLOAD_RADIUS` не менять — добавить ранний выход при пустом `_pending` и накапливать статистику постройки — выигрыш 0 в стационаре, страховка от скачков, риск низкий.
5. [P2] `modules/caves/cave_manager.gd:35-46, 100-115` — `_build()` синхронно из `_process` при первом кадре сцены (`_pick_entrance` с семплами `Terrain.height_at` + `_build_entrance` + `_build_interior`) — один кадр-спайк — разбить на фазы (`call_deferred`/таймер, флаг `_build_started`), `_built` остаётся признаком готовности — спайк −5…20 мс разово, риск низкий.
6. [P2] `core/scripts/flora_sway.gd:38-60` — `_pivot_key()` строит строку из `str(mi.transform)` по всем дочерним `MeshInstance3D`, а `_compute_pivot()` (:63-111) перебирает все вершины всех поверхностей — на первом кадре леса сотни тысяч итераций в одном кадре — считать pivot по уникальному ключу и один раз за кадр (очередь в static var), либо ключ по `mesh.get_instance_id()` + хэш трансформа без `str()` — старт мира −10…40 мс, риск низкий.
7. [P3] `core/scripts/flora_sway.gd:127-162` — ветка `_at_rest` копит `_scan_t` и считает `distance_to`, ветка :137-148 считает `distance_to` второй раз — объединить в один блок проверки; амплитуды и `max_dist 35` не менять — 0.02–0.1 мс в тике, риск низкий.
8. [P3] `modules/world/underwater_population.gd:479-482` — каждые 0.2 с `node.call("depth_at", ...)` строкой на каждый водоём, плюс :425-428 два `RandomNumberGenerator` с одинаковым seed — типизированный вызов или кэш `Callable`, второй RNG убрать — 0.01–0.05 мс каждые 0.2 с, риск низкий.
9. [P3] `modules/dinosaurs/dino.gd:600-627` — `_hook_creatures()` раз в 10 с у каждого падальщика делает `get_nodes_in_group("creature")` + `has_signal`/`is_connected` на каждого зверя и обход `_hooked_ids` с `instance_from_id` — вынести группу в общий static-кэш с TTL ~10 с, чистить `_hooked_ids` по `is_instance_id_valid` — риск средний (проверить, что падальщики по-прежнему чуют трупы).
10. [P3] `modules/world/world_spawner.gd:376-377` — `_chunk_key(coord)` возвращает строку `"%d:%d"` (зовётся в :484, :570, :1102) — заменить ключ на `Vector2i` и удалить `_chunk_key` — единицы µs, минус строки в `_overrides`, риск низкий (обновить 3 места разом).
11. [P3] `modules/ui/hud.gd:851-855, 886-888` — двойной гейт NPC-кэша: таймер и флаг `_npc_cache_dirty` дублируют друг друга — оставить один механизм — −1 ветка на тик, риск низкий.
12. [P3] `modules/village/village.gd:866-876, 887-891` — `spawn_wanderer` делает `load("res://modules/npc/npc.tscn")` без кэша — закэшировать PackedScene (const/static var) — 1 загрузка на появление путника, риск низкий.
13. [P3] `autoload/foreign_villages.gd:210-227` — `get_all()`/`get_by_group()` пересобирают новый массив на каждый вызов (в `_process`-пути `village_trails.gd:56,186`), `_clear_resources_around` (:137-147) обходит всю группу `resource_node` — кэшировать на кадр, фильтровать по расстоянию до `queue_free` — 0.01–0.1 мс при генерации региона, риск низкий.

## Проверено и в порядке

- Отступы: пробелов в начале строк `.gd` не найдено; табы соблюдены.
- Запрещённые имена: `func get_name(`, `get_path(`, `get_class(`, `get_parent(` — не найдено.
- `.tscn`: комментариев не найдено; `tonemap_mode = 2`/`reflected_light_source = 2` не найдено; `specular_mode = 2` есть в `player.tscn:12` и `rock.tscn:8` (мат).
- Материалы: выборочно подтверждено `SurfaceTextures.make_matte` (`resource_node.gd:909`, `surface_textures.gd:243`), unshaded-случаи (`world_clock.gd:142,181,198`, `weather.gd:127`, `player.gd:1238`); явных нарушений п. 9 не найдено (полный обход 52 `StandardMaterial3D.new()` — отдельной задачей).
- `lod_manager`: `_player_node` с TTL 1 с, `_prune_refs` в `_rescan`; значения порогов и `_SCAN_GROUPS` не предлагаются.
- `underwater_population`: таймеры 1.0/1.0/0.2, чистка `_waters` по `is_instance_valid` — перебора в кадр нет.
- `hud`: `NPC_CACHE_TTL 2.0`, флаг `_npc_cache_dirty`, обновление по событиям.
- `cave_manager`: `_build` один раз на сцену (`_scene_id`, `_built`), повторных перестроек в стационаре нет.
- `world_spawner`: кэши `_scene_cache`/`_flora_cache` чистятся в `_exit_tree`; `SPAWN_BUDGET_US 9000`, `CHUNK_BUDGET_US 4000`, `MAX_OBJECTS 2600`, `PLACE_MAX_COUNT 24`, `LOAD_RADIUS`/`UNLOAD_RADIUS`/`CHUNKS_PER_FRAME`, `@export` :102-151 — не предлагаются.
- `surface_textures.gd`: кэш текстур/шейпов, `_prune_pbr`, `wetness` — в порядке.
- `resource_node.gd`: `_make_material` с `static var _color_materials` — дублей создания материалов в кадре нет.
- Запретные зоны (осада/`RaidManager`, `PEACEFUL_TESTING`, `huts_enabled`, `data/villages/villages_data.gd`, порядок автозагрузок, `camera_rig.gd`, море/`Environment`, `ambient_light_source`, `RIVERS_ENABLED`, `height_at`, `pbr_strength 0.85`, `epoch_manager.gd:16-19`, `project.godot:43-46`, `sea_reflection.gd:18-20`) — к правке не предлагаются.

## Нарушения инвариантов

- Комментарии в `.tscn` — не найдено.
- `get_name`/`get_path`/`get_class`/`get_parent` — не найдено.
- Отступы пробелами в `.gd` — не найдено.
- `tonemap_mode = 2` / `reflected_light_source = 2` — не найдено.
- Материалы без `make_matte` — подтверждённых нарушений не найдено (полный обход — отдельной задачей).
- Поля после `add_child()` — в просмотренных `world_spawner._place_node` (:817-860), `cave_manager._build` (:108-114), `underwater_population` (:420-438) порядок соблюдён.

## Итог: топ-5 по эффекту

1. №2 — `colony_manager._sync_npcs` каждые 1 с → TTL 2 с/флаг изменений; самый частый лишний обход на игровом пути.
2. №1 — 8× дубль схемы валидности → один `_alive_node`; снимает риск регрессий и мёртвые проверки.
3. №6 — `flora_sway._pivot_key`/`_compute_pivot` на первом кадре леса → кэш/очередь по кадрам.
4. №5 — `cave_manager._build` синхронный из `_process` → разнести на фазы.
5. №3 — `lod_manager._apply` дубль проверок + безусловный `set_process(true)` → сверка состояния.
