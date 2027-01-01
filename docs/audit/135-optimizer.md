# Аудит проекта (сквозной), этап 135

- Дата: 01.01.2027 · HEAD `f5c7c9f` · только чтение, код и данные не менялись · аудитор: optimizer (выводы записаны scribe).

## Горячие пути

- **[Major]** `modules/world/forest_far.gd:16-52` — сборка `MultiMesh` идёт синхронно в обработчике сигнала `chunk_spawned`, который эмитится из `world_spawner.gd:258` внутри пошагового спавна; на чанк с ~121 точкой это разовый спайк мимо `PLACE_MAX_COUNT` → вынести сборку в очередь и обрабатывать 1–2 чанка за кадр.
- **[Major]** `autoload/weather.gd:51-52,64` — каждый кадр `get_viewport().get_camera_3d()`, `get_node_or_null("/root/CaveManager")` и литерал массива `[_rain, _snow]` в `_update_cave_hide` → кэшировать ссылки, проверку пещеры вынести на 0.2 с.
- **[Major]** `modules/dinosaurs/dino_manager.gd:68` — `get_nodes_in_group(DINO_GROUP)` в `_process` каждый кадр, пока висит `_restore_pending` → кэш + TTL 0.5 с.
- **[Minor]** `modules/world/lod_manager.gd:54,80` — `var alive: Array = []` на каждую из 3 групп каждые 0.35 с и строковый ключ `String(g[0])` в горячем цикле → переиспользовать буфер, хранить ключ в `_SCAN_GROUPS` (сами пороги 60/66 и 45/50 не менять).
- **[Nit]** `ui/hud.gd:883` — `get_nodes_in_group("npc")` при TTL 2.0 с — норма, оставить.

## Память и утечки

- **[Major]** `modules/world/forest_far.gd:12-13` — `_height_cache`/`_prefix_cache` не чистятся в `on_chunk_despawned` (:55-64) → растут всю сессию; ключей немного, но явной границы нет.
- **[Minor]** 54 вызова `StandardMaterial3D.new()` (`modules/resources/resource_node.gd:896`, `modules/world/block.gd:432`, `modules/world/station_prop.gd:643` и др.) — материал на каждый узел ломает батчинг → общий кэш по цвету через `SurfaceTextures.make_matte`.

## Дубли и мёртвый код

- Аудит не завершён по этому блоку: оптимизатор остановился на горячих путях и материалах.

## Нарушения инвариантов

- Нарушений не найдено: комментариев в `.tscn` нет, функций с именами `get_name`/`get_path`/`get_class`/`get_parent` нет, блики только в `player.tscn:11-12` и `rock.tscn:7-8` (оба `specular_mode = 2`, `metallic_specular = 0.0`), `tonemap_mode = 2` и `reflected_light_source = 2` отсутствуют.

## Шейдеры

- Не проверялось: `core/shaders/*.gdshader` (6 файлов) на циклы/`discard`/`pow` без защиты — отдельный проход.

## Топ-10 правок по выигрышу

1. `forest_far.gd` — сборка `MultiMesh` из обработчика сигнала в очередь (1–2 чанка за кадр).
2. `weather.gd` — кэш камеры и `CaveManager`, пещера раз в 0.2 с.
3. `dino_manager.gd:68` — кэш группы динозавров с TTL 0.5 с.
4. Кэш материалов `StandardMaterial3D` по цвету через `make_matte` (54 места).
5. `lod_manager.gd` — буфер `alive` и строковый ключ.

Остальное — добить после проверки шейдеров.

## Не проверялось

- Шейдеры: `core/shaders/*.gdshader`.
- «Дубли и мёртвый код» — целиком.
- `save_manager.gd:_process`, `mechanism.gd:289`, `dino.gd:396,647`.
