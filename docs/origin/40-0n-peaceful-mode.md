Источник: PROJECT_ORIGIN.md, строки 124–149

## 0n. ЭТАП: мирный режим PEACEFUL_TESTING (26.12.2026)

- **Правила игры** — новый автозагрузчик `autoload/game_rules.gd` (в `project.godot`
  `[autoload]` сразу после `Events`): `const PEACEFUL_TESTING: bool = true`,
  `is_peaceful()`, `is_quest_blocked(id)`; список `PEACEFUL_BLOCKED_QUESTS`:
  `q10_raid`, `q13_night_hunt`, `q14_mammoth`, `q24_siege`. Выключить режим —
  поставить `PEACEFUL_TESTING = false`.
- **Жители** (`modules/npc/npc.gd`): `is_hostile_now()` в мирном режиме → false
  (никакой агрессии, дикари не нападают сами); `_find_raid_victim()` → null
  (налётчики не ищут жертв); `_nearest_raid_enemy()` → null (жители не бросаются в бой);
  `_pick_hut_to_burn()` → null (поджигатели из ручной осады ничего не жгут).
- **Звери** (`modules/creatures/creature.gd`): `_is_hostile_now()` → false в мирном режиме;
  группа `hostile_creature`/`friendly_creature`, погоня/атака, реакция на удар — по нему.
  Волк, кабан, медведь ведут себя как мирные (убегают, но не бьют).
- **Налёты и осады** (`autoload/raid_manager.gd`): `_check_schedule()` и
  `_check_siege_schedule()` выходят сразу; ручные `start_raid()`/`start_siege()` остаются
  (но налётчики мирные, поджигатели без цели). Лог:
  `RaidManager: мирный режим — налёты и осады по расписанию выключены`.
- **Задания** (`autoload/quest_manager.gd`): `_is_peaceful_blocked(id)`; в
  `are_requirements_met` → false (не взять), `get_lock_reason` → «Недоступно в мирном
  режиме», `is_quest_ready` → false (не сдать), `_inc` не увеличивает прогресс.
- Проверка: headless (ERR пусто, 110 рецептов, лог мирного режима), временный `_check_tmp`
  (удалён, 34/34): GameRules активен, дикарь не нападает, налётчик не ищет жертв, волк мирный,
  расписания ничего не начинают, ручной `start_raid` работает, задания q10/q13/q14/q24
  не взять/не сдать/не выполнить, q16 не закрыт.

