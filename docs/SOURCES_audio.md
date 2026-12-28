# Блок для assets/audio/SOURCES.txt

Вставить в конец `assets/audio/SOURCES.txt` (после строки «Формат строки для новых файлов»). Агенту `assets/**` закрыт — вставляет пользователь вручную.

```text

== Состояние на 28.12.2026 ==

ПОДТВЕРЖДЕНО:
  Kenney (CC0) — шаги, удары, крафт, двери, монеты, UI:
  impact-sounds, ui-audio, rpg-audio (записи выше в этом файле).
  CC0, указание автора не требуется (приятно: Kenney.nl).

НЕ ПОДТВЕРЖДЕНО (решение: заменить на CC0-запись):
  campfire/campfire_loop.ogg — лицензия не подтверждена (теги Piranha/Jacob 2009).
  Заменить на CC0-запись костра с тем же именем campfire_loop.ogg
  (файл положит пользователь).

ОТСУТСТВУЕТ (файлов нет, звук молчит, ошибки не будет):
  music/ — папка пуста, файлов нет (API Audio.play_music/stop_music готов);
    пользователь ищет файлы сам.
  sfx/npc/, sfx/player/, sfx/quests/, sfx/weapons/ — только README-заглушки,
    файлов нет.
  Эмбиент: amb_wind, amb_birds, amb_night, amb_rain — файлов нет
    (API Audio.set_ambient готов).

ИСТОЧНИК НЕ УСТАНОВЛЕН (лицензия не зафиксирована):
  assets/ui/cozy/
  assets/models/*.fbx
  assets/textures/*

Дата: 28.12.2026
```
