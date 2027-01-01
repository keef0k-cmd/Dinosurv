# Этап 114 — граф созависимости ORIGIN (ресурс → инструмент → профессия → рецепт → предмет → дроп/существо/биом → следующий ярус)

- Дата: 01.01.2027 · HEAD `2b23f6a` · этап 114, только чтение, код и данные не менялись · аудитор: optimizer.
- Флаги: `VILLAGES_ENABLED=true`, `RIVERS_ENABLED=true`, `PEACEFUL_TESTING=true` (логику осады не трогаем).
- Цель пользователя (01.01.2027): «все профессии и крафты и дроп должны быть созависимы, одно без другого не может быть, и должен быть чёткий порядок».
- Нумерация 122–130 занята волной M («Хайп в Steam»), поэтому все дыры ниже адресованы этапам 115–119 (см. `docs/PLAN.md`).

## Сводка чисел

| что | сколько | факт |
|---|---|---|
| предметов всего (ItemDB) | 143 | `data/items/items_data.gd` (143 записи, строки 26–491) |
| рецептов всего | 125, из них 1 скрытый (`house_plot`) | `data/recipes/recipes_data.gd:1177-1192` (`"hidden": true` :1183) |
| рецептов без `profession` (общие) | ≈46 | напр. `rope` :39, `charcoal` :53, `crude_axe` :67, `crude_pickaxe` :81, `stone_axe` :95, `stone_pickaxe` :109, `campfire` :123, `shelter` :137, `drying_rack` :154, `flint_knapped` :168, `leather_scraper` :182, `flint_axe` :196, `flint_pickaxe` :210, `flint_hatchet` :224, `bone_knife` :238, `stone_tip_spear` :252, `bone_club` :266, `stone_lamp` :280, `dried_hide_early` :294, `dried_hide_bundle` :308, `dried_meat_early` :322, `dried_berries_early` :336, `dried_herb_early` :350, `fat_from_meat` :364, `herbal_tea` :378, `hide_vest_early` :392, `chest` :406, `sawmill` :420, `workbench` :434, `furnace` :448, `tanning_rack` :465, `kitchen` :479, `alchemy_table` :493, `loom` :507, `jewel_bench` :521, `anvil` :535, `smelter` :549, `club` :565, `spear` :579, `stone_knife` :593, `bone_spear` :607, `crude_bow` :621, `hunting_bow` :635, `arrow` :649, `sticks_from_planks` :1085, `backpack` :1021, `trap` :1228, `wall` :1163, `fishing_rod` :1840 |
| профессий | 17 (6 gathering, 8 craft, 3 service) | `data/professions/professions_data.gd:35-229` |
| рецептов с `requires_tool` | 3 (все — knife tier 1) | `dried_hide_early` :302, `dried_hide_bundle` :316, `dino_hide_dry` :1912 |
| тупиков среди предметов | 7 (`dye`, `dino_egg`, `shell`, `seaweed`, `amber`, `iron_plate`, `nails`) | см. §Дыры D9 |
| профессий без XP | 1 полностью (`skinning`) + 3 без роста (`survival`/`taming`/`dino_keeping`) | `creature.gd:260-272`, `professions_data.gd:204,215,226` |

## Граф (целевой порядок)

```
камень + палка (small_stone, sticks, vine)
  └─► crude_axe / crude_pickaxe / stone_knife / leather_scraper  (hand, без профессии, :67/:81/:593/:182)
        ├─► дерево (wood, axe>=1)  ──► woodcutting   resource_node.gd:160-161, tree.tscn:15-20
        ├─► камень/руда (stone/iron_ore, pickaxe>=1/2) ──► mining   rock.tscn:26-31, iron_rock.tscn:11-16
        └─► шкуры с туши (нужен knife>=1) ──► skinning   creature.gd:266-284  (XP НЕ начисляется, D2)
  └─► rope(:39), campfire(:123), drying_rack(:154), flint_knapped(:168)
        └─► верстак workbench(:434) → сушилка + печь furnace(:448)
              ├─► доски plank (carpentry, sawmill, :1053) → кирпич brick (:1069)
              │     └─► carpentry: fence/wooden_shield/door/stairs/workshop/gate (:1099-1224)
              │     └─► engineering: beacon/torch/well/trough/snare/water_wheel (:1242-1336)
              ├─► кожа (leatherworking, tanning_rack, :747) ◄── dried_hide (knife>=1, :294) ◄── hide
              │     └─► leatherworking: hide_cap…bone_helm/skinning_knife (:763-953)
              │     └─► tailoring: cloth(:957) → cloth_shirt/pants/belt/lined_cloak (:973-1049) ◄── leather
              ├─► уголь charcoal(:53) → слитки iron_ingot (blacksmithing, furnace, :1340)
              │     └─► blacksmithing: nails(:1356)/iron_plate(:1372) → броня и оружие (:1388-1658)
              ├─► еда: meat → cooked_meat(:665)/jerky(:697)/stew(:729) ◄── cooking (kitchen) + flour(:681) от bone
              ├─► травы: herb/berry → dried_herb(:1662)/dye(:1678)/healing_salve(:1694)/strong_tonic(:1726) ◄── alchemy
              ├─► руда/камень → самоцвет gem(:1760) → кольца/ожерелья/амулет (:1744-1838) ◄── jewelcrafting
              └─► звери → мясо/кость (hunting) → приручение (taming) → яйца (dino_keeping)  [D3: без XP и роста]
```

- Ярусы: T1 камень/дерево/кожа (`era: stone_age`), T2 железо/кожа/ткань (`tribal`/`bronze_age`), T3 украшения/ткань/алхимия (`bronze_age`/`iron_age`).
- `requires_tool` только у 3 рецептов сушки — нож tier 1 (`leather_scraper`, 50 прочности :140-142; `stone_knife` :243; `bone_knife` :253). Топор/кирка/удочка/лук в рецептах НЕ требуются, только на нодах (`resource_node.gd:33-34`, `:193-198`) и в дропе шкур (`creature.gd:267`).
- Инструменты по tier: knife t1 (`leather_scraper` :140, `bone_knife` :253), knife t2 (`stone_knife` :243, `skinning_knife` :256); axe t1 `crude_axe` :299 → t2 `stone_axe` :307 / `flint_axe` :263 → t3 `iron_axe` :315; pickaxe t1 `crude_pickaxe` :302 → t2 `stone_pickaxe` :310 / `flint_pickaxe` :266 → t3 `iron_pickaxe` :318; rod t1 `fishing_rod` :322 (XP `fishing` — `fishing_spot.gd:118`); bow t1/t2 :289/:292.

## Профессии (17): источник XP, рост, рецепты, потолок, ярус

| профессия | источник XP (путь:строка) | растёт | рецептов | max `prof_skill` | ярус |
|---|---|---|---|---|---|
| gathering | `resource_node.gd:160-161` (`xp_skill = gathering` по умолчанию :39) | per_level 1.0, category=gathering → skill, не ProfessionDB | 0 | — | T1 сырьё |
| woodcutting | `tree.tscn:19-20`, `tree_pine.tscn:19-20` (xp_amount 2.0) | per_level 1.0 (skill) | 0 | — | T1 дерево |
| mining | `rock.tscn:30-31` (2.0), `iron_rock.tscn:15-16` (4.0) | per_level 1.0 (skill) | +рецепты кузнеца требуют mining 2–4 (`:1349/:1381/:1397`) | — | T1→T2 руда |
| hunting | `creature.gd:260-265` (`hunting` для не-враждебных) | per_level 1.0 (skill) | 0 | — | T1 звери |
| skinning | **НЕТ** — только множитель шкур `creature.gd:268-272` (Q103) | per_level 1.0, но XP не приходит | 0 | — | T2 шкуры |
| fishing | `fishing_spot.gd:118` (`add_xp(&"fishing", FISH_XP)`) | per_level 1.0 (skill) | 0 (питает cooking: `cook_perch/cook_pike/cook_carp` :1854-1900) | — | T1 рыба |
| cooking | `recipe_db.gd:565-569` (`xp` рецепта survival:3–22) + `research` :575 | per_level 1.5 | 9 | 100 (`stew` :734) | T2 еда |
| leatherworking | `recipe_db.gd:565-581` (survival/building xp) | per_level 1.5 | 16 | 200 (`bone_helm` :928) | T1→T3 кожа |
| tailoring | `recipe_db.gd:565-581` | per_level 1.5 | 6 (+`dino_feather_cloak` :1966) | 75 (`lined_cloak` :1040) | T2 ткань |
| blacksmithing | `recipe_db.gd:565-581` (mining 10–60) | per_level 2.0 | 20 | **300** (`iron_armor_full` :1649) | T2→T3 железо |
| carpentry | `recipe_db.gd:565-581` (building 8–38) | per_level 1.5 | 10 (+`planks`/`brick`) | 150 (`gate` :1215) | T2 дерево/кирпич |
| engineering | `recipe_db.gd:565-581` (building 6–44) | per_level 2.0 | 7 | 200 (`water_wheel` :1327) | T2→T3 механизмы |
| alchemy | `recipe_db.gd:565-581` (survival 4–24) | per_level 1.5 | 5 | 120 (`strong_tonic` :1731) | T2→T3 травы |
| jewelcrafting | `recipe_db.gd:565-581` (`research` 8–36) | per_level 2.0 | 7 | 200 (`amber_amulet` :1829) | T3 украшения |
| survival | `campfire.gd:235`, `bed.gd:129`, `shelter.gd:147`, `block.gd:150`, `mechanism.gd:190`, `player.gd:1033` | per_level **0.0** :204, `grows_from_craft=false` :222-223 (Q104) | 0 своей | — | служба |
| taming | в `npc.gd:2625/2665` только `survival` и `add_profession_skill(…, 0.5)` | per_level **0.0** :215, `grows_from_craft=false` | 0 | — | служба |
| dino_keeping | нет `add_xp("dino_keeping")` в коде | per_level **0.0** :226, `grows_from_craft=false` | 0 | — | служба |

## Дыры

| ID | дыра | факт путь:строка | что чинить | этап-адресат | слово пользователя |
|---|---|---|---|---|---|
| D1 | ≈46 рецептов без `profession` — общий крафт даёт только `survival`/`building`, не кормит ни одно ремесло; «порядок» цепочки не закреплён профессией | `recipes_data.gd:39,53,67,81,95,109,123,137,154,…` (46 шт., список в сводке) | разметить часть рецептов профессиями (crude_* → carpentry/engineering, dried_* → cooking/leatherworking) либо оставить осознанно «общими» | 116 | нет |
| D2 | `skinning` не получает XP: снятие шкур даёт только `hunting`, а `skinning` — множитель | `modules/creatures/creature.gd:260-272` (нет `add_xp(&"skinning", …)`), Q103 | при `has_knife` начислять `add_xp(&"skinning", 2.0–4.0)` в `_grant_rewards` | 115 | нет (только баланс XP) |
| D3 | 3 service-профессии не растут: `per_level 0.0`, `grows_from_craft = false`, XP-источника нет у `dino_keeping`, у `taming` — 0.5 в `npc.gd` | `professions_data.gd:204,215,226`; `profession_db.gd:222-223`; `npc.gd:2665` | задать `per_level` и `grows_from_craft` для service или явный XP-хук (`taming`/`dino_keeping` → `egg`/`dino_egg`) | 115 | **да** (баланс/пороги) |
| D4 | `get_prof_gain` = 0 при `gap > 50` → рецепты «зелёные/серые», прокачка встаёт на высоких ярусах | `autoload/recipe_db.gd:517-524` (`if gap > 50: return 0.0`) | смягчить (0.25 при gap>50) или ограничить по рангам | 116 | **да** (баланс) |
| D5 | `blacksmithing` требует 300 (`iron_armor_full`), а следующих рецептов ≥250 нет: `iron_maul` 270 (:1633), `iron_shield` 240 (:1617), `scale_mail` 230 (:1601) — потолок 300 недостижим | `recipes_data.gd:1649,1633,1617,1601` | добавить рецепты 250–300 либо снизить 300 | 117 | **да** (пороги) |
| D6 | `engineering` упирается в 200 (`water_wheel` :1327) — дальше профессия мертва | `recipes_data.gd:1327` | добавить рецепты 210–250 (механизмы из `iron_plate`) | 117 | **да** (контент) |
| D7 | Все 8 ремёсел изучены с самого начала: `_learn_all_crafts()`, `get_free_slots() = 0` — ворот созависимости нет | `autoload/profession_db.gd:62-71`, `:162-163` | вернуть выбор 2 профессий (MAX_ACTIVE) и обучение у мастеров (`trainer` :112–190) | 118 | **да** |
| D8 | `requires_tool` только у 3 рецептов сушки; топор/кирка/удочка/лук в рецептах не нужны — инструмент не связан с ремеслом | `recipes_data.gd:302,316,1912`; `resource_node.gd:33-34,193-198` | требовать `requires_tool` у рецептов из досок/камня/ткани (axe>=1, pickaxe>=1) | 116 | нет |
| D9 | Тупики: `dye`, `dino_egg`, `shell`, `seaweed`, `amber` (только в украшениях), `iron_plate`/`nails` (только кузница) — нигде не потребляются/не замыкаются | `items_data.gd:99,109,118,116,103,89,87`; `dye` не входит ни в один `inputs`, `dino_egg` — только `dino_eggs.gd:4`, `shell`/`seaweed` — только `underwater_population.gd:383/387` | ввести потребление: `dye` → красить ткань/кожу; `dino_egg` → `dino_keeping`; `shell`/`seaweed` → еда/алхимия; `amber` → отдельная ветка ювелира; `iron_plate`/`nails` → строительство | 117 | нет |
| D10 | `loot` динозавров даёт только `meat`/`hide`/`bone`/`fat` — `dino_hide`/`dino_bone`/`dino_tooth`/`dino_feather` в дропе не встречаются, а 4 рецепта их требуют | `data/dinosaurs/dinosaurs_data.gd:26,44,62,80,98,116,134,152`; `recipes_data.gd:1902-1980` | добавить `dino_*` в `loot` динозавров (в `_spawn_dino` :212-216 берётся `dino.loot`) | 117 | нет |
| D11 | `hunting`/`skinning` дают шкуры только при ноже, но `hide` падает и в `creatures_data.gd:23-140` для всех зверей — без ножа шкура теряется молча (`Events.notice` :284) | `creatures_data.gd:23,37,51,65,79,93,110,125,140`; `creature.gd:274-284` | показывать подсказку один раз и/или класть `hide` в отдельный «срез» при наличии ножа | 115 | нет |
| D12 | `mining` гейтит рецепты (`requires_skills: {"mining": 2..4}` :1349/:1381/:1397), но `mining` max_level 20 и растёт только с нод; `iron_rock` требует pickaxe tier 2 — кирка t2 = `stone_pickaxe` (:109) из `stone`+`rope` (доступно) | `recipes_data.gd:1349,1381,1397`; `skills_data.gd:23-29`; `iron_rock.tscn:11-16` | проверить порог mining 4 (достижим ли за разумное число нод) | 115 | **да** (баланс) |
| D13 | `cooking`/`alchemy`/`jewelcrafting` заперты станциями, которые сами требуют `plank` (carpentry) — цепочка T2 зависит от `sawmill` (`wood`+`stone`+`rope`, :420), но `sawmill` без профессии | `recipes_data.gd:420-432,1053-1067,507-533` | связать станции с профессиями (sawmill → carpentry 25), иначе «порядок» размыт | 116 | нет |
| D14 | Скрытый `house_plot` (:1183) требует `leather` + `charcoal` + `plank` (три профессии) при `carpentry 100` — единственный реальный межпрофессиональный рецепт, но он `hidden` и не в обучении | `recipes_data.gd:1177-1192` | сделать видимым как «финал цепочки» или оставить секретом | 117 | **да** (контент) |

## Требует слова пользователя

- Баланс XP профессий (`per_level` у `survival`/`taming`/`dino_keeping`, порог `gap > 50` в `get_prof_gain`).
- Пороги `prof_skill`: `iron_armor_full` 300, потолок `engineering` 200, `carpentry` 150, `alchemy` 120.
- Возврат «2 профессии из 8» вместо `_learn_all_crafts()` и `get_free_slots() = 0` (ломает текущее удобство — нужно решение пользователя).
- Порог `mining 4` для железных рецептов (скорость прокачки).
- Судьба скрытого `house_plot`.

## Соответствие этапам (номера 122+ заняты волной M)

- 115: D2 (`skinning` XP), D3 (service-профессии), D11 (подсказка о шкуре без ножа), D12 (порог mining).
- 116: D1 (разметка общих рецептов), D4 (`gap > 50`), D8 (`requires_tool`), D13 (станции → профессии).
- 117: D5 (рецепты 250–300), D6 (`engineering` 200+), D9 (потребление тупиков), D10 (`dino_*` в `loot`), D14 (`house_plot`).
- 118: D7 (выбор профессий), мёртвые данные и обучение в UI.
- Новых номеров сверх 115–121 и 122–130 не требуется.
