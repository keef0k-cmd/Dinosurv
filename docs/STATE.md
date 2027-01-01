# Состояние ORIGIN — сейчас и дальше

## Этап
- Текущий: **119** (коммит `2b70dcc`) — повторяемые заказы деревень и капитальные постройки. Закрыты и закоммичены: 106–113, 116, 117, 118, 119, 131–135 + правки данных; `main` = `2b70dcc`, запушено в `https://github.com/keef0k-cmd/Dinosurv.git`, локальный bare `C:\Games\Origin\ORIGIN-origin.git` догнал.
- `2b70dcc` (119): `autoload/quest_manager.gd` — `can_accept`/`get_lock_reason`/`complete_quest` учитывают `bool(q.get("repeatable", false))` (повторяемый заказ не блокируется по `_completed` и не попадает в `_completed`, блокировка по `_active` осталась); `data/quests/quests_data.gd` — 6 заказов `q_order_wood/stone/meat/hide/herb/ore` (Ур, Крак, Тарг, Седой, Мастер, Гром; цель `collect` + `consume`, coin 80–120, xp 40–60, `era: stone_age`, `requires_quests: []`), квестов 33 → 39; `data/build/build_data.gd` — 3 наземные постройки `storehouse` 800 / `forge` 1200 / `tower` 2000 монет (`coin` — обычный item id), `footprint 2×2`, `socket: "ground"`, `requires: ""`, `hotkey: 0`, построек 17 → 20; `tests/regress_data.gd:36,38` — 39 и 20.
- `cc57906` (118): `modules/village/village.gd` — `const ELDER_NODE = "Resident_Старейшина"`, `_ensure_elder()` (условие `EpochManager.get_epoch_npcs().has("elder")`, вызовы из `_grow_to` и `_ensure_grown_content`), `_has_elder()` сверяет `npc_id == "elder"`; `modules/ui/guide_overlay.gd` — вторая строка баннера `Открыто: %s` из `EpochManager.get_epoch_unlocks()`.
- `a44bd0e` (117): `modules/resources/resource_node.gd` — `const BIOME_YIELD` (forest 1.25, grass 1.15, dirt 1.1, stone 1.1, river 1.0, water 1.0, sand 0.9, snow 0.9), `_skill_bonus_units` умножает бонус на биом (база 1 не масштабируется, дробный остаток шансом), `_biome_yield_mult()`, `_tool_tier_bonus(actor)` (+1 за tier выше требуемого, +2 за два и более, максимум 2, через `actor.has_tool`); `modules/creatures/creature.gd` — `const BIOME_LOOT` (forest 1.2, grass 1.1, dirt 1.05, stone/river/water 1.0, sand/snow 0.85), `_loot_count(raw, loot_bonus, biome_mult)` (при `raw >= 1.0` возврат не меньше 1 — шкура на снегу не сгорает, XP скиннинга выдаётся).
- `54dea4c` (отчёт): `docs/audit/135-optimizer.md` (44 строки) — Major: синхронная сборка `MultiMesh` в `forest_far.gd` внутри сигнала `chunk_spawned`, кадровые вызовы в `weather.gd`, `get_nodes_in_group` в `dino_manager.gd` каждый кадр, нечищенные `_height_cache`/`_prefix_cache`; Minor: `lod_manager.gd` аллокации, 54× `StandardMaterial3D.new()`; шейдеры и «дубли/мёртвый код» не проверены. Правки по нему не начаты.
- Ранее: 131–135 (`259add9` LOD/раздражители, `dbd0c6d` окно/TAA, `c1515da` тени и контраст, `7c426bd` небо и рельеф, `053ee79` дальний лес), 116 (`488f2bc` лут динозавров), данные (`8c70a4f` `per_level 1.0` у `taming`/`dino_keeping` и удалён `build_speed_bonus`, `a2e9c28` выброс предметов и порядок профессий, `921186d` `SNOW_HEIGHT 11`/`STONE_HEIGHT 8`).

## Норма тестов
- `--import` — 0 ERROR / 0 WARNING; `--quit-after 300` — 0/0.
- `regress_data` — **77/77 PASS**, `REG91: scenes=57`.
- `regress_chain` — **11/11 PASS**, `CHAIN: asserts=11`.
- `regress_world` — **17/17 PASS**: `chunks=132 objects=2880 dinos=27 nests=6 epoch=10 saves=10/10 orphans=0`.
- Счётчики контента: 143 предмета, 128 рецептов (+1 скрытый `house_plot`), 17 профессий, 13 навыков, 9 существ, 16 НПС, 6 деревень, 6 рас, 39 квестов, 4 эпохи, 20 построек, 59 `.tscn`.

## Не проверено (F5) / долги
- Живьём не смотрели: шкура/мясо на снегу с ножом, бонус за tier инструмента, старейшина в железном веке и баннер `Открыто:`, заказы у НПС и постройки `storehouse`/`forge`/`tower` (рисуются дефолтным боксом по `size` — своих сцен нет); headless не компилирует шейдеры.
- Кулдаун заказов на игровой день — решение пользователя: отдельным заданием; вид трёх построек — обсудить бесплатные CC0-модели (инфраструктура импорта проверяется); правки по отчёту аудита 135 не начаты.
- Старое: `camera_rig.gd:80` ставит `camera.far = 1400.0` в `_ready` поверх `far = 420`; `visibility_range_fade_mode = SELF` и небо/свет (`world_clock`) только F5; `build/Origin.exe` не пересобран; сезонов нет; EN-перевод отложен; в `.opencode/agents/coder.md` разрешён `git push` (форс запрещён).
- Открытые вопросы: 129 вхождений `"id":` в `data/recipes/recipes_data.gd` при норме 128 (129-я — скрытый `house_plot`); верхние рецепты 250–300; сезоны (после 121).

## Следующий шаг
- Этап **120** — сейвы/автосейв, стресс-тест (`docs/PLAN.md:777-780`).
- Затем 121 (пересборка `Origin.exe`), потом сезоны, верхние рецепты 250–300, чистка `fiber`/`leaf`/`seaweed`/`shell`/`chicken_coop` и привязка `dye`.
- Переключатели: `PEACEFUL_TESTING = true`, `VILLAGES_ENABLED = true`, `RIVERS_ENABLED = true`.
- План — `docs/PLAN.md`.
