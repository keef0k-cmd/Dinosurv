Источник: PROJECT_ORIGIN.md, строки 192–240

## 0k. ЭТАП: ESC-меню, новый мир, чистый HUD, без кулака-кубика (26.12.2026)

- **Кулак-кубик убран.** `modules/player/player.gd::_fill_viewmodel` больше не рисует кубик кожи,
  когда в руке ничего нет: показывается только оружие (модель грубого топора или примитив).
- **HUD без лишних надписей** (`modules/ui/hud.gd`, `hud.tscn`): удалены счётчики слева сверху
  (`CounterLabel` — «Монета: 25», «Грубый топор 40/40», «Навыки: …»), строка подсказок управления
  внизу, «Эпоха: …» и прогресс эпохи справа сверху. Связи `inventory_changed` у HUD больше нет.
  Оставлено: строка деревни/колонии/времени (справа сверху, `offset_top = 14`), подсказка задания
  (слева, `offset_top = 60`), тревога осады, кремовая панель полос «Здоровье/Голод/Жажда/Тепло»,
  подсказка взаимодействия и сообщения (в т.ч. «Навык повышен», «Новая эпоха»).
- **ESC-меню** (`modules/ui/pause_menu.gd`, `.tscn`, `class_name PauseMenu`, в `main.tscn` узел
  `PauseMenu`, CanvasLayer `layer = 30`, группа `pause_menu`). Открывается по `ui_cancel`, только
  если камера не в UI-режиме, не открыто другое окно (`crafting_menu`, `skills_panel`, `quest_panel`,
  `dialog_panel`, `trade_panel`, `storage_panel`) и игрок не ставит постройку (`player._placing`).
  Пока открыто — `rig.hold_ui(self)`; закрытие по Esc или «Продолжить» — `release_ui`.
  Другие окна (`inventory_panel`, `skills_panel`, `quest_panel`) при своей проверке «не открываться
  поверх» учитывают группу `pause_menu`; инвентарь (`InventoryPanel`, класс без группы) дополнительно
  проверяется через проверку `rig.is_ui_mode()`.
- **Настройки в меню** (живые ползунки, применяются сразу и сохраняются в `user://settings.cfg`,
  при старте мира применяются в `call_deferred("_apply_to_rig")`): «Чувствительность мыши»
  (`CameraRig.mouse_sensitivity`, 0.0006…0.006, шаг 0.0002, показ «×1.0» от 0.0022),
  «Обзор (FOV)» (`camera_fov`, 55…100°), «Громкость» (0…100%, `AudioServer` шина Master, 0 —
  mute, иначе `linear_to_db(volume/100)`; звуков пока нет), «Инверсия обзора по Y» (`invert_y`,
  кнопка «Вкл/Выкл»).
- **Кнопки меню:** «Продолжить», «Сохранить» (`SaveManager.save_game(1)`, отчёт в строке статуса),
  «Выйти из мира» (сброс автозагрузок → `get_tree().reload_current_scene()`, т.е. новый мир
  с нуля; файл сохранения в слоте 1 не трогается), «Выйти из игры» (`get_tree().quit()`).
- **Сброс для нового мира** (методы `reset_for_new_world()`):
  - `autoload/world_clock.gd` — день 1, время `start_hour` (08:00), `_sun/_env/_sky_mat = null`,
    `_binding = false`; `_apply_lighting` теперь сам забывает освобождённые `_sun/_env` и
    перепривязывается к новой сцене (`_bind_scene`);
  - `autoload/raid_manager.gd` — снимает налётчиков, `_raid_index/_siege_index = 0`,
    `_next_raid_day = first_raid_day`, `_next_siege_day = first_siege_day`, счётчики/таймеры 0;
  - `autoload/quest_manager.gd` — `_active/_completed/_progress` пусто, `quest_progress.emit("")`;
  - `autoload/colony_manager.gd` — убирает «спящих» жителей (`_dormant_npcs`), `_dormant_village/
    _friend = null`, `_world_prepared = false`, `_loaded_from_save = false`, `_stage = ALONE`,
    `_center = 0`, запоминает старую сцену (`_old_scene`) и заново запускает `_begin_new_game`;
    `_begin_new_game` ждёт сцену с `World`, отличную от `_old_scene` (освобождённая старая сцена
    не считается), затем `_prepare_world` + `_spawn_friend` + стартовые сообщения;
  - `ProfessionDB.reset()`, `EpochManager.reset()` — как раньше.
  `Events.game_loaded` при новом мире не эмитится.
- **Проверка:** `--import` (ERR пусто), headless `--quit-after 150` (ERR пусто, лог штатный),
  временный `_check_tmp` (удалён, 32/32): HUD без `CounterLabel`/эпохи, Esc открывает/закрывает
  меню, мышь свободна в меню и возвращается после, при открытом инвентаре Esc закрывает инвентарь
  и не открывает меню, чувствительность/FOV/инверсия применяются и возвращаются, «Выйти из мира»
  перезапускает сцену: день 1, ~08:00, задания/профессии пусты, колония ALONE, Ур один в лесу,
  деревня снова спрятана, солнце нового мира найдено, Esc-меню нового мира закрыто, обзор в игре.
  В игре пользователем (F5) пока не проверено.

