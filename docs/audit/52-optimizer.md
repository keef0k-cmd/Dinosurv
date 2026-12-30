# Этап 52 — аудит optimizer (партии A/B/C), 30.12.2026

Статус: ожидание списка от optimizer; партии A — terrain.gd и мир, B — npc.gd/village.gd/world_clock.gd/colony_manager.gd/quest_manager.gd, C — build_validator.gd/actor.gd/needs_component.gd/build_piece.gd/crafting_menu.gd.
Место для списка: раздел `## Список правок` (ниже, заполняет scribe по отчёту optimizer).

## Список правок
### Партия A
1) modules/world/underwater_population.gd:217 — `_process`: `get_meta("base_y")` на школу, `has_method("depth_at")`+`call` на каждый узел воды и запись `Color` каждый кадр даже при `_submerged == 0` — хранить `base_y` в массиве, воды фильтровать один раз, выходить при `_submerged <= 0.01`
2) modules/world/underwater_population.gd:34 — `_bind_terrain`: `connect("chunk_loaded"/"chunk_unloaded")` без `is_connected` — перед `connect` добавить проверки `is_connected`
3) modules/world/terrain.gd:135 — `_process`: `get_first_node_in_group("player")` каждый кадр, пока игрок не найден — кэш ссылки с TTL 0.5 с по образцу `actor._waters()`
4) modules/world/world_spawner.gd:76 — `_Grid.is_free`: `_cells.get(_key(ix, iz), [])` создаёт новый массив на каждую проверку ячейки в цикле спавна — `var arr: Variant = _cells.get(_key(ix, iz)); if arr == null: continue`

### Партия B
5) modules/npc/npc.gd:2398 — `_pick_gather_resource`: `get_nodes_in_group("resource_node")` перебирает все ресурсы мира у каждого собирателя на каждый `_think` — заменить на `_nodes_cached("resource_node", 0.5)` и фильтровать по job/радиусу
6) modules/npc/npc.gd:1566 — `_nearest_beast_enemy`: каждый страж в `_think` перебирает `"hostile_creature"`/`"creature"` с `is_in_group` и `get("hostile")` на узле — отфильтровать один раз в общем TTL-кэше по образцу `_shared_raid_raiders`
7) modules/npc/npc.gd:2788 — `_find_build_target`: `get_nodes_in_group("build_piece")` без кэша и `has_method("take_damage")`/`"is_alive"` на узел — `_nodes_cached("build_piece", 0.5)` и проверка `node is BuildPiece` вместо `has_method`
8) modules/npc/npc.gd:2472 — `_find_station_target`: `get_nodes_in_group("station")` и `has_method`/`call("get_station_id")` на каждый вызов — `_nodes_cached("station", 1.0)`
9) modules/village/village.gd:679 — `_tribe_info`/`_village_resident_count:1458`: `get_nodes_in_group("npc")` на каждый вызов, а рост/респавн зовут его раз в секунду — TTL-кэш 1 с на деревню
10) autoload/world_clock.gd:258 — `_advance`/`_apply_lighting`: пересчёт и запись цветов солнца/неба/тумана каждый кадр — обновлять свет раз в 0.1 с по накопителю
11) autoload/quest_manager.gd:797 — `_player_near_village`: `get_first_node_in_group("village")` на каждый вызов `_advance_matching` — кэшировать ссылку с TTL рядом с `_cached_player`

### Партия C
12) core/scripts/actor.gd:217 — `get_water_at`: `has_method("depth_at")`+`call` на каждый узел воды каждый физкадр и повторный `depth_at` в `get_environment_speed_multiplier`/`apply_physics_vertical` — отфильтровать воды один раз в `_waters()` и хранить глубину в `_water_this_frame`
13) modules/build/build_validator.gd:201 — `_is_underwater` (`_has_resource_near:213`, `_is_in_keep_clear:240`): `get_nodes_in_group("water"/"resource_node"/"keep_clear")` на каждый вызов `validate` — снять группы один раз в `validate` и передавать списки в helpers
14) modules/build/build_validator.gd:272 — `_has_foundation`/`_has_cost:195`: массив `offsets` и `cost.keys()` создаются на каждый вызов — `offsets` в `const`, перебор `for raw_id in cost` без `keys()`
15) modules/build/build_validator.gd:293 — `_has_edge_support`: `sock.get("pos", BuildGridScript.cell_center(sock_cell))` вычисляет `cell_center` всегда — брать `pos` через `if sock.has("pos")` и считать `cell_center` только в fallback
16) modules/build/build_piece.gd:271 — `_build_visual`/`_build_collision`: `_wall_parts()`/`_stair_parts()` строятся дважды на одну постройку — построить один раз и передать массив

ИТОГО: 16 пунктов
