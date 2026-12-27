# PROJECT: ORIGIN — правила для агента

Проект: `C:\Games\Origin\origin` · Godot 4.7.2 (RU) · Git: `C:\Program Files\Git\cmd\git.exe`

**Перед работой прочитай `docs/STATE.md`.** Это единственный файл состояния — этап, что не проверено,
следующий шаг. `docs/HISTORY.md` — история этапов, читать только по прямому запросу.

## Делегирование
- `brain` (Opus) — план, архитектура, сложный баг, ревью этапа. Файлы не правит.
  Зови, когда решение неочевидно; в задаче перечисли файлы и вопрос.
- `coder` (DeepSeek Flash) — только небольшие файлы: `data/*/*.gd`, короткие вставки
  (1–2 якоря), временные автотесты `_check_tmp`. Задачу формулируй по якорям
  (имя функции/строки), номера строк не указывай — они устаревают.
- `coder-hard` (DeepSeek Pro) — ОБЯЗАТЕЛЬНО для `npc.gd`, `economy.gd`, `save_manager.gd`,
  `trade_panel.gd`, `pause_menu.gd`, `village.gd`, `foreign_village.gd` и любых правок
  с 3+ якорями в одном файле.
- `optimizer` (DeepSeek Pro) — аудит производительности и правил. Только отчёт списком;
  правки по его пунктам применяет `coder-hard`.
- Сам (DeepSeek Pro) делаешь: правки 2–5 файлов по готовому плану, запуск headless,
  разбор лога, склейку результата и коммит.
- `.tscn`, новые `class_name`, автозагрузки, порядок инициализации — сам или через `brain`,
  не через `coder`.
- Сабагенту не отдавай чтение `docs/HISTORY.md` и старых PROMPT-файлов.
- Если сабагент вернул «не смог / недоступно / не хватает прав» — не переделывай сам,
  сообщи пользователю.

## Порядок работы
- Один этап — один коммит, без отдельного подтверждения пользователя.
- Спорные мелочи решаются по умолчанию; уточнять только баланс (цены, множители рас,
  скорость роста деревень) и F5.
- Временные автотесты `_check_tmp.*` пишет сам агент (не через `coder`): так проще
  переписать проверку по факту. Удалять вместе с `.uid`.
- `AGENTS.md` и `export_presets.cfg` — untracked, в коммиты не попадают.

## Инструмент opencode_models
- Без нужды не вызывай: список моделей уже в `~/.config/opencode/opencode.json`.
- Если вызываешь — `limit` не больше 100, остальное добирай через `offset`.

## Правила кода
1. Комментарии в `.tscn` не писать вообще (ломает парсер).
2. Не называть функции `get_name`, `get_path`, `get_class`, `get_parent`.
3. Поворачивать только `Visual`, не `Actor`.
4. Данные — в GDScript-словарях `data/*/*.gd`, не в `.tres`. Новый контент — строками.
5. Сцены тонкие: корневой узел + скрипт, геометрия в `_ready()`.
6. Тернарный оператор только `a if cond else b`.
7. Поля, нужные в `_ready()`, задавать ДО `add_child()`.
8. В главной `.tscn` не дублировать `ext_resource` с одним путём под разными id.
9. Бликов нет: новые материалы через `SurfaceTextures.make_matte(mat)`; в `.tscn` —
   `specular_mode = 2`, `metallic_specular = 0.0`, `roughness = 1.0`.
   Не возвращать `reflected_light_source = 2` и `tonemap_mode = 2`.
10. Отступы — табы. Работающее не переписывать; менять минимум строк.
11. Новый `class_name` → сначала `--import`, иначе `Parse Error: Could not find type`.

## Проверка
```powershell
$exe = (Get-ChildItem 'C:\Users\MSI\Desktop' -Recurse -Depth 2 -Filter 'Godot_v4.7.2-stable_win64_console.exe' | Select-Object -First 1).FullName
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin --import"
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin --quit-after 300 > log.txt 2>&1"
cmd /c "`"$exe`" --headless --path C:\Games\Origin\origin res://_check_tmp.tscn"