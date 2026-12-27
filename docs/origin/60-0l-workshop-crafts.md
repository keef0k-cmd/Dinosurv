Источник: PROJECT_ORIGIN.md, строки 171–191

## 0l. ЭТАП: мастерская рано, все 8 ремёсел сразу (26.12.2026)

- **Мастерская рано** (`data/recipes/recipes_data.gd`, рецепт `workshop`): `era "tribal"`,
  `profession "carpentry"`, `prof_skill 40`, входы `plank 6 / wood 4 / rope 3` (без железа),
  станция `workbench`, `requires_skills {"building": 2}`, `xp {"building": 22.0}`,
  `work_steps 7`, `difficulty 1.2`. При плотницком деле 1 рецепт закрыт («Плотницкое дело 40»),
  при 40 — упирается в «Строительство (ур. 2)».
- **Все 8 ремёсел изучены с начала игры** (`autoload/profession_db.gd`): `MAX_ACTIVE` убран,
  `_learn_all_crafts()` вызывается в `_ready` (после загрузки данных), в `load_save_data`
  (старые сейвы: 1–2 ремесла + остальные с навыком 1) и в `reset()`; порядок `_learned` —
  как в данных; `get_free_slots()` → 0; `get_learn_reason` для ремесла: «Уже изучено» или пусто.
  Лог: `ProfessionDB: загружено профессий: 14 (все ремёсла изучены с начала игры)`.
- **Вкладки станций всегда открыты** (`autoload/recipe_db.gd::get_station_tabs`): параметр
  `_learned_ids` оставлен для совместимости, `locked` всегда false, без пометки «(не изучено)».
- **Диалог** (`modules/ui/dialog_panel.gd`): блок «Профессии» (Обучиться/Забыть) выключен
  константой `TRAINING_ENABLED = false` — поля `_train_*` не создаются, `_refresh_training`
  сразу выходит; блок «Передать знание» (житель учится у игрока) остался.
- **Окно навыков** (`modules/ui/skills_panel.gd`): «Все ремёсла изучены (8 из 8)»; карточки
  профессий без «не изучено»/«Мастер: …».
- Проверка: headless (ERR пусто, 111 рецептов), временный `_check_tmp` (удалён, 12/12).

