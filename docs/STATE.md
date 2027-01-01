# Состояние ORIGIN — сейчас и дальше

## Этап
- Текущий: **135** (закоммичен `053ee79`) — дальний ярус леса. Закрыты и закоммичены: 106–113, 116, 131–135 + правки данных (`8c70a4f`, `a2e9c28`).
- `053ee79` (135): новый `modules/world/forest_far.gd` — один `MultiMeshInstance3D` на чанк, конусные кроны, `visibility_range 68/180`, margin 6/12, `VISIBILITY_RANGE_FADE_SELF`, `make_matte`, `cast_shadow` off; `modules/world/world_spawner.gd` — сигналы `chunk_spawned`/`chunk_despawned`, 4 `.emit`, узел `ForestFar` в `_ready`.
- `7c426bd` (134): `core/shaders/terrain.gdshader` — макро-вариация (второй сэмпл albedo и normal ×0.13, hash-шум ±4% по `world_pos.xz`, +2 сэмпла); новый `core/shaders/sky_clouds.gdshader` (3 октавы, палитра 1:1 с `ProceduralSkyMaterial`); `main.tscn` — `Sky` через `ShaderMaterial`; `autoload/world_clock.gd` — `ShaderMaterial` + `set_shader_parameter` (4 цвета неба по времени суток); `modules/world/terrain.gd:525-526` `uv_scale 51.0` / `normal_strength 1.15`.
- `c1515da` (133): `main.tscn` contrast 1.03 / saturation 1.04, `shadow_normal_bias 3.0`, `directional_shadow_max_distance 300.0`; `pause_menu.gd:28` `SHADOW_DISTANCES [0.0, 200.0, 300.0]`.
- `dbd0c6d` (132): окно 1920×1080, анизотропия 4, `use_taa=true`; `pause_menu.gd` — `PRESET_TAA`, `PRESET_RENDER_SCALES [0.75, 1.0, 1.5]`, `RENDER_SCALE_MAX 2.0`, билинейный `scaling_3d_mode`, чекбокс TAA, ключ `taa` в `settings.cfg`.
- `259add9` (131): `ground_decor.gd` LOD 45/70 + гистерезис 39/63, `LOD_INTERVAL 0.2`, мета `lod_tier`; `flora_wind.gdshader` без `alpha_to_coverage`, `fwidth` только при `d < 25`, `fade_start 58 / fade_end 80`; `motion_blur.gd` 0.004/0.15/0.17; `world_gen_config.gd` `LOAD_RADIUS 5`/`UNLOAD_RADIUS 6`; `world_spawner.gd:42` `MAX_OBJECTS 3200`; `camera_rig.tscn` far 420; границы `regress_world.gd`.
- Данные: `8c70a4f` — `per_level 1.0` у `taming`/`dino_keeping`, удалён мёртвый `build_speed_bonus` из навыка `building`; `a2e9c28` — выброс предметов + порядок профессий; `488f2bc` (116) — лут динозавров (`dino_bone`/`dino_hide` у 7 из 8 видов, `dino_tooth` у raptor/tyrannosaurus, `dino_feather` у pteranodon); `921186d` — `SNOW_HEIGHT 20 → 11`, `STONE_HEIGHT 10 → 8`, границы `regress_world.gd` (`objects_lo 2730/2610`); `534ecff` — отчёт `docs/audit/134-dead-recipes.md` (мертвы 2 из 128: `dye` и скрытый `house_plot`).

## Норма тестов
- `--import` — 0 ERROR / 0 WARNING; `--quit-after 300` — 0/0.
- `regress_data` — **77/77 PASS**, `REG91: scenes=57`.
- `regress_chain` — **11/11 PASS**, `CHAIN: asserts=11`.
- `regress_world` — **17/17 PASS**: `chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`.
- Счётчики контента: 143 предмета, 128 рецептов (+1 скрытый `house_plot`), 17 профессий, 13 навыков, 9 существ, 16 НПС, 6 деревень, 6 рас, 33 квеста, 4 эпохи, 17 построек, 59 `.tscn`.

## Не проверено / долги
- `camera_rig.gd:80` ставит `camera.far = 1400.0` в `_ready`, перебивая `far = 420` из `camera_rig.tscn`.
- У деревьев `flora_key` пустой (лес спавнится с `flora_prefix = ""`) — дальний ярус работает по фолбэку.
- `visibility_range_fade_mode = SELF` не проверен в живом рендере (headless шейдеры/видимость не считает).
- Нет тестов на небо/свет (`world_clock`) — проверка только F5.
- Локальный bare-remote `C:\Games\Origin\ORIGIN-origin.git` создан, `git push -u origin main` выполнен; GitHub-репозитория нет.
- В `.opencode/agents/coder.md` разрешён `git push` (форс остался запрещён).
- Старое, не закрыто: `build/Origin.exe` не пересобран; лицензии ассетов (knife/mammoth — источник не установлен, `goose_1..2.ogg` CC-BY-SA 3.0); сезонов (новой системы) нет; UI 41.4/41.7/41.9–41.11.
- Открытый вопрос: grep даёт 129 вхождений `"id":` в `data/recipes/recipes_data.gd` при норме 128 рецептов (129-я — скрытый `house_plot`).

## Следующий шаг
- Этап **121** — пересборка `Origin.exe`.
- Далее: 117 → 118 (подключить `elder`/эпохи) → 119 → 120; затем сезоны, верхние рецепты 250–300, аудит/чистка `fiber`/`leaf`/`seaweed`/`shell`/`chicken_coop` и привязка `dye`.
- Переключатели: `PEACEFUL_TESTING = true`, `VILLAGES_ENABLED = true`, `RIVERS_ENABLED = true`.
- План — `docs/PLAN.md`.
