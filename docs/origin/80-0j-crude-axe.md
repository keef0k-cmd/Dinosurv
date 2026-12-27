Источник: PROJECT_ORIGIN.md, строки 241–270

## 0j. ЭТАП: модель грубого топора игроку (26.12.2026)

- **Что это.** Готовая low-poly модель из Blender (`axe_low.fbx`, 11 мешей: кремень `flint_low`,
  рукоять `wood_low`, 9 обмоток `rope1_low`…`rope9_low`) — скин для предмета `crude_axe`
  («Грубый топор»). Показывается **только у игрока** в виде от первого лица (`ViewModel`);
  у NPC (в т.ч. налётчик со `stone_axe`) остаётся примитив.
- Файлы: `assets/models/stone_axe/source/axe_low.fbx` (импорт `uid://bgxdncbf5g12g`),
  текстуры `assets/models/stone_axe/textures/axe_low_Material.001_{BaseColor,Normal,Metallic,Roughness}.png`
  (4096×4096; берутся только BaseColor и Normal, Metallic/Roughness игнорируются — правила
  проекта: без бликов, `SurfaceTextures.make_matte`). В `.import` текстур: `mipmaps/generate=true`,
  `compress/high_quality=true`, `process/size_limit=1024`, у Normal — `compress/normal_map=1`
  (металл/шероховатость не перенастраивались — не используются).
- **Ориентация модели (замерено):** рукоять вдоль Y (−1.07…+1.12), голова `flint_low` наверху
  (y 0.41…0.99) толстая у +Z и сходит клином к −Z, т.е. лезвие смотрит в −Z. В игре хват в
  (0,0,0), древко по +Y, лезвие вперёд по +Z: модель повёрнута на 180° вокруг Y, масштаб 0.27
  (высота топора ~0.6 м, как у примитивного), хват — на 0.81*0.27 ниже центра модели.
  Константы — в `core/scripts/weapon_visual.gd`: `CRUDE_AXE_MODEL_PATH`, `CRUDE_AXE_ALBEDO_PATH`,
  `CRUDE_AXE_NORMAL_PATH`, `CRUDE_AXE_MODEL_SCALE = 0.27`, `CRUDE_AXE_HOLD_Y = 0.81`.
- **Код.** `WeaponVisual.build(item_id, parent, scale_factor = 1.0, for_player = false)`:
  если `for_player` и `item_id == &"crude_axe"` — `_build_crude_axe_model()` грузит FBX,
  вешает на все меши один `StandardMaterial3D` (albedo BaseColor, normal Normal, `make_matte`,
  фильтр линейный с мипмапами); если файла нет — примитивный топор, как раньше.
  `modules/player/player.gd::_fill_viewmodel` вызывает `WeaponVisual.build(item_id, _viewmodel, 0.9, true)`;
  `modules/npc/npc.gd::_equip_weapon` — без флага (примитив).
- Предупреждения импорта FBX о встроенной текстуре (`res://assets/models/stone_axe/source`)
  не критичны: материал из FBX без текстуры, текстура назначается кодом.
- Проверка: временный `_check_tmp.gd` (удалён) — у игрока 11 мешей модели с текстурой, у NPC
  `axe_low` не найден (4 примитива); AABB в руке: y −0.08…0.52, z −0.12…0.20. Headless: ERR пусто,
  лог штатный (122 предмета, 111 рецептов, 24 задания, 6950 объектов).

