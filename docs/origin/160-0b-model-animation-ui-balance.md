Источник: PROJECT_ORIGIN.md, строки 625–683

## 0b. ЕЩЁ РАНЬШЕ: модель, анимация, интерфейс, баланс, броня

### Модель жителей — настоящий кавмен
- Файлы: `assets/models/caveman/Caveman.fbx` + `CavemanTexture_01.png`
  (из `C:\Users\MSI\Desktop\Текстуры\3d models\caveman\textures`, Sketchfab «Mad Caveman»).
- `HumanoidVisual.build_caveman()` вместо самодельного человечка; если файла нет — старый вариант.
- **Анимация без костей** (модель — один меш): `core/shaders/caveman_anim.gdshader` +
  `core/scripts/caveman_model.gd` на узле «Model» в Visual у жителя.
  Двигает вершины по зонам: ноги шагают (противофаза), руки качаются, голова осматривается
  (в покое) / смотрит вперёд (на ходу); `play_attack()` — замах дубиной (левая рука);
  `play_flash()` — красная вспышка урона через шейдер. `Actor.play_attack_anim()` /
  `flash_damage()` вызывают эти методы, если они есть.
- **Баланс боя**: толчок 5.5→2.2 (игрок/жители), 4.5→2.0 (атака жителя), 7.0→2.5 (зверь),
  4.0→2.0 (урон зверя игроку). Мирные звери пугаются с 0.3×sight (было 0.55) и бегут
  скоростью 0.95 (было 1.35); испуг после ранения 2 с (было 6). Обиженный житель бежит
  1.2 с со скоростью 0.85 (было 4 с / 1.15). Дикари замечают с 7.5 м (`npc.gd`),
  звери — с `aggro_radius = 8` (новое поле `creature.gd`), бросают погоню дальше 1.8×радиуса.

### Интерфейс — Cozy Pixel UI (Cream, x2)
- Автор набора: Munchkin Gaming (itch.io, «Cozy Pixel UI», лицензия — можно в личных и
  коммерческих проектах, саму графику не перепродавать). Текстуры: `assets/ui/cozy/*.png`
  (17 шт. из `C:\Users\MSI\Desktop\Текстуры\Cozy_Pixel_UI_Basics\Cream\x2`).
- `modules/ui/ui_theme.gd` (`class_name UiTheme`): тема (кнопки Normal/Hover/Pressed/Disabled,
  акцентная `AccentButton` — «Создать», «Купить», «Взять всё», «Взять/Сдать задание»),
  кремовые `Panel`/`Panel_Inset`, слоты `Slot`/`Slot_Selected`, полосы `Bar_Health_0/4`,
  подсказки `Tooltip`, прокрутка. Nine Patch, край 16 px. Текст тёмно-коричневый `#3B2A1E`.
- Вызовы: `UiTheme.apply_window(_root[, вкладки, активная])` в `_build_ui` у окон
  (`inventory_panel`, `storage_panel`, `trade_panel`, `dialog_panel`, `quest_panel`,
  `skills_panel`, `crafting_menu`), `UiTheme.refresh(_root)` в конце `_refresh()`/`_rebuild()`
  (переодевает пересозданные строки), `UiTheme.refresh_tabs(...)` при смене вкладки.
  `hotbar.gd` использует `UiTheme.slot_style()` / `slot_selected_style()` (0 — `StyleBox`, не `StyleBoxFlat`).
  `hud.gd`: полосы нужд — `Bar_Health_0` + свой цветной fill; под панелью нужд кремовая
  подложка `Panel_Inset`, подписи тёмные. Маркер в мини-игре крафта тёмный.
- Светлые `modulate` у подписей в этих файлах заменены на тёмные/золотые оттенки
  (хелпер `UiTheme._fix_label_colors` дополнительно затемняет оставшиеся).

### Броня
- Предметы (`data/items/items_data.gd`, тип `"armor"`, поле `"armor"` — доля снижения):
  `hide_armor` «Шкура на плечи» −10%, `bone_armor` «Костяная броня» −20%,
  `iron_armor` «Железная броня» −32%. Предметов стало 43.
- Рецепты (`data/recipes/recipes_data.gd`, стало 34): `hide_armor` (руки: hide 3 + rope 1),
  `bone_armor` (верстак, ремесло 3: bone 4 + hide 2 + rope 2),
  `iron_armor` (верстак, ремесло 6: iron_ingot 3 + hide 2 + rope 2).
- `player.gd`: `equipped_armor`, `get_armor_reduction()`, `take_hit(amount)` — урон
  уменьшается на процент брони; клик по броне в инвентаре (`use_inventory_slot`) —
  надеть/снять; `npc.gd` `_do_attack` и `creature.gd` `_attack` зовут `take_hit`,
  если он есть. В `inventory_panel.gd` слот показывает «НАДЕТА» / «надеть (−N%)»,
  в шапке — «Броня: −N%» / «нет».

**Проверено автотестом:** анимация (6 жителей, скрипт и шейдер, `play_attack`,
`walk_amount=1`, `flash=0.55`), UI (во всех окнах стили с текстурами, тёмные подписи,
31 акцентная кнопка «Создать», хотбар 9 слотов), броня (шкура: урон 20 → 18; снял → 0%;
железо → 0.32). Главный headless-лог: ItemDB 43, RecipeDB 34, 0 ошибок.

**Замечание по стилю:** набор очень светлый; в папке есть ещё `Mint` и `Night` —
переключение = заменить файлы в `assets/ui/cozy/` и цвета текста в `ui_theme.gd`.

---

