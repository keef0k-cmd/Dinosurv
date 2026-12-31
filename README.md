# ORIGIN 1.0

ORIGIN — 3D-выживание от первого лица (Godot 4.7.2): каменный век → цивилизация.
Человек из 2026 года попал к пещерным людям и «приносит» знания: огонь, ремёсла,
поселения, торговлю. Крафт, стройка, эпохи (каменный век → племя → бронза → железо),
динозавры, звери, НПС, деревни. Тон — хардкорное выживание без чернухи, low-poly,
плоские цвета.

## Запуск

Движок: `C:\Users\MSI\Desktop\ИИ\Godot_v4.7.2-stable_win64_console.exe`
Проект: `C:\Games\Origin\origin` (главная сцена `main.tscn`, окно 1280×720, Forward+).

```powershell
$exe = 'C:\Users\MSI\Desktop\ИИ\Godot_v4.7.2-stable_win64_console.exe'
& $exe --headless --path C:\Games\Origin\origin --import 2>&1
& $exe --headless --path C:\Games\Origin\origin --quit-after 300 2>&1
& $exe --headless --path C:\Games\Origin\origin --quit-after 1200 2>&1
```

Проверка — 0 ERROR / 0 WARNING; `--quit-after 1200` печатает строку `WorldSpawner` со
счётчиком объектов и чанков. Регресс-тесты:

```powershell
& $exe --headless --path C:\Games\Origin\origin res://tests/regress_data.tscn 2>&1
& $exe --headless --path C:\Games\Origin\origin res://tests/regress_world.tscn 2>&1
```

`tests/regress_data.tscn` — `RESULT: 78/78 PASS`, `tests/regress_world.tscn` — `RESULT: 17/17 PASS`.

## Управление (кратко)

WASD — движение, мышь — обзор, ЛКМ — удар, ПКМ — универсальное действие (сбор, рубка,
костёр, станции, диалог), Tab — инвентарь и крафт, H — навыки и профессии, F — съесть,
B — режим установки, 1–9 — хотбар, F6 / F9 — сохранить / загрузить, Esc — меню.
Полная таблица — `docs/origin/210-3-controls.md`.

## Структура

- `autoload/` — автозагрузки (базы, звук, погода, сейвы, колония и др.)
- `core/` — базовые скрипты, компоненты, шейдеры
- `data/` — данные (предметы, рецепты, квесты, звери, динозавры, НПС, деревни)
- `modules/` — механики по разделам (мир, игрок, НПС, динозавры, постройки, UI)
- `assets/` — модели, текстуры, звук, иконки (рядом `SOURCES.txt` с источниками)
- `tests/` — headless-регресс-сцены
- `docs/` — документация проекта

## Документация

Навигация — `docs/INDEX.md`; текущее состояние и следующий шаг — `docs/STATE.md`;
правила кода — `docs/invariants.md`; план этапов — `docs/PLAN.md`;
открытые вопросы — `docs/QUESTIONS.md`; история — `docs/HISTORY.md`.

## Лицензии

Сторонние ассеты и их лицензии — `CREDITS.md`, полные списки по файлам —
`assets/**/SOURCES.txt` и `docs/SOURCES_audio.md`.

## Git

Коммит после каждого этапа — локально (Q99); `git push` — только по слову пользователя.
Название и версия «ORIGIN 1.0» — рабочие, финальный выбор — этап 100 (Q87).
