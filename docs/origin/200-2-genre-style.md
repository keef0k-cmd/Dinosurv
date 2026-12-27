Источник: PROJECT_ORIGIN.md, строки 844–876

## 2. Жанр и стиль

- Хардкорное 3D-выживание с крафтом, строительством, поселением NPC.
- Вид **от первого лица как в Minecraft** (камера в глазах, прицел-перекрестие по центру).
- Low-poly: 50–500 треугольников на объект, один направленный свет с тенями,
  небо ProceduralSky. Без SSAO/SSIL/SDFGI/объёмного тумана.
- Окно 1280×720, Forward+, MSAA 2x.
- Все модели собираются **кодом** из примитивов — в сцене они не видны в редакторе.
- Цвет земли/песка/моря настраивается в `main.tscn`: `ambient_light_source = 2`
  (COLOR), `ambient_light_color = Color(0.8, 0.85, 0.8)`, `ambient_light_energy = 0.4`,
  `tonemap_mode = 0` (LINEAR), у травы/песка `roughness = 1.0`, `metallic_specular = 0.0`.
  **Не возвращать `ambient_light_source = 3` (SKY) и `tonemap_mode = 2` (FILMIC)** — они
  делали землю бледной (голубой оттенок и обесцвечивание).
- **Готовые текстуры**: лежат в `res://assets/textures/` — `grass_`, `sand_`, `stone_`,
  `bark_`, `dirt_`, `snow_` (по два файла: `_albedo.jpg` цвет и `_normal.jpg` рельеф).
  Общий модуль `core/scripts/surface_textures.gd` (`SurfaceTextures`), узел
  `World/GroundSurface` (`modules/world/ground_surface.gd`) вешает текстуры на траву, песок
  и (если появится `sea_albedo`) море; `ResourceNode` — кору на стволы, камень на валуны,
  камни и малые камни. Если файла нет — остаётся цвет. В `.import` обязательно
  `mipmaps/generate=true` и `compress/high_quality=true`, у нормалей `compress/normal_map=1`
  (иначе вдали текстура «шумит» и сереет).
- **Бликов и отражений в игре нет**: `SurfaceTextures.make_matte(mat)` ставит
  `metallic = 0`, `roughness = 1`, `metallic_specular = 0`, `specular_mode = disabled`.
  Вызывается во всех `_make_material/_mat` (земля, песок, море, камни, кора, ресурсы,
  деревня, постройки, блоки, персонажи, звери, огонь, флаги, призрак постройки, маркер
  прицела). В `main.tscn` у материалов `specular_mode = 2`, в окружении
  `reflected_light_source = 1` (disabled), `ambient_light_source = 2` (COLOR),
  `tonemap_mode = 0` (LINEAR). У `WaterVolume` `draw_surface = false` — диск поверхности
  не рисуется (физика воды осталась). Блестящий прозрачный диск на y = 0 раньше давал
  бледную голубую плёнку с бликом по всей траве и песку.

---

