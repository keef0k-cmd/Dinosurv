# Состояние

Этап: **0r** — звук (26.12.2026). Автозагрузка `Audio` (`autoload/audio.gd`), шины `SFX`/`Music` внутрь `Master`,
`Audio.play(ключ)`, случайные вариации `ключ_1…N`, отсутствие файла — тишина. Добыча, крафт, постройка, костёр,
сделка, двери, удар, шаги игрока и клики UI подписаны; костёр — `AudioStreamPlayer3D` с `sound_radius = 18` м.
Проверка: headless ERR 0 байт; `_check_tmp` 38/38 (18 ключей найдены, вариации 5/3/4/13/3, отсутствующий ключ молчит,
шины и `send → Master`, петля костра: `loop=true`, при `lit` играет, при погасании стоп).
Не проверено в F5: как звучит на слух, шаги по разным поверхностям, громкость кликов и костра.
**Лицензия:** `campfire/campfire_loop.ogg` — файл пользователя «Meadow Thoughts.ogg» (теги `TITLE=Piranha ARTIST=Jacob 2009`),
источник не подтверждён — временная заглушка, перед публикацией заменить на CC0-запись костра (см. `assets/audio/SOURCES.txt`).
Переключатели: `PEACEFUL_TESTING=true` (`autoload/game_rules.gd`); `huts_enabled=false` (`modules/village/village.gd`); `house_plot` скрыт (`data/recipes/recipes_data.gd`); `TRAINING_ENABLED=false` (`modules/ui/dialog_panel.gd`); все 8 ремёсел сразу (`_learn_all_crafts()` в `autoload/profession_db.gd`).
Следующий шаг: **механики по очереди** (0s шалаш из палочек в каменном веке, затем 0t лук, 0u торговля, 0v темы UI).
Звук — очередь файлов: `eat`, `drink`, `tool_break`, `chop_tree`, `quest_accept`, `quest_done`, `level_up`, `npc_talk`
(ключи уже поддержаны кодом, файлов нет — молчат). Музыка (`assets/audio/music`) — позже.
Очередь: 0s — шалаш из палочек в каменном веке; 0t — охота с луком; 0u — торговля между деревнями; 0v — темы UI Night/Mint.
Отложено до слова пользователя: доработка осады (логика), налёт/осада/звук налёта и осады, возврат переключателей.
Документы: STATE (этот файл) — «сейчас и дальше»; `docs/HISTORY.md` — история и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q.
