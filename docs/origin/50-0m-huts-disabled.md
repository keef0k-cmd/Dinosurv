Источник: PROJECT_ORIGIN.md, строки 150–170

## 0m. ЭТАП: домики временно убраны (26.12.2026)

- **Хижины не строятся** (`modules/village/village.gd`): `@export var huts_enabled: bool = false`.
  При выключенном флаге `_build_huts`/`_add_hut` ничего не создают; `_apply_growth_plan` не
  добавляет хижины (станции и жители по эпохам остались); `get_total_beds() = 0`,
  `can_accept_settler()` и `can_build_house_at()` → false; `ignite_hut` без хижин → false
  (осада без пожара), `build_house_at` → false; `_restore_settlers` не возвращает поселенцев;
  старые сохранения с `huts` грузятся, но хижины не достраиваются.
  Чтобы вернуть дома — поставить `huts_enabled = true` и снять `"hidden": true` у `house_plot`.
- **Рецепт «Проект дома» скрыт**: в `data/recipes/recipes_data.gd` у `house_plot` поле
  `"hidden": true`; `autoload/recipe_db.gd::_load_recipes` пропускает рецепты с `hidden`
  (они не попадают ни в `get_all`, ни в окна, ни в крафт). Рецептов теперь **110**.
- **Игрок** (`modules/player/player.gd`): `_huts_available()` (смотрит `village.huts_enabled`);
  `_place_house_project` при недоступных домах пишет «Дома пока недоступны» и отменяет установку;
  призрак `house_plot` не подсвечивается зелёным.
- **HUD** (`modules/ui/hud.gd`): строка деревни без «жилищ/мест» —
  «Деревня · жителей племени: N · на складе: M · День … · время · день».
- Проверка: headless (ERR пусто, рецептов 110), временный `_check_tmp` (удалён, 13/13):
  `house_plot` скрыт, все 110 рецептов, мастерская на месте, хижин 0, мест 0, дом не поставить,
  поджечь нечего, поселенцы не приходят, старый сейв с хижинами не восстанавливает их.

