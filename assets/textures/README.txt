ПАПКА ДЛЯ ТЕКСТУР ПОВЕРХНОСТЕЙ (трава, песок, камень, кора, земля, снег)

Игра подхватывает картинки сама (см. core/scripts/surface_textures.gd),
код менять не нужно. PNG или JPG, 512x512 или 1024x1024, бесшовные.

Уже подключены:
  grass_albedo.jpg  + grass_normal.jpg  — трава (газон)
  sand_albedo.jpg   + sand_normal.jpg   — песок (пляж)
  stone_albedo.jpg  + stone_normal.jpg  — камни, валуны, малые камни
  bark_albedo.jpg   + bark_normal.jpg   — кора (стволы деревьев)
  dirt_albedo.jpg                       — земля (запас, пока не используется)
  snow_albedo.jpg   + snow_normal.jpg   — снег (запас на будущую зиму)

Можно добавить (пока остаётся цвет):
  sea_albedo.jpg    + sea_normal.jpg    — море

Как подключается какой ключ:
  SurfaceTextures.get_albedo("grass") / get_normal("grass") — по ключу.
  SurfaceTextures.apply_to_material(mat, "stone", tile_u, tile_v, normal_strength, tint)
  SurfaceTextures.make_matte(mat) — убрать блики и отражения у материала.
  SurfaceTextures.apply_auto(root) — автоматически натянуть кору/камень на постройки
  из цветных примитивов (пока не вызвано ни в одном месте, заготовка).

В файлах .import нужно: mipmaps/generate=true, compress/high_quality=true,
у нормалей compress/normal_map=1 (иначе вдали текстура серая и «мыльная»).

Где взять бесплатные бесшовные текстуры (CC0, без указания автора):
  https://ambientcg.com   — разделы Ground, Grass, Sand, Rock, Bark
  https://polyhaven.com/textures  — Grass, Sand, Coast, Bark
  https://kenney.nl/assets  — наборы Nature Kit / Simple Textures

Скачивать лучше в разрешении 512 или 1024 (1K), формат PNG или JPG.
Если файла нет — поверхность остаётся просто окрашенной в цвет.
Дополнение (CC0, 1K JPG; rough/ao, Poly Haven):
  Poly Haven (CC0, 1K JPG): leafy_grass -> grass_rough/grass_ao, coast_sand_01 -> sand_rough/sand_ao,
  brown_mud_03 -> dirt_rough/dirt_ao, mossy_rock -> stone_rough/stone_ao, bark_brown_01 -> bark_rough/bark_ao, snow_02 -> snow_rough/snow_ao.
  decor_grass_01..03.png - OpenGameArt (CC0), "Stylized Grass and Bush Textures" (grassbrushcc001, grassbrushcc002, stylizedgrassandbush).
