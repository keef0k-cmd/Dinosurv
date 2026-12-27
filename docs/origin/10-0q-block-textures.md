Источник: PROJECT_ORIGIN.md, строки 30–45

## 0q. ЭТАП: текстуры на блоках (26.12.2026)

- **`modules/building/block.gd`**: в конце `_ready()` (после групп `water_source`/`trap`) добавлено
  `SurfaceTextures.apply_auto(self, 1.4, 0.6)` — как у станций (`station_prop.gd`, `workbench.gd`,
  `sawmill.gd`, `furnace.gd`, `chest.gd`, `drying_rack.gd`, `mechanism.gd`).
  Автоподбор: коричнево-деревянные части (hue 14–45°) → `bark`, серые (насыщенность < 0.16) → `stone`,
  цвет примитива сохраняется оттенком (tint), материалы остаются матовыми (`make_matte`).
  Не трогаются: тёмная внутренняя накладка бака (`#2A2A2A`, без текстуры), прозрачная вода в баке
  (отдельный `Water` с `material_override`, `albedo_texture` нет), красный флажок ловушки
  (`#B23A2E`, hue вне диапазона), шипы ловушки (материала нет — `mesh.surface_get_material(0)` = null).
- Призрак размещения в `player.gd` — отдельный `MeshInstance3D` с `material_override`, его не касается.
- Проверка: headless (`log.txt` без изменений, ERR 0 байт), временный `_check_tmp` (удалён):
  wall 11/11 мешей с текстурой, fence 7/7, door 8/8, stairs 11/11, trough 6/7 (вода без текстуры),
  trap 1/11 (только основание из `bark`; флажок красный, у шипов материала нет).
  В игре F5 пока не проверялось.

