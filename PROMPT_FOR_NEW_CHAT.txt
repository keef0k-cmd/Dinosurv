Продолжаем разработку игры PROJECT: ORIGIN в Godot 4.7.2.
Проект: C:\Games\Origin\origin. Редактор Godot у пользователя на русском языке.

ЗАМОРОЖЕН (26.12.2026, после этапа 0q). Это промт-описание проекта до 0q включительно; новое сюда не дописывается.
Дальше состояние «сейчас и следующее» живёт в docs/STATE.md, история этапов — в docs/HISTORY.md.

ЧТО ЧИТАТЬ ПЕРВЫМ ДЕЛОМ:
1. docs/STATE.md — этап, что не проверено в F5, переключатели, следующий шаг и очередь (читать первым).
2. docs/HISTORY.md — история этапов (новые сверху), механики, правила кода, как проверять.
3. PROJECT_ORIGIN.md — подробное описание проекта до 0q (тоже заморожено): сюжет, эпохи, механики,
   структура кода. Самый свежий раздел там — 0q (текстуры на блоках: `block.gd` —
   `SurfaceTextures.apply_auto(self, 1.4, 0.6)` в конце `_ready()`; затем 0p — Ур учит огонь + путники,
   0o — группы рецептов, 0n — мирный режим, 0m — домики убраны, 0l — мастерская рано, 0k — ESC-меню,
   0j — модель топора, 0i — осада и дома).
Git: C:\Program Files\Git\cmd\git.exe (в PATH нет).
Затем посмотри на эти файлы, чтобы понять стиль:
- modules/player/player.gd
- core/scripts/actor.gd
- core/scripts/camera_rig.gd
- modules/resources/resource_node.gd
- modules/world/world_spawner.gd
- modules/npc/npc.gd
- modules/village/village.gd, modules/village/hut_fire.gd
- autoload/colony_manager.gd, autoload/raid_manager.gd
- autoload/recipe_db.gd, autoload/profession_db.gd
- modules/crafting/crafting_menu.gd
- modules/ui/inventory_panel.gd, modules/ui/skills_panel.gd, modules/ui/dialog_panel.gd
- data/items/items_data.gd, data/recipes/recipes_data.gd, data/npcs/npcs_data.gd,
  data/professions/professions_data.gd, data/quests/quests_data.gd

ЧТО УЖЕ СДЕЛАНО (не переделывать без нужды):
1. Мир: континент радиусом 385 м, пляж, море, плавание, 9 зверей, 2 водопоя,
   вид от первого лица, день и ночь (WorldClock), налёты дикарей (RaidManager),
   рост деревни по эпохам, звери по эпохам.
2. Спавнер ресурсов (6950 объектов, радиус 385 м) + стартовый набор мелких ресурсов.
3. Эпохи (EpochManager, 4 эпохи: stone_age, tribal, bronze_age, iron_age), сложность
   крафта растёт с эпохой, поле era у рецептов закрывает рецепт до эпохи.
4. Задания (QuestManager, 24 задания, журнал J), награды, отношение НПС.
5. Экономика и торговля (Economy, монета coin, окно торговли, скидка торговли).
6. Блоки и механизмы: стена, забор, дверь, лестница, бак, ловушка (block.gd),
   колодец, водяное колесо, наковальня, мастерская, врата, сигнальный факел (mechanism.gd),
   ткацкий станок, кожевенная рама, походный очаг, стол травника, ювелирный верстак,
   плавильня, курятник, рогатка-самострел (station_prop.gd).
7. Колония (ColonyManager, автозагрузка сразу после Events): старт — игрок один в лесу,
   деревня скрыта, жители «дремлют»; в 34–52 м одинокий Ур (colony_friend); отношение 40
   → этап FRIEND (колония основана); костёр рядом с Уром → этап COLONY (деревня переезжает
   к костру, жители возвращаются, деревья убираются); рост деревни → VILLAGE. HUD показывает
   этап/статус колонии. Сохранение/загрузка колонии в save_manager.gd.
8. Профессии как в WoW 3.3.5 (ProfessionDB): 14 профессий (8 ремёсел + добывающие/особые),
   максимум 2 основных, навык 1–300, ранги Ученик/Подмастерье/Умелец/Мастер, обучение
   у мастеров в диалоге (кнопки «Обучиться»/«Забыть»), навык растёт за крафт.
9. Экипировка: 12 ячеек (голова, плечи, спина, грудь, кисти, ноги, ступни, шея, 2 кольца,
   амулет, левая рука), характеристики (выносливость/сила/ловкость/интеллект/дух/броня/крит),
   окно «Герой» на Tab. Старая броня (armor) работает вместе с новой.
10. Крафт профессий ОТДЕЛЬНО от обычных (этап 0 — так и осталось):
    - у станций и в «Крафте» вкладки: «Обычные» + по вкладке на ремесло;
    - невыученное ремесло — серая закрытая вкладка «… (не изучено)»;
    - рецепты профессий не живут «в руках» (только на станциях ремёсел);
    - станции ремёсел строятся обычными рецептами «в руках»;
    - цвета рецептов как в WoW: оранжевый/жёлтый/зелёный/серый (за серый навык не растёт);
    - плавильня = печь (STATION_ALIASES);
    - вкладка «Ремёсла» (H) показывает рецепты профессии по рангам.
    Рецептов теперь 111, предметов 122, заданий 24, существ 9, объектов мира 6950.
    Хижины — спальни (2 места), ночью жители спят в них (State.SLEEP), лишние — у костра; станок
    тратит материалы из сумки и склада; на склад несут только сырьё и еду. HUD: жилищ/мест.
    Навыка «Ремесло» (crafting) больше нет — 9 навыков; опыт за крафт идёт в выживание/
    строительство/горное дело/исследование; вкладка «Профессии» (H), ветка «Строительство».
    Плавность: обзор/шаг/прыжок/бег/приземление/крафт сглажены; в каменном веке есть
    кремень, жир, сушилка (drying_rack), каменная лампа (stone_lamp), кремнёвые инструменты,
    костяное оружие, лиса и гусь.
11. Возраст, имя, характер жителей и профессии (раздел 0h):
    - у каждого жителя есть имя (display_name), возраст и характеристики: сила (урон и ноша),
      сноровка (скорость работы за станком), смекалка (скорость роста профессии); значения
      age/strength/dexterity/wit у 10 видов в data/npcs/npcs_data.gd, при появлении — небольшой
      разброс (_roll_traits), всё сохраняется;
    - жители САМИ профессиям не учатся: в диалоге с жителем племени блок «Передать знание» —
      кнопки «Научить: <профессия> (<навык игрока>)» для изученных основных профессий игрока
      (teach_profession, отношение +5); добывающие профессии не передаются;
    - житель с профессией работает за станком, тратит материалы из сумки/склада, навык растёт
      от работы (add_profession_skill, смекалка ускоряет); чужие рецепты недоступны
      (can_make_recipe); _find_station_recipe: вещь его профессии (сложная, но растущая),
      иначе общий рецепт каменного века (уголь), иначе любой с материалами;
    - в окне диалога: «Возраст: … · Сила … · Сноровка … · Смекалка …» и «Знает: …».
12. Осада деревни и дома по проекту (раздел 0i; сейчас ВЫКЛЮЧЕНО переключателями 0m/0n):
    - код осады и домов на месте, но `huts_enabled = false` и `house_plot` скрыт (0m),
      а расписание осады снято мирным режимом `PEACEFUL_TESTING = true` (0n);
    - чтобы увидеть в игре — вернуть переключатели (таблица — в docs/HISTORY.md и docs/STATE.md);
    - осада — отдельное от ночных налётов событие (RaidManager: раз в 5 дн., первый раз в день 4,
      днём в 14:00, только когда колония основана); большая волна, в ней поджигатели
      («Дикарь-налётчик-поджигатель», raid_burner): бегут к хижине и поджигают её
      (village.ignite_hut → modules/village/hut_fire.gd, группа hut_fire, слой 2, не сохраняется);
    - пожар горит 45 с: игрок тушит ПКМ за 3 нажатия, жители бегут тушить сами (State.FIREFIGHT,
      медленнее); не успели — хижина сгорает (get_burned_total) и через 40 с отстраивается;
    - HUD: красная строка «ОСАДА! Горит хижин: N — туши пожар (ПКМ по огню)!» и «· ПОДЖОГ: N»;
    - «Проект дома» (house_plot) теперь placeable: взять в руку, B рядом с деревней (3…26 м от
      костра) → village.build_house_at: +1 хижина, +2 спальных места, через ~12 с приходит новый
      житель (settler_kinds / settler_names, с возрастом и характеристиками);
    - деревня в группе saveable (static_nodes → World/Village): huts, burned (очередь отстройки),
      houses_built, settlers; village._on_game_loaded → _ensure_grown_content + _restore_settlers
      (загрузка с нуля добирает станции/жителей роста без двойников); _apply_growth_plan(e);
    - задание q24_siege «Осада» (Гром, после q10_raid): firefight + siege_defend; события
      siege_started / hut_caught_fire / hut_extinguished(hut, by_player) / hut_burned /
      siege_ended(index, repelled, killed, burned, lost) / house_built; новые типы условий
      firefight, siege_defend; QuestManager.debug_mark_completed(id) для отладки;
    - доработка осады ОТЛОЖЕНА по просьбе пользователя («идём дальше, с осадой чуть позже») —
      не трогать её, пока он сам не скажет (раздел 8 документа, «Доработка осады — отложена»).
13. Модель грубого топора игроку (раздел 0j):
    - assets/models/stone_axe/source/axe_low.fbx + textures/axe_low_Material.001_{BaseColor,Normal}.png
      (Metallic/Roughness не используются, без бликов);
    - WeaponVisual.build(item_id, parent, scale_factor, for_player = false): при for_player и
      crude_axe — _build_crude_axe_model (поворот 180° по Y, масштаб 0.27, хват на 0.81*0.27
      ниже центра, один матовый StandardMaterial3D с BaseColor + Normal);
    - player.gd::_fill_viewmodel передаёт for_player = true, npc.gd::_equip_weapon — без флага
      (у NPC примитив). Без файла — примитивный топор.
14. ESC-меню, новый мир и чистый HUD (раздел 0k):
    - кулак-кубик в руке убран (player.gd::_fill_viewmodel рисует только оружие);
    - HUD (hud.gd/.tscn): нет CounterLabel (счётчики слева сверху), нет строки подсказок
      управления, нет «Эпоха: …» и прогресса эпохи; остались строка деревни/колонии/времени
      (справа сверху, offset_top 14), подсказка задания слева (offset_top 60), тревога осады,
      полосы «Здоровье/Голод/Жажда/Тепло», подсказка взаимодействия, сообщения;
    - modules/ui/pause_menu.gd/.tscn (class_name PauseMenu, layer 30, группа pause_menu,
      узел PauseMenu в main.tscn): Esc открывает, если не открыто другое окно и не идёт
      установка; настройки — чувствительность мыши, инверсия Y, FOV, громкость (шина Master;
      звуков пока нет), всё сохраняется в user://settings.cfg и применяется при старте мира;
      кнопки «Продолжить», «Сохранить» (слот 1), «Выйти из мира» (новый мир с нуля: сброс
      ColonyManager/WorldClock/QuestManager/RaidManager/ProfessionDB/EpochManager и
      reload_current_scene; сохранение в слоте 1 не трогается), «Выйти из игры»;
    - сброс для нового мира: reset_for_new_world() в world_clock.gd (день 1, 08:00, свет
      ищется заново; _apply_lighting сам забывает освобождённые _sun/_env), raid_manager.gd,
      quest_manager.gd, colony_manager.gd (убирает спящих жителей, ждёт новую сцену, заново
      _prepare_world + _spawn_friend; старую сцену помнит в _old_scene); ProfessionDB.reset(),
      EpochManager.reset(); Events.game_loaded не эмитится;
    - окна inventory_panel/skills_panel/quest_panel учитывают группу pause_menu
      (не открываются поверх меню), Esc-меню само не открывается при rig.is_ui_mode().
    - Проверено headless (32/32, временный _check_tmp удалён), в игре F5 пока не проверялось.

15. Мастерская рано и все 8 ремёсел сразу (раздел 0l):
    - recipes_data.gd, рецепт workshop: era tribal, profession carpentry, prof_skill 40,
      inputs plank 6 / wood 4 / rope 3, station workbench, requires_skills {"building": 2},
      xp {"building": 22.0}, work_steps 7, difficulty 1.2;
    - profession_db.gd: MAX_ACTIVE убран, все 8 ремёсел (category craft) известны с начала
      игры с навыком 1 (_learn_all_crafts в _ready/load_save_data/reset; старые сейвы
      дополняются недостающими ремёслами), лог «…(все ремёсла изучены с начала игры)»;
    - recipe_db.get_station_tabs: вкладки станций всегда открыты, без «(не изучено)»;
    - dialog_panel.gd: TRAINING_ENABLED = false — блок «Профессии» (Обучиться/Забыть) не
      создаётся; «Передать знание» жителям осталось;
    - skills_panel.gd: «Все ремёсла изучены (8 из 8)», карточки без «не изучено»/«Мастер: …».
    Проверено headless и _check_tmp (12/12), в игре F5 пока не проверялось.
16. Домики временно убраны (раздел 0m):
    - village.gd: huts_enabled = false (хижины не строятся, рост даёт только станции/жителей,
      get_total_beds() = 0, can_accept_settler/can_build_house_at/build_house_at/ignite_hut
      не работают, поселенцы не возвращаются после загрузки);
    - recipes_data.gd: у house_plot "hidden": true; recipe_db.gd пропускает hidden — рецептов
      110 («Проект дома» не показывается и не крафтится);
    - player.gd: _huts_available(), _place_house_project → «Дома пока недоступны»;
    - hud.gd: строка деревни без «жилищ/мест».
    Проверено headless и _check_tmp (13/13), в игре F5 пока не проверялось.
17. Мирный режим (раздел 0n): autoload/game_rules.gd после Events,
    const PEACEFUL_TESTING = true, is_peaceful(), is_quest_blocked(id), PEACEFUL_BLOCKED_QUESTS.
    npc.gd: is_hostile_now → false, _find_raid_victim / _nearest_raid_enemy / _pick_hut_to_burn → null.
    creature.gd: _is_hostile_now → false. raid_manager.gd: _check_schedule и _check_siege_schedule
    выходят сразу (ручные start_raid/start_siege остаются). quest_manager.gd: q10_raid,
    q13_night_hunt, q14_mammoth, q24_siege — не взять (get_lock_reason «Недоступно в мирном
    режиме»), не сдать, _inc не растёт. Проверено headless и _check_tmp (34/34),
    в игре F5 пока не проверялось.
18. Группы рецептов (раздел 0o): recipes_data.gd — "group" у всех 111 блоков
    (22 группы по-русски); recipe_db.gd — r["group"], get_group(id), get_grouped(recipes) →
    [{"group": ..., "recipes": [...]}]; подзаголовки: crafting_menu.gd::_refresh (вызов
    _build_group_header), inventory_panel.gd::_refresh_craft (вызов _build_group_header),
    skills_panel.gd::_build_learned_card (внутри ранга, «  <группа>»). Проверено headless
    и _check_tmp (15/15), в игре F5 пока не проверялось.
19. Ур учит огонь + редкие путники (раздел 0p): events.gd — signal
    fire_taught(npc); npc.gd — CAMPFIRE_SCENE/CAMPFIRE_BUILD_DELAY 2.0/CAMPFIRE_BUILT_FUEL_FACTOR
    0.75, поля _make_campfire_timer/taught_fire, is_making_campfire/knows_fire/order_make_campfire/
    _build_taught_campfire (костёр TaughtCampfire в 1.8 м, fuel 0.75, lit, origin_dynamic,
    Events.campfire_lit), join_tribe (tribe, gatherer, fears_fire false, отношение ≥ 20, дом в
    3.5 м от костра, группы npc_tribe/village_resident), путник в wanderer ждёт у огня
    (_pick_activity/IDLE), в сохранении НПС taught_fire/fears_fire/wanderer/resident;
    dialog_panel.gd — блок «Огонь и путники» (_refresh_special): «Научить добывать огонь» у Ура
    на FRIEND (4 палочки + 2 древесины, FIRE_STICKS/FIRE_WOOD), «Принять в племя»/«Отпустить»
    у wanderer; quests_data.gd q16_first_fire — objectives teach_fire + colony_fire; quest_manager.gd
    — Events.fire_taught.connect, тип teach_fire в _normalize/_default_objective_text,
    _on_fire_taught; colony_manager.gd — подсказка FRIEND; village.gd — wanderer_every_days 2,
    wanderer_chance 0.6, wanderer_names, _process_wanderer/_has_wanderer/spawn_wanderer/
    _pick_wanderer_name, wanderer_day/wanderer_index в сохранении. Проверено headless
    и _check_tmp (74/74), в игре F5 пока не проверялось.
20. Текстуры на блоках (последний этап этого документа, раздел 0q): modules/building/block.gd — в конце _ready()
    SurfaceTextures.apply_auto(self, 1.4, 0.6), как у станций; дерево → bark, серое → stone,
    цвет примитива остаётся оттенком, матовые; вода бака и красный флажок ловушки не трогаются.
    Проверено headless и _check_tmp: wall 11/11, fence 7/7, door 8/8, stairs 11/11,
    trough 6/7 (вода без текстуры), trap 1/11 (только основание; флажок красный, шипы без
    материала); в игре F5 пока не проверялось.

ОЖИДАЕМЫЙ ЧИСТЫЙ ВЫВОД HEADLESS:
  EpochManager: загружено эпох: 4 (текущая: Каменный век)
  WorldClock: сутки 1200 с, старт 08:00, день 1
  ItemDB: загружено предметов: 122
  SkillDB: загружено навыков: 9
  RecipeDB: загружено рецептов: 110
  ProfessionDB: загружено профессий: 14 (все ремёсла изучены с начала игры)
  CreatureDB: загружено существ: 9
  NpcDB: загружено жителей: 10
  QuestManager: загружено заданий: 24
  RaidManager: налёты каждые 2 дн., первый в день 3
  RaidManager: мирный режим — налёты и осады по расписанию выключены
  SaveManager: готов. F6 — сохранить, F9 — загрузить
  WorldSpawner: объектов: 6950 (радиус 385 м), генерация ~1100 мс

ЗАДАЧА НА ЭТОТ ЧАТ (СОГЛАСОВАННЫЙ ПЛАН, делать по этапам, после каждого — headless и коммит):
Модель топора, ESC-меню и этапы 1–6 сделаны (разделы 0j–0q). План и очередь с 26.12.2026 — в docs/STATE.md, ниже — история.
Далее по порядку:
1. Мастерская рано — СДЕЛАНО (раздел 0l).
2. Все профессии сразу — СДЕЛАНО (раздел 0l).
3. Домики убрать — СДЕЛАНО (раздел 0m).
4. Мирный режим — СДЕЛАНО (раздел 0n).
5. Группы рецептов — СДЕЛАНО (раздел 0o).
6. Ур учит огонь + редкие путники — СДЕЛАНО (раздел 0p): events.fire_taught; npc.gd —
   taught_fire, order_make_campfire/_build_taught_campfire (костёр TaughtCampfire через ~2 с,
   fuel 0.75, origin_dynamic, Events.campfire_lit), join_tribe, путник в wanderer ждёт у огня;
   dialog_panel.gd — блок «Огонь и путники»: «Научить добывать огонь» (4 палочки + 2 древесины)
   у Ура на FRIEND, «Принять в племя»/«Отпустить» у путника; q16_first_fire — условия
   teach_fire + colony_fire; quest_manager.gd — Events.fire_taught, тип teach_fire; village.gd —
   spawn_wanderer (раз в 2 дня, шанс 60%, днём, при колонии, один, caveman_wary, 8.6 м от костра),
   счётчики wanderer_day/wanderer_index в сохранении. Проверено headless и _check_tmp (74/74),
   в игре F5 пока не проверялось.
7. Проверка этапов 1–6 — СДЕЛАНО автотестами самих этапов (0l 12/12, 0m 13/13, 0n 34/34,
   0o 15/15, 0p 74/74); сводный _check_tmp по всем пунктам отдельно не гонялся. Документ, промт, коммит — сделаны.
8. Текстуры на блоках — СДЕЛАНО (раздел 0q): `SurfaceTextures.apply_auto(self, 1.4, 0.6)` в
   `modules/building/block.gd::_ready()`.

Прочие давние идеи (не срочно):
- Дальше: звук налёта и осады (аудиофайлов в проекте нет вовсе), торговля между деревнями,
  охота с луком, темы UI Night/Mint.
- Доработку осады не начинать: пользователь сказал «с осадой чуть позже».
- Пожелание пользователя по началу игры (его слова): пещерный человек → ставим костёр →
  на этом месте появляется поселение → учим делать дома из веток и палок → с досками —
  нормальные дома. Сейчас: q15 → q16 (костёр Ура = деревня) → q17 → эпоха tribal (доски,
  пилорама) → «Проект дома» (house_plot). Простого шалаша из палочек пока НЕТ — если
  попросит «дома из веток», это отдельный этап (аналог house_plot в каменном веке).
- Если пользователь попросит — доделать похожее на WoW: рецепты-«рецепты» (изучение у тренера
  или с лута), «секретные» профессии, вторичные профессии, набор уровня за монеты.
- Проверить, что при добавлении рецепта с полем profession его station — станция этого
  ремесла (не "hand"), кроме сознательных обычных рецептов.
- Не ломать вкладки крафта: обычные и ремёсла — в разных вкладках (правило из раздела 0).

ПОЛЬЗОВАТЕЛЬ — ПРОФЕССИОНАЛ, программирование знает. Godot у него на русском.
Правила общения и работы:
- код давать ХОРОШИМИ ЦЕЛЬНЫМИ КУСКАМИ: один продуманный блок на задачу
  (функция / группа связанных функций / файл), готовый к вставке, с точным путём и местом;
  не дробить на мелкие обрывки и не растягивать одну правку на десяток сообщений;
- указывать точные пути файлов; после каждого этапа — как проверить и что ожидать;
- не идти дальше, пока текущий этап не работает;
- писать код сразу с запасом под будущие системы, в стиле проекта;
- отвечать по-русски, объяснять по существу и кратко;
- экономно расходовать токены: не перечитывать файлы целиком без нужды,
  проверять grep/Select-String, отвечать кратко.

ПРОВЕРКА (не пропускать):
После правок прогоняй проект headless и показывай, что ошибок нет:
$exe = (Get-ChildItem 'C:\Users\MSI\Desktop' -Recurse -Depth 3 -Filter 'Godot_v4.7.2-stable_win64_console.exe' | Select-Object -First 1).FullName
$p = Start-Process -FilePath $exe -ArgumentList '--headless','--path','C:\Games\Origin\origin','--quit-after','150' -RedirectStandardOutput 'C:\Games\Origin\origin\log.txt' -RedirectStandardError 'C:\Games\Origin\origin\log_err.txt' -PassThru -NoNewWindow
if (-not $p.WaitForExit(90000)) { $p.Kill() }
Get-Process Godot* -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
[IO.File]::ReadAllText('C:\Games\Origin\origin\log.txt', [Text.Encoding]::UTF8)
[IO.File]::ReadAllText('C:\Games\Origin\origin\log_err.txt', [Text.Encoding]::UTF8)  # ошибки тут
(Прежний способ cmd /c "... > log.txt" молча не обновлял log.txt — не использовать.)

Для проверки механик делай временный автотест _check_tmp.gd + _check_tmp.tscn
(в _check_tmp.gd обязательно добавить: get_tree().current_scene = null;
get_tree().change_scene_to_file("res://main.tscn"); затем ждать кадры, пока
ColonyManager.get_friend() != null; для меню станции звать menu._set_open(false),
menu.open_at_station(id, Vector3.ZERO); для инвентаря inv_panel._set_open(true),
set_tab_craft()), запускай через --headless (res://_check_tmp.tscn) и после проверки
ОБЯЗАТЕЛЬНО удаляй _check_tmp.* (включая .uid). Никаких скриншотов и _shot_tmp
не делать: пользователь просил не тратить на это время и токены.
После прогона теста всегда убивать зависшие процессы Godot
(Get-Process Godot* | Stop-Process -Force), иначе следующий запуск «не видит» сцену.

ОШИБКИ, КОТОРЫЕ УЖЕ СЛУЧАЛИСЬ — НЕ ПОВТОРЯТЬ:
1. Комментарий внутри блока [sub_resource] в .tscn ломает файл целиком
   (Parse Error: Invalid parameter). Комментарии в .tscn не писать вовсе.
2. Не называть свои функции get_name / get_path / get_class / get_parent — конфликт
   со встроенными методами Node.
3. Любые данные, от которых зависит _ready() объекта (например resource_id у ресурса),
   задавать ДО add_child(). Иначе модель и добыча строятся по умолчанию: все мелкие
   ресурсы становились «палочками».
4. Новый class_name не виден другим скриптам, пока Godot не обновит кэш классов:
   $exe --headless --path C:\Games\Origin\origin --import
5. Не возвращать глянец и отражения (roughness < 1, metallic > 0, specular_mode по
   умолчанию) — для новых материалов вызывать SurfaceTextures.make_matte().
6. Тернарный оператор в GDScript — только `a if cond else b`.
7. В main.tscn не дублировать ext_resource с одним и тем же путём под разными id.
8. Поворачивать только Visual у персонажа, не сам Actor.
9. Повторные имена переменных в одной функции GDScript — Parse Error
   («There is already a variable named …»); подбирать уникальные имена (band_rank и т.п.).
10. Автозагрузки создаются раньше главной сцены: если менеджеру нужен World,
    ждать его через await get_tree().process_frame (не call_deferred-цикл в том же кадре).
    Пример — ColonyManager._begin_new_game().
11. `call("close")` у CanvasLayer не существует — у crafting_menu.gd метод _set_open(bool).
12. В тестах не вызывать _on_... из UI напрямую без нужды; кнопки можно жать через
    button.pressed.emit() (проверено на вкладках крафта).
13. Деревня (Village) теперь в группе `saveable` — SaveManager пишет её по пути
    `World/Village` в static_nodes. Не добавлять ей метку `origin_dynamic` (иначе поедет
    как «поставленный» объект) и не путать с группой `keep_clear`.
14. Пожар `hut_fire.gd` — на слое коллизии 2 (игрок проходит сквозь, луч прицела видит),
    в группу `hut_fire`, и он `remove_from_group("saveable")` в `_ready()`: пожар не
    сохраняется, иначе после загрузки горела бы хижина без «хозяина».
15. Поджигатель осады (`raid_burner`) до поджога НЕ дерётся: в `_act_fight` он уходит в
    `_act_wander`, а в `_raid_think` при подходе к хижине сбрасывает бой. Если это убрать —
    он бросает хижину и убегает драться, поджога не случается (так и было в первом тесте).
16. При загрузке сохранения сгоревшие хижины НЕ отстраивать сразу: держать в `_burned`
    с сохранённым таймером, иначе отстройка происходит мгновенно и ломает баланс.
17. Тест осады: `RaidManager.start_siege(1)`, затем `Engine.time_scale = 4.0` и подождать
    ~3 с (поджигатель стоит у хижины 2.2 с игрового времени); для q24_siege сначала
    `QuestManager.debug_mark_completed("q10_raid")`; после теста `RaidManager.stop_raid()`
    и вернуть `WorldClock._day`.

Git: репозиторий уже есть (.gitignore игнорирует .godot/, *.tmp; .uid-файлы коммитятся),
коммиты делать после каждого завершённого этапа с понятным сообщением.
git не в PATH — путь C:\Program Files\Git\cmd\git.exe.

Начни с того, что прочитаешь PROJECT_ORIGIN.md и перечислишь мне по-русски, что понял
из него про игру и текущее состояние, и что планируешь делать первым.
