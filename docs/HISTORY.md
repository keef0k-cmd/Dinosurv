# PROJECT: ORIGIN — история и состояние

**Проект:** `C:\Games\Origin\origin` · **Godot:** 4.7.2.stable (RU) · **Git:** `C:\Program Files\Git\cmd\git.exe` (в PATH нет)
**Актуальное состояние и следующий шаг:** `docs/STATE.md`. Правила для агента — раздел 6 этого файла.
**Документ:** история этапов + механики + правила кода + проверка. Обновлён 27.12.2026.
**Порядок ведения:** `docs/STATE.md` — живой (этап, F5, переключатели, следующий шаг, очередь) и обновляется каждым этапом; этот файл — история (новые разделы сверху), механики и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q (новое туда не пишется).

## Текущие переключатели (влияют на чтение кода)

| Что | Где | Значение | Как вернуть |
|---|---|---|---|
| Мирный режим | `autoload/game_rules.gd` | `PEACEFUL_TESTING = true` | `false` |
| Хижины не строятся | `modules/village/village.gd` | `@export huts_enabled = false` | `true` + снять `"hidden"` у `house_plot` |
| «Проект дома» скрыт | `data/recipes/recipes_data.gd` | `"hidden": true` | убрать поле |
| Обучение у мастеров | `modules/ui/dialog_panel.gd` | `TRAINING_ENABLED = false` | `true` |
| Все 8 ремёсел сразу | `autoload/profession_db.gd` | `_learn_all_crafts()` в `_ready` | убрать вызов, вернуть `MAX_ACTIVE` |

Последний этап — **0x** (иконки крафтов, компактные окна по вьюпорту, папки звуков/иконок:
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
навыков 9, профессий 14, зверей 9, видов НПС 14, чужих деревень 4, объектов мира 6950.

---

# 1. История этапов (новые сверху)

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