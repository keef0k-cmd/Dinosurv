Источник: PROJECT_ORIGIN.md, строки 900–961

## 4. Структура файлов

```
res://
├── project.godot, main.tscn, icon.svg
├── autoload/       events.gd, epoch_manager.gd, world_clock.gd, item_db.gd, skill_db.gd,
│                   recipe_db.gd, profession_db.gd, creature_db.gd, npc_db.gd,
│                   quest_manager.gd, raid_manager.gd, economy.gd, save_manager?
│                   (SaveManager лежит в modules/save_system/save_manager.gd)
├── core/
│   ├── scenes/     camera_rig.tscn
│   ├── scripts/    actor.gd, interactable.gd, camera_rig.gd, game_input.gd,
│   │               humanoid_visual.gd, beast_visual.gd, surface_textures.gd,
│   │               health_bar_3d.gd, weapon_visual.gd
│   └── components/ needs_component.gd, skill_component.gd
├── data/
│   ├── items/       items_data.gd       (122 предмета, у каждого price; экипировка, постройки)
│   ├── recipes/     recipes_data.gd     (110 видимых рецептов + 1 скрытый house_plot: обычные + ремёсла, era/station)
│   ├── skills/      skills_data.gd      (9 навыков)
│   ├── professions/ professions_data.gd (14 профессий: 8 ремёсел + добывающие, 4 ранга)
│   ├── creatures/   creatures_data.gd   (9 видов зверей)
│   ├── npcs/        npcs_data.gd        (10 видов жителей)
│   ├── quests/      quests_data.gd      (24 задания: цепочка «я из 2026 года» + колония + осада)
│   └── epochs/      epochs_data.gd      (4 эпохи, craft_difficulty, курс торговли, animals)
├── modules/
│   ├── player/      player.gd, player.tscn
│   ├── world/       water_source.gd/.tscn, water_volume.gd, world_spawner.gd, ground_surface.gd
│   ├── resources/   resource_node.gd, ore_node.gd, tree/rock/iron_rock/gatherable.tscn
│   ├── creatures/   creature.gd, creature.tscn
│   ├── npc/         npc.gd, npc.tscn
│   ├── village/     village.gd, village.tscn, hut_fire.gd (пожар на хижине в осаду)
│   ├── inventory/   inventory_component.gd
│   ├── crafting/    crafting_menu.gd/.tscn  (только станции)
│   ├── building/    campfire, sawmill, workbench, furnace, torch, chest,
│   │                block.gd + wall/fence/door/stairs/trough/trap.tscn
│   ├── ui/          hud, hotbar, inventory_panel, storage_panel,
│   │                crosshair, skills_panel, dialog_panel, trade_panel (.gd/.tscn)
│   └── save_system/ save_manager.gd
└── assets/textures/ README.txt + grass/sand/stone/bark/dirt/snow _albedo/_normal .jpg
    assets/models/caveman/  Caveman.fbx + CavemanTexture_01.png (жители-кавмены)
    assets/models/stone_axe/  source/axe_low.fbx + textures/axe_low_Material.001_*.png
                              (грубый топор игроку, WeaponVisual._build_crude_axe_model)
    assets/ui/cozy/         17 кремовых текстур Cozy Pixel UI (Cream x2)
    core/shaders/caveman_anim.gdshader, core/scripts/caveman_model.gd (анимация)
    modules/ui/ui_theme.gd (UiTheme — стиль всех окон)
```

### Автозагрузки (порядок важен, регистр критичен)
`Events`, `ColonyManager`, `EpochManager`, `WorldClock`, `ItemDB`, `SkillDB`, `RecipeDB`, `ProfessionDB`,
`CreatureDB`, `NpcDB`, `QuestManager`, `RaidManager`, `Economy`, `SaveManager`
(`ColonyManager` — сразу после `Events`, он ждёт главную сцену по кадрам и начинает игру с нуля).

### Группы узлов
`saveable`, `interactable`, `resource_node`, `player`, `camera_rig`, `crafting_menu`,
`hotbar`, `station`, `campfire`, `water_source`, `water`, `chest`, `storage_panel`,
`skills_panel`, `crosshair`, `torch`, `creature`, `hostile_creature`, `friendly_creature`,
`npc`, `npc_tribe`, `npc_strangers`, `npc_wild`, `village`, `village_storage`, `keep_clear`,
`dialog_panel`, `trade_panel`, `trap`, `quest_panel`, `raid_raider`, `epoch_animal`,
`village_resident`, `hut_fire` (пожар на хижине; 0i).

---

