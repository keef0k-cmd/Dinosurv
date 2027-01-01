# Состояние ORIGIN — сейчас и дальше

## Этап
- Текущий: **114** — постоянный тест-цепочка `tests/regress_chain.gd/.tscn` (отчёт `docs/audit/114-chain.md` уже есть: 103 строки, 143 предмета, 125 рецептов, 17 профессий, дыры D1–D14).
- Закрыты и закоммичены 106–113 (F5 за пользователем); далее волна J 114–121, волна M 122–130.
- Этап 110 (флора и кусты по биомам): `ground_decor.gd` — третья группа декора `bush` (`BUSH_PER_CHUNK 16`), `_tint_for` — биомный оттенок через `material_override` (`Terrain.grass_color(biome, 0.5)`), таймеры вычитают константы; `data/world/flora_models.gd` — 3 ключа сухой травы `grass_dry_1..3` для `dirt`/`stone`/`sand`.

## Норма тестов
- `regress_data` — **77/77** PASS, `REG91: scenes=57` (не изменилась).
- `regress_world` — 17/17 PASS: `chunks=90 objects=2162 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`.
- Счётчик `regress_data` динамический: 21 статический ассерт + все `.tscn` кроме `tests/`; сцен 57 после удаления `water_source.tscn`.
- `--quit-after 3000`: чанков 81, объектов 2158–2162/2600 (декор), отказов по лимиту 0.

## Сделано (закоммичено)
- `8a81de0` — настройки графики в паузе: пресет «Низко/Средне/Высоко/Своё» + масштаб рендера (`modules/ui/pause_menu.gd`).
- `2b23f6a` — этап 106: `guide_overlay.gd` группа `ending_screen`, `help_panel.gd` без мёртвого `craft`, типы Variant в `campfire.gd:174`/`furnace.gd:101`/`station_prop.gd:175`/`foreign_villages.gd:149`, удалён `modules/world/water_source.tscn`.
- `05f7357` — этап 107: `terrain.gd` `river_water_level` учитывает `river_mask_at` и плавно сходится к земле у берега через `lerpf`.
- `05f7357` — этап 109: `ground_decor.gd` трава 400 / цветы 80 на чанк (было 256/40), ключи `stone`/`sand` у цветов, множитель пресета качества из `user://settings.cfg` с кэшем по mtime, дальнее прореживание `visible_instance_count` 35/55 м по центру чанка, `SETTINGS_PATH` из `UiTheme`, таймеры вычитают константу; `pause_menu.gd` — подписи `craft`/`map`/`mount` в списке управления.
- `b1e9c01` — этап 110: флора и кусты по биомам.
- `5edddbe` — этап 111: `core/scripts/flora_visual.gd` — новая `mesh_for_wind()` (фасад поверх `_geometry` с тем же ключом `_wind_cache`, что `add_tinted`); `ground_decor.gd` — трава/цветы/кусты рисуются шейдером `flora_wind.gdshader` (ветер), `_tint_for` ветвится: `ShaderMaterial` → tint в uniform `albedo_col`, `StandardMaterial3D` → `albedo_color`; `autoload/weather.gd` — `_roll_type()` выбирает погоду взвешенно по биому под игроком (`Terrain.biome_at`, фолбэк на `_host` и на `TYPES`); `data/weather/weather_data.gd` — новый `BIOME_WEIGHTS` на 8 биомов.
- `620bd8d` — этап 112: `autoload/world_clock.gd` (+8/−8) — ночная энергия ambient `0.20→0.26`, минимум энергии солнца `0.12→0.18` (ночью `0.225` при `1.25` днём), ночные палитры светлее и холоднее (`SKY_TOP_NIGHT`, `SKY_HORIZON_NIGHT`, `GROUND_NIGHT`, `AMBIENT_NIGHT`), рассвет теплее (`SUN_DAWN`, `SKY_HORIZON_DAWN`); дневные значения не изменились (ambient `0.42`); `main.tscn`/`Environment`/шейдеры/`project.godot` не тронуты.
- `7abc0c4` — этап 113: `modules/building/campfire.gd` — `CPUParticles3D`-дым (QuadMesh 0.35, billboard-материал через `make_matte`), гаснет с огнём (`emitting = lit`); `modules/village/foreign_village.gd` — два `OmniLight3D` на деревню (`shadow_enabled = false`, range 6), видны только ночью (`WorldClock.is_night()` в `_process`); `data/villages/villages_data.gd` не тронут.
- Push не делался ни разу; HEAD — `7abc0c4`.

## Открыто
- Открыто (долги): отсев травы под кронами деревьев (`ground_decor.gd`); прореживание декора без гистерезиса (мигание на границах 35/55 м); смена пресета качества в паузе действует только на новые чанки; списки клавиш `help_panel.gd` и `pause_menu.gd` расходятся; `SNOW_HEIGHT 20 > MAX_HEIGHT 11` (снега в мире нет); UI 41.4/41.7/41.9–41.11; лицензии ассетов (knife/mammoth — источник не установлен, `goose_1..2.ogg` CC-BY-SA 3.0); `build/Origin.exe` не пересобран; `docs/STATE.md` обновляется вручную.
- Новые долги (111–113, F5): `mesh_for_wind` — копипаста 15 строк `mesh_for` (вынести `_scaled_xform`); возможные ореолы на карточках цветов/кустов от `alpha_to_coverage` при MSAA; ночь после 112 может быть сероватой (`0.26` → вернуть `0.24` по F5), в сумерках ambient `0.36` против `0.30`; дым у костра мелкий (7–16 см); свет деревень только у центра (привязать к `hut_offsets`); распорядок жителей — блуждают случайно, без цели «к костру/к торговцу» (`npc.gd`); сезонов (новой системы) нет.
- Закрыто и в список открытых не входит: «`river_water_level` без маски» (107), «плотность травы/цветов» (109).

## Следующий шаг
- 114 — постоянный тест-цепочка `tests/regress_chain.gd/.tscn` (отчёт `docs/audit/114-chain.md`: 103 строки, 143 предмета, 125 рецептов, 17 профессий, дыры D1–D14).
- Затем 115–121 (XP профессий, `gap>50`, `requires_tool`, дроп по биомам, мёртвые данные, контент) и волна M 122–130 (Steam).
- План — `docs/PLAN.md`, 894 строки, этапы 105–130.
