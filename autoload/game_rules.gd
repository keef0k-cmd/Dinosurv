extends Node
## GameRules — общие правила игры (автозагрузка).
##
## PEACEFUL_TESTING = true — мирный режим для спокойной проверки игры:
##   - жители и дикари не нападают (npc.is_hostile_now() → false);
##   - налётчики не ищут жертв (npc._find_raid_victim → null);
##   - звери не враждебны (волк, кабан, медведь ведут себя как мирные);
##   - налёты и осады по расписанию не начинаются (RaidManager._check_schedule и
##     _check_siege_schedule выходят сразу; ручные start_raid()/start_siege() остаются);
##   - задания PEACEFUL_BLOCKED_QUESTS нельзя взять и выполнить.
## Поставить PEACEFUL_TESTING = false — вернуть обычный режим.

const PEACEFUL_TESTING: bool = true
const VILLAGES_ENABLED: bool = true

## Задания, которые в мирном режиме не выполнить (налёты, осада, ночная охота, мамонт).
const PEACEFUL_BLOCKED_QUESTS: Array[String] = [
	"q10_raid",
	"q13_night_hunt",
	"q14_mammoth",
	"q24_siege",
]


var creative_build: bool = false


## Сейчас мирный режим?
func is_peaceful() -> bool:
	return PEACEFUL_TESTING


## Спавн чужих деревень разрешён?
func is_villages_enabled() -> bool:
	return VILLAGES_ENABLED


## Включить/выключить креатив.
func set_creative(value: bool) -> void:
	creative_build = value


## Креатив включён?
func is_creative() -> bool:
	return creative_build


## Задание закрыто мирным режимом?
func is_quest_blocked(quest_id) -> bool:
	if not PEACEFUL_TESTING:
		return false
	return PEACEFUL_BLOCKED_QUESTS.has(String(quest_id))
