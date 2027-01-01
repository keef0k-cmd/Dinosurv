class_name GameInput
extends RefCounted
## Автоматически создаёт недостающие действия ввода при старте игры.
## ПКМ (действие "interact") — универсальное взаимодействие во всей игре.

static func ensure_defaults() -> void:
	_ensure(&"move_up")
	_ensure(&"move_down")
	_ensure(&"move_left")
	_ensure(&"move_right")
	_ensure(&"jump")
	_ensure(&"dive")
	_ensure(&"sprint")
	_ensure(&"interact")
	_ensure(&"attack")
	_ensure(&"inventory")
	_ensure(&"craft")
	_ensure(&"craft_hit")
	_ensure(&"eat")
	_ensure(&"build")
	_ensure(&"skills")
	_ensure(&"quests")
	_ensure(&"map")
	_ensure(&"quick_save")
	_ensure(&"quick_load")
	_ensure(&"repair")
	_ensure(&"mount")
	_ensure(&"help")
	_ensure(&"creative")

	# Движение
	_add_key(&"move_up", KEY_W)
	_add_key(&"move_up", KEY_UP)
	_add_key(&"move_down", KEY_S)
	_add_key(&"move_down", KEY_DOWN)
	_add_key(&"move_left", KEY_A)
	_add_key(&"move_left", KEY_LEFT)
	_add_key(&"move_right", KEY_D)
	_add_key(&"move_right", KEY_RIGHT)

	# Остальные действия
	_add_key(&"inventory", KEY_TAB)
	_add_key(&"craft", KEY_C)
	_add_key(&"craft_hit", KEY_SPACE)
	_add_key(&"jump", KEY_SPACE)
	_add_key(&"sprint", KEY_SHIFT)
	_add_key(&"dive", KEY_CTRL)
	_add_key(&"eat", KEY_F)
	_add_key(&"build", KEY_B)
	_add_key(&"skills", KEY_H)
	_add_key(&"quests", KEY_J)
	_add_key(&"map", KEY_M)
	_add_key(&"quick_save", KEY_F6)
	_add_key(&"quick_load", KEY_F9)
	_add_key(&"repair", KEY_R)
	_add_key(&"mount", KEY_G)
	_add_key(&"help", KEY_F1)
	_add_key(&"creative", KEY_F3)

	# ПКМ — универсальное взаимодействие.
	_remove_key(&"interact", KEY_E)
	_add_mouse(&"interact", MOUSE_BUTTON_RIGHT)
	_add_mouse(&"attack", MOUSE_BUTTON_LEFT)

	# Установка объектов — только B (ПКМ занята взаимодействием).
	_remove_mouse(&"build", MOUSE_BUTTON_RIGHT)


static func _ensure(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)


static func _add_key(action: StringName, keycode: int) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = keycode
	if not InputMap.action_has_event(action, ev):
		InputMap.action_add_event(action, ev)


static func _remove_key(action: StringName, keycode: int) -> void:
	if not InputMap.has_action(action):
		return
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = keycode
	if InputMap.action_has_event(action, ev):
		InputMap.action_erase_event(action, ev)


static func _add_mouse(action: StringName, button: int) -> void:
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = button
	if not InputMap.action_has_event(action, ev):
		InputMap.action_add_event(action, ev)


static func _remove_mouse(action: StringName, button: int) -> void:
	if not InputMap.has_action(action):
		return
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = button
	if InputMap.action_has_event(action, ev):
		InputMap.action_erase_event(action, ev)
