# Состояние ORIGIN — сейчас и дальше

## Этап
- Текущий: **110 — флора и кусты по биомам** (в работе, F5 не проверено).
- `modules/world/ground_decor.gd` — третья группа декора `bush`: `BUSH_PER_CHUNK 16`, только `bush_plant_1`/`flower_bush_plant_2`/`flower_bush_petals_1`.
- `_tint_for` — биомный оттенок травы декора через `material_override` (`Terrain.grass_color(biome, 0.5)`), таймеры вычитают константы.
- Доделывается: 3 ключа сухой травы `grass_dry_1..3` из `res://assets/models/flora/grass/Free Pack - Stylized Grass.fbx` для биомов `dirt`/`stone`/`sand`.

## Норма тестов
- `regress_data` — **77/77** PASS, `REG91: scenes=57`.
- `regress_world` — 17/17 PASS: `chunks=90 objects=2162 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`.
- Счётчик `regress_data` динамический: 21 статический ассерт + все `.tscn` кроме `tests/`; сцен 57 после удаления `water_source.tscn`.

## Сделано (закоммичено)
- `8a81de0` — настройки графики в паузе: пресет «Низко/Средне/Высоко/Своё» + масштаб рендера (`modules/ui/pause_menu.gd`).
- `2b23f6a` — этап 106: `guide_overlay.gd` группа `ending_screen`, `help_panel.gd` без мёртвого `craft`, типы Variant в `campfire.gd:174`/`furnace.gd:101`/`station_prop.gd:175`/`foreign_villages.gd:149`, удалён `modules/world/water_source.tscn`.
- `05f7357` — этап 107: `terrain.gd` `river_water_level` учитывает `river_mask_at` и плавно сходится к земле у берега через `lerpf`.
- `05f7357` — этап 109: `ground_decor.gd` трава 400 / цветы 80 на чанк (было 256/40), ключи `stone`/`sand` у цветов, множитель пресета качества из `user://settings.cfg` с кэшем по mtime, дальнее прореживание `visible_instance_count` 35/55 м по центру чанка, `SETTINGS_PATH` из `UiTheme`, таймеры вычитают константу; `pause_menu.gd` — подписи `craft`/`map`/`mount` в списке управления.
- Push не делался ни разу; HEAD — `05f7357`.

## Открыто
- Отсев травы под кронами деревьев (`ground_decor.gd`).
- Прореживание декора без гистерезиса — мигание на границах 35/55 м.
- Смена пресета качества в паузе действует только на новые чанки.
- Списки клавиш `help_panel.gd` и `pause_menu.gd` расходятся.
- `SNOW_HEIGHT 20 > MAX_HEIGHT 11` — снега в мире нет.
- UI 41.4/41.7/41.9–41.11.
- Лицензии ассетов (knife/mammoth — источник не установлен, `goose_1..2.ogg` CC-BY-SA 3.0).
- `build/Origin.exe` не пересобран после коммитов.
- `docs/STATE.md` обновляется вручную.
- Закрыто и в список открытых не входит: «`river_water_level` без маски» (107), «плотность травы/цветов» (109).

## Следующий шаг
- После 110: 111 (ветер для декора `flora_wind.gdshader` + биомная погода) → 112 (палитра и ночь) → 113 (деревни).
- Затем волна J 114–121 (данные и контент), волна M 122–130 (Steam-хайп).
- План — `docs/PLAN.md`, 894 строки, этапы 105–130.
