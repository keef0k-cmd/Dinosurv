# План: иконки и 3D-модели на все предметы (этапы 136–137)

Ставить после этапа 121 (пересборка exe — уже с новыми иконками/моделями). Источник: запрос пользователя «подбери цветные качественные иконки модели 3д итемы на все предметы которые есть в игре все ссылки оставь в плане» (01.01.2027).

## Ссылки

**Иконки (PNG, 2D):**
- Kenney Game Icons — https://kenney.nl/assets/game-icons — CC0, 425 PNG, ~1 МБ
- Kenney Game Icons Expansion — https://kenney.nl/assets/game-icons-expansion — CC0, 790 PNG, ~1,92 МБ
- Kenney Generic Items — https://kenney.nl/assets/generic-items — CC0, 330 PNG, ~2,17 МБ
- (уже в проекте) Kenney Retro Fantasy Kit — https://kenney.nl/assets/retro-fantasy-kit — CC0, 105 `.glb`
- Kenney Survival Kit — https://kenney.nl/assets/survival-kit — CC0 (скачивание не проверялось)
- Kenney Fantasy Town Kit — https://kenney.nl/assets/fantasy-town-kit — CC0 (скачивание не проверялось)
- Kenney Castle Kit — https://kenney.nl/assets/castle-kit — CC0 (скачивание не проверялось)
- Kenney Pattern Pack — https://kenney.nl/assets/pattern-pack — CC0, 171 PNG 256×256, бесшовно

**Текстуры (CC0):**
- ambientCG, лицензия https://docs.ambientcg.com/license/ — прямые ссылки вида `https://ambientcg.com/get?file=Grass005_1K-JPG.zip` (проверены Grass005, Rock030, Bark001, Ground068 — 1K JPG); 2K: `..._2K-JPG.zip`

**3D-модели (добор, CC0):**
- poly.pizza (фильтр CC0) — https://poly.pizza
- OpenGameArt (CC0) — https://opengameart.org
- Quaternius (CC0) — https://quaternius.com
- KayKit Medieval Builder Pack (CC0) — itch.io/GitHub (точный URL уточнить при скачивании)

**Шейдеры/стиль (лицензия по каждому):**
- godotshaders.com, лицензии https://godotshaders.com/license/
- MIT-репозиторий https://github.com/Lnnnnnnl/godot-ghibli-watercolor-grass

## Шаг 0. Разведка (scout, код не меняется)
Files: `data/items/items_data.gd`, `modules/ui/ui_theme.gd`, `assets/ui/icons/`, `assets/models/`.
What to do: подтвердить факты — `ui_theme.gd:14` `ICON_DIR`, `:419` `item_icon` → `assets/ui/icons/<id>.png`, иначе `_make_stub_icon` `:458`; поля `"icon"` в `items_data.gd` нет — связь по имени файла = id. Сейчас PNG 142 из 143, нет `skinning_knife` (`items_data.gd:256`). Визуалы в мире: `dropped_item.gd:84-88` — билборд-иконка (не модель); `weapon_visual.gd:17-24` — 7 kind → 7 `.glb` (+`axe_low.fbx` :26); `station_prop.gd:15-22` — 7 станций → `.glb` (loom — примитив); `build_piece.gd:9-66` — `MODEL_SETS` storehouse/forge/tower; `resource_node.gd:412` — `_build_rock_model` только stone/iron_ore; `player.gd:491,507,537` — в руках `WeaponVisual.build(item_id, …)` для tool с `weapon_class != ""`.
Группы (143 id): currency 1, resource ~47 (`items_data.gd:30-118`), placeable ~36 (`:122-221`), upgrade 2, tool/weapon ~24 (`:237-322`), food ~14 (`:327-359`), armor/cloth ~20 (`:365-465`), jewelry 4 (`:471-487`).
How to check: отчёт «путь:строка — что», список id без PNG, список id с/без 3D-визуала.
Do not touch: код, ассеты, `docs/*`.
Done when: списки зафиксированы в шапке этого файла.

## Этап 136. Иконки на все 143 предмета (depends 0; шаг 0)
Files: `assets/ui/icons/*.png` + `.import`, `assets/ui/icons/README.txt`, `modules/ui/ui_theme.gd` (только при необходимости).
What to do:
1. Скачать Kenney Game Icons / Game Icons Expansion / Generic Items в `Temp\opencode\icons_src\` (не в проект), сверить `License.txt` (CC0).
2. Шаг A: закрыть дыру `skinning_knife` — из Kenney или процедурно в стиле остальных; id не менять.
3. Шаг B (по слову пользователя): заменить все 142 PNG 64×64 на цветные иконки Kenney 64×64 (ресайз + прозрачный фон, единая палитра), пачками: tools/weapons + armor/cloth + jewelry → resource/food/placeable.
4. Имена файлов = id предмета; каждый PNG — 64×64 RGBA, `.import` рядом (как у существующих).
5. `assets/ui/icons/README.txt` — источники (URL выше, CC0, Kenney).
How to check: `--import` 0/0; `--quit-after 300` 0/0; `regress_data` 77/77 + `REG91: scenes=57`; `_check_tmp`: все 143 id имеют PNG 64×64, `UiTheme.item_icon(id)` не даёт заглушку; ручной F5 (инвентарь/хотбар/крафт/дроп).
Do not touch: `items_data.gd` id/цены, API `item_icon`, `assets/ui/cozy/*`, `weapon_visual.gd`, `dropped_item.gd`.
Done when: 143/143 PNG, заглушек 0, тесты PASS, лицензии в `README.txt`.

## Этап 137. 3D-модели предметов (depends 136)
Files: `assets/models/items/` (новый каталог), `assets/models/SOURCES.txt`, `modules/items/dropped_item.gd`, `core/scripts/weapon_visual.gd`, `modules/building/station_prop.gd`, `modules/build/build_piece.gd`, `modules/resources/resource_node.gd`.
What to do:
- A. Дроп на земле (`dropped_item.gd:84-88` — билборд): перевести на 3D; хелпер по образцу `core/scripts/flora_visual.gd:10-46` (кэш сцен) + `station_prop.gd:596-621` (`ResourceLoader.exists` → `load` → `instantiate` → `find_children("MeshInstance3D")` → `get_active_material` → `duplicate()` → `SurfaceTextures.make_matte` → `set_surface_override_material`).
- B. В руках (`weapon_visual.gd`): уже 7 `.glb` + `axe_low.fbx`; добрать недостающие (`stone_knife`, `skinning_knife`, `crude_axe` — по списку шага 0), `MODEL_FILES` без смены API.
- C. Станции/постройки: 7 станций и `MODEL_SETS` уже есть; добрать Survival/Fantasy Town/Castle Kit или KayKit по решению пользователя; `loom` — примитив.
- D. Ресурсы в мире: `_build_rock_model` уже для stone/iron_ore; при желании — ветки/руда/факелы.
- Материалы/масштаб: только `make_matte`; масштаб по `_model_bounds` AABB, низ на y=0, pivot по центру (Kenney); внешние текстуры — `Textures/` рядом с `.glb`; `.import` после `--import`.
- Вес: `export_presets.cfg:11` `export_filter="all_resources"` — всё попадёт в exe (217 МБ); новые `.glb` лёгкие (Low-poly Kenney), неиспользуемое удалять.
- Источники: `assets/models/SOURCES.txt` формат «файл — URL — автор, CC0/CC-BY»; `assets/ui/icons/README.txt` — как есть.
How to check: `--import` 0/0; `--quit-after 300` 0/0; `regress_data` 77/77; `regress_chain` 11/11 + `CHAIN: asserts=11`; `regress_world` 17/17 + `REG91W: chunks=132 objects=2880 dinos=27 nests=6 epo saves=10/10 orphans=0`; `_check_tmp`; ручной F5.
Do not touch: `RaidManager`/осаду, `PEACEFUL_TESTING`, `data/villages/villages_data.gd`, море/`Environment`, `tonemap_mode=2`, `reflected_light_source=2`, `pbr_strength 0.85`, `sea_reflection.gd:18-20`, `camera_rig.gd`, `project.godot` порядок автозагрузок, `height_at`, бюджеты (`MAX_OBJECTS`, `SPAWN_BUDGET_US`…), `AGENTS.md` и `export_presets.cfg` в коммиты, `data/items/items_data.gd` id/цены.
Done when: группы A–C на моделях, тесты PASS, лицензии записаны, `Origin.exe` пересобран (121) и проверен.

## Риски
- Лицензии: CC0 свободно; CC-BY — только с атрибуцией в `SOURCES.txt`/`CREDITS.md`; MIT — текст лицензии рядом. Сомнительные архивы не брать.
- `.glb` с внешними текстурами без папки `Textures/` рендерятся серыми — проверять `_check_tmp`.
- Pivot/масштаб Kenney: центр по XZ, низ y=0, сетка 1.0 — не подгонять `scale` вручную, только через `_model_bounds`.
- Вес exe: новые модели/иконки суммарно ≤ +5–10 МБ.
- Иконки: замена 142 PNG — только одним набором и одним ресайзом, иначе разнобой палитры.
- Имена файлов = id: не переименовывать, регистр критичен.
