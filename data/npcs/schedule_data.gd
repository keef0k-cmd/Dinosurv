extends RefCounted
## ФАЙЛ ДАННЫХ РАСПИСАНИЯ ДНЯ ЖИТЕЛЕЙ (НПС).

const PERIODS := {
	"morning": [5, 11],
	"day": [11, 17],
	"evening": [17, 21],
	"night": [21, 5],
}

const ACTIONS := {
	"gatherer": {"morning": "WORK", "day": "WORK", "evening": "EAT", "night": "SLEEP"},
	"hunter": {"morning": "WORK", "day": "WORK", "evening": "EAT", "night": "SLEEP"},
	"worker": {"morning": "WORK", "day": "WORK", "evening": "EAT", "night": "SLEEP"},
	"guard": {"morning": "WORK", "day": "WORK", "evening": "WORK", "night": "IDLE"},
	"trader": {"morning": "IDLE", "day": "WORK", "evening": "EAT", "night": "SLEEP"},
	"idle": {"morning": "IDLE", "day": "IDLE", "evening": "EAT", "night": "SLEEP"},
	"none": {"morning": "IDLE", "day": "IDLE", "evening": "EAT", "night": "SLEEP"},
	"": {"morning": "IDLE", "day": "IDLE", "evening": "EAT", "night": "SLEEP"},
}

const LABELS := {
	"WORK": "работа",
	"EAT": "еда",
	"REST": "отдых",
	"IDLE": "без дела",
	"SLEEP": "сон",
}

func get_period(hour: int) -> String:
	if hour >= 21 or hour < 5:
		return "night"
	if hour < 11:
		return "morning"
	if hour < 17:
		return "day"
	return "evening"

func get_action(job: String, period: String) -> String:
	if not PERIODS.has(period):
		period = "day"
	var key := job if ACTIONS.has(job) else "none"
	var row: Dictionary = ACTIONS[key]
	if row.has(period):
		return row[period]
	row = ACTIONS["none"]
	if row.has(period):
		return row[period]
	return "REST"

func get_activity_label(action: String) -> String:
	var label: String = LABELS.get(action, "—")
	return label
