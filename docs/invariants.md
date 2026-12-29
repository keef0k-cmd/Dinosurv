# Инварианты ORIGIN (полный текст — `docs/origin/240-6-code-notes.md`)

1. В `.tscn` не писать комментарии вообще.
2. Не называть функции `get_name`, `get_path`, `get_class`, `get_parent`.
3. Поворачивать только `Visual`, не `Actor`.
4. Данные — в GDScript-словарях `data/*/*.gd`, не в `.tres`; новый контент — строками.
5. Сцены тонкие: корневой узел + скрипт, геометрия в `_ready()`.
6. Тернарный оператор только `a if cond else b`.
7. Поля, нужные в `_ready()`, задавать ДО `add_child()`.
8. В `main.tscn` не дублировать `ext_resource` с одним путём под разными id.
9. Бликов нет: `SurfaceTextures.make_matte(mat)`; в `.tscn` — `specular_mode = 2`, `metallic_specular = 0.0`, `roughness = 1.0`. Не возвращать `reflected_light_source = 2`, `tonemap_mode = 2`. Исключение: море — лёгкий блеск (`water_specular 0.12`, `reflection_strength 0.85`, `specular_schlick_ggx` в `sea.gdshader`), река — `0.55/0.12` при `RIVERS_ENABLED=false`; остальное — только мат (`make_matte`).
10. Отступы — табы; менять минимум строк, работающее не переписывать.
11. Новый `class_name` → сначала `--import`, иначе `Parse Error: Could not find type`.
12. Скриншоты не делать; проверять только headless и `_check_tmp.*` (потом удалять вместе с `.uid`).
13. Автозагрузки: порядок в `project.godot` важен, регистр критичен.
14. `PEACEFUL_TESTING = true` в `autoload/game_rules.gd`; логику осады не перерабатывать без слова пользователя.
15. Спорное решается по умолчанию; уточнять только баланс (цены, множители рас, скорость роста деревень) и F5.
16. Проверка: `--headless --quit-after 300` (путь проекта — в AGENTS.md); тест `res://_check_tmp.tscn`; импорт `--import`.
