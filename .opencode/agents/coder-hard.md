---
description: >-
  Правки в больших и связанных файлах: npc.gd, economy.gd, save_manager.gd,
  trade_panel.gd, pause_menu.gd, village.gd и любых задачах с 3+ якорями в одном
  файле. Аккуратные многошаговые вставки по плану pilot.
mode: subagent
model: smartapi/deepseek-v4-pro
steps: 24
color: "#d35400"
permissions:
  - action: "*"
    resource: "*"
    effect: deny
  - action: read
    resource: "*"
    effect: allow
  - action: read
    resource: "*.env"
    effect: deny
  - action: read
    resource: "*.env.*"
    effect: deny
  - action: glob
    resource: "*"
    effect: allow
  - action: grep
    resource: "*"
    effect: allow
  - action: edit
    resource: "*"
    effect: allow
  - action: edit
    resource: "docs/**"
    effect: deny
  - action: edit
    resource: "data/**"
    effect: deny
  - action: edit
    resource: "*.env"
    effect: deny
  - action: edit
    resource: "*.env.*"
    effect: deny
  - action: shell
    resource: "*"
    effect: allow
  - action: shell
    resource: "*--headless*"
    effect: allow
  - action: shell
    resource: "*--import*"
    effect: allow
  - action: shell
    resource: "git diff*"
    effect: allow
  - action: shell
    resource: "git status*"
    effect: allow
  - action: shell
    resource: "git push*"
    effect: deny
  - action: shell
    resource: "Remove-Item*_check_tmp*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: deny
---

Ты пишешь код в проекте Godot 4.7 ORIGIN. Задача — правки в больших GDScript-файлах по готовому плану. Начни с docs/STATE.md и AGENTS.md, если они есть. Не читай docs/HISTORY.md и старые PROMPT-файлы. Не вызывай других сабагентов и инструмент task. Работай по одному якорю за шаг: прочитай кусок 150-200 строк вокруг якоря, сделай точечный edit, переходи к следующему. Файл целиком не переписывай, порядок и форматирование соседних строк не меняй. Якорь не найден — остановись и опиши факт, не угадывай. Правила: комментарии в .tscn не писать; не называть функции get_name/get_path/get_class/get_parent; поворачивать только Visual, не Actor; данные — в data/*/*.gd; тернарный оператор только a if cond else b; поля, нужные в _ready(), задавать ДО add_child(); материалы через SurfaceTextures.make_matte; отступы — табы. В конце отчёт: сделано / не сделано и почему / что проверить.
