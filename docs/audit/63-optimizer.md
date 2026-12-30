# 63 · Оптимизатор: биомы и плотность (этап 63)

Только чтение кода; правки не применялись. Godot не запускался.

## Сводка биомов (таблица)

| биом | звери (`creatures_data.gd`) | динозавры (`dinosaurs_data.gd`) | деревья (`flora_models.gd` / `resource_node.gd:367`) | трава/цветы ×плотность (`ground_decor.gd:5-19` · `world_spawner.gd:43-56`) | прочее |
|---|---|---|---|---|---|
| water | — | — | — | 0 / 0 | спавн отсечён (`_is_dry`, `_ground_point`); только `underwater_population.gd` |
| river | — | — | — | 0.7 / 0.5 (недостижимо) | биом недостижим: `RIVERS_ENABLED=false` (`terrain.gd:250,384`) |
| sand | — | parasaurolophus, compsognathus, pteranodon (herb 0.2, scav 0.5, flyer 0.7) | palm_tree_1..5 | 0.25 / 0 | кусты нет; камни/руда/палки без биом-фильтра |
| snow | — | — | dead_tree_1..10 | 0.15 / 0 (0.15 недостижимо, см. P2-2) | — |
| stone | wolf, cave_bear | raptor, tyrannosaurus, pteranodon (pred 0.5, flyer 1.0) | dead_tree_1..10 | 0.3 / 0 | вход пещеры (`cave_manager.gd:178`) |
| forest | deer, boar, fox, wolf, boar_angry | triceratops, stegosaurus, brachiosaurus, raptor, tyrannosaurus (herb 0.7, pred 1.0, scav 0.3) | birch/normal/maple (5+5+5), pine 50% (`world_spawner.gd:615`) | 1.0 / 1.0 | bush 6, flower 7, grass 2 (все `forest`/`grass`); чащи |
| dirt | boar, fox, rabbit | parasaurolophus, raptor, compsognathus (herb 0.4, pred 0.4, scav 0.7) | — (данные пусты → fallback `normal_tree_*`) | 0.7 / 0.5 | кусты нет (`world_spawner.gd:453`); цветы только через `FLOWER_BIOME_DENSITY` |
| grass | deer, mammoth, goose, rabbit | triceratops, stegosaurus, brachiosaurus, parasaurolophus, tyrannosaurus, compsognathus, pteranodon (herb 1.0, pred 0.6, scav 1.0, flyer 0.5) | birch/normal/maple | 1.0 / 1.0 | bush, flower, grass |

Плотность на чанк 64 м (доля `count·4096/π·385² ≈ 0.0088·count`): rock 240≈2.1, iron 60≈0.53, sticks 200≈1.76, small_stone 200≈1.76, flint 110≈0.97, vine 170≈1.5, herb 150≈1.32, tree 450≈4.0 (только forest/grass), чащи 50≈0.44 центра, bush 700≈6.2 (forest/grass), «настоящая» трава 1200×0.9≈9.5×density, цветы 2400≈21×density; `ground_decor`: трава 256×density, цветы 40×density. Рок/руда/палки/малые камни/кремень/лиана/трава-собиралка — биом-фильтра нет (спавнятся на любом сухом, включая snow/stone/sand).

## Заполненность (реки/звери/динозавры/НПС/пещера)

- **Пустые биомы:** `water` (спавн запрещён), `river` (недостижим), `snow` (ни зверей, ни динозавров; только dead_tree и трава 0.15), `sand` у зверей (0 видов; только 3 динозавра + пальмы).
- **Реки:** `RIVERS_ENABLED=false` (`world_gen_config.gd:31`) → `river` не встречается; виды к нему не привязаны (ни зверей, ни динозавров), только мёртвые записи: `ground_decor.gd:12,18`, `world_map.gd:27`, `terrain.gd:37` `BIOME_ORDER`, `terrain.gd:61` `_river_material`, `terrain_chunk.gd` `_build_river_water`, `build_validator` «Русло реки».
- **Звери:** эпохи `raid_manager.gd:527-552` (10+4×индекс эпохи = 10/14/18/22), `_random_meadow` 200 попыток, радиус 24–330 м; биомы из данных, вода/река отсеваются (:650).
- **Динозавры:** `dino_manager.gd:106-176` — 8 видов, ≤27 особей, 12 гнёзд, `BIOME_DENSITY` (`dinosaurs_data.gd:8-13`) — только 4 типа (herbivore/predator/scavenger/flyer); для `snow`=0 везде.
- **НПС:** чужие деревни выключены (`game_rules.gd:14` `VILLAGES_ENABLED=false`, `foreign_villages.gd:68,91,452`); хижины чужих не строятся (`foreign_village.gd:108` `hut_offsets` пуст, Q101); `type:"cave"` у `cave_shelter`/`deep_cave_grotto` (`villages_data.gd:128,154`) в спавне недостижим. Биом-привязки деревень нет.
- **Пещера:** `cave_manager.gd:178` ищет `biome_at == "stone"` (кольца 60–620 м); 1 вход + интерьер на `CAVE_INTERIOR_ORIGIN` (выше `MAX_HEIGHT`), 4 лор-объекта; фауны/спавна по биомам внутри нет.
- **Типы мира:** `WORLD_TYPES`/`world_type` (`world_gen_config.gd:33-43`) используются только в меню и сейве — на генерацию/биомы/плотность не влияет (мёртвая настройка).

## Замечания по производительности и дублям

- **P0-1** `modules/dinosaurs/dino_manager.gd:500-506,542` · `_biome_density()` делает `load(DINO_DATA_PATH)` + `get_script_constant_map()` на **каждый** вызов `_density_for` внутри цикла до 200 попыток `_random_meadow` (:541-544); кэшировать таблицу один раз (`static var` или в `_ready`) · риск низкий.
- **P1-1** `modules/world/world_spawner.gd:990-1000` (вызов :569) · `_chunk_has_forest` — 25 вызовов `biome_at` (25×`height_at`+`moisture_at`) на каждый чанк только для гейта чащ; брать биом из `_dry_cells`/центра чанка как `ground_decor._chunk_biome` · риск низкий.
- **P1-2** `modules/world/ground_decor.gd:188-202` · цикл до `want*4` попыток (до ~1184), в каждой 3×`height_at` (x,z; x+2; z+2) + `river_mask_at` + `moisture_at` → до ~4000 сэмплов на чанк в `chunk_loaded` (2 чанка/кадр, бюджет 4000 мкс); брать высоту/уклон из HeightMap-сетки чанка или уменьшить множитель попыток · риск средний (вид травы).
- **P1-3** `modules/world/terrain_chunk.gd:226-240` · на 16×16 клеток повторный `Terrain.height_at` (`h_real` :226), хотя `padded` уже посчитан (:51-55); плюс до 256×(`moisture_at`+2 шума `_edge_offset`) на чанк; считать центр клетки средним четырёх вершин `padded` · риск средний (границы биомов/швы).
- **P1-4** `modules/world/ground_decor.gd:5-19` и `modules/world/world_spawner.gd:43-56` · `GRASS_BIOME_DENSITY`/`FLOWER_BIOME_DENSITY` продублированы и **расходятся** (в `ground_decor` есть `"river": 0.7/0.5`); свести к одной константе (напр. в `FloraModels`) · риск низкий.
- **P1-5** `modules/dinosaurs/dino_manager.gd:30-35` и `data/dinosaurs/dinosaurs_data.gd:8-13` · `BIOME_DENSITY_FALLBACK` полностью дублирует `BIOME_DENSITY`; оставить один источник · риск низкий.
- **P2-1** `modules/world/terrain.gd:375-376` · `biome_at_height` всегда считает `moisture_at`, даже когда биом определяется высотой (`water`/`sand`/`snow`/`stone`, `:380-391`); вычислять `m` только в диапазоне `SAND_HEIGHT<h<STONE_HEIGHT` · риск низкий (горячий путь: спавнер, декор, `terrain_chunk`).
- **P2-2** `modules/world/ground_decor.gd:11,12,18` · `"snow": 0.15` недостижимо (`MAX_HEIGHT = 11 < SNOW_HEIGHT = 20`), `"river"` недостижим при `RIVERS_ENABLED=false`; убрать мёртвые ключи (или поднять `MAX_HEIGHT` осознанно) · риск низкий.
- **P2-3** `modules/world/world_spawner.gd:771` · для деревьев (`flora_biome` из `_collect_forests`/`_collect_group` не передан) биом считается повторно `biome_at_height` на каждый узел; передавать `b` в `pt` · риск низкий.
- **P2-4** `autoload/raid_manager.gd:618-655` и `modules/dinosaurs/dino_manager.gd:517-571` · дубль `_random_meadow` (одинаковые 200 попыток, 24–330 м, отсев воды) + `get_tree().get_nodes_in_group("water")` на каждый вызов; вынести общий хелпер, кэшировать water-узлы · риск средний.
- **P2-5** `modules/world/world_spawner.gd:452` и `modules/world/ground_decor.gd:178` · трава ставится двумя системами (собиралка `Grass`/`vine` и декор MultiMesh) по одним моделям — возможны перекрытия и двойной объём узлов; развести по слоям/исключить точку декора рядом с собиралкой · риск средний.

Итого правок: **P0 — 1, P1 — 5, P2 — 5** (все — не применять без решения). Дублей материалов с бликами в проверенных файлах нет (материалы — через `SurfaceTextures.make_matte`/PBR-путь `terrain.gd`), расхождений с `AGENTS.md` по проверенным файлам нет.

## Замеры

Ожидает `--quit-after 1200` (tester): 0 ERROR/0 WARNING, `WorldSpawner 2246–2250 / 81`, `DinoManager 27 / гнёзд 12`. Ориентир плотности — см. таблицу выше.
