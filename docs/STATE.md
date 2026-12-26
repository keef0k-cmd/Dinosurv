# Состояние

Этап: **0q** — текстуры на блоках (26.12.2026). `modules/building/block.gd::_ready()` → `SurfaceTextures.apply_auto(self, 1.4, 0.6)`.
Проверка: headless ERR 0 байт; `_check_tmp` блоков: wall 11/11, fence 7/7, door 8/8, stairs 11/11, trough 6/7 (вода без текстуры), trap 1/11 (основание).
Не проверено в F5: текстуры блоков, Ур→огонь, путники, принять в племя; ранее — топор, ESC-меню, мастерская, группы рецептов.
Переключатели: `PEACEFUL_TESTING=true` (`autoload/game_rules.gd`); `huts_enabled=false` (`modules/village/village.gd`); `house_plot` скрыт (`data/recipes/recipes_data.gd`); `TRAINING_ENABLED=false` (`modules/ui/dialog_panel.gd`); все 8 ремёсел сразу (`_learn_all_crafts()` в `autoload/profession_db.gd`).
Следующий шаг: **механики по очереди** (0s шалаш из палочек в каменном веке, затем 0t лук, 0u торговля, 0v темы UI).
Звук (0r): решено — свободные CC0-библиотеки; папки `assets/audio/{sfx,music}` и инструкция `assets/audio/README.txt` готовы, пользователь кладёт файлы по списку имён; код звука (шины + автозагрузка) — после появления файлов.
Очередь: 0s — шалаш из палочек в каменном веке; 0t — охота с луком; 0u — торговля между деревнями; 0v — темы UI Night/Mint.
Отложено до слова пользователя: доработка осады (логика), налёт/осада/звук налёта и осады (0r в старой формулировке), возврат переключателей.
Документы: STATE (этот файл) — «сейчас и дальше»; `docs/HISTORY.md` — история и правила; `PROJECT_ORIGIN.md` и `PROMPT_FOR_NEW_CHAT.txt` заморожены как описание до 0q.
