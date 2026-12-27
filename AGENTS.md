# PROJECT: ORIGIN — правила для агента

Проект: `C:\Games\Origin\origin` · Godot 4.7.2 (RU) · Git: `C:\Program Files\Git\cmd\git.exe`
Godot: `C:\Users\MSI\Desktop\ИИ\Godot_v4.7.2-stable_win64_console.exe`

**Перед работой прочитай `docs/STATE.md`** — этап, что не проверено, следующий шаг.
Навигация — `docs/INDEX.md`; правила — `docs/invariants.md` (в контексте). `docs/origin/`, `docs/archive/` — заморозка (до 0q), только чтение; `docs/HISTORY.md` — по запросу.

## Агенты (`.opencode/agents/`, `opencode.jsonc`)
- `pilot` (primary, pro) — читает docs, ставит задачи, отвечает; код не читает и не правит, без shell.
- `scout` (flash) — поиск «путь:строка — что»; не правит.
- `coder` (flash) — правки кода, сцен, `_check_tmp.*`; `docs/**`, `data/**` не трогает.
- `tester` (flash) — headless и лог: STATUS / FAILURES / HINT; файлы не правит.
- `reviewer` (pro) — ревью `git diff` по инвариантам; не правит, Godot не запускает.
- `scribe` (flash) — `docs/**` (кроме origin/archive) и `data/**`; код не трогает.
pro — `smartapi/deepseek-v4-pro`, flash — `smartapi/deepseek-v4-flash`. Субагентам запрещены субагенты и `git push`.

## Правила кода (полностью — `docs/invariants.md`)
Без комментариев в `.tscn`; не называть функции `get_name`/`get_path`/`get_class`/`get_parent`; поворот только `Visual`; данные — строками в `data/*/*.gd`; тернарник `a if cond else b`; поля для `_ready()` до `add_child()`; материалы через `SurfaceTextures.make_matte`; отступы — табы; новый `class_name` → сначала `--import`; без скриншотов.

## Проверка
```powershell
$exe = 'C:\Users\MSI\Desktop\ИИ\Godot_v4.7.2-stable_win64_console.exe'
& $exe --headless --path C:\Games\Origin\origin --import 2>&1
& $exe --headless --path C:\Games\Origin\origin --quit-after 300 2>&1   # 0 ERROR/WARNING
& $exe --headless --path C:\Games\Origin\origin res://_check_tmp.tscn 2>&1  # удалить _check_tmp.* и .uid
```
Счётчики — в `docs/STATE.md`. Зависший Godot держит кэш: `Get-Process Godot*`.

## Запреты
Коммит и `git push` — только по слову пользователя; `AGENTS.md` и `export_presets.cfg` в коммиты не добавлять. `docs/HISTORY.md` и `docs/archive/` без нужды не читать. Спорное — по умолчанию; уточнять только баланс и F5. Отвечать по-русски, кратко; рабочее не переписывать.
