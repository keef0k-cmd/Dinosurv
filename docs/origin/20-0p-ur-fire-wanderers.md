Источник: PROJECT_ORIGIN.md, строки 46–96

## 0p. ЭТАП: Ур учит огонь + редкие путники (26.12.2026)

- **Ур учит огонь** (`modules/npc/npc.gd`):
  - константы `CAMPFIRE_SCENE`, `CAMPFIRE_BUILD_DELAY = 2.0`, `CAMPFIRE_BUILT_FUEL_FACTOR = 0.75`;
  - поля `_make_campfire_timer = -1.0`, `taught_fire = false`;
  - `is_making_campfire()`, `knows_fire()` (учили или уже в племени и живёт в деревне),
    `order_make_campfire()` (ставит `taught_fire = true`, таймер 2 с, закрывает диалог);
  - `_build_taught_campfire()` (из `_physics_process`): ставит `campfire.tscn` в 1.8 м от жителя
    в сторону от его дома, `origin_dynamic` + `origin_scene_path`, `fuel = max_fuel * 0.75`,
    `lit = true`, `_update_visual()`, `Events.campfire_lit.emit(fire)` → `ColonyManager` поднимает
    колонию (костёр заменяется костром деревни как обычно);
  - в сохранении НПС: `taught_fire`, `fears_fire`, `wanderer`, `resident`; при загрузке
    фракция/занятие/группы (`npc_<фракция>`, `wanderer`, `village_resident`) восстанавливаются.
- **Диалог** (`modules/ui/dialog_panel.gd`): новый блок «Огонь и путники» (`_special_title`,
  `_special_box`, `_special_hint`, `_refresh_special()`):
  - для Ура на этапе `FRIEND` (друг колонии, ещё не знает огня) — кнопка
    «Научить добывать огонь (4 палочек + 2 древесины)»: выключена, если ресурсов не хватает;
    по нажатию списывает 4 палочки и 2 древесины (`FIRE_STICKS`/`FIRE_WOOD`),
    `npc.order_make_campfire()`, `Events.fire_taught.emit(npc)`, закрывает окно;
  - для путника (`wanderer`) — кнопки «Принять в племя» (`npc.join_tribe()`) и «Отпустить»
    (`npc.queue_free()`).
- **События/задания**: `autoload/events.gd` — `signal fire_taught(npc: Node)`;
  `data/quests/quests_data.gd` — q16_first_fire теперь два условия: `teach_fire`
  («Научить жителя добывать огонь») и `colony_fire` («Разжечь первый костёр колонии»),
  тексты q16 обновлены под обучение огню; `autoload/quest_manager.gd` — `Events.fire_taught.connect`,
  тип `teach_fire` в `_normalize` и `_default_objective_text`, `_on_fire_taught` →
  `_advance_matching("teach_fire", "", "")`.
- **Подсказка** (`autoload/colony_manager.gd`, `Stage.FRIEND`): «Друг найден! Научите его добывать
  огонь (ПКМ по Уру: палочки 4 + древесина 2) — он сам сложит костёр. Или поставьте свой
  (Tab → Крафт, B) и разожгите (ПКМ)».
- **Путник → в племя** (`modules/npc/npc.gd::join_tribe()`): снимает `npc_<старая>` и `wanderer`,
  `faction = "tribe"`, `job = "gatherer"`, `fears_fire = false`, отношение не ниже 20, группы
  `npc_tribe`/`npc`/`village_resident`, дом в 3.5 м от костра деревни, конец диалога.
  Пока путник в группе `wanderer`, `_pick_activity` ничего не начинает, а в `IDLE` он стоит
  у огня и смотрит на него.
- **Редкие путники** (`modules/village/village.gd`): экспорт `wanderer_every_days = 2`,
  `wanderer_chance = 0.6`, `wanderer_names`; `_process_wanderer()` (только при горящем костре
  деревни, не ночью, раз в N дней, шанс, не больше одного), `_has_wanderer()`, `spawn_wanderer()`
  (`npc_id = caveman_wary`, `faction = strangers`, `fears_fire = true`, `job = idle`, имя из списка
  без повторов, в 8.6 м от центра, группа `wanderer`, `origin_dynamic` + `origin_scene_path`,
  уведомление), `_pick_wanderer_name()`; счётчики `wanderer_day`/`wanderer_index` в сохранении
  деревни.
- Проверка: headless (ERR 0 байт, 110 рецептов, 24 задания, мирный режим), временный `_check_tmp`
  (удалён, 74/74): Ур→FRIEND, подсказка, q16 (teach_fire + colony_fire), кнопка обучения
  (вкл/выкл по ресурсам), списание 4 палочек + 2 дерева, `taught_fire`, костёр `TaughtCampfire`
  (0.75 топлива, метки, зажжён, сигнал `campfire_lit`), колония и q16 готово, сохранение НПС,
  путник (чужие, боится огня, 8.6 м от костра, ждёт на месте, не размножается, dynamic),
  «Принять в племя» (племя, gatherer, не боится огня, отношение ≥ 20, 3.5 м от костра),
  «Отпустить» (удалён), второй путник после принятия, счётчики в сохранении деревни.
  В игре F5 пока не проверялось.

